# SQL Analysis sprint plan — build waves, blockers, critical path and status board

**Answer first.** The [SQL Analysis initiative](initiative-sql-analysis.md) has nine epics holding 30 tickets: 25 live and 5 dropped for history. The 25 live tickets fall into 7 build waves. Wave 1 is what `tickets.py next` offers now: two items are ready to start, 1.1 "Analyze through the dialect registry and pipeline" and the spike 2.5 "Re-check Npgquery 1.2.0 for PostgreSQL 18 and scanner tokens". A third item, the opt-in `RealDb` spike 3.1, must be refined first. The critical path has 7 entries, from 2.5 through PostgreSQL to the REST API gates 9.1 and 9.2. Six scheduled entries are still Draft (`refined: false`), and each of them needs the user's approval before it starts. No ticket has a BMAD status yet: all 25 live tickets are on the board backlog. Nothing is blocked except by the user's start-implementation approval (AGENTS.md: plan before code). `RealDb` checks are opt-in and wait for a DevOps-provided database, and none of them blocks a wave. This plan holds no dates, effort estimates or capacity.

This sprint plan is a derived view, not a BMAD artifact. In BMAD the build order is the `tickets.toml` order plus `after`, and the board is what `tickets.py next` and `tickets.py status` report. Regenerate this file from those commands after any ticket change.

## Source and method

Every row comes from the ticket script `tickets.py` on the repo store (project root `/config/feats/sql-safety`). Nothing here is estimated by hand.

| Step | Command | What it gives |
| --- | --- | --- |
| Board state | `tickets.py status simple-rdbms-rest-api/bmad-output/initiative-sql-analysis` | Tickets, titles, `after`, `refined`, status and state, the longest remaining chain; no `unpinned_after`, `undeclared_after`, `order_conflict`, drift or problems |
| Ready now | `tickets.py next simple-rdbms-rest-api/bmad-output/initiative-sql-analysis` | Wave 1: two `ready_to_start` rows (1.1, 2.5) and one `ready_to_refine` row (3.1) |
| Coverage | `tickets.py trace simple-rdbms-rest-api/bmad-output/initiative-sql-analysis` | PRD-01 … PRD-09 covered (PRD-07 retired); every epic `clean: true` |
| Later waves | `waves.py` (a copy of `/tmp/plan-tools/waves.py` that takes the initiative folder as an argument) | On a scratch copy of the tree, marks each wave done and asks `next` again; wave n is what `next` then offers, `ready_to_refine` rows included |
| Status board | `gen_board.py` over `tickets.py status` | The per-epic counts and the per-ticket table below |

`After` names prerequisites as `<epic id>.<entry id>`: `2.4` is the PostgreSQL epic's story 4. A sibling prerequisite is shown with its epic id too.

## Epics in build order

| Epic id | Epic | Live entries | Dropped | What it delivers |
| --- | --- | --- | --- | --- |
| 1 | [SQL Analysis framework](tickets/epic-sql-analysis-framework/epic-sql-analysis-framework.md) | 4 | — | `ISqlAnalyzer`, the dialect registry and pipeline, the CRUD profile v2 evaluator, the parser Toolkit and the conformance kit |
| 2 | [PostgreSQL SQL analysis](tickets/epic-postgresql-analysis/epic-postgresql-analysis.md) | 6 | — | The libpg_query-backed PostgreSQL 18.6 package, its own lexer and `@name`→`$n` rewriter, its rules and its qualification |
| 3 | [Firebird SQL analysis for SQL Account](tickets/epic-firebird-analysis/epic-firebird-analysis.md) | 4 | 3 | Our own Firebird 3.0 (dialect 3) parser on the Toolkit, its IR mapper and rules, its qualification and the optional prepare spike |
| 4 | [Framework contract 1.0 freeze](tickets/epic-sql-analysis-contract-freeze/epic-sql-analysis-contract-freeze.md) | 1 | — | The product owner's contract 1.0 sign-off and the public API guard (the former framework story 5) |
| 5 | [SAP SQL Anywhere SQL analysis](tickets/epic-sql-anywhere-analysis/epic-sql-anywhere-analysis.md) | 3 | — | Our own SQL Anywhere 17 parser, IR mapper and rules, and its qualification |
| 6 | [MySQL SQL analysis](tickets/epic-mysql-analysis/epic-mysql-analysis.md) | 0 | 1 | Placeholder: no story until the user's go-ahead; gated on contract 1.0 (4.1) |
| 7 | [MariaDB SQL analysis](tickets/epic-mariadb-analysis/epic-mariadb-analysis.md) | 0 | 1 | Placeholder: no story until the user's go-ahead; gated on the MySQL epic |
| 8 | [SQL Server T-SQL analysis](tickets/epic-sql-server-analysis/epic-sql-server-analysis.md) | 4 | — | The ScriptDom-backed package for SQL Server 2008–2022 (TSql100–TSql160), its rules and its qualification |
| 9 | [REST API SQL requests run only after strict analysis](tickets/epic-rest-api-adoption/epic-rest-api-adoption.md) | 3 | — | The gate on `POST /api/sql/{connectionId}/query`: the PostgreSQL rewrite and gate (9.3, 9.1), then the SQL Server gate (9.2) |
| | **Total** | **25** | **5** | |

