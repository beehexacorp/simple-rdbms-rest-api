# Compiler and dialect adapter design

Status: proposed design, aligned with CRUD profile v2 (Decision Z6, user, 2026-12-14) and the **extensible dialect compiler front-end framework (Decision Z7, user, 2026-12-15)**. This document is the authoritative design of the framework: its packages, contracts, extension points, version model, grammar-source rule and test oracles. The evidence behind it is in the [dialect compiler research report](../bmad-output/research-dialect-compiler/research-dialect-compiler.md). The [front end algorithm](frontend-algorithm.md) specifies scanner, grammar, scope binding and literal-role classification. The [compiler research](compiler-research.md) keeps the earlier parser comparison for the five database products in this repository. The [offline probe](parser-probe.md) records initial PostgreSQL and T-SQL AST evidence.

| Date | Decision | Effect on this design |
|---|---|---|
| 2026-12-14 | Decision Z6a (user): each dialect has its own front end, learned from the engine's authoritative grammar | Kept as intent. Its means for Firebird (port `parse.y` with btyacc tables) is superseded by Z7. |
| 2026-12-15 | **Decision Z7 (user): extensible dialect compiler front-end framework.** Option C (hybrid) built on option B's architecture, from the [research recommendation](../bmad-output/research-dialect-compiler/research-dialect-compiler.md#executive-answer) | Library-based plug-in design: Core, Toolkit and one dialect package per dialect. PostgreSQL and SQL Server wrap their vendor parsers. Firebird, SAP SQL Anywhere, MySQL and MariaDB get our own lexer and recursive-descent + Pratt parsers. Vendor parsers, permissive grammars and DevOps-provided engines are differential oracles. ~~Firebird is clean-room;~~ nothing is ported from `parse.y` (clean-room wording struck by Decision Z8). |
| 2026-12-15 | Decision (R&D, 2026-12-15): SAP SQL Anywhere is active in O4 order; RealDb qualification waits for a DevOps engine. The 2026-12-11 check found a client-only installer ([SAP engine check](../bmad-output/research-sql-safety/sap-engine-r4/README.md)); per the repository rules a missing environment never blocks implementation. | The former "(parked)" labels are struck. Only the SQL Anywhere qualification story (engine and ODBC differential) waits for the engine; the offline package proceeds in plan order. |
| 2026-12-15 | Decision (R&D, 2026-12-15): the Npgquery spike (PostgreSQL epic spike 5) is time-boxed to 1 working day. If Npgquery lacks PostgreSQL 18 support or scanner access, the spike records the fallback for the PostgreSQL package: a pinned libpg_query build, or option B ([runner-up](#parser-implementation-strategy)) for that package only. | Either fallback is a package-internal change behind `IDialectFrontEnd` ([engine swap](#how-to-add-dialect-n1)); Core, the IR and the consumer stay unchanged. |
| 2026-12-15 | **Decision Z8 (user): grammar sources are a code-review rule, not a gate.** Our own parsers are written from each engine's public syntax documentation; nothing needs approval. | The clean-room protocol, its human/legal approval gate, the role-separation rule, the per-production provenance record and build check, the paraphrasing requirement and the licensing open items are removed. One rule replaces them: [Grammar sources](#grammar-sources-decision-z8). Firebird spike 3 and MySQL and MariaDB spike 1 are dropped. |

## Framework and dialect packages (Decision Z7)

**Answer first.** SQL Analysis is one framework with plug-in dialect packages. Core owns the contracts, the shared closed intermediate representation (IR), the registry, the analysis pipeline and the CRUD profile v2 evaluator. The Toolkit owns the reusable lexer and parser machinery. Each dialect is one library that implements a fixed set of interfaces and registers itself by family name. Adding a dialect, or a version of an existing dialect, changes no Core file, no evaluator rule and no REST API code.

### Components

| Package (one library each) | Owns | Depends on |
|---|---|---|
| `Beehexa.SqlSecure.Abstractions` | Public contracts: `DialectId`, `SourceText`, `Token`, `SyntaxResult`, the IR types, `IDialectPackage`, `IDialectFrontEnd`, `IIrMapper`, `IDialectRules`, `IPlaceholderRewriter`, `IDialectRegistry`, `ICrudProfileEvaluator`, `AnalysisRequest`, `AnalysisReport` | nothing |
| `Beehexa.SqlSecure.Core` | `IDialectRegistry` over keyed DI, `AnalysisPipeline` (validate → rewrite (optional) → parse → map to IR → facts → report), report materialization from IR, the `ICrudProfileEvaluator` for profile v2 (shared validation theory), the public `ISqlAnalyzer` façade | Abstractions |
| `Beehexa.SqlSecure.Core.Conformance` (test-only, owned by Core) | Conformance test kit: the shared golden contract, the E1–E6 harness, the oracle adapter interface and the opt-in `RealDb` harness. Every dialect package runs it. | Abstractions, Core |
| `Beehexa.SqlSecure.Syntax` (Toolkit) | LexerKit: a `ref struct` span cursor driven by a per-dialect `LexerSpec`. `RecursiveDescentParser` base with virtual productions and a Pratt expression engine. Head classifier. `FeatureSet` version-flag plumbing. | Abstractions |
| `Beehexa.SqlSecure.Dialect.PostgreSql` | Vendor-backed front end (libpg_query through Npgquery), our own PostgreSQL lexer on LexerKit, the `@name`→`$n` rewriter, IR mapper, rules | Abstractions, Syntax (LexerKit and head classifier only) |
| `Beehexa.SqlSecure.Dialect.Firebird` | Own lexer and recursive-descent + Pratt parser, `@name`→`?` rewriter, IR mapper, rules | Abstractions, Syntax |
| `Beehexa.SqlSecure.Dialect.SqlAnywhere` ~~(parked)~~ (active in O4 order; RealDb qualification waits for a DevOps engine) | Own lexer and parser from SAP's SQL Reference, IR mapper, rules | Abstractions, Syntax |
| `Beehexa.SqlSecure.Dialect.MySql` | Own lexer and parser, IR mapper, rules | Abstractions, Syntax |
| `Beehexa.SqlSecure.Dialect.MariaDb` | Subclass of the MySQL package's parser and lexer spec (shared engine lineage) | Abstractions, Syntax, Dialect.MySql |
| `Beehexa.SqlSecure.Dialect.SqlServer` | Vendor-backed front end (ScriptDom `TSqlParser.Create(SqlVersion, true)`), IR mapper, rules | Abstractions, Syntax (head classifier only) |

Package names are proposals, not registered packages. No dialect package references another dialect package, except MariaDB → MySQL. Core never references a dialect type. Oracle is set aside and has no package.

```mermaid
flowchart TB
  subgraph Consumer["REST API adoption layer (unchanged when a dialect is added)"]
    API["POST /api/sql/{connectionId}/query"]
  end
  subgraph Core["Abstractions + Core (dialect-agnostic)"]
    REG["IDialectRegistry: Resolve(DialectId)"]
    PIPE["AnalysisPipeline"]
    IR["Shared closed IR + DialectNode escape"]
    VAL["ICrudProfileEvaluator (profile v2)"]
    KIT["Conformance kit (test-only)"]
  end
  subgraph Toolkit["Syntax (Toolkit)"]
    LEX["LexerKit + LexerSpec"]
    RD["RecursiveDescentParser + Pratt + head classifier"]
    FEAT["FeatureSet"]
  end
  subgraph Packages["Dialect packages"]
    PG["PostgreSql: libpg_query + own lexer + @name→$n"]
    FB["Firebird: own lexer + RD parser + @name→?"]
    SA["SqlAnywhere: own"]
    MY["MySql: own"]
    MA["MariaDb: extends MySql"]
    SS["SqlServer: ScriptDom"]
  end
  API --> REG
  REG --> PG & FB & SA & MY & MA & SS
  PG & FB & SA & MY & MA & SS -- "IIrMapper" --> IR
  PIPE --> IR --> VAL
  FB & SA & MY & MA --> RD
  PG & FB & SA & MY & MA --> LEX
  RD --> FEAT
  KIT -. "runs against every package" .-> Packages
```

### Runtime selection

The consumer declares the dialect family, server version and pinned settings of the connection. The registry resolves exactly one package by family and asks it whether it supports the version and settings. A family with no declared version is `unsupported`; the registry never falls back to the latest version, because the gate must not guess (Decision Z6e).

```mermaid
sequenceDiagram
  participant C as REST API consumer
  participant R as IDialectRegistry (Core)
  participant P as IDialectPackage (for example Firebird)
  participant W as IPlaceholderRewriter (package, optional)
  participant F as IDialectFrontEnd (Firebird 3.0 FeatureSet)
  participant M as IIrMapper (package)
  participant E as ICrudProfileEvaluator (Core)
  C->>R: Resolve(DialectId("firebird", 3.0.12, settings))
  R->>P: Supports(id)
  P-->>R: Supported, or Unsupported(version or setting)
  R-->>C: front end, rules and rewriter for this DialectId (cached singletons)
  C->>W: Rewrite(request text, parameter names)
  W-->>C: server text, positional binding map, span map, or SQLS_UNBOUND_PARAMETER
  C->>F: Parse(server text, limits, ct)
  F-->>M: Complete(tree), or Failed(failure, recognizedHeads), or Unsupported(reason)
  M-->>C: IrBatch with coverage (via Core report materialization)
  C->>E: Evaluate(report, binding evidence, rules)
  E-->>C: per-statement and batch decisions with SQLS_* reasons
```

Front ends are thread-safe singletons per `DialectId`, created once by the registry and cached. Every request owns its token list, parser stack and tree; no lock is needed.

### Composition model: base language, dialect, version

| Level | Where it lives | What it contains | Rule |
|---|---|---|---|
| Base language | Toolkit `RecursiveDescentParser` | CRUD-shaped SQL core: query expression, joins, subqueries, set operations, CTE skeleton, Pratt expression engine, head classifier | Not ISO-complete; it is the shape all six targets share. |
| Dialect | One package per family | A parser subclass that overrides only the productions that differ, plus a `LexerSpec` (quotes, comment forms, executable comments, operator characters, keyword table with categories) | Inheritance across families only where the engines share lineage: **MariaDB ← MySQL**. Versions of one family share one package. |
| Version | Immutable `FeatureSet` per (family, version, settings) | Boolean capability flags such as `OffsetFetch`, `MultiRowReturning`, `SkipLocked`, each with a threshold taken from release notes or keyword change lists | Productions check flags and **never branch on version numbers**. A construct whose flag is off fails with `invalid_for_version`. Flags default off. |

Engines keep one evolving grammar per product and gate versions inside it; only Microsoft's tooling parser keeps one grammar copy per version ([research §1](../bmad-output/research-dialect-compiler/research-dialect-compiler.md#1-how-real-engines-and-compilers-parse-q1)). Vendor-backed packages map their own version model onto the same `DialectId`:

- SQL Server: `SqlVersion` selects `TSql100Parser` … `TSql160Parser` through `TSqlParser.Create`. SQL Server 2008 is the `TSql100` value in the same package. Architect R&D, not user-stated: when the declared version's parser fails, the package re-parses with the newest supported parser; if that one accepts, the failure kind is `invalid_for_version`, otherwise `syntax_error`. The re-parse only classifies the failure and never produces `Complete`.
- PostgreSQL: libpg_query is pinned to one PostgreSQL major, so the package declares that major as its whole supported range.

### Contracts and parse results

| Contract | Shape (prose, not product code) | Rules |
|---|---|---|
| `DialectId` | Family name, server `Version`, `DialectSettings` (the Z6e pinned values: `standard_conforming_strings`, `QUOTED_IDENTIFIER`, Firebird SQL dialect, `sql_mode`, encoding) | Family names are lower-case invariants: `postgresql`, `firebird`, `sqlanywhere`, `mysql`, `mariadb`, `sqlserver`. A missing version or setting is `unsupported`. |
| `SourceText` | Immutable UTF-16 text plus the original UTF-8 byte map | Spans are half-open. The text is never normalized before lexing. Report spans are UTF-8 byte offsets ([API contract](api-contract.md#report-shape)). |
| `Token` | `Kind`, `Channel` (code, comment, whitespace, executable comment), `Span`, `KeywordId?` | Every character belongs to exactly one token. A string or comment is one token. |
| Lexer (own packages) | `ref struct` cursor over `ReadOnlySpan<char>`, driven by the package's `LexerSpec`, with `SearchValues` for delimiter scans | No allocation per token beyond the token list. A lexer error is a `SyntaxFailure`, never a skipped character. |
| `IDialectFrontEnd.Parse` | Returns `SyntaxResult`: `Complete(tree)`, `Failed(failure, recognizedHeads)` or `Unsupported(reason)` | **Never throws for input errors.** Must consume the input to EOF. **Recovery never counts as success.** |
| `SyntaxFailure` | `Kind` (`lexical_error`, `syntax_error`, `unexpected_eof`, `invalid_for_version`, `native_failure`), position, expected-token set when known | The first unexpected token ends the parse. Native messages are not copied into the report. |
| `recognizedHeads` | The statement heads the Toolkit head classifier found on the token stream, for example `DROP TABLE` | Reported as diagnostics with certainty `inferred`. They explain a failure; they never make a statement `allow_candidate`. |
| Dialect syntax tree | Package-private, immutable, parent-less nodes with spans; a vendor-backed package keeps the vendor tree here | Never crosses the package boundary. |
| `IIrMapper` | Maps a `Complete` tree to an `IrBatch` | Every native node maps to an IR node or to a `DialectNode`. The literal role is set at the mapping site. Scope ownership (query blocks, targets, sources) is resolved here, because visibility is a dialect grammar fact. |
| IR (Core) | `IrBatch` → `IrStatement` (category, head, span, query blocks, targets, sources, `WherePresence` per write target, `LiteralSite[]` with role and kind, `Placeholder[]`, `Call[]`, `Effect[]`, pagination, `Coverage`) | Closed set of fact kinds. `DialectNode` carries the native kind and span and forces the statement's coverage to `partial`. A dialect that needs a new IR kind requires a Core version bump. |

Mapping to the public [report status](api-contract.md#report-status-and-coverage):

| `SyntaxResult` | Analyzer status | Profile v2 effect |
|---|---|---|
| `Complete`, every node mapped | `complete` | Evaluated normally |
| `Complete`, any `DialectNode` | `partial`, `SQLS_UNKNOWN_COVERAGE` scoped to the node | `indeterminate` unless a proven prohibition applies |
| `Failed` with `lexical_error`, `syntax_error`, `unexpected_eof` or `invalid_for_version` | `invalid` with that diagnostic code | `indeterminate` (unknown coverage); strict consumers reject |
| `Failed` with `native_failure` (vendor engine gave no stable kind) | `parse_rejected` | `indeterminate` |
| `Unsupported` (version, setting, multi-batch `GO`, unmodelled mode) | `unsupported` | `indeterminate` |

Core materializes the `AnalysisReport` from the `IrBatch`. Packages never build report JSON, so the report shape is identical for every dialect.

### Extension points

Short C# signatures; a sketch, not product code. Full contract table: [research §8.5](../bmad-output/research-dialect-compiler/research-dialect-compiler.md#85-extension-points-c-signatures-sketch).

```csharp
public readonly record struct DialectId(string Family, Version ServerVersion, DialectSettings Settings);

public interface IDialectPackage {                       // one per dialect library
    string Family { get; }
    VersionRange SupportedVersions { get; }
    DialectManifest Manifest { get; }                     // adapter capability manifest (adapter-conformance.md)
    DialectSupport Supports(DialectId id);
    IDialectFrontEnd CreateFrontEnd(DialectId id);
    IDialectRules GetRules(DialectId id);
    IPlaceholderRewriter? GetRewriter(DialectId id);
}
public interface IDialectFrontEnd { SyntaxResult Parse(SourceText text, AnalysisLimits? limits, CancellationToken ct); }
public interface IIrMapper { IrBatch Map(SyntaxTree tree); }   // package-internal; reached through SyntaxResult
public interface IDialectRules {
    PlaceholderStyle Placeholders { get; }
    IReadOnlyDictionary<string, StatementCategory> StatementHeads { get; }
    LiteralRoleMap LiteralRoles { get; }
    TransactionControlPolicy TransactionControl { get; }
    IReadOnlySet<string> SessionEffectBuiltins { get; }
    PinnedSettings Pinned { get; }
}
public interface IPlaceholderRewriter { RewriteResult Rewrite(SourceText requestText, ParameterNames names); }
public interface IDialectRegistry { DialectResolution Resolve(DialectId id); }   // keyed DI: AddKeyedSingleton<IDialectPackage>(family)
public interface ICrudProfileEvaluator { BatchDecision Evaluate(AnalysisReport report, BindingEvidence evidence, IDialectRules rules); }

// Toolkit: abstract class RecursiveDescentParser<TFeatures> with virtual ParseStatement, ParseQueryExpression,
// ParseTableReference, ParsePrefix, ParseInfix, Precedence, ParseRowLimit, ParseLockingClause, ClassifyHead;
// sealed record LexerSpec(...); sealed record FeatureSet(...) built from (family, version, settings).
```

Each package ships one registration method, for example `services.AddSqlSecureFirebird()`. When a new dialect needs a hook the Toolkit lacks, the hook is added to the **Toolkit** with a default that keeps existing dialects unchanged; Core is not touched, and the conformance kit proves that existing dialects did not change.

### Validation: shared theory, dialect content

Validation stays CRUD profile v2. Core's `ICrudProfileEvaluator` holds every rule; each package supplies only content through `IDialectRules`. The evaluator never references a dialect type and has no per-dialect branch.

| Shared rule (Core evaluator, [profile v2](crud-security-profile.md)) | Dialect content (`IDialectRules`) |
|---|---|
| Every runtime value is a bound parameter | `PlaceholderStyle`: `$n` (PostgreSQL), `@name` (SQL Server), `?` (Firebird, MySQL server prepare) |
| No value-position literal outside allowlisted roles | `LiteralRoleMap`: which native nodes are `row_limit_count`, `row_offset_count`, `sort_key_ordinal`, `exists_projection`, `null_assignment_source` (for example Firebird `FIRST n`/`SKIP n`) |
| No DDL or non-CRUD statement | `StatementHeads`: native head → category, for example Firebird `EXECUTE BLOCK` → procedural |
| `UPDATE`/`DELETE` need `WHERE` | none; the IR records `WherePresence` per write target and the mapper decides which native clause is that target's `WHERE` |
| Transaction control allowed per dialect | `TransactionControlPolicy` ([table](crud-security-profile.md#transaction-control-and-session-statements)) |
| Prohibited session effect | `SessionEffectBuiltins`, for example PostgreSQL `set_config`, Firebird `RDB$SET_CONTEXT` |
| Pinned session settings (Z6e) | `PinnedSettings`; a declared non-default value is `unsupported` |
| A batch passes when every statement passes (Z6g) | none; Core only |

### Placeholders and rewriters

Placeholder rewriting is a dialect-package responsibility behind `IPlaceholderRewriter`. The REST API calls `GetRewriter(id)?.Rewrite(...)`, then analyzes and executes the returned server text, so the analyzed text is the executed text (Decision Z6i).

| Package | Request form | Server form | Rewriter |
|---|---|---|---|
| PostgreSQL | `@name` | `$n`, numbered per statement | Our own PostgreSQL lexer finds `@` directly followed by an identifier token outside strings, dollar quotes, quoted identifiers and comments; `@@`, `@>` and `<@` are operators. Rules: [REST API Adoption boundary](../bmad-output/architecture-v1.md#rest-api-adoption-boundary). Differential-tested against libpg_query. |
| SQL Server | `@name` | `@name` (native) | none |
| Firebird | `@name` | `?` positional, occurrence order | Our own Firebird lexer's tokens |
| MySQL, MariaDB | `@name` or `?` | `?` | Specified with the MySQL adoption (open item) |
| SAP SQL Anywhere | ODBC command text | unchanged | none in v1 (open item) |

### How to add dialect N+1

| Step | Write (new, in the new package) | Reuse (unchanged) |
|---|---|---|
| 1. Pin the target | Family name, supported version range, pinned settings with their official sources | `DialectId`, `DialectSettings` |
| 2. Name the sources | List the official syntax documentation and release notes the package is written from, and its oracles, following the [grammar-source rule](#grammar-sources-decision-z8) (Decision Z8: no approval step) | Grammar-source rule |
| 3. Lexer | `LexerSpec`: quotes, comments, executable comments, operators, keyword table with categories | LexerKit, `Token` contract |
| 4. Parser | Subclass of `RecursiveDescentParser` overriding only differing productions, or a vendor engine adapter behind `IDialectFrontEnd` | Base CRUD productions, Pratt engine, head classifier |
| 5. Versions | `FeatureSet` flags with thresholds from release notes | Flag plumbing, `invalid_for_version` |
| 6. IR mapping | `IIrMapper`: native node → IR fact, literal roles, scope ownership; anything else → `DialectNode` | IR, coverage rules |
| 7. Dialect rules | `IDialectRules`: placeholders, statement heads, literal roles, transaction control, session-effect built-ins, pinned settings | `ICrudProfileEvaluator`, batch rule |
| 8. Rewriter (only if the driver rewrites names) | `IPlaceholderRewriter` | Span-map contract |
| 9. Registration | `AddSqlSecure<Dialect>()` (keyed singleton by family) | `IDialectRegistry` |
| 10. Evidence | Goldens per version, a negative corpus, oracle configuration, opt-in `RealDb` cases (E1–E6 below) and the manifest | Conformance kit, `RealDb` harness |
| — | **No change** to Core, the evaluator or the REST API consumer. A pull request that adds a dialect and touches Core fails review. | — |

Swapping the engine of a package (for example replacing the libpg_query front end with an own parser, option B) is a package-internal change behind `IDialectFrontEnd`: the IR, the rules, the evaluator and the consumer stay unchanged, and the previous engine becomes that package's oracle.

### Test-oracle strategy

The claim "package X accepts the same CRUD language as engine Y version Z" needs six measured agreements, each reported with corpus size, source and engine build ([research §5](../bmad-output/research-dialect-compiler/research-dialect-compiler.md#5-correctness-strategy-for-own-parsers-q5)):

| # | Agreement | Gate | Own-parser package | Vendor-backed package |
|---|---|---|---|---|
| E1 | Production coverage of the bounded grammar | 100% rule coverage of the dialect's CRUD and transaction-control productions | required | measured as IR-mapper coverage of the native node kinds the CRUD goldens reach |
| E2 | Positive differential agreement against an oracle | zero structural disagreements (statement kind, target, statement count) | required | the vendor parser is the engine; agreement with a `RealDb` engine is optional evidence |
| E3 | Negative and out-of-scope agreement | every engine-accepted non-CRUD statement is recognized and rejected | required | required |
| E4 | Statement-boundary agreement | 100% | required | required |
| E5 | Token and literal-role agreement | 100%; this is the injection-relevant property | required | required (PostgreSQL: own lexer and rewriter against libpg_query) |
| E6 | Version gating | constructs newer than the declared version fail as `invalid_for_version` | required | SQL Server per `TSqlNNN` parser; PostgreSQL has one major |

| Package | Offline oracle (default test run) | Real-database oracle (opt-in `RealDb`, DevOps environment, cleanup per AGENTS.md) |
|---|---|---|
| PostgreSQL | libpg_query parse tree, parse locations and tokens (own lexer and rewriter) | protocol `Parse` per statement; `PREPARE` with a schema fixture |
| Firebird | Goldens written from the Language Reference and release notes | `isc_dsql_prepare` with a schema fixture; SQL extracted from firebird-qa (MIT) |
| SAP SQL Anywhere | Goldens from the SQL Reference | prepare only; never `PLAN()` on DML |
| MySQL, MariaDB | Oracle-authored grammars-v4 MySQL grammar (ANTLR C#, BSD-3), ambiguity-aware | `PREPARE` of a single statement |
| SQL Server | ScriptDom itself plus its MIT `TestScripts` | `SET PARSEONLY ON` / `SET NOEXEC ON` |

Oracles run only in tests; no oracle is ever on the request path. Real-database oracles never run in the default test command (AGENTS.md). Until its `RealDb` rows run, an own-parser story stays `refined: false` for the claim "same CRUD language as engine Y version Z"; the offline goldens still ship.

## Component boundaries (DDD and capability slices)

```mermaid
flowchart TD
  X[AnalysisRequest] --> N[Validate input and DialectId]
  N --> RG["IDialectRegistry: resolve package (Decision Z7)"]
  RG --> L[Package lexer: tokens, spans, channels]
  L --> P["Package front end: Complete, Failed or Unsupported"]
  P --> B["Package IIrMapper: scopes, targets, literal roles, DialectNode"]
  B --> V[Core: statement kind, literal role, WHERE presence and effect facts from IR]
  V --> H[Parameterization and provenance analyzer]
  H --> M[Attack pattern matcher]
  M --> Q[Immutable AnalysisReport]
  Q --> Z[ICrudProfileEvaluator with IDialectRules]
```

> **Superseded by Decision Z7 (2026-12-15); kept for history.** ~~Package naming is illustrative: `Beehexa.SqlSecure.Abstractions` (shared contracts); `Beehexa.SqlSecure.Core` (orchestration, visitor utilities and rule matcher); `Beehexa.SqlSecure.Dialect.PostgreSql`, `.Firebird`, `.MySql`, `.MariaDb`, `.SqlServer`, `.Oracle`, `.SqlAnywhere` as separate product adapters where implemented; `Beehexa.SqlSecure.Profiles.Crud` (optional pure reference profile); a shared test-kit and separate corpus.~~ The package list is now [Components](#components): the evaluator lives in Core, the Toolkit is `Beehexa.SqlSecure.Syntax`, and Oracle has no package. SQL Anywhere and Oracle appear in existing project code but have not been assessed; package names do not imply implemented support. No API endpoint integration is part of this deliverable.

Public façade: `Analyze(AnalysisRequest request, CancellationToken cancellationToken) -> AnalysisReport`, implemented by Core's `AnalysisPipeline`. `AnalysisRequest` contains immutable `SqlText`, the `DialectId` (family, server version, pinned settings) plus encoding and driver mode, `ParameterEvidence` (name/position, declared type, bind origin, value separately supplied yes/no, evidence trust), optional `TrustedTemplateEvidence`, feature selections and budgets. No implicit network I/O. Distinct `AnalyzeAsync` is needed only for an explicitly provided planner; never hide I/O inside `Analyze`. Naming and exact language binding are proposals, and all packages must use identical contract semantics and versioning.

## Exact algorithm and uncertainty propagation

1. Validate non-null inputs, valid encodings, SQL byte length and the requested `DialectId`. The registry resolves the package; the package's `Supports` rejects an unsupported version or setting as `unsupported`, never guessing a default version. Verify parameter declarations are bounded, unique and correctly cased according to dialect/driver.
2. Apply the package's scanner as a state machine: our own lexer on LexerKit with the package's `LexerSpec`, or the vendor scanner inside a vendor-backed front end. States cover code, identifiers, ordinary string, quoted identifier, escape string, dollar quote with exact delimiter, line comment, nested/non-nested block comment and executable/version comment as applicable. Emit token kind, raw byte range and channel; preserve nested depth and input offsets. MySQL/MariaDB executable comments require server/version-specific handling, not blind comment removal. Correct token semantics apply to exact encoding and mode. Do not normalize Unicode into different SQL or unescape whole input before lexing. If the lexer cannot match the database's scanner behavior, return unsupported.
3. Parse the whole input with `IDialectFrontEnd.Parse`. The result is `Complete`, `Failed(failure, recognizedHeads)` or `Unsupported`; parsing consumes input to EOF, and no recovery, truncation or leftover nontrivia text may produce `complete`. A construct whose `FeatureSet` flag is off fails with `invalid_for_version`. The analyzer parses server-form SQL only. A driver can rewrite named placeholders into server placeholders, so parsing raw driver SQL with the server parser is not equivalent. Under Decision Z6i the consumer performs that rewrite before analysis with the package's `IPlaceholderRewriter` (Decision Z7), and executes the identical text (for PostgreSQL `@name` → `$n`, for Firebird `@name` → `?`). No string-substitution of values.
4. The package's `IIrMapper` walks all nodes with lexical scope frames. Bind aliases and CTE names conservatively; resolve sources/targets, nested SELECT/INSERT/UPDATE/DELETE and DDL/utility nodes. Keep CTE write and root read separately. A native node with no IR mapping becomes a `DialectNode`: coverage `partial`, a path to the node and `SQLS_UNKNOWN_COVERAGE`; never silently treat its subtree as safe. Bind schema/object semantics only where trusted catalog evidence is supplied and explicitly scope its freshness.
5. Build the shared closed IR (Core types) preserving original dialect node/action and spans; never flatten away distinctions. A directed scope graph models CTE/subquery ownership; an explicit stack avoids unbounded process stack growth. Do not recursively expand CTE graphs.
6. Record WHERE presence for every UPDATE and DELETE target, nested ones included (Decision Z6d). A WHERE inside a scalar subquery does not count as the outer target's WHERE. The three-valued predicate interpretation of earlier drafts is superseded and kept only for history in the [front end algorithm](frontend-algorithm.md#4-predicate-semantics-and-row-bounds).
7. Inspect placeholders, literal nodes and trusted parameter metadata for each runtime value position. Record every literal with its grammar role and literal kind; the mapper sets the role at the mapping site from the package's `LiteralRoleMap`, and the profile's [literal role allowlist](crud-security-profile.md#literal-role-allowlist-z6b) decides which roles are allowed (Decision Z6b). Record function calls as facts (Decision Z6c). Check duplicate/missing/extra binding references and whether actual binding can be attested. Parameter metadata supplied by a caller is an assertion, not proof that the later execution uses identical SQL, driver, session and values. Define a statement/evidence digest binding exact SQL bytes, dialect, mode and parameter descriptors for downstream use; profile cannot by itself prevent substitution or time-of-check/time-of-use changes.
8. Run a deterministic versioned token/AST matcher for each enabled, versioned rule. A token match is scoped to code, comments or string as appropriate; a literal `DROP TABLE` in a string is not a DDL node. Each matcher reports category, exact match predicate, spans, source and limitations, without treating syntax as malicious intent. Multi-pattern automata can prefilter O(n + matches); verify AST constraints afterward. Complexity is output-sensitive; budget matches and never silently truncate into success.
9. Core materializes the immutable report from the IR: status, statement analyses, rule findings, injection signals, binding evidence, limitations, per-stage metrics, budget overflows and digest. `ICrudProfileEvaluator.Evaluate(report, evidence, rules)` maps findings to reference decisions. It never changes or executes the SQL. Distinguish parser failure, timeout, unsupported grammar, partial evidence and complete analysis.

## Parser implementation strategy

**Decision Z7 (user, 2026-12-15)** refines Decision Z6a: keep the intent (each dialect's front end matches its engine's language) and change the means. Where a permissively licensed vendor parser exists, the package wraps it. Elsewhere the package has our own lexer and recursive-descent + Pratt parser on the Toolkit, written from the published language under the [grammar-source rule](#grammar-sources-decision-z8) (Decision Z8) and checked against oracles (E1–E6). The shared Core owns the report contract, IR, visitors and evaluator; the package owns tokens, grammar and the mapping of native nodes to IR roles.

| Dialect (plan order, Decision O4) | Engine inside the package | Grammar source | Differential oracles | Status |
|---|---|---|---|---|
| Framework (Core + Toolkit) | — | — | Conformance kit with a Toolkit test grammar | Built with the PostgreSQL package as first consumer; contracts frozen after Firebird |
| 1. PostgreSQL 18.6 | **Vendor-backed:** [libpg_query 18.1.0](https://github.com/pganalyze/libpg_query/releases/tag/18.1.0) through [Npgquery 1.2.0](https://www.nuget.org/packages/Npgquery/1.2.0); **plus our own PostgreSQL lexer** on LexerKit for the `@name`→`$n` rewriter and the head classifier | PostgreSQL's `scan.l`/`gram.y` inside libpg_query (PostgreSQL License, BSD-3); the own lexer is written from the [lexical structure](https://www.postgresql.org/docs/18/sql-syntax-lexical.html) chapter and may adapt `scan.l` with attribution | libpg_query tokens and parse locations; `RealDb` protocol `Parse` and `PREPARE` | Reference dialect; [profile](postgresql-profile-v1.md) |
| 2. Firebird 3.0 (then 4.0, 5.0 flags) | **Own** lexer and RD + Pratt parser | Firebird Language Reference 3.0/4.0/5.0 and release notes. **`parse.y` is not ported or copied.** | Language Reference goldens; `RealDb` `isc_dsql_prepare`; firebird-qa SQL | First own-parser package; ~~Gate: clean-room protocol approved by a human/legal reviewer~~ no gate (Decision Z8) |
| 3. SAP SQL Anywhere 17 ~~(parked)~~ | **Own** | SAP SQL Anywhere 17 SQL Reference (closed source; no published grammar) | SQL Reference goldens; `RealDb` prepare only | [Profile](sql-anywhere-profile-v1.md); ~~`refined: false` until engine evidence exists~~ Active in O4 order; RealDb qualification waits for a DevOps engine (Decision (R&D, 2026-12-15)) |
| 4. MySQL 8.4 | **Own** | MySQL Reference Manual. `sql_yacc.yy` (GPLv2) is **never ported or copied**. | Oracle-authored grammars-v4 MySQL grammar (BSD-3); `RealDb` `PREPARE` | Planned |
| 5. MariaDB 11.x | **Own**, subclass of the MySQL package | MariaDB documentation. `sql_yacc.yy` (GPLv2) is **never ported or copied**. | MySQL oracle plus MariaDB-specific goldens; `RealDb` `PREPARE` | Planned |
| 6. SQL Server 2012–2022 | **Vendor-backed:** [Microsoft ScriptDom](https://github.com/microsoft/SqlScriptDOM) (MIT), `TSql110Parser`–`TSql160Parser` | Microsoft's ScriptDom grammars | ScriptDom `TestScripts`; `RealDb` `SET PARSEONLY ON` / `SET NOEXEC ON` | [Epic](../bmad-output/initiative-sql-analysis/tickets/epic-sql-server-analysis/epic-sql-server-analysis.md) |
| 7. SQL Server 2008 | Same package, `TSql100Parser` | as above | as above | Version value in the SQL Server package |

**Runner-up (documented): option B**, our own parser for PostgreSQL and SQL Server too. It becomes the better choice if native binaries become unacceptable in deployment, if ScriptDom's internal exception cost becomes a measured bottleneck, or if the owner wants one in-house engine for every dialect. Switching is a package-internal change behind `IDialectFrontEnd` ([How to add dialect N+1](#how-to-add-dialect-n1)); the vendor engine then becomes that package's oracle. Weighted scores: C 4.00, B 3.40, A 2.90 ([decision matrix](../bmad-output/research-dialect-compiler/research-dialect-compiler.md#decision-matrix-a--b--c)).

Effort estimates (low confidence, to be recalibrated from the measured person-days of Firebird story 2) are in the [dialect roadmap](../bmad-output/dialect-roadmap-v1.md).

### Grammar sources (Decision Z8)

**Decision Z8 (user, 2026-12-15)** replaces the former clean-room protocol of Decision Z7 with one plain coding rule, checked in normal code review like any other rule:

> Write every dialect lexer/parser ourselves from the official syntax documentation and observed engine behavior. Permissive-licensed projects (grammars-v4 MIT/BSD, sqlglot MIT, sqlparser-rs Apache-2.0, ScriptDom MIT) may be used as test oracles and references. Do not copy source code from GPL/IPL/IDPL-licensed engine sources (for example Firebird `parse.y`, MySQL/MariaDB `sql_yacc.yy`) into this repository.

It applies to every own-parser package: Firebird, SAP SQL Anywhere, MySQL and MariaDB. Writing a parser for a published language from its documentation is normal engineering and uses no one's copyrighted code, so there is nothing to approve. Decision Z8 withdraws every other element of the former protocol: the human/legal approval gate, the "anyone who studied a forbidden source may not write the specification or code" role rule, the per-production provenance record and its build check, the requirement to paraphrase the documentation, the separate clean-room reviewer and the open licensing questions. Git history keeps the withdrawn text.

### Firebird grammar port (Decision Z6a)

> **Superseded by Decision Z7 (user, 2026-12-15); kept for history, not normative.** Firebird no longer ports `parse.y`. IPL §1.9(B) would make a translation Covered Code, so the Firebird package is our own parser written from the Language Reference ([Grammar sources](#grammar-sources-decision-z8)). The btyacc-table approach, the C# backtracking driver, the conflict-parity requirement and the "license gate before porting" are removed. ~~The gate is now the clean-room protocol approval, and~~ (Decision Z8: no gate remains) conflict parity is replaced by E1–E6 ([Test-oracle strategy](#test-oracle-strategy)). The facts below remain useful context on how the engine parses.

Verified on 2026-12-14 from the official repository:

| Fact | Evidence |
|---|---|
| The grammar file is `src/dsql/parse.y` (10,841 lines on `master`). | [parse.y](https://github.com/FirebirdSQL/firebird/blob/master/src/dsql/parse.y) |
| The generator is **btyacc** (backtracking yacc), vendored in `extern/btyacc` and run as `btyacc -l -d -S src/dsql/btyacc_fb.ske`. | [make.shared.targets](https://github.com/FirebirdSQL/firebird/blob/master/builds/posix/make.shared.targets) · [extern/btyacc](https://github.com/FirebirdSQL/firebird/tree/master/extern/btyacc) |
| The grammar has 167 shift/reduce and 10 reduce/reduce conflicts. btyacc resolves each conflict at run time by trial parsing and backtracking, not by the yacc default. The grammar also uses btyacc-only `[ ]` trial actions (lexer feedback for character-set introducers) and inherited-attribute rules such as `ins_column_parens_opt(NOTRIAL(...))`. | [parse-conflicts.txt](https://github.com/FirebirdSQL/firebird/blob/master/src/dsql/parse-conflicts.txt) · [btyacc README](https://github.com/FirebirdSQL/firebird/blob/master/extern/btyacc/README) |
| `parse.y` is under the InterBase Public License 1.0 (IPL); `Parser.cpp` and `Keywords.cpp` are under the Initial Developer's Public License 1.0 (IDPL). btyacc is public domain. This repository is MIT-licensed. | File headers · [Firebird licensing](https://firebirdsql.org/en/licensing/) |

~~Architect R&D decision, not user-stated: **generate the parser tables with btyacc itself and run them with a C# port of btyacc's backtracking driver** (`btyaccpa.ske`), with the `parse.y` productions transcribed one for one and their C++ actions replaced by C# actions that build the Firebird AST. Rationale: a plain LALR(1) generator such as a yacc clone resolves the 177 conflicts statically (shift, or the earlier rule), so it would accept a different language than Firebird. A hand-written recursive-descent port would have to re-derive the backtracking choice at every conflict point by hand. Reusing btyacc keeps the exact conflict set and the trial-parse semantics, and the tool's public-domain status adds no license constraint. btyacc emits C tables and C action code; a small build step converts the integer tables to C#, and the actions are written in C#. If that build step proves impractical in the first spike, the fallback is a hand-written production-for-production port with explicit backtracking at each conflict listed in `parse-conflicts.txt`.~~

~~Gates, in order: 1. License gate (blocks porting). 2. Grammar pin to the release tag of the qualified server. 3. Conflict parity with the pinned tag's `parse-conflicts.txt`. 4. Differential syntax tests.~~ Z7 gates for Firebird: ~~(1) clean-room protocol approval;~~ (withdrawn by Decision Z8) (2) pin the target **server version** (open item: the Firebird version the SQL Account integration requires; the vendor wiki names 3.0) and its Language Reference edition; (3) E1–E6 with Language Reference goldens; (4) engine prepare comparison only as a designated real-database test on a DevOps-provided environment. Where btyacc resolves an ambiguity by trial parsing, the own parser resolves it explicitly in code from the documented language, and a golden covers each such point.

### Why not invent a grammar

> **Updated by Decision Z7 (2026-12-15).** The risk below stays real, and Z7 bounds it differently: an own grammar is written from the official language reference under the [grammar-source rule](#grammar-sources-decision-z8), never invented, and must pass E1–E6 against oracles before a "same language as engine Y" claim. The security-critical surface is the lexer and the statement boundary (E4, E5), which every dialect documents fully.

A grammar written from scratch can differ from the engine on precedence, keywords, quoting and statement boundaries; each difference is a place where the analyzer and the server disagree on structure. ~~Reusing or porting the authoritative grammar removes that class of difference, and differential tests check the port.~~ Reusing a permissive vendor parser removes that class of difference; for an own parser, differential tests against oracles bound it. For a closed-source engine (SAP SQL Anywhere) the vendor's SQL Reference is the most authoritative source available, so its productions are written from the documentation and every unmodelled construct returns `unsupported` or a `DialectNode`.

### Batches and client separators

Every front end parses the whole input as one batch and reports each statement with its span. The CRUD profile v2 decides each statement and combines the results ([batches](crud-security-profile.md#batches-z6g)). A client-tool separator is not server syntax: SQL Server `GO` "is not a Transact-SQL statement; it is a command recognized by the sqlcmd and osql utilities and SQL Server Management Studio Code editor" ([GO](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/sql-server-utilities-statements-go)), so more than one ScriptDom batch returns `unsupported`. Firebird `SET TERM` is an isql client command and is likewise `unsupported`.

## Change safety and isolation

Accept optional consumer-supplied limits on input size, AST nodes, nesting, parse time and result size; the library sets no defaults and analyzes the whole input when none are passed. Traverse iteratively so deep input cannot overflow the stack, report a native parser failure on extreme input as a typed parse failure, enforce memory safety around native components and test adversarial input. Own parsers return `SyntaxResult` values and throw no exception on the reject path. Cancellation cannot safely stop arbitrary native code unless the engine supports it; isolate process if preemption is required and prove recovery. Exceeding a consumer-supplied limit is indeterminate, never passed. Cache keys include exact SQL digest, `DialectId`, mode/encoding, package and rule version, feature request and evidence context. Do not cache results containing tenant-specific parameters or provenance across principals; no shared cache until isolation and collision considerations are specified. No new lock is required by this design; use immutable reports, immutable `FeatureSet` and `LexerSpec` values, and stateless requests. Thread safety must be proven per front end before the registry shares an instance.
