---
id: 4
type: story
title: "GraphQL playground in the console"
parent: "epic-gw-r5-query"
covers: ["REQ-04"]
okrs: []
invariants: ["INV-15", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [2, 3, "1.2", "2.4", "4.3", "5.2"]
refined: true
hitl: false
risk: medium
---

# GraphQL playground in the console

## Description

A developer picks a connection on the console Playground page, writes GraphQL with completion, runs and pages for real, and turns on the opt-in Dry run toggle (off by default) to see the compiled SQL without a target call. The run bar always shows which connection and environment a run hits, as display only. R6 story 4 extends this page with mutations and OData writes, and story 6 adds the OData tab.

## Requirements

- **REQ-04 — Connection picker:** The playground shall offer a picker of the saved connections.
- **REQ-04 — Badges:** WHEN a connection is selected, the playground shall show its environment badge and the current system-mode badge.
- **REQ-04 — Completion:** WHEN a connection is selected, the playground shall load that connection's SDL into the editor for completion.
- **REQ-04 — Headers panel:** The playground shall offer a headers panel with an `X-Cursor-Columns` field, a page-size field and a GraphQL variables editor.
- **REQ-04 — Page size:** WHEN the page-size field holds a number, the playground shall send it as `X-Page-Size` on the GraphQL tab.
- **REQ-04 — Cursor columns:** WHEN the `X-Cursor-Columns` field is filled, the playground shall send it as the `X-Cursor-Columns` header.
- **REQ-04 — Dry run default:** WHEN the page opens or the connection changes, the playground shall show the "Dry run" toggle off.
- **REQ-04 — Dry run kept:** The playground shall never turn Dry run on by itself.
- **REQ-04 — Dry run request:** WHILE Dry run is on, the playground shall send Run with `X-Dry-Run: true`.
- **REQ-04 — SQL preview:** WHEN a dry-run response arrives, the playground shall show the SQL and the parameter names and types without values.
- **REQ-04 — Environment badge:** The run bar shall show the selected connection's name and its environment badge (`Sandbox` or `Production`, with icon and text).
- **REQ-04 — Badge never blocks:** The environment badge shall never block or delay a run.
- **REQ-04 — No warning or dialog:** The playground shall show no warning, alert or dialog before a run, on any environment (Decision Y1).
- **REQ-04 — No validate button:** The playground shall offer no separate Validate button.
- **REQ-04 — Real run:** WHILE Dry run is off, the playground shall send Run without the `X-Dry-Run` header.
- **REQ-04 — Results:** WHEN a real response arrives, the playground shall render the rows in the results table.
- **REQ-04 — Next page:** WHEN `pageInfo.hasNextPage` is true, the playground shall send Next page with `after` set to `endCursor`.
- **REQ-04 — Errors:** WHEN the gateway answers a GraphQL error, the playground shall show its code, message and line in the errors panel.
- **REQ-04 — BFF route:** The playground shall call the gateway only through the BFF route `/proxy/rdbms-graphql/`.

## Invariants & Boundaries

- Binding invariants: INV-15 (dry run), INV-19 (no secret exposure), INV-24 (console design).
- Must not change: the API's neutral dry-run contract; the Dry run toggle and the environment badge exist in the UI only ([03 dry run](../../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12)).
- Out of scope: mutations and OData writes (R6 story 4); the OData tab (story 6).

## Verification

Fixture: component tests with a stubbed `fetch`; browser tests with Playwright against the console and BFF in front of a gateway test host whose registry holds the core fake dialect pack with its scripted driver, the analyzed connection `sales-sandbox` (environment `sandbox`) and `sales-prod` (environment `production`).

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 Connection picker, Badges | Open the playground, pick `sales-sandbox` | Both saved connections listed; `Sandbox` environment badge and the system-mode badge shown | Playwright |
| REQ-04 Completion | Type `ord` in the editor on `sales-sandbox` | Completion offers `orders` from the connection SDL | Playwright |
| REQ-04 Dry run default, Dry run kept | Open the playground; turn Dry run on; change the connection; run a query | Dry run off on open; off again after the connection change; still as set after the run | Playwright |
| REQ-04 Dry run request, SQL preview, INV-15 | Run the 03 example query with Dry run on | Request carries `X-Dry-Run: true`; SQL preview shows SQL with parameter names and types; gateway driver spy shows zero target calls | Playwright + API spy |
| INV-19 | SQL preview of the previous row; the query filters on the value `open` | The value `open` appears in the editor only, never in the preview | Component test |
| REQ-04 Environment badge, Badge never blocks | Select `sales-sandbox`, then `sales-prod` | The run bar shows `sales-sandbox` with the `Sandbox` badge, then `sales-prod` with the `Production` badge, each with icon and text | Playwright |
| REQ-04 No warning or dialog | Run the example query with Dry run off on `sales-prod` | No warning, alert or dialog appears; exactly one request is sent | Component test |
| REQ-04 No validate button | Inspect the toolbar | No Validate button exists | Playwright |
| REQ-04 Headers panel, Page size, Cursor columns | Page size 2, `X-Cursor-Columns: created_at`, a variable `s`; Run | Request carries `X-Page-Size: 2`, `X-Cursor-Columns: created_at` and the variables | Component test |
| REQ-04 Real run, Results, Next page | Run the example query with Dry run off, then Next page twice | No `X-Dry-Run` header; three pages; no duplicate ids; Next page sends `after` = the last `endCursor` | Playwright |
| REQ-04 Errors | Run a query with an unknown column at line 2 | Errors panel shows `unknown-column`, the message and line 2 | Playwright |
| REQ-04 BFF route | Network log of the runs above | Every request goes to `/proxy/rdbms-graphql/` | Playwright |
| INV-24 | Playground page source | Components come from `@beehexa/shadcn-vue`; the beehexa.design rules check passes | CI lint check |

Verify: Open the playground: Dry run is off and the run bar shows the connection and environment badge; a real run pages three times without duplicates and with no warning or dialog; with Dry run on, Run shows SQL without values and no target call.

## References

- parent — [epic-gw-r5-query](../epic-gw-r5-query.md), section Requirements
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground), sections Playground, BFF configuration, beehexa.design mapping (strict)
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12), sections Headers, Dry run
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#inputs), section Inputs
- story — [R6 story 4: Run mutations and OData writes from the playground](../../epic-gw-r6-mutations/tickets/story-run-mutations-and-odata-writes-from-the-playground.md) (extends this page)
- story — [story 6: OData mode in the playground](story-odata-playground.md) (reuses the page-size field, the headers panel and the production style)

