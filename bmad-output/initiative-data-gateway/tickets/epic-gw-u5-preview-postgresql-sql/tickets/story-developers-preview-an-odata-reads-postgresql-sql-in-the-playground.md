---
id: 9
type: story
title: "Developers preview an OData read's PostgreSQL SQL in the playground"
parent: epic-gw-u5-preview-postgresql-sql
covers: ["E05-REQ-12"]
okrs: []
invariants: ["INV-15", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [3, 8]
refined: true
hitl: false
risk: medium
---

# Developers preview an OData read's PostgreSQL SQL in the playground

## Description

A developer switches the console playground to an OData tab, types a path such as `orders?$filter=status eq 'open'` with completion from `$metadata`, and with the opt-in Dry run toggle on sees the compiled PostgreSQL SQL, its parameter table and warnings, or the OData error, with no database call. The tab reuses the Dry run toggle (off by default), the connection label, the page-size field and the headers panel of story 21.8; real runs and `@odata.nextLink` paging arrive in story 22.6.

## Requirements

- **E05-REQ-12 — Mode tabs:** The playground shall show `GraphQL | OData` tabs above the editor.
- **E05-REQ-12 — Tab state:** WHEN the user switches tabs, the playground shall keep each tab's editor text and last result and send no request.
- **E05-REQ-12 — Path editor:** The OData tab shall edit one free-text line relative to `/odata/`.
- **E05-REQ-12 — Metadata fetch:** WHEN a connection is selected, the playground shall fetch `$metadata` through the BFF once for that connection.
- **E05-REQ-12 — Completion:** WHILE the user types a path, the playground shall offer entity-set names, property names of the typed set and the operator snippets of [08](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-odata-tab-r5).
- **E05-REQ-12 — Shared dry run:** The playground shall apply the story 21.8 Dry run toggle, its default (off) and its connection label unchanged to the OData tab.
- **E05-REQ-12 — Request:** WHEN the user runs the OData tab, the playground shall send `GET /proxy/rdbms-odata/<path>` with the headers listed in [08](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-odata-tab-r5).
- **E05-REQ-12 — Page size:** WHEN the page-size field holds a number, the playground shall send it as `Prefer: odata.maxpagesize` on the OData tab.
- **E05-REQ-12 — Dry-run result:** WHEN a dry-run response arrives, the playground shall render the SQL, the parameter table and the warnings, with no row grid.
- **E05-REQ-12 — Errors:** WHEN the gateway answers an OData error body, the playground shall show its code, message and `target` in the errors panel.
- **E05-REQ-12 — No stored values:** The playground shall keep results and parameter values out of local storage, session storage and the URL.

## Invariants & Boundaries

- Binding invariants: INV-15 (dry run), INV-19 (no secret exposure), INV-24 (console design).
- Must not change: the GraphQL tab behavior of story 21.8.
- Out of scope: real runs, the results grid, `@odata.count`, Next page through `@odata.nextLink`, the page counter and the link mapping (story 22.6); OData writes and the method selector (story 23.6); a visual URL builder; the environment badge (roadmap, Decision Z2).

## Verification

Fixture: component tests with a stubbed `fetch`; browser tests with Playwright against the console and BFF in front of the gateway test host of story 21.8: the PostgreSQL pack with a mocked Npgsql driver and a driver spy, and the analyzed PostgreSQL connections `sales-pg` (core fixture `sales-snapshot.json`) and `crm-pg`. No database is involved. The expected SQL is the story 21.7 golden for the same request.

| ID | Type | Given | When | Then |
|---|---|---|---|---|
| AC6-1 | Happy (INV-15) | Playground open on `sales-pg`, Dry run on, page-size field empty | Click the OData tab, type `orders?$filter=status eq 'open'`, Run | Request `GET /proxy/rdbms-odata/orders?$filter=status%20eq%20'open'` with `X-Connection-Id`, `X-Dry-Run: true` and `Accept: application/json;IEEE754Compatible=true`; the SQL preview shows `SELECT "id", "customer_id", "status", "total", "created_at", "shipped_at" FROM "sales"."orders" WHERE "status" = @p0 ORDER BY "id" LIMIT 51` and the row `@p0 \| String \| varchar(20)`; no `open` value appears in the preview; no row grid; the driver spy shows zero calls |
| AC6-2 | Happy | `sales-pg`, Dry run on, page size 2, `X-Cursor-Columns: created_at,id` | Run `orders?$filter=status in ('open','hold') and (total gt 100 or customer_id eq null)&$orderby=created_at,id&$select=id,status,total,created_at` | The request carries `Prefer: odata.maxpagesize=2` and `X-Cursor-Columns: created_at,id`; the preview shows the same SQL as the GraphQL tab for the 03 read example (story 21.7 golden R2) with `@p0`, `@p1` String `varchar(20)` and `@p2` Decimal `decimal(12,2)` |
| AC6-3 | Edge | Playground open on the OData tab | Select `crm-pg`, then `sales-pg`; turn Dry run on; Run `orders?$top=1` | Dry run was off after each connection change; the run bar shows `sales-pg` and the dialect `PostgreSQL`; no warning, alert or dialog appears; exactly one request is sent |
| AC6-4 | Edge | GraphQL tab holds a query and a dry-run result; OData tab holds a path | Switch tabs twice; then select `crm-pg` | Each tab shows its own text and result after switching, with no request sent; after the connection change Dry run is off and both results are cleared |
| AC6-5 | Happy | `$metadata` fixture with sets `orders` (`id`, `status`, `total`) and `customers` | Type `or` at line start; then `orders?$select=` | Completion offers `orders` (not `customers`); then `id`, `status`, `total`; `$metadata` was fetched once for the connection |
| AC6-6 | Exceptional | Dry run on; the gateway answers 400 `{error:{code:"unknown-column", message:"Column 'totl' does not exist on 'orders'.", target:"$filter"}}`; then 400 `option-not-supported` for `$expand`; then `skip-not-supported` for `$skip=10` | Run each | The errors panel shows code, message and target; the previous preview is cleared |
| AC6-9 | Contract (INV-19) | After AC6-1 and AC6-2 | Inspect local storage, session storage and the page URL | Only the two editor texts are in session storage; no parameter value or preview is stored |
| AC6-10 | Contract (INV-24) | OData tab page source | Run the beehexa.design rules check | Components come from `@beehexa/shadcn-vue`; the check passes |

| Requirement / invariant | Cases | Check Method |
| --- | --- | --- |
| E05-REQ-12 Request, Page size, Dry-run result; INV-15 | AC6-1, AC6-2 | Playwright + API spy |
| E05-REQ-12 Metadata fetch, Completion, Path editor | AC6-5 | Playwright |
| E05-REQ-12 Shared dry run, Mode tabs, Tab state, Errors | AC6-3, AC6-4, AC6-6 | Playwright, component test |
| E05-REQ-12 No stored values; INV-19 | AC6-1, AC6-9 | Playwright, component test |
| INV-24 | AC6-10 | CI lint check |

Verify: In the console playground on `sales-pg`, switch to OData, turn Dry run on, Run `orders?$filter=status eq 'open'` and see the PostgreSQL SQL with the `@p0` parameter row and no value, with zero driver calls; the 04 example path previews the same SQL as the GraphQL tab, and `$skip=10` shows `skip-not-supported`.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-odata-tab-r5), sections Playground, Playground OData tab (R5), BFF configuration
- design — [04-odata.md](../../../../arch-data-gateway/detail-design/04-odata.md#metadata-and-dry-run-routes-r4), sections Supported query options, Metadata and dry-run routes (R4)
- story — [story 21.8: Developers preview a GraphQL read's PostgreSQL SQL in the playground](story-developers-preview-a-graphql-reads-postgresql-sql-in-the-playground.md) (Dry run toggle, connection label, page-size field, headers panel)
- story — [story 21.3](story-translate-odata-to-queryir.md) (OData translator); [story 21.6](story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (`$metadata`, dry-run body)
- story — [story 22.6: Developers run reads and page rows in the playground](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-developers-run-reads-and-page-rows-in-the-playground.md) (real runs and `@odata.nextLink` paging)

## Notes

- Decision: 2026-12-14 (Decision Z4; [spine Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), U5 and U6). Split of old OData mode in the playground (old E06 story 6): this story keeps the dry-run part. The `Real result`, `Next page`, `Page reset` and `Bad link` lines and the real-run rows (old AC6-2 paging, AC6-3 production run, AC6-7 count and page reset, AC6-8 link mapping) moved to [story 22.6](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-developers-run-reads-and-page-rows-in-the-playground.md); AC6-2 and AC6-3 here are new dry-run rows, and ids AC6-7 and AC6-8 are not reused.
- Decision: 2026-12-14 (Decision Z2). The environment badge is roadmap with MCP; the OData tab shares story 21.8's connection label (name and dialect only).
- Decision: 2026-12-14 (Decision Z4). Visible on its own, and the console acceptance of story 21.3: its console row (the 04 example path previews the same SQL as the GraphQL tab; `$skip=10` shows `skip-not-supported`) runs in this story's Playwright suite on `sales-pg`.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The tab follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground).
- Decision: 2026-12-14 (source: 08, section Playground; 04, section Supported query options). The page-size field and the headers panel are the ones story 21.8 defines; the OData tab sends the page size as `Prefer: odata.maxpagesize`, which 04 reads first.
- Decision: 2026-12-14 (Decision Y1, user). The OData tab shares story 21.8's opt-in Dry run toggle, off by default; no warning or dialog appears before a run.
- Waits on 3 (story 21.3: OData translator) and 8 (story 21.8: the Playground page, Dry run toggle and connection label).
- Assumption: the OData completion is a small completion provider over the parsed `$metadata`, because Monaco has no OData language service.
- Assumption: the playground sends `IEEE754Compatible=true` so Int64 and Decimal values arrive as strings and show exactly; the grid of story 22.6 does not convert them back to numbers.
- Risk: medium — a stray `X-Dry-Run` header on the OData tab could show a preview instead of rows, or the reverse.
