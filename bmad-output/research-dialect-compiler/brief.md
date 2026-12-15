---
title: 'Research brief: dialect compiler front end (vendor parsers vs own framework)'
type: technical
shape: select
mode: run (headless)
created: 2026-12-14
---

# Research brief: dialect compiler front end

## Decision

Select the parser strategy for SQL Analysis (CRUD profile v2, Decision Z6):

- **A** — keep a vendor parser per dialect (libpg_query via Npgquery for PostgreSQL, ScriptDom for SQL Server, port Firebird `parse.y`, transcribe SQL Anywhere docs);
- **B** — build an own extensible .NET compiler front-end framework for every dialect and version, vendor parsers used only as differential test oracles;
- **C** — hybrid.

If B or C wins: give the concrete architecture (composition model, lexer/parser/AST contracts, extension points, plan order, oracle strategy, plan changes).

## Requirements (derived from project documents; web research does not set them)

Hard gates:

| ID | Gate | Source in project |
|---|---|---|
| G1 | Fully parse CRUD DML (SELECT/INSERT/UPDATE/DELETE, CTEs, joins, subqueries, set ops, RETURNING/OUTPUT, pagination, locking clauses) and transaction control; recognize every other statement head well enough to reject it | `dialect-parser/crud-security-profile.md` |
| G2 | Anything unparsed fails closed (`unsupported`/`indeterminate`); parser recovery never counts as success | `dialect-parser/frontend-algorithm.md` §2 |
| G3 | Every literal reported with its grammar role; WHERE presence per UPDATE/DELETE target; placeholders inventoried | `crud-security-profile.md` Z6b, Z6d, Z6j |
| G4 | .NET 8 library, offline, synchronous, singleton parser, thread-safe, iterative traversal, no default limits | `bmad-output/architecture-v1.md` |
| G5 | License compatible with an MIT repository (no copyleft obligation on the shipped library without an owner/legal decision) | `AGENTS.md`, `compiler-design.md` license gate |
| G6 | Token boundaries match the engine for the pinned session settings (Z6e) | `crud-security-profile.md` Z6e |

Binding architecture constraints added mid-run (user, relayed by coordinator, 2026-12-14; logged as a `decision`):

| ID | Constraint |
|---|---|
| R1 | One syntax parser = one library (separate package per dialect); at runtime the parser library and grammar version are selected from the connection's declared dialect + server version |
| R2 | Validation is its own abstraction over the syntax tree; the CRUD profile v2 theory is shared, only dialect content differs (placeholder styles `:name` `@name` `?` `$n`, literal-role node kinds, statement-head mapping, transaction control) |
| R3 | Abstraction-first plugin/provider libraries: dialect N+1 = implement its parser + dialect-rules package + register; no change to Core, evaluator or REST API consumer. Report must show extension points, registry/selection, version composition, an add-dialect checklist, and evaluate prior art against the plug-in requirement |
| R4 | Short section: PostgreSQL `@name`→`$n` rewrite and per-dialect placeholder handling as dialect-package responsibilities |

Added dimension: **D7 .NET provider/plugin patterns** (`digests/d7-*.md`).

Weighted preferences (weights are an assumption, logged in `claims.md`):

| Criterion | Weight |
|---|---|
| Fidelity to the engine's accepted language for the bounded scope | 30 |
| Uniform AST/IR and extension model across 7 dialect targets | 20 |
| Maintenance per new engine version | 15 |
| Implementation effort to first usable dialect | 15 |
| Performance (.NET, allocation, no exceptions on hot path) | 10 |
| Licensing and supply-chain risk (native binaries, copyleft) | 10 |

## Dimensions (breadth-first; one researcher per dimension, round 1)

| Dim | Questions | Digest |
|---|---|---|
| D1 Engines | Q1: parser technology and grammar size per engine and general-purpose compiler | `digests/d1-*.md` (+ lead's own grammar counts) |
| D2a Prior art (JVM/Python/Rust/C++) | Q2: sqlglot, sqlparser-rs, Calcite, JSqlParser, ZetaSQL, DuckDB | `digests/d2a-*.md` |
| D2b Prior art (grammars, .NET) | Q2: grammars-v4 SQL, tree-sitter SQL, Gudu GSP, ANTLR4 C#, Parlot, Pidgin, Superpower, SqlParserCS | `digests/d2b-*.md` |
| D3 Algorithms | Q3: RD+Pratt, LALR/GLR, ALL(*), PEG; modular grammars; version deltas; shared AST; error handling; .NET performance | `digests/d3-*.md` |
| D4 Published syntax | Q4: official grammar/BNF/syntax references per dialect+version; ISO BNF; version-difference docs | `digests/d4-*.md` |
| D5 Correctness | Q5: differential testing, grammar fuzzing, conformance corpora, evidence standard | `digests/d5-*.md` |
| D6 Licensing + hard parts | Q6: clean-room grammar vs IPL/IDPL; copyright of grammars; licenses of grammars-v4/sqlglot/sqlparser-rs. Q7 hard parts: PG lexer/operators, T-SQL statement splitting, MySQL versioned comments/sql_mode, Firebird dialect 3 quoting, SQL Anywhere specifics | `digests/d6-*.md` |

## Knobs

preset deep (assumed: 7 independent questions), validation normal, red team off (configured), depth ≤ 2, sources ≤ 12 per dimension per round.

## Firewall

Researchers receive only their questions and the decision; no project files. Project documents set requirements only.
