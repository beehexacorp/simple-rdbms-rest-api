---
title: 'Technical research: dialect compiler front end (vendor parsers vs own extensible framework)'
type: 'technical'
topic: 'Extensible multi-dialect SQL compiler front end vs vendor parsers'
decision: 'Select A keep vendor parser per dialect / B own extensible .NET front-end framework with vendor parsers as oracles / C hybrid, for SQL Analysis CRUD profile v2'
source: 'native run (headless), 7 researcher digests + 2 lead digests'
status: complete
preset: 'deep (assumed)'
validation: 'normal'
created: '2026-12-14'
updated: '2026-12-14'
claims_verified: 19
claims_unverified: 7
---

# Technical research: dialect compiler front end

**Decision this research serves:** which parser strategy SQL Analysis uses for the CRUD profile v2 gate across PostgreSQL 18 → Firebird 3 → SAP SQL Anywhere 17 → MySQL 8.4 → MariaDB 11.x → SQL Server 2012–2022 → SQL Server 2008: **(A)** a vendor parser per dialect, **(B)** our own extensible .NET front-end framework for every dialect and version with vendor parsers only as test oracles, or **(C)** a hybrid.

**Binding constraints added by the user during the run (2026-12-14):** R1 one syntax parser = one library, selected at runtime from the connection's declared dialect and server version; R2 validation is its own abstraction over the syntax tree, with one shared theory and dialect-specific content; R3 plug-in libraries, so dialect N+1 needs only its own packages plus registration; R4 the PostgreSQL `@name`→`$n` rewrite and placeholder handling belong to the dialect package. These are design inputs here, not options.

This report is a selection report. If you act on it after June 2027 (two quarters from now), refresh it first.

**Terms used.**

- **CRUD profile v2** is the project's normative gate policy (`dialect-parser/crud-security-profile.md`).
- **Z6a, Z6e and other Z-numbers** are recorded user decisions in that profile. Z6a: each dialect's front end is learned from the engine grammar. Z6e: one pinned session setting per dialect.
- **`refined: false`** is the ticket field meaning that a story still lacks the evidence it needs.
- **Q1–Q7** are the research questions in [`brief.md`](brief.md).
- **[n]** cites the source appendix. **[D1-n]**, **[D2a-n]** … **[D7-n]** cite finding n in `digests/<dimension>-r1-1.md`, and **[D0-n]** cites `digests/d0-lead-grammar-counts.md`.
- **PW** is person-weeks.

## Executive answer

**Choose C, built as B's architecture.** We build our own front-end framework: abstractions, lexer kit, recursive-descent and Pratt parser toolkit, shared intermediate representation (IR), validator and registry. Each dialect is a plug-in package behind one parser contract. A package picks its engine:

| Engine | Dialects | Reason |
|---|---|---|
| **Vendor-backed** (wraps the vendor parser) | PostgreSQL (libpg_query), SQL Server (ScriptDom) | A permissively licensed vendor parser exists. It is the highest-fidelity engine available. |
| **Own parser** (hand-written recursive descent with Pratt expressions) | Firebird, SAP SQL Anywhere, MySQL, MariaDB | No reusable vendor parser exists, or the vendor grammar's license forbids porting. |

Vendor parsers, other grammars and DevOps-provided engines serve as **differential oracles** in tests. Nothing outside the dialect package depends on which engine a package uses. A vendor-backed package can later be swapped for an own-parser package without changing Core, the evaluator or the REST API.

Three findings drive this answer:

1. **The premise that each dialect and version is its own language is mostly right, with one correction.** Every open-source engine examined has its own lexer, a generated LR parser and its own tree:
   - PostgreSQL: Bison LALR(1), `%expect 0` [1][3]
   - MySQL: Bison, hand-written lexer [5]
   - MariaDB: Bison, two parsers generated from one file [6]
   - Firebird: btyacc and a hand-written lexer [7][8]
   - SQLite: Lemon [12]

   The correction: engines keep **one evolving grammar per product**, not one per version. Versions are states of that file [1][5][7][19]. Only Microsoft's tooling parser ScriptDom keeps one full grammar copy per version, TSql80 through TSql180, which grow from 321 KB to 1.2 MB, and even it shares one AST and one base-class chain [9][10]. So the premise is best implemented as **one grammar per dialect family plus version capability flags**. This is how Roslyn gates C# versions [98], MySQL Workbench gates MySQL 5.6–8.0 [19][31] and Pomelo gates MySQL vs MariaDB [97].
2. **A full rewrite (B) costs the most and loses fidelity where it matters most.** The CRUD-reachable part of PostgreSQL's grammar is ≈1,863 productions (54% of `gram.y`) [1]. T-SQL needs 7 per-version grammars of up to 34,408 lines (TSql160) [9]. Third-party reimplementations of an engine's grammar measurably drift:
   - CockroachDB uses a different operator precedence for `&`, `#` and `|` [79].
   - TiDB "parses but ignores" constructs [28].
   - sqlparser-rs and sqlglot state that they accept SQL the engine rejects [20][21].

   Using libpg_query (the PostgreSQL server's own grammar, BSD-3/PostgreSQL License) and ScriptDom (MIT) costs nothing in licensing [88][D6-15] and keeps engine-grade fidelity.
3. **Option A breaks on licensing and plug-in uniformity.**
   - Porting Firebird's `parse.y` (InterBase Public License (IPL) 1.0) or `Parser.cpp`/`keywords.cpp` (Initial Developer's Public License (IDPL) 1.0) likely yields Covered Code (code that must stay under the IPL). IPL §1.9(B) covers "any new file that contains any part of the Original Code" [81][82].
   - MySQL's and MariaDB's `sql_yacc.yy` are GPLv2 [86][87], so neither can be ported into an MIT library.
   - Each vendor engine has a different tree and failure model.

   A uniform contract with dialect-owned engines fixes the uniformity problem (R1–R3). An own Firebird parser written from the documented language removes the port blocker, although the legal reading still needs confirmation (§6).

**Biggest caveat.** Own parsers are only as good as their oracles. Firebird and SQL Anywhere have **no offline vendor oracle**: no reusable parser and no grammars-v4 grammar [D2b-1]. Their accept/reject fidelity depends on golden tests from the documentation plus designated real-database prepare tests on DevOps environments [77]. Until those tests run, their stories stay `refined: false` for the claim "same CRUD language as engine Y version Z". The security property that matters most — token boundaries, statement boundaries and literal roles — is mostly a **lexer** property. Lexers are small and fully documented [52][59][62][63][56], so this risk can be bounded. One time-critical item: re-check the PostgreSQL 18 status of Npgquery 1.2.0 versus pgsqlparser 2.1.0 before the PostgreSQL story starts [38] (open question 5).

## Decision matrix (A / B / C)

Scores 1–5 (5 = best). Weights are the research lead's judgment (logged as an assumption) and can be re-weighted.

