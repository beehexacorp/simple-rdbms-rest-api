# Simple RDBMS RESTful API

## Introduction

Simple RDBMS gives internal integration and operations teams HTTP access to existing relational databases, so an application can read and change data without its own database driver. Today the **legacy Simple RDBMS REST API** registers a database connection, lets callers browse, query and change data through that connection's ID, and shows service activity in a dashboard. The planned **Simple RDBMS data gateway** will replace caller-written SQL with standard GraphQL and OData endpoints that generate their own parameterized SQL. This repository holds both products:

| Product | What it does | Status |
|---|---|---|
| **Simple RDBMS data gateway** | Stores target connections encrypted on the machine, learns each schema, and serves single-table reads and writes through GraphQL and OData with cursor pages (max 1,000 rows, 30 s per command). A console manages connections, schema notes and a query playground. Runs with zero configuration on a built-in SQLite store. Release 1 supports PostgreSQL, then Firebird; AI-agent (MCP) access is on the [product roadmap](docs/ProductRoadmap.md#mcp-agent-access). | 📝 Planned, not started (priority 1) — `gateway/`, `console/` |
| **Simple RDBMS REST API (legacy)** | Registers connections and runs entity queries, table CRUD and trusted raw SQL over HTTP, with a request-history dashboard. | ✅ Available — `src/SimpleRDBMSRestfulAPI` (unchanged by the gateway work) |

### Why Simple RDBMS

**Ship the client app, not another backend.** A business in its early stage usually needs a client application that serves its domain: an order screen, a stock dashboard, an integration with a partner system. Writing and operating a custom backend for every database it touches delays that work. Simple RDBMS is the backend you do not have to write: install it next to the database, register a connection, and the client app reads and writes data over HTTP right away.

| Without Simple RDBMS | With Simple RDBMS |
|---|---|
| Design, code, test and deploy a backend API for each database before the client app can show any data | Install one service, register a connection, call HTTP endpoints the same day |
| Database drivers, connection handling and SQL plumbing in every app | One service holds the connections; apps only speak HTTP and JSON |
| Team time goes to infrastructure | Team time goes to the client app and the business domain |

**Secure enough for its deployment model.** Simple RDBMS is installed behind a private network boundary, such as a [Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/) (`cloudflared`) or a VPN, and is never exposed directly to the internet. Only trusted callers reach it: your internal team, or a third party you trust. The [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md) adds reviewed queries, and the planned [SQL Analysis](bmad-output/initiative-sql-analysis/initiative-sql-analysis.md) controls parse and check every query. The service itself has no built-in user authentication, so the network boundary is a requirement, not an option (see [Security Considerations](#security-considerations)).

```mermaid
flowchart LR
  APP["Client app<br/>(your business domain)"] -->|HTTPS| EDGE["Cloudflare Tunnel or VPN<br/>(private access)"]
  EDGE --> SR["Simple RDBMS<br/>(REST API today, data gateway planned)"]
  SR --> DB[("Existing database<br/>PostgreSQL, SQL Server, MySQL,<br/>Oracle, SAP SQL Anywhere")]
```

**Starts fast.** One service, one connection registration, and no backend project to build. This fits a business that wants working data access now and a custom backend only later.

**When to build a custom backend instead.** Choose a custom backend when the requirements are complex: multi-step business transactions, domain rules that must run on the server, fine-grained per-user authorization, or public internet exposure. Simple RDBMS covers direct data access for trusted callers; it does not replace domain logic.

The rest of this page covers the legacy REST API, which is the product you can run today. The data gateway is described in the [Product Roadmap](#product-roadmap) and the [data gateway documentation](docs/gateway/README.md).

## Prerequisites

<a id="pre-requisites"></a>
<a id="legacy-simple-rdbms-rest-api"></a>

| You need | Version or detail | Needed for | Source |
|---|---|---|---|
| .NET SDK | 10.0.100, rolling forward to the latest feature band; no prereleases | Building and running from source | [`global.json`](global.json) |
| Node.js and npm | Node.js 22 | Building the dashboard from source | [`.node-version`](.node-version) |
| Docker with Docker Compose | Any current version | The PostgreSQL demo and the container image | [`Dockerfile`](Dockerfile) · [demo compose file](examples/postgresql/compose.yaml) |
| Python 3 | Standard library only | The demo smoke check | [`smoke.py`](examples/postgresql/smoke.py) |
| A target database | PostgreSQL, SQL Server, SAP SQL Anywhere, MySQL or Oracle; each engine implements a different set of operations | Any data call | [Database compatibility](docs/DatabaseCompatibility.md) |
| An ODBC driver | The vendor's ODBC driver and the host's driver manager | SAP SQL Anywhere and Oracle targets only | [Database compatibility](docs/DatabaseCompatibility.md) |
| A PostgreSQL metadata database | A PostgreSQL account that can create the database or has permissions for its extensions and migrations | `MULTITENANT` mode only | [Deployment and configuration](docs/ServiceOperations.md#deployment-and-configuration) |
| A private network | A VPN, tunnel or network controls that admit only trusted operators | Every deployment; the API has no built-in authentication | [Security policy](SECURITY.md#deployment-boundary) |

The tested configuration is PostgreSQL 18 with the Npgsql version pinned in the [API project file](src/SimpleRDBMSRestfulAPI/SimpleRDBMSRestfulAPI.csproj); the demo smoke check passed with PostgreSQL 18.6 and Npgsql 10.0.4. Other engine and driver versions need their own qualification ([Tested configuration](docs/DatabaseCompatibility.md#tested-configuration)).

## Installation

<a id="installation"></a>

Choose one way to run the API:

| Goal | Path | Result |
|---|---|---|
| Try the API with sample data in a few minutes | [Quick Start](#quick-start) | API on `http://127.0.0.1:5080` with a disposable PostgreSQL database and a saved sample connection |
| Change or debug the code | [Run from source](#run-from-source) | API on `http://127.0.0.1:5080`, dashboard built locally |
| Deploy a container | [Build and run the container image](#build-and-run-the-container-image) | API in a container on port 5000, published where you choose |
| Deploy a packaged build | [Packaged builds and Windows hosting](#packaged-builds-and-windows-hosting) | Platform archive from GitHub Releases |

### Quick Start

Use the [PostgreSQL demo](examples/postgresql/README.md) to run the API and a disposable database on your machine. From the repository root:

```sh
docker compose -f examples/postgresql/compose.yaml up --build -d
python3 examples/postgresql/smoke.py
```

The smoke check loads the dashboard, saves a target connection, and reads a sample record. Explore the API at `http://127.0.0.1:5080/swagger` and the dashboard at `http://127.0.0.1:5080/dashboard/`. To discard the sample database and stop the services, run `docker compose -f examples/postgresql/compose.yaml down --volumes`.

### Run from Source

For a contributor setup, follow [Run from Source](docs/ServiceOperations.md#run-from-source). From the repository root:

```sh
(cd src/SimpleRDBMSRestfulAPI/wwwroot/dashboard && npm ci && npm run build)
cd src/SimpleRDBMSRestfulAPI
dotnet restore --configfile nuget.config
dotnet run --no-restore --no-launch-profile -- --urls http://127.0.0.1:5080
```

Open `http://127.0.0.1:5080/swagger` or call `GET /api/connection/db-type` to confirm the API responds. The [contribution guide](CONTRIBUTING.md#verify-a-pull-request) lists the test commands.

### Build and Run the Container Image

The [Dockerfile](Dockerfile) builds the dashboard with Node.js 22, publishes the API with the .NET 10 SDK, and runs it on the ASP.NET Core 10 runtime as a non-root user from `/data`, listening on port 5000. From the repository root:

```sh
docker build -t simple-rdbms-api .
docker run -d -p 127.0.0.1:5080:5000 \
  -e RUNNING_MODE=MULTITENANT \
  -e HEXASYNC_DB_CONNECTION='Host=<metadata-host>;Database=<metadata-db>;Username=<user>;Password=<password>' \
  -e RDBMS_API_SERVICE_SECRET='<stable-secret>' \
  simple-rdbms-api
```

These settings mirror the [demo compose file](examples/postgresql/compose.yaml). Publish the HTTP port only to loopback or the approved private network. Mount a writable volume at `/data` if you need to keep local connection files or logs. The image installs the `unixodbc` driver manager only; for SAP SQL Anywhere and Oracle, add the vendor ODBC driver in a derived image.

### Choose the Running Mode

The `RUNNING_MODE` setting decides where saved target connections live. The service reads settings from a `.env` file in its working directory, from `hss-secrets/` and `/run/secrets/` files, and from environment variables. Start from the [environment template](src/SimpleRDBMSRestfulAPI/.env.example).

| Running mode | Storage for saved target connections | Required settings |
|---|---|---|
| `ON_PREM` or default | `credentials.enc` in the process working directory, encrypted with the host identity | Preserve the working directory and host identity when you replace an instance |
| `MULTITENANT` | A PostgreSQL metadata database; the service provisions it and applies migrations at startup | `HEXASYNC_DB_CONNECTION` (or `HEXASYNC_DB_HOST`, `HEXASYNC_DB_NAME` and related parts) and a stable `RDBMS_API_SERVICE_SECRET` |

Optional `HEXASYNC_SLAVE_DB_*` settings route metadata reads to a replica. Details: [Deployment and configuration](docs/ServiceOperations.md#deployment-and-configuration).

### Packaged Builds and Windows Hosting

<a id="windows-iis-or-windows-service"></a>
<a id="linuxmacos-nginx"></a>

[GitHub Releases](https://github.com/beehexacorp/simple-rdbms-rest-api/releases) publishes platform-specific archives that bundle the dashboard and runtime. On Windows, the service supports Windows Service and IIS hosting. See the [deployment guide](docs/ServiceOperations.md#deployment-and-configuration) and [release verification](docs/Releasing.md).

## Usage Guidelines

<a id="key-features"></a>
<a id="api-endpoints"></a>

Every data operation starts from a saved connection. An operator registers a target database once, receives its `connectionId`, and then uses that ID in every schema, query and SQL route. The dashboard records each request.

```mermaid
flowchart LR
  A["Operator tests a connection<br/>POST /api/connection/connect"] --> B["Operator saves it<br/>POST /api/connection"]
  B --> C["API returns the connectionId"]
  C --> D["Schema discovery<br/>GET /api/entity/{connectionId}/tables"]
  C --> E["Entity query<br/>POST /api/entity/{connectionId}/query"]
  C --> F["Table CRUD<br/>/api/entity/{connectionId}/tables/{tableName}"]
  C --> G["Raw SQL<br/>POST /api/sql/{connectionId}/query"]
  D & E & F & G --> H["Operator reviews request history<br/>/dashboard"]
```

| Capability | Where to start |
|---|---|
| Manage database connections | [Test, register, and look up a connection](docs/DatabaseAccess.md#connection-management) |
| Discover schemas and tables | [Browse tables and inspect fields](docs/DatabaseAccess.md#schema-discovery) |
| <a id="1-entity-query"></a>Query and modify records | [Use an entity query or a table CRUD route](docs/DatabaseAccess.md#entity-query-and-crud) |
| <a id="2-sql-query"></a>Submit trusted SQL | [Use the raw SQL request contract](docs/DatabaseAccess.md#raw-sql-query) under the [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md) |
| <a id="3-dashboard"></a>Monitor the service | [Open the dashboard and read request history](docs/ServiceOperations.md#dashboard-and-request-history) |

### Register a Connection

Send the engine name and the connection string. The API tests the target before it saves the connection and returns the saved record with its `id`, which is the `connectionId` for later calls. `GET /api/connection/db-type` lists the engine names.

```sh
curl -X POST http://127.0.0.1:5080/api/connection \
  -H 'Content-Type: application/json' \
  -d '{"dbType":"POSTGRES","connectionString":"Host=<host>;Port=5432;Database=<db>;Username=<user>;Password=<password>"}'
```

Give each connection a database account with only the privileges it needs. Contract: [Connection Management](docs/DatabaseAccess.md#connection-management).

### Query Records

`POST /api/entity/{connectionId}/query` builds a query from a table name, fields, conditions and parameters. Pagination parameters depend on the engine: PostgreSQL requires `limit` and `offset`, and SAP SQL Anywhere requires `top` and `startAt`. The dedicated routes on `/api/entity/{connectionId}/tables/{tableName}` read, insert, update and delete records; SQL Server implements all four methods. Contract and examples: [Entity Query and CRUD](docs/DatabaseAccess.md#entity-query-and-crud).

### Submit Trusted SQL

`POST /api/sql/{connectionId}/query` accepts a `query` string and a separate `params` object, and sends caller-written SQL to the target database after a limited validation step. Use it only as the [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md) allows: privately, for trusted parties, with every production query reviewed against its purpose. Pass every value as a parameter, for example `WHERE id = @id` with `"params": {"id": 1}`. Contract: [Raw SQL Query](docs/DatabaseAccess.md#raw-sql-query).

```mermaid
sequenceDiagram
  participant Caller
  participant API as Simple RDBMS REST API
  participant DB as Target database
  Caller->>API: POST /api/sql/{connectionId}/query with query and params
  API->>API: URL-decode the query and run the SQL filter
  alt The filter matches a forbidden pattern
    API-->>Caller: 400 with errorMessage
  else The filter passes
    API->>DB: Execute the query with the bound params
    DB-->>API: Rows
    API-->>Caller: 200 with rows
  end
```

### Monitor Requests in the Dashboard

The service serves its Vue dashboard at `/dashboard` and pushes live log notifications through `/notification-hub`. The history routes under `/api/history` list, read and download the request log files. Logs can hold credentials and sensitive records, so keep them for authorized operators only. Details: [Dashboard and Request History](docs/ServiceOperations.md#dashboard-and-request-history).

### Database Compatibility

The service registers PostgreSQL, SQL Server, SAP SQL Anywhere, MySQL, and Oracle. Check the [engine-by-capability matrix](docs/DatabaseCompatibility.md) for implemented paths, gaps, and driver requirements before choosing an endpoint.

## Security Considerations

Run the service on a private network for trusted operators. See the [security policy](SECURITY.md) for deployment guidance and private vulnerability reporting. Restrict access through your organization's VPN, tunnel, or network controls. The current API has no built-in application authentication, and its SQL filter does not reliably enforce a CRUD-only boundary. Give each target database connection the minimum permissions it needs. Treat request logs and the dashboard as sensitive because logs can contain request and response data, including credentials.

**Using the SQL endpoints.** Follow the [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md):

1. Use the product only privately, with trust: an internal team, or an owner who exposes a connection to a third party they trust.
2. Control the queries: do not let any caller run any SQL, and have a person review each query against its purpose before it is used in production.

## Product Roadmap

Two plans are in progress. Neither has started implementation. Each plan has a master document and a sprint plan with the live status of every ticket; the [plan index](bmad-output/README.md) lists all their documents.

| Plan | What it delivers | Master document | Sprint plan | Status |
|---|---|---|---|---|
| Data Gateway | Release 1 of the data gateway (priority 1): GraphQL and OData single-table reads and writes in nine console-visible slices, U1–U9, on PostgreSQL and then Firebird | [Data Gateway initiative](bmad-output/initiative-data-gateway/initiative-data-gateway.md) | [Data Gateway sprint plan](bmad-output/initiative-data-gateway/sprint-plan.md) | 📝 Planned, not started: 9 epics, 50 tickets, all Approved |
| SQL Analysis | Controls for the legacy SQL endpoints, which stay supported for legacy systems: parse caller SQL per dialect and execute it only when CRUD profile v2 accepts every statement | [SQL Analysis initiative](bmad-output/initiative-sql-analysis/initiative-sql-analysis.md) | [SQL Analysis sprint plan](bmad-output/initiative-sql-analysis/sprint-plan.md) | 📝 Planned, not started: 9 epics, 25 live tickets (19 Approved, 6 Draft); ⏳ waits for start-implementation approval |

The [Product Roadmap](docs/ProductRoadmap.md) holds the items outside these plans: MCP agent access and further data gateway dialects (SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012 and later, SQL Server 2008), and for the SQL endpoints SQL allowlist management, query blocking and suspension, rate limiting, query telemetry, monitoring and Beehexa IAM integration.

## Documentation Index

<a id="table-of-contents"></a>

Documentation follows the route **context → feature → capability**. Start at the [documentation index](docs/README.md). For the plans, start at the [plan index](bmad-output/README.md).

| Bounded context | Capabilities | Documentation |
|---|---|---|
| System Administration | Zero-config start, system store switch, key ring, settings; system mode (roadmap) | [Data gateway › System Administration](docs/gateway/README.md#system-administration) |
| Connection Management | Test, save, search and filter connections; policy; environment (roadmap) | [Data gateway › Connection Management](docs/gateway/README.md#connection-management) |
| Schema Catalog | Analyze schemas, annotate tables and columns, SDL/CSDL | [Data gateway › Schema Catalog](docs/gateway/README.md#schema-catalog) |
| Data Access | GraphQL and OData reads and writes, cursor pagination | [Data gateway › Data Access](docs/gateway/README.md#data-access) |
| Agent Access | MCP tools, API keys, execution rule (roadmap, not in release 1) | [Data gateway › Agent Access](docs/gateway/README.md#agent-access) |
| Console | Setup wizard, connections, schema explorer, playground; MCP install (roadmap) | [Data gateway › Console](docs/gateway/README.md#console) |
| Legacy REST API | Connections, schema discovery, entity query and CRUD, raw SQL, operations, compatibility | [Usage guidelines](#usage-guidelines) · [Legacy docs](docs/README.md#legacy-simple-rdbms-rest-api) |

## Glossary

| Term | Meaning in this repository |
|---|---|
| Legacy REST API | The available service in `src/SimpleRDBMSRestfulAPI`. Its controllers are marked obsolete for new integrations, but they stay supported and unchanged by the data gateway work. |
| Data gateway | The planned .NET 10 service in `gateway/` with a Vue console in `console/`. It serves single-table reads and writes through GraphQL and OData and never accepts raw SQL. |
| Target database | A relational database a caller wants to inspect or query. |
| Metadata database | The PostgreSQL database that stores saved connections in `MULTITENANT` mode. Its privileges and lifecycle are separate from each target database. |
| Connection | A saved target engine type and connection string. The service encrypts the connection string when it saves it. |
| `connectionId` | The GUID the API returns when it saves a connection. Every data route takes it in the path, for example `/api/sql/{connectionId}/query`. |
| Running mode | `RUNNING_MODE`: `ON_PREM` (default, file storage) or `MULTITENANT` (metadata database). |
| Entity query | `POST /api/entity/{connectionId}/query`: the server builds the SQL from a table name, fields, conditions and parameters. |
| Raw SQL endpoint | `POST /api/sql/{connectionId}/query`: the caller sends SQL text. Governed by the [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md). |
| SQL filter | The current regex check the API runs on SQL before execution. It rejects some patterns but does not enforce a CRUD-only boundary. |
| GraphQL | A query language over HTTP. The data gateway serves it at `/graphql`, with `filter` and `orderBy` arguments. |
| OData | An OASIS REST standard for querying and changing data. The data gateway serves it at `/odata`, with `$metadata` (CSDL) describing the schema. |
| SDL, CSDL | The schema documents the data gateway generates: GraphQL Schema Definition Language and the OData Common Schema Definition Language. |
| BFF | Backend for frontend. The data gateway console reaches the gateway through the `hexasync.bff` proxy. |
| Dialect | One database engine's SQL language and version. The data gateway adds each one as a dialect pack; SQL Analysis adds each one as a dialect package. |
| Keyset (cursor) pagination | Paging by the last row's sort-key values, carried in a signed cursor, instead of an offset. The data gateway uses it so a page sequence returns each row exactly once. |
| Dry run | A data gateway request with `X-Dry-Run: true`. It returns the generated SQL and parameters without calling the target database. |
| SQL Analysis | The planned framework that parses SQL text into a syntax tree (AST) per dialect so security rules inspect facts, not raw text. Also called SQL Safety. |
| CRUD profile v2 | The SQL Analysis policy: only SELECT, INSERT, UPDATE, DELETE and transaction control; every runtime value bound as a parameter; literals only as row counts and offsets; every UPDATE and DELETE has a WHERE. [Profile](dialect-parser/crud-security-profile.md) |
| MCP | Model Context Protocol. Planned agent access to the data gateway, now on the product roadmap. |
| RealDb test | An opt-in test (`[Trait("Category","RealDb")]`) that runs only on a DevOps-provided database the user designates, never in the default test command, and removes everything it created. |
| BMAD initiative, epic, story, spike | The planning hierarchy in `bmad-output/`. An initiative is one plan with a master document; an epic is a deliverable slice; a story is one buildable ticket; a spike is a time-boxed question. Tickets are referenced as `<epic id>.<entry id>`, for example `17.1`. |
| Refined, wave, critical path | Refined (`refined: true`) means the ticket is Approved for building. A wave is the set of tickets that become ready together. The critical path is the longest chain of dependent tickets. |
| Decision ids | Labels such as Z1–Z8 and O4 that record a dated user or team decision. The plans' decision logs define each one. |

## Troubleshooting

The API answers an unhandled error with HTTP 400 and a JSON body `{"errorMessage": "..."}`. The service also writes logs to the console and to hourly `log*.txt` files in its working directory.

| Symptom | Cause | Fix |
|---|---|---|
| A SQL or entity query returns `Query contains forbidden SQL commands.` | The [SQL filter](src/SimpleRDBMSRestfulAPI/Constants/RegexConstants.cs) rejects `DROP TABLE`, `DROP INDEX`, `DROP DATABASE`, `ALTER TABLE`, `ALTER INDEX` and `RENAME INDEX`. It also rejects any `column = value` comparison whose right side is not an `@` parameter (including `a.id = b.id`), and `IS NULL` and `IS NOT NULL`. | Pass values as parameters: `WHERE id = @id` with `"params": {"id": 1}`. Rewrite or drop conditions that the filter rejects. The filter is not a security boundary; follow the [usage policy](docs/SqlEndpointUsagePolicy.md). |
| A `+` or `%` in the SQL text changes meaning or causes a syntax error | The SQL endpoint URL-decodes the `query` field before it validates and runs it, so `+` becomes a space and `%xx` sequences are decoded. | URL-encode the query text before you send it, or move the values into `params`. |
| `Please ask the API Owner to configure the database connection.` or `The connection <id> does not exist.` | The `connectionId` is not in the active connection storage: a different running mode, another instance, or a typo. | Call `GET /api/connection` to list the saved IDs, and register the connection again if needed. |
| Saving or testing a connection returns a driver error | The connection string, network path or account is wrong; the API tests the target before it saves. | Test with `POST /api/connection/connect` and the same body, then correct the connection string or database account. |
| A SAP SQL Anywhere or Oracle connection fails to open | These engines use ODBC. The host or image lacks the vendor ODBC driver; the container image installs only the `unixodbc` driver manager. | Install the vendor ODBC driver on the host or in a derived container image ([compatibility](docs/DatabaseCompatibility.md)). |
| The response contains `The method or operation is not implemented.` | The engine does not implement that operation, for example table CRUD on PostgreSQL. | Check the [compatibility matrix](docs/DatabaseCompatibility.md) and use an implemented route. |
| A PostgreSQL or SAP SQL Anywhere entity query fails with a message containing `The @limit param is required` (or `@offset`, `@top`, `@startAt`) | The engine's query builder requires its pagination parameters. | Add `limit` and `offset` (PostgreSQL) or `top` and `startAt` (SAP SQL Anywhere) to `params`. |
| Saving or reading a connection fails with `Set RDBMS_API_SERVICE_SECRET to store or read MULTITENANT connection credentials.` | `MULTITENANT` mode encrypts connections with this secret, and it is missing. | Set a stable `RDBMS_API_SERVICE_SECRET`. Keep it unchanged, or saved connections cannot be decrypted. |
| Startup fails with `Set the metadata database host and name with HEXASYNC_DB_CONNECTION or HEXASYNC_DB_HOST and HEXASYNC_DB_NAME.` | `MULTITENANT` mode has no metadata database settings. | Set `HEXASYNC_DB_CONNECTION` or its component settings ([configuration](docs/ServiceOperations.md#deployment-and-configuration)). |
| Saved connections cannot be read after moving an `ON_PREM` instance | `ON_PREM` encrypts `credentials.enc` with the host identity (Windows `MachineGuid`, Linux `/etc/machine-id`, macOS hardware UUID). A new host or a host without that identity cannot decrypt or save. | Keep the working directory and host identity, or use `MULTITENANT` with a stable secret, as the demo does. |
| The API does not start because the port is in use, or Docker reports that port 5080 is already allocated | Another process already listens on that port. The source run and the demo publish `127.0.0.1:5080`; the container listens on 5000. | Stop the other process, or pick another port: change `--urls` for a source run, or the host side of `ports` (`127.0.0.1:<port>:5000`) in the compose file or `docker run -p`. |
| `/dashboard` does not load in a source run | The service serves the built files from `wwwroot/dashboard/dist`, and the dashboard was not built. | Run `npm ci && npm run build` in `src/SimpleRDBMSRestfulAPI/wwwroot/dashboard` before starting the API. The container image builds it for you. |
| A dashboard development server gets CORS errors | In the Development environment the API accepts only the frontend origin on `FRONTEND_PORT` (default 3000). | Set `FRONTEND_PORT` to the port of your dashboard development server. |

## Contributing and License

- [Contribution guide](CONTRIBUTING.md): setup, test commands, and what to include in a pull request.
- [Code of Conduct](CODE_OF_CONDUCT.md): expected behavior for contributors and maintainers.
- [Changelog](CHANGELOG.md): unreleased changes; published changes are on [GitHub Releases](https://github.com/beehexacorp/simple-rdbms-rest-api/releases).
- [Security policy](SECURITY.md): supported versions, private vulnerability reporting and the deployment boundary.
- License: [MIT](LICENSE).

## About and Contact

Developed by [Beehexa](https://www.beehexa.com/). General questions and feedback can go to [hello@beehexa.com](mailto:hello@beehexa.com).
