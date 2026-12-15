---
id: 4
type: story
title: "Ship the conformance kit"
parent: "epic-sql-analysis-framework"
covers: ["REQ-26", "REQ-27", "REQ-28", "REQ-29", "REQ-30", "REQ-31"]
okrs: []
invariants: ["INV-1", "INV-6"]
context: ["simple-rdbms-rest-api/dialect-parser/adapter-conformance.md", "simple-rdbms-rest-api/dialect-parser/compiler-design.md"]
after: [2, 3]
refined: true
hitl: false
risk: high
---

# Ship the conformance kit

## Description

Every dialect package test project references one test-only kit, `Beehexa.SqlSecure.Core.Conformance`. It holds the shared golden contract, the E1–E6 agreement harness ([test-oracle strategy](../../../../../dialect-parser/compiler-design.md#test-oracle-strategy)), the oracle adapter interface for offline oracles (vendor parsers, permissive grammars) and the opt-in `RealDb` harness for DevOps-provided databases. It is proven on the Toolkit test grammar package from story 3 and the evaluator from story 2. A package's qualification manifest is built from the kit's report.

## Requirements

- **REQ-26 — Golden contract.** WHEN a package test runs a golden case, the conformance kit shall compare status, statements, spans, facts, decision and reasons.
- **REQ-27 — Agreement report.** WHEN a package's conformance run completes, the kit shall report E1 to E6 with corpus size, source and engine build for each.
- WHEN a package is vendor-backed, the kit shall report E1 as IR-mapper coverage of the native node kinds the CRUD goldens reach.
- **REQ-28 — Offline oracles.** WHEN a package configures an offline oracle, the kit shall compare statement kind, target, statement count, boundaries and tokens with it.
- **REQ-29 — Real-database harness.** WHEN the user designates a `RealDb` case on a DevOps-provided database, the harness shall run it and report removal of its objects.
- The harness shall read connection details only from the environment the user provides, never from a tracked file.
- **REQ-30 — Default run.** WHEN the default test command runs, the kit shall skip every `RealDb` case.
- **REQ-31 — Regression guard.** WHEN a new package is registered, the kit shall report each existing package's conformance results unchanged.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline default run), `INV-6` (extension without modification)
- Must not change: AGENTS.md HARD RULES — databases come only from DevOps, `RealDb` tests are opt-in (`[Trait("Category","RealDb")]`) and their cleanup is reported.
- Boundary: oracles run only in tests, never on the request path; the kit is not shipped in production packages.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-26 | A golden whose expected span is off by one byte | The kit fails the case and names the field | Kit self-test |
| REQ-27 | Kit run on the test grammar package | Report with E1 rule coverage, E2–E5 agreement counts and E6 version goldens, each with corpus size and source | Kit self-test |
| REQ-28 | A fake oracle that disagrees on statement count for one input | One structural disagreement reported with the input id | Kit self-test |
| REQ-29 | A `RealDb` case with a fake database handle that creates a table and a schema | The harness drops both and reports the removal with a catalog check result | Kit self-test with a fake handle |
| REQ-30 | `dotnet test` with default settings | Every `RealDb` case skipped; no connection attempted | Test run |
| REQ-31 | Register a second test package beside the first | The first package's report is byte-identical to its earlier report | Kit self-test |
| INV-1 | Default run with networking disabled | Every non-`RealDb` case passes | Isolated test run |

Verify: Run the kit self-tests on the test grammar package offline; every row passes and every `RealDb` case is skipped.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-analysis-framework/epic-sql-analysis-framework.md, section Requirements
- conformance — simple-rdbms-rest-api/dialect-parser/adapter-conformance.md, sections Required interface capability manifest, Goldens and result assertions
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, section Test-oracle strategy
- policy — simple-rdbms-rest-api/AGENTS.md, HARD RULES on DevOps databases and cleanup

## Notes

- Decision: 2026-12-15 (user, Decision Z7). E1–E6 are the acceptance evidence for every package; for own parsers the claim "same CRUD language as engine Y version Z" also needs the designated `RealDb` rows.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). A real-database test runs only when the user provides a DevOps environment and designates the test, and removes everything it created; this story runs no real database.
- Open question: Does a .NET libpg_query wrapper expose the scanner tokens for the PostgreSQL E5 oracle? epic-postgresql-analysis spike 5 answers it; this kit only defines the oracle adapter interface.
