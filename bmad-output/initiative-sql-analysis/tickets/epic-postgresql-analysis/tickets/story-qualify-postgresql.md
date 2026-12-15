---
id: 4
type: story
title: "Qualify the PostgreSQL adapter"
parent: "epic-postgresql-analysis"
covers: ["REQ-06", "REQ-12"]
invariants: ["INV-1", "INV-2"]
context: ["simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/postgresql-crud-oracle.json", "simple-rdbms-rest-api/dialect-parser/postgresql-semantic-gates-v1.md", "simple-rdbms-rest-api/bmad-output/corpus/postgresql/manifest.jsonl", "simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md", "simple-rdbms-rest-api/dialect-parser/adapter-conformance.md"]
after: [3, 6, "1.4"]
refined: true
hitl: false
risk: high
---

# Qualify the PostgreSQL adapter

## Description

Record repeatable offline verification for the pinned PostgreSQL package against CRUD profile v2 through the shared conformance kit (E1–E6, Decision Z7), add version-matched engine evidence from a designated real-database test, and publish the HexaSync template decision distribution as information. The manifest names the front-end engine (`vendor`: libpg_query through the wrapper chosen by spike 5) and the oracles used.

## Requirements

- **REQ-06 — Qualification.** WHEN the qualification suite completes, the test harness shall record the exact environment, fixture results and excluded capabilities.
- **REQ-12 — Template distribution.** WHEN the 1,702 HexaSync template inputs are analyzed, the test harness shall record their decision distribution as information.
- WHEN the conformance kit completes, the test harness shall record E1 as IR-mapper coverage and E3 to E6 with corpus size, source and engine build.
- **No false allow.** IF any critical oracle case yields `allow_candidate` against expectation, THEN the test harness shall withhold the supported profile claim.
- **Asset failure.** IF a native asset, toolchain or mode fails qualification, THEN the test harness shall record the failure and withhold the claim.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (no silent success)
- Must not change: template distribution is never a pass threshold; no template edits.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-06 | Every syntax oracle record; the 48 `crud-strict-v2` vectors are taken from the framework epic's run, not repeated | Each field matches; the framework run is referenced by revision; no false allows | Full suite |
| REQ-06 | Conformance kit report for the package | E1 (IR-mapper coverage of the native node kinds the CRUD goldens reach), E3, E4 and E5 (own lexer and rewriter against libpg_query) at 100%, E6 with one major (a non-pinned major is `unsupported`) | Conformance kit |
| REQ-06 | Public gates PG-A01 to PG-A20, including PG-A18 (literal roles), PG-A19 (batches and transaction control) and PG-A20 (function-call facts, `set_config`) | Every applicable gate passes; zero unexpected allows | Full suite |
| REQ-12 | 1,702 templates in corpus manifest | Reject/indeterminate/allow counts and top reasons published as evidence only; gate unaffected | Corpus report |
| REQ-06 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): server and driver probe on the PostgreSQL database; every resource the test created is removed afterwards and the removal is reported | Actual versions, settings and read-only outcomes recorded; without the environment the row is recorded unverified | Real-DB test (opt-in) |
| REQ-06 | Deferred capability | Manifest marks not applicable | Manifest review |
| Asset failure | Broken native asset | Failure recorded; claim withheld | Negative run |

Verify: Run the full PostgreSQL test project offline; publish the machine-readable qualification result with the fixture revision, and add the probe result when the user designates the real-DB test.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-postgresql-analysis/epic-postgresql-analysis.md, section Requirements
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-05
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section 2 (baseline 76.7% reject, 1.6% indeterminate, 21.6% allow)

## Notes

- High-risk extra check: compare the published distribution against the v1 research baseline and attribute the shift to the Decision Z6 rule changes by reason code, as information only.
- Decision: 2026-12-11. Templates are reference input only; distribution is information (epic Notes).
- Decision: 2026-12-14 (user, Decision Z6f). Template and corpus results are evidence only: a template that profile v2 rejects is not a risk to the plan, and its owner fixes the query. The v1 research baseline (76.7% reject) is history.
- Decision: 2026-12-15 (user, Decision Z7). Qualification runs through the shared conformance kit from epic-sql-analysis-framework story 4 and records E1–E6; the own lexer and rewriter (story 6) are part of the qualified scope.
- ~~Waits on epic-sql-analysis-framework story 4 because: the conformance kit and its manifest come from it. Standalone boards cannot declare cross-epic `after`; confirm it is merged first.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [3, 6, "1.4"]` (framework story 4).
