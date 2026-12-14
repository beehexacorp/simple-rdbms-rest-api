using System.Collections.Concurrent;
using System.Diagnostics;
using System.Text;
using System.Text.Json;
using Microsoft.SqlServer.TransactSql.ScriptDom;

var corpus = args[1];
var mode = args[0];
List<string> Load(string dir, string? fmt)
{
    var res = new List<string>();
    var cache = new Dictionary<string, byte[]>();
    foreach (var line in File.ReadLines(Path.Combine(dir, "manifest.jsonl")))
    {
        using var d = JsonDocument.Parse(line);
        var r = d.RootElement;
        if (fmt != null && r.GetProperty("sourceFormat").GetString() != fmt) continue;
        var f = r.GetProperty("file").GetString()!;
        if (!cache.TryGetValue(f, out var b)) cache[f] = b = File.ReadAllBytes(Path.Combine(dir, f));
        res.Add(Encoding.UTF8.GetString(b, r.GetProperty("startByte").GetInt32(), r.GetProperty("lengthBytes").GetInt32()));
    }
    return res;
}
long Rss() { foreach (var l in File.ReadLines("/proc/self/status")) if (l.StartsWith("VmRSS:")) return long.Parse(l.Split(' ', StringSplitOptions.RemoveEmptyEntries)[1]); return -1; }

