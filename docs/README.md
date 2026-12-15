# Simple RDBMS Documentation

Use this index to find the context, feature and capability you need. The repository holds the planned **data gateway** and the **legacy REST API**. Start with the [project README](../README.md) for the product overview. For planned work, see the [Product Roadmap](ProductRoadmap.md) and the [plan index](../bmad-output/README.md), which lists the Data Gateway and SQL Analysis plans with their master documents and sprint plans.

## Data gateway (planned)

The data gateway is organized by bounded context. Each entry opens the context section, which lists its capabilities and status.

| Context | Owns | Capabilities | Link |
|---|---|---|---|
| System Administration | System store, key ring, system mode, settings | Start with zero config; switch store; set system mode | [System Administration](gateway/README.md#system-administration) |
| Connection Management | Target connections | Test a connection string; save and manage; search, filter and page; set environment and policy | [Connection Management](gateway/README.md#connection-management) |
| Schema Catalog | Snapshots and annotations | Analyze; annotate with history; SDL and CSDL | [Schema Catalog](gateway/README.md#schema-catalog) |
| Data Access | Query pipeline | GraphQL read/write; OData read/write; cursor pagination | [Data Access](gateway/README.md#data-access) |
| Agent Access | MCP | 🗺️ Roadmap, not in release 1 (Decision Z2): learn, validate, annotate; execute gated by system mode; API keys | [Agent Access](gateway/README.md#agent-access) · [Product Roadmap](ProductRoadmap.md) |
| Console | UI consumer of all contexts | Setup wizard, connections, schema explorer, playground, MCP install | [Console](gateway/README.md#console) |

## Legacy: Simple RDBMS REST API

These documents describe the existing service in `src/SimpleRDBMSRestfulAPI`. Their paths are unchanged.

Use this index to find the database task you need and the contract that defines it. Start with the [project README Quick Start](../README.md#quick-start) for the first local run and its [Security section](../README.md#security) for the deployment boundary.

### Database Access

A **target database** is a relational system a caller wants to inspect or query. A **connection ID** identifies a saved connection configuration and selects its engine adapter. Connection and data operations share that contract.

- [Connection Management](DatabaseAccess.md#connection-management) explains how operators test, save, and retrieve target connections.
- [Data Access](DatabaseAccess.md#data-access) describes operations that use a saved connection ID.
  - [Schema Discovery](DatabaseAccess.md#schema-discovery) lists tables and retrieves field metadata.
  - [Entity Query and CRUD](DatabaseAccess.md#entity-query-and-crud) describes server-built queries and dedicated record operations.
  - [Raw SQL Query](DatabaseAccess.md#raw-sql-query) describes the request fields and execution boundary for caller-supplied SQL.
    - [SQL Endpoint Usage Policy](SqlEndpointUsagePolicy.md) states who may use the SQL endpoints and how owners control and review their queries.
- [Database Compatibility](DatabaseCompatibility.md) maps each operation to engine adapters and driver requirements.

### Service Operations

A **metadata database** is the PostgreSQL database used by the service at startup. Its privileges and lifecycle are separate from each target database. This section owns service setup and operator access.

- [Run from Source](ServiceOperations.md#run-from-source) covers the public package restore, dashboard build, and loopback check.
  - [PostgreSQL Demo](../examples/postgresql/README.md) uses a disposable database to verify a connection and read a record.
- [Deployment and Configuration](ServiceOperations.md#deployment-and-configuration) covers startup migrations, configuration modes, and packaging.
  - [Releasing](Releasing.md) describes artifact checks, release tags, and verification.
  - [Security Policy](../SECURITY.md) covers the deployment boundary and private reporting.
- [Dashboard and Request History](ServiceOperations.md#dashboard-and-request-history) links the operator UI to its history routes and data-handling constraints.
- [Troubleshooting](Troubleshooting.md) matches each common error message or symptom to its cause and fix.

### Product Roadmap

- [Plans in progress](ProductRoadmap.md#plans-in-progress) links the master document, sprint plan and status of the Data Gateway and SQL Analysis plans.
  - [Plan index](../bmad-output/README.md) lists every plan document in reading order and every epic in build order.
- [Data Gateway](ProductRoadmap.md#data-gateway) tracks the GraphQL and OData gateway delivery order.
- [SQL Endpoints](ProductRoadmap.md#sql-endpoints) tracks the controls for the legacy SQL endpoints: SQL Analysis, SQL allowlist management, and query blocking and suspension.
- [Shared Capabilities](ProductRoadmap.md#shared-capabilities) tracks rate limiting, query telemetry, monitoring and Beehexa IAM integration.
- [Historical Proposals](ProductRoadmap.md#historical-proposals) preserves the SQL Server, role-based access, logging, and earlier roadmap references with their recorded status.

### Project References

- [Project Documentation](ProjectDocumentation.md) maps the existing project paths to their authoritative capability documents.
- [Project Overview](ProjectOverview.MD) preserves the earlier section links and points readers to current evidence.
- [Glossary](Glossary.md) defines the product, data gateway, SQL Analysis and planning terms used across these documents.
