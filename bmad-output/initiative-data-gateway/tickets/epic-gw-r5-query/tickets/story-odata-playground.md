---
id: 6
type: story
title: "OData mode in the playground"
parent: "epic-gw-r5-query"
covers: ["REQ-06"]
okrs: []
invariants: ["INV-15", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [4, 5]
refined: true
hitl: false
risk: medium
---

# OData mode in the playground

## Description

A developer switches the console playground to an OData tab, types a path such as `orders?$filter=status eq 'open'` with completion from `$metadata`, pages a real run through `@odata.nextLink`, and sees the SQL when the opt-in Dry run toggle is on. The tab reuses the Dry run toggle (off by default), the environment badge, the page-size field and the headers panel of story 4.

## Requirements

- **REQ-06 — Mode tabs:** The playground shall show `GraphQL | OData` tabs above the editor.
- **REQ-06 — Tab state:** WHEN the user switches tabs, the playground shall keep each tab's editor text and last result and send no request.
- **REQ-06 — Path editor:** The OData tab shall edit one free-text line relative to `/odata/`.
- **REQ-06 — Metadata fetch:** WHEN a connection is selected, the playground shall fetch `$metadata` through the BFF once for that connection.
- **REQ-06 — Completion:** WHILE the user types a path, the playground shall offer entity-set names, property names of the typed set and the operator snippets of [08](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-odata-tab-r5).
- **REQ-06 — Shared dry run:** The playground shall apply the story 4 Dry run toggle, its default (off) and its environment badge unchanged to the OData tab.
- **REQ-06 — Request:** WHEN the user runs the OData tab, the playground shall send `GET /proxy/rdbms-odata/<path>` with the headers listed in [08](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-odata-tab-r5).
- **REQ-06 — Page size:** WHEN the page-size field holds a number, the playground shall send it as `Prefer: odata.maxpagesize` on the OData tab.
- **REQ-06 — Dry-run result:** WHEN a dry-run response arrives, the playground shall render the SQL, the parameter table and the warnings, with no row grid.
- **REQ-06 — Real result:** WHEN a real response arrives, the playground shall render `value` in the results table with `@odata.count` when present.
- **REQ-06 — Next page:** WHILE the last response has `@odata.nextLink`, the playground shall enable Next page, which requests that link through the BFF route.
- **REQ-06 — Page reset:** WHEN the path, the connection or the Dry run checkbox changes, the playground shall reset the page counter to 1.
- **REQ-06 — Errors:** WHEN the gateway answers an OData error body, the playground shall show its code, message and `target` in the errors panel.
- **REQ-06 — Bad link:** IF a next link holds no `/odata/` segment, THEN the playground shall show an error and send no request.
- **REQ-06 — No stored values:** The playground shall keep results, next links and parameter values out of local storage, session storage and the URL.

## Invariants & Boundaries

- Binding invariants: INV-15 (dry run), INV-19 (no secret exposure), INV-24 (console design).
- Must not change: the GraphQL tab behavior of story 4.
- Out of scope: OData writes and the method selector (R6 story 4); a visual URL builder.

## Verification

Fixture: component tests with a stubbed `fetch`; browser tests with Playwright against the console and BFF in front of a gateway test host whose registry holds the core fake dialect pack with its scripted driver, the analyzed connection `sales-sandbox` (environment `sandbox`) and `sales-prod` (environment `production`), as in story 4. No database is involved.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC6-1 | Happy | Playground open on `sales-sandbox` | Click the OData tab, type `orders?$filter=status eq 'open'`, Run | Request `GET /proxy/rdbms-odata/orders?$filter=status%20eq%20'open'` with `X-Connection-Id`, `X-Dry-Run: true` and `Accept: application/json;IEEE754Compatible=true`; the SQL preview shows the SQL and the row `$p0 | String | VARCHAR(20)` (fixture snapshot native type); no `open` value appears in the preview; the gateway driver spy shows zero calls |
| AC6-2 | Happy | Driver scripted with 5 matching rows; page size field 2 | With Dry run off, Run, Next page, Next page | The run bar shows `sales-sandbox` with the `Sandbox` badge and no warning or dialog appears; requests carry `Prefer: odata.maxpagesize=2` and no `X-Dry-Run`; pages show 2, 2, 1 rows, "Page 3", 5 distinct ids; Next page is disabled on page 3 |
| AC6-3 | Edge | `sales-prod` selected, Dry run off | Run `orders?$top=1` | The run bar shows `sales-prod` with the `Production` badge; no warning, alert or dialog appears; exactly one request is sent |
| AC6-4 | Edge | GraphQL tab holds a query and a result; OData tab holds a path | Switch tabs twice; then select `sales-prod` | Each tab shows its own text and result after switching, with no request sent; after the connection change Dry run is off and both results are cleared |
| AC6-5 | Happy | `$metadata` fixture with sets `orders` (`id`, `status`, `total`) and `customers` | Type `or` at line start; then `orders?$select=` | Completion offers `orders` (not `customers`); then `id`, `status`, `total`; `$metadata` was fetched once for the connection |
| AC6-6 | Exceptional | Gateway answers 400 `{error:{code:"unknown-column", message:"Column 'totl' does not exist on 'orders'.", target:"$filter"}}`; then 400 `option-not-supported` for `$expand` | Run each | The errors panel shows code, message and target; the previous grid is cleared; Next page is disabled |
| AC6-7 | Edge | A real page with a next link, `$count=true` in the path | Edit the path; or toggle Dry run | `@odata.count` shown on the first page; after the edit or toggle the page counter returns to 1 and Next page is disabled until the next Run |
| AC6-8 | Contract | — | Map `https://gw/odata/orders?$skiptoken=a%2Bb`, `https://gw/gw2/odata/order_lines?$top=3&$skiptoken=x` and a URL without `/odata/` to the BFF route | `/proxy/rdbms-odata/orders?$skiptoken=a%2Bb` (encoding unchanged); `/proxy/rdbms-odata/order_lines?$top=3&$skiptoken=x`; an error shown on the page and no request sent |
| AC6-9 | Contract | After AC6-2 | Inspect local storage, session storage and the page URL | Only the two editor texts are in session storage; no row value, next link or parameter value is stored |
| AC6-10 | Contract | OData tab page source | Run the beehexa.design rules check | Components come from `@beehexa/shadcn-vue`; the check passes |

| Requirement / invariant | Cases | Check Method |
| --- | --- | --- |
| REQ-06 Request, Page size, Dry-run result, Real result, Next page; INV-15 | AC6-1, AC6-2 | Playwright |
| REQ-06 Metadata fetch, Completion, Path editor | AC6-5 | Playwright |
| REQ-06 Shared dry run, Mode tabs, Tab state, Errors, Page reset | AC6-2 … AC6-4, AC6-6, AC6-7 | Playwright, component test |
| REQ-06 Bad link | AC6-8 | Unit test |
| REQ-06 No stored values; INV-19 | AC6-1, AC6-9 | Playwright, component test |
| INV-24 | AC6-10 | CI lint check |

Verify: In the console playground, switch to OData, turn Dry run on and see the SQL preview, then turn it off, run and page twice through `@odata.nextLink` with no duplicates and no warning or dialog.

## References

- parent — [epic-gw-r5-query](../epic-gw-r5-query.md), section Requirements
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-odata-tab-r5), sections Playground, Playground OData tab (R5), BFF configuration
- design — [04-odata.md](../../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5), sections Supported query options, Read endpoint contract (R5)
- story — [story 4: GraphQL playground in the console](story-graphql-playground.md) (Dry run toggle, environment badge, page-size field, headers panel)
- story — [story 5: Read and page through OData](story-read-through-odata.md); [E05 story 2](../../epic-gw-r4-schema-and-monitoring/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (`$metadata`, dry-run body)

## Notes

- Decision: 2026-12-14 (Decisions N3, O3). Former S4 story 3. Dialect-neutral console work, accepted on the core fake dialect pack; the Firebird console run is an epic `Done when` check, not a prerequisite.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The tab follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground).
- Decision: 2026-12-14 (source: 08, section Playground; 04, section Supported query options). The page-size field and the headers panel are the ones story 4 defines; the OData tab sends the page size as `Prefer: odata.maxpagesize`, which 04 reads first.
- Decision: 2026-12-14 (source: 04, section Keyset via `$skiptoken`). Next page follows the server link, which already carries the remaining `$top`; it is disabled when there is no link and on a dry run.
- Assumption: the OData completion is a small completion provider over the parsed `$metadata`, because Monaco has no OData language service.
- Assumption: the playground sends `IEEE754Compatible=true` so Int64 and Decimal values arrive as strings and show exactly; the grid does not convert them back to numbers.
- Decision: 2026-12-14 (Decision Y1, user). The OData tab shares story 4's opt-in Dry run toggle, off by default, and the display-only environment badge; no warning or dialog appears before a run.
- Risk: medium — a wrong link mapping or a stray `X-Dry-Run` header on the OData tab could show a wrong page or a preview instead of rows.
