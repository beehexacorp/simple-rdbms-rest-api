---
type: epic
title: SQL Server T-SQL analysis
parent: initiative-sql-analysis
covers: ["PRD-01", "PRD-02", "PRD-03", "PRD-04", "PRD-05", "PRD-06", "PRD-09"]
okrs: []
invariants: [INV-1, INV-2, INV-3, INV-4]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/cases.jsonl
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/digests/mssql-and-gaps-r2-1.md
  - simple-rdbms-rest-api/dialect-parser/compiler-research.md
  - simple-rdbms-rest-api/dialect-parser/compiler-design.md
companions: []
after: []
refined: true
risk: high
---

# SQL Server T-SQL analysis

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

## Description

A caller analyzes SQL Server T-SQL offline through `ISqlAnalyzer` with the vendor-backed dialect package `Beehexa.SqlSecure.Dialect.SqlServer` (Decision Z7), registered by family `sqlserver` in Core's `IDialectRegistry`. Its `IDialectFrontEnd` wraps Microsoft ScriptDom 180.154.0 and selects the parser for the declared target version through `TSqlParser.Create(SqlVersion, true)`, SQL Server 2008 (`TSql100Parser`) through 2022 (`TSql160Parser`); SQL Server 2008 is a version value in the same package. Its `IIrMapper` maps the ScriptDom tree to the shared IR, and its `IDialectRules` supply the T-SQL content. Core's CRUD profile v2 evaluator (`crud-strict-v2`, Decision Z6) from epic-sql-analysis-framework decides each statement and the batch. ~~The adapter emits the shared Core report, and the shared CRUD profile v2 evaluator from epic-postgresql-analysis decides each statement and the batch.~~ (superseded by Decision Z7) This closes the SQL Server row of the [dialect roadmap](../../../dialect-roadmap-v1.md).

## Outcome

A REST API maintainer receives a versioned T-SQL analysis report and a CRUD profile v2 decision, per statement and per batch, for each script, qualified offline and against a licensed isolated SQL Server.

## Invariants

- **INV-1 — Offline:** The T-SQL analysis API shall perform no SQL execution or implicit network I/O.
- **INV-2 — No silent success:** IF a required fact is unresolved, THEN the strict evaluator shall withhold an allow candidate.
- **INV-3 — Pinned session:** The adapter shall parse with the pinned `QUOTED_IDENTIFIER ON` and report `unsupported` for a declared OFF.
- **INV-4 — Shared parser:** The adapter shall reuse one parser instance per target version without locks.

## Requirements

