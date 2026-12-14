---
id: 3
type: story
title: "Evaluate T-SQL with name binding"
parent: epic-sql-server-analysis
covers: [REQ-09, REQ-10]
okrs: []
invariants: [INV-1, INV-2]
context: [simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/cases.jsonl, simple-rdbms-rest-api/bmad-output/architecture-v1.md]
after: [2]
refined: true
hitl: false
risk: high
---

# Evaluate T-SQL with name binding

## Description

The shared strict evaluator decides T-SQL reports, using name-matched binding evidence for `@name` placeholders. No T-SQL-specific evaluator fork is created.

## Requirements

- **REQ-09 — Name binding:** WHEN binding evidence is supplied, the evaluator shall match each `@name` placeholder to evidence by name.
- The evaluator shall compare placeholder names after removing the `@` prefix.
- IF a placeholder has no matching authoritative binding, THEN the evaluator shall reject with an unbound reason.
- IF binding evidence is absent or unverified, THEN the evaluator shall return indeterminate unless a proven prohibition applies.
- **REQ-10 — Strict decision:** WHEN the shared profile receives a T-SQL report, the evaluator shall return the strict decision with stable reason codes.
- IF a report holds a prohibited effect, multiple statements or an inline value, THEN the evaluator shall reject.
- IF a report holds a parse, consumer-limit or unsupported failure, THEN the evaluator shall withhold allow_candidate.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Offline), `INV-2` (No silent success)
- Must not change: shared evaluator precedence reject > indeterminate > allow_candidate.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-09 | `WHERE id = @id`, evidence `["id"]` | allow_candidate | Story3 test |
| REQ-09 | `WHERE id = @id`, authoritative evidence `["name"]` | reject, unbound reason | Negative test |
| REQ-09 | `WHERE id = @id`, no evidence | indeterminate, binding unverified | Story3 test |
| REQ-10 | `INSERT ... ; SELECT id` with bound names | reject, multi-statement | Negative test |
| REQ-10 | `DECLARE @x int; SELECT @x` | reject, session effect | Negative test |
| REQ-10 | Each of the 50 POC cases | Expected decision; expected reasons included in actual | Story3 test |

Verify: Run the Story3 test slice and confirm the decision and reason set for every row.

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-sql-server-analysis/epic-sql-server-analysis.md, section Requirements
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section Decisions
- cases — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/cases.jsonl

## Notes

- Decision: 2026-12-11 Keep strict CRUD profile; inline literals rejected.
- Assumption: Name comparison is case-insensitive, matching the default server collation; the profile may declare otherwise.
- Extra check (high risk): confirm no fixture reaches allow_candidate while any required fact is unresolved.
- Waits on epic-postgresql-analysis story 3 because: the shared strict evaluator comes from it; confirm it is merged first.
