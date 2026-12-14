// BenchmarkDotNet: isolated per-statement cost over real HexaSync template inputs (small / median / large by UTF-8 bytes).
using System.Text;
using System.Text.Json;
using BenchmarkDotNet.Attributes;
using BenchmarkDotNet.Running;
using Npgquery;

BenchmarkRunner.Run<SqlSafetyBench>(args: args);

[MemoryDiagnoser]
public class SqlSafetyBench
{
    [Params("small", "median", "large")] public string Size = "median";
    Parser parser = null!; string sql = "";

    [GlobalSetup]
    public void Setup()
    {
        var root = Environment.GetEnvironmentVariable("CORPUS_ROOT") ?? "/config/feats/sql-safety/simple-rdbms-rest-api/bmad-output/corpus";
        parser = new Parser();
        var set = File.ReadLines(Path.Combine(root, "postgresql/manifest.jsonl")).Select(l => JsonDocument.Parse(l).RootElement)
            .Where(r => r.GetProperty("sourceFormat").GetString() == "server_sql")
            .Select(r => Encoding.UTF8.GetString(File.ReadAllBytes(Path.Combine(root, "postgresql", r.GetProperty("file").GetString()!)), r.GetProperty("startByte").GetInt32(), r.GetProperty("lengthBytes").GetInt32()))
            .Where(s => parser.Parse(s).IsSuccess).OrderBy(s => Encoding.UTF8.GetByteCount(s)).ToArray();
        // small = 10th percentile, median = 50th, large = 99th percentile of parseable template sizes
        sql = Size switch { "small" => set[set.Length / 10], "median" => set[set.Length / 2], _ => set[(int)(set.Length * 0.99)] };
        Console.WriteLine($"// {Size}: {Encoding.UTF8.GetByteCount(sql)} bytes");
    }

    [Benchmark(Baseline = true)] public bool ParseOnly() { var r = parser.Parse(sql); r.ParseTree?.Dispose(); return r.IsSuccess; }
    [Benchmark] public string ParseAnalyzeEvaluate() => Evaluator.Evaluate(Analyzer.Analyze(parser, sql), null, Variant.Strict).Decision;
    [Benchmark] public string? Fingerprint() => parser.Fingerprint(sql).Fingerprint;
}
