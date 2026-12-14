---
id: 4
type: story
title: "Translate OData requests into QueryIR"
parent: "epic-gw-core-pipeline"
covers: ["REQ-04"]
okrs: []
invariants: ["INV-2", "INV-11", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1, 3]
refined: true
hitl: false
risk: high
---

# Translate OData requests into QueryIR

## Description

Every OData read and key-addressed write of 04 becomes the same QueryIR as the equivalent GraphQL request, built against a runtime model of the schema snapshot. Unsupported options and invalid requests stop here with the exact registry code.

## Requirements

- **REQ-04 — Read:** WHEN an OData collection GET targets an entity set, the translator shall return the `Select` QueryIR mapped in [13a OData mapping](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#odata-to-queryir-mapping).
- **REQ-04 — Key GET:** WHEN a GET addresses one key, the translator shall return a `Select` with the key as `Where` and `Limit 1`.
- **REQ-04 — Key writes:** WHEN a POST, PATCH, PUT or DELETE arrives, the translator shall return the matching write QueryIR of 13a.
- **REQ-04 — PUT replace:** WHEN a PUT body omits a writable non-key column, the translator shall set that column to null in the upsert row.
- **REQ-04 — Same IR:** WHEN an OData request equals a GraphQL request in meaning, the translator shall return byte-equal QueryIR JSON.
- **REQ-04 — Return minimal:** WHEN a POST carries `Prefer: return=minimal`, the translator shall select only the PK columns.
- **REQ-04 — Page size:** WHEN a read carries `Prefer: odata.maxpagesize`, the translator shall use it as the page size before `X-Page-Size`.
- **REQ-04 — Top:** WHEN a read carries `$top`, the translator shall set it as the total cap, not the page size.
- **REQ-04 — EdmModel:** WHEN the translator or R4 needs the model, `EdmModelBuilder` shall build it from the snapshot under the 13a build rules.
- **REQ-04 — Keyless set:** WHEN a visible table or view has no PK and no all-NOT-NULL unique key, `EdmModelBuilder` shall expose it as a complex type read through a parameterless function import of the same name, not as an entity set without a key (Decision Y13).
- **REQ-04 — Keyless read:** WHEN a GET names a keyless set, with or without `()`, the translator shall translate it as a collection read with the same options as an entity set.
- **REQ-04 — Model cache:** WHEN the same snapshot is asked for again, `EdmModelCache` shall return the cached model and keep at most 200 models.
- **REQ-04 — Unknown set:** IF the path names no entity set, THEN the translator shall return `unknown-entity` (404).
- **REQ-04 — Bad path:** IF the path holds segments beyond the entity set and the key, THEN the translator shall return `validation-failed`.
- **REQ-04 — Keyless write:** IF a PATCH or DELETE addresses a set without key, THEN the translator shall return `table-read-only`.
- **REQ-04 — Keyless upsert:** IF a PUT addresses a set without key, THEN the translator shall return `upsert-not-supported`.
- **REQ-04 — Keyless GET:** IF a GET addresses a key on a set without key, THEN the translator shall return `validation-failed`.
- **REQ-04 — Skip:** IF a request carries `$skip`, THEN the translator shall return `skip-not-supported`.
- **REQ-04 — Other option:** IF a request carries another `$` option outside the allowlist, THEN the translator shall return `option-not-supported`.
- **REQ-04 — Unknown property:** IF an option or body names an unknown or hidden property, THEN the translator shall return `unknown-column`.
- **REQ-04 — Filter node:** IF `$filter` holds a node outside the allowlist, THEN the translator shall return `filter-not-supported`.
- **REQ-04 — Syntax:** IF the OData parser raises any other error, THEN the translator shall return `syntax-error`.
- **REQ-04 — Empty list:** IF `$filter` holds `in ()`, THEN the translator shall return `empty-in-list`.
- **REQ-04 — Header order:** IF `X-Cursor-Columns` differs from the `$orderby` columns, THEN the translator shall return `cursor-order-mismatch`.
- **REQ-04 — Single page:** IF `$skiptoken` targets a single-page set, THEN the translator shall return `cursor-requires-unique-key`.
- **REQ-04 — Bad body:** IF a body is not a JSON object, or a PUT body key differs from the URL, THEN the translator shall return `validation-failed`.
- **REQ-04 — No values:** The translator shall name properties, never request values, in its error messages and targets.
- **REQ-04 — Dependencies:** The architecture test shall fail when `Beehexa.Rdbms.OData` references a dialect pack, GraphQL-Parser or a driver package.

## Acceptance criteria

These cases use the fixture snapshot, the `FakeCursorCodec` of [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams) and `DefaultPageSize = 50`. The expected IR files are story 3's goldens in `core/queryir/`; equality is checked with `GoldenAssert` on `QueryIrJson.Write`.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC4-1 | Happy | [04 example](../../../../arch-data-gateway/detail-design/04-odata.md#example): `GET orders?$filter=status in ('open','hold') and (total gt 100 or customer_id eq null)&$orderby=created_at,id&$select=id,status,total,created_at`, `Prefer: odata.maxpagesize=2` | Translate | IR byte-equal to `orders-shared.json` (= GraphQL AC3-1) |
| AC4-2 | Happy | AC4-1 plus `$skiptoken=tok-42` | Translate | IR equal to `orders-shared-after.json`; codec binding equal to the one recorded in AC3-2 |
| AC4-3 | Happy | `POST orders` body `{"customer_id":7,"status":"open","total":55.5,"created_at":"2026-12-14T09:00:00Z"}` | Translate | Equal to `orders-create.json` |
| AC4-4 | Happy | `PATCH orders(7)` body `{"status":"closed"}`; `DELETE orders(7)` | Translate each | Equal to `orders-update.json`; `orders-delete.json` |
| AC4-5 | Happy | `PUT orders(7)` body `{"customer_id":7,"status":"open","total":55.5,"created_at":"2026-12-14T09:00:00Z"}` (no `shipped_at`) | Translate | Equal to `orders-upsert.json` (`shipped_at` filled with null by replace semantics) |
| AC4-6 | Edge | `GET order_lines(order_id=1,line_no=2)` | Translate | `Select`, `Where And[Compare(order_id,Eq,1L), Compare(line_no,Eq,2)]`, `Limit 1`, `Shape.KeyAddressed = true`; golden `order-lines-by-key.json` |
| AC4-7 | Edge | `GET orders?$top=5&$count=true` with `Prefer: odata.maxpagesize=2`; `GET orders` with no options | Translate each | `Limit 2`, `TotalCap 5`, `IncludeTotalCount true`; `Limit 50`, `Select` = the 6 visible columns, order `id ASC` |
| AC4-8 | Edge | `$filter=not contains(status,'50%_off') and startswith(status,'o')`; `$filter=status EQ 'open'` | Translate each | `And[Not(Like(status,Contains,"50%_off")), Like(status,StartsWith,"o")]`; `Compare(status,Eq,"open")` |
| AC4-9 | Exceptional | `$skip=10`; `$expand=x`; `$apply=aggregate(…)` | Translate each | `skip-not-supported`; `option-not-supported`; `option-not-supported` |
| AC4-10 | Exceptional | `$filter=foo eq 1`; `$select=internal_note`; `$filter=status eq` | Translate each | `unknown-column` (Target `$filter`); `unknown-column`; `syntax-error` |
| AC4-11 | Exceptional | `$filter=id add 1 gt 2`; `$filter=status has 'x'`; `$filter=length(status) gt 1` | Translate each | `filter-not-supported` for each |
| AC4-12 | Exceptional | `$filter=status in ()`; `$filter=id eq 'abc'` | Translate each | `empty-in-list`; `syntax-error` (the library raises `ODataException` "A binary operator with incompatible types was detected", verified 2026-12-14) |
| AC4-13 | Exceptional | `GET nope`; `GET orders/status` | Translate each | `unknown-entity` (404); `validation-failed` |
| AC4-14 | Exceptional | `PATCH open_orders(1)`; `PUT open_orders(1)`; `GET open_orders(1)` | Translate each | `table-read-only`; `upsert-not-supported`; `validation-failed` |
| AC4-15 | Exceptional | `PUT orders(7)` body with `"id":8`; `POST orders` body `[1]`; `PATCH orders(7)` body `{"nope":1}` | Translate each | `validation-failed`; `validation-failed`; `unknown-column` |
| AC4-16 | Exceptional | Header `X-Cursor-Columns: created_at` with `$orderby=id`; `GET audit_log?$skiptoken=tok-42` | Translate each | `cursor-order-mismatch`; `cursor-requires-unique-key` |
| AC4-17 | Contract | `EdmModelBuilder.Build(fixture)` | Inspect the model and run `IEdmModel.Validate` | Entity sets `orders`, `order_lines`, `customers`, `customers_pk`, `documents`, `archive_*`, `t_2024data`; no `secret_table`, no `internal_note`; `orders` key `id` with `Core.Computed`; `customers` keyed by `email` and with the three restrictions = false; `open_orders` and `audit_log` are not entity sets: each is a complex type, a non-composable function in the namespace `<model namespace>.Keyless` returning `Collection(<complex type>)`, and a function import with `IncludeInServiceDocument` true (Decision Y13); every entity type has a key and `Validate` returns no error; `total` is `Edm.Decimal` with `Precision 12` and `Scale 2` |
| AC4-17b | Happy (Decision Y13) | The fixture model | Translate `GET open_orders?$filter=status eq 'open'&$orderby=id&$select=id&$top=5` and `GET open_orders()` with the same options | Both give the same `Select` IR on `sales.open_orders` (`Where` status = open, `TotalCap` 5, `Select [id]`), with the order and paging mode that `KeysetOrderResolver` returns for the view, as an entity-set read would get |
| AC4-3b | Edge | AC4-3 with `Prefer: return=minimal`; `PATCH orders(7)` with `Prefer: return=minimal` | Translate each | Insert IR equal to `orders-create.json` except `Select = [id]`; Update IR with `Select = []` |
| AC4-18 | Contract | `EdmModelCache` with capacity 2 | `Get(s1)`, `Get(s1)`, `Get(s2)`, `Get(s3)`, `Get(s1)` | The second call returns the same instance; after `s3` the cache holds two models and `s1` is rebuilt |
| AC4-19 | Contract | The architecture test of story 1, extended with `Beehexa.Rdbms.OData` | Run it | No reference to `Beehexa.Rdbms.Dialects.*`, `GraphQLParser*` or a driver package |
| AC4-20 | Contract (INV-19) | Every failing case above with the value `s3cret-value` placed in the URL or body | Inspect `GatewayError.Message`, `Target` and `Extensions` | None contains the value |

## Invariants & Boundaries

- Binding invariants: `INV-2` (snapshot identifiers, through the model built from the snapshot), `INV-11` (read-only views and keyless sets), `INV-19` (no secret exposure)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the E01 story 1 architecture test).
- Out of scope: CSDL serialization and `$metadata` (R4 story 2); the `/odata` endpoint, header parsing, `@odata.nextLink`, response writing, `If-Match` and the playground (R5, R6); the cursor codec (R5 story 3); any dialect pack.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 Read, Same IR | AC4-1, AC4-2 | IR byte-equal to the GraphQL goldens; same codec binding | Golden test |
| REQ-04 Key writes, PUT replace, Same IR | AC4-3, AC4-4, AC4-5 | IR equal to the GraphQL write goldens | Golden test |
| REQ-04 Return minimal | AC4-3b | Insert selects only `id`; update selects nothing | Golden test |
| REQ-04 Key GET | AC4-6 | Composite key `Where`, `Limit 1` | Golden test |
| REQ-04 Page size, Top | AC4-7 | `Limit 2`, `TotalCap 5`; default `Limit 50` | Golden test |
| REQ-04 Read | AC4-8 | `Not(Like)` and case-insensitive operators mapped | Golden test |
| REQ-04 Skip, Other option | AC4-9 | `skip-not-supported`; `option-not-supported` | Unit |
| REQ-04 Unknown property, Syntax; INV-2 | AC4-10 | `unknown-column`; `syntax-error` | Unit |
| REQ-04 Filter node | AC4-11 | `filter-not-supported` | Unit |
| REQ-04 Empty list | AC4-12 | `empty-in-list`; `syntax-error` | Unit |
| REQ-04 Unknown set, Bad path | AC4-13 | `unknown-entity` (404); `validation-failed` | Unit |
| REQ-04 Keyless write, Keyless upsert, Keyless GET; INV-11 | AC4-14 | `table-read-only`; `upsert-not-supported`; `validation-failed` | Unit |
| REQ-04 Bad body | AC4-15 | `validation-failed`; `unknown-column` | Unit |
| REQ-04 Header order, Single page | AC4-16 | `cursor-order-mismatch`; `cursor-requires-unique-key` | Unit |
| REQ-04 EdmModel, Keyless set, Keyless read, Model cache | AC4-17, AC4-17b, AC4-18 | Model and cache as listed | Unit |
| REQ-04 Dependencies | AC4-19 | No forbidden reference | Architecture test |
| REQ-04 No values; INV-19 | AC4-20 | No request value in any error | Unit |

