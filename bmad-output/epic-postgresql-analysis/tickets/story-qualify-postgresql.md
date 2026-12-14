---
id: 4
type: story
title: "Qualify the PostgreSQL adapter"
parent: "epic-postgresql-analysis"
covers: ["REQ-06", "REQ-12"]
invariants: ["INV-1", "INV-2"]
context: ["simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/bmad-output/corpus/postgresql/manifest.jsonl", "simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md"]
after: [3]
refined: true
hitl: false
risk: high
---

# Qualify the PostgreSQL adapter

## Description

Record repeatable offline and version-matched isolated verification for the pinned profile, and publish the HexaSync template decision distribution as information.

## Requirements

- **REQ-06 — Qualification.** WHEN the qualification suite completes, the test harness shall record the exact environment, fixture results and excluded capabilities.
- **REQ-12 — Template distribution.** WHEN the 1,702 HexaSync template inputs are analyzed, the test harness shall record their decision distribution as information.
- **No false allow.** IF any critical oracle case yields `allow_candidate` against expectation, THEN the test harness shall withhold the supported profile claim.
- **Asset failure.** IF a native asset, toolchain or mode fails qualification, THEN the test harness shall record the failure and withhold the claim.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (no silent success)
- Must not change: template distribution is never a pass threshold; no template edits.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-06 | Every syntax and policy oracle record | Each field and reason matches; no false allows | Full suite |
| REQ-12 | 1,702 templates in corpus manifest | Reject/indeterminate/allow counts and top reasons published; gate unaffected | Corpus report |
| REQ-06 | Isolated server and driver probe | Actual versions, settings and read-only outcomes recorded | Probe rerun |
| REQ-06 | Deferred capability | Manifest marks not applicable | Manifest review |
| Asset failure | Broken native asset | Failure recorded; claim withheld | Negative run |

Verify: Run the full PostgreSQL test project and reproduce the probe; publish the machine-readable qualification result with the fixture revision.

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-postgresql-analysis/epic-postgresql-analysis.md, section Requirements
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-05
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section 2 (baseline 76.7% reject, 1.6% indeterminate, 21.6% allow)

## Notes

- High-risk extra check: compare published distribution against the research baseline and explain any shift over 1 point.
- Decision: 2026-12-11. Templates are reference input only; distribution is information (epic Notes).
