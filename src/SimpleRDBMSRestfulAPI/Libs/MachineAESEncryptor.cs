using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using SimpleRDBMSRestfulAPI.Security;

namespace SimpleRDBMSRestfulAPI.Libs;

/// <summary>
/// Resolves the secret used to encrypt stored connection strings:
/// RDBMS_API_SERVICE_SECRET when set; otherwise (ON_PREM) a random key kept in secret.key in the
/// data folder, created on first start with owner-only permissions.
/// Older versions used the machine id (ON_PREM) as the key; it is still tried when decrypting
/// so existing credentials.enc files keep working and are re-encrypted on startup.
/// </summary>
public static class MachineAESEncryptorExtensions
{
    private static string? _secret;
    private static string? _legacySecret;

    public static void Configure(string dataDirectory, string runningMode)
    {
        var fromEnv = Environment.GetEnvironmentVariable("RDBMS_API_SERVICE_SECRET");
        if (!string.IsNullOrWhiteSpace(fromEnv))
        {
            _secret = fromEnv;
            _legacySecret = runningMode == "MULTITENANT" ? fromEnv : TryGetMachineGuid();
            return;
        }

        if (runningMode == "MULTITENANT")
        {
            throw new InvalidOperationException("RDBMS_API_SERVICE_SECRET must be set in MULTITENANT mode.");
        }

        var keyFile = Path.Join(dataDirectory, "secret.key");
        if (!File.Exists(keyFile))
        {
            SecureFile.WriteAllText(keyFile, Convert.ToBase64String(RandomNumberGenerator.GetBytes(32)));
        }
        _secret = File.ReadAllText(keyFile).Trim();
        _legacySecret = TryGetMachineGuid();
    }

    private static string Secret => _secret ?? throw new InvalidOperationException("Encryption is not configured.");

    public static byte[] EncryptAES(this string plainText) => plainText.EncryptAES(Secret);

    public static string DecryptAES(this byte[] cipher)
    {
        if (AESEncryptorExtensions.IsCurrentFormat(cipher) || _legacySecret == null)
        {
            return cipher.DecryptAES(Secret);
        }
        return AESEncryptorExtensions.DecryptLegacy(cipher, _legacySecret);
    }

    private static string? TryGetMachineGuid()
    {
        try
        {
            return GetMachineGuid();
        }
        catch
        {
            return null;
        }
    }

    public static string GetMachineGuid()
    {
        if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
        {
            using var registryKey = Microsoft.Win32.Registry.LocalMachine.OpenSubKey(@"SOFTWARE\Microsoft\Cryptography");
            return registryKey?.GetValue("MachineGuid")?.ToString() ?? throw new Exception("MachineGuid not found.");
        }

        if (RuntimeInformation.IsOSPlatform(OSPlatform.Linux))
        {
            return File.ReadAllText("/etc/machine-id").Trim();
        }

        if (RuntimeInformation.IsOSPlatform(OSPlatform.OSX))
        {
            var psi = new ProcessStartInfo
            {
                FileName = "ioreg",
                Arguments = "-rd1 -c IOPlatformExpertDevice",
                RedirectStandardOutput = true,
                UseShellExecute = false,
                CreateNoWindow = true
            };
            using var process = Process.Start(psi)!;
            var line = process.StandardOutput.ReadToEnd().Split('\n').FirstOrDefault(l => l.Contains("IOPlatformUUID"));
            process.WaitForExit();
            if (line == null) throw new Exception("Failed to retrieve Hardware UUID.");
            var parts = line.Split('"');
            return parts[^2];
        }
        throw new PlatformNotSupportedException($"{RuntimeInformation.OSDescription} is not supported.");
    }
}
