# Algorithms digest r1-1: offline per-request SQL safety analyzer

Decision served: which algorithms an offline per-request SQL analyzer should use. The analyzer runs on .NET 8, parses PostgreSQL with libpg_query and SAP SQL Anywhere 17 with a hand-written parser. It must detect DDL and non-CRUD effects, unbounded UPDATE and DELETE, inline values and SQL-injection evidence.
Accessed: 2026-12-11. Budget used: 16 tool calls, 12 cited sources. Search-summary snippets were used for some papers. Their full PDFs were not read; this is marked in the confidence column.

Class legend: P = primary (paper by the authors, official docs, maintainer repo); S = secondary (news or survey).

## Findings

| # | Claim | Source URL | Publisher | Pub date | Confidence | Class |
|---|---|---|---|---|---|---|
| 1 | Parse-tree validation (SQLGuard) compares the query's parse tree before and after user input is inserted. It accepts the query only when the node structure is identical. Overhead was about 3 ms per query in a J2EE case study. A listed limitation is the unguessability of the demarcation key. | https://cse.osu.edu/~weide/rsrg/documents/2005/05BWS.pdf | ACM SEM'05 (Buehrer, Weide, Sivilotti) | 2005 | Medium (abstract and slides via search, full PDF not read) | P |
| 2 | SQLCHECK uses a grammar-based definition: input must be a syntactic unit of the augmented grammar. The authors report zero false positives, zero false negatives and low overhead on their own test set. No independent replication was found. | https://www.cs.ucdavis.edu/~su/publications/popl06.pdf | ACM POPL (Su, Wassermann) | 2006 | Medium (abstract via search) | P |
| 3 | AMNESIA builds a model of legitimate queries with static analysis and checks it at runtime. It stopped 1,470 of 1,470 attacks with 0 false positives on 3,500 legitimate accesses, with overhead below 1 ms. The same authors list false positives as a limitation when queries are built by string manipulation. | https://sites.cc.gatech.edu/fac/Alex.Orso/papers/halfond.orso.ASE05.pdf | ACM/IEEE ASE (Halfond, Orso) | 2005 | Medium | P |
| 4 | DIGLOSSIA parses the query twice: once as written and once with application characters mapped to shadow characters. It requires the two trees to be isomorphic and all code in the shadow query to come from the application. It claims no false positives or false negatives, but it needs taint, meaning provenance tracking, inside the interpreter. | https://www.cs.utexas.edu/~shmat/shmat_ccs13.pdf | ACM CCS (Son, McKinley, Shmatikov) | 2013 | Medium | P |
| 5 | libinjection looks only at the first 5 tokens after folding. Filler before a payload evades it. Ordinary prose such as `total (5); tax included` is flagged. An unquoted `or 1=1` is not flagged. Raising MAX_TOKENS degrades detection at 6 and crashes at 7 or 8. The maintainers say to treat a hit as one signal and a miss as no proof of safety. | https://github.com/libinjection/libinjection | libinjection maintainers (GitHub) | README, v4.0.0 | High | P |
| 6 | A researcher published bypasses of libinjection's lexical checks for blind SQL injection (MySQL string, regex and conditional-SELECT techniques). | https://portswigger.net/daily-swig/libinjections-sql-injection-defenses-cracked | PortSwigger Daily Swig | about 2021 (unverified date) | Medium | S |
| 7 | The libpg_query fingerprint ignores constants, ParamRef, Alias and location. It also ignores function bodies (`CreateFunctionStmt.options`) and `DoStmt.args`. It treats IN and ANY the same, sorts and deduplicates target and FROM lists, strips digit runs from table names, and skips nodes deeper than 100 levels. It is a 64-bit XXH3 hash. **It therefore cannot serve as a security allowlist by itself.** | https://github.com/pganalyze/libpg_query/wiki/Fingerprinting | pganalyze (maintainer wiki) | v3.1 rules | High | P |
| 8 | The libpg_query README does not publish latency or memory numbers. It has a benchmark directory without published results. The 18-latest branch targets PostgreSQL 18, and the 17 branch receives critical fixes only. Every result needs an explicit free call. | https://github.com/pganalyze/libpg_query | pganalyze | accessed 2026-12-11 | High | P |
| 9 | libpg_query is thread-safe through thread-local state and has a top-level memory context per thread. That context is freed when the thread exits (since 13-2.0.4). `pg_query_exit` frees it manually. | https://docs.rs/crate/pg_query/latest/source/libpg_query/pg_query.h (and the libpg_query CHANGELOG) | pganalyze, via the docs.rs mirror | 13-2.0.4 and later | Medium-High | P |
| 10 | pgsqlparser 2.1.0 wraps libpg_query 18.1 (PostgreSQL 18 parser). It targets .NET 8, 9 and 10, works with trimming and AOT, bundles native libraries and is MIT-licensed. Its API covers parse to protobuf AST, normalize, scan and deparse. Npgquery 1.1.0 targets netstandard2.1. No published latency figures or known-issue lists were found for either. | https://www.nuget.org/packages/pgsqlparser | NuGet (mysticmind) | 2.1.0 | Medium-High | P |
| 11 | A data-modifying statement in WITH is allowed only at the top level, runs once and always to completion even if no one references it, and runs without RETURNING. `WITH t AS (DELETE FROM foo) DELETE FROM bar` deletes from both tables. | https://www.postgresql.org/docs/current/queries-with.html | PostgreSQL Global Development Group | current (18) | High | P |
| 12 | A VOLATILE function can do anything, including modifying the database. STABLE and IMMUTABLE functions may contain only SELECT, but they can still call VOLATILE functions that modify data. Volatility labels are promises, not enforcement. | https://www.postgresql.org/docs/current/xfunc-volatility.html | PostgreSQL Global Development Group | current (18) | High | P |
| 13 | General SQL query equivalence is undecidable. SMT tools such as EQUITAS (Z3) and VeriEQL model three-valued logic and NULL. They give complete answers only in fragments, or bounded answers. | https://arxiv.org/pdf/2403.03193v1 | arXiv (VeriEQL, OOPSLA'24) | 2024 | Medium | P |
| 14 | Pratt parsing handles operator precedence inside recursive descent with binding powers. The core is about 40 lines of code. | https://matklad.github.io/2020/04/13/simple-but-powerful-pratt-parsing | matklad (rust-analyzer author) | 2020-04-13 | High | P |
| 15 | ParserFuzz extracts grammar rules from a DBMS's syntax definition files to generate queries with coverage feedback. SQLancer's differential oracles (NoREC, TLP) target logic bugs in the DBMS, not in standalone parsers. | https://arxiv.org/html/2503.03893v2 | arXiv | 2025 | Medium | P |