if (mode == "tsql")
{
    var baseInputs = Load(Path.Combine(corpus, "sql-server"), null);
    var synth = new List<string>();
    string[] tmpl = {
      "SELECT TOP ({0}) a.id, b.name FROM dbo.T{0} a JOIN [s].[U] b ON a.id=b.id WHERE a.x > {0} AND b.y LIKE N'%{0}%' ORDER BY 1 OFFSET {0} ROWS FETCH NEXT 5 ROWS ONLY",
      "WITH c AS (SELECT id, ROW_NUMBER() OVER (PARTITION BY g ORDER BY d DESC) rn FROM t{0}) SELECT * FROM c WHERE rn = {0}",
      "UPDATE t{0} SET a = a + {0} OUTPUT inserted.* WHERE id IN (SELECT id FROM u WHERE v = @p{0}); DELETE FROM z WHERE k={0}",
      "MERGE dbo.tgt{0} AS t USING (SELECT {0} AS id) s ON t.id=s.id WHEN MATCHED THEN UPDATE SET v={0} WHEN NOT MATCHED THEN INSERT (id) VALUES (s.id);",
      "SELECT JSON_VALUE(doc,'$.a') , CAST({0} AS decimal(10,2)), IIF(x>{0},1,0) FROM t FOR JSON PATH",
      "SELEC broken {0} FROM",
      "SELECT * FROM t WHERE a = '{0}",
      "EXEC sp_executesql N'SELECT {0}'; DROP TABLE x{0}",
      "BEGIN TRAN; INSERT INTO t{0}(a) VALUES ({0}),({0}+1); COMMIT",
      "SELECT a FROM t{0} /* c{0} */ -- tail\nUNION ALL SELECT b FROM u WITH (NOLOCK) OPTION (RECOMPILE)",
    };
    for (int i = 0; synth.Count + baseInputs.Count < 2000; i++) synth.Add(string.Format(tmpl[i % tmpl.Length], i));
    var inputs = baseInputs.Concat(synth).ToArray();
    var gen = new Sql160ScriptGenerator(new SqlScriptGeneratorOptions());
    string Run(TSqlParser p, string s)
    {
        var f = p.Parse(new StringReader(s), out var errs);
        var sb = new StringBuilder();
        foreach (var e in errs) sb.Append($"E{e.Number}@{e.Offset}:{e.Message}|");
        if (f != null) { new Sql160ScriptGenerator(new SqlScriptGeneratorOptions()).GenerateScript(f, out var o); sb.Append(o); sb.Append("|frag=" + f.FragmentLength + "|tok=" + f.ScriptTokenStream?.Count); }
        return sb.ToString();
    }
    var golden = inputs.Select(s => Run(new TSql160Parser(true), s)).ToArray();
    Console.WriteLine($"tsql inputs={inputs.Length} corpus={baseInputs.Count} synthetic={synth.Count} withErrors={golden.Count(g => g.StartsWith("E"))} cpus={Environment.ProcessorCount}");
    int iters = int.Parse(args[2]);
    var shared = new TSql160Parser(true);
    var tl = new ThreadLocal<TSql160Parser>(() => new TSql160Parser(true));
    foreach (var (name, get) in new (string, Func<TSqlParser>)[] { ("shared", () => shared), ("perThread", () => tl.Value!), ("perCall", () => new TSql160Parser(true)) })
    {
        long div = 0, exc = 0, n = 0; var sw = Stopwatch.StartNew();
        for (int it = 0; it < iters; it++)
            Parallel.For(0, inputs.Length, new ParallelOptions { MaxDegreeOfParallelism = Environment.ProcessorCount * 2 }, i =>
            {
                Interlocked.Increment(ref n);
                try { if (Run(get(), inputs[i]) != golden[i]) Interlocked.Increment(ref div); }
                catch { Interlocked.Increment(ref exc); }
            });
        Console.WriteLine($"tsql mode={name} iterations={iters} parses={n} divergences={div} exceptions={exc} wallMs={sw.ElapsedMilliseconds}");
    }
    // shared generator instance too
    { long div = 0, exc = 0; var p = new TSql160Parser(true);
      for (int it = 0; it < iters; it++) Parallel.For(0, inputs.Length, i => { try { var f = p.Parse(new StringReader(inputs[i]), out var errs); var sb = new StringBuilder(); foreach (var e in errs) sb.Append($"E{e.Number}@{e.Offset}:{e.Message}|"); if (f != null) { gen.GenerateScript(f, out var o); sb.Append(o); sb.Append("|frag=" + f.FragmentLength + "|tok=" + f.ScriptTokenStream?.Count);} if (sb.ToString()!=golden[i]) Interlocked.Increment(ref div);} catch { Interlocked.Increment(ref exc);} });
      Console.WriteLine($"tsql mode=sharedParser+sharedGenerator iterations={iters} parses={iters*inputs.Length} divergences={div} exceptions={exc}"); }
}
else if (mode == "pg")
{
    var inputs = Load(Path.Combine(corpus, "postgresql"), "server_sql").ToArray();
    string Run(Npgquery.Parser p, string s)
    {
        var r = p.Parse(s); var f = p.Fingerprint(s);
        var tree = r.ParseTree?.RootElement.GetRawText(); r.ParseTree?.Dispose();
        return $"{r.Error}|{f.Error}|{f.Fingerprint}|{tree?.Length}|{tree?.GetHashCode()}";
    }
    // GetHashCode of string is per-process randomized but stable inside one process
    var golden = inputs.Select(s => Run(new Npgquery.Parser(), s)).ToArray();
    Console.WriteLine($"pg inputs={inputs.Length} withParseError={golden.Count(g => !g.StartsWith("|"))} cpus={Environment.ProcessorCount}");
    int iters = int.Parse(args[2]);
    var shared = new Npgquery.Parser();
    var tl = new ThreadLocal<Npgquery.Parser>(() => new Npgquery.Parser());
    foreach (var (name, get) in new (string, Func<Npgquery.Parser>)[] { ("shared", () => shared), ("perThread", () => tl.Value!), ("perCall", () => new Npgquery.Parser()) })
    {
        long div = 0, exc = 0, n = 0; var sw = Stopwatch.StartNew();
        for (int it = 0; it < iters; it++)
            Parallel.For(0, inputs.Length, new ParallelOptions { MaxDegreeOfParallelism = Environment.ProcessorCount * 2 }, i =>
            {
                Interlocked.Increment(ref n);
                try { if (Run(get(), inputs[i]) != golden[i]) Interlocked.Increment(ref div); }
                catch { Interlocked.Increment(ref exc); }
            });
        Console.WriteLine($"pg mode={name} iterations={iters} parse+fingerprint={n} divergences={div} exceptions={exc} wallMs={sw.ElapsedMilliseconds}");
    }
}
else if (mode == "pgmem")
{
    var inputs = Load(Path.Combine(corpus, "postgresql"), "server_sql").ToArray();
    int total = int.Parse(args[2]); bool dispose = args.Length > 3 && args[3] == "dispose";
    var p = new Npgquery.Parser();
    void Batch(int count) { for (int i = 0; i < count; i++) { var r = p.Parse(inputs[i % inputs.Length]); if (dispose) r.ParseTree?.Dispose(); } }
    Batch(inputs.Length * 2); // warm-up
    GC.Collect(); GC.WaitForPendingFinalizers(); GC.Collect();
    long r0 = Rss(), m0 = GC.GetTotalMemory(true);
    Console.WriteLine($"pgmem start disposeParseTree={dispose} rssKB={r0} managedBytes={m0}");
    int step = total / 4;
    for (int k = 1; k <= 4; k++)
    {
        Batch(step); GC.Collect(); GC.WaitForPendingFinalizers(); GC.Collect();
        Console.WriteLine($"pgmem after={k*step} parses rssKB={Rss()} deltaKB={Rss()-r0} managedBytes={GC.GetTotalMemory(true)}");
    }
    // thread churn: new threads each init a thread-local TopMemoryContext
    long rt0 = Rss();
    for (int k = 0; k < 2000; k++) { var t = new Thread(() => p.Parse(inputs[k % inputs.Length])); t.Start(); t.Join(); }
    GC.Collect(); GC.WaitForPendingFinalizers(); GC.Collect();
    Console.WriteLine($"pgmem threadChurn threads=2000 rssBeforeKB={rt0} rssAfterKB={Rss()} deltaKB={Rss()-rt0}");
}
