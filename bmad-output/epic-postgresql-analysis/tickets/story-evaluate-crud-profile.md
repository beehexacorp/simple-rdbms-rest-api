---
id: 3
type: story
title: "Evaluate the strict CRUD profile"
parent: "epic-postgresql-analysis"
covers: ["REQ-04", "REQ-10", "REQ-05", "REQ-11"]
invariants: ["INV-1", "INV-2"]
context: ["simple-rdbms-rest-api/dialect-parser/postgresql-profile-v1.md", "simple-rdbms-rest-api/dialect-parser/api-contract.md", "simple-rdbms-rest-api/dialect-parser/crud-security-profile.md", "simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md"]
after: [2]
refined: true
hitl: false
risk: high
---

# Evaluate the strict CRUD profile

## Description

Deliver the shared pure strict CRUD evaluator with stable reason codes, positional `$n` binding evidence and separate injection and fingerprint evidence. SQL Server and SAP epics reuse this evaluator.

## Requirements

- **REQ-04 — CRUD decisions.** WHEN the profile receives a report, the evaluator shall apply reject and indeterminate precedence using stable reason codes.
- **REQ-10 — Positional binding.** WHEN binding evidence is supplied, the evaluator shall match each `$n` placeholder to the parameter at ordinal position n.
- **Missing binding.** IF authoritative binding evidence lacks a parameter for a `$n` placeholder, THEN the evaluator shall reject with an unbound reason.
- **Inline literal.** IF a report contains an inline value literal, THEN the evaluator shall reject with an inline-value reason.
- **REQ-05 — Injection evidence.** WHEN pattern or provenance evidence is supplied, the analyzer shall report the matching evidence state and score availability.
- **REQ-11 — Optional fingerprint.** WHEN a template fingerprint is supplied, the analyzer shall report its match as evidence without changing the policy decision.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (no silent success)
- Must not change: the evaluator reads only the shared report; no dialect types.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-04 | Each CRUD-oracle vector | Exact decision and reason set; DDL beats unknown binding | Story3 slice |
| REQ-10 | `$1,$2` with two authoritative ordered parameters | Binding verified | Unit test |
| REQ-10 | `$3` with two parameters, authoritative | `reject` unbound | Unit test |
| INV-2 | Author claim, stale or mismatched evidence; unknown function | `indeterminate` | Unit test |
| REQ-04 | Eligible report with current synthetic catalog and binding | `allow_candidate` | Unit test |
| REQ-05 | Absent, aligned, departed, unresolved evidence | API assessment state; pattern match stays suspicion; score unavailable | Unit test |
| REQ-11 | Fingerprint match and mismatch on same report | Evidence differs; decision identical | Unit test |

Verify: Run the Story3 slice; every CRUD-oracle vector matches decision and reasons.

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-postgresql-analysis/epic-postgresql-analysis.md, section Requirements
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-03, PRD-04
- profile — simple-rdbms-rest-api/dialect-parser/crud-security-profile.md

## Notes

- High-risk extra check: mutate each oracle allow case by one prohibited feature and confirm none stays `allow_candidate`.
