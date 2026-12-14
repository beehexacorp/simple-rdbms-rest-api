---
type: epic
title: "Operators open the gateway console shell and see the gateway is up"
parent: initiative-data-gateway
covers: ["E01", "CAP-1"]
okrs: ["OKR-1"]
invariants: ["INV-20", "INV-23", "INV-24", "INV-25"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md
after: []
status: dropped
refined: true
risk: medium
---

# Operators open the gateway console shell and see the gateway is up

> **Dropped 2026-12-14 (Decision Z4).** Superseded by the release-1 slices U1–U9; see the [initiative](../../initiative-data-gateway.md) and the Notes below. Kept as history.

## Description

The first vertical slice: the gateway runs on one port with its health API, and the console opens through the BFF in the beehexa.design app frame with navigation to every planned page. Slice R1 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) (Decision N3); it owns CAP-1 of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#epic-map).

## Outcome

An operator opens the console through the BFF, sees ✅ Gateway reachable with its version (or ❌ Gateway unreachable when the gateway is stopped), and clicks through every planned page under the system-mode bar placeholder.

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail, verified by tests.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-1 | Zero-config start | No gateway exists | The first run with no environment variables creates the SQLite store, runs the migrations and serves the console | E01 part: a Playwright test loads the console through the BFF, at every release build (the store part is E02 story 1) | 1 |

## Invariants

- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-23 — One instance, one port:** The gateway shall run as one instance on one port behind `hexasync.bff`.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.
- **INV-25 — Legacy unchanged:** The data gateway work shall not change or reference the legacy service under `src/SimpleRDBMSRestfulAPI`.

## Requirements

