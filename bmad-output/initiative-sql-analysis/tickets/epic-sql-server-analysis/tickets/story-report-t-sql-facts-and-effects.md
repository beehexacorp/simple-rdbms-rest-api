---
id: 2
type: story
title: "Report T-SQL facts and effects"
parent: epic-sql-server-analysis
covers: [REQ-05, REQ-06, REQ-07]
okrs: []
invariants: [INV-1, INV-2]
context: [simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md, simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/cases.jsonl, simple-rdbms-rest-api/bmad-output/architecture-v1.md, simple-rdbms-rest-api/dialect-parser/crud-security-profile.md]
after: [1]
refined: true
hitl: false
risk: high
---

# Report T-SQL facts and effects

## Description

The package's `IIrMapper` maps the ScriptDom AST into the shared IR, from which Core materializes the report, so the evaluator sees every statement's action, WHERE presence, literal sites with grammar role, function calls, effects and bounds (CRUD profile v2, Decision Z7). Unknown constructs become a `DialectNode` with unknown coverage, never a clean fact.

## Requirements

- **REQ-05 — Query facts:** WHEN an AST is available, the adapter shall report action, targets, nested scopes, WHERE presence, literal sites, function calls, placeholders and direct effects per statement.
- WHEN a statement references `@name`, the adapter shall report a named placeholder with its byte span.
- WHEN an UPDATE or DELETE target has no WHERE clause, the adapter shall report the target predicate `absent`.
- WHEN a statement holds a literal, the adapter shall report its grammar role, literal kind and span, never its value.
- WHEN a literal is the count of `TOP n`, `TOP (n)` or `FETCH`, the adapter shall report the role `row_limit_count`.
- WHEN a literal is the count of `OFFSET n ROWS`, the adapter shall report the role `row_offset_count`.
- WHEN a statement calls a function, the adapter shall report the call name and span as a fact.
- **REQ-06 — Pagination facts:** WHEN a statement uses TOP or OFFSET-FETCH, the adapter shall report the clause and its provable bound.
- WHEN a TOP or FETCH bound is a placeholder, the adapter shall report the bound as unknown.
- **REQ-07 — Effect facts:** WHEN a script holds dynamic SQL, external I/O, session statements, SELECT INTO, OUTPUT INTO, table hints or four-part names, the adapter shall report each one.
- IF a script contains EXEC, `sp_executesql`, an `xp_` procedure or BULK INSERT, THEN the adapter shall report a non-CRUD action.
- IF a script contains OPENROWSET, OPENDATASOURCE or OPENQUERY, THEN the adapter shall report a prohibited external I/O effect.
- IF a script contains USE, DECLARE, WAITFOR or a SET other than `SET NOCOUNT`, THEN the adapter shall report a non-CRUD action.
- IF a statement is `SELECT ... INTO` a table, THEN the adapter shall report a definition effect.
- WHEN a script contains `SET NOCOUNT ON` or `SET NOCOUNT OFF`, the adapter shall report an allowed session statement.
- WHEN a script contains BEGIN TRAN, COMMIT, ROLLBACK or SAVE TRAN, the adapter shall report an allowed transaction-control action.
- IF a script contains BEGIN DISTRIBUTED TRAN or `BEGIN TRAN ... WITH MARK`, THEN the adapter shall report a non-CRUD action.
- WHEN a statement carries a table hint, the adapter shall report a lock effect fact.
- WHEN a statement has `OUTPUT ... INTO` a table, the adapter shall report a nested insert fact.
- IF a script contains MERGE, THEN the adapter shall report an unmapped CRUD variant with unknown coverage.
- IF a statement references a four-part linked-server name, THEN the adapter shall report an external I/O fact (Decision Z6h).
- **REQ-08 — Function allowlist (retired 2026-12-14, Decision Z6c):** ~~WHEN a function is outside the T-SQL allowlist or newer than the declared version, the adapter shall report unknown effect coverage.~~

## Invariants & Boundaries

