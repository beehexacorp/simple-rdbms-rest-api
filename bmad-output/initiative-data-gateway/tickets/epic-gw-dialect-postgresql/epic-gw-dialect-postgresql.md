---
type: epic
title: "PostgreSQL dialect pack"
parent: initiative-data-gateway
covers: ["E11", "CAP-13", "CAP-7", "CAP-10", "CAP-11"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-7", "INV-12", "INV-13", "INV-15", "INV-19"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
after: []
status: dropped
refined: true
risk: high
---

# PostgreSQL dialect pack

> **Dropped 2026-12-14 (Decision Z4).** Superseded by the release-1 slices U1–U9; see the [initiative](../../initiative-data-gateway.md) and the Notes below. Kept as history.

## Description

The PostgreSQL dialect pack is the only PostgreSQL-specific code; it plugs into the dialect-neutral [core pipeline](../epic-gw-core-pipeline/epic-gw-core-pipeline.md), so PostgreSQL databases connect, analyze, read and write through the same GraphQL and OData paths as every other dialect (Decision P1). It is third in the dialect order, after Firebird and SAP SQL Anywhere (Decision O1).

## Outcome

A developer connects, analyzes, reads and writes a PostgreSQL 19 database, or a supported 18 or 12 server, through GraphQL and OData, and every generated statement equals its golden PostgreSQL SQL with parameters only.

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail, verified by tests.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-2 | Paging with no duplicate or skipped rows | The legacy API has no cursor paging | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once | Golden seek SQL per dialect with mocked drivers; same-rows checks on real databases go to the Real-DB claims list | 7 |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-12 — Generated identity keys:** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys:** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-15 — Dry run:** IF a request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without any call to the target database.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.

## Requirements

PRD trace: CAP-13, CAP-7, CAP-10, CAP-11, OKR-2, INV-1, INV-2, INV-4, INV-6, INV-7, INV-12, INV-13, INV-15, INV-19 (former FR-07, FR-12, FR-14–FR-17, FR-21–FR-23, FR-25, FR-36, NFR-01, NFR-02, NFR-04, NFR-08, NFR-11; [PRD](../../../prd-data-gateway/prd-data-gateway.md), [id map](../../../prd-data-gateway/requirement-id-map.md)). Former NFR-14 (INV-26, INV-27) is the testing policy in Done when.

- **REQ-01 — Connect PostgreSQL:** WHEN a developer tests a PostgreSQL connection string, the dialect pack shall return the server version and capabilities or a categorized connect error.
- **REQ-02 — Analyze PostgreSQL:** WHEN an analyze run reads a PostgreSQL database, the dialect pack shall map its catalog and native types into the normalized snapshot.
- **REQ-03 — Read SQL:** WHEN a validated select QueryIR targets PostgreSQL, the dialect pack shall make the core base generator emit one parameterized PostgreSQL `SELECT`.
- **REQ-04 — Write SQL:** WHEN a validated write QueryIR targets PostgreSQL, the dialect pack shall make the core base generator emit parameterized DML with its returned-row strategy.
- **REQ-05 (OKR-2) — Golden seek SQL:** WHEN CI runs, the PostgreSQL read goldens shall fix the exact seek SQL that returns each row once across pages.
- **REQ-06 — Statement errors:** IF the PostgreSQL driver reports a statement error, THEN the dialect pack shall map it to a registry code without exposing values.

PRD trace per requirement: REQ-01 → CAP-13, INV-7, INV-19; REQ-02 → CAP-7, CAP-13, INV-1, INV-7, INV-19; REQ-03 → CAP-10, INV-1, INV-2, INV-4, INV-6, INV-15, INV-19; REQ-04 → CAP-11, INV-1, INV-4, INV-12, INV-13, INV-15; REQ-05 → OKR-2, CAP-10; REQ-06 → CAP-11, INV-19.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **6** [Connect to PostgreSQL](../epic-gw-u3-connect-to-postgresql/tickets/story-developers-test-a-postgresql-connection-string-from-the-connect-sheet.md) | A developer tests a PostgreSQL connection string from the console Connect sheet; the server is recognized with its capabilities, or a categorized error returns | REQ-01 | INV-7, INV-19 | none |
| **1** [Analyze PostgreSQL](../epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-postgresql-database-and-see-its-schema.md) | A developer analyzes a PostgreSQL database into a snapshot with typed or unsupported columns; the drift check gets a stable fingerprint | REQ-02 | INV-1, INV-7, INV-19 | none |
| **7** [Read SQL for PostgreSQL](../epic-gw-u5-preview-postgresql-sql/tickets/story-read-sql-postgresql.md) | A developer reads and pages a PostgreSQL table through GraphQL or OData with the same golden `SELECT`, each row once | REQ-03, REQ-05 | INV-1, INV-2, INV-4, INV-6, INV-15, INV-19 | OKR-2 |
| **8** [Write SQL and errors for PostgreSQL](../epic-gw-u7-write-postgresql-rows/tickets/story-write-sql-postgresql.md) | A developer creates, updates, deletes and upserts PostgreSQL rows through GraphQL or OData with the same golden DML; driver errors become registry codes | REQ-04, REQ-06 | INV-1, INV-4, INV-12, INV-13, INV-15, INV-19 | none |

Rows are in build order; story numbers are permanent ids.

## Done when

- Every story's Verify line passes in CI on golden SQL and mocked drivers, and the default test command runs without any database (INV-26).
- OKR-2: the PostgreSQL read goldens fix the row-value and OR-expanded seek SQL on 19, 18 and 12, and 120 mocked rows page with no repeat or gap (story 7).
- Every generated PostgreSQL statement carries values only as parameters (INV-1) and equals its golden byte for byte (INV-4).
- PostgreSQL writes obey the fixed 1,000-row write limit through the core rule (INV-8, INV-9; Decision P5), proven by core stories 2 and 7; the pack adds no limit.
- The console journey on PostgreSQL (connect, analyze, browse the SDL and `$metadata` tabs, page in GraphQL and OData mode, write through the playground) is Real-DB claim `R7-CON-PG` in the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#1--postgresql); it runs only on a DevOps environment the user designates and does not block this epic (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: the dialect-neutral translators, validator, base generator, executor and golden harness (core pipeline); endpoints, cursor codec, playground and SDL/CSDL generators (R3–R6); MCP tools (R7).
- Non-goal: the 1,000-row write limit, a core rule (Decision P5); per-connection write caps and any ceiling (deferred, PRD OQ-1).
- Non-goal: audit, telemetry, rate limit, blacklist, IAM integration and secure requests and connections (deferred to a later plan, decision 2026-12-12).
- Non-goal: legacy service changes; any task that installs or administers a database server (Decision O2).
- Touch point: Npgsql 10.0.4 — consumed as the PostgreSQL ADO.NET driver; owner: epic-gw-dialect-postgresql.
- Touch point: the console Connect sheet dialect picker — the PostgreSQL entry is enabled by story 6; owner: epic-gw-r3-connections.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md, sections Capabilities, Invariants ([initiative](../../initiative-data-gateway.md))
- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md, sections OKRs, Invariants, Capabilities Matrix, E11 ([PRD](../../../prd-data-gateway/prd-data-gateway.md#epic-map))
- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md ([id map](../../../prd-data-gateway/requirement-id-map.md))
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md ([PostgreSQL dialect design](../../../arch-data-gateway/detail-design/dialects/postgresql.md))
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md, section [Dialect pack](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md ([02](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)); 01, 03, 04, 05, 06 ([01](../../../arch-data-gateway/detail-design/01-connections.md), [03](../../../arch-data-gateway/detail-design/03-graphql.md), [04](../../../arch-data-gateway/detail-design/04-odata.md), [05](../../../arch-data-gateway/detail-design/05-cursor-pagination.md), [06](../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md))
- design — simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md, section [Connect flow](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration)
- architecture — simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md, sections Decisions log, [Testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)
- spec — simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md ([spec index](../../../spec-data-gateway/spec-data-gateway.md))
- research — simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-postgresql.md ([digest](../../../research-data-gateway/digests/dialect-postgresql.md))

## Notes

- Decision: 2026-12-14 (Decision P1, approved). Re-cut from the five stories of Decision O3 to four dialect-pack stories and retitled "PostgreSQL dialect pack": story 6 Connect moved in from story 3 of the former epic `epic-gw-r3-1-connect-dialects`; story 1 Analyze is kept; story 7 Read SQL replaces former stories 2 and 4; story 8 Write SQL and errors replaces former stories 3 and 5. Ids 2–5 are not reused (`next_id = 9`). All four stories are refined.
- Decision: 2026-12-14 (Decision O1). Plan slot 3, after Firebird (E09) and SAP SQL Anywhere (E10); MySQL (E12) follows.
- Decision: 2026-12-14 (product owner, initiative Notes and PRD Epic map). Cross-epic prerequisites are pinned per entry: each part waits on the core and slice stories it needs and on the SAP SQL Anywhere pack's same part (Decision O1). R3–R6 never wait on this pack, which avoids an R3 ↔ pack Connect cycle.
- Waits on "3.1", "3.7", "4.1" and "10.6" (story 6) because: Connect implements the core pack contracts, runs on the core story 7 ADO.NET doubles, and is tested through the R3 connect endpoint and Connect sheet.
- Waits on "5.3", "5.2" and "10.1" (story 1) because: Analyze runs through the R4 snapshot builder and the R4 SDL and CSDL generators.
- Waits on "3.5", "3.8", "6.3" and "10.7" (story 7) because: Read SQL needs the core read generator, the golden harness and the R5 cursor codec.
- Waits on "3.6", "3.7" and "10.8" (story 8) because: Write SQL needs the core write generator and the executor with its error hook.
- Decision: 2026-12-14 (research digest). The [digest](../../../research-data-gateway/digests/dialect-postgresql.md) holds the evidence (PostgreSQL 12–19 documentation, Npgsql 10.0.4 documentation, source and an API probe, all accessed 2026-12-14); `SyntaxFor` has one variant for 12–19; the design's four open questions are answered.
- Decision: 2026-12-14 (P1 consolidation). The core changes stories 1, 7 and 8 requested are provided by the core pipeline (core stories 1, 5 and 7); `42804` maps to `schema-drift` and `42883` stays `database-error` ([design Errors](../../../arch-data-gateway/detail-design/dialects/postgresql.md#errors)).
- Decision: 2026-12-14 (Decision P3, user; U1–U3). Identity keys: an omitted key is generated and a supplied key is used; the pack writes `OVERRIDING SYSTEM VALUE` for a supplied `GENERATED ALWAYS` key, in insert and upsert (story 8). PostgreSQL 19 is the first acceptance target for this pack and for the PostgreSQL system store ([R2 Switch the system store](../epic-gw-u2-system-store-and-settings/tickets/story-switch-system-store.md)); 18 and 12 remain supported variants, and 12 stays the minimum although 12–14 are end of life upstream.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). The fixed 1,000-row limit for every write is a core rule; the pack adds no limit.
- Decision: 2026-12-14 (OKR-2). Story 7 owns this pack's OKR-2 measurement (REQ-05): golden seek SQL with mocked drivers.
- Decision: 2026-12-14 (finding S4). The per-pack console end-to-end bullet of Done when is Real-DB claim `R7-CON-PG`, added to the claims list by the R7 owner; no story of this epic waits on R5 or R6 for it.
- Decision: 2026-12-14 (user, UX basis). The only console part of this epic, the PostgreSQL entry of the Connect sheet (story 6), follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08 BFF and client](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connect-flow-client-side-orchestration).
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from the engine's official specification; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL against golden SQL. A real-database test is opt-in (`[Trait("Category","RealDb")]`), runs only when the user provides a DevOps environment and designates the test, and removes and reports everything it created ([spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)). Open claims are in the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md#1--postgresql).
- Dropped: 2026-12-14 (Decision Z4, user; Decisions Z2 and Z3). This epic is superseded by the UI-visible slices U1–U9 (initiative epics 17–25). Its stories moved with `tickets.py move` (old story → new ref): 6 → 19.4, 1 → 20.2, 7 → 21.7, 8 → 23.3; story 1 split into 20.2 (analyze) and 21.6 (SDL and CSDL fragment goldens); story 7 split into 21.7 (golden SQL) and 22.2 (mocked-driver execution). The epic file is kept unchanged below as history; the requirements now live in the U-slice epics.
