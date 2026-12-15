---
id: 2
type: story
title: "Parse Firebird SQL offline with our own parser"
parent: "epic-firebird-analysis"
covers: ["REQ-02", "REQ-04", "REQ-05", "REQ-06", "REQ-07"]
okrs: []
invariants: ["INV-1", "INV-3", "INV-4", "INV-5"]
context: ["simple-rdbms-rest-api/dialect-parser/compiler-design.md", "simple-rdbms-rest-api/dialect-parser/frontend-algorithm.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md"]
after: ["1.1", "1.3"]
refined: true
hitl: false
risk: high
---

# Parse Firebird SQL offline with our own parser

## Description

A caller analyzes Firebird SQL dialect 3 offline through `ISqlAnalyzer` and gets every statement with byte spans, or a typed failure. The package `Beehexa.SqlSecure.Dialect.Firebird` holds our own lexer (a `LexerSpec` on LexerKit) and our own recursive-descent + Pratt parser (a `RecursiveDescentParser` subclass on the Toolkit), written by us from the Firebird Language Reference of the pinned server version and its release notes (Decision Z7) under the [grammar-source rule](../../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8) (Decision Z8). The package registers by family `firebird`. Story 5 maps facts on this output.

~~The parser is the ported `parse.y` grammar on the path chosen by spike 4, with the ported `Parser::yylexAux` lexer and `Keywords.cpp` table.~~ Superseded by Decision Z7 (2026-12-15).

## Requirements

