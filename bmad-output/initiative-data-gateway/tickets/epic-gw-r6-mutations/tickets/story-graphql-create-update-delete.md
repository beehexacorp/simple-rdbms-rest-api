---
id: 1
type: story
title: "Create, update, delete and upsert rows through /graphql"
parent: "epic-gw-r6-mutations"
covers: ["REQ-01"]
okrs: []
invariants: ["INV-1", "INV-8", "INV-9", "INV-10", "INV-11", "INV-12", "INV-13", "INV-14", "INV-15", "INV-19", "INV-20"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: ["3.2", "3.3", "3.6", "3.7", "3.8", "6.2"]
refined: true
hitl: false
risk: medium
---

# Create, update, delete and upsert rows through /graphql

## Description

An integrator creates, updates, deletes and upserts rows of one table with a primary key through `/graphql` mutations, or previews any of them with a dry run, and gets the written rows or a registry error. The story extends the R5 story 2 `/graphql` endpoint; the core pipeline does the guards, SQL and transaction.

## Requirements

- **REQ-01 — Execute:** WHEN `/graphql` receives one mutation root field without `X-Dry-Run: true`, the gateway shall run it through the core pipeline in one transaction.
- **REQ-01 — Payload:** WHEN a mutation commits, the gateway shall answer 200 with `affectedRows` and the selected `items` of the [03 mutation contract](../../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6).
- **REQ-01 — Upsert count:** WHEN `upsertX` commits, the gateway shall answer `affectedRows: 1` whatever count the driver reported.
- **REQ-01 — No items:** WHEN `items` is not selected, the gateway shall run the write without a returning statement.
- **REQ-01 — No match:** WHEN an update or delete matches no row, the gateway shall answer 200 with `affectedRows: 0` and `items: []`.
- **REQ-01 — Generated key:** WHEN `createX` omits an identity primary key, the gateway shall return the database-generated key in `items`.
- **REQ-01 — Supplied key:** WHEN `createX` or `upsertX` supplies an identity primary key, the gateway shall store and return the supplied value.
- **REQ-01 — Upsert as insert:** WHEN `upsertX` omits a single-column identity primary key, the gateway shall insert the row and return the generated key.
- **REQ-01 — Upsert key missing:** IF `upsertX` omits a primary-key column that is not a single-column identity, THEN the gateway shall answer 400 `validation-failed`.
- **REQ-01 — Refused key:** IF the database refuses a supplied identity key, THEN the gateway shall roll back and answer 403 `identity-override-denied`.
- **REQ-01 — Insert limit:** IF `createX` carries more than 1,000 items, THEN the gateway shall answer 400 `write-limit-exceeded` before any driver call.
- **REQ-01 — Affected-row limit:** IF `updateX`, `deleteX` or `upsertX` affects more than 1,000 rows, THEN the gateway shall roll back and answer 400 `write-limit-exceeded`.
- **REQ-01 — Limit fields:** WHEN the gateway answers `write-limit-exceeded`, the gateway shall put `limit` and `affected` in `errors[].extensions`.
- **REQ-01 — Unbounded write:** IF `updateX` or `deleteX` has an empty filter, THEN the gateway shall answer 400 `unbounded-write` with zero driver calls.
- **REQ-01 — Read-only target:** IF a mutation targets a view or a table without a primary key, THEN the gateway shall refuse it with `table-read-only` or `upsert-not-supported`.
- **REQ-01 — Guards:** IF the validator or generator refuses a mutation, THEN the gateway shall answer that code with its registry status in `errors[].extensions.code`.
- **REQ-01 — Guards in dry run:** WHILE a request carries `X-Dry-Run: true`, the gateway shall apply the same write guards and the insert limit.
- **REQ-01 — No write part:** IF the connection's dialect pack has no Write part, THEN the gateway shall answer 501 `dialect-write-not-available`.
- **REQ-01 — Driver errors:** IF the dialect pack maps a driver error to a registry code, THEN the gateway shall roll back and answer that code.
- **REQ-01 — Unmapped error:** IF a driver error has no mapping, THEN the gateway shall roll back and answer 502 `database-error` with the provider error number.
- **REQ-01 — Schema drift:** WHEN the gateway answers `schema-drift`, the gateway shall set the connection's `SchemaCurrent` condition to false.
- **REQ-01 — Connection errors:** IF opening the target fails, THEN the gateway shall answer `credentials-unreadable` or the `connect-*` code in `errors[]` with `data: null`.
- **REQ-01 — No leak:** IF a mutation fails, THEN the gateway shall return and log no parameter value, SQL text or driver message.
- **REQ-01 — Dry run:** WHEN a mutation carries `X-Dry-Run: true`, the gateway shall return every statement with parameter names and types and make no target call.
- **REQ-01 — No create idempotency:** The gateway shall process every `createX` as a new create and ignore an `Idempotency-Key` header.
- **REQ-01 — No confirmation:** The gateway shall run a mutation without any confirmation step on every connection environment.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-8 (insert write limit), INV-9 (affected-row write limit), INV-10 (bounded writes), INV-11 (read-only views), INV-12 (generated identity keys), INV-13 (supplied identity keys), INV-14 (refused key override), INV-15 (dry run), INV-19 (no secret exposure), INV-20 (one error registry).
- Must not change: the core pipeline contracts (call them, do not fork them); the `/graphql` read behavior of R5 story 2.
- Out of scope: translators, validator, SQL generation and execution (core pipeline); each dialect's DML and error numbers (the Write SQL story of each dialect pack); the server behavior for a supplied `0` key on MySQL and MariaDB (their Write SQL stories); create idempotency keys (Decision Y4).

## Verification

Fixture: API tests with the analyzed fixture connection (dialect `fake`, writes allowed), the core fake dialect pack and its variants (core story 8), and the core scripted driver with an event log (`Open`, `Begin`, `Execute`, `Commit`, `Rollback`, `Dispose`). No database is involved.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC1-1 | Happy | Main scripted with 1 returned row | The create request of the [03 mutation table](../../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6) | 200 `{affectedRows:1, items:[{id:43,status:"open"}]}`; the compiled command equals golden W1; events `Open, Begin, Execute, Commit, Dispose` |
| AC1-2 | Happy | Update scripted 1 row, `recordsAffected 1`; delete scripted the same | The update and delete requests | Payloads as in the 03 table; commands equal goldens W3 and W4; one `Commit` each |
| AC1-3 | Happy | Upsert scripted with 1 row and `recordsAffected 1`; then 2 (a MySQL-style update); then 0 (unchanged row) | The upsert request each | `affectedRows: 1` all three times (executor normalization); command equals golden W5 |
| AC1-4 | Edge | Variant `fake-reselect`; `updateOrders(filter:{status:{eq:"hold"}}, item:{status:"open"})`; capture returns ids 7 and 9 | Run | `affectedRows` 2 from Main; `items` = the two read-back rows in key order; all statements inside one transaction |
| AC1-5 | Edge | Update scripted `NonQuery(0)` | `updateOrders(filter:{id:{eq:9999}}, item:{status:"x"}){ affectedRows items{ id } }` | 200 `{affectedRows:0, items:[]}` |
| AC1-6 | Edge | — | `createOrders(items:[…]){ affectedRows }` without `items` | The Main statement has no returning clause (W6 shape); 200 `{affectedRows:1}` |
| AC1-7 | Exceptional | — | `deleteOrders(filter:{}){ affectedRows }` | 400 `unbounded-write` with `path ["deleteOrders"]` and `traceId`; zero driver calls |
| AC1-8 | Exceptional | Connection policy forbids writes | The update request, once with and once without `X-Dry-Run: true` | 403 `writes-disabled` both times; zero driver calls |
| AC1-9 | Exceptional | — | An upsert on `audit_log` (no PK) and an update on the view `open_orders`, field names from the fixture name map; `createOrders(items:[{status:"open"}])` without the NOT NULL `total` | 400 `upsert-not-supported`; 405 `table-read-only`; 400 `validation-failed` naming `total`; zero driver calls |
| AC1-10 | Exceptional | Variant registered without the Write part | The create request | 501 `dialect-write-not-available`; zero driver calls |
| AC1-11 | Exceptional | Main throws a driver error with message `dup key 's3cret-value'` that the fake pack maps to `unique-violation`; a second mapped to `foreign-key-violation`; a third with no mapping | The create request each | 409 `unique-violation`; 409 `foreign-key-violation`; 502 `database-error` with `providerErrorNumber`; one `Rollback`, no `Commit`; the body and logs hold no `s3cret-value` and no SQL |
| AC1-12 | Exceptional | Main throws an error mapped to `schema-drift` | The update request | 409 `schema-drift`; the connection's `SchemaCurrent` is false; rollback |
| AC1-13 | Happy | Variant `fake-reselect` | The upsert request with `X-Dry-Run: true` | 200 `data: null`; `extensions.operation = "upsert"`; statements `Main` then `ReadBack` with parameter names and types only; zero driver calls |
| AC1-14 | Contract | AC1-1 | Inspect the command log record | Statement hash, table, operation, rows and outcome only; values only bound as parameters |
| AC1-15 | Happy (Decision P3) | Main scripted with 1 returned row, `id = 9` | `createOrders(items:[{id:9,customer_id:7,status:"open",total:"55.5",created_at:"2026-12-14T09:00:00Z"}]){ affectedRows items{ id } }`; then AC1-1 without `id` | 200 `items:[{id:9}]` with the command equal to golden W13 (`id` bound as a parameter); then `items:[{id:43}]` with the command equal to W1 (no `id` column) |
| AC1-16 | Happy (Decision P3) | Upsert scripted with 1 returned row, `id = 500` | `upsertOrders(item:{id:500,customer_id:7,status:"open",total:"55.5",created_at:"…"}){ affectedRows items{ id } }` on the identity PK `orders.id` | 200 `{affectedRows:1, items:[{id:500}]}`; `id` 500 bound in the upsert values; never `upsert-not-supported` |
| AC1-17 | Exceptional (Decision P3) | Main throws an error that the fake pack maps to `identity-override-denied` | The AC1-15 create request | 403 `identity-override-denied`, `data: null`; one `Rollback`, no `Commit`; no driver message in body or logs |
| AC1-18 | Exceptional / edge (Decision P5) | Main scripted with 1,000 returned rows for the 1,000-item create; update scripted `NonQuery(1001)`, then `NonQuery(1000)` | `createOrders` with 1,001 items (body about 80 KB, under the 256 KB request limit); the same with `X-Dry-Run: true`; `createOrders` with 1,000 items; `updateOrders(filter:{status:{eq:"hold"}}, item:{status:"open"}){ affectedRows }` twice | The test asserts the 1,001-item body is under 256 KB. Create 1,001: 400 `write-limit-exceeded`, `extensions` `limit: 1000`, `affected: 1001`, `data: null`, zero driver calls, the same in dry run. Create 1,000: 200 `affectedRows: 1000`. Update 1,001: 400 `write-limit-exceeded`, `limit: 1000`, `affected: 1001`, one `Rollback`, no `Commit`. Update 1,000: 200 `{affectedRows: 1000}`, one `Commit` |
| AC1-19 | Happy / exceptional (Decision P3 clarification) | Upsert scripted with 1 returned row, `id = 44` | `upsertOrders(item:{customer_id:7,status:"open",total:"55.5",created_at:"…"}){ affectedRows items{ id } }` without `id`; an upsert on `customers_pk` (string PK) without its key | 200 `{affectedRows:1, items:[{id:44}]}` with the command in the Insert form (W1 shape); 400 `validation-failed` naming the key column, zero driver calls |
| AC1-20 | Exceptional | A connection with unreadable credentials; the scripted driver's open failure mapped to `connect-auth-failed` | The create request each | 409 `credentials-unreadable`; 422 `connect-auth-failed`; both in `errors[]` with `data: null` |
| AC1-21 | Contract (Decisions Y1, Y4) | Main scripted twice with 1 returned row, `id = 43`, then `id = 44`; the fixture connection set to environment `production` | The AC1-1 create request sent twice with `Idempotency-Key: k1` | Two inserts in the event log; `items:[{id:43}]` then `items:[{id:44}]`; no key stored; no confirmation step or extra header is required on `production` |

| Requirement / invariant | Cases | Check Method |
| --- | --- | --- |
| REQ-01 Execute, Payload, Upsert count, No items, No match | AC1-1 … AC1-6 | API test (scripted driver) |
| REQ-01 Unbounded write, Read-only target, Guards, Guards in dry run, No write part; INV-10, INV-11 | AC1-7 … AC1-10, AC1-19 | API test |
| REQ-01 Driver errors, Unmapped error, Schema drift, No leak; INV-19, INV-20 | AC1-11, AC1-12 | API test (log capture) |
| REQ-01 Connection errors | AC1-20 | API test |
| REQ-01 Generated key, Supplied key, Upsert as insert, Upsert key missing; INV-12, INV-13 | AC1-1, AC1-15, AC1-16, AC1-19 | API test (scripted driver) |
| REQ-01 Refused key; INV-14 | AC1-17 | API test |
| REQ-01 Insert limit, Affected-row limit, Limit fields; INV-8, INV-9 | AC1-18 | API test (scripted driver) |
| REQ-01 Dry run; INV-15 | AC1-13, AC1-18 (dry run) | API test (driver spy) |
| REQ-01 No create idempotency, No confirmation | AC1-21 | API test (scripted driver) |
| INV-1 | AC1-14 | Contract test |

Verify: Through the core fake dialect pack and a scripted driver, `createOrders`, `updateOrders(filter:{id:{eq:7}})`, `deleteOrders(filter:{id:{eq:7}})` and `upsertOrders` return `{affectedRows, items}` with commands equal to goldens W1, W3, W4 and W5; a create of 1,001 items returns 400 `write-limit-exceeded` with no driver call, an update that affects 1,001 rows is rolled back with the same code, and 1,000 rows pass; an empty filter returns `unbounded-write`; a dry run makes zero target calls.

## References

- parent — [epic-gw-r6-mutations](../epic-gw-r6-mutations.md), section Requirements
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6), sections Upsert (R6), Mutation endpoint contract (R6), Dry run, Error mapping
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit and policy limits (Decision P5)
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#validator-rules), section Validator rules
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#notes), section Notes
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- story — [R5 story 2: Read a table page through /graphql](../../epic-gw-r5-query/tickets/story-read-through-graphql.md) (the endpoint this story extends)
- story — [core story 6](../../epic-gw-core-pipeline/tickets/story-generate-write-sql.md), [core story 7](../../epic-gw-core-pipeline/tickets/story-execute-compiled-commands.md), [core story 8](../../epic-gw-core-pipeline/tickets/story-run-pipeline-end-to-end-with-fake-pack.md); [E05 story 2](../../epic-gw-r4-schema-and-monitoring/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (mutation SDL, dry run)
- story — [Write SQL and errors for MySQL](../../epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md), [Write SQL and errors for MariaDB](../../epic-gw-dialect-mariadb/tickets/story-write-sql-mariadb.md) (supplied `0` key)

## Notes

- Decision: 2026-12-14 (Decisions N3, P1). Former S6 story 1, narrowed to the `/graphql` mutation endpoint; it took `upsertX` from former story 3. The write-compiler contract and returned-row strategy are core story 6, the guards core story 2, the mutation mapping core story 3 and the transaction core story 7.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). One fixed 1,000-row write limit: a create of more than 1,000 items is refused before any driver call, also in a dry run; an update, delete or upsert over 1,000 affected rows is rolled back; both answer `write-limit-exceeded` with `limit` and `affected` (AC1-18).
- Decision: 2026-12-14 (Decision P3 and its clarification, user). An identity key is generated when omitted and stored as given when supplied; an upsert that omits a single-column identity primary key acts as an insert (AC1-19); a refused override answers 403 `identity-override-denied` (AC1-17); the endpoint relies on the executor's normalized upsert count (AC1-3).
- Decision: 2026-12-14 (Decision P5 item 2, implementing P4 item 3). A supplied `0` key is pack behavior, specified and tested in the MySQL and MariaDB Write SQL stories; this endpoint passes the value through and states no requirement for it.
- Decision: 2026-12-14 (source: core epic Notes and core story 6). The 2026-12-12 gaps are closed: SQL Server `OUTPUT` with triggers and `RETURNING` per dialect belong to the dialect packs; `schema-drift` on writes is AC1-12; idempotency is settled by Decision Y4.
- Decision: 2026-12-14 (product owner). Cross-epic `after`: core 3.2 (guards), 3.3 (mutation translation), 3.6 (write SQL), 3.7 (transaction and write limit), 3.8 (fake pack harness) and R5 6.2 (the `/graphql` endpoint this story extends).
- Decision: 2026-12-14 (Decision Y4, architect R&D; [03 Mutation endpoint contract](../../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6); RFC 9110 §9.2.2; draft-ietf-httpapi-idempotency-key-header-09 §2.5.1). Create idempotency is not supported in this phase: a mutation is a `POST`, which is not idempotent; the gateway ignores `Idempotency-Key` and stores no keys; a client reads by key before retrying a create, or uses `upsertX` where a safe retry is needed (AC1-21). Closes validation report S7.
- Decision: 2026-12-14 (Decision Y3, architect R&D). GraphQL keeps `limit` and `affected` of `write-limit-exceeded` in `errors[].extensions` (AC1-18); only the OData body places them as instance annotations (story 2).
- Decision: 2026-12-14 (Decision Y1, user). The gateway is an automation library: no mutation needs a confirmation step, on any environment (AC1-21).
- Risk: medium — a wrong guard or limit lets an integrator change more rows than intended, but the core validator and executor enforce the same rules underneath.
