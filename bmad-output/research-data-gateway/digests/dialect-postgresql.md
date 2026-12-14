# Research digest — PostgreSQL dialect

**Answer first.** The PostgreSQL pack can be built from the official references with one syntax variant for PostgreSQL 12 to 19: `"x"` quoting with `""` doubling, Npgsql named markers `@p0`, `LIMIT n`, explicit `NULLS FIRST/LAST`, a row-value seek for NOT NULL same-direction keys, `RETURNING` on every write and `INSERT … ON CONFLICT (pk) DO UPDATE` for upsert (not `MERGE`). The catalog is read from `pg_catalog`, not `information_schema`, because domains, enums, arrays, identity, generated columns, partitions and type modifiers are only fully visible there. Three findings change the earlier plan: Npgsql 10 cannot read a `numeric` beyond .NET `decimal` as a string (it needs text-format results), a `timestamptz` parameter must carry offset 0, and Npgsql wraps socket, timeout and TLS failures in `NpgsqlException`, so the connect error map reads the inner exception. All sources were accessed on 2026-12-14. The findings feed the [PostgreSQL dialect design](../../arch-data-gateway/detail-design/dialects/postgresql.md) and the [dialect pack epic](../../initiative-data-gateway/tickets/epic-gw-dialect-postgresql/epic-gw-dialect-postgresql.md).

## Sources

| Source | URL | Status | Claim IDs |
|---|---|---|---|
| PostgreSQL 18 docs: lexical structure | https://www.postgresql.org/docs/18/sql-syntax-lexical.html | Read | PG-01, PG-02 |
| PostgreSQL 18 docs: `SELECT` | https://www.postgresql.org/docs/18/sql-select.html | Read | PG-03, PG-04 |
| PostgreSQL 18 docs: pattern matching (`LIKE`) | https://www.postgresql.org/docs/18/functions-matching.html | Read | PG-05 |
| PostgreSQL 18 docs: row constructor comparison | https://www.postgresql.org/docs/18/functions-comparisons.html | Read | PG-06 |
| PostgreSQL 12, 17 and 18 docs: `INSERT` | https://www.postgresql.org/docs/18/sql-insert.html | Read | PG-07 … PG-10 |
| PostgreSQL 14–18 docs: `MERGE` (404 on 14; `RETURNING` from 17) | https://www.postgresql.org/docs/18/sql-merge.html | Read | PG-11 |
| PostgreSQL 18 docs: error codes appendix | https://www.postgresql.org/docs/18/errcodes-appendix.html | Read | PG-12 |
| PostgreSQL 12, 13, 14 and 18 docs: `pg_class`, `pg_attribute` | https://www.postgresql.org/docs/18/catalog-pg-class.html, https://www.postgresql.org/docs/18/catalog-pg-attribute.html | Read | PG-13, PG-14 |
| PostgreSQL 18 docs: collations; PostgreSQL 12 docs: binary string functions | https://www.postgresql.org/docs/18/collation.html, https://www.postgresql.org/docs/12/functions-binarystring.html | Read | PG-15 |
| PostgreSQL versioning policy | https://www.postgresql.org/support/versioning/ | Read | PG-16 |
| Npgsql docs: basic usage (parameters, batching) | https://www.npgsql.org/doc/basic-usage.html | Read | NP-01 |
| Npgsql docs: type mapping | https://www.npgsql.org/doc/types/basic.html | Read | NP-02 |
| Npgsql docs: date and time | https://www.npgsql.org/doc/types/datetime.html | Read | NP-03 |
| Npgsql docs: enums | https://www.npgsql.org/doc/types/enums_and_composites.html | Read | NP-04 |
| Npgsql v10.0.4 source (`Internal/ResolverFactories/AdoTypeInfoResolverFactory.cs`, `ExtraConversionsTypeInfoResolverFactory.cs`, `NpgsqlCommand.cs`, `NpgsqlParameter.cs`, `Internal/NpgsqlConnector.cs`) | https://github.com/npgsql/npgsql/tree/v10.0.4/src/Npgsql | Read | NP-05 … NP-08 |
| API probe: net10.0 console app referencing Npgsql 10.0.4, no database connection (`/tmp/pg-probe`, run 2026-12-14) | — | Run | NP-09, NP-11 |
| NuGet registration for `Npgsql` and `Npgsql.EntityFrameworkCore.PostgreSQL` | https://api.nuget.org/v3/registration5-gz-semver2/npgsql/index.json | Read | NP-10 |
| [dab-and-keyset-r3-1 digest](dab-and-keyset-r3-1.md) K1 | — | Read | PG-06 |
| [web-r2-1 digest](web-r2-1.md) C17 | — | Read | NP-11 |

## Claims

