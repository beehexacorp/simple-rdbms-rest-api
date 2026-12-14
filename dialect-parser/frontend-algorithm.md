# SQL front end algorithm

Status: implementation design with a verified offline parser probe. This document specifies the internal front end for the shared [API](api-contract.md). SQL text and a pinned dialect profile are sufficient to parse and structurally analyze input. Catalog snapshots and binding evidence improve semantic coverage when supplied.

## 1. Source and lexer

Represent the input as immutable source with a dialect-specific scanner cursor. Start with UTF-8 input and half-open byte ranges. A .NET string is converted with strict UTF-8 encoding. Reject malformed input or unqualified encodings explicitly. For a backend that reports UTF-16 indices, translate source locations only at valid character boundaries. For a parser that omits end positions, retain a known start and recover an end only from verified token boundaries or node children. An unavailable span remains unavailable.

The scanner uses longest-match lexical rules with dialect-specific precedence for ties. Use deterministic scanner states for ordinary input, quoted identifiers, strings and comments. Nested block comments require a depth counter. PostgreSQL dollar-quoted strings require remembering the exact delimiter. MySQL and MariaDB executable comments need dialect/version classification and explicit content handling. A token carries kind, channel and source range. A quote, semicolon or keyword inside a literal remains part of that literal's token. Manually written scanners should use a bounded delimiter search and avoid restarting scans across already consumed input. When using the vendor parser, its scanner owns grammar decisions. Enable a separate token stream only for findings or spans the parser does not expose. When scanner boundaries disagree, mark dependent evidence unresolved and retain independently established AST facts.

## 2. Grammar parser

A complete grammar result requires consumption through EOF. A batch backend reports its exact root count when it fully parses the batch. A bounded frontend may return unsupported or partial with an ordered list of qualified roots. Two qualified roots prove the multi-statement prohibition even if the total count is unknown. An empty partial list never proves an empty batch. Distinguish a recognized syntax node outside the CRUD profile, unsupported grammar and invalid input. Record adapter coverage separately from raw parser success.

For an LR engine, generate ACTION and GOTO tables from the pinned grammar. With source token as lookahead, **shift** advances the input and pushes a state. **Reduce** pops the production's right-hand side and builds a typed node, then pushes the GOTO state for its left-hand symbol. Accept only from the start production at EOF. Preserve the vendor's conflict resolutions and precedence. Use its generated parser through the backend API when available. For a handwritten bounded grammar, use recursive descent for statement and clause productions and Pratt parsing for precedence-driven expressions. A Pratt loop consumes a prefix node and repeatedly attaches infix/postfix nodes whose binding power meets the current minimum. Multi-token operators require dedicated grammar rules. This alternative needs its own grammar and conformance proof.

Example: a WHERE expression with `a = $1 AND (b = $2 OR c = $2)` becomes an AND node with one comparison and one OR child containing two comparisons. A WHERE expression containing `EXISTS (SELECT ...)` has a subquery child linked to its own query block. Statement, expression and clause nodes have their own spans and roles. Do not use parser recovery as successful evidence. Map backend failures and unconsumed input through the public status contract. Never label an unclassified tail complete.

## 3. Scope binder and intermediate representation

Use a per-request arena with integer node and scope IDs. Each statement or query block records its lexical parent and local symbol tables. Keep dialect identity, node kind, child roles, source coordinates and typed effect facts in the intermediate representation. A CTE symbol references its definition. Traversing the reference never clones the definition.

Binding order follows the dialect. Visit CTE definitions in their permitted visibility order and declare recursive names before visiting permitted recursive references. Visit FROM sources in order, making prior sources available inside lateral inputs only when the dialect permits it. Build separate namespaces for relation aliases and output aliases, and look up output aliases only in clauses where they are visible. Create a new scope for subqueries and set-operation arms. Resolve qualified column references through allowed scope parents. For unqualified columns, use known visible source columns and stop on ambiguity or incomplete metadata. Record unresolved names with candidate information. Distinguish local references, correlation, and references resolved using a catalog snapshot. Evaluate the snapshot's version and session context separately.

Store a predicate by its owning query block or write target and its role. WHERE, JOIN ON, HAVING and dialect-specific filters are different roles. For UPDATE and DELETE, report the target's WHERE clause and join restrictions separately. An inner WHERE cannot become the outer WHERE. Preserve clause-level effects and union statement effects across contained executable nodes. Record routine calls, resolved object dependencies and direct effects independently. Unknown routines, views, triggers and other transitive effects propagate their own unknown status. Use an explicit stack for visitors and bounded graph traversal when following optional catalog dependency edges.

## 4. Predicate semantics and row bounds