- Binding invariants: `INV-1` (Offline), `INV-2` (No silent success)
- Must not change: the IR fact kinds and report field names owned by epic-sql-analysis-framework story 1 (~~epic-postgresql-analysis story 2 contract~~, superseded by Decision Z7); the literal role allowlist belongs to Core's evaluator.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-05 | SELECT, INSERT, UPDATE, DELETE with `@id` | Action, target, WHERE presence, placeholder `id` per statement | Story2 golden |
| REQ-05 | `DELETE FROM users`; `UPDATE users SET a=@a WHERE NOT (NULL IS NOT NULL)` | Target predicate `absent`; `present`, with the left `NULL` reported as a literal site in a comparison-operand role | Story2 golden |
| REQ-05 | `TOP 10` without parentheses, `ORDER BY 1`, `WHERE EXISTS (SELECT 1 FROM t2 WHERE t2.id = @id)`, `SET a = NULL`, `WHERE a = NULL`, `SELECT 1`, `CAST(@a AS varchar(50))` | Roles `row_limit_count`, `sort_key_ordinal`, `exists_projection`, `null_assignment_source`, comparison operand, projection; `50` is no literal site | Golden per role |
| REQ-05 | `UPPER(name)`, `dbo.fn_x(id)`, `SCOPE_IDENTITY()` | Function-call facts with name and span; no unknown effect coverage | Story2 golden |
| REQ-06 | `TOP (10)`, `TOP (@n)`, `OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY` | Bound 10; unknown; bound 5; literal sites `10` and `5` as `row_limit_count`, `0` as `row_offset_count` | Story2 golden |
| REQ-07 | Each of EXEC, `sp_executesql`, `xp_cmdshell`, BULK INSERT, WAITFOR, USE, `SET ANSI_NULLS OFF`, DECLARE, BEGIN DISTRIBUTED TRAN | One non-CRUD action of the matching kind | Story2 golden per construct |
| REQ-07 | Each of OPENROWSET, OPENDATASOURCE, OPENQUERY; `SELECT ... INTO dbo.copy` | One prohibited external I/O effect; one definition effect | Story2 golden per construct |
| REQ-07 | `WITH (UPDLOCK)`, `WITH (NOLOCK)`, `OUTPUT inserted.id INTO dbo.audit(id)`, `SET NOCOUNT ON`, `BEGIN TRAN; ...; COMMIT`, `SAVE TRAN s` | Lock, nested insert, allowed session and transaction-control facts; no prohibition finding | Story2 golden per construct |
| REQ-07 | MERGE; a four-part name `srv.db.dbo.t` | Unmapped variant with unknown coverage; external I/O effect fact; profile decision `reject` with `SQLS_PROHIBITED_EFFECT` | Story2 golden |

Verify: Run the Story2 test slice and confirm each row's facts match its golden.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-server-analysis/epic-sql-server-analysis.md, section Requirements
- policy — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md, sections Statement and clause rules, Literal role allowlist (Z6b), Transaction control and session statements
- poc — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md, section Algorithm
- cases — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/cases.jsonl
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, section PRD-02 and PRD-06

## Notes

- Decision: 2026-12-11 (superseded by Decision Z6c, 2026-12-14). ~~Function allowlist is versioned per dialect; outside it yields unknown effect coverage (PRD-07).~~ Function calls are facts; REQ-08 is retired.
- Decision: 2026-12-11 MERGE yields indeterminate or reject as the declared profile states; never allow_candidate.
- Decision: 2026-12-14 (user, Decisions Z6g, Z6h). Table hints, `OUTPUT ... INTO` a table and `SET NOCOUNT ON|OFF` are allowed facts, no longer prohibited effects. `OUTPUT ... INTO @table_variable` passes this statement, but its `DECLARE` stays non-CRUD, so such a batch rejects.
- Decision: 2026-12-14 (user, Decision Z6b). A string or number literal passed as a function argument stays `SQLS_INLINE_VALUE`; no function-argument role exists.
- Assumption: (superseded by Decision Z6c, 2026-12-14) ~~The POC hand-written function list seeds the allowlist only after each entry gets an official source citation.~~
- Decision: 2026-12-14 (Decision Z6h). A four-part linked-server name is external I/O and rejects; see the epic Notes.
- Extra check (high risk): run all 50 POC cases through the adapter and diff facts against the POC output.
- ~~Waits on epic-postgresql-analysis story 2 contract because: the report fields are shared; confirm it is merged first.~~ Superseded by Decision Z7 (2026-12-15): the IR and report fields come from epic-sql-analysis-framework story 1, already required by story 1 here.
