# SQL Server (T-SQL) CRUD analyzer: offline proof of concept

**Answer.** A .NET 8 analyzer built on `Microsoft.SqlServer.TransactSql.ScriptDom` 180.154.0 (`TSql160Parser`, `initialQuotedIdentifiers=true`) with the strict CRUD evaluator is **feasible and correct on the cases tested**: 50/50 authored T-SQL cases agree with the expected profile decision. It is **slower than expected**: parse cost dominates, at about 0.11 ms (45 B), 0.32 ms (180 B) and 2.5 ms (1,463 B) per template. ScriptDom throws about 11 internal exceptions per analyzed text. The strict profile **rejects 40/60 (67 %) of trusted SQL Server templates**. Of these, 27 contain multiple statements (`INSERT ...; SELECT id`) and 22 contain inline literals. Relaxing literals only in TOP/OFFSET, function-argument and projection positions changed **0** decisions. A literal-stripped AST fingerprint separated all 60 templates and 12/12 benign and injected variants as expected.

Status: offline research only. No database connection, SqlClient binding or server execution was performed. Product code under `src/` was not modified.

## Environment

| Item | Value |
|---|---|
| Timestamp | 2026-12-11 (UTC, see `results/env.json`) |
| OS / container | Fedora Linux 42 container, Linux 5.15, x64 |
| CPU | Intel Xeon Gold 6133 @ 2.50 GHz (BenchmarkDotNet reported a 1.00 GHz max, so the host is shared and frequency-limited). The process sees 20 logical cores. |
| Runtime / SDK | .NET 8.0.34, SDK 8.0.428 (`global.json`), Release, workstation GC, TieredPGO |
| Parser package | Microsoft.SqlServer.TransactSql.ScriptDom **180.154.0** (latest cached, assembly 18.0.0.0, informational 18.0.154.0+bbfdd03c). It also ships TSql170Parser and TSql180Parser. |
| Benchmark / diagnostics | BenchmarkDotNet 0.15.8, dotnet-counters and dotnet-trace 10.0.750501 (already installed as global tools) |
| Repo driver (context only) | `SQLServerDataHelper.cs` imports both `System.Data.SqlClient` and `Microsoft.Data.SqlClient` and builds connections with **Microsoft.Data.SqlClient**. It uses named `@name` parameters through Dapper. |

## Reproduce

```sh
cd research-sql-safety/poc-mssql-analyzer
dotnet build -c Release && dotnet bin/Release/net8.0/Probe.dll          # cases, corpus, injections, fingerprint, Stopwatch perf -> results/*.json
dotnet bin/Release/net8.0/Probe.dll --load 40 &                          # parallel load; prints PID
dotnet-counters collect -p <PID> --counters System.Runtime --format csv -o counters.csv
dotnet-trace collect -p <PID> --profile dotnet-sampled-thread-time --duration 00:00:00:10 -o t.nettrace && dotnet-trace report t.nettrace topN -n 25 --inclusive
cd bench && CORPUS_DIR=$(realpath ../../../corpus/sql-server) dotnet run -c Release -- --filter '*' --artifacts ../results/bdn
```

Files: `Program.cs` (driver), `Analyzer.cs` (analyzer, folding, evaluator, fingerprint; shared with the benchmark project), `cases.jsonl` (50 cases labelled `authored-by-POC`), `bench/` (BenchmarkDotNet), `results/`.

## Algorithm

