---
type: epic
title: "Developers create, update, delete and upsert PostgreSQL rows through GraphQL and OData from the playground"
parent: initiative-data-gateway
covers: ["E07", "CAP-11", "CAP-9", "CAP-13"]
okrs: []
invariants: ["INV-1", "INV-3", "INV-4", "INV-6", "INV-7", "INV-8", "INV-9", "INV-10", "INV-11", "INV-12", "INV-13", "INV-14", "INV-15", "INV-19", "INV-20", "INV-24"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md
after: []
refined: true
risk: high
---

# Developers create, update, delete and upsert PostgreSQL rows through GraphQL and OData from the playground

## Description

Integrators create, update, delete and upsert rows of one PostgreSQL table with a primary key through `/graphql` mutations and `/odata` key-addressed writes, within one fixed 1,000-row write limit; developers run the same writes from the console playground on any connection with no confirmation step (Decision Y1), or preview their write SQL with Dry run on. This slice builds the base write and upsert generator, the write half of the command executor, the PostgreSQL Write SQL and error map, both write endpoints and the playground writes. Slice U7 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices); E07 of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#e07-write-postgresql-rows-from-the-playground-u7).

## Outcome

On the analyzed PostgreSQL connection `sales-pg`, a developer runs `createOrders`, `updateOrders`, `deleteOrders` and `upsertOrders` or an OData POST, PATCH, PUT or DELETE from the playground and sees the result at once; with **Dry run** on, the same write shows its PostgreSQL `INSERT`, `UPDATE`, `DELETE` or `ON CONFLICT` SQL and parameter types without a database call; a write over 1,000 rows shows `write-limit-exceeded` with `limit` and `affected`.

## OKRs

