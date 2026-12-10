using Dapper;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace SimpleRDBMSRestfulAPI.Fixtures;

public sealed class DbMigrateFixture(DbFactory dbFactory)
{
    public async Task ConfigureAsync(CancellationToken cancellationToken)
    {
        await using var context = dbFactory.CreateMetadataContext();
        var settings = new NpgsqlConnectionStringBuilder(context.Database.GetConnectionString());
        var database = settings.Database!;
        settings.Database = "postgres";

        await using (var connection = new NpgsqlConnection(settings.ConnectionString))
        {
            var command = new CommandDefinition(
                "SELECT EXISTS (SELECT 1 FROM pg_database WHERE datname = @database)",
                new { database }, cancellationToken: cancellationToken);
            if (!await connection.ExecuteScalarAsync<bool>(command))
            {
                using var commandBuilder = new NpgsqlCommandBuilder();
                var identifier = commandBuilder.QuoteIdentifier(database);
                try
                {
                    await connection.ExecuteAsync(new CommandDefinition(
                        $"CREATE DATABASE {identifier}", cancellationToken: cancellationToken));
                }
                catch (PostgresException exception) when (exception.SqlState == PostgresErrorCodes.DuplicateDatabase)
                {
                    // Another instance created the same database before this command reached PostgreSQL.
                }
            }
        }

        await context.Database.ExecuteSqlRawAsync("""CREATE EXTENSION IF NOT EXISTS "uuid-ossp" """, cancellationToken);
        await context.Database.ExecuteSqlRawAsync("""CREATE EXTENSION IF NOT EXISTS "pg_trgm" """, cancellationToken);
        await context.Database.ExecuteSqlRawAsync("""CREATE EXTENSION IF NOT EXISTS "pgcrypto" """, cancellationToken);
        await context.Database.MigrateAsync(cancellationToken);
    }
}
