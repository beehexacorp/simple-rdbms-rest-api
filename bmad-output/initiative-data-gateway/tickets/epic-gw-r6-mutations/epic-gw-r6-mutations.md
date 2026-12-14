---
type: epic
title: "Integrators write and upsert rows through guarded GraphQL and OData mutation pipelines"
parent: initiative-data-gateway
covers: ["E07", "CAP-11"]
okrs: []
invariants: ["INV-1", "INV-7", "INV-8", "INV-9", "INV-10", "INV-11", "INV-12", "INV-13", "INV-14", "INV-15", "INV-19", "INV-20", "INV-24"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
after: []
status: dropped
refined: true
risk: medium
---

# Integrators write and upsert rows through guarded GraphQL and OData mutation pipelines

> **Dropped 2026-12-14 (Decision Z4).** Superseded by the release-1 slices U1–U9; see the [initiative](../../initiative-data-gateway.md) and the Notes below. Kept as history.

## Description

Integrators create, update, delete and upsert rows of one table with a primary key through `/graphql` mutations and `/odata` key-addressed writes, within one fixed 1,000-row write limit, and developers run them from the console playground on any connection, with no confirmation step (Decision Y1). The epic delivers the dialect-neutral write endpoints and the playground writes on top of the [core pipeline](../epic-gw-core-pipeline/epic-gw-core-pipeline.md); each dialect's DML comes from the Write SQL story of its dialect pack. Epic E07 of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#epic-map), slice R6.

## Outcome

Integrators write and upsert Firebird rows (then each dialect as its pack lands) through GraphQL and OData, while unbounded writes, views, tables without a primary key and writes over 1,000 rows are refused.

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`.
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

PRD trace: CAP-11, INV-1, INV-7, INV-8, INV-9, INV-10, INV-11, INV-12, INV-13, INV-14, INV-15, INV-19, INV-20, INV-24 (former FR-21, FR-22, FR-24, FR-25, FR-36, NFR-01, NFR-02, NFR-03, NFR-05, NFR-06; [requirement id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-01 — GraphQL mutations:** WHEN `/graphql` receives one `createX`, `updateX`, `deleteX` or `upsertX` field, the gateway shall run it through the core pipeline in one transaction.
- **REQ-01 — Bounded writes:** IF `updateX` or `deleteX` has an empty filter, THEN the gateway shall refuse it with `unbounded-write`.
- **REQ-01 — Insert limit:** IF `createX` carries more than 1,000 items, THEN the gateway shall answer 400 `write-limit-exceeded` before any driver call.
- **REQ-01 — Affected-row limit:** IF `updateX`, `deleteX` or `upsertX` affects more than 1,000 rows, THEN the gateway shall roll back and answer 400 `write-limit-exceeded`.
- **REQ-01 — Upsert as insert:** WHEN `upsertX` omits a single-column identity primary key, the gateway shall insert the row and let the database generate the key.
- **REQ-01 — GraphQL dry run:** WHEN a mutation carries `X-Dry-Run: true`, the gateway shall return its statements without any target call.
- **REQ-02 — OData writes:** WHEN `/odata` receives a POST, or a PATCH, PUT or DELETE by key, the gateway shall run it through the core pipeline in one transaction.
- **REQ-02 — OData write limit:** IF a PATCH, PUT or DELETE affects more than 1,000 rows, THEN the gateway shall roll back and answer 400 `write-limit-exceeded`.
- **REQ-02 — OData dry run:** WHEN an OData write carries `X-Dry-Run: true`, the gateway shall return its statements without any target call.
- **REQ-04 — Playground writes:** WHEN a developer runs a mutation or an OData write with Dry run off, the playground shall send it at once on any connection, with Dry run an opt-in toggle that is off by default.
- **REQ-04 — No confirmation:** The playground shall add no confirmation step, typed name, preflight or cancel path to a write; the environment badge is display only (Decision Y1).

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Create, update, delete and upsert rows through /graphql](../epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md) | Mutation endpoint, payload, guards, write limit, identity keys, dry run | REQ-01 | INV-1, INV-8, INV-9, INV-10, INV-11, INV-12, INV-13, INV-14, INV-15, INV-19, INV-20 | none |
| **2** [Write rows by key through /odata (POST, PATCH, PUT, DELETE)](../epic-gw-u7-write-postgresql-rows/tickets/story-odata-key-writes.md) | POST, PATCH, PUT (upsert), DELETE by key; OData statuses, `Location`, write limit, dry run | REQ-02 | INV-7, INV-9, INV-11, INV-12, INV-13, INV-14, INV-15, INV-19, INV-20 | none |
| **4** [Run mutations and OData writes from the playground](../epic-gw-u7-write-postgresql-rows/tickets/story-run-mutations-and-odata-writes-from-the-playground.md) | OData method, body and write headers, opt-in dry run, write results and errors, no confirmation | REQ-04 | INV-15, INV-19, INV-24 | none |

Each dialect's DML and upsert statement live in the Write SQL story of its dialect pack, in Decision O1 order: [Firebird](../epic-gw-dialect-firebird/epic-gw-dialect-firebird.md) → [SAP SQL Anywhere](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md) → [PostgreSQL](../epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md) → [MySQL](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mysql/epic-gw-dialect-mysql.md) → [MariaDB](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md) → [SQL Server 2012+](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/epic-gw-dialect-sql-server.md) → [SQL Server 2008](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server-2008/epic-gw-dialect-sql-server-2008.md); [Oracle](../../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-oracle/epic-gw-dialect-oracle.md) is a placeholder.

## Done when

- Every story's Verify line passes in the default test command, which needs no database (INV-26).
- A create of 1,001 items, and an update, delete or upsert that affects 1,001 rows, answer 400 `write-limit-exceeded` with `limit` and `affected` and leave the data unchanged; 1,000 rows pass (INV-8, INV-9).
- Unbounded writes, views and tables without a primary key are refused (INV-10, INV-11).
- With [Write SQL and errors for Firebird](../epic-gw-u9-firebird-end-to-end/tickets/story-write-sql-firebird.md) in the registry, the playground creates, updates, upserts and deletes a Firebird row on a production connection with no confirmation step (mocked driver in CI).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: MCP mutate tools under the system-mode rule (E08); update or delete by filter on OData (AD-9); ETags, `$batch` and deep insert; idempotency keys (Decision Y4: not supported in this phase).
- Non-goal: a per-connection write limit other than 1,000 rows, and any upper bound on it (deferred by Decision P5, PRD OQ-1).
- Non-goal: audit, telemetry, rate limit, blacklist, IAM (a later plan).
- Touch point: core validator, translators, write generator, executor and the write limit — consumed through the pipeline; owner: epic-gw-core-pipeline.
- Touch point: `/graphql` and `/odata` read endpoints and the playground — extended; owner: epic-gw-r5-query.
- Touch point: mutation SDL, context resolver and dry run — consumed; owner: epic-gw-r4-schema-and-monitoring (story 2).
- Touch point: each dialect's DML, upsert form and error numbers — consumed through the registry; owner: the Write SQL story of each dialect pack.

## References

- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#epic-map), sections Invariants, E07
- parent — [initiative-data-gateway.md](../../initiative-data-gateway.md), sections Capabilities, Invariants, Notes
- design — [01-connections.md](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), section Write limit and policy limits (Decision P5)
- design — [02-query-ir-and-dialects.md](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), sections Validator rules, Upsert contract
- design — [03-graphql.md](../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6), sections Upsert (R6), Mutation endpoint contract (R6), Dry run
- design — [04-odata.md](../../../arch-data-gateway/detail-design/04-odata.md#write-endpoint-contract-r6), sections Endpoints, Write endpoint contract (R6)
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground-writes-r6), sections Playground, Playground writes (R6)
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry
- design — [13-core-pipeline-and-dialect-packs.md](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#notes), section Notes
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#decisions-log), sections Decisions log, Delivery slices, Testing policy

## Notes

- Decision: 2026-12-14 (Decisions N3, O3, P1; history). This epic replaces former S6. Story 3 (upsert contract) moved to the core pipeline and stories 5–9 to the dialect packs; their ids and REQ-03, REQ-05 to REQ-09 are not reused (`next_id = 10`). MCP mutate tools moved to E08.
- Decision: 2026-12-14 (user scope; Decision N3). R6 keeps its three stories (GraphQL endpoint, OData endpoint, playground): the user scoped the re-slicing to R1, R3 and R4. The split stays because each story is verifiable end to end on its own, and the playground story is the console surface of both endpoints.
- Decision: 2026-12-14 (source: PRD Epic map E07; initiative Epic map, E03 row; 13 Plan impact). Stories 1 and 2 stay in this epic as endpoint stories; only their contract parts moved to the core pipeline.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). One fixed 1,000-row write limit for insert, update, delete and upsert: a create over 1,000 items is refused before any driver call; an update, delete or upsert over 1,000 affected rows is rolled back; both answer `write-limit-exceeded` with `limit` and `affected`. No per-connection limit and no upper bound (PRD OQ-1).
- Decision: 2026-12-14 (Decision P3 and its clarification, user). An identity key is generated when omitted and stored as given when supplied; an upsert that omits a single-column identity primary key acts as an insert; a missing non-identity key stays `validation-failed`.
- Decision: 2026-12-14 (Decision P5 item 2, implementing P4 item 3). A supplied `0` key is pack behavior, owned by the MySQL and MariaDB Write SQL stories; the endpoints state no requirement for it.
- Decision: 2026-12-14 (source: 04, section Example). OData `key-not-found` follows the affected-row count, so the MySQL and MariaDB Connect stories keep found rows (`UseAffectedRows=false`); the MariaDB Connect story receives this handoff.
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The playground writes follow the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 Playground](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (Decisions N4 and O2). Stories are accepted on the core fake dialect pack, scripted drivers and golden SQL; a missing database environment never blocks a story; open real-database claims go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md).
- Decision: 2026-12-14 (source: core epic Notes and core story 6). The 2026-12-12 gaps are closed: `RETURNING` and SQL Server `OUTPUT` belong to the dialect packs, `schema-drift` on writes is tested in stories 1 and 2, and idempotency is settled by Decision Y4.
- Decision: 2026-12-14 (product owner, sequencing). The Firebird console acceptance is a `Done when` check, not an `after`, so no story waits on a dialect pack.
- Waits on core 3.2, 3.3, 3.6, 3.7, 3.8 and R5 6.2 (story 1), core 3.4, 3.6, 3.7, 3.8 and R5 6.5 (story 2), R5 6.4 and 6.6 (story 4) because: the endpoints call the core guards, write SQL and transaction and extend the R5 endpoints and playground; E05 5.2 (mutation SDL, dry run) is reached through R5 6.2 and 6.5.
- Decision: 2026-12-14 (Decision Y4, architect R&D; closes validation report S7). Create idempotency is not supported in this phase: `createX` and OData POST are not idempotent (RFC 9110 §9.2.2), OData 4.01 defines no create idempotency (§11.4.2), and the gateway ignores an `Idempotency-Key` header; clients read by key before retrying a create (stories 1 and 2).
- Decision: 2026-12-14 (Decision Y2, architect R&D; [04 Conditional requests](../../../arch-data-gateway/detail-design/04-odata.md#conditional-requests-if-match-and-if-none-match)). `If-Match` and `If-None-Match` are evaluated as a service without ETags: `If-Match: *` passes when the row exists, an entity-tag `If-Match` answers 412, `If-None-Match: *` on an existing row answers 412 (304 on GET), and 428 never occurs; PUT with `If-Match: *` only updates and PUT with `If-None-Match: *` only inserts (story 2).
- Decision: 2026-12-14 (Decision Y3, architect R&D; [04 Errors](../../../arch-data-gateway/detail-design/04-odata.md#errors)). The OData `write-limit-exceeded` error carries `limit` and `affected` as the instance annotations `@beehexa.limit` and `@beehexa.affected` of the error object (story 2).
- Decision: 2026-12-14 (Decision Y1, user). No confirmation step for any write in the playground: no dialog, typed name, dry-run preflight, cancel path or Dry run re-check; Dry run is opt-in and off by default (story 4).
- Decision: 2026-12-14 (Decision Y12, user: "put/post là 201 để thể hiện là đã làm gì đó"; closes the open question on the OData `PUT` status; [04 Write endpoint contract](../../../arch-data-gateway/detail-design/04-odata.md#write-endpoint-contract-r6)). Every successful OData `PUT` and `POST` answers 201 with `Location` and the entity, whether the row was inserted or replaced; `Prefer: return=minimal` keeps 204. 201 on a replace departs from RFC 9110 §9.3.4 (200 or 204) by user choice; GraphQL `upsertX` is unchanged (story 2).
- Dropped: 2026-12-14 (Decision Z4, user; Decisions Z2 and Z3). This epic is superseded by the UI-visible slices U1–U9 (initiative epics 17–25). Its stories moved with `tickets.py move` (old story → new ref): 1 → 23.4, 2 → 23.5, 4 → 23.6. The epic file is kept unchanged below as history; the requirements now live in the U-slice epics.
