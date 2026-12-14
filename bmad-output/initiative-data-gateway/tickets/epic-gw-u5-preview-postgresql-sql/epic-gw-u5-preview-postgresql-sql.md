---
type: epic
title: "Developers preview the PostgreSQL SQL of a GraphQL or OData read in the playground"
parent: initiative-data-gateway
covers: ["E05", "CAP-7", "CAP-9", "CAP-10", "CAP-13"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-4", "INV-5", "INV-8", "INV-10", "INV-11", "INV-12", "INV-13", "INV-15", "INV-19", "INV-24", "INV-26"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/prd-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/prd-data-gateway/requirement-id-map.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/arch-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/spec-data-gateway/spec-data-gateway.md
  - simple-rdbms-rest-api/bmad-output/initiative-data-gateway/initiative-data-gateway.md
companions:
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-contracts.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/08-bff-and-client.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/postgresql.md
after: []
refined: true
risk: high
---

# Developers preview the PostgreSQL SQL of a GraphQL or OData read in the playground

## Description

Developers see the PostgreSQL SQL that a GraphQL query or an OData read compiles to, with its parameter table and warnings, or the validator's error code, without any call to the database. This slice builds the first core pipeline increment inside a visible slice: the validator, both translators with the runtime EDM model, the base read generator, the golden harness, the dry-run pipeline, the PostgreSQL Read SQL goldens, the SDL and CSDL tabs and the playground's dry-run mode. Slice U5 of the [data gateway plan](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices); E05 of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#e05-preview-postgresql-sql-in-the-playground-u5).

## Outcome

A developer opens the Schema explorer's **GraphQL SDL** and **OData $metadata** tabs of an analyzed PostgreSQL connection, then on the Playground's GraphQL or OData tab turns **Dry run** on, presses **Run** and sees the exact PostgreSQL `SELECT`, the parameter table (name, type, native type) and warnings, or the error code, while the database receives no call.

## OKRs

Pass/fail, verified by tests (PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs)).

| ID | Key result | Today | Verified by | Read when | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-2 | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once. | The legacy API has no cursor paging | This slice's part: the core seek goldens G1 and G4–G10 with the fake syntax (E05-REQ-05) and the PostgreSQL golden seek SQL on 19, 18 and 12 (E05-REQ-10); the mocked-driver paging and the 1,003-row contract test are E06 | E06 acceptance (PostgreSQL); E09 acceptance (Firebird) | 21.4, 21.7 |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`. The validated row count in `LIMIT`, `TOP` or `FETCH` is the only literal.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page or more than the connection's `maxPageSize`, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-8 — Insert write limit (Decision P5):** IF an insert carries more than 1,000 rows, THEN the gateway shall reject the insert with `write-limit-exceeded` before it generates any SQL.
- **INV-10 — Bounded writes:** IF a GraphQL update or delete has an empty filter, THEN the gateway shall refuse the write with `unbounded-write`.
- **INV-11 — Read-only views:** IF a write targets a view or a table without a primary key, THEN the gateway shall refuse the write.
- **INV-12 — Generated identity keys (Decision P3):** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys (Decision P3):** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-15 — Dry run:** IF a request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without any call to the target database.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-24 — Console design:** The console shall use beehexa.design strictly: `@beehexa/shadcn-vue`, the design tokens and the design rules.
- **INV-26 — Spec-first tests:** The default test command shall run without any database.

## Requirements

