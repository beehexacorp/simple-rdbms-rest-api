using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Dapper;
using Npgsql;

namespace SimpleRDBMSRestfulAPI.Tests;

/// <summary>Runs only when TEST_POSTGRES_CONNECTION is set (CI starts a PostgreSQL service).</summary>
public sealed class PostgresFactAttribute : FactAttribute
{
    public PostgresFactAttribute()
    {
        if (string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable("TEST_POSTGRES_CONNECTION")))
        {
            Skip = "TEST_POSTGRES_CONNECTION is not set";
        }
    }
}

[Collection("api")]
public class PostgresIntegrationTests(ApiFactory factory) : IAsyncLifetime
{
    private const int SeedRows = 60;
    private static readonly string? ConnectionString = Environment.GetEnvironmentVariable("TEST_POSTGRES_CONNECTION");
    private Guid _connectionId;
    private HttpClient _client = null!;

    public async Task InitializeAsync()
    {
        if (string.IsNullOrWhiteSpace(ConnectionString))
        {
            return;
        }
        await using (var conn = new NpgsqlConnection(ConnectionString))
        {
            await conn.ExecuteAsync($"""
                DROP SCHEMA IF EXISTS rdbms_it CASCADE;
                CREATE SCHEMA rdbms_it;
                CREATE TABLE rdbms_it.users(id int primary key, name text, role text);
                INSERT INTO rdbms_it.users SELECT g, 'user' || g, 'user' FROM generate_series(1, {SeedRows}) g;
                CREATE FUNCTION rdbms_it.evil() RETURNS int LANGUAGE sql AS $$ DELETE FROM rdbms_it.users; SELECT 1 $$;
                """);
        }

        _client = factory.CreateAuthenticatedClient();
        var saved = await _client.PostAsJsonAsync("/api/connection", new { dbType = "POSTGRES", connectionString = ConnectionString });
        saved.EnsureSuccessStatusCode();
        var body = await saved.Content.ReadFromJsonAsync<JsonElement>();
        _connectionId = body.GetProperty("id").GetGuid();
        Assert.False(body.TryGetProperty("connectionString", out _), "the API must not return the stored connection string");
    }

    public Task DisposeAsync() => Task.CompletedTask;

    private async Task<long> CountUsers()
    {
        await using var conn = new NpgsqlConnection(ConnectionString);
        try
        {
            return await conn.ExecuteScalarAsync<long>("SELECT count(*) FROM rdbms_it.users");
        }
        catch (PostgresException)
        {
            return -1; // table gone
        }
    }

    private async Task<long> CountAdmins()
    {
        await using var conn = new NpgsqlConnection(ConnectionString);
        return await conn.ExecuteScalarAsync<long>("SELECT count(*) FROM rdbms_it.users WHERE role = 'admin'");
    }

    private Task<HttpResponseMessage> Sql(string query, object? parameters = null) =>
        _client.PostAsJsonAsync($"/api/sql/{_connectionId}/query", new { query, @params = parameters ?? new { } });

    [PostgresFact]
    public async Task Read_query_returns_rows_capped_at_max_rows()
    {
        var response = await Sql("SELECT id, name FROM rdbms_it.users WHERE id > @min ORDER BY id", new { min = 0 });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var rows = await response.Content.ReadFromJsonAsync<JsonElement[]>();
        Assert.Equal(ApiFactory.MaxRows, rows!.Length);
        Assert.Equal("true", response.Headers.GetValues("X-Result-Truncated").Single());
    }

    [PostgresFact]
    public async Task Small_result_is_not_marked_truncated()
    {
        var response = await Sql("SELECT id FROM rdbms_it.users WHERE id <= 3");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.False(response.Headers.Contains("X-Result-Truncated"));
    }

