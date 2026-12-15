---
type: epic
title: SQL Analysis framework (Core, Toolkit and conformance kit)
parent: initiative-sql-analysis
covers: ["PRD-01", "PRD-03", "PRD-04", "PRD-05", "PRD-09"]
okrs: []
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5, INV-6]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/spec-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md
  - simple-rdbms-rest-api/dialect-parser/compiler-design.md
  - simple-rdbms-rest-api/dialect-parser/api-contract.md
  - simple-rdbms-rest-api/dialect-parser/analysis-contract.md
  - simple-rdbms-rest-api/dialect-parser/adapter-conformance.md
  - simple-rdbms-rest-api/dialect-parser/crud-security-profile.md
  - simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md
companions:
  - simple-rdbms-rest-api/dialect-parser/postgresql-crud-oracle.json
after: []
refined: true
risk: high
---

# SQL Analysis framework (Core, Toolkit and conformance kit)

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

## Description

Decision Z7 (user, 2026-12-15) makes SQL Analysis one framework with plug-in dialect packages. This epic builds the dialect-agnostic part: the public contracts and shared closed IR (`Beehexa.SqlSecure.Abstractions`), the dialect registry, analysis pipeline, report materialization, public façade `ISqlAnalyzer` and the CRUD profile v2 evaluator (`Beehexa.SqlSecure.Core`), the reusable lexer and parser machinery (`Beehexa.SqlSecure.Syntax`, the Toolkit) and the test-only conformance kit (`Beehexa.SqlSecure.Core.Conformance`). The PostgreSQL package is the first consumer and the Firebird package is the first own-parser consumer; the contracts freeze after Firebird. The authoritative design is the [compiler design](../../../../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7). Package names are proposals.

## Outcome

A dialect package author adds a dialect, or a version of a dialect, as one registered package that passes the shared conformance kit, with no change to Core, the evaluator or the REST API consumer (PRD-09).

## Invariants

- **INV-1 — Offline.** Core, the Toolkit and the default conformance run shall perform no SQL execution or implicit network I/O.
- **INV-2 — No silent success.** IF a required fact is unresolved, THEN the evaluator shall withhold an allow candidate.
- **INV-3 — Dialect-agnostic Core.** Core and the evaluator shall reference no dialect package type and hold no per-dialect branch.
- **INV-4 — Immutable shared state.** The registry shall share only immutable front ends, `LexerSpec` and `FeatureSet` values, with tokens, stacks and trees kept per request.
- **INV-5 — No version guess.** IF a request declares no version or setting, THEN Core shall report `unsupported` and never select a default version.
- **INV-6 — Extension without modification.** Adding a dialect package or a dialect version shall change no Core, evaluator or REST API consumer file.

## Requirements

