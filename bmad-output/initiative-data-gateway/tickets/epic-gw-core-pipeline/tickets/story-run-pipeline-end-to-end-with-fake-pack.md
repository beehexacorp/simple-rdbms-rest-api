---
id: 8
type: story
title: "Run GraphQL and OData end to end through a fake dialect pack"
parent: "epic-gw-core-pipeline"
covers: ["REQ-08"]
okrs: []
invariants: ["INV-1", "INV-3", "INV-4", "INV-15", "INV-19", "INV-26"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [2, 3, 4, 6, 7]
refined: true
hitl: false
risk: medium
---

# Run GraphQL and OData end to end through a fake dialect pack

## Description

One pipeline wires the core stages in a fixed order: translate, validate, resolve the pack, generate, then stop for a dry run or execute. A fake dialect pack runs the 03 and 04 example requests end to end with no database, and a shared golden harness lets every dialect pack add its golden cases by adding a folder and one test class.

## Requirements

- **REQ-08 — Pipeline:** WHEN `RunAsync` is called, the pipeline shall run the seven [13a pipeline steps](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#pipeline-steps) in order.
- **REQ-08 — First failure:** IF a step fails, THEN the pipeline shall return that failure unchanged and call no later step.
- **REQ-08 — From IR:** WHEN `RunIrAsync` is called with a QueryIR, the pipeline shall start at the validation step.
- **REQ-08 — Compiled only:** The pipeline shall pass the executor only commands that the base generator compiled from one validated QueryIR.
- **REQ-08 — Dry run:** WHEN a dry run is requested, the pipeline shall return the compiled command without calling the connection factory.
- **REQ-08 — Dry run output:** WHEN a dry run command is written out, the pipeline shall omit every parameter value.
- **REQ-08 — Fake pack:** The fake dialect pack shall declare all four parts and pick its fake syntax from `ServerInfo.ProductVersion`.
- **REQ-08 — Fake catalog:** The fake dialect pack shall return fixed connect results and the raw catalog behind the fixture snapshot.
- **REQ-08 — End to end:** WHEN an 03 or 04 example request runs through the fake pack, the pipeline shall return rows or affected counts.
- **REQ-08 — Same command:** WHEN equivalent GraphQL and OData requests run, the pipeline shall produce byte-identical `CompiledCommandJson`.
- **REQ-08 — Golden run:** WHEN `GoldenCaseRunner` runs a case, it shall dry-run the pipeline and compare the command with `expect` byte for byte.
- **REQ-08 — Golden guard:** WHEN `GoldenCaseRunner` runs a case, it shall apply `LiteralGuard` with the suite's `LiteralAllowance` to every statement.
- **REQ-08 — Golden failure:** IF a golden comparison fails, THEN the runner shall fail the test with a diff and write `<name>.actual.json` beside the golden.
- **REQ-08 — Reuse:** WHEN a pack adds a golden folder and one `GoldenSuite<TPack>` class, the harness shall run its cases unchanged.
- **REQ-08 — Sub-path:** WHEN a suite's `Folder` is a sub-path, the harness shall discover only the case files under that sub-path.
- **REQ-08 — Load case:** The harness shall expose `GoldenCase.Load(path)`, so a pack test can rerun a case with another server.
- **REQ-08 — Dependencies:** The architecture test shall fail when `Beehexa.Rdbms.Core` references a translator or pack project, or production code references `Beehexa.Rdbms.Testing`.

## Acceptance criteria

Each case runs `QueryPipeline` with the real core stages of stories 2 to 7 (steps in [13a pipeline steps](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#pipeline-steps)), the registry holding `FakeDialectPack`, the fixture snapshot, `FakeCursorCodec` (story 3), `FakeTargetConnectionFactory` (story 7) and the default policy, unless stated. Golden paths are relative to the golden root `gateway/tests/goldens/`, and case files follow the [13a case file format](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#golden-case-file).

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC8-1 | Happy | The 03 read example (AC3-1 request); the fake connection scripted with 3 rows for the expected SQL | `RunAsync` | `Read` outcome; command equals `goldens/fake/e2e/orders-shared.json`, whose Main SQL is `SELECT ⟦id⟧, ⟦status⟧, ⟦total⟧, ⟦created_at⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE (⟦status⟧ IN ($p0, $p1) AND (⟦total⟧ > $p2 OR ⟦customer_id⟧ IS NULL)) ORDER BY ⟦created_at⟧, ⟦id⟧ ‹LIMIT 3›`; 2 rows; `HasMore = true` |
| AC8-2 | Happy | The 04 example (AC4-1 request), same script | `RunAsync` | `CompiledCommandJson` byte-identical to AC8-1; same rows and `HasMore` |
| AC8-3 | Happy (INV-3) | The pairs `createOrders` / `POST orders`, `updateOrders` / `PATCH orders(7)`, `deleteOrders` / `DELETE orders(7)`, `upsertOrders` / `PUT orders(7)` (AC3-3 … AC3-5, AC4-3 … AC4-5), with returning rows scripted | `RunAsync` each | Each pair is byte-identical and equal to goldens W1, W3, W4, W5 (story 6); `Write` outcome with `AffectedRows 1`, one row, and one `Commit` event |
| AC8-4 | Happy | GraphQL `after: "tok-42"` (AC3-2) and OData `$skiptoken=tok-42` (AC4-2) | `RunAsync` each | Byte-identical commands containing the leading bound and seek of G1 (with `‹LIMIT 3›`) |
| AC8-5 | Happy (INV-15, INV-19) | AC8-1 … AC8-4 with `DryRun = true` | `RunAsync` each | `DryRun` outcome with the same command; the factory recorded zero calls; `CompiledCommandJson.Write(cmd, includeValues: false)` contains no value from the request |
| AC8-6 | Exceptional | A GraphQL syntax error; an insert with `AllowWrites = false`; a registry pack with `Parts = Connect`; an unknown dialect `db2`; a read with `MaxParameters = 2`; a read scripted `BlockUntilCancelled` with the clock advanced 30 s | `RunAsync` each | `syntax-error`; `writes-disabled`; `dialect-read-not-available`; `dialect-not-supported`; `too-many-parameters`; `statement-timeout`. Spies on the stages show that no later stage ran |
| AC8-7 | Happy | `orders-shared.json` IR from story 3 | `RunIrAsync(ir, …, dryRun: true)` | Command equal to AC8-1 |
| AC8-8 | Contract (INV-26) | Folder `goldens/fake/` holding the e2e cases above plus `queryir`, `graphql`, `odata` and `expectError` cases | `FakeGoldens : GoldenSuite<FakeDialectPack>` runs | Every case passes; discovery order is ordinal by path |
| AC8-9 | Contract | A second folder `goldens/fake-top/` and a class `FakeTopGoldens : GoldenSuite<FakeTopDialectPack>` (pack variant whose `SyntaxFor` returns `FakeTopSyntax`) | Run the tests | The new cases run with no change to `GoldenCaseRunner`, `GoldenSuite` or existing files |
| AC8-10 | Exceptional | A golden whose `expect` SQL differs by one character | Run | The test fails with a diff message; `<name>.actual.json` is written beside the golden; the golden is unchanged |
| AC8-11 | Contract (INV-1, INV-4) | Every golden under `goldens/fake*/`; a suite whose `Allowance` declares `ESCAPE '\'` with a case whose SQL contains it | Run | `LiteralGuard` passes; a case that injects a literal through a stub generator fails the guard; the declared clause passes only in the suite that declares it |
| AC8-13 | Contract | `GoldenCase.Load("fake/e2e/orders-shared.json")` rerun with `golden with { Server = fake-top server }` through `RunAsync`; a suite with `Folder = "fake/e2e"`; a case file in `goldens/fake/e2e/` whose `snapshot` is `fixtures/sales-snapshot.json` | Run each | The loaded case runs with the new server (`‹TOP 3›` form, compared with an inline expectation); the sub-path suite discovers only `fake/e2e/*.json`; the snapshot resolves from `gateway/tests/goldens/` |
| AC8-12 | Contract | Architecture test | Run | `Beehexa.Rdbms.Core` references no `Beehexa.Rdbms.GraphQL`, `Beehexa.Rdbms.OData` or `Beehexa.Rdbms.Dialects.*`; `Beehexa.Rdbms.Testing` is referenced only by test projects |

## Invariants & Boundaries

- Binding invariants: `INV-1` (golden literal guard), `INV-3` (only pipeline-compiled single-table SQL reaches the executor), `INV-4` (byte-identical goldens), `INV-15` (dry run with zero driver calls), `INV-19` (no value in a dry-run output), `INV-26` (the default test command runs every golden with no database)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the E01 story 1 architecture test).
- Out of scope: HTTP endpoints, the dry-run header, response shaping and status codes (R5, R6); a real pack's goldens (each pack's Read and Write SQL stories).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-08 Pipeline, End to end, Same command | AC8-1, AC8-2, AC8-4 | Same command for equivalent reads; rows and `HasMore` | Integration (no DB) |
| REQ-08 Compiled only, End to end; INV-3 | AC8-3 | Equal write commands; `AffectedRows 1`; one `Commit` | Integration (no DB) |
| REQ-08 Dry run, Dry run output; INV-15, INV-19 | AC8-5 | Zero factory calls; no request value in the output | Integration (no DB) |
| REQ-08 First failure | AC8-6 | First failing stage's code; later stages not called | Integration (no DB) |
| REQ-08 From IR | AC8-7 | Command equal to AC8-1 | Integration (no DB) |
| REQ-08 Fake pack, Fake catalog, Golden run, Reuse; INV-26 | AC8-8, AC8-9 | Every case passes; a new folder runs with no harness change | Golden test |
| REQ-08 Golden failure | AC8-10 | Diff message and `.actual.json`; golden unchanged | Unit |
| REQ-08 Golden guard; INV-1, INV-4 | AC8-11 | Literal guard and declared allowance | Golden assertion |
| REQ-08 Dependencies | AC8-12 | No forbidden reference | Architecture test |
| REQ-08 Sub-path, Load case | AC8-13 | Rerun with another server; sub-path discovery; snapshot from the golden root | Unit |

Verify: Run the pipeline and golden tests with the fake pack and no database: the 03 and 04 examples give byte-identical commands, a dry run makes zero factory calls, a failing stage stops the pipeline with its code, and every golden under `fake/` passes.

## References

- parent — [epic-gw-core-pipeline](../epic-gw-core-pipeline.md), section Requirements
- design — [13a Query pipeline and golden harness](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#query-pipeline-and-golden-harness)
- design — [13 testing at the seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), [03 dry run](../../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12)
- siblings — [story 3](story-translate-graphql-to-queryir.md), [story 4](story-translate-odata-to-queryir.md), [story 6](story-generate-write-sql.md), [story 7](story-execute-compiled-commands.md)

## Notes

- Decision: 2026-12-14 (Decision P1, [13 plan impact](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#plan-impact-decision-p1)). Moved here from the golden harness of former R4 story 1 and former R5 story 1; the fake dialect pack replaces their "test-double dialect".
- Decision: 2026-12-14 (validation finding "second spec"). The pipeline records, the seven steps, the fake pack, the golden case file format and the harness signatures moved to [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#query-pipeline-and-golden-harness).
- Decision: 2026-12-14 (one golden root, [13 testing at the seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams)). Every golden and the fixture snapshot live under `gateway/tests/goldens/`; a case's `snapshot` path is relative to it. [R4 story 2](../../epic-gw-r4-schema-and-monitoring/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) reuses the same fixture.
- Decision: 2026-12-14 (P1 consolidation). Public `GoldenCase.Load(path)` (SQL Server 2008 parity reruns), sub-path folders (MariaDB reuses `mysql/sql-read`) and `GoldenSuite.Allowance` for the pack's `LiteralAllowance`; AC8-11 and AC8-13 cover them.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on unit and golden tests with a fake dialect pack and mocked drivers; no database is involved, so no environment can block it.
- Assumption: the fake pack executes through the story 7 scripted ADO.NET doubles, not through the in-memory reference executor of [R5 story 3](../../epic-gw-r5-query/tickets/story-page-with-keyset-cursors.md), which stays R5's oracle for keyset correctness.
- Assumption: golden cases always run as a dry run, so a pack's goldens need no driver script; end-to-end execution is covered by AC8-1 … AC8-4 only.
- Assumption: `RunIrAsync` exists because R5 needs the GraphQL response shape as well as the IR, so R5 translates once and enters at validation.
- Assumption: a new test project `Beehexa.Rdbms.Pipeline.Tests` holds the cross-protocol tests, so the core test project keeps no reference to the translators; doc 09 lists it.
- Waits on 2, 3, 4, 6 and 7 because: the pipeline wires the real validator, both translators, the write generator and the executor (story 5 comes through 6).
- Risk: medium — the stages are proven by their own stories; a wiring mistake here is caught by the end-to-end and equivalence cases.
- Decision: 2026-12-14 (Decision Y16, architect; PR review finding 4). Pipeline step 5 passes the generator the `TableInfo` that step 2 validated (`snapshot.Table(ir.Table.Schema, ir.Table.Name)`), so the write shapes get the PK, column order and identity flags ([13a pipeline steps](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#pipeline-steps)).
