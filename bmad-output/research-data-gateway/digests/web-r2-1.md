# Web research r2-1: data-gateway gaps (accessed 2026-12-11)

Scope: introspection, ADO.NET drivers, OData 4.01, MCP, GraphQL for a .NET 8 per-connection single-table DML gateway. This pass made 22 tool calls. Claims come only from pages fetched in this pass. Rows marked ⚠️ UNVERIFIED have no primary source in this pass and need another one.

## Claims

| # | Claim | Source | Publisher | Pub date | Accessed | Confidence |
|---|---|---|---|---|---|---|
| C1 | Under 11.2.6.7, a partial result MUST include a next link and the final page MUST NOT. Clients treat the next link as opaque and MUST NOT append system query options. `$skiptoken` is opaque and service-specific, and clients never construct it. `maxpagesize` is a preference the service may ignore. | https://docs.oasis-open.org/odata/odata/v4.01/odata-v4.01-part1-protocol.html | OASIS | 2020-04-23 | 2026-12-11 | High |
| C2 | Under 11.2.6.5, `$count=true` returns the total across all pages. It applies `$filter` and `$search` and ignores `$top`, `$skip` and `$expand`. Any other value returns 400. | same | OASIS | 2020-04-23 | 2026-12-11 | High |
| C3 | Under 11.2.6.1, `$filter` supports `eq ne gt ge lt le has in`, `and or not`, arithmetic operators and parentheses. In 4.01, operator and function names are case-insensitive. Example: `City in ('Redmond','London')`. | same | OASIS | 2020-04-23 | 2026-12-11 | High |
| C4 | Under 11.4.2, a POST to the collection creates an entity. Success returns 201 with a Location header and the entity, or 204 with `return=minimal`. A failed create must not leave a partial entity. Computed properties are ignored. | same | OASIS | 2020-04-23 | 2026-12-11 | High |
| C5 | Under 11.4.3, PATCH merges the sent properties and is the preferred update method. If-Match without a matching ETag returns 412. If a resource requires an ETag and If-Match is missing, the service returns 428. | same | OASIS | 2020-04-23 | 2026-12-11 | High |
| C6 | Under 9.4, the error body requires non-empty `code` and `message`. `target`, `details` and `innererror` are optional, and services should limit what they disclose in production. | same | OASIS | 2020-04-23 | 2026-12-11 | High |
| C7 | The 11.4.5 DELETE text was not read. Sections 8.2.4 and 9.1.4 cover If-Match and 204 No Content. | same | OASIS | 2020-04-23 | 2026-12-11 | Medium |
| C8 | `ODataUriParser(IEdmModel, serviceRoot, fullUri)` uses instance methods `ParseFilter`, `ParseOrderBy`, `ParseSelectAndExpand`, `ParseTop`, `ParseSkip` and `ParseSkipToken`. The static methods were removed. | https://learn.microsoft.com/en-us/dotnet/api/microsoft.odata.uriparser.odatauriparser ; https://learn.microsoft.com/en-us/odata/odatalib/use-uri-parser | Microsoft | n/a | 2026-12-11 | Medium (search summary) |
| C9 | The current stable Microsoft.OData.Core is 9.1.0, dated 2026-12-08, and targets net10.0 only. A .NET 8 host must stay on 8.x or upgrade the runtime. 8.x support for net8 is ⚠️ UNVERIFIED. | https://www.nuget.org/packages/Microsoft.OData.Core | NuGet | 2026-12-08 | 2026-12-11 | High |
| C10 | MCP spec revision 2025-11-25 defines four ToolAnnotations hints. `readOnlyHint` (default false): the tool does not modify its environment. `destructiveHint` (default true): the tool may perform destructive updates, and false means additive only. `idempotentHint` (default false): repeated calls with the same arguments have no additional effect. Both of those last two apply only when readOnlyHint is false. `openWorldHint` (default true): the tool may interact with external entities. All four are hints, and clients must not decide anything from them when the server is untrusted. | https://modelcontextprotocol.io/specification/2025-11-25/schema | MCP / Anthropic | 2025-11-25 | 2026-12-11 | High |
| C11 | `outputSchema` must have an object root. When it is present, servers MUST return conforming `structuredContent` and SHOULD also return the serialized JSON as TextContent. Tool errors use `isError: true` and are not protocol errors. Tools are model-controlled, and a human SHOULD be able to deny calls. | https://modelcontextprotocol.io/specification/2025-11-25/server/tools | MCP | 2025-11-25 | 2026-12-11 | High |
| C12 | In the C# SDK, `McpServerToolAttribute` is in ModelContextProtocol.Core.dll, namespace ModelContextProtocol.Server. Its properties are `Name`, `Title`, `ReadOnly`=false, `Destructive`=true, `Idempotent`=false, `OpenWorld`=true, `UseStructuredContent`=false, `OutputSchemaType`, `IconSource`, and `TaskSupport` (experimental MCPEXP001). The packages are ModelContextProtocol.Core, ModelContextProtocol and ModelContextProtocol.AspNetCore. | https://csharp.sdk.modelcontextprotocol.io/v1/api/ModelContextProtocol.Server.McpServerToolAttribute.html ; https://github.com/modelcontextprotocol/csharp-sdk | MCP C# SDK | n/a | 2026-12-11 | High |
| C13 | GraphQL-Parser 9.5.1 is dated 2026-02-02. Its API: `Parser.Parse` returns `GraphQLDocument`, `ASTVisitor` traverses the tree, `SDLPrinter` prints SDL, and `ParserOptions.Ignore` drops comments and locations. | https://www.nuget.org/packages/GraphQL-Parser | NuGet | 2026-02-02 | 2026-12-11 | High |
| C14 | Microsoft.Data.SqlClient 8.0.0 is dated 2026-11-26. Its page lists .NET Framework 4.6.2+ and .NET 10+, defaults to `Encrypt=Mandatory`, and uses `Encrypt=Strict` for TDS 8 and TLS 1.3. The page does not list support for .NET 8 or SQL Server 2008. The 7.x line is still released (7.1.2). | https://www.nuget.org/packages/Microsoft.Data.SqlClient ; https://techcommunity.microsoft.com/blog/sqlserver/microsoft-data-sqlclient-7-1-2-7-0-4-and-6-1-8-are-now-available/4573321 | NuGet / Microsoft | 2026-11-26 | 2026-12-11 | High (2008 support unknown) |
| C15 | A community Q&A answer, not official, says SQL Server 2012 is the earliest server SqlClient supports and that its TLS 1.2 requirement breaks SQL Server 2005. SQL Server 2008 support is ⚠️ UNVERIFIED. | https://learn.microsoft.com/en-us/answers/questions/5709372/ | Microsoft Q&A | 2026 | 2026-12-11 | Low |
| C16 | MySqlConnector defaults: Port 3306, `SslMode=Preferred`, `AllowUserVariables=false`, `DefaultCommandTimeout=30`. It replaces MySql.Data, drops `Logging`, `IntegratedSecurity` and `CommandInterceptors`, and ignores `CharSet` because it always uses utf8mb4. | https://mysqlconnector.net/connection-options/ | MySqlConnector | n/a | 2026-12-11 | High |
| C17 | Npgsql defaults: Port 5432, `SSL Mode=Prefer`, `Timeout=15`, `Command Timeout=30`, `Pooling=true`, `Include Error Detail=false` (this setting can expose sensitive data), and `Persist Security Info=false`. | https://www.npgsql.org/doc/connection-string-parameters.html | Npgsql | n/a | 2026-12-11 | High |
| C18 | Oracle `ALL_TAB_COLUMNS` has `DATA_TYPE`, `DATA_LENGTH`, `CHAR_LENGTH`, `DATA_PRECISION`, `DATA_SCALE`, `NULLABLE` (Y/N), `DATA_DEFAULT` (LONG; `DATA_DEFAULT_VC` is VARCHAR2), `IDENTITY_COLUMN` (YES/NO) and `DEFAULT_ON_NULL`. The page does not say which release introduced identity columns. | https://docs.oracle.com/en/database/oracle/oracle-database/23/refrn/ALL_TAB_COLUMNS.html | Oracle | 23ai docs | 2026-12-11 | High |