PRD trace: E05; CAP-7 (SDL, CSDL), CAP-9 (validator, GraphQL and OData translators, base read generator, golden harness), CAP-10 (dry run, playground), CAP-13 (PostgreSQL Read SQL goldens); OKR-2; INV-1, INV-2, INV-4, INV-5, INV-8, INV-10, INV-11, INV-12, INV-13, INV-15, INV-19, INV-24, INV-26 ([PRD E05](../../../prd-data-gateway/prd-data-gateway.md#e05-preview-postgresql-sql-in-the-playground-u5), [id map](../../../prd-data-gateway/requirement-id-map.md)). Each line is detailed in its story.

- **E05-REQ-01 — Validate:** WHEN a QueryIR reaches the validator, the validator shall check it against the snapshot, the connection policy and the capabilities.
- **E05-REQ-01 — Insert write limit:** IF an insert carries more than 1,000 rows, THEN the validator shall return `write-limit-exceeded` before the generator runs.
- **E05-REQ-01 — Read-only target:** IF a write targets a view or a table without a primary key, THEN the validator shall refuse the write.
- **E05-REQ-01 — Bounded writes:** IF an update or delete has an empty filter, THEN the validator shall return `unbounded-write`.
- **E05-REQ-02 — Translate GraphQL:** WHEN a GraphQL query or mutation arrives, the GraphQL translator shall return its QueryIR or a registry error.
- **E05-REQ-03 — Translate OData:** WHEN an OData read or key-addressed write arrives, the OData translator shall return the QueryIR of its GraphQL twin.
- **E05-REQ-04 — Generate reads:** WHEN a validated select reaches the base generator, the generator shall render the keyset seek and the `Limit+1` fetch.
- **E05-REQ-04 — Pack parts:** The base generator shall ask the dialect pack only for quoting, markers, limit text, NULL ordering and the LIKE escape.
- **E05-REQ-05 (OKR-2) — Seek goldens:** WHEN the seek goldens run with the fake syntax, the base generator shall produce the golden seek SQL with no database.
- **E05-REQ-06 — Same command:** WHEN equivalent GraphQL and OData reads are dry-run, the pipeline shall return the same compiled command.
- **E05-REQ-06 — Dry run:** WHEN a dry run is requested, the pipeline shall return the compiled command without calling the target database.
- **E05-REQ-06 — Harness reuse:** WHEN a dialect pack adds a golden folder, the shared harness shall run its cases without a harness change.
- **E05-REQ-07 — SDL and CSDL:** WHEN a connection has a current snapshot, the gateway shall serve its GraphQL SDL and OData CSDL generated from the snapshot and annotations.
- **E05-REQ-07 — Endpoint wiring:** The gateway shall route `/graphql` and `/odata` requests through the core translators, validator and read generator.
- **E05-REQ-07 — Read dry run:** IF a `/graphql` query or an `/odata` GET carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without calling the target database.
- **E05-REQ-08 — API schema tabs:** WHEN a developer opens the GraphQL SDL or OData `$metadata` tab, the console shall show the generated document.
- **E05-REQ-09 — Read SQL:** WHEN a validated select QueryIR targets PostgreSQL, the dialect pack shall make the core base generator emit one parameterized PostgreSQL `SELECT`.
- **E05-REQ-10 (OKR-2) — Golden seek SQL:** WHEN CI runs, the PostgreSQL read goldens shall fix the exact row-value and OR-expanded seek SQL on PostgreSQL 19, 18 and 12.
- **E05-REQ-11 — GraphQL playground:** The console playground shall preview GraphQL reads behind an opt-in "Dry run" toggle, off by default and never turned on by the console (Decision Y1).
- **E05-REQ-11 — Connection label:** The playground shall show the connection name and dialect a run targets, as a display-only label with no warning or dialog.
- **E05-REQ-12 — OData playground:** The playground shall offer an OData tab with the same Dry run toggle and connection label.
- **E05-REQ-13 — PostgreSQL SDL and CSDL fragments:** WHEN the SDL and CSDL generators project the PostgreSQL fixture snapshot, they shall produce the golden SDL and CSDL fragments.

## Story Coverage Matrix

Build order: 21.1, 21.2, 21.3, 21.4, 21.5, 21.6, 21.7, 21.8, 21.9 (table order of [tickets.toml](tickets/tickets.toml)).

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **21.1** [Validate QueryIR against the snapshot, policy and capabilities](tickets/story-validate-queryir.md) | V1–V15 validator with write guards and the 1,000-row insert limit; accepted through 21.8 (`page-size-exceeded` in the errors panel) | E05-REQ-01 | INV-2, INV-5, INV-8, INV-10, INV-11, INV-12, INV-13, INV-19 | none |
| **21.2** [Translate GraphQL requests into QueryIR](tickets/story-translate-graphql-to-queryir.md) | GraphQL parse into QueryIR and the shared QueryIR goldens; accepted through 21.8 (03 example SQL, `one-root-field-only`) | E05-REQ-02 | INV-2, INV-19 | none |
| **21.3** [Translate OData requests into QueryIR](tickets/story-translate-odata-to-queryir.md) | OData parse into the same QueryIR, runtime `EdmModel` and its cache; accepted through 21.9 (same SQL as GraphQL, `skip-not-supported`) | E05-REQ-03 | INV-2, INV-11, INV-19 | none |
| **21.4** [Generate read SQL in the base SqlGenerator](tickets/story-generate-read-sql.md) | Base read generator: projection, filter, NULL-aware keyset seek, `Limit+1`, count; accepted through 21.8 (nullable-order preview) | E05-REQ-04, E05-REQ-05 | INV-1, INV-4 | OKR-2 |
| **21.5** [Compile GraphQL and OData requests through the golden harness and the dry-run pipeline](tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) | `QueryPipeline` dry run, fake pack as unit seam, `GoldenSuite<TPack>` harness; accepted through 21.8 (same SQL on both tabs, zero driver calls) | E05-REQ-06 | INV-1, INV-4, INV-15, INV-19, INV-26 | none |
| **21.6** [Developers read the generated GraphQL SDL and OData $metadata](tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) | Schema projection, SDL and CSDL, `/graphql` and `/odata` read dry run + SDL and `$metadata` tabs; PostgreSQL SDL and CSDL fragment goldens | E05-REQ-07, E05-REQ-08, E05-REQ-13 | INV-1, INV-2, INV-4, INV-15, INV-19, INV-24 | none |
| **21.7** [Read SQL for PostgreSQL](tickets/story-read-sql-postgresql.md) | PostgreSQL syntax, Read part, read and protocol goldens on 19, 18, 12; accepted through 21.8 (exact golden R2 SQL) | E05-REQ-09, E05-REQ-10 | INV-1, INV-2, INV-4, INV-15, INV-19 | OKR-2 |
| **21.8** [Developers preview a GraphQL read's PostgreSQL SQL in the playground](tickets/story-developers-preview-a-graphql-reads-postgresql-sql-in-the-playground.md) | Playground page, connection label, GraphQL editor with SDL completion, headers panel, Dry run toggle, SQL preview and errors panel | E05-REQ-11 | INV-15, INV-19, INV-24 | none |
| **21.9** [Developers preview an OData read's PostgreSQL SQL in the playground](tickets/story-developers-preview-an-odata-reads-postgresql-sql-in-the-playground.md) | OData tab with `$metadata` completion, shared Dry run toggle, SQL preview and OData errors | E05-REQ-12 | INV-15, INV-19, INV-24 | none |

## Done when

- In the console, on the Playground GraphQL tab of the analyzed PostgreSQL connection `sales-pg` (mocked Npgsql driver, no database) with **Dry run** on, **Run** of the 03 read example shows exactly the story 21.7 golden R2 `SELECT` and the parameter table `@p0`, `@p1` String `varchar(20)`, `@p2` Decimal `decimal(12,2)`, with no value shown and zero driver calls (INV-15, INV-19).
- On the OData tab, the 04 example path previews the same PostgreSQL SQL as the GraphQL tab; `$skip=10` shows `skip-not-supported`, and the GraphQL `orders(first: 1001)` shows `page-size-exceeded` (INV-5).
- The Schema explorer's **GraphQL SDL** and **OData $metadata** tabs of `sales-pg` show the generated documents, and a never-analyzed PostgreSQL connection shows `not-analyzed` with **Run analyze**.
- OKR-2 (E05 part) passes: the core seek goldens G1 and G4–G10 (story 21.4) and the PostgreSQL seek goldens R1 and R4–R11 on 19, 18.7 and 12.22 (story 21.7) match exactly.
- Every story's Verify line passes; the default test command runs every unit, golden and API test with no database (INV-26), and the fake dialect pack appears only in unit and golden tests, never in a console acceptance (Decision Z4).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the story 17.1 architecture test.

## Boundaries

- Non-goal: real reads, the results table, Next page and the signed cursor codec (U6, epic 22); the write generator, write execution, the mutation dry run and playground writes (U7, epic 23); the Firebird pack (U9, epic 25).
- Non-goal (roadmap, Decision Z2): MCP agent access, including `rdbms_validate_query` (it reuses `DryRunQuery` when MCP returns), the system mode and the connection environment, so no environment or system-mode badge in the playground.
- Non-goal (roadmap, Decision Z3): the Read SQL of SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+ and SQL Server 2008; Oracle is set aside.
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests or connections (deferred to a later plan, decision 2026-12-12).
- Touch point: neutral contracts, QueryIR, the dialect registry, the executor contract and the scripted ADO.NET doubles — consumed by every story here; owner: stories 19.1 and 19.2.
- Touch point: the PostgreSQL pack's Connect part — extended with the Read part by story 21.7; owner: story 19.4.
- Touch point: analyzed snapshots, server facts and annotations — read by the projection, SDL and CSDL; owner: stories 20.1, 20.2 and 20.4.
- Touch point: the console shell's Playground page and navigation — the playground lives in it; owner: story 17.2.
- Touch point: the cursor codec port of the translators — the signed codec arrives with story 22.4; execution of `/graphql` and `/odata` reads replaces the 501 branch in stories 22.3 and 22.5.
- Touch point: the golden harness, the read generator and the playground — reused by the write generator (story 23.1), the PostgreSQL Write SQL (story 23.3), playground writes (story 23.6) and the Firebird Read SQL (story 25.3).

## References

- parent — [initiative-data-gateway](../../initiative-data-gateway.md), sections Capabilities, Invariants, Notes
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#e05-preview-postgresql-sql-in-the-playground-u5), section E05; [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs)
- architecture — [arch-data-gateway.md](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices), sections Delivery slices (U5), Decisions log (Z2–Z5), [Testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2)
- design — [13-core-pipeline-and-dialect-packs.md](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), sections Pipeline, Dialect pack, Testing at the seams
- design — [13-core-pipeline-contracts.md](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#query-pipeline-and-golden-harness), sections Validator, GraphQL translator, OData translator, Base SQL generator: reads, Query pipeline and golden harness, Shared test seams
- design — [02-query-ir-and-dialects.md](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#validator-rules), sections QueryIR, Validator rules, Generated SQL examples
- design — [03-graphql.md](../../../arch-data-gateway/detail-design/03-graphql.md#dry-run-decision-2026-12-12), [04-odata.md](../../../arch-data-gateway/detail-design/04-odata.md#metadata-and-dry-run-routes-r4), [05-cursor-pagination.md](../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form), [06-analyze-and-annotations.md](../../../arch-data-gateway/detail-design/06-analyze-and-annotations.md#merge-into-descriptions)
- design — [08-bff-and-client.md](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground), sections Schema explorer, Playground, Playground OData tab
- design — [dialects/postgresql.md](../../../arch-data-gateway/detail-design/dialects/postgresql.md#syntax-per-area), sections Syntax per area, Version variants, Type map, Testing
- design — [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry), section Error-code registry

## Notes

- Decision: 2026-12-14 (Decisions Z2–Z5, re-cut; [spine Delivery slices](../../../arch-data-gateway/arch-data-gateway.md#delivery-slices)). New epic for slice U5 (PRD E05, initiative epic 21). It absorbs old E03 stories 2, 3, 4 and 5 (now 21.1–21.4), the golden harness and dry-run pipeline part of old E03 story 8 (21.5), old E05 story 2 without the mutation dry run (21.6), the SDL and CSDL fragment goldens of old E11 story 1 (into 21.6, E05-REQ-13), the golden SQL part of old E11 story 7 (21.7) and the dry-run parts of old E06 stories 4 and 6 (21.8, 21.9).
- Decision: 2026-12-14 (Decision Z4, split). Parts that left this slice: the end-to-end read and write execution of old E03 story 8 (stories 22.3 and 23.4); the mutation dry run of old E05 story 2 (story 23.6); the mocked-driver execution of old E11 story 7 (story 22.2); the real runs and paging of old E06 stories 4 and 6 (story 22.6). Each story's Notes name the moved lines.
- Decision: 2026-12-14 (Decision Z4). Every story ends with a console check on PostgreSQL. Stories 21.1, 21.2, 21.4, 21.5 and 21.7 are built here, reach review on their unit and golden tests, and are done when their console row passes through story 21.8; story 21.3 likewise through story 21.9. Stories 21.6, 21.8 and 21.9 are visible on their own. The fake dialect pack stays a unit-test seam, never an acceptance surface.
- Decision: 2026-12-14 (Decision Z4, console fixture). Every console check runs against the analyzed PostgreSQL connection `sales-pg`: dialect `postgresql`, server 19.0, the core fixture `sales-snapshot.json` as its current snapshot, the PostgreSQL pack with a mocked Npgsql driver and a driver spy, so each preview equals the story 21.7 golden for the same request.
- Decision: 2026-12-14 (Decision Z2). No release-1 story here cites the system mode, the connection environment, INV-16 or OKR-3: the playground run bar shows the connection name and dialect only, and `DataAccessContext` has no `Environment` ([03 wiring contracts](../../../arch-data-gateway/detail-design/03-graphql.md#schema-projection-and-data-plane-wiring-contracts-r4)).
- Decision: 2026-12-14 (Decision Z3). PostgreSQL is the release-1 reference dialect: its Read SQL (story 21.7) no longer waits on the SAP SQL Anywhere pack (old `10.7`); the Firebird Read SQL (story 25.3) follows it in U9.
- Decision: 2026-12-14 (Decision Z5). Release-1 OKRs are OKR-1 and OKR-2; this slice moves OKR-2 through the core seek goldens (story 21.4) and the PostgreSQL golden seek SQL (story 21.7).
- Decision: 2026-12-12 Decisions D (dry run is `X-Dry-Run: true`; no validate endpoint) and E (one error-code registry) apply unchanged ([spine decisions log](../../../arch-data-gateway/arch-data-gateway.md#decisions-log)).
- Decision: 2026-12-14 (Decisions P1 and P6). The core pipeline is designed first, contracts-first, in [13](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md), [13a](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md) and [02](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md); per-dialect code lives only in a dialect pack.
- Decision: 2026-12-14 (validation finding "second spec"). The signatures, records, canonical formats, rendering tables, fakes and harness layout live in [13a](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md); the stories keep their EARS lines and acceptance tables.
- Decision: 2026-12-14 (Decision P5, user; supersedes the P4 write caps). One fixed write limit of 1,000 rows: validator V15 rejects a larger insert before any SQL (story 21.1); the affected-row limit is the executor's (story 23.2).
- Decision: 2026-12-14 (Decision P3, user). Identity and generated primary keys: an omitted key is generated and a supplied key is written as given; the validator accepts both (story 21.1), and PostgreSQL 19 is the first acceptance target (story 21.7).
- Decision: 2026-12-14 (Decisions Y5 and Y6, user). The validator returns one error per request, the first failing rule in V1–V15 order; a null inside `In` returns `use-is-null` (story 21.1).
- Decision: 2026-12-14 (Decision Y13, architect R&D). A keyless table or view is a complex type read through a function import in the EDM model and CSDL (stories 21.3 and 21.6).
- Decision: 2026-12-14 (Decision Y1, user). Dry run is an opt-in console toggle, off by default and never turned on by the console; no warning or dialog appears before a run (stories 21.8 and 21.9).
- Decision: 2026-12-14 (user, UX basis; initiative Notes). The console follows the dashboard-v2 FSD patterns and beehexa.design (INV-24), with screens and states from [08](../../../arch-data-gateway/detail-design/08-bff-and-client.md#playground); no `DESIGN.md` or `EXPERIENCE.md` is planned.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's specification; verify with unit, golden and mocked-driver tests. A real-database test is opt-in (`[Trait("Category","RealDb")]`), runs only on a DevOps environment the user designates, and removes everything it created; open claims go to the [Real-DB claims list](../epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never block a story.
- Decision: 2026-12-14 (architect r16; source: [13a cursor port](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#keyset-order-values-cursor-port-and-translation-context)). Before story 22.4 ships the signed cursor codec, a U5 dry run with `after` or `$skiptoken` answers 400 `cursor-invalid` through an interim codec that refuses every token (story 21.6, AC2-25); U5 issues no cursor, so the answer matches the signed codec's for any token a client can hold. No new registry code; story 22.4 replaces the binding.
- Decision: 2026-12-14 (product owner, Decision Z4 re-cut). Requirement ids renumbered from the old epic-local ids: old core pipeline epic REQ-02 → E05-REQ-01, REQ-03 → E05-REQ-02, REQ-04 → E05-REQ-03, REQ-05 → E05-REQ-04, REQ-09 → E05-REQ-05, REQ-08 → E05-REQ-06; old schema and monitoring epic REQ-02 → E05-REQ-07, REQ-06 → E05-REQ-08; old PostgreSQL epic REQ-03 → E05-REQ-09, REQ-05 → E05-REQ-10, REQ-02 → E05-REQ-13; old query epic REQ-04 → E05-REQ-11, REQ-06 → E05-REQ-12; E05-REQ-13 is the PostgreSQL SDL and CSDL fragment goldens (old PostgreSQL REQ-02 part). Old ids not listed are on the product roadmap or belong to another slice.
