# Research digest — SQL Server 2012+ dialect

**Answer first.** The `sqlserver` pack needs only SQL Server 2008-level syntax for reads and writes: `[x]` quoting, `@pN` parameters, `SELECT TOP (n)`, an OR-expanded keyset with a `CASE` sort key for NULLs, `LIKE … ESCAPE '\'`, and `OUTPUT … INTO @out` for returned rows. SQL Server 2012–2025 and SQL Server 2008 therefore get the same text. Three findings change the earlier design:

- **Returned rows use `OUTPUT … INTO` a table variable, not plain `OUTPUT`.** Plain `OUTPUT` fails with error 334 on any table that has an enabled trigger for the action. A re-select cannot recover generated identity keys, because `SCOPE_IDENTITY()` does not survive a second command.
- **Upsert is `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` followed by `INSERT … SELECT … WHERE NOT EXISTS`, not `MERGE`.** Microsoft warns that `MERGE` can introduce complicated concurrency issues.
- **The parameter limit per command is 2,098, not 2,100.** `sp_executesql` uses two of the 2,100 parameters itself.

All sources were accessed on 2026-12-14. This digest feeds the [SQL Server 2012+ dialect design](../../arch-data-gateway/detail-design/dialects/sql-server.md) and the [dialect epic](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-sql-server/epic-gw-dialect-sql-server.md). The [SQL Server 2008 digest](dialect-sql-server-2008.md) holds only the differences.

