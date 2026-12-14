# Database Compatibility

Choose the target engine for the operation you need. This matrix describes implementation paths checked in source. An adapter path still depends on the installed driver, database permissions, and a compatible target version.

| Engine in API | Connection test | Schema discovery | Entity query | Table CRUD | Raw SQL driver path |
|---|---|---|---|---|---|
| PostgreSQL (`POSTGRES`) | Implemented | Implemented | Implemented | Unimplemented | Npgsql |
| SQL Server (`SQL_SERVER`) | Implemented | Implemented | Implemented | Implemented | Microsoft.Data.SqlClient |
| SAP SQL Anywhere (`SQL_ANYWHERE`) | Implemented | Unimplemented | Implemented | Unimplemented | ODBC |
| MySQL (`MYSQL`) | Implemented | Unimplemented | Unimplemented | Unimplemented | MySqlConnector |
| Oracle (`ORACLE`) | Implemented | Unimplemented | Unimplemented | Unimplemented | ODBC |

**Schema discovery** covers listing tables and retrieving fields. **Entity query** uses the adapter's query builder. **Table CRUD** refers to the dedicated read, create, update, and delete routes. All five raw SQL paths use the shared executor and the selected connection provider. For Oracle and SAP SQL Anywhere, provide a compatible ODBC driver and the host's driver manager before attempting a connection.

- [Engine registration in Program.cs](../src/SimpleRDBMSRestfulAPI/Program.cs)
- [Adapter methods and shared execution](../src/SimpleRDBMSRestfulAPI/Helpers/RDBMS)
- [HTTP entry points and request contracts](DatabaseAccess.md)

The **Simple RDBMS data gateway** has its own dialect plan. SQL Analysis for the SQL endpoints has a separate plan (PostgreSQL 18.6 and SQL Anywhere 17.0 SP01 analyzers are specified). See [Product Roadmap](ProductRoadmap.md#sql-analysis).

## Tested Configuration

The [PostgreSQL demo](../examples/postgresql/README.md) and [Verify workflow](../.github/workflows/verify.yaml) use PostgreSQL 18 and the Npgsql version pinned in the [API project file](../src/SimpleRDBMSRestfulAPI/SimpleRDBMSRestfulAPI.csproj). The smoke check has passed locally with PostgreSQL 18.6 and Npgsql 10.0.4. It covers metadata initialization, target registration and lookup, and an entity read. For SAP SQL Anywhere, SQL Server, MySQL, and Oracle, the table above describes implementation paths. Their server and client version combinations require separate qualification.
