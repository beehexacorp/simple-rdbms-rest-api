namespace SimpleRDBMSRestfulAPI.Settings;

public interface IEnvReader
{
    string? Read(string key);
}

public sealed class EnvReader : IEnvReader
{
    public string? Read(string key)
    {
        var localSecretPath = Path.Combine("hss-secrets", key);
        if (File.Exists(localSecretPath))
        {
            return File.ReadAllText(localSecretPath);
        }

        var mountedSecretPath = Path.Combine("/run/secrets", key);
        var value = File.Exists(mountedSecretPath)
            ? File.ReadAllText(mountedSecretPath)
            : Environment.GetEnvironmentVariable(key)?.Trim('\'');

        if (value is { Length: >= 2 } && value[0] == value[^1] && value[0] is '\'' or '"')
        {
            value = value[1..^1];
        }

        return string.IsNullOrWhiteSpace(value) ? null : value;
    }
}
