# Simple RDBMS RESTful API

<a id="introduction"></a>

Simple RDBMS REST API lets internal integration and operations teams connect applications to existing relational databases through HTTP. Register a database connection, use its ID to browse or query data, and inspect service activity in the dashboard.

## Security Considerations

Run the service on a private network for trusted operators. Restrict access through your organization's VPN, tunnel, or network controls. The current API has no built-in application authentication, and its SQL filter does not reliably enforce a CRUD-only boundary. Give each target database connection the minimum permissions it needs. Treat request logs and the dashboard as sensitive because logs can contain request and response data, including credentials.

<a id="pre-requisites"></a>
<a id="installation"></a>
<a id="windows-iis-or-windows-service"></a>
<a id="linuxmacos-nginx"></a>

## Quick Start

From a source checkout, use the .NET 8 SDK, Node.js with npm, access to the NuGet sources required by the project, and a disposable PostgreSQL instance for service metadata. Configure the metadata connection before starting. Startup applies extensions and migrations even in `ON_PREM` mode. See the [local setup steps](docs/ServiceOperations.md#run-locally) for required settings and privileges.

From the repository root:

```sh
cd src/SimpleRDBMSRestfulAPI
(cd wwwroot/dashboard && npm ci && npm run build)
dotnet restore --configfile nuget.config
dotnet build --no-restore
dotnet run --no-build --no-launch-profile -- --urls http://127.0.0.1:5080
```

Keep the service running and open `http://127.0.0.1:5080/swagger`, or use another terminal:

```sh
curl --fail --silent --show-error http://127.0.0.1:5080/api/connection/db-type
```

A JSON object listing engine identifiers confirms the API is responding. This endpoint does not test a target database connection. To make your first data request, [register and test a target connection](docs/DatabaseAccess.md#connection-management).

<a id="key-features"></a>
<a id="api-endpoints"></a>

## What You Can Do

| Capability | Where to start |
|---|---|
| Manage database connections | [Test, register, and look up a connection](docs/DatabaseAccess.md#connection-management) |
| Discover schemas and tables | [Browse tables and inspect fields](docs/DatabaseAccess.md#schema-discovery) |
| <a id="1-entity-query"></a>Query and modify records | [Use an entity query or a table CRUD route](docs/DatabaseAccess.md#entity-query-and-crud) |
| <a id="2-sql-query"></a>Submit trusted SQL | [Use the raw SQL request contract](docs/DatabaseAccess.md#raw-sql-query) |
| <a id="3-dashboard"></a>Monitor the service | [Open the dashboard and read request history](docs/ServiceOperations.md#dashboard-and-request-history) |

## Database Compatibility

The service registers PostgreSQL, SQL Server, SAP SQL Anywhere, MySQL, and Oracle. Check the [engine-by-capability matrix](docs/DatabaseCompatibility.md) for implemented paths, gaps, and driver requirements before choosing an endpoint.

<a id="table-of-contents"></a>

## Documentation

Start with the [documentation index](docs/README.md) to find API entry points, deployment settings, compatibility, and implementation references.

## Next Plans

The proposed standalone SQL analyzer starts with **PostgreSQL 18.6** and **SAP SQL Anywhere 17.0 SP01**. The design separates dialect analysis and its CRUD evaluation from execution decisions in the REST API. See the [plan and qualification gates](docs/NextPlans.md).

## Contributing

Open a pull request with the user-facing change, affected engine or capability, and verification evidence. Write source comments, user-facing text, and documentation in English. Follow the [code of conduct](CODE_OF_CONDUCT.md).

## License

[MIT](LICENSE)

## About and Contact

Developed by [Beehexa](https://www.beehexa.com/). General questions and feedback can go to [hello@beehexa.com](mailto:hello@beehexa.com).
