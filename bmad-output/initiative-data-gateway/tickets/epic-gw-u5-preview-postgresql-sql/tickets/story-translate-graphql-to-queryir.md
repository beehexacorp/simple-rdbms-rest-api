---
id: 2
type: story
title: "Translate GraphQL requests into QueryIR"
parent: epic-gw-u5-preview-postgresql-sql
covers: ["E05-REQ-02"]
okrs: []
invariants: ["INV-2", "INV-19"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: ["19.1"]
refined: true
hitl: false
risk: high
---

# Translate GraphQL requests into QueryIR

## Description

Every GraphQL query and mutation of 03 becomes one dialect-neutral QueryIR against the schema snapshot, so each dialect pack receives the same request whichever client sent it. Invalid requests stop here with the exact registry code.

## Requirements

- **E05-REQ-02 — Query:** WHEN a GraphQL query targets an entity, the translator shall return the `Select` QueryIR mapped in [13a GraphQL mapping](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#graphql-to-queryir-mapping).
- **E05-REQ-02 — Mutations:** WHEN a GraphQL mutation targets an entity, the translator shall return the matching `Insert`, `Update`, `Delete` or `Upsert` QueryIR of 13a.
- **E05-REQ-02 — Filter:** WHEN a request carries a `filter`, the translator shall map each operator to its 13a filter node.
- **E05-REQ-02 — Fragments:** WHEN a request uses fragments, aliases or variables, the translator shall return the QueryIR of the equivalent literal request.
- **E05-REQ-02 — Page size:** WHEN a query sets no `first`, the translator shall take the page size from `X-Page-Size`, else the default.
- **E05-REQ-02 — Cursor:** WHEN a query carries `after`, the translator shall decode it through the cursor codec with the request's cursor binding.
- **E05-REQ-02 — Shape:** WHEN story 22.3 or 23.4 asks for the response shape, the translator shall return the QueryIR with its `GraphQlShape`.
- **E05-REQ-02 — Syntax error:** IF the document does not parse, THEN the translator shall return `syntax-error` with its line and column.
- **E05-REQ-02 — Depth:** IF the document nests deeper than 64 levels, THEN the translator shall return `query-too-complex`.
- **E05-REQ-02 — Root fields:** IF an operation holds more than one root field, THEN the translator shall return `one-root-field-only`.
- **E05-REQ-02 — Unknown root:** IF a root field names no entity and no mutation, THEN the translator shall return `unknown-table`.
- **E05-REQ-02 — Unknown column:** IF a filter or selection names an unknown column, THEN the translator shall return `unknown-column`.
- **E05-REQ-02 — Order item:** IF an `orderBy` item has zero or several keys or a bad direction, THEN the translator shall return `orderby-invalid`.
- **E05-REQ-02 — Header order:** IF `X-Cursor-Columns` differs from the `orderBy` columns, THEN the translator shall return `cursor-order-mismatch`.
- **E05-REQ-02 — Null equality:** IF a filter uses `eq: null` or `neq: null`, THEN the translator shall return `use-is-null`.
- **E05-REQ-02 — Empty list:** IF a filter holds `in: []`, THEN the translator shall return `empty-in-list`.
- **E05-REQ-02 — Bad value:** IF a value does not convert to its column type, THEN the translator shall return `type-mismatch`.
- **E05-REQ-02 — Cursor failure:** IF the cursor codec rejects `after`, THEN the translator shall return the codec's code unchanged.
- **E05-REQ-02 — Single page:** IF `after` targets a single-page table, THEN the translator shall return `cursor-requires-unique-key`.
- **E05-REQ-02 — Invalid request:** IF a request has a missing variable, a subscription, a directive or an unknown argument, THEN the translator shall return `validation-failed`.
- **E05-REQ-02 — Deterministic:** The translator shall return byte-identical QueryIR JSON for the same request and snapshot.
- **E05-REQ-02 — No values:** The translator shall name fields, never request values, in its error messages and targets.
- **E05-REQ-02 — Dependencies:** The architecture test shall fail when `Beehexa.Rdbms.GraphQL` references a dialect pack, OData or a driver package.

## Acceptance criteria

Every request uses the fixture snapshot, `DefaultPageSize = 50` and the `FakeCursorCodec` of [13a shared test seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#shared-test-seams). Golden IR files live in `core/queryir/` under the golden root ([13 testing at the seams](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams)) and are compared with `GoldenAssert` on `QueryIrJson.Write`.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC3-1 | Happy | The [03 read example](../../../../arch-data-gateway/detail-design/03-graphql.md#request--response-examples): query with variable `$s=["open","hold"]`, header `X-Cursor-Columns: created_at,id`, `X-Page-Size: 2` | Translate | IR equals `orders-shared.json` (this story's golden): `And[In(status,[open,hold]), Or[Compare(total,Gt,100), IsNull(customer_id)]]`, order `created_at ASC, id ASC`, `Limit 2`, `After null`; the shape has node fields `id, status, total, created_at`, `EdgeCursor = true`, page info `hasNextPage, endCursor` |
| AC3-2 | Happy | AC3-1 with `after: "tok-42"` and no header but `orderBy: [{created_at: ASC}]` | Translate | `After = [2026-12-01T00:00:00Z, 42]`; the codec received `CursorBinding(01JFFIXTURE…, "sales.orders", [created_at asc, id asc], FilterHash(ir), "sha256:fixture")`; golden `orders-shared-after.json` |
| AC3-3 | Happy | `mutation { createOrders(items:[{customer_id:7,status:"open",total:"55.5",created_at:"2026-12-14T09:00:00Z"}]) { affectedRows items { id customer_id status total created_at shipped_at } } }` | Translate | `Insert` IR equal to `orders-create.json` (one row, `total = 55.5m`, Select = 6 columns) |
| AC3-4 | Happy | `updateOrders(filter:{id:{eq:7}}, item:{status:"closed"}){ affectedRows items{ id customer_id status total created_at shipped_at } }`; `deleteOrders(filter:{id:{eq:7}}){ affectedRows items{ … same 6 … } }` | Translate each | `orders-update.json` (`Where Compare(id,Eq,7L)`, `Set {status:"closed"}`); `orders-delete.json` |
| AC3-5 | Happy | `upsertOrders(item:{id:7,customer_id:7,status:"open",total:"55.5",created_at:"2026-12-14T09:00:00Z",shipped_at:null}){ affectedRows items{ … same 6 … } }` | Translate | `Upsert` IR equal to `orders-upsert.json` (one row of 6 values, `shipped_at = Value(null, DateTimeOffset)`) |
| AC3-6 | Edge | AC3-1 written with a named fragment `fragment F on orders { id status }` plus inline fields, aliases `s: status`, and literals instead of the variable | Translate | IR byte-equal to AC3-1 (fragments and aliases do not change the IR); the shape maps `s` → `status` |
| AC3-7 | Edge | `orders(first: 5, filter:{total:{gt:1, lt:5}})` with header `X-Page-Size: 9`; `orders { totalCount edges { node { id } } }` | Translate each | `Limit 5`, `Where And[Compare(total,Gt,1), Compare(total,Lt,5)]`; `IncludeTotalCount = true`, `Limit 50` |
| AC3-8 | Edge | `contains: "50%_off"` on `status`; `notContains: "x"` | Translate | `Like(status, Contains, "50%_off", false)` (unescaped; escaping is the generator's job); `Like(…, true)` |
| AC3-9 | Exceptional | `{ orders { edges { node { id } } } customers { edges { node { id } } } }` | Translate | `one-root-field-only` |
| AC3-10 | Exceptional | `orderBy: [{created_at: DESC, id: ASC}]`; `orderBy: [{}]`; `orderBy: [{id: UP}]` | Translate each | `orderby-invalid` for each |
| AC3-11 | Exceptional | Filter `{nope:{eq:1}}`; root field `nope`; root field `__schema` | Translate each | `unknown-column` (Target `nope`); `unknown-table`; `unknown-table` |
| AC3-12 | Exceptional | `query { orders( }` | Translate | `syntax-error` with `line = 1`, `column = 17` |
| AC3-13 | Exceptional | `status:{eq:null}`; `status:{in:[]}`; `id:{eq:"abc"}` | Translate each | `use-is-null`; `empty-in-list`; `type-mismatch` |
| AC3-14 | Exceptional | Header `X-Cursor-Columns: created_at` with `orderBy: [{id: ASC}]` | Translate | `cursor-order-mismatch` |
| AC3-15 | Exceptional | `audit_log(after: "tok-42")`; `orders(after: "bad")` | Translate each | `cursor-requires-unique-key`; `cursor-invalid` (from the codec, unchanged) |
| AC3-16 | Exceptional | Query declaring `$s` with no value and no default; a subscription; `orders(where: {})`; filter nesting 70 levels of `and` | Translate each | `validation-failed`; `validation-failed`; `validation-failed`; `query-too-complex` |
| AC3-17 | Contract | The same request translated twice, and once in a second translator instance | Compare `QueryIrJson.Write` | Byte-identical |
| AC3-18 | Contract | Architecture test of story 19.1 extended with `Beehexa.Rdbms.GraphQL` | Run | No reference to `Beehexa.Rdbms.Dialects.*`, `Microsoft.OData.*` or a driver package |
| AC3-19 | Contract (INV-19) | Every failing case above with the value `s3cret-value` placed in the request | Inspect `GatewayError.Message`, `Target` and `Extensions` | None contains the value |

## Invariants & Boundaries

- Binding invariants: `INV-2` (snapshot identifiers, through `EntityNameMap`), `INV-19` (no secret exposure)
- Must not change: any file under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: SDL generation and serving (story 21.6); the `/graphql` endpoint, header parsing, response writing and the playground (stories 21.6, 21.8, 22.3 and 23.4); the cursor codec (story 22.4); any dialect pack.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E05-REQ-02 Query, Filter, Cursor, Page size, Shape | AC3-1, AC3-2, AC3-7, AC3-8 | IR equal to the golden files; codec binding and shape as listed | Golden test |
| E05-REQ-02 Mutations | AC3-3, AC3-4, AC3-5 | `orders-create`, `orders-update`, `orders-delete`, `orders-upsert` goldens | Golden test |
| E05-REQ-02 Fragments | AC3-6 | IR byte-equal to AC3-1 | Golden test |
| E05-REQ-02 Root fields, Order item, Unknown root, Unknown column; INV-2 | AC3-9, AC3-10, AC3-11 | `one-root-field-only`; `orderby-invalid`; `unknown-table`; `unknown-column` | Unit |
| E05-REQ-02 Syntax error | AC3-12 | `syntax-error`, line 1, column 17 | Unit |
| E05-REQ-02 Null equality, Empty list, Bad value | AC3-13 | `use-is-null`; `empty-in-list`; `type-mismatch` | Unit |
| E05-REQ-02 Header order | AC3-14 | `cursor-order-mismatch` | Unit |
| E05-REQ-02 Single page, Cursor failure | AC3-15 | `cursor-requires-unique-key`; `cursor-invalid` | Unit |
| E05-REQ-02 Invalid request, Depth | AC3-16 | `validation-failed`; `query-too-complex` | Unit |
| E05-REQ-02 Deterministic | AC3-17 | Byte-identical IR | Unit |
| E05-REQ-02 Dependencies | AC3-18 | No forbidden reference | Architecture test |
| E05-REQ-02 No values; INV-19 | AC3-19 | No request value in any error | Unit |
| E05-REQ-02 Query, Filter, Page size, Root fields (console) | On the Playground GraphQL tab of the analyzed PostgreSQL connection `sales-pg` (mocked Npgsql driver, no database), Dry run on, page size 2, `X-Cursor-Columns: created_at,id`: Run the 03 read example with `s = ["open","hold"]`; then Run `{ orders { edges { node { id } } } customers { edges { node { id } } } }` | The SQL preview shows `SELECT "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (@p0, @p1) AND ("total" > @p2 OR "customer_id" IS NULL)) ORDER BY "created_at", "id" LIMIT 3` (story 21.7 golden R2); the errors panel then shows `one-root-field-only`; the driver spy records zero calls | Console (Playwright), accepted through story 21.8 |

Verify: Run the GraphQL translator tests with no database: the 03 read example and the four mutations match their golden IR files, and two root fields return `one-root-field-only`. Accepted in the console through story 21.8 (Developers preview a GraphQL read's PostgreSQL SQL in the playground): on the GraphQL tab of `sales-pg` with Dry run on, the 03 read example previews the story 21.7 R2 SQL and two root fields show `one-root-field-only`.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md
- design — [13a GraphQL translator](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#graphql-translator)
- design — [03 filter grammar](../../../../arch-data-gateway/detail-design/03-graphql.md#filter-grammar-and-parsing-dab-approach), [03 query and mutation shapes](../../../../arch-data-gateway/detail-design/03-graphql.md#query-and-mutation-shapes), [03 upsert](../../../../arch-data-gateway/detail-design/03-graphql.md#upsert-r6-decision-n-2026-12-14)
- design — [02 QueryIR](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#queryir-c-like-pseudocode)
- design — [05 tie-breaker and uniqueness](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#tie-breaker-and-uniqueness)
- architecture — simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md, AD-4 (parse only)

## Notes

- Decision: 2026-12-14 (Decisions P1 and P6). Takes the parse-into-QueryIR part of old R4 story 2 (now story 21.6) and old R5 story 2 (now story 22.3) and the mutation and upsert mapping of old R6 story 1 (now story 23.4) and former R6 story 3; those stories keep the endpoints.
- Decision: 2026-12-14 (validation finding "second spec"). The translator contract, the mapping table and the GraphQL-Parser API facts moved to [13a GraphQL translator](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#graphql-translator).
- Decision: 2026-12-14 (R&D, recorded in 13 Notes). `beehexa.graphql.query_parser` is not a published package; this story builds our own project `Beehexa.Rdbms.GraphQL` on GraphQL-Parser 9.5.1. Hot Chocolate is not needed (AD-4, parse only).
- Decision: 2026-12-14 (source: 02 validator rules, `empty-in-list` row). `in: []` returns `empty-in-list` here; the validator keeps V8 for other QueryIR producers, such as MCP when it returns from the roadmap (Decision Z2).
- Decision: 2026-12-14 (source: 03 upsert; 04 endpoints). `upsertX` updates only the columns present in `item`, while OData `PUT` replaces the row; the equivalence goldens list every writable column.
- Decision: 2026-12-14 (source: spine AD-4, parse only). Declared variable types are not checked against the SDL; values convert against the target column only.
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden tests with fixture data; no database is involved, so no environment can block it.
- Decision: 2026-12-14 (Decision Z4). Built in U5; its unit and golden tests move it to review, and it is done when the console check of story 21.8 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (Decision Y7, user; [03 error mapping](../../../../arch-data-gateway/detail-design/03-graphql.md#error-mapping), [13a GraphQL to QueryIR mapping](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#graphql-to-queryir-mapping)). `@include`, `@skip` and every other directive return `validation-failed`; directives are not supported in this phase (E05-REQ-02 Invalid request). Closes the former open question.
- Risk: high — a wrong mapping reads or writes the wrong rows for every GraphQL client on every dialect.
- Extra check: translate every GraphQL example in 03 and in the U6 and U7 stories, and confirm each gives the IR or the error code that its story expects.