The REST API adoption epic is listed last because story 9.2 needs the qualified SQL Server package (8.4). The adoption is still PostgreSQL-first: 9.3 and 9.1 wait only on the framework and PostgreSQL, so they run in waves 4 and 6, before SQL Server is qualified. The reasoning is in the initiative's [Epics](initiative-sql-analysis.md#epics) section.

```mermaid
flowchart LR
  E1[1 Framework] --> E2[2 PostgreSQL]
  E1 --> E3[3 Firebird] --> E4[4 Contract freeze] --> E6[6 MySQL placeholder] --> E7[7 MariaDB placeholder]
  E1 --> E5[5 SAP SQL Anywhere]
  E1 --> E8[8 SQL Server]
  E1 --> E9[9 REST API adoption]
  E2 -->|9.3 and 9.1: PostgreSQL gate| E9
  E8 -->|9.2: SQL Server gate| E9
```

## Waves at a glance

| Wave | Entries | `refined: false` | Entries in the wave |
| --- | --- | --- | --- |
| 1 | 3 | 1 | 1.1, 2.5, 3.1 |
| 2 | 4 | — | 1.2, 1.3, 2.1, 8.1 |
| 3 | 6 | — | 1.4, 2.6, 2.2, 3.2, 5.1, 8.2 |
| 4 | 5 | 2 | 2.3, 5.2, 8.3, 3.5, 9.3 |
| 5 | 4 | 2 | 2.4, 8.4, 3.6, 5.3 |
| 6 | 2 | 1 | 9.1, 4.1 |
| 7 | 1 | — | 9.2 |
| **Total** | **25** | **6** | |

`refined: false` entries appear in their wave as `next` reports them, under `ready_to_refine`. Each one starts only after the user approves its Requirements and Verification.

## Waves in build order

### Wave 1 — ready now

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| 1 Framework | 1.1 | [Analyze through the dialect registry and pipeline](tickets/epic-sql-analysis-framework/tickets/story-analyze-through-registry.md) | — | true |  |
| 2 PostgreSQL | 2.5 | [Re-check Npgquery 1.2.0 for PostgreSQL 18 and scanner tokens](tickets/epic-postgresql-analysis/tickets/spike-recheck-npgquery-postgresql-18.md) | — | true | on the critical path |
| 3 Firebird | 3.1 | Prove Firebird prepare as a safe oracle (no leaf file yet) | — | false | refine first; opt-in `RealDb` spike on a DevOps-provided Firebird database the user designates; nothing waits on it |

