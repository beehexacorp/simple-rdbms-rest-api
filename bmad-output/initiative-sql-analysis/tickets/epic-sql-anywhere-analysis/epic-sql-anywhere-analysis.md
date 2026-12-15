---
type: epic
title: SAP SQL Anywhere SQL analysis
parent: initiative-sql-analysis
covers: ["PRD-01", "PRD-02", "PRD-03", "PRD-04", "PRD-05", "PRD-06", "PRD-09"]
invariants: ["INV-1", "INV-2", "INV-3", "INV-4"]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/spec-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md
  - simple-rdbms-rest-api/dialect-parser/compiler-design.md
companions:
  - simple-rdbms-rest-api/dialect-parser/sql-anywhere-profile-v1.md
  - simple-rdbms-rest-api/dialect-parser/sql-anywhere-semantic-gates-v1.md
  - simple-rdbms-rest-api/dialect-parser/api-contract.md
after: []
refined: true
risk: high
---

# SAP SQL Anywhere SQL analysis

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

## Description

Since Decision Z7 (user, 2026-12-15) SQL Anywhere 17 is the own-parser package `Beehexa.SqlSecure.Dialect.SqlAnywhere` on the framework: our own lexer (`LexerSpec` on LexerKit) and recursive-descent + Pratt parser (a `RecursiveDescentParser` subclass on the Toolkit) parse direct ODBC command text offline, an `IIrMapper` maps facts into the shared IR, `IDialectRules` supply the SQL Anywhere content, and Core's CRUD profile v2 evaluator (`crud-strict-v2`, Decision Z6) from [epic-sql-analysis-framework](../epic-sql-analysis-framework/epic-sql-analysis-framework.md) decides. SAP SQL Anywhere is closed source, so the productions are written from SAP's SQL Reference (Decision Z6a), under the [grammar-source rule](../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8) (Decision Z8; ~~provenance per production as good practice under the clean-room protocol~~ removed). ~~A managed SQL Anywhere 17 adapter … reuses the shared CRUD profile v2 evaluator delivered by the PostgreSQL epic.~~ (superseded by Decision Z7) Inputs: [PRD](../../../prd-v1.md), [architecture](../../../architecture-v1.md), [research](../../../research-sql-safety/research-sql-safety.md).

## Outcome

A caller gets a structured offline analysis report and a separate CRUD profile v2 result, per statement and per batch, for a qualified SAP SQL Anywhere 17.0 SP01 configuration.

## Invariants

- **INV-1 — Offline analysis:** The adapter shall perform no SQL execution or implicit network I/O.
- **INV-2 — Withhold unresolved authorization:** IF a required fact is unverified, THEN the evaluator shall withhold an allow candidate.
- **INV-3 — No silent parse success:** IF the lexer or parser records an error, THEN the adapter shall return a typed parse failure.
- **INV-4 — Request isolation:** The adapter shall keep token and node storage per request and use no locks or shared mutable caches.

## Requirements

- **REQ-01 — Offline front end:** WHEN text matches the profile, the parser shall consume to EOF and report every root, nested SELECT blocks, spans and ODBC marker order.
- **REQ-02 — Typed parse failure:** IF the lexer or parser reports an error, THEN the adapter shall return the typed invalid or unsupported status.
- **REQ-03 — Optional limits:** IF input exceeds a consumer-supplied byte, AST-depth or node-count limit, THEN the parser shall return the typed limit status.
- **REQ-04 — Coverage and facts:** WHEN analysis completes, the adapter shall report scope, effects, WHERE presence, literal sites, function calls, markers, pagination and coverage gaps in the shared report.
- **REQ-05 — Function allowlist (retired 2026-12-14, Decision Z6c):** ~~WHEN a call names a SQL Anywhere 17 built-in, the adapter shall classify it through the versioned non-writing function allowlist.~~
- **REQ-06 — Unknown function (retired 2026-12-14, Decision Z6c):** ~~IF a called function is absent from the allowlist, THEN the adapter shall report unknown effect coverage.~~
- **REQ-07 — Shared policy:** WHEN the shared Core evaluator reads the report, it shall apply CRUD profile v2 per statement and per batch with stable reason codes.
- **REQ-08 — Qualification:** WHEN a release claims support, the test harness shall record exact engine, ODBC client, settings and conformance results in the manifest.
- **REQ-09 — Template reference:** WHEN the harness runs the 10 template fixtures, it shall report their decision distribution as information without a pass threshold.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** [Parse SQL Anywhere offline](tickets/story-parse-sql-anywhere.md) | Scanner and parser to typed private result | REQ-01, REQ-02, REQ-03 | INV-1, INV-3, INV-4 | — |
| **S2** [Map facts and CRUD profile](tickets/story-map-sql-anywhere.md) | Public report with literal roles and function-call facts, shared CRUD profile v2 evaluator | REQ-04, REQ-07 | INV-1, INV-2, INV-4 | — |
| **S3** [Qualify SAP SQL Anywhere](tickets/story-qualify-sql-anywhere.md) | Manifest, engine/ODBC differential, template reference run | REQ-08, REQ-09 | INV-1, INV-2 | — |

