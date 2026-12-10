using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using System.Text.Encodings.Web;
using Microsoft.AspNetCore.Authentication;
using Microsoft.Extensions.Options;

namespace SimpleRDBMSRestfulAPI.Security;

/// <summary>
/// API key authentication. The key is accepted from the X-API-Key header or
/// "Authorization: Bearer &lt;key&gt;"; for the SignalR hub (browsers cannot set headers on
/// WebSockets) also from the access_token query parameter.
/// </summary>
public sealed class ApiKeyAuthenticationHandler(
    IOptionsMonitor<AuthenticationSchemeOptions> options,
    ILoggerFactory logger,
    UrlEncoder encoder,
    ApiOptions apiOptions)
    : AuthenticationHandler<AuthenticationSchemeOptions>(options, logger, encoder)
{
    public const string SchemeName = "ApiKey";
    public const string HeaderName = "X-API-Key";

    private readonly byte[] _expectedHash = SHA256.HashData(Encoding.UTF8.GetBytes(apiOptions.ApiKey));

    protected override Task<AuthenticateResult> HandleAuthenticateAsync()
    {
        var provided = ReadKey(Request);
        if (provided == null)
        {
            return Task.FromResult(AuthenticateResult.NoResult());
        }

        var providedHash = SHA256.HashData(Encoding.UTF8.GetBytes(provided));
        if (!CryptographicOperations.FixedTimeEquals(providedHash, _expectedHash))
        {
            return Task.FromResult(AuthenticateResult.Fail("Invalid API key."));
        }

        var identity = new ClaimsIdentity([new Claim(ClaimTypes.Name, "api-key")], SchemeName);
        return Task.FromResult(AuthenticateResult.Success(
            new AuthenticationTicket(new ClaimsPrincipal(identity), SchemeName)));
    }

    protected override async Task HandleChallengeAsync(AuthenticationProperties properties)
    {
        Response.StatusCode = StatusCodes.Status401Unauthorized;
        Response.Headers.WWWAuthenticate = $"{SchemeName} header=\"{HeaderName}\"";
        Response.ContentType = "application/json";
        await Response.WriteAsync("{\"errorMessage\":\"A valid API key is required (X-API-Key header).\"}");
    }

    public static string? ReadKey(HttpRequest request)
    {
        if (request.Headers.TryGetValue(HeaderName, out var header) && !string.IsNullOrWhiteSpace(header))
        {
            return header.ToString().Trim();
        }

        var authorization = request.Headers.Authorization.ToString();
        if (authorization.StartsWith("Bearer ", StringComparison.OrdinalIgnoreCase))
        {
            return authorization["Bearer ".Length..].Trim();
        }

        if (request.Path.StartsWithSegments("/notification-hub")
            && request.Query.TryGetValue("access_token", out var token)
            && !string.IsNullOrWhiteSpace(token))
        {
            return token.ToString();
        }

        return null;
    }
}
