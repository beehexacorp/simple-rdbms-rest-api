# PostgreSQL CRUD analyzer and strict evaluator POC (R1)

**Status:** offline research POC, 2026-12-11. No database connection. No product code changed.

## Answer

| Question | Result | Evidence |
|---|---|---|
| Is the analyzer and evaluator feasible with Npgquery 1.2.0 (libpg_query 18.6)? | ✅ Yes. A JSON AST walk of about 300 lines covers the decision table. | `Analyzer.cs`, `results/conformance.json` |
| Does it match the spec's conformance cases? | ✅ 18 of 18 `expected_profile_decision` values agree. | `results/conformance.json` |
| Does the strict profile work on trusted HexaSync templates? | ❌ It rejects **76.7%** (1,306 of 1,702) of static template SQL. For **1,247** of those statements, the only reason is `SQLS_INLINE_VALUE`. | `results/templates.json` |
| If literals were relaxed? | ⚠️ Rejects fall to 3.5% (59). Indeterminate rises to 40.8% (695) because 730 statements call functions with unresolved effects. With an assumed list of pure built-in functions, 94.1% would be allow candidates. | `results/templates.json` |
| Is it fast enough? | ✅ For one statement on one thread: p50 159 µs, p95 640 µs and p99 1.37 ms for parse, analyze and evaluate. Mean time was 136 µs for a 114 B statement, 185 µs for 206 B and 1.9 ms for 2,126 B. | `results/perf.json`, `results/bdn/` |
| Can a fingerprint allowlist replace the evaluator? | ⚠️ Only as a complement. It caught 100% of the OR and UNION breakouts that parsed, but missed 429 of 502 comment-truncation mutations. It cannot see constant-only changes. | `results/fingerprint.json` |

## What was built

| File | Purpose |
|---|---|
| `Analyzer.cs` | Contains the `Analyzer`, which walks the JSON AST iteratively with budgets of 200,000 nodes and depth 1,000. `Fold` applies SQL three-valued constant folding. `Evaluator` is a pure decision function: reject, then indeterminate, then `allow_candidate`. Reasons are `SQLS_*:detail`. |
| `Program.cs` | Runs the conformance, technique and injection-corpus inputs, the template corpus with 3 policy variants, the fingerprint experiment and a Stopwatch latency harness. Mode `--parallel-load N` runs parallel load for diagnostics. |
| `bench/` | BenchmarkDotNet 0.14.0 project with `MemoryDiagnoser`. It shares `Analyzer.cs` and prepares inputs in `GlobalSetup`. |
| `results/*.json` | Raw outputs: `conformance`, `technique`, `injection-corpus`, `templates`, `fingerprint`, `perf`, `env`. |
| `results/bdn/results/` | BenchmarkDotNet reports. |
| `results/counters.csv`, `results/trace-topN.txt` | `dotnet-counters` and `dotnet-trace` output. |

Evaluator rules implemented:

- DDL anywhere: `Create*`, `Alter*` and `Drop*` nodes, `RenameStmt`, `IndexStmt`, `SELECT INTO`, and similar nodes.
- Non-CRUD node types: `TRUNCATE`, `DO`, transaction statements, `COPY`, and similar nodes.
- Prohibited effects: nested `INSERT`, `UPDATE`, `DELETE` and `MERGE`, plus `FOR UPDATE` and other locking clauses.
- Batch shape: empty batches and multiple statements.
- Inline values: every `A_Const` except a token-verified `LIMIT ALL`.
- Binding:
  - An evidence inventory with `complete` binding reports each missing ordinal as `UNBOUND`.
  - Without that inventory, any placeholder produces `BINDING_UNVERIFIED`.
  - With no placeholder and no literal, the status is `no_runtime_slots`.
