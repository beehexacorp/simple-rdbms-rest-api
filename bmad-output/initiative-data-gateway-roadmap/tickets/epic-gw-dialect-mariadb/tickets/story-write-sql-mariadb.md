---
id: 8
type: story
title: "Write SQL and errors for MariaDB"
parent: "epic-gw-dialect-mariadb"
covers: ["REQ-04", "REQ-17", "REQ-18", "REQ-19", "REQ-20", "REQ-21", "REQ-22", "REQ-23"]
okrs: []
invariants: ["INV-1", "INV-4", "INV-12", "INV-13", "INV-20", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mariadb.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mysql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mariadb.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md"]
after: [7, "12.8"]
refined: true
hitl: false
risk: medium
---

# Write SQL and errors for MariaDB

## Description

An integrator creates, updates, deletes and upserts MariaDB rows through GraphQL or OData and gets the written rows back straight from the write where MariaDB supports `RETURNING`; a failing write returns a registry error code.

## Requirements

- **REQ-04 — Insert without returned rows:** WHEN an insert returns no rows, the MariaDB syntax shall emit one multi-row `INSERT … VALUES (…), (…)` with strategy `None`.
- **REQ-04 — Delete:** WHEN a delete returns rows, the MariaDB syntax shall append `RETURNING` with the returned columns and strategy `Returning`.
- **REQ-04 — Update before 13.0:** WHEN the standard variant renders an update, the MariaDB syntax shall emit the MySQL update form with `ReselectByKey`.
- **REQ-04 — Upsert form:** The MariaDB syntax shall emit ``INSERT … VALUES (…) ON DUPLICATE KEY UPDATE `c` = VALUE(`c`), …`` with no row alias.
- **REQ-04 — Key-only upsert:** WHEN an upsert has no update columns, the MariaDB syntax shall set the first key column to ``VALUE(`k`)``.
- **REQ-04 — Upsert read-back:** WHEN an upsert returns rows, the MariaDB syntax shall use `ReselectByKey`, never `RETURNING`.
- **REQ-17 — Generated keys:** WHEN an insert with returned rows omits the `AUTO_INCREMENT` key, the MariaDB syntax shall emit one multi-row `INSERT … RETURNING` with no key capture.
- **REQ-18 — Supplied key insert:** WHEN an insert with returned rows supplies an `AUTO_INCREMENT` key, the MariaDB syntax shall write it as given and return it through `RETURNING`.
- **REQ-18 — Supplied key upsert:** WHEN an upsert with returned rows has a single-column `AUTO_INCREMENT` primary key, the MariaDB syntax shall set `SuppliedKeyQuery` `SELECT IF(@p0, @p0, LAST_INSERT_ID())`.
- **REQ-18 — Supplied zero:** WHEN a supplied `AUTO_INCREMENT` key is `0`, the pipeline shall return the key the server generated for that row.
- **REQ-19 — Ambiguous upsert:** IF an upsert targets a table with a unique key other than the primary key, THEN the core validator shall refuse it with `upsert-ambiguous-key`.
- **REQ-20 — CHECK failure:** IF a write raises `MySqlException` 4025, THEN the MariaDB error mapper shall return `check-violation`.
- **REQ-20 — Statement timeout:** IF a write raises `MySqlException` 1969, THEN the MariaDB error mapper shall return `statement-timeout`.
- **REQ-20 — Inherited codes:** IF a write raises another number of the MySQL data-plane map, THEN the MariaDB error mapper shall return the MySQL code.
- **REQ-21 — Unmapped errors:** IF a write raises 3819, 3024 or another unmapped number, THEN the MariaDB error mapper shall return `null`, so the executor answers `database-error`.
- **REQ-22 — Same write SQL:** WHEN a GraphQL mutation and the equivalent OData key write reach the MariaDB pack, the pipeline shall produce the same MariaDB command.
- **REQ-23 — Update returning:** WHEN the update-returning variant renders an update with returned rows, the MariaDB syntax shall emit `UPDATE … WHERE … RETURNING` with strategy `Returning`.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-4 (deterministic SQL), INV-12 (generated identity keys), INV-13 (supplied identity keys), INV-20 (one error registry), INV-26 (spec-first tests), INV-27 (real-database tests)
- Inherited, not repeated: the MySQL `MapExecution` keeps row values out of errors (INV-19, MySQL WM-4).
- Core rules the pack relies on, not re-implemented: no update or delete without a `Where` (validator rule V10); the fixed 1,000-row limit for every write is a core rule (Decision P5); the pack adds no limit.
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md); the MySQL write members and error table (derive, do not edit).
- Out of scope: the base generator, validator and executor (core); endpoints, response shaping and the console (R6); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