## Recommendation per question

### Q1: Structural injection detection

| Approach | Guarantee | False positive / false negative evidence | Needs template or provenance | Runtime cost | Fit for "trusted authored templates + runtime parameters" |
|---|---|---|---|---|---|
| ✅ Parse-tree or template validation (SQLGuard, SQLCHECK, AMNESIA) | Structural: rejects any change in the tree | Self-reported 0/0 (findings 1-3) | Yes: the template defines the intended tree | Under 1 ms to about 3 ms (2005 hardware) | **Best fit**: the template is the intended model; compare the runtime AST with the template AST, and parameters may appear only at ParamRef |
| ⚠️ DIGLOSSIA dual parse | Precise, provenance-based | Claims none (finding 4) | Needs per-character taint | Interpreter modification | Not needed, because parameters are already separated |
| ⚠️ pg_query fingerprint allowlist | None for security (finding 7) | Collisions by design: function bodies and DO arguments are ignored, lists are sorted | Template set | Cheap hash | Use only as a cache or index key; follow it with a full AST comparison |
| ❌ libinjection or regex as a gate | Heuristic | Documented false positives and false negatives (findings 5-6) | No | Fast | Use only as an advisory signal on raw string inputs |
| ❌ Machine learning | Probabilistic | Not researched this run (unverified belief: weak guarantees) | Training data | Model inference | Not suitable as a gate |

