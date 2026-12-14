using System.Security.Cryptography;
using System.Text;
using System.Text.Json.Nodes;
using BenchmarkDotNet.Attributes;
using BenchmarkDotNet.Columns;
using BenchmarkDotNet.Configs;
using BenchmarkDotNet.Running;
using Microsoft.SqlServer.TransactSql.ScriptDom;

BenchmarkRunner.Run<AnalyzerBench>(DefaultConfig.Instance.AddColumn(StatisticColumn.P95).AddColumn(StatisticColumn.Median), args);

[MemoryDiagnoser]
[SimpleJob(warmupCount: 5, iterationCount: 20)]
public class AnalyzerBench
{
    // small / median / large = shortest, median-length, longest of the 60 SQL Server template fixtures (bytes)
    [Params("small", "median", "large")] public string Size = "median";
    string sql = "";
    TSql160Parser parser = null!;

    [GlobalSetup]
    public void Setup()
    {
        var dir = Environment.GetEnvironmentVariable("CORPUS_DIR") ?? throw new InvalidOperationException("CORPUS_DIR");
        var items = new List<string>();
        foreach (var line in File.ReadLines(Path.Combine(dir, "manifest.jsonl")).Where(l => l.Trim().Length > 0))
        {
            var m = JsonNode.Parse(line)!;
            var b = File.ReadAllBytes(Path.Combine(dir, (string)m["file"]!)).AsSpan((int)m["startByte"]!, (int)m["lengthBytes"]!).ToArray();
            if (Convert.ToHexString(SHA256.HashData(b)).ToLowerInvariant() == (string)m["sha256"]!) items.Add(Encoding.UTF8.GetString(b));
        }
        items.Sort((a, b) => Encoding.UTF8.GetByteCount(a).CompareTo(Encoding.UTF8.GetByteCount(b)));
        sql = Size switch { "small" => items[0], "large" => items[^1], _ => items[items.Count / 2] };
        Console.WriteLine($"// {Size}: {Encoding.UTF8.GetByteCount(sql)} bytes");
        parser = new TSql160Parser(true);
    }

    [Benchmark] public object ParserConstruction() => new TSql160Parser(true);
    [Benchmark(Baseline = true)] public object ParseOnly_Reuse() => parser.Parse(new StringReader(sql), out _);
    [Benchmark] public object ParseOnly_NewParser() => new TSql160Parser(true).Parse(new StringReader(sql), out _);
    [Benchmark] public object ParseAnalyzeEvaluate_Reuse() => Evaluator.Evaluate(Analyzer.Analyze(parser, sql), null, LiteralMode.Strict);
    [Benchmark] public object ParseAnalyzeEvaluate_NewParser() => Evaluator.Evaluate(Analyzer.Analyze(new TSql160Parser(true), sql), null, LiteralMode.Strict);
    [Benchmark] public object? Fingerprint_Reuse() => Fingerprint.Compute(parser, sql);
}