| Criterion (weight) | A: vendor parser per dialect (today's plan) | B: own parsers for all, vendors as oracles | C: own framework, vendor-backed PG/SQL Server, own parsers elsewhere |
|---|---|---|---|
| Fidelity to engine for CRUD scope (30) | 4: PG and SQL Server engine-grade [1][9]; Firebird port faithful; SQL Anywhere written from documentation in every option | 3: own grammars drift from engines (CockroachDB, TiDB) [79][28]; offline oracles only for PG and SQL Server | 4: engine-grade where a vendor parser exists; own parsers only where no reusable parser exists |
| Uniform AST/IR and plug-in model (20) | 2: four engines with different trees, failure models and runtimes (native C, ANTLR 2 C#, btyacc tables, own recursive-descent (RD) parser) | 5: one toolkit, one tree family | 4: one contract and IR; two packages map a vendor tree to IR |
| Maintenance per engine version (15) | 3: free updates for PG and SQL Server; Firebird re-port per release (+1,803 lines 3→4 [D0-13]) | 3: every version delta is ours, including 7 T-SQL versions | 4: vendors track PG and SQL Server; own deltas are flags in 4 packages |
| Effort to first usable dialects (15) | 3: PG and SQL Server POCs exist; btyacc driver port is heavy; no MIT-compatible MySQL/MariaDB source to port | 1: ≈1,863 PG productions + T-SQL across 7 versions + 4 more | 4: PG and SQL Server reuse POCs; own parsers start with smaller grammars (Firebird ≈882 CRUD productions) |
| Performance in .NET (10) | 3: native interop; ScriptDom ≈11 internal exceptions per parse (ANTLR 2 predicates use exceptions [102]) | 4: managed, span lexer, no hot-path exceptions [49][50] | 3: as A for PG and SQL Server, as B elsewhere |
| Licensing and supply chain (10) | 1: IPL/IDPL port blocker; MySQL/MariaDB GPLv2 grammars not portable | 5: clean-room grammars | 5: ScriptDom MIT, libpg_query BSD-3 + PostgreSQL License, own grammars elsewhere |
| **Weighted total (÷100)** | **2.90** | **3.40** | **4.00** |

**Runner-up: B.** B wins if any of these becomes true:

- Native binaries become unacceptable in deployment. The libpg_query packages ship native libraries per OS and architecture [38].
- ScriptDom's exception cost becomes a measured bottleneck.
- The owner wants one in-house lexer, parser and tree for every dialect regardless of cost.

C keeps that door open: the PG and SQL Server packages can switch to their own engines later behind the same contract, with today's vendor engines as the oracle.

**Strongest argument against C.** Two engine families (vendor-backed and own) mean two mapping styles and two failure models inside one product. B's uniformity would make cross-dialect reasoning simpler. Response: the IR and the status contract are the uniformity boundary. The validator never sees an engine-specific tree. EF Core shows that one core with provider-replaced services works at scale [94][95].

**Cheapest reversibility hedge.** Freeze `IDialectFrontEnd`, the IR and the conformance test kit after Firebird, the first own-parser dialect. Run every dialect package against the same conformance kit, as EF Core requires of providers [94]. Swapping an engine is then a package-internal change.

## 1. How real engines and compilers parse (Q1)

| System | Lexer | Parser technology | Grammar file and size (lead measurement, 2026-12-14) | Notes |
|---|---|---|---|---|
| PostgreSQL 18 | flex `scan.l` (1,487 lines) | Bison LALR(1), `%expect 0` | `gram.y` 19,728 lines, ≈733 nonterminals, ≈3,434 productions; 494 keywords in 4 categories (330 unreserved, 78 reserved, 63 col_name, 23 type_func_name) [1][2] | A hand-written token filter in `parser.c` reduces multi-token lookahead "to keep the grammar LALR(1)" [3]. PL/pgSQL has a separate `pl_gram.y` (4,244 lines) [1]. |
| MySQL 8.4 | hand-written `sql_lex.cc` (5,329 lines), `lex.h` 742 symbols | Bison LALR(1), `%expect 59` on 8.4 (`%expect 37` on trunk) [5][D1-16] | `sql_yacc.yy` 18,364 lines, ≈945 nonterminals, ≈3,127 productions [5] | Actions build `PT_*` parse-tree nodes [D1-18]. Separate hints grammar `sql_hints.yy` [D1-19]. |
| MariaDB 11.8 | hand-written `sql_lex.cc` (13,150 lines) | Bison LALR(1), `%expect 62`/`63` | `sql_yacc.yy` 20,341 lines, ≈3,680 productions; `%ifdef MARIADB`/`%ifdef ORACLE` sections split at build time into `yy_mariadb.yy` and `yy_oracle.yy`,, that is, **two generated parsers** [6] | `sql_mode=ORACLE` is a separate parser, not a runtime flag. |
| Firebird 3.0.14 | hand-written `Parser::yylexAux` (`Parser.cpp`, 1,225 lines); keywords in `src/common/keywords.cpp` (419 entries) | btyacc (backtracking yacc, public domain) [8] | `parse.y` 7,794 lines, ≈585 nonterminals, ≈1,844 productions; 4.0.7: 9,071 lines; 5.0.4: 9,233 lines [7] | IPL header on `parse.y`; IDPL on `Parser.cpp` and `keywords.cpp` [7][D6-4]. |
| SQL Server (engine) | — | proprietary, unpublished | — | No engine grammar is published [D1-25]. |
| ScriptDom (Microsoft tooling) | ANTLR 2 lexer per version over `TSqlLexerBaseInternal` | ANTLR **2.7.5**, LL(k=2) with syntactic predicates (42 in TSql160) | One **full grammar per version**: TSql80.g … TSql180.g + TSqlFabricDW.g; TSql100.g 22,597 lines (≈1,115 rules), TSql160.g 34,408 lines (≈1,580 rules) [9] | Base-class chain `TSql80ParserBaseInternal` ← … ← `TSql180…`; one shared `Ast.xml` generates AST and visitors [D1-6, D1-7]. New syntax goes into "the version the syntax belongs to" [10]. ANTLR 2 implements syntactic predicates "using exceptions in the target language" [102]. |
| SQLite | hand-written `tokenize.c` (903 lines) | Lemon LALR(1) | `parse.y` 2,180 lines, 417 productions [12] | Lemon chosen for reentrancy, thread safety and no leaks on syntax errors [12]. |
| SAP SQL Anywhere 17 | unknown | unknown (closed source) | none published | Only the SQL Reference syntax productions exist [57][D1-25]. |
| Roslyn (C#) | hand-written `Lexer.cs` (4,861 lines) | hand-written recursive descent `LanguageParser.cs` (14,750 lines) | — | Full fidelity, error tokens, incremental reuse via `Blender` [13]. One parser serves all C# versions through per-feature `RequiredVersion` checks [98]. |
| CPython ≥ 3.9 | tokenizer | **generated** PEG (pegen) from `python.gram` (1,176 lines) | — | PEP 617 left LL(1) because of its "LL(1)-limitation" and hacks [14]. |
| javac | hand-written | hand-written recursive descent (`JavacParser.java` 5,704 lines) | — | [15] |
| Go ≥ 1.6 | hand-written | hand-written recursive descent (`parser.go` 2,898 lines) | — | "the parser is now hand-written instead of generated from yacc" [16]. |
| GCC / Clang | — | hand-written recursive descent (GCC C++ 3.4, C 4.1; Clang) | — | GCC cites bug fixes and better extension handling; Clang cites diagnostics, ad-hoc rules and readability [17][18]. |

**Answer to the premise.** Confirmed: every engine owns its lexer, parser and tree, and engines execute only after their own parse. Corrected on three points:

1. Versions live in one evolving grammar per product. MariaDB even generates two parsers from one file [6].
2. Engine grammars are implementation files, not specifications. They carry tolerated conflicts (`%expect 59` in MySQL, `%expect 62`–`63` in MariaDB) and hand-written lexer hacks [3][5][6].
3. The system that most resembles the proposed framework is not an engine but a tooling parser family. ScriptDom has a version factory over per-version grammars with a shared AST [9][100].

General-purpose compilers that need diagnostics and extensibility moved from generated to hand-written recursive descent: Go, GCC, Clang and javac. CPython instead moved to a stronger generated formalism (PEG) [14][16][17][18].

## 2. Prior art for multi-dialect, versioned, extensible SQL front ends (Q2)

| Project | Extension mechanism | Algorithm | Dialects | Versions modeled | License | Lesson |
|---|---|---|---|---|---|---|
| sqlglot | Subclass `Dialect` with nested Tokenizer/Parser/Generator; per-dialect parser modules of 490–891 lines over an 11,437-line base parser [20] | hand-written RD + precedence | 32 built-in + plugins [20] | only a `version=` setting for some dialects [20] | MIT [88] | "intentionally lenient … not a validator" [20]; reuse the class-inheritance shape, not the leniency. |
| sqlparser-rs | `Dialect` trait: `parse_statement`, `parse_prefix`, `parse_infix`, `get_next_precedence`, **200 `supports_*` capability methods** (lead count) [21] | hand-written RD + Pratt | 16 [21] | no | Apache-2.0 [88] | Capability hooks are the closest match to R3. It "accepts queries that specific databases would reject, even when using that Database's specific Dialect" [21]. |
| SqlParserCS (C# port of sqlparser-rs) | same as sqlparser-rs | RD + Pratt | 11–14; no Firebird, SQL Anywhere or MariaDB [36] | no | MIT [88] | ≈1.06 M NuGet downloads; same leniency statement [36]. Fine as a design reference, not as a gate. |
| Apache Calcite | FreeMarker template `Parser.jj` (10,145 lines) + `config.fmpp` + `parserImpls.ftl`; `SqlConformance` enum [22] | JavaCC (generated LL(k)) | one core + Babel (lenient) [22] | coarse: `MYSQL_5`, `ORACLE_10/12`, `SQL_SERVER_2008` [22] | Apache-2.0 | Avoids forks, but downstream projects (Flink, Pinot, Drill) still pay sync cost on every upgrade; the simplification proposal CALCITE-4701 is open [23]. |
| JSqlParser | one grammar for all dialects + opt-in toggles (`withDialect`, `withDollarQuotedStringTags`) [24] | JavaCC 8 | 12–15 [24] | no | LGPL-2.1 OR Apache-2.0 [24] | A union grammar cannot reject syntax that only another dialect allows. |
| GoogleSQL (ZetaSQL) | `LanguageOptions` with per-feature `LanguageFeature` flags (seen via Go bindings) [25][D2a-15] | Bison (2019–20 evidence) | one language, product subsets | yes, feature flags | Apache-2.0 | Strongest "version = feature set" precedent; no API stability and no contributions accepted [25]. |
| DuckDB 2.0 | PEG grammar; extensions add alternatives to named rules at runtime [26][27] | PEG + packrat | one (Postgres-derived) | no | MIT (not verified) | Left Bison because LALR additions caused conflicts [26]. PEG ordered choice is part of the semantics; in the experimental v1.5 PEG parser, before packrat memoization, a malformed query with 19 unmatched opening parentheses took 10.6 s (0.001 s after memoization) [26]; the prototype was ≈10× slower than YACC [27]. |
| TiDB / Vitess | own MySQL-compatible yacc grammars | LALR | MySQL | implicit | Apache-2.0 | Third-party MySQL grammars "parse but ignore" constructs or have gaps [28][29]. |
| grammars-v4 (ANTLR 4) | one `.g4` per dialect; MySQL grammar gates alternatives with `isServerVersionGe800xx()` predicates (119) and SQL-mode state [31] | ALL(*) | ≈20 SQL folders; **no Firebird, no SQL Anywhere**; MariaDB only 10.0/10.2 [30][33] | MySQL only | PG MIT; MySQL BSD-3; T-SQL MIT; MariaDB MIT [89][31] | MySQL grammar targets 8.0.200 (trunk merge 2024-01) and shows ≈3,000 ambiguities on one test file [31][32]; usable as an offline MySQL **oracle**, not as the gate. |
| tree-sitter SQL | one permissive grammar | GLR-like, error-recovering | general | no | MIT | Always returns a tree with ERROR/MISSING nodes [34]; incompatible with fail-closed unless every result is gated. |
| Gudu General SQL Parser | commercial, .NET SDK | proprietary | claims 37; lists SQL Anywhere; no Firebird or MariaDB [35] | unknown | commercial | Pricing and embedding terms not public [35]. |

### Prior art against the plug-in requirement (R1–R3)

| Prior art | Registration and selection | Version model | Fit for "dialect N+1 = new package + registration" |
|---|---|---|---|
| ADO.NET `DbProviderFactories` | `RegisterFactory(invariantName, Factory.Instance)`, `GetFactory(name)` [90] | none; version via `DataSourceProductVersion` [91] | ✅ selection by name; ⚠️ global static registry. |
| ADO.NET `DataSourceInformation` | from a live connection [91] | — | ⚠️ precedent for "placeholder style is provider metadata" (`ParameterMarkerPattern`), but Npgsql's value depends on a driver mode and carries "TODO: Not sure" [92]; MySqlConnector copies SqlClient patterns [93]. Define our metadata from the dialect specification instead. |
| EF Core providers | `UseXxx`; provider replaces named core services (`TryAdd<ISqlGenerationHelper, …>`), then `TryAddCoreServices()` fills defaults [95] | option (`SetPostgresVersion`) [96] or typed `ServerVersion` [97] | ✅ closest analogue: core owns the service graph, the provider replaces seams, and a published specification-test package gates every provider [94]. |
| Pomelo `ServerVersion` | `ServerVersion.Parse("10.5.3-mariadb")` without a connection [97] | family + `System.Version` → `Supports` capability booleans (CTE ≥ 8.0.1) [97] | ✅ model for "server version selects capabilities inside one package"; MySQL and MariaDB share code with different thresholds. |
| Roslyn | one parser; `LanguageVersion` in parse options | `MessageID.RequiredVersion()` per feature; diagnostic when unavailable [98] | ✅ model for version gating inside one grammar. |
| ScriptDom | `TSqlParser.Create(SqlVersion, initialQuotedIdentifiers)` [100] | one class per version | ✅ already a version factory; wrap it as one package. |
| jOOQ `SQLDialect` | enum passed to the DSL | `family()`, `predecessor()`, `precedes()` [101] | ✅ family + version chain with "family alone = latest" default. |
| sqlglot / sqlparser-rs | `Dialect["name"]` lookup / trait object | class override / `supports_*` | ✅ code-level extension; ⚠️ adding a dialect often adds hooks to the shared base (sqlparser-rs has 200) [21]. |
| Calcite | `SqlParserImplFactory` + conformance | coarse enum | ⚠️ generated-grammar extension forces rebuilds and sync work [23]. |
| .NET keyed DI | `AddKeyedSingleton<T>(key)`, `GetRequiredKeyedService` [99] | — | ✅ sufficient registry; dynamic assembly loading is not needed when packages are referenced (not verified whether a later need arises). |

## 3. Algorithms and grammar modularity (Q3)

| Algorithm | Composition across dialects and versions | Ambiguity | Fail-closed fit | .NET performance and tooling | Fit for bounded CRUD + head recognition |
|---|---|---|---|---|---|
| **Recursive descent + Pratt ("open RD")** | virtual productions + capability flags (sqlparser-rs) [21] | resolved explicitly in code | full control; return a result instead of throwing | span lexer, no generator; Microsoft: a throw "can be orders of magnitude slower", use Try-pattern [49][50] | **best** |
| LALR(1) (bison/yacc) | additions raise conflicts; composition not closed without restricted modular analysis [26][45] | conflicts at build time, resolved by precedence | strict mode possible | table-driven; no maintained .NET generator verified | poor for 6 dialects × versions; DuckDB left it [26] |
| GLR / SGLR | strong declarative composition (literature) | parse forest; needs disambiguation | runtime ambiguity is a fail-closed hazard | no mature .NET SGLR found | poor |
| ALL(*) (ANTLR 4) | `import` with override, first import wins [43]; version predicates [31] | dynamic prediction; ambiguity reported in grammars-v4 MySQL [32] | `BailErrorStrategy` throws `ParseCancellationException` [41] → an exception per rejected statement [49]; two-stage SLL→LL reparse [41][40] | 48.6 M downloads of the C# runtime [40]; O(n⁴) worst case, linear in practice [42] | medium; good for oracles (grammars-v4 MySQL) |
| PEG / packrat | modular and runtime-extensible (Rats!, DuckDB) [44][27] | none by construction, but ordered choice can silently shadow an added alternative [26] | fails naturally | exponential without memoization; memo tables cost memory [26]; no .NET SQL PEG | medium; shadowing is risky for a security gate |

**Recommendation: hand-written recursive descent for statements and clauses, Pratt parsing for expressions, a table-driven span lexer per dialect, and capability flags per version.** Five reasons tie it to the evidence:

1. **Bounded scope.** Hand-written parsers dominate where extension and diagnostics matter [13][15][16][17][18]. Prior-art dialect deltas are a few hundred lines over a shared base (sqlglot 490–891 lines per dialect; sqlparser-rs 308–668) [20][21].
2. **Version deltas as flags, not grammar copies.** The flag model is common to Roslyn [98], MySQL Workbench/grammars-v4 [19][31], GoogleSQL [25] and Pomelo [97]. ScriptDom's copy-forward model grows each file by 2–20% per version [9]. Inheritance crosses families only where the engines share a grammar lineage (MariaDB extends MySQL). Versions inside one family, such as SQL Server's, share one package.
3. **No exceptions on the reject path.** Generated LL/ALL(*) parsers reject or backtrack by throwing [41][102], and rejection is a common path here [49].
4. **Predictable composition.** LALR composition produces conflicts [26][45], and PEG composition depends on order [26]. In open RD a conflict is a code decision that golden tests cover.
5. **Literal roles come for free.** The RD call site that consumes a literal knows its production (`row_limit_count`, `comparison_operand`), which the CRUD profile v2 literal allowlist needs. This is the lead's inference.

**Shared AST and IR.** Keep three layers:

1. **Dialect syntax tree.** Package-private; vendor tree or own nodes with spans.
2. **Shared IR.** Closed for the fact kinds the validator uses (statement, query block, target, source, predicate presence, literal site with role, placeholder, call, effect, coverage) and open through a `DialectNode` escape that carries the native kind and forces coverage `partial`.
3. **Analysis report.**

Roslyn's immutable green tree shows the efficient shape for the own-parser tree: parent-less, width-only, shareable [48]. "Trees that grow" shows the extensible-AST goal, but its boilerplate cost does not pay off outside Haskell [47].

**Error handling without "recovery as success".** The own parser has no recovery. The first unexpected token ends the statement with a typed `SyntaxFailure` (position, expected set). Statement-head recognition is a separate small classifier that runs even when the full parse fails, so `DROP TABLE` is reported as DDL, not just as a syntax error. Tree-sitter's and ANTLR's recovery modes are excluded from the gate [34][41].

## 4. Where each dialect and version publishes its syntax (Q4)

| Dialect and version | Official syntax source | Notation | CRUD completeness | Machine-usable | Version differences documented by |
|---|---|---|---|---|---|
| PostgreSQL 18 | [sql-select](https://www.postgresql.org/docs/18/sql-select.html) and sibling command pages; [lexical structure](https://www.postgresql.org/docs/18/sql-syntax-lexical.html); [keywords](https://www.postgresql.org/docs/18/sql-keywords-appendix.html) [51][52][53] | BNF-like synopsis + prose | high: CTE, set ops, LIMIT/OFFSET/FETCH WITH TIES, 4 lock modes [51] | docs no; `gram.y` yes (PostgreSQL License) [1] | `/docs/N/` per major, release notes, keyword table vs SQL:2023/2016/92 [53] |
| Firebird 3.0 / 4.0 / 5.0 | Language References `fblangref30/40/50` [54][56] | real BNF (`<x> ::=`) [54] | high for SELECT (§6.1.18); other DML sections not fully read [54] | partly (BNF in prose); docs under **PDL** (copyleft documentation) [56][83] | **no "added in" markers**; release notes per version (5.0 ch. 10 DML; "New Keywords in 4.0") [55] |
| SAP SQL Anywhere 17 | SQL Reference PDF 17.0 / 17.0.01; help.sap.com HTML (JavaScript-rendered) [57] | named productions `name : …` with `[ ]`, `{ | }`, `, ...` (lead extraction) [57] | SELECT confirmed: temporary/recursive views, `FIRST|TOP … START AT`, `LIMIT … OFFSET`, FOR UPDATE, XML/JSON modes, `OPTION(hints)` [57]; INSERT `ON EXISTING` seen in 12.0.1 [58] | no grammar file; PDF is RC4-encrypted (empty password) | not verified ("What's new" not read) |
| MySQL 8.4 | Reference Manual statement pages; [comments](https://dev.mysql.com/doc/refman/8.4/en/comments.html); [keywords](https://dev.mysql.com/doc/refman/8.4/en/keywords.html); [sql_mode](https://dev.mysql.com/doc/refman/8.4/en/sql-mode.html) [59][60][61] | statement pages not read this run | not verified this run | docs no; `sql_yacc.yy` GPLv2 [86]; grammars-v4 Oracle grammar BSD-3 [31] | manual per series; "New/Removed Keywords in 8.4"; inline "became nonreserved in 8.4.11"; `/*!Mmmrr*/` versioned comments in SQL text [59][60] |
| MariaDB 11.x | Knowledge Base / mariadb.com/docs; [comment syntax](https://mariadb.com/kb/en/comment-syntax/) [62] | not verified | not verified | docs no; `sql_yacc.yy` GPLv2 [87] | `/*M!######*/` comments; MySQL versioned comments 50700–99999 ignored [62] |
| SQL Server 2008–2022 | Microsoft Learn T-SQL reference; [syntax conventions](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/transact-sql-syntax-conventions-transact-sql) [63] | BNF-like conventions (`<label> ::=`, `[ ,...n ]`) [63] | not fully read; ScriptDom grammars are the de facto machine grammar (MIT) [9] | no formal grammar from Microsoft [63] | single unversioned article set with "Applies to" markers [63]; compatibility levels (MERGE reserved at ≥100) [64] |
| ISO SQL (9075-2:2023) | iso.org (HTTP 403 this run) | formal BNF (belief) | — | paywalled (not verified); free BNF only to SQL:2003 (Savage, no license stated) [67] | — |

**Implication.** Firebird and PostgreSQL publish enough to write the CRUD subset. MySQL likely does too, but its statement pages were not read this run. SQL Anywhere publishes productions but no machine grammar and no public test corpus. SQL Server is best served by ScriptDom's MIT grammars. Nobody publishes a version-delta grammar. Deltas come from release notes, keyword change lists and "Applies to" markers. A flag-based version model therefore matches the form in which the information actually exists.

## 5. Correctness strategy for own parsers (Q5)

**Evidence standard.** The claim "parser X accepts the same CRUD language as engine Y version Z" needs these six measured agreements, reported with corpus size, source and engine build:

| # | Agreement | Method | Gate |
|---|---|---|---|
| E1 | Production coverage of the bounded grammar | Lämmel rule coverage; context-dependent branch coverage as the stretch goal [71] | 100% rule coverage of the dialect's CRUD + transaction-control productions |
| E2 | Positive differential agreement | own parser vs engine oracle on a CRUD-filtered positive corpus | **zero structural disagreements** (statement kind, target, statement count) |
| E3 | Negative and out-of-scope agreement | mutation-derived invalid SQL (the SQUIRREL paper documents that naive random mutation produces mostly invalid SQL [70]) + every non-CRUD head | every engine-accepted non-CRUD statement is recognized and rejected |
| E4 | Statement-boundary agreement | split with own parser, then one PostgreSQL protocol `Parse` per fragment (rejects >1 statement) [73] or MySQL `PREPARE` (single statement) [76] | 100% |
| E5 | Token and literal-role agreement | compare literal/placeholder/identifier classification against a near-engine tree (libpg_query, ScriptDom) or engine-confirmed goldens | 100%; this is the injection-relevant property |
| E6 | Version gating | constructs newer than the declared version fail as `invalid_for_version` | goldens from release notes per version |

**Oracle tiers.** A syntax oracle checks syntax only: SQL Server `SET PARSEONLY ON` "without compiling or executing" [74]. A compile oracle also compiles: `SET NOEXEC ON` uses deferred name resolution [75]. An analysis oracle also resolves names and needs schema fixtures: PostgreSQL `PREPARE` (DML only, no transaction control) [72] and Firebird `isc_dsql_prepare` [77]. For SQL Anywhere, a related plan function requires some DML to be executed before its plan is shown [D5-17], which is a data-change risk. Every engine-oracle run is an opt-in `RealDb` test on a DevOps environment, with cleanup (AGENTS.md).

**Corpora.**

| Dialect | Corpus and license |
|---|---|
| PostgreSQL | `src/test/regress/sql` (≥111 files, ≥2.09 MB; PostgreSQL License) [D5-8] |
| SQL Server | ScriptDom `TestScripts` (492 files) + per-version baselines + `ParserErrorsTests.cs` (MIT) [9] |
| Firebird | firebird-qa (MIT, pytest; SQL must be extracted) [78] |
| MySQL, MariaDB | mysql-test (license not verified; GPLv2 is a belief) |
| SQL Anywhere | none public |

**Generators.** SQLancer's per-dialect generators (PQS found 121 bugs in SQLite, MySQL and PostgreSQL) [69] and SQUIRREL, whose own generator produces mostly valid SQL (63 bugs) [70], can feed positive corpora after the engine confirms the output. Round-trip tests in the sqlparser-rs style are regression guards, not engine evidence [D5-6].

## 6. Licensing (Q6)

> Not legal advice. Interpretations are marked; a qualified lawyer should confirm before relying on them, especially for Firebird.

| Artifact | License | Port (translate or copy) | Learn from and write independently |
|---|---|---|---|
| Firebird `parse.y` | InterBase Public License 1.0, MPL 1.1-derived; §1.9(B) "Any new file that contains any part of the Original Code" is a Modification [81] | **[interpretation]** a C# translation is likely Covered Code: those files would stay under the IPL, making the package mixed-license, although §3.7 (Larger Work) lets the rest stay MIT [81] | **[interpretation]** no obligation if no expression (rule layout, action code, comments, naming) is copied |
| Firebird `Parser.cpp`, `src/common/keywords.cpp` | IDPL 1.0, MPL 1.1-derived [82]; the series-of-files clause was not confirmed in the IDPL | same risk | keyword facts can come from the Language Reference keyword appendix instead [D4-12] |
| Firebird Language Reference | Public Documentation License 1.0 (MPL-like for documentation) [56][83] | copying BNF text verbatim into the repository may make those parts PDL | **[interpretation]** implementing the documented language reuses only its functionality and the programming language itself, which the CJEU held in SAS v WPL (C-406/10, 2012) are not protected expression [84]; that case was read only through secondary sources. |
| PostgreSQL `gram.y`, `scan.l` | PostgreSQL License (permissive) [D6-15] | allowed with notice | allowed |
| libpg_query | BSD-3-Clause [D6-15] | allowed with notice | allowed |
| MySQL `sql_yacc.yy` | GPLv2 + Universal FOSS Exception reference [86] | **[interpretation]** not into MIT | allowed; prefer the BSD-3 grammars-v4 Oracle grammar as reference [31] |
| MariaDB `sql_yacc.yy` | GPLv2 [87] | not into MIT | allowed |
| grammars-v4 PostgreSQL / T-SQL / MariaDB / MySQL (Oracle) | MIT / MIT / MIT / BSD-3 [89][31] | allowed with notice | allowed |
| sqlglot / sqlparser-rs / SqlParserCS / ScriptDom | MIT / Apache-2.0 / MIT / MIT [88] | allowed (Apache-2.0: keep NOTICE) | allowed |
| ScriptDom's vendored ANTLR 2 folder | Microsoft notice "cleared only for limited use … DO NOT USE OR SHARE THIS CODE WITHOUT APPROVAL" [11] | do not reuse the ANTLR 2 toolchain from that folder | n/a (the NuGet package is MIT) |

**Finding.** Writing our own Firebird grammar from the public Language Reference, release notes and engine behavior, in our own words and code, avoids the IPL/IDPL obligation that a `parse.y` port creates. This holds under the reading of IPL §1.9 and SAS v WPL above. No court decision found in this run says whether a yacc grammar file is a protected work or whether a hand translation is a derivative work. Google v. Oracle could not be read [85]. Use a documented clean-room protocol:

- The spec author works from the documentation only.
- The implementer receives the spec, not `parse.y`.
- Reviewers check for copied structure.

The owner and legal reviewer approve the protocol instead of a port license. A separate note: "IPL-1.0" in SPDX is the IBM Public License, so records should write "InterBase Public License 1.0" in full [D6-5].

## 7. Effort and risk per dialect (Q7)

The estimates are the lead's judgment from the measured grammar sizes (CRUD-reachable productions [1][5][6][7]), prior-art per-dialect sizes [20][21] and the hard parts in the official docs. Confidence: **low** (order of magnitude). PW = person-weeks for one engineer at the bounded scope, including goldens; real-database runs not included.

| Dialect | Engine under option C | CRUD-reachable productions (heuristic) | Hard parts (source) | Effort | Main risk |
|---|---|---|---|---|---|
| Shared framework | — | — | contracts, IR, lexer kit, RD/Pratt toolkit, validator, registry, conformance kit | 6–9 PW | Contract churn while dialect 2 arrives; freeze after Firebird. |
| PostgreSQL 18 | vendor-backed (libpg_query) + **own lexer** | ≈1,863 (54%) | operator lexing rule (`+`/`-` endings), dollar quotes, `E''`, `U&` + UESCAPE, nested comments, 4 keyword categories, `@` prefix operator [52][53] | 2–3 PW wrap + 2–3 PW own lexer (port of `scan.l` allowed under PostgreSQL License) | Native library per OS and architecture [38]; Npgquery's README lists versions up to 17 [38]; the project's own probe reported version 180006 (PostgreSQL 18), so re-check (open question 5). Own full parser later: 12–18 PW, high drift risk [79]. |
| Firebird 3 (→4/5) | own | ≈882 (47%); 5.0: ≈1,115 | dialect 1 vs 3 quoting, `_CHARSET''` introducers, `q'{…}'`, FIRST/SKIP/ROWS/OFFSET-FETCH, UPDATE OR INSERT, RETURNING, EXECUTE BLOCK bodies, `SET TERM` client command [56][D6-30] | 6–9 PW; +1–2 PW for 4.0 (+1,803 grammar lines) and ≈1 PW for 5.0 deltas [D0-13] | No offline oracle; ambiguities that btyacc may resolve by trial parsing [8] must be re-derived from the documentation (whether `parse.y` uses backtracking was not verified this run [D1-23]); legal sign-off on the clean-room protocol. |
| SAP SQL Anywhere 17 | own | unknown (no grammar) | Watcom SQL and Transact-SQL in one server (examples seen [57]), `quoted_identifier` On by default but Off for Open Client/jConnect (12.0.1) [58], TOP/FIRST … START AT, LIMIT, `ON EXISTING`, `FOR UPDATE BY LOCK` | 8–12 PW | Highest: grammar union of two dialects, docs prose not machine-readable, no corpus, oracle may execute DML [D5-17]. Keep `refined: false` until engine evidence exists. |
| MySQL 8.4 | own | ≈1,364 (43%) | `/*!Mmmrr*/` and 6-digit `/*!MMmmrr*/` executable comments, `/*+ */` hints, `-- ` needs whitespace, `#` comments, five sql_modes that change tokens or precedence (ANSI_QUOTES, PIPES_AS_CONCAT, NO_BACKSLASH_ESCAPES, HIGH_NOT_PRECEDENCE, IGNORE_SPACE) [59][61] | 8–12 PW | sql_mode must be pinned (Z6e); the Oracle-authored grammars-v4 MySQL grammar, used as an offline oracle, is ambiguous and targets 8.0.200 [31][32]. |
| MariaDB 11.x | own, **inherits MySQL package** | ≈1,783 (48%) | `/*M!######*/`, MySQL versioned comments 50700–99999 ignored [62], `sql_mode=ORACLE` is a separate parser in the engine [6] (pin default mode), RETURNING (not verified) | 3–5 PW after MySQL | Silent divergence from MySQL on shared syntax; separate goldens. |
| SQL Server 2012–2022 | vendor-backed (ScriptDom `TSqlParser.Create(SqlVersion, quotedIdentifiers)`) | TSql160 ≈1,580 rules | optional `;` (keyword-driven boundaries), `;` required before CTE `WITH` and after MERGE, GO is a client command, QUOTED_IDENTIFIER, MERGE reserved at compatibility level ≥100 [63][64][65][66] | 2–3 PW (POC exists) | Exceptions inside ScriptDom (≈11 per parse in POC) are a cost, not a correctness issue [102]. Own T-SQL parser not recommended (7 versions, 34k-line grammar) [9]. |
| SQL Server 2008 | vendor-backed (`TSql100Parser`) | TSql100 ≈1,115 rules | as above | <1 PW (same package, version flag) | Same package as 2012–2022; only the version flag differs. |

**Custom vs vendor risks.**

| Risk | Vendor-backed package | Own parser |
|---|---|---|
| Semantic drift from the engine | low (engine grammar or Microsoft's grammar) | real; mitigated by E1–E6 and pinned settings |
| Maintenance per version | vendor ships it; we bump and re-run goldens | we add flags and productions from release notes; Firebird 3→4 is the largest delta measured |
| Leniency | vendor parsers are strict by construction | must be designed strict (no recovery, no union grammar) |
| Supply chain | native binaries (PG); MIT managed (ScriptDom) | none |

## 8. Recommended architecture

§8.1–8.5 define the components and contracts. §8.6–8.8 show how validation, placeholders and new dialects plug in. §8.9–8.11 map the design onto the current plan.

### 8.1 Components

```mermaid
flowchart TB
  subgraph Consumer["REST API adoption layer (unchanged per dialect)"]
    API["POST /api/sql/{connectionId}/query"]
  end
  subgraph Core["Beehexa.SqlSecure.Abstractions + Core (dialect-agnostic)"]
    REG["IDialectRegistry: resolve by family + version"]
    PIPE["AnalysisPipeline: lex → parse → map to IR → facts"]
    IR["Shared IR: statements, query blocks, targets, literal sites with roles, placeholders, WHERE presence, calls, effects, coverage"]
    VAL["CrudProfileV2 evaluator: per statement, then batch"]
    KIT["Conformance test kit (shared goldens contract)"]
  end
  subgraph Toolkit["Beehexa.SqlSecure.Syntax (own-parser toolkit)"]
    LEX["LexerKit: span cursor, LexerSpec tables, SearchValues"]
    RD["RecursiveDescentParser base: virtual productions, Pratt expressions, head classifier"]
    FEAT["FeatureSet: version capability flags"]
  end
  subgraph Dialects["Dialect packages (one library each)"]
    PG["Dialect.PostgreSql: libpg_query engine + own PG lexer + @name→$n rewriter + rules"]
    FB["Dialect.Firebird: own lexer + RD parser + @name→? rewriter + rules"]
    SA["Dialect.SqlAnywhere: own lexer + RD parser + rules"]
    MY["Dialect.MySql: own lexer + RD parser + rules"]
    MA["Dialect.MariaDb: extends MySql"]
    SS["Dialect.SqlServer: ScriptDom engine + rules"]
  end
  API --> REG
  REG --> PG & FB & SA & MY & MA & SS
  PIPE --> IR --> VAL
  FB & SA & MY & MA --> Toolkit
  PG & SS -. "map native tree" .-> IR
  FB & SA & MY & MA -. "map own tree" .-> IR
  KIT -. "runs against every package" .-> Dialects
```

### 8.2 Runtime selection

```mermaid
sequenceDiagram
  participant C as REST API consumer
  participant R as IDialectRegistry
  participant P as Dialect package (for example Firebird)
  participant F as IDialectFrontEnd (Firebird 3.0 FeatureSet)
  participant E as CrudProfileV2 evaluator
  C->>R: Resolve(DialectId("firebird", 3.0.12, settings))
  R->>P: Supports(version, settings)?
  P-->>R: front end + IDialectRules for 3.0 (or Unsupported)
  C->>P: Rewrite placeholders (optional, dialect-owned)
  P-->>C: server text + positional binding map
  C->>F: Parse(server text, limits, ct)
  F-->>C: SyntaxResult → IR batch with coverage
  C->>E: Evaluate(IR report, binding evidence, rules)
  E-->>C: per-statement and batch decisions
```

### 8.3 Dialect and version composition model

```mermaid
classDiagram
  class RecursiveDescentParser {
    <<abstract, toolkit>>
    +ParseBatch()
    #virtual ParseStatement()
    #virtual ParseQueryExpression()
    #virtual ParseTableReference()
    #virtual ParsePrefix()
    #virtual ParseInfix()
    #virtual Precedence(token)
    #virtual ParseRowLimit()
    #virtual ParseLockingClause()
    #virtual ClassifyHead()
  }
  class FirebirdParser
  class SqlAnywhereParser
  class MySqlParser
  class MariaDbParser
  class FeatureSet {
    <<immutable record>>
    bool SkipLocked
    bool MultiRowReturning
    bool OffsetFetch
  }
  RecursiveDescentParser <|-- FirebirdParser
  RecursiveDescentParser <|-- SqlAnywhereParser
  RecursiveDescentParser <|-- MySqlParser
  MySqlParser <|-- MariaDbParser
  FirebirdParser --> FeatureSet : reads, never branches on version numbers
```

The model has three levels:

- **Base language.** A CRUD-shaped SQL core in the toolkit: query expression, joins, subqueries, set operations, CTE skeleton, Pratt expression engine and head classifier. It is not ISO-complete. It is the common shape that all six targets share.
- **Dialect.** A subclass per family overrides productions and supplies its `LexerSpec`: quotes, comment forms, executable comments, operator characters, keyword table with categories. Cross-family inheritance is used only where the engines themselves share a grammar lineage (MariaDB ← MySQL [6]).
- **Version.** An immutable `FeatureSet` built from `(family, Version, settings)`, in the manner of Pomelo's `Supports` [97] and Roslyn's `RequiredVersion` [98]. Productions check flags. A construct whose flag is off fails with `invalid_for_version`. Version thresholds come from release notes and keyword change lists [55][60]. A family with no declared version is rejected as `unsupported`; it never falls back to "latest". This is stricter than jOOQ's default [101], because the gate must not guess (Z6e).

Vendor-backed packages map their own version model onto the same `DialectId`. ScriptDom uses `SqlVersion` → `TSqlNNNParser` [100]. libpg_query is pinned to one PostgreSQL major, so the package declares that one major as its supported range.

### 8.4 Contracts (lexer, parser, tree and IR)

| Contract | Shape (prose; not product code) | Rules |
|---|---|---|
| `SourceText` | immutable UTF-16 text + original UTF-8 byte map | spans are half-open; the text is never normalized before lexing |
| Token | `Kind`, `Channel` (code, comment, whitespace, executable-comment), `Span`, `KeywordId?` | every character belongs to exactly one token; strings and comments are single tokens |
| Lexer (own packages) | `ref struct` cursor over `ReadOnlySpan<char>` driven by a per-dialect `LexerSpec`, with `SearchValues` for delimiter scans [50] | no allocation per token beyond the token list; a lexer error is a `SyntaxFailure`, never a skip |
| `IDialectFrontEnd.Parse` | `SyntaxResult Parse(SourceText text, AnalysisLimits? limits, CancellationToken ct)` | never throws for input errors; result is `Complete(tree)`, `Failed(failure, recognizedHeads)` or `Unsupported(reason)`; must consume to EOF |
| Dialect syntax tree | package-private, immutable, parent-less nodes with spans (green-tree style [48]) | vendor-backed packages keep the vendor tree here |
| `IIrMapper` | `IrBatch Map(SyntaxTree tree)` | every native node maps to an IR node or a `DialectNode` (coverage `partial`); the literal role is set at the mapping site |
| IR (Core) | `IrStatement` (category, head, span, targets, sources, `WherePresence`, `LiteralSite[]`, `Placeholder[]`, `Call[]`, `Effect[]`, `Coverage`) | closed set of fact kinds; a dialect that needs a new IR kind requires a Core version bump |

### 8.5 Extension points (C# signatures, sketch)

```csharp
// Pinned target. Settings carries the Z6e values: QUOTED_IDENTIFIER, sql_mode, Firebird SQL dialect, standard_conforming_strings.
public readonly record struct DialectId(string Family, Version ServerVersion, DialectSettings Settings);

// One per dialect package (one library each).
public interface IDialectPackage {
    string Family { get; }
    VersionRange SupportedVersions { get; }
    DialectSupport Supports(DialectId id);
    IDialectFrontEnd CreateFrontEnd(DialectId id);
    IDialectRules GetRules(DialectId id);
    IPlaceholderRewriter? GetRewriter(DialectId id);
}

// Thread-safe singleton per DialectId. Never throws for input errors.
public interface IDialectFrontEnd {
    SyntaxResult Parse(SourceText text, AnalysisLimits? limits, CancellationToken ct);
}

// Package-internal; exposed only through SyntaxResult.ToIr().
public interface IIrMapper { IrBatch Map(SyntaxTree tree); }

// Dialect content for the shared validation theory (§8.6).
public interface IDialectRules {
    PlaceholderStyle Placeholders { get; }
    IReadOnlyDictionary<string, StatementCategory> StatementHeads { get; }
    LiteralRoleMap LiteralRoles { get; }
    TransactionControlPolicy TransactionControl { get; }
    IReadOnlySet<string> SessionEffectBuiltins { get; }
    PinnedSettings Pinned { get; }
}

// Returns server text, positional binding map, span map and failures such as an unbound name.
public interface IPlaceholderRewriter { RewriteResult Rewrite(SourceText requestText, ParameterNames names); }

// Backed by keyed DI: AddKeyedSingleton<IDialectPackage>(family). Each package ships services.AddSqlSecureFirebird() etc.
public interface IDialectRegistry { DialectResolution Resolve(DialectId id); }

// Core only; never references a dialect type.
public interface ICrudProfileEvaluator {
    BatchDecision Evaluate(AnalysisReport report, BindingEvidence evidence, IDialectRules rules);
}

// Toolkit only: abstract class RecursiveDescentParser<TFeatures> (virtual productions in §8.3); sealed record LexerSpec(...).
```

The registry relies on keyed DI services [99]. The `Parse` rules (consume to EOF, typed failure, no recovery) are in §8.4.

### 8.6 Validation: shared theory, dialect content (R2)

| Shared rule (Core, CRUD profile v2) | Dialect content (package) |
|---|---|
| Every runtime value is a bound parameter | `PlaceholderStyle`: `$n` (PostgreSQL server), `@name` (SQL Server native), `?` (Firebird server, MySQL `PREPARE` [76]), driver forms handled by the rewriter |
| No value-position literal outside allowlisted roles | `LiteralRoleMap`: which native nodes are `row_limit_count`, `row_offset_count`, `sort_key_ordinal`, `exists_projection`, `null_assignment_source` (for example Firebird `FIRST n`/`SKIP n`, SQL Anywhere `TOP n START AT m` [57]) |
| No DDL or non-CRUD statement | `StatementHeads`: native head → category (CRUD, DDL, DCL, transaction control, utility, procedural), for example Firebird `EXECUTE BLOCK` → procedural |
| UPDATE/DELETE need WHERE | the IR records `WherePresence` per target; the mapper decides which native clause is the target's WHERE |
| Transaction control allowed per dialect | `TransactionControlPolicy` (PostgreSQL `BEGIN`/`SAVEPOINT`; SQL Server `BEGIN TRAN`; Firebird pending) |
| Batch = every statement passes | none; Core only |
| Pinned session settings (Z6e) | `PinnedSettings`: a declared non-default value → `unsupported` |

### 8.7 Placeholders and the PostgreSQL `@name`→`$n` rewrite (R4)

Placeholder handling is a **dialect-package responsibility behind `IPlaceholderRewriter`**. The REST API only calls `GetRewriter(id)?.Rewrite(...)` and executes the returned server text. The analyzer parses that same server text, so the text analyzed is exactly the text executed.

| Package | Request form | Server form | Rewriter |
|---|---|---|---|
| PostgreSQL | `@name` (legacy Npgsql named mode) | `$n`, numbered per statement | own PG lexer finds `@` followed directly by an identifier token outside strings, dollar quotes, quoted identifiers and comments; `@@`, `@>`, `<@` are operators [52]. Npgsql itself reports `$\d+` as the marker only with SQL rewriting off [92]. |
| SQL Server | `@name` | `@name` (native) | none |
| Firebird | `@name` (FirebirdClient) | `?` positional | own Firebird lexer tokens; occurrence-ordered binding |
| MySQL / MariaDB | `@name` or `?` (MySqlConnector reports `@` markers [93]) | `?` for server-side prepare [76] | to be specified with the MySQL adoption (open) |
| SQL Anywhere | unknown | unknown | open item |

**Why the own PG lexer.** The rewrite runs before parsing, so it needs tokens, not a tree. Our own lexer, written from the lexical-structure chapter [52] is small; `scan.l` is 1,487 lines and portable under the PostgreSQL License [1]. Our own lexer removes a native call from the rewrite path. It is differential-tested against libpg_query's tokens and parse locations. Whether the .NET wrapper exposes libpg_query's scanner was not verified (open item).

### 8.8 How to add dialect N+1

| Step | Write (new) | Reuse (unchanged) |
|---|---|---|
| 1. Pin the target | `DialectId` family name, supported version range, pinned settings with sources | `DialectId`, `DialectSettings` |
| 2. Lexer | `LexerSpec`: quotes, comments, executable comments, operators, keyword table with categories | LexerKit, token contract |
| 3. Parser | subclass of `RecursiveDescentParser` overriding only differing productions, or a vendor engine adapter | base CRUD productions, Pratt engine, head classifier |
| 4. Versions | `FeatureSet` with thresholds from release notes | flag plumbing |
| 5. IR mapping | native node → IR fact mapping with literal roles | IR, coverage rules |
| 6. Dialect rules | `IDialectRules`: placeholders, statement heads, literal roles, transaction control, session-effect built-ins | `ICrudProfileEvaluator`, batch rule |
| 7. Rewriter (if the driver rewrites names) | `IPlaceholderRewriter` | span-map contract |
| 8. Registration | `AddSqlSecure<Dialect>()` extension method (keyed singleton) | `IDialectRegistry` |
| 9. Evidence | goldens per version, negative corpus, oracle configuration (E1–E6) | conformance test kit, RealDb test harness |
| — | **No change** to Core, evaluator or REST API consumer | — |

If a new dialect needs a hook that the toolkit lacks (sqlparser-rs grew 200 `supports_*` methods this way [21]), the hook is added to the **toolkit** package with a default that preserves existing dialects. Core is not touched. The conformance kit proves that existing dialects did not change.

### 8.9 Per-dialect plan order

1. **PostgreSQL 18.** Shared framework + vendor-backed engine (existing Npgquery/libpg_query POC) + own PG lexer + rewriter. Draft the contracts and the conformance kit here; freeze them after Firebird.
2. **Firebird 3.0.** The first own-parser package; it proves the toolkit. Clean-room protocol instead of the port; `FeatureSet` deltas for 4.0/5.0 come later.
3. **SAP SQL Anywhere 17.** Own parser. `refined: false` until engine evidence exists.
4. **MySQL 8.4.** Own parser. grammars-v4 Oracle grammar as an offline oracle.
5. **MariaDB 11.x.** Subclass of MySQL.
6. **SQL Server 2012–2022.** Vendor-backed ScriptDom TSql110–160.
7. **SQL Server 2008.** `TSql100` flag in the same package.

### 8.10 Test-oracle strategy

| Dialect | Offline oracle (default test run) | Real-database oracle (opt-in `RealDb`, DevOps environment) |
|---|---|---|
| PostgreSQL | libpg_query parse tree and tokens for own lexer and rewriter | protocol `Parse` per statement; `PREPARE` with schema fixture [72][73] |
| Firebird | goldens from Language Reference and release notes | `isc_dsql_prepare` with schema fixture [77]; firebird-qa SQL [78] |
| SQL Anywhere | goldens from the SQL Reference [57] | prepare only; avoid `PLAN()` on DML [D5-17] |
| MySQL / MariaDB | Oracle-authored grammars-v4 MySQL grammar (ANTLR C#, BSD-3), ambiguity-aware [31][32] | `PREPARE` single statement [76] |
| SQL Server | ScriptDom itself plus its MIT TestScripts [9] | `SET PARSEONLY ON` / `SET NOEXEC ON` [74][75] |

### 8.11 What changes in the current plan

| Current plan item | Change |
|---|---|
| Decision Z6a "learned from the engine's authoritative grammar" | Keep the intent and change the means. Vendor-backed where a permissive vendor parser exists (PostgreSQL, SQL Server). Elsewhere, write our own grammars from the published language, with engine-oracle evidence. |
| Firebird `parse.y` port with btyacc tables and a C# backtracking driver, gated by license | **Drop the port.** Own RD parser from the Language Reference (PDL text paraphrased, not copied) and release notes. The license gate becomes a clean-room protocol approval. Conflict parity with `parse-conflicts.txt` is replaced by E1–E6. |
| Npgquery 1.2.0 / libpg_query 18.1.0 | Stays the PostgreSQL **engine** inside `Dialect.PostgreSql`, and is also the oracle for the own PG lexer. Re-check Npgquery's PostgreSQL 18 claim against pgsqlparser 2.1.0 [38]. |
| ScriptDom 180.154.0 `TSql100`–`TSql160` | Stays the SQL Server engine inside `Dialect.SqlServer` via `TSqlParser.Create(SqlVersion, true)` [100]. The internal exceptions are a known cost [102]. |
| PostgreSQL `@name`→`$n` rewrite "with scanner tokens" | Moves into `Dialect.PostgreSql` as `IPlaceholderRewriter` on the **own PG lexer**. The Firebird `@name`→`?` rewrite moves the same way. |
| SQL Anywhere "transcribed from SAP's SQL Reference" | Unchanged in substance. Now built on the shared toolkit, with the same productions-from-docs method and E1–E6. |
| MySQL/MariaDB "Oracle-derived ANTLR grammar as starting point" | ANTLR grammar becomes an **oracle**, not the engine. Own RD parser; `sql_yacc.yy` (GPLv2) is never ported. |
| Architecture: "separate product adapters" | Formalized as `IDialectPackage` + keyed registry + conformance kit (R1–R3). |

## Cross-dimension insights

1. **The security-critical surface is the lexer and the statement boundary, not the full grammar.** Injection needs input that changes token or statement boundaries. CRUD profile v2 rejects any literal outside its allowlisted roles. A wrong accept or reject decision on unusual but valid syntax mostly costs availability: either the gate rejects a valid query or the engine returns an error. Wrong token boundaries cost security. Lexical rules are the best-documented part of every dialect [52][59][62][63][56], so own parsers are viable where vendor parsers are unavailable. E4 and E5 are the gates that matter.
2. **Licensing and fidelity point the same way.** The dialects without a permissive vendor parser (Firebird, MySQL, MariaDB, SQL Anywhere) are exactly the ones where porting is blocked or impossible (IPL/IDPL, GPLv2, closed source). The dialects with permissive vendor parsers (PostgreSQL, SQL Server) are the ones where an own rewrite would cost the most: the largest grammars, plus 7 T-SQL versions. Option C follows this boundary.
3. **"One language per version" exists in practice only as tooling, and is costly there.** ScriptDom's copy-forward files grow to 1.2 MB each [9]. Engines and Roslyn use one grammar with version gates [1][5][98]. The user's premise (one language per dialect and version) is best kept at the **API** level (`DialectId` selects a front end per version) and implemented as flags inside one family grammar.
4. **Leniency is the common failure of multi-dialect prior art** [20][21][22][24][28]. Our toolkit inverts the default: no recovery, no union grammar, flags default off, and an unknown node becomes `partial` coverage.

## Contrary evidence

- **DuckDB moved away from hand-maintained LALR to PEG for extensibility** [26][27]. That supports "generated, composable grammars" over hand-written code. It does not overturn the recommendation: DuckDB needs runtime extensibility by third parties, which this analyzer does not. DuckDB also reports PEG costs: ordered-choice semantics, the need for memoization, and a prototype ≈10× slower than YACC.
- **CPython chose a generated PEG parser over hand-written code** [14]. CPython has one language and a core team that owns the grammar. Our case has 6 families and needs per-dialect overrides, which is where hand-written RD has precedent [16][17][18][21].
- **sqlparser-rs's `Dialect` trait grew to 200 capability methods** [21]. Shared-base extension accumulates hooks, which is a maintenance smell. Mitigation: hooks live in the toolkit, not Core, and the conformance kit guards regressions.
- **Red team not run** (configured off). These items come from the researchers' own findings.

## Recommendations

| # | Recommendation | Feeds | Confidence basis |
|---|---|---|---|
| 1 | Adopt C as the strategy; record it as a decision that refines Z6a | `dialect-parser/compiler-design.md` parser strategy; `bmad-output/architecture-v1.md` boundary table | medium-high: engine facts high [1][5][6][7][9]; weights are judgment |
| 2 | Define `IDialectPackage`, `IDialectFrontEnd`, `IDialectRules`, `IPlaceholderRewriter`, IR and conformance kit in PostgreSQL story 1 and freeze them after Firebird | PostgreSQL epic, shared Core story | high for the pattern (EF Core, Pomelo, Roslyn [94][97][98]); interfaces are a sketch |
| 3 | Replace the Firebird port with a clean-room own parser; ask owner and legal to approve the clean-room protocol instead of a port license | Firebird epic gates; license gate | medium: license texts high [81][82]; legal reading unconfirmed (SAS via secondary sources [84]; Google v Oracle unread [85]) |
| 4 | Build the PG lexer in-house and move the `@name`→`$n` rewrite into the PG package, differential-tested against libpg_query | REST API adoption epic, PG gate story | high for lexical rules [52]; libpg_query token access unverified |
| 5 | Make E1–E6 the acceptance evidence for every own-parser dialect; real-database oracles as designated `RealDb` tests | `dialect-parser/adapter-conformance.md` | medium: methods sourced [71][73][74][76][77]; no published agreement-rate precedent found |
| 6 | Version model: `FeatureSet` per (family, version, settings); no "latest" fallback | compiler design | high for the pattern [97][98]; thresholds need release-note extraction |
| 7 | Keep SQL Anywhere `refined: false` until engine evidence exists; extract the 17.0.01 SQL Reference productions into goldens | SQL Anywhere epic | medium: productions read from PDF [57]; prose not decoded |

## Open questions

| # | Question | What would answer it |
|---|---|---|
| 1 | Does the IDPL contain the IPL's "series of files / new file" clause, and does legal accept the clean-room protocol? | Full IDPL text read; legal review |
| 2 | SAP SQL Anywhere 17: `quoted_identifier` default, Transact-SQL vs Watcom parsing rules, statement delimiters | Readable SQL Reference prose (PDF with working fonts or JavaScript-rendered help.sap.com); a DevOps engine |
| 3 | MySQL 8.4 and MariaDB 11.x statement syntax pages (SELECT, INSERT … RETURNING in MariaDB) | Fetch the reference pages; compare with grammars-v4 MySQL grammar version |
| 4 | Does any .NET libpg_query wrapper expose the scanner (token stream) for the lexer oracle? | Read Npgquery and pgsqlparser APIs |
| 5 | Npgquery 1.2.0's PostgreSQL 18 status: README lists up to 17; the project probe saw 180006 | Re-run the probe; compare with pgsqlparser 2.1.0 |
| 6 | Firebird reserved-keyword changes 3→4→5 and statement-level transaction control | Release notes 4.0/5.0 keyword sections; real-database test |
| 7 | Effort estimates | First own-parser spike (Firebird SELECT subset) measured in person-days |
| 8 | ISO 9075-2:2023 BNF availability and cost | iso.org or a national standards body page |

## Source appendix

| # | Claim or finding it supports | Publisher | Pub date | Accessed | Confidence |
|---|---|---|---|---|---|
| [1] | PostgreSQL 15–18 `gram.y` sizes, `%expect 0`, CRUD reachability, churn | [PostgreSQL GDG (GitHub mirror)](https://raw.githubusercontent.com/postgres/postgres/REL_18_STABLE/src/backend/parser/gram.y) | branch head 2026-12-14 | 2026-12-14 | high (sizes); medium (heuristic counts) |
| [2] | `scan.l` size, `kwlist.h` keyword categories | [PostgreSQL GDG](https://raw.githubusercontent.com/postgres/postgres/REL_18_STABLE/src/include/parser/kwlist.h) | 2026-12-14 | 2026-12-14 | high |
| [3] | Parser pipeline; token filter keeps grammar LALR(1) | [PostgreSQL GDG parser README / parser.c](https://raw.githubusercontent.com/postgres/postgres/master/src/backend/parser/parser.c) | master 2026-12-14 | 2026-12-14 | high |
| [5] | MySQL 8.4 `sql_yacc.yy`, `sql_lex.cc`, `lex.h`; `%expect 59` | [Oracle (GitHub)](https://raw.githubusercontent.com/mysql/mysql-server/8.4/sql/sql_yacc.yy) | 2026-12-14 | 2026-12-14 | high |
| [6] | MariaDB 11.8 grammar split into `yy_mariadb.yy` and `yy_oracle.yy` | [MariaDB Foundation (GitHub)](https://raw.githubusercontent.com/MariaDB/server/11.8/sql/CMakeLists.txt) | 2026-12-14 | 2026-12-14 | high |
| [7] | Firebird v3.0.14/v4.0.7/v5.0.4 `parse.y`, `Parser.cpp`, `keywords.cpp` sizes and headers | [Firebird Project (GitHub)](https://raw.githubusercontent.com/FirebirdSQL/firebird/v3.0.14/src/dsql/parse.y) | tag v3.0.14 | 2026-12-14 | high |
| [8] | btyacc is a public-domain backtracking yacc | [Firebird Project, extern/btyacc/README](https://raw.githubusercontent.com/FirebirdSQL/firebird/master/extern/btyacc/README) | undated | 2026-12-14 | high |
| [9] | ScriptDom per-version ANTLR 2.7.5 grammars, sizes, rules, test assets, MIT | [Microsoft (GitHub)](https://github.com/microsoft/SqlScriptDOM) | main, pushed 2026-11-09 | 2026-12-14 | high |
| [10] | ScriptDom maintainers: one grammar per SQL Server version | [Microsoft, copilot-instructions.md](https://raw.githubusercontent.com/microsoft/SqlScriptDOM/main/.github/copilot-instructions.md) | main | 2026-12-14 | high |
| [11] | Vendored ANTLR notice "cleared only for limited use" | [Microsoft, OSSREADME_0211.txt](https://raw.githubusercontent.com/microsoft/SqlScriptDOM/main/SqlScriptDom/antlr/antlr/OSSREADME_0211.txt) | main | 2026-12-14 | medium |
| [12] | SQLite hand-coded tokenizer, Lemon rationale; `parse.y` size | [SQLite architecture](https://www.sqlite.org/arch.html) | undated | 2026-12-14 | high |
| [13] | Roslyn hand-written parser, full-fidelity requirements, incremental Blender | [.NET Foundation, Roslyn-Overview](https://raw.githubusercontent.com/dotnet/roslyn/main/docs/wiki/Roslyn-Overview.md) | undated | 2026-12-14 | high |
| [14] | PEP 617 PEG parser rationale; `python.gram` size | [Python Software Foundation, PEP 617](https://peps.python.org/pep-0617/) | 2020-03-24 | 2026-12-14 | high |
| [15] | javac hand-written recursive descent | [OpenJDK, JavacParser.java](https://raw.githubusercontent.com/openjdk/jdk/master/src/jdk.compiler/share/classes/com/sun/tools/javac/parser/JavacParser.java) | master | 2026-12-14 | high |
| [16] | Go 1.6 parser hand-written instead of yacc | [Go project, Go 1.6 release notes](https://go.dev/doc/go1.6) | 2016-02 | 2026-12-14 | high |
| [17] | GCC 3.4 C++ and 4.1 C hand-written RD parsers | [GNU GCC changes 3.4](https://gcc.gnu.org/gcc-3.4/changes.html) | 2004 / 2006 | 2026-12-14 | high |
| [18] | Clang rationale for hand-built RD parser | [LLVM Project, Clang features](https://clang.llvm.org/features.html) | undated | 2026-12-14 | high |
| [19] | MySQL Workbench ANTLR grammar, 5.6–8.0, runtime version switch | [Oracle, MySQLParser.g4 (8.0)](https://raw.githubusercontent.com/mysql/mysql-workbench/8.0/library/parsers/grammars/MySQLParser.g4) | header 2020 | 2026-12-14 | high |
| [20] | sqlglot leniency, dialects, versions, benchmarks, code sizes | [tobymao/sqlglot (GitHub)](https://github.com/tobymao/sqlglot) | current | 2026-12-14 | high |
| [21] | sqlparser-rs Dialect trait, 200 `supports_*`, leniency, code sizes | [Apache DataFusion sqlparser-rs](https://github.com/apache/datafusion-sqlparser-rs) | current | 2026-12-14 | high |
| [22] | Calcite template extension, `SqlConformanceEnum` | [Apache Calcite adapter docs](https://calcite.apache.org/docs/adapter.html) | undated | 2026-12-14 | high |
| [23] | Downstream Calcite config and CALCITE-4701 | [Apache JIRA CALCITE-4701](https://issues.apache.org/jira/browse/CALCITE-4701) | various | 2026-12-14 | medium |
| [24] | JSqlParser one grammar, toggles, license | [JSQLParser (GitHub)](https://github.com/JSQLParser/JSqlParser) | current | 2026-12-14 | high |
| [25] | GoogleSQL no API stability; feature subsets | [Google, googlesql](https://github.com/google/googlesql) | current | 2026-12-14 | high |
| [26] | DuckDB 2.0 PEG parser; Bison conflicts; memoization numbers | [DuckDB Labs blog](https://duckdb.org/2026/08/20/duckdb-20-peg-parser) | 2026-08-20 | 2026-12-14 | high |
| [27] | Runtime-extensible parsers; PEG ≈10× slower prototype | [DuckDB Labs blog / CIDR 2025](https://duckdb.org/2024/11/22/runtime-extensible-parsers) | 2024-11-22 | 2026-12-14 | medium |
| [28] | TiDB "parsed but ignored" constructs | [PingCAP, MySQL compatibility](https://docs.pingcap.com/tidb/stable/mysql-compatibility/) | stable | 2026-12-14 | high |
| [29] | Vitess MySQL grammar gaps | [Vitess issue 8604](https://github.com/vitessio/vitess/issues/8604) | 2021 | 2026-12-14 | medium |
| [30] | grammars-v4 SQL folders; no Firebird or SQL Anywhere; PG grammar ambiguous | [antlr/grammars-v4](https://github.com/antlr/grammars-v4/tree/master/sql) | 2026-12-14 | 2026-12-14 | high |
| [31] | Oracle-authored grammars-v4 MySQL grammar: BSD-3, version predicates, 8.0.200, trunk merge 2024-01 | [Oracle / antlr grammars-v4 mysql/Oracle](https://github.com/antlr/grammars-v4/tree/master/sql/mysql/Oracle) | 2026-12-02 commits | 2026-12-14 | high |
| [32] | Oracle MySQL grammar ambiguity issue | [grammars-v4 issue 4279](https://github.com/antlr/grammars-v4/issues/4279) | 2024-10-10 | 2026-12-14 | high |
| [33] | grammars-v4 T-SQL "not fully complete"; MariaDB 10.0/10.2 | [antlr/grammars-v4 mariadb README](https://github.com/antlr/grammars-v4/blob/master/sql/mariadb/README.md) | n.d. | 2026-12-14 | high |
| [34] | tree-sitter always returns a tree with ERROR/MISSING nodes | [tree-sitter (GitHub)](https://github.com/tree-sitter/tree-sitter) | current | 2026-12-14 | high |
| [35] | Gudu GSP dialect claims; no Firebird or MariaDB | [Gudu Software, sqlparser.com](https://www.sqlparser.com/) | 2026 | 2026-12-14 | medium |
| [36] | SqlParserCS dialects, downloads, leniency | [TylerBrinks/SqlParser-cs](https://github.com/TylerBrinks/SqlParser-cs) | 2026-06-07 | 2026-12-14 | high |
| [38] | pgsqlparser 2.1.0 (libpg_query 18.1, native libs); Npgquery README versions | [mysticmind/pgsqlparser-dotnet](https://github.com/mysticmind/pgsqlparser-dotnet) | 2026-10-09 | 2026-12-14 | high / medium |
| [40] | ANTLR C# runtime downloads; SLL/LL prediction modes | [NuGet Antlr4.Runtime.Standard](https://www.nuget.org/packages/Antlr4.Runtime.Standard) | 4.13.1 | 2026-12-14 | high |
| [41] | Two-stage parsing; BailErrorStrategy throws | [ANTLR FAQ](https://github.com/antlr/antlr4/blob/master/doc/faq/general.md) | living | 2026-12-14 | high |
| [42] | ALL(*) O(n⁴) worst case, linear in practice | [Parr, Harwell, Fisher, OOPSLA 2014](https://2014.splashcon.org/details/oopsla2014/18/Adaptive-LL-Parsing-The-Power-of-Dynamic-Analysis) | 2014-10 | 2026-12-14 | high |
| [43] | ANTLR 4 grammar import semantics | [ANTLR grammars.md](https://github.com/antlr/antlr4/blob/master/doc/grammars.md) | living | 2026-12-14 | high |
| [44] | Rats! modular PEG | [Grimm, PLDI 2006](https://cs.nyu.edu/media/publications/TR2004-854.pdf) | 2006-06 | 2026-12-14 | medium |
| [45] | Modular determinism analysis for LR composition | [Schwerdfeger & Van Wyk, PLDI 2009](https://conservancy.umn.edu/items/9891a964-184f-4b64-9936-91b96311981f) | 2009-06 | 2026-12-14 | high |
| [47] | Trees that grow | [Najd & Peyton Jones, Microsoft Research](https://www.microsoft.com/en-us/research/publication/trees-that-grow/) | 2017 | 2026-12-14 | high |
| [48] | Roslyn red-green trees | [Eric Lippert](https://ericlippert.com/2012/06/08/red-green-trees/) | 2012-06-08 | 2026-12-14 | high |
| [49] | Exceptions "orders of magnitude slower"; Try-pattern | [Microsoft .NET design guidelines](https://learn.microsoft.com/dotnet/standard/design-guidelines/exceptions-and-performance) | living | 2026-12-14 | high |
| [50] | `Utf8JsonReader` ref struct; `SearchValues` | [Microsoft Learn Utf8JsonReader](https://learn.microsoft.com/dotnet/api/system.text.json.utf8jsonreader) | living | 2026-12-14 | high |
| [51] | PostgreSQL 18 SELECT synopsis and CRUD completeness | [PGDG docs](https://www.postgresql.org/docs/18/sql-select.html) | versioned | 2026-12-14 | high |
| [52] | PostgreSQL lexical rules: operators, dollar quotes, nested comments, `U&` | [PGDG docs](https://www.postgresql.org/docs/18/sql-syntax-lexical.html) | versioned | 2026-12-14 | high |
| [53] | PostgreSQL keyword appendix | [PGDG docs](https://www.postgresql.org/docs/18/sql-keywords-appendix.html) | versioned | 2026-12-14 | high |
| [54] | Firebird 5.0 Language Reference BNF notation, SELECT §6.1.18 | [Firebird Project](https://firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-dml.html) | versioned | 2026-12-14 | high |
| [55] | Firebird 5.0 release notes DML changes and new keywords | [Firebird Project](https://firebirdsql.org/file/documentation/release_notes/html/en/5_0/rlsnotes50.html) | 2026-04-03 | 2026-12-14 | high |
| [56] | Firebird 3.0 Language Reference under PDL; dialect 1 vs 3; lexical features | [Firebird Project](https://firebirdsql.org/file/documentation/html/en/refdocs/fblangref30/firebird-30-language-reference.html) | 2017–2026 | 2026-12-14 | high |
| [57] | SQL Anywhere 17.0.01 SELECT productions (lead extraction) | [SAP SQL Reference PDF](https://help.sap.com/doc/0ad6ee207bdc48c58ab2acfcad1b2300/17.0.01/en-US/SQL-Anywhere-Server-SQL-Reference-en.pdf) | 17.0.01 | 2026-12-14 | medium |
| [58] | SQL Anywhere 12.0.1 `quoted_identifier` option | [SAP/Sybase infocenter](https://infocenter.sybase.com/help/topic/com.sybase.help.sqlanywhere.12.0.1/dbadmin/quoted-identifier-option.html) | 12.0.1 | 2026-12-14 | medium |
| [59] | MySQL 8.4 comments and executable comments | [Oracle MySQL docs](https://dev.mysql.com/doc/refman/8.4/en/comments.html) | versioned | 2026-12-14 | high |
| [60] | MySQL 8.4 keywords New/Removed | [Oracle MySQL docs](https://dev.mysql.com/doc/refman/8.4/en/keywords.html) | versioned | 2026-12-14 | high |
| [61] | MySQL 8.4 sql_mode lexing effects | [Oracle MySQL docs](https://dev.mysql.com/doc/refman/8.4/en/sql-mode.html) | versioned | 2026-12-14 | high |
| [62] | MariaDB executable comment forms | [MariaDB KB](https://mariadb.com/kb/en/comment-syntax/) | undated | 2026-12-14 | high |
| [63] | T-SQL syntax conventions; `;` future requirement; Applies-to model | [Microsoft Learn](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/transact-sql-syntax-conventions-transact-sql) | 2026-10-19 | 2026-12-14 | high |
| [64] | T-SQL CTE and MERGE semicolon rules; MERGE reserved by compatibility level | [Microsoft Learn MERGE](https://learn.microsoft.com/en-us/sql/t-sql/statements/merge-transact-sql) | undated | 2026-12-14 | high |
| [65] | GO is a client command | [Microsoft Learn GO](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/sql-server-utilities-statements-go) | undated | 2026-12-14 | high |
| [66] | QUOTED_IDENTIFIER semantics | [Microsoft Learn](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-quoted-identifier-transact-sql) | undated | 2026-12-14 | high |
| [67] | Savage SQL-92/99/2003 BNF, no license | [ronsavage.github.io/SQL](https://ronsavage.github.io/SQL/) | undated | 2026-12-14 | high |
| [69] | PQS 121 bugs (OSDI 2020) | [USENIX OSDI 2020, Rigger & Su](https://usenix.org/conference/osdi20/presentation/rigger) | 2020 | 2026-12-14 | high |
| [70] | SQUIRREL 63 bugs, validity | [Zhong et al., CCS 2020](https://arxiv.org/pdf/2006.02398) | 2020 | 2026-12-14 | high |
| [71] | Grammar testing rule and branch coverage | [Lämmel, FASE 2001](https://link.springer.com/doi/10.1007/3-540-45314-8_15) | 2001 | 2026-12-14 | medium |
| [72] | PostgreSQL PREPARE scope | [PGDG docs](https://www.postgresql.org/docs/current/sql-prepare.html) | current | 2026-12-14 | high |
| [73] | Parse message single-statement rule | [PGDG protocol flow](https://www.postgresql.org/docs/current/protocol-flow.html) | current | 2026-12-14 | high |
| [74] | SET PARSEONLY syntax-only | [Microsoft Learn](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-parseonly-transact-sql) | 2026-10-19 | 2026-12-14 | high |
| [75] | SET NOEXEC compile without execute | [Microsoft Learn](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-noexec-transact-sql) | 2026-11-02 | 2026-12-14 | high |
| [76] | MySQL PREPARE single statement, `?` markers | [Oracle MySQL docs](https://dev.mysql.com/doc/refman/8.4/en/prepare.html) | 8.4 | 2026-12-14 | high |
| [77] | `isc_dsql_prepare` checks syntax without executing | [Embarcadero InterBase docwiki](https://docwiki.embarcadero.com/InterBase/15/en/Isc_dsql_prepare()) | n.d. | 2026-12-14 | medium |
| [78] | firebird-qa MIT, Firebird 3–5 | [FirebirdSQL/firebird-qa](https://github.com/FirebirdSQL/firebird-qa) | current | 2026-12-14 | high |
| [79] | CockroachDB operator precedence differs from PostgreSQL | [Cockroach Labs](https://www.cockroachlabs.com/docs/v26.3/postgresql-compatibility) | v26.3 | 2026-12-14 | medium |
| [81] | IPL 1.0 §1.9, §3.7, MPL 1.1 basis | [Firebird Project, IPL text](https://www.firebirdsql.org/en/interbase-public-license/) | c. 2000 | 2026-12-14 | high |
| [82] | IDPL 1.0 §1.9, §3.1, §3.2 | [Firebird Project, IDPL text](https://www.firebirdsql.org/en/initial-developer-s-public-license-version-1-0/) | v1.0 | 2026-12-14 | high (partial) |
| [83] | PDL defines MPL-like rights for documentation | [Firebird Project, PDL](https://www.firebirdsql.org/en/public-documentation-license/) | 2005-02-22 | 2026-12-14 | high |
| [84] | SAS v WPL: language and functionality not protected expression | [Society for Computers and Law](https://www.scl.org/2436-sas-v-wpl-no-copyright-says-ecj/) | 2012 | 2026-12-14 | medium (secondary) |
| [85] | Google v. Oracle (not read) | [Supreme Court of the United States](https://www.supremecourt.gov/opinions/20pdf/18-956_d18f.pdf) | 2021-04-05 | 2026-12-14 | low |
| [86] | MySQL `sql_yacc.yy` GPLv2 + FOSS exception reference | [Oracle (GitHub) LICENSE](https://raw.githubusercontent.com/mysql/mysql-server/8.4/LICENSE) | 2026 | 2026-12-14 | high |
| [87] | MariaDB `sql_yacc.yy` GPLv2 | [MariaDB (GitHub)](https://raw.githubusercontent.com/MariaDB/server/11.4/sql/sql_yacc.yy) | 11.4 | 2026-12-14 | high |
| [88] | Licenses: sqlglot MIT, sqlparser-rs Apache-2.0, ScriptDom MIT, SqlParser-cs MIT | [GitHub LICENSE files (sqlglot)](https://raw.githubusercontent.com/tobymao/sqlglot/main/LICENSE) | main | 2026-12-14 | high |
| [89] | grammars-v4 PG/T-SQL/MariaDB MIT headers | [grammars-v4 TSqlParser.g4](https://raw.githubusercontent.com/antlr/grammars-v4/master/sql/tsql/TSqlParser.g4) | master | 2026-12-14 | high |
| [90] | `DbProviderFactories.RegisterFactory`/`GetFactory` | [Microsoft Learn](https://learn.microsoft.com/en-us/dotnet/framework/data/adonet/obtaining-a-dbproviderfactory) | 2026-10-22 | 2026-12-14 | high |
| [91] | `DataSourceInformation` metadata fields | [Microsoft Learn](https://learn.microsoft.com/en-us/dotnet/framework/data/adonet/common-schema-collections) | 2025-12-02 | 2026-12-14 | high |
| [92] | Npgsql marker pattern depends on `EnableSqlRewriting` | [Npgsql NpgsqlSchema.cs](https://github.com/npgsql/npgsql/blob/main/src/Npgsql/NpgsqlSchema.cs) | main | 2026-12-14 | high |
| [93] | MySqlConnector marker pattern `@` | [MySqlConnector SchemaProvider.cs](https://github.com/mysql-net/MySqlConnector/blob/master/src/MySqlConnector/Core/SchemaProvider.cs) | master | 2026-12-14 | high |
| [94] | EF Core provider guide; specification test packages | [Microsoft Learn](https://learn.microsoft.com/en-us/ef/core/providers/writing-a-provider) | 2026-11-24 | 2026-12-14 | high |
| [95] | EF Core provider service replacement; `ISqlGenerationHelper` | [dotnet/efcore](https://github.com/dotnet/efcore/blob/main/src/EFCore.SqlServer/Extensions/SqlServerServiceCollectionExtensions.cs) | main | 2026-12-14 | high |
| [96] | Npgsql EF `SetPostgresVersion` | [npgsql/efcore.pg](https://github.com/npgsql/efcore.pg/blob/main/src/EFCore.PG/Infrastructure/NpgsqlDbContextOptionsBuilder.cs) | main | 2026-12-14 | high |
| [97] | Pomelo `ServerVersion` family + version + `Supports` flags | [PomeloFoundation](https://github.com/PomeloFoundation/Pomelo.EntityFrameworkCore.MySql/blob/main/src/EFCore.MySql/Infrastructure/MySqlServerVersion.cs) | main | 2026-12-14 | high |
| [98] | Roslyn `MessageID.RequiredVersion` per feature | [dotnet/roslyn MessageID.cs](https://github.com/dotnet/roslyn/blob/main/src/Compilers/CSharp/Portable/Errors/MessageID.cs) | main | 2026-12-14 | high |
| [99] | Keyed DI services | [Microsoft Learn](https://learn.microsoft.com/en-us/dotnet/core/extensions/dependency-injection/overview) | 2026-04-23 | 2026-12-14 | high |
| [100] | `TSqlParser.Create(SqlVersion, Boolean)` | [Microsoft Learn](https://learn.microsoft.com/en-us/dotnet/api/microsoft.sqlserver.transactsql.scriptdom.tsqlparser?view=sql-dacfx-150) | n.d. | 2026-12-14 | medium |
| [101] | jOOQ `SQLDialect` family/predecessor model | [Data Geekery jOOQ javadoc](https://www.jooq.org/javadoc/latest/org.jooq/org/jooq/SQLDialect.html) | 3.21.10 | 2026-12-14 | high |
| [102] | ANTLR 2 syntactic predicates implemented with exceptions | [ANTLR 2 metalanguage doc (mirror)](https://sds.sourceforge.net/src/antlr/doc/metalang.html) | ANTLR 2.7 era | 2026-12-14 | medium |

Digest references such as `[D6-15]` point to numbered findings in `digests/<dimension>-r1-1.md`. `D0-n` points to `digests/d0-lead-grammar-counts.md`.

## Staleness map

Computed with `recon_kit.py staleness` (windows in months: version 1, ecosystem 6, size/technology/landscape/oracle/source 12, pattern/rationale/performance/license/legal 24; today 2026-12-14).

| Claim (ledger ref) | Class | Published | Re-check by | Note |
|---|---|---|---|---|
| [38] pgsqlparser 2.1.0 / Npgquery PostgreSQL 18 status | version | 2026-10 | **2026-11 (overdue)** | re-check before the PostgreSQL story starts |
| [26] DuckDB PEG move and costs | landscape | 2026-08 | 2027-08 | |
| [74] SQL Server PARSEONLY / NOEXEC oracle semantics | oracle | 2026-10 | 2027-10 | |
| [9] ScriptDom per-version grammar family | technology | 2026-11 | 2027-11 | re-check when ScriptDom ships a new major |
| [1] [3] [5] [6] [7] engine grammar sizes and mechanisms | size / technology | 2026-12 | 2027-12 | re-measure on each engine major release |
| [21] [30] [79] [57] [73] prior-art leniency, grammars-v4 coverage, CockroachDB drift, SQL Anywhere productions, Parse rule | landscape / source / oracle | 2026-12 | 2027-12 | |
| [31] [86] [49] [97] [98] licenses and patterns | license / pattern / performance | 2026-12 | 2028-12 | |
| [81] [82] [83] [84] [102] [16] [14] | license / legal / technology / rationale | 2000–2020 | flagged "stale" by age only | fixed historical texts (license versions, judgments, release notes); re-check only if a new license version or ruling appears |

Earliest actionable re-check: **[38] now (overdue since 2026-11)**. The selection as a whole should be refreshed after **2027-06** (two quarters), as the selection method requires.
