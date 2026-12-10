namespace SimpleRDBMSRestfulAPI.Security;

/// <summary>The SQL text was rejected because it is not a single read-only query.</summary>
public sealed class SqlRejectedException(string message) : Exception(message);

/// <summary>The requested connection does not exist.</summary>
public sealed class ConnectionNotFoundException(Guid connectionId)
    : Exception($"The connection {connectionId} does not exist. Please ask the API owner to configure it.");

/// <summary>A write endpoint was called while RDBMS_API_ENABLE_WRITES is off.</summary>
public sealed class WritesDisabledException()
    : Exception("Write endpoints are disabled. Set RDBMS_API_ENABLE_WRITES=true to enable them.");
