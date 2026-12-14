---
id: 7
type: story
title: "Read SQL for PostgreSQL"
parent: "epic-gw-dialect-postgresql"
covers: ["REQ-03", "REQ-05"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-15", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1, "3.5", "3.8", "6.3", "10.7"]
refined: true
hitl: false
risk: medium
---

# Read SQL for PostgreSQL

## Description

A developer reads and pages a PostgreSQL table through GraphQL or OData and gets the same exact, parameterized PostgreSQL `SELECT` for both protocols, with each row returned exactly once across pages. Values bind and read back by their native PostgreSQL type.

## Requirements

- **REQ-03 — Quoting:** The PostgreSQL pack shall quote each identifier in double quotes, doubling every embedded double quote.
- **REQ-03 — Bad identifier:** IF an identifier is empty or contains NUL, THEN the PostgreSQL pack shall refuse it with `ArgumentException`.
- **REQ-03 — Markers:** The PostgreSQL pack shall name the parameter at position i `@p{i}`.
- **REQ-03 — Limit:** The PostgreSQL pack shall render the row limit as `LIMIT n` at the end of the statement.
- **REQ-03 — NULL order:** WHEN the core generator orders by a nullable column, the PostgreSQL pack shall render `NULLS FIRST` or `NULLS LAST`.
- **REQ-03 — LIKE escape:** The PostgreSQL pack shall escape `\`, `%` and `_` in a LIKE pattern with a backslash.
- **REQ-03 — No ESCAPE clause:** The PostgreSQL pack shall leave the text after a LIKE parameter empty.
- **REQ-03 — Row-value seek:** WHEN every cursor key is NOT NULL and all directions are equal, the core generator shall render a row-value seek for PostgreSQL.
- **REQ-03 — OR-expanded seek:** WHEN a cursor key is nullable or the directions differ, the core generator shall render the OR-expanded seek for PostgreSQL.
- **REQ-03 — No literals:** The core generator shall emit no `OFFSET`, no `'` and no literal other than the `LIMIT` row count for PostgreSQL.
- **REQ-03 — Parameter capacity:** IF a statement needs more parameters than the PostgreSQL maximum of 65,535, THEN the core generator shall return `too-many-parameters`.
- **REQ-03 — Version variants:** WHEN the server is PostgreSQL 12 to 19, the PostgreSQL pack shall return the same syntax variant.
- **REQ-03 — Native binding:** WHEN the executor binds an Npgsql parameter, the PostgreSQL pack shall set its Npgsql type from the column's native type.
- **REQ-03 — Enum binding:** WHEN the column is an enum, the PostgreSQL pack shall bind the value by the enum's data type name.
- **REQ-03 — UTC timestamps:** WHEN the column is `timestamptz`, the PostgreSQL pack shall bind the value converted to UTC.
- **REQ-03 — Big decimals:** WHEN the value is a `BigDecimal`, the PostgreSQL pack shall bind it as an untyped string.
- **REQ-03 — Typed null:** WHEN the value is null, the PostgreSQL pack shall bind `DBNull` with the column's type.
- **REQ-03 — Test doubles:** IF the parameter is not an Npgsql parameter, THEN the PostgreSQL pack shall apply the core default binding.
- **REQ-03 — Reading:** WHEN the executor reads a cell, the PostgreSQL pack shall return the canonical CLR value of the PostgreSQL type map.
- **REQ-03 — Text results:** WHEN a result column is a `BigDecimal`, the PostgreSQL pack shall request that column in text format.
- **REQ-03 — Protocol pairs:** WHEN equivalent GraphQL and OData reads run through the core pipeline, the pipeline shall produce byte-identical PostgreSQL commands.
- **REQ-03 — Dry run:** IF a read carries a dry run, THEN the core pipeline shall return the PostgreSQL SQL without any call to the database.
- **REQ-03 — Registered parts:** WHEN this story ships, the PostgreSQL pack shall declare the Read part.
- **REQ-05 (OKR-2) — Golden seek SQL:** WHEN CI runs, the PostgreSQL read goldens shall match the exact row-value and OR-expanded seek SQL on 19, 18 and 12.
- **REQ-05 (OKR-2) — Each row once:** WHEN a client pages 120 rows through the mocked PostgreSQL driver, the pipeline shall return each row exactly once.

The syntax pieces, the seek forms, the type map and the binding rules are in the [PostgreSQL design](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#syntax-per-area) ([Version variants](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#version-variants-syntaxforserverinfo), [Binding rules](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#binding-rules)) and in [05 per-dialect seek form](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form).

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-4 (deterministic SQL), INV-6 (native type binding), INV-15 (dry run), INV-19 (no secret exposure: no values in dry run output or logs)
- Must not change: the neutral contracts of the [core pipeline](../../epic-gw-core-pipeline/epic-gw-core-pipeline.md) (implement them, do not fork them); the legacy service under `src/SimpleRDBMSRestfulAPI`.
- Out of scope: other dialects; the translators, validator, base generator and executor (core pipeline); endpoints and console (R5, R6); write SQL and execution errors (story 8); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

### Read goldens (QueryIR input)

Every case is a core story 8 golden of kind `queryir` over the core fixture snapshot (`sales.orders`, default schema `sales`); file layout in the [design Testing section](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles). The `server` is `{"productVersion":"19.0","version":"19.0","capabilities": <AC6-1 capabilities>}` unless stated (PostgreSQL 19 first, Decision P3). `T` = `2026-12-01T00:00:00.0000000+00:00`, `S` = `2026-12-02T08:00:00.0000000+00:00`. Parameters are listed as values; their names are `@p0…` in order and their types and natives come from the fixture columns. The IR inputs are the same as the core story 5 goldens G1–G15 where named.

| ID | Type | Given (IR) | Then: exact `Main` SQL / parameters |
|---|---|---|---|
| R1 | Happy | G1: shared `orders` input, order `created_at, id` ASC, after `(T, 42)`, Limit 50 | `SELECT "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (@p0, @p1) AND ("total" > @p2 OR "customer_id" IS NULL)) AND ("created_at", "id") > (@p3, @p4) ORDER BY "created_at", "id" LIMIT 51` / `"open"`, `"hold"`, `"100"`, `T`, `42`; `fetchRows 51` |
| R2 | Happy | G2: same filter, no after, Limit 2 | `SELECT "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (@p0, @p1) AND ("total" > @p2 OR "customer_id" IS NULL)) ORDER BY "created_at", "id" LIMIT 3` / `"open"`, `"hold"`, `"100"` |
| R3 | Edge | G3: Select `id,status`, no filter, default order | `SELECT "id", "status" FROM "sales"."orders" ORDER BY "id" LIMIT 51` / none |
| R4 | Edge | G4: R3 with after `(41)` (one key column, so no row value) | `SELECT "id", "status" FROM "sales"."orders" WHERE "id" > @p0 ORDER BY "id" LIMIT 51` / `41` |
| R5 | Edge | G5: order `created_at DESC, id ASC`, after `(T, 42)` (mixed directions) | `SELECT "id", "created_at" FROM "sales"."orders" WHERE "created_at" <= @p0 AND ("created_at" < @p1 OR ("created_at" = @p2 AND "id" > @p3)) ORDER BY "created_at" DESC, "id" LIMIT 51` / `T, T, T, 42` |
| R6 | Happy | Select `id,created_at`, order `created_at DESC, id DESC`, after `(T, 42)` | `SELECT "id", "created_at" FROM "sales"."orders" WHERE ("created_at", "id") < (@p0, @p1) ORDER BY "created_at" DESC, "id" DESC LIMIT 51` / `T, 42` |
| R7 | Edge | G7: order `shipped_at ASC` (nullable), `total DESC`, `id ASC`, after `(S, 120.00, 41)`, Limit 10 | `SELECT "id", "total", "shipped_at" FROM "sales"."orders" WHERE (("shipped_at" > @p0 OR "shipped_at" IS NULL) OR ("shipped_at" = @p1 AND "total" < @p2) OR ("shipped_at" = @p3 AND "total" = @p4 AND "id" > @p5)) ORDER BY "shipped_at" NULLS LAST, "total" DESC, "id" LIMIT 11` / `S, S, "120", S, "120", 41` |
| R8 | Edge | G8: R7 with after `(NULL, 120.00, 41)` | `SELECT "id", "total", "shipped_at" FROM "sales"."orders" WHERE (("shipped_at" IS NULL AND "total" < @p0) OR ("shipped_at" IS NULL AND "total" = @p1 AND "id" > @p2)) ORDER BY "shipped_at" NULLS LAST, "total" DESC, "id" LIMIT 11` / `"120", "120", 41` |
| R9 | Edge | G9 input: order `customer_id DESC` (nullable), `id ASC`, after `(7, 41)`, Limit 10 | `SELECT "id", "customer_id" FROM "sales"."orders" WHERE "customer_id" <= @p0 AND ("customer_id" < @p1 OR ("customer_id" = @p2 AND "id" > @p3)) ORDER BY "customer_id" DESC NULLS FIRST, "id" LIMIT 11` / `7, 7, 7, 41` |
| R10 | Edge | Order `customer_id ASC` (nullable), `id ASC`, after `(7, 41)`, Limit 10: same direction but nullable, so no row value | `SELECT "id", "customer_id" FROM "sales"."orders" WHERE (("customer_id" > @p0 OR "customer_id" IS NULL) OR ("customer_id" = @p1 AND "id" > @p2)) ORDER BY "customer_id" NULLS LAST, "id" LIMIT 11` / `7, 7, 41` |
| R11 | Edge | G10 input: R9 with after `(NULL, 41)` | `SELECT "id", "customer_id" FROM "sales"."orders" WHERE ("customer_id" IS NOT NULL OR ("customer_id" IS NULL AND "id" > @p0)) ORDER BY "customer_id" DESC NULLS FIRST, "id" LIMIT 11` / `41` |
| R12 | Edge | G11: `Like(status, Contains, "50%_off\x")` | `SELECT "id" FROM "sales"."orders" WHERE "status" LIKE @p0 ORDER BY "id" LIMIT 51` / `%50\%\_off\\x%` |
| R13 | Edge | G12: `And[Like(status, EndsWith, "[x]"), Like(status, StartsWith, "o", Negate)]` | `SELECT "id" FROM "sales"."orders" WHERE ("status" LIKE @p0 AND "status" NOT LIKE @p1) ORDER BY "id" LIMIT 51` / `%[x]`, `o%` |
| R14 | Happy | G13: every comparison operator, negated `In` under `Not`, `IsNull` negated | `SELECT "id" FROM "sales"."orders" WHERE ("total" = @p0 OR "total" <> @p1 OR "total" < @p2 OR "total" <= @p3 OR "total" >= @p4 OR NOT ("status" NOT IN (@p5)) OR "shipped_at" IS NOT NULL) ORDER BY "id" LIMIT 51` / `"1"…"5"`, `"a"` |
| R15 | Edge | G14: Limit 50, `TotalCap 5` | `SELECT "id" FROM "sales"."orders" ORDER BY "id" LIMIT 6`; `fetchRows 6` |
| R16 | Happy | G15: filter `status = open`, `IncludeTotalCount` | Main `SELECT "id" FROM "sales"."orders" WHERE "status" = @p0 ORDER BY "id" LIMIT 51`; Count `SELECT COUNT(*) FROM "sales"."orders" WHERE "status" = @p0`; each `@p0 "open"` |
| R17 | Edge | `In(status, 500 values v0…v499)` | `… WHERE "status" IN (@p0, @p1, …, @p499) ORDER BY "id" LIMIT 51` with 500 parameters |
| R18 | Contract | R1 with server `18.7` and with server `12.22` (`supportsMerge=false`), the supported variants | Both byte-identical to R1 |

### Protocol goldens (through the translators)

| ID | Type | Given | Then |
|---|---|---|---|
| P1 | Happy | GraphQL AC3-1 request (core story 3): `$s=["open","hold"]`, `X-Cursor-Columns: created_at,id`, `X-Page-Size: 2` | The R2 command |
| P2 | Happy | OData AC4-1 request (core story 4) | Byte-identical to P1 |
| P3 | Happy | GraphQL AC3-2 (`after: "tok-42"`, `orderBy: [{created_at: ASC}]`) | `SELECT "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (@p0, @p1) AND ("total" > @p2 OR "customer_id" IS NULL)) AND ("created_at", "id") > (@p3, @p4) ORDER BY "created_at", "id" LIMIT 3` / `"open"`, `"hold"`, `"100"`, `T`, `42` |
| P4 | Happy | OData AC4-2 (`$skiptoken=tok-42`) | Byte-identical to P3 |
| P5 | Happy | GraphQL `{ orders(filter:{status:{contains:"50%_off"}}) { edges { node { id } } } }` | `SELECT "id" FROM "sales"."orders" WHERE "status" LIKE @p0 ORDER BY "id" LIMIT 51` / `%50\%\_off%` |
| P6 | Happy | OData `GET orders?$filter=contains(status,'50%_off')&$select=id` | Byte-identical to P5 |
| P7 | Edge | OData AC4-7 (`$top=5&$count=true`, `Prefer: odata.maxpagesize=2`) | Main `SELECT "id", "customer_id", "status", "total", "created_at", "shipped_at" FROM "sales"."orders" ORDER BY "id" LIMIT 3`; Count `SELECT COUNT(*) FROM "sales"."orders"` |

### Unit and integration cases

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC7-1 | Happy / exceptional | Names `orders`, `Order Lines`, `ORDERS`, `a"b`; then `""` and `"a\0b"` | `QuoteIdentifier` each | `"orders"`, `"Order Lines"`, `"ORDERS"`, `"a""b"`; `ArgumentException` for the last two |
| AC7-2 | Contract | `PostgreSqlSyntax` | Call `ParameterName(0)`, `ParameterName(65534)`, `ParameterStyle`, `LimitClause(51, out p)`, `NullsOrdering(Asc, Last)`, `NullsOrdering(Desc, First)`, `LikeEscape` | `@p0`; `@p65534`; `Named`; `LIMIT 51` with `End`; `NULLS LAST`; `NULLS FIRST`; `('\\', "", "\\%_")` |
| AC7-3 | Contract | `ServerInfo` for 12.22, 15.20, 18.1, 19.0 | `SyntaxFor` each | The same instance (reference-equal) |
| AC7-4 | Edge | An IR whose filter is one `And` over 99 `In` nodes of 500 values each (100 nodes and 500 values, the validator maxima), server caps `maxParameters 65535` | `Generate` | Success with 49,500 parameters in one statement (below Npgsql's 65,535); with `maxParameters 49499`, `too-many-parameters` |
| AC7-5 | Happy | Real `NpgsqlParameter` instances (no connection) and the fixture natives | `Bind` for String `varchar(20)`, Int16, Int32, Int64, Decimal `numeric(12,2)`, Single, Double, Boolean, Date, Time, Guid, Binary, Json `jsonb`, Xml, `citext` | `NpgsqlDbType` `Varchar`, `Smallint`, `Integer`, `Bigint`, `Numeric`, `Real`, `Double`, `Boolean`, `Date`, `Time`, `Uuid`, `Bytea`, `Jsonb`, `Xml`, `Citext`; values unchanged |
| AC7-6 | Edge | `DateTimeOffset 2026-12-01T07:00:00+07:00` for `timestamptz`; `DateTime 2026-12-01T00:00:00` Unspecified for `timestamp(3)`; BigDecimal `"12345678901234567890.123456789"` for `numeric(38,10)`; `"open"` for `enum:public.order_status`; null for a `timestamptz` column | `Bind` each | `TimestampTz` with `2026-12-01T00:00:00+00:00`; `Timestamp`, Kind Unspecified, same clock time; `Unknown` with the same string; `DataTypeName = "public.order_status"` with `"open"`; `DBNull.Value` with `TimestampTz` |
| AC7-7 | Edge | A scripted reader returning a `timestamptz`, a `timestamp`, a `date`, a `time`, a `numeric(38,10)` (as text `"12345678901234567890.1234567890"`) and a `DBNull` | `Read` each | `DateTimeOffset` with offset 0; Unspecified `DateTime`; `DateOnly`; `TimeOnly`; the same string; `null` |
| AC7-8 | Contract | An `NpgsqlCommand` and a `CompiledStatement` whose `ResultColumns` are `id` Int64, `total` Decimal and `c_big` BigDecimal | `PrepareCommand` (core `ITypeMapper` member) | `UnknownResultTypeList = [false, false, true]`; a `FakeDbCommand` is left unchanged |
| AC7-9 | Happy (INV-15, INV-19) | P1 run through `QueryPipeline` with `DryRun = true` and the PostgreSQL pack | `RunAsync` | `DryRun` outcome equal to R2; the connection factory recorded zero calls; `CompiledCommandJson.Write(cmd, includeValues: false)` holds `@p0…@p2` with types and no value |
| AC7-10 | Happy (OKR-2) | Pipeline with the R5 cursor codec ([R5 story 3](../../epic-gw-r5-query/tickets/story-page-with-keyset-cursors.md)) and a scripted connection over 120 `orders` rows (ids 1–120, distinct `created_at`), page size 50, order `created_at, id` | Request page 1, then the next pages from each `endCursor` | Pages of 50, 50 and 20 rows; `HasMore` true, true, false; page 2 binds `@p3, @p4` = row 50's `(created_at, id)` and page 3 binds row 100's; no id repeats or is skipped |
| AC7-11 | Contract | `PostgreSqlDialectPack` after this story | `Resolve(postgresql, Read)`; `Resolve(postgresql, Write)` | The pack; `dialect-write-not-available` (501) until story 8 ships |
| AC7-12 | Contract (INV-1) | Every golden R1–R18 and P1–P7 | `GoldenCaseRunner` with `LiteralGuard` | Passes: no value text in SQL, no `'`, no digit outside identifiers, markers and the `LIMIT` count |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03 Quoting, Bad identifier, Markers, Limit, NULL order, LIKE escape, No ESCAPE clause | AC7-1, AC7-2; R9–R13 | Syntax members and their SQL | Unit + golden test (no DB) |
| REQ-03 Row-value seek, OR-expanded seek | R1, R4–R11 | Row-value and OR-expanded seeks | Golden test (no DB) |
| REQ-03 No literals | AC7-12 | Literal guard passes on every golden | Golden assertion |
| REQ-03 Parameter capacity | AC7-4, R17 | 49,500 parameters in one statement; `too-many-parameters` over the cap | Unit |
| REQ-03 Version variants | AC7-3, R18 | One variant for 12–19 | Unit + golden test |
| REQ-03 Native binding, Enum binding, UTC timestamps, Big decimals, Typed null, Test doubles | AC7-5, AC7-6 | Npgsql types, UTC values, typed nulls | Unit |
| REQ-03 Reading, Text results | AC7-7, AC7-8 | Canonical CLR values; text-format marking | Unit |
| REQ-03 Protocol pairs | P1–P7 | Same SQL for equivalent GraphQL and OData requests | Golden test (no DB) |
| REQ-03 Dry run | AC7-9 | Dry-run SQL with zero driver calls | Integration (no DB) |
| REQ-03 Registered parts | AC7-11 | `Read` resolves; `Write` returns 501 until story 8 | Unit |
| REQ-05 (OKR-2) Golden seek SQL | R1, R4–R11, R18 | Exact seek SQL on 19, 18.7 and 12.22 | Golden test (no DB) |
| REQ-05 (OKR-2) Each row once | AC7-10 | 120 rows in pages 50/50/20, no repeat or gap | Integration (mocked driver) |
| INV-1 | AC7-12 | Values only as parameters | Golden assertion |
| INV-2 | AC7-1, R1–R18 | Identifiers quoted from the fixture snapshot | Unit + golden test |
| INV-4 | R1–R18, P1–P7 | Byte-identical SQL and parameters for the same input | Golden test |
| INV-6 | AC7-5, AC7-6 | Each parameter bound by its native type | Unit |
| INV-15, INV-19 | AC7-9 | Dry run with no target call; no value in the compiled command output | Integration (no DB) |
| REQ-03 (real DB) | Real-DB claim R7-PG-3 in the [Real-DB claims list](../../epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md#3--postgresql): opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates, PostgreSQL 19 first, then 18 and 12 when provided. The test creates schema `gwtest_<run>` with an `orders` table (120 rows, a nullable column with NULLs, a `numeric(38,10)` column holding `12345678901234567890.1234567890`, a `timestamptz` column and an enum column) and runs R1, R7, R10, R12 and P5 for real | Three pages without duplicates or gaps for both seek forms; `LIKE` matches literal `%` and `_` with `standard_conforming_strings` on and off; the enum filter binds; a `timestamptz` written at +07:00 reads back as the same instant; the big numeric reads exactly; `EXPLAIN` shows an index condition on `("created_at", "id")`. `DROP SCHEMA gwtest_<run> CASCADE` follows, and a `pg_namespace` query showing no `gwtest_%` schema is reported as the cleanup evidence | Real-DB test (opt-in, non-blocking) |

Verify: Golden tests fix the PostgreSQL SQL and parameters for the shared orders QueryIR and the 05 seek cases on 19, 18 and 12; the example GraphQL queries and the equivalent OData URLs produce the same PostgreSQL SQL; parameters bind by native type with UTC `timestamptz` and typed nulls; and against a mocked PostgreSQL driver the pipeline pages 120 rows with no duplicate or skipped row.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md, section Requirements ([epic](../epic-gw-dialect-postgresql.md))
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md, sections [Syntax per area](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#syntax-per-area), [Type map](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#type-map--native-type--snapshot-type--graphql--edm), [Binding rules](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#binding-rules) and [Testing](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md, section [Binding rules](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#binding-rules-decision-2026-12-12)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md, section [Per-dialect seek form](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md, section [Dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md, claims PG-01 … PG-06, NP-01 … NP-06, NP-09 ([digest](../../../../research-data-gateway/digests/dialect-postgresql.md))
- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md, section [OKRs](../../../../prd-data-gateway/prd-data-gateway.md#okrs) (OKR-2: golden seek SQL per dialect with mocked drivers)
- sibling — [core story 5](../../epic-gw-core-pipeline/tickets/story-generate-read-sql.md) (G1–G15 inputs), [core story 8](../../epic-gw-core-pipeline/tickets/story-run-pipeline-end-to-end-with-fake-pack.md) (golden format), [R5 story 3](../../epic-gw-r5-query/tickets/story-page-with-keyset-cursors.md) (cursor codec)

## Notes

- Decision: 2026-12-14 (Decision P1). Replaces former stories 2 and 4, the GraphQL and OData read stories of Decision O3: after translation both protocols reach the generator as the same QueryIR, so one story writes and tests the read syntax once ([13](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#why-this-document-exists)); ids 2 and 4 are not reused.
- Decision: 2026-12-14 (source: PostgreSQL design, [Syntax per area](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#syntax-per-area), Param and LIKE rows; digest NP-06, PG-05). Named markers `@p0`, not positional `$1`, because Npgsql refuses to mix styles and the core executor always names parameters. No `ESCAPE` clause: backslash is PostgreSQL's default LIKE escape, so the SQL holds no `'\'` literal and does not depend on `standard_conforming_strings`; the core renders nothing after the LIKE parameter when the escape clause is empty (core story 5).
- Decision: 2026-12-14 (source: PostgreSQL design, [Binding rules](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#binding-rules); digest NP-05). `BigDecimal` filter values bind as untyped strings instead of a rendered `CAST`, and `BigDecimal` result columns are read in text format through the core `PrepareCommand` member, which the executor calls after binding (core stories 1 and 7).
- Decision: 2026-12-14 (source: PostgreSQL design, [Open questions](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#open-questions)). `json` and `jsonb` filters are limited to `isNull` by core validator rule V6, so no PostgreSQL JSON operator is generated.
- Decision: 2026-12-14 (source: PostgreSQL design, [Errors](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors) and [Open items](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#open-items)). The schema-drift SQLSTATEs are mapped by story 8; until it ships, a read on a drifted schema returns `database-error`. A `Like` filter on an enum column passes the validator but PostgreSQL has no LIKE operator for enums, so it returns `database-error` (`42883`), which stays unmapped.
- Decision: 2026-12-14 (Decision P3, user; U3). PostgreSQL 19 is the first acceptance target: the golden `server` is 19.0, R18 reruns R1 on the supported variants 18.7 and 12.22 (12 stays the minimum), and claim R7-PG-3 runs on 19 first. The PostgreSQL 19 release notes (accessed 2026-12-14) list no change to the read constructs emitted here.
- Decision: 2026-12-14 (OKR-2, PRD OKRs row). This story owns the PostgreSQL golden seek SQL measurement of OKR-2 (REQ-05); same-rows checks on a real database are claim R7-PG-3.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver from the engine reference; the real-DB case runs only on a DevOps environment the user designates, reports its cleanup and never blocks the story.
- Waits on "3.5" because: the core base read generator renders the statements this pack's syntax feeds.
- Waits on "3.8" because: the goldens run on the core golden harness and its fixture snapshot.
- Waits on "6.3" because: AC7-10 pages through the R5 cursor codec.
- Waits on "10.7" because: Decision O1 orders each pack part after the previous pack's same part (SAP SQL Anywhere Read SQL).
- Risk: medium — wrong read SQL would return wrong, duplicate or skipped rows to PostgreSQL readers; the goldens catch it before release.
