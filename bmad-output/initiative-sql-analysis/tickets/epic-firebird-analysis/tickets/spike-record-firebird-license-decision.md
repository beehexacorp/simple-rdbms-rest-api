---
id: 3
type: spike
title: "Approve the clean-room protocol for the Firebird package"
parent: "epic-firebird-analysis"
covers: []
okrs: []
invariants: []
context: ["simple-rdbms-rest-api/dialect-parser/compiler-design.md"]
after: []
status: dropped
refined: false
hitl: false
risk: low
---

# Approve the clean-room protocol for the Firebird package

> **Dropped 2026-12-15 by Decision Z8 (user); kept for history, not normative.** The product owner rejects the clean-room approval gate: our own Firebird parser is written by us from the public Firebird Language Reference, which uses no one's copyrighted code, so there is nothing to approve. One code-review rule replaces the protocol ([grammar sources](../../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8)): write the lexer and parser ourselves from the official syntax documentation and observed engine behavior; permissive projects may be test oracles and references; copy no source code from GPL/IPL/IDPL engine sources such as `parse.y`. REQ-01 is retired; spike 7 and story 2 no longer wait on this spike. Everything below is the superseded text.

## Description

Before anyone writes a Firebird production, a human/legal reviewer approves the clean-room protocol (now [grammar sources](../../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8)) for the package `Beehexa.SqlSecure.Dialect.Firebird` (Decision Z7). Firebird's grammar `src/dsql/parse.y` is under the InterBase Public License 1.0 (IPL) and its `Parser.cpp` and `Keywords.cpp` are under the Initial Developer's Public License 1.0 (IDPL); IPL §1.9(B) would make a translation Covered Code, so this MIT-licensed repository writes its own parser from the Firebird Language Reference (Public Documentation License; paraphrased, never copied) instead. The protocol names allowed and forbidden sources, separates spec author, implementer and reviewer, requires a provenance record per production and defines the review. This spike blocks spike 7 and story 2. The file name is kept from the former license-decision spike so existing links stay valid.

## Requirements

- **REQ-01 — Clean-room approval.** WHEN a human/legal reviewer approves the Firebird clean-room protocol, the product owner shall record the dated approval in epic Notes.
- The recorded approval shall name the protocol revision, the reviewer and the people in the spec author and code reviewer roles.
- IF the reviewer rejects the protocol, THEN the product owner shall record the rejection and return the sourcing question to the architect and user.
- **INV-5 boundary.** The team shall add no Firebird production, `LexerSpec` entry or `FeatureSet` flag before the approval date.

## Invariants & Boundaries

- Binding invariants: `INV-5` (clean-room boundary)
- Must not change: the MIT license of the repository; no file from a forbidden source enters it.
- Boundary: this is not legal advice; the reviewer confirms the reading of the IPL, IDPL and Public Documentation License.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-01 | Protocol approved | Dated `Decision:` note in the epic Notes with protocol revision, reviewer name and the assigned roles | Epic review |
| REQ-01 | Protocol rejected | Dated `Decision:` note with the rejection and an architect and user hand-off | Epic review |
| INV-5 | Repository history before the approval date | No Firebird production, `LexerSpec` or `FeatureSet` file; no file from a forbidden source at any date | `git log` review |

Verify: Open the epic Notes and find the dated clean-room approval with the reviewer's name.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-firebird-analysis/epic-firebird-analysis.md, section Requirements
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, section Clean-room protocol
- research — simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md, section 6 (Licensing)
- licenses — https://firebirdsql.org/en/licensing/, https://www.firebirdsql.org/en/public-documentation-license/

## Notes

- HITL step: a human/legal reviewer approves the protocol; an agent cannot approve it.
- Decision: 2026-12-15 (user, Decision Z7). This spike changes from "Record the Firebird grammar license decision" to "Approve the clean-room protocol". The former text is kept for history below.
- Decision: 2026-12-15 (refinement state). `refined: false` until the reviewer is named and the approval is recorded.
- ~~Unknown: Who is the legal reviewer for third-party license questions?~~ Removed by Decision Z8: no legal reviewer is needed.
- ~~Open question: Does the IDPL contain the IPL's "new file" clause? The research did not read the full IDPL text (research open question 1); the reviewer answers it.~~ Removed by Decision Z8: no IPL/IDPL code is copied, so the question does not affect the plan.
- Dropped: 2026-12-15 (Decision Z8). The spike is not run; its id 3 stays reserved, and REQ-01 is retired.
- History (superseded by Decision Z7, 2026-12-15): ~~Before anyone ports Firebird's grammar, the owner and a legal reviewer decide how files derived from `parse.y` (InterBase Public License 1.0) and from `Parser.cpp` and `Keywords.cpp` (Initial Developer's Public License 1.0) are licensed and shipped next to this MIT-licensed repository. REQ-01 — License decision: WHEN the owner and legal reviewer decide how IPL- and IDPL-derived files ship, the product owner shall record it in epic Notes. The recorded decision shall name the package that holds the derived files, their license and where their source is published. IF the decision rejects porting, THEN the product owner shall record the rejection and return the grammar sourcing question to the architect. INV-5 boundary: no file derived from `parse.y`, `Parser.cpp` or `Keywords.cpp` before the decision date. Architect example, not a decision: ship the derived files in a separate package that keeps IPL/IDPL with published source.~~
