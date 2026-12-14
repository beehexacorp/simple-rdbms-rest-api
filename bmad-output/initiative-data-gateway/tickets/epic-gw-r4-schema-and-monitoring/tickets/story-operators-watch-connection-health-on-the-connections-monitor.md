---
id: 8
type: story
title: "Operators watch connection health on the Connections monitor"
parent: "epic-gw-r4-schema-and-monitoring"
covers: ["REQ-09"]
okrs: []
invariants: ["INV-17", "INV-19", "INV-21", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [4, 7, "3.1", "4.4", "4.5", "4.6"]
refined: true
hitl: false
risk: medium
---

# Operators watch connection health on the Connections monitor

## Description

An operator reads each connection's health, its first problem and the recommended action on the Connections monitor, kept current by a background reachability check. On the connection's Checks tab the operator slows, disables or runs that check now for one database.

## Requirements

- **REQ-09 — Health badge:** WHEN the operator opens the Connections list, the console shall show each row's derived health badge.
- **REQ-09 — Problem:** The console shall show each row's first non-`true` condition with its reason.
- **REQ-09 — Condition badges:** The console shall show the five condition badges with message, `lastTransitionAt` and `lastCheckedAt`.
- **REQ-09 — Recommended action:** The console shall show the recommended action of the first non-`true` condition from the 08 reason table.
- **REQ-09 — Health filter:** WHEN the operator picks a health chip, the console shall list only connections with that health.
- **REQ-09 — Health precedence:** The gateway shall derive health with the precedence failing, then degraded, then unknown, then healthy.
- **REQ-09 — Job per connection:** WHEN a connection is created, the reconciler shall add its `connection-health-check` job detail.
- **REQ-09 — Job removal:** WHEN a connection is deleted, the reconciler shall remove its `connection-health-check` job detail.
- **REQ-09 — Check:** WHEN the check fires, the job shall open the connection with a 10 s connect timeout and run the pack's `HealthCheckSql`.
- **REQ-09 — Reachable:** WHEN a check ends, the job shall write `Reachable` true, or false with the connect code.
- **REQ-09 — Timestamps:** The job shall write `lastCheckedAt` on every run and `lastTransitionAt` only when the value changes.
- **REQ-09 — Last connected:** WHEN a check succeeds, the job shall set `last_connected_at`.
- **REQ-09 — Pool retry:** IF the open fails with a connect-category code, THEN the job shall clear the driver pool and retry once before writing `Reachable=false`.
- **REQ-09 — Cap:** IF more than `max_concurrency` targets are due at once, THEN the gateway shall record the extra fires as `skipped-capacity`.
- **REQ-09 — Credentials:** IF the connection string cannot be decrypted, THEN the job shall set `CredentialsReadable=false/credentials-unreadable`.
- **REQ-09 — Credentials backoff:** IF the decrypt fails, THEN the job shall back off like any other failure.
- **REQ-09 — Newer result wins:** IF a check started before the condition's `last_checked_at`, THEN the job shall discard its result.
- **REQ-09 — Health recompute:** The job shall recompute the connection's health in the same transaction as the condition write.
- **REQ-09 — List checks:** WHEN `GET /connections/{id}/checks` is called, the gateway shall return each per-connection job's effective schedule, override, last run and next run.
- **REQ-09 — Override:** WHEN `PUT /connections/{id}/checks/{jobKey}` carries valid values, the gateway shall store the override.
- **REQ-09 — Stale override:** IF an override PUT carries a stale `If-Match`, THEN the gateway shall answer 412.
- **REQ-09 — Remove override:** WHEN `DELETE /connections/{id}/checks/{jobKey}` is called, the gateway shall remove the override.
- **REQ-09 — Disabled override:** WHEN an override disables the check, the reconciler shall unschedule that connection's job.
- **REQ-09 — Stale:** WHEN an enabled check's `lastCheckedAt` is older than 2× its effective interval, the gateway shall derive `unknown/check-stale` without storing it.
- **REQ-09 — Disabled never stale:** IF the check is disabled for the connection, THEN the gateway shall not derive `check-stale`.
- **REQ-09 — Advisory gateway:** The gateway shall not refuse any endpoint or MCP tool call because of a health condition or job outcome.
- **REQ-09 — Advisory console:** The console shall not disable any action because of a health condition or job outcome.
- **REQ-09 — Secrets:** The gateway shall keep connection secrets out of check run messages and logs.
- **REQ-09 — Checks tab:** WHEN the operator opens the connection's **Checks** tab, the console shall show effective schedule, override, last outcome, next run and **Run now**.
- **REQ-09 — Stale display:** WHEN a condition is `check-stale`, the console shall show ⚪ `Stale — last checked N min ago` with **Run check now**.

## Invariants & Boundaries

- Binding invariants: INV-17 (advisory health), INV-19 (no secret exposure), INV-21 (background load bound), INV-24 (console design)
- Must not change: the R3 connect, retest and save behavior; the R3 list's search, filter builder and Load more (this story adds columns and health chips).
- Out of scope: any dialect's health-check SQL (each pack's Analyze story sets `HealthCheckSql`); multi-instance scheduling.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-09 Check | Fake pack with `HealthCheckSql = "SELECT 42"`, Run now | The mocked driver receives exactly `SELECT 42` with a 10 s connect timeout | Integration (mocked driver) |
| REQ-09 Reachable, Pool retry | Mocked driver fails the open twice with `SocketException` | `ClearPool` called once; second open tried; run `failed`; `Reachable=false/connect-network-unreachable`; health 🔴 Failing | Integration (mocked driver, fake clock) |
| REQ-09 Pool retry | Mocked driver fails the first open, then succeeds | `ClearPool` called once; `Reachable=true` | Integration (mocked driver) |
| REQ-09 Last connected, Timestamps | Mocked driver recovers after a failure | `Reachable=true`; `last_connected_at` and `lastTransitionAt` updated; a second success moves only `lastCheckedAt` | Integration (mocked driver) |
| REQ-09 Credentials, Credentials backoff, Secrets (INV-19) | Connection whose secret cannot be decrypted | Run `failed` with `credentials-unreadable`; `CredentialsReadable=false`; next due after backoff; run message and logs carry no secret | Integration |
| REQ-09 Health precedence | `Reachable=false` and `SchemaCurrent=false`; then only `SchemaCurrent=false`; then one `unknown` | `failing`; `degraded`; `unknown` | Unit |
| REQ-09 Health badge, Problem, Recommended action | Connection analyzed, then `SchemaCurrent=false` | Row shows 🟡 Degraded, problem `Schema changed`, action **Refresh schema** | Playwright |
| REQ-09 Condition badges | Hover the 🔌 badge of a failing row | Tooltip with message, "since", "checked … ago" | Playwright |
| REQ-09 Health filter | Pick the 🔴 Failing chip | Only failing connections listed | Playwright |
| REQ-09 Cap, Stagger (INV-21) | 100 connections due on a fake clock, defaults (interval 300 s, stagger 60 s, cap 4), mocked driver | ≤ 4 concurrent checks (≤ 16 overall); starts spread over the stagger window; extra fires recorded `skipped-capacity`; failing targets back off 600, 1,200, 2,400 s | Integration (fake clock, mocked driver) |
| REQ-09 Newer result wins, Health recompute | Retest finishes after a slower job run started | Job result ignored; the condition and health show the retest | Integration + fake clock |
| REQ-09 Job per connection, Job removal | Create / delete a connection | Job detail added / removed within one reconcile iteration | Integration |
| REQ-09 List checks | GET `/connections/{id}/checks` | One row per per-connection job definition with effective schedule, override, last run, next run | API test |
| REQ-09 Override, Disabled override, Disabled never stale (INV-21) | PUT override `enabled=false` | No new runs; no trigger and no `nextRunAt`; no `check-stale` after 3 intervals | Integration |
| REQ-09 Stale override | PUT override with a stale `If-Match` | 412 | API test |
| REQ-09 Remove override | DELETE the override | 204; the connection inherits the job schedule again | API test |
| REQ-09 Stale, Stale display | No run for 11 min at a 5 min interval | Monitor shows ⚪ Stale + **Run check now**; nothing stored | Playwright |
| REQ-09 Advisory gateway, Advisory console (INV-17) | Connection 🔴 Failing: retest, PUT, environment change | All execute; no console button is disabled | Integration + Playwright |
| REQ-09 Checks tab | Open the Checks tab, set interval 900 s, Run now | Effective schedule shows 15 min; toast with run id; last outcome updates | Playwright |
| INV-24 | Monitor columns, health chips, Checks tab | Built from `@beehexa/shadcn-vue` and tokens; steiger and the design-system check pass | CI lint |