### Wave 2 — ready once wave 1 is done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| 1 Framework | 1.2 | [Evaluate CRUD profile v2 in Core](tickets/epic-sql-analysis-framework/tickets/story-evaluate-crud-profile-in-core.md) | 1.1 | true |  |
| 1 Framework | 1.3 | [Build the parser Toolkit](tickets/epic-sql-analysis-framework/tickets/story-build-parser-toolkit.md) | 1.1 | true |  |
| 2 PostgreSQL | 2.1 | [Parse PostgreSQL SQL offline](tickets/epic-postgresql-analysis/tickets/story-parse-postgresql.md) | 2.5, 1.1 | true | on the critical path |
| 8 SQL Server | 8.1 | [Parse T-SQL offline](tickets/epic-sql-server-analysis/tickets/story-parse-t-sql-offline.md) | 1.1 | true |  |

### Wave 3 — ready once waves 1–2 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| 1 Framework | 1.4 | [Ship the conformance kit](tickets/epic-sql-analysis-framework/tickets/story-ship-conformance-kit.md) | 1.2, 1.3 | true |  |
| 2 PostgreSQL | 2.6 | [Rewrite PostgreSQL named placeholders with our own lexer](tickets/epic-postgresql-analysis/tickets/story-rewrite-postgresql-placeholders.md) | 2.5, 2.1, 1.3 | true |  |
| 2 PostgreSQL | 2.2 | [Report PostgreSQL query facts](tickets/epic-postgresql-analysis/tickets/story-report-query-facts.md) | 2.1 | true | on the critical path |
| 3 Firebird | 3.2 | [Parse Firebird SQL offline with our own parser](tickets/epic-firebird-analysis/tickets/story-parse-firebird.md) | 1.1, 1.3 | true |  |
| 5 SAP SQL Anywhere | 5.1 | [Parse SQL Anywhere offline](tickets/epic-sql-anywhere-analysis/tickets/story-parse-sql-anywhere.md) | 1.1, 1.3 | true |  |
| 8 SQL Server | 8.2 | [Report T-SQL facts and effects](tickets/epic-sql-server-analysis/tickets/story-report-t-sql-facts-and-effects.md) | 8.1 | true |  |

### Wave 4 — ready once waves 1–3 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| 2 PostgreSQL | 2.3 | [Supply the PostgreSQL dialect rules](tickets/epic-postgresql-analysis/tickets/story-evaluate-crud-profile.md) | 2.2, 1.2 | true | on the critical path |
| 5 SAP SQL Anywhere | 5.2 | [Map SQL Anywhere facts and CRUD profile](tickets/epic-sql-anywhere-analysis/tickets/story-map-sql-anywhere.md) | 5.1, 1.2 | true |  |
| 8 SQL Server | 8.3 | [Evaluate T-SQL with name binding](tickets/epic-sql-server-analysis/tickets/story-evaluate-t-sql-with-name-binding.md) | 8.2, 1.2 | true |  |
| 3 Firebird | 3.5 | [Report Firebird facts and evaluate CRUD profile v2](tickets/epic-firebird-analysis/tickets/story-report-firebird-facts.md) | 3.2, 1.2 | false | refine first: the user approves Requirements and Verification |
| 9 REST API adoption | 9.3 | [PostgreSQL requests execute exactly the analyzed positional text](tickets/epic-rest-api-adoption/tickets/story-execute-postgresql-analyzed-text.md) | 2.1, 2.6, 1.1 | false | refine first: the user approves Requirements and Verification |

### Wave 5 — ready once waves 1–4 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| 2 PostgreSQL | 2.4 | [Qualify the PostgreSQL adapter](tickets/epic-postgresql-analysis/tickets/story-qualify-postgresql.md) | 2.3, 2.6, 1.4 | true | on the critical path; its real-DB probe row is added when the user designates it |
| 8 SQL Server | 8.4 | [Qualify SQL Server](tickets/epic-sql-server-analysis/tickets/story-qualify-sql-server.md) | 8.3, 1.4 | true | HITL: a reviewer approves the goldens; parity row on a DevOps-provided server when designated |
| 3 Firebird | 3.6 | [Qualify the Firebird adapter](tickets/epic-firebird-analysis/tickets/story-qualify-firebird.md) | 3.5, 1.4 | false | refine first; HITL; its `RealDb` prepare row waits for a designated Firebird database |
| 5 SAP SQL Anywhere | 5.3 | [Qualify SAP SQL Anywhere](tickets/epic-sql-anywhere-analysis/tickets/story-qualify-sql-anywhere.md) | 5.2 | false | refine first; HITL; its engine and ODBC row waits for a DevOps-provided SAP engine |

