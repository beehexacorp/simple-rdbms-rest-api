---
id: 1
type: story
title: "Analyze PostgreSQL"
parent: "epic-gw-dialect-postgresql"
covers: ["REQ-02"]
okrs: []
invariants: ["INV-1", "INV-7", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [6, "5.3", "5.2", "10.1"]
refined: true
hitl: false
risk: high
---

# Analyze PostgreSQL

## Description

A developer analyzes a PostgreSQL database and gets a schema snapshot with its tables, views, columns, keys and foreign keys, and every column typed or marked unsupported. The background drift check gets a stable fingerprint of the same catalog.

## Requirements

- **REQ-02 — Catalog queries:** WHEN an analyze run starts, the PostgreSQL pack shall read the catalog with the four static queries of the PostgreSQL design.
- **REQ-02 — Scope parameter:** The PostgreSQL pack shall pass the schema scope to every catalog query only as the `@schemas` parameter.
- **REQ-02 — Literal schemas:** WHEN every include pattern names a literal schema, the PostgreSQL pack shall set `@schemas` to those distinct schema names in pattern order.
- **REQ-02 — Open scope:** WHEN an include pattern has a wildcard schema or the include list is empty, the PostgreSQL pack shall set `@schemas` to DBNull.
- **REQ-02 — Scope filter:** WHEN catalog rows arrive, the PostgreSQL pack shall apply table patterns, excludes and the views flag through the core scope matcher.
- **REQ-02 — Command timeout:** The PostgreSQL pack shall run each catalog query with the connection's command timeout of at most 30 s.
- **REQ-02 — Raw catalog:** WHEN the catalog queries return, the PostgreSQL pack shall build the raw catalog by the mapping table of the PostgreSQL design.
- **REQ-02 — Identity kind:** The PostgreSQL pack shall mark a column `IdentityAlways` only when the column is a `GENERATED ALWAYS` identity.
- **REQ-02 — Native type:** WHEN the PostgreSQL pack reads a column, it shall build the column's native type by the rules of the PostgreSQL type map.
- **REQ-02 — Scalar type:** The PostgreSQL pack shall map each supported native type to the snapshot scalar type of the PostgreSQL type map.
- **REQ-02 — Unsupported type:** IF a native type is in the unsupported row of the type map, THEN the PostgreSQL pack shall report the type as unsupported.
- **REQ-02 — SDL fragment:** WHEN the R4 generator projects the PostgreSQL fixture snapshot, it shall produce the golden GraphQL SDL fragment.
- **REQ-02 — CSDL fragment:** WHEN the R4 writer projects the PostgreSQL fixture snapshot, it shall produce the golden OData CSDL fragment.
- **REQ-02 — Health query:** The PostgreSQL pack shall keep the core default health-check query.
- **REQ-02 — Fingerprint:** WHEN the drift check runs, the PostgreSQL pack shall return the fold of the in-scope fingerprint row hashes in byte order.
- **REQ-02 — Permission denied:** IF SQLSTATE `42501` interrupts a catalog or fingerprint query, THEN the PostgreSQL pack shall return `introspection-permission-denied`.
- **REQ-02 — Other failures:** IF any other error interrupts a catalog query, THEN the PostgreSQL pack shall pass that error unchanged to the analyze run.
- **REQ-02 — Registered parts:** WHEN this story ships, the PostgreSQL pack shall declare the Connect and Analyze parts.
- **REQ-02 — Quiet logs:** The PostgreSQL pack shall log only counts and durations while it reads the catalog.

The queries, the raw-catalog mapping, the type map and the fingerprint query are in the [PostgreSQL design, Analyze](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#analyze--catalog-queries) and [Type map](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#type-map--native-type--snapshot-type--graphql--edm).

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values: the scope is the only catalog parameter), INV-7 (time and size bounds: each catalog command ≤ 30 s), INV-19 (no secret exposure in analyze logs)
- Must not change: the neutral contracts of the [core pipeline](../../epic-gw-core-pipeline/epic-gw-core-pipeline.md) and R4 (implement them, do not fork them); the legacy service under `src/SimpleRDBMSRestfulAPI`.
- Out of scope: analyze orchestration, snapshot hashing and storage (R4 story 3); the drift job's comparison (R4 story 9); the SDL and CSDL generators (R4 story 2); other dialects; audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

The fixture is given to the reader as scripted catalog rows, one script per catalog query, on the core story 7 doubles. Golden file names are relative to the pack's golden root ([design Testing](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles)).

PostgreSQL fixture schema:

- `public.orders`: `id int8 GENERATED ALWAYS AS IDENTITY` (PK `orders_pkey`), `customer_id int8` null (FK `fk_orders_customer` → `public.customers_pk(id)`), `status varchar(20)`, `total numeric(12,2)`, `created_at timestamptz`, `shipped_at timestamptz` null, `note text` null; table comment `Customer orders`.
- `public.order_lines`: `order_id int8`, `line_no int4`, `qty int2`; PK `order_lines_pkey(order_id, line_no)`; FK `fk_lines_order(order_id)` → `public.orders(id)`.
- `public.customers_pk`: `id int8` PK; `email citext`, unique `uq_cust_email(email)`.
- `public.type_zoo`: PK `id uuid` and one column per native type of the type map: `c_bool`, `c_int2`, `c_int4`, `c_int8`, `c_num numeric(28,4)`, `c_big numeric(38,10)`, `c_num_free numeric`, `c_money`, `c_real`, `c_double`, `c_text`, `c_varchar varchar(40)`, `c_char bpchar(3)`, `c_name`, `c_citext`, `c_date`, `c_time time(6)`, `c_ts timestamp(3)`, `c_tstz`, `c_bytea`, `c_json`, `c_jsonb`, `c_xml`, `c_enum public.order_status` (enum), `c_domain public.positive_int` (domain over `int4`), `c_total numeric(14,2) GENERATED ALWAYS AS (…) STORED`, and the unsupported `c_interval interval`, `c_int_arr int4[]` and `c_timetz timetz` (30 columns).
- `archive.audit_log`: `at timestamptz`, `msg text`; no PK and no unique key.
- `public.open_orders`: a view with `id`, `status`.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC1-1 | Contract (INV-1) | The catalog SQL texts `Relations`, `Columns`, `Keys`, `ForeignKeys`, `Fingerprint`, `Health` | Compare with `analyze/catalog/*.sql` | Byte-equal to the SQL texts of the PostgreSQL design; `@schemas` is the only parameter marker; every function is `pg_catalog`-qualified or built in |
| AC1-2 | Happy | Fixture rows for the four queries | Read with server 19 and an empty scope | `RawCatalog` equals `analyze/fixture-rawcatalog.json`: 6 relations in (schema, name) byte order; `orders`, `order_lines`, `customers_pk`, `type_zoo` and `audit_log` are `Table`, `open_orders` is `View`; `IsDefaultSchema` true for `public`, false for `archive`; PKs `[id]`, `[order_id, line_no]`, `[id]`, `[id]`, none; unique index `uq_cust_email [email]`; FKs `fk_orders_customer` and `fk_lines_order`; `orders` has `Comment = "Customer orders"` and the scripted `RowEstimate`; `orders.id` has `IdentityAlways = true` |
| AC1-3 | Happy | The 30 `type_zoo` natives plus the other fixture natives | `ToScalar`, `Supports`, `ToDbType` each | Equals `analyze/native-to-scalar.json`: `numeric(28,4)` → Decimal; `numeric(38,10)` and unconstrained `numeric` → BigDecimal; `money` → Decimal; `bpchar(3)`, `name`, `citext` and `enum:public.order_status` → String; `time(6)` → Time; `timestamp(3)` → DateTime; `timestamptz` → DateTimeOffset; `json` and `jsonb` → Json; `uuid` → Guid; `Supports` false only for `interval`, `_int4` and `timetz` |
| AC1-4 | Edge | `type_mod` values 786438 (`numeric(12,2)`); 2490382 (`numeric(38,10)`); −1 (`numeric`); 329730 (`numeric(5,-2)`, PostgreSQL 15+); 44 (`varchar(40)`); 3 (`timestamp(3)`); `numeric(29,0)`; `numeric(28,28)` | Build the native type, then `ToScalar` | (12,2); (38,10); null and null; (5,−2) → Decimal; `Length` 40; `Precision` 3; BigDecimal; Decimal |
| AC1-5 | Edge | Column rows for the domain `positive_int` over `int4`; a domain over a domain; the enum; identity `a` and `d`; generated `s` and `v`; a view column | Read and map | `Name int4`, `Display positive_int`, Int32; unsupported; `Name enum:public.order_status`, String; `IsIdentity` true for both, `IdentityAlways` true for `a` only; `IsComputed` true for both; view column `Nullable = true` |
| AC1-6 | Happy | Scopes `Include ["public.*", "archive.audit_log"]`; `["*.orders"]`; `[]`; `[]` with `IncludeViews: false` | Read each | Each of the four commands has one `text[]` parameter `@schemas` holding `["public", "archive"]`; DBNull; DBNull; DBNull; each command has `CommandTimeout 30`; with `IncludeViews: false` the `RawCatalog` has no `open_orders` |
| AC1-7 | Exceptional | The `Columns` script throws `PostgresException` `42501`; another run throws `57014` | Read each | `introspection-permission-denied`; the `57014` exception propagates unchanged |
| AC1-8 | Happy | 46 scripted fingerprint rows, one per fixture column | Fingerprint twice; then with two rows swapped; then with an added `public.tmp_x` row under `Exclude ["*.tmp_*"]` | Value equals `analyze/fingerprint.txt`, the same on both runs; a different value after the swap; the original value with the excluded row |
| AC1-9 | Happy | The fixture `RawCatalog` and the type mapper through the R4 snapshot builder | Build the snapshot | Summary `tables 5, views 1, columns 46, unsupportedColumns 3, tablesWithoutPk 1`; the three unsupported columns are marked and hidden |
| AC1-10 | Happy | The AC1-9 snapshot | R4 SDL generator | Equals `analyze/fixture.graphql`: in `type_zoo`, `id: ID!`, `c_int8: BigInt`, `c_big: Decimal`, `c_tstz: DateTime`, `c_bytea: Base64`, `c_json: String`, `c_enum: String`; no `c_interval`, `c_int_arr` or `c_timetz`; the archive table is `archive_audit_log` |
| AC1-11 | Happy | The AC1-9 snapshot | Core EDM builder and R4 CSDL writer | Equals `analyze/fixture.csdl.xml`: `c_num` is `Edm.Decimal` with Precision 28 and Scale 4; `c_ts` is `Edm.DateTimeOffset`; `c_time` is `Edm.TimeOfDay`; `type_zoo` key `id` (`Edm.Guid`); `orders.id` has `Core.Computed`; `open_orders` is a complex type with a function import, not an entity set (keyless, Decision Y13) |
| AC1-12 | Contract | The PostgreSQL pack after this story | Resolve `postgresql` for Read | `Parts = Connect \| Analyze`; `dialect-read-not-available` (501) until story 7 ships |
| AC1-13 | Contract (INV-19) | AC1-2 … AC1-8 with a recording logger | Inspect logs | Records hold counts and durations only: no connection string, no comment text, no SQL text |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-02 Catalog queries, Scope parameter | AC1-1 | Catalog SQL equals the goldens; one parameter | Golden test (no DB) |
| REQ-02 Raw catalog, Identity kind | AC1-2, AC1-5 | Expected `RawCatalog`; `IdentityAlways` only for `a` | Unit (mocked driver) |
| REQ-02 Native type, Scalar type, Unsupported type | AC1-3 … AC1-5 | Native types and scalar map; unsupported types | Unit |
| REQ-02 Literal schemas, Open scope, Scope filter, Command timeout | AC1-6 | `@schemas` value per scope; 30 s timeout; views flag | Unit (mocked driver) |
| REQ-02 Permission denied, Other failures | AC1-7 | Registry code; other errors unchanged | Unit (mocked driver) |
| REQ-02 Fingerprint, Health query | AC1-8; the reader's health-check SQL | Stable, order-sensitive, scope-aware fingerprint; `SELECT 1` | Unit (mocked driver) |
| REQ-02 SDL fragment, CSDL fragment | AC1-9 … AC1-11 | Summary, SDL and CSDL fragments | Golden test (no DB) |
| REQ-02 Registered parts | AC1-12 | Parts and registry code | Unit |
| INV-1 | AC1-1, AC1-6 | Static SQL; the scope only as `@schemas` | Golden + unit |
| INV-7 | AC1-6 | `CommandTimeout 30` on every catalog command | Unit |
| INV-19, REQ-02 Quiet logs | AC1-13 | No secret, comment or SQL text in logs | Log assertion |
| REQ-02 (real DB) | Real-DB claim R7-PG-2 in the [Real-DB claims list](../../epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md#3--postgresql): opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates, PostgreSQL 19 first, then 18 and 12 when provided. The test creates schemas `gwtest_<run>` and `gwtest_<run>_archive` with the fixture objects (enum, domain, both identity kinds, a stored generated column; on 18 and 19 also a virtual one; `citext` only if it already exists, never installed) plus a partitioned table with one partition, and analyzes twice | `RawCatalog` matches the fixture except the schema names and `IsDefaultSchema`; the partition is absent and its parent present; the fingerprint is equal on both runs and on a database with an ICU default collation; `row_estimate` is null on 14+ before `ANALYZE`; comments arrive; `IdentityAlways` only on the `GENERATED ALWAYS` column. `DROP SCHEMA … CASCADE` removes both schemas; a `pg_namespace` query showing no `gwtest_%` schema is reported as the cleanup evidence | Real-DB test (opt-in, non-blocking) |

Verify: Golden tests fix the PostgreSQL catalog SQL, the native-type map, the GraphQL SDL fragment and the OData CSDL fragment for the fixture schema; analyzing the fixture through a mocked driver gives the expected raw catalog, snapshot summary and fingerprint, and a catalog permission error ends the run with `introspection-permission-denied`.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md, section Requirements ([epic](../epic-gw-dialect-postgresql.md))
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md, sections [Analyze — catalog queries](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#analyze--catalog-queries), [Type map](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#type-map--native-type--snapshot-type--graphql--edm) and [Testing](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md, section [Cheap queries per dialect](../../../../arch-data-gateway/detail-design/12-background-jobs.md#cheap-queries-per-dialect)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md ([06](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md)); simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md ([02](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md))
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md, section [Dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md, claims PG-13 … PG-15, NP-02 … NP-05 ([digest](../../../../research-data-gateway/digests/dialect-postgresql.md))
- sibling — [R4 story 3](../../epic-gw-r4-schema-and-monitoring/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md) (analyze run, snapshot builder), [R4 story 2](../../epic-gw-r4-schema-and-monitoring/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (SDL and CSDL generation)

## Notes

- Decision: 2026-12-14 (Decisions O3 and P1). Story 1 of the PostgreSQL pack: it takes over the PostgreSQL introspection of R4 story 3 as the pack's schema reader and type mapper, and runs after story 6 (Connect).
- Decision: 2026-12-14 (source: [PostgreSQL design, Analyze](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#analyze--catalog-queries)). The reader uses `pg_catalog`, not `information_schema` (which reports enums as `USER-DEFINED`, arrays as `ARRAY`, has no partition flag or type modifier); partitions are excluded and their partitioned parent exposed; views and materialized views are `View`, foreign tables `Table`; unique keys are valid unique indexes without predicate or expression, key columns only; the default schema is `public`, so naming does not change with session settings.
- Decision: 2026-12-14 (source: PostgreSQL design, [Open questions](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#open-questions)). `jsonb` filters are limited to `isNull` by core validator rule V6; the fingerprint uses `COLLATE "C"` and `sha256`; the `numeric` read path is in story 7.
- Decision: 2026-12-14 (P1 consolidation). The core members this story needs come from [core story 1](../../epic-gw-core-pipeline/tickets/story-define-neutral-contracts-and-registry.md): type-mapper `Supports`, table and column comments, row estimate, the fingerprint fold, the scope matcher, the views flag, `ServerInfo` in the reader, the default health-check SQL and the `introspection-permission-denied` constant.
- Decision: 2026-12-14 (Decision P3, user). The reader sets `IdentityAlways` from `attidentity = 'a'`, so story 8 writes `OVERRIDING SYSTEM VALUE` only for a supplied `GENERATED ALWAYS` value. Claim R7-PG-2 runs on PostgreSQL 19 first, then 18 and 12 (U3).
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver from the engine reference; the real-DB case is claim R7-PG-2, runs only on a DevOps environment the user designates, reports its cleanup and never blocks the story.
- Waits on "5.3" because: AC1-9 builds the snapshot with the R4 analyze snapshot builder.
- Waits on "5.2" because: AC1-10 and AC1-11 run the R4 SDL generator and CSDL writer.
- Waits on "10.1" because: Decision O1 orders each pack part after the previous pack's same part (SAP SQL Anywhere Analyze). The core contracts and doubles ("3.1", "3.7") arrive through story 6.
- Risk: high — a wrong catalog read or type map gives every PostgreSQL user a wrong or incomplete schema, and so wrong GraphQL and OData shapes.
- Extra check: before merge, a reviewer compares `analyze/native-to-scalar.json` row by row with the design type map and confirms each of the 46 fixture columns appears once in the SDL or the unsupported list.
- Decision: 2026-12-14 (Decision Y13, architect R&D; PR review finding 1). A keyless view is a complex type read through a function import in the CSDL golden, because CSDL 4.01 §6.5 requires the type of an entity set to have a key (AC1-11).