- Write predicate: absent, always true, never true, conditional or unresolved.
- Coverage: an unmapped node, an unmapped root, an upsert or a root `MERGE` produces `UNKNOWN_COVERAGE`.
- Functions: any `FuncCall` produces `UNKNOWN_COVERAGE:function_effect_unresolved`.
- Pattern signals: `PAT-BOOL-01`, `PAT-STACK-01`, `PAT-TIME-01`, `PAT-DYNAMIC-01` and `PAT-COMMENT-01`. `PAT-COMMENT-01` is a heuristic: DDL plus `/*`. A pattern signal is a suspicion and never changes the decision.

## Results

### Conformance (18 cases with `binding_fixture`)

| Metric | Value |
|---|---|
| Agreement with `expected_profile_decision` | **18 / 18** |
| Mismatches | none |

The catalog fixture is not used. `crud-01` and `crud-06` reach `allow_candidate` without catalog evidence, so the POC does not enforce the catalog requirement.

### Technique (40) and injection corpus (32), no binding evidence

| Set | reject | indeterminate | allow_candidate | Pattern signal agreement |
|---|---:|---:|---:|---|
| technique-cases | 24 | 10 | 6 | 13 / 13 comparable `suspect`/`no_match` rows |
| corpus | 29 | 0 | 3 | not applicable (the corpus has free-text `expected` values) |

Observations:

- 3 technique rows fail to parse in PostgreSQL: `ENC-01` with MySQL `CHAR(...)`, `CLAUSE-02` with `INTO OUTFILE`, and `MODE-02` with a backslash escape. These rows become indeterminate as `parse_rejected`.
- `UNION-01`, `ID-01`, `MODE-01` and `LIMIT-02` become allow candidates. They are static shapes. Their expectations require template or provenance evidence that the POC does not model.
- `NEST-02` is rejected only because of `SELECT 1` inside `EXISTS`.

### Trusted template corpus

Scope: 1,702 `server_sql` rows, 0 SHA-256 failures and 6 parser rejections.

| Variant | reject | indeterminate | allow_candidate |
|---|---:|---:|---:|
| Strict (empty literal allowlist) | **1,306 (76.7%)** | 28 (1.6%) | 368 (21.6%) |
| Literals relaxed | 59 (3.5%) | 695 (40.8%) | 948 (55.7%) |
| Literals relaxed and assumed-pure function list | 59 (3.5%) | 41 (2.4%) | 1,602 (94.1%) |

Strict rejects by reason combination:

| Reason combination | Statements |
|---|---:|
| `INLINE_VALUE` only | 1,247 |
| `INLINE_VALUE` + `MULTISTATEMENT` | 38 |
| DDL / non-CRUD / multistatement combinations | 14 |
| `INLINE_VALUE` + `UNRESTRICTED_WRITE` | 3 |
| `INLINE_VALUE` + `PROHIBITED_EFFECT` (data-modifying CTE) | 2 |
| `EMPTY_BATCH` | 1 |

Corpus facts:

- Literals:
  - **0** statements contain a `$n` placeholder.
  - 1,299 of 1,702 contain at least one literal.
  - Literal counts by kind: 3,526 string, 2,311 integer, 43 NULL, 42 boolean and 7 float.
- Batches and roots:
  - 52 statements are multi-statement batches. Most contain `BEGIN` and `COMMIT`. There are 48 `TransactionStmt` roots.
  - The corpus has 26 `ALTER TABLE` roots and 22 `RENAME` roots.
- Functions: the most frequent are `to_char` (347), `to_timestamp` (168), `upper` (128), `lower` (98) and `now` (53).
- Unmapped nodes: `AlterTableCmd`, `ColumnDef` and `DefElem`. They occur only inside statements that are already DDL or `DO`.
- Size: the largest AST has 675 nodes and the maximum depth is 18. The node and depth budgets were never reached.

### Fingerprint allowlist (libpg_query `pg_query_fingerprint` through `Parser.Fingerprint`)