| Item | Value |
|---|---|
| Collected | 2026-12-14 |
| Method | Official vendor documentation (Microsoft Learn, NuGet, the SqlClient and EF Core GitHub repositories) and one local API probe. The probe was a .NET 10 console program in a fresh `/tmp` directory that referenced Microsoft.Data.SqlClient 8.0.0 and opened no connection. No database was installed, started or contacted |
| Not verified | Any behaviour on a live server; these claims are listed in [Real-DB claims](#real-db-claims) |

## Sources

| ID | Source | Page date | Used for |
|---|---|---|---|
| S1 | NuGet registration of `Microsoft.Data.SqlClient` (`api.nuget.org/v3/registration5-gz-semver2/microsoft.data.sqlclient/index.json`; [package page](https://www.nuget.org/packages/Microsoft.Data.SqlClient/8.0.0)) | 8.0.0 published 2026-11-26 | Version, target frameworks |
| S2 | [SqlClient 8.0.0 release notes](https://github.com/dotnet/SqlClient/blob/main/release-notes/8.0/8.0.0.md) | 2026-11-26 | Breaking changes |
| S3 | Local probe (SqlClient 8.0.0 on net10.0, no connection) | 2026-12-14 | Builder defaults, `SqlDbType` members, `SqlException` construction |
| S4 | [OUTPUT clause](https://learn.microsoft.com/en-us/sql/t-sql/queries/output-clause-transact-sql) | 2026-11-02 | Returned rows, triggers |
| S5 | [MERGE](https://learn.microsoft.com/en-us/sql/t-sql/statements/merge-transact-sql) | 2026-10-19 | Upsert choice |
| S6 | [LIKE](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/like-transact-sql) | 2026-11-02 | Escaping |
| S7 | [TOP](https://learn.microsoft.com/en-us/sql/t-sql/queries/top-transact-sql) | 2026-11-02 | Page clause |
| S8 | [ORDER BY clause](https://learn.microsoft.com/en-us/sql/t-sql/queries/select-order-by-clause-transact-sql), through [r3-1 digest](dab-and-keyset-r3-1.md) K6 | 2026-11-02 | NULL order, OFFSET/FETCH |
| S9 | [Maximum capacity specifications](https://learn.microsoft.com/en-us/sql/sql-server/maximum-capacity-specifications-for-sql-server) | 2026-12-03 | Parameter limit |
| S10 | [EF Core `SqlServerModificationCommandBatch.cs`](https://github.com/dotnet/efcore/blob/main/src/EFCore.SqlServer/Update/Internal/SqlServerModificationCommandBatch.cs) | `main` on 2026-12-14 | `2100 - 2`; error 334 handling |
| S11 | [Table value constructor](https://learn.microsoft.com/en-us/sql/t-sql/queries/table-value-constructor-transact-sql) | 2026-11-02 | Multi-row `VALUES` |
| S12 | [HASHBYTES](https://learn.microsoft.com/en-us/sql/t-sql/functions/hashbytes-transact-sql) | 2026-11-19 | Fingerprint |
| S13 | [sys.columns](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-columns-transact-sql) | 2026-10-19 | Catalog, metadata visibility |
| S14 | [Database engine errors 0–999](https://learn.microsoft.com/en-us/sql/relational-databases/errors-events/database-engine-events-and-errors-0-to-999) | 2026-11-02 | 207, 208, 220, 229, 334, 515, 544, 547 |
| S15 | [Database engine errors 2000–2999](https://learn.microsoft.com/en-us/sql/relational-databases/errors-events/database-engine-events-and-errors-2000-to-2999) | 2026-11-02 | 2601, 2627, 2628 |
| S16 | [Database engine errors 8000–8999](https://learn.microsoft.com/en-us/sql/relational-databases/errors-events/database-engine-events-and-errors-8000-to-8999) | 2026-11-02 | 8003, 8115, 8152 |
| S17 | [SET NOCOUNT](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-nocount-transact-sql) | 2026-11-02 | Affected-row counting |
| S18 | [SqlCommand.ExecuteNonQuery](https://learn.microsoft.com/en-us/dotnet/api/microsoft.data.sqlclient.sqlcommand.executenonquery) | 2026-10-01 | Trigger rows in counts |
| S19 | [SCOPE_IDENTITY](https://learn.microsoft.com/en-us/sql/t-sql/functions/scope-identity-transact-sql) | 2026-11-02 | Why the re-select is not used |
| S20 | [SQL Server 2012 programmability enhancements](https://learn.microsoft.com/en-us/previous-versions/sql/sql-server-2012/cc645577(v=sql.110)) | 2021-10-21 | Features that are 2012+ only |
| S21 | [r3-1 digest](dab-and-keyset-r3-1.md) K4–K6, R9, R11, R14 (DAB v2.1.7 source) | 2026-12-11 | Keyset form, DAB precedent |

## Claims

| # | Claim | Source | Confidence |
|---|---|---|---|
| C1 | Microsoft.Data.SqlClient **8.0.0** is the stable release for .NET 10. It was published 2026-11-26 with assets for `net462`, `net10.0` and `netstandard2.0` (the last for reference only). The 7.1.x line targets `net8.0` and `net9.0` | S1, S2 | High |
| C2 | 8.0.0 removes SQL Server 2005 connectivity and `Type System Version=SQL Server 2005`, and does not mention SQL Server 2008. `MultiSubnetFailover` now defaults to `true`, and `UseOverallConnectTimeoutForPoolWait` to `true` | S2 | High |
| C3 | Builder defaults in 8.0.0: `Encrypt=True` (Mandatory), `TrustServerCertificate=False`, `Connect Timeout=15`, `Pool Blocking Period=Auto`, `MultiSubnetFailover=True`, `Application Name=Core Microsoft SqlClient Data Provider` | S3 | High |
| C4 | `SqlDbType` has `Date`, `Time`, `DateTime2` and `DateTimeOffset`. `Microsoft.Data.SqlDbTypeExtensions` adds `Json` and `Vector`. `SqlParameter` accepts `DateOnly` and `TimeOnly` values, and `SqlDecimal.Parse` keeps 38 digits | S3 | High |
| C5 | `SqlException` has no public constructor. Tests can build one through the internal `SqlException.CreateException(SqlErrorCollection, string)` and an internal `SqlError` constructor, by reflection pinned to 8.0.0 | S3 | High |
| C6 | `TOP (expression)`: in `SELECT` the parentheses are optional only for an integer constant. Microsoft recommends always using them, because `INSERT`, `UPDATE`, `MERGE` and `DELETE` require them. `TOP` cannot be combined with `OFFSET`/`FETCH` in the same query scope | S7 | High |
| C7 | SQL Server sorts NULL as the lowest value and has no `NULLS FIRST/LAST`. `OFFSET`/`FETCH` exists from SQL Server 2012 (11.x). SQL Server has no row-value comparison | S8 (K6), S21 (K4) | High |
| C8 | `LIKE` wildcards are `%`, `_`, `[ ]` and `[^]`. `ESCAPE escape_character` makes the following wildcard a literal. "If the character after an escape character isn't a wildcard character, the escape character is discarded and the following character is treated as a regular character". `]` alone is a literal (`LIKE ']'` matches `]`) | S6 | High |
| C9 | "Parameters per stored procedure: 2,100". EF Core caps a command at `2100 - 2`: "The SQL Server limit on parameters, including two extra parameters to sp_executesql (@stmt and @params)". Above the limit the server raises 8003 "The incoming request has too many parameters" | S9, S10, S16 | High |
| C10 | `INSERT … VALUES` takes at most 1,000 rows (error 10738). A `VALUES` list used as a derived table has no row limit. Multi-row values follow the `UNION ALL` type rules | S11 | High |
| C11 | "If the `OUTPUT` clause is specified without also specifying the `INTO` keyword, the target of the DML operation can't have any enabled trigger defined on it for the given DML action" (error 334). A table variable is a valid `OUTPUT … INTO` target. The output-table restrictions (no triggers, no FK, no CHECK) apply to that target, and a fresh table variable meets them | S4, S14 | High |
| C12 | `OUTPUT` values reflect the data "after the `INSERT`, `UPDATE`, or `DELETE` statement completes, but before triggers are executed"; for `INSTEAD OF` triggers the results are generated "as if" the DML had occurred. Row order is not guaranteed. A statement with `OUTPUT` "will return rows to the client even if the statement encounters errors and is rolled back". `OUTPUT` supports `nvarchar(max)`, `varchar(max)`, `varbinary(max)`, `text`, `ntext`, `image` and `xml` | S4 | High |
| C13 | EF Core uses plain `OUTPUT` and turns error 334 into a "SaveChanges failed because of triggers" message. This relies on the user declaring triggers in the model, which the gateway cannot do | S10 | High |
| C14 | `SCOPE_IDENTITY()` returns the last identity value "in the same scope. A scope is a module: a stored procedure, trigger, function, or batch". `@@IDENTITY` also returns values inserted by triggers. `IDENT_CURRENT` is not limited to the session or the scope | S19 | High |
| C15 | `MERGE` requires a terminating `;` (error 10713). "At scale, `MERGE` might introduce complicated concurrency issues". "When heavy concurrency is expected, separate `INSERT`, `UPDATE`, and `DELETE` logic might perform better". `HOLDLOCK` (= `SERIALIZABLE`) prevents unique-key violations when keys are both inserted and updated. `MERGE` must not be used with queued updating replication | S5 | High |
| C16 | DAB on SQL Server returns rows with `OUTPUT` unless a DML trigger exists, and then re-selects. Its upsert is an update and then an insert under `WITH (UPDLOCK, HOLDLOCK)`, which avoids lock-conversion deadlocks | S21 (R14) | High |
| C17 | "The `@@ROWCOUNT` function is updated even when `SET NOCOUNT` is `ON`". `SET NOCOUNT ON` stops the `DONEINPROC` row-count messages | S17 | High |
| C18 | `ExecuteNonQuery`: "When a trigger exists on a table being inserted or updated, the return value includes the number of rows affected by both the insert or update operation and the number of rows affected by the trigger or triggers". With `SET NOCOUNT ON`, statements stop contributing to the count; when nothing contributes, the result is −1 | S18 | High |
| C19 | `HASHBYTES` with `SHA2_256` or `SHA2_512` applies to SQL Server 2012 (11.x) and later; on SQL Server 2014 and earlier the input is limited to 8,000 bytes. `CONCAT` is new in 2012 (S20). `CONCAT_WS` is not in the 2012 list, so the earlier fingerprint draft ("`CONCAT_WS` on 2012–2016") was wrong | S12, S20 | High; the `CONCAT_WS` version is Medium (absence from S20) |
| C20 | `sys.columns.max_length` is in bytes: −1 for `(max)` types and `xml`, 16 for `text`, `ntext` and `image`. `generated_always_type` and `is_hidden` apply to SQL Server 2016 (13.x) and later; `vector_dimensions` to SQL Server 2025 (17.x). Catalog views show only securables that the user owns or has some permission on | S13 | High |
| C21 | Error texts: 207 "Invalid column name"; 208 "Invalid object name"; 220 "Arithmetic overflow error for data type %ls"; 229 "The %ls permission was denied on the object"; 515 "Cannot insert the value NULL into column"; 544 "Cannot insert explicit value for identity column … when IDENTITY_INSERT is set to OFF"; 547 "The %ls statement conflicted with the %ls constraint" (the second `%ls` names the constraint kind); 2601 "Cannot insert duplicate key row … with unique index"; 2627 "Violation of %ls constraint … Cannot insert duplicate key"; 2628 and 8152 "String or binary data would be truncated"; 8115 "Arithmetic overflow error converting" | S14, S15, S16 | High |
| C22 | New in SQL Server 2012: ad-hoc query paging (`OFFSET`/`FETCH`), sequence objects, `THROW`, and the functions `PARSE`, `TRY_CONVERT`, `TRY_PARSE`, `IIF`, `CHOOSE`, `CONCAT`, `FORMAT`, `EOMONTH` and the `*FROMPARTS` family | S20 | High |

## Syntax per area

| Area | Finding | Source | Claim ID |
|---|---|---|---|
| Identifier quoting and case | `[x]` with `]` doubled inside the name. Case sensitivity follows the database collation, so names come only from the snapshot in their exact catalog spelling | 02 shared rule | — |
| Parameter style and binding | Named `@p0 … @pN`, at most 2,098 per command (`maxParameters = 2098`). Parameters bind by native `SqlDbType` with size, precision and scale. For example, `varchar` binds as `VarChar`; the default `NVarChar` would make the server convert the column implicitly | S3, S9, S10 | C4, C9 |
| Page clause (limit) | `SELECT TOP (n) …` after `SELECT`, where `n` = `FetchRows` | S7 | C6 |
| Keyset seek form and index use | OR-expanded with leading bound (no row values) | S21 | C7 |
| NULL ordering | NULL is lowest and there is no `NULLS` clause, so `NullsOrdering` returns null and the base generator writes the `CASE` sort key for ASC and DESC | S8 | C7 |
| LIKE escaping | `ESCAPE '\'`; escape `\`, `%`, `_` and `[`; `]` stays as is (a literal outside a set) | S6 | C8 |
| Catalog queries | `sys.objects`, `sys.schemas`, `sys.columns`, `sys.types`, `sys.indexes`, `sys.index_columns`, `sys.foreign_keys` and `sys.foreign_key_columns`. All exist since 2005, so one text serves 2008 as well; SQL Server 2016+ adds a second columns query for temporal columns | S13 | C20 |
| Native type → snapshot type | See the [dialect design type map](../../arch-data-gateway/detail-design/dialects/sql-server.md#type-map--native-type--snapshot-type--graphql--edm) | S3, S13 | C4, C20 |
| Insert, update, delete and returned rows | One command: `SET NOCOUNT ON` + `DECLARE @out TABLE (…)` + the DML with `OUTPUT inserted.…` or `deleted.… INTO @out` + `SELECT … FROM @out` | S4, S17, S18, S19 | C11, C12, C14, C17, C18 |
| Upsert | `UPDATE … WITH (UPDLOCK, SERIALIZABLE) … OUTPUT … INTO @out WHERE key`; then `INSERT … OUTPUT … INTO @out SELECT @p… WHERE NOT EXISTS (SELECT * FROM @out)`; then `SELECT … FROM @out` | S5, S21 | C15, C16 |
| Multi-row insert | One statement. A `VALUES` list for up to 1,000 rows and a derived-table `VALUES` above that, always within 2,098 parameters | S11 | C10 |
| Transactions and statement timeout / cancellation | The executor's transaction and `CommandTimeout` (core story 7). SqlClient reports a client-side timeout as `SqlException.Number = -2` | core story 7 | — |
| Error codes | See the [dialect design error map](../../arch-data-gateway/detail-design/dialects/sql-server.md#error-map--driver-error-number--registry-code) | S14–S16 | C21 |

## Decisions taken from the evidence

| Question | Decision | Why (claims) |
|---|---|---|
| Plain `OUTPUT`, `OUTPUT … INTO`, or re-select? | `OUTPUT … INTO @out` for insert, update, delete and upsert whenever rows are returned | Plain `OUTPUT` fails on a table with a trigger (C11), and trigger metadata goes stale between analyze runs (C13). A re-select cannot find generated identity keys: each core statement is its own command, so `SCOPE_IDENTITY()` is out of scope and `@@IDENTITY` returns trigger values (C14). `OUTPUT … INTO` is atomic and needs no trigger metadata. It does need each returned column's native type for the `DECLARE` (requested core change) |
| Upsert: `MERGE` or `UPDATE` + `INSERT`? | `UPDATE … WITH (UPDLOCK, SERIALIZABLE)`, then `INSERT … SELECT @p… WHERE NOT EXISTS (SELECT * FROM @out)` (no `IF` statement, so a no-return form never reports −1 rows) | Microsoft cautions about `MERGE` concurrency (C15), and DAB uses this pattern (C16). The range lock is held until the executor's transaction commits, so a concurrent upsert of the same key waits instead of failing with 2627. Both statements exist on SQL Server 2008 |
| Affected-row count with triggers | Returning forms start with `SET NOCOUNT ON`. `RecordsAffected` is then −1, and the executor counts the rows read from `@out` (one row per affected row). Forms without returned rows keep the server count, which can include rows changed by triggers that lack `SET NOCOUNT ON` (open item) | C17, C18 |
| Parameter limit | `maxParameters = 2098` | C9 |
| `IN` lists and multi-row inserts | The validator caps `in` at 500 values. The generator returns `too-many-parameters` above 2,098 per statement. The pack switches to a derived-table `VALUES` above 1,000 rows | C9, C10 |
| Fingerprint | The catalog query returns the column rows ordered with `COLLATE Latin1_General_BIN2`, and the gateway hashes them with SHA-256. One text serves 2008 to 2025, and the 8,000-byte `HASHBYTES` limit no longer applies | C19 |
| `COUNT(*)` overflow | `COUNT(*)` returns `int` and overflows above 2,147,483,647 rows (error 8115 → `type-mismatch`). `COUNT_BIG(*)` needs a core hook, requested as non-blocking | C21 |

## Open questions

| Question | Status | Answer |
|---|---|---|
| `OUTPUT inserted.*` fails on tables with DML triggers: detect triggers at analyze and re-select by PK | Answered | Neither: `OUTPUT … INTO @out` works with and without triggers and needs no trigger metadata (C11, C14). It needs the returned columns' native types in the write shapes (requested core change) |
| `MERGE` concurrency: `WITH (HOLDLOCK)` and the terminating `;` | Answered | `MERGE` is not used. Upsert is `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` + `INSERT … SELECT … WHERE NOT EXISTS` (C15, C16) |
| 2,100-parameter limit vs multi-row inserts and `in` lists | Answered | 2,098 per command (C9); the generator returns `too-many-parameters`; above 1,000 rows the insert uses a derived-table `VALUES` (C10) |
| Collation `Latin1_General_BIN2` in the fingerprint query and case-sensitive identifiers | Answered | Every catalog `ORDER BY` uses `COLLATE Latin1_General_BIN2`, which exists since 2005. Identifiers are taken verbatim from the catalog and always bracket-quoted, so case-sensitive collations work |
| Upsert on a table whose PK is an identity column | Closed by Decision P3 (2026-12-14) | The request for validator V5 to answer `upsert-not-supported` is withdrawn: a supplied key is written inside `SET IDENTITY_INSERT … ON/OFF` in the same batch; 544 now means identity drift (`schema-drift`) and a refused `SET IDENTITY_INSERT` (1088) is `identity-override-denied` (403). See [SQL Server design](../../arch-data-gateway/detail-design/dialects/sql-server.md) |
| Network error numbers on Linux (managed SNI) | Open (real DB) | The refined Connect story maps 53 and 11001, the Windows native SNI numbers. On Linux the number may differ, so the mapper also checks for an inner `SocketException` (claim RD-SS-2) |

## Real-DB claims

Each claim runs only as an opt-in `[Trait("Category","RealDb")]` test on a DevOps-provided SQL Server that the user designates, and everything the test created is removed afterwards.

| ID | Claim |
|---|---|
| RD-SS-1 | SqlClient 8.0.0 connects to SQL Server 2022 or 2025 with `Encrypt=Mandatory`, and a wrong password gives error 18456 |
| RD-SS-2 | On a Linux host, an unknown host and a closed port produce the `SqlException.Number` values the Connect mapper expects, or an inner `SocketException` |
| RD-SS-3 | The catalog queries return the schema the test created. The fingerprint is unchanged on a re-run and changes after `ALTER TABLE … ALTER COLUMN` |
| RD-SS-4 | Three keyset pages over a created table return every row once, including NULLs in a nullable order column, both ASC and DESC |
| RD-SS-5 | The `OUTPUT … INTO @out` forms return the inserted, updated and deleted rows on a table with an `AFTER INSERT, UPDATE, DELETE` trigger, and `AffectedRows` equals the number of rows returned |
| RD-SS-6 | Two concurrent upserts of the same new key produce one insert and one update, and no error 2627 |
| RD-SS-7 | Errors 2627, 2601, 547 (FK and CHECK), 515, 208, 207, 544 and 8152 or 2628 surface with these numbers. The 547 message holds the keyword `FOREIGN KEY` or `CHECK`, also in a non-English session language |
| RD-SS-8 | A `CommandTimeout` expiry surfaces as `Number = -2` |
| RD-SS-9 | `LIKE @p0 ESCAPE '\'` with `%\[x]` matches only values ending in the literal `[x]`, and `%50\%\_off%` only values containing `50%_off`. Parameters bound as `DateTime2` Scale 3, `Time` Scale 0 and `DateTime` compare equal to the stored values of `datetime2(3)`, `time(0)` and `datetime` columns |
| RD-SS-10 | The no-return forms report `ExecuteNonQuery` = 1 for an upsert whether the row existed or not, 0 for a key-only upsert of an existing row, on a table without triggers. A 1,001-row insert in the derived-table `VALUES` form succeeds. `SET NOCOUNT ON` inside a parameterized command (run through `sp_executesql`) does not change the count reported by the next command on the same pooled connection |
