using System.Data.Common;
using System.Text.Json;
using Microsoft.AspNetCore.Diagnostics;
using SimpleRDBMSRestfulAPI.Security;

namespace SimpleRDBMSRestfulAPI.Middleware;

/// <summary>Maps exceptions to HTTP status codes and a JSON body { errorMessage, traceId }.</summary>
public static class ExceptionMapping
{
    public static (int status, string message) Map(Exception exception, bool isDevelopment) => exception switch
    {
        SqlRejectedException e => (StatusCodes.Status422UnprocessableEntity, e.Message),
        ConnectionNotFoundException e => (StatusCodes.Status404NotFound, e.Message),
        WritesDisabledException e => (StatusCodes.Status403Forbidden, e.Message),
        NotImplementedException => (StatusCodes.Status501NotImplemented, "This operation is not supported for this database type yet."),
        // the caller is authenticated and wrote the SQL: database errors (syntax, missing column...) are useful to them
        DbException e => (StatusCodes.Status400BadRequest, e.Message),
        ArgumentException e => (StatusCodes.Status400BadRequest, e.Message),
        FormatException e => (StatusCodes.Status400BadRequest, e.Message),
        JsonException e => (StatusCodes.Status400BadRequest, e.Message),
        OperationCanceledException => (StatusCodes.Status504GatewayTimeout, "The query was cancelled or timed out."),
        _ => (StatusCodes.Status500InternalServerError,
            isDevelopment ? exception.Message : "An unexpected error occurred. See the server log for details."),
    };

    public static IApplicationBuilder UseJsonExceptionHandler(this IApplicationBuilder app, bool isDevelopment) =>
        app.UseExceptionHandler(a => a.Run(async context =>
        {
            var exception = context.Features.Get<IExceptionHandlerPathFeature>()?.Error;
            if (exception == null)
            {
                return;
            }
            var (status, message) = Map(exception, isDevelopment);
            var logger = context.RequestServices.GetRequiredService<ILoggerFactory>().CreateLogger("Errors");
            if (status >= 500)
            {
                logger.LogError(exception, "Unhandled error on {Path}", context.Request.Path.Value);
            }
            else
            {
                logger.LogWarning("{Status} on {Path}: {Message}", status, context.Request.Path.Value, message);
            }
            context.Response.StatusCode = status;
            context.Response.ContentType = "application/json";
            await context.Response.WriteAsync(JsonSerializer.Serialize(new
            {
                errorMessage = message,
                traceId = context.TraceIdentifier,
            }));
        }));
}
