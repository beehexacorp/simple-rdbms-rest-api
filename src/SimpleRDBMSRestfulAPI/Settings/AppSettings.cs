using Microsoft.EntityFrameworkCore;
using SimpleRDBMSRestfulAPI.Constants;
using SimpleRDBMSRestfulAPI.Libs;
using SimpleRDBMSRestfulAPI.Security;
using YamlDotNet.Serialization;
using YamlDotNet.Serialization.NamingConventions;

namespace SimpleRDBMSRestfulAPI.Settings;

/// <summary>
/// Stores database connections: ON_PREM in credentials.enc (YAML, connection strings encrypted),
/// MULTITENANT in the PostgreSQL metadata database.
/// </summary>
public class AppSettings(IServiceProvider serviceProvider, IEnvReader envReader, ApiOptions apiOptions) : IAppSettings
{
    private static readonly object FileLock = new();
    private static List<ConnectionInfoDTO>? _cache;

    private string CredentialsPath => Path.Join(apiOptions.DataDirectory, "credentials.enc");

    public string RunningMode => envReader.Read("RUNNING_MODE") ?? "ON_PREM";

    private ApplicationDbContext CreateMetadataDbContext() =>
        serviceProvider.GetRequiredService<IDbContextFactory<ApplicationDbContext>>().CreateDbContext();

    public ConnectionInfoDTO? GetConnectionInfo(Guid connectionId)
    {
        var connectionInfos = RunningMode == "MULTITENANT"
            ? GetAllMultitenantConnectionInfos()
            : GetConnectionInfos();
        return connectionInfos.FirstOrDefault(c => c.Id == connectionId);
    }

    public ConnectionInfoDTO GetRequiredConnectionInfo(Guid connectionId) =>
        GetConnectionInfo(connectionId) ?? throw new ConnectionNotFoundException(connectionId);

    public Task<string?> GetConnectionString(Guid connectionId) =>
        Task.FromResult(GetConnectionInfo(connectionId)?.GetConnectionString());

    public async Task<ConnectionInfoDTO> SaveConnectionAsync(DbType dbType, string connectionString)
    {
        var encrypted = Convert.ToBase64String(connectionString.EncryptAES());
        var dto = new ConnectionInfoDTO { Id = Guid.NewGuid(), DbType = dbType, ConnectionString = encrypted };

        if (RunningMode == "MULTITENANT")
        {
            await using var db = CreateMetadataDbContext();
            db.ConnectionInfo.Add(new ConnectionInfoModel { Id = dto.Id, DbType = dbType, ConnectionString = encrypted });
            await db.SaveChangesAsync();
            return dto;
        }

        lock (FileLock)
        {
            var all = GetConnectionInfos().ToList();
            all.Add(dto);
            WriteFile(all);
        }
        return dto;
    }

    public IEnumerable<ConnectionInfoDTO> GetAllMultitenantConnectionInfos()
    {
        using var db = CreateMetadataDbContext();
        return db.ConnectionInfo.AsNoTracking().ToList()
            .Select(c => new ConnectionInfoDTO { Id = c.Id, DbType = c.DbType, ConnectionString = c.ConnectionString })
            .ToList();
    }

    public IEnumerable<ConnectionInfoDTO> GetConnectionInfos()
    {
        lock (FileLock)
        {
            if (_cache != null)
            {
                return _cache;
            }
            if (!File.Exists(CredentialsPath))
            {
                return _cache = [];
            }
            var content = File.ReadAllText(CredentialsPath);
            if (string.IsNullOrWhiteSpace(content))
            {
                return _cache = [];
            }
            var deserializer = new DeserializerBuilder().WithNamingConvention(CamelCaseNamingConvention.Instance).Build();
            return _cache = deserializer.Deserialize<List<ConnectionInfoDTO>>(content) ?? [];
        }
    }

    /// <summary>Re-encrypts connection strings stored by older versions (AES-CBC) with the current format.</summary>
    public async Task<int> ReencryptLegacyAsync()
    {
        static bool IsLegacy(string base64) => !AESEncryptorExtensions.IsCurrentFormat(Convert.FromBase64String(base64));
        static string Reencrypt(string base64) => Convert.ToBase64String(Convert.FromBase64String(base64).DecryptAES().EncryptAES());

        if (RunningMode == "MULTITENANT")
        {
            await using var db = CreateMetadataDbContext();
            var rows = await db.ConnectionInfo.ToListAsync();
            var changed = 0;
            foreach (var row in rows.Where(r => IsLegacy(r.ConnectionString)))
            {
                row.ConnectionString = Reencrypt(row.ConnectionString);
                changed++;
            }
            await db.SaveChangesAsync();
            return changed;
        }

        lock (FileLock)
        {
            var all = GetConnectionInfos().ToList();
            var legacy = all.Where(c => IsLegacy(c.ConnectionString)).ToList();
            foreach (var c in legacy)
            {
                c.ConnectionString = Reencrypt(c.ConnectionString);
            }
            if (legacy.Count > 0)
            {
                WriteFile(all);
            }
            return legacy.Count;
        }
    }

    private void WriteFile(List<ConnectionInfoDTO> all)
    {
        var serializer = new SerializerBuilder().WithNamingConvention(CamelCaseNamingConvention.Instance).Build();
        SecureFile.WriteAllText(CredentialsPath, serializer.Serialize(all));
        _cache = all;
    }
}
