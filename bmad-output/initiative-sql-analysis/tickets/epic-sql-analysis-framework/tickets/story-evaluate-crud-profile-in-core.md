---
id: 2
type: story
title: "Evaluate CRUD profile v2 in Core"
parent: "epic-sql-analysis-framework"
covers: ["REQ-11", "REQ-12", "REQ-13", "REQ-14", "REQ-15", "REQ-16", "REQ-17"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3"]
context: ["simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/dialect-parser/postgresql-crud-oracle.json", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/compiler-design.md"]
after: [1]
refined: true
hitl: false
risk: high
---

# Evaluate CRUD profile v2 in Core

## Description

Deliver Core's pure `ICrudProfileEvaluator` for CRUD profile v2 (`crud-strict-v2`, Decision Z6). It decides each statement and combines the batch, applies the literal role allowlist and binding by placeholder style, and keeps injection and fingerprint evidence separate from the decision. It holds every rule of the profile and reads dialect content (placeholder style, statement heads, literal-role map, transaction-control policy, session-effect built-ins, pinned settings) only through the package's `IDialectRules`. Every dialect package reuses it unchanged. This moves the evaluator out of epic-postgresql-analysis story 3.

## Requirements

- **REQ-11 — Statement decisions.** WHEN the evaluator receives a report, binding evidence and `IDialectRules`, it shall decide each statement with reject-then-indeterminate precedence and stable reason codes.
- **Unrestricted write.** IF an UPDATE or DELETE target, root or nested, has an `absent` WHERE, THEN the evaluator shall reject with `SQLS_UNRESTRICTED_WRITE`.
- **Facts never gate.** The evaluator shall keep the decision unchanged by function calls, effect closure, lock effects, predicate content and pagination bounds.
- **REQ-12 — Batch decision.** WHEN every statement has a decision, the evaluator shall combine them by the profile batch table and return `statementDecisions`.
- IF any statement rejects or complete grammar proves zero statements, THEN the evaluator shall reject, listing each rejecting statement's ID and reasons.
- The evaluator shall not emit the retired code `SQLS_MULTISTATEMENT`.
- **REQ-13 — Literal role allowlist.** IF a literal site's role and kind are outside the profile's literal role allowlist, THEN the evaluator shall reject with `SQLS_INLINE_VALUE`.
- **REQ-14 — Binding by placeholder style.** WHEN binding evidence is supplied, the evaluator shall match each placeholder by the placeholder style of the dialect rules.
- WHEN the style is `$n`, the evaluator shall match each `$n` to the parameter at ordinal n of its own statement.
- WHEN the style is positional `?`, the evaluator shall match each marker to the parameter at its occurrence ordinal.
- WHEN the style is `@name`, the evaluator shall match each placeholder to the parameter with the same name.
- IF authoritative binding evidence lacks a parameter for a placeholder, THEN the evaluator shall reject with `SQLS_UNBOUND_PARAMETER`.
- **REQ-15 — Dialect content only.** The evaluator shall read dialect-specific content only through `IDialectRules`.
- IF the report declares a non-default pinned setting from `IDialectRules`, THEN the evaluator shall return `indeterminate`.
- **REQ-16 — Injection evidence.** WHEN pattern or provenance evidence is supplied, the analyzer shall report the matching evidence state and score availability.
- **REQ-17 — Optional fingerprint.** WHEN a template fingerprint is supplied, the analyzer shall report its match as evidence without changing the policy decision.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (no silent success), `INV-3` (dialect-agnostic Core)
- Must not change: the profile rules of [CRUD profile v2](../../../../../dialect-parser/crud-security-profile.md); the literal role allowlist lives in the profile, not in a package.
- Boundary: each package's real `IDialectRules` is built and tested in that package's epic; this story uses rules fixtures only.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-11, REQ-12 | Each of the 48 `crud-strict-v2` synthetic report vectors with a rules fixture holding the PostgreSQL content of the profile | Exact batch decision, reason set and `expectedStatementDecisions`; DDL beats unknown binding | Story2 slice |
| REQ-12 | `batch-crud-allowed`, `batch-one-ddl-rejected`, `batch-indeterminate-member`, `empty` | `allow_candidate`; `reject` naming the failing statement; `indeterminate`; `reject` with `SQLS_EMPTY_BATCH` | Story2 slice |
| REQ-13 | Each allowed role vector and each rejected literal vector of the oracle | No finding for allowed roles; `SQLS_INLINE_VALUE` with role and span otherwise | Story2 slice |
| REQ-14 | Three rules fixtures: `$n` (two statements each using `$1`), `?` (two markers, two ordered parameters), `@name` (`id` bound, `name` missing) | Per-statement ordinals verified; occurrence ordinals verified; `reject` with `SQLS_UNBOUND_PARAMETER` for the missing name | Unit test |
| REQ-15 | Two rules fixtures that differ only in `SessionEffectBuiltins` and `TransactionControl`, on the same report | Decisions differ only as the fixtures dictate | Unit test |
| REQ-15, INV-3 | Evaluator assembly | No reference to a dialect package and no branch on a family name | Build check and code search |
| INV-2 | Author claim, stale or mismatched binding evidence; a declared non-default setting | `indeterminate` | Unit test |
| REQ-16 | Absent, aligned, departed and unresolved evidence; a `WHERE a = $1 OR 1=1` pattern match | Assessment state reported; the pattern match stays an advisory suspicion; score unavailable | Unit test |
| REQ-17 | Fingerprint match and mismatch on the same report | Evidence differs; decision identical | Unit test |

Verify: Run the Story2 slice offline; all 48 `crud-strict-v2` vectors and every row above pass.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-analysis-framework/epic-sql-analysis-framework.md, section Requirements
- policy — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md, sections Literal role allowlist (Z6b), Batches (Z6g), Deterministic evaluation
- oracle — simple-rdbms-rest-api/dialect-parser/postgresql-crud-oracle.json
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, section Validation: shared theory, dialect content
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md, `ProfileResult.statementDecisions`

## Notes

- Decision: 2026-12-15 (user, Decision Z7). The evaluator is Core's `ICrudProfileEvaluator.Evaluate(report, bindingEvidence, IDialectRules)`; it replaces the former `IAnalysisProfile` and the evaluator part of epic-postgresql-analysis story 3.
- Decision: 2026-12-14 (user, Decision Z6). The evaluator implements `crud-strict-v2`: role-based literal allowlist (Z6b), function calls as facts (Z6c), WHERE presence only (Z6d), pinned settings (Z6e), batch passes when every statement passes (Z6g), unbound placeholder rejects and pattern matches are advisory (Z6j).
- High-risk extra check: mutate each oracle allow vector by one prohibited feature, including one disallowed literal role and one statement without WHERE appended to a passing batch, and confirm none stays `allow_candidate`.