| Measure | Value |
|---|---|
| Template statements → distinct fingerprints | 1,696 → **1,158** |
| Collision groups | 174 groups of identical structure with different constants. They cover 712 statements. The largest group has 50. |
| Benign value change (integer / string) | 996 / 996 and 947 / 947 keep the same fingerprint, so the allowlist accepts them |
| `integer` → `1 OR 1=1` | 992 / 992 parsed variants changed. 0 landed in the allowlist. |
| String breakout `'x' OR 'a'='a'` | 944 / 944 changed and 0 landed in the allowlist |
| String breakout `'x' UNION SELECT NULL` | 466 / 466 parsed variants changed |
| Appended `; DROP TABLE t` | 1,681 / 1,696 changed. 15 were unchanged because the template ends in a line comment. |
| String breakout `'x' --` (comment truncation) | **86 / 502** changed. **429** fingerprints already exist in the template allowlist. |
| `AND 1=1` vs `AND 1=2` (blind) | same fingerprint |
| `IN (1,2)` vs `IN (1,2,3)` | same fingerprint (lists are collapsed) |
| Research cases whose fingerprint is in the template allowlist | 20 of 90. Examples are `SELECT 1`, `SELECT '...'` and `CAST('invalid' AS INTEGER)`. |

## Performance

### Measurement contract

| Item | Value |
|---|---|
| Operations | (1) `Parser.Parse` to `JsonDocument`; (2) parse, `Analyzer.Analyze` and `Evaluator.Evaluate` with the strict profile; (3) `Parser.Fingerprint` |
| Metrics and units | Per-call latency (µs) for p50, p95 and p99 over every statement. BDN mean and median per call (µs). Managed allocated bytes per call. Throughput in statements per second. |
| Workload | 1,696 parseable HexaSync template statements, 17–10,720 B with a median of 206 B. BDN inputs are the 10th, 50th and 99th size percentiles: 114 B, 206 B and 2,126 B. |
| Concurrency | Harness: 1 thread. Throughput: 1 thread, then `Parallel.ForEach` with one `Parser` per thread. |
| Warm-up and samples | Harness: 2 full passes for warm-up, then 7 timed calls per statement, for 11,872 samples per operation. BDN uses its default job: pilot, warm-up and its own iteration count. |
| Environment | Fedora Linux 42 container, Intel Xeon Gold 6133 at 2.50 GHz with 80 logical cores on the host. `Environment.ProcessorCount` is 20 because of the container limit. The runtime is .NET 8.0.34 from SDK 8.0.428, Release, workstation concurrent GC. Packages: Npgquery 1.2.0 (libpg_query 180006) and BenchmarkDotNet 0.14.0. Tools: dotnet-counters 10.0.750501 and dotnet-trace 10.0.750501. The tools were already installed. |
| Baseline | `ParseOnly` is the BDN baseline (ratio 1.00). There is no prior implementation. |
| Acceptance threshold | None was defined. The numbers below are descriptive. |
| Timestamp | 2026-12-11 UTC (`results/env.json`) |

### Harness percentiles (single thread, all 1,696 statements)

| Operation | p50 µs | p95 µs | p99 µs | Managed bytes per call | 1-thread stmt/s | Parallel stmt/s | Pearson r(size, median µs) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Parse only | 87.5 | 376 | 735 | 5,364 | 7,626 | 64,927 | 0.83 |
| Parse, analyze and evaluate | 159 | 640 | 1,374 | 21,514 | 4,095 | 45,786 | 0.82 |
| Fingerprint | 42.7 | 231 | 478 | 913 | 11,682 | 72,675 | 0.75 |

### BenchmarkDotNet (mean µs and allocated bytes per operation)

| Input | ParseOnly | ParseAnalyzeEvaluate | Fingerprint |
|---|---|---|---|
| small, 114 B | 60.4 µs / 2,896 B | 136.1 µs / 15,970 B | 39.6 µs / 472 B |
| median, 206 B | 97.7 µs / 4,410 B | 184.7 µs / 19,652 B | 70.3 µs / 648 B |
| large, 2,126 B | 900.7 µs / 41,833 B | 1,906.8 µs / 177,102 B | 831.3 µs (median 721) / 4,489 B |

### Parallel load diagnostics (parse, analyze and evaluate)

The run used `--parallel-load` for 40 s. `dotnet-counters` sampled System.Runtime every 2 s for 30 s, producing 15 samples. The load processed 36,825 statements per second.

