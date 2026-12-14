---
id: 1
type: story
title: "Analyze MySQL"
parent: "epic-gw-dialect-mysql"
covers: ["REQ-02", "REQ-10", "REQ-11", "REQ-12", "REQ-13"]
okrs: []
invariants: ["INV-1", "INV-7", "INV-19", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mysql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mysql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [6, "10.1"]
refined: true
hitl: false
risk: high
---

# Analyze MySQL

## Description

A developer analyzes a MySQL connection and gets a snapshot of its database, with GraphQL SDL and OData CSDL that show every supported column with the right type; the drift check sees catalog changes.

## Requirements

- **REQ-02 — Catalog SQL:** WHEN analyze runs, the MySQL schema reader shall run the four catalog statements of the [design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze--catalog-queries) on the open connection.
- **REQ-02 — Database parameter:** The MySQL schema reader shall bind `DbConnection.Database` as the single `@schema` parameter of each catalog statement.
- **REQ-02 — Command timeout:** The MySQL schema reader shall set `CommandTimeout = 30` on each catalog statement.
- **REQ-02 — Default schema:** The MySQL schema reader shall mark every relation `IsDefaultSchema = true`, so entity names are unqualified.
- **REQ-02 — Scope in code:** The MySQL schema reader shall apply the core `SchemaScopeMatcher` after reading, so the SQL never changes with the scope.
- **REQ-02 — Row rules:** The MySQL schema reader shall apply the design row rules for kind, identity, computed, keys, comments, row estimate and LOB.
- **REQ-02 — Transactional writes:** The MySQL schema reader shall set `RawTable.TransactionalWrites` to true only for a table whose storage engine reports `TRANSACTIONS = 'YES'` in `information_schema.ENGINES` (Decision Y18).
- **REQ-02 — Functional unique key:** WHEN a unique index has a functional key part, the MySQL schema reader shall report the index with an empty column list.
- **REQ-02 — SDL and CSDL:** WHEN R4 projects the MySQL fixture snapshot, the R4 generators shall produce the golden SDL and CSDL fragments.
- **REQ-10 — Native type:** The MySQL schema reader shall build each `NativeColumnType` by the design native-type rule.
- **REQ-10 — Type map:** The MySQL type mapper shall map each supported native type to the snapshot `ScalarType` and `DbType` of the design type map.
- **REQ-11 — Unsupported types:** IF a native type is outside the type map, THEN the MySQL type mapper `Supports` shall return false.
- **REQ-12 — Fingerprint:** WHEN the drift check runs, the MySQL schema reader shall fold the in-scope fingerprint rows with `CatalogFingerprint.Fold`.
- **REQ-12 — Health query:** The MySQL schema reader shall keep the core `HealthCheckSql` default `SELECT 1`.
- **REQ-13 — Permission error:** IF a catalog statement raises `MySqlException` 1044, 1142, 1143 or 1227, THEN the MySQL schema reader shall throw `introspection-permission-denied`.
- **REQ-13 — Other errors:** IF a catalog statement raises any other exception, THEN the MySQL schema reader shall propagate it unchanged to the R4 run.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values: the database name is a parameter), INV-7 (30 s command cap), INV-19 (no secret exposure), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) and R4; implement them, do not fork them.
- Out of scope: analyze orchestration, snapshot hashing and storage, the drift job and the SDL/CSDL generators (R4); reading values (story 7); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

