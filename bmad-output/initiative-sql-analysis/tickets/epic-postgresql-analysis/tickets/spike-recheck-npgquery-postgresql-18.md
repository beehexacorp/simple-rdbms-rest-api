---
id: 5
type: spike
title: "Re-check Npgquery 1.2.0 for PostgreSQL 18 and scanner tokens"
parent: "epic-postgresql-analysis"
covers: []
okrs: []
invariants: ["INV-1"]
context: ["simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md", "simple-rdbms-rest-api/bmad-output/research-sql-safety/postgresql-18.6-probe/README.md"]
after: []
refined: true
hitl: false
risk: high
---

# Re-check Npgquery 1.2.0 for PostgreSQL 18 and scanner tokens

## Description

Story 1 pins the .NET wrapper of libpg_query, and story 6 needs a libpg_query oracle for our own lexer (E5). The dialect compiler research leaves two questions open: Npgquery's README lists PostgreSQL versions up to 17 while the project probe reported version 180006, and the research did not verify whether a .NET wrapper exposes libpg_query's scanner (`pg_query_scan`) tokens (research open questions 4 and 5). The [PostgreSQL profile](../../../../../dialect-parser/postgresql-profile-v1.md) already names Npgquery's `Parser.QuickScan` for token kinds and ranges; this spike confirms whether it returns the libpg_query scanner tokens with byte offsets that the E5 differential needs. This offline spike, time-boxed to 1 working day, answers both before story 1 starts.

## Requirements

- WHEN the spike loads Npgquery 1.2.0, the spike shall record the libpg_query and PostgreSQL versions the native library reports.
- WHEN the spike parses a statement form that the PostgreSQL 18 release notes list as new, the spike shall record whether Npgquery accepts it.
- WHEN the spike reads the Npgquery 1.2.0 and pgsqlparser 2.1.0 APIs, the spike shall record whether each exposes scanner tokens with byte offsets.
- IF neither wrapper exposes scanner tokens, THEN the spike shall record the fallback oracle for story 6: libpg_query parse locations and statement spans.
- WHEN the answers are recorded, the spike shall name the wrapper that story 1 pins and the reason.
- IF Npgquery lacks PostgreSQL 18 support or scanner access, THEN the spike shall record the package fallback: a pinned libpg_query build or option B.
- WHEN 1 working day has passed, the spike shall stop and record its answers and open items.

## Invariants & Boundaries

- Binding invariants: `INV-1` (offline): the spike uses no database server; it reruns only the offline parts of the probe.
- Must not change: the PostgreSQL 18.6 target and libpg_query 18.1.0 baseline~~, unless the spike shows the wrapper is not a PostgreSQL 18 build; then the user decides~~. If the wrapper is not a PostgreSQL 18 build, the spike records the fallback (Decision (R&D, 2026-12-15)); the target and baseline stay.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| Version | Npgquery 1.2.0 version call on Linux x64, .NET 8 | Reported libpg_query and PostgreSQL version strings | Spike note |
| PostgreSQL 18 syntax | One statement form new in the PostgreSQL 18 release notes, cited with its release-note section | Accepted, or the exact error | Spike note |
| Scanner tokens | Npgquery 1.2.0 and pgsqlparser 2.1.0 public APIs | Yes or no per wrapper, with the API member name when yes | Spike note |
| Fallback | Npgquery lacks PostgreSQL 18 support or scanner access | Recorded fallback for the package: a pinned libpg_query build or option B, with the reason | Spike note |
| Decision | Answers above | Chosen wrapper and E5 oracle form for story 6 | Dated `Decision:` in the epic Notes |

Verify: Read the dated spike decision in the epic Notes; it names the wrapper, its reported PostgreSQL version and the E5 oracle form.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-postgresql-analysis/epic-postgresql-analysis.md, section Notes
- research — simple-rdbms-rest-api/bmad-output/research-dialect-compiler/research-dialect-compiler.md, sections 7, 8.7 and Open questions 4 and 5
- probe — simple-rdbms-rest-api/bmad-output/research-sql-safety/postgresql-18.6-probe/README.md
- upstream — https://www.nuget.org/packages/Npgquery/1.2.0, https://github.com/pganalyze/libpg_query/releases/tag/18.1.0

## Notes

- Decision: 2026-12-15 (product owner, ticket pass for Decision Z7). New spike from the research's time-critical item: re-check the PostgreSQL 18 status of Npgquery 1.2.0 versus pgsqlparser 2.1.0 before the PostgreSQL story starts.
- ~~Open question: What time box does the user set for this spike? No estimate is given.~~ Resolved below.
- Decision (R&D, 2026-12-15): the time box is 1 working day. If Npgquery lacks PostgreSQL 18 support or scanner access, the spike records the fallback for the PostgreSQL package per the [compiler design](../../../../../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7): a pinned libpg_query build, or option B (our own PostgreSQL parser) for that package only. Either is a package-internal change behind `IDialectFrontEnd`.
