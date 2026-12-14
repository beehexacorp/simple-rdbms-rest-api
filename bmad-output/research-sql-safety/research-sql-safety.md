---
title: 'Technical research: SQL Analysis capability, algorithms and POC (PostgreSQL, SQL Server, SAP SQL Anywhere)'
type: 'technical'
topic: 'SQL dialect analysis and injection detection'
decision: 'Choose the parser, analysis algorithms and policy boundary for standalone .NET 8 SQL Analysis adapters, and the acceptance facts epics and stories must carry'
source: 'native run 2026-12-10, deepen 2026-12-11 (3 web rounds, 2 offline POCs, 1 source-and-concurrency verification)'
status: complete
preset: 'deep'
validation: 'normal'
created: '2026-12-10'
updated: '2026-12-11'
claims_verified: 17
claims_unverified: 2
---

# Technical research: SQL Analysis capability, algorithms and POC

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

**Decision this research serves:** which parser, analysis algorithm and policy boundary the SQL Analysis adapters use, and which measured facts the PostgreSQL, SQL Server and SAP SQL Anywhere epics must carry as acceptance criteria.

## Executive summary

Build per-dialect offline analyzers on the native or vendor parser, walk the complete AST, and evaluate the strict CRUD profile as a pure function. Both POCs show this is feasible and fast enough for a REST request path. [201][204][301][302]

| Finding | Evidence | Consequence |
|---|---|---|
| ✅ The strict evaluator produces the specified decisions | PostgreSQL 18/18 conformance cases; SQL Server 50/50 POC-authored cases [201][301] | Keep the decision table and reason codes as the shared contract. |
| ⚠️ The strict profile rejects most real HexaSync templates | PostgreSQL 76.7% (1,306/1,702), 1,247 only for inline literals; SQL Server 67% (40/60), mostly "write then `SELECT id`" batches and literals [202][301] | User decision 2026-12-11: keep strict. Templates are reference input only and need no change in this phase. Report the template outcome as measured data, not as a gate. |
| ✅ Latency and concurrency fit a request path | PostgreSQL p50 159 µs / p95 640 µs / p99 1.37 ms; ScriptDom 116 µs–3.0 ms by size on a 1 GHz-limited host; both parsers verified safe as singletons [204][302][401][402] | Use one parser per process; no lock. The analyzer walk is ~5% of cost. Size and AST budgets matter more than algorithm choice. |
| ⚠️ Execution can change the SQL after analysis | Dapper replaces `{=name}` with numeric/bool literals on the current REST API path; SqlClient sends the full text as one batch [404][405] | REST adoption must analyze the final command text or reject `{=`, and must block multi-statement batches itself. |

Biggest caveat: no measurement is service-level latency, and no live engine or driver binding was exercised in this deepen. Engine qualification stays a separate release gate per dialect.

## 1. Algorithms

| Question | Recommendation | Confidence |
|---|---|---|
| Injection evidence | Structural validation: compare the request AST with the intended template; only placeholders may carry runtime values. Use signature libraries such as libinjection as advisory only. Use the fingerprint as a cache or grouping key. [1][2][3][4] | 🟡 Published performance and zero-FP claims are self-reported [103] |
| Always-true write predicate | Constant folding under SQL three-valued logic; anything not folded is `unknown` → indeterminate. Use SMT tools only offline. General predicate equivalence is undecidable; SQLSolver and VeriEQL prove only a subset. [5][6][104] | 🟡 No dedicated detector exists; this is a design inference |
| Effect closure | Walk every node; unmapped node types → unknown coverage. Data-modifying CTEs run even when unreferenced. Function volatility labels are not enforced, so functions need a versioned allowlist. [7][8] | ✅ |
| Parser for a bounded dialect (SAP SQL Anywhere) | Recursive descent plus Pratt expressions over a closed grammar, with depth and length budgets, grammar-based generation and engine differential tests. [9] | 🟡 No SQL Anywhere-specific source |

## 2. POC: PostgreSQL 18.6 (Npgquery 1.2.0, libpg_query 18.1.0)

Source: [poc-crud-analyzer/README.md](poc-crud-analyzer/README.md). Environment: Fedora 42 container, x64, 20 cores, .NET 8.0.34, Release, workstation GC.

| Measure | Result |
|---|---|
| Conformance (18) / technique (40) / injection corpus (32) | 18/18 agree · 24 reject, 10 indeterminate, 6 allow · 29 reject, 3 allow |
| Static templates (1,702) strict | 76.7% reject · 1.6% indeterminate · 21.6% allow |
| Literals relaxed / + function allowlist | 3.5% reject, 40.8% indeterminate (730 from function calls) / 94.1% allow |
| Remaining rejects with literals relaxed (59) | 52 multi-statement (mostly `BEGIN`/`COMMIT`), 14 definition effects, 3 unrestricted writes, 2 data-modifying CTEs |
| Latency, one thread | Parse 87.5/376/735 µs · full analysis 159/640/1,370 µs · fingerprint 42.7/231/478 µs (p50/p95/p99) |
| Allocation per call | 5.4 KB parse · 21.5 KB full · 0.9 KB fingerprint (managed only) |
| Parallel, 20 cores | ~37–46k statements/s, ~811 MB/s allocation, ~20.7% GC time; native parse 27% of samples, JSON buffer clearing 13%, analyzer walk ~5% |
| Fingerprint (1,696 → 1,158 groups) | Detects OR/UNION/stacked breakouts; misses `'x' --` truncation (429/502 still match a template) and constant-only changes (`AND 1=1` vs `AND 1=2`) |