### Wave 6 — ready once waves 1–5 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| 9 REST API adoption | 9.1 | [PostgreSQL SQL query requests run only after strict analysis](tickets/epic-rest-api-adoption/tickets/story-gate-postgresql-requests.md) | 9.3, 2.4, 1.1, 1.2 | true | on the critical path; its real-DB confirmation runs only when designated |
| 4 Contract freeze | 4.1 | [Freeze the framework contracts](tickets/epic-sql-analysis-contract-freeze/tickets/story-freeze-framework-contracts.md) | 1.4, 3.5, 3.6 | false | refine first; HITL: the product owner signs off contract 1.0 |

### Wave 7 — ready once waves 1–6 are done

| Epic | Entry | Title | After | Refined | Board note |
| --- | --- | --- | --- | --- | --- |
| 9 REST API adoption | 9.2 | [SQL Server SQL query requests run only after strict analysis](tickets/epic-rest-api-adoption/tickets/story-gate-sql-server-requests.md) | 9.1, 8.4, 1.1, 1.2 | true | on the critical path; its real-DB confirmation runs only when designated |

## Critical path

The longest remaining chain from `tickets.py status` has 7 entries. It sets the minimum number of waves. A chain of equal length starts at 1.1 instead of 2.5, because 2.1 waits on both of them.

| Step | Entry | Epic | Title | Refined |
| --- | --- | --- | --- | --- |
| 1 | 2.5 | 2 PostgreSQL | Re-check Npgquery 1.2.0 for PostgreSQL 18 and scanner tokens | true |
| 2 | 2.1 | 2 PostgreSQL | Parse PostgreSQL SQL offline | true |
| 3 | 2.2 | 2 PostgreSQL | Report PostgreSQL query facts | true |
| 4 | 2.3 | 2 PostgreSQL | Supply the PostgreSQL dialect rules | true |
| 5 | 2.4 | 2 PostgreSQL | Qualify the PostgreSQL adapter | true |
| 6 | 9.1 | 9 REST API adoption | PostgreSQL SQL query requests run only after strict analysis | true |
| 7 | 9.2 | 9 REST API adoption | SQL Server SQL query requests run only after strict analysis | true |

```mermaid
flowchart LR
  n2_5["2.5 Re-check Npgquery"] --> n2_1["2.1 Parse PostgreSQL"] --> n2_2["2.2 PostgreSQL facts"] --> n2_3["2.3 PostgreSQL rules"] --> n2_4["2.4 Qualify PostgreSQL"] --> n9_1["9.1 PostgreSQL gate"] --> n9_2["9.2 SQL Server gate"]
  n1_1["1.1 Registry and pipeline"] --> n2_1
```

## Blockers and human decisions

| Status | Decision or wait | Who decides or acts | What it holds | What happens for each answer |
| --- | --- | --- | --- | --- |
| ⏳ Pending | Start implementation | The user | Every wave; no product code is written before it (AGENTS.md: plan before code) | Yes: build wave 1 (1.1, 2.5). No: the plan stays as it is |
| ⏳ Pending | Approve the restructure: framework story 5 moved to the contract freeze epic (4.1), and the REST API adoption is listed last | The user | Nothing scheduled; the waves are the same either way | Yes: keep it. No: move 4.1 back to the framework epic and list the REST API adoption third, and `tickets.py` then reports an `order_conflict` |
| 📝 Draft | Refine six entries: 3.1, 3.5, 3.6, 4.1, 5.3, 9.3 (`refined: false`) | The user approves Requirements and Verification | Only the entry itself; `next` lists it under `ready_to_refine` when its prerequisites are done | Approved: the entry starts in its wave. Not approved: the entry and its dependants wait (3.5 → 3.6 → 4.1 → MySQL and MariaDB; 9.3 → 9.1 → 9.2) |
| 🧑 HITL | Contract 1.0 sign-off in 4.1; golden review in 8.4 | The product owner; a reviewer | The story's own acceptance | The story is accepted after the sign-off |
| 🔵 Opt-in | `RealDb` checks: spike 3.1 and the real-database rows of 2.4, 3.6, 5.3, 8.4, 9.1 and 9.2 | DevOps provides the database; the user designates the test | No wave: offline verification proceeds, and the claim stays marked unverified until the test runs | When designated, the test runs, removes everything it created and reports the removal |
| 💤 Not scheduled | MySQL (6) and MariaDB (7) placeholders | The user's go-ahead to write their stories | Nothing in this plan | Their stories are written from the vendor documentation and join the board after contract 1.0 (4.1) |

