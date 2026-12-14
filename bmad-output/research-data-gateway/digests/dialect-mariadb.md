# Research digest — MariaDB dialect

**Answer first.** Primary-source evidence for the `mariadb` dialect pack, collected 2026-12-14 for the refinement of the [MariaDB dialect epic](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/epic-gw-dialect-mariadb.md). It feeds the [MariaDB dialect design](../../arch-data-gateway/detail-design/dialects/mariadb.md). MariaDB shares the MySqlConnector 3.0.0 driver and every read rule of the [MySQL digest](dialect-mysql.md) (backticks, `@pN`, `LIMIT n`, NULL lowest with a `CASE` key, OR-expanded seek, `ESCAPE '|'`). It differs in six places: `INSERT … RETURNING` and `DELETE … RETURNING` (10.5+), `UPDATE … RETURNING` from 13.0, an upsert with `VALUE(col)` instead of the MySQL row alias, `JSON` as a `LONGTEXT` alias detected through its `json_valid` check, the native `UUID` type (10.7+), and the error numbers 4025 (CHECK) and 1969 (statement timeout). The latest LTS is **12.3** (GA 2026-05-28); the latest stable rolling release is 13.1.

## Sources read

| Source (accessed 2026-12-14) | Claim IDs |
|---|---|
| MariaDB Server documentation — INSERT…RETURNING, <https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/inserting-loading-data/insertreturning> (redirected from mariadb.com/kb/en/insertreturning/) | MA-1 |
| MariaDB — DELETE, <https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/changing-deleting-data/delete> | MA-2 |
| MariaDB — UPDATE, <https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/changing-deleting-data/update>; MariaDB 13.0 Changes and Improvements, <https://mariadb.com/docs/release-notes/community-server/13.0/mariadb-13.0-changes-and-improvements> | MA-3 |
| MariaDB — INSERT ON DUPLICATE KEY UPDATE, <https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/inserting-loading-data/insert-on-duplicate-key-update> | MA-4, MA-5 |
| MariaDB — VALUES / VALUE, <https://mariadb.com/docs/server/reference/sql-functions/secondary-functions/miscellaneous-functions/values-value> | MA-6 |
| MariaDB Jira MDEV-35586 (row alias request, Open) and MDEV-29919, seen through a web search, not opened | MA-7 (Medium) |
| MariaDB — JSON data type, <https://mariadb.com/docs/server/reference/data-types/string-data-types/json> | MA-8 |
| MariaDB — UUID data type, <https://mariadb.com/docs/server/reference/data-types/string-data-types/uuid-data-type> | MA-9 |
| MariaDB — Information Schema `CHECK_CONSTRAINTS`, `TABLES`, `COLUMNS` table pages (`https://mariadb.com/docs/server/reference/system-tables/information-schema/information-schema-tables/…`) | MA-10, MA-11, MA-12 |
| MariaDB — NULL Values, <https://mariadb.com/docs/server/reference/data-types/null-values> | MA-13 |
| MariaDB — LIKE, <https://mariadb.com/docs/server/reference/sql-functions/string-functions/like>; Identifier Names, <https://mariadb.com/docs/server/reference/sql-structure/sql-language-structure/identifier-names>; LIMIT, <https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/selecting-data/limit> | MA-14, MA-15 |
| MariaDB — VERSION(), <https://mariadb.com/docs/server/reference/sql-functions/secondary-functions/information-functions/version> | MA-16 |
| MariaDB Error Code Reference, <https://mariadb.com/docs/server/reference/error-codes/mariadb-error-code-reference> | MA-17 |
| mariadb.org — About / maintenance policy, <https://mariadb.org/about/#maintenance-policy>; MariaDB 13.0 GA announcement (web search, 13.0.2 stable 2026-09-15) | MA-18 |
| [MySQL digest](dialect-mysql.md) MY-D1 … MY-D4, MY-29 … MY-34 (driver facts shared by both packs) | MA-19 |
| [05 per-dialect seek form](../../arch-data-gateway/detail-design/05-cursor-pagination.md#per-dialect-seek-form) (MariaDB row: OR-expanded) | MA-20 |

## Syntax per area

| Area | Finding | Source | Claim ID |
|---|---|---|---|
| Identifier quoting and case | Backtick quoting, a backtick inside a name is doubled; `"` only with `ANSI_QUOTES`, `[ ]` only with the `MSSQL` mode; names may not contain NUL and may not end with a space; most object names ≤ 64 characters | identifier-names | MA-15 |
| Parameter style and binding | Same driver and `@pN` markers as MySQL (client-side interpolation, `NoBackslashEscapes` option) | MY-29 … MY-33 | MA-19 |
| Page clause | `LIMIT row_count` (and `LIMIT offset, row_count`, never used) | limit page | MA-15 |
| Keyset seek form and index use | Not documented on the MariaDB pages read; 05 keeps the OR-expanded form for MariaDB 10.5, matching MySQL | 05 | MA-20 (Medium) |
| NULL ordering | "any `NULL` values are considered to have the lowest value … ordering in `DESC` order will see the `NULL` values appearing last"; no `NULLS FIRST/LAST`; the page suggests `ORDER BY ISNULL(col1), col1` — the same idea as the core `CASE` key | null-values | MA-13 |
| LIKE escaping | Default escape is `\`; "The argument to `ESCAPE` must be a single-character string"; example `'10% off' LIKE '10=%%' ESCAPE '='`. `ESCAPE '\|'` therefore works as on MySQL | like | MA-14 |
| Insert returned rows | `INSERT … RETURNING` "returns a resultset of the inserted rows", "the listed columns for all the rows that are inserted", "including auto-increments and defaults"; aggregate functions are not allowed. Version: MariaDB 10.5.0 (the page no longer states it; it is the reason for the 10.5 floor in [01](../../arch-data-gateway/detail-design/01-connections.md#drivers-decision-2026-12-12-latest-supported-on-net-10)). The syntax allows `RETURNING` after `ON DUPLICATE KEY UPDATE`, but the page describes only inserted rows, so upserts re-select by PK | insertreturning | MA-1 |
| Delete returned rows | "It is possible to return a result set of the deleted rows for a single table"; "`RETURNING` cannot be used in multi-table `DELETE` statements" | delete | MA-2 |
| Update returned rows | "The `RETURNING` clause is available from MariaDB 13.0", single-table only (MDEV-5092); with `OLD_VALUE()` both values can be read. Releases 10.5 to 12.x have no `UPDATE … RETURNING` | update; 13.0 changes | MA-3 |
| Upsert form | Syntax `INSERT … {VALUES \| VALUE} (…) [ON DUPLICATE KEY UPDATE col=expr, …]`; `VALUES()` "returns the column values from the `INSERT` portion of the statement" | insert-on-duplicate-key-update | MA-4 |
| Upsert key matching and counts | "If more than one unique index is matched, only the first is updated." "It is not recommended to use this statement on tables with more than one unique index." Affected rows "1 if a row is inserted, and 2 if a row is updated"; `LAST_INSERT_ID()` returns the new row's id and "is not affected when the statement updates an existing row" | insert-on-duplicate-key-update | MA-5 |
| `VALUE()` vs `VALUES()` | The function "was renamed to `VALUE()`, because it's incompatible with the standard Table Value Constructors syntax"; "The `VALUES()` function can still be used but only in `INSERT ... ON DUPLICATE KEY UPDATE` statements". **Decision:** emit ``VALUE(`c`)`` | values-value | MA-6 |
| MySQL row alias | MariaDB does not document `INSERT … VALUES (…) AS new`; MDEV-35586 asking for it is open. The MySQL upsert text is therefore not reused | search result | MA-7 (Medium) |
| JSON | "`JSON` is an alias for `LONGTEXT COLLATE utf8mb4_bin`"; a `CHECK (json_valid(...))` constraint "is automatically included for types using the `JSON` alias"; the CHECK "can also be manually added to any `LONGTEXT` field". `DESC` shows `longtext`. → JSON is detected from the check clause, and a hand-written `json_valid` check is also treated as JSON (harmless: both hold JSON text) | json | MA-8 |
| UUID | "`UUID` is available from MariaDB 10.7"; "Data retrieved by this data type is in the string representation defined in RFC4122"; stored byte-swapped for versions below 6. The `DATA_TYPE` value is not documented (Assumption: `uuid`, real-DB claim) | uuid-data-type | MA-9 |
| `CHECK_CONSTRAINTS` | Columns `CONSTRAINT_CATALOG` ('def'), `CONSTRAINT_SCHEMA`, `CONSTRAINT_NAME`, `TABLE_NAME`, `LEVEL` ('Column' or 'Table'), `CHECK_CLAUSE`. MySQL's table of the same name has no `TABLE_NAME`, so this query is MariaDB-only | check_constraints page | MA-10 |
| `TABLES.TABLE_TYPE` | `BASE TABLE`, `VIEW`, `SYSTEM VIEW`, `SYSTEM VERSIONED` (a system-versioned table), `SEQUENCE`, `TEMPORARY`. The pack reads `BASE TABLE`, `SYSTEM VERSIONED` (as tables) and `VIEW`; sequences and temporary tables are skipped. `TABLE_ROWS` may be an estimate for InnoDB | tables page | MA-11 |
| `COLUMNS` | `IS_GENERATED` is `ALWAYS` or `NEVER`; `GENERATION_EXPRESSION` holds the expression; `EXTRA` can show `INVISIBLE`; literal defaults in `COLUMN_DEFAULT` are quoted | columns page | MA-12 |
| Version string | `VERSION()` example `10.4.7-MariaDB`; the `MariaDB` marker separates the families | version | MA-16 |
| Error numbers | 1062 `ER_DUP_ENTRY` 23000; 1146 `ER_NO_SUCH_TABLE` 42S02; 1054 `ER_BAD_FIELD_ERROR` 42S22; 1048 `ER_BAD_NULL_ERROR` 23000; 1364 `ER_NO_DEFAULT_FOR_FIELD` HY000; 1451 `ER_ROW_IS_REFERENCED_2` and 1452 `ER_NO_REFERENCED_ROW_2` 23000; 1317 `ER_QUERY_INTERRUPTED` 70100; **4025 `ER_CONSTRAINT_FAILED` 23000** ("CONSTRAINT %`s failed for %`-.192s.%`-.192s"); **1969 `ER_STATEMENT_TIMEOUT`** ("Query execution was interrupted (max_statement_time exceeded)"). 3819 and 3024 do not appear in the MariaDB list | error code reference | MA-17 |
| Releases | LTS: 10.6 (community EOL 2026-07-06), 10.11, 11.4, 11.8 (GA 2025-06-04), **12.3 (GA 2026-05-28, EOL 2029-06-12)**. 10.5 reached community EOL 2025-06-24. Rolling: 13.0 (May 2026; 13.0.2 stable 2026-09-15), 13.1 (Sep 2026, stable); next LTS 13.3 | mariadb.org; search | MA-18 |

## Answers to the open questions

| Question | Status | Answer |
|---|---|---|
| Which parts of the MySQL compiler are reused unchanged (quoting, `LIMIT`, OR-expanded seek) and which differ (`RETURNING`, upsert, JSON, UUID) | ✅ Answered | Reused unchanged: connection provider (builder, allowlist, forced settings), read syntax (quote, `@pN`, `LIMIT`, `CASE` NULL key, `ESCAPE '\|'`), catalog queries for keys and FKs, fingerprint, most of the type map, the connect-phase error map and the data-plane numbers 1062/1586/1022, 1451/1452/1216/1217, 1048/1364, 1146/1054. Different: identity check and version floor, `RETURNING` (insert, delete; update from 13.0), upsert `VALUE()`, tables query (`SYSTEM VERSIONED`), columns query (`IS_GENERATED`), a fifth catalog query for `json_valid` checks, `uuid` → Guid, CHECK 4025 instead of 3819, timeout 1969 instead of 3024 |
| `JSON` detection from the `json_valid` check constraint | ✅ Answered | `CHECK_CONSTRAINTS` row of the column's table whose `CHECK_CLAUSE`, with whitespace removed and compared case-insensitively, equals ``json_valid(`col`)`` on a `longtext` column → `NativeColumnType.Name = "json"` → Json (MA-8, MA-10) |
| Collation name for the fingerprint query on the targeted MariaDB release | ✅ Answered | No collation is named: the shared fingerprint orders by `CAST(… AS BINARY)`, which works on the utf8mb3 metadata of both families (MY-22) |
| `UPDATE` has no `RETURNING`: re-select by PK | ✅ Answered | True for 10.5 to 12.x (re-select by PK). From 13.0 `UPDATE … RETURNING` exists for single-table updates (MA-3) and the pack uses it there |

## Real-database claims

Each claim is an opt-in `[Trait("Category","RealDb")]` case in the named story. It runs only on a DevOps-provided MariaDB server that the user designates, creates its tables with the prefix `gw_rdb_<runId>_`, drops them in a `finally` block and reports the cleanup with the same `information_schema.TABLES` count as the MySQL claims (0 rows).

| ID | Claim | Story |
|---|---|---|
| RDB-MA-1 | On 12.3 LTS (and 10.5 or 10.6 when available) `SELECT VERSION(), @@SESSION.sql_mode` returns a `-MariaDB` version; a wrong password gives 1045 → `connect-auth-failed` | [Connect](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-connect-mariadb.md) |
| RDB-MA-2 | A `JSON` column appears as `longtext` with a `json_valid` row in `CHECK_CONSTRAINTS` (named after the column); a `UUID` column has `DATA_TYPE = 'uuid'`; a sequence is not read; a system-versioned table is read as a table; `IS_GENERATED = 'ALWAYS'` for a virtual column | [Analyze](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-analyze-mariadb.md) |
| RDB-MA-3 | The MySQL read goldens return the reference row sequence on MariaDB; a `uuid` value reads as an RFC 4122 string | [Read SQL](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-read-sql-mariadb.md) |
| RDB-MA-4 | A two-row `INSERT … RETURNING` returns both generated ids; `DELETE … RETURNING` returns the deleted row; the `VALUE()` upsert reports 1 then 2; 4025 and 1969 arrive with those numbers; on 13.x `UPDATE … RETURNING` returns the new values | [Write SQL and errors](../../initiative-data-gateway-roadmap/tickets/epic-gw-dialect-mariadb/tickets/story-write-sql-mariadb.md) |
