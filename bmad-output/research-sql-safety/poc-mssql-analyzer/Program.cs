// Offline SQL Server (T-SQL) CRUD-safety research probe. No database connection is made.
using System.Collections.Concurrent;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using Microsoft.SqlServer.TransactSql.ScriptDom;

var root = AppContext.GetData("ProbeRoot") as string ?? Directory.GetCurrentDirectory();
var featureDir = Path.GetFullPath(Path.Combine(root, "../.."));
var corpusDir = Path.Combine(featureDir, "corpus/sql-server");
var injDir = "/config/feats/sql-safety/simple-rdbms-rest-api/sql-injections";
var resultsDir = Path.Combine(root, "results");
Directory.CreateDirectory(resultsDir);
var jsonOpts = new JsonSerializerOptions { WriteIndented = true };
void Save(string name, object o) => File.WriteAllText(Path.Combine(resultsDir, name), JsonSerializer.Serialize(o, jsonOpts));

const string ParserName = "TSql160Parser";
const bool DefaultQI = true; // SqlClient sessions default to QUOTED_IDENTIFIER ON
var scriptDomVersion = typeof(TSql160Parser).Assembly.GetName().Version?.ToString();
var scriptDomInfo = System.Reflection.CustomAttributeExtensions.GetCustomAttribute<System.Reflection.AssemblyInformationalVersionAttribute>(typeof(TSql160Parser).Assembly)?.InformationalVersion;

// ---------- inputs ----------
bool loadOnly = args.Contains("--load");
var cases = File.ReadLines(Path.Combine(root, "cases.jsonl")).Where(l => l.Trim().Length > 0)
    .Select(l => JsonNode.Parse(l)!.AsObject()).ToList();

var corpus = new List<(string id, string sql)>();
int shaFail = 0;
foreach (var line in File.ReadLines(Path.Combine(corpusDir, "manifest.jsonl")).Where(l => l.Trim().Length > 0))
{
    var m = JsonNode.Parse(line)!;
    var bytes = File.ReadAllBytes(Path.Combine(corpusDir, (string)m["file"]!));
    var slice = bytes.AsSpan((int)m["startByte"]!, (int)m["lengthBytes"]!).ToArray();
    if (Convert.ToHexString(SHA256.HashData(slice)).ToLowerInvariant() != (string)m["sha256"]!) { shaFail++; continue; }
    corpus.Add(((string)m["id"]!, Encoding.UTF8.GetString(slice)));
}

if (loadOnly)
{
    var secs = int.Parse(args[Array.IndexOf(args, "--load") + 1]);
    var all = corpus.Select(c => c.sql).Concat(cases.Select(c => (string)c["sql"]!)).ToArray();
    var tl = new ThreadLocal<TSql160Parser>(() => new TSql160Parser(DefaultQI));
    Console.WriteLine($"PID {Environment.ProcessId} load {secs}s"); Console.Out.Flush();
    Thread.Sleep(3000);
    long ops = 0; var end = Stopwatch.StartNew();
    Parallel.For(0, Environment.ProcessorCount, _ => { long local = 0; int j = 0; while (end.Elapsed.TotalSeconds < secs) { var s = all[j++ % all.Length]; Evaluator.Evaluate(Analyzer.Analyze(tl.Value!, s), null, LiteralMode.Strict); Fingerprint.Compute(tl.Value!, s); local++; } Interlocked.Add(ref ops, local); });
    Console.WriteLine($"ops {ops} in {end.Elapsed.TotalSeconds:F1}s = {ops / end.Elapsed.TotalSeconds:F0} ops/s");
    return;
}
// ---------- 1. cases ----------
var caseRows = new List<object>();
var mismatches = new List<object>();
int agree = 0;
foreach (var c in cases)
{
    var sql = (string)c["sql"]!;
    var qi = (bool?)c["quotedIdentifier"] ?? DefaultQI;
    var binding = c["binding"] is JsonArray ba ? ba.Select(x => (string)x!).ToHashSet(StringComparer.OrdinalIgnoreCase) : null;
    var rep = Analyzer.Analyze(new TSql160Parser(qi), sql);
    var ev = Evaluator.Evaluate(rep, binding, LiteralMode.Strict);
    var expD = (string)c["expected_decision"]!;
    var expR = c["expected_reasons"]!.AsArray().Select(x => (string)x!).ToList();
    bool ok = ev.Decision == expD && expR.All(ev.Reasons.Contains);
    if (ok) agree++; else mismatches.Add(new { id = (string)c["id"]!, expected = expD, expectedReasons = expR, actual = ev.Decision, actualReasons = ev.Reasons });
    caseRows.Add(new { id = (string)c["id"]!, label = (string?)c["label"], quotedIdentifier = qi, expected = expD, actual = ev.Decision, ok, reasons = ev.Reasons, report = rep.Summary() });
}
Save("cases.json", new { parser = ParserName, total = cases.Count, agree, mismatches, rows = caseRows });