## Status board

Generated from `tickets.py status initiative-sql-analysis` on 2026-12-15; regenerate it after any ticket change and never edit a status by hand. Refinement comes from each leaf file's `refined`, the BMAD status from its `status` (set by `tickets.py mark`), and the board state from that status (`tickets.py` maps it).

| Your word | BMAD field and value | Board state |
| --- | --- | --- |
| Draft | `refined: false` (status `draft` or not set) | 📋 backlog |
| Approved | `refined: true`, status `ready-for-dev` (or not set) | 📋 backlog |
| Doing | status `in-progress` (or `blocked`, which also shows as in-progress) | 🔨 in-progress |
| Review | status `in-review` or `built` | 🔍 review |
| Done | status `done` | 🏁 done |
| Dropped | status `dropped`; kept for history and its id is never reused | 🗑️ dropped |

⚪ not set means the leaf file has no `status` yet, which `tickets.py` reads as backlog. 🗂️ planned means the entry has no leaf file yet (`tickets.py pull` writes one). Dropped tickets keep their last `refined` value.

### Status counts per epic

| Epic | Tickets | Refinement | BMAD status | Board state |
| --- | --- | --- | --- | --- |
| 1 SQL Analysis framework: Core, Toolkit and conformance kit | 4 | 📝 Draft 0 · ✅ Approved 4 | ⚪ not set 4 | 📋 backlog 4 |
| 2 PostgreSQL SQL analysis | 6 | 📝 Draft 0 · ✅ Approved 6 | ⚪ not set 6 | 📋 backlog 6 |
| 3 Firebird SQL analysis for SQL Account | 7 | 📝 Draft 6 · ✅ Approved 1 | ⚪ not set 4 · 🗑️ dropped 3 | 🗂️ planned 1 · 📋 backlog 3 · 🗑️ dropped 3 |
| 4 Framework contract 1.0 freeze | 1 | 📝 Draft 1 · ✅ Approved 0 | ⚪ not set 1 | 📋 backlog 1 |
| 5 SAP SQL Anywhere SQL analysis | 3 | 📝 Draft 1 · ✅ Approved 2 | ⚪ not set 3 | 📋 backlog 3 |
| 6 MySQL SQL analysis (placeholder) | 1 | 📝 Draft 1 · ✅ Approved 0 | 🗑️ dropped 1 | 🗑️ dropped 1 |
| 7 MariaDB SQL analysis (placeholder) | 1 | 📝 Draft 1 · ✅ Approved 0 | 🗑️ dropped 1 | 🗑️ dropped 1 |
| 8 SQL Server T-SQL analysis | 4 | 📝 Draft 0 · ✅ Approved 4 | ⚪ not set 4 | 📋 backlog 4 |
| 9 REST API SQL requests run only after strict analysis | 3 | 📝 Draft 1 · ✅ Approved 2 | ⚪ not set 3 | 📋 backlog 3 |
| **Total** | **30** | 📝 Draft 11 · ✅ Approved 19 | ⚪ not set 25 · 🗑️ dropped 5 | 🗂️ planned 1 · 📋 backlog 24 · 🗑️ dropped 5 |

### Every ticket

Rows are in build order. Prerequisites are the ticket's declared `after` as `<epic id>.<entry id>`; an epic gate waits for that ticket or epic to be done.

