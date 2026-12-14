---
id: 7
type: story
title: "Read SQL for SQL Server 2008 / 2008 R2"
parent: "epic-gw-dialect-sql-server-2008"
covers: ["REQ-03", "REQ-05"]
okrs: ["OKR-2"]
invariants: ["INV-1", "INV-4"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server-2008.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-server-2008.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/05-cursor-pagination.md"]
after: [1, "14.7"]
refined: true
hitl: false
risk: high
---

# Read SQL for SQL Server 2008 / 2008 R2

## Description

GraphQL and OData reads on a SQL Server 2008 or 2008 R2 server compile to the same golden SQL as 2012+, so keyset pages behave the same on both generations. A token guard proves that no generated statement uses a construct that 2008 lacks.

## Requirements

- **REQ-03 — Variant:** WHEN the server generation is `2008`, the SQL Server pack shall return the `V2008` syntax.
- **REQ-03 — Same members:** The `V2008` syntax shall return the same value as `V2012Plus` from every read member.
- **REQ-03 — Parity:** WHEN a 2012+ read golden reruns with the 2008 server, the core pipeline shall produce the same SQL and parameters.
- **REQ-03 — Token guard:** IF a generated statement contains a token of the 2008 disallowed-token guard, THEN the token guard shall report that token.
- **REQ-03 — Guard exclusions:** The token guard shall ignore bracketed identifiers, parameter markers and partial-word matches.
- **REQ-03 — Parameter limit:** IF a read on a 2008 server needs more than 2,098 parameters, THEN the core generator shall refuse it with `too-many-parameters`.
- **REQ-05 (OKR-2) — Seek goldens:** WHEN the parity suite runs with the 2008 server, the SQL Server pack shall reproduce the keyset seek goldens R1 and R4–R9 exactly.

## Invariants & Boundaries

- Binding invariants: `INV-1` (parameter values), `INV-4` (deterministic SQL)
- Must not change: the 2012+ syntax and read goldens (reuse them, do not fork them); the core base generator and golden harness.
- Out of scope: write forms (story 8).

## Verification

The 2008 server is the parity `ServerInfo` of the [2008 design guards](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#guards-that-keep-the-sql-2008-safe) (version 10.50.6000.34) with the `capabilities-2008.json` golden of story 6. The read goldens are R1–R17 and P1–P7 of the [2012+ Read SQL story](../../epic-gw-dialect-sql-server/tickets/story-read-sql-sql-server.md#goldens).

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC7-1 (REQ-03 Parity; REQ-05 Seek goldens; INV-1, INV-4) | Every 2012+ read golden (24 cases), each loaded with the public core loader and rerun with the 2008 server, Count statements included | Each result equals the case's `expect`, R1 and R4–R9 included; the core literal guard passes as in the 2012+ suite | Golden test (no DB) |
| AC7-2 (REQ-03 Token guard) | The `Main` and `Count` SQL of the 24 cases | No token found in any statement | Unit |
| AC7-3 (REQ-03 Token guard) | Stub statements `SELECT [id] FROM [t] ORDER BY [id] OFFSET @p0 ROWS`, `SELECT IIF([a] = @p0, [b], [c]) FROM [t]` and `SELECT CONCAT([a], [b]) FROM [t]` | `OFFSET`; `IIF(`; `CONCAT(` | Unit |
| AC7-4 (REQ-03 Guard exclusions) | Statements with identifiers `[offset]`, `[format]`, `[merge]`, a column `fetch_date` and the marker `@p0` | No token found | Unit |
| AC7-5 (REQ-03 Variant, Same members) | `ServerInfo` `10.0.6000.29` and `10.50.6000.34` with the 2008 capabilities; then `QuoteIdentifier("a]b")`, `ParameterName(0)`, `LimitClause(51)`, `NullsOrdering(Asc, Last)`, `LikeEscape`, `CountExpression` | `V2008` both times (reference-equal, generation `2008`); `[a]]b]`, `@p0`, `TOP (51)` after the select keyword, null, `('\\', "ESCAPE '\\'", "\\%_[")`, `COUNT_BIG(*)` | Unit |
| AC7-6 (REQ-03 Parameter limit) | R16 extended to 2,099 parameters with the 2008 capabilities | `too-many-parameters` (2008 keeps `maxParameters=2098`, digest D11) | Unit |
| Real DB | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`; claim RD-SS08-4, read part) on a DevOps-prepared SQL Server 2008 or 2008 R2 environment: schema `gwtest_<run>` with `orders` (120 rows, 20 with NULL `shipped_at`) | Three keyset pages ASC and DESC on `shipped_at, id` return every row once; R10 and R11 match only the intended rows. Cleanup: the test drops its table and schema and reports a `sys.schemas` query with no `gwtest_%` schema | Real-DB test (opt-in) |

Verify: Every SQL Server 2012+ read golden, rerun with a SQL Server 2008 R2 server, produces the same SQL and parameters through `V2008`, and no generated statement contains a token that SQL Server 2008 lacks.

## References

- parent — [epic-gw-dialect-sql-server-2008](../epic-gw-dialect-sql-server-2008.md), sections Requirements, OKRs
- story — [Read SQL for SQL Server 2012+](../../epic-gw-dialect-sql-server/tickets/story-read-sql-sql-server.md#goldens) (syntax, goldens)
- design — [SQL Server 2008 dialect design, Guards that keep the SQL 2008-safe](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#guards-that-keep-the-sql-2008-safe), [Differences](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#differences-from-sql-server-2012)
- design — [SQL Server 2012+ dialect design, Version variants](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#version-variants)
- research — [SQL Server 2008 / 2008 R2 dialect digest](../../../../research-data-gateway/digests/dialect-sql-server-2008.md) (D1, D2, D11)
- story — [core golden harness (story 8)](../../../../initiative-data-gateway/tickets/epic-gw-u5-preview-postgresql-sql/tickets/story-compile-graphql-and-odata-through-the-golden-harness-and-dry-run-pipeline.md)

## Notes

- Decision: 2026-12-14 (Decision P1). Replaces former stories 2 and 4 (one read story per protocol).
- Decision: 2026-12-14 (product owner, validation report section C). This story is the one owner of `V2008`, the parity test and the token guard; the 2012+ Read SQL story builds `V2012Plus` only.
- Decision: 2026-12-14 (source: [2008 design, Guards](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#guards-that-keep-the-sql-2008-safe)). The guard tokens are the 2008 `disallowedFunctions`, `MERGE`, and the later functions `CONCAT_WS`, `STRING_AGG`, `IS DISTINCT FROM`, `GREATEST` and `LEAST`, because the same SQL runs on every 2012+ version too.
- Decision: 2026-12-14 (source: [13 Notes, contract changes table](../../../../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#notes)). The parity test loads each case with the public core golden loader and replaces its server; golden snapshot paths are relative to the golden root, so reloaded cases still find the fixture snapshot.
- Decision: 2026-12-14 (Decisions N4 and O2). No SQL Server 2008 environment exists: the real-DB case waits; the story is done on golden and mocked-driver evidence.
- Waits on core stories 5 and 8, E06 story 3 and the 2012+ Read SQL story because: `after = [1, "3.5", "3.8", "6.3", "14.7"]` (base generator, golden harness and loader, cursor codec, the 2012+ syntax and goldens).
- Risk: high — a 2012-only token sent to a 2008 server fails every read there, and no real 2008 environment can catch it.
- Extra check: add one deliberately broken golden (`OFFSET` in the expected SQL) in a scratch run and confirm that AC7-2 fails, then remove it.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
