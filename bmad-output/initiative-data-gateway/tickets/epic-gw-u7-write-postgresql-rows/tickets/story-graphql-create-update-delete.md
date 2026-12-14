---
id: 4
type: story
title: "Create, update, delete and upsert rows through /graphql"
parent: epic-gw-u7-write-postgresql-rows
covers: ["E07-REQ-05", "E07-REQ-06"]
okrs: []
invariants: ["INV-1", "INV-3", "INV-4", "INV-8", "INV-9", "INV-10", "INV-11", "INV-12", "INV-13", "INV-14", "INV-15", "INV-19", "INV-20"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md"]
after: [1, 2, 3, "21.1", "21.2", "21.5", "22.3"]
refined: true
hitl: false
risk: medium
---

# Create, update, delete and upsert rows through /graphql

## Description

An integrator creates, updates, deletes and upserts rows of one PostgreSQL table with a primary key through `/graphql` mutations, or previews any of them with a dry run, and gets the written rows or a registry error. The story extends the story 22.3 `/graphql` endpoint; the core pipeline does the guards, SQL and transaction.

## Requirements

- **E07-REQ-05 — Execute:** WHEN `/graphql` receives one mutation root field without `X-Dry-Run: true`, the gateway shall run it through the core pipeline in one transaction.
- **E07-REQ-05 — Payload:** WHEN a mutation commits, the gateway shall answer 200 with `affectedRows` and the selected `items` of the [03 mutation contract](../../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6).
- **E07-REQ-05 — Upsert count:** WHEN `upsertX` commits, the gateway shall answer `affectedRows: 1` whatever count the driver reported.
- **E07-REQ-05 — No items:** WHEN `items` is not selected, the gateway shall run the write without a returning statement.
- **E07-REQ-05 — No match:** WHEN an update or delete matches no row, the gateway shall answer 200 with `affectedRows: 0` and `items: []`.
- **E07-REQ-05 — Generated key:** WHEN `createX` omits an identity primary key, the gateway shall return the database-generated key in `items`.
- **E07-REQ-05 — Supplied key:** WHEN `createX` or `upsertX` supplies an identity primary key, the gateway shall store and return the supplied value.
- **E07-REQ-05 — Upsert as insert:** WHEN `upsertX` omits a single-column identity primary key, the gateway shall insert the row and return the generated key.
- **E07-REQ-05 — Upsert key missing:** IF `upsertX` omits a primary-key column that is not a single-column identity, THEN the gateway shall answer 400 `validation-failed`.
- **E07-REQ-05 — Refused key:** IF the database refuses a supplied identity key, THEN the gateway shall roll back and answer 403 `identity-override-denied`.
- **E07-REQ-05 — Insert limit:** IF `createX` carries more than 1,000 items, THEN the gateway shall answer 400 `write-limit-exceeded` before any driver call.
- **E07-REQ-05 — Affected-row limit:** IF `updateX`, `deleteX` or `upsertX` affects more than 1,000 rows, THEN the gateway shall roll back and answer 400 `write-limit-exceeded`.
- **E07-REQ-05 — Limit fields:** WHEN the gateway answers `write-limit-exceeded`, the gateway shall put `limit` and `affected` in `errors[].extensions`.
- **E07-REQ-05 — Unbounded write:** IF `updateX` or `deleteX` has an empty filter, THEN the gateway shall answer 400 `unbounded-write` with zero driver calls.
- **E07-REQ-05 — Read-only target:** IF a mutation targets a view or a table without a primary key, THEN the gateway shall refuse it with `table-read-only` or `upsert-not-supported`.
- **E07-REQ-05 — Guards:** IF the validator or generator refuses a mutation, THEN the gateway shall answer that code with its registry status in `errors[].extensions.code`.
- **E07-REQ-05 — Guards in dry run:** WHILE a request carries `X-Dry-Run: true`, the gateway shall apply the same write guards and the insert limit.
- **E07-REQ-05 — No write part:** IF the connection's dialect pack has no Write part, THEN the gateway shall answer 501 `dialect-write-not-available`.
- **E07-REQ-05 — Driver errors:** IF the dialect pack maps a driver error to a registry code, THEN the gateway shall roll back and answer that code.
- **E07-REQ-05 — Unmapped error:** IF a driver error has no mapping, THEN the gateway shall roll back and answer 502 `database-error` with the extension `sqlState`.
- **E07-REQ-05 — Schema drift:** WHEN the gateway answers `schema-drift`, the gateway shall set the connection's `SchemaCurrent` condition to false.
- **E07-REQ-05 — Connection errors:** IF opening the target fails, THEN the gateway shall answer `credentials-unreadable` or the `connect-*` code in `errors[]` with `data: null`.
- **E07-REQ-05 — No leak:** IF a mutation fails, THEN the gateway shall return and log no parameter value, SQL text or driver message.
- **E07-REQ-05 — Dry run:** WHEN a mutation carries `X-Dry-Run: true`, the gateway shall return every statement with parameter names and types and make no target call.
- **E07-REQ-05 — No create idempotency:** The gateway shall process every `createX` as a new create and ignore an `Idempotency-Key` header.
- **E07-REQ-05 — No confirmation:** The gateway shall run a mutation without any confirmation step on every connection.
- **E07-REQ-06 — End to end:** WHEN a GraphQL mutation or its OData twin runs with the PostgreSQL pack, the pipeline shall return the affected count and the rows.
- **E07-REQ-06 — Same command:** WHEN equivalent GraphQL and OData writes execute, the pipeline shall send byte-identical PostgreSQL commands to the driver.
- **E07-REQ-06 — One commit:** WHEN a pipeline write succeeds, the pipeline shall return the `Write` outcome after exactly one `Commit` event.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-3 (one table, no raw SQL), INV-4 (deterministic SQL), INV-8 (insert write limit), INV-9 (affected-row write limit), INV-10 (bounded writes), INV-11 (read-only views), INV-12 (generated identity keys), INV-13 (supplied identity keys), INV-14 (refused key override), INV-15 (dry run), INV-19 (no secret exposure), INV-20 (one error registry).
- Must not change: the core pipeline contracts (call them, do not fork them); the `/graphql` read behavior of story 22.3.
- Out of scope: translators, validator, SQL generation and execution (stories 21.1, 21.2, 23.1 and 23.2); each dialect's DML and error numbers (PostgreSQL story 23.3, Firebird story 25.4); the server behavior for a supplied `0` key on MySQL and MariaDB (roadmap packs, Decision Z3); create idempotency keys (Decision Y4); the playground (story 23.6).

## Verification

Fixture: API tests with the analyzed fixture connection `sales-pg` (dialect `postgresql`, server PostgreSQL 19.0, the core fixture snapshot, writes allowed), the PostgreSQL pack (stories 21.7 and 23.3) and the core scripted ADO.NET doubles of story 19.2 as the mocked Npgsql driver, with an event log (`Open`, `Begin`, `Execute`, `Commit`, `Rollback`, `Dispose`). Rows marked *seam* run a core fake pack variant or a stubbed pack member, because no release-1 pack shows that behavior; they are unit-test seams, not acceptance (Decision Z4). No database is involved.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC1-1 | Happy | Main scripted with 1 returned row | The create request of the [03 mutation table](../../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6) | 200 `{affectedRows:1, items:[{id:43,status:"open"}]}`; the compiled command equals PostgreSQL golden W1 (story 23.3); events `Open, Begin, Execute, Commit, Dispose` |
| AC1-2 | Happy | Update scripted 1 row, `recordsAffected 1`; delete scripted the same | The update and delete requests | Payloads as in the 03 table; commands equal PostgreSQL goldens W3 and W4; one `Commit` each |
| AC1-3 | Happy | Upsert scripted with 1 row and `recordsAffected 1`; then 2 (a MySQL-style update); then 0 (unchanged row) | The upsert request each | `affectedRows: 1` all three times (executor normalization); command equals PostgreSQL golden W5 |
| AC1-4 | Edge (*seam*) | Variant `fake-reselect` (PostgreSQL returns rows through `RETURNING`); `updateOrders(filter:{status:{eq:"hold"}}, item:{status:"open"})`; capture returns ids 7 and 9 | Run | `affectedRows` 2 from Main; `items` = the two read-back rows in key order; all statements inside one transaction |
| AC1-5 | Edge | Update scripted `NonQuery(0)` | `updateOrders(filter:{id:{eq:9999}}, item:{status:"x"}){ affectedRows items{ id } }` | 200 `{affectedRows:0, items:[]}` |
| AC1-6 | Edge | — | `createOrders(items:[…]){ affectedRows }` without `items` | The Main statement has no `RETURNING` clause (PostgreSQL W6 shape); 200 `{affectedRows:1}` |
| AC1-7 | Exceptional | — | `deleteOrders(filter:{}){ affectedRows }` | 400 `unbounded-write` with `path ["deleteOrders"]` and `traceId`; zero driver calls |
| AC1-8 | Exceptional | Connection policy forbids writes | The update request, once with and once without `X-Dry-Run: true` | 403 `writes-disabled` both times; zero driver calls |
| AC1-9 | Exceptional | — | An upsert on `audit_log` (no PK) and an update on the view `open_orders`, field names from the fixture name map; `createOrders(items:[{status:"open"}])` without the NOT NULL `total` | 400 `upsert-not-supported`; 405 `table-read-only`; 400 `validation-failed` naming `total`; zero driver calls |
| AC1-10 | Exceptional (*seam*) | The PostgreSQL pack registered with `Parts = Connect \| Analyze \| Read` (the state before story 23.3) | The create request | 501 `dialect-write-not-available`; zero driver calls |
| AC1-11 | Exceptional | Main throws `PostgresException` `23505` whose message holds `dup key 's3cret-value'`; a second `23503`; a third `40001` (no mapping) | The create request each | 409 `unique-violation`; 409 `foreign-key-violation`; 502 `database-error` with `errors[0].extensions.sqlState = 40001`; one `Rollback`, no `Commit`; the body and logs hold no `s3cret-value` and no SQL |
| AC1-12 | Exceptional | Main throws `PostgresException` `42703` (mapped to `schema-drift` by story 23.3) | The update request | 409 `schema-drift`; the connection's `SchemaCurrent` is false; rollback |
| AC1-13 | Happy | — | The upsert mutation of `sales.order_lines` (field name from the fixture name map) with the key-only item `{order_id: 7, line_no: 1}` and `X-Dry-Run: true` | 200 `data: null`; `extensions.operation = "upsert"`; statements `Main` (`ON CONFLICT ("order_id", "line_no") DO NOTHING`) then `ReadBack`, as PostgreSQL golden W8, with parameter names and types only; zero driver calls |
| AC1-14 | Contract | AC1-1 | Inspect the command log record | Statement hash, table, operation, rows and outcome only; values only bound as parameters |
| AC1-15 | Happy (Decision P3) | Main scripted with 1 returned row, `id = 9` | `createOrders(items:[{id:9,customer_id:7,status:"open",total:"55.5",created_at:"2026-12-14T09:00:00Z"}]){ affectedRows items{ id } }`; then AC1-1 without `id` | 200 `items:[{id:9}]` with the command equal to PostgreSQL golden W11 (`id` bound as a parameter, no `OVERRIDING`); then `items:[{id:43}]` with the command equal to W1 (no `id` column) |
| AC1-16 | Happy (Decision P3) | Upsert scripted with 1 returned row, `id = 500` | `upsertOrders(item:{id:500,customer_id:7,status:"open",total:"55.5",created_at:"…"}){ affectedRows items{ id } }` on the identity PK `orders.id` | 200 `{affectedRows:1, items:[{id:500}]}`; `id` 500 bound in the upsert values; never `upsert-not-supported` |
| AC1-17 | Exceptional (Decision P3, *seam*) | Main throws an error that a stubbed `Errors.MapExecution` returns as `identity-override-denied` (no release-1 pack raises it) | The AC1-15 create request | 403 `identity-override-denied`, `data: null`; one `Rollback`, no `Commit`; no driver message in body or logs |
| AC1-18 | Exceptional / edge (Decision P5) | Main scripted with 1,000 returned rows for the 1,000-item create; update scripted `NonQuery(1001)`, then `NonQuery(1000)` | `createOrders` with 1,001 items (body about 80 KB, under the 256 KB request limit); the same with `X-Dry-Run: true`; `createOrders` with 1,000 items; `updateOrders(filter:{status:{eq:"hold"}}, item:{status:"open"}){ affectedRows }` twice | The test asserts the 1,001-item body is under 256 KB. Create 1,001: 400 `write-limit-exceeded`, `extensions` `limit: 1000`, `affected: 1001`, `data: null`, zero driver calls, the same in dry run. Create 1,000: 200 `affectedRows: 1000`. Update 1,001: 400 `write-limit-exceeded`, `limit: 1000`, `affected: 1001`, one `Rollback`, no `Commit`. Update 1,000: 200 `{affectedRows: 1000}`, one `Commit` |
| AC1-19 | Happy / exceptional (Decision P3 clarification) | Upsert scripted with 1 returned row, `id = 44` | `upsertOrders(item:{customer_id:7,status:"open",total:"55.5",created_at:"…"}){ affectedRows items{ id } }` without `id`; an upsert on `customers_pk` (string PK) without its key | 200 `{affectedRows:1, items:[{id:44}]}` with the command in the PostgreSQL Insert form (no `ON CONFLICT`); 400 `validation-failed` naming the key column, zero driver calls |
| AC1-20 | Exceptional | A connection with unreadable credentials; a mocked Npgsql open failure `PostgresException` `28P01`, which the story 19.4 connect map returns as `connect-auth-failed` | The create request each | 409 `credentials-unreadable`; 422 `connect-auth-failed`; both in `errors[]` with `data: null` |
| AC1-21 | Contract (Decisions Y1, Y4) | Main scripted twice with 1 returned row, `id = 43`, then `id = 44` | The AC1-1 create request sent twice with `Idempotency-Key: k1` | Two inserts in the event log; `items:[{id:43}]` then `items:[{id:44}]`; no key stored; no confirmation step or extra header is required |
| AC1-22 | Happy (INV-3, INV-4) | The pairs `createOrders` / `POST orders`, `updateOrders` / `PATCH orders(7)`, `deleteOrders` / `DELETE orders(7)`, `upsertOrders` / `PUT orders(7)` (story 21.2 AC3-3 … AC3-5, story 21.3 AC4-3 … AC4-5) through `QueryPipeline.RunAsync` with the PostgreSQL pack; returning rows scripted | `RunAsync` each | Each pair is byte-identical and equal to PostgreSQL goldens W1, W3, W4, W5 (story 23.3); `Write` outcome with `AffectedRows 1`, one row, and one `Commit` event |

| Requirement / invariant | Cases | Check Method |
| --- | --- | --- |
| E07-REQ-05 Execute, Payload, Upsert count, No items, No match | AC1-1 … AC1-6 | API test (scripted driver) |
| E07-REQ-05 Unbounded write, Read-only target, Guards, Guards in dry run, No write part; INV-10, INV-11 | AC1-7 … AC1-10, AC1-19 | API test |
| E07-REQ-05 Driver errors, Unmapped error, Schema drift, No leak; INV-19, INV-20 | AC1-11, AC1-12 | API test (log capture) |
| E07-REQ-05 Connection errors | AC1-20 | API test |
| E07-REQ-05 Generated key, Supplied key, Upsert as insert, Upsert key missing; INV-12, INV-13 | AC1-1, AC1-15, AC1-16, AC1-19 | API test (scripted driver) |
| E07-REQ-05 Refused key; INV-14 | AC1-17 | API test |
| E07-REQ-05 Insert limit, Affected-row limit, Limit fields; INV-8, INV-9 | AC1-18 | API test (scripted driver) |
| E07-REQ-05 Dry run; INV-15 | AC1-13, AC1-18 (dry run) | API test (driver spy) |
| E07-REQ-05 No create idempotency, No confirmation | AC1-21 | API test (scripted driver) |
| INV-1 | AC1-14 | Contract test |
| E07-REQ-06 End to end, Same command, One commit; INV-3, INV-4 | AC1-22 | Integration (mocked driver) |
| E07-REQ-05, E07-REQ-06 in the console | Playground GraphQL tab on `sales-pg` (mocked Npgsql driver), Dry run off: **Run** the 03 create request with Main scripted to return 1 row; then `deleteOrders(filter:{}){ affectedRows }` → The result shows `affectedRows` 1 and the item row; then the errors panel shows `unbounded-write`; one request each, no dialog | Console (Playwright), accepted through story 23.6 |

Verify: Through the PostgreSQL pack and the mocked Npgsql driver, `createOrders`, `updateOrders(filter:{id:{eq:7}})`, `deleteOrders(filter:{id:{eq:7}})` and `upsertOrders` return `{affectedRows, items}` with commands equal to PostgreSQL goldens W1, W3, W4 and W5, the same as their OData twins; a create of 1,001 items returns 400 `write-limit-exceeded` with no driver call, an update that affects 1,001 rows is rolled back with the same code, and 1,000 rows pass; an empty filter returns `unbounded-write`; a dry run makes zero target calls. Accepted in the console through story 23.6 (Run mutations and OData writes from the playground): on `sales-pg` with Dry run off, a `createOrders` run shows `affectedRows` 1 and the item, and `deleteOrders(filter:{})` shows `unbounded-write`.

## References

- parent — [epic-gw-u7-write-postgresql-rows](../epic-gw-u7-write-postgresql-rows.md), section Requirements
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6), sections Upsert (R6), Mutation endpoint contract (R6), Dry run, Error mapping
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit and policy limits (Decision P5)
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#validator-rules), section Validator rules
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#notes), section Notes
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- story — [story 22.3: Read a table page through /graphql](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-graphql.md) (the endpoint this story extends)
- story — [story 23.1](story-generate-write-sql.md), [story 23.2](story-execute-writes-in-the-commandexecutor.md), [story 23.3](story-write-sql-postgresql.md), [story 21.5](../../epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) (pipeline); [story 21.6](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (mutation SDL, dry run wiring); [story 23.6](story-run-mutations-and-odata-writes-from-the-playground.md) (console acceptance)
- roadmap — [Write SQL and errors for MySQL](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md), [Write SQL and errors for MariaDB](../../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-write-sql-mariadb.md) (supplied `0` key; roadmap packs, Decision Z3)

## Notes

- Decision: 2026-12-14 (Decisions N3, P1). Former S6 story 1, narrowed to the `/graphql` mutation endpoint; it took `upsertX` from former story 3. The write-compiler contract and returned-row strategy are story 23.1, the guards story 21.1, the mutation mapping story 21.2 and the transaction story 23.2.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). One fixed 1,000-row write limit: a create of more than 1,000 items is refused before any driver call, also in a dry run; an update, delete or upsert over 1,000 affected rows is rolled back; both answer `write-limit-exceeded` with `limit` and `affected` (AC1-18).
- Decision: 2026-12-14 (Decision P3 and its clarification, user). An identity key is generated when omitted and stored as given when supplied; an upsert that omits a single-column identity primary key acts as an insert (AC1-19); a refused override answers 403 `identity-override-denied` (AC1-17); the endpoint relies on the executor's normalized upsert count (AC1-3).
- Decision: 2026-12-14 (Decision P5 item 2, implementing P4 item 3). A supplied `0` key is pack behavior, specified and tested in the MySQL and MariaDB Write SQL stories (roadmap packs, Decision Z3); this endpoint passes the value through and states no requirement for it.
- Decision: 2026-12-14 (source: core epic Notes and story 23.1). The 2026-12-12 gaps are closed: `RETURNING` per dialect belongs to the dialect packs (SQL Server `OUTPUT` with triggers returns with the roadmap SQL Server pack); `schema-drift` on writes is AC1-12; idempotency is settled by Decision Y4.
- Decision: 2026-12-14 (product owner). `after`: story 23.1 (write SQL), 23.2 (transaction and write limit), 23.3 (PostgreSQL write forms and errors), 21.1 (guards), 21.2 (mutation translation), 21.5 (pipeline) and 22.3 (the `/graphql` endpoint this story extends).
- Decision: 2026-12-14 (Decision Y4, architect R&D; [03 Mutation endpoint contract](../../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6); RFC 9110 §9.2.2; draft-ietf-httpapi-idempotency-key-header-09 §2.5.1). Create idempotency is not supported in this phase: a mutation is a `POST`, which is not idempotent; the gateway ignores `Idempotency-Key` and stores no keys; a client reads by key before retrying a create, or uses `upsertX` where a safe retry is needed (AC1-21). Closes validation report S7.
- Decision: 2026-12-14 (Decision Y3, architect R&D). GraphQL keeps `limit` and `affected` of `write-limit-exceeded` in `errors[].extensions` (AC1-18); only the OData body places them as instance annotations (story 23.5).
- Decision: 2026-12-14 (Decision Y1, user). The gateway is an automation library: no mutation needs a confirmation step, on any connection (AC1-21).
- Decision: 2026-12-14 (Decision Z2, user). The connection environment is roadmap with MCP, so AC1-21 no longer sets an environment and the No confirmation line names every connection.
- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U7). Old E07 story 1 now runs on the PostgreSQL pack with a mocked Npgsql driver instead of the core fake dialect pack, and absorbs the end-to-end write part of old E03 story 8 (E07-REQ-06, AC1-22 from the old AC8-3). AC1-4, AC1-10 and AC1-17 stay on seams because no release-1 pack shows those behaviors. Built in U7; its API tests move it to review, and it is done when the console check of story 23.6 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (architect r16; sources: [13a read and write execution](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-and-write-execution), `IErrorMapper.SqlStateOf` in [13a dialect pack contract](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#dialect-pack-contract), [PostgreSQL errors](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors)). `database-error` carries the extension `sqlState` (PostgreSQL SQLSTATE; Firebird `FbException.SQLSTATE`), never a provider error number; [03 error mapping](../../../../arch-data-gateway/detail-design/03-graphql.md#error-mapping) now says the same. E07-REQ-05 Unmapped error and AC1-11 name the field `sqlState`.
- Risk: medium — a wrong guard or limit lets an integrator change more rows than intended, but the core validator and executor enforce the same rules underneath.