Verify: With a mocked driver on the fake pack that starts failing, within one interval the Connections monitor shows 🔴 Failing with `connect-network-unreachable` and the Retest action, then the check backs off; disabling the check for that connection on its Checks tab stops its runs and never marks it stale.

## References

- parent — [epic-gw-r4-schema-and-monitoring](../epic-gw-r4-schema-and-monitoring.md), section Requirements
- design — [12-background-jobs.md](../../../../arch-data-gateway/detail-design/12-background-jobs.md#conditions-updated-and-staleness), sections Job catalog, Cheap queries per dialect, Runtime, Conditions updated and staleness, Management API, Console
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connection-monitor-health), sections Connection monitor (health), Background jobs
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12), section Connection health conditions
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), `ISchemaReader.HealthCheckSql`, `IConnectionProvider.ClearPool`
- research — [background-jobs-r5-1.md](../../../../research-data-gateway/digests/background-jobs-r5-1.md)
- related — [E04 story 4](../../epic-gw-r3-connections/tickets/story-developers-find-connections-by-search-filter-and-cursor-pages.md) (list filters), [E04 story 5](../../epic-gw-r3-connections/tickets/story-developers-view-edit-retest-and-delete-a-connection.md) (detail, retest), [E04 story 6](../../epic-gw-r3-connections/tickets/story-developers-recover-connections-after-a-key-mismatch.md) (re-enter credentials)

## Notes

- Decision: 2026-12-14 (Decision N3 re-slice). Former S1 story 6 plus the monitor part of former S1 story 2 (R3 keeps connected/failed only); REQ-08 → REQ-09; the job is seeded by `R4_BackgroundJobs`. The monitor actions open the E04 retest, edit and re-enter-credentials features, hence the pins on E04 stories 4, 5 and 6; the Run analyze, View run, Refresh schema and Review annotations actions need stories 3 and 4, hence `after` 4.
- Decision: 2026-12-14 (Decision O3, P1 consolidation). The job runs the pack's `ISchemaReader.HealthCheckSql`; R4 holds no dialect SQL.
- Dropped: 2026-12-14 the Firebird real-DB row (a connection whose credentials the test revokes on a Firebird server → Failing with `connect-auth-failed` within one interval, with cleanup). It belongs to the Firebird pack or the [Real-DB claims list](../../epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md); reported to their owners.
- Risk: medium — wrong health misleads operators and a wrong cap or backoff adds load to customer databases, but health is advisory and gates nothing.
