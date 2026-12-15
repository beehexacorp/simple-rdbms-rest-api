---
type: initiative
title: "Callers of the legacy SQL endpoint get their SQL executed only after strict offline analysis"
okrs: []
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/product-brief-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/dialect-parser/compiler-design.md
  - simple-rdbms-rest-api/dialect-parser/crud-security-profile.md
companions:
  - simple-rdbms-rest-api/bmad-output/spec-v1.md
  - simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md
  - simple-rdbms-rest-api/bmad-output/readiness-review-v1.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md
  - simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md
after: []
risk: high
---

# Callers of the legacy SQL endpoint get their SQL executed only after strict offline analysis

**Answer first.** This is the master document of the SQL Analysis plan (Decision Z1). The REST API endpoint `POST /api/sql/{connectionId}/query` will run caller SQL only after the SQL Analysis framework has analyzed exactly that text in its own dialect and CRUD profile v2 has returned `allow_candidate` for every statement. The plan has nine epics, in this build order: the framework, the PostgreSQL and Firebird dialect packages, the framework contract freeze, the SAP SQL Anywhere, MySQL, MariaDB and SQL Server dialect packages, and the REST API adoption. Nothing is implemented yet. Implementation starts when the user approves it (AGENTS.md: plan before code). The board, waves and every ticket's status are in the [sprint plan](sprint-plan.md).

## Description

Many legacy systems integrate through the SQL endpoint `POST /api/sql/{connectionId}/query`. Today the endpoint passes the caller's SQL and a parameter dictionary to Dapper after a regex check, and that check does not reliably keep requests inside a CRUD-only boundary ([Product Roadmap, SQL Endpoints](../../docs/ProductRoadmap.md#sql-endpoints)). The SQL Analysis plan replaces the regex check with parsing. A dialect front end turns the SQL text into a syntax tree. Shared rules then inspect facts from that tree, not the raw text.

Decision Z7 makes SQL Analysis one framework with plug-in dialect packages. Core holds the contracts, the shared IR, the dialect registry, the pipeline and the CRUD profile v2 evaluator. The Toolkit holds the lexer and parser machinery. Each dialect is one registered package, so a new database or version is added without changing Core, the evaluator or the REST API. The REST API resolves the connection's dialect package through the registry. It executes a request only when every statement passes.

## Outcome

A caller sends SQL to `POST /api/sql/{connectionId}/query` for a PostgreSQL or SQL Server connection. The REST API executes the request only when the analyzer accepts every statement. A rejected request returns HTTP 400 ProblemDetails with the decision and `SQLS_*` reason codes and sends no command to the database. Each further dialect (Firebird, SAP SQL Anywhere, MySQL, MariaDB) is added as a package that passes the shared conformance kit.

## Scope and boundaries

| In scope | Out of scope |
| --- | --- |
| The legacy SQL endpoint `POST /api/sql/{connectionId}/query` in `src/SimpleRDBMSRestfulAPI` (REST API adoption epic only) | The data gateway (`gateway/`, `console/`): it generates its own SQL from GraphQL and OData and needs no SQL parser ([data gateway initiative](../initiative-data-gateway/initiative-data-gateway.md)) |
| The SQL Analysis framework: Core, Toolkit, conformance kit and the contract 1.0 freeze | The entity endpoint `POST /api/entity/{connectionId}/query` and `BuildQuery`: trusted code, parked in the REST API adoption epic |
| Dialect packages in Decision O4 order: PostgreSQL 18.6, Firebird 3.0 (dialect 3), SAP SQL Anywhere 17, MySQL 8.4 (placeholder), MariaDB 11.x (placeholder), SQL Server 2008–2022 | Oracle (set aside); installing or administering database servers (DevOps work, AGENTS.md) |
| Offline verification by default: unit tests, mocked drivers and goldens from each dialect's official syntax | Default runs against real databases: `RealDb` tests are opt-in and run only on a DevOps-provided database that the user designates, and the test then removes everything it created |

Until these controls ship, endpoint owners follow the [SQL endpoint usage policy](../../docs/SqlEndpointUsagePolicy.md).

## Capabilities

The capabilities of this initiative are the PRD requirements it delivers, taken from [prd-v1.md](../prd-v1.md). PRD numbering is stable, and a retired requirement keeps its id.

