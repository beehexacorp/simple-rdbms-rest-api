using System.Data;
using System.Data.Common;
using System.Text.Json;
using Dapper;
using SimpleRDBMSRestfulAPI.Constants;
using SimpleRDBMSRestfulAPI.Libs;
using SimpleRDBMSRestfulAPI.Models;
using SimpleRDBMSRestfulAPI.Settings;
using DbType = SimpleRDBMSRestfulAPI.Constants.DbType;

namespace SimpleRDBMSRestfulAPI.Helpers;

public abstract class BaseDataHelper : IDataHelper
{
    public BaseDataHelper() { }

    public abstract DbType DbType { get; }

    public abstract (string query, IDictionary<string, object> parameters) BuildQuery(EntityRequestMetadata request);
    public abstract Task ConnectAsync(string connectionString);

    public abstract IDbConnection CreateConnection(string connectionString);

    /// <summary>
    /// Runs a read-only query: inside a read-only transaction where the engine supports one,
    /// with a command timeout, returning at most <see cref="QueryLimits.MaxRows"/> rows.
    /// The transaction is always rolled back.
    /// </summary>
    public virtual async Task<QueryResult> GetData(
        Settings.ConnectionInfoDTO connectonInfo,
        (string query, IDictionary<string, object> parameters) queryData,
        QueryLimits limits
    )
    {
        var convertedParams = queryData.parameters?.ToDictionary(
            kvp => kvp.Key,
            kvp =>
                kvp.Value is JsonElement jsonElement ? ConvertJsonElement(jsonElement) : kvp.Value
        );

        var connectionString = Convert.FromBase64String(connectonInfo.ConnectionString).DecryptAES();
        await using var connection = (DbConnection)CreateConnection(connectionString);
        await connection.OpenAsync();
        await using var transaction = await BeginReadOnlyTransactionAsync(connection, limits);

        var rows = new List<IDictionary<string, object>>();
        var truncated = false;
        await foreach (var row in connection.QueryUnbufferedAsync(queryData.query, convertedParams, transaction, limits.CommandTimeoutSeconds))
        {
            if (rows.Count >= limits.MaxRows)
            {
                truncated = true;
                break;
            }
            rows.Add((IDictionary<string, object>)row);
        }

        if (transaction != null)
        {
            await transaction.RollbackAsync();
        }
        return new QueryResult(rows, truncated);
    }

    /// <summary>
    /// Starts a database-enforced read-only transaction, or returns null when the engine has no
    /// such mode (then only the SQL validator and the database user's rights apply).
    /// </summary>
    protected virtual Task<DbTransaction?> BeginReadOnlyTransactionAsync(DbConnection connection, QueryLimits limits) =>
        Task.FromResult<DbTransaction?>(null);

    public abstract string GetDatabase(byte[] encryptedConnectionString);
    public abstract string GetHost(byte[] encryptedConnectionString);
    public abstract string GetPort(byte[] encryptedConnectionString);
    public abstract string GetUser(byte[] encryptedConnectionString);

    public abstract Task<IEnumerable<IDictionary<string, object>>> GetTableFields(
        Settings.ConnectionInfoDTO connectonInfo,
        IDictionary<string, object>? data);

    public abstract Task<CursorBasedResult> GetTables(
        Settings.ConnectionInfoDTO connectonInfo,
        string? query,
        CursorDirection rel,
        string? cursor,
        int limit,
        int offset);

    public abstract Task<IEnumerable<IDictionary<string, object>>>  ReadRecord(
        string connectionString,
        string tableName,
        IDictionary<string, object>? filters = null);

    public abstract Task<IDictionary<string, object>> CreateRecord(
        string connectionString, 
        string tableName, 
        IDictionary<string, object> data);
    public abstract Task<IDictionary<string, object>> UpdateRecord(
        string connectionString,
        string tableName,
        IDictionary<string, object> data,
        IDictionary<string, object> filters);
    public abstract Task<IDictionary<string, object>> DeleteRecord(
        string connectionString,
        string tableName,
        IDictionary<string, object> filters);

    protected virtual object ConvertJsonElement(JsonElement jsonElement)
    {
        switch (jsonElement.ValueKind)
        {
            case JsonValueKind.String:
                return jsonElement.GetString() ?? string.Empty;
            case JsonValueKind.Number:
                return jsonElement.GetDouble(); // or GetInt32, GetInt64, etc.
            case JsonValueKind.True:
            case JsonValueKind.False:
                return jsonElement.GetBoolean();
            case JsonValueKind.Object:
            case JsonValueKind.Array:
                return jsonElement.GetRawText(); // Returns the JSON string representation
            default:
                return jsonElement.ToString();
        }
    }

}
