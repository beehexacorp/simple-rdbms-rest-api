# Simple RDBMS data gateway — architecture

**Answer first.** This folder holds the architecture for the new `beehexa.rdbms.gateway` and its `rdbms-console`. Start with the spine. Then open the detail file that matches your task. The legacy Simple RDBMS REST API is out of scope and stays untouched. The SQL Safety plan is a separate plan for the legacy SQL endpoints, outside the data gateway plan (Decision Z1, user, 2026-12-14; supersedes the P4 deferral). Release 1 builds the core pipeline and two dialect packs, PostgreSQL (the reference) then Firebird (Decision Z3); MCP agent access and the further dialect packs are on the [Product Roadmap](../../docs/ProductRoadmap.md), with their designs kept here and marked "Roadmap — not in this plan" (Decisions Z2 and Z3).

| Reader need | File |
|---|---|
| Overall design, decisions AD-1..AD-28 and the decisions log A–M, N1–N5, O1–O3, P1–P6, Q1–Q4, Y1–Y18 and Z1–Z5 (2026-12-14, r15), contract index and capability map, risks, the UI-visible delivery slices U1–U9 (Decision Z4), testing policy | [arch-data-gateway.md](arch-data-gateway.md) |
| How the gateway starts, the authoritative system-store data model and settings catalog, the data-plane read cache, how secrets are machine-bound, how to switch store (restart-only), what happens on a key mismatch | [detail-design/00-system-store-and-bootstrap.md](detail-design/00-system-store-and-bootstrap.md) |
| Add, test and manage target connections; connection-string parsing and redaction; drivers per dialect, PostgreSQL then Firebird in release 1 (Decision Z3), roadmap dialects kept; the connection environment is roadmap (Decision Z2) | [detail-design/01-connections.md](detail-design/01-connections.md) |
| QueryIR, validator, dialect registry, normalized type map, upsert contract (the `IDialect` compiler contract is superseded by the dialect pack of [13](detail-design/13-core-pipeline-and-dialect-packs.md), Decision P1) | [detail-design/02-query-ir-and-dialects.md](detail-design/02-query-ir-and-dialects.md) |
| One dialect's catalog queries, type map, syntax per area, generated SQL examples and open questions (Decision O3) | Release 1 (Decision Z3): [PostgreSQL (reference)](detail-design/dialects/postgresql.md), [Firebird](detail-design/dialects/firebird.md). Roadmap, not in this plan: [SAP SQL Anywhere](detail-design/dialects/sql-anywhere.md), [MySQL](detail-design/dialects/mysql.md), [MariaDB](detail-design/dialects/mariadb.md), [SQL Server 2012+](detail-design/dialects/sql-server.md), [SQL Server 2008 / 2008 R2](detail-design/dialects/sql-server-2008.md); [Oracle (set aside)](detail-design/dialects/oracle.md) |
| Write GraphQL against a connection | [detail-design/03-graphql.md](detail-design/03-graphql.md) |
| Write OData against a connection | [detail-design/04-odata.md](detail-design/04-odata.md) |
| Page through results with cursors | [detail-design/05-cursor-pagination.md](detail-design/05-cursor-pagination.md) |
| Detect the schema and add notes, enum values and hidden columns for humans and API consumers | [detail-design/06-analyze-and-annotations.md](detail-design/06-analyze-and-annotations.md) |
| Roadmap, not in this plan (Decision Z2): connect an AI agent through MCP; system mode × connection environment rule | [detail-design/07-mcp.md](detail-design/07-mcp.md) |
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

Nine UI-visible slices (Decision Z4, 2026-12-14; supersedes the R1–R7 order of Decision N3): U1 console shell and gateway health → U2 system store, key ring and settings → U3 connect to PostgreSQL → U4 analyze and annotate a PostgreSQL schema → U5 preview PostgreSQL SQL in the playground (dry run, the first pipeline increment) → U6 read and page PostgreSQL rows → U7 write PostgreSQL rows from the playground → U8 monitor connections and background jobs (may run beside U5–U7) → U9 Firebird end to end. Every slice ends with something a person can see, click and test in the console. The core pipeline and the dialect pack extension contract are designed first ([13](detail-design/13-core-pipeline-and-dialect-packs.md), [13a](detail-design/13-core-pipeline-contracts.md)) and built inside the slices that first use them. PostgreSQL is the reference dialect of every slice (Decision Z3). On the [Product Roadmap](../../docs/ProductRoadmap.md): MCP agent access (Decision Z2) and the further dialect packs SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012+ → SQL Server 2008 / 2008 R2; Oracle is set aside. Product brief, PRD, spec and epics: see the [hub README](../README.md).