| ID | Capability (PRD requirement, short form) | Owning epics |
| --- | --- | --- |
| PRD-01 | Analyze SQL with an explicit dialect profile and return versioned, structured findings without opening a database connection | 1, 2, 3, 5, 6, 7, 8 |
| PRD-02 | Report statement family, operation, targets, scopes, WHERE presence, literal sites with grammar role, function calls, binding, pagination and effects | 2, 3, 5, 6, 7, 8 |
| PRD-03 | Apply CRUD profile v2 to every statement and to the batch | 1, 2, 3, 5, 6, 7, 8 |
| PRD-04 | Report published pattern suspicions separately from provenance-backed structural evidence | 1, 2, 5, 8 |
| PRD-05 | Publish a qualification manifest and conformance results for each claimed dialect, version, driver and mode | 1, 2, 3, 5, 6, 7, 8 |
| PRD-06 | Report pagination clause presence and provable bounds | 2, 3, 5, 8 |
| ~~PRD-07~~ | Retired 2026-12-14 by Decision Z6c: function calls are facts (PRD-02), not an allowlist | — |
| PRD-08 | The REST API applies the evaluator decision to `POST /api/sql/{connectionId}/query` before execution and executes exactly the analyzed text | 9 |
| PRD-09 | Add each dialect, and each version of a dialect, as a separately registered package on the shared framework | 1, 2, 3, 4, 5, 6, 7, 8 |

## Decision log summary

