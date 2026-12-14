# 12 — Background jobs (decision J, scheduler per decisions K and L, 2026-12-12)

**Answer first.** The gateway runs background jobs that keep connection health current. **Our app owns job management**: definitions, per-connection overrides and runs live in EF-migrated tables (`rdbms_job_definitions`, `rdbms_job_overrides`, `rdbms_job_runs`; columns in the [authoritative data model](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12)). **Quartz.NET 4.10.0 with `RAMJobStore` only executes** (decision K): there is no Quartz ADO JobStore, no `QRTZ_*` table and no Quartz SQL script. The app syncs Quartz on every change through one `JobScheduleReconciler` loop (decision L): it consumes API change signals and a 60 s tick from one `Channel`, reads the store inside the loop, and compares stored parameters, so edits through the API or the console **Background jobs** screen apply without a restart. Each per-connection job is one Quartz `JobDetail` per (job key, connection). A global per-job concurrency cap is an atomic in-memory counter with a non-blocking try-acquire; a fire that finds the cap full is skipped and recorded as `skipped-capacity`. The scheduler never starts before the system store is ready ([00](00-system-store-and-bootstrap.md#startup-sequence)). Delivery (Decision N, 2026-12-14): R2 raises store-ready; the scheduler, the reconciler, the job tables, all four seeded jobs, the management API and the Background jobs page ship together in R4 ([epic](../../initiative-data-gateway/tickets/epic-gw-r4-schema-and-monitoring/epic-gw-r4-schema-and-monitoring.md)). Results update the five [connection conditions](01-connections.md#connection-health-conditions-decision-2026-12-12) and add rows to `rdbms_job_runs`. Health remains **advisory display only**: no job outcome or condition authorizes or refuses an operation, and jobs only detect; they never start an analyze (decision F). Research: [digest r5-1](../../research-data-gateway/digests/background-jobs-r5-1.md) (Quartz addendum).

## Job catalog (seeded defaults)

Each job is kept only if it serves a monitor decision. The `R4_BackgroundJobs` migration seeds all four job rows ([migrations per slice](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12)); operators can edit them. The reconciler schedules a definition only when its `IJob` type is registered in the running build.

| Job key | Scope | Schedule (default) | Stagger / jitter | Max concurrency | Timeout | Backoff on consecutive failures | Updates | Monitor decision it serves | Seeded by |
|---|---|---|---|---|---|---|---|---|---|
| `connection-health-check` | per-connection | interval 300 s | 60 s window / ±10 % | 4 | 15 s (connect timeout 10 s inside it) | exponential ×2, cap 3,600 s; reset on success | `Reachable`, `last_connected_at`; `CredentialsReadable=false` if decrypt fails | "Is this connection reachable right now?" → **Retest** / **Edit connection**, without waiting for a user action | R4 (`R4_BackgroundJobs`) |
| `schema-drift-check` | per-connection (only if a current snapshot exists) | interval 3,600 s | 300 s window / ±10 % | 2 | 30 s | exponential ×2, cap 21,600 s | `SchemaCurrent=false/schema-fingerprint-mismatch`; `lastCheckedAt` on a match. Never starts an analyze | "Did the database change under the snapshot?" → **Refresh schema** | R4 (`R4_BackgroundJobs`) |
| `analyze-run-stall-reaper` | global | interval 60 s | — | 1 | 10 s | none | Runs `running` longer than `stallAfterSeconds` (default 900) or `pending` longer than `pendingAfterSeconds` (default 300) → worker cancelled, then `failed/analyze-run-stalled`; `Analyzed=false/analyze-run-stalled` | "Is this analyze stuck forever (⏳)?" → **Re-analyze** | R4 (`R4_BackgroundJobs`) |
| `retention-cleanup` | global | cron `0 0 3 * * ?` (Quartz, UTC) | — | 1 | 300 s | none | None. Deletes job runs > 14 d; also finished analyze runs > 30 d except the newest 5 per connection, and non-current snapshots beyond the newest 10 per connection. Deletes in batches of ≤ 500 rows per transaction | Keeps the runs history and snapshot list fast and relevant | R4 (`R4_BackgroundJobs`) |

**Dropped (no decision served):**

| Candidate | Reason |
|---|---|
| Annotations validity check | `AnnotationsValid` is already recomputed by every succeeded analyze and every annotation edit ([01](01-connections.md#connection-health-conditions-decision-2026-12-12)). Annotations change only through those paths, so a timer adds nothing |
| Periodic credentials readability | The key ring loads only at startup. The startup decrypt check ([00](00-system-store-and-bootstrap.md#startup-sequence)) and the health check's decrypt attempt already cover it |
| Periodic key-ring canary | Same as above: the key ring cannot change without a restart |
| Automatic re-analyze on drift | Jobs only detect (decision F, decision L); the operator runs **Refresh schema** |

### Cheap queries per dialect

Each dialect's health-check query and drift-fingerprint rows query are owned by its Analyze story and written in its dialect design (Decision O3, 2026-12-14); the table formerly here moved there unchanged. The job, the fold and the comparison below are dialect-neutral. In code (core story 1): the health check runs `ISchemaReader.HealthCheckSql` (default `SELECT 1`); `ISchemaReader.FingerprintAsync(connection, serverInfo, scope, ct)` runs the pack's rows query, drops rows with the shared `SchemaScopeMatcher`, and returns `CatalogFingerprint.Fold(rows)` = `"sha256:" + lower-case hex SHA-256 of the rows joined with \n`. The pack folds; the drift job only compares the returned string with `rdbms_snapshots.live_fingerprint`.

| Order (Decision Z3) | Dialect | Health check and fingerprint query |
|---|---|---|
| 1 (release 1, reference) | PostgreSQL | [dialects/postgresql.md](dialects/postgresql.md#analyze--catalog-queries) |
| 2 (release 1) | Firebird | [dialects/firebird.md](dialects/firebird.md#analyze--catalog-queries) |
| Roadmap 1 | SAP SQL Anywhere | [dialects/sql-anywhere.md](dialects/sql-anywhere.md#analyze--catalog-queries) |
| Roadmap 2 | MySQL | [dialects/mysql.md](dialects/mysql.md#analyze--catalog-queries) |
| Roadmap 3 | MariaDB | [dialects/mariadb.md](dialects/mariadb.md#analyze--catalog-queries) |
| Roadmap 4 | SQL Server 2012+ | [dialects/sql-server.md](dialects/sql-server.md#analyze--catalog-queries) |
| Roadmap 5 | SQL Server 2008 / 2008 R2 | [dialects/sql-server-2008.md](dialects/sql-server-2008.md#analyze--catalog-queries) |
| Set aside | Oracle | [dialects/oracle.md](dialects/oracle.md#analyze--catalog-queries) |

| Fingerprint rule (decision L) | Detail |
|---|---|
| Deterministic order | Every query orders by explicit columns with a binary collation; never by position (`ORDER BY 1`) or by an aggregate |
| Hash per row, then aggregate | The database returns one short hash per column row (or the pack hashes each row with `CatalogFingerprint.RowHash`); the dialect pack folds the ordered row hashes into one SHA-256 inside `ISchemaReader.FingerprintAsync` with the shared core helper `CatalogFingerprint.Fold` ([13a](13-core-pipeline-contracts.md#schema-read-model-and-catalog-types)); the drift job only compares the returned strings. No `string_agg`/`GROUP_CONCAT` (1,024-byte default `group_concat_max_len`) or `LISTAGG` (4,000-byte limit), so large ERP schemas never truncate |
| Same scope as analyze | The pack drops rows outside the snapshot's stored `options` (include/exclude patterns, views on/off) inside `FingerprintAsync` with the shared `SchemaScopeMatcher` that analyze uses, so tables analyze skipped never cause a mismatch |
| Stored where | Analyze writes the value to `rdbms_snapshots.live_fingerprint` ([00](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12)) |
| Recorded comparison | Each drift run stores the `snapshot_id` it compared in `rdbms_job_runs.snapshot_id` |

Every query runs with the per-job timeout, which is never more than the 30 s command timeout (AD-25). A mismatch reports "something changed"; the diff comes from the next analyze run.

## Tables

Columns, keys, indexes and cascades are defined once in the [authoritative data model](00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12). Rules that belong to the job engine:

| Table | Rule |
|---|---|
| `rdbms_job_definitions` | Rows are seeded only (per slice); the API never creates or deletes job keys. Bounds: `interval_seconds` 60–86,400; `cron` is a Quartz `CronExpression` (6–7 fields: seconds, minutes, hours, day of month, month, day of week, optional year), UTC, minimum period 60 s; `stagger_seconds` 0–3,600; `jitter_percent` 0–50; `max_concurrency` 1–16; `timeout_seconds` 1–30 for jobs that touch a target, ≤ 600 for store-only jobs; `misfire_policy` `fire-once-now` \| `do-nothing` (`do-nothing` for `retention-cleanup`); `backoff_policy` `{"kind":"none"}` or `{"kind":"exponential","factor":2,"maxSeconds":3600}`; `options` holds job-specific values (`stallAfterSeconds`, `pendingAfterSeconds`, retention days) |
| `rdbms_job_overrides` | Justified by the target-load risk: an operator must be able to stop or slow checks on one production database without turning them off for all connections. `enabled` null = inherit; `interval_seconds` null = inherit, same bounds; `If-Match` on PUT |
| `rdbms_job_runs` | `trigger` `schedule` \| `manual`; `outcome` `running` \| `succeeded` \| `failed` \| `timed-out` \| `cancelled` \| `skipped-capacity`; `message` sanitized, never secrets (INV-19); `consecutive_failures` drives backoff and the console "failing ×N" badge (a `skipped-capacity` row does not change it). Retention 14 days |

## Runtime (decision K: Quartz.NET 4.10.0, RAMJobStore)

**Why not the Quartz persistent store.** Quartz's ADO JobStore needs per-database DDL scripts run by hand outside EF migrations, and one wrong column breaks the scheduler (seen in core.api). The system store supports several providers (AD-16), so a second, hand-run schema per provider is rejected. `AppAny.Quartz.EntityFrameworkCore.Migrations` 0.6.3 is a community package and is also rejected. Run history, last fire and schedules live only in our tables.

**Precedent.** worker-vnext keeps a `RAMJobStore` in sync with its definitions through a reconcile loop that calls `ScheduleJob` / `RescheduleJob` / `DeleteJob` (`/config/workspaces/worker-vnext/src/Worker.Engine/Cron/CronSourceService.cs:66-109`); registration in `Worker.Engine/Cron/CronRegistration.cs`. core.api configures `quartz.jobStore.type = Quartz.Simpl.RAMJobStore` (`/config/workspaces/core.api/hexasync.api/Quartz/QuartzExtensions.cs:25`). Unlike worker-vnext, restart recovery here uses the start-time rule below instead of a separate catch-up `TriggerJob`.

```mermaid
sequenceDiagram
  participant API as Jobs API (PUT / enable / disable / override / connection create-delete)
  participant C as Channel (signals + 60 s tick)
  participant R as JobScheduleReconciler (single consumer)
  participant S as System store (EF tables)
  participant Q as Quartz IScheduler (RAMJobStore)
  participant G as JobGuard (in-memory)
  participant J as IJob (scoped via DI job factory)
  participant T as Target DB
  Note over R: Starts only after store-ready (see 00)
  API->>S: Save (If-Match)
  API->>C: Write signal (jobKey, connectionId?)
  C->>R: Next item (signal or tick)
  R->>S: Read definitions, overrides, connection ids, last run per target
  R->>Q: Diff stored parameter hash → ScheduleJob / RescheduleJob / DeleteJob
  Q->>J: Fire trigger ([DisallowConcurrentExecution] per JobDetail = per target)
  J->>G: TryAcquire(jobKey) (non-blocking)
  alt Cap full
    J->>S: Insert run skipped-capacity
  else Acquired
    J->>S: Insert run (running)
    J->>T: Cheap query (timeout)
    J->>S: Conditional condition write + run update (one transaction)
    J->>G: Release
  end
```

| Concern | Behavior |
|---|---|
| Registration | `services.AddQuartz(q => q.UseInMemoryStore())` (`RAMJobStore`; `Quartz.Extensions.DependencyInjection` 4.10.0). The Quartz hosted service is **not** used for auto-start: our `JobSchedulerHost` (`IHostedService`) gets the scheduler from `ISchedulerFactory` and calls `Start()` only on the store-ready event. No `quartz.jobStore.dataSource`, no `QRTZ_*` tables |
| Job identity | One `JobDetail` per (job key, connection) for per-connection jobs: `JobKey("{jobKey}:{connectionId}", "rdbms")`, with `connectionId` and the stored parameter hash in `JobDataMap`. Global jobs: `JobKey(jobKey, "rdbms")`. Each `JobDetail` has one schedule trigger (`TriggerKey` = same name, group `schedule`) |
| Overlap per target | Job classes carry `[DisallowConcurrentExecution]`, which Quartz applies per `JobDetail`, so one target never runs twice at once |
| Global cap | `JobGuard` keeps one atomic counter per job key (`Interlocked.Increment` and compare with `max_concurrency`, decrement on overflow). `TryAcquire` never blocks: when the cap is full the fire is **skipped** and a run row with outcome `skipped-capacity` is written; the next scheduled fire tries again. `quartz.threadPool.maxConcurrency` = sum of caps (default 10). A lease counts until the target operation it guards has returned, not until the run times out (Decision Y14; see Drivers that ignore cancellation) |
| Reconcile loop | One `JobScheduleReconciler` (singleton) consumes a bounded `Channel` that receives API change signals (job PUT, enable, disable, override PUT/DELETE, connection create/delete) and a 60 s tick. It is the only writer to the Quartz job set, so there are no concurrent reconciles. For each item it reads definitions, overrides and connection ids from the store inside the loop (never from the signal payload) |
| Diff | Desired state per target = effective enabled, schedule kind, interval or cron, stagger, jitter, misfire policy, backoff-adjusted interval and override `row_version`, hashed. The reconciler compares that hash with the one stored in the `JobDataMap`, **not** trigger start or next-fire times: missing → `ScheduleJob`; hash differs → `RescheduleJob` (and `AddJob(replace)` for the new hash); effectively disabled (definition or override) → `DeleteJob` (**unschedule, not pause**, so a disabled target has no trigger and no next fire); connection deleted → `DeleteJob`; definition whose `IJob` type is not registered → not scheduled. Manual one-shot triggers (group `manual`) are ignored by the diff |
| Triggers | `interval` → simple trigger, period = effective interval; `cron` → `CronScheduleBuilder` with the stored Quartz cron, `InTimeZone(UTC)` |
| Start time | For a new trigger or after a restart: `max(lastRun.started_at + effective interval, now + offset)`, where `offset` = deterministic `hash(jobKey, connectionId) mod stagger_seconds` (± jitter). Cron: the next occurrence after `max(lastRun, now)`. RAMJobStore forgets everything on restart; this rule rebuilds the schedule from `rdbms_job_runs`, so there is **no separate catch-up `TriggerJob`** and a restart causes no burst |
| Misfire | Applies only to fires Quartz misses while it runs (thread pool saturated, process paused): `fire-once-now` (`WithMisfireHandlingInstructionFireNow` / cron `FireAndProceed`) for health, drift and reaper; `do-nothing` (`WithMisfireHandlingInstructionNextWithRemainingCount` / cron `DoNothing`) for `retention-cleanup`. Default misfire threshold 60 s. Restart recovery uses the start-time rule above, not misfire |
| Runtime edits | A PUT changes the store first, then writes a signal; the new trigger is live within one loop iteration (target < 1 s, at most 60 s via the tick). No restart |
| Run now | The API calls `JobGuard.TryAcquire(jobKey, connectionId)` **before** `TriggerJob`, in one atomic step that checks both "target not running" and "cap not full", and hands the lease to the fired job, so there is no check-then-trigger race. Target already running → 409 `job-run-in-progress`; cap full → 409 `skipped-capacity`; else 202 with the run id. The manual trigger runs even if the job is disabled |
| Backoff | After a run, the job writes `consecutive_failures` and signals the reconciler; the backoff-adjusted interval (interval × factor^n capped at `maxSeconds`) is part of the parameter hash, so the next loop reschedules that target. Reset on success |
| DI | Jobs implement `IJob` and are resolved per fire by the Microsoft DI job factory, with a new scope per execution for `DbContext` and services |
| Timeout | Linked `CancellationTokenSource(timeout_seconds)` with `context.CancellationToken` → outcome `timed-out`, code `job-timeout`. The health check opens the target with a **connect timeout of 10 s**, below its 15 s job timeout, so a slow open surfaces as `connect-timeout` rather than `job-timeout` |
| Pools | SQL Server connections force `Pool Blocking Period=NeverBlock`, so one failed open does not make the pool fail fast for 5–60 s. On a connectivity failure the job calls the driver's `ClearPool` for that connection string and retries **once** before writing `Reachable=false` |
| Drivers that ignore cancellation | FirebirdClient (release 1) and ODP.NET (Oracle, set aside) may not honour the cancellation token during open or execute (Assumption, verify with a designated real-DB test of the dialect packs' Connect and Read SQL stories). When the timeout fires, the run is written `timed-out` and the Quartz execution returns, so the Quartz thread is free; the `JobGuard` lease (the cap slot and the target's running mark) is **kept until the driver operation returns** and is released in that operation's continuation (Decision Y14). Outstanding driver operations of a job key therefore never exceed its `max_concurrency`: during an outage, further fires find the cap full, or their own target still marked running, and are recorded `skipped-capacity` (scheduled fires take the lease with the same `TryAcquire(jobKey, connectionId)` as Run now), and Run now on a target whose operation is still blocked answers 409 `job-run-in-progress`. Residual risk: at most `max_concurrency` blocked operations per job key (default caps 4 + 2 + 1 + 1) until the drivers return |
| Startup | The scheduler starts only on **store-ready** (after migrations, seed, key-ring check and the analyze interruption sweep, [00](00-system-store-and-bootstrap.md#startup-sequence)). Runs left `running` are closed as `cancelled/interrupted-by-restart` before the first reconcile |
| Store switch | Restart-only (decision L, [00](00-system-store-and-bootstrap.md#store-switch-sequence)): the running scheduler is never paused or re-pointed; after the restart it starts on the new store's store-ready |
| Shutdown | On host stop, `JobSchedulerHost` calls `Shutdown(waitForJobsToComplete: false)` after cancelling every running job's token (`IScheduler.Interrupt`), so jobs stop at their next await. `HostOptions.ShutdownTimeout` is set ≥ the longest enabled `timeout_seconds` + 5 s (default 305 s; the container `terminationGracePeriodSeconds` must be at least as long). Open runs get `cancelled/interrupted-by-shutdown`, best effort |
| Retention batches | `retention-cleanup` deletes ≤ 500 rows per transaction and checks its cancellation token between batches, so it never holds a long write lock (SQLite single writer) and stops promptly on shutdown |
| `SQLITE_BUSY` | A store write that gets `SQLITE_BUSY` retries with backoff ([00 boot rules](00-system-store-and-bootstrap.md#startup-sequence)); if it still fails, the run logs and ends (no condition written) |
| Store unavailable | A job that cannot write its run logs and ends; the reconcile loop logs, skips the iteration and retries on the next tick; no runs or conditions are written. The data plane keeps serving cached entries ([00 read cache](00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)) |
| Single instance | RAMJobStore, `JobGuard` and the loop are in-process (INV-23). A second instance would double-check targets: harmless for correctness but doubles load, so multi-instance needs a store lease first (deferred) |
| Isolation | A failure affects only its target and run. Other connections and jobs continue |

Last fire is read from `rdbms_job_runs`; there is no separate Quartz state.

**Spike SP-2 (now R4, [epic](../../initiative-data-gateway/tickets/epic-gw-r4-schema-and-monitoring/epic-gw-r4-schema-and-monitoring.md)).** (1) **Verified 2026-12-12** by probe on .NET 10 + Quartz 4.10.0 RAMJobStore: `Shutdown(true)` alone does **not** cancel the job's `CancellationToken` (a 5 s job held shutdown 4,587 ms, token not cancelled); calling `IScheduler.Interrupt(JobKey)` for each running job first cancels the token and shutdown completes in 34 ms. `JobSchedulerHost.StopAsync` therefore calls `Interrupt(jobKey)` for every registered target key, then `Shutdown(true)`. Quartz 4 has no `GetCurrentlyExecutingJobs` on `IScheduler`; use our own running-set (the concurrency-cap counter) to know which keys to interrupt. (2) **Verified 2026-12-12** for EF Core 10 migration locks: see [00 recovery](00-system-store-and-bootstrap.md#migration-locks-and-partial-ddl-recovery) and [r6 probe](../../research-data-gateway/digests/ef-store-probe-r6-1.md). SP-2 is closed; the remaining unverified items (live PostgreSQL/SQL Server lock release, Firebird engine behavior) need a real server and are listed in 00.

## Conditions updated and staleness

| Condition | Writer job | Write rule |
|---|---|---|
| `CredentialsReadable` | `connection-health-check` | Decrypt failure → `false/credentials-unreadable` (same as any decrypt attempt) |
| `Reachable` | `connection-health-check` | `true` or `false/<connect code>`; `lastCheckedAt` on every run; `lastTransitionAt` only on change; success sets `last_connected_at` |
| `Analyzed` | `analyze-run-stall-reaper` | `false/analyze-run-stalled`, with the reaped `run_id` |
| `SchemaCurrent` | `schema-drift-check` | Mismatch → `false/schema-fingerprint-mismatch` with the compared `snapshot_id`. A match updates only `lastCheckedAt` and never sets `false` → `true`: only a succeeded analyze sets `true` |
| `AnnotationsValid` | — | Unchanged (event-driven) |

**Conditional writes (decision L).** Every writer (user retest, analyze, data plane, job) uses one rule. The condition row is written with `UPDATE … WHERE connection_id = @id AND type = @type AND (last_checked_at IS NULL OR last_checked_at < @startedAt)`, where `@startedAt` is when that check began, so a slow job result never overwrites a newer retest. The derived `rdbms_connections.health` is recomputed **in the same transaction**. A drift write also carries the `snapshot_id` it compared and is ignored when that snapshot is no longer current (a newer analyze already set `SchemaCurrent`).

**Stale.** When a condition has a writer job that is effectively enabled for the connection and its `lastCheckedAt` is older than 2 × the effective interval (including backoff), `GET /connections` and the monitor **derive** `unknown/check-stale` for display. Nothing is stored. A disabled job never makes a condition stale.

## Management API (route group `/api/v1`, context System Administration)

| Slice | Method + path | Success | Errors |
|---|---|---|---|
| ListJobs | GET `/system/jobs` | `Ok<Page<JobDefinitionDto>>` (incl. `lastRun`, `nextRunAt`) | `ValidationProblem` |
| GetJob | GET `/system/jobs/{jobKey}` | `Ok<JobDefinitionDto>` + `ETag` | `Problem(404 job-not-found)` |
| UpdateJob | PUT `/system/jobs/{jobKey}` (`If-Match`) | `Ok<JobDefinitionDto>` + `ETag` | `ValidationProblem` (`invalid-schedule`), 404, 428, 412 |
| EnableJob / DisableJob | POST `/system/jobs/{jobKey}/enable` \| `/disable` (`If-Match`) | `Ok<JobDefinitionDto>` | 404, 428, 412 |
| RunJobNow | POST `/system/jobs/{jobKey}/run` body `{ connectionId? }` | `Accepted<JobRunDto>` (runs even if disabled; trigger `manual`) | 404, `Problem(409 job-run-in-progress)`, `Problem(409 skipped-capacity)`, `ValidationProblem` (connectionId required for per-connection) |
| ListJobRuns | GET `/system/job-runs` | `Ok<Page<JobRunDto>>` | `ValidationProblem` |
| ListConnectionChecks | GET `/connections/{id}/checks` | `Ok<ConnectionCheckDto[]>` (effective schedule, override, last run, next run) | `Problem(404 connection-not-found)` |
| PutCheckOverride | PUT `/connections/{id}/checks/{jobKey}` (`If-Match` when one exists) | `Ok<ConnectionCheckDto>` | `ValidationProblem`, 404, 412 |
| DeleteCheckOverride | DELETE `/connections/{id}/checks/{jobKey}` | `NoContent` | 404 |

The cron field is validated and previewed with Quartz `CronExpression` (6–7 fields): `CronExpression.IsValidExpression`, then the next fire times from `GetTimeAfter`; two consecutive fires closer than 60 s → 400 `invalid-schedule`. The console's "next 3 fire times" preview calls the same validator through the PUT's dry validation response.

List contract ([11](11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity)): jobs `q` = key, description; filters `enabled`, `scope`, `scheduleKind`, `lastOutcome`, `updatedAt`; default `jobKey:asc`. Job runs `q` = message, error code; filters `jobKey`, `connectionId`, `outcome`, `trigger`, `startedAt`, `durationMs`; default `startedAt:desc`.

## Console

| Place | Content |
|---|---|
| **Background jobs** page (FSD `pages/background-jobs`, `features/job-edit`, `features/job-run-now`, `entities/job`, `entities/job-run`) | `entity-list` table: job, scope, schedule ("every 5 min" / cron text), enabled switch, last run (relative time + outcome badge), next run, failing ×N. Search, advanced filter and Load more as in [11](11-system-entity-list-contract.md#console-behavior) |
| Edit drawer | Schedule kind, interval or Quartz cron (next 3 fire times preview), stagger, jitter, concurrency, timeout, backoff, options; Save with `If-Match`, and a 412 shows "changed by someone else — reload" |
| Run now | Button per row (and per connection for per-connection jobs) → toast with run id; a 409 shows "already running" or "capacity reached, try again"; the runs tab refetches |
| Runs history | Tab or drawer with the job-runs list filtered by job; outcome badges ✅ `Succeeded`, ❌ `Failed`, ⏱️ `Timed out`, ⏳ `Running`, ⏹️ `Cancelled`, ⏭️ `Skipped (capacity)` (icon + text) |
| Connection detail → **Checks** (`features/check-override`) | One row per per-connection job: effective schedule, override (Inherit / Disabled / custom interval), last run outcome, next run, **Run now** |
| Monitor | `check-stale` shows ⚪ `Stale — last checked N min ago` with **Run check now** |

## Errors added to the registry

`job-not-found` 404, `invalid-schedule` 400, `job-run-in-progress` 409, `skipped-capacity` (run outcome; 409 on Run now), plus run and condition reasons `job-timeout`, `interrupted-by-shutdown`, `analyze-run-stalled`, `schema-fingerprint-mismatch`, `check-stale` (display only), defined in [10](10-minimal-api-catalog.md#error-code-registry).

## Notes

- Decision: 2026-12-14 (P1 consolidation). The fold is a shared core helper (`CatalogFingerprint.Fold`, with `RowHash` for packs that hash rows in the gateway) and the pack folds inside `FingerprintAsync`; the drift job compares strings. The health check uses `ISchemaReader.HealthCheckSql`. Each pack chooses its row text, so one engine's value is stable across its own runs.
- Decision: 2026-12-14 (Decision Y11, architect; divergence from the R4 refinement). The "Fingerprint rule" table now says the pack folds and applies the scope matcher inside `FingerprintAsync`, matching the P1 consolidation note above and [13a](13-core-pipeline-contracts.md#schema-read-model-and-catalog-types); "Single instance" cites INV-23.
- Decision: 2026-12-14 (Decision Y14, architect; PR review finding 2). Releasing the `JobGuard` lease when the timeout fired let each later fire start another driver operation while earlier ones were still blocked, so outstanding operations were unbounded during an outage and the stated cap bound did not hold. The lease now stays held until the driver operation returns; the run is still recorded `timed-out` at the timeout and the Quartz thread is freed. No new setting, table or registry code.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). The cheap-query index lists PostgreSQL (reference) and Firebird as the release-1 dialects (Decision Z3), then the roadmap dialects in roadmap order with Oracle set aside. The jobs, fold and comparison are unchanged; in the UI-visible slices (Decision Z4) the jobs, health monitor and drift check ship in U8 on PostgreSQL. No job reads the system mode or the connection environment, so Decision Z2 changes nothing here.
