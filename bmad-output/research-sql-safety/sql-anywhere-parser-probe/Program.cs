using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using gudusoft.gsqlparser;
using gudusoft.gsqlparser.stmt;
using Microsoft.SqlServer.TransactSql.ScriptDom;

const string SqlServerTop = "SELECT TOP (2) id FROM dbo.tasks ORDER BY id";
const string AnywhereTop = "SELECT TOP 2 START AT 3 id FROM dbo.tasks ORDER BY id";
const string AnywhereFirst = "SELECT FIRST id FROM dbo.tasks ORDER BY id";

using var assembly = File.OpenRead(typeof(TGSqlParser).Assembly.Location);
using var pe = new PEReader(assembly);
var reader = pe.GetMetadataReader();
var vendor = reader.TypeDefinitions.Select(reader.GetTypeDefinition)
    .Single(type => reader.GetString(type.Name) == nameof(EDbVendor));
var enumNames = vendor.GetFields().Select(reader.GetFieldDefinition)
    .Select(field => reader.GetString(field.Name));
Require(enumNames.Contains(nameof(EDbVendor.dbvsqlanywhere)), "Gudu SQL Anywhere enum is present");

try
{
    _ = new TGSqlParser(EDbVendor.dbvsqlanywhere);
    throw new InvalidOperationException("A grammar is now available. Reopen backend selection.");
}
catch (NotSupportedException exception)
{
    Require(exception.Message.Contains("no parser grammar", StringComparison.Ordinal),
        "Gudu .NET confirms SQL Anywhere grammar is unavailable");
}

var control = ParseScriptDom(SqlServerTop);
Require(control.Errors == 0 && control.HasTop && control.Column == "id",
    "ScriptDOM parses its SQL Server TOP control");
Require(ParseScriptDom(AnywhereTop).Errors > 0, "ScriptDOM rejects SAP TOP START AT");
var first = ParseScriptDom(AnywhereFirst);
Require(first.Errors == 0 && !first.HasTop && first.Column == "FIRST" && first.Alias == "id",
    "ScriptDOM treats SAP FIRST as a column and id as its alias");

Require(ParseSybase("SELECT id FROM dbo.tasks WHERE id = ?").Status == 0,
    "Gudu Sybase accepts an ODBC marker control");
Require(ParseSybase("SELECT id FROM dbo.tasks WHERE id IN (SELECT id FROM dbo.groups)").Status == 0,
    "Gudu Sybase accepts a nested SELECT control");
Require(ParseSybase(AnywhereTop).Status != 0, "Gudu Sybase rejects SAP TOP START AT");
var sybaseFirst = ParseSybase(AnywhereFirst);
Require(sybaseFirst.Status == 0 && sybaseFirst.Column == "FIRST",
    "Gudu Sybase treats SAP FIRST as a column");

static (int Errors, bool HasTop, string? Column, string? Alias) ParseScriptDom(string sql)
{
    var parser = new TSql160Parser(initialQuotedIdentifiers: true);
    var script = (TSqlScript)parser.Parse(new StringReader(sql), out var errors);
    var query = script.Batches.SelectMany(batch => batch.Statements)
        .OfType<SelectStatement>().Select(statement => statement.QueryExpression)
        .OfType<QuerySpecification>().FirstOrDefault();
    var projection = query?.SelectElements.OfType<SelectScalarExpression>().FirstOrDefault();
    var column = (projection?.Expression as ColumnReferenceExpression)?.MultiPartIdentifier?
        .Identifiers.LastOrDefault()?.Value;
    return (errors.Count, query?.TopRowFilter is not null, column, projection?.ColumnName?.Value);
}

static (int Status, string? Column) ParseSybase(string sql)
{
    var parser = new TGSqlParser(EDbVendor.dbvsybase) { sqltext = sql };
    var status = parser.parse();
    var select = status == 0 && parser.sqlstatements.size() == 1
        ? parser.sqlstatements.get(0) as TSelectSqlStatement : null;
    return (status, select?.ResultColumnList?.getResultColumn(0)?.Expr?.ToString());
}

static void Require(bool condition, string description)
{
    if (!condition)
        throw new InvalidOperationException(description);

    Console.WriteLine($"PASS {description}");
}
