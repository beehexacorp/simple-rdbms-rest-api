---
id: 4
type: story
title: "Read and change system mode and settings"
parent: "epic-gw-r2-system-store"
covers: ["REQ-05", "REQ-06", "REQ-07", "REQ-08"]
okrs: ["OKR-2", "OKR-3"]
invariants: ["INV-5", "INV-22"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [1, "1.2"]
refined: true
hitl: false
risk: high
---

# Read and change system mode and settings

## Description

An operator switches the global system mode from the mode bar on every console page and lists, searches, filters and edits runtime settings on the Settings page. The shared list contract and the data-plane read-through cache that later slices reuse ship with this story.

## Requirements

- **REQ-05 — Default mode:** WHEN the store is first seeded, the gateway shall set `system.mode` to `sandbox`.
- **REQ-05 — Read mode:** WHEN a caller requests `GET /api/v1/system/mode`, the gateway shall return the mode, its change time, its caller kind and an `ETag`.
- **REQ-05 — Set mode:** WHEN `PUT /api/v1/system/mode` carries a matching `If-Match`, the gateway shall store the mode, `updated_at` and the caller kind.
- **REQ-05 — Invalid mode:** IF the requested mode is not `sandbox` or `production`, THEN the gateway shall return 400 `invalid-system-mode`.
- **REQ-05 — Missing If-Match:** IF `If-Match` is missing on a mode change, THEN the gateway shall return 428 `if-match-required`.
- **REQ-05 — Stale If-Match:** IF `If-Match` is stale on a mode change, THEN the gateway shall return 412 `precondition-failed`.
- **REQ-05 — Dedicated endpoint:** IF a caller sends `PUT /api/v1/system/settings/system.mode`, THEN the gateway shall return 404 `setting-not-found`.
- **REQ-05 — Mode bar:** The console mode bar shall replace the E01 placeholder and show `SANDBOX MODE` or `PRODUCTION MODE` with icon and text.
- **REQ-05 — No confirmation:** WHEN an operator switches the mode in either direction, the mode bar shall send the change at once without a dialog (Decision Y1).
- **REQ-05 — Send If-Match:** WHEN the mode bar sends a mode change, the console shall send the current `ETag` in `If-Match`.
- **REQ-05 — Reload prompt:** IF a mode change returns 412, THEN the mode bar shall show a reload prompt.
- **REQ-05 (OKR-3) — Mode read after write:** WHEN a mode change returns 200, the gateway shall return the new mode to the next cached mode read.
- **REQ-06 — List settings:** WHEN a caller lists `GET /api/v1/system/settings`, the gateway shall return each catalog key with value, type, default, description, `updatedAt` and `updatedBy`.
- **REQ-06 — Hide mode:** The gateway shall exclude `system.mode` from the settings list.
- **REQ-06 — List query:** WHEN a settings list request carries `q`, `filter`, `orderBy`, `first` or `after`, the gateway shall apply them per the list contract.
- **REQ-06 — Update setting:** WHEN `PUT /api/v1/system/settings/{key}` carries a matching `If-Match` and a valid value, the gateway shall store the value, `updated_at` and `updated_by`.
- **REQ-06 — Setting missing If-Match:** IF `If-Match` is missing on a setting update, THEN the gateway shall return 428 `if-match-required`.
- **REQ-06 — Setting stale If-Match:** IF `If-Match` is stale on a setting update, THEN the gateway shall return 412 `precondition-failed`.
- **REQ-06 — Unknown key:** IF the key is not in the settings catalog, THEN the gateway shall return 404 `setting-not-found`.
- **REQ-06 — Invalid value:** IF the value fails the key's catalog validator, THEN the gateway shall return a `ValidationProblem`.
- **REQ-06 — Settings page list:** The console Settings page shall list the catalog settings with search, filter and Load more.
- **REQ-06 — Settings page edit:** WHEN an operator saves a setting on the Settings page, the console shall check the value against its validator and send `If-Match`.
- **REQ-07 — Shared kernel:** The gateway shall implement the list query, filter validation, full-text normalization and list cursor once, in the shared kernel.
- **REQ-07 — Cursor purpose:** The gateway shall sign each list cursor with the Data Protection purpose `rdbms.list-cursor.v1`.
- **REQ-07 — Page size:** IF a list request sets `first` above 1,000, THEN the gateway shall return 400 `page-size-exceeded` without clamping.
- **REQ-07 — Invalid filter:** IF a list filter breaks the field, operator, depth or leaf rules of the list contract, THEN the gateway shall return 400 `filter-invalid`.
- **REQ-07 — Invalid order:** IF `orderBy` names a field that is not sortable, THEN the gateway shall return 400 `orderby-invalid`.
- **REQ-07 — Tampered cursor:** IF a list cursor is tampered or bound to another query, THEN the gateway shall return 400 `cursor-invalid`.
- **REQ-07 — Expired cursor:** IF a list cursor is older than 24 h, THEN the gateway shall return 400 `cursor-expired`.
- **REQ-07 (OKR-2) — List paging measurement:** WHEN a contract test pages 1,003 rows with duplicate sort keys, the list kernel shall return each id exactly once.
- **REQ-08 — Read-through:** WHILE the store is up, WHEN a data-plane read misses the cache, the gateway shall read the store and fill the entry.
- **REQ-08 — Mode entry:** The gateway shall keep the system mode and its `row_version` as a read-through cache entry.
- **REQ-08 — Invalidate on change:** WHEN a mode change commits, the gateway shall invalidate the system mode entry before it answers.
- **REQ-08 — Served from cache:** IF the store is down and the requested entry is cached, THEN the data plane shall serve the cached entry.
- **REQ-08 — Uncached entry:** IF the store is down and the requested entry is not cached, THEN the data plane shall return 503 `store-unavailable` for that request only.
- **REQ-08 — Restart:** WHEN the gateway starts, the gateway shall start with an empty read-through cache.

## Invariants & Boundaries

- Binding invariants: INV-5 (page size), INV-22 (store outage)
- Must not change: the store, key ring and store switch of stories 1–3; the app frame of E01.
- Out of scope: the connection, current-snapshot and MCP-key cache entries (E04, E05, E08 add them); the MCP execution rule that reads the mode (E08 story 3); a change history of the mode (Audit, deferred).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-05 default mode, read mode | Fresh store, `GET /api/v1/system/mode` | `sandbox` with `ETag` | API test |
| REQ-05 set mode | `PUT` mode `production` with the current ETag from the console caller | 200; `GET` shows `production`, `changedAt` set, `changedBy = console`, a new `ETag` | API test |
| REQ-05 invalid mode | `PUT` mode `staging` | 400 `invalid-system-mode` | API test |
| REQ-05 missing If-Match, stale If-Match | `PUT` without `If-Match`; with an old ETag | 428 `if-match-required`; 412 `precondition-failed` | API test |
| REQ-05 dedicated endpoint | `PUT /api/v1/system/settings/system.mode` | 404 `setting-not-found` | API test |
| REQ-05 mode bar, no confirmation, send If-Match | Switch to production in the mode bar; then back to sandbox | No dialog and no typed text; one PUT each, carrying `If-Match`; the badge shows `PRODUCTION MODE`, then `SANDBOX MODE`, with icon and text | Playwright |
| REQ-05 reload prompt | Stub gateway returns 412 to the PUT | Mode bar shows a reload prompt | Playwright |
| REQ-05 (OKR-3) mode read after write | Fresh store, read the mode through the cache, `PUT production`, read again | First read `sandbox`; next cached read `production` | Integration test |
| REQ-06 list settings, hide mode | `GET /api/v1/system/settings` | `defaults.maxPageSize` and `defaults.timeoutSeconds` with value, type, default, description, `updatedAt`, `updatedBy`; no `system.mode` | API test |
| REQ-06 list query | `q=page` and filter `key startsWith defaults.` | Only matching settings, ordered by key | API test |
| REQ-06 update setting | `PUT defaults.maxPageSize` = 200 with the current ETag | 200; value, `updatedAt` and `updatedBy` stored | API test |
| REQ-06 setting missing If-Match, stale If-Match | `PUT defaults.maxPageSize` without `If-Match`; with an old ETag | 428 `if-match-required`; 412 `precondition-failed` | API test |
| REQ-06 unknown key, invalid value | `PUT defaults.unknown`; `PUT defaults.maxPageSize` = 1001 | 404 `setting-not-found`; 400 `ValidationProblem` | API test |
| REQ-06 settings page | Settings page: search, filter, Load more; edit `defaults.maxPageSize` to 1001, then 200 | List filters; inline error for 1001; 200 saved with `If-Match`; `system.mode` absent | Playwright |
| REQ-07 shared kernel, cursor purpose | 3 pages of 2 over 5 rows | No duplicate or gap; last page `hasNextPage=false`; a cursor fails to verify under another purpose | Unit + API test |
| REQ-07 page size, INV-5 | `first=1001` | 400 `page-size-exceeded`; no page returned | API test |
| REQ-07 invalid filter, invalid order | Unknown filter field; `orderBy=value:asc` (not sortable) | 400 `filter-invalid`; 400 `orderby-invalid` | API test |
| REQ-07 tampered cursor, expired cursor | Edited cursor; cursor issued 25 h ago (fake clock) | 400 `cursor-invalid`; 400 `cursor-expired` | API test |
| REQ-07 (OKR-2) | Contract test: 1,003 rows of a test entity with duplicate sort keys, paged with `first=100` | Each id returned exactly once; 11 pages | Contract test (SQLite in a temp dir) |
| REQ-08 read-through, mode entry | Store up; two mode reads | First read hits the store and fills the entry; second read is served from the entry | Integration test (store call counter) |
| REQ-08 invalidate on change | `PUT` mode, then read | The read after the 200 returns the new mode | Integration test |
| REQ-08 served from cache, INV-22 | Mode cached, then the store stub fails | The mode read is served from the cache | Integration test (failing store stub) |
| REQ-08 uncached entry, INV-22 | Store stub fails before any mode read | That request returns 503 `store-unavailable`; other requests are unaffected | Integration test (failing store stub) |
| REQ-08 restart | Restart the gateway while the store stub fails | The first mode read returns 503 `store-unavailable` | Integration test |

Verify: In the console, switch the mode bar to production with one click and no confirmation (a stale ETag shows a reload prompt), then edit a setting on the Settings page; the settings API lists settings with q and filter across two cursor pages with no duplicates, and the cache contract test shows a cached mode served and an uncached read answered 503 store-unavailable while the store is down.

## References

- parent — [epic-gw-r2-system-store.md](../epic-gw-r2-system-store.md), section Requirements
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l), sections Settings key catalog, Data-plane read cache, System mode
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#request), sections Request, Advanced filter, Searchable and filterable fields, Full-text implementation, Cursor, Errors, Console behavior
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#system-mode-switch), sections Pages (Settings), System mode switch
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), sections Control plane (GetSystemMode, SetSystemMode, ListSettings, UpdateSetting), Error-code registry
- related — [E01 story 2](../../epic-gw-r1-console-shell/tickets/story-navigate-every-planned-page-under-system-mode-bar.md) (mode bar placeholder and Settings route this story replaces)
- related — [E08 story 3](../../epic-gw-r7-mcp-and-remaining/tickets/story-mcp-execute-under-system-mode.md) (MCP refusal tests that read the mode through this cache)

