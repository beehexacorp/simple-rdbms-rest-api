# SQL Safety specification index v1

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

The SQL Analysis bounded context owns the meaning of analyzer requests, reports and evidence. The implementation repository holds each canonical capability contract. This index connects them to product requirements. Enforcement and execution belong to the consumer boundary.

| Capability | Requirement | Canonical owner |
|---|---|---|
| Analyze SQL with a consistent interface | PRD-01, PRD-02 | [Public API and report](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/api-contract.md) |
| Build and traverse a dialect AST | PRD-02 | [Compiler front end](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/frontend-algorithm.md) |
| Explain semantics and optional plan estimates | PRD-02, PRD-06 | [Observable analysis facts](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/analysis-contract.md) |
| Evaluate CRUD constraints and confidence | PRD-03, PRD-04 | [CRUD profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/crud-security-profile.md) |
| Describe injection signals and fixtures | PRD-04 | [Technique catalogue](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/sql-injections/techniques-and-rules.md) |
| Qualify a product, grammar and driver configuration | PRD-05 | [Conformance](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/adapter-conformance.md) |
| Classify function effects with a versioned allowlist | PRD-07 | [Architecture: function effects](architecture-v1.md) · [Research](research-sql-safety/research-sql-safety.md#1-algorithms) |
| Enforce the decision in the REST API | PRD-08 | [Architecture: REST API Adoption boundary](architecture-v1.md#rest-api-adoption-boundary) · [Epic](epic-rest-api-adoption/epic-rest-api-adoption.md) |
| Implement the initial dialects | PRD-01, PRD-02, PRD-05 | [PostgreSQL 18.6](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-profile-v1.md) · [SAP SQL Anywhere 17.0 SP01](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-profile-v1.md) · SQL Server (TSql160): [epic](epic-sql-server-analysis/epic-sql-server-analysis.md) and [POC](research-sql-safety/poc-mssql-analyzer/README.md); no repository profile yet |
| Check public behavior for the initial dialects | PRD-02, PRD-03, PRD-04, PRD-06 | [PostgreSQL gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-semantic-gates-v1.md) · [SQL Anywhere gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-semantic-gates-v1.md) |
| Measure coverage on real profiles | PRD-02, PRD-05 | [Template corpus and fixture schema](corpus/README.md) |

Measured capability and cost are in the [research report](research-sql-safety/research-sql-safety.md). Each contract is a draft until the first adapter and exact conformance fixtures demonstrate the required behavior. See the [PRD](prd-v1.md).
