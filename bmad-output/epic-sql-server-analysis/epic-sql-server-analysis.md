---
type: epic
title: SQL Server T-SQL analysis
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
companions: []
after: []
refined: true
risk: high
---

# SQL Server T-SQL analysis

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

## Description

A caller analyzes SQL Server T-SQL offline with a pinned Microsoft ScriptDom 180.154.0 adapter. The adapter selects the parser for the declared target version, SQL Server 2008 (`TSql100Parser`) through 2022 (`TSql160Parser`). The adapter emits the shared Core report, and the shared strict CRUD evaluator from epic-postgresql-analysis decides the candidate. This closes the SQL Server row of the [dialect roadmap](../dialect-roadmap-v1.md).

## Outcome

A REST API maintainer receives a versioned T-SQL analysis report and strict CRUD decision for each script, qualified offline and against a licensed isolated SQL Server.

## Invariants

- **INV-1 — Offline:** The T-SQL analysis API shall perform no SQL execution or implicit network I/O.
- **INV-2 — No silent success:** IF a required fact is unresolved, THEN the strict evaluator shall withhold an allow candidate.
- **INV-3 — Session match:** The adapter shall parse with the QUOTED_IDENTIFIER value declared by the session profile.
- **INV-4 — Shared parser:** The adapter shall reuse one parser instance per target version and QUOTED_IDENTIFIER value without locks.

## Requirements

- **REQ-01 — Versioned parse:** WHEN a caller submits T-SQL with a session profile, the adapter shall parse with the declared target version's parser and report statement byte spans.
- **REQ-02 — Parse failure:** IF ScriptDom returns any parse error, including syntax invalid for the declared version, THEN the adapter shall report a typed parse failure.
- **REQ-03 — Optional limits:** IF input exceeds a consumer-supplied byte, AST-depth or node-count limit, THEN the adapter shall report a typed limit failure.
- **REQ-04 — Client batch separator:** IF the script contains a GO batch separator, THEN the adapter shall report unsupported client syntax.
- **REQ-05 — Query facts:** WHEN an AST is available, the adapter shall report action, targets, nested scopes, predicate, placeholders and direct effects per statement.
- **REQ-06 — Pagination facts:** WHEN a statement uses TOP or OFFSET-FETCH, the adapter shall report the clause and its provable bound.
- **REQ-07 — Prohibited effects:** WHEN a script holds dynamic SQL, external I/O, session changes, SELECT INTO, OUTPUT INTO, table hints or four-part names, the adapter shall report them.
- **REQ-08 — Function allowlist:** WHEN a function is outside the T-SQL allowlist or newer than the declared version, the adapter shall report unknown effect coverage.
- **REQ-09 — Name binding:** WHEN binding evidence is supplied, the evaluator shall match each `@name` placeholder to evidence by name.
- **REQ-10 — Strict decision:** WHEN the shared profile receives a T-SQL report, the evaluator shall return the strict decision with stable reason codes.
- **REQ-11 — Offline qualification:** WHEN the offline suite completes, the harness shall record each golden result, the template decision distribution and the benchmark report.
- **REQ-12 — Engine parity:** WHEN an operator runs the parity check, the harness shall record the SQL Server build, SqlClient version and per-case agreement.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Parse T-SQL offline](tickets/story-parse-t-sql-offline.md) | Analyze entry point, ScriptDom parse, version-selected parser, batch split, GO and optional limits | REQ-01, REQ-02, REQ-03, REQ-04 | INV-1, INV-3, INV-4 | — |
| **2** [Report T-SQL facts and effects](tickets/story-report-t-sql-facts-and-effects.md) | AST to shared report facts, effects, pagination and allowlist | REQ-05, REQ-06, REQ-07, REQ-08 | INV-1, INV-2 | — |
| **3** [Evaluate T-SQL with name binding](tickets/story-evaluate-t-sql-with-name-binding.md) | Shared strict evaluator with `@name` binding evidence | REQ-09, REQ-10 | INV-1, INV-2 | — |
| **4** [Qualify SQL Server](tickets/story-qualify-sql-server.md) | Offline goldens, template distribution, benchmark, engine parity | REQ-11, REQ-12 | INV-1, INV-2, INV-3 | — |

PRD trace: PRD-01 (REQ-01..04), PRD-02 and PRD-06 (REQ-05, REQ-06), PRD-03 (REQ-07, REQ-09, REQ-10), PRD-04 (reused shared evaluator, story 3), PRD-05 (REQ-11, REQ-12), PRD-07 (REQ-08). PRD-08 belongs to the REST API Adoption epic.

