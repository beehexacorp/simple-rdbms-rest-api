---
type: epic
title: "Operators open the console through the BFF and see whether the gateway is up"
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
refined: true
risk: medium
---

# Operators open the console through the BFF and see whether the gateway is up

## Description

The first UI-visible slice: the gateway runs on one port with its health API, and the console opens through the BFF in the beehexa.design app frame with navigation to every planned page. Slice U1 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) (Decision Z4); it owns CAP-1 of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#e01-console-shell-and-gateway-health-u1). Every later slice renders in this frame and reaches the gateway through this proxy.

## Outcome

An operator opens the console through the BFF, sees ✅ `Gateway reachable` with version and uptime (or ❌ `Gateway unreachable` with **Retry** when the gateway is stopped), and clicks through Setup, Connections, Schema, Playground, Background jobs and Settings, where each page not shipped yet says "Arrives in U<n> — <page>".

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail, verified by tests.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-1 | Zero-config start | No gateway exists | The first run with no environment variables creates the SQLite store, runs the migrations and serves the console | E01 part: a Playwright test loads the console through the BFF, at every release build (the store part is story 18.1) | 17.1 |

## Invariants

- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-23 — One instance, one port:** The gateway shall run as one instance on one port behind `hexasync.bff`.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.
- **INV-25 — Legacy unchanged:** The data gateway work shall not change or reference the legacy service under `src/SimpleRDBMSRestfulAPI`.

## Requirements

