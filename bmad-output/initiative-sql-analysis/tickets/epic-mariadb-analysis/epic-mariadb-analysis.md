---
type: epic
title: MariaDB SQL analysis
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
after: ["epic-mysql-analysis"]
refined: false
risk: high
---

# MariaDB SQL analysis

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Placeholder epic: not scheduled, not refined.

## Description

A caller analyzes MariaDB 11.x SQL offline and gets the shared report and the CRUD profile v2 decision. The package `Beehexa.SqlSecure.Dialect.MariaDb` extends the [MySQL package](../epic-mysql-analysis/epic-mysql-analysis.md) (shared engine lineage, Decision Z7): it subclasses the MySQL parser and `LexerSpec` and overrides only the productions and lexical rules that differ, written from the MariaDB documentation under the [grammar-source rule](../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8) (Decision Z8). MariaDB's `sql_yacc.yy` and every other GPL source file are never ported or copied. MariaDB is not treated as MySQL: it has its own goldens.

## Outcome

A caller gets a MariaDB 11.x report and CRUD profile v2 decision from a registered package that changes no Core, evaluator, REST API or MySQL behavior.

## Invariants

- **INV-1 — Offline.** The MariaDB package shall perform no SQL execution or implicit network I/O.
- **INV-2 — Own code.** The repository shall hold no source code copied from a GPL engine source such as MariaDB `sql_yacc.yy`.

## Scope

- In scope (to be refined): the MariaDB deltas named in the [dialect roadmap](../../../dialect-roadmap-v1.md): `INSERT`/`REPLACE … RETURNING` and single-table `DELETE … RETURNING` (no `UPDATE … RETURNING` in 11.x; see Notes), sequences (`NEXT VALUE FOR` and `NEXTVAL()` as facts; `CREATE SEQUENCE` is DDL), `VALUE()` in `ON DUPLICATE KEY UPDATE`, `JSON` as a `LONGTEXT` alias, and `/*M! … */` executable comments; the default `sql_mode` pinned; separate goldens and E1–E6 evidence, with the MySQL oracle plus MariaDB-specific goldens.
- Out of scope: `sql_mode=ORACLE` (a separate parser in the engine; `unsupported`); porting or copying any GPL source; REST API adoption; installing or administering MariaDB servers.

## Done when

- ~~The clean-room approval is recorded before any MariaDB production exists (INV-2).~~ (removed by Decision Z8) Code review finds no source code copied from a GPL engine source (INV-2).
- Requirements and stories are written from the MariaDB documentation and approved by the user.

## Boundaries

- Touch point: MySQL package parser and `LexerSpec` — subclassed, never modified for MariaDB; owner: epic-mysql-analysis.
- Touch point: Core, evaluator, Toolkit and conformance kit — consumed unchanged; owner: epic-sql-analysis-framework.

## References

- design — simple-rdbms-rest-api/dialect-parser/compiler-design.md, sections Composition model, Parser implementation strategy, Grammar sources
- roadmap — simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md, row 5 and Effort estimates
- research — simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md, sections 6 and 7

## Notes

- Decision: 2026-12-15 (user, Decision Z7). MariaDB is an own-parser package that subclasses the MySQL package (MariaDB ← MySQL is the only cross-family inheritance); `sql_yacc.yy` (GPLv2) is never ported or copied.
- Decision: 2026-12-14 (user, Decision O4). MariaDB is fifth in the SQL Safety order, after MySQL. This epic is a placeholder: not scheduled and `refined: false`.
- Assumption: effort 3–5 person-weeks after MySQL, from the dialect compiler research §7. **Confidence: low (order of magnitude);** the measured person-days of Firebird story 2 recalibrate it.
- ~~Open question: Does MariaDB 11.x `RETURNING` cover `UPDATE`? The research did not verify the MariaDB statement pages (research open question 3).~~ Resolved by the fact below.
- Decision (R&D, 2026-12-15): verified on the official MariaDB documentation on 2026-12-15. Fact: no MariaDB 11.x version supports `UPDATE … RETURNING`; every 11.x version supports `RETURNING` for `INSERT`, `REPLACE` and single-table `DELETE`.
  - `UPDATE … RETURNING`: "The `RETURNING` clause is available from MariaDB 13.0" and "works only for single tables" ([UPDATE](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/changing-deleting-data/update), redirected from [mariadb.com/kb/en/update](https://mariadb.com/kb/en/update/)).
  - `INSERT … RETURNING` and `REPLACE … RETURNING`: added in MariaDB 10.5.0, MDEV-10014 ([What is MariaDB 10.5](https://mariadb.com/kb/en/changes-improvements-in-mariadb-105/); [INSERT…RETURNING](https://mariadb.com/kb/en/insertreturning/)).
  - `DELETE … RETURNING`: added in MariaDB 10.0.5, MDEV-3814, single-table only ([MariaDB 10.0.5 release notes](https://mariadb.com/docs/release-notes/community-server/old-releases/10.0/10.0.5); [DELETE](https://mariadb.com/kb/en/delete/)).
  - Effect: the MariaDB 11.x `FeatureSet` has no `UPDATE … RETURNING` flag; that form is `invalid_for_version` for a declared 11.x server. A later MariaDB 13.0 version value would add it as a flag.
- Decision: 2026-12-15 (user, Decision Z8 — grammar sources are a code-review rule). The clean-room approval gate is rejected: our own MariaDB productions are written from the public MariaDB documentation, which uses no one's copyrighted code. Spike 1 is dropped and no MariaDB work waits on an approval. INV-2 is rewritten in place; former text: ~~INV-2 — Clean-room boundary. The repository shall hold no MariaDB production before the recorded clean-room approval, and no content from a GPL source.~~
- Dropped: spike 1 "Approve the clean-room protocol for the MariaDB package" — dropped 2026-12-15 by Decision Z8; the id stays reserved and its file is kept as history with `status: dropped`.
- ~~Waits on epic-mysql-analysis because: this package subclasses the MySQL parser and `LexerSpec`. Standalone boards cannot declare cross-epic `after`; verify the MySQL package is merged before any MariaDB story starts.~~ Superseded 2026-12-15 (SQL Analysis initiative): this epic has no live entry, so the wait is declared as the epic gate `after: ["epic-mysql-analysis"]` in this file's frontmatter (it waits for the MySQL epic to be done) and as `after = [{ epic = 6 }]` in the [initiative tickets.toml](../tickets.toml).
