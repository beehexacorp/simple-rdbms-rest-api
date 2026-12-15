# Service Operations

Use these instructions to run the API, configure connection storage, and inspect operator activity. Register target databases through [Connection Management](DatabaseAccess.md#connection-management).

## Run from Source

<a id="run-locally"></a>

Install [.NET 10 SDK](../global.json), [Node.js 22](../.node-version), and npm. The API restores from NuGet.org. Build the dashboard before starting the service.

From the repository root:

```sh
(cd src/SimpleRDBMSRestfulAPI/wwwroot/dashboard && npm ci && npm run build)
cd src/SimpleRDBMSRestfulAPI
dotnet restore --configfile nuget.config
dotnet run --no-restore --no-launch-profile -- --urls http://127.0.0.1:5080
```

Open `http://127.0.0.1:5080/swagger` or call `GET /api/connection/db-type`. This confirms the API is responding. To verify a real connection and data read, use the [PostgreSQL demo](../examples/postgresql/README.md).

## Deployment and Configuration

<a id="choose-the-running-mode"></a>

The `RUNNING_MODE` setting decides where saved target connections live.

| Running mode | Storage for saved target connections | Required settings |
|---|---|---|
| `ON_PREM` or default | Uses `credentials.enc` in the process working directory. The application uses the host identity to encrypt the stored connection strings. | Preserve the working directory and host identity when replacing an instance. |
| `MULTITENANT` | Uses a PostgreSQL metadata database; the service provisions it and applies migrations at startup. | Set a full `HEXASYNC_DB_CONNECTION` (or `HEXASYNC_DB_HOST`, `HEXASYNC_DB_NAME` and related parts) and provide a stable `RDBMS_API_SERVICE_SECRET` before registering connections. |

In `MULTITENANT`, the [migration fixture](../src/SimpleRDBMSRestfulAPI/Fixtures/DbMigrateFixture.cs) connects to the maintenance database `postgres`, provisions the metadata database when it is missing, installs the required extensions, and applies migrations. If the metadata database already exists, the account needs permissions for the required extensions and migrations. Optional `HEXASYNC_SLAVE_DB_CONNECTION`, `HEXASYNC_SLAVE_DB_HOST`, and `HEXASYNC_SLAVE_DB_PORT` settings route metadata reads to a replica. At startup the service loads a `.env` file from its working directory into the environment. It then reads each setting from a local `hss-secrets/` file or a mounted `/run/secrets/` file with the setting's name before falling back to the environment variable. Follow the [environment template](../src/SimpleRDBMSRestfulAPI/.env.example) and the [private network requirements](../SECURITY.md#deployment-boundary).

### Build and Run the Container Image

The [Dockerfile](../Dockerfile) builds the dashboard with Node.js 22, publishes the API with the .NET 10 SDK, and runs it on the ASP.NET Core 10 runtime as a non-root user from `/data`, listening on port 5000. From the repository root:

```sh
docker build -t simple-rdbms-api .
docker run -d -p 127.0.0.1:5080:5000 \
  -e RUNNING_MODE=MULTITENANT \
  -e HEXASYNC_DB_CONNECTION='Host=<metadata-host>;Database=<metadata-db>;Username=<user>;Password=<password>' \
  -e RDBMS_API_SERVICE_SECRET='<stable-secret>' \
  simple-rdbms-api
```

These settings mirror the [demo compose file](../examples/postgresql/compose.yaml). Publish the HTTP port only to loopback or the approved private network. Mount a writable volume at `/data` if you need to keep local connection files or logs. The image installs the `unixodbc` driver manager only; for SAP SQL Anywhere and Oracle, add the vendor ODBC driver in a derived image.

### Packaging

<a id="packaged-builds-and-windows-hosting"></a>

- [GitHub Releases](https://github.com/beehexacorp/simple-rdbms-rest-api/releases) publishes platform-specific archives. Releases produced by the current [release workflow](../.github/workflows/ci.yaml) bundle the dashboard and runtime, with the published version and platform listed in the archive filename.
- Windows hosting supports Windows Service and IIS integration. For SAP SQL Anywhere and Oracle, install the required ODBC driver on the deployment host or in your derived container image.

[Release verification](Releasing.md) · [Engine and driver compatibility](DatabaseCompatibility.md)

## Dashboard and Request History

ASP.NET Core serves the built Vue dashboard at `/dashboard` and maps its client routes to the dashboard's index page. Live notifications use `/notification-hub`. See the [dashboard source](../src/SimpleRDBMSRestfulAPI/wwwroot/dashboard) and [host routing](../src/SimpleRDBMSRestfulAPI/Program.cs).

| Task | HTTP entry point |
|---|---|
| List history log files for a UTC date | `GET /api/history/logs` with `ts` in Unix milliseconds |
| Read a log file | `GET /api/history/log-detail` with the `fn` file name from the history list |
| Download a log file | `GET /api/history/download` with the `fn` file name from the history list |

Keep history and live logs available only to authorized operators. Request and response bodies may contain credentials and sensitive records. [History routes](../src/SimpleRDBMSRestfulAPI/Controllers/HistoryController.cs) · [Request and response logging](../src/SimpleRDBMSRestfulAPI/Middleware/RequestResponseLoggingMiddleware.cs)
