---
type: epic
title: REST API SQL requests run only after strict analysis
okrs: []
invariants: ["INV-1", "INV-2", "INV-3"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md
companions:
  - simple-rdbms-rest-api/dialect-parser/api-contract.md
  - simple-rdbms-rest-api/dialect-parser/crud-security-profile.md
after: []
refined: true
risk: high
---

# REST API SQL requests run only after strict analysis

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

## Description

The REST API SQL query endpoint `POST /api/sql/{connectionId}/query` passes caller SQL and a parameter dictionary straight to Dapper after a regex check. This epic makes the API analyze the exact final command text with the connection's dialect profile and execute only an `allow_candidate` decision (PRD-08). Unsafe endpoints were disabled and restored on 2026-12-10 (commits 9a7434a, 7251f30); this epic is the enforcement that makes restoring them safe.

## Outcome

An API owner gets SQL query requests executed only when the strict CRUD profile returns `allow_candidate` for the exact text the driver receives.

## Invariants

- **INV-1 — Exact text.** The REST API shall analyze the same command text bytes that it passes to the database driver.
- **INV-2 — Strict decision.** IF the profile decision is not `allow_candidate`, THEN the REST API shall withhold execution.
- **INV-3 — No values in logs.** The REST API shall exclude parameter values from analysis logs and rejection responses.

## Requirements

- **REQ-01 — Analyze before execute.** WHEN a SQL query request arrives, the REST API shall analyze the final command text with the connection's dialect profile.
- **REQ-02 — Binding evidence.** WHEN the request carries parameters, the REST API shall supply binding evidence built from the actual parameter dictionary names.
- **REQ-03 — Dapper literal tokens.** IF the command text contains a Dapper `{=` token, THEN the REST API shall reject the request without execution.
- **REQ-04 — Allow only.** WHEN the profile returns `allow_candidate`, the REST API shall execute the request and return the existing response shape.
- **REQ-05 — Reject and indeterminate.** IF the profile returns `reject` or `indeterminate`, THEN the REST API shall return HTTP 400 ProblemDetails with decision, reason codes and ranges.
- **REQ-06 — Analyzer failure.** IF analysis fails or is cancelled, THEN the REST API shall return the rejection response without execution.
- **REQ-07 — Unqualified dialect.** IF the connection's dialect has no qualified adapter and no owner allow flag, THEN the REST API shall reject the request.
- **REQ-09 — Owner allow flag.** WHILE the API Owner enables the per-connection allow flag, the REST API shall execute unanalyzed SQL and log a warning.
- **REQ-10 — Retire regex check.** WHEN the analyzer gate is active for a dialect, the REST API shall skip the regex `SqlInjectionHelper` check for that dialect.
- **REQ-08 — Audit record.** WHEN the REST API decides a SQL query request, the API log shall record connection id, dialect, decision and reason codes.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | PostgreSQL SQL query requests are analyzed and gated end to end; other dialects fail closed | REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, REQ-07, REQ-08, REQ-09, REQ-10 | INV-1, INV-2, INV-3 | none |
| **S2** | SQL Server SQL query requests use the qualified SQL Server adapter through the same gate | REQ-01, REQ-02, REQ-04, REQ-05, REQ-07, REQ-10 | INV-1, INV-2, INV-3 | none |

## Done when

- PostgreSQL and SQL Server requests with an `allow_candidate` decision return the existing response shape (INV-1, INV-2).
- Regression tests show `{=` tokens, multiple statements, inline values and indeterminate results are never executed (INV-2).
- MySQL, Oracle and SAP SQL Anywhere connections reject SQL query requests unless the owner allow flag is set, which logs a warning (REQ-07, REQ-09).
- API logs and rejection responses contain no parameter values (INV-3).

## Boundaries

- Non-goal: analyzer, parser or profile changes; they belong to the analyzer epics.
- Non-goal: a service latency target; the research keeps it open until a representative REST load exists.
- Non-goal: all EntityController endpoints, including `POST /api/entity/{connectionId}/query` (`BuildQuery`), treated as trusted code.
- Touch point: PostgreSQL adapter and evaluator public API; owner: epic-postgresql-analysis.
- Touch point: SQL Server adapter qualification; owner: epic-sql-server-analysis.
- Touch point: SAP SQL Anywhere adapter qualification; owner: epic-sql-anywhere-analysis.

## References

- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-08
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section REST API Adoption boundary
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section Recommendations
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md, claims 3a, 3b, 4a-4c
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md

## Notes

- Decision: 2026-12-11 Keep strict CRUD profile; inline literals rejected. HexaSync templates are reference input only; no template change required in this phase.
- Decision: 2026-12-11 Functions outside the versioned per-dialect allowlist are indeterminate, which this API rejects (PRD-07).
- Decision: 2026-12-11 Parsers are singletons without locks with per-request storage.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported. Whether the REST API passes limits is its own consumer choice; no value is set here. If it configures limits, a limit failure is an analyzer failure under REQ-06.
- Decision: 2026-12-11 (decision B, SQL Server 2008 and later). Supported targets are SQL Server 2008 (compatibility level 100) through 2022 (160). The adapter selects the ScriptDom parser for the declared target version: TSql100Parser for 2008/2008 R2, TSql110 2012, TSql120 2014, TSql130 2016, TSql140 2017, TSql150 2019, TSql160 2022. Syntax invalid for that version (for example OFFSET/FETCH on 2008, STRING_AGG before 2017) is a typed parse failure. Allowlist entries carry a minimum version. Qualification covers at least the TSql100 and TSql160 parsers plus any engine builds the user provides. The REST API passes the connection's declared SQL Server version in the session profile.
- Decision: 2026-12-11 A parser error result is a typed parse failure, never success.
- Decision: 2026-12-11 Measured analyzer baselines (PostgreSQL p95 640us; SQL Server 116us-3.0ms) are informational, not a service p95.
- Decision: 2026-12-11 Dapper `{=name}` replacement is reachable through the dictionary parameters, so `{=` tokens are rejected (verify-r3 3b).
- Decision: 2026-12-11 Dapper `in @list` expansion is unreachable because JSON arrays become strings; any future array parameter must be re-analyzed (verify-r3 3a).
- Decision: 2026-12-11 SqlClient sends the whole text as one `sp_executesql` call or batch, so the analyzer single-root rule is the only multi-statement block (verify-r3 4a-4c).
- Decision: 2026-12-11 Rejection response is HTTP 400 with an RFC 9457 ProblemDetails body carrying decision (`reject` or `indeterminate`), `SQLS_*` reason codes and source ranges, never parameter values.
- Decision: 2026-12-11 Unqualified dialects (MySQL, Oracle, SAP until qualified) are rejected by default; an API-Owner per-connection flag may temporarily allow unanalyzed SQL, logging a warning per execution.
- Decision: 2026-12-11 Only `POST /api/sql/{connectionId}/query` is gated; EntityController and `BuildQuery` are trusted code.
- Parked: Gating EntityController `POST /api/entity/{connectionId}/query` generated SQL; later epic.
- Decision: 2026-12-11 The regex `SqlInjectionHelper` check is removed per dialect when that dialect's gate is active: story 1 for PostgreSQL, story 2 for SQL Server (Sofia's call: each story owns its dialect's switch-over).
- Note: Entry points read 2026-12-11: `simple-rdbms-rest-api/src/SimpleRDBMSRestfulAPI/Controllers/SqlController.cs` (`GetData`), `Controllers/EntityController.cs` (`GetData`), `Helpers/RDBMS/BaseDataHelper.cs` (`GetData`, `ConvertJsonElement`), `Constants/DbType.cs`. Both controllers URL-decode the text before execution, so the decoded text is the final command text.
- Waits on epic-postgresql-analysis story 4 (Qualify the PostgreSQL adapter) because: story 1 needs a qualified PostgreSQL adapter and evaluator. Standalone boards cannot declare cross-epic `after`; verify before starting.
- Waits on epic-sql-server-analysis qualify story because: story 2 needs a qualified SQL Server adapter. Verify before starting.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL or parsed facts against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. A claim that still needs a real database is listed in the [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never blocks a story. See the [spine testing policy](../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: Deferred and ignored (user decision 2026-12-14); not scheduled, kept for reference.
- Decision: 2026-12-14 (user, Decision Z1): not deferred. SQL Analysis is a separate plan for the legacy SQL endpoints (SQL text to AST so security rules can inspect it), outside the data gateway plan; supersedes the deferral line above.