- **REQ-02 — Version pin.** WHEN the package builds, the build shall record the pinned Firebird server version and the Language Reference edition its productions cite.
- IF a request declares a Firebird version outside the package's supported range, THEN the package shall report `unsupported`.
- **REQ-04 — Own parser.** WHEN the package parses dialect 3 text, the `RecursiveDescentParser` subclass shall consume it to EOF with the Toolkit's Pratt engine.
- WHEN the documented language admits two readings at one point, the parser shall choose one explicitly and cite the deciding Language Reference section.
- WHEN the suite runs, the conformance kit shall report 100% rule coverage of the CRUD and transaction-control productions (E1).
- IF a construct's `FeatureSet` flag is off for the declared version, THEN the parser shall fail with `invalid_for_version` (E6).
- **REQ-05 — Documented lexer.** WHEN the lexer scans dialect 3 input, the `LexerSpec` shall produce the token kinds and boundaries that the Language Reference specifies.
- WHEN a double-quoted token appears in dialect 3, the lexer shall report a delimited identifier.
- WHEN a character-set introducer such as `_UTF8 'x'` appears, the lexer shall report the introducer and the string as the Language Reference specifies.
- **REQ-06 — Pinned dialect.** IF the request declares SQL dialect 1 or 2, THEN the package shall report `unsupported` without parsing.
- **REQ-07 — Statement report.** WHEN input parses, the package shall report each statement with its byte span, or a typed failure.
- IF the input holds more than one statement, THEN the package shall report `unsupported` until the epic's batch open question is decided.
- IF the input holds the isql command `SET TERM`, THEN the package shall report `unsupported`.
- WHEN the caller supplies no limits, the package shall analyze the whole input without process stack overflow.
- IF input exceeds a consumer-supplied byte, depth or node limit, THEN the package shall report `budget_exceeded`.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-3` (parser error is failure), `INV-4` (immutable spec, request state), `INV-5` (own code)
- Must not change: Core, the evaluator and the Toolkit (epic-sql-analysis-framework); a missing Toolkit hook is added in the Toolkit with a default, never in Core.
- Must not copy: source code from GPL, IPL or IDPL engine sources (`parse.y`, `Parser.cpp`, `Keywords.cpp`, btyacc output and ports derived from them); grammars-v4, sqlglot, sqlparser-rs and ScriptDom may be test oracles and references.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-02 | Build metadata | Pinned server version and Language Reference edition recorded; a request for a version outside the range returns `unsupported` | Build check and unit test |
| REQ-04 | Each CRUD form from the Language Reference with `FIRST`, `SKIP`, `ROWS ... TO`, `OFFSET`/`FETCH`, `RETURNING` | One `Complete` statement with the exact span (E2 against the Language Reference goldens) | Story2 golden |
| REQ-04 | Each documented two-reading point, with its cited section | The documented parse; one golden per point | Story2 golden |
| REQ-04 | Conformance kit run | E1 100% rule coverage of the CRUD and transaction-control productions | Conformance kit |
| REQ-04 | A construct gated by a 4.0 flag, declared 3.0 (once a 4.0 flag exists) | `invalid_for_version` (E6) | Version golden |
| REQ-05 | `SELECT "Id" FROM T WHERE A = ?`, a nested comment, a quoted name containing `?`, `_UTF8 'x'` | Delimited identifier; exact byte ranges; one marker; introducer and string tokens as documented (E5, 100%) | Story2 golden |
| REQ-06 | Dialect 1 declared | `unsupported`, parser not invoked | Unit test |
| REQ-07 | `SELEC 1 FROM RDB$DATABASE`; two statements; `SET TERM ^ ;` | `Failed` with `syntax_error` and recognized heads; `unsupported`; `unsupported` | Negative test |
| REQ-07 | Every golden | Statement boundaries agree with the Language Reference goldens (E4, 100%) | Conformance kit |
| REQ-07 | Over a supplied limit; deep nesting with no limits | `budget_exceeded`; full report or typed failure, never a crash | Negative test |
| INV-4 | Parallel parses with one shared `LexerSpec` and `FeatureSet` | Identical results to a serial run; no locks | Concurrency test |

Verify: Run the Story2 slice of the Firebird package test project offline; every row above passes with no database, and the conformance kit reports E1, E2, E4, E5 and E6.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-firebird-analysis/epic-firebird-analysis.md, section Requirements
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections Grammar sources, Composition model, Test-oracle strategy
- algorithm — simple-rdbms-rest-api/dialect-parser/frontend-algorithm.md, own parsers
- language — https://firebirdsql.org/file/documentation/html/en/refdocs/fblangref30/firebird-30-language-reference.html
- language — https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-dml.html

## Notes

- Decision: 2026-12-15 (user, Decision Z7). The parser is our own ~~clean-room~~ (struck by Decision Z8) recursive-descent + Pratt parser on the Toolkit, written from the Language Reference; `parse.y` is not ported. REQ-02 … REQ-05 and INV-3 … INV-5 are rewritten in place; conflict parity, the backtracking driver and `yylexAux` parity are removed and E1–E6 replace them. Where btyacc resolves an ambiguity by trial parsing, the own parser resolves it explicitly in code from the documented language, and a golden covers each such point.
- History (superseded by Decision Z7, 2026-12-15): ~~REQ-02 — Grammar pin: pin `parse.y`, `Parser.cpp` and `Keywords.cpp` to the release tag. REQ-03 — Conflict parity: fail unless the conflict counts equal the pinned tag's `parse-conflicts.txt`. REQ-04 — Backtracking driver: trial-parse alternatives in btyacc order; run only `[ ]` trial actions in trial mode. REQ-05 — Lexer parity with `Parser::yylexAux`. Verification rows: build-check of the pinned tag and conflict counts; trial-parse goldens with no non-trial action. High-risk extra check: compare the generated conflict list with the pinned `parse-conflicts.txt`. `after: [3, 4]`.~~
- ~~Waits on epic-postgresql-analysis story 1 because: the shared Analyze entry point and report contract come from it.~~ Superseded by Decision Z7: waits on epic-sql-analysis-framework stories 1 and 3 (contracts, registry and Toolkit). Standalone boards cannot declare cross-epic `after`; confirm they are merged first. Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: ["1.1", "1.3"]` (framework stories 1 and 3).
- ~~Open question: pinned server version (epic open question on the SQL Account Firebird version; the vendor wiki names 3.0). It selects the Language Reference edition.~~
- Decision: 2026-12-15 (user). Pinned server version: Firebird **3.0**, Language Reference edition 3.0 (REQ-02).
- ~~Open question: Firebird batches (epic open question); until decided, more than one statement is `unsupported`.~~
- Decision (R&D, 2026-12-15): one statement per request; a multi-statement input is `unsupported` (epic Notes). Batch support is decided with the future Firebird adoption.
- ~~Decision: 2026-12-15 (refinement state, recomputed for Decision Z8). `refined: false` stays because human decisions remain: the user approves Requirements and Verification and answers the pinned server version open question; ~~spike 3 records the clean-room approval~~ (removed by Decision Z8). For the claim "same CRUD language as Firebird 3.0", the designated `RealDb` rows run (story 6); the offline goldens still ship.~~
- Decision: 2026-12-15 (user). Spike 7 is dropped and `after` is `[]`. The user approved this story's Requirements and Verification, the pinned version is 3.0 and the batch question is closed, so the story is `refined: true`. The "same CRUD language as Firebird 3.0" claim stays marked unverified until the designated `RealDb` rows run (story 6); refinement does not wait for them.
- Build order inside this story: write the SELECT part (single-table and joined SELECT, `FIRST`/`SKIP`, `ROWS`, `OFFSET`/`FETCH`, `WHERE`, `ORDER BY`, dialect 3 quoting) first, record the person-days it took in the epic Notes, then complete the remaining statements.
- ~~High-risk extra check: a reviewer who writes no code for the package checks each pull request for copied structure, rule names, action code or comments (clean-room review).~~ Removed by Decision Z8: normal code review checks the grammar-source rule.
- Decision: 2026-12-15 (user, Decision Z8). REQ-03 (provenance per production), its provenance-record requirement and its build-check row are removed; REQ-03 is retired in the epic. Spike 3 is dropped, so `after` is `[7]`. INV-5 is now "own code": no source code copied from GPL, IPL or IDPL engine sources.
