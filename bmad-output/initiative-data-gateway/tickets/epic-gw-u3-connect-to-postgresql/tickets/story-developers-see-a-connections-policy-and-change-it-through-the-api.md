---
id: 7
type: story
title: "Developers see a connection's policy and change it through the API"
parent: epic-gw-u3-connect-to-postgresql
covers: ["E03-REQ-13"]
okrs: []
invariants: ["INV-5", "INV-7", "INV-17", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [6]
refined: true
hitl: false
risk: medium
---

# Developers see a connection's policy and change it through the API

## Description

A developer changes a connection's page size, timeout, writes and count policy within the hard limits through `PATCH /api/v1/connections/{id}/policy`, and sees the stored values read-only on the connection detail in the console (Decision Y8). The story is accepted on PostgreSQL with the mocked Npgsql driver.

## Requirements

- **E03-REQ-13 — Policy:** WHEN `PATCH /api/v1/connections/{id}/policy` carries fields within range, the gateway shall store them and return 200 with the connection.
- **E03-REQ-13 — Policy fields:** The gateway shall keep only `maxPageSize`, `timeoutSeconds`, `allowWrites` and `allowCount` in a connection policy.
- **E03-REQ-13 — Default policy:** WHEN a connection is created without a policy, the gateway shall store `maxPageSize` 50, `timeoutSeconds` 30, `allowWrites` false and `allowCount` false.
- **E03-REQ-13 — Page size bound (INV-5):** IF `maxPageSize` is below 1 or above 1,000, THEN the gateway shall return 400 `validation-failed` naming `maxPageSize`.
- **E03-REQ-13 — Timeout bound (INV-7):** IF `timeoutSeconds` is below 1 or above 30, THEN the gateway shall return 400 `validation-failed` naming `timeoutSeconds`.
- **E03-REQ-13 — Unknown connection:** IF the id names no connection, THEN the gateway shall return 404 `connection-not-found`.
- **E03-REQ-13 — Cache on policy:** WHEN a connection's policy changes, the gateway shall invalidate the connection's read-cache entry before it answers.
- **E03-REQ-13 — Advisory health (INV-17):** The gateway shall accept a policy change whatever the connection's `health`.
- **E03-REQ-13 — Policy view:** WHEN the developer opens a connection's detail, the console shall show the stored `maxPageSize`, `timeoutSeconds`, `allowWrites` and `allowCount` read-only.
- **E03-REQ-13 — No policy form (Decision Y8):** The connection detail shall offer no control that changes the policy.
- **E03-REQ-13 — Design (INV-24):** The policy view shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-5` (page size), `INV-7` (time and size bounds: 30 s command), `INV-17` (advisory health), `INV-24` (console design)
- Must not change: the read-through cache kernel of story 18.4 (call its invalidation, do not change it); the detail sheet of story 19.6 (add the policy values to it). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: a console policy form (deferred by Decision Y8); per-connection write caps and any ceiling (deferred by Decision P5, PRD OQ-1); the connection environment, its endpoint, tag and badge (roadmap with MCP, Decision Z2).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-13 Default policy | Create a PostgreSQL connection without a policy (mocked Npgsql driver) | GET shows `maxPageSize` 50, `timeoutSeconds` 30, `allowWrites` false, `allowCount` false | API test |
| E03-REQ-13 Policy, Policy fields, Cache on policy | PATCH `maxPageSize: 200`, `timeoutSeconds: 10`, `allowWrites: true`, `allowCount: true` | 200; GET shows exactly the four policy fields with these values; read-cache entry invalidated before the 200 | API test (cache spy) |
| INV-5, INV-7 | PATCH `maxPageSize: 1001`; `maxPageSize: 0`; `timeoutSeconds: 31`; `timeoutSeconds: 0` | 400 `validation-failed` naming the field each time; policy unchanged | API test |
| E03-REQ-13 Unknown connection | PATCH an unknown id | 404 `connection-not-found` | API test |
| INV-17 | Connection with health `failing`: PATCH the policy | 200 | API test |
| E03-REQ-13 Policy view, No policy form | PATCH `maxPageSize: 200` and `allowWrites: true` through the API, then open the connection detail in the console | The detail reads `maxPageSize` 200, `timeoutSeconds` 30, writes on, count off; no input, switch or save button edits the policy | Console (Playwright) |
| INV-24 | Policy view build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: Through the API, PATCH a saved PostgreSQL connection's policy to `maxPageSize: 200` and `allowWrites: true`, then open its detail in the console and see the new values read-only with no edit control; `maxPageSize: 1001` and `timeoutSeconds: 0` each return 400.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit and policy limits (Decision P5)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), `UpdatePolicy` row; [10 Notes](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#notes), Decision P5
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#pages), Pages (Connection detail) and Notes
- story — [story 19.6, detail sheet](story-developers-view-edit-retest-and-delete-a-connection.md); [story 18.4, read-through cache](../../epic-gw-u2-system-store-and-settings/tickets/story-read-and-change-runtime-settings.md)

## Notes

- Decision: 2026-12-14 (Decision N3). Re-sliced into a vertical journey from the policy endpoint (former story 3) and the connection detail (former story 5).
- Decision: 2026-12-14 (Decision Z2). Retitled from "Developers set a connection's environment and policy". The environment endpoint, its default, its cache invalidation for the system-mode rule, the environment radio, the environment tag and the MCP badge (old E04 requirements 4, 13 and 14) moved to the product roadmap with MCP agent access; this story keeps only the policy `PATCH` and the read-only policy view and covers E03-REQ-13 only.
- Decision: 2026-12-14 (Decision Y8, user; closes epic open question S1). The console policy form is deferred; the policy is changed through `PATCH /api/v1/connections/{id}/policy`, and the connection detail shows it read-only.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). The policy holds only `maxPageSize`, `timeoutSeconds`, `allowWrites` and `allowCount`; every write is limited to 1,000 rows by a core constant ([01 write limit](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)). A PATCH that still sends `maxInsertRows` or `maxAffectedRows` follows the `UpdatePolicy` row of [10](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1) and its P5 Note ("`UpdatePolicy` no longer validates write-cap fields"); this story adds no rule for it.
- Decision: 2026-12-14 (Decision Z4). Accepted in the console on a PostgreSQL connection saved with the mocked Npgsql driver; the fake pack stays a unit-test seam.
- Decision: 2026-12-14 (architect r16; sources: [10 error registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry) `connection-not-found` "Unknown connection id", [01 API contract](../../../../arch-data-gateway/detail-design/01-connections.md#api-contract) error codes). `UpdatePolicy` answers 404 `connection-not-found` for an unknown id, like every other `/connections/{id}` endpoint; the 10 `UpdatePolicy` row now lists `Problem(404 connection-not-found)`, so E03-REQ-13 Unknown connection is the contract, not an assumption.
- Risk: medium — a policy outside the hard limits or a stale cached policy lets a request exceed the page or time bounds.
