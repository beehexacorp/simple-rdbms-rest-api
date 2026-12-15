---
id: 1
type: story
title: "PostgreSQL SQL query requests run only after strict analysis"
parent: "epic-rest-api-adoption"
covers: ["REQ-01", "REQ-02", "REQ-03", "REQ-04", "REQ-05", "REQ-06", "REQ-07", "REQ-08", "REQ-09", "REQ-10", "REQ-14", "REQ-15"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3"]
context: ["simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/bmad-output/architecture-v1.md", "simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md"]
after: [3, "2.4", "1.1", "1.2"]
refined: true
hitl: false
risk: high
---

# PostgreSQL SQL query requests run only after strict analysis

## Description

PostgreSQL SQL query requests run only when CRUD profile v2 returns `allow_candidate` for every statement of the rewritten positional text from story 3, which is the text the driver receives. Every connection without a qualified adapter fails closed.

## Requirements

- **REQ-15 — Registry resolution:** WHEN a SQL query request arrives, the REST API shall resolve the connection's `DialectId` through `IDialectRegistry` before analysis.
- IF the registry returns `unsupported` for the declared version or settings, THEN the REST API shall reject the request without execution.
- **REQ-01 — Analyze before execute:** WHEN a PostgreSQL SQL query request arrives, the REST API shall analyze story 3's rewritten text with the PostgreSQL profile.
- **REQ-02 — Binding evidence:** WHEN the request carries parameters, the REST API shall supply positional binding evidence per statement built from the parameter dictionary.
- **REQ-03 — Dapper literal tokens:** IF the command text contains a Dapper `{=` token, THEN the REST API shall reject the request without execution.
- **REQ-04 — Allow only:** WHEN the profile returns `allow_candidate`, the REST API shall return the existing response shape with the query rows.
- **REQ-05 — Reject:** IF the profile returns `reject`, THEN the REST API shall return HTTP 400 ProblemDetails with decision `reject` and `SQLS_*` codes.
- **REQ-05 — Indeterminate:** IF the profile returns `indeterminate`, THEN the REST API shall return HTTP 400 ProblemDetails with decision `indeterminate`.
- **REQ-14 — Per-statement reasons:** WHEN the REST API rejects a request, the ProblemDetails body shall list each statement's ID, decision and reason codes.
- IF any statement of a batch is not `allow_candidate`, THEN the REST API shall execute no statement of that batch.
- **REQ-06 — Analyzer failure:** IF analysis fails or is cancelled, THEN the REST API shall return the rejection response without execution.
- **REQ-07 — Unqualified dialect:** IF a MySQL, Oracle, SQL Server or SAP SQL Anywhere connection lacks the owner allow flag, THEN the REST API shall reject requests.
- The REST API shall register only the dialect packages it ships and treat a family with no registered package as unqualified.
- **REQ-09 — Owner allow flag:** WHILE the per-connection allow flag is enabled, the REST API shall execute unanalyzed SQL and log a warning.
- **REQ-10 — Retire regex check:** WHEN a PostgreSQL request is gated, the REST API shall skip the regex `SqlInjectionHelper` check.
- **REQ-08 — Audit record:** WHEN the REST API decides a request, the API log shall record connection id, dialect, decision and reason codes.

## Invariants & Boundaries

- Binding invariants: `INV-1` (exact text), `INV-2` (strict decision), `INV-3` (no values in logs)
- Must not change: the success response shape of `POST /api/sql/{connectionId}/query`; every EntityController endpoint; story 3's rewrite and execution path.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01, REQ-02, REQ-04 | `SELECT id FROM t WHERE id = @id LIMIT 10` with `{"id": 1}` | Analyzed and executed text `SELECT id FROM t WHERE id = $1 LIMIT 10` (`LIMIT 10` is a role-allowed literal); existing rows response | API test with a mocked PostgreSQL driver |
| REQ-04 | Batch `UPDATE t SET title = @title WHERE id = @id; SELECT id, title FROM t WHERE id = @id` | Both statements `allow_candidate`; both execute in order; rows returned | API test + driver spy |
| REQ-01, REQ-03 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): the parameterized SELECT returns rows and the `{=id}` request leaves nothing in the server statement log on a PostgreSQL database; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. | Rows; HTTP 400; no logged statement | Real-DB test (opt-in) |
| REQ-03 | `SELECT id FROM t WHERE id = {=id}` | Rejection response; no statement reaches the driver | Negative test + driver spy |
| REQ-14 | Batch `SELECT id FROM t WHERE id = @id; DELETE FROM t` | HTTP 400; statement 2 `SQLS_UNRESTRICTED_WRITE`; statement 1 listed as `allow_candidate`; driver spy records no command | Negative test + driver spy |
| REQ-05 | `WHERE title = 'x'`; `DELETE FROM t` without WHERE | Rejection with `SQLS_INLINE_VALUE`; with `SQLS_UNRESTRICTED_WRITE` | Negative test |
| REQ-05 | `SELECT app.recalculate(@id)` (user function) | Executes; the function call is a fact (Decision Z6c) | API test |
| REQ-05 | `SELECT set_config('search_path', @p, false)` | Rejection with `SQLS_PROHIBITED_EFFECT` among its reasons | Negative test |
| REQ-05 | `INSERT ... ON CONFLICT DO NOTHING` (unmapped variant) | Rejection response; decision `indeterminate` | Negative test |
| REQ-06 | Analyzer typed failure, `:name` syntax error, or cancellation (and a limit failure only if the REST API configures limits) | Rejection response; no execution | Negative test |
| REQ-05, REQ-14 | Any rejection | HTTP 400 `application/problem+json` with `decision`, `reasons`, `ranges` (original spans) and `statementDecisions` | Contract test |
| REQ-15 | PostgreSQL connection declaring version 18.6; a connection declaring no version | Package resolved through `IDialectRegistry`; HTTP 400 with `unsupported`, no connection opened | API test with a registry spy |
| REQ-07 | MySQL or Oracle connection id, flag off | HTTP 400; no connection opened | Negative test |
| REQ-09 | MySQL connection id, flag on | Rows returned; warning log line | API test with a mocked MySQL driver |
| REQ-10 | PostgreSQL query the regex used to block but the profile allows | Rows returned | Regression test |
| REQ-08, INV-3 | Any rejected request with parameter `"secret-value"` | Log has decision and codes; `secret-value` absent from log and response | Log assertion |

