using System.Globalization;
using Npgsql;

namespace SimpleRDBMSRestfulAPI.Settings;

public static class MetadataDbConnectionString
{
    public static string Build(IEnvReader environment, bool read = false)
    {
        var primary = new NpgsqlConnectionStringBuilder(environment.Read("HEXASYNC_DB_CONNECTION"));
        ApplyConnectionOverrides(primary, environment, "HEXASYNC_DB_");

        var replicaConnection = environment.Read("HEXASYNC_SLAVE_DB_CONNECTION");
        var replicaHost = environment.Read("HEXASYNC_SLAVE_DB_HOST");
        var replicaPort = environment.Read("HEXASYNC_SLAVE_DB_PORT");
        var settings = read && (replicaConnection is not null || replicaHost is not null || replicaPort is not null)
            ? new NpgsqlConnectionStringBuilder(replicaConnection ?? primary.ConnectionString)
            : primary;

        if (!ReferenceEquals(settings, primary))
        {
            ApplyConnectionOverrides(settings, environment, "HEXASYNC_SLAVE_DB_");
        }

        settings.Database = environment.Read("HEXASYNC_DB_NAME") ?? settings.Database ?? primary.Database;
        settings.Username = environment.Read("HEXASYNC_DB_USERNAME") ?? settings.Username ?? primary.Username;
        settings.Password = environment.Read("HEXASYNC_DB_PWD") ?? settings.Password ?? primary.Password;

        if (string.IsNullOrWhiteSpace(settings.Host) || string.IsNullOrWhiteSpace(settings.Database))
        {
            throw new InvalidOperationException(
                "Set the metadata database host and name with HEXASYNC_DB_CONNECTION or HEXASYNC_DB_HOST and HEXASYNC_DB_NAME.");
        }

        return settings.ConnectionString;
    }

    private static void ApplyConnectionOverrides(
        NpgsqlConnectionStringBuilder settings, IEnvReader environment, string prefix)
    {
        settings.Host = environment.Read(prefix + "HOST") ?? settings.Host;
        if (environment.Read(prefix + "PORT") is { } port)
        {
            settings.Port = int.Parse(port, CultureInfo.InvariantCulture);
        }
    }
}
