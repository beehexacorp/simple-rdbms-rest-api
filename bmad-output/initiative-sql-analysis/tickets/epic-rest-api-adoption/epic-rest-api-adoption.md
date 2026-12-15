---
type: epic
title: REST API SQL requests run only after strict analysis
parent: initiative-sql-analysis
covers: ["PRD-08"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md
  - simple-rdbms-rest-api/dialect-parser/compiler-design.md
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

The REST API SQL query endpoint `POST /api/sql/{connectionId}/query` passes caller SQL and a parameter dictionary straight to Dapper after a regex check. This epic makes the API analyze exactly the text it executes with the connection's dialect profile, rewriting PostgreSQL `@name` to `$n` first, and execute only an `allow_candidate` decision for every statement (PRD-08, Decisions Z6g, Z6i). Since Decision Z7 (2026-12-15) the API resolves the connection's dialect package through Core's `IDialectRegistry` by `DialectId(family, version, settings)`, registers only the packages it ships, and calls the package's `IPlaceholderRewriter` when the package has one (PostgreSQL); it owns no rewriter and no dialect code. Unsafe endpoints were disabled and restored on 2026-12-10 (commits 9a7434a, 7251f30); this epic is the enforcement that makes restoring them safe.

## Outcome

An API owner gets SQL query requests executed only when CRUD profile v2 returns `allow_candidate` for every statement of the exact text the driver receives.

## Invariants

- **INV-1 — Exact text.** The REST API shall pass the driver exactly the analyzed text bytes, each analyzed statement once in order, and no other SQL.
- **INV-2 — Strict decision.** IF the profile decision is not `allow_candidate`, THEN the REST API shall withhold execution.
- **INV-3 — No values in logs.** The REST API shall exclude parameter values from analysis logs and rejection responses.

## Requirements

- **REQ-01 — Analyze before execute.** WHEN a SQL query request arrives, the REST API shall analyze the text it will execute with the connection's dialect profile.
- **REQ-02 — Binding evidence.** WHEN the request carries parameters, the REST API shall supply binding evidence built from the actual parameter dictionary names.
- **REQ-03 — Dapper literal tokens.** IF the command text contains a Dapper `{=` token, THEN the REST API shall reject the request without execution.
- **REQ-04 — Allow only.** WHEN the profile returns `allow_candidate`, the REST API shall execute the request and return the existing response shape.
- **REQ-05 — Reject and indeterminate.** IF the profile returns `reject` or `indeterminate`, THEN the REST API shall return HTTP 400 ProblemDetails with decision, reason codes and ranges.
- **REQ-14 — Per-statement reasons.** WHEN the REST API rejects a request, the ProblemDetails body shall list each statement's ID, decision and reason codes.
- **REQ-06 — Analyzer failure.** IF analysis fails or is cancelled, THEN the REST API shall return the rejection response without execution.
- **REQ-07 — Unqualified dialect.** IF the connection's dialect has no qualified adapter and no owner allow flag, THEN the REST API shall reject the request.
- **REQ-09 — Owner allow flag.** WHILE the API Owner enables the per-connection allow flag, the REST API shall execute unanalyzed SQL and log a warning.
- **REQ-10 — Retire regex check.** WHEN the analyzer gate is active for a dialect, the REST API shall skip the regex `SqlInjectionHelper` check for that dialect.
- **REQ-08 — Audit record.** WHEN the REST API decides a SQL query request, the API log shall record connection id, dialect, decision and reason codes.
- **REQ-11 — PostgreSQL placeholder rewrite.** WHEN a PostgreSQL request holds `@name` placeholders, the REST API shall obtain the `$n` text from the PostgreSQL package's `IPlaceholderRewriter`.
- **REQ-15 — Registry resolution.** WHEN a SQL query request arrives, the REST API shall resolve the connection's `DialectId` through `IDialectRegistry` before analysis.
- **REQ-12 — Unknown placeholder.** IF an `@name` has no dictionary entry, THEN the REST API shall reject the request with `SQLS_UNBOUND_PARAMETER` without execution.
- **REQ-13 — Exact execution.** WHEN a PostgreSQL request executes, the REST API shall send one `NpgsqlBatchCommand` per analyzed statement with positional parameters.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S3** [Execute the analyzed text](tickets/story-execute-postgresql-analyzed-text.md) | Calls the PostgreSQL package's `IPlaceholderRewriter` (`@name` → `$n`), checks the boundary rule and executes byte-exact `NpgsqlBatch` commands (built first) | REQ-11, REQ-12, REQ-13 | INV-1, INV-3 | none |
| **S1** [Gate PostgreSQL](tickets/story-gate-postgresql-requests.md) | PostgreSQL SQL query requests are resolved through `IDialectRegistry`, analyzed and gated end to end on story 3's text, per statement and per batch; other dialects fail closed | REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, REQ-07, REQ-08, REQ-09, REQ-10, REQ-14, REQ-15 | INV-1, INV-2, INV-3 | none |
| **S2** [Gate SQL Server](tickets/story-gate-sql-server-requests.md) | SQL Server SQL query requests use the qualified SQL Server package through the registry and the same gate | REQ-01, REQ-02, REQ-04, REQ-05, REQ-07, REQ-10, REQ-14, REQ-15 | INV-1, INV-2, INV-3 | none |

## Done when

- PostgreSQL and SQL Server requests with an `allow_candidate` decision return the existing response shape, including CRUD batches such as `UPDATE ... WHERE id = @id; SELECT ... WHERE id = @id` (INV-1, INV-2).
- A driver spy proves, for every golden, that the executed text equals the analyzed text (INV-1).
- Regression tests show `{=` tokens, an `@name` with no parameter, a batch with one rejected statement, inline values outside the literal role allowlist and indeterminate results are never executed (INV-2).
- MySQL, Oracle and SAP SQL Anywhere connections reject SQL query requests unless the owner allow flag is set, which logs a warning (REQ-07, REQ-09).
- API logs and rejection responses contain no parameter values (INV-3).

## Boundaries

- Non-goal: analyzer, parser, rewriter or profile changes; they belong to the framework and dialect package epics. Adding a dialect later changes no REST API code beyond registering the shipped package (PRD-09).
- Non-goal: a service latency target; the research keeps it open until a representative REST load exists.
- Non-goal: Firebird adoption and its `@name` → `?` rewrite; the repository has no Firebird `DbType` today (Decision Z6i names the later pattern).
- Non-goal: all EntityController endpoints, including `POST /api/entity/{connectionId}/query` (`BuildQuery`), treated as trusted code.
- ~~Touch point: PostgreSQL adapter and evaluator public API; owner: epic-postgresql-analysis.~~ Touch point: `ISqlAnalyzer`, `IDialectRegistry` and `ICrudProfileEvaluator`; owner: epic-sql-analysis-framework (Decision Z7).
- Touch point: PostgreSQL package, its `IPlaceholderRewriter` and statement spans; owner: epic-postgresql-analysis (stories 1, 4 and 6).
- Touch point: SQL Server adapter qualification; owner: epic-sql-server-analysis.
- Touch point: SAP SQL Anywhere adapter qualification; owner: epic-sql-anywhere-analysis.

## References

- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-08
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section REST API Adoption boundary
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section Recommendations
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md, claims 3a, 3b, 4a-4c
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md

## Notes

- Decision: 2026-12-11 (literal part superseded by Decision Z6b, 2026-12-14). ~~Keep strict CRUD profile; inline literals rejected.~~ HexaSync templates are reference input only; no template change required in this phase.
- Decision: 2026-12-11 (superseded by Decision Z6c, 2026-12-14). ~~Functions outside the versioned per-dialect allowlist are indeterminate, which this API rejects (PRD-07).~~ Function calls are facts; a user function executes.
- Decision: 2026-12-11 Parsers are singletons without locks with per-request storage.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported. Whether the REST API passes limits is its own consumer choice; no value is set here. If it configures limits, a limit failure is an analyzer failure under REQ-06.
- Decision: 2026-12-11 (decision B, SQL Server 2008 and later). Supported targets are SQL Server 2008 (compatibility level 100) through 2022 (160). The adapter selects the ScriptDom parser for the declared target version: TSql100Parser for 2008/2008 R2, TSql110 2012, TSql120 2014, TSql130 2016, TSql140 2017, TSql150 2019, TSql160 2022. Syntax invalid for that version (for example OFFSET/FETCH on 2008, STRING_AGG before 2017) is a typed parse failure. ~~Allowlist entries carry a minimum version.~~ (superseded by Decision Z6c: no allowlist) Qualification covers at least the TSql100 and TSql160 parsers plus any engine builds the user provides. The REST API passes the connection's declared SQL Server version in the session profile.
- Decision: 2026-12-11 A parser error result is a typed parse failure, never success.
- Decision: 2026-12-11 Measured analyzer baselines (PostgreSQL p95 640us; SQL Server 116us-3.0ms) are informational, not a service p95.
- Decision: 2026-12-11 Dapper `{=name}` replacement is reachable through the dictionary parameters, so `{=` tokens are rejected (verify-r3 3b).
- Decision: 2026-12-11 Dapper `in @list` expansion is unreachable because JSON arrays become strings; any future array parameter must be re-analyzed (verify-r3 3a).
- Decision: 2026-12-11 (superseded by Decision Z6g, 2026-12-14). ~~SqlClient sends the whole text as one `sp_executesql` call or batch, so the analyzer single-root rule is the only multi-statement block (verify-r3 4a-4c).~~ SqlClient still sends the whole text unchanged (verify-r3 4a-4c); the analyzer decides every statement and the gate executes the batch only when each statement is `allow_candidate`.
- Decision: 2026-12-11 Rejection response is HTTP 400 with an RFC 9457 ProblemDetails body carrying decision (`reject` or `indeterminate`), `SQLS_*` reason codes and source ranges, never parameter values.
- Decision: 2026-12-11 Unqualified dialects (MySQL, Oracle, SAP until qualified) are rejected by default; an API-Owner per-connection flag may temporarily allow unanalyzed SQL, logging a warning per execution.
- Decision: 2026-12-11 Only `POST /api/sql/{connectionId}/query` is gated; EntityController and `BuildQuery` are trusted code.
- Parked: Gating EntityController `POST /api/entity/{connectionId}/query` generated SQL; later epic.
- Decision: 2026-12-11 The regex `SqlInjectionHelper` check is removed per dialect when that dialect's gate is active: story 1 for PostgreSQL, story 2 for SQL Server (Sofia's call: each story owns its dialect's switch-over).
- Decision: 2026-12-14 (Sofia's call). Story 3 (rewrite and byte-exact batch execution) is split from story 1, because adding it would double story 1, and it is built first because story 1 analyzes its output.
- Note: Entry points read 2026-12-11: `simple-rdbms-rest-api/src/SimpleRDBMSRestfulAPI/Controllers/SqlController.cs` (`GetData`), `Controllers/EntityController.cs` (`GetData`), `Helpers/RDBMS/BaseDataHelper.cs` (`GetData`, `ConvertJsonElement`), `Constants/DbType.cs`. Both controllers URL-decode the text before execution, so the decoded text is the final command text.
- ~~Waits on epic-postgresql-analysis story 4 (Qualify the PostgreSQL adapter) because: story 1 needs a qualified PostgreSQL adapter and evaluator. Standalone boards cannot declare cross-epic `after`; verify before starting.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as story 1 `after: [3, "2.4", "1.1", "1.2"]` in [tickets/tickets.toml](tickets/tickets.toml).
- ~~Waits on epic-postgresql-analysis story 6 because: story 3 calls the PostgreSQL package's `IPlaceholderRewriter` and its boundary check (Decision Z7). Verify before starting.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as story 3 `after: ["2.1", "2.6", "1.1"]`.
- ~~Waits on epic-sql-analysis-framework stories 1 and 2 because: stories 1 and 2 resolve packages through `IDialectRegistry` and use Core's evaluator. Verify before starting.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared in the `after` of stories 3, 1 and 2 (`"1.1"`, `"1.2"`).
- ~~Waits on epic-sql-server-analysis qualify story because: story 2 needs a qualified SQL Server adapter. Verify before starting.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as story 2 `after: [1, "8.4", "1.1", "1.2"]`. This wait is why the initiative lists this epic last; stories 3 and 1 still start right after PostgreSQL qualification.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL or parsed facts against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. A claim that still needs a real database is listed in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never blocks a story. See the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: Deferred and ignored (user decision 2026-12-14); not scheduled, kept for reference.
- Decision: 2026-12-14 (user, Decision Z1): not deferred. SQL Analysis is a separate plan for the legacy SQL endpoints (SQL text to AST so security rules can inspect it), outside the data gateway plan; supersedes the deferral line above.
- Decision: 2026-12-14 (user, Decision Z6 — SQL Analysis CRUD profile v2, Z6g, Z6i, Z6j). The REST API analyzes exactly the text it executes: Dapper `{=name}` is rejected before analysis, PostgreSQL `@name` is rewritten to `$n` with scanner tokens and executed as one `NpgsqlBatchCommand` per statement, an unknown name rejects with `SQLS_UNBOUND_PARAMETER`, the dictionary is the authoritative binding inventory, and a batch executes only when every statement passes. [Architecture](../../../architecture-v1.md#rest-api-adoption-boundary)
- Open question: Does `BEGIN; UPDATE ...; COMMIT` sent as three `NpgsqlBatchCommand`s behave as one explicit transaction inside Npgsql's batch? Answered by story 3's designated real-DB test on a DevOps-provided database; it does not block the stories.
- Open question: Does the batch response shape equal what the legacy Dapper path returned for the same SQL (rows of the first result set)? Checked with a mocked driver first in story 3.
- Open question: Does any consumer send `:name` placeholders today? Under the gate, `:name` is not a placeholder and such requests fail as syntax errors.
- Decision: 2026-12-15 (user, Decision Z7). The REST API resolves dialects through Core's `IDialectRegistry` (REQ-15, added) and calls `GetRewriter(id)?.Rewrite(...)`; the PostgreSQL `@name`→`$n` rewriter lives in the PostgreSQL package (epic-postgresql-analysis story 6), not in the REST API. REQ-11 is reworded in place: ~~rewrite each to `$n` from scanner tokens, numbered per statement~~ → obtain the `$n` text from the package's rewriter. The behavior the API owner sees is unchanged.
- Decision: 2026-12-15 (architect R&D, Decision Z7). If the PostgreSQL package reports that its own-lexer statement boundaries differ from libpg_query's statement spans of the rewritten text, the result is `unsupported` and the REST API rejects without execution (story 3).
