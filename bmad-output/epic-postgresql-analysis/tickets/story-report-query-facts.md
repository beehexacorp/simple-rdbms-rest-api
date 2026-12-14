---
id: 2
type: story
title: "Report PostgreSQL query facts"
parent: "epic-postgresql-analysis"
covers: ["REQ-03", "REQ-08", "REQ-09"]
invariants: ["INV-1", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/bmad-output/architecture-v1.md", "simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md"]
after: [1]
refined: true
hitl: false
risk: high
---

# Report PostgreSQL query facts

## Description

Map PostgreSQL AST nodes to scope, action, target, predicate, effect, placeholder and pagination facts, and classify function calls through the versioned allowlist (PRD-07).

## Requirements

- **REQ-03 — Semantic facts.** WHEN an AST is available, the analyzer shall report action, target, scope, predicate, direct effects, placeholders and effective limit evidence.
- **REQ-08 — Function allowlist.** WHEN a function call appears, the analyzer shall classify it against the versioned PostgreSQL 18.6 allowlist of built-in non-writing functions.
- **REQ-09 — Unknown function.** IF a called function is outside the allowlist, THEN the analyzer shall report unknown effect coverage for that call.
- **Allowlist provenance.** Each allowlist entry shall cite its official PostgreSQL documentation source and dialect version.
- **Unmapped node.** IF an AST node type is unmapped, THEN the analyzer shall report unknown coverage for its scope.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-4` (stateless singleton)
- Must not change: the allowlist file format belongs to the shared Core for reuse by other dialects.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-03 | CTE plus correlated EXISTS | Root, CTE and subquery keep own scope; inner reference resolves to outer CTE | Story2 slice |
| REQ-03 | INSERT, filtered UPDATE, DELETE | Action, target, every `$n` occurrence, assignments and predicate scope | Story2 slice |
| REQ-03 | Parameterized LIMIT; LIMIT ALL or NULL | Bound unknown; no effective bound, grammar distinction kept | Story2 slice |
| REQ-03 | `opaque AND NULL` predicate | Truth set FALSE and NULL; opaque effects unknown | Story2 slice |
| REQ-08 | Allowlisted function (e.g. `lower`) | Known non-writing effect | Golden |
| REQ-09 | Unknown user function | Unknown effect coverage | Golden |
| REQ-09 | Known writing function (e.g. `nextval`) | Not allowlisted; unknown effect coverage | Golden |

Verify: Run the Story2 slice; the three function goldens and all fact goldens pass.

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-postgresql-analysis/epic-postgresql-analysis.md, section Requirements
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-02, PRD-06, PRD-07
- profile — simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md

## Notes

- High-risk extra check: audit that every allowlist entry links to the PostgreSQL 18 documentation page.
- Open question: initial allowlist membership is not enumerated by any source; the builder derives it from official docs, non-blocking.
