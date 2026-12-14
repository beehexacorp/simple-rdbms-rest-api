---
type: epic
title: "MySQL dialect pack"
parent: initiative-data-gateway-roadmap
covers: ["CAP-13"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-7", "INV-12", "INV-13", "INV-19", "INV-20", "INV-26", "INV-27"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mysql.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mysql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
after: []
refined: true
risk: high
---

# MySQL dialect pack

> **On the product roadmap, not in release 1 (Decision Z3, 2026-12-14).** See [Further Dialect Adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters) and the [roadmap container](../../initiative-data-gateway-roadmap.md). Not scheduled; the content below is kept as refined before the decision.

## Description

The MySQL dialect pack is the only MySQL-specific code of the gateway: it plugs into the dialect-neutral [core pipeline](../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) so MySQL connects, analyzes, reads and writes like every other dialect (Decision P1). The [MariaDB pack](../epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md) reuses its parts.

## Outcome

A developer connects, analyzes, reads and writes a MySQL 8.0.19+ database through GraphQL and OData, and every generated statement equals its golden MySQL SQL with values only as parameters.

## OKRs

| ID | Key result | Today | Verified by | Owning stories |
| --- | --- | --- | --- | --- |
| OKR-2 | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once. | The legacy API has no cursor paging | Golden seek SQL per dialect with mocked drivers (this epic's share of the PRD row) | 7 |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-12 — Generated identity keys:** WHEN an insert or upsert omits an identity primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys:** WHEN an insert or upsert supplies an identity primary key, the gateway shall write the supplied value.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-26 — Spec-first tests:** The default test command shall run without any database.
- **INV-27 — Real-database tests:** A real-database test shall run only on a DevOps-provided environment that the user designates.

## Requirements

PRD trace: CAP-13, CAP-6, CAP-7, CAP-10, CAP-11, OKR-2, INV-1, INV-2, INV-4, INV-6, INV-7, INV-12, INV-13, INV-18, INV-19, INV-20, INV-26, INV-27 ([PRD](../../../prd-data-gateway/prd-data-gateway.md), [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-01 — Connect MySQL:** WHEN a developer tests a `mysql` connection string, the MySQL pack shall return the server version and the MySQL capabilities.
- **REQ-05 — Wrong family:** IF the server version carries a `MariaDB` marker, THEN the MySQL pack shall refuse the connection with `server-dialect-mismatch`.
- **REQ-06 — Old server:** IF the server version is unparsable or below 8.0.19, THEN the MySQL pack shall refuse the connection with `server-version-unsupported`.
- **REQ-07 — Key not allowed:** IF a connection string holds a key outside the MySQL allowlist, THEN the MySQL pack shall refuse it with `connection-string-key-not-allowed`.
- **REQ-08 — Backslash mode:** WHEN the session `sql_mode` contains `NO_BACKSLASH_ESCAPES`, the MySQL pack shall set `No Backslash Escapes=true` in the completed connection string.
- **REQ-09 — Connect errors:** IF a MySQL connect fails, THEN the MySQL pack shall return the categorized connect code of the error map.
- **REQ-02 — Analyze MySQL:** WHEN analyze runs on a MySQL connection, the MySQL pack shall read the catalog of the connection's database into the raw catalog.
- **REQ-10 — Type map:** The MySQL pack shall map every supported native type to its snapshot scalar type.
- **REQ-11 — Unsupported types:** IF a column has a native type outside the type map, THEN the MySQL pack shall report the type as unsupported.
- **REQ-12 — Drift fingerprint:** WHEN the drift check runs, the MySQL pack shall compute the catalog fingerprint of the analyzed scope.
- **REQ-13 — Catalog permission:** IF the catalog read fails with a privilege error, THEN the MySQL pack shall end the run with `introspection-permission-denied`.
- **REQ-03 — Read SQL:** WHEN a validated select QueryIR reaches the MySQL pack, the core base generator shall emit one parameterized MySQL `SELECT` with an OR-expanded seek.
- **REQ-14 (OKR-2) — Golden seek SQL:** WHEN CI runs the MySQL read goldens, the golden suite shall match the seek SQL of every keyset case byte for byte.
- **REQ-15 — Same read SQL:** WHEN a GraphQL read and the equivalent OData read reach the MySQL pack, the pipeline shall produce byte-identical MySQL commands.
- **REQ-16 — Canonical values:** WHEN the executor reads a MySQL row, the MySQL pack shall return each value as the canonical CLR type of the type map.
- **REQ-04 — Write SQL:** WHEN a validated write QueryIR reaches the MySQL pack, the core base generator shall emit parameterized MySQL DML with its returned-row strategy.
- **REQ-17 — Generated keys:** WHEN an insert with returned rows omits the `AUTO_INCREMENT` key, the MySQL pack shall capture each generated key with `SELECT LAST_INSERT_ID()`.
- **REQ-18 — Supplied keys:** WHEN an insert or upsert with returned rows supplies a single-column `AUTO_INCREMENT` key, the MySQL pack shall capture the stored key with `SuppliedKeyQuery`.
- **REQ-19 — Ambiguous upsert:** IF an upsert targets a table with a unique key other than the primary key, THEN the gateway shall refuse it with `upsert-ambiguous-key`.
- **REQ-20 — Write errors:** IF a MySQL write fails with a driver error of the error map, THEN the MySQL pack shall return its registry code.
- **REQ-21 — Unmapped errors:** IF a MySQL driver error is outside the error map, THEN the executor shall return `database-error` with the SQLSTATE.
- **REQ-22 — Same write SQL:** WHEN a GraphQL mutation and the equivalent OData key write reach the MySQL pack, the pipeline shall produce the same MySQL command.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **6** [Connect to MySQL](tickets/story-connect-mysql.md) | A developer tests and saves a MySQL connection from the console picker | REQ-01, REQ-05, REQ-06, REQ-07, REQ-08, REQ-09 | INV-7, INV-19, INV-20, INV-26, INV-27 | none |
| **1** [Analyze MySQL](tickets/story-analyze-mysql.md) | A developer analyzes a MySQL database and gets its snapshot, SDL and CSDL | REQ-02, REQ-10, REQ-11, REQ-12, REQ-13 | INV-1, INV-7, INV-19, INV-26, INV-27 | none |
| **7** [Read SQL for MySQL](tickets/story-read-sql-mysql.md) | An integrator pages a MySQL table through GraphQL or OData | REQ-03, REQ-14, REQ-15, REQ-16 | INV-1, INV-2, INV-4, INV-6, INV-19, INV-26, INV-27 | OKR-2 |
| **8** [Write SQL and errors for MySQL](tickets/story-write-sql-mysql.md) | An integrator creates, updates, deletes and upserts MySQL rows and gets registry errors | REQ-04, REQ-17, REQ-18, REQ-19, REQ-20, REQ-21, REQ-22 | INV-1, INV-4, INV-12, INV-13, INV-19, INV-20, INV-26, INV-27 | none |

Rows are in build order; story numbers are permanent ids.

## Done when

- Every story's Verify line passes in the default CI test command on golden SQL and mocked drivers, with no database (INV-26).
- (OKR-2) The MySQL read goldens fix the seek SQL of every keyset case, and the mocked-driver run pages 120 rows with no duplicate or skipped row (story 7).
- The fixed 1,000-row limit for every write is a core rule (Decision P5, INV-8, INV-9); no MySQL story adds or tests a pack limit.
- The console journey on a real MySQL server (connect, analyze, browse, page and write) is Real-DB claim `R7-CON-MY` on the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md), with RDB-MY-1 … RDB-MY-7; none of them blocks this epic (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: the dialect-neutral translators, validator, base generator, executor and golden harness; endpoints, cursor codec, playground and SDL/CSDL generators; MCP tools.
- Non-goal: audit, telemetry, rate limit, blacklist, IAM integration and secure requests or connections (deferred, decision 2026-12-12).
- Non-goal: legacy service changes; any task that installs or administers a database server (Decision O2).
- Touch point: pack contracts, base generators, executor doubles and golden harness — implemented against, not changed; owner: epic-gw-core-pipeline.
- Touch point: neutral `/api/v1/connect` endpoint and the console Connect sheet — the pack plugs in; owner: epic-gw-r3-connections.
- Touch point: analyze orchestration and SDL/CSDL generators — consumed by story 1; owner: epic-gw-r4-schema-and-monitoring.
- Touch point: cursor codec — consumed by story 7; owner: epic-gw-r5-query.
- Touch point: found-rows counting (`UseAffectedRows=false`) — relied on by OData key writes; owner: epic-gw-r6-mutations.
- Touch point: every MySQL pack class — reused by the MariaDB pack; owner: epic-gw-dialect-mariadb.

## References

- parent — [initiative-data-gateway](../../../initiative-data-gateway/initiative-data-gateway.md), section Capabilities
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md), section E12: MySQL dialect pack
- design — [MySQL dialect design](../../../arch-data-gateway/detail-design/dialects/mysql.md)
- design — [13 core pipeline and dialect packs](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [02 QueryIR and dialects](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#validator-rules), [01 connections](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), [05 cursor pagination](../../../arch-data-gateway/detail-design/05-cursor-pagination.md), [06 analyze and annotations](../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md)
- design — [08 BFF and client](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), section Connections
- research — [MySQL dialect digest](../../../research-data-gateway/digests/dialect-mysql.md)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2), section Testing policy

## Notes

- Decision: 2026-12-14 (Decision P1, approved). The epic is sliced into four pack-part stories (Connect 6, Analyze 1, Read SQL 7, Write SQL 8); ids 2–5 are retired (`next_id = 9`). GraphQL and OData reach the pack as the same QueryIR, so no story is split by protocol.
- Decision: 2026-12-14 (Decision O1). Plan slot 4, after PostgreSQL (E11) and before MariaDB (E13).
- Decision: 2026-12-14 (sequencing, brief §5 entry pins). Each story waits on the core and slice stories it needs and on the same PostgreSQL pack part: 6 after `3.1`, `3.7`, `4.1`, `11.6`; 1 after 6, `5.3`, `5.2`, `11.1`; 7 after 1, `3.5`, `3.8`, `6.3`, `11.7`; 8 after 7, `3.6`, `3.7`, `11.8`.
- Waits on epic-gw-core-pipeline, epic-gw-r3-connections, epic-gw-r4-schema-and-monitoring, epic-gw-r5-query and epic-gw-dialect-postgresql because: the entry pins above name the exact stories; the board enforces them.
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row limit for every write is a core rule (`Limits.MaxWriteRows`, [01](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)); the pack adds no limit.
- Decision: 2026-12-14. `WriteForm.SuppliedKeyQuery` is accepted by Decision P5 item 2 (2026-12-14), implementing P4 item 3: `SELECT IF(@p0, @p0, LAST_INSERT_ID())` returns the stored key of a supplied `AUTO_INCREMENT` value, so a supplied `0` returns the generated key ([design notes](../../../arch-data-gateway/detail-design/dialects/mysql.md#notes)); Real-DB claim RDB-MY-7 checks `NO_AUTO_VALUE_ON_ZERO`.
- Decision: 2026-12-14 (Decisions P3 and M4). Identity keys follow `IdentityOverride = None`, and the pack sets `No Backslash Escapes` from the detected `sql_mode`; details in the [MySQL design notes](../../../arch-data-gateway/detail-design/dialects/mysql.md#notes).
- Decision: 2026-12-14 (UX basis, initiative Notes). The console picker that story 6 enables follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08, Connections](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections).
- Decision: 2026-12-14 (Decisions N4 and O2). Stories are accepted on golden SQL and mocked drivers; real-DB tests are opt-in `[Trait("Category","RealDb")]`, run only on a DevOps environment the user designates, and report their cleanup with the claims-list query Q-MY-TAB (`ESCAPE '|'`, see [design testing](../../../arch-data-gateway/detail-design/dialects/mysql.md#testing)).
- Decision: 2026-12-14 (P1 consolidation). The pack's requests to shared documents are resolved; the status table is in the [design open questions](../../../arch-data-gateway/detail-design/dialects/mysql.md#open-questions).
- Decision: 2026-12-14 (Refined Story standard). Contract blocks, the Analyze fixture and the test layout moved to the [MySQL design](../../../arch-data-gateway/detail-design/dialects/mysql.md#pack-contracts-and-test-layout-moved-from-the-stories-2026-12-14); the stories keep their acceptance tables.
- Decision: 2026-12-14 (Decision Z3, user). This epic is on the product roadmap, not in release 1; it moved from `initiative-data-gateway` to `initiative-data-gateway-roadmap` with its stories and ids. Every entry carries an `unknown`, so the board never offers it until the user brings it back.
- Decision: 2026-12-14 (product owner). Release-1 prerequisites removed from `after` because they live in another container (new refs in `initiative-data-gateway`): story 6 waited on 19.1, 19.2, 19.3, 19.4; story 1 waited on 20.1, 21.6, 20.2; story 7 waited on 21.4, 21.5, 22.4, 21.7; story 8 waited on 23.1, 19.2, 23.3. Re-pin them when the epic returns.
- Decision: 2026-12-14 (Decision Z3 roadmap order). Each MySQL part now waits on the SAP SQL Anywhere part of the same kind (10.6, 10.1, 10.7, 10.8) instead of the PostgreSQL part.
