---
id: 1
type: story
title: "Analyze MariaDB"
parent: "epic-gw-dialect-mariadb"
covers: ["REQ-02", "REQ-10", "REQ-11", "REQ-12", "REQ-13"]
okrs: []
invariants: ["INV-26", "INV-27"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mariadb.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mysql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mariadb.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [6, "12.1"]
refined: true
hitl: false
risk: high
---

# Analyze MariaDB

## Description

A developer analyzes a MariaDB connection and gets a snapshot where system-versioned tables are tables, sequences are absent, JSON and UUID columns have their own types, and every other rule is the MySQL one.

## Requirements

- **REQ-02 — Table statement:** WHEN analyze runs, the MariaDB schema reader shall read `BASE TABLE`, `SYSTEM VERSIONED` and `VIEW` rows with the MariaDB `Tables` statement.
- **REQ-02 — Column statement:** WHEN analyze runs, the MariaDB schema reader shall read columns with the MariaDB `Columns` statement, which adds `IS_GENERATED`.
- **REQ-02 — Shared statements:** The MariaDB schema reader shall reuse the MySQL unique-key, foreign-key, fingerprint and health statements unchanged.
- **REQ-02 — JSON check statement:** WHEN the catalog is read, the MariaDB schema reader shall read the check constraints of the database with the `JsonChecks` statement.
- **REQ-02 — Transactional writes:** The MariaDB schema reader shall set `RawTable.TransactionalWrites` by the MySQL rule, so Aria, MyISAM and MEMORY tables are false (Decision Y18).
- **REQ-02 — Kinds:** The MariaDB schema reader shall map `SYSTEM VERSIONED` to `Table` and drop `SEQUENCE` and `TEMPORARY` rows.
- **REQ-02 — Computed:** The MariaDB schema reader shall mark a column computed exactly when `IS_GENERATED = 'ALWAYS'`.
- **REQ-02 — Inherited rules:** The MariaDB schema reader shall apply the MySQL parameter, timeout, scope, comment, row-estimate, LOB and identity rules unchanged.
- **REQ-02 — SDL and CSDL:** WHEN R4 projects the MariaDB fixture snapshot, the R4 generators shall produce the golden SDL and CSDL fragments.
- **REQ-10 — JSON detection:** WHEN a `longtext` column has a `json_valid` check on itself (whitespace and case ignored), the MariaDB reader shall set its native name to `json`.
- **REQ-10 — Type map deltas:** The MariaDB type mapper shall map `json` to Json and `uuid` to Guid, both with `DbType.String`.
- **REQ-10 — Inherited map:** The MariaDB type mapper shall map every other native name as the MySQL type mapper does.
- **REQ-11 — Unsupported types:** IF a native type is `inet4`, `inet6`, `vector`, a geometry type or unmapped, THEN the MariaDB type mapper `Supports` shall return false.
- **REQ-12 — Fingerprint:** WHEN the drift check runs, the MariaDB schema reader shall drop sequence rows before `CatalogFingerprint.Fold`.
- **REQ-13 — Permission error:** IF a catalog statement raises `MySqlException` 1044, 1142, 1143 or 1227, THEN the MariaDB schema reader shall throw `introspection-permission-denied`.

## Invariants & Boundaries

- Binding invariants: INV-26 (spec-first tests), INV-27 (real-database tests). The inherited parameter, timeout and logging rules (INV-1, INV-7, INV-19) are proven once by MySQL AN-6 and AN-13 on the shared code and are not repeated.
- Must not change: the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) and R4; the MySQL reader's behaviour for MySQL (derive, do not edit).
- Out of scope: analyze orchestration, snapshot storage, the drift job and the SDL/CSDL generators (R4); audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