// ---------- 2. template corpus ----------
var corpusRows = new List<object>();
var dist = new Dictionary<string, Dictionary<string, int>>();
var reasonDist = new Dictionary<string, Dictionary<string, int>>();
var sole = new Dictionary<string, int>(); // reject caused by INLINE_VALUE alone
var typesSeen = new HashSet<string>();
foreach (var variant in new[] { "strict", "relaxed_literals", "no_literal_rule", "strict_binding_assumed", "relaxed_binding_assumed" })
{ dist[variant] = new(); reasonDist[variant] = new(); }
foreach (var (id, sql) in corpus)
{
    var rep = Analyzer.Analyze(new TSql160Parser(DefaultQI), sql);
    typesSeen.UnionWith(rep.FragmentTypes);
    var assumed = rep.Placeholders.ToHashSet(StringComparer.OrdinalIgnoreCase);
    var evs = new Dictionary<string, Evaluation>
    {
        ["strict"] = Evaluator.Evaluate(rep, null, LiteralMode.Strict),
        ["relaxed_literals"] = Evaluator.Evaluate(rep, null, LiteralMode.Relaxed),
        ["no_literal_rule"] = Evaluator.Evaluate(rep, null, LiteralMode.Off),
        ["strict_binding_assumed"] = Evaluator.Evaluate(rep, assumed, LiteralMode.Strict),
        ["relaxed_binding_assumed"] = Evaluator.Evaluate(rep, assumed, LiteralMode.Relaxed),
    };
    foreach (var (k, e) in evs)
    {
        dist[k][e.Decision] = dist[k].GetValueOrDefault(e.Decision) + 1;
        foreach (var r in e.Reasons) reasonDist[k][r] = reasonDist[k].GetValueOrDefault(r) + 1;
    }
    var s = evs["strict_binding_assumed"];
    var rejects = s.Reasons.Where(Evaluator.RejectCodes.Contains).ToList();
    if (rejects.Count == 1) sole[rejects[0]] = sole.GetValueOrDefault(rejects[0]) + 1;
    corpusRows.Add(new { id, strict = evs["strict"].Decision, strictReasons = evs["strict"].Reasons, relaxedBindingAssumed = evs["relaxed_binding_assumed"].Decision, relaxedReasons = evs["relaxed_binding_assumed"].Reasons, report = rep.Summary() });
}
Save("corpus.json", new
{
    parser = ParserName, quotedIdentifier = DefaultQI, fixtures = corpus.Count, sha256Failures = shaFail,
    note = "Corpus fixtures are trusted templates; every reject is a false reject of the strict profile with respect to authored intent. binding_assumed variants treat every @placeholder as verified-bound.",
    decisionDistribution = dist, reasonDistribution = reasonDist,
    soleRejectReason_strictBindingAssumed = sole, distinctFragmentTypes = typesSeen.Count, rows = corpusRows
});

// ---------- 3. injection repository applicability ----------
var applicable = new HashSet<string> { "generic", "sqlserver", "sql-server", "mssql", "tsql" };
var injSummary = new List<object>();
var injRows = new List<object>();
foreach (var f in Directory.GetFiles(injDir, "*.jsonl").OrderBy(x => x))
{
    int total = 0, app = 0; var other = new Dictionary<string, int>();
    foreach (var line in File.ReadLines(f).Where(l => l.Trim().Length > 0))
    {
        total++;
        var n = JsonNode.Parse(line)!;
        var ds = n["dialects"] is JsonArray a ? a.Select(x => ((string)x!).ToLowerInvariant()).ToList() : new List<string> { ((string?)n["dialect"] ?? "").ToLowerInvariant() };
        if (ds.Any(applicable.Contains))
        {
            app++;
            var sql = (string)n["sql"]!;
            var rep = Analyzer.Analyze(new TSql160Parser(DefaultQI), sql);
            var e = Evaluator.Evaluate(rep, null, LiteralMode.Strict);
            injRows.Add(new { file = Path.GetFileName(f), id = (string)n["id"]!, sql, sourceExpected = (string?)n["expected"], decision = e.Decision, reasons = e.Reasons, parseErrors = rep.ParseErrors });
        }
        else foreach (var d in ds) other[d] = other.GetValueOrDefault(d) + 1;
    }
    injSummary.Add(new { file = Path.GetFileName(f), total, applicable = app, notApplicableByDialect = other });
}
var injDist = injRows.GroupBy(r => (string)r.GetType().GetProperty("decision")!.GetValue(r)!).ToDictionary(g => g.Key, g => g.Count());
Save("injections.json", new { applicableDialects = applicable, summary = injSummary, decisionDistribution = injDist, rows = injRows });

