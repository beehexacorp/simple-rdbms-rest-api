---
type: epic
title: "SAP SQL Anywhere dialect pack"
parent: initiative-data-gateway-roadmap
covers: ["CAP-13"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-7", "INV-12", "INV-13", "INV-15", "INV-19", "INV-20", "INV-26", "INV-27"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-anywhere.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
after: []
refined: true
risk: high
---

# SAP SQL Anywhere dialect pack

> **On the product roadmap, not in release 1 (Decision Z3, 2026-12-14).** See [Further Dialect Adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters) and the [roadmap container](../../initiative-data-gateway-roadmap.md). Not scheduled; the content below is kept as refined before the decision.

## Description

The SAP SQL Anywhere dialect pack is the only SAP SQL Anywhere-specific code of the gateway (Decision P1). It plugs into the dialect-neutral [core pipeline](../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) as four stories in build order: Connect, Analyze, Read SQL, and Write SQL and errors. It is second in the Decision O1 dialect order, after the Firebird reference pack.

## Outcome

A developer connects, analyzes, reads and writes an SAP SQL Anywhere 17 database through GraphQL and OData, and every generated statement equals its golden SAP SQL Anywhere SQL with parameters only.

## OKRs

Copied from the [PRD OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); the PRD uses pass/fail key results, not bands.

| ID | Key result | Today | Verified by (this epic's part) | Owning story |
| --- | --- | --- | --- | --- |
| OKR-2 — Paging with no duplicate or skipped rows | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once. | The legacy API has no cursor paging | Golden seek SQL per dialect with mocked drivers; same-rows checks on real databases go to the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) | 7 Read SQL |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-12 — Generated identity keys:** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys:** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-15 — Dry run:** IF a request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without any call to the target database.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-26 — Spec-first tests:** The default test command shall run without any database.
- **INV-27 — Real-database tests:** A real-database test shall run only on a DevOps-provided environment that the user designates.

## Requirements

PRD trace: CAP-13 (the SAP SQL Anywhere pack, former FR-34, FR-23 and NFR-08), CAP-7 (former FR-12, FR-14), CAP-10 (former FR-15, FR-16, FR-17, FR-25), CAP-11 (former FR-21, FR-22, FR-25, FR-36), OKR-2; INV-1, INV-2, INV-4, INV-6, INV-7, INV-12, INV-13, INV-15, INV-19, INV-20, INV-26, INV-27 (former NFR-01, NFR-02, NFR-04, NFR-11, NFR-14). The connect endpoint itself (CAP-6, INV-18, former FR-07) belongs to E04 ([PRD E10](../../../prd-data-gateway/prd-data-gateway.md#epic-map), [id map](../../../prd-data-gateway/requirement-id-map.md)). Detail lives in the [dialect design](../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md).

- **REQ-01 — Connect:** WHEN the neutral connect endpoint receives an SAP SQL Anywhere 17 string, the dialect pack shall return the server version and SAP SQL Anywhere capabilities.
- **REQ-01 — Missing client:** IF the SAP client is missing on the host, THEN the dialect pack shall answer `driver-not-installed` while other dialects keep working.
- **REQ-01 — Connect errors:** IF a connect fails, THEN the dialect pack shall map the failure to a categorized connect code.
- **REQ-02 — Analyze:** WHEN an analyze run reads an SAP SQL Anywhere connection, the dialect pack shall return its catalog with every native type mapped.
- **REQ-02 — Drift fingerprint:** WHEN the drift check runs, the dialect pack shall return a stable fingerprint of the analyzed catalog scope.
- **REQ-03 — Read SQL:** WHEN a validated select QueryIR is compiled, the dialect pack shall make the core base generator emit one parameterized SAP SQL Anywhere `SELECT`.
- **REQ-04 — Write SQL:** WHEN a validated write QueryIR is compiled, the dialect pack shall make the core base generator emit parameterized DML with its returned-row strategy.
- **REQ-04 — Execution errors:** IF the SAP SQL Anywhere driver raises an execution error, THEN the dialect pack shall map it to a registry code.
- **REQ-05 (OKR-2) — Golden seek SQL:** WHEN the default test command runs, the golden suite shall compare the SAP SQL Anywhere seek SQL of each core read case with its golden.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **6** [Connect to SAP SQL Anywhere](tickets/story-connect-sql-anywhere.md) | Both driver modes, connection-string checks, version and capabilities, connect errors, the console picker entry | REQ-01 | INV-7, INV-19, INV-20, INV-26, INV-27 | none |
| **1** [Analyze SAP SQL Anywhere](tickets/story-analyze-sql-anywhere.md) | Catalog read, type map, SDL and CSDL fragments, drift fingerprint | REQ-02 | INV-7, INV-19, INV-26, INV-27 | none |
| **7** [Read SQL for SAP SQL Anywhere](tickets/story-read-sql-sql-anywhere.md) | Read syntax, binding and reading, GraphQL and OData through the pack, golden seek SQL | REQ-03, REQ-05 | INV-1, INV-2, INV-4, INV-6, INV-15, INV-19, INV-26, INV-27 | OKR-2 |
| **8** [Write SQL and errors for SAP SQL Anywhere](tickets/story-write-sql-sql-anywhere.md) | Insert, update, delete and upsert forms with returned rows, execution error map | REQ-04 | INV-1, INV-2, INV-4, INV-6, INV-7, INV-12, INV-13, INV-15, INV-19, INV-20, INV-26, INV-27 | none |

Rows are in build order; story numbers are permanent ids.

## Done when

- Every story's Verify line passes in the default test command, on golden SQL and mocked drivers, with no database (INV-26).
- The SAP SQL Anywhere golden seek SQL of every core read case passes with a mocked driver (OKR-2).
- On a host without the SAP client, a SAP SQL Anywhere connect returns `driver-not-installed` while a Firebird connect still succeeds.
- The console end-to-end journey on SQL Anywhere is Real-DB claim R7-CON-SA (Decision O2), kept with SA-RDB-1 … SA-RDB-9 in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md); none blocks a story (INV-27).
- The fixed 1,000-row limit for every write is a core rule (Decision P5); the pack adds no limit.
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: the dialect-neutral translators, validator, base generator, executor and golden harness (core pipeline); endpoints, cursor codec, playground and SDL/CSDL generators (R3–R6); MCP tools (R7).
- Non-goal: the write limit (core rule, Decision P5); idempotency of retried creates (R6 story 1).
- Non-goal: SAP SQL Anywhere versions below 17 (a later plan); audit, telemetry, rate limit, blacklist, IAM (deferred, decision 2026-12-12); any task that installs or administers a database server (Decision O2).
- Touch point: core contracts, registry, base generators, executor, ADO.NET doubles and golden harness — the pack implements and reuses them; owner: epic-gw-core-pipeline.
- Touch point: neutral connect endpoint and Connect sheet — the Connect story plugs into them; owner: epic-gw-r3-connections.
- Touch point: analyze orchestration and SDL/CSDL generators — the Analyze story feeds them; owner: epic-gw-r4-schema-and-monitoring.
- Touch point: cursor codec — the Read SQL story pages through it; owner: epic-gw-r5-query.
- Touch point: Real-DB claims list — receives SA-RDB-1 … SA-RDB-9 and R7-CON-SA; owner: epic-gw-r7-mcp-and-remaining.

## References

- parent — [initiative-data-gateway.md](../../../initiative-data-gateway/initiative-data-gateway.md), sections Capabilities and Invariants
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#epic-map), section E10; [requirement-id-map.md](../../../prd-data-gateway/requirement-id-map.md)
- design — [dialects/sql-anywhere.md](../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md), every section
- design — [13 core pipeline and dialect packs](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), section Dialect pack
- design — [02 QueryIR and dialects](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md), [05 cursor pagination](../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form), [06 analyze and annotations](../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md), Decisions log (O1, O2, P1, P3, P5) and [testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)
- spec — [spec-data-gateway.md](../../../spec-data-gateway/spec-data-gateway.md)
- research — [SAP SQL Anywhere dialect digest](../../../research-data-gateway/digests/dialect-sql-anywhere.md)

## Notes

- Decision: 2026-12-14 (Decision P1). Four dialect-pack stories replace the five protocol stories of Decision O3: Connect (6, from story 4 of the former R3.1 epic), Analyze (1), Read SQL (7, replaces 2 and 4) and Write SQL and errors (8, replaces 3 and 5); ids 2–5 are not reused (`next_id = 9`).
- Decision: 2026-12-14 (Decision O1). Plan slot 2: each story waits on the matching Firebird story.
- Decision: 2026-12-14 (sequencing, initiative board). Entry pins: 6 after 3.1, 3.7, 4.1, 9.6; 1 after 6, 5.3, 5.2, 9.1; 7 after 1, 3.5, 3.8, 6.3, 9.7; 8 after 7, 3.6, 3.7, 9.8. R3–R6 never wait on a pack story.
- Waits on 3.1 and 3.7 (core contracts and executor doubles) because: Connect implements the pack contracts and, like Analyze, runs on the scripted ADO.NET doubles.
- Waits on 4.1 (R3 test a connection string) because: Connect plugs into the neutral connect endpoint.
- Waits on 5.3 and 5.2 (R4 analyze and SDL/CSDL) because: Analyze feeds R4 orchestration and its fragment goldens run the R4 generators.
- Waits on 3.5, 3.8 and 6.3 (core read SQL, golden harness, R5 cursors) because: Read SQL plugs into the base read generator, runs in the harness and pages through the cursor codec.
- Waits on 3.6 and 3.7 (core write SQL and executor) because: Write SQL plugs into the base write generator and maps errors through the executor.
- Waits on 9.6, 9.1, 9.7 and 9.8 (Firebird pack) because: Decision O1 builds each Firebird reference part before the same SAP SQL Anywhere part.
- Decision: 2026-12-14 (Decision P5, spine Decisions log). One fixed 1,000-row write limit is a core rule enforced by the core validator and executor; the pack adds no limit and no per-connection cap.
- Decision: 2026-12-14 (Decision O2; finding S4 of the validation report). The console end-to-end journey on SQL Anywhere is Real-DB claim R7-CON-SA in the Real-DB claims list, not a story row; the console acceptance runs on Firebird in R3–R6.
- Decision: 2026-12-14 (source: core story 6 Notes, R6 story 1 Notes). Idempotency of retried creates has one owner, R6 story 1; Decision Y4 settles it for every pack (not supported in this phase, stated in designs 03 and 04), and this plan adds no idempotency key.
- Decision: 2026-12-14 (source: initiative Notes, UX basis). The only console part of this pack is the Connect sheet entry; it follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from 08.
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Decisions and open items; spine Stack table). Linux hosts use the SQL Anywhere 17 ODBC driver through `System.Data.Odbc`, because SAP documents the .NET Core provider for Windows only; SAP binaries come from the SAP client install and are never redistributed.
- Decision: 2026-12-14 (source: dialects/sql-anywhere.md, Decisions and open items). Writes return rows through the core `ReselectByKey` statements; the `REFERENCING ( FINAL AS … )` form stays a non-blocking open item of the design.
- Decision: 2026-12-14 (P1 consolidation). Every shared-contract change the stories requested is resolved by [core story 1](../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) and [core story 7](../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md); the list is in the dialect design Notes.
- Decision: 2026-12-14 (Decision P3). `IdentityOverride = None`: an omitted `AUTOINCREMENT` key is generated and captured with `SELECT @@identity`; a supplied key is written as given and read back by that key (story 8, SA-RDB-9).
- Decision: 2026-12-14 (Decisions N4 and O2, [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)). Implement from the engine's official specification; unit tests mock drivers and compare golden SQL; a real-database test is opt-in, runs only on a DevOps environment the user designates, and removes and reports everything it created. Claims SA-RDB-1 … SA-RDB-9 are in the [dialect design](../../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#real-db-claims) and section 2 of the Real-DB claims list.
- Decision: 2026-12-14 (contract move). The pack contracts, golden layout and Analyze fixture moved from the stories into the dialect design (sections Pack contracts and Testing); the stories keep the verification.
- Risk: high — this pack carries every read and write of SAP SQL Anywhere customers; a wrong pack part corrupts rows or leaks data.
- Decision: 2026-12-14 (Decision Z3, user). This epic is on the product roadmap, not in release 1; it moved from `initiative-data-gateway` to `initiative-data-gateway-roadmap` with its stories and ids. Every entry carries an `unknown`, so the board never offers it until the user brings it back.
- Decision: 2026-12-14 (product owner). Release-1 prerequisites removed from `after` because they live in another container (new refs in `initiative-data-gateway`): story 6 waited on 19.1, 19.2, 19.3, 25.1; story 1 waited on 20.1, 21.6, 25.2; story 7 waited on 21.4, 21.5, 22.4, 25.3; story 8 waited on 23.1, 19.2, 25.4. Re-pin them when the epic returns.
