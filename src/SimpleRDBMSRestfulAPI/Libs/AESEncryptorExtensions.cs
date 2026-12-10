using System.Security.Cryptography;
using System.Text;

namespace SimpleRDBMSRestfulAPI.Libs;

/// <summary>
/// Encryption of stored connection strings.
/// v2 (current): AES-256-GCM, random 96-bit nonce, key derived with HKDF-SHA256.
///   layout: "SRA2" | nonce(12) | tag(16) | ciphertext
/// legacy (read-only, for data written by older versions): AES-CBC, zero IV, key = secret padded to 32 chars.
/// </summary>
public static class AESEncryptorExtensions
{
    private static readonly byte[] Magic = "SRA2"u8.ToArray();
    private static readonly byte[] HkdfInfo = "simple-rdbms-rest-api/connection-strings/v2"u8.ToArray();

    public static byte[] EncryptAES(this string plainText, string secret)
    {
        var key = DeriveKey(secret);
        var nonce = RandomNumberGenerator.GetBytes(12);
        var plain = Encoding.UTF8.GetBytes(plainText);
        var cipher = new byte[plain.Length];
        var tag = new byte[16];
        using (var gcm = new AesGcm(key, tag.Length))
        {
            gcm.Encrypt(nonce, plain, cipher, tag, Magic);
        }
        return [.. Magic, .. nonce, .. tag, .. cipher];
    }

    public static string DecryptAES(this byte[] data, string secret)
    {
        if (IsCurrentFormat(data))
        {
            var key = DeriveKey(secret);
            var nonce = data.AsSpan(4, 12);
            var tag = data.AsSpan(16, 16);
            var cipher = data.AsSpan(32);
            var plain = new byte[cipher.Length];
            try
            {
                using var gcm = new AesGcm(key, 16);
                gcm.Decrypt(nonce, cipher, tag, plain, Magic);
                return Encoding.UTF8.GetString(plain);
            }
            catch (AuthenticationTagMismatchException)
            {
                // fall through: could be a legacy blob that happens to start with the magic bytes
            }
        }
        return DecryptLegacy(data, secret);
    }

    public static bool IsCurrentFormat(byte[] data) =>
        data.Length >= 32 && data.AsSpan(0, 4).SequenceEqual(Magic);

    /// <summary>Decrypts data written by versions before v2 (AES-CBC with a zero IV).</summary>
    public static string DecryptLegacy(byte[] cipher, string key)
    {
        using var aes = Aes.Create();
        aes.Key = Encoding.UTF8.GetBytes(key.PadRight(32)[..32]);
        aes.IV = new byte[16];
        using var decryptor = aes.CreateDecryptor();
        using var ms = new MemoryStream(cipher);
        using var cs = new CryptoStream(ms, decryptor, CryptoStreamMode.Read);
        using var sr = new StreamReader(cs);
        return sr.ReadToEnd();
    }

    private static byte[] DeriveKey(string secret) =>
        HKDF.DeriveKey(HashAlgorithmName.SHA256, Encoding.UTF8.GetBytes(secret), 32, salt: null, info: HkdfInfo);
}
