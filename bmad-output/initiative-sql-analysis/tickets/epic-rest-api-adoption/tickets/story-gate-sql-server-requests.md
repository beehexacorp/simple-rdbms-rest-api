---
id: 2
type: story
title: "SQL Server SQL query requests run only after strict analysis"
parent: "epic-rest-api-adoption"
covers: ["REQ-01", "REQ-02", "REQ-04", "REQ-05", "REQ-07", "REQ-10", "REQ-14", "REQ-15"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3"]
context: ["simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md"]
after: [1, "8.4", "1.1", "1.2"]
refined: true
hitl: false
risk: high
---

# SQL Server SQL query requests run only after strict analysis

## Description

SQL Server SQL query requests pass through the gate from story 1 using the qualified SQL Server package, resolved through `IDialectRegistry` by the connection's declared version (Decision Z7). SqlClient sends the whole text unchanged and `@name` is a native parameter, so the gate analyzes the request text as is and executes the batch only when every statement passes (Decision Z6g).

## Requirements

- **REQ-15 — Registry resolution:** WHEN a SQL Server request arrives, the REST API shall resolve `DialectId("sqlserver", declared version, settings)` through `IDialectRegistry` before analysis.
- **REQ-01 — Analyze before execute:** WHEN a SQL Server SQL query request arrives, the REST API shall analyze the decoded command text with the SQL Server profile.
- **REQ-02 — Binding evidence:** WHEN the request carries parameters, the REST API shall supply name-based binding evidence from the parameter dictionary.
- **REQ-04 — Allow only:** WHEN the profile returns `allow_candidate`, the REST API shall return the existing response shape with the query rows.
- **REQ-05 — Reject and indeterminate:** IF the SQL Server profile returns `reject` or `indeterminate`, THEN the REST API shall return HTTP 400 ProblemDetails with the decision.
- **REQ-14 — Per-statement reasons:** WHEN the REST API rejects a SQL Server request, the ProblemDetails body shall list each statement's ID, decision and reason codes.
- **REQ-07 — Qualified dialect:** WHEN the SQL Server adapter is qualified, the REST API shall stop rejecting SQL Server connections as unqualified.
- **REQ-10 — Retire regex check:** WHEN a SQL Server request is gated, the REST API shall skip the regex `SqlInjectionHelper` check.
- WHEN the REST API analyzes a SQL Server request, the REST API shall declare the connection's `QUOTED_IDENTIFIER` setting in the session profile.

## Invariants & Boundaries

- Binding invariants: `INV-1` (exact text), `INV-2` (strict decision), `INV-3` (no values in logs)
- Must not change: PostgreSQL gate behavior from stories 1 and 3; MySQL, Oracle and SAP SQL Anywhere stay rejected.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-15 | SQL Server connection declaring 2019 | Registry spy shows `DialectId("sqlserver", 2019, QUOTED_IDENTIFIER ON)` resolved to the SQL Server package; no rewriter called | API test with a registry spy |
| REQ-01, REQ-02, REQ-04 | `SELECT TOP 10 id FROM t WHERE id = @id` with `{"id": 1}` | Existing rows response (`TOP 10` is a role-allowed literal) | API test with a mocked SQL Server driver |
| REQ-04 | `INSERT INTO dbo.tasks (title) VALUES (@title); SELECT SCOPE_IDENTITY()` | Both statements `allow_candidate`; rows returned | API test + driver spy |
| REQ-04 | `SET NOCOUNT ON; UPDATE dbo.tasks SET title = @t WHERE id = @id` | Executes (Decision Z6h) | API test |
| REQ-01, REQ-05 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): the parameterized SELECT returns rows and `SELECT 1; DELETE FROM t` is rejected with the row count unchanged on a SQL Server database; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. | Rows; rejection; row count unchanged | Real-DB test (opt-in) |
| REQ-05, REQ-14 | `SELECT 1; DELETE FROM t` | Rejection: statement 1 `SQLS_INLINE_VALUE` (projection literal), statement 2 `SQLS_UNRESTRICTED_WRITE`; table unchanged | Negative test |
| REQ-05 | `EXEC sp_executesql N'...'`; inline literal `WHERE name = 'x'`; `SET ANSI_NULLS OFF` | Rejection with `SQLS_NONCRUD_ACTION`; `SQLS_INLINE_VALUE`; `SQLS_NONCRUD_ACTION` | Negative test |
| REQ-07 | MySQL connection id after this story, flag off | HTTP 400 unchanged | Regression test |
| REQ-10 | SQL Server query the regex used to block but the profile allows | Rows returned | Regression test |

Verify: With a mocked SQL Server driver, the parameterized SELECT and the `INSERT ...; SELECT SCOPE_IDENTITY()` batch return rows, while `SELECT 1; DELETE FROM t` returns the rejection response naming both failing statements and the driver spy records no command; the designated real-DB test confirms the same on a DevOps-provided database when the user designates it (Decision O2).

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-rest-api-adoption/epic-rest-api-adoption.md, section Requirements
- policy — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md, sections Batches (Z6g), Session settings (Z6e)
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md, claims 4a-4c

## Notes

- ~~Waits on: the qualified adapter epic named in the epic Notes; verify it is merged before starting (cross-epic `after` is not declarable on a standalone board).~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [1, "8.4", "1.1", "1.2"]` (SQL Server qualification and framework stories 1 and 2).

- Decision: 2026-12-11 (decision B, SQL Server 2008 and later). Supported targets are SQL Server 2008 (compatibility level 100) through 2022 (160). The adapter selects the ScriptDom parser for the declared target version: TSql100Parser for 2008/2008 R2, TSql110 2012, TSql120 2014, TSql130 2016, TSql140 2017, TSql150 2019, TSql160 2022. Syntax invalid for that version (for example OFFSET/FETCH on 2008, STRING_AGG before 2017) is a typed parse failure. ~~Allowlist entries carry a minimum version.~~ (superseded by Decision Z6c: no allowlist) Qualification covers at least the TSql100 and TSql160 parsers plus any engine builds the user provides. The gate passes the connection's declared target version in the session profile.
- Decision: 2026-12-14 (user, Decision Z6e) closes the former open question "Which QUOTED_IDENTIFIER session setting must the profile match per connection?": `QUOTED_IDENTIFIER ON` is pinned and is an installation and connection requirement; a connection that uses OFF is `unsupported`.
- Decision: 2026-12-14 (user, Decision Z6g). `SELECT 1; DELETE FROM t` still rejects, now for the `SELECT 1` projection literal and the unrestricted write, not for having two statements.
- Extra check (high risk): confirm each SQL Server connection's session uses `QUOTED_IDENTIFIER ON` before enabling the gate for it.
- Decision: 2026-12-15 (user, Decision Z7). The SQL Server package is registered by the REST API and resolved through `IDialectRegistry` (REQ-15); SQL Server needs no rewriter, so `GetRewriter` returns none and the request text is analyzed as is.
