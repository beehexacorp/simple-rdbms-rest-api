---
id: 2
type: story
title: "Operators edit, enable, disable and run background jobs now"
parent: epic-gw-u8-monitor-connections-and-jobs
covers: ["E08-REQ-02"]
okrs: []
invariants: ["INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [1]
refined: true
hitl: false
risk: medium
---

# Operators edit, enable, disable and run background jobs now

## Description

An operator searches and filters the Background jobs page, changes a job's schedule in the edit drawer, switches a job on or off and runs it now, and the change applies at once without a restart. Concurrent edits and overlapping runs are refused with a clear message.

## Requirements

- **E08-REQ-02 — Search and filter:** WHEN `GET /system/jobs` or `GET /system/job-runs` carries `q` or filters, the gateway shall return only the matching rows.
- **E08-REQ-02 — Update:** WHEN a PUT with a current `If-Match` changes a job, the gateway shall store it and return the new `ETag`.
- **E08-REQ-02 — Enable and disable:** WHEN enable or disable arrives with a current `If-Match`, the gateway shall store the job's new enabled state.
- **E08-REQ-02 — Missing If-Match:** IF a PUT, enable or disable carries no `If-Match`, THEN the gateway shall answer 428.
- **E08-REQ-02 — Stale If-Match:** IF a PUT, enable or disable carries a stale `If-Match`, THEN the gateway shall answer 412.
- **E08-REQ-02 — Invalid schedule:** IF a PUT sets an interval, cron period or cap outside the 12 bounds, THEN the gateway shall answer 400 `invalid-schedule`.
- **E08-REQ-02 — Unknown job:** IF the job key is unknown, THEN the gateway shall answer 404 `job-not-found`.
- **E08-REQ-02 — Edits take effect:** WHEN a PUT, enable or disable succeeds, the gateway shall signal the reconciler so the next run follows the new schedule.
- **E08-REQ-02 — Next run:** The gateway shall report `nextRunAt` from the current trigger and no `nextRunAt` for a disabled job.
- **E08-REQ-02 — Run now guard:** WHEN Run now is requested, the gateway shall acquire the job guard for the target before it triggers the job.
- **E08-REQ-02 — Run now accepted:** WHEN the guard is acquired, the gateway shall answer 202 with the id of a `manual` run, also for a disabled job.
- **E08-REQ-02 — Run in progress:** IF the target is already running, THEN the gateway shall answer 409 `job-run-in-progress`.
- **E08-REQ-02 — Capacity reached:** IF the job's concurrency cap is full, THEN the gateway shall answer 409 `skipped-capacity`.
- **E08-REQ-02 — Connection required:** IF Run now for a per-connection job has no `connectionId`, THEN the gateway shall answer a validation problem.
- **E08-REQ-02 — Secrets:** The gateway shall keep connection secrets out of run messages, responses and logs.
- **E08-REQ-02 — Page controls:** The Background jobs page shall show the search box, advanced filter, enabled switch, failing ×N and a Run now button per row.
- **E08-REQ-02 — Cron preview:** WHEN the operator enters a cron in the edit drawer, the console shall preview its next 3 fire times.
- **E08-REQ-02 — Edit conflict:** IF a save answers 412, THEN the console shall show "changed by someone else — reload".
- **E08-REQ-02 — Run now feedback:** WHEN Run now answers 202, the console shall show a toast with the run id and refetch the runs history.
- **E08-REQ-02 — Run now refused:** IF Run now answers 409, THEN the console shall show "already running" or "capacity reached, try again".

## Invariants & Boundaries

- Binding invariants: INV-19 (no secret exposure), INV-24 (console design)
- Health and job outcomes are advisory display only (Decision J); they never authorize or refuse an operation.
- Must not change: the scheduler, reconciler and caps of story 24.1; job keys are seeded only, the API never creates or deletes them.
- Out of scope: per-connection check overrides and the Checks tab (story 24.3); multi-instance scheduling.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E08-REQ-02 Search and filter | GET `/system/jobs?q=retention`; GET `/system/job-runs` filtered `outcome=failed` | Only `retention-cleanup`; only failed runs | API test |
| E08-REQ-02 Update, Edits take effect, Next run | PUT `retention-cleanup` from cron to interval 60 s with its ETag, then GET | 200 with a new ETag; `nextRunAt` within 60 s; the run starts without restart | API test |
| E08-REQ-02 Missing If-Match, Stale If-Match, Invalid schedule | PUT without `If-Match` / with a stale one / with interval 10 | 428 / 412 / 400 `invalid-schedule` | API test |
| E08-REQ-02 Enable and disable, Missing If-Match | Disable without `If-Match`; then disable with the current one | 428; then 200, `nextRunAt` null | API test |
| E08-REQ-02 Unknown job | GET and PUT `nope` | 404 `job-not-found` | API test |
| E08-REQ-02 Run now guard, Run in progress | POST run on `retention-cleanup` twice quickly with a blocking stub cleanup step | 202 then 409 `job-run-in-progress`; never two runs | API test |
| E08-REQ-02 Capacity reached | Stub global job with cap 1 held by another target's lease, POST run | 409 `skipped-capacity`; no run started | API test |
| E08-REQ-02 Run now accepted | Run now on disabled `retention-cleanup` | 202; `manual` run row; the job stays disabled with no `nextRunAt` | API test |
| E08-REQ-02 Connection required | Run now on `connection-health-check` without `connectionId` | 400 validation problem naming `connectionId` | API test |
| E08-REQ-02 Secrets (INV-19) | Retention run fails on a store error (fault injection) | Run message and response carry the code, no connection string; captured logs carry no secret | Log + response assertion |
| E08-REQ-02 Page controls, Run now feedback | Console: search `retention`, disable `retention-cleanup`, Run now, open history | Only that row; switch off and next run `—`; toast with run id; ✅ `Succeeded` row with duration | Playwright |
| E08-REQ-02 Cron preview | Enter `0 0/5 * * * ?` in the drawer | Next 3 fire times shown 5 min apart | Playwright |
| E08-REQ-02 Edit conflict | Stub the PUT to answer 412 | "changed by someone else — reload" shown | Playwright |
| E08-REQ-02 Run now refused | Stub Run now to answer 409 `job-run-in-progress` / `skipped-capacity` | "already running" / "capacity reached, try again" | Playwright |
| INV-24 | Edit drawer, switch and Run now | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: PUT an interval on `retention-cleanup` with a stale ETag returns 412; Run now on `retention-cleanup` while its run is still running returns 409 `job-run-in-progress`; in the console, disable `retention-cleanup` and see next run become `—`, then Run now and see a ✅ Succeeded row in history.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u8-monitor-connections-and-jobs/epic-gw-u8-monitor-connections-and-jobs.md
- design — [12-background-jobs.md](../../../../arch-data-gateway/detail-design/12-background-jobs.md#management-api-route-group-apiv1-context-system-administration), sections Tables (bounds), Management API, Console
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#background-jobs), section Background jobs
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), System Administration rows and error registry
- research — [background-jobs-r5-1.md](../../../../research-data-gateway/digests/background-jobs-r5-1.md)

## Notes

- Decision: 2026-12-14 (Decision N3 re-slice). Former S0 story 8 (its requirement is now E08-REQ-02). The read-only lists and page moved to story 24.1; this story adds search, filter, editing, the switch and Run now. The Background jobs page replaces the "Arrives in U8 — Background jobs" empty state of story 17.2 (completed by story 24.1).
- Decision: 2026-12-14 (Decision Z4). Old E05 story 7, now story 24.2 of slice U8; visible on its own on the Background jobs page.
- Risk: medium — a wrong edit or Run now can slow or overload checks on customer databases, but every change is reversible from the same page.
