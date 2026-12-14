---
type: epic
title: PostgreSQL SQL analysis
invariants: [INV-1, INV-2, INV-3, INV-4]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/spec-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md
refined: true
risk: high
---

# PostgreSQL SQL analysis

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

## Description

This epic delivers the PostgreSQL 18.6 adapter (Npgquery 1.2.0, libpg_query 18.1.0) and the shared Core it is first built on: the report contract, optional consumer-supplied limits (no defaults), versioned function allowlist format and the pure strict CRUD evaluator. The SQL Server and SAP SQL Anywhere epics reuse this Core unchanged and add only their dialect adapters.

## Outcome

A caller gets an offline structured report and a separate strict CRUD decision for PostgreSQL 18.6, through a shared Core that the SQL Server and SAP SQL Anywhere epics reuse.

## Invariants

- **INV-1 — Offline.** The analysis API shall perform no SQL execution or implicit network I/O.
- **INV-2 — No silent success.** IF a required fact is unresolved, THEN the strict evaluator shall withhold an allow candidate.
- **INV-3 — Parser error is failure.** IF Npgquery returns an `Error` result, THEN the adapter shall report a typed parse failure.
- **INV-4 — Stateless singleton.** The adapter shall use one parser instance per process without locks and keep all request state in per-request storage.

## Requirements

- **REQ-01 — Parser report.** WHEN SQL matches the qualified PostgreSQL grammar, the adapter shall report every parsed root and supported nested block.
- **REQ-02 — Incomplete input.** IF parsing, grammar coverage or required settings are incomplete, THEN the analyzer shall report the typed failure.
- **REQ-07 — Optional limits.** IF input exceeds a consumer-supplied byte, AST-depth or node-count limit, THEN the analyzer shall report `budget_exceeded`.
- **REQ-03 — Semantic facts.** WHEN an AST is available, the analyzer shall report action, target, scope, predicate, direct effects, placeholders and effective limit evidence.
- **REQ-08 — Function allowlist.** WHEN a function call appears, the analyzer shall classify it against the versioned PostgreSQL 18.6 allowlist of built-in non-writing functions.
- **REQ-09 — Unknown function.** IF a called function is outside the allowlist, THEN the analyzer shall report unknown effect coverage for that call.
- **REQ-04 — CRUD decisions.** WHEN the profile receives a report, the evaluator shall apply reject and indeterminate precedence using stable reason codes.
- **REQ-10 — Positional binding.** WHEN binding evidence is supplied, the evaluator shall match each `$n` placeholder to the parameter at ordinal position n.
- **REQ-05 — Injection evidence.** WHEN pattern or provenance evidence is supplied, the analyzer shall report the matching evidence state and score availability.
- **REQ-11 — Optional fingerprint.** WHEN a template fingerprint is supplied, the analyzer shall report its match as evidence without changing the policy decision.
- **REQ-06 — Qualification.** WHEN the qualification suite completes, the test harness shall record the exact environment, fixture results and excluded capabilities.
- **REQ-12 — Template distribution.** WHEN the 1,702 HexaSync template inputs are analyzed, the test harness shall record their decision distribution as information.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | Product trace |
|---|---|---|---|---|
| [1. Parse SQL offline](tickets/story-parse-postgresql.md) | Shared Core request/report contract plus PostgreSQL parse with optional consumer limits | REQ-01, REQ-02, REQ-07 | INV-1, INV-3, INV-4 | PRD-01 |
| [2. Report query facts](tickets/story-report-query-facts.md) | Facts, pagination and function allowlist | REQ-03, REQ-08, REQ-09 | INV-1, INV-4 | PRD-02, PRD-06, PRD-07 |
| [3. Evaluate the CRUD profile](tickets/story-evaluate-crud-profile.md) | Shared strict evaluator, `$n` binding and evidence | REQ-04, REQ-10, REQ-05, REQ-11 | INV-1, INV-2 | PRD-03, PRD-04 |
| [4. Qualify PostgreSQL](tickets/story-qualify-postgresql.md) | Qualification manifest and template distribution | REQ-06, REQ-12 | INV-1, INV-2 | PRD-05 |

