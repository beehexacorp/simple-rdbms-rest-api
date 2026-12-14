---
id: 1
type: story
title: "Execute reads in the CommandExecutor"
parent: epic-gw-u6-read-and-page-postgresql-rows
covers: ["E06-REQ-01"]
okrs: []
invariants: ["INV-6", "INV-7", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: ["19.2", "21.4"]
refined: true
hitl: false
risk: medium
---

# Execute reads in the CommandExecutor

## Description

The executor runs a compiled read over raw ADO.NET inside one time budget, reads at most one extra row to know whether more rows exist, and turns every driver failure into a registry code without leaking values. Developers first see it work when **Run** fills the playground results table from PostgreSQL in story 22.6.

## Requirements

- **E06-REQ-01 — Budget:** WHEN a read starts, the executor shall give every statement one token linked to the request token and to `policy.TimeoutSeconds`.
- **E06-REQ-01 — Advisory timeout:** The executor shall set `CommandTimeout` to the remaining whole seconds of the budget, at least 1, as advice only.
- **E06-REQ-01 — Statement timeout:** IF the budget token is cancelled during a read statement, THEN the executor shall return `statement-timeout`.
- **E06-REQ-01 — Server timeout:** IF a read statement throws `OperationCanceledException` while neither token is cancelled, THEN the executor shall return `statement-timeout`.
- **E06-REQ-01 — Client gone:** IF the request token is cancelled during a read, THEN the executor shall rethrow `OperationCanceledException` and return no result.
- **E06-REQ-01 — Bounded read:** WHEN `QueryAsync` runs, the executor shall run `Main` without a transaction and call `Read` at most `FetchRows` times.
- **E06-REQ-01 — Has more:** WHEN `FetchRows` rows were read, the executor shall drop the extra row and set `HasMore` to true.
- **E06-REQ-01 — Count:** WHEN the command holds a `Count` statement, the executor shall run it after `Main` and return its value as `TotalCount`.
- **E06-REQ-01 — Bind:** The executor shall bind every parameter through `ITypeMapper.Bind` in list order.
- **E06-REQ-01 — Read cells:** The executor shall read every cell through `ITypeMapper.Read` with the statement's result column.
- **E06-REQ-01 — Prepare:** WHEN the last parameter of a statement is bound, the executor shall call `ITypeMapper.PrepareCommand` once before executing.
- **E06-REQ-01 — Statement classify:** IF a read statement, `Bind`, `PrepareCommand` or `Read` throws, THEN the executor shall classify it by the six statement branches of [13a classification](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#open-and-statement-classification).
- **E06-REQ-01 — Database error:** IF the pack maps a read failure to no code, THEN the executor shall return `database-error` with a fixed message and the `sqlState` when known.
- **E06-REQ-01 — No leak:** The executor shall keep parameter values, SQL text, connection strings and driver messages out of every read error and log record.
- **E06-REQ-01 — Log record:** WHEN a read call ends, the executor shall write one `gateway.command` record with exactly the seven fields of 13a.
- **E06-REQ-01 — Misuse:** IF `QueryAsync` receives a write command, THEN the executor shall throw `ArgumentException`.

## Acceptance criteria

Each case runs `CommandExecutor` with `FakeTargetConnectionFactory`, `FakeTimeProvider` (start 2026-12-14T00:00:00Z), a `FakeLogger<CommandExecutor>` and a handle with `ConnectionPolicy(50, 30, true, true)`. The commands are the story 21.4 read goldens G1, G3 and G15, loaded with `CompiledCommandJson.Read` (test-only use). The ADO.NET doubles are listed in [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams). The pack is a stub `IDialectPack` whose `Types` and `Errors` use the story 19.1 defaults unless stated. Opening the connection and its classification are story 19.2.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC1-1 | Happy | Golden G1 (`FetchRows 51`); script: 1,000 rows | `QueryAsync` | 51 `Read` calls, 50 rows, `HasMore = true`, reader and connection disposed. One `Execute` event with the G1 SQL, `CommandTimeout 30`, `SingleResult`, and parameters `$p0 … $p6` in order. No `Begin` event |
| AC1-2 | Edge | G1; scripts of 50 rows and of 0 rows | `QueryAsync` each | 50 rows, `HasMore = false`; 0 rows, `HasMore = false` |
| AC1-3 | Happy | G15 (with Count); count script `Scalar(1234)` | `QueryAsync` | Two `Execute` events, Main then Count; `TotalCount = 1234`. Without Count (G3): `TotalCount = null`, one event |
| AC1-4 | Edge (INV-6) | A command whose `ResultColumns` hold `total` as `BigDecimal` and a nullable `shipped_at`; the row is `(12345678901234567890.12345m, DBNull)` | `QueryAsync` | Values `"12345678901234567890.12345"` (invariant string) and `null`; a recording `ITypeMapper` saw one `Read` per cell and one `Bind` per parameter |
| AC1-5 | Exceptional (INV-7) | G1; script `BlockUntilCancelled`; policy timeout 30 s | `QueryAsync`, then `FakeTimeProvider.Advance(30 s)` | `statement-timeout` (504); the command saw its token cancelled; connection disposed; log `Outcome = statement-timeout` |
| AC1-6 | Edge (INV-7) | G15; Main script `AdvanceClock(12.4 s, Rows …)`; then a second run with `AdvanceClock(29.5 s, …)` | `QueryAsync` | The Count statement gets `CommandTimeout 18` (ceil of 17.6); in the second run, `1` |
| AC1-7 | Exceptional | G1; script `BlockUntilCancelled`; the request token is cancelled | `QueryAsync` | `OperationCanceledException` propagates; no `Begin` event; connection disposed; log `Outcome = cancelled` |
| AC1-8 | Exceptional | G1 throws `FakeDbException` with an `Errors.MapExecution` stub returning `schema-drift`; the same with the default mapper | `QueryAsync` each | `schema-drift` (409); `database-error` (502) |
| AC1-9 | Exceptional | G1 scripted `Throw(new OperationCanceledException())` with neither token cancelled | `QueryAsync` | `statement-timeout` (504) |
| AC1-10 | Exceptional | A `Bind` stub throwing `GatewayException(type-mismatch)`; a `Read` stub throwing `OverflowException`; G1 scripted `Throw(new InvalidOperationException("s3cret-value"))` with the default mapper and with a `MapOther` stub returning `unique-violation` | `QueryAsync` each | `type-mismatch`; `database-error`; `database-error`; `unique-violation`; no unhandled exception |
| AC1-11 | Contract | G1 scripted `Throw(new FakeDbException("bad 's3cret-value'", "42501", 1))` with the default mapper; the same with an `Errors.SqlStateOf` stub returning `"23000"` | `QueryAsync` each | `database-error` with message `The database reported an error.` and extension `sqlState = 42501`; then `sqlState = 23000` |
| AC1-12 | Contract (INV-19) | Every case above, with the sentinels `s3cret-value` in a parameter and in the driver message and `Password=` in the fake connection string | Inspect every log record and every `GatewayError` (message, target, extensions) | No sentinel and no SQL text appears; each call has exactly one `gateway.command` record with the 7 fields |
| AC1-13 | Contract | Write golden W1 (story 23.1 format, test-only JSON) passed to `QueryAsync` | Call | `ArgumentException` |
| AC1-14 | Contract | G1 with a recording `ITypeMapper` | `QueryAsync` | Event order per statement: every `Bind`, then one `PrepareCommand(command, statement)`, then `Execute` |

## Invariants & Boundaries

- Binding invariants: `INV-6` (native type binding through the pack's `ITypeMapper`; decimals beyond .NET range read as strings), `INV-7` (the 30 s command bound), `INV-19` (no secret exposure)
- Must not change: the open path, the open classification and the scripted ADO.NET doubles of story 19.2; any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: write execution, transactions and the write limit (story 23.2); decrypting connection strings and pooling (the U3 `ITargetConnectionFactory`); each pack's error numbers (the pack stories, PostgreSQL in story 23.3); updating the `SchemaCurrent` condition on `schema-drift` (stories 22.3 and 22.5); HTTP status mapping and response shaping (stories 22.3 and 22.5).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E06-REQ-01 Bounded read, Has more, Count, Bind, Read cells; INV-6 | AC1-1 … AC1-4 | Bounded read, count, type mapping | Unit (mocked driver) |
| E06-REQ-01 Budget, Advisory timeout, Statement timeout, Server timeout; INV-7 | AC1-5, AC1-6, AC1-9 | `statement-timeout` on the fake clock; shrinking `CommandTimeout` | Unit (mocked driver) |
| E06-REQ-01 Client gone | AC1-7 | `OperationCanceledException`; no result | Unit (mocked driver) |
| E06-REQ-01 Statement classify, Database error | AC1-8, AC1-10, AC1-11 | Registry codes; `sqlState` | Unit |
| E06-REQ-01 Prepare | AC1-14 | Every `Bind`, then one `PrepareCommand`, then `Execute` | Unit |
| E06-REQ-01 Misuse | AC1-13 | `ArgumentException` | Unit |
| E06-REQ-01 No leak, Log record; INV-19 | AC1-12 | No sentinel; one record with seven fields | Log assertion |
| E06-REQ-01 in the console | Playground on the analyzed PostgreSQL connection `sales-pg` (PostgreSQL pack, mocked Npgsql driver scripted with 5 matching rows), Dry run off, page size 2: Run; then the driver scripted to throw a `PostgresException` whose message holds `s3cret-value`, Run | The results table shows 2 rows and **Next page** is enabled (`Limit+1` read, `hasNextPage` true); then the errors panel shows `database-error` and its fixed message, with no `s3cret-value` | Console (Playwright), accepted through story 22.6 |

Verify: Run the executor read tests over the scripted ADO.NET doubles with no database: a read stops after `FetchRows` rows and sets `HasMore`, the fake clock gives `statement-timeout`, and no sentinel value appears in any log or error. Accepted in the console through story 22.6 (Developers run reads and page rows in the playground): on the PostgreSQL connection `sales-pg` (mocked Npgsql driver, 5 rows) with Dry run off and page size 2, **Run** shows 2 rows with **Next page** enabled, and a scripted driver failure shows `database-error` with no value.

## References

- parent — [epic-gw-u6-read-and-page-postgresql-rows](../epic-gw-u6-read-and-page-postgresql-rows.md), section Requirements
- design — [13a Command executor](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#command-executor), [13a read and write execution](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-and-write-execution), [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams)
- design — [02 execution](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#execution), [05 n+1 fetch](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#n1-fetch), [10 error registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- story — [story 19.2: Execute compiled commands in the CommandExecutor](../../epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md) (open, open classification, scripted ADO.NET doubles); [story 21.4: Generate read SQL in the base SqlGenerator](../../epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md) (read goldens)
- story — [story 23.2: Execute writes in the CommandExecutor](../../epic-gw-u7-write-postgresql-rows/tickets/story-execute-writes-in-the-commandexecutor.md) (write part); [story 22.6: Developers run reads and page rows in the playground](story-developers-run-reads-and-page-rows-in-the-playground.md) (console acceptance)

## Notes

- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U6). Split from old E03 story 7 (Execute compiled commands in the CommandExecutor): its open, classification and scripted-doubles part is story 19.2 (U3), this read part is U6 and its write part is story 23.2 (U7). The requirement lines and cases are the read lines and cases of the old story, renumbered; AC1-7 is the read form of the old client-gone case, which ran on a write.
- Decision: 2026-12-14 (Decision Z4). Built in U6; its unit and golden tests move it to review, and it is done when the console check of story 22.6 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (validation finding "second spec"). The executor signature, the classification branches and the ADO.NET doubles live in [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#command-executor).
- Decision: 2026-12-14 (Decision P2, user confirmed). Raw ADO.NET, no Dapper; AD-22 revised.
- Decision: 2026-12-14 (P1 consolidation). `CommandTimeout` is advisory and the budget token is authoritative; `GatewayException`, server-side cancellations and `MapOther` join the classification; `sqlState` comes from `IErrorMapper.SqlStateOf`.
- R&D (2026-12-14), ADO.NET, sources accessed 2026-12-14: `DbCommand.CommandTimeout` is in seconds and 0 means no limit (hence the floor of 1); SqlClient and Npgsql default to 30 s; `CancellationTokenSource(TimeSpan, TimeProvider)` exists from .NET 8; drivers report a cancelled command differently, so the executor classifies by token state first.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on unit tests with mocked drivers; a real-database check of timeouts is an opt-in test in the PostgreSQL pack (story 22.2).
- Assumption: a read does not drain or cancel the reader after `FetchRows` rows, because the SQL limit already caps the server-side rows.
- Assumption: `FakeLogger` from `Microsoft.Extensions.Diagnostics.Testing` joins the test stack, on the same release train as `FakeTimeProvider`.
- Waits on "19.2" because: the read path reuses its open, classification and scripted ADO.NET doubles. Waits on "21.4" because: the cases run the story 21.4 read goldens.
- Risk: medium — a missed timeout holds a target connection past the 30 s budget, and a missed extra-row check breaks `hasNextPage`.
- Extra check: mutation-test the budget token: removing the linked token must fail AC1-5.
