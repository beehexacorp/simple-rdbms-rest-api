---
type: initiative
title: "Integration developers get safe single-table access to customer databases through one gateway"
okrs: ["OKR-1", "OKR-2"]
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

# Integration developers get safe single-table access to customer databases through one gateway

## Description

The new .NET 10 service `beehexa.rdbms.gateway` and its Vue console behind `hexasync.bff` give integration developers and integration apps single-table, parameterized access to customer databases through GraphQL and OData, with no raw SQL. Release 1 designs the core pipeline and its dialect pack contract first, then ships PostgreSQL (the reference dialect) and Firebird in nine UI-visible epics, U1–U9, taken from the [PRD Epic map](../prd-data-gateway/prd-data-gateway.md#epic-map) and the spine [Delivery slices](../arch-data-gateway/arch-data-gateway.md#delivery-slices) (Decision Z4). Every story ends with something a person can see, click and test in the console. MCP agent access and the further dialect packs are on the [Product Roadmap](../../docs/ProductRoadmap.md#data-gateway); their tickets live in the [roadmap container](../initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md). The board and the sprint order are in [sprint-plan.md](sprint-plan.md).

## Outcome

Integration developers read and write PostgreSQL and Firebird databases through one gateway, with no raw SQL, from the first run, graded by two pass/fail key results.

## OKRs

Each key result is pass/fail and is verified by tests (user decision 2026-12-14, PRD [OKRs](../prd-data-gateway/prd-data-gateway.md#okrs)); the Passable, Good and Excellent bands are not used. The MCP key result moved to the product roadmap with MCP (Decision Z5).

| ID | Measure | Baseline | Pass condition | How Measured | Owning Children |
| --- | --- | --- | --- | --- | --- |
| OKR-1 | Zero-config start | No gateway exists | The first run with no environment variables creates the SQLite store, runs the migrations and serves the console | Start test on an empty data dir: health shows `provider=sqlite, source=default`, every migration is applied, and a Playwright test loads the console through the BFF; at U2 acceptance and every release build | E01 (17.1), E02 (18.1) |
| OKR-2 | Paging with no duplicate or skipped rows | The legacy API has no cursor paging | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once | Contract tests: 1,003 rows with duplicate sort keys return each id once; OData `@odata.nextLink` pages equal GraphQL pages; golden seek SQL for PostgreSQL and Firebird with mocked drivers; same-rows checks on real databases go to the Real-DB claims list | E02 (18.4), E05 (21.4, 21.7), E06 (22.4, 22.5), E09 (25.3) |

## Capabilities

Taken from the PRD [Capabilities Matrix](../prd-data-gateway/prd-data-gateway.md#capabilities-matrix) (r15).

| ID | Capability / Workstream | Owning Children | OKRs Moved |
| --- | --- | --- | --- |
| CAP-1 | Console shell and health: gateway skeleton, health API, BFF proxy, console shell with navigation | E01 | OKR-1 |
| CAP-2 | System store: zero-config SQLite start, restart-only store switch, flagged Firebird store provider | E02, E09 | OKR-1 |
| CAP-3 | Machine-bound secrets: key ring, canary, key-mismatch flag and credential recovery | E02, E03 | OKR-1 |
| CAP-4 | Settings: runtime settings from the settings key catalog (the system mode is roadmap) | E02 | — |
| CAP-5 | System-entity lists: full-text search, advanced filter, order and cursor pages | E02, E03, E04, E08 | OKR-2 |
| CAP-6 | Connection management: test, save, manage, policy, health conditions, console Connect stepper (the environment is roadmap) | E03, E04, E08 | — |
| CAP-7 | Schema learning: analyze runs, versioned snapshots, annotations, GraphQL SDL and OData CSDL | E04, E05, E09 | — |
| CAP-8 | Background monitoring: job engine and management, health check, drift check, stall reaper | E08 | — |
| CAP-9 | Core pipeline: GraphQL/OData → QueryIR → validator → base SQL generator → executor, dialect-pack registry; designed first, built inside the visible epics | E03, E05, E06, E07 | OKR-2 |
| CAP-10 | Table reads: GraphQL and OData reads, keyset cursor pages, dry run, playground | E05, E06, E09 | OKR-2 |
| CAP-11 | Table writes: create, update, delete and upsert through GraphQL and OData | E07, E09 | — |
| CAP-12 | Agent access (MCP) | None in release 1: [roadmap container](../initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md) (Decision Z2) | OKR-3 (roadmap) |
| CAP-13 | Dialect packs: release 1 = PostgreSQL (reference) and Firebird | E03, E04, E05, E06, E07 (PostgreSQL parts), E09 (Firebird) | OKR-2 |

Epic map (PRD [Epic map](../prd-data-gateway/prd-data-gateway.md#epic-map)): PRD epic E0n is slice Un and initiative epic id 16+n; build order and `after` live in [tickets/tickets.toml](tickets/tickets.toml).

| PRD id | Slice | Epic id | Epic | Folder | Owns |
| --- | --- | --- | --- | --- | --- |
| E01 | U1 | 17 | Console shell and gateway health | [epic-gw-u1-console-shell-and-health](tickets/epic-gw-u1-console-shell-and-health/epic-gw-u1-console-shell-and-health.md) | CAP-1 |
| E02 | U2 | 18 | System store, key ring and settings | [epic-gw-u2-system-store-and-settings](tickets/epic-gw-u2-system-store-and-settings/epic-gw-u2-system-store-and-settings.md) | CAP-2, CAP-3, CAP-4, CAP-5 (list kernel) |
| E03 | U3 | 19 | Connect to PostgreSQL | [epic-gw-u3-connect-to-postgresql](tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md) | CAP-6, CAP-3 (recovery), CAP-5, CAP-9 (contracts, registry, open), CAP-13 (PostgreSQL Connect) |
| E04 | U4 | 20 | Analyze and annotate a PostgreSQL schema | [epic-gw-u4-analyze-and-annotate-postgresql](tickets/epic-gw-u4-analyze-and-annotate-postgresql/epic-gw-u4-analyze-and-annotate-postgresql.md) | CAP-7, CAP-6 (analyze step), CAP-5, CAP-13 (PostgreSQL Analyze) |
| E05 | U5 | 21 | Preview PostgreSQL SQL in the playground | [epic-gw-u5-preview-postgresql-sql](tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md) | CAP-7 (SDL, CSDL), CAP-9, CAP-10 (dry run), CAP-13 (PostgreSQL Read SQL) |
| E06 | U6 | 22 | Read and page PostgreSQL rows | [epic-gw-u6-read-and-page-postgresql-rows](tickets/epic-gw-u6-read-and-page-postgresql-rows/epic-gw-u6-read-and-page-postgresql-rows.md) | CAP-10, CAP-9 (read execution), CAP-13 |
| E07 | U7 | 23 | Write PostgreSQL rows from the playground | [epic-gw-u7-write-postgresql-rows](tickets/epic-gw-u7-write-postgresql-rows/epic-gw-u7-write-postgresql-rows.md) | CAP-11, CAP-9 (write generator and execution), CAP-13 |
| E08 | U8 | 24 | Monitor connections and background jobs | [epic-gw-u8-monitor-connections-and-jobs](tickets/epic-gw-u8-monitor-connections-and-jobs/epic-gw-u8-monitor-connections-and-jobs.md) | CAP-8, CAP-6 (health monitor), CAP-5 |
| E09 | U9 | 25 | Firebird end to end | [epic-gw-u9-firebird-end-to-end](tickets/epic-gw-u9-firebird-end-to-end/epic-gw-u9-firebird-end-to-end.md) | CAP-13 (Firebird), CAP-7, CAP-10, CAP-11, CAP-2 (Firebird store provider) |

Epics 1–7, 9 and 11 are the pre-Z4 epics (R1–R6, core pipeline, Firebird and PostgreSQL packs), kept in `tickets/` with status `dropped` as history; every story moved into U1–U9. Epics 8 (MCP), 10 and 12–16 (further dialect packs) moved to the [roadmap container](../initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md).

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
- OKR-2 passes: the 1,003-row contract tests, the OData/GraphQL page equality and the golden seek SQL of PostgreSQL and Firebird pass (E02, E05, E06, E09).
- Every epic U1–U9 meets its own `Done when`, each ending in a console check a person can run.
- The default test command runs without any database (INV-26), and no file under `src/SimpleRDBMSRestfulAPI` changes (INV-25).
- Every claim that still needs a real database is listed in the [Real-DB claims list](tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md); none blocks a story (INV-27).

## Boundaries

- Non-goal: MCP agent access (MCP tools, MCP API keys, the install page, the system mode, the connection environment, OKR-3, INV-16) — product roadmap, Decision Z2.
- Non-goal: dialect packs other than PostgreSQL and Firebird (SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+, SQL Server 2008 / 2008 R2; Oracle set aside) and the `mysql` / `mariadb` store providers — product roadmap, Decision Z3.
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests and connections (a later plan).
- Non-goal: per-connection write caps and any write ceiling (deferred by Decision P5; PRD OQ-1).
- Non-goal: the SQL Safety analyzers and any SQL inspector hook (Decisions P4 and Z1); SQL Analysis is a separate plan for the legacy SQL endpoints.
- Non-goal: data sensitivity and masking (Decision P4); joins, aggregates and `$expand`.
- Non-goal: database environment setup (Decision O2); DevOps prepares each environment and the user hands it over.
- Touch point: `hexasync.bff` 1.10.44 — consumed for `/proxy/rdbms/**`; owner: E01 (17.1).
- Touch point: beehexa.design packages — consumed for console components, tokens and rules; owner: E01 (shell), each UI epic for its pages.

## References

- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md, sections OKRs, Invariants, Capabilities Matrix, Epic map
- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md (old epic ids and old FR-nn / NFR-nn → new ids)
- architecture — simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md, sections Decisions log (Z1–Z5), Capability map, Delivery slices, Testing policy
- spec — simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
- roadmap — [initiative-data-gateway-roadmap](../initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md); [docs/ProductRoadmap.md](../../docs/ProductRoadmap.md#data-gateway)
- board — [sprint-plan.md](sprint-plan.md)

## Notes

- Decision: 2026-12-14 (Decision Q1, user). The 16 gateway epics moved under this initiative with `git mv`; their folder names are unchanged. `tickets.toml` `[[epic]]` id n is PRD epic E0n, so `"4.1"` is E04 story 1. The SQL Safety epics, the PRD, the brief, the spine and the spec index stay where they were.
- Decision: 2026-12-14 (product owner, from the PRD Epic map). Cross-epic `after` names real prerequisites at entry level (`"<epic id>.<entry id>"`). Between dialect packs, the PRD Epic map's "Needs" (Decision O1 order) is pinned part to part: each pack's Connect, Analyze, Read SQL and Write SQL waits on the previous pack's same part. MariaDB → MySQL and SQL Server 2008 → SQL Server 2012+ are also code reuse.
- Decision: 2026-12-14 (Decision P6, user). The core pipeline epic is sliced contracts-first; this is not a slicing defect.
- Decision: 2026-12-14 (Decision N3, user). R1–R7 are UI-first vertical slices. R1 story 1, the R3 stories and the R4 stories that were split by layer were re-sliced into user-visible journeys; the ids were kept.
- Decision: 2026-12-14 (user). UX basis for every UI-bearing epic (E01, E02, E04–E08): the console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states as written in [08 BFF and client](../arch-data-gateway/detail-design/08-bff-and-client.md). No `DESIGN.md` or `EXPERIENCE.md` is planned and no new UX work is started.
- Decision: 2026-12-14 (Decision O1, PRD OQ-5; Decision Z3). Old initiative epic 16 (Oracle) is a placeholder set aside; it now lives in the [roadmap container](../initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md) with an `unknown` on every entry.
- Decision: 2026-12-14 (Decisions O2 and N5). The Real-DB claims spike (now 25.6) is `hitl` and carries an `unknown`: it runs only when the user provides a DevOps environment and designates the claims to verify.
- Decision: 2026-12-14 (Decisions Z2–Z5; PRD r15 alignment). The PRD closed OQ-2 (first-release cut: U1–U9, PostgreSQL then Firebird), OQ-3 (least-sure epic: every epic is visible), OQ-4 (other Linux engines: roadmap) and accepted OQ-7 (the OKR-1 and OKR-2 counter-checks stand).

- Decision: 2026-12-14 (Decisions Z2–Z5, user; product owner replan). Release 1 is re-cut into nine UI-visible epics U1–U9 (initiative epic ids 17–25 = PRD E01–E09), replacing R1–R7, the backend-only core pipeline epic and the per-dialect pack epics. Stories moved with `tickets.py move` (it rewrote every `after`); old → new refs are listed in each dropped epic's Notes and in [sprint-plan.md](sprint-plan.md). Ids 1–16 are never reused, so the new epics take 17–25 (the PRD now numbers its epics E01–E09, so the former "id n = PRD E0n" rule of Decision Q1 no longer holds).
- Decision: 2026-12-14 (Decision Z4, product owner). Splits: old core story 7 (executor) → 19.2 open and classification, 22.1 read execution, 23.2 write execution; old core story 8 → 21.5 golden harness and dry-run pipeline, with its end-to-end read merged into 22.3 and end-to-end write into 23.4 (both on the PostgreSQL pack); old R4 story 2 → 21.6, with the mutation dry run merged into 23.6; old R5 stories 4 and 6 → 21.8 and 21.9 (dry run) and 22.6 (real runs and Next page); old PostgreSQL story 1 → 20.2, with its SDL and CSDL fragment goldens merged into 21.6; old PostgreSQL story 7 → 21.7 golden SQL and 22.2 mocked-driver execution. Old R3 story 3 keeps only the policy (19.7).
- Decision: 2026-12-14 (Decision Z4, product owner). A story whose own checks are unit or golden tests (core pipeline parts, PostgreSQL pack parts) is built inside the slice that first shows it and is accepted in the console through the slice's visible story: 19.1–19.3 through 19.4; 20.1 through 20.2 and 20.2 through 20.3 (Schema explorer); 21.1, 21.2, 21.4, 21.5, 21.7 through 21.8 and 21.3 through 21.9; 22.1–22.5 through 22.6; 23.1–23.5 through 23.6. It reaches `review` on its unit tests (which unblocks the visible story) and `done` when the console check passes. The fake dialect pack stays a unit-test seam, never an acceptance surface. Spike 25.6 produces a list, not a feature, and has no console check.
- Decision: 2026-12-14 (Decision Z3, product owner). Each Firebird part in U9 waits on the PostgreSQL part of the same kind (25.1 → 19.4, 25.2 → 20.2, 25.3 → 21.7 and 22.2, 25.4 → 23.3). The `after` edges on the SAP SQL Anywhere pack and the epic-level need on it were removed. The Real-DB claims spike (25.6) stays in release 1 as the non-blocking cross-slice task, placed in the last slice and trimmed to PostgreSQL, Firebird and the store providers SQLite, PostgreSQL, SQL Server and Firebird; old story 8.5 keeps only its Firebird part (25.5).
- Decision: 2026-12-14 (Decision Z2, product owner). System-mode and connection-environment requirements were removed from old stories 1.2 (mode bar placeholder), 2.4 (mode API, bar, cache entry), 4.3 (environment, MCP badge, OKR-3 cache invalidation), 4.4 (environment filter) and from the playground badges of old 6.4, 6.6 and 7.4; old stories 8.1–8.4, the old dialect pack epics 10 and 12–16 and old epic 8 (MCP) moved to the [roadmap container](../initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md), not deleted.
- Decision: 2026-12-14 (product owner). `okrs` and `covers` follow the PRD r15 Epic map and Capabilities Matrix as the PM wrote them in the PRD; the PM's mapping note `/tmp/plan-tools/reports/z2-z5-prd-mapping.md` did not exist during this replan, so the mapping was taken from the PRD itself, the spine capability map and the architect's hand-off.
- Decision: 2026-12-14 (product owner). Requirement ids are per epic, `E0n-REQ-mm` (the PRD epic id), renumbered from the old epic-local `REQ-nn`; the old-to-new table is in each new epic's Notes.
- Parked: CAP-12 — agent access (MCP) is on the product roadmap with OKR-3 and INV-16 (Decisions Z2 and Z5); its tickets are in the [roadmap container](../initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md). INV-16 is left out of the Invariants list above and its id stays reserved.
