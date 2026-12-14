---
id: 1
type: "story"
title: "Parse SQL Anywhere offline"
parent: "epic-sql-anywhere-analysis"
covers: ["REQ-01", "REQ-02", "REQ-03"]
invariants: ["INV-1", "INV-3", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/sql-anywhere-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/sql-anywhere-17-oracle.json", "simple-rdbms-rest-api/dialect-parser/frontend-algorithm.md"]
after: []
refined: true
hitl: false
risk: "high"
---

# Parse SQL Anywhere offline

## Description

Deliver the bounded scanner and recursive-descent/Pratt parser that turns direct ODBC command text into a private typed result, so story 2 can map facts.

## Requirements

- **REQ-01 — Offline front end:** WHEN text matches the profile, the parser shall consume to EOF and report roots, nested SELECT blocks, spans and ODBC marker order.
- **REQ-02 — Typed parse failure:** IF the lexer or parser reports an error, THEN the adapter shall return the typed invalid or unsupported status.
- **REQ-03 — Optional limits:** IF input exceeds a consumer-supplied byte, AST-depth or node-count limit, THEN the parser shall return the typed limit status.
- WHEN the caller supplies no limits, the parser shall analyze the whole input without recursion-based stack overflow.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-3` (no silent parse success), `INV-4` (request isolation)
- Must not change: the shared Core report contract.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 | FIRST, TOP 0, TOP START AT, nested subqueries | Correct row-limit nodes, block parentage, UTF-8 spans, marker ordinals | Oracle `Story=1` tests |
| REQ-01 | Markers inside comments or quoted names | No marker ordinal assigned | Oracle test |
| REQ-02 | Malformed, incomplete and out-of-profile input | Typed invalid or unsupported; never success | Negative test |
| REQ-03 | Input over a consumer-supplied byte, depth or node limit; deeply nested input with no limits | Typed limit status; without limits, a full report or typed failure, never a crash; no database | Negative test |
| INV-4 | Parallel calls on one parser instance | Identical results; no locks | Concurrency test |

Verify: `dotnet test tests/Beehexa.SqlSecure.SqlAnywhere.Tests --filter Story=1` passes all Story 1 oracle records.

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md, section Requirements
- profile — simple-rdbms-rest-api/dialect-parser/sql-anywhere-profile-v1.md

## Notes

- Decision: 2026-12-14 (Decision N1). SQL Anywhere is in the plan; this offline story proceeds from the SAP SQL Anywhere 17 SQL reference and needs no engine.
- High risk: a parser accepting an error as success would authorize unchecked SQL. Extra check: assert every oracle error record returns a non-success status.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported.
