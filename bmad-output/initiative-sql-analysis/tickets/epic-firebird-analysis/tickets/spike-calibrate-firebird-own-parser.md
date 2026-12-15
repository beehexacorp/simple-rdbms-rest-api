---
id: 7
type: spike
title: "Calibrate the own-parser effort on a Firebird SELECT subset"
parent: "epic-firebird-analysis"
covers: []
okrs: []
invariants: ["INV-3", "INV-5"]
context: ["simple-rdbms-rest-api/dialect-parser/compiler-design.md", "simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md", "simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md"]
after: ["1.3"]
status: dropped
refined: false
hitl: false
risk: high
---

# Calibrate the own-parser effort on a Firebird SELECT subset

> **Dropped 2026-12-15 by user decision; kept for history, not normative.** The spike only produced an effort number, and its SELECT subset is the first part of story 2. Story 2 builds SELECT first, records the person-days actually spent and updates the effort assumption in the epic Notes.

## Description

The effort estimates for the framework (6–9 person-weeks) and the Firebird package (6–9 person-weeks for 3.0) are low confidence (dialect compiler research §7 and open question 7). Before they are used for scheduling, a developer builds our own Firebird SELECT subset on the Toolkit from the Firebird Language Reference 3.0 and measures the effort in person-days. The subset becomes the start of story 2 if it passes review. ~~This spike runs only after spike 3 records the clean-room approval.~~ (Decision Z8: no approval gate; the spike starts right after epic-sql-analysis-framework stories 1–4.)

## Requirements

- WHEN the developer writes the subset, the spike shall cover single-table and joined SELECT, `FIRST`/`SKIP`, `ROWS`, `OFFSET`/`FETCH`, `WHERE`, `ORDER BY` and dialect 3 quoting.
- WHEN the subset is done, the spike shall record person-days spent, productions written, goldens written and E1 rule coverage of the subset.
- WHEN the measurements are recorded, the spike shall record recalibrated Firebird and framework estimates with the method used.
- IF the subset parser needs a Toolkit hook that is missing, THEN the spike shall record the hook for the framework epic.

## Invariants & Boundaries

- Binding invariants: `INV-3` (parser error is failure), `INV-5` (own code): the subset is written from the Language Reference, and no source code is copied from GPL, IPL or IDPL engine sources.
- Must not change: Core and the Toolkit; a needed hook is recorded, not added in this spike.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| Subset | Language Reference SELECT goldens for the listed clauses | Each golden parses to EOF with exact spans; a malformed SELECT returns `Failed` | Spike test run |
| Measurement | Time log of the spike | Person-days, production count, golden count, E1 coverage | Spike note |
| Calibration | Measurements | Recalibrated estimates for Firebird 3.0 and the framework, marked with their basis | Spike note and epic Notes |

Verify: Read the spike note and the epic Notes; they record the person-days and the recalibrated estimates.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-firebird-analysis/epic-firebird-analysis.md, section Notes
- roadmap — simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md, section Effort estimates (Decision Z7)
- research — simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md, section 7 and Open question 7
- language — https://firebirdsql.org/file/documentation/html/en/refdocs/fblangref30/firebird-30-language-reference.html

## Notes

- Decision: 2026-12-15 (user, Decision Z7; product owner ticket pass). New spike: the first own-parser spike (Firebird SELECT subset, measured in person-days) calibrates every effort row of the dialect roadmap.
- Decision: 2026-12-15 (refinement state). `refined: false` with the rest of this epic until the user approves its Requirements and Verification and sets the time box; ~~it is also blocked by spike 3's human/legal approval~~ (removed by Decision Z8).
- Decision: 2026-12-15 (user, Decision Z8). Spike 3 is dropped, so `after` is empty: the spike starts right after epic-sql-analysis-framework stories 1–4. The provenance-record requirement and its verification row are removed; the grammar-source rule is checked in normal code review.
- ~~Waits on epic-sql-analysis-framework story 3 because: the subset is written on the Toolkit's LexerKit and parser base. Standalone boards cannot declare cross-epic `after`; confirm it is merged first.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: ["1.3"]` on this dropped spike (framework story 3).
- Open question: What time box does the user set for this spike? No estimate is given.
