# Simple RDBMS plan index

**Answer first.** This folder holds two plans. Each plan is a BMAD initiative (a planned outcome split into epics and tickets) with one master document, one ticket board and one sprint plan. Neither plan has started implementation. Open the master document to understand a plan, and open its sprint plan to see the build order and the live status of every ticket.

| Plan | Purpose | Master document | Sprint plan and status board | Epics and ticket status | Current state |
|---|---|---|---|---|---|
| **Data Gateway** | Build the new Simple RDBMS data gateway (`gateway/`, `console/`): single-table reads and writes on PostgreSQL, then Firebird, through GraphQL and OData, with no raw SQL | [Data Gateway initiative](initiative-data-gateway/initiative-data-gateway.md) | [Data Gateway sprint plan](initiative-data-gateway/sprint-plan.md) | 9 epics (U1–U9), 50 tickets: ✅ 50 Approved, 📝 0 Draft, 🔨 0 Doing, 🏁 0 Done; 16 build waves | 📝 Planned, not started. Wave 1 (17.1) is ready to start |
| **SQL Analysis** | Protect the legacy SQL endpoint `POST /api/sql/{connectionId}/query`: parse caller SQL per dialect and execute it only when CRUD profile v2 accepts every statement | [SQL Analysis initiative](initiative-sql-analysis/initiative-sql-analysis.md) | [SQL Analysis sprint plan](initiative-sql-analysis/sprint-plan.md) | 9 epics, 30 tickets: 25 live (✅ 19 Approved, 📝 6 Draft) and 🗑️ 5 Dropped; 0 Doing, 0 Done; 7 build waves | 📝 Planned, not started. ⏳ Waits for the user's start-implementation approval |

Counts come from the status boards that `tickets.py status` generated on 2026-12-15. Items that are not in either plan (MCP agent access, further gateway dialects, SQL allowlist, rate limiting and others) are on the [Product Roadmap](../docs/ProductRoadmap.md).

```mermaid
flowchart LR
  R[Product Roadmap<br/>docs/ProductRoadmap.md] --> G[Data Gateway initiative]
  R --> S[SQL Analysis initiative]
  G --> GS[Data Gateway sprint plan]
  S --> SS[SQL Analysis sprint plan]
  G -.-> GR[Data Gateway roadmap container<br/>MCP and further dialects]
  G -->|builds| P1[gateway/ and console/]
  S -->|gates| P2[legacy POST /api/sql/connectionId/query]
```

## How to read the status

Each ticket has a refinement flag (`refined`) and a BMAD status (`status`). The sprint plans translate them into these words.

| Word | BMAD field and value | Board state |
|---|---|---|
| 📝 Draft | `refined: false` | 📋 backlog |
| ✅ Approved | `refined: true`, status `ready-for-dev` (or not set) | 📋 backlog |
| 🔨 Doing | status `in-progress` (`blocked` also shows as in-progress) | 🔨 in-progress |
| 🔍 Review | status `in-review` (or `built`) | 🔍 review |
| 🏁 Done | status `done` | 🏁 done |
| 🗑️ Dropped | status `dropped`; kept as history, and its id is never reused | 🗑️ dropped |

The sprint plans are the live status. Each is a derived view of the ticket board, so do not edit a status there by hand. After any ticket change, regenerate the sprint plan from the BMAD ticket script:

| Plan | Board and status | Ready now |
|---|---|---|
| Data Gateway | `tickets.py status initiative-data-gateway` | `tickets.py next initiative-data-gateway` |
| SQL Analysis | `tickets.py status simple-rdbms-rest-api/bmad-output/initiative-sql-analysis` | `tickets.py next simple-rdbms-rest-api/bmad-output/initiative-sql-analysis` |

Each sprint plan's "Source and method" section lists the exact commands and the scripts that compute the build waves.

## Data Gateway plan

