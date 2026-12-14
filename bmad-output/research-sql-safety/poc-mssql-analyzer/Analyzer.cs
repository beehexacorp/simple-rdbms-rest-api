using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using Microsoft.SqlServer.TransactSql.ScriptDom;

enum LiteralMode { Strict, Relaxed, Off }
enum TV { True, False, Null, Var }

record Report
{
    public List<string> ParseErrors = new();
    public int Batches, StatementCount;
    public List<string> RootActions = new();
    public List<string> NestedStatements = new();
    public List<string> Ddl = new(), NonCrud = new(), Effects = new(), Unknown = new(), Patterns = new();
    public List<string> UnrestrictedWrites = new();
    public List<string> StrictLiterals = new(), RelaxedLiterals = new();
    public HashSet<string> Placeholders = new(StringComparer.OrdinalIgnoreCase);
    public HashSet<string> FragmentTypes = new();
    public object Summary() => new
    {
        parseErrors = ParseErrors, batches = Batches, statementCount = StatementCount, rootActions = RootActions, nestedStatements = NestedStatements,
        ddl = Ddl, nonCrud = NonCrud, effects = Effects, unknown = Unknown, patterns = Patterns, unrestrictedWrites = UnrestrictedWrites,
        inlineLiterals_strictPositions = StrictLiterals, inlineLiterals_relaxablePositions = RelaxedLiterals, placeholders = Placeholders
    };
}

static class Analyzer
{
    public static Report Analyze(TSqlParser parser, string sql)
    {
        var r = new Report();
        var frag = parser.Parse(new StringReader(sql), out var errors);
        if (errors.Count > 0) { r.ParseErrors.AddRange(errors.Select(e => $"{e.Line}:{e.Column} {e.Message}")); return r; }
        var script = (TSqlScript)frag;
        r.Batches = script.Batches.Count;
        foreach (var b in script.Batches)
            foreach (var st in b.Statements)
            {
                r.StatementCount++;
                var name = st.GetType().Name;
                r.RootActions.Add(name);
                switch (st)
                {
                    case SelectStatement or InsertStatement or UpdateStatement or DeleteStatement: break;
                    default:
                        if (Regex.IsMatch(name, "^(Create|Alter|Drop)")) r.Ddl.Add(name); else r.NonCrud.Add(name);
                        break;
                }
                st.Accept(new Visitor(r, st));
            }
        return r;
    }

    static readonly HashSet<string> SafeBuiltins = new(StringComparer.OrdinalIgnoreCase)
    {
        "GETDATE","GETUTCDATE","SYSDATETIME","SYSUTCDATETIME","SYSDATETIMEOFFSET","CURRENT_TIMESTAMP","LTRIM","RTRIM","TRIM","REPLACE","UPPER","LOWER","LEN","DATALENGTH","SUBSTRING","LEFT","RIGHT",
        "CHARINDEX","PATINDEX","CONCAT","CONCAT_WS","STUFF","REVERSE","REPLICATE","SPACE","FORMAT","STR","STRING_AGG","STRING_SPLIT","ISNULL","COALESCE","NULLIF","ABS","ROUND","CEILING","FLOOR","POWER","SQRT","SIGN",
        "COUNT","COUNT_BIG","SUM","MIN","MAX","AVG","ROW_NUMBER","RANK","DENSE_RANK","NTILE","LAG","LEAD","FIRST_VALUE","LAST_VALUE","DATEADD","DATEDIFF","DATEDIFF_BIG","DATEPART","DATENAME","YEAR","MONTH","DAY",
        "EOMONTH","DATEFROMPARTS","ISNUMERIC","ISDATE","NEWID","CHECKSUM","HASHBYTES","JSON_VALUE","JSON_QUERY","ISJSON","SCOPE_IDENTITY","IDENT_CURRENT","OBJECT_ID","QUOTENAME","CHAR","NCHAR","ASCII","UNICODE","SOUNDEX","EXISTS"
    };

    sealed class Visitor : TSqlFragmentVisitor
    {
        readonly Report r; readonly TSqlStatement rootStmt;
        readonly Stack<bool> relaxed = new(); int dataType;
        public Visitor(Report r, TSqlStatement root) { this.r = r; rootStmt = root; relaxed.Push(false); }
        static string Loc(TSqlFragment f) => $"{f.StartLine}:{f.StartColumn}";
        void Ctx(bool rel, TSqlFragment n, Action b) { relaxed.Push(rel); b(); relaxed.Pop(); }

