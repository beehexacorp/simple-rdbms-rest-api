using System.Text.Json.Serialization;
using System.Threading.RateLimiting;
using MessagePack.AspNetCoreMvcFormatter;
using MessagePack.Resolvers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.FileProviders;
using Serilog;
using SimpleRDBMSRestfulAPI;
using SimpleRDBMSRestfulAPI.Fixtures;
using SimpleRDBMSRestfulAPI.Helpers;
using SimpleRDBMSRestfulAPI.Libs;
using SimpleRDBMSRestfulAPI.Middleware;
using SimpleRDBMSRestfulAPI.Security;
using SimpleRDBMSRestfulAPI.Settings;
using MyDbType = SimpleRDBMSRestfulAPI.Constants.DbType;

// A Windows service starts in System32: use the application folder for .env, data and logs
if (OperatingSystem.IsWindows() && Microsoft.Extensions.Hosting.WindowsServices.WindowsServiceHelpers.IsWindowsService())
{
    Directory.SetCurrentDirectory(AppContext.BaseDirectory);
}

DotNetEnv.Env.NoClobber().Load();

var builder = WebApplication.CreateBuilder(args);
var apiOptions = ApiOptions.FromEnvironment(builder.Environment.IsDevelopment());
var runningMode = Environment.GetEnvironmentVariable("RUNNING_MODE") ?? "ON_PREM";
MachineAESEncryptorExtensions.Configure(apiOptions.DataDirectory, runningMode);

// Console logging until the app is built; the file + SignalR sinks are added below
Log.Logger = new LoggerConfiguration().MinimumLevel.Information().WriteTo.Console().CreateLogger();
builder.Logging.ClearProviders();
builder.Logging.AddSerilog();

builder.WebHost.UseIISIntegration();
builder.WebHost.ConfigureKestrel(k => k.Limits.MaxRequestBodySize = 1 * 1024 * 1024);
if (OperatingSystem.IsWindows())
{
    builder.Host.UseWindowsService();
}

builder.Services.AddSingleton(apiOptions);
builder.Services.AddSignalR();

builder.Services
    .AddControllers()
    .AddJsonOptions(o => o.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter()))
    .AddMvcOptions(o =>
    {
        // MessagePack is offered for responses only (the dashboard uses it); request bodies are JSON
        o.OutputFormatters.Add(new MessagePackOutputFormatter(ContractlessStandardResolver.Options));
    });

if (apiOptions.EnableSwagger)
{
    builder.Services.AddEndpointsApiExplorer();
    builder.Services.AddSwaggerGen(o =>
    {
        o.SwaggerDoc("v1", new Microsoft.OpenApi.OpenApiInfo
        {
            Title = "Simple RDBMS RESTful API",
            Version = "v1",
            Description = "Read-only REST access to legacy relational databases. Send the API key in the X-API-Key header.",
            License = new Microsoft.OpenApi.OpenApiLicense { Name = "MIT", Url = new Uri("https://opensource.org/licenses/MIT") },
        });
        o.AddSecurityDefinition(ApiKeyAuthenticationHandler.SchemeName, new Microsoft.OpenApi.OpenApiSecurityScheme
        {
            Type = Microsoft.OpenApi.SecuritySchemeType.ApiKey,
            In = Microsoft.OpenApi.ParameterLocation.Header,
            Name = ApiKeyAuthenticationHandler.HeaderName,
            Description = "API key (RDBMS_API_KEY or the generated api-key.txt)",
        });
        o.AddSecurityRequirement(document => new Microsoft.OpenApi.OpenApiSecurityRequirement
        {
            [new Microsoft.OpenApi.OpenApiSecuritySchemeReference(ApiKeyAuthenticationHandler.SchemeName, document)] = [],
        });
    });
}

// Authentication: every endpoint needs the API key unless marked [AllowAnonymous]
builder.Services
    .AddAuthentication(ApiKeyAuthenticationHandler.SchemeName)
    .AddScheme<Microsoft.AspNetCore.Authentication.AuthenticationSchemeOptions, ApiKeyAuthenticationHandler>(
        ApiKeyAuthenticationHandler.SchemeName, null);
builder.Services.AddAuthorization(o =>
{
    o.FallbackPolicy = new AuthorizationPolicyBuilder().RequireAuthenticatedUser().Build();
});

// Rate limiting per client (API key if present, otherwise remote IP)
builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    o.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, string>(ctx =>
    {
        if (!ctx.Request.Path.StartsWithSegments("/api") && !ctx.Request.Path.StartsWithSegments("/notification-hub"))
        {
            return RateLimitPartition.GetNoLimiter("static");
        }
        var key = ApiKeyAuthenticationHandler.ReadKey(ctx.Request) is { } k
            ? "key:" + Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(k)))[..16]
            : "ip:" + ctx.Connection.RemoteIpAddress;
        return RateLimitPartition.GetFixedWindowLimiter(key, _ => new FixedWindowRateLimiterOptions
        {
            PermitLimit = apiOptions.RateLimitPerMinute,
            Window = TimeSpan.FromMinutes(1),
        });
    });
});

