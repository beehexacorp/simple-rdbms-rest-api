---
type: epic
title: Firebird SQL analysis for SQL Account
parent: initiative-sql-analysis
covers: ["PRD-01", "PRD-02", "PRD-03", "PRD-05", "PRD-06", "PRD-09"]
okrs: []
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
sources:
  - simple-rdbms-rest-api/bmad-output/prd-v1.md
  - simple-rdbms-rest-api/bmad-output/architecture-v1.md
  - simple-rdbms-rest-api/bmad-output/dialect-roadmap-v1.md
  - simple-rdbms-rest-api/bmad-output/research-sql-safety/digests/firebird-r1-1.md
  - simple-rdbms-rest-api/dialect-parser/compiler-design.md
  - simple-rdbms-rest-api/dialect-parser/crud-security-profile.md
  - simple-rdbms-rest-api/dialect-parser/adapter-conformance.md
  - simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md
after: []
refined: false
risk: high
---

# Firebird SQL analysis for SQL Account

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

## Description

SQL Account (a third-party accounting product) stores its data in Firebird. A caller analyzing SQL for a SQL Account database gets the shared offline report and the CRUD profile v2 decision for Firebird SQL dialect 3, like PostgreSQL and SQL Server callers. Since Decision Z7 (user, 2026-12-15) the front end is the package `Beehexa.SqlSecure.Dialect.Firebird`, the first own-parser package on the framework: our own lexer (`LexerSpec` on LexerKit) and recursive-descent + Pratt parser (a `RecursiveDescentParser` subclass) written from the Firebird Language Reference and release notes under the [grammar-source rule](../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8) (Decision Z8), with `FeatureSet` flags for later versions, an `IIrMapper`, `IDialectRules` and evidence E1–E6. Core, the evaluator, the Toolkit and the conformance kit come from the [framework epic](../epic-sql-analysis-framework/epic-sql-analysis-framework.md); the framework contracts freeze after this package.

~~The front end ports Firebird's own grammar, `src/dsql/parse.y` (btyacc), its lexer `Parser::yylexAux` in `src/dsql/Parser.cpp` and the keyword table `src/dsql/Keywords.cpp`, to .NET after a license gate (Decision Z6a). It reuses the shared Core and evaluator built in the PostgreSQL epic (Decision O4).~~ Superseded by Decision Z7 (2026-12-15): nothing is ported from `parse.y`, and no source code is copied from these files (grammar-source rule, Decision Z8).

## Outcome

A Firebird package reports the same facts and reason codes as the other dialects, accepts the CRUD language of the pinned Firebird server version as the Language Reference documents it, with E1–E6 evidence, and never yields `allow_candidate` for procedural, dynamic, session-changing or DDL SQL.

## Invariants

- **INV-1 — Offline.** The Firebird analysis API shall perform no SQL execution or implicit network I/O.
- **INV-2 — No silent success.** IF a required fact is unresolved, THEN the evaluator shall withhold an allow candidate.
- **INV-3 — Parser error is failure.** IF the own lexer or parser reports an error, THEN the package shall report a typed failure, never a recovered success.
- **INV-4 — Immutable spec, request state.** The package shall share immutable `LexerSpec` and `FeatureSet` values across requests and keep tokens, stacks and trees per request.
- **INV-5 — Own code.** The repository shall hold no source code copied from GPL, IPL or IDPL engine sources such as Firebird `parse.y`, `Parser.cpp` or `Keywords.cpp`.

## Requirements

