---
id: 2
type: story
title: "Developers analyze a PostgreSQL database and see its schema"
parent: epic-gw-u4-analyze-and-annotate-postgresql
covers: ["E04-REQ-04"]
okrs: []
invariants: ["INV-1", "INV-7", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: ["19.4", 1]
refined: true
hitl: false
risk: high
---

# Developers analyze a PostgreSQL database and see its schema

## Description

A developer analyzes a PostgreSQL connection from the Connect stepper and sees its tables, views, columns, keys and normalized types in the Schema explorer, with every unsupported column marked. The background drift check gets a stable fingerprint of the same catalog.

## Requirements

- **E04-REQ-04 — Catalog queries:** WHEN an analyze run starts, the PostgreSQL pack shall read the catalog with the four static queries of the PostgreSQL design.
- **E04-REQ-04 — Scope parameter:** The PostgreSQL pack shall pass the schema scope to every catalog query only as the `@schemas` parameter.
- **E04-REQ-04 — Literal schemas:** WHEN every include pattern names a literal schema, the PostgreSQL pack shall set `@schemas` to those distinct schema names in pattern order.
- **E04-REQ-04 — Open scope:** WHEN an include pattern has a wildcard schema or the include list is empty, the PostgreSQL pack shall set `@schemas` to DBNull.
- **E04-REQ-04 — Scope filter:** WHEN catalog rows arrive, the PostgreSQL pack shall apply table patterns, excludes and the views flag through the core scope matcher.
- **E04-REQ-04 — Command timeout:** The PostgreSQL pack shall run each catalog query with the connection's command timeout of at most 30 s.
- **E04-REQ-04 — Raw catalog:** WHEN the catalog queries return, the PostgreSQL pack shall build the raw catalog by the mapping table of the PostgreSQL design.
- **E04-REQ-04 — Identity kind:** The PostgreSQL pack shall mark a column `IdentityAlways` only when the column is a `GENERATED ALWAYS` identity.
- **E04-REQ-04 — Native type:** WHEN the PostgreSQL pack reads a column, it shall build the column's native type by the rules of the PostgreSQL type map.
- **E04-REQ-04 — Scalar type:** The PostgreSQL pack shall map each supported native type to the snapshot scalar type of the PostgreSQL type map.
- **E04-REQ-04 — Unsupported type:** IF a native type is in the unsupported row of the type map, THEN the PostgreSQL pack shall report the type as unsupported.
- **E04-REQ-04 — Console schema:** WHEN a PostgreSQL analyze run succeeds, the Schema explorer shall show the snapshot's tables, columns and normalized types.
- **E04-REQ-04 — Health query:** The PostgreSQL pack shall keep the core default health-check query.
- **E04-REQ-04 — Fingerprint:** WHEN the drift check runs, the PostgreSQL pack shall return the fold of the in-scope fingerprint row hashes in byte order.
- **E04-REQ-04 — Permission denied:** IF SQLSTATE `42501` interrupts a catalog or fingerprint query, THEN the PostgreSQL pack shall return `introspection-permission-denied`.
- **E04-REQ-04 — Other failures:** IF any other error interrupts a catalog query, THEN the PostgreSQL pack shall pass that error unchanged to the analyze run.
- **E04-REQ-04 — Registered parts:** WHEN this story ships, the PostgreSQL pack shall declare the Connect and Analyze parts.
- **E04-REQ-04 — Quiet logs:** The PostgreSQL pack shall log only counts and durations while it reads the catalog.

The queries, the raw-catalog mapping, the type map and the fingerprint query are in the [PostgreSQL design, Analyze](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#analyze--catalog-queries) and [Type map](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#type-map--native-type--snapshot-type--graphql--edm).

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values: the scope is the only catalog parameter), INV-7 (time and size bounds: each catalog command ≤ 30 s), INV-19 (no secret exposure in analyze logs)
- Must not change: the neutral contracts of [story 19.1](../../epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) and the analyze orchestration of [story 20.1](story-developers-analyze-a-connection-from-the-connect-stepper.md) (implement them, do not fork them); the legacy service under `src/SimpleRDBMSRestfulAPI`.
- Out of scope: analyze orchestration, snapshot hashing and storage (story 20.1); the Schema explorer page itself (story 20.3); the drift job's comparison (story 24.4); the SDL and CSDL generators and the fixture's SDL and CSDL fragment goldens (story 21.6); other dialects; audit, telemetry, rate limit, blacklist, IAM (deferred).

## Verification

The fixture is given to the reader as scripted catalog rows, one script per catalog query, on the scripted ADO.NET doubles of story 19.2. Golden file names are relative to the pack's golden root ([design Testing](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles)).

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
| AC1-9 | Happy | The fixture `RawCatalog` and the type mapper through the story 20.1 snapshot builder | Build the snapshot | Summary `tables 5, views 1, columns 46, unsupportedColumns 3, tablesWithoutPk 1`; the three unsupported columns are marked and hidden |
| AC1-12 | Contract | The PostgreSQL pack after this story | Resolve `postgresql` for Read | `Parts = Connect \| Analyze`; `dialect-read-not-available` (501) until story 21.7 ships |
| AC1-13 | Contract (INV-19) | AC1-2 … AC1-8 with a recording logger | Inspect logs | Records hold counts and durations only: no connection string, no comment text, no SQL text |

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E04-REQ-04 Catalog queries, Scope parameter | AC1-1 | Catalog SQL equals the goldens; one parameter | Golden test (no DB) |
| E04-REQ-04 Raw catalog, Identity kind | AC1-2, AC1-5 | Expected `RawCatalog`; `IdentityAlways` only for `a` | Unit (mocked driver) |
| E04-REQ-04 Native type, Scalar type, Unsupported type | AC1-3 … AC1-5 | Native types and scalar map; unsupported types | Unit |
| E04-REQ-04 Literal schemas, Open scope, Scope filter, Command timeout | AC1-6 | `@schemas` value per scope; 30 s timeout; views flag | Unit (mocked driver) |
| E04-REQ-04 Permission denied, Other failures | AC1-7 | Registry code; other errors unchanged | Unit (mocked driver) |
| E04-REQ-04 Fingerprint, Health query | AC1-8; the reader's health-check SQL | Stable, order-sensitive, scope-aware fingerprint; `SELECT 1` | Unit (mocked driver) |
| E04-REQ-04 Unsupported type (snapshot) | AC1-9 | Snapshot summary; unsupported columns marked and hidden | Unit |
| E04-REQ-04 Console schema; story 20.1 E04-REQ-03 Analyze step, Step failure, Retry analyze | Connect a PostgreSQL connection with the mocked Npgsql driver serving the fixture catalog; the first `Columns` query throws SQLSTATE `42501`, the retry succeeds; then open the Schema explorer | Step 3 Analyze shows its elapsed time and stops ❌ Failed with `introspection-permission-denied`; **Retry analyze** re-runs only step 3 and reaches ✅ Done; the explorer lists the 6 fixture relations, `type_zoo` shows `c_num` as Decimal and `c_tstz` as DateTimeOffset, and `c_interval`, `c_int_arr` and `c_timetz` are marked unsupported | Console (Playwright) |
| E04-REQ-04 Registered parts | AC1-12 | Parts and registry code | Unit |
| INV-1 | AC1-1, AC1-6 | Static SQL; the scope only as `@schemas` | Golden + unit |
| INV-7 | AC1-6 | `CommandTimeout 30` on every catalog command | Unit |
| INV-19, E04-REQ-04 Quiet logs | AC1-13 | No secret, comment or SQL text in logs | Log assertion |
| E04-REQ-04 (real DB) | Real-DB claim R7-PG-2 in the [Real-DB claims list](../../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#1--postgresql): opt-in `[Trait("Category","RealDb")]`, only on a DevOps environment the user designates, PostgreSQL 19 first, then 18 and 12 when provided. The test creates schemas `gwtest_<run>` and `gwtest_<run>_archive` with the fixture objects (enum, domain, both identity kinds, a stored generated column; on 18 and 19 also a virtual one; `citext` only if it already exists, never installed) plus a partitioned table with one partition, and analyzes twice | `RawCatalog` matches the fixture except the schema names and `IsDefaultSchema`; the partition is absent and its parent present; the fingerprint is equal on both runs and on a database with an ICU default collation; `row_estimate` is null on 14+ before `ANALYZE`; comments arrive; `IdentityAlways` only on the `GENERATED ALWAYS` column. `DROP SCHEMA … CASCADE` removes both schemas; a `pg_namespace` query showing no `gwtest_%` schema is reported as the cleanup evidence | Real-DB test (opt-in, non-blocking) |

Verify: In the console, analyze a PostgreSQL connection (mocked Npgsql driver serving the fixture catalog) from the stepper and see its tables, columns and normalized types in the Schema explorer; a catalog permission error stops step 3 with `introspection-permission-denied` and **Retry analyze** completes it; golden tests fix the catalog SQL and the native-type map.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/epic-gw-u4-analyze-and-annotate-postgresql.md
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md, sections [Analyze — catalog queries](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#analyze--catalog-queries), [Type map](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#type-map--native-type--snapshot-type--graphql--edm) and [Testing](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md, section [Cheap queries per dialect](../../../../arch-data-gateway/detail-design/12-background-jobs.md#cheap-queries-per-dialect)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md ([06](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md)); simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md ([02](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md))
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md, section [Dialect pack](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- research — simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md, claims PG-13 … PG-15, NP-02 … NP-05 ([digest](../../../../research-data-gateway/digests/dialect-postgresql.md))
- sibling — [story 20.1](story-developers-analyze-a-connection-from-the-connect-stepper.md) (analyze run, snapshot builder; accepted in the console through this story), [story 20.3](story-developers-browse-the-analyzed-schema-in-the-schema-explorer.md) (Schema explorer), [story 21.6](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (SDL and CSDL generation and this fixture's fragment goldens)

## Notes

- Decision: 2026-12-14 (Decisions O3 and P1). Old Analyze story of the PostgreSQL pack (old E11 story 1): it takes over the PostgreSQL introspection of story 20.1 as the pack's schema reader and type mapper, and runs after story 19.4 (Connect to PostgreSQL).
- Decision: 2026-12-14 (source: [PostgreSQL design, Analyze](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#analyze--catalog-queries)). The reader uses `pg_catalog`, not `information_schema` (which reports enums as `USER-DEFINED`, arrays as `ARRAY`, has no partition flag or type modifier); partitions are excluded and their partitioned parent exposed; views and materialized views are `View`, foreign tables `Table`; unique keys are valid unique indexes without predicate or expression, key columns only; the default schema is `public`, so naming does not change with session settings.
- Decision: 2026-12-14 (source: PostgreSQL design, [Open questions](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#open-questions)). `jsonb` filters are limited to `isNull` by core validator rule V6; the fingerprint uses `COLLATE "C"` and `sha256`; the `numeric` read path is in story 22.2 (Execute PostgreSQL reads with the mocked driver).
- Decision: 2026-12-14 (P1 consolidation). The core members this story needs come from [story 19.1](../../epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md): type-mapper `Supports`, table and column comments, row estimate, the fingerprint fold, the scope matcher, the views flag, `ServerInfo` in the reader, the default health-check SQL and the `introspection-permission-denied` constant.
- Decision: 2026-12-14 (Decision P3, user). The reader sets `IdentityAlways` from `attidentity = 'a'`, so story 23.3 writes `OVERRIDING SYSTEM VALUE` only for a supplied `GENERATED ALWAYS` value. Claim R7-PG-2 runs on PostgreSQL 19 first, then 18 and 12.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver from the engine reference; the real-DB case is claim R7-PG-2, runs only on a DevOps environment the user designates, reports its cleanup and never blocks the story.
- Waits on story 20.1 because: AC1-9 builds the snapshot with the analyze snapshot builder of story 20.1. The core contracts and doubles (stories 19.1 and 19.2) arrive through story 19.4.
- Decision: 2026-12-14 (Decisions Z3 and Z4, user; re-cut). Retitled from "Analyze PostgreSQL". PostgreSQL is the reference dialect of release 1 (Z3), so this story waits on no other dialect pack. The SDL fragment and CSDL fragment requirement lines and the AC1-10 and AC1-11 golden rows moved to [story 21.6](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) in U5, where SDL and CSDL generation lands; the keyless-view rule of Decision Y13 moved with AC1-11.
- Decision: 2026-12-14 (Decision Z4). This story is visible on its own: its console check analyzes a PostgreSQL connection from the stepper and shows the schema in the Schema explorer; it is also the console acceptance of story 20.1.
- Decision: 2026-12-14 (product owner, Decision Z4). The Schema explorer console check of this story runs through story 20.3, which builds the table tree and columns table: this story reaches review on its tests and its stepper check, and is done when the check of story 20.3 passes on the same PostgreSQL connection. `after` stays 20.3 → 20.2.
- Risk: high — a wrong catalog read or type map gives every PostgreSQL user a wrong or incomplete schema, and so wrong GraphQL and OData shapes.
- Extra check: before merge, a reviewer compares `analyze/native-to-scalar.json` row by row with the design type map and confirms each of the 46 fixture columns appears once in the snapshot as typed or unsupported.
