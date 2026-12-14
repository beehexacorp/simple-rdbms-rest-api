---
id: 3
type: story
title: "Execute reads and mutations through MCP under the system mode rule"
parent: "epic-gw-mcp-agent-access"
covers: ["REQ-03"]
okrs: ["OKR-3"]
invariants: ["INV-1", "INV-5", "INV-7", "INV-8", "INV-9", "INV-16", "INV-19", "INV-22"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/07-mcp.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md"]
after: [2]
refined: true
hitl: false
risk: high
---

# Execute reads and mutations through MCP under the system mode rule

## Description

Agents sample, read and write rows through MCP only where the system mode allows the connection's environment, so that they can test the requests they build from the analyzed schema. Results come from the same pipeline as `/graphql` and `/odata`, and every write stays within the 1,000-row write limit.

## Requirements

- **REQ-03 — Access first:** WHEN an agent calls a sample, execute or mutate tool, the gateway shall apply the key's allowlist before the execution rule.
- **REQ-03 — Execution rule (INV-16):** IF the system mode is `sandbox` and the connection environment is `production`, THEN the gateway shall refuse the call with `execution-not-allowed`.
- **REQ-03 — Allowed:** WHEN the connection environment is `sandbox` or the system mode is `production`, the gateway shall run the call through the core pipeline.
- **REQ-03 — Denial content:** WHEN the gateway refuses a call by the execution rule, the gateway shall name the connection, environment and system mode and suggest `rdbms_validate_query`.
- **REQ-03 — Next call:** WHEN an operator changes the system mode or a connection environment, the gateway shall apply the change to the next tool call.
- **REQ-03 — Writes disabled:** IF a mutate tool targets a connection whose policy disallows writes, THEN the gateway shall refuse the call with `writes-disabled`.
- **REQ-03 — GraphQL read:** WHEN an agent calls `rdbms_execute_graphql` with a query, the gateway shall return the rows and page info that `/graphql` returns.
- **REQ-03 — OData read:** WHEN an agent calls `rdbms_execute_odata` with a `GET` path, the gateway shall return the rows and a relative `nextPath` when more rows exist.
- **REQ-03 — Wrong kind:** IF an execute tool receives a mutation or a mutate tool receives a query, THEN the gateway shall return `validation-failed` without a target call.
- **REQ-03 — Sample:** WHEN an agent calls `rdbms_sample_rows`, the gateway shall return up to `limit` rows of the visible columns, ordered by the primary key.
- **REQ-03 — Sample limit:** IF `rdbms_sample_rows` receives a `limit` above 20, THEN the gateway shall return `validation-failed`.
- **REQ-03 — Mutate:** WHEN an allowed agent calls a mutate tool, the gateway shall run the create, update, delete or upsert through the `/graphql` or `/odata` write pipeline.
- **REQ-03 — OData status:** WHEN `rdbms_mutate_odata` completes, the gateway shall return the HTTP status that `/odata` gives for the same request.
- **REQ-03 — Visible columns:** The gateway shall return only visible columns from the sample, execute and mutate tools.
- **REQ-03 — Insert limit (INV-8):** IF a mutate tool call inserts more than 1,000 rows, THEN the gateway shall return `write-limit-exceeded` before any target call.
- **REQ-03 — Affected-row limit (INV-9):** IF a mutate tool update, delete or upsert affects more than 1,000 rows, THEN the executor shall roll back the write.
- **REQ-03 — Limit error:** WHEN the executor rolls back an over-limit write, the gateway shall return `isError` `write-limit-exceeded` with `limit` and `affected`.
- **REQ-03 — Page size (INV-5):** IF a tool asks for more than 1,000 rows or the connection's `maxPageSize`, THEN the gateway shall return `page-size-exceeded`.
- **REQ-03 — Command time (INV-7):** IF a command runs past 30 seconds, THEN the gateway shall cancel it and return `statement-timeout`.
- **REQ-03 — Pipeline errors (INV-19):** IF the pipeline fails, THEN the gateway shall return `isError` with the registry code and no SQL, parameter value or driver message.
- **REQ-03 — Store outage (INV-22):** WHILE the system store is unavailable, the gateway shall run calls whose system mode and connection are cached.
- **REQ-03 — Uncached:** IF the system store is unavailable and the mode or the connection is not cached, THEN the gateway shall return `store-unavailable`.
- **REQ-03 — Log:** WHEN a tool call ends, the gateway shall write one `mcp.tool` record with tool, key id, connection id, outcome and duration only.
- **REQ-03 (OKR-3) — Refusal measurement:** WHEN the server-side MCP tests run, the test suite shall check each sample, execute and mutate tool in all four mode and environment combinations.

Tool input and output schemas are in [07 tool schemas](../../../../arch-data-gateway/detail-design/07-mcp.md#tool-input-and-output-schemas-r7-stories-2-and-3); the rule table is in [07 execution rule](../../../../arch-data-gateway/detail-design/07-mcp.md#execution-rule-system-mode--connection-environment).

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-5 (page size), INV-7 (time and size bounds), INV-8 (insert write limit), INV-9 (affected-row write limit), INV-16 (system-mode execution rule), INV-19 (no secret exposure), INV-22 (store outage)
- Must not change: the core pipeline and the E06/E07 response shaping (call them, do not fork them).
- Out of scope: a per-key read-only or write permission (keys are all or allowlist); human confirmation inside MCP (each client approves tool calls in its own UI); per-connection write caps (deferred, Decision P5).

## Verification

Cases run through the gateway test host and the in-process MCP client of story 1, with the SQLite in-memory store, fixture connections `c-sandbox` (sandbox) and `c-prod` (production) on the core fake dialect, the core scripted driver and a target factory spy. No database is involved.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC3-1 (Execution rule, Denial content; INV-16) | System mode `sandbox`; `rdbms_execute_graphql` on `c-prod` | `isError` `execution-not-allowed` with `environment: production`, `systemMode: sandbox` and a text that suggests `rdbms_validate_query`; zero target calls | MCP client test |
| AC3-2 (Next call, GraphQL read) | AC3-1, then `PUT /api/v1/system/mode` `production` with the current `If-Match`; driver scripted with 2 rows; the same call | Rows with every visible column as read, `customer_id` included; `pageInfo.endCursor` present | MCP client test |
| AC3-3 (OData read) | System mode `sandbox`; `rdbms_execute_odata` on `c-sandbox` `orders?$top=3` with `pageSize: 2`, then the returned `nextPath` | A page of 2 with `nextPath` containing `$skiptoken` and `$top=1`; then 1 row without `nextPath` | MCP client test |
| AC3-4 (Sample, Sample limit) | `c-sandbox`; `rdbms_sample_rows` `orders` with no limit; with `limit: 21` | A 10-row fetch (`FetchRows 11`) ordered by `id`; then `isError` `validation-failed` | MCP client test |
| AC3-5 (Writes disabled) | `c-sandbox` with `allowWrites = false`; `rdbms_mutate_graphql` `upsertOrders(item:{…})` | `isError` `writes-disabled`; zero target calls | MCP client test |
| AC3-6 (Mutate; INV-1) | `c-sandbox` with writes allowed; upsert scripted with 1 returned row; `upsertOrders(item:{…}){ affectedRows items{ id customer_id } }` | `{ affectedRows: 1, items: [ { id: 7, customer_id: 7 } ] }`; the command text and parameters equal core golden W5 | MCP client test (scripted driver) |
| AC3-7 (Mutate, OData status) | Same; PATCH scripted `NonQuery(1)`; DELETE scripted `NonQuery(0)`; `rdbms_mutate_odata` `PATCH orders(7)` `{"status":"closed"}`; `DELETE orders(9999)` | `{ status: 204, affectedRows: 1 }`; `isError` `key-not-found` | MCP client test (scripted driver) |
| AC3-8 (Wrong kind) | `rdbms_execute_graphql` with a mutation document; `rdbms_mutate_graphql` with a query | `isError` `validation-failed` each; zero target calls | MCP client test |
| AC3-9 (Access first) | Key allowlist `[c-sandbox]`; `rdbms_execute_graphql` on `c-prod` in production mode | `isError` `connection-not-allowed`, checked before the execution rule | MCP client test |
| AC3-10 (Pipeline errors, Command time; INV-7, INV-19) | The driver throws a fake exception "dup 's3cret'" mapped to `unique-violation`; another command blocked past 30 s on the fake clock; `rdbms_mutate_graphql` create; `rdbms_execute_graphql` | `isError` `unique-violation`; `isError` `statement-timeout`; no `s3cret`, SQL text or driver message in the result or the logs | MCP client test |
| AC3-11 (Store outage, Uncached; INV-22) | System mode `production` and `c-prod` cached; store made unavailable; `rdbms_execute_graphql` on `c-prod`; then on a connection never used | Rows returned; `isError` `store-unavailable` | MCP client test |
| AC3-12 (Log; INV-19) | AC3-2; inspect logs | One `mcp.tool` record with `Tool`, `KeyId`, `ConnectionId`, `Outcome ok` and `DurationMs`; the `gateway.command` record has no parameter value | Contract test |
| AC3-13 (Insert limit, Affected-row limit, Limit error; INV-8, INV-9) | `c-sandbox` with writes allowed; `rdbms_mutate_graphql` `createOrders` with 1,000 items, then 1,001 items; `rdbms_mutate_odata` `PATCH orders(7)` scripted `NonQuery(1000)`, then `NonQuery(1001)` | 1,000 items: `affectedRows: 1000`; 1,001 items: `isError` `write-limit-exceeded`, `limit: 1000`, `affected: 1001`, zero target calls; `NonQuery(1000)`: one `Commit`; `NonQuery(1001)`: `isError` `write-limit-exceeded`, `limit: 1000`, `affected: 1001`, one `Rollback`, no `Commit` | MCP client test (scripted driver) |
| AC3-14 (Page size; INV-5) | `rdbms_execute_graphql` and `rdbms_execute_odata` on `c-sandbox` with `pageSize: 1001` | `isError` `page-size-exceeded` each; zero target calls | MCP client test |
| AC3-15 (Allowed, Refusal measurement; OKR-3, INV-16) | Each of the five sample, execute and mutate tools, writes allowed on both connections: system mode `sandbox` on `c-prod` and on `c-sandbox`; system mode `production` on both | Sandbox mode: `c-prod` refused with `execution-not-allowed` and zero target calls, `c-sandbox` allowed; production mode: both allowed (20 cases) | MCP client test (parameterized) |

Verify: With system mode sandbox, an execute call on a production connection returns `execution-not-allowed`; after `PUT /system/mode` to production the same call returns rows, a mutate call with `allowWrites=false` returns `writes-disabled`, and a 1,001-item create returns `write-limit-exceeded` with no target call.

## References

- parent — [epic-gw-r7-mcp-and-remaining](../epic-gw-mcp-agent-access.md), sections Requirements and OKRs
- design — [07-mcp.md](../../../../arch-data-gateway/detail-design/07-mcp.md#execution-rule-system-mode--connection-environment), sections Execution rule and Tool input and output schemas
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit and policy limits
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#system-mode-decision-2026-12-11), sections System mode and Data-plane read cache
- story — [GraphQL writes](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md) ("7.1") and [OData key writes](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-odata-key-writes.md) ("7.2")

## Notes

- Decision: 2026-12-14 (Decision N3). Former S5 story 3 plus the MCP mutate tools of former S6 story 1.
- Decision: 2026-12-14 (Decision P5, user; source: 07 Execution rule, 01 Write limit). The mutate tools use the fixed 1,000-row write limit (`Limits.MaxWriteRows`): an insert over 1,000 rows is refused before any SQL, and an update, delete or upsert over 1,000 affected rows is rolled back. The per-connection caps of Decision P4 item 1 are superseded; AC3-13 tests 1,000 (pass) and 1,001 (fail).
- Decision: 2026-12-14 (Decision P4, user). The MCP purpose is to read the schema, build requests and execute them to test results; masking is out of scope and `hidden` columns stay out of results.
- Decision: 2026-12-14 (source: 07 Execution rule; 09 bounded contexts, "same pipeline, caller=mcp"). The tools call the same pipeline and shaping as HTTP; the caller is recorded only in the `mcp.tool` log record.
- Decision: 2026-12-14 (source: 07 Tool catalog, `rdbms_sample_rows` ≤ 20 rows). The sample limit is at most 20.
- Decision: 2026-12-14 (OKR-3 owner, PRD OKRs). This story owns the OKR-3 server-side measurement (AC3-15).
- Decision: 2026-12-14 (sequencing). Cross-epic prerequisites: "7.1" and "7.2" (write pipeline and shaping, which themselves build on the E06 read pipeline), "2.4" (system mode and read-through cache), "4.3" (connection environment and policy).
- Assumption: `rdbms_sample_rows` uses 10 rows when `limit` is absent.
- Assumption: `rdbms_execute_odata` returns `nextPath` relative to `/odata/`, so the agent passes it back as `path` without the gateway's public URL.
- Risk: high (proposed) — a fault in the guard lets an agent read or write a production database in sandbox mode, the failure OKR-3 exists to prevent.
- Extra check: a reviewer confirms in each of the five handlers that the allowlist and execution-rule checks run before any pipeline call, and records the result in the code review.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
