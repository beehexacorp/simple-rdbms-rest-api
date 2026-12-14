---
id: 1
type: story
title: "Analyze SQL Server 2008 / 2008 R2"
parent: "epic-gw-dialect-sql-server-2008"
covers: ["REQ-02"]
okrs: []
invariants: ["INV-7"]
context: ["simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server-2008.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/dialects/sql-server.md", "simple-rdbms-rest-api/bmad-output/research-data-gateway/digests/dialect-sql-server-2008.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/02-query-ir-and-dialects.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/06-analyze-and-annotations.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/12-background-jobs.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/03-graphql.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/04-odata.md", "simple-rdbms-rest-api/bmad-output/arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md"]
after: [6, "14.1"]
refined: true
hitl: false
risk: high
---

# Analyze SQL Server 2008 / 2008 R2

## Description

A developer analyzes a SQL Server 2008 or 2008 R2 database with the same reader and type map as 2012+ and gets the same snapshot, SDL and CSDL. The catalog SQL uses nothing that 2008 lacks.

## Requirements

- **REQ-02 — Reuse:** WHEN a 2008 server is analyzed, the SQL Server pack shall use the 2012+ schema reader and type mapper unchanged.
- **REQ-02 — Columns query:** WHEN the server major version is 10, the schema reader shall run `columns.sql`, which reads a constant `generated_always_type` of 0.
- **REQ-02 — 2008-safe catalog:** The schema reader shall use only catalog views and columns that exist on SQL Server 2008.
- **REQ-02 — No 2012 functions:** The schema reader shall send no catalog query that contains a token of the 2008 disallowed-token guard.
- **REQ-02 — Command bound:** The schema reader shall run every catalog query on a 2008 server with a command timeout of at most 30 s.
- **REQ-02 — Fingerprint:** WHEN the drift check runs on a 2008 server, the schema reader shall compute the row hashes and the fold in the gateway.
- **REQ-02 — Types:** WHEN a 2008 schema is analyzed, the type mapper shall map `date`, `time(n)`, `datetime2(n)` and `datetimeoffset(n)` as in the 2012+ type map.

## Invariants & Boundaries

- Binding invariants: `INV-7` (each catalog command ≤ 30 s)
- Must not change: the 2012+ reader, type mapper and goldens (reuse them, do not fork them); the neutral contracts of the [core pipeline](../../../../initiative-data-gateway/tickets/epic-gw-core-pipeline/epic-gw-core-pipeline.md) and E05.
- Out of scope: the 2012+ reader rules themselves ([2012+ Analyze story](../../epic-gw-dialect-sql-server/tickets/story-analyze-sql-server.md)).

## Verification