        public override void Visit(TSqlFragment node)
        {
            r.FragmentTypes.Add(node.GetType().Name);
            if (node is TSqlStatement s && !ReferenceEquals(s, rootStmt))
            {
                var name = s.GetType().Name;
                r.NestedStatements.Add(name);
                if (Regex.IsMatch(name, "^(Create|Alter|Drop)")) r.Ddl.Add("nested:" + name);
                else if (s is not (SelectStatement or InsertStatement or UpdateStatement or DeleteStatement)) r.NonCrud.Add("nested:" + name);
                else r.Effects.Add("nested_statement:" + name);
            }
        }
        // definition / write effects in non-DDL roots
        public override void Visit(SelectStatement n) { if (n.Into != null) r.Ddl.Add($"SELECT INTO {n.Into.BaseIdentifier.Value} @{Loc(n)}"); }
        public override void Visit(OutputIntoClause n) => r.Effects.Add($"nested_write:OUTPUT INTO @{Loc(n)}");
        public override void Visit(ExecuteSpecification n) => r.NonCrud.Add($"EXECUTE @{Loc(n)}");
        public override void Visit(TableHint n) => r.Effects.Add($"table_hint:{n.HintKind} @{Loc(n)}");
        public override void Visit(OpenRowsetTableReference n) => r.Effects.Add($"external_io:OPENROWSET @{Loc(n)}");
        public override void Visit(BulkOpenRowset n) => r.Effects.Add($"external_io:OPENROWSET(BULK) @{Loc(n)}");
        public override void Visit(OpenQueryTableReference n) => r.Effects.Add($"external_io:OPENQUERY @{Loc(n)}");
        public override void Visit(AdHocTableReference n) => r.Effects.Add($"external_io:OPENDATASOURCE @{Loc(n)}");
        public override void Visit(SchemaObjectName n) { if (n.ServerIdentifier != null) r.Effects.Add($"external_io:linked_server {n.ServerIdentifier.Value} @{Loc(n)}"); }
        public override void Visit(SchemaObjectFunctionTableReference n) => r.Unknown.Add($"table_valued_function:{string.Join('.', n.SchemaObject.Identifiers.Select(i => i.Value))} @{Loc(n)}");
        public override void Visit(FunctionCall n)
        {
            if (n.CallTarget != null || !SafeBuiltins.Contains(n.FunctionName.Value)) r.Unknown.Add($"function_effect_unknown:{n.FunctionName.Value} @{Loc(n)}");
        }
        public override void Visit(VariableReference n) => r.Placeholders.Add(n.Name.TrimStart('@'));
        public override void Visit(WhereClause n) { if (n.Cursor != null) r.Unknown.Add($"where_current_of @{Loc(n)}"); }

        public override void Visit(Literal n)
        {
            if (dataType > 0 || n is NullLiteral or DefaultLiteral or MaxLiteral or IdentifierLiteral) return;
            var tag = $"{n.LiteralType}@{Loc(n)}";
            if (relaxed.Peek()) r.RelaxedLiterals.Add(tag); else r.StrictLiterals.Add(tag);
        }
        // literal position contexts
        public override void ExplicitVisit(SqlDataTypeReference n) { dataType++; base.ExplicitVisit(n); dataType--; }
        public override void ExplicitVisit(TopRowFilter n) => Ctx(true, n, () => base.ExplicitVisit(n));
        public override void ExplicitVisit(OffsetClause n) => Ctx(true, n, () => base.ExplicitVisit(n));
        public override void ExplicitVisit(FunctionCall n) => Ctx(true, n, () => base.ExplicitVisit(n));
        public override void ExplicitVisit(ConvertCall n) => Ctx(true, n, () => base.ExplicitVisit(n));
        public override void ExplicitVisit(SelectScalarExpression n) => Ctx(true, n, () => base.ExplicitVisit(n));
        public override void ExplicitVisit(QuerySpecification n) => Ctx(false, n, () => base.ExplicitVisit(n));
        public override void ExplicitVisit(WhereClause n) => Ctx(false, n, () => base.ExplicitVisit(n));
        public override void ExplicitVisit(BooleanComparisonExpression n) => Ctx(false, n, () => base.ExplicitVisit(n));
        public override void ExplicitVisit(ValuesInsertSource n) => Ctx(false, n, () => base.ExplicitVisit(n));
        public override void ExplicitVisit(AssignmentSetClause n) => Ctx(false, n, () => base.ExplicitVisit(n));

