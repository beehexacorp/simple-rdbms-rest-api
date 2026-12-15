# Simple RDBMS

HTTP access to your existing relational databases, so a client app can read and change data without its own backend.

[![Verify](https://github.com/beehexacorp/simple-rdbms-rest-api/actions/workflows/verify.yaml/badge.svg)](https://github.com/beehexacorp/simple-rdbms-rest-api/actions/workflows/verify.yaml)
[![Release](https://img.shields.io/github/v/release/beehexacorp/simple-rdbms-rest-api)](https://github.com/beehexacorp/simple-rdbms-rest-api/releases)
[![License: MIT](https://img.shields.io/github/license/beehexacorp/simple-rdbms-rest-api)](LICENSE)

> Status: REST API available · Data gateway planned

Simple RDBMS gives internal integration and operations teams HTTP access to existing relational databases. The **legacy Simple RDBMS REST API** (✅ available, `src/SimpleRDBMSRestfulAPI`) registers a database connection, lets callers browse, query and change data through that connection's ID, and shows service activity in a dashboard. The **Simple RDBMS data gateway** (📝 planned, `gateway/` and `console/`) will replace caller-written SQL with standard GraphQL and OData endpoints that generate their own parameterized SQL.

## Table of Contents

[Why Simple RDBMS](#why-simple-rdbms) · [Features](#features) · [How It Works](#how-it-works) · [Quick Start](#quick-start) · [Installation](#installation) · [Usage](#usage) · [Documentation](#documentation) · [Security](#security) · [Product Roadmap](#product-roadmap) · [FAQ & Troubleshooting](#faq--troubleshooting) · [Glossary](#glossary) · [Support](#support) · [Contributing](#contributing) · [Alternatives](#alternatives) · [License](#license)

## Why Simple RDBMS

**Ship the client app, not another backend.** A business in its early stage usually needs a client application that serves its domain: an order screen, a stock dashboard, an integration with a partner system. Writing and operating a custom backend for every database it touches delays that work. Simple RDBMS is the backend you do not have to write: install it next to the database, register a connection, and the client app reads and writes data over HTTP right away.

| Without Simple RDBMS | With Simple RDBMS |
|---|---|
| Design, code, test and deploy a backend API for each database before the client app can show any data | Install one service, register a connection, call HTTP endpoints the same day |
| Database drivers, connection handling and SQL plumbing in every app | One service holds the connections; apps only speak HTTP and JSON |
| Team time goes to infrastructure | Team time goes to the client app and the business domain |

**Secure enough for its deployment model.** Simple RDBMS is installed behind a private network boundary, such as a [Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/) (`cloudflared`) or a VPN, and is never exposed directly to the internet. Only trusted callers reach it: your internal team, or a third party you trust. The [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md) adds reviewed queries, and the planned [SQL Analysis](docs/ProductRoadmap.md#sql-analysis) controls parse and check every query. The service itself has no built-in user authentication, so the network boundary is a requirement, not an option (see [Security](#security)).

**Starts fast.** One service, one connection registration, and no backend project to build. This fits a business that wants working data access now and a custom backend only later.

**When to build a custom backend instead.** Choose a custom backend when the requirements are complex: multi-step business transactions, domain rules that must run on the server, fine-grained per-user authorization, or public internet exposure. Simple RDBMS covers direct data access for trusted callers; it does not replace domain logic.

## <a id="key-features"></a><a id="api-endpoints"></a><a id="legacy-simple-rdbms-rest-api"></a>Features

| Capability | What a person can do | Status |
|---|---|---|
| Connection management | Test, save (encrypted), list and retest target connections through `/api/connection` | ✅ Available |
| Schema discovery | List tables and inspect fields (PostgreSQL, SQL Server) | ✅ Available |
| Entity query | Let the server build a parameterized query from a table name, fields and conditions (PostgreSQL, SQL Server, SAP SQL Anywhere) | ✅ Available |
| Table CRUD | Read, insert, update and delete records through `/tables/{tableName}` (SQL Server) | ✅ Available |
| Trusted raw SQL | Send reviewed SQL with bound parameters to any of the five engines | ✅ Available |
| Dashboard and request history | Open `/dashboard` for live log notifications and request history, and download request logs; explore routes in Swagger UI at `/swagger` | ✅ Available |
| Deployment options | Run from source, as a container image, or from a release archive (linux-x64, win-x64, osx-arm64, osx-x64); Windows Service and IIS hosting | ✅ Available |
| GraphQL and OData data access | Single-table reads and writes, signed cursor pages (max 1,000 rows, 30 s per command), dry run that shows the generated SQL | 📝 Planned (data gateway) |
| Console | Setup wizard, connection manager, schema explorer with notes, query playground | 📝 Planned (data gateway) |
| Data gateway dialects | PostgreSQL first, then Firebird | 📝 Planned (data gateway) |
| SQL Analysis | Parse caller SQL per dialect and run it only when every statement passes CRUD profile v2 | 📝 Planned (separate plan) |

Per-engine coverage of the legacy REST API: [Database Compatibility](docs/DatabaseCompatibility.md). Planned capabilities by bounded context: [data gateway documentation](docs/gateway/README.md).

## How It Works

A client app calls Simple RDBMS over HTTPS through a private network boundary. Simple RDBMS holds the saved connections and talks to each target database with its driver.

```mermaid
flowchart LR
  APP["Client app<br/>(your business domain)"] -->|HTTPS| EDGE["Cloudflare Tunnel or VPN<br/>(private access)"]
  EDGE --> SR["Simple RDBMS<br/>(REST API today, data gateway planned)"]
  SR --> DB[("Existing database<br/>SAP SQL Anywhere, SQL Server,<br/>Oracle, MySQL, PostgreSQL")]
```

## Quick Start

Run the API and a disposable PostgreSQL database with the [PostgreSQL demo](examples/postgresql/README.md). You need Docker with Docker Compose and Python 3. From the repository root:

| Step | Command or action | Expected result |
|---|---|---|
| 1. Start the demo | `docker compose -f examples/postgresql/compose.yaml up --build -d` | Compose builds the API image, starts `postgres`, and starts `api` on `127.0.0.1:5080` once PostgreSQL is healthy |
| 2. Run the smoke check | `python3 examples/postgresql/smoke.py` | After it loads the dashboard, saves a connection and reads the sample record `{"id": 1, "name": "Example record"}`, it prints `API, dashboard, saved PostgreSQL connection, and sample read passed.` |
| 3. Explore | Open `http://127.0.0.1:5080/swagger` and `http://127.0.0.1:5080/dashboard/` | Swagger UI lists the API routes; the dashboard opens |
| 4. Clean up | `docker compose -f examples/postgresql/compose.yaml down --volumes` | The services stop and the sample database is discarded |

## <a id="pre-requisites"></a>Installation

| You need | Version or detail | Needed for | Source |
|---|---|---|---|
| .NET SDK | 10.0.100, rolling forward to the latest feature band; no prereleases | Building and running from source | [`global.json`](global.json) |
| Node.js and npm | Node.js 22 | Building the dashboard from source | [`.node-version`](.node-version) |
| Docker with Docker Compose | Any current version | The PostgreSQL demo and the container image | [`Dockerfile`](Dockerfile) · [demo compose file](examples/postgresql/compose.yaml) |
| Python 3 | Standard library only | The demo smoke check | [`smoke.py`](examples/postgresql/smoke.py) |
| A target database | PostgreSQL, SQL Server, SAP SQL Anywhere, MySQL or Oracle; each engine implements a different set of operations | Any data call | [Database compatibility](docs/DatabaseCompatibility.md) |
| An ODBC driver | The vendor's ODBC driver and the host's driver manager | SAP SQL Anywhere and Oracle targets only | [Database compatibility](docs/DatabaseCompatibility.md) |
| A PostgreSQL metadata database | An account that can create the database or has permissions for its extensions and migrations | `MULTITENANT` mode only | [Deployment and configuration](docs/ServiceOperations.md#deployment-and-configuration) |
| A private network | A VPN, tunnel or network controls that admit only trusted operators | Every deployment; the API has no built-in authentication | [Security policy](SECURITY.md#deployment-boundary) |

| Way to run | Use it to | Result | Instructions |
|---|---|---|---|
| PostgreSQL demo | Try the API with sample data in a few minutes | API on `http://127.0.0.1:5080` with a disposable database | [Quick Start](#quick-start) |
| From source | Change or debug the code | API on `http://127.0.0.1:5080`, dashboard built locally | [Run from Source](docs/ServiceOperations.md#run-from-source) |
| Container image | Deploy with Docker | API in a container on port 5000, published where you choose | [Build and Run the Container Image](docs/ServiceOperations.md#build-and-run-the-container-image) |
| Release archive | Deploy a packaged build, including Windows Service or IIS | Platform archive from [GitHub Releases](https://github.com/beehexacorp/simple-rdbms-rest-api/releases) | [Packaging](docs/ServiceOperations.md#packaging) |

The `RUNNING_MODE` setting decides where saved connections live: `ON_PREM` (default, an encrypted file on the host) or `MULTITENANT` (a PostgreSQL metadata database). See [Deployment and Configuration](docs/ServiceOperations.md#deployment-and-configuration).

## <a id="usage-guidelines"></a>Usage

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

**1. Register a connection.** The API tests the target before it saves it and returns the saved record; its `id` is the `connectionId`. `GET /api/connection/db-type` lists the engine names. Give each connection a database account with only the privileges it needs. [Connection Management](docs/DatabaseAccess.md#connection-management)

```sh
curl -X POST http://127.0.0.1:5080/api/connection \
  -H 'Content-Type: application/json' \
  -d '{"dbType":"POSTGRES","connectionString":"Host=<host>;Port=5432;Database=<db>;Username=<user>;Password=<password>"}'
```

**2. Query records.** The entity query builds the SQL from a table name, fields, conditions and parameters. PostgreSQL requires `limit` and `offset`; SAP SQL Anywhere requires `top` and `startAt`. [Entity Query and CRUD](docs/DatabaseAccess.md#entity-query-and-crud)

```sh
curl -X POST http://127.0.0.1:5080/api/entity/<connectionId>/query \
  -H 'Content-Type: application/json' \
  -d '{"tableName":"public.sample_items","fields":["id","name"],"conditions":["id >= @minId"],"orderBy":"id","params":{"minId":1,"limit":10,"offset":0}}'
```

**3. Submit trusted SQL.** The raw SQL endpoint sends caller-written SQL to the target after a limited filter. Use it only as the [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md) allows, and pass every value as a parameter. [Raw SQL Query](docs/DatabaseAccess.md#raw-sql-query)

```sh
curl -X POST http://127.0.0.1:5080/api/sql/<connectionId>/query \
  -H 'Content-Type: application/json' \
  -d '{"query":"SELECT id, name FROM public.sample_items WHERE id = @id","params":{"id":1}}'
```

**4. Monitor requests.** Open `/dashboard` for live request notifications and the request history. Logs can hold credentials and sensitive records; keep them for authorized operators. [Dashboard and Request History](docs/ServiceOperations.md#dashboard-and-request-history)

## <a id="documentation-index"></a>Documentation

The [documentation index](docs/README.md) routes by bounded context, feature and capability. The table below routes by [Diátaxis](https://diataxis.fr/) type, which identifies four needs and their document forms: tutorials, how-to guides, technical reference and explanation.

| Type | Read it when you want to | Documents |
|---|---|---|
| Tutorial | Learn by running a working example | [PostgreSQL demo](examples/postgresql/README.md) |
| How-to guide | Complete a specific task | [Service Operations](docs/ServiceOperations.md) · [Troubleshooting](docs/Troubleshooting.md) · [Releasing](docs/Releasing.md) · [Contributing](CONTRIBUTING.md) |
| Reference | Look up a contract or fact | [Database Access](docs/DatabaseAccess.md) · [Database Compatibility](docs/DatabaseCompatibility.md) · [Glossary](docs/Glossary.md) · [data gateway capabilities](docs/gateway/README.md) |
| Explanation | Understand a rule or decision | [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md) · [Security policy](SECURITY.md) · [Product Roadmap](docs/ProductRoadmap.md) |

## <a id="security-considerations"></a>Security

Run Simple RDBMS on a private network for trusted operators, behind a VPN, a tunnel or network controls. The current API has no built-in application authentication, and its SQL filter does not reliably enforce a CRUD-only boundary. Give each target connection the minimum database permissions it needs, and treat request logs and the dashboard as sensitive. For the SQL endpoints, follow the [SQL Endpoint Usage Policy](docs/SqlEndpointUsagePolicy.md): use them only privately with trusted parties, and have a person review each query against its purpose before production use. Report vulnerabilities privately as described in the [security policy](SECURITY.md).

## Product Roadmap

Two plans are in progress. Neither has started implementation. Each plan has a master document and a sprint plan with the live status of every ticket; the [plan index](bmad-output/README.md) lists all their documents.

| Plan | What it delivers | Master document | Sprint plan | Status |
|---|---|---|---|---|
| Data Gateway | Release 1 of the data gateway (priority 1): GraphQL and OData single-table reads and writes in nine console-visible slices, U1–U9, on PostgreSQL and then Firebird | [Data Gateway initiative](bmad-output/initiative-data-gateway/initiative-data-gateway.md) | [Data Gateway sprint plan](bmad-output/initiative-data-gateway/sprint-plan.md) | 📝 Planned, not started: 9 epics, 50 tickets, all Approved |
| SQL Analysis | Controls for the legacy SQL endpoints, which stay supported for legacy systems: parse caller SQL per dialect and execute it only when CRUD profile v2 accepts every statement | [SQL Analysis initiative](bmad-output/initiative-sql-analysis/initiative-sql-analysis.md) | [SQL Analysis sprint plan](bmad-output/initiative-sql-analysis/sprint-plan.md) | 📝 Planned, not started: 9 epics, 25 live tickets (19 Approved, 6 Draft); ⏳ waits for start-implementation approval |

The [Product Roadmap](docs/ProductRoadmap.md) holds the items outside these plans: MCP (Model Context Protocol) agent access and further data gateway dialects (SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012 and later, SQL Server 2008), and for the SQL endpoints SQL allowlist management, query blocking and suspension, rate limiting, query telemetry, monitoring and Beehexa IAM integration.

## <a id="troubleshooting"></a>FAQ & Troubleshooting

An unhandled error returns HTTP 400 with `{"errorMessage": "..."}`. The full table is in [Troubleshooting](docs/Troubleshooting.md).

| Symptom | Cause | Fix |
|---|---|---|
| `Query contains forbidden SQL commands.` | The SQL filter rejects DDL such as `DROP TABLE`, comparisons whose right side is not an `@` parameter, and `IS NULL` | Pass values as parameters (`WHERE id = @id`, `"params": {"id": 1}`) |
| `The connection <id> does not exist.` | The `connectionId` is not in the active storage: another running mode, another instance, or a typo | List saved IDs with `GET /api/connection`; register the connection again if needed |
| `The @limit param is required` (or `@offset`, `@top`, `@startAt`) | PostgreSQL and SAP SQL Anywhere entity queries need pagination parameters | Add `limit` and `offset` (PostgreSQL) or `top` and `startAt` (SAP SQL Anywhere) to `params` |
| `The method or operation is not implemented.` | The engine does not implement that operation, for example table CRUD on PostgreSQL | Check the [compatibility matrix](docs/DatabaseCompatibility.md) |
| Port 5080 is already in use | Another process listens on the port the source run and the demo publish | Stop it, or change `--urls` or the host side of `127.0.0.1:<port>:5000` |

## Glossary

| Term | Meaning |
|---|---|
| Legacy REST API | The available service in `src/SimpleRDBMSRestfulAPI`; supported and unchanged by the data gateway work |
| Data gateway | The planned .NET 10 service in `gateway/` with a Vue console in `console/`; GraphQL and OData only, no raw SQL |
| Target database | A relational database a caller wants to inspect or query |
| Metadata database | The PostgreSQL database that stores saved connections in `MULTITENANT` mode |
| Connection | A saved engine type and connection string; the service encrypts the connection string |
| `connectionId` | The GUID returned when a connection is saved; every data route takes it in the path |
| Running mode | `RUNNING_MODE`: `ON_PREM` (default, file storage) or `MULTITENANT` (metadata database) |
| Entity query | `POST /api/entity/{connectionId}/query`: the server builds the SQL |
| Raw SQL endpoint | `POST /api/sql/{connectionId}/query`: the caller sends SQL text |
| SQL filter | The current regex check on SQL before execution; not a CRUD-only boundary |

All terms, including the data gateway, SQL Analysis and planning terms: [Glossary](docs/Glossary.md).

## <a id="about-and-contact"></a>Support

| Need | Where |
|---|---|
| Report a bug or request a feature | [GitHub Issues](https://github.com/beehexacorp/simple-rdbms-rest-api/issues/new/choose) with the bug report or feature request template |
| Report a security vulnerability | [Private vulnerability report](https://github.com/beehexacorp/simple-rdbms-rest-api/security/advisories/new); never a public issue |
| General questions and feedback | [hello@beehexa.com](mailto:hello@beehexa.com) |

Simple RDBMS is developed by [Beehexa](https://www.beehexa.com/). Details: [SUPPORT.md](SUPPORT.md).

## <a id="contributing-and-license"></a>Contributing

- [Contribution guide](CONTRIBUTING.md): setup, test commands, and what to include in a pull request.
- [Code of Conduct](CODE_OF_CONDUCT.md): expected behavior for contributors and maintainers.
- [Changelog](CHANGELOG.md): unreleased changes; published changes are on [GitHub Releases](https://github.com/beehexacorp/simple-rdbms-rest-api/releases).

## Alternatives

Other products also put an API in front of a database. Choose them when you need what Simple RDBMS does not have, such as built-in authentication.

| Product | What it is | How Simple RDBMS differs |
|---|---|---|
| [PostgREST](https://github.com/PostgREST/postgrest) | Serves a RESTful API from an existing PostgreSQL database; authenticates with JSON Web Tokens and delegates authorization to database roles ([docs](https://docs.postgrest.org/)) | Simple RDBMS registers several engines at runtime (PostgreSQL, SQL Server, MySQL, Oracle, SAP SQL Anywhere) and offers trusted raw SQL, but has no built-in authentication |
| [Data API builder](https://github.com/Azure/data-api-builder) | Microsoft's open-source tool that creates REST and GraphQL (and MCP) endpoints for Azure SQL, SQL Server, SQLDW, Cosmos DB, PostgreSQL and MySQL from a `dab-config.json` file with role permissions ([docs](https://learn.microsoft.com/azure/data-api-builder/)) | Simple RDBMS registers connections over HTTP without a configuration file, reaches SAP SQL Anywhere and Oracle through ODBC, and has no built-in authentication; GraphQL is planned in its data gateway |
| [Hasura GraphQL Engine](https://github.com/hasura/graphql-engine) | A GraphQL engine that serves data through one composable API; Hasura DDN (v3) connects PostgreSQL, MongoDB, ClickHouse and MS SQL Server through data connectors ([docs](https://hasura.io/docs/3.0/)) | Simple RDBMS serves REST today, with GraphQL and OData planned, and runs as one .NET service with built-in engine adapters instead of separate data connectors |
| [DreamFactory](https://github.com/dreamfactorysoftware/dreamfactory) | A self-hosted platform that generates REST APIs for many SQL and NoSQL databases, with RBAC, API keys, SSO, rate limiting and audit logging; LDAP, SAML and audit logging are in its commercial edition ([docs](https://docs.dreamfactory.com/)) | Simple RDBMS has a much smaller scope: no access control, rate limiting or audit log of its own; it relies on a private network boundary |

## License

Simple RDBMS is released under the [MIT License](LICENSE). Copyright (c) 2024-2026 Beehexa.
