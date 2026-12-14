---
id: 8
type: story
title: "Write SQL and errors for SAP SQL Anywhere"
parent: "epic-gw-dialect-sql-anywhere"
covers: ["REQ-04"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-7", "INV-12", "INV-13", "INV-15", "INV-19", "INV-20", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-anywhere.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-anywhere.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [7]
refined: true
hitl: false
risk: high
---

# Write SQL and errors for SAP SQL Anywhere

## Description

Every validated GraphQL mutation or OData key write becomes parameterized SAP SQL Anywhere DML that returns the written rows, with generated keys captured and supplied keys kept. Driver failures reach the caller as registry error codes.

## Requirements

Write forms and the error table live in the [dialect design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#syntax-per-area) and [Error map](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#error-map); the members are in [Pack contracts, Write and errors part](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#write-and-errors-part-story-8).

- **REQ-04 — Insert:** WHEN the core generates an insert, the SQL syntax shall return one `INSERT INTO t (…) VALUES (?, …)` statement per row.
- **REQ-04 — No multi-row `VALUES`:** The SQL syntax shall never emit a multi-row `VALUES` list.
- **REQ-04 — Generated key:** WHEN an insert omits the `AUTOINCREMENT` key, the SQL syntax shall return `SELECT @@identity` as the generated-key query.
- **REQ-04 — Supplied key:** WHEN an insert supplies the `AUTOINCREMENT` key, the SQL syntax shall write the supplied value with no extra clause.
- **REQ-04 — Update:** WHEN the core generates an update, the SQL syntax shall return one `UPDATE t SET c = ?, … WHERE <predicate>` statement.
- **REQ-04 — Delete:** WHEN the core generates a delete, the SQL syntax shall return one `DELETE FROM t WHERE <predicate>` statement.
- **REQ-04 — Returned rows:** WHEN a write asks for returned rows, the SQL syntax shall choose the core `ReselectByKey` strategy.
- **REQ-04 — No returned rows:** WHEN a write asks for no returned rows, the SQL syntax shall choose no return strategy.
- **REQ-04 — Upsert:** WHEN the core generates an upsert, the SQL syntax shall return one `INSERT INTO t (…) ON EXISTING UPDATE VALUES (?, …)` statement.
- **REQ-04 — Key-only upsert:** WHEN every upserted column is a key column, the SQL syntax shall render `ON EXISTING SKIP` instead of `ON EXISTING UPDATE`.
- **REQ-04 — One transaction:** WHEN a write has several statements, the core executor shall run them in one transaction on one connection.
- **REQ-04 — Execution errors:** IF a statement fails with a SQLCODE of the dialect design error map, THEN the error mapper shall return its registry code.
- **REQ-04 — SQLSTATE fallback:** IF the SQLCODE is 0, THEN the error mapper shall map the SQLSTATE of the dialect design error map.
- **REQ-04 — Unmapped errors:** IF an execution error is not in the error map, THEN the error mapper shall return null, so the core answers `database-error`.
- **REQ-04 — Error payload:** The error mapper shall return the SQLCODE and SQLSTATE without the driver message, the SQL text or a parameter value.
- **REQ-04 — Other exception types:** IF a provider exception does not derive from `DbException`, THEN the error mapper shall apply the execution table through `MapOther`.
- **REQ-04 — Statement timeout:** WHEN the executor's 30 s budget token cancels a command, the core executor shall return `statement-timeout`.
- **REQ-04 — Protocols:** WHEN a GraphQL mutation and its equivalent OData key write reach the pack, the core pipeline shall produce byte-identical SAP SQL Anywhere commands.
- **REQ-04 — Dry run:** IF a write carries `X-Dry-Run: true`, THEN the core pipeline shall return the statements without a target call.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-4 (deterministic SQL), INV-6 (native type binding), INV-7 (time and size bounds: 30 s command), INV-12 (generated identity keys), INV-13 (supplied identity keys), INV-15 (dry run), INV-19 (no secret exposure), INV-20 (one error registry), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) (implement them, do not fork them).
- The fixed 1,000-row limit for every write is a core rule (Decision P5); the pack adds no limit.
- Out of scope: other dialects; the translators, validator, base generator and executor (core pipeline); endpoints and console (R5, R6); idempotency of retried creates (owned by [R6 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md); no idempotency key in this plan); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Goldens

Write goldens in the core golden format, with the story 7 server, capabilities and snapshot, run as the dialect design [Golden files and runner](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#golden-files-and-runner) state. Inputs are the core write goldens ([core story 6](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md)) as `queryir` cases. `RET6` = `"id", "customer_id", "status", "total", "created_at", "shipped_at"`; `T2` = `2026-12-14T09:00:00Z`. Within each statement, parameters are named `p0`, `p1`, … in text order.

| ID | Input | Expected statements (role: SQL) | Parameters per statement; strategy |
|---|---|---|---|
| WS1 | W1 `orders-create.json` (generated `id`, Select 6) | Main: `INSERT INTO "sales"."orders" ("customer_id", "status", "total", "created_at") VALUES (?, ?, ?, ?)`; CaptureKeys: `SELECT @@identity` (`ResultColumns [id]`); ReadBack (`keyBound`): `SELECT RET6 FROM "sales"."orders" WHERE "id" = ?` | Main: `7` Int64 bigint, `open` String varchar(20), `55.5` Decimal numeric(12,2), `T2` DateTimeOffset; ReadBack: `p0` Int64 null; `ReselectByKey` |
| WS2 | W2: two rows | Main (row 1); CaptureKeys; Main (row 2, same SQL as row 1); CaptureKeys; ReadBack (`keyBound`) as WS1 | Main 2: `8`, `hold`, `1`, `T2`; `ReselectByKey` |
| WS3 | W3 / W10 `orders-update.json` (Select 6) | CaptureKeys: `SELECT "id" FROM "sales"."orders" WHERE "id" = ?`; Main (`keyBound`, `keyParameters [1]`): `UPDATE "sales"."orders" SET "status" = ? WHERE ("id" = ? AND "id" = ?)`; ReadBack (`keyBound`): `SELECT RET6 FROM "sales"."orders" WHERE "id" = ?` | `7`; `closed`, null, `7`; null; `ReselectByKey` |
| WS4 | W4 `orders-delete.json` (Select 6) | CaptureKeys: `SELECT "id" FROM "sales"."orders" WHERE "id" = ?`; ReadBefore (`keyBound`): `SELECT RET6 FROM "sales"."orders" WHERE ("id" = ? AND "id" = ?)`; Main (`keyBound`): `DELETE FROM "sales"."orders" WHERE ("id" = ? AND "id" = ?)` | `7`; null, `7`; null, `7`; `ReselectByKey` |
| WS5 | W5 `orders-upsert.json` | Main: `INSERT INTO "sales"."orders" ("id", "customer_id", "status", "total", "created_at", "shipped_at") ON EXISTING UPDATE VALUES (?, ?, ?, ?, ?, ?)`; ReadBack: `SELECT RET6 FROM "sales"."orders" WHERE "id" = ?` | `7`, `7`, `open`, `55.5`, `T2`, null DateTimeOffset; `7`; `ReselectByKey` |
| WS6 | W6: Insert with `Select = []` (PUT + `If-None-Match: *` + `return=minimal`): W1; W4 with `Select = []` (OData `return=minimal`) | Main only: the WS1 `INSERT`; the WS4 `DELETE` | as WS1, WS4; `None`; no CaptureKeys |
| WS7 | W7: update `Set {shipped_at: null, status: "x"}`, `Where Or[id = 7, id = 8]` (Select 6) | CaptureKeys: `SELECT "id" FROM "sales"."orders" WHERE ("id" = ? OR "id" = ?)`; Main (`keyBound`, `keyParameters [2]`): `UPDATE "sales"."orders" SET "status" = ?, "shipped_at" = ? WHERE ("id" = ? AND ("id" = ? OR "id" = ?))`; ReadBack (`keyBound`) | `7`, `8`; `x`, null, null, `7`, `8`; `ReselectByKey` |
| WS8 | W9: insert into `order_lines` rows `(7,1,3)` and `(7,2,1)` (key supplied, Select 3) | Main ×2: `INSERT INTO "sales"."order_lines" ("order_id", "line_no", "qty") VALUES (?, ?, ?)`; ReadBack: `SELECT "order_id", "line_no", "qty" FROM "sales"."order_lines" WHERE (("order_id" = ? AND "line_no" = ?) OR ("order_id" = ? AND "line_no" = ?))` | `7, 1, 3`; `7, 2, 1`; `7, 1, 7, 2`; `ReselectByKey`; no generated-key query |
| WS9 | Upsert into `order_tags` row `(7, "gift")` (every column is a key, Select 2) | Main: `INSERT INTO "sales"."order_tags" ("order_id", "tag") ON EXISTING SKIP VALUES (?, ?)`; ReadBack: `SELECT "order_id", "tag" FROM "sales"."order_tags" WHERE "order_id" = ? AND "tag" = ?` | `7`, `gift`; `7`, `gift`; `ReselectByKey` |
| WS10 | Insert into `orders` with `id` supplied: `{id: 9001, customer_id: 7, status: open, total: 55.5, created_at: T2}` (Select 6; `SuppliedIdentity [id]`, `KeyIsGenerated = false`) | Main: `INSERT INTO "sales"."orders" ("id", "customer_id", "status", "total", "created_at") VALUES (?, ?, ?, ?, ?)`; ReadBack: `SELECT RET6 FROM "sales"."orders" WHERE "id" = ?` | Main: `9001` Int64 bigint, `7`, `open`, `55.5`, `T2`; ReadBack: `9001`; `ReselectByKey`; no generated-key query, no CaptureKeys |
| WP1 | GraphQL `createOrders` (core AC3-3) and OData `POST orders` (core AC4-3) | Both byte-identical to WS1 | — |
| WP2 | GraphQL `updateOrders` / `deleteOrders` (core AC3-4) and OData `PATCH orders(7)` / `DELETE orders(7)` (core AC4-4) | Pairs byte-identical to WS3 and WS4 | — |
| WP3 | GraphQL `upsertOrders` (core AC3-5) and OData `PUT orders(7)` (core AC4-5) | Both byte-identical to WS5 | — |

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| SAW-1 REQ-04 Insert, Generated key, Supplied key, Update, Delete, Returned rows, No returned rows, Upsert, Key-only upsert, Protocols; INV-4, INV-6 | Golden cases WS1–WS10 and WP1–WP3 | Each compiled command equals its golden byte for byte, parameter types and native types included | Golden test (no DB) |
| SAW-2 INV-1, INV-2 | Every write golden through the core literal guard | No value text in the SQL; no `'`; no `NULL` keyword outside `IS NULL` / `IS NOT NULL`; every identifier is a quoted snapshot name | Golden test (no DB) |
| SAW-3 REQ-04 Insert, No multi-row `VALUES`, Generated key | Insert shape of 3 rows × 4 columns with a generated key; then with a supplied key | 3 statements with parameter order `[0,1,2,3]`, `[4,5,6,7]`, `[8,9,10,11]`; generated-key query `SELECT @@identity`; then none | Unit |
| SAW-4 REQ-04 Insert | WS1 with `MaxParameters = 4`; with 3 | Success (4 per statement); `too-many-parameters` | Unit |
| SAW-5 REQ-04 Generated key, One transaction; INV-12 | WS1 on a scripted connection: Main affects 1 row, `SELECT @@identity` returns `decimal 1201`, ReadBack returns the row | `AffectedRows 1`; one row with `id 1201`; events Begin, Main, CaptureKeys, ReadBack, Commit on one connection | Integration (mocked driver) |
| SAW-6 REQ-04 Upsert | WS5 on the scripted connection: Main affects 1 row, ReadBack returns the row | One row; one Commit | Integration (mocked driver) |
| SAW-14 REQ-04 Supplied key, Upsert; INV-13 | WS10 on the scripted connection: Main affects 1 row, ReadBack returns `id 9001`; then WS5 with the driver reporting 0 affected rows | WS10: `AffectedRows 1`, one row with `id 9001`, no `SELECT @@identity` run; WS5: `AffectedRows 1` (core upsert count) | Integration (mocked driver) |
| SAW-7 REQ-04 One transaction, Execution errors; INV-19 | WS2 with the second Main throwing SQLCODE -193 | 409 `unique-violation`, `providerErrorNumber -193`; Rollback, no Commit; no value or message in the error | Integration (mocked driver) |
| SAW-8 REQ-04 Execution errors; INV-20 | ODBC-shaped and provider-shaped doubles with SQLCODE -141, -143, -193, -196, -194, -198, -195, -209, -1091, -299, -157, -158, -638 | The registry codes of the design error map, same result for both shapes | Unit (error mapper) |
| SAW-9 REQ-04 SQLSTATE fallback | SQLCODE 0 with SQLSTATE 23505, 23503, 23502, 42W33; then 23000 | `unique-violation`, `foreign-key-violation`, `not-null-violation`, `schema-drift`; then null | Unit (error mapper) |
| SAW-10 REQ-04 Unmapped errors | SQLCODE -306, -210, -121, -131 | Null for each; the executor returns 502 `database-error` | Unit (error mapper) |
| SAW-15 REQ-04 Other exception types, Error payload | An `SAException`-shaped double not derived from `DbException`, SQLCODE -193; then a plain `InvalidOperationException` | 409 `unique-violation`, `providerErrorNumber -193`, `sqlState` only; then 502 `database-error` | Integration (mocked driver) |
| SAW-11 REQ-04 Statement timeout; INV-7 | RS1 (story 7) scripted to block until cancelled; the fake clock advanced 30 s | 504 `statement-timeout`; the command recorded `Cancel()`; `CommandTimeout` set but not relied on | Integration (mocked driver) |
| SAW-12 REQ-04 Execution errors | A read and a write each throwing SQLCODE -141 | 409 `schema-drift` for both | Integration (mocked driver) |
| SAW-13 REQ-04 Dry run; INV-15, INV-19 | WP1 with `X-Dry-Run: true` | Dry-run outcome with the three WS1 statements, parameter names and types, no values; zero driver calls | Integration (mocked driver) |
| INV-26 | The default test command | Every case above runs with no database; the real-DB case is skipped | CI run |
| INV-27 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates): the test creates `gw_test_sa.orders`, `order_lines` (FK), `order_tags` and a `CHECK (total >= 0)` on SAP SQL Anywhere 17, then runs WS1–WS10 and one violation of each kind, once per available driver mode | Same payloads as the mocked run; `@@identity` returns the new key; WS10 stores `id 9001` and a later insert without `id` gets a larger key (SA-RDB-9); `ON EXISTING UPDATE` updates and `ON EXISTING SKIP` keeps the row; SQLCODEs -193, -194, -198, -195, -209, -141 arrive as mapped; a 2-second `WAITFOR DELAY` cancelled by a 1-second test budget returns -299; afterwards the test drops the tables and user `gw_test_sa`, confirms a `SYS.SYSUSER` count of 0, and reports the removal | Real-DB test (opt-in) |

Verify: The SAP SQL Anywhere write goldens (one `INSERT` per row, `SELECT @@identity` for an omitted key, a supplied key read back by that key, `ON EXISTING UPDATE` and `ON EXISTING SKIP`) pass with no database, each GraphQL mutation equals its OData key write, and mocked driver errors map to the registry codes of the design error map.

## References

- parent — [epic-gw-dialect-sql-anywhere](../epic-gw-dialect-sql-anywhere.md), section Requirements
- design — [dialects/sql-anywhere.md](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#syntax-per-area), sections Syntax per area, Error map, Pack contracts (Write and errors part), Testing
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), section Dialect pack
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit and policy limits (Decision P5)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error code registry
- research — [SAP SQL Anywhere dialect digest](../../../../research-data-gateway/digests/dialect-sql-anywhere.md#error-codes), section Error codes
- story — [core story 6](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md), [core story 7](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md), [R6 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md), [Write SQL and errors for Firebird](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-write-sql-firebird.md)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#sap-sql-anywhere), section 2 (SA-RDB-6, SA-RDB-7, SA-RDB-9)

## Notes

- Decision: 2026-12-14 (Decision P1). Replaces former stories 3 and 5, the GraphQL and OData write stories of Decision O3; ids 3 and 5 are not reused.
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Decisions and open items; digest claims SA-W1, SA-W2, SA-U1). Every write returns rows through `ReselectByKey`; `INSERT … ON EXISTING UPDATE` cannot return its rows, and the `REFERENCING` form stays a non-blocking open item of the design.
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Decisions and open items). One `INSERT` per row in every case, because SAP SQL Anywhere rejects host variables in a multi-row `VALUES` (SA-W1).
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Syntax per area, Upsert). `ON EXISTING SKIP` when there is nothing to update, so a key-only upsert never touches `DEFAULT TIMESTAMP` or `LAST USER` columns.
- Decision: 2026-12-14 (Decision P3, source: dialect design Sources read S5). An omitted `AUTOINCREMENT` key is generated and captured with `SELECT @@identity` (WS1); a supplied key is written as given and read back by that key (WS10); SA-RDB-9 confirms the S5 behaviour on 17.
- Decision: 2026-12-14 (Decision P3 clarification, spine Decisions log). An upsert that omits the single-column `AUTOINCREMENT` key is rendered by core story 6 in this pack's Insert form (the WS1 statements).
- Decision: 2026-12-14 (Decision P5 item 1, source: spine Decisions log and 01 Write limit). The fixed 1,000-row write limit is enforced by the core validator and executor; the executor counts one affected row per upserted row, so an `ON EXISTING SKIP` row that reports 0 still counts 1 (SAW-14).
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Error map). The execution codes ship here and the connect codes with story 6; -299 maps to `statement-timeout` even when the budget token is not cancelled, because the registry has no closer code.
- Decision: 2026-12-14 (source: core story 6 Notes, R6 story 1 Notes). Idempotency of retried creates has one owner, R6 story 1; Decision Y4 settles it for every pack (not supported in this phase, stated in designs 03 and 04).
- Decision: 2026-12-14 (P1 consolidation, source: core stories 1 and 7). The core holds the violation error codes, the advisory command timeout with a mandatory budget token, the literal-guard escape allowance and `MapOther` for provider exceptions outside `DbException`.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver; the real-DB case runs only on a DevOps environment the user designates and never blocks the story.
- Assumption: with columns to update, `ON EXISTING UPDATE` also refreshes `DEFAULT TIMESTAMP` and `LAST USER` columns (SA-U1); accepted as engine behaviour.
- Assumption: a key from a default other than `AUTOINCREMENT` (for example `NEWID()`) is not captured by `@@identity`, so the caller supplies it; the design's `REFERENCING` open item would cover it.
- Assumption: `SELECT @@identity` returns a numeric value that story 7 reads as `long` (SAW-5; real-DB claim SA-RDB-6).
- Waits on 7 (Read SQL) because: the write goldens reuse the story 7 server, capabilities, harness and type mapper.
- Waits on 3.6 (core write SQL) because: the pack's write forms plug into the base write and upsert generator.
- Waits on 3.7 (core executor) because: the transaction, timeout and error-mapping checks run through the core executor and its doubles.
- Waits on 9.8 (Write SQL and errors for Firebird) because: Decision O1 builds each Firebird reference part before the same SAP SQL Anywhere part.
- Risk: high — a wrong write form or error map changes the wrong customer rows or hides a constraint failure.
- Extra check: a reviewer compares each SQLCODE and SQLSTATE of the design error map with the SQL Anywhere error lists (S4).
- Decision: 2026-12-14 (Decision Y17, architect R&D; PR review finding 5). A `ReselectByKey` update or delete with returned rows now captures the keys and runs one key-bound `Main` per captured key, with the key predicate before the filter, so the response lists exactly the rows mutated; the expected commands of WS3, WS4 and WS7 follow the [13a ReselectByKey plan](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#reselectbykey-plan). The pack's `Update` and `Delete` forms are unchanged.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
