# Next Plans

Use this page to find work with an active specification and older proposals that provide context. The [capability index](README.md) describes current service behavior.

## Data Gateway

**Status — designed, priority 1.** A new service beside the legacy API. It keeps its own system store (SQLite by default, selected by environment), stores connections with machine-bound encryption, discovers target schemas, and runs single-table insert, read, update and delete through `/graphql` and `/odata` with cursor pagination. MCP tools let AI agents learn schemas; they execute queries on sandbox connections, and on production connections only when the system mode is `production`. Capabilities by context: [Data gateway](gateway/README.md). The legacy controllers are marked obsolete and point to `/graphql` and `/odata`. The design lives in the private planning repository.

| Work | Next verification step |
|---|---|
| Delivery order (2026-12-14) | Vertical slices, each visible in the console when done: R1 console shell → R2 system store → core query pipeline shared by every database (GraphQL/OData → checked query → SQL generator → execution) → R3 connections (Firebird first) → R4 schema contract, analyze orchestration and monitoring → R5 GraphQL and OData read endpoints → R6 write endpoints, upsert included → one dialect pack per database (connect, analyze, read SQL, write SQL and errors) → R7 MCP and remaining work. |
| System store bootstrap | Start with SQLite, apply EF Core migrations at startup, switch the store through the environment and restart. |
| Dialects | Order: Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012 and later → SQL Server 2008 / 2008 R2 (last). Oracle is set aside for now. Firebird is the reference dialect. SQL Server 2008 waits for a test database from DevOps. |
| GraphQL and OData execution | Verify generated parameterized SQL per dialect with golden tests (mocked drivers). Test databases are prepared by DevOps; a real-database test runs only when one is provided and the test is designated, and it removes everything it created. |

## SQL Analysis (deferred)

**Status — deferred and ignored (user decision 2026-12-14). Not scheduled.** The rest of this section is kept for reference only. The draft defines standalone .NET 8 dialect adapters with one public report contract and an optional, pure CRUD evaluator. Dialect priority (2026-12-14): Firebird, SAP SQL Anywhere, PostgreSQL, MySQL, MariaDB, SQL Server 2012 and later, SQL Server 2008; Oracle is set aside for now. PostgreSQL 18.6 and SQL Server 2008–2022 (ScriptDom TSql100–TSql160) are specified. Firebird for SQL Account is under research. SAP SQL Anywhere is in the plan: offline work first, with engine qualification when DevOps provides a test database and the test is designated. Offline proofs of concept on 2026-12-11 matched the strict profile decisions for PostgreSQL (18 of 18 conformance cases) and SQL Server (50 of 50 authored cases). Each adapter analyzes SQL offline and reports evidence. A later integration can use the report before making its own execution decision. [SQL Analysis specification review](https://github.com/beehexacorp/simple-rdbms-rest-api/pull/23)

| Work | Next verification step |
|---|---|
| PostgreSQL 18.6 adapter | Implement the pinned parser and public report. Verify syntax, binding, nested effects, and the shared policy through the public adapter. Record reproducible PostgreSQL engine and Npgsql checks separately from offline parser results. [PostgreSQL profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-profile-v1.md) · [Acceptance gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-semantic-gates-v1.md) |
| Firebird for SQL Account (research) | Confirm the Firebird version SQL Account requires. Implement a bounded offline parser that fails closed and rejects `GEN_ID`, `NEXT VALUE FOR`, `EXECUTE BLOCK` and `EXECUTE STATEMENT`. A check that engine prepare has no side effects runs on a DevOps-provided test database when designated and does not block the parser. The service has no Firebird connection support today. |
| SAP SQL Anywhere 17.0 SP01 adapter | Implement the bounded grammar and the ODBC command-text mapping from the SAP SQL Anywhere 17 SQL reference. Qualify the exact SAP server and ODBC client builds on a DevOps-provided test environment when designated. [SQL Anywhere profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-profile-v1.md) · [Acceptance gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-semantic-gates-v1.md) |
| SQL Server adapter | Implement the ScriptDom adapter for SQL Server 2008 and later, selecting TSql100–TSql160 by declared target version, with a session-matched QUOTED_IDENTIFIER and name-based binding evidence. Qualify at least TSql100 and TSql160, then verify engine and Microsoft.Data.SqlClient parity on a DevOps-provided test database when designated. [Compiler research](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/compiler-research.md) |
| Evaluate SQL evidence | Verify the report shape, typed coverage gaps, binding evidence, and decision reasons against the shared contract. [API contract](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/api-contract.md) · [CRUD evaluation](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/crud-security-profile.md) |
| Adopt analysis in the REST API | The REST API would use the analysis report and its own policy to decide whether to execute each SQL request. It depends on the qualified library and the integration's own execution policy. The analysis must use the exact final command text, because Dapper replaces `{=name}` tokens with literal values before execution. [Conformance and release boundary](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/adapter-conformance.md) |

MySQL, MariaDB and other dialect parsers need their own implementation and qualification plans (Oracle is set aside for now); MariaDB needs its own grammar and SQL modes. The existing runtime driver matrix is documented separately. [Compiler research](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/compiler-research.md) · [Runtime compatibility](DatabaseCompatibility.md)

## Historical Proposals

These documents preserve earlier design decisions and ideas. Use the current source-backed [capability index](README.md) for implementation status.

| Topic | Recorded status | References |
|---|---|---|
| SQL Server integration | Historical design and ticket drafts. The service now has a SQL Server adapter with the current operations shown in the compatibility matrix. | [Project brief](MSSQL/MSSQL-project-brief.md) · [Architecture draft](MSSQL/MSSQL-backend-architecture.md) · [Epic](MSSQL/MSSQL-epic.md) · [Current operations](DatabaseCompatibility.md) |
| Role-based access control | Idea | [RBAC idea](RBAC/RBAC-idea.md) |
| Logging improvements | Idea | [Logging idea](Logging/Logging-idea.md) · [Current logging and history](ServiceOperations.md#dashboard-and-request-history) |
| Earlier platform roadmap | Historical candidate list covering authentication, auditing, caching, extensions, analytics, and operational tooling | [Legacy roadmap](ProjectDocumentation.md#3-roadmap--future-enhancements) |
