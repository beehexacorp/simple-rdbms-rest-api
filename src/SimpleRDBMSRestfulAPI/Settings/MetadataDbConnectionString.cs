using Npgsql;

namespace SimpleRDBMSRestfulAPI.Settings;

/// <summary>
/// Connection string of the PostgreSQL metadata database used in MULTITENANT mode.
/// Either HEXASYNC_DB_CONNECTION (a full Npgsql connection string) or the parts
/// HEXASYNC_DB_HOST / _PORT / _NAME / _USER / _PWD.
/// </summary>
public static class MetadataDbConnectionString
{
    public static string Build(IEnvReader env)
    {
        var full = env.Read("HEXASYNC_DB_CONNECTION");
        if (!string.IsNullOrWhiteSpace(full))
        {
            return full;
        }

        var host = env.Read("HEXASYNC_DB_HOST")
            ?? throw new InvalidOperationException(
                "MULTITENANT mode needs a metadata database: set HEXASYNC_DB_CONNECTION or HEXASYNC_DB_HOST/_PORT/_NAME/_USER/_PWD.");
        var builder = new NpgsqlConnectionStringBuilder
        {
            Host = host,
            Port = int.TryParse(env.Read("HEXASYNC_DB_PORT"), out var port) ? port : 5432,
            Database = env.Read("HEXASYNC_DB_NAME") ?? "simple_rdbms_api",
            Username = env.Read("HEXASYNC_DB_USER") ?? "postgres",
            Password = env.Read("HEXASYNC_DB_PWD"),
            Pooling = true,
            MinPoolSize = 1,
            MaxPoolSize = 100,
        };
        return builder.ConnectionString;
    }
}