Fixture: the [SQL Server fixture schema](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#fixture-schema) without `type_zoo.c_json` (37 `type_zoo` columns, 56 in total), scripted through the core story 7 doubles and read with the `ServerInfo` of `10.50.6000` unless stated. The expectations are the 2012+ Analyze goldens with the `c_json` entries removed by the test.

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| AC1-1 (REQ-02 Columns query, Command bound; INV-7) | `ReadAsync` with `ServerInfo` `10.50.6000` and `10.00.6000` | The columns command text equals the `columns.sql` golden, not `columns-2016.sql`; every command has `CommandTimeout 30` and zero parameters | Unit (mocked driver) |
| AC1-2 (REQ-02 2008-safe catalog, No 2012 functions) | The six catalog texts (`tables`, `columns`, `columns-2016`, `keys`, `foreign-keys`, `fingerprint`), scanned for the tokens of the [2008 disallowed-token guard](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#guards-that-keep-the-sql-2008-safe) and for `HASHBYTES` | No token found; every view and column used is in the 2008 list of the [2008 design](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#analyze--catalog-queries) | Unit |
| AC1-3 (REQ-02 Reuse, Types) | The 2008 fixture rows through `ReadAsync`, then the E05 snapshot builder | Raw catalog equals the 2012+ `fixture-rawcatalog.json` without `c_json`; summary `tables 6, views 1, columns 56, unsupportedColumns 3, tablesWithoutPk 1` | Unit (mocked driver) |
| AC1-4 (REQ-02 Fingerprint) | The 56 fingerprint rows of the 2008 fixture with the `ServerInfo` of `10.50.6000` and of `16.00.4135` | The same value on both versions (one code path), different from the 2012+ value with 57 rows | Unit (mocked driver) |
| AC1-5 (REQ-02 Reuse) | The AC1-3 snapshot through the E05 SDL and CSDL generators | Equal to the 2012+ `fixture.graphql` and `fixture.csdl.xml` without the `c_json` field and property | Golden test (no DB) |
| Real DB | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`; claim RD-SS08-3) on a DevOps-prepared SQL Server 2008 or 2008 R2 environment: schemas `gwtest_<run>` and `gwtest_<run>_archive` with the 2008 fixture objects; analyze twice | The catalog queries run unchanged; the summary matches the created schema; the fingerprint is equal on both runs. Cleanup: the test drops the view, tables, alias type and both schemas, and reports a `sys.schemas` query with no `gwtest_%` schema and a `sys.types` query with no test alias type | Real-DB test (opt-in) |

Verify: With a mocked SQL Server 2008 R2 connection, the 2012+ catalog SQL runs unchanged except the columns query without `generated_always_type`, no catalog text contains a 2012-only construct, and the raw catalog, summary, fingerprint, SDL and CSDL equal the 2012+ goldens without the `json` column.

## References

- parent — [epic-gw-dialect-sql-server-2008](../epic-gw-dialect-sql-server-2008.md), section Requirements
- story — [Analyze SQL Server 2012+](../../epic-gw-dialect-sql-server/tickets/story-analyze-sql-server.md) (reader rules, goldens)
- design — [SQL Server 2008 dialect design, Analyze — catalog queries](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#analyze--catalog-queries), [Guards](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#guards-that-keep-the-sql-2008-safe)
- design — [SQL Server 2012+ dialect design, Fixture schema](../../../../arch-data-gateway/detail-design/dialects/sql-server.md#fixture-schema)
- research — [SQL Server 2008 / 2008 R2 dialect digest](../../../../research-data-gateway/digests/dialect-sql-server-2008.md) (D3, D10, D12)

## Notes

- Decision: 2026-12-14 (Decisions O3, P1). Story 1 of the 2008 pack, a delta of the 2012+ Analyze story; takes over the 2008 part of former R5 story 11.
- Decision: 2026-12-14 (source: [2008 design, Analyze — catalog queries](../../../../arch-data-gateway/detail-design/dialects/sql-server-2008.md#analyze--catalog-queries)). Major 10 selects `columns.sql`; `sys.extended_properties` and `sys.partitions` exist on 2008, so comments and row estimates are read as on 2012+; the gateway computes the row hashes, so no `CONCAT` or `HASHBYTES('SHA2_256', …)` is needed.
- Assumption: 2026-12-14 (build mechanics). AC1-2 scans with the design's token list directly, because this story is built before the 2008 Read SQL story that owns the token guard test.
- Assumption: 2026-12-14 (build mechanics). The deltas reuse the 2012+ golden files with the `c_json` entries removed in the test, so a change to the shared reader updates one set of goldens.
- Decision: 2026-12-14 (Decisions N4 and O2). No SQL Server 2008 environment exists: the real-DB case waits; the story is done on mocked-driver and golden evidence.
- Waits on E05 stories 3 and 2 and the 2012+ Analyze story because: `after = [6, "5.3", "5.2", "14.1"]` (snapshot builder, SDL and CSDL generators, the shared reader, fixture and goldens).
- Risk: high — a 2012-only catalog construct would fail every analyze run on a 2008 server, which has no test environment.
- Extra check: rerun AC1-3 with the `ServerInfo` of `10.00.6000` (2008, not R2) and expect the same raw catalog.
- Unknown: On the product roadmap, not in release 1 (Decisions Z2 and Z3, 2026-12-14); does the user bring it back into a plan?
