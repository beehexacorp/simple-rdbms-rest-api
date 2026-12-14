---
id: 4
type: story
title: "Page with signed keyset cursors"
parent: epic-gw-u6-read-and-page-postgresql-rows
covers: ["E06-REQ-05", "E06-REQ-06"]
okrs: ["OKR-2"]
invariants: ["INV-5"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md"]
after: [3]
refined: true
hitl: false
risk: high
---

# Page with signed keyset cursors

## Description

An integrator pages a table with `first` and `after` and gets every row exactly once, even when sort keys repeat or rows change between pages. A tampered, stale or expired cursor is refused with a clear code.

## Requirements

- **E06-REQ-05 — Cursor columns:** The gateway shall order by the `orderBy` keys in list order, else `X-Cursor-Columns`, else the primary key.
- **E06-REQ-05 — Tie-breaker:** WHEN the order lacks a primary-key column, the gateway shall append that column as tie-breaker.
- **E06-REQ-05 — Page size:** IF `first` exceeds the connection's effective `maxPageSize`, THEN the gateway shall answer 400 `page-size-exceeded` without clamping.
- **E06-REQ-05 — Tampered cursor:** IF the cursor signature, connection, table, order or filter differs from the request, THEN the gateway shall answer 400 `cursor-invalid`.
- **E06-REQ-05 — Stale cursor:** IF only the cursor's schema hash differs from the current snapshot, THEN the gateway shall answer 409 `cursor-stale-schema`.
- **E06-REQ-05 — Expired cursor:** IF the cursor was issued more than 24 hours ago, THEN the gateway shall answer 400 `cursor-expired`.
- **E06-REQ-05 — Next page:** The gateway shall fetch one row more than the page size to set `hasNextPage`.
- **E06-REQ-05 — Without count:** WHILE `totalCount` is not selected, the gateway shall run no count query to set `hasNextPage`.
- **E06-REQ-05 — NULL order:** WHEN a cursor column is nullable, the gateway shall page NULL values in the normalized order of [05 NULL handling](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#null-handling).
- **E06-REQ-05 — No unique key:** IF the table has no primary key, unique NOT NULL index or declared cursor columns, THEN the gateway shall serve one page without `endCursor`.
- **E06-REQ-05 — After without key:** IF `after` is sent where no cursor can be issued, THEN the gateway shall answer 400 `cursor-requires-unique-key`.
- **E06-REQ-05 — Column type:** IF a cursor column is binary, LOB, Json or Xml, THEN the gateway shall answer 400 `cursor-column-type`.
- **E06-REQ-06 (OKR-2) — Duplicate sort keys:** WHEN 1,003 rows with duplicate sort keys are paged to the end, the contract test shall find each id exactly once.

## Invariants & Boundaries

- Binding invariants: INV-5 (page size).
- Must not change: the keyset predicate, which the core base generator renders (story 21.4), and its PostgreSQL seek SQL (story 21.7); the cursor codes, which are exactly the set of [05 invalidation rules](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules).
- Out of scope: `last` and `before` (deferred); each dialect's seek SQL and its real-database row (PostgreSQL stories 21.7 and 22.2, Firebird story 25.3); the playground's **Next page** (story 22.6).

## Verification

Fixture: the analyzed fixture connection `sales-pg` (dialect `postgresql`, server PostgreSQL 19.0, the core fixture snapshot) with the PostgreSQL pack, the cursor codec with a fixed key and a fake clock, and an in-memory reference executor that evaluates the compiled PostgreSQL seek over fixture rows (a unit-test oracle). API rows marked "mocked driver" run the core scripted ADO.NET doubles of story 19.2 as the mocked Npgsql driver. No database is involved.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E06-REQ-06 (OKR-2), E06-REQ-05 Tie-breaker | Policy `maxPageSize` 100; 1,003 rows with duplicate `created_at`; `first: 100` to the end | 11 pages; 1,003 distinct ids; none skipped or repeated | Contract test (reference executor) |
| E06-REQ-05 Cursor columns | `orderBy: [{created_at: DESC}, {id: ASC}]`; then `X-Cursor-Columns: created_at` with no `orderBy`; then neither | Order `created_at DESC, id ASC`; `created_at, id`; `id` | API test |
| E06-REQ-05 Page size, INV-5 | Default policy (`maxPageSize` 50), `first: 51`; `first: 1001` with `maxPageSize` 1,000 | 400 `page-size-exceeded` both times; no rows | API test |
| E06-REQ-05 Tampered cursor | One byte changed; a cursor reused with another filter | 400 `cursor-invalid` both times | API test |
| E06-REQ-05 Stale cursor | Re-analyze after a column change, then reuse the cursor | 409 `cursor-stale-schema` | API test |
| E06-REQ-05 Expired cursor | Advance the fake clock 25 h, then send a page-1 cursor | 400 `cursor-expired` | API test (fake clock) |
| E06-REQ-05 Next page, Without count | 3 matching rows with `first: 2`; then exactly 2 rows with `first: 2` | `hasNextPage` true with an `endCursor`; then `hasNextPage` false; the driver spy records no COUNT statement in either run | API test (driver spy) |
| E06-REQ-05 NULL order | 9 rows, 3 with NULL `shipped_at`, ordered by nullable `shipped_at` ASC then DESC with `first: 2` | Each id once in both directions; NULL rows last for ASC and first for DESC | Property test (reference executor) |
| E06-REQ-05 Insert between pages | Insert rows between pages | No duplicates | Property test |
| E06-REQ-05 No unique key, After without key | View with `X-Cursor-Columns: id`; the same view without it, then `after` | Paged; one page without `endCursor`, then 400 `cursor-requires-unique-key` | API test (mocked driver) |
| E06-REQ-05 Column type | `X-Cursor-Columns: body` on the binary column of `sales.documents` | 400 `cursor-column-type` | API test |
| E06-REQ-05, E06-REQ-06 in the console | Playground GraphQL tab on `sales-pg` (mocked Npgsql driver over 9 `orders` rows, 3 `created_at` values shared by 3 rows each), Dry run off, page size 2, `X-Cursor-Columns: created_at`: **Run**, then **Next page** to the end; then page size 51 with `maxPageSize` 50 | 5 pages (2, 2, 2, 2, 1 rows) and 9 distinct ids with none repeated; **Next page** disabled on page 5; then the errors panel shows `page-size-exceeded` and no rows | Console (Playwright), accepted through story 22.6 |

Verify: With policy `maxPageSize` 100, page 1,003 rows with duplicate sort keys at `first: 100` through the PostgreSQL pack and the reference executor: every id appears exactly once; a tampered cursor returns `cursor-invalid`. Accepted in the console through story 22.6 (Developers run reads and page rows in the playground): on `sales-pg` with 9 rows that share `created_at` values, page size 2 and `X-Cursor-Columns: created_at`, **Run** and **Next page** to the end show 5 pages and 9 distinct ids, and page size 51 shows `page-size-exceeded`.

## References

- parent — [epic-gw-u6-read-and-page-postgresql-rows](../epic-gw-u6-read-and-page-postgresql-rows.md), section Requirements
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules), sections Tie-breaker and uniqueness, Token format, Invalidation rules, NULL handling, n+1 fetch
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#query-and-mutation-shapes), section Query and mutation shapes
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- story — [story 21.4: Generate read SQL in the base SqlGenerator](../../epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md) (keyset predicate); [story 21.7: Read SQL for PostgreSQL](../../epic-gw-u5-preview-postgresql-sql/tickets/story-read-sql-postgresql.md) (PostgreSQL seek SQL)
- story — [story 22.6: Developers run reads and page rows in the playground](story-developers-run-reads-and-page-rows-in-the-playground.md) (console acceptance)
- prd — [OKR-2](../../../../prd-data-gateway/prd-data-gateway.md#okrs)

## Notes

- Decision: 2026-12-12. Cursor codes are exactly the set in [05](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules) and the [registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry).
- Decision: 2026-12-14 (Decisions N3, O3, P1). Former S3 story 4. The cursor codec stays here; the core base generator renders the keyset predicate and each dialect pack supplies only syntax and its own real-database row.
- Decision: 2026-12-14 (PRD OKR-2). This story owns the 1,003-row duplicate-sort-key contract test (E06-REQ-06).
- Decision: 2026-12-14 (Decision Z4, spine [Delivery slices](../../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) U6). Old E06 story 3 now runs on the PostgreSQL pack instead of the core fake dialect pack; the in-memory reference executor stays the keyset-correctness oracle. Built in U6; its contract, property and API tests move it to review, and it is done when the console check of story 22.6 passes. The fake pack stays a unit-test seam.
- Decision: 2026-12-14 (architect r16; source: [13a cursor port](../../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#keyset-order-values-cursor-port-and-translation-context)). This story's signed codec replaces the U5 interim `ICursorCodec` binding that refuses every token with `cursor-invalid` (story 21.6, AC2-25); after it, a dry run with a valid cursor previews the seek SQL, as the core golden AC8-4 of story 21.5 shows.
- Assumption: the 24-hour cursor lifetime follows [05](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules), where it is marked as an assumption of the design.
- Risk: high — a cursor bug silently skips or repeats rows, which breaks OKR-2 and every integrator sync built on paging.
- Extra check: run the duplicate-sort-key and NULL-order property tests with 20 random seeds for key duplication and NULL placement.
