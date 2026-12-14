# SQL Safety product brief v1

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

Internal developers and security operators need to inspect trusted-authored SQL before deciding whether to run it through Simple RDBMS REST API. A test PostgreSQL accepted destructive definition statements and broad writes. The SQL Analysis library gives the caller consistent facts about SQL in its actual dialect, including conditions, parameters and effects, before a later integration decides whether to execute.

| Scope | Outcome |
|---|---|
| Users | Internal developer, DevOps or security staff working over a private tunnel or VPN. Query authors are trusted. |
| Product | Standalone .NET analyzer packages using one contract. The first tranche includes PostgreSQL 18.6 and SAP SQL Anywhere 17.0 SP01 with separate qualification manifests. SQL Server, MySQL and Oracle follow their own delivery scopes. |
| Data CRUD | Report syntax and effect facts for SELECT, INSERT, UPDATE and DELETE. The CRUD profile rejects DDL, non-CRUD effects and unbound or inline runtime values. Consumers own enforcement. |
| Success | A caller can analyze a nested parameterized statement in either initial dialect and see its AST-derived facts, provenance limits and exact reasons for an adverse profile result. |
| Boundary | API wiring, network exposure and database authorization remain the consumer's responsibility. |

Source of scope is the user's SQL Safety requirements. See the [PRD](prd-v1.md) for verification gates.
