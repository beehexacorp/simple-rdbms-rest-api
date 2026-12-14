---
type: epic
title: "Operators see live connection health, schema drift and background job runs in the console"
parent: initiative-data-gateway
covers: ["E08", "CAP-8", "CAP-6", "CAP-5"]
okrs: []
invariants: ["INV-17", "INV-19", "INV-21", "INV-24"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/background-jobs-r5-1.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
after: []
refined: true
risk: high
---

# Operators see live connection health, schema drift and background job runs in the console

## Description

Background jobs run on a Quartz.NET `RAMJobStore` scheduler from definitions in the system store, and operators manage them from the Background jobs page. A reachability check keeps each connection's health current on the Connections monitor, a drift check flags a schema that changed under its snapshot, and a reaper fails stalled analyze runs; none of them starts an analyze or gates an operation. Slice U8 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) (Decision Z4); it owns CAP-8, the health monitor of CAP-6 and the job and run lists of CAP-5 in the [PRD](../../../prd-data-gateway/prd-data-gateway.md#e08-monitor-connections-and-background-jobs-u8).

## Outcome

An operator lists, edits, enables, disables and runs a job now with its history on the Background jobs page, and reads each PostgreSQL connection's health badge, condition badges, recommended action, 🧬 `Schema changed` with **Refresh schema** and stalled analyze runs on the Connections monitor.

## OKRs

No release-1 OKR moves in this epic (PRD Epic map, E08: "Moves no OKR directly"). The job and run lists reuse the list kernel of story 18.4, which carries the list paging measurement.

## Invariants

- **INV-17 — Advisory health:** The gateway shall not use connection health to allow or refuse an operation.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-21 — Background load bound:** The background jobs shall keep target load within the PRD defaults (health ≥ 5 min, drift ≥ 60 min, concurrency ≤ 16, timeout ≤ 30 s, backoff, per-connection disable).
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.

## Requirements

PRD trace: CAP-5 (job and run lists), CAP-6 (health monitor), CAP-8; INV-17, INV-19, INV-21, INV-24; testing policy ([PRD](../../../prd-data-gateway/prd-data-gateway.md#e08-monitor-connections-and-background-jobs-u8), [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **E08-REQ-01 — Job engine:** WHEN the store-ready event fires, the gateway shall start the Quartz.NET 4.10.0 `RAMJobStore` scheduler for the job definitions stored in its own tables.
- **E08-REQ-01 — Reconcile:** WHEN a stored job definition changes, the gateway shall apply the new schedule without a restart.
- **E08-REQ-01 — Read-only jobs page:** WHEN an operator opens the Background jobs page, the console shall list the seeded jobs with their run history.
- **E08-REQ-02 — Manage jobs:** WHEN an operator edits, enables, disables or runs a job now with a valid request, the gateway shall apply the change.
- **E08-REQ-02 — Manage jobs in the console:** The Background jobs page shall offer search, filter, the edit drawer, the enabled switch and Run now.
- **E08-REQ-03 — Health monitor:** WHEN an operator opens the Connections list, the console shall show each connection's derived health, problem and recommended action.
- **E08-REQ-03 — Reachability check:** WHILE a connection's `connection-health-check` is enabled, the gateway shall keep its `Reachable` condition current with the pack's health-check query.
- **E08-REQ-04 — Drift check:** IF the pack's live catalog fingerprint differs from the current snapshot's, THEN the gateway shall set `SchemaCurrent=false` without starting an analyze.
- **E08-REQ-04 — Stall reaper:** IF an analyze run stays `running` or `pending` past its limit, THEN the gateway shall fail it with `analyze-run-stalled`.
- **E08-REQ-04 — Retention:** WHEN `retention-cleanup` runs, the gateway shall apply the analyze-run and snapshot retention rules.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **24.1** [Operators see the background jobs run on schedule](tickets/story-operators-see-the-background-jobs-run-on-schedule.md) | U8 — Quartz engine, reconciler, caps, timeouts, retention + read-only Background jobs page | E08-REQ-01 | INV-21, INV-24 | none |
| **24.2** [Operators edit, enable, disable and run background jobs now](tickets/story-operators-edit-enable-disable-and-run-background-jobs-now.md) | U8 — jobs management API + search, filter, edit drawer, enabled switch, Run now | E08-REQ-02 | INV-19, INV-24 | none |
| **24.3** [Operators watch connection health on the Connections monitor](tickets/story-operators-watch-connection-health-on-the-connections-monitor.md) | U8 — health-check job, per-connection overrides + monitor columns, health chips, Checks tab | E08-REQ-03 | INV-17, INV-19, INV-21, INV-24 | none |
| **24.4** [Operators see schema drift and stalled analyze runs](tickets/story-operators-see-schema-drift-and-stalled-analyze-runs.md) | U8 — drift job, stall reaper, retention rules + monitor drift and stall badges | E08-REQ-04 | INV-24 | none |

## Done when

- In the console, the Background jobs page lists the four seeded jobs; an operator edits `retention-cleanup`, disables it (next run `—`), runs it now and sees a ✅ `Succeeded` row in its history (stories 24.1 and 24.2).
- On the Connections monitor, a PostgreSQL connection whose mocked Npgsql driver starts failing shows 🔴 Failing with `connect-network-unreachable` and the Retest action within one interval; disabling its check on the **Checks** tab stops its runs and never marks it stale (story 24.3).
- After the mocked driver's fingerprint rows change, Run now on the drift job shows 🧬 `Schema changed` with **Refresh schema**, and no analyze run starts; a stalled run shows 🧪 `Analyze stalled` with **Re-analyze** (story 24.4).
- The background load bound holds on a fake clock and a mocked driver over 100 connections (INV-21, story 24.3).
- The default test command runs without any database (INV-26); every claim that still needs a real database is in the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the story 17.1 architecture test.

## Boundaries

- Non-goal: any dialect's health-check or fingerprint query (each pack's Analyze story: story 20.2 for PostgreSQL, story 25.2 for Firebird, Decision O3).
- Non-goal: analyze runs, snapshots and annotations (U4); reads and writes (U6, U7).
- Non-goal: multi-instance scheduling (store lease); hot store switching (restart-only, Decision L); audit, telemetry, rate limit, blacklist and IAM (later plan).
- Non-goal (Product Roadmap, Decision Z2): MCP keys and their lists, and any check or badge that reads the system mode or a connection environment.
- Touch point: system store, store-ready event, list contract kernel — consumed; owner: [epic-gw-u2-system-store-and-settings](../epic-gw-u2-system-store-and-settings/epic-gw-u2-system-store-and-settings.md) (stories 18.1, 18.4).
- Touch point: Connections list, connection detail, retest, edit and re-enter credentials — extended; owner: [epic-gw-u3-connect-to-postgresql](../epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md) (stories 19.6, 19.8, 19.9).
- Touch point: snapshots, `live_fingerprint`, analyze runs and the PostgreSQL `ISchemaReader.HealthCheckSql` and `FingerprintAsync` — consumed; owner: [epic-gw-u4-analyze-and-annotate-postgresql](../epic-gw-u4-analyze-and-annotate-postgresql/epic-gw-u4-analyze-and-annotate-postgresql.md) (stories 20.1, 20.2, 20.4).
- Touch point: the Background jobs page — replaces the "Arrives in U8 — Background jobs" empty state of story 17.2.

## References

- parent — [initiative-data-gateway.md](../../initiative-data-gateway.md), sections Capabilities, Invariants
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#e08-monitor-connections-and-background-jobs-u8), section E08: Monitor connections and background jobs (U8)
- design — [12-background-jobs.md](../../../arch-data-gateway/detail-design/12-background-jobs.md), sections Job catalog, Tables, Runtime, Cheap queries per dialect, Conditions updated and staleness, Management API, Console
- design — [06-analyze-and-annotations.md](../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#analyze-executor-decision-l-2026-12-12), sections Analyze runs (retention), Analyze executor (reaper)
- design — [01-connections.md](../../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12), section Connection health conditions
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connection-monitor-health), sections Connection monitor (health), Background jobs
- design — [13-core-pipeline-and-dialect-packs.md](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), sections Decisions log (Z2–Z5), Delivery slices (U8 row), Testing policy

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, user; re-cut into slice U8). This epic absorbs old E05 story 6 (now story 24.1), old E05 story 7 (now story 24.2), old E05 story 8 (now story 24.3) and old E05 story 9 (now story 24.4); each is visible on its own on the Background jobs page or the Connections monitor. Console checks run on a PostgreSQL connection with the mocked Npgsql driver (Z4); the fake pack and fake schema reader stay unit-test seams. The advisory rule no longer names MCP tool calls or the environment change (Z2). No release-1 OKR moves here (Z5). U8 may run beside U5–U7 once U4 is done (spine Delivery slices).
- Decision: 2026-12-12 Decisions I (conditions) and J, K, L (background jobs on Quartz `RAMJobStore`, app-owned job management, per-target job detail, non-blocking cap with `skipped-capacity`, single reconcile loop, start-time rule, retention) apply unchanged; spike SP-2 is closed ([12](../../../arch-data-gateway/detail-design/12-background-jobs.md)).
- Decision: 2026-12-14 (Decision N3). Former S0 stories 7–8 (jobs → stories 24.1, 24.2), former S1 story 6 plus the monitor part of S1 story 2 (→ story 24.3) and former S2 story 4 (→ story 24.4). Job tables are in migration `R4_BackgroundJobs`, which seeds all four jobs. Story 24.1 ships the read-only Background jobs page, so it has a user-visible outcome.
- Decision: 2026-12-14 (P1 consolidation). Story 24.4 compares the value of `ISchemaReader.FingerprintAsync` with the `live_fingerprint` stored by story 20.1 (the pack folds, the monitoring code never folds); story 24.3 runs `ISchemaReader.HealthCheckSql`.
- Decision: 2026-12-14 (Decision Y14, architect). A timed-out run keeps its `JobGuard` lease until its driver operation returns, so blocked operations of one job key never exceed `max_concurrency` during an outage (story 24.1).
- Decision: 2026-12-14 (sequencing, product owner). Cross-slice prerequisites are pinned on the entries: story 24.1 on stories 18.1 (store-ready), 18.4 (list kernel) and 20.1; story 24.3 on stories 19.1, 19.6, 19.8, 19.9 and 20.4; story 24.4 on story 20.1.
- Decision: 2026-12-14 (user, UX basis). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md). No `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Stories are accepted on unit, integration and API tests with fake readers, mocked drivers, a fake clock and a SQLite store, plus console checks on PostgreSQL with the mocked Npgsql driver; a real-database test is opt-in, runs only on a DevOps environment the user designates, and removes everything it created. The Firebird credential-revocation check is claim R7-FB-1 in the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md).
- Decision: 2026-12-14 (product owner, Decision Z4 re-cut). Requirement ids renumbered from the old epic-local ids: old schema and monitoring epic REQ-07 → E08-REQ-01, REQ-08 → E08-REQ-02, REQ-09 → E08-REQ-03, REQ-10 → E08-REQ-04. Old ids not listed are on the product roadmap or belong to another slice.
