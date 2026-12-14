---
id: 2
type: story
title: "Analyze Firebird"
parent: epic-gw-u9-firebird-end-to-end
covers: ["E09-REQ-02", "E09-REQ-09", "E09-REQ-10", "E09-REQ-11", "E09-REQ-12"]
okrs: []
invariants: ["INV-7", "INV-19", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/firebird.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-firebird.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [1, "20.1", "20.2", "21.6"]
refined: true
hitl: false
risk: high
---

# Analyze Firebird

## Description

Analyzing a Firebird database gives the gateway its tables, views, columns, keys and native types, with a GraphQL and OData type for every supported column, so a developer can analyze a Firebird connection from the Connect stepper and browse it in the Schema explorer. The drift check gets a catalog fingerprint that is equal on Firebird 3.0, 4.0 and 5.0.

## Requirements

Catalog queries, type map and fingerprint rules: [dialect design, Analyze](../../../../arch-data-gateway/detail-design/dialects/firebird.md#analyze--catalog-queries) and [Type map](../../../../arch-data-gateway/detail-design/dialects/firebird.md#type-map--native-type--snapshot-type--graphql--edm).

- **E09-REQ-02 — Catalog queries:** WHEN an analyze run reads a Firebird database, the Firebird pack shall run `Relations`, `Columns`, `Keys`, the unique-index query and `ForeignKeys`, in that order.
- **E09-REQ-02 — Unique-index variant:** WHEN the passed server version is 5.0 or later, the Firebird pack shall run `UniqueIndexesV5`, which excludes partial unique indexes.
- **E09-REQ-02 — No version query:** The Firebird pack shall choose every catalog variant from the passed server version and run no version query of its own.
- **E09-REQ-02 — Static SQL:** The Firebird pack shall run catalog SQL as static text with no parameters and no user-supplied text.
- **E09-REQ-02 — Command bounds:** WHEN the Firebird pack runs a catalog query, it shall set a 30 s command timeout and pass the run's cancellation token.
- **E09-REQ-02 — Relations kept:** The Firebird pack shall keep only user tables and views, dropping system, external, monitoring and global temporary relations.
- **E09-REQ-02 — Orphan rows:** WHEN a key, index or foreign-key row names a relation absent from the `Relations` result, the Firebird pack shall drop that row.
- **E09-REQ-02 — No schemas:** The Firebird pack shall give every table and foreign-key target an empty schema name marked as the default schema.
- **E09-REQ-02 — Names:** The Firebird pack shall take every name as stored, trimming only trailing spaces, so delimited names keep their leading spaces.
- **E09-REQ-02 — Primary key:** The Firebird pack shall return each primary key with its columns in segment order.
- **E09-REQ-02 — Unique keys:** The Firebird pack shall return the `UNIQUE` constraints plus the active, non-expression unique indexes that back no constraint, ordered by name.
- **E09-REQ-02 — Foreign keys:** The Firebird pack shall return each foreign key with its columns, referenced table and referenced columns.
- **E09-REQ-02 — Identity:** The Firebird pack shall mark an identity column, setting `IdentityAlways` only for a `GENERATED ALWAYS` identity (Decision P3).
- **E09-REQ-02 — Computed columns:** The Firebird pack shall flag every computed column.
- **E09-REQ-02 — Comments:** The Firebird pack shall carry table and column descriptions as comments, and a null row estimate.
- **E09-REQ-02 — Scope:** WHEN the analyze scope has include or exclude patterns, the Firebird pack shall apply the core scope matcher to the bare relation name.
- **E09-REQ-02 — Dotted pattern:** IF a scope pattern contains a dot, THEN the Firebird pack shall match no relation with it, because Firebird has no schemas.
- **E09-REQ-02 — Views excluded:** IF the scope excludes views, THEN the Firebird pack shall drop every view from the catalog and from the fingerprint.
- **E09-REQ-02 — Health check:** The Firebird pack shall expose `SELECT 1 FROM RDB$DATABASE` as its health-check query.
- **E09-REQ-09 — Native type:** The Firebird pack shall build each column's native type with its name, length, precision, scale and DDL display text, as the type map defines.
- **E09-REQ-09 — Scalar type:** The Firebird pack shall map each supported native type to the snapshot scalar type of the type map.
- **E09-REQ-09 — BLOB as LOB:** The Firebird pack shall flag every `BLOB` column as a LOB, so the core refuses it as an order or cursor column.
- **E09-REQ-09 — SDL and CSDL:** WHEN the story 21.6 generators build the Firebird fixture snapshot, they shall produce the golden GraphQL SDL and OData CSDL fragments.
- **E09-REQ-10 — Unsupported type:** IF a column type is `TIME WITH TIME ZONE`, an array, `CSTRING`, `BLOB_ID`, `QUAD` or a BLOB sub-type above 1, THEN the Firebird pack shall report it unsupported.
- **E09-REQ-11 — Fingerprint query:** WHEN the drift check runs, the Firebird pack shall run `FingerprintHashed` on Firebird 4.0 and later, and `FingerprintText` on 3.0.
- **E09-REQ-11 — Fold:** WHEN the fingerprint rows return, the Firebird pack shall fold the in-scope row hashes with the core fold, in query order.
- **E09-REQ-11 — Version parity:** The Firebird pack shall hash the same row text on every version, so equal catalogs give equal fingerprints on 3.0 and 4.0+.
- **E09-REQ-12 — Permission denied:** IF a catalog or fingerprint query fails with GDS 335544352 (`no_priv`), THEN the Firebird pack shall throw `introspection-permission-denied` without the driver message.
- **E09-REQ-12 — Other errors:** IF a catalog query fails with any other error, THEN the Firebird pack shall pass the exception unchanged to the analyze orchestrator.

## Invariants & Boundaries

- Binding invariants: INV-7 (time bounds: 30 s per catalog command; run token honoured), INV-19 (no secret exposure: no driver message in errors), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the core `ISchemaReader`, `ITypeMapper`, scope matcher and fingerprint fold of [story 19.1](../../epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md); implement them, do not fork them.
- Must not change: the analyze run, snapshot building, hashing and storage of [story 20.1](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md), the Schema explorer of [story 20.3](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-browse-the-analyzed-schema-in-the-schema-explorer.md), and the SDL/CSDL generators of [story 21.6](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md).
- Follows: the PostgreSQL part of the same kind, [story 20.2 Developers analyze a PostgreSQL database and see its schema](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-postgresql-database-and-see-its-schema.md) (Decision Z3).
- Out of scope: bind and read conversions (story 25.3); other dialects.

## Verification

Inputs are the catalog fixture and its scripted rows ([dialect design, Fixture schema](../../../../arch-data-gateway/detail-design/dialects/firebird.md#fixture-schema)), played through the core `FakeDbConnection` (story 19.2). Golden files and counts: [dialect design, Golden sets](../../../../arch-data-gateway/detail-design/dialects/firebird.md#golden-sets).

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| FA-1 | Happy | 5.0 fixture, `ServerInfo` version `5.0.1`, `SchemaScope([], [])` | `ReadAsync` | `RawCatalog` equals `goldens/firebird/analyze/catalog-fb5.json`: 6 tables, 1 view, every `Schema ""`; the story 20.1 builder summary is `tables 6, views 1, tablesWithoutPk 1, unsupportedColumns 2` |
| FA-2 | Happy | The fake records the SQL it ran in FA-1 | Compare with the golden texts | Exactly `Relations, Columns, Keys, UniqueIndexesV5, ForeignKeys` in that order, byte-equal to `goldens/firebird/catalog/*.sql`; every command has `CommandTimeout 30` and zero parameters |
| FA-3 | Edge | 3.0 fixture (`ServerInfo` `3.0.12`); then 4.0 rows (`4.0.5`) | `ReadAsync` | 3.0: `UniqueIndexes` (no `RDB$CONDITION_BLR`) runs; summary `tables 6, views 1, tablesWithoutPk 1, unsupportedColumns 1`. 4.0: also `UniqueIndexes` |
| FA-4 | Edge | FA-1, with `TYPE_SAMPLES.ID` scripted as `IDENTITY_TYPE 0` (`GENERATED ALWAYS`) | Inspect `TYPE_SAMPLES` and `ORDERS` | `ORDERS.ID` `IsIdentity`, `IdentityAlways false` (BY DEFAULT), PK `[ID]`; `TYPE_SAMPLES.ID` `IsIdentity`, `IdentityAlways true`; `ORDERS` `Comment` and `RowEstimate null` as scripted; `C_COMPUTED` `IsComputed`; unique indexes `[UX_TS_VARCHAR]` only (expression, inactive and partial excluded); `CUSTOMERS.UniqueIndexes` holds the `EMAIL` constraint; `ORDER_LINES` FK → `RefTable "ORDERS"`, `RefColumns [ID]`; no `GTT_SCRATCH` |
| FA-5 | Edge | FA-1 | Inspect `"Order Lines"` and `CUSTOMERS.NAME` | Table name `Order Lines`; column `Note "A"`; `NAME` native `Display "VARCHAR(80) CHARACTER SET NONE"`, `ScalarType String` |
| FA-6 | Edge | FA-1 with `SchemaScope(["ORD*"], ["*LINES"])`; then `(["sales.orders"], [])`; then `([], [], IncludeViews: false)` | `ReadAsync` | First: `ORDERS` only (`ORDER_LINES` excluded; `Order Lines` excluded by the case-insensitive pattern). Second: empty catalog. Third: every table, no view |
| FA-7 | Happy | Native types T1–T27 (table below) | Build the native type, then `Supports` and `ToScalar` | Each `Name`, `Display` and `ScalarType` (or `Supports = false`) as in the table; `IsLob = true` exactly for the BLOB rows |
| FA-8 | Contract | FA-1 snapshot through the story 21.6 SDL and CSDL generators | Build | Byte-equal to `goldens/firebird/sdl/firebird-fixture.graphql` and `goldens/firebird/csdl/firebird-fixture.csdl.xml`. Examples: `type orders { id: BigInt! … total: Decimal! created_at: DateTime! … }`, `<EntityType Name="orders"><Key><PropertyRef Name="id"/></Key>…<Property Name="total" Type="Edm.Decimal" Nullable="false" Precision="12" Scale="2"/>`; `audit_log` and `open_orders` have query fields only; `c_time_tz` and `c_array` absent |
| FA-9 | Happy | 5.0 fingerprint rows: `ORDERS` R1, `ORDERS` R2, `TMP_X` R3, given as `CRYPT_HASH` bytes (hex below); scope `([], ["TMP_*"])`; then `([], [])` | `FingerprintAsync` with `ServerInfo` `5.0.1` | `sha256:589dd79c63be460e3e29b1eb8be693cc311835809d724b35db39fc674c9c42ab`; then `sha256:619da617deaf742c1593147d66bd5db544ef90d33556f96222ed3dfb1c5b7268`; SQL run: `FingerprintHashed` only |
| FA-10 | Contract | 3.0 rows holding the row texts R1, R2, R3 (`ROW_TEXT`) and the FA-9 scopes; `ServerInfo` `3.0.12` | `FingerprintAsync` | The same two values as FA-9; SQL run: `FingerprintText` only |
| FA-11 | Edge | FA-9 run twice; then R2 changed to `ORDERS\|STATUS\|2\|37\|0\|160\|0\|0\|4\|1\|-1` (VARCHAR 20 → 40) | `FingerprintAsync` | Equal values twice; a different value after the change |
| FA-12 | Exceptional | `Columns` scripted to throw `FbException [335544352]`; then `FbException [335544336]` | `ReadAsync` | `GatewayException(introspection-permission-denied)`, no driver message in `GatewayError`; then the `FbException` itself propagates |
| FA-13 | Exceptional (INV-7) | `Relations` scripted `BlockUntilCancelled`; run token cancelled at 30 s | `ReadAsync` | `OperationCanceledException`; no further query ran |
| FA-14 | Contract | Every catalog golden | Inspect | No parameter marker, no `?`, no user-supplied text; literals are only the fixed `'PRIMARY KEY'`, `'UNIQUE'`, `'FOREIGN KEY'` and `'\|'` |
| FA-15 | Contract | `HealthCheckSql` | Read | `SELECT 1 FROM RDB$DATABASE` |
| FA-16 | Happy (console) | Console through the BFF; a Firebird connection tested and saved through steps 1–2 (story 25.1); the mocked FirebirdClient scripted with the 5.0 fixture rows (FA-1) | The Connect stepper runs step 3 **Analyze**; then open the connection's Schema explorer and select `ORDERS` | Step 3 shows ✅ `Done` with its elapsed time; the table tree lists the 6 tables and the view `OPEN_ORDERS` (read-only marker), `AUDIT_LOG` carries the no-PK marker, `Order Lines` keeps its name and `GTT_SCRATCH` is absent; the `ORDERS` columns table shows `ID` `BIGINT`, `STATUS` `VARCHAR(20)`, `TOTAL` `NUMERIC(12,2)` and `CREATED_AT` `TIMESTAMP` |

### Native type goldens (FA-7)

One row per input (`RDB$FIELD_TYPE`, sub-type, length, char length, precision, scale, charset, dimensions).

| ID | Catalog input | `Name` / `Display` | ScalarType |
|---|---|---|---|
| T1 | 7, 0, 2, –, 0, 0 | `SMALLINT` | Int16 |
| T2 | 8, 0, 4, –, 0, 0 | `INTEGER` | Int32 |
| T3 | 16, 0, 8, –, 0, 0 | `BIGINT` | Int64 |
| T4 | 8, 1, 4, –, 9, −2 | `NUMERIC` / `NUMERIC(9,2)` | Decimal |
| T5 | 16, 2, 8, –, 18, −4 | `DECIMAL` / `DECIMAL(18,4)` | Decimal |
| T6 | 16, 0, 8, –, 0, −2 (legacy, no sub-type) | `NUMERIC` / `NUMERIC(18,2)` | Decimal |
| T7 | 26, 2, 16, –, 38, −6 | `DECIMAL` / `DECIMAL(38,6)` | BigDecimal |
| T8 | 26, 1, 16, –, 28, −2 | `NUMERIC` / `NUMERIC(28,2)` | Decimal |
| T9 | 26, 0, 16, –, 0, 0 | `INT128` | BigDecimal |
| T10 | 24 | `DECFLOAT` / `DECFLOAT(16)` | BigDecimal |
| T11 | 25 | `DECFLOAT` / `DECFLOAT(34)` | BigDecimal |
| T12 | 10 | `FLOAT` | Single |
| T13 | 27 | `DOUBLE PRECISION` | Double |
| T14 | 23 | `BOOLEAN` | Boolean |
| T15 | 12 | `DATE` | Date |
| T16 | 13 | `TIME` | Time |
| T17 | 35 | `TIMESTAMP` | DateTime |
| T18 | 29 | `TIMESTAMP WITH TIME ZONE` | DateTimeOffset |
| T19 | 14, 0, 40, 10, charset 4 | `CHAR` / `CHAR(10)` | String |
| T20 | 37, 0, 50, 50, charset 0 | `VARCHAR` / `VARCHAR(50) CHARACTER SET NONE` | String |
| T21 | 261, 1, charset 4 | `BLOB SUB_TYPE TEXT` | String |
| T22 | 14, 0, 16, 16, charset 1 | `BINARY` / `BINARY(16)` | Guid |
| T23 | 37, 0, 32, 32, charset 1 | `VARBINARY` / `VARBINARY(32)` | Binary |
| T24 | 261, 0 | `BLOB SUB_TYPE BINARY` | Binary |
| T25 | 28 | `TIME WITH TIME ZONE` | `false` (unsupported) |
| T26 | 8, dimensions 1 (`[3]`); 261, sub-type 2 | `ARRAY` / `INTEGER[3]`; `BLOB SUB_TYPE 2` | `false` |
| T27 | 40; 45; 9 | `CSTRING`; `BLOB_ID`; `QUAD` | `false` |

### Fingerprint goldens (FA-9 … FA-11)

| Row | Row text | SHA-256 (hex) |
|---|---|---|
| R1 | `ORDERS\|ID\|0\|16\|0\|8\|0\|0\|-1\|1\|1` | `da7f35af475257cea5c67a8684d2b3e42c75278ded69ef213371a575e1273e44` |
| R2 | `ORDERS\|STATUS\|2\|37\|0\|80\|0\|0\|4\|1\|-1` | `bcef57371036c0327701f33e0bd8c5f87f1ca8307d01fff94d9f20dcfc1e2c63` |
| R3 | `TMP_X\|A\|0\|8\|0\|4\|0\|0\|-1\|0\|-1` | `ec09f8bb084d3b984a3e52dee1f9a93c3411c1b73115911c51571a7aa0b87bc3` |

(`\|` stands for the `|` separator.) The two folds are the core fold of the lower-case hex row hashes: `sha256:589d…42ab` (R1, R2) and `sha256:619d…7268` (R1, R2, R3), written in full in FA-9.

| Requirement / invariant | Cases | Check method |
| --- | --- | --- |
| E09-REQ-02 (queries, variant, no version query, static SQL, command bounds, health check) | FA-2, FA-3, FA-14, FA-15 | Golden test (no DB) |
| E09-REQ-02 (relations, orphans, schemas, names, keys, identity, computed, comments) | FA-1, FA-3, FA-4, FA-5 | Unit (mocked driver) |
| E09-REQ-02 (scope, dotted pattern, views excluded) | FA-6 | Unit (mocked driver) |
| E09-REQ-09 | FA-7, FA-8 | Golden test (no DB) |
| E09-REQ-10 | FA-7 (T25–T27), FA-1 summary `unsupportedColumns` | Golden test (no DB) |
| E09-REQ-11 | FA-9, FA-10, FA-11 | Unit (mocked driver) |
| E09-REQ-12 | FA-12 | Unit (mocked driver) |
| E09-REQ-02, E09-REQ-09 (console) | FA-16 | Console (Playwright, mocked FirebirdClient) |
| INV-7 | FA-2 (`CommandTimeout 30`), FA-13 | Unit (mocked driver) |
| INV-19 | FA-12 (no driver message) | Unit |
| INV-26 | FA-1 … FA-16 run in the default test command with no database | CI |
| INV-27 | Claims RDB-A1 … RDB-A4 of the [dialect design](../../../../arch-data-gateway/detail-design/dialects/firebird.md#real-database-claims): opt-in `[Trait("Category","RealDb")]`, skipped by default, on the Real-DB claims list | Real-DB test (opt-in, designated environment) |

Verify: In the console, analyzing a Firebird connection from the Connect stepper against a mocked FirebirdClient scripted with the 5.0 fixture ends ✅ `Done`, and the Schema explorer lists its 6 tables and 1 view with their columns and native types; behind it, golden tests fix the catalog SQL, the native type map and the SDL and CSDL fragments, and the drift fingerprint is equal on 5.0, 4.0 and 3.0.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/epic-gw-u9-firebird-end-to-end.md
- design — [Firebird dialect design, Analyze](../../../../arch-data-gateway/detail-design/dialects/firebird.md#analyze--catalog-queries), [Type map](../../../../arch-data-gateway/detail-design/dialects/firebird.md#type-map--native-type--snapshot-type--graphql--edm), [Analyze members](../../../../arch-data-gateway/detail-design/dialects/firebird.md#analyze-members-story-1)
- design — [02 type map](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#type-map-normalized-snapshot-types), [06 hidden rules](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#hidden-rules), [12 cheap queries per dialect](../../../../arch-data-gateway/detail-design/12-background-jobs.md#cheap-queries-per-dialect)
- design — [13 dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — [Firebird dialect digest](../../../../research-data-gateway/digests/dialect-firebird.md), claims FB-11 … FB-15, FB-21, FB-23
- story — [story 20.1, Developers analyze a connection from the Connect stepper](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md); [story 20.2, Developers analyze a PostgreSQL database and see its schema](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-postgresql-database-and-see-its-schema.md); [story 20.3, Developers browse the analyzed schema in the Schema explorer](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-browse-the-analyzed-schema-in-the-schema-explorer.md)

## Notes

- Decision: 2026-12-14 (Decisions O3 and P1). Old E09 story 1: the Firebird introspection of the former R5 story 9, re-expressed as the pack's schema reader and type mapper; it follows story 25.1 (Connect).
- Decision: 2026-12-14 (P1 consolidation). The core provides `ITypeMapper.Supports` (C-2), comments and row estimate (C-3), `HealthCheckSql` (C-4), `ServerInfo` for the reader (C-5), the scope matcher, views flag and fold (C-6) and `IsLob` (C-8). The reader runs no version query; FA-9 values changed to the core fold (`589d…`, `619d…`); the `?` glob is dropped.
- Decision: 2026-12-14 (source: dialects/firebird.md, Analyze). The row estimate is null, because Firebird keeps no cheap row count.
- Decision: 2026-12-14 (source: dialects/firebird.md, Analyze, Identity row). A key generated by a `GEN_ID` trigger is not detected as identity; the generated value still comes back through `RETURNING` (story 25.4).
- Decision: 2026-12-14 (Decision P3; source: Firebird `doc/sql.extensions/README.identity_columns.txt`). `IdentityAlways` is `RDB$IDENTITY_TYPE = 0`, so story 25.4 emits `OVERRIDING SYSTEM VALUE` only for a supplied `GENERATED ALWAYS` key.
- Decision: 2026-12-14 (source: digest FB-23). Charset `NONE` text is decoded as UTF-8; real-DB claim RDB-C3 (story 25.1) checks legacy bytes.
- Decision: 2026-12-14 (Decisions N4 and O2). RDB-A1 … RDB-A4 go to the [Real-DB claims list](spike-real-db-verification.md) (C-15, story 25.6) and never block the story.
- Decision: 2026-12-14 (Decisions Z3 and Z4). PostgreSQL is the reference dialect; this Firebird Analyze part follows story 20.2, the PostgreSQL part of the same kind. It is visible on its own, because the Connect stepper's Analyze step (story 20.1) and the Schema explorer (story 20.3) exist: FA-16 is its console check. Its SDL and CSDL fragment goldens use the generators of story 21.6 and depend on no roadmap pack.
- Risk: high — a wrong catalog read or type map gives every Firebird client a wrong schema, wrong GraphQL and OData types and false drift alarms.
- Extra check: a second reviewer compares the 9 catalog SQL goldens with the system-table chapters of the Firebird 3.0 and 5.0 Language References before acceptance.