| Epic | Ref | Title | Type | Refinement | BMAD status | Board state | Prerequisites |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 SQL Analysis framework: Core, Toolkit and conformance kit | 1.1 | [Analyze through the dialect registry and pipeline](tickets/epic-sql-analysis-framework/tickets/story-analyze-through-registry.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | — |
| 1 SQL Analysis framework: Core, Toolkit and conformance kit | 1.2 | [Evaluate CRUD profile v2 in Core](tickets/epic-sql-analysis-framework/tickets/story-evaluate-crud-profile-in-core.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 1.1 |
| 1 SQL Analysis framework: Core, Toolkit and conformance kit | 1.3 | [Build the parser Toolkit](tickets/epic-sql-analysis-framework/tickets/story-build-parser-toolkit.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 1.1 |
| 1 SQL Analysis framework: Core, Toolkit and conformance kit | 1.4 | [Ship the conformance kit](tickets/epic-sql-analysis-framework/tickets/story-ship-conformance-kit.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 1.2, 1.3 |
| 2 PostgreSQL SQL analysis | 2.5 | [Re-check Npgquery 1.2.0 for PostgreSQL 18 and scanner tokens](tickets/epic-postgresql-analysis/tickets/spike-recheck-npgquery-postgresql-18.md) | spike | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | — |
| 2 PostgreSQL SQL analysis | 2.1 | [Parse PostgreSQL SQL offline](tickets/epic-postgresql-analysis/tickets/story-parse-postgresql.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 2.5, 1.1 |
| 2 PostgreSQL SQL analysis | 2.6 | [Rewrite PostgreSQL named placeholders with our own lexer](tickets/epic-postgresql-analysis/tickets/story-rewrite-postgresql-placeholders.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 2.5, 2.1, 1.3 |
| 2 PostgreSQL SQL analysis | 2.2 | [Report PostgreSQL query facts](tickets/epic-postgresql-analysis/tickets/story-report-query-facts.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 2.1 |
| 2 PostgreSQL SQL analysis | 2.3 | [Supply the PostgreSQL dialect rules](tickets/epic-postgresql-analysis/tickets/story-evaluate-crud-profile.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 2.2, 1.2 |
| 2 PostgreSQL SQL analysis | 2.4 | [Qualify the PostgreSQL adapter](tickets/epic-postgresql-analysis/tickets/story-qualify-postgresql.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 2.3, 2.6, 1.4 |
| 3 Firebird SQL analysis for SQL Account | 3.2 | [Parse Firebird SQL offline with our own parser](tickets/epic-firebird-analysis/tickets/story-parse-firebird.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 1.1, 1.3 |
| 3 Firebird SQL analysis for SQL Account | 3.5 | [Report Firebird facts and evaluate CRUD profile v2](tickets/epic-firebird-analysis/tickets/story-report-firebird-facts.md) | story | 📝 Draft | ⚪ not set | 📋 backlog | 3.2, 1.2 |
| 3 Firebird SQL analysis for SQL Account | 3.6 | [Qualify the Firebird adapter](tickets/epic-firebird-analysis/tickets/story-qualify-firebird.md) | story | 📝 Draft | ⚪ not set | 📋 backlog | 3.5, 1.4 |
| 3 Firebird SQL analysis for SQL Account | 3.1 | Prove Firebird prepare as a safe oracle (no leaf file yet) | spike | 📝 Draft | ⚪ not set | 🗂️ planned | — |
| 3 Firebird SQL analysis for SQL Account | 3.4 | [Prove the btyacc to C# parser table build](tickets/epic-firebird-analysis/tickets/spike-prove-btyacc-csharp-tables.md) | spike | 📝 Draft | 🗑️ dropped | 🗑️ dropped | — |
| 3 Firebird SQL analysis for SQL Account | 3.3 | [Approve the clean-room protocol for the Firebird package](tickets/epic-firebird-analysis/tickets/spike-record-firebird-license-decision.md) | spike | 📝 Draft | 🗑️ dropped | 🗑️ dropped | — |
| 3 Firebird SQL analysis for SQL Account | 3.7 | [Calibrate the own-parser effort on a Firebird SELECT subset](tickets/epic-firebird-analysis/tickets/spike-calibrate-firebird-own-parser.md) | spike | 📝 Draft | 🗑️ dropped | 🗑️ dropped | 1.3 |
| 4 Framework contract 1.0 freeze | 4.1 | [Freeze the framework contracts](tickets/epic-sql-analysis-contract-freeze/tickets/story-freeze-framework-contracts.md) | story | 📝 Draft | ⚪ not set | 📋 backlog | 1.4, 3.5, 3.6 |
| 5 SAP SQL Anywhere SQL analysis | 5.1 | [Parse SQL Anywhere offline](tickets/epic-sql-anywhere-analysis/tickets/story-parse-sql-anywhere.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 1.1, 1.3 |
| 5 SAP SQL Anywhere SQL analysis | 5.2 | [Map SQL Anywhere facts and CRUD profile](tickets/epic-sql-anywhere-analysis/tickets/story-map-sql-anywhere.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 5.1, 1.2 |
| 5 SAP SQL Anywhere SQL analysis | 5.3 | [Qualify SAP SQL Anywhere](tickets/epic-sql-anywhere-analysis/tickets/story-qualify-sql-anywhere.md) | story | 📝 Draft | ⚪ not set | 📋 backlog | 5.2 |
| 6 MySQL SQL analysis (placeholder) | 6.1 | [Approve the clean-room protocol for the MySQL package](tickets/epic-mysql-analysis/tickets/spike-approve-mysql-clean-room.md) | spike | 📝 Draft | 🗑️ dropped | 🗑️ dropped | 4.1 (epic gate) |
| 7 MariaDB SQL analysis (placeholder) | 7.1 | [Approve the clean-room protocol for the MariaDB package](tickets/epic-mariadb-analysis/tickets/spike-approve-mariadb-clean-room.md) | spike | 📝 Draft | 🗑️ dropped | 🗑️ dropped | epic 6 (epic gate) |
| 8 SQL Server T-SQL analysis | 8.1 | [Parse T-SQL offline](tickets/epic-sql-server-analysis/tickets/story-parse-t-sql-offline.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 1.1 |
| 8 SQL Server T-SQL analysis | 8.2 | [Report T-SQL facts and effects](tickets/epic-sql-server-analysis/tickets/story-report-t-sql-facts-and-effects.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 8.1 |
| 8 SQL Server T-SQL analysis | 8.3 | [Evaluate T-SQL with name binding](tickets/epic-sql-server-analysis/tickets/story-evaluate-t-sql-with-name-binding.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 8.2, 1.2 |
| 8 SQL Server T-SQL analysis | 8.4 | [Qualify SQL Server](tickets/epic-sql-server-analysis/tickets/story-qualify-sql-server.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 8.3, 1.4 |
| 9 REST API SQL requests run only after strict analysis | 9.3 | [PostgreSQL requests execute exactly the analyzed positional text](tickets/epic-rest-api-adoption/tickets/story-execute-postgresql-analyzed-text.md) | story | 📝 Draft | ⚪ not set | 📋 backlog | 2.1, 2.6, 1.1 |
| 9 REST API SQL requests run only after strict analysis | 9.1 | [PostgreSQL SQL query requests run only after strict analysis](tickets/epic-rest-api-adoption/tickets/story-gate-postgresql-requests.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 9.3, 2.4, 1.1, 1.2 |
| 9 REST API SQL requests run only after strict analysis | 9.2 | [SQL Server SQL query requests run only after strict analysis](tickets/epic-rest-api-adoption/tickets/story-gate-sql-server-requests.md) | story | ✅ Approved (ready-for-dev) | ⚪ not set | 📋 backlog | 9.1, 8.4, 1.1, 1.2 |

## Next step

After the user approves implementation, start wave 1 in a fresh chat with the build skill: 1.1, [Analyze through the dialect registry and pipeline](tickets/epic-sql-analysis-framework/tickets/story-analyze-through-registry.md), and the spike 2.5, [Re-check Npgquery 1.2.0 for PostgreSQL 18 and scanner tokens](tickets/epic-postgresql-analysis/tickets/spike-recheck-npgquery-postgresql-18.md).
