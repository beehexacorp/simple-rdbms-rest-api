---
id: 1
type: spike
title: "Approve the clean-room protocol for the MariaDB package"
parent: "epic-mariadb-analysis"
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

# Approve the clean-room protocol for the MariaDB package

> **Dropped 2026-12-15 by Decision Z8 (user); kept for history, not normative.** The product owner rejects the clean-room approval gate: our own MariaDB parser is written by us from the public MariaDB documentation, which uses no one's copyrighted code, so there is nothing to approve. One code-review rule replaces the protocol ([grammar sources](../../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8)): write the lexer and parser ourselves from the official syntax documentation and observed engine behavior; permissive projects may be test oracles and references; copy no source code from GPL engine sources such as `sql_yacc.yy`. No MariaDB work waits on this spike. Everything below is the superseded text.

## Description

Before anyone writes a MariaDB production, a human/legal reviewer approves the clean-room protocol (now [grammar sources](../../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8)) for `Beehexa.SqlSecure.Dialect.MariaDb`. MariaDB's `sql_yacc.yy`, `sql_lex.cc`, `lex.h` and every other GPL source file are forbidden sources and are never ported or copied into this MIT-licensed repository. The approval may extend the MySQL approval if the reviewer agrees; it is recorded separately. This spike blocks every MariaDB production.

## Requirements

- WHEN a human/legal reviewer approves the MariaDB clean-room protocol, the product owner shall record the dated approval in the epic Notes.
- The recorded approval shall name the protocol revision, the reviewer and the people in the spec author and code reviewer roles.
- IF the reviewer rejects the protocol, THEN the product owner shall record the rejection and return the sourcing question to the architect and user.

## Invariants & Boundaries

- Binding invariants: `INV-2` (clean-room boundary)
- Must not change: the MIT license of the repository; no GPL source enters it.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| Approval | Protocol approved | Dated `Decision:` note in the epic Notes with protocol revision, reviewer and roles | Epic review |
| Rejection | Protocol rejected | Dated `Decision:` note with the rejection and a hand-off | Epic review |
| INV-2 | Repository history | No MariaDB production before the approval date; no GPL-derived file at any date | `git log` review |

Verify: Open the epic Notes and find the dated clean-room approval with the reviewer's name.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-mariadb-analysis/epic-mariadb-analysis.md
- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, section Clean-room protocol
- research — simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md, section 6 (Licensing)

## Notes

- HITL step: a human/legal reviewer approves the protocol; an agent cannot approve it.
- Decision: 2026-12-15 (product owner, ticket pass for Decision Z7). Placeholder spike; `refined: false` and not scheduled.
- ~~Unknown: Who is the legal reviewer for third-party license questions?~~ Removed by Decision Z8: no legal reviewer is needed.
- Dropped: 2026-12-15 (Decision Z8). The spike is not run; its id 1 stays reserved.
