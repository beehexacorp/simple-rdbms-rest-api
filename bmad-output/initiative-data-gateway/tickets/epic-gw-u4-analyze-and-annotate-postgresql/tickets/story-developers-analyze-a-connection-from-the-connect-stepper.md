---
id: 1
type: story
title: "Developers analyze a connection from the Connect stepper"
parent: epic-gw-u4-analyze-and-annotate-postgresql
covers: ["E04-REQ-01", "E04-REQ-02", "E04-REQ-03"]
okrs: []
invariants: ["INV-7", "INV-17", "INV-18", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: ["19.1", "19.5", "18.4"]
refined: true
hitl: false
risk: medium
---

# Developers analyze a connection from the Connect stepper

## Description

After saving a connection, the developer sees the Connect stepper analyze its schema into a versioned snapshot, follows the run to the end, and retries only the analyze step when it fails. The connection's runs stay listed on its detail page.

## Requirements

- **E04-REQ-01 — Start:** WHEN `POST /api/v1/analyze` names a saved connection, the gateway shall answer 202 with a `runId` and status `pending`.
- **E04-REQ-01 — Status:** WHEN `GET /api/v1/analyze/runs/{runId}` is called, the gateway shall return the run's status: `pending`, `running`, `succeeded` or `failed`.
- **E04-REQ-01 — Survive restart:** WHEN the gateway restarts, the gateway shall keep each finished run's status and snapshot version readable.
- **E04-REQ-01 — Interrupted runs:** WHEN the gateway starts, the gateway shall set every `pending` or `running` run to `failed` with `interrupted-by-restart`.
- **E04-REQ-01 — One active run:** IF the connection already has a `pending` or `running` run, THEN the gateway shall answer 409 `analyze-already-running` with the active `runId`.
- **E04-REQ-01 — Global cap:** The gateway shall execute at most `analyze.maxConcurrentRuns` (default 2) runs at once and keep the others `pending`.
- **E04-REQ-01 — Delete cancels:** WHEN a connection is deleted during its run, the gateway shall cancel that run's worker.
- **E04-REQ-01 — Late result:** IF a run is no longer `running` when its worker finishes, THEN the gateway shall discard the result without writing a snapshot or condition.
- **E04-REQ-01 — Introspect:** WHEN a run executes, the gateway shall read the catalog through the connection's dialect pack schema reader within the run's include, exclude and views scope.
- **E04-REQ-01 — Unsupported type:** IF the pack's type mapper does not support a native type, THEN the gateway shall store the column as `Unsupported` and count it.
- **E04-REQ-01 — Comments:** WHEN `importComments` is true, the gateway shall store the reader's table comments, column comments and row estimates.
- **E04-REQ-01 — No comments:** WHEN `importComments` is false, the gateway shall store no comments and no row estimates.
- **E04-REQ-01 — Server facts:** WHEN a run succeeds, the gateway shall store the detected server version and capabilities on the connection.
- **E04-REQ-01 — Snapshot server version:** WHEN a run succeeds, the gateway shall store the detected server version on the current snapshot.
- **E04-REQ-01 — Live fingerprint:** WHEN a run succeeds, the gateway shall store the value of the pack's `FingerprintAsync` as the snapshot's `live_fingerprint`.
- **E04-REQ-01 — New snapshot:** IF the catalog hash changed, THEN the gateway shall store a new current snapshot with the next version, hash, previous hash and options.
- **E04-REQ-01 — Same schema:** IF the catalog hash equals the current snapshot's hash, THEN the gateway shall end the run `succeeded` without a new version.
- **E04-REQ-01 — Summary:** WHEN a run succeeds, the gateway shall return the summary counts, including `tablesWithoutPk` and `unsupportedColumns`, and the diff.
- **E04-REQ-01 — Timeout:** IF introspection exceeds the 30 s command bound, THEN the gateway shall end the run `failed` with `statement-timeout`.
- **E04-REQ-01 — Keep snapshot on failure:** IF a run fails, THEN the gateway shall keep the previous snapshot current.
- **E04-REQ-01 — Only analyze:** The gateway shall start an analyze run only from `POST /api/v1/analyze`.
- **E04-REQ-01 — Health on start:** WHEN a run starts, the gateway shall set `Analyzed=unknown/analyze-running`.
- **E04-REQ-01 — Health on success:** WHEN a run succeeds, the gateway shall set `Reachable`, `Analyzed` and `SchemaCurrent` to `true` and `lastConnectedAt` to the finish time.
- **E04-REQ-01 — Health on failure:** WHEN a run fails, the gateway shall set `Analyzed=false` with the run's error code.
- **E04-REQ-01 — Connect failure:** IF a run fails with a connect code, THEN the gateway shall set `Reachable=false` with that code.
- **E04-REQ-01 — Run link:** The gateway shall store on the `Analyzed` condition the `runId` that set it.
- **E04-REQ-01 — Data-plane drift:** WHEN a data-plane command reports `schema-drift`, the gateway shall set `SchemaCurrent=false/schema-drift`.
- **E04-REQ-01 — Advisory:** The gateway shall start an analyze run whatever the connection's health conditions are.
- **E04-REQ-01 — No secrets:** The gateway shall keep connection secrets out of run errors, responses and logs.
- **E04-REQ-02 — List runs:** WHEN `GET /api/v1/connections/{id}/analyze-runs` is called, the gateway shall list that connection's runs under the list contract, newest first.
- **E04-REQ-03 — Analyze step:** WHEN the Connect stepper's save step succeeds, the console shall post analyze and poll the run every 1 s as step 3.
- **E04-REQ-03 — Follow the active run:** IF the analyze POST answers 409 `analyze-already-running`, THEN the console shall poll the `runId` from the problem body.
- **E04-REQ-03 — Step state:** The console shall show step 3 as icon plus text with its elapsed time.
- **E04-REQ-03 — Step failure:** IF the run fails, THEN the console shall stop at step 3 and show the run's `error.code`.
- **E04-REQ-03 — Retry analyze:** WHEN the developer clicks **Retry analyze**, the console shall re-run only step 3 without saving the connection again.
- **E04-REQ-03 — Row run status:** WHILE a run started by the stepper is active, the console shall show its status on the connection's row.
- **E04-REQ-03 — Analyze runs tab:** WHEN the developer opens the connection detail's **Analyze runs** tab, the console shall list the connection's runs newest first.

## Invariants & Boundaries

- Binding invariants: INV-7 (time and size bounds), INV-17 (advisory health), INV-18 (one operation per endpoint), INV-19 (no secret exposure), INV-24 (console design)
- Must not change: the U3 stepper steps 1 and 2 (test, save) and their retry behavior; the analyze orchestration holds no catalog SQL and no native type names (Decision O3).
- Handoff: story 20.2 supplies the PostgreSQL schema reader and type mapper; story 20.3 reads the snapshots stored here; story 20.4 adds annotations, `AnnotationsValid` and orphan detection to the run; story 21.6 builds SDL and CSDL from the snapshot and the stored server facts; story 24.4 compares the stored `live_fingerprint`.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E04-REQ-01 Start, Summary | Normalized fixture (5 tables, 1 view, 1 no-PK) from a fake schema reader | 202 with `runId`; run `succeeded`; summary counts match; `tablesWithoutPk=1` | Unit + API test |
| E04-REQ-01 Same schema | Analyze twice, unchanged | Same version, no new snapshot row | API test |
| E04-REQ-01 New snapshot | Fake reader adds a table, analyze again | Version +1; `previousHash` = old hash; diff lists the added table; options stored | API test |
| E04-REQ-01 Survive restart | Finished run, restart the gateway, GET the run | Same status and `snapshotVersion` | Integration test |
| E04-REQ-01 Interrupted runs | Kill the gateway during a slow run (fake reader), restart, GET the run | `failed`, `interrupted-by-restart`; a new POST starts a run | Integration test |
| E04-REQ-01 One active run | Two concurrent POSTs for one connection (SQLite store; PostgreSQL and SQL Server stores in the [Real-DB claims list](../../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md)) | One 202; the other 409 `analyze-already-running` with the first `runId` in extensions | API test |
| E04-REQ-01 Global cap | 3 connections analyzed at once, `analyze.maxConcurrentRuns`=2 | At most 2 `running`; the third stays `pending`, then runs | Integration test |
| E04-REQ-01 Delete cancels, Late result | Delete a connection during its run | Worker cancelled; no snapshot or condition written; runs removed | Integration test |
| E04-REQ-01 Introspect, Unsupported type, Comments, No comments | Fake reader whose `Supports` is false for one native type; raw comments and row estimates; options `includeViews=false`, then `importComments=false` | Column stored `Unsupported` and counted in `unsupportedColumns`; comments and row estimates stored; the view is absent; with `importComments=false` comments and row estimates are null | Unit |
| E04-REQ-01 Server facts, Snapshot server version, Live fingerprint | Fake `DetectAsync` returns `5.0.1` with `returningRows=multiple` for a connection stored as `4.0.5` / `single` | `rdbms_connections.server_version = 5.0.1`; `capabilities.returningRows = multiple`; `rdbms_snapshots.server_version = 5.0.1`; `live_fingerprint` = the fake reader's `FingerprintAsync` value | Unit + API test |
| E04-REQ-01 Timeout (INV-7), Keep snapshot | Fake reader blocks past 30 s (fake clock) on a connection with snapshot v1 | Run `failed` with `statement-timeout`; v1 stays current | Integration test (fake clock) |
| E04-REQ-01 Only analyze (INV-18) | Create a connection and test it, wait 5 s | No run exists for it | API test |
| E04-REQ-01 Health on start, success, failure, Connect failure, Run link | Run in progress / succeeds / host down (`connect-network-unreachable`) / catalog permission denied | `Analyzed=unknown/analyze-running` / `Reachable`, `Analyzed`, `SchemaCurrent` = `true`, `lastConnectedAt` = finish time / `Analyzed=false` and `Reachable=false` with `connect-network-unreachable` / `Analyzed=false/introspection-permission-denied`, `Reachable` unchanged; `Analyzed.runId` = that run | API test |
| E04-REQ-01 Data-plane drift | The condition writer receives a `schema-drift` result from the data plane | `SchemaCurrent=false/schema-drift` | Unit |
| E04-REQ-01 Advisory (INV-17) | Connection with `Reachable=false` and `SchemaCurrent=false` | `POST /analyze` answers 202 and the run executes | API test |
| E04-REQ-01 No secrets (INV-19) | Run fails with `connect-auth-failed` on a connection string with a password | Run `error.detail`, the API response and the captured logs contain no password | Log + response assertion |
| E04-REQ-02 List runs | `GET /connections/{id}/analyze-runs` after 3 runs | 3 items, newest first, cursor page shape | API test |
| E04-REQ-03 Analyze step, Step state | Stub gateway: analyze POST answers 202, the polled run moves `running` → `succeeded` | Step 3 shows 🔄 Running with its elapsed time, then ✅ Done; one POST /analyze and polls every 1 s in the network log | Playwright (stub gateway) |
| E04-REQ-03 Analyze step, Step state, Step failure, Retry analyze (console acceptance) | Connect a PostgreSQL connection (mocked Npgsql driver serving the story 20.2 fixture catalog; the first `Columns` query throws SQLSTATE `42501`, the second succeeds) | Step 3 Analyze stops ❌ Failed with `introspection-permission-denied` and its elapsed time; **Retry analyze** re-runs only step 3 (one POST /connections in the network log) and reaches ✅ Done; the row shows 🟢 Healthy and "Last connected" with the analyze finish time | Console (Playwright), accepted through story 20.2 |
| E04-REQ-03 Follow the active run | Stubbed analyze POST answers 409 with a `runId` | The stepper polls that `runId` and reaches ✅ Done | Playwright (stub gateway) |
| E04-REQ-03 Step failure, Retry analyze | Stubbed run `failed` with `statement-timeout`, then **Retry analyze** | ❌ Failed with `statement-timeout`; exactly one POST /connections in the network log; step 3 re-runs | Playwright (stub gateway) |
| E04-REQ-03 Row run status | Close the drawer during step 3 | The row shows ⏳ Analyzing until the run ends | Playwright |
| E04-REQ-03 Analyze runs tab | Open the detail after 3 runs | The tab lists 3 runs newest first with status | Playwright |
| INV-24 | Pages and features changed by this story | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: API and unit tests on a fake schema reader and a SQLite store show a run reaching `succeeded` with its summary, an unchanged schema creating no new version, and a second concurrent `POST /api/v1/analyze` answering 409 `analyze-already-running`. Accepted in the console through story 20.2 (Developers analyze a PostgreSQL database and see its schema): Connect a PostgreSQL connection (mocked Npgsql driver) and see step 3 Analyze with its elapsed time reach ✅ Done, or stop ❌ Failed on a catalog permission error and reach ✅ Done after **Retry analyze**, which re-runs only step 3.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/epic-gw-u4-analyze-and-annotate-postgresql.md
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#analyze-runs-decision-2026-12-12), sections Analyze API, Analyze runs, Analyze executor, Snapshot model
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration), sections Connect flow, Pages (Connection detail)
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12), section Connection health conditions
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), `ISchemaReader`, `ITypeMapper`, `SchemaScopeMatcher`
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity)
- related — [story 19.5](../../epic-gw-u3-connect-to-postgresql/tickets/story-developers-save-a-tested-connection-from-the-stepper-and-see-it-listed.md) (save step), [story 19.1](../../epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) (pack contracts), [story 20.2](story-developers-analyze-a-postgresql-database-and-see-its-schema.md) (PostgreSQL schema reader; console acceptance)

