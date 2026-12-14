# Simple RDBMS REST API Project Overview

This overview preserves the original section links. Start at the [documentation index](README.md) for current capabilities and plans.

## 1. Introduction & Purpose

Read the [project README](../README.MD) for the service purpose, intended operators, and local setup.

## 2. Supported RDBMS Systems

The [compatibility matrix](DatabaseCompatibility.md) identifies registered engines, driver requirements, and implemented operations.

## 3. API Features

See [Database Access](DatabaseAccess.md) for connection management, schema discovery, entity and raw SQL queries, and the table CRUD routes.

## 4. Security

The [security boundary](../README.MD#security-considerations) describes how the current service is intended to be deployed and accessed. [Product Roadmap](ProductRoadmap.md) records the planned SQL Analysis work and earlier access-control ideas.

## 5. Scalability & Performance

Use the [compatibility matrix](DatabaseCompatibility.md) to establish operation coverage before evaluating a deployment's workload. SQL Analysis qualification is a separate plan.

## 6. Configuration & Extensibility

[Service Operations](ServiceOperations.md#deployment-and-configuration) defines the metadata database and connection storage modes. [Project Documentation](ProjectDocumentation.md#4-file-structure-overview) maps the main source directories.

## 7. Error Handling & Auditing

The [dashboard and request history](ServiceOperations.md#dashboard-and-request-history) expose current logs. See [Historical Proposals](ProductRoadmap.md#historical-proposals) for earlier auditing and logging ideas.

## 8. Documentation & Developer Experience

Follow the [Quick Start](../README.MD#quick-start) and use the running service's Swagger UI to inspect the endpoint contracts.

## 9. Roadmap & Future Enhancements

See the [current plan and historical proposals](ProductRoadmap.md).
