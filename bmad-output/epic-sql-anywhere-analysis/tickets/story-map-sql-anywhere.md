---
id: 2
type: "story"
title: "Map SQL Anywhere facts and CRUD profile"
parent: "epic-sql-anywhere-analysis"
covers: ["REQ-04", "REQ-05", "REQ-06", "REQ-07"]
invariants: ["INV-1", "INV-2", "INV-4"]
context: ["simple-rdbms-rest-api/dialect-parser/sql-anywhere-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/sql-anywhere-semantic-gates-v1.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md"]
after: [1]
refined: true
hitl: false
risk: "high"
---

# Map SQL Anywhere facts and CRUD profile

## Description

Map parser output into the shared Core report, classify functions through a SQL Anywhere 17 allowlist and evaluate it with the shared strict CRUD evaluator.

## Requirements

- **REQ-04 — Coverage and facts:** WHEN analysis completes, the adapter shall report scope, effects, predicates, markers, pagination and coverage gaps in the shared report.
- **REQ-05 — Function allowlist:** WHEN a call names a SQL Anywhere 17 built-in, the adapter shall classify it through the versioned non-writing function allowlist.
- **REQ-06 — Unknown function:** IF a called function is absent from the allowlist, THEN the adapter shall report unknown effect coverage.
- **REQ-07 — Shared policy:** WHEN the shared Core evaluator reads the report, it shall apply strict CRUD reject and indeterminate precedence with stable reason codes.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (withhold unresolved authorization), `INV-4` (request isolation)
- Must not change: shared Core contract and evaluator from epic-postgresql-analysis stories 1 and 3.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 | Four CRUD actions with fixture context | Exact regions, effects, ordered markers, pagination | Public gates `Story=2` |
| REQ-05 | Allowlisted built-in, e.g. UPPER | Non-writing effect; entry cites SAP 17 source | Golden test |
| REQ-06 | Unknown or known writing function | Unknown effect coverage; indeterminate or reject | Golden test |
| REQ-07 | Inline literal, unfiltered write, missing binding | Reject or indeterminate with shared reason codes | Public gates |

Verify: `dotnet test tests/Beehexa.SqlSecure.SqlAnywhere.Tests --filter Story=2` passes all public acceptance gates.

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md, section Requirements
- gates — simple-rdbms-rest-api/dialect-parser/sql-anywhere-semantic-gates-v1.md
- prerequisite — simple-rdbms-rest-api/bmad-output/epic-postgresql-analysis/tickets/story-parse-postgresql.md, story-evaluate-crud-profile.md

## Notes

- Decision: 2026-12-14 (Decision N1). SQL Anywhere is in the plan; this offline story proceeds from the SAP SQL Anywhere 17 SQL reference and needs no engine.
- High risk: a wrong allowlist entry hides a write effect. Extra check: review each allowlist entry against its cited SAP 17 page.
- Waits on epic-postgresql-analysis stories 1 and 3 because: shared report contract and strict evaluator.
