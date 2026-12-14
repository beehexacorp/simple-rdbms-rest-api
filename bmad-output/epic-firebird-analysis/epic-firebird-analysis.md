---
type: epic
title: Firebird SQL analysis for SQL Account
okrs: []
invariants: []
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/digests/firebird-r1-1.md
refined: false
risk: high
---

# Firebird SQL analysis for SQL Account

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

## Description

eStream SQL Account stores its data in Firebird. A caller analyzing SQL for a SQL Account database gets the shared offline report and strict CRUD decision for a pinned Firebird version, like PostgreSQL and SQL Server callers.

## Outcome

A Firebird adapter reports the same facts and reason codes as the other dialects and never yields `allow_candidate` for sequence-advancing, procedural, dynamic or locking SQL.

## Boundaries

- Reuses the shared Core report contract and strict evaluator from [epic-postgresql-analysis](../epic-postgresql-analysis/epic-postgresql-analysis.md).
- REST API connection support for Firebird is outside this epic. The repository has no Firebird `DbType` today.
- Proposed design (research, not yet verified by an engine run): hybrid. A bounded offline parser fails closed and allows only SELECT/INSERT/UPDATE/DELETE with `FIRST/SKIP`, `ROWS` and `OFFSET/FETCH`. An optional engine prepare check must report the same statement type.

## Done when

To be refined from the Firebird language reference (Firebird 3.0 for SQL Account, Firebird 5.0 as latest). No requirements are written yet. The engine prepare POC (spike 1) is a designated real-database test that adds evidence; it does not gate refinement or story 2 (Decision N4).

## References

- research — [Firebird digest](../research-sql-safety/digests/firebird-r1-1.md)
- roadmap — [Dialect roadmap](../dialect-roadmap-v1.md)

## Notes

- Decision: 2026-12-11. The user added Firebird (SQL Account) to scope and asked for roadmap and planning updates only; the epic stays unrefined and no story is ready.
- Open question: Which Firebird version, dialect and charset does the current SQL Account release require? The eStream wiki names Firebird 3.0 (page edited 2020-09-22).
- Open question: Does Firebird prepare advance `GEN_ID` or commit DDL? Answered by spike 1 on a DevOps-provided environment when the user designates the test (Decision O2); until then the offline parser treats `GEN_ID`, `NEXT VALUE FOR` and DDL as prohibited (fail closed).
- Open question: Which access path do SQL Account integrations use: ODBC, FirebirdClient for .NET, or the SQL Account SDK?
- Assumption: SQL dialect 3 and `?` positional parameters; FirebirdClient rewrites `@name` to `?` (community source only).
- Decision: 2026-12-14 (Decision N1, N2). Nothing is parked: the spike's `unknown` gate is removed, and story 2 no longer waits on spike 1. Firebird was fourth in the Decision N2 order ([roadmap](../dialect-roadmap-v1.md)).
- Decision: 2026-12-14 (Decision O1). Firebird is first in the dialect order Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012+ → SQL Server 2008 / 2008 R2; Oracle is ignored for now. In this SQL Safety plan the order sets priority only; this epic stays `refined: false` and does not replace the PostgreSQL reference contract until the user decides so. The epic stays `refined: false` until requirements are written from the Firebird spec.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL or parsed facts against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. A claim that still needs a real database is listed in the [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never blocks a story. See the [spine testing policy](../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (Decision O4, user). SQL Safety order is PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → other Linux-installable engines in the PRD list (none today) → SQL Server 2008 / 2008 R2; Oracle ignored for now. Firebird is second: story 2 starts after [PostgreSQL story 1](../epic-postgresql-analysis/tickets/story-parse-postgresql.md) delivers the shared Core; PostgreSQL stays the reference contract (resolves the open question in the O1 note above). The data gateway keeps the O1 order (Firebird first). See the [dialect roadmap](../dialect-roadmap-v1.md).
- Decision: Deferred and ignored (user decision 2026-12-14); not scheduled, kept for reference.
- Decision: 2026-12-14 (user, Decision Z1): not deferred. SQL Analysis is a separate plan for the legacy SQL endpoints (SQL text to AST so security rules can inspect it), outside the data gateway plan; supersedes the deferral line above.
