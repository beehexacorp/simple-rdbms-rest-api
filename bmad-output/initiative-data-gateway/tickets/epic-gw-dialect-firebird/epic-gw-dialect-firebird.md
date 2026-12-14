---
type: epic
title: "Firebird dialect pack"
parent: initiative-data-gateway
covers: ["E09", "CAP-13", "CAP-7", "CAP-10", "CAP-11"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-6", "INV-7", "INV-12", "INV-13", "INV-19", "INV-20", "INV-26", "INV-27"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/firebird.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
after: []
status: dropped
refined: true
risk: high
---

# Firebird dialect pack

> **Dropped 2026-12-14 (Decision Z4).** Superseded by the release-1 slices U1–U9; see the [initiative](../../initiative-data-gateway.md) and the Notes below. Kept as history.

## Description

Firebird is the reference dialect (Decision O1, plan slot 1): this epic delivers the only Firebird-specific code, the Firebird dialect pack, plugged into the dialect-neutral [core pipeline](../epic-gw-core-pipeline/epic-gw-core-pipeline.md) (Decision P1). Four stories, in build order: connect, analyze, read SQL, and write SQL with errors. GraphQL and OData reach the pack as the same QueryIR, so no story is split by protocol. Every rule, query and SQL form is in the [Firebird dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md).

## Outcome

A developer connects, analyzes, reads and writes a Firebird 3.0, 4.0 or 5.0 database through GraphQL and OData, and every generated statement equals its golden Firebird SQL with parameters only.

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail, bands not used.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-2 | Paging with no duplicate or skipped rows | The legacy API has no cursor paging | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once | This epic's share: golden seek SQL for Firebird with mocked drivers; same-rows checks on real databases go to the Real-DB claims list | 7 |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`; the validated row count in `FETCH FIRST` is the only literal.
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

PRD trace: CAP-13, CAP-6, CAP-7, CAP-9, CAP-10, CAP-11, OKR-2, INV-1, INV-2, INV-3, INV-4, INV-6, INV-7, INV-12, INV-13, INV-15, INV-19, INV-20, INV-26, INV-27 (former FR-07, FR-12, FR-14–FR-17, FR-21–FR-23, FR-25, FR-36, NFR-01, NFR-02, NFR-04, NFR-08, NFR-11, NFR-14; [PRD E09](../../../prd-data-gateway/prd-data-gateway.md#epic-map)). The rules behind each line are in the [Firebird dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md).

- **REQ-01 — Connect:** WHEN a developer tests a Firebird connection string, the Firebird pack shall return the server version and the capabilities of its version variant.
- **REQ-05 — Old engine:** IF the Firebird engine is older than 3.0, THEN the Firebird pack shall refuse the connection with `server-version-unsupported`.
- **REQ-06 — Dialect-1 database:** IF the database uses SQL dialect 1, THEN the Firebird pack shall refuse the connection with `server-dialect-mismatch`.
- **REQ-19 — Invalid string:** IF a Firebird connection string cannot be parsed or lacks a required key, THEN the Firebird pack shall reject it with `connection-string-invalid`.
- **REQ-07 — Disallowed key:** IF a connection string holds a key outside the Firebird allowlist, THEN the Firebird pack shall reject it with `connection-string-key-not-allowed`.
- **REQ-08 — Connect failure:** IF opening a Firebird connection fails, THEN the Firebird pack shall return one categorized connect code without the secret or the driver message.
- **REQ-02 — Analyze:** WHEN an analyze run reads a Firebird database, the Firebird pack shall return its tables, views, columns, keys and native types as a raw catalog.
- **REQ-09 — Type map:** The Firebird pack shall map each supported native type to one snapshot scalar type, and so to one GraphQL scalar and one EDM type.
- **REQ-10 — Unsupported type:** IF a native type has no snapshot scalar type, THEN the Firebird pack shall mark the column unsupported.
- **REQ-11 — Drift fingerprint:** WHEN the drift check runs, the Firebird pack shall return the same fingerprint for the same catalog on Firebird 3.0, 4.0 and 5.0.
- **REQ-12 — Catalog permission:** IF the analyze user may not read the Firebird catalog, THEN the Firebird pack shall fail the read with `introspection-permission-denied`.
- **REQ-03 — Read SQL:** WHEN a validated read request arrives through GraphQL or OData, the Firebird pack shall make the core generator emit one parameterized Firebird `SELECT`.
- **REQ-13 (OKR-2) — Golden seek SQL:** WHEN the default test command runs, the Firebird golden suite shall prove the keyset seek SQL on Firebird 3.0 and 5.0 with mocked drivers.
- **REQ-14 — Driver types:** The Firebird pack shall bind and read `INT128`, `DECFLOAT`, zoned timestamps and large decimals by their native type.
- **REQ-15 — Bad bind value:** IF a bound value does not fit its native type, THEN the Firebird pack shall reject it with `type-mismatch` naming the parameter, not the value.
- **REQ-04 — Write SQL:** WHEN a validated insert, update, delete or upsert arrives, the Firebird pack shall make the core generator emit parameterized Firebird DML for the server version.
- **REQ-16 — Supplied identity key:** WHEN an insert or upsert supplies a `GENERATED ALWAYS` identity key on Firebird 4.0 or later, the Firebird pack shall emit `OVERRIDING SYSTEM VALUE`.
- **REQ-17 — Execution errors:** IF a Firebird statement fails on drift, a constraint, a value type or a timeout, THEN the Firebird pack shall return its registry code.
- **REQ-18 — Unmapped errors:** IF a Firebird execution error matches no mapped signal, THEN the gateway shall return `database-error` without the driver message.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **6** [Connect to Firebird](../epic-gw-u9-firebird-end-to-end/tickets/story-connect-firebird.md) | A Firebird connection string is parsed, tested and answered with its version and capabilities, or one categorized error | REQ-01, REQ-05, REQ-06, REQ-07, REQ-08, REQ-19 | INV-7, INV-19, INV-20, INV-26, INV-27 | none |
| **1** [Analyze Firebird](../epic-gw-u9-firebird-end-to-end/tickets/story-analyze-firebird.md) | A Firebird catalog becomes a raw catalog, a type map and a drift fingerprint | REQ-02, REQ-09, REQ-10, REQ-11, REQ-12 | INV-7, INV-19, INV-26, INV-27 | none |
| **7** [Read SQL for Firebird](../epic-gw-u9-firebird-end-to-end/tickets/story-read-sql-firebird.md) | GraphQL and OData reads become one Firebird `SELECT` with keyset paging and native-type binding | REQ-03, REQ-13, REQ-14, REQ-15 | INV-1, INV-2, INV-4, INV-6, INV-19, INV-26, INV-27 | OKR-2 |
| **8** [Write SQL and errors for Firebird](../epic-gw-u9-firebird-end-to-end/tickets/story-write-sql-firebird.md) | GraphQL and OData writes become Firebird DML with returned rows, and driver errors become registry codes | REQ-04, REQ-16, REQ-17, REQ-18 | INV-1, INV-2, INV-4, INV-12, INV-13, INV-19, INV-20, INV-26, INV-27 | none |

Rows are in build order; story numbers are permanent ids.

## Done when

- Every story's Verify line passes in the default test command on golden SQL and mocked drivers, with no database (INV-26).
- The Firebird golden seek SQL passes on 3.0 and 5.0 (OKR-2, story 7).
- The console journey on Firebird (connect, analyze, page in GraphQL and OData, write through the playground) passes in the E04–E07 console Playwright acceptance that runs on this pack with mocked drivers: [E04 Done when](../epic-gw-r3-connections/epic-gw-r3-connections.md#done-when), [E05 Done when](../epic-gw-r4-schema-and-monitoring/epic-gw-r4-schema-and-monitoring.md#done-when), [E06 Done when](../epic-gw-r5-query/epic-gw-r5-query.md#done-when) and [E07 Done when](../epic-gw-r6-mutations/epic-gw-r6-mutations.md#done-when).
- Every real-database claim of this pack ([dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md#real-database-claims)) is on the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md), and none blocks a story (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: the dialect-neutral translators, validator, base generator, executor, golden harness and the fixed 1,000-row write limit (core pipeline, E03).
- Non-goal: endpoints, the Connect stepper, the cursor codec, the playground and the SDL/CSDL generators (E04–E07); MCP tools (E08).
- Non-goal: Firebird 6.0 schemas (6.0 runs as the 5.0 variant); Firebird 2.x and SQL dialect 1 databases.
- Non-goal: audit, telemetry, rate limit, blacklist, IAM integration and secure requests and connections (a later plan, decision 2026-12-12).
- Non-goal: legacy service changes; any task that installs or administers a database server (Decision O2).
- Touch point: core pack contracts, registry and scripted ADO.NET doubles — implemented and used, never forked; owner: epic-gw-core-pipeline.
- Touch point: neutral connect endpoint and dialect picker — serve Firebird through this pack; owner: epic-gw-r3-connections.
- Touch point: analyze orchestration, SDL/CSDL generators and the health-check job — call the pack's schema reader, type map and `HealthCheckSql`; owner: epic-gw-r4-schema-and-monitoring.
- Touch point: cursor codec — pages Firebird reads; owner: epic-gw-r5-query.
- Touch point: Real-DB claims list — receives this pack's claims; owner: epic-gw-r7-mcp-and-remaining.

## References

- parent — [initiative-data-gateway](../../initiative-data-gateway.md), sections Invariants and Capabilities
- prd — [PRD, E09 Firebird dialect pack](../../../prd-data-gateway/prd-data-gateway.md#epic-map); [requirement id map](../../../prd-data-gateway/requirement-id-map.md)
- design — [Firebird dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md), sections Version variants, Connect, Analyze, Type map, Syntax per area, Error map, Pack contracts, Testing
- design — [13 core pipeline and dialect packs](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), section Dialect pack
- design — [02 QueryIR and dialects](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), section Upsert contract
- research — [Firebird dialect digest](../../../research-data-gateway/digests/dialect-firebird.md), claims FB-1 … FB-27
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#decisions-log), sections Decisions log and [Testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)

## Notes

- Decision: 2026-12-14 (Decision P1). Four dialect-pack stories replace the five protocol stories of Decision O3: story 6 Connect (moved in from the former R3 story 1), story 1 Analyze, story 7 Read SQL (replaces former stories 2 and 4) and story 8 Write SQL and errors (replaces former stories 3 and 5). Ids 2–5 are not reused (`next_id = 9`).
- Decision: 2026-12-14 (Decision O1). Plan slot 1; Firebird is the reference dialect. The E04–E07 console acceptance runs on this pack first, as a `Done when` check of those epics, never as their `after`, so no cross-epic cycle exists.
- Waits on core stories 1 and 7 and E04 story 1 because: Connect implements the pack contract, is tested with the core scripted ADO.NET doubles and answers behind the neutral connect endpoint (entry 6 `after` "3.1", "3.7", "4.1").
- Waits on E05 stories 3 and 2 because: Analyze runs under the analyze orchestration and its SDL/CSDL fragment goldens need the generators (entry 1 `after` "5.3", "5.2"; the core doubles arrive through entry 6).
- Waits on core stories 5 and 8 and E06 story 3 because: Read SQL plugs into the base read generator, runs in the golden harness and pages with the cursor codec (entry 7 `after` "3.5", "3.8", "6.3").
- Waits on core stories 6 and 7 because: Write SQL plugs into the base write generator and maps errors through the executor (entry 8 `after` "3.6", "3.7").
- Decision: 2026-12-14 (P1 consolidation). The shared changes C-1 … C-19 are settled and recorded, each with its core member, in the [dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md#requested-shared-changes); only C-15 (the claims list) stays with the E08 owner.
- Decision: 2026-12-14 (Decision P3). An omitted identity key is generated and returned through `RETURNING`; a supplied key is written, with `OVERRIDING SYSTEM VALUE` only for a `GENERATED ALWAYS` key on 4.0 and later.
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row limit for every write is a core rule (Decision P5); the pack adds no limit.
- Decision: 2026-12-14 (Decisions N4 and O2). Built from the Firebird Language References and the FirebirdClient 10.3.4 source and accepted on golden SQL and mocked drivers. Real-database tests are opt-in `[Trait("Category","RealDb")]`, run only on a DevOps environment the user designates, and remove everything they created ([spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).
- Decision: 2026-12-14 (Refined Story standard). The pack contracts, fixture, golden sets and test helpers moved from the stories to the [dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md#pack-contracts). The epic requirements were split into atomic lines REQ-01 … REQ-19. The local invariants were replaced by PRD ids: "Legacy untouched" → INV-25 (proven by E01), "No secrets out" → INV-19, "Hard limits" → INV-7, "Parameters only" → INV-1 and INV-2.
- Dropped: 2026-12-14 (Decision Z4, user; Decisions Z2 and Z3). This epic is superseded by the UI-visible slices U1–U9 (initiative epics 17–25). Its stories moved with `tickets.py move` (old story → new ref): 6 → 25.1, 1 → 25.2, 7 → 25.3, 8 → 25.4. The epic file is kept unchanged below as history; the requirements now live in the U-slice epics.
