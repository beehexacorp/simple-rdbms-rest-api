---
id: 5
type: story
title: "Report Firebird facts and evaluate CRUD profile v2"
parent: "epic-firebird-analysis"
covers: ["REQ-08", "REQ-09", "REQ-10", "REQ-11", "REQ-12", "REQ-13", "REQ-14", "REQ-15", "REQ-16", "REQ-19"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/adapter-conformance.md", "simple-rdbms-rest-api/dialect-parser/compiler-design.md"]
after: [2, "1.2"]
refined: false
hitl: false
risk: high
---

# Report Firebird facts and evaluate CRUD profile v2

## Description

The package's `IIrMapper` maps the Firebird syntax tree to the shared IR, Core materializes the report, and Core's `ICrudProfileEvaluator` (epic-sql-analysis-framework story 2) decides it under `crud-strict-v2` with the Firebird `IDialectRules` (Decision Z7). A caller sees literal roles, sequence and lock facts, and the Firebird-specific prohibitions with stable reason codes. ~~The adapter maps the Firebird AST to the shared report, and the shared Core evaluator from epic-postgresql-analysis decides it.~~ (superseded by Decision Z7)

## Requirements

- **REQ-08 — Semantic facts.** WHEN an AST exists, the adapter shall report action, targets, scopes, WHERE presence, literal sites, function calls, placeholders, effects and pagination per statement.
- WHEN an UPDATE or DELETE has no WHERE clause, the adapter shall report the target predicate `absent`.
- **REQ-09 — Count literal roles.** WHEN a literal is a FIRST, SKIP, ROWS, ROWS TO, OFFSET or FETCH count, the adapter shall report role `row_limit_count` or `row_offset_count`.
- WHEN any other literal appears, the adapter shall report its grammar role and kind for the profile allowlist.
- **REQ-10 — Sequence facts.** WHEN a statement calls `GEN_ID` or `NEXT VALUE FOR`, the adapter shall report a sequence effect fact.
- **REQ-11 — Lock facts.** WHEN a SELECT has `WITH LOCK`, the adapter shall report a lock effect fact.
- **REQ-12 — Session built-in.** IF a statement calls `RDB$SET_CONTEXT`, THEN the adapter shall report a prohibited session effect.
- **REQ-13 — Non-CRUD statements.** IF a statement is EXECUTE BLOCK or EXECUTE PROCEDURE, THEN the adapter shall report a non-CRUD action.
- IF a statement is DDL, THEN the adapter shall report a definition action.
- **REQ-14 — Unmapped variants.** IF a statement is `UPDATE OR INSERT`, MERGE or a transaction statement, THEN the adapter shall report unknown coverage.
- **REQ-15 — Shared evaluation.** WHEN the shared Core evaluator reads a Firebird report, the evaluator shall apply CRUD profile v2 with no Firebird-specific evaluator code.
- **REQ-19 — Firebird rules.** The package shall supply `IDialectRules`: `?` placeholders, statement heads, the count literal roles, transaction control, `RDB$SET_CONTEXT` and dialect 3.
- WHEN a native node has no IR mapping, the mapper shall emit a `DialectNode` for it.
- **REQ-16 — Positional binding.** WHEN binding evidence is supplied, the evaluator shall match each `?` marker to the parameter at its occurrence ordinal.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (no silent success), `INV-4` (shared tables, request state)
- Must not change: Core, its IR and the evaluator (epic-sql-analysis-framework); the literal role allowlist stays in the profile. The rules supply content only.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-08 | SELECT, INSERT, UPDATE, DELETE with `?` markers and `RETURNING` | Action, target, WHERE presence, markers; `allow_candidate` with binding | Story5 golden |
| REQ-08 | `DELETE FROM T` | `absent`; `reject` with `SQLS_UNRESTRICTED_WRITE` | Negative test |
| REQ-09 | `SELECT FIRST 10 SKIP 20 ...`, `ROWS 1 TO 10`, `OFFSET 5 ROWS FETCH NEXT 10 ROWS ONLY`, `FIRST (10)` | Count roles; no inline-value finding | Golden per role |
| REQ-09 | `FIRST -1`, `WHERE A = 'x'`, `SELECT 1 FROM RDB$DATABASE` | `reject` with `SQLS_INLINE_VALUE` and role | Negative test |
| REQ-10 | `SELECT GEN_ID(G, ?) FROM RDB$DATABASE`, `INSERT ... VALUES (NEXT VALUE FOR G, ?)` | Sequence facts; `allow_candidate` with binding (Decision Z6c) | Story5 golden |
| REQ-11 | `SELECT ... WHERE ID = ? WITH LOCK` | Lock fact; `allow_candidate` (Decision Z6h) | Story5 golden |
| REQ-12 | `SELECT RDB$SET_CONTEXT('USER_SESSION', ?, ?) FROM RDB$DATABASE` | `reject` with `SQLS_PROHIBITED_EFFECT` among its reasons | Negative test |
| REQ-13 | `EXECUTE BLOCK AS BEGIN END`, `EXECUTE PROCEDURE P`, `CREATE TABLE T (ID INTEGER)` | `reject` with `SQLS_NONCRUD_ACTION`; `SQLS_DDL_DETECTED` | Negative test |
| REQ-14 | `UPDATE OR INSERT INTO T ... MATCHING (ID)`, MERGE, `COMMIT` | `indeterminate` with `SQLS_UNKNOWN_COVERAGE` | Negative test |
| REQ-16 | Two `?` markers with two ordered parameters; one parameter missing from an authoritative inventory | Binding verified; `reject` with `SQLS_UNBOUND_PARAMETER` | Unit test |
| REQ-19 | The Firebird `IDialectRules` instance | Placeholder style `?`; `EXECUTE BLOCK` and `EXECUTE PROCEDURE` → non-CRUD; `FIRST`/`SKIP`/`ROWS`/`OFFSET`/`FETCH` count roles; transaction control `indeterminate` per the profile row; `RDB$SET_CONTEXT`; dialect 3 pinned | Rules golden |
| REQ-15 | Every golden above | Decided by Core's unchanged evaluator with the Firebird rules; no Core file changed | Story5 slice and build check |

Verify: Run the Story5 slice offline; every row matches its expected facts, decision and reasons.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-firebird-analysis/epic-firebird-analysis.md, section Requirements
- policy — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md, sections Statement and clause rules, Literal role allowlist (Z6b), Transaction control and session statements
- conformance — simple-rdbms-rest-api/dialect-parser/adapter-conformance.md, section Qualification for Firebird
- language — https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-dml.html

## Notes

- ~~Waits on epic-postgresql-analysis story 3 because: the shared CRUD profile v2 evaluator comes from it.~~ Superseded by Decision Z7 (2026-12-15): waits on epic-sql-analysis-framework story 2 (Core's evaluator). Standalone boards cannot declare cross-epic `after`; confirm it is merged first. Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [2, "1.2"]` (framework story 2).
- Decision: 2026-12-15 (user, Decision Z7; product owner ticket pass). REQ-19 adds the Firebird `IDialectRules`; the mapper sets each literal role at the mapping site from the Firebird `LiteralRoleMap`.
- Decision: 2026-12-14 (user, Decision Z6b). A string or number literal passed as a function argument stays `SQLS_INLINE_VALUE`, for example `GEN_ID(G, 1)`; bind it as `GEN_ID(G, ?)`.
- Decision: 2026-12-14 (Decision Z6g, Firebird row). Firebird `SET TRANSACTION`, `COMMIT`, `ROLLBACK` and `SAVEPOINT` stay `indeterminate` until the Firebird adoption verifies statement-level transaction control.
- High-risk extra check: confirm `RDB$SET_CONTEXT` is matched on the resolved built-in name, not on text inside a string or comment.
