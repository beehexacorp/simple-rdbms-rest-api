# Simple RDBMS data gateway

**Status: planned.** No gateway code ships yet. This page describes the intended behavior by bounded context and capability so readers can find where each capability will be documented. Each capability moves from "Planned" to "Available" with its API contract when its delivery slice ships. Back to the [documentation index](../README.md).

Delivery runs in vertical slices, each visible and clickable in the console when done (plan updated 2026-12-14): R1 console shell → R2 system store, with one shared query pipeline for every database (GraphQL and OData requests are translated once, checked, and turned into SQL by one generator) built after R1 story 1, in parallel with R2 → R3 connections (Firebird first) → R4 schema contract, analyze orchestration and monitoring → R5 read endpoints → R6 write endpoints, upsert included → one dialect pack per database (connect, analyze, read SQL, write SQL and errors) → R7 MCP and remaining work. Dialect order: Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012 and later → SQL Server 2008 / 2008 R2 (last). Oracle is set aside for now. Firebird is the first dialect in every slice.

The gateway is a .NET 10 service in `gateway/`, with a console (hexasync.bff + Vue 3.5) in `console/`. The legacy REST API in `src/SimpleRDBMSRestfulAPI` is unchanged. Hard limits: 1,000 rows per page and 30 s per command; every write (insert, update, delete, upsert) is limited to 1,000 rows; a larger insert is rejected, and a larger update, delete or upsert is rolled back, with `write-limit-exceeded`. Not in this release: audit, telemetry, rate limiting, blacklist, IAM (no login; install on a private network for authorized people).

```mermaid
flowchart LR
  SA[System Administration] --> CM[Connection Management]
  CM --> DA[Data Access]
  SC[Schema Catalog] --> DA
  SA --> AA[Agent Access]
  CM --> AA
  AA --> DA
  UI[Console] -.-> SA & CM & SC & DA & AA
```

## System Administration

Owns the gateway's own system store, the machine-bound key ring, the system mode and runtime settings.

| Capability | Behavior | Status |
|---|---|---|
| Start with zero config | First start creates and migrates a SQLite store in the data directory and serves health checks | ⏳ Planned (R2) |
| Configure the system store | Test a PostgreSQL or SQL Server store, migrate it and save it; applies on restart, with manual rollback; no data copy | ⏳ Planned (R2) |
| Protect secrets | Key ring outside the store, bound to the machine; startup canary. After a key mismatch the gateway still starts and only the affected connections need their credentials re-entered (no export/import bundle) | ⏳ Planned (R2, R3) |
| Set the system mode | `sandbox` (agents execute on sandbox connections only) or `production` | ⏳ Planned (R2) |
| Manage settings | Search, filter and page settings; update with validation | ⏳ Planned (R2) |
| Run background jobs | Scheduled checks and cleanup, editable without restart; run history | ⏳ Planned (R4) |

## Connection Management

Owns target connections: encrypted string, dialect, version, capabilities, environment and policy.

| Capability | Behavior | Status |
|---|---|---|
| Test a connection string | Returns version and capabilities without saving, or a categorized failure reason | ⏳ Planned (R3) |
| Save and manage connections | Create, read (redacted), replace, retest, delete | ⏳ Planned (R3) |
| Find connections | Full-text search, advanced AND/OR filter, cursor pages | ⏳ Planned (R3) |
| Set environment and policy | `sandbox` / `production`; page and timeout limits | ⏳ Planned (R3) |
| Connect every dialect | Firebird first, then SAP SQL Anywhere, PostgreSQL, MySQL, MariaDB, SQL Server 2012 and later, and SQL Server 2008 / 2008 R2: test, save and detect version and capabilities. Oracle is set aside for now | ⏳ Planned (R3 and the Connect step of each dialect pack) |
| Monitor connection health | Advisory health conditions kept current by background checks | ⏳ Planned (R4) |

## Schema Catalog

Owns schema snapshots and annotations that every projection reuses.

| Capability | Behavior | Status |
|---|---|---|
| Analyze a schema | Versioned, hashed snapshot with a diff summary; background drift check. Each dialect reads its own catalog and maps its native types | ⏳ Planned (R4, then the Analyze step of each dialect pack) |
| Annotate tables and columns | Notes, enum values, hidden; history and revert; searchable | ⏳ Planned (R4) |
| Publish SDL and CSDL | GraphQL SDL and OData CSDL per connection | ⏳ Planned (R4, with each dialect's type mapping) |

## Data Access

Owns the single-table query pipeline: GraphQL/OData → QueryIR → parameterized dialect SQL → cursor pages.

| Capability | Behavior | Status |
|---|---|---|
| Read through GraphQL | `filter` / `orderBy` with `eq neq gt gte lt lte contains notContains startsWith endsWith isNull in`, `and` / `or`; dry run returns the SQL without touching the database | ⏳ Planned (core pipeline and R5, then each dialect pack) |
| Page with cursors | Signed keyset cursors; no duplicate or skipped rows | ⏳ Planned (R5) |
| Read through OData | `$filter`, `$orderby`, `$select`, `$top`, `@odata.nextLink` | ⏳ Planned (core pipeline and R5, then each dialect pack) |
| Write rows | GraphQL create/update/delete with a non-empty filter; OData by key | ⏳ Planned (core pipeline and R6, then each dialect pack) |
| Upsert rows | Insert or update by key in each dialect's native form (for example Firebird `UPDATE OR INSERT … MATCHING`, PostgreSQL `ON CONFLICT`, MySQL/MariaDB `ON DUPLICATE KEY UPDATE`, SQL Server `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … WHERE NOT EXISTS`, never `MERGE`) | ⏳ Planned (core pipeline and R6, then each dialect pack) |

## Agent Access

Owns the MCP endpoint, MCP API keys and the execution rule.

| Capability | Behavior | Status |
|---|---|---|
| Learn and validate | Schema, query guide, validate with SQL preview, annotate — on any connection | ⏳ Planned (R7) |
| Execute | Allowed only when the connection is sandbox or the system mode is production | ⏳ Planned (R7) |
| Install an agent | Issue an API key and copy a client recipe | ⏳ Planned (R7) |

## Console

Consumes all contexts; holds no business rules. Built with `@beehexa/shadcn-vue`, TanStack Query and beehexa.design tokens and rules.

| Page | Purpose | Status |
|---|---|---|
| App shell | Layout, navigation, system-mode bar, health | ⏳ Planned (R1) |
| Setup wizard and settings | Configure the system store, key ring status, system mode, settings | ⏳ Planned (R2) |
| Connections | List, search, filter, create, test, set environment | ⏳ Planned (R3; each other database arrives with its dialect pack) |
| Schema explorer and background jobs | Tables, columns, notes, analyze; job schedules and runs | ⏳ Planned (R4) |
| Playground | Write, dry-run and run GraphQL/OData reads, then writes; next page | ⏳ Planned (R5, R6) |
| MCP install | Keys and client recipes | ⏳ Planned (R7) |
