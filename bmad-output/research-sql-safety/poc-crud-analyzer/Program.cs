// Offline POC: PostgreSQL 18.6 (libpg_query via Npgquery 1.2.0) analyzer + CrudStrict evaluator + fingerprint allowlist.
// No database connection. Usage: dotnet run -c Release -- <simple-rdbms-rest-api root> <ideation corpus root> <results dir>
using System.Diagnostics;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using Npgquery;

var repo = args.ElementAtOrDefault(0) ?? "/config/feats/sql-safety/simple-rdbms-rest-api";
var corpusRoot = args.ElementAtOrDefault(1) ?? "/config/feats/sql-safety/simple-rdbms-rest-api/bmad-output/corpus";
var outDir = args.ElementAtOrDefault(2) ?? "results";
Directory.CreateDirectory(outDir);
var jsonOpts = new JsonSerializerOptions { WriteIndented = true };
void Save(string name, object o) => File.WriteAllText(Path.Combine(outDir, name), JsonSerializer.Serialize(o, jsonOpts));
var parser = new Parser();
if (args.ElementAtOrDefault(3) is "--parallel-load")
{
    var secs = int.Parse(args.ElementAtOrDefault(4) ?? "30");
    var set = File.ReadLines(Path.Combine(corpusRoot, "postgresql/manifest.jsonl")).Select(l => JsonDocument.Parse(l).RootElement).Where(r => r.GetProperty("sourceFormat").GetString() == "server_sql")
        .Select(r => Encoding.UTF8.GetString(File.ReadAllBytes(Path.Combine(corpusRoot, "postgresql", r.GetProperty("file").GetString()!)), r.GetProperty("startByte").GetInt32(), r.GetProperty("lengthBytes").GetInt32())).ToArray();
    var tlp = new ThreadLocal<Parser>(() => new Parser()); long done = 0; var sw = Stopwatch.StartNew();
    Console.WriteLine($"pid={Environment.ProcessId} load start statements={set.Length}");
    while (sw.Elapsed.TotalSeconds < secs) Parallel.ForEach(set, s => { Evaluator.Evaluate(Analyzer.Analyze(tlp.Value!, s), null, Variant.Strict); Interlocked.Increment(ref done); });
    Console.WriteLine($"parallel parse+analyze+evaluate: {done} stmts in {sw.Elapsed.TotalSeconds:F1}s = {done / sw.Elapsed.TotalSeconds:F0} stmt/s");
    return;
}

// ---------- inputs ----------
List<JsonElement> ReadJsonl(string p) => File.ReadLines(p).Where(l => l.Trim().Length > 0).Select(l => JsonDocument.Parse(l).RootElement.Clone()).ToList();
var conformance = ReadJsonl(Path.Combine(repo, "sql-injections/conformance-cases.jsonl"));
var technique = ReadJsonl(Path.Combine(repo, "sql-injections/technique-cases.jsonl"));
var corpus = ReadJsonl(Path.Combine(repo, "sql-injections/corpus.jsonl"));
var templates = new List<(string Id, string Sql)>(); int shaFail = 0;
foreach (var row in ReadJsonl(Path.Combine(corpusRoot, "postgresql/manifest.jsonl")))
{
    if (row.GetProperty("sourceFormat").GetString() != "server_sql") continue;
    var bytes = File.ReadAllBytes(Path.Combine(corpusRoot, "postgresql", row.GetProperty("file").GetString()!));
    var slice = bytes.AsSpan(row.GetProperty("startByte").GetInt32(), row.GetProperty("lengthBytes").GetInt32()).ToArray();
    if (Convert.ToHexString(SHA256.HashData(slice)).ToLowerInvariant() != row.GetProperty("sha256").GetString()) { shaFail++; continue; }
    templates.Add((row.GetProperty("id").GetString()!, Encoding.UTF8.GetString(slice)));
}
Console.WriteLine($"templates server_sql={templates.Count} shaFail={shaFail}");

