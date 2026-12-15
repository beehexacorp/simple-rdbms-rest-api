---
id: 3
type: story
title: "Evaluate T-SQL with name binding"
parent: epic-sql-server-analysis
covers: [REQ-09, REQ-10, REQ-13]
okrs: []
invariants: [INV-1, INV-2]
context: [simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/cases.jsonl, simple-rdbms-rest-api/bmad-output/architecture-v1.md, simple-rdbms-rest-api/dialect-parser/crud-security-profile.md]
after: [2, "1.2"]
refined: true
hitl: false
risk: high
---

# Evaluate T-SQL with name binding

## Description

The package supplies the SQL Server `IDialectRules`, and Core's CRUD profile v2 evaluator (`ICrudProfileEvaluator`, epic-sql-analysis-framework story 2) decides each T-SQL statement and the batch with them, using name-matched binding evidence for `@name` placeholders (Decision Z7). No T-SQL-specific evaluator fork is created.

## Requirements

- **REQ-09 — Name binding:** WHEN binding evidence is supplied, the evaluator shall match each `@name` placeholder to evidence by name.
- The evaluator shall compare placeholder names after removing the `@` prefix.
- IF a placeholder has no matching authoritative binding, THEN the evaluator shall reject with an unbound reason.
- IF binding evidence is absent or unverified, THEN the evaluator shall return indeterminate unless a proven prohibition applies.
- **REQ-13 — SQL Server rules:** The package shall supply `IDialectRules`: `@name` placeholders, statement heads, literal-role map, transaction control, session built-ins and `QUOTED_IDENTIFIER ON`.
- WHEN a statement head is BEGIN TRAN, COMMIT, ROLLBACK or SAVE TRAN, the rules shall map it to allowed transaction control.
- WHEN a statement head is DECLARE, USE, WAITFOR or a SET other than `SET NOCOUNT`, the rules shall map it to non-CRUD.
- **REQ-10 — Statement and batch decision:** WHEN the shared profile receives a T-SQL report, the evaluator shall decide each statement and combine the batch with stable reason codes.
- IF any statement holds a definition, non-CRUD action, prohibited effect, unbound placeholder, disallowed literal or unrestricted write, THEN the evaluator shall reject the batch.
- WHEN every statement is `allow_candidate`, the evaluator shall return `allow_candidate` for the batch.
- IF a report holds a parse, consumer-limit or unsupported failure, THEN the evaluator shall withhold allow_candidate.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Offline), `INV-2` (No silent success)
- Must not change: Core's evaluator and its precedence reject > indeterminate > allow_candidate; the rules supply content only.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-13 | The SQL Server `IDialectRules` instance | Placeholder style `@name`; heads, literal-role map, transaction-control policy, session built-ins and pinned `QUOTED_IDENTIFIER ON` equal the rules golden derived from the [CRUD profile v2](../../../../../dialect-parser/crud-security-profile.md) | Rules golden |
| REQ-09 | `WHERE id = @id`, evidence `["id"]` | allow_candidate | Story3 test |
| REQ-09 | `WHERE id = @id`, authoritative evidence `["name"]` | reject, unbound reason | Negative test |
| REQ-09 | `WHERE id = @id`, no evidence | indeterminate, binding unverified | Story3 test |
| REQ-10 | `INSERT INTO dbo.tasks (title) VALUES (@title); SELECT SCOPE_IDENTITY()` with bound `title` | allow_candidate; both statement decisions allow_candidate (Decision Z6g) | Story3 test |
| REQ-10 | `SELECT id FROM dbo.tasks WHERE id = @id; DELETE FROM dbo.tasks` | reject; statement 2 `SQLS_UNRESTRICTED_WRITE` | Negative test |
| REQ-10 | `SET NOCOUNT ON; UPDATE dbo.tasks SET title = @t WHERE id = @id` with bound names | allow_candidate | Story3 test |
| REQ-10 | `DECLARE @x int; SELECT @x` | reject, `SQLS_NONCRUD_ACTION` for DECLARE | Negative test |
| REQ-10 | `QUOTED_IDENTIFIER OFF` declared | indeterminate (`unsupported`) | Story3 test |
| REQ-10 | Each of the 50 POC cases, with expectations re-derived under profile v2 | Expected v2 decision; expected reasons included in actual | Story3 test |

Verify: Run the Story3 test slice and confirm the decision and reason set for every row.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-server-analysis/epic-sql-server-analysis.md, section Requirements
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section Decisions
- cases — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/cases.jsonl

## Notes

- Decision: 2026-12-11 (superseded by Decision Z6b, 2026-12-14). ~~Keep strict CRUD profile; inline literals rejected.~~ A literal rejects only outside the literal role allowlist.
- Decision: 2026-12-14 (user, Decision Z6g). The `INSERT ...; SELECT` golden flips from reject (multi-statement) to allow: a batch passes when every statement passes. The POC `cases.jsonl` labels are v1 evidence; the test project authors the v2 expectations, and story 4's reviewer approves them.
- Assumption: Name comparison is case-insensitive, matching the default server collation; the profile may declare otherwise.
- Extra check (high risk): confirm no fixture reaches allow_candidate while any required fact is unresolved.
- ~~Waits on epic-postgresql-analysis story 3 because: the shared strict evaluator comes from it; confirm it is merged first.~~ Superseded by Decision Z7 (2026-12-15): waits on epic-sql-analysis-framework story 2 (Core's evaluator); confirm it is merged first. Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [2, "1.2"]` (framework story 2).
- Decision: 2026-12-15 (user, Decision Z7; product owner ticket pass). REQ-13 adds the SQL Server `IDialectRules`; the evaluator itself is Core's.
