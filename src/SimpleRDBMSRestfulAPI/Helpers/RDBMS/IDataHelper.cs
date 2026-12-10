using SimpleRDBMSRestfulAPI.Libs;
using SimpleRDBMSRestfulAPI.Models;
using SimpleRDBMSRestfulAPI.Constants;
using DbType = SimpleRDBMSRestfulAPI.Constants.DbType;

namespace SimpleRDBMSRestfulAPI.Helpers;

public interface IDataHelper
{
    (string query, IDictionary<string, object> parameters) BuildQuery(EntityRequestMetadata request);
    Task ConnectAsync(string connectionString);
    Task<QueryResult> GetData(
        Settings.ConnectionInfoDTO connectonInfo,
        (string query, IDictionary<string, object> parameters) queryData,
        QueryLimits limits
    );
    string GetDatabase(byte[] encryptedConnectionString);
    string GetHost(byte[] encryptedConnectionString);
    string GetPort(byte[] encryptedConnectionString);
    string GetUser(byte[] encryptedConnectionString);
    Task<CursorBasedResult> GetTables(
        Settings.ConnectionInfoDTO connectonInfo,
        string? query,
        CursorDirection rel,
        string? cursor,
        int limit,
        int offset);
    Task<IEnumerable<IDictionary<string, object>>> GetTableFields(
        Settings.ConnectionInfoDTO connectonInfo,
        IDictionary<string, object>? data);
    Task<IEnumerable<IDictionary<string, object>>> ReadRecord(
        string connectionString,
        string tableName,
        IDictionary<string, object>? filters = null);
    Task<IDictionary<string, object>> CreateRecord(
        string connectionString, 
        string tableName, 
        IDictionary<string, object> data);
    Task<IDictionary<string, object>> UpdateRecord(
        string connectionString,
        string tableName,
        IDictionary<string, object> data,
        IDictionary<string, object> filters);
    Task<IDictionary<string, object>> DeleteRecord(
        string connectionString,
        string tableName,
        IDictionary<string, object> filters);

}

/// <summary>Rows returned by a query; Truncated is true when more than MaxRows rows were available.</summary>
public sealed record QueryResult(List<IDictionary<string, object>> Rows, bool Truncated);

public sealed record QueryLimits(int MaxRows, int CommandTimeoutSeconds);