| ID | Claim (quoted or observed) | Source | Used for |
|---|---|---|---|
| PG-01 | "Quoting an identifier also makes it case-sensitive, whereas unquoted names are always folded to lower case." "Quoted identifiers can contain any character, except the character with code zero. (To include a double quote, write two double quotes.)" "By default, NAMEDATALEN is 64 so the maximum identifier length is 63 bytes." | lexical structure | `QuoteIdentifier`: always quote, double `"`, reject NUL |
| PG-02 | "as of PostgreSQL 9.1, the default is `on`, meaning that backslash escapes are recognized only in escape string constants" (`standard_conforming_strings`) | lexical structure | No string literal in generated SQL; see PG-05 |
| PG-03 | `LIMIT { count \| ALL }`; "If the count expression evaluates to NULL, it is treated as LIMIT ALL". SQL:2008 `FETCH FIRST` is also supported | `SELECT` | `LimitClause` = `LIMIT n`, placement `End` |
| PG-04 | "If neither is specified, the default behavior is `NULLS LAST` when `ASC` is specified or implied, and `NULLS FIRST` when `DESC` is specified (thus, the default is to act as though nulls are larger than non-nulls)." | `SELECT` | `NullsOrdering` writes the clause explicitly; `nullsSortLow = false` |
| PG-05 | "The default escape character is the backslash but a different one can be selected by using the `ESCAPE` clause. To match the escape character itself, write two escape characters." Omitting `ESCAPE` is "slightly nonstandard" in PostgreSQL. With `standard_conforming_strings` off, backslashes in literal string constants need doubling | pattern matching | `LikeEscape('\\', "", "\\%_")`: no `ESCAPE` literal, so the SQL holds no quote and does not depend on `standard_conforming_strings` |
| PG-06 | Row constructor comparison: "the row elements are compared left-to-right, stopping as soon as an unequal or null pair of elements is found. If either of this pair of elements is null, the result of the row comparison is unknown (null)". K1: PostgreSQL has "a proper support of row value predicates" (index-friendly) | comparisons; K1 | Row-value seek only when every key column is NOT NULL and has the same direction (core story 5 rule) |
| PG-07 | `ON CONFLICT` inference: "All table_name unique indexes that, without regard to order, contain exactly the conflict_target-specified columns/expressions are inferred (chosen) as arbiter indexes." "If an attempt at inference is unsuccessful, an error is raised." `ON CONFLICT` is on the PostgreSQL 12 page | `INSERT` | Conflict target = the PK columns; the PK index always matches |
| PG-08 | "In all cases, only `NOT DEFERRABLE` constraints and unique indexes are supported as arbiters." | `INSERT` | Upsert on a table with a deferrable PK fails with `database-error` (edge case) |
| PG-09 | `RETURNING` returns "each row actually inserted (or updated, if an `ON CONFLICT DO UPDATE` clause was used) … Only rows that were successfully inserted or updated will be returned." A `DO NOTHING` conflict returns no row. `excluded` holds the proposed row; "the effects of all per-row `BEFORE INSERT` triggers are reflected in `excluded` values". The command tag count is "the number of rows inserted or updated" | `INSERT` | Upsert with update columns → `Returning`; key-only upsert → `DO NOTHING` + `ReselectByKey` |
| PG-10 | `VALUES ( … ) [, …]` inserts "one or more rows"; `ON CONFLICT DO UPDATE` raises a cardinality violation when one statement affects the same row twice. PostgreSQL 18 adds `RETURNING OLD/NEW` (absent from the 17 page) | `INSERT` (17, 18) | Multi-row insert in one statement on every version; `RETURNING OLD/NEW` not used |
| PG-11 | `MERGE` exists from 15 (the 14 page is 404) and gains `RETURNING` in 17. The `MERGE` page: "You may also wish to consider using `INSERT … ON CONFLICT` as an alternative statement which offers the ability to run an `UPDATE` if a concurrent `INSERT` occurs." | `MERGE` | Upsert uses `ON CONFLICT` on every version; `supportsMerge` is informational |
| PG-12 | SQLSTATEs: 23505 unique_violation, 23503 foreign_key_violation, 23502 not_null_violation, 23514 check_violation, 23P01 exclusion_violation, 23001 restrict_violation, 42P01 undefined_table, 42703 undefined_column, 42883 undefined_function, 42804 datatype_mismatch, 42501 insufficient_privilege, 57014 query_canceled, 55P03 lock_not_available, 40P01 deadlock_detected, 40001 serialization_failure, 28P01 invalid_password, 28000 invalid_authorization_specification, 3D000 invalid_catalog_name, 21000 cardinality_violation, 428C9 generated_always, 22001 string_data_right_truncation, 22003 numeric_value_out_of_range, 22P02 invalid_text_representation, 25006 read_only_sql_transaction, 57P01 admin_shutdown, 57P03 cannot_connect_now, 53300 too_many_connections, 0A000 feature_not_supported, 55000 object_not_in_prerequisite_state, 25P03 idle_in_transaction_session_timeout, 25P04 transaction_timeout | error codes | `IErrorMapper` tables |
| PG-13 | `reltuples`: "If the table has never yet been vacuumed or analyzed, `reltuples` contains `-1`" (14+; the 12 and 13 pages have no `-1`). `relkind`: `r` table, `v` view, `m` materialized view, `f` foreign table, `p` partitioned table (and `i`, `S`, `t`, `c`, `I`). `relispartition`: "True if table or index is a partition" | `pg_class` | Relation filter; row estimate null when negative |
| PG-14 | `attidentity`: zero byte = not identity, `a` = always, `d` = by default. `attgenerated`: zero byte, `s` = stored, `v` = virtual (`v` new in 18; the column exists from 12). `attnum` ≥ 1 for user columns; `attisdropped`; `atttypmod` −1 when unused | `pg_attribute` | Column query, identity and computed flags |
| PG-15 | "The C and POSIX collations … sort by byte values … stable across all versions for a given database encoding". `sha256(bytea)` exists in PostgreSQL 12 | collations; binary strings | Fingerprint ordered with `COLLATE "C"`, row hash with `sha256` (no `md5`, which FIPS builds may refuse) |
| PG-16 | Supported: 19 (first release 2026-11-19), 18, 17, 16, 15. Not supported: 14 (final release 2026-11-12), 13 (2025-11-13), 12 (2024-11-21) | versioning policy | 12 stays the plan minimum ([01](../../arch-data-gateway/detail-design/01-connections.md#drivers-decision-2026-12-12-latest-supported-on-net-10)), but 12–14 are end of life; 19 uses the same syntax |
| NP-01 | "the recommended placeholder style is positional (`$1`, `$2`)"; named placeholders make Npgsql "parse your SQL and rewrite it to use positional placeholders"; `DataTypeName` sets a PostgreSQL type name on a parameter; `NpgsqlBatch` replaces semicolon batching | basic usage | Named `@p0` kept (see NP-06) |
| NP-02 | Mapping table: boolean→bool, smallint→short, integer→int, bigint→long, real→float, double precision→double, numeric→decimal (BigInteger write 6.0+), money→decimal (`Money`), text/varchar/char/citext/json/jsonb/xml/name→string, uuid→Guid, bytea→byte[], timestamp→`DateTime` Unspecified, timestamptz→`DateTime` Utc or `DateTimeOffset`, interval→TimeSpan, inet→IPAddress, arrays→T[] | type mapping | Type map and `NpgsqlDbType` per type |
| NP-03 | "trying to send a non-UTC DateTime as `timestamptz` will throw an exception"; `DateTimeOffset` to `timestamptz` "only with Offset=0"; Local/Unspecified `DateTime` maps to `timestamp`. From 10.0, `date` reads as `DateOnly` and `time` as `TimeOnly` by default | date and time | `Bind` converts `DateTimeOffset` to UTC; reads match the core canonical CLR types |
| NP-04 | Unmapped enums: "Npgsql allows reading and writing enums as simple strings" with `DataTypeName = "mood"` and `GetFieldValue<string>` | enums | Enum columns bind by `DataTypeName` |
| NP-05 | v10.0.4 resolvers: `numeric` maps to `decimal` (default) and, in extra conversions, to `byte`, `short`, `int`, `long`, `BigInteger`; there is no `string` mapping for `numeric`. The `unknown` data type accepts `string` | source | Big decimals need text-format results (`UnknownResultTypeList`); `BigDecimal` filter values bind as `NpgsqlDbType.Unknown` strings, so no SQL `CAST` is needed |
| NP-06 | `NpgsqlParameter` strips a leading `@` or `:` from `ParameterName`; a parameter is positional only when `ParameterName` is empty; "Mixing named and positional parameters isn't supported"; named parameters need `Npgsql.EnableSqlRewriting` (on by default); "A statement cannot have more than 65535 parameters" | `NpgsqlParameter.cs`, `NpgsqlCommand.cs` | `ParameterName(i) = "@p" + i`; `maxParameters = 65535` |
| NP-07 | Connect failures: `throw new NpgsqlException($"Failed to connect to {endpoint}", e)` with `e` a `SocketException` or `new TimeoutException("Timeout during connection attempt")`; TLS: `throw new NpgsqlException("Exception while performing SSL handshake", e)` | `NpgsqlConnector.cs` | Connect map reads `InnerException` |
| NP-08 | Command timeout: when PostgreSQL answers 57014 after Npgsql's own cancellation, Npgsql throws `OperationCanceledException` for a user token, else `new NpgsqlException("Exception while reading from stream", new TimeoutException("Timeout during reading attempt"))`; an unsolicited 57014 (server `statement_timeout`, `pg_cancel_backend`) surfaces as `PostgresException` | `NpgsqlConnector.cs` | `statement-timeout` mapping |
| NP-09 | `NpgsqlCommand.AllResultTypesAreUnknown` and `UnknownResultTypeList` (`bool[]`) exist; `NpgsqlDbType.Unknown` exists; `NpgsqlParameter.DataTypeName` exists; `NpgsqlConnection.ClearPool` exists | probe | Big-decimal read path, binding, connect retry |
| NP-10 | Npgsql 10.0.4 published 2026-11-20 (net8.0, net9.0, net10.0); Npgsql 11.0.0 published 2026-11-20 (net10.0 only); `Npgsql.EntityFrameworkCore.PostgreSQL` 10.0.x depends on Npgsql 10.x, and its 11.0.0 targets net11.0 | NuGet | Driver stays Npgsql 10.0.4 (one Npgsql per process with the EF Core 10 store provider) |
| NP-11 | Probe: `PostgresException(string messageText, string severity, string invariantSeverity, string sqlState)` is public and is a `DbException`, `IsTransient=false` for 23505 and 57014; `NpgsqlException(string, Exception)` is public, `SqlState` null, `IsTransient` true; the builder throws `ArgumentException("Couldn't set foo")` for an unknown key; `ConnectionString` keeps the input key order; defaults `Timeout=15`, `Command Timeout=30` (as C17) | probe | Mocked error tests; allowlist before the Npgsql builder; canonical string sorts keys |

## Syntax per area

| Area | Finding | Claim ID |
|---|---|---|
| Identifier quoting and case | Always `"name"` with `"` doubled; exact catalog case kept; NUL rejected; names come from the snapshot (≤ 63 bytes) | PG-01 |
| Parameter style and binding | Named `@p0` through Npgsql rewriting; `$n` would need unnamed parameters, which the core executor does not create | NP-01, NP-06 |
| Page clause | `LIMIT n` at the end | PG-03 |
| Keyset seek form and index use | Row value `(a, b) > (@p0, @p1)` for NOT NULL same-direction keys; otherwise the core OR-expanded form | PG-06 |
| NULL ordering | `NULLS FIRST` / `NULLS LAST` written explicitly | PG-04 |
| LIKE escaping | Backslash is the default escape; no `ESCAPE` clause | PG-05 |
| Catalog queries | `pg_catalog` relations, attributes, types, indexes and constraints; privilege-filtered | PG-13, PG-14 |
| Native type → snapshot type | See the dialect design type map | NP-02 … NP-05 |
| Insert, update, delete and returned rows | Multi-row `VALUES`; `RETURNING` on every DML | PG-09, PG-10 |
| Upsert | `ON CONFLICT (pk) DO UPDATE SET c = EXCLUDED.c`; `DO NOTHING` when only the key is given | PG-07 … PG-11 |
| Transactions and statement timeout / cancellation | Executor transaction; Npgsql timeout → `NpgsqlException` with inner `TimeoutException`; server 57014 → `PostgresException` | NP-08 |
| Error codes (connect, schema drift, constraint violations) | SQLSTATE table; connect failures by inner exception | PG-12, NP-07 |

## Open questions

| Question | Status | Answer |
|---|---|---|
| Unconstrained `numeric` and `numeric(p>28)` read path (`GetFieldValue<string>`) | Answered | Not possible in Npgsql 10 (NP-05). The column must arrive in text format: the pack sets `NpgsqlCommand.UnknownResultTypeList` for `BigDecimal` result columns (NP-09) and reads a string. This needs a core hook to prepare the command (requested change); until it ships, values within `decimal` range read correctly and larger values fail |
| `jsonb` filters limited to `isNull` | Answered | Yes. `json` and `jsonb` map to `Json`; core validator rule V6 limits `Json` to `IsNull` and V14 forbids it as a cursor column |
| Row-value seek only when every cursor column has the same direction and is NOT NULL; confirm the fallback golden | Answered | Yes (PG-06: a NULL pair makes the row comparison unknown). Goldens R5, R9 and R10 of the Read SQL story fix the fallback |
| Fingerprint query collation `"C"` on non-default database collations | Answered | `COLLATE "C"` exists in every database and sorts by bytes (PG-15), so the order does not depend on the database collation. A real-DB claim confirms it on an ICU-collated database |
| `ON CONFLICT` vs `MERGE` | Answered | `ON CONFLICT` on every version (PG-07, PG-11) |
| Positional `$n` vs named `@p` | Answered | Named `@p` (NP-06) |