## Per-dialect introspection

| Dialect | Tables / columns | Keys / constraints | Identity | Comments | Status |
|---|---|---|---|---|---|
| PostgreSQL | `information_schema.tables` and `columns` (assumed) | `information_schema.table_constraints` and `key_column_usage` (assumed) | `columns.is_identity` (assumed) | `pg_description` via `col_description()` and `obj_description()` (assumed) | ⚠️ UNVERIFIED |
| SQL Server 2008+ | `sys.tables`, `sys.columns`, `sys.types` (assumed) | `sys.indexes` (`is_primary_key`, `is_unique`) and `sys.foreign_keys` (assumed) | `sys.columns.is_identity` (assumed) | `sys.extended_properties` where `name='MS_Description'` (assumed) | ⚠️ UNVERIFIED (doc URL returned 404) |
| MySQL 8 | `information_schema.TABLES` and `COLUMNS` (assumed) | `TABLE_CONSTRAINTS` and `KEY_COLUMN_USAGE` (assumed) | `EXTRA` contains `auto_increment` (assumed) | `COLUMN_COMMENT` and `TABLE_COMMENT` (assumed) | ⚠️ UNVERIFIED |
| Oracle | `ALL_TABLES`, `ALL_TAB_COLUMNS` (C18) | `ALL_CONSTRAINTS` and `ALL_CONS_COLUMNS` (assumed) | `ALL_TAB_COLUMNS.IDENTITY_COLUMN` (C18) | `ALL_COL_COMMENTS` and `ALL_TAB_COMMENTS` (assumed) | 🟡 Partly verified |
| Firebird 3+ | `RDB$RELATIONS`, `RDB$RELATION_FIELDS`, `RDB$FIELDS` (assumed) | `RDB$RELATION_CONSTRAINTS`, `RDB$INDEX_SEGMENTS`, `RDB$REF_CONSTRAINTS` (assumed) | `RDB$RELATION_FIELDS.RDB$IDENTITY_TYPE` (name seen in fb5 reference; version not confirmed) | `RDB$DESCRIPTION` (assumed) | ⚠️ UNVERIFIED |

