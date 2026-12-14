---
id: 7
type: story
title: "Read SQL for SQL Server 2012+"
parent: "epic-gw-dialect-sql-server"
covers: ["REQ-03", "REQ-05"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-4", "INV-6", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-server.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1, "13.7"]
refined: true
hitl: false
risk: medium
---

# Read SQL for SQL Server 2012+

## Description

GraphQL and OData reads of a SQL Server 2012+ table compile to one parameterized `SELECT TOP (n)` that equals its golden SQL, and keyset pages return every row exactly once. Parameters bind by the column's native type, so index seeks keep working.

## Requirements

- **REQ-03 — Quoting:** The SQL Server syntax shall quote each identifier in brackets and double every `]` inside the name.
- **REQ-03 — Invalid name:** IF an identifier is empty or contains NUL, THEN the SQL Server syntax shall throw an argument error.
- **REQ-03 — Parameter names:** The SQL Server syntax shall name parameters `@p0`, `@p1` and onward in generation order.
- **REQ-03 — Limit:** The SQL Server syntax shall place `TOP (n)` directly after the `SELECT` keyword.
- **REQ-03 — NULL order:** The SQL Server syntax shall return no NULL-ordering clause, so the base generator writes the `CASE` sort key.
- **REQ-03 — LIKE escape:** The SQL Server syntax shall escape `\`, `%`, `_` and `[` with `\` and append `ESCAPE '\'`.
- **REQ-03 — Count:** The SQL Server syntax shall render the total count as `COUNT_BIG(*)`.
- **REQ-03 — Never emitted:** The SQL Server pack shall never emit `OFFSET`, `FETCH`, `IIF`, `CONCAT`, `FORMAT` or `TRY_CONVERT` in a `SELECT`.
- **REQ-03 — Literals:** The SQL Server pack shall emit no literal in a `SELECT` except the `TOP` count, `THEN 1 ELSE 0` and `ESCAPE '\'`.
- **REQ-03 — Version variant:** WHEN the server generation is `2012+`, the SQL Server pack shall return the `V2012Plus` syntax.
- **REQ-03 — Parameter limit:** IF a `SELECT` needs more than 2,098 parameters, THEN the core generator shall refuse it with `too-many-parameters` before any driver call.
- **REQ-03 — Native binding:** WHEN a parameter is a `SqlParameter`, the type mapper shall set `SqlDbType`, size, precision and scale from the column's native type.
- **REQ-03 — varchar binding:** The type mapper shall bind a `varchar` value as `VarChar`, never as `NVarChar`.
- **REQ-03 — datetime binding:** The type mapper shall bind a `datetime` value as `DateTime`, never as `DateTime2`.
- **REQ-03 — tinyint range:** IF a `tinyint` value is outside 0–255, THEN the type mapper shall bind it as `SmallInt`.
- **REQ-03 — Large decimals:** The type mapper shall bind a BigDecimal value as `Decimal` parsed from its exact string.
- **REQ-03 — Test doubles:** IF a parameter is not a `SqlParameter`, THEN the type mapper shall apply the core default binding.
- **REQ-03 — Reading:** The type mapper shall read each cell into the core canonical CLR type of the dialect design type map.
- **REQ-03 — Protocol parity:** WHEN a GraphQL read and its equivalent OData read compile through the pack, the core pipeline shall produce byte-identical commands.
- **REQ-03 — Dry run:** WHEN a read carries `X-Dry-Run: true`, the core pipeline shall return the SQL Server command without calling the target.
- **REQ-03 — Parts:** WHEN this story ships, the SQL Server pack shall declare the parts `Connect`, `Analyze` and `Read`.
- **REQ-05 (OKR-2) — Seek goldens:** WHEN the golden suite runs, the SQL Server pack shall produce the exact keyset seek SQL and parameters of goldens R1 and R4–R9.
- **REQ-05 (OKR-2) — Paging:** WHEN the pipeline pages 120 mocked rows by keyset cursor, the core pipeline shall return each row exactly once.

## Invariants & Boundaries

- Binding invariants: `INV-1` (parameter values), `INV-4` (deterministic SQL), `INV-6` (native type binding), `INV-19` (no secret exposure)
- Must not change: the core base generator, validator and translators (implement the pack members, do not fork them).
- Must not change: the 2008 syntax `V2008`, which the [2008 Read SQL story](../../epic-gw-dialect-sql-server-2008/tickets/story-read-sql-sql-server-2008.md) owns.
- Out of scope: write forms and data-plane errors (story 8); the cursor codec (E06 story 3); read endpoints (E06).

## Verification

### Goldens

Every case is a core story 8 golden of kind `queryir` over the fixture snapshot `sqlserver/fixtures/sales-snapshot.json` (story 1 AC1-9; [fixture schema](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#fixture-schema)). The `server` is `16.0.4135.4` with the `capabilities-2012plus.json` golden of story 6 unless stated. `T` = `2026-12-01T00:00:00.0000000+00:00`, `S` = `2026-12-02T08:00:00.0000000+00:00`. Parameters are listed as values in `@p0…` order; their types come from the fixture columns. The IR inputs are the core story 5 goldens G1–G15 where named.

| ID | Type | Given (IR) | Then: exact `Main` SQL / parameters |
|---|---|---|---|
| R1 (OKR-2) | Happy | G1: shared `orders` input, order `created_at, id` ASC, after `(T, 42)`, Limit 50 | `SELECT TOP (51) [id], [status], [total], [created_at] FROM [sales].[orders] WHERE ([status] IN (@p0, @p1) AND ([total] > @p2 OR [customer_id] IS NULL)) AND [created_at] >= @p3 AND ([created_at] > @p4 OR ([created_at] = @p5 AND [id] > @p6)) ORDER BY [created_at], [id]` / `"open"`, `"hold"`, `"100"`, `T`, `T`, `T`, `42`; `fetchRows 51` |
| R2 | Happy | G2: same filter, no after, Limit 2 | `SELECT TOP (3) [id], [status], [total], [created_at] FROM [sales].[orders] WHERE ([status] IN (@p0, @p1) AND ([total] > @p2 OR [customer_id] IS NULL)) ORDER BY [created_at], [id]` / `"open"`, `"hold"`, `"100"`; `fetchRows 3` |
| R3 | Edge | G3: Select `id,status`, no filter, default order | `SELECT TOP (51) [id], [status] FROM [sales].[orders] ORDER BY [id]` / none |
| R4 (OKR-2) | Edge | G4: R3 with after `(41)` | `SELECT TOP (51) [id], [status] FROM [sales].[orders] WHERE [id] > @p0 ORDER BY [id]` / `41` |
| R5 (OKR-2) | Edge | G5: order `created_at DESC, id ASC`, after `(T, 42)` | `SELECT TOP (51) [id], [created_at] FROM [sales].[orders] WHERE [created_at] <= @p0 AND ([created_at] < @p1 OR ([created_at] = @p2 AND [id] > @p3)) ORDER BY [created_at] DESC, [id]` / `T, T, T, 42` |
| R6 (OKR-2) | Edge | G7: order `shipped_at ASC` (nullable, NULLS LAST), `total DESC`, `id ASC`, after `(S, 120.00, 41)`, Limit 10 | `SELECT TOP (11) [id], [total], [shipped_at] FROM [sales].[orders] WHERE (([shipped_at] > @p0 OR [shipped_at] IS NULL) OR ([shipped_at] = @p1 AND [total] < @p2) OR ([shipped_at] = @p3 AND [total] = @p4 AND [id] > @p5)) ORDER BY CASE WHEN [shipped_at] IS NULL THEN 1 ELSE 0 END, [shipped_at], [total] DESC, [id]` / `S, S, "120", S, "120", 41` |
| R7 (OKR-2) | Edge | G8: R6 with after `(NULL, 120.00, 41)` | `SELECT TOP (11) [id], [total], [shipped_at] FROM [sales].[orders] WHERE (([shipped_at] IS NULL AND [total] < @p0) OR ([shipped_at] IS NULL AND [total] = @p1 AND [id] > @p2)) ORDER BY CASE WHEN [shipped_at] IS NULL THEN 1 ELSE 0 END, [shipped_at], [total] DESC, [id]` / `"120", "120", 41` |
| R8 (OKR-2) | Edge | G9 input: order `customer_id DESC` (nullable), `id ASC`, after `(7, 41)`, Limit 10 | `SELECT TOP (11) [id], [customer_id] FROM [sales].[orders] WHERE [customer_id] <= @p0 AND ([customer_id] < @p1 OR ([customer_id] = @p2 AND [id] > @p3)) ORDER BY CASE WHEN [customer_id] IS NULL THEN 1 ELSE 0 END DESC, [customer_id] DESC, [id]` / `7, 7, 7, 41` |
| R9 (OKR-2) | Edge | G10 input: R8 with after `(NULL, 41)` | `SELECT TOP (11) [id], [customer_id] FROM [sales].[orders] WHERE ([customer_id] IS NOT NULL OR ([customer_id] IS NULL AND [id] > @p0)) ORDER BY CASE WHEN [customer_id] IS NULL THEN 1 ELSE 0 END DESC, [customer_id] DESC, [id]` / `41` |
| R10 | Edge | G11: `Like(status, Contains, "50%_off\x")` | `SELECT TOP (51) [id] FROM [sales].[orders] WHERE [status] LIKE @p0 ESCAPE '\' ORDER BY [id]` / `%50\%\_off\\x%` |
| R11 | Edge | G12: `And[Like(status, EndsWith, "[x]"), Like(status, StartsWith, "o", Negate)]` | `SELECT TOP (51) [id] FROM [sales].[orders] WHERE ([status] LIKE @p0 ESCAPE '\' AND [status] NOT LIKE @p1 ESCAPE '\') ORDER BY [id]` / `%\[x]` (`[` escaped, `]` kept), `o%` |
| R12 | Happy | G13: every comparison operator, negated `In` under `Not`, `IsNull` negated | `SELECT TOP (51) [id] FROM [sales].[orders] WHERE ([total] = @p0 OR [total] <> @p1 OR [total] < @p2 OR [total] <= @p3 OR [total] >= @p4 OR NOT ([status] NOT IN (@p5)) OR [shipped_at] IS NOT NULL) ORDER BY [id]` / `"1"…"5"`, `"a"` |
| R13 | Edge | G14: Limit 50, `TotalCap 5` | `SELECT TOP (6) [id] FROM [sales].[orders] ORDER BY [id]`; `fetchRows 6` |
| R14 | Happy | G15: filter `status = open`, `IncludeTotalCount` | Main `SELECT TOP (51) [id] FROM [sales].[orders] WHERE [status] = @p0 ORDER BY [id]`; Count `SELECT COUNT_BIG(*) FROM [sales].[orders] WHERE [status] = @p0`; each `@p0 "open"` |
| R15 | Happy | `type_zoo`: Select `id`, filter `And[c_tinyint = 200, c_dt = 2026-12-01T00:00:00, c_dt2 = 2026-12-01T00:00:00.123, c_varchar = "v", c_nvarchar = "n", c_dec38 = "12345678901234567890.1234567890", c_date = 2026-12-01, c_time = 09:00:00]` | `SELECT TOP (51) [id] FROM [sales].[type_zoo] WHERE ([c_tinyint] = @p0 AND [c_dt] = @p1 AND [c_dt2] = @p2 AND [c_varchar] = @p3 AND [c_nvarchar] = @p4 AND [c_dec38] = @p5 AND [c_date] = @p6 AND [c_time] = @p7) ORDER BY [id]` / natives `tinyint`, `datetime`, `datetime2(3)`, `varchar(40)`, `nvarchar(100)`, `decimal(38,10)`, `date`, `time(0)`; values `200`, `"2026-12-01T00:00:00.0000000"`, `"2026-12-01T00:00:00.1230000"`, `"v"`, `"n"`, `"12345678901234567890.1234567890"`, `"2026-12-01"`, `"09:00:00.0000000"` |
| R16 | Edge | `In(status, 500 values v0…v499)` | `SELECT TOP (51) [id] FROM [sales].[orders] WHERE [status] IN (@p0, @p1, …, @p499) ORDER BY [id]` with 500 parameters |
| R17 | Contract (INV-4) | R1 with server `11.0.7001.0` (2012) and with `17.0.1000.7` (2025) | Both byte-identical to R1 |

Protocol goldens (through the core translators):

| ID | Type | Given | Then |
|---|---|---|---|
| P1 | Happy | GraphQL AC3-1 request (core story 3): `$s=["open","hold"]`, `X-Cursor-Columns: created_at,id`, `X-Page-Size: 2` | The R2 command |
| P2 | Happy | OData AC4-1 request (core story 4) | Byte-identical to P1 |
| P3 | Happy | GraphQL AC3-2 (`after: "tok-42"`, `orderBy: [{created_at: ASC}]`) | `SELECT TOP (3) [id], [status], [total], [created_at] FROM [sales].[orders] WHERE ([status] IN (@p0, @p1) AND ([total] > @p2 OR [customer_id] IS NULL)) AND [created_at] >= @p3 AND ([created_at] > @p4 OR ([created_at] = @p5 AND [id] > @p6)) ORDER BY [created_at], [id]` / `"open"`, `"hold"`, `"100"`, `T`, `T`, `T`, `42` |
| P4 | Happy | OData AC4-2 (`$skiptoken=tok-42`) | Byte-identical to P3 |
| P5 | Happy | GraphQL `{ orders(filter:{status:{contains:"50%_off"}}) { edges { node { id } } } }` | `SELECT TOP (51) [id] FROM [sales].[orders] WHERE [status] LIKE @p0 ESCAPE '\' ORDER BY [id]` / `%50\%\_off%` |
| P6 | Happy | OData `GET orders?$filter=contains(status,'50%_off')&$select=id` | Byte-identical to P5 |
| P7 | Edge | OData AC4-7 (`$top=5&$count=true`, `Prefer: odata.maxpagesize=2`) | Main `SELECT TOP (3) [id], [customer_id], [status], [total], [created_at], [shipped_at] FROM [sales].[orders] ORDER BY [id]`; Count `SELECT COUNT_BIG(*) FROM [sales].[orders]` |

### Cases

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| R1–R16 (REQ-03 Limit, NULL order, LIKE escape, Count; REQ-05 Seek goldens) | The goldens above | Exact SQL, parameters and `fetchRows` | Golden test (no DB) |
| P1–P7 (REQ-03 Protocol parity) | The protocol goldens above | GraphQL and OData give byte-identical SQL | Golden test (no DB) |
| AC7-1 (REQ-03 Quoting, Invalid name) | `QuoteIdentifier` of `orders`, `Order Lines`, `a]b`, `a[b`, `ORDERS`; then `""` and `"a\0b"` | `[orders]`, `[Order Lines]`, `[a]]b]`, `[a[b]`, `[ORDERS]`; argument error for the last two | Unit |
| AC7-2 (REQ-03 Parameter names, Limit, NULL order, LIKE escape, Count) | `V2012Plus`: `ParameterName(0)`, `ParameterName(2097)`, `LimitClause(51)`, `NullsOrdering` for all four (dir, nulls) pairs, `LikeEscape`, `CountExpression` | `@p0`; `@p2097`; `TOP (51)` after the select keyword; null each time; `('\\', "ESCAPE '\\'", "\\%_[")`; `COUNT_BIG(*)` | Unit |
| AC7-3 (REQ-03 Version variant) | `ServerInfo` with generation `2012+` for 11.0, 13.0, 16.0 and 17.0 | `SyntaxFor` returns `V2012Plus` (reference-equal) each time | Unit |
| AC7-4 (REQ-03 Parameter limit) | A filter `And` over 4 `In` nodes of 500 values and 1 of 98 (2,098 parameters); then 99 in the last node | One statement with 2,098 parameters; `too-many-parameters` for 2,099, with no driver call | Unit |
| AC7-5 (REQ-03 Native binding, varchar and datetime binding; INV-6) | Real `SqlParameter` instances (no connection) for `bigint`, `int`, `smallint`, `tinyint` 200, `bit`, `decimal(12,2)`, `money`, `float`, `real`, `date`, `time(0)`, `datetime`, `datetime2(3)`, `smalldatetime`, `datetimeoffset(7)`, `char(3)`, `varchar(40)`, `varchar(max)`, `nvarchar(100)`, `uniqueidentifier`, `varbinary(max)`, `xml`, `json` | `BigInt`, `Int`, `SmallInt`, `TinyInt`, `Bit`, `Decimal` (P12 S2), `Money`, `Float`, `Real`, `Date`, `Time` (Scale 0), `DateTime`, `DateTime2` (Scale 3), `SmallDateTime`, `DateTimeOffset` (Scale 7), `Char` (Size 3), `VarChar` (Size 40), `VarChar` (Size −1), `NVarChar` (Size 100), `UniqueIdentifier`, `VarBinary` (Size −1), `Xml`, `NVarChar` (Size −1); values unchanged (`DateOnly`, `TimeOnly` kept) | Unit |
| AC7-6 (REQ-03 tinyint range, Large decimals, Test doubles) | `tinyint` 300; BigDecimal `"12345678901234567890.1234567890"` for `decimal(38,10)`; an Unspecified `DateTime` for `datetime`; null for `datetimeoffset(7)`; a fake parameter for `varchar(20)` | `SmallInt` 300; `Decimal` P38 S10 whose value prints the same string; `DateTime`, Kind Unspecified, same clock time; `DBNull.Value` typed `DateTimeOffset`; the fake gets `DbType.AnsiString`, Size 20 (core default) | Unit |
| AC7-7 (REQ-03 Reading) | A scripted reader returning a `date`, a `time`, a `tinyint` byte 200, a `datetime2`, a `datetimeoffset`, a `decimal(38,10)` `"12345678901234567890.1234567890"` and a DBNull | `DateOnly`; `TimeOnly`; `short` 200; Unspecified `DateTime`; `DateTimeOffset`; the same string; null | Unit |
| AC7-8 (REQ-03 Dry run; INV-19) | P1 through the core pipeline with dry run on | Outcome equals R2; the connection factory records zero calls; the command JSON without values holds `@p0…@p2` with types and no value | Unit (mocked driver) |
| AC7-9 (REQ-05 Paging) | Pipeline with the E06 cursor codec ([E06 story 3](../../../../initiative-data-gateway/tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-page-with-keyset-cursors.md)) over 120 scripted `orders` rows (ids 1–120, distinct `created_at`), page size 50, order `created_at, id` | Pages of 50, 50 and 20 rows; `HasMore` true, true, false; page 2 binds `@p3`–`@p5` = row 50's `created_at` and `@p6` = row 50's `id`, page 3 the same for row 100; no id repeats or is skipped | Unit (mocked driver) |
| AC7-10 (REQ-03 Parts) | Registry `Resolve(sqlserver, Read)` and `Resolve(sqlserver, Write)` after this story | The pack; `dialect-write-not-available` (501) until story 8 ships | Unit |
| AC7-11 (REQ-03 Never emitted, Literals; INV-1) | Every golden R1–R17 and P1–P7 through the core literal guard, which accepts the declared escape clause | Passes: no value text in SQL; the only `'` characters are in `ESCAPE '\'`; no digit outside identifiers, markers, `TOP (n)` and `THEN 1 ELSE 0`; no `OFFSET`, `FETCH`, `IIF`, `CONCAT`, `FORMAT`, `TRY_CONVERT` | Golden assertion |
| AC7-12 (REQ-03 LOB order) | Order by `c_text`, then `c_ntext` on `type_zoo` | `cursor-column-type` from the core keyset resolver, no SQL (the engine would raise error 306) | Unit |
| R17 (INV-4) | R1 on servers 11.0 and 17.0 | Byte-identical SQL and parameters | Golden test (no DB) |
| Real DB | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`; claims RD-SS-4, RD-SS-9) on SQL Server 2022 or 2025: schema `gwtest_<run>` with `orders` (120 rows, 20 with NULL `shipped_at`) and a `type_zoo` row | Three keyset pages ASC and DESC on `shipped_at, id` return every row once; R10 and R11 match only the intended rows; R15 finds the `type_zoo` row. Cleanup: the test drops its tables and schema and reports a `sys.schemas` query with no `gwtest_%` schema | Real-DB test (opt-in) |

Verify: Golden tests fix the SQL Server SQL and parameters of the shared `orders` QueryIR, the keyset seek cases and the NULL-key, LIKE, count and binding cases; the example GraphQL query and the equivalent OData URL give the same SQL through the pack; against a mocked driver the pipeline pages 120 rows with no duplicate or skipped row.

## References

- parent — [epic-gw-dialect-sql-server](../epic-gw-dialect-sql-server.md), sections Requirements, OKRs
- design — [SQL Server 2012+ dialect design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#syntax-per-area), [Version variants](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#version-variants), [Type map](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#type-map--native-type--snapshot-type--graphql--edm)
- design — [13 testing at the seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), [05 cursor pagination](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md)
- research — [SQL Server 2012+ dialect digest](../../../../research-data-gateway/digests/dialect-sql-server.md) (C4, C6–C9, C22)
- story — [core generate read SQL (story 5)](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md), [core golden harness (story 8)](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md)

## Notes

- Decision: 2026-12-14 (Decision P1). Replaces former stories 2 and 4 (one read story per protocol); the protocol pairs P1–P7 cover both protocols.
- Decision: 2026-12-14 (product owner, validation report section C). `V2008` and the 2008 parity test belong to the [2008 Read SQL story](../../epic-gw-dialect-sql-server-2008/tickets/story-read-sql-sql-server-2008.md); this story builds `V2012Plus` only.
- Decision: 2026-12-14 (source: [design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#syntax-per-area)). `TOP (n)` with parentheses; `OFFSET`/`FETCH` never, even on 2012+; the LIKE escape character is `\` with `[` added to the special characters; the count is `COUNT_BIG(*)`; the core literal guard accepts the declared escape clause.
- Decision: 2026-12-14 (source: [design, Type map](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#type-map--native-type--snapshot-type--graphql--edm)). A `tinyint` value above 255 binds as `SmallInt`, so a comparison matches no row and a write fails on the server with 220 → `type-mismatch` (story 8).
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver; the real-DB case runs only on a DevOps environment the user designates and never blocks the story.
- Waits on core stories 5 and 8, E06 story 3 and MariaDB Read SQL because: `after = [1, "3.5", "3.8", "6.3", "13.7"]` (base read generator, golden harness, cursor codec for AC7-9, previous pack in Decision O1 order); story 1 writes the fixture snapshot.
- Risk: medium — a wrong seek predicate skips or repeats rows, but reads change no data.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
