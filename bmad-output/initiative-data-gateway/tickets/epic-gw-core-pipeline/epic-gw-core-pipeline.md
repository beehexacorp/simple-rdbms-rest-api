---
type: epic
title: "Every GraphQL and OData request runs through one dialect-neutral core pipeline"
parent: initiative-data-gateway
covers: ["E03", "CAP-9", "CAP-10", "CAP-11"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5", "INV-6", "INV-7", "INV-8", "INV-9", "INV-10", "INV-11", "INV-12", "INV-13", "INV-15", "INV-19", "INV-20", "INV-26"]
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
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/01-connections.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md
  - simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/10-minimal-api-catalog.md
after: []
status: dropped
refined: true
risk: high
---

# Every GraphQL and OData request runs through one dialect-neutral core pipeline

> **Dropped 2026-12-14 (Decision Z4).** Superseded by the release-1 slices U1–U9; see the [initiative](../../initiative-data-gateway.md) and the Notes below. Kept as history.

## Description

Every GraphQL and OData request becomes one neutral query model, is validated once, is compiled to SQL by one base generator and runs through one executor, so each dialect only adds its pack. The pipeline is proven end to end on a fake dialect pack with no database. It owns CAP-9 and the CAP-10 and CAP-11 contracts of the [PRD](../../../prd-data-gateway/prd-data-gateway.md#epic-map); the design is [13](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md) with its contracts in [13a](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md).

## Outcome

A developer runs a GraphQL query and the equivalent OData URL, a mutation and an upsert through the fake dialect pack in the test suite and gets the same compiled command, rows or affected counts, or the exact registry error code, with no database; each dialect pack then plugs in without touching the pipeline.

## OKRs

Copied from the PRD [OKRs](../../../prd-data-gateway/prd-data-gateway.md#okrs); pass/fail, verified by tests. This epic owns the E03 part of the measurement.

| ID | Measure | Baseline | Pass condition | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- |
| OKR-2 | Paging with no duplicate or skipped rows | The legacy API has no cursor paging | Every page sequence through GraphQL, OData and the system-entity lists returns each row exactly once | Core part: golden seek SQL with the fake pack (the 1,003-row and nextLink contract tests are E06; per-dialect seek goldens are each pack's Read SQL story) | 5 |

## Invariants

- **INV-1 — Parameter values:** The gateway shall bind every value in generated SQL as a typed `DbParameter`.
- **INV-2 — Snapshot identifiers:** The gateway shall take every table and column identifier only from the current schema snapshot.
- **INV-3 — One table, no raw SQL:** The gateway shall execute only SQL that the core pipeline compiles from a single-table request.
- **INV-4 — Deterministic SQL:** The core pipeline shall generate the same SQL text and parameters for the same input and dialect.
- **INV-5 — Page size:** IF a request asks for more than 1,000 rows per page, THEN the gateway shall reject the request with `page-size-exceeded`.
- **INV-6 — Native type binding:** The dialect pack shall bind each parameter by the column's native type.
- **INV-7 — Time and size bounds:** The gateway shall cap a connect at 10 s and a command at 30 s.
- **INV-8 — Insert write limit:** IF an insert carries more than 1,000 rows, THEN the gateway shall reject the insert with `write-limit-exceeded` before it generates any SQL.
- **INV-9 — Affected-row write limit:** IF an update, delete or upsert affects more than 1,000 rows, THEN the gateway shall roll back that write.
- **INV-10 — Bounded writes:** IF a GraphQL update or delete has an empty filter, THEN the gateway shall refuse the write with `unbounded-write`.
- **INV-11 — Read-only views:** IF a write targets a view or a table without a primary key, THEN the gateway shall refuse the write.
- **INV-12 — Generated identity keys:** WHEN an insert or upsert omits an identity or generated primary key, the gateway shall let the database generate the key.
- **INV-13 — Supplied identity keys:** WHEN an insert or upsert supplies an identity or generated primary key, the gateway shall write the supplied value.
- **INV-15 — Dry run:** IF a request carries `X-Dry-Run: true`, THEN the gateway shall return the compiled SQL without any call to the target database.
- **INV-19 — No secret exposure:** The gateway shall not return or log a connection secret, a key-ring secret or a parameter value.
- **INV-20 — One error registry:** The gateway shall take every error code from the single error-code registry.
- **INV-26 — Spec-first tests:** The default test command shall run without any database.

## Requirements

PRD trace: CAP-9, CAP-10, CAP-11, OKR-2, INV-1, INV-2, INV-3, INV-4, INV-5, INV-6, INV-7, INV-8, INV-9, INV-10, INV-11, INV-12, INV-13, INV-15, INV-19, INV-20, INV-26 (former FR-15, FR-16, FR-17, FR-21, FR-22, FR-25, FR-36, NFR-01, NFR-03, NFR-04, NFR-11, NFR-14). Former FR-12 (now CAP-7, E05) and FR-23 (now CAP-13, E09–E15) are owned elsewhere; this epic supplies only their contracts ([PRD](../../../prd-data-gateway/prd-data-gateway.md), [id map](../../../prd-data-gateway/requirement-id-map.md)).

- **REQ-01 — Query model:** The core shall define one QueryIR that both translators produce and the base generator consumes.
- **REQ-01 — Contracts:** The core shall define the neutral service contracts and the dialect pack contract of [13a](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md).
- **REQ-01 — Registry:** WHEN a connection's dialect has a registered pack with the needed part, the registry shall return that pack.
- **REQ-01 — No pack:** IF no pack is registered for the dialect, THEN the registry shall return `dialect-not-supported`.
- **REQ-01 — Missing part:** IF the registered pack lacks the read or write part, THEN the registry shall return that part's not-available code.
- **REQ-01 — Write limit value:** The core shall define one fixed write limit of 1,000 rows for every database write.
- **REQ-02 — Validate:** WHEN a QueryIR reaches the validator, the validator shall check it against the snapshot, the connection policy and the capabilities.
- **REQ-02 — Insert write limit:** IF an insert carries more than 1,000 rows, THEN the validator shall return `write-limit-exceeded` before the generator runs.
- **REQ-02 — Read-only target:** IF a write targets a view or a table without a primary key, THEN the validator shall refuse the write.
- **REQ-02 — Bounded writes:** IF an update or delete has an empty filter, THEN the validator shall return `unbounded-write`.
- **REQ-03 — Translate GraphQL:** WHEN a GraphQL query or mutation arrives, the GraphQL translator shall return its QueryIR or a registry error.
- **REQ-04 — Translate OData:** WHEN an OData read or key-addressed write arrives, the OData translator shall return the QueryIR of its GraphQL twin.
- **REQ-05 — Generate reads:** WHEN a validated select reaches the base generator, the generator shall render the keyset seek and the `Limit+1` fetch.
- **REQ-05 — Pack parts:** The base generator shall ask the dialect pack only for quoting, markers, limit text, NULL ordering and the LIKE escape.
- **REQ-06 — Generate writes:** WHEN a validated write reaches the base generator, the generator shall render it through the pack's write form.
- **REQ-06 — Identity keys:** WHEN an insert or upsert omits a single-column identity key, the generator shall let the database generate the key.
- **REQ-07 — Execute:** WHEN a compiled command runs, the executor shall run it over ADO.NET within the connection's time budget.
- **REQ-07 — Bounded read:** WHEN a read runs, the executor shall read at most one row beyond the page size.
- **REQ-07 — Transaction:** WHEN a write runs, the executor shall run all its statements in one transaction.
- **REQ-07 — Affected-row limit:** IF an update, delete or upsert affects more than 1,000 rows, THEN the executor shall roll back and return `write-limit-exceeded`.
- **REQ-07 — Statement timeout:** IF a command outlasts the connection's time budget, THEN the executor shall cancel it and return `statement-timeout`.
- **REQ-07 — Driver failure:** IF the driver throws, THEN the executor shall return the pack-mapped registry code without values or driver text.
- **REQ-08 — End to end:** WHEN equivalent GraphQL and OData examples run through the fake pack, the pipeline shall return the same compiled command.
- **REQ-08 — Dry run:** WHEN a dry run is requested, the pipeline shall return the compiled command without calling the target database.
- **REQ-08 — Harness reuse:** WHEN a dialect pack adds a golden folder, the shared harness shall run its cases without a harness change.
- **REQ-09 (OKR-2) — Seek goldens:** WHEN the seek goldens run with the fake pack, the base generator shall produce the golden seek SQL with no database.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Define the neutral pipeline contracts, QueryIR and the dialect registry](../epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) | Query model, service and pack contracts, registry, error codes, write limit value | REQ-01 | INV-2, INV-19, INV-20 | none |
| **2** [Validate QueryIR against the snapshot, policy and capabilities](../epic-gw-u5-preview-postgresql-sql/tickets/story-validate-queryir.md) | Validator rules, write and upsert guards, insert write limit | REQ-02 | INV-2, INV-5, INV-8, INV-10, INV-11, INV-12, INV-13, INV-19 | none |
| **3** [Translate GraphQL requests into QueryIR](../epic-gw-u5-preview-postgresql-sql/tickets/story-translate-graphql-to-queryir.md) | GraphQL reads and mutations to QueryIR | REQ-03 | INV-2, INV-19 | none |
| **4** [Translate OData requests into QueryIR](../epic-gw-u5-preview-postgresql-sql/tickets/story-translate-odata-to-queryir.md) | Runtime model, OData reads and key writes to the same QueryIR | REQ-04 | INV-2, INV-11, INV-19 | none |
| **5** [Generate read SQL in the base SqlGenerator](../epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md) | Select, filter, NULL-aware keyset seek, `Limit+1`, count | REQ-05, REQ-09 | INV-1, INV-4 | OKR-2 |
| **6** [Generate write and upsert SQL in the base SqlGenerator](../epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md) | Insert, update, delete and upsert forms, identity keys, read-back plan | REQ-06 | INV-1, INV-4, INV-12, INV-13 | none |
| **7** [Execute compiled commands in the CommandExecutor](../epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md) | ADO.NET executor, time budget, transactions, affected-row write limit, error mapping | REQ-07 | INV-6, INV-7, INV-9, INV-19 | none |
| **8** [Run GraphQL and OData end to end through a fake dialect pack](../epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) | Pipeline wiring, fake pack, dry run, shared golden harness | REQ-08 | INV-1, INV-3, INV-4, INV-15, INV-19, INV-26 | none |

## Done when

- OKR-2 (E03 part) passes: the seek goldens with the fake pack produce the golden seek SQL, including NULL and mixed-direction keys (story 5).
- The fake dialect pack runs the 03 and 04 example reads, a mutation and an upsert end to end; equivalent GraphQL and OData requests produce the same compiled command, and a dry run makes zero driver calls (INV-15).
- The write limit holds (INV-8, INV-9): an insert of 1,000 rows passes and one of 1,001 rows returns `write-limit-exceeded` before any SQL; an update affecting 1,001 rows rolls back and one affecting 1,000 rows commits.
- A command blocked past its 30 s budget returns `statement-timeout`, and no log or error holds a parameter value (INV-7, INV-19).
- Every story's Verify line passes in the default test command with no database (INV-26).
- No change under `src/SimpleRDBMSRestfulAPI` (INV-25), proven by the E01 story 1 architecture test.

## Boundaries

- Non-goal: any dialect's syntax, catalog SQL, type names, driver or error numbers (one dialect pack epic per dialect, E09–E15, Decision P1).
- Non-goal: HTTP endpoints, protocol response shaping, the cursor token codec, SDL/CSDL serving, the playground and console pages (E04–E07).
- Non-goal: Audit, Telemetry, Rate limit, Blacklist, IAM integration and secure requests or connections (deferred to a later plan, decision 2026-12-12).
- Touch point: neutral contracts, dialect registry and error codes — consumed by E04 Connect and every pack's Connect story; owner: epic-gw-core-pipeline.
- Touch point: translators and the runtime OData model — consumed by E05 (SDL/CSDL), E06 and E07; owner: epic-gw-core-pipeline.
- Touch point: query pipeline, fake pack and golden harness — consumed by E06, E07 and every pack's Read SQL and Write SQL stories; owner: epic-gw-core-pipeline.

## References

- parent — [initiative-data-gateway.md](../../initiative-data-gateway.md), sections Capabilities, Invariants
- prd — [prd-data-gateway.md](../../../prd-data-gateway/prd-data-gateway.md#epic-map), sections OKRs, Invariants, E03
- design — [13-core-pipeline-and-dialect-packs.md](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#testing-at-the-seams), sections Pipeline, Dialect pack, Testing at the seams, Notes
- design — [13-core-pipeline-contracts.md](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md), every section (the contracts the stories build)
- design — [02-query-ir-and-dialects.md](../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md), sections QueryIR, Validator rules, Upsert contract, Execution
- design — [03-graphql.md](../../../arch-data-gateway/detail-design/03-graphql.md), [04-odata.md](../../../arch-data-gateway/detail-design/04-odata.md), [05-cursor-pagination.md](../../../arch-data-gateway/detail-design/05-cursor-pagination.md), [10-minimal-api-catalog.md](../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry)
- architecture — [arch-data-gateway.md](../../../arch-data-gateway/arch-data-gateway.md#decisions-log), sections Delivery slices, Decisions log (P1–P6), Testing policy

## Notes

- Decision: 2026-12-14 (Decision P1, approved). New epic. It takes the dialect-neutral contract work of former R4 story 1 (stories 1, 2, 8), former R5 story 1 (stories 5, 8), former R6 story 3 (stories 2, 3, 4, 6) and the guard and transaction parts of R6 stories 1 and 2 (stories 2, 6, 7).
- Decision: 2026-12-14 (Decision P6, user). Contracts first: story 1 is a contracts story that unblocks E04 and every pack's Connect story before any vertical slice runs. This is the user's slicing decision, not a slicing defect.
- Decision: 2026-12-14 (Decision P5, user; supersedes the P4 write caps). One fixed write limit of 1,000 rows (`Limits.MaxWriteRows`, story 1): validator V15 rejects a larger insert before any SQL (story 2); the executor rolls back an update, delete or upsert above it (story 7). The connection policy has no write-cap fields.
- Decision: 2026-12-14 (Decision P3 clarification, AD-28). An upsert that omits a single-column identity primary key renders the pack's Insert form (story 6); an upsert that omits a non-identity key still returns `validation-failed` (story 2).
- Decision: 2026-12-14 (Decision P3, user). Identity and generated primary keys: an omitted key is generated, a supplied key is written as given, for insert and upsert in every dialect (stories 1, 2, 6).
- Decision: 2026-12-14 (validation finding "second spec"). The signatures, records, canonical formats, rendering tables, fakes and harness layout moved from the stories to [13a](../../../arch-data-gateway/detail-design/13-core-pipeline-contracts.md); the stories keep their EARS lines and acceptance tables. Library choices and R&D sources are in [13 Notes](../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#notes) and the story Notes.
- Decision: 2026-12-14 (PRD id reshape). Local invariants replaced by PRD ids: "Legacy untouched" → INV-25 (proven by E01 story 1); "No secrets out" → INV-19; "Hard limits" → INV-5 and INV-7, with the write limit INV-8 and INV-9; "Parameters only" → INV-1 and INV-2.
- Decision: 2026-12-14 (format). Story requirements are written as atomic EARS lines; the acceptance tables stay as the verification contract.
- Decision: 2026-12-14 (sequencing). In-epic order: story 1 first; 2 and 3 after 1; 4 after 1 and 3; 5 after 1 and 2; 6 after 3 and 5; 7 after 5 and 6; 8 after 2, 3, 4, 6 and 7. Stories 2 and 3 can run in parallel once story 1 is done.
- Waits on "1.1" because: story 1 adds the core projects to the gateway solution and test projects that E01 story 1 creates.
- Decision: 2026-12-14 (downstream pins, information only; set by the consuming epics). E04 story 1 waits on "3.1", "3.7" and "3.8". Each pack's Connect and Analyze stories wait on "3.1" and "3.7". Each pack's Read SQL story waits on "3.5" and "3.8"; its Write SQL story waits on stories 6 and 7 ("3.6", "3.7"). E05–E07 core needs are set by their owners.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). The core needs no database: unit tests, golden tests and a fake dialect pack with mocked drivers are the CI gate. See the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (Decision O1). The first real pack is [Firebird](../epic-gw-dialect-firebird/epic-gw-dialect-firebird.md); console acceptance of E05–E07 runs on it.
- Decision: 2026-12-14 (Decision Y4, architect R&D; closes validation finding S7). Create idempotency is not supported in this phase: a retried `POST` or `create` may insert twice, the gateway ignores `Idempotency-Key`, and clients read by key before retrying; the owner is E07 ([03 mutation endpoint contract](../../../arch-data-gateway/detail-design/03-graphql.md#mutation-endpoint-contract-r6), [04 idempotency of creates](../../../arch-data-gateway/detail-design/04-odata.md#idempotency-of-creates)).
- Parked: new Analyze registry codes (validation finding S8); the core adds no registry code for Analyze.
- Dropped: 2026-12-14 (Decision Z4, user; Decisions Z2 and Z3). This epic is superseded by the UI-visible slices U1–U9 (initiative epics 17–25). Its stories moved with `tickets.py move` (old story → new ref): 1 → 19.1, 7 → 19.2, 2 → 21.1, 3 → 21.2, 4 → 21.3, 5 → 21.4, 8 → 21.5, 6 → 23.1; story 7 split into 19.2 (open and classification), 22.1 (read execution) and 23.2 (write execution); story 8 split into 21.5 (golden harness and dry-run pipeline), 22.3 (end-to-end read) and 23.4 (end-to-end write). The epic file is kept unchanged below as history; the requirements now live in the U-slice epics.
