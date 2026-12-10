using System.Text.RegularExpressions;
using Microsoft.SqlServer.TransactSql.ScriptDom;
using DbType = SimpleRDBMSRestfulAPI.Constants.DbType;

namespace SimpleRDBMSRestfulAPI.Security;

public interface IReadOnlySqlValidator
{
    /// <summary>Throws <see cref="SqlRejectedException"/> unless the text is a single read-only SELECT.</summary>
    void EnsureReadOnly(string sql, DbType dbType);
}

/// <summary>
/// First line of defence for the raw SQL and entity endpoints: only one SELECT (or WITH ... SELECT)
/// statement, no data-changing or administrative keywords, no dangerous server functions.
///
/// It is an allowlist check on tokens, not a regex over the text: the SQL is lexed (strings,
/// quoted identifiers and comments are recognised for the target dialect, under every lexing
/// variant that dialect allows), and SQL Server queries are also parsed with Microsoft's T-SQL
/// parser. The second line of defence is the read-only transaction used to run the query
/// (PostgreSQL, MySQL) and, above all, a database user that only has SELECT rights.
/// </summary>
public sealed partial class ReadOnlySqlValidator : IReadOnlySqlValidator
{
    public const int MaxSqlLength = 100_000;

    // Unquoted words that never belong in a single read-only SELECT. Several are T-SQL statement
    // starters, because T-SQL does not need ';' between statements ("SELECT 1 DELETE FROM t").
    private static readonly HashSet<string> ForbiddenKeywords = new(StringComparer.OrdinalIgnoreCase)
    {
        "ALTER", "ATTACH", "BACKUP", "BEGIN", "BULK", "CALL", "CHECKPOINT", "COMMIT", "COPY", "CREATE",
        "DBCC", "DEALLOCATE", "DECLARE", "DELETE", "DENY", "DETACH", "DO", "DROP", "DUMPFILE", "EXEC",
        "EXECUTE", "GRANT", "HANDLER", "IMPORT", "INSERT", "INTO", "KILL", "LOAD", "LOCK", "MERGE",
        "OPENDATASOURCE", "OPENQUERY", "OPENROWSET", "OPENXML", "OUTFILE", "PREPARE", "RECONFIGURE",
        "RENAME", "RESTORE", "REVERT", "REVOKE", "ROLLBACK", "SAVEPOINT", "SET", "SETUSER", "SHUTDOWN",
        "TRUNCATE", "UPDATE", "UPDATETEXT", "UPSERT", "USE", "VACUUM", "WAITFOR", "WRITETEXT",
    };

    // Functions with side effects, file/network access, or that only exist to stall the server.
    private static readonly HashSet<string> ForbiddenFunctions = new(StringComparer.OrdinalIgnoreCase)
    {
        // PostgreSQL
        "pg_sleep", "pg_sleep_for", "pg_sleep_until", "pg_terminate_backend", "pg_cancel_backend",
        "pg_reload_conf", "pg_rotate_logfile", "pg_switch_wal", "pg_promote", "pg_stat_file",
        "pg_create_restore_point", "pg_logical_emit_message", "set_config", "setval", "nextval",
        "query_to_xml", "query_to_xmlschema", "query_to_xml_and_xmlschema", "cursor_to_xml",
        "cursor_to_xmlschema", "txid_current", "pg_current_xact_id",
        // MySQL / MariaDB
        "load_file", "sleep", "benchmark", "get_lock", "release_lock", "release_all_locks", "sys_exec", "sys_eval",
    };

    private static readonly string[] ForbiddenFunctionPrefixes =
    [
        "pg_read_", "pg_ls_", "pg_file_", "pg_advisory", "pg_try_advisory", "lo_", "dblink",   // PostgreSQL
        "xp_", "sp_",                                                                           // SQL Server, SQL Anywhere
        "sa_",                                                                                  // SQL Anywhere system procedures
        "dbms_", "utl_",                                                                        // Oracle packages
    ];

    public void EnsureReadOnly(string sql, DbType dbType)
    {
        if (string.IsNullOrWhiteSpace(sql))
        {
            throw new SqlRejectedException("The query is empty.");
        }
        if (sql.Length > MaxSqlLength)
        {
            throw new SqlRejectedException($"The query is longer than {MaxSqlLength} characters.");
        }
        if (sql.Contains('\0'))
        {
            throw new SqlRejectedException("The query contains a NUL character.");
        }
        if (UnicodeEscapeQuote().IsMatch(sql))
        {
            throw new SqlRejectedException("Unicode-escaped strings or identifiers (U&'...') are not allowed.");
        }

        foreach (var mode in LexModes(dbType))
        {
            List<SqlToken> tokens;
            try
            {
                tokens = SqlLexer.Tokenize(sql, mode);
            }
            catch (SqlLexException ex)
            {
                throw new SqlRejectedException(ex.Message);
            }
            CheckTokens(tokens);
        }

        if (dbType == DbType.SQL_SERVER)
        {
            CheckTransactSql(sql);
        }
    }

    [GeneratedRegex(@"[Uu]&\s*['""]")]
    private static partial Regex UnicodeEscapeQuote();

