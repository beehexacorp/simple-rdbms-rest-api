---
id: 8
type: story
title: "Write SQL and errors for Oracle"
parent: "epic-gw-dialect-oracle"
covers: ["REQ-04"]
okrs: []
invariants: ["INV-19", "INV-5", "INV-7", "INV-1", "INV-2"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/oracle.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-oracle.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md"]
after: [7]
refined: false
hitl: false
risk: medium
---

# Write SQL and errors for Oracle

## Description

The Oracle pack's `ISqlSyntax` write parts (`Insert`, `Update`, `Delete`, `Upsert` → `WriteForm` with its returned-row strategy) and its `IErrorMapper` for data-plane errors, so GraphQL mutations and OData key writes become one parameterized Oracle DML statement per request and driver errors become gateway codes.

## Requirements

- **REQ-04 — DML (draft):** The `oracle` pack's `ISqlSyntax` shall return `WriteForm`s for parameterized `INSERT`, `UPDATE` and `DELETE` with quoting `"X"` and parameters `:p0` (`BindByName=true`); returned rows via `RETURNING INTO` (deferred) → re-select by PK ([dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md#syntax-per-area)).
- **REQ-04 — Upsert (draft):** `ISqlSyntax.Upsert` shall return `MERGE INTO "T" tgt USING (SELECT :p0 AS "ID", … FROM dual) src ON (tgt."ID" = src."ID") WHEN MATCHED THEN UPDATE … WHEN NOT MATCHED THEN INSERT …`; returned row: re-select by PK.
- **REQ-04 — Multi-row insert (draft):** Multi-row inserts shall be one statement or a batch in one transaction, as the dialect design says for each version variant.
- **REQ-04 — Errors (draft):** The pack's `IErrorMapper` shall map ORA-00942 (table or view does not exist) / ORA-00904 (invalid identifier) → 409 `schema-drift` (reads and writes), key and constraint violations → the registry classes (ORA-00001 → 409 `unique-violation`, ORA-02291/ORA-02292 → 409 `foreign-key-violation`, ORA-01400 → 400 `not-null-violation`, ORA-02290 → 400 `check-violation`; numbers to be confirmed when Oracle is refined), other driver errors → `database-error` without parameter values; it extends the connect-category mapping of story 6.
- **REQ-04 — Protocol through the pack:** Each GraphQL mutation and the equivalent OData key write shall produce the same Oracle DML through the core pipeline; dry run returns it with no target call.

## Invariants & Boundaries

- Binding invariants (placeholder, set when Oracle is refined): `INV-19` (no secret exposure), `INV-5` (page size), `INV-7` (time and size bounds), `INV-1` (parameter values), `INV-2` (snapshot identifiers)
- Must not change: the legacy service under `src/SimpleRDBMSRestfulAPI`; the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) (implement them, do not fork them).
- Out of scope: other dialects; the translators, validator, base generator and executor (core pipeline); endpoints and console (R5, R6); audit, telemetry, rate limit, blacklist, IAM (deferred to a later plan).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 | Golden: `Insert`, `Update` (filter `id eq 7`), `Delete` (key 7) and `Upsert` QueryIR through the core harness | Exact Oracle DML, parameter list and `ReturnStrategy` | Golden test (no DB) |
| REQ-04 | `createOrder` and `POST /odata/orders`; `upsertOrder` and `PUT /odata/orders(7)`; `deleteOrders(filter:{id:{eq:7}})` and `DELETE /odata/orders(7)` | Identical Oracle DML per pair | Golden test (no DB) |
| REQ-04 | Mocked Oracle driver for each statement | Affected row returned per the returned-row strategy; one transaction committed | Integration (mocked driver) |
| REQ-04 | Mocked unique-key violation; missing table or column on a read and on a write; another driver error | 409 `unique-violation`; 409 `schema-drift`; `database-error` without parameter values | Unit (error mapper) + integration |
| REQ-04 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): create, update, upsert and delete one row in a table the test creates on a Oracle server | Same payloads as the mocked run; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported | Real-DB test (opt-in) |

Verify: Golden tests fix the Oracle DML, parameters and returned-row strategy for insert, update, delete and upsert QueryIR, and each GraphQL mutation and its equivalent OData key write produce the same Oracle DML through the pack; mocked Oracle driver errors map to `schema-drift`, `unique-violation`, `foreign-key-violation`, `not-null-violation`, `check-violation` and `database-error`.

## References

- parent — [epic-gw-dialect-oracle](../epic-gw-dialect-oracle.md), section Requirements
- design — [13-core-pipeline-and-dialect-packs.md](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code)
- design — [Oracle dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md)
- research — [Oracle dialect digest](../../../../research-data-gateway/digests/dialect-oracle.md)
- design — [02-query-ir-and-dialects.md](../../../../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)

## Notes

- Ignored for now by user decision O1 (2026-12-14); not refined or scheduled until the user brings it back.
- Unknown: Oracle is ignored for now (Decision O1, 2026-12-14); does the user bring Oracle back into the plan?
- Decision: 2026-12-14 (Decision P1). Replaces former stories 3 and 5, the GraphQL and OData write stories of Decision O3; ids 3 and 5 are not reused. Planned, `refined: false`.
- Waits on [core story 6](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-generate-write-sql.md) (base write generator) and [core story 7](../../../../initiative-data-gateway/tickets/epic-gw-u3-connect-to-postgresql/tickets/story-open-target-connections-and-classify-open-failures.md) (executor and error-mapping hook), and on [R6 story 1](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-graphql-create-update-delete.md) and [R6 story 2](../../../../initiative-data-gateway/tickets/epic-gw-u7-write-postgresql-rows/tickets/story-odata-key-writes.md) for console acceptance; the intra-epic `after` is story 7 (Read SQL); standalone boards cannot declare cross-epic `after`; verify before starting.
- Assumption (judgment call, 2026-12-14): `IErrorMapper` is split by owner: the connect-category codes ship with story 6 (Connect) because the connect test needs them; the data-plane codes ship here, as Decision P1 groups "writes + errors".
- To refine:
  - Confirm every row of the [dialect design](../../../../arch-data-gateway/detail-design/dialects/oracle.md) against the official reference and record the evidence in the [research digest](../../../../research-data-gateway/digests/dialect-oracle.md)
  - Idempotency for retried creates (settled 2026-12-14 by Decision Y4: not supported in this phase)
  - Returned rows: native returning form vs re-select by PK, and trigger side effects
  - Constraint-violation error numbers fixed by classifier tests
  - Schema-drift error numbers fixed by classifier tests
  - Which driver error numbers belong to the connect part of `IErrorMapper` (story 6) and which to the data-plane part (this story)
- Decision: 2026-12-14 (Decisions N4 and O2). Accepted on golden SQL and a mocked driver from the engine reference; the real-DB case runs only on a DevOps-provided environment designated by the user, and its claims are listed in the [Real-DB claims list](../../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md). It never blocks the story.
- Correction (2026-12-14): the draft code `constraint-violation` is not in the [doc 10 registry](../../../../arch-data-gateway/detail-design/10-minimal-api-catalog.md#error-code-registry); the draft now uses the registry classes `unique-violation`, `foreign-key-violation`, `not-null-violation` and `check-violation`, like every other dialect. The story stays `refined: false` while Oracle is ignored.
- Decision: 2026-12-14 (Decision P5, user; supersedes P4 item 1). The fixed 1,000-row limit for every write (`Limits.MaxWriteRows`) is a core rule: the core validator rejects an insert over it before any SQL, and the core executor rolls back an update, delete or upsert over it with `write-limit-exceeded`. The pack adds no limit of its own.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
