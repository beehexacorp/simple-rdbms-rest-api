---
id: 2
type: story
title: "Report T-SQL facts and effects"
parent: epic-sql-server-analysis
covers: [REQ-05, REQ-06, REQ-07, REQ-08]
okrs: []
invariants: [INV-1, INV-2]
context: [simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md, simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/cases.jsonl, simple-rdbms-rest-api/bmad-output/architecture-v1.md]
after: [1]
refined: true
hitl: false
risk: high
---

# Report T-SQL facts and effects

## Description

The adapter maps the ScriptDom AST into the shared report so the evaluator sees every action, effect and bound. Unknown constructs become unknown coverage, never a clean fact.

## Requirements

- **REQ-05 — Query facts:** WHEN an AST is available, the adapter shall report action, targets, nested scopes, predicate, placeholders and direct effects per statement.
- WHEN a statement references `@name`, the adapter shall report a named placeholder with its byte span.
- WHEN an UPDATE or DELETE has no WHERE or a WHERE folding to TRUE, the adapter shall report an unrestricted write.
- **REQ-06 — Pagination facts:** WHEN a statement uses TOP or OFFSET-FETCH, the adapter shall report the clause and its provable bound.
- WHEN a TOP or FETCH bound is a placeholder, the adapter shall report the bound as unknown.
- **REQ-07 — Prohibited effects:** WHEN a script holds dynamic SQL, external I/O, session changes, SELECT INTO, OUTPUT INTO, table hints or four-part names, the adapter shall report them.
- WHEN a script contains EXEC, sp_executesql or an xp_ procedure, the adapter shall report a dynamic SQL effect.
- WHEN a script contains OPENROWSET, OPENDATASOURCE, OPENQUERY or BULK INSERT, the adapter shall report an external I/O effect.
- WHEN a script contains USE, SET, DECLARE or WAITFOR, the adapter shall report a session effect.
- WHEN a statement carries a table hint, the adapter shall report a row lock effect.
- WHEN a script contains MERGE, the adapter shall report a non-CRUD write action.
- **REQ-08 — Function allowlist:** WHEN a function is outside the T-SQL allowlist or newer than the declared version, the adapter shall report unknown effect coverage.
- The allowlist file shall cite an official Microsoft source and minimum SQL Server version for each entry.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Offline), `INV-2` (No silent success)
- Must not change: shared report field names owned by epic-postgresql-analysis story 2 contract.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-05 | SELECT, INSERT, UPDATE, DELETE with `@id` | Action, target, predicate, placeholder `id` per statement | Story2 golden |
| REQ-05 | `DELETE FROM users`; `UPDATE users SET a=@a WHERE NOT (NULL IS NOT NULL)` | Unrestricted write | Story2 golden |
| REQ-06 | `TOP (10)`, `TOP (@n)`, `OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY` | Bound 10; unknown; bound 5 | Story2 golden |
| REQ-07 | Each of EXEC, sp_executesql, xp_cmdshell, OPENROWSET, OPENDATASOURCE, OPENQUERY, BULK INSERT, WAITFOR, USE, SET, DECLARE, SELECT INTO, OUTPUT INTO, `WITH (NOLOCK)`, four-part name, MERGE | One prohibited-effect finding of the matching kind | Story2 golden per construct |
| REQ-08 | `UPPER(name)`, `dbo.fn_x(id)`, a known writing function | Allowlisted; unknown coverage; prohibited or unknown, never allowlisted | Story2 golden |
| REQ-08 | `STRING_AGG(name, ',')` with target 2016 (`TSql130`), then 2017 (`TSql140`) | Typed parse failure or unknown coverage for 2016; allowlisted for 2017 | Story2 golden |

Verify: Run the Story2 test slice and confirm each row's facts match its golden.

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-sql-server-analysis/epic-sql-server-analysis.md, section Requirements
- poc — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md, section Algorithm
- cases — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/cases.jsonl
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, section PRD-06 and PRD-07

## Notes

- Decision: 2026-12-11 Function allowlist is versioned per dialect; outside it yields unknown effect coverage (PRD-07).
- Decision: 2026-12-11 MERGE yields indeterminate or reject as the declared profile states; never allow_candidate.
- Assumption: The POC hand-written function list seeds the allowlist only after each entry gets an official source citation.
- Extra check (high risk): run all 50 POC cases through the adapter and diff facts against the POC output.
- Waits on epic-postgresql-analysis story 2 contract because: the report fields are shared; confirm it is merged first.
