---
type: epic
title: "Developers see the analyzed schema, its GraphQL and OData contracts and live connection health"
parent: initiative-data-gateway
covers: ["E05", "CAP-7", "CAP-8", "CAP-6", "CAP-5"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-4", "INV-7", "INV-15", "INV-17", "INV-18", "INV-19", "INV-21", "INV-24"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
after: []
status: dropped
refined: true
risk: high
---

# Developers see the analyzed schema, its GraphQL and OData contracts and live connection health

> **Dropped 2026-12-14 (Decision Z4).** Superseded by the release-1 slices U1–U9; see the [initiative](../../initiative-data-gateway.md) and the Notes below. Kept as history.

## Description

Developers analyze a saved connection from the Connect stepper, browse and annotate its schema, and read the GraphQL SDL and OData `$metadata` the gateway generates from it. Operators watch background jobs keep connection health, schema drift and stalled runs current on the Connections monitor and the Background jobs page. Slice R4 (E05) of the [initiative](../../initiative-data-gateway.md); all of it is dialect-neutral (Decision O3).

## Outcome

A developer analyzes, browses and annotates a connection's schema and reads its generated SDL and `$metadata` in the console, while operators see health, drift and job runs stay current without polling.

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-15 — Dry run:** IF a request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without any call to the target database.
- **INV-17 — Advisory health:** The gateway shall not use connection health to allow or refuse an operation.
- **INV-18 — One operation per endpoint:** Each control-plane endpoint shall perform one operation without server-side chaining.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-21 — Background load bound:** The background jobs shall keep target load within the PRD defaults (health ≥ 5 min, drift ≥ 60 min, concurrency ≤ 16, timeout ≤ 30 s, backoff, per-connection disable).
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.

## Requirements

PRD trace: CAP-5, CAP-6 (health monitor, Connect stepper analyze step), CAP-7, CAP-8, CAP-1 (console pages), CAP-10 (dry run); INV-1, INV-2, INV-4, INV-7, INV-15, INV-17, INV-18, INV-19, INV-21, INV-24; testing policy INV-26, INV-27 (former FR-08 monitor part, FR-11, FR-12, FR-13, FR-14, FR-24, FR-25 dry run part, FR-27 analyze step, FR-28–FR-31, NFR-01, NFR-02, NFR-04, NFR-12, NFR-14; [PRD](../../../prd-data-gateway/prd-data-gateway.md#epic-map), [id map](../../../prd-data-gateway/requirement-id-map.md)). Each line is detailed in its story.

- **REQ-02 — SDL and CSDL:** WHEN a connection has a current snapshot, the gateway shall serve its GraphQL SDL and OData CSDL generated from the snapshot and annotations.
- **REQ-02 — Endpoint wiring:** The gateway shall route `/graphql` and `/odata` requests through the core translators, validator and SQL generators.
- **REQ-02 — Dry run:** IF a `/graphql` or `/odata` request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without calling the target database.
- **REQ-03 — Analyze run:** WHEN `POST /api/v1/analyze` is called, the gateway shall start an analyze run with its own id and status.
- **REQ-03 — One active run:** IF a connection already has an active run, THEN the gateway shall answer 409 `analyze-already-running` with that run's id.
- **REQ-03 — Snapshot:** WHEN an analyze run reads a changed catalog, the gateway shall store a new versioned, hashed snapshot through the connection's dialect pack.
- **REQ-04 — Annotate:** WHEN a developer or agent changes a table or column annotation with a current `If-Match`, the gateway shall store it with author and history.
- **REQ-04 — Revert:** WHEN a revert names an existing annotation version, the gateway shall store that version as a new version.
- **REQ-05 — Find schema entities:** The gateway shall list annotations, annotation history, snapshots and analyze runs through the system-entity list contract.
- **REQ-06 — Analyze step:** WHEN the Connect stepper's save step succeeds, the console shall run the analyze step and offer **Retry analyze** on failure.
- **REQ-06 — Browse:** WHEN a developer opens the Schema explorer, the console shall show the table tree, the columns and the analyze diff summary.
- **REQ-06 — Not analyzed:** IF the connection has no snapshot, THEN the console shall show the `not-analyzed` state with a Run analyze action.
- **REQ-06 — Inline annotate:** WHEN a developer edits an annotation in the Schema explorer, the console shall save it and show its history with revert.
- **REQ-06 — API schema tabs:** WHEN a developer opens the GraphQL SDL or OData `$metadata` tab, the console shall show the generated document.
- **REQ-07 — Job engine:** WHEN the store-ready event fires, the gateway shall start the Quartz.NET 4.10.0 `RAMJobStore` scheduler for the job definitions stored in its own tables.
- **REQ-07 — Reconcile:** WHEN a stored job definition changes, the gateway shall apply the new schedule without a restart.
- **REQ-07 — Read-only jobs page:** WHEN an operator opens the Background jobs page, the console shall list the seeded jobs with their run history.
- **REQ-08 — Manage jobs:** WHEN an operator edits, enables, disables or runs a job now with a valid request, the gateway shall apply the change.
- **REQ-08 — Manage jobs in the console:** The Background jobs page shall offer search, filter, the edit drawer, the enabled switch and Run now.
- **REQ-09 — Health monitor:** WHEN an operator opens the Connections list, the console shall show each connection's derived health, problem and recommended action.
- **REQ-09 — Reachability check:** WHILE a connection's `connection-health-check` is enabled, the gateway shall keep its `Reachable` condition current with the pack's health-check query.
- **REQ-10 — Drift check:** IF the pack's live catalog fingerprint differs from the current snapshot's, THEN the gateway shall set `SchemaCurrent=false` without starting an analyze.
- **REQ-10 — Stall reaper:** IF an analyze run stays `running` or `pending` past its limit, THEN the gateway shall fail it with `analyze-run-stalled`.
- **REQ-10 — Retention:** WHEN `retention-cleanup` runs, the gateway shall apply the analyze-run and snapshot retention rules.

## Story Coverage Matrix

Build order 3, 5, 4, 2, 6, 7, 8, 9 ([tickets.toml](tickets/tickets.toml)).

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **3** [Developers analyze a connection from the Connect stepper](../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md) | Analyze runs and snapshots + stepper step 3, Retry analyze, Analyze runs tab | REQ-03, REQ-05, REQ-06 | INV-7, INV-17, INV-18, INV-19, INV-24 | none |
| **5** [Developers browse the analyzed schema in the Schema explorer](../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-browse-the-analyzed-schema-in-the-schema-explorer.md) | Schema read, snapshot list + tree, columns, diff summary, `not-analyzed` state | REQ-05, REQ-06 | INV-24 | none |
| **4** [Developers annotate tables and columns in the Schema explorer](../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-annotate-tables-and-columns-in-the-schema-explorer.md) | Annotation API, history, revert + inline edit, history popover, orphan marker | REQ-04, REQ-05, REQ-06 | INV-2, INV-24 | none |
| **2** [Developers read the generated GraphQL SDL and OData $metadata](../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) | Projection, SDL, CSDL, `/graphql` and `/odata` wiring, dry run + SDL and `$metadata` tabs | REQ-02, REQ-06 | INV-1, INV-2, INV-4, INV-15, INV-19, INV-24 | none |
| **6** [Operators see the background jobs run on schedule](../epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-see-the-background-jobs-run-on-schedule.md) | Quartz engine, reconciler, caps, retention + read-only Background jobs page | REQ-07 | INV-21, INV-24 | none |
| **7** [Operators edit, enable, disable and run background jobs now](../epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-edit-enable-disable-and-run-background-jobs-now.md) | Jobs management API + edit drawer, switch, Run now | REQ-08 | INV-19, INV-24 | none |
| **8** [Operators watch connection health on the Connections monitor](../epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-watch-connection-health-on-the-connections-monitor.md) | Health-check job, overrides + monitor columns, Checks tab | REQ-09 | INV-17, INV-19, INV-21, INV-24 | none |
| **9** [Operators see schema drift and stalled analyze runs](../epic-gw-u8-monitor-connections-and-jobs/tickets/story-operators-see-schema-drift-and-stalled-analyze-runs.md) | Drift job, stall reaper, retention rules + monitor badges | REQ-10 | INV-24 | none |

## Done when

- Every story's Verify line passes in CI on the fake schema reader and the fake dialect pack; analyze, annotate and the Background jobs page work without any database (PRD E05, INV-26).
- The Schema explorer, the SDL and `$metadata` tabs, the Connections monitor and the Background jobs page are clickable end to end on Firebird once the Firebird pack's Connect and Analyze stories ship (mocked driver in CI); this check never blocks an R4 story.
- The background load bound holds on a fake clock and a mocked driver over 100 connections (INV-21, story 8).
- Every claim that still needs a real database is listed in the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: the core contracts, translators, validator, SQL generators and executor ([core pipeline](../epic-gw-core-pipeline/epic-gw-core-pipeline.md)); executing reads (E06) and writes (E07).
- Non-goal: any dialect's catalog SQL, native type names, health-check query or fingerprint query (each dialect pack's Analyze story, Decision O3).
- Non-goal: data sensitivity and masking (Decision P4); multi-instance scheduling (store lease); audit, telemetry, rate limit, blacklist and IAM (later plan).
- Touch point: system store, store-ready event and list contract kernel — consumed; owner: [epic-gw-r2-system-store](../epic-gw-r2-system-store/epic-gw-r2-system-store.md).
- Touch point: saved connections, the Connect stepper, the Connections list and the connection detail — extended; owner: [epic-gw-r3-connections](../epic-gw-r3-connections/epic-gw-r3-connections.md).
- Touch point: `ISchemaReader`, `ITypeMapper`, the translators, generators and the fake dialect pack — consumed; owner: [epic-gw-core-pipeline](../epic-gw-core-pipeline/epic-gw-core-pipeline.md).

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md, sections Capabilities, Invariants
- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md, section E05: Schema and monitoring (R4)
- design — [06-analyze-and-annotations.md](../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md)
- design — [12-background-jobs.md](../../../arch-data-gateway/detail-design/12-background-jobs.md)
- design — [03-graphql.md](../../../arch-data-gateway/detail-design/03-graphql.md#sdl-generation-from-snapshot), section SDL generation from snapshot
- design — [04-odata.md](../../../arch-data-gateway/detail-design/04-odata.md#metadata-and-dry-run-routes-r4), section Metadata and dry-run routes (R4)
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md), sections Schema explorer, Connect flow, Connection monitor (health), Background jobs
- design — [13-core-pipeline-and-dialect-packs.md](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md), sections Decisions log, Delivery slices, Testing policy

## Notes

- Decision: 2026-12-12 Decisions F (analyze only analyzes), E (revert, `If-Match`, one author enum), I (conditions), J/K/L (background jobs on Quartz `RAMJobStore`, reconciler, retention) and M (per-provider one-active-run index) apply unchanged. The stale migration lock of Decision M belongs to E02 story 1.
- Decision: 2026-12-14 (Decision N3). Replaces former epic S2 (`epic-gw-s2-schema-catalog`, stories 1–4 → stories 3, 4, 5, 9), takes former S0 stories 7–8 (jobs → stories 6, 7), former S1 story 6 plus the monitor part of S1 story 2 (→ story 8) and former S3 story 2 merged with S4 story 1 (→ story 2). Job tables are in migration `R4_BackgroundJobs`, which seeds all four jobs. Superseded 2026-12-14: the remark "stories 1 and 2 are planned (`refined: false`)" (story 1 moved to the core by P1; every story is refined).
- Decision: 2026-12-14 (Decision N3 re-slice, lead entry map). The stories are UI-first vertical journeys instead of the former layered split (API stories 3 and 4 before UI story 5; engine 6 before page 7). Build order is 3, 5, 4, 2, 6, 7, 8, 9; ids are kept. The former Schema explorer page content (story 5) is spread over stories 3 (stepper step 3, Retry analyze), 5 (tree, columns, diff, `not-analyzed`), 4 (inline edit, history, revert) and 2 (SDL and `$metadata` tabs); REQ-06 is split into one line per journey. Story 6 ships the read-only Background jobs page, so it has a user-visible outcome.
- Decision: 2026-12-14 (user, UX basis). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md). No `DESIGN.md` or `EXPERIENCE.md` is planned for R4.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Stories are accepted on unit, golden and API tests with fake readers, mocked drivers and a SQLite store; a real-database test is opt-in (`[Trait("Category","RealDb")]`), runs only on a DevOps environment the user designates, and removes everything it created. Open claims go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never block a story ([spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).
- Decision: 2026-12-14 (Decisions O1 and O3). R4 keeps only dialect-neutral work: analyze orchestration, snapshot storage and diff, annotations, SDL and CSDL from the normalized snapshot, the explorer, jobs, health and drift orchestration. Catalog SQL, type maps, SDL/CSDL fragment goldens, health-check and fingerprint queries are in each dialect pack's Analyze story. Superseded 2026-12-14: "R4 keeps QueryIR, the validator and the `IDialect` contract" (moved to the core by Decision P1).
- Decision: 2026-12-14 (Decision P1). Former story 1 moved to the [core pipeline epic](../epic-gw-core-pipeline/epic-gw-core-pipeline.md) with REQ-01; id 1 is not reused (`next_id = 10`). Story 3 uses the pack's `ISchemaReader` and `ITypeMapper`.
- Decision: 2026-12-14 (P1 consolidation). Story 3 stores the detected server version and capabilities and the pack's `live_fingerprint`; story 9 compares the value of `ISchemaReader.FingerprintAsync` with it (the pack folds, R4 never folds); story 8 runs `ISchemaReader.HealthCheckSql`; story 2 registers `ProjectionEdmModelProvider` ([04](../../../arch-data-gateway/detail-design/04-odata.md#edmmodel-from-snapshot)).
- Decision: 2026-12-14 (Decision P5). R4 executes no write; the fixed 1,000-row write limit (INV-8, INV-9) is enforced by the core and E07.
- Decision: 2026-12-14 (sequencing, product owner). Cross-epic prerequisites are pinned on the entries: story 3 on E04 story 2 (`"4.2"`), E02 story 4 (`"2.4"`, list kernel) and core story 1 (`"3.1"`); story 2 on core stories 2–6 and 8; story 6 on E02 story 1 (`"2.1"`, store-ready) and E02 story 4; story 8 on core story 1 and E04 stories 4, 5 and 6. A pack's acceptance on Firebird is a `Done when` check, never an `after`.
- Decision: 2026-12-14 (handoff with E02 story 4). This epic registers the Current snapshot read-through cache entry in the E02 story 4 kernel (story 3); story 3 invalidates it when a run marks a new current snapshot and story 4 on every annotation write ([00 Data-plane read cache](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)).
- Applied 2026-12-14: the shared changes story 2 once requested (core story 4 EDM cache key, story 3 stores capabilities, [00](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l) read-cache invalidation on annotation writes, the 03/07 dry-run parameter shape) are in core story 4, story 3, 00 and 03.
- Waits on E04 story 2 (pinned `"4.2"` on story 3) because: analyze needs a saved connection and the Connect stepper's save step.
- Waits on E02 story 1 (pinned `"2.1"` on story 6) because: the scheduler starts only on the store-ready event.
- Dropped: 2026-12-14 (Decision Z4, user; Decisions Z2 and Z3). This epic is superseded by the UI-visible slices U1–U9 (initiative epics 17–25). Its stories moved with `tickets.py move` (old story → new ref): 3 → 20.1, 5 → 20.3, 4 → 20.4, 2 → 21.6, 6 → 24.1, 7 → 24.2, 8 → 24.3, 9 → 24.4; story 2 split into 21.6 (SDL, CSDL, endpoints and read dry run) and 23.6 (mutation dry run). The epic file is kept unchanged below as history; the requirements now live in the U-slice epics.
