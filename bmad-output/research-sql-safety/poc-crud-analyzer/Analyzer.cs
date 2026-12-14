using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using Npgquery;

// =====================================================================================
enum Variant { Strict, RelaxLiterals, RelaxLiteralsAndPureFunctions }
enum Tv { True, False, Null, Unknown }
record Literal(string Kind, int Location, string Field);
record Binding(string Inventory, HashSet<int> Ordinals)
{
    public static Binding From(JsonElement e) => new(e.GetProperty("inventory").GetString()!,
        e.GetProperty("descriptors").EnumerateArray().Select(d => d.GetProperty("ordinal").GetInt32()).ToHashSet());
}

class Report
{
    public string Status = "complete"; public string? Error;
    public int StatementCount, NodeCount, MaxDepth;
    public List<string> RootTypes = new(), Ddl = new(), NonCrud = new(), ProhibitedEffects = new(), Functions = new(), CoverageGaps = new(), Unmapped = new();
    public List<Literal> InlineLiterals = new(); public List<int> SyntacticLimitAll = new();
    public HashSet<int> Placeholders = new();
    public string? WritePredicate; // absent | always_true | never_true | conditional | unresolved | null (not a write)
    public HashSet<string> Patterns = new();
    public HashSet<string> PatternsImplemented = new() { "PAT-BOOL-01", "PAT-STACK-01", "PAT-TIME-01", "PAT-DYNAMIC-01", "PAT-COMMENT-01" };
    public object Summary() => new { Status, Error, StatementCount, RootTypes, Ddl, NonCrud, ProhibitedEffects, InlineLiterals = InlineLiterals.Count, Placeholders, Functions, WritePredicate, CoverageGaps, Unmapped, Patterns, NodeCount, MaxDepth };
}

static class Analyzer
{
    const int MaxNodes = 200_000, MaxDepthBudget = 1_000;
    static readonly HashSet<string> Crud = new() { "SelectStmt", "InsertStmt", "UpdateStmt", "DeleteStmt" };
    static readonly HashSet<string> Writes = new() { "InsertStmt", "UpdateStmt", "DeleteStmt", "MergeStmt" };
    static readonly Regex DdlName = new("^(Create|Alter|Drop).*Stmt$|^(ViewStmt|IndexStmt|RenameStmt|DefineStmt|CompositeTypeStmt|RuleStmt|CommentStmt|SecLabelStmt|ReassignOwnedStmt|ImportForeignSchemaStmt|RefreshMatViewStmt)$");
    static readonly HashSet<string> NonCrudTypes = new() { "TruncateStmt", "TransactionStmt", "VariableSetStmt", "VariableShowStmt", "CopyStmt", "CallStmt", "DoStmt", "ExplainStmt", "LockStmt", "VacuumStmt", "GrantStmt", "GrantRoleStmt", "ExecuteStmt", "PrepareStmt", "DeallocateStmt", "ListenStmt", "NotifyStmt", "UnlistenStmt", "DiscardStmt", "CheckPointStmt", "ClusterStmt", "ReindexStmt", "LoadStmt", "DeclareCursorStmt", "FetchStmt", "ClosePortalStmt", "ConstraintsSetStmt" };
    // Expression / clause nodes this POC maps (structural or handled). Anything else => coverage gap.
    static readonly HashSet<string> Mapped = new() { "SelectStmt", "InsertStmt", "UpdateStmt", "DeleteStmt", "MergeStmt", "RawStmt", "ResTarget", "ColumnRef", "A_Star", "A_Const", "ParamRef", "A_Expr", "BoolExpr", "FuncCall", "TypeCast", "TypeName", "RangeVar", "JoinExpr", "SubLink", "CommonTableExpr", "WithClause", "SortBy", "NullTest", "BooleanTest", "CaseExpr", "CaseWhen", "CoalesceExpr", "MinMaxExpr", "RangeSubselect", "RangeFunction", "Alias", "String", "Integer", "Float", "Boolean", "BitString", "List", "A_Indirection", "A_Indices", "A_ArrayExpr", "RowExpr", "WindowDef", "SQLValueFunction", "CollateClause", "GroupingSet", "OnConflictClause", "InferClause", "IndexElem", "MultiAssignRef", "LockingClause", "IntoClause", "NamedArgExpr", "SetToDefault", "JsonFuncExpr", "JsonValueExpr", "JsonFormat", "JsonOutput", "JsonReturning", "JsonObjectConstructor", "JsonArrayConstructor", "JsonKeyValue", "JsonArgument", "JsonIsPredicate", "JsonObjectAgg", "JsonArrayAgg", "JsonAggConstructor", "RangeTableFunc", "RangeTableFuncCol", "MergeWhenClause", "XmlExpr", "XmlSerialize", "CTESearchClause", "CTECycleClause" };
    static readonly HashSet<string> Effects = new() { "pg_sleep", "pg_sleep_for", "pg_sleep_until" };