    /// <summary>Every lexing variant the engine may use; the query must pass under all of them.</summary>
    public static IEnumerable<SqlLexMode> LexModes(DbType dbType)
    {
        SqlLexMode fixedOn;
        SqlLexMode varying;
        switch (dbType)
        {
            case DbType.SQL_SERVER:
                fixedOn = SqlLexMode.BracketIdentifiers | SqlLexMode.NestedBlockComments;
                varying = SqlLexMode.None;
                break;
            case DbType.POSTGRES:
                fixedOn = SqlLexMode.DollarQuotes | SqlLexMode.NestedBlockComments;
                varying = SqlLexMode.BackslashEscapes; // E'...' strings, standard_conforming_strings
                break;
            case DbType.MYSQL:
                fixedOn = SqlLexMode.BacktickIdentifiers | SqlLexMode.HashComments;
                varying = SqlLexMode.BackslashEscapes | SqlLexMode.BackslashInDoubleQuotes | SqlLexMode.DashCommentNeedsSpace;
                break;
            case DbType.ORACLE:
                fixedOn = SqlLexMode.OracleQQuotes; // Oracle always understands q'[...]'
                varying = SqlLexMode.None;
                break;
            default: // SQL Anywhere and anything unknown: assume nothing, try everything
                fixedOn = SqlLexMode.None;
                varying = SqlLexMode.BackslashEscapes | SqlLexMode.BackslashInDoubleQuotes | SqlLexMode.BracketIdentifiers
                          | SqlLexMode.BacktickIdentifiers | SqlLexMode.NestedBlockComments | SqlLexMode.HashComments;
                break;
        }

        // enumerate all subsets of the varying flags
        var bits = Enum.GetValues<SqlLexMode>().Where(f => f != SqlLexMode.None && varying.HasFlag(f)).ToArray();
        for (var mask = 0; mask < 1 << bits.Length; mask++)
        {
            var mode = fixedOn;
            for (var b = 0; b < bits.Length; b++)
            {
                if ((mask & (1 << b)) != 0) mode |= bits[b];
            }
            yield return mode;
        }
    }

    private static void CheckTokens(List<SqlToken> tokens)
    {
        if (tokens.Count == 0)
        {
            throw new SqlRejectedException("The query is empty.");
        }

        // one statement: a ';' may only be the last token(s)
        var lastCode = tokens.Count - 1;
        while (lastCode >= 0 && tokens[lastCode] is { Kind: SqlTokenKind.Symbol, Text: ";" }) lastCode--;
        for (var i = 0; i <= lastCode; i++)
        {
            if (tokens[i] is { Kind: SqlTokenKind.Symbol, Text: ";" })
            {
                throw new SqlRejectedException("Only one statement is allowed (found ';' before the end).");
            }
        }
        if (lastCode < 0)
        {
            throw new SqlRejectedException("The query is empty.");
        }

        // must start with SELECT or WITH (optionally after opening parentheses)
        var first = 0;
        while (first <= lastCode && tokens[first] is { Kind: SqlTokenKind.Symbol, Text: "(" }) first++;
        if (first > lastCode || tokens[first].Kind != SqlTokenKind.Word
            || !(tokens[first].Text.Equals("SELECT", StringComparison.OrdinalIgnoreCase)
                 || tokens[first].Text.Equals("WITH", StringComparison.OrdinalIgnoreCase)))
        {
            throw new SqlRejectedException("Only SELECT queries (optionally starting with WITH) are allowed.");
        }

        for (var i = 0; i <= lastCode; i++)
        {
            var t = tokens[i];
            if (t.Kind == SqlTokenKind.Word && ForbiddenKeywords.Contains(t.Text))
            {
                throw new SqlRejectedException($"'{t.Text.ToUpperInvariant()}' is not allowed in a read-only query.");
            }

            if (t.Kind is SqlTokenKind.Word or SqlTokenKind.QuotedIdent
                && i + 1 <= lastCode && tokens[i + 1] is { Kind: SqlTokenKind.Symbol, Text: "(" }
                && IsForbiddenFunction(t.Text))
            {
                throw new SqlRejectedException($"The function '{t.Text}' is not allowed.");
            }
        }
    }

    private static bool IsForbiddenFunction(string name)
    {
        var n = name.Trim();
        return ForbiddenFunctions.Contains(n)
               || ForbiddenFunctionPrefixes.Any(p => n.StartsWith(p, StringComparison.OrdinalIgnoreCase));
    }

    private static void CheckTransactSql(string sql)
    {
        var parser = new TSql170Parser(initialQuotedIdentifiers: true);
        var fragment = parser.Parse(new StringReader(sql), out var errors);
        if (errors.Count > 0)
        {
            throw new SqlRejectedException($"The query could not be parsed as T-SQL: {errors[0].Message}");
        }

        if (fragment is not TSqlScript script
            || script.Batches.Count != 1
            || script.Batches[0].Statements.Count != 1)
        {
            throw new SqlRejectedException("Only one statement is allowed.");
        }

        if (script.Batches[0].Statements[0] is not SelectStatement select)
        {
            throw new SqlRejectedException("Only SELECT queries are allowed.");
        }
        if (select.Into != null)
        {
            throw new SqlRejectedException("SELECT ... INTO is not allowed.");
        }

        var visitor = new ExternalDataVisitor();
        fragment.Accept(visitor);
        if (visitor.Found != null)
        {
            throw new SqlRejectedException($"{visitor.Found} is not allowed.");
        }
    }

    private sealed class ExternalDataVisitor : TSqlFragmentVisitor
    {
        public string? Found { get; private set; }

        public override void ExplicitVisit(OpenRowsetTableReference node) => Found ??= "OPENROWSET";
        public override void ExplicitVisit(BulkOpenRowset node) => Found ??= "OPENROWSET(BULK ...)";
        public override void ExplicitVisit(OpenQueryTableReference node) => Found ??= "OPENQUERY";
        public override void ExplicitVisit(AdHocTableReference node) => Found ??= "OPENDATASOURCE";
        public override void ExplicitVisit(OpenXmlTableReference node) => Found ??= "OPENXML";
        public override void ExplicitVisit(InternalOpenRowset node) => Found ??= "OPENROWSET";
        public override void ExplicitVisit(SelectStatement node)
        {
            if (node.Into != null) Found ??= "SELECT ... INTO";
            base.ExplicitVisit(node);
        }
    }
}
