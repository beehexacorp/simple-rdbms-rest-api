---
type: epic
title: MySQL SQL analysis
parent: initiative-sql-analysis
covers: ["PRD-01", "PRD-02", "PRD-03", "PRD-05", "PRD-09"]
okrs: []
invariants: [INV-1, INV-2]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md
  - simple-rdbms-rest-api/dialect-parser/compiler-design.md
  - simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md
companions: []
after: ["4.1"]
refined: false
risk: high
---

# MySQL SQL analysis

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Placeholder epic: not scheduled, not refined.

## Description

A caller analyzes MySQL 8.4 SQL offline and gets the shared report and the CRUD profile v2 decision, like the other dialects. The package `Beehexa.SqlSecure.Dialect.MySql` is an own-parser package on the [SQL Analysis framework](../epic-sql-analysis-framework/epic-sql-analysis-framework.md) (Decision Z7): our own `LexerSpec` and `RecursiveDescentParser` subclass written from the MySQL Reference Manual under the [grammar-source rule](../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8) (Decision Z8), with an `IIrMapper`, `IDialectRules` and E1–E6 evidence. MySQL's `sql_yacc.yy`, `sql_lex.cc` and `lex.h` are GPLv2 and are never ported or copied. The Oracle-authored grammars-v4 MySQL grammar (BSD-3) is an offline differential oracle, not the engine. The MariaDB package extends this package.

## Outcome

A caller gets a MySQL 8.4 report and CRUD profile v2 decision from a registered package that changes no Core, evaluator or REST API file.

## Invariants

- **INV-1 — Offline.** The MySQL package shall perform no SQL execution or implicit network I/O.
- **INV-2 — Own code.** The repository shall hold no source code copied from a GPL engine source such as MySQL `sql_yacc.yy`, `sql_lex.cc` or `lex.h`.

## Scope

- In scope (to be refined): MySQL 8.4 with pinned `sql_mode`, charset and marker representation (Decision Z6e); lexer with `#` and `-- ` comments, `/*! … */` executable comments and `/*+ … */` hints; recursive-descent + Pratt parser for the CRUD subset; `IIrMapper`; `IDialectRules`; goldens per version, a negative corpus and the grammars-v4 differential (E1–E6); an optional `RealDb` `PREPARE` comparison on a DevOps-provided database when the user designates it.
- Out of scope: porting or copying any GPL source; REST API adoption and the `@name`/`?` rewrite (specified with the MySQL adoption); installing or administering MySQL servers.

## Done when

- ~~The clean-room approval is recorded before any MySQL production exists (INV-2).~~ (removed by Decision Z8) Code review finds no source code copied from a GPL engine source (INV-2).
- Requirements and stories are written from the MySQL Reference Manual and approved by the user.

## Boundaries

- Touch point: Core, evaluator, Toolkit and conformance kit — consumed unchanged; owner: epic-sql-analysis-framework.
- Touch point: MariaDB package — subclasses this package's parser and `LexerSpec`; owner: epic-mariadb-analysis.

## References

- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections Parser implementation strategy, Grammar sources, How to add dialect N+1
- roadmap — simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md, row 4 and Effort estimates
- research — simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md, sections 6 and 7

## Notes

- Decision: 2026-12-15 (user, Decision Z7). MySQL is an own-parser package on the Toolkit, written from the MySQL Reference Manual; `sql_yacc.yy` (GPLv2) is never ported or copied; the grammars-v4 MySQL grammar is an oracle only.
- Decision: 2026-12-14 (user, Decision O4). MySQL is fourth in the SQL Safety order, after PostgreSQL, Firebird and SAP SQL Anywhere. This epic is a placeholder: not scheduled and `refined: false`.
- Assumption: effort 8–12 person-weeks, from the dialect compiler research §7. **Confidence: low (order of magnitude);** the measured person-days of Firebird story 2 recalibrate it.
- Open question: Which MySQL release, `sql_mode` and charset does the first consumer need? The roadmap names 8.4; the grammars-v4 oracle targets 8.0.
- Open question: Which placeholder form does the MySQL driver path send (`@name` or `?`), and does the package need an `IPlaceholderRewriter`? Specified with the MySQL adoption.
- Decision: 2026-12-15 (user, Decision Z8 — grammar sources are a code-review rule). The clean-room approval gate is rejected: our own MySQL parser is written from the public Reference Manual, which uses no one's copyrighted code. Spike 1 is dropped and no MySQL work waits on an approval. INV-2 is rewritten in place; former text: ~~INV-2 — Clean-room boundary. The repository shall hold no MySQL production before the recorded clean-room approval, and no content from a GPL source.~~
- Dropped: spike 1 "Approve the clean-room protocol for the MySQL package" — dropped 2026-12-15 by Decision Z8; the id stays reserved and its file is kept as history with `status: dropped`.
- ~~Waits on epic-sql-analysis-framework story 5 (contract freeze) because: own-parser packages after Firebird build on frozen contracts. Standalone boards cannot declare cross-epic `after`.~~ Superseded 2026-12-15 (SQL Analysis initiative): the framework story 5 moved to epic-sql-analysis-contract-freeze as story 4.1; this epic has no live entry, so the wait is declared as the epic gate `after: ["4.1"]` in this file's frontmatter and as `after = [{ epic = 4 }]` in the [initiative tickets.toml](../tickets.toml).