## Notes

- Decision: 2026-12-14 (Decision N3 re-slice). Former S2 story 1 plus the stepper step 3, **Retry analyze** and Analyze runs tab of the former Schema explorer story; "List runs" is tagged E04-REQ-02 (the analyze-run requirement is E04-REQ-01, the console requirement E04-REQ-03).
- Decision: 2026-12-14 (Decisions O3 and P1). Analyze orchestration only, through the pack's `ISchemaReader` and `ITypeMapper`; per-engine introspection is each pack's Analyze story: [story 20.2](story-developers-analyze-a-postgresql-database-and-see-its-schema.md) for PostgreSQL first, then [story 25.2](../../epic-gw-u9-firebird-end-to-end/tickets/story-analyze-firebird.md) for Firebird (Decision Z3). This story is the single owner of `live_fingerprint` storage.
- Decision: 2026-12-14 (Decisions N4 and O2). Unit and API tests use a fake schema reader and a SQLite store; no database is involved.
- Decision: 2026-12-14 (Decision Z4). Built in U4; its unit and golden tests move it to review, and it is done when the console check of story 20.2 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (handoff with story 18.4). This story registers the Current snapshot read-through cache entry in the story 18.4 kernel and invalidates it when a run marks a new current snapshot; story 20.4 invalidates it on annotation writes ([00 Data-plane read cache](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)).
- Risk: medium — a wrong run state or snapshot breaks the explorer, the SDL and every later query, but runs are retryable and the previous snapshot stays current.
