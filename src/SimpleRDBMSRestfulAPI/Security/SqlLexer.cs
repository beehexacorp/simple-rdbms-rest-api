using System.Text;

namespace SimpleRDBMSRestfulAPI.Security;

public enum SqlTokenKind
{
    Word,          // unquoted identifier or keyword
    QuotedIdent,   // "x", [x], `x`  (text = unquoted content)
    String,        // '...', $$...$$, q'[...]'
    Number,
    Parameter,     // @x, :x, ?, $1
    Symbol,        // any other single character
}

public readonly record struct SqlToken(SqlTokenKind Kind, string Text);

/// <summary>
/// Lexer switches. SQL dialects disagree on how strings, identifiers and comments are delimited,
/// and every disagreement is a way to hide SQL from a checker. The validator lexes the same text
/// under every plausible combination for the target engine and requires all of them to pass.
/// </summary>
[Flags]
public enum SqlLexMode
{
    None = 0,
    BackslashEscapes = 1 << 0,       // MySQL, SQL Anywhere, PostgreSQL E'' strings
    DollarQuotes = 1 << 1,           // PostgreSQL $tag$...$tag$
    BracketIdentifiers = 1 << 2,     // SQL Server, SQL Anywhere [ident]
    BacktickIdentifiers = 1 << 3,    // MySQL, SQL Anywhere `ident`
    HashComments = 1 << 4,           // MySQL # comment
    NestedBlockComments = 1 << 5,    // PostgreSQL, SQL Server
    DashCommentNeedsSpace = 1 << 6,  // MySQL: "--" starts a comment only when followed by whitespace
    OracleQQuotes = 1 << 7,          // Oracle q'[...]'
    BackslashInDoubleQuotes = 1 << 8, // MySQL "..." strings (when ANSI_QUOTES is off)
}

public sealed class SqlLexException(string message) : Exception(message);

public static class SqlLexer
{
    public static List<SqlToken> Tokenize(string sql, SqlLexMode mode)
    {
        var tokens = new List<SqlToken>();
        var i = 0;
        var n = sql.Length;

        while (i < n)
        {
            var c = sql[i];

            if (char.IsWhiteSpace(c))
            {
                i++;
                continue;
            }

            // -- line comment
            if (c == '-' && Peek(sql, i + 1) == '-')
            {
                var after = Peek(sql, i + 2);
                if (!mode.HasFlag(SqlLexMode.DashCommentNeedsSpace) || after == '\0' || char.IsWhiteSpace(after) || char.IsControl(after))
                {
                    i = SkipToLineEnd(sql, i + 2);
                    continue;
                }
            }

            // # line comment (MySQL)
            if (c == '#' && mode.HasFlag(SqlLexMode.HashComments))
            {
                i = SkipToLineEnd(sql, i + 1);
                continue;
            }

            // /* block comment */
            if (c == '/' && Peek(sql, i + 1) == '*')
            {
                var marker = Peek(sql, i + 2);
                if (marker == '!' || (marker is 'M' or 'm' && Peek(sql, i + 3) == '!'))
                {
                    // MySQL/MariaDB executable comments run their content as SQL
                    throw new SqlRejectedException("Executable comments (/*! ... */) are not allowed.");
                }
                i = SkipBlockComment(sql, i, mode.HasFlag(SqlLexMode.NestedBlockComments));
                continue;
            }

            // Oracle q'X...X'
            if (mode.HasFlag(SqlLexMode.OracleQQuotes) && (c is 'q' or 'Q') && Peek(sql, i + 1) == '\''
                && (i == 0 || !IsWordPart(sql[i - 1])
                    || (sql[i - 1] is 'n' or 'N' && (i == 1 || !IsWordPart(sql[i - 2])))))
            {
                i = ReadOracleQQuote(sql, i + 2, tokens);
                continue;
            }

            if (c == '\'')
            {
                i = ReadQuoted(sql, i, '\'', mode.HasFlag(SqlLexMode.BackslashEscapes), SqlTokenKind.String, tokens);
                continue;
            }

            if (c == '"')
            {
                i = ReadQuoted(sql, i, '"', mode.HasFlag(SqlLexMode.BackslashInDoubleQuotes), SqlTokenKind.QuotedIdent, tokens);
                continue;
            }

            if (c == '`' && mode.HasFlag(SqlLexMode.BacktickIdentifiers))
            {
                i = ReadQuoted(sql, i, '`', backslash: false, SqlTokenKind.QuotedIdent, tokens);
                continue;
            }

            if (c == '[' && mode.HasFlag(SqlLexMode.BracketIdentifiers))
            {
                i = ReadBracketIdentifier(sql, i, tokens);
                continue;
            }

            if (c == '$' && mode.HasFlag(SqlLexMode.DollarQuotes) && TryReadDollarQuote(sql, ref i, tokens))
            {
                continue;
            }

            if (c == '$' && char.IsDigit(Peek(sql, i + 1)))
            {
                var start = i++;
                while (i < n && char.IsDigit(sql[i])) i++;
                tokens.Add(new SqlToken(SqlTokenKind.Parameter, sql[start..i]));
                continue;
            }

            if ((c is '@' or ':') && IsWordStart(Peek(sql, i + 1)) || (c == '@' && Peek(sql, i + 1) == '@'))
            {
                var start = i++;
                while (i < n && (IsWordPart(sql[i]) || sql[i] == '@')) i++;
                tokens.Add(new SqlToken(SqlTokenKind.Parameter, sql[start..i]));
                continue;
            }

            if (c == '?')
            {
                tokens.Add(new SqlToken(SqlTokenKind.Parameter, "?"));
                i++;
                continue;
            }

            if (char.IsDigit(c) || (c == '.' && char.IsDigit(Peek(sql, i + 1))))
            {
                var start = i++;
                while (i < n && (char.IsLetterOrDigit(sql[i]) || sql[i] is '.' or '_')) i++;
                tokens.Add(new SqlToken(SqlTokenKind.Number, sql[start..i]));
                continue;
            }

            if (IsWordStart(c))
            {
                var start = i++;
                while (i < n && IsWordPart(sql[i])) i++;
                tokens.Add(new SqlToken(SqlTokenKind.Word, sql[start..i]));
                continue;
            }

            tokens.Add(new SqlToken(SqlTokenKind.Symbol, c.ToString()));
            i++;
        }

        return tokens;
    }

