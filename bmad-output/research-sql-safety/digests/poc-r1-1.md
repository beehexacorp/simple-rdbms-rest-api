# POC R1-1: PostgreSQL CRUD analyzer, strict evaluator and fingerprint allowlist

**Date:** 2026-12-11. **Source:** [poc-crud-analyzer](../poc-crud-analyzer/README.md). The POC ran offline in Release with .NET 8.0.34, Npgquery 1.2.0 and libpg_query 180006.

| # | Claim | Evidence file | Confidence |
|---|---|---|---|
| 1 | The strict evaluator reproduces all 18 `expected_profile_decision` values in conformance-cases.jsonl. | poc-crud-analyzer/results/conformance.json | High for these 18 cases. Broader correctness is untested. |
| 2 | The strict profile rejects 76.7% (1,306 / 1,702) of static HexaSync template SQL. For 1,247 of those statements, the only reason is `SQLS_INLINE_VALUE`. | results/templates.json (`strict`) | High (measured). The analyzer counts every `A_Const` as an inline value. |
| 3 | No static template SQL uses `$n` placeholders: 0 of 1,702. 1,299 statements contain literals. | results/templates.json | High |
| 4 | Relaxing literals cuts rejects to 3.5% (59). Indeterminate rises to 40.8% (695), driven by 730 statements whose function calls have unresolved effects. | results/templates.json (`relaxedLiterals`) | High (measured) |
| 5 | With an assumed list of pure built-in functions, 94.1% of templates become allow candidates. | results/templates.json (`relaxedLiteralsAndPureFunctions`) | Medium. The function list is an assumption, not catalog evidence. |
| 6 | The remaining real-template rejects are 52 multi-statement batches (mostly `BEGIN`/`COMMIT`), 14 with DDL, 3 unrestricted writes and 2 data-modifying CTEs. | results/templates.json | High |
| 7 | The 13 comparable `suspect`/`no_match` pattern expectations in technique-cases agree. 3 technique rows do not parse in PostgreSQL (`ENC-01`, `CLAUSE-02`, `MODE-02`). | results/technique.json | Medium, because there are few rows and `PAT-COMMENT-01` is heuristic. |
| 8 | The libpg_query fingerprint maps 1,696 templates to 1,158 fingerprints. 174 groups differ only in constants. | results/fingerprint.json | High |
| 9 | The fingerprint detected every parsed OR or UNION breakout splice: 992/992, 944/944 and 466/466. Benign value changes kept the same fingerprint: 996/996 and 947/947. | results/fingerprint.json | Medium. The mutations are synthetic. |
| 10 | The fingerprint misses comment truncation: only 86 of 502 `'x' --` variants changed. It also misses constant-only changes, such as `AND 1=1` vs `AND 1=2` and IN-list length. 20 of 90 research cases match a template fingerprint. | results/fingerprint.json | High for this corpus |
| 11 | Parse, analyze and evaluate takes p50 159 µs, p95 640 µs and p99 1.37 ms per statement on one thread. Parse alone takes p50 87.5 µs and fingerprint p50 42.7 µs. Latency correlates with input size: r = 0.82. | results/perf.json | High for this machine and corpus. It is not service latency. |
| 12 | BenchmarkDotNet mean for parse, analyze and evaluate is 136, 185 and 1,907 µs, with 16, 19 and 173 KB allocated per call for 114 B, 206 B and 2,126 B inputs. | results/bdn/results/SqlSafetyBench-report-github.md | High |
| 13 | Parallel load reaches about 37–46k statements per second on 20 cores. It allocates about 811 MB/s and spends 20.7% of time in GC (workstation GC). | results/counters.csv, results/perf.json | Medium, from a single run |
| 14 | Hot path: the native parse accounts for 27% of samples and `JsonDocument.Dispose` buffer zeroing for 13%. The POC's AST walk accounts for about 5%. | results/trace-topN.txt | Medium, from one 15 s sampled trace |
| 15 | The AST budgets were never reached on templates: maximum depth 18 and at most 675 nodes. | results/templates.json | High |
