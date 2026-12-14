---
id: 7
type: story
title: "Read SQL for Firebird"
parent: "epic-gw-dialect-firebird"
covers: ["REQ-03", "REQ-13", "REQ-14", "REQ-15"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-19", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/firebird.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-firebird.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1, "3.5", "3.8", "6.3"]
refined: true
hitl: false
risk: high
---

# Read SQL for Firebird

## Description

A GraphQL or OData read of a Firebird table becomes one parameterized Firebird `SELECT` that pages with keyset cursors and returns each row exactly once. Large numbers, zoned timestamps and other Firebird-specific types bind and read without loss.

## Requirements

Syntax and binding rules: [dialect design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/firebird.md#syntax-per-area) and [Binding and reading](../../../../arch-data-gateway/detail-design/dialects/firebird.md#binding-and-reading).

- **REQ-03 — Quoting:** The Firebird pack shall quote an identifier as `"` plus the name with every `"` doubled plus `"`.
- **REQ-03 — NUL in name:** IF an identifier contains U+0000, THEN the Firebird pack shall throw `ArgumentException`.
- **REQ-03 — Unqualified tables:** The core generator shall name every Firebird table without a schema qualifier, because every Firebird table is in the default schema.
- **REQ-03 — Parameters:** The Firebird pack shall name parameter `i` as `@p{i}` with the named parameter style.
- **REQ-03 — Page clause:** The Firebird pack shall end every page query with `FETCH FIRST {n} ROWS ONLY` on every version.
- **REQ-03 — No offset forms:** The Firebird pack shall never emit `OFFSET`, `FIRST`/`SKIP` or `ROWS`.
- **REQ-03 — NULL order:** WHEN the core generator orders by a nullable column, the Firebird pack shall render `NULLS LAST` or `NULLS FIRST` as requested.
- **REQ-03 — LIKE escape:** WHEN a filter uses `contains` or `endsWith`, the Firebird pack shall keep the core escape `\` with `ESCAPE '\'`, escaping only `\`, `%` and `_`.
- **REQ-03 — No CONTAINING:** The Firebird pack shall never emit `CONTAINING`.
- **REQ-03 — StartsWith:** WHEN a filter uses `startsWith`, the Firebird pack shall render `STARTING WITH` over a parameter that holds the raw, unescaped text.
- **REQ-03 — Large decimal projection:** WHEN a result column is NUMERIC or DECIMAL with precision 29–38, the Firebird pack shall project it as `CAST(column AS VARCHAR(40))`.
- **REQ-03 — Count:** WHEN a request asks for a total count, the Firebird pack shall keep the core `COUNT(*)` expression.
- **REQ-03 — Variant 5.0:** WHEN the server reports `returningRows` `multiple`, the Firebird pack shall return the `Fb5` syntax variant.
- **REQ-03 — Variant 3.0/4.0:** WHEN the server reports `returningRows` `single`, the Firebird pack shall return the `Fb3` syntax variant.
- **REQ-03 — Same read text:** The Firebird pack shall render identical read SQL in the `Fb3` and `Fb5` variants.
- **REQ-03 — Protocol parity:** WHEN the 03 example GraphQL query and the equivalent 04 OData URL run through the pipeline, the gateway shall compile byte-identical Firebird SQL.
- **REQ-03 — Dry run:** WHEN a Firebird read is a dry run, the gateway shall return the compiled SQL without any driver call.
- **REQ-03 — Parameter cap:** IF a rendered statement needs more parameters than the server's `maxParameters`, THEN the core generator shall return `too-many-parameters`.
- **REQ-03 — Registration:** The Firebird pack shall add the `Read` part to its dialect registry entry.
- **REQ-13 (OKR-2) — Golden seek SQL:** WHEN the default test command runs, the Firebird golden suite shall compare the generated seek SQL with goldens FR4–FR8 on 3.0 and 5.0.
- **REQ-13 (OKR-2) — Mocked paging:** WHEN the pipeline pages 120 Firebird rows by 50 through a mocked driver, the gateway shall return each row exactly once.
- **REQ-14 — DbType:** The Firebird pack shall give each parameter the `DbType` of the binding table, with `BigDecimal` as `String`.
- **REQ-14 — INT128 bind:** WHEN a `BigDecimal` value binds to an `INT128` column, the Firebird pack shall pass a `BigInteger` with `FbDbType.Int128`.
- **REQ-14 — Large NUMERIC bind:** WHEN a `BigDecimal` value binds to a NUMERIC or DECIMAL column of precision 29–38, the Firebird pack shall pass an invariant-parsed `decimal`.
- **REQ-14 — DECFLOAT bind:** WHEN a `BigDecimal` value binds to a `DECFLOAT` column, the Firebird pack shall pass an `FbDecFloat` with `FbDbType.Dec16` or `Dec34`.
- **REQ-14 — Zoned bind:** WHEN a `DateTimeOffset` value binds, the Firebird pack shall pass an `FbZonedDateTime` of its UTC instant in zone `UTC`.
- **REQ-14 — Date and time bind:** WHEN a Date, Time, Guid or Binary value binds, the Firebird pack shall pass a `DateOnly`, `TimeOnly`, `Guid` or `byte[]`.
- **REQ-14 — INT128 read:** WHEN the Firebird pack reads an `INT128` cell, it shall return the invariant integer string.
- **REQ-14 — Big decimal read:** WHEN the Firebird pack reads a `BigDecimal` cell, it shall return a `decimal` as an invariant string and a cast string unchanged.
- **REQ-14 — DECFLOAT read:** WHEN the Firebird pack reads a `DECFLOAT` cell, it shall return a plain decimal string, or `NaN`, `Infinity` or `-Infinity`.
- **REQ-14 — Zoned read:** WHEN the Firebird pack reads a zoned timestamp, it shall return the `DateTimeOffset` that the binding table defines.
- **REQ-14 — Date and time read:** WHEN the Firebird pack reads a `DATE`, `TIME` or `TIMESTAMP` cell, it shall return `DateOnly`, `TimeOnly` or an unspecified-kind `DateTime`.
- **REQ-14 — NULL read:** WHEN a cell is `DBNull`, the Firebird pack shall return null.
- **REQ-15 — Bad bind value:** IF a value does not parse or fit its native type, THEN the Firebird pack shall throw `type-mismatch` naming the parameter, not the value.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-4 (deterministic SQL), INV-6 (native type binding), INV-19 (no secret exposure: no value in errors or dry-run output), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the base read generator, validator and translators of the [core pipeline](../../epic-gw-core-pipeline/epic-gw-core-pipeline.md); implement the pack members, do not fork them.
- Must not change: the cursor codec of [E06 story 3](../../epic-gw-r5-query/tickets/story-page-with-keyset-cursors.md) and the E06 endpoints and response shaping.
- Out of scope: write members and data-plane errors (story 8); other dialects.

## Verification

Read goldens use the fixture snapshot and server `5.0.1` with the story 6 CF-1 capabilities unless a case says otherwise ([dialect design, Golden sets](../../../../arch-data-gateway/detail-design/dialects/firebird.md#golden-sets)). Value forms: `T` is `"2026-12-01T00:00:00.0000000"` (DateTime, no offset), `S` is `"2026-12-02T08:00:00.0000000"`, and decimals are strings. Parameter types are written `ScalarType NativeDisplay`. `ORD4` is `"ID", "STATUS", "TOTAL", "CREATED_AT"`.

### Read goldens (QueryIR → SQL)

| ID | Type | Given (IR) | Then: exact `Main` SQL / parameters |
|---|---|---|---|
| FR1 | Happy | The shared `orders` input of [02](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#generated-sql-examples): Select `id,status,total,created_at`, filter `status in (open,hold) and (total > 100 or customer_id is null)`, order `created_at, id`, after `(T, 42)`, Limit 50 | `SELECT ORD4 FROM "ORDERS" WHERE ("STATUS" IN (@p0, @p1) AND ("TOTAL" > @p2 OR "CUSTOMER_ID" IS NULL)) AND "CREATED_AT" >= @p3 AND ("CREATED_AT" > @p4 OR ("CREATED_AT" = @p5 AND "ID" > @p6)) ORDER BY "CREATED_AT", "ID" FETCH FIRST 51 ROWS ONLY` / `@p0` String `VARCHAR(20)` `"open"`, `@p1` `"hold"`, `@p2` Decimal `NUMERIC(12,2)` `"100"`, `@p3`–`@p5` DateTime `TIMESTAMP` `T`, `@p6` Int64 `BIGINT` `42`; `fetchRows 51` |
| FR2 | Contract | FR1 with `server` 3.0.12 (`returningRows single`) | Byte-identical to FR1 (read text does not vary by version) |
| FR3 | Edge | Select `id,status`, no filter, default order, Limit 50 | `SELECT "ID", "STATUS" FROM "ORDERS" ORDER BY "ID" FETCH FIRST 51 ROWS ONLY` / none |
| FR4 | Edge | FR3 with after `(41)` | `SELECT "ID", "STATUS" FROM "ORDERS" WHERE "ID" > @p0 ORDER BY "ID" FETCH FIRST 51 ROWS ONLY` / `@p0` Int64 `41` |
| FR5 | Edge | Select `id,total`, order `shipped_at ASC, total DESC, id ASC` (`shipped_at` nullable), after `(S, 120.00, 41)`, Limit 10 | `SELECT "ID", "TOTAL", "SHIPPED_AT" FROM "ORDERS" WHERE (("SHIPPED_AT" > @p0 OR "SHIPPED_AT" IS NULL) OR ("SHIPPED_AT" = @p1 AND "TOTAL" < @p2) OR ("SHIPPED_AT" = @p3 AND "TOTAL" = @p4 AND "ID" > @p5)) ORDER BY "SHIPPED_AT" NULLS LAST, "TOTAL" DESC, "ID" FETCH FIRST 11 ROWS ONLY` / `S, S, "120", S, "120", 41` |
| FR6 | Edge | FR5 with after `(NULL, 120.00, 41)` | `SELECT "ID", "TOTAL", "SHIPPED_AT" FROM "ORDERS" WHERE (("SHIPPED_AT" IS NULL AND "TOTAL" < @p0) OR ("SHIPPED_AT" IS NULL AND "TOTAL" = @p1 AND "ID" > @p2)) ORDER BY "SHIPPED_AT" NULLS LAST, "TOTAL" DESC, "ID" FETCH FIRST 11 ROWS ONLY` / `"120", "120", 41` |
| FR7 | Edge | Select `id,customer_id`, order `customer_id DESC, id ASC` (`customer_id` nullable), after `(7, 41)`, Limit 10 | `SELECT "ID", "CUSTOMER_ID" FROM "ORDERS" WHERE "CUSTOMER_ID" <= @p0 AND ("CUSTOMER_ID" < @p1 OR ("CUSTOMER_ID" = @p2 AND "ID" > @p3)) ORDER BY "CUSTOMER_ID" DESC NULLS FIRST, "ID" FETCH FIRST 11 ROWS ONLY` / `7, 7, 7, 41` |
| FR8 | Edge | FR7 with after `(NULL, 41)` | `SELECT "ID", "CUSTOMER_ID" FROM "ORDERS" WHERE ("CUSTOMER_ID" IS NOT NULL OR ("CUSTOMER_ID" IS NULL AND "ID" > @p0)) ORDER BY "CUSTOMER_ID" DESC NULLS FIRST, "ID" FETCH FIRST 11 ROWS ONLY` / `41` |
| FR9 | Edge | Select `id`, filter `Like(status, Contains, "50%_off\x")` | `SELECT "ID" FROM "ORDERS" WHERE "STATUS" LIKE @p0 ESCAPE '\' ORDER BY "ID" FETCH FIRST 51 ROWS ONLY` / `@p0` = `%50\%\_off\\x%` |
| FR10 | Edge | Select `id`, filter `And[Like(status, EndsWith, "[x]"), Like(status, StartsWith, "o%", Negate)]` | `SELECT "ID" FROM "ORDERS" WHERE ("STATUS" LIKE @p0 ESCAPE '\' AND "STATUS" NOT STARTING WITH @p1) ORDER BY "ID" FETCH FIRST 51 ROWS ONLY` / `%[x]` (brackets untouched), `o%` (raw text: `%` is a literal for `STARTING WITH`, no escape) |
| FR11 | Happy | Select `id`, filter `Or[total = 1, total <> 2, total < 3, total <= 4, total >= 5, Not(In(status,[a], Negate)), IsNull(shipped_at, Negate)]` | `SELECT "ID" FROM "ORDERS" WHERE ("TOTAL" = @p0 OR "TOTAL" <> @p1 OR "TOTAL" < @p2 OR "TOTAL" <= @p3 OR "TOTAL" >= @p4 OR NOT ("STATUS" NOT IN (@p5)) OR "SHIPPED_AT" IS NOT NULL) ORDER BY "ID" FETCH FIRST 51 ROWS ONLY` / `"1","2","3","4","5","a"` |
| FR12 | Edge | Select `id`, Limit 50, `TotalCap 5` | `SELECT "ID" FROM "ORDERS" ORDER BY "ID" FETCH FIRST 6 ROWS ONLY`; `fetchRows 6` |
| FR13 | Happy | Select `id`, filter `status = open`, `IncludeTotalCount` | Main `SELECT "ID" FROM "ORDERS" WHERE "STATUS" = @p0 ORDER BY "ID" FETCH FIRST 51 ROWS ONLY`; Count `SELECT COUNT(*) FROM "ORDERS" WHERE "STATUS" = @p0`; each `@p0` `"open"` |
| FR14 | Edge | Entity `order_lines_2` (table `Order Lines`): Select `id, note_a`, filter `note_a = "x"` | `SELECT "Id", "Note ""A""" FROM "Order Lines" WHERE "Note ""A""" = @p0 ORDER BY "Id" FETCH FIRST 51 ROWS ONLY` / `@p0` String `VARCHAR(10)` `"x"` |
| FR15 | Happy | `type_samples`: Select `id`, filter `And[c_int128 = "170141183460469231731687303715884105727", c_tstz >= "2026-12-01T08:00:00.0000000+07:00", c_guid = "6f9619ff-8b86-d011-b42d-00cf4fc964ff", c_boolean = true, c_date = "2026-12-01"]` | `SELECT "ID" FROM "TYPE_SAMPLES" WHERE ("C_INT128" = @p0 AND "C_TSTZ" >= @p1 AND "C_GUID" = @p2 AND "C_BOOLEAN" = @p3 AND "C_DATE" = @p4) ORDER BY "ID" FETCH FIRST 51 ROWS ONLY` / BigDecimal `INT128`, DateTimeOffset `TIMESTAMP WITH TIME ZONE`, Guid `BINARY(16)`, Boolean `BOOLEAN`, Date `DATE` |
| FR16 | Edge | `type_samples`: Select `id, c_dec38` (`DECIMAL(38,6)`), Limit 50 | `SELECT "ID", CAST("C_DEC38" AS VARCHAR(40)) FROM "TYPE_SAMPLES" ORDER BY "ID" FETCH FIRST 51 ROWS ONLY` / none (`ProjectColumn`) |

### Protocol goldens (request → SQL through the pack)

Entity `orders`. Each pair must produce byte-identical output.

| ID | Type | Given | Then |
|---|---|---|---|
| FP1 / FP2 | Happy | The 03 example query (core AC3-1 request) / the 04 example URL (core AC4-1 request) | `SELECT ORD4 FROM "ORDERS" WHERE ("STATUS" IN (@p0, @p1) AND ("TOTAL" > @p2 OR "CUSTOMER_ID" IS NULL)) ORDER BY "CREATED_AT", "ID" FETCH FIRST 3 ROWS ONLY` / `"open"`, `"hold"`, `"100"`; `fetchRows 3` |
| FP3 / FP4 | Edge | `orders(filter: { status: { contains: "50%" } }, first: 10) { items { id } }` / `GET /odata/orders?$select=id&$filter=contains(status,'50%')&$top=10` | `SELECT "ID" FROM "ORDERS" WHERE "STATUS" LIKE @p0 ESCAPE '\' ORDER BY "ID" FETCH FIRST 11 ROWS ONLY` / `%50\%%` |
| FP5 / FP6 | Happy | `orders(filter: { status: { eq: "open" } }, first: 10) { totalCount items { id } }` / `GET /odata/orders?$select=id&$filter=status eq 'open'&$top=10&$count=true` | Main `SELECT "ID" FROM "ORDERS" WHERE "STATUS" = @p0 ORDER BY "ID" FETCH FIRST 11 ROWS ONLY`; Count `SELECT COUNT(*) FROM "ORDERS" WHERE "STATUS" = @p0` |

### Syntax, binding and mocked-driver cases

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| FRS-1 | Contract | Names `ORDERS`, `Order Lines`, `Note "A"`, `a\u0000b` | `QuoteIdentifier` | `"ORDERS"`, `"Order Lines"`, `"Note ""A"""`; `ArgumentException` |
| FRS-2 | Contract | `ServerInfo` from story 6 CF-1 (5.0.1), CF-2 (3.0.12, 4.0.5, 6.0.0) | `SyntaxFor` | `Fb5`, `Fb3`, `Fb3`, `Fb5` |
| FRT-1 | Happy | `BigDecimal` `"170141183460469231731687303715884105727"` on `INT128`; `"-12345.678901"` on `DECIMAL(38,6)`; `"123.45"` on `DECFLOAT(34)` | `Bind` on a real `FbParameter` | `BigInteger` 2^127−1 with `FbDbType.Int128`; `-12345.678901m`; `FbDecFloat(12345, -2)` with `FbDbType.Dec34` |
| FRT-2 | Happy | `DateTimeOffset` `2026-12-01T08:00:00+07:00`; `Date` `2026-12-01`; `Time` `13:45:00.1234`; `Guid` | `Bind` | `FbZonedDateTime(2026-12-01T01:00:00Z, "UTC")`, `FbDbType.TimeStampTZ`; `DateOnly`; `TimeOnly`; `Guid` unchanged |
| FRT-3 | Exceptional (INV-19) | `BigDecimal` `"1e400"` on `DECFLOAT(16)`; `"79228162514264337593543950336"` on `DECIMAL(38,0)`; `"12.5"` on `INT128` | `Bind` | `GatewayException(type-mismatch)` each; `target` = the parameter name; no value in the error |
| FRT-4 | Happy | Fake `DbDataReader` cells: `BigInteger.Parse("-170141183460469231731687303715884105728")`; `FbDecFloat(12345, -2)`; `FbDecFloat(5, 3)`; `FbDecFloat.PositiveInfinity`; `FbDecFloat.NegativeNaN`; `decimal 1234567890123456789012345.6789m` on a `BigDecimal` column; `string "-99999999999999999999999999999999.123456"` on a `DECIMAL(38,6)` column | `Read` | `"-170141183460469231731687303715884105728"`; `"123.45"`; `"5000"`; `"Infinity"`; `"NaN"`; `"1234567890123456789012345.6789"`; the string unchanged |
| FRT-5 | Edge | `FbZonedDateTime(2026-12-01T01:00Z, "+07:00")`; `(…, "Asia/Ho_Chi_Minh")`; `(…, "Mars/Base")`; `DateTime 2026-12-01` on a `Date` column; `TimeSpan 13:45` on a `Time` column; `DBNull` | `Read` | `2026-12-01T08:00:00+07:00` twice; `2026-12-01T01:00:00+00:00`; `DateOnly 2026-12-01`; `TimeOnly 13:45`; `null` |
| FRM-1 | Happy (OKR-2) | `QueryPipeline` with this pack and FB5 `ServerInfo`; `FakeDbConnection` holding `ORDERS` rows `ID` 1…120, scripted for FR3 (first page) and FR4-shaped pages; the E06 story 3 cursor codec | Read 3 pages of 50 by following `endCursor` | Pages of 50, 50 and 20 rows; `HasMore` true, true, false; 120 distinct ids in order; the second and third SQL texts equal FR4 with `@p0` 50 and 100 |
| FRM-2 | Happy (INV-19) | FP1 with `DryRun = true` | `RunAsync` | `DryRun` outcome equal to FP1; zero driver calls; `includeValues: false` output contains no value |
| FRM-3 | Exceptional | FR1 IR with `caps.MaxParameters = 6` | Generate | `too-many-parameters` |
| FRM-4 | Contract (INV-1) | Every golden FR1–FR16, FP1–FP6 | `LiteralGuard` with the pack's declared `EscapeClause` and type-text allowance `VARCHAR(40)` | No value text in SQL; the only quote characters are `ESCAPE '\'`; the only literal digits are the `FETCH FIRST` count and `VARCHAR(40)` |

| Requirement / invariant | Cases | Check method |
| --- | --- | --- |
| REQ-03 (quoting, NUL, unqualified tables, parameters, page clause, no offset forms, NULL order) | FR1, FR3 … FR8, FR14, FRS-1 | Golden test (no DB) + unit |
| REQ-03 (LIKE escape, no `CONTAINING`, `StartsWith`) | FR9, FR10, FP3/FP4 | Golden test (no DB) |
| REQ-03 (projection, count) | FR13, FR16, FP5/FP6 | Golden test (no DB) |
| REQ-03 (variants, same read text) | FR2, FRS-2 | Golden test + unit |
| REQ-03 (protocol parity, dry run, parameter cap) | FP1 … FP6, FRM-2, FRM-3 | Golden test + integration (mocked driver) |
| REQ-03 (registration) | FRM-1 (the registry serves the pack's `Read` part) | Integration (mocked driver) |
| REQ-13 (OKR-2) | FR4 … FR8 on 5.0 and FR2 on 3.0; FRM-1 | Golden test + integration (mocked driver) |
| REQ-14 | FR15, FRT-1, FRT-2, FRT-4, FRT-5 | Unit (driver types, no connection) |
| REQ-15 | FRT-3 | Unit |
| INV-1 | FRM-4 | Golden assertion |
| INV-2 | FR14, FRS-1: identifiers come only from snapshot names through quoting | Golden test + unit |
| INV-4 | FR2, FP1 … FP6: equal input gives byte-identical SQL and parameters | Golden test |
| INV-6 | FR1, FR15 parameter types; FRT-1, FRT-2 | Golden test + unit |
| INV-19 | FRT-3, FRM-2 | Unit + integration |
| INV-26 | Every case above runs in the default test command with no database | CI |
| INV-27 | Claims RDB-R1 … RDB-R5 of the [dialect design](../../../../arch-data-gateway/detail-design/dialects/firebird.md#real-database-claims): opt-in `[Trait("Category","RealDb")]`, skipped by default, on the Real-DB claims list | Real-DB test (opt-in, designated environment) |

Verify: Golden tests fix the Firebird SQL and parameters for the shared orders QueryIR and the 05 seek cases on 5.0 and 3.0, and the example GraphQL query and the equivalent OData URL produce the same Firebird SQL through the pack; driver-type bind and read tests pass without a connection; against a mocked Firebird driver the pipeline pages 120 rows with no duplicate or skipped row.

## References

- parent — [epic-gw-dialect-firebird](../epic-gw-dialect-firebird.md), sections Requirements and OKRs
- design — [Firebird dialect design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/firebird.md#syntax-per-area), [Binding and reading](../../../../arch-data-gateway/detail-design/dialects/firebird.md#binding-and-reading), [Read members](../../../../arch-data-gateway/detail-design/dialects/firebird.md#read-members-story-7)
- design — [02 generated SQL examples](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#generated-sql-examples), [05 per-dialect seek form](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form)
- design — [03 request and response examples](../../../../arch-data-gateway/detail-design/03-graphql.md#request--response-examples), [04 example](../../../../arch-data-gateway/detail-design/04-odata.md#example)
- design — [13 dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — [Firebird dialect digest](../../../../research-data-gateway/digests/dialect-firebird.md), claims FB-1 … FB-7, FB-21, FB-22
- story — [core story 5, Generate read SQL](../../epic-gw-core-pipeline/tickets/story-generate-read-sql.md); [core story 8, golden harness](../../epic-gw-core-pipeline/tickets/story-run-pipeline-end-to-end-with-fake-pack.md)

## Notes

- Decision: 2026-12-14 (Decision P1). Replaces former stories 2 and 4, the GraphQL and OData read stories of Decision O3: both protocols reach the generator as the same QueryIR, so one story writes and tests the read syntax once. Ids 2 and 4 are not reused.
- Decision: 2026-12-14 (source: digest FB-3). The page clause is `FETCH FIRST n ROWS ONLY` (SQL standard, recommended by the Language Reference, available from 3.0); `ROWS n` was rejected.
- Decision: 2026-12-14 (P1 consolidation). `LiteralGuard` accepts the pack's escape clause and type text (C-7); `startsWith` renders `STARTING WITH` through `ISqlSyntax.StartsWith` (C-14); large NUMERIC/DECIMAL are projected through `ProjectColumn` and a remaining driver overflow becomes `database-error` in the executor (C-13).
- Decision: 2026-12-14 (source: dialects/firebird.md, Binding and reading). A zoned timestamp is bound as its UTC instant in zone `UTC`; the original zone is not stored.
- Decision: 2026-12-14 (source: dialects/firebird.md, Open items). A `contains` pattern longer than a short `VARCHAR` column returns `type-mismatch`; real-DB claim RDB-R2 checks how the server describes the parameter.
- Decision: 2026-12-14 (source: dialects/firebird.md, Open items). A scaled `INT128` outside the .NET `decimal` range is read through the `VARCHAR(40)` cast; real-DB claim RDB-R5 checks the exact digits.
- Decision: 2026-12-14 (source: 13, `IErrorMapper.MapExecution` default). Until story 8 ships, a read on a drifted schema returns `database-error`; story 8 maps it to `schema-drift`.
- Assumption: the negated `startsWith` renders `"col" NOT STARTING WITH @p`, as FR10 and the moved pack contract state; the Syntax per area row of the dialect design writes `NOT (col STARTING WITH @p)`. Both are valid Firebird; the design owner aligns the two.
- Decision: 2026-12-14 (Decisions N4 and O2). RDB-R1 … RDB-R5 go to the Real-DB claims list (C-15, E08 owner) and never block the story.
- Risk: high — a wrong seek predicate or type binding pages Firebird tables with duplicate or skipped rows, or corrupts large decimals.
- Extra check: run FRM-1 a second time with 1,003 rows that share duplicate `CREATED_AT` values, ordered by `created_at, id`, and confirm each id appears once.