## Connection strings

| Driver | Example / key settings | Secrets | Status |
|---|---|---|---|
| Npgsql | `Host=h;Port=5432;Database=d;Username=u;Password=p;SSL Mode=Prefer` | `Password`; `Persist Security Info=false` | ✅ C17 |
| Microsoft.Data.SqlClient 8.0.0 | `Encrypt` defaults to Mandatory, `Strict` selects TDS 8 | `Password` | 🟡 C14; .NET 8 and SQL Server 2008 support unresolved |
| MySqlConnector (preferred over MySql.Data) | `Server=h;Port=3306;User ID=u;Password=p;Database=d;SslMode=Preferred` | `Password`/`pwd` | ✅ C16 |
| Oracle.ManagedDataAccess.Core | not fetched | n/a | ⚠️ UNVERIFIED |
| FirebirdSql.Data.FirebirdClient | not fetched | n/a | ⚠️ UNVERIFIED |
| DbConnectionStringBuilder (parsing and redaction) | not fetched | n/a | ⚠️ UNVERIFIED |

## Open gaps for the next round

- Official introspection documentation for PostgreSQL, SQL Server, MySQL and Firebird.
- Whether SqlClient supports SQL Server 2008, and whether SqlClient 8 and OData.Core 9.1 run on .NET 8. Both packages list .NET 10 only.
- Oracle and Firebird driver versions.
- Official documentation for `DbConnectionStringBuilder`.
- The GraphQL spec Introspection section (https://spec.graphql.org/) and the Relay cursor connection spec (https://relay.dev/graphql/connections.htm), which were not fetched.
