# Parser research and adapter qualification

This page records the initial research before the first implementation profiles were selected. Current build definitions and normative release gates live in the [PostgreSQL profile](postgresql-profile-v1.md), [SQL Anywhere profile](sql-anywhere-profile-v1.md) and [adapter conformance protocol](adapter-conformance.md).

## Historical candidate decisions

| Candidate | Evidence and use | Open qualification |
|---|---|---|
| PostgreSQL `libpg_query` | [Project](https://github.com/pganalyze/libpg_query) exposes the PostgreSQL scanner and parser and version-specific branches. Strong first candidate for syntax fidelity. | Verify matching server major, relevant session settings, current tagged release, native packaging, managed bindings, vulnerabilities, license notices, supported operating systems, memory ownership, error handling and AST coverage. No .NET binding is selected. |
| Microsoft ScriptDom | [TSqlParser source](https://github.com/microsoft/SqlScriptDOM/blob/main/SqlScriptDom/Parser/TSql/TSqlParser.cs) selects SQL version and quoted identifier behavior. Candidate for SQL Server. | Compare server variants, grammar/version/mode gaps, output spans, license and release maintenance. |
| MySQL and MariaDB | Treat as separate dialect adapters even if code can be shared. SQL modes, versions and executable/version comments affect interpretation. [MySQL comments](https://dev.mysql.com/doc/refman/8.4/en/comments.html). | No production parser selected. Compare grammar-derived server-compatible parsers and licenses, mode support, MariaDB differences, managed packaging and differential corpus. |
| Multi-dialect parsers | Useful candidates for portability and tooling. | Do not equate successful parse to server parity. Measure disagreements for every server/version/mode and reject unsupported forms explicitly. |

A lexer by itself cannot establish SQL grammar or semantics; keyword search or regex is not a dialect parser. PostgreSQL supports nested comments and dollar-quoted strings ([lexical structure](https://www.postgresql.org/docs/current/sql-syntax-lexical.html)). Exact parser behavior depends on deployed engine version and settings; a matching grammar still does not resolve catalogs, permissions, extensions, routine effects, dynamic SQL or server configuration.

## Historical qualification checklist

1. Publish supported dialect products, server versions, parser versions, flags/modes, platform matrix, API and feature capability table; unknown or mismatched versions yield explicit non-complete status.
2. Run shared golden cases in the [fixture protocol](adapter-conformance.md), plus dialect-specific lexical, grammar, nested query, conditional and object-effect cases. Assert spans, nesting, classifications, unknowns and diagnostics, not only parse success.
3. Differential-test against a disposable test-owned database with matching version and session settings, comparing parser accept/reject and semantics where safely observable. Database tests must have separate isolated credentials and data; never execute payloads on shared/production systems. Record exact environment and discrepancies. Syntax acceptance is not semantic equivalence.
4. Property, grammar-based and mutation fuzzing: comments, quote/escape modes, Unicode, nesting, encodings, multi-statements, CTEs, error recovery, depth and input-size limits. Check timeout, memory, crashes, determinism and unknown-node behavior. Preserve failing seeds and shrink reproductions.
5. Assess supported runtime/architecture, license, maintenance, supply chain, native isolation and compatibility. Establish benchmark workload and get authorization before performance/load testing; measure real allocations and latency rather than promise O(n) for opaque parser code.
6. Independently check input provenance assumptions and label accuracy, precision/recall and false negative confidence bounds on a representative, versioned, held-out dataset. No corpus can prove all future injection techniques are detected. Any calibrated numeric score must state target event, class population, model version, intervals and drift handling; until validated it is unavailable, not zero or 95%.

## Initial hypotheses and open research

**Proposed:** use a server-grammar-based PostgreSQL parser behind an adapter with an immutable common report. This is a design choice to prototype, not a benchmark result or proof of optimality. **Unresolved:** server versions and modes to support, stable .NET interop, MySQL/MariaDB parser choice, corpus representativeness, whether an optional planner can achieve an acceptable safety contract, empirical performance and validated detection calibration. Research and qualification must precede claims of production readiness.

## Deeper candidate evidence (accessed 2026-12-10)

| Candidate | Specific evidence | Consequence |
|---|---|---|
| PostgreSQL `libpg_query` | [Release 18.1.0](https://github.com/pganalyze/libpg_query/releases/tag/18.1.0) embeds PostgreSQL 18.6. Managed candidate packages [pgsqlparser 2.1.0](https://www.nuget.org/packages/pgsqlparser/2.1.0) and [Npgquery 1.2.0](https://www.nuget.org/packages/Npgquery/1.2.0) state they wrap that parser. | Evaluate these two .NET bindings for native assets, parse flags, AST traversal, release maintenance and licensing; do not treat this as PostgreSQL 19 coverage or proof of compatibility with all PostgreSQL 18 patch levels. |
| MySQL parser tooling | Oracle MySQL Shell exposes a [parse tree API](https://dev.mysql.com/doc/relnotes/mysql-shell/26.10/en/news-8-0-31.html); [ANTLR's MySQL grammar](https://github.com/antlr/grammars-v4/blob/master/sql/mysql/Oracle/README.md) includes a C# port and parser-mode code. | MySQL Shell adds a runtime; generated grammar is independently implemented. Both require mode/version differential tests; neither is selected as production-ready. |
| MariaDB | The server maintains its own [lexer](https://github.com/MariaDB/server/blob/11.8/sql/sql_lex.cc) and [grammar](https://github.com/MariaDB/server/blob/11.8/sql/sql_yacc.yy); [executable comments](https://mariadb.com/docs/server/reference/sql-statements/comment-syntax) differ from MySQL. | Do not reuse MySQL classification without independently qualifying MariaDB product/version/mode. A suitable engine-matched .NET AST binding was not established. |
| SQL Server | [Microsoft ScriptDOM](https://github.com/microsoft/SqlScriptDOM) provides a maintained T-SQL parser and AST. | Evaluate supported SQL Server version and `QUOTED_IDENTIFIER` settings, AST coverage and licensing before selecting. |

The actual Npgsql driver may [rewrite named parameters to positional placeholders](https://www.npgsql.org/doc/basic-usage.html#positional-and-named-placeholders). Therefore parser conformance must compare the analyzed representation with the SQL and parameter semantics at the actual driver/database boundary; a server parser alone does not establish equivalence with a driver-specific `@name` input. An isolated .NET 8 probe exercised Npgquery and ScriptDOM offline. This early probe did not cover server equivalence or performance. The current PostgreSQL profile links the later isolated server evidence. See the [parser probe](parser-probe.md).

Sources: [OWASP SQL injection prevention](https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html), [OWASP SQL injection testing](https://owasp.org/www-project-web-security-testing-guide/latest/4-Web_Application_Security_Testing/07-Injection/05-SQL_Injection), [PostgreSQL EXPLAIN](https://www.postgresql.org/docs/current/sql-explain.html), [CANDID research](https://doi.org/10.1145/1698750.1698754).
