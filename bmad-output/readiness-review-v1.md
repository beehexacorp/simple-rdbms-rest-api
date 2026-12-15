# SQL Safety implementation readiness review v1

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

Reviewed 2026-12-10. The PostgreSQL 18.6 and SAP SQL Anywhere 17.0 SP01 profiles are technically ready for the scoped standalone implementation. Exact-build release qualification follows adapter delivery. The SAP runtime gate requires authorized server media and a matching ODBC client.

| Adapter | Build handoff | Verified reference evidence | Release gate |
|---|---|---|---|
| PostgreSQL 18.6 | Standalone .NET 8 with the pinned libpg_query backend, Npgsql native positional semantics and shared CRUD policy. Four stories cover the parser, facts, policy and qualification. | A fresh offline native run passed 16 cases. The recorded isolated PostgreSQL and Npgsql run passed 18 read-only reference checks. | Pass the public adapter matrix, policy and corpus checks, plus the exact-build driver gates. [PostgreSQL profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-profile-v1.md) · [Epic](initiative-sql-analysis/tickets/epic-postgresql-analysis/epic-postgresql-analysis.md) |
| SAP SQL Anywhere 17.0 SP01 | Bounded managed lexer and grammar with a test-owned manifest. Three stories cover the parser, public facts/policy and qualification. The SAP public mapping story needs shared Core from PostgreSQL stories 1 and 3. | A fresh .NET candidate probe passed 9 checks. The 28 design cases passed fixture ID, marker range and pagination arithmetic checks. | Pass public adapter gates and the SAP SQL Anywhere engine/ODBC differential. Authorized SAP test media and client are pending. [SQL Anywhere profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-profile-v1.md) · [Epic](initiative-sql-analysis/tickets/epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md) |

## Corrections from the review

- The shared contract now specifies exact count versus qualified roots, target-predicate ownership, transitive effect closure, binding coverage, report-version precedence and bounded evidence work. Both dialects use the same evaluator and report schema. [API contract](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/api-contract.md) · [CRUD policy](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/crud-security-profile.md)
- PostgreSQL now distinguishes standalone VALUES from INSERT VALUES, recognizes additional definition variants and nested MERGE, excludes FETCH WITH TIES from finite bounds, and checks positional gaps and physical descendants. [PostgreSQL public gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-semantic-gates-v1.md)
- SQL Anywhere now specifies the second-root check, direct ODBC source format, effective ANSI NULL behavior, and the distinction between TOP row cap and START AT offset. Public gates include eligible cases for all four actions and separate exact-runtime checks. [SQL Anywhere public gates](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-semantic-gates-v1.md)
- Both qualification stories cover the template corpus offline. Conformance distinguishes observed parser output, mapped adapter coverage, policy and optional planning. [Conformance protocol](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/adapter-conformance.md) · [Corpus](corpus/README.md)

## Verification and board state

Both BMAD traces are clean. They cover six PostgreSQL and four SQL Anywhere requirements across seven draft stories. The board lists one dependency-free parser story per epic under `ready_to_refine` and zero entries under `ready_to_start`. The standalone boards enforce local story dependencies. The SAP mapping story records the explicit cross-epic check for shared Core.

Spec lint passed on 24 BMAD Markdown files. Twenty-six synthetic policy vectors matched the decision table. Corpus validation checked fixture byte ranges and hashes, including 5,305 PostgreSQL and 10 SQL Anywhere fixtures. Native reference probes, fixture-data checks and trace validation establish the handoff evidence. Public adapter tests and release gates remain part of implementation.

## Update 2026-12-11

The deepened [research](research-sql-safety/research-sql-safety.md) added offline capability POCs for PostgreSQL and SQL Server, and verified parser concurrency, Dapper rewriting and SqlClient send modes from source. SQL Server joined the initial tranche. A REST API Adoption epic now owns enforcement on `POST /api/sql/{connectionId}/query`.

| Epic | Refined stories | Ready to start | Gate still open |
|---|---:|---|---|
| [PostgreSQL](initiative-sql-analysis/tickets/epic-postgresql-analysis/epic-postgresql-analysis.md) | 4 of 4 | Story 1 (parse) | Engine and driver qualification in story 4 |
| [SQL Server](initiative-sql-analysis/tickets/epic-sql-server-analysis/epic-sql-server-analysis.md) | 4 of 4 | Story 1 (parse) | Licensed engine parity on user-provided builds (hitl); targets 2008–2022 decided |
| [SAP SQL Anywhere](initiative-sql-analysis/tickets/epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md) | 2 of 3 | Story 1 (parse) | Authorized SAP media and ODBC client for story 3 |
| [REST API Adoption](initiative-sql-analysis/tickets/epic-rest-api-adoption/epic-rest-api-adoption.md) | 2 of 2 | Story 1 (board) | Waits on PostgreSQL story 4 by a Notes line; the board cannot enforce cross-epic waits |

Decisions 2026-12-11: (A) the analyzer library has no default or mandatory input-byte, AST-depth or node-count limit; consumers may pass optional limits, traversal is iterative and native failures on extreme input are typed parse failures. (B) SQL Server targets 2008 (compatibility level 100) through 2022 (160), with the parser selected by declared version and qualification covering at least TSql100 and TSql160. SQL Server 2008 and 2008 R2 are past Microsoft extended support, which ended July 2019 (Microsoft Learn lifecycle: [2008](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008), [2008 R2](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2), extended end 7/10/2019 6:59:59 AM PT); this is a note, not a blocker.

Checks run 2026-12-11: `spec_lint` 0 findings on every epic and story file; `tickets.py trace` clean and `tickets.py next` as above on each epic folder.