Verify: Run the OData translator tests with no database: the 04 example URL and each key-addressed write give the same QueryIR golden as the GraphQL twin, and `$skip` returns `skip-not-supported`.

## References

- parent — [epic-gw-core-pipeline](../epic-gw-core-pipeline.md), section Requirements
- design — [13a OData translator](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#odata-translator)
- design — [04 endpoints](../../../../arch-data-gateway/detail-design/04-odata.md#endpoints), [04 EdmModel from snapshot](../../../../arch-data-gateway/detail-design/04-odata.md#edmmodel-from-snapshot), [04 supported query options](../../../../arch-data-gateway/detail-design/04-odata.md#supported-query-options), [04 `$filter` mapping](../../../../arch-data-gateway/detail-design/04-odata.md#filter-mapping)
- design — [02 type map](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#type-map-normalized-snapshot-types)
- sibling — [story 3](story-translate-graphql-to-queryir.md) (the shared QueryIR goldens and the cursor codec fake)

## Notes

- Decision: 2026-12-14 (Decisions P1 and P6). Takes the runtime `EdmModel` builder of R4 story 2, the OData parse of R5 story 5 and the key-write and `PUT` mapping of R6 story 2 and former R6 story 3.
- Decision: 2026-12-14 (validation finding "second spec"). The translator contract, the EdmModel rules, the mapping table and the Microsoft.OData.Core API facts moved to [13a OData translator](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#odata-translator).
- Decision: 2026-12-14 (R&D, recorded in 13 Notes). `beehexa.odata.query_parser` is not a published package; this story builds our own project `Beehexa.Rdbms.OData` on Microsoft.OData.Core 9.1.0 with `ODataUriParser`, which also parses the path and key.
- Decision: 2026-12-14 (source: 04 endpoints and 04 Notes). `PUT` replaces the row, `PATCH` merges, and `Prefer` only sets the selected columns; R6 owns the status codes.
- Decision: 2026-12-14 (source: 04 EdmModel from snapshot; 10 `validation-failed`). A set without key exposes no key-addressed GET, so a keyed GET on it returns the generic `validation-failed`.
- Decision: 2026-12-14 (source: 04 supported query options). A `$` option outside the allowlist returns `option-not-supported`; a custom option without `$` is ignored.
- Decision: 2026-12-14 (P1 consolidation). `POST` with `return=minimal` selects the PK columns so R6 can build `Location` (AC4-3b); `EdmModelCache` is the core default provider, and the gateway host uses R4's projection provider.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden tests with fixture data; no database is involved, so no environment can block it.
- Decision: 2026-12-14 (Decision Y11, architect; [04 EdmModel from snapshot](../../../../arch-data-gateway/detail-design/04-odata.md#edmmodel-from-snapshot)). The EDM namespace is `Beehexa.Rdbms.C<connectionId>`, the letter `C` followed by the full 26-character ULID (for example `Beehexa.Rdbms.C01JF8ZQ3K4V7N2M9X5T6R1W0YBD`); there is no short form.
- Waits on 3 because: the equivalence cases compare with story 3's QueryIR goldens and reuse its cursor codec fake.
- Risk: high — a wrong mapping reads or writes the wrong rows for every OData client on every dialect.
- Extra check: translate every OData URL in 04 and in the R5 and R6 stories, and compare each IR with its GraphQL twin.
- Decision: 2026-12-14 (Decision Y13, architect R&D; PR review finding 1). A keyless table or view becomes a complex type read through a parameterless function import of the same name, because CSDL 4.01 §6.5 requires the type of an entity set to have a key; the URL `GET /odata/open_orders` and AC4-14 are unchanged (AC4-17, AC4-17b; [13a EdmModel build rules](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#edmmodel-build-rules)).
