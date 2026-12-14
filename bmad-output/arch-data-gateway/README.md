# Simple RDBMS data gateway — architecture

**Answer first.** This folder holds the architecture for the new `beehexa.rdbms.gateway` and its `rdbms-console`. Start with the spine. Then open the detail file that matches your task. The legacy Simple RDBMS REST API is out of scope and stays untouched. The SQL Safety plan is a separate plan for the legacy SQL endpoints, outside the data gateway plan (Decision Z1, user, 2026-12-14; supersedes the P4 deferral).

| Reader need | File |
|---|---|
| Overall design, decisions AD-1..AD-28 and the decisions log A–M, N1–N5, O1–O3, P1–P6, Q1–Q4, Y1–Y18 and Z1 (2026-12-14, r14), contract index and capability map, risks, delivery slices (core pipeline, R1–R7) and dialect pack epics, testing policy | [arch-data-gateway.md](arch-data-gateway.md) |
| How the gateway starts, the authoritative system-store data model and settings catalog, the data-plane read cache, how secrets are machine-bound, how to switch store (restart-only), what happens on a key mismatch | [detail-design/00-system-store-and-bootstrap.md](detail-design/00-system-store-and-bootstrap.md) |
| Add, test and manage target connections; connection environment (sandbox/production); connection-string parsing and redaction; drivers per dialect in Decision O1 order incl. SQL Anywhere and SQL Server 2008 | [detail-design/01-connections.md](detail-design/01-connections.md) |
| QueryIR, validator, dialect registry, normalized type map, upsert contract (the `IDialect` compiler contract is superseded by the dialect pack of [13](detail-design/13-core-pipeline-and-dialect-packs.md), Decision P1) | [detail-design/02-query-ir-and-dialects.md](detail-design/02-query-ir-and-dialects.md) |
| One dialect's catalog queries, type map, syntax per area, generated SQL examples and open questions (Decision O3) | [Firebird](detail-design/dialects/firebird.md), [SAP SQL Anywhere](detail-design/dialects/sql-anywhere.md), [PostgreSQL](detail-design/dialects/postgresql.md), [MySQL](detail-design/dialects/mysql.md), [MariaDB](detail-design/dialects/mariadb.md), [SQL Server 2012+](detail-design/dialects/sql-server.md), [SQL Server 2008 / 2008 R2](detail-design/dialects/sql-server-2008.md), [Oracle (ignored for now, Decision O1)](detail-design/dialects/oracle.md) |
| Write GraphQL against a connection | [detail-design/03-graphql.md](detail-design/03-graphql.md) |
| Write OData against a connection | [detail-design/04-odata.md](detail-design/04-odata.md) |
| Page through results with cursors | [detail-design/05-cursor-pagination.md](detail-design/05-cursor-pagination.md) |
| Detect the schema and add notes for agents | [detail-design/06-analyze-and-annotations.md](detail-design/06-analyze-and-annotations.md) |
| Connect an AI agent through MCP; system mode × connection environment rule | [detail-design/07-mcp.md](detail-design/07-mcp.md) |
| Build the console (BFF, pages, setup wizard, design system) | [detail-design/08-bff-and-client.md](detail-design/08-bff-and-client.md) |
| Repository layout (monorepo), FSD + DDD structure for backend and frontend, docs layout | [detail-design/09-structure-fsd-ddd.md](detail-design/09-structure-fsd-ddd.md) |
| Every Minimal API endpoint with its `TypedResults`, errors and slice; the single error-code registry | [detail-design/10-minimal-api-catalog.md](detail-design/10-minimal-api-catalog.md) |
| Search, advanced filter and cursor pagination for system entities | [detail-design/11-system-entity-list-contract.md](detail-design/11-system-entity-list-contract.md) |
| Background jobs (Quartz RAMJobStore + reconciler, job catalog, management) | [detail-design/12-background-jobs.md](detail-design/12-background-jobs.md) |
| Core pipeline and dialect packs (Decision P1, approved 2026-12-14): GraphQL/OData → QueryIR → validate → generate SQL → query/execute; per-dialect code limited to a dialect pack | [detail-design/13-core-pipeline-and-dialect-packs.md](detail-design/13-core-pipeline-and-dialect-packs.md) |
| The C# contracts, canonical JSON, golden harness and shared test seams that 13 owns and the core pipeline stories build (companion 13a) | [detail-design/13-core-pipeline-contracts.md](detail-design/13-core-pipeline-contracts.md) |

## Inputs

| Input | Path |
|---|---|
| Brainstorm and decisions D1–D13 (D9 superseded) | [../brainstorm-data-gateway/ideas.md](../brainstorm-data-gateway/ideas.md) |
| Codebase recon | [../research-data-gateway/digests/codebase-r1-1.md](../research-data-gateway/digests/codebase-r1-1.md) |
| Web research | [web-r1-1.md](../research-data-gateway/digests/web-r1-1.md), [web-r2-1.md](../research-data-gateway/digests/web-r2-1.md), [dab-and-keyset-r3-1.md](../research-data-gateway/digests/dab-and-keyset-r3-1.md) (DAB algorithms, per-dialect seek) |
| SQL Safety (separate plan for the SQL endpoints, Decision Z1; not scheduled yet) | [../research-sql-safety/research-sql-safety.md](../research-sql-safety/research-sql-safety.md), [../architecture-v1.md](../architecture-v1.md) |

## Delivery order

Vertical, UI-first slices (Decision N3, 2026-12-14): R1 console shell + BFF → R2 system store, with the core pipeline (contracts, translators, validator, base SQL generator, executor; Decision P1, [13](detail-design/13-core-pipeline-and-dialect-packs.md)) after R1 story 1, in parallel with R2 → R3 connections (Firebird first) → R4 schema architecture, analyze orchestration and monitoring → R5 read endpoints → R6 mutation endpoints incl. upsert → one dialect pack epic per dialect (Connect, Analyze, Read SQL, Write SQL and errors; Decisions O3 and P1; the former R3.1 connect stories are the packs' Connect stories) → R7 MCP and remaining. Dialect order (Decision O1): Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012+ → other Linux-installable engines in the PRD list (none today) → SQL Server 2008 / 2008 R2; Oracle is ignored for now. Firebird is the reference dialect of every slice. Nothing is parked (Decision N1). Product brief, PRD, spec and epics: see the [hub README](../README.md).
