# Simple RDBMS API plans

## Priority 1: Simple RDBMS data gateway (updated 2026-12-14)

The SQL Safety plan (SQL Analysis) is a separate plan for the legacy SQL endpoints, outside the data gateway plan (Decision Z1, user, 2026-12-14; supersedes the P4 deferral). A new .NET 10 gateway and Vue 3.5 console live in the `simple-rdbms-rest-api` repository beside the untouched legacy API. The gateway keeps its own system store (SQLite by default), stores target connections with machine-bound encryption, analyzes target schemas, and runs single-table DML and upsert through `/graphql` (DAB-style `filter` / `orderBy`) and `/odata` with cursor pages of at most 1,000 rows and a 30 s timeout. MCP tools teach AI agents the schema and execute only where the system mode allows. Audit, telemetry, rate limit, blacklist and IAM are deferred to a later plan.

Since 2026-12-14 (spine Decisions N1–N5, O1–O3 and P1) nothing is parked, delivery is in vertical, UI-first slices that are clickable in the console when done, and a missing test environment never blocks work. Dialects follow one order (Decision O1): Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012+ → other Linux-installable engines in the PRD list (none today) → SQL Server 2008 / 2008 R2; Oracle is ignored for now. Firebird is the reference dialect of every slice. Database environments come from DevOps; the plan holds no environment setup (Decision O2). A core pipeline epic holds the dialect-neutral contracts (GraphQL/OData → QueryIR → validator → base SQL generator → executor), generic slices hold only dialect-neutral endpoint and feature work, and each dialect has its own dialect pack epic (Decisions O3 and P1, [13](arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md)).

| Slice | Usable outcome in the console | Stories | Refined |
|---|---|---|---|
| [R1 Console shell + BFF](initiative-data-gateway/tickets/epic-gw-r1-console-shell/epic-gw-r1-console-shell.md) | Shell, navigation and health page through the BFF | 2 | 2 |
| [R2 System store](initiative-data-gateway/tickets/epic-gw-r2-system-store/epic-gw-r2-system-store.md) | Zero-config start, key ring, setup wizard, system mode, settings | 4 | 4 |
| [Core pipeline](initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) (Decision P1) | Not clickable on its own: contracts and dialect-pack registry, validator, GraphQL and OData translators, base read and write SQL generators, executor, fake-pack harness | 8 | 8 |
| [R3 Connections (Firebird first)](initiative-data-gateway/tickets/epic-gw-r3-connections/epic-gw-r3-connections.md) | Test, save, search, environment, policy, recover credentials; other dialects arrive with their pack's Connect story | 6 | 6 |
| [R4 Schema, Analyze, monitoring](initiative-data-gateway/tickets/epic-gw-r4-schema-and-monitoring/epic-gw-r4-schema-and-monitoring.md) | SDL/CSDL generation, analyze orchestration, annotations, explorer, jobs, health, drift | 8 | 8 |
| [R5 Query endpoints](initiative-data-gateway/tickets/epic-gw-r5-query/epic-gw-r5-query.md) | `/graphql` and `/odata` read endpoints, cursors, playground with Dry run | 5 | 5 |
| [R6 Mutation endpoints](initiative-data-gateway/tickets/epic-gw-r6-mutations/epic-gw-r6-mutations.md) | Create, update, delete, upsert through `/graphql` and `/odata`; run writes from the playground with no confirmation (Decision Y1) | 3 | 3 |
| [R7 MCP + remaining](initiative-data-gateway/tickets/epic-gw-r7-mcp-and-remaining/epic-gw-r7-mcp-and-remaining.md) | MCP keys, tools, install page; flagged stores; Real-DB claims list (79 claims) | 6 | 6 |

| O1 order | Dialect pack epic (Decisions O3 and P1) | Stories | Count | Refined |
|---|---|---|---|---|
| 1 | [Firebird (reference)](initiative-data-gateway/tickets/epic-gw-dialect-firebird/epic-gw-dialect-firebird.md) | Connect, Analyze, Read SQL, Write SQL and errors | 4 | 4 |
| 2 | [SAP SQL Anywhere](initiative-data-gateway/tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md) | Connect, Analyze, Read SQL, Write SQL and errors | 4 | 4 |
| 3 | [PostgreSQL](initiative-data-gateway/tickets/epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md) | Connect, Analyze, Read SQL, Write SQL and errors | 4 | 4 |
| 4 | [MySQL](initiative-data-gateway/tickets/epic-gw-dialect-mysql/epic-gw-dialect-mysql.md) | Connect, Analyze, Read SQL, Write SQL and errors | 4 | 4 |
| 5 | [MariaDB](initiative-data-gateway/tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md) | Connect, Analyze, Read SQL, Write SQL and errors | 4 | 4 |
| 6 | [SQL Server 2012+](initiative-data-gateway/tickets/epic-gw-dialect-sql-server/epic-gw-dialect-sql-server.md) | Connect, Analyze, Read SQL, Write SQL and errors | 4 | 4 |
| 8 | [SQL Server 2008 / 2008 R2](initiative-data-gateway/tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md) | Connect, Analyze, Read SQL, Write SQL and errors | 4 | 4 |
| — | [Oracle](initiative-data-gateway/tickets/epic-gw-dialect-oracle/epic-gw-dialect-oracle.md) (ignored for now, Decision O1) | Placeholders (Connect, Analyze, Read SQL, Write SQL and errors) | 4 | 0 |

