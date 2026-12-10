# Simple RDBMS RESTful API

<a id="introduction"></a>

Simple RDBMS REST API lets internal integration and operations teams connect applications to existing relational databases through HTTP. Register a database connection, use its ID to browse or query data, and inspect service activity in the dashboard.

## Security Considerations

Run the service on a private network for trusted operators. See the [security policy](SECURITY.md) for deployment guidance and private vulnerability reporting. Restrict access through your organization's VPN, tunnel, or network controls. The current API has no built-in application authentication, and its SQL filter does not reliably enforce a CRUD-only boundary. Give each target database connection the minimum permissions it needs. Treat request logs and the dashboard as sensitive because logs can contain request and response data, including credentials.

<a id="pre-requisites"></a>
<a id="installation"></a>
<a id="windows-iis-or-windows-service"></a>
<a id="linuxmacos-nginx"></a>

## Quick Start

Use the [PostgreSQL demo](examples/postgresql/README.md) to run the API and a disposable database on your machine. From the repository root:

```sh
docker compose -f examples/postgresql/compose.yaml up --build -d
python3 examples/postgresql/smoke.py
```

The smoke check loads the dashboard, saves a target connection, and reads a sample record. Explore the API at `http://127.0.0.1:5080/swagger`.

For a contributor setup, follow [Run from Source](docs/ServiceOperations.md#run-from-source). For packaged builds, see [GitHub Releases](https://github.com/beehexacorp/simple-rdbms-rest-api/releases) and the [deployment guide](docs/ServiceOperations.md#deployment-and-configuration).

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

Read the [contribution guide](CONTRIBUTING.md) for setup, test commands, and what to include in a pull request. Follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

[MIT](LICENSE)

## About and Contact

Developed by [Beehexa](https://www.beehexa.com/). General questions and feedback can go to [hello@beehexa.com](mailto:hello@beehexa.com).