Same golden harness, fixture and server as story 7 (12.3.2 unless stated; [pipeline golden layout](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#pipeline-golden-layout)). `t`, `RET6` and `T2` as in [Write SQL and errors for MySQL](../../epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md#verification).

| ID | Type | Given | Then: statements and `returnStrategy` |
|---|---|---|---|
| AW1 | Happy | `orders-create.json` | Main ``INSERT INTO t (`customer_id`, `status`, `total`, `created_at`) VALUES (@p0, @p1, @p2, @p3) RETURNING RET6`` / `7`, `"open"`, `"55.5"`, `T2`; `ResultColumns` = 6; `Returning` |
| AW2 | Edge | The MySQL MW2 input (2 rows, generated `id`) | One Main ``… VALUES (@p0, @p1, @p2, @p3), (@p4, @p5, @p6, @p7) RETURNING RET6``; `Returning` (no per-row statements) |
| AW3 | Happy | Insert into `order_lines` of `(7,1,3)`, `(7,2,1)`, `Select` all | Main ``INSERT INTO `sales`.`order_lines` (`order_id`, `line_no`, `qty`) VALUES (@p0, @p1, @p2), (@p3, @p4, @p5) RETURNING `order_id`, `line_no`, `qty` ``; `Returning` |
| AW4 | Contract | `orders-update.json` on 12.3.2 | Byte-identical to the MySQL MW5 command (`ReselectByKey`) |
| AW5 | Happy | `orders-update.json` on `13.0.2-MariaDB` (capabilities with `update`) | Main ``UPDATE t SET `status` = @p0 WHERE `id` = @p1 RETURNING RET6`` / `"closed"`, `7`; `Returning` |
| AW6 | Happy | `orders-delete.json` | Main ``DELETE FROM t WHERE `id` = @p0 RETURNING RET6`` / `7`; `Returning` |
| AW7 | Happy | `orders-upsert.json` | Main ``INSERT INTO t (`id`, `customer_id`, `status`, `total`, `created_at`, `shipped_at`) VALUES (@p0, @p1, @p2, @p3, @p4, @p5) ON DUPLICATE KEY UPDATE `customer_id` = VALUE(`customer_id`), `status` = VALUE(`status`), `total` = VALUE(`total`), `created_at` = VALUE(`created_at`), `shipped_at` = VALUE(`shipped_at`)`` / `7, 7, "open", "55.5", T2, null`; CaptureKeys `SELECT IF(@p0, @p0, LAST_INSERT_ID())` / `7` (`ResultColumns [id]`); ReadBack (`keyBound`) ``SELECT RET6 FROM t WHERE `id` = @p0`` / Int64 null; `ReselectByKey` |
| AW8 | Edge | Upsert into `sales.new` of `{id: 1, label: "a"}`, `Select = []`; upsert into `order_lines` of `{order_id: 7, line_no: 1}`, `Select = []` | ``INSERT INTO `sales`.`new` (`id`, `label`) VALUES (@p0, @p1) ON DUPLICATE KEY UPDATE `label` = VALUE(`label`)``; ``INSERT INTO `sales`.`order_lines` (`order_id`, `line_no`) VALUES (@p0, @p1) ON DUPLICATE KEY UPDATE `order_id` = VALUE(`order_id`)``; both `None` |
| AW9 | Exceptional | Upsert into `customers_pk` | `expectError: upsert-ambiguous-key` |
| AW10 | Happy | The MySQL MW12 input: `orders` rows with `id 9001` and `9002` supplied (`SuppliedIdentity [id]`), `Select` RET6 | One Main ``INSERT INTO t (`id`, `customer_id`, `status`, `total`, `created_at`) VALUES (@p0, @p1, @p2, @p3, @p4), (@p5, @p6, @p7, @p8, @p9) RETURNING RET6`` / `9001, 7, "open", "55.5", T2, 9002, 8, "hold", "1", T2`; `Returning`; no read-back |
| AWP1 | Happy | GraphQL AC3-3 `createOrders`; OData AC4-3 `POST orders` | Both the AW1 command |
| AWP2 | Happy | GraphQL AC3-4 `deleteOrders`; OData AC4-4 `DELETE orders(7)` | Both the AW6 command |
| AWP3 | Happy | GraphQL AC3-5 `upsertOrders`; OData AC4-5 `PUT orders(7)` | Both the AW7 command |

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AE-1 | Exceptional | The MariaDB error golden: 4025, 1969, 3819, 3024, and 1062 as a control | Code lookup each | `check-violation`, `statement-timeout`, `null`, `null`, `unique-violation` |
| AE-2 | Happy | AW2 through the pipeline with a scripted connection whose Main returns two rows (`id` 121, 122) | Run | `Write` outcome with the two returned rows and `affectedRows 2`; no capture or read-back statement ran |
| AE-3 | Exceptional | AW7 with the Main throwing `MySqlException` 4025 | Run | `check-violation`; the scripted transaction recorded `Rollback`; no read-back ran |
| AE-4 | Contract | The MariaDB pack after this story | `Resolve(mariadb, Write)` | `Parts = Connect \| Analyze \| Read \| Write`; the pack |
| AE-5 | Contract (INV-1, INV-4) | AW1–AW10, AWP1–AWP3 | Golden runner with `LiteralGuard` | Passes |
| AE-6 | Happy | AW10 through the pipeline with a scripted Main returning two rows (`id` 9001, 9002); then AW7 with the Main reporting 2 affected rows | Run each | AW10: the two returned rows and `affectedRows 2`, no capture or read-back statement ran; AW7: `affectedRows 1` (core upsert normalization) |
| AE-7 | Edge (Decision P5 item 2) | AW7 with `id: 0`, scripted: Main → 1 row affected, capture → `ulong 123`, read-back → the row with `id 123` | Run | No `validation-failed`; the capture was bound to `0`, the read-back to `123` (Int64), and the outcome row has `id 123L` |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 | AW3, AW4, AW6, AW8, AE-4 | Multi-row insert, MySQL update on 12.x, delete with `RETURNING`, `VALUE()` upsert forms; registry | Golden test + unit (no DB) |
| REQ-17 | AW1, AW2, AE-2 | Generated keys returned by `INSERT … RETURNING`, no capture | Golden test + integration (mocked driver) |
| REQ-18 | AW7, AW10, AE-6, AE-7 | Supplied insert keys returned as written; upsert key captured; a supplied `0` returns the generated key; upsert count 1 | Golden test + integration (mocked driver) |
| REQ-19 | AW9 | `upsert-ambiguous-key` | Golden test |
| REQ-20 | AE-1, AE-3 | 4025 → `check-violation`, 1969 → `statement-timeout`, 1062 inherited; rollback on failure | Unit + integration (mocked driver) |
| REQ-21 | AE-1 | 3819 and 3024 → `null` → `database-error` | Unit |
| REQ-22 | AWP1–AWP3; AW4 (update pair = MySQL MWP3/MWP4) | Same command for each GraphQL mutation and its OData key write | Golden test (no DB) |
| REQ-23 | AW5 | `UPDATE … RETURNING` on 13.0.2 | Golden test |
| INV-1, INV-4 | AE-5 | Values only as parameters; same SQL on every run | Golden assertion |
| INV-12 | AW1, AW2 | An omitted key is generated by the server and returned | Golden test |
| INV-13 | AW10, AE-6 | A supplied key is written as given and returned | Golden test + integration |
| INV-20 | AE-1 | Every code exists in the error-code registry | Unit (registry lookup) |
| INV-26 | Default test command | Every case above passes with no database; the real-DB case is skipped by its trait | CI default run |
| INV-27 | Designated real-DB tests RDB-MA-4 and RDB-MA-5 (opt-in `[Trait("Category","RealDb")]`, run only on a DevOps environment the user designates), on MariaDB 12.3 LTS and, when provided, 13.x. The test creates `gw_rdb_<runId>_orders` (with a CHECK constraint) and runs AW2, AW5 (13.x only), AW6, AW7, AW10 and a failing statement for 4025 and for a 1-second `max_statement_time`; any `NO_AUTO_VALUE_ON_ZERO` case runs only on a server whose mode DevOps configured, and the test never changes `sql_mode` | A two-row `INSERT … RETURNING` returns both generated ids; `DELETE … RETURNING` returns the deleted row; the driver reports 1 then 2 affected rows for the `VALUE()` upsert and the executor answers 1 both times; AW10 stores and returns `id 9001` and `9002`, a later generated key is larger, and an insert and an upsert supplying `0` store and return a generated key under the default mode (RDB-MA-5); 4025 and 1969 arrive with those numbers; on 13.x `UPDATE … RETURNING` returns the new values. Afterwards the table is dropped and Q-MY-TAB `SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw\|_rdb\|_<runId>\|_%' ESCAPE '\|'` returning 0 is reported as the cleanup evidence | Real-DB test (opt-in) |

Verify: Golden tests fix the MariaDB DML for insert, update, delete and upsert with `RETURNING` where supported, each GraphQL mutation and its OData key write give the same DML, and mocked errors 4025 and 1969 map to `check-violation` and `statement-timeout`.

## References

- parent — [epic-gw-dialect-mariadb](../epic-gw-dialect-mariadb.md), section Requirements
- design — [MariaDB dialect design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#write-forms-and-returned-rows), sections Write forms, Error map and [Write contract](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#write-contract)
- design — [MySQL dialect design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#testing), section Testing (RDB-MY-7, shared `NO_AUTO_VALUE_ON_ZERO` case)
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — [MariaDB dialect digest](../../../../research-data-gateway/digests/dialect-mariadb.md) (MA-1 … MA-7, MA-17)
- sibling — [Write SQL and errors for MySQL](../../epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md) (inherited forms, error table and tests), [core story 2](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-validate-queryir.md) (V10, V11)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#cleanup-evidence-queries), RDB-MA-4, RDB-MA-5, Q-MY-TAB

## Notes

- Waits on 7 (Read SQL), `3.6` (base write generator), `3.7` (executor and doubles) and `12.8` (Write SQL and errors for MySQL, whose write members and error table this story derives from) because: these entry pins are the real prerequisites of the cases above.
- Decision: 2026-12-14 (MySQL reuse). This story keeps the MySQL update form on 10.5–12.x, the MySQL error table apart from 4025 and 1969, and the MySQL `SuppliedKeyQuery` for upserts; it overrides only insert, delete, upsert and the 13.0+ update.
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row limit for every write is a core rule (Decision P5); the pack adds no limit.
- Decision: 2026-12-14. `WriteForm.SuppliedKeyQuery` is accepted by Decision P5 item 2 (2026-12-14), implementing P4 item 3: an upsert with returned rows captures the stored key, so a supplied `0` returns the generated key (AW7, AE-7); former golden AW11 is dropped because an insert supplying `0` renders the AW10 SQL with another value.
- Decision: 2026-12-14 (Decision P3). `IdentityOverride = None`: an omitted key is generated and returned by `INSERT … RETURNING`; a supplied key is written as given and returned the same way.
- Decision: 2026-12-14 (source: [MariaDB design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#syntax-per-area), Upsert row). `VALUE()` replaces `VALUES()`, and the MySQL row alias is not supported on MariaDB (MA-6, MA-7).
- Decision: 2026-12-14 (source: [MariaDB design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#write-forms-and-returned-rows), Write forms). `UPDATE … RETURNING` only on 13.0+, chosen by `Capabilities.ReturningOn`; 10.5–12.x keep the MySQL re-select.
- Decision: 2026-12-14 (P1 consolidation). The core executor reports 1 affected row per upserted row and sums counts with returned rows; the registry has no `constraint-violation`.
- Decision: 2026-12-14 (Decision P1). Replaces former stories 3 and 5 (GraphQL and OData writes).
- Risk: medium — a wrong returning form or key capture returns the wrong row after a write, but every form is golden-tested and real-server behaviour is on the claims list.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
