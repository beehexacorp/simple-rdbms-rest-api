---
id: 2
type: story
title: "Report PostgreSQL query facts"
parent: "epic-postgresql-analysis"
covers: ["REQ-03", "REQ-13", "REQ-14"]
invariants: ["INV-1", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/dialect-parser/postgresql-semantic-gates-v1.md", "simple-rdbms-rest-api/bmad-output/architecture-v1.md"]
after: [1]
refined: true
hitl: false
risk: high
---

# Report PostgreSQL query facts

## Description

The PostgreSQL package's `IIrMapper` maps libpg_query AST nodes, per statement, to the shared IR: scope, action, target, WHERE presence, literal sites with grammar role, function calls, effects, placeholders and pagination facts (CRUD profile v2, Decisions Z6b, Z6c, Z6d). Core materializes the report from the IR (Decision Z7); a node with no IR mapping becomes a `DialectNode`.

## Requirements

- **REQ-03 — Semantic facts.** WHEN an AST is available, the analyzer shall report action, target, scope, WHERE presence, direct effects, placeholders and effective limit evidence per statement.
- **WHERE presence.** WHEN an UPDATE or DELETE target, root or nested, has no WHERE clause, the analyzer shall report the target predicate `absent`.
- **Predicate status.** The analyzer shall report predicate status as `present`, `absent` or `unknown` only, with no truth set.
- **REQ-13 — Literal sites.** WHEN an AST holds a literal, the analyzer shall report its grammar role, literal kind, block and span, never its value.
- **Count roles.** WHEN a LIMIT, FETCH or OFFSET count is a literal, the analyzer shall report the role `row_limit_count` or `row_offset_count`.
- **Type modifiers.** The analyzer shall not report a constant under `TypeName.typmods` as a literal site.
- **Unknown role.** IF the analyzer cannot classify a literal's grammar role, THEN the analyzer shall report unknown literal-role coverage for that statement.
- **REQ-14 — Function call facts.** WHEN a function call appears, the analyzer shall report its qualified name, block and span as a fact.
- **Session built-in.** IF a function call resolves to the built-in `set_config`, THEN the analyzer shall report a prohibited session effect.
- **Transaction control.** WHEN a `TransactionStmt` is BEGIN, START, COMMIT, ROLLBACK, SAVEPOINT, RELEASE or ROLLBACK_TO, the analyzer shall report an allowed transaction-control action.
- **Two-phase commit.** IF a `TransactionStmt` is PREPARE, COMMIT_PREPARED or ROLLBACK_PREPARED, THEN the analyzer shall report a non-CRUD action.
- **Locks and nested writes.** WHEN a statement has a locking clause or a writing CTE, the analyzer shall report a lock or nested write fact.
- **MERGE.** IF a statement holds MERGE at the root or under a CTE, THEN the analyzer shall report an unmapped CRUD variant with unknown coverage.
- **Unmapped node.** IF an AST node type is unmapped, THEN the analyzer shall report unknown coverage for its scope.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-4` (stateless singleton)
- Must not change: the package reports facts only; the literal role allowlist belongs to Core's evaluator (epic-sql-analysis-framework story 2), not to the package. ~~(story 3)~~ superseded by Decision Z7.
- Must not change: the IR fact kinds of Core; a needed new kind is a Core contract change, not a package change.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03 | CTE plus correlated EXISTS | Root, CTE and subquery keep own scope; inner reference resolves to outer CTE | Story2 slice |
| REQ-03 | INSERT, filtered UPDATE, DELETE | Action, target, every `$n` occurrence, assignments and target predicate `present` | Story2 slice |
| REQ-03 | `DELETE FROM app.tasks`; `UPDATE ... WHERE id = id`; `WITH d AS (DELETE FROM app.tasks RETURNING id) SELECT id FROM d`; an UPDATE whose only WHERE is inside a scalar subquery | `absent`; `present`; nested target `absent`; outer target `absent` (PG-A06, PG-A07) | Story2 slice |
| REQ-03 | Parameterized LIMIT; LIMIT ALL; LIMIT NULL | Bound unknown; no effective bound with no literal site; no effective bound with a `null`-kind literal site; grammar distinction kept (PG-A08) | Story2 slice |
| REQ-13 | `LIMIT 10`, `LIMIT -1`, `OFFSET 20`, `FETCH FIRST 5 ROWS ONLY`, `ORDER BY 1`, `EXISTS (SELECT 1 ...)`, `SET title = NULL`, `WHERE title = NULL`, `SELECT 1`, `CAST($1 AS varchar(50))` | One literal site per literal with the role and kind of PG-A18; `-1` is an expression, not an unsigned integer; `50` is no literal site | Golden per role |
| REQ-14 | `SELECT app.recalculate($1)`, `SELECT lower(title) FROM app.tasks WHERE id = $1`, `SELECT nextval('s')` | Function-call facts with name and span; no unknown effect coverage; `'s'` is a `function_argument` string literal site, which the profile rejects as `SQLS_INLINE_VALUE` (user decision 2026-12-14, Decision Z6b: no function-argument role; bind it as `nextval($1)`) (PG-A20) | Golden |
| REQ-14 | `SELECT set_config('search_path', $1, false)` | Prohibited session effect finding with span (PG-A20) | Golden |
| Transaction control | `BEGIN; UPDATE ...; COMMIT`, `SAVEPOINT s; ... ROLLBACK TO s`, `PREPARE TRANSACTION 'x'`, `SET search_path TO x` | Allowed transaction-control actions; non-CRUD for PREPARE TRANSACTION and SET (PG-A19) | Story2 slice |
| Locks and MERGE | `SELECT ... FOR UPDATE`, data-modifying CTE with WHERE, MergeStmt at the root and under a CTE | Lock fact; nested write fact; unmapped variant with unknown coverage (PG-A06) | Story2 slice |

Verify: Run the Story2 slice; all fact goldens pass, including one literal-site golden per role (PG-A18) and the function-call goldens (PG-A20).

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-postgresql-analysis/epic-postgresql-analysis.md, section Requirements
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-02, PRD-06 (PRD-07 retired by Decision Z6c)
- profile — simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md, sections Supported syntax and AST mapping
- policy — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md, sections Statement and clause rules, Literal role allowlist (Z6b)
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md, fields `literalSites`, `functionCalls`, predicate status
- gates — simple-rdbms-rest-api/dialect-parser/postgresql-semantic-gates-v1.md, PG-A06, PG-A07, PG-A08, PG-A18, PG-A19, PG-A20

## Notes

- High-risk extra check: for every `A_Const` reached by the syntax oracle and the PG-A18 inputs, assert a literal site with a known role or an unknown literal-role coverage entry; none may be dropped silently.
- Decision: 2026-12-14 (user, Decision Z6c). REQ-08 and REQ-09 are retired: function calls are facts, there is no function allowlist and no "unknown function → indeterminate" rule. The former allowlist provenance rule, the three function goldens (allowlisted, unknown, writing) and the allowlist audit are removed. The former open question on initial allowlist membership is closed because no allowlist exists.
- Decision: 2026-12-14 (user, Decision Z6d). The `opaque AND NULL` truth-set golden is removed; the analyzer reports WHERE presence only.
- Decision: 2026-12-15 (user, Decision Z7). The facts are written by the package's `IIrMapper` into the shared IR; the literal role is set at the mapping site from the PostgreSQL `LiteralRoleMap` (story 3), and an unmapped node is a `DialectNode` with `partial` coverage.
