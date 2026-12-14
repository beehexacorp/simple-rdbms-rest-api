# Simple RDBMS REST API Project Documentation

This repository reference keeps the existing section links and points to the documents that own each capability. Use the [documentation index](README.md) to find current tasks and contracts.

## 1. Introduction & Purpose

The service connects internal applications to existing relational databases. Start with the [project README](../README.MD) for the operating boundary and first local run.

## 2. Current Implementation

### Supported RDBMS Systems

Use [Database Compatibility](DatabaseCompatibility.md) to check each adapter against the operation you need.

### API Features

[Database Access](DatabaseAccess.md) owns connection management, table discovery, entity queries, record operations, and raw SQL request contracts.

### Security

See the [security boundary](../README.MD#security-considerations) for trusted deployment and target-database privileges. The current connection storage modes are documented under [Service Operations](ServiceOperations.md#deployment-and-configuration).

### Scalability & Performance

Evaluate workload behavior on the target engine, provider, and operation. The [capability matrix](DatabaseCompatibility.md) records source coverage. Server and driver qualification for future analyzer releases belongs to [Product Roadmap](ProductRoadmap.md#sql-analysis).

### Configuration & Extensibility

[Service configuration](ServiceOperations.md#deployment-and-configuration) covers metadata startup and connection storage. The [adapter directory](../src/SimpleRDBMSRestfulAPI/Helpers/RDBMS) contains the current engine helpers and shared executor.

### Error Handling & Auditing

Use [Dashboard and Request History](ServiceOperations.md#dashboard-and-request-history) for current diagnostics. Earlier auditing proposals are listed under [Historical Proposals](ProductRoadmap.md#historical-proposals).

### Documentation & Developer Experience

The API registers Swagger/OpenAPI. Follow the [local startup guide](ServiceOperations.md#run-locally) to access the running service's Swagger UI.

## 3. Roadmap & Future Enhancements

The list below records the earlier roadmap. Its release labels reflect that draft. Current plans and their dependencies are maintained in [Product Roadmap](ProductRoadmap.md).

### Short-Term (Next Release)
- Complete CRUD support for all planned RDBMS (MySQL, Oracle, SQL Server)
- Implement Swagger/OpenAPI documentation
- Add caching layer for query results
- Expand authentication/authorization (JWT, OAuth2)
- Enhance error handling and auditing (full incident logging, audit trails)
- Improve onboarding and developer guides

### Medium-Term
- Add analytics endpoints and admin dashboard
- Integrate external logging providers (Datadog, Hubspot, HexaSync Incident Service)
- Implement advanced multi-tenancy features (tenant onboarding, billing hooks)
- Expand support for additional RDBMS (e.g., SQLite, MariaDB)
- Add sandbox environment for API testing

### Long-Term
- Community contribution guidelines and governance
- Pluggable architecture for custom query DSLs and RDBMS adapters
- Advanced monitoring, metrics, and alerting integrations
- Support for write operations with transactional safety
- Enterprise features: SSO, RBAC, compliance modules

## 4. File Structure Overview

| Source area | Responsibility |
|---|---|
| [Controllers](../src/SimpleRDBMSRestfulAPI/Controllers) | HTTP entry points for connections, data, and request history |
| [RDBMS helpers](../src/SimpleRDBMSRestfulAPI/Helpers/RDBMS) | Database-specific connections, query construction, and supported operations |
| [Settings](../src/SimpleRDBMSRestfulAPI/Settings) | Connection registry and runtime settings |
| [Startup fixtures](../src/SimpleRDBMSRestfulAPI/Fixtures) | Metadata database initialization |
| [Dashboard](../src/SimpleRDBMSRestfulAPI/wwwroot/dashboard) | Vue operator interface |

## 5. Key Gaps & Recommendations

Read the [operation gaps](DatabaseCompatibility.md), [service security boundary](../README.MD#security-considerations), and [next implementation plans](ProductRoadmap.md) for the current handoff.
