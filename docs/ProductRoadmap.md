# Product Roadmap

**Answer first.** The repository has two products. The **data gateway** standardizes database access through GraphQL and OData endpoints. The **SQL endpoints** of the Simple RDBMS REST API stay supported because many legacy systems send SQL text directly. Each product has its own plan. The SQL endpoints plan adds controls so that an administrator can decide which SQL runs. Until those controls ship, follow the [SQL Endpoint Usage Policy](SqlEndpointUsagePolicy.md). The [capability index](README.md) describes current service behavior.

<a id="plans-in-progress"></a>

**Plans in progress.** Two tracks below are planned in detail as BMAD initiatives. Each has a master document and a sprint plan with the live status of every ticket. The [plan index](../bmad-output/README.md) lists all their documents.

| Plan | Master document | Sprint plan and status board | Status (2026-12-15) |
|---|---|---|---|
| [Data Gateway](#data-gateway) | [Data Gateway initiative](../bmad-output/initiative-data-gateway/initiative-data-gateway.md) | [Data Gateway sprint plan](../bmad-output/initiative-data-gateway/sprint-plan.md) | 📝 Planned, not started: 9 epics (U1–U9), 50 tickets, all Approved |
| [SQL Analysis](#sql-analysis) | [SQL Analysis initiative](../bmad-output/initiative-sql-analysis/initiative-sql-analysis.md) | [SQL Analysis sprint plan](../bmad-output/initiative-sql-analysis/sprint-plan.md) | 📝 Planned, not started: 9 epics, 25 live tickets (19 Approved, 6 Draft); ⏳ waits for start-implementation approval |

| Track | Purpose | Status |
|---|---|---|
| [Data Gateway](#data-gateway) | Standard GraphQL and OData endpoints for single-table reads and writes, on PostgreSQL then Firebird | Designed, priority 1 |
| [Per-Connection Write Limits](#per-connection-write-limits) | Let an operator set a write limit per connection instead of the fixed 1,000 rows | Proposed |
| [MCP Agent Access](#mcp-agent-access) | Let AI agents learn schemas and run gateway queries through MCP, under a sandbox or production rule | Proposed |
| [Further Dialect Adapters](#further-dialect-adapters) | Add SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012 and later, and SQL Server 2008 to the data gateway | Proposed |
| [SQL Analysis](#sql-analysis) | Translate SQL text into an AST with a dialect lexer and parser, so that security rules can inspect each statement | Specified, separate plan |
| [SQL Allowlist Management](#sql-allowlist-management) | Execute only the SQL that an administrator or owner has accepted | Proposed |
| [Query Blocking and Suspension](#query-blocking-and-suspension) | Block or suspend specific queries | Proposed |
| [Rate Limiting](#rate-limiting) | Limit request rates | Proposed |
| [Query Telemetry](#query-telemetry) | Record which queries run, how often and how long they take | Proposed |
| [Monitoring](#monitoring) | Watch service and query health | Proposed |
| [Beehexa IAM Integration](#beehexa-iam-integration) | Authenticate and authorize callers through Beehexa IAM | Proposed |

## Data Gateway

**Status — designed, priority 1.** A new service beside the legacy API. It keeps its own system store (SQLite by default, selected by environment), stores connections with machine-bound encryption, discovers target schemas, and runs single-table insert, read, update, delete and upsert through `/graphql` and `/odata` with cursor pagination. The first release supports PostgreSQL, the reference database, and then Firebird. Capabilities by context: [Data gateway](gateway/README.md). The legacy controllers are marked obsolete and point to `/graphql` and `/odata`. The plan lives in [bmad-output](../bmad-output/README.md): [PRD](../bmad-output/prd-data-gateway/prd-data-gateway.md), [architecture](../bmad-output/arch-data-gateway/arch-data-gateway.md) and the [initiative ticket tree](../bmad-output/initiative-data-gateway/initiative-data-gateway.md).

| Work | Next verification step |
|---|---|
| Delivery order (updated 2026-12-14) | Architecture first: the shared query pipeline (GraphQL/OData → checked query → SQL generator → execution) and the dialect adapter contract are designed before any database-specific work. Delivery then runs in nine slices, and each one ends with something a person can see, click and test in the console: U1 console shell → U2 system store and settings → U3 connect to PostgreSQL → U4 analyze and annotate a schema → U5 preview the generated SQL in the playground → U6 read and page rows → U7 write rows → U8 monitor connections and background jobs → U9 Firebird end to end. |
| System store bootstrap | Start with SQLite, apply EF Core migrations at startup, switch the store through the environment and restart. |
| Dialects | Order: 1. PostgreSQL (reference dialect), 2. Firebird. No other database is in this plan; the others are listed under [Further Dialect Adapters](#further-dialect-adapters). |
| GraphQL and OData execution | Verify generated parameterized SQL per dialect with golden tests (mocked drivers). Test databases are prepared by DevOps; a real-database test runs only when one is provided and the test is designated, and it removes everything it created. |

### Per-Connection Write Limits

**Status — proposed; deferred by Decision P5 (user, 2026-12-14).** Release 1 limits every write (insert, update, delete, upsert) to a fixed 1,000 rows; a larger insert is rejected and a larger update, delete or upsert is rolled back with `write-limit-exceeded`. A later release can let an operator set a different write limit per connection, and an overall ceiling.

### MCP Agent Access

**Status — proposed; designed, not in the first data gateway release (user decision 2026-12-14).** AI agents (for example Claude Code or Codex) would connect to the data gateway through MCP to learn a connection's schema, preview the SQL of a query, add notes to tables and columns, and run reads and writes. An administrator would issue and revoke MCP API keys and copy a client recipe from an install page. A global system mode (`sandbox` or `production`) and an environment on each connection (`sandbox` or `production`) would decide where agents may execute: in sandbox mode agents execute only on sandbox connections; in production mode they execute on both. The system mode and the connection environment exist only for this rule, so they ship with it. The key result "no agent execution on a production connection while the system mode is `sandbox`" (OKR-3) moves with this item. Design: [MCP design](../bmad-output/arch-data-gateway/detail-design/07-mcp.md) · [System mode](../bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#system-mode-decision-2026-12-11) · [Connection environment](../bmad-output/arch-data-gateway/detail-design/01-connections.md#data-model-system-store-table-rdbms_connections).

| Work | Next verification step |
|---|---|
| MCP tools, API keys, install page, system mode, connection environment | Recheck the MCP SDK version and the design against the shipped gateway, then refine the stories. Server-side tests prove that every execute tool refuses a production connection in sandbox mode. |

### Further Dialect Adapters

**Status — proposed; designed, not in the first data gateway release (user decision 2026-12-14).** Each database joins the data gateway as one dialect adapter on the same query pipeline: connect, analyze, read SQL, and write SQL with error mapping. Order: SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012 and later, SQL Server 2008 / 2008 R2. Oracle is set aside. The MySQL and MariaDB system-store options return with their adapters.

| Order | Database | Design |
|---|---|---|
| 1 | SAP SQL Anywhere | [SAP SQL Anywhere design](../bmad-output/arch-data-gateway/detail-design/dialects/sql-anywhere.md) |
| 2 | MySQL | [MySQL design](../bmad-output/arch-data-gateway/detail-design/dialects/mysql.md) |
| 3 | MariaDB | [MariaDB design](../bmad-output/arch-data-gateway/detail-design/dialects/mariadb.md) |
| 4 | SQL Server 2012 and later | [SQL Server design](../bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md) |
| 5 | SQL Server 2008 / 2008 R2 | [SQL Server 2008 design](../bmad-output/arch-data-gateway/detail-design/dialects/sql-server-2008.md); no test database exists yet, so real-database checks wait for DevOps |
| — | Oracle (set aside) | [Oracle placeholder](../bmad-output/arch-data-gateway/detail-design/dialects/oracle.md) |

## SQL Endpoints

The SQL endpoints (`POST /api/sql/{connectionId}/query`) accept SQL text from the caller. Many legacy systems integrate through them, so they remain supported beside the data gateway. Their current SQL filter does not reliably enforce a CRUD-only boundary ([Security Considerations](../README.MD#security-considerations)). The items below give the administrator control over the SQL that reaches each target database.

<a id="sql-analysis-deferred"></a>

### SQL Analysis

**Status — specified; a separate plan from the data gateway (user decision 2026-12-14).** The data gateway generates its own SQL from GraphQL and OData requests, so it does not need this analysis. The SQL endpoints receive SQL text, so they need a dialect lexer, parser and compiler that turn the SQL string into an AST. Security rules then inspect the AST instead of the raw text. The draft defines standalone .NET 8 dialect adapters with one public report contract and an optional, pure CRUD evaluator. Since user decision Z7 (2026-12-15) they are plug-in dialect packages on one shared framework, so a new database or version is added as a new package without changing the shared rules or the REST API. Dialect order (user decision O4, 2026-12-14): PostgreSQL, Firebird, SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012 and later, SQL Server 2008; Oracle is set aside for now. PostgreSQL 18.6 and SQL Server 2008–2022 (ScriptDom TSql100–TSql160) are specified. Firebird for SQL Account is under research. SAP SQL Anywhere is active in O4 order; RealDb qualification waits for a DevOps engine (R&D decision, 2026-12-15): the offline parser and report work proceed in plan order, and only engine qualification waits until DevOps provides a test database and the test is designated. Firebird starts after the framework epic stories 1–4 (Decision Z7), not after a PostgreSQL story. Offline proofs of concept on 2026-12-11 matched the strict profile decisions for PostgreSQL (18 of 18 conformance cases) and SQL Server (50 of 50 authored cases). Each adapter analyzes SQL offline and reports evidence. The REST API then uses the report to make its own execution decision. [SQL Analysis specification review](https://github.com/beehexacorp/simple-rdbms-rest-api/pull/23)

Since 2026-12-14 the rules follow the [CRUD security profile v2](../dialect-parser/crud-security-profile.md) (user decision Z6). A query passes when every statement is a SELECT, INSERT, UPDATE, DELETE or transaction control statement, every runtime value is a bound parameter, literals appear only as row counts and offsets (for example `LIMIT 10`), and every UPDATE and DELETE has a WHERE clause. Several statements in one request are allowed when each one passes (PostgreSQL and SQL Server; Firebird runs one statement per request until verified). Function calls, triggers and views are the query author's responsibility and are reported, not blocked. Each dialect's parser matches the database's own language: PostgreSQL and SQL Server reuse their vendors' parsers, and Firebird, SAP SQL Anywhere, MySQL and MariaDB get parsers written from their official language references and tested against those databases. Consumers whose queries break these rules fix their queries.

| Work | Next verification step |
|---|---|
| Shared framework (Core and Toolkit) | Build the shared contracts, report, CRUD evaluator, dialect registry, parser toolkit and conformance tests together with the PostgreSQL adapter, its first user. [Framework design](../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7) |
| PostgreSQL 18.6 adapter | Implement the pinned parser and public report. Verify syntax, binding, nested effects, and the shared policy through the public adapter. Record reproducible PostgreSQL engine and Npgsql checks separately from offline parser results. [PostgreSQL profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-profile-v1.md) · [Acceptance gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-semantic-gates-v1.md) |
| Firebird for SQL Account (research) | Confirm the Firebird version SQL Account requires. Write our own Firebird parser from the Firebird Language Reference; Firebird's grammar source code is not copied (user decision Z7, replacing the earlier plan to port `src/dsql/parse.y`). There is no approval step: copying no engine source is a normal code-review rule (user decision Z8). Then reject `EXECUTE BLOCK` and `EXECUTE PROCEDURE`, and report `GEN_ID` and `NEXT VALUE FOR` as facts. A check that engine prepare has no side effects runs on a DevOps-provided test database when designated and does not block the parser. The service has no Firebird connection support today. |
| SAP SQL Anywhere 17.0 SP01 adapter | Implement the bounded grammar and the ODBC command-text mapping from the SAP SQL Anywhere 17 SQL reference. Qualify the exact SAP server and ODBC client builds on a DevOps-provided test environment when designated. [SQL Anywhere profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-profile-v1.md) · [Acceptance gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-semantic-gates-v1.md) |
| SQL Server adapter | Implement the ScriptDom adapter for SQL Server 2008 and later, selecting TSql100–TSql160 by declared target version, with `QUOTED_IDENTIFIER ON` and name-based binding evidence. Qualify at least TSql100 and TSql160, then verify engine and Microsoft.Data.SqlClient parity on a DevOps-provided test database when designated. [Compiler research](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/compiler-research.md) |
| Evaluate SQL evidence | Verify the report shape, typed coverage gaps, binding evidence, and decision reasons against the shared contract. [API contract](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/api-contract.md) · [CRUD evaluation](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/crud-security-profile.md) |
| Adopt analysis in the REST API | The REST API would use the analysis report and its own policy to decide whether to execute each SQL request. It depends on the qualified library and the integration's own execution policy. The analysis must use exactly the text that executes: the REST API rejects Dapper `{=name}` tokens, rewrites PostgreSQL `@name` placeholders to `$1`, `$2`, … and then analyzes and executes that same text. [Conformance and release boundary](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/adapter-conformance.md) |

MySQL, MariaDB and other dialect parsers for SQL Analysis need their own implementation and qualification plans (Oracle is set aside for now); MariaDB needs its own grammar and SQL modes. The existing runtime driver matrix is documented separately. [Compiler research](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/compiler-research.md) · [Runtime compatibility](DatabaseCompatibility.md)

### SQL Allowlist Management

**Status — proposed; no specification yet.** An administrator or owner who installs the product manages a list of accepted SQL queries: create, review, update and remove each acceptance. The SQL endpoints execute only a query that is on the list for that connection; any other query is rejected before it reaches the target database. Because every executed query was reviewed against its business purpose, the owner controls the SQL that reaches the database. To specify: how a request is matched to an accepted query, how parameters are bound, and who may approve an acceptance.

### Query Blocking and Suspension

**Status — proposed; no specification yet.** An administrator blocks a query (blacklist) or suspends it for a period. The SQL endpoints then reject that query even if it was accepted before. Use it to stop a harmful or misbehaving query without redeploying the product.

## Shared Capabilities

These capabilities are proposed for the SQL endpoints. The [data gateway](gateway/README.md) lists telemetry, rate limiting, blacklist and IAM as not in its first release.

### Rate Limiting

**Status — proposed; no specification yet.** Limit how many requests a caller, connection or query can send in a time window, so that one consumer cannot overload a target database.

### Query Telemetry

**Status — proposed; no specification yet.** Record each query that runs and report per query: how often it runs, and its average, highest (peak) and lowest execution time. Administrators use this to find slow or unexpected queries and to review allowlist entries.

### Monitoring

**Status — proposed; no specification yet.** Show the health of the service, its target connections and its queries, so that operators see failures and slowdowns as they happen.

### Beehexa IAM Integration

**Status — proposed; no specification yet.** Authenticate callers and authorize their requests through Beehexa IAM. Today neither product has built-in authentication; both rely on a private network ([SQL Endpoint Usage Policy](SqlEndpointUsagePolicy.md)).

## Historical Proposals

These documents preserve earlier design decisions and ideas. Use the current source-backed [capability index](README.md) for implementation status.

| Topic | Recorded status | References |
|---|---|---|
| SQL Server integration | Historical design and ticket drafts. The service now has a SQL Server adapter with the current operations shown in the compatibility matrix. | [Project brief](MSSQL/MSSQL-project-brief.md) · [Architecture draft](MSSQL/MSSQL-backend-architecture.md) · [Epic](MSSQL/MSSQL-epic.md) · [Current operations](DatabaseCompatibility.md) |
| Role-based access control | Idea | [RBAC idea](RBAC/RBAC-idea.md) |
| Logging improvements | Idea | [Logging idea](Logging/Logging-idea.md) · [Current logging and history](ServiceOperations.md#dashboard-and-request-history) |
| Earlier platform roadmap | Historical candidate list covering authentication, auditing, caching, extensions, analytics, and operational tooling | [Legacy roadmap](ProjectDocumentation.md#3-roadmap--future-enhancements) |