    public static int ParserVersion(Parser p) { var r = p.Parse("SELECT 1"); return r.ParseTree!.RootElement.GetProperty("version").GetInt32(); }

    public static Report Analyze(Parser parser, string sql)
    {
        var rep = new Report();
        ParseResult res;
        try { res = parser.Parse(sql); } catch (Exception ex) { rep.Status = "parse_rejected"; rep.Error = ex.GetType().Name; return rep; }
        if (!res.IsSuccess || res.ParseTree is null) { rep.Status = "parse_rejected"; rep.Error = res.Error; return rep; }
        using var doc = res.ParseTree;
        var bytes = Encoding.UTF8.GetBytes(sql);
        var root = res.ParseTree.RootElement;
        var stmts = root.TryGetProperty("stmts", out var s) ? s.EnumerateArray().ToList() : new();
        rep.StatementCount = stmts.Count;
        var stack = new Stack<(JsonElement El, int Depth, string Field, bool IsRoot)>();
        foreach (var st in stmts)
        {
            if (!st.TryGetProperty("stmt", out var node)) continue;
            var (type, body) = Unwrap(node);
            rep.RootTypes.Add(type);
            if (type is "UpdateStmt" or "DeleteStmt") rep.WritePredicate = ClassifyPredicate(body);
            if (type == "InsertStmt" && body.TryGetProperty("onConflictClause", out _)) rep.Unmapped.Add("InsertStmt.onConflictClause(upsert)");
            if (type == "MergeStmt") rep.Unmapped.Add("root MergeStmt");
            stack.Push((node, 0, "stmt", true));
        }
        if (rep.StatementCount > 1) rep.Patterns.Add("PAT-STACK-01");
        while (stack.Count > 0)
        {
            var (el, depth, field, isRoot) = stack.Pop();
            if (el.ValueKind == JsonValueKind.Array) { foreach (var x in el.EnumerateArray()) stack.Push((x, depth, field, false)); continue; }
            if (el.ValueKind != JsonValueKind.Object) continue;
            foreach (var p in el.EnumerateObject())
            {
                if (p.Name.Length > 0 && char.IsUpper(p.Name[0]) && p.Value.ValueKind == JsonValueKind.Object)
                {
                    int d = depth + 1; rep.NodeCount++; rep.MaxDepth = Math.Max(rep.MaxDepth, d);
                    if (rep.NodeCount > MaxNodes || d > MaxDepthBudget) { rep.Status = "budget_exceeded"; return rep; }
                    Visit(rep, p.Name, p.Value, field, isRoot, bytes);
                    foreach (var c in p.Value.EnumerateObject()) stack.Push((c.Value, d, c.Name, false));
                }
                else stack.Push((p.Value, depth, p.Name, false));
            }
        }
        if (rep.Ddl.Count > 0 && sql.Contains("/*")) rep.Patterns.Add("PAT-COMMENT-01"); // heuristic: comment inside a definition batch
        return rep;
    }

