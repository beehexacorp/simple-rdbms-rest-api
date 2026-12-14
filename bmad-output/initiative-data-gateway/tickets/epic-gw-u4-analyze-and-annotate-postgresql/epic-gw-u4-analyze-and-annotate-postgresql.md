---
type: epic
title: "Developers analyze a PostgreSQL schema, browse it and annotate it in the console"
parent: initiative-data-gateway
covers: ["E04", "CAP-7", "CAP-6", "CAP-5", "CAP-13"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-7", "INV-17", "INV-18", "INV-19", "INV-24"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
after: []
refined: true
risk: high
---

# Developers analyze a PostgreSQL schema, browse it and annotate it in the console

## Description

Developers analyze a saved PostgreSQL connection from the Connect stepper into a versioned schema snapshot, browse its tables and columns in the Schema explorer, refresh it with a diff summary, and annotate tables and columns with notes, enum values and hidden flags that keep their author and history. Slice U4 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) (Decision Z4); it owns the analyze, snapshot and annotation parts of CAP-7, the stepper analyze step of CAP-6, the analyze-run and annotation lists of CAP-5 and PostgreSQL Analyze of CAP-13 in the [PRD](../../../prd-data-gateway/prd-data-gateway.md#e04-analyze-and-annotate-a-postgresql-schema-u4). The analyze orchestration is dialect-neutral; catalog SQL and native type names stay in the PostgreSQL pack (Decision O3).

## Outcome

A developer analyzes a PostgreSQL database from the Connect stepper, browses its tables and columns in the Schema explorer, edits a note, an enum and a hidden flag, reverts one, and refreshes with a diff summary, all in the console.

## OKRs

No release-1 OKR moves in this epic (PRD Epic map, E04: "Moves no OKR directly"). The analyze-run and annotation lists reuse the list kernel of story 18.4, which carries the list paging measurement.

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-17 — Advisory health:** The gateway shall not use connection health to allow or refuse an operation.
- **INV-18 — One operation per endpoint:** Each control-plane endpoint shall perform one operation without server-side chaining.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.

## Requirements

PRD trace: CAP-5 (analyze-run and annotation lists), CAP-6 (Connect stepper analyze step), CAP-7 (analyze runs, snapshots, annotations), CAP-13 (PostgreSQL Analyze); INV-1, INV-2, INV-7, INV-17, INV-18, INV-19, INV-24; testing policy ([PRD](../../../prd-data-gateway/prd-data-gateway.md#e04-analyze-and-annotate-a-postgresql-schema-u4), [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **E04-REQ-01 — Analyze run:** WHEN `POST /api/v1/analyze` is called, the gateway shall start an analyze run with its own id and status.
- **E04-REQ-01 — One active run:** IF a connection already has an active run, THEN the gateway shall answer 409 `analyze-already-running` with that run's id.
- **E04-REQ-01 — Snapshot:** WHEN an analyze run reads a changed catalog, the gateway shall store a new versioned, hashed snapshot through the connection's dialect pack.
- **E04-REQ-02 — Find schema entities:** The gateway shall list annotations, annotation history, snapshots and analyze runs through the system-entity list contract.
- **E04-REQ-03 — Analyze step:** WHEN the Connect stepper's save step succeeds, the console shall run the analyze step and offer **Retry analyze** on failure.
- **E04-REQ-03 — Browse:** WHEN a developer opens the Schema explorer, the console shall show the table tree, the columns and the analyze diff summary.
- **E04-REQ-03 — Not analyzed:** IF the connection has no snapshot, THEN the console shall show the `not-analyzed` state with a Run analyze action.
- **E04-REQ-03 — Inline annotate:** WHEN a developer edits an annotation in the Schema explorer, the console shall save it and show its history with revert.
- **E04-REQ-04 — Analyze PostgreSQL:** WHEN an analyze run reads a PostgreSQL database, the PostgreSQL pack shall map its catalog and native types into the normalized snapshot.
- **E04-REQ-04 — Console schema:** WHEN a PostgreSQL analyze run succeeds, the Schema explorer shall show the snapshot's tables, columns and normalized types.
- **E04-REQ-05 — Annotate:** WHEN a developer changes a table or column annotation with a current `If-Match`, the gateway shall store it with author and history.
- **E04-REQ-05 — Revert:** WHEN a revert names an existing annotation version, the gateway shall store that version as a new version.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **20.1** [Developers analyze a connection from the Connect stepper](tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md) | U4 — analyze runs and snapshots, health conditions, current-snapshot cache entry + stepper step 3, **Retry analyze**, Analyze runs tab; accepted in the console through story 20.2 | E04-REQ-01, E04-REQ-02, E04-REQ-03 | INV-7, INV-17, INV-18, INV-19, INV-24 | none |
| **20.2** [Developers analyze a PostgreSQL database and see its schema](tickets/story-developers-analyze-a-postgresql-database-and-see-its-schema.md) | U4 — PostgreSQL schema reader, type mapper, fingerprint and health query + console check: analyze a PostgreSQL connection and see its schema | E04-REQ-04 | INV-1, INV-7, INV-19 | none |
| **20.3** [Developers browse the analyzed schema in the Schema explorer](tickets/story-developers-browse-the-analyzed-schema-in-the-schema-explorer.md) | U4 — schema read, snapshot list + tree, columns, refresh with diff summary, `not-analyzed` state | E04-REQ-02, E04-REQ-03 | INV-24 | none |
| **20.4** [Developers annotate tables and columns in the Schema explorer](tickets/story-developers-annotate-tables-and-columns-in-the-schema-explorer.md) | U4 — annotation API, history, revert, orphan detection + inline edit, history popover, revert, orphan marker | E04-REQ-05, E04-REQ-02, E04-REQ-03 | INV-2, INV-24 | none |

## Done when

- In the console, on a PostgreSQL connection (mocked Npgsql driver), Connect runs step 3 **Analyze** with its elapsed time to ✅ Done, and a failed run offers **Retry analyze**, which re-runs only step 3 (stories 20.1 and 20.2).
- In the Schema explorer, a developer searches the table tree, reads a table's columns and normalized types, clicks **Refresh (analyze)** and sees the diff summary; a never-analyzed connection offers **Run analyze** (story 20.3).
- A developer edits a note, an enum and a hidden flag inline, sees each version's author in the history popover and reverts one; the connection's Analyze runs tab lists its runs newest first (stories 20.4 and 20.1).
- Golden tests fix the PostgreSQL catalog SQL and native-type map, and a catalog permission error ends the run with `introspection-permission-denied` (story 20.2).
- The default test command runs without any database (INV-26); every claim that still needs a real database is in the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the story 17.1 architecture test.

## Boundaries

- Non-goal: the Schema explorer **SDL** and **CSDL** tabs, the `/graphql` and `/odata` endpoint wiring, dry run and the fixture's SDL and CSDL fragment goldens (U5, story 21.6).
- Non-goal: background jobs, connection health monitor, drift check and stall reaper (U8, stories 24.1–24.4).
- Non-goal: Firebird Analyze (U9, story 25.2), which follows the PostgreSQL part of the same kind (Decision Z3).
- Non-goal (Product Roadmap, Decisions Z2 and Z3): MCP resources and annotate tools, and the `agent` annotation author they write; the Analyze stories of the roadmap dialect packs.
- Non-goal: data sensitivity and masking (Decision P4); any write path (Decision P5); audit, telemetry, rate limit, blacklist and IAM (later plan).
- Touch point: system store, list contract kernel and read-through cache kernel — consumed; owner: [epic-gw-u2-system-store-and-settings](../epic-gw-u2-system-store-and-settings/epic-gw-u2-system-store-and-settings.md) (stories 18.1, 18.4).
- Touch point: saved connections, the Connect stepper, the Connections list and the connection detail — extended; owner: [epic-gw-u3-connect-to-postgresql](../epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md) (stories 19.5, 19.6).
- Touch point: `ISchemaReader`, `ITypeMapper`, the scripted ADO.NET doubles and the PostgreSQL Connect part — consumed; owner: epic-gw-u3-connect-to-postgresql (stories 19.1, 19.2, 19.4).
- Touch point: the current snapshot and annotations — consumed by U5 (SDL, CSDL, validator) and U8 (drift check, health monitor); owner: epic-gw-u4-analyze-and-annotate-postgresql.

## References

- parent — [initiative-data-gateway.md](../../initiative-data-gateway.md), sections Capabilities, Invariants
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#e04-analyze-and-annotate-a-postgresql-schema-u4), section E04: Analyze and annotate a PostgreSQL schema (U4)
- design — [06-analyze-and-annotations.md](../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md), sections Analyze API, Analyze runs, Analyze executor, Snapshot model, Annotations model, Annotations API
- design — [dialects/postgresql.md](../../../arch-data-gateway/detail-design/dialects/postgresql.md#analyze--catalog-queries), sections Analyze — catalog queries, Type map, Testing
- design — [02-query-ir-and-dialects.md](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#type-map-normalized-snapshot-types), section Type map
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#schema-explorer), sections Connect flow, Schema explorer, Pages (Connection detail)
- design — [13-core-pipeline-and-dialect-packs.md](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), sections Decisions log (Z2–Z5), Delivery slices (U4 row), Testing policy

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, user; re-cut into slice U4). This epic absorbs old E05 story 3 (now story 20.1), old E11 story 1 without its SDL and CSDL fragment goldens (now story 20.2, retitled "Developers analyze a PostgreSQL database and see its schema"; the fragment goldens moved to story 21.6 in U5), old E05 story 5 (now story 20.3) and old E05 story 4 (now story 20.4). PostgreSQL is the reference dialect (Z3), so story 20.2 waits on no other dialect pack. Every story ends with a console check on a PostgreSQL connection with the mocked Npgsql driver (Z4); story 20.1 is accepted in the console through story 20.2, and the fake pack and fake schema reader stay unit-test seams. The `agent` annotation author is roadmap with MCP (Z2). No release-1 OKR moves here (Z5).
- Decision: 2026-12-14 (product owner, Decision Z4). Story 20.2's Schema explorer check runs through story 20.3, which builds the table tree; 20.2 is done when that check passes (see story 20.2 Notes).
- Decision: 2026-12-12 Decisions F (analyze only analyzes), E (revert, `If-Match`, one author enum), I (conditions) and M (per-provider one-active-run index) apply unchanged. The stale migration lock of Decision M belongs to story 18.1.
- Decision: 2026-12-14 (Decision N3 re-slice, lead entry map). The stories are UI-first vertical journeys: the former Schema explorer page content is spread over stories 20.1 (stepper step 3, **Retry analyze**), 20.3 (tree, columns, diff, `not-analyzed`), 20.4 (inline edit, history, revert) and 21.6 (SDL and `$metadata` tabs, U5); the console requirement is split into one line per journey.
- Decision: 2026-12-14 (Decisions O3 and P1). Analyze orchestration, snapshot storage and diff and annotations are dialect-neutral; catalog SQL, type maps, health-check and fingerprint queries live in the PostgreSQL pack (story 20.2). Story 20.1 uses the pack's `ISchemaReader` and `ITypeMapper`.
- Decision: 2026-12-14 (P1 consolidation). Story 20.1 stores the detected server version and capabilities and the pack's `live_fingerprint`; story 24.4 compares the value of `ISchemaReader.FingerprintAsync` with it (the pack folds, the orchestration never folds); story 24.3 runs `ISchemaReader.HealthCheckSql`.
- Decision: 2026-12-14 (handoff with story 18.4). Story 20.1 registers the Current snapshot read-through cache entry in the story 18.4 kernel and invalidates it when a run marks a new current snapshot; story 20.4 invalidates it on every annotation write ([00 Data-plane read cache](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)).
- Decision: 2026-12-14 (Decision P3, user). The PostgreSQL reader sets `IdentityAlways` from `attidentity = 'a'`; PostgreSQL 19 is the first real-database target, then 18 and 12.
- Decision: 2026-12-14 (Decision P4, user). The `sensitivity` annotation field is removed; `hidden` stays.
- Decision: 2026-12-14 (Decision P5). U4 executes no write; the fixed 1,000-row write limit (INV-8, INV-9) is enforced by the core in U7.
- Decision: 2026-12-14 (research digest). The [PostgreSQL digest](../../../research-data-gateway/digests/dialect-postgresql.md) holds the evidence for the catalog queries and type map (PostgreSQL 12–19 documentation, Npgsql 10.0.4).
- Decision: 2026-12-14 (user, UX basis). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md). No `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Stories are accepted on unit, golden and API tests with fake readers, mocked drivers and a SQLite store, plus console checks on PostgreSQL with the mocked Npgsql driver; a real-database test is opt-in (`[Trait("Category","RealDb")]`), runs only on a DevOps environment the user designates, and removes everything it created. Open claims (R7-PG-2, R7-PGS-3) go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never block a story ([spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).
- Decision: 2026-12-14 (product owner, Decision Z4 re-cut). Requirement ids renumbered from the old epic-local ids: old schema and monitoring epic REQ-03 → E04-REQ-01, REQ-05 → E04-REQ-02, REQ-06 → E04-REQ-03, REQ-04 → E04-REQ-05; old PostgreSQL epic REQ-02 → E04-REQ-04. Old ids not listed are on the product roadmap or belong to another slice.
