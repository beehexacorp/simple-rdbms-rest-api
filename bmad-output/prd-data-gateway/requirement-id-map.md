# Requirement id map — data gateway PRD

**Answer first.** The [initiative PRD](prd-data-gateway.md) was reshaped to the `prd` template on 2026-12-14. The old ids FR-01…FR-36 and NFR-01…NFR-14 no longer exist. On the same day, Decisions Z2–Z5 replaced the epic map E01–E16 with nine epics E01–E09, one per UI-visible slice U1–U9, and moved MCP agent access and the further dialect adapters to the [Product Roadmap](../../docs/ProductRoadmap.md#data-gateway). The first table maps each old epic id to the new epics; the second maps each old requirement id, exactly once, to its new PRD id(s) and to the epic that now holds its detail. Use both to update every citation in the epics and stories.

New id kinds: `OKR-N` key result, `INV-N` invariant, `CAP-N` capability, `E01`…`E09` epic. Epic ↔ slice: E01 U1 Console shell and gateway health, E02 U2 System store, key ring and settings, E03 U3 Connect to PostgreSQL, E04 U4 Analyze and annotate a PostgreSQL schema, E05 U5 Preview PostgreSQL SQL in the playground, E06 U6 Read and page PostgreSQL rows, E07 U7 Write PostgreSQL rows from the playground, E08 U8 Monitor connections and background jobs, E09 U9 Firebird end to end. See the PRD [Epic map](prd-data-gateway.md#epic-map) and the spine [Delivery slices](../arch-data-gateway/arch-data-gateway.md#delivery-slices). Roadmap ids: OKR-3, INV-16, CAP-12 and UJ-4 stay reserved for MCP agent access.

## Old epic ids (E01–E16, until 2026-12-14) → new epics

| Old id | Old epic | New epic(s) | Note |
|---|---|---|---|
| E01 | Console shell and BFF (R1) | E01 | System-mode bar placeholder and MCP install entry → roadmap |
| E02 | System store (R2) | E02 | System-mode API, mode cache entry and mode bar → roadmap |
| E03 | Core pipeline | E03 (contracts, registry, open and classification), E05 (validator, translators, read generator, golden harness, dry run), E06 (read execution), E07 (write generator, write execution) | Fake dialect pack stays a unit-test seam, not an acceptance surface (Decision Z4) |
| E04 | Connections (R3) | E03 | Environment, environment filter and MCP badge → roadmap |
| E05 | Schema and monitoring (R4) | E04 (analyze, explorer, annotations), E05 (SDL, CSDL, endpoint wiring, dry run), E07 (mutation dry run), E08 (jobs, health, drift) | |
| E06 | Query (R5) | E05 (dry-run parts), E06 | Environment and system-mode badges → roadmap |
| E07 | Mutations (R6) | E07 | |
| E08 | MCP and remaining (R7) | Roadmap (MCP stories 1–4, `mysql` and `mariadb` store providers); E09 (Firebird store provider); cross-epic task (Real-DB claims list) | |
| E09 | Firebird dialect pack | E09 | No longer the reference dialect (Decision Z3) |
| E10 | SAP SQL Anywhere dialect pack | Roadmap, adapter 1 | |
| E11 | PostgreSQL dialect pack | E03 (Connect), E04 (Analyze), E05 (Read SQL goldens, SDL and CSDL fragment goldens), E06 (mocked-driver execution), E07 (Write SQL and errors) | The reference dialect (Decision Z3) |
| E12 | MySQL dialect pack | Roadmap, adapter 2 | |
| E13 | MariaDB dialect pack | Roadmap, adapter 3 | |
| E14 | SQL Server 2012+ dialect pack | Roadmap, adapter 4 | |
| E15 | SQL Server 2008 / 2008 R2 dialect pack | Roadmap, adapter 5 | |
| E16 | Oracle dialect pack (placeholder) | Set aside (OQ-5) | |

## Old requirement ids → new ids

| Old id | Old handle | New id(s) | Detail now lives in | Note |
|---|---|---|---|---|
| FR-01 | Zero-config start | OKR-1, CAP-2 | Epic E02 (and E01 for the console) | |
| FR-02 | Store switch | CAP-2 | Epic E02; Firebird flagged provider in E09 | Flagged provider in release 1: Firebird. `mysql` and `mariadb` → roadmap with their adapters (Decision Z3); no Oracle store provider |
| FR-03 | Key ring and canary | CAP-3 | Epic E02 | |
| FR-04 | Key mismatch and credential recovery | CAP-3 | Epics E02 (startup flag) and E03 (recovery) | |
| FR-05 | System mode | — (roadmap) | [Product Roadmap: MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) | Moved with MCP (Decision Z2); CAP-4 now holds settings only |
| FR-06 | Runtime settings | CAP-4 | Epic E02 | |
| FR-07 | Connect test only | CAP-6, INV-18 | Epic E03 (PostgreSQL); E09 (Firebird) | |
| FR-08 | Connection CRUD and health conditions | CAP-6, INV-17, INV-19 | Epics E03 and E08 (health monitor) | |
| FR-09 | Connection environment | INV-16 (roadmap) | [Product Roadmap: MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) | Moved with MCP (Decision Z2) |
| FR-10 | Connection policy | CAP-6, INV-5, INV-8, INV-9 | Epic E03 | Write caps `maxInsertRows` / `maxAffectedRows` removed (Decision P5); one fixed 1,000-row write limit in INV-8 and INV-9; caps deferred as OQ-1 |
| FR-11 | System-entity lists | CAP-5, OKR-2 | Epics E02 (kernel), E03, E04, E08 | MCP key list → roadmap |
| FR-12 | Analyze runs and snapshots | CAP-7 | Epic E04; Firebird catalog SQL in E09 | |
| FR-13 | Annotations | CAP-7 | Epic E04 | Data sensitivity out of scope (Decision P4) |
| FR-14 | SDL and CSDL projection | CAP-7 | Epic E05; Firebird type mapping in E09 | |
| FR-15 | GraphQL reads | CAP-10, CAP-9, INV-3 | Epics E05 (operators, translator, dry run) and E06; Firebird read SQL in E09 | Evidence now golden SQL per dialect; real same-rows checks on the Real-DB claims list |
| FR-16 | Keyset cursor pages | CAP-10, OKR-2 | Epics E05 (seek SQL) and E06 | |
| FR-17 | OData reads | CAP-10, OKR-2 | Epics E05 and E06 | |
| FR-18 | MCP learn, validate, annotate | CAP-12 (roadmap) | [Product Roadmap: MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) | Decision Z2 |
| FR-19 | MCP execute rule | CAP-12, OKR-3, INV-16 (roadmap) | [Product Roadmap: MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) | Decisions Z2 and Z5 |
| FR-20 | MCP API keys and install | CAP-12 (roadmap) | [Product Roadmap: MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) | Decision Z2 |
| FR-21 | GraphQL mutations | CAP-11, INV-10, INV-11 | Epic E07; Firebird write SQL in E09 | |
| FR-22 | OData mutations | CAP-11, INV-11 | Epic E07 | |
| FR-23 | Dialect packs in O1 order | CAP-13 | Epics E03–E07 (PostgreSQL parts), E09 (Firebird); other adapters on the [Product Roadmap](../../docs/ProductRoadmap.md#further-dialect-adapters) | Order replaced by Decision Z3; supported minimum per dialect in the PRD scope table |
| FR-24 | Console pages | CAP-1, INV-24 | The epic that adds each page (E01–E09) | |
| FR-25 | Dry run header | CAP-10, CAP-11, INV-15 | Epics E05 (reads) and E07 (writes) | |
| FR-26 | Playground Dry run checkbox | CAP-10 | Epic E05 | |
| FR-27 | Console Connect stepper | CAP-6, INV-18 | Epics E03 (test, save) and E04 (analyze step) | |
| FR-28 | Background job engine | CAP-8 | Epic E08 | |
| FR-29 | Background job management | CAP-8 | Epic E08 | |
| FR-30 | Connection health check job | CAP-8, INV-21 | Epic E08 | |
| FR-31 | Schema drift check and stall reaper | CAP-8 | Epic E08 | |
| FR-32 | Console shell and BFF | CAP-1 | Epic E01 | |
| FR-33 | MariaDB dialect | CAP-13 (roadmap) | [Product Roadmap: Further Dialect Adapters](../../docs/ProductRoadmap.md#further-dialect-adapters), adapter 3 | Decision Z3 |
| FR-34 | SAP SQL Anywhere dialect | CAP-13 (roadmap) | [Product Roadmap: Further Dialect Adapters](../../docs/ProductRoadmap.md#further-dialect-adapters), adapter 1 | Decision Z3 |
| FR-35 | SQL Server 2008 / 2008 R2 dialect | CAP-13 (roadmap) | [Product Roadmap: Further Dialect Adapters](../../docs/ProductRoadmap.md#further-dialect-adapters), adapter 5 | Decision Z3 |
| FR-36 | Upsert by primary key | CAP-11, INV-12, INV-13, INV-14 | Epics E07 (contract, endpoints, PostgreSQL syntax) and E09 (Firebird syntax) | Identity rule per Decision P3: omitted key generated, supplied key written; MCP upsert → roadmap |
| NFR-01 | Parameters and snapshot identifiers | INV-1, INV-2, INV-3 | — | |
| NFR-02 | No secret in responses or logs | INV-19 | — | |
| NFR-03 | Limits | INV-5, INV-7, INV-8, INV-9 | — | Write limit restated per Decision P5: insert rejected before SQL; update, delete, upsert roll back |
| NFR-04 | Deterministic SQL | INV-4 | — | |
| NFR-05 | Error envelopes and registry | INV-20 | — | |
| NFR-06 | Console design and FSD | INV-24 | — | FSD (steiger) part is an architecture rule held by spine AD-23 |
| NFR-07 | Legacy unchanged | INV-25 | — | |
| NFR-08 | .NET 10, latest drivers, latest server first | CAP-13 | — | Latest-first and supported minimum in CAP-13 and the scope table; stack versions held by the spine Stack table (AD-2, AD-22) |
| NFR-09 | Minimal APIs, DDD/FSD, OpenAPI | removed | — | Removed (architecture rule, not a product requirement): held by spine AD-23 and detail design 10 |
| NFR-10 | One service, one port, ingress `/mcp`, single instance | INV-23 | — | Ingress revised by Decision Z2: no gateway path in release 1; `/mcp` returns with MCP |
| NFR-11 | Native type binding, large decimals as strings | INV-6 | — | |
| NFR-12 | Background load bound, advisory health | INV-21, INV-17 | — | Evidence now a fake clock and mocked driver over 100 connections; real-load claims on the Real-DB claims list |
| NFR-13 | Store outage and read-through cache | INV-22 | — | |
| NFR-14 | Testing policy | INV-26, INV-27 | — | |
