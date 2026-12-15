# Database Access

Use a saved connection ID to inspect a target database or run an operation that its adapter implements. The API resolves the ID to a connection configuration and selects a helper using its database type. See the [database compatibility matrix](DatabaseCompatibility.md) before calling a data route.

## Connection Management

A connection describes the target engine and connection string. Test the connection, save it, and use the returned ID for later data calls. The connection store depends on the [service configuration mode](ServiceOperations.md#deployment-and-configuration).

| Task | HTTP entry point | Contract |
|---|---|---|
| List registered engine identifiers | `GET /api/connection/db-type` | Returns a mapping of engine enum numbers to names. No target is contacted. |
| Test a new connection | `POST /api/connection/connect` | Accepts `dbType` and `connectionString` and invokes the selected engine's connection test. |
| Save a target connection | `POST /api/connection` | Tests the target before saving and returns the saved record with its ID. |
| Retrieve saved connections | `GET /api/connection` or `GET /api/connection/{connectionId}` | Returns connection views for the active configuration mode. |
| Test a saved connection | `POST /api/connection/{connectionId}/connect` | Resolves the saved connection and tests it with its adapter. |

Keep connection credentials and responses within the [private service boundary](../README.md#security). Source of truth for the request model and route mappings is the [connection controller](../src/SimpleRDBMSRestfulAPI/Controllers/ConnectionController.cs).

## Data Access

Schema discovery and record operations use the connection ID in the route. Supply an ID for the intended database and a database account with privileges for the specific operation. The [middleware and controller pipeline](../src/SimpleRDBMSRestfulAPI/Program.cs) handles validation and errors. See the running service's Swagger UI for its generated endpoint descriptions.

### Schema Discovery

| Task | HTTP entry point | Contract |
|---|---|---|
| List tables | `GET /api/entity/{connectionId}/tables` | Accepts `q`, `rel`, `cursor`, `limit`, and `offset`. The selected adapter owns the pagination behavior. |
| Inspect table fields | `GET /api/entity/{connectionId}/tables/detail` | Passes the required `detailEncoded` query parameter as a Base64-encoded UTF-8 JSON object. Include `table_catalog`, `table_schema`, and `table_name` for PostgreSQL and SQL Server. |

[Entity controller](../src/SimpleRDBMSRestfulAPI/Controllers/EntityController.cs) · [Adapter coverage](DatabaseCompatibility.md)

### Entity Query and CRUD

`POST /api/entity/{connectionId}/query` builds a query using the chosen adapter. The request requires `tableName` and a `params` object. Optional `fields` and `conditions` are arrays of strings. Optional `orderBy` is a string. Bind and pagination requirements depend on the adapter. PostgreSQL requires `limit` and `offset`. SAP SQL Anywhere requires `top` and `startAt`. SQL Server accepts an optional `limit` for TOP. See the [request model](../src/SimpleRDBMSRestfulAPI/Models/EntityRequestMetadata.cs) and [compatibility matrix](DatabaseCompatibility.md).

Example for a PostgreSQL test database containing `public.sample_items`. Submit this body to the entity query route with the ID of the test connection.

```json
{
  "tableName": "public.sample_items",
  "fields": ["id", "name"],
  "conditions": ["id >= @minId"],
  "orderBy": "id",
  "params": {
    "minId": 1,
    "limit": 10,
    "offset": 0
  }
}
```

The dedicated record endpoints share the route `/api/entity/{connectionId}/tables/{tableName}`. SQL Server supplies the current implementations for all four methods.

| Method | Task | Inputs |
|---|---|---|
| `GET` | Read rows | Query-string values become filters. |
| `POST` | Insert a record | Nonempty JSON object of column values. |
| `PUT` | Update one record | Nonempty JSON object of column values and query-string filters. |
| `DELETE` | Delete one record | Query-string filters. |

The SQL Server update and delete helpers require at least one filter and expect at most one returned row. Use filters that identify one record. If a filter matches multiple rows, a response error can occur after the database applies changes. Verify the target state before retrying. The database account determines permitted operations. Protect these routes using the [service deployment boundary](../README.md#security). [Entity controller](../src/SimpleRDBMSRestfulAPI/Controllers/EntityController.cs) · [SQL Server helper](../src/SimpleRDBMSRestfulAPI/Helpers/RDBMS/SQLServerDataHelper.cs)

### Raw SQL Query

`POST /api/sql/{connectionId}/query` accepts a `query` string and a separate `params` object. Use the provider's parameter rules for values. The API decodes the query field and dispatches it through the selected helper after its current SQL validation step. This endpoint can send caller-supplied statements to the target. The route name and parameters provide no read-only or full parameterization guarantee.

Example body for the same PostgreSQL test table:

```json
{
  "query": "SELECT id, name FROM public.sample_items WHERE id = @id",
  "params": {
    "id": 1
  }
}
```

The API URL-decodes the `query` field and runs the SQL filter before it sends the query to the target database:

```mermaid
sequenceDiagram
  participant Caller
  participant API as Simple RDBMS REST API
  participant DB as Target database
  Caller->>API: POST /api/sql/{connectionId}/query with query and params
  API->>API: URL-decode the query and run the SQL filter
  alt The filter matches a forbidden pattern
    API-->>Caller: 400 with errorMessage
  else The filter passes
    API->>DB: Execute the query with the bound params
    DB-->>API: Rows
    API-->>Caller: 200 with rows
  end
```

Use this endpoint only as the [SQL Endpoint Usage Policy](SqlEndpointUsagePolicy.md) allows: privately, for trusted parties, with every production query reviewed against its purpose.

[SQL controller](../src/SimpleRDBMSRestfulAPI/Controllers/SqlController.cs) · [Request model](../src/SimpleRDBMSRestfulAPI/Models/QueryRequestMetadata.cs) · [Security boundary](../README.md#security) · [Usage policy](SqlEndpointUsagePolicy.md)