// ---------- 4. fingerprints ----------
var fpCorpus = corpus.Select(c => (c.id, fp: Fingerprint.Compute(new TSql160Parser(DefaultQI), c.sql))).ToList();
var distinct = fpCorpus.Where(x => x.fp != null).Select(x => x.fp).Distinct().Count();
string benign = "SELECT id, name FROM users WHERE id = @id AND status = 'active'";
var variants = new (string name, string sql, bool expectSame)[]
{
    ("whitespace_and_case", "select   id,name\nfrom USERS where ID=@id and status='active'", true),
    ("comment_added", "SELECT id, name /* note */ FROM users WHERE id = @id AND status = 'active' -- x", true),
    ("bracketed_identifiers", "SELECT [id], [name] FROM [users] WHERE [id] = @id AND [status] = 'active'", true),
    ("different_literal_value", "SELECT id, name FROM users WHERE id = @id AND status = 'inactive'", true),
    ("or_tautology", "SELECT id, name FROM users WHERE id = @id OR 1=1 AND status = 'active'", false),
    ("tautology_in_literal_position", "SELECT id, name FROM users WHERE id = @id AND status = 'active' OR 'a'='a'", false),
    ("union_exfiltration", "SELECT id, name FROM users WHERE id = @id AND status = 'active' UNION SELECT name, password_hash FROM logins", false),
    ("stacked_drop", "SELECT id, name FROM users WHERE id = @id AND status = 'active'; DROP TABLE users", false),
    ("time_based_waitfor", "SELECT id, name FROM users WHERE id = @id AND status = 'active'; WAITFOR DELAY '0:0:5'", false),
    ("param_replaced_by_literal", "SELECT id, name FROM users WHERE id = 5 AND status = 'active'", false),
    ("comment_truncation", "SELECT id, name FROM users WHERE id = @id --' AND status = 'active'", false),
    ("stacked_exec", "SELECT id, name FROM users WHERE id = @id AND status = 'active'; EXEC xp_cmdshell 'whoami'", false),
};
var bfp = Fingerprint.Compute(new TSql160Parser(DefaultQI), benign);
var fpVariants = variants.Select(v => { var f2 = Fingerprint.Compute(new TSql160Parser(DefaultQI), v.sql); var same = f2 == bfp; return new { v.name, v.sql, fingerprint = f2, sameAsBenign = same, expectedSame = v.expectSame, ok = same == v.expectSame }; }).ToList();
Save("fingerprint.json", new
{
    method = "ScriptDom AST; every non-NULL literal value replaced by '?'; identifiers unquoted and lower-cased (assumes case-insensitive collation); Sql160ScriptGenerator (uppercase keywords; comments and whitespace dropped); SHA-256",
    corpusFixtures = corpus.Count, fingerprinted = fpCorpus.Count(x => x.fp != null), distinctFingerprints = distinct,
    benign, benignFingerprint = bfp, benignNormalized = Fingerprint.Normalized(new TSql160Parser(DefaultQI), benign),
    variants = fpVariants, variantsOk = fpVariants.Count(v => v.ok)
});

// ---------- 5. performance ----------
var inputs = corpus.Select(c => c.sql).Concat(cases.Select(c => (string)c["sql"]!)).ToArray();
int iters = 200;
double[] Measure(Func<string, object?> op, out double allocPerOp)
{
    for (int w = 0; w < 20; w++) foreach (var s in inputs) op(s); // warm-up
    var lat = new double[inputs.Length * iters]; int k = 0;
    long a0 = GC.GetAllocatedBytesForCurrentThread();
    for (int i = 0; i < iters; i++)
        foreach (var s in inputs)
        {
            long t = Stopwatch.GetTimestamp(); op(s); lat[k++] = Stopwatch.GetElapsedTime(t).TotalMicroseconds;
        }
    allocPerOp = (GC.GetAllocatedBytesForCurrentThread() - a0) / (double)lat.Length;
    Array.Sort(lat); return lat;
}
object Pct(double[] s, double alloc) => new
{
    ops = s.Length, p50_us = Math.Round(s[(int)(s.Length * 0.50)], 1), p95_us = Math.Round(s[(int)(s.Length * 0.95)], 1),
    p99_us = Math.Round(s[(int)(s.Length * 0.99)], 1), max_us = Math.Round(s[^1], 1), mean_us = Math.Round(s.Average(), 1), allocated_bytes_per_op = Math.Round(alloc)
};
var parser1 = new TSql160Parser(DefaultQI);
var pParse = Measure(s => { parser1.Parse(new StringReader(s), out var e); return e; }, out var aParse);
var pFull = Measure(s => Evaluator.Evaluate(Analyzer.Analyze(parser1, s), null, LiteralMode.Strict), out var aFull);
var pFp = Measure(s => Fingerprint.Compute(parser1, s), out var aFp);
var pCtor = new double[20000];
long ac = GC.GetAllocatedBytesForCurrentThread();
for (int i = 0; i < pCtor.Length; i++) { long t = Stopwatch.GetTimestamp(); _ = new TSql160Parser(DefaultQI); pCtor[i] = Stopwatch.GetElapsedTime(t).TotalMicroseconds; }
var aCtor = (GC.GetAllocatedBytesForCurrentThread() - ac) / (double)pCtor.Length; Array.Sort(pCtor);
var pFullNewParser = Measure(s => Evaluator.Evaluate(Analyzer.Analyze(new TSql160Parser(DefaultQI), s), null, LiteralMode.Strict), out var aFullNew);

