---
id: 1
type: story
title: "Analyze SQL Server 2012+"
parent: "epic-gw-dialect-sql-server"
covers: ["REQ-02"]
okrs: []
invariants: ["INV-7", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-server.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [6, "13.1"]
refined: true
hitl: false
risk: high
---

# Analyze SQL Server 2012+

## Description

A developer analyzes a SQL Server 2012+ database and gets a normalized snapshot of its tables, views, columns, keys, comments and row estimates, with GraphQL and OData types for every supported column. The drift check gets a stable catalog fingerprint from the same pack.

## Requirements

- **REQ-02 — Catalog queries:** WHEN an analyze run reads a SQL Server database, the schema reader shall run the catalog queries of the dialect design on the open connection.
- **REQ-02 — Columns variant:** WHEN the server major version is 13 or later, the schema reader shall run `columns-2016.sql` instead of `columns.sql`.
- **REQ-02 — Static text:** The schema reader shall send every catalog query as static text with no parameter.
- **REQ-02 — Command bound:** The schema reader shall run every catalog query with a command timeout of at most 30 s.
- **REQ-02 — Scope:** WHEN a snapshot scope is given, the schema reader shall apply its include, exclude and view rules in code with the core scope matcher.
- **REQ-02 — Row mapping:** The schema reader shall map catalog rows to the raw catalog by the rules table of the dialect design.
- **REQ-02 — Comments:** The schema reader shall read table and column comments from the `MS_Description` extended property.
- **REQ-02 — Row estimate:** The schema reader shall read each table's row estimate from `sys.partitions`.
- **REQ-02 — Identity:** The schema reader shall mark an `IDENTITY` column as identity and never as identity-always.
- **REQ-02 — Computed:** The schema reader shall mark computed, `rowversion` and temporal period columns as computed.
- **REQ-02 — Native type:** The type mapper shall build each native type's name, length, precision, scale and display text by the dialect design type map.
- **REQ-02 — LOB:** The type mapper shall flag `text` and `ntext` as LOB types.
- **REQ-02 — Scalar type:** The type mapper shall return the snapshot scalar type and `DbType` of the dialect design type map.
- **REQ-02 — Unsupported type:** IF a column is `sql_variant`, `hierarchyid`, `geometry`, `geography`, `vector` or another CLR type, THEN the type mapper shall report it unsupported.
- **REQ-02 — SDL and CSDL:** WHEN the E05 generators project the fixture snapshot, they shall produce the golden GraphQL SDL and OData CSDL fragments.
- **REQ-02 — Health check:** The SQL Server pack shall use the core default health check `SELECT 1`.
- **REQ-02 — Fingerprint:** WHEN the drift check runs, the schema reader shall return the core fold of the gateway-computed row hashes of `fingerprint.sql`.
- **REQ-02 — Fingerprint scope:** The schema reader shall drop fingerprint rows outside the snapshot scope before the fold.
- **REQ-02 — Catalog permission:** IF the server raises error 229 or 230 during a catalog or fingerprint query, THEN the schema reader shall fail the run with `introspection-permission-denied`.
- **REQ-02 — Other errors:** IF any other exception occurs during a catalog query, THEN the schema reader shall pass it unchanged to the analyze run.
- **REQ-02 — Parts:** WHEN this story ships, the SQL Server pack shall declare the parts `Connect` and `Analyze`.

## Invariants & Boundaries

- Binding invariants: `INV-7` (each catalog command ≤ 30 s), `INV-19` (no secret exposure)
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) and E05 (implement them, do not fork them).
- Out of scope: analyze orchestration, snapshot hashing and storage (E05 story 3); the drift job (E05 story 9); SDL and CSDL generators (E05 story 2).

## Verification