None. This slice moves no release-1 OKR directly (PRD [E07](../../../prd-data-gateway/prd-data-gateway.md#e07-write-postgresql-rows-from-the-playground-u7)).

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-3 — One table, no raw SQL:** The gateway shall execute only SQL that the core pipeline compiles from a single-table request.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-8 — Insert write limit (Decision P5):** IF an insert carries more than 1,000 rows, THEN the gateway shall reject the insert with `write-limit-exceeded` before it generates any SQL.
- **INV-9 — Affected-row write limit (Decision P5):** IF an update, delete or upsert affects more than 1,000 rows, THEN the gateway shall roll back that write.
- **INV-10 — Bounded writes:** IF a GraphQL update or delete has an empty filter, THEN the gateway shall refuse the write with `unbounded-write`.
- **INV-11 — Read-only views:** IF a write targets a view or a table without a primary key, THEN the gateway shall refuse the write.
- **INV-12 — Generated identity keys (Decision P3):** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys (Decision P3):** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-14 — Refused key override:** IF the database refuses a supplied identity key, THEN the gateway shall answer `identity-override-denied` (403).
- **INV-15 — Dry run:** IF a request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without any call to the target database.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.

## Requirements

PRD trace: E07; CAP-11 (GraphQL and OData writes, playground writes), CAP-9 (write and upsert generator, write execution, error mapping), CAP-13 (PostgreSQL Write SQL and errors); INV-1, INV-3, INV-4, INV-6, INV-7, INV-8, INV-9, INV-10, INV-11, INV-12, INV-13, INV-14, INV-15, INV-19, INV-20, INV-24 ([PRD E07](../../../prd-data-gateway/prd-data-gateway.md#e07-write-postgresql-rows-from-the-playground-u7), [id map](../../../prd-data-gateway/requirement-id-map.md)). Each line is detailed in its story.

- **E07-REQ-01 — Write generator:** WHEN a validated insert, update, delete or upsert reaches the base generator, the generator shall build its statements through the pack's write form.
- **E07-REQ-01 — Generated identity:** WHEN an insert or upsert row omits an identity key, the generator shall leave the key to the database.
- **E07-REQ-01 — Supplied identity:** WHEN an insert or upsert row supplies an identity key, the generator shall write the supplied value.
- **E07-REQ-01 — Upsert as insert:** WHEN an upsert row omits a single-column identity primary key, the generator shall render the pack's Insert form.
- **E07-REQ-02 — Write execution:** WHEN `ExecuteAsync` runs a compiled write, the executor shall run every statement in one transaction and commit once.
- **E07-REQ-02 — Affected-row limit:** IF an update, delete or upsert affects more than 1,000 rows, THEN the executor shall roll back and return `write-limit-exceeded` with `limit` and `affected`.
- **E07-REQ-02 — Write failure:** IF any write statement fails or times out, THEN the executor shall roll back and return the classified error with no value.
- **E07-REQ-03 — PostgreSQL write SQL:** WHEN a validated write targets PostgreSQL, the dialect pack shall make the core generator emit parameterized DML with `RETURNING`.
- **E07-REQ-03 — PostgreSQL upsert:** WHEN an upsert targets PostgreSQL, the dialect pack shall render `INSERT … ON CONFLICT (keys)`, never `MERGE`.
- **E07-REQ-04 — PostgreSQL statement errors:** IF the driver reports a constraint, drift or timeout SQLSTATE, THEN the PostgreSQL pack shall return its registry code with no driver text.
- **E07-REQ-05 — GraphQL mutations:** WHEN `/graphql` receives one `createX`, `updateX`, `deleteX` or `upsertX` field, the gateway shall run it through the core pipeline in one transaction.
- **E07-REQ-05 — Bounded writes:** IF `updateX` or `deleteX` has an empty filter, THEN the gateway shall refuse it with `unbounded-write`.
- **E07-REQ-05 — Insert limit:** IF `createX` carries more than 1,000 items, THEN the gateway shall answer 400 `write-limit-exceeded` before any driver call.
- **E07-REQ-05 — GraphQL dry run:** WHEN a mutation carries `X-Dry-Run: true`, the gateway shall return its statements without any target call.
- **E07-REQ-06 — End to end on PostgreSQL:** WHEN equivalent GraphQL and OData writes execute with the PostgreSQL pack, the pipeline shall send byte-identical commands and commit once.
- **E07-REQ-07 — OData writes:** WHEN `/odata` receives a POST, or a PATCH, PUT or DELETE by key, the gateway shall run it through the core pipeline in one transaction.
- **E07-REQ-07 — OData write limit:** IF a PATCH, PUT or DELETE affects more than 1,000 rows, THEN the gateway shall roll back and answer 400 `write-limit-exceeded`.
- **E07-REQ-07 — OData dry run:** WHEN an OData write carries `X-Dry-Run: true`, the gateway shall return its statements without any target call.
- **E07-REQ-08 — Playground writes:** WHEN a developer runs a mutation or an OData write with Dry run off, the playground shall send it at once on any connection.
- **E07-REQ-08 — No confirmation:** The playground shall add no confirmation step, typed name, preflight or cancel path to a write (Decision Y1).
- **E07-REQ-08 — Write limit display:** WHEN a write answers `write-limit-exceeded`, the playground shall show its `limit` and `affected` values.
- **E07-REQ-09 — Write SQL preview:** WHEN a dry-run write answers, the playground shall show each statement's PostgreSQL SQL with parameter names and types and no value.
- **E07-REQ-09 — No write part:** IF the connection's dialect pack has no Write part, THEN the gateway shall answer a mutation dry run with 501 `dialect-write-not-available`.

## Story Coverage Matrix

Build order: 23.1, 23.2, 23.3, 23.4, 23.5, 23.6 (table order of [tickets.toml](tickets/tickets.toml)).

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **23.1** [Generate write and upsert SQL in the base SqlGenerator](tickets/story-generate-write-sql.md) | Base write generator: write shapes, identity keys, upsert as insert, ReselectByKey plan, write goldens W1–W16; accepted through 23.6 (two-item `INSERT … RETURNING` preview) | E07-REQ-01 | INV-1, INV-4, INV-12, INV-13 | none |
| **23.2** [Execute writes in the CommandExecutor](tickets/story-execute-writes-in-the-commandexecutor.md) | `ExecuteAsync`: one transaction, role table, key-bound runs, affected-row limit, rollback, command log; accepted through 23.6 (`write-limit-exceeded` 1000 / 1001) | E07-REQ-02 | INV-6, INV-7, INV-9, INV-19 | none |
| **23.3** [Write SQL and errors for PostgreSQL](tickets/story-write-sql-postgresql.md) | PostgreSQL Write part: DML with `RETURNING`, `ON CONFLICT` upsert, `OVERRIDING SYSTEM VALUE`, SQLSTATE map; accepted through 23.6 (upsert preview, `unique-violation`) | E07-REQ-03, E07-REQ-04 | INV-1, INV-4, INV-12, INV-13, INV-15, INV-19 | none |
| **23.4** [Create, update, delete and upsert rows through /graphql](tickets/story-graphql-create-update-delete.md) | Mutation endpoint, payload, guards, write limit, identity keys, dry run, end-to-end write on the PostgreSQL pack; accepted through 23.6 (`affectedRows` 1, `unbounded-write`) | E07-REQ-05, E07-REQ-06 | INV-1, INV-3, INV-4, INV-8, INV-9, INV-10, INV-11, INV-12, INV-13, INV-14, INV-15, INV-19, INV-20 | none |
| **23.5** [Write rows by key through /odata (POST, PATCH, PUT, DELETE)](tickets/story-odata-key-writes.md) | POST, PATCH, PUT (upsert), DELETE by key; OData statuses, `Location`, conditional headers, write limit, dry run; accepted through 23.6 (204, 201 with `Location`, `write-limit-exceeded`) | E07-REQ-07 | INV-7, INV-9, INV-11, INV-12, INV-13, INV-14, INV-15, INV-19, INV-20 | none |
| **23.6** [Run mutations and OData writes from the playground](tickets/story-run-mutations-and-odata-writes-from-the-playground.md) | OData method, body and write headers, opt-in dry run with the write SQL preview, write results and errors, mutation dry run guards, no confirmation | E07-REQ-08, E07-REQ-09 | INV-15, INV-19, INV-24 | none |

## Done when

- In the console playground on the analyzed PostgreSQL connection `sales-pg` (mocked Npgsql driver, no database) with **Dry run** off, a `createOrders` mutation is sent as exactly one request with no dialog and shows `affectedRows` 1 and the item; `PATCH orders(7)` shows 204, and `PUT orders(9)` with `If-None-Match: *` shows 201 with its `Location` (stories 23.4, 23.5, 23.6).
- With **Dry run** on, a two-item `createOrders` shows one PostgreSQL `INSERT … VALUES (…), (…) RETURNING …` and `upsertOrders` shows `INSERT … ON CONFLICT ("id") DO UPDATE SET … RETURNING …`, each with parameter names and types, no value and zero target calls (stories 23.1, 23.3, INV-15, INV-19).
- An update scripted to affect 1,001 rows shows `write-limit-exceeded` with limit 1000 and affected 1001 and is rolled back, one scripted to affect 1,000 rows shows `affectedRows` 1000, and a create of 1,001 items is refused before any driver call (stories 23.2, 23.4, INV-8, INV-9).
- `deleteOrders(filter:{})` shows `unbounded-write`, a write on a view or a table without a primary key is refused, and a create scripted to fail with `23505` shows `unique-violation` with no value (INV-10, INV-11, story 23.3).
- Every story's Verify line passes; the default test command runs every unit, golden and API test with no database (INV-26), and the fake dialect pack appears only in unit tests, never in a console acceptance (Decision Z4).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the story 17.1 architecture test.

## Boundaries

- Non-goal (roadmap, Decision Z2): MCP mutate tools under the system-mode rule, the system mode and the connection environment, so no environment badge in the run bar ([MCP agent access](../../../../docs/ProductRoadmap.md#mcp-agent-access)).
- Non-goal (roadmap, Decision Z3): the Write SQL of SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and SQL Server 2008, with their `0`-key and found-rows rules; Oracle is set aside.
- Non-goal: update or delete by filter on OData (AD-9); ETags, `$batch` and deep insert; idempotency keys (Decision Y4); undo; a policy edit form (Decision Y8).
- Non-goal: a per-connection write limit other than 1,000 rows (Decision P5; [Product Roadmap](../../../../docs/ProductRoadmap.md)).
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests or connections (deferred to a later plan, decision 2026-12-12).
- Touch point: neutral contracts, `Limits.MaxWriteRows`, the executor's open and classification branches and the scripted ADO.NET doubles — extended; owner: stories 19.1 and 19.2.
- Touch point: the validator (insert limit, bounded writes, read-only targets), translators, read generator, golden harness, dry-run pipeline and mutation SDL — consumed; owners: stories 21.1–21.6.
- Touch point: the PostgreSQL pack's Connect (story 19.4), Read part (story 21.7) and type mapper (story 22.2) — extended with the Write part by story 23.3.
- Touch point: the read executor, the `/graphql` and `/odata` read endpoints and the playground real run — extended; owners: stories 22.1, 22.3, 22.5 and 22.6.
- Touch point: the Firebird Write SQL (story 25.4) follows the PostgreSQL Write SQL and reuses the write goldens and the playground writes; open real-database write claims go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#1--postgresql) (story 25.6).

## References

- parent — [initiative-data-gateway](../../initiative-data-gateway.md), sections Capabilities, Invariants, Notes
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#e07-write-postgresql-rows-from-the-playground-u7), sections Invariants, E07
- architecture — [arch-data-gateway.md](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), sections Delivery slices (U7), Decisions log (Z2–Z5), [Testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)
- design — [13-core-pipeline-contracts.md](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#base-sql-generator-writes), sections Base SQL generator: writes, Write statement rendering, ReselectByKey plan, Command executor, Read and write execution
- design — [01-connections.md](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit and policy limits (Decision P5)
- design — [02-query-ir-and-dialects.md](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), sections Validator rules, Upsert contract
- design — [03-graphql.md](../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6), sections Upsert (R6), Mutation endpoint contract (R6), Dry run, Error mapping
- design — [04-odata.md](../../../arch-data-gateway/detail-design/04-odata.md#write-endpoint-contract-r6), sections Write endpoint contract (R6), Conditional requests, Errors
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-writes-r6), sections Playground, Playground writes (R6)
- design — [dialects/postgresql.md](../../../arch-data-gateway/detail-design/dialects/postgresql.md#write-forms), sections Write forms, Errors, Generated SQL examples
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, re-cut; [spine Delivery slices](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices)). New epic for slice U7 (PRD E07, initiative epic 23). It absorbs old E03 story 6 (23.1), the write execution of old E03 story 7 (new story 23.2), old E11 story 8 (23.3), old E07 story 1 with the end-to-end write of old E03 story 8 (23.4), old E07 story 2 (23.5) and old E07 story 4 with the mutation dry run of old E05 story 2 (23.6).
- Decision: 2026-12-14 (Decision Z4, split). Parts that stay elsewhere: the executor's open, classification and doubles of old E03 story 7 (story 19.2) and its read execution (story 22.1); the read dry run and the mutation SDL of old E05 story 2 (story 21.6); the end-to-end read of old E03 story 8 (story 22.3).
- Decision: 2026-12-14 (Decision Z4). Every story ends with a console check on PostgreSQL. Stories 23.1–23.5 are built here, reach review on their unit, golden and API tests, and are done when their console row passes through story 23.6; story 23.6 is visible on its own. The fake dialect pack stays a unit-test seam, never an acceptance surface.
- Decision: 2026-12-14 (Decision Z4, console fixture). Every console check runs against the analyzed PostgreSQL connection `sales-pg` (dialect `postgresql`, server 19.0, the core fixture snapshot, writes allowed) and `sales-pg-readonly` (policy forbids writes), with the PostgreSQL pack and a mocked Npgsql driver.
- Decision: 2026-12-14 (Decision Z2, user). MCP, the system mode and the connection environment are roadmap: the playground run bar shows the connection name and dialect only, with no environment badge; old E07 story 3 (MCP mutate tools) is in the roadmap container.
- Decision: 2026-12-14 (Decision Z3). PostgreSQL is the release-1 reference dialect: its Write SQL (story 23.3) no longer waits on the SAP SQL Anywhere pack; the Firebird Write SQL (story 25.4) follows in U9. The MySQL and MariaDB `0`-key and found-rows rules move to the roadmap with their packs.
- Decision: 2026-12-14 (Decision Z5). Release-1 OKRs are OKR-1 and OKR-2; this slice moves neither directly (PRD E07).
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). One fixed 1,000-row write limit for insert, update, delete and upsert: a create over 1,000 items is refused before any driver call (story 21.1, surfaced by stories 23.4 and 23.5); an update, delete or upsert over 1,000 affected rows is rolled back by the executor (story 23.2); both answer `write-limit-exceeded` with `limit` and `affected`. No per-connection limit.
- Decision: 2026-12-14 (Decision P3 and its clarification, user). An identity key is generated when omitted and stored as given when supplied; an upsert that omits a single-column identity primary key acts as an insert; a missing non-identity key stays `validation-failed`; PostgreSQL writes `OVERRIDING SYSTEM VALUE` only for a supplied `GENERATED ALWAYS` key (story 23.3).
- Decision: 2026-12-14 (validation finding "second spec"). Write shapes, the ReselectByKey plan, the executor role table and the shared fakes live in [13a](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#base-sql-generator-writes); the stories keep their EARS lines and acceptance tables.
- Decision: 2026-12-14 (P1 consolidation; [PostgreSQL design, Errors](../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors)). `42804` maps to `schema-drift` and `42883` stays `database-error`; `RETURNING` belongs to the PostgreSQL pack (story 23.3).
- Decision: 2026-12-14 (Decision Y1, user). No confirmation step for any write in the playground: no dialog, typed name, dry-run preflight, cancel path or Dry run re-check; Dry run is opt-in and off by default (story 23.6).
- Decision: 2026-12-14 (Decision Y2, architect R&D; [04 Conditional requests](../../../arch-data-gateway/detail-design/04-odata.md#conditional-requests-if-match-and-if-none-match)). `If-Match` and `If-None-Match` are evaluated as a service without ETags; PUT with `If-Match: *` only updates and PUT with `If-None-Match: *` only inserts (story 23.5).
- Decision: 2026-12-14 (Decision Y3, architect R&D; [04 Errors](../../../arch-data-gateway/detail-design/04-odata.md#errors)). The OData `write-limit-exceeded` error carries `limit` and `affected` as the instance annotations `@beehexa.limit` and `@beehexa.affected` (stories 23.5 and 23.6).
- Decision: 2026-12-14 (Decision Y4, architect R&D; closes validation report S7). Create idempotency is not supported in this phase: `createX` and OData POST are not idempotent, the gateway ignores an `Idempotency-Key` header, and the playground never retries a write by itself (stories 23.4, 23.5, 23.6).
- Decision: 2026-12-14 (Decision Y12, user; [04 Write endpoint contract](../../../arch-data-gateway/detail-design/04-odata.md#write-endpoint-contract-r6)). Every successful OData `PUT` and `POST` answers 201 with `Location` and the entity, whether the row was inserted or replaced; `Prefer: return=minimal` keeps 204 (story 23.5).
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The playground writes follow the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from PostgreSQL's and Npgsql's specifications; verify with unit, golden and mocked-driver tests. A real-database test is opt-in (`[Trait("Category","RealDb")]`), runs only on a DevOps environment the user designates, and removes everything it created; open claims go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never block a story.
- Decision: 2026-12-14 (product owner, sequencing). Build order: 23.1 after 21.2 and 21.4; 23.2 after 23.1 and 22.1; 23.3 after 23.1, 23.2, 21.7 and 22.2; 23.4 after 23.1–23.3, 21.1, 21.2, 21.5 and 22.3; 23.5 after 23.1–23.3, 21.3, 21.5 and 22.5; 23.6 after 23.4, 23.5 and 22.6.
- Decision: 2026-12-14 (architect r16; source: [13a read and write execution](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#read-and-write-execution)). `database-error` carries the extension `sqlState` from `IErrorMapper.SqlStateOf`, as story 23.2 and the PostgreSQL and Firebird designs say; [03 error mapping](../../../arch-data-gateway/detail-design/03-graphql.md#error-mapping) is aligned, and story 23.4 checks `sqlState = 40001`.
- Decision: 2026-12-14 (product owner, Decision Z4 re-cut). Requirement ids renumbered from the old epic-local ids: old core pipeline epic REQ-06 → E07-REQ-01, REQ-07 → E07-REQ-02, REQ-08 → E07-REQ-06; old PostgreSQL epic REQ-04 → E07-REQ-03, REQ-06 → E07-REQ-04; old mutations epic REQ-01 → E07-REQ-05, REQ-02 → E07-REQ-07, REQ-04 → E07-REQ-08; old schema and monitoring epic REQ-02 → E07-REQ-09; E07-REQ-06 is the end-to-end write (old core REQ-08 part) and E07-REQ-09 the mutation dry run (old schema REQ-02 part). Old ids not listed are on the product roadmap or belong to another slice.
