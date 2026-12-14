---
id: 6
type: story
title: "Developers read the generated GraphQL SDL and OData $metadata"
parent: epic-gw-u5-preview-postgresql-sql
covers: ["E05-REQ-07", "E05-REQ-08", "E05-REQ-13"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-4", "INV-15", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md"]
after: ["20.2", "20.4", 1, 2, 3, 4, 5]
refined: true
hitl: false
risk: medium
---

# Developers read the generated GraphQL SDL and OData $metadata

## Description

A developer opens the GraphQL SDL and OData `$metadata` tabs of an analyzed PostgreSQL connection and reads contracts generated from its snapshot and annotations; golden fragments fix the PostgreSQL SDL and CSDL. Integration apps reach `/graphql` and `/odata`, and a read dry run returns the compiled SQL without touching the database; read execution arrives with U6, writes and the mutation dry run with U7.

## Requirements

- **E05-REQ-07 — Projection:** The gateway shall build one schema projection per connection, snapshot hash and annotations version.
- **E05-REQ-07 — Annotation hidden:** The gateway shall treat every table and column with annotation `hidden = true` as hidden in the projection.
- **E05-REQ-07 — Descriptions:** The gateway shall merge notes, enum labels, examples and original names into descriptions by the 06 merge rule.
- **E05-REQ-07 — Projection hash:** WHEN an annotation changes, the gateway shall change the projection hash and keep the snapshot hash.
- **E05-REQ-07 — Rebuild:** The gateway shall rebuild a projection only after an annotation change or a new current snapshot.
- **E05-REQ-07 — SDL names:** The SDL builder shall name entities, fields, mutations and generated types from the shared entity name map, so no name begins with `__` and no generated type name repeats (Decision Y15).
- **E05-REQ-07 — SDL shapes:** The SDL builder shall emit the types, inputs and root fields of 03 SDL generation for each visible table.
- **E05-REQ-07 — SDL types:** The SDL builder shall map each column's `ScalarType` through the 02 type map.
- **E05-REQ-07 — Filter inputs:** The SDL builder shall give each column the filter input of its `ScalarType` from the 03 filter-input table.
- **E05-REQ-07 — Null-only columns:** The SDL builder shall leave Binary, Json and Xml columns out of every `orderBy` input.
- **E05-REQ-07 — Create input:** The SDL builder shall put every visible column that is not identity or computed in `create_input`, required when NOT NULL.
- **E05-REQ-07 — Update input:** The SDL builder shall put the `create_input` columns except primary-key columns in `update_input`, all optional.
- **E05-REQ-07 — Upsert input:** The SDL builder shall put every primary-key column as required plus the `create_input` columns in `upsert_input`.
- **E05-REQ-07 — Read-only tables:** IF a table is a view, has no primary key or has `TransactionalWrites` false, THEN the SDL builder shall emit no mutation field or input for it.
- **E05-REQ-07 — CSDL:** The gateway shall serialize the projection's core EDM model as CSDL with `CsdlWriter.TryWriteCsdl`.
- **E05-REQ-07 — CSDL defect:** IF CSDL serialization or `IEdmModel.Validate` reports errors, THEN the gateway shall answer 500 and log the errors as a defect.
- **E05-REQ-07 — Omitted columns:** The gateway shall omit hidden tables, hidden columns and `Unsupported` columns from the SDL and the CSDL.
- **E05-REQ-07 — Serve SDL:** WHEN `GET …/connections/{id}/schema.graphql` is called, the gateway shall return the SDL as `text/plain; charset=utf-8`.
- **E05-REQ-07 — Serve CSDL:** WHEN `GET …/schema.csdl.xml` or `GET /odata/$metadata` is called, the gateway shall return the same CSDL bytes as `application/xml`.
- **E05-REQ-07 — Service document:** WHEN `GET /odata/` is called, the gateway shall list every visible entity set, and every keyless set as a `FunctionImport`, in snapshot order (Decision Y13).
- **E05-REQ-07 — Not analyzed:** IF the connection has no current snapshot, THEN the gateway shall answer 409 `not-analyzed`.
- **E05-REQ-07 — Unknown connection:** IF the connection id is unknown, THEN the gateway shall answer 404 `connection-not-found`.
- **E05-REQ-07 — Missing connection header:** IF a `/graphql` or `/odata` request has no `X-Connection-Id`, THEN the gateway shall answer 400 `connection-id-missing` before parsing.
- **E05-REQ-07 — GraphQL context errors:** The gateway shall answer `/graphql` errors raised before parsing as ProblemDetails.
- **E05-REQ-07 — OData errors:** The gateway shall answer every `/odata` error with the OData error body.
- **E05-REQ-07 — Header values:** IF `X-Dry-Run`, `X-Cursor-Columns` or `X-Page-Size` holds an invalid value, THEN the gateway shall answer 400 `validation-failed` naming the header.
- **E05-REQ-07 — Dry run:** IF a `/graphql` query or an `/odata` GET carries `X-Dry-Run: true`, THEN the gateway shall answer 200 with the compiled SQL and parameter names and types.
- **E05-REQ-07 — Cursor before U6:** IF a dry run carries `after` or `$skiptoken` before story 22.4 ships the signed cursor codec, THEN the gateway shall answer 400 `cursor-invalid`.
- **E05-REQ-07 — No target call:** WHILE the gateway runs a dry run, the gateway shall open no target connection.
- **E05-REQ-07 — Unreadable credentials:** IF the connection's credentials are unreadable, THEN the gateway shall still answer a dry run.
- **E05-REQ-07 — Pre-execution errors:** IF the translator, validator, registry or generator rejects a request, THEN the gateway shall answer with the registry code and HTTP status.
- **E05-REQ-07 — No read part:** IF the connection's pack has no Read part, THEN the gateway shall answer a read with 501 `dialect-read-not-available`.
- **E05-REQ-07 — No values:** The gateway shall carry parameter names and types, never parameter values, in dry-run responses and logs.
- **E05-REQ-07 — Deterministic output:** WHEN the same request is sent twice for the same snapshot, the gateway shall return byte-equal SQL text, parameters, SDL and CSDL.
- **E05-REQ-08 — SDL tab:** WHEN the developer opens the **GraphQL SDL** tab of an analyzed connection, the console shall show the SDL with a copy button.
- **E05-REQ-08 — $metadata tab:** WHEN the developer opens the **OData $metadata** tab of an analyzed connection, the console shall show the CSDL with a copy button.
- **E05-REQ-08 — Tabs before analyze:** IF the connection is not analyzed, THEN the console shall show the `not-analyzed` message with **Run analyze** in both tabs.
- **E05-REQ-13 — PostgreSQL SDL fragment:** WHEN the SDL builder projects the PostgreSQL fixture snapshot of story 20.2, it shall produce the golden GraphQL SDL fragment.
- **E05-REQ-13 — PostgreSQL CSDL fragment:** WHEN the CSDL serializer writes the core EDM model of that snapshot, it shall produce the golden OData CSDL fragment.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-2 (snapshot identifiers), INV-4 (deterministic SQL), INV-15 (dry run), INV-19 (no secret exposure), INV-24 (console design)
- Must not change: the core translators, validator, `EdmModelBuilder` and generators (call them, never fork them); the snapshot hash, so annotation edits never invalidate cursors.
- Out of scope: executing reads and the Relay / OData page shaping (stories 22.3 and 22.5); executing writes and the mutation dry run (stories 23.4–23.6); the PostgreSQL catalog read and native type map (story 20.2); the Firebird SDL and CSDL fragment goldens (story 25.2).

