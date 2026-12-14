# Digest r5-1: Coravel scheduling and background health checks

**Answer first.** Coravel 6.0.2 is the latest release and already runs on `net10.0` in the HexaSync gateway. Its scheduler is configured once at startup. It cannot change an interval at runtime, so the data gateway registers one **dispatcher invocable** that runs every 5 s and reads the job tables to decide which work is due. Coravel provides the tick, overlap lock, DI scope and global error hook. The gateway itself provides the schedule, concurrency caps, stagger, backoff and run history. These findings drive [12 Background jobs](../../arch-data-gateway/detail-design/12-background-jobs.md).

Retrieved 2026-12-12.

## Coravel

| # | Source | Finding | Design consequence |
|---|---|---|---|
| C1 | NuGet flat container `https://api.nuget.org/v3-flatcontainer/coravel/index.json` and registration index | Latest version is `6.0.2` (published 2025-01-17), which targets `net6.0` only. There is no newer package | Pin `Coravel 6.0.2`; it runs on .NET 10 through forward compatibility |
| C2 | Local `/config/workspaces/gateway/src/Gateway.Api/Gateway.Api.csproj:4,31` | `net10.0` + `Coravel 6.0.2` in a HexaSync service | .NET 10 compatibility is proven in-house |
| C3 | Local `/config/workspaces/gateway/src/Gateway.Api/Program.cs:545,699-703`; `Schedulers/ReconcileMessageSubscriptionScheduler.cs:32` | Pattern `AddScheduler()`; `UseScheduler(s => s.Schedule<T>().EveryFifteenMinutes().PreventOverlapping(nameof(T)))`; `T : IInvocable` | Reuse the registration pattern and naming for `JobDispatcher` |
| C4 | https://docs.coravel.net/Scheduler/ | Intervals `EverySeconds(n)`, `EveryFiveMinutes()`, `Hourly()`, `DailyAt(h,m)`, `Cron("* * * * *")` with UTC by default; `Zoned(TimeZoneInfo)` (DST caveat); `When(predicate)`; `RunOnceAtStart()` does not change the regular schedule; `PreventOverlapping(key)` ignores a run that is due while the previous run still holds the key; invocables are registered as scoped or transient services; `OnError(Action<Exception>)` is global, and a task that throws does not stop the others. The page documents no runtime add, edit or remove API and does not cover multiple instances | Use only `EverySeconds(5)` + `PreventOverlapping` + `OnError`; cron and zones are evaluated by our dispatcher, not Coravel |
| C5 | `jamesmh/coravel` master `Src/Coravel/Scheduling/Schedule/Interfaces/IScheduler.cs:18-72`; `Scheduler.cs:23,139,152` | `IScheduler` has `Schedule*`, `OnWorker`, `GetSchedules()`. `Scheduler` has `TryUnschedule(uniqueIdentifier)` and a fixed 1,440-minute (24 h) overlap-lock timeout. There is no method to change an interval. The 6.0.2 build may not include `TryUnschedule` (unverified) | **Runtime schedule changes are not supported.** Changes from the definitions table take effect on the dispatcher's next tick without restart |
| C6 | `Src/Coravel/Scheduling/Schedule/Mutex/InMemoryMutex.cs` | `IMutex` default is an in-process dictionary lock with expiry | Overlap prevention works only inside one process, which matches the single-instance deployment (INV-23, former NFR-10) |
| C7 | `Src/Coravel/Scheduling/HostedService/SchedulerHost.cs:19,47,84-86` | A 1 s `Timer` catches up missed ticks. `StopAsync` disables firing and waits for running tasks | Each job honours the host `CancellationToken`. On shutdown, open runs are written `cancelled/interrupted-by-shutdown` |
| C8 | Coravel Queue (docs.coravel.net/Queuing) — not re-fetched; known in-memory, unbounded queue | Queued work is lost on restart and has no per-key cap | Not used. The dispatcher uses its own bounded `SemaphoreSlim` per job |

## Local reuse

| Repo | Finding | Use |
|---|---|---|
| `gateway` | Coravel pattern (C2, C3) | Superseded by decision K (see addendum) |
| `hexasync.libraries/src/hexasync.workflows/Background/TempFileSweepBackgroundService.cs:63,94,111` | `BackgroundService` sweep with `Task.Delay` and a distributed lock `TryAcquireAsync(TimeSpan.Zero)` | Retention-sweep shape; no distributed lock needed (single instance) |
| `core.api` (Hangfire 1.8.23 + Quartz 3.18.1), `worker-vnext` (Quartz 3.18.1), `profiles.api` (Quartz 3.9.0) | Heavier persistent schedulers | Persistent stores not adopted; RAMJobStore pattern adopted by decision K (Q8, Q9) |
| `dashboard-v2/src/features/filter-jobs`, `features/profile-schedule` | Job filter model/UI and schedule API slice | Pattern for the console `job-list` filter and schedule form |

No local repository has a job-definitions table or a job-management UI. The tables in 12 are new.

## Health-check scheduling practice (brief)

