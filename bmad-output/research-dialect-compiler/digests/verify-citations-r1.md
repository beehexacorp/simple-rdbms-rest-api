# Citation verification r1

Verified 2026-12-14 by fetching each cited source (curl / raw text). Verdicts rest only on the text fetched today.

| # | Verdict | Quoted evidence (short) | Note |
|---|---|---|---|
| 1 | supported | line 211: `%expect 0`; file length 19,728 lines | "About 19,700" matches. |
| 2 | supported | `COMMENT "Building yy_mariadb.yy and yy_oracle.yy from sql_yacc.yy"`; `BISON_TARGET(gen_mariadb_cc_hh ...)`, `BISON_TARGET(gen_oracle_cc_hh ...)` | Two Bison targets are generated from the derived .yy files. |
| 3 | supported | `<AntlrSourceUrl ...>https://www.antlr2.org/download/antlr-2.7.5.jar</AntlrSourceUrl>` (.exe on Windows) | The download goes into the intermediate output path. |
| 4 | supported | "accepts queries that specific databases would reject, even when using that Database's specific `Dialect`" | Read from main/README.md. |
| 5 | supported | "The parser is intentionally lenient, so it can accept queries that a real engine would reject. SQLGlot is a transpiler, not a validator." | Read from main/README.md. |
| 6 | partly | "make the PEG parser the default for DuckDB 2.0"; "With the experimental PEG parser shipped in v1.5 ... 19 opening parentheses: 10.640 seconds"; "packrat parsing, a memoization technique" | The default-parser claim and the timing are confirmed. The input was a malformed query with *unmatched opening* parentheses (`SELECT ((((...;`), not "nested" parentheses. The timing was measured on the experimental v1.5 PEG parser before packrat memoization was added. |
| 7 | supported | "1.9. ''Modifications'' ... B. Any new file that contains any part of the Original Code or previous Modifications." | The quote is item B of §1.9 for code released as a series of files. |
| 8 | supported | "The contents of this Documentation are subject to the Public Documentation License Version 1.0" | Appendix H: License notice. |
| 9 | supported | "the parser is now hand-written instead of generated from yacc" | Compiler Toolchain section. |
| 10 | supported | `case MessageID.IDS_FeatureRecords: // semantic check` ... `return LanguageVersion.CSharp9;` | This is in the RequiredVersion switch of MessageID.cs (main). |
| 11 | supported | `public override bool CommonTableExpressions => ServerVersion.Version >= new Version(8, 0, 1);` | |
| 12 | supported | "The query string contained in a Parse message cannot include more than one SQL statement; else a syntax error is reported." | Note under the extended query protocol section. |
| 13 | supported | "Examines the syntax of each Transact-SQL statement and returns any error messages without compiling or executing the statement." | |
| 14 | supported | "In PostgreSQL, the operators \| (bitwise OR), # (bitwise XOR), and & (bitwise AND) all have the same precedence. In CockroachDB, the precedence from highest to lowest is: & , # , \|" | This is in the "Features that differ from PostgreSQL" section of the v26.3 docs. |
| 15 | supported | `This grammar is set to recognize version "8.0.200".`; `## License` / `* [BSD3](...)` | |
