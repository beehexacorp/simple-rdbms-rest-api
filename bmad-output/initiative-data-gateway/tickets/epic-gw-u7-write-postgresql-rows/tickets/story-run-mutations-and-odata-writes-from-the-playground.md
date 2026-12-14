---
id: 6
type: story
title: "Run mutations and OData writes from the playground"
parent: epic-gw-u7-write-postgresql-rows
covers: ["E07-REQ-08", "E07-REQ-09"]
okrs: []
invariants: ["INV-15", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md"]
after: [4, 5, "22.6"]
refined: true
hitl: false
risk: medium
---

# Run mutations and OData writes from the playground

## Description

A developer runs GraphQL mutations and OData writes against PostgreSQL from the console playground and sees the write result or the write error; with Dry run on, the same write shows its PostgreSQL write SQL without a target call. The playground adds no confirmation step to a write (Decision Y1). This is the console surface of U7: stories 23.1–23.5 are accepted through its checks.

## Requirements

- **E07-REQ-08 — Write detection:** WHEN the GraphQL operation is `mutation` or the OData method is POST, PATCH, PUT or DELETE, the playground shall treat the request as a write.
- **E07-REQ-08 — Method selector:** The OData tab shall offer a method selector with `GET` by default, `POST`, `PATCH`, `PUT` and `DELETE`.
- **E07-REQ-08 — Body editor:** WHILE the OData method is POST, PATCH or PUT, the playground shall offer a JSON body editor.
- **E07-REQ-08 — Body sent:** WHEN the playground sends an OData body, the playground shall send it with `Content-Type: application/json`.
- **E07-REQ-08 — Body refused:** IF the OData body is not a JSON object, THEN the playground shall show "Body must be a JSON object" and send nothing.
- **E07-REQ-08 — Write headers:** The OData headers panel shall offer optional `Prefer` (`return=minimal` or `return=representation`), `If-Match` and `If-None-Match` fields.
- **E07-REQ-08 — Headers sent:** The playground shall send each of those headers only when its field is filled.
- **E07-REQ-08 — Run a write:** WHEN the user runs a write with Dry run off, the playground shall send exactly one request on any connection.
- **E07-REQ-08 — No confirmation:** The playground shall show no dialog, typed name, preflight or cancel step for a write.
- **E07-REQ-08 — Dry-run write:** WHILE Dry run is on, the playground shall send the write with `X-Dry-Run: true` and show only the SQL preview.
- **E07-REQ-08 — Dry run unchanged:** The playground shall leave the Dry run toggle as the user set it after any run, read or write, successful or not.
- **E07-REQ-08 — Connection label:** WHILE a write runs, the run bar shall keep showing the connection's name and dialect without blocking or delaying the run.
- **E07-REQ-08 — GraphQL result:** WHEN a mutation result arrives, the playground shall show `affectedRows` and `items` in the results table.
- **E07-REQ-08 — OData result:** WHEN an OData write answers, the playground shall show the status, any `Location` or `OData-EntityId`, and any returned entity.
- **E07-REQ-08 — Errors:** WHEN a write fails, the playground shall show the error code and message in the errors panel.
- **E07-REQ-08 — Writes disabled hint:** WHEN the error code is `writes-disabled`, the playground shall add a hint with a link to the connection's detail page, where the policy is shown.
- **E07-REQ-08 — Write limit display:** WHEN the error code is `write-limit-exceeded`, the playground shall show its `limit` and `affected` values.
- **E07-REQ-08 — Limit sources:** The playground shall read those values from GraphQL `extensions` or from the OData annotations `@beehexa.limit` and `@beehexa.affected`.
- **E07-REQ-08 — No automatic retry:** IF a write fails or its response is lost, THEN the playground shall not send it again by itself.
- **E07-REQ-08 — No values:** The playground shall show no parameter value in the SQL preview or the errors panel.
- **E07-REQ-09 — Write SQL preview:** WHEN a dry-run write response arrives, the playground shall show each statement's SQL with its parameter names, types and native types.
- **E07-REQ-09 — Statement order:** WHEN a dry-run write holds several statements, the playground shall show them in execution order with their roles.
- **E07-REQ-09 — No write part:** IF the connection's dialect pack has no Write part, THEN the gateway shall answer a mutation dry run with 501 `dialect-write-not-available`.
- **E07-REQ-09 — Unreadable credentials:** IF the connection's credentials are unreadable, THEN the gateway shall still answer a mutation dry run without opening the target.
- **E07-REQ-09 — Dry-run values:** The gateway shall carry parameter names and types, never parameter values, in mutation dry-run responses and logs.

## Invariants & Boundaries

- Binding invariants: INV-15 (dry run), INV-19 (no secret exposure), INV-24 (console design).
- Must not change: the API's neutral dry-run contract (the API has no default and no confirmation for writes); the read behavior, run bar and **Next page** of story 22.6; the read dry run of stories 21.6, 21.8 and 21.9.
- Out of scope: MCP writes and the system-mode rule (roadmap with [MCP agent access](../../../../../docs/ProductRoadmap.md#mcp-agent-access), Decision Z2); the environment badge (roadmap, Decision Z2); undo; a policy edit form (Decision Y8).

## Verification

Fixture: component tests with a stubbed `fetch`; API tests and browser tests with Playwright against the console and BFF in front of a gateway test host whose registry holds the PostgreSQL pack (stories 21.7 and 23.3) with the mocked Npgsql driver (the core scripted ADO.NET doubles of story 19.2), and two analyzed connections on the core fixture snapshot: `sales-pg` (dialect `postgresql`, writes allowed) and `sales-pg-readonly` (policy forbids writes). Rows marked "accepts 23.n" are the console checks of the backend stories of U7; rows marked *seam* use a pack part list that no release-1 pack has. No database is involved.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC6-1 | Happy (accepts 23.4) | `sales-pg`, Dry run off, GraphQL `mutation{ deleteOrders(filter:{id:{eq:7}}){ affectedRows } }`, Main scripted `NonQuery(1)` | Run | The network log shows exactly one request, without `X-Dry-Run`; no dialog opens; the result shows `affectedRows 1`; the run bar shows `sales-pg` and `PostgreSQL`; Dry run is still off |
| AC6-2 | Happy (accepts 23.1, 23.3) | `sales-pg`, Dry run on | Run `createOrders` with two items | One request with `X-Dry-Run: true`; the SQL preview shows one `INSERT INTO "sales"."orders" ("customer_id", "status", "total", "created_at") VALUES (@p0, @p1, @p2, @p3), (@p4, @p5, @p6, @p7) RETURNING …` and its parameter table (name, type, native type) with no value; the gateway driver spy shows zero target calls; Dry run is still on |
| AC6-3 | Happy (accepts 23.3) | `sales-pg`, Dry run on | Run the upsert mutation of `sales.order_lines` with the key-only item `{order_id: 7, line_no: 1}` | The preview lists `Main` (`… ON CONFLICT ("order_id", "line_no") DO NOTHING`) then `ReadBack`, in that order, each with its parameters |
| AC6-4 | Happy (accepts 23.5) | `sales-pg`, OData tab, Dry run off, Main scripted `NonQuery(1)` | Select `PATCH`, path `orders(7)`, body `{"status":"closed"}`, Run | One request `PATCH /proxy/rdbms-odata/orders(7)` with `Content-Type: application/json`; the result shows status 204 |
| AC6-5 | Happy (accepts 23.5) | OData tab, `PUT orders(9)` with `If-None-Match: *` in the headers panel; the existence read scripted empty and the insert returning `id = 9` | Run | The request carries `If-None-Match: *`; the result shows 201, the `Location` value and the entity |
| AC6-6 | Exceptional (accepts 23.4) | `sales-pg`, Dry run off | Run `deleteOrders(filter:{})`; then select `sales-pg-readonly` and run AC6-1 | `unbounded-write` in the errors panel; `writes-disabled` with the hint and the link to the connection detail page |
| AC6-7 | Exceptional (accepts 23.3) | `sales-pg`; Main scripted to throw `PostgresException` `23505` whose message and `Detail` hold `s3cret-value` | Run a `createOrders` mutation | The errors panel shows `unique-violation` and its fixed message with no `s3cret-value`; exactly one request was sent (no automatic retry) |
| AC6-8 | Edge | OData tab, method `POST` | Body `[1]`; then body `not json` | "Body must be a JSON object" both times; no request is sent |
| AC6-9 | Contract | — | `isWrite` and `writeKind` for every GraphQL operation kind and every OData method; the sent request for every write × Dry run combination | A write is detected exactly for `mutation` and POST, PATCH, PUT, DELETE; every combination sends exactly one request and opens no dialog; `X-Dry-Run: true` is present exactly when Dry run is on |
| AC6-10 | Contract | Dry-run response of AC6-4 with Dry run on | Inspect the SQL preview DOM | The preview lists rows such as `@p0 String varchar(20)` (fixture snapshot native type); the value `closed` appears only in the body editor |
| AC6-11 | Exceptional (accepts 23.2, 23.4, 23.5) | GraphQL `updateOrders(filter:{status:{eq:"hold"}}, item:{status:"open"}){ affectedRows }` with Main scripted `NonQuery(1001)`; OData `PATCH orders(7)` with Main scripted `NonQuery(1001)` | Run each | The errors panel shows `write-limit-exceeded`, limit 1000 and affected 1001 for both (from `extensions` and from `@beehexa.limit` / `@beehexa.affected`) |
| AC6-12 | Happy (accepts 23.4, 23.5) | GraphQL `createOrders` returning `{affectedRows:1, items:[{id:43,status:"open"}]}`; OData POST answered 201 with `Location` and an entity; OData DELETE answered 204 | Run each | The results table shows `affectedRows` 1 and the item row; the OData panel shows 201, the `Location` value and the entity; then "204 No Content" |
| AC6-13 | Exceptional | OData `PATCH orders(7)` with `If-Match: "abc"`, existence read scripted with 1 row | Run | The errors panel shows `precondition-failed` and its message |
| AC6-14 | Exceptional (*seam*) | The PostgreSQL pack registered with `Parts = Connect \| Analyze \| Read`; `mutation { deleteOrders(filter:{id:{eq:7}}) { affectedRows } }` with `X-Dry-Run: true` | `POST /graphql` | 501 `dialect-write-not-available`; zero driver calls |
| AC6-15 | Edge | `sales-pg` flagged `CredentialsReadable = false`; the AC6-2 create with `X-Dry-Run: true` | `POST /graphql` | 200 dry run as AC6-2; the target connection factory was not called |
| AC6-16 | Contract (INV-19) | The AC6-2 and AC6-10 dry runs | Inspect the responses and the captured gateway logs | Parameter names and types only; no request value (`open`, `closed`, `55.5`) appears |
| AC6-17 | Contract | Playground write components | Run the beehexa.design rules check | Components come from `@beehexa/shadcn-vue`; no confirm dialog component exists; the check passes |

| Requirement / invariant | Cases | Check Method |
| --- | --- | --- |
| E07-REQ-08 Write detection, Run a write, No confirmation, Dry-run write, Dry run unchanged, Connection label; INV-15 | AC6-1, AC6-2, AC6-9 | Playwright, unit test |
| E07-REQ-08 Method selector, Body editor, Body sent, Body refused, Write headers, Headers sent | AC6-4, AC6-5, AC6-8 | Playwright, component test |
| E07-REQ-08 Errors, Writes disabled hint, Write limit display, Limit sources, No automatic retry | AC6-6, AC6-7, AC6-11, AC6-13 | Playwright, component test |
| E07-REQ-08 GraphQL result, OData result | AC6-1, AC6-4, AC6-5, AC6-12 | Playwright, component test |
| E07-REQ-08 No values; INV-19 | AC6-7, AC6-10 | Component test |
| E07-REQ-09 Write SQL preview, Statement order; INV-15 | AC6-2, AC6-3, AC6-10 | Playwright |
| E07-REQ-09 No write part | AC6-14 | API test (*seam*) |
| E07-REQ-09 Unreadable credentials, Dry-run values; INV-15, INV-19 | AC6-15, AC6-16 | API test (driver spy, log capture) |
| INV-24 | AC6-17 | CI lint check |

Verify: In the console playground on the PostgreSQL connection `sales-pg` (mocked Npgsql driver), a mutation or OData write with Dry run off is sent as exactly one request with no dialog and shows its result; with Dry run on, a two-item `createOrders` shows the PostgreSQL `INSERT … RETURNING …` preview with parameter types and zero target calls; an update scripted to affect 1,001 rows shows `write-limit-exceeded` with limit 1000 and affected 1001; Dry run is never changed by a run.

## References

- parent — [epic-gw-u7-write-postgresql-rows](../epic-gw-u7-write-postgresql-rows.md), section Requirements
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-writes-r6), sections Playground, Playground writes (R6), Notes
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12), sections Dry run, Error mapping
- design — [04-odata.md](../../../../arch-data-gateway/detail-design/04-odata.md#write-endpoint-contract-r6), sections Metadata and dry-run routes (R4), Write endpoint contract (R6), Conditional requests, Idempotency of creates, Errors
- design — [PostgreSQL design, Write forms](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#write-forms)
- story — [story 22.6: Developers run reads and page rows in the playground](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-developers-run-reads-and-page-rows-in-the-playground.md), [story 21.8](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-a-graphql-reads-postgresql-sql-in-the-playground.md) and [story 21.9](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-an-odata-reads-postgresql-sql-in-the-playground.md) (the page and tabs this story extends); [story 21.6](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (read dry run and endpoint wiring)
- story — [story 23.1](story-generate-write-sql.md), [story 23.2](story-execute-writes-in-the-commandexecutor.md), [story 23.3](story-write-sql-postgresql.md), [story 23.4](story-graphql-create-update-delete.md), [story 23.5](story-odata-key-writes.md) (accepted through this story)

## Notes

- Decision: 2026-12-14 (Decisions N3, O3). Former S6 story 3. Dialect-neutral console work; Firebird's console write run is a check of U9.
- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U7; Z2–Z5 hand-off, E05.2 row). Old E07 story 4 now runs on the PostgreSQL pack with a mocked Npgsql driver instead of the core fake dialect pack, and absorbs the mutation dry run of old E05 story 2 (E07-REQ-09: the "No write part" 501 line and case, and the dry-run rules applied to mutations), so the U5 part (story 21.6) drops its wait on the write generator. AC6-2, AC6-3, AC6-6, AC6-7, AC6-11 and AC6-12 are the console checks of stories 23.1–23.5. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (Decision Z2, user; [08 Playground writes](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-writes-r6)). The connection environment and its badge are roadmap with MCP: the run bar shows the connection name and dialect only, the former `sales-prod` / `sales-sandbox` pair became `sales-pg` and `sales-pg-readonly`, and the former sandbox-only case was dropped as a duplicate of AC6-1.
- Decision: 2026-12-14 (Decision Y1, user; supersedes the former "Confirm mutations in the playground" scope). The gateway is an automation library: no confirmation dialog, typed name, dry-run preflight, cancel path or Dry run re-check exists for a write. Dry run is opt-in, off by default and never turned on by the console. Both former open questions (preflight, re-check) are closed by this decision.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The write controls follow the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground).
- Decision: 2026-12-14 (source: 08, section Pages, Playground row). The OData method selector and body editor live here, not in story 21.9 or 22.6, because U5 and U6 are read-only and U7 adds the playground writes.
- Decision: 2026-12-14 (source: [03 Notes](../../../../arch-data-gateway/detail-design/03-graphql.md#notes), P1 consolidation). Dry-run parameters are `{ name, type, nativeType }`, for mutations as for reads.
- Decision: 2026-12-14 (Decisions P5 and Y3). Write errors show `write-limit-exceeded` with `limit` and `affected`; GraphQL carries them in `extensions`, OData as the error instance annotations `@beehexa.limit` and `@beehexa.affected` (AC6-11).
- Decision: 2026-12-14 (Decisions Y2 and Y4). The headers panel passes `If-Match` and `If-None-Match` through to the gateway, which evaluates them as a service without ETags (AC6-5, AC6-13); creates are not idempotent, so the console never retries a write by itself (AC6-7).
- Decision: 2026-12-14 (Decision Y8). The policy is read-only in the console; the `writes-disabled` hint links to the connection detail page, where the policy is shown.
- Decision: 2026-12-14 (source: 10 registry). Constraint errors use the registry classes `unique-violation`, `foreign-key-violation`, `not-null-violation` and `check-violation`.
- Decision: 2026-12-14 (product owner). `after`: story 23.4 (GraphQL writes), 23.5 (OData writes) and 22.6 (the playground real run this story extends).
- Risk: medium — a wrong write detection or a stray `X-Dry-Run` header would show a preview as a real write, or the reverse; AC6-9 covers every combination.
