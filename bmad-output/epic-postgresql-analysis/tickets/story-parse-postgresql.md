---
id: 1
type: story
title: "Parse PostgreSQL SQL offline"
parent: "epic-postgresql-analysis"
covers: ["REQ-01", "REQ-02", "REQ-07"]
invariants: ["INV-1", "INV-3", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/bmad-output/architecture-v1.md", "simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md"]
after: []
refined: true
hitl: false
risk: high
---

# Parse PostgreSQL SQL offline

## Description

Deliver the shared Core request/report contract with optional consumer-supplied limits, then the PostgreSQL adapter's Analyze entry point reporting exact roots and typed parse failures. SQL Server and SAP adapters reuse this Core.

## Requirements

- **REQ-01 — Parser report.** WHEN SQL matches the qualified PostgreSQL grammar, the adapter shall report every parsed root and supported nested block.
- **REQ-02 — Incomplete input.** IF parsing, grammar coverage or required settings are incomplete, THEN the analyzer shall report the typed failure.
- **REQ-07 — Optional limits.** IF input exceeds a consumer-supplied byte, AST-depth or node-count limit, THEN the analyzer shall report `budget_exceeded`.
- **No limits.** WHEN the caller supplies no limits, the analyzer shall analyze the whole input.
- **Extreme input.** IF libpg_query fails on extreme input, such as a stack-depth error, THEN the adapter shall report a typed parse failure.
- **Npgquery error.** IF Npgquery returns a non-empty `Error` result, THEN the adapter shall report status `invalid` with a parse diagnostic.
- **Pre-checks.** IF input has invalid UTF-8 or an embedded NUL, THEN the adapter shall report `invalid` without invoking the parser.
- **Unknown settings.** IF settings are unknown, THEN the adapter shall report `unsupported` without invoking the parser.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-3` (parser error is failure), `INV-4` (stateless singleton)
- Must not change: the shared Core contract has no PostgreSQL type dependency.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 | Every syntax-oracle case | Grammar status, root kind, byte range and `$n` parameter byte ranges match | Story1 test slice |
| INV-3 | Input where Npgquery returns `Error` without throwing | `invalid`, never `ok` | Unit test |
| REQ-02 | Unknown settings or provider template | `unsupported`, backend not invoked | Unit test |
| REQ-02 | Invalid UTF-8 or embedded NUL | `invalid`, backend not invoked | Unit test |
| REQ-07 | Bytes, depth or node count over a consumer-supplied limit; no limits on deeply nested input; cancellation before native call | `budget_exceeded` naming the limit; whole input analyzed iteratively or typed parse failure, no crash; `cancelled` | Unit test |
| INV-4 | Same singleton parser on parallel threads | Identical reports to serial run | Concurrency test |
| INV-1 | Build and run | Core builds alone; tests run with no database fixture | Isolated build |

Verify: Run the Story1 slice of the standalone PostgreSQL test project; all oracle cases and failure cases pass with no database.

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-postgresql-analysis/epic-postgresql-analysis.md, section Requirements
- profile — simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, Verification [403]

## Notes

- High-risk extra check: run 200,000 parses and confirm RSS plateaus (no native leak).
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported.