    [PostgresFact]
    public async Task Destructive_payloads_are_rejected_and_data_is_unchanged()
    {
        string[] payloads =
        [
            "SELECT 1 AS x; DELETE FROM rdbms_it.users",
            "WITH d AS (DELETE FROM rdbms_it.users RETURNING *) SELECT * FROM d",
            "UPDATE rdbms_it.users SET role = 'admin'",
            "TRUNCATE rdbms_it.users",
            "DROP/**/TABLE rdbms_it.users",
            "DROP SCHEMA rdbms_it CASCADE",
            "DO $$BEGIN EXECUTE 'DR'||'OP TABLE rdbms_it.users'; END$$",
            "SELECT pg_read_file('/etc/hostname') AS f",
            "SELECT E'\\'' ; DELETE FROM rdbms_it.users; -- '",
            "SELECT query_to_xml('DELETE FROM rdbms_it.users RETURNING *', true, true, '')",
        ];
        foreach (var payload in payloads)
        {
            var response = await Sql(payload);
            Assert.True(response.StatusCode == HttpStatusCode.UnprocessableEntity,
                $"{payload} -> {(int)response.StatusCode} {await response.Content.ReadAsStringAsync()}");
        }
        Assert.Equal(SeedRows, await CountUsers());
        Assert.Equal(0, await CountAdmins());
    }

    [PostgresFact]
    public async Task Writes_hidden_in_a_function_are_blocked_by_the_read_only_transaction()
    {
        // passes the SQL validator (it is a plain SELECT), but the function deletes rows
        var response = await Sql("SELECT rdbms_it.evil()");
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains("read-only transaction", await response.Content.ReadAsStringAsync());
        Assert.Equal(SeedRows, await CountUsers());
    }

    [PostgresFact]
    public async Task Long_running_query_is_stopped_by_the_timeout()
    {
        var started = DateTime.UtcNow;
        var response = await Sql("SELECT count(*) FROM generate_series(1, 5000000000) a");
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.True(DateTime.UtcNow - started < TimeSpan.FromSeconds(30));
    }

    [PostgresFact]
    public async Task Entity_query_validates_identifiers()
    {
        var ok = await _client.PostAsJsonAsync($"/api/entity/{_connectionId}/query", new
        {
            tableName = "rdbms_it.users",
            fields = new[] { "id", "name" },
            conditions = new[] { "id > @min" },
            orderBy = "id DESC",
            @params = new { min = 10, limit = 5, offset = 0 },
        });
        Assert.Equal(HttpStatusCode.OK, ok.StatusCode);
        Assert.Equal(5, (await ok.Content.ReadFromJsonAsync<JsonElement[]>())!.Length);

        var badTable = await _client.PostAsJsonAsync($"/api/entity/{_connectionId}/query", new
        {
            tableName = "rdbms_it.users; DELETE FROM rdbms_it.users",
            @params = new { limit = 5, offset = 0 },
        });
        Assert.Equal(HttpStatusCode.BadRequest, badTable.StatusCode);

        var badLimit = await _client.PostAsJsonAsync($"/api/entity/{_connectionId}/query", new
        {
            tableName = "rdbms_it.users",
            @params = new { limit = "5; DELETE FROM rdbms_it.users", offset = 0 },
        });
        Assert.Equal(HttpStatusCode.BadRequest, badLimit.StatusCode);

        var badCondition = await _client.PostAsJsonAsync($"/api/entity/{_connectionId}/query", new
        {
            tableName = "rdbms_it.users",
            conditions = new[] { "1=1) ; DELETE FROM rdbms_it.users; --" },
            @params = new { limit = 5, offset = 0 },
        });
        Assert.Equal(HttpStatusCode.UnprocessableEntity, badCondition.StatusCode);
        Assert.Equal(SeedRows, await CountUsers());
    }

    [PostgresFact]
    public async Task Secrets_do_not_reach_disk_or_api_in_plain_text()
    {
        var password = new NpgsqlConnectionStringBuilder(ConnectionString).Password;
        var list = await _client.GetStringAsync("/api/connection");
        Assert.DoesNotContain("password", list, StringComparison.OrdinalIgnoreCase);

        var credentials = await File.ReadAllTextAsync(Path.Join(factory.DataDir, "credentials.enc"));
        Assert.DoesNotContain(ConnectionString!, credentials);
        // short/common passwords (e.g. "postgres" in CI) also appear in unrelated text, so only check distinctive ones
        if (password is { Length: >= 12 })
        {
            Assert.DoesNotContain(password, credentials);
        }

        foreach (var log in Directory.EnumerateFiles(factory.DataDir, "log*.txt"))
        {
            using var stream = new FileStream(log, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
            var text = await new StreamReader(stream).ReadToEndAsync();
            Assert.DoesNotContain(ConnectionString!, text);
            if (!string.IsNullOrEmpty(password))
            {
                Assert.DoesNotContain("Password=" + password, text, StringComparison.OrdinalIgnoreCase);
            }
        }
    }
}
