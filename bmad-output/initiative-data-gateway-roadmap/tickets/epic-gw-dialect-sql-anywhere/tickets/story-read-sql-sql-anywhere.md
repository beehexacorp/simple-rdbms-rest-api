---
id: 7
type: story
title: "Read SQL for SAP SQL Anywhere"
parent: "epic-gw-dialect-sql-anywhere"
covers: ["REQ-03", "REQ-05"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-15", "INV-19", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-anywhere.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-anywhere.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1]
refined: true
hitl: false
risk: high
---

# Read SQL for SAP SQL Anywhere

## Description

Every validated read from GraphQL or OData becomes one parameterized SAP SQL Anywhere query with a keyset seek, and each value is bound and read by its native type in both driver modes. Page sequences return each row exactly once.

## Requirements

Syntax values, binding and reading rules live in the [dialect design, Syntax per area](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#syntax-per-area) and [Type map](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#type-map--native-type--snapshot-type--graphql--edm); the members are in [Pack contracts, Read part](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#read-part-story-7).

- **REQ-03 — Quoting:** The SQL syntax shall quote each identifier in double quotes.
- **REQ-03 — Quote character:** IF an identifier contains `"`, THEN the SQL syntax shall throw `InvalidOperationException`.
- **REQ-03 — Parameters:** The SQL syntax shall render each parameter as a positional `?`, so the core names them `p0`, `p1`, … in text order.
- **REQ-03 — Limit:** The SQL syntax shall render the row limit as `TOP n` after the `SELECT` keyword.
- **REQ-03 — NULL order:** The SQL syntax shall return no NULL-ordering clause, so the base generator emits the `CASE` sort key.
- **REQ-03 — LIKE escape:** The SQL syntax shall escape `\`, `%`, `_` and `[` in LIKE values and declare the clause `ESCAPE '\\'`.
- **REQ-03 — Closing bracket:** The SQL syntax shall leave `]` unescaped in LIKE values.
- **REQ-03 — LIKE length:** IF an escaped LIKE pattern exceeds 126 bytes, THEN the core generator shall return 400 `query-too-complex` without generating SQL.
- **REQ-03 — Core defaults:** The SQL syntax shall keep the core defaults for `startsWith`, the count expression and the column projection.
- **REQ-03 — Never emitted:** The SQL syntax shall never emit `START AT`, `LIMIT`, `OFFSET`, `NULLS FIRST`, `NULLS LAST` or a row-value comparison.
- **REQ-03 — Version variant:** WHEN the server major version is 17 or more, the dialect pack shall return the one SAP SQL Anywhere 17 syntax.
- **REQ-03 — Binding:** The type mapper shall bind each value with the database type of the dialect design binding rules.
- **REQ-03 — ODBC offsets:** WHILE the pack runs in ODBC mode, the type mapper shall bind a `DateTimeOffset` value as the string `yyyy-MM-dd HH:mm:ss.ffffffzzz`.
- **REQ-03 — Null values:** The type mapper shall bind a null value as `DBNull.Value`.
- **REQ-03 — Reading:** The type mapper shall convert each read value as the dialect design reading rules state.
- **REQ-03 — Protocols:** WHEN a GraphQL read and its equivalent OData read reach the pack, the core pipeline shall produce byte-identical SAP SQL Anywhere commands.
- **REQ-03 — Dry run:** IF a read carries `X-Dry-Run: true`, THEN the core pipeline shall return the SQL and parameter types without a driver call.
- **REQ-05 (OKR-2) — Golden seek SQL:** WHEN the default test command runs, the golden suite shall compare the SAP SQL Anywhere seek SQL of each core read case with its golden.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-4 (deterministic SQL), INV-6 (native type binding), INV-15 (dry run), INV-19 (no secret exposure), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) (implement them, do not fork them).
- Out of scope: other dialects; the translators, validator, base generator and executor (core pipeline); endpoints and console (R5, R6); write forms and execution errors (story 8); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Goldens

Read goldens in the core golden format ([core story 8](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md)), run as the dialect design [Golden files and runner](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#golden-files-and-runner) state, over the story 1 fixture snapshot (`orders`: `id` bigint, `customer_id` bigint null, `status` varchar(20), `total` numeric(12,2), `created_at` and `shipped_at` timestamp with time zone, `shipped_at` null). Inputs RS1–RS15 are the core read goldens G1–G15 ([core story 5](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md)) as `queryir` cases. `T` = `2026-12-01T00:00:00Z`, `S` = `2026-12-03T10:00:00Z`. Parameters are named `p0`, `p1`, … in text order.

| ID | Input | Expected SQL | Parameters (type, native, value) |
|---|---|---|---|
| RS1 | G1: shared `orders`, after `(T, 42)`, Limit 50 | `SELECT TOP 51 "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (?, ?) AND ("total" > ? OR "customer_id" IS NULL)) AND "created_at" >= ? AND ("created_at" > ? OR ("created_at" = ? AND "id" > ?)) ORDER BY "created_at", "id"` | `p0` String varchar(20) `open`, `p1` `hold`, `p2` Decimal numeric(12,2) `100`, `p3`–`p5` DateTimeOffset timestamp with time zone `T`, `p6` Int64 bigint `42`; `fetchRows 51` |
| RS2 | G2: the 03/04 example IR, Limit 2, no after | `SELECT TOP 3 "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (?, ?) AND ("total" > ? OR "customer_id" IS NULL)) ORDER BY "created_at", "id"` | `p0`–`p2` as RS1; `fetchRows 3` |
| RS3 | G3: `id, status`, no filter | `SELECT TOP 51 "id", "status" FROM "sales"."orders" ORDER BY "id"` | none |
| RS4 | G4: RS3 after `(41)` | `SELECT TOP 51 "id", "status" FROM "sales"."orders" WHERE "id" > ? ORDER BY "id"` | `p0` Int64 bigint `41` |
| RS5 | G5: order `created_at DESC, id`, after `(T, 42)` | `SELECT TOP 51 "id", "created_at" FROM "sales"."orders" WHERE "created_at" <= ? AND ("created_at" < ? OR ("created_at" = ? AND "id" > ?)) ORDER BY "created_at" DESC, "id"` | `T`, `T`, `T`, `42` |
| RS6 | G6: order `created_at, id`, after `(T, 42)` (the core row-value case; SQL Anywhere is `OrExpanded`) | `SELECT TOP 51 "id", "created_at" FROM "sales"."orders" WHERE "created_at" >= ? AND ("created_at" > ? OR ("created_at" = ? AND "id" > ?)) ORDER BY "created_at", "id"` | `T`, `T`, `T`, `42` |
| RS7 | G7: order `shipped_at ASC, total DESC, id`, after `(S, 120.00, 41)`, Limit 10 | `SELECT TOP 11 "id", "total", "shipped_at" FROM "sales"."orders" WHERE (("shipped_at" > ? OR "shipped_at" IS NULL) OR ("shipped_at" = ? AND "total" < ?) OR ("shipped_at" = ? AND "total" = ? AND "id" > ?)) ORDER BY CASE WHEN "shipped_at" IS NULL THEN 1 ELSE 0 END, "shipped_at", "total" DESC, "id"` | `S`, `S`, `120`, `S`, `120`, `41` |
| RS8 | G8: RS7 after `(NULL, 120.00, 41)` | `SELECT TOP 11 "id", "total", "shipped_at" FROM "sales"."orders" WHERE (("shipped_at" IS NULL AND "total" < ?) OR ("shipped_at" IS NULL AND "total" = ? AND "id" > ?)) ORDER BY CASE WHEN "shipped_at" IS NULL THEN 1 ELSE 0 END, "shipped_at", "total" DESC, "id"` | `120`, `120`, `41` |
| RS9 | G9: order `customer_id DESC, id`, after `(7, 41)`, Limit 10 | `SELECT TOP 11 "id", "customer_id" FROM "sales"."orders" WHERE "customer_id" <= ? AND ("customer_id" < ? OR ("customer_id" = ? AND "id" > ?)) ORDER BY CASE WHEN "customer_id" IS NULL THEN 1 ELSE 0 END DESC, "customer_id" DESC, "id"` | `7`, `7`, `7`, `41` (Int64 bigint) |
| RS10 | G10: RS9 after `(NULL, 41)` | `SELECT TOP 11 "id", "customer_id" FROM "sales"."orders" WHERE ("customer_id" IS NOT NULL OR ("customer_id" IS NULL AND "id" > ?)) ORDER BY CASE WHEN "customer_id" IS NULL THEN 1 ELSE 0 END DESC, "customer_id" DESC, "id"` | `41` |
| RS11 | G11: `Like(status, Contains, "50%_off\x")` | `SELECT TOP 51 "id" FROM "sales"."orders" WHERE "status" LIKE ? ESCAPE '\\' ORDER BY "id"` | `p0` String varchar(20) `%50\%\_off\\x%` |
| RS12 | G12: `And[Like(status, EndsWith, "[x]"), Like(status, StartsWith, "o", Negate)]` | `SELECT TOP 51 "id" FROM "sales"."orders" WHERE ("status" LIKE ? ESCAPE '\\' AND "status" NOT LIKE ? ESCAPE '\\') ORDER BY "id"` | `%\[x]`, `o%` (`]` not escaped) |
| RS13 | G13: every comparison, `Not(In(…, Negate))`, `IsNull(…, Negate)` | `SELECT TOP 51 "id" FROM "sales"."orders" WHERE ("total" = ? OR "total" <> ? OR "total" < ? OR "total" <= ? OR "total" >= ? OR NOT ("status" NOT IN (?)) OR "shipped_at" IS NOT NULL) ORDER BY "id"` | `1`, `2`, `3`, `4`, `5` (Decimal numeric(12,2)), `a` (String varchar(20)) |
| RS14 | G14: Limit 50, `TotalCap 5` | `SELECT TOP 6 "id" FROM "sales"."orders" ORDER BY "id"` | none; `fetchRows 6` |
| RS15 | G15: `status = open`, `IncludeTotalCount` | Main `SELECT TOP 51 "id" FROM "sales"."orders" WHERE "status" = ? ORDER BY "id"`; Count `SELECT COUNT(*) FROM "sales"."orders" WHERE "status" = ?` | each `p0` `open` |
| RS16 | `sales.customers` (no PK, unique `email`): select `email, full name`, Limit 50 | `SELECT TOP 51 "email", "full name" FROM "sales"."customers" ORDER BY "email"` | none |
| RS17 | `sales.all_types`: select `c_integer, c_tinyint`, filter `c_tinyint = 7 and c_unsigned_bigint = 18446744073709551615 and c_numeric_40 = 1234567890123456789012345678901234.5 and c_date = 2026-12-14 and c_time = 09:00:00 and c_uniqueidentifier = 3f2504e0-4f89-11d3-9a0c-0305e82c3301` | `SELECT TOP 51 "c_integer", "c_tinyint" FROM "sales"."all_types" WHERE ("c_tinyint" = ? AND "c_unsigned_bigint" = ? AND "c_numeric_40" = ? AND "c_date" = ? AND "c_time" = ? AND "c_uniqueidentifier" = ?) ORDER BY "c_integer"` | `Int16` tinyint `7`; `Decimal` unsigned bigint `18446744073709551615`; `BigDecimal` numeric(40,1) `"1234567890123456789012345678901234.5"`; `Date` date `2026-12-14`; `Time` time `09:00:00`; `Guid` uniqueidentifier |
| RP1 | GraphQL: the [03 read example](../../../../arch-data-gateway/detail-design/03-graphql.md#request--response-examples) (core AC3-1), `X-Cursor-Columns: created_at,id`, `X-Page-Size: 2` | RS2 SQL | RS2 |
| RP2 | OData: the [04 example](../../../../arch-data-gateway/detail-design/04-odata.md#example) (core AC4-1), `Prefer: odata.maxpagesize=2` | Byte-identical to RP1 | RS2 |
| RP3 | GraphQL: RP1 with `after: "tok-42"` (core AC3-2) | `SELECT TOP 3 "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (?, ?) AND ("total" > ? OR "customer_id" IS NULL)) AND "created_at" >= ? AND ("created_at" > ? OR ("created_at" = ? AND "id" > ?)) ORDER BY "created_at", "id"` | RS1 values; `fetchRows 3` |
| RP4 | OData: RP2 with `$skiptoken=tok-42` (core AC4-2) | Byte-identical to RP3 | RS1 values |

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| SAR-1 REQ-03 Quoting, Parameters, Limit, NULL order, LIKE escape, Closing bracket, Core defaults, Never emitted, Protocols; INV-4 | Golden cases RS1–RS17 and RP1–RP4 | Each compiled command equals its golden byte for byte | Golden test (no DB) |
| SAR-2 INV-1, INV-2 | Every read golden through the core literal guard with the pack's declared `ESCAPE '\\'` clause | No parameter value in the SQL; no `'` apart from `ESCAPE '\\'`; the only digits outside identifiers are the `TOP` count and `THEN 1 ELSE 0`; every identifier is a quoted snapshot name | Golden test (no DB) |
| SAR-3 REQ-03 Quoting, Quote character, Parameters, Limit, NULL order | `QuoteIdentifier("full name")`; `QuoteIdentifier("a\"b")`; `ParameterName(0)`, `ParameterName(9)`; `LimitClause(1001)`; NULL ordering for the 4 combinations | `"full name"`; `InvalidOperationException`; `?` twice; `TOP 1001` after `SELECT`; no clause four times | Unit |
| SAR-4 REQ-03 Version variant | `SyntaxFor` with `17.0.0.1000`, `17.0.11.7058`, `18.0.0.1` | The same SAP SQL Anywhere 17 syntax instance each time | Unit |
| SAR-5 REQ-03 Binding, Null values; INV-6 | Every snapshot type with its fixture native type, provider mode | Database type, size, precision, scale and value per the design binding rules; `varchar(20)` → `AnsiString` size 20; `nvarchar(100)` → `String` size 100; `numeric(40,1)` → `Decimal` 40/1 with a string value; null → `DBNull.Value` | Unit (mocked driver) |
| SAR-6 REQ-03 ODBC offsets | `DateTimeOffset` `2026-12-01T07:00:00+07:00` in ODBC mode; then provider mode | ODBC: `AnsiString` `2026-12-01 07:00:00.000000+07:00`; provider: `DateTimeOffset`, same value | Unit (mocked driver) |
| SAR-7 REQ-03 Reading | A reader double returning `(byte)7`, `(ushort)7`, `(uint)7`, `(ulong)18446744073709551615`, `DateTime 2026-12-14`, `TimeSpan 09:00`, ODBC string `2026-12-01 07:00:00.000000+07:00`, `DBNull`; a `decimal 1201` for a bigint column | `short 7`, `int 7`, `long 7`, `decimal 18446744073709551615`, `DateOnly`, `TimeOnly`, `DateTimeOffset +07:00`, `null`; `long 1201` | Unit (mocked driver) |
| SAR-8 REQ-05 (OKR-2) | Scripted connection with 120 `orders` rows sorted by `id` for the RS3- and RS4-shaped SQL; page size 50; pages through the R5 cursor codec until no more rows | Pages of 50, 50 and 20 rows; no duplicate or skipped `id`; each command starts with `SELECT TOP 51` | Integration (mocked driver) |
| SAR-11 REQ-05 (OKR-2) | Seek goldens RS1, RS4–RS10, RP3, RP4 | Each equals its golden, OR-expanded with the leading bound and the `CASE` NULL key | Golden test (no DB) |
| SAR-9 REQ-03 Dry run; INV-15, INV-19 | RP1 with `X-Dry-Run: true` | Dry-run outcome with RS2 SQL, parameter names and types, no values; zero driver calls | Integration (mocked driver) |
| SAR-10 REQ-03 LIKE length | A `Contains` value whose escaped pattern is 126 bytes; then 127 bytes | 126: the RS11 form, value not truncated; 127: 400 `query-too-complex`, no SQL, no driver call | Unit |
| INV-26 | The default test command | Every case above runs with no database; the real-DB case is skipped | CI run |
| INV-27 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates): the test creates `gw_test_sa.orders` (with `numeric(38,6)` and `numeric(127,0)` columns) with 120 rows, 10 with `shipped_at` null, on SAP SQL Anywhere 17, once per available driver mode | Pages by `id` and by `shipped_at, total DESC, id` return the mocked run's rows with no duplicates; NULLs sort first in ascending order; `?` binds in order; `ESCAPE '\\'` matches literal `%`, `_` and `[`; a `timestamp with time zone` value round-trips through ODBC; both `numeric` values read back exactly (SA-RDB-8); a 130-byte pattern's behaviour is recorded; afterwards the test drops the table and user `gw_test_sa`, confirms a `SYS.SYSUSER` count of 0, and reports the removal | Real-DB test (opt-in) |

Verify: The SAP SQL Anywhere read goldens (`SELECT TOP n`, positional `?`, `CASE` NULL keys, `ESCAPE '\\'`) pass with no database, the GraphQL and OData examples produce the same SQL with and without a cursor, and a mocked driver pages 120 rows with no duplicate or skipped row.

## References

- parent — [epic-gw-dialect-sql-anywhere](../epic-gw-dialect-sql-anywhere.md), section Requirements
- design — [dialects/sql-anywhere.md](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#syntax-per-area), sections Syntax per area, Type map, Pack contracts (Read part), Testing
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), section Dialect pack
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#binding-rules-decision-2026-12-12), section Binding rules
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form), section Per-dialect seek form
- research — [SAP SQL Anywhere dialect digest](../../../../research-data-gateway/digests/dialect-sql-anywhere.md#syntax-per-area), section Syntax per area
- story — [core story 5](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md), [core story 8](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md), [R5 story 3](../../../../initiative-data-gateway/tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-page-with-keyset-cursors.md), [Read SQL for Firebird](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-read-sql-firebird.md)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#sap-sql-anywhere), section 2 (SA-RDB-4, SA-RDB-5, SA-RDB-8)

## Notes

- Decision: 2026-12-14 (Decision P1). Replaces former stories 2 and 4, the GraphQL and OData read stories of Decision O3; ids 2 and 4 are not reused.
- Decision: 2026-12-14 (source: research digest, claims SA-Q1, SA-P1, SA-L1, SA-K1, SA-N1, SA-E1, SA-E2, SA-D4). The provider takes positional `?` only; the 17 `ORDER BY` grammar has no `NULLS FIRST/LAST` and NULL sorts first, so the pack uses the `CASE` key; row-value comparison is undocumented, so the seek is OR-expanded; one version variant.
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Syntax per area, LIKE escape). `]` is not escaped, because SQL Anywhere allows the escape character only before `%`, `_`, `[` or itself; core story 5 leaves the set to the pack.
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Type map, binding paragraph). `char` family values bind as `AnsiString` to keep index use; `nchar` family values bind as `String`.
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Error map). The schema-drift SQLCODEs are mapped by story 8; until it ships, a read on a drifted schema returns `database-error`.
- Decision: 2026-12-14 (P1 consolidation, source: dialects/sql-anywhere.md, Decisions and open items). The core literal guard accepts the declared escape clause; patterns over 126 bytes return `query-too-complex`; `numeric(p > 28)` reads through the read override, and SA-RDB-8 decides the projection cast fallback, which would change the goldens that project such a column.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver; the real-DB case runs only on a DevOps environment the user designates and never blocks the story.
- Waits on 1 (Analyze) because: the goldens use the story 1 fixture snapshot and type mapper.
- Waits on 3.5 (core read SQL) because: the pack's read parts plug into the base read generator.
- Waits on 3.8 (core end to end on a fake pack) because: the goldens run in the core golden harness.
- Waits on 6.3 (R5 keyset cursors) because: SAR-8 pages through the R5 cursor codec.
- Waits on 9.7 (Read SQL for Firebird) because: Decision O1 builds each Firebird reference part before the same SAP SQL Anywhere part.
- Risk: high — a wrong seek or NULL order skips or repeats rows on every page an SAP SQL Anywhere customer reads.
- Extra check: a reviewer walks RS7–RS10 by hand against SA-N1 (NULL sorts first in ascending order) and the 05 seek rules.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
