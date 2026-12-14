---
id: 1
type: story
title: "Analyze SAP SQL Anywhere"
parent: "epic-gw-dialect-sql-anywhere"
covers: ["REQ-02"]
okrs: []
invariants: ["INV-7", "INV-19", "INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-anywhere.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-anywhere.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md"]
after: [6]
refined: true
hitl: false
risk: high
---

# Analyze SAP SQL Anywhere

## Description

An analyze run on an SAP SQL Anywhere connection reads its tables, views, columns, keys, comments and row estimates into the snapshot, with every native type mapped for GraphQL and OData. The drift check gets a stable fingerprint of the same catalog scope.

## Requirements

The catalog SQL, row mapping and type map live in the [dialect design, Analyze](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#analyze--catalog-queries) and [Type map](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#type-map--native-type--snapshot-type--graphql--edm); the members are in [Pack contracts, Analyze part](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#analyze-part-story-1).

- **REQ-02 — Catalog queries:** WHEN an analyze run reads the catalog, the schema reader shall run Q1, Q2, Q3 and Q4 of the dialect design in that order.
- **REQ-02 — Owner parameters:** The schema reader shall bind the five system owners of the dialect design as positional parameters of each catalog query.
- **REQ-02 — Time bound:** The schema reader shall pass the caller's cancellation token to each catalog query.
- **REQ-02 — Scope:** The schema reader shall drop every table and view that the core scope matcher excludes.
- **REQ-02 — `dbo` owner:** IF no include pattern starts with `dbo.`, THEN the schema reader shall drop the tables owned by `dbo`.
- **REQ-02 — Raw catalog:** The schema reader shall build each raw table and column as the dialect design row mapping states.
- **REQ-02 — Comments and estimates:** The schema reader shall return the table comments, column comments and table row estimates, with a null estimate for views.
- **REQ-02 — Type map:** The type mapper shall map each native type to the snapshot type of the dialect design type map.
- **REQ-02 — Unsupported types:** IF a native type is `varbit`, `long varbit`, `st_geometry` or unmapped, THEN the type mapper shall report it as not supported.
- **REQ-02 — SDL and CSDL:** WHEN R4 builds documents from the fixture snapshot, the neutral generators shall produce the golden GraphQL SDL and OData CSDL fragments.
- **REQ-02 — Health check:** The schema reader shall keep the core health-check query `SELECT 1`.
- **REQ-02 — Fingerprint:** WHEN the drift check runs, the schema reader shall return the core fold of the scoped fingerprint lines of the dialect design.
- **REQ-02 — Permission denied:** IF a catalog query fails with SQLCODE -121, THEN the schema reader shall throw `introspection-permission-denied` with `providerErrorNumber` -121.
- **REQ-02 — Other errors:** IF a catalog query fails with another `DbException`, THEN the schema reader shall pass it unchanged to R4.

## Invariants & Boundaries

- Binding invariants: INV-7 (time and size bounds: 30 s per catalog query), INV-19 (no secret exposure), INV-26 (spec-first tests), INV-27 (real-database tests)
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) and of R4 (implement them, do not fork them).
- Out of scope: the analyze run lifecycle, snapshot storage, annotation import and the drift job (R4); binding and reading values (story 7); other dialects; audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

