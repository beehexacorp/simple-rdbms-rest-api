using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;

namespace SimpleRDBMSRestfulAPI.Tests;

/// <summary>
/// Starts the API in Production mode with a known API key and a throw-away data folder.
/// Options are read from environment variables, so all API tests share one collection.
/// </summary>
public sealed class ApiFactory : WebApplicationFactory<Program>
{
    public const string ApiKey = "test-api-key-0123456789abcdef";
    public const int MaxRows = 50;
    public string DataDir { get; } = Path.Join(Path.GetTempPath(), "rdbms-api-tests-" + Guid.NewGuid().ToString("N"));

    public ApiFactory()
    {
        Directory.CreateDirectory(DataDir);
        Environment.SetEnvironmentVariable("RDBMS_API_KEY", ApiKey);
        Environment.SetEnvironmentVariable("RDBMS_API_DATA_DIR", DataDir);
        Environment.SetEnvironmentVariable("RDBMS_API_MAX_ROWS", MaxRows.ToString());
        Environment.SetEnvironmentVariable("RDBMS_API_COMMAND_TIMEOUT_SECONDS", "2");
        Environment.SetEnvironmentVariable("RDBMS_API_RATE_LIMIT_PER_MINUTE", "100000");
        Environment.SetEnvironmentVariable("RUNNING_MODE", "ON_PREM");
        Environment.SetEnvironmentVariable("RDBMS_API_SERVICE_SECRET", null);
        Environment.SetEnvironmentVariable("RDBMS_API_ENABLE_WRITES", null);
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder) => builder.UseEnvironment("Production");

    public HttpClient CreateAuthenticatedClient()
    {
        var client = CreateClient();
        client.DefaultRequestHeaders.Add("X-API-Key", ApiKey);
        return client;
    }

    protected override void Dispose(bool disposing)
    {
        base.Dispose(disposing);
        try { Directory.Delete(DataDir, recursive: true); } catch { /* best effort */ }
    }
}

[CollectionDefinition("api")]
public class ApiCollection : ICollectionFixture<ApiFactory>;