## Verification

Contracts, fixtures and golden roots: [03 SDL generation](../../../../arch-data-gateway/detail-design/03-graphql.md#sdl-generation-from-snapshot), [03 filter inputs](../../../../arch-data-gateway/detail-design/03-graphql.md#filter-input-types-and-custom-scalars-r4), [03 wiring contracts](../../../../arch-data-gateway/detail-design/03-graphql.md#schema-projection-and-data-plane-wiring-contracts-r4), [03 tests](../../../../arch-data-gateway/detail-design/03-graphql.md#sdl-csdl-and-wiring-tests-r4) and [04 routes](../../../../arch-data-gateway/detail-design/04-odata.md#metadata-and-dry-run-routes-r4). API cases use the analyzed fixture connection on the fake pack with a driver spy (an in-process unit-test seam; the PostgreSQL Read part arrives in story 21.7). Console cases use the analyzed PostgreSQL connection `sales-pg`: dialect `postgresql`, server 19.0, the core fixture `sales-snapshot.json` as its current snapshot, the PostgreSQL pack with a mocked Npgsql driver and a driver spy; no database is involved. The PostgreSQL fragment goldens live under the pack's golden root ([PostgreSQL design Testing](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles)).

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC2-1 SDL names, shapes, Create input | `sales-snapshot.json`, no annotations; build and print the SDL | Byte-equal to the `sales.graphql` golden: `orders` with its 6 visible fields, `orders_create_input { customer_id: BigInt status: String! total: Decimal! created_at: DateTime! shipped_at: DateTime }`, `createOrders(items: [orders_create_input!]!)`, `upsertOrders(item: orders_upsert_input!)`, `archive_orders` and `archive_orders_2`, `t_2024data` | Golden test |
| AC2-2 SDL types, Filter inputs, Null-only columns | `scalars-snapshot.json`; build SDL and CSDL | Byte-equal to the `scalars.graphql` and `scalars.csdl.xml` goldens: one field per type with its 02 GraphQL scalar and EDM type and its filter input; `bin_col`, `json_col`, `xml_col` use `NullFilterInput` and are absent from `all_types_orderBy_input` | Golden test |
| AC2-3 CSDL | `sales-snapshot.json`; serialize the core EDM model | Byte-equal to the `sales.csdl.xml` golden; `TryWriteCsdl` and `IEdmModel.Validate` report zero errors; `open_orders` and `audit_log` appear as complex types with a function import, not as entity sets without a key (Decision Y13) | Golden test |
| AC2-4 Descriptions, Projection hash | Table note on `sales.orders`, enum values on `status`; then the table note is edited | SDL `"""…"""` and CSDL `Core.Description` hold the 06 merged text (note, `Values: open=Open, hold=Awaiting payment`); after the edit `ProjectionHash` changes and `SnapshotHash` does not | Unit + golden |
| AC2-5 Annotation hidden, Omitted columns (INV-2) | Annotation `hidden` on `sales.orders.shipped_at` and `sales.customers.email`; snapshot-hidden `internal_note`; an `Unsupported` column; dry-run `orders(filter:{shipped_at:{isNull:true}})` | None of the four columns appears in SDL or CSDL; the dry run answers 400 `unknown-column` | Unit + API test |
| AC2-6 Update input, Upsert input, Read-only tables | View `open_orders`; table `audit_log` without PK or unique key; table `orders` with PK | Query fields for all three; no mutation field or input for the view and `audit_log`; `orders_update_input` has no PK column and no `!`; `orders_upsert_input` has `id: BigInt!` | Golden test |
| AC2-7 SDL names | Firebird-shaped snapshot (`Schema = ""`, `IsDefaultSchema = true`) with table `ORDERS` | Entity `orders`, mutation suffix `Orders`; the original name `ORDERS` is in the field description | Unit |
| AC2-8 Not analyzed, Unknown connection | Connection saved, never analyzed; an unknown id | 409 `not-analyzed` on `schema.graphql`, `schema.csdl.xml` (ProblemDetails) and `/odata/$metadata` (OData error body); 404 `connection-not-found` for the unknown id | API test |
| AC2-9 Serve SDL, Serve CSDL, Service document | Analyzed fixture connection | `schema.graphql` is `text/plain; charset=utf-8`; `schema.csdl.xml` and `/odata/$metadata` bodies are byte-equal `application/xml`; `$metadata` carries `OData-Version: 4.0`; `/odata/` lists every visible entity set in snapshot order, with `open_orders` and `audit_log` as `"kind": "FunctionImport"` | API test |
| AC2-10 Missing connection header, GraphQL context errors, OData errors | `POST /graphql` and `GET /odata/$metadata` without `X-Connection-Id` | 400 `connection-id-missing`: ProblemDetails for `/graphql`, OData error body for `/odata`; the translator was not called | API test |
| AC2-11 Dry run, No target call, No values (INV-1, INV-15, INV-19) | The [03 read example](../../../../arch-data-gateway/detail-design/03-graphql.md#request--response-examples) with `X-Dry-Run: true` | 200; `data = null`; `extensions.sql` equals the Main SQL of the core fake-pack `orders-shared` golden; `parameters` = `[{name:"$p0", type:"String", nativeType:"varchar(20)"}, …]`; no `open`, `hold` or `100` in the body or the captured logs; the driver spy recorded zero calls | API test |
| AC2-12 Dry run (OData) | The [04 example](../../../../arch-data-gateway/detail-design/04-odata.md#example) with `X-Dry-Run: true` | 200 `@beehexa.dryRun = true`; `sql` and `parameters` equal to AC2-11; zero driver calls | API test |
| AC2-13 Pre-execution errors | Dry run with a filter on `nope` on `/graphql`; `GET /odata/orders?$filter=nope eq 1` with `X-Dry-Run: true` | 400 `errors[0].extensions.code = unknown-column` with `traceId`; 400 OData error `{code:"unknown-column", target:"$filter"}` | API test |
| AC2-14 No read part | A `fake` pack variant with `Parts = Connect \| Analyze`; the AC2-11 request as a dry run | 501 `dialect-read-not-available` | API test |
| AC2-15 Unreadable credentials | The fixture connection flagged `CredentialsReadable = false`; AC2-11 request | 200 dry run as AC2-11; the target connection factory was not called | API test |
| AC2-25 Cursor before U6 | AC2-11 with `orders(after: "tok-42")`; AC2-12 with `$skiptoken=tok-42`; the U5 composition root (no signed codec registered) | 400 `errors[0].extensions.code = cursor-invalid`; 400 OData error `{code:"cursor-invalid"}`; zero driver calls | API test |
| AC2-16 Header values | AC2-11 with `X-Dry-Run: yes`; with `X-Page-Size: abc`; with `X-Cursor-Columns: created_at,,id` | 400 `validation-failed` for each, naming the header | API test |
| AC2-17 Projection, Rebuild | A builder spy; GET `schema.graphql` twice; PATCH an annotation; GET again; analyze to a new snapshot; GET again | Builds: 1, then 2 after the PATCH, then 3 after the new snapshot; the projection key is `(connectionId, snapshotHash, annotationsVersion)` | Unit with spy |
| AC2-18 Deterministic output (INV-4) | Send the AC2-11 and AC2-12 requests twice each; build SDL and CSDL twice from the same projection | Byte-equal `sql` and `parameters` per pair; byte-equal SDL and CSDL | API test + unit |
| AC2-19 CSDL defect | A projection whose EDM model makes `TryWriteCsdl` report an error (test double); a model holding an entity set without a key (`Validate` error `NavigationSourceTypeHasNoKeys`) | 500 ProblemDetails; one error log naming the defect, with no parameter values | Unit + log assertion |
| AC2-20 SDL tab, $metadata tab | Open both tabs of the analyzed PostgreSQL connection `sales-pg` | Each renders the API response byte for byte: the SDL holds `orders` with its 6 visible fields, the CSDL holds the `orders` entity set with key `id`; the copy buttons copy it | Playwright |
| AC2-21 Tabs before analyze | Open both tabs of a saved, never-analyzed PostgreSQL connection | `not-analyzed` message with **Run analyze** in each tab | Playwright |
| AC2-22 INV-24 | SDL and `$metadata` tabs | Built from `@beehexa/shadcn-vue` and tokens (Shiki code block); steiger and the design-system check pass | CI lint |
| AC2-23 PostgreSQL SDL fragment | The PostgreSQL fixture snapshot that story 20.2 builds from its scripted catalog (AC1-9: 5 tables, 1 view, 46 columns, 3 unsupported); build and print the SDL | Equals `analyze/fixture.graphql`: in `type_zoo`, `id: ID!`, `c_int8: BigInt`, `c_big: Decimal`, `c_tstz: DateTime`, `c_bytea: Base64`, `c_json: String`, `c_enum: String`; no `c_interval`, `c_int_arr` or `c_timetz`; the archive table is `archive_audit_log` | Golden test (no DB) |
| AC2-24 PostgreSQL CSDL fragment | The AC2-23 snapshot; core EDM builder, then the CSDL serializer | Equals `analyze/fixture.csdl.xml`: `c_num` is `Edm.Decimal` with Precision 28 and Scale 4; `c_ts` is `Edm.DateTimeOffset`; `c_time` is `Edm.TimeOfDay`; `type_zoo` key `id` (`Edm.Guid`); `orders.id` has `Core.Computed`; `open_orders` is a complex type with a function import, not an entity set (keyless, Decision Y13) | Golden test (no DB) |

Verify: In the console, open the GraphQL SDL and OData `$metadata` tabs of the analyzed PostgreSQL connection `sales-pg` and see the generated documents with working copy buttons, while a never-analyzed PostgreSQL connection shows `not-analyzed` with **Run analyze**; golden tests fix the PostgreSQL SDL and CSDL fragments, and `X-Dry-Run: true` on `/graphql` and `/odata` returns the compiled SQL with parameter types and zero target calls.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#sdl-generation-from-snapshot), sections SDL generation, Filter input types and custom scalars (R4), Schema projection and data-plane wiring contracts (R4), SDL, CSDL and wiring tests (R4), Dry run
- design — [04-odata.md](../../../../arch-data-gateway/detail-design/04-odata.md#metadata-and-dry-run-routes-r4), sections EdmModel from snapshot, Metadata and dry-run routes (R4), Errors
- design — [06-analyze-and-annotations.md](../../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#merge-into-descriptions), sections Merge into descriptions, Hidden rules
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#type-map-normalized-snapshot-types), section Type map
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#schema-explorer), section Schema explorer
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#pipeline), section Pipeline
- related — [story 21.3](story-translate-odata-to-queryir.md) (EDM model, `IEdmModelProvider`), [story 21.5](story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) (fake pack, `orders-shared` golden)
- related — [story 20.2 Developers analyze a PostgreSQL database and see its schema](../../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-postgresql-database-and-see-its-schema.md) (PostgreSQL fixture catalog and snapshot of AC2-23 and AC2-24)
- design — [PostgreSQL design](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#type-map--native-type--snapshot-type--graphql--edm), sections Type map and [Testing](../../../../arch-data-gateway/detail-design/dialects/postgresql.md#golden-file-layout-and-test-doubles)

## Notes

- Decision: 2026-12-14 (Decision N3 re-slice). Former S3 story 2 (SDL) merged with former S4 story 1 (CSDL) and the endpoint wiring, plus the SDL and `$metadata` tabs of former story 5.
- Waits on "20.4" because: the projection reads annotations (AC2-4, AC2-5, AC2-17). Waits on "20.2" because: AC2-23 and AC2-24 project the PostgreSQL fixture snapshot and the tabs need an analyzed PostgreSQL connection. Waits on 1–5 (stories 21.1–21.5) because: the endpoints call the validator, both translators, the read generator and the dry-run pipeline.
- Decision: 2026-12-14 (Decisions O3 and P1). Generation reads only the normalized snapshot; translators, validator, `EdmModelBuilder` and generators are core stories; the gateway host registers `ProjectionEdmModelProvider` keyed by `(connectionId, snapshotHash, annotationsVersion)` ([04 EdmModel](../../../../arch-data-gateway/detail-design/04-odata.md#edmmodel-from-snapshot)). Schema-less engines use the `IsDefaultSchema` rule of story 19.1 (AC2-7).
- Decision: 2026-12-14 (source: [03 Notes](../../../../arch-data-gateway/detail-design/03-graphql.md#notes), P1 consolidation). Dry-run parameters are `{ name, type, nativeType }`; this settles the former assumption.
- Decision: 2026-12-14 (source: [00 data-plane read cache](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)). The "Current snapshot" cache entry is invalidated on annotation writes; this settles the former open item.
- Decision: 2026-12-14 (source: [00 data model](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12) `rdbms_connections.server_version` and `capabilities`, and story 20.1 E04-REQ-01 Server facts). The pipeline's `ServerInfo` comes from the stored server version and capabilities, which story 20.1 writes on every succeeded run; an analyzed connection therefore always has them, and the former "no stored capabilities" branch needs no acceptance case.
- Assumption: until stories 22.3 and 22.5 ship execution, a `/graphql` or `/odata` read without `X-Dry-Run: true` answers 501 `dialect-read-not-available`; U6 replaces that branch. Build mechanics only, not an acceptance case.
- Decision: 2026-12-14 (Decision Z4; [spine Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), U5 and U7). The mutation dry run moved to [story 23.6](../../epic-gw-u7-write-postgresql-rows/tickets/story-run-mutations-and-odata-writes-from-the-playground.md): the former `No write part` line and the mutation half of AC2-14 (501 `dialect-write-not-available`) are no longer in this story, so it has no `after` on the write generator.
- Decision: 2026-12-14 (Decision Z4; spine U4 and U5, O3 addendum). The PostgreSQL SDL and CSDL fragment goldens moved here from old Analyze PostgreSQL (old E11 story 1, now story 20.2 "Developers analyze a PostgreSQL database and see its schema"), where SDL and CSDL generation lands (E05-REQ-13, AC2-23 and AC2-24 = its former AC1-10 and AC1-11).
- Decision: 2026-12-14 (Decision Z4). Visible on its own: the console acceptance is the SDL and `$metadata` tabs of an analyzed PostgreSQL connection (AC2-20, AC2-21), not the fake pack. The dry-run API cases stay in-process on the fake pack because the PostgreSQL Read part arrives in story 21.7; their console acceptance is story 21.8.
- Decision: 2026-12-14 (Decision P4, user). Data sensitivity is out of scope: no PII column list, no `secret` → hidden rule and no `PII` description tag; annotation `hidden` is the only visibility flag.
- Decision: 2026-12-14 (architect r16; source: [13a cursor port](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#keyset-order-values-cursor-port-and-translation-context), [05 invalidation rules](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules)). Until story 22.4 replaces it, this story's endpoint wiring binds `ICursorCodec` to the interim codec of 13a that refuses every token with `cursor-invalid` (AC2-25). No U5 endpoint issues a cursor, so no client holds a token the signed codec would accept; story 22.4 then turns a valid cursor into a seek SQL preview.
- Risk: medium — the SDL and CSDL are the contracts integration apps build against; a wrong type or a leaked hidden column breaks clients, but no data is written.
- Decision: 2026-12-14 (Decisions Y13, Y15 and Y18, architect R&D; PR review findings 1, 3 and 6). Keyless sets are complex types with a function import (CSDL 4.01 §6.5), and `IEdmModel.Validate` joins `TryWriteCsdl` as the CSDL defect check, because the writer alone serializes a keyless entity set without error (probe, Microsoft.OData.Core 9.1.0); SDL names come from the escaped, collision-free entity name map; non-transactional tables get no mutation fields (AC2-3, AC2-9, AC2-19).