| Source | Practice | Adopted as |
|---|---|---|
| Airbyte schema change management (digest r4-1 #3) | Schema checks run at most every 15 min (Cloud) or 24 h (self-managed) | Drift default 60 min, which is cheap and bounded |
| Grafana data-source health (r4-1 #5) | Checks run on demand; Unknown is the zero value | Manual **Run now**; missing or stale data → Unknown |
| Azure Resource Health (r4-1 #6) | Unknown after no data for more than 10 min | `check-stale` when `lastCheckedAt` is more than 2× the interval old |
| Common SRE practice (Kubernetes probe `periodSeconds`/`timeoutSeconds`/`failureThreshold`; AWS "exponential backoff and jitter") — general knowledge, not re-fetched | Per-target offset, random jitter, capped exponential backoff, small concurrency caps | Hash-based stagger + ±10 % jitter; backoff ×2 up to a cap; `maxConcurrency` per job |

Not verified: whether 6.0.2 ships `TryUnschedule` (the design does not depend on it), and Fivetran's internal check cadence.

## Verification 2026-12-12

- NuGet flat container (`api.nuget.org/v3-flatcontainer/coravel/index.json`) lists 6.0.2 as the latest version; registration shows 6.0.0 (2024-09-26), 6.0.1 (2024-12-19), 6.0.2 (2025-01-17), all targeting only `net6.0`.
- Probe: a `net10.0` web app (SDK 10.0.201) referencing Coravel 6.0.2 with `AddScheduler` + `EverySecond().PreventOverlapping(...)` built and ran 4 ticks in 3.5 s (exit 0). The net6.0 assembly loads on .NET 10 via forward compatibility. Status: verified.

## Addendum: decision K (Quartz.NET 4.10.0, RAMJobStore)

User decision 2026-12-12 supersedes the Coravel choice above. The Coravel findings (C1–C8) remain as history; C5 (no runtime reschedule) is one reason for the change.

| # | Source | Fact | Design use |
|---|---|---|---|
| Q1 | NuGet `quartz` 4.10.0 (checked 2026-12-12) | Targets `net10.0` among others | Stack row; no forward-compat probe needed |
| Q2 | https://www.quartz-scheduler.net/documentation/quartz-4.x/tutorial/job-stores.html | `RAMJobStore` keeps all jobs and triggers in memory; they are lost on shutdown; no database configuration | Our tables are the source of truth; reconcile on start |
| Q3 | Same page, ADO.NET JobStore | Requires the `QRTZ_*` tables created from per-database SQL scripts shipped with Quartz | Rejected: hand-run DDL outside EF migrations, several store providers |
| Q4 | https://www.quartz-scheduler.net/documentation/quartz-4.x/tutorial/more-about-triggers.html and `IScheduler` API (`ScheduleJob`, `RescheduleJob`, `PauseJob`, `UnscheduleJob`, `DeleteJob`, `TriggerJob`, `Standby`) | Schedules can be changed at runtime | Reconciler and Run now |
| Q5 | Same tutorial, misfire instructions | Simple triggers: `FireNow`, `NextWithRemainingCount`…; cron triggers: `FireAndProceed`, `DoNothing`; default threshold 60 s | Per-job `misfire_policy` |
| Q6 | https://www.quartz-scheduler.net/documentation/quartz-4.x/tutorial/more-about-jobs.html | `[DisallowConcurrentExecution]` prevents concurrent runs of one job key | Overlap control |
| Q7 | https://www.quartz-scheduler.net/documentation/quartz-4.x/packages/microsoft-di-integration.html and hosted-services-integration.html | `AddQuartz` with the MS DI job factory (scoped resolution per fire); `AddQuartzHostedService(o => o.WaitForJobsToComplete = true)` for graceful shutdown | Job DI and shutdown |
| Q8 | `/config/workspaces/worker-vnext/src/Worker.Engine/Cron/CronSourceService.cs:66-109, 141-164`; `CronRegistration.cs` | Reconcile loop keeps a RAMJobStore in sync via `ScheduleJob`/`RescheduleJob`/`DeleteJob`; cross-restart catch-up from `last_fired_at` → `TriggerJob` | Direct precedent for `JobScheduleReconciler` |
| Q9 | `/config/workspaces/core.api/hexasync.api/Quartz/QuartzExtensions.cs:25` | `quartz.jobStore.type = Quartz.Simpl.RAMJobStore, Quartz` | In-memory store already used in HexaSync |
| Q10 | NuGet `AppAny.Quartz.EntityFrameworkCore.Migrations` 0.6.3 | Community package that maps `QRTZ_*` into EF | Rejected (community, still adds Quartz tables) |

Not re-fetched in this pass: the exact doc URLs above are cited from the Quartz 4.x documentation structure; re-check the anchors when implementing.

## Quartz probe 2026-12-12 (verified)

- net10.0 console (SDK 10.0.201), Quartz + Quartz.Extensions.Hosting 4.10.0, `AddQuartz(q => q.UseInMemoryStore())` (RAMJobStore, no tables).
- Job on a 2 s simple trigger fired 2 times in 2.5 s; after `RescheduleJob` to 250 ms it fired 7 times in 1.6 s; `Shutdown(true)` waited for jobs. Runtime reschedule without restart: verified.
- API differences from the 3.x used in worker-vnext (`Worker.Engine.csproj:18`, Quartz 3.18.1): `IJob.Execute(IJobExecutionContext, CancellationToken)` returns `ValueTask`; `StdSchedulerFactory` is gone (use DI `ISchedulerFactory`). Worker-vnext citations are pattern references only; code must target the 4.x API.

## Quartz shutdown probe 2026-12-12 (verified)

- `Shutdown(true)` waits for running jobs but does not cancel their token: 5 s job → 4,587 ms, token not cancelled.
- `IScheduler.Interrupt(JobKey)` then `Shutdown(true)` → token cancelled, 34 ms.
- Quartz 4.10 `IScheduler` exposes `Interrupt(JobKey)`, `InterruptFireInstance(string)`, `Shutdown(bool)`; no `GetCurrentlyExecutingJobs`.
