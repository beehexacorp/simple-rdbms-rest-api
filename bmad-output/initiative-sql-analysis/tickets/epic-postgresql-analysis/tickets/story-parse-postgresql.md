---
id: 1
type: story
title: "Parse PostgreSQL SQL offline"
parent: "epic-postgresql-analysis"
covers: ["REQ-01", "REQ-02", "REQ-07", "REQ-17", "REQ-18"]
invariants: ["INV-1", "INV-3", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/bmad-output/architecture-v1.md", "simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md", "simple-rdbms-rest-api/dialect-parser/compiler-design.md"]
after: [5, "1.1"]
refined: true
hitl: false
risk: high
---

# Parse PostgreSQL SQL offline

## Description

Deliver the front end of the PostgreSQL package `Beehexa.SqlSecure.Dialect.PostgreSql`: an `IDialectFrontEnd` that wraps libpg_query through the wrapper chosen by spike 5 (Npgquery 1.2.0 by default) and returns `Complete`, `Failed` or `Unsupported`, and a root-level `IIrMapper` that maps each statement root to an IR statement with its category, head and span. The package registers by family `postgresql` and supports only the pinned libpg_query major. A caller analyzes through Core's `ISqlAnalyzer` and gets every root of a batch or a typed parse failure. Story 2 extends the mapper with full facts; story 6 adds the own lexer and rewriter.

~~Deliver the shared Core request/report contract with optional consumer-supplied limits, then the PostgreSQL adapter's Analyze entry point reporting every root of a batch and typed parse failures. The Firebird, SAP and SQL Server adapters reuse this Core.~~ Superseded by Decision Z7 (2026-12-15): Core is built in epic-sql-analysis-framework story 1.

## Requirements

- **REQ-17 — Package registration.** WHEN a host calls `AddSqlSecurePostgreSql()`, the registry shall resolve family `postgresql` at the pinned major to this package.
- **REQ-18 — Pinned major.** IF the request declares a PostgreSQL major other than the pinned libpg_query major, THEN the package shall report `unsupported`.
- **REQ-01 — Parser report.** WHEN SQL matches the qualified PostgreSQL grammar, the adapter shall report every parsed root and supported nested block.
- **REQ-02 — Incomplete input.** IF parsing, grammar coverage or required settings are incomplete, THEN the analyzer shall report the typed failure.
- **REQ-07 — Optional limits.** IF input exceeds a consumer-supplied byte, AST-depth or node-count limit, THEN the analyzer shall report `budget_exceeded`.
- **No limits.** WHEN the caller supplies no limits, the analyzer shall analyze the whole input.
- **Extreme input.** IF libpg_query fails on extreme input, such as a stack-depth error, THEN the adapter shall report a typed parse failure.
- ~~**Npgquery error.** IF Npgquery returns a non-empty `Error` result, THEN the front end shall return `Failed`, which Core reports as `invalid` with a parse diagnostic.~~
- **Native rejection.** IF Npgquery returns a non-empty `Error` result, THEN the front end shall return `Failed(native_failure)`, which Core reports as `parse_rejected`.
- **Unmapped root.** IF a statement root has no IR mapping yet, THEN the mapper shall emit a `DialectNode` for it.
- **Pre-checks.** IF input has an embedded NUL, THEN the package shall return `invalid` (malformed managed input) without invoking libpg_query; Core's pipeline rejects invalid UTF-8 first.
- **Unknown settings.** IF settings are unknown, THEN the adapter shall report `unsupported` without invoking the parser.
- **Pinned settings.** IF a declared setting differs from the pinned default, such as `standard_conforming_strings=off`, THEN the adapter shall report `unsupported`.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-3` (parser error is failure), `INV-4` (stateless singleton)
- Must not change: Core, the evaluator and the Abstractions contracts (epic-sql-analysis-framework); the package depends only on Abstractions and, from the Toolkit, LexerKit and the head classifier (Decision Z7).
- ~~Must not change: the shared Core contract has no PostgreSQL type dependency.~~ (superseded by Decision Z7: Core is a separate framework package)

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-17 | `services.AddSqlSecurePostgreSql()`; `Analyze` with `DialectId("postgresql", 18.6, pinned defaults)` | Package resolved by the registry; report produced through `ISqlAnalyzer` | Story1 test slice |
| REQ-18 | `DialectId("postgresql", 17.4, pinned defaults)`; no version | `unsupported`, libpg_query not invoked | Unit test |
| REQ-01 | Every syntax-oracle case | Grammar status, root kind, byte range and `$n` parameter byte ranges match | Story1 test slice |
| INV-3 | Input where Npgquery returns `Error` without throwing | `parse_rejected` (~~`invalid`~~), never `complete` | Unit test |
| REQ-02 | Unknown settings, a declared non-default setting (`standard_conforming_strings=off`, `backslash_quote=on`) or provider template | `unsupported`, backend not invoked | Unit test |
| REQ-01 | Syntax oracle `batch` (two roots) | Two roots with exact byte ranges; exact `statementCount`; no root-count failure (Decision Z6g) | Story1 test slice |
| REQ-02 | Invalid UTF-8 or embedded NUL | `invalid`, backend not invoked | Unit test |
| REQ-07 | Bytes, depth or node count over a consumer-supplied limit; no limits on deeply nested input; cancellation before native call | `budget_exceeded` naming the limit; whole input analyzed iteratively or typed parse failure, no crash; `cancelled` | Unit test |
| INV-4 | Same singleton parser on parallel threads | Identical reports to serial run | Concurrency test |
| INV-1 | Build and run | The package builds against the framework with no Core file changed; tests run with no database fixture | Isolated build |

Verify: Run the Story1 slice of the PostgreSQL package test project through `ISqlAnalyzer`; all oracle cases and failure cases pass with no database.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-postgresql-analysis/epic-postgresql-analysis.md, section Requirements
- profile — simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, Verification [403]
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections Components, Contracts and parse results, Parser implementation strategy

## Notes

- ~~High-risk extra check: run 200,000 parses and confirm RSS plateaus (no native leak).~~ Decision (R&D, 2026-12-15): the 200,000-parse native-leak run is a stress workload, so it is an opt-in measurement that runs only with explicit user authorization. It is excluded from the default test run and from Done-when. The 2026-12-11 research run (RSS plateau after 200,000 parses) stays informational evidence. The default suite verifies leak safety structurally: every native result is freed in a `finally` block.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported.
- Decision: 2026-12-14 (user, Decision Z6e, Z6g). The pinned PostgreSQL settings are an installation and connection requirement; a declared non-default is `unsupported`. A batch reports every root; the root count is a fact, not a failure.
- Decision: 2026-12-15 (user, Decision Z7; product owner ticket pass). This story no longer builds the shared Core request/report contract; it builds the PostgreSQL package front end and root-level mapper on the framework. libpg_query is pinned to one PostgreSQL major, so the package declares that major as its whole supported range.
- ~~Waits on epic-sql-analysis-framework story 1 because: the contracts, registry and `ISqlAnalyzer` pipeline come from it. Standalone boards cannot declare cross-epic `after`; confirm it is merged first.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [5, "1.1"]` (framework story 1).
- Waits on spike 5 because: it names the wrapper this story pins.
- Decision (R&D, 2026-12-15): failure status names follow the [API contract](../../../../../dialect-parser/api-contract.md#report-status-and-coverage) and the [compiler design](../../../../../dialect-parser/compiler-design.md#contracts-and-parse-results) mapping. A native syntax rejection (Npgquery `Error`, libpg_query gives no stable error kind) is `parse_rejected`; malformed managed input (invalid UTF-8, embedded NUL) is `invalid`. The earlier `invalid` for an Npgquery `Error` is struck above.
