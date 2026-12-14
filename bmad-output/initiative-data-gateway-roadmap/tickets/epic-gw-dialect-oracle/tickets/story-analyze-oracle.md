---
id: 1
type: story
title: "Analyze Oracle"
parent: "epic-gw-dialect-oracle"
covers: ["REQ-02"]
okrs: []
invariants: ["INV-19", "INV-5", "INV-7", "INV-1", "INV-2"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/oracle.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-oracle.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [6]
refined: false
hitl: false
risk: high
---

# Analyze Oracle

## Description

The Oracle pack's `ISchemaReader` reads the catalog into the normalized schema snapshot (tables, views, columns, types, nullability, PK, unique, FK, identity, comments, row estimate) and computes the drift fingerprint; its `ITypeMapper` maps every native type to a snapshot `ScalarType` (and so to a GraphQL scalar and an EDM type); the pack also provides the health-check query.

## Requirements

- **REQ-02 — Catalog SQL (draft):** The `oracle` pack's `ISchemaReader.ReadAsync` shall read the catalog with static SQL over the sources listed in the [dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md#analyze--catalog-queries), with schema/owner filters as parameters, inside the 30 s command timeout.
- **REQ-02 — Type map (draft):** The pack's `ITypeMapper.ToScalar` shall map each native type to a snapshot `ScalarType` per the [dialect type map](../../../../arch-data-gateway/detail-design/dialects/oracle.md#type-map--native-type--snapshot-type--graphql--edm); an unmapped type marks the column `unsupported` and is reported in the analyze summary.
- **REQ-02 — SDL and CSDL:** For the Oracle fixture schema, the dialect-neutral R4 generators shall produce the golden GraphQL SDL fragment and OData CSDL fragment from the normalized snapshot.
- **REQ-02 — Health and drift queries (draft):** The pack shall provide the health-check query and `ISchemaReader.FingerprintAsync` with the drift-fingerprint rows query of the [dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md#analyze--catalog-queries), ordered with a binary collation and folded by the gateway.
- **REQ-02 — Errors (draft):** A catalog permission error shall end the run `failed` with `introspection-permission-denied`.

## Invariants & Boundaries

- Binding invariants (placeholder, set when Oracle is refined): `INV-19` (no secret exposure), `INV-5` (page size), `INV-7` (time and size bounds), `INV-1` (parameter values), `INV-2` (snapshot identifiers)
- Must not change: the legacy service under `src/SimpleRDBMSRestfulAPI`; the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) and R4 (implement them, do not fork them).
- Out of scope: other dialects; audit, telemetry, rate limit, blacklist, IAM (deferred to a later plan).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-02 | Golden: the catalog SQL text for tables, columns, PK/unique, FK, identity, comments and row estimate | Equals the golden written from the Oracle reference; filters are parameters | Golden test (no DB) |
| REQ-02 | Oracle fixture schema (5 tables, 1 view, 1 table without PK, one column of each mapped native type, one unsupported type) returned by a mocked catalog reader | Snapshot summary and `ScalarType` per column match; unsupported column reported | Unit (mocked driver) |
| REQ-02 | The same fixture snapshot through the R4 SDL generator | Equals the golden GraphQL SDL fragment for Oracle | Golden test (no DB) |
| REQ-02 | The same fixture snapshot through the R4 CSDL generator | Equals the golden OData CSDL fragment for Oracle | Golden test (no DB) |
| REQ-02 | Golden: the health-check query and the drift-fingerprint rows query; mocked rows folded | Query text equals the golden; fold result stable across runs | Golden + unit test |
| REQ-02 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): analyze a schema the test creates on a Oracle server | Summary matches the created schema; fingerprint unchanged on re-run; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported | Real-DB test (opt-in) |

Verify: Golden tests fix the Oracle catalog SQL, the GraphQL SDL fragment and the OData CSDL fragment for the Oracle fixture schema; analyzing the fixture through a mocked driver produces the expected snapshot summary and fingerprint.

## References

- parent — [epic-gw-dialect-oracle](../epic-gw-dialect-oracle.md), section Requirements
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [Oracle dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md)
- research — [Oracle dialect digest](../../../../research-data-gateway/digests/dialect-oracle.md)
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)

## Notes

- Ignored for now by user decision O1 (2026-12-14); not refined or scheduled until the user brings it back.
- Unknown: Oracle is ignored for now (Decision O1, 2026-12-14); does the user bring Oracle back into the plan?
- Decision: 2026-12-14 (Decision O3). New story in the Oracle dialect epic (plan slot 9, Decision O1). Takes over the introspection part of former R5 story 12. Planned, `refined: false`.
- Decision: 2026-12-14 (Decision P1). Kept as story 1 of the Oracle dialect pack and re-expressed as the pack's `ISchemaReader` and `ITypeMapper` (the `IDialect` introspector and `MapType` are replaced, [13](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)); REQ-01 renumbered REQ-02; now after story 6 (Connect). Still `refined: false`.
- Waits on [R4 story 3](../../../../initiative-data-gateway/tickets/epic-gw-u4-analyze-and-annotate-postgresql/tickets/story-developers-analyze-a-connection-from-the-connect-stepper.md) (analyze orchestration), [R4 story 2](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-developers-read-the-generated-graphql-sdl-and-odata-metadata.md) (SDL/CSDL generation) and [core story 1](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-define-neutral-contracts-and-registry.md) (`ISchemaReader` and `ITypeMapper` contracts); the intra-epic `after` is story 6 (Connect to Oracle); standalone boards cannot declare cross-epic `after`; verify before starting.
- To refine:
  - Confirm every row of the [dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md) against the official reference and record the evidence in the [research digest](../../../../research-data-gateway/digests/dialect-oracle.md)
  - Exact catalog SQL text per item, including views, identity/computed columns and comments
  - The fixture schema and its golden SDL and CSDL fragments
  - The native type list (every type in the dialect reference, mapped or `unsupported`)
  - Drift-fingerprint query and binary ordering
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver from the engine reference; the real-DB case runs only on a DevOps-provided environment designated by the user, and its claims are listed in the [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md). It never blocks the story.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