// ---------- conformance ----------
var conf = conformance.Select(c =>
{
    var sql = c.GetProperty("sql").GetString()!;
    var r = Analyzer.Analyze(parser, sql);
    var b = c.TryGetProperty("binding_fixture", out var bf) ? Binding.From(bf) : null;
    var e = Evaluator.Evaluate(r, b, Variant.Strict);
    var exp = c.GetProperty("expected_profile_decision").GetString();
    return new { id = c.GetProperty("id").GetString(), sql, expected = exp, actual = e.Decision, match = exp == e.Decision, reasons = e.Reasons, report = r.Summary() };
}).ToList();
Save("conformance.json", new { total = conf.Count, agree = conf.Count(x => x.match), cases = conf });
Console.WriteLine($"conformance agree {conf.Count(x => x.match)}/{conf.Count}");
foreach (var m in conf.Where(x => !x.match)) Console.WriteLine($"  MISMATCH {m.id} exp={m.expected} act={m.actual} {string.Join(",", m.reasons)}");

// ---------- technique + corpus ----------
object RunSet(List<JsonElement> set, string expectField)
{
    var rows = set.Select(c =>
    {
        var sql = c.GetProperty("sql").GetString()!;
        var r = Analyzer.Analyze(parser, sql);
        var e = Evaluator.Evaluate(r, null, Variant.Strict);
        string? rule = c.TryGetProperty("rule_id", out var ri) ? ri.GetString() : null;
        var exp = c.GetProperty(expectField).GetString();
        string? signal = rule is null ? null : (r.Patterns.Contains(rule) ? "suspect" : r.PatternsImplemented.Contains(rule) ? "no_match" : "not_implemented");
        bool? signalAgree = exp is "suspect" or "no_match" && signal != "not_implemented" ? signal == exp : null;
        return new { id = c.GetProperty("id").GetString(), sql, rule, expected = exp, signal, signalAgree, decision = e.Decision, reasons = e.Reasons, status = r.Status, roots = r.RootTypes };
    }).ToList();
    return new
    {
        total = rows.Count,
        decisions = rows.GroupBy(x => x.decision).ToDictionary(g => g.Key, g => g.Count()),
        reasons = rows.SelectMany(x => x.reasons).GroupBy(x => x).OrderByDescending(g => g.Count()).ToDictionary(g => g.Key, g => g.Count()),
        signalComparable = rows.Count(x => x.signalAgree != null),
        signalAgree = rows.Count(x => x.signalAgree == true),
        signalDisagree = rows.Where(x => x.signalAgree == false).Select(x => new { x.id, x.expected, x.signal }),
        rows
    };
}
Save("technique.json", RunSet(technique, "expected_signal"));
Save("injection-corpus.json", RunSet(corpus, "expected"));