Verify: With a mocked PostgreSQL driver, the parameterized SELECT and the CRUD batch return rows, while the `{=id}` request and the batch ending in `DELETE FROM t` return HTTP 400 ProblemDetails and the driver spy records no command; the designated real-DB test confirms the server statement log on a DevOps-provided database when the user designates it (Decision O2).

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-rest-api-adoption/epic-rest-api-adoption.md, section Requirements
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section REST API Adoption boundary
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md, sections binding evidence and `ProfileResult.statementDecisions`
- policy — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md, section Batches (Z6g)

## Notes

- ~~Waits on: the qualified adapter epic named in the epic Notes; verify it is merged before starting (cross-epic `after` is not declarable on a standalone board).~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [3, "2.4", "1.1", "1.2"]` (PostgreSQL qualification and framework stories 1 and 2).
- Assumption: (superseded by Decision Z6j, 2026-12-14) ~~Binding evidence from the dictionary is reported `unverified` unless the host integration qualifies as trusted per the contract; the strict profile then decides.~~ The request's parameter dictionary is the authoritative binding inventory; story 3 builds per-statement positional evidence from it.
- Decision: 2026-12-14 (user, Decision Z6g). The former "two statements" rejection test is replaced by a passing CRUD batch and a batch with one failing statement; the former "function outside the allowlist → indeterminate" test is replaced by a user-function allow and a `set_config` reject (Decision Z6c).
- Extra check (high risk): replay the PostgreSQL CRUD oracle cases through the HTTP endpoint and confirm zero executed `reject` or `indeterminate` cases.
- Decision: 2026-12-15 (user, Decision Z7). The gate resolves the PostgreSQL package through Core's `IDialectRegistry` by `DialectId` (REQ-15) and analyzes through `ISqlAnalyzer`; a family without a registered package is unqualified. Waits on epic-sql-analysis-framework stories 1 and 2 as well as the qualified PostgreSQL package.