- **REQ-01 — Versioned parse:** WHEN a caller submits T-SQL with a session profile, the adapter shall parse with the declared target version's parser and report statement byte spans.
- **REQ-02 — Parse failure:** IF ScriptDom returns any parse error, including syntax invalid for the declared version, THEN the adapter shall report a typed parse failure.
- **REQ-03 — Optional limits:** IF input exceeds a consumer-supplied byte, AST-depth or node-count limit, THEN the adapter shall report a typed limit failure.
- **REQ-04 — Client batch separator:** IF the script contains a GO batch separator, THEN the adapter shall report unsupported client syntax.
- **REQ-05 — Query facts:** WHEN an AST is available, the adapter shall report action, targets, nested scopes, WHERE presence, literal sites, function calls, placeholders and direct effects per statement.
- **REQ-06 — Pagination facts:** WHEN a statement uses TOP or OFFSET-FETCH, the adapter shall report the clause and its provable bound.
- **REQ-07 — Effect facts:** WHEN a script holds dynamic SQL, external I/O, session statements, SELECT INTO, OUTPUT INTO, table hints or four-part names, the adapter shall report each one.
- **REQ-08 — Function allowlist (retired 2026-12-14, Decision Z6c):** ~~WHEN a function is outside the T-SQL allowlist or newer than the declared version, the adapter shall report unknown effect coverage.~~
- **REQ-09 — Name binding:** WHEN binding evidence is supplied, the evaluator shall match each `@name` placeholder to evidence by name.
- **REQ-10 — Statement and batch decision:** WHEN the shared profile receives a T-SQL report, the evaluator shall decide each statement and combine the batch with stable reason codes.
- **REQ-11 — Offline qualification:** WHEN the offline suite completes, the harness shall record each golden result and the template decision distribution~~ and the benchmark report~~.
- **REQ-12 — Engine parity:** WHEN an operator runs the parity check, the harness shall record the SQL Server build, SqlClient version and per-case agreement.
- **REQ-13 — SQL Server rules:** The package shall supply `IDialectRules`: `@name` placeholders, statement heads, literal-role map, transaction control, session built-ins and `QUOTED_IDENTIFIER ON`.
- **REQ-14 — Version failure kind:** IF the declared version's parser fails and the newest supported parser accepts, THEN the package shall report `invalid_for_version`.
- **REQ-15 — Package registration:** WHEN a host calls `AddSqlSecureSqlServer()`, the registry shall resolve family `sqlserver` for versions 2008 to 2022 to this package.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Parse T-SQL offline](tickets/story-parse-t-sql-offline.md) | Package registration, ScriptDom `IDialectFrontEnd` with version-selected parser, `invalid_for_version` re-parse rule, batch split, GO and optional limits | REQ-01, REQ-02, REQ-03, REQ-04, REQ-14, REQ-15 | INV-1, INV-3, INV-4 | — |
| **2** [Report T-SQL facts and effects](tickets/story-report-t-sql-facts-and-effects.md) | `IIrMapper` from the ScriptDom tree to IR facts: WHERE presence, literal sites, function calls, effects and pagination | REQ-05, REQ-06, REQ-07 | INV-1, INV-2 | — |
| **3** [Evaluate T-SQL with name binding](tickets/story-evaluate-t-sql-with-name-binding.md) | SQL Server `IDialectRules` and Core's CRUD profile v2 evaluator with `@name` binding evidence and batch decisions | REQ-09, REQ-10, REQ-13 | INV-1, INV-2 | — |
| **4** [Qualify SQL Server](tickets/story-qualify-sql-server.md) | Offline goldens, template distribution, ~~benchmark,~~ engine parity | REQ-11, REQ-12 | INV-1, INV-2, INV-3 | — |

