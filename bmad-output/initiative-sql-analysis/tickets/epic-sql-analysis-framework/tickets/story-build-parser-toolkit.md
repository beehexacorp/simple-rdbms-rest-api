---
id: 3
type: story
title: "Build the parser Toolkit"
parent: "epic-sql-analysis-framework"
covers: ["REQ-18", "REQ-19", "REQ-20", "REQ-21", "REQ-22", "REQ-23", "REQ-24", "REQ-25"]
okrs: []
invariants: ["INV-1", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/compiler-design.md", "simple-rdbms-rest-api/dialect-parser/frontend-algorithm.md"]
after: [1]
refined: true
hitl: false
risk: high
---

# Build the parser Toolkit

## Description

A dialect package author gets the Toolkit `Beehexa.SqlSecure.Syntax`: LexerKit (a `ref struct` span cursor driven by a per-dialect `LexerSpec` with quotes, comment forms, executable comments, operator characters and a keyword table with categories), the `RecursiveDescentParser<TFeatures>` base with virtual CRUD-shaped productions and a Pratt expression engine, the head classifier and the immutable `FeatureSet` built from (family, version, settings). The Toolkit is proven on a small test grammar that lives in the test project; the Firebird package is its first production consumer. The PostgreSQL and SQL Server packages use only LexerKit and the head classifier.

## Requirements

- **REQ-18 — LexerKit tokens.** WHEN a package supplies a `LexerSpec`, LexerKit shall emit tokens with kind, channel and span, each character in exactly one token.
- WHEN a string, quoted identifier or comment appears, LexerKit shall emit it as one token on its own channel.
- WHEN a block comment nests and the `LexerSpec` allows nesting, LexerKit shall track the depth until the matching close.
- **REQ-19 — Lexical failure.** IF LexerKit cannot match the input at a position, THEN LexerKit shall return a `lexical_error` failure at that position.
- **REQ-20 — Parser base contract.** WHEN a `RecursiveDescentParser` subclass parses input, the base shall consume input to EOF and return `Complete`, `Failed` or `Unsupported` without throwing.
- IF tokens remain after a complete statement list, THEN the base shall return `Failed`.
- **REQ-21 — First error ends the parse.** IF the parser meets an unexpected token, THEN the base shall return `Failed` with the position and the expected-token set.
- **REQ-22 — Pratt expressions.** WHEN the base parses an expression, the Pratt engine shall build the tree from the subclass's precedence table.
- WHEN a subclass overrides one production, the base shall keep every other production unchanged.
- **REQ-23 — Version flags.** IF a production's `FeatureSet` flag is off for the declared version, THEN the parser shall fail with `invalid_for_version`.
- The `FeatureSet` shall default every flag to off.
- **REQ-24 — Head classifier.** WHEN a parse fails, the head classifier shall report the statement heads it finds on the code-channel tokens.
- **REQ-25 — Deep input.** WHEN deep nesting arrives without a supplied limit, the parser base shall return a result or typed failure without stack overflow.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-4` (immutable shared state: `LexerSpec` and `FeatureSet` are immutable; tokens, stacks and trees are per request)
- Must not change: the Abstractions contracts from story 1 (`Token`, `SyntaxResult`, `SyntaxFailure`).
- Boundary: the base grammar is the CRUD shape all six targets share, not ISO-complete. Productions check flags and never branch on version numbers.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-18 | Test grammar input with a string, a quoted identifier, a line comment, a nested block comment and an operator run | Every character in exactly one token; strings and comments one token each with their channel; exact spans | Story3 golden |
| REQ-19 | Unterminated string; a character outside the `LexerSpec` | `lexical_error` at the start position; no token skipped | Negative test |
| REQ-20 | `SELECT a FROM t;` then the same text followed by `)` | `Complete`; `Failed` at the `)` position | Story3 golden |
| REQ-21 | `SELECT FROM t` | `Failed` with position of `FROM` and an expected-token set; no recovered tree | Negative test |
| REQ-22 | `a + b * c`, `(a + b) * c`, `NOT a = b AND c` under the test precedence table | Tree shapes match the table | Story3 golden |
| REQ-22 | A test subclass that overrides only `ParseRowLimit` | All other goldens unchanged | Unit test |
| REQ-23 | Test flag `OffsetFetch` with threshold 2.0; the same statement at versions 1.0 and 2.0 | `invalid_for_version` at 1.0; `Complete` at 2.0 | Version golden |
| REQ-24 | `DROP TABLE t` against a grammar that lacks DROP | `Failed` with recognized head `DROP TABLE` | Unit test |
| REQ-25 | 100,000 nested parentheses with no limits | A result or a typed failure; the test process stays alive | Negative test |
| INV-4 | 10,000 parallel parses with one shared `LexerSpec` and `FeatureSet` | Results identical to a serial run; no locks | Concurrency test |

Verify: Run the Story3 slice of the Toolkit test project offline; every row passes on the test grammar.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-analysis-framework/epic-sql-analysis-framework.md, section Requirements
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections Composition model, Contracts and parse results, Extension points
- algorithm — simple-rdbms-rest-api/dialect-parser/frontend-algorithm.md, own parsers and head classifier
- research — simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md, sections 3 and 8.3

## Notes

- Decision: 2026-12-15 (user, Decision Z7). Own-parser packages (Firebird, SAP SQL Anywhere, MySQL, MariaDB) subclass this base; a hook a new dialect needs is added here with a default that keeps existing dialects unchanged, never in Core.
- Assumption: deep input is handled by an explicit work stack or a depth guard inside the base that returns a typed failure; the library still sets no default consumer limit (decision A, 2026-12-11). The implementer chooses the mechanism and records it in the Toolkit README.
- High-risk extra check: fuzz the test grammar with bounded random token sequences and confirm `Parse` never throws and never returns `Complete` for leftover input.
