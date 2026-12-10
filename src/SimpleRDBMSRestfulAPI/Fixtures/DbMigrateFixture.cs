using Dapper;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace SimpleRDBMSRestfulAPI.Fixtures;

/// <summary>Creates and migrates the PostgreSQL metadata database (MULTITENANT mode only).</summary>
public static class DbMigrateFixture
{
    public static async Task ConfigureAsync(IServiceProvider services, CancellationToken cancellationToken = default)
    {
        var factory = services.GetRequiredService<IDbContextFactory<ApplicationDbContext>>();
        await using var dbContext = await factory.CreateDbContextAsync(cancellationToken);

        var connectionString = dbContext.Database.GetConnectionString();
        var builder = new NpgsqlConnectionStringBuilder(connectionString);
        var targetDb = builder.Database;

        // Connect to the default "postgres" database to create the target database if needed
        builder.Database = "postgres";
        await using (var conn = new NpgsqlConnection(builder.ConnectionString))
        {
            await conn.OpenAsync(cancellationToken);
            var exists = await conn.QueryFirstOrDefaultAsync<string>(
                "SELECT datname FROM pg_database WHERE datname = @dbName",
                new { dbName = targetDb });
            if (string.IsNullOrWhiteSpace(exists))
            {
                var quoted = "\"" + targetDb!.Replace("\"", "\"\"") + "\"";
                await conn.ExecuteAsync($"CREATE DATABASE {quoted}");
            }
        }

        await dbContext.Database.ExecuteSqlRawAsync("CREATE EXTENSION IF NOT EXISTS \"uuid-ossp\"", cancellationToken);
        await dbContext.Database.MigrateAsync(cancellationToken);
    }
}