PRD trace: PRD-01 (REQ-01..04, REQ-14), PRD-02 and PRD-06 (REQ-05, REQ-06), PRD-03 (REQ-07, REQ-09, REQ-10, REQ-13), PRD-04 (Core's evaluator, story 3), PRD-05 (REQ-11, REQ-12), PRD-09 (REQ-13, REQ-14, REQ-15). PRD-07 and REQ-08 are retired by Decision Z6c. PRD-08 belongs to the REST API Adoption epic.

## Done when

- The pinned package builds on .NET 8 on the framework, changes no Core or evaluator file (PRD-09) and returns the shared report through `ISqlAnalyzer` without a database connection (INV-1).
- Goldens cover all four CRUD actions, each statement-level prohibition, each allowed fact (table hint, `OUTPUT ... INTO`, `SET NOCOUNT`, transaction control), a positive and a negative golden per literal role, a passing batch (`INSERT ...; SELECT SCOPE_IDENTITY()`), a batch with one failing statement, GO, QUOTED_IDENTIFIER ON and a declared OFF returning `unsupported`, TSql100 and TSql160 version-specific syntax, parse failure and consumer-supplied limit failure.
- An independent reviewer has approved the authored golden expectations.
- The 60-template decision distribution is recorded as information, never as a gate. ~~The BenchmarkDotNet report is recorded as information.~~ (A benchmark is an opt-in measurement outside Done-when; see Notes.)
- The licensed isolated SQL Server parity run is recorded with each user-provided server build and Microsoft.Data.SqlClient 6.1.2, or its absence is named as unverified.

## Boundaries

- Non-goal: REST API endpoint wiring and command-text enforcement (PRD-08); owner: epic-rest-api-adoption.
- Non-goal: Template changes; templates are evidence only and consumers fix their queries (Decision Z6f).
- Non-goal: Planner evidence, trigger and UDF effect analysis, query hint evaluation.
- ~~Touch point: shared Core report contract and strict evaluator; owner: epic-postgresql-analysis stories 1 and 3.~~ Touch point: Core contracts, registry, IR, evaluator and conformance kit; owner: epic-sql-analysis-framework stories 1, 2 and 4 (Decision Z7). From the Toolkit the package uses only the head classifier.

## References

- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, section Requirements
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md
- roadmap — simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section 3
- poc — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md
- verification — simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md
- digest — simple-rdbms-rest-api/bmad-output/research-sql-safety/digests/mssql-and-gaps-r2-1.md

## Notes

- Decision: 2026-12-11 (literal part superseded by Decision Z6b, 2026-12-14). ~~Keep strict CRUD profile; inline literals rejected.~~ HexaSync templates are reference input only: report decision distribution as information, never a pass threshold; no template change required in this phase.
- Decision: 2026-12-11 (superseded by Decision Z6c, 2026-12-14). ~~Functions use a versioned per-dialect allowlist of built-in non-writing functions, each entry citing official source and dialect version; outside allowlist yields unknown effect coverage (PRD-07).~~
- Decision: 2026-12-11 Parsers are singletons without locks; per-request storage.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported.
- Decision: 2026-12-11 A ScriptDom error list is a typed parse failure, never success.
- Decision: 2026-12-11 Measured baselines are informational, not service p95: SQL Server 116 us to 3.0 ms by size, 39-347 KB per call, about 11 internal parser exceptions per parse.
- Decision (R&D, 2026-12-15): the BenchmarkDotNet workload in story 4 is no longer an acceptance check. It is an opt-in measurement that runs only after explicit user authorization, is excluded from the default test run and from Done-when, and records information only. Measured baselines stay informational data.
- Decision: 2026-12-11 (last clause superseded by Decision Z6h, 2026-12-14). Statements split without `;` form one batch; GO is client-only and yields unsupported; ~~DECLARE and SET are prohibited session effects.~~ DECLARE and every SET except `SET NOCOUNT ON|OFF` are non-CRUD actions (`SQLS_NONCRUD_ACTION`).
- ~~Waits on epic-postgresql-analysis stories 1 and 3 because: stories 2 and 3 reuse the shared Core report contract and strict evaluator.~~ Superseded by Decision Z7 (2026-12-15).
- ~~Waits on epic-sql-analysis-framework story 1 (story 1 here), story 2 (story 3) and story 4 (story 4) because: the package consumes the contracts and registry, Core's evaluator and the conformance kit. The standalone boards resolve local `after` only; the builder confirms the shared code is merged first.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared per story in [tickets/tickets.toml](tickets/tickets.toml): story 1 `after: ["1.1"]`, story 3 `after: [2, "1.2"]`, story 4 `after: [3, "1.4"]`.
- Decision: 2026-12-11 (decision B, SQL Server 2008 and later). Supported targets are SQL Server 2008 (compatibility level 100) through 2022 (160). The adapter selects the ScriptDom parser for the declared target version: TSql100Parser for 2008/2008 R2, TSql110 2012, TSql120 2014, TSql130 2016, TSql140 2017, TSql150 2019, TSql160 2022. Syntax invalid for that version (for example OFFSET/FETCH on 2008, STRING_AGG before 2017) is a typed parse failure. ~~Allowlist entries carry a minimum version.~~ (superseded by Decision Z6c: no allowlist) Qualification covers at least the TSql100 and TSql160 parsers plus any engine builds the user provides.
- Note: SQL Server 2008 and 2008 R2 are past Microsoft extended support, which ended July 2019 (Microsoft Learn lifecycle: [2008](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008), [2008 R2](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2), extended end 7/10/2019 6:59:59 AM PT). This is recorded as a risk note, not a blocker.
- Decision: 2026-12-11 MERGE yields indeterminate or reject as the declared profile states; it never reaches allow_candidate. Under profile v2 a recognized MERGE is an unmapped CRUD variant, so `indeterminate` (`SQLS_UNKNOWN_COVERAGE`).
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL or parsed facts against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. A claim that still needs a real database is listed in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never blocks a story. See the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (Decision O4, user). SQL Safety order is PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → other Linux-installable engines in the PRD list (none today) → SQL Server 2008 / 2008 R2; Oracle ignored for now. SQL Server 2012–2022 is sixth and SQL Server 2008 / 2008 R2 last; both reuse the shared Core ~~from PostgreSQL story 1~~ (since Decision Z7: from epic-sql-analysis-framework). The data gateway keeps the O1 order (Firebird first). See the [dialect roadmap](../../../dialect-roadmap-v1.md).
- Decision: Deferred and ignored (user decision 2026-12-14); not scheduled, kept for reference.
- Decision: 2026-12-14 (user, Decision Z1): not deferred. SQL Analysis is a separate plan for the legacy SQL endpoints (SQL text to AST so security rules can inspect it), outside the data gateway plan; supersedes the deferral line above.
- Decision: 2026-12-14 (user, Decision Z6 — SQL Analysis CRUD profile v2). The T-SQL adapter feeds `crud-strict-v2`: literals are allowed only in the `row_limit_count` (`TOP n`, `TOP (n)`, `FETCH`), `row_offset_count` (`OFFSET n`), `sort_key_ordinal`, `exists_projection` and `null_assignment_source` roles (Z6b); function calls are facts (Z6c); `UPDATE`/`DELETE` need a `WHERE`, with no predicate folding (Z6d); `QUOTED_IDENTIFIER ON` is pinned and a declared OFF is `unsupported` (Z6e); a batch passes when every statement passes and transaction control, `SAVE TRAN` and `OUTPUT ... INTO` a table are allowed (Z6g); table hints and `SET NOCOUNT ON|OFF` are allowed (Z6h). [CRUD profile v2](../../../../dialect-parser/crud-security-profile.md)
- Dropped: REQ-08 — retired by Decision Z6c (2026-12-14); REQ-05 reports function calls as facts. The ID stays reserved.
- Decision: 2026-12-14 (Decision Z6h, architect R&D). A four-part linked-server name `server.db.schema.object` is external I/O, the same effect as `OPENQUERY`; it rejects with `SQLS_PROHIBITED_EFFECT`. Supersedes the earlier open question that kept it as unknown coverage. Source: [CRUD profile v2](../../../../dialect-parser/crud-security-profile.md).
- Decision: 2026-12-15 (user, Decision Z7 — extensible dialect compiler front-end framework). SQL Server is a vendor-backed package: ScriptDom behind `IDialectFrontEnd` and an `IIrMapper`, with its own `IDialectRules`; Core's registry resolves it by family and version, and Core's evaluator decides. SQL Server 2008 is the `TSql100` version value of the same package. [Compiler design](../../../../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7)
- Decision: 2026-12-15 (architect R&D, not user-stated, Decision Z7). When the declared version's parser fails, the package re-parses with the newest supported parser; if that one accepts, the failure kind is `invalid_for_version`, otherwise `syntax_error`. The re-parse only classifies the failure and never produces `Complete` (REQ-14, story 1).
- Decision: 2026-12-15 (product owner, ticket pass for Decision Z7). REQ-13 (SQL Server rules, story 3), REQ-14 (version failure kind, story 1) and REQ-15 (package registration, story 1) are added; no requirement is retired.
- Assumption: effort 2–3 person-weeks for SQL Server 2012–2022 and under 1 person-week for SQL Server 2008, from the dialect compiler research §7. **Confidence: low (order of magnitude).**
