using SimpleRDBMSRestfulAPI.Helpers;
using SimpleRDBMSRestfulAPI.Settings;

namespace SimpleRDBMSRestfulAPI.Mapping;

public static class ConnectionInfoMapper
{
    /// <summary>Maps a stored connection to the view model shown to clients (never includes the password).</summary>
    public static ConnectionInfoViewModel ToViewModel(this ConnectionInfoDTO src, IServiceProvider serviceProvider)
    {
        var helper = serviceProvider.GetRequiredKeyedService<IDataHelper>(src.DbType);
        var encrypted = Convert.FromBase64String(src.ConnectionString);
        return new ConnectionInfoViewModel
        {
            Id = src.Id,
            DbType = src.DbType,
            Database = helper.GetDatabase(encrypted),
            Host = helper.GetHost(encrypted),
            Port = helper.GetPort(encrypted),
            User = helper.GetUser(encrypted),
        };
    }
}
