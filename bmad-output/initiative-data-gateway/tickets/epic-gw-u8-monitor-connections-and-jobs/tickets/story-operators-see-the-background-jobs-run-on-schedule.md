---
id: 1
type: story
title: "Operators see the background jobs run on schedule"
parent: epic-gw-u8-monitor-connections-and-jobs
covers: ["E08-REQ-01"]
okrs: []
invariants: ["INV-21", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: ["18.1", "18.4", "20.1"]
refined: true
hitl: false
risk: high
---

# Operators see the background jobs run on schedule

## Description

An operator opens the Background jobs page and sees the four seeded jobs, their schedules, last and next runs, and the run history of `retention-cleanup` as it runs on schedule. The gateway runs jobs only after the system store is ready, within caps and timeouts, and applies stored schedule changes without a restart.

## Requirements

- **E08-REQ-01 — Seed:** WHEN the `R4_BackgroundJobs` migration runs, the gateway shall seed the four jobs of the 12 job catalog with their default values.
- **E08-REQ-01 — Registered types only:** The reconciler shall schedule only job definitions whose job type is registered in the running build.
- **E08-REQ-01 — Scheduler:** The gateway shall execute jobs with Quartz.NET 4.10.0 and `RAMJobStore` only.
- **E08-REQ-01 — Scope per fire:** The gateway shall resolve each job from a new dependency-injection scope on every fire.
- **E08-REQ-01 — Store-ready gate:** WHILE no system store is usable, the gateway shall keep the scheduler stopped.
- **E08-REQ-01 — Start:** WHEN the store-ready event fires, the gateway shall start the scheduler and reconcile the stored definitions.
- **E08-REQ-01 — No Quartz tables:** The gateway shall create no `QRTZ_*` table and run no Quartz SQL script.
- **E08-REQ-01 — Reconcile signals:** WHEN a change signal arrives, the reconciler shall read the stored definitions and apply the differences without a restart.
- **E08-REQ-01 — Reconcile tick:** The reconciler shall also read and apply the stored definitions every 60 s.
- **E08-REQ-01 — Diff by hash:** The reconciler shall compare the stored parameter hash, not trigger times, to decide whether to schedule, reschedule or delete.
- **E08-REQ-01 — Disabled:** WHEN a definition is disabled, the reconciler shall unschedule its job so it has no trigger.
- **E08-REQ-01 — Manual triggers:** The reconciler shall leave manual one-shot triggers out of its diff.
- **E08-REQ-01 — Per-target identity:** The gateway shall create one job detail per job key and connection for per-connection jobs.
- **E08-REQ-01 — No overlap:** The gateway shall never run the same job target twice at once.
- **E08-REQ-01 — Cap:** IF a job's `max_concurrency` is full when a fire starts, THEN the gateway shall record the fire as `skipped-capacity` without waiting.
- **E08-REQ-01 — Timeout:** IF a run exceeds its `timeout_seconds`, THEN the gateway shall cancel it with outcome `timed-out` and code `job-timeout`.
- **E08-REQ-01 — Lease until return:** WHILE a timed-out run's target operation has not returned, the gateway shall keep that run's concurrency lease and its target's running mark (Decision Y14).
- **E08-REQ-01 — Cron:** IF a cron is not a 6–7 field Quartz expression or fires under 60 s apart, THEN the schedule validator shall reject it with `invalid-schedule`.
- **E08-REQ-01 — Stagger:** The gateway shall offset each per-connection target by a deterministic hash of job key and connection modulo `stagger_seconds`, plus ±`jitter_percent`.
- **E08-REQ-01 — Backoff:** WHEN a target fails consecutively, the gateway shall multiply its interval by the backoff factor per failure, up to `maxSeconds`.
- **E08-REQ-01 — Restart close:** WHEN the gateway starts, the gateway shall close runs left `running` as `cancelled/interrupted-by-restart`.
- **E08-REQ-01 — Restart schedule:** WHEN the gateway starts, the gateway shall schedule each target at the later of last run plus interval and now plus its stagger offset.
- **E08-REQ-01 — Shutdown interrupt:** WHEN the host stops, the gateway shall interrupt every running job before it shuts the scheduler down.
- **E08-REQ-01 — Shutdown runs:** WHEN the host stops, the gateway shall mark open runs `cancelled/interrupted-by-shutdown`.
- **E08-REQ-01 — Shutdown timeout:** The gateway shall set the host shutdown timeout to at least the longest job timeout plus 5 s.
- **E08-REQ-01 — Store outage:** IF the system store is unavailable, THEN the reconciler shall skip that iteration and retry on the next tick.
- **E08-REQ-01 — Job without store:** IF a job cannot write its run, THEN the job shall log the failure and end without writing a condition.
- **E08-REQ-01 — Busy store:** IF a store write gets `SQLITE_BUSY`, THEN the gateway shall retry the write with backoff.
- **E08-REQ-01 — Retention:** WHEN `retention-cleanup` runs, the gateway shall delete job runs older than 14 days in batches of at most 500 rows per transaction.
- **E08-REQ-01 — List jobs:** WHEN `GET /api/v1/system/jobs` is called, the gateway shall list the job definitions with `lastRun` and `nextRunAt` under the list contract.
- **E08-REQ-01 — List runs:** WHEN `GET /api/v1/system/job-runs` is called, the gateway shall list job runs under the list contract, newest first.
- **E08-REQ-01 — Jobs page:** WHEN an operator opens the Background jobs page, the console shall show each job's scope, schedule text, enabled state, last run and next run.
- **E08-REQ-01 — Runs history:** WHEN the operator opens a job's runs history, the console shall list its runs with icon-and-text outcome badges.

## Invariants & Boundaries

- Binding invariants: INV-21 (background load bound), INV-24 (console design)
- Health and job outcomes are advisory display only (decisions J, K); no job outcome authorizes or refuses an operation.
- Must not change: the U2 startup sequence and store-ready event; the stale migration-lock recovery (story 18.1 owns it).
- Out of scope: editing, enabling, disabling and Run now (story 24.2); multi-instance scheduling (store lease); hot store switching (restart-only, Decision L).
- Handoff: story 24.2 adds the management API that writes the change signals; stories 24.3 and 24.4 register the health-check, drift and reaper job types and the analyze-run and snapshot retention rules.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E08-REQ-01 Seed, Registered types only | Fresh SQLite store | Four job rows with the 12 catalog defaults (`retention-cleanup` cron `0 0 3 * * ?`); only `retention-cleanup` has a Quartz trigger and a `nextRunAt` | Integration (SQLite) |
| E08-REQ-01 Registered types only | Definition row for an unregistered job type | Not scheduled; no trigger in Quartz | Integration |
| E08-REQ-01 Store-ready gate | Gateway started with no usable store (store connection unreadable) | `IScheduler.IsStarted == false`; no job runs; setup routes answer | Integration |
| E08-REQ-01 Start | Store-ready fires | Scheduler started; reconcile ran once | Integration |
| E08-REQ-01 Scheduler, No Quartz tables | Fresh migration on SQLite (PostgreSQL and SQL Server stores in the [Real-DB claims list](../../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md)) | `rdbms_job_definitions`, `rdbms_job_overrides`, `rdbms_job_runs` exist; no table named `QRTZ_%` | Integration (schema query) |
| E08-REQ-01 Reconcile signals, Diff by hash | Edit `retention-cleanup` in the store from its cron to interval 60 s, then write a reconciler signal | Trigger rescheduled (`GetTrigger` shows 60 s); next run ~60 s later; no restart | Integration |
| E08-REQ-01 Reconcile tick | Same store edit with no signal | Change applied by the 60 s tick | Integration + fake clock |
| E08-REQ-01 Disabled | Set `retention-cleanup` disabled in the store, then signal | `CheckExists(jobKey)` false (unscheduled, not paused); `nextRunAt` null | Integration |
| E08-REQ-01 Manual triggers | A manual one-shot trigger exists during a reconcile | The trigger is kept and fires once | Integration |
| E08-REQ-01 Per-target identity, No overlap | Stub per-connection job, 3 connections, one blocking run | 3 job details keyed `{jobKey}:{connectionId}`; the blocked target never starts a second run | Unit |
| E08-REQ-01 Cap (INV-21) | Stub job with `max_concurrency` 2, 5 targets due, blocking stub | At most 2 running; 3 rows `skipped-capacity`; no fire waits | Unit |
| E08-REQ-01 Timeout (INV-21) | Stub job sleeps beyond its timeout | Run `timed-out` / `job-timeout`; slot released | Unit |
| E08-REQ-01 Lease until return (INV-21) | Stub per-connection job with `max_concurrency` 2 whose target operation ignores cancellation and blocks; 4 targets due on every fire; then the blocked operations return | After the timeouts: 2 runs `timed-out`, every later fire `skipped-capacity` while the 2 operations stay blocked (never more than 2 outstanding operations); a fire of a blocked target is `skipped-capacity`; after the operations return, the next fires run | Unit + fake clock |
| E08-REQ-01 Cron | `0 * * * * ?` / `*/30 * * * * ?` / `0 0 3 * *` (5 fields) | Accepted / `invalid-schedule` / `invalid-schedule` | Unit |
| E08-REQ-01 Stagger | Stub per-connection job, 20 connections, stagger 60 s | Same offset per target on every restart; start times spread over the window ±10 % | Unit + fake clock |
| E08-REQ-01 Backoff (INV-21) | 3 consecutive failures, interval 300 s, factor 2 | Next due 2,400 s after the last start (capped at `maxSeconds`) | Unit |
| E08-REQ-01 Restart close, Restart schedule | Kill the process with an open run, restart | Run becomes `cancelled/interrupted-by-restart`; next fire = max(last run + interval, now + offset); no burst of fires | Integration + fake clock |
| E08-REQ-01 Shutdown interrupt, Shutdown runs, Shutdown timeout | Stop the host while a stub job runs | `Interrupt` called before `Shutdown`; job token cancelled; run `cancelled/interrupted-by-shutdown`; `HostOptions.ShutdownTimeout` ≥ longest timeout + 5 s; host exits within it | Integration |
| E08-REQ-01 Store outage, Job without store | Make the store unavailable while jobs run | No exception escapes; `/healthz` answers; no run or condition written; the loop logs and retries; jobs resume when the store returns | Integration (SQLite store behind a fault-injecting connection) |
| E08-REQ-01 Busy store | A run write gets `SQLITE_BUSY` twice, then succeeds | Write retried with backoff; run stored once | Unit (fault-injecting connection) |
| E08-REQ-01 Scope per fire | Two fires of one stub job | Each fire gets a new DI scope (different scoped instance) | Unit |
| E08-REQ-01 Retention | Seed 1,200 job runs aged 15 d and 10 aged 1 d, run `retention-cleanup` | Old runs deleted in 3 transactions of ≤ 500; recent kept | Integration |
| E08-REQ-01 List jobs, List runs | GET `/system/jobs`; GET `/system/job-runs` after 3 retention runs | 4 jobs with `lastRun` and `nextRunAt`; 3 runs newest first | API test |
| E08-REQ-01 Jobs page, Runs history | Open the Background jobs page after a retention run | 4 rows with scope, schedule text, enabled state, last run with ✅ `Succeeded` badge and next run; three jobs show next run `—`; history lists the run with duration | Playwright |
| INV-24 | Background jobs page | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: Before store-ready the scheduler is not started; after migration the store has the job tables and no `QRTZ_*` table, and the Background jobs page lists four jobs with only `retention-cleanup` scheduled; editing `retention-cleanup` in the store to a 60 s interval and signalling the reconciler reschedules it without a restart, and its runs appear in the page's history.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u8-monitor-connections-and-jobs/epic-gw-u8-monitor-connections-and-jobs.md
- design — [12-background-jobs.md](../../../../arch-data-gateway/detail-design/12-background-jobs.md#runtime-decision-k-quartznet-4100-ramjobstore), sections Job catalog, Tables, Runtime, Console
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#startup-sequence), section Startup sequence (store-ready)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#background-jobs), section Background jobs
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity), job and job-run rows
- research — [background-jobs-r5-1.md](../../../../research-data-gateway/digests/background-jobs-r5-1.md)
- related — [story 18.1](../../epic-gw-u2-system-store-and-settings/tickets/story-start-with-zero-config.md) (store-ready event)

## Notes

- Decision: 2026-12-12 Decision L applied: app-owned job management, per-target job detail, non-blocking cap with `skipped-capacity`, single reconcile loop, start-time rule instead of catch-up, Quartz cron, restart-only store switch; spike SP-2 is closed (12).
- Decision: 2026-12-14 (Decision N3 re-slice). Former S0 story 7 (its requirement is now E08-REQ-01); tables in migration `R4_BackgroundJobs`, which seeds all four jobs. The read-only job and run lists and the read-only Background jobs page moved here from story 24.2 so the story has a user-visible outcome; acceptance changes schedules through a store edit plus a reconciler signal, because the jobs PUT API is story 24.2. The stale migration-lock clause was removed (story 18.1 owns it).
- Decision: 2026-12-14 (Decision Z4). Old E05 story 6, now story 24.1 of slice U8; visible on its own through the read-only Background jobs page.
- Risk: high — a scheduler fault can overload customer databases, flood the system store or hang shutdown, and every monitoring story depends on this engine.
- Extra check: a 24 h fake-clock soak with a stub per-connection job over 100 connections plus `retention-cleanup`: no fire missed or doubled, concurrency never above the cap, run rows only for expected fires, and shutdown still completes within its timeout at the end.
- Decision: 2026-12-14 (Decision Y14, architect; PR review finding 2). A timed-out run keeps its `JobGuard` lease until its driver operation returns, so blocked operations of one job key never exceed `max_concurrency` during an outage (E08-REQ-01 Lease until return; [12 runtime](../../../../arch-data-gateway/detail-design/12-background-jobs.md#runtime-decision-k-quartznet-4100-ramjobstore)).