## 3. POC: SQL Server (ScriptDom 180.154.0, TSql160, QUOTED_IDENTIFIER ON)

Source: [poc-mssql-analyzer/README.md](poc-mssql-analyzer/README.md).

| Measure | Result |
|---|---|
| POC-authored T-SQL cases (50) | 50/50 agree (same author wrote cases and expectations) |
| Templates (60) strict | 6 allow · 14 indeterminate · 40 reject; 27 multi-statement, 22 inline literals; no DDL, hints or external I/O |
| Latency (BenchmarkDotNet median, 1 GHz-limited host) | Parse+analyze+evaluate 116 µs (45 B) · 316 µs (180 B) · 3.0 ms (1,463 B) |
| Allocation | 39–347 KB per call; ~11 internal first-chance exceptions per parse; 36% GC time under load |
| Throughput | ~760 ops/s one thread; 3,400–5,300 ops/s on 20 threads |
| Dialect facts | `@name` placeholders are `VariableReference`, the same node as `DECLARE` variables, so binding evidence matches by name. QUOTED_IDENTIFIER changes `"x"` from identifier to string literal. Statements split without `;`; `GO` is client-only. MERGE, OUTPUT INTO, EXEC, xp_cmdshell, WAITFOR, OPENROWSET and four-part names are rejected. [10][11][12][13] |

## 4. Verification of runtime claims (source + experiment)

Source: [verify-r3/README.md](verify-r3/README.md).

| Claim | Verdict | Evidence |
|---|---|---|
| ScriptDom parser is safe for concurrent `Parse` | ✅ | Only a readonly field; new lexer per call. 100,000 parallel parses × 4 modes, 0 divergences [401] |
| libpg_query / Npgquery thread-safe, no native leak | ✅ / ❌ leak refuted | `__thread` memory contexts; results freed in `finally`; RSS plateaus after 200,000 parses [402] |
| Npgquery throws on parse failure | ❌ Refuted | Failure arrives as an `Error` string; treat it as failure [403] |
| Dapper rewrites SQL on the current REST path | ✅ `{=name}` · ❌ `in @list` unreachable today | `BaseDataHelper` passes a dictionary to `DynamicParameters`; JSON arrays become strings [404] |
| SqlClient sends text unsplit | ✅ client side | `sp_executesql` with parameters, raw batch without; server-side multi-statement run untested [405] |

## Cross-dimension insights

- The same rule set produces different template outcomes per dialect because authoring habits differ: PostgreSQL templates fail on literals; SQL Server templates fail on "write then read back" batches. A future profile change must be decided per behavior, not per dialect.
- The library choice is not the bottleneck for PostgreSQL, but ScriptDom's exception-driven parsing makes it 2–10× costlier per call. SQL Server stories need a size budget and server-GC guidance.
- Fingerprints and the strict evaluator fail on different attacks, so they are complementary evidence, not alternatives.

## Recommendations

| Recommendation | Feeds | Confidence |
|---|---|---|
| Keep the strict profile; publish the template outcome distribution per dialect in each qualification story as information. | PRD-03, PRD-05; qualification stories | ✅ user decision + [202][301] |
| Add a versioned per-dialect allowlist of built-in non-writing functions; anything else is indeterminate. | PRD-02; "Report facts" stories | ✅ user decision + [203][8] |
| Treat a parser error result (Npgquery `Error`, ScriptDom error list) as failed parsing with typed coverage. | Parser stories | ✅ [403] |
| Use singleton parsers, no locks; accept optional consumer-supplied byte, depth and node limits with no library defaults; traverse iteratively. | Architecture | ✅ [401][402] |
| SQL Server adapter: parser selected by declared target, 2008 (TSql100) through 2022 (TSql160), with configurable QUOTED_IDENTIFIER that must match the session; name-based binding evidence; reject dynamic SQL, external I/O and session changes. | New SQL Server epic | ✅ [301][303][11][12] |
| REST adoption: analyze the final command text, reject `{=`, block multi-statement batches, keep enforcement in the consumer. | New REST API Adoption epic | ✅ [404][405] |
| Report the template fingerprint as optional evidence only. | PRD-04 | ✅ [205] |

## Open questions