| Decision | Date and owner | What it decides | Authoritative source |
| --- | --- | --- | --- |
| Z1 | 2026-12-14, user | SQL Analysis is a separate plan for the legacy SQL endpoints, outside the data gateway plan, and is not deferred (supersedes the P4 deferral) | [Product Roadmap, SQL Analysis](../../docs/ProductRoadmap.md#sql-analysis) · [AGENTS.md](../../AGENTS.md#plan-shape-user-decisions-2026-12-14-z2z5) |
| Z6 | 2026-12-14, user | CRUD profile v2 (`crud-strict-v2`): literal role allowlist (Z6b), function calls as facts (Z6c), batches pass when every statement passes (Z6g), the REST API analyzes exactly the text it executes (Z6i, Z6j) | [CRUD security profile](../../dialect-parser/crud-security-profile.md#security-argument-decision-z6) · [Dialect roadmap](../dialect-roadmap-v1.md) |
| Z7 | 2026-12-15, user | One extensible framework (Core, shared IR, registry, evaluator, Toolkit, conformance kit) with one dialect package per dialect; the framework epic comes before every package epic | [Compiler design, framework and dialect packages](../../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7) |
| Z8 | 2026-12-15, user | Grammar sources are a code-review rule: our own parsers are written from public syntax documentation, and no engine source code is copied; no clean-room approval gate exists | [Compiler design, grammar sources](../../dialect-parser/compiler-design.md#grammar-sources-decision-z8) |
| O4 | 2026-12-14, user | Dialect order PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → SQL Server 2008; Oracle set aside | [Dialect roadmap](../dialect-roadmap-v1.md) |

## Plan documents

The loose plan documents stay at the `bmad-output/` root, and their links are unchanged. This file links them as its sources and companions.

| Document | What it gives the reader |
| --- | --- |
| [Product brief](../product-brief-v1.md) | Users, problem, scope and success |
| [PRD](../prd-v1.md) | Numbered requirements PRD-01 … PRD-09 and their verification gates |
| [Architecture](../architecture-v1.md) | Boundaries, the framework and its dialect packages, the REST API adoption boundary |
| [Spec index](../spec-v1.md) | The canonical technical contracts |
| [Compiler design](../../dialect-parser/compiler-design.md) | Framework design, extension points, grammar sources and the test-oracle strategy |
| [CRUD profile v2](../../dialect-parser/crud-security-profile.md) | The normative policy the evaluator applies |
| [Dialect roadmap](../dialect-roadmap-v1.md) | Decision O4 order, per-dialect status and effort estimates |
| [Readiness review](../readiness-review-v1.md) | Implementation handoff and evidence |
| [SQL Safety research](../research-sql-safety/research-sql-safety.md) | Algorithms, POC capability and measurements |
| [Dialect compiler research](../research-dialect-compiler/research-dialect-compiler.md) | Evidence for Decision Z7: vendor parsers versus our own front end, licensing and effort |
| [Brainstorm log](../brainstorm-sql-analysis/ideas.md) | The options considered |

## Epics

Build order is the order of [tickets/tickets.toml](tickets/tickets.toml). Each epic waits only on earlier epics, and every cross-epic wait is a declared `after` of the form `"<epic id>.<entry id>"`.

| Epic id | Epic | Entries (live + dropped) | Delivers | After |
| --- | --- | --- | --- | --- |
| 1 | [SQL Analysis framework](tickets/epic-sql-analysis-framework/epic-sql-analysis-framework.md) | 4 | Core, `ISqlAnalyzer`, registry, CRUD profile v2 evaluator, Toolkit and conformance kit | — |
| 2 | [PostgreSQL SQL analysis](tickets/epic-postgresql-analysis/epic-postgresql-analysis.md) | 6 | libpg_query-backed package, own lexer and `@name`→`$n` rewriter, rules, qualification | 1 |
| 3 | [Firebird SQL analysis for SQL Account](tickets/epic-firebird-analysis/epic-firebird-analysis.md) | 4 + 3 | Our own Firebird 3.0 parser on the Toolkit, IR mapper, rules, qualification | 1 |
| 4 | [Framework contract 1.0 freeze](tickets/epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md) | 1 | Contract 1.0 sign-off and the public API guard (the former framework story 5) | 1, 3 |
| 5 | [SAP SQL Anywhere SQL analysis](tickets/epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md) | 3 | Our own SQL Anywhere 17 parser, IR mapper, rules, qualification | 1 |
| 6 | [MySQL SQL analysis](tickets/epic-mysql-analysis/epic-mysql-analysis.md) (placeholder) | 0 + 1 | Not scheduled; stories are written after the user's go-ahead | 4 |
| 7 | [MariaDB SQL analysis](tickets/epic-mariadb-analysis/epic-mariadb-analysis.md) (placeholder) | 0 + 1 | Not scheduled; extends the MySQL package | 6 |
| 8 | [SQL Server T-SQL analysis](tickets/epic-sql-server-analysis/epic-sql-server-analysis.md) | 4 | ScriptDom-backed package, TSql100–TSql160, rules, qualification | 1 |
| 9 | [REST API SQL requests run only after strict analysis](tickets/epic-rest-api-adoption/epic-rest-api-adoption.md) | 3 | The gate on `POST /api/sql/{connectionId}/query`: PostgreSQL first, then SQL Server | 1, 2, 8 |

```mermaid
flowchart LR
  E1[1 Framework] --> E2[2 PostgreSQL]
  E1 --> E3[3 Firebird] --> E4[4 Contract freeze] --> E6[6 MySQL] --> E7[7 MariaDB]
  E1 --> E5[5 SAP SQL Anywhere]
  E1 --> E8[8 SQL Server]
  E2 -->|stories 9.3, 9.1| E9[9 REST API adoption]
  E8 -->|story 9.2| E9
```

Why this order (Decisions O4 and Z7, checked against the epic files):

- The framework comes first because every package consumes its contracts, evaluator, Toolkit and conformance kit (Decision Z7).
- The dialect packages follow Decision O4: PostgreSQL, Firebird, SAP SQL Anywhere, MySQL, MariaDB, SQL Server.
- The contract freeze sits after Firebird. The freeze waits on Firebird stories 5 and 6, and Firebird waits on framework stories 1–4. As framework story 5, the freeze made the two epics wait on each other.
- The REST API adoption is listed last because its SQL Server story 9.2 needs the qualified SQL Server package (8.4). The adoption stays PostgreSQL-first: stories 9.3 and 9.1 wait only on epics 1 and 2, so `tickets.py next` offers them right after PostgreSQL qualification (2.4), before Firebird is finished.

## Notes

- Decision: 2026-12-15 (SQL Analysis initiative restructure). The eight standalone epic folders moved from `bmad-output/` into `tickets/` with `git mv`. Every "Waits on" note became a declared `after`, and the old notes are struck through or marked superseded. The MySQL and MariaDB placeholders have no live entry, so their waits are epic gates in their frontmatter: MySQL `after: ["4.1"]`, MariaDB `after: ["epic-mysql-analysis"]`.
- Decision: 2026-12-15 (for the user's confirmation). Framework story 5 moved to the new epic 4 (ref 4.1), and the REST API adoption epic is listed after SQL Server. Without these two placements, `tickets.py` reports an `order_conflict`: an epic would wait on a later epic. The alternative is to keep framework story 5 and list the REST API adoption third, and to accept that conflict.
