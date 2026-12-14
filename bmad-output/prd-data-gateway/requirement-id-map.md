# Requirement id map — data gateway PRD

**Answer first.** The [initiative PRD](prd-data-gateway.md) was reshaped to the `prd` template on 2026-12-14. The old ids FR-01…FR-36 and NFR-01…NFR-14 no longer exist. This table maps each old id, exactly once, to its new PRD id(s) and to the epic that now holds its detail. Use it to update every citation in the epics and stories.

New id kinds: `OKR-N` key result, `INV-N` invariant, `CAP-N` capability, `E01`…`E16` epic. Epic ↔ folder: E01 R1 console shell, E02 R2 system store, E03 core pipeline, E04 R3 connections, E05 R4 schema and monitoring, E06 R5 query, E07 R6 mutations, E08 R7 MCP and remaining, E09 Firebird, E10 SAP SQL Anywhere, E11 PostgreSQL, E12 MySQL, E13 MariaDB, E14 SQL Server 2012+, E15 SQL Server 2008 / 2008 R2, E16 Oracle (placeholder). See the PRD [Epic map](prd-data-gateway.md#epic-map).

| Old id | Old handle | New id(s) | Detail now lives in | Note |
|---|---|---|---|---|
| FR-01 | Zero-config start | OKR-1, CAP-2 | Moved to epic E02 (and E01 for the console) | |
| FR-02 | Store switch | CAP-2 | Moved to epic E02; flagged providers to E08 | Flagged providers named: MySQL, MariaDB, Firebird (no Oracle store provider while Oracle is ignored, Decision O1) |
| FR-03 | Key ring and canary | CAP-3 | Moved to epic E02 | |
| FR-04 | Key mismatch and credential recovery | CAP-3 | Moved to epics E02 (startup flag) and E04 (recovery) | |
| FR-05 | System mode | CAP-4 | Moved to epic E02 | |
| FR-06 | Runtime settings | CAP-4 | Moved to epic E02 | |
| FR-07 | Connect test only | CAP-6, INV-18 | Moved to epic E04; each dialect pack's Connect story (E09–E15) | |
| FR-08 | Connection CRUD and health conditions | CAP-6, INV-17, INV-19 | Moved to epics E04 and E05 (health monitor) | |
| FR-09 | Connection environment | CAP-6, INV-16 | Moved to epic E04 | |
| FR-10 | Connection policy | CAP-6, INV-5, INV-8, INV-9 | Moved to epic E04 | Write caps `maxInsertRows` / `maxAffectedRows` removed (Decision P5); one fixed 1,000-row write limit in INV-8 and INV-9; caps deferred as OQ-1 |
| FR-11 | System-entity lists | CAP-5, OKR-2 | Moved to epics E02 (kernel), E04, E05, E08 | |
| FR-12 | Analyze runs and snapshots | CAP-7 | Moved to epic E05; catalog SQL to E09–E15 | |
| FR-13 | Annotations | CAP-7 | Moved to epic E05 | Data sensitivity out of scope (Decision P4) |
| FR-14 | SDL and CSDL projection | CAP-7 | Moved to epic E05; native type mapping to E09–E15 | |
| FR-15 | GraphQL reads | CAP-10, CAP-9, INV-3 | Moved to epics E03 (operators) and E06; dialect read SQL to E09–E15 | Evidence now golden SQL per dialect; real same-rows checks on the Real-DB claims list |
| FR-16 | Keyset cursor pages | CAP-10, OKR-2 | Moved to epics E03 and E06 | |
| FR-17 | OData reads | CAP-10, OKR-2 | Moved to epics E03 and E06 | |
| FR-18 | MCP learn, validate, annotate | CAP-12 | Moved to epic E08 | |
| FR-19 | MCP execute rule | CAP-12, OKR-3, INV-16 | Moved to epic E08 | |
| FR-20 | MCP API keys and install | CAP-12 | Moved to epic E08 | |
| FR-21 | GraphQL mutations | CAP-11, INV-10, INV-11 | Moved to epics E03 and E07; dialect write SQL to E09–E15 | |
| FR-22 | OData mutations | CAP-11, INV-11 | Moved to epics E03 and E07 | |
| FR-23 | Dialect packs in O1 order | CAP-13 | Moved to epics E09–E15; E16 placeholder | Supported minimum per dialect in the PRD scope table |
| FR-24 | Console pages | CAP-1, INV-24 | Moved to the epic that adds each page (E01–E08) | |
| FR-25 | Dry run header | CAP-10, CAP-11, INV-15 | Moved to epics E06 and E07 | |
| FR-26 | Playground Dry run checkbox | CAP-10 | Moved to epic E06 | |
| FR-27 | Console Connect stepper | CAP-6, INV-18 | Moved to epic E04 | |
| FR-28 | Background job engine | CAP-8 | Moved to epic E05 | |
| FR-29 | Background job management | CAP-8 | Moved to epic E05 | |
| FR-30 | Connection health check job | CAP-8, INV-21 | Moved to epic E05 | |
| FR-31 | Schema drift check and stall reaper | CAP-8 | Moved to epic E05 | |
| FR-32 | Console shell and BFF | CAP-1 | Moved to epic E01 | |
| FR-33 | MariaDB dialect | CAP-13 | Moved to epic E13 | |
| FR-34 | SAP SQL Anywhere dialect | CAP-13 | Moved to epic E10 | |
| FR-35 | SQL Server 2008 / 2008 R2 dialect | CAP-13 | Moved to epic E15 | |
| FR-36 | Upsert by primary key | CAP-11, INV-12, INV-13, INV-14 | Moved to epics E03 (contract), E07 (endpoints), E08 (MCP), E09–E15 (syntax) | Identity rule per Decision P3: omitted key generated, supplied key written |
| NFR-01 | Parameters and snapshot identifiers | INV-1, INV-2, INV-3 | — | |
| NFR-02 | No secret in responses or logs | INV-19 | — | |
| NFR-03 | Limits | INV-5, INV-7, INV-8, INV-9 | — | Write limit restated per Decision P5: insert rejected before SQL; update, delete, upsert roll back |
| NFR-04 | Deterministic SQL | INV-4 | — | |
| NFR-05 | Error envelopes and registry | INV-20 | — | |
| NFR-06 | Console design and FSD | INV-24 | — | FSD (steiger) part is an architecture rule held by spine AD-23 |
| NFR-07 | Legacy unchanged | INV-25 | — | |
| NFR-08 | .NET 10, latest drivers, latest server first | CAP-13 | — | Latest-first and supported minimum in CAP-13 and the scope table; stack versions held by the spine Stack table (AD-2, AD-22) |
| NFR-09 | Minimal APIs, DDD/FSD, OpenAPI | removed | — | Removed (architecture rule, not a product requirement): held by spine AD-23 and detail design 10 |
| NFR-10 | One service, one port, ingress `/mcp`, single instance | INV-23 | — | |
| NFR-11 | Native type binding, large decimals as strings | INV-6 | — | |
| NFR-12 | Background load bound, advisory health | INV-21, INV-17 | — | Evidence now a fake clock and mocked driver over 100 connections; real-load claims on the Real-DB claims list |
| NFR-13 | Store outage and read-through cache | INV-22 | — | |
| NFR-14 | Testing policy | INV-26, INV-27 | — | |
