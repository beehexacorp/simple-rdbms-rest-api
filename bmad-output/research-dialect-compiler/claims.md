---
topic: Extensible multi-dialect SQL compiler front end vs vendor parsers
type: technical
decision: Select A keep vendor parser per dialect / B own extensible .NET front-end framework with vendor parsers as oracles / C hybrid, for SQL Analysis CRUD profile v2
preset: deep (assumed)
shape: select
created: 2026-12-14T23:28
---

- (decision) Plan (headless, auto-approved): technical pack, select shape, breadth-first topology, 7 researchers D1 engines, D2a prior art JVM/Python/Rust/C++, D2b grammars and .NET, D3 algorithms, D4 published syntax, D5 correctness, D6 licensing+hard parts; lead counts grammar files directly from upstream repositories; requirements G1-G6 and weights in brief.md
- (decision) Run folder placed at simple-rdbms-rest-api/bmad-output/research-dialect-compiler/ per caller instruction, not the configured {output_folder}/initiative-data-gateway path
- (assumption) Headless: preset raised from configured standard to deep (subagents 7 > deep's 6, justified by 7 independent question clusters); validation normal; red team off per config
- (assumption) Criterion weights (fidelity 30, uniform AST/extension 20, maintenance 15, effort 15, performance 10, licensing 10) are the lead's judgment, re-weightable in the matrix
- (assumption) Firebird target version 3.0 per caller; 4.0/5.0 noted as deltas
- (assumption) No briefing HTML (output_format auto + headless)
- (decision) Mid-run scope change (coordinator relaying user requirements 2026-12-14), binding constraints not options: R1 one syntax parser = one library per dialect, selected at runtime from connection's declared dialect + server version; R2 validation is its own abstraction over the syntax tree, shared CRUD profile v2 theory, only dialect content differs (placeholder styles :name @name ? $n, literal-role node kinds, statement-head map, transaction control); R3 abstraction-first plugin/provider libraries: adding dialect N+1 = implement parser + dialect-rules package + register, no change to Core/evaluator/REST consumer; show extension points, registry, version composition, add-dialect checklist; evaluate prior art (sqlglot, sqlparser-rs, Calcite, ScriptDom family, Roslyn providers, DbProviderFactory) against plug-in requirement; R4 section on @name->$n rewrite and per-dialect placeholders as dialect-package responsibilities
- (decision) Plan adjusted: add researcher D7 (.NET provider/plugin patterns: DbProviderFactory/DbProviderFactories, ADO.NET DataSourceInformation ParameterMarkerFormat/Pattern, EF Core database provider model, Roslyn language-service export, .NET 8 keyed DI services, AssemblyLoadContext plugins); brief.md amended
- (source) D0 lead: upstream grammar files measured (PG 15-18 gram.y/scan.l/kwlist.h, MySQL 8.0/8.4 sql_yacc.yy, MariaDB 11.8, Firebird v3.0.14/v4.0.7/v5.0.4 parse.y, ScriptDom TSql*.g tree, SQLite parse.y, Roslyn/Go/javac/CPython, sqlglot, sqlparser-rs, Calcite) -> digests/d0-lead-grammar-counts.md
- (source) D1: 36 findings, engine and compiler parser technology (GitHub sources, official docs, PEP 617, Go 1.6, GCC, Clang) -> digests/d1-r1-1.md
- (source) D2a: 21 findings, sqlglot, sqlparser-rs, Calcite, JSqlParser, GoogleSQL, DuckDB, TiDB, Vitess -> digests/d2a-r1-1.md
- (source) D2b: 23 findings, grammars-v4, tree-sitter, Gudu, SqlParserCS, ScriptDom, pgsqlparser/Npgquery, ANTLR C#, Parlot/Pidgin/Superpower -> digests/d2b-r1-1.md
- (source) D3: 20 findings, ALL(*), PEG, LALR composition, Rats!, Copper, MontiCore/Neverlang, trees that grow, Roslyn red-green, .NET exceptions and Utf8JsonReader -> digests/d3-r1-1.md
- (source) D4: 22 findings, PG/Firebird/MySQL/MariaDB/T-SQL syntax docs; SA17 and ISO unverified in r1 -> digests/d4-r1-1.md
- (source) D5: 18 findings, differential testing, SQLancer, SQUIRREL, Lämmel, corpora, parse-only oracles -> digests/d5-r1-1.md
- (source) D6: 32 findings, IPL/IDPL/PDL texts, SAS v WPL (aggregators), grammar licenses, per-dialect lexical hard parts -> digests/d6-r1-1.md
- (source) D7: 17 findings, DbProviderFactories, DataSourceInformation, EF Core providers, Pomelo ServerVersion, Roslyn MessageID, keyed DI, jOOQ SQLDialect -> digests/d7-r1-1.md
- (source) D0 r2 lead gap fill: SAP SQL Anywhere 17.0.01 SQL Reference PDF decrypted/extracted (SELECT productions), ANTLR 2 metalang doc (syntactic predicates via exceptions) -> digests/d0-lead-r2-gapfill.md
- (event) Round 2 limited to lead gap fills (SA17 PDF, ANTLR2 predicates); remaining gaps (SA17 prose, MySQL select.html, Google v Oracle text, ISO 9075 price) reported as open questions - novelty exhaustion for load-bearing claims
- (claim) ref=[1] status=verified class=size pub=2026-12 — PostgreSQL 18 gram.y 19,728 lines, ~733 nonterminals, ~3,434 productions, %expect 0; ~1,863 productions (54%) CRUD-reachable (lead measurement; D1 confirms Bison LALR(1) %expect 0)
- (claim) ref=[3] status=verified class=technology pub=2026-12 — PostgreSQL parser.c token filter reduces lookahead to keep the grammar LALR(1)
- (claim) ref=[5] status=verified class=size pub=2026-12 — MySQL 8.4 sql_yacc.yy 18,364 lines, %expect 59, hand-written lexer sql_lex.cc; ~1,364 CRUD-reachable productions
- (claim) ref=[6] status=verified class=technology pub=2026-12 — MariaDB 11.8 sql_yacc.yy generates two parsers yy_mariadb.yy and yy_oracle.yy at build time (lead + D1 independently read CMake)
- (claim) ref=[7] status=verified class=size pub=2026-12 — Firebird v3.0.14 parse.y 7,794 lines (~882 CRUD-reachable productions), 4.0.7 9,071, 5.0.4 9,233; IPL header on parse.y, IDPL on Parser.cpp and src/common/keywords.cpp (lead + D6)
- (claim) ref=[9] status=verified class=technology pub=2026-11 — ScriptDom keeps one full ANTLR 2.7.5 grammar per SQL Server version (TSql80..TSql180, FabricDW), TSql160.g 34,408 lines, shared Ast.xml and base-class chain; MIT (lead + D1)
- (claim) ref=[102] status=unverified class=technology pub=2007-01 — ANTLR 2 implements syntactic predicates with exceptions; consistent with ScriptDom ~11 internal exceptions per parse (causal link is inference)
- (claim) ref=[16] status=verified class=rationale pub=2016-02 — Go 1.6 replaced yacc parser with hand-written; GCC 3.4/4.1 and Clang likewise hand-written RD (refs 17, 18)
- (claim) ref=[14] status=verified class=rationale pub=2020-03 — CPython 3.9 moved from LL(1) to generated PEG (pegen) because of LL(1) limitations
- (claim) ref=[98] status=verified class=pattern pub=2026-12 — Roslyn gates C# features by per-feature RequiredVersion in one parser
- (claim) ref=[97] status=verified class=pattern pub=2026-12 — Pomelo models server version as family + Version with Supports capability booleans (CTE >= 8.0.1)
- (claim) ref=[31] status=verified class=license pub=2026-12 — grammars-v4 Oracle MySQL grammar is BSD-3, gates alternatives by serverVersion predicates, targets 8.0.200 (D2b + D6)
- (claim) ref=[21] status=verified class=landscape pub=2026-12 — sqlparser-rs (and sqlglot, Calcite Babel, SqlParserCS) are lenient and accept SQL the engine rejects; not admission gates
- (claim) ref=[26] status=unverified class=landscape pub=2026-08 — DuckDB 2.0 replaced Bison with PEG because LALR additions caused conflicts; 19 nested parens 10.6 s without memoization (single publisher)
- (claim) ref=[79] status=unverified class=landscape pub=2026-12 — CockroachDB documents different operator precedence for & # | than PostgreSQL (reimplemented-grammar drift)
- (claim) ref=[81] status=verified class=license pub=2000-01 — IPL 1.0 s1.9(B): any new file containing any part of the Original Code is a Modification; MPL 1.1-derived (D6 read text; D1/D0 headers)
- (claim) ref=[82] status=unverified class=license pub=2000-01 — IDPL 1.0 file-level copyleft; series-of-files clause not confirmed
- (claim) ref=[83] status=verified class=license pub=2005-02 — Firebird Language Reference is under the Public Documentation License (MPL-like for docs)
- (claim) ref=[84] status=unverified class=legal pub=2012-05 — SAS v WPL (C-406/10): functionality and programming language not protected expression (secondary sources only)
- (claim) ref=[86] status=verified class=license pub=2026-12 — MySQL and MariaDB sql_yacc.yy are GPLv2 (refs 86, 87)
- (claim) ref=[30] status=verified class=landscape pub=2026-12 — grammars-v4 has no Firebird and no SQL Anywhere grammar; MariaDB grammar only 10.0/10.2
- (claim) ref=[57] status=unverified class=source pub=2026-12 — SQL Anywhere 17.0.01 SELECT productions: FIRST|TOP ... START AT, LIMIT ... OFFSET, recursive views (lead PDF extraction, keywords partly lost)
- (claim) ref=[73] status=verified class=oracle pub=2026-12 — PostgreSQL protocol Parse rejects more than one statement: statement-boundary oracle
- (claim) ref=[74] status=verified class=oracle pub=2026-10 — SQL Server SET PARSEONLY checks syntax without compiling or executing; NOEXEC compiles with deferred name resolution (ref 75)
- (claim) ref=[49] status=verified class=performance pub=2026-12 — Microsoft: throwing can be orders of magnitude slower; use Try-pattern for common failures
- (claim) ref=[38] status=unverified class=version pub=2026-10 — pgsqlparser 2.1.0 bundles libpg_query 18.1 native libs; Npgquery README lists versions to 17 (conflicts with project probe)
- (event) Citation semantic spot-check (digests/verify-citations-r1.md): 14 of 15 load-bearing citations supported; DuckDB [26] partly supported - input was 19 unmatched opening parentheses in the v1.5 experimental PEG parser before memoization, not nested parentheses; report text corrected
- (event) doc_standards structure lens applied in part: added Terms used, section 8 orientation, csharp block for extension points, overdue [38] re-check moved into executive caveat; section order kept per synthesis.md (contrary evidence and recommendations after insights)
- (claim) ref=[26] status=unverified class=landscape pub=2026-08 — DuckDB 2.0 PEG default; v1.5 experimental PEG parser took 10.6 s on 19 unmatched opening parentheses before packrat memoization (0.001 s after); single publisher, wording corrected
- (event) Prose lens applied (34 wording fixes: Oracle/oracle ambiguity, freeze point after Firebird, SQUIRREL contradiction, own/our own, IR closure wording, analyzed=executed wording). Report complete; no briefing (headless, output_format auto); no external handoffs configured