builder.Services.AddSingleton<IEnvReader, EnvReader>();
builder.Services.AddSingleton<IAppSettings, AppSettings>();
builder.Services.AddSingleton<IReadOnlySqlValidator, ReadOnlySqlValidator>();

builder.Services.AddKeyedTransient<IDataHelper, SqlAnywhereDataHelper>(MyDbType.SQL_ANYWHERE);
builder.Services.AddKeyedTransient<IDataHelper, SqlServerDataHelper>(MyDbType.SQL_SERVER);
builder.Services.AddKeyedTransient<IDataHelper, OracleDataHelper>(MyDbType.ORACLE);
builder.Services.AddKeyedTransient<IDataHelper, MySqlDataHelper>(MyDbType.MYSQL);
builder.Services.AddKeyedTransient<IDataHelper, PostgresDataHelper>(MyDbType.POSTGRES);

if (builder.Environment.IsDevelopment())
{
    var frontendPort = Environment.GetEnvironmentVariable("FRONTEND_PORT") ?? "3000";
    builder.Services.AddCors(options => options.AddPolicy("AllowFrontend", policy =>
        policy.WithOrigins($"https://localhost:{frontendPort}", $"http://localhost:{frontendPort}")
            .AllowAnyHeader()
            .AllowAnyMethod()
            .AllowCredentials()));
}

if (runningMode == "MULTITENANT")
{
    // Metadata database for connection infos (MULTITENANT mode only)
    builder.Services.AddDbContextFactory<ApplicationDbContext>(o =>
        o.UseNpgsql(MetadataDbConnectionString.Build(new EnvReader()),
            b => b.MigrationsAssembly(typeof(ApplicationDbContext).Assembly.FullName)));
}

var app = builder.Build();

Log.Logger = new LoggerConfiguration()
    .MinimumLevel.Information()
    .MinimumLevel.Override("Microsoft.AspNetCore", Serilog.Events.LogEventLevel.Warning)
    .WriteTo.Console()
    .WriteTo.File(apiOptions.LogFilePath, shared: true, flushToDiskInterval: TimeSpan.FromSeconds(1),
        rollingInterval: RollingInterval.Hour, retainedFileCountLimit: 24 * 14)
    .WriteTo.SignalR(app.Services.GetRequiredService<IHubContext<NotificationHub>>())
    .CreateLogger();

if (apiOptions.ApiKeyGenerated)
{
    // The key itself is never logged: logs are visible in the dashboard
    Log.Warning("No RDBMS_API_KEY was set. A random API key was generated and saved to {Path}. " +
                "Send it in the X-API-Key header.", Path.Join(apiOptions.DataDirectory, "api-key.txt"));
}

app.UseJsonExceptionHandler(app.Environment.IsDevelopment());

app.Use(async (context, next) =>
{
    var headers = context.Response.Headers;
    headers["X-Content-Type-Options"] = "nosniff";
    headers["X-Frame-Options"] = "DENY";
    headers["Referrer-Policy"] = "no-referrer";
    await next();
});

// Dashboard static files (public: they hold no data, every API call needs the key)
var dashboardDist = Path.Join(builder.Environment.ContentRootPath, "wwwroot", "dashboard", "dist");
if (Directory.Exists(dashboardDist))
{
    app.UseStaticFiles(new StaticFileOptions
    {
        FileProvider = new PhysicalFileProvider(dashboardDist),
        RequestPath = "/dashboard",
    });
}

if (app.Environment.IsDevelopment())
{
    app.UseCors("AllowFrontend");
}

if (apiOptions.EnableSwagger)
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseAuthentication();
app.UseRateLimiter();
app.UseMiddleware<RequestResponseLoggingMiddleware>();
app.UseAuthorization();

app.MapHub<NotificationHub>("/notification-hub");
app.MapControllers();
if (Directory.Exists(dashboardDist))
{
    app.MapFallbackToFile("/dashboard/{*path:nonfile}", "dashboard/dist/index.html").AllowAnonymous();
}

if (runningMode == "MULTITENANT")
{
    await DbMigrateFixture.ConfigureAsync(app.Services);
}

var reencrypted = await app.Services.GetRequiredService<IAppSettings>().ReencryptLegacyAsync();
if (reencrypted > 0)
{
    Log.Information("Re-encrypted {Count} stored connection(s) with AES-GCM.", reencrypted);
}

app.Lifetime.ApplicationStarted.Register(() =>
{
    foreach (var address in app.Urls)
    {
        Log.Information("Listening on {Address}", address);
    }
    Log.Information("Environment: {Environment}. Writes enabled: {Writes}. Max rows: {MaxRows}. Command timeout: {Timeout}s",
        app.Environment.EnvironmentName, apiOptions.EnableWrites, apiOptions.MaxRows, apiOptions.CommandTimeoutSeconds);
});

app.Run();

public partial class Program { }
