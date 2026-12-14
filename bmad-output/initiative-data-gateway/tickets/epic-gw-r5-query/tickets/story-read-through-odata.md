---
id: 5
type: story
title: "Read and page through OData"
parent: "epic-gw-r5-query"
covers: ["REQ-05", "REQ-14"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-4", "INV-5", "INV-7", "INV-19", "INV-20"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [3, "3.4", "5.2"]
refined: true
hitl: false
risk: medium
---

# Read and page through OData

## Description

An integrator reads the same tables through `GET /odata/{entitySet}` with `$filter`, `$orderby`, `$select` and `$top`, and follows `@odata.nextLink` pages that return the same rows as the GraphQL pages. The endpoint turns what the core pipeline returns into OData 4.0 JSON; R6 story 2 extends the same endpoint with writes.

## Requirements

- **REQ-05 — Execute:** WHEN `GET /odata/{entitySet}` arrives without `X-Dry-Run: true`, the gateway shall run the request through the core pipeline.
- **REQ-05 — Page body:** WHEN the core pipeline returns rows, the gateway shall answer 200 with the [04 read page body](../../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5) and `OData-Version: 4.0`.
- **REQ-05 — Skip refused:** IF the request carries `$skip`, THEN the gateway shall answer 400 `skip-not-supported`.
- **REQ-05 — Other options refused:** IF the request carries `$expand`, `$apply`, `$search`, `$compute` or any other unsupported option, THEN the gateway shall answer 400 `option-not-supported`.
- **REQ-05 — Page size:** The gateway shall take the page size from `Prefer: odata.maxpagesize`, else `X-Page-Size`, else the connection's default page size.
- **REQ-05 — Preference applied:** WHEN the gateway accepts `odata.maxpagesize`, the gateway shall answer `Preference-Applied: odata.maxpagesize=<n>`.
- **REQ-05 — Page size refused:** IF the page size exceeds the effective `maxPageSize`, THEN the gateway shall answer 400 `page-size-exceeded` without clamping.
- **REQ-05 — Total cap:** WHILE `$top=N` is set, the gateway shall return at most N rows across all pages of the sequence.
- **REQ-05 — Zero top:** IF the request carries `$top=0`, THEN the gateway shall answer 400 `validation-failed`.
- **REQ-05 — Next link:** WHEN more rows remain within the cap, the gateway shall add an absolute `@odata.nextLink` built as in [04 read endpoint contract](../../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5).
- **REQ-05 — Last page:** WHEN the remaining cap is 0 or no further row exists, the gateway shall answer without `@odata.nextLink`.
- **REQ-05 — Count:** WHEN `$count=true` arrives and the policy allows counts, the gateway shall put `@odata.count` on the first page only.
- **REQ-05 — Count refused:** IF `$count=true` arrives and the policy forbids counts, THEN the gateway shall answer 400 `count-disabled`.
- **REQ-05 — By key:** WHEN `GET /odata/{entitySet}({key})` matches a row, the gateway shall answer 200 with that entity and its `$entity` context.
- **REQ-05 — Key not found:** IF a key-addressed GET matches no row, THEN the gateway shall answer 404 `key-not-found`.
- **REQ-05 — Values:** The gateway shall write each value in the form of the [04 value table](../../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5).
- **REQ-05 — Exact numbers:** WHEN `Accept` carries `IEEE754Compatible=true`, the gateway shall write Int64 values, Decimal values and `@odata.count` as JSON strings.
- **REQ-05 — Error body:** IF any stage fails, THEN the gateway shall answer the OData error body with the registry status and the `X-Trace-Id` header.
- **REQ-05 — Schema drift:** WHEN the gateway answers `schema-drift`, the gateway shall set the connection's `SchemaCurrent` condition to false.
- **REQ-05 — No leak:** IF a request fails, THEN the gateway shall return no SQL text, parameter value or driver message.
- **REQ-14 (OKR-2) — Same pages:** WHEN equivalent OData and GraphQL requests page the same rows, the contract test shall find the same row sequence and the same first-page compiled command.

## Invariants & Boundaries

- Binding invariants: INV-1 (parameter values), INV-4 (deterministic SQL), INV-5 (page size), INV-7 (time and size bounds), INV-19 (no secret exposure), INV-20 (one error registry).
- Must not change: the core OData translator, validator and generator (core stories 2, 4, 5); the dry run and the pre-execution error surface of E05 story 2.
- Out of scope: OData writes (R6 story 2); ETags; the `IEEE754Compatible` form on GraphQL; each dialect's SQL and real-database page walk (the Read SQL story of each dialect pack, first [Read SQL for Firebird](../../epic-gw-dialect-firebird/tickets/story-read-sql-firebird.md)).

## Verification

Fixture: API tests with the analyzed fixture connection (dialect `fake`, policy page size 50, max 200, counts allowed), the core fake dialect pack (core story 8), the story 3 cursor codec with a fixed key and a fake clock, and the story 3 in-memory reference executor over 1,003 `orders` rows with duplicate `created_at` values, unless a case scripts the core fake driver. No database is involved.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC5-1 | Happy | Reference executor | `GET /odata/orders?$filter=status in ('open','hold')&$orderby=created_at,id&$top=120` with `Prefer: odata.maxpagesize=50`, then follow each `@odata.nextLink` with the same `Prefer` | Pages of 50, 50, 20 rows; links carry `$top=70` then `$top=20`; the third page has no `@odata.nextLink`; each response has `Preference-Applied: odata.maxpagesize=50` and `OData-Version: 4.0` |
| AC5-2 | Contract (OKR-2) | Reference executor | AC5-1 and the equivalent GraphQL query `orders(filter:{status:{in:["open","hold"]}}, orderBy:[{created_at:ASC},{id:ASC}], first:50)` paged three times | The first 120 ids are equal and in the same order; the first-page compiled commands are byte-identical (fetch 51 both) |
| AC5-3 | Edge | Reference executor, 1,003 rows | `GET /odata/orders?$orderby=created_at` with `X-Page-Size: 200`, following links to the end | 6 pages (200 × 5 + 3); 1,003 distinct ids; no `$top` in any link; the last page has no link |
| AC5-4 | Edge | Fake driver scripted with exactly 2 rows for fetch 3 | `GET /odata/orders?$top=2` with `Prefer: odata.maxpagesize=5` | SQL fetch `min(5,2)+1 = 3`; 2 rows; no `@odata.nextLink` (remaining 0) |
| AC5-5 | Happy | Reference executor | The [04 example](../../../../arch-data-gateway/detail-design/04-odata.md#example) with `$count=true` | `@odata.context` ends `#orders(id,status,total,created_at)`; `@odata.count` equals the matching row count; the next page has no `@odata.count`; values follow the value table (`total` `120.00`, `created_at` with `Z`) |
| AC5-6 | Edge | Fake driver scripted with one row of the all-types fixture snapshot (E05 story 2) | `GET /odata/all_types` with `Accept: application/json;IEEE754Compatible=true`; again without the parameter | Int64 and Decimal as strings, then as numbers; Binary base64url without padding; Date, Time and DateTime in the table forms; `null` for NULL |
| AC5-7 | Happy | Row 42 exists; key 9999 does not | `GET /odata/orders(42)`; `GET /odata/orders(9999)`; `GET /odata/order_lines(order_id=1,line_no=2)` | 200 entity with `@odata.context` `…#orders/$entity`; 404 `{error:{code:"key-not-found"}}`; 200 composite-key entity |
| AC5-8 | Exceptional | — | `$skip=10`; `$expand=lines`; `$top=0` | 400 `skip-not-supported`; 400 `option-not-supported` with `target` `$expand`; 400 `validation-failed`; all OData error bodies, zero driver calls |
| AC5-9 | Exceptional | Policy `maxPageSize` 200; second connection with counts forbidden | `Prefer: odata.maxpagesize=201`; `$count=true` on the second connection | 400 `page-size-exceeded` and no `Preference-Applied`; 400 `count-disabled` |
| AC5-10 | Exceptional | A next link from AC5-1 | Change `$filter` in the link and send it; send it after re-analyze to a new snapshot hash; advance the clock 25 h and send it | 400 `cursor-invalid`; 409 `cursor-stale-schema`; 400 `cursor-expired` |
| AC5-11 | Exceptional | View `open_orders` (no key) | `GET /odata/open_orders` with 60 rows; then a request with `$skiptoken=x`; then with `X-Cursor-Columns: id` | One page, no `@odata.nextLink`, `@odata.context` `…/$metadata#Collection(<namespace>.open_orders)` (a keyless set is read through its function import, Decision Y13); 400 `cursor-requires-unique-key`; paged with links on the path `open_orders` |
| AC5-12 | Exceptional | Fake driver throws an error the fake pack maps to `schema-drift`; a second script blocks until cancelled with the fake clock past 30 s | `GET /odata/orders` each | 409 `schema-drift` and the connection's `SchemaCurrent` is false; 504 `statement-timeout`; the bodies hold no SQL text, value or driver message |
| AC5-13 | Exceptional | Connection with unreadable credentials; fake driver open failure mapped to `connect-auth-failed` | `GET /odata/orders` each | 409 `credentials-unreadable`; 422 `connect-auth-failed` (OData error body) |
| AC5-14 | Contract | AC5-1 first page | Inspect the command log and the response headers | The log holds the statement hash and row count only; `open` and `hold` are bound as parameters; no value appears in logs; `X-Trace-Id` present |
| AC5-15 | Contract | App behind path base `/gw` with `X-Forwarded-Proto: https`, `X-Forwarded-Host: api.example.com` | AC5-1 first request | The link starts with `https://api.example.com/gw/odata/orders?` |

| Requirement / invariant | Cases | Check Method |
| --- | --- | --- |
| REQ-05 Execute, Page body, Page size, Preference applied, Total cap, Next link, Last page | AC5-1, AC5-3, AC5-4, AC5-15 | API test (reference executor, scripted driver) |
| REQ-05 Count, Count refused, Page size refused, Skip refused, Other options refused, Zero top | AC5-5, AC5-8, AC5-9 | API test |
| REQ-05 By key, Key not found | AC5-7 | API test (scripted driver) |
| REQ-05 Values, Exact numbers | AC5-5, AC5-6 | API test (scripted driver) |
| REQ-05 Error body, Schema drift, No leak; INV-7, INV-19, INV-20 | AC5-8 … AC5-13 | API test |
| REQ-14 (OKR-2); INV-4 | AC5-2 | Contract test (reference executor) |
| INV-5 | AC5-9 | API test |
| INV-1 | AC5-14 | Contract test |

Verify: `GET /odata/orders?$top=120` with `Prefer: odata.maxpagesize=50` against the core fake dialect pack and the in-memory reference executor returns pages of 50, 50 and 20 linked by `@odata.nextLink`, with the same rows as the GraphQL pages and no link after the cap.

## References

- parent — [epic-gw-r5-query](../epic-gw-r5-query.md), section Requirements
- design — [04-odata.md](../../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5), sections Supported query options, Keyset via `$skiptoken`, Read endpoint contract (R5), Errors
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#token-format), section Token format
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#pipeline), section Pipeline
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- story — [core story 4: Translate OData requests into QueryIR](../../epic-gw-core-pipeline/tickets/story-translate-odata-to-queryir.md); [E05 story 2](../../epic-gw-r4-schema-and-monitoring/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (context resolver, `$metadata`, dry run)
- story — [R6 story 2: Write rows by key through /odata](../../epic-gw-r6-mutations/tickets/story-odata-key-writes.md) (extends this endpoint)
- prd — [OKR-2](../../../../prd-data-gateway/prd-data-gateway.md#okrs)

## Notes

- Decision: 2026-12-14 (Decisions N3, O3, P1). Former S4 story 2. URL parsing and the runtime EDM model are core story 4; the dry run and the pre-execution errors are E05 story 2; this story keeps the `/odata` read endpoint, `$skiptoken` next links, the `$top` total cap and OData shaping, accepted on the core fake dialect pack.
- Decision: 2026-12-14 (PRD OKR-2). This story owns the OData-nextLink-pages-equal-GraphQL-pages measurement (REQ-14, AC5-2).
- Decision: 2026-12-14 (source: 04, sections Endpoints and Supported query options). `$count` and key-addressed GET stay in this story as 04 specifies them; whether they are in R5 scope is an open question in the epic Notes (S6), so REQ-05 of the epic is not widened.
- Decision: 2026-12-14 (source: validation report, R5 Verify row). The dry run is delivered and tested by E05 story 2, so the Verify line claims no dry run here.
- Decision: 2026-12-14 (source: 04, section Example; OData JSON Format 4.01 §4.5.1, accessed 2026-12-14). The response uses the OData 4.0 annotation names `@odata.context`, `@odata.count` and `@odata.nextLink`; the 4.01 short names are not emitted.
- Decision: 2026-12-14 (source: 04, section Example; 03, section Request / response examples). Decimal is a JSON number on OData and a JSON string on GraphQL; OData clients that need exact decimals send `IEEE754Compatible=true` (OData JSON Format 4.01 §3.2).
- Decision: 2026-12-14 (source: 04, section Keyset via `$skiptoken`). Page size and `X-Cursor-Columns` are not encoded in the next link; the client resends them, and the keyset does not depend on the page size.
- Decision: 2026-12-14 (source: [core story 2](../../epic-gw-core-pipeline/tickets/story-validate-queryir.md), rules V12 and V13). `page-size-exceeded` and `count-disabled` are validator codes; this story only maps them to the OData error body.
- Decision: 2026-12-14 (product owner). Cross-epic `after`: core 3.4 (OData translator) and E05 5.2 (endpoint wiring, `$metadata`, dry run).
- Assumption: the paging tests reuse the in-memory reference executor that story 3 introduces as its property-test oracle.
- Risk: medium — a wrong next link or total cap makes OData clients miss or repeat rows, while GraphQL stays correct.
- Decision: 2026-12-14 (Decision Y13, architect R&D; PR review finding 1). A keyless view is a complex type read through a function import of the same name (CSDL 4.01 §6.5), so `GET /odata/open_orders` keeps its URL and options and answers with the context URL `#Collection(<type>)` (AC5-11; [04 read endpoint contract](../../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5)).
