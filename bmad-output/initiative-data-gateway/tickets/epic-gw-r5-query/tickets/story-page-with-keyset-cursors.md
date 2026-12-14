---
id: 3
type: story
title: "Page with signed keyset cursors"
parent: "epic-gw-r5-query"
covers: ["REQ-03", "REQ-13"]
okrs: ["OKR-2"]
invariants: ["INV-5"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md"]
after: [2]
refined: true
hitl: false
risk: high
---

# Page with signed keyset cursors

## Description

An integrator pages a table with `first` and `after` and gets every row exactly once, even when sort keys repeat or rows change between pages. A tampered, stale or expired cursor is refused with a clear code.

## Requirements

- **REQ-03 — Cursor columns:** The gateway shall order by the `orderBy` keys in list order, else `X-Cursor-Columns`, else the primary key.
- **REQ-03 — Tie-breaker:** WHEN the order lacks a primary-key column, the gateway shall append that column as tie-breaker.
- **REQ-03 — Page size:** IF `first` exceeds the connection's effective `maxPageSize`, THEN the gateway shall answer 400 `page-size-exceeded` without clamping.
- **REQ-03 — Tampered cursor:** IF the cursor signature, connection, table, order or filter differs from the request, THEN the gateway shall answer 400 `cursor-invalid`.
- **REQ-03 — Stale cursor:** IF only the cursor's schema hash differs from the current snapshot, THEN the gateway shall answer 409 `cursor-stale-schema`.
- **REQ-03 — Expired cursor:** IF the cursor was issued more than 24 hours ago, THEN the gateway shall answer 400 `cursor-expired`.
- **REQ-03 — Next page:** The gateway shall fetch one row more than the page size to set `hasNextPage`.
- **REQ-03 — Without count:** WHILE `totalCount` is not selected, the gateway shall run no count query to set `hasNextPage`.
- **REQ-03 — NULL order:** WHEN a cursor column is nullable, the gateway shall page NULL values in the normalized order of [05 NULL handling](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#null-handling).
- **REQ-03 — No unique key:** IF the table has no primary key, unique NOT NULL index or declared cursor columns, THEN the gateway shall serve one page without `endCursor`.
- **REQ-03 — After without key:** IF `after` is sent where no cursor can be issued, THEN the gateway shall answer 400 `cursor-requires-unique-key`.
- **REQ-03 — Column type:** IF a cursor column is binary, LOB, Json or Xml, THEN the gateway shall answer 400 `cursor-column-type`.
- **REQ-13 (OKR-2) — Duplicate sort keys:** WHEN 1,003 rows with duplicate sort keys are paged to the end, the contract test shall find each id exactly once.

## Invariants & Boundaries

- Binding invariants: INV-5 (page size).
- Must not change: the keyset predicate, which the core base generator renders (core story 5); the cursor codes, which are exactly the set of [05 invalidation rules](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules).
- Out of scope: `last` and `before` (deferred); each dialect's seek SQL and its real-database row (the Read SQL story of each dialect pack).

## Verification

Fixture: the core fake dialect pack, the cursor codec with a fixed key and a fake clock, and an in-memory reference executor that evaluates the compiled seek over fixture rows.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-13 (OKR-2), REQ-03 Tie-breaker | Policy `maxPageSize` 100; 1,003 rows with duplicate `created_at`; `first: 100` to the end | 11 pages; 1,003 distinct ids; none skipped or repeated | Contract test (reference executor) |
| REQ-03 Cursor columns | `orderBy: [{created_at: DESC}, {id: ASC}]`; then `X-Cursor-Columns: created_at` with no `orderBy`; then neither | Order `created_at DESC, id ASC`; `created_at, id`; `id` | API test |
| REQ-03 Page size, INV-5 | Default policy (`maxPageSize` 50), `first: 51`; `first: 1001` with `maxPageSize` 1,000 | 400 `page-size-exceeded` both times; no rows | API test |
| REQ-03 Tampered cursor | One byte changed; a cursor reused with another filter | 400 `cursor-invalid` both times | API test |
| REQ-03 Stale cursor | Re-analyze after a column change, then reuse the cursor | 409 `cursor-stale-schema` | API test |
| REQ-03 Expired cursor | Advance the fake clock 25 h, then send a page-1 cursor | 400 `cursor-expired` | API test (fake clock) |
| REQ-03 Next page, Without count | 3 matching rows with `first: 2`; then exactly 2 rows with `first: 2` | `hasNextPage` true with an `endCursor`; then `hasNextPage` false; the driver spy records no COUNT statement in either run | API test (driver spy) |
| REQ-03 NULL order | 9 rows, 3 with NULL `shipped_at`, ordered by nullable `shipped_at` ASC then DESC with `first: 2` | Each id once in both directions; NULL rows last for ASC and first for DESC | Property test (reference executor) |
| REQ-03 Insert between pages | Insert rows between pages | No duplicates | Property test |
| REQ-03 No unique key, After without key | View with `X-Cursor-Columns: id`; the same view without it, then `after` | Paged; one page without `endCursor`, then 400 `cursor-requires-unique-key` | API test (mocked driver) |
| REQ-03 Column type | `X-Cursor-Columns: payload` on a binary column | 400 `cursor-column-type` | API test |

Verify: With policy `maxPageSize` 100, page 1,003 rows with duplicate sort keys at `first: 100` through the reference executor: every id appears exactly once; a tampered cursor returns `cursor-invalid`.

## References

- parent — [epic-gw-r5-query](../epic-gw-r5-query.md), section Requirements
- design — [05-cursor-pagination.md](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules), sections Tie-breaker and uniqueness, Token format, Invalidation rules, NULL handling, n+1 fetch
- design — [03-graphql.md](../../../../arch-data-gateway/detail-design/03-graphql.md#query-and-mutation-shapes), section Query and mutation shapes
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)
- design — [10-minimal-api-catalog.md](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- story — [core story 5: Generate read SQL in the base SqlGenerator](../../epic-gw-core-pipeline/tickets/story-generate-read-sql.md) (keyset predicate)
- prd — [OKR-2](../../../../prd-data-gateway/prd-data-gateway.md#okrs)

## Notes

- Decision: 2026-12-12. Cursor codes are exactly the set in [05](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules) and the [registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry).
- Decision: 2026-12-14 (Decisions N3, O3, P1). Former S3 story 4. The cursor codec stays here; the core base generator renders the keyset predicate and each dialect pack supplies only syntax and its own real-database row.
- Decision: 2026-12-14 (PRD OKR-2). This story owns the 1,003-row duplicate-sort-key contract test (REQ-13).
- Assumption: the 24-hour cursor lifetime follows [05](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules), where it is marked as an assumption of the design.
- Risk: high — a cursor bug silently skips or repeats rows, which breaks OKR-2 and every integrator sync built on paging.
- Extra check: run the duplicate-sort-key and NULL-order property tests with 20 random seeds for key duplication and NULL placement.