The Data Gateway plan delivers release 1 of the Simple RDBMS data gateway: a new .NET 10 service and a Vue 3.5 console in this repository, beside the unchanged legacy REST API. Release 1 designs the core pipeline (GraphQL/OData → QueryIR → validator → SQL generator → executor) and its dialect pack contract first ([core pipeline design](arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md)). It then ships nine UI-visible slices, U1–U9; each slice ends with something a person can see, click and test in the console. Release 1 supports PostgreSQL (the reference dialect) and then Firebird (Decision Z3).

MCP agent access and the further dialect packs (SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012 and later, SQL Server 2008 / 2008 R2; Oracle set aside) are not in release 1. They are on the [Product Roadmap](../docs/ProductRoadmap.md#data-gateway) ([MCP Agent Access](../docs/ProductRoadmap.md#mcp-agent-access), [Further Dialect Adapters](../docs/ProductRoadmap.md#further-dialect-adapters)), and their tickets wait in the [Data Gateway roadmap container](initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md). The SQL Analysis plan is separate (Decision Z1).

### Data Gateway documents in reading order

| Step | Document | What it gives the reader |
|---|---|---|
| 1 | [Initiative (master document)](initiative-data-gateway/initiative-data-gateway.md) | Outcome, OKRs (OKR-1, OKR-2), capabilities CAP-1 … CAP-13, invariants INV-N, epic map and boundaries |
| 2 | [Product brief](product-brief-data-gateway/product-brief-data-gateway.md) | Users, problem and scope |
| 3 | [PRD](prd-data-gateway/prd-data-gateway.md) · [Requirement id map](prd-data-gateway/requirement-id-map.md) | OKRs, capabilities, invariants and the epic map E01–E09 (= U1–U9); the map translates the old FR/NFR and E01–E16 ids |
| 4 | [Architecture spine](arch-data-gateway/arch-data-gateway.md) · [Design index](arch-data-gateway/README.md) | Decisions A–M, N1–N5, O1–O3, P1–P6, Q1–Q4, Y1–Y18 and Z1–Z5, delivery slices U1–U9, core pipeline, dialect packs and testing policy |
| 5 | [Spec index](spec-data-gateway/spec-data-gateway.md) | The canonical contract for each capability |
| 6 | [Sprint plan](initiative-data-gateway/sprint-plan.md) | Build waves, critical path (16 entries, 17.1 → 23.6), status board and the old → new ticket refs |
| 7 | Epics | See the build order below |
| 8 | Research | [Brainstorm log (options and decisions D1–D13)](brainstorm-data-gateway/ideas.md) · [Codebase recon](research-data-gateway/digests/codebase-r1-1.md) · [Web r1](research-data-gateway/digests/web-r1-1.md) · [Web r2](research-data-gateway/digests/web-r2-1.md) · [DAB and keyset](research-data-gateway/digests/dab-and-keyset-r3-1.md) · [Connection health](research-data-gateway/digests/connection-health-r4-1.md) · [Background jobs](research-data-gateway/digests/background-jobs-r5-1.md) · [EF store probe](research-data-gateway/digests/ef-store-probe-r6-1.md) |
| 9 | Dialect research | [PostgreSQL](research-data-gateway/digests/dialect-postgresql.md) · [Firebird](research-data-gateway/digests/dialect-firebird.md) · [SAP SQL Anywhere](research-data-gateway/digests/dialect-sql-anywhere.md) · [MySQL](research-data-gateway/digests/dialect-mysql.md) · [MariaDB](research-data-gateway/digests/dialect-mariadb.md) · [SQL Server](research-data-gateway/digests/dialect-sql-server.md) · [SQL Server 2008](research-data-gateway/digests/dialect-sql-server-2008.md) · [Oracle](research-data-gateway/digests/dialect-oracle.md) |

### Data Gateway epics in build order

Initiative epic id 16+n is PRD epic E0n and slice Un. All tickets are ✅ Approved and on the 📋 backlog.

| Slice | Epic id | Epic | Tickets | What a person sees in the console |
|---|---|---|---|---|
| U1 | 17 | [Console shell and gateway health](initiative-data-gateway/tickets/epic-gw-u1-console-shell-and-health/epic-gw-u1-console-shell-and-health.md) | 2 | The console through the BFF, gateway health and every page in the navigation |
| U2 | 18 | [System store, key ring and settings](initiative-data-gateway/tickets/epic-gw-u2-system-store-and-settings/epic-gw-u2-system-store-and-settings.md) | 4 | Store and key ring status, the store switch and the Settings page |
| U3 | 19 | [Connect to PostgreSQL](initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md) | 9 | Test, save, find, edit, retest, delete and recover PostgreSQL connections |
| U4 | 20 | [Analyze and annotate a PostgreSQL schema](initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/epic-gw-u4-analyze-and-annotate-postgresql.md) | 4 | Analyze, the Schema explorer, notes, enum values and hidden columns |
| U5 | 21 | [Preview PostgreSQL SQL in the playground](initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md) | 9 | SDL and CSDL, and the SQL a GraphQL or OData query compiles to (dry run) |
| U6 | 22 | [Read and page PostgreSQL rows](initiative-data-gateway/tickets/epic-gw-u6-read-and-page-postgresql-rows/epic-gw-u6-read-and-page-postgresql-rows.md) | 6 | Reads and **Next page** with no duplicate or skipped rows |
| U7 | 23 | [Write PostgreSQL rows from the playground](initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/epic-gw-u7-write-postgresql-rows.md) | 6 | Create, update, delete and upsert rows |
| U8 | 24 | [Monitor connections and background jobs](initiative-data-gateway/tickets/epic-gw-u8-monitor-connections-and-jobs/epic-gw-u8-monitor-connections-and-jobs.md) | 4 | Connection health, schema drift and background job runs |
| U9 | 25 | [Firebird end to end](initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/epic-gw-u9-firebird-end-to-end.md) | 6 | All of the above on a Firebird database |
| | | **Total** | **50** | |

The [Real-DB claims list](initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) (25.6) is a non-blocking, cross-slice task. It runs only when the user provides a DevOps-prepared database and designates the claims to verify, so the sprint plan does not schedule it.

## SQL Analysis plan

The SQL Analysis plan (also called SQL Safety) is a separate plan for the legacy SQL endpoints, outside the Data Gateway plan (Decision Z1, user, 2026-12-14; it supersedes the earlier P4 deferral). It replaces the regex check on `POST /api/sql/{connectionId}/query` with parsing: a dialect front end turns the SQL text into a syntax tree, and shared rules inspect facts from that tree. Until these controls ship, endpoint owners follow the [SQL Endpoint Usage Policy](../docs/SqlEndpointUsagePolicy.md). Product roadmap entry: [SQL Endpoints](../docs/ProductRoadmap.md#sql-endpoints).

Three user decisions shape the plan:

- **Decision Z6 (2026-12-14): CRUD profile v2.** Literals are allowed only as row counts and offsets (plus three architect-proposed roles), a batch passes when every statement passes, function calls are reported as facts, `UPDATE` and `DELETE` need a `WHERE`, session settings are pinned, and the REST API analyzes and executes the identical text, rewriting PostgreSQL `@name` to `$n`. Consumers whose queries break these rules fix their queries. [CRUD profile v2](../dialect-parser/crud-security-profile.md)
- **Decision Z7 (2026-12-15): one extensible framework.** Core (contracts, shared IR, registry, pipeline, profile v2 evaluator, conformance kit), a Toolkit (lexer kit, recursive-descent and Pratt parser base, version flags) and one dialect package per dialect. PostgreSQL and SQL Server wrap their vendors' parsers; Firebird, SAP SQL Anywhere, MySQL and MariaDB get our own parsers. Adding a dialect changes no Core, evaluator or REST API code. [Framework design](../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7)
- **Decision O4 (2026-12-14): dialect order.** PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → SQL Server 2008 / 2008 R2; Oracle is set aside. The order sets priority only; the PostgreSQL profile stays the reference contract. (~~Decision O1: Firebird → SAP SQL Anywhere → PostgreSQL → …~~ is superseded.)

### SQL Analysis documents in reading order

The loose plan documents stay at the `bmad-output/` root, and the normative specifications stay in `dialect-parser/`; their links are unchanged.

| Step | Document | What it gives the reader |
|---|---|---|
| 1 | [Initiative (master document)](initiative-sql-analysis/initiative-sql-analysis.md) | Scope, capabilities PRD-01 … PRD-09, decision log, plan documents, epics and build order |
| 2 | [Product brief](product-brief-v1.md) | Users, problem and scope |
| 3 | [PRD](prd-v1.md) | Numbered requirements and acceptance gates (PRD-07 retired by Decision Z6c) |
| 4 | [Architecture](architecture-v1.md) · [Framework and dialect packages](architecture-v1.md#framework-and-dialect-packages) | Boundaries, the framework and its dialect packages, adapter selection and sequence |
| 5 | [Spec index](spec-v1.md) · [Compiler design](../dialect-parser/compiler-design.md) · [CRUD profile v2](../dialect-parser/crud-security-profile.md) · [Specification index](../dialect-parser/README.md) | The canonical technical contracts and the normative policy the evaluator applies |
| 6 | [Sprint plan](initiative-sql-analysis/sprint-plan.md) | Build waves, critical path (7 entries, 2.5 → 9.2), blockers and human decisions, and every ticket's status |
| 7 | Epics | See the build order below |
| 8 | [Dialect roadmap](dialect-roadmap-v1.md) · [Readiness review](readiness-review-v1.md) | Decision O4 order (with planned MySQL and MariaDB; Oracle set aside), effort estimates and capability gates; the implementation handoff and evidence |
| 9 | Research | [Research report (algorithms, POC capability, measurements)](research-sql-safety/research-sql-safety.md) · [Dialect compiler research (evidence for Decision Z7)](research-dialect-compiler/research-dialect-compiler.md) · [Brief](research-dialect-compiler/brief.md) · [Claims](research-dialect-compiler/claims.md) · [Brainstorm log](brainstorm-sql-analysis/ideas.md) |
| 10 | Reproducible experiments | [Server and driver probe](research-sql-safety/postgresql-18.6-probe/README.md) · [Native syntax oracle probe](research-sql-safety/native-syntax-probe/README.md) · [SAP SQL Anywhere .NET probe](research-sql-safety/sql-anywhere-parser-probe/README.md) · [SAP engine probe](research-sql-safety/sap-engine-r4/README.md) · [PostgreSQL analyzer POC](research-sql-safety/poc-crud-analyzer/README.md) · [SQL Server analyzer POC](research-sql-safety/poc-mssql-analyzer/README.md) · [Concurrency, Dapper and SqlClient verification](research-sql-safety/verify-r3/README.md) |
| 11 | Primary-source digests | [Parser candidates](research-sql-safety/digests/parsers.md) · [Injection literature](research-sql-safety/digests/injection.md) · [Verification](research-sql-safety/digests/verification.md) · [Algorithms](research-sql-safety/digests/algorithms-r1-1.md) · [SQL Server and gaps](research-sql-safety/digests/mssql-and-gaps-r2-1.md) · [Firebird](research-sql-safety/digests/firebird-r1-1.md) |
| 12 | Test data | [Templates corpus (real profile SQL for offline tests)](corpus/README.md) |

### SQL Analysis epics in build order

The framework comes first (Decision Z7), then the dialect packages in Decision O4 order. Counts are live tickets; dropped tickets are kept as history.

| Epic id | Epic | Live tickets | Status of live tickets | Waits on epics |
|---|---|---|---|---|
| 1 | [SQL Analysis framework (Core and Toolkit)](initiative-sql-analysis/tickets/epic-sql-analysis-framework/epic-sql-analysis-framework.md) | 4 | ✅ 4 Approved | — |
| 2 | [PostgreSQL SQL analysis (reference contract)](initiative-sql-analysis/tickets/epic-postgresql-analysis/epic-postgresql-analysis.md) | 6 | ✅ 6 Approved | 1 |
| 3 | [Firebird SQL analysis for SQL Account (own parser)](initiative-sql-analysis/tickets/epic-firebird-analysis/epic-firebird-analysis.md) | 4 (+ 3 dropped) | ✅ 1 Approved · 📝 3 Draft | 1 |
| 4 | [Framework contract 1.0 freeze](initiative-sql-analysis/tickets/epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md) | 1 | 📝 1 Draft | 1, 3 |
| 5 | [SAP SQL Anywhere SQL analysis](initiative-sql-analysis/tickets/epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md) | 3 | ✅ 2 Approved · 📝 1 Draft | 1 |
| 6 | [MySQL SQL analysis (placeholder)](initiative-sql-analysis/tickets/epic-mysql-analysis/epic-mysql-analysis.md) | 0 (+ 1 dropped) | 💤 Not scheduled | 4 |
| 7 | [MariaDB SQL analysis (placeholder)](initiative-sql-analysis/tickets/epic-mariadb-analysis/epic-mariadb-analysis.md) | 0 (+ 1 dropped) | 💤 Not scheduled | 6 |
| 8 | [SQL Server T-SQL analysis](initiative-sql-analysis/tickets/epic-sql-server-analysis/epic-sql-server-analysis.md) | 4 | ✅ 4 Approved | 1 |
| 9 | [REST API Adoption: SQL requests run only after strict analysis](initiative-sql-analysis/tickets/epic-rest-api-adoption/epic-rest-api-adoption.md) | 3 | ✅ 2 Approved · 📝 1 Draft | 1, 2, 8 |
| | **Total** | **25 (+ 5 dropped)** | ✅ 19 Approved · 📝 6 Draft | |

The REST API Adoption epic is listed last because its SQL Server story (9.2) needs the qualified SQL Server package (8.4). It stays PostgreSQL-first: stories 9.3 and 9.1 wait only on the framework and PostgreSQL. The [sprint plan](initiative-sql-analysis/sprint-plan.md#blockers-and-human-decisions) lists the pending decisions: start implementation, approve this epic order, and refine the six Draft tickets (3.1, 3.5, 3.6, 4.1, 5.3, 9.3).

## Shared and historical artifacts

| Artifact | Kind | Use it for |
|---|---|---|
| [Product Roadmap](../docs/ProductRoadmap.md) | Shared | Product-level entry point: plans in progress and items not in either plan |
| [SQL Endpoint Usage Policy](../docs/SqlEndpointUsagePolicy.md) | Shared | Rules for using the legacy SQL endpoints until SQL Analysis ships |
| [Agent instructions](../AGENTS.md) | Shared | Hard rules for both plans: DevOps-provided databases, cleanup after each real-database test, plan before code |
| [Data Gateway roadmap container](initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md) | Parked | MCP agent access (epic 8, OKR-3) and the further dialect packs (epics 10, 12–16), kept refined but unscheduled |
| Dropped Data Gateway epics 1–7, 9 and 11 in [`initiative-data-gateway/tickets/`](initiative-data-gateway/initiative-data-gateway.md#capabilities) | Historical | The pre-Z4 epics (R1–R6, core pipeline, Firebird and PostgreSQL packs); every story moved into U1–U9 |
| [Data Gateway ticket tree validation report](validation-report-ticket-tree-data-gateway.md) | Historical | Findings on the pre-replan tree (16 epics, 74 entries); its counts are superseded |
| [Product brief validation](product-brief-data-gateway/validation-report-product-brief-data-gateway.md) · [PRD validation](prd-data-gateway/validation-report-prd-data-gateway.md) · [Architecture validation](arch-data-gateway/validation-report-arch-data-gateway.md) | Historical | Read-only validation reports of the Data Gateway plan documents |
| [Historical proposals](../docs/ProductRoadmap.md#historical-proposals) | Historical | Earlier SQL Server, role-based access and logging proposals |
