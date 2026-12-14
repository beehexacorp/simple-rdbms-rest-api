---
type: epic
title: "Integrators query tables through GraphQL and OData pipelines"
parent: initiative-data-gateway
covers: ["E06", "CAP-10"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5", "INV-7", "INV-15", "INV-19", "INV-20", "INV-24"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
after: []
status: dropped
refined: true
risk: high
---

# Integrators query tables through GraphQL and OData pipelines

> **Dropped 2026-12-14 (Decision Z4).** Superseded by the release-1 slices U1–U9; see the [initiative](../../initiative-data-gateway.md) and the Notes below. Kept as history.

## Description

Integrators read one table at a time through `/graphql` and `/odata`, page with signed keyset cursors, and try every query in the console playground, with an opt-in Dry run toggle that is off by default. The epic delivers the dialect-neutral endpoints, cursor codec and playground on top of the [core pipeline](../epic-gw-core-pipeline/epic-gw-core-pipeline.md); each dialect's read SQL comes from the Read SQL story of its dialect pack. Epic E06 of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#epic-map), slice R5.

## Outcome

A developer pages a Firebird table (then each dialect as its pack lands) from the playground in GraphQL or OData mode, sees the compiled SQL in a dry run, and gets every row exactly once across pages (OKR-2).

## OKRs

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-2 | Paging with no duplicate or skipped rows | The legacy API has no cursor paging | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once | Contract tests: 1,003 rows with duplicate sort keys return each id once; OData `@odata.nextLink` pages equal GraphQL pages; read at E06 acceptance | 3 (REQ-13), 5 (REQ-14) |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-3 — One table, no raw SQL:** The gateway shall execute only SQL that the core pipeline compiles from a single-table request.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-15 — Dry run:** IF a request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without any call to the target database.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.

## Requirements

PRD trace: CAP-10, OKR-2, INV-1, INV-2, INV-3, INV-4, INV-5, INV-7, INV-15, INV-19, INV-20, INV-24 (former FR-15, FR-16, FR-17, FR-24, FR-25, FR-26, NFR-01, NFR-02, NFR-03, NFR-04, NFR-05, NFR-06; [requirement id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-02 — GraphQL read:** WHEN `/graphql` receives one root query field, the gateway shall return a Relay page through the core pipeline.
- **REQ-02 — GraphQL dry run:** WHEN a GraphQL request carries `X-Dry-Run: true`, the gateway shall return the compiled SQL and parameter types without any target call.
- **REQ-03 — Keyset cursor:** The gateway shall page with signed keyset cursors bound to connection, table, order, filter and schema hash.
- **REQ-03 — Cursor refused:** IF a cursor is tampered, stale or expired, THEN the gateway shall answer the matching code of [05](../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules).
- **REQ-04 — GraphQL playground:** The console playground shall run GraphQL with an opt-in "Dry run" toggle that is off by default and never turned on by the console (Decision Y1).
- **REQ-04 — Environment badge:** The playground shall show which connection and environment a run hits, as a display-only badge with no warning or dialog.
- **REQ-04 — GraphQL next page:** WHEN a real GraphQL page has a next page, the playground shall load it from `endCursor`.
- **REQ-05 — OData read:** WHEN `GET /odata/{entitySet}` arrives with `$filter`, `$orderby`, `$select` or `$top`, the gateway shall answer an OData page through the core pipeline.
- **REQ-05 — Total cap:** WHILE `$top` is set, the gateway shall return at most `$top` rows across all pages.
- **REQ-05 — Next link:** WHEN more rows remain, the gateway shall add an `@odata.nextLink` that carries a `$skiptoken` keyset token.
- **REQ-06 — OData playground:** The playground shall offer an OData tab with the same Dry run toggle and environment badge.
- **REQ-06 — OData next page:** WHEN a real OData page carries `@odata.nextLink`, the playground shall load the next page from it.
- **REQ-13 (OKR-2) — Duplicate sort keys:** WHEN 1,003 rows with duplicate sort keys are paged to the end, the contract test shall find each id exactly once.
- **REQ-14 (OKR-2) — Same pages:** WHEN equivalent OData and GraphQL requests page the same rows, the contract test shall find the same row sequence.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **2** [Read a table page through /graphql](../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-graphql.md) | `/graphql` read endpoint, Relay page, end-to-end dry run and error surface | REQ-02 | INV-1, INV-2, INV-3, INV-7, INV-15, INV-19, INV-20 | none |
| **3** [Page with signed keyset cursors](../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-page-with-keyset-cursors.md) | Signed cursor, n+1, NULL order, cursor codes | REQ-03, REQ-13 | INV-5 | OKR-2 |
| **4** [GraphQL playground in the console](../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-a-graphql-reads-postgresql-sql-in-the-playground.md) | Playground page, Dry run toggle (off by default), environment badge, headers panel, Next page | REQ-04 | INV-15, INV-19, INV-24 | none |
| **5** [Read and page through OData](../epic-gw-u6-read-and-page-postgresql-rows/tickets/story-read-through-odata.md) | `/odata` read endpoint, `$top` cap, `$skiptoken` next links | REQ-05, REQ-14 | INV-1, INV-4, INV-5, INV-7, INV-19, INV-20 | OKR-2 |
| **6** [OData mode in the playground](../epic-gw-u5-preview-postgresql-sql/tickets/story-developers-preview-an-odata-reads-postgresql-sql-in-the-playground.md) | OData tab, `$metadata` completion, next link | REQ-06 | INV-15, INV-19, INV-24 | none |

Each dialect's read SQL lives in the Read SQL story of its dialect pack, in Decision O1 order: [Firebird](../epic-gw-dialect-firebird/epic-gw-dialect-firebird.md) → [SAP SQL Anywhere](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md) → [PostgreSQL](../epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md) → [MySQL](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/epic-gw-dialect-mysql.md) → [MariaDB](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md) → [SQL Server 2012+](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/epic-gw-dialect-sql-server.md) → [SQL Server 2008](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md); [Oracle](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-oracle/epic-gw-dialect-oracle.md) is a placeholder.

## Done when

- Every story's Verify line passes in the default test command, which needs no database (INV-26).
- OKR-2 (E06 part) passes: the 1,003-row duplicate-sort-key contract test (story 3) and the OData-pages-equal-GraphQL-pages test (story 5).
- With [Read SQL for Firebird](../epic-gw-u9-firebird-end-to-end/tickets/story-read-sql-firebird.md) in the registry, the playground pages a Firebird table in GraphQL and OData mode with matching pages (mocked driver in CI).
- A page size over 1,000 rows or over the connection's `maxPageSize` answers `page-size-exceeded` (INV-5), and a command past 30 s answers `statement-timeout` (INV-7).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: writes and upsert (E07); MCP tools (E08); joins, aggregates and `$expand`.
- Non-goal: audit, telemetry, rate limit, blacklist, IAM (a later plan).
- Touch point: core translators, validator, base SQL generator and executor — consumed through the pipeline; owner: epic-gw-core-pipeline.
- Touch point: context resolver, `/graphql` and `/odata` wiring, `$metadata` and the dry run — consumed; owner: epic-gw-r4-schema-and-monitoring (story 2).
- Touch point: console shell, saved connections with their environment, and the system mode — consumed by the playground; owners: epic-gw-r1-console-shell, epic-gw-r3-connections, epic-gw-r2-system-store.
- Touch point: each dialect's read SQL — consumed through the registry; owner: the Read SQL story of each dialect pack.

## References

- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#epic-map), sections OKRs, Invariants, E06
- parent — [initiative-data-gateway.md](../../initiative-data-gateway.md), sections Capabilities, Invariants, Notes
- design — [03-graphql.md](../../../arch-data-gateway/detail-design/03-graphql.md), sections Headers, Query and mutation shapes, Dry run, Error mapping
- design — [04-odata.md](../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5), sections Supported query options, Keyset via `$skiptoken`, Read endpoint contract (R5)
- design — [05-cursor-pagination.md](../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules)
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground), section Playground
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- design — [13-core-pipeline-and-dialect-packs.md](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#pipeline)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#decisions-log), sections Decisions log, Delivery slices, Testing policy

## Notes

- Decision: 2026-12-12 (Decisions D, E, L). Dry run is `X-Dry-Run`; cursor codes, native binding, empty `in` and `schema-drift` follow E; `orderBy` is a list and `page-size-exceeded` never clamps (L).
- Decision: 2026-12-14 (Decisions N3, O3, P1; history). This epic replaces former S3 and S4 and the read part of S7. Story 1 moved to the core pipeline and stories 7–12 to the dialect packs; their ids and REQ-01, REQ-07 to REQ-12 are not reused (`next_id = 13`). The OKR-2 measurement lines take REQ-13 and REQ-14.
- Decision: 2026-12-14 (user scope; Decision N3). R5 keeps its five stories, protocol × endpoint or playground: the user scoped the re-slicing to R1, R3 and R4. The split stays because each story is verifiable end to end on its own, and the two playground stories are the console surface of the two endpoints.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The playground follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (Decisions N4 and O2). Stories are accepted on the core fake dialect pack, scripted drivers and golden SQL; a missing database environment never blocks a story; open real-database claims go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) ([spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).
- Decision: 2026-12-14 (PRD OKR-2). Story 3 owns the 1,003-row duplicate-sort-key contract test (REQ-13); story 5 owns the OData-nextLink-pages-equal-GraphQL-pages measurement (REQ-14).
- Decision: 2026-12-14 (source: validation report, R5 ownership row). The dry run and the header errors are delivered by E05 story 2, `one-root-field-only` and `orderby-invalid` by core story 3; story 2 keeps their rows as end-to-end checks.
- Decision: 2026-12-14 (product owner, sequencing). The Firebird console acceptance is a `Done when` check, not an `after`, so no story waits on a dialect pack.
- Waits on core 3.3, 3.5, 3.7, 3.8 and E05 5.2 (story 2), core 3.4 and E05 5.2 (story 5) because: the endpoints call the core translators, generator and executor and need the E05 wiring and dry run.
- Waits on E01 1.2, E02 2.4, E04 4.3 and E05 5.2 (story 4) because: the playground page lives in the console shell and shows the system mode, saved connections with their environment, and the connection SDL.
- Decision: 2026-12-14 (architect r16; history). Settled in the successor epic U6 (story 22.5): OData `$count` and key-addressed GET are in release-1 read scope, and the PRD E06 entry names them.
- Dropped: 2026-12-14 (Decision Z4, user; Decisions Z2 and Z3). This epic is superseded by the UI-visible slices U1–U9 (initiative epics 17–25). Its stories moved with `tickets.py move` (old story → new ref): 4 → 21.8, 6 → 21.9, 2 → 22.3, 3 → 22.4, 5 → 22.5; stories 4 and 6 split into 21.8 and 21.9 (dry-run parts) and 22.6 (real-run parts). The epic file is kept unchanged below as history; the requirements now live in the U-slice epics.