## Notes

- Decision: 2026-12-12 (Decision D). No validate endpoint: dry run is `X-Dry-Run: true` on `/graphql`, the same use case as MCP `rdbms_validate_query`. The Dry run toggle is UI only (its default is set by Decision Y1 below).
- Decision: 2026-12-14 (Decision N3). Former S3 story 5; moved to R5 (query only).
- Decision: 2026-12-14 (Decision Y1, user; supersedes the default-checked Dry run, the unchecking warning and the production destructive style). The gateway is an automation library: Dry run is an opt-in toggle, off by default and never turned on by the console; the run bar shows the connection name and environment badge as display only, with no warning or dialog before a run ([08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground)).
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The page follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (source: 08, section Playground). The headers panel holds `X-Cursor-Columns`, the page size and the variables, and the run bar shows the environment badge; story 6 and R6 story 4 rely on both.
- Decision: 2026-12-14 (product owner). Cross-epic `after`: E01 1.2 (the planned Playground page in the shell), E02 2.4 (system mode for the badge), E04 4.3 (saved connections with an environment) and E05 5.2 (SDL and endpoint wiring).
- Assumption: the editor uses Monaco with `monaco-graphql` for SDL completion, as [08](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground) marks it.
- Risk: medium — a stray `X-Dry-Run` header, or a missing one, would show a preview as a real result or the reverse; the environment badge keeps the target visible.
