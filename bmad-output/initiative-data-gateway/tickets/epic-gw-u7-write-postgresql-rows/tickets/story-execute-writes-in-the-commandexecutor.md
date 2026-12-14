---
id: 2
type: story
title: "Execute writes in the CommandExecutor"
parent: epic-gw-u7-write-postgresql-rows
covers: ["E07-REQ-02"]
okrs: []
invariants: ["INV-6", "INV-7", "INV-9", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [1, "22.1"]
refined: true
hitl: false
risk: high
---

# Execute writes in the CommandExecutor

## Description

The executor runs every compiled write in one transaction, rolls back an update, delete or upsert that affects more than 1,000 rows with `write-limit-exceeded`, runs the `ReselectByKey` statements in their roles, and turns every driver failure into a registry code without leaking values. Developers first see it work when a write runs from the playground in story 23.6.

## Requirements

- **E07-REQ-02 — Transaction:** WHEN `ExecuteAsync` runs, the executor shall run every statement in one transaction by the [13a role table](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-and-write-execution).
- **E07-REQ-02 — Returned rows:** WHEN a `Main` statement has result columns, the executor shall append its rows to the result in statement order.
- **E07-REQ-02 — Key-bound main:** WHEN a write command holds a key-bound `Main`, the executor shall run it once per captured key, in capture order.
- **E07-REQ-02 — Mutated rows only:** WHEN a key-bound `Main` has run, the executor shall return only the read-before or read-back rows of keys whose run affected a row.
- **E07-REQ-02 — Captured-key limit:** IF more than `Limits.MaxWriteRows` keys are captured, THEN the executor shall return `write-limit-exceeded` before any key-bound `Main` runs (Decision Y17).
- **E07-REQ-02 — Upsert count:** WHEN an upsert command completes, the executor shall report one affected row per upserted row, whatever the driver reported.
- **E07-REQ-02 — Write limit:** IF an update, delete or upsert affects more than `Limits.MaxWriteRows` rows, THEN the executor shall roll back and return `write-limit-exceeded`.
- **E07-REQ-02 — Limit payload:** WHEN the executor returns `write-limit-exceeded`, the executor shall set `limit` to 1,000 and `affected` to the normalized count.
- **E07-REQ-02 — Commit:** WHEN every statement of a write succeeds within the write limit, the executor shall commit once.
- **E07-REQ-02 — Write failure:** IF any write statement throws, THEN the executor shall roll back, discard every row read and return the classified error.
- **E07-REQ-02 — Write timeout:** IF the budget token is cancelled during a write statement, THEN the executor shall roll back and return `statement-timeout`.
- **E07-REQ-02 — Client gone:** IF the request token is cancelled during a write, THEN the executor shall roll back and rethrow `OperationCanceledException`.
- **E07-REQ-02 — Rollback failure:** IF the rollback itself throws, THEN the executor shall log a warning without its message and return the original error.
- **E07-REQ-02 — Database error:** IF the pack maps a write failure to no code, THEN the executor shall return `database-error` with a fixed message and the `sqlState` when known.
- **E07-REQ-02 — No leak:** The executor shall keep parameter values, SQL text, connection strings and driver messages out of every write error and log record.
- **E07-REQ-02 — Log record:** WHEN a write call ends, the executor shall write one `gateway.command` record with exactly the seven fields of 13a.
- **E07-REQ-02 — Misuse:** IF `ExecuteAsync` receives a `Select` command, THEN the executor shall throw `ArgumentException`.

## Acceptance criteria

Each case runs `CommandExecutor` with `FakeTargetConnectionFactory`, `FakeTimeProvider` (start 2026-12-14T00:00:00Z), a `FakeLogger<CommandExecutor>` and a handle with `ConnectionPolicy(50, 30, true, true)`. The commands are the story 23.1 write goldens, loaded with `CompiledCommandJson.Read` (test-only use). The ADO.NET doubles are listed in [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams). The pack is a stub `IDialectPack` whose `Types` and `Errors` use the story 19.1 defaults unless stated. The budget, the statement classification and the binding order are story 22.1; opening and its classification are story 19.2.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC2-1 | Happy | W1 (`Returning`); script `Rows(6 columns, 1 row, recordsAffected 1)` | `ExecuteAsync` | Events `Open, Begin, Execute, Commit, Dispose`; `AffectedRows 1`; one row of 6 values |
| AC2-2 | Exceptional | W8 with the second `Main` scripted to throw `FakeDbException("dup key 's3cret-value'", "23505", 1)` | `ExecuteAsync` | One `Rollback`, no `Commit`; `database-error` with message `The database reported an error.`, extension `sqlState = 23505`; no rows returned |
| AC2-3 | Happy | W8 (`ReselectByKey`, generated keys); the two `CaptureKeys` return `101` and `102` | `ExecuteAsync` | Execute order: Main, Capture, Main, Capture, ReadBack with `$p0 = 101`, ReadBack with `$p0 = 102`; then `Commit`; `AffectedRows 2` (from the NonQuery counts); rows in key order 101, 102 |
| AC2-4 | Edge | W10 with `CaptureKeys` returning no row; W11 delete with `CaptureKeys` returning `7`, `ReadBefore` returning 1 row and Main `NonQuery(1)` | `ExecuteAsync` each | Update: no `Main` and no `ReadBack` execution, `AffectedRows 0`, rows `[]`, `Commit`. Delete: execute order CaptureKeys, ReadBefore with `$p0 = 7`, Main with `$p0 = 7`; the `ReadBefore` row returned, `AffectedRows 1` |
| AC2-5 | Edge (Decision Y17) | W10 with `CaptureKeys` returning `7` and `8`, Main for `7` scripted `NonQuery(1)` and for `8` `NonQuery(0)` (row 8 stopped matching); W11 delete with the same keys, both `ReadBefore` returning a row, Main for `7` `NonQuery(1)` and for `8` `NonQuery(0)` | `ExecuteAsync` each | Update: Main runs twice with the key bound at `keyParameters [1]` (`$p1 = 7`, then `8`); one `ReadBack` with `$p0 = 7`; `AffectedRows 1`; rows `[7]`. Delete: `AffectedRows 1`; rows `[7]` (the row read for `8` is dropped). Both `Commit` |
| AC2-6 | Edge | AC2-2 with `Rollback` scripted to throw | `ExecuteAsync` | The original `database-error` is returned; a warning log record without the exception message |
| AC2-7 | Exceptional / edge (Decision P5, INV-9) | W3 update with `Select = []` (Main only) scripted `NonQuery(1001)`; the same with `NonQuery(1000)`; W6 delete (Main only) scripted `NonQuery(1001)`; W10 with `CaptureKeys` returning 1,001 keys (Decision Y17); upsert W5 scripted `recordsAffected 2`; W1 insert returning 1 row | `ExecuteAsync` each | Update 1,001: `Rollback`, no `Commit`, `write-limit-exceeded` (400) with `Extensions` `limit = 1000`, `affected = 1001`, no rows; update 1,000: `Commit`, `AffectedRows 1000`; delete 1,001: `Rollback`, `write-limit-exceeded`, `affected = 1001`; W10 with 1,001 keys: no `Main` executed, `Rollback`, `write-limit-exceeded`, `affected = 1001`; upsert: normalized to 1, `Commit`; insert: `Commit` with no limit check here (validator V15 of story 21.1 bounds inserts) |
| AC2-8 | Exceptional (INV-7) | W3 scripted `BlockUntilCancelled`; policy timeout 30 s | `ExecuteAsync`, then `FakeTimeProvider.Advance(30 s)` | `statement-timeout` (504); one `Rollback`, no `Commit`; connection disposed; log `Outcome = statement-timeout` |
| AC2-9 | Exceptional | W3 scripted `BlockUntilCancelled`; the request token is cancelled | `ExecuteAsync` | `OperationCanceledException` propagates; `Rollback` event; no `Commit`; log `Outcome = cancelled` |
| AC2-10 | Exceptional | W3 scripted `Throw(new InvalidOperationException("s3cret-value"))` with a `MapOther` stub returning `unique-violation`; W3 with an `Errors.MapExecution` stub returning `schema-drift` | `ExecuteAsync` each | `unique-violation`; `schema-drift` (409); each with one `Rollback`, no `Commit`; no unhandled exception |
| AC2-11 | Happy | A command with two `Main` statements, each with `ResultColumns` (one statement per row), scripted `Rows(6 columns, 1 row, 1)` each | `ExecuteAsync` | Both rows in statement order; `AffectedRows 2`; one `Commit` |
| AC2-12 | Edge | Upsert W5 scripted `Rows(…, 1 row, recordsAffected 2)`; then `recordsAffected 0` | `ExecuteAsync` each | `AffectedRows 1` both times; one row |
| AC2-13 | Contract | AC2-2 with an `Errors.SqlStateOf` stub returning `"23000"` | `ExecuteAsync` | `database-error` with extension `sqlState = 23000` |
| AC2-14 | Contract (INV-19) | Every case above, with the sentinels `s3cret-value` in a parameter and in the driver message and `Password=` in the fake connection string | Inspect every log record and every `GatewayError` (message, target, extensions) | No sentinel and no SQL text appears; each call has exactly one `gateway.command` record with the 7 fields |
| AC2-15 | Contract | Read golden G1 (story 21.4) passed to `ExecuteAsync` | Call | `ArgumentException` |

## Invariants & Boundaries

- Binding invariants: `INV-6` (native type binding through the pack's `ITypeMapper`, as in story 22.1), `INV-7` (the 30 s command bound), `INV-9` (affected-row write limit), `INV-19` (no secret exposure)
- Must not change: the read path, budget and statement classification of story 22.1; the open path of story 19.2; any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: the insert write limit (story 21.1, validator V15); each pack's error numbers (PostgreSQL in story 23.3); updating the `SchemaCurrent` condition on `schema-drift` and HTTP status mapping (stories 23.4 and 23.5).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E07-REQ-02 Transaction, Returned rows, Commit | AC2-1, AC2-11 | Transaction events per role; one commit | Unit (mocked driver) |
| E07-REQ-02 Key-bound main, Mutated rows only, Captured-key limit | AC2-3 … AC2-5, AC2-7 (W10 with 1,001 keys) | Roles in order; only mutated keys returned; no `Main` over 1,000 keys | Unit (mocked driver) |
| E07-REQ-02 Write limit, Limit payload, Upsert count; INV-9 | AC2-7, AC2-12 | 1,001 rolls back with `limit 1000`; 1,000 commits; upsert normalized to 1 | Unit (mocked driver) |
| E07-REQ-02 Write failure, Rollback failure, Database error | AC2-2, AC2-6, AC2-10, AC2-13 | Rollback; original error; `sqlState` | Unit (mocked driver) |
| E07-REQ-02 Write timeout, Client gone; INV-7 | AC2-8, AC2-9 | `statement-timeout` after rollback; cancellation after rollback | Unit (mocked driver) |
| E07-REQ-02 Misuse | AC2-15 | `ArgumentException` | Unit |
| E07-REQ-02 No leak, Log record; INV-19 | AC2-14 | No sentinel; one record with seven fields | Log assertion |
| E07-REQ-02 in the console | Playground GraphQL tab on the analyzed PostgreSQL connection `sales-pg` (PostgreSQL pack, mocked Npgsql driver), Dry run off: **Run** `updateOrders(filter:{status:{eq:"hold"}}, item:{status:"open"}){ affectedRows }` with Main scripted `NonQuery(1001)`, then with `NonQuery(1000)` | The errors panel shows `write-limit-exceeded` with limit 1000 and affected 1001; then the result shows `affectedRows` 1000 | Console (Playwright), accepted through story 23.6 |

Verify: Run the executor write tests over the scripted ADO.NET doubles with no database: a write runs in one transaction, an update with `NonQuery(1001)` rolls back with `write-limit-exceeded` (`limit` 1000, `affected` 1001) while `NonQuery(1000)` commits, a failing statement rolls back, and no sentinel value appears in any log or error. Accepted in the console through story 23.6 (Run mutations and OData writes from the playground): on `sales-pg` with Dry run off, an update scripted to affect 1,001 rows shows `write-limit-exceeded` with limit 1000 and affected 1001, and one scripted to affect 1,000 rows shows `affectedRows` 1000.

## References

- parent — [epic-gw-u7-write-postgresql-rows](../epic-gw-u7-write-postgresql-rows.md), section Requirements
- design — [13a Command executor](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#command-executor), [13a read and write execution](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-and-write-execution), [13a ReselectByKey plan](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#reselectbykey-plan), [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams)
- design — [01 write limit](../../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), [02 execution](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#execution), [10 error registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- story — [story 23.1: Generate write and upsert SQL in the base SqlGenerator](story-generate-write-sql.md) (write goldens and statement roles); [story 22.1: Execute reads in the CommandExecutor](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-execute-reads-in-the-commandexecutor.md) (budget, classification, binding); [story 19.2](../../epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md) (open, scripted ADO.NET doubles)
- story — [story 23.6: Run mutations and OData writes from the playground](story-run-mutations-and-odata-writes-from-the-playground.md) (console acceptance)

## Notes

- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U7). Split from old E03 story 7 (Execute compiled commands in the CommandExecutor): its open part is story 19.2 (U3), its read part story 22.1 (U6) and this write part U7. The requirement lines and cases are the write lines and cases of the old story, renumbered; AC2-8 is the write form of the old read timeout case, and the old key-bound write line is split into three atomic lines.
- Decision: 2026-12-14 (Decision Z4). Built in U7; its unit and golden tests move it to review, and it is done when the console check of story 23.6 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (Decision P1, [13 plan impact](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#plan-impact-decision-p1)). The transaction part came from old E07 story 1 (now [story 23.4](story-graphql-create-update-delete.md)).
- Decision: 2026-12-14 (Decision P5). One fixed write limit, `Limits.MaxWriteRows` = 1,000 (story 19.1): the executor rolls back an update, delete or upsert whose normalized count exceeds it (AC2-7); an insert is bounded by validator V15 before any SQL, so `RETURNING` and read-back results are bounded too. The connection policy has no write-cap member.
- Decision: 2026-12-14 (Decision Y17, architect R&D; PR review finding 5). A key-bound `Main` runs once per captured key, and only the rows of keys it mutated are returned, so a `ReselectByKey` update or delete response lists exactly the rows changed; more than 1,000 captured keys stop before any `Main` (AC2-4, AC2-5, AC2-7; [13a read and write execution](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-and-write-execution)).
- Decision: 2026-12-14 (P1 consolidation). Returning rows of every `Main` are appended; upsert counts are normalized here; `sqlState` comes from `IErrorMapper.SqlStateOf`. Stories 23.3, 23.4 and 23.5 rely on these rules.
- Decision: 2026-12-14 (Decision P2, user confirmed). Raw ADO.NET, no Dapper; AD-22 revised.
- Resolved 2026-12-14: the registry in [10](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry) has `unique-violation`, `foreign-key-violation`, `not-null-violation` and `check-violation`; each pack's `MapExecution` maps its driver numbers to them (PostgreSQL in story 23.3).
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on unit tests with mocked drivers; a real-database check of transactions is an opt-in claim of the PostgreSQL pack (story 23.3).
- Waits on 1 because: the cases run the story 23.1 write goldens with their statement roles. Waits on "22.1" because: the write path reuses the budget, the statement classification and the binding order of the read path.
- Risk: high — a missed rollback or timeout lets a write change more than 1,000 rows or hold a database connection past the budget.
- Extra check: mutation-test the rollback: removing the write-limit rollback must fail AC2-7.
