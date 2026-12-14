# Digest: MSSQL analyzer inputs and round-1 gaps (round 2, run 1)

Decision served: design an offline .NET 8 SQL analyzer for T-SQL alongside PostgreSQL. It must detect DDL and non-CRUD effects, unbounded UPDATE/DELETE, inline literals versus parameters, and SQL-injection evidence before the API executes caller SQL through Microsoft.Data.SqlClient and Dapper.
Run date: 2026-12-11. Budget used: 20 tool calls and 14 sources cited.
Classes: **fact** means the claim is verified from a primary source. **inference** is derived from verified facts. **unverified belief** has no evidence from this run.

## Claims

| # | Claim | Source URL | Publisher | pub_date | accessed | confidence | class |
|---|---|---|---|---|---|---|---|
| A1 | The latest NuGet version of Microsoft.SqlServer.TransactSql.ScriptDom is 180.154.0, dated 2026-11-13. Earlier versions: 180.140.0 (2026-10-12) and 180.117.0 (2026-09-23). | https://www.nuget.org/packages/Microsoft.SqlServer.TransactSql.ScriptDom | Microsoft / NuGet | 2026-11-13 | 2026-12-11 | high | fact |
| A2 | The ScriptDom license is MIT. The package targets .NET 8.0, .NET Standard 2.0 and .NET Framework 4.7.2. | same as A1; https://github.com/microsoft/SqlScriptDOM | Microsoft | 2026-11-13 | 2026-12-11 | high | fact |
| A3 | The documented parser classes are TSql80Parser through TSql160Parser, as shown in the 161.x API docs. `TSqlParser.Create(SqlVersion, bool)` and the `QuotedIdentifier` property exist. The repository has a `release-notes/170` and a `release-notes/180` folder. | https://learn.microsoft.com/en-us/dotnet/api/microsoft.sqlserver.transactsql.scriptdom.tsqlparser ; https://github.com/microsoft/SqlScriptDOM/tree/main/release-notes/180 | Microsoft | 2024-03-11 (docs) | 2026-12-11 | medium | fact |
| A4 | TSql170Parser (SQL Server 2025) and Fabric DW parsers exist in the 170 and 180 packages. | not verified (the enum docs list only up to Sql160) | — | — | 2026-12-11 | low | unverified belief |
| A5 | ScriptDom repository docs classify bugs as validation errors, grammar gaps (unrecognized syntax) and parenthesized-predicate parse failures. This shows that parse gaps relative to the engine exist. | https://github.com/microsoft/SqlScriptDOM | Microsoft | 2025-10 (doc) | 2026-12-11 | medium | fact |
| A6 | Thread safety of the parser and visitor, and performance data | not found | — | — | — | — | unverified belief |
| B1 | With QUOTED_IDENTIFIER ON (the default), `"x"` is an identifier. With it OFF, `"x"` is a string literal. The setting affects parsing only. A SET statement inside an ad hoc batch changes parsing from that point onward. A nested sp_executesql batch starts with the session setting. | https://learn.microsoft.com/en-us/sql/t-sql/statements/set-quoted-identifier-transact-sql | Microsoft Learn | 2026-11-02 | 2026-12-11 | high | fact |
| B2 | The Native Client ODBC and OLE DB drivers set QUOTED_IDENTIFIER ON at connect. DB-Library defaults to OFF. The page does not state the SqlClient default. | same as B1 | Microsoft Learn | 2026-11-02 | 2026-12-11 | high | fact (SqlClient: unverified belief) |
| B3 | GO is not T-SQL. Utilities never send it, and ODBC and OLE DB applications get a syntax error if they send it. A batch can contain multiple statements compiled into one plan. | https://learn.microsoft.com/en-us/sql/t-sql/language-elements/sql-server-utilities-statements-go | Microsoft Learn | 2026-11-02 | 2026-12-11 | high | fact |
| B4 | Parameterized ADO.NET statements execute on the server through sp_executesql. | https://learn.microsoft.com/en-us/sql/connect/ado-net/configure-parameters (search snippet) | Microsoft Learn | n/a | 2026-12-11 | medium | fact (snippet only) |
| B5 | sp_executesql runs a "statement or batch" and returns the result sets of all statements in it. The batch has its own scope, and a database-context change lasts only until the batch ends. | https://learn.microsoft.com/en-us/sql/relational-databases/system-stored-procedures/sp-executesql-transact-sql | Microsoft Learn | 2026-11-02 | 2026-12-11 | high | fact |
| B6 | A multi-statement parameterized `CommandText` therefore runs as one sp_executesql batch with several statements. The analyzer must treat the whole text as a batch. | B4 + B5 | — | — | 2026-12-11 | medium | inference |
| B7 | Dapper expands an `IEnumerable` parameter by rewriting `in @Ids` to `in (@Ids1,@Ids2,...)` in the SQL text. `{=name}` inlines bool and numeric values as literals. Anonymous-object properties map to `@Name`. | https://github.com/DapperLib/Dapper/blob/main/Readme.md | DapperLib | n/a | 2026-12-11 | high | fact |
| B8 | MARS and SqlClient defaults for ANSI_NULLS and other SET options | not found | — | — | — | — | unverified belief |
| C1 | xp_cmdshell is disabled by default on new installations. Enabling it requires sp_configure and RECONFIGURE, and Microsoft says new code should not use it. | https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/xp-cmdshell-server-configuration-option | Microsoft Learn | 2026-12-03 | 2026-12-11 | high | fact |
| C2 | Ad hoc OPENROWSET and OPENDATASOURCE are disallowed by default (error Msg 7415). When enabled, any authenticated account can use the provider. | https://learn.microsoft.com/en-us/sql/database-engine/configure-windows/ad-hoc-distributed-queries-server-configuration-option | Microsoft Learn | 2026-12-03 | 2026-12-11 | high | fact |
| C3 | Microsoft cautions that runtime-compiled T-SQL through sp_executesql or EXEC can expose applications to injection. The @stmt argument accepts a whole batch, so dynamic SQL hides effects from static analysis. | sp_executesql URL (B5) | Microsoft Learn | 2026-11-02 | 2026-12-11 | high | fact; hiding = inference |
| C4 | Effects of BULK INSERT, WAITFOR, OPENQUERY, SELECT INTO, OUTPUT INTO, triggers and table hints | not fetched this run | — | — | — | — | unverified belief |
| D1 | CANDID (Bandhakavi, Bisht, Madhusudan, Venkatakrishnan) appeared at CCS 2007, pp. 12-24, with a TISSEC 2010 journal version. It mines the intended query structure by running benign candidate inputs and compares parse-tree structure at runtime. The implementation retrofits Java applications or a modified JVM. | https://dblp.uni-trier.de/rec/conf/ccs/BandhakaviBMV07.html ; https://www.doi.org/10.1145/1315245.1315249 | ACM / dblp | 2007 | 2026-12-11 | high | fact |
| D2 | Halfond, Viegas and Orso (ISSSE 2006) classify SQL-injection attacks by injection mechanism and attacker intent. Intents include extracting data, modifying data, denial of service, bypassing authentication and remote command execution. Countermeasures are split into detection and prevention. | https://sites.cc.gatech.edu/home/orso/papers/halfond.viegas.orso.ISSSE06.pdf | Georgia Tech | 2006 | 2026-12-11 | high | fact |
| D3 | Pejo and Kapui (SECRYPT 2023) argue that prior ML-based SQLi results have dataset shortcomings and evaluate models on an industrial dataset. Their reported shares of papers addressing false positives and false negatives conflict between versions (29% vs 61%). | https://arxiv.org/abs/2304.12115v1 | arXiv / SciTePress | 2023 | 2026-12-11 | medium | fact (figures unresolved) |
| D4 | SQLSolver ("Proving Query Equivalence Using Linear Integer Arithmetic", SIGMOD/PACMMOD, Dec 2023) proved 346 of 359 equivalent query pairs from Calcite and Spark rules. | https://par.nsf.gov/servlets/purl/10548354 | NSF PAR | 2023-12 | 2026-12-11 | high | fact |
| D5 | VeriEQL (OOPSLA 2024) is SMT-based bounded equivalence checking with integrity constraints. It proves or disproves more than 70% of 24,455 benchmarks. | https://arxiv.org/abs/2403.03193 | arXiv | 2024 | 2026-12-11 | high | fact |
| D6 | No benchmark directory or timing data was found in the libpg_query `17-latest/test` directory. | https://github.com/pganalyze/libpg_query/tree/17-latest/test | pganalyze | n/a | 2026-12-11 | medium | fact (absence in /test only) |

