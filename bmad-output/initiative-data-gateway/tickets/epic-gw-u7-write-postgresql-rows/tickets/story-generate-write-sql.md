---
id: 1
type: story
title: "Generate write and upsert SQL in the base SqlGenerator"
parent: epic-gw-u7-write-postgresql-rows
covers: ["E07-REQ-01"]
okrs: []
invariants: ["INV-1", "INV-4", "INV-12", "INV-13"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md"]
after: ["21.2", "21.4"]
refined: true
hitl: false
risk: high
---

# Generate write and upsert SQL in the base SqlGenerator

## Description

The base generator turns validated `Insert`, `Update`, `Delete` and `Upsert` QueryIR into neutral write shapes, asks the pack for its `WriteForm`, and binds the result into statements. The pack writes the statement text and picks how rows come back; for `ReselectByKey` the generator adds the key capture and read statements the executor runs inside the write transaction.

## Requirements

- **E07-REQ-01 — Shapes:** The generator shall build each write shape with the column order, quoting and parameters of the [13a write rendering](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#write-statement-rendering) table.
- **E07-REQ-01 — Null values:** The generator shall pass every null value as a parameter holding null, never as `NULL` text.
- **E07-REQ-01 — Supplied identity:** WHEN insert or upsert rows supply an identity column, the generator shall list it in `SuppliedIdentity` and set `SuppliedIdentityAlways`.
- **E07-REQ-01 — Generated identity:** WHEN insert rows omit every identity column, the generator shall leave `SuppliedIdentity` empty, so the database generates the key.
- **E07-REQ-01 — Upsert as insert:** WHEN an upsert row omits a single-column identity PK, the generator shall render the pack's Insert form and never call `Upsert`.
- **E07-REQ-01 — Upsert shape:** WHEN an upsert carries its key, the generator shall build one `UpsertShape` with the PK as `KeyColumns`.
- **E07-REQ-01 — Bind form:** The generator shall turn each pack `WriteStatement` into a `Main` statement, using its SQL unchanged and its `ParameterOrder` for parameters.
- **E07-REQ-01 — Returned rows:** WHEN the pack returns `Returning` or `Output`, the generator shall set `ResultColumns` on every row-returning `Main` statement.
- **E07-REQ-01 — No return:** WHEN `Select` is empty, the generator shall emit only the `Main` statements with `ReturnStrategy` `None`.
- **E07-REQ-01 — Reselect:** WHEN the pack returns `ReselectByKey` and `Select` is not empty, the generator shall add the statements of the [13a ReselectByKey plan](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#reselectbykey-plan).
- **E07-REQ-01 — Matched set:** WHEN the pack returns `ReselectByKey` for an update or delete with a non-empty `Select`, the generator shall render a key-bound `Main` (Decision Y17).
- **E07-REQ-01 — Matched set:** The generator shall build that `Main` `Where` from the key predicate, then the filter, with `KeyParameters` naming the key positions.
- **E07-REQ-01 — Supplied key capture:** WHEN a pack sets `SuppliedKeyQuery` and a row supplies the identity key, the generator shall capture the key per row before the read-back.
- **E07-REQ-01 — Pack bug:** IF a pack's `WriteForm` breaks the 13a plan rules, THEN the generator shall throw `InvalidOperationException`.
- **E07-REQ-01 — Parameter limit:** IF a statement holds more parameters than `caps.MaxParameters`, THEN `Generate` shall return `too-many-parameters`.
- **E07-REQ-01 — Deterministic:** WHEN the same IR, syntax and capabilities are generated twice, the generator shall return byte-identical JSON with a hash over every statement.

## Acceptance criteria

Every case uses the story 21.2 golden IR files (`core/queryir/orders-*.json`) or `QueryIrBuilder` over the fixture snapshot, with `FakeSqlSyntax` and `new Capabilities()` unless the row says otherwise. `RET6` means the returned list `⟦id⟧, ⟦customer_id⟧, ⟦status⟧, ⟦total⟧, ⟦created_at⟧, ⟦shipped_at⟧`, `T2` is `"2026-12-14T09:00:00.0000000+00:00"`, and `t` is `⟦sales⟧.⟦orders⟧`. Expected output is `core/sql-write/<id>.json` under the [golden root](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), in the [13a case file format](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#golden-case-file) with the syntax names `fake-reselect`, `fake-supplied-key` and `fake-singleton` added.

| ID | Type | Given | Then: statements (role: SQL / parameters) and `returnStrategy` |
|---|---|---|---|
| W1 | Happy | `orders-create.json` | Main: `INSERT INTO t (⟦customer_id⟧, ⟦status⟧, ⟦total⟧, ⟦created_at⟧) VALUES ($p0, $p1, $p2, $p3) ‹RETURNING RET6›` / `7` Int64, `"open"`, `"55.5"` Decimal, `T2`; `ResultColumns` = 6 columns; `Returning` |
| W2 | Edge | Insert of 2 rows (`orders-create` row, then `customer_id 8, status hold, total 1, created_at T2`) | Main: `… VALUES ($p0, $p1, $p2, $p3), ($p4, $p5, $p6, $p7) ‹RETURNING RET6›` / row-major values |
| W3 | Happy | `orders-update.json` | Main: `UPDATE t SET ⟦status⟧ = $p0 WHERE ⟦id⟧ = $p1 ‹RETURNING RET6›` / `"closed"`, `7` |
| W4 | Happy | `orders-delete.json` | Main: `DELETE FROM t WHERE ⟦id⟧ = $p0 ‹RETURNING RET6›` / `7` |
| W5 | Happy | `orders-upsert.json` | Main: `‹UPSERT› INTO t (⟦id⟧, ⟦customer_id⟧, ⟦status⟧, ⟦total⟧, ⟦created_at⟧, ⟦shipped_at⟧) VALUES ($p0, $p1, $p2, $p3, $p4, $p5) ‹MATCHING› (⟦id⟧) ‹UPDATE› (⟦customer_id⟧, ⟦status⟧, ⟦total⟧, ⟦created_at⟧, ⟦shipped_at⟧) ‹RETURNING RET6›` / `7, 7, "open", "55.5", T2, null` (DateTimeOffset) |
| W6 | Edge | Insert with `Select = []` (PUT + `If-None-Match: *` + `return=minimal`): W1; W4 with `Select = []` (OData `return=minimal`) | Main only, no `‹RETURNING›`, `ResultColumns = []`; `None` |
| W7 | Edge | Update `Set {shipped_at: null, status: "x"}` (given in that order), `Where Or[id = 7, id = 8]` | Main: `UPDATE t SET ⟦status⟧ = $p0, ⟦shipped_at⟧ = $p1 WHERE (⟦id⟧ = $p2 OR ⟦id⟧ = $p3) ‹RETURNING RET6›` / `"x"`, null, `7`, `8` (snapshot order; null is a parameter) |
| W8 | Happy | W2 with `FakeReselectSyntax` (generated `id`) | Main: `INSERT INTO t (…4…) VALUES ($p0, $p1, $p2, $p3)`; CaptureKeys: `‹LAST_ID›` (`ResultColumns` `[id]`); Main: `… VALUES ($p4, $p5, $p6, $p7)`; CaptureKeys: `‹LAST_ID›`; ReadBack (`keyBound`): `SELECT RET6 FROM t WHERE ⟦id⟧ = $p0` / `$p0` Int64 null; `ReselectByKey` |
| W9 | Happy | `FakeReselectSyntax`; insert into `order_lines` of rows `(7,1,3)` and `(7,2,1)` (key supplied) | Main `INSERT INTO ⟦sales⟧.⟦order_lines⟧ (⟦order_id⟧, ⟦line_no⟧, ⟦qty⟧) VALUES ($p0, $p1, $p2)`; Main `… VALUES ($p3, $p4, $p5)`; ReadBack: `SELECT ⟦order_id⟧, ⟦line_no⟧, ⟦qty⟧ FROM ⟦sales⟧.⟦order_lines⟧ WHERE ((⟦order_id⟧ = $p0 AND ⟦line_no⟧ = $p1) OR (⟦order_id⟧ = $p2 AND ⟦line_no⟧ = $p3))` / `7, 1, 7, 2` |
| W10 | Happy (Decision Y17) | `FakeReselectSyntax`; `orders-update.json` | CaptureKeys: `SELECT ⟦id⟧ FROM t WHERE ⟦id⟧ = $p0` / `7`; Main (`keyBound`, `keyParameters [1]`): `UPDATE t SET ⟦status⟧ = $p0 WHERE (⟦id⟧ = $p1 AND ⟦id⟧ = $p2)` / `"closed"`, null, `7`; ReadBack (`keyBound`): `SELECT RET6 FROM t WHERE ⟦id⟧ = $p0` / null |
| W11 | Happy (Decision Y17) | `FakeReselectSyntax`; `orders-delete.json`; `orders-upsert.json` | Delete: CaptureKeys `SELECT ⟦id⟧ FROM t WHERE ⟦id⟧ = $p0` / `7`; ReadBefore (`keyBound`) `SELECT RET6 FROM t WHERE (⟦id⟧ = $p0 AND ⟦id⟧ = $p1)` / null, `7`; Main (`keyBound`) `DELETE FROM t WHERE (⟦id⟧ = $p0 AND ⟦id⟧ = $p1)` / null, `7`. Upsert: Main (W5 without `‹RETURNING›`), then ReadBack `SELECT RET6 FROM t WHERE ⟦id⟧ = $p0` / `7` |
| W12 | Contract | W3 with `FakePositionalSyntax`; a stub syntax whose `Upsert` returns `ParameterOrder [0, 1, 0]` | `UPDATE t SET ⟦status⟧ = ? WHERE ⟦id⟧ = ?` with names `p0`, `p1`; three parameters `p0, p1, p2` holding values 0, 1, 0 |
| W13 | Happy (Decision P3) | `orders-create.json` with `id: 9` supplied; the same on a test table `sales.tickets` whose PK `id` has `IdentityAlways = true`; W1 unchanged | Main as W1 with `⟦id⟧` first and five parameters; shape `SuppliedIdentity [⟦id⟧]`, `SuppliedIdentityAlways false`; on `tickets` `SuppliedIdentityAlways true`; W1 keeps `SuppliedIdentity []`. A recording fake syntax sees `ReturningTypes` = the six native types of RET6 |
| W14 | Happy | A fake syntax variant `FakeSingletonSyntax` (one `INSERT … ‹RETURNING RET6›` statement per row) with W2's rows; then a stub whose first statement is `‹DECLARE›` with `ReturnsRows = false` | Two Main statements, each with `ResultColumns` = 6 columns; `Returning`. Stub: the `‹DECLARE›` statement has `ResultColumns = []` |
| W15 | Happy (Decision P5 item 2) | `FakeSuppliedKeySyntax`; insert of two `orders` rows supplying `id` 9 and `id` 0 (`SuppliedIdentity [⟦id⟧]`), `Select` RET6; `orders-upsert.json` | Insert: Main `INSERT INTO t (⟦id⟧, …4…) VALUES ($p0, $p1, $p2, $p3, $p4)` / `9, …`; CaptureKeys `‹KEY_OR_LAST_ID $p0›` / `9` (`ResultColumns [id]`); Main `… VALUES ($p5, …, $p9)` / `0, …`; CaptureKeys `‹KEY_OR_LAST_ID $p0›` / `0`; ReadBack (`keyBound`) `SELECT RET6 FROM t WHERE ⟦id⟧ = $p0` / null; `ReselectByKey`. Upsert: Main (W11 upsert), CaptureKeys / `7`, ReadBack (`keyBound`); no ReadBack bound to the supplied value |
| W16 | Happy (Decision P3 clarification, AD-28) | `orders-upsert.json` without `id` (`customer_id 7, status open, total 55.5, created_at T2, shipped_at null`); then the same with `FakeReselectSyntax` | Main: `INSERT INTO t (⟦customer_id⟧, ⟦status⟧, ⟦total⟧, ⟦created_at⟧, ⟦shipped_at⟧) VALUES ($p0, $p1, $p2, $p3, $p4) ‹RETURNING RET6›` / `7, "open", "55.5", T2, null`; `Returning`; a recording fake syntax sees no `Upsert` call. With `FakeReselectSyntax`: Main, CaptureKeys `‹LAST_ID›`, ReadBack (`keyBound`) as W8 for one row; `ReselectByKey` |
| AC6-13 | Exceptional | Insert of 3 rows × 4 columns, `caps.MaxParameters = 11`, with `FakeSqlSyntax`; then with `FakeReselectSyntax` | `too-many-parameters`; success (4 per statement) |
| AC6-14 | Exceptional | Stub syntaxes: (a) a generated-key `ReselectByKey` insert of 2 rows returned as one statement; (b) the same with `GeneratedKeyQuery = null`; (c) a `ParameterOrder` holding index 9 for a 4-parameter shape; (d) a `SuppliedKeyQuery` insert of 2 rows returned as one statement; (e) a `ReselectByKey` update form with two statements | `InvalidOperationException` for each (pack bug, not a client error) |
| AC6-15 | Contract | Stub syntax returning `Output` for W3 | One Main statement with `ResultColumns` = 6 columns; `Output`; no extra statement |
| AC6-16 | Contract (INV-4) | W10 generated twice | Byte-identical JSON; `StatementHash` = SHA-256 of the three SQL texts joined with `\n` |
| AC6-17 | Contract (INV-1) | Every golden W1–W16 | `LiteralGuard` (story 21.4): no value text in SQL, no `'` character, no `NULL` keyword other than in `IS NULL` / `IS NOT NULL` |

## Invariants & Boundaries

- Binding invariants: `INV-1` (parameter values), `INV-4` (deterministic SQL), `INV-12` (generated identity keys, W1, W8, W16), `INV-13` (supplied identity keys, W13, W15)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: any dialect's write text, `RETURNING`/`OUTPUT` choice or generated-key query (the Write SQL stories: PostgreSQL 23.3, Firebird 25.4); the insert write limit (story 21.1, validator V15); execution, transactions and the affected-row write limit (story 23.2); HTTP status codes (stories 23.4 and 23.5).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E07-REQ-01 Shapes, Null values, Bind form, Returned rows | W1–W5, W7, W14, AC6-15 | Exact SQL, parameters and `ReturnStrategy` | Golden test |
| E07-REQ-01 No return | W6 | `Main` only; `None` | Golden test |
| E07-REQ-01 Supplied identity, Generated identity; INV-12, INV-13 | W1, W13 | `SuppliedIdentity` and `SuppliedIdentityAlways` as listed | Golden test |
| E07-REQ-01 Upsert as insert, Upsert shape; INV-12 | W5, W16 | Insert form without `Upsert` call; upsert form with key | Golden test |
| E07-REQ-01 Reselect, Matched set, Supplied key capture; INV-13 | W8–W11, W15 | Statements and roles of the 13a plan | Golden test |
| E07-REQ-01 Bind form | W12 | Positional and repeated parameters | Golden test |
| E07-REQ-01 Parameter limit, Pack bug | AC6-13, AC6-14 | `too-many-parameters`; `InvalidOperationException` | Unit |
| E07-REQ-01 Deterministic; INV-4 | AC6-16 | Byte-identical JSON and hash | Unit |
| INV-1 | AC6-17 | No literal value in any write golden | Golden assertion |
| E07-REQ-01 in the console | Playground GraphQL tab on the analyzed PostgreSQL connection `sales-pg` (PostgreSQL pack, mocked Npgsql driver), Dry run on: **Run** `createOrders` with two items, then `updateOrders(filter:{id:{eq:7}}, item:{status:"closed"})` | The SQL preview shows one PostgreSQL `INSERT … VALUES (@p0, @p1, @p2, @p3), (@p4, @p5, @p6, @p7) RETURNING …` and then `UPDATE … SET "status" = @p0 WHERE "id" = @p1 RETURNING …`, with parameter names and types and no value; zero target calls | Console (Playwright), accepted through story 23.6 |

Verify: Run the write SQL golden tests with the fake syntaxes and no database: W1–W16 match exactly, including the ReselectByKey plan and the upsert-as-insert case, and `LiteralGuard` passes every golden. Accepted in the console through story 23.6 (Run mutations and OData writes from the playground): on `sales-pg` with Dry run on, a two-item `createOrders` shows one PostgreSQL `INSERT … VALUES (…), (…) RETURNING …` with parameter names and types and no value.

## References

- parent — [epic-gw-u7-write-postgresql-rows](../epic-gw-u7-write-postgresql-rows.md), section Requirements
- design — [13a Base SQL generator: writes](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#base-sql-generator-writes), [13a dialect pack contract](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#dialect-pack-contract)
- design — [02 upsert contract](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14)
- story — [story 21.4](../../epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md) (filter renderer, fake syntax, `LiteralGuard`), [story 21.2](../../epic-gw-u5-preview-postgresql-sql/tickets/story-translate-graphql-to-queryir.md) (write QueryIR goldens), [story 19.1](../../epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) (shape and `WriteForm` records)
- story — [story 23.2](story-execute-writes-in-the-commandexecutor.md) (statement roles at run time), [story 23.3](story-write-sql-postgresql.md) (PostgreSQL write forms), [story 23.6](story-run-mutations-and-odata-writes-from-the-playground.md) (console acceptance)

## Notes

- Decision: 2026-12-14 (Decision P1, [13 plan impact](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#plan-impact-decision-p1)). Moved here from the write-compiler contract of [old E07 story 1](story-graphql-create-update-delete.md) (now story 23.4) and the upsert node of former R6 story 3.
- Decision: 2026-12-14 (validation finding "second spec"). The helper signatures, the write rendering table, the ReselectByKey plan and the write fakes moved to [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#base-sql-generator-writes). The shape and `WriteForm` records are owned by story 19.1; this story fills them.
- Decision: 2026-12-14 (Decision P3, user). An omitted identity key is generated by the database and a supplied one is written as given; the pack writes the override form (`OVERRIDING SYSTEM VALUE`, `SET IDENTITY_INSERT … ON/OFF`, or nothing).
- Decision: 2026-12-14 (Decision P3 clarification, AD-28). An upsert that omits a single-column identity PK renders the pack's Insert form (W16). An upsert that omits a non-identity PK is refused earlier by validator V5 with `validation-failed` (story 21.1).
- Decision: 2026-12-14 (Decision P5 item 2, implementing P4 item 3). A supplied identity `0` on MySQL and MariaDB follows the server's native behaviour, so `WriteForm.SuppliedKeyQuery` adds a per-row `CaptureKeys` bound to the supplied key, and the `ReadBack` binds the captured key (W15). Packs that leave it null keep the read-back by the supplied value. MySQL and MariaDB are roadmap packs (Decision Z3); the contract member stays dormant in release 1 and W15 stays a fake-syntax golden (Z2–Z5 hand-off, Unresolved).
- Decision: 2026-12-14 (Decision P5). The generator renders no write limit: inserts are bounded by validator V15 and update, delete and upsert by the executor's rollback against `Limits.MaxWriteRows` (story 23.2).
- Decision: 2026-12-14 (P1 consolidation). `ReturningTypes` on the four shapes (the SQL Server `OUTPUT … INTO @out` table variable, a roadmap pack, Decision Z3) and `WriteStatement.ReturnsRows` (Firebird 3/4 singleton `RETURNING`, story 25.4; W13, W14).
- R&D (2026-12-14), SQL Server `OUTPUT`. Source: Microsoft Learn, "OUTPUT clause (Transact-SQL)", accessed 2026-12-14: `OUTPUT` without `INTO` fails on a table with an enabled trigger; row order is not guaranteed; rows return even when the statement rolls back. Consequence: the SQL Server pack (roadmap, Decision Z3) uses `OUTPUT … INTO @out`, the executor discards rows on failure (story 23.2), and the write endpoints (stories 23.4 and 23.5) must not promise input order.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden tests with fake syntaxes; no database is involved, so no environment can block it.
- Assumption: `ReselectByKey` for update captures the keys before the update and delete reads the rows before deleting; under READ COMMITTED the returned rows are best effort, and the affected-row count always comes from `Main`.
- Assumption: `KeyIsGenerated` is true only for a single-column identity PK absent from the rows; other generated keys need a pack with `Returning` or `Output`. The PostgreSQL and Firebird Write SQL stories (23.3, 25.4) confirm their case.
- Assumption: an upsert whose row holds only the PK gets `UpdateColumns = []`, and each pack renders its "do nothing on conflict" form.
- Waits on "21.2" because: the cases read story 21.2's write QueryIR goldens. Waits on "21.4" because: the `Where` uses story 21.4's filter renderer and `FakeSqlSyntax`.
- Risk: high — a wrong shape or read-back plan writes the wrong columns or returns the wrong rows on every dialect.
- Extra check: review the ReselectByKey goldens W8–W11 against the [PostgreSQL](../../../../arch-data-gateway/detail-design/dialects/postgresql.md) and [Firebird](../../../../arch-data-gateway/detail-design/dialects/firebird.md) dialect designs before story 23.3 starts.
- Decision: 2026-12-14 (Decision Y17, architect R&D; PR review finding 5). A `ReselectByKey` update or delete with returned rows captures the keys, then runs one key-bound `Main` per key with the filter repeated, so the response lists exactly the rows the command mutated; a separate filtered `SELECT` and `UPDATE`/`DELETE` can see different rows under default isolation (W10, W11, AC6-14 e; [13a ReselectByKey plan](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#reselectbykey-plan)).
- Decision: 2026-12-14 (Decision Y16, architect; PR review finding 4). `Generate` receives the validated `TableInfo`, which `WriteShapeBuilder` and `ReselectPlanner` read for the PK, the column order and the identity flags.
- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U7). Old E03 story 6 is built in U7, the first slice that shows a write. Its unit and golden tests move it to review, and it is done when the console check of story 23.6 passes. The fake pack stays a unit-test seam.
