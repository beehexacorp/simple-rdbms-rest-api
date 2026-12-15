# SQL Safety architecture v1

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

Status: proposed, updated 2026-12-11 from the [deepened research](research-sql-safety/research-sql-safety.md) and corrected on 2026-12-14 by **Decision Z6 (user) — SQL Analysis CRUD profile v2** (Z6a–Z6j, recorded in the [CRUD profile](../dialect-parser/crud-security-profile.md#security-argument-decision-z6)). Where the research §1 recommends a function allowlist, three-valued predicate folding or a hand-written bounded parser, Decision Z6 supersedes it; the research stays as history. SQL Analysis owns a synchronous, offline API for structured reports. Since **Decision Z7 (user, 2026-12-15) — extensible dialect compiler front-end framework** it is one framework with plug-in dialect packages: Core supplies the contracts, the shared closed IR, the dialect registry, the analysis pipeline, the pure CRUD profile v2 evaluator and the conformance kit; the Toolkit supplies the lexer kit, the recursive-descent + Pratt parser base and version flags; each dialect package supplies its front end, IR mapper, dialect rules and optional placeholder rewriter ([Framework and dialect packages](#framework-and-dialect-packages)). The consumer controls execution. The evidence is in the [dialect compiler research report](research-dialect-compiler/research-dialect-compiler.md).

| Boundary | Owner and responsibility |
|---|---|
| Analysis request and report | Shared Core defines statuses, AST facts, source ranges, diagnostics, evidence and optional consumer-supplied limits (no defaults). |
| Dialect selection (Decision Z7) | Core's `IDialectRegistry` resolves one dialect package by `DialectId(family, version, settings)` through keyed DI. A missing version or unsupported setting is `unsupported`; there is no "latest" fallback. [Runtime selection](../dialect-parser/compiler-design.md#runtime-selection) |
| Scanner, parser and dialect semantics (Decisions Z6a, Z7) | The dialect package matches a pinned product/version/mode behind `IDialectFrontEnd` and maps its native tree to the shared IR with `IIrMapper`. Vendor-backed: PostgreSQL wraps PostgreSQL's `scan.l`/`gram.y` through libpg_query 18.1.0 and Npgquery 1.2.0, plus our own PostgreSQL lexer; SQL Server wraps Microsoft ScriptDom 180.154.0 and selects the parser for the declared target, SQL Server 2008 (`TSql100Parser`) through 2022 (`TSql160Parser`). Own parser on the Toolkit: Firebird (from the Language Reference; ~~ports the official btyacc grammar `src/dsql/parse.y` after a license gate~~, superseded by Z7), SAP SQL Anywhere (from SAP's SQL Reference), MySQL and MariaDB (from their manuals; `sql_yacc.yy` is never ported). Versions are `FeatureSet` flags; a construct the declared version lacks fails with `invalid_for_version`. [Compiler design](../dialect-parser/compiler-design.md#parser-implementation-strategy) |
| Dialect rules and placeholder rewriting (Decision Z7) | Each package supplies `IDialectRules` (placeholder style, statement-head map, literal-role map, transaction-control policy, session-effect built-ins, pinned settings) and, when its driver rewrites names, an `IPlaceholderRewriter` (PostgreSQL `@name`→`$n`, Firebird `@name`→`?`). |
| Correctness evidence (Decision Z7) | Every package passes the Core conformance kit: goldens per version, a negative corpus, differential runs against oracles (vendor parsers, permissive grammars) and opt-in `RealDb` tests on DevOps-provided databases (E1–E6). [Test-oracle strategy](../dialect-parser/compiler-design.md#test-oracle-strategy) |
| Function, routine, trigger and view effects (Decision Z6c) | Reported as facts with no gate. No function allowlist. A closed per-dialect list of session-changing built-ins (PostgreSQL `set_config`, Firebird `RDB$SET_CONTEXT`) is a prohibited effect. |
| CRUD policy | Versioned pure profile `crud-strict-v2`, implemented once by Core's `ICrudProfileEvaluator` over the IR with the package's `IDialectRules` (Decision Z7), decides each statement and combines a batch. Literals are allowed only in the grammar roles of the role allowlist (Decision Z6b); `UPDATE`/`DELETE` need a `WHERE` (Decision Z6d); session settings are pinned (Decision Z6e). HexaSync templates are evidence only; consumers fix their queries (Decision Z6f). [CRUD profile](../dialect-parser/crud-security-profile.md) |
| Actual command and binding | The REST API Adoption layer rewrites PostgreSQL `@name` to `$n`, analyzes and executes the identical text, and supplies binding evidence from the request's parameter dictionary (Decisions Z6i, Z6j). The REST API Adoption epic owns enforcement and execution. |

```mermaid
flowchart LR
  S[Request SQL, parameter dictionary, DialectId] --> D["Adoption: reject Dapper {=name}"]
  D --> G["IDialectRegistry (Core): resolve package by family, version, settings"]
  G --> K["Dialect package (one library)"]
  K --> W["IPlaceholderRewriter (optional): PostgreSQL @name to $n, Firebird @name to ?"]
  W --> Q["Analyzed text = executed text"]
  Q --> P["IDialectFrontEnd - singleton: Complete, Failed or Unsupported"]
  P --> M["IIrMapper: shared IR per statement - kind, scope, literal roles, placeholders, WHERE presence, effects and calls; DialectNode = partial"]
  K --> U["IDialectRules: placeholder style, heads, literal roles, transaction control, session built-ins, pinned settings"]
  M --> R[Versioned analysis report]
  R --> F["ICrudProfileEvaluator (Core, profile v2): per statement, then batch"]
  U --> F
  F --> C[Consumer decision]
```

```mermaid
sequenceDiagram
  participant C as REST API consumer
  participant G as IDialectRegistry (Core)
  participant W as IPlaceholderRewriter (package)
  participant A as AnalysisPipeline (Core)
  participant F as IDialectFrontEnd + IIrMapper (package)
  participant P as ICrudProfileEvaluator (Core)
  C->>C: Reject Dapper {=name}
  C->>G: Resolve(DialectId)
  G-->>C: package front end, rules and optional rewriter, or unsupported
  C->>W: PostgreSQL: rewrite @name to $n with the package's own lexer, positional parameters per statement
  W-->>C: server text, binding map, span map, or SQLS_UNBOUND_PARAMETER
  C->>A: Analyze the server text with the DialectId
  A->>F: Parse full input to EOF and map to IR
  F-->>A: IR with coverage, or typed failure (invalid_for_version, syntax), or unsupported
  A-->>C: Analysis report materialized from IR
  C->>P: Evaluate report with binding evidence and IDialectRules
  P-->>C: batch and per-statement decisions with reasons
  C->>C: Execute only allow_candidate: the identical analyzed text, one batch command per statement span
```

## Technical decisions

| Decision | Rationale and evidence |
|---|---|
| One parser instance per process per target version and setting; no lock; per-request node storage. | ScriptDom `TSql160Parser` holds only a readonly flag, and libpg_query uses thread-local memory contexts. Parallel runs of 100,000 and 85,100 parses showed no divergence. [Verification](research-sql-safety/verify-r3/README.md) |
| A parser error result is a typed parse failure, never success. | Npgquery returns native failures as an `Error` string without throwing. ScriptDom returns an error list. |
| ~~Constant folding under three-valued logic for write predicates; unresolved → unknown.~~ Superseded by Decision Z6d (2026-12-14): `UPDATE`/`DELETE` with no `WHERE` rejects; `WHERE 1=1` rejects through the literal rule. | The folding defended only against the trusted author; the literal rule already blocks injected tautologies. |
| Decision Z6 (user, 2026-12-14): CRUD profile v2, Z6a–Z6j. | Injection means end-user input changing SQL structure; bound parameters plus the literal role rule prevent it. Author-only defenses are dropped. [CRUD profile v2](../dialect-parser/crud-security-profile.md) |
| Decision Z7 (user, 2026-12-15): extensible dialect compiler front-end framework, option C (hybrid) built on option B's architecture. Refines Z6a. | Weighted score C 4.00, B 3.40, A 2.90. Vendor parsers keep engine-grade fidelity where a permissive one exists (PostgreSQL, SQL Server); where none exists or the grammar's license forbids porting (Firebird IPL/IDPL, MySQL and MariaDB GPLv2), own parsers on one Toolkit. One contract and one IR make dialect N+1 a new package plus registration. [Research](research-dialect-compiler/research-dialect-compiler.md) · [Compiler design](../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7) |
| Decision Z8 (user, 2026-12-15): grammar sources are one code-review rule, not a gate. Supersedes the clean-room protocol of Z7. | Our own parsers are written from each engine's public syntax documentation and observed behavior; permissive projects (grammars-v4, sqlglot, sqlparser-rs, ScriptDom) are test oracles and references; no source code is copied from GPL/IPL/IDPL engine sources such as Firebird `parse.y` or MySQL/MariaDB `sql_yacc.yy`. Writing a parser for a published language uses no one's copyrighted code, so the human/legal approval gate, role separation, per-production provenance record and build check, paraphrasing requirement and licensing open items are removed. [Grammar sources](../dialect-parser/compiler-design.md#grammar-sources-decision-z8) |
| Limits: the library sets no default or mandatory input-byte, AST-depth or node-count limit; a consumer may pass optional limits per request. Traversal is iterative; a native parser failure on extreme input is a typed parse failure. Cancellation is supported. | User decision 2026-12-11. Latency follows input size (r ≈ 0.82 on PostgreSQL); ScriptDom costs 3.0 ms on a 1,463 B template; maximum observed depth was 18. Consumers use these to choose their own limits. |
| SQL Server targets 2008 (compatibility level 100) through 2022 (160); the declared version selects TSql100–TSql160; syntax invalid for it is a typed parse failure. | User decision 2026-12-11. SQL Server 2008 and 2008 R2 are past Microsoft extended support, which ended July 2019 (Microsoft Learn lifecycle: [2008](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008), [2008 R2](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2), extended end 7/10/2019 6:59:59 AM PT); noted, not a blocker. |
| SQL Server adapter pins `QUOTED_IDENTIFIER ON`; a declared OFF returns `unsupported` (Decision Z6e). | The setting changes `"x"` from identifier to string literal and therefore the token boundaries. |
| SQL Server binding evidence matches placeholders by `@name`; no rewrite. | `@name` and `DECLARE` variables are the same AST node (`VariableReference`). `DECLARE` and every `SET` except `SET NOCOUNT ON\|OFF` stay non-CRUD (Decision Z6h), so every `@name` in an allowed batch is a parameter. |
| Fingerprint is optional evidence, not a gate. | It detects OR, UNION and stacked breakouts but misses comment truncation and constant-only changes on PostgreSQL. |

Measured cost on the POC hosts: PostgreSQL full analysis p50 159 µs, p95 640 µs, p99 1.37 ms, 21.5 KB per call. SQL Server 116 µs to 3.0 ms by size, 39–347 KB per call, and about 11 internal parser exceptions per call. These are in-process microbenchmarks, not service p95. [PostgreSQL POC](research-sql-safety/poc-crud-analyzer/README.md) · [SQL Server POC](research-sql-safety/poc-mssql-analyzer/README.md)

## REST API Adoption boundary

The REST API currently passes caller SQL and a parameter dictionary to Dapper (`BaseDataHelper.cs`). Dapper replaces `{=name}` tokens with numeric or boolean literals after any analysis. SqlClient sends the full text as one `sp_executesql` call or raw batch without splitting. For PostgreSQL, Npgsql 9.0.4 receives `@name` placeholders, splits the text on top-level semicolons and rewrites each `@name` or `:name` that matches a parameter, case-insensitively, to `$n` numbered per statement; a name with no matching parameter is left in the text ([Npgsql 9.0.4 `SqlQueryParser`](https://github.com/npgsql/npgsql/blob/v9.0.4/src/Npgsql/SqlQueryParser.cs)). The server would therefore receive text the analyzer never saw. Decision Z6i closes this gap: **the analyzed text is the executed text.**

The consumer must therefore:

1. Reject `{=` tokens before analysis (Dapper literal substitution).
2. PostgreSQL: rewrite `@name` to `$n` as described below, then analyze and execute the identical rewritten text. SQL Server: no rewrite; `@name` is native (`VariableReference`).
3. Supply binding evidence from the actual parameter dictionary (Decision Z6j). A placeholder with no dictionary entry rejects with `SQLS_UNBOUND_PARAMETER`.
4. Execute only `allow_candidate`; treat `indeterminate` as reject under the strict profile.
5. Batches: a request with several statements passes only when every statement passes (Decision Z6g). The adoption layer executes exactly the analyzed statements, in order, and nothing else.
6. Return HTTP 400 ProblemDetails with the batch decision, per-statement decisions and reason codes; never echo parameter values.
7. Reject dialects without a qualified adapter unless the API Owner enables a per-connection override, which logs a warning.
8. Remove the regex `SqlInjectionHelper` from the gated endpoint once the analyzer gate is active for that dialect.

### PostgreSQL named-placeholder rewrite (Decision Z6i)

PostgreSQL's grammar parses `@id` as the prefix operator `@` (absolute value) applied to column `id` ([PostgreSQL math operators](https://www.postgresql.org/docs/18/functions-math.html)), so the raw legacy text cannot be analyzed as the server would see it. Npgsql sends SQL unchanged only in positional mode: "your SQL can therefore be sent to the database as-is, without any manipulation" ([Npgsql basic usage](https://www.npgsql.org/doc/basic-usage.html#positional-and-named-placeholders)). In that mode a semicolon is not split; Npgsql sends it and PostgreSQL errors, because a Parse message carries one statement ([Npgsql 9.0.4 `NpgsqlCommand.ProcessRawQuery`](https://github.com/npgsql/npgsql/blob/v9.0.4/src/Npgsql/NpgsqlCommand.cs) · [PostgreSQL extended query protocol](https://www.postgresql.org/docs/18/protocol-flow.html#PROTOCOL-FLOW-EXT-QUERY)). Multiple statements use `NpgsqlBatch`, which wraps the batch in an implicit transaction when no explicit transaction exists ([Npgsql batching](https://www.npgsql.org/doc/basic-usage.html#batching)).

```mermaid
sequenceDiagram
  participant R as REST API adoption layer
  participant S as PostgreSQL package: own lexer and IPlaceholderRewriter
  participant A as Analyzer and CRUD profile v2
  participant N as Npgsql 9.0.4
  R->>R: Reject {= token
  R->>S: Scan request text
  S-->>R: Tokens with byte spans and statement spans
  R->>R: Replace each Op token @ directly followed by an identifier token whose name is in the dictionary with $k, k numbered per statement
  R->>A: Analyze the rewritten text with per-statement positional binding evidence
  A-->>R: Batch and statement decisions
  R->>N: allow_candidate only: NpgsqlBatch, one command per statement span, unnamed parameters in $k order
  N-->>R: Result sets
```

| Step | Rule |
|---|---|
| Recognize a placeholder | An operator token exactly `@`, immediately followed with no intervening byte by an identifier or keyword token. Tokens come from the PostgreSQL package's own lexer, differential-tested against libpg_query (Decision Z7), so `@` inside a string, dollar-quoted string, quoted identifier or comment is never rewritten. `@@`, `@>`, `<@` and other multi-character operators are not placeholders. |
| Match a name | Match the identifier against the request dictionary case-insensitively (ordinal ignore-case), which is the comparison Npgsql's named mode uses today. A dictionary with two keys that differ only in case rejects the request. |
| Number | Number distinct names `$1`, `$2`, … in order of first occurrence **per statement**; a repeated name reuses its number. The statement boundaries are the top-level `;` tokens of the package's own lexer over the original text; after the rewrite the pipeline checks that they equal libpg_query's statement spans of the rewritten text and returns `unsupported` on any difference (architect R&D, Decision Z7). This matches what Npgsql's named mode produced per statement. |
| Unknown name | `@name` with no dictionary entry rejects with `SQLS_UNBOUND_PARAMETER` (Decision Z6j). Npgsql would have left `@name` in place as the absolute-value operator; the stricter rule prevents a silent change of meaning. Write `@ x` or `abs(x)` for the operator. |
| Unused dictionary entry | Allowed (architect R&D, not user-stated): an unused value is not bound, not sent and reported as a name-only fact. It cannot reach SQL text or the server, and consumers often send one shared dictionary. |
| `:name` | Not a placeholder in the gated endpoint (architect R&D). It is left in the text, PostgreSQL rejects it as a syntax error, and the request is not executed. Npgsql's named mode accepted `:name`; consumers that use it switch to `@name`. |
| Analyze | The analyzer receives the rewritten text as `server_sql`, with positional binding evidence per statement built from the dictionary. |
| Execute | Execute one `NpgsqlBatchCommand` per parser statement span, whose text is the exact byte slice of the analyzed text, with unnamed `NpgsqlParameter` values in `$k` order. A slice never contains a top-level semicolon, so Npgsql neither splits nor rewrites it: a command with parameters is sent as-is in positional mode, and a command with no parameters and no semicolon keeps its text unchanged ([Npgsql 9.0.4 `SqlQueryParser`](https://github.com/npgsql/npgsql/blob/v9.0.4/src/Npgsql/SqlQueryParser.cs)). Explicit `BEGIN`/`COMMIT` statements are batch commands like any other. |
| Invariant | **Analyzed text == executed text**: every SQL byte the server receives is the byte at the same position of the analyzed text, every analyzed statement executes exactly once in order, and no other SQL is sent. A unit test with a driver spy asserts it for each golden. |
| Spans | Report spans refer to the rewritten text. The adoption layer keeps a map from rewritten spans to original spans for error messages. |

SQL Server: SqlClient sends the text unchanged and `@name` is a native parameter, so analysis runs on the request text as is. Firebird (future adoption): FirebirdClient rewrites every `@name` outside single and double quotes to `?`, without recognizing comments, and the server accepts only positional `?` ([FirebirdClient `NamedParametersParser`](https://github.com/FirebirdSQL/NETProvider/blob/master/src/FirebirdSql.Data.FirebirdClient/Common/NamedParametersParser.cs)). The Firebird adoption applies the same pattern: rewrite `@name` to `?` with the Firebird package's own lexer tokens (~~ported Firebird lexer~~, superseded by Decision Z7), build positional parameters in occurrence order (a repeated name appears once per occurrence), analyze and execute the identical text, and reject a rewritten text that still contains `@` anywhere, because the provider would rewrite it again.

Open items for the adoption stories (not verified here): (1) a designated real-database test confirms that `BEGIN; UPDATE ...; COMMIT` sent as three `NpgsqlBatchCommand`s behaves as one explicit transaction inside Npgsql's batch; (2) the response shape for a batch equals what the legacy Dapper path returned for the same SQL (rows of the first result set), checked with a mocked driver first; (3) whether any consumer sends `:name` placeholders today; (4) for Firebird, whether DSQL executes one statement per prepare, so a batch runs as one command per statement inside one transaction.

Decisions 2026-12-11: only `POST /api/sql/{connectionId}/query` is gated in this phase. SQL built by `EntityController` is trusted code and parked for a later epic.

No consumer code changes are in scope for the analyzer epics. The REST API Adoption epic owns them.

Firebird (SQL Account) is second in the SQL Safety order after PostgreSQL (Decision O4, see the [dialect roadmap](dialect-roadmap-v1.md)) and reuses the framework (Core and Toolkit). ~~Its front end ports Firebird's official btyacc grammar `src/dsql/parse.y` and lexer to .NET after a license gate (Decision Z6a, [compiler design](../dialect-parser/compiler-design.md#firebird-grammar-port-decision-z6a)).~~ Since Decision Z7 (2026-12-15) its package is the first own-parser package: our own lexer and recursive-descent + Pratt parser written from the Firebird Language Reference under the [grammar-source rule](../dialect-parser/compiler-design.md#grammar-sources-decision-z8) (Decision Z8 removed the former approval gate). It proves the Toolkit, and the framework contracts freeze after it. An optional engine prepare check remains a designated real-database test whose side effects still need a POC. [Digest](research-sql-safety/digests/firebird-r1-1.md)

SQL Anywhere is in the plan since 2026-12-14 (Decision N1 supersedes the 2026-12-11 parking; it is third in the SQL Safety order PostgreSQL → Firebird → SAP SQL Anywhere per Decision O4, ~~and stories without engine evidence stay `refined: false`~~). Decision (R&D, 2026-12-15): SQL Anywhere is active in O4 order; RealDb qualification waits for a DevOps engine. The 2026-12-11 check found a client-only installer, so only the qualification story (engine and ODBC differential) waits; the offline stories proceed. It uses a recursive-descent front end with Pratt expression parsing over direct ODBC command text, written from SAP's SQL Reference because the engine grammar is closed source (Decision Z6a), as an own-parser package on the Toolkit (Decision Z7). Each request owns its token and node storage and introduces no locks or shared mutable caches. The first parser stories of all three dialects can proceed in parallel after the framework epic delivers Core and the Toolkit. [SQL Anywhere profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-profile-v1.md)

## Framework and dialect packages

Decision Z7 (user, 2026-12-15). The authoritative design is the [compiler design](../dialect-parser/compiler-design.md#framework-and-dialect-packages-decision-z7); this section fixes the architecture boundaries.

| Package | Role | Engine |
|---|---|---|
| `Beehexa.SqlSecure.Abstractions` | Contracts, IR types, interfaces | — |
| `Beehexa.SqlSecure.Core` | Registry, analysis pipeline, report materialization, `ICrudProfileEvaluator` (profile v2) | — |
| `Beehexa.SqlSecure.Core.Conformance` | Test-only conformance kit (E1–E6, oracles, `RealDb` harness) | — |
| `Beehexa.SqlSecure.Syntax` | Toolkit: LexerKit, `RecursiveDescentParser` + Pratt, head classifier, `FeatureSet` | — |
| `Beehexa.SqlSecure.Dialect.PostgreSql` | First consumer of the framework | libpg_query (vendor) + own lexer and rewriter |
| `Beehexa.SqlSecure.Dialect.Firebird` | First own-parser package; contracts freeze after it | own |
| `Beehexa.SqlSecure.Dialect.SqlAnywhere` ~~(parked)~~ | Own-parser package; active in O4 order; RealDb qualification waits for a DevOps engine | own |
| `Beehexa.SqlSecure.Dialect.MySql` | Own-parser package | own |
| `Beehexa.SqlSecure.Dialect.MariaDb` | Subclass of MySQL (shared engine lineage) | own |
| `Beehexa.SqlSecure.Dialect.SqlServer` | 2012–2022 and 2008 as version values | ScriptDom (vendor) |

```mermaid
flowchart LR
  API[REST API adoption] --> CORE[Core]
  API -. "registers shipped packages" .-> PKG
  KIT["Core.Conformance (tests)"] --> CORE
  CORE --> ABS[Abstractions]
  SYN["Syntax (Toolkit)"] --> ABS
  subgraph PKG["Dialect packages"]
    PG[Dialect.PostgreSql]
    FB[Dialect.Firebird]
    SA[Dialect.SqlAnywhere]
    MY[Dialect.MySql]
    MA[Dialect.MariaDb]
    SS[Dialect.SqlServer]
  end
  MA --> MY
  PKG --> ABS
  PKG --> SYN
```

Arrows point from a package to what it depends on. PostgreSQL and SQL Server use only LexerKit and the head classifier from the Toolkit. Rules:

- **Dependency direction.** Dialect packages depend on Abstractions and the Toolkit; Core never depends on a dialect package and finds packages only through the registry. The REST API depends only on Core and registers the packages it ships.
- **Extension without modification.** Adding dialect N+1 is a new package plus registration, following the [checklist](../dialect-parser/compiler-design.md#how-to-add-dialect-n1). A change that needs a new IR fact kind is a Core contract version bump; a new parser hook goes into the Toolkit with a default that leaves existing dialects unchanged.
- **Engine swap.** A package can replace its engine behind `IDialectFrontEnd`, for example an own PostgreSQL parser (option B, the documented runner-up), without changing Core, the evaluator or the consumer.
- **Contract freeze.** The contracts, IR and conformance kit are drafted with the PostgreSQL package and frozen after the Firebird package. Decision (R&D, 2026-12-15): the product owner (the user) approves contract version 1.0 as a human-in-the-loop sign-off, and the build guards the baseline with `Microsoft.CodeAnalysis.PublicApiAnalyzers` (`PublicAPI.Shipped.txt` and `PublicAPI.Unshipped.txt` per package: Abstractions, Core, Syntax).
- **Licensing.** Every own-parser package (Firebird, SAP SQL Anywhere, MySQL, MariaDB) follows the [grammar-source rule](../dialect-parser/compiler-design.md#grammar-sources-decision-z8) (Decision Z8): written by us from the official syntax documentation, with no source code copied from GPL/IPL/IDPL engine sources. Vendor packages ship libpg_query (BSD-3 and PostgreSQL License, native binaries per OS and architecture) and ScriptDom (MIT).

The [dialect roadmap](dialect-roadmap-v1.md) records implementation order and per-product gates. The [spec index](spec-v1.md) owns navigation to the behavior contracts.