Use abstract interpretation based on the powerset of SQL truth values `{T,F,U}`, with `U` meaning SQL NULL. Represent the possible outcomes as three bits. Analysis uncertainty is the set `{T,F,U}` and is distinct from SQL NULL. For each verified built-in Boolean operator, apply the dialect truth table across the Cartesian product of child truth sets and union the outputs. Transfer functions for unknown casts, operator resolution, subquery results, collations and other unsupported semantics conservatively widen the set. Restrict constant folding to identity-resolved, supported pure built-ins. Report may-error and may-effect separately. A known truth outcome does not authorize eliminating an expression or claiming a statement cannot raise an error.

```text
and(S, R) = union of SQL_AND(s, r) for s in S and r in R
or(S, R)  = union of SQL_OR(s, r)  for s in S and r in R
not(S)    = union of SQL_NOT(s)    for s in S

if predicate_presence is unknown:            predicate = unknown
else if predicate_presence is absent:        predicate = absent
else if truthSet == {T}:                     predicate = always_true
else if T is not in truthSet:                predicate = never_true
else if required_semantics are unresolved:   predicate = unknown
else:                                        predicate = may_filter
```

Examples: `unknown OR TRUE` yields `{T}`. `unknown AND NULL` yields `{F,U}` and thus cannot qualify a row. `x = x` can yield NULL for nullable x and is not folded to TRUE.

The Boolean analysis uses conservative independent sets. It may miss relationships between repeated expressions. Add relational reasoning only if the use case needs it. A WHERE that may filter cannot prove an upper row bound. A proof based on equality to a unique key requires resolved metadata and a join shape that preserves the claim. If those prerequisites are missing, report possible broad impact.

Report pagination on its actual owner. Record clause presence, expression kind, effective upper row bound and ordering evidence separately. A parameterized limit with no verified non-null value has an unknown upper bound. PostgreSQL LIMIT ALL and LIMIT NULL have no effective limit. Deterministic paging requires a proven total order, and a limit alone does not bound work done by scans, sorts or joins. Engine planning stays an optional capability with distinct evidence. [PostgreSQL logical operators](https://www.postgresql.org/docs/18/functions-logical.html) · [Cousot and Cousot, 1977](https://cs.nyu.edu/~pcousot/COUSOTpapers/POPL77.shtml) · [PostgreSQL EXPLAIN](https://www.postgresql.org/docs/18/sql-explain.html)

## 5. Parameters, coverage and cost

Inventory placeholders and inline value sites from parsed expression nodes. Keep occurrence spans and stable names or positions. For SQL-only input the result can establish where placeholders are present and which literals appear in value positions. Actual driver binding remains unknown on that input. Compare with independently supplied binding evidence when present. Attach injection-pattern evidence and profile results after the structural analysis.

Traverse the AST iteratively with an explicit stack, so deep input cannot cause a recursion-based stack overflow. The library sets no default depth, node or byte limit; it enforces only optional consumer-supplied limits and cancellation. Linear AST traversal is achievable for local visitors. The binder also pays for name resolution and catalog lookup. For a simple nearest-scope binder that walks parent frames, worst-case cost is O(references × depth), with a separate bound on nesting and names. A scoped index can reduce lookup cost if later measurements justify it. A truth-set transfer has at most nine concrete Boolean pairings per binary operator. Do not assume the same time bound for every lexer, parser, catalog pass or planner. Use input, node, depth and diagnostic limits. Concurrency relies on per-request state and immutable shared parser metadata. This design introduces no shared lock. Qualify limits that a backend can enforce during parsing. Mark an unsupported deadline explicitly when the parser cannot enforce it and no bounded process boundary is available.

## Worked PostgreSQL case

```sql
WITH selected AS (
  SELECT t.id FROM app.tasks AS t
  WHERE t.project_id = $1 AND (t.owner_id = $2 OR t.reviewer_id = $2)
)
SELECT s.id FROM selected AS s
WHERE EXISTS (
  SELECT a.task_id FROM app.activity AS a
  WHERE a.task_id = s.id AND a.kind = $3
)
ORDER BY s.id LIMIT $4
```

| Observation | Expected result from the design |
|---|---|
| Statement and scopes | One top-level SELECT. Three query blocks for the CTE body, root and EXISTS subquery. |
| Correlation | In the EXISTS filter, `a.task_id` is local to that query block and `s.id` refers to the outer CTE alias. |
| Predicate ownership | The CTE owns `AND(eq, OR(eq, eq))`. The root owns `EXISTS`. The EXISTS block owns `AND(eq, eq)`. |
| Sources and effects | Named sources `app.tasks` and `app.activity`, each with a direct read reference. The outer source is the CTE symbol. Physical object identity and transitive database effects require further evidence. |
| Parameters | Five occurrences, four distinct ordinals. Ordinal 4 belongs to the root limit. Binding has unknown status when supplied only SQL. |
| Pagination | Root `ORDER BY s.id` and parameterized LIMIT. Total ordering and scan cost remain unknown without additional evidence. |