1. Parse with `TSql160Parser(initialQuotedIdentifiers)`. A parse error produces `indeterminate` + `SQLS_UNKNOWN_COVERAGE`, following the profile rule that a failed parse gives unknown coverage. Strict consumers reject that outcome.
2. Inspect the full script: `TSqlScript.Batches[*].Statements`, where `GO` creates separate batches. A `TSqlFragmentVisitor` visits every node of each root and records the following:
   - Root and nested statements. Roots outside SELECT, INSERT, UPDATE and DELETE produce `NONCRUD`. `Create*`, `Alter*` and `Drop*` produce `DDL`. MERGE, TRUNCATE, EXEC, SET, DECLARE, IF, GRANT, BEGIN TRAN and WAITFOR are non-CRUD.
   - `SelectStatement.Into` produces `DDL`. `OutputIntoClause` produces a nested-write effect. `ExecuteSpecification`, including `INSERT ... EXEC`, produces `NONCRUD`.
   - Every `TableHint`, including NOLOCK, produces `PROHIBITED_EFFECT` because it is a locking or isolation effect.
   - OPENROWSET, OPENQUERY, OPENDATASOURCE, BULK and four-part linked-server names produce external I/O.
   - A `FunctionCall` outside a built-in allowlist, a schema-qualified UDF or a table-valued function produces `UNKNOWN_COVERAGE`.
   - The visitor records `VariableReference` placeholders and literals by position. Literals inside data types, as well as NULL, DEFAULT and MAX, are not values.
   - UPDATE or DELETE without WHERE, or with a WHERE that folds to TRUE, is unrestricted. The fold uses 3-valued logic with True, False, Null and Var values. For example, `NOT (NULL IS NOT NULL)` is TRUE and `NULL = NULL` is Null.
   - A TRUE disjunct in a SELECT WHERE produces `PATTERN_MATCH`.
3. The evaluator is pure, applies reject > indeterminate > allow_candidate and keeps all reasons. Binding is verified, unbound or unverified only from case-supplied names. With no placeholders, the status is `no_runtime_slots`.
4. The fingerprint process replaces non-NULL literals with `?`, removes identifier quotes and lowercases identifiers, which assumes a case-insensitive collation. It then runs `Sql160ScriptGenerator` with uppercase keywords, which also drops comments and whitespace, and hashes the result with SHA-256 (first 16 hex characters).

## Results

### Authored cases (`results/cases.json`)

| Metric | Value |
|---|---|
| Cases | 50, all labelled `authored-by-POC` |
| Decision agreement and expected reasons ⊆ actual | **50/50**, mismatches: none |
| Quoted identifier | `SELECT "name" ...` is an identifier with QI ON (`allow_candidate`) and an inline string with QI OFF (`reject`). Analysis must use the session's actual QI setting. |

Agreement shows only internal consistency: the same author wrote the expectations and the rules.

### Trusted template corpus (60 SQL Server fixtures, 0 SHA-256 failures) (`results/corpus.json`)

| Variant | allow_candidate | indeterminate | reject | False-reject rate |
|---|---:|---:|---:|---:|
| strict, no binding evidence | 6 | 14 | 40 | 67 % (90 % non-allow) |
| relaxed literals (TOP, OFFSET, function arg, projection) | 6 | 14 | 40 | 67 % |
| no literal rule | 19 | 14 | 27 | 45 % |
| strict, every `@p` assumed bound | 20 | 0 | 40 | 67 % |

| Reject driver (strict, binding assumed) | Templates |
|---|---:|
| `SQLS_MULTISTATEMENT` (any) | 27, including 18 with no other reject reason. Shapes: INSERT+SELECT 15, UPDATE+SELECT 11, INSERT+INSERT+SELECT 1. |
| `SQLS_INLINE_VALUE` (any) | 22, including 13 with no other reject reason. Literals in strict positions: 46 integers and 23 strings. Literals in relaxable positions: 33 strings and 5 integers. |
| DDL, effects, hints, unknown functions | 0 |
| `SQLS_BINDING_UNVERIFIED` | 39 without binding evidence |

Every template with a relaxable literal also has a literal in WHERE, SET or VALUES, so position-based relaxation does not help. Multi-statement "write then read back id" is the main T-SQL product pattern, and the strict profile rejects it.

### Injection repository applicability (`results/injections.json`)

| File | Total | Applicable (generic or T-SQL) | Not applicable |
|---|---:|---:|---|
| corpus.jsonl | 32 | 26 | postgresql 5, mysql 1 |
| technique-cases.jsonl | 40 | 0 | postgresql 34, mysql 5, mariadb 1 |
| conformance-cases.jsonl | 18 | 0 | postgresql 18 |

