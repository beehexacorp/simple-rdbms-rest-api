# Offline parser probe

Executed 2026-12-10 in temporary .NET 8 console projects on Linux x64. The projects restored pinned packages from NuGet and called their parsers on synthetic read queries in memory. The probe measured raw syntax behavior. The common binder, analysis report and CRUD profile remain design deliverables.

| Parser | Input | Observed output |
|---|---|---|
| Npgquery 1.2.0 | [Worked PostgreSQL case](frontend-algorithm.md#worked-postgresql-case) | AST version 180006. One root SelectStmt. The AST contains a CommonTableExpr and an EXISTS SubLink. ParamRef ordinals in source order were 1, 2, 2, 3, 4 at UTF-8 offsets 76, 97, 119, 251 and 276. |
| Npgquery 1.2.0 | `SELECT 'row£' AS title, $1 AS page_size` | ParamRef starts at byte 25. The .NET character index is 24. |
| Npgquery 1.2.0 | `SELECT $1; SELECT $2` and `SELECT $1 FROM` | The first produced two root statements. The second returned a parse error. |
| Npgquery 1.2.0 | `owner_id = $1 OR reviewer_id = $2 AND project_id = $3` in a WHERE clause, with and without parentheses around the disjunction | The unparenthesized form gave an OR root with an AND child. Parentheses around the two OR operands gave an AND root with an OR child. |
| ScriptDOM 180.154.0 | `SELECT TOP (@size) t.id FROM app.tasks AS t WHERE EXISTS (SELECT a.task_id FROM app.activity AS a WHERE a.task_id = t.id)` | One SelectStatement, two QuerySpecifications, one ExistsPredicate and one TopRowFilter. VariableReference for @size starts at index 12. |
| ScriptDOM 180.154.0 | `SELECT N'row£' AS title, @size AS page_size` and `SELECT @size FROM` | VariableReference starts at UTF-16 index 25, which converts to byte 26. The incomplete statement produced one error. |

Reproduce with a temporary .NET 8 console project and the exact package version above. For PostgreSQL, call `Npgquery.Parser.QuickParse(sql)` and inspect `ParseTree.RootElement` on success. Inspect `stmts`, `version` and the `ParamRef` objects recursively, sorting occurrences by location for source order. For T-SQL, construct `new TSql160Parser(initialQuotedIdentifiers: true)`. Call `Parse(new StringReader(sql), out var errors)` and visit the resulting fragment when the error collection is empty. Use `TSqlFragmentVisitor.Visit` overloads for the four node types listed and for `VariableReference`.

The Unicode probes establish the need to normalize source offsets at the adapter boundary. Syntax and physical effect coverage for each deployed product and mode, parser performance and security policy are separate qualification gates. [Npgquery API](https://www.nuget.org/packages/Npgquery/1.2.0) · [ScriptDOM API](https://github.com/microsoft/SqlScriptDOM)
