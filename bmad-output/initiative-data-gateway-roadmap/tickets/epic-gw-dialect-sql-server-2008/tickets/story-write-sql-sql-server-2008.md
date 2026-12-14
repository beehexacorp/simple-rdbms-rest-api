---
id: 8
type: story
title: "Write SQL and errors for SQL Server 2008 / 2008 R2"
parent: "epic-gw-dialect-sql-server-2008"
covers: ["REQ-04"]
okrs: []
invariants: ["INV-4", "INV-12", "INV-13", "INV-14"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server-2008.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-server-2008.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md"]
after: [7, "14.8"]
refined: true
hitl: false
risk: high
---

# Write SQL and errors for SQL Server 2008 / 2008 R2

## Description

GraphQL mutations and OData key writes on a SQL Server 2008 or 2008 R2 server compile to the same golden batches as 2012+, identity keys included, and never use `MERGE`. Driver errors map to the same registry codes as on 2012+.

## Requirements

- **REQ-04 — Same forms:** WHEN a write compiles for a 2008 server, the `V2008` syntax shall return the same batch as `V2012Plus` for every write shape.
- **REQ-04 — Parity:** WHEN a 2012+ write golden reruns with the 2008 server, the core pipeline shall produce the same batch, parameters and return strategy.
- **REQ-04 — No MERGE:** The SQL Server pack shall never emit `MERGE` for a 2008 server.
- **REQ-04 — Token guard:** IF a write batch contains a token of the 2008 disallowed-token guard, THEN the token guard shall report that token.
- **REQ-04 — Insert rows:** WHEN an insert for a 2008 server carries 1,000 rows or fewer, the SQL Server pack shall emit one `INSERT … VALUES` statement.
- **REQ-04 — Parameter limit:** IF a write on a 2008 server needs more than 2,098 parameters, THEN the core generator shall refuse it with `too-many-parameters`.
- **REQ-04 — Errors:** IF a 2008 server raises a driver error, THEN the error mapper shall return the 2012+ registry code for that error number.
- **REQ-04 — Refused identity:** IF a 2008 server raises error 1088, THEN the error mapper shall return `identity-override-denied` (403).

## Invariants & Boundaries

- Binding invariants: `INV-4` (deterministic SQL), `INV-12` (generated identity keys), `INV-13` (supplied identity keys), `INV-14` (refused key override)
- Must not change: the core write limit (INV-8, INV-9; Decision P5), which keeps every insert at 1,000 rows or fewer; the pack adds no limit.
- Must not change: the 2012+ write members, error mapper and goldens (reuse them, do not fork them); the core generator, binder and executor.
- Out of scope: write endpoints (E07).

## Verification

The 2008 server and the token guard are those of [story 7](story-read-sql-sql-server-2008.md). The write goldens are W1–W16 and PW1–PW8 of the [2012+ Write SQL and errors story](../../epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md#goldens): W11 and W16 omit the identity key, W12–W15 supply it.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC8-1 (REQ-04 Same forms, Parity; INV-4, INV-12, INV-13) | Every 2012+ write golden (24 cases) rerun with the 2008 server | Each result equals the case's `expect`, return strategy included; W11 and W16 without `SET IDENTITY_INSERT`; W12–W15 with `ON` before and `OFF` after the DML | Golden test (no DB) |
| AC8-2 (REQ-04 No MERGE, Token guard, Insert rows) | The SQL of the 24 cases and the 1,000-row insert of 2012+ AC8-1, generated with the 2008 capabilities | No token found in any statement; the 1,000-row insert is one `INSERT … VALUES` statement | Unit |
| AC8-3 (REQ-04 Parameter limit) | Insert of 525 rows × 4 columns with the 2008 capabilities | `too-many-parameters` (2,100 > 2,098) | Unit |
| AC8-4 (REQ-04 Errors, Refused identity; INV-14) | `SqlException` numbers 2627, 547 (FK message), 515, 208, 8152, 544, 8106 and 1088 built by reflection with SQL Server 2008 R2 message texts | `unique-violation`, `foreign-key-violation`, `not-null-violation`, `schema-drift`, `type-mismatch`, `schema-drift`, `schema-drift`, `identity-override-denied` | Unit |
| Real DB | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`; claims RD-SS08-4, RD-SS08-5, and RD-SS-ID-1 and RD-SS-ID-2 rerun on 2008) on a DevOps-prepared SQL Server 2008 or 2008 R2 environment: schema `gwtest_<run>` with `orders` (an `AFTER INSERT, UPDATE, DELETE` trigger writing to `gwtest_<run>.audit`), `order_lines`, `customers_pk`, `tags` and `tags2`, and test user `gwtest_<run>_w` with only `SELECT, INSERT, UPDATE` on `tags`; runs W1–W16, the error cases, W13 as that user, and W13 with an existing `id` followed by a key-supplied insert into `tags2` on the same connection | Every form runs unchanged on 2008; returned rows equal the rows written, also with the trigger; errors 2627, 547, 515, 208 and 8152 as mapped; W12–W15 store the supplied `id`; the restricted user gets 1088 → `identity-override-denied`; the `tags2` insert succeeds (no 8107). Cleanup: the test drops its trigger, tables, schema and test user, and reports `sys.schemas` with no `gwtest_%` schema and `sys.database_principals` with no `gwtest_%` user | Real-DB test (opt-in) |

Verify: Every SQL Server 2012+ write golden, rerun with a SQL Server 2008 R2 server, produces the same batch, parameters and return strategy; no write statement contains `MERGE` or another token that 2008 lacks; mocked 2008 driver errors map to the same codes as 2012+.

## References

- parent — [epic-gw-dialect-sql-server-2008](../epic-gw-dialect-sql-server-2008.md), section Requirements
- story — [Write SQL and errors for SQL Server 2012+](../../epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md#goldens) (write forms, goldens, error map)
- story — [Read SQL for SQL Server 2008 / 2008 R2](story-read-sql-sql-server-2008.md) (parity test, token guard)
- design — [SQL Server 2008 dialect design, Differences from SQL Server 2012+](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#differences-from-sql-server-2012)
- design — [SQL Server 2012+ dialect design, Error map](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#error-map--driver-error-number--registry-code)
- research — [SQL Server 2008 / 2008 R2 dialect digest](../../../../research-data-gateway/digests/dialect-sql-server-2008.md) (D1, D9, D11)

## Notes

- Decision: 2026-12-14 (Decision P1). Replaces former stories 3 and 5 (one write story per protocol).
- Decision: 2026-12-14 (Decision P5). The fixed 1,000-row write limit is a core rule; the former derived-table insert above 1,000 rows and its 1,001-row token-guard case are removed ([2008 design, Differences](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#differences-from-sql-server-2012)).
- Decision: 2026-12-14 (AD-14, AD-28). The 2008 upsert is the 2012+ `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … SELECT … WHERE NOT EXISTS`; `MERGE` exists on 2008 but is never emitted (2012+ digest C15, C16).
- Decision: 2026-12-14 (Decision P3 and its clarification). Supplied identity keys use the 2012+ `SET IDENTITY_INSERT` batch unchanged; an upsert that omits the single-column identity PK renders the Insert form (W16). The [SQL Server 2008 R2 reference](https://learn.microsoft.com/en-us/previous-versions/sql/sql-server-2008-r2/ms188059(v=sql.105)) (accessed 2026-12-14) has the same syntax, one table per session and the same `ALTER` permission rule; no `TRY…CATCH` or `THROW` is emitted, and the setting ends with the `sp_executesql` batch (RD-SS-ID-2 on 2008).
- Decision: 2026-12-14 (Decisions N4 and O2). No SQL Server 2008 environment exists: the real-DB case waits; the story is done on golden and mocked-driver evidence.
- Waits on core stories 6 and 7 and the 2012+ Write SQL story because: `after = [7, "3.6", "3.7", "14.8"]` (write shapes, executor, the 2012+ write forms and goldens); story 7 supplies the parity test and token guard.
- Risk: high — a 2012-only construct or a wrong error code in a 2008 write can fail or mislabel every write on an engine with no test environment.
- Extra check: run AC8-4 a second time with the 2012+ message texts and expect the same codes, so the 547 keyword rule does not depend on the 2008 wording.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
