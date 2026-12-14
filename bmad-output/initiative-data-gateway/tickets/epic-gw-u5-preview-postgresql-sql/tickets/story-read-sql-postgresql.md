---
id: 7
type: story
title: "Read SQL for PostgreSQL"
parent: epic-gw-u5-preview-postgresql-sql
covers: ["E05-REQ-09", "E05-REQ-10"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-15", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: ["19.4", 4, 5]
refined: true
hitl: false
risk: medium
---

# Read SQL for PostgreSQL

## Description

A developer previews a GraphQL or OData read on a PostgreSQL connection and sees the same exact, parameterized PostgreSQL `SELECT` for both protocols, with the keyset seek in PostgreSQL's row-value or OR-expanded form. Golden tests fix that SQL on PostgreSQL 19, 18 and 12 with no database.

## Requirements

- **E05-REQ-09 — Quoting:** The PostgreSQL pack shall quote each identifier in double quotes, doubling every embedded double quote.
- **E05-REQ-09 — Bad identifier:** IF an identifier is empty or contains NUL, THEN the PostgreSQL pack shall refuse it with `ArgumentException`.
- **E05-REQ-09 — Markers:** The PostgreSQL pack shall name the parameter at position i `@p{i}`.
- **E05-REQ-09 — Limit:** The PostgreSQL pack shall render the row limit as `LIMIT n` at the end of the statement.
- **E05-REQ-09 — NULL order:** WHEN the core generator orders by a nullable column, the PostgreSQL pack shall render `NULLS FIRST` or `NULLS LAST`.
- **E05-REQ-09 — LIKE escape:** The PostgreSQL pack shall escape `\`, `%` and `_` in a LIKE pattern with a backslash.
- **E05-REQ-09 — No ESCAPE clause:** The PostgreSQL pack shall leave the text after a LIKE parameter empty.
- **E05-REQ-09 — Row-value seek:** WHEN every cursor key is NOT NULL and all directions are equal, the core generator shall render a row-value seek for PostgreSQL.
- **E05-REQ-09 — OR-expanded seek:** WHEN a cursor key is nullable or the directions differ, the core generator shall render the OR-expanded seek for PostgreSQL.
- **E05-REQ-09 — No literals:** The core generator shall emit no `OFFSET`, no `'` and no literal other than the `LIMIT` row count for PostgreSQL.
- **E05-REQ-09 — Parameter capacity:** IF a statement needs more parameters than the PostgreSQL maximum of 65,535, THEN the core generator shall return `too-many-parameters`.
- **E05-REQ-09 — Version variants:** WHEN the server is PostgreSQL 12 to 19, the PostgreSQL pack shall return the same syntax variant.
- **E05-REQ-09 — Protocol pairs:** WHEN equivalent GraphQL and OData reads are dry-run through the core pipeline, the pipeline shall produce byte-identical PostgreSQL commands.
- **E05-REQ-09 — Dry run:** IF a read carries a dry run, THEN the core pipeline shall return the PostgreSQL SQL without any call to the database.
- **E05-REQ-09 — Registered parts:** WHEN this story ships, the PostgreSQL pack shall declare the Read part.
- **E05-REQ-10 (OKR-2) — Golden seek SQL:** WHEN CI runs, the PostgreSQL read goldens shall match the exact row-value and OR-expanded seek SQL on 19, 18 and 12.

The syntax pieces and the seek forms are in the [PostgreSQL design](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#syntax-per-area) ([Version variants](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#version-variants-syntaxforserverinfo)) and in [05 per-dialect seek form](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form).

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-4 (deterministic SQL), INV-15 (dry run), INV-19 (no secret exposure: no values in dry run output or logs)
- Must not change: the neutral contracts of [13a](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md) (implement them, do not fork them); the legacy service under `src/SimpleRDBMSRestfulAPI` (INV-25).
- Out of scope: other dialects; the translators, validator, base generator and dry-run pipeline (stories 21.1–21.5); parameter binding, cell reading and mocked-driver execution (story 22.2); endpoints and console (stories 21.6, 21.8 and 21.9); write SQL and execution errors (story 23.3); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

### Read goldens (QueryIR input)

Every case is a story 21.5 golden of kind `queryir` over the core fixture snapshot (`sales.orders`, default schema `sales`); file layout in the [design Testing section](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles). The `server` is `{"productVersion":"19.0","version":"19.0","capabilities": <AC6-1 capabilities>}` unless stated (PostgreSQL 19 first, Decision P3). `T` = `2026-12-01T00:00:00.0000000+00:00`, `S` = `2026-12-02T08:00:00.0000000+00:00`. Parameters are listed as values; their names are `@p0…` in order and their types and natives come from the fixture columns. The IR inputs are the same as the story 21.4 goldens G1–G15 where named.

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
| P1 | Happy | GraphQL AC3-1 request (story 21.2): `$s=["open","hold"]`, `X-Cursor-Columns: created_at,id`, `X-Page-Size: 2` | The R2 command |
| P2 | Happy | OData AC4-1 request (story 21.3) | Byte-identical to P1 |
| P3 | Happy | GraphQL AC3-2 (`after: "tok-42"`, `orderBy: [{created_at: ASC}]`) | `SELECT "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (@p0, @p1) AND ("total" > @p2 OR "customer_id" IS NULL)) AND ("created_at", "id") > (@p3, @p4) ORDER BY "created_at", "id" LIMIT 3` / `"open"`, `"hold"`, `"100"`, `T`, `42` |
| P4 | Happy | OData AC4-2 (`$skiptoken=tok-42`) | Byte-identical to P3 |
| P5 | Happy | GraphQL `{ orders(filter:{status:{contains:"50%_off"}}) { edges { node { id } } } }` | `SELECT "id" FROM "sales"."orders" WHERE "status" LIKE @p0 ORDER BY "id" LIMIT 51` / `%50\%\_off%` |
| P6 | Happy | OData `GET orders?$filter=contains(status,'50%_off')&$select=id` | Byte-identical to P5 |
| P7 | Edge | OData AC4-7 (`$top=5&$count=true`, `Prefer: odata.maxpagesize=2`) | Main `SELECT "id", "customer_id", "status", "total", "created_at", "shipped_at" FROM "sales"."orders" ORDER BY "id" LIMIT 3`; Count `SELECT COUNT(*) FROM "sales"."orders"` |

### Unit and dry-run cases

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC7-1 | Happy / exceptional | Names `orders`, `Order Lines`, `ORDERS`, `a"b`; then `""` and `"a\0b"` | `QuoteIdentifier` each | `"orders"`, `"Order Lines"`, `"ORDERS"`, `"a""b"`; `ArgumentException` for the last two |
| AC7-2 | Contract | `PostgreSqlSyntax` | Call `ParameterName(0)`, `ParameterName(65534)`, `ParameterStyle`, `LimitClause(51, out p)`, `NullsOrdering(Asc, Last)`, `NullsOrdering(Desc, First)`, `LikeEscape` | `@p0`; `@p65534`; `Named`; `LIMIT 51` with `End`; `NULLS LAST`; `NULLS FIRST`; `('\\', "", "\\%_")` |
| AC7-3 | Contract | `ServerInfo` for 12.22, 15.20, 18.1, 19.0 | `SyntaxFor` each | The same instance (reference-equal) |
| AC7-4 | Edge | An IR whose filter is one `And` over 99 `In` nodes of 500 values each (100 nodes and 500 values, the validator maxima), server caps `maxParameters 65535` | `Generate` | Success with 49,500 parameters in one statement (below Npgsql's 65,535); with `maxParameters 49499`, `too-many-parameters` |
| AC7-9 | Happy (INV-15, INV-19) | P1 run through `QueryPipeline` with `DryRun = true` and the PostgreSQL pack | `RunAsync` | `DryRun` outcome equal to R2; the connection factory recorded zero calls; `CompiledCommandJson.Write(cmd, includeValues: false)` holds `@p0…@p2` with types and no value |
| AC7-11 | Contract | `PostgreSqlDialectPack` after this story | `Resolve(postgresql, Read)`; `Resolve(postgresql, Write)` | The pack; `dialect-write-not-available` (501) until story 23.3 ships |
| AC7-12 | Contract (INV-1) | Every golden R1–R18 and P1–P7 | `GoldenCaseRunner` with `LiteralGuard` | Passes: no value text in SQL, no `'`, no digit outside identifiers, markers and the `LIMIT` count |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E05-REQ-09 Quoting, Bad identifier, Markers, Limit, NULL order, LIKE escape, No ESCAPE clause | AC7-1, AC7-2; R9–R13 | Syntax members and their SQL | Unit + golden test (no DB) |
| E05-REQ-09 Row-value seek, OR-expanded seek | R1, R4–R11 | Row-value and OR-expanded seeks | Golden test (no DB) |
| E05-REQ-09 No literals | AC7-12 | Literal guard passes on every golden | Golden assertion |
| E05-REQ-09 Parameter capacity | AC7-4, R17 | 49,500 parameters in one statement; `too-many-parameters` over the cap | Unit |
| E05-REQ-09 Version variants | AC7-3, R18 | One variant for 12–19 | Unit + golden test |
| E05-REQ-09 Protocol pairs | P1–P7 | Same SQL for equivalent GraphQL and OData requests | Golden test (no DB) |
| E05-REQ-09 Dry run | AC7-9 | Dry-run SQL with zero driver calls | Integration (no DB) |
| E05-REQ-09 Registered parts | AC7-11 | `Read` resolves; `Write` returns 501 until story 23.3 | Unit |
| E05-REQ-10 (OKR-2) Golden seek SQL | R1, R4–R11, R18 | Exact seek SQL on 19, 18.7 and 12.22 | Golden test (no DB) |
| INV-1 | AC7-12 | Values only as parameters | Golden assertion |
| INV-2 | AC7-1, R1–R18 | Identifiers quoted from the fixture snapshot | Unit + golden test |
| INV-4 | R1–R18, P1–P7 | Byte-identical SQL and parameters for the same input | Golden test |
| INV-15, INV-19 | AC7-9 | Dry run with no target call; no value in the compiled command output | Integration (no DB) |
| E05-REQ-09 Protocol pairs, Dry run; E05-REQ-10 (OKR-2); INV-15 (console) | On the Playground GraphQL tab of the analyzed PostgreSQL connection `sales-pg` (mocked Npgsql driver, no database), Dry run on, page size 2, `X-Cursor-Columns: created_at,id`: Run the 03 read example with `s = ["open","hold"]` | The SQL preview shows exactly `SELECT "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (@p0, @p1) AND ("total" > @p2 OR "customer_id" IS NULL)) ORDER BY "created_at", "id" LIMIT 3` (golden R2) and the parameter table `@p0` String `varchar(20)`, `@p1` String `varchar(20)`, `@p2` Decimal `decimal(12,2)`; the driver spy records zero calls | Console (Playwright), accepted through story 21.8 |

Verify: Golden tests fix the PostgreSQL SQL and parameters for the shared orders QueryIR and the 05 seek cases on 19, 18 and 12, and the example GraphQL queries and the equivalent OData URLs produce the same PostgreSQL SQL, all with no database. Accepted in the console through story 21.8 (Developers preview a GraphQL read's PostgreSQL SQL in the playground): on the GraphQL tab of `sales-pg` with Dry run on, page size 2 and `X-Cursor-Columns: created_at,id`, the 03 read example previews exactly the golden R2 SQL with its parameter table.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md, sections [Syntax per area](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#syntax-per-area), [Version variants](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#version-variants-syntaxforserverinfo), [Generated SQL examples](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#generated-sql-examples) and [Testing](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md, section [Per-dialect seek form](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md, section [Dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md, claims PG-01 … PG-06, NP-06 ([digest](../../../../research-data-gateway/digests/dialect-postgresql.md))
- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md, section [OKRs](../../../../prd-data-gateway/prd-data-gateway.md#okrs) (OKR-2: golden seek SQL per dialect with mocked drivers)
- sibling — [story 21.4](story-generate-read-sql.md) (G1–G15 inputs), [story 21.5](story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) (golden format and harness), [story 21.8](story-developers-preview-a-graphql-reads-postgresql-sql-in-the-playground.md) (console acceptance)
- story — [story 22.2: Execute PostgreSQL reads with the mocked driver](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-execute-postgresql-reads-with-the-mocked-driver.md) (binding, reading and paging through the mocked driver)

## Notes

- Decision: 2026-12-14 (Decision Z4; [spine Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), U5 and U6). Split of old Read SQL for PostgreSQL (old E11 story 7): this story keeps the golden SQL part (read and protocol goldens, syntax members, dry run, the Read part and the OKR-2 seek goldens E05-REQ-10).
- Decision: 2026-12-14 (Decision Z4, split). The mocked-driver execution part moved to [story 22.2](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-execute-postgresql-reads-with-the-mocked-driver.md): the `Native binding`, `Enum binding`, `UTC timestamps`, `Big decimals`, `Typed null`, `Test doubles`, `Reading`, `Text results` and `Each row once` (OKR-2) lines, cases AC7-5 … AC7-8 and AC7-10, INV-6, the binding and schema-drift Notes and real-DB claim R7-PG-3. Ids AC7-5 … AC7-8 and AC7-10 are not reused here.
- Decision: 2026-12-14 (Decision Z4). Built in U5; its unit and golden tests move it to review, and it is done when the console check of story 21.8 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (Decision Z3). PostgreSQL is the release-1 reference dialect and the first pack; this part no longer waits on a previous pack's Read SQL part.
- Decision: 2026-12-14 (Decision P1). Replaces former stories 2 and 4, the GraphQL and OData read stories of Decision O3: after translation both protocols reach the generator as the same QueryIR, so one story writes and tests the read syntax once ([13](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#why-this-document-exists)); ids 2 and 4 are not reused.
- Decision: 2026-12-14 (source: PostgreSQL design, [Syntax per area](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#syntax-per-area), Param and LIKE rows; digest NP-06, PG-05). Named markers `@p0`, not positional `$1`, because Npgsql refuses to mix styles and the core executor always names parameters. No `ESCAPE` clause: backslash is PostgreSQL's default LIKE escape, so the SQL holds no `'\'` literal and does not depend on `standard_conforming_strings`; the core renders nothing after the LIKE parameter when the escape clause is empty (story 21.4).
- Decision: 2026-12-14 (source: PostgreSQL design, [Open questions](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#open-questions)). `json` and `jsonb` filters are limited to `isNull` by core validator rule V6, so no PostgreSQL JSON operator is generated.
- Decision: 2026-12-14 (Decision P3, user). PostgreSQL 19 is the first acceptance target: the golden `server` is 19.0, and R18 reruns R1 on the supported variants 18.7 and 12.22 (12 stays the minimum). The PostgreSQL 19 release notes (accessed 2026-12-14) list no change to the read constructs emitted here.
- Decision: 2026-12-14 (OKR-2, PRD OKRs row). This story owns the PostgreSQL golden seek SQL measurement of OKR-2 (E05-REQ-10); the 120-row mocked-driver paging check is story 22.2, and same-rows checks on a real database are claim R7-PG-3 in the [Real-DB claims list](../../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#1--postgresql).
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL from the engine reference; no database is involved, so no environment can block it.
- Waits on "19.4" (Connect to PostgreSQL) because: the Read part extends the PostgreSQL pack that story 19.4 registers.
- Waits on 4 (story 21.4) because: the core base read generator renders the statements this pack's syntax feeds.
- Waits on 5 (story 21.5) because: the goldens run on the shared golden harness and its fixture snapshot.
- Risk: medium — wrong read SQL would return wrong, duplicate or skipped rows to PostgreSQL readers; the goldens catch it before release.