    static void Visit(Report rep, string type, JsonElement body, string field, bool isRoot, byte[] bytes)
    {
        if (!Mapped.Contains(type))
        {
            if (DdlName.IsMatch(type) || type == "CreateTableAsStmt") rep.Ddl.Add(type);
            else if (NonCrudTypes.Contains(type)) { rep.NonCrud.Add(type); if (type == "DoStmt") rep.Patterns.Add("PAT-DYNAMIC-01"); }
            else rep.CoverageGaps.Add(type);
            return;
        }
        switch (type)
        {
            case "A_Const":
                int loc = body.TryGetProperty("location", out var l) ? l.GetInt32() : -1;
                bool isNull = body.TryGetProperty("isnull", out var n) && n.GetBoolean();
                if (isNull && field == "limitCount" && loc >= 0 && loc + 3 <= bytes.Length && Encoding.ASCII.GetString(bytes, loc, 3).Equals("ALL", StringComparison.OrdinalIgnoreCase))
                { rep.SyntacticLimitAll.Add(loc); break; }
                string kind = isNull ? "null" : body.TryGetProperty("ival", out _) ? "integer" : body.TryGetProperty("fval", out _) ? "float" : body.TryGetProperty("sval", out _) ? "string" : body.TryGetProperty("boolval", out _) ? "boolean" : body.TryGetProperty("bsval", out _) ? "bitstring" : "unknown";
                rep.InlineLiterals.Add(new Literal(kind, loc, field)); break;
            case "ParamRef": rep.Placeholders.Add(body.TryGetProperty("number", out var num) ? num.GetInt32() : 0); break;
            case "FuncCall":
                var name = string.Join(".", body.GetProperty("funcname").EnumerateArray().Select(x => Unwrap(x).Body.GetProperty("sval").GetString()));
                rep.Functions.Add(name);
                if (Effects.Contains(name.Replace("pg_catalog.", ""))) rep.Patterns.Add("PAT-TIME-01");
                break;
            case "SelectStmt":
                if (body.TryGetProperty("intoClause", out _)) rep.Ddl.Add("SelectStmt.intoClause(SELECT INTO)");
                if (body.TryGetProperty("lockingClause", out _)) rep.ProhibitedEffects.Add("row_lock");
                if (body.TryGetProperty("whereClause", out var w)) PatBool(rep, w);
                break;
            case "UpdateStmt" or "DeleteStmt":
                if (body.TryGetProperty("whereClause", out var w2)) PatBool(rep, w2);
                break;
        }
        if (Writes.Contains(type) && !isRoot) rep.ProhibitedEffects.Add("nested_" + type);
    }

    static void PatBool(Report rep, JsonElement where)
    {
        if (Fold.Eval(where).Tv == Tv.True) { rep.Patterns.Add("PAT-BOOL-01"); return; }
        var (t, b) = Unwrap(where);
        if (t == "BoolExpr" && b.GetProperty("boolop").GetString() == "OR_EXPR" && b.GetProperty("args").EnumerateArray().Any(a => Fold.Eval(a).Tv == Tv.True))
            rep.Patterns.Add("PAT-BOOL-01");
    }

    static string ClassifyPredicate(JsonElement body)
    {
        if (!body.TryGetProperty("whereClause", out var w)) return "absent";
        var v = Fold.Eval(w).Tv;
        if (v == Tv.True) return "always_true";
        if (v is Tv.False or Tv.Null) return "never_true";
        var txt = w.GetRawText();
        return txt.Contains("\"ColumnRef\"") || txt.Contains("\"SubLink\"") ? "conditional" : "unresolved";
    }

    public static (string Type, JsonElement Body) Unwrap(JsonElement w) { var p = w.EnumerateObject().First(); return (p.Name, p.Value); }
}

