# Simple RDBMS API plans

## Priority 1: Simple RDBMS data gateway (updated 2026-12-14)

The SQL Safety plan (SQL Analysis) is a separate plan for the legacy SQL endpoints, outside the data gateway plan (Decision Z1, user, 2026-12-14; supersedes the P4 deferral). A new .NET 10 gateway and Vue 3.5 console live in the `simple-rdbms-rest-api` repository beside the untouched legacy API. The gateway keeps its own system store (SQLite by default), stores target connections with machine-bound encryption, analyzes target schemas, and runs single-table DML and upsert through `/graphql` (DAB-style `filter` / `orderBy`) and `/odata` with cursor pages of at most 1,000 rows and a 30 s timeout. MCP agent access (tools, API keys, install page, system mode and connection environment) is on the [Product Roadmap](../docs/ProductRoadmap.md#mcp-agent-access) (Decision Z2). Audit, telemetry, rate limit, blacklist and IAM are deferred to a later plan.

Since 2026-12-14 (spine Decisions Z2–Z5, r15) release 1 works architecture first: the core pipeline (GraphQL/OData → QueryIR → validator → base SQL generator → executor) and the dialect pack extension contract are designed first ([13](arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md)), and each part is built inside the first slice that shows it. Delivery is nine UI-visible slices, U1–U9 (PRD epics E01–E09); each ends with something a person can see, click and test in the console. Release 1 ships exactly two dialects: **PostgreSQL first, the reference dialect of every slice, then Firebird** (Decision Z3). SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and SQL Server 2008 / 2008 R2 are on the [Product Roadmap](../docs/ProductRoadmap.md#further-dialect-adapters) in that order; Oracle is set aside. Database environments come from DevOps; the plan holds no environment setup (Decision O2), and a missing test environment never blocks work.

| Slice | PRD epic | Usable outcome in the console | Takes over (epics until 2026-12-14) |
|---|---|---|---|
| U1 Console shell and gateway health | E01 | Open the console through the BFF and see whether the gateway is reachable; navigate to every page | R1 |
| U2 System store, key ring and settings | E02 | See the store and key ring status, switch the store on restart, edit settings | R2 (without the system mode) |
| U3 Connect to PostgreSQL | E03 | Test, save, find, edit, retest, delete and recover PostgreSQL connections | R3, core pipeline contracts, PostgreSQL Connect |
| U4 Analyze and annotate a PostgreSQL schema | E04 | Analyze a database, browse the schema, add notes, enum values and hidden columns | R4 analyze and annotations, PostgreSQL Analyze |
| U5 Preview PostgreSQL SQL in the playground | E05 | See SDL and CSDL, and the SQL a GraphQL or OData query compiles to, with no database call (dry run) | Core validator, translators and read generator; R4 SDL and CSDL; R5 dry run; PostgreSQL Read SQL goldens |
| U6 Read and page PostgreSQL rows | E06 | Run reads and page with **Next page** | R5, core read execution |
| U7 Write PostgreSQL rows from the playground | E07 | Create, update, delete and upsert rows, with no confirmation (Decision Y1) | R6, core write generator and execution, PostgreSQL Write SQL |
| U8 Monitor connections and background jobs | E08 | See connection health, schema drift and job runs; edit and run jobs | R4 jobs, health and drift |
| U9 Firebird end to end | E09 | Do all of the above on a Firebird database; Firebird store provider verified | Firebird pack, R7 Firebird store provider |

The product owner re-cuts the [initiative tickets](initiative-data-gateway/initiative-data-gateway.md) into these slices; story counts come from `tickets.py status` once the re-cut lands. The non-blocking [Real-DB claims list](initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) is a cross-slice task, trimmed to PostgreSQL, Firebird and the release-1 store providers.

| Need | Source |
|---|---|
| See what is on the roadmap, not in release 1 (MCP agent access, further dialect adapters) | [Product Roadmap](../docs/ProductRoadmap.md#data-gateway) |
| Identify users, problem and scope | [Product brief](product-brief-data-gateway/product-brief-data-gateway.md) |
| Read the OKRs (OKR-1, OKR-2), capabilities (CAP-N), invariants (INV-N) and epic map (E01–E09 = U1–U9), with the old FR/NFR and E01–E16 ids mapped in the [requirement id map](prd-data-gateway/requirement-id-map.md) | [PRD](prd-data-gateway/prd-data-gateway.md) |
| Locate the canonical contract for each capability | [Spec index](spec-data-gateway/spec-data-gateway.md) |
| See the initiative, its epics, OKRs and build order (re-cut into U1–U9 by the product owner) | [Initiative](initiative-data-gateway/initiative-data-gateway.md) |
| See the board: build waves, open-question blockers and the critical path | [Sprint plan](initiative-data-gateway/sprint-plan.md) |
| Read the architecture, decisions A–M, N1–N5, O1–O3, P1–P6, Q1–Q4, Y1–Y18 and Z1–Z5 (2026-12-14, r15), delivery slices U1–U9, core pipeline, dialect packs and testing policy | [Architecture spine](arch-data-gateway/arch-data-gateway.md) · [Design index](arch-data-gateway/README.md) |
| See the options and decisions D1–D13 | [Brainstorm log](brainstorm-data-gateway/ideas.md) |
| Check the research behind it | [Codebase recon](research-data-gateway/digests/codebase-r1-1.md) · [Web r1](research-data-gateway/digests/web-r1-1.md) · [Web r2](research-data-gateway/digests/web-r2-1.md) · [DAB and keyset](research-data-gateway/digests/dab-and-keyset-r3-1.md) · [EF store probe](research-data-gateway/digests/ef-store-probe-r6-1.md) |

## SQL Safety (separate plan)

> A separate plan for the legacy SQL endpoints, outside the data gateway plan (Decision Z1, user, 2026-12-14; supersedes the P4 deferral). Not scheduled yet. Product roadmap: [docs/ProductRoadmap.md](../docs/ProductRoadmap.md#sql-endpoints).

Product and engineering readers can trace the standalone SQL Analysis library from scope to its dialect epics, and to the REST API Adoption epic that enforces the decision. Since 2026-12-14 nothing is parked in this plan and it follows the Decision O4 dialect order (~~Decision O1: Firebird → SAP SQL Anywhere → PostgreSQL → …~~; the data gateway follows Decision Z3 instead): PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → SQL Server 2008 / 2008 R2; Oracle is ignored for now. Since Decision Z7 (2026-12-15) a framework (Core and Toolkit) comes before the first dialect package. In SQL Safety the order sets priority only, and the PostgreSQL profile stays the reference contract until the user decides otherwise. PostgreSQL and SQL Server are specified and ready; Firebird is under research; SQL Anywhere proceeds offline, with engine qualification only on a DevOps-provided environment when designated (Decision O2); MySQL and MariaDB are planned in the roadmap. Each epic records its implementation boundary, qualification evidence and the testing policy: build from the engine spec, and run real-database tests only when designated. This private feature folder also stores the source-traced template corpus.

Decision Z6 (user, 2026-12-14) replaced the strict CRUD profile with **profile v2**: literals are allowed only in row-count and offset roles (plus three architect-proposed roles), a batch passes when every statement passes, function calls are facts, `UPDATE`/`DELETE` need a `WHERE`, session settings are pinned, and the REST API analyzes and executes the identical text, rewriting PostgreSQL `@name` to `$n`. Each dialect front end is learned from the engine's authoritative grammar; ~~Firebird ports its official `parse.y`~~. Template results are evidence only: consumers fix their queries. [CRUD profile v2](../dialect-parser/crud-security-profile.md)

Decision Z7 (user, 2026-12-15) makes SQL Analysis an **extensible dialect compiler front-end framework**: Core (contracts, shared IR, registry, pipeline, profile v2 evaluator, conformance kit), a Toolkit (lexer kit, recursive-descent + Pratt parser base, version flags) and one dialect package per dialect. PostgreSQL and SQL Server wrap their vendor parsers; Firebird (no `parse.y` port), SAP SQL Anywhere, MySQL and MariaDB get our own parsers; vendor parsers and DevOps-provided engines are test oracles. Adding a dialect changes no Core, evaluator or REST API code. [Framework design](../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7)

| Need | Source |
|---|---|
| Check the implementation handoff and evidence | [Readiness review](readiness-review-v1.md) |
| Identify users, problem and scope | [Product brief](product-brief-v1.md) |
| Read numbered requirements and acceptance gates (PRD-07 retired by Decision Z6c) | [PRD](prd-v1.md) |
| Locate the canonical technical contracts | [Spec index](spec-v1.md) |
| Understand boundaries, the framework and its dialect packages, adapter selection and sequence | [Architecture](architecture-v1.md) · [Framework and dialect packages](architecture-v1.md#framework-and-dialect-packages) |
| Find the epics and their stories (Decision Z7 framework first, then the Decision O4 dialect order) | [SQL Analysis framework epic (Core and Toolkit)](epic-sql-analysis-framework/epic-sql-analysis-framework.md) · [PostgreSQL epic (reference contract)](epic-postgresql-analysis/epic-postgresql-analysis.md) · [Firebird epic (own parser)](epic-firebird-analysis/epic-firebird-analysis.md) · [SAP SQL Anywhere epic](epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md) · [MySQL epic (placeholder)](epic-mysql-analysis/epic-mysql-analysis.md) · [MariaDB epic (placeholder)](epic-mariadb-analysis/epic-mariadb-analysis.md) · [SQL Server epic](epic-sql-server-analysis/epic-sql-server-analysis.md) · [REST API Adoption epic](epic-rest-api-adoption/epic-rest-api-adoption.md) |
| Find real profile SQL for offline tests | [Templates corpus](corpus/README.md) |
| See the dialect order (incl. planned MySQL and MariaDB; Oracle ignored for now), effort estimates and separate capability gates | [Dialect roadmap](dialect-roadmap-v1.md) |
| Reproduce the experiments | [Server and driver probe](research-sql-safety/postgresql-18.6-probe/README.md) · [Native syntax oracle probe](research-sql-safety/native-syntax-probe/README.md) · [SAP SQL Anywhere .NET probe](research-sql-safety/sql-anywhere-parser-probe/README.md) |
| Read the research decision report: algorithms, POC capability, measurements | [Research report](research-sql-safety/research-sql-safety.md) |
| Read the evidence for Decision Z7: vendor parsers vs our own extensible front end, prior art, version model, correctness oracles, licensing and effort | [Dialect compiler research](research-dialect-compiler/research-dialect-compiler.md) · [Brief](research-dialect-compiler/brief.md) · [Claims](research-dialect-compiler/claims.md) |
| Reproduce the capability POCs and verification | [PostgreSQL analyzer POC](research-sql-safety/poc-crud-analyzer/README.md) · [SQL Server analyzer POC](research-sql-safety/poc-mssql-analyzer/README.md) · [Concurrency, Dapper and SqlClient verification](research-sql-safety/verify-r3/README.md) |
| Read primary-source research | [Parser candidates](research-sql-safety/digests/parsers.md) · [Injection literature](research-sql-safety/digests/injection.md) · [Verification](research-sql-safety/digests/verification.md) · [Algorithms](research-sql-safety/digests/algorithms-r1-1.md) · [SQL Server and gaps](research-sql-safety/digests/mssql-and-gaps-r2-1.md) |
