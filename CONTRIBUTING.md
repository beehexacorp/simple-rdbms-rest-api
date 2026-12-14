# Contributing

Simple RDBMS REST API accepts bug fixes, tests, documentation, and improvements to its API, dashboard, database adapters, and SQL analysis specifications. Use English in repository content and GitHub discussions.

## Set up a development checkout

Use the [.NET SDK version policy](global.json), [Node.js major](.node-version), and npm. Follow the [source quick start](docs/ServiceOperations.md#run-from-source). Restore uses NuGet.org and the committed npm lockfile. The [PostgreSQL demo](examples/postgresql/README.md) uses a disposable database and a read-only target account.

## Find the area to change

| Area | Starting point |
| --- | --- |
| API and engine adapters | [Service source](src/SimpleRDBMSRestfulAPI) and [database access](docs/DatabaseAccess.md) |
| Dashboard | [Vue source](src/SimpleRDBMSRestfulAPI/wwwroot/dashboard) and [operator documentation](docs/ServiceOperations.md#dashboard-and-request-history) |
| SQL analysis | [Dialect parser specification](dialect-parser/README.md) and [acceptance gates](docs/NextPlans.md#sql-analysis-deferred) |
| Release and deployment | [Release guide](docs/Releasing.md) |

Keep customer data, internal profiles, credentials, and proprietary drivers out of examples and test fixtures. Use generated data and the [private reporting channel](SECURITY.md#reporting-a-vulnerability) for security issues.

## Verify a pull request

From the root, build the dashboard before running the backend tests. The API serves the compiled dashboard during its startup test.

```sh
(cd src/SimpleRDBMSRestfulAPI/wwwroot/dashboard && npm ci && npm run test:unit -- --run && npm run build)
dotnet restore src/SimpleRDBMSRestfulAPI.sln --configfile src/SimpleRDBMSRestfulAPI/nuget.config
dotnet test src/SimpleRDBMSRestfulAPI.sln --no-restore
```

Add the smallest test that covers a changed contract. For a database adapter change, include the engine and driver versions and state which operations you ran. Link the affected capability document and summarize the verification in the pull request. Maintainers follow the [Code of Conduct](CODE_OF_CONDUCT.md) when reviewing and discussing contributions.
