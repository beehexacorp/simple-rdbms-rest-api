using SimpleRDBMSRestfulAPI.Constants;

namespace SimpleRDBMSRestfulAPI.Settings;

public interface IAppSettings
{
    ConnectionInfoDTO? GetConnectionInfo(Guid connectionId);
    ConnectionInfoDTO GetRequiredConnectionInfo(Guid connectionId);
    IEnumerable<ConnectionInfoDTO> GetConnectionInfos();
    IEnumerable<ConnectionInfoDTO> GetAllMultitenantConnectionInfos();
    Task<string?> GetConnectionString(Guid connectionId);
    Task<ConnectionInfoDTO> SaveConnectionAsync(DbType dbType, string connectionString);
    Task<int> ReencryptLegacyAsync();
    string RunningMode { get; }
}