- **REQ-01 — Public façade.** WHEN a caller calls `ISqlAnalyzer.Analyze` with an `AnalysisRequest`, Core shall return one `AnalysisReport` materialized from the resolved package's IR.
- **REQ-02 — Registry resolution.** WHEN a request declares a `DialectId`, `IDialectRegistry` shall resolve exactly one `IDialectPackage` by its family through keyed DI.
- **REQ-03 — No version fallback.** IF the `DialectId` lacks a version, or the package rejects its version or settings, THEN Core shall report `unsupported` without parsing.
- **REQ-04 — Unknown family.** IF no package is registered for the declared family, THEN Core shall report `unsupported`.
- **REQ-05 — Parse result mapping.** WHEN a front end returns `Complete`, `Failed` or `Unsupported`, Core shall report the analyzer status that the compiler design mapping table assigns.
- **REQ-06 — Unmapped native node.** IF the IR holds a `DialectNode`, THEN Core shall report that statement `partial` with `SQLS_UNKNOWN_COVERAGE` scoped to the node.
- **REQ-07 — Recognized heads.** WHEN a front end fails with recognized statement heads, Core shall report them as diagnostics with certainty `inferred`.
- **REQ-08 — Optional limits.** IF input exceeds a consumer-supplied limit, THEN Core shall report `budget_exceeded` naming the limit.
- **REQ-09 — Cached singletons.** WHEN the registry resolves a `DialectId` again, the registry shall return the same front end, rules and rewriter instances.
- **REQ-10 — Package registration.** WHEN a host calls a package's `AddSqlSecure<Dialect>()` method, the method shall register that package as a keyed singleton by family name.
- **REQ-11 — Statement decisions.** WHEN the evaluator receives a report, binding evidence and `IDialectRules`, it shall decide each statement with reject-then-indeterminate precedence and stable reason codes.
- **REQ-12 — Batch decision.** WHEN every statement has a decision, the evaluator shall combine them by the profile batch table and return `statementDecisions`.
- **REQ-13 — Literal role allowlist.** IF a literal site's role and kind are outside the profile's literal role allowlist, THEN the evaluator shall reject with `SQLS_INLINE_VALUE`.
- **REQ-14 — Binding by placeholder style.** WHEN binding evidence is supplied, the evaluator shall match each placeholder by the placeholder style of the dialect rules.
- **REQ-15 — Dialect content only.** The evaluator shall read dialect-specific content only through `IDialectRules`.
- **REQ-16 — Injection evidence.** WHEN pattern or provenance evidence is supplied, the analyzer shall report the matching evidence state and score availability.
- **REQ-17 — Optional fingerprint.** WHEN a template fingerprint is supplied, the analyzer shall report its match as evidence without changing the policy decision.
- **REQ-18 — LexerKit tokens.** WHEN a package supplies a `LexerSpec`, LexerKit shall emit tokens with kind, channel and span, each character in exactly one token.
- **REQ-19 — Lexical failure.** IF LexerKit cannot match the input at a position, THEN LexerKit shall return a `lexical_error` failure at that position.
- **REQ-20 — Parser base contract.** WHEN a `RecursiveDescentParser` subclass parses input, the base shall consume input to EOF and return `Complete`, `Failed` or `Unsupported` without throwing.
- **REQ-21 — First error ends the parse.** IF the parser meets an unexpected token, THEN the base shall return `Failed` with the position and the expected-token set.
- **REQ-22 — Pratt expressions.** WHEN the base parses an expression, the Pratt engine shall build the tree from the subclass's precedence table.
- **REQ-23 — Version flags.** IF a production's `FeatureSet` flag is off for the declared version, THEN the parser shall fail with `invalid_for_version`.
- **REQ-24 — Head classifier.** WHEN a parse fails, the head classifier shall report the statement heads it finds on the code-channel tokens.
- **REQ-25 — Deep input.** WHEN deep nesting arrives without a supplied limit, the parser base shall return a result or typed failure without stack overflow.
- **REQ-26 — Golden contract.** WHEN a package test runs a golden case, the conformance kit shall compare status, statements, spans, facts, decision and reasons.
- **REQ-27 — Agreement report.** WHEN a package's conformance run completes, the kit shall report E1 to E6 with corpus size, source and engine build for each.
- **REQ-28 — Offline oracles.** WHEN a package configures an offline oracle, the kit shall compare statement kind, target, statement count, boundaries and tokens with it.
- **REQ-29 — Real-database harness.** WHEN the user designates a `RealDb` case on a DevOps-provided database, the harness shall run it and report removal of its objects.
- **REQ-30 — Default run.** WHEN the default test command runs, the kit shall skip every `RealDb` case.
- **REQ-31 — Regression guard.** WHEN a new package is registered, the kit shall report each existing package's conformance results unchanged.
- **REQ-32 — Contract freeze (moved 2026-12-15 with story 5 to [epic-sql-analysis-contract-freeze](../epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md#requirements), same id):** ~~WHEN the Firebird package passes its offline conformance run, the build shall record a public API baseline as contract version 1.0.~~
- **REQ-33 — Breaking change (moved 2026-12-15 with story 5 to [epic-sql-analysis-contract-freeze](../epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md#requirements), same id):** ~~IF a change alters the frozen API baseline without a Core contract version bump, THEN the build shall fail.~~
- **REQ-34 — Core untouched (moved 2026-12-15 with story 5 to [epic-sql-analysis-contract-freeze](../epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md#requirements), same id):** ~~IF a dialect package pull request changes a Core, evaluator or REST API file, THEN the review check shall fail.~~

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Analyze through the registry and pipeline](tickets/story-analyze-through-registry.md) | Abstractions, shared IR, registry, pipeline, report materialization and `ISqlAnalyzer`, proven with a test package | REQ-01 … REQ-10 | INV-1, INV-3, INV-4, INV-5 | — |
| **2** [Evaluate CRUD profile v2 in Core](tickets/story-evaluate-crud-profile-in-core.md) | `ICrudProfileEvaluator` driven by `IDialectRules`; 48 `crud-strict-v2` vectors | REQ-11 … REQ-17 | INV-1, INV-2, INV-3 | — |
| **3** [Build the parser Toolkit](tickets/story-build-parser-toolkit.md) | LexerKit, `RecursiveDescentParser<TFeatures>` with Pratt, head classifier and `FeatureSet`, proven on a test grammar | REQ-18 … REQ-25 | INV-1, INV-4 | — |
| **4** [Ship the conformance kit](tickets/story-ship-conformance-kit.md) | Test-only kit: golden contract, E1–E6 harness, oracle adapters and the `RealDb` harness | REQ-26 … REQ-31 | INV-1, INV-6 | — |
| ~~**5** Freeze the framework contracts~~ | Moved 2026-12-15 to [epic-sql-analysis-contract-freeze](../epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md) as story 1 ([ticket](../epic-sql-analysis-contract-freeze/tickets/story-freeze-framework-contracts.md)); id 5 stays reserved here | ~~REQ-32, REQ-33, REQ-34~~ | — | — |

PRD trace: PRD-01 (REQ-01 … REQ-10), PRD-03 (REQ-11 … REQ-15), PRD-04 (REQ-16, REQ-17), PRD-05 (REQ-26 … REQ-31), PRD-09 (REQ-02 … REQ-04, REQ-10, REQ-18 … REQ-25, REQ-27, REQ-31; REQ-32 … REQ-34 moved to the contract freeze epic). PRD-08 (REST API adoption) is outside this epic.

## Done when

- Core, Abstractions and the Toolkit build on .NET 8 with no reference to a dialect package (INV-3), and `ISqlAnalyzer.Analyze` returns a report for a registered test package without a database (INV-1).
- The evaluator returns the expected decision, reasons and statement decisions for all 48 `crud-strict-v2` vectors with dialect content supplied only through `IDialectRules` (INV-2).
- The Toolkit test grammar parses its goldens through LexerKit, the parser base and the Pratt engine, and its version goldens show `invalid_for_version`.
- The conformance kit reports E1–E6 for the test grammar package and skips `RealDb` cases in the default run.
- ~~After the Firebird package passes its offline conformance run, contract version 1.0 is recorded and the breaking-change and Core-untouched checks run in the build (INV-6).~~ Moved 2026-12-15 to the Done when of [epic-sql-analysis-contract-freeze](../epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md#done-when).

## Boundaries

- Non-goal: any dialect front end, IR mapper, dialect rules or placeholder rewriter; each dialect epic owns its package.
- Non-goal: REST API wiring (PRD-08); owner: epic-rest-api-adoption.
- Non-goal: installing or administering database servers; DevOps provides any real-database environment (Decision O2).
- Touch point: PostgreSQL package — first consumer of the contracts; owner: epic-postgresql-analysis.
- Touch point: Firebird package — first own-parser consumer of the Toolkit; the freeze waits on it; owner: epic-firebird-analysis.
- Touch point: SQL Server and SAP SQL Anywhere packages — consumers; owners: epic-sql-server-analysis, epic-sql-anywhere-analysis.

## References

- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections Framework and dialect packages, Contracts and parse results, Extension points, How to add dialect N+1, Test-oracle strategy
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section Framework and dialect packages
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-01, PRD-03, PRD-04, PRD-05, PRD-09
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md, `ISqlAnalyzer` and report status
- conformance — simple-rdbms-rest-api/dialect-parser/adapter-conformance.md
- policy — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md (CRUD profile v2)
- oracle — simple-rdbms-rest-api/dialect-parser/postgresql-crud-oracle.json (`crud-strict-v2`, 48 synthetic report vectors for every adapter)
- research — simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md, sections 7 and 8

## Notes

- Decision: 2026-12-15 (user, Decision Z7 — extensible dialect compiler front-end framework). Option C (hybrid) built on option B's architecture. Core owns the contracts, shared IR, registry, pipeline and CRUD profile v2 evaluator; the Toolkit owns the lexer and parser machinery; each dialect is one package. This epic precedes every dialect package epic. The shared Core that PostgreSQL story 1 used to build (Decision O4) is now built here.
- Decision: 2026-12-15 (product owner, ticket pass for Decision Z7). The evaluator moves here from epic-postgresql-analysis story 3, whose requirements REQ-04, REQ-05, REQ-10, REQ-11, REQ-15 and REQ-16 are retired there and continue here as REQ-11, REQ-16, REQ-14, REQ-17, REQ-12 and REQ-13.
- Decision: 2026-12-15 (architect R&D, compiler design). The contracts, IR and conformance kit are drafted with the PostgreSQL package and frozen after the Firebird package (story 5). A new IR fact kind needs a Core contract version bump; a new parser hook goes into the Toolkit with a default that leaves existing dialects unchanged.
- Assumption: effort 6–9 person-weeks for this epic, from the dialect compiler research §7. **Confidence: low (order of magnitude).** Firebird story 2 records the actual person-days of its SELECT part (spike 7 was dropped 2026-12-15); the estimate is recalibrated from that measurement before it is used for scheduling.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Real-database tests are opt-in (`[Trait("Category","RealDb")]`, skipped by default), run only on a DevOps-provided database that the user designates, and remove everything they created, with the removal reported. See the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- ~~Waits on epic-firebird-analysis stories 5 and 6 (offline part) because: story 5 freezes the contracts only after the first own-parser package proves them. Standalone boards cannot declare cross-epic `after`; verify before starting story 5.~~ Superseded 2026-12-15 (SQL Analysis initiative): story 5 moved to epic-sql-analysis-contract-freeze as story 4.1, which declares `after: ["1.4", "3.5", "3.6"]`.
- Decision: 2026-12-15 (SQL Analysis initiative restructure; for the user's confirmation). Story 5 (Freeze the framework contracts) moved with `tickets.py move` to [epic-sql-analysis-contract-freeze](../epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md) as story 1 (ref 4.1), with REQ-32 … REQ-34; id 5 stays reserved (`next_id = 6`). Reason: Firebird waits on stories 1–4 here and the freeze waits on Firebird stories 5 and 6, so the two epics would wait on each other in one initiative. This epic now ends at story 4; "story 5" in the notes above means 4.1.
- Dropped: REQ-32, REQ-33, REQ-34 — moved on 2026-12-15 with story 5 to epic-sql-analysis-contract-freeze, which declares them with the same ids. The ids stay reserved here.
- Decision (R&D, 2026-12-15): story 5's approver is the product owner (the user), recorded as a human-in-the-loop sign-off; the baseline tool is `Microsoft.CodeAnalysis.PublicApiAnalyzers` with `PublicAPI.Shipped.txt` and `PublicAPI.Unshipped.txt` per package (Abstractions, Core, Syntax). Firebird starts after stories 1–4 of this epic, not after a PostgreSQL story.