PRD trace: CAP-1, OKR-1, INV-20, INV-23, INV-24, INV-25 (former FR-24, FR-32, NFR-05, NFR-06, NFR-07, NFR-10; NFR-09 is now spine AD-23 and design 10) ([PRD](../../../prd-data-gateway/prd-data-gateway.md#e01-console-shell-and-gateway-health-u1), [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **E01-REQ-01 — One port:** The gateway shall serve the control routes, the data routes and the probes on one port as separate route groups.
- **E01-REQ-01 — Slice convention:** The gateway shall expose every endpoint as a Minimal API capability slice that returns `TypedResults`.
- **E01-REQ-01 — Health API:** WHEN a caller requests `GET /api/v1/system/health`, the gateway shall return 200 with the gateway version and uptime.
- **E01-REQ-01 — Probes:** WHEN a probe calls `/healthz` or `/readyz` and no store is configured, the gateway shall answer 200.
- **E01-REQ-01 — Unknown route:** IF a caller requests an unknown route under `/api/v1`, THEN the gateway shall return 404 ProblemDetails with code `route-not-found`.
- **E01-REQ-01 — Error envelope:** IF an endpoint fails, THEN the gateway shall return `application/problem+json` with a registry `code` and a `traceId`.
- **E01-REQ-02 — BFF proxy:** The BFF shall proxy `/proxy/rdbms/**` to the gateway `/api/**` through the `hexasync.bff` `RDBMS_SERVICE_URL` convention.
- **E01-REQ-02 — App frame:** The console shall render the beehexa.design app frame with `@beehexa/shadcn-vue` and no Ant Design Vue dependency.
- **E01-REQ-03 — Navigation:** The console shall show the navigation entries System, Setup, Connections, Schema, Playground, Background jobs and Settings.
- **E01-REQ-03 — Empty state:** WHILE a page's slice has not shipped, the console shall show an empty state "Arrives in U<n> — <page>".
- **E01-REQ-04 — Gateway reachable:** WHEN the home page loads and the health call succeeds, the console shall show ✅ `Gateway reachable` with version and uptime.
- **E01-REQ-04 — Gateway unreachable:** IF the health call fails, THEN the console shall show ❌ `Gateway unreachable` with the error and a Retry button.
- **E01-REQ-04 — Refresh:** WHILE the home page is open, the console shall refetch the gateway health every 30 s.
- **E01-REQ-04 — Error display:** IF the BFF returns a ProblemDetails, THEN the console shall show its `title` and `code` without a stack trace.
- **E01-REQ-05 (OKR-1) — Console load measurement:** WHEN CI runs a release build, a Playwright test shall load the console through the BFF and find ✅ `Gateway reachable`.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **17.1** [Operators open the console through the BFF and see gateway health](tickets/story-open-console-through-bff-and-see-gateway-health.md) | U1 — gateway on one port with health API, probes and registry ProblemDetails; BFF proxy; app frame; home gateway health card; legacy architecture test | E01-REQ-01, E01-REQ-02, E01-REQ-04, E01-REQ-05 | INV-20, INV-23, INV-24, INV-25 | OKR-1 |
| **17.2** [Operators navigate every planned page of the console](tickets/story-navigate-every-planned-page-of-the-console.md) | U1 — navigation to every planned page and "Arrives in U<n>" empty states | E01-REQ-03 | INV-24 | none |

## Done when

- OKR-1 (E01 part) passes: the release-build Playwright test loads the console through the BFF and shows ✅ `Gateway reachable`.
- In the console, an operator opens Setup, Connections, Schema, Playground, Background jobs and Settings from the navigation, and each page not shipped yet says "Arrives in U<n> — <page>".
- Stopping the gateway turns the home card to ❌ `Gateway unreachable`; **Retry** after a restart turns it back to ✅.
- An unknown `/api/v1` route returns the registry code `route-not-found` (INV-20).
- The default test command runs without any database (INV-26).
- The story 17.1 architecture test proves no reference to and no change under `src/SimpleRDBMSRestfulAPI` (INV-25); it runs on every pull request, so it also proves INV-25 for every later slice.

## Boundaries

- Non-goal: system store, key ring and settings (U2, [epic-gw-u2-system-store-and-settings](../epic-gw-u2-system-store-and-settings/epic-gw-u2-system-store-and-settings.md)); connections (U3).
- Non-goal: any write path; the 1,000-row write limit is the core constant `Limits.MaxWriteRows` owned by story 19.1 (Decision P5).
- Non-goal (Product Roadmap, Decision Z2): the system-mode bar and switch and the MCP install page and its navigation entry.
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests or connections (deferred to a later plan, decision 2026-12-12).
- Touch point: `hexasync.bff` 1.10.44 — consumed for `/proxy/rdbms/**`; owner: epic-gw-u1-console-shell-and-health.
- Touch point: beehexa.design packages — consumed for the app frame, components, tokens and rules; owner: epic-gw-u1-console-shell-and-health (shell), each UI slice for its pages.
- Touch point: the "Arrives in U<n>" empty states — replaced by each owning slice when its page ships (U2 Setup and Settings, U3 Connections, U4 Schema, U5 Playground, U8 Background jobs).

## References

- parent — [initiative-data-gateway.md](../../initiative-data-gateway.md), sections Capabilities, Invariants
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#e01-console-shell-and-gateway-health-u1), sections OKRs, Invariants, E01: Console shell and gateway health (U1)
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#app-frame-navigation-and-home-r1), sections BFF configuration, Pages, App frame, navigation and home (R1)
- design — [09-structure-fsd-ddd.md](../../../arch-data-gateway/detail-design/09-structure-fsd-ddd.md#backend-fsd--ddd), sections Backend FSD + DDD, Frontend FSD
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), sections Control plane, Data plane, Error-code registry
- design — [00-system-store-and-bootstrap.md](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#route-groups-d13), section Route groups
- architecture — [arch-data-gateway.md](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), sections Decisions log (Z2–Z5), Delivery slices (U1 row), Testing policy

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, user; re-cut into slice U1). This epic absorbs old E01 story 1 (now story 17.1) and old E01 story 2 (now story 17.2) without the system-mode bar placeholder and without the MCP install entry, which are on the Product Roadmap (Z2). Old requirement lines "Mode bar placeholder" and "No mode change" are dropped; navigation is System, Setup, Connections, Schema, Playground, Background jobs and Settings, and empty states name the U-slice (spine U1 row; 08 app frame). Story 17.2 is retitled "Operators navigate every planned page of the console". Release-1 OKR is OKR-1 only (Z5).
- Decision: 2026-12-14 (Decision N3, user; re-slice by the product owner). Story 17.1 was a backend-only skeleton; it is now the vertical journey "Operators open the console through the BFF and see gateway health" (skeleton, health API, probes, ProblemDetails, BFF proxy, app frame, home health card). E01-REQ-05 holds the OKR-1 measurement. Story 17.2 waits on story 17.1 because it extends the app frame.
- Decision: 2026-12-14 (user, UX basis, initiative Notes). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24); screens and states are those of [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md#pages). No `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (PRD id reshape). Local invariants replaced by PRD ids: "Legacy untouched" → INV-25; "No secrets out" → INV-19, not bound here because U1 handles no secret; "Hard limits" → INV-5 and INV-7, enforced where pages and commands run (U2 list kernel, U3 and later).
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Every check in this epic runs without any database; see the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (product owner, Decision Z4 re-cut). Requirement ids renumbered from the old epic-local ids: old console shell epic REQ-01 → E01-REQ-01, REQ-02 → E01-REQ-02, REQ-03 → E01-REQ-03, REQ-04 → E01-REQ-04, REQ-05 → E01-REQ-05. Old ids not listed are on the product roadmap or belong to another slice.
