using Npgsql;
using SimpleRDBMSRestfulAPI.Settings;

namespace SimpleRDBMSRestfulAPI.Tests;

public class MetadataDbConnectionStringTests
{
    [Fact]
    public void FullConnectionStringKeepsDatabaseWithoutAnOverride()
    {
        var environment = new TestEnvironment(new Dictionary<string, string>
        {
            ["HEXASYNC_DB_CONNECTION"] = "Host=test-primary;Database=metadata;Username=operator",
        });

        var result = new NpgsqlConnectionStringBuilder(MetadataDbConnectionString.Build(environment));

        Assert.Equal("test-primary", result.Host);
        Assert.Equal("metadata", result.Database);
        Assert.Equal("operator", result.Username);
    }

    [Fact]
    public void ReadUsesConfiguredReplicaAndWritesStayOnPrimary()
    {
        var environment = new TestEnvironment(new Dictionary<string, string>
        {
            ["HEXASYNC_DB_HOST"] = "test-primary",
            ["HEXASYNC_SLAVE_DB_CONNECTION"] = "Host=replica-default;Port=5434",
            ["HEXASYNC_SLAVE_DB_HOST"] = "test-replica",
            ["HEXASYNC_DB_NAME"] = "metadata",
            ["HEXASYNC_DB_USERNAME"] = "operator",
        });

        var read = new NpgsqlConnectionStringBuilder(MetadataDbConnectionString.Build(environment, read: true));
        var write = new NpgsqlConnectionStringBuilder(MetadataDbConnectionString.Build(environment));

        Assert.Equal("test-replica", read.Host);
        Assert.Equal(5434, read.Port);
        Assert.Equal("metadata", read.Database);
        Assert.Equal("operator", read.Username);
        Assert.Equal("test-primary", write.Host);
        Assert.Equal(5432, write.Port);
    }

    [Fact]
    public void AStandaloneMetadataDatabaseServesReadsWithoutReplicaSettings()
    {
        var environment = new TestEnvironment(new Dictionary<string, string>
        {
            ["HEXASYNC_DB_HOST"] = "test-primary",
            ["HEXASYNC_DB_NAME"] = "metadata",
        });

        Assert.Equal(
            MetadataDbConnectionString.Build(environment),
            MetadataDbConnectionString.Build(environment, read: true));
    }

    private sealed class TestEnvironment(IReadOnlyDictionary<string, string> values) : IEnvReader
    {
        public string? Read(string key) => values.GetValueOrDefault(key);
    }
}
