---
id: 2
type: story
title: "SQL Server SQL query requests run only after strict analysis"
parent: "epic-rest-api-adoption"
covers: ["REQ-01", "REQ-02", "REQ-04", "REQ-05", "REQ-07", "REQ-10"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3"]
context: ["simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md"]
after: [1]
refined: true
hitl: false
risk: high
---

# SQL Server SQL query requests run only after strict analysis

## Description

SQL Server SQL query requests pass through the gate from story 1 using the qualified SQL Server adapter. SqlClient never splits a batch, so the analyzer single-root rule is the only multi-statement block.

## Requirements

- **REQ-01 — Analyze before execute:** WHEN a SQL Server SQL query request arrives, the REST API shall analyze the decoded command text with the SQL Server profile.
- **REQ-02 — Binding evidence:** WHEN the request carries parameters, the REST API shall supply name-based binding evidence from the parameter dictionary.
- **REQ-04 — Allow only:** WHEN the profile returns `allow_candidate`, the REST API shall return the existing response shape with the query rows.
- **REQ-05 — Reject and indeterminate:** IF the SQL Server profile returns `reject` or `indeterminate`, THEN the REST API shall return HTTP 400 ProblemDetails with the decision.
- **REQ-07 — Qualified dialect:** WHEN the SQL Server adapter is qualified, the REST API shall stop rejecting SQL Server connections as unqualified.
- **REQ-10 — Retire regex check:** WHEN a SQL Server request is gated, the REST API shall skip the regex `SqlInjectionHelper` check.

## Invariants & Boundaries

- Binding invariants: `INV-1` (exact text), `INV-2` (strict decision), `INV-3` (no values in logs)
- Must not change: PostgreSQL gate behavior from story 1; MySQL, Oracle and SAP SQL Anywhere stay rejected.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01, REQ-02, REQ-04 | `SELECT TOP 10 id FROM t WHERE id = @id` with `{"id": 1}` | Existing rows response | API test with a mocked SQL Server driver |
| REQ-01, REQ-05 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): the parameterized SELECT returns rows and `SELECT 1; DELETE FROM t` is rejected with the row count unchanged on a SQL Server database; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. | Rows; rejection; row count unchanged | Real-DB test (opt-in) |
| REQ-05 | `SELECT 1; DELETE FROM t` | Rejection response; table unchanged | Negative test |
| REQ-05 | `EXEC sp_executesql N'...'`; inline literal; `SET` statement | Rejection response with reason codes | Negative test |
| REQ-07 | MySQL connection id after this story, flag off | HTTP 400 unchanged | Regression test |
| REQ-10 | SQL Server query the regex used to block but the profile allows | Rows returned | Regression test |

Verify: With a mocked SQL Server driver, the parameterized SELECT returns rows and `SELECT 1; DELETE FROM t` returns the rejection response while the driver spy records no command; the designated real-DB test confirms the same on a DevOps-provided database when the user designates it (Decision O2).

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-rest-api-adoption/epic-rest-api-adoption.md, section Requirements
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md, claims 4a-4c

## Notes

- Waits on: the qualified adapter epic named in the epic Notes; verify it is merged before starting (cross-epic `after` is not declarable on a standalone board).

- Decision: 2026-12-11 (decision B, SQL Server 2008 and later). Supported targets are SQL Server 2008 (compatibility level 100) through 2022 (160). The adapter selects the ScriptDom parser for the declared target version: TSql100Parser for 2008/2008 R2, TSql110 2012, TSql120 2014, TSql130 2016, TSql140 2017, TSql150 2019, TSql160 2022. Syntax invalid for that version (for example OFFSET/FETCH on 2008, STRING_AGG before 2017) is a typed parse failure. Allowlist entries carry a minimum version. Qualification covers at least the TSql100 and TSql160 parsers plus any engine builds the user provides. The gate passes the connection's declared target version in the session profile.
- Open question: Which QUOTED_IDENTIFIER session setting must the profile match per connection? Owner: operations.
- Extra check (high risk): confirm the analyzed QUOTED_IDENTIFIER setting equals the connection session setting before enabling SQL Server.