    private static char Peek(string s, int i) => i < s.Length ? s[i] : '\0';

    private static bool IsWordStart(char c) => char.IsLetter(c) || c == '_';

    private static bool IsWordPart(char c) => char.IsLetterOrDigit(c) || c is '_' or '$' or '#';

    private static int SkipToLineEnd(string s, int i)
    {
        while (i < s.Length && s[i] != '\n' && s[i] != '\r') i++;
        return i;
    }

    private static int SkipBlockComment(string s, int i, bool nested)
    {
        var depth = 0;
        while (i < s.Length)
        {
            if (s[i] == '/' && Peek(s, i + 1) == '*')
            {
                depth = nested || depth == 0 ? depth + 1 : depth;
                i += 2;
                continue;
            }
            if (s[i] == '*' && Peek(s, i + 1) == '/')
            {
                depth--;
                i += 2;
                if (depth == 0) return i;
                continue;
            }
            i++;
        }
        throw new SqlLexException("Unterminated block comment.");
    }

    private static int ReadQuoted(string s, int i, char quote, bool backslash, SqlTokenKind kind, List<SqlToken> tokens)
    {
        var sb = new StringBuilder();
        i++;
        while (i < s.Length)
        {
            var c = s[i];
            if (backslash && c == '\\')
            {
                if (i + 1 >= s.Length) break;
                sb.Append(s[i + 1]);
                i += 2;
                continue;
            }
            if (c == quote)
            {
                if (Peek(s, i + 1) == quote)
                {
                    sb.Append(quote);
                    i += 2;
                    continue;
                }
                tokens.Add(new SqlToken(kind, sb.ToString()));
                return i + 1;
            }
            sb.Append(c);
            i++;
        }
        throw new SqlLexException($"Unterminated {(kind == SqlTokenKind.String ? "string" : "quoted identifier")}.");
    }

    private static int ReadBracketIdentifier(string s, int i, List<SqlToken> tokens)
    {
        var sb = new StringBuilder();
        i++;
        while (i < s.Length)
        {
            if (s[i] == ']')
            {
                if (Peek(s, i + 1) == ']')
                {
                    sb.Append(']');
                    i += 2;
                    continue;
                }
                tokens.Add(new SqlToken(SqlTokenKind.QuotedIdent, sb.ToString()));
                return i + 1;
            }
            sb.Append(s[i]);
            i++;
        }
        throw new SqlLexException("Unterminated [identifier].");
    }

    private static bool TryReadDollarQuote(string s, ref int i, List<SqlToken> tokens)
    {
        // $$ or $tag$ where tag is an identifier without '$'; must not continue an identifier
        if (i > 0 && IsWordPart(s[i - 1])) return false;
        var j = i + 1;
        if (j < s.Length && IsWordStart(s[j]))
        {
            while (j < s.Length && (char.IsLetterOrDigit(s[j]) || s[j] == '_')) j++;
        }
        if (j >= s.Length || s[j] != '$') return false;
        var tag = s[i..(j + 1)];
        var end = s.IndexOf(tag, j + 1, StringComparison.Ordinal);
        if (end < 0) throw new SqlLexException("Unterminated dollar-quoted string.");
        tokens.Add(new SqlToken(SqlTokenKind.String, s[(j + 1)..end]));
        i = end + tag.Length;
        return true;
    }

    private static int ReadOracleQQuote(string s, int i, List<SqlToken> tokens)
    {
        if (i >= s.Length) throw new SqlLexException("Unterminated q-quoted string.");
        var open = s[i];
        var close = open switch { '[' => ']', '(' => ')', '{' => '}', '<' => '>', _ => open };
        var end = s.IndexOf(close + "'", i + 1, StringComparison.Ordinal);
        if (end < 0) throw new SqlLexException("Unterminated q-quoted string.");
        tokens.Add(new SqlToken(SqlTokenKind.String, s[(i + 1)..end]));
        return end + 2;
    }
}