## Done when

- The shared Core (report contract, optional limits, allowlist format, strict evaluator) builds on .NET 8 with no PostgreSQL dependency, ready for the SQL Server and SAP epics to reuse.
- The pinned adapter produces the shared report through its public API; an Npgquery `Error` result never yields success (INV-3).
- Regression tests cover valid CRUD, nested scopes, syntax errors, consumer-supplied limits, unlimited deep input, allowlisted, unknown and writing functions, `$n` binding and each mandatory profile prohibition.
- Qualification records no false allows on the required critical cases and documents unresolved coverage (INV-2).
- The 1,702-template decision distribution is published as information, never a pass threshold.

## Boundaries

- The [PostgreSQL v1 implementation profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-profile-v1.md) pins engine, parser, driver, settings, supported syntax and limits.
- Non-goal: named marker rewriting, planner adapter, SQL Server and SAP adapters, REST API wiring (PRD-08) and HexaSync template changes.
- Touch point: shared Core contract and evaluator — reused unchanged; consumers: epic-sql-server-analysis, epic-sql-anywhere-analysis.
- Measured baselines are informational, not a service p95: full analysis p50 159 µs / p95 640 µs / p99 1.37 ms, 21.5 KB per call.

## References

- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-01..PRD-07
- spec — simple-rdbms-rest-api/bmad-output/spec-v1.md
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section 2 and Decisions
- probe — simple-rdbms-rest-api/bmad-output/research-sql-safety/postgresql-18.6-probe/README.md

## Notes

- Decision: 2026-12-10. Story 2 consumes the parser output and source ranges owned by story 1.
- Decision: 2026-12-10. Story 3 uses the fact and coverage contracts produced by story 2.
- Decision: 2026-12-10. Story 4 qualifies the public parser, fact analysis and evaluator together after story 3.
- Decision: 2026-12-11. Keep the strict CRUD profile; inline literals are rejected. HexaSync templates are reference input only; their decision distribution is information, never a pass threshold; no template change in this phase.
- Decision: 2026-12-11. Functions use a versioned per-dialect allowlist of built-in non-writing functions, each entry citing its official source and dialect version; others yield indeterminate coverage (PRD-07).
- Decision: 2026-12-11. Parsers are singletons without locks; request state is per-request.
- Decision: 2026-12-11 (decision A, no library limits). The analyzer library sets no default or mandatory input-byte, AST-depth or node-count limit. A consumer may pass optional limits per request; without them the whole input is analyzed. AST traversal is iterative, and a native parser failure on extreme input is a typed parse failure. Cancellation stays supported.
- Decision: 2026-12-11. A parser error result (Npgquery `Error` string) is a typed parse failure, never success.
- Decision: 2026-12-11. The template fingerprint is optional evidence only, never a gate (PRD-04).
- Decision: 2026-12-11. This epic owns the shared Core; SQL Server and SAP epics reuse it.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL or parsed facts against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. A claim that still needs a real database is listed in the [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never blocks a story. See the [spine testing policy](../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (Decision O4, user). SQL Safety order is PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → other Linux-installable engines in the PRD list (none today) → SQL Server 2008 / 2008 R2; Oracle ignored for now. This epic is first: story 1 builds the shared Core with the PostgreSQL adapter, and the Firebird, SAP SQL Anywhere and SQL Server analysis epics reuse that Core unchanged. The data gateway keeps the O1 order (Firebird first). See the [dialect roadmap](../dialect-roadmap-v1.md).
- Decision: Deferred and ignored (user decision 2026-12-14); not scheduled, kept for reference.
- Decision: 2026-12-14 (user, Decision Z1): not deferred. SQL Analysis is a separate plan for the legacy SQL endpoints (SQL text to AST so security rules can inspect it), outside the data gateway plan; supersedes the deferral line above.
