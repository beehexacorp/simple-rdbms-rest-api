---
id: 8
type: story
title: "Write SQL and errors for SQL Server 2012+"
parent: "epic-gw-dialect-sql-server"
covers: ["REQ-04"]
okrs: []
invariants: ["INV-1", "INV-4", "INV-12", "INV-13", "INV-14", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-server.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [7, "13.8"]
refined: true
hitl: false
risk: medium
---

# Write SQL and errors for SQL Server 2012+

## Description

GraphQL mutations and OData key writes on a SQL Server 2012+ table compile to one parameterized batch that equals its golden SQL and returns the written rows, also on tables with triggers. Identity keys follow Decision P3, and every driver error reaches the caller as one registry code with no driver text.

## Requirements

- **REQ-04 — Returning batch:** WHEN a write asks for returned rows, the SQL Server pack shall emit `SET NOCOUNT ON`, `DECLARE @out TABLE`, the DML with `OUTPUT … INTO @out`, then `SELECT … FROM @out`.
- **REQ-04 — Declared types:** The SQL Server pack shall declare each `@out` column with its native display type, and a `timestamp` column as `binary(8)`.
- **REQ-04 — Deleted rows:** WHEN a delete returns rows, the SQL Server pack shall output the `deleted.` columns.
- **REQ-04 — No returned rows:** WHEN an insert, update or delete returns no rows, the SQL Server pack shall emit the plain DML statement without `SET NOCOUNT ON`.
- **REQ-04 — Never emitted:** The SQL Server pack shall never emit `MERGE`, `IF`, `SCOPE_IDENTITY()`, `@@IDENTITY`, `TRY…CATCH`, `THROW` or `OUTPUT` without `INTO`.
- **REQ-04 — Insert rows:** WHEN an insert carries 1,000 rows or fewer, the SQL Server pack shall emit one `INSERT … VALUES` statement with one row constructor per row.
- **REQ-04 — Generated identity:** WHEN an insert omits an identity key, the SQL Server pack shall return the generated key through `OUTPUT inserted.[k]`.
- **REQ-04 — Update and delete:** WHEN an update or delete compiles, the SQL Server pack shall use the validated filter as the `WHERE` clause.
- **REQ-04 — Upsert:** WHEN an upsert row has non-key columns, the SQL Server pack shall emit `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` followed by `INSERT … SELECT … WHERE NOT EXISTS`.
- **REQ-04 — Key-only upsert:** WHEN an upsert row has key columns only, the SQL Server pack shall emit one `INSERT … SELECT … WHERE NOT EXISTS` reading under `UPDLOCK, SERIALIZABLE`.
- **REQ-04 — Omitted identity upsert:** WHEN an upsert omits a single-column identity primary key, the core generator shall render the SQL Server pack's Insert form.
- **REQ-04 — Supplied identity on:** WHEN an insert or upsert supplies an identity key, the SQL Server pack shall add `SET IDENTITY_INSERT t ON;` before the first DML line.
- **REQ-04 — Supplied identity off:** WHEN an insert or upsert supplies an identity key, the SQL Server pack shall add `SET IDENTITY_INSERT t OFF;` after the last DML line.
- **REQ-04 — Parameter order:** The SQL Server pack shall list parameter indexes in text order, so an upsert binds update values before key values.
- **REQ-04 — Drift errors:** IF the driver raises error 208, 207, 544 or 8106, THEN the error mapper shall return `schema-drift` (409).
- **REQ-04 — Unique errors:** IF the driver raises error 2627 or 2601, THEN the error mapper shall return `unique-violation` (409).
- **REQ-04 — Foreign key errors:** IF the driver raises error 547 naming `FOREIGN KEY` or `REFERENCE`, THEN the error mapper shall return `foreign-key-violation` (409).
- **REQ-04 — Check errors:** IF the driver raises error 547 naming `CHECK`, THEN the error mapper shall return `check-violation` (400).
- **REQ-04 — Null errors:** IF the driver raises error 515, THEN the error mapper shall return `not-null-violation` (400).
- **REQ-04 — Timeout errors:** IF the driver raises error −2, THEN the error mapper shall return `statement-timeout` (504).
- **REQ-04 — Type errors:** IF the driver raises error 220, 8115, 8152 or 2628, THEN the error mapper shall return `type-mismatch` (400).
- **REQ-04 — Refused identity:** IF the driver raises error 1088, THEN the error mapper shall return `identity-override-denied` (403).
- **REQ-04 — Other errors:** IF the driver raises any other error, THEN the error mapper shall return no code, so the executor answers `database-error` (502).
- **REQ-04 — No driver text:** The error mapper shall put no driver message text into the gateway error.
- **REQ-04 — Protocol parity:** WHEN a GraphQL mutation and its equivalent OData key write compile through the pack, the core pipeline shall produce byte-identical batches.
- **REQ-04 — Parts:** WHEN this story ships, the SQL Server pack shall declare the parts `Connect`, `Analyze`, `Read` and `Write`.

## Invariants & Boundaries

- Binding invariants: `INV-1` (parameter values), `INV-4` (deterministic SQL), `INV-12` (generated identity keys), `INV-13` (supplied identity keys), `INV-14` (refused key override), `INV-19` (no secret exposure)
- Must not change: the core write limit (INV-8, INV-9; Decision P5): the validator rejects an insert over 1,000 rows before generation and the executor rolls back an update, delete or upsert over 1,000 rows; the pack adds no limit.
- Must not change: the core validator rules, including V10 (no update or delete without a filter), and the core base generator, binder and executor (implement the pack members, do not fork them).
- Out of scope: the write endpoints (E07); the upsert guards of the [02 upsert contract](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14) (core validator).

## Verification

### Goldens

Every case is a core story 8 golden of kind `queryir` over `sqlserver/fixtures/sales-snapshot.json` ([fixture schema](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#fixture-schema)) with the 2012+ server of story 7. The IR files are the core story 3 goldens `orders-*.json` where named. Notation: `t` = `[sales].[orders]`; `RET6` = `[id], [customer_id], [status], [total], [created_at], [shipped_at]`; `INS6` and `DEL6` = the same six columns prefixed with `inserted.` and `deleted.`; `DECL6` = `DECLARE @out TABLE ([id] bigint, [customer_id] bigint, [status] varchar(20), [total] decimal(12,2), [created_at] datetimeoffset(7), [shipped_at] datetimeoffset(7));`; `T2` = `"2026-12-14T09:00:00.0000000+00:00"`; `g` = `[sales].[tags]`; `DECLT` = `DECLARE @out TABLE ([id] int, [name] nvarchar(50), [row_ver] binary(8));`; `INST` = `inserted.[id], inserted.[name], inserted.[row_ver]`; `RETT` = `[id], [name], [row_ver]`; `⏎` = the `\n` line separator inside one statement.

| ID | Type | Given (IR) | Then: `Main` SQL / parameters in order / `returnStrategy` |
|---|---|---|---|
| W1 | Happy | `orders-create.json` | `SET NOCOUNT ON;⏎DECL6⏎INSERT INTO t ([customer_id], [status], [total], [created_at]) OUTPUT INS6 INTO @out VALUES (@p0, @p1, @p2, @p3);⏎SELECT RET6 FROM @out;` / `7`, `"open"`, `"55.5"`, `T2`; 6 result columns; `Output` |
| W2 | Edge | Insert of 2 rows (the `orders-create` row, then `customer_id 8, status hold, total 1, created_at T2`) | W1 with `VALUES (@p0, @p1, @p2, @p3), (@p4, @p5, @p6, @p7);` / row-major values; `Output` |
| W3 | Happy | `orders-update.json` | `SET NOCOUNT ON;⏎DECL6⏎UPDATE t SET [status] = @p0 OUTPUT INS6 INTO @out WHERE [id] = @p1;⏎SELECT RET6 FROM @out;` / `"closed"`, `7`; `Output` |
| W4 | Happy | `orders-delete.json` | `SET NOCOUNT ON;⏎DECL6⏎DELETE FROM t OUTPUT DEL6 INTO @out WHERE [id] = @p0;⏎SELECT RET6 FROM @out;` / `7`; `Output` |
| W5 | Happy | `orders-upsert.json` | `SET NOCOUNT ON;⏎DECL6⏎UPDATE t WITH (UPDLOCK, SERIALIZABLE) SET [customer_id] = @p1, [status] = @p2, [total] = @p3, [created_at] = @p4, [shipped_at] = @p5 OUTPUT INS6 INTO @out WHERE [id] = @p0;⏎INSERT INTO t ([id], [customer_id], [status], [total], [created_at], [shipped_at]) OUTPUT INS6 INTO @out SELECT @p0, @p1, @p2, @p3, @p4, @p5 WHERE NOT EXISTS (SELECT * FROM @out);⏎SELECT RET6 FROM @out;` / parameters `@p1`, `@p2`, `@p3`, `@p4`, `@p5`, `@p0` = `7`, `"open"`, `"55.5"`, `T2`, null (DateTimeOffset), `7`; `Output` |
| W6 | Edge | Insert with `Select = []` (PUT + `If-None-Match: *` + `return=minimal`): W1; W4 with `Select = []` (OData `return=minimal`) | `INSERT INTO t ([customer_id], [status], [total], [created_at]) VALUES (@p0, @p1, @p2, @p3)`; `DELETE FROM t WHERE [id] = @p0`; no result columns; `None` |
| W7 | Edge | Update `Set {shipped_at: null, status: "x"}`, `Where Or[id = 7, id = 8]` | `SET NOCOUNT ON;⏎DECL6⏎UPDATE t SET [status] = @p0, [shipped_at] = @p1 OUTPUT INS6 INTO @out WHERE ([id] = @p2 OR [id] = @p3);⏎SELECT RET6 FROM @out;` / `"x"`, null, `7`, `8`; `Output` |
| W8 | Happy | Upsert into `order_lines` of `(order_id 7, line_no 1, qty 3)`, Select `order_id, line_no, qty` | `SET NOCOUNT ON;⏎DECLARE @out TABLE ([order_id] bigint, [line_no] int, [qty] int);⏎UPDATE [sales].[order_lines] WITH (UPDLOCK, SERIALIZABLE) SET [qty] = @p2 OUTPUT inserted.[order_id], inserted.[line_no], inserted.[qty] INTO @out WHERE [order_id] = @p0 AND [line_no] = @p1;⏎INSERT INTO [sales].[order_lines] ([order_id], [line_no], [qty]) OUTPUT inserted.[order_id], inserted.[line_no], inserted.[qty] INTO @out SELECT @p0, @p1, @p2 WHERE NOT EXISTS (SELECT * FROM @out);⏎SELECT [order_id], [line_no], [qty] FROM @out;` / `@p2`, `@p0`, `@p1` = `3`, `7`, `1`; `Output` |
| W9 | Edge | Upsert into `order_lines` of `(order_id 7, line_no 2)` only (no `qty`), Select `order_id, line_no, qty` | `SET NOCOUNT ON;⏎INSERT INTO [sales].[order_lines] ([order_id], [line_no]) SELECT @p0, @p1 WHERE NOT EXISTS (SELECT * FROM [sales].[order_lines] WITH (UPDLOCK, SERIALIZABLE) WHERE [order_id] = @p0 AND [line_no] = @p1);⏎SELECT [order_id], [line_no], [qty] FROM [sales].[order_lines] WHERE [order_id] = @p0 AND [line_no] = @p1;` / `7`, `2`; `Output` |
| W10 | Edge | W5 with `Select = []` | `UPDATE t WITH (UPDLOCK, SERIALIZABLE) SET [customer_id] = @p1, [status] = @p2, [total] = @p3, [created_at] = @p4, [shipped_at] = @p5 WHERE [id] = @p0;⏎INSERT INTO t ([id], [customer_id], [status], [total], [created_at], [shipped_at]) SELECT @p0, @p1, @p2, @p3, @p4, @p5 WHERE NOT EXISTS (SELECT * FROM t WHERE [id] = @p0);` / as W5; `None` |
| W11 | Happy | Insert into `tags` of `(name "a")` (identity key `id` omitted), Select `id, name, row_ver` | `SET NOCOUNT ON;⏎DECLT⏎INSERT INTO g ([name]) OUTPUT INST INTO @out VALUES (@p0);⏎SELECT RETT FROM @out;` / `"a"`; `Output`; no `SET IDENTITY_INSERT` |
| W12 | Happy | Insert into `tags` of `(id 3, name "a")` (identity key supplied), Select `id, name, row_ver` | `SET NOCOUNT ON;⏎DECLT⏎SET IDENTITY_INSERT g ON;⏎INSERT INTO g ([id], [name]) OUTPUT INST INTO @out VALUES (@p0, @p1);⏎SET IDENTITY_INSERT g OFF;⏎SELECT RETT FROM @out;` / `3`, `"a"`; `Output` |
| W13 | Edge | W12 with `Select = []` | `SET IDENTITY_INSERT g ON;⏎INSERT INTO g ([id], [name]) VALUES (@p0, @p1);⏎SET IDENTITY_INSERT g OFF;` / `3`, `"a"`; `None` |
| W14 | Happy | Upsert into `tags` of `(id 3, name "b")` (key `id` supplied), Select `id, name, row_ver` | `SET NOCOUNT ON;⏎DECLT⏎SET IDENTITY_INSERT g ON;⏎UPDATE g WITH (UPDLOCK, SERIALIZABLE) SET [name] = @p1 OUTPUT INST INTO @out WHERE [id] = @p0;⏎INSERT INTO g ([id], [name]) OUTPUT INST INTO @out SELECT @p0, @p1 WHERE NOT EXISTS (SELECT * FROM @out);⏎SET IDENTITY_INSERT g OFF;⏎SELECT RETT FROM @out;` / parameters `@p1`, `@p0` = `"b"`, `3`; `Output` |
| W15 | Edge | W14 with `Select = []` | `SET IDENTITY_INSERT g ON;⏎UPDATE g WITH (UPDLOCK, SERIALIZABLE) SET [name] = @p1 WHERE [id] = @p0;⏎INSERT INTO g ([id], [name]) SELECT @p0, @p1 WHERE NOT EXISTS (SELECT * FROM g WHERE [id] = @p0);⏎SET IDENTITY_INSERT g OFF;` / as W14; `None` |
| W16 | Edge | Upsert into `tags` of `(name "c")` (single-column identity key `id` omitted; P3 clarification), Select `id, name, row_ver` | The W11 form: `SET NOCOUNT ON;⏎DECLT⏎INSERT INTO g ([name]) OUTPUT INST INTO @out VALUES (@p0);⏎SELECT RETT FROM @out;` / `"c"`; `Output`; no `UPDATE`, no `SET IDENTITY_INSERT` |

Protocol goldens (through the core translators):

| ID | Type | Given | Then |
|---|---|---|---|
| PW1 | Happy | GraphQL AC3-3 `createOrders` (core story 3) | The W1 command |
| PW2 | Happy | OData AC4-3 `POST orders` (core story 4) | Byte-identical to PW1 |
| PW3 | Happy | GraphQL AC3-4 `updateOrders(filter:{id:{eq:7}}, item:{status:"closed"})` | The W3 command |
| PW4 | Happy | OData AC4-4 `PATCH orders(7)` body `{"status":"closed"}` | Byte-identical to PW3 |
| PW5 | Happy | GraphQL AC3-4 `deleteOrders(filter:{id:{eq:7}})` | The W4 command |
| PW6 | Happy | OData AC4-4 `DELETE orders(7)` | Byte-identical to PW5 |
| PW7 | Happy | GraphQL AC3-5 `upsertOrders(item:{id:7, …, shipped_at:null})` | The W5 command |
| PW8 | Happy | OData AC4-5 `PUT orders(7)` (no `shipped_at`, replace semantics) | Byte-identical to PW7 |

### Cases

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| W1–W10 (REQ-04 Returning batch, Declared types, Deleted rows, No returned rows, Update and delete, Upsert, Key-only upsert, Parameter order; INV-4) | The goldens above | Exact batch, parameters and return strategy | Golden test (no DB) |
| W11, W16 (REQ-04 Generated identity, Omitted identity upsert; INV-12) | The goldens above | Key omitted: Insert form, no `SET IDENTITY_INSERT`, key returned through `OUTPUT` | Golden test (no DB) |
| W12–W15 (REQ-04 Supplied identity on and off; INV-13) | The goldens above | `ON` before the first DML line and `OFF` after the last, in one batch | Golden test (no DB) |
| PW1–PW8 (REQ-04 Protocol parity) | The protocol goldens above | GraphQL and OData give byte-identical batches | Golden test (no DB) |
| AC8-1 (REQ-04 Insert rows) | Insert into `tags` of 1,000 rows (`name` only), `Select = []` | `INSERT INTO [sales].[tags] ([name]) VALUES (@p0), …, (@p999)`; `None`; one statement. The core limit (INV-8) keeps every insert at 1,000 rows or fewer, so no other insert form exists | Unit |
| AC8-2 (REQ-04 Insert rows) | Insert of 525 rows × 4 columns into `orders` (2,100 parameters); then 524 rows (2,096) | `too-many-parameters` with no driver call; success | Unit |
| AC8-3 (REQ-04 Never emitted) | Every golden W1–W16 and the AC8-1 statement | No `MERGE`, `IF `, `SCOPE_IDENTITY`, `@@IDENTITY`, `OFFSET`, `TRY`, `THROW`; every `OUTPUT` followed by `INTO @out`; `SET IDENTITY_INSERT` only in W12–W15, once `ON` before the first DML line and once `OFF` after the last, on the written table | Unit |
| AC8-4 (REQ-04 Returning batch) | W1 through the core executor with script `Rows(6 columns, 1 row, recordsAffected −1)` | Events `Open, Begin, Execute, Commit, Dispose`; one reader call; `AffectedRows 1` (row count, because `SET NOCOUNT ON` gives −1); one row of 6 values | Unit (mocked driver) |
| AC8-5 (REQ-04 No returned rows, Upsert) | W3 with `Rows(6 columns, 0 rows, −1)`; W6 delete with `NonQuery(1)`; W10 with `NonQuery(1)` | `AffectedRows 0` and no rows; `AffectedRows 1`; `AffectedRows 1` | Unit (mocked driver) |
| AC8-6 (REQ-04 Drift, Unique, Null, Timeout, Type errors, Refused identity; INV-14) | `SqlException` (built by reflection, digest C5) numbers 208, 207, 2627, 2601, 515, −2, 220, 8115, 8152, 2628, 544, 8106, 1088 | `schema-drift` ×2, `unique-violation` ×2, `not-null-violation`, `statement-timeout`, `type-mismatch` ×4, `schema-drift` ×2, `identity-override-denied` | Unit |
| AC8-7 (REQ-04 Foreign key and Check errors) | Number 547 with the messages `The INSERT statement conflicted with the FOREIGN KEY constraint "FK_orders_customer". …`, `The DELETE statement conflicted with the REFERENCE constraint "FK_lines_order". …`, `The UPDATE statement conflicted with the CHECK constraint "CK_orders_total". …` and `The MERGE statement conflicted with the …` (no keyword) | `foreign-key-violation`, `foreign-key-violation`, `check-violation`, no code | Unit |
| AC8-8 (REQ-04 Other errors) | Numbers 229, 1205, 8003, 8107, 50000; a `DbException` that is not a `SqlException` | No code each, so the executor returns `database-error` (502) | Unit |
| AC8-9 (REQ-04 No driver text; INV-19) | W1 through the executor with script `Throw(SqlException 2627, "Violation of UNIQUE KEY constraint 'UQ_customers_email'. … The duplicate key value is (alice@example.com).")` | `unique-violation` (409); `Rollback` event; neither the response nor any log record contains `alice@example.com` | Unit (mocked driver) |
| AC8-10 (REQ-04 Parts) | Registry `Resolve(sqlserver, Write)` after this story | The pack; parts `Connect \| Analyze \| Read \| Write` | Unit |
| AC8-11 (INV-1) | Every golden W1–W16 and PW1–PW8 through the core literal guard with the pack allowance for the declared `@out` types | Passes: no value text in SQL, no `'`, no `NULL` keyword; digits only inside the declared types | Golden assertion |
| AC8-12 (REQ-04 Refused identity; INV-14) | W13 through the executor with script `Throw(SqlException 1088, "Cannot find the object \"sales.tags\" because it does not exist or you do not have permissions.")` | `identity-override-denied` (403); `Rollback` event; no driver message text in the response | Unit (mocked driver) |
| Real DB | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`; claims RD-SS-5 … RD-SS-8, RD-SS-10, RD-SS-ID-1, RD-SS-ID-2) on SQL Server 2022 or 2025: schema `gwtest_<run>` with `orders` (an `AFTER INSERT, UPDATE, DELETE` trigger writing to `gwtest_<run>.audit`), `order_lines`, `customers_pk` (FK, CHECK, unique), `tags` and `tags2` (identity); runs W1–W16, two concurrent W5 upserts of a new key, each error case, a 1-second command timeout against `WAITFOR DELAY`, and a 1,001-row insert into `tags`. RD-SS-ID-1: W13 as test user `gwtest_<run>_w` with only `SELECT, INSERT, UPDATE` on `tags`. RD-SS-ID-2: on one session, W13 with an existing `id`, then a key-supplied insert into `tags2` | Returned rows equal the rows written, also with the trigger; `AffectedRows` equals the rows returned; the concurrent upserts give one insert and one update, no 2627; error numbers and 547 keywords as mapped; −2 on timeout; a no-return upsert counts 1; W12–W15 store the supplied `id`, W11 and W16 a generated one; the 1,001-row insert returns `write-limit-exceeded` (400) and a count shows no row written (Decision P5). RD-SS-ID-1: 1088 → `identity-override-denied` (403). RD-SS-ID-2: the `tags2` insert succeeds (no 8107). Cleanup: the test drops its trigger, tables, schema and test user, and reports `sys.schemas` with no `gwtest_%` schema and `sys.database_principals` with no `gwtest_%` user | Real-DB test (opt-in) |

Verify: Golden tests fix the SQL Server batches, parameters and return strategies for insert, update, delete and upsert, with identity keys omitted (generated) and supplied (inside `SET IDENTITY_INSERT` `ON` and `OFF`); each GraphQL mutation and its OData key write give the same batch; mocked driver errors map to `schema-drift`, `unique-violation`, `foreign-key-violation`, `check-violation`, `not-null-violation`, `type-mismatch`, `statement-timeout`, `identity-override-denied` and `database-error`.

## References

- parent — [epic-gw-dialect-sql-server](../epic-gw-dialect-sql-server.md), section Requirements
- design — [SQL Server 2012+ dialect design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#syntax-per-area), [IDENTITY_INSERT](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#identity_insert-decision-p3), [Error map](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#error-map--driver-error-number--registry-code)
- design — [02 upsert contract](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), [01 write limit](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), [10 error-code registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- architecture — [spine](../../../../arch-data-gateway/arch-data-gateway.md) (AD-14, AD-28; Decisions P3, P5)
- research — [SQL Server 2012+ dialect digest](../../../../research-data-gateway/digests/dialect-sql-server.md) (C9–C18, C21)
- story — [core generate write SQL (story 6)](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md), [core execute compiled commands (story 7)](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md)

## Notes

- Decision: 2026-12-14 (Decision P1). Replaces former stories 3 and 5 (one write story per protocol); the protocol pairs PW1–PW8 cover both protocols.
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row write limit is a core rule; the pack adds no limit. The former derived-table insert above 1,000 rows (`MaxValuesRows`) and its 1,001-row case are removed ([design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#syntax-per-area)).
- Decision: 2026-12-14 (AD-14, AD-28; source: [design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#syntax-per-area)). Upsert is `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … SELECT … WHERE NOT EXISTS`, never `MERGE` (digest C15, C16); no `IF` statement, so a no-return command never reports −1; returned rows use `OUTPUT … INTO @out`, which works on tables with triggers where plain `OUTPUT` fails with 334 (digest C11, C13); no key re-select and no `SCOPE_IDENTITY()` (digest C14).
- Decision: 2026-12-14 (Decision P3 and its clarification, AD-28; source: [design, IDENTITY_INSERT](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#identity_insert-decision-p3)). An omitted identity key is generated (W11), and an upsert that omits the single-column identity PK renders the Insert form (W16). A supplied key is written under `SET IDENTITY_INSERT` in one batch (W12–W15); `sp_executesql` restores the setting when the batch ends, so `OFF` holds on the error path too. 544 and 8106 mean identity-flag drift (`schema-drift`); 1088 → `identity-override-denied` (403). An upsert on `tags` needs `ALTER` even when the row exists.
- Decision: 2026-12-14 (source: [design Testing, Fixture schema](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#fixture-schema)). `orders.id` is a sequence-default `bigint`, so the shared upsert inputs stay valid; the identity paths use `tags`.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver; the real-DB case runs only on a DevOps environment the user designates and never blocks the story.
- Open question: 2026-12-14 (design Open questions, non-blocking; digest C17, C18). Without `SET NOCOUNT ON`, `ExecuteNonQuery` also counts rows changed by triggers, so a no-return write on a table with triggers can report more rows than it changed. No acceptance row depends on it.
- Waits on core stories 6 and 7 and MariaDB Write SQL because: `after = [7, "3.6", "3.7", "13.8"]` (write shapes and binder, executor and its doubles, previous pack in Decision O1 order).
- Risk: medium — a wrong write form or error mapping can change the wrong rows, but every write runs in one transaction under the core 1,000-row limit.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
