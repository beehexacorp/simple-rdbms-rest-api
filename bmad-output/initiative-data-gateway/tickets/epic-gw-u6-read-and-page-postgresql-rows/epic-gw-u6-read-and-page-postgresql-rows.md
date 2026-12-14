---
type: epic
title: "Developers run PostgreSQL reads and page rows through GraphQL and OData in the playground"
parent: initiative-data-gateway
covers: ["E06", "CAP-10", "CAP-9", "CAP-13"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5", "INV-6", "INV-7", "INV-19", "INV-20", "INV-24"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md
after: []
refined: true
risk: high
---

# Developers run PostgreSQL reads and page rows through GraphQL and OData in the playground

## Description

Integrators read one PostgreSQL table at a time through `/graphql` and `/odata` and page it with signed keyset cursors; developers run the same reads from the console playground with Dry run off and step through the pages. This slice builds the read half of the command executor, the PostgreSQL type mapper over the mocked Npgsql driver, the real-run branches of both endpoints, the cursor codec and the playground's real run and **Next page**. Slice U6 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices); E06 of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#e06-read-and-page-postgresql-rows-u6).

## Outcome

On the analyzed PostgreSQL connection `sales-pg`, a developer turns **Dry run** off, presses **Run** on the GraphQL or the OData tab, sees the rows in the results table and presses **Next page** to the end, and both tabs show the same rows in the same order with no row repeated or skipped (OKR-2).

## OKRs

Pass/fail, verified by tests (PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs)).

| ID | Key result | Today | Verified by | Read when | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-2 | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once. | The legacy API has no cursor paging | This slice's part: 120 rows paged through the mocked Npgsql driver (E06-REQ-02), the 1,003-row duplicate-sort-key contract test (E06-REQ-06) and the OData-pages-equal-GraphQL-pages test (E06-REQ-08) | E06 acceptance (PostgreSQL) | 22.2, 22.4, 22.5 |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-3 — One table, no raw SQL:** The gateway shall execute only SQL that the core pipeline compiles from a single-table request.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.

## Requirements

