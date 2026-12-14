---
type: epic
title: "Developers connect, analyze, read and write a Firebird database from the console"
parent: initiative-data-gateway
covers: ["E09", "CAP-13", "CAP-7", "CAP-10", "CAP-11", "CAP-2"]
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
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/00-system-store-and-bootstrap.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
after: []
refined: true
risk: high
---

# Developers connect, analyze, read and write a Firebird database from the console

## Description

Slice U9 of the [delivery slices](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices) and PRD epic [E09](../../../prd-data-gateway/prd-data-gateway.md#e09-firebird-end-to-end-u9). Firebird is the second release-1 dialect, after PostgreSQL, the reference dialect (Decision Z3). This slice delivers the Firebird dialect pack on the same core contracts that slices U3–U7 built, and each Firebird part follows the PostgreSQL part of the same kind: Connect follows story 19.4, Analyze follows story 20.2, Read SQL follows stories 21.7 and 22.2, and Write SQL follows story 23.3. Every console surface already exists, so each Firebird story is visible on its own. The slice also verifies the Firebird system store provider before its experimental flag is removed, and it holds the Real-DB claims list, the non-blocking cross-slice task of release 1. Every rule, query and SQL form is in the [Firebird dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md).

## Outcome

A developer picks Firebird in the Connect sheet, tests, saves and analyzes a Firebird 3.0, 4.0 or 5.0 database, browses its schema, and previews, reads, pages and writes its rows in the playground; every generated statement equals its golden Firebird SQL with parameters only. An operator sees the Firebird store card in the setup wizard marked experimental until the Firebird store provider is verified.

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail, bands not used. Only release-1 key results are listed (Decision Z5); this slice moves OKR-2.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-2 | Paging with no duplicate or skipped rows | The legacy API has no cursor paging | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once | This slice's share: golden seek SQL for Firebird on 3.0 and 5.0 with mocked drivers, and the playground's **Next page** on a mocked FirebirdClient; same-rows checks on real databases go to the Real-DB claims list | 25.3 |

## Invariants

Bound PRD invariants (initiative [Invariants](../../initiative-data-gateway.md#invariants)); INV-25 is proven by the story 17.1 architecture test.

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s, a command at 30 s and a request body at 256 KB.
- **INV-12 — Generated identity keys (Decision P3):** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys (Decision P3):** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-26 — Spec-first tests:** The default test command shall run without any database.
- **INV-27 — Real-database tests (Decision O2):** A real-database test shall run only on a DevOps-provided environment that the user designates.

## Requirements

PRD trace: E09, CAP-13 (Firebird), CAP-7, CAP-10 and CAP-11 (Firebird parts), CAP-2 (Firebird flagged store provider), OKR-2, INV-1, INV-2, INV-4, INV-6, INV-7, INV-12, INV-13, INV-19, INV-20, INV-26, INV-27 ([PRD E09](../../../prd-data-gateway/prd-data-gateway.md#e09-firebird-end-to-end-u9); former ids in the [requirement id map](../../../prd-data-gateway/requirement-id-map.md)). E09-REQ-01 … E09-REQ-19 keep the numbers of the former Firebird pack epic; E09-REQ-20 and E09-REQ-21 come from the former MCP-and-remaining epic's REQ-05 and REQ-06, trimmed to release 1. The rules behind each line are in the [Firebird dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md).

- **E09-REQ-01 — Connect:** WHEN a developer tests a Firebird connection string, the Firebird pack shall return the server version and the capabilities of its version variant.
- **E09-REQ-01 — Console:** WHEN a developer picks Firebird in the Connect sheet, the console shall show the Firebird example connection string and field hints.
- **E09-REQ-05 — Old engine:** IF the Firebird engine is older than 3.0, THEN the Firebird pack shall refuse the connection with `server-version-unsupported`.
- **E09-REQ-06 — Dialect-1 database:** IF the database uses SQL dialect 1, THEN the Firebird pack shall refuse the connection with `server-dialect-mismatch`.
- **E09-REQ-19 — Invalid string:** IF a Firebird connection string cannot be parsed or lacks a required key, THEN the Firebird pack shall reject it with `connection-string-invalid`.
- **E09-REQ-07 — Disallowed key:** IF a connection string holds a key outside the Firebird allowlist, THEN the Firebird pack shall reject it with `connection-string-key-not-allowed`.
- **E09-REQ-08 — Connect failure:** IF opening a Firebird connection fails, THEN the Firebird pack shall return one categorized connect code without the secret or the driver message.
- **E09-REQ-02 — Analyze:** WHEN an analyze run reads a Firebird database, the Firebird pack shall return its tables, views, columns, keys and native types as a raw catalog.
- **E09-REQ-09 — Type map:** The Firebird pack shall map each supported native type to one snapshot scalar type, and so to one GraphQL scalar and one EDM type.
- **E09-REQ-10 — Unsupported type:** IF a native type has no snapshot scalar type, THEN the Firebird pack shall mark the column unsupported.
- **E09-REQ-11 — Drift fingerprint:** WHEN the drift check runs, the Firebird pack shall return the same fingerprint for the same catalog on Firebird 3.0, 4.0 and 5.0.
- **E09-REQ-12 — Catalog permission:** IF the analyze user may not read the Firebird catalog, THEN the Firebird pack shall fail the read with `introspection-permission-denied`.
- **E09-REQ-03 — Read SQL:** WHEN a validated read request arrives through GraphQL or OData, the Firebird pack shall make the core generator emit one parameterized Firebird `SELECT`.
- **E09-REQ-13 (OKR-2) — Golden seek SQL:** WHEN the default test command runs, the Firebird golden suite shall prove the keyset seek SQL on Firebird 3.0 and 5.0 with mocked drivers.
- **E09-REQ-14 — Driver types:** The Firebird pack shall bind and read `INT128`, `DECFLOAT`, zoned timestamps and large decimals by their native type.
- **E09-REQ-15 — Bad bind value:** IF a bound value does not fit its native type, THEN the Firebird pack shall reject it with `type-mismatch` naming the parameter, not the value.
- **E09-REQ-04 — Write SQL:** WHEN a validated insert, update, delete or upsert arrives, the Firebird pack shall make the core generator emit parameterized Firebird DML for the server version.
- **E09-REQ-16 — Supplied identity key:** WHEN an insert or upsert supplies a `GENERATED ALWAYS` identity key on Firebird 4.0 or later, the Firebird pack shall emit `OVERRIDING SYSTEM VALUE`.
- **E09-REQ-17 — Execution errors:** IF a Firebird statement fails on drift, a constraint, a value type or a timeout, THEN the Firebird pack shall return its registry code.
- **E09-REQ-18 — Unmapped errors:** IF a Firebird execution error matches no mapped signal, THEN the gateway shall return `database-error` without the driver message.
- **E09-REQ-20 — Golden DDL:** The CI build shall prove the Firebird store migrations `R2_SystemStore` through `R4_BackgroundJobs` equal their reviewed golden DDL scripts.
- **E09-REQ-20 — Flag kept:** The gateway shall keep the Firebird store provider experimental until its real-database claim AC5-8 is confirmed.
- **E09-REQ-20 — Wizard card:** WHILE the Firebird store provider is unverified, the setup wizard shall mark its Firebird card `experimental`.
- **E09-REQ-21 — Claims list:** The Real-DB claims list shall hold every release-1 claim that awaits a DevOps-provided database, in plan order PostgreSQL then Firebird.
- **E09-REQ-21 — Designated runs:** WHEN the user designates claims on a DevOps-provided database, the agent shall run only those claims as opt-in tests.
- **E09-REQ-21 — Cleanup:** WHEN a designated run ends, the test shall remove everything it created and report the evidence query result.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **25.1** [Connect to Firebird](tickets/story-connect-firebird.md) | The Connect sheet lists Firebird; **Test** parses the string and shows the version and capabilities, or one categorized error | E09-REQ-01, E09-REQ-05, E09-REQ-06, E09-REQ-07, E09-REQ-08, E09-REQ-19 | INV-7, INV-19, INV-20, INV-26, INV-27 | none |
| **25.2** [Analyze Firebird](tickets/story-analyze-firebird.md) | The Connect stepper analyzes a Firebird database and the Schema explorer shows its tables, columns and native types; drift fingerprint | E09-REQ-02, E09-REQ-09, E09-REQ-10, E09-REQ-11, E09-REQ-12 | INV-7, INV-19, INV-26, INV-27 | none |
| **25.3** [Read SQL for Firebird](tickets/story-read-sql-firebird.md) | The playground previews, runs and pages a Firebird read with keyset cursors and native-type binding | E09-REQ-03, E09-REQ-13, E09-REQ-14, E09-REQ-15 | INV-1, INV-2, INV-4, INV-6, INV-19, INV-26, INV-27 | OKR-2 |
| **25.4** [Write SQL and errors for Firebird](tickets/story-write-sql-firebird.md) | The playground writes Firebird rows and shows `affectedRows`; driver errors become registry codes | E09-REQ-04, E09-REQ-16, E09-REQ-17, E09-REQ-18 | INV-1, INV-2, INV-4, INV-12, INV-13, INV-19, INV-20, INV-26, INV-27 | none |
| **25.5** [Operators see the Firebird store provider verified before its experimental flag is removed](tickets/story-operators-see-the-firebird-store-provider-verified.md) | Golden DDL for the release-1 store migrations, the catalog flag, and the setup wizard's experimental Firebird card | E09-REQ-20 | INV-19, INV-26 | none |
| **25.6** [Real-DB claims list](tickets/spike-real-db-verification.md) | Register of the 35 release-1 claims, cleanup evidence and run log (spike) | E09-REQ-21 | INV-19, INV-27 | none |

Rows are in build order.

## Done when

- In the console, against a mocked FirebirdClient: the Connect sheet lists Firebird and **Test** shows version 5.0.1 and the Firebird capabilities (story 25.1); the Connect stepper analyzes the Firebird fixture and the Schema explorer lists its tables and columns (story 25.2); the playground's dry run shows the Firebird SQL, a real run shows rows and **Next page** pages 120 rows with no duplicate or skipped row (story 25.3, OKR-2); a playground write shows `affectedRows` (story 25.4).
- In the setup wizard, the Firebird store card stays marked experimental until its verification passes, and the four release-1 Firebird store migration scripts equal their reviewed goldens (story 25.5).
- The Firebird golden seek SQL passes on 3.0 and 5.0 (OKR-2, story 25.3).
- The default test command runs every story's checks with no database (INV-26); story 25.6 is the non-blocking claims list and never a CI gate.
- Every real-database claim of this slice ([dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md#real-database-claims) and claim AC5-8) is on the [Real-DB claims list](tickets/spike-real-db-verification.md), and none blocks a story (INV-27).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the story 17.1 architecture test.

## Boundaries

- Non-goal: the dialect-neutral contracts, registry and scripted ADO.NET doubles (stories 19.1, 19.2), the validator, translators, base read generator and golden harness (stories 21.1–21.5), read and write execution (stories 22.1, 23.2), the base write generator (story 23.1) and the fixed 1,000-row write limit.
- Non-goal: the endpoints, the Connect sheet and stepper, the Schema explorer, the SDL and CSDL generators, the cursor codec and the playground (slices U3–U7); the background jobs (slice U8).
- Non-goal: Firebird 6.0 schemas (6.0 runs as the 5.0 variant); Firebird 2.x and SQL dialect 1 databases.
- Non-goal (roadmap, Decision Z2): MCP agent access, MCP keys, the system mode, the connection environment and the `R7_Mcp` store migration.
- Non-goal (roadmap, Decision Z3): the SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and SQL Server 2008 / 2008 R2 packs, the `mysql` and `mariadb` store providers and their real-database claims; Oracle stays set aside, with no Oracle store provider.
- Non-goal: audit, telemetry, rate limit, blacklist, IAM integration and secure requests and connections (a later plan, decision 2026-12-12); legacy service changes; any task that installs or administers a database server (Decision O2).
- Touch point: core pack contracts, registry and scripted ADO.NET doubles — implemented and used, never forked; owner: stories 19.1 and 19.2 (U3).
- Touch point: neutral connect endpoint, Connect sheet and dialect picker — serve Firebird through this pack; owner: story 19.3 (U3).
- Touch point: analyze orchestration and the Schema explorer — call the pack's schema reader and type map; owner: stories 20.1 and 20.3 (U4).
- Touch point: SDL and CSDL generators and the golden harness — build the Firebird fragments and goldens; owner: stories 21.6 and 21.5 (U5).
- Touch point: cursor codec and playground reads — page Firebird reads; owner: stories 22.4 and 22.6 (U6).
- Touch point: playground writes — run Firebird writes; owner: story 23.6 (U7).
- Touch point: health-check job — calls the pack's `HealthCheckSql`; owner: story 24.3 (U8).
- Touch point: setup wizard and store switch — show the Firebird store card; owner: story 18.3 (U2).

## References

- parent — [initiative-data-gateway](../../initiative-data-gateway.md), sections Invariants and Capabilities
- prd — [PRD, E09 Firebird end to end (U9)](../../../prd-data-gateway/prd-data-gateway.md#e09-firebird-end-to-end-u9); [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); [requirement id map](../../../prd-data-gateway/requirement-id-map.md)
- architecture — [spine](../../../arch-data-gateway/arch-data-gateway.md#decisions-log), Decisions Z2–Z5; [Delivery slices](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices); [Testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)
- design — [Firebird dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md), sections Version variants, Connect, Analyze, Type map, Syntax per area, Error map, Pack contracts, Real-database claims, Testing
- design — [13 core pipeline and dialect packs](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), section Dialect pack
- design — [02 QueryIR and dialects](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), section Upsert contract
- design — [00 flagged store providers](../../../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#flagged-store-providers-r7); [08 setup wizard](../../../arch-data-gateway/detail-design/08-bff-and-client.md#setup-wizard), [08 playground](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground)
- research — [Firebird dialect digest](../../../research-data-gateway/digests/dialect-firebird.md), claims FB-1 … FB-27; [ef-store-probe-r6-1.md](../../../research-data-gateway/digests/ef-store-probe-r6-1.md)

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5 re-cut). Slice U9 absorbs old E09 stories 6 (Connect, now 25.1), 1 (Analyze, now 25.2), 7 (Read SQL, now 25.3) and 8 (Write SQL and errors, now 25.4); the Firebird part of old E08 story 5 (now 25.5); and old E08 story 6, the Real-DB claims list (now 25.6). E09-REQ-01 … E09-REQ-19 keep the numbers of the old Firebird epic; E09-REQ-20 is old E08 REQ-05 trimmed to Firebird; E09-REQ-21 is old E08 REQ-06 trimmed to the plan order PostgreSQL, Firebird.
- Decision: 2026-12-14 (Decision Z3). Firebird is no longer the reference dialect: PostgreSQL is. Each Firebird part follows the PostgreSQL part of the same kind (Connect 19.4, Analyze 20.2, Read SQL 21.7 and 22.2, Write SQL 23.3), and no other pack waits on Firebird. The `mysql` and `mariadb` parts of old E08 story 5 and their claim AC5-9 are roadmap; the roadmap packs' claims are kept aside in story 25.6.
- Decision: 2026-12-14 (Decision Z4). Every Firebird story is visible on its own, because the Connect sheet, the Connect stepper, the Schema explorer, the playground and the setup wizard exist; each story has its own console check on a mocked FirebirdClient, and the fake dialect pack stays a unit-test seam. The Real-DB claims spike 25.6 is the non-blocking cross-slice task of release 1, placed in the last slice (spine Testing policy); spikes are exempt from the console rule, because they produce a list, not a feature.
- Decision: 2026-12-14 (Decision Z2). No story of this slice cites MCP, the system mode or the connection environment; the Firebird store goldens end at `R4_BackgroundJobs`, because `R7_Mcp` is roadmap.
- Decision: 2026-12-14 (Decision Z5). Release 1 keeps two key results; this slice moves OKR-2 through story 25.3, and the zero-config start key result belongs to slices U1 and U2.
- Decision: 2026-12-14 (Decision P1). Four dialect-pack stories replaced the five protocol stories of Decision O3: Connect (moved in from the former R3 story 1), Analyze, Read SQL (replacing former stories 2 and 4) and Write SQL and errors (replacing former stories 3 and 5).
- Decision: 2026-12-14 (P1 consolidation). The shared changes C-1 … C-19 are settled and recorded, each with its core member, in the [dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md#requested-shared-changes); C-15 (the claims list) is story 25.6.
- Decision: 2026-12-14 (Decision P3). An omitted identity key is generated and returned through `RETURNING`; a supplied key is written, with `OVERRIDING SYSTEM VALUE` only for a `GENERATED ALWAYS` key on 4.0 and later.
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row limit for every write is a core rule; the pack adds no limit.
- Decision: 2026-12-14 (Decisions N4 and O2). Built from the Firebird Language References and the FirebirdClient 10.3.4 source and accepted on golden SQL and mocked drivers. Real-database tests are opt-in `[Trait("Category","RealDb")]`, run only on a DevOps environment the user designates, and remove everything they created ([spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)).
- Decision: 2026-12-14 (Decision N3). Story 25.5 was former S7 story 4, then old E08 story 5.
- Decision: 2026-12-14 (Decisions O1 and Z3). Oracle is set aside; there is no Oracle store provider.
- Decision: 2026-12-14 (source: 00 Flagged store providers). Marking a store provider verified is a reviewed code change in `StoreProviderCatalog`, not a runtime switch.
- Decision: 2026-12-14 (Refined Story standard). The pack contracts, fixture, golden sets and test helpers live in the [dialect design](../../../arch-data-gateway/detail-design/dialects/firebird.md#pack-contracts). The local invariants were replaced by PRD ids: "Legacy untouched" → INV-25 (proven by story 17.1), "No secrets out" → INV-19, "Hard limits" → INV-7, "Parameters only" → INV-1 and INV-2.
- Decision: 2026-12-14 (sequencing, owned by the product owner). Cross-slice prerequisites are pinned on the entries: 25.1 after 19.1–19.4; 25.2 after 25.1, 20.1, 20.2 and 21.6; 25.3 after 25.2, 21.4, 21.5, 21.7, 22.2 and 22.4; 25.4 after 25.3, 23.1, 23.2 and 23.3; 25.5 after 18.1, 18.3, 19.5, 20.1 and 24.1; 25.6 has none.
- Decision: 2026-12-14 (architect r16; recorded in story 25.6). The Real-DB claims list gains `R7-CON-FB`, the Firebird console end-to-end claim like R7-CON-PG, because every dialect pack's real-database console run is a claim (Decision O2); release 1 now holds 35 claims, all non-blocking.
- Decision: 2026-12-14 (product owner, Decision Z4 re-cut). Requirement ids renumbered from the old epic-local ids: old Firebird epic REQ-01 → E09-REQ-01, REQ-02 → E09-REQ-02, REQ-03 → E09-REQ-03, REQ-04 → E09-REQ-04, REQ-05 → E09-REQ-05, REQ-06 → E09-REQ-06, REQ-07 → E09-REQ-07, REQ-08 → E09-REQ-08, REQ-09 → E09-REQ-09, REQ-10 → E09-REQ-10, REQ-11 → E09-REQ-11, REQ-12 → E09-REQ-12, REQ-13 → E09-REQ-13, REQ-14 → E09-REQ-14, REQ-15 → E09-REQ-15, REQ-16 → E09-REQ-16, REQ-17 → E09-REQ-17, REQ-18 → E09-REQ-18, REQ-19 → E09-REQ-19; old MCP and remaining epic REQ-05 → E09-REQ-20, REQ-06 → E09-REQ-21. Old ids not listed are on the product roadmap or belong to another slice.
