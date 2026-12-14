---
id: 4
type: story
title: "Run mutations and OData writes from the playground"
parent: "epic-gw-r6-mutations"
covers: ["REQ-04"]
okrs: []
invariants: ["INV-15", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md"]
after: [1, 2, "6.4", "6.6"]
refined: true
hitl: false
risk: medium
---

# Run mutations and OData writes from the playground

## Description

A developer runs GraphQL mutations and OData writes from the console playground on any connection, sandbox or production, and sees the write result or the write error. Dry run is an opt-in toggle, off by default, that previews the SQL without a target call. The playground adds no confirmation step to a write (Decision Y1): choosing `production` for a connection is the authorization. The story extends the R5 story 4 playground page and the R5 story 6 OData tab.

## Requirements

- **REQ-04 — Write detection:** WHEN the GraphQL operation is `mutation` or the OData method is POST, PATCH, PUT or DELETE, the playground shall treat the request as a write.
- **REQ-04 — Method selector:** The OData tab shall offer a method selector with `GET` by default, `POST`, `PATCH`, `PUT` and `DELETE`.
- **REQ-04 — Body editor:** WHILE the OData method is POST, PATCH or PUT, the playground shall offer a JSON body editor.
- **REQ-04 — Body sent:** WHEN the playground sends an OData body, the playground shall send it with `Content-Type: application/json`.
- **REQ-04 — Body refused:** IF the OData body is not a JSON object, THEN the playground shall show "Body must be a JSON object" and send nothing.
- **REQ-04 — Write headers:** The OData headers panel shall offer optional `Prefer` (`return=minimal` or `return=representation`), `If-Match` and `If-None-Match` fields.
- **REQ-04 — Headers sent:** The playground shall send each of those headers only when its field is filled.
- **REQ-04 — Run a write:** WHEN the user runs a write with Dry run off, the playground shall send exactly one request on any environment.
- **REQ-04 — No confirmation:** The playground shall show no dialog, typed name, preflight or cancel step for a write.
- **REQ-04 — Dry-run write:** WHILE Dry run is on, the playground shall send the write with `X-Dry-Run: true` and show only the SQL preview.
- **REQ-04 — Dry run unchanged:** The playground shall leave the Dry run toggle as the user set it after any run, read or write, successful or not.
- **REQ-04 — Environment badge:** The run bar shall show the connection name and its environment badge.
- **REQ-04 — Badge never blocks:** The environment badge shall never block or delay a run.
- **REQ-04 — GraphQL result:** WHEN a mutation result arrives, the playground shall show `affectedRows` and `items` in the results table.
- **REQ-04 — OData result:** WHEN an OData write answers, the playground shall show the status, any `Location` or `OData-EntityId`, and any returned entity.
- **REQ-04 — Errors:** WHEN a write fails, the playground shall show the error code and message in the errors panel.
- **REQ-04 — Writes disabled hint:** WHEN the error code is `writes-disabled`, the playground shall add a hint with a link to the connection's detail page, where the policy is shown.
- **REQ-04 — Write limit display:** WHEN the error code is `write-limit-exceeded`, the playground shall show its `limit` and `affected` values.
- **REQ-04 — Limit sources:** The playground shall read those values from GraphQL `extensions` or from the OData annotations `@beehexa.limit` and `@beehexa.affected`.
- **REQ-04 — No automatic retry:** IF a write fails or its response is lost, THEN the playground shall not send it again by itself.
- **REQ-04 — No values:** The playground shall show no parameter value in the SQL preview or the errors panel.

## Invariants & Boundaries

- Binding invariants: INV-15 (dry run), INV-19 (no secret exposure), INV-24 (console design).
- Must not change: the API's neutral dry-run contract (the API has no default and no confirmation for writes); the read behavior of R5 stories 4 and 6.
- Out of scope: MCP writes and the system-mode rule (E08 story 3); undo; a policy edit form (Decision Y8).

## Verification

Fixture: component tests with a stubbed `fetch`; browser tests with Playwright against the console and BFF in front of a gateway test host whose registry holds the core fake dialect pack with its scripted driver, the connections `sales-prod` (environment `production`, writes allowed) and `sales-sandbox` (environment `sandbox`, writes allowed), as in R5 stories 4 and 6. No database is involved.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC4-1 | Happy | `sales-prod`, Dry run off, GraphQL `mutation{ deleteOrders(filter:{id:{eq:7}}){ affectedRows } }` | Run | The network log shows exactly one request, without `X-Dry-Run`; no dialog opens; the result shows `affectedRows 1`; the run bar shows `sales-prod` with the `Production` badge; Dry run is still off |
| AC4-2 | Happy | `sales-sandbox`, Dry run off | Run the AC4-1 mutation | Exactly one request, no dialog; same behavior as AC4-1 |
| AC4-3 | Happy | `sales-prod`, Dry run on | Run the AC4-1 mutation | One request with `X-Dry-Run: true`; the SQL preview shows the SQL and parameter types; the gateway driver spy shows zero target calls; Dry run is still on |
| AC4-4 | Happy | `sales-prod`, OData tab, Dry run off | Select `PATCH`, path `orders(7)`, body `{"status":"closed"}`, Run | One request `PATCH /proxy/rdbms-odata/orders(7)` with `Content-Type: application/json`; the result shows status 204 |
| AC4-5 | Happy | OData tab, `PUT orders(9)` with `If-None-Match: *` in the headers panel; the row does not exist | Run | The request carries `If-None-Match: *`; the result shows 201, the `Location` value and the entity |
| AC4-6 | Exceptional | `sales-prod`, Dry run off | Run `deleteOrders(filter:{})`; then switch to a connection whose policy forbids writes and run AC4-1 | `unbounded-write` in the errors panel; `writes-disabled` with the hint and the link to the connection detail page |
| AC4-7 | Exceptional | `sales-prod`; the write returns 409 `unique-violation` | Run a `createOrders` mutation | The errors panel shows `unique-violation` and its message with no parameter value; exactly one request was sent (no automatic retry) |
| AC4-8 | Edge | OData tab, method `POST` | Body `[1]`; then body `not json` | "Body must be a JSON object" both times; no request is sent |
| AC4-9 | Contract | — | `isWrite` and `writeKind` for every GraphQL operation kind and every OData method; the sent request for every write × Dry run × environment combination | A write is detected exactly for `mutation` and POST, PATCH, PUT, DELETE; every combination sends exactly one request and opens no dialog; `X-Dry-Run: true` is present exactly when Dry run is on |
| AC4-10 | Contract | Dry-run response of AC4-4 | Inspect the SQL preview DOM | The preview lists rows such as `$p0 String VARCHAR(20)` (fixture snapshot native type); the value `closed` appears only in the body editor |
| AC4-11 | Exceptional | GraphQL update answers 400 `write-limit-exceeded` with `extensions.limit` 1000 and `extensions.affected` 1001; OData PATCH answers the same code with `@beehexa.limit` 1000 and `@beehexa.affected` 1001 | Render each error | The errors panel shows `write-limit-exceeded`, limit 1000 and affected 1001 for both |
| AC4-12 | Happy | GraphQL `createOrders` result `{affectedRows:1, items:[{id:43,status:"open"}]}`; OData POST answered 201 with `Location` and an entity; OData DELETE answered 204 | Render each result | The results table shows `affectedRows` 1 and the item row; the OData panel shows 201, the `Location` value and the entity; then "204 No Content" |
| AC4-13 | Exceptional | OData `PATCH orders(7)` with `If-Match: "abc"` answered 412 `precondition-failed` | Render the error | The errors panel shows `precondition-failed` and its message |
| AC4-14 | Contract | Playground write components | Run the beehexa.design rules check | Components come from `@beehexa/shadcn-vue`; no confirm dialog component exists; the check passes |

| Requirement / invariant | Cases | Check Method |
| --- | --- | --- |
| REQ-04 Write detection, Run a write, No confirmation, Dry-run write, Dry run unchanged, Environment badge, Badge never blocks; INV-15 | AC4-1 … AC4-3, AC4-9 | Playwright, unit test |
| REQ-04 Method selector, Body editor, Body sent, Body refused, Write headers, Headers sent | AC4-4, AC4-5, AC4-8 | Playwright, component test |
| REQ-04 Errors, Writes disabled hint, Write limit display, Limit sources, No automatic retry | AC4-6, AC4-7, AC4-11, AC4-13 | Component test |
| REQ-04 GraphQL result, OData result | AC4-1, AC4-4, AC4-5, AC4-12 | Playwright, component test |
| REQ-04 No values; INV-19 | AC4-7, AC4-10 | Component test |
| INV-24 | AC4-14 | CI lint check |

Verify: In the console playground, a mutation or OData write with Dry run off is sent as exactly one request on a production or a sandbox connection with no dialog and shows its result; with Dry run on it shows only the SQL preview with zero target calls; Dry run is never changed by a run.

## References

- parent — [epic-gw-r6-mutations](../epic-gw-r6-mutations.md), section Requirements
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-writes-r6), sections Playground, Playground writes (R6), Notes
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12), sections Dry run, Error mapping
- design — [04-odata.md](../../../../arch-data-gateway/detail-design/04-odata.md#write-endpoint-contract-r6), sections Write endpoint contract (R6), Conditional requests, Idempotency of creates, Errors
- story — [R5 story 4: GraphQL playground in the console](../../epic-gw-r5-query/tickets/story-graphql-playground.md) and [R5 story 6: OData mode in the playground](../../epic-gw-r5-query/tickets/story-odata-playground.md) (the page and tab this story extends)

## Notes

- Decision: 2026-12-14 (Decisions N3, O3). Former S6 story 3. Dialect-neutral console work accepted on the core fake dialect pack; the Firebird console run is an epic `Done when` check, not a prerequisite.
- Decision: 2026-12-14 (Decision Y1, user; supersedes the former "Confirm mutations in the playground" scope). The gateway is an automation library: no confirmation dialog, typed name, dry-run preflight, cancel path or Dry run re-check exists for a write. Dry run is opt-in, off by default and never turned on by the console. The environment badge is display only. Both former open questions (preflight, re-check) are closed by this decision.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The write controls follow the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground).
- Decision: 2026-12-14 (source: 08, section Pages, Playground row; R5 epic Boundaries). The OData method selector and body editor live here, not in R5 story 6, because R5 is read-only and R6 adds the playground writes.
- Decision: 2026-12-14 (Decisions P5 and Y3). Write errors show `write-limit-exceeded` with `limit` and `affected`; GraphQL carries them in `extensions`, OData as the error instance annotations `@beehexa.limit` and `@beehexa.affected` (AC4-11).
- Decision: 2026-12-14 (Decisions Y2 and Y4). The headers panel passes `If-Match` and `If-None-Match` through to the gateway, which evaluates them as a service without ETags (AC4-5, AC4-13); creates are not idempotent, so the console never retries a write by itself (AC4-7).
- Decision: 2026-12-14 (Decision Y8). The policy is read-only in the console; the `writes-disabled` hint links to the connection detail page, where the policy is shown.
- Decision: 2026-12-14 (source: 01, section Write limit and policy limits; 10 registry). The environments are `sandbox` and `production`; constraint errors use the registry classes `unique-violation`, `foreign-key-violation`, `not-null-violation` and `check-violation`.
- Decision: 2026-12-14 (product owner). Cross-epic `after`: R5 6.4 (the playground page) and R5 6.6 (the OData tab).
- Risk: medium — a wrong write detection or a stray `X-Dry-Run` header would show a preview as a real write, or the reverse; AC4-9 covers every combination.
