---
id: 4
type: story
title: "Developers find connections by search, filter and cursor pages"
parent: "epic-gw-r3-connections"
covers: ["REQ-06", "REQ-15"]
okrs: []
invariants: ["INV-5", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [2]
refined: true
hitl: false
risk: medium
---

# Developers find connections by search, filter and cursor pages

## Description

A developer finds a connection on the Connections page with the search box, the advanced filter builder and its chips, and loads further rows with **Load more**. Every page sequence returns each connection once.

## Requirements

- **REQ-06 — Full-text:** WHEN `q` is given, the gateway shall match name, tags, dialect and the redacted host and database, ignoring case and accents.
- **REQ-06 — Advanced filter:** WHEN `filter` is given, the gateway shall apply the AND/OR tree over the connection fields of the list contract.
- **REQ-06 — Invalid filter:** IF the filter has an unknown field, a disallowed operator or too many levels or leaves, THEN the gateway shall return 400 `filter-invalid`.
- **REQ-06 — Order:** WHEN `orderBy` is given, the gateway shall order the page by it, else by `name:asc`.
- **REQ-06 — Cursor page:** The gateway shall return `{ items, pageInfo }` and detect a next page by reading one extra row.
- **REQ-06 — Cursor binding:** IF a cursor is reused with another `q`, `filter` or `orderBy`, THEN the gateway shall return 400 `cursor-invalid`.
- **REQ-06 — Page size (INV-5):** IF `first` is above 1,000, THEN the gateway shall return 400 `page-size-exceeded`.
- **REQ-15 — Search box:** WHEN the developer types in the search box, the console shall restart the list from the first page with the new query key.
- **REQ-15 — Filter builder:** WHEN the developer applies the advanced filter, the console shall restart the list from the first page.
- **REQ-15 — Chips:** WHILE a filter is applied, the console shall show one chip per filter condition.
- **REQ-15 — Health chips:** The console shall offer filter chips by health `healthy`, `degraded`, `failing` and `unknown`.
- **REQ-15 — Load more:** WHEN `pageInfo.hasNextPage` is true, the console shall show **Load more**, which fetches the next page with `endCursor`.
- **REQ-15 — Design (INV-24):** The search box, filter builder and chips shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-5` (page size), `INV-24` (console design)
- Must not change: the shared list kernel of E02 story 4 (use `ListQuery` and `Page<T>`, do not fork them). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the E01 story 1 architecture test).
- Out of scope: writing the search text (stories 2 and 5, REQ-16).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-06 | `q=kho` over 'Kho hàng' and 'ERP'; `q=KHO HANG` | Only 'Kho hàng' each time | API test (SQLite FTS5); the PostgreSQL-store `tsvector` path is Real-DB claim R7-PGS-4 |
| REQ-06 | Filter `dialect in [fake]` AND (`environment eq sandbox` OR `tags contains erp`) | Exactly the expected ids | API test |
| REQ-06 | Filter `health eq failing` | Only failing connections | API test |
| REQ-06 | Filter on field `password`; filter `name gt 5` with a disallowed operator | 400 `filter-invalid` each | API test |
| REQ-06 | `orderBy=lastConnectedAt:desc` | Rows in that order; ties broken by id | API test |
| REQ-06, INV-5 | 25 rows, `first=10`; reuse a cursor with another `q`; `first=1001` | 3 pages with no duplicate or missing id; 400 `cursor-invalid`; 400 `page-size-exceeded` | API test |
| REQ-15 | Type `kho` in the search box | List restarts at page 1 with only 'Kho hàng' | Playwright |
| REQ-15 | Apply environment `sandbox` in the filter builder; then the `failing` health chip | Only sandbox rows with a chip shown; then only failing rows | Playwright |
| REQ-15 | 25 rows; press **Load more** twice | 25 distinct rows; **Load more** hidden on the last page | Playwright |
| INV-24 | Search box, filter builder and chips build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: Seed 25 connections; in the console, search `kho`, filter by environment and by health, and load all pages with **Load more**; each id appears once.

## References

- parent — [epic-gw-r3-connections](../epic-gw-r3-connections.md), section Requirements
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity), sections Request, Advanced filter, Cursor, Errors, Console behavior
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#list-search-filter-and-pagination)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connection-monitor-health), health filter chips
- story — [E02 story 4, list kernel](../../epic-gw-r2-system-store/tickets/story-manage-system-mode-and-settings.md)
- claim — [Real-DB claims list](../../epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md), R7-PGS-4

## Notes

- Decision: 2026-12-14 (Decision N3). Re-sliced into a vertical journey: `q`, filter, order and cursor pages (former story 4) plus the search box, filter builder, chips and **Load more** (former story 5). The filter builder follows the dashboard-v2 filter group ([11 advanced filter](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#advanced-filter-learned-from-dashboard-v2)).
- Decision: 2026-12-14 (Decisions N4 and O2). The PostgreSQL-store `tsvector` search is Real-DB claim R7-PGS-4; it is opt-in and never blocks this story.
- Risk: medium — a wrong filter or cursor hides or repeats connections, but changes no data.
