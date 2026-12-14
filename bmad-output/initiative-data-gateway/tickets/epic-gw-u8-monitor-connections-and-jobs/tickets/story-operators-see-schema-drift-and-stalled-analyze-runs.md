---
id: 4
type: story
title: "Operators see schema drift and stalled analyze runs"
parent: epic-gw-u8-monitor-connections-and-jobs
covers: ["E08-REQ-04"]
okrs: []
invariants: ["INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [2, 3, "20.1"]
refined: true
hitl: false
risk: medium
---

# Operators see schema drift and stalled analyze runs

## Description

An operator sees on the Connections monitor when a database changed under its snapshot and when an analyze run is stuck, with **Refresh schema** or **Re-analyze** offered, and no analyze starts on its own. Old analyze runs and snapshots are cleaned up on schedule.

## Requirements

- **E08-REQ-04 — Job types:** The gateway shall register the `schema-drift-check` and `analyze-run-stall-reaper` job types seeded by story 24.1.
- **E08-REQ-04 — Drift compare:** WHEN the drift check fires, the job shall compare the pack's `FingerprintAsync` value for the snapshot's stored scope with the stored `live_fingerprint`.
- **E08-REQ-04 — Mismatch:** IF the two values differ, THEN the job shall set `SchemaCurrent=false/schema-fingerprint-mismatch` with the compared `snapshot_id`.
- **E08-REQ-04 — Recorded comparison:** The job shall record the compared `snapshot_id` on its run.
- **E08-REQ-04 — Newer snapshot:** IF a newer snapshot became current during the check, THEN the gateway shall ignore the drift write.
- **E08-REQ-04 — Match:** WHEN the two values match, the job shall update only `lastCheckedAt`.
- **E08-REQ-04 — Only analyze sets true:** The drift job shall never set `SchemaCurrent` to `true`.
- **E08-REQ-04 — Detect only:** The drift job shall never start an analyze run.
- **E08-REQ-04 — Skip without snapshot:** IF a connection has no current snapshot, THEN the drift job shall skip that connection.
- **E08-REQ-04 — Reaper cancel:** WHEN a run stays `running` past `stallAfterSeconds` or `pending` past `pendingAfterSeconds`, the reaper shall cancel its worker through the cancellation registry.
- **E08-REQ-04 — Reaper fail:** WHEN the reaper has cancelled a stalled run, the reaper shall set it `failed/analyze-run-stalled` with a conditional update.
- **E08-REQ-04 — Reaper condition:** WHEN the reaper fails a run, the reaper shall set `Analyzed=false/analyze-run-stalled` with that `runId`.
- **E08-REQ-04 — Run retention:** WHEN `retention-cleanup` runs, the gateway shall delete finished analyze runs older than 30 days, keeping the newest 5 per connection.
- **E08-REQ-04 — Snapshot retention:** WHEN `retention-cleanup` runs, the gateway shall delete non-current snapshots beyond the newest 10 per connection, in batches of at most 500.
- **E08-REQ-04 — Drift badge:** WHEN `SchemaCurrent` is `false/schema-fingerprint-mismatch`, the monitor shall show 🧬 `Schema changed (background check)` with **Refresh schema**.
- **E08-REQ-04 — Stall badge:** WHEN `Analyzed` is `false/analyze-run-stalled`, the monitor shall show 🧪 `Analyze stalled` with **Re-analyze**.

## Invariants & Boundaries

- Binding invariants: INV-24 (console design)
- Health and job outcomes are advisory display only (Decision J); jobs only detect and never start an analyze (Decisions F and L).
- Must not change: story 20.1 stores `live_fingerprint`; this story only reads and compares it. The pack runs the fingerprint query and folds the rows inside `FingerprintAsync`; the monitoring code never folds and holds no fingerprint SQL.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E08-REQ-04 Job types | Start after migration | Drift targets scheduled for analyzed connections; one reaper trigger | Integration |
| E08-REQ-04 Drift compare, Mismatch, Recorded comparison, Detect only | After analyze, the fake reader's `FingerprintAsync` returns a different value; Run now on the drift job | `SchemaCurrent=false/schema-fingerprint-mismatch` with the snapshot id; `rdbms_job_runs.snapshot_id` = that id; 0 new analyze runs | Integration (fake reader) |
| E08-REQ-04 Drift compare | Snapshot stored with options `exclude: ["*.tmp_*"]`, `includeViews=false` | The fake reader's `FingerprintAsync` receives a scope with that exclude pattern and views off | Unit (fake reader) |
| E08-REQ-04 Match, Only analyze sets true | `SchemaCurrent=false`; `FingerprintAsync` now returns the stored value; Run now | `SchemaCurrent` stays `false`; `lastCheckedAt` advanced | Integration (fake reader) |
| E08-REQ-04 Newer snapshot | Drift result for snapshot v3 written after analyze made v4 current | Write ignored; `SchemaCurrent` stays `true` | Integration |
| E08-REQ-04 Skip without snapshot | A saved, never-analyzed connection next to an analyzed one; one reconcile and one drift interval | No drift target for the never-analyzed connection; no `FingerprintAsync` call and no condition write for it; the analyzed one is checked | Integration (fake reader, fake clock) |
| E08-REQ-04 Reaper cancel, Reaper fail, Reaper condition | Stub run stuck `running` 16 min / `pending` 6 min (fake clock) | Worker token cancelled, then run `failed/analyze-run-stalled`; `Analyzed=false/analyze-run-stalled` with that `runId`; a new analyze is accepted | Integration |
| E08-REQ-04 Run retention, Snapshot retention | 8 finished runs, 6 older than 30 d; 12 non-current snapshots | The 5 newest runs kept (old ones too when needed to reach 5); 10 non-current snapshots remain; no delete transaction over 500 rows | Integration |
| E08-REQ-04 Drift badge | PostgreSQL connection analyzed through the mocked Npgsql driver; the driver's fingerprint script then returns changed rows; Run now on the drift job; open the monitor | 🧬 Schema changed (background check) + **Refresh schema** | Playwright |
| E08-REQ-04 Stall badge | Monitor after the reaper case on a PostgreSQL connection | 🧪 Analyze stalled + **Re-analyze** | Playwright |
| INV-24 | Monitor badges | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: In the console, after analyzing a PostgreSQL connection through the mocked Npgsql driver, make the driver's fingerprint rows change: Run now on the drift job sets `SchemaCurrent` false and the monitor shows 🧬 Schema changed with **Refresh schema**; no new analyze run exists.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u8-monitor-connections-and-jobs/epic-gw-u8-monitor-connections-and-jobs.md
- design — [12-background-jobs.md](../../../../arch-data-gateway/detail-design/12-background-jobs.md#cheap-queries-per-dialect), sections Job catalog, Cheap queries per dialect, Conditions updated and staleness
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#analyze-executor-decision-l-2026-12-12), sections Analyze runs (retention), Analyze executor (reaper)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connection-monitor-health), section Connection monitor (health)
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), `ISchemaReader.FingerprintAsync`
- research — [background-jobs-r5-1.md](../../../../research-data-gateway/digests/background-jobs-r5-1.md)

## Notes

- Decision: 2026-12-14 (Decision N3 re-slice). Former S2 story 4 (its requirement is now E08-REQ-04); jobs seeded by `R4_BackgroundJobs`. It needs the snapshot and `live_fingerprint` of story 20.1, Run now of story 24.2 and the monitor and **Refresh schema** action of story 24.3.
- Decision: 2026-12-14 (Decisions O3 and P1 consolidation, source: [12 Cheap queries per dialect](../../../../arch-data-gateway/detail-design/12-background-jobs.md#cheap-queries-per-dialect) and story 19.1). The drift job calls `ISchemaReader.FingerprintAsync` and compares strings; the former gateway fold, the golden fingerprint query row and the 5,000-column fold row are dropped here (each pack's Analyze story proves its query and fold). This story keeps the comparison, the reaper and the retention rules.
- Decision: 2026-12-14 (Decision Z4). Old E05 story 9, now story 24.4 of slice U8; visible on its own on the Connections monitor. The drift badge check runs on a PostgreSQL connection with the mocked Npgsql driver; the fake reader stays in the unit and integration rows as a test seam.
- Risk: medium — a false drift or a missed stall misleads operators, but both are advisory and the operator decides to re-analyze.