### Q2: Tautology and always-true WHERE detection

| Option | Recommendation |
|---|---|
| ✅ Constant folding with three-valued logic over AST literals and parameters | Primary check: reject a missing WHERE, a WHERE that folds to TRUE, and a WHERE that references no column of the target table. The cost is linear in the size of the AST. This is an unverified design inference; no tool source was retrieved this run. |
| ⚠️ SMT (Z3) | Validity of quantifier-free predicates is decidable for linear arithmetic and similar theories. Full SQL equivalence is undecidable (finding 13). Use it only offline or in CI on templates, not per request. No latency numbers were found. |
| ⚠️ Abstract interpretation | No source retrieved this run (unverified belief). |
| Policy | Fail closed: if a WHERE clause cannot be shown to restrict rows, require it to be a parameter-bound predicate on a key column. |

### Q3: Complete effect detection over the AST

| Practice | Recommendation |
|---|---|
| Traversal | Walk the protobuf AST generically, so every node is visited. Keep an allowlist of known node types and reject unknown nodes (fail closed). Do not rely on a hand-picked visitor, which can miss new node types after a parser upgrade. |
| CTE | Inspect every `WithClause.ctes[*].ctequery`. A DML statement there runs even if nothing references it (finding 11). |
| Functions | Treat any FuncCall as a potential write unless it is on an allowlist of names. Volatility labels are not enforced (finding 12). Resolving volatility through the catalog is not offline. |
| Triggers and rules | Cannot be seen from the AST. State this residual risk or enforce it with database permissions. |
| Other | Reject DoStmt, CALL, COPY, multi-statement input and SELECT INTO. Do not compare fingerprints, because they skip nodes deeper than 100 levels and function bodies. |

### Q4: libpg_query in .NET

| Topic | Recommendation |
|---|---|
| Wrapper | ✅ pgsqlparser 2.x (net8 and later, PostgreSQL 18, AOT, maintained). |
| Threads | Thread-safe through thread-local state. Thread-pool threads keep their memory context alive, which is acceptable. Free every result. |
| Latency | ❓ No published numbers. Measure p50 and p99 on our own queries with BenchmarkDotNet. |

### Q5: Hand-written SQL Anywhere 17 parser

| Topic | Recommendation |
|---|---|
| Design | Recursive descent for statements and Pratt parsing for expressions (finding 14). Use a closed grammar subset and reject anything outside it. |
| Robustness | Set a depth limit and a token and length limit. Give no error-recovery leniency when the input is a security gate. |
| Testing | Grammar-based generation from the dialect documentation (in the style of ParserFuzz, finding 15). Run differential checks against the real engine: when the engine accepts a statement, check that the parser classifies it the same way. Fuzz with SharpFuzz or a similar tool (tool not verified this run). |

## Leads
- Halfond, Viegas and Orso, "A Classification of SQL Injection Attacks and Countermeasures" (2006): taxonomy not fetched.
- Ray and Ligatti, a definition of code injection (POPL 2012), cited by DIGLOSSIA.
- CANDID (Bandhakavi et al., CCS 2007): not searched.
- matklad, "Resilient LL parsing tutorial" (2023-05-21).
- The libpg_query `benchmark/` directory: may contain runnable benchmarks.
- SQLSolver and SPES for decidable predicate fragments.

## Not found
- Published latency and memory figures for libpg_query parse and fingerprint, and for the .NET wrappers, including known issues.
- CANDID and machine-learning evidence (not searched within budget).
- A tool that specifically detects always-true WHERE clauses under three-valued logic.
- Fuzzing or robustness guidance specific to SQL Anywhere.
- Independent replication of the zero false-positive claims for SQLCHECK and AMNESIA.