The fixture is the [MySQL Analyze fixture schema](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze-fixture-schema), given as scripted driver rows; goldens are named in the same design section.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AN-1 | Contract | The six catalog constants and `HealthCheckSql` | Compare with the catalog goldens | Byte-equal to the six texts of the design; `@schema` is the only parameter marker; no `COLLATE`; `HealthCheckSql` equals `SELECT 1` |
| AN-2 | Happy | Fixture rows for the four statements; scope `Include []`, `Exclude ["sales.tmp_*"]` | `ReadAsync` | `RawCatalog` equals the raw-catalog golden: 7 relations `customers`, `customers_pk`, `documents`, `open_orders`, `order_lines`, `orders`, `type_zoo` (no `tmp_scratch`), all `Schema "sales"`, `IsDefaultSchema true`; `open_orders` is `View`; PKs `[]`, `[id]`, `[id]`, `[]`, `[order_id, line_no]`, `[id]`, `[id]`; unique indexes `uq_email [email]`, `uq_cust_email [email]`, `uq_zoo_lower []`; FKs `fk_lines_order`, `fk_orders_customer`; `orders` `Comment "Customer orders"` and the scripted `TABLE_ROWS` as `RowEstimate`, `open_orders` `RowEstimate null`; `orders.id` `IsIdentity true`, `IdentityAlways false`; `documents.body`, `type_zoo.c_text`, `c_longtext`, `c_blob`, `c_json` `IsLob true` |
| AN-2b | Edge (Decision Y18) | `Tables` rows with `TRANSACTIONS`: `orders` `YES` (InnoDB); a table `legacy_log` `NO` (MyISAM); a table `mem_cache` with `TRANSACTIONS` NULL (engine not loaded); the view `open_orders` NULL | `ReadAsync` | `TransactionalWrites` true for `orders`; false for `legacy_log` and `mem_cache`; true (default) for the view; through the R4 snapshot builder and validator V3, an update on `legacy_log` returns `table-read-only` |
| AN-3 | Edge | `COLUMNS` rows (`DATA_TYPE` / `COLUMN_TYPE`, lengths): `int`/`int`; `int`/`int unsigned`; `tinyint`/`tinyint(1)`; `tinyint`/`tinyint(1) unsigned`; `decimal`/`decimal(65,30)` (65, 30); `longtext` with length 4294967295; `varchar(40)`; `bit`/`bit(8)` (precision 8); `datetime`/`datetime(3)` (fsp 3); `enum`/`enum('a','b')` | `NativeOf` each | `Name` `int`; `int unsigned`; `tinyint(1)`; `tinyint unsigned`; `decimal` with `Precision 65`, `Scale 30`; `longtext` with `Length null`; `varchar` with `Length 40`; `bit` with `Length 8`; `datetime` with `Precision 3`; `enum` with `Display enum('a','b')` |
| AN-4 | Happy | The native-to-scalar golden: one entry per native name of the design type map, with `decimal` at precisions 28, 29 and 65, `bit` at lengths 1, 8 and 64, and `unknown_x` (50 entries) | `Supports`, `ToScalar`, `ToDbType` each | Equal to the golden. Examples: `tinyint(1)` and `bit(1)` → Boolean; `year` → Int16; `int unsigned` → Int64; `bigint unsigned` → Decimal; `decimal(28,4)` → Decimal; `decimal(29,0)` and `decimal(65,30)` → BigDecimal with `DbType.String`; `time` → String; `timestamp` → DateTime; `char(36)` → String; `json` → Json; `Supports` false for `bit(64)`, the eight geometry names, `vector` and `unknown_x` |
| AN-5 | Edge | `EXTRA` values `auto_increment`; `STORED GENERATED`; `VIRTUAL GENERATED`; `DEFAULT_GENERATED on update CURRENT_TIMESTAMP(3)`; empty; a view column with `IS_NULLABLE = 'YES'` | Read | `IsIdentity` true only for the first; `IsComputed` true for the second and third only; view column `Nullable = true` |
| AN-6 | Happy | Scopes `Include ["sales.*"]`; `Include ["other.*"]`; `Include ["sales.*"]` with `IncludeViews false` | `ReadAsync` each | Each of the four commands has one parameter `@schema` = `"sales"`, `DbType.String`, and `CommandTimeout 30` in every run; the first returns the AN-2 relations plus `tmp_scratch`, the second zero relations, the third the first without `open_orders` |
| AN-7 | Exceptional | The `Columns` script throws a `MySqlException` with `Number` 1142; separate runs with 1044, 1143, 1227; then 3024 | `ReadAsync` each | `GatewayException(introspection-permission-denied)` for the first four; the 3024 exception propagates unchanged |
| AN-8 | Happy | 64 scripted fingerprint rows (55 column rows, 9 unique-key rows, one of them `uq_zoo_lower` with an empty column; the `open_orders` rows have `table_type VIEW`) | `FingerprintAsync` with `Exclude ["sales.tmp_*"]` twice; then with two rows swapped; then without the exclude; then with `IncludeViews false` | Value equals the fingerprint golden on both runs; different after the swap; different without the exclude; different with `IncludeViews false` |
| AN-9 | Happy | The AN-2 `RawCatalog` and the type mapper through the R4 snapshot builder ([R4 story 3](../../../../initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md)) | Build the snapshot | Summary `tables 6, views 1, columns 54, unsupportedColumns 3, tablesWithoutPk 1`; `c_bit64`, `c_point`, `c_vector` are `Unsupported` and hidden |
| AN-10 | Happy | The AN-9 snapshot | R4 SDL generator ([R4 story 2](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md)) | Equals the SDL golden; in `type_zoo`: `c_bool: Boolean`, `c_uint: BigInt`, `c_ubig: Decimal`, `c_bigdec: Decimal`, `c_time: String`, `c_dt: DateTime`, `c_blob: Base64`, `c_json: String`; no `c_bit64`, `c_point`, `c_vector` |
| AN-11 | Happy | The AN-9 snapshot | Core EDM builder and the R4 CSDL writer | Equals the CSDL golden; `c_dec` is `Edm.Decimal` Precision 28 Scale 4; `c_dt` is `Edm.DateTimeOffset`; `c_date` is `Edm.Date`; `c_year` is `Edm.Int16`; `orders.id` and `type_zoo.c_total` have `Core.Computed`; `open_orders` is a complex type with a function import, not an entity set (keyless, Decision Y13) |
| AN-12 | Contract | The MySQL pack after this story | `DialectRegistry.Resolve(mysql, Read)` | `Parts = Connect \| Analyze`; `dialect-read-not-available` (501) until story 7 ships |
| AN-13 | Contract (INV-19) | AN-2 … AN-8 with a recording logger | Inspect logs | Counts and durations only: no connection string, no comment text, no SQL text |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-02 | AN-1, AN-2, AN-2b, AN-5, AN-6 | Catalog SQL equals the goldens; raw catalog, row rules, scope in code | Golden test + unit (mocked driver) |
| REQ-02 | AN-9 … AN-12 | Summary, SDL and CSDL fragments; parts and registry code | Golden test (no DB) |
| REQ-10 | AN-3, AN-4 | Native types and type map | Unit |
| REQ-11 | AN-4, AN-9 | `Supports` false; three columns `Unsupported` and hidden | Unit + golden test |
| REQ-12 | AN-1, AN-8 | Health query `SELECT 1`; stable, order-sensitive, scope-aware fingerprint | Unit (mocked driver) |
| REQ-13 | AN-7 | `introspection-permission-denied` for 1044, 1142, 1143, 1227; 3024 propagates | Unit (mocked driver) |
| INV-1 | AN-6 | The database name is bound as `@schema`; no literal in the catalog SQL | Unit |
| INV-7 | AN-6 | `CommandTimeout 30` on every statement | Unit |
| INV-19 | AN-13 | No secret, comment or SQL text in logs | Log assertion |
| INV-26 | Default test command | Every case above passes with no database; the real-DB case is skipped by its trait | CI default run |
| INV-27 | Designated real-DB test RDB-MY-2 (opt-in `[Trait("Category","RealDb")]`, runs only on a DevOps environment the user designates), on MySQL 9.7 LTS and 8.4 LTS. The test creates the fixture tables and view with the prefix `gw_rdb_<runId>_` in the connection's database and runs analyze twice | `RawCatalog` matches the fixture apart from the prefix; `COLUMN_TYPE` shows `tinyint(1)` but `int` without width; the functional index has `COLUMN_NAME` NULL; ordering by `CAST(… AS BINARY)` runs on the utf8mb3 metadata; the fingerprint is equal on both runs. Afterwards every `gw_rdb_<runId>_` table and view is dropped, and Q-MY-TAB `SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw\|_rdb\|_<runId>\|_%' ESCAPE '\|'` returning 0 is reported as the cleanup evidence | Real-DB test (opt-in) |

Verify: Golden tests fix the MySQL catalog SQL, the native-type map and the SDL and CSDL fragments of the fixture, and a mocked catalog permission error ends the run with `introspection-permission-denied`.

## References

- parent — [epic-gw-dialect-mysql](../epic-gw-dialect-mysql.md), section Requirements
- design — [MySQL dialect design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze--catalog-queries), sections Analyze, Type map, [Analyze contract](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze-contract) and [Analyze fixture schema](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze-fixture-schema)
- design — [12-background-jobs.md](../../../../arch-data-gateway/detail-design/12-background-jobs.md#cheap-queries-per-dialect), section Cheap queries per dialect
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md), [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#type-map-normalized-snapshot-types), [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — [MySQL dialect digest](../../../../research-data-gateway/digests/dialect-mysql.md) (MY-16 … MY-25, MY-35)
- sibling — [Analyze MariaDB](../../epic-gw-dialect-mariadb/tickets/story-analyze-mariadb.md), which derives from this reader and mapper
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#cleanup-evidence-queries), RDB-MY-2, Q-MY-TAB

## Notes

- Waits on 6 (Connect), `5.3` (R4 analyze orchestration and snapshot builder, AN-9), `5.2` (R4 SDL/CSDL generators, AN-10 and AN-11) and `11.1` (PostgreSQL Analyze, Decision O1 order) because: these entry pins are the real prerequisites of the cases above.
- Decision: 2026-12-14 (Decisions O3, P1). Takes over the introspection part of former R5 story 8 as the pack's schema reader and type mapper; now after story 6.
- Decision: 2026-12-14 (MariaDB reuse). The MariaDB pack derives its schema reader and type mapper from this story's classes and overrides only the hooks named in the [Analyze contract](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze-contract); its parametrized tests run AN-7 over both readers.
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze--catalog-queries), Analyze). Only the connection's database is analyzed, and every table is in the default schema.
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze--catalog-queries), Unique keys row). Unique keys come from `STATISTICS`, so a functional unique index still marks an upsert ambiguous but never serves as a keyset tie-breaker.
- Decision: 2026-12-14 (source: [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#type-map--native-type--snapshot-type--graphql--edm), Type map). `time` → String, `bigint unsigned` → Decimal, `decimal(29..65)` → BigDecimal, `tinyint(1)` → Boolean; no `utf8mb4_bin` collation in the fingerprint (MY-22).
- Decision: 2026-12-14 (P1 consolidation, P3). The consolidated core members are used as designed; `AUTO_INCREMENT` columns are `IsIdentity` with `IdentityAlways = false`.
- Risk: high — a wrong type or key mapping corrupts every MySQL GraphQL and OData schema built from the snapshot.
- Extra check: before merge, a reviewer compares the native-to-scalar golden with the MySQL 8.4 data-type chapter row by row.
- Decision: 2026-12-14 (Decision Y18, architect R&D; PR review finding 6). The tables statement joins `information_schema.ENGINES` and sets `RawTable.TransactionalWrites`; writes to a MyISAM or other non-transactional table are refused by validator V3 before any SQL, because MySQL 8.4 §15.3.1 says "Changes to transaction-safe tables are rolled back, but not changes to nontransaction-safe tables" (AN-2b; [MySQL design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze--catalog-queries)).
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