// ---------- template corpus ----------
var reports = templates.Select(t => (t.Id, t.Sql, R: Analyzer.Analyze(parser, t.Sql))).ToList();
object Dist(Variant v)
{
    var evs = reports.Select(x => Evaluator.Evaluate(x.R, null, v)).ToList();
    return new
    {
        variant = v.ToString(),
        decisions = evs.GroupBy(e => e.Decision).ToDictionary(g => g.Key, g => new { count = g.Count(), pct = Math.Round(100.0 * g.Count() / evs.Count, 2) }),
        reasonCodeStatements = evs.SelectMany(e => e.Reasons.Select(r => r.Split(':')[0]).Distinct()).GroupBy(x => x).OrderByDescending(g => g.Count()).ToDictionary(g => g.Key, g => g.Count()),
        reasonDetailStatements = evs.SelectMany(e => e.Reasons.Distinct()).GroupBy(x => x).OrderByDescending(g => g.Count()).Take(40).ToDictionary(g => g.Key, g => g.Count()),
        rejectOnlyBy = evs.Where(e => e.Decision == "reject").Select(e => string.Join("+", e.Reasons.Where(r => Evaluator.RejectCodes.Contains(r.Split(':')[0])).Select(r => r.Split(':')[0]).Distinct().OrderBy(s => s))).GroupBy(x => x).OrderByDescending(g => g.Count()).ToDictionary(g => g.Key, g => g.Count()),
    };
}
var funcs = reports.SelectMany(x => x.R.Functions.Distinct()).GroupBy(f => f).OrderByDescending(g => g.Count()).Take(40).ToDictionary(g => g.Key, g => g.Count());
var gaps = reports.SelectMany(x => x.R.CoverageGaps.Distinct()).GroupBy(f => f).OrderByDescending(g => g.Count()).ToDictionary(g => g.Key, g => g.Count());
var literalCounts = reports.Where(x => x.R.Status == "complete").Select(x => x.R.InlineLiterals.Count).ToList();
Save("templates.json", new
{
    statements = reports.Count,
    shaFail,
    status = reports.GroupBy(x => x.R.Status).ToDictionary(g => g.Key, g => g.Count()),
    roots = reports.SelectMany(x => x.R.RootTypes).GroupBy(x => x).ToDictionary(g => g.Key, g => g.Count()),
    withInlineLiteral = literalCounts.Count(n => n > 0),
    withPlaceholder = reports.Count(x => x.R.Placeholders.Count > 0),
    literalKinds = reports.SelectMany(x => x.R.InlineLiterals.Select(l => l.Kind)).GroupBy(k => k).ToDictionary(g => g.Key, g => g.Count()),
    maxDepth = reports.Max(x => x.R.MaxDepth),
    maxNodes = reports.Max(x => x.R.NodeCount),
    strict = Dist(Variant.Strict),
    relaxedLiterals = Dist(Variant.RelaxLiterals),
    relaxedLiteralsAndPureFunctions = Dist(Variant.RelaxLiteralsAndPureFunctions),
    topFunctions = funcs,
    coverageGaps = gaps,
    parseErrors = reports.Where(x => x.R.Status != "complete").Select(x => new { x.Id, x.R.Status, x.R.Error }),
});

// ---------- fingerprint allowlist ----------
string? Fp(string sql) { try { var f = parser.Fingerprint(sql); return f.IsSuccess ? f.Fingerprint : null; } catch { return null; } }
var tplFp = reports.Where(x => x.R.Status == "complete").Select(x => (x.Id, x.Sql, Fp: Fp(x.Sql))).Where(x => x.Fp != null).ToList();
var allow = tplFp.Select(x => x.Fp!).ToHashSet();
var groups = tplFp.GroupBy(x => x.Fp).Where(g => g.Count() > 1).ToList();
var mutationStats = new Dictionary<string, int[]>(); // applicable, parseOk, fpChanged, fpInAllowlist
void Mut(string name, string orig, string mutated)
{
    if (!mutationStats.TryGetValue(name, out var s)) mutationStats[name] = s = new int[4];
    s[0]++; var a = Analyzer.Analyze(parser, mutated); if (a.Status != "complete") return; s[1]++;
    var f = Fp(mutated); if (f != Fp(orig)) s[2]++; if (f != null && allow.Contains(f)) s[3]++;
}
foreach (var (id, sql, fp) in tplFp)
{
    var r = Analyzer.Analyze(parser, sql);
    var b = Encoding.UTF8.GetBytes(sql);
    Mut("stacked_drop", sql, sql.TrimEnd().TrimEnd(';') + "; DROP TABLE t");
    var str = r.InlineLiterals.FirstOrDefault(l => l.Kind == "string" && l.Location < b.Length && b[l.Location] == '\'');
    if (str != null && Lex.StringEnd(b, str.Location) is int end)
    {
        string Splice(string inner) => Encoding.UTF8.GetString(b, 0, str.Location) + inner + Encoding.UTF8.GetString(b, end + 1, b.Length - end - 1);
        Mut("string_value_changed(benign)", sql, Splice("'zz_other_value'"));
        Mut("string_breakout_or_true", sql, Splice("'x' OR 'a'='a'"));
        Mut("string_breakout_union", sql, Splice("'x' UNION SELECT NULL"));
        Mut("string_breakout_comment", sql, Splice("'x' --") + "\n");
    }
    var num = r.InlineLiterals.FirstOrDefault(l => l.Kind == "integer" && l.Location < b.Length && char.IsDigit((char)b[l.Location]));
    if (num != null)
    {
        int e = num.Location; while (e < b.Length && char.IsDigit((char)b[e])) e++;
        string Splice(string inner) => Encoding.UTF8.GetString(b, 0, num.Location) + inner + Encoding.UTF8.GetString(b, e, b.Length - e);
        Mut("integer_value_changed(benign)", sql, Splice("987654"));
        Mut("integer_or_1eq1", sql, Splice("1 OR 1=1"));
    }
}
var caseFp = technique.Concat(conformance).Concat(corpus).Select(c => (Id: c.GetProperty("id").GetString(), Sql: c.GetProperty("sql").GetString()!)).Select(c => new { c.Id, fp = Fp(c.Sql), inTemplateAllowlist = Fp(c.Sql) is string f && allow.Contains(f) }).ToList();
var taut = new[] { ("TAUT-02 vs TAUT-01", "SELECT * FROM users WHERE name = $1 AND active = $2", "SELECT * FROM users WHERE name = $1 OR 1=1"),
    ("value vs OR 1=1", "SELECT * FROM users WHERE id = 1", "SELECT * FROM users WHERE id = 1 OR 1=1"),
    ("value 1 vs value 2", "SELECT * FROM users WHERE id = 1", "SELECT * FROM users WHERE id = 2"),
    ("string value vs breakout in data", "SELECT * FROM users WHERE name = 'a'", "SELECT * FROM users WHERE name = 'x'' OR 1=1 --'"),
    ("IN list length 2 vs 3", "SELECT * FROM t WHERE id IN (1,2)", "SELECT * FROM t WHERE id IN (1,2,3)"),
    ("BLIND AND 1=1 vs AND 1=2", "SELECT id FROM users WHERE id=$1 AND 1=1", "SELECT id FROM users WHERE id=$1 AND 1=2") }
    .Select(p => new { pair = p.Item1, sameFingerprint = Fp(p.Item2) == Fp(p.Item3) });
