---
type: epic
title: Framework contract 1.0 freeze
parent: initiative-sql-analysis
covers: ["PRD-09"]
okrs: []
invariants: [INV-3, INV-6]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/dialect-parser/compiler-design.md
  - simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-analysis-framework/epic-sql-analysis-framework.md
companions: []
after: []
refined: false
risk: medium
---

# Framework contract 1.0 freeze

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1). Not scheduled yet. Created on 2026-12-15 by the SQL Analysis initiative restructure: it holds the former framework story 5 unchanged.

## Description

The framework epic drafts the public contracts of `Beehexa.SqlSecure.Abstractions` (with the shared IR), `Beehexa.SqlSecure.Core` and `Beehexa.SqlSecure.Syntax` with the PostgreSQL package, and the contracts freeze only after the first own-parser package, Firebird, proves them ([compiler design](../../../../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7)). This epic is that freeze: the architect proposes contract version 1.0, the product owner signs it off, and `Microsoft.CodeAnalysis.PublicApiAnalyzers` guards it in the build, so later dialect packages extend the framework without changing Core (PRD-09).

The freeze was story 5 of [epic-sql-analysis-framework](../epic-sql-analysis-framework/epic-sql-analysis-framework.md). It waits on Firebird stories 5 and 6 while Firebird waits on framework stories 1–4, so the two epics would wait on each other. As its own epic between Firebird and the later dialect packages, every epic in the [SQL Analysis initiative](../../initiative-sql-analysis.md) waits only on earlier epics. The story, its requirements and its invariants keep their framework ids (REQ-32 … REQ-34, INV-3, INV-6), so existing references stay valid.

## Outcome

Contract 1.0 of Abstractions, Core and Syntax is recorded with the product owner's dated sign-off, and a change to the frozen public API or a dialect pull request that touches Core fails the build or the review check.

## Invariants

Taken verbatim from the [framework epic](../epic-sql-analysis-framework/epic-sql-analysis-framework.md#invariants), keeping their ids.

- **INV-3 — Dialect-agnostic Core.** Core and the evaluator shall reference no dialect package type and hold no per-dialect branch.
- **INV-6 — Extension without modification.** Adding a dialect package or a dialect version shall change no Core, evaluator or REST API consumer file.

## Requirements

Moved from the framework epic with their ids.

- **REQ-32 — Contract freeze.** WHEN the Firebird package passes its offline conformance run, the build shall record a public API baseline as contract version 1.0.
- **REQ-33 — Breaking change.** IF a change alters the frozen API baseline without a Core contract version bump, THEN the build shall fail.
- **REQ-34 — Core untouched.** IF a dialect package pull request changes a Core, evaluator or REST API file, THEN the review check shall fail.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **1** [Freeze the framework contracts](tickets/story-freeze-framework-contracts.md) (was framework story 5) | API baseline 1.0 after Firebird, the product owner's sign-off, breaking-change and Core-untouched checks | REQ-32, REQ-33, REQ-34 | INV-3, INV-6 | — |

PRD trace: PRD-09 (REQ-32 … REQ-34).

## Done when

- After the Firebird package passes its offline conformance run (Firebird stories 3.5 and 3.6), contract version 1.0 is recorded with the product owner's dated sign-off, and the breaking-change and Core-untouched checks run in the build (INV-6).

## Boundaries

- Non-goal: any change to package behavior; the freeze records and guards contracts only.
- Non-goal: Core, Toolkit or conformance kit features; owner: epic-sql-analysis-framework.
- Touch point: Firebird package — its offline conformance run is the freeze trigger; owner: epic-firebird-analysis.
- Touch point: MySQL and MariaDB packages — own-parser packages after Firebird build on the frozen contracts; owners: epic-mysql-analysis, epic-mariadb-analysis.

## References

- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections How to add dialect N+1, Extension points
- architecture — simple-rdbms-rest-api/bmad-output/architecture-v1.md, section Framework and dialect packages (contract freeze)
- prd — simple-rdbms-rest-api/bmad-output/prd-v1.md, PRD-09

## Notes

- Decision: 2026-12-15 (SQL Analysis initiative restructure; for the user's confirmation). Framework story 5 moved here with `tickets.py move` and is now entry 4.1; framework entry id 5 is reserved (`next_id = 6`). Reason: an initiative's epics must wait only on earlier epics (`tickets.py` `order_conflict`), and the freeze waits on Firebird stories 5 and 6 while Firebird waits on framework stories 1–4. The Firebird epic adds no Core change, so the freeze did not move into it.
- Decision (R&D, 2026-12-15, kept from the framework epic): the approver is the product owner (the user), recorded as a human-in-the-loop sign-off; the baseline tool is `Microsoft.CodeAnalysis.PublicApiAnalyzers` with `PublicAPI.Shipped.txt` and `PublicAPI.Unshipped.txt` per package (Abstractions, Core, Syntax).