The fixture is the [MySQL Analyze fixture schema](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze-fixture-schema) with the [MariaDB fixture changes](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#analyze-fixture-changes), given as scripted driver rows; goldens are named in the same design section.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AA-1 | Contract | The MariaDB `Tables`, `Columns` and `JsonChecks` constants; the reader's unique-key, FK, fingerprint and health statements | Compare with the catalog goldens; reference-compare the others with the MySQL constants | Byte-equal to the design; the other four are the MySQL constants |
| AA-2 | Happy | Fixture rows for the five statements; scope `Exclude ["sales.tmp_*"]` | `ReadAsync` | `RawCatalog` equals the raw-catalog golden: 8 relations (the 7 MySQL ones plus `price_history` as `Table`); no `order_seq`, no `tmp_scratch`; `c_json` has `Name json`, `Display longtext`; `c_uuid` has `Name uuid`; no `uq_zoo_lower` |
| AA-2b | Edge (Decision Y18) | `Tables` rows with `TRANSACTIONS`: `orders` `YES` (InnoDB); a table `aria_log` `NO` (Aria, `TRANSACTIONAL=1`) | `ReadAsync` | `TransactionalWrites` true for `orders`, false for `aria_log` |
| AA-3 | Edge | Check clauses for the `longtext` column `c_doc`: ``json_valid(`c_doc`)``; ``JSON_VALID( `c_doc` )``; ``json_valid(`c_other`)``; ``json_valid(`c_doc`) and `c_doc` <> ''``; and ``json_valid(`v`)`` on a `varchar(40)` column `v` | JSON check match and `ReadAsync` | `c_doc` becomes `json` for the first two only; `v` stays `varchar` (only `longtext` qualifies) |
| AA-4 | Happy | The native-to-scalar golden: the MySQL file plus `json`, `uuid`, `inet4`, `inet6` | `Supports`, `ToScalar`, `ToDbType` | MySQL rows unchanged; `json` → Json / String; `uuid` → Guid / String; `Supports` false for `inet4`, `inet6`, `vector` |
| AA-5 | Edge | `COLUMNS` rows: `IS_GENERATED ALWAYS` with `EXTRA VIRTUAL GENERATED`; `NEVER` with `EXTRA auto_increment`; `NEVER` with `EXTRA INVISIBLE` | Read | Computed, not identity; identity, not computed; neither |
| AA-6 | Happy | Real `MySqlParameter` (no connection); Guid `0f8fad5b-d9cb-469f-a165-70867728950e` for `uuid`; null for `uuid`; a scripted reader returning that text for a `uuid` column | `Bind`; `Read` | `MySqlDbType VarChar` with value `"0f8fad5b-d9cb-469f-a165-70867728950e"`; `DBNull.Value`; `Read` returns the `Guid` |
| AA-7 | Happy | The AA-2 `RawCatalog` through the R4 snapshot builder | Build the snapshot | Summary `tables 7, views 1, columns 58, unsupportedColumns 4, tablesWithoutPk 1` (`c_bit64`, `c_point`, `c_vector`, `c_inet6`) |
| AA-8 | Happy | The AA-7 snapshot | R4 SDL generator; core EDM builder and the R4 CSDL writer | Equal to the SDL and CSDL goldens; `c_json: String` / `Edm.String`; `c_uuid: ID` / `Edm.Guid`; `price_history` present with key `id` |
| AA-9 | Contract | The MariaDB pack after this story | `Resolve(mariadb, Read)` | `Parts = Connect \| Analyze`; `dialect-read-not-available` (501) until story 7 ships |
| AA-10 | Edge | Scripted fingerprint rows of the fixture, with `price_history` rows typed `SYSTEM VERSIONED`; then the same rows plus three column rows of `order_seq` typed `SEQUENCE` | `FingerprintAsync` each | Both values are equal (sequence rows dropped); `price_history` rows are kept; the value is `CatalogFingerprint.Fold` of the kept `table_name\|row_hash` lines |
| AA-11 | Exceptional (reuse) | MySQL AN-7 (1044, 1142, 1143, 1227, then 3024) run over both readers | `ReadAsync` each | `introspection-permission-denied` for the first four; 3024 propagates unchanged |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-02 | AA-1, AA-2, AA-2b, AA-5, AA-7, AA-8, AA-9 | MariaDB catalog SQL deltas, raw catalog, kinds, computed, summary, SDL and CSDL fragments | Golden test + unit (mocked driver) |
| REQ-10 | AA-3, AA-4, AA-6 | JSON detection; `json` and `uuid` mapped; uuid bind and read | Unit |
| REQ-11 | AA-4, AA-7 | `Supports` false; four columns `Unsupported` | Unit + golden test |
| REQ-12 | AA-10 | Sequence rows outside the fingerprint | Unit (mocked driver) |
| REQ-13 | AA-11 | `introspection-permission-denied` for the four privilege errors | Unit (parametrized over both readers) |
| INV-26 | Default test command | Every case above passes with no database; the real-DB case is skipped by its trait | CI default run |
| INV-27 | Designated real-DB test RDB-MA-2 (opt-in `[Trait("Category","RealDb")]`, runs only on a DevOps environment the user designates), on MariaDB 12.3 LTS. The test creates, with the prefix `gw_rdb_<runId>_`, the fixture tables (a `JSON` column, a `UUID` column, a system-versioned table) and a sequence, and runs analyze twice | `JSON` appears as `longtext` with a `json_valid` row in `CHECK_CONSTRAINTS`; `uuid` has `DATA_TYPE = 'uuid'`; the sequence is not a relation; the system-versioned table is a `Table`; the fingerprint is equal on both runs. Afterwards every `gw_rdb_<runId>_` table, view and sequence is dropped, and Q-MY-TAB `SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME LIKE 'gw\|_rdb\|_<runId>\|_%' ESCAPE '\|'` returning 0 is reported as the cleanup evidence | Real-DB test (opt-in) |

Verify: Golden tests fix the MariaDB catalog SQL deltas, the native-type map with JSON and UUID, and the SDL and CSDL fragments of the fixture; analyzing the fixture through a mocked driver gives the expected raw catalog and summary.

## References

- parent — [epic-gw-dialect-mariadb](../epic-gw-dialect-mariadb.md), section Requirements
- design — [MariaDB dialect design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#analyze--catalog-queries), sections Analyze, Type map, [Analyze contract](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#analyze-contract) and [Analyze fixture changes](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#analyze-fixture-changes)
- design — [MySQL dialect design](../../../../arch-data-gateway/detail-design/dialects/mysql.md#analyze--catalog-queries), inherited catalog rules
- design — [12-background-jobs.md](../../../../arch-data-gateway/detail-design/12-background-jobs.md#cheap-queries-per-dialect), [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md), [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#type-map-normalized-snapshot-types)
- research — [MariaDB dialect digest](../../../../research-data-gateway/digests/dialect-mariadb.md) (MA-8 … MA-12)
- sibling — [Analyze MySQL](../../epic-gw-dialect-mysql/tickets/story-analyze-mysql.md) (base reader and mapper, inherited tests)
- claims — [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#cleanup-evidence-queries), RDB-MA-2, Q-MY-TAB

## Notes

- Waits on 6 (Connect), `5.3` (R4 analyze orchestration, AA-7), `5.2` (R4 SDL/CSDL generators, AA-8) and `12.1` (Analyze MySQL, whose reader, mapper and hooks this story derives from) because: these entry pins are the real prerequisites of the cases above.
- Decision: 2026-12-14 (MySQL reuse). This story reuses the MySQL schema reader and type mapper and overrides only the `Tables` and `Columns` statements, `IsComputed`, `KindOf`, `CompleteAsync` and the JSON, UUID and unsupported-type mappings.
- Decision: 2026-12-14 (source: [MariaDB design](../../../../arch-data-gateway/detail-design/dialects/mariadb.md#analyze--catalog-queries), JSON columns row). JSON detection matches the check clause ``json_valid(`col`)``, not the constraint name; RDB-MA-2 checks the real text.
- Decision: 2026-12-14 (P1 consolidation). The shared fingerprint statement returns `table_type`, so `KindOf` drops `SEQUENCE` rows before folding and a sequence change no longer moves the fingerprint.
- Decision: 2026-12-14 (Decisions O3, P1, P3). Takes over the introspection part of former R5 story 7; `AUTO_INCREMENT` columns are `IsIdentity` with `IdentityAlways = false`.
- Risk: high — a missed JSON or UUID mapping or a sequence read as a table corrupts every MariaDB GraphQL and OData schema built from the snapshot.
- Extra check: before merge, a reviewer compares the MariaDB native-to-scalar golden with the MariaDB data-type reference for `json`, `uuid`, `inet4`, `inet6` and `vector`.
- Decision: 2026-12-14 (Decision Y18, architect R&D; PR review finding 6). As MySQL, the tables statement reads `information_schema.ENGINES.TRANSACTIONS`; an Aria table is not transactional even with `TRANSACTIONAL=1` (MariaDB Aria page: "the table does not actually support transactions"), so writes to it are refused by validator V3 (AA-2b).
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