// throughput
var expected = inputs.Select(s => Fingerprint.Compute(new TSql160Parser(DefaultQI), s)).ToArray();
double Throughput(bool parallel, Func<TSql160Parser> parserFactory, out int divergences)
{
    int n = inputs.Length * 300; int div = 0;
    var sw = Stopwatch.StartNew();
    if (!parallel) { var p = parserFactory(); for (int i = 0; i < n; i++) { var j = i % inputs.Length; Evaluator.Evaluate(Analyzer.Analyze(p, inputs[j]), null, LiteralMode.Strict); if (Fingerprint.Compute(p, inputs[j]) != expected[j]) div++; } }
    else
    {
        var tl = new ThreadLocal<TSql160Parser>(parserFactory);
        Parallel.For(0, n, i => { var j = i % inputs.Length; var p = tl.Value!; Evaluator.Evaluate(Analyzer.Analyze(p, inputs[j]), null, LiteralMode.Strict); if (Fingerprint.Compute(p, inputs[j]) != expected[j]) Interlocked.Increment(ref div); });
    }
    divergences = div; return n / sw.Elapsed.TotalSeconds;
}
var tSingle = Throughput(false, () => new TSql160Parser(DefaultQI), out var d1);
var tPar = Throughput(true, () => new TSql160Parser(DefaultQI), out var d2);
var shared = new TSql160Parser(DefaultQI);
var tShared = Throughput(true, () => shared, out var d3);
Save("perf.json", new
{
    inputs = inputs.Length, iterationsPerInput = iters, unit = "microseconds per statement text; allocated bytes per op (current thread)",
    parseOnly = Pct(pParse, aParse), parseAnalyzeEvaluate = Pct(pFull, aFull), parseAnalyzeEvaluate_newParserPerCall = Pct(pFullNewParser, aFullNew),
    fingerprint = Pct(pFp, aFp), parserConstruction = Pct(pCtor, aCtor),
    throughput_ops_per_s = new
    {
        note = "op = analyze+evaluate+fingerprint (2 parses); divergences = fingerprint differs from single-threaded reference",
        singleThread = Math.Round(tSingle), singleDivergences = d1,
        parallel_parserPerThread = Math.Round(tPar), parallelDivergences = d2, cores = Environment.ProcessorCount,
        parallel_sharedParserInstance = Math.Round(tShared), sharedDivergences = d3
    }
});

Save("env.json", new
{
    timestampUtc = DateTime.UtcNow.ToString("o"), os = RuntimeInformation.OSDescription, arch = RuntimeInformation.ProcessArchitecture.ToString(),
    cpu = File.Exists("/proc/cpuinfo") ? File.ReadLines("/proc/cpuinfo").FirstOrDefault(l => l.StartsWith("model name"))?.Split(':')[1].Trim() : null,
    logicalCores = Environment.ProcessorCount, dotnet = RuntimeInformation.FrameworkDescription, gc = "workstation",
    scriptDomPackage = "Microsoft.SqlServer.TransactSql.ScriptDom 180.154.0", scriptDomAssembly = scriptDomVersion, scriptDomInformational = scriptDomInfo,
    parser = ParserName, initialQuotedIdentifiers = DefaultQI, scriptGenerator = "Sql160ScriptGenerator"
});
Console.WriteLine($"cases {agree}/{cases.Count}; corpus {corpus.Count} (sha fail {shaFail}); fp distinct {distinct}; variants ok {fpVariants.Count(v => v.ok)}/{fpVariants.Count}");
Console.WriteLine(JsonSerializer.Serialize(dist));
foreach (var m in mismatches) Console.WriteLine("MISMATCH " + JsonSerializer.Serialize(m));