// Constant folding with SQL three-valued logic. Unknown when any input is non-constant.
static class Fold
{
    public record V(Tv Tv, object? Val = null); // Tv set for booleans; Val holds double/string/bool for comparisons
    static readonly V Unk = new(Tv.Unknown), Nul = new(Tv.Null);
    public static V Eval(JsonElement wrapped)
    {
        var (t, b) = Analyzer.Unwrap(wrapped);
        switch (t)
        {
            case "A_Const":
                if (b.TryGetProperty("isnull", out var n) && n.GetBoolean()) return Nul;
                if (b.TryGetProperty("boolval", out var bv)) { bool x = bv.TryGetProperty("boolval", out var bb) && bb.GetBoolean(); return new(x ? Tv.True : Tv.False, x); }
                if (b.TryGetProperty("ival", out var iv)) return new(Tv.Unknown, iv.TryGetProperty("ival", out var ii) ? (double)ii.GetInt64() : 0d);
                if (b.TryGetProperty("fval", out var fv)) return new(Tv.Unknown, double.Parse(fv.GetProperty("fval").GetString()!, System.Globalization.CultureInfo.InvariantCulture));
                if (b.TryGetProperty("sval", out var sv)) return new(Tv.Unknown, sv.TryGetProperty("sval", out var ss) ? ss.GetString() : "");
                return Unk;
            case "TypeCast":
                var inner = Eval(b.GetProperty("arg"));
                var tn = b.GetProperty("typeName").GetProperty("names").EnumerateArray().Last().GetProperty("String").GetProperty("sval").GetString();
                if (tn is "bool" or "boolean" && inner.Val is string s)
                    return s.Trim().ToLowerInvariant() switch { "t" or "true" or "yes" or "y" or "on" or "1" => new(Tv.True, true), "f" or "false" or "no" or "n" or "off" or "0" => new(Tv.False, false), _ => Unk };
                return inner;
            case "BoolExpr":
                var args = b.GetProperty("args").EnumerateArray().Select(a => Eval(a).Tv).ToList();
                return b.GetProperty("boolop").GetString() switch
                {
                    "AND_EXPR" => args.Contains(Tv.False) ? B(false) : args.Contains(Tv.Unknown) ? Unk : args.Contains(Tv.Null) ? Nul : B(true),
                    "OR_EXPR" => args.Contains(Tv.True) ? B(true) : args.Contains(Tv.Unknown) ? Unk : args.Contains(Tv.Null) ? Nul : B(false),
                    "NOT_EXPR" => args[0] switch { Tv.True => B(false), Tv.False => B(true), Tv.Null => Nul, _ => Unk },
                    _ => Unk
                };
            case "NullTest":
                var a = Eval(b.GetProperty("arg"));
                if (a.Tv == Tv.Unknown && a.Val is null) return Unk;
                bool isNullV = a.Tv == Tv.Null;
                return B(b.GetProperty("nulltesttype").GetString() == "IS_NULL" ? isNullV : !isNullV);
            case "A_Expr" when (b.TryGetProperty("kind", out var k) ? k.GetString() : "AEXPR_OP") == "AEXPR_OP" && b.TryGetProperty("lexpr", out var le) && b.TryGetProperty("rexpr", out var re):
                var op = Analyzer.Unwrap(b.GetProperty("name").EnumerateArray().Last()).Body.GetProperty("sval").GetString();
                V l = Eval(le), r = Eval(re);
                if (l.Tv == Tv.Null || r.Tv == Tv.Null) return op is "=" or "<>" or "!=" or "<" or ">" or "<=" or ">=" ? Nul : Unk;
                if (l.Val is null || r.Val is null) return Unk;
                int? c = Cmp(l.Val, r.Val); if (c is null) return Unk;
                bool? res = op switch { "=" => c == 0, "<>" or "!=" => c != 0, "<" => c < 0, ">" => c > 0, "<=" => c <= 0, ">=" => c >= 0, _ => null };
                if (res is null) return Unk;
                if (l.Val is string && r.Val is string && op is not ("=" or "<>" or "!=")) return Unk; // collation-dependent ordering
                return B(res.Value);
            default: return Unk;
        }
    }
    static V B(bool x) => new(x ? Tv.True : Tv.False, x);
    static int? Cmp(object a, object b)
    {
        if (a is double x && b is double y) return x.CompareTo(y);
        if (a is string s && b is string t) return string.CompareOrdinal(s, t);
        if (a is bool p && b is bool q) return p.CompareTo(q);
        double d;
        if (a is double x2 && b is string t2 && double.TryParse(t2, System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture, out d)) return x2.CompareTo(d);
        if (a is string s2 && b is double y2 && double.TryParse(s2, System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture, out d)) return d.CompareTo(y2);
        return null;
    }
}

record Evaluation(string Decision, List<string> Reasons);
static class Evaluator
{
    public static readonly HashSet<string> RejectCodes = new() { "SQLS_DDL_DETECTED", "SQLS_NONCRUD_ACTION", "SQLS_EMPTY_BATCH", "SQLS_PROHIBITED_EFFECT", "SQLS_MULTISTATEMENT", "SQLS_UNBOUND_PARAMETER", "SQLS_INLINE_VALUE", "SQLS_UNRESTRICTED_WRITE" };
    static readonly HashSet<string> CrudRoots = new() { "SelectStmt", "InsertStmt", "UpdateStmt", "DeleteStmt" };
    // Variant C only: built-ins assumed side-effect free for this measurement (not a catalog fact).
    static readonly HashSet<string> PureFunctions = new() { "count", "sum", "min", "max", "avg", "coalesce", "lower", "upper", "trim", "btrim", "length", "concat", "concat_ws", "now", "to_char", "to_timestamp", "to_date", "date_trunc", "extract", "date_part", "round", "floor", "ceil", "abs", "jsonb_build_object", "json_build_object", "jsonb_agg", "json_agg", "jsonb_array_elements", "jsonb_array_elements_text", "jsonb_extract_path_text", "jsonb_object_agg", "array_agg", "string_agg", "row_number", "rank", "dense_rank", "nullif", "replace", "substring", "split_part", "position", "md5", "cast", "greatest", "least", "jsonb_set", "to_jsonb", "to_json", "array_length", "unnest", "jsonb_typeof", "left", "right", "regexp_replace", "timezone", "age", "lag", "lead", "first_value", "bool_or", "bool_and", "jsonb_each", "jsonb_each_text", "jsonb_strip_nulls", "generate_series", "make_interval", "jsonb_array_length", "jsonb_path_query", "pg_catalog.date_part", "pg_catalog.timezone", "pg_catalog.extract", "pg_catalog.overlay", "pg_catalog.substring", "pg_catalog.position", "pg_catalog.btrim" };