| Counter | Mean | Max |
|---|---:|---:|
| CPU usage | 65.6% | 75.7% |
| Allocation rate | about 811 MB/s | about 894 MB/s |
| GC heap size | 24.0 MB | 31.8 MB |
| Gen0 / Gen1 / Gen2 per 2 s | 120.5 / 1.3 / 0.5 | 133 / 9 / 3 |
| % time in GC | 20.7% | 40.0% |
| GC pause time | 767 ms per 2 s | 950 ms per 2 s |
| Working set | 121 MB | 128 MB |

`dotnet-trace` collected 15 s of the `dotnet-sampled-thread-time` profile under the same load. The `.nettrace` file was deleted and is not in git. Top exclusive frames (`results/trace-topN.txt`):

| Frame | Exclusive |
|---|---:|
| Thread pool idle wait (`LowLevelLifoSemaphore.WaitNative`) | 36.9% |
| Native libpg_query call (`Parser.ExecuteNativeOperation`) | 27.3% |
| `Buffer._ZeroMemory` under `JsonDocument.Dispose`, which clears pooled buffers | 12.8% |
| `Buffer._Memmove` | 5.4% |
| `Analyzer.Analyze`, the POC's own walk | 4.9% |
| `JsonDocument.Parse` (inclusive) | 7.5% |

Interpretation:

- The analyzer's own logic is small.
- Cost comes mainly from the native parse, the JSON round-trip and its buffer clearing and copying, and GC.
- Parallel scaling is about 11× on 20 allowed cores and is limited by GC (about 20% of time in GC on a workstation GC).
- A typed protobuf AST or a server GC configuration are the obvious levers. Neither was measured.

## Reproduce

```bash
cd /config/feats/sql-safety/simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-crud-analyzer
dotnet build -c Release
dotnet bin/Release/net8.0/Probe.dll /config/feats/sql-safety/simple-rdbms-rest-api \
  /config/feats/sql-safety/simple-rdbms-rest-api/bmad-output/corpus results          # about 20 s
(cd bench && dotnet run -c Release -- --filter '*' --artifacts ../results/bdn)                  # about 7 min
# diagnostics
dotnet bin/Release/net8.0/Probe.dll <repo> <corpus> results --parallel-load 40 &               # prints pid
dotnet-counters collect -p <pid> --counters System.Runtime --refresh-interval 2 --format csv -o results/counters.csv --duration 00:00:30
dotnet-trace collect -p <pid> --profile dotnet-sampled-thread-time --duration 00:00:00:15 -o /tmp/load.nettrace
dotnet-trace report /tmp/load.nettrace topN -n 25
```

## Limitations

- **A microbenchmark is not service p95.** These numbers cover in-process analysis only. They exclude HTTP, binding resolution, catalog lookup, and the database. The harness percentiles describe this corpus and this machine.
- Allocation figures cover managed memory only. libpg_query native memory is not counted.
- Parallel throughput and counter values are from one 30–40 s run each, with no repetition. The `dotnet-trace` collection adds overhead.
- The POC has no catalog or effect closure. Every function call is unresolved. The pure-function list in variant 3 is an **assumption** for measurement, not a catalog fact.
- Other gaps in the profile implementation:
  - `LIMIT ALL` token evidence is implemented but not exercised by any test case.
  - Volatile functions and row-count bounds are not modeled.
  - `MERGE` and upsert only produce unknown coverage.
- Constant folding handles booleans, `=`, `<>`, `<`, `>`, `<=` and `>=` on numbers, string equality, `IS [NOT] NULL` and bool casts. Anything else is unknown. String ordering is treated as unknown because it depends on collation.
- Fingerprint mutations are synthetic text splices at the first literal. They do not represent a real attacker distribution. The allowlist is built from the same corpus that was mutated.
- The pattern signals are minimal. `PAT-COMMENT-01` is a crude heuristic, and agreement is measured on only 13 rows.
- The conformance agreement covers 18 hand-written cases. It does not prove broader correctness.