The 26 applicable cases produced 19 reject, 4 indeterminate and 3 allow_candidate decisions. The indeterminate cases are generic syntax that T-SQL does not accept: `TRUNCATE users`, `LIMIT`, `ADD COLUMN` and `WHERE FALSE`. As a result, `ALTER TABLE ... ADD COLUMN` is **not** classified as DDL, only as unknown coverage. The allowed cases are two static UNION queries and `SELECT "DROP" FROM users` with QI ON, where `"DROP"` is an identifier.

### Fingerprint (`results/fingerprint.json`)

| Metric | Value |
|---|---|
| Templates fingerprinted / distinct fingerprints | 60 / 60 (no collisions; the fixtures are already distinct samples) |
| Variants that keep the benign fingerprint (whitespace, case, comment, brackets, a different literal value) | 5/5 same |
| Injection variants that change it (OR 1=1, `'a'='a'`, UNION, `; DROP`, `; WAITFOR`, parameter→literal, `--` truncation, `; EXEC xp_cmdshell`) | 7/7 differ |

A fingerprint allowlist accepts any literal **value** in a known template shape. It must therefore be combined with the literal rule or binding evidence, not used alone.

## Performance

### Measurement contract

| Field | Value |
|---|---|
| Operations | (a) `new TSql160Parser(true)`; (b) parse only; (c) parse + visit + evaluate; (d) fingerprint (parse + strip + generate + SHA-256); each with a reused parser or a new parser per call |
| Metric / unit | Latency per call in ns or µs (mean, median = p50, P95); allocated bytes per call; throughput in ops/s; System.Runtime counters |
| Workload | BenchmarkDotNet inputs: shortest, median-length and longest template (45 B, 180 B, 1,463 B), prepared in GlobalSetup. Stopwatch and load runs: 60 templates + 50 authored cases = 110 texts, round-robin. |
| Concurrency | Single thread (BenchmarkDotNet, Stopwatch). The load run uses `Parallel.For` on 20 workers with a ThreadLocal parser per thread. |
| Warm-up / samples | BenchmarkDotNet: 5 warm-up + 20 measured iterations per benchmark. Stopwatch: 20 warm-up passes, then 200 × 110 = 22,000 samples. Load: 40 s, with counters sampled every 1 s. |
| Baseline | `ParseOnly_Reuse`. No production baseline or acceptance threshold was supplied. |
| Environment | See the environment table. The host is shared and frequency-limited, and BenchmarkDotNet flagged multimodal distributions. |

### BenchmarkDotNet (`results/bdn/results/AnalyzerBench-report-github.md`)

| Operation | small 45 B median / P95 | median 180 B median / P95 | large 1,463 B median / P95 | Allocated (S / M / L) |
|---|---|---|---|---|
| Parser construction | 29 ns / 37 ns | 31 / 33 ns | 36 / 38 ns | 24 B |
| Parse only, reused parser | 113 / 124 µs | 322 / 404 µs | 2,497 / 2,753 µs | 39 / 54 / 200 KB |
| Parse only, new parser | 107 / 111 µs | 307 / 356 µs | 3,526 / 3,555 µs | same |
| Parse + analyze + evaluate, reused parser | 116 / 123 µs | 316 / 373 µs | 3,006 / 3,496 µs | 41 / 58 / 212 KB |
| Parse + analyze + evaluate, new parser | 123 / 131 µs | 340 / 427 µs | 3,530 / 3,696 µs | same + 24 B |
| Fingerprint, reused parser | 180 / 206 µs | 434 / 504 µs | 2,880 / 3,034 µs | 50 / 77 / 347 KB |

Parser construction costs about 30 ns and 24 B, so reusing a parser has **no material benefit**. The large-input differences are within noise because BenchmarkDotNet reported bimodal distributions. Analyzer and evaluator overhead above parsing is about 3–10 %.

### Stopwatch over 110 texts (`results/perf.json`, 22,000 samples each)

