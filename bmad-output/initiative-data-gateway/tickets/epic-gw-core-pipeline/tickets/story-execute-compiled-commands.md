---
id: 7
type: story
title: "Execute compiled commands in the CommandExecutor"
parent: "epic-gw-core-pipeline"
covers: ["REQ-07"]
okrs: []
invariants: ["INV-6", "INV-7", "INV-9", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [5, 6]
refined: true
hitl: false
risk: high
---

# Execute compiled commands in the CommandExecutor

## Description

The executor runs a compiled command over raw ADO.NET on a connection that R3 creates. It keeps every request inside one time budget, reads at most one extra row to know whether more exist, runs each write in one transaction, rolls back a write that affects more than 1,000 rows, and turns every driver failure into a registry code without leaking values. A dry run never reaches it.

## Requirements

- **REQ-07 — Open:** WHEN a command starts, the executor shall open the connection from `ITargetConnectionFactory` under the 10 s connect timer and the request budget.
- **REQ-07 — Factory failure:** IF the connection factory returns a failed `Result`, THEN the executor shall return that error unchanged without opening.
- **REQ-07 — Open classify:** IF opening throws, THEN the executor shall classify the exception by the four open branches of [13a classification](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#open-and-statement-classification).
- **REQ-07 — Dispose:** The executor shall dispose the connection on every path, success or failure.
- **REQ-07 — Budget:** WHEN a command starts, the executor shall give every statement one token linked to the request and to `policy.TimeoutSeconds`.
- **REQ-07 — Advisory timeout:** The executor shall set `CommandTimeout` to the remaining whole seconds, at least 1, as advice only.
- **REQ-07 — Statement timeout:** IF the budget token is cancelled during a statement, THEN the executor shall return `statement-timeout`.
- **REQ-07 — Client gone:** IF the request token is cancelled, THEN the executor shall rethrow `OperationCanceledException` and return no result.
- **REQ-07 — Statement classify:** IF a statement, `Bind`, `PrepareCommand` or `Read` throws, THEN the executor shall classify it by the six statement branches of 13a.
- **REQ-07 — Read:** WHEN `QueryAsync` runs, the executor shall read at most `FetchRows` rows, drop the extra row and set `HasMore`.
- **REQ-07 — Count:** WHEN the command holds a `Count` statement, the executor shall run it after `Main` and return its value as `TotalCount`.
- **REQ-07 — Cell values:** The executor shall bind every parameter through `ITypeMapper.Bind` in list order and read every cell through `ITypeMapper.Read`.
- **REQ-07 — Prepare:** WHEN the last parameter of a statement is bound, the executor shall call `ITypeMapper.PrepareCommand` once before executing.
- **REQ-07 — Write:** WHEN `ExecuteAsync` runs, the executor shall run every statement in one transaction by the [13a role table](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-and-write-execution).
- **REQ-07 — Key-bound write:** WHEN a write command holds a key-bound `Main`, the executor shall run it once per captured key, return only the read-before or read-back rows of the keys whose run affected a row, and refuse more than `Limits.MaxWriteRows` captured keys with `write-limit-exceeded` before any `Main` runs (Decision Y17).
- **REQ-07 — Upsert count:** WHEN an upsert command completes, the executor shall report one affected row per upserted row, whatever the driver reported.
- **REQ-07 — Write limit:** IF an update, delete or upsert affects more than `Limits.MaxWriteRows` rows, THEN the executor shall roll back and return `write-limit-exceeded`.
- **REQ-07 — Limit payload:** WHEN the executor returns `write-limit-exceeded`, it shall set `limit` to 1,000 and `affected` to the normalized count.
- **REQ-07 — Commit:** WHEN every statement of a write succeeds within the write limit, the executor shall commit once.
- **REQ-07 — Write failure:** IF any write statement throws, THEN the executor shall roll back, discard every row read and return the classified error.
- **REQ-07 — Rollback failure:** IF the rollback itself throws, THEN the executor shall log a warning without its message and return the original error.
- **REQ-07 — No leak:** The executor shall keep parameter values, SQL text, connection strings and driver messages out of every error and log.
- **REQ-07 — Database error:** WHEN the mapper returns no code, the executor shall return `database-error` with a fixed message and the `sqlState` when known.
- **REQ-07 — Log record:** WHEN a call ends, the executor shall write one `gateway.command` record with exactly the seven fields of 13a.
- **REQ-07 — Misuse:** IF `QueryAsync` gets a write or `ExecuteAsync` gets a `Select`, THEN the executor shall throw `ArgumentException`.

## Acceptance criteria

Each case runs `CommandExecutor` with `FakeTargetConnectionFactory`, `FakeTimeProvider` (start 2026-12-14T00:00:00Z), a `FakeLogger<CommandExecutor>` and a handle with `ConnectionPolicy(50, 30, true, true)`. The commands are the story 5 and story 6 goldens, loaded with `CompiledCommandJson.Read` (added here, test-only use). The ADO.NET doubles are listed in [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams). The pack is a stub `IDialectPack` whose `Types` and `Errors` use the story 1 defaults unless stated.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC7-1 | Happy | Golden G1 (`FetchRows 51`); script: 1,000 rows | `QueryAsync` | 51 `Read` calls, 50 rows, `HasMore = true`, reader and connection disposed. One `Execute` event with the G1 SQL, `CommandTimeout 30`, `SingleResult`, and parameters `$p0 … $p6` in order. No `Begin` event |
| AC7-2 | Edge | G1; scripts of 50 rows and of 0 rows | `QueryAsync` each | 50 rows, `HasMore = false`; 0 rows, `HasMore = false` |
| AC7-3 | Happy | G15 (with Count); count script `Scalar(1234)` | `QueryAsync` | Two `Execute` events, Main then Count; `TotalCount = 1234`. Without Count (G3): `TotalCount = null`, one event |
| AC7-4 | Edge (INV-6) | A command whose `ResultColumns` hold `total` as `BigDecimal` and a nullable `shipped_at`; the row is `(12345678901234567890.12345m, DBNull)` | `QueryAsync` | Values `"12345678901234567890.12345"` (invariant string) and `null`; a recording `ITypeMapper` saw one `Read` per cell and one `Bind` per parameter |
| AC7-5 | Exceptional (INV-7) | G1; script `BlockUntilCancelled`; policy timeout 30 s | `QueryAsync`, then `FakeTimeProvider.Advance(30 s)` | `statement-timeout` (504); the command saw its token cancelled; connection disposed; log `Outcome = statement-timeout` |
| AC7-6 | Edge (INV-7) | G15; Main script `AdvanceClock(12.4 s, Rows …)`; then a second run with `AdvanceClock(29.5 s, …)` | `QueryAsync` | The Count statement gets `CommandTimeout 18` (ceil of 17.6); in the second run, `1` |
| AC7-7 | Exceptional | W3; script `BlockUntilCancelled`; the request token is cancelled | `ExecuteAsync` | `OperationCanceledException` propagates; `Rollback` event; no `Commit`; log `Outcome = cancelled` |
| AC7-8 | Happy | W1 (`Returning`); script `Rows(6 columns, 1 row, recordsAffected 1)` | `ExecuteAsync` | Events `Open, Begin, Execute, Commit, Dispose`; `AffectedRows 1`; one row of 6 values |
| AC7-9 | Exceptional | W8 with the second `Main` scripted to throw `FakeDbException("dup key 's3cret-value'", "23505", 1)` | `ExecuteAsync` | One `Rollback`, no `Commit`; `database-error` with message `The database reported an error.`, extension `sqlState = 23505`; no rows returned |
| AC7-10 | Happy | W8 (`ReselectByKey`, generated keys); the two `CaptureKeys` return `101` and `102` | `ExecuteAsync` | Execute order: Main, Capture, Main, Capture, ReadBack with `$p0 = 101`, ReadBack with `$p0 = 102`; then `Commit`; `AffectedRows 2` (from the NonQuery counts); rows in key order 101, 102 |
| AC7-11 | Edge | W10 with `CaptureKeys` returning no row; W11 delete with `CaptureKeys` returning `7`, `ReadBefore` returning 1 row and Main `NonQuery(1)` | `ExecuteAsync` each | Update: no `Main` and no `ReadBack` execution, `AffectedRows 0`, rows `[]`, `Commit`. Delete: execute order CaptureKeys, ReadBefore with `$p0 = 7`, Main with `$p0 = 7`; the `ReadBefore` row returned, `AffectedRows 1` |
| AC7-11b | Edge (Decision Y17) | W10 with `CaptureKeys` returning `7` and `8`, Main for `7` scripted `NonQuery(1)` and for `8` `NonQuery(0)` (row 8 stopped matching); W11 delete with the same keys, both `ReadBefore` returning a row, Main for `7` `NonQuery(1)` and for `8` `NonQuery(0)` | `ExecuteAsync` each | Update: Main runs twice with the key bound at `keyParameters [1]` (`$p1 = 7`, then `8`); one `ReadBack` with `$p0 = 7`; `AffectedRows 1`; rows `[7]`. Delete: `AffectedRows 1`; rows `[7]` (the row read for `8` is dropped). Both `Commit` |
| AC7-12 | Exceptional | G1 throws `FakeDbException` with an `Errors.MapExecution` stub returning `schema-drift`; the same with the default mapper | `QueryAsync` each | `schema-drift` (409); `database-error` (502) |
| AC7-13 | Exceptional | `OpenAsync` throws `FakeDbException`, and `Errors.Map` returns `connect-auth-failed`; a factory returning `Result.Fail(credentials-unreadable)` | `QueryAsync` each | `connect-auth-failed`; `credentials-unreadable` with no `Open` event |
| AC7-14 | Edge | AC7-9 with `Rollback` scripted to throw | `ExecuteAsync` | The original `database-error` is returned; a warning log record without the exception message |
| AC7-15 | Exceptional / edge (Decision P5, INV-9) | W3 update with `Select = []` (Main only) scripted `NonQuery(1001)`; the same with `NonQuery(1000)`; W6 delete (Main only) scripted `NonQuery(1001)`; W10 with `CaptureKeys` returning 1,001 keys (Decision Y17); upsert W5 scripted `recordsAffected 2`; W1 insert returning 1 row | `ExecuteAsync` each | Update 1,001: `Rollback`, no `Commit`, `write-limit-exceeded` (400) with `Extensions` `limit = 1000`, `affected = 1001`, no rows; update 1,000: `Commit`, `AffectedRows 1000`; delete 1,001: `Rollback`, `write-limit-exceeded`, `affected = 1001`; W10 with 1,001 keys: no `Main` executed, `Rollback`, `write-limit-exceeded`, `affected = 1001`; upsert: normalized to 1, `Commit`; insert: `Commit` with no limit check here (validator V15 bounds inserts) |
| AC7-16 | Contract (INV-19) | Every case above, with the sentinels `s3cret-value` in a parameter and in the driver message and `Password=` in the fake connection string | Inspect every log record, every `GatewayError` (message, target, extensions) | No sentinel and no SQL text appears; each call has exactly one `gateway.command` record with the 7 fields |
| AC7-17 | Contract | W1 passed to `QueryAsync`; G1 passed to `ExecuteAsync` | Call | `ArgumentException` for each |
| AC7-18 | Contract | G1 with a recording `ITypeMapper` | `QueryAsync` | Event order per statement: every `Bind`, then one `PrepareCommand(command, statement)`, then `Execute` |
| AC7-19 | Exceptional | `FailOpen(new OperationCanceledException())` with the request token alive; `BlockOpenUntilCancelled()` and `FakeTimeProvider.Advance(10 s)`; `FailOpen(new InvalidOperationException())` with the default mapper and with a `MapOther` stub returning `connect-auth-failed`; `BlockOpenUntilCancelled()` with the request token cancelled | `QueryAsync` each | `connect-timeout`; `connect-timeout` with no `Execute` event; `connect-driver-error`; `connect-auth-failed`; `OperationCanceledException` propagates. The connection is disposed every time |
| AC7-20 | Exceptional | G1 scripted `Throw(new OperationCanceledException())` with neither token cancelled | `QueryAsync` | `statement-timeout` (504) |
| AC7-21 | Exceptional | A `Bind` stub throwing `GatewayException(type-mismatch)`; a `Read` stub throwing `OverflowException`; G1 scripted `Throw(new InvalidOperationException("s3cret-value"))` with the default mapper and with a `MapOther` stub returning `unique-violation` | `QueryAsync` / `ExecuteAsync` each | `type-mismatch`; `database-error`; `database-error`; `unique-violation`; writes roll back; no unhandled exception |
| AC7-22 | Happy | A command with two `Main` statements, each with `ResultColumns` (one statement per row), scripted `Rows(6 columns, 1 row, 1)` each | `ExecuteAsync` | Both rows in statement order; `AffectedRows 2`; one `Commit` |
| AC7-23 | Edge | Upsert W5 scripted `Rows(…, 1 row, recordsAffected 2)`; then `recordsAffected 0` | `ExecuteAsync` each | `AffectedRows 1` both times; one row |
| AC7-24 | Contract | AC7-9 with an `Errors.SqlStateOf` stub returning `"23000"` | `ExecuteAsync` | `database-error` with extension `sqlState = 23000` |

## Invariants & Boundaries

- Binding invariants: `INV-6` (native type binding through the pack's `ITypeMapper`; decimals beyond .NET range read as strings), `INV-7` (the 10 s connect and 30 s command bounds), `INV-9` (affected-row write limit), `INV-19` (no secret exposure)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the E01 story 1 architecture test).
- Out of scope: decrypting connection strings and pooling (R3 `ITargetConnectionFactory`); each pack's error numbers (pack stories); updating the `SchemaCurrent` condition on `schema-drift` (R5, R6); HTTP status mapping and response shaping (R5, R6); the insert write limit (story 2, validator V15).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-07 Read, Count, Cell values; INV-6 | AC7-1 … AC7-4 | Bounded read, count, type mapping | Unit (mocked driver) |
| REQ-07 Budget, Advisory timeout, Statement timeout; INV-7 | AC7-5, AC7-6, AC7-20 | `statement-timeout` on the fake clock; shrinking `CommandTimeout` | Unit (mocked driver) |
| REQ-07 Client gone | AC7-7 | `OperationCanceledException`; rollback | Unit (mocked driver) |
| REQ-07 Write, Key-bound write, Commit, Write failure, Rollback failure | AC7-8 … AC7-11, AC7-11b, AC7-14, AC7-22 | Transaction events per role; commit once or roll back | Unit (mocked driver) |
| REQ-07 Write limit, Limit payload, Upsert count; INV-9 | AC7-15, AC7-23 | 1,001 rolls back with `limit 1000`; 1,000 commits | Unit (mocked driver) |
| REQ-07 Statement classify, Database error | AC7-12, AC7-21, AC7-24 | Registry codes; `sqlState` | Unit |
| REQ-07 Open, Factory failure, Open classify, Dispose | AC7-13, AC7-19 | `connect-*` codes; dispose on every path | Unit (mocked driver) |
| REQ-07 Prepare | AC7-18 | Every `Bind`, then one `PrepareCommand`, then `Execute` | Unit |
| REQ-07 Misuse | AC7-17 | `ArgumentException` | Unit |
| REQ-07 No leak, Log record; INV-19 | AC7-16 | No sentinel; one record with seven fields | Log assertion |

Verify: Run the executor tests over the scripted ADO.NET doubles with no database: a read stops after Limit+1 rows, the fake clock gives `statement-timeout`, an update with `NonQuery(1001)` rolls back with `write-limit-exceeded` (`limit` 1000) while `NonQuery(1000)` commits, and no sentinel value appears in any log or error.

## References

- parent — [epic-gw-core-pipeline](../epic-gw-core-pipeline.md), section Requirements
- design — [13a Command executor](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#command-executor), [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams)
- design — [02 execution](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#execution), [05 n+1 fetch](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#n1-fetch), [10 error registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- sibling — [story 6](story-generate-write-sql.md) (statement roles), [story 5](story-generate-read-sql.md) (read goldens)

## Notes

- Decision: 2026-12-14 (Decision P1, [13 plan impact](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#plan-impact-decision-p1)). Moved here from the execute part of [R5 story 2](../../epic-gw-r5-query/tickets/story-read-through-graphql.md) and the transaction part of [R6 story 1](../../epic-gw-r6-mutations/tickets/story-graphql-create-update-delete.md).
- Decision: 2026-12-14 (validation finding "second spec"). The executor signature, the classification branches, the role table and the ADO.NET doubles moved to [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#command-executor).
- Decision: 2026-12-14 (Decision P5). One fixed write limit, `Limits.MaxWriteRows` = 1,000 (story 1): the executor rolls back an update, delete or upsert whose normalized count exceeds it (AC7-15); an insert is bounded by validator V15 before any SQL, so `RETURNING` and read-back results are bounded too. The connection policy has no write-cap member.
- Decision: 2026-12-14 (Decision P2, user confirmed). Raw ADO.NET, no Dapper; AD-22 revised.
- Decision: 2026-12-14 (source: 13 `IErrorMapper.Map` comment). An open failure at query time keeps the connect-phase code from `Errors.Map` (`connect-*`); whether R5 returns 502 for it is an R5 decision.
- Decision: 2026-12-14 (P1 consolidation). `CommandTimeout` is advisory and the budget token is authoritative (SAP SQL Anywhere); `GatewayException`, server-side cancellations and `MapOther` join the classification; returning rows of every `Main` are appended; upsert counts are normalized here; `sqlState` comes from `IErrorMapper.SqlStateOf`. R3 story 1 and R6 stories 1 and 2 rely on these rules.
- Decision: 2026-12-14 (Decision P4, user). The optional `ICompiledSqlInspector` hook is removed, because it served only the deferred SQL Safety plan.
- Resolved 2026-12-14: the registry in [10](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry) has `unique-violation`, `foreign-key-violation`, `not-null-violation` and `check-violation`; each pack's `MapExecution` maps its driver numbers to them.
- R&D (2026-12-14), ADO.NET, sources accessed 2026-12-14: `DbCommand.CommandTimeout` is in seconds and 0 means no limit (hence the floor of 1); SqlClient and Npgsql default to 30 s; `CancellationTokenSource(TimeSpan, TimeProvider)` exists from .NET 8; drivers report a cancelled command differently, so the executor classifies by token state first.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on unit tests with mocked drivers; a real-database check of timeouts and transactions is an opt-in test in each pack.
- Assumption: a read does not drain or cancel the reader after `FetchRows` rows, because the SQL limit already caps the server-side rows.
- Assumption: `FakeLogger` from `Microsoft.Extensions.Diagnostics.Testing` joins the test stack, on the same release train as `FakeTimeProvider`.
- Waits on 5 and 6 because: the cases run the story 5 read goldens and the story 6 write goldens with their statement roles.
- Risk: high — a missed rollback or timeout lets a write change more than 1,000 rows or hold a database connection past the budget.
- Extra check: mutation-test the rollback and the budget token: removing the write-limit rollback or the linked token must fail AC7-15 or AC7-5.
- Decision: 2026-12-14 (Decision Y17, architect R&D; PR review finding 5). A key-bound `Main` runs once per captured key, and only the rows of keys it mutated are returned, so a `ReselectByKey` update or delete response lists exactly the rows changed; more than 1,000 captured keys stop before any `Main` (AC7-11, AC7-11b, AC7-15; [13a read and write execution](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-and-write-execution)).
