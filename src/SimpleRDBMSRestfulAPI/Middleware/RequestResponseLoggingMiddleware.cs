using System.Diagnostics;
using System.Text;
using Serilog;
using SimpleRDBMSRestfulAPI.Security;

namespace SimpleRDBMSRestfulAPI.Middleware;

/// <summary>
/// Logs one line per API request: method, path, status, duration.
/// Query strings and bodies contain your data, so they are only logged when RDBMS_API_LOG_BODIES=true,
/// and never for /api/connection (connection strings with passwords).
/// </summary>
public class RequestResponseLoggingMiddleware(RequestDelegate next, ApiOptions options)
{
    private const int MaxLoggedBody = 4096;
    private static readonly PathString[] NeverLogBodies = ["/api/connection", "/api/history", "/dashboard", "/notification-hub"];

    public async Task Invoke(HttpContext context)
    {
        var request = context.Request;
        if (!request.Path.StartsWithSegments("/api"))
        {
            await next(context);
            return;
        }

        var logBodies = options.LogBodies && !NeverLogBodies.Any(p => request.Path.StartsWithSegments(p));
        var stopwatch = Stopwatch.StartNew();

        if (!logBodies)
        {
            await next(context);
            Log.Information("HTTP {Method} {Path} -> {StatusCode} in {Elapsed} ms",
                request.Method, request.Path.Value, context.Response.StatusCode, stopwatch.ElapsedMilliseconds);
            return;
        }

        request.EnableBuffering();
        var requestBody = await ReadLimitedAsync(request.Body);
        request.Body.Position = 0;

        var originalBody = context.Response.Body;
        await using var buffer = new MemoryStream();
        context.Response.Body = buffer;
        try
        {
            await next(context);
        }
        finally
        {
            buffer.Position = 0;
            var responseBody = await ReadLimitedAsync(buffer);
            buffer.Position = 0;
            await buffer.CopyToAsync(originalBody);
            context.Response.Body = originalBody;

            Log.Information(
                "HTTP {Method} {Path}{Query} -> {StatusCode} in {Elapsed} ms\nRequest: {RequestBody}\nResponse: {ResponseBody}",
                request.Method, request.Path.Value, request.QueryString.Value, context.Response.StatusCode,
                stopwatch.ElapsedMilliseconds, requestBody, responseBody);
        }
    }

    private static async Task<string> ReadLimitedAsync(Stream stream)
    {
        using var reader = new StreamReader(stream, Encoding.UTF8, true, 1024, leaveOpen: true);
        var chars = new char[MaxLoggedBody];
        var read = await reader.ReadBlockAsync(chars, 0, chars.Length);
        var text = new string(chars, 0, read);
        return reader.Peek() >= 0 ? text + "…(truncated)" : text;
    }
}