The fixture and golden files are listed in the dialect design, [Analyze fixture](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#analyze-fixture) and [Golden files and runner](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#golden-files-and-runner).

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| SAA-1 REQ-02 Catalog queries, Owner parameters | The catalog SQL constants | Byte-equal to Q1–Q4 and the fingerprint query; each has exactly five `?` markers; no `'` other than the fingerprint's `'|'` separators and `'SHA256'` | Golden test (no DB) |
| SAA-2 REQ-02 Raw catalog, Comments and estimates | Scripted connection (core doubles) with the fixture rows for Q1–Q4; `ReadAsync` | Raw catalog equals the golden: 6 tables and 1 view in `table_id` order; `orders` comment "Customer orders", estimate 1200; `customers."full name"` comment "Display name"; view estimate null; `documents.body` is a LOB; `orders.id` and `documents.id` identity, `IdentityAlways` false; `order_lines.amount` computed; `customers` has no PK and one unique index; `order_lines` FK to `sales.orders(id)` | Unit (mocked driver) |
| SAA-3 REQ-02 Catalog queries, Time bound; INV-7 | SAA-2; inspect the commands received | Q1, Q2, Q3, Q4 in that order; each with the 5 owners `SYS`, `rs_systabgroup`, `SA_DEBUG`, `diagnostics`, `ml_server`, `CommandTimeout = 30`, and the caller's token | Unit (mocked driver) |
| SAA-4 REQ-02 Scope, `dbo` owner | SAA-2 with `Include = ["sales.*", "dbo.*"]`, `Exclude = []`; then `Include = []`; then `IncludeViews = false` | First: `dbo.legacy_items` and `sales.tmp_import` present; second: `dbo.legacy_items` absent; third: the view absent, the 6 tables kept | Unit (mocked driver) |
| SAA-5 REQ-02 Raw catalog | Column rows with `"default"` = `AUTOINCREMENT`, `  global autoincrement (1000000)`, `autoincrement_seed()`, null; `base_type_str` null on `varchar` width 20 | Identity true, true, false, false; `Display` = `varchar(20)` (design fallback `name(width[,scale])`) | Unit |
| SAA-6 REQ-02 Type map | Every row of the type-map golden: 28 mapped native names, `numeric` and `decimal` each at precision 28 and 29 | Each equals the golden snapshot type; `numeric(28,2)` → Decimal, `numeric(29,2)` → BigDecimal, `unsigned bigint` → Decimal, `tinyint` → Int16 | Golden test (no DB) |
| SAA-7 REQ-02 Unsupported types | `varbit`, `long varbit`, `st_geometry`, `my_unknown` | Not supported, each | Unit |
| SAA-8 REQ-02 Unsupported types | Fixture snapshot built by R4 from SAA-2 | `tables 6`, `views 1`, `tablesWithoutPk 1` (customers), `unsupportedColumns 2` (`c_varbit`, `c_geom`) | Unit |
| SAA-9 REQ-02 SDL and CSDL | Fixture snapshot through the R4 SDL builder | Byte-equal to the SDL golden: `orders.id: BigInt!`, `total: Decimal!`, `created_at: DateTime!`, `c_tinyint: Int`, `c_unsigned_int: BigInt`, `c_unsigned_bigint: Decimal`, `c_time: String`, `c_uniqueidentifier: ID`, `c_long_binary: Base64`; no `c_varbit` or `c_geom` | Golden test (no DB) |
| SAA-10 REQ-02 SDL and CSDL | Fixture snapshot through the R4 CSDL builder | Byte-equal to the CSDL golden: `orders` key `id`; `c_tinyint` `Edm.Int16`, `c_unsigned_smallint` `Edm.Int32`, `c_date` `Edm.Date`, `c_time` `Edm.TimeOfDay`, `c_timestamp_with_time_zone` `Edm.DateTimeOffset`, `c_numeric_40` `Edm.Decimal`; `customers` has no key and is read-only: a complex type with a function import, not an entity set (Decision Y13) | Golden test (no DB) |
| SAA-11 REQ-02 Fingerprint | Fingerprint rows for all 9 fixture objects | Equals the golden `sha256:…`; rows of `dbo.legacy_items` and `sales.tmp_import` not folded | Unit (mocked rows) |
| SAA-12 REQ-02 Fingerprint | SAA-11 with a changed `row_hash` on `sales.orders.status`; then on `sales.tmp_import.id` | First: a different value; second: the SAA-11 value | Unit (mocked rows) |
| SAA-13 REQ-02 Fingerprint | 5,000 scripted rows, fingerprinted twice | Same 71-character value both times | Unit (mocked rows) |
| SAA-14 REQ-02 Permission denied; INV-19 | Q2 throws SQLCODE -121 (ODBC shape and provider shape) | `introspection-permission-denied`, `providerErrorNumber -121`, no driver message | Unit (mocked driver) |
| SAA-15 REQ-02 Other errors | Q1 throws SQLCODE -308 | The `DbException` reaches R4 unchanged | Unit (mocked driver) |
| SAA-16 REQ-02 Health check | The schema reader's health-check query | `SELECT 1` (core default) | Unit |
| INV-19 | Q1–Q4 and the fingerprint query | No `SYSUSER` password column is selected | Golden test (no DB) |
| INV-26 | The default test command | Every case above runs with no database; the real-DB case is skipped | CI run |
| INV-27 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates): the test creates owner `gw_test_sa` with the fixture tables and view on SAP SQL Anywhere 17, then analyzes `gw_test_sa.*` | Raw catalog matches the fixture apart from owner and ids; `SYSDOMAIN` names match the type map; identity text is `autoincrement`; fingerprint unchanged on a second run, changed after `ALTER TABLE … ADD`; afterwards the test drops the view, tables and user `gw_test_sa`, confirms `SELECT COUNT(*) FROM SYS.SYSUSER WHERE user_name = ?` returns 0, and reports the removal | Real-DB test (opt-in) |