        // write predicates
        public override void Visit(UpdateSpecification n) => CheckWrite("UPDATE", n.WhereClause, n);
        public override void Visit(DeleteSpecification n) => CheckWrite("DELETE", n.WhereClause, n);
        void CheckWrite(string kind, WhereClause? w, TSqlFragment n)
        {
            if (w == null) { r.UnrestrictedWrites.Add($"{kind} without WHERE @{Loc(n)}"); return; }
            if (w.SearchCondition == null) return;
            if (Fold.Bool(w.SearchCondition) == TV.True) r.UnrestrictedWrites.Add($"{kind} WHERE folds to TRUE @{Loc(w)}");
        }
        public override void Visit(QuerySpecification n)
        {
            if (n.WhereClause?.SearchCondition is { } sc && Fold.ContainsTrueDisjunct(sc)) r.Patterns.Add($"PAT-BOOL tautology in SELECT WHERE @{Loc(sc)}");
        }
        public override void Visit(BinaryQueryExpression n) { if (n.BinaryQueryExpressionType == BinaryQueryExpressionType.Union) { /* recorded via FragmentTypes; not a reject */ } }
    }
}

static class Fold
{
    // 3-valued constant folding; Var = depends on row/parameter data
    public static TV Bool(BooleanExpression e) => e switch
    {
        BooleanParenthesisExpression p => Bool(p.Expression),
        BooleanNotExpression nt => Bool(nt.Expression) switch { TV.True => TV.False, TV.False => TV.True, var x => x },
        BooleanBinaryExpression b when b.BinaryExpressionType == BooleanBinaryExpressionType.And => And(Bool(b.FirstExpression), Bool(b.SecondExpression)),
        BooleanBinaryExpression b => Or(Bool(b.FirstExpression), Bool(b.SecondExpression)),
        BooleanIsNullExpression n => Scalar(n.Expression, out var v) ? ((v == null) ^ n.IsNot ? TV.True : TV.False) : TV.Var,
        BooleanComparisonExpression c => Cmp(c),
        _ => TV.Var,
    };
    static TV And(TV a, TV b) => a == TV.False || b == TV.False ? TV.False : a == TV.True && b == TV.True ? TV.True : a == TV.Var || b == TV.Var ? TV.Var : TV.Null;
    static TV Or(TV a, TV b) => a == TV.True || b == TV.True ? TV.True : a == TV.False && b == TV.False ? TV.False : a == TV.Var || b == TV.Var ? TV.Var : TV.Null;
    static TV Cmp(BooleanComparisonExpression c)
    {
        if (!Scalar(c.FirstExpression, out var a) || !Scalar(c.SecondExpression, out var b)) return TV.Var;
        if (a == null || b == null) return TV.Null;
        int cmp = decimal.TryParse(a, out var da) && decimal.TryParse(b, out var db) ? da.CompareTo(db) : string.Compare(a, b, StringComparison.OrdinalIgnoreCase);
        bool res = c.ComparisonType switch
        {
            BooleanComparisonType.Equals => cmp == 0, BooleanComparisonType.NotEqualToBrackets or BooleanComparisonType.NotEqualToExclamation => cmp != 0,
            BooleanComparisonType.GreaterThan => cmp > 0, BooleanComparisonType.LessThan => cmp < 0,
            BooleanComparisonType.GreaterThanOrEqualTo => cmp >= 0, BooleanComparisonType.LessThanOrEqualTo => cmp <= 0, _ => false
        };
        return c.ComparisonType is BooleanComparisonType.Equals or BooleanComparisonType.NotEqualToBrackets or BooleanComparisonType.NotEqualToExclamation
            or BooleanComparisonType.GreaterThan or BooleanComparisonType.LessThan or BooleanComparisonType.GreaterThanOrEqualTo or BooleanComparisonType.LessThanOrEqualTo
            ? (res ? TV.True : TV.False) : TV.Var;
    }
    static bool Scalar(ScalarExpression e, out string? v)
    {
        v = null;
        switch (e)
        {
            case NullLiteral: return true;
            case Literal l when l is IntegerLiteral or NumericLiteral or RealLiteral or MoneyLiteral or StringLiteral: v = l.Value; return true;
            case ParenthesisExpression p: return Scalar(p.Expression, out v);
            case UnaryExpression u when u.UnaryExpressionType == UnaryExpressionType.Negative && Scalar(u.Expression, out var inner) && inner != null: v = "-" + inner; return true;
            default: return false;
        }
    }
    public static bool ContainsTrueDisjunct(BooleanExpression e) => Bool(e) == TV.True || e switch
    {
        BooleanBinaryExpression b => (b.BinaryExpressionType == BooleanBinaryExpressionType.Or && (Bool(b.FirstExpression) == TV.True || Bool(b.SecondExpression) == TV.True))
            || ContainsTrueDisjunct(b.FirstExpression) || ContainsTrueDisjunct(b.SecondExpression),
        BooleanParenthesisExpression p => ContainsTrueDisjunct(p.Expression),
        _ => false
    };
}

