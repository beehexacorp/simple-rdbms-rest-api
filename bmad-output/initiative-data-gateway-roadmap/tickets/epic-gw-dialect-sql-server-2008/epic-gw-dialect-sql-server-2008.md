---
type: epic
title: "SQL Server 2008 / 2008 R2 dialect pack"
parent: initiative-data-gateway-roadmap
covers: ["CAP-13"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-4", "INV-7", "INV-12", "INV-13", "INV-14", "INV-19"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server-2008.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-server-2008.md
after: []
refined: true
risk: high
---

# SQL Server 2008 / 2008 R2 dialect pack

> **On the product roadmap, not in release 1 (Decision Z3, 2026-12-14).** See [Further Dialect Adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters) and the [roadmap container](../../initiative-data-gateway-roadmap.md). Not scheduled; the content below is kept as refined before the decision.

## Description

SQL Server 2008 and 2008 R2 (major version 10) connect, analyze, read and write as the `2008` variant of the `sqlserver` pack: `SyntaxFor(ServerInfo)` returns `V2008`, which emits the same SQL as 2012+ because that SQL uses only 2008 constructs. The [SQL Server 2008 dialect design](../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md) lists only the differences; this epic is plan slot 8, the last scheduled dialect (Decision O1).

## Outcome

A developer connects, analyzes, reads and writes a SQL Server 2008 / 2008 R2 database through GraphQL and OData, and every generated statement equals its SQL Server golden with no construct that 2008 lacks.

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail.

| ID | Key result | Today | Verified by | Read when | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-2 | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once. | The legacy API has no cursor paging | Golden seek SQL per dialect with mocked drivers (this epic's part: the 2012+ seek goldens rerun with a 2008 server); same-rows checks on real databases go to the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) | Each dialect pack's Read SQL story | 7 |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-12 — Generated identity keys (Decision P3):** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys (Decision P3):** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-14 — Refused key override:** IF the database refuses a supplied identity key, THEN the gateway shall answer `identity-override-denied` (403).
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.

## Requirements

PRD trace: CAP-13, CAP-6, CAP-7, CAP-10, CAP-11, OKR-2, INV-1, INV-4, INV-7, INV-12, INV-13, INV-14, INV-19 (former FR-07, FR-12, FR-14–FR-17, FR-21–FR-23, FR-25, FR-35, FR-36, NFR-01, NFR-02, NFR-04, NFR-08, NFR-11; [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-01 — Version 10:** WHEN a connection to a server of major version 10 opens, the SQL Server pack shall report `serverGeneration=2008` with the 2008 capabilities.
- **REQ-01 — Lifecycle notice:** WHEN the server is major version 10, the SQL Server pack shall report `serverNotice=end-of-support` without blocking any operation.
- **REQ-01 — TLS failure:** IF the TLS handshake fails, THEN the SQL Server pack shall return `connect-tls-failed` with the hint that names the TLS 1.2 builds.
- **REQ-02 — Columns query:** WHEN the server major version is 10, the schema reader shall run `columns.sql`, which has no 2016-only column.
- **REQ-02 — 2008-safe catalog:** The schema reader shall use only catalog views, columns and functions that exist on SQL Server 2008.
- **REQ-03 — Variant:** WHEN the server generation is `2008`, the SQL Server pack shall return the `V2008` syntax.
- **REQ-03 — Same read SQL:** WHEN a read compiles for a 2008 server, the `V2008` syntax shall produce the same SQL as `V2012Plus`.
- **REQ-03 — Token guard:** IF a generated statement contains a token that SQL Server 2008 lacks, THEN the token guard shall report that token.
- **REQ-04 — Same write SQL:** WHEN a write compiles for a 2008 server, the `V2008` syntax shall produce the same batch as `V2012Plus`.
- **REQ-04 — No MERGE:** The SQL Server pack shall never emit `MERGE` for a 2008 server.
- **REQ-04 — Errors:** IF a 2008 server raises a driver error, THEN the error mapper shall return the 2012+ registry code for that error number.
- **REQ-05 (OKR-2) — Seek SQL goldens:** WHEN the parity suite runs with a 2008 server, the SQL Server pack shall reproduce the golden keyset seek SQL and parameters.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **6** [Connect to SQL Server 2008 and 2008 R2](tickets/story-connect-sql-server-2008.md) | A developer connects a 2008 server and sees its version and the End of support notice | REQ-01 | INV-19 | none |
| **1** [Analyze SQL Server 2008 / 2008 R2](tickets/story-analyze-sql-server-2008.md) | A developer analyzes a 2008 database with the 2012+ reader; the catalog SQL is 2008-safe | REQ-02 | INV-7 | none |
| **7** [Read SQL for SQL Server 2008 / 2008 R2](tickets/story-read-sql-sql-server-2008.md) | Reads on a 2008 server compile to the 2012+ golden SQL; the token guard proves the SQL is 2008-safe | REQ-03, REQ-05 | INV-1, INV-4 | OKR-2 |
| **8** [Write SQL and errors for SQL Server 2008 / 2008 R2](tickets/story-write-sql-sql-server-2008.md) | Writes on a 2008 server compile to the 2012+ golden batches; errors map to the same codes | REQ-04 | INV-4, INV-12, INV-13, INV-14 | none |

Rows are in build order; story numbers are permanent ids.

## Done when

- Every story's Verify line passes in CI on golden SQL and mocked drivers, with no database (INV-26).
- OKR-2 (this epic's part): every 2012+ keyset seek golden reruns unchanged with the 2008 server in story 7.
- The 2008 token guard finds no disallowed token in any SQL Server golden or generated statement.
- The core write limit holds on this variant: an insert carries at most 1,000 rows, so `INSERT … VALUES` never exceeds 1,000 row constructors, and the pack adds no limit (INV-8, INV-9, Decision P5).
- The console journey on a real SQL Server 2008 / 2008 R2 database (connect, analyze, browse the SDL and `$metadata` tabs, page in GraphQL and OData, write through the playground) is Real-DB claim `R7-CON-SS08` in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md); it never blocks this epic (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: the 2012+ pack members, goldens and fixture (E14); this epic reuses them and adds only the 2008 deltas.
- Non-goal: the dialect-neutral pipeline (E03); endpoints, cursor codec, playground and SDL/CSDL generators (E04–E07); MCP tools (E08).
- Non-goal: audit, telemetry, rate limit, blacklist, IAM integration and secure requests and connections (a later plan).
- Non-goal: any task that installs or administers a database server (Decision O2).
- Touch point: `SqlServerConnectionProvider`, `SqlServerSchemaReader`, `SqlServerTypeMapper`, `SqlServerSyntax`, `SqlServerErrorMapper` — extended with the major-10 branch and `V2008`; owner: epic-gw-dialect-sql-server.
- Touch point: Connections list and connection detail — show the ⚠️ End of support badge; owner: epic-gw-r3-connections.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md, sections Capabilities, Invariants
- prd — simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md, sections OKRs, E15: SQL Server 2008 / 2008 R2 dialect pack
- design — [SQL Server 2008 / 2008 R2 dialect design](../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md)
- design — [SQL Server 2012+ dialect design](../../../arch-data-gateway/detail-design/dialects/sql-server.md)
- design — [01 SQL Server 2008](../../../arch-data-gateway/detail-design/01-connections.md#sql-server-2008-decision-n1-2026-12-14), [01 write limit](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)
- design — [13 dialect pack](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), [08 BFF and client, Connections](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections)
- research — [SQL Server 2008 / 2008 R2 dialect digest](../../../research-data-gateway/digests/dialect-sql-server-2008.md)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md) (AD-14, AD-28; Decisions N1, P1, P3, P5)

## Notes

- Decision: 2026-12-14 (Decision P1). Four pack stories as deltas of the 2012+ pack: Connect (6), Analyze (1), Read SQL (7), Write SQL and errors (8). Ids 2–5 are retired (`next_id = 9`).
- Decision: 2026-12-14 (Decisions N1, O1). SQL Server 2008 / 2008 R2 is supported and is plan slot 8, last; the previous pack is SQL Server 2012+ (E14), which is also the code this variant reuses.
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row write limit is a core rule; the derived-table insert for more than 1,000 `VALUES` rows is removed ([2008 design, Differences](../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#differences-from-sql-server-2012)).
- Decision: 2026-12-14 (AD-14, AD-28). The 2008 upsert is the 2012+ form `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … SELECT … WHERE NOT EXISTS`; `MERGE` exists on 2008 but is never emitted.
- Decision: 2026-12-14 (Decision P3 and its clarification). Identity keys use the 2012+ `SET IDENTITY_INSERT` batch unchanged; an upsert that omits a single-column identity PK renders the Insert form (2012+ golden W16).
- Decision: 2026-12-14 (product owner, validation report section C). This epic's [Read SQL story](tickets/story-read-sql-sql-server-2008.md) is the one owner of `V2008`.
- Decision: 2026-12-14 (user, UX basis in the initiative Notes). The only console change is the ⚠️ End of support badge from [01](../../../arch-data-gateway/detail-design/01-connections.md#sql-server-2008-decision-n1-2026-12-14); the console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections).
- Decision: 2026-12-14 (Decisions N4 and O2). No SQL Server 2008 environment exists. The real-DB cases wait for a DevOps environment the user designates; every story is done on mocked-driver and golden evidence. The transport risks (TLS 1.2 builds, `Encrypt=false` does not avoid TLS, no SqlClient 8.0.0 support statement; digest D4, D5, D7) are real-DB claims RD-SS08-1 and RD-SS08-2.
- Waits on core stories 1 and 7, E04 story 1 and the 2012+ Connect story because: Connect (6) is pinned `after = ["3.1", "3.7", "4.1", "14.6"]`.
- Waits on E05 stories 3 and 2 and the 2012+ Analyze story because: Analyze (1) is pinned `after = [6, "5.3", "5.2", "14.1"]`.
- Waits on core stories 5 and 8, E06 story 3 and the 2012+ Read SQL story because: Read SQL (7) is pinned `after = [1, "3.5", "3.8", "6.3", "14.7"]`.
- Waits on core stories 6 and 7 and the 2012+ Write SQL story because: Write SQL (8) is pinned `after = [7, "3.6", "3.7", "14.8"]`.
- Risk: high — 2012+ syntax sent to a 2008 server, or a driver that cannot connect, breaks every request on an unsupported engine that has no test environment.
- Decision: 2026-12-14 (Decision Z3, user). This epic is on the product roadmap, not in release 1; it moved from `initiative-data-gateway` to `initiative-data-gateway-roadmap` with its stories and ids. Every entry carries an `unknown`, so the board never offers it until the user brings it back.
- Decision: 2026-12-14 (product owner). Release-1 prerequisites removed from `after` because they live in another container (new refs in `initiative-data-gateway`): story 6 waited on 19.1, 19.2, 19.3; story 1 waited on 20.1, 21.6; story 7 waited on 21.4, 21.5, 22.4; story 8 waited on 23.1, 19.2. Re-pin them when the epic returns.
