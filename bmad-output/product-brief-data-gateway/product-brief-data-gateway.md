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

Status: approved for delivery planning on 2026-12-12. Priority 1. Updated on 2026-12-14 to apply the user decisions N1, O1, P1, P4 and P5 from the [decisions log](../arch-data-gateway/arch-data-gateway.md#decisions-log). The SQL Safety plan is a separate plan for the legacy SQL endpoints (Decision Z1).

**Answer first.** Integration developers and AI agents need a safe, uniform way to read and write customer relational databases without sending raw SQL. The data gateway is a new .NET 10 service with a Vue console, shipped from the `simple-rdbms-rest-api` repository beside the legacy API. It stores connections encrypted on the machine, learns each schema, and accepts only single-table GraphQL and OData requests that it compiles into parameterized SQL with cursor pages. AI agents use the same pipeline through MCP and can execute only where the system mode allows.

| Item | Value |
|---|---|
| Problem | The legacy API executes caller SQL after a regex check and has no `/graphql` or `/odata`. Agents and integrators need schema knowledge and safe, paged access. |
| Users | **Integration developer** (console and API): reads and writes customer tables without writing SQL; saves a connection, analyzes it, and pages or changes rows through GraphQL or OData.<br>**AI agent** (MCP): learns the analyzed schema, checks a query with a dry run, and executes only where the system mode allows.<br>**Operator**: installs the gateway with zero config, chooses the system store and sets the system mode. |
| Product | `beehexa.rdbms.gateway` (control plane + data plane), `rdbms-console` (hexasync.bff + Vue 3.5), MCP endpoint |
| Why not alternatives | **Data API builder**: does not cover Firebird, SAP SQL Anywhere or SQL Server 2008, and lacks the MCP rule that combines system mode and connection environment. The gateway reuses its algorithms, not its engine.<br>**Hardening the legacy regex check**: a regex check cannot reliably stop SQL injection in caller SQL. |
| Dialects | Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012+ → SQL Server 2008 / 2008 R2. Latest server version of each first. Oracle is ignored for now (Decision O1). |
| Success | Three pass/fail key results (PRD OKR-1 to OKR-3), each verified by tests (table below) |
| Limits | Reads: 1,000 rows per page, 30 s per command. Writes: one fixed limit of 1,000 rows per INSERT, UPDATE, DELETE or upsert; a write over the limit returns an error (Decision P5). |
| Out of scope now | Audit, Telemetry, Rate limit, Blacklist, IAM integration & secure requests/connections (later plan); data sensitivity and masking (Decision P4); per-connection write caps and a hard write ceiling (Decision P5); joins, aggregates, raw SQL; the older dialect versions in the [PRD Out of scope list](../prd-data-gateway/prd-data-gateway.md#out-of-scope-later-plan). Nothing is parked (Decision N1). |
| Constraint | Legacy service untouched; private install used by authorized people |

| ID | Key result (pass/fail) | Test that verifies it |
|---|---|---|
| KR-1 | **Zero-config start:** the first run with no environment variables creates the SQLite store, runs migrations and serves the console (spine goal G0). | Empty data directory → health reports `provider=sqlite, source=default` ([PRD](../prd-data-gateway/prd-data-gateway.md) OKR-1) |
| KR-2 | **Gap-free paging:** a developer saves a connection, analyzes it and pages a table through GraphQL in the console with no duplicate or skipped rows. | 1,003 rows with duplicate sort keys → each id appears once (PRD OKR-2) |
| KR-3 | **Agent safety:** an AI agent cannot execute on a production connection while the system mode is sandbox. | MCP execute on a production connection in sandbox mode is refused (PRD OKR-3) |

```mermaid
flowchart LR
  Op[Operator] -->|install, store, system mode| GW[Data gateway]
  Dev[Integration developer] -->|console and API: connections, schema, GraphQL / OData| GW
  Agent[AI agent] -->|MCP: learn, validate, execute if allowed| GW
  GW -->|parameterized single-table SQL, cursor pages| DB[(Customer databases)]
```

| Next document | Link |
|---|---|
| Numbered requirements | [PRD](../prd-data-gateway/prd-data-gateway.md) |
| Capability → contract index | [Spec](../spec-data-gateway/spec-data-gateway.md) |
| Architecture and decisions | [Architecture spine](../arch-data-gateway/arch-data-gateway.md), [decisions log](../arch-data-gateway/arch-data-gateway.md#decisions-log) |
