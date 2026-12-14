---
id: 7
type: story
title: "Read SQL for Oracle"
parent: "epic-gw-dialect-oracle"
covers: ["REQ-03"]
okrs: []
invariants: ["INV-19", "INV-5", "INV-7", "INV-1", "INV-2"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/oracle.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-oracle.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1]
refined: false
hitl: false
risk: medium
---

# Read SQL for Oracle

## Description

The Oracle pack's `ISqlSyntax` read parts (`QuoteIdentifier`, `ParameterName`, `LimitClause`, `NullsOrdering`) plug into the core base generator, so every validated select QueryIR, from GraphQL or OData alike, becomes one parameterized Oracle `SELECT`; `ITypeMapper.ToDbType` binds each parameter by native type, and `SyntaxFor(ServerInfo)` returns the variant for Oracle 12c+ (ignored for now).

## Requirements

- **REQ-03 — Syntax (draft):** The `oracle` pack's `ISqlSyntax` shall render quoting `"X"`, parameters `:p0` (`BindByName=true`), page clause `FETCH FIRST n ROWS ONLY` and NULL ordering `NULLS FIRST/LAST`; the core base generator renders the seek (OR-expanded + leading bound) with them ([dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md#syntax-per-area)).
- **REQ-03 — Never emitted:** nothing beyond the shared rules; offsets are never used (keyset only).
- **REQ-03 — Version variants (draft):** `SyntaxFor(ServerInfo)` shall return the variant for Oracle 12c+ (ignored for now) ([13 open items](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#open-items)).
- **REQ-03 — Binding:** `ITypeMapper.ToDbType` shall bind every parameter by native type ([02 binding rules](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#binding-rules-decision-2026-12-12)); decimals beyond .NET `decimal` are read as strings.
- **REQ-03 — Protocol through the pack:** A small set of GraphQL and OData read requests shall produce the exact Oracle SQL through the core pipeline, the same SQL for equivalent requests; dry run returns this SQL with no target call.

## Invariants & Boundaries

- Binding invariants (placeholder, set when Oracle is refined): `INV-19` (no secret exposure), `INV-5` (page size), `INV-7` (time and size bounds), `INV-1` (parameter values), `INV-2` (snapshot identifiers)
- Must not change: the legacy service under `src/SimpleRDBMSRestfulAPI`; the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) (implement them, do not fork them).
- Out of scope: other dialects; the translators, validator, base generator and executor (core pipeline); endpoints and console (R5, R6); audit, telemetry, rate limit, blacklist, IAM (deferred to a later plan).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03 | Golden: the shared `orders` QueryIR of [02](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#generated-sql-examples) through the core harness | Exact Oracle SQL text and parameter list (names, native types, values) | Golden test (no DB) |
| REQ-03 | Golden: every operator, `in`, `isNull`, LIKE with `%` and `_`, and the [05](../../../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form) seek cases (same direction, mixed directions, nullable cursor column) | Exact predicate, ORDER BY and page clause | Golden test (no DB) |
| REQ-03 | The same QueryIR with each `ServerInfo` variant of the dialect design | The variant's golden SQL | Golden test (no DB) |
| REQ-03 | The [03](../../../../arch-data-gateway/detail-design/03-graphql.md#request--response-examples) example query and the equivalent [04](../../../../arch-data-gateway/detail-design/04-odata.md#example) URL through the pack | Identical Oracle SQL and parameters | Golden test (no DB) |
| REQ-03 | Mocked Oracle driver returning 120 fixture rows, page size 50 | Pages of 50, 50, 20 with no duplicate or skipped id | Integration (mocked driver) |
| REQ-03 | `X-Dry-Run: true` | Oracle SQL and parameter types returned; driver spy sees no call | Integration |
| REQ-03 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): three pages over a table the test creates on a Oracle server | Same rows as the mocked run, no duplicates; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported | Real-DB test (opt-in) |

Verify: Golden tests fix the Oracle SQL and parameters for the shared orders QueryIR and the 05 seek cases per version variant, and the example GraphQL query and the equivalent OData URL produce the same Oracle SQL through the pack; against a mocked Oracle driver the pipeline pages 120 rows with no duplicate or skipped row.

## References

- parent — [epic-gw-dialect-oracle](../epic-gw-dialect-oracle.md), section Requirements
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [Oracle dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md)
- research — [Oracle dialect digest](../../../../research-data-gateway/digests/dialect-oracle.md)
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)

## Notes

- Ignored for now by user decision O1 (2026-12-14); not refined or scheduled until the user brings it back.
- Unknown: Oracle is ignored for now (Decision O1, 2026-12-14); does the user bring Oracle back into the plan?
- Decision: 2026-12-14 (Decision P1). Replaces former stories 2 and 4, the GraphQL and OData read stories of Decision O3: after translation both protocols reach the generator as the same QueryIR, so one story writes and tests the read syntax once ([13](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#why-this-document-exists)); ids 2 and 4 are not reused. Planned, `refined: false`.
- Waits on [core story 5](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-generate-read-sql.md) (base read generator) and [core story 8](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md) (golden harness), and on [R5 story 3](../../../../initiative-data-gateway/tickets/epic-gw-u6-read-and-page-postgresql-rows/tickets/story-page-with-keyset-cursors.md) (cursor codec) for the paging case; the intra-epic `after` is story 1 (Analyze); standalone boards cannot declare cross-epic `after`; verify before starting.
- Assumption (judgment call, 2026-12-14): the schema-drift error numbers are mapped by `IErrorMapper` in story 8 (Write SQL and errors); until it ships, a read on a drifted schema returns `database-error`.
- To refine:
  - Confirm every row of the [dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md) against the official reference and record the evidence in the [research digest](../../../../research-data-gateway/digests/dialect-oracle.md)
  - The `SyntaxFor(ServerInfo)` variants: Oracle 12c+ (ignored for now)
  - Golden SQL for every operator, LIKE escaping and the `in` list limit
  - Native-type binding and big-decimal reads for the driver
  - The small set of GraphQL and OData requests used as protocol-through-pack goldens
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver from the engine reference; the real-DB case runs only on a DevOps-provided environment designated by the user, and its claims are listed in the [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md). It never blocks the story.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