Verify: The SAP SQL Anywhere catalog SQL, type-map, SDL and CSDL golden tests pass with no database, and analyzing the fixture through a mocked driver gives 6 tables, 1 view, 1 table without a PK, 2 unsupported columns and a stable scoped fingerprint.

## References

- parent — [epic-gw-dialect-sql-anywhere](../epic-gw-dialect-sql-anywhere.md), section Requirements
- design — [dialects/sql-anywhere.md](../../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#analyze--catalog-queries), sections Analyze, Type map, Pack contracts (Analyze part), Testing
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), section Dialect pack
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md), [12-background-jobs.md](../../../../arch-data-gateway/detail-design/12-background-jobs.md#cheap-queries-per-dialect), section Cheap queries per dialect
- research — [SAP SQL Anywhere dialect digest](../../../../research-data-gateway/digests/dialect-sql-anywhere.md#catalog-views), section Catalog views
- story — [R4 story 3](../../../../initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md), [R4 story 2](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md), [core story 7](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md) (ADO.NET doubles), [Analyze Firebird](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/story-analyze-firebird.md)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#sap-sql-anywhere), section 2 (SA-RDB-3)

## Notes

- Decision: 2026-12-14 (Decisions O3 and P1). Takes over the introspection part of former R5 story 10, as the pack's schema reader and type mapper; REQ-01 renumbered REQ-02.
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Analyze and Decisions and open items). `dbo` is treated as a system owner unless an include pattern names it, because it owns the Transact-SQL compatibility views; a database whose tables are owned by `dbo` includes `dbo.*`.
- Decision: 2026-12-14 (P1 consolidation, source: core story 1). Comments and row estimates use the core raw-catalog fields; `Supports` replaces a pack-local check; the health check is the core default; `IncludeViews` and the core scope matcher apply the scope; the core fold computes the fingerprint, so the SAA-11 golden is unchanged.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver from the SQL Reference (claims SA-C1 and SA-T1 of the digest); the real-DB case runs only on a DevOps environment the user designates and never blocks the story.
- Assumption: the system-owner list and the identity text in `SYSTABCOL."default"` are not tabulated in the manual (real-DB claim SA-RDB-3).
- Waits on 6 (Connect) because: the reader runs on the pack's driver modes and error info.
- Waits on 5.3 (R4 analyze a schema) because: R4 analyze orchestration calls the reader and builds the snapshot of SAA-8.
- Waits on 5.2 (R4 SDL and CSDL) because: the SDL and CSDL fragment goldens run the R4 generators.
- Waits on 9.1 (Analyze Firebird) because: Decision O1 builds each Firebird reference part before the same SAP SQL Anywhere part.
- Risk: high — a wrong catalog read hides tables or mistypes columns in every GraphQL and OData schema of an SAP SQL Anywhere customer.
- Extra check: a reviewer compares the Q1–Q4 column names with the system-view chapters of the SQL Reference (S1).
- Decision: 2026-12-14 (Decision Y13, architect R&D; PR review finding 1). A keyless table is a complex type read through a function import in the CSDL golden, because CSDL 4.01 §6.5 requires the type of an entity set to have a key (SAA-10).
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