PRD trace: CAP-1, OKR-1, INV-20, INV-23, INV-24, INV-25 (former FR-24, FR-32, NFR-05, NFR-06, NFR-07, NFR-10; NFR-09 is now spine AD-23 and design 10) ([PRD](../../../prd-data-gateway/prd-data-gateway.md), [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-01 — One port:** The gateway shall serve the control routes, the data routes and the probes on one port as separate route groups.
- **REQ-01 — Slice convention:** The gateway shall expose every endpoint as a Minimal API capability slice that returns `TypedResults`.
- **REQ-01 — Health API:** WHEN a caller requests `GET /api/v1/system/health`, the gateway shall return 200 with the gateway version and uptime.
- **REQ-01 — Probes:** WHEN a probe calls `/healthz` or `/readyz` and no store is configured, the gateway shall answer 200.
- **REQ-01 — Unknown route:** IF a caller requests an unknown route under `/api/v1`, THEN the gateway shall return 404 ProblemDetails with code `route-not-found`.
- **REQ-01 — Error envelope:** IF an endpoint fails, THEN the gateway shall return `application/problem+json` with a registry `code` and a `traceId`.
- **REQ-02 — BFF proxy:** The BFF shall proxy `/proxy/rdbms/**` to the gateway `/api/**` through the `hexasync.bff` `RDBMS_SERVICE_URL` convention.
- **REQ-02 — App frame:** The console shall render the beehexa.design app frame with `@beehexa/shadcn-vue` and no Ant Design Vue dependency.
- **REQ-03 — Navigation:** The console shall show a navigation entry for every planned page.
- **REQ-03 — Empty state:** WHILE a page's slice has not shipped, the console shall show an empty state that names the slice that brings the page.
- **REQ-03 — Mode bar placeholder:** The console shall show a read-only system-mode bar placeholder on every page.
- **REQ-03 — No mode change:** IF an operator clicks the mode bar placeholder, THEN the console shall send no request.
- **REQ-04 — Gateway reachable:** WHEN the home page loads and the health call succeeds, the console shall show ✅ `Gateway reachable` with version and uptime.
- **REQ-04 — Gateway unreachable:** IF the health call fails, THEN the console shall show ❌ `Gateway unreachable` with the error and a Retry button.
- **REQ-04 — Refresh:** WHILE the home page is open, the console shall refetch the gateway health every 30 s.
- **REQ-04 — Error display:** IF the BFF returns a ProblemDetails, THEN the console shall show its `title` and `code` without a stack trace.
- **REQ-05 (OKR-1) — Console load measurement:** WHEN CI runs a release build, a Playwright test shall load the console through the BFF and find ✅ `Gateway reachable`.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Operators open the console through the BFF and see gateway health](../epic-gw-u1-console-shell-and-health/tickets/story-open-console-through-bff-and-see-gateway-health.md) | Gateway on one port with health API, probes and registry ProblemDetails; BFF proxy; app frame; home gateway health card; legacy architecture test | REQ-01, REQ-02, REQ-04, REQ-05 | INV-20, INV-23, INV-24, INV-25 | OKR-1 |
| **2** [Operators navigate every planned page under the system-mode bar](../epic-gw-u1-console-shell-and-health/tickets/story-navigate-every-planned-page-of-the-console.md) | Navigation to every planned page, labelled empty states, read-only mode bar placeholder | REQ-03 | INV-24 | none |

## Done when

- OKR-1 (E01 part) passes: the release-build Playwright test loads the console through the BFF and shows ✅ Gateway reachable.
- An operator opens every planned page from the navigation; unshipped pages name the slice that brings them, and every page shows the mode bar placeholder.
- Stopping the gateway turns the home card to ❌ Gateway unreachable; Retry after a restart turns it back to ✅.
- An unknown `/api/v1` route returns the registry code `route-not-found` (INV-20).
- The story 1 architecture test proves no reference to and no change under `src/SimpleRDBMSRestfulAPI` (INV-25); it runs on every pull request, so it also proves INV-25 for every later epic.

## Boundaries

- Non-goal: system store, key ring, system mode switching and settings (E02); connections (E04).
- Non-goal: any write path; the 1,000-row write limit is the core constant `Limits.MaxWriteRows` owned by E03 story 1 (Decision P5).
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests or connections (deferred to a later plan, decision 2026-12-12).
- Touch point: `hexasync.bff` 1.10.44 — consumed for `/proxy/rdbms/**`; owner: epic-gw-r1-console-shell.
- Touch point: beehexa.design packages — consumed for the app frame, components, tokens and rules; owner: epic-gw-r1-console-shell (shell), each UI epic for its pages.

## References

- parent — [initiative-data-gateway.md](../../initiative-data-gateway.md), sections Capabilities, Invariants
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#epic-map), sections OKRs, Invariants, E01
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#app-frame-navigation-and-home-r1), sections BFF configuration, App frame, navigation and home (R1)
- design — [09-structure-fsd-ddd.md](../../../arch-data-gateway/detail-design/09-structure-fsd-ddd.md#backend-fsd--ddd), sections Backend FSD + DDD, Frontend FSD
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), sections Control plane, Data plane, Error-code registry
- design — [00-system-store-and-bootstrap.md](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#route-groups-d13), section Route groups
- architecture — [arch-data-gateway.md](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), sections Delivery slices, Testing policy

## Notes

- Decision: 2026-12-14 (Decision N3, user; re-slice by the product owner). Story 1 was a backend-only skeleton; it is now the vertical journey "Operators open the console through the BFF and see gateway health" (skeleton, health API, probes, ProblemDetails, BFF proxy, app frame, home health card). Story 2 is now navigation and the mode bar placeholder. REQ-02 and REQ-04 moved to story 1; REQ ids kept; REQ-05 added for the OKR-1 measurement. Story 2 waits on story 1 because it extends the app frame.
- Decision: 2026-12-14 (user, UX basis, initiative Notes). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24); screens and states are those of [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md#pages). No `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (PRD id reshape). Local invariants replaced by PRD ids: "Legacy untouched" → INV-25; "No secrets out" → INV-19, not bound here because R1 handles no secret; "Hard limits" → INV-5 and INV-7, enforced where pages and commands run (E02 list kernel, E03).
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Every check in this epic runs without any database; see the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Dropped: 2026-12-14 (Decision Z4, user; Decisions Z2 and Z3). This epic is superseded by the UI-visible slices U1–U9 (initiative epics 17–25). Its stories moved with `tickets.py move` (old story → new ref): 1 → 17.1, 2 → 17.2. The epic file is kept unchanged below as history; the requirements now live in the U-slice epics.
