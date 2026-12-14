---
id: 2
type: story
title: "Open target connections and classify open failures"
parent: epic-gw-u3-connect-to-postgresql
covers: ["E03-REQ-02"]
okrs: []
invariants: ["INV-7", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [1]
refined: true
hitl: false
risk: medium
---

# Open target connections and classify open failures

## Description

The `CommandExecutor` opens a target connection from `ITargetConnectionFactory` under the 10 s connect timer and turns every open failure into one registry code without leaking the secret. The story also ships the scripted ADO.NET doubles that the connect endpoint (story 19.3) and the PostgreSQL pack (story 19.4) test against; it is built in U3 and accepted in the console through story 19.4.

## Requirements

- **E03-REQ-02 — Open:** WHEN a command starts, the executor shall open the connection from `ITargetConnectionFactory` under the 10 s connect timer and the request budget.
- **E03-REQ-02 — Factory failure:** IF the connection factory returns a failed `Result`, THEN the executor shall return that error unchanged without opening.
- **E03-REQ-02 — Client gone at open:** IF the request token is cancelled during the open, THEN the executor shall rethrow `OperationCanceledException` and return no result.
- **E03-REQ-02 — Driver open failure:** IF `OpenAsync` throws a `DbException`, THEN the executor shall return the `connect-*` code of the pack's `Errors.Map`.
- **E03-REQ-02 — Open timeout (INV-7):** IF `OpenAsync` throws `OperationCanceledException` while the request token is alive, THEN the executor shall return `connect-timeout`.
- **E03-REQ-02 — Other open error:** IF `OpenAsync` throws any other exception, THEN the executor shall return the pack's `MapOther` code, else `connect-driver-error`.
- **E03-REQ-02 — Dispose:** The executor shall dispose the connection on every open path, success or failure.
- **E03-REQ-02 — No leak (INV-19):** The executor shall keep connection strings and driver messages out of every open error and log record.
- **E03-REQ-02 — Test doubles:** The test-support library shall provide the scripted ADO.NET doubles listed in [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams).
- **E03-REQ-02 — Driver events:** The `FakeDbConnection` double shall record each `Open`, `Begin`, `Execute`, `Commit`, `Rollback` and `Dispose` as one `DriverEvent` in call order.
- **E03-REQ-02 — Scripted opens:** WHEN a test calls `FailOpen` or `BlockOpenUntilCancelled`, the `FakeDbConnection` double shall throw that exception or wait for its token on `OpenAsync`.
- **E03-REQ-02 — Scripted responses:** WHEN a scripted SQL text executes, the `FakeDbCommand` double shall return its scripted `FakeResponse` with no database.

## Acceptance criteria

Each case runs the executor's open step with `FakeTargetConnectionFactory`, `FakeTimeProvider` (start 2026-12-14T00:00:00Z), a `FakeLogger<CommandExecutor>` and a handle with `ConnectionPolicy(50, 30, true, true)`. The pack is a stub `IDialectPack` whose `Errors` use the story 19.1 defaults unless stated. The ADO.NET doubles are listed in [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams).

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC7-13 | Exceptional | `OpenAsync` throws `FakeDbException`, and `Errors.Map` returns `connect-auth-failed`; a factory returning `Result.Fail(credentials-unreadable)` | Open each | `connect-auth-failed`; `credentials-unreadable` with no `Open` event |
| AC7-19 | Exceptional | `FailOpen(new OperationCanceledException())` with the request token alive; `BlockOpenUntilCancelled()` and `FakeTimeProvider.Advance(10 s)`; `FailOpen(new InvalidOperationException())` with the default mapper and with a `MapOther` stub returning `connect-auth-failed`; `BlockOpenUntilCancelled()` with the request token cancelled | Open each | `connect-timeout`; `connect-timeout` with no `Execute` event; `connect-driver-error`; `connect-auth-failed`; `OperationCanceledException` propagates. The connection is disposed every time |
| AC7-25 | Happy | A factory whose `FakeDbConnection` opens normally | Open, then dispose the handle | Events `Open, Dispose` in that order; no `Execute`, `Begin` or `Commit` event |
| AC7-26 | Contract | A `FakeDbConnection` with `Script("SELECT 1", Scalar(1))`, `Script("SELECT 2", Throw(new FakeDbException("x", "42P01", 7)))` and `Script("SELECT 3", BlockUntilCancelled)` | Execute each through `FakeDbCommand` | `1`; the scripted `FakeDbException` with `SqlState 42P01`; a wait that ends with `OperationCanceledException` when its token is cancelled. Each run records one `Execute(sql, params, timeout, behavior)` event |
| AC7-16 | Contract (INV-19) | Every case above, with the sentinel `s3cret-value` in the driver message and `Password=s3cret-value` in the fake connection string | Inspect every log record and every `GatewayError` (message, target, extensions) | No sentinel appears |

## Invariants & Boundaries

- Binding invariants: `INV-7` (the 10 s connect bound), `INV-19` (no secret exposure)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: decrypting connection strings and pooling (`ITargetConnectionFactory`, connection stories 19.5 and 19.6); each pack's error numbers (story 19.4 for PostgreSQL, story 25.1 for Firebird); read execution (story 22.1); write execution (story 23.2).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-02 Open, Factory failure, Driver open failure, Dispose | AC7-13, AC7-25 | `connect-*` code from the pack; factory error passed through; dispose on every path | Unit (mocked driver) |
| E03-REQ-02 Client gone at open, Open timeout, Other open error; INV-7 | AC7-19 | `connect-timeout` on the fake clock; `connect-driver-error` or the `MapOther` code; `OperationCanceledException` | Unit (mocked driver) |
| E03-REQ-02 Test doubles, Driver events, Scripted opens, Scripted responses | AC7-19, AC7-25, AC7-26 | Scripted results and events in call order | Unit |
| E03-REQ-02 No leak; INV-19 | AC7-16 | No sentinel in any error or log | Log assertion |
| E03-REQ-02 Driver open failure (console) | In the Connect sheet, pick PostgreSQL, enter a wrong password and press **Connect** against the mocked Npgsql driver (`28P01`) | Step 1 shows ❌ `Failed` with `connect-auth-failed`, the safe message and **Retry test**; no password or driver message on the page | Console (Playwright), accepted through story 19.4 |

Verify: Run the open tests over the scripted ADO.NET doubles with no database: a factory failure passes through unchanged, a blocked open gives `connect-timeout` after 10 s on the fake clock, a driver exception gives the pack's `connect-*` code, and no sentinel appears in any log or error. Accepted in the console through story 19.4 (Developers test a PostgreSQL connection string from the Connect sheet): a wrong PostgreSQL password on the mocked Npgsql driver shows ❌ `connect-auth-failed` with **Retry test**.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md
- design — [13a Command executor](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#command-executor), section Open and statement classification (Open row); [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams)
- design — [01 connect endpoint contract](../../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract), [01 categorized connect failures](../../../../arch-data-gateway/detail-design/01-connections.md#categorized-connect-failures), [10 error registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- sibling — [story 19.1](story-define-neutral-contracts-and-registry.md) (pack contract, `ErrorCodes`), [story 19.4](story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) (console acceptance), [story 22.1](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-execute-reads-in-the-commandexecutor.md) (read execution), [story 23.2](../../epic-gw-u7-write-postgresql-rows/tickets/story-execute-writes-in-the-commandexecutor.md) (write execution)

## Notes

- Decision: 2026-12-14 (Decision P1, [13 plan impact](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#plan-impact-decision-p1)). The executor moved to the core from the execute part of old E06 story 2 and the transaction part of old E07 story 1.
- Decision: 2026-12-14 (Decisions Z3 and Z4; [spine delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices)). Old E03 story 7 was split in three. This story keeps part (a): the open step, its classification and the scripted ADO.NET doubles, because stories 19.3 and 19.4 need them before any generator exists. Read execution (request budget and advisory `CommandTimeout`, statement timeout, statement classification, `Limit+1` read, count, cell binding, prepare, `database-error`, the `gateway.command` log record, misuse) went to story 22.1 in U6. Write execution (transaction by statement role, key-bound writes, upsert count, the affected-row write limit and its payload, commit, rollback) went to story 23.2 in U7. The old cases AC7-1 to AC7-12, AC7-14, AC7-15, AC7-17, AC7-18 and AC7-20 to AC7-24 are their source.
- Decision: 2026-12-14 (Decision Z4). Built in U3; its unit tests move it to review, and it is done when the console check of story 19.4 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (validation finding "second spec"). The executor signature, the classification branches and the ADO.NET doubles are written in [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#command-executor).
- Decision: 2026-12-14 (Decision P2, user confirmed). Raw ADO.NET, no Dapper; AD-22 revised.
- Decision: 2026-12-14 (source: 13 `IErrorMapper.Map` comment). An open failure at query time keeps the connect-phase code from `Errors.Map` (`connect-*`); whether a data-plane endpoint answers 502 for it is decided in U6 (story 22.3).
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on unit tests with mocked drivers; a real-database check of the open is an opt-in claim of each pack.
- Assumption: the open step is an internal member of `CommandExecutor` (for example `OpenAsync(handle, budget, ct)`), tested directly until `QueryAsync` and `ExecuteAsync` arrive in stories 22.1 and 23.2; 13a defines only those two public members.
- Assumption: `FakeLogger` from `Microsoft.Extensions.Diagnostics.Testing` joins the test stack, on the same release train as `FakeTimeProvider`.
- Decision: 2026-12-14 (architect r16; sources: [01 connect endpoint contract](../../../../arch-data-gateway/detail-design/01-connections.md#connect-endpoint-contract), [01 pooling](../../../../arch-data-gateway/detail-design/01-connections.md#pooling), [13a Open row](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#open-and-statement-classification)). The connect endpoint (story 19.3) and retest (story 19.6) do not call this open step. This step opens a stored connection through `ITargetConnectionFactory` for a data-plane command, with no retry, no `DetectAsync` and no `Complete`; `/connect` opens a raw string that has no connection id, and both `/connect` and retest add `DetectAsync` (30 s budget), the one retry after `ClearPool` and the `gateway.connect` log record of the 01 contract. All three apply the same four-branch open classification order (request cancelled → rethrow; `DbException` → `Errors.Map`; `OperationCanceledException` with the request alive → `connect-timeout`; other → `MapOther`, else `connect-driver-error`), which 01 now cites from 13a; builders may share one classification helper, and each story's own acceptance cases stay the check.
- Risk: medium — a wrong open classification sends developers to the wrong fix, and a missed dispose leaks a target connection.
- Extra check: mutation-test the open branches: removing the 10 s connect timer or the dispose must fail AC7-19.
