---
type: epic
title: "MariaDB dialect pack"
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
  - simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-mariadb.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/mariadb.md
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

# MariaDB dialect pack

> **On the product roadmap, not in release 1 (Decision Z3, 2026-12-14).** See [Further Dialect Adapters](../../../../docs/ProductRoadmap.md#further-dialect-adapters) and the [roadmap container](../../initiative-data-gateway-roadmap.md). Not scheduled; the content below is kept as refined before the decision.

## Description

The MariaDB dialect pack is the only MariaDB-specific code of the gateway: it reuses the [MySQL pack](../epic-gw-dialect-mysql/epic-gw-dialect-mysql.md) on the same MySqlConnector driver and changes only what MariaDB does differently (`RETURNING`, sequences, JSON, UUID, upsert form, two error numbers), so MariaDB connects, analyzes, reads and writes like every other dialect (Decision P1).

## Outcome

A developer connects, analyzes, reads and writes a MariaDB 10.5+ database through GraphQL and OData, and every generated statement equals its golden MariaDB SQL with values only as parameters.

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

PRD trace: CAP-13 (former FR-33, MariaDB dialect), CAP-6, CAP-7, CAP-10, CAP-11, OKR-2, INV-1, INV-2, INV-4, INV-6, INV-7, INV-12, INV-13, INV-18, INV-19, INV-20, INV-26, INV-27 ([PRD](../../../prd-data-gateway/prd-data-gateway.md), [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-01 — Connect MariaDB:** WHEN a developer tests a `mariadb` connection string, the MariaDB pack shall return the server version and the MariaDB capabilities.
- **REQ-05 — Wrong family:** IF the server version carries no `MariaDB` marker, THEN the MariaDB pack shall refuse the connection with `server-dialect-mismatch`.
- **REQ-06 — Old server:** IF the server version is unparsable or below 10.5, THEN the MariaDB pack shall refuse the connection with `server-version-unsupported`.
- **REQ-07 — Key not allowed:** IF a connection string holds a key outside the MySQL allowlist, THEN the MariaDB pack shall refuse it with `connection-string-key-not-allowed`.
- **REQ-08 — Backslash mode:** WHEN the session `sql_mode` contains `NO_BACKSLASH_ESCAPES`, the MariaDB pack shall set `No Backslash Escapes=true` in the completed connection string.
- **REQ-09 — Connect errors:** IF a MariaDB connect fails, THEN the MariaDB pack shall return the categorized connect code of the MySQL error map.
- **REQ-02 — Analyze MariaDB:** WHEN analyze runs on a MariaDB connection, the MariaDB pack shall read the catalog of the connection's database into the raw catalog.
- **REQ-10 — Type map:** The MariaDB pack shall map every supported native type, `json` and `uuid` included, to its snapshot scalar type.
- **REQ-11 — Unsupported types:** IF a column has a native type outside the type map, THEN the MariaDB pack shall report the type as unsupported.
- **REQ-12 — Drift fingerprint:** WHEN the drift check runs, the MariaDB pack shall compute the catalog fingerprint of the analyzed scope without sequence rows.
- **REQ-13 — Catalog permission:** IF the catalog read fails with a privilege error, THEN the MariaDB pack shall end the run with `introspection-permission-denied`.
- **REQ-03 — Read SQL:** WHEN a validated select QueryIR reaches the MariaDB pack, the core base generator shall emit the same parameterized `SELECT` as on MySQL.
- **REQ-14 (OKR-2) — Golden seek SQL:** WHEN CI runs the read goldens through the MariaDB pack, the golden suite shall match the seek SQL of every keyset case byte for byte.
- **REQ-15 — Same read SQL:** WHEN a GraphQL read and the equivalent OData read reach the MariaDB pack, the pipeline shall produce byte-identical MariaDB commands.
- **REQ-16 — Canonical values:** WHEN the executor reads a MariaDB row, the MariaDB pack shall return each value as the canonical CLR type of the type map.
- **REQ-04 — Write SQL:** WHEN a validated write QueryIR reaches the MariaDB pack, the core base generator shall emit parameterized MariaDB DML with its returned-row strategy.
- **REQ-17 — Generated keys:** WHEN an insert with returned rows omits the `AUTO_INCREMENT` key, the MariaDB pack shall return the generated key through `INSERT … RETURNING`.
- **REQ-18 — Supplied keys:** WHEN an upsert with returned rows supplies a single-column `AUTO_INCREMENT` key, the MariaDB pack shall capture the stored key with `SuppliedKeyQuery`.
- **REQ-19 — Ambiguous upsert:** IF an upsert targets a table with a unique key other than the primary key, THEN the gateway shall refuse it with `upsert-ambiguous-key`.
- **REQ-20 — Write errors:** IF a MariaDB write fails with a driver error of the error map, THEN the MariaDB pack shall return its registry code.
- **REQ-21 — Unmapped errors:** IF a MariaDB driver error is outside the error map, THEN the executor shall return `database-error` with the SQLSTATE.
- **REQ-22 — Same write SQL:** WHEN a GraphQL mutation and the equivalent OData key write reach the MariaDB pack, the pipeline shall produce the same MariaDB command.
- **REQ-23 — Update returning:** WHEN the server is MariaDB 13.0 or later, the MariaDB pack shall return updated rows through `UPDATE … RETURNING`.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **6** [Connect to MariaDB](tickets/story-connect-mariadb.md) | A developer tests and saves a MariaDB connection from the console picker | REQ-01, REQ-05, REQ-06, REQ-07, REQ-08, REQ-09 | INV-7, INV-19, INV-20, INV-26, INV-27 | none |
| **1** [Analyze MariaDB](tickets/story-analyze-mariadb.md) | A developer analyzes a MariaDB database and gets its snapshot, SDL and CSDL | REQ-02, REQ-10, REQ-11, REQ-12, REQ-13 | INV-26, INV-27 | none |
| **7** [Read SQL for MariaDB](tickets/story-read-sql-mariadb.md) | An integrator pages a MariaDB table through GraphQL or OData | REQ-03, REQ-14, REQ-15, REQ-16 | INV-1, INV-2, INV-4, INV-6, INV-19, INV-26, INV-27 | OKR-2 |
| **8** [Write SQL and errors for MariaDB](tickets/story-write-sql-mariadb.md) | An integrator creates, updates, deletes and upserts MariaDB rows and gets registry errors | REQ-04, REQ-17, REQ-18, REQ-19, REQ-20, REQ-21, REQ-22, REQ-23 | INV-1, INV-4, INV-12, INV-13, INV-20, INV-26, INV-27 | none |

Rows are in build order; story numbers are permanent ids.

## Done when

- Every story's Verify line passes in the default CI test command on golden SQL and mocked drivers, with no database (INV-26), including the detection tests with a mocked `VERSION()`.
- (OKR-2) The MySQL read goldens and the MariaDB read goldens pass through the MariaDB pack with byte-equal seek SQL (story 7).
- The fixed 1,000-row limit for every write is a core rule (Decision P5, INV-8, INV-9); no MariaDB story adds or tests a pack limit.
- The console journey on a real MariaDB server (connect, analyze, browse, page and write) is Real-DB claim `R7-CON-MA` on the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md), with RDB-MA-1 … RDB-MA-5; none of them blocks this epic (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: the dialect-neutral translators, validator, base generator, executor and golden harness; endpoints, cursor codec, playground and SDL/CSDL generators; MCP tools.
- Non-goal: audit, telemetry, rate limit, blacklist, IAM integration and secure requests or connections (deferred, decision 2026-12-12).
- Non-goal: legacy service changes; any task that installs or administers a database server (Decision O2); any change of MySQL pack behaviour (derive, do not edit).
- Touch point: MySQL connection provider, error mapper, schema reader, type mapper, syntax and read goldens — derived from and reused; owner: epic-gw-dialect-mysql.
- Touch point: pack contracts, base generators, executor doubles and golden harness — implemented against, not changed; owner: epic-gw-core-pipeline.
- Touch point: neutral `/api/v1/connect` endpoint and the console Connect sheet — the pack plugs in; owner: epic-gw-r3-connections.
- Touch point: analyze orchestration and SDL/CSDL generators — consumed by story 1; owner: epic-gw-r4-schema-and-monitoring.
- Touch point: cursor codec — consumed through the reused MySQL paging case; owner: epic-gw-r5-query.
- Touch point: found-rows counting (`UseAffectedRows=false`) — relied on by OData key writes; owner: epic-gw-r6-mutations.

## References

- parent — [initiative-data-gateway](../../../initiative-data-gateway/initiative-data-gateway.md), section Capabilities
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md), section E13: MariaDB dialect pack
- design — [MariaDB dialect design](../../../arch-data-gateway/detail-design/dialects/mariadb.md), [MySQL dialect design](../../../arch-data-gateway/detail-design/dialects/mysql.md)
- design — [13 core pipeline and dialect packs](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [02 QueryIR and dialects](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#validator-rules), [01 connections](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5), [05 cursor pagination](../../../arch-data-gateway/detail-design/05-cursor-pagination.md), [06 analyze and annotations](../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md)
- design — [08 BFF and client](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections), section Connections
- research — [MariaDB dialect digest](../../../research-data-gateway/digests/dialect-mariadb.md)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2), section Testing policy

## Notes

- Decision: 2026-12-14 (Decision P1, approved). The epic is sliced into four pack-part stories (Connect 6, Analyze 1, Read SQL 7, Write SQL 8); ids 2–5 are retired (`next_id = 9`). Each story states only the MariaDB deltas and reuses the matching MySQL story.
- Decision: 2026-12-14 (Decision O1). Plan slot 5, after MySQL (E12) and before SQL Server 2012+ (E14).
- Decision: 2026-12-14 (sequencing, brief §5 entry pins). Each story waits on the core and slice stories it needs and on the same MySQL pack part, whose code it reuses: 6 after `3.1`, `3.7`, `4.1`, `12.6`; 1 after 6, `5.3`, `5.2`, `12.1`; 7 after 1, `3.5`, `3.8`, `6.3`, `12.7`; 8 after 7, `3.6`, `3.7`, `12.8`.
- Waits on epic-gw-core-pipeline, epic-gw-r3-connections, epic-gw-r4-schema-and-monitoring, epic-gw-r5-query and epic-gw-dialect-mysql because: the entry pins above name the exact stories; the board enforces them.
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row limit for every write is a core rule (`Limits.MaxWriteRows`, [01](../../../arch-data-gateway/detail-design/01-connections.md#write-limit-and-policy-limits-decision-p5)); the pack adds no limit.
- Decision: 2026-12-14. `WriteForm.SuppliedKeyQuery` is accepted by Decision P5 item 2 (2026-12-14), implementing P4 item 3: a MariaDB upsert with returned rows captures the stored key, so a supplied `0` returns the generated key; inserts use `RETURNING` ([design notes](../../../arch-data-gateway/detail-design/dialects/mariadb.md#notes)).
- Decision: 2026-12-14 (Decisions P3 and M4). Identity keys follow `IdentityOverride = None`, and the inherited MySQL provider sets `No Backslash Escapes` from the detected `sql_mode`; details in the [MariaDB design notes](../../../arch-data-gateway/detail-design/dialects/mariadb.md#notes).
- Decision: 2026-12-14 (UX basis, initiative Notes). The console picker that story 6 enables follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08, Connections](../../../arch-data-gateway/detail-design/08-bff-and-client.md#connections).
- Decision: 2026-12-14 (Decisions N4 and O2). Stories are accepted on golden SQL and mocked drivers; real-DB tests are opt-in `[Trait("Category","RealDb")]`, run only on a DevOps environment the user designates, and report their cleanup with the claims-list query Q-MY-TAB (`ESCAPE '|'`, see [MySQL design testing](../../../arch-data-gateway/detail-design/dialects/mysql.md#testing)).
- Decision: 2026-12-14 (P1 consolidation). MariaDB inherits the resolved shared requests through the MySQL base classes; `GoldenSuite.Folder` sub-paths let story 7 reuse the MySQL read goldens ([design open questions](../../../arch-data-gateway/detail-design/dialects/mariadb.md#open-questions)).
- Decision: 2026-12-14 (Refined Story standard). Contract blocks, the Analyze fixture changes and the test layout moved to the [MariaDB design](../../../arch-data-gateway/detail-design/dialects/mariadb.md#pack-contracts-and-test-layout-moved-from-the-stories-2026-12-14); the stories keep their acceptance tables.
- Decision: 2026-12-14 (Decision Z3, user). This epic is on the product roadmap, not in release 1; it moved from `initiative-data-gateway` to `initiative-data-gateway-roadmap` with its stories and ids. Every entry carries an `unknown`, so the board never offers it until the user brings it back.
- Decision: 2026-12-14 (product owner). Release-1 prerequisites removed from `after` because they live in another container (new refs in `initiative-data-gateway`): story 6 waited on 19.1, 19.2, 19.3; story 1 waited on 20.1, 21.6; story 7 waited on 21.4, 21.5, 22.4; story 8 waited on 23.1, 19.2. Re-pin them when the epic returns.
