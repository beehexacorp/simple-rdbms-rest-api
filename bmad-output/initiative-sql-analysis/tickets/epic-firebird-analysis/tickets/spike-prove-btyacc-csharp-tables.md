---
id: 4
type: spike
title: "Prove the btyacc to C# parser table build"
parent: "epic-firebird-analysis"
covers: []
okrs: []
invariants: []
context: ["simple-rdbms-rest-api/dialect-parser/compiler-design.md", "simple-rdbms-rest-api/dialect-parser/frontend-algorithm.md"]
after: []
status: dropped
refined: false
hitl: false
risk: low
---

# Prove the btyacc to C# parser table build

> **Dropped 2026-12-15 by Decision Z7 (user); kept for history, not normative.** Firebird no longer ports `parse.y`: the package is our own parser on the Toolkit ([grammar sources](../../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8)). The btyacc-table approach, the C# backtracking driver and conflict parity are removed; E1–E6 replace them. No source code is copied from `parse.y`, `parse-conflicts.txt` or btyacc output generated from them (grammar-source rule, Decision Z8). Spike 7 (effort calibration) takes this spike's place in build order. Everything below is the superseded text.

## Description

Answer, in a time-boxed spike, whether btyacc's generated tables for the pinned `parse.y` convert to C# and run under a C# port of btyacc's backtracking driver (`btyaccpa.ske`) with the upstream conflict counts. If not, choose the hand-written production-for-production fallback for story 2.

## Requirements

- WHEN btyacc runs on the pinned `parse.y` with Firebird's flags (`-l -d -S src/dsql/btyacc_fb.ske`), the spike shall record its shift/reduce and reduce/reduce counts.
- WHEN the integer tables are converted to C#, the spike shall record the conversion step and the table size.
- WHEN the C# driver prototype parses one SELECT with a trial-parse conflict, the spike shall record the reduction sequence.
- IF the conversion or the driver proves impractical, THEN the spike shall record the reason and select the hand-written fallback.

## Invariants & Boundaries

- ~~Binding invariants: `INV-5` (license boundary): this spike starts only after spike 3 records the license decision, because the converted tables derive from `parse.y`.~~
- Must not change: btyacc's conflict resolution; no plain LALR(1) generator replaces it.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| Conflict counts | btyacc on the pinned tag | Counts equal that tag's `parse-conflicts.txt` (`master` on 2026-12-14: 167 shift/reduce, 10 reduce/reduce) | Spike note |
| Driver prototype | One SELECT that needs a trial parse | Accepted with the recorded reduction sequence | Spike note |
| Fallback | Conversion impractical | Reason recorded; story 2 takes the hand-written port | Spike note |

Verify: Read the spike note: it states the chosen path (generated tables or hand-written port) with the evidence above.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-firebird-analysis/epic-firebird-analysis.md
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, section Firebird grammar port
- algorithm — simple-rdbms-rest-api/dialect-parser/frontend-algorithm.md, backtracking LR engine
- upstream — https://github.com/FirebirdSQL/firebird/tree/master/extern/btyacc

## Notes

- Decision: 2026-12-14 (Decision Z6a, architect R&D). Generated btyacc tables plus a C# port of the backtracking driver is the preferred path; the hand-written port with explicit backtracking at each listed conflict is the fallback.
- Open question: Which release tag is pinned? It follows the SQL Account Firebird version (epic open question); the spike may use the `v3.0` line provisionally and re-run when the tag is fixed.
- Dropped: 2026-12-15 (Decision Z7). The spike is not run; its id 4 stays reserved.
