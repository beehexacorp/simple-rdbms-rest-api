---
type: epic
title: "SQL Server 2012+ dialect pack"
parent: initiative-data-gateway-roadmap
covers: ["CAP-13"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-4", "INV-6", "INV-7", "INV-12", "INV-13", "INV-14", "INV-19"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-server.md
after: []
refined: true
risk: high
---

# SQL Server 2012+ dialect pack

> **On the product roadmap, not in release 1 (Decision Z3, 2026-12-14).** See [Further Dialect Adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters) and the [roadmap container](../../initiative-data-gateway-roadmap.md). Not scheduled; the content below is kept as refined before the decision.

## Description

SQL Server 2012 and later connect, analyze, read and write through the `sqlserver` dialect pack, the only SQL Server-specific code in the gateway ([13 dialect pack](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), Decision P1). Every rule of the pack is in the [SQL Server 2012+ dialect design](../../../arch-data-gateway/detail-design/dialects/sql-server.md); this epic is plan slot 6 (Decision O1).

## Outcome

A developer connects, analyzes, reads and writes a SQL Server 2012+ database through GraphQL and OData, and every generated statement equals its golden SQL Server SQL with parameters only.

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail.

| ID | Key result | Today | Verified by | Read when | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-2 | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once. | The legacy API has no cursor paging | Golden seek SQL per dialect with mocked drivers (this epic's part); same-rows checks on real databases go to the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) | Each dialect pack's Read SQL story | 7 |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-12 — Generated identity keys (Decision P3):** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys (Decision P3):** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-14 — Refused key override:** IF the database refuses a supplied identity key, THEN the gateway shall answer `identity-override-denied` (403).
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.

## Requirements

PRD trace: CAP-13, CAP-6, CAP-7, CAP-10, CAP-11, OKR-2, INV-1, INV-4, INV-6, INV-7, INV-12, INV-13, INV-14, INV-19 (former FR-07, FR-12, FR-14–FR-17, FR-21–FR-23, FR-25, FR-36, NFR-01, NFR-02, NFR-04, NFR-08, NFR-11; [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-01 — Connect:** WHEN a developer tests a `sqlserver` connection string, the SQL Server pack shall parse, allowlist and redact it behind the neutral connect endpoint.
- **REQ-01 — Version:** WHEN a connection to a server of major version 11 or later opens, the SQL Server pack shall report the version and the 2012+ capabilities.
- **REQ-01 — Unsupported version:** IF the server major version is below 10, THEN the SQL Server pack shall refuse the connection with `server-version-unsupported` (422).
- **REQ-01 — Major 10 before the 2008 pack (Decision Y10):** IF the server major version is 10 before the SQL Server 2008 pack's Connect story ships, THEN the SQL Server pack shall refuse the connection with `server-version-unsupported` (422).
- **REQ-01 — Connect errors:** IF a connection attempt fails, THEN the SQL Server pack shall map the driver error to one categorized connect code.
- **REQ-02 — Catalog:** WHEN an analyze run reads a SQL Server database, the SQL Server pack shall read the `sys` catalog views into the normalized snapshot.
- **REQ-02 — Type map:** The SQL Server pack shall map every supported native type to one snapshot scalar type.
- **REQ-02 — Fingerprint:** WHEN the drift check runs, the SQL Server pack shall return the catalog fingerprint of the snapshot scope.
- **REQ-02 — Catalog permission:** IF the login lacks permission on a catalog view, THEN the SQL Server pack shall end the analyze run with `introspection-permission-denied`.
- **REQ-03 — Read SQL:** WHEN the core generator compiles a validated select QueryIR, the SQL Server pack shall supply the syntax of one parameterized `SELECT TOP (n)` statement.
- **REQ-03 — Binding:** WHEN the executor binds a read parameter, the SQL Server pack shall set the parameter type from the column's native type.
- **REQ-04 — Write SQL:** WHEN the core generator compiles an insert, update, delete or upsert QueryIR, the SQL Server pack shall supply one parameterized batch with its returned-row strategy.
- **REQ-04 — Upsert form:** WHEN the core generator compiles an upsert, the SQL Server pack shall emit `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` followed by `INSERT … SELECT … WHERE NOT EXISTS`.
- **REQ-04 — No MERGE:** The SQL Server pack shall never emit `MERGE`.
- **REQ-04 — Supplied identity:** WHEN an insert or upsert supplies an identity key, the SQL Server pack shall wrap the write in `SET IDENTITY_INSERT` `ON` and `OFF` within one batch.
- **REQ-04 — Refused identity:** IF the server refuses `SET IDENTITY_INSERT`, THEN the SQL Server pack shall map the error to `identity-override-denied` (403).
- **REQ-04 — Data-plane errors:** IF a statement fails, THEN the SQL Server pack shall map the driver error number to one registry code or to `database-error`.
- **REQ-05 (OKR-2) — Seek SQL goldens:** WHEN the golden suite runs, the SQL Server pack shall produce the exact golden keyset seek SQL and parameters with mocked drivers.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **6** [Connect to SQL Server 2012 and later](tickets/story-connect-sql-server.md) | A developer tests and saves a SQL Server 2012+ connection from the console | REQ-01 | INV-7, INV-19 | none |
| **1** [Analyze SQL Server 2012+](tickets/story-analyze-sql-server.md) | A developer analyzes a SQL Server database and gets its snapshot, SDL and CSDL | REQ-02 | INV-7, INV-19 | none |
| **7** [Read SQL for SQL Server 2012+](tickets/story-read-sql-sql-server.md) | GraphQL and OData reads compile to golden SQL Server `SELECT` statements and page with keyset cursors | REQ-03, REQ-05 | INV-1, INV-4, INV-6, INV-19 | OKR-2 |
| **8** [Write SQL and errors for SQL Server 2012+](tickets/story-write-sql-sql-server.md) | GraphQL and OData writes compile to golden SQL Server batches; driver errors map to registry codes | REQ-04 | INV-1, INV-4, INV-12, INV-13, INV-14, INV-19 | none |

Rows are in build order; story numbers are permanent ids.

## Done when

- Every story's Verify line passes in CI on golden SQL and mocked drivers, with no database (INV-26).
- OKR-2 (this epic's part): the SQL Server keyset seek goldens and the 120-row mocked paging test of story 7 pass.
- The core write limit holds on this pack: an insert carries at most 1,000 rows, so `INSERT … VALUES` never exceeds 1,000 row constructors, and the pack adds no limit of its own (INV-8, INV-9, Decision P5).
- The console journey on a real SQL Server 2012+ database (connect, analyze, browse the SDL and `$metadata` tabs, page in GraphQL and OData, write through the playground) is Real-DB claim `R7-CON-SS` in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md); it never blocks this epic (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: the dialect-neutral translators, validator, base generator, executor and golden harness (core pipeline, E03); endpoints, cursor codec, playground and SDL/CSDL generators (E04–E07); MCP tools (E08).
- Non-goal: the 2008 variant `V2008`, its parity test and token guard (E15).
- Non-goal: audit, telemetry, rate limit, blacklist, IAM integration and secure requests and connections (a later plan).
- Non-goal: any task that installs or administers a database server (Decision O2).
- Touch point: neutral connect endpoint and Connect sheet — the pack enables its dialect in the picker; owner: epic-gw-r3-connections.
- Touch point: analyze orchestration and SDL/CSDL generators — the pack supplies the schema reader and type map; owner: epic-gw-r4-schema-and-monitoring.
- Touch point: pack classes, connection provider, schema reader and error mapper — reused by the 2008 variant; owner of the reuse: epic-gw-dialect-sql-server-2008.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md, sections Capabilities, Invariants
- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md, sections OKRs, E14: SQL Server 2012+ dialect pack
- design — [SQL Server 2012+ dialect design](../../../arch-data-gateway/detail-design/dialects/sql-server.md)
- design — [13 core pipeline and dialect packs](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [02 upsert contract](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), [01 write limit](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)
- design — [08 BFF and client, Connections](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections)
- research — [SQL Server 2012+ dialect digest](../../../research-data-gateway/digests/dialect-sql-server.md)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md) (AD-14, AD-25, AD-28; Decisions P1, P3, P5)

## Notes

- Decision: 2026-12-14 (Decision P1). The epic has four pack stories, one per pack part: Connect (6), Analyze (1), Read SQL (7), Write SQL and errors (8). GraphQL and OData reach the pack as the same QueryIR, so no story is split by protocol. Ids 2–5 are retired (`next_id = 9`).
- Decision: 2026-12-14 (Decision O1). Plan slot 6; the previous pack is MariaDB (E13).
- Decision: 2026-12-14 (Decision P5). One fixed 1,000-row write limit is a core rule (`Limits.MaxWriteRows`); this pack adds no limit. The former derived-table insert for more than 1,000 `VALUES` rows (`MaxValuesRows`) is removed ([design, Syntax per area](../../../arch-data-gateway/detail-design/dialects/sql-server.md#syntax-per-area)).
- Decision: 2026-12-14 (AD-14, AD-28). Upsert is `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … SELECT … WHERE NOT EXISTS`; `MERGE` is never emitted.
- Decision: 2026-12-14 (Decision P3 and its clarification, AD-28). An omitted identity key is generated; a supplied one is written inside `SET IDENTITY_INSERT … ON/OFF` in one batch; a refused `SET IDENTITY_INSERT` returns `identity-override-denied` (403). An upsert that omits a single-column identity PK renders the Insert form.
- Decision: 2026-12-14 (product owner, validation report section C). `V2008` has one owner: the [2008 Read SQL story](../epic-gw-dialect-sql-server-2008/tickets/story-read-sql-sql-server-2008.md). This epic builds `V2012Plus` only.
- Decision: 2026-12-14 (user, UX basis in the initiative Notes). The only console change here is the dialect in the R3 Connect sheet picker; the console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections).
- Decision: 2026-12-14 (Decisions N4 and O2). Stories are accepted on golden SQL and mocked drivers; real-DB cases are opt-in, run only on a DevOps environment the user designates, clean up everything they create and never block a story ([testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).
- Waits on core stories 1 and 7, E04 story 1 and MariaDB Connect because: Connect (6) is pinned `after = ["3.1", "3.7", "4.1", "13.6"]` (contracts, ADO.NET doubles, neutral connect endpoint, previous pack).
- Waits on E05 stories 3 and 2 and MariaDB Analyze because: Analyze (1) is pinned `after = [6, "5.3", "5.2", "13.1"]` (analyze orchestration, SDL/CSDL fragment goldens, previous pack).
- Waits on core stories 5 and 8, E06 story 3 and MariaDB Read SQL because: Read SQL (7) is pinned `after = [1, "3.5", "3.8", "6.3", "13.7"]` (base read generator, golden harness, cursor codec, previous pack).
- Waits on core stories 6 and 7 and MariaDB Write SQL because: Write SQL (8) is pinned `after = [7, "3.6", "3.7", "13.8"]` (write shapes, executor, previous pack).
- Risk: high — wrong SQL Server SQL or error mapping would corrupt or leak customer data on a widely used target engine.
- Decision: 2026-12-14 (Decision Z3, user). This epic is on the product roadmap, not in release 1; it moved from `initiative-data-gateway` to `initiative-data-gateway-roadmap` with its stories and ids. Every entry carries an `unknown`, so the board never offers it until the user brings it back.
- Decision: 2026-12-14 (product owner). Release-1 prerequisites removed from `after` because they live in another container (new refs in `initiative-data-gateway`): story 6 waited on 19.1, 19.2, 19.3; story 1 waited on 20.1, 21.6; story 7 waited on 21.4, 21.5, 22.4; story 8 waited on 23.1, 19.2. Re-pin them when the epic returns.
