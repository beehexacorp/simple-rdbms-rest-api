using System.Security.Cryptography;

namespace SimpleRDBMSRestfulAPI.Security;

/// <summary>
/// Runtime options, read from environment variables (or a .env file).
/// Every default is the safe choice; see README "Configuration".
/// </summary>
public sealed class ApiOptions
{
    /// <summary>Folder for logs, credentials.enc, secret.key and the generated api-key.txt.</summary>
    public string DataDirectory { get; init; } = Directory.GetCurrentDirectory();

    /// <summary>Key that callers must send in X-API-Key (or Authorization: Bearer).</summary>
    public string ApiKey { get; init; } = null!;

    /// <summary>True when the key was generated at startup and written to api-key.txt.</summary>
    public bool ApiKeyGenerated { get; init; }

    /// <summary>Enables the insert/update/delete row endpoints. Off by default.</summary>
    public bool EnableWrites { get; init; }

    /// <summary>Serves /swagger. Off by default outside Development.</summary>
    public bool EnableSwagger { get; init; }

    /// <summary>Maximum rows returned by a query; extra rows are dropped and X-Result-Truncated is set.</summary>
    public int MaxRows { get; init; } = 10_000;

    /// <summary>Database command timeout in seconds.</summary>
    public int CommandTimeoutSeconds { get; init; } = 30;

    /// <summary>Requests per minute per client (API key or IP).</summary>
    public int RateLimitPerMinute { get; init; } = 300;

    /// <summary>Logs request/response bodies (never for /api/connection). Off by default: bodies contain your data.</summary>
    public bool LogBodies { get; init; }

    public string LogFilePath => Path.Join(DataDirectory, "log.txt");

    public static ApiOptions FromEnvironment(bool isDevelopment)
    {
        var dataDir = Env("RDBMS_API_DATA_DIR") ?? Directory.GetCurrentDirectory();
        Directory.CreateDirectory(dataDir);

        var key = Env("RDBMS_API_KEY");
        var generated = false;
        if (key == null)
        {
            (key, generated) = LoadOrCreateKeyFile(Path.Join(dataDir, "api-key.txt"));
        }
        if (key.Length < 16)
        {
            throw new InvalidOperationException("RDBMS_API_KEY must be at least 16 characters long.");
        }

        return new ApiOptions
        {
            DataDirectory = dataDir,
            ApiKey = key,
            ApiKeyGenerated = generated,
            EnableWrites = Bool("RDBMS_API_ENABLE_WRITES", false),
            EnableSwagger = Bool("RDBMS_API_ENABLE_SWAGGER", isDevelopment),
            MaxRows = Int("RDBMS_API_MAX_ROWS", 10_000, 1),
            CommandTimeoutSeconds = Int("RDBMS_API_COMMAND_TIMEOUT_SECONDS", 30, 1),
            RateLimitPerMinute = Int("RDBMS_API_RATE_LIMIT_PER_MINUTE", 300, 1),
            LogBodies = Bool("RDBMS_API_LOG_BODIES", false),
        };
    }

    private static (string key, bool generated) LoadOrCreateKeyFile(string path)
    {
        if (File.Exists(path))
        {
            var existing = File.ReadAllText(path).Trim();
            if (existing.Length > 0)
            {
                return (existing, false);
            }
        }
        var key = Convert.ToHexString(RandomNumberGenerator.GetBytes(32)).ToLowerInvariant();
        SecureFile.WriteAllText(path, key + Environment.NewLine);
        return (key, true);
    }

    private static string? Env(string name)
    {
        var v = Environment.GetEnvironmentVariable(name);
        return string.IsNullOrWhiteSpace(v) ? null : v.Trim();
    }

    private static bool Bool(string name, bool fallback) =>
        Env(name) is { } v ? v.Equals("true", StringComparison.OrdinalIgnoreCase) || v == "1" : fallback;

    private static int Int(string name, int fallback, int min) =>
        int.TryParse(Env(name), out var v) && v >= min ? v : fallback;
}

/// <summary>Writes files that hold secrets with owner-only permissions on Unix.</summary>
public static class SecureFile
{
    public static void WriteAllText(string path, string content)
    {
        File.WriteAllText(path, content);
        if (!OperatingSystem.IsWindows())
        {
            File.SetUnixFileMode(path, UnixFileMode.UserRead | UnixFileMode.UserWrite);
        }
    }
}
