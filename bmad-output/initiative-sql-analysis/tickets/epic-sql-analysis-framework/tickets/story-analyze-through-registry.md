---
id: 1
type: story
title: "Analyze through the dialect registry and pipeline"
parent: "epic-sql-analysis-framework"
covers: ["REQ-01", "REQ-02", "REQ-03", "REQ-04", "REQ-05", "REQ-06", "REQ-07", "REQ-08", "REQ-09", "REQ-10"]
okrs: []
invariants: ["INV-1", "INV-3", "INV-4", "INV-5"]
context: ["simple-rdbms-rest-api/dialect-parser/compiler-design.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/analysis-contract.md"]
after: []
refined: true
hitl: false
risk: high
---

# Analyze through the dialect registry and pipeline

## Description

A caller calls the public façade `ISqlAnalyzer.Analyze` with an `AnalysisRequest` that declares a `DialectId(family, version, settings)`. Core resolves one dialect package through `IDialectRegistry` (keyed DI on the family), runs the pipeline (validate → optional rewrite → parse → map to IR → facts → report) and materializes the `AnalysisReport` from the shared closed IR. This story delivers `Beehexa.SqlSecure.Abstractions` (contracts, `DialectId`, `SourceText`, `Token`, `SyntaxResult`, IR types and the interfaces of the [extension points](../../../../../dialect-parser/compiler-design.md#extension-points)) and the registry, pipeline and façade in `Beehexa.SqlSecure.Core`. It is proven with a test package in the test project; the PostgreSQL package (epic-postgresql-analysis story 1) is the first production consumer.

## Requirements

- **REQ-01 — Public façade.** WHEN a caller calls `ISqlAnalyzer.Analyze` with an `AnalysisRequest`, Core shall return one `AnalysisReport` materialized from the resolved package's IR.
- **REQ-02 — Registry resolution.** WHEN a request declares a `DialectId`, `IDialectRegistry` shall resolve exactly one `IDialectPackage` by its family through keyed DI.
- **REQ-03 — No version fallback.** IF the `DialectId` lacks a version, or the package rejects its version or settings, THEN Core shall report `unsupported` without parsing.
- **REQ-04 — Unknown family.** IF no package is registered for the declared family, THEN Core shall report `unsupported`.
- **REQ-05 — Parse result mapping.** WHEN a front end returns `Complete`, `Failed` or `Unsupported`, Core shall report the analyzer status that the compiler design mapping table assigns.
- IF a front end throws for input, THEN Core shall report `parse_rejected` with no statement analyses.
- **REQ-06 — Unmapped native node.** IF the IR holds a `DialectNode`, THEN Core shall report that statement `partial` with `SQLS_UNKNOWN_COVERAGE` scoped to the node.
- **REQ-07 — Recognized heads.** WHEN a front end fails with recognized statement heads, Core shall report them as diagnostics with certainty `inferred`.
- **REQ-08 — Optional limits.** IF input exceeds a consumer-supplied limit, THEN Core shall report `budget_exceeded` naming the limit.
- WHEN the caller supplies no limits, Core shall pass the whole input to the package.
- IF the input has invalid encoding, THEN Core shall report `invalid` without calling the package.
- **REQ-09 — Cached singletons.** WHEN the registry resolves a `DialectId` again, the registry shall return the same front end, rules and rewriter instances.
- **REQ-10 — Package registration.** WHEN a host calls a package's `AddSqlSecure<Dialect>()` method, the method shall register that package as a keyed singleton by family name.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-3` (dialect-agnostic Core), `INV-4` (immutable shared state), `INV-5` (no version guess)
- Must not change: the public report shape of the [API contract](../../../../../dialect-parser/api-contract.md); packages never build report JSON.
- Boundary: the IR is a closed set of fact kinds; a native node with no mapping is a `DialectNode`.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01, REQ-02 | Test package `testsql` registered; `Analyze` with `DialectId("testsql", 1.0, defaults)` and a two-statement input | One report with two statement analyses, spans in UTF-8 bytes, status `complete` | Story1 slice |
| REQ-03, INV-5 | Same family with no version; with version 9.9 outside the package range; with a non-default pinned setting | `unsupported` each time; the test front end records no call | Unit test |
| REQ-04 | Family `nosuchdb` | `unsupported`; no package created | Unit test |
| REQ-05 | Test front end returns `Failed(syntax_error)`, `Failed(invalid_for_version)`, `Failed(native_failure)`, `Unsupported(reason)`; a front end that throws | `invalid` with the matching diagnostic; `invalid` with `invalid_for_version`; `parse_rejected`; `unsupported`; `parse_rejected` | Unit test per row of the mapping table |
| REQ-06 | Test mapper emits one `DialectNode` in statement 2 | Statement 2 `partial` with `SQLS_UNKNOWN_COVERAGE` and the node span; statement 1 unchanged | Unit test |
| REQ-07 | `Failed` with recognized head `DROP TABLE` | Diagnostic with certainty `inferred`; no statement analysis built from it | Unit test |
| REQ-08 | Input one byte over a supplied byte limit; no limits on a large input; invalid UTF-8 | `budget_exceeded` naming the byte limit; full analysis; `invalid`, package not called | Unit test |
| REQ-09, INV-4 | Resolve the same `DialectId` twice; 10,000 parallel `Analyze` calls | Same instances; reports identical to a serial run | Concurrency test |
| REQ-10 | `services.AddSqlSecureTestSql()` | Keyed singleton `testsql` resolvable through `IDialectRegistry` | Unit test |
| INV-3 | Build Abstractions and Core | No project or type reference to any `Dialect.*` package | Build check |
| INV-1 | Run the slice with networking disabled | Every row passes; no database fixture | Isolated test run |

Verify: Run the Story1 slice of the Core test project offline; every row passes with the test package only.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-analysis-framework/epic-sql-analysis-framework.md, section Requirements
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections Components, Runtime selection, Contracts and parse results, Extension points
- contract — simple-rdbms-rest-api/dialect-parser/api-contract.md, sections Request fields, Report status and coverage
- facts — simple-rdbms-rest-api/dialect-parser/analysis-contract.md

## Notes

- Decision: 2026-12-15 (user, Decision Z7). This story replaces the "shared Core request/report contract" part of the former epic-postgresql-analysis story 1. The PostgreSQL package is the first production consumer; the contracts can still change until story 5 freezes them.
- Decision: 2026-12-11 (decision A, no library limits). The library sets no default or mandatory limit; a consumer may pass optional limits per request; cancellation stays supported.
- Assumption: the test package `testsql` lives only in the test project and reuses the Toolkit test grammar once story 3 delivers it; until then a hand-written test front end returns fixed `SyntaxResult` values.
- High-risk extra check: assert that no type in Abstractions or Core has a name or namespace containing a dialect family name.
