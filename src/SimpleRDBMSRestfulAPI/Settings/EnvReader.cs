namespace SimpleRDBMSRestfulAPI.Settings;

public interface IEnvReader
{
    string? Read(string key);
}

/// <summary>Reads configuration from environment variables (a .env file is loaded at startup).</summary>
public class EnvReader : IEnvReader
{
    public string? Read(string key)
    {
        var value = Environment.GetEnvironmentVariable(key);
        return string.IsNullOrWhiteSpace(value) ? null : value;
    }
}
