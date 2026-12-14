---
id: 7
type: story
title: "Read SQL for MySQL"
parent: "epic-gw-dialect-mysql"
covers: ["REQ-03", "REQ-14", "REQ-15", "REQ-16"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-19", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mysql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mysql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1, "10.7"]
refined: true
hitl: false
risk: medium
---

# Read SQL for MySQL

## Description

An integrator pages a MySQL table through GraphQL or OData and gets each row exactly once, with values in their canonical types; every read is one parameterized MySQL `SELECT` equal to its golden.

## Requirements

- **REQ-03 — Quoting:** The MySQL syntax shall quote an identifier in backticks and double each embedded backtick.
- **REQ-03 — Bad identifier:** IF an identifier is empty or contains U+0000, THEN the MySQL syntax shall throw `ArgumentException`.
- **REQ-03 — Parameters:** The MySQL syntax shall name parameters `@p0`, `@p1`, … with `ParameterStyle.Named`.
- **REQ-03 — Limit:** The MySQL syntax shall render the row limit as `LIMIT n` at the end of the statement.
- **REQ-03 — NULL order:** The MySQL syntax shall return no NULLS clause, so the base generator writes the `CASE` sort key for nullable columns.
- **REQ-03 — LIKE escape:** The MySQL syntax shall declare `ESCAPE '|'`, escaping `|`, `%` and `_` with the pipe.
- **REQ-03 — Never emitted:** The generated `SELECT` shall contain no `OFFSET` and no NULLS clause.
- **REQ-03 — One variant:** The MySQL pack `SyntaxFor` shall return the same syntax instance for every accepted server version.
- **REQ-03 — Core defaults:** The MySQL syntax shall keep the core defaults for `StartsWith`, `CountExpression` and `ProjectColumn`.
- **REQ-03 — Parameter capacity:** IF a statement needs more parameters than `MaxParameters`, THEN the base generator shall return `too-many-parameters`.
- **REQ-14 (OKR-2) — Golden seek SQL:** WHEN CI runs the MySQL read goldens, the golden suite shall match each keyset seek case M1–M11 byte for byte.
- **REQ-14 (OKR-2) — Pages once:** WHEN the pipeline pages 120 rows with tied sort keys through a mocked driver, the pipeline shall return each row exactly once.
- **REQ-15 — Same read SQL:** WHEN a GraphQL read and the equivalent OData read reach the MySQL pack, the pipeline shall produce byte-identical MySQL commands.
- **REQ-15 — Dry run:** WHEN a read carries `X-Dry-Run: true`, the pipeline shall return the MySQL SQL without any connection call.
- **REQ-16 — Binding:** The MySQL type mapper shall keep the core `Bind`, which sets the `DbType` from the native type.
- **REQ-16 — Reading:** WHEN the executor reads a MySQL cell, the MySQL type mapper shall return the canonical CLR value of the design type map.
- **REQ-16 — Time values:** WHEN a `time` cell is read, the MySQL type mapper shall return invariant `[-]HH:mm:ss[.f…]` text with unbounded hours.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-4 (deterministic SQL), INV-6 (native type binding), INV-19 (no values in dry run or logs), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md); implement them, do not fork them.
- Out of scope: the translators, validator, base generator and executor (core); endpoints and console (R5, R6); write SQL and execution errors (story 8); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

