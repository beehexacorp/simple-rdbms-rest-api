# Next Plans

Use this page to find work with an active specification and older proposals that provide context. The [capability index](README.md) describes current service behavior.

## SQL Analysis

**Status — planned.** The draft defines standalone .NET 8 dialect adapters with one public report contract and an optional, pure CRUD evaluator. The initial implementation scope is PostgreSQL 18.6 and SAP SQL Anywhere 17.0 SP01. Each adapter analyzes SQL offline and reports evidence. A later integration can use the report before making its own execution decision. [SQL Analysis specification review](https://github.com/beehexacorp/simple-rdbms-rest-api/pull/23)

| Work | Next verification step |
|---|---|
| PostgreSQL 18.6 adapter | Implement the pinned parser and public report. Verify syntax, binding, nested effects, and the shared policy through the public adapter. Record reproducible PostgreSQL engine and Npgsql checks separately from offline parser results. [PostgreSQL profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-profile-v1.md) · [Acceptance gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-semantic-gates-v1.md) |
| SAP SQL Anywhere 17.0 SP01 adapter | Implement the bounded grammar and the ODBC command-text mapping. Qualify the exact SAP server and ODBC client builds on an authorized test environment. [SQL Anywhere profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-profile-v1.md) · [Acceptance gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-semantic-gates-v1.md) |
| Evaluate SQL evidence | Verify the report shape, typed coverage gaps, binding evidence, and decision reasons against the shared contract. [API contract](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/api-contract.md) · [CRUD evaluation](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/crud-security-profile.md) |
| Adopt analysis in the REST API | The REST API would use the analysis report and its own policy to decide whether to execute each SQL request. It depends on the qualified library and the integration's own execution policy. [Conformance and release boundary](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/adapter-conformance.md) |

SQL Server, MySQL, Oracle, and other dialect parsers need their own implementation and qualification plans. The existing runtime driver matrix is documented separately. [Compiler research](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/compiler-research.md) · [Runtime compatibility](DatabaseCompatibility.md)

## Historical Proposals

These documents preserve earlier design decisions and ideas. Use the current source-backed [capability index](README.md) for implementation status.

| Topic | Recorded status | References |
|---|---|---|
| SQL Server integration | Historical design and ticket drafts. The service now has a SQL Server adapter with the current operations shown in the compatibility matrix. | [Project brief](MSSQL/MSSQL-project-brief.md) · [Architecture draft](MSSQL/MSSQL-backend-architecture.md) · [Epic](MSSQL/MSSQL-epic.md) · [Current operations](DatabaseCompatibility.md) |
| Role-based access control | Idea | [RBAC idea](RBAC/RBAC-idea.md) |
| Logging improvements | Idea | [Logging idea](Logging/Logging-idea.md) · [Current logging and history](ServiceOperations.md#dashboard-and-request-history) |
| Earlier platform roadmap | Historical candidate list covering authentication, auditing, caching, extensions, analytics, and operational tooling | [Legacy roadmap](ProjectDocumentation.md#3-roadmap--future-enhancements) |
