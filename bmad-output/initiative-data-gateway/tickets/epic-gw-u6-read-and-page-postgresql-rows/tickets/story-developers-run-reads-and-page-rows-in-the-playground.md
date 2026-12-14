---
id: 6
type: story
title: "Developers run reads and page rows in the playground"
parent: epic-gw-u6-read-and-page-postgresql-rows
covers: ["E06-REQ-09", "E06-REQ-10"]
okrs: []
invariants: ["INV-5", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [3, 4, 5, "21.8", "21.9"]
refined: true
hitl: false
risk: medium
---

# Developers run reads and page rows in the playground

## Description

A developer turns Dry run off in the console playground, presses **Run** and sees PostgreSQL rows in the results table, then presses **Next page** to follow `endCursor` on the GraphQL tab or `@odata.nextLink` on the OData tab with no duplicate or skipped row. This is the console surface of U6: stories 22.1–22.5 are accepted through its checks.

## Requirements

- **E06-REQ-09 — Page-size field:** The playground headers panel shall offer a page-size field and an `X-Cursor-Columns` field.
- **E06-REQ-09 — Page size:** WHEN the page-size field holds a number, the playground shall send it as `X-Page-Size` on the GraphQL tab.
- **E06-REQ-09 — Cursor columns:** WHEN the `X-Cursor-Columns` field is filled, the playground shall send it as the `X-Cursor-Columns` header.
- **E06-REQ-09 — Real run:** WHILE Dry run is off, the playground shall send **Run** without the `X-Dry-Run` header.
- **E06-REQ-09 — Results:** WHEN a real GraphQL response arrives, the playground shall render its rows in the results table.
- **E06-REQ-09 — Next page:** WHEN `pageInfo.hasNextPage` is true, the playground shall send **Next page** with `after` set to `endCursor`.
- **E06-REQ-09 — Last page:** WHEN `pageInfo.hasNextPage` is false, the playground shall disable **Next page**.
- **E06-REQ-09 — Run bar:** WHEN a connection is selected, the run bar shall show the connection's name and dialect only.
- **E06-REQ-09 — No warning or dialog:** The playground shall show no warning, alert or dialog before a real run (Decision Y1).
- **E06-REQ-09 — Errors:** WHEN a real run answers a GraphQL error, the playground shall show its code, message and line in the errors panel.
- **E06-REQ-09 — BFF route:** The playground shall send every GraphQL **Run** and **Next page** through the BFF route `/proxy/rdbms-graphql/`.
- **E06-REQ-10 — Page size:** WHEN the page-size field holds a number, the playground shall send it as `Prefer: odata.maxpagesize` on the OData tab.
- **E06-REQ-10 — Real result:** WHEN a real OData response arrives, the playground shall render `value` in the results table with `@odata.count` when present.
- **E06-REQ-10 — Next page:** WHILE the last OData response has `@odata.nextLink`, the playground shall enable **Next page**, which requests that link through the BFF route.
- **E06-REQ-10 — Page counter:** WHEN **Next page** answers, the playground shall show "Page <n>".
- **E06-REQ-10 — Page reset:** WHEN the path, the connection or the Dry run toggle changes, the playground shall reset the page counter to 1.
- **E06-REQ-10 — Errors:** WHEN a real OData run answers an error body, the playground shall show its code, message and `target` in the errors panel.
- **E06-REQ-10 — Bad link:** IF a next link holds no `/odata/` segment, THEN the playground shall show an error and send no request.
- **E06-REQ-10 — No stored values:** The playground shall keep results, next links and parameter values out of local storage, session storage and the URL.

## Invariants & Boundaries

- Binding invariants: INV-5 (page size, shown as `page-size-exceeded`), INV-19 (no secret exposure), INV-24 (console design).
- Must not change: the playground page, connection picker, completion, Dry run toggle (off by default) and SQL preview of stories 21.8 and 21.9; the API's neutral dry-run contract.
- Out of scope: the dry run and its SQL preview (stories 21.8 and 21.9); mutations, OData writes and the method selector (story 23.6); the environment and system-mode badges (roadmap with [MCP agent access](../../../../../docs/ProductRoadmap.md#mcp-agent-access), Decision Z2).

## Verification

Fixture: component tests with a stubbed `fetch`; browser tests with Playwright against the console and BFF in front of a gateway test host whose registry holds the PostgreSQL pack with the mocked Npgsql driver (the core scripted ADO.NET doubles of story 19.2), and the analyzed connection `sales-pg` (dialect `postgresql`, server PostgreSQL 19.0, the core fixture snapshot, policy `maxPageSize` 50). No database is involved. Rows marked "accepts 22.n" are the console checks of the backend stories of U6.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC6-1 E06-REQ-09 Real run, Results, Next page, Last page, Page size (accepts 22.1, 22.3) | GraphQL tab, the 03 example query, page size 2, mocked driver over 5 matching rows, Dry run off: **Run**, **Next page**, **Next page** | No `X-Dry-Run` header; each request carries `X-Page-Size: 2`; pages of 2, 2 and 1 rows; 5 distinct ids; the second **Next page** sends `after` = page 2's `endCursor`; **Next page** disabled on page 3 | Playwright |
| AC6-2 E06-REQ-09 Page-size field, Cursor columns | Page size 2, `X-Cursor-Columns: created_at`; **Run** | The request carries `X-Page-Size: 2` and `X-Cursor-Columns: created_at` | Component test |
| AC6-3 E06-REQ-09 Run bar, No warning or dialog | Select `sales-pg`; **Run** with Dry run off | The run bar shows `sales-pg` and `PostgreSQL`; no environment or system-mode badge exists; no warning, alert or dialog appears; exactly one request is sent | Playwright |
| AC6-4 E06-REQ-09 Errors | **Run** a query with an unknown column `totl` at line 2, Dry run off | The errors panel shows `unknown-column`, the message and line 2; the previous grid is cleared | Playwright |
| AC6-5 E06-REQ-10 Page size, Real result, Next page, Page counter (accepts 22.5) | OData tab, path `orders?$orderby=created_at,id&$top=5`, page size 2, mocked driver over 6 matching rows, Dry run off: **Run**, **Next page**, **Next page** | Requests carry `Prefer: odata.maxpagesize=2`, `Accept: application/json;IEEE754Compatible=true` and no `X-Dry-Run`; pages of 2, 2 and 1 rows; "Page 3"; 5 distinct ids; **Next page** disabled on page 3 (no link after the `$top` cap) | Playwright |
| AC6-6 E06-REQ-10 Real result, Page reset | A real page with a next link and `$count=true` in the path; then edit the path; then toggle Dry run | `@odata.count` shown on the first page; after the edit or toggle the page counter is 1 and **Next page** stays disabled until the next **Run** | Playwright |
| AC6-7 E06-REQ-10 Errors | Gateway answers 400 `{error:{code:"unknown-column", message:"Column 'totl' does not exist on 'orders'.", target:"$filter"}}` | The errors panel shows code, message and target; the previous grid is cleared; **Next page** is disabled | Playwright |
| AC6-8 E06-REQ-10 Bad link | Map `https://gw/odata/orders?$skiptoken=a%2Bb`, `https://gw/gw2/odata/order_lines?$top=3&$skiptoken=x` and a URL without `/odata/` to the BFF route | `/proxy/rdbms-odata/orders?$skiptoken=a%2Bb` (encoding unchanged); `/proxy/rdbms-odata/order_lines?$top=3&$skiptoken=x`; an error shown on the page and no request sent | Unit test |
| AC6-9 E06-REQ-10 No stored values; INV-19 | After AC6-5 | Only the two editor texts are in session storage; no row value, next link or parameter value is in local storage, session storage or the page URL | Playwright, component test |
| AC6-10 E06-REQ-09, E06-REQ-10 same pages (accepts 22.5) | The AC6-5 rows paged on the OData tab and the equivalent GraphQL query paged on the GraphQL tab, page size 2 | The same 5 ids in the same order on both tabs | Playwright |
| AC6-11 INV-5 (accepts 22.4) | Page size 51 with `maxPageSize` 50; **Run** on each tab | The errors panel shows `page-size-exceeded`; no rows | Playwright |
| AC6-12 Duplicate sort keys (accepts 22.4) | GraphQL tab, mocked driver over 9 rows with 3 `created_at` values shared by 3 rows each, page size 2, `X-Cursor-Columns: created_at`: **Run**, then **Next page** to the end | 5 pages (2, 2, 2, 2, 1 rows); 9 distinct ids, none repeated | Playwright |
| AC6-13 Native values and long walk (accepts 22.2) | GraphQL tab, mocked driver over 120 `orders` rows, page size 50, `X-Cursor-Columns: created_at,id`: **Run**, **Next page**, **Next page** | Pages of 50, 50 and 20 rows; 120 distinct ids; the `created_at` cells show UTC instants | Playwright |
| AC6-14 Driver failure (accepts 22.1) | Mocked driver throws a `PostgresException` whose message holds `s3cret-value`; **Run** | The errors panel shows `database-error` and its fixed message; `s3cret-value` appears nowhere on the page | Playwright |
| AC6-15 E06-REQ-09 BFF route | Network log of the runs above | Every GraphQL request goes to `/proxy/rdbms-graphql/` and every OData request to `/proxy/rdbms-odata/` | Playwright |
| INV-24 | Playground read components | Components come from `@beehexa/shadcn-vue`; the beehexa.design rules check passes | CI lint check |

Verify: In the console playground on the PostgreSQL connection `sales-pg` (mocked Npgsql driver, 5 matching rows) with Dry run off and page size 2, **Run** and **Next page** twice show pages of 2, 2 and 1 rows on the GraphQL tab and on the OData tab, with the same 5 ids and no duplicate, and the run bar shows `sales-pg` and PostgreSQL with no warning or dialog.

## References

- parent — [epic-gw-u6-read-and-page-postgresql-rows](../epic-gw-u6-read-and-page-postgresql-rows.md), section Requirements
- design — [08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground), [08 Playground OData tab](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-odata-tab-r5), [08 beehexa.design mapping](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#beehexadesign-mapping-strict)
- design — [03 Headers](../../../../arch-data-gateway/detail-design/03-graphql.md#headers); [04 Keyset via `$skiptoken`](../../../../arch-data-gateway/detail-design/04-odata.md#keyset-via-skiptoken), [04 Read endpoint contract](../../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5); [05 Inputs](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#inputs)
- story — [story 21.8: GraphQL playground in the console](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-a-graphql-reads-postgresql-sql-in-the-playground.md) and [story 21.9: OData mode in the playground](../../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-an-odata-reads-postgresql-sql-in-the-playground.md) (page, tabs, completion, Dry run and SQL preview)
- story — [story 22.1](story-execute-reads-in-the-commandexecutor.md), [story 22.2](story-execute-postgresql-reads-with-the-mocked-driver.md), [story 22.3](story-read-through-graphql.md), [story 22.4](story-page-with-keyset-cursors.md), [story 22.5](story-read-through-odata.md) (accepted through this story)
- story — [story 23.6: Run mutations and OData writes from the playground](../../epic-gw-u7-write-postgresql-rows/tickets/story-run-mutations-and-odata-writes-from-the-playground.md) (extends this page)

## Notes

- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U5 and U6). Split from old E06 story 4 (GraphQL playground in the console) and old E06 story 6 (OData mode in the playground): their dry-run parts are stories 21.8 and 21.9 in U5; their real-run parts are this story. The requirement lines and cases are the real-run lines and cases of the two old stories, renumbered; AC6-10 … AC6-14 are the console checks of stories 22.1–22.5.
- Decision: 2026-12-14 (Decision Z2, user; [08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground)). The run bar shows the connection name and dialect only; the environment badge and the system-mode badge are roadmap with MCP, and the former `after` on the system-mode story is dropped.
- Decision: 2026-12-14 (Decision Y1, user). The gateway is an automation library: Dry run is an opt-in toggle, off by default and never turned on by the console, and no warning or dialog appears before a run.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The page follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (source: 08, section Playground; 04, section Supported query options). One page-size field serves both tabs: GraphQL sends it as `X-Page-Size`, OData as `Prefer: odata.maxpagesize`, which 04 reads first.
- Decision: 2026-12-14 (source: 04, section Keyset via `$skiptoken`). **Next page** follows the server link, which already carries the remaining `$top`; it is disabled when there is no link and on a dry run.
- Assumption: the GraphQL variables editor stays with story 21.8, because the dry run already needs variables; this story adds the page-size and `X-Cursor-Columns` fields to the headers panel.
- Assumption: the playground sends `IEEE754Compatible=true` on the OData tab so Int64 and Decimal values arrive as strings and show exactly; the grid does not convert them back to numbers.
- Waits on 3, 4 and 5 because: **Run** and **Next page** call the real `/graphql` and `/odata` reads and the signed cursors. Waits on "21.8" and "21.9" because: this story extends their page and tabs.
- Risk: medium — a wrong link mapping or a stray `X-Dry-Run` header would show a wrong page or a preview instead of rows.
