# Verify round 3: parser thread safety, Dapper rewriting, SqlClient wire mode

Date: 2026-12-11. Machine: Linux x86_64, 20 logical CPUs, .NET SDK 8.0.428 (net8.0). No database connections were made. Product code under `simple-rdbms-rest-api/src` was only read.

## Answer first

| # | Claim | Verdict | Evidence | Consequence for design |
|---|---|---|---|---|
| 1a | One ScriptDom `TSql160Parser` instance is safe for concurrent `Parse` calls | ✅ Verified (source + experiment) | The parser holds only `readonly bool _quotedIdentifier` (TSqlParser.cs:24-29). Each `Parse` creates a new lexer (TSqlParser.cs:340, TSql160Parser `GetNewInternalLexer`) and a new internal ANTLR parser (TSql160Parser.cs `Parse(IList<TSqlParserToken>…)` → `GetNewInternalParser()`). Experiment: 100,000 parallel parses on a shared instance gave 0 divergences and 0 exceptions | A singleton parser per SQL Server version and QUOTED_IDENTIFIER setting is acceptable. A pool or ThreadLocal is not needed |
| 1b | Per-thread and per-call instances are safe | ✅ Verified | 100,000 parses in each mode: 0 divergences, 0 exceptions (`results/tsql-parallel-50iter.txt`) | Any lifetime works. Choose the simplest option, which is a singleton |
| 1c | ScriptDom has no harmful static mutable state | ⚠️ Mostly verified | The static `Dictionary` generator tables in `SqlScriptGeneratorVisitor.*.cs` are only written by their initializers. A static `_nextId++` that is not interlocked exists in AlignmentPoint.cs:16,23 and ScriptWriter.AlignmentPointData.cs:18,31. That `Id` appears only in commented-out `DebuggerDisplay` attributes, so the race cannot change output. A shared `Sql160ScriptGenerator` produced 0 divergences in 100,000 runs | A shared generator is acceptable. Each `GenerateScript` call creates a new `ScriptWriter` and visitor (SqlScriptGenerator.cs:125-126) |
| 2a | libpg_query is thread-safe through thread-local memory contexts | ✅ Verified | `__thread` `TopMemoryContext`, `CurrentMemoryContext` and `ErrorContext` (src/postgres/src_backend_utils_mmgr_mcxt.c:194-206). `__thread pg_query_initialized` with lazy `pg_query_init` (src/pg_query.c:33,46-57). The pthread-key destructor frees the top context on thread exit (pg_query.c:55-56,89-93). Upstream has a 500-thread test (test/concurrency.c:15-34). The shipped `.so` has a TLS segment (`readelf`) | Native parsing can run on any thread pool thread without locking |
| 2b | Native results must be freed with `pg_query_free_*`, and Npgquery frees them | ✅ Verified | Every Npgquery operation runs through `ExecuteNativeOperation`, which calls `freeResult` in a `finally` block (Npgquery.cs:458-480). Each operation passes its matching `pg_query_free_*` function (for example, Npgquery.cs:45 and 95) | No manual freeing is needed. Npgquery `ParseResult.ParseTree` is a `JsonDocument` (Npgquery.cs:38), so dispose it to return pooled buffers |
| 2c | Npgquery has no shared mutable state | ✅ Verified | The only instance field is `bool _disposed` (Npgquery.cs:12). P/Invoke uses `byte[]` UTF-8 input and struct returns (Native/NativeMethods.cs:105-160) | A singleton `Parser` is acceptable. Experiment: 85,100 parallel parse+fingerprint calls in each of the shared, per-thread and per-call modes gave 0 divergences |
| 2d | Npgquery leaks native memory | ❌ Refuted for 200,000 parses | RSS increased 3.2 MB with `ParseTree` disposed and 6.6 MB without it. Growth stopped after 100,000 to 150,000 parses, and managed heap stayed at about 1.4 to 1.7 MB. Creating 2,000 threads added 3.0 to 6.7 MB of RSS (`results/pg-memory-*.txt`) | No leak trend. A long-duration soak test was not run, so a slow leak remains unverified |
| 2e | Npgquery reports native failures as exceptions | ❌ Refuted | `catch (Exception ex)` converts every failure into `Error = "Native library error: …"` (Npgquery.cs:477-480) | The analyzer must treat any `Error` as fail-closed. Do not rely on an exception |
| 2f | Npgquery 1.2.0 bundles libpg_query 18.1.0 | ✅ Verified | The default native ref is `18.1.0` (vendor/npgquery NATIVE_SETUP.md:64). The `.so` has the SONAME `libpg_query.so.1818.1` | The parser uses PostgreSQL 18 grammar |
| 2g | libpg_query publishes a parse-throughput benchmark | ⚠️ Partly refuted | `benchmark/` contains only protobuf encode/decode benchmarks (benchmark/README.md). It has no general latency figures | Use the local benchmarks in poc-* |
| 3a | Dapper expands lists for `in @x` | ✅ Verified, but not reachable from the current callers with JSON input | `PackListParameters` rewrites `[?@:$]name` with a regex (SqlMapper.cs:2146-2148, 2159, 2254-2300). It runs only when the value is a non-string `IEnumerable` (LookupDbType SqlMapper.cs:486-509, DynamicParameters.cs:244-248). `BaseDataHelper.ConvertJsonElement` turns a JSON array or object into a raw string (BaseDataHelper.cs:88-90) | Current JSON callers send no list values, so no expansion occurs. Any future code that passes an array will rewrite the SQL text after validation |
| 3b | Dapper replaces `{=name}` literals | ✅ Verified and reachable | The regex `(?<![\p{L}\p{N}_])\{=([\p{L}\p{N}_]+)\}` (CompiledRegex.cs:14) is checked on every command that has a parameter object (DynamicParameters.cs:171, 302 and SqlMapper.cs:1866-1877, 2875). Numeric and boolean values are inlined (`Format`, SqlMapper.cs:2436-2470), as are lists of those types. A `string` value throws `NotSupportedException` (SqlMapper.cs:2500). The repo passes `Dictionary<string,object>` (BaseDataHelper.cs:28-36), which takes the `DynamicParameters` path. JSON numbers become `double` (BaseDataHelper.cs:84) | A caller can write `{=p}` in SQL, and Dapper will replace it with a numeric or boolean literal after the analyzer has run. The analyzer must reject `{=` tokens, or validate the post-Dapper text |
| 4a | `CommandType.Text` with parameters uses the `sp_executesql` RPC | ✅ Verified (source) | SqlCommand.cs (netcore) 5081-5116 calls `BuildExecuteSql` (6182). That method sets `RPC_PROCID_EXECUTESQL` / `sp_executesql` and sends the whole `CommandText` as the first parameter | Parameterized commands are sent as one RPC |
| 4b | `CommandType.Text` without parameters is sent as a SQL batch | ✅ Verified (source) | SqlCommand.cs:5053-5078 calls `TdsExecuteSQLBatch(GetCommandText(...))` | Unparameterized commands are sent as a raw batch |
| 4c | Multiple statements run | ⚠️ Client side verified, server side not executed | The client neither splits nor checks `CommandText`. `GetCommandText` returns SET options + `CommandText` (SqlCommand.cs:6588-6589), and both paths send the full text. Server execution of multiple statements was not tested because no database connection was allowed | Multiple statements must be blocked by the analyzer. SqlClient will not block them. The repo uses `Microsoft.Data.SqlClient` (SQLServerDataHelper.cs:75) |

