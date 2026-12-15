---
id: 1
type: story
title: "Freeze the framework contracts"
parent: epic-sql-analysis-contract-freeze
covers: ["REQ-32", "REQ-33", "REQ-34"]
okrs: []
invariants: ["INV-3", "INV-6"]
context: ["simple-rdbms-rest-api/dialect-parser/compiler-design.md", "simple-rdbms-rest-api/bmad-output/architecture-v1.md"]
after: ["1.4", "3.5", "3.6"]
refined: false
hitl: true
risk: medium
---

# Freeze the framework contracts

## Description

After the Firebird package, the first own-parser package, passes its offline conformance run, the architect proposes contract version 1.0 of ~~Abstractions, the shared IR and the conformance kit~~ the public API of Abstractions (which holds the shared IR), Core and Syntax, and the product owner (the user) approves it as a human-in-the-loop sign-off. The build then records the public API baseline with `Microsoft.CodeAnalysis.PublicApiAnalyzers` and guards it, so later dialect packages extend the framework without changing Core (PRD-09).

## Requirements

- **REQ-32 — Contract freeze.** WHEN the Firebird package passes its offline conformance run, the build shall record a public API baseline as contract version 1.0.
- ~~WHEN the user approves the baseline, the product owner shall record the dated approval in the epic Notes.~~
- WHEN the product owner approves the baseline, the epic Notes shall record the dated human-in-the-loop sign-off.
- Each of Abstractions, Core and Syntax shall reference `Microsoft.CodeAnalysis.PublicApiAnalyzers` and hold `PublicAPI.Shipped.txt` and `PublicAPI.Unshipped.txt`.
- WHEN the product owner approves contract 1.0, the implementer shall move each approved entry from `PublicAPI.Unshipped.txt` to `PublicAPI.Shipped.txt`.
- **REQ-33 — Breaking change.** IF a change alters the frozen API baseline without a Core contract version bump, THEN the build shall fail.
- IF a public symbol is absent from the baseline (RS0016) or an entry has no symbol (RS0017), THEN the build shall fail.
- **REQ-34 — Core untouched.** IF a dialect package pull request changes a Core, evaluator or REST API file, THEN the review check shall fail.

## Invariants & Boundaries

- Binding invariants: `INV-3` (dialect-agnostic Core), `INV-6` (extension without modification)
- Must not change: package behavior; the freeze records and guards contracts only.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-32 | Build after approval | `PublicAPI.Shipped.txt` for Abstractions (with the IR), Core and Syntax labeled contract 1.0, an empty `PublicAPI.Unshipped.txt` in each, and the product owner's dated sign-off in the epic Notes (~~API baseline files for Abstractions, IR and the kit~~) | Build check and epic review |
| REQ-33 | A test branch that renames one public IR member without a version bump | Build fails with RS0016 and RS0017 as errors and names the member | Build check |
| REQ-34 | A test pull request that adds a dialect package and edits one Core file | Review check fails and names the file | CI check |

Verify: Open the API baseline and the epic Notes approval, then confirm the two failing checks on their test branches.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections How to add dialect N+1, Extension points
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section Framework and dialect packages (contract freeze)

## Notes

- HITL step: the architect proposes the baseline and the product owner (the user) approves contract version 1.0 as a human-in-the-loop sign-off; an agent cannot approve it.
- ~~Waits on epic-firebird-analysis stories 5 and 6 (offline part) because: the contracts freeze only after the first own-parser package proves them. Standalone boards cannot declare cross-epic `after`; verify before starting.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: ["1.4", "3.5", "3.6"]` (framework story 4, Firebird stories 5 and 6); the offline part of 3.6 is the trigger.
- Decision: 2026-12-15 (SQL Analysis initiative restructure). This story moved from epic-sql-analysis-framework (was story 5, ref 1.5) to epic-sql-analysis-contract-freeze as story 1 (ref 4.1), so that no epic waits on a later one; its content, requirement ids and invariant ids are unchanged.
- ~~Decision: 2026-12-15 (refinement state). `refined: false` until the user decides the approval owner and the baseline tool; the Firebird epic it waits on is also unrefined.~~ Superseded by the R&D decisions below.
- ~~Open question: Which tool records the API baseline (for example a public API analyzer file or an API snapshot test)? The architect proposes it with the freeze.~~ Resolved below.
- Decision (R&D, 2026-12-15): the approver is the product owner (the user), recorded as a human-in-the-loop sign-off in the epic Notes.
- Decision (R&D, 2026-12-15): the baseline tool is the NuGet package [`Microsoft.CodeAnalysis.PublicApiAnalyzers`](https://www.nuget.org/packages/Microsoft.CodeAnalysis.PublicApiAnalyzers) (Microsoft, Roslyn team), with `PublicAPI.Shipped.txt` and `PublicAPI.Unshipped.txt` in each of Abstractions, Core and Syntax. Per the [analyzer help](https://github.com/dotnet/roslyn-analyzers/blob/main/src/PublicApiAnalyzers/PublicApiAnalyzers.Help.md), RS0016 flags a public API missing from the files and its code fix creates both files; older analyzer versions need them listed as `<AdditionalFiles>`. The build raises RS0016 and RS0017 to errors (`.editorconfig` severity). The test-only conformance kit is outside the API baseline.
- Decision (R&D, 2026-12-15, refinement state): `refined: false` stays because the product owner's sign-off of contract 1.0 is the sole missing item; the approver, tool, files and checks are now specified.