    public static Evaluation Evaluate(Report r, Binding? b, Variant v)
    {
        var reasons = new List<string>();
        if (r.Status != "complete") return new("indeterminate", new() { "SQLS_UNKNOWN_COVERAGE:" + r.Status });
        if (r.StatementCount == 0) reasons.Add("SQLS_EMPTY_BATCH");
        if (r.StatementCount > 1) reasons.Add("SQLS_MULTISTATEMENT");
        reasons.AddRange(r.Ddl.Distinct().Select(x => "SQLS_DDL_DETECTED:" + x));
        reasons.AddRange(r.NonCrud.Distinct().Select(x => "SQLS_NONCRUD_ACTION:" + x));
        reasons.AddRange(r.ProhibitedEffects.Distinct().Select(x => "SQLS_PROHIBITED_EFFECT:" + x));
        bool relax = v != Variant.Strict;
        if (r.InlineLiterals.Count > 0 && !relax) reasons.AddRange(r.InlineLiterals.Select(l => l.Kind).Distinct().Select(k => "SQLS_INLINE_VALUE:" + k));
        // binding
        if (b is { Inventory: "complete" })
        {
            var missing = r.Placeholders.Where(p => !b.Ordinals.Contains(p)).ToList();
            if (missing.Count > 0) reasons.Add("SQLS_UNBOUND_PARAMETER:$" + string.Join(",$", missing));
        }
        else if (r.Placeholders.Count > 0) reasons.Add("SQLS_BINDING_UNVERIFIED");
        // write predicate
        if (r.WritePredicate is "absent" or "always_true") reasons.Add("SQLS_UNRESTRICTED_WRITE:" + r.WritePredicate);
        else if (r.WritePredicate == "unresolved") reasons.Add("SQLS_UNKNOWN_COVERAGE:write_predicate_unresolved");
        // coverage / effects
        reasons.AddRange(r.CoverageGaps.Distinct().Select(g => "SQLS_UNKNOWN_COVERAGE:unmapped_node:" + g));
        reasons.AddRange(r.Unmapped.Distinct().Select(g => "SQLS_UNKNOWN_COVERAGE:unmapped_action:" + g));
        var fx = r.Functions.Distinct().Where(f => v != Variant.RelaxLiteralsAndPureFunctions || !PureFunctions.Contains(f.ToLowerInvariant())).ToList();
        if (fx.Count > 0) reasons.Add("SQLS_UNKNOWN_COVERAGE:function_effect_unresolved");
        if (r.RootTypes.Any(t => !CrudRoots.Contains(t)) && r.Ddl.Count + r.NonCrud.Count + r.Unmapped.Count == 0) reasons.Add("SQLS_UNKNOWN_COVERAGE:unmapped_root");
        if (r.Patterns.Count > 0) reasons.AddRange(r.Patterns.Select(p => "SQLS_PATTERN_MATCH:" + p)); // suspect: never changes the decision
        string decision = reasons.Any(x => RejectCodes.Contains(x.Split(':')[0])) ? "reject"
            : reasons.Any(x => x.StartsWith("SQLS_UNKNOWN_COVERAGE") || x.StartsWith("SQLS_BINDING_UNVERIFIED")) ? "indeterminate"
            : "allow_candidate";
        return new(decision, reasons);
    }
}

static class Lex
{
    // Byte index of the closing quote of a standard-conforming '...' literal starting at `start`, handling '' escapes.
    public static int? StringEnd(byte[] b, int start)
    {
        for (int i = start + 1; i < b.Length; i++)
            if (b[i] == '\'') { if (i + 1 < b.Length && b[i + 1] == '\'') { i++; continue; } return i; }
        return null;
    }
}
