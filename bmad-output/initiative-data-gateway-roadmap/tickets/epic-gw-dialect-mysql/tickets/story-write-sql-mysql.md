---
id: 8
type: story
title: "Write SQL and errors for MySQL"
parent: "epic-gw-dialect-mysql"
covers: ["REQ-04", "REQ-17", "REQ-18", "REQ-19", "REQ-20", "REQ-21", "REQ-22"]
okrs: []
invariants: ["INV-1", "INV-4", "INV-12", "INV-13", "INV-19", "INV-20", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mysql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mysql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md"]
after: [7, "10.8"]
refined: true
hitl: false
risk: medium
---

# Write SQL and errors for MySQL

## Description

An integrator creates, updates, deletes and upserts MySQL rows through GraphQL or OData and gets the written rows back with their keys; a failing write returns a registry error code, never the driver message.

## Requirements

- **REQ-04 — Insert without returned rows:** WHEN an insert returns no rows, the MySQL syntax shall emit one multi-row `INSERT … VALUES (…), (…)` with strategy `None`.
- **REQ-04 — Update:** The MySQL syntax shall emit `UPDATE t SET c = p, … WHERE where`, with `ReselectByKey` when rows are returned.
- **REQ-04 — Delete:** The MySQL syntax shall emit `DELETE FROM t WHERE where`, with `ReselectByKey` when rows are returned.
- **REQ-04 — Upsert form:** The MySQL syntax shall emit the row-alias upsert ``INSERT … VALUES (…) AS `new` ON DUPLICATE KEY UPDATE `c` = `new`.`c`, …``.
- **REQ-04 — Alias clash:** WHEN the table itself is named `new` (case-insensitive), the MySQL syntax shall use the alias `` `new_` ``.
- **REQ-04 — Key-only upsert:** WHEN an upsert has no update columns, the MySQL syntax shall update the first key column to its aliased value.
- **REQ-04 — Never emitted:** The MySQL syntax shall never emit `VALUES()`, `INSERT IGNORE` or `REPLACE`.
- **REQ-04 — Parameter order:** The MySQL syntax shall list each statement's shape indexes once, in text order.
- **REQ-17 — Generated keys:** WHEN an insert with returned rows omits the `AUTO_INCREMENT` key, the MySQL syntax shall emit one `INSERT` per row with `GeneratedKeyQuery` `SELECT LAST_INSERT_ID()`.
- **REQ-18 — Supplied key insert:** WHEN an insert with returned rows supplies a single-column `AUTO_INCREMENT` key, the MySQL syntax shall emit one `INSERT` per row with `SuppliedKeyQuery`.
- **REQ-18 — Supplied key upsert:** WHEN an upsert with returned rows has a single-column `AUTO_INCREMENT` primary key, the MySQL syntax shall set `SuppliedKeyQuery` `SELECT IF(@p0, @p0, LAST_INSERT_ID())`.
- **REQ-18 — Supplied zero:** WHEN a supplied `AUTO_INCREMENT` key is `0`, the pipeline shall return the key the server generated for that row.
- **REQ-18 — Other supplied keys:** WHEN an insert with returned rows supplies a composite or non-identity key, the MySQL syntax shall emit one multi-row `INSERT` with no key query.
- **REQ-19 — Ambiguous upsert:** IF an upsert targets a table with a unique key other than the primary key, THEN the core validator shall refuse it with `upsert-ambiguous-key`.
- **REQ-20 — Write errors:** IF a write raises a `MySqlException` of the [error map](../../../../arch-data-gateway/detail-design/dialects/mysql.md#error-map), THEN the MySQL error mapper shall return its registry code.
- **REQ-20 — No row values:** The MySQL error mapper shall carry the error number and SQLSTATE, never the driver message.
- **REQ-21 — Unmapped errors:** IF a driver error is outside the error map, THEN the MySQL error mapper shall return `null`, so the executor answers `database-error`.
- **REQ-22 — Same write SQL:** WHEN a GraphQL mutation and the equivalent OData key write reach the MySQL pack, the pipeline shall produce the same MySQL command.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-4 (deterministic SQL), INV-12 (generated identity keys), INV-13 (supplied identity keys), INV-19 (no row values in errors or logs), INV-20 (one error registry), INV-26 (spec-first tests), INV-27 (real-database tests)
- Core rules the pack relies on, not re-implemented: no update or delete without a `Where` (validator rule V10); the fixed 1,000-row limit for every write is a core rule (Decision P5); the pack adds no limit.
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md); implement them, do not fork them.
- Out of scope: the base generator, validator and executor (core); endpoints, response shaping and the console (R6); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

Same golden harness, fixture and server as story 7 ([pipeline golden layout](../../../../arch-data-gateway/detail-design/dialects/mysql.md#pipeline-golden-layout)). Inputs are the core story 3 golden IR files (`orders-create`, `orders-update`, `orders-delete`, `orders-upsert`) or IR built over the MySQL fixture. `t` = `` `sales`.`orders` ``; `RET6` = `` `id`, `customer_id`, `status`, `total`, `created_at`, `shipped_at` ``; `T2` = `2026-12-14T09:00:00.0000000` (DateTime).

### Write goldens (QueryIR input)

| ID | Type | Given | Then: statements (role: SQL / parameters) and `returnStrategy` |
|---|---|---|---|
| MW1 | Happy | `orders-create.json` (generated `id`, `Select` RET6) | Main ``INSERT INTO t (`customer_id`, `status`, `total`, `created_at`) VALUES (@p0, @p1, @p2, @p3)`` / `7`, `"open"`, `"55.5"`, `T2`; CaptureKeys `SELECT LAST_INSERT_ID()` (`ResultColumns [id]`); ReadBack (`keyBound`) ``SELECT RET6 FROM t WHERE `id` = @p0`` / Int64 null; `ReselectByKey` |
| MW2 | Edge | Insert of 2 rows (`orders-create` row, then `8, "hold", "1", T2`), `Select` RET6 | Main row 1 `… VALUES (@p0, @p1, @p2, @p3)`; CaptureKeys; Main row 2 `… VALUES (@p4, @p5, @p6, @p7)`; CaptureKeys; ReadBack (`keyBound`) as MW1; `ReselectByKey` |
| MW3 | Edge | Insert with `Select = []` (PUT + `If-None-Match: *` + `return=minimal`), on the MW2 rows | One Main ``INSERT INTO t (`customer_id`, `status`, `total`, `created_at`) VALUES (@p0, @p1, @p2, @p3), (@p4, @p5, @p6, @p7)``; `None` |
| MW4 | Happy | Insert into `order_lines` of `(7,1,3)` and `(7,2,1)`, key supplied, `Select` all | Main ``INSERT INTO `sales`.`order_lines` (`order_id`, `line_no`, `qty`) VALUES (@p0, @p1, @p2), (@p3, @p4, @p5)``; ReadBack ``SELECT `order_id`, `line_no`, `qty` FROM `sales`.`order_lines` WHERE ((`order_id` = @p0 AND `line_no` = @p1) OR (`order_id` = @p2 AND `line_no` = @p3))`` / `7, 1, 7, 2`; `ReselectByKey` |
| MW5 | Happy | `orders-update.json` | CaptureKeys ``SELECT `id` FROM t WHERE `id` = @p0`` / `7`; Main (`keyBound`, `keyParameters [1]`) ``UPDATE t SET `status` = @p0 WHERE (`id` = @p1 AND `id` = @p2)`` / `"closed"`, null, `7`; ReadBack (`keyBound`) ``SELECT RET6 FROM t WHERE `id` = @p0`` / null; `ReselectByKey` |
| MW6 | Edge | Update `Set {shipped_at: null, status: "x"}`, `Where Or[id = 7, id = 8]`, `Select = []` | Main ``UPDATE t SET `status` = @p0, `shipped_at` = @p1 WHERE (`id` = @p2 OR `id` = @p3)`` / `"x"`, DateTime null, `7`, `8`; `None` |
| MW7 | Happy | `orders-delete.json` | CaptureKeys ``SELECT `id` FROM t WHERE `id` = @p0`` / `7`; ReadBefore (`keyBound`) ``SELECT RET6 FROM t WHERE (`id` = @p0 AND `id` = @p1)`` / null, `7`; Main (`keyBound`) ``DELETE FROM t WHERE (`id` = @p0 AND `id` = @p1)`` / null, `7`; `ReselectByKey` |
| MW8 | Happy | `orders-upsert.json` | Main ``INSERT INTO t (`id`, `customer_id`, `status`, `total`, `created_at`, `shipped_at`) VALUES (@p0, @p1, @p2, @p3, @p4, @p5) AS `new` ON DUPLICATE KEY UPDATE `customer_id` = `new`.`customer_id`, `status` = `new`.`status`, `total` = `new`.`total`, `created_at` = `new`.`created_at`, `shipped_at` = `new`.`shipped_at` `` / `7, 7, "open", "55.5", T2, null`; CaptureKeys `SELECT IF(@p0, @p0, LAST_INSERT_ID())` / `7` (`ResultColumns [id]`); ReadBack (`keyBound`) ``SELECT RET6 FROM t WHERE `id` = @p0`` / Int64 null; `ReselectByKey` |
| MW9 | Edge | Upsert into `sales.new` (`id` PK, `label`) of `{id: 1, label: "a"}`, `Select = []` | Main ``INSERT INTO `sales`.`new` (`id`, `label`) VALUES (@p0, @p1) AS `new_` ON DUPLICATE KEY UPDATE `label` = `new_`.`label` `` / `1`, `"a"`; `None` |
| MW10 | Edge | Upsert into `order_lines` of `{order_id: 7, line_no: 1}` only (`qty` has a default), `Select = []` | Main ``INSERT INTO `sales`.`order_lines` (`order_id`, `line_no`) VALUES (@p0, @p1) AS `new` ON DUPLICATE KEY UPDATE `order_id` = `new`.`order_id` `` / `7, 1`; `None` |
| MW11 | Exceptional | Upsert into `customers_pk` (`uq_cust_email`); upsert into `sales.tags` (PK `id`, functional unique index with no columns) | `expectError: upsert-ambiguous-key` for both |
| MW12 | Happy | Insert into `orders` of `{id: 9001, customer_id: 7, status: "open", total: "55.5", created_at: T2}` and `{id: 9002, customer_id: 8, status: "hold", total: "1", created_at: T2}` (`AUTO_INCREMENT` key supplied, `SuppliedIdentity [id]`), `Select` RET6 | Main ``INSERT INTO t (`id`, `customer_id`, `status`, `total`, `created_at`) VALUES (@p0, @p1, @p2, @p3, @p4)`` / `9001, 7, "open", "55.5", T2`; CaptureKeys `SELECT IF(@p0, @p0, LAST_INSERT_ID())` / `9001`; Main `… VALUES (@p5, @p6, @p7, @p8, @p9)` / `9002, 8, "hold", "1", T2`; CaptureKeys / `9002`; ReadBack (`keyBound`) ``SELECT RET6 FROM t WHERE `id` = @p0`` / Int64 null; `ReselectByKey` |

### Protocol write goldens

| ID | Type | Given | Then |
|---|---|---|---|
| MWP1 | Happy | GraphQL AC3-3 `createOrders` | The MW1 command |
| MWP2 | Happy | OData AC4-3 `POST orders` | Byte-identical to MWP1 |
| MWP3 | Happy | GraphQL AC3-4 `updateOrders(filter:{id:{eq:7}}, item:{status:"closed"})` | The MW5 command |
| MWP4 | Happy | OData AC4-4 `PATCH orders(7)` | Byte-identical to MWP3 |
| MWP5 | Happy | GraphQL AC3-4 `deleteOrders(filter:{id:{eq:7}})` | The MW7 command |
| MWP6 | Happy | OData AC4-4 `DELETE orders(7)` | Byte-identical to MWP5 |
| MWP7 | Happy | GraphQL AC3-5 `upsertOrders` | The MW8 command |
| MWP8 | Happy | OData AC4-5 `PUT orders(7)` (no `shipped_at`) | Byte-identical to MWP7 |

### Unit and integration cases

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| WM-1 | Edge | Unquoted table names `new`, `NEW`, `New`, `news`, `new_` | Upsert alias choice each | `new_`, `new_`, `new_`, `new`, `new` |
| WM-2 | Contract | Every `WriteForm` of MW1–MW10 and MW12 | Inspect `ParameterOrder` | Each statement lists its shape indexes once, in text order (`[0,1,2,3]`, `[4,5,6,7]`, …) |
| WM-3 | Exceptional | The error golden: numbers 1062, 1586, 1022, 1451, 1452, 1216, 1217, 1048, 1364, 3819, 1146, 1054, 3024, `ErrorCode` −1, and 1205, 1213, 1317, 1406, 4025 | Code lookup each | `unique-violation` ×3, `foreign-key-violation` ×4, `not-null-violation` ×2, `check-violation`, `schema-drift` ×2, `statement-timeout` ×2, then `null` ×5 |
| WM-4 | Exceptional | A `MySqlException` 1062 with message `Duplicate entry 'alice@example.com' for key 'customers_pk.uq_cust_email'`; a non-MySQL `DbException` | `MapExecution` each | `GatewayError(unique-violation)` with number 1062 and SQLSTATE `23000`, no `alice@example.com` in any field; `null` |
| WM-5 | Happy | MW1 through the pipeline with a scripted connection: Main → 1 row affected, `LAST_INSERT_ID()` → `ulong 121`, read-back → one row | Run (not dry run) | `Write` outcome with `affectedRows 1` and the read-back row with `id 121L`; the read-back parameter was bound to `121` as Int64 |
| WM-6 | Exceptional | MW8 through the pipeline, the scripted Main throwing `MySqlException` 1452 | Run | Result `foreign-key-violation`; the scripted transaction recorded `Rollback` and no read-back ran |
| WM-7 | Exceptional | MW5 with `CaptureKeys` returning `7` and the Main throwing 1054; then `CommandTimeoutExpired` | Run each | `schema-drift`; `statement-timeout` |
| WM-8 | Contract | The MySQL pack after this story | `Resolve(mysql, Write)` | `Parts = Connect \| Analyze \| Read \| Write`; the pack |
| WM-9 | Contract (INV-1, INV-4) | Every golden MW1–MW12, MWP1–MWP8 | Golden runner with `LiteralGuard` | Passes: no value text, no `'`, no `NULL` keyword outside `IS NULL` / `IS NOT NULL` |
| WM-10 | Happy | MW12 through the pipeline with a scripted connection: each Main → 1 row affected, the captures → `9001` and `9002`, each read-back → 1 row; then MW8 with the Main reporting 2, then 0 affected rows | Run each | MW12: `affectedRows 2`, rows with `id 9001L` and `9002L`, each capture bound to its supplied key; MW8: `affectedRows 1` both times (core upsert normalization) |
| WM-11 | Edge (Decision P5 item 2) | The MW12 form for one row supplying `id: 0`, scripted: Main → 1 row affected, capture → `ulong 122`, read-back → the row with `id 122`; then MW8 with `id: 0`, capture → `ulong 123` | Run each | Insert: no `validation-failed`; the capture was bound to `0`, the read-back to `122` (Int64), and the outcome row has `id 122L`; upsert: the outcome row has `id 123L`. The supplied `0` reaches the server unchanged |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 | MW3 … MW10, WM-1, WM-2, WM-8 | Exact DML, `ReselectByKey` statements, alias choice, parameter order, registry | Golden test + unit (no DB) |
| REQ-17 | MW1, MW2, WM-5 | One `INSERT` per row with `SELECT LAST_INSERT_ID()`; the generated id bound into the read-back | Golden test + integration (mocked driver) |
| REQ-18 | MW8, MW12, WM-10, WM-11 | Supplied keys captured by `SELECT IF(@p0, @p0, LAST_INSERT_ID())`; a supplied `0` returns the generated key; upsert count 1 | Golden test + integration (mocked driver) |
| REQ-19 | MW11 | `upsert-ambiguous-key`, functional unique index included | Golden test |
| REQ-20 | WM-3, WM-4, WM-6, WM-7 | Codes as mapped; no row value in the error; rollback on failure | Unit + integration (mocked driver) |
| REQ-21 | WM-3 (last five), WM-4 (non-MySQL) | `null` → `database-error` with SQLSTATE | Unit |
| REQ-22 | MWP1–MWP8 | Same command for each GraphQL mutation and its OData key write | Golden test (no DB) |
| INV-1, INV-4 | WM-9 | Values only as parameters; same SQL on every run | Golden assertion |
| INV-12 | MW1, MW2 | An omitted key is generated by the server and captured | Golden test |
| INV-13 | MW12, WM-10 | A supplied key is written as given and read back | Golden test + integration |
| INV-19 | WM-4 | No row value in any error field | Unit |
| INV-20 | WM-3 | Every code exists in the error-code registry | Unit (registry lookup) |
| INV-26 | Default test command | Every case above passes with no database; the real-DB case is skipped by its trait | CI default run |
| INV-27 | Designated real-DB tests RDB-MY-4, RDB-MY-5 and RDB-MY-7 (opt-in `[Trait("Category","RealDb")]`, run only on a DevOps environment the user designates), on MySQL 9.7 LTS and 8.4 LTS. The test creates `gw_rdb_<runId>_orders`, `gw_rdb_<runId>_customers_pk` (with a CHECK constraint) and `gw_rdb_<runId>_order_lines` and runs MW1, MW2, MW5, MW7, MW8, MW12 and a failing insert for each mapped error; RDB-MY-7 (`NO_AUTO_VALUE_ON_ZERO`, a two-row insert and an upsert supplying `0`) runs only on a server whose mode DevOps configured, and the test never changes `sql_mode` | Each generated id is returned by its own `LAST_INSERT_ID()`; the driver reports 1 then 2 affected rows for the upsert and the executor answers 1 for both; MW12 stores `id 9001` and `9002` and a later generated key is larger; an insert and an upsert supplying `0` store and return a generated key under the default mode (RDB-MY-5); the RDB-MY-7 result is recorded; 1062, 1452, 1048, 3819, 1146 and 1054 map to their codes; a failing statement rolls back. Afterwards the three tables are dropped and Q-MY-TAB `SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw\|_rdb\|_<runId>\|_%' ESCAPE '\|'` returning 0 is reported as the cleanup evidence | Real-DB test (opt-in) |

Verify: Golden tests fix the MySQL DML and returned-row statements for insert, update, delete and upsert, each GraphQL mutation and its OData key write give the same DML, and mocked driver errors map to their registry codes.

## References

- parent — [epic-gw-dialect-mysql](../epic-gw-dialect-mysql.md), section Requirements
- design — [MySQL dialect design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#write-forms-and-returned-rows), sections Write forms, Error map, [Write contract](../../../../arch-data-gateway/detail-design/dialects/mysql.md#write-contract) and [Testing](../../../../arch-data-gateway/detail-design/dialects/mysql.md#testing) (RDB-MY-7)
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), section Upsert contract
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit (Decision P5)
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — [MySQL dialect digest](../../../../research-data-gateway/digests/dialect-mysql.md) (MY-10 … MY-14, MY-26, MY-28, MY-32, MY-35)
- sibling — [core story 2](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-validate-queryir.md) (V10, V11), [core story 6](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md) (W15, `ReselectByKey`), [core story 7](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md) (executor and doubles), [Write SQL and errors for MariaDB](../../epic-gw-dialect-mariadb/tickets/story-write-sql-mariadb.md)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#cleanup-evidence-queries), RDB-MY-4, RDB-MY-5, RDB-MY-7, Q-MY-TAB

## Notes

- Waits on 7 (Read SQL), `3.6` (base write generator), `3.7` (executor and doubles) and `11.8` (PostgreSQL Write SQL, Decision O1 order) because: these entry pins are the real prerequisites of the cases above.
- Decision: 2026-12-14 (Decision P1). Replaces former stories 3 and 5 (GraphQL and OData writes); one story tests the write syntax and data-plane errors once.
- Decision: 2026-12-14 (MariaDB reuse). The MariaDB pack derives its write members and error table from this story: it keeps the update form on 10.5–12.x, the error map apart from two numbers and the `SuppliedKeyQuery` for upserts.
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row limit for every write is a core rule (Decision P5); the pack adds no limit.
- Decision: 2026-12-14. `WriteForm.SuppliedKeyQuery` is accepted by Decision P5 item 2 (2026-12-14), implementing P4 item 3: `SELECT IF(@p0, @p0, LAST_INSERT_ID())` returns the stored key of a supplied `AUTO_INCREMENT` value, so a supplied `0` returns the generated key (MW8, MW12, WM-11); former golden MW13 is dropped because its SQL repeats MW12.
- Decision: 2026-12-14 (Real-DB claim RDB-MY-7). Under `NO_AUTO_VALUE_ON_ZERO` the capture may return an earlier generated key; the designated run checks it, and a confirmed defect switches to the guarded query in [design testing](../../../../arch-data-gateway/detail-design/dialects/mysql.md#testing). It never blocks this story.
- Decision: 2026-12-14 (Decision P3). `IdentityOverride = None`: an omitted key is generated and captured per row; a supplied key is written as given and read back by the captured key.
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#write-forms-and-returned-rows), Write forms). One `INSERT` per row when rows are returned and the key is generated, because consecutive ids from a multi-row insert depend on `innodb_autoinc_lock_mode`.
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#syntax-per-area), Upsert row). The row alias `AS new` (8.0.19+) replaces the deprecated `VALUES()`.
- Decision: 2026-12-14 (P1 consolidation). The core executor reports 1 affected row per upserted row and decides `statement-timeout` from its budget token; the registry has no `constraint-violation`, so the mapper returns the four violation codes.
- Assumption: `LAST_INSERT_ID()` returns `BIGINT UNSIGNED`; the executor converts the captured `ulong` to the key column type (Int64) before binding the read-back (WM-5).
- Risk: medium — a wrong key capture returns the wrong row after a write, but every form is golden-tested and real-server behaviour is on the claims list.
- Decision: 2026-12-14 (Decision Y17, architect R&D; PR review finding 5). A `ReselectByKey` update or delete with returned rows now captures the keys and runs one key-bound `Main` per captured key, with the key predicate before the filter, so the response lists exactly the rows mutated; the expected commands of MW5, MW7 and WM-7 follow the [13a ReselectByKey plan](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#reselectbykey-plan). The pack's `Update` and `Delete` forms are unchanged. MariaDB AW4 inherits MW5.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
