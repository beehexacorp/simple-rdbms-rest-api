# SQL Server POC digest r1-1: offline T-SQL CRUD analyzer

The SQL Server POC answers whether ScriptDom combined with the strict CRUD evaluator is feasible, correct and fast enough. The run on 2026-12-11 used ScriptDom 180.154.0 with `TSql160Parser` and QUOTED_IDENTIFIER ON, on .NET 8.0.34. The [POC README](../poc-mssql-analyzer/README.md) is the source.

## Findings

| # | Claim | Evidence file | Confidence |
|---|---|---|---|
| 1 | The ScriptDom analyzer and strict evaluator agree with 50/50 authored T-SQL cases (both decision and reasons). These cases cover DDL, SELECT INTO, EXEC and sp_executesql, xp_cmdshell, OPENROWSET and OPENQUERY, WAITFOR, stacked statements with and without `;`, GO, MERGE, OUTPUT INTO, a CTE with DELETE, UPDATE TOP without WHERE, tautologies, `N''`, brackets, QI ON and OFF, table hints, SET and DECLARE, and parameters versus literals. | poc-mssql-analyzer/results/cases.json | Medium, because the POC wrote the expected decisions |
| 2 | 3-valued constant folding detects `1=1`, `OR 1=1` and `NOT (NULL IS NOT NULL)` as an unrestricted write and does not flag `AND NULL = NULL`. | results/cases.json | High |
| 3 | The strict profile rejects 40 of 60 trusted SQL Server templates (67 %). It rejects 27 for multiple statements, mostly INSERT or UPDATE followed by `SELECT id`, and 22 for inline literals. Without binding evidence, 54 of 60 are not allowed. | results/corpus.json | High for this corpus |
| 4 | Position-based literal relaxation (TOP, OFFSET, function arguments, projection) changes 0 of 60 decisions. Removing the literal rule reduces rejects to 27, which is the multi-statement floor. | results/corpus.json | High |
| 5 | The literal-stripped AST fingerprint has no collisions across 60 templates. It keeps the benign shape across whitespace, comments, brackets and literal values, and changes for 7 of 7 injection variants. It accepts any literal value, so it cannot be used alone. | results/fingerprint.json | High for the tested variants |
| 6 | Parse latency is dominant: medians of 113 µs, 322 µs and 2.5 ms for 45 B, 180 B and 1,463 B templates. Analysis adds 3–10 %. Fingerprinting costs between 0.9× and 1.6× parse-only latency (median), depending on input size. Allocation is 39 to 347 KB per operation. | results/bdn/results/AnalyzerBench-report-github.md | Medium, because the host is shared and frequency-limited |
| 7 | ScriptDom throws about 59,000 internal exceptions per second under load (about 11 per operation). With workstation GC, 36 % of time is spent in GC. With 20 workers, throughput is 3,400 to 5,300 operations per second and CPU use reaches only 50 %. | results/counters-summary.json, results/trace-topN.txt | High |
| 8 | Parser construction costs about 30 ns and 24 B, so a per-request parser is cheap. A shared instance showed no divergences, but Microsoft does not document thread safety. Use one instance per call or per thread. | results/bdn, results/perf.json | Medium |
| 9 | `QUOTED_IDENTIFIER` changes the classification of `"x"`, so the parser mode must match the session. T-SQL `@name` placeholders are named and indistinguishable from variables, unlike PostgreSQL positional `$n`. | results/cases.json | High |
| 10 | Generic, non-T-SQL syntax such as `ADD COLUMN`, `LIMIT`, `WHERE FALSE` and `TRUNCATE x` fails to parse and gives indeterminate, not a DDL reject. In the injection repository, 26 of 90 cases are applicable; the technique and conformance cases are PostgreSQL or MySQL only. | results/injections.json | High |

## Not verified

The POC did not run a live SQL Server or check SqlClient (Microsoft.Data.SqlClient) parameter binding or server-side parsing. Trigger and UDF effects were not checked. The production SQL Server version is unknown, so the parser revision is assumed. Server GC was not tested.
