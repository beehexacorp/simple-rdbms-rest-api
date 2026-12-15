---
id: 6
type: story
title: "Rewrite PostgreSQL named placeholders with our own lexer"
parent: "epic-postgresql-analysis"
covers: ["REQ-19", "REQ-20", "REQ-21", "REQ-22", "REQ-23"]
okrs: []
invariants: ["INV-1", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/compiler-design.md", "simple-rdbms-rest-api/bmad-output/architecture-v1.md", "simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md"]
after: [5, 1, "1.3"]
refined: true
hitl: false
risk: high
---

# Rewrite PostgreSQL named placeholders with our own lexer

## Description

The PostgreSQL package gets our own PostgreSQL lexer: a `LexerSpec` on the Toolkit's LexerKit, written from the PostgreSQL 18 [lexical structure](https://www.postgresql.org/docs/18/sql-syntax-lexical.html) chapter (adapting `scan.l` with attribution is allowed under the PostgreSQL License). The lexer feeds the head classifier, which explains a libpg_query failure, and the package's `IPlaceholderRewriter`, which turns legacy `@name` placeholders into server `$n` text numbered per statement (Decisions Z6i, Z7). The REST API calls this rewriter and executes exactly its output (epic-rest-api-adoption story 3). Because the rewriter splits statements with our own lexer, its boundaries must equal libpg_query's statement spans of the rewritten text; any difference returns `unsupported`. The lexer and rewriter are differential-tested against libpg_query (E4, E5), with the oracle form chosen by spike 5.

## Requirements

- **REQ-19 — Own lexer agreement.** WHEN the own PostgreSQL lexer scans text, its token kinds and boundaries shall equal the libpg_query oracle's (E5).
- WHEN the input holds a dollar-quoted string, the lexer shall end it only at the exact opening delimiter.
- WHEN the input holds `E''` or `U&''` strings or nested block comments, the lexer shall follow the PostgreSQL 18 lexical rules for them.
- **REQ-20 — Placeholder rewrite.** WHEN the rewriter receives `@name` text and parameter names, it shall return per-statement `$n` text, a binding map and a span map.
- WHEN an operator token exactly `@` is directly followed by an identifier or keyword token, the rewriter shall treat the pair as a placeholder.
- The rewriter shall leave `@` inside strings, dollar quotes, quoted identifiers and comments unchanged.
- The rewriter shall leave the operators `@@`, `@>` and `<@` unchanged.
- WHEN the rewriter matches a placeholder name, it shall compare it with parameter names case-insensitively (ordinal ignore-case).
- IF two parameter names differ only in case, THEN the rewriter shall return a failure and no server text.
- WHEN the rewriter numbers placeholders, it shall number distinct names per statement by first occurrence and reuse a repeated name's number.
- WHEN the text holds `:name`, the rewriter shall leave it unchanged.
- **REQ-21 — Unbound name.** IF an `@name` matches no parameter name, THEN the rewriter shall return `SQLS_UNBOUND_PARAMETER` and no server text.
- **REQ-22 — Boundary agreement.** IF own-lexer statement boundaries differ from libpg_query statement spans of the rewritten text, THEN the package shall report `unsupported`.
- **REQ-23 — Recognized heads.** WHEN libpg_query rejects the input, the package shall report the statement heads the head classifier finds on own-lexer tokens.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-4` (stateless singleton: the `LexerSpec` is immutable; tokens and maps are per request)
- Must not change: Core and the Toolkit; the REST API's execution path (epic-rest-api-adoption story 3 consumes this rewriter, it does not own one).
- Boundary: the rewriter never substitutes values into SQL text; values stay in the binding map.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-19 | Every syntax-oracle input and the lexical goldens (dollar quotes with tags, `E'\''`, `U&'d\0061t'`, nested comments, `+-` operator endings, `@` prefix operator) | Token kinds and boundaries equal the libpg_query oracle (scanner tokens, or parse locations if spike 5 finds no scanner access); 100% agreement (E5) | Differential test |
| REQ-20 | `SELECT id FROM t WHERE id = @id LIMIT 10` with names `id` | `SELECT id FROM t WHERE id = $1 LIMIT 10`; binding map `$1 → id`; span map back to the original | Golden |
| REQ-20 | `UPDATE t SET title = @title WHERE id = @id; SELECT id, title FROM t WHERE id = @id` | `$1`, `$2` in statement 1 and `$1` in statement 2 | Golden |
| REQ-20 | `@id` inside `'...'`, `$$...$$`, `"..."`, `-- ...` and `/* ... */`; `a @> b`; `@@x`; `WHERE id = :id` | Text unchanged at those positions | Golden per exclusion |
| REQ-20 | Names `Id` and `id` together | Failure; no server text | Negative test |
| REQ-21 | `WHERE id = @missing` with names `id` | `SQLS_UNBOUND_PARAMETER`; no server text | Negative test |
| REQ-22 | Every golden; a fixture where a test lexer stub splits one statement in two | Boundaries equal libpg_query spans (E4, 100%); the stub case returns `unsupported` | Differential test and unit test |
| REQ-23 | `DROP TABLE t; SELEC 1` | `Failed` from libpg_query with recognized head `DROP TABLE`, certainty `inferred` | Unit test |
| INV-4 | 10,000 parallel rewrites with one shared `LexerSpec` | Results identical to a serial run | Concurrency test |

Verify: Run the Story6 slice of the PostgreSQL package test project offline; every golden, the E4 and E5 differential and the negative cases pass.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-postgresql-analysis/epic-postgresql-analysis.md, section Requirements
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections Placeholders and rewriters, Test-oracle strategy (E4, E5)
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section PostgreSQL named-placeholder rewrite (Decision Z6i)
- language — https://www.postgresql.org/docs/18/sql-syntax-lexical.html
- consumer — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-rest-api-adoption/tickets/story-execute-postgresql-analyzed-text.md

## Notes

- Decision: 2026-12-15 (user, Decision Z7). The `@name`→`$n` rewrite moves into the PostgreSQL package as `IPlaceholderRewriter` on our own lexer; the REST API calls `GetRewriter(id)?.Rewrite(...)` and analyzes and executes the returned text.
- Decision: 2026-12-15 (architect R&D, Decision Z7). Statement boundaries are the top-level `;` tokens of the own lexer over the original text; after the rewrite they must equal libpg_query's statement spans of the rewritten text, otherwise `unsupported`.
- Decision: 2026-12-14 (architect R&D, not user-stated). An unused parameter name is allowed and is not bound; `:name` is not a placeholder.
- ~~Waits on epic-sql-analysis-framework story 3 because: LexerKit and the head classifier come from it. Standalone boards cannot declare cross-epic `after`; confirm it is merged first.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [5, 1, "1.3"]` (framework story 3).
- High-risk extra check: fuzz the lexer with bounded random byte strings over the PostgreSQL character classes and compare boundaries with the oracle; every disagreement becomes a golden.
