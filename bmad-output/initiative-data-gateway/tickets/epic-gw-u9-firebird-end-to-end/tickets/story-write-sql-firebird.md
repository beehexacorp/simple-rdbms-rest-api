---
id: 4
type: story
title: "Write SQL and errors for Firebird"
parent: epic-gw-u9-firebird-end-to-end
covers: ["E09-REQ-04", "E09-REQ-16", "E09-REQ-17", "E09-REQ-18"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-4", "INV-12", "INV-13", "INV-19", "INV-20", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/firebird.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-firebird.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [3, "23.1", "23.2", "23.3"]
refined: true
hitl: false
risk: high
---

# Write SQL and errors for Firebird

## Description

GraphQL mutations and OData key writes on a Firebird table become parameterized Firebird inserts, updates, deletes and upserts that return the written rows on Firebird 3.0, 4.0 and 5.0, so a developer can write Firebird rows from the playground. Firebird constraint, drift, type and timeout errors reach the developer as registry codes without the failing value.

## Requirements

Write forms, returned-row strategy per version and error rows: [dialect design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/firebird.md#syntax-per-area) and [Error map](../../../../arch-data-gateway/detail-design/dialects/firebird.md#error-map--driver-error--registry-code).

- **E09-REQ-04 — Insert per row:** WHEN an insert carries several rows, the Firebird pack shall emit one `INSERT … VALUES` statement per row, because Firebird has no multi-row `VALUES`.
- **E09-REQ-04 — Insert returned rows:** WHEN an insert asks for returned columns, the Firebird pack shall append `RETURNING` to each insert statement and mark each as returning rows.
- **E09-REQ-04 — Generated key:** WHEN an insert or upsert omits the identity key, the Firebird pack shall emit no override clause and return the generated key through `RETURNING`.
- **E09-REQ-04 — Update on 5.0:** WHEN the server is Firebird 5.0 or later, the Firebird pack shall emit `UPDATE … RETURNING` with the `Returning` strategy.
- **E09-REQ-04 — Update on 3.0/4.0:** WHEN the server is Firebird 3.x or 4.x, the Firebird pack shall emit `UPDATE` without `RETURNING`, with the `ReselectByKey` strategy.
- **E09-REQ-04 — Delete on 5.0:** WHEN the server is Firebird 5.0 or later, the Firebird pack shall emit `DELETE … RETURNING` with the `Returning` strategy.
- **E09-REQ-04 — Delete on 3.0/4.0:** WHEN the server is Firebird 3.x or 4.x, the Firebird pack shall emit `DELETE` without `RETURNING`, with the `ReselectByKey` strategy.
- **E09-REQ-04 — Upsert:** WHEN an upsert arrives, the Firebird pack shall emit `UPDATE OR INSERT … MATCHING` on the primary key columns, on every version.
- **E09-REQ-04 — Upsert returned row:** WHEN an upsert asks for returned columns, the Firebird pack shall append a single-row `RETURNING` on every version.
- **E09-REQ-04 — Key-only upsert:** WHEN an upsert row holds only key columns, the Firebird pack shall use the same `UPDATE OR INSERT … MATCHING` form.
- **E09-REQ-04 — No returned row:** WHEN a write asks for no returned columns, the Firebird pack shall omit `RETURNING` and use the `None` strategy.
- **E09-REQ-04 — No generated-key query:** The Firebird pack shall provide no generated-key query, because `RETURNING` reports identity and trigger-generated keys.
- **E09-REQ-04 — Text rules:** The Firebird pack shall add only keywords, commas, parentheses and single spaces to the shape's identifiers, markers and `Where` text.
- **E09-REQ-04 — Never emitted:** The Firebird pack shall never emit value text, a `NULL` value, `GEN_ID`, `NEXT VALUE FOR`, `MERGE`, `EXECUTE BLOCK` or `OVERRIDING USER VALUE`.
- **E09-REQ-04 — Multi-row result:** WHEN a multi-row insert runs, the executor shall return the rows of every insert statement and the sum of their affected rows.
- **E09-REQ-04 — Protocol parity:** WHEN a GraphQL mutation and its equivalent OData key write run through the pipeline, the gateway shall compile byte-identical Firebird DML.
- **E09-REQ-04 — Dry run:** WHEN a Firebird write is a dry run, the gateway shall return the compiled DML without any driver call.
- **E09-REQ-04 — Registration:** The Firebird pack shall add the `Write` part to its dialect registry entry.
- **E09-REQ-16 — Override clause:** WHEN an insert or upsert supplies a `GENERATED ALWAYS` identity key on 4.0 or later, the Firebird pack shall emit `OVERRIDING SYSTEM VALUE` after the column list.
- **E09-REQ-16 — BY DEFAULT key:** WHEN an insert or upsert supplies a `BY DEFAULT` identity key, the Firebird pack shall write the supplied value without an override clause.
- **E09-REQ-17 — Schema drift:** IF a statement fails with GDS 335544580 or 335544578, or SQLSTATE `42S02` or `42S22`, THEN the Firebird pack shall return `schema-drift`.
- **E09-REQ-17 — Unique key:** IF a statement fails with GDS 335544665 or 335544349, THEN the Firebird pack shall return `unique-violation`.
- **E09-REQ-17 — Foreign key:** IF a statement fails with GDS 335544466, THEN the Firebird pack shall return `foreign-key-violation`.
- **E09-REQ-17 — Not null:** IF a statement fails with GDS 335544347 whose message holds `*** null ***`, THEN the Firebird pack shall return `not-null-violation`.
- **E09-REQ-17 — Check:** IF a statement fails with GDS 335544558, or with 335544347 without `*** null ***`, THEN the Firebird pack shall return `check-violation`.
- **E09-REQ-17 — Value type:** IF a statement fails with GDS 335544914 or 335544916, THEN the Firebird pack shall return `type-mismatch`.
- **E09-REQ-17 — Timeout:** IF a statement fails with GDS 335545127, 335545128 or 335545129, THEN the Firebird pack shall return `statement-timeout`.
- **E09-REQ-17 — Row order:** WHEN several GDS numbers of one status vector match, the Firebird pack shall return the code of the first matching error-map row.
- **E09-REQ-17 — Error number:** WHEN the Firebird pack maps an execution error, it shall put the first GDS number in the `providerErrorNumber` extension.
- **E09-REQ-17 — Reads too:** WHEN a read fails on a dropped table or column, the gateway shall return 409 `schema-drift` through the same mapping.
- **E09-REQ-18 — Unmapped error:** IF an execution error matches no error-map row, THEN the Firebird pack shall return no code, so the executor returns `database-error`.
- **E09-REQ-18 — No driver message:** The Firebird pack shall keep the driver message out of every error; it reads the message only to classify GDS 335544347.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-4 (deterministic SQL), INV-12 (generated identity keys), INV-13 (supplied identity keys), INV-19 (no secret exposure), INV-20 (one error registry), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the base write generator ([story 23.1](../../epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md)) and the executor ([story 19.2](../../epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md), [story 23.2](../../epic-gw-u7-write-postgresql-rows/tickets/story-execute-writes-in-the-commandexecutor.md)), including the fixed 1,000-row write limit; implement the pack members, do not fork them.
- Must not change: the write endpoints and status codes of stories 23.4 and 23.5, and the playground writes of story 23.6.
- Follows: the PostgreSQL part of the same kind, [story 23.3 Write SQL and errors for PostgreSQL](../../epic-gw-u7-write-postgresql-rows/tickets/story-write-sql-postgresql.md) (Decision Z3).
- Out of scope: the translators and validator (stories 21.1–21.3); other dialects.

## Verification

Write goldens use the fixture snapshot and server `5.0.1` (`Fb5`) unless a row says `3.0.12` (`Fb3`) or `4.0.5`; FW14–FW17 use the identity-always snapshot ([dialect design, Fixture schema](../../../../arch-data-gateway/detail-design/dialects/firebird.md#fixture-schema) and [Golden sets](../../../../arch-data-gateway/detail-design/dialects/firebird.md#golden-sets)). Inputs are the story 21.2 IR files `orders-create.json`, `orders-update.json` (`status = closed` where `id = 7`), `orders-delete.json` (`id = 7`) and `orders-upsert.json`, re-targeted to entity `orders`. Shorthands: `RET6` = `"ID", "CUSTOMER_ID", "STATUS", "TOTAL", "CREATED_AT", "SHIPPED_AT"`; `INS4` = `INSERT INTO "ORDERS" ("CUSTOMER_ID", "STATUS", "TOTAL", "CREATED_AT")`; `T2` = `"2026-12-14T09:00:00.0000000"` (DateTime).

### Write goldens (QueryIR → SQL)

| ID | Type | Given | Then: statements (role: SQL / parameters) and `returnStrategy` |
|---|---|---|---|
| FW1 | Happy | `orders-create.json` | Main: `INS4 VALUES (@p0, @p1, @p2, @p3) RETURNING RET6` / `7` Int64 `BIGINT`, `"open"` String `VARCHAR(20)`, `"55.5"` Decimal `NUMERIC(12,2)`, `T2` DateTime `TIMESTAMP`; `ResultColumns` 6; `Returning` |
| FW2 | Contract | FW1 on `3.0.12` | Byte-identical to FW1 |
| FW3 | Edge | Insert of 2 rows (the FW1 row, then `customer_id 8, status hold, total 1, created_at T2`) | Main: `INS4 VALUES (@p0, @p1, @p2, @p3) RETURNING RET6` / row 1; Main: `INS4 VALUES (@p4, @p5, @p6, @p7) RETURNING RET6` / row 2; both with `ResultColumns` 6 (`ReturnsRows`); `Returning` |
| FW4 | Happy | `orders-update.json` | Main: `UPDATE "ORDERS" SET "STATUS" = @p0 WHERE "ID" = @p1 RETURNING RET6` / `"closed"`, `7`; `Returning` |
| FW5 | Happy | `orders-update.json` on `3.0.12` | CaptureKeys: `SELECT "ID" FROM "ORDERS" WHERE "ID" = @p0` / `7`; Main (`keyBound`, `keyParameters [1]`): `UPDATE "ORDERS" SET "STATUS" = @p0 WHERE ("ID" = @p1 AND "ID" = @p2)` / `"closed"`, null, `7`; ReadBack (`keyBound`): `SELECT RET6 FROM "ORDERS" WHERE "ID" = @p0` / null; `ReselectByKey` |
| FW6 | Happy | `orders-delete.json` | Main: `DELETE FROM "ORDERS" WHERE "ID" = @p0 RETURNING RET6` / `7`; `Returning` |
| FW7 | Happy | `orders-delete.json` on `3.0.12` | CaptureKeys: `SELECT "ID" FROM "ORDERS" WHERE "ID" = @p0` / `7`; ReadBefore (`keyBound`): `SELECT RET6 FROM "ORDERS" WHERE ("ID" = @p0 AND "ID" = @p1)` / null, `7`; Main (`keyBound`): `DELETE FROM "ORDERS" WHERE ("ID" = @p0 AND "ID" = @p1)` / null, `7`; `ReselectByKey` |
| FW8 | Happy | `orders-upsert.json` on `5.0.1` (FW8a) and `3.0.12` (FW8b) | Both: Main `UPDATE OR INSERT INTO "ORDERS" ("ID", "CUSTOMER_ID", "STATUS", "TOTAL", "CREATED_AT", "SHIPPED_AT") VALUES (@p0, @p1, @p2, @p3, @p4, @p5) MATCHING ("ID") RETURNING RET6` / `7, 7, "open", "55.5", T2, null` (DateTime); `Returning` |
| FW9 | Edge | Insert with `Select = []` (PUT + `If-None-Match: *` + `return=minimal`): FW1 (FW9a); `Select = []` (OData `return=minimal`): FW6 (FW9b), FW5 on `3.0.12` (FW9c) | Main only, no `RETURNING`, `ResultColumns []`, `None`: `INS4 VALUES (@p0, @p1, @p2, @p3)`; `DELETE FROM "ORDERS" WHERE "ID" = @p0`; `UPDATE "ORDERS" SET "STATUS" = @p0 WHERE "ID" = @p1` (no `CaptureKeys`/`ReadBack`) |
| FW10 | Happy | Upsert into `order_lines` of `(order_id 7, line_no 1, qty 3)` | Main: `UPDATE OR INSERT INTO "ORDER_LINES" ("ORDER_ID", "LINE_NO", "QTY") VALUES (@p0, @p1, @p2) MATCHING ("ORDER_ID", "LINE_NO") RETURNING "ORDER_ID", "LINE_NO", "QTY"` / `7, 1, 3`; `Returning` |
| FW11 | Edge | Upsert into `order_lines` of `(order_id 7, line_no 2)` only (`UpdateColumns` empty) | Main: `UPDATE OR INSERT INTO "ORDER_LINES" ("ORDER_ID", "LINE_NO") VALUES (@p0, @p1) MATCHING ("ORDER_ID", "LINE_NO") RETURNING "ORDER_ID", "LINE_NO", "QTY"` / `7, 2` |
| FW12 | Edge | Update `Set {shipped_at: null, status: "x"}`, `Where Or[id = 7, id = 8]` | Main: `UPDATE "ORDERS" SET "STATUS" = @p0, "SHIPPED_AT" = @p1 WHERE ("ID" = @p2 OR "ID" = @p3) RETURNING RET6` / `"x"`, null, `7`, `8` |
| FW13 | Edge | FW12 on `3.0.12` | CaptureKeys: `SELECT "ID" FROM "ORDERS" WHERE ("ID" = @p0 OR "ID" = @p1)` / `7, 8`; Main (`keyBound`, `keyParameters [2]`): `UPDATE "ORDERS" SET "STATUS" = @p0, "SHIPPED_AT" = @p1 WHERE ("ID" = @p2 AND ("ID" = @p3 OR "ID" = @p4))`; ReadBack (`keyBound`): `SELECT RET6 FROM "ORDERS" WHERE "ID" = @p0` / null; `ReselectByKey` |
| FW14 | Happy | Insert into `orders` (BY DEFAULT identity) with the key supplied: `id 9`, `customer_id 7`, `status open`, `total 55.5`, `created_at T2` | Main: `INSERT INTO "ORDERS" ("ID", "CUSTOMER_ID", "STATUS", "TOTAL", "CREATED_AT") VALUES (@p0, @p1, @p2, @p3, @p4) RETURNING RET6` / `9, 7, "open", "55.5", T2`; no `OVERRIDING`; `Returning` (also on `3.0.12`) |
| FW15 | Happy | FW14 over the identity-always snapshot on `5.0.1` (FW15a) and `4.0.5` (FW15b) | Main: `INSERT INTO "ORDERS" ("ID", "CUSTOMER_ID", "STATUS", "TOTAL", "CREATED_AT") OVERRIDING SYSTEM VALUE VALUES (@p0, @p1, @p2, @p3, @p4) RETURNING RET6` / as FW14; `Returning` |
| FW16 | Edge | FW1 (key omitted) over the identity-always snapshot on `5.0.1` | Byte-identical to FW1: no `OVERRIDING`; the generated `ID` comes back through `RETURNING` |
| FW17 | Happy | `orders-upsert.json` over the identity-always snapshot on `5.0.1` | Main: `UPDATE OR INSERT INTO "ORDERS" ("ID", "CUSTOMER_ID", "STATUS", "TOTAL", "CREATED_AT", "SHIPPED_AT") OVERRIDING SYSTEM VALUE VALUES (@p0, @p1, @p2, @p3, @p4, @p5) MATCHING ("ID") RETURNING RET6` / as FW8; `Returning` |

### Protocol goldens (request → SQL through the pack)

Server `5.0.1`. Each pair is byte-identical, and equal to the golden named.

| ID | Type | GraphQL / OData | Equals |
|---|---|---|---|
| FWP1 / FWP2 | Happy | `createOrders` (story 21.2 AC3-3) / `POST /odata/orders` (story 21.3 AC4-3) | FW1 |
| FWP3 / FWP4 | Happy | `updateOrders(filter: { id: { eq: 7 } }, set: { status: "closed" })` (story 21.2 AC3-4) / `PATCH /odata/orders(7)` (story 21.3 AC4-4) | FW4 |
| FWP5 / FWP6 | Happy | `deleteOrders(filter: { id: { eq: 7 } })` / `DELETE /odata/orders(7)` | FW6 |
| FWP7 / FWP8 | Happy | `upsertOrders` (story 21.2 AC3-5) / `PUT /odata/orders(7)` (story 21.3 AC4-5) | FW8a |

### Error goldens (driver error → code)

Run through the pure classifier and through `MapExecution` with a real `FbException` built by the `FbExceptionFactory` helper where only GDS numbers matter ([dialect design, Test helpers](../../../../arch-data-gateway/detail-design/dialects/firebird.md#test-helpers)).

| ID | GDS status vector (SQLSTATE; message) | Code |
|---|---|---|
| E1 | 335544569, 335544580 (`42S02`) | `schema-drift` |
| E2 | 335544569, 335544578 (`42S22`) | `schema-drift` |
| E3 | none; a `FakeDbException` with SQLSTATE `42S02` | `schema-drift` |
| E4 | 335544665 (`23000`) | `unique-violation` |
| E5 | 335544349 | `unique-violation` |
| E6 | 335544466, 335544838 | `foreign-key-violation` |
| E7 | 335544466, 335544839 | `foreign-key-violation` |
| E8 | 335544558 | `check-violation` |
| E9 | 335544347; `validation error for column "ORDERS"."STATUS", value "*** null ***"` | `not-null-violation` |
| E10 | 335544347; `validation error for column "ORDERS"."TOTAL", value "-5"` | `check-violation` |
| E11 | 335544321, 335544914 | `type-mismatch` |
| E12 | 335544321, 335544916 | `type-mismatch` |
| E13 | 335545129 | `statement-timeout` |
| E14 | 335544345 (`lock_conflict`); 335544336 (`deadlock`); 335544451 (`update_conflict`); 335544352 (`no_priv`) | `null` |
| E15 | a `FakeDbException("x", null, 0)` | `null` |

### Mocked-driver and contract cases

Run through `QueryPipeline` with this pack, `FakeTargetConnectionFactory` and the scripted `FakeDbConnection` (story 19.2).

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| FWM-1 | Happy (INV-12) | FW1 scripted `Rows(6 columns, 1 row, recordsAffected 1)` | `RunAsync` (create) | Events `Open, Begin, Execute, Commit, Dispose`; `AffectedRows 1`; one row of 6 values, holding the generated `ID` |
| FWM-2 | Happy | FW3, each `Main` scripted with one row | `RunAsync` | `AffectedRows 2`; two rows in insert order |
| FWM-3 | Happy | FW5 (`3.0.12`): `CaptureKeys` returns `7`, Main with `@p1 = 7` `NonQuery(1)`, ReadBack with `@p0 = 7` returns one row | `RunAsync` | Execute order CaptureKeys, Main, ReadBack; `Commit`; `AffectedRows 1`; one row |
| FWM-4 | Happy | FW7 (`3.0.12`): CaptureKeys returns `7`; ReadBefore with `@p0 = 7` returns one row; Main with `@p0 = 7` `NonQuery(1)` | `RunAsync` | Execute order CaptureKeys, ReadBefore, Main; the ReadBefore row returned; `AffectedRows 1` |
| FWM-5 | Edge | FW12 (`5.0.1`) scripted `Rows(6 columns, 2 rows, recordsAffected -1)` | `RunAsync` | `AffectedRows 2` (row count when −1); two rows |
| FWM-6 | Exceptional (INV-19) | FW1 scripted `Throw(FbException [335544665])`; FW1 scripted `Throw(FbException [335544347])` holding the message of E9 | `RunAsync` each | 409 `unique-violation`, then 400 `not-null-violation`; `Rollback`, no `Commit`; the response and the logs hold no value and no driver message |
| FWM-7 | Exceptional | Story 25.3 FR3 read scripted `Throw(FbException [335544569, 335544580])` | `RunAsync` | 409 `schema-drift` |
| FWM-8 | Happy | FWP1 … FWP8 with `DryRun = true` | `RunAsync` each | `DryRun` outcomes equal to the goldens; zero driver calls |
| FWM-9 | Contract (INV-1) | Every golden FW1 … FW17, FWP1 … FWP8 | `LiteralGuard` | No value text, no `'`, no `NULL` keyword other than in `IS NULL`/`IS NOT NULL`, no digits outside markers |
| FWM-10 | Contract | Stub shapes with `Returning = []` and non-empty for each member, on `Fb3` and `Fb5`, with `SuppliedIdentityAlways` false and true | Call `Insert`, `Update`, `Delete`, `Upsert` | `ReturnStrategy` per the design syntax table; `GeneratedKeyQuery` always `null`; every `ParameterOrder` index exists in the shape; every insert statement has `ReturnsRows = true`; `OVERRIDING SYSTEM VALUE` appears exactly when `SuppliedIdentityAlways` is true |
| FWM-12 | Happy (console) | Console through the BFF; the Firebird connection analyzed in story 25.2 (fixture snapshot, server 5.0.1); the mocked FirebirdClient scripted as FWM-1 | In the Playground, pick the Firebird connection, GraphQL tab, run the FWP1 `createOrders` mutation with **Dry run** on; then turn **Dry run** off and press **Run** | The dry run shows the FW1 SQL preview (`INSERT INTO "ORDERS" … RETURNING …`) with parameter names and types, no values and no driver call; the real run shows `affectedRows` 1 and the returned item with the generated `id`, with no confirmation step |
| FWM-11 | Exceptional | FW1 scripted `Throw(FbException [335544665])` with `SQLSTATE 23000` and `DbException.SqlState` null | `RunAsync` | 409 `unique-violation` with extensions `sqlState = 23000` (from `SqlStateOf`) and `providerErrorNumber = 335544665` |

| Requirement / invariant | Cases | Check method |
| --- | --- | --- |
| E09-REQ-04 (insert per row, returned rows, generated key, multi-row result) | FW1, FW2, FW3, FW16, FWM-1, FWM-2 | Golden test + integration (mocked driver) |
| E09-REQ-04 (update and delete per variant) | FW4 … FW7, FW12, FW13, FWM-3, FWM-4, FWM-5 | Golden test + integration (mocked driver) |
| E09-REQ-04 (upsert, returned row, key-only upsert) | FW8, FW10, FW11 | Golden test (no DB) |
| E09-REQ-04 (no returned row, no generated-key query, text rules, never emitted) | FW9, FWM-9, FWM-10 | Golden assertion + unit |
| E09-REQ-04 (protocol parity, dry run, registration) | FWP1 … FWP8, FWM-8 | Golden test + integration (mocked driver) |
| E09-REQ-16 | FW14, FW15, FW17, FWM-10 | Golden test + unit |
| E09-REQ-17 | E1 … E13, FWM-6, FWM-7, FWM-11 | Unit (error mapper) + integration |
| E09-REQ-18 | E14, E15, FWM-6 (no driver message) | Unit + integration |
| E09-REQ-04 (console) | FWM-12 | Console (Playwright, mocked FirebirdClient) |
| INV-1 | FWM-9 | Golden assertion |
| INV-2 | FW10, FW11 and every write golden: identifiers come only from the shape's snapshot names | Golden test |
| INV-4 | FW2, FW8a/FW8b, FWP1 … FWP8: equal input gives byte-identical DML and parameters | Golden test |
| INV-12 | FW16, FWM-1 | Golden test + integration |
| INV-13 | FW14, FW15, FW17 | Golden test |
| INV-19 | FWM-6 | Integration + log assertion |
| INV-20 | E1 … E13: every code exists in the [error-code registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry); E14, E15 fall back to `database-error` | Unit (registry lookup) |
| INV-26 | Every case above runs in the default test command with no database | CI |
| INV-27 | Claims RDB-W1 … RDB-W6 of the [dialect design](../../../../arch-data-gateway/detail-design/dialects/firebird.md#real-database-claims): opt-in `[Trait("Category","RealDb")]`, skipped by default, on the Real-DB claims list | Real-DB test (opt-in, designated environment) |

Verify: In the playground, a GraphQL `createOrders` on a Firebird connection against a mocked FirebirdClient shows `affectedRows` 1 and the returned item with the generated `id`, and the same write with **Dry run** on shows the Firebird `INSERT … RETURNING` preview; behind it, golden tests fix the Firebird DML and returned-row strategy for insert, update, delete and upsert on 5.0 and 3.0, `OVERRIDING SYSTEM VALUE` appears only for a supplied `GENERATED ALWAYS` key on 4.0+, and mocked driver errors map to their registry codes or `database-error`.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/epic-gw-u9-firebird-end-to-end.md
- design — [Firebird dialect design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/firebird.md#syntax-per-area), [Error map](../../../../arch-data-gateway/detail-design/dialects/firebird.md#error-map--driver-error--registry-code), [Write and error members](../../../../arch-data-gateway/detail-design/dialects/firebird.md#write-and-error-members-story-8)
- design — [02 upsert contract](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), [01 write limit](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)
- design — [10 error-code registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), [13 dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — [Firebird dialect digest](../../../../research-data-gateway/digests/dialect-firebird.md), claims FB-8 … FB-11, FB-17 … FB-19, FB-25
- story — [story 23.1, Generate write and upsert SQL in the base SqlGenerator](../../epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md); [story 23.2, Execute writes in the CommandExecutor](../../epic-gw-u7-write-postgresql-rows/tickets/story-execute-writes-in-the-commandexecutor.md); [story 23.3, Write SQL and errors for PostgreSQL](../../epic-gw-u7-write-postgresql-rows/tickets/story-write-sql-postgresql.md); [story 23.6, Run mutations and OData writes from the playground](../../epic-gw-u7-write-postgresql-rows/tickets/story-run-mutations-and-odata-writes-from-the-playground.md)

## Notes

- Decision: 2026-12-14 (Decision P1). Old E09 story 8; replaced the former Firebird stories 3 and 5, the GraphQL and OData write stories of Decision O3.
- Decision: 2026-12-14 (source: dialects/firebird.md, Decisions). Upsert is `UPDATE OR INSERT … MATCHING (pk) RETURNING` on every version (FB-10; `MERGE` rejected); inserts are one statement per row (FB-9); update and delete on 3.0/4.0 use the core re-select by key (FB-8).
- Decision: 2026-12-14 (source: dialects/firebird.md, Error map; 10 registry). The draft code `constraint-violation` does not exist; constraint errors map to `unique-violation`, `foreign-key-violation`, `not-null-violation` and `check-violation`.
- Decision: 2026-12-14 (source: dialects/firebird.md, Error map). `string_truncation` and `numeric_out_of_range` map to `type-mismatch` (400), the registry code for a value that does not fit its native type.
- Decision: 2026-12-14 (source: dialects/firebird.md, Error map). A domain `CHECK` failure reports `not_valid` without `*** null ***` and maps to `check-violation`; real-DB claim RDB-W4 checks the message text.
- Decision: 2026-12-14 (source: dialects/firebird.md, Error map and Open items). Lock conflicts and deadlocks return `database-error`; under the default `WAIT` transactions a blocked write ends as `statement-timeout` at the 30 s budget (RDB-W5).
- Decision: 2026-12-14 (P1 consolidation). Every insert statement returns rows and the executor appends them (C-1); the executor reads `sqlState` through `SqlStateOf` (C-12) and returns `statement-timeout` for a server-side timeout that cancels neither token (C-19).
- Decision: 2026-12-14 (Decision P3; source: dialects/firebird.md, Syntax per area, Insert and Upsert rows). `OVERRIDING SYSTEM VALUE` is emitted only for a supplied `GENERATED ALWAYS` key on 4.0 and later, in inserts and in `UPDATE OR INSERT`; real-DB claim RDB-W6 confirms that the engine accepts it in `UPDATE OR INSERT`.
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row limit for every write is a core rule (Decision P5); the pack adds no limit.
- Decision: 2026-12-14 (Decisions N4 and O2). RDB-W1 … RDB-W6 go to the [Real-DB claims list](spike-real-db-verification.md) (C-15, story 25.6) and never block the story.
- Decision: 2026-12-14 (Decisions Z3 and Z4). PostgreSQL is the reference dialect; this Firebird Write SQL part follows story 23.3, the PostgreSQL part of the same kind. It is visible on its own, because the playground writes of story 23.6 exist: FWM-12 is its console check.
- Risk: high — a wrong write form or returned-row strategy changes or reports the wrong customer rows on Firebird.
- Extra check: before acceptance, a second reviewer traces FW5, FW7 and FW13 (the 3.0/4.0 re-select paths) against the story 23.1 re-select cases to confirm the captured keys select exactly the rows that the update or delete changes.
- Decision: 2026-12-14 (Decision Y17, architect R&D; PR review finding 5). A `ReselectByKey` update or delete with returned rows now captures the keys and runs one key-bound `Main` per captured key, with the key predicate before the filter, so the response lists exactly the rows mutated; the expected commands of FW5, FW7, FW13, FWM-3 and FWM-4 follow the [13a ReselectByKey plan](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#reselectbykey-plan). The pack's `Update` and `Delete` forms are unchanged.
