---
id: 8
type: story
title: "Developers preview a GraphQL read's PostgreSQL SQL in the playground"
parent: epic-gw-u5-preview-postgresql-sql
covers: ["E05-REQ-11"]
okrs: []
invariants: ["INV-15", "INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: ["17.2", 6, 7]
refined: true
hitl: false
risk: medium
---

# Developers preview a GraphQL read's PostgreSQL SQL in the playground

## Description

A developer picks a PostgreSQL connection on the console Playground page, writes a GraphQL query with completion from its SDL, turns on the opt-in Dry run toggle (off by default) and sees the compiled PostgreSQL SQL, its parameter table and warnings, or the validator's error code, with no database call. Real runs and paging arrive in story 22.6, and story 21.9 adds the OData tab.

## Requirements

- **E05-REQ-11 — Connection picker:** The playground shall offer a picker of the saved connections.
- **E05-REQ-11 — Connection label:** WHEN a connection is selected, the run bar shall show that connection's name and dialect.
- **E05-REQ-11 — Label never blocks:** The connection label shall never block or delay a run.
- **E05-REQ-11 — Completion:** WHEN a connection is selected, the playground shall load that connection's SDL into the editor for completion.
- **E05-REQ-11 — Headers panel:** The playground shall offer a headers panel with an `X-Cursor-Columns` field, a page-size field and a GraphQL variables editor.
- **E05-REQ-11 — Page size:** WHEN the page-size field holds a number, the playground shall send it as `X-Page-Size` on the GraphQL tab.
- **E05-REQ-11 — Cursor columns:** WHEN the `X-Cursor-Columns` field is filled, the playground shall send it as the `X-Cursor-Columns` header.
- **E05-REQ-11 — Dry run default:** WHEN the page opens or the connection changes, the playground shall show the "Dry run" toggle off.
- **E05-REQ-11 — Dry run kept:** The playground shall never turn Dry run on by itself.
- **E05-REQ-11 — Dry run request:** WHILE Dry run is on, the playground shall send Run with `X-Dry-Run: true`.
- **E05-REQ-11 — SQL preview:** WHEN a dry-run response arrives, the playground shall show the SQL, a parameter table of name, type and native type, and the warnings.
- **E05-REQ-11 — No values:** The SQL preview shall show no parameter value.
- **E05-REQ-11 — No warning or dialog:** The playground shall show no warning, alert or dialog before a run (Decision Y1).
- **E05-REQ-11 — No validate button:** The playground shall offer no separate Validate button.
- **E05-REQ-11 — Errors:** WHEN the gateway answers a GraphQL error, the playground shall show its code, message and line in the errors panel.
- **E05-REQ-11 — BFF route:** The playground shall call the gateway only through the BFF route `/proxy/rdbms-graphql/`.

## Invariants & Boundaries

- Binding invariants: INV-15 (dry run), INV-19 (no secret exposure), INV-24 (console design).
- Must not change: the API's neutral dry-run contract; the Dry run toggle and the connection label exist in the UI only ([03 dry run](../../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12)).
- Out of scope: real runs, the results table and Next page (story 22.6); mutations, OData writes and the mutation dry run (story 23.6); the OData tab (story 21.9); the environment and system-mode badges (roadmap, Decision Z2).

## Verification

Fixture: component tests with a stubbed `fetch`; browser tests with Playwright against the console and BFF in front of a gateway test host whose registry holds the PostgreSQL pack with a mocked Npgsql driver and a driver spy, and two analyzed PostgreSQL connections: `sales-pg` (server 19.0, the core fixture `sales-snapshot.json` as its current snapshot, policy `maxPageSize` 50, `allowCount` false) and `crm-pg`. No database is involved. The expected SQL is the story 21.7 golden for the same request.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E05-REQ-11 Connection picker, Connection label, Label never blocks | Open the playground, pick `sales-pg`, then `crm-pg` | Both saved connections listed; the run bar shows `sales-pg` with the dialect `PostgreSQL`, then `crm-pg` with `PostgreSQL`; no environment or system-mode badge exists | Playwright |
| E05-REQ-11 Completion | Type `ord` in the editor on `sales-pg` | Completion offers `orders` from the connection SDL | Playwright |
| E05-REQ-11 Dry run default, Dry run kept | Open the playground; turn Dry run on; change the connection; turn it on again and run a query | Dry run off on open; off again after the connection change; still on after the run | Playwright |
| E05-REQ-11 Dry run request, SQL preview, Page size, Cursor columns; INV-15 | On `sales-pg`, Dry run on, page size 2, `X-Cursor-Columns: created_at,id`, variable `s = ["open","hold"]`; Run the 03 read example | Request carries `X-Dry-Run: true`, `X-Page-Size: 2`, `X-Cursor-Columns: created_at,id` and the variables; the preview shows `SELECT "id", "status", "total", "created_at" FROM "sales"."orders" WHERE ("status" IN (@p0, @p1) AND ("total" > @p2 OR "customer_id" IS NULL)) ORDER BY "created_at", "id" LIMIT 3` and the rows `@p0 \| String \| varchar(20)`, `@p1 \| String \| varchar(20)`, `@p2 \| Decimal \| decimal(12,2)`; the driver spy records zero calls | Playwright + API spy |
| E05-REQ-11 SQL preview (warnings) | On `sales-pg`, Dry run on, Run `{ orders(orderBy: [{shipped_at: ASC}, {id: ASC}]) { edges { node { id } } } }` | The preview shows the SQL ending `ORDER BY "shipped_at" NULLS LAST, "id" LIMIT 51` and the warning `shipped_at is nullable; NULLs sort last` | Playwright |
| E05-REQ-11 No values; INV-19 | The preview of the 03 read example | `open`, `hold` and `100` appear in the editor and variables only, never in the preview | Component test |
| E05-REQ-11 Errors | On `sales-pg`, Dry run on: a query with an unknown column at line 2; then `{ orders(first: 1001) { edges { node { id } } } }` | Errors panel shows `unknown-column`, the message and line 2; then `page-size-exceeded` with its message; no SQL preview | Playwright |
| E05-REQ-11 No warning or dialog | Turn Dry run on and off, change the connection and Run on `crm-pg` | No warning, alert or dialog appears; each Run sends exactly one request | Component test |
| E05-REQ-11 No validate button | Inspect the toolbar | No Validate button exists | Playwright |
| E05-REQ-11 BFF route | Network log of the runs above | Every request goes to `/proxy/rdbms-graphql/` | Playwright |
| INV-24 | Playground page source | Components come from `@beehexa/shadcn-vue`; the beehexa.design rules check passes | CI lint check |

Verify: Open the playground on `sales-pg`: Dry run is off and the run bar shows `sales-pg` and the dialect `PostgreSQL`; turn Dry run on and Run the 03 read example to see the exact PostgreSQL SQL, the parameter table and no values, with zero driver calls; `orders(first: 1001)` shows `page-size-exceeded` in the errors panel.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/epic-gw-u5-preview-postgresql-sql.md
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground), sections Playground, BFF configuration, beehexa.design mapping (strict)
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12), sections Headers, Schema projection and data-plane wiring contracts (`DryRunPreview`), Dry run
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#inputs), section Inputs
- story — [story 21.6](story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (SDL and `/graphql` dry run); [story 21.7](story-read-sql-postgresql.md) (PostgreSQL read goldens)
- story — [story 21.9: Developers preview an OData read's PostgreSQL SQL in the playground](story-developers-preview-an-odata-reads-postgresql-sql-in-the-playground.md) (reuses the Dry run toggle, the connection label, the page-size field and the headers panel)
- story — [story 22.6: Developers run reads and page rows in the playground](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-developers-run-reads-and-page-rows-in-the-playground.md) (real runs and Next page)
- story — [story 23.6: Run mutations and OData writes from the playground](../../epic-gw-u7-write-postgresql-rows/tickets/story-run-mutations-and-odata-writes-from-the-playground.md) (extends this page with writes)

## Notes

- Decision: 2026-12-14 (Decision Z4; [spine Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), U5 and U6). Split of old GraphQL playground (old E06 story 4): this story keeps the dry-run part. The `Real run`, `Results` and `Next page` lines and the real-run paging row moved to [story 22.6](../../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-developers-run-reads-and-page-rows-in-the-playground.md).
- Decision: 2026-12-14 (Decision Z2). The environment badge and the system-mode badge are roadmap with MCP: the run bar shows the connection name and dialect only ([08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground)); the former `Badges`, `Environment badge` and `Badge never blocks` lines became `Connection label` and `Label never blocks`, and the `after` on the system mode (old 2.4) and the connection environment (old 4.3) is gone.
- Decision: 2026-12-14 (Decision Z4). Visible on its own, and the console acceptance of stories 21.1, 21.2, 21.4, 21.5 and 21.7: their console rows run in this story's Playwright suite on `sales-pg` (`page-size-exceeded`; the 03 example SQL and `one-root-field-only`; the nullable-order preview; zero driver calls with no values; the exact golden R2 SQL).
- Decision: 2026-12-12 (Decision D). No validate endpoint: dry run is `X-Dry-Run: true` on `/graphql`. The Dry run toggle is UI only (its default is set by Decision Y1 below).
- Decision: 2026-12-14 (Decision Y1, user; supersedes the default-checked Dry run, the unchecking warning and the production destructive style). The gateway is an automation library: Dry run is an opt-in toggle, off by default and never turned on by the console; the run bar label is display only, with no warning or dialog before a run.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The page follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (source: 08, section Playground). The headers panel holds `X-Cursor-Columns`, the page size and the variables; stories 21.9, 22.6 and 23.6 rely on them.
- Waits on "17.2" (the planned Playground page in the console shell), 6 (story 21.6: SDL and the `/graphql` dry run) and 7 (story 21.7: the PostgreSQL Read part and its goldens).
- Assumption: the editor uses Monaco with `monaco-graphql` for SDL completion, as [08](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground) marks it.
- Assumption: until story 22.3 ships execution, Run with Dry run off shows the gateway's 501 `dialect-read-not-available` in the errors panel (story 21.6 Assumption); not an acceptance case.
- Decision: 2026-12-14 (architect r16; source: [13a cursor port](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#keyset-order-values-cursor-port-and-translation-context)). Before story 22.4 ships the signed cursor codec, a U5 dry run with `after` answers 400 `cursor-invalid` (story 21.6, AC2-25), the existing registry code for a token whose signature cannot verify; no U5 endpoint issues a cursor. This story's console checks still send no `after`; the playground's **Next page** arrives with story 22.6.
- Risk: medium — a stray `X-Dry-Run` header, or a missing one, would show a preview as a real result or the reverse; the connection label keeps the target visible.
