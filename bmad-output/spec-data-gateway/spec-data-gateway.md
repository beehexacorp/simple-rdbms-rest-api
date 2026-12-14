---
title: "Simple RDBMS data gateway — specification index"
template: spec
label: "Specification Index"
version: 1.0.0
status: draft
created: "2026-12-14"
updated: "2026-12-14"
sources:
  - ../prd-data-gateway/prd-data-gateway.md
  - ../prd-data-gateway/requirement-id-map.md
  - ../arch-data-gateway/arch-data-gateway.md
  - ../initiative-data-gateway/initiative-data-gateway.md
  - ../../docs/ProductRoadmap.md
---

# Simple RDBMS data gateway — specification index

**Answer first.** Each capability has one canonical contract in the architecture detail designs. This index routes from bounded context → capability → contract → requirement → slice. Release 1 is architecture first, then dialects (Decisions Z3 and Z4, 2026-12-14): the core pipeline and the dialect pack extension contract are designed first ([13](../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md), [13a](../arch-data-gateway/detail-design/13-core-pipeline-contracts.md), [02](../arch-data-gateway/detail-design/02-query-ir-and-dialects.md)), then delivered in nine UI-visible slices U1–U9 (PRD epics E01–E09, [Delivery slices](../arch-data-gateway/arch-data-gateway.md#delivery-slices)); each slice ends with something a person can see, click and test in the console. Release 1 ships two dialects: **PostgreSQL first, the reference dialect of every slice, then Firebird** (U9). MCP agent access and the further dialect adapters are on the [Product Roadmap](../../docs/ProductRoadmap.md#data-gateway) (Decisions Z2 and Z3). Implementation repositories will publish OpenAPI per plane when slices ship ([10](../arch-data-gateway/detail-design/10-minimal-api-catalog.md)).

| Context | Capability | Canonical contract | Requirements | Slice (PRD epic) |
|---|---|---|---|---|
| Console | Gateway skeleton, health, BFF proxy, console shell and navigation | [08 BFF and client](../arch-data-gateway/detail-design/08-bff-and-client.md), [10 Minimal API catalog](../arch-data-gateway/detail-design/10-minimal-api-catalog.md) | CAP-1, OKR-1, INV-20, INV-23, INV-24, INV-25 | U1 (E01) |
| System Administration | Start, store (restart-only switch), key ring and key-mismatch handling, settings, authoritative store data model and per-slice migrations, data-plane read cache | [00 System store and bootstrap](../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md) ([data model](../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#data-model-authoritative-decision-l-2026-12-12)) | CAP-2, CAP-3, CAP-4, CAP-5 (list kernel), OKR-1, OKR-2, INV-5, INV-19, INV-22, INV-27; Firebird flagged store provider CAP-2 (E09) | U2 (E02); Firebird store provider in U9 (E09) |
| All | Repository layout, FSD + DDD, docs layout | [09 Structure](../arch-data-gateway/detail-design/09-structure-fsd-ddd.md) | INV-24, INV-25; the former NFR-09 is spine AD-23 | U1 (E01) |
| All | Minimal API catalog and error-code registry | [10 Minimal API catalog](../arch-data-gateway/detail-design/10-minimal-api-catalog.md) | INV-20, INV-15; spine AD-23 | U1–U9 (E01–E09) |
| All system entities | Search, advanced filter, cursor pagination | [11 List contract](../arch-data-gateway/detail-design/11-system-entity-list-contract.md) | CAP-5, OKR-2, INV-5 | U2 (kernel, settings), U3 (connections), U4 (analyze runs), U8 (jobs and runs) |
| Connection Management | Test (dialect-neutral endpoint), save, manage, policy, recover unreadable credentials (PostgreSQL first) | [01 Connections](../arch-data-gateway/detail-design/01-connections.md) | CAP-6, CAP-3 (recovery), CAP-5, INV-5, INV-7, INV-17, INV-18, INV-19, INV-24; INV-22 as an input owned by E02 | U3 (E03) |
| Connection Management | Connect each dialect (`IConnectionProvider`): drivers, detection, capabilities | [01 Connections](../arch-data-gateway/detail-design/01-connections.md#drivers-decision-2026-12-12-latest-supported-on-net-10), [13 dialect pack](../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md#dialect-pack-the-only-per-dialect-code), [13a dialect pack contract](../arch-data-gateway/detail-design/13-core-pipeline-contracts.md#dialect-pack-contract) | CAP-13, CAP-6, INV-7, INV-18, INV-19 | U3 (PostgreSQL), U9 (Firebird) |
| Data Access | Core pipeline (Decision P1), designed first (Decisions P6 and Z3) and built inside the visible slices (Decision Z4): neutral contracts and dialect-pack registry, QueryIR validator, GraphQL and OData translators, base read and write SQL generators, command executor | [13 Core pipeline and dialect packs](../arch-data-gateway/detail-design/13-core-pipeline-and-dialect-packs.md) with its companion [13a Core pipeline contracts](../arch-data-gateway/detail-design/13-core-pipeline-contracts.md), [02 QueryIR and dialects](../arch-data-gateway/detail-design/02-query-ir-and-dialects.md) | CAP-9, CAP-10, CAP-11, OKR-2, INV-1–INV-13, INV-15, INV-19, INV-20, INV-26 | U3 (contracts, registry, open and classification), U5 (validator, translators, read generator, golden harness), U6 (read execution), U7 (write generator and execution) |
| Data Access | GraphQL SDL and OData CSDL generation (dialect-neutral) | [03 GraphQL](../arch-data-gateway/detail-design/03-graphql.md#sdl-generation-from-snapshot), [04 OData](../arch-data-gateway/detail-design/04-odata.md#edmmodel-from-snapshot) | CAP-7, CAP-10 (dry-run metadata routes), INV-1, INV-2, INV-4, INV-15 | U5 (E05) |
| Schema Catalog | Analyze orchestration (executor, run list), annotate, schema explorer | [06 Analyze and annotations](../arch-data-gateway/detail-design/06-analyze-and-annotations.md) | CAP-7, CAP-6 (Connect stepper analyze step), CAP-5, INV-18, INV-19, INV-24 | U4 (E04) |
| System Administration, Connection Management, Schema Catalog | Background jobs: engine, catalog, management, health conditions and monitor, drift and stall checks | [12 Background jobs](../arch-data-gateway/detail-design/12-background-jobs.md), [01 health conditions](../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12) | CAP-8, CAP-6 (health monitor), INV-7, INV-17, INV-21; testing policy INV-26, INV-27 | U8 (E08) |
| Data Access | Read endpoints per protocol on the core pipeline: `/graphql`, `/odata`, playground with Dry run | [02 QueryIR and dialects](../arch-data-gateway/detail-design/02-query-ir-and-dialects.md), [03 GraphQL](../arch-data-gateway/detail-design/03-graphql.md), [04 OData](../arch-data-gateway/detail-design/04-odata.md) | CAP-10, OKR-2, INV-1, INV-2, INV-3, INV-4, INV-7, INV-15, INV-19, INV-20, INV-24 | U5 (dry run), U6 (reads) |
| Data Access | Cursor pagination | [05 Cursor pagination](../arch-data-gateway/detail-design/05-cursor-pagination.md) | CAP-10, OKR-2, INV-5 | U5 (seek SQL), U6 (Next page) |
| Data Access | Mutation endpoints on the core pipeline, upsert included (the upsert contract is in the core pipeline) | [02 upsert contract](../arch-data-gateway/detail-design/02-query-ir-and-dialects.md#upsert-contract-decision-n-2026-12-14), [03 GraphQL](../arch-data-gateway/detail-design/03-graphql.md#upsert-r6-decision-n-2026-12-14), [04 OData](../arch-data-gateway/detail-design/04-odata.md) | CAP-11, INV-1, INV-7, INV-8, INV-9, INV-10, INV-11, INV-12, INV-13, INV-14, INV-15, INV-19, INV-20, INV-24 | U7 (E07) |
| Console | Pages, stack, beehexa.design | [08 BFF and client](../arch-data-gateway/detail-design/08-bff-and-client.md) | CAP-1, CAP-10 (playground), INV-23, INV-24 | U1–U9 (each slice adds its pages) |
| All | Testing policy and Real-DB claims list | [Spine testing policy](../arch-data-gateway/arch-data-gateway.md#testing-policy-decisions-n4-and-o2) | INV-26, INV-27 | Every epic's Notes; the cross-slice [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) |

## On the Product Roadmap (not in release 1)

| Context | Capability | Design kept | Requirements (reserved) | Roadmap item |
|---|---|---|---|---|
| Agent Access | MCP tools, MCP API keys, install page, execution rule | [07 MCP](../arch-data-gateway/detail-design/07-mcp.md) | CAP-12, OKR-3, INV-16 | [MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) (Decisions Z2 and Z5) |
| System Administration, Connection Management | System mode (`sandbox` / `production`) and connection environment, which exist only to gate MCP execution | [00 System mode](../arch-data-gateway/detail-design/00-system-store-and-bootstrap.md#system-mode-decision-2026-12-11), [01 data model](../arch-data-gateway/detail-design/01-connections.md#data-model-system-store-table-rdbms_connections) | INV-16 | [MCP Agent Access](../../docs/ProductRoadmap.md#mcp-agent-access) (Decision Z2) |
| Connection Management, Data Access | Further dialect packs: SAP SQL Anywhere, MySQL, MariaDB, SQL Server 2012+, SQL Server 2008 / 2008 R2, with the `mysql` and `mariadb` store providers | See [Dialects](#dialect-epics-decision-o3) | CAP-13, CAP-2 | [Further Dialect Adapters](../../docs/ProductRoadmap.md#further-dialect-adapters) (Decision Z3) |

<a id="dialect-epics-decision-o3"></a>

## Dialects (Decisions P1 and Z3)

Each dialect is one dialect pack, the extension contract of the core pipeline (Decision P1), with four parts: Connect (`IConnectionProvider`, connect error codes), Analyze (`ISchemaReader`, `ITypeMapper`: catalog SQL, native → snapshot → GraphQL/EDM type mapping, drift fingerprint query), Read SQL (`ISqlSyntax` read members) and Write SQL and errors (`ISqlSyntax` write and upsert forms, data-plane `IErrorMapper` codes). PostgreSQL's parts are built inside the slices that first show them: Connect in U3, Analyze in U4, Read SQL goldens in U5, mocked-driver execution in U6, Write SQL and errors in U7. Firebird's four parts are U9, each after the PostgreSQL part of the same kind. Requirements: CAP-13, CAP-6, CAP-7, CAP-10, CAP-11, OKR-2, INV-1–INV-4, INV-6, INV-7, INV-12–INV-15, INV-18, INV-19, INV-20, INV-26, INV-27.

| Plan order | Dialect | Slices | Detail design | Research digest |
|---|---|---|---|---|
| 1, reference dialect | PostgreSQL | U3–U7 | [postgresql.md](../arch-data-gateway/detail-design/dialects/postgresql.md) | [dialect-postgresql.md](../research-data-gateway/digests/dialect-postgresql.md) |
| 2 | Firebird | U9 | [firebird.md](../arch-data-gateway/detail-design/dialects/firebird.md) | [dialect-firebird.md](../research-data-gateway/digests/dialect-firebird.md) |
| Roadmap 1 | SAP SQL Anywhere | — | [sql-anywhere.md](../arch-data-gateway/detail-design/dialects/sql-anywhere.md) | [dialect-sql-anywhere.md](../research-data-gateway/digests/dialect-sql-anywhere.md) |
| Roadmap 2 | MySQL | — | [mysql.md](../arch-data-gateway/detail-design/dialects/mysql.md) | [dialect-mysql.md](../research-data-gateway/digests/dialect-mysql.md) |
| Roadmap 3 | MariaDB | — | [mariadb.md](../arch-data-gateway/detail-design/dialects/mariadb.md) | [dialect-mariadb.md](../research-data-gateway/digests/dialect-mariadb.md) |
| Roadmap 4 | SQL Server 2012+ | — | [sql-server.md](../arch-data-gateway/detail-design/dialects/sql-server.md) | [dialect-sql-server.md](../research-data-gateway/digests/dialect-sql-server.md) |
| Roadmap 5 | SQL Server 2008 / 2008 R2 | — | [sql-server-2008.md](../arch-data-gateway/detail-design/dialects/sql-server-2008.md) | [dialect-sql-server-2008.md](../research-data-gateway/digests/dialect-sql-server-2008.md) |
| Set aside (Decision Z3) | Oracle | — | [oracle.md](../arch-data-gateway/detail-design/dialects/oracle.md) | [dialect-oracle.md](../research-data-gateway/digests/dialect-oracle.md) |

## Testing policy (Decisions N4 and O2, 2026-12-14)

- Implement each dialect from the database's official spec and syntax reference; a missing test environment never blocks a story.
- Unit tests mock drivers and assert generated SQL against golden files (the CI gate).
- Database environments are prepared by DevOps and handed over by the user; the plan contains no task to install, download, start or administer database servers, containers or VMs.
- A real-DB test is opt-in (`[Trait("Category","RealDb")]`, skipped by default) and runs only when the user provides a DevOps environment and designates the test. Afterwards, every resource the test created in that database (rows, tables, views, schemas, users) is removed and the removal is reported.
- Claims awaiting a real database are kept in the non-blocking [Real-DB claims list](../initiative-data-gateway/tickets/epic-gw-u9-firebird-end-to-end/tickets/spike-real-db-verification.md) (Decision N5), trimmed to PostgreSQL, Firebird and the release-1 store providers; the roadmap packs' claims return with them.

Requirements: [PRD](../prd-data-gateway/prd-data-gateway.md) (ids CAP-N, OKR-N, INV-N; the old FR/NFR and E01–E16 ids map through the [requirement id map](../prd-data-gateway/requirement-id-map.md)). Decisions: [spine decisions log](../arch-data-gateway/arch-data-gateway.md#decisions-log).
