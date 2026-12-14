# Database Compatibility

Choose the target engine for the operation you need. This matrix describes implementation paths checked in source. An adapter path still depends on the installed driver, database permissions, and a compatible target version.

| Engine in API | Connection test | Schema discovery | Entity query | Table CRUD | Raw SQL driver path |
|---|---|---|---|---|---|
| PostgreSQL (`POSTGRES`) | Implemented | Implemented | Implemented | Unimplemented | Npgsql |
| SQL Server (`SQL_SERVER`) | Implemented | Implemented | Implemented | Implemented | Microsoft.Data.SqlClient |
| SAP SQL Anywhere (`SQL_ANYWHERE`) | Implemented | Unimplemented | Implemented | Unimplemented | ODBC |
| MySQL (`MYSQL`) | Implemented | Unimplemented | Unimplemented | Unimplemented | MySql.Data |
| Oracle (`ORACLE`) | Implemented | Unimplemented | Unimplemented | Unimplemented | ODBC |

**Schema discovery** covers listing tables and retrieving fields. **Entity query** uses the adapter's query builder. **Table CRUD** refers to the dedicated read, create, update, and delete routes. All five raw SQL paths use the shared executor and the selected connection provider. For Oracle and SAP SQL Anywhere, provide a compatible ODBC driver and the host's driver manager before attempting a connection.

- [Engine registration in Program.cs](../src/SimpleRDBMSRestfulAPI/Program.cs)
- [Adapter methods and shared execution](../src/SimpleRDBMSRestfulAPI/Helpers/RDBMS)
- [HTTP entry points and request contracts](DatabaseAccess.md)

PostgreSQL 18.6 and SQL Anywhere 17.0 SP01 are targets for the **planned analyzer qualification**. See [Next Plans](NextPlans.md#sql-analysis).
