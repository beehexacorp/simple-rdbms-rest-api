---
id: 4
type: story
title: "Operators read and change runtime settings"
parent: epic-gw-u2-system-store-and-settings
covers: ["E02-REQ-05", "E02-REQ-06", "E02-REQ-07"]
okrs: ["OKR-2"]
invariants: ["INV-5", "INV-22"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/09-structure-fsd-ddd.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [1, "17.2"]
refined: true
hitl: false
risk: high
---

# Operators read and change runtime settings

## Description

An operator lists, searches, filters and edits runtime settings on the Settings page. The shared list contract and the data-plane read-through cache that later slices reuse ship with this story.

## Requirements

- **E02-REQ-05 — List settings:** WHEN a caller lists `GET /api/v1/system/settings`, the gateway shall return each catalog key with value, type, default, description, `updatedAt` and `updatedBy`.
- **E02-REQ-05 — List query:** WHEN a settings list request carries `q`, `filter`, `orderBy`, `first` or `after`, the gateway shall apply them per the list contract.
- **E02-REQ-05 — Update setting:** WHEN `PUT /api/v1/system/settings/{key}` carries a matching `If-Match` and a valid value, the gateway shall store the value, `updated_at` and `updated_by`.
- **E02-REQ-05 — Setting missing If-Match:** IF `If-Match` is missing on a setting update, THEN the gateway shall return 428 `if-match-required`.
- **E02-REQ-05 — Setting stale If-Match:** IF `If-Match` is stale on a setting update, THEN the gateway shall return 412 `precondition-failed`.
- **E02-REQ-05 — Unknown key:** IF the key is not in the settings catalog, THEN the gateway shall return 404 `setting-not-found`.
- **E02-REQ-05 — Invalid value:** IF the value fails the key's catalog validator, THEN the gateway shall return a `ValidationProblem`.
- **E02-REQ-05 — Settings page list:** The console Settings page shall list the catalog settings with search, filter and Load more.
- **E02-REQ-05 — Settings page edit:** WHEN an operator saves a setting on the Settings page, the console shall check the value against its validator and send `If-Match`.
- **E02-REQ-06 — Shared kernel:** The gateway shall implement the list query, filter validation, full-text normalization and list cursor once, in the shared kernel.
- **E02-REQ-06 — Cursor purpose:** The gateway shall sign each list cursor with the Data Protection purpose `rdbms.list-cursor.v1`.
- **E02-REQ-06 — Page size:** IF a list request sets `first` above 1,000, THEN the gateway shall return 400 `page-size-exceeded` without clamping.
- **E02-REQ-06 — Invalid filter:** IF a list filter breaks the field, operator, depth or leaf rules of the list contract, THEN the gateway shall return 400 `filter-invalid`.
- **E02-REQ-06 — Invalid order:** IF `orderBy` names a field that is not sortable, THEN the gateway shall return 400 `orderby-invalid`.
- **E02-REQ-06 — Tampered cursor:** IF a list cursor is tampered or bound to another query, THEN the gateway shall return 400 `cursor-invalid`.
- **E02-REQ-06 — Expired cursor:** IF a list cursor is older than 24 h, THEN the gateway shall return 400 `cursor-expired`.
- **E02-REQ-06 (OKR-2) — List paging measurement:** WHEN a contract test pages 1,003 rows with duplicate sort keys, the list kernel shall return each id exactly once.
- **E02-REQ-07 — Read-through:** WHILE the store is up, WHEN a data-plane read misses the cache, the gateway shall read the store and fill the entry.
- **E02-REQ-07 — Invalidate on write:** WHEN a write to a cached entity commits, the gateway shall invalidate that entity's cache entry before it answers.
- **E02-REQ-07 — Served from cache:** IF the store is down and the requested entry is cached, THEN the data plane shall serve the cached entry.
- **E02-REQ-07 — Uncached entry:** IF the store is down and the requested entry is not cached, THEN the data plane shall return 503 `store-unavailable` for that request only.
- **E02-REQ-07 — Restart:** WHEN the gateway starts, the gateway shall start with an empty read-through cache.

## Invariants & Boundaries

- Binding invariants: INV-5 (page size), INV-22 (store outage)
- Must not change: the store, key ring and store switch of stories 18.1–18.3; the app frame of U1.
- Out of scope: the connection cache entry (U3) and the current-snapshot cache entry (U4), each added by its owning slice; a change history of settings (Audit, deferred).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E02-REQ-05 list settings | `GET /api/v1/system/settings` | `defaults.maxPageSize` and `defaults.timeoutSeconds` with value, type, default, description, `updatedAt`, `updatedBy` | API test |
| E02-REQ-05 list query | `q=page` and filter `key startsWith defaults.` | Only matching settings, ordered by key | API test |
| E02-REQ-05 update setting | `PUT defaults.maxPageSize` = 200 with the current ETag | 200; value, `updatedAt` and `updatedBy` stored | API test |
| E02-REQ-05 setting missing If-Match, stale If-Match | `PUT defaults.maxPageSize` without `If-Match`; with an old ETag | 428 `if-match-required`; 412 `precondition-failed` | API test |
| E02-REQ-05 unknown key, invalid value | `PUT defaults.unknown`; `PUT defaults.maxPageSize` = 1001 | 404 `setting-not-found`; 400 `ValidationProblem` | API test |
| E02-REQ-05 settings page | Settings page: search, filter, Load more; edit `defaults.maxPageSize` to 1001, then 200 | List filters; inline error for 1001; 200 saved with `If-Match` | Playwright |
| E02-REQ-06 shared kernel, cursor purpose | 3 pages of 2 over 5 rows | No duplicate or gap; last page `hasNextPage=false`; a cursor fails to verify under another purpose | Unit + API test |
| E02-REQ-06 page size, INV-5 | `first=1001` | 400 `page-size-exceeded`; no page returned | API test |
| E02-REQ-06 invalid filter, invalid order | Unknown filter field; `orderBy=value:asc` (not sortable) | 400 `filter-invalid`; 400 `orderby-invalid` | API test |
| E02-REQ-06 tampered cursor, expired cursor | Edited cursor; cursor issued 25 h ago (fake clock) | 400 `cursor-invalid`; 400 `cursor-expired` | API test |
| E02-REQ-06 (OKR-2) | Contract test: 1,003 rows of a test entity with duplicate sort keys, paged with `first=100` | Each id returned exactly once; 11 pages | Contract test (SQLite in a temp dir) |
| E02-REQ-07 read-through | Store up; a test cache entry over a test table; two reads | First read hits the store and fills the entry; second read is served from the entry | Integration test (store call counter) |
| E02-REQ-07 invalidate on write | Update the test row through its write path, then read | The read after the 200 returns the new value | Integration test |
| E02-REQ-07 served from cache, INV-22 | Test entry cached, then the store stub fails | The read is served from the cache | Integration test (failing store stub) |
| E02-REQ-07 uncached entry, INV-22 | Store stub fails before any read of a second test entry | That request returns 503 `store-unavailable`; other requests are unaffected | Integration test (failing store stub) |
| E02-REQ-07 restart | Restart the gateway while the store stub fails | The first read of the test entry returns 503 `store-unavailable` | Integration test |

Verify: In the console, search and filter the Settings page and edit `defaults.maxPageSize`: 1001 shows an inline error and 200 is saved; the settings API pages settings with q and filter across two cursor pages with no duplicates, and the cache contract test serves a cached entry and answers an uncached read with 503 store-unavailable while the store is down.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u2-system-store-and-settings/epic-gw-u2-system-store-and-settings.md
- design — [00-system-store-and-bootstrap.md](../../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l), sections Settings key catalog, Data-plane read cache
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#request), sections Request, Advanced filter, Searchable and filterable fields, Full-text implementation, Cursor, Errors, Console behavior
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#pages), section Pages (Settings)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#control-plane-route-group-apiv1), sections Control plane (ListSettings, UpdateSetting), Error-code registry
- related — [story 17.2](../../epic-gw-u1-console-shell-and-health/tickets/story-navigate-every-planned-page-of-the-console.md) (Settings route and empty state this story fills)

## Notes

- Decision: 2026-12-14 (Decision N3). Former S0 story 4 plus the Settings page from former S0 story 6.
- Decision: 2026-12-14 (Decisions Z2 and Z5, user). Retitled from "Read and change system mode and settings". The system mode API, the mode bar, the default mode seed, the mode read-after-write measurement and the mode and MCP key cache entries are on the Product Roadmap with MCP agent access; the old requirement REQ-05 is dropped and the settings, list contract and cache requirements are E02-REQ-05, E02-REQ-06 and E02-REQ-07. The settings key catalog holds no `system.mode` in release 1.
- Decision: 2026-12-14 (source: design 00 Data-plane read cache; spine Decision L item 6; validation report R2). This story owns the INV-22 read-through cache kernel; its contract tests use a test entry. Later slices add their entries with their own invalidation: story 19.6 (replace, delete) and story 19.7 (policy) for the connection entry; story 20.1 (new current snapshot) and story 20.4 (annotation writes) for the current snapshot entry.
- Decision: 2026-12-14 (source: design 11 Full-text implementation per store provider). Full-text uses SQLite FTS5, PostgreSQL `tsvector` and `LIKE` over `search_text` on SQL Server.
- Decision: 2026-12-14 (user, UX basis). Screens and states come from 08 and beehexa.design (INV-24); no `DESIGN.md` or `EXPERIENCE.md`.
- Risk: high — every later list and cache reuses this kernel, so a wrong cursor rule or a stale cache entry spreads to every slice.
- Extra check: run 100 alternating writes and cached reads of the test entry in parallel and confirm no read after a 200 returns an older value.