| Operation | p50 | p95 | p99 | Allocated per op |
|---|---:|---:|---:|---:|
| Parse only | 153 µs | 1,729 µs | 2,671 µs | 55 KB |
| Parse + analyze + evaluate | 170 µs | 1,816 µs | 3,219 µs | 58 KB |
| Fingerprint | 206 µs | 1,997 µs | 3,547 µs | 76 KB |

### Throughput and runtime counters (`results/perf.json`, `results/counters-summary.json`, `results/trace-topN.txt`)

| Mode (one op = analyze + evaluate + fingerprint, 2 parses) | ops/s | Fingerprint divergence from the single-thread reference |
|---|---:|---:|
| Single thread | 762 | 0 |
| Parallel, parser per thread (20 workers) | 3,413 (5,219 in the 40 s load run) | 0 |
| Parallel, one shared parser instance | 5,344 | 0 |

| Counter over the 40 s load (median per 1 s sample) | Value |
|---|---|
| CPU usage | 50 % of 20 cores (max 76 %) |
| **Exception count** | **59,275 /s**, about 11 per op. ScriptDom ANTLR backtracking uses exceptions internally. |
| % time in GC | 36.5 %; GC pause 516 ms/s; gen0 68/s, gen1 34/s, gen2 0 |
| Allocation rate | 857 MB/s; GC heap 3.4 MB; working set 99 MB |
| Lock contention | 0 /s (max 26) |

The CPU-sampled trace (10 s) shows `TSql160Parser.Parse` in 49 % of samples inclusive. The top exclusive frames are `antlr.Parser.match` (41.9 %, which includes exception dispatch) and `ArrayList.RemoveRange` (16.8 %, lexer token buffer). The analyzer visitor has negligible exclusive cost. Scaling is limited by exception handling and workstation-GC pauses. Server GC was not tested.

Thread safety: Microsoft does not document `TSqlParser` as thread-safe. A shared instance gave 0 divergences in about 33,000 parallel ops, which is empirical evidence only. Use one instance per call or per thread; construction costs about 30 ns.

## Observations for the algorithm and driver

- T-SQL placeholders are **named `@name` variables**. They are indistinguishable in the AST from local variables, such as those created by `DECLARE` or `sp_executesql` parameters. PostgreSQL uses positional `$n`. Binding evidence must map names and normalize the `@` prefix. A case-insensitive comparison is an assumption based on server collation. A stray `@x` and a bound parameter look the same without binding evidence.
- Statement separation does not need a `;`. ScriptDom splits `SELECT ... DELETE ...` into two statements, and `GO` produces separate batches. `GO` is a client tool convention, so SqlClient would send `GO` to the server, where it fails.
- `QUOTED_IDENTIFIER` changes what `"x"` means. The parser mode must match the session, which defaults to ON in SqlClient. `SET QUOTED_IDENTIFIER` inside the text is rejected as non-CRUD.
- MERGE and `OUTPUT INTO` are writes outside the four allowed roots. SELECT INTO is DDL. A CTE cannot contain DML in T-SQL, so `WITH ... DELETE` is a single root.
- Non-T-SQL text is unknown coverage, not a proven prohibition. An optional lexical DDL pre-scan could produce reject reasons earlier, but the strict consumer already rejects indeterminate results.

## Limitations

- No live SQL Server, SqlClient parameter binding, server parse (`SET PARSEONLY` or `sys.dm_exec_describe_first_result_set`) or trigger and UDF effect check was performed. The parser version (160) was chosen without a known production server version.
- The POC authored the expected decisions. Agreement is internal consistency, not independent qualification.
- Template corpus fixtures are redacted (`'fixture'` strings). Their literal counts reflect the sources but not their values.
- The built-in function allowlist is hand-written. Global variables (`@@x`) and query hints (`OPTION(...)`) are recorded but not evaluated. Literal position relaxation uses a simple context stack.
- Performance was measured on a shared, frequency-limited container. Percentiles describe this sample population only, not production. Workstation GC was used, and the trace file was not retained.
