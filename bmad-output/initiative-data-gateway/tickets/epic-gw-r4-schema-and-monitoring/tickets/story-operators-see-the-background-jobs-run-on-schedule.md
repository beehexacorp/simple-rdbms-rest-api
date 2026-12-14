---
id: 6
type: story
title: "Operators see the background jobs run on schedule"
parent: "epic-gw-r4-schema-and-monitoring"
covers: ["REQ-07"]
okrs: []
invariants: ["INV-21", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: ["2.1", "2.4"]
refined: true
hitl: false
risk: high
---

# Operators see the background jobs run on schedule

## Description

An operator opens the Background jobs page and sees the four seeded jobs, their schedules, last and next runs, and the run history of `retention-cleanup` as it runs on schedule. The gateway runs jobs only after the system store is ready, within caps and timeouts, and applies stored schedule changes without a restart.

## Requirements

- **REQ-07 — Seed:** WHEN the `R4_BackgroundJobs` migration runs, the gateway shall seed the four jobs of the 12 job catalog with their default values.
- **REQ-07 — Registered types only:** The reconciler shall schedule only job definitions whose job type is registered in the running build.
- **REQ-07 — Scheduler:** The gateway shall execute jobs with Quartz.NET 4.10.0 and `RAMJobStore` only.
- **REQ-07 — Scope per fire:** The gateway shall resolve each job from a new dependency-injection scope on every fire.
- **REQ-07 — Store-ready gate:** WHILE no system store is usable, the gateway shall keep the scheduler stopped.
- **REQ-07 — Start:** WHEN the store-ready event fires, the gateway shall start the scheduler and reconcile the stored definitions.
- **REQ-07 — No Quartz tables:** The gateway shall create no `QRTZ_*` table and run no Quartz SQL script.
- **REQ-07 — Reconcile signals:** WHEN a change signal arrives, the reconciler shall read the stored definitions and apply the differences without a restart.
- **REQ-07 — Reconcile tick:** The reconciler shall also read and apply the stored definitions every 60 s.
- **REQ-07 — Diff by hash:** The reconciler shall compare the stored parameter hash, not trigger times, to decide whether to schedule, reschedule or delete.
- **REQ-07 — Disabled:** WHEN a definition is disabled, the reconciler shall unschedule its job so it has no trigger.
- **REQ-07 — Manual triggers:** The reconciler shall leave manual one-shot triggers out of its diff.
- **REQ-07 — Per-target identity:** The gateway shall create one job detail per job key and connection for per-connection jobs.
- **REQ-07 — No overlap:** The gateway shall never run the same job target twice at once.
- **REQ-07 — Cap:** IF a job's `max_concurrency` is full when a fire starts, THEN the gateway shall record the fire as `skipped-capacity` without waiting.
- **REQ-07 — Timeout:** IF a run exceeds its `timeout_seconds`, THEN the gateway shall cancel it with outcome `timed-out` and code `job-timeout`.
- **REQ-07 — Lease until return:** WHILE a timed-out run's target operation has not returned, the gateway shall keep that run's concurrency lease and its target's running mark (Decision Y14).
- **REQ-07 — Cron:** IF a cron is not a 6–7 field Quartz expression or fires under 60 s apart, THEN the schedule validator shall reject it with `invalid-schedule`.
- **REQ-07 — Stagger:** The gateway shall offset each per-connection target by a deterministic hash of job key and connection modulo `stagger_seconds`, plus ±`jitter_percent`.
- **REQ-07 — Backoff:** WHEN a target fails consecutively, the gateway shall multiply its interval by the backoff factor per failure, up to `maxSeconds`.
- **REQ-07 — Restart close:** WHEN the gateway starts, the gateway shall close runs left `running` as `cancelled/interrupted-by-restart`.
- **REQ-07 — Restart schedule:** WHEN the gateway starts, the gateway shall schedule each target at the later of last run plus interval and now plus its stagger offset.
- **REQ-07 — Shutdown interrupt:** WHEN the host stops, the gateway shall interrupt every running job before it shuts the scheduler down.
- **REQ-07 — Shutdown runs:** WHEN the host stops, the gateway shall mark open runs `cancelled/interrupted-by-shutdown`.
- **REQ-07 — Shutdown timeout:** The gateway shall set the host shutdown timeout to at least the longest job timeout plus 5 s.
- **REQ-07 — Store outage:** IF the system store is unavailable, THEN the reconciler shall skip that iteration and retry on the next tick.
- **REQ-07 — Job without store:** IF a job cannot write its run, THEN the job shall log the failure and end without writing a condition.
- **REQ-07 — Busy store:** IF a store write gets `SQLITE_BUSY`, THEN the gateway shall retry the write with backoff.
- **REQ-07 — Retention:** WHEN `retention-cleanup` runs, the gateway shall delete job runs older than 14 days in batches of at most 500 rows per transaction.
- **REQ-07 — List jobs:** WHEN `GET /api/v1/system/jobs` is called, the gateway shall list the job definitions with `lastRun` and `nextRunAt` under the list contract.
- **REQ-07 — List runs:** WHEN `GET /api/v1/system/job-runs` is called, the gateway shall list job runs under the list contract, newest first.
- **REQ-07 — Jobs page:** WHEN an operator opens the Background jobs page, the console shall show each job's scope, schedule text, enabled state, last run and next run.
- **REQ-07 — Runs history:** WHEN the operator opens a job's runs history, the console shall list its runs with icon-and-text outcome badges.

## Invariants & Boundaries

- Binding invariants: INV-21 (background load bound), INV-24 (console design)
- Health and job outcomes are advisory display only (decisions J, K); no job outcome authorizes or refuses an operation.
- Must not change: the R2 startup sequence and store-ready event; the stale migration-lock recovery (E02 story 1 owns it).
- Out of scope: editing, enabling, disabling and Run now (story 7); multi-instance scheduling (store lease); hot store switching (restart-only, Decision L).
- Handoff: story 7 adds the management API that writes the change signals; stories 8 and 9 register the health-check, drift and reaper job types and the analyze-run and snapshot retention rules.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-07 Seed, Registered types only | Fresh SQLite store | Four job rows with the 12 catalog defaults (`retention-cleanup` cron `0 0 3 * * ?`); only `retention-cleanup` has a Quartz trigger and a `nextRunAt` | Integration (SQLite) |
| REQ-07 Registered types only | Definition row for an unregistered job type | Not scheduled; no trigger in Quartz | Integration |
| REQ-07 Store-ready gate | Gateway started with no usable store (store connection unreadable) | `IScheduler.IsStarted == false`; no job runs; setup routes answer | Integration |
| REQ-07 Start | Store-ready fires | Scheduler started; reconcile ran once | Integration |
| REQ-07 Scheduler, No Quartz tables | Fresh migration on SQLite (PostgreSQL and SQL Server stores in the [Real-DB claims list](../../epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md)) | `rdbms_job_definitions`, `rdbms_job_overrides`, `rdbms_job_runs` exist; no table named `QRTZ_%` | Integration (schema query) |
| REQ-07 Reconcile signals, Diff by hash | Edit `retention-cleanup` in the store from its cron to interval 60 s, then write a reconciler signal | Trigger rescheduled (`GetTrigger` shows 60 s); next run ~60 s later; no restart | Integration |
| REQ-07 Reconcile tick | Same store edit with no signal | Change applied by the 60 s tick | Integration + fake clock |
| REQ-07 Disabled | Set `retention-cleanup` disabled in the store, then signal | `CheckExists(jobKey)` false (unscheduled, not paused); `nextRunAt` null | Integration |
| REQ-07 Manual triggers | A manual one-shot trigger exists during a reconcile | The trigger is kept and fires once | Integration |
| REQ-07 Per-target identity, No overlap | Stub per-connection job, 3 connections, one blocking run | 3 job details keyed `{jobKey}:{connectionId}`; the blocked target never starts a second run | Unit |
| REQ-07 Cap (INV-21) | Stub job with `max_concurrency` 2, 5 targets due, blocking stub | At most 2 running; 3 rows `skipped-capacity`; no fire waits | Unit |
| REQ-07 Timeout (INV-21) | Stub job sleeps beyond its timeout | Run `timed-out` / `job-timeout`; slot released | Unit |
| REQ-07 Lease until return (INV-21) | Stub per-connection job with `max_concurrency` 2 whose target operation ignores cancellation and blocks; 4 targets due on every fire; then the blocked operations return | After the timeouts: 2 runs `timed-out`, every later fire `skipped-capacity` while the 2 operations stay blocked (never more than 2 outstanding operations); a fire of a blocked target is `skipped-capacity`; after the operations return, the next fires run | Unit + fake clock |
| REQ-07 Cron | `0 * * * * ?` / `*/30 * * * * ?` / `0 0 3 * *` (5 fields) | Accepted / `invalid-schedule` / `invalid-schedule` | Unit |
| REQ-07 Stagger | Stub per-connection job, 20 connections, stagger 60 s | Same offset per target on every restart; start times spread over the window ±10 % | Unit + fake clock |
| REQ-07 Backoff (INV-21) | 3 consecutive failures, interval 300 s, factor 2 | Next due 2,400 s after the last start (capped at `maxSeconds`) | Unit |
| REQ-07 Restart close, Restart schedule | Kill the process with an open run, restart | Run becomes `cancelled/interrupted-by-restart`; next fire = max(last run + interval, now + offset); no burst of fires | Integration + fake clock |
| REQ-07 Shutdown interrupt, Shutdown runs, Shutdown timeout | Stop the host while a stub job runs | `Interrupt` called before `Shutdown`; job token cancelled; run `cancelled/interrupted-by-shutdown`; `HostOptions.ShutdownTimeout` ≥ longest timeout + 5 s; host exits within it | Integration |
| REQ-07 Store outage, Job without store | Make the store unavailable while jobs run | No exception escapes; `/healthz` answers; no run or condition written; the loop logs and retries; jobs resume when the store returns | Integration (SQLite store behind a fault-injecting connection) |
| REQ-07 Busy store | A run write gets `SQLITE_BUSY` twice, then succeeds | Write retried with backoff; run stored once | Unit (fault-injecting connection) |
| REQ-07 Scope per fire | Two fires of one stub job | Each fire gets a new DI scope (different scoped instance) | Unit |
| REQ-07 Retention | Seed 1,200 job runs aged 15 d and 10 aged 1 d, run `retention-cleanup` | Old runs deleted in 3 transactions of ≤ 500; recent kept | Integration |
| REQ-07 List jobs, List runs | GET `/system/jobs`; GET `/system/job-runs` after 3 retention runs | 4 jobs with `lastRun` and `nextRunAt`; 3 runs newest first | API test |
| REQ-07 Jobs page, Runs history | Open the Background jobs page after a retention run | 4 rows with scope, schedule text, enabled state, last run with ✅ `Succeeded` badge and next run; three jobs show next run `—`; history lists the run with duration | Playwright |
| INV-24 | Background jobs page | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: Before store-ready the scheduler is not started; after migration the store has the job tables and no `QRTZ_*` table, and the Background jobs page lists four jobs with only `retention-cleanup` scheduled; editing `retention-cleanup` in the store to a 60 s interval and signalling the reconciler reschedules it without a restart, and its runs appear in the page's history.

## References

- parent — [epic-gw-r4-schema-and-monitoring](../epic-gw-r4-schema-and-monitoring.md), section Requirements
- design — [12-background-jobs.md](../../../../arch-data-gateway/detail-design/12-background-jobs.md#runtime-decision-k-quartznet-4100-ramjobstore), sections Job catalog, Tables, Runtime, Console
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#startup-sequence), section Startup sequence (store-ready)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#background-jobs), section Background jobs
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity), job and job-run rows
- research — [background-jobs-r5-1.md](../../../../research-data-gateway/digests/background-jobs-r5-1.md)
- related — [E02 story 1](../../epic-gw-r2-system-store/tickets/story-start-with-zero-config.md) (store-ready event)

## Notes

- Decision: 2026-12-12 Decision L applied: app-owned job management, per-target job detail, non-blocking cap with `skipped-capacity`, single reconcile loop, start-time rule instead of catch-up, Quartz cron, restart-only store switch; spike SP-2 is closed (12).
- Decision: 2026-12-14 (Decision N3 re-slice). Former S0 story 7 (REQ-12 → REQ-07); tables in migration `R4_BackgroundJobs`, which seeds all four jobs. The read-only job and run lists and the read-only Background jobs page moved here from story 7 so the story has a user-visible outcome; acceptance changes schedules through a store edit plus a reconciler signal, because the jobs PUT API is story 7. The stale migration-lock clause was removed (E02 story 1 owns it).
- Risk: high — a scheduler fault can overload customer databases, flood the system store or hang shutdown, and every monitoring story depends on this engine.
- Extra check: a 24 h fake-clock soak with a stub per-connection job over 100 connections plus `retention-cleanup`: no fire missed or doubled, concurrency never above the cap, run rows only for expected fires, and shutdown still completes within its timeout at the end.
- Decision: 2026-12-14 (Decision Y14, architect; PR review finding 2). A timed-out run keeps its `JobGuard` lease until its driver operation returns, so blocked operations of one job key never exceed `max_concurrency` during an outage (REQ-07 Lease until return; [12 runtime](../../../../arch-data-gateway/detail-design/12-background-jobs.md#runtime-decision-k-quartznet-4100-ramjobstore)).
