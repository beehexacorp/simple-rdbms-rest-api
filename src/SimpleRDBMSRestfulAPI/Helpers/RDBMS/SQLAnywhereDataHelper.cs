using System.Data.Odbc;
using Dapper;
using SimpleRDBMSRestfulAPI.Security;
using SimpleRDBMSRestfulAPI.Constants;
using SimpleRDBMSRestfulAPI.Libs;
using SimpleRDBMSRestfulAPI.Models;
using SimpleRDBMSRestfulAPI.Settings;
using DbType = SimpleRDBMSRestfulAPI.Constants.DbType;

namespace SimpleRDBMSRestfulAPI.Helpers;

public class SqlAnywhereDataHelper : BaseDataHelper
{
    private readonly IAppSettings _appSettings;

    public SqlAnywhereDataHelper(IAppSettings appSettings)
        : base()
    {
        _appSettings = appSettings;
    }

    public override DbType DbType => DbType.SQL_ANYWHERE;

    public override (string query, IDictionary<string, object> parameters) BuildQuery(EntityRequestMetadata request)
    {
        Dictionary<string, object> @params = request.@params ?? new Dictionary<string, object>();
        if (!@params.ContainsKey("top"))
        {
            throw new ArgumentException("The @top param is required");
        }
        if (!@params.ContainsKey("startAt"))
        {
            throw new ArgumentException("The @startAt param is required");
        }
        var top = SqlIdentifier.EnsureNonNegativeInt(@params["top"], "top");
        var startAt = SqlIdentifier.EnsureNonNegativeInt(@params["startAt"], "startAt");
        @params.Remove("top");
        @params.Remove("startAt");

        var table = SqlIdentifier.EnsureQualifiedName(request.TableName, "tableName");
        var orderBy = SqlIdentifier.EnsureOrderBy(request.OrderBy);
        var fields = request.Fields != null && request.Fields.Any() ? string.Join(", ", request.Fields) : "*";
        var conditions = request.Conditions != null && request.Conditions.Any()
            ? "WHERE " + string.Join(" AND ", request.Conditions.Select(c => $"({c})"))
            : "";

        var query = $@"SELECT TOP {top} START AT {startAt} {fields}
FROM {table}
{conditions}
{(orderBy != null ? "ORDER BY " + orderBy : "")}";
        return (query: query.Trim(), parameters: @params);
    }

    public override async Task ConnectAsync(string connectionString)
    {
        using var conn = CreateConnection(connectionString);
        conn.Open();
        var _ = await conn.QueryFirstOrDefaultAsync<bool?>(@"SELECT 1
FROM SYS.SYSTABLE
WHERE creator NOT IN ('SYS', 'dbo')
  AND table_type = 'BASE';");
    }

    public override System.Data.IDbConnection CreateConnection(string? connectionString)
    {
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            throw new ArgumentNullException(nameof(connectionString));
        }

        var builder = new OdbcConnectionStringBuilder(connectionString);
        return new OdbcConnection(builder.ConnectionString);
    }

    public override string GetDatabase(byte[] encryptedConnectionString)
    {
        var builder = new OdbcConnectionStringBuilder(encryptedConnectionString.DecryptAES());
        return builder.ContainsKey("DatabaseName") ? builder["DatabaseName"].ToString() ?? "N/A" : "N/A";
    }

    public override string GetHost(byte[] encryptedConnectionString)
    {
        var builder = new OdbcConnectionStringBuilder(encryptedConnectionString.DecryptAES());
        return builder.ContainsKey("Host") && builder["Host"]?.ToString() != null ? ParseHost(builder["Host"].ToString()!) : "N/A";
    }

    public override string GetPort(byte[] encryptedConnectionString)
    {
        var builder = new OdbcConnectionStringBuilder(encryptedConnectionString.DecryptAES());
        return builder.ContainsKey("Host") && builder["Host"]?.ToString() != null ? ParsePort(builder["Host"].ToString()!) : "N/A";
    }

    public override string GetUser(byte[] encryptedConnectionString)
    {
        var builder = new OdbcConnectionStringBuilder(encryptedConnectionString.DecryptAES());
        return builder.ContainsKey("Uid") ? builder["Uid"].ToString() ?? "N/A" : "N/A";
    }

    // Helper method to parse host from Host key
    static string ParseHost(string hostString)
    {
        if (hostString.Contains(":"))
        {
            var parts = hostString.Split(':');
            return parts.Length > 0 ? parts[0] : "N/A";
        }
        return hostString;
    }

    // Helper method to parse port from Host key
    static string ParsePort(string hostString)
    {
        if (hostString.Contains(":"))
        {
            var parts = hostString.Split(':');
            return parts.Length > 1 ? parts[1] : "N/A";
        }
        return "N/A";
    }

    public override Task<CursorBasedResult> GetTables(
        Settings.ConnectionInfoDTO connectonInfo,
        string? query,
        CursorDirection rel,
        string? cursor,
        int limit,
        int offset)
    {
        throw new NotImplementedException();
    }

    public override Task<IEnumerable<IDictionary<string, object>>> GetTableFields(
        Settings.ConnectionInfoDTO connectonInfo,
        IDictionary<string, object>? data)
    {
        throw new NotImplementedException();
    }
    
    public override async Task<IDictionary<string, object>> CreateRecord(
        string connectionString,
        string tableName,
        IDictionary<string, object> data)
    {
        throw new NotImplementedException();
    }

    public override async Task<IEnumerable<IDictionary<string, object>>> ReadRecord(
        string connectionStringBase64,
        string tableName,
        IDictionary<string, object>? filters = null)
    {
        throw new NotImplementedException();
    }

    public override async Task<IDictionary<string, object>> UpdateRecord(
        string connectionString,
        string tableName,
        IDictionary<string, object> data,
        IDictionary<string, object> filters)
    {
        throw new NotImplementedException();
    }  

    public override async Task<IDictionary<string, object>> DeleteRecord(
        string connectionString,
        string tableName,
        IDictionary<string, object> filters)
    {
        throw new NotImplementedException();
    }
}
