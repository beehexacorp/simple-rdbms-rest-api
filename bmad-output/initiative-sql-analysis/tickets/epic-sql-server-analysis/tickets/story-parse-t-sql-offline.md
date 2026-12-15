---
id: 1
type: story
title: "Parse T-SQL offline"
parent: epic-sql-server-analysis
covers: [REQ-01, REQ-02, REQ-03, REQ-04, REQ-14, REQ-15]
okrs: []
invariants: [INV-1, INV-3, INV-4]
context: [simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md, simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md, simple-rdbms-rest-api/bmad-output/architecture-v1.md, simple-rdbms-rest-api/dialect-parser/compiler-design.md]
after: ["1.1"]
refined: true
hitl: false
risk: high
---

# Parse T-SQL offline

## Description

A caller submits a T-SQL script with a `DialectId` (family `sqlserver`, target version, pinned settings) through `ISqlAnalyzer` and gets every batch statement with byte spans, or a typed failure. The vendor-backed package `Beehexa.SqlSecure.Dialect.SqlServer` registers in Core's registry and wraps ScriptDom behind `IDialectFrontEnd`, selecting the parser with `TSqlParser.Create(SqlVersion, true)` (Decision Z7). Later stories build IR facts on this parse output.

## Requirements

- **REQ-01 — Versioned parse:** WHEN a caller submits T-SQL with a session profile, the adapter shall parse with the declared target version's parser and report statement byte spans.
- IF the session profile declares a version outside SQL Server 2008 through 2022, THEN the adapter shall report `unsupported`.
- WHEN a script holds two statements without a semicolon, the adapter shall report two statements in one batch.
- WHEN the session profile omits QUOTED_IDENTIFIER, the adapter shall parse with QUOTED_IDENTIFIER ON.
- IF the session profile declares QUOTED_IDENTIFIER OFF, THEN the adapter shall report `unsupported` without parsing.
- **REQ-15 — Package registration:** WHEN a host calls `AddSqlSecureSqlServer()`, the registry shall resolve family `sqlserver` for versions 2008 to 2022 to this package.
- **REQ-02 — Parse failure:** IF ScriptDom returns any parse error, including syntax invalid for the declared version, THEN the adapter shall report a typed parse failure.
- **REQ-14 — Version failure kind:** IF the declared version's parser fails and the newest supported parser accepts, THEN the package shall report `invalid_for_version`.
- IF the declared version's parser fails and the newest supported parser also fails, THEN the package shall report `syntax_error`.
- The package shall use the newest parser's result only to classify the failure, never to return `Complete`.
- **REQ-03 — Optional limits:** IF input exceeds a consumer-supplied byte, AST-depth or node-count limit, THEN the adapter shall report a typed limit failure.
- WHEN the caller supplies no limits, the adapter shall analyze the whole input with iterative AST traversal.
- **REQ-04 — Client batch separator:** IF the script contains a GO batch separator, THEN the adapter shall report unsupported client syntax.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Offline), `INV-3` (Session match), `INV-4` (Shared parser)
- Must not change: Core, its contracts and the registry, owned by epic-sql-analysis-framework (~~owned by epic-postgresql-analysis~~, superseded by Decision Z7).

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 | `SELECT id FROM users WHERE id = @id` | One statement, exact byte span, parser `TSql160` / ScriptDom 180.154.0 for target 2022 | Story1 test |
| REQ-15 | `services.AddSqlSecureSqlServer()`; `DialectId("sqlserver", 2022, QUOTED_IDENTIFIER ON)`; `DialectId("sqlserver", 2005)` | Package resolved by the registry; `unsupported` for 2005 | Story1 test |
| REQ-02, REQ-14 | `SELECT id FROM users ORDER BY id OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY` with target 2008 (`TSql100`), then 2012 (`TSql110`) | `invalid` with `invalid_for_version` for 2008 (the TSql160 re-parse accepts); one statement for 2012 | Negative test |
| REQ-01 | `SELECT 1 DELETE FROM users` | Two statements in one batch | Story1 test |
| INV-3 | `SELECT "name" FROM users`, QI ON then a declared OFF | Identifier with ON; `unsupported` with OFF, parser not invoked | Story1 test |
| REQ-02, REQ-14 | `SELEC id FROM users` with target 2008 and with target 2022 | `invalid` with `syntax_error` both times (the newest parser also fails); no statements reported as success | Negative test |
| REQ-03 | Input one byte over a consumer-supplied byte limit; nesting over a supplied depth limit; deep nesting with no limits | Typed limit failure naming the limit; without limits, a full report or typed parse failure, never a crash | Negative test |
| REQ-04 | `SELECT 1\nGO\nSELECT 2` | Unsupported client syntax | Negative test |
| INV-4 | 100,000 parallel parses on one parser per target version | Zero divergence from sequential output | Concurrency test |

Verify: Run the Story1 test slice offline with networking disabled and confirm every row above passes.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-server-analysis/epic-sql-server-analysis.md, section Requirements
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section Decisions
- poc — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md, section Observations for the algorithm and driver
- verification — simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md

## Notes

- Decision: 2026-12-11 (QUOTED_IDENTIFIER part superseded by Decision Z6e, 2026-12-14). One parser per target version ~~and QUOTED_IDENTIFIER value~~, no locks (verify-r3 1a). `QUOTED_IDENTIFIER ON` is pinned; a declared OFF is `unsupported`.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported.
- Decision: 2026-12-11 (decision B, SQL Server 2008 and later). Supported targets are SQL Server 2008 (compatibility level 100) through 2022 (160). The adapter selects the ScriptDom parser for the declared target version: TSql100Parser for 2008/2008 R2, TSql110 2012, TSql120 2014, TSql130 2016, TSql140 2017, TSql150 2019, TSql160 2022. Syntax invalid for that version (for example OFFSET/FETCH on 2008, STRING_AGG before 2017) is a typed parse failure. ~~Allowlist entries carry a minimum version.~~ (superseded by Decision Z6c: no allowlist) Qualification covers at least the TSql100 and TSql160 parsers plus any engine builds the user provides.
- Extra check (high risk): run the concurrency row on the release build before merge.
- ~~Waits on epic-postgresql-analysis story 1 because: the shared Analyze entry point and report contract come from it; confirm it is merged first.~~ Superseded by Decision Z7 (2026-12-15): waits on epic-sql-analysis-framework story 1 (contracts, registry and `ISqlAnalyzer`); confirm it is merged first. Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: ["1.1"]` (framework story 1).
- Decision: 2026-12-15 (architect R&D, not user-stated, Decision Z7). On a parse failure the package re-parses with the newest supported ScriptDom parser to distinguish `invalid_for_version` from `syntax_error` (REQ-14); the re-parse never yields `Complete`.
