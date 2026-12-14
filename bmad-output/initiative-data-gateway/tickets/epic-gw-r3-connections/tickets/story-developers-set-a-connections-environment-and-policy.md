---
id: 3
type: story
title: "Developers set a connection's environment and policy"
parent: "epic-gw-r3-connections"
covers: ["REQ-04", "REQ-05", "REQ-13", "REQ-14"]
okrs: ["OKR-3"]
invariants: ["INV-5", "INV-7", "INV-17", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/07-mcp.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [2]
refined: true
hitl: false
risk: medium
---

# Developers set a connection's environment and policy

## Description

A developer marks a connection `sandbox` or `production` in the console, which applies at once with no confirmation step (Decision Y1), and sets its page size, timeout, writes and count policy within the hard limits through the API. A new connection starts as `production`, so AI agents never execute on it in sandbox mode.

## Requirements

- **REQ-04 — Environment:** WHEN `PATCH /api/v1/connections/{id}/environment` carries `sandbox` or `production`, the gateway shall store it and return 200 with the connection.
- **REQ-04 — Invalid environment:** IF the environment is any other value, THEN the gateway shall return 400 `validation-failed` naming `environment`.
- **REQ-04 — Default environment:** WHEN a connection is created without an environment, the gateway shall store `production`.
- **REQ-14 (OKR-3) — Environment reaches the system-mode rule:** WHEN a connection's environment changes, the gateway shall invalidate the connection's read-cache entry before it answers.
- **REQ-05 — Policy:** WHEN `PATCH /api/v1/connections/{id}/policy` carries fields within range, the gateway shall store them and return 200 with the connection.
- **REQ-05 — Policy fields:** The gateway shall keep only `maxPageSize`, `timeoutSeconds`, `allowWrites` and `allowCount` in a connection policy.
- **REQ-05 — Default policy:** WHEN a connection is created without a policy, the gateway shall store `maxPageSize` 50, `timeoutSeconds` 30, `allowWrites` false and `allowCount` false.
- **REQ-05 — Page size bound (INV-5):** IF `maxPageSize` is below 1 or above 1,000, THEN the gateway shall return 400 `validation-failed` naming `maxPageSize`.
- **REQ-05 — Timeout bound (INV-7):** IF `timeoutSeconds` is below 1 or above 30, THEN the gateway shall return 400 `validation-failed` naming `timeoutSeconds`.
- **REQ-05 — Cache on policy:** WHEN a connection's policy changes, the gateway shall invalidate the connection's read-cache entry before it answers.
- **REQ-04 — Advisory health (INV-17):** The gateway shall accept an environment or policy change whatever the connection's `health`.
- **REQ-13 — Environment radio:** The Connect sheet shall offer an environment radio `Sandbox` / `Production` with `Production` selected by default.
- **REQ-13 — Environment change:** WHEN the developer selects another environment for a saved connection, the console shall send the environment PATCH at once with no confirmation dialog.
- **REQ-13 — Change shown:** WHEN the PATCH answers, the console shall show the new environment tag and MCP badge.
- **REQ-13 — Environment tag:** The Connections list shall show each connection's environment tag.
- **REQ-13 — MCP badge:** The Connections list shall show ✅ `Executable by MCP` or ⛔ `Learn and validate only` from the environment and the system mode.
- **REQ-13 — Design (INV-24):** The environment radio shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-5` (page size), `INV-7` (time and size bounds: 30 s command), `INV-17` (advisory health), `INV-24` (console design)
- Must not change: the system-mode rule and the MCP refusal (E08 story 3 enforces INV-16 and proves OKR-3 end to end); the read-through cache kernel of E02 story 4. No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the E01 story 1 architecture test).
- Out of scope: a console policy form (deferred by Decision Y8; the connection detail shows the policy read-only); any confirmation step for an environment change (Decision Y1); per-connection write caps and any ceiling (deferred by Decision P5, PRD OQ-1).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 | PATCH `sandbox` | 200; GET shows `sandbox` | API test |
| REQ-04 | PATCH `staging` | 400 `validation-failed` naming `environment` | API test |
| REQ-04, REQ-05 | Create without environment and policy | GET shows `production` and `maxPageSize` 50, `timeoutSeconds` 30, `allowWrites` false, `allowCount` false | API test |
| REQ-14 (OKR-3) | Read the connection through the read cache, PATCH `sandbox`, read it again | Second read returns `sandbox`; the entry was invalidated before the 200; a new connection reads `production` | Integration test (cache spy) |
| REQ-05 | PATCH `maxPageSize: 200`, `timeoutSeconds: 10`, `allowWrites: true`, `allowCount: true` | 200; GET shows the four values; read-cache entry invalidated before the 200 | API test (cache spy) |
| INV-5, INV-7 | PATCH `maxPageSize: 1001`; `maxPageSize: 0`; `timeoutSeconds: 31`; `timeoutSeconds: 0` | 400 `validation-failed` naming the field each time; policy unchanged | API test |
| INV-17 | Connection with health `failing`: PATCH environment and policy | Both 200 | API test |
| REQ-13 | Open the Connect sheet | Environment radio shows `Production` selected | Playwright |
| REQ-13 | Switch a saved connection to `Sandbox` in sandbox system mode | No dialog opens; exactly one PATCH is sent; tag becomes `sandbox`; badge becomes ✅ `Executable by MCP` | Playwright |
| REQ-13 | Switch the same connection back to `Production` | No dialog opens; one PATCH; tag `production`; badge ⛔ `Learn and validate only` | Playwright |
| INV-24 | Environment radio build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: In the console, switch a connection to `Sandbox` with no confirmation dialog and see ✅ `Executable by MCP` in sandbox mode; through the API, `maxPageSize: 1001` and `timeoutSeconds: 0` each return 400.

## References

- parent — [epic-gw-r3-connections](../epic-gw-r3-connections.md), sections Requirements and OKRs
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit and policy limits (Decision P5)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), `SetEnvironment` and `UpdatePolicy` rows; [10 Notes](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#notes), Decision P5
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)
- design — [07-mcp.md](../../../../arch-data-gateway/detail-design/07-mcp.md#execution-rule-system-mode--connection-environment)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), sections Connections, Pages (Connection detail) and Notes

## Notes

- Decision: 2026-12-14 (Decision N3). Re-sliced into a vertical journey: environment and policy endpoints (former story 3) plus the environment radio, the environment tag and the MCP-executable badge (former story 5).
- Decision: 2026-12-14 (Decision Y1, user; supersedes the former change confirmation and cancel requirements). Choosing `production` or `sandbox` for a connection is the authorization: the console sends the change at once with no confirmation dialog and no cancel path; the tag and the MCP badge are display only.
- Decision: 2026-12-14 (Decision Y8, user; closes epic open question S1). The console policy form is deferred; the policy is changed through `PATCH /api/v1/connections/{id}/policy`, and the connection detail shows it read-only.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). The policy holds only `maxPageSize`, `timeoutSeconds`, `allowWrites` and `allowCount`; every write is limited to 1,000 rows by a core constant ([01 write limit](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)). A PATCH that still sends `maxInsertRows` or `maxAffectedRows` follows the `UpdatePolicy` row of [10](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1) and its P5 Note ("`UpdatePolicy` no longer validates write-cap fields"); this story adds no rule for it.
- Decision: 2026-12-14 (PRD OKR-3). This story owns the E04 OKR-3 measurement (REQ-14): the environment the MCP rule reads changes on the next call and defaults to `production`. The MCP refusal tests are E08 story 3.
- Risk: medium — a stale or wrong environment lets AI agents execute on a production connection in sandbox mode.