## Recommendations per question

| Q | Recommendation | Basis |
|---|---|---|
| A | Use ScriptDom 180.x (MIT, net8.0). Pick the parser by the target engine version and pass `initialQuotedIdentifiers=true` to match the ON default. Treat a parse error as a reject because grammar gaps exist. Create one parser per call until thread safety is verified. | A1-A5, B1 |
| B | Analyze the final SQL text after Dapper expansion, or model the expansion. Reject any `{=name}` literal injection unless its value is typed numeric or bool. Treat all CommandText as a multi-statement batch. Treat GO as a parse error or reject it. Reject SET QUOTED_IDENTIFIER and USE, or re-parse after them, because they change parsing and context. | B1-B7 |
| C | Deny-list as hard blocks: EXEC and EXECUTE (dynamic or procedure calls, including sp_executesql and xp_*), OPENROWSET, OPENDATASOURCE and OPENQUERY. Do not rely on server defaults (C1, C2) because they are configurable. Verify the remaining effects (C4) next round. | C1-C3 |
| D | Use the Halfond taxonomy (mechanism x intent) as the test-corpus axes. A CANDID-style comparison of structure against the expected shape suits template-registered queries. Treat published ML SQLi accuracy with caution. SQLSolver and VeriEQL are research tools for predicate reasoning, not runtime guards. | D1-D5 |

## Leads
- SqlScriptDOM `release-notes/180/180.140.0.md` and `release-notes/170`, for confirmation of TSql170 and Fabric parsers.
- SqlClient `SqlCommand` source (dotnet/SqlClient) for the RPC versus language-batch path and the SET options at login.
- Microsoft Learn pages for BULK INSERT, WAITFOR, OPENQUERY, SELECT INTO, OUTPUT clause, DML triggers and table hints.
- libpg_query README or Makefile, which may have a benchmark target outside /test.

## Not found
- A6: ScriptDom thread safety and performance data.
- B8: MARS behavior and SqlClient SET-option defaults.
- C4: official documentation for the remaining effects, which was not fetched because of the budget.
- D6: libpg_query benchmark numbers.
