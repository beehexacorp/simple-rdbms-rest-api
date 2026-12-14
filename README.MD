# Simple RDBMS RESTful API

This repository holds two products for internal integration and operations teams that need HTTP access to existing relational databases:

| Product | What it does | Status |
|---|---|---|
| **Simple RDBMS data gateway** | Stores target connections encrypted on the machine, learns each schema, and serves single-table reads and writes through GraphQL and OData with cursor pages (max 1,000 rows, 30 s per command). A console manages connections, schema notes, a query playground and AI-agent (MCP) access; agents execute only where the system mode allows. Runs with zero configuration on a built-in SQLite store. | Planned (priority 1) — `gateway/`, `console/` |
| **Simple RDBMS REST API (legacy)** | Registers connections and runs entity queries, table CRUD and trusted raw SQL over HTTP, with a request-history dashboard. | Available — `src/SimpleRDBMSRestfulAPI` (unchanged by the gateway work) |

## Documentation index

Documentation follows the route **context → feature → capability**. Start at the [documentation index](docs/README.md).

| Bounded context | Capabilities | Documentation |
|---|---|---|
| System Administration | Zero-config start, system store switch, key ring, system mode, settings | [Data gateway › System Administration](docs/gateway/README.md#system-administration) |
| Connection Management | Test, save, search and filter connections; environment and policy | [Data gateway › Connection Management](docs/gateway/README.md#connection-management) |
| Schema Catalog | Analyze schemas, annotate tables and columns, SDL/CSDL | [Data gateway › Schema Catalog](docs/gateway/README.md#schema-catalog) |
| Data Access | GraphQL and OData reads and writes, cursor pagination | [Data gateway › Data Access](docs/gateway/README.md#data-access) |
| Agent Access | MCP tools, API keys, execution rule | [Data gateway › Agent Access](docs/gateway/README.md#agent-access) |
| Console | Setup wizard, connections, schema explorer, playground, MCP install | [Data gateway › Console](docs/gateway/README.md#console) |
| Legacy REST API | Connections, schema discovery, entity query and CRUD, raw SQL, operations, compatibility | [Legacy section below](#legacy-simple-rdbms-rest-api) · [Legacy docs](docs/README.md#legacy-simple-rdbms-rest-api) |

## Legacy: Simple RDBMS REST API

<a id="introduction"></a>

Simple RDBMS REST API lets internal integration and operations teams connect applications to existing relational databases through HTTP. Register a database connection, use its ID to browse or query data, and inspect service activity in the dashboard.

### Security Considerations

Run the service on a private network for trusted operators. See the [security policy](SECURITY.md) for deployment guidance and private vulnerability reporting. Restrict access through your organization's VPN, tunnel, or network controls. The current API has no built-in application authentication, and its SQL filter does not reliably enforce a CRUD-only boundary. Give each target database connection the minimum permissions it needs. Treat request logs and the dashboard as sensitive because logs can contain request and response data, including credentials.

**Using the SQL endpoints.** Follow the [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md):

1. Use the product only privately, with trust: an internal team, or an owner who exposes a connection to a third party they trust.
2. Control the queries: do not let any caller run any SQL, and have a person review each query against its purpose before it is used in production.

<a id="pre-requisites"></a>
<a id="installation"></a>
<a id="windows-iis-or-windows-service"></a>
<a id="linuxmacos-nginx"></a>

### Quick Start

Use the [PostgreSQL demo](examples/postgresql/README.md) to run the API and a disposable database on your machine. From the repository root:

```sh
docker compose -f examples/postgresql/compose.yaml up --build -d
python3 examples/postgresql/smoke.py
```

The smoke check loads the dashboard, saves a target connection, and reads a sample record. Explore the API at `http://127.0.0.1:5080/swagger`.

For a contributor setup, follow [Run from Source](docs/ServiceOperations.md#run-from-source). For packaged builds, see [GitHub Releases](https://github.com/beehexacorp/simple-rdbms-rest-api/releases) and the [deployment guide](docs/ServiceOperations.md#deployment-and-configuration).

<a id="key-features"></a>
<a id="api-endpoints"></a>

### What You Can Do

| Capability | Where to start |
|---|---|
| Manage database connections | [Test, register, and look up a connection](docs/DatabaseAccess.md#connection-management) |
| Discover schemas and tables | [Browse tables and inspect fields](docs/DatabaseAccess.md#schema-discovery) |
| <a id="1-entity-query"></a>Query and modify records | [Use an entity query or a table CRUD route](docs/DatabaseAccess.md#entity-query-and-crud) |
| <a id="2-sql-query"></a>Submit trusted SQL | [Use the raw SQL request contract](docs/DatabaseAccess.md#raw-sql-query) |
| <a id="3-dashboard"></a>Monitor the service | [Open the dashboard and read request history](docs/ServiceOperations.md#dashboard-and-request-history) |

### Database Compatibility

The service registers PostgreSQL, SQL Server, SAP SQL Anywhere, MySQL, and Oracle. Check the [engine-by-capability matrix](docs/DatabaseCompatibility.md) for implemented paths, gaps, and driver requirements before choosing an endpoint.

<a id="table-of-contents"></a>

### Documentation

Start with the [documentation index](docs/README.md) to find API entry points, deployment settings, compatibility, and implementation references.

### Product Roadmap

The **data gateway** (GraphQL and OData) is priority 1; the dialect order is Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012 and later → SQL Server 2008. The **SQL endpoints** stay supported for legacy systems and have their own plan: SQL Analysis (SQL text to AST for security rules), SQL allowlist management, query blocking and suspension, rate limiting, query telemetry, monitoring and Beehexa IAM integration. See the [Product Roadmap](docs/ProductRoadmap.md).

## Contributing

Read the [contribution guide](CONTRIBUTING.md) for setup, test commands, and what to include in a pull request. Follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

[MIT](LICENSE)

## About and Contact

Developed by [Beehexa](https://www.beehexa.com/). General questions and feedback can go to [hello@beehexa.com](mailto:hello@beehexa.com).
