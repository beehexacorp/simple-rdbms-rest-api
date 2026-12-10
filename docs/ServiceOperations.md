# Service Operations

Use these instructions to run the API locally, prepare its deployment, and inspect activity. The service requires a PostgreSQL metadata database before it can accept requests. Register target databases separately through [Connection Management](DatabaseAccess.md#connection-management).

## Run Locally

1. Install the .NET 8 SDK, Node.js, and npm. The dashboard lockfile and repository Dockerfile use npm. Ensure NuGet can resolve the HexaSync packages from the sources in the [project's NuGet config](../src/SimpleRDBMSRestfulAPI/nuget.config). Supply package credentials through your development environment if the feed requires them.
2. Start a disposable PostgreSQL instance for metadata. Use the [service environment template](../src/SimpleRDBMSRestfulAPI/.env.example) to configure a local `.env` in `src/SimpleRDBMSRestfulAPI/`. Use the template for variable names. Replace every sample host, database, and credential with values for your disposable instance before startup. Set `RUNNING_MODE=ON_PREM` for file-backed target connection storage. Provide a local `RDBMS_API_SERVICE_SECRET` before saving a target connection. Keep the environment file outside version control.
3. Follow the [Quick Start](../README.MD#quick-start) from the repository root. Build `wwwroot/dashboard/dist` before startup because ASP.NET Core opens that directory when configuring file serving.
4. Confirm that `GET /api/connection/db-type` succeeds. Open `/swagger` to inspect routes and `/dashboard` to use the operator UI. To exercise a data read, [register a separate test target connection](DatabaseAccess.md#connection-management) with read-only credentials.

If restore reports `NU1603` followed by `NU1202`, check that a configured feed supplies the declared HexaSync `1.8.25` dependencies for .NET 8. A newer package built for .NET 10 cannot be used by this project.

If startup fails before it listens, check the metadata connection, its migration permissions, and the dashboard build output. A successful engine-list request confirms the API is responding. A target connection test is a separate check.

## Deployment and Configuration

The [startup fixture](../src/SimpleRDBMSRestfulAPI/Fixtures/DbMigrateFixture.cs) connects to the `postgres` database on the metadata instance. If the configured metadata database is absent, the fixture attempts to create it. It installs the required PostgreSQL extensions and applies migrations before the API listens. Provision an account with access to `postgres` and the privileges required to initialize the metadata database. When the database is precreated, the account can use that database without the database-creation privilege. Keep these credentials separate from the accounts used for target databases.

| Running mode | Storage for saved target connections |
|---|---|
| `ON_PREM` or default | Uses `credentials.enc` in the process working directory. The stored connection strings are encrypted by the application. |
| `MULTITENANT` | Uses the service's PostgreSQL connection store. The running mode selects storage. Access to this deployment still relies on the [private network boundary](../README.MD#security-considerations). |

[AppSettings source](../src/SimpleRDBMSRestfulAPI/Settings/AppSettings.cs) · [ASP.NET Core startup](../src/SimpleRDBMSRestfulAPI/Program.cs)

### Packaging

- The [container build](../.dockerfile) compiles the Vue dashboard and copies its assets into the final .NET 8 image. Node.js is used at build time.
- The [release workflow](../.github/workflows/ci.yaml) defines `linux-x64`, `win-x64`, and `osx-x64` archive targets. Check the chosen archive for the dashboard assets and any host-specific files before running it. The project suppresses content copying during publish, while the container build copies dashboard assets explicitly.
- Windows hosting code enables Windows Service and IIS integration. Configure the actual hosting settings for your environment and keep the service on a trusted network. For ODBC targets, provision the compatible host driver separately. [Hosting source](../src/SimpleRDBMSRestfulAPI/Program.cs) · [Database compatibility](DatabaseCompatibility.md)

## Dashboard and Request History

ASP.NET Core serves the built Vue dashboard at `/dashboard` and maps its client routes to the dashboard's index page. Live notifications use `/notification-hub`. See the [dashboard source](../src/SimpleRDBMSRestfulAPI/wwwroot/dashboard) and [host routing](../src/SimpleRDBMSRestfulAPI/Program.cs).

| Task | HTTP entry point |
|---|---|
| List history log files for a UTC date | `GET /api/history/logs` with `ts` in Unix milliseconds |
| Read a log file | `GET /api/history/log-detail` with the `fn` file name from the history list |
| Download a log file | `GET /api/history/download` with the `fn` file name from the history list |

Keep history and live logs available only to authorized operators. Request and response bodies may contain credentials and sensitive records. [History routes](../src/SimpleRDBMSRestfulAPI/Controllers/HistoryController.cs) · [Request and response logging](../src/SimpleRDBMSRestfulAPI/Middleware/RequestResponseLoggingMiddleware.cs)
