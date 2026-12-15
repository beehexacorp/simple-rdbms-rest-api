---
id: 3
type: "story"
title: "Qualify SAP SQL Anywhere"
parent: "epic-sql-anywhere-analysis"
covers: ["REQ-08", "REQ-09"]
invariants: ["INV-1", "INV-2"]
context: ["simple-rdbms-rest-api/dialect-parser/sql-anywhere-profile-v1.md", "simple-rdbms-rest-api/bmad-output/corpus/sql-anywhere/manifest.jsonl"]
after: [2]
refined: false
hitl: true
risk: "high"
---

# Qualify SAP SQL Anywhere

## Description

Record offline corpus results and exact-build differential evidence. A test-environment operator supplies the authorized SAP engine and matching ODBC client.

## Requirements

- **REQ-08 — Qualification:** WHEN a release claims support, the test harness shall record exact engine, ODBC client, settings and conformance results in the manifest.
- **REQ-09 — Template reference:** WHEN the harness runs the 10 template fixtures, it shall report their decision distribution as information without a pass threshold.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (withhold unresolved authorization)
- Must not change: HexaSync templates.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-08 | SA-R01..SA-R04 read-only probes on authorized engine | Exact build, ODBC client, options and pass/fail recorded | Operator-run harness |
| REQ-09 | 10 template fixtures | Decision counts recorded as information | Offline harness |

Verify: the conformance report lists exact versions and fixture IDs; release claims only passing combinations.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md, section Requirements

## Notes

- High risk: a release claim without exact-build evidence. Extra check: reviewer confirms manifest build strings match the operator's environment.
- Decision: 2026-12-14 (Decision N1, N4). SQL Anywhere is in the plan. `refined: false` because the engine/ODBC differential (REQ-08) has no evidence yet: no authorized SAP SQL Anywhere 17 server and matching ODBC client is installed. The engine run is a designated real-database test on a DevOps-provided environment when the user designates the test (Decision O2), tagged `[Trait("Category","RealDb")]`, skipped by default; every resource it created in that database is removed afterwards and the removal is reported. The offline REQ-09 template reference run does not wait for it, and this story never blocks stories 1 and 2.
- Decision: 2026-12-14 (Decision O2). DevOps prepares the SAP SQL Anywhere 17 environment and the user hands it over; the plan holds no install or licensing task.