- **REQ-01 — Clean-room approval (retired 2026-12-15, Decision Z8):** ~~WHEN a human/legal reviewer approves the Firebird clean-room protocol, the product owner shall record the dated approval in epic Notes.~~
- **REQ-02 — Version pin.** WHEN the package builds, the build shall record the pinned Firebird server version and the Language Reference edition its productions cite.
- **REQ-03 — Provenance per production (retired 2026-12-15, Decision Z8):** ~~IF a production, `LexerSpec` entry or `FeatureSet` flag has no provenance record, THEN the build shall fail.~~
- **REQ-04 — Own parser.** WHEN the package parses dialect 3 text, the `RecursiveDescentParser` subclass shall consume it to EOF with the Toolkit's Pratt engine.
- **REQ-05 — Documented lexer.** WHEN the lexer scans dialect 3 input, the `LexerSpec` shall produce the token kinds and boundaries that the Language Reference specifies.
- **REQ-06 — Pinned dialect.** IF the request declares SQL dialect 1 or 2, THEN the adapter shall report `unsupported` without parsing.
- **REQ-07 — Statement report.** WHEN input parses, the adapter shall report each statement with its byte span, or a typed failure.
- **REQ-08 — Semantic facts.** WHEN an AST exists, the adapter shall report action, targets, scopes, WHERE presence, literal sites, function calls, placeholders, effects and pagination per statement.
- **REQ-09 — Count literal roles.** WHEN a literal is a FIRST, SKIP, ROWS, ROWS TO, OFFSET or FETCH count, the adapter shall report role `row_limit_count` or `row_offset_count`.
- **REQ-10 — Sequence facts.** WHEN a statement calls `GEN_ID` or `NEXT VALUE FOR`, the adapter shall report a sequence effect fact.
- **REQ-11 — Lock facts.** WHEN a SELECT has `WITH LOCK`, the adapter shall report a lock effect fact.
- **REQ-12 — Session built-in.** IF a statement calls `RDB$SET_CONTEXT`, THEN the adapter shall report a prohibited session effect.
- **REQ-13 — Non-CRUD statements.** IF a statement is EXECUTE BLOCK or EXECUTE PROCEDURE, THEN the adapter shall report a non-CRUD action.
- **REQ-14 — Unmapped variants.** IF a statement is `UPDATE OR INSERT`, MERGE or a transaction statement, THEN the adapter shall report unknown coverage.
- **REQ-15 — Shared evaluation.** WHEN the shared Core evaluator reads a Firebird report, the evaluator shall apply CRUD profile v2 with no Firebird-specific evaluator code.
- **REQ-16 — Positional binding.** WHEN binding evidence is supplied, the evaluator shall match each `?` marker to the parameter at its occurrence ordinal.
- **REQ-17 — Offline qualification.** WHEN the offline suite completes, the harness shall record the server version, Language Reference edition, E1–E6 and golden results.
- **REQ-18 — Engine comparison.** WHEN the user designates the real-DB test on a DevOps-provided Firebird database, the harness shall record server version and per-case prepare agreement.
- **REQ-19 — Firebird rules.** The package shall supply `IDialectRules`: `?` placeholders, statement heads, the count literal roles, transaction control, `RDB$SET_CONTEXT` and dialect 3.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| ~~**3** [Approve the clean-room protocol](tickets/spike-record-firebird-license-decision.md)~~ | Dropped 2026-12-15 (Decision Z8); kept for history | — | — | — |
| ~~**4** [Prove the btyacc to C# table build](tickets/spike-prove-btyacc-csharp-tables.md)~~ | Dropped 2026-12-15 (Decision Z7); kept for history | — | — | — |
| ~~**7** [Calibrate the own-parser effort](tickets/spike-calibrate-firebird-own-parser.md)~~ | Dropped 2026-12-15 (user decision); story 2 records actual person-days; kept for history | — | — | — |
| **2** [Parse Firebird SQL offline](tickets/story-parse-firebird.md) | Own lexer and parser on the Toolkit, pinned dialect 3, statement spans, typed failures, E1/E4/E5/E6 evidence | REQ-02, REQ-04, REQ-05, REQ-06, REQ-07 | INV-1, INV-3, INV-4, INV-5 | — |
| **5** [Report Firebird facts and evaluate](tickets/story-report-firebird-facts.md) | `IIrMapper` facts and `IDialectRules`, evaluated by Core's CRUD profile v2 evaluator | REQ-08 … REQ-16, REQ-19 | INV-1, INV-2, INV-4 | — |
| **6** [Qualify Firebird](tickets/story-qualify-firebird.md) | Manifest with Language Reference edition and E1–E6; designated real-DB prepare comparison | REQ-17, REQ-18 | INV-1, INV-2 | — |
| **1** Prove Firebird prepare as a safe oracle (no leaf file yet) | Optional real-DB evidence for story 6's prepare comparison | — | — | — |

PRD trace: PRD-01 (REQ-02, REQ-04 … REQ-07), PRD-02 and PRD-06 (REQ-08 … REQ-11), PRD-03 (REQ-12 … REQ-16, REQ-19), PRD-05 (REQ-17, REQ-18), PRD-09 (REQ-02, REQ-04, REQ-05, REQ-17, REQ-19; REQ-01 and REQ-03 retired by Decision Z8). PRD-08 (REST API adoption) is outside this epic.

## Done when

- ~~The license decision for the IPL/IDPL-derived files is recorded before any derived file exists (INV-5).~~ ~~The human/legal approval of the clean-room protocol is recorded before any Firebird production exists, and the provenance table covers every production (INV-5).~~ (removed by Decision Z8) Code review finds no source code copied from GPL, IPL or IDPL engine sources (INV-5).
- ~~The ported parser builds on .NET 8 from the pinned `parse.y` tag, its tables report the upstream conflict counts, and it returns the shared report through the public Analyze API without a database connection (INV-1).~~ The own-parser package builds on .NET 8 on the Toolkit, registers by family `firebird`, returns the shared report through `ISqlAnalyzer` without a database connection (INV-1) and reports E1–E6 through the conformance kit. Superseded wording: Decision Z7, 2026-12-15.
- Goldens from the Firebird Language Reference cover the four CRUD actions, `FIRST`/`SKIP`, `ROWS ... TO`, `OFFSET`/`FETCH`, `WITH LOCK`, `RETURNING`, `GEN_ID` and `NEXT VALUE FOR` (facts), `EXECUTE BLOCK` (non-CRUD), `RDB$SET_CONTEXT` (prohibited), dialect 3 quoting, a dialect 1 request (unsupported), a syntax error and a positive and a negative golden per literal role.
- Core's evaluator decides every Firebird golden with the Firebird `IDialectRules` and no Firebird-specific evaluator code; no Core file changes (PRD-09).
- The qualification manifest is published; the engine prepare comparison is recorded, or named as unverified when no DevOps-provided database was designated.

## Boundaries

- Reuses Core, the CRUD profile v2 evaluator, the Toolkit and the conformance kit from [epic-sql-analysis-framework](../epic-sql-analysis-framework/epic-sql-analysis-framework.md); adds no Core change. ~~Reuses the shared Core report contract and CRUD profile v2 evaluator from epic-postgresql-analysis.~~ (superseded by Decision Z7)
- Normative policy: [CRUD profile v2](../../../../dialect-parser/crud-security-profile.md). Package design and gates: [compiler design, parser implementation strategy](../../../../dialect-parser/compiler-design.md#parser-implementation-strategy) and [grammar sources](../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8); the [Firebird grammar port](../../../../dialect-parser/compiler-design.md#firebird-grammar-port-decision-z6a) section is superseded history. Qualification protocol: [adapter conformance](../../../../dialect-parser/adapter-conformance.md).
- Grammar sources (Decision Z8, a code-review rule): the package is written by us from the Firebird Language Reference, release notes and observed engine behavior; permissive projects may be test oracles and references; no source code is copied from Firebird `src/dsql/parse.y`, `Parser.cpp`, `Keywords.cpp`, btyacc output generated from them or any other IPL/IDPL source file. ~~Spec authors and implementers of this package never open them.~~ (role rule removed by Decision Z8)
- Non-goal: `SET TERM`; it is an isql client command, and input that holds it is `unsupported`.
- Non-goal: REST API connection support for Firebird and the `@name` → `?` rewrite; the repository has no Firebird `DbType` today, and the future Firebird adoption owns the rewrite (Decision Z6i).
- Non-goal: inventing a Firebird grammar or parsing PSQL procedure bodies; productions come from the Language Reference, and EXECUTE BLOCK and EXECUTE PROCEDURE stay non-CRUD.
- Non-goal: installing or administering a Firebird server; DevOps provides any real-DB environment (Decision O2).

## References

- research — [Firebird digest](../../../research-sql-safety/digests/firebird-r1-1.md)
- roadmap — [Dialect roadmap](../../../dialect-roadmap-v1.md)
- design — [Compiler design, grammar sources](../../../../dialect-parser/compiler-design.md#grammar-sources-decision-z8) · [Test-oracle strategy](../../../../dialect-parser/compiler-design.md#test-oracle-strategy) · [Firebird grammar port](../../../../dialect-parser/compiler-design.md#firebird-grammar-port-decision-z6a) (superseded history)
- language — [Firebird 3.0 Language Reference](https://firebirdsql.org/file/documentation/html/en/refdocs/fblangref30/firebird-30-language-reference.html) · [Firebird 5.0 Language Reference, DML](https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-dml.html)
- research — [Dialect compiler research](../../../research-dialect-compiler/research-dialect-compiler.md), sections 6 and 7
- policy — [CRUD profile v2](../../../../dialect-parser/crud-security-profile.md)
- upstream — [Firebird licensing](https://firebirdsql.org/en/licensing/). ~~parse.y, parse-conflicts.txt, btyacc~~ links removed on 2026-12-15 (Decision Z7): no code is copied from them (grammar-source rule, Decision Z8); the compiler design keeps the facts as history.

## Notes

- Decision: 2026-12-11. The user added Firebird (SQL Account) to scope and asked for roadmap and planning updates only; the epic stays unrefined and no story is ready.
- Decision: 2026-12-14 (user, Decision Z6a — SQL Analysis CRUD profile v2) — **superseded by Decision Z7 (2026-12-15) for its means; kept for history, not normative.** The front end ports Firebird's official btyacc grammar `parse.y`, lexer and keyword table to .NET; it is not a hand-written strict subset. Architect R&D, not user-stated: generate the tables with btyacc itself and run them with a C# port of btyacc's backtracking driver; the fallback is a hand-written production-for-production port with explicit backtracking at each listed conflict. On `master` (verified 2026-12-14) `parse-conflicts.txt` lists 167 shift/reduce and 10 reduce/reduce conflicts; story 2 asserts the counts of the pinned tag.
- Decision: 2026-12-14 (user, Decision Z6). Firebird follows `crud-strict-v2`: count literals of FIRST, SKIP, ROWS, OFFSET and FETCH are role-allowed (Z6b); `GEN_ID` and `NEXT VALUE FOR` are sequence facts, not prohibitions (Z6c); `WITH LOCK` is an allowed lock fact (Z6h); `RDB$SET_CONTEXT` is the closed-list session built-in (Z6c, Z6h); SQL dialect 3 is pinned (Z6e); a string or number literal passed as a function argument stays `SQLS_INLINE_VALUE` (Z6b). This supersedes the research digest's deny list for GEN_ID, NEXT VALUE FOR and WITH LOCK.
- Decision: 2026-12-14 (re-scope; build order superseded by Decision Z7, 2026-12-15). Entry 2 "Parse and evaluate Firebird SQL offline" is re-scoped to the grammar port; evaluation moves to entry 5 and qualification to entry 6. Entries 3 (license) and 4 (table build spike) come first in build order. Spike 1 stays as optional real-DB evidence.
- Decision: 2026-12-14 (refinement state). The product owner wrote these requirements and stories from Decision Z6; the epic and its stories stay `refined: false` until the user approves Requirements and Verification.
- ~~Open question: Which Firebird release does the current SQL Account release require? The vendor wiki names Firebird 3.0 (page edited 2020-09-22). Story 2 pins the server version and its Language Reference edition to the answer (~~the `parse.y` tag~~, superseded by Decision Z7); it blocks story 2's version pin only.~~
- Decision: 2026-12-15 (user). The pinned Firebird server version is **3.0**; story 2 cites the [Firebird 3.0 Language Reference](https://firebirdsql.org/file/documentation/html/en/refdocs/fblangref30/firebird-30-language-reference.html). Closes the open question above. Versions 4.0 and 5.0 are later `FeatureSet` deltas.
- ~~Open question: Batches. Profile v2 lists Firebird as one statement per execution until the Firebird adoption verifies statement-level transaction control. Story 2 reports a multi-statement input as `unsupported` until the architect or user decides how the analyzer splits Firebird statements.~~
- Decision (R&D, 2026-12-15): the offline Firebird analyzer accepts one statement per request; a multi-statement input is `unsupported`. Firebird prepares one statement at a time, so this matches the engine. Batch support is decided with the future Firebird adoption, after it verifies statement-level transaction control. Closes the batch open question.
- Open question: Which access path do SQL Account integrations use: ODBC, FirebirdClient for .NET, or the SQL Account SDK? This affects only the future Firebird adoption.
- Decision: 2026-12-14 (Decision Z6c) closes the former open question for the offline parser: ~~Does Firebird prepare advance `GEN_ID` or commit DDL? Until then the offline parser treats `GEN_ID`, `NEXT VALUE FOR` and DDL as prohibited (fail closed).~~ `GEN_ID` and `NEXT VALUE FOR` are facts; DDL is `SQLS_DDL_DETECTED`. Spike 1 still answers whether prepare is safe to use as story 6's engine oracle.
- Assumption: SQL dialect 3 and `?` positional parameters; FirebirdClient rewrites `@name` to `?` (confirmed in the architecture from FirebirdClient `NamedParametersParser`).
- Decision: 2026-12-14 (Decision N1, N2). Nothing is parked: the spike's `unknown` gate is removed, and story 2 no longer waits on spike 1. Firebird was fourth in the Decision N2 order ([roadmap](../../../dialect-roadmap-v1.md)).
- Decision: 2026-12-14 (Decision O1). Firebird is first in the dialect order Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012+ → SQL Server 2008 / 2008 R2; Oracle is ignored for now. In this SQL Safety plan the order sets priority only; this epic stays `refined: false` and does not replace the PostgreSQL reference contract until the user decides so. The epic stays `refined: false` until requirements are written from the Firebird spec.
- Decision: 2026-12-14 (Decisions N4 and O2, testing policy). Implement from each database's official spec and syntax; a missing test environment never blocks work. Unit tests mock drivers and assert generated SQL or parsed facts against the dialect spec (golden SQL). Database environments are prepared by DevOps and handed over by the user; this plan contains no task to install, download, start or administer database servers, containers or VMs. A real-database test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test; every resource the test created in that database (rows, tables, views, schemas, users) is removed afterwards and the removal is reported. A claim that still needs a real database is listed in the [Real-DB claims list](../../../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) and never blocks a story. See the [spine testing policy](../../../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2).
- Decision: 2026-12-14 (Decision O4, user). SQL Safety order is PostgreSQL → Firebird → SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012–2022 → other Linux-installable engines in the PRD list (none today) → SQL Server 2008 / 2008 R2; Oracle ignored for now. Firebird is second: ~~story 2 starts after [PostgreSQL story 1](../epic-postgresql-analysis/tickets/story-parse-postgresql.md) delivers the shared Core~~ ~~(superseded by Decision Z7: story 2 starts after framework stories 1 and 3)~~ (superseded by Decision (R&D, 2026-12-15): Firebird starts after the framework epic stories 1–4 (Decision Z7)); PostgreSQL stays the reference contract (resolves the open question in the O1 note above). The data gateway keeps the O1 order (Firebird first). See the [dialect roadmap](../../../dialect-roadmap-v1.md).
- ~~Waits on epic-postgresql-analysis stories 1 and 3 because: stories 2 and 5 reuse the shared Core report contract and CRUD profile v2 evaluator.~~ Superseded by Decision Z7 (2026-12-15), see the next note.
- ~~Waits on epic-sql-analysis-framework story 1 and story 3 (story 2 here), story 2 (story 5) and story 4 (story 6) because: the package consumes the contracts, the Toolkit, Core's evaluator and the conformance kit. Standalone boards cannot declare cross-epic `after`; verify they are merged before starting. The framework's story 5 (contract freeze) in turn waits on stories 5 and 6 here.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared per story in [tickets/tickets.toml](tickets/tickets.toml): story 2 `after: ["1.1", "1.3"]`, story 5 `after: [2, "1.2"]`, story 6 `after: [5, "1.4"]`. The contract freeze is now story 4.1 in [epic-sql-analysis-contract-freeze](../epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md), which declares `after: ["1.4", "3.5", "3.6"]`.
- Decision (R&D, 2026-12-15): Firebird starts after the framework epic stories 1–4 (Decision Z7), not after PostgreSQL story 1. Firebird stories wait on framework stories 1–4 and on no PostgreSQL story; the waits note above names the framework story each Firebird ticket consumes first.
- Decision: Deferred and ignored (user decision 2026-12-14); not scheduled, kept for reference.
- Decision: 2026-12-14 (user, Decision Z1): not deferred. SQL Analysis is a separate plan for the legacy SQL endpoints (SQL text to AST so security rules can inspect it), outside the data gateway plan; supersedes the deferral line above.
- Decision: 2026-12-15 (user, Decision Z7 — extensible dialect compiler front-end framework). Firebird is the first own-parser package: a ~~clean-room~~ (struck by Decision Z8) lexer and recursive-descent + Pratt parser written from the Firebird Language Reference 3.0 (then `FeatureSet` flags for 4.0 and 5.0) and release notes. `parse.y` is not ported; IPL §1.9(B) would make a translation Covered Code. The btyacc-table approach, the C# backtracking driver, conflict parity and `yylexAux` parity are removed; E1–E6 replace them. ~~The license gate becomes the human/legal approval of the clean-room protocol.~~ (superseded by Decision Z8: no approval gate) Where btyacc resolves an ambiguity by trial parsing, the own parser resolves it explicitly in code from the documented language, and a golden covers each such point.
- Decision: 2026-12-15 (product owner, ticket pass for Decision Z7). REQ-01 … REQ-05, REQ-17 and INV-3 … INV-5 are rewritten in place (their former text is kept struck in the last two notes); REQ-19 (Firebird rules) is added. ~~Spike 3 becomes "Approve the clean-room protocol" (`refined: false`, human/legal).~~ Spike 4 is dropped. New spike 7 calibrates the effort. ~~Build order: 3, 7, 2, 5, 6;~~ (superseded by Decision Z8: build order 7, 2, 5, 6) spike 1 stays optional evidence.
- Decision: 2026-12-15 (user, Decision Z8 — grammar sources are a code-review rule). The product owner rejects the clean-room approval gate: our own Firebird parser is written by us from the public Language Reference, which uses no one's copyrighted code, so there is nothing to approve. One rule replaces the clean-room protocol: write the lexer and parser ourselves from the official syntax documentation and observed engine behavior; permissive projects may be test oracles and references; copy no source code from GPL/IPL/IDPL engine sources such as `parse.y`. Spike 3 is dropped; REQ-01 (approval) and REQ-03 (provenance per production) are retired; INV-5 is rewritten in place (former text: ~~INV-5 — Clean-room boundary. The repository shall hold no Firebird production before the recorded clean-room approval, and no content from a forbidden source.~~); REQ-17 no longer records a provenance table or approval reference. The role-separation rule, the clean-room reviewer and the licensing open questions are removed. Build order: 7, 2, 5, 6; spike 7 starts right after epic-sql-analysis-framework stories 1–4.
- Dropped: spike 3 "Approve the clean-room protocol for the Firebird package" — dropped 2026-12-15 by Decision Z8; the id stays reserved and its file is kept as history with `status: dropped`.
- Dropped: REQ-01, REQ-03 — retired by Decision Z8 (2026-12-15). The IDs stay reserved and are never reused.
- Dropped: spike 4 "Prove the btyacc to C# parser table build" — dropped 2026-12-15 by Decision Z7; the id stays reserved and its file is kept as history with `status: dropped`.
- Assumption: effort 6–9 person-weeks for Firebird 3.0, +1–2 for 4.0 and about 1 for 5.0, from the dialect compiler research §7. **Confidence: low (order of magnitude).** Story 2 builds the SELECT part first and records the actual person-days; the epic Notes recalibrate this estimate from that measurement before it is used for scheduling.
- ~~Decision: 2026-12-15 (Decision Z7, compiler design). `SET TERM` is an isql client command, not server syntax, and is `unsupported`. Until its designated `RealDb` rows run, each own-parser story stays `refined: false` for the claim "same CRUD language as engine Y version Z"; the offline goldens still ship.~~
- Decision (R&D, 2026-12-15): `SET TERM` is an isql client command, not server syntax, and is `unsupported`. Refinement does not wait for `RealDb` rows (AGENTS.md: a missing database environment never blocks work). The claim "same CRUD language as Firebird 3.0" stays marked unverified in the story 6 manifest until the designated `RealDb` rows run.
- Decision: 2026-12-15 (Decision Z7) — former text kept for history: ~~INV-3: IF the ported parser reports a syntax error or every trial parse fails, THEN the adapter shall report a typed failure. INV-4: The adapter shall share immutable parser tables across requests and keep stacks and trial state per request without locks. INV-5: The repository shall hold no file derived from `parse.y`, `Parser.cpp` or `Keywords.cpp` before REQ-01's decision is recorded.~~
- Decision: 2026-12-15 (Decision Z7) — former text kept for history: ~~REQ-01: WHEN the owner and legal reviewer decide how IPL- and IDPL-derived files ship, the product owner shall record it in epic Notes. REQ-02: WHEN the port starts, the build shall pin `parse.y`, `Parser.cpp` and `Keywords.cpp` to the release tag of the qualified Firebird server. REQ-03: WHEN the build generates the parser tables, the build shall fail unless the conflict counts equal the pinned tag's `parse-conflicts.txt`. REQ-04: WHEN the parser reaches a conflicting table entry, the C# driver shall trial-parse alternatives in btyacc order and keep the first valid one. REQ-05: WHEN the lexer scans input, the lexer shall produce the token kinds and boundaries of `Parser::yylexAux` for SQL dialect 3. REQ-17: … the harness shall record the grammar tag, conflict counts, license decision and every golden result in the manifest.~~
- Decision: 2026-12-15 (user). Spike 7 (effort calibration) is dropped: it produced only an effort number, and its SELECT subset is the first part of story 2. Story 2 starts right after epic-sql-analysis-framework stories 1–4 and records actual person-days. The user approved story 2's Requirements and Verification; story 2 is `refined: true`.
