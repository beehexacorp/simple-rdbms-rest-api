# Simple RDBMS REST API Documentation

Use this index to find the database task you need and the contract that defines it. Start with the [project README](../README.MD) for the security boundary and first local run.

## Database Access

A **target database** is a relational system a caller wants to inspect or query. A **connection ID** identifies a saved connection configuration and selects its engine adapter. Connection and data operations share that contract.

- [Connection Management](DatabaseAccess.md#connection-management) explains how operators test, save, and retrieve target connections.
- [Data Access](DatabaseAccess.md#data-access) describes operations that use a saved connection ID.
  - [Schema Discovery](DatabaseAccess.md#schema-discovery) lists tables and retrieves field metadata.
  - [Entity Query and CRUD](DatabaseAccess.md#entity-query-and-crud) describes server-built queries and dedicated record operations.
  - [Raw SQL Query](DatabaseAccess.md#raw-sql-query) describes the request fields and execution boundary for caller-supplied SQL.
- [Database Compatibility](DatabaseCompatibility.md) maps each operation to engine adapters and driver requirements.

## Service Operations

A **metadata database** is the PostgreSQL database used by the service at startup. Its privileges and lifecycle are separate from each target database. This section owns service setup and operator access.

- [Run from Source](ServiceOperations.md#run-from-source) covers the public package restore, dashboard build, and loopback check.
  - [PostgreSQL Demo](../examples/postgresql/README.md) uses a disposable database to verify a connection and read a record.
- [Deployment and Configuration](ServiceOperations.md#deployment-and-configuration) covers startup migrations, configuration modes, and packaging.
  - [Releasing](Releasing.md) describes artifact checks, release tags, and verification.
  - [Security Policy](../SECURITY.md) covers the deployment boundary and private reporting.
- [Dashboard and Request History](ServiceOperations.md#dashboard-and-request-history) links the operator UI to its history routes and data-handling constraints.

## Next Plans

- [SQL Analysis](NextPlans.md#sql-analysis) tracks the proposed standalone PostgreSQL and SQL Anywhere analyzers and their delivery gates.
- [Historical Proposals](NextPlans.md#historical-proposals) preserves the SQL Server, role-based access, logging, and earlier roadmap references with their recorded status.

## Project References

- [Project Documentation](ProjectDocumentation.md) maps the existing project paths to their authoritative capability documents.
- [Project Overview](ProjectOverview.MD) preserves the earlier section links and points readers to current evidence.
