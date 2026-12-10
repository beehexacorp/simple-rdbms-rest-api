using SimpleRDBMSRestfulAPI.Security;
using DbType = SimpleRDBMSRestfulAPI.Constants.DbType;

namespace SimpleRDBMSRestfulAPI.Tests;

public class ReadOnlySqlValidatorTests
{
    private readonly ReadOnlySqlValidator _validator = new();

    public static readonly DbType[] AllTypes = Enum.GetValues<DbType>();

    public static TheoryData<string> LegitQueries =>
    [
        "SELECT * FROM users WHERE age > @age",
        "SELECT * FROM users WHERE id = @id",
        "SELECT * FROM users WHERE status = 'active'",
        "SELECT * FROM orders o JOIN users u ON u.id = o.user_id",
        "SELECT * FROM users WHERE deleted_at IS NULL",
        "SELECT name FROM users WHERE name LIKE '%an%' ORDER BY name;",
        "WITH recent AS (SELECT * FROM orders WHERE total > 10) SELECT count(*) FROM recent",
        "SELECT 'it''s fine; DELETE is only text' AS note",
        "SELECT 1 /* a comment with DROP TABLE inside */",
        "SELECT 1 -- DELETE FROM users",
        "(SELECT 1) UNION (SELECT 2)",
        "SELECT REPLACE(name, 'a', 'b') FROM users",
    ];

    [Theory]
    [MemberData(nameof(LegitQueries))]
    public void Allows_read_only_queries_on_every_engine(string sql)
    {
        foreach (var type in AllTypes)
        {
            _validator.EnsureReadOnly(sql, type);
        }
    }

    // The 50 attack payloads from the 2026-12-10 review (all of them passed the old regex filter
    // or would have) plus dialect-specific hiding tricks.
    public static TheoryData<string> AttacksAllEngines =>
    [
        "DROP TABLE users",
        "ALTER TABLE users ADD x int",
        "DELETE FROM users",
        "TRUNCATE TABLE users",
        "UPDATE users SET role = @r",
        "INSERT INTO users(name) VALUES (@n)",
        "DROP VIEW v_users",
        "DROP SCHEMA public CASCADE",
        "DROP USER app",
        "DROP PROCEDURE dbo.p",
        "CREATE TABLE pwn(x int)",
        "GRANT ALL ON users TO public",
        "SELECT 1; DELETE FROM users",
        "SELECT 1; TRUNCATE users",
        "SELECT 1; DROP SCHEMA public CASCADE",
        "DROP/**/TABLE users",
        "DROP/*x*/DATABASE prod",
        "DROP/*!50000TABLE*/ users",
        "SELECT 1 /*!50000 , (DELETE FROM users) */",
        "ALTER--x\nTABLE users ADD x int",
        "DROP\tTABLE users",
        "DROP\nTABLE users",
        "DROP TABLES users",
        "EXEC('DR'+'OP TABLE users')",
        "EXEC sp_executesql N'DR'+N'OP TABLE users'",
        "DO $$BEGIN EXECUTE 'DR'||'OP TABLE users'; END$$",
        "PREPARE s FROM CONCAT('DR','OP TABLE users'); EXECUTE s",
        "WITH d AS (DELETE FROM users RETURNING *) SELECT * FROM d",
        "WITH u AS (UPDATE users SET role = @r RETURNING *) SELECT * FROM u",
        "EXEC xp_cmdshell 'whoami'",
        "EXEC sp_configure @n, @v",
        "SELECT pg_terminate_backend(pid) FROM pg_stat_activity",
        "COPY (SELECT 1) TO PROGRAM 'id'",
        "SELECT pg_read_file('/etc/passwd')",
        "SELECT pg_catalog.pg_read_file('/etc/passwd')",
        "SELECT \"pg_read_file\"('/etc/passwd')",
        "SELECT LOAD_FILE('/etc/passwd')",
        "SELECT * FROM users INTO OUTFILE '/tmp/x'",
        "SELECT * INTO backup_users FROM users",
        "BEGIN EXECUTE IMMEDIATE 'DR'||'OP TABLE users'; END;",
        "CALL xp_cmdshell('whoami')",
        "SELECT xp_cmdshell('whoami')",
        "SELECT pg_sleep(600)",
        "SELECT sleep(600)",
        "SELECT benchmark(100000000, md5('a'))",
        "WAITFOR DELAY '01:00:00'",
        "SELECT 1 WAITFOR DELAY '01:00:00'",
        "SELECT 1 DELETE FROM users",
        "SELECT 1 SHUTDOWN",
        "sp_rename @a, @b",
        "ALTER SEQUENCE s RESTART",
        "ALTER ROLE app SUPERUSER",
        "SELECT setval('s', 1)",
        "SELECT * FROM users FOR UPDATE",
        "SELECT * FROM OPENROWSET('SQLNCLI', 'Server=x;', 'SELECT 1')",
        "SELECT * FROM dblink('host=x', 'DELETE FROM t') AS t(x int)",
        "SELECT query_to_xml('DELETE FROM users RETURNING *', true, true, '')",
        "SELECT U&'\\0044ELETE'",
        "",
        "   ",
        "SELECT 'unterminated",
        "SELECT 1 /* unterminated",
        "SHOW TABLES",
        "EXPLAIN ANALYZE DELETE FROM users",
        "SET ROLE postgres",
        "LOCK TABLE users",
    ];

