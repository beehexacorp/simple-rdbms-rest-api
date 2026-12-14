# Research digest — SAP SQL Anywhere dialect

**Answer first.** Researched 2026-12-14 from the SAP SQL Anywhere 17 manuals on help.sap.com (all sources accessed 2026-12-14), plus one metadata-only probe of the SAP .NET provider assembly. Nothing was installed, started or connected. The evidence supports this `sqlanywhere` dialect pack:

- Identifiers are quoted `"x"`. Parameters are positional `?`, bound in the order they are added.
- The first rows are limited with `SELECT TOP n`. `ORDER BY` has no `NULLS FIRST/LAST`, so the pack uses the `CASE` sort key. A row-value range comparison is not a search condition, so the seek is OR-expanded.
- Multi-row `VALUES` rejects host variables, so the pack inserts one statement per row. Generated keys come from `SELECT @@identity`. Upsert is `INSERT … ON EXISTING UPDATE VALUES (…)`, matched on the primary key.
- Catalog reads use `SYS.SYSTAB`, `SYS.SYSTABCOL`, `SYS.SYSDOMAIN`, `SYS.SYSIDX`, `SYS.SYSIDXCOL`, `SYS.SYSFKEY`, `SYS.SYSUSER` and `SYS.SYSREMARK`. The drift fingerprint uses `HASH(…, 'SHA256')`.
- Error mapping uses the native SQLCODE.

Four findings change the plan. The .NET Core provider is documented for Windows only, so Linux hosts use ODBC. `SACommand.CommandTimeout` is not supported, so the statement timeout relies on cancellation. A documented `RETURNING`-like form exists (`SELECT … FROM (DML) REFERENCING (FINAL AS …)`); it is recorded, not adopted. A LIKE pattern is documented as limited to 126 bytes.

It feeds the [SAP SQL Anywhere dialect design](../../arch-data-gateway/detail-design/dialects/sql-anywhere.md) and the [dialect epic](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-anywhere/epic-gw-dialect-sql-anywhere.md).

## Sources read

| ID | Source (accessed 2026-12-14) | Status |
|---|---|---|
| S1 | SAP, *SQL Anywhere Server — SQL Reference*, 17.0.01 PDF, <https://help.sap.com/doc/0ad6ee207bdc48c58ab2acfcad1b2300/17.0.01/en-US/SQL-Anywhere-Server-SQL-Reference-en.pdf> (2,008 pages; page numbers below are PDF pages) | ✅ Read |
| S2 | SAP, *SQL Anywhere — .NET API Reference*, 17 PDF (document version 2019-03-21), <https://help.sap.com/doc/991909ab77c34d1ebaea75bde92e8358/17.0/en-US/SQL-Anywhere-DOTNET-API-Reference-en.pdf> | ✅ Read |
| S3 | SAP, *SQL Anywhere Server — Programming*, 17.0.01 PDF, <https://help.sap.com/doc/9457f880abbe4bc8bebc18109daae0ca/17.0.01/en-US/SQL-Anywhere-Server-Programming-en.pdf> | ✅ Read |
| S4 | SAP/Sybase, *SQL Anywhere error messages sorted by SQLCODE* and *sorted by SQLSTATE*, 12.0.1, <https://infocenter.sybase.com/help/topic/com.sybase.help.sqlanywhere.12.0.1/saerrors/sa-errors-by-sqlcode.html>, <https://infocenter.sybase.com/help/topic/com.sybase.help.sqlanywhere.12.0.1/saerrors/sa-errors-by-sqlstate.html>. The 17 pages (`dcx.sap.com/sqla170/en/html/81133cb16ce210148ebed01b8c288d75.html`) no longer resolve (DNS failure); a search snippet of the 17 page confirms -193 with the same text | ⚠️ 12.0.1 text; 17 numbers to confirm on a real database |
| S5 | SAP/Sybase, *ORDER BY formatting*, SQL Anywhere 12.0.1 SQL Usage, <https://infocenter.sybase.com/help/topic/com.sybase.help.sqlanywhere.12.0.1/dbusage/order-by-formatting.html> | ⚠️ 12.0.1 (search result text) |
| S6 | NuGet `Sap.Data.SQLAnywhere` 17.0.7.3399 (deprecated, .NET Framework only), <https://www.nuget.org/packages/Sap.Data.SQLAnywhere/>; `lib/net45/Sap.Data.SQLAnywhere.v4.5.dll` inspected with `System.Reflection.Metadata` in `/tmp` (no code from the package was run, no database) | ✅ Probe |
| S7 | `System.Data.Odbc` 8.0.1 `OdbcParameter` DbType mapping, probe in `/tmp` (no database) | ✅ Probe |
| S8 | [sap-engine-r4-1 digest](../../research-sql-safety/digests/sap-engine-r4-1.md) (engine access; Developer Edition licence forbids redistribution) | ✅ Read |

