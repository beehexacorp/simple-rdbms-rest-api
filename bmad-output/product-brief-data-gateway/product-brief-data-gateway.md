---
title: "Simple RDBMS data gateway — product brief"
template: brief
label: "Product Brief"
version: 1.4.0
status: final
created: "2026-12-12"
updated: "2026-12-14"
sources:
  - ../brainstorm-data-gateway/ideas.md
  - ../arch-data-gateway/arch-data-gateway.md
  - ../prd-data-gateway/prd-data-gateway.md
---

# Simple RDBMS data gateway — product brief

Status: approved for delivery planning on 2026-12-12. Priority 1. Updated on 2026-12-14 to apply the user decisions N1, O1, P1, P4 and P5 from the [decisions log](../arch-data-gateway/arch-data-gateway.md#decisions-log), and again on 2026-12-14 to apply Decisions Z2–Z5: MCP agent access and the further dialect adapters moved to the [Product Roadmap](../../docs/ProductRoadmap.md#data-gateway), release 1 ships PostgreSQL then Firebird, and the agent-safety key result moved with MCP. The SQL Safety plan is a separate plan for the legacy SQL endpoints (Decision Z1).

**Answer first.** Integration developers need a safe, uniform way to read and write customer relational databases without sending raw SQL. The data gateway is a new .NET 10 service with a Vue console, shipped from the `simple-rdbms-rest-api` repository beside the legacy API. It stores connections encrypted on the machine, learns each schema, and accepts only single-table GraphQL and OData requests that it compiles into parameterized SQL with cursor pages. Release 1 designs the core pipeline first, then ships PostgreSQL (the reference dialect) and Firebird. AI agent access through MCP is on the [Product Roadmap](../../docs/ProductRoadmap.md#mcp-agent-access).

| Item | Value |
|---|---|
| Problem | The legacy API executes caller SQL after a regex check and has no `/graphql` or `/odata`. Integrators need schema knowledge and safe, paged access. |
| Users | **Integration developer** (console and API): reads and writes customer tables without writing SQL; saves a connection, analyzes it, and pages or changes rows through GraphQL or OData.<br>**Operator**: installs the gateway with zero config, chooses the system store and edits runtime settings.<br>**AI agent** (MCP): a roadmap user, not in release 1 (Decision Z2). |
| Product | `beehexa.rdbms.gateway` (control plane + data plane), `rdbms-console` (hexasync.bff + Vue 3.5) |
| Why not alternatives | **Data API builder**: does not cover Firebird (release 1) or the roadmap's SAP SQL Anywhere and SQL Server 2008. The gateway reuses its algorithms, not its engine.<br>**Hardening the legacy regex check**: a regex check cannot reliably stop SQL injection in caller SQL. |
| Dialects | Release 1 (Decision Z3): PostgreSQL (reference) → Firebird, after the core pipeline and the dialect extension contract are designed. Latest server version of each first. Roadmap: SAP SQL Anywhere → MySQL → MariaDB → SQL Server 2012+ → SQL Server 2008 / 2008 R2. Oracle is set aside. |
| Success | Two pass/fail key results (PRD OKR-1 and OKR-2), each verified by tests (table below); the agent-safety key result (PRD OKR-3) moved to the roadmap with MCP (Decision Z5) |
| Limits | Reads: 1,000 rows per page, 30 s per command. Writes: one fixed limit of 1,000 rows per INSERT, UPDATE, DELETE or upsert; a write over the limit returns an error (Decision P5). |
| Out of scope now | Audit, Telemetry, Rate limit, Blacklist, IAM integration & secure requests/connections (later plan); data sensitivity and masking (Decision P4); per-connection write caps and a hard write ceiling (Decision P5); joins, aggregates, raw SQL; the older dialect versions in the [PRD Out of scope list](../prd-data-gateway/prd-data-gateway.md#out-of-scope-later-plan). On the [Product Roadmap](../../docs/ProductRoadmap.md#data-gateway): MCP agent access (tools, API keys, install page, system mode, connection environment) and the further dialect adapters (Decisions Z2 and Z3). |
| Constraint | Legacy service untouched; private install used by authorized people |

| ID | Key result (pass/fail) | Test that verifies it |
|---|---|---|
| KR-1 | **Zero-config start:** the first run with no environment variables creates the SQLite store, runs migrations and serves the console (spine goal G0). | Empty data directory → health reports `provider=sqlite, source=default` ([PRD](../prd-data-gateway/prd-data-gateway.md) OKR-1) |
| KR-2 | **Gap-free paging:** a developer saves a connection, analyzes it and pages a table through GraphQL in the console with no duplicate or skipped rows. | 1,003 rows with duplicate sort keys → each id appears once (PRD OKR-2) |

```mermaid
flowchart LR
  Op[Operator] -->|install, store, settings| GW[Data gateway]
  Dev[Integration developer] -->|console and API: connections, schema, GraphQL / OData| GW
  GW -->|parameterized single-table SQL, cursor pages| DB[(Customer databases)]
```

| Next document | Link |
|---|---|
| Numbered requirements | [PRD](../prd-data-gateway/prd-data-gateway.md) |
| Capability → contract index | [Spec](../spec-data-gateway/spec-data-gateway.md) |
| Architecture and decisions | [Architecture spine](../arch-data-gateway/arch-data-gateway.md), [decisions log](../arch-data-gateway/arch-data-gateway.md#decisions-log) |
