---
id: 1
type: story
title: "Operators open the console through the BFF and see gateway health"
parent: "epic-gw-r1-console-shell"
covers: ["REQ-01", "REQ-02", "REQ-04", "REQ-05"]
okrs: ["OKR-1"]
invariants: ["INV-20", "INV-23", "INV-24", "INV-25"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md"]
after: []
refined: true
hitl: false
risk: medium
---

# Operators open the console through the BFF and see gateway health

## Description

An operator starts the gateway and the console, opens the console through the BFF and sees on the home page whether the gateway is reachable, with its version. Every later slice renders in this frame and reaches the gateway through this proxy.

## Requirements

- **REQ-01 — One port:** The gateway shall serve the control routes, the data routes and the probes on one port as separate route groups.
- **REQ-01 — Slice convention:** The gateway shall expose every endpoint as a Minimal API capability slice that returns `TypedResults`.
- **REQ-01 — OpenAPI:** The gateway shall publish one OpenAPI document for the control plane and one for the data plane.
- **REQ-01 — Health API:** WHEN a caller requests `GET /api/v1/system/health`, the gateway shall return 200 with the R1 health fields of the API catalog.
- **REQ-01 — Store not configured:** WHILE no system store exists, the gateway shall report `store.state = not-configured` on the health API.
- **REQ-01 — Probes:** WHEN a probe calls `/healthz` or `/readyz` and no store is configured, the gateway shall answer 200.
- **REQ-01 — Unknown route:** IF a caller requests an unknown route under `/api/v1`, THEN the gateway shall return 404 ProblemDetails with code `route-not-found`.
- **REQ-01 — Error envelope:** IF an endpoint fails, THEN the gateway shall return `application/problem+json` with a registry `code` and a `traceId`.
- **REQ-01 — Shared limits:** The gateway shall define the shared limit constants that the core pipeline reads: page size 1,000 maximum and 50 default.
- **REQ-01 — Shared time limits:** The gateway shall define the shared time constants: command timeout 30 s and connect timeout 10 s.
- **REQ-01 — Shared filter limits:** The gateway shall define the shared filter constants: 100 filter nodes and 500 `in` values.
- **REQ-02 — BFF proxy:** The BFF shall proxy `/proxy/rdbms/**` to the gateway `/api/**` through the `hexasync.bff` `RDBMS_SERVICE_URL` convention.
- **REQ-02 — BFF aliases:** The BFF shall route `/proxy/rdbms-graphql/**` and `/proxy/rdbms-odata/**` to the same gateway through `RDBMS_SERVICE_URL` aliases.
- **REQ-02 — App frame:** The console shall render the beehexa.design app frame with `@beehexa/shadcn-vue` and no Ant Design Vue dependency.
- **REQ-04 — Gateway reachable:** WHEN the home page loads and the health call succeeds, the console shall show ✅ `Gateway reachable` with version and uptime.
- **REQ-04 — Gateway unreachable:** IF the health call fails, THEN the console shall show ❌ `Gateway unreachable` with the HTTP status or network error.
- **REQ-04 — Retry:** WHILE the gateway health card shows ❌ `Gateway unreachable`, the console shall offer a Retry button that repeats the health call.
- **REQ-04 — Refresh:** WHILE the home page is open, the console shall refetch the gateway health every 30 s.
- **REQ-04 — Error display:** IF the BFF returns a ProblemDetails, THEN the console shall show its `title` and `code` without a stack trace.
- **REQ-05 (OKR-1) — Console load measurement:** WHEN CI runs a release build, a Playwright test shall load the console through the BFF and find ✅ `Gateway reachable`.

## Invariants & Boundaries

- Binding invariants: INV-20 (one error registry), INV-23 (one instance, one port), INV-24 (console design), INV-25 (legacy unchanged)
- Must not change: the legacy service under `src/SimpleRDBMSRestfulAPI`, apart from the existing `[Obsolete]` markers.
- Out of scope: navigation to the other pages and the mode bar placeholder (story 2); system store, key ring and system mode (E02); any write limit (E03 story 1 owns `Limits.MaxWriteRows`).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 one port, INV-23 | Start the gateway with no env | Health, `/healthz`, `/readyz` and the control and data route groups answer on `:5000`; no second port is bound | API test (WebApplicationFactory) |
| REQ-01 slice convention | Architecture test over the gateway assemblies | Every endpoint is a Minimal API in a capability slice and returns `TypedResults`; no MVC controller exists | Unit (architecture test) |
| REQ-01 OpenAPI | `GET /openapi/control.json`, `/openapi/data.json` | Both documents load; the health operation has a typed 200 schema | Contract test |
| REQ-01 health | `GET /api/v1/system/health` | 200 with `gateway.version`, `gateway.uptimeSeconds`, `gateway.startedAt` | API test |
| REQ-01 store not configured | Same call, no store | `store.state = not-configured` | API test |
| REQ-01 probes | `GET /healthz`, `GET /readyz`, no store | Both 200 | API test |
| REQ-01 unknown route, INV-20 | `GET /api/v1/does-not-exist` | 404 `application/problem+json`, `code = route-not-found`, `traceId` set | API test |
| REQ-01 error envelope, INV-20 | Every error code constant the gateway defines | Each code exists in the error-code registry of design 10; each failure body carries `code` and `traceId` | Unit (registry scan) + API test |
| REQ-01 shared limits | Read the shared limit constants | 1,000, 50, 30, 10, 100 and 500 | Unit |
| REQ-02 BFF proxy, INV-23 | `GET /proxy/rdbms/v1/system/health` on the BFF, gateway running | Same body as the gateway's `GET /api/v1/system/health` | Integration test (BFF + gateway) |
| REQ-02 BFF aliases | BFF configuration with `RDBMS_GRAPHQL_SERVICE_URL=RDBMS_SERVICE_URL` and `RDBMS_ODATA_SERVICE_URL=RDBMS_SERVICE_URL` | `/proxy/rdbms-graphql/` reaches the gateway `/graphql`, `/proxy/rdbms-odata/x` reaches `/odata/x` | Integration test (BFF + stub gateway) |
| REQ-02 app frame, INV-24 | Console dependencies and CI gates | No `ant-design-vue`; every `@beehexa/*` package on one version; steiger and `design-system.mjs check` pass | CI |
| REQ-04 reachable | Gateway running | Home shows ✅ `Gateway reachable` with version and uptime | Playwright |
| REQ-04 unreachable, retry | Gateway stopped, then restarted and Retry clicked | ❌ `Gateway unreachable` with the error and Retry; after Retry ✅ | Playwright |
| REQ-04 refresh | Home page open, fake timer advanced 30 s | A second health request is sent | Vitest (fake timers) |
| REQ-04 error display | BFF stub returns a ProblemDetails 503 with `title` and `code` | Card shows the title and the code; no stack trace text | Vitest (component test) |
| REQ-05 (OKR-1) | Release build: start gateway and BFF, open the console at the BFF URL | Home loads; ✅ `Gateway reachable` | Playwright (CI, every release build) |
| INV-25 | CI architecture test on every pull request | No gateway or console project references the legacy project; no file under `src/SimpleRDBMSRestfulAPI` differs from the base branch | CI script |

Verify: Start the gateway and the BFF with no environment variables and open the console through the BFF: the home page shows ✅ Gateway reachable with the version; stop the gateway and it shows ❌ Gateway unreachable with Retry; `GET /api/v1/does-not-exist` returns `route-not-found`.

## References

- parent — [epic-gw-r1-console-shell.md](../epic-gw-r1-console-shell.md), section Requirements
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#app-frame-navigation-and-home-r1), sections BFF configuration, App frame, navigation and home (R1), beehexa.design mapping
- design — [09-structure-fsd-ddd.md](../../../../arch-data-gateway/detail-design/09-structure-fsd-ddd.md#backend-fsd--ddd), sections Monorepo layout, Backend FSD + DDD
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), sections Control plane (GetHealth), Data plane (Probes), Common rules, Error-code registry
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#route-groups-d13), section Route groups
- related — [story 2](story-navigate-every-planned-page-under-system-mode-bar.md) extends this app frame
- related — [E03 story 1](../../epic-gw-core-pipeline/tickets/story-define-neutral-contracts-and-registry.md) reads the shared limit constants and owns `Limits.MaxWriteRows` ([13a Errors, results and limits](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#errors-results-and-limits))

## Notes

- Decision: 2026-12-14 (Decision N3, re-slice). This story was a backend-only skeleton; it now carries the whole journey to a visible health card (former story 2 REQ-02 and REQ-04 moved here). Former S0 story 1 split history: zero-config SQLite stays in [E02 story 1](../../epic-gw-r2-system-store/tickets/story-start-with-zero-config.md).
- Decision: 2026-12-14 (source: design 09 Monorepo layout and design 10 Error-code registry). Solution and project names follow 09; `route-not-found` is in the registry of 10.
- Decision: 2026-12-14 (Decision P5). This story defines no write limit; the 1,000-row write limit is the core constant `Limits.MaxWriteRows`, owned by E03 story 1.
- Decision: 2026-12-14 (P1 consolidation). The 10 s connect timeout joins the shared constants; it is the connect timeout of [10 common rules](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#common-rules), used by the core executor and each dialect pack.
- Decision: 2026-12-14 (user, UX basis). Screens and states come from 08 and beehexa.design (INV-24); no `DESIGN.md` or `EXPERIENCE.md`.
- Risk: medium — every later slice renders in this frame and calls the gateway through this proxy, so a wrong convention spreads to every page.
