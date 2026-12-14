# Firebird digest r1-1 (SQL Account driver)

Decision served: add Firebird as a SQL Analysis dialect (.NET 8 offline analyzer + strict CRUD profile) for Estream SQL Account.
Accessed: 2026-12-11 for every source. Budget: 15 tool calls.

## Local evidence

| Claim | Source | Confidence |
|---|---|---|
| Firebird is not a supported DbType today (SQL_ANYWHERE, SQL_SERVER, ORACLE, MYSQL, POSTGRES only) | repo src/SimpleRDBMSRestfulAPI/Constants/DbType.cs | high |
| Corpus has 0 Firebird SQL. The SQLAccount profile sources are PostgreSQL workflow SQL. Grep for GEN_ID/EXECUTE BLOCK/AR_IV/ST_ITEM/SL_ in the PostgreSQL corpus found 0 hits | corpus/README.md; corpus/postgresql/ | high |

## Web claims

| Claim | Source | Publisher | Pub date | Confidence |
|---|---|---|---|---|
| Wiki page names Firebird 3.0 and links the 3.0.4 installer. Firebird must be on the machine that holds the database (network setup). No embedded/charset statement | https://wiki.sql.com.my/wiki/Firebird | eStream | last edit 2020-09-22 | medium |
| The search snippet of the Unicode upgrade page says to remove FB 1.5/2.0/2.5 and install 3.0.1 before SQL Financial Accounting 5 | https://wiki.sql.com.my/wiki/Unicode_Database_Upgrade_(737-738) | eStream | n/a | low (search snippet only) |
| The search snippet of the ODBC guide says it needs Firebird Server 3.0 or later and charset UTF8 for FB3+, and that settings must be reset if eStream changes FB version or table/field names | https://wiki.sql.com.my/wiki/Firebird_ODBC (search snippet); the docs mirror returned 404 | eStream | n/a | low |
| Current upstream releases are v5.0.4, v4.0.7 and v3.0.14 (2026-04-17). The 2.5 line has no recent release | GitHub API: FirebirdSQL/firebird releases | FirebirdSQL | 2026-04-17 | high |
| .NET provider is still active (EFCore-14.0.0.0 2026-11-19) | GitHub API: FirebirdSQL/NETProvider releases | FirebirdSQL | 2026-11-19 | high |
| FB5 DML: FIRST/SKIP, ROWS (also in UPDATE/DELETE, not mixable), OFFSET/FETCH (SELECT only), WITH LOCK [SKIP LOCKED] on single-table top-level SELECT, selectable procedures in FROM (SUSPEND) | https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-dml.html | Firebird Project | n/a | high |
| Generators are outside transaction control. NEXT VALUE FOR is equivalent to GEN_ID(g,1), so a SELECT that calls either one has a persistent side effect that rollback does not undo | https://firebirdsql.org/manual/generatorguide.html; https://firebirdsql.org/refdocs/langrefupd21-nextvaluefor.html | Firebird Project | n/a | high |
| isc_dsql_prepare prepares without executing. isc_dsql_sql_info(isc_info_sql_stmt_type) returns the type (1 SELECT, 2 INSERT, 3 UPDATE, 4 DELETE, 5 DDL, plus EXEC_PROCEDURE and transaction codes) | https://docwiki.embarcadero.com/InterBase/2020/en/Determining_an_Unknown_Statement_Type_at_Runtime | Embarcadero (InterBase lineage) | n/a | medium |
| The server accepts only positional `?`. FirebirdClient rewrites `@name` to `?` on the client and ignores the `:` prefix | Mark Rotteveel SO answer (kiwix mirror); NETProvider PR #1168 | community | 2021 / n/a | medium |
| antlr/grammars-v4 /sql has no Firebird grammar | GitHub API: antlr/grammars-v4 contents/sql | ANTLR | 2026-12-11 | high |
| Firebird modules are under IDPL and the InterBase-derived code under IPL. Both are MPL 1.1 variants | https://firebirdsql.org/en/licensing/ | Firebird Project | n/a | high |

## Recommendation

| Option | Fit | Verdict |
|---|---|---|
| Offline parser | No ANTLR grammar and no .NET Firebird AST. We would need a hand-written strict-subset tokenizer and recognizer | Required as the fail-closed first gate. Accept only SELECT/INSERT/UPDATE/DELETE plus FIRST/SKIP/ROWS/OFFSET-FETCH. Deny EXECUTE BLOCK/STATEMENT/PROCEDURE, MERGE, UPDATE OR INSERT (policy choice), DDL, SET TRANSACTION, WITH LOCK, GEN_ID/NEXT VALUE FOR, RDB$SET_CONTEXT, and UDF/UDR calls outside an allowlist |
| Engine-prepare oracle | Engine-exact statement type without execution | Only a confirmatory second gate. Prepare side effects (DDL, GEN_ID) are unverified |
| Hybrid | Offline deny-first, then prepare and require the stmt_type to match | **Recommended**. Test the prepare side effects on a disposable FB3 database before relying on it |

## Leads
- FB 3/4/5 language references: sections for RETURNING (5.0 multi-row?), MERGE, UPDATE OR INSERT, EXECUTE BLOCK, and EXECUTE STATEMENT
- Firebird src/dsql/parse.y as the grammar source of truth
- The connection string the eStream SQLAccount SDK/COM uses, and the default SYSDBA credentials
- Gudu GSP vendor list
- SqlParserCS dialects
- The DB_DIALECT of the SQL Account database (dialect 3 is assumed)

## Not found
- An authoritative current FB version for SQL Account (the last confirmed page is from 2020)
- eStream statements on embedded vs server mode, charset per database, and dialect
- Documentation of whether prepare evaluates GEN_ID or commits DDL
- Gudu GSP Firebird support
- Firebird docker image provenance