Decided 2026-12-11: SQL Server targets 2008 (compatibility level 100) through 2022 (160); SQL Server 2008 and 2008 R2 are past Microsoft extended support, which ended July 2019 (Microsoft Learn lifecycle: [2008](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008), [2008 R2](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2), extended end 7/10/2019 6:59:59 AM PT). The library sets no default limits; consumers may pass optional limits.

| Question | What answers it |
|---|---|
| Server-side multi-statement and binding behavior for SqlClient and Npgsql | Disposable engine run in each qualification story. |
| Service-level p95 under REST load | Authorized HTTP load test after REST adoption. |
| SAP SQL Anywhere engine and ODBC differential | Authorized SAP media and client. |
| Independent replication of structural-validation accuracy | Labeled, provenance-tracked dataset; out of current scope. |

## Firebird for SQL Account (added 2026-12-11)

SQL Account stores data in Firebird; eStream's wiki names Firebird 3.0 (low confidence on the current requirement). No .NET Firebird AST parser or grammars-v4 grammar exists, the repository has no Firebird `DbType`, and the template corpus has no Firebird SQL. `GEN_ID` and `NEXT VALUE FOR` change sequences outside transaction control, so the strict profile must deny them even inside `SELECT`. Recommendation: a hybrid of a bounded offline parser and an optional engine prepare check. Prepare side effects are undocumented and need an engine POC, which awaits the user's permission. [Digest](digests/firebird-r1-1.md)

SAP SQL Anywhere is parked as of 2026-12-11 until a support plan exists; the [r4 check](sap-engine-r4/README.md) records the client-only package review.

## Source appendix

| # | Supports | Publisher | Date | Accessed | Confidence |
|---|---|---|---|---|---|
| 1 | Parse-tree validation (SQLGuard) | [Buehrer, Weide, Sivilotti](https://cse.osu.edu/~weide/rsrg/documents/2005/05BWS.pdf) | 2005 | 2026-12-11 | medium |
| 2 | AMNESIA model-based checking | [Halfond, Orso](https://sites.cc.gatech.edu/fac/Alex.Orso/papers/halfond.orso.ASE05.pdf) | 2005 | 2026-12-11 | medium |
| 3 | SQLCHECK grammar-based checking | [Su, Wassermann](https://www.cs.ucdavis.edu/~su/publications/popl06.pdf) | 2006 | 2026-12-11 | medium |
| 4 | CANDID candidate evaluation | [Bandhakavi et al.](https://www.doi.org/10.1145/1315245.1315249) | 2007 | 2026-12-11 | medium |
| 5 | Equivalence limits (VeriEQL) | [arXiv 2403.03193](https://arxiv.org/abs/2403.03193) | 2024 | 2026-12-11 | high |
| 6 | Fingerprint semantics | [pganalyze](https://github.com/pganalyze/libpg_query/wiki/Fingerprinting) | 2026 | 2026-12-11 | high |
| 7 | Data-modifying CTE execution | [PostgreSQL docs](https://www.postgresql.org/docs/current/queries-with.html) | 2026 | 2026-12-11 | high |
| 8 | Volatility not enforced | [PostgreSQL docs](https://www.postgresql.org/docs/current/xfunc-volatility.html) | 2026 | 2026-12-11 | high |
| 9 | Pratt parsing | [matklad](https://matklad.github.io/2020/04/13/simple-but-powerful-pratt-parsing) | 2020 | 2026-12-11 | medium |
| 10 | ScriptDom parsers and license | [Microsoft SqlScriptDOM](https://github.com/microsoft/SqlScriptDOM) · [NuGet](https://www.nuget.org/packages/Microsoft.SqlServer.TransactSql.ScriptDom) | 2026-11 | 2026-12-11 | high |
| 11 | QUOTED_IDENTIFIER behavior | [Microsoft Learn](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-quoted-identifier-transact-sql) | 2026 | 2026-12-11 | high |
| 12 | sp_executesql and dynamic SQL risk | [Microsoft Learn](https://learn.microsoft.com/en-us/sql/relational-databases/system-stored-procedures/sp-executesql-transact-sql) | 2026 | 2026-12-11 | high |
| 13 | GO is a client utility command | [Microsoft Learn](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/sql-server-utilities-statements-go) | 2026 | 2026-12-11 | high |
| 14 | Dapper literal replacement and list expansion | [Dapper README](https://github.com/DapperLib/Dapper/blob/main/Readme.md) | 2026 | 2026-12-11 | high |

Local evidence numbers [101]–[405] refer to `claims.md` entries and the POC and verification folders. Full source tables are in [digests/](digests/).

## Staleness map

| Claim class | Re-check by | Reason |
|---|---|---|
| Package versions (ScriptDom 180.154.0, Npgquery 1.2.0, libpg_query 18.1.0, SqlClient 6.1.2) | 2027-03-11 | Fast-moving releases; re-run POCs on upgrade |
| Performance figures [204][302] | On any parser or runtime upgrade | Environment-bound microbenchmarks |
| Algorithm literature [1]–[5] | 2028-12 | Stable |

Earliest re-check: 2027-03-11.