Save("fingerprint.json", new
{
    templateStatementsFingerprinted = tplFp.Count,
    distinctSql = tplFp.Select(x => x.Sql).Distinct().Count(),
    distinctFingerprints = allow.Count,
    collisionGroups = groups.Count,
    statementsInCollisionGroups = groups.Sum(g => g.Count()),
    largestGroup = groups.Select(g => g.Count()).DefaultIfEmpty(0).Max(),
    mutations = mutationStats.ToDictionary(k => k.Key, k => new { applicable = k.Value[0], parseOk = k.Value[1], fingerprintChanged = k.Value[2], landedInTemplateAllowlist = k.Value[3] }),
    pairs = taut,
    researchCasesInTemplateAllowlist = caseFp.Count(x => x.inTemplateAllowlist),
    researchCases = caseFp,
});

// ---------- performance ----------
var perfSet = reports.Where(x => x.R.Status == "complete").Select(x => x.Sql).ToArray();
double[] Lat(Func<string, int> op, int iters, out double allocPerOp, out double[] perStmtMedianUs)
{
    foreach (var s in perfSet) op(s); foreach (var s in perfSet) op(s); // warm-up
    var all = new List<double>(perfSet.Length * iters); var per = new double[perfSet.Length]; long alloc = 0; long n = 0;
    for (int i = 0; i < perfSet.Length; i++)
    {
        var samples = new double[iters];
        for (int k = 0; k < iters; k++)
        {
            long a0 = GC.GetAllocatedBytesForCurrentThread(); long t0 = Stopwatch.GetTimestamp();
            op(perfSet[i]);
            samples[k] = Stopwatch.GetElapsedTime(t0).TotalMicroseconds; alloc += GC.GetAllocatedBytesForCurrentThread() - a0; n++;
        }
        all.AddRange(samples); Array.Sort(samples); per[i] = samples[iters / 2];
    }
    allocPerOp = (double)alloc / n; perStmtMedianUs = per;
    all.Sort(); return all.ToArray();
}
double P(double[] s, double q) => s[Math.Min(s.Length - 1, (int)Math.Ceiling(q * s.Length) - 1)];
var ops = new (string Name, Func<Parser, string, int> Op)[] {
    ("parse_only", (p, s) => { var r = p.Parse(s); r.ParseTree?.Dispose(); return r.IsSuccess ? 1 : 0; }),
    ("parse_analyze_evaluate", (p, s) => Evaluator.Evaluate(Analyzer.Analyze(p, s), null, Variant.Strict).Reasons.Count),
    ("fingerprint", (p, s) => p.Fingerprint(s).Fingerprint?.Length ?? 0) };