## Sources (exact versions)

| Component | Version in use | Source commit checked out in `vendor/` |
|---|---|---|
| ScriptDom | NuGet 180.154.0. The nuspec names commit `bbfdd03c`, which is not on public GitHub (`not our ref`) | Nearest public commit: `3ea69b6fc1ed76b63eca6df868f3d1347b92e9fb` (after "sync release 180.140.0", 2026-10-12). Line numbers refer to this commit |
| libpg_query | 18.1.0 | `c1546e7e97edc93fe8474d7a59881e91fbf48cfc` (tag 18.1.0) |
| Npgquery | 1.2.0 | `d3b7cadee4bf42576f2c8b6de274623f9c55d104` (nuspec commit) |
| Dapper | 2.1.66 (repo csproj) | `bd4f75b512de3e00f2c2631d5309961a1ecfea23` (tag 2.1.66, Dapper/ folder) |
| Microsoft.Data.SqlClient | 6.1.2 (repo csproj) | `607b8c975a0866b674a63aa5ee389c07f85f88e8` (tag v6.1.2) |

Permalink pattern: `https://github.com/<org>/<repo>/blob/<commit>/<path>#L<n>`.

## Experiment

`exp/Program.cs` (net8.0, packages from `~/.nuget/packages`):

- **T-SQL test inputs:** 60 corpus slices from `corpus/sql-server/manifest.jsonl` plus 1,940 synthetic statements, for 2,000 inputs in total. Of these, 582 produce parse errors.
- **T-SQL golden output:** one sequential pass with a new parser recorded the errors, the `Sql160ScriptGenerator` output, the fragment length and the token count.
- **PostgreSQL test inputs:** 1,702 `server_sql` slices. The golden output was the parse error, fingerprint error, fingerprint and parse-tree JSON hash.
- **Parallel runs:** each test ran in parallel 10 and 50 times on all inputs with up to 40 concurrent workers.

| Run | Parses | Divergences | Exceptions |
|---|---|---|---|
| T-SQL shared / per-thread / per-call / shared parser+generator | 100,000 each | 0 | 0 |
| PostgreSQL shared / per-thread / per-call (parse + fingerprint) | 85,100 each | 0 | 0 |

Memory: `results/pg-memory-nodispose.txt` and `results/pg-memory-dispose.txt` record RSS after each 50,000 of 200,000 sequential parses. Each run measured after forced GC. Each run then created and parsed on 2,000 new threads in turn.

Limits: these runs show that no race occurred on this machine. They do not prove the absence of races. The 2e result (errors returned instead of thrown) means the PostgreSQL divergence check also covers native failures.
