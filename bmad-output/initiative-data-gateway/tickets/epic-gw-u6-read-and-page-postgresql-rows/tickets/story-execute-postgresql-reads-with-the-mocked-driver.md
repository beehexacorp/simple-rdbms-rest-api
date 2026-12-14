---
id: 2
type: story
title: "Execute PostgreSQL reads with the mocked driver"
parent: epic-gw-u6-read-and-page-postgresql-rows
covers: ["E06-REQ-02"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-6", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1, "21.7"]
refined: true
hitl: false
risk: medium
---

# Execute PostgreSQL reads with the mocked driver

## Description

A developer reads and pages a PostgreSQL table for real and gets each value bound and read back by its native PostgreSQL type, with each row returned exactly once across pages. The PostgreSQL pack's type mapper runs inside the story 22.1 executor against a mocked Npgsql driver, so no database is needed.

## Requirements

- **E06-REQ-02 — Native binding:** WHEN the executor binds an Npgsql parameter, the PostgreSQL pack shall set its Npgsql type from the column's native type.
- **E06-REQ-02 — Enum binding:** WHEN the column is an enum, the PostgreSQL pack shall bind the value by the enum's data type name.
- **E06-REQ-02 — UTC timestamps:** WHEN the column is `timestamptz`, the PostgreSQL pack shall bind the value converted to UTC.
- **E06-REQ-02 — Big decimals:** WHEN the value is a `BigDecimal`, the PostgreSQL pack shall bind it as an untyped string.
- **E06-REQ-02 — Typed null:** WHEN the value is null, the PostgreSQL pack shall bind `DBNull` with the column's type.
- **E06-REQ-02 — Test doubles:** IF the parameter is not an Npgsql parameter, THEN the PostgreSQL pack shall apply the core default binding.
- **E06-REQ-02 — Reading:** WHEN the executor reads a cell, the PostgreSQL pack shall return the canonical CLR value of the PostgreSQL type map.
- **E06-REQ-02 — Text results:** WHEN a result column is a `BigDecimal`, the PostgreSQL pack shall request that column in text format.
- **E06-REQ-02 — Real run:** WHEN a PostgreSQL read runs without a dry run, the core pipeline shall execute the story 21.7 command and return its rows and `HasMore`.
- **E06-REQ-02 (OKR-2) — Each row once:** WHEN a client pages 120 rows through the mocked PostgreSQL driver, the pipeline shall return each row exactly once.

The binding rules and the type map are in the [PostgreSQL design](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#binding-rules) ([Type map](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#type-map--native-type--snapshot-type--graphql--edm)); the seek forms are in [05 per-dialect seek form](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form).

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-6 (native type binding), INV-19 (no secret exposure: no values in logs or errors)
- Must not change: the PostgreSQL read syntax, goldens R1–R18 and P1–P7 of story 21.7; the executor of story 22.1 (call it, do not fork it); the neutral contracts of story 19.1; the legacy service under `src/SimpleRDBMSRestfulAPI`.
- Out of scope: the read SQL text, seek forms and dry run (story 21.7); the signed cursor codec (story 22.4); write SQL and statement errors (story 23.3); other dialects (Firebird in story 25.3); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

Fixture: binding and reading use real `NpgsqlParameter` and `NpgsqlCommand` objects without a connection (digest NP-09); executor and pipeline cases use the core scripted ADO.NET doubles of story 19.2 as the mocked Npgsql driver, the PostgreSQL pack, the core fixture snapshot and the story 21.7 golden `server` (PostgreSQL 19.0), per the [design test doubles](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles). No database is involved.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC2-1 | Happy | Real `NpgsqlParameter` instances (no connection) and the fixture natives | `Bind` for String `varchar(20)`, Int16, Int32, Int64, Decimal `numeric(12,2)`, Single, Double, Boolean, Date, Time, Guid, Binary, Json `jsonb`, Xml, `citext` | `NpgsqlDbType` `Varchar`, `Smallint`, `Integer`, `Bigint`, `Numeric`, `Real`, `Double`, `Boolean`, `Date`, `Time`, `Uuid`, `Bytea`, `Jsonb`, `Xml`, `Citext`; values unchanged |
| AC2-2 | Edge | `DateTimeOffset 2026-12-01T07:00:00+07:00` for `timestamptz`; `DateTime 2026-12-01T00:00:00` Unspecified for `timestamp(3)`; BigDecimal `"12345678901234567890.123456789"` for `numeric(38,10)`; `"open"` for `enum:public.order_status`; null for a `timestamptz` column; a parameter created by the core `FakeDbCommand` for a String column | `Bind` each | `TimestampTz` with `2026-12-01T00:00:00+00:00`; `Timestamp`, Kind Unspecified, same clock time; `Unknown` with the same string; `DataTypeName = "public.order_status"` with `"open"`; `DBNull.Value` with `TimestampTz`; the core default binding for the non-Npgsql parameter |
| AC2-3 | Edge | A scripted reader returning a `timestamptz`, a `timestamp`, a `date`, a `time`, a `numeric(38,10)` (as text `"12345678901234567890.1234567890"`) and a `DBNull` | `Read` each | `DateTimeOffset` with offset 0; Unspecified `DateTime`; `DateOnly`; `TimeOnly`; the same string; `null` |
| AC2-4 | Contract | An `NpgsqlCommand` and a `CompiledStatement` whose `ResultColumns` are `id` Int64, `total` Decimal and `c_big` BigDecimal | `PrepareCommand` (core `ITypeMapper` member) | `UnknownResultTypeList = [false, false, true]`; a `FakeDbCommand` is left unchanged |
| AC2-5 | Happy | The story 21.7 P1 request (GraphQL, page size 2) through `QueryPipeline` with `DryRun = false`, the PostgreSQL pack and a scripted connection returning 3 rows for the R2 SQL | `RunAsync` | `Read` outcome with 2 rows and `HasMore = true`; one `Execute` event whose SQL equals golden R2, with `@p0 … @p2` bound in order and `CommandTimeout 30`; no `Begin` event |
| AC2-6 | Happy (OKR-2) | `QueryPipeline.RunIrAsync` with the R1 IR shape (order `created_at, id`, page size 50) and a scripted connection over 120 `orders` rows (ids 1–120, distinct `created_at`); each next page's `After` is the last row's `(created_at, id)` | Request page 1, then the next pages | Pages of 50, 50 and 20 rows; `HasMore` true, true, false; page 2 binds `@p3, @p4` = row 50's `(created_at, id)` and page 3 binds row 100's; no id repeats or is skipped |
| AC2-7 | Contract (INV-19) | AC2-5 with a parameter value `s3cret-value` and a driver failure whose message holds it | Inspect the logs and the returned error | No `s3cret-value` and no SQL text; `database-error` (the PostgreSQL statement error map arrives in story 23.3) |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E06-REQ-02 Native binding, Enum binding, UTC timestamps, Big decimals, Typed null, Test doubles; INV-6 | AC2-1, AC2-2 | Npgsql types, UTC values, typed nulls | Unit |
| E06-REQ-02 Reading, Text results | AC2-3, AC2-4 | Canonical CLR values; text-format marking | Unit |
| E06-REQ-02 Real run; INV-1 | AC2-5 | Golden R2 executed with bound parameters; 2 rows and `HasMore` | Integration (mocked driver) |
| E06-REQ-02 (OKR-2) Each row once | AC2-6 | 120 rows in pages 50/50/20, no repeat or gap | Integration (mocked driver) |
| INV-19 | AC2-7 | No sentinel or SQL text in logs or errors | Log + response assertion |
| E06-REQ-02 (real DB) | Real-DB claim R7-PG-3 in the [Real-DB claims list](../../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#1--postgresql): opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates, PostgreSQL 19 first, then 18 and 12 when provided. The test creates schema `gwtest_<run>` with an `orders` table (120 rows, a nullable column with NULLs, a `numeric(38,10)` column holding `12345678901234567890.1234567890`, a `timestamptz` column and an enum column) and runs the story 21.7 cases R1, R7, R10, R12 and P5 for real | Three pages without duplicates or gaps for both seek forms; `LIKE` matches literal `%` and `_` with `standard_conforming_strings` on and off; the enum filter binds; a `timestamptz` written at +07:00 reads back as the same instant; the big numeric reads exactly; `EXPLAIN` shows an index condition on `("created_at", "id")`. `DROP SCHEMA gwtest_<run> CASCADE` follows, and a `pg_namespace` query showing no `gwtest_%` schema is reported as the cleanup evidence | Real-DB test (opt-in, non-blocking) |
| E06-REQ-02 in the console | Playground on `sales-pg` (PostgreSQL pack, mocked Npgsql driver over 120 `orders` rows), Dry run off, page size 50, `X-Cursor-Columns: created_at,id`: **Run**, then **Next page** twice | Pages of 50, 50 and 20 rows; 120 distinct ids with no repeat; **Next page** disabled on page 3; the `created_at` cells show UTC instants | Console (Playwright), accepted through story 22.6 |

Verify: Run the PostgreSQL type-mapper and paging tests with real `NpgsqlParameter` objects and the scripted ADO.NET doubles, no database: parameters bind by native Npgsql type with UTC `timestamptz` and typed nulls, cells read back as canonical CLR values, and 120 rows page as 50, 50 and 20 with no repeat or gap. Accepted in the console through story 22.6 (Developers run reads and page rows in the playground): on `sales-pg` with the mocked Npgsql driver over 120 `orders` rows and page size 50, **Run** and **Next page** twice show 50, 50 and 20 rows and 120 distinct ids.

## References

- parent — [epic-gw-u6-read-and-page-postgresql-rows](../epic-gw-u6-read-and-page-postgresql-rows.md), section Requirements
- design — [PostgreSQL design](../../../../arch-data-gateway/detail-design/dialects/postgresql.md), sections [Binding rules](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#binding-rules), [Type map](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#type-map--native-type--snapshot-type--graphql--edm) and [Testing](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles)
- design — [02 Binding rules](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#binding-rules-decision-2026-12-12); [13a Command executor](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#command-executor)
- research — [dialect-postgresql digest](../../../../research-data-gateway/digests/dialect-postgresql.md), claims NP-05, NP-09
- prd — [OKRs](../../../../prd-data-gateway/prd-data-gateway.md#okrs) (OKR-2: golden seek SQL per dialect with mocked drivers)
- story — [story 21.7: Read SQL for PostgreSQL](../../epic-gw-u5-preview-postgresql-sql/tickets/story-read-sql-postgresql.md) (golden SQL part); [story 22.1: Execute reads in the CommandExecutor](story-execute-reads-in-the-commandexecutor.md); [story 22.6](story-developers-run-reads-and-page-rows-in-the-playground.md) (console acceptance)

## Notes

- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U5 and U6). Split from old E11 story 7 (Read SQL for PostgreSQL): its golden SQL part (syntax, seek forms, protocol pairs, dry run, version variants) is story 21.7 in U5; its mocked-driver execution part (binding, reading, the 120-row paging case and the real-DB claim) is this story. AC2-5 and AC2-7 are new execution cases; the others are the old AC7-5 … AC7-8 and AC7-10, renumbered.
- Decision: 2026-12-14 (Decision Z4). Built in U6; its unit and golden tests move it to review, and it is done when the console check of story 22.6 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (source: PostgreSQL design, [Binding rules](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#binding-rules); digest NP-05). `BigDecimal` filter values bind as untyped strings instead of a rendered `CAST`, and `BigDecimal` result columns are read in text format through the core `PrepareCommand` member, which the executor calls after binding (stories 19.1 and 22.1).
- Decision: 2026-12-14 (Decision P3, user). PostgreSQL 19 is the first acceptance target; claim R7-PG-3 runs on 19 first, then 18 and 12.
- Decision: 2026-12-14 (OKR-2, PRD OKRs row). This story owns the PostgreSQL mocked-driver "each row once" measurement of OKR-2 (AC2-6); story 21.7 owns the golden seek SQL; same-rows checks on a real database are claim R7-PG-3.
- Decision: 2026-12-14 (source: PostgreSQL design, [Errors](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors)). The statement SQLSTATE map ships with story 23.3; until then a PostgreSQL read failure returns `database-error` (AC2-7).
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on unit tests and a mocked driver from the engine reference; the real-DB case runs only on a DevOps environment the user designates, reports its cleanup and never blocks the story.
- Assumption: AC2-6 builds each next page through `RunIrAsync` with `After` taken from the last row, because the signed cursor codec arrives later in U6 (story 22.4, which waits on story 22.3); the codec path is checked end to end in the console through story 22.6. The old case paged through the R5 cursor codec.
- Waits on 1 because: the reads run through the story 22.1 executor. Waits on "21.7" because: the PostgreSQL pack declares its Read part there and AC2-5 executes golden R2.
- Risk: medium — a wrong binding or read-back returns shifted timestamps or rounded decimals to every PostgreSQL reader; the unit cases and claim R7-PG-3 catch it.
