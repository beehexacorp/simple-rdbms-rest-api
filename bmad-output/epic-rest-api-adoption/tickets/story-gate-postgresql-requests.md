---
id: 1
type: story
title: "PostgreSQL SQL query requests run only after strict analysis"
parent: "epic-rest-api-adoption"
covers: ["REQ-01", "REQ-02", "REQ-03", "REQ-04", "REQ-05", "REQ-06", "REQ-07", "REQ-08", "REQ-09", "REQ-10"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3"]
context: ["simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md"]
after: []
refined: true
hitl: false
risk: high
---

# PostgreSQL SQL query requests run only after strict analysis

## Description

PostgreSQL SQL query requests run only when the strict CRUD profile returns `allow_candidate` for the decoded text sent to the driver. Every connection without a qualified adapter fails closed.

## Requirements

- **REQ-01 — Analyze before execute:** WHEN a PostgreSQL SQL query request arrives, the REST API shall analyze the decoded command text with the PostgreSQL profile.
- **REQ-02 — Binding evidence:** WHEN the request carries parameters, the REST API shall supply binding evidence listing the parameter dictionary names.
- **REQ-03 — Dapper literal tokens:** IF the command text contains a Dapper `{=` token, THEN the REST API shall reject the request without execution.
- **REQ-04 — Allow only:** WHEN the profile returns `allow_candidate`, the REST API shall return the existing response shape with the query rows.
- **REQ-05 — Reject:** IF the profile returns `reject`, THEN the REST API shall return HTTP 400 ProblemDetails with decision `reject` and `SQLS_*` codes.
- **REQ-05 — Indeterminate:** IF the profile returns `indeterminate`, THEN the REST API shall return HTTP 400 ProblemDetails with decision `indeterminate`.
- **REQ-06 — Analyzer failure:** IF analysis fails or is cancelled, THEN the REST API shall return the rejection response without execution.
- **REQ-07 — Unqualified dialect:** IF a MySQL, Oracle, SQL Server or SAP SQL Anywhere connection lacks the owner allow flag, THEN the REST API shall reject requests.
- **REQ-09 — Owner allow flag:** WHILE the per-connection allow flag is enabled, the REST API shall execute unanalyzed SQL and log a warning.
- **REQ-10 — Retire regex check:** WHEN a PostgreSQL request is gated, the REST API shall skip the regex `SqlInjectionHelper` check.
- **REQ-08 — Audit record:** WHEN the REST API decides a request, the API log shall record connection id, dialect, decision and reason codes.

## Invariants & Boundaries

- Binding invariants: `INV-1` (exact text), `INV-2` (strict decision), `INV-3` (no values in logs)
- Must not change: the success response shape of `POST /api/sql/{connectionId}/query`; every EntityController endpoint.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01, REQ-02, REQ-04 | `SELECT id FROM t WHERE id = @id LIMIT 10` with `{"id": 1}` | Existing rows response | API test with a mocked PostgreSQL driver |
| REQ-01, REQ-03 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): the parameterized SELECT returns rows and the `{=id}` request leaves nothing in the server statement log on a PostgreSQL database; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. | Rows; HTTP 400; no logged statement | Real-DB test (opt-in) |
| REQ-03 | `SELECT id FROM t WHERE id = {=id}` | Rejection response; no statement reaches the driver | Negative test + driver spy |
| REQ-05 | Two statements; inline literal; `DELETE` without WHERE | Rejection response with matching reason codes | Negative test |
| REQ-05 | Function outside the allowlist | Rejection response; decision `indeterminate` | Negative test |
| REQ-06 | Analyzer typed failure, or cancellation (and a limit failure only if the REST API configures limits) | Rejection response; no execution | Negative test |
| REQ-05 | Any rejection | HTTP 400 `application/problem+json` with `decision`, `reasons` and `ranges` | Contract test |
| REQ-07 | MySQL or Oracle connection id, flag off | HTTP 400; no connection opened | Negative test |
| REQ-09 | MySQL connection id, flag on | Rows returned; warning log line | API test with a mocked MySQL driver |
| REQ-10 | PostgreSQL query the regex used to block but the profile allows | Rows returned | Regression test |
| REQ-08, INV-3 | Any rejected request with parameter `"secret-value"` | Log has decision and codes; `secret-value` absent from log and response | Log assertion |

Verify: With a mocked PostgreSQL driver, the parameterized SELECT returns rows and the `{=id}` request returns HTTP 400 ProblemDetails while the driver spy records no command; the designated real-DB test confirms the server statement log on a DevOps-provided database when the user designates it (Decision O2).

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-rest-api-adoption/epic-rest-api-adoption.md, section Requirements
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section REST API Adoption boundary
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md, section binding evidence

## Notes

- Waits on: the qualified adapter epic named in the epic Notes; verify it is merged before starting (cross-epic `after` is not declarable on a standalone board).

- Assumption: Binding evidence from the dictionary is reported `unverified` unless the host integration qualifies as trusted per the contract; the strict profile then decides.
- Extra check (high risk): replay the PostgreSQL CRUD oracle cases through the HTTP endpoint and confirm zero executed `reject` or `indeterminate` cases.