## Done when

- The .NET 8 adapter returns the shared Core report and evaluator decision for every oracle record (INV-1, INV-2).
- Every lexer or parser error and consumer-supplied limit overrun yields a typed failure; no error path yields success (INV-3).
- Function calls are reported as facts with no decision change; unsigned integer `TOP` and `START AT` literals are role-allowed; two complete SELECTs pass; `FOR UPDATE BY LOCK` is an allowed lock fact; a declared `quoted_identifier=Off` is `unsupported` (oracle `crud-strict-v2` expectations).
- Concurrent analysis tests pass with request-local storage and no locks (INV-4).
- The manifest records the 10 template fixture decisions as information and actual SAP engine/ODBC differential outcomes.

## Boundaries

- Scope and AST semantics follow the [SQL Anywhere profile](../../../../dialect-parser/sql-anywhere-profile-v1.md) (policy content updated to CRUD profile v2) and the [CRUD profile v2](../../../../dialect-parser/crud-security-profile.md).
- ~~Touch point: shared Core report contract — consumed; owner: epic-postgresql-analysis story 1.~~ Touch point: Core contracts, registry and IR — consumed; owner: epic-sql-analysis-framework story 1 (Decision Z7).
- ~~Touch point: shared CRUD profile v2 evaluator — consumed unchanged; owner: epic-postgresql-analysis story 3.~~ Touch point: Core's CRUD profile v2 evaluator — consumed unchanged; owner: epic-sql-analysis-framework story 2.
- Touch point: Toolkit (LexerKit, `RecursiveDescentParser`, head classifier, `FeatureSet`) and conformance kit — consumed; owner: epic-sql-analysis-framework stories 3 and 4.
- Non-goal: consumer wiring (PRD-08), engine planning, provider template rendering and template changes.

## References

- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-01..PRD-06 (PRD-07 retired by Decision Z6c)
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, Function, routine, trigger and view effects
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md
- probe — simple-rdbms-rest-api/bmad-output/research-sql-safety/sql-anywhere-parser-probe/README.md

## Notes