## Done when

- The pinned adapter builds on .NET 8 and returns the shared report through the public Analyze API without a database connection (INV-1).
- Goldens cover all four CRUD actions, each prohibited effect, GO, QUOTED_IDENTIFIER ON and OFF, TSql100 and TSql160 version-specific syntax, parse failure and consumer-supplied limit failure.
- An independent reviewer has approved the authored golden expectations.
- The 60-template decision distribution and the BenchmarkDotNet report are recorded as information, never as a gate.
- The licensed isolated SQL Server parity run is recorded with each user-provided server build and Microsoft.Data.SqlClient 6.1.2, or its absence is named as unverified.

## Boundaries

- Non-goal: REST API endpoint wiring and command-text enforcement (PRD-08); owner: epic-rest-api-adoption.
- Non-goal: Template changes or a relaxed literal or multi-statement profile.
- Non-goal: Planner evidence, trigger and UDF effect analysis, query hint evaluation.
- Touch point: shared Core report contract and strict evaluator; owner: epic-postgresql-analysis stories 1 and 3.

## References

- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, section Requirements
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md
- roadmap — simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section 3
- poc — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md
- verification — simple-rdbms-rest-api/bmad-output/research-sql-safety/verify-r3/README.md
- digest — simple-rdbms-rest-api/bmad-output/research-sql-safety/digests/mssql-and-gaps-r2-1.md

## Notes

- Decision: 2026-12-11 Keep strict CRUD profile; inline literals rejected. HexaSync templates are reference input only: report decision distribution as information, never a pass threshold; no template change required in this phase.
- Decision: 2026-12-11 Functions use a versioned per-dialect allowlist of built-in non-writing functions, each entry citing official source and dialect version; outside allowlist yields unknown effect coverage (PRD-07).
- Decision: 2026-12-11 Parsers are singletons without locks; per-request storage.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported.
- Decision: 2026-12-11 A ScriptDom error list is a typed parse failure, never success.
- Decision: 2026-12-11 Measured baselines are informational, not service p95: SQL Server 116 us to 3.0 ms by size, 39-347 KB per call, about 11 internal parser exceptions per parse.
- Decision: 2026-12-11 Statements split without `;` form one batch; GO is client-only and yields unsupported; DECLARE and SET are prohibited session effects.
- Waits on epic-postgresql-analysis stories 1 and 3 because: stories 2 and 3 reuse the shared Core report contract and strict evaluator. The standalone boards resolve local `after` only; the builder confirms the shared code is merged first.
- Decision: 2026-12-11 (decision B, SQL Server 2008 and later). Supported targets are SQL Server 2008 (compatibility level 100) through 2022 (160). The adapter selects the ScriptDom parser for the declared target version: TSql100Parser for 2008/2008 R2, TSql110 2012, TSql120 2014, TSql130 2016, TSql140 2017, TSql150 2019, TSql160 2022. Syntax invalid for that version (for example OFFSET/FETCH on 2008, STRING_AGG before 2017) is a typed parse failure. Allowlist entries carry a minimum version. Qualification covers at least the TSql100 and TSql160 parsers plus any engine builds the user provides.
- Note: SQL Server 2008 and 2008 R2 are past Microsoft extended support, which ended July 2019 (Microsoft Learn lifecycle: [2008](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008), [2008 R2](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2), extended end 7/10/2019 6:59:59 AM PT). This is recorded as a risk note, not a blocker.
- Decision: 2026-12-11 MERGE yields indeterminate or reject as the declared profile states; it never reaches allow_candidate.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL or parsed facts against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. A claim that still needs a real database is listed in the [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never blocks a story. See the [spine testing policy](../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (Decision O4, user). SQL Safety order is PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → other Linux-installable engines in the PRD list (none today) → SQL Server 2008 / 2008 R2; Oracle ignored for now. SQL Server 2012–2022 is sixth and SQL Server 2008 / 2008 R2 last; both reuse the shared Core from PostgreSQL story 1. The data gateway keeps the O1 order (Firebird first). See the [dialect roadmap](../dialect-roadmap-v1.md).
- Decision: Deferred and ignored (user decision 2026-12-14); not scheduled, kept for reference.
- Decision: 2026-12-14 (user, Decision Z1): not deferred. SQL Analysis is a separate plan for the legacy SQL endpoints (SQL text to AST so security rules can inspect it), outside the data gateway plan; supersedes the deferral line above.
