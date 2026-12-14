---
id: 4
type: story
title: "Install the MCP server from the console"
parent: "epic-gw-mcp-agent-access"
covers: ["REQ-04"]
okrs: []
invariants: ["INV-19", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/07-mcp.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md"]
after: [1]
refined: true
hitl: false
risk: medium
---

# Install the MCP server from the console

## Description

An operator opens the console MCP page, issues and revokes keys, and copies the install recipe of the agent client in use with the key filled in. The page also shows the system mode, so the operator knows where agents can execute.

## Requirements

- **REQ-04 — MCP info:** WHEN the console requests `/api/v1/system/mcp-info`, the gateway shall return the MCP URL, server name, key header, key format and system mode.
- **REQ-04 — Public URL:** WHEN `RDBMS_PUBLIC_URL` holds a valid URL, the gateway shall build the MCP URL from it with `mcpUrlSource` `env`.
- **REQ-04 — Request host:** IF `RDBMS_PUBLIC_URL` is unset or invalid, THEN the gateway shall build the MCP URL from the request scheme and host.
- **REQ-04 — Invalid URL warning:** IF `RDBMS_PUBLIC_URL` is invalid, THEN the gateway shall log a warning at startup.
- **REQ-04 — Key list:** WHEN an operator opens the MCP page, the console shall list the keys with name, prefix, created, last used, allowlist count and revoked state.
- **REQ-04 — Revoke confirm:** WHEN an operator chooses Revoke, the console shall ask for a confirmation that names the key before it sends the revoke.
- **REQ-04 — Issue:** WHEN the gateway issues a key from the New key sheet, the console shall show the key once with Copy and the shown-once notice.
- **REQ-04 — Name required:** IF the New key name is empty, THEN the console shall show "Name is required" without sending a request.
- **REQ-04 — Server errors:** IF the gateway answers a `ValidationProblem`, THEN the console shall show its field errors with the sheet still open.
- **REQ-04 — Recipes:** WHEN the gateway issues a key, the console shall fill the key and the MCP URL into each recipe.
- **REQ-04 — Recipe tabs:** The console shall show the recipe tabs in the 07 order and mark the four web clients "Needs SSO — coming later".
- **REQ-04 — Shown once (INV-19):** The console shall keep the issued key only in page memory, never in browser storage, the URL, the query cache or logs.
- **REQ-04 — Reload:** WHEN the operator reloads or leaves the page, the console shall show the recipes with `<your-key>`.
- **REQ-04 — Server name:** IF the operator enters an invalid server name, THEN the console shall show an inline error and keep the last valid name in the recipes.
- **REQ-04 — Mode:** WHEN the MCP page opens, the console shall show the system mode badge with the execution sentence of 07.
- **REQ-04 — Design (INV-24):** The console shall build the MCP page from beehexa.design components and tokens in the dashboard-v2 FSD layout.

`McpInfoDto`, the recipe contract and the snippets are in [07 MCP info and recipes](../../../../arch-data-gateway/detail-design/07-mcp.md#mcp-info-and-recipes-r7-story-4); screens and states are in [08 MCP install](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#mcp-install).

## Invariants & Boundaries

- Binding invariants: INV-19 (no secret exposure), INV-24 (console design)
- Must not change: dashboard-v2 (its recipe pattern is copied, not imported); the key API of story 1.
- Out of scope: OAuth or SSO recipes for the web clients; testing a key from the page.

## Verification

API cases run against the gateway test host; component cases run with Vitest and a stubbed `fetch`; browser cases run with Playwright against the console and the BFF in front of a gateway test host with `RDBMS_PUBLIC_URL=https://rdbms.example.internal`. No database is involved.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC4-1 (MCP info, Public URL) | `RDBMS_PUBLIC_URL=https://rdbms.example.internal`; `GET /api/v1/system/mcp-info` | `{ mcpUrl: "https://rdbms.example.internal/mcp", mcpUrlSource: "env", serverName: "beehexa-rdbms", authHeader: "X-Mcp-Api-Key", keyFormat: "rk_<id>_<secret>", systemMode: "sandbox" }` | API test |
| AC4-2 (Request host, Invalid URL warning) | Variable unset; then set to `not a url`; request to `http://gw.test` each time | `mcpUrl: "http://gw.test/mcp"`, `mcpUrlSource: "request"` both times; the second start logs a warning | API test |
| AC4-3 (Issue, Recipes) | Open `/mcp`, **New key** "Claude laptop", Claude Code tab, **Copy** | The key field and the Claude Code snippet hold the issued key; the clipboard holds `claude mcp add --transport http beehexa-rdbms https://rdbms.example.internal/mcp --header "X-Mcp-Api-Key: rk_…"` | Playwright |
| AC4-4 (Shown once, Reload; INV-19) | After AC4-3, reload; inspect local storage, session storage, the URL and the query cache | Recipes show `<your-key>`; the key is in none of them; local storage holds only the server name | Playwright |
| AC4-5 (Recipe tabs, Recipes) | Recipe builder with server `beehexa-rdbms`, URL `https://h/mcp`, key `rk_K_S` | Seven recipes in tab order; the Claude Code, Codex (both variants) and Other snippets equal the 07 table byte for byte; the four web clients have `needsSso: true` and no snippet | Vitest |
| AC4-6 (Recipes, Request host) | MCP info with `mcpUrlSource: "request"` and `mcpUrl: "http://gw.test/mcp"` | Recipes use `http://gw.test/mcp` | Vitest |
| AC4-7 (Server name) | Server name `erp_prod-1`; then `bad name!` | Snippets use `erp_prod-1`; the second shows an inline error and the snippets keep `erp_prod-1` | Vitest |
| AC4-8 (Key list, Revoke confirm) | Keys `a` and `b` listed; **Revoke** on `b`, confirm | The confirm text names `b`; `DELETE /proxy/rdbms/v1/system/mcp-keys/<b>` is sent; the row shows `Revoked` | Playwright |
| AC4-9 (Name required, Server errors) | **New key** with an empty name; then the gateway answers a `ValidationProblem` for an unknown connection | Inline "Name is required" and no request; then the field error from the problem with the sheet still open | Vitest |
| AC4-10 (Mode) | System mode `production`; open the page | Badge `Production` and "Agents can execute on sandbox and production connections" | Vitest |
| AC4-11 (Design; INV-24) | MCP page source and rendering | Only `@beehexa/shadcn-vue` components and beehexa.design tokens; FSD layers as in 09; steiger reports no violation | Steiger lint and design review against 08 |

Verify: In the console, the MCP page issues a key and shows the Claude Code recipe with it; reloading the page no longer shows the key.

## References

- parent — [epic-gw-r7-mcp-and-remaining](../epic-gw-mcp-agent-access.md), section Requirements
- design — [07-mcp.md](../../../../arch-data-gateway/detail-design/07-mcp.md#install-page), sections Install page and MCP info and recipes
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#mcp-install), section MCP install
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#bootstrap-configuration), `RDBMS_PUBLIC_URL`
- story — [Issue and revoke MCP API keys](story-issue-and-revoke-mcp-keys.md)

## Notes

- Decision: 2026-12-14 (Decision N3). Former S5 story 4.
- Decision: 2026-12-14 (source: 00 Bootstrap configuration, `RDBMS_PUBLIC_URL` row; 07 Install page, URL row). An unset or invalid `RDBMS_PUBLIC_URL` falls back to the request scheme and host; the former null `mcpUrl`, its notice and the editable URL field are dropped because the design is canonical.
- Decision: 2026-12-14 (source: 08 Pages, row R7 MCP install). The key-management screen (key list, New key sheet, Revoke: AC4-8, AC4-9) stays in this story, because it lives on the MCP install page that this story builds; story 1 is accepted through the API.
- Decision: 2026-12-14 (UX basis, initiative Notes). The page follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from 08; no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (sequencing). Prerequisites: story 1 (key API), "1.2" (console shell and the `/mcp` navigation entry), "2.4" (system mode for the header badge).
- Assumption: the "Other" recipe uses the common `mcpServers` JSON shape with `type: "http"` and `headers`; 07 marks per-client recipes as an assumption to check per client.
- Risk: medium — a fault keeps the key in the browser or gives agents a wrong install command.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
