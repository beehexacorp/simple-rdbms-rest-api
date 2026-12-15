---
type: epic
title: PostgreSQL SQL analysis
parent: initiative-sql-analysis
covers: ["PRD-01", "PRD-02", "PRD-03", "PRD-04", "PRD-05", "PRD-06", "PRD-09"]
invariants: [INV-1, INV-2, INV-3, INV-4]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/spec-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md
  - simple-rdbms-rest-api/dialect-parser/compiler-design.md
  - simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md
after: []
refined: true
risk: high
---

# PostgreSQL SQL analysis

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

## Description

Since Decision Z7 (user, 2026-12-15) this epic delivers the PostgreSQL 18.6 dialect package `Beehexa.SqlSecure.Dialect.PostgreSql`, the first consumer of the [SQL Analysis framework](../epic-sql-analysis-framework/epic-sql-analysis-framework.md). The package is vendor-backed: its `IDialectFrontEnd` wraps libpg_query 18.1.0 through Npgquery 1.2.0 (PostgreSQL's own `scan.l` and `gram.y`), and its `IIrMapper` maps the parse tree to the shared IR. It also holds our own PostgreSQL lexer on the Toolkit's LexerKit, which drives the head classifier and the `IPlaceholderRewriter` (`@name`→`$n`), differential-tested against libpg_query (E5), and the PostgreSQL `IDialectRules`. Core's registry, pipeline and CRUD profile v2 evaluator come from the framework epic; this epic adds no Core code.

~~This epic delivers the PostgreSQL 18.6 adapter (Npgquery 1.2.0, libpg_query 18.1.0, which reuse PostgreSQL's own `scan.l` and `gram.y`) and the shared Core it is first built on: the report contract, optional consumer-supplied limits (no defaults) and the pure CRUD profile v2 evaluator (`crud-strict-v2`, Decision Z6). The Firebird, SAP SQL Anywhere and SQL Server epics reuse this Core unchanged and add only their dialect front ends.~~ Superseded by Decision Z7 (2026-12-15): the shared Core and evaluator are built in epic-sql-analysis-framework.

## Outcome

A caller gets an offline structured report and a separate CRUD profile v2 decision, per statement and per batch, for PostgreSQL 18.6 through the registered PostgreSQL package, and the REST API gets a rewriter whose `$n` text is exactly the text it analyzes and executes.

## Invariants

- **INV-1 — Offline.** The analysis API shall perform no SQL execution or implicit network I/O.
- **INV-2 — No silent success.** IF a required fact is unresolved, THEN the strict evaluator shall withhold an allow candidate.
- **INV-3 — Parser error is failure.** IF Npgquery returns an `Error` result, THEN the adapter shall report a typed parse failure.
- **INV-4 — Stateless singleton.** The adapter shall use one parser instance per process without locks and keep all request state in per-request storage.

## Requirements

- **REQ-17 — Package registration.** WHEN a host calls `AddSqlSecurePostgreSql()`, the registry shall resolve family `postgresql` at the pinned major to this package.
- **REQ-18 — Pinned major.** IF the request declares a PostgreSQL major other than the pinned libpg_query major, THEN the package shall report `unsupported`.
- **REQ-01 — Parser report.** WHEN SQL matches the qualified PostgreSQL grammar, the adapter shall report every parsed root and supported nested block.
- **REQ-02 — Incomplete input.** IF parsing, grammar coverage or required settings are incomplete, THEN the analyzer shall report the typed failure.
- **REQ-07 — Optional limits.** IF input exceeds a consumer-supplied byte, AST-depth or node-count limit, THEN the analyzer shall report `budget_exceeded`.
- **REQ-03 — Semantic facts.** WHEN an AST is available, the analyzer shall report action, target, scope, WHERE presence, direct effects, placeholders and effective limit evidence per statement.
- **REQ-13 — Literal sites.** WHEN an AST holds a literal, the analyzer shall report its grammar role, literal kind, block and span, never its value.
- **REQ-14 — Function call facts.** WHEN a function call appears, the analyzer shall report its qualified name, block and span as a fact.
- **REQ-19 — Own lexer agreement.** WHEN the own PostgreSQL lexer scans text, its token kinds and boundaries shall equal the libpg_query oracle's (E5).
- **REQ-20 — Placeholder rewrite.** WHEN the rewriter receives `@name` text and parameter names, it shall return per-statement `$n` text, a binding map and a span map.
- **REQ-21 — Unbound name.** IF an `@name` matches no parameter name, THEN the rewriter shall return `SQLS_UNBOUND_PARAMETER` and no server text.
- **REQ-22 — Boundary agreement.** IF own-lexer statement boundaries differ from libpg_query statement spans of the rewritten text, THEN the package shall report `unsupported`.
- **REQ-23 — Recognized heads.** WHEN libpg_query rejects the input, the package shall report the statement heads the head classifier finds on own-lexer tokens.
- **REQ-24 — PostgreSQL rules.** The package shall supply `IDialectRules`: `$n` placeholders, statement heads, literal-role map, transaction control, `set_config` and pinned settings.
- **REQ-25 — Decision goldens.** WHEN PostgreSQL SQL goldens run through Core's evaluator with these rules, the package tests shall match each expected decision and reasons.
- **REQ-08 — Function allowlist (retired 2026-12-14, Decision Z6c):** ~~WHEN a function call appears, the analyzer shall classify it against the versioned PostgreSQL 18.6 allowlist of built-in non-writing functions.~~
- **REQ-09 — Unknown function (retired 2026-12-14, Decision Z6c):** ~~IF a called function is outside the allowlist, THEN the analyzer shall report unknown effect coverage for that call.~~
- **REQ-04 — CRUD decisions (retired 2026-12-15, Decision Z7; moved to epic-sql-analysis-framework REQ-11):** ~~WHEN the profile receives a compatible report, the evaluator shall decide each statement with reject, then indeterminate, precedence and stable reason codes.~~
- **REQ-15 — Batch decision (retired 2026-12-15, Decision Z7; moved to epic-sql-analysis-framework REQ-12):** ~~WHEN every statement has a decision, the evaluator shall combine them by the profile batch table and return `statementDecisions`.~~
- **REQ-16 — Literal role allowlist (retired 2026-12-15, Decision Z7; moved to epic-sql-analysis-framework REQ-13):** ~~IF a literal site's role and kind are outside the profile's literal role allowlist, THEN the evaluator shall reject with `SQLS_INLINE_VALUE`.~~
- **REQ-10 — Positional binding (retired 2026-12-15, Decision Z7; moved to epic-sql-analysis-framework REQ-14):** ~~WHEN binding evidence is supplied, the evaluator shall match each `$n` placeholder to the parameter at ordinal n of its own statement.~~
- **REQ-05 — Injection evidence (retired 2026-12-15, Decision Z7; moved to epic-sql-analysis-framework REQ-16):** ~~WHEN pattern or provenance evidence is supplied, the analyzer shall report the matching evidence state and score availability.~~
- **REQ-11 — Optional fingerprint (retired 2026-12-15, Decision Z7; moved to epic-sql-analysis-framework REQ-17):** ~~WHEN a template fingerprint is supplied, the analyzer shall report its match as evidence without changing the policy decision.~~
- **REQ-06 — Qualification.** WHEN the qualification suite completes, the test harness shall record the exact environment, fixture results and excluded capabilities.
- **REQ-12 — Template distribution.** WHEN the 1,702 HexaSync template inputs are analyzed, the test harness shall record their decision distribution as information.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | Product trace |
|---|---|---|---|---|
| [5. Re-check the Npgquery baseline](tickets/spike-recheck-npgquery-postgresql-18.md) (spike) | Npgquery 1.2.0's PostgreSQL 18 status and scanner-token access, before story 1 | — | INV-1 | PRD-09 |
| [1. Parse SQL offline](tickets/story-parse-postgresql.md) | PostgreSQL package front end: libpg_query behind `IDialectFrontEnd` and a root-level `IIrMapper`, registered by family and pinned major, with optional consumer limits | REQ-01, REQ-02, REQ-07, REQ-17, REQ-18 | INV-1, INV-3, INV-4 | PRD-01, PRD-09 |
| [6. Rewrite named placeholders](tickets/story-rewrite-postgresql-placeholders.md) | Own PostgreSQL lexer on LexerKit, head classifier and `IPlaceholderRewriter` `@name`→`$n`, differential-tested against libpg_query (E4, E5) | REQ-19, REQ-20, REQ-21, REQ-22, REQ-23 | INV-1, INV-4 | PRD-08, PRD-09 |
| [2. Report query facts](tickets/story-report-query-facts.md) | `IIrMapper` facts: WHERE presence, pagination, literal sites with grammar role and function-call facts | REQ-03, REQ-13, REQ-14 | INV-1, INV-4 | PRD-02, PRD-06 |
| [3. Supply the PostgreSQL rules](tickets/story-evaluate-crud-profile.md) | PostgreSQL `IDialectRules` and SQL-to-decision goldens through Core's evaluator | REQ-24, REQ-25 | INV-1, INV-2 | PRD-03 |
| [4. Qualify PostgreSQL](tickets/story-qualify-postgresql.md) | Qualification manifest from the conformance kit (E1–E6) and template distribution | REQ-06, REQ-12 | INV-1, INV-2 | PRD-05, PRD-09 |

REQ-04, REQ-05, REQ-10, REQ-11, REQ-15 and REQ-16 are retired here (Decision Z7) and continue in [epic-sql-analysis-framework](../epic-sql-analysis-framework/epic-sql-analysis-framework.md) story 2.

## Done when

- ~~The shared Core (report contract, optional limits, CRUD profile v2 evaluator) builds on .NET 8 with no PostgreSQL dependency, ready for the Firebird, SAP and SQL Server epics to reuse. The Core holds no function allowlist format (Decision Z6c).~~ Superseded by Decision Z7 (2026-12-15): the PostgreSQL package builds on .NET 8 against the framework and changes no Core, evaluator or REST API file (PRD-09).
- The registered package produces the shared report through `ISqlAnalyzer`; an Npgquery `Error` result never yields success (INV-3).
- The own lexer and rewriter agree with libpg_query on tokens and statement boundaries for every golden (E4, E5), and a boundary disagreement returns `unsupported`.
- Regression tests cover valid CRUD, nested scopes, syntax errors, consumer-supplied limits, unlimited deep input, function calls as facts and `set_config` rejected, a positive and a negative golden per literal role, passing and failing batches, transaction control, per-statement `$n` binding and each mandatory profile prohibition.
- The public gates PG-A01 to PG-A20 pass through Core's evaluator with the PostgreSQL rules; the 48 `crud-strict-v2` vectors pass in the framework epic.
- Qualification records no false allows on the required critical cases and documents unresolved coverage (INV-2).
- The 1,702-template decision distribution is published as information, never a pass threshold.

## Boundaries

- The [PostgreSQL implementation profile](../../../../dialect-parser/postgresql-profile-v1.md) (policy content updated to CRUD profile v2) pins engine, parser, driver, settings, supported syntax and limits. The [CRUD profile v2](../../../../dialect-parser/crud-security-profile.md) is the normative policy.
- ~~Non-goal: named marker rewriting (the REST API Adoption epic rewrites `@name` to `$n`, Decision Z6i)~~ (superseded by Decision Z7: this package owns the rewriter; the REST API calls it). Non-goal: planner adapter, other dialect packages, REST API wiring (PRD-08) and HexaSync template changes.
- ~~Touch point: shared Core contract and evaluator — reused unchanged; consumers: epic-sql-server-analysis, epic-sql-anywhere-analysis.~~ Touch point: Core contracts, registry, evaluator, Toolkit and conformance kit — consumed unchanged; owner: epic-sql-analysis-framework.
- Touch point: `IPlaceholderRewriter` and statement spans — consumed by the REST API; owner of the consumer: epic-rest-api-adoption story 3.
- Measured baselines are informational, not a service p95: full analysis p50 159 µs / p95 640 µs / p99 1.37 ms, 21.5 KB per call.

## References

- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-01..PRD-06 (PRD-07 retired by Decision Z6c)
- profile — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md (CRUD profile v2)
- oracle — simple-rdbms-rest-api/dialect-parser/postgresql-crud-oracle.json (`crud-strict-v2`, 48 cases)
- gates — simple-rdbms-rest-api/dialect-parser/postgresql-semantic-gates-v1.md, PG-A01 to PG-A20
- spec — simple-rdbms-rest-api/bmad-output/spec-v1.md
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section 2 and Decisions
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections Framework and dialect packages, Placeholders and rewriters, Test-oracle strategy
- research — simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md, sections 7, 8.7 and Open questions 4 and 5
- probe — simple-rdbms-rest-api/bmad-output/research-sql-safety/postgresql-18.6-probe/README.md

## Notes

- Decision: 2026-12-10. Story 2 consumes the parser output and source ranges owned by story 1.
- Decision: 2026-12-10. Story 3 uses the fact and coverage contracts produced by story 2.
- Decision: 2026-12-10. Story 4 qualifies the public parser, fact analysis and evaluator together after story 3.
- Decision: 2026-12-11 (literal part superseded by Decision Z6b, 2026-12-14). ~~Keep the strict CRUD profile; inline literals are rejected.~~ HexaSync templates are reference input only; their decision distribution is information, never a pass threshold; no template change in this phase.
- Decision: 2026-12-11 (superseded by Decision Z6c, 2026-12-14). ~~Functions use a versioned per-dialect allowlist of built-in non-writing functions, each entry citing its official source and dialect version; others yield indeterminate coverage (PRD-07).~~
- Decision: 2026-12-11. Parsers are singletons without locks; request state is per-request.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported.
- Decision: 2026-12-11. A parser error result (Npgquery `Error` string) is a typed parse failure, never success.
- Decision: 2026-12-11. The template fingerprint is optional evidence only, never a gate (PRD-04).
- Decision: 2026-12-11 (superseded by Decision Z7, 2026-12-15). ~~This epic owns the shared Core; SQL Server and SAP epics reuse it.~~ epic-sql-analysis-framework owns Core.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL or parsed facts against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. A claim that still needs a real database is listed in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never blocks a story. See the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (Decision O4, user). SQL Safety order is PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → other Linux-installable engines in the PRD list (none today) → SQL Server 2008 / 2008 R2; Oracle ignored for now. This epic is first: ~~story 1 builds the shared Core with the PostgreSQL adapter, and the Firebird, SAP SQL Anywhere and SQL Server analysis epics reuse that Core unchanged~~ (superseded by Decision Z7: the framework epic precedes it and this package is the framework's first consumer). The data gateway keeps the O1 order (Firebird first). See the [dialect roadmap](../../../dialect-roadmap-v1.md).
- Decision: Deferred and ignored (user decision 2026-12-14); not scheduled, kept for reference.
- Decision: 2026-12-14 (user, Decision Z1): not deferred. SQL Analysis is a separate plan for the legacy SQL endpoints (SQL text to AST so security rules can inspect it), outside the data gateway plan; supersedes the deferral line above.
- Decision: 2026-12-14 (user, Decision Z6 — SQL Analysis CRUD profile v2, Z6a–Z6j). The Core evaluator implements `crud-strict-v2`: a literal is allowed only in the grammar roles `row_limit_count`, `row_offset_count`, `sort_key_ordinal`, `exists_projection` and `null_assignment_source` (Z6b); function calls, routines, triggers and views are facts, and only the closed session-change list (`set_config`) is a prohibited effect (Z6c); `UPDATE`/`DELETE` without `WHERE` is the only unrestricted-write check, with no three-valued predicate analysis (Z6d); the pinned settings are required and a declared non-default is `unsupported` (Z6e); template and corpus results are evidence only (Z6f); a batch passes when every statement passes, `SQLS_MULTISTATEMENT` is retired, and transaction control and savepoints are allowed (Z6g); row locks and data-modifying CTEs are facts (Z6h); the REST API analyzes the text it executes (Z6i); an unbound placeholder rejects and pattern matches are advisory (Z6j). [CRUD profile v2](../../../../dialect-parser/crud-security-profile.md)
- Dropped: REQ-08, REQ-09 — retired by Decision Z6c (2026-12-14); REQ-14 reports function calls as facts. The IDs stay reserved and are never reused.
- Decision: 2026-12-15 (user, Decision Z7 — extensible dialect compiler front-end framework). PostgreSQL is a vendor-backed package: libpg_query through Npgquery behind `IDialectFrontEnd` and `IIrMapper`, plus our own PostgreSQL lexer on LexerKit for the head classifier and the `IPlaceholderRewriter` (`@name`→`$n`), differential-tested against libpg_query. Core, the evaluator and the conformance kit come from epic-sql-analysis-framework. [Compiler design](../../../../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7)
- Decision: 2026-12-15 (product owner, ticket pass for Decision Z7). Story 1 no longer builds Core; story 3 supplies the PostgreSQL rules and decision goldens instead of the evaluator; new spike 5 re-checks the Npgquery baseline and new story 6 builds the own lexer and rewriter. Build order: 5, 1, 6, 2, 3, 4.
- Decision: 2026-12-15 (architect R&D, Decision Z7). The rewriter's statement boundaries are the top-level `;` tokens of the own lexer; after the rewrite they must equal libpg_query's statement spans of the rewritten text, otherwise the result is `unsupported` (REQ-22).
- ~~Waits on epic-sql-analysis-framework story 1 (story 1 here), story 3 (story 6), story 2 (story 3) and story 4 (story 4) because: the package consumes the contracts, registry, Toolkit, evaluator and conformance kit. Standalone boards cannot declare cross-epic `after`; verify each is merged before starting.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared per story in [tickets/tickets.toml](tickets/tickets.toml): story 1 `after: [5, "1.1"]`, story 6 `after: [5, 1, "1.3"]`, story 3 `after: [2, "1.2"]`, story 4 `after: [3, 6, "1.4"]`.
- Assumption: effort 2–3 person-weeks for the libpg_query wrap plus 2–3 person-weeks for the own lexer and rewriter, from the dialect compiler research §7. **Confidence: low (order of magnitude).**
- Open question: Is Npgquery 1.2.0 a PostgreSQL 18 build, and does any .NET libpg_query wrapper expose scanner tokens? Spike 5 answers it before story 1 (research open questions 4 and 5).
- Decision (R&D, 2026-12-15): spike 5 is time-boxed to 1 working day. If Npgquery lacks PostgreSQL 18 support or scanner access, the spike records the fallback: a pinned libpg_query build or option B for this package ([compiler design](../../../../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7)). Story 1 maps an Npgquery `Error` to `parse_rejected` and malformed managed input to `invalid`, per the [API contract](../../../../dialect-parser/api-contract.md#report-status-and-coverage).
- Dropped: REQ-04, REQ-05, REQ-10, REQ-11, REQ-15, REQ-16 — retired by Decision Z7 (2026-12-15); the evaluator requirements continue in epic-sql-analysis-framework. The IDs stay reserved and are never reused.
