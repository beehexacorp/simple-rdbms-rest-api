---
id: 6
type: story
title: "Qualify the Firebird adapter"
parent: "epic-firebird-analysis"
covers: ["REQ-17", "REQ-18"]
okrs: []
invariants: ["INV-1", "INV-2"]
context: ["simple-rdbms-rest-api/dialect-parser/adapter-conformance.md"]
after: [5, "1.4"]
refined: false
hitl: true
risk: high
---

# Qualify the Firebird adapter

## Description

Publish the Firebird qualification manifest from offline evidence produced by the shared conformance kit (epic-sql-analysis-framework story 4), and add an engine prepare comparison when the user designates a real-DB test on a DevOps-provided Firebird database. A reviewer approves the golden expectations. Since Decision Z7 the manifest records the server version, the Language Reference edition and E1–E6 instead of a grammar tag and conflict counts (Decision Z8 removed the provenance table and approval reference).

## Requirements

- **REQ-17 — Offline qualification.** WHEN the offline suite completes, the harness shall record the server version, Language Reference edition, E1–E6 and golden results.
- WHEN the manifest records E1–E6, it shall give corpus size, source and engine build for each agreement.
- IF any critical golden yields `allow_candidate` against expectation, THEN the harness shall withhold the supported profile claim.
- **REQ-18 — Engine comparison.** WHEN the user designates the real-DB test on a DevOps-provided Firebird database, the harness shall record server version and per-case prepare agreement.
- WHEN the real-DB test ends, the harness shall remove every object it created and report the removal.
- IF no real-DB test was designated, THEN the manifest shall mark engine parity as unverified.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline), `INV-2` (no silent success)
- Must not change: the real-DB test is opt-in (`[Trait("Category","RealDb")]`), skipped by default, and never blocks the offline claim.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-17 | Full offline suite | Manifest with server version, Language Reference edition, E1–E6 with corpus size and source, golden results and reviewer sign-off; zero unexpected allows | Manifest review |
| REQ-18 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`, runs only when the user provides a DevOps environment and designates the test): prepare each golden and compare the statement type | Server version, per-case agreement; every object the test created is removed and the removal is reported (for example a catalog query showing no test table remains) | Real-DB test (opt-in) |
| REQ-18 | No designated environment | Engine parity marked unverified | Manifest review |

Verify: Open the qualification manifest and confirm each row above with exact server version, Language Reference edition and driver version.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-firebird-analysis/epic-firebird-analysis.md, section Requirements
- conformance — simple-rdbms-rest-api/dialect-parser/adapter-conformance.md, section Qualification for Firebird
- real-DB claims — simple-rdbms-rest-api/bmad-output/initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md

## Notes

- HITL step: a reviewer who did not author the goldens approves them; the user designates the real-DB test and DevOps provides the database.
- Waits on: spike 1 for the prepare comparison row, because prepare is used as an oracle only after spike 1 shows it has no side effects; without spike 1 the row stays unverified and the offline claim proceeds.
- Decision: 2026-12-15 (user, Decision Z7). ~~The manifest records the grammar tag, conflict counts and license decision.~~ The Language Reference edition and E1–E6 replace them; ~~the provenance table, the clean-room approval~~ removed by Decision Z8 (2026-12-15). Until the designated `RealDb` rows run, the claim "same CRUD language as Firebird 3.0" stays unverified; the offline claim proceeds.
- ~~Waits on epic-sql-analysis-framework story 4 because: the conformance kit and manifest fields come from it. Standalone boards cannot declare cross-epic `after`; confirm it is merged first.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [5, "1.4"]` (framework story 4).