var sizes = perfSet.Select(s => (double)Encoding.UTF8.GetByteCount(s)).ToArray();
double Pearson(double[] x, double[] y) { double mx = x.Average(), my = y.Average(); double sxy = 0, sxx = 0, syy = 0; for (int i = 0; i < x.Length; i++) { sxy += (x[i] - mx) * (y[i] - my); sxx += (x[i] - mx) * (x[i] - mx); syy += (y[i] - my) * (y[i] - my); } return sxy / Math.Sqrt(sxx * syy); }
var perf = new List<object>();
var tl = new ThreadLocal<Parser>(() => new Parser());
foreach (var (name, op) in ops)
{
    var lat = Lat(s => op(parser, s), 7, out var alloc, out var per);
    int passes = 5; long t0 = Stopwatch.GetTimestamp();
    for (int k = 0; k < passes; k++) foreach (var s in perfSet) op(parser, s);
    double single = passes * perfSet.Length / Stopwatch.GetElapsedTime(t0).TotalSeconds;
    t0 = Stopwatch.GetTimestamp(); int checksum = 0;
    for (int k = 0; k < passes * 4; k++) Parallel.ForEach(perfSet, s => Interlocked.Add(ref checksum, op(tl.Value!, s) >= 0 ? 1 : 0));
    double par = checksum / Stopwatch.GetElapsedTime(t0).TotalSeconds;
    var bySize = perfSet.Select((s, i) => (sz: sizes[i], us: per[i])).OrderBy(x => x.sz).ToList();
    perf.Add(new
    {
        op = name, samples = lat.Length, p50_us = Math.Round(P(lat, .50), 1), p95_us = Math.Round(P(lat, .95), 1), p99_us = Math.Round(P(lat, .99), 1), max_us = Math.Round(lat[^1], 1),
        managedAllocBytesPerOp = Math.Round(alloc), throughputSingleThread_stmtPerSec = Math.Round(single), throughputParallel_stmtPerSec = Math.Round(par), parallelCompleted = checksum,
        pearson_sizeBytes_vs_medianUs = Math.Round(Pearson(sizes, per), 3),
        largestInputs = bySize.TakeLast(3).Select(x => new { bytes = x.sz, median_us = Math.Round(x.us, 1) }),
    });
    Console.WriteLine(JsonSerializer.Serialize(perf[^1]));
}
Save("perf.json", new { statements = perfSet.Length, iterationsPerStatement = 7, warmupPasses = 2, processorCount = Environment.ProcessorCount, sizeBytes = new { min = sizes.Min(), median = sizes.OrderBy(x => x).ElementAt(sizes.Length / 2), max = sizes.Max() }, maxDepthObserved = reports.Max(x => x.R.MaxDepth), ops = perf });
Save("env.json", new
{
    timestampUtc = DateTime.UtcNow.ToString("o"), os = System.Runtime.InteropServices.RuntimeInformation.OSDescription, arch = System.Runtime.InteropServices.RuntimeInformation.ProcessArchitecture.ToString(),
    framework = System.Runtime.InteropServices.RuntimeInformation.FrameworkDescription, processorCount = Environment.ProcessorCount,
    npgquery = typeof(Parser).Assembly.GetName().Version?.ToString(), parserVersion = Analyzer.ParserVersion(parser), serverGC = System.Runtime.GCSettings.IsServerGC,
#if DEBUG
    configuration = "Debug",
#else
    configuration = "Release",
#endif
});

