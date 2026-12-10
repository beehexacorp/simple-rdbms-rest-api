using Microsoft.AspNetCore.Mvc;
using SimpleRDBMSRestfulAPI.Helpers;
using SimpleRDBMSRestfulAPI.Security;

namespace SimpleRDBMSRestfulAPI.Controllers;

internal static class QueryResultExtensions
{
    public const string TruncatedHeader = "X-Result-Truncated";

    /// <summary>Returns the rows; sets X-Result-Truncated: true when the row limit cut the result.</summary>
    public static IActionResult Rows(this ControllerBase controller, QueryResult result)
    {
        if (result.Truncated)
        {
            controller.Response.Headers[TruncatedHeader] = "true";
        }
        return controller.Ok(result.Rows);
    }

    public static QueryLimits Limits(this ApiOptions options) => new(options.MaxRows, options.CommandTimeoutSeconds);
}
