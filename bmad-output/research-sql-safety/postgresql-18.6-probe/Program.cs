using System.Text.Json;
using Npgsql;
using NpgsqlTypes;
using Npgquery;

var builder = new NpgsqlConnectionStringBuilder
{
    Host = args[0],
    Database = "postgres",
    Username = Environment.UserName,
    Pooling = false,
    Timeout = 3,
    CommandTimeout = 3
};
await using var db = new NpgsqlConnection(builder.ConnectionString);
await db.OpenAsync();
await using (var setup = new NpgsqlCommand("SET default_transaction_read_only=on", db))
    await setup.ExecuteNonQueryAsync();
var completed = 0;

void Check(bool condition, string label)
{
    if (!condition) throw new InvalidOperationException(label);
    Console.WriteLine("PASS " + label);
    completed++;
}

async Task<object?> Scalar(string sql, NpgsqlParameter? parameter = null)
{
    await using var command = new NpgsqlCommand(sql, db);
    if (parameter is not null) command.Parameters.Add(parameter);
    return await command.ExecuteScalarAsync();
}

int Count(JsonElement node, string kind)
{
    if (node.ValueKind == JsonValueKind.Object)
        return node.EnumerateObject().Sum(property =>
            (property.Name == kind ? 1 : 0) + Count(property.Value, kind));
    if (node.ValueKind == JsonValueKind.Array)
        return node.EnumerateArray().Sum(item => Count(item, kind));
    return 0;
}

JsonElement Parse(string sql) => Parser.QuickParse(sql).ParseTree!.RootElement.Clone();
Check(Equals(await Scalar("SHOW server_version_num"), "180006"), "server version 18.6");
Check(Equals(await Scalar("SHOW transaction_read_only"), "on"), "session read only");
Check(Equals(await Scalar("SHOW standard_conforming_strings"), "on"), "standard_conforming_strings on");
Check(Equals(await Scalar("SHOW server_encoding"), "UTF8"), "server encoding UTF8");
Check(Equals(await Scalar("SHOW client_encoding"), "UTF8"), "client encoding UTF8");
Check(Equals(await Scalar("SHOW backslash_quote"), "safe_encoding"), "backslash_quote safe_encoding");
const string positional = "SELECT $1::text";
const string named = "SELECT @value::text";
Check(Parse(positional).GetProperty("version").GetInt32() == 180006, "parser version 18.6");
Check(Count(Parse(positional), "ParamRef") == 1, "positional parameter recognized");
var namedParse = Parser.QuickParse(named);
Check(!namedParse.IsSuccess || Count(namedParse.ParseTree!.RootElement, "ParamRef") == 0,
    "native parser does not recognize Npgsql named bind marker");
const string value = "Café O'Neil";
Check(Equals(await Scalar(positional, new NpgsqlParameter { NpgsqlDbType = NpgsqlDbType.Text, Value = value }),
    value), "positional binding preserves benign Unicode and apostrophe");
Check(Equals(await Scalar(named, new NpgsqlParameter("value", NpgsqlDbType.Text) { Value = value }),
    value), "Npgsql named binding preserves same value");
const string missing = "SELECT id FROM sql_safety_research_absent_relation";
Check(Parser.QuickParse(missing).IsSuccess, "raw syntax accepted for unresolved relation");
try
{
    await Scalar(missing);
    throw new InvalidOperationException("expected missing relation error");
}
catch (PostgresException ex) when (ex.SqlState == "42P01")
{
    Check(true, "server resolves catalog and returns 42P01");
}
const string pagination = "SELECT count(*) FROM (SELECT id FROM (VALUES (1), (2), (3)) AS v(id) ORDER BY id LIMIT $1) AS page";
var paginationTree = Parse(pagination);
Check(Count(paginationTree, "limitCount") == 1 && Count(paginationTree, "ParamRef") == 1,
    "pagination AST records limit and parameter");
Check(Equals(await Scalar(pagination, new NpgsqlParameter { NpgsqlDbType = NpgsqlDbType.Integer, Value = 1 }), 1L),
    "bound LIMIT 1 returns one fixture row");
Check(Equals(await Scalar(pagination, new NpgsqlParameter { NpgsqlDbType = NpgsqlDbType.Integer, Value = DBNull.Value }), 3L),
    "bound LIMIT NULL returns all three fixture rows");
const string planQuery = "EXPLAIN (FORMAT JSON) SELECT id FROM (VALUES (1), (2), (3)) AS v(id) ORDER BY id LIMIT $1";
var planJson = await Scalar(planQuery, new NpgsqlParameter { NpgsqlDbType = NpgsqlDbType.Integer, Value = 1 });
using var planDocument = JsonDocument.Parse((string)planJson!);
var plan = planDocument.RootElement;
Check(plan[0].GetProperty("Plan").GetProperty("Plan Rows").GetInt32() == 1, "estimated output rows recorded");
Check(Count(plan, "Actual Rows") == 0, "estimated plan has no actual row counters");
Console.WriteLine($"{completed} checks passed");
