---
id: 3
type: story
title: "Supply the PostgreSQL dialect rules"
parent: "epic-postgresql-analysis"
covers: ["REQ-24", "REQ-25"]
invariants: ["INV-1", "INV-2"]
context: ["simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/dialect-parser/postgresql-semantic-gates-v1.md", "simple-rdbms-rest-api/dialect-parser/compiler-design.md"]
after: [2, "1.2"]
refined: true
hitl: false
risk: high
---

# Supply the PostgreSQL dialect rules

## Description

The PostgreSQL package supplies its `IDialectRules`: placeholder style `$n` with per-statement ordinals, the statement-head map (native head → category), the literal-role map that story 2's mapper uses, the transaction-control policy, the session-effect built-in `set_config` and the pinned settings. PostgreSQL SQL goldens then get their CRUD profile v2 decisions from Core's `ICrudProfileEvaluator` with these rules, end to end through the package. The evaluator itself, with the 48 `crud-strict-v2` vectors, is built in epic-sql-analysis-framework story 2 (Decision Z7).

~~Deliver the shared pure CRUD profile v2 evaluator (`crud-strict-v2`): it decides each statement, combines the batch, applies the literal role allowlist and per-statement `$n` binding, and keeps injection and fingerprint evidence separate. The Firebird, SAP and SQL Server epics reuse this evaluator.~~ Superseded by Decision Z7 (2026-12-15).

## Requirements

- **REQ-24 — PostgreSQL rules.** The package shall supply `IDialectRules`: `$n` placeholders, statement heads, literal-role map, transaction control, `set_config` and pinned settings.
- WHEN a statement head is BEGIN, START, COMMIT, ROLLBACK, SAVEPOINT, RELEASE or ROLLBACK TO, the rules shall map it to allowed transaction control.
- WHEN a statement head is PREPARE TRANSACTION, COMMIT PREPARED, ROLLBACK PREPARED or SET, the rules shall map it to non-CRUD.
- The rules shall pin `standard_conforming_strings=on` and `backslash_quote=safe_encoding` as the PostgreSQL settings.
- **REQ-25 — Decision goldens.** WHEN PostgreSQL SQL goldens run through Core's evaluator with these rules, the package tests shall match each expected decision and reasons.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (no silent success)
- Must not change: Core's evaluator; the rules supply content only and hold no decision logic (Decision Z7). The literal role allowlist lives in the profile, not in the package.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-24 | The PostgreSQL `IDialectRules` instance | Placeholder style `$n` per statement; heads, literal-role map, transaction-control policy, `set_config` and pinned settings equal the rules golden derived from the [PostgreSQL profile](../../../../../dialect-parser/postgresql-profile-v1.md) | Rules golden |
| REQ-25 | PG-A18 SQL inputs (`LIMIT 10`, `LIMIT -1`, `OFFSET 20`, `ORDER BY 1`, `EXISTS (SELECT 1 ...)`, `SET title = NULL`, `WHERE title = NULL`, `SELECT 1`) | `allow_candidate` for the allowed roles; `reject` with `SQLS_INLINE_VALUE`, role and span otherwise | End-to-end golden |
| REQ-25 | PG-A19 SQL inputs: `BEGIN; UPDATE ... WHERE id = $1; COMMIT`, `SAVEPOINT s; ... ROLLBACK TO s`, `PREPARE TRANSACTION 'x'`, `SELECT id FROM t WHERE id = $1; DELETE FROM t` | Batch `allow_candidate`; `allow_candidate`; `reject` with `SQLS_NONCRUD_ACTION`; `reject` naming statement 2 with `SQLS_UNRESTRICTED_WRITE` | End-to-end golden |
| REQ-25 | PG-A20 SQL inputs: `SELECT app.recalculate($1)`, `SELECT nextval('s')`, `SELECT set_config('search_path', $1, false)` | `allow_candidate`; `reject` with `SQLS_INLINE_VALUE` (role `function_argument`); `reject` with `SQLS_PROHIBITED_EFFECT` | End-to-end golden |
| REQ-25 | Two statements that each use `$1`, with per-statement positional evidence | Each statement binds its own `$1` | End-to-end golden |
| INV-2 | Declared `standard_conforming_strings=off` | `unsupported`, decision `indeterminate` | End-to-end golden |

Verify: Run the Story3 slice offline; the rules golden and every end-to-end decision golden pass.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-postgresql-analysis/epic-postgresql-analysis.md, section Requirements
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-03, PRD-04
- profile — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md, sections Literal role allowlist (Z6b), Batches (Z6g), Deterministic evaluation
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md, `ProfileResult.statementDecisions`
- oracle — simple-rdbms-rest-api/dialect-parser/postgresql-crud-oracle.json (run in epic-sql-analysis-framework story 2)
- gates — simple-rdbms-rest-api/dialect-parser/postgresql-semantic-gates-v1.md, PG-A18, PG-A19, PG-A20
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, section Validation: shared theory, dialect content

## Notes

- ~~High-risk extra check: mutate each oracle allow case by one prohibited feature, including one disallowed literal role and one statement without WHERE appended to a passing batch, and confirm none stays `allow_candidate`.~~ Moved to epic-sql-analysis-framework story 2 (Decision Z7).
- High-risk extra check: for every PostgreSQL statement head the syntax oracle reaches, assert the rules map it to a category; an unmapped head must yield `partial` coverage, never `allow_candidate`.
- Decision: 2026-12-14 (user, Decision Z6). The evaluator implements `crud-strict-v2`. "Unknown function → indeterminate" is removed from the INV-2 cases (Decision Z6c); an inline literal rejects only outside the literal role allowlist (Decision Z6b); a batch is decided statement by statement (Decision Z6g).
- Decision: 2026-12-15 (user, Decision Z7; product owner ticket pass). This story no longer builds the evaluator. It supplies the PostgreSQL `IDialectRules` and the end-to-end decision goldens; REQ-04, REQ-05, REQ-10, REQ-11, REQ-15 and REQ-16 are retired in this epic and continue as epic-sql-analysis-framework REQ-11, REQ-16, REQ-14, REQ-17, REQ-12 and REQ-13. The former requirement bullets (batch reject, batch indeterminate, retired code `SQLS_MULTISTATEMENT`, allowed literal, unrestricted write, facts never gate, missing binding) and verification rows (48 oracle vectors, batches, literal roles, binding, evidence, fingerprint) moved with them. The file name is kept so existing links stay valid.
- ~~Waits on epic-sql-analysis-framework story 2 because: Core's evaluator comes from it. Standalone boards cannot declare cross-epic `after`; confirm it is merged first.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [2, "1.2"]` (framework story 2).