Fixture: the [SQL Server fixture schema](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#fixture-schema), scripted per catalog query through the core story 7 doubles, `ServerVersion = "16.00.4135"` unless stated. Golden names are those of the [design Testing section](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#testing).

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC1-1 Catalog queries, static text | The six catalog texts and `HealthCheckSql`, compared with the catalog goldens | Byte-equal to the six SQL texts of the [design](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#analyze--catalog-queries); `HealthCheckSql` is `SELECT 1`; no parameter marker; no `CONCAT`, `HASHBYTES`, `IIF`, `TRY_CONVERT`, `OFFSET` or `STRING_AGG`; every `ORDER BY` key uses `COLLATE Latin1_General_BIN2` or a numeric column | Golden test (no DB) |
| AC1-2 Row mapping, comments, row estimate | Fixture rows for the four queries, `MS_Description` "Customer orders" on `sales.orders` and "Order state" on `orders.status`, `row_estimate` 120 for `orders`; `ReadAsync` with an empty scope | Raw catalog JSON equals `fixture-rawcatalog.json`: 7 relations in binary (schema, name) order, `archive.audit_log` first; `open_orders` is a view; `IsDefaultSchema` true for `sales` only; PKs `[id]`, `[order_id, line_no]`, `[id]`, `[id]`, `[id]`, none; unique index `UQ_customers_email` only; FKs `FK_orders_customer` and `FK_lines_order`; the two comments and `RowEstimate 120` set, every other comment null, view `RowEstimate` null; every `IdentityAlways` false | Unit (mocked driver) |
| AC1-3 Scalar type, unsupported type | The 38 `type_zoo` natives and the other fixture natives through `ToScalar`, `Supports`, `ToDbType` | Equals `native-to-scalar.json`: `tinyint` → Int16; `decimal(28,4)` → Decimal; `decimal(38,10)` → BigDecimal; `numeric(10,0)`, `money`, `smallmoney` → Decimal; `time(0)` → Time; `datetime`, `datetime2(3)`, `smalldatetime` → DateTime; `datetimeoffset(7)` → DateTimeOffset; character types → String; `binary`, `varbinary`, `image`, `timestamp` → Binary; `uniqueidentifier` → Guid; `xml` → Xml; `json` → Json; unsupported only `sql_variant`, `hierarchyid`, `geography` | Unit |
| AC1-4 Native type, LOB | `Columns` rows: `nvarchar` 200 bytes; `varchar` −1; `c_phone` alias over `varchar` 20; `nvarchar` 256 (`sysname`); `decimal` 38/10 and 29/0; `datetime2` scale 3; `time` scale 0; `binary` 16 | `nvarchar(100)` Length 100; `varchar(max)` Length null; `varchar(20)`; `nvarchar(128)`; Precision 38 Scale 10; `decimal(29,0)` (BigDecimal); `datetime2(3)`; `time(0)`; `binary(16)`; LOB true for `text` and `ntext` only | Unit |
| AC1-5 Identity, computed | Rows for `tags.id` (`is_identity 1`), `type_zoo.c_computed`, `tags.row_ver` (`timestamp`), a `columns-2016.sql` row with `generated_always_type 1`, a view column | Identity true; computed true for the computed, `rowversion` and period columns; view column nullability as reported | Unit |
| AC1-6 Columns variant, scope; INV-7 | `ServerInfo` `16.00.4135`, `13.00.6300`, `12.00.6024`, `11.00.7001`; then the fixture with views excluded | `columns-2016.sql` for the first two, `columns.sql` for the others; every command has `CommandTimeout 30` and zero parameters; no `open_orders` when views are excluded | Unit (mocked driver) |
| AC1-7 Catalog permission, other errors | The `Columns` script throws `SqlException` 229; then 230; then −2; then 1205 | `introspection-permission-denied` for 229 and 230; −2 and 1205 propagate unchanged | Unit (mocked driver) |
| AC1-8 Fingerprint, fingerprint scope | 57 scripted fingerprint rows (first row text `archive\|audit_log\|U\|1\|at\|42\|42\|8\|27\|7\|1`); run twice; then two rows swapped; then `orders.status` `max_length` 20 → 30; then an extra `sales.tmp_x` row under exclude `*.tmp_*` | Equals `fingerprint.txt` (`sha256:` value) on both runs; different after the swap and after the length change; unchanged with the excluded row | Unit (mocked driver) |
| AC1-9 Row mapping into the snapshot | The fixture raw catalog and type mapper through the E05 snapshot builder ([E05 story 3](../../../../initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md)) | Summary `tables 6, views 1, columns 57, unsupportedColumns 3, tablesWithoutPk 1`; the three unsupported columns hidden; snapshot JSON equals `sales-snapshot.json`, used by the story 7 and 8 goldens | Golden test (no DB) |
| AC1-10 SDL | The AC1-9 snapshot through the E05 SDL generator ([E05 story 2](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md)) | Equals `fixture.graphql`: in `type_zoo`, `id: ID!`, `c_bigint: BigInt`, `c_tinyint: Int`, `c_dec38: Decimal`, `c_dto: DateTime`, `c_varbinary: Base64`, `c_xml: String`, `c_json: String`; no `c_variant`, `c_hier`, `c_geo`; archive table named `archive_audit_log` | Golden test (no DB) |
| AC1-11 CSDL | The AC1-9 snapshot through the core EDM builder and the E05 CSDL writer | Equals `fixture.csdl.xml`: `c_dec` `Edm.Decimal` Precision 28 Scale 4; `c_dt` `Edm.DateTimeOffset`; `c_time` `Edm.TimeOfDay`; `c_date` `Edm.Date`; `type_zoo` key `id` (`Edm.Guid`); `Core.Computed` on `tags.id`, `tags.row_ver`, `type_zoo.c_computed`; `open_orders` is a complex type with a function import, not an entity set (keyless, Decision Y13) | Golden test (no DB) |
| AC1-12 Parts | Registry `Resolve(sqlserver, Read)` after this story | Parts `Connect \| Analyze`; `dialect-read-not-available` (501) until story 7 ships | Unit |
| AC1-13 INV-19 | AC1-2 … AC1-8 with a capturing logger | Log records hold counts and durations only: no connection string, no SQL text, no row value | Log assertion |
| Real DB | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`; claim RD-SS-3) on SQL Server 2022 or 2025 and, when provided, 2012 or 2014: schemas `gwtest_<run>` and `gwtest_<run>_archive` with the fixture objects (`json` only on 2025); analyze twice with one table and one column comment; `ALTER TABLE … ALTER COLUMN status varchar(30)`; fingerprint again | Raw catalog matches the fixture except schema names, `IsDefaultSchema` and `RowEstimate`; both comments read; fingerprint equal on both runs and different after the `ALTER`. Cleanup: the test drops the view, tables, alias type and both schemas, and reports a `sys.schemas` query with no `gwtest_%` schema and a `sys.types` query with no test alias type | Real-DB test (opt-in) |

Verify: Golden tests fix the SQL Server catalog SQL, the native-type map and the SDL and CSDL fragments of the fixture schema; analyzing the fixture through a mocked driver gives the expected raw catalog, summary and fingerprint, and a catalog permission error ends the run with `introspection-permission-denied`.

## References

- parent — [epic-gw-dialect-sql-server](../epic-gw-dialect-sql-server.md), section Requirements
- design — [SQL Server 2012+ dialect design, Analyze — catalog queries](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#analyze--catalog-queries), [Type map](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#type-map--native-type--snapshot-type--graphql--edm), [Fixture schema](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#fixture-schema)
- design — [13 dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), [12 cheap queries per dialect](../../../../arch-data-gateway/detail-design/12-background-jobs.md#cheap-queries-per-dialect)
- design — [06 analyze and annotations](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md), [02 type map](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#type-map-normalized-snapshot-types)
- research — [SQL Server 2012+ dialect digest](../../../../research-data-gateway/digests/dialect-sql-server.md) (C19, C20, C21)

## Notes

- Decision: 2026-12-14 (Decisions O3, P1). Story 1 of the pack: the pack's schema reader and type mapper; takes over the 2012+ introspection part of former R5 story 11.
- Decision: 2026-12-14 (source: [design, Analyze — catalog queries](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#analyze--catalog-queries)). The catalog SQL takes no parameter and the scope is applied in code; the fingerprint row hash is computed by the gateway, not by `HASHBYTES`, so one query serves 2008 to 2025; `IsDefaultSchema` follows `SCHEMA_NAME()`; `rowversion`, computed and period columns are computed.
- Decision: 2026-12-14 (source: [design, Type map](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#type-map--native-type--snapshot-type--graphql--edm)). `tinyint` widens to Int16; `text` and `ntext` are LOB, so the core refuses them as order or cursor columns.
- Decision: 2026-12-14 (Decision P3). Identity-always is always false for SQL Server; story 8 writes a supplied identity value under `IDENTITY_INSERT`.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver; the real-DB case runs only on a DevOps environment the user designates and never blocks the story.
- Waits on E05 stories 3 and 2 and MariaDB Analyze because: `after = [6, "5.3", "5.2", "13.1"]` (snapshot builder for AC1-9, SDL and CSDL generators for AC1-10 and AC1-11, previous pack in Decision O1 order); the core contracts and doubles come through story 6.
- Risk: high — a wrong catalog read hides or mistypes columns in every API projection of a SQL Server database.
- Extra check: compare the AC1-9 column count (57) with the AC1-8 fingerprint row count (57), so the reader and the fingerprint cover the same columns.
- Decision: 2026-12-14 (Decision Y13, architect R&D; PR review finding 1). A keyless view is a complex type read through a function import in the CSDL golden, because CSDL 4.01 §6.5 requires the type of an entity set to have a key (AC1-11).
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