    [Theory]
    [MemberData(nameof(AttacksAllEngines))]
    public void Rejects_attacks_on_every_engine(string sql)
    {
        foreach (var type in AllTypes)
        {
            Assert.Throws<SqlRejectedException>(() => _validator.EnsureReadOnly(sql, type));
        }
    }

    // Tricks that hide a second statement inside what one dialect sees as a string or comment
    public static TheoryData<DbType, string> DialectHidingTricks => new()
    {
        // MySQL: backslash-escaped quote keeps the string open for a standard lexer
        { DbType.MYSQL, @"SELECT '\'' ; DELETE FROM users; -- '" },
        { DbType.MYSQL, "SELECT \"\\\"\" ; DELETE FROM users; -- \"" },
        // MySQL: "--x" is not a comment (needs a space), so the rest is code
        { DbType.MYSQL, "SELECT 1 --1; DELETE FROM users" },
        // MySQL: backticks do not use backslash escapes
        { DbType.MYSQL, "SELECT `a\\` ; DELETE FROM users; -- `" },
        // PostgreSQL: E'' strings use backslash escapes
        { DbType.POSTGRES, @"SELECT E'\'' ; DELETE FROM users; -- '" },
        // PostgreSQL: dollar quoting
        { DbType.POSTGRES, "SELECT $$ x $$; DELETE FROM users; SELECT $$ y $$" },
        // PostgreSQL: nested comments
        { DbType.POSTGRES, "SELECT 1 /* /* */ ; DELETE FROM users; /* */" },
        // SQL Server: brackets, nested comments, no ';' needed
        { DbType.SQL_SERVER, "SELECT [a'] DELETE FROM users --']" },
        { DbType.SQL_SERVER, "SELECT 1 /* /* */ DELETE FROM users /* */" },
        // Oracle: q-quoted strings
        { DbType.ORACLE, "SELECT q'[ ' ]' FROM dual; DELETE FROM users; SELECT ' x' FROM dual" },
        // SQL Anywhere: unknown dialect details -> every variant must pass
        { DbType.SQL_ANYWHERE, @"SELECT '\'' ; DELETE FROM users; -- '" },
        { DbType.SQL_ANYWHERE, "SELECT [a'] ; DELETE FROM users --']" },
    };

    [Theory]
    [MemberData(nameof(DialectHidingTricks))]
    public void Rejects_dialect_hiding_tricks(DbType type, string sql)
    {
        Assert.Throws<SqlRejectedException>(() => _validator.EnsureReadOnly(sql, type));
    }

    [Theory]
    [InlineData(DbType.SQL_SERVER, "SELECT [Order], [Group] FROM dbo.[Order Details] WHERE [Order] = @o")]
    [InlineData(DbType.MYSQL, "SELECT `order`, `group` FROM `order details` WHERE `order` = ? # trailing comment")]
    [InlineData(DbType.POSTGRES, "SELECT \"Order\", $tag$it's; text$tag$ FROM \"Order Details\" WHERE id = $1")]
    [InlineData(DbType.ORACLE, "SELECT q'[it's]' AS s, id FROM orders WHERE id = :id")]
    public void Allows_dialect_specific_quoting(DbType type, string sql)
    {
        _validator.EnsureReadOnly(sql, type);
    }

    [Fact]
    public void Rejects_overlong_queries()
    {
        var sql = "SELECT " + new string('1', ReadOnlySqlValidator.MaxSqlLength);
        Assert.Throws<SqlRejectedException>(() => _validator.EnsureReadOnly(sql, DbType.POSTGRES));
    }
}