record Evaluation(string Decision, List<string> Reasons, string Binding);

static class Evaluator
{
    public static readonly HashSet<string> RejectCodes = new() { "SQLS_DDL_DETECTED", "SQLS_NONCRUD_ACTION", "SQLS_EMPTY_BATCH", "SQLS_PROHIBITED_EFFECT", "SQLS_MULTISTATEMENT", "SQLS_UNBOUND_PARAMETER", "SQLS_INLINE_VALUE", "SQLS_UNRESTRICTED_WRITE" };
    // Pure: decision order reject > indeterminate > allow_candidate; all reasons kept. binding = names supplied by case evidence (null = none).
    public static Evaluation Evaluate(Report r, HashSet<string>? binding, LiteralMode mode)
    {
        var reasons = new List<string>();
        void Add(string c) { if (!reasons.Contains(c)) reasons.Add(c); }
        if (r.ParseErrors.Count > 0) return new("indeterminate", new() { "SQLS_UNKNOWN_COVERAGE" }, "unknown");
        if (r.StatementCount == 0) Add("SQLS_EMPTY_BATCH");
        if (r.StatementCount > 1 || r.Batches > 1) Add("SQLS_MULTISTATEMENT");
        if (r.Ddl.Count > 0) Add("SQLS_DDL_DETECTED");
        if (r.NonCrud.Count > 0) Add("SQLS_NONCRUD_ACTION");
        if (r.Effects.Count > 0) Add("SQLS_PROHIBITED_EFFECT");
        if (r.UnrestrictedWrites.Count > 0) Add("SQLS_UNRESTRICTED_WRITE");
        bool inline = mode switch { LiteralMode.Strict => r.StrictLiterals.Count + r.RelaxedLiterals.Count > 0, LiteralMode.Relaxed => r.StrictLiterals.Count > 0, _ => false };
        if (inline) Add("SQLS_INLINE_VALUE");
        string bind;
        if (r.Placeholders.Count == 0) bind = "no_runtime_slots";
        else if (binding == null) { bind = "unverified"; Add("SQLS_BINDING_UNVERIFIED"); }
        else if (r.Placeholders.Any(p => !binding.Contains(p))) { bind = "unbound"; Add("SQLS_UNBOUND_PARAMETER"); }
        else bind = "verified";
        if (r.Unknown.Count > 0) Add("SQLS_UNKNOWN_COVERAGE");
        if (r.Patterns.Count > 0) Add("SQLS_PATTERN_MATCH");
        var decision = reasons.Any(RejectCodes.Contains) ? "reject"
            : reasons.Contains("SQLS_BINDING_UNVERIFIED") || reasons.Contains("SQLS_UNKNOWN_COVERAGE") ? "indeterminate" : "allow_candidate";
        return new(decision, reasons, bind);
    }
}

static class Fingerprint
{
    sealed class Strip : TSqlFragmentVisitor
    {
        public override void Visit(Literal n) { if (n is IntegerLiteral or NumericLiteral or RealLiteral or MoneyLiteral or StringLiteral or BinaryLiteral) { n.Value = "?"; if (n is StringLiteral s) s.IsNational = false; } }
        public override void Visit(Identifier n) { n.QuoteType = QuoteType.NotQuoted; n.Value = n.Value.ToLowerInvariant(); }
    }
    static readonly ThreadLocal<Sql160ScriptGenerator> Gen = new(() => new Sql160ScriptGenerator(new SqlScriptGeneratorOptions { KeywordCasing = KeywordCasing.Uppercase }));
    public static string? Normalized(TSqlParser p, string sql)
    {
        var f = p.Parse(new StringReader(sql), out var errs);
        if (errs.Count > 0) return null;
        f.Accept(new Strip());
        Gen.Value!.GenerateScript(f, out var s);
        return s;
    }
    public static string? Compute(TSqlParser p, string sql)
    {
        var s = Normalized(p, sql);
        return s == null ? null : Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(s)))[..16];
    }
}