PRD trace: E06; CAP-10 (GraphQL and OData reads, keyset cursor pages, playground real run), CAP-9 (read execution, cursor codec), CAP-13 (PostgreSQL mocked-driver execution); OKR-2; INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, INV-7, INV-19, INV-20, INV-24 ([PRD E06](../../../prd-data-gateway/prd-data-gateway.md#e06-read-and-page-postgresql-rows-u6), [id map](../../../prd-data-gateway/requirement-id-map.md)). Each line is detailed in its story.

- **E06-REQ-01 — Read execution:** WHEN `QueryAsync` runs a compiled read, the executor shall run `Main` without a transaction and read at most `FetchRows` rows.
- **E06-REQ-01 — Statement budget:** IF a read statement runs past the 30-second budget, THEN the executor shall return `statement-timeout`.
- **E06-REQ-01 — Classified errors:** IF a read statement fails, THEN the executor shall return the pack's registry code, else `database-error` with no value or driver text.
- **E06-REQ-02 — PostgreSQL binding:** WHEN the executor binds a parameter on PostgreSQL, the PostgreSQL pack shall bind it by the column's native Npgsql type.
- **E06-REQ-02 — PostgreSQL reading:** WHEN the executor reads a PostgreSQL cell, the PostgreSQL pack shall return the canonical CLR value of its type map.
- **E06-REQ-02 (OKR-2) — Each row once:** WHEN a client pages 120 rows through the mocked PostgreSQL driver, the pipeline shall return each row exactly once.
- **E06-REQ-03 — GraphQL read:** WHEN `/graphql` receives one root query field without a dry run, the gateway shall return a Relay page through the core pipeline.
- **E06-REQ-03 — GraphQL errors:** IF a real-run GraphQL read fails, THEN the gateway shall answer the registry code with no parameter value or driver text.
- **E06-REQ-04 — End to end on PostgreSQL:** WHEN equivalent GraphQL and OData reads execute with the PostgreSQL pack, the pipeline shall send byte-identical commands to the driver.
- **E06-REQ-05 — Keyset cursor:** The gateway shall page with signed keyset cursors bound to connection, table, order, filter and schema hash.
- **E06-REQ-05 — Cursor refused:** IF a cursor is tampered, stale or expired, THEN the gateway shall answer the matching code of [05](../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules).
- **E06-REQ-05 — Page size refused:** IF `first` exceeds the effective `maxPageSize`, THEN the gateway shall answer 400 `page-size-exceeded` without clamping.
- **E06-REQ-06 (OKR-2) — Duplicate sort keys:** WHEN 1,003 rows with duplicate sort keys are paged to the end, the contract test shall find each id exactly once.
- **E06-REQ-07 — OData read:** WHEN `GET /odata/{entitySet}` arrives with `$filter`, `$orderby`, `$select` or `$top`, the gateway shall answer an OData page through the core pipeline.
- **E06-REQ-07 — Total cap:** WHILE `$top` is set, the gateway shall return at most `$top` rows across all pages.
- **E06-REQ-07 — Next link:** WHEN more rows remain, the gateway shall add an `@odata.nextLink` that carries a `$skiptoken` keyset token.
- **E06-REQ-07 — Count:** WHEN `$count=true` arrives and the policy allows counts, the gateway shall put `@odata.count` on the first page only; IF the policy forbids counts, THEN the gateway shall answer 400 `count-disabled`.
- **E06-REQ-07 — By key:** WHEN `GET /odata/{entitySet}({key})` arrives, the gateway shall answer that entity, or 404 `key-not-found` when no row matches.
- **E06-REQ-08 (OKR-2) — Same pages:** WHEN equivalent OData and GraphQL requests page the same rows, the contract test shall find the same row sequence.
- **E06-REQ-09 — GraphQL real run:** WHILE Dry run is off, the playground shall run the GraphQL query and render its rows in the results table.
- **E06-REQ-09 — GraphQL next page:** WHEN a real GraphQL page has a next page, the playground shall load it from `endCursor`.
- **E06-REQ-09 — Run bar:** The playground run bar shall show the connection's name and dialect only, with no warning or dialog before a run.
- **E06-REQ-10 — OData real run:** WHILE Dry run is off, the playground shall run the OData path and render `value` in the results table.
- **E06-REQ-10 — OData next page:** WHEN a real OData page carries `@odata.nextLink`, the playground shall load the next page from it.

## Story Coverage Matrix

Build order: 22.1, 22.2, 22.3, 22.4, 22.5, 22.6 (table order of [tickets.toml](tickets/tickets.toml)).

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **22.1** [Execute reads in the CommandExecutor](tickets/story-execute-reads-in-the-commandexecutor.md) | `QueryAsync`: statement budget, bounded read, `HasMore`, count, bind and read through the type mapper, classification, command log; accepted through 22.6 (2 rows and **Next page**, `database-error`) | E06-REQ-01 | INV-6, INV-7, INV-19 | none |
| **22.2** [Execute PostgreSQL reads with the mocked driver](tickets/story-execute-postgresql-reads-with-the-mocked-driver.md) | PostgreSQL type mapper (native, enum, UTC, big decimal, typed null), text results, 120-row paging; accepted through 22.6 (50, 50, 20 rows) | E06-REQ-02 | INV-1, INV-6, INV-19 | OKR-2 |
| **22.3** [Read a table page through /graphql](tickets/story-read-through-graphql.md) | `/graphql` real run, Relay page, error surface, end-to-end read on the PostgreSQL pack; accepted through 22.6 (03 example rows, `unknown-column`) | E06-REQ-03, E06-REQ-04 | INV-1, INV-2, INV-3, INV-4, INV-7, INV-19, INV-20 | none |
| **22.4** [Page with signed keyset cursors](tickets/story-page-with-keyset-cursors.md) | Signed cursor codec, tie-breaker, n+1, NULL order, cursor codes, reference executor; accepted through 22.6 (9 rows on 5 pages, `page-size-exceeded`) | E06-REQ-05, E06-REQ-06 | INV-5 | OKR-2 |
| **22.5** [Read and page through OData](tickets/story-read-through-odata.md) | `/odata` real run, `$top` cap, `$skiptoken` next links, key GET, `$count`; accepted through 22.6 (2, 2, 1 rows, same ids as GraphQL) | E06-REQ-07, E06-REQ-08 | INV-1, INV-4, INV-5, INV-7, INV-19, INV-20 | OKR-2 |
| **22.6** [Developers run reads and page rows in the playground](tickets/story-developers-run-reads-and-page-rows-in-the-playground.md) | Real run, results table, **Next page** on both tabs, page-size and `X-Cursor-Columns` fields, run bar with name and dialect | E06-REQ-09, E06-REQ-10 | INV-5, INV-19, INV-24 | none |

## Done when

- In the console playground on the analyzed PostgreSQL connection `sales-pg` (mocked Npgsql driver, 5 matching rows, no database) with **Dry run** off and page size 2, **Run** and **Next page** twice show pages of 2, 2 and 1 rows on the GraphQL tab and on the OData tab, with the same 5 ids and no duplicate; the run bar shows `sales-pg` and PostgreSQL with no warning or dialog (story 22.6).
- Over 120 `orders` rows with page size 50, **Run** and **Next page** twice show 50, 50 and 20 rows and 120 distinct ids (story 22.2); 9 rows sharing `created_at` page as 5 pages with 9 distinct ids, and page size 51 shows `page-size-exceeded` (story 22.4, INV-5).
- A query naming an unknown column shows `unknown-column`, and a scripted driver failure shows `database-error` with no value (stories 22.3 and 22.1, INV-19).
- OKR-2 (E06 part) passes: the 120-row mocked-driver paging (story 22.2), the 1,003-row duplicate-sort-key contract test (story 22.4) and the OData-pages-equal-GraphQL-pages test (story 22.5).
- Every story's Verify line passes; the default test command runs every unit, golden and API test with no database (INV-26), and the fake dialect pack appears only in unit tests, never in a console acceptance (Decision Z4).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the story 17.1 architecture test.

## Boundaries

- Non-goal: writes and upsert, write execution, the mutation dry run and playground writes (U7, epic 23); the Firebird reads (U9, story 25.3); joins, aggregates and `$expand`.
- Non-goal (roadmap, Decision Z2): MCP agent access, the system mode and the connection environment, so no environment or system-mode badge in the run bar ([MCP agent access](../../../../docs/ProductRoadmap.md#mcp-agent-access)).
- Non-goal (roadmap, Decision Z3): reads on SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and SQL Server 2008; Oracle is set aside.
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests or connections (deferred to a later plan, decision 2026-12-12).
- Touch point: neutral contracts, the executor's open and classification branches and the scripted ADO.NET doubles — extended by story 22.1; owner: stories 19.1 and 19.2.
- Touch point: the PostgreSQL pack's Connect part (story 19.4) and Read part with its goldens (story 21.7) — extended with the type mapper by story 22.2.
- Touch point: the validator, translators, read generator, dry-run pipeline, `/graphql` and `/odata` wiring and the read dry run — consumed; owners: stories 21.1–21.6.
- Touch point: the playground page, Dry run toggle, SQL preview and errors panel — extended with the real run; owners: stories 21.8 and 21.9.
- Touch point: the executor, endpoints and playground — extended with writes by stories 23.2, 23.4, 23.5 and 23.6; the Firebird Read SQL (story 25.3) reuses the cursor and paging tests.
- Touch point: open real-database claims (PostgreSQL binding and paging on a real server) — recorded in the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#1--postgresql); owner: story 25.6.

## References

- parent — [initiative-data-gateway](../../initiative-data-gateway.md), sections Capabilities, Invariants, Notes
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#e06-read-and-page-postgresql-rows-u6), section E06; [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs)
- architecture — [arch-data-gateway.md](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), sections Delivery slices (U6), Decisions log (Z2–Z5), [Testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)
- design — [13-core-pipeline-contracts.md](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-and-write-execution), sections Command executor, Read and write execution, Shared test seams
- design — [13-core-pipeline-and-dialect-packs.md](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), sections Pipeline, Testing at the seams
- design — [03-graphql.md](../../../arch-data-gateway/detail-design/03-graphql.md#error-mapping), sections Headers, Query and mutation shapes, Error mapping
- design — [04-odata.md](../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5), sections Supported query options, Keyset via `$skiptoken`, Read endpoint contract (R5)
- design — [05-cursor-pagination.md](../../../arch-data-gateway/detail-design/05-cursor-pagination.md#invalidation-rules), sections Token format, Invalidation rules, NULL handling, n+1 fetch
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground), section Playground
- design — [dialects/postgresql.md](../../../arch-data-gateway/detail-design/dialects/postgresql.md#binding-rules), sections Type map, Binding rules, Errors, Testing
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, re-cut; [spine Delivery slices](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices)). New epic for slice U6 (PRD E06, initiative epic 22). It absorbs the read execution of old E03 story 7 (new story 22.1), the mocked-driver execution of old E11 story 7 (new story 22.2), old E06 story 2 with the end-to-end read of old E03 story 8 (22.3), old E06 stories 3 and 5 (22.4, 22.5) and the real-run parts of old E06 stories 4 and 6 (new story 22.6).
- Decision: 2026-12-14 (Decision Z4, split). Parts that stay elsewhere: the executor's open, classification and doubles of old E03 story 7 (story 19.2); the write execution (story 23.2); the read dry run and header errors (story 21.6), so story 22.3 drops its dry-run lines; the golden SQL of old E11 story 7 (story 21.7); the dry-run parts of old E06 stories 4 and 6 (stories 21.8 and 21.9).
- Decision: 2026-12-14 (Decision Z4). Every story ends with a console check on PostgreSQL. Stories 22.1–22.5 are built here, reach review on their unit, golden and API tests, and are done when their console row passes through story 22.6; story 22.6 is visible on its own. The fake dialect pack stays a unit-test seam, never an acceptance surface.
- Decision: 2026-12-14 (Decision Z4, console fixture). Every console check runs against the analyzed PostgreSQL connection `sales-pg`: dialect `postgresql`, server 19.0, the core fixture snapshot, the PostgreSQL pack with a mocked Npgsql driver (the core scripted ADO.NET doubles) and a driver spy.
- Decision: 2026-12-14 (Decision Z2). No release-1 story here cites the system mode, the connection environment, INV-16 or OKR-3: the run bar shows the connection name and dialect only.
- Decision: 2026-12-14 (Decision Z3). PostgreSQL is the release-1 reference dialect; the Firebird reads follow in U9 (story 25.3) and reuse this slice's paging tests.
- Decision: 2026-12-14 (Decision Z5). Release-1 OKRs are OKR-1 and OKR-2; this slice moves OKR-2 through stories 22.2 (120 rows through the mocked driver), 22.4 (1,003 rows with duplicate sort keys, old REQ-13) and 22.5 (OData pages equal GraphQL pages, old REQ-14).
- Decision: 2026-12-12 (Decisions D, E, L). Dry run is `X-Dry-Run`; cursor codes, native binding, empty `in` and `schema-drift` follow E; `orderBy` is a list and `page-size-exceeded` never clamps (L).
- Decision: 2026-12-14 (Decision P5, user). The read path has no write limit; `Limits.MaxWriteRows` applies to writes only (story 23.2). `QueryAsync` reads at most `FetchRows` rows, the page size plus one (story 22.1).
- Decision: 2026-12-14 (validation finding "second spec"). The executor signatures, role table, classification branches, log record and shared fakes live in [13a](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#command-executor); the stories keep their EARS lines and acceptance tables.
- Decision: 2026-12-14 (P1 consolidation; [PostgreSQL design, Errors](../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors)). `42804` maps to `schema-drift` and `42883` stays `database-error`; the PostgreSQL statement error map arrives with story 23.3, so the U6 drift tests stub the pack's error mapper.
- Decision: 2026-12-14 (source: validation report, R5 ownership row). The dry run and the header errors are delivered by story 21.6, `one-root-field-only` and `orderby-invalid` by story 21.2; story 22.3 keeps their rows only as real-run checks.
- Decision: 2026-12-14 (Decision Y1, user). Dry run is an opt-in console toggle, off by default and never turned on by the console; no warning or dialog appears before a real run (story 22.6).
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The playground follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from PostgreSQL's and Npgsql's specifications; verify with unit, golden and mocked-driver tests. A real-database test is opt-in (`[Trait("Category","RealDb")]`), runs only on a DevOps environment the user designates, and removes everything it created; open claims go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never block a story.
- Decision: 2026-12-14 (product owner, sequencing). Build order: 22.1 after 19.2 and 21.4; 22.2 after 22.1 and 21.7; 22.3 after 22.1, 22.2, 21.2, 21.5 and 21.6; 22.4 after 22.3; 22.5 after 22.4, 21.3 and 21.6; 22.6 after 22.3, 22.4, 22.5, 21.8 and 21.9. Stories 22.2 and 22.3 run before the signed cursor codec of story 22.4, so they page with the shared `FakeCursorCodec` or the IR `After` value (their Notes record the assumption).
- Decision: 2026-12-14 (architect r16; sources: [04 read endpoint contract](../../../arch-data-gateway/detail-design/04-odata.md#read-endpoint-contract-r5), [PRD E06](../../../prd-data-gateway/prd-data-gateway.md#e06-read-and-page-postgresql-rows-u6), PRD scope and non-goals). OData `$count` and key-addressed GET are in release-1 read scope: design 04 is the contract, story 22.5 holds both, and the PRD excludes only "Total count by default" (count stays a policy opt-in), never `$count` or key reads. The PRD E06 entry now names both, and E06-REQ-07 gains the Count and By key lines.
- Decision: 2026-12-14 (product owner, Decision Z4 re-cut). Requirement ids renumbered from the old epic-local ids: old core pipeline epic REQ-07 → E06-REQ-01, REQ-08 → E06-REQ-04; old PostgreSQL epic REQ-03 → E06-REQ-02, REQ-05 → E06-REQ-02; old query epic REQ-02 → E06-REQ-03, REQ-03 → E06-REQ-05, REQ-13 → E06-REQ-06, REQ-05 → E06-REQ-07, REQ-14 → E06-REQ-08, REQ-04 → E06-REQ-09, REQ-06 → E06-REQ-10; E06-REQ-04 is the end-to-end read on PostgreSQL (old core REQ-08 part). Old ids not listed are on the product roadmap or belong to another slice.