- Decision: 2026-12-14 (Decision N1, supersedes the 2026-12-11 parking). SQL Anywhere is in the plan; the `unknown` gates are removed and the refined content is kept. Stories 1 and 2 are offline and proceed from the SAP SQL Anywhere 17 SQL reference (help.sap.com, 17.0.01). Story 3 engine qualification runs only on a DevOps-provided environment when the user designates the test (wording per Decision O2) and never blocks stories 1 and 2; it stays `refined: false` until engine/ODBC evidence exists. SQL Anywhere was fifth in the Decision N2 order ([roadmap](../../../dialect-roadmap-v1.md)).
- Decision: 2026-12-14 (Decision O1). SQL Anywhere is second in the dialect order Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012+ → SQL Server 2008 / 2008 R2; Oracle is ignored for now. In this SQL Safety plan the order sets priority only; story 2 still reuses the shared Core contract from epic-postgresql-analysis (open user decision: whether Firebird should replace PostgreSQL as the SQL Safety reference contract).
- Decision: 2026-12-11 (literal part superseded by Decision Z6b, 2026-12-14). ~~Keep the strict CRUD profile; inline literals are rejected.~~ HexaSync templates are reference input only: report decision distribution as information, never a pass threshold; no template change in this phase.
- Decision: 2026-12-11 (superseded by Decision Z6c, 2026-12-14). ~~Functions use a versioned per-dialect allowlist of built-in non-writing functions, each entry citing the official source and dialect version; others yield unknown effect coverage (PRD-07).~~
- Decision: 2026-12-11. Parsers are singletons without locks; per-request storage.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported.
- Decision: 2026-12-11. A SAP lexer or parser error yields a typed parse failure, never success.
- Decision: 2026-12-11 (superseded by Decision Z7, 2026-12-15). ~~Story 2 reuses the shared Core contract and evaluator from epic-postgresql-analysis stories 1 and 3, recorded as a Waits on note in story 2.~~ Story 1 reuses the Toolkit and story 2 Core's evaluator from epic-sql-analysis-framework.
- Decision: 2026-12-11. Measured PostgreSQL and SQL Server baselines are informational only; no SQL Anywhere latency target is set in this phase.
- ~~Waits on epic-postgresql-analysis stories 1 and 3 because: story 2 consumes the shared Core report contract and strict evaluator.~~ Superseded by Decision Z7 (2026-12-15): waits on epic-sql-analysis-framework stories 1 and 3 (story 1 here) and story 2 (story 2 here); standalone boards cannot declare cross-epic `after`. Story 3's engine/ODBC differential additionally needs an authorized SAP SQL Anywhere 17 engine and matching ODBC client on a DevOps-provided environment when the user designates the test (Decision O2); that is a designated real-database test and blocks no other story. Superseded 2026-12-15 (SQL Analysis initiative): the framework waits are declared per story in [tickets/tickets.toml](tickets/tickets.toml): story 1 `after: ["1.1", "1.3"]`, story 2 `after: [1, "1.2"]`.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL or parsed facts against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. A claim that still needs a real database is listed in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never blocks a story. See the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (Decision O4, user). SQL Safety order is PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → other Linux-installable engines in the PRD list (none today) → SQL Server 2008 / 2008 R2; Oracle ignored for now. SQL Anywhere is third, after PostgreSQL and Firebird; PostgreSQL stays the reference contract (resolves the open user decision in the O1 note above). The data gateway keeps the O1 order (Firebird first). See the [dialect roadmap](../../../dialect-roadmap-v1.md).
- Decision: Deferred and ignored (user decision 2026-12-14); not scheduled, kept for reference.
- Decision: 2026-12-14 (user, Decision Z1): not deferred. SQL Analysis is a separate plan for the legacy SQL endpoints (SQL text to AST so security rules can inspect it), outside the data gateway plan; supersedes the deferral line above.
- Decision: 2026-12-14 (user, Decision Z6 — SQL Analysis CRUD profile v2). The SAP adapter feeds `crud-strict-v2`: unsigned integer `TOP n` and `START AT n` are the `row_limit_count` and `row_offset_count` roles (Z6b, architect mapping); function calls are facts (Z6c); WHERE presence is the only predicate fact and `ansinull` is no longer a required setting (Z6d, Z6e); `quoted_identifier=On`, default reserved keywords and empty `non_keywords` are pinned (Z6e); several complete statements are decided one by one and transaction control stays `unsupported` until the subset maps it (Z6g); `FOR UPDATE BY LOCK` is an allowed lock fact (Z6h). The epic stays unscheduled; this note changes no schedule. [CRUD profile v2](../../../../dialect-parser/crud-security-profile.md)
- Dropped: REQ-05, REQ-06 — retired by Decision Z6c (2026-12-14); REQ-04 reports function calls as facts. The IDs stay reserved.
- Decision: 2026-12-15 (user, Decision Z7 — extensible dialect compiler front-end framework). SQL Anywhere is an own-parser package on the Toolkit: own `LexerSpec` and `RecursiveDescentParser` subclass written from SAP's SQL Reference, an `IIrMapper` and `IDialectRules`; Core's registry, evaluator and conformance kit are reused unchanged. This ticket pass changes no `refined` flag and no requirement.
- ~~Source conflict: The compiler design and architecture (Decision Z7, 2026-12-15) label the SQL Anywhere package "(parked)" and say it stays `refined: false` until engine evidence exists, while Decisions N1 and O1 (2026-12-14) say nothing is parked and stories 1 and 2 here are `refined: true`. This pass keeps the current flags; the user decides whether SQL Anywhere is parked and whether stories 1 and 2 return to `refined: false`.~~ Resolved by the R&D decision below.
- Decision (R&D, 2026-12-15): SAP SQL Anywhere is active in O4 order; RealDb qualification waits for a DevOps engine. Decision O4 puts it third (PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012+ → SQL Server 2008), so it is not parked. Only story 3's engine and ODBC differential waits: the 2026-12-11 check found a client-only installer with no database server ([SAP engine check](../../../research-sql-safety/sap-engine-r4/README.md)), and per the repository rules a missing environment never blocks implementation. The "(parked)" labels in the compiler design, architecture, CRUD profile and dialect roadmap are struck. No `refined` flag changes: stories 1 and 2 stay `refined: true`; story 3 stays `refined: false` because the exact engine build and ODBC client it must record are unknown until DevOps provides them.
- Assumption: effort 8–12 person-weeks, from the dialect compiler research §7. **Confidence: low (order of magnitude);** the measured person-days of Firebird story 2 recalibrate it.
