# Digest: verify-r3 (round 3 source and experiment verification)

Full report: `../verify-r3/README.md`. Raw output: `../verify-r3/results/`.

| Claim | Evidence | Confidence |
|---|---|---|
| A shared ScriptDom `TSql160Parser` is safe for concurrent `Parse` calls. Per-thread and per-call instances are also safe | The only parser state is `readonly bool` (TSqlParser.cs:24-29). Each call creates a new lexer and internal parser (TSqlParser.cs:340, TSql160Parser.cs). Experiment: 100,000 parallel parses in each mode gave 0 divergences and 0 exceptions. ScriptDom commit 3ea69b6; the commit for 180.154.0 is not public | High |
| A shared `Sql160ScriptGenerator` is safe | `GenerateScript` creates a new `ScriptWriter` and visitor for each call (SqlScriptGenerator.cs:125-126). The static tables are only written at initialization. The racy static `_nextId` affects only a debug `Id` (AlignmentPoint.cs:16,23). Experiment: 0 divergences in 100,000 runs | High |
| libpg_query 18.1.0 is thread-safe through `__thread` memory contexts, and each thread's top context is freed when the thread exits | mcxt.c:194-206, pg_query.c:33,46-57,89-93, test/concurrency.c (500 threads) | High |
| Npgquery 1.2.0 frees every native result and has no shared state. A singleton is acceptable | Npgquery.cs:12 and 458-480 (`finally freeResult`). Experiment: 85,100 parallel parse+fingerprint calls in each mode gave 0 divergences | High |
| Npgquery does not leak native memory in 200,000 parses | RSS plateaued with a delta of 3.2 MB when `ParseTree` was disposed and 6.6 MB when it was not. Churn through 2,000 threads added 3.0 to 6.7 MB | Medium (no long soak test) |
| Npgquery reports native failures in `Error` instead of throwing | Npgquery.cs:477-480 | High. The analyzer must fail closed on any `Error` |
| Npgquery 1.2.0 bundles libpg_query 18.1.0 | NATIVE_SETUP.md:64, SONAME libpg_query.so.1818.1 | High |
| Dapper `{=name}` literal replacement is reachable from `BaseDataHelper.GetData` for numeric and boolean parameters, after the analyzer has run | CompiledRegex.cs:14, DynamicParameters.cs:171,302, SqlMapper.cs:1866-1877,2436-2500, BaseDataHelper.cs:28-36,84 | High. The analyzer must reject `{=` tokens |
| Dapper `in @list` expansion cannot be triggered by the current JSON callers | It requires a non-string `IEnumerable` value (SqlMapper.cs:486-509, DynamicParameters.cs:244-248). `ConvertJsonElement` turns a JSON array into a string (BaseDataHelper.cs:88-90) | High (current code only) |
| SqlClient 6.1.2 sends Text with parameters as an `sp_executesql` RPC. Text without parameters is sent as a SQL batch. The full CommandText is sent unchanged | SqlCommand.cs (netcore) 5053-5116, 6182-6215, 6588-6589 | High (client side). Server execution of multiple statements was not run because database connections were not allowed |
