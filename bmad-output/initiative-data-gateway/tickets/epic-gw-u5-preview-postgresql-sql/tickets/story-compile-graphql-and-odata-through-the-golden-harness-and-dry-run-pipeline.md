---
id: 5
type: story
title: "Compile GraphQL and OData requests through the golden harness and the dry-run pipeline"
parent: epic-gw-u5-preview-postgresql-sql
covers: ["E05-REQ-06"]
okrs: []
invariants: ["INV-1", "INV-4", "INV-15", "INV-19", "INV-26"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1, 2, 3, 4]
refined: true
hitl: false
risk: medium
---

# Compile GraphQL and OData requests through the golden harness and the dry-run pipeline

## Description

One pipeline wires the core stages in a fixed order: translate, validate, resolve the pack, generate, then stop for a dry run with no database call. A shared golden harness dry-runs every golden case, so each dialect pack adds its golden cases by adding a folder and one test class; the fake dialect pack is the harness's unit-test seam.

## Requirements

- **E05-REQ-06 — Pipeline:** WHEN `RunAsync` is called, the pipeline shall run the seven [13a pipeline steps](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#pipeline-steps) in order.
- **E05-REQ-06 — First failure:** IF a step fails, THEN the pipeline shall return that failure unchanged and call no later step.
- **E05-REQ-06 — From IR:** WHEN `RunIrAsync` is called with a QueryIR, the pipeline shall start at the validation step.
- **E05-REQ-06 — Dry run:** WHEN a dry run is requested, the pipeline shall return the compiled command without calling the connection factory.
- **E05-REQ-06 — Dry run output:** WHEN a dry run command is written out, the pipeline shall omit every parameter value.
- **E05-REQ-06 — Same command:** WHEN equivalent GraphQL and OData reads are dry-run, the pipeline shall produce byte-identical `CompiledCommandJson`.
- **E05-REQ-06 — Fake pack:** The fake dialect pack shall declare all four parts and pick its fake syntax from `ServerInfo.ProductVersion`.
- **E05-REQ-06 — Fake catalog:** The fake dialect pack shall return fixed connect results and the raw catalog behind the fixture snapshot.
- **E05-REQ-06 — Golden run:** WHEN `GoldenCaseRunner` runs a case, it shall dry-run the pipeline and compare the command with `expect` byte for byte.
- **E05-REQ-06 — Golden guard:** WHEN `GoldenCaseRunner` runs a case, it shall apply `LiteralGuard` with the suite's `LiteralAllowance` to every statement.
- **E05-REQ-06 — Golden failure:** IF a golden comparison fails, THEN the runner shall fail the test with a diff and write `<name>.actual.json` beside the golden.
- **E05-REQ-06 — Reuse:** WHEN a pack adds a golden folder and one `GoldenSuite<TPack>` class, the harness shall run its cases unchanged.
- **E05-REQ-06 — Sub-path:** WHEN a suite's `Folder` is a sub-path, the harness shall discover only the case files under that sub-path.
- **E05-REQ-06 — Load case:** The harness shall expose `GoldenCase.Load(path)`, so a pack test can rerun a case with another server.
- **E05-REQ-06 — Dependencies:** The architecture test shall fail when `Beehexa.Rdbms.Core` references a translator or pack project, or production code references `Beehexa.Rdbms.Testing`.

## Acceptance criteria

Each case runs `QueryPipeline` as a dry run with the real core stages of stories 21.1 to 21.4 (steps in [13a pipeline steps](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#pipeline-steps)), the registry holding `FakeDialectPack`, the fixture snapshot, `FakeCursorCodec` (story 21.2), `FakeTargetConnectionFactory` as a call recorder (story 19.2) and the default policy, unless stated. Golden paths are relative to the golden root `gateway/tests/goldens/`, and case files follow the [13a case file format](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#golden-case-file).

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC8-1 | Happy (INV-15) | The 03 read example (AC3-1 request), `DryRun = true` | `RunAsync` | `DryRun` outcome; command equals `goldens/fake/e2e/orders-shared.json`, whose Main SQL is `SELECT ⟦id⟧, ⟦status⟧, ⟦total⟧, ⟦created_at⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE (⟦status⟧ IN ($p0, $p1) AND (⟦total⟧ > $p2 OR ⟦customer_id⟧ IS NULL)) ORDER BY ⟦created_at⟧, ⟦id⟧ ‹LIMIT 3›`; the factory recorded zero calls |
| AC8-2 | Happy | The 04 example (AC4-1 request), `DryRun = true` | `RunAsync` | `CompiledCommandJson` byte-identical to AC8-1; zero factory calls |
| AC8-4 | Happy | GraphQL `after: "tok-42"` (AC3-2) and OData `$skiptoken=tok-42` (AC4-2), `DryRun = true` | `RunAsync` each | Byte-identical commands containing the leading bound and seek of G1 (with `‹LIMIT 3›`) |
| AC8-5 | Contract (INV-15, INV-19) | The AC8-1, AC8-2 and AC8-4 outcomes | `CompiledCommandJson.Write(cmd, includeValues: false)` | Holds the SQL, parameter names and types; contains no value from the request (`open`, `hold`, `100`, `42`); the factory recorded zero calls across all runs |
| AC8-6 | Exceptional | A GraphQL syntax error; a read with `first: 1001`; a registry pack with `Parts = Connect`; an unknown dialect `db2`; a read with `MaxParameters = 2` | `RunAsync` each, `DryRun = true` | `syntax-error`; `page-size-exceeded`; `dialect-read-not-available`; `dialect-not-supported`; `too-many-parameters`. Spies on the stages show that no later stage ran |
| AC8-7 | Happy | `orders-shared.json` IR from story 21.2 | `RunIrAsync(ir, …, dryRun: true)` | Command equal to AC8-1 |
| AC8-8 | Contract (INV-26) | Folder `goldens/fake/` holding the dry-run cases above plus `queryir`, `graphql`, `odata` and `expectError` cases | `FakeGoldens : GoldenSuite<FakeDialectPack>` runs | Every case passes; discovery order is ordinal by path |
| AC8-9 | Contract | A second folder `goldens/fake-top/` and a class `FakeTopGoldens : GoldenSuite<FakeTopDialectPack>` (pack variant whose `SyntaxFor` returns `FakeTopSyntax`) | Run the tests | The new cases run with no change to `GoldenCaseRunner`, `GoldenSuite` or existing files |
| AC8-10 | Exceptional | A golden whose `expect` SQL differs by one character | Run | The test fails with a diff message; `<name>.actual.json` is written beside the golden; the golden is unchanged |
| AC8-11 | Contract (INV-1, INV-4) | Every golden under `goldens/fake*/`; a suite whose `Allowance` declares `ESCAPE '\'` with a case whose SQL contains it | Run | `LiteralGuard` passes; a case that injects a literal through a stub generator fails the guard; the declared clause passes only in the suite that declares it |
| AC8-13 | Contract | `GoldenCase.Load("fake/e2e/orders-shared.json")` rerun with `golden with { Server = fake-top server }` through `RunAsync` as a dry run; a suite with `Folder = "fake/e2e"`; a case file in `goldens/fake/e2e/` whose `snapshot` is `fixtures/sales-snapshot.json` | Run each | The loaded case runs with the new server (`‹TOP 3›` form, compared with an inline expectation); the sub-path suite discovers only `fake/e2e/*.json`; the snapshot resolves from `gateway/tests/goldens/` |
| AC8-12 | Contract | Architecture test | Run | `Beehexa.Rdbms.Core` references no `Beehexa.Rdbms.GraphQL`, `Beehexa.Rdbms.OData` or `Beehexa.Rdbms.Dialects.*`; `Beehexa.Rdbms.Testing` is referenced only by test projects |

## Invariants & Boundaries

- Binding invariants: `INV-1` (golden literal guard), `INV-4` (byte-identical goldens), `INV-15` (dry run with zero driver calls), `INV-19` (no value in a dry-run output), `INV-26` (the default test command runs every golden with no database)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: the end-to-end read execution (story 22.3) and write execution (story 23.4) on the PostgreSQL pack; HTTP endpoints, the dry-run header, response shaping and status codes (stories 21.6, 22.3, 22.5, 23.4 and 23.5); a real pack's goldens (PostgreSQL story 21.7, Firebird stories 25.3 and 25.4).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E05-REQ-06 Pipeline, Dry run, Same command; INV-15 | AC8-1, AC8-2, AC8-4 | Same command for equivalent reads; zero factory calls | Integration (no DB) |
| E05-REQ-06 Dry run output; INV-15, INV-19 | AC8-5 | No request value in the output | Integration (no DB) |
| E05-REQ-06 First failure | AC8-6 | First failing stage's code; later stages not called | Integration (no DB) |
| E05-REQ-06 From IR | AC8-7 | Command equal to AC8-1 | Integration (no DB) |
| E05-REQ-06 Fake pack, Fake catalog, Golden run, Reuse; INV-26 | AC8-8, AC8-9 | Every case passes; a new folder runs with no harness change | Golden test |
| E05-REQ-06 Golden failure | AC8-10 | Diff message and `.actual.json`; golden unchanged | Unit |
| E05-REQ-06 Golden guard; INV-1, INV-4 | AC8-11 | Literal guard and declared allowance | Golden assertion |
| E05-REQ-06 Dependencies | AC8-12 | No forbidden reference | Architecture test |
| E05-REQ-06 Sub-path, Load case | AC8-13 | Rerun with another server; sub-path discovery; snapshot from the golden root | Unit |
| E05-REQ-06 Dry run, Dry run output, Same command; INV-15, INV-19 (console) | On the Playground of the analyzed PostgreSQL connection `sales-pg` (mocked Npgsql driver, no database), Dry run on, page size 2, `X-Cursor-Columns: created_at,id`: Run the 03 read example on the GraphQL tab, then the 04 example path on the OData tab | Both SQL previews show the same PostgreSQL SQL with the parameter table `@p0` String `varchar(20)`, `@p1` String `varchar(20)`, `@p2` Decimal `decimal(12,2)`; neither preview contains `open`, `hold` or `100`; the driver spy records zero calls | Console (Playwright), accepted through story 21.8 |

Verify: Run the pipeline and golden tests with the fake pack and no database: the 03 and 04 examples dry-run to byte-identical commands with zero factory calls, a failing stage stops the pipeline with its code, and every golden under `fake/` passes. Accepted in the console through story 21.8 (Developers preview a GraphQL read's PostgreSQL SQL in the playground): on `sales-pg` with Dry run on, the GraphQL 03 example and the OData 04 path preview the same PostgreSQL SQL and parameter table, with no value shown and zero driver calls.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md
- design — [13a Query pipeline and golden harness](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#query-pipeline-and-golden-harness)
- design — [13 testing at the seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), [03 dry run](../../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12)
- siblings — [story 21.1](story-validate-queryir.md), [story 21.2](story-translate-graphql-to-queryir.md), [story 21.3](story-translate-odata-to-queryir.md), [story 21.4](story-generate-read-sql.md)
- story — [story 21.8](story-developers-preview-a-graphql-reads-postgresql-sql-in-the-playground.md) (console acceptance)

## Notes

- Decision: 2026-12-14 (Decision Z4; [spine Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), U5, U6 and U7). Split of old core story 8 (old E03 story 8). This part keeps the golden harness and the dry-run pipeline. "End-to-end harness passes on a fake dialect pack" is no longer an acceptance; the fake-pack goldens stay unit tests.
- Decision: 2026-12-14 (Decision Z4, split). The end-to-end read and write execution lines and rows of old core story 8 moved out: the `End to end` and `Compiled only` (INV-3) lines, the executed reads of AC8-1, AC8-2 and AC8-4 and the `statement-timeout` case of AC8-6 go to [story 22.3](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-graphql.md); the write pairs of AC8-3 go to [story 23.4](../../epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md). Both run on the PostgreSQL pack; id AC8-3 is not reused here.
- Decision: 2026-12-14 (Decision Z4). Built in U5; its unit and golden tests move it to review, and it is done when the console check of story 21.8 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (Decision P1, [13 plan impact](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#plan-impact-decision-p1)). Moved here from the golden harness of former R4 story 1 and former R5 story 1; the fake dialect pack replaces their "test-double dialect".
- Decision: 2026-12-14 (validation finding "second spec"). The pipeline records, the seven steps, the fake pack, the golden case file format and the harness signatures moved to [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#query-pipeline-and-golden-harness).
- Decision: 2026-12-14 (one golden root, [13 testing at the seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams)). Every golden and the fixture snapshot live under `gateway/tests/goldens/`; a case's `snapshot` path is relative to it. [Story 21.6](story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) reuses the same fixture.
- Decision: 2026-12-14 (P1 consolidation). Public `GoldenCase.Load(path)`, sub-path folders and `GoldenSuite.Allowance` for the pack's `LiteralAllowance`; AC8-11 and AC8-13 cover them. The SQL Server 2008 parity reruns and the MariaDB reuse of `mysql/sql-read` that motivated them are roadmap (Decision Z3); the harness features stay as contract.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on unit and golden tests with a fake dialect pack; no database is involved, so no environment can block it.
- Decision: 2026-12-14 (Decision Y16, architect; PR review finding 4). Pipeline step 5 passes the generator the `TableInfo` that step 2 validated (`snapshot.Table(ir.Table.Schema, ir.Table.Name)`) ([13a pipeline steps](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#pipeline-steps)).
- Assumption: golden cases always run as a dry run, so a pack's goldens need no driver script; end-to-end execution is covered by stories 22.3 and 23.4.
- Assumption: `RunIrAsync` exists because story 22.3 needs the GraphQL response shape as well as the IR, so it translates once and enters at validation.
- Assumption: a new test project `Beehexa.Rdbms.Pipeline.Tests` holds the cross-protocol tests, so the core test project keeps no reference to the translators; doc 09 lists it.
- Waits on 1, 2, 3 and 4 (stories 21.1–21.4) because: the pipeline wires the real validator, both translators and the read generator.
- Risk: medium — the stages are proven by their own stories; a wiring mistake here is caught by the equivalence and dry-run cases.
