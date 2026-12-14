---
type: initiative
title: "Developers and agents get safe single-table access to customer databases through one gateway"
okrs: ["OKR-1", "OKR-2", "OKR-3"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/product-brief-data-gateway/product-brief-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/README.md
after: []
risk: high
---

# Developers and agents get safe single-table access to customer databases through one gateway

## Description

The new .NET 10 service `beehexa.rdbms.gateway`, its Vue console behind `hexasync.bff` and its MCP endpoint give integration developers, integration apps and AI agents single-table, parameterized access to customer databases through GraphQL, OData and MCP, with no raw SQL. Sixteen epics deliver it, taken verbatim from the [PRD Epic map](../prd-data-gateway/prd-data-gateway.md#epic-map): seven UI-first slices (R1–R7), one core pipeline epic and eight dialect pack epics. The board and the sprint order are in [sprint-plan.md](sprint-plan.md).

## Outcome

Integration developers and AI agents read and write customer databases through one gateway, with no raw SQL, from the first run, graded by three pass/fail key results.

## OKRs

Each key result is pass/fail and is verified by tests (user decision 2026-12-14, PRD [OKRs](../prd-data-gateway/prd-data-gateway.md#okrs)); the Passable, Good and Excellent bands are not used.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Children |
| --- | --- | --- | --- | --- | --- |
| OKR-1 | Zero-config start | No gateway exists | The first run with no environment variables creates the SQLite store, runs the migrations and serves the console | Start test on an empty data dir: health shows `provider=sqlite, source=default`, every migration is applied, and a Playwright test loads the console through the BFF; at E02 acceptance and every release build | E01, E02 |
| OKR-2 | Paging with no duplicate or skipped rows | The legacy API has no cursor paging | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once | Contract tests: 1,003 rows with duplicate sort keys return each id once; OData `@odata.nextLink` pages equal GraphQL pages; golden seek SQL per dialect with mocked drivers; same-rows checks on real databases go to the Real-DB claims list | E02, E03, E06, E09–E15 |
| OKR-3 | No agent execution on production in sandbox mode | The legacy API has no agent guard | While the system mode is `sandbox`, no MCP tool executes SQL on a connection whose environment is `production` | Server-side tests for each MCP sample, execute and mutate tool; at E08 acceptance | E02, E04, E08 |

## Capabilities

Taken verbatim from the PRD [Capabilities Matrix](../prd-data-gateway/prd-data-gateway.md#capabilities-matrix).

| ID | Capability / Workstream | Owning Children | OKRs Moved |
| --- | --- | --- | --- |
| CAP-1 | Console shell and health: gateway skeleton, health API, BFF proxy, console shell with navigation and system-mode bar | E01 | OKR-1 |
| CAP-2 | System store: zero-config SQLite start, restart-only store switch, flagged store providers | E02, E08 | OKR-1 |
| CAP-3 | Machine-bound secrets: key ring, canary, key-mismatch flag and credential recovery | E02, E04 | OKR-1 |
| CAP-4 | System mode and settings | E02 | OKR-3 |
| CAP-5 | System-entity lists: full-text search, advanced filter, order and cursor pages | E02, E04, E05, E08 | OKR-2 |
| CAP-6 | Connection management: test, save, manage, environment, policy, health conditions, console Connect stepper | E04, E05 | OKR-3 |
| CAP-7 | Schema learning: analyze runs, versioned snapshots, annotations, GraphQL SDL and OData CSDL | E05, E09–E15 | — |
| CAP-8 | Background monitoring: job engine and management, health check, drift check, stall reaper | E05 | — |
| CAP-9 | Core pipeline: GraphQL/OData → QueryIR → validator → base SQL generator → executor, dialect-pack registry | E03 | OKR-2 |
| CAP-10 | Table reads: GraphQL and OData reads, keyset cursor pages, dry run, playground | E03, E06, E09–E15 | OKR-2 |
| CAP-11 | Table writes: create, update, delete and upsert through GraphQL and OData | E03, E07, E09–E15 | — |
| CAP-12 | Agent access: MCP learn, validate, annotate, sample, execute and mutate tools, MCP keys, install page | E08 | OKR-3 |
| CAP-13 | Dialect packs: connect, analyze, read SQL and write SQL per dialect, latest version first, supported minimum per dialect | E09–E15 (E16 placeholder) | OKR-2 |

Epic map (PRD [Epic map](../prd-data-gateway/prd-data-gateway.md#epic-map)); build order and `after` live in [tickets/tickets.toml](tickets/tickets.toml).

| ID | Epic | Folder | Owns |
| --- | --- | --- | --- |
| E01 | Console shell and BFF (R1) | [epic-gw-r1-console-shell](tickets/epic-gw-r1-console-shell/epic-gw-r1-console-shell.md) | CAP-1 |
| E02 | System store (R2) | [epic-gw-r2-system-store](tickets/epic-gw-r2-system-store/epic-gw-r2-system-store.md) | CAP-2, CAP-3, CAP-4, CAP-5 (list kernel) |
| E03 | Core pipeline (Decisions P1, P6) | [epic-gw-core-pipeline](tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) | CAP-9; CAP-10 and CAP-11 contracts |
| E04 | Connections (R3) | [epic-gw-r3-connections](tickets/epic-gw-r3-connections/epic-gw-r3-connections.md) | CAP-6, CAP-3 (recovery), CAP-5 |
| E05 | Schema and monitoring (R4) | [epic-gw-r4-schema-and-monitoring](tickets/epic-gw-r4-schema-and-monitoring/epic-gw-r4-schema-and-monitoring.md) | CAP-7, CAP-8, CAP-6 (health monitor), CAP-5 |
| E06 | Query (R5) | [epic-gw-r5-query](tickets/epic-gw-r5-query/epic-gw-r5-query.md) | CAP-10 |
| E07 | Mutations (R6) | [epic-gw-r6-mutations](tickets/epic-gw-r6-mutations/epic-gw-r6-mutations.md) | CAP-11 |
| E08 | MCP and remaining (R7) | [epic-gw-r7-mcp-and-remaining](tickets/epic-gw-r7-mcp-and-remaining/epic-gw-r7-mcp-and-remaining.md) | CAP-12, CAP-2 (flagged providers), CAP-5 |
| E09 | Firebird dialect pack (reference) | [epic-gw-dialect-firebird](tickets/epic-gw-dialect-firebird/epic-gw-dialect-firebird.md) | CAP-13 (Firebird); CAP-7, CAP-10, CAP-11 dialect parts |
| E10 | SAP SQL Anywhere dialect pack | [epic-gw-dialect-sql-anywhere](tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md) | CAP-13 (SQL Anywhere) |
| E11 | PostgreSQL dialect pack | [epic-gw-dialect-postgresql](tickets/epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md) | CAP-13 (PostgreSQL) |
| E12 | MySQL dialect pack | [epic-gw-dialect-mysql](tickets/epic-gw-dialect-mysql/epic-gw-dialect-mysql.md) | CAP-13 (MySQL) |
| E13 | MariaDB dialect pack | [epic-gw-dialect-mariadb](tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md) | CAP-13 (MariaDB) |
| E14 | SQL Server 2012+ dialect pack | [epic-gw-dialect-sql-server](tickets/epic-gw-dialect-sql-server/epic-gw-dialect-sql-server.md) | CAP-13 (SQL Server 2012+) |
| E15 | SQL Server 2008 / 2008 R2 dialect pack | [epic-gw-dialect-sql-server-2008](tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md) | CAP-13 (SQL Server 2008) |
| E16 | Oracle dialect pack (placeholder) | [epic-gw-dialect-oracle](tickets/epic-gw-dialect-oracle/epic-gw-dialect-oracle.md) | Nothing until the user brings Oracle back (OQ-5) |

## Invariants

Taken verbatim from the PRD [Invariants](../prd-data-gateway/prd-data-gateway.md#invariants); every epic inherits them and binds the ones it enforces by id.

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-3 — One table, no raw SQL:** The gateway shall execute only SQL that the core pipeline compiles from a single-table request.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-8 — Insert write limit (Decision P5):** IF an insert carries more than 1,000 rows, THEN the gateway shall reject the insert with `write-limit-exceeded` before it generates any SQL.
- **INV-9 — Affected-row write limit (Decision P5):** IF an update, delete or upsert affects more than 1,000 rows, THEN the gateway shall roll back that write.
- **INV-10 — Bounded writes:** IF a GraphQL update or delete has an empty filter, THEN the gateway shall refuse the write with `unbounded-write`.
- **INV-11 — Read-only views:** IF a write targets a view or a table without a primary key, THEN the gateway shall refuse the write.
- **INV-12 — Generated identity keys (Decision P3):** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys (Decision P3):** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-14 — Refused key override:** IF the database refuses a supplied identity key, THEN the gateway shall answer `identity-override-denied` (403).
- **INV-15 — Dry run:** IF a request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without any call to the target database.
- **INV-16 — System-mode execution rule:** IF the system mode is `sandbox` and the connection environment is `production`, THEN the gateway shall refuse each MCP sample, execute and mutate tool call.
- **INV-17 — Advisory health:** The gateway shall not use connection health to allow or refuse an operation.
- **INV-18 — One operation per endpoint:** Each control-plane endpoint shall perform one operation without server-side chaining.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-21 — Background load bound:** The background jobs shall keep target load within the PRD defaults (health ≥ 5 min, drift ≥ 60 min, concurrency ≤ 16, timeout ≤ 30 s, backoff, per-connection disable).
- **INV-22 — Store outage:** IF the system store is unavailable, THEN the data plane shall serve from its in-process read-through cache.
- **INV-23 — One instance, one port:** The gateway shall run as one instance on one port behind `hexasync.bff`.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.
- **INV-25 — Legacy unchanged:** The data gateway work shall not change or reference the legacy service under `src/SimpleRDBMSRestfulAPI`.
- **INV-26 — Spec-first tests:** The default test command shall run without any database.
- **INV-27 — Real-database tests (Decision O2):** A real-database test shall run only on a DevOps-provided environment that the user designates.

The PRD keeps the full wording of each rule (for example the `write-limit-exceeded` code of INV-9, the uncached 503 of INV-22 and the cleanup duty of INV-27).

## Done when

- OKR-1 passes: the start test on an empty data dir and the console Playwright load pass (E01, E02).
- OKR-2 passes: the 1,003-row contract tests, the OData/GraphQL page equality and the golden seek SQL of every scheduled pack pass (E03, E06, E09–E15).
- OKR-3 passes: the server-side MCP tests refuse every production connection in sandbox mode (E08).
- Every scheduled epic E01–E15 meets its own `Done when`; E16 stays an unscheduled placeholder.
- The default test command runs without any database (INV-26), and no file under `src/SimpleRDBMSRestfulAPI` changes (INV-25).
- Every claim that still needs a real database is listed in the [Real-DB claims list](tickets/epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md); none blocks a story (INV-27).

## Boundaries

- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests and connections (a later plan).
- Non-goal: per-connection write caps and any write ceiling (deferred by Decision P5; PRD OQ-1).
- Non-goal: the SQL Safety analyzers and any SQL inspector hook (Decision P4); the SQL Safety epics stay outside this initiative.
- Non-goal: data sensitivity and masking (Decision P4); joins, aggregates and `$expand`.
- Non-goal: database environment setup (Decision O2); DevOps prepares each environment and the user hands it over.
- Touch point: `hexasync.bff` 1.10.44 — consumed for `/proxy/rdbms/**`; owner: E01.
- Touch point: beehexa.design packages — consumed for console components, tokens and rules; owner: E01 (shell), each UI epic for its pages.

## References

- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md, sections OKRs, Invariants, Capabilities Matrix, Epic map
- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md (old FR-nn / NFR-nn → new ids)
- architecture — simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md, sections Decisions log, Capability map, Delivery slices, Testing policy
- spec — simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
- board — [sprint-plan.md](sprint-plan.md)

## Notes

- Decision: 2026-12-14 (Decision Q1, user). The 16 gateway epics moved under this initiative with `git mv`; their folder names are unchanged. `tickets.toml` `[[epic]]` id n is PRD epic E0n, so `"4.1"` is E04 story 1. The SQL Safety epics, the PRD, the brief, the spine and the spec index stay where they were.
- Decision: 2026-12-14 (product owner, from the PRD Epic map). Cross-epic `after` names real prerequisites at entry level (`"<epic id>.<entry id>"`). Between dialect packs, the PRD Epic map's "Needs" (Decision O1 order) is pinned part to part: each pack's Connect, Analyze, Read SQL and Write SQL waits on the previous pack's same part. MariaDB → MySQL and SQL Server 2008 → SQL Server 2012+ are also code reuse.
- Decision: 2026-12-14 (Decision P6, user). The core pipeline epic is sliced contracts-first; this is not a slicing defect.
- Decision: 2026-12-14 (Decision N3, user). R1–R7 are UI-first vertical slices. R1 story 1, the R3 stories and the R4 stories that were split by layer were re-sliced into user-visible journeys; the ids were kept.
- Decision: 2026-12-14 (user). UX basis for every UI-bearing epic (E01, E02, E04–E08): the console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states as written in [08 BFF and client](../arch-data-gateway/detail-design/08-bff-and-client.md). No `DESIGN.md` or `EXPERIENCE.md` is planned and no new UX work is started.
- Decision: 2026-12-14 (Decision O1, PRD OQ-5). E16 Oracle is a placeholder: its entries carry an `unknown` so the board never offers them until the user brings Oracle back.
- Decision: 2026-12-14 (Decisions O2 and N5). The Real-DB claims spike (E08 entry 6) is `hitl` and carries an `unknown`: it runs only when the user provides a DevOps environment and designates the claims to verify.
- Open question: OQ-2 first-release cut, OQ-3 least-sure epic, OQ-4 other Linux engines and OQ-7 OKR counter-checks stay open in the PRD (owner: user).