## Notes

- Decision: 2026-12-14 (Decision N3). Former S0 story 4 plus the mode switch and Settings page from former S0 story 6.
- Decision: 2026-12-14 (Decision Y1, user; supersedes the typed `PRODUCTION` confirmation). The gateway is an automation library: the mode bar switches the mode in either direction with no confirmation dialog and no typed text; the mode badge is display only ([08 System mode switch](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#system-mode-switch)).
- Decision: 2026-12-14 (source: design 00 Data-plane read cache; spine Decision L item 6; validation report R2). This story owns the INV-22 read-through cache kernel with the system mode entry; E04 adds the connection entry, E05 the current snapshot entry and E08 the MCP key entry, each with its own invalidation. The invalidators that call this kernel: E04 story 5 (replace, delete) and E04 story 3 (environment, policy) for the connection entry; E05 story 3 (new current snapshot) and E05 story 4 (annotation writes) for the current snapshot entry; E08 story 1 (revoke) for the MCP key entry.
- Decision: 2026-12-14 (source: design 11 Full-text implementation per store provider). Full-text uses SQLite FTS5, PostgreSQL `tsvector` and `LIKE` over `search_text` on SQL Server.
- Decision: 2026-12-14 (user, UX basis). Screens and states come from 08 and beehexa.design (INV-24); no `DESIGN.md` or `EXPERIENCE.md`.
- Risk: high — a stale or wrong system mode would let agents execute on production connections (OKR-3), and every later list and cache reuses this kernel.
- Extra check: run 100 alternating mode changes and cached reads in parallel and confirm no read after a 200 returns an older mode.
