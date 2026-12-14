---
id: 4
type: story
title: "Generate read SQL in the base SqlGenerator"
parent: epic-gw-u5-preview-postgresql-sql
covers: ["E05-REQ-04", "E05-REQ-05"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-4"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: ["19.1", 1]
refined: true
hitl: false
risk: high
---

# Generate read SQL in the base SqlGenerator

## Description

The base generator turns a validated `Select` QueryIR into one `Main` statement and an optional `Count` statement for every dialect. It writes the keyset seek, the NULL-aware order and the `Limit+1` fetch, and it asks the pack only for quoting, markers, the limit clause, NULL ordering, the LIKE escape and three optional hooks. A fake syntax writes marker text, so every golden shows which fragment came from the pack.

## Requirements

- **E05-REQ-04 — Skeleton:** The generator shall render `Main` and its projection, table and conditions as the [13a read rendering](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-statement-rendering) table states.
- **E05-REQ-04 — Order columns:** The generator shall append each `OrderBy` column missing from `Select` to the projection and to `ResultColumns`.
- **E05-REQ-04 — Filter:** The generator shall render each filter node with the operator text of the 13a table, wrapping every `And` and `Or` in parentheses.
- **E05-REQ-04 — LIKE value:** WHEN a `Like` node renders, the generator shall escape the pack's special characters and add the wildcards of its match mode.
- **E05-REQ-04 — LIKE clause:** WHEN the pack's `EscapeClause` is empty, the generator shall write nothing after the LIKE parameter.
- **E05-REQ-04 — StartsWith hook:** WHEN the pack's `StartsWith` hook returns text, the generator shall use that text and the raw user value.
- **E05-REQ-04 — LIKE length:** IF a LIKE value exceeds `caps.MaxLikePatternBytes` in UTF-8, THEN `Generate` shall return `query-too-complex` with the column as target.
- **E05-REQ-04 — Seek:** WHEN the IR carries a cursor position, the generator shall render the OR-expanded seek of [05](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#or-expanded-predicate-dab-algorithm).
- **E05-REQ-04 — NULL seek:** The generator shall take each seek condition on a nullable column from the [05 NULL handling](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#null-handling) table.
- **E05-REQ-04 — Empty seek:** WHEN the NULL table omits every seek branch, the generator shall render the seek as `1 = 0`.
- **E05-REQ-04 — Leading bound:** WHEN two or more order columns seek, the generator shall prefix the [05 leading bound](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#leading-bound) only where 05 allows it.
- **E05-REQ-04 — Row value:** WHEN `caps.SeekStyle` is `RowValue` and every order column is NOT NULL with one direction, the generator shall render the row-value seek.
- **E05-REQ-04 — Nulls order:** WHEN a nullable order column's pack `NullsOrdering` returns null, the generator shall render the `CASE WHEN col IS NULL` sort key.
- **E05-REQ-04 — Fetch rows:** The generator shall write `min(Limit, TotalCap ?? Limit) + 1` through `ISqlSyntax.LimitClause` and never generate an offset.
- **E05-REQ-04 — Count:** WHEN `IncludeTotalCount` is set, the generator shall add a `Count` statement with the filter only, its own parameters and `CountExpression`.
- **E05-REQ-04 — Parameters:** The generator shall bind every value as a `SqlParameterValue`, one per occurrence, numbered from 0 per statement.
- **E05-REQ-04 — Native type:** The generator shall set each parameter's native type from the column's `NativeColumnType` in the snapshot.
- **E05-REQ-04 — Parameter limit:** IF a statement holds more parameters than `caps.MaxParameters`, THEN `Generate` shall return `too-many-parameters`.
- **E05-REQ-04 — Deterministic:** WHEN the same IR, syntax and capabilities are generated twice, the generator shall return byte-identical `CompiledCommandJson` and `StatementHash`.
- **E05-REQ-05 (OKR-2) — Seek goldens:** The seek goldens G1 and G4–G10 shall pass with the fake syntax and with no database.

## Acceptance criteria

Every case generates from QueryIR built with `QueryIrBuilder` (story 21.1) over the fixture snapshot, with `FakeSqlSyntax` and `new Capabilities()` (OR-expanded, `MaxParameters` 2100) unless the row says otherwise. Expected output is the canonical `CompiledCommandJson` in `core/sql-read/<id>.json` under the [golden root](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams); the case file format is in [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#golden-case-file). Values are written in golden form: `"100"` is Decimal, `T` is `"2026-12-01T00:00:00.0000000+00:00"` and `S` is `"2026-12-02T08:00:00.0000000+00:00"`.

| ID | Type | Given (IR) | Then: exact `Main` SQL / parameters |
|---|---|---|---|
| G1 | Happy | The shared `orders` input of [02](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#generated-sql-examples): Select `id,status,total,created_at`, filter `status in (open,hold) and (total > 100 or customer_id is null)`, order `created_at, id` ASC, after `(T, 42)`, Limit 50 | `SELECT ⟦id⟧, ⟦status⟧, ⟦total⟧, ⟦created_at⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE (⟦status⟧ IN ($p0, $p1) AND (⟦total⟧ > $p2 OR ⟦customer_id⟧ IS NULL)) AND ⟦created_at⟧ >= $p3 AND (⟦created_at⟧ > $p4 OR (⟦created_at⟧ = $p5 AND ⟦id⟧ > $p6)) ORDER BY ⟦created_at⟧, ⟦id⟧ ‹LIMIT 51›` / `$p0` String varchar(20) `"open"`, `$p1` `"hold"`, `$p2` Decimal decimal(12,2) `"100"`, `$p3`–`$p5` DateTimeOffset timestamptz `T`, `$p6` Int64 int8 `42`; `fetchRows 51` |
| G2 | Happy | The 03/04 example IR (`orders-shared.json`: same filter, no after, Limit 2) with `FakeTopSyntax` | `SELECT ‹TOP 3› ⟦id⟧, ⟦status⟧, ⟦total⟧, ⟦created_at⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE (⟦status⟧ IN ($p0, $p1) AND (⟦total⟧ > $p2 OR ⟦customer_id⟧ IS NULL)) ORDER BY ⟦created_at⟧, ⟦id⟧` / `$p0`–`$p2` as G1; `fetchRows 3` |
| G3 | Edge | Select `id,status`, no filter, default order, no after, Limit 50 | `SELECT ⟦id⟧, ⟦status⟧ FROM ⟦sales⟧.⟦orders⟧ ORDER BY ⟦id⟧ ‹LIMIT 51›` / none |
| G4 | Edge | G3 with after `(41)` | `SELECT ⟦id⟧, ⟦status⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE ⟦id⟧ > $p0 ORDER BY ⟦id⟧ ‹LIMIT 51›` / `$p0` Int64 `41` |
| G5 | Edge | Select `id,created_at`, order `created_at DESC, id ASC`, after `(T, 42)`, Limit 50; run with `SeekStyle.OrExpanded` and with `SeekStyle.RowValue` | Both: `SELECT ⟦id⟧, ⟦created_at⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE ⟦created_at⟧ <= $p0 AND (⟦created_at⟧ < $p1 OR (⟦created_at⟧ = $p2 AND ⟦id⟧ > $p3)) ORDER BY ⟦created_at⟧ DESC, ⟦id⟧ ‹LIMIT 51›` / `T,T,T,42` (mixed directions fall back) |
| G6 | Happy | Select `id,created_at`, order `created_at, id` ASC, after `(T, 42)`, `SeekStyle.RowValue` | `SELECT ⟦id⟧, ⟦created_at⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE (⟦created_at⟧, ⟦id⟧) > ($p0, $p1) ORDER BY ⟦created_at⟧, ⟦id⟧ ‹LIMIT 51›` / `T, 42` |
| G7 | Edge | Select `id,total`, order `shipped_at ASC, total DESC, id ASC` (`shipped_at` nullable), after `(S, 120.00, 41)`, Limit 10 | `SELECT ⟦id⟧, ⟦total⟧, ⟦shipped_at⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE ((⟦shipped_at⟧ > $p0 OR ⟦shipped_at⟧ IS NULL) OR (⟦shipped_at⟧ = $p1 AND ⟦total⟧ < $p2) OR (⟦shipped_at⟧ = $p3 AND ⟦total⟧ = $p4 AND ⟦id⟧ > $p5)) ORDER BY ⟦shipped_at⟧ ‹NULLS LAST›, ⟦total⟧ DESC, ⟦id⟧ ‹LIMIT 11›` / `S, S, "120", S, "120", 41` |
| G8 | Edge | G7 with after `(NULL, 120.00, 41)` | `SELECT ⟦id⟧, ⟦total⟧, ⟦shipped_at⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE ((⟦shipped_at⟧ IS NULL AND ⟦total⟧ < $p0) OR (⟦shipped_at⟧ IS NULL AND ⟦total⟧ = $p1 AND ⟦id⟧ > $p2)) ORDER BY ⟦shipped_at⟧ ‹NULLS LAST›, ⟦total⟧ DESC, ⟦id⟧ ‹LIMIT 11›` / `"120", "120", 41` |
| G9 | Edge | `FakeCaseNullsSyntax`; Select `id,customer_id`, order `customer_id DESC, id ASC` (`customer_id` nullable), after `(7, 41)`, Limit 10 | `SELECT ⟦id⟧, ⟦customer_id⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE ⟦customer_id⟧ <= $p0 AND (⟦customer_id⟧ < $p1 OR (⟦customer_id⟧ = $p2 AND ⟦id⟧ > $p3)) ORDER BY CASE WHEN ⟦customer_id⟧ IS NULL THEN 1 ELSE 0 END DESC, ⟦customer_id⟧ DESC, ⟦id⟧ ‹LIMIT 11›` / `7, 7, 7, 41` |
| G10 | Edge | G9 with after `(NULL, 41)` | `SELECT ⟦id⟧, ⟦customer_id⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE (⟦customer_id⟧ IS NOT NULL OR (⟦customer_id⟧ IS NULL AND ⟦id⟧ > $p0)) ORDER BY CASE WHEN ⟦customer_id⟧ IS NULL THEN 1 ELSE 0 END DESC, ⟦customer_id⟧ DESC, ⟦id⟧ ‹LIMIT 11›` / `41` |
| G11 | Edge | Select `id`, filter `Like(status, Contains, "50%_off\x")` | `SELECT ⟦id⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE ⟦status⟧ LIKE $p0 ‹ESCAPE› ORDER BY ⟦id⟧ ‹LIMIT 51›` / `$p0` = `%50\%\_off\\x%` |
| G12 | Edge | Select `id`, filter `And[Like(status, EndsWith, "[x]"), Like(status, StartsWith, "o", Negate)]` | `… WHERE (⟦status⟧ LIKE $p0 ‹ESCAPE› AND ⟦status⟧ NOT LIKE $p1 ‹ESCAPE›) …` / `%[x]` (brackets untouched under the fake set), `o%` |
| G13 | Happy | Select `id`, filter `Or[total = 1, total <> 2, total < 3, total <= 4, total >= 5, Not(In(status,[a], Negate)), IsNull(shipped_at, Negate)]` | `… WHERE (⟦total⟧ = $p0 OR ⟦total⟧ <> $p1 OR ⟦total⟧ < $p2 OR ⟦total⟧ <= $p3 OR ⟦total⟧ >= $p4 OR NOT (⟦status⟧ NOT IN ($p5)) OR ⟦shipped_at⟧ IS NOT NULL) …` / `"1","2","3","4","5","a"` |
| G14 | Edge | Select `id`, Limit 50, `TotalCap 5` | `… ORDER BY ⟦id⟧ ‹LIMIT 6›`; `fetchRows 6` |
| G15 | Happy | Select `id`, filter `status = open`, `IncludeTotalCount` | Main `SELECT ⟦id⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE ⟦status⟧ = $p0 ORDER BY ⟦id⟧ ‹LIMIT 51›`; then Count `SELECT COUNT(*) FROM ⟦sales⟧.⟦orders⟧ WHERE ⟦status⟧ = $p0`, each with `$p0 "open"` |
| G16 | Contract | G4 with `FakePositionalSyntax` | `… WHERE ⟦id⟧ > ? …`; parameter `Name "p0"` |
| G17 | Edge | `FakeHooksSyntax`; G11's filter | `SELECT ⟦id⟧ FROM ⟦sales⟧.⟦orders⟧ WHERE ⟦status⟧ LIKE $p0 ORDER BY ⟦id⟧ ‹LIMIT 51›` (nothing after `$p0`: empty `EscapeClause`) / `%50\%\_off\\x%` |
| G18 | Edge | `FakeHooksSyntax`; G12's filter | `… WHERE (⟦status⟧ LIKE $p0 AND ‹NOT STARTS ⟦status⟧ WITH $p1›) …` / `%[x]`, `o` (raw text, no wildcard) |
| G19 | Edge | `FakeHooksSyntax`; a test table `sales.big_orders` (PK `id` Int64, `amount` BigDecimal `numeric(38,4)`); Select `id,amount`, filter `id > 0`, `IncludeTotalCount` | Main `SELECT ⟦id⟧, ‹CAST ⟦amount⟧› FROM ⟦sales⟧.⟦big_orders⟧ WHERE ⟦id⟧ > $p0 ORDER BY ⟦id⟧ ‹LIMIT 51›`; Count `SELECT ‹COUNT› FROM ⟦sales⟧.⟦big_orders⟧ WHERE ⟦id⟧ > $p0`; `ResultColumns` `[id, amount]` / `$p0` Int64 `0` |
| AC5-17 | Exceptional | G1 with `caps.MaxParameters = 6`; then with 7 | `too-many-parameters`; success |
| AC5-20 | Exceptional | G11 with `caps.MaxLikePatternBytes = 12` (escaped value `%50\%\_off\\x%` is 15 bytes); then with 15 | `query-too-complex` (Target `status`); success |
| AC5-18 | Contract (INV-4) | G1 generated twice, with two generator instances | Byte-identical JSON; equal `StatementHash` = lower-case hex `SHA256(UTF8(G1 SQL))` |
| AC5-19 | Contract (INV-1) | `LiteralGuard.Assert(command, allowance)` over every golden G1–G19; then a stub generator that writes `'x'` into the SQL; then a pack allowance (`EscapeClause = "ESCAPE '\\'"`, allowed type text `decimal(18,2)`) with SQL containing those texts | No parameter value occurs in the SQL text; after removing the allowance's declared texts, the SQL contains no `'` and the only digits outside identifiers and markers are the limit and `THEN 1 ELSE 0`; the stub fails the guard; the allowed texts pass |

## Invariants & Boundaries

- Binding invariants: `INV-1` (parameter values; the fetch row count is the only literal), `INV-4` (deterministic SQL)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: any dialect's quoting, markers, limit text, NULL clause or escape text (dialect pack Read SQL stories: PostgreSQL story 21.7, Firebird story 25.3); write SQL (story 23.1); execution (stories 22.1 and 23.2); HTTP endpoints, response shaping and the console (stories 21.6, 21.8, 22.3 and 22.5).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E05-REQ-04 Skeleton, Order columns, Filter | G1–G3, G13, G19 | Exact `Main` SQL and parameters | Golden test |
| E05-REQ-05, E05-REQ-04 Seek, NULL seek, Empty seek, Leading bound, Row value, Nulls order; OKR-2 | G1, G4–G10 | Exact seek SQL and parameters | Golden test |
| E05-REQ-04 LIKE value, LIKE clause, StartsWith hook | G11, G12, G17, G18 | Escaped value, marker clause, hook text | Golden test |
| E05-REQ-04 Fetch rows, Count | G14, G15, G19 | `fetchRows` and the `Count` statement | Golden test |
| E05-REQ-04 Parameters | G16 | Positional marker, `Name "p0"` | Golden test |
| E05-REQ-04 Parameter limit, LIKE length | AC5-17, AC5-20 | `too-many-parameters`; `query-too-complex` | Unit |
| E05-REQ-04 Deterministic; INV-4 | AC5-18 | Byte-identical JSON and hash | Unit |
| E05-REQ-04 Parameters, Native type; INV-1 | AC5-19 | No literal value except the fetch row count | Golden assertion |
| E05-REQ-04 Order columns, Nulls order, Fetch rows (console) | On the Playground GraphQL tab of the analyzed PostgreSQL connection `sales-pg` (mocked Npgsql driver, no database), Dry run on, page-size field empty: Run `{ orders(orderBy: [{shipped_at: ASC}, {id: ASC}]) { edges { node { id } } } }` | The SQL preview shows `SELECT "id", "shipped_at" FROM "sales"."orders" ORDER BY "shipped_at" NULLS LAST, "id" LIMIT 51` with no parameter row and the warning `shipped_at is nullable; NULLs sort last`; the driver spy records zero calls | Console (Playwright), accepted through story 21.8 |

Verify: Run the read SQL golden tests with the fake syntax and no database: G1–G19 match exactly, G1 is byte-identical twice, and `LiteralGuard` passes every golden. Accepted in the console through story 21.8 (Developers preview a GraphQL read's PostgreSQL SQL in the playground): on the GraphQL tab of `sales-pg` with Dry run on, ordering by `shipped_at` then `id` previews the appended order column, `NULLS LAST` and `LIMIT 51`, with the nullable-order warning.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md
- design — [13a Base SQL generator: reads](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#base-sql-generator-reads), [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams)
- design — [05 OR-expanded predicate](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#or-expanded-predicate-dab-algorithm), [05 NULL handling](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#null-handling), [05 leading bound](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#leading-bound)
- design — [02 generated SQL examples](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#generated-sql-examples)

## Notes

- Decision: 2026-12-14 (Decision P1, [13 plan impact](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#plan-impact-decision-p1)). Moved here from former R5 story 1; the harness is [story 21.5](story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md).
- Decision: 2026-12-14 (validation finding "second spec"). The generator signatures, the rendering table, `FakeSqlSyntax`, its variants and `LiteralGuard` moved to [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#base-sql-generator-reads). The NULL-aware seek table was an exact copy of 05 and is replaced by a link.
- Decision: 2026-12-14 (finding A6). This story owns the core pipeline's OKR-2 measurement: the seek goldens with the fake syntax (E05-REQ-05); story 21.7 owns the PostgreSQL one (E05-REQ-10).
- R&D (2026-12-14), keyset algorithm. Source: Data API builder v2.1.7, `src/Core/Resolvers/BaseSqlQueryBuilder.cs` lines 55–131. DAB reuses one parameter per column across branches; we give each occurrence its own parameter because positional `?` engines cannot reuse one. We add the leading bound and the NULL table, which fixes DAB digest R7.
- Correction (2026-12-14) to [05 leading bound](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#leading-bound): the bound is emitted only for a NOT NULL first column, or a nullable DESC column with a non-NULL `x`; 05 is updated.
- Decision: 2026-12-14 (source: 05 n+1 fetch and `endCursor`). The order columns are always fetched after the requested projection, so story 22.4 can build `endCursor`; the response writer hides the ones not requested.
- Decision: 2026-12-14 (source: 02 binding rules and 13 Notes). `BigDecimal` needs no SQL cast by default; `ITypeMapper` reads and binds it, and `ProjectColumn` casts only for a pack whose driver cannot read it.
- Decision: 2026-12-14 (source: [13 dialect table](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)). One LIKE escape per pack (`ISqlSyntax.LikeEscape`, default `\` with `\ % _`); each pack confirms it in its Read SQL story.
- Decision: 2026-12-14 (P1 consolidation). Empty `EscapeClause` (G17), the `LiteralAllowance` per pack (AC5-19), the `CountExpression`, `StartsWith` and `ProjectColumn` hooks (G18, G19) and `Capabilities.MaxLikePatternBytes` (AC5-20).
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden tests with a fake syntax; no database is involved, so no environment can block it.
- Decision: 2026-12-14 (Decision Z4). Built in U5; its unit and golden tests move it to review, and it is done when the console check of story 21.8 passes. The fake pack stays a unit-test seam.
- Assumption: an `And` or `Or` filter root keeps its parentheses (`WHERE (a AND b)`), so rendering stays one rule.
- Waits on 1 (story 21.1) because: every case builds its QueryIR with story 21.1's `QueryIrBuilder` ([13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams)).
- Risk: high — a wrong seek or NULL branch skips or repeats rows on every dialect, and a literal in the SQL breaks INV-1.
- Extra check: replay the seek over 1,003 rows with duplicate and NULL sort keys in an in-memory model, and confirm every id appears exactly once.
- Decision: 2026-12-14 (Decision Y16, architect; PR review finding 4). `Generate` takes the validated `TableInfo` as its second argument ([13a neutral service contracts](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#neutral-service-contracts)); the read rendering does not change.
