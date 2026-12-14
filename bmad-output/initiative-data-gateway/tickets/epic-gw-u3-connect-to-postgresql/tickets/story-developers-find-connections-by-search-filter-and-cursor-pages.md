---
id: 8
type: story
title: "Developers find connections by search, filter and cursor pages"
parent: epic-gw-u3-connect-to-postgresql
covers: ["E03-REQ-14", "E03-REQ-15"]
okrs: []
invariants: ["INV-5", "INV-24"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/11-system-entity-list-contract.md"]
after: [5]
refined: true
hitl: false
risk: medium
---

# Developers find connections by search, filter and cursor pages

## Description

A developer finds a connection on the Connections page with the search box, the advanced filter builder and its chips, and loads further rows with **Load more**. Every page sequence returns each connection once. The story is accepted on PostgreSQL connections saved with the mocked Npgsql driver.

## Requirements

- **E03-REQ-14 — Full-text:** WHEN `q` is given, the gateway shall match name, tags, dialect and the redacted host and database, ignoring case and accents.
- **E03-REQ-14 — Advanced filter:** WHEN `filter` is given, the gateway shall apply the AND/OR tree over `dialect`, `tags`, `health`, condition reason, `serverVersion`, `createdAt` and `lastConnectedAt`.
- **E03-REQ-14 — Invalid filter:** IF the filter has an unknown field, a disallowed operator or too many levels or leaves, THEN the gateway shall return 400 `filter-invalid`.
- **E03-REQ-14 — Order:** WHEN `orderBy` is given, the gateway shall order the page by it, else by `name:asc`.
- **E03-REQ-14 — Cursor page:** The gateway shall return `{ items, pageInfo }` and detect a next page by reading one extra row.
- **E03-REQ-14 — Cursor binding:** IF a cursor is reused with another `q`, `filter` or `orderBy`, THEN the gateway shall return 400 `cursor-invalid`.
- **E03-REQ-14 — Page size (INV-5):** IF `first` is above 1,000, THEN the gateway shall return 400 `page-size-exceeded`.
- **E03-REQ-15 — Search box:** WHEN the developer types in the search box, the console shall restart the list from the first page with the new query key.
- **E03-REQ-15 — Filter builder:** WHEN the developer applies the advanced filter, the console shall restart the list from the first page.
- **E03-REQ-15 — Chips:** WHILE a filter is applied, the console shall show one chip per filter condition.
- **E03-REQ-15 — Health chips:** The console shall offer filter chips by health `healthy`, `degraded`, `failing` and `unknown`.
- **E03-REQ-15 — Load more:** WHEN `pageInfo.hasNextPage` is true, the console shall show **Load more**, which fetches the next page with `endCursor`.
- **E03-REQ-15 — Design (INV-24):** The search box, filter builder and chips shall use only `@beehexa/shadcn-vue` components and pass the steiger and design-system checks.

## Invariants & Boundaries

- Binding invariants: `INV-5` (page size), `INV-24` (console design)
- Must not change: the shared list kernel of story 18.4 (use `ListQuery` and `Page<T>`, do not fork them). No change under `src/SimpleRDBMSRestfulAPI` (INV-25, proven by the story 17.1 architecture test).
- Out of scope: writing the search text (stories 19.5 and 19.6, E03-REQ-10); the connection environment and its filter field (roadmap with MCP, Decision Z2).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E03-REQ-14 | `q=kho` over 'Kho hàng' and 'ERP'; `q=KHO HANG` | Only 'Kho hàng' each time | API test (SQLite FTS5); the PostgreSQL-store `tsvector` path is Real-DB claim R7-PGS-4 |
| E03-REQ-14 | Filter `dialect in [postgresql]` AND (`health eq failing` OR `tags contains erp`) | Exactly the expected ids | API test |
| E03-REQ-14 | Filter `health eq failing`; filter condition reason `eq connect-auth-failed`; filter `serverVersion eq 19.0` | Only failing connections; only connections whose `Reachable` reason is `connect-auth-failed`; only connections detected as 19.0 | API test |
| E03-REQ-14 | Filter on field `password`; filter `name gt 5` with a disallowed operator | 400 `filter-invalid` each | API test |
| E03-REQ-14 | `orderBy=lastConnectedAt:desc` | Rows in that order; ties broken by id | API test |
| E03-REQ-14, INV-5 | 25 rows, `first=10`; reuse a cursor with another `q`; `first=1001` | 3 pages with no duplicate or missing id; 400 `cursor-invalid`; 400 `page-size-exceeded` | API test |
| E03-REQ-15 | Type `kho` in the search box | List restarts at page 1 with only 'Kho hàng' | Console (Playwright) |
| E03-REQ-15 | Apply tag `erp` in the filter builder; then the `failing` health chip | Only `erp` rows with a chip shown; then only failing `erp` rows with two chips | Console (Playwright) |
| E03-REQ-15 | 25 PostgreSQL rows; press **Load more** twice | 25 distinct rows; **Load more** hidden on the last page | Console (Playwright) |
| INV-24 | Search box, filter builder and chips build | Only `@beehexa/shadcn-vue` components; steiger and the design-system check pass | CI lint |

Verify: Seed 25 PostgreSQL connections; in the console, search `kho`, filter by tag and by health, and load all pages with **Load more**; each id appears once.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/epic-gw-u3-connect-to-postgresql.md
- design — [11-system-entity-list-contract.md](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity), sections Request, Advanced filter, Cursor, Errors, Console behavior
- design — [01-connections.md](../../../../arch-data-gateway/detail-design/01-connections.md#list-search-filter-and-pagination)
- design — [08-bff-and-client.md](../../../../arch-data-gateway/detail-design/08-bff-and-client.md#connection-monitor-health), health filter chips
- story — [story 18.4, list kernel](../../epic-gw-u2-system-store-and-settings/tickets/story-read-and-change-runtime-settings.md)
- claim — [Real-DB claims list](../../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) (story 25.6), R7-PGS-4

## Notes

- Decision: 2026-12-14 (Decision N3). Re-sliced into a vertical journey: `q`, filter, order and cursor pages (former story 4) plus the search box, filter builder, chips and **Load more** (former story 5). The filter builder follows the dashboard-v2 filter group ([11 advanced filter](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#advanced-filter-learned-from-dashboard-v2)).
- Decision: 2026-12-14 (Decisions N4 and O2). The PostgreSQL-store `tsvector` search is Real-DB claim R7-PGS-4; it is opt-in and never blocks this story.
- Decision: 2026-12-14 (Decision Z2; [11 searchable and filterable fields](../../../../arch-data-gateway/detail-design/11-system-entity-list-contract.md#searchable-and-filterable-fields-per-entity)). The connection filter fields are `dialect`, `tags`, `health`, condition reason, `serverVersion`, `createdAt` and `lastConnectedAt`; the environment field is roadmap with MCP, so a filter that names it fails as an unknown field.
- Decision: 2026-12-14 (Decision Z4). Accepted in the console on PostgreSQL connections saved with the mocked Npgsql driver; the fake pack stays a unit-test seam.
- Risk: medium — a wrong filter or cursor hides or repeats connections, but changes no data.