Counts come from `tickets.py status` (74 entries, 70 refined; the 4 unrefined are the four Oracle placeholders); each epic's Notes name the earlier slice or epic it waits on. Within a pack, Connect → Analyze → Read SQL → Write SQL and errors. A pack's Connect story waits on core stories 1 and 7, and Analyze reaches them through Connect; R3 story 1 waits on core stories 1, 7 and 8, and R3 never waits on a dialect pack. A pack's Read SQL story waits on core stories 5 and 8 and its Write SQL and errors story on core stories 6 and 7. The Firebird pack is the first one the R3, R5 and R6 console acceptance runs on. The former R3.1 epic was folded into the packs' Connect stories (Decision P1).

| Need | Source |
|---|---|
| Identify users, problem and scope | [Product brief](product-brief-data-gateway/product-brief-data-gateway.md) |
| Read the OKRs (OKR-N), capabilities (CAP-N), invariants (INV-N) and epic map (E01–E16), with the old FR/NFR ids mapped in the [requirement id map](prd-data-gateway/requirement-id-map.md) | [PRD](prd-data-gateway/prd-data-gateway.md) |
| Locate the canonical contract for each capability | [Spec index](spec-data-gateway/spec-data-gateway.md) |
| See the initiative, its 16 epics, OKRs and build order | [Initiative](initiative-data-gateway/initiative-data-gateway.md) |
| See the board: build waves, open-question blockers and the critical path | [Sprint plan](initiative-data-gateway/sprint-plan.md) |
| Read the architecture, decisions A–M, N1–N5, O1–O3, P1–P6, Q1–Q4, Y1–Y18 and Z1 (2026-12-14, r14), delivery slices, core pipeline, dialect pack epics and testing policy | [Architecture spine](arch-data-gateway/arch-data-gateway.md) · [Design index](arch-data-gateway/README.md) |
| See the options and decisions D1–D13 | [Brainstorm log](brainstorm-data-gateway/ideas.md) |
| Check the research behind it | [Codebase recon](research-data-gateway/digests/codebase-r1-1.md) · [Web r1](research-data-gateway/digests/web-r1-1.md) · [Web r2](research-data-gateway/digests/web-r2-1.md) · [DAB and keyset](research-data-gateway/digests/dab-and-keyset-r3-1.md) · [EF store probe](research-data-gateway/digests/ef-store-probe-r6-1.md) |

## SQL Safety (separate plan)

> A separate plan for the legacy SQL endpoints, outside the data gateway plan (Decision Z1, user, 2026-12-14; supersedes the P4 deferral). Not scheduled yet. Product roadmap: [docs/ProductRoadmap.md](../docs/ProductRoadmap.md#sql-endpoints).

Product and engineering readers can trace the standalone SQL Analysis library from scope to its dialect epics, and to the REST API Adoption epic that enforces the decision. Since 2026-12-14 nothing is parked and every plan follows one dialect order (Decision O1): Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012–2022 → SQL Server 2008 / 2008 R2; Oracle is ignored for now. In SQL Safety the order sets priority only, and the PostgreSQL profile stays the reference contract until the user decides otherwise. PostgreSQL and SQL Server are specified and ready; Firebird is under research; SQL Anywhere proceeds offline, with engine qualification only on a DevOps-provided environment when designated (Decision O2); MySQL and MariaDB are planned in the roadmap. Each epic records its implementation boundary, qualification evidence and the testing policy: build from the engine spec, and run real-database tests only when designated. This private feature folder also stores the source-traced template corpus.

| Need | Source |
|---|---|
| Check the implementation handoff and evidence | [Readiness review](readiness-review-v1.md) |
| Identify users, problem and scope | [Product brief](product-brief-v1.md) |
| Read numbered requirements and acceptance gates | [PRD](prd-v1.md) |
| Locate the canonical technical contracts | [Spec index](spec-v1.md) |
| Understand boundaries, adapter selection and sequence | [Architecture](architecture-v1.md) |
| Find the epics and their stories (dialect order) | [Firebird epic (research)](epic-firebird-analysis/epic-firebird-analysis.md) · [SAP SQL Anywhere epic](epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md) · [PostgreSQL epic (reference contract)](epic-postgresql-analysis/epic-postgresql-analysis.md) · [SQL Server epic](epic-sql-server-analysis/epic-sql-server-analysis.md) · [REST API Adoption epic](epic-rest-api-adoption/epic-rest-api-adoption.md) |
| Find real profile SQL for offline tests | [Templates corpus](corpus/README.md) |
| See the dialect order (incl. planned MySQL and MariaDB; Oracle ignored for now) and separate capability gates | [Dialect roadmap](dialect-roadmap-v1.md) |
| Reproduce the experiments | [Server and driver probe](research-sql-safety/postgresql-18.6-probe/README.md) · [Native syntax oracle probe](research-sql-safety/native-syntax-probe/README.md) · [SAP SQL Anywhere .NET probe](research-sql-safety/sql-anywhere-parser-probe/README.md) |
| Read the research decision report: algorithms, POC capability, measurements | [Research report](research-sql-safety/research-sql-safety.md) |
| Reproduce the capability POCs and verification | [PostgreSQL analyzer POC](research-sql-safety/poc-crud-analyzer/README.md) · [SQL Server analyzer POC](research-sql-safety/poc-mssql-analyzer/README.md) · [Concurrency, Dapper and SqlClient verification](research-sql-safety/verify-r3/README.md) |
| Read primary-source research | [Parser candidates](research-sql-safety/digests/parsers.md) · [Injection literature](research-sql-safety/digests/injection.md) · [Verification](research-sql-safety/digests/verification.md) · [Algorithms](research-sql-safety/digests/algorithms-r1-1.md) · [SQL Server and gaps](research-sql-safety/digests/mssql-and-gaps-r2-1.md) |