Golden cases run through the core golden harness over the MySQL fixture snapshot ([pipeline golden layout](../../../../arch-data-gateway/detail-design/dialects/mysql.md#pipeline-golden-layout)). `T` = `2026-12-01T00:00:00.0000000` and `S` = `2026-12-02T08:00:00.0000000` (DateTime, Kind Unspecified). The IR inputs are those of [core story 5](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md) G1–G15 where named.

### Read goldens (QueryIR input)

| ID | Type | Given (IR) | Then: exact `Main` SQL / parameters |
|---|---|---|---|
| M1 | Happy | G1: shared `orders` input, order `created_at, id` ASC, after `(T, 42)`, Limit 50 | ``SELECT `id`, `status`, `total`, `created_at` FROM `sales`.`orders` WHERE (`status` IN (@p0, @p1) AND (`total` > @p2 OR `customer_id` IS NULL)) AND `created_at` >= @p3 AND (`created_at` > @p4 OR (`created_at` = @p5 AND `id` > @p6)) ORDER BY `created_at`, `id` LIMIT 51`` / `"open"`, `"hold"`, `"100"`, `T`, `T`, `T`, `42`; `fetchRows 51` |
| M2 | Happy | G2 input (same filter, no after, Limit 2) | ``SELECT `id`, `status`, `total`, `created_at` FROM `sales`.`orders` WHERE (`status` IN (@p0, @p1) AND (`total` > @p2 OR `customer_id` IS NULL)) ORDER BY `created_at`, `id` LIMIT 3`` / `"open"`, `"hold"`, `"100"` |
| M3 | Edge | G3: Select `id,status`, no filter, default order | ``SELECT `id`, `status` FROM `sales`.`orders` ORDER BY `id` LIMIT 51`` / none |
| M4 | Edge | G4: M3 with after `(41)` | ``SELECT `id`, `status` FROM `sales`.`orders` WHERE `id` > @p0 ORDER BY `id` LIMIT 51`` / `41` |
| M5 | Edge | G5: order `created_at DESC, id ASC`, after `(T, 42)` | ``SELECT `id`, `created_at` FROM `sales`.`orders` WHERE `created_at` <= @p0 AND (`created_at` < @p1 OR (`created_at` = @p2 AND `id` > @p3)) ORDER BY `created_at` DESC, `id` LIMIT 51`` / `T, T, T, 42` |
| M6 | Edge | G6 input (order `created_at, id` ASC, all NOT NULL) with the MySQL `OrExpanded` capability | ``SELECT `id`, `created_at` FROM `sales`.`orders` WHERE `created_at` >= @p0 AND (`created_at` > @p1 OR (`created_at` = @p2 AND `id` > @p3)) ORDER BY `created_at`, `id` LIMIT 51`` / `T, T, T, 42` (no row value) |
| M7 | Edge | G7: order `shipped_at ASC` (nullable), `total DESC`, `id ASC`, after `(S, 120.00, 41)`, Limit 10 | ``SELECT `id`, `total`, `shipped_at` FROM `sales`.`orders` WHERE ((`shipped_at` > @p0 OR `shipped_at` IS NULL) OR (`shipped_at` = @p1 AND `total` < @p2) OR (`shipped_at` = @p3 AND `total` = @p4 AND `id` > @p5)) ORDER BY CASE WHEN `shipped_at` IS NULL THEN 1 ELSE 0 END, `shipped_at`, `total` DESC, `id` LIMIT 11`` / `S, S, "120", S, "120", 41` |
| M8 | Edge | G8: M7 with after `(NULL, 120.00, 41)` | ``SELECT `id`, `total`, `shipped_at` FROM `sales`.`orders` WHERE ((`shipped_at` IS NULL AND `total` < @p0) OR (`shipped_at` IS NULL AND `total` = @p1 AND `id` > @p2)) ORDER BY CASE WHEN `shipped_at` IS NULL THEN 1 ELSE 0 END, `shipped_at`, `total` DESC, `id` LIMIT 11`` / `"120", "120", 41` |
| M9 | Edge | G9 input: order `customer_id DESC` (nullable), `id ASC`, after `(7, 41)`, Limit 10 | ``SELECT `id`, `customer_id` FROM `sales`.`orders` WHERE `customer_id` <= @p0 AND (`customer_id` < @p1 OR (`customer_id` = @p2 AND `id` > @p3)) ORDER BY CASE WHEN `customer_id` IS NULL THEN 1 ELSE 0 END DESC, `customer_id` DESC, `id` LIMIT 11`` / `7, 7, 7, 41` |
| M10 | Edge | G10 input: M9 with after `(NULL, 41)` | ``SELECT `id`, `customer_id` FROM `sales`.`orders` WHERE (`customer_id` IS NOT NULL OR (`customer_id` IS NULL AND `id` > @p0)) ORDER BY CASE WHEN `customer_id` IS NULL THEN 1 ELSE 0 END DESC, `customer_id` DESC, `id` LIMIT 11`` / `41` |
| M11 | Edge | Order `customer_id ASC` (nullable), `id ASC`, after `(7, 41)`, Limit 10 (no leading bound for a nullable ASC column) | ``SELECT `id`, `customer_id` FROM `sales`.`orders` WHERE ((`customer_id` > @p0 OR `customer_id` IS NULL) OR (`customer_id` = @p1 AND `id` > @p2)) ORDER BY CASE WHEN `customer_id` IS NULL THEN 1 ELSE 0 END, `customer_id`, `id` LIMIT 11`` / `7, 7, 41` |
| M12 | Edge | G11: `Like(status, Contains, "50%_off\x")` | ``SELECT `id` FROM `sales`.`orders` WHERE `status` LIKE @p0 ESCAPE '\|' ORDER BY `id` LIMIT 51`` / `%50\|%\|_off\x%` (the backslash is not escaped) |
| M13 | Edge | G12 with the ends-with text `[x]\|`: `And[Like(status, EndsWith, "[x]\|"), Like(status, StartsWith, "o", Negate)]` | ``SELECT `id` FROM `sales`.`orders` WHERE (`status` LIKE @p0 ESCAPE '\|' AND `status` NOT LIKE @p1 ESCAPE '\|') ORDER BY `id` LIMIT 51`` / `%[x]\|\|`, `o%` |
| M14 | Happy | G13: every comparison operator, negated `In` under `Not`, `IsNull` negated | ``SELECT `id` FROM `sales`.`orders` WHERE (`total` = @p0 OR `total` <> @p1 OR `total` < @p2 OR `total` <= @p3 OR `total` >= @p4 OR NOT (`status` NOT IN (@p5)) OR `shipped_at` IS NOT NULL) ORDER BY `id` LIMIT 51`` / `"1"…"5"`, `"a"` |
| M15 | Edge | G14: Limit 50, `TotalCap 5` | ``SELECT `id` FROM `sales`.`orders` ORDER BY `id` LIMIT 6``; `fetchRows 6` |
| M16 | Happy | G15: filter `status = open`, `IncludeTotalCount` | Main ``SELECT `id` FROM `sales`.`orders` WHERE `status` = @p0 ORDER BY `id` LIMIT 51``; Count ``SELECT COUNT(*) FROM `sales`.`orders` WHERE `status` = @p0``; each `@p0 "open"` |
| M17 | Contract | M1 with servers `8.0.19`, `8.4.3-standard` and `26.10.0` (same capabilities) | All three byte-identical to M1 |

### Protocol read goldens (through the translators)

| ID | Type | Given | Then |
|---|---|---|---|
| MP1 | Happy | GraphQL AC3-1 request (core story 3): `$s=["open","hold"]`, `X-Cursor-Columns: created_at,id`, `X-Page-Size: 2` | The M2 command |
| MP2 | Happy | OData AC4-1 request (core story 4) | Byte-identical to MP1 |
| MP3 | Happy | GraphQL `{ orders(filter:{status:{contains:"50%_off"}}) { edges { node { id } } } }` | ``SELECT `id` FROM `sales`.`orders` WHERE `status` LIKE @p0 ESCAPE '\|' ORDER BY `id` LIMIT 51`` / `%50\|%\|_off%` |
| MP4 | Happy | OData `GET orders?$filter=contains(status,'50%_off')&$select=id` | Byte-identical to MP3 |

### Unit and integration cases

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| RM-1 | Happy / exceptional | Names `orders`, `Order Lines`, `ORDERS`, ``a`b``, `a"b`; then `""` and `"a\0b"` | `QuoteIdentifier` each | `` `orders` ``, `` `Order Lines` ``, `` `ORDERS` ``, ``` `a``b` ```, `` `a"b` ``; `ArgumentException` for the last two |
| RM-2 | Contract | The MySQL syntax | `ParameterName(0)`, `ParameterName(65534)`, `ParameterStyle`, `LimitClause(51, out p)`, `NullsOrdering(Asc, Last)`, `NullsOrdering(Desc, First)`, `LikeEscape` | `@p0`; `@p65534`; `Named`; `LIMIT 51` with `End`; `null`; `null`; `('\|', "ESCAPE '\|'", "\|%_")` |
| RM-3 | Contract | `ServerInfo` for 8.0.19, 8.4.3, 9.7.2, 26.10.0 | `SyntaxFor` each | The same instance (reference-equal) |
| RM-4 | Edge | An IR whose filter is one `And` over 99 `In` nodes of 500 values each (the validator maxima), MySQL caps `MaxParameters 65535` | `Generate` | Success with 49,500 parameters in one statement; with `MaxParameters 49499`, `too-many-parameters` |
| RM-5 | Happy | Real `MySqlParameter` instances (no connection) and the fixture natives | Core `Bind` for String `varchar(20)`, Int16, Int32, Int64, Decimal `decimal(12,2)`, BigDecimal `decimal(65,30)`, Single, Double, Boolean, Date, DateTime `datetime(6)`, Binary, Json | `MySqlDbType` `VarChar`, `Int16`, `Int32`, `Int64`, `NewDecimal`, `VarChar` (string value), `Float`, `Double`, `Bool`, `Date`, `DateTime`, `Blob`, `VarChar` (probe, digest MY-33); a null DateTime keeps `DateTime` with `DBNull.Value` |
| RM-6 | Edge | A scripted reader returning: `sbyte 5` (tinyint), `byte 200` (tinyint unsigned), `ushort 60000`, `uint 4000000000`, `ulong 18446744073709551615` (bigint unsigned), `ulong 1` (bit(1)), `ulong 255` (bit(8)), `TimeSpan -838:59:59` (time), `TimeSpan 01:30:00.000001` (time(6)), a `decimal(65,30)` cell, `DateTime 2026-12-01 00:00:00` (datetime), `DBNull` | `Read` each | `(short)5`; `(short)200`; `60000`; `4000000000L`; `18446744073709551615m`; `true`; `255L`; `"-838:59:59"`; `"01:30:00.000001"`; the `MySqlDecimal` text unchanged; the same `DateTime` with Kind Unspecified; `null` |
| RM-7 | Happy (INV-19) | MP1 run through the pipeline with `DryRun = true` and the MySQL pack | Run | `DryRun` outcome equal to M2; the connection factory recorded zero calls; the compiled-command JSON without values holds `@p0…@p2` with types and no value |
| RM-8 | Happy (OKR-2) | Pipeline with the R5 cursor codec ([R5 story 3](../../../../initiative-data-gateway/tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-page-with-keyset-cursors.md)) and a scripted connection over 120 `orders` rows (ids 1–120, `created_at` with 3 rows per second so ties occur), page size 50, order `created_at, id` | Request page 1, then the next pages from each `endCursor` | Pages of 50, 50 and 20 rows; `HasMore` true, true, false; page 2 binds `@p3…@p5` = row 50's `created_at` and `@p6` = its `id`; no id repeats or is skipped |
| RM-9 | Contract | The MySQL pack after this story | `Resolve(mysql, Read)`; `Resolve(mysql, Write)` | The pack; `dialect-write-not-available` (501) until story 8 ships |
| RM-10 | Contract (INV-1, INV-4) | Every golden M1–M17 and MP1–MP4 | Golden runner with `LiteralGuard` (allowing the pack's `EscapeClause`) | Passes: no value text in SQL, no `'` outside `ESCAPE '\|'`, no digit outside identifiers, markers, `THEN 1 ELSE 0` and the `LIMIT` count |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03 | M1–M17, RM-1 … RM-4, RM-9 | Exact MySQL SQL; quoting, markers, `LIMIT`, `CASE` NULL key, `ESCAPE '\|'`; one variant; parameter capacity; registry | Golden test + unit (no DB) |
| REQ-14 (OKR-2) | M1–M11 (seek cases) | Seek SQL byte-equal to the goldens | Golden test (no DB) |
| REQ-14 (OKR-2) | RM-8 | 120 rows in pages 50/50/20 with no duplicate or skipped id | Integration (mocked driver) |
| REQ-15 | MP1–MP4, RM-7 | Same SQL for equivalent GraphQL and OData requests; dry run with no driver call | Golden test + integration (no DB) |
| REQ-16 | RM-5, RM-6 | Binding by native type; canonical CLR values | Unit |
| INV-1 | RM-10 | Values only as parameters; `LIMIT` count the only literal | Golden assertion |
| INV-2 | M1–M17 | Every identifier comes from the fixture snapshot, quoted | Golden test |
| INV-4 | M17, RM-10 | Same SQL for every server version and every run | Golden assertion |
| INV-6 | RM-5 | `MySqlDbType` follows the native column type | Unit |
| INV-19 | RM-7 | No parameter value in the dry-run output | Integration |
| INV-26 | Default test command | Every case above passes with no database; the real-DB case is skipped by its trait | CI default run |
| INV-27 | Designated real-DB test RDB-MY-3 (opt-in `[Trait("Category","RealDb")]`, runs only on a DevOps environment the user designates), on MySQL 9.7 LTS and 8.4 LTS. The test creates `gw_rdb_<runId>_orders` (120 rows with NULLs in `customer_id` and `shipped_at`, a `bigint unsigned` and a `decimal(65,30)` column, a `time` value of `-838:59:59`) and runs M1, M7, M9, M11, M12 and MP3 for real; the `NO_BACKSLASH_ESCAPES` case runs only on a server whose mode DevOps configured, and the test never changes `sql_mode` | Three pages without duplicates or gaps for every order; `LIKE … ESCAPE '\|'` matches `\`, `%` and `_` literally under the default mode and under `NO_BACKSLASH_ESCAPES`; the unsigned, big decimal and `time` values read exactly. Afterwards the table is dropped and Q-MY-TAB `SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw\|_rdb\|_<runId>\|_%' ESCAPE '\|'` returning 0 is reported as the cleanup evidence | Real-DB test (opt-in) |

Verify: Golden tests fix the MySQL read SQL for every seek case and version, the GraphQL and OData examples give the same SQL, and a mocked driver pages 120 rows with no duplicate or skipped row.

## References

- parent — [epic-gw-dialect-mysql](../epic-gw-dialect-mysql.md), section Requirements
- design — [MySQL dialect design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#syntax-per-area), sections Syntax per area, Type map, [Read contract](../../../../arch-data-gateway/detail-design/dialects/mysql.md#read-contract) and [Pipeline golden layout](../../../../arch-data-gateway/detail-design/dialects/mysql.md#pipeline-golden-layout)
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form), section Per-dialect seek form
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#generated-sql-examples), [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams)
- research — [MySQL dialect digest](../../../../research-data-gateway/digests/dialect-mysql.md) (MY-1 … MY-9, MY-24, MY-25, MY-33, MY-34)
- sibling — [core story 5](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md) (G1–G15 inputs), [core story 8](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) (golden format), [Read SQL for MariaDB](../../epic-gw-dialect-mariadb/tickets/story-read-sql-mariadb.md) (reuses these goldens)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#cleanup-evidence-queries), RDB-MY-3, Q-MY-TAB

## Notes

- Waits on 1 (Analyze), `3.5` (base read generator), `3.8` (golden harness), `6.3` (cursor codec, RM-8) and `11.7` (PostgreSQL Read SQL, Decision O1 order) because: these entry pins are the real prerequisites of the cases above.
- Decision: 2026-12-14 (Decision P1). Replaces former stories 2 and 4 (GraphQL and OData reads); both protocols reach the generator as the same QueryIR, so one story tests the read syntax once.
- Decision: 2026-12-14 (MariaDB reuse). The MariaDB pack inherits every read member of this story and runs its read and protocol goldens unchanged through `GoldenSuite.Folder` sub-paths, so these golden files must not fork.
- Decision: 2026-12-14 (OKR-2 owner). This story owns the MySQL golden seek SQL measurement of OKR-2 (PRD OKR row, "each dialect pack's Read SQL story").
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#syntax-per-area), LIKE escape row). `ESCAPE '|'` replaces the backslash because a pipe means the same in every `sql_mode`; the core `LiteralGuard` accepts the declared clause.
- Decision: 2026-12-14 (source: [05](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form) and the design Seek row). No row-value seek: MySQL row constructors may not use an index range (MY-8).
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#type-map--native-type--snapshot-type--graphql--edm), Type map). `datetime` and `timestamp` both map to DateTime, read and bound without conversion.
- Assumption: R5 cursor values for `created_at` decode to DateTime from the MySQL fixture column, so RM-8 binds DateTime values.
- Risk: medium — a wrong seek or escape returns duplicate, skipped or wrong rows to integrators, but every case is golden-tested.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