## Syntax per area

| Area | Finding | Source | Claim ID |
|---|---|---|---|
| Identifier quoting and case | Identifiers may be enclosed in double quotes, square brackets or back quotes. Double quotes, backslashes, square brackets and back quotes are **not permitted inside** identifiers, so `"x"` needs no escaping; the pack rejects a name containing `"` as a bug. Double-quote delimiting needs `quoted_identifier` On, the default for every client except Open Client and jConnect (ADO.NET and ODBC are On). Maximum identifier length is 128 bytes | S1 p.6–7 | SA-Q1 |
| Parameter style and binding | The .NET provider uses `?` placeholders only. "The order in which SAParameter objects are added to the SAParameterCollection must directly correspond to the position of the question mark placeholder." No named parameters, so each occurrence needs its own parameter | S2 p.86–90 (`CommandText`, `Parameters`) | SA-P1 |
| Page clause (limit) | `SELECT [ FIRST \| TOP { ALL \| limit-expression } [ START AT … ] ] …`; `limit-expression` is an integer constant or variable. `LIMIT … OFFSET` exists but is disabled by default (`reserved_keywords`). An `ORDER BY` is required "to order the rows in a meaningful manner"; without it the server issues warning 122 (result non-deterministic) | S1 p.1360–1363; S4 (122) | SA-L1 |
| Keyset seek form | Search condition grammar: `expression comparison-operator expression`; no row-value constructor comparison. Seek is OR-expanded plus leading bound | S1 p.58 | SA-K1 |
| NULL ordering | The 17 `ORDER BY` grammar is `ORDER BY { expression \| integer } [ ASC \| DESC ], …`, with no `NULLS FIRST/LAST`. NULL sorts before all other values in ascending order (12.0.1 usage guide) | S1 p.1360, p.1365; S5 | SA-N1 |
| LIKE escaping | `expression [ NOT ] LIKE pattern [ ESCAPE escape-character ]`. There is no default escape character. Wildcards are `_`, `%`, `[…]` and `[^…]`. "The escape character can precede a percent, an underscore, a left square bracket, or another escape character", so `]` must not be escaped. "Patterns up to 126 bytes in length are supported." | S1 p.67–70 | SA-E1 |
| String literal backslash | `\\` is one backslash; `\n`, `\x` are escapes; a backslash before any other character stays literal. The pack writes `ESCAPE '\\'` (one backslash) | S1 p.13–14 | SA-E2 |
| Catalog queries | See [Catalog views](#catalog-views) | S1 p.1900–1959 | SA-C1 |
| Native type → snapshot type | See [Type facts](#type-facts) | S1 p.144–186; S2 p.348–349 | SA-T1 |
| Insert, update, delete and returned rows | `INSERT … VALUES row-value-constructor [, …]` allows several rows, but "If the insert-expression is a host variable or procedure variable, then an error is returned. Using single-row INSERT…VALUES for host and procedure variables is supported." The pack therefore emits one `INSERT` per row. `@@identity` holds the last value the connection inserted into an `IDENTITY`, `DEFAULT AUTOINCREMENT` or `DEFAULT GLOBAL AUTOINCREMENT` column. It behaves like a stack across triggers and is connection specific | S1 p.1230–1235, p.126 | SA-W1 |
| Returned rows (alternative) | `SELECT … FROM ( dml-statement ) REFERENCING ( FINAL AS t )` returns rows from `INSERT`, `UPDATE`, `DELETE` (`OLD`) or `MERGE`. FINAL values are taken after triggers. `INSERT … ON EXISTING UPDATE` does not return the updated rows. This is documented, but not adopted in this plan (see design) | S1 p.1173–1177 | SA-W2 |
| Upsert | `INSERT INTO t (cols) ON EXISTING UPDATE [DEFAULTS {ON\|OFF}] VALUES (…)`: primary-key lookup per row; table must have a PK (syntax error otherwise). Columns not listed keep their value (`DEFAULTS OFF` is the default), except `DEFAULT TIMESTAMP`, `UTC TIMESTAMP` and `LAST USER` columns, which are always updated. `ON EXISTING SKIP` ignores an existing row. The statement also needs the `UPDATE` privilege. `MERGE … ON PRIMARY KEY` exists as well | S1 p.1230–1232, p.1269 | SA-U1 |
| Transactions and timeout | `SACommand.CommandTimeout`: "This feature is not supported by the .NET Data Provider". The IL of 17.0.7.3399 stores the value and throws only `ArgumentException` (negative). `SACommand.Cancel()` interrupts the running command with "Statement interrupted by user" (-299). `ExecuteReaderAsync(behavior, token)` registers `Cancel` on the token. `BeginTransaction()` defaults to ReadCommitted | S2 p.68, p.86, p.126; S6 | SA-X1 |
| Driver | The .NET Core provider `Sap.Data.SQLAnywhere.Core.v2.1.dll` "is available on Microsoft Windows" and ships in the SQL Anywhere client. EF and `SACredential` are not supported. On UNIX and Linux, the ODBC driver is `libdbodbc17.so` (generic), `libdbodbc17_r.so` (multithreaded) | S3 p.104, p.160 | SA-D1 |
| Driver exception type | The 17 API reference shows `SAException : System.Exception`, but the 17.0.7.3399 assembly declares `SAException : System.Data.Common.DbException`, with `NativeError` (int, the first error's SQLCODE) and `Errors[i].SqlState`. The Core v2.1 base type is unverified | S2 p.251; S6 | SA-D2 |
| Connection keywords | `SAConnectionStringBuilder` keywords include `Host`, `ServerName`, `DatabaseName`, `UserID`, `Password`, `AppInfo`, `ConnectionName`, `Connection Timeout` (default 15 s), `Encryption`, `InitString`, `StartLine`, `DatabaseFile`, `DatabaseSwitches`, `AutoStart`, `AutoStop`, `DataSourceName`, `FileDataSourceName`, `Integrated`, `Kerberos`, `LogFile`, `Elevate`, `ForceStart`, `Pooling`, `Max Pool Size`. `InitString` is "a command that is executed immediately after the connection is established" | S2 p.142–145, p.154–170; S6 | SA-D3 |
| ODBC binding | `OdbcParameter.DbType = DateTimeOffset` throws `ArgumentException` ("No mapping exists from DbType DateTimeOffset to a known OdbcType"); `UInt32` also. `Date`, `Time`, `Guid`, `Decimal`, `AnsiString`, `Int64`, `Byte` map | S7 | SA-D4 |
| Error codes | See [Error codes](#error-codes) | S4 | SA-R1 |

### Catalog views

All from S1. The four catalog queries and the fingerprint query are in the [dialect design](../../arch-data-gateway/detail-design/dialects/sql-anywhere.md#analyze--catalog-queries).

| View (page) | Columns used | Notes |
|---|---|---|
| `SYS.SYSTAB` (p.1944–1947) | `table_id`, `creator`, `table_name`, `table_type`, `server_type`, `"count"`, `object_id` | `table_type`: 1 base, 2 materialized view, 3 global temp, 4 local temp, 5/6 text index, 21 view. `server_type` 1 local, 3 remote (proxy). `count` = rows at last checkpoint, 0 for views (row estimate) |
| `SYS.SYSTABCOL` (p.1947–1949) | `table_id`, `column_id` (from 1), `domain_id`, `nulls` (`Y`/`N`), `width` (string length, numeric precision, or bytes), `scale`, `column_name`, `"default"`, `column_type` (`C` computed, `R` other), `base_type_str`, `object_id` | Identity: `"default"` is `autoincrement` or starts with `global autoincrement` (Assumption on the stored text; `IDENTITY` is stored as `autoincrement`) |
| `SYS.SYSDOMAIN` (p.1900) | `domain_id`, `domain_name`, `"precision"` | Built-in types only; user domains (`MONEY`, `TEXT`, `DATETIME`, …) resolve to their base domain |
| `SYS.SYSIDX` (p.1910) | `table_id`, `index_id`, `index_name`, `index_category` (1 PK, 2 FK, 3 secondary incl. unique constraints, 4 text), `"unique"` (1 unique index, 2 unique constraint, 4 non-unique, 5 unique WITH NULLS NOT DISTINCT) | |
| `SYS.SYSIDXCOL` (p.1912) | `table_id`, `index_id`, `sequence` (from 0), `column_id`, `primary_column_id` (referenced column for FK columns) | |
| `SYS.SYSFKEY` (p.1906) | `foreign_table_id`, `foreign_index_id`, `primary_table_id`, `primary_index_id` | FK name = `SYSIDX.index_name` of the foreign index |
| `SYS.SYSUSER` (p.1959) | `user_id`, `user_name` | Also holds password columns: never selected (INV-2) |
| `SYS.SYSREMARK` (p.1930) | `object_id`, `remarks` | Table and column comments by `object_id` |
| `HASH( expression [, algorithm] )` (p.396–397) | `'SHA256'` returns `VARCHAR(64)` hex; with server option `-fips`, SHA256 becomes SHA256_FIPS automatically | |
| `STRING( … )` (p.573) | Concatenates; NULL arguments become empty strings | |

### Type facts

| Fact | Source |
|---|---|
| `TINYINT` is unsigned 0–255; `SMALLINT`, `INTEGER`, `BIGINT` have `UNSIGNED` variants (`UNSIGNED BIGINT` up to 18446744073709551615) | S1 p.144, p.153 |
| `DECIMAL`/`NUMERIC` precision 1–127 (default 30), scale 0–127 | S1 p.146 |
| `FLOAT` without precision = `REAL` (4 bytes); `FLOAT(25–53)` = `DOUBLE` | S1 p.149 |
| `MONEY` = `NUMERIC(19,4)`, `SMALLMONEY` = `NUMERIC(10,4)` domains | S1 p.156 |
| `DATETIME` = `TIMESTAMP`; `SMALLDATETIME` = `TIMESTAMP`; `DATETIMEOFFSET` = `TIMESTAMP WITH TIME ZONE`; fractions stored to 6 decimal places | S1 p.169–175 |
| `TIME` holds hour to microsecond | S1 p.174 |
| `.NET` types per `SADbType`: `TinyInt` → `Byte`, `UnsignedSmallInt` → `UInt16`, `UnsignedInt` → `UInt32`, `UnsignedBigInt` → `UInt64`, `Decimal`/`Numeric` → `System.String` compatible (decimal), `Time` → `TimeSpan`, `Date` → `DateTime`, `TimeStampWithTimeZone` → `DateTimeOffset`, `UniqueIdentifier` → `Guid`, `Char`/`VarChar` "always supports Unicode" | S2 p.348–349 |
| `SADataReader.GetString` and `GetDecimal` perform no conversion | S2 p.218, p.228 |

### Error codes

SQLCODE and SQLSTATE from S4 (12.0.1 lists; SQL Anywhere keeps SQLCODEs stable across versions, but the 17 values are a real-DB claim).

| SQLCODE | SQLSTATE | Message | Gateway code |
|---|---|---|---|
| -103 | 28000 | Invalid user ID or password | `connect-auth-failed` |
| -100 | 08W01 | Database server not found | `connect-network-unreachable` |
| -85 | 08W12 | Communication error | `connect-network-unreachable` |
| -832 | 08W60 | Connection error: %1 | `connect-network-unreachable` |
| -829 | 08W59 | TLS handshake failure | `connect-tls-failed` |
| -83 | 08W10 | Specified database not found | `connect-database-not-found` |
| -84 | 08W11 | Specified database is invalid | `connect-database-not-found` |
| -102 | 08W03 | Database server connection limit exceeded | `connect-driver-error` |
| -141 | 42W33 | Table '%1' not found | `schema-drift` |
| -143 | 52003 | Column '%1' not found | `schema-drift` |
| -193 | 23W01 | Primary key for table '%1' is not unique | `unique-violation` |
| -196 | 23505 | Index '%1' for table '%2' would not be unique | `unique-violation` |
| -194 | 23503 | No primary key value for foreign key '%1' in table '%2' | `foreign-key-violation` |
| -198 | 23W05 | Primary key for row in table '%1' is referenced by foreign key '%2' in table '%3' | `foreign-key-violation` |
| -195 | 23502 | Column '%1' in table '%2' cannot be NULL | `not-null-violation` |
| -209 | 23506 | Constraint '%1' violated: Invalid value for column '%2' in table '%3' | `check-violation` |
| -1091 | 23508 | Constraint '%1' violated: Invalid value in table '%2' | `check-violation` |
| -299 | 57014 | Statement interrupted by user | `statement-timeout` (only after the executor's token check) |
| -157 | 53018 | Cannot convert %1 to a %2 | `type-mismatch` |
| -158 | 22003 | Value %1 out of range for destination | `type-mismatch` |
| -638 | 22001 | Right truncation of string data | `type-mismatch` |
| -121 | 42501 | Permission denied: %1 | `introspection-permission-denied` during analyze; otherwise `database-error` |
| -131 | 42W04 | Syntax error near '%1' | `database-error` (pack bug or `quoted_identifier` Off) |
| -306 / -307 / -210 | 40001 / 40W06 / 42W18 | Deadlock / all threads blocked / row locked | `database-error` with `sqlState` |
| 122 (warning) | — | The result returned is non-deterministic | not an error |

## Open questions

| Question | Status | Answer |
|---|---|---|
| Named parameters: does the .NET provider accept `:name`/`@name`, or only positional `?` | ✅ Answered | Positional `?` only, bound by collection order (SA-P1) |
| Default NULL ordering and whether `NULLS FIRST/LAST` is accepted in `ORDER BY` | ✅ Answered | Not in the 17 grammar; NULL sorts lowest in ASC (SA-N1). The pack returns `null` from `NullsOrdering`, so the generator emits the `CASE` sort key |
| Row-value range comparison as a search condition | ✅ Answered | Not documented (SA-K1); OR-expanded seek |
| Catalog views and columns for the introspector and the fingerprint query | ✅ Answered | See [Catalog views](#catalog-views); exact SQL in the design |
| Schema-drift error numbers | ✅ Answered (12.0.1 list) | -141 (42W33), -143 (52003) |
| Returned rows after writes: re-select by PK only, or a documented `RETURNING`-like form | ✅ Answered | The `REFERENCING ( FINAL AS … )` form exists (SA-W2). The pack keeps `ReselectByKey`, because upsert needs it anyway (SA-U1) and the core path is already specified. The alternative is an open item in the design |
| Does the Core v2.1 provider run on Linux? | ⚠️ Documented for Windows only (SA-D1) | Linux hosts use ODBC mode |
| Is `SAException` in Core v2.1 a `DbException`? | ⚠️ Open | True for 17.0.7.3399 (SA-D2); confirm on Core v2.1 |
| What happens beyond the 126-byte LIKE pattern? | ⚠️ Open | Real-DB claim; the gateway maps the resulting error to `database-error` |
| Exact `SYSDOMAIN.domain_name` list and identity text in `"default"` | ⚠️ Open | Real-DB claim; names in the type map follow the data type chapter |
