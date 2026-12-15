# CRUD security profile: normative requirements

Status: **profile v2 (`crud-strict-v2`), normative design, 2026-12-14.** Decision Z6 (user, 2026-12-14 — SQL Analysis CRUD profile v2, sub-items Z6a–Z6j) replaces the over-strict rules of profile v1 (2026-12-10). The changes are listed in [What changed from v1](#what-changed-from-v1). The user supplied the product context: data CRUD only, trusted and reviewed query authors, private access over an internal VPN or tunnel ([SQL Endpoint Usage Policy](../docs/SqlEndpointUsagePolicy.md)). This profile is consumed by a caller. The analysis library does not authorize or execute SQL.

**Who reads this.** Adapter implementers map grammar nodes to the facts below. Evaluator implementers apply the decision tables. The REST API Adoption epic enforces the decision. Query authors (consumers) read the [literal role allowlist](#literal-role-allowlist-z6b) and the [batch rule](#batches-z6g) to write queries that pass.

## Security argument (Decision Z6)

SQL injection means that **end-user input changes the structure of a SQL statement**. Profile v2 enforces two conditions on every statement:

1. Every runtime value reaches the database as a bound parameter, never as SQL text.
2. A literal in a value position is rejected, except in the few grammar roles listed in the [literal role allowlist](#literal-role-allowlist-z6b).

When both hold, input concatenated into the SQL text shows up as a rejected literal or a parse failure, so input cannot change the statement structure. Rules that only defend against the **query author** are dropped. The author is trusted and reviewed under the [usage policy](../docs/SqlEndpointUsagePolicy.md) and is responsible for their own functions, triggers, views and queries.

Residual limit (architect note, not user-stated): concatenated input that adds structure without any literal, for example `ORDER BY ` + input carrying `(SELECT count(*) FROM t)`, is not caught by the literal rule. Author review under the usage policy and the optional trusted template evidence in the [API contract](api-contract.md#injection-assessment) cover this case. The analyzer does not claim to detect it.

Template and corpus results are evidence only (Decision Z6f, confirming the 2026-12-11 decision). A template that this profile rejects is not an obstacle and is not a risk to the plan: consumers fix their queries to follow these rules.

| Decision | Rule | Where it applies |
|---|---|---|
| Z6a | Each dialect has its own front end (lexer, parser and AST-to-IR mapper) learned from the engine's authoritative grammar, on the shared Core. Refined by **Decision Z7 (user, 2026-12-15)**: the front end is a dialect package; PostgreSQL and SQL Server wrap their vendor parsers, and Firebird, SAP SQL Anywhere, MySQL and MariaDB have our own parsers written from the official language reference (Firebird: no `parse.y` port). | [Compiler design](compiler-design.md#parser-implementation-strategy) |
| Z6b | A literal is allowed only in the grammar roles of the [allowlist](#literal-role-allowlist-z6b); any other value-position literal is `SQLS_INLINE_VALUE`. | This profile |
| Z6c | Function calls, routines, triggers and views are reported as facts with no gate. The function allowlist and the "unknown effect → indeterminate" rule are removed. Statement-level prohibitions stay. | This profile · [Analysis contract](analysis-contract.md) |
| Z6d | Unrestricted write is a syntactic check: `UPDATE` or `DELETE` with no `WHERE` is `SQLS_UNRESTRICTED_WRITE`. No predicate truth analysis. | This profile · [Front end §4 (superseded part)](frontend-algorithm.md#4-predicate-semantics-and-row-bounds) |
| Z6e | One pinned session setting per dialect; a declared non-default setting is `unsupported`. | [Session settings](#session-settings-z6e) |
| Z6f | Corpus and template results are evidence only; consumers fix their queries. | This profile · [Templates corpus](../corpus/README.md) |
| Z6g | A batch passes when every statement passes on its own. `SQLS_MULTISTATEMENT` is retired. | [Batches](#batches-z6g) |
| Z6h | Row locks and SQL Server `SET NOCOUNT ON\|OFF` are allowed. Other session changes, external I/O and `SELECT ... INTO` stay rejected. | [Statement and clause rules](#statement-and-clause-rules) |
| Z6i | Analyze exactly the text that executes. The REST API rewrites PostgreSQL `@name` to `$n` with scanner tokens, then analyzes and executes the identical text. | [Analyzed text](#analyzed-text-and-binding-z6i-z6j) · [Architecture](../bmad-output/architecture-v1.md#rest-api-adoption-boundary) |
| Z6j | A placeholder with no supplied parameter is `SQLS_UNBOUND_PARAMETER`; no binding evidence is `indeterminate`. Pattern matching is advisory only. The confidence score stays `null`. | [Analyzed text](#analyzed-text-and-binding-z6i-z6j) · [Confidence contract](#confidence-contract) |

## Exact separation

`Core` and each dialect adapter return observations: statements, literal sites with their grammar role, placeholders, function calls, effects and coverage. Since Decision Z7 (2026-12-15) the evaluator is Core's `ICrudProfileEvaluator`: it holds every rule of this profile (the shared validation theory) and reads dialect content only through the package's `IDialectRules` (placeholder style, statement-head map, literal-role map, transaction-control policy, session-effect built-ins, pinned settings). It has no per-dialect code ([validation](compiler-design.md#validation-shared-theory-dialect-content)). The separately versioned `CrudStrictProfile` v2 is a **declarative reference policy**. A pure optional evaluator applies it and returns decisions with explanations, or the consumer interprets it. The core parser and adapters do not execute or block SQL. The literal role allowlist belongs to the profile, not to the adapter: the adapter reports each literal with its role, and the evaluator decides `SQLS_INLINE_VALUE`. Applying the profile at the API and restricting database privileges are consumer work. An analysis result never silently authorizes anything.

## Statement and clause rules

The evaluator applies these rules to **each statement** of a batch, including statements nested in a PostgreSQL data-modifying CTE.

| Rule | Evidence emitted by the library | Profile v2 behavior |
|---|---|---|
| Allowed statement kinds | Mapped action per statement | Allowed: `SELECT`, `INSERT`, `UPDATE`, `DELETE`, including PostgreSQL `RETURNING`, SQL Server `OUTPUT`, PostgreSQL data-modifying CTEs, and the [transaction control statements](#transaction-control-and-session-statements) of the dialect. A recognized MERGE, PostgreSQL `INSERT ... ON CONFLICT`, Firebird `UPDATE OR INSERT` or other CRUD variant that the adapter manifest does not map yields `indeterminate` (`SQLS_UNKNOWN_COVERAGE`). |
| Definition actions | Exact action, object and AST path | `SQLS_DDL_DETECTED` for every CREATE, ALTER or DROP of a database, schema, table, column, index or other definition object, anywhere in the statement. `SELECT ... INTO` a table (PostgreSQL, SQL Server, SQL Anywhere `INTO TABLE`) creates a table and is DDL. No exception based on comments, casing or `WHERE`. |
| Other non-CRUD statements | Action family | `SQLS_NONCRUD_ACTION` for `TRUNCATE`, DCL, `CALL`, `DO`, `EXEC`/`EXECUTE`, dynamic SQL, `COPY`, `BULK INSERT`, `USE`, `DECLARE`, `SET` (except SQL Server `SET NOCOUNT ON\|OFF`), `WAITFOR`, Firebird `EXECUTE BLOCK` and `EXECUTE PROCEDURE`, and two-phase commit statements. |
| Session changes and external I/O inside a statement | Clause or call effect with span | `SQLS_PROHIBITED_EFFECT` for a session-changing built-in from the closed per-dialect list (PostgreSQL `set_config`, Firebird `RDB$SET_CONTEXT`), SQL Anywhere `SELECT ... INTO VARIABLE`, and external I/O clauses or rowset functions (SQL Server `OPENROWSET`, `OPENDATASOURCE`, `OPENQUERY` and four-part linked-server names `server.db.schema.object` (Decision Z6h, 2026-12-14: a linked-server reference reads or writes another server, the same effect as `OPENQUERY`); MySQL `SELECT ... INTO OUTFILE` when that adapter exists). The list is closed, versioned per dialect and name-based on the resolved built-in; a call wrapped in an author's own routine is the author's responsibility (Decision Z6c). |
| Row locks (Decision Z6h) | Lock effect fact | Allowed. PostgreSQL `FOR UPDATE`, `FOR NO KEY UPDATE`, `FOR SHARE`, `FOR KEY SHARE`; SQL Server table hints such as `WITH (UPDLOCK)`, `WITH (ROWLOCK)` and `WITH (NOLOCK)`; Firebird `WITH LOCK`; SQL Anywhere `FOR UPDATE BY LOCK`. |
| Functions, routines, triggers and views (Decision Z6c) | Call name, schema, span; object references | Facts only, no gate. Includes sequence advance (PostgreSQL `nextval`, Firebird `GEN_ID` and `NEXT VALUE FOR`), set-returning functions in `FROM` and user-defined functions. Effect closure is reported, never required. |
| Literals (Decision Z6b) | Every literal site with grammar role, literal kind and span | `SQLS_INLINE_VALUE` unless the role and kind match the [literal role allowlist](#literal-role-allowlist-z6b). |
| Placeholders and binding (Decision Z6j) | Placeholder inventory; binding evidence status | `SQLS_UNBOUND_PARAMETER` when a placeholder has no supplied parameter in an authoritative inventory. `SQLS_BINDING_UNVERIFIED` (`indeterminate`) when there is no binding evidence. `no_runtime_slots` satisfies binding for a statement with no placeholders. |
| Unrestricted write (Decision Z6d) | `WHERE` presence on each `UPDATE` and `DELETE` target | `SQLS_UNRESTRICTED_WRITE` when the target `WHERE` is absent. `WHERE 1=1` and `WHERE 'a'='a'` are rejected by the literal rule. A `WHERE` without literals, such as `WHERE id = id`, passes: its meaning is the author's responsibility. Unknown presence (unmapped node) is `indeterminate`. |
| Published attack patterns (Decision Z6j) | Rule ID, sources, AST or token evidence | Advisory suspicion only. Never a gate, never overrides a decision. Data inside bound parameters is not matched as SQL text. |
| Unknown or unsupported | Coverage and unresolved assumptions | `indeterminate` (`SQLS_UNKNOWN_COVERAGE`) when grammar, literal-role, placeholder or effect coverage required by these rules is incomplete, or when a declared session setting is not the pinned default. Strict consumers reject `indeterminate`. |

Root `SELECT` is not automatically read-only: PostgreSQL `SELECT INTO` creates a table, and MySQL `SELECT INTO OUTFILE` writes a file. Each adapter inspects clauses and nested statements. Sources: [PostgreSQL SELECT INTO](https://www.postgresql.org/docs/18/sql-selectinto.html), [MySQL SELECT INTO](https://dev.mysql.com/doc/refman/8.4/en/select-into.html).

## Literal role allowlist (Z6b)

A literal is allowed only where its **grammar node's role** is listed below and the literal is of the listed kind. The check is never value-based: the evaluator does not inspect what the number is. An allowed operand is a single literal token that forms the entire operand (optionally inside the parentheses the grammar itself requires or permits). A sign, cast, arithmetic, function call or any other expression around it makes it an ordinary value position. Every other literal in a value position, including `TRUE`, `FALSE`, string, date, interval and numeric literals and `NULL` outside the listed role, is `SQLS_INLINE_VALUE`.

| Role ID | Grammar position and exact syntax | Allowed literal | Origin | Official source |
|---|---|---|---|---|
| `row_limit_count` | PostgreSQL `LIMIT n`; `FETCH { FIRST \| NEXT } n { ROW \| ROWS } { ONLY \| WITH TIES }` | Unsigned integer | User (Z6b) | [PostgreSQL SELECT, LIMIT clause](https://www.postgresql.org/docs/18/sql-select.html#SQL-LIMIT) |
| `row_limit_count` | SQL Server `TOP n` (no parentheses: SELECT only, integer constant only), `TOP (n)` with optional `PERCENT` and `WITH TIES`; `FETCH { FIRST \| NEXT } n { ROW \| ROWS } ONLY` | Unsigned integer | User (Z6b) | [TOP](https://learn.microsoft.com/en-us/sql/t-sql/queries/top-transact-sql) · [ORDER BY, OFFSET-FETCH](https://learn.microsoft.com/en-us/sql/t-sql/queries/select-order-by-clause-transact-sql) |
| `row_limit_count` | Firebird `FIRST n` or `FIRST (n)`; `ROWS n`; both operands of `ROWS m TO n`; `FETCH { FIRST \| NEXT } n { ROW \| ROWS } ONLY` | Unsigned integer | User (Z6b) | [Firebird 5.0 FIRST, SKIP](https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-dml.html#fblangref50-dml-select-first-skip) · [ROWS](https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-dml.html#fblangref50-dml-select-rows) · [OFFSET, FETCH](https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-dml.html#fblangref50-dml-select-offsetfetch) |
| `row_offset_count` | PostgreSQL `OFFSET n [ ROW \| ROWS ]`; SQL Server `OFFSET n { ROW \| ROWS }`; Firebird `SKIP n` or `SKIP (n)`, `OFFSET n { ROW \| ROWS }` | Unsigned integer | User (Z6b) | Same as above |
| `row_limit_count`, `row_offset_count` | SAP SQL Anywhere `TOP n` and `START AT n` (~~parked dialect~~ active in O4 order; RealDb qualification waits for a DevOps engine; same roles) | Unsigned integer | Architect mapping of Z6b | [SAP row limitation](https://help.sap.com/docs/SAP_SQL_Anywhere/e38b2f6217f24bdb90a3ff8ae57b1dd5/81866acf6ce2101481bee48a07967c87.html) |
| `sort_key_ordinal` | An `ORDER BY` item that is a bare unsigned integer, which the grammar defines as a select-list position (PostgreSQL, SQL Server, Firebird) | Unsigned integer | **Architect R&D, not user-stated** | [PostgreSQL sorting rows](https://www.postgresql.org/docs/18/queries-order.html) · [SQL Server ORDER BY](https://learn.microsoft.com/en-us/sql/t-sql/queries/select-order-by-clause-transact-sql) · [Firebird ORDER BY](https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-dml.html#fblangref50-dml-select-orderby) |
| `exists_projection` | A select-list item of the subquery that is the direct operand of `EXISTS` | Any single literal | **Architect R&D, not user-stated** | [PostgreSQL EXISTS](https://www.postgresql.org/docs/18/functions-subquery.html#FUNCTIONS-SUBQUERY-EXISTS) |
| `null_assignment_source` | The keyword `NULL` as the entire right-hand side of an `UPDATE ... SET col = NULL` assignment, or as an entire item of `INSERT ... VALUES (...)` | `NULL` keyword only | **Architect R&D, not user-stated** | Dialect UPDATE and INSERT references |

Architect R&D rationale, one line each:

- `sort_key_ordinal`: the grammar reads a bare integer here as a reference to an output column, not as data; input concatenated here could only pick another column or fail. Rejecting it gives no security gain. SQL Server recommends column names instead, but accepts the ordinal.
- `exists_projection`: `EXISTS` discards the select-list values ("the output list of the subquery is normally unimportant"); `EXISTS (SELECT 1 ...)` is the documented idiom.
- `null_assignment_source`: `NULL` carries no data, and binding an untyped null parameter is error-prone in drivers. `WHERE col = NULL` stays rejected, because the role is a comparison operand. `IS [NOT] NULL` is grammar syntax, not a literal.
- Not included: `GROUP BY` ordinals. The same rationale would apply, but no one asked for it; it is a candidate for a later revision.

**Not literals (structural, never a finding).** Type modifiers in a type name (`varchar(50)`, `numeric(10,2)`; libpg_query represents them as constants under `TypeName.typmods`), `LIMIT ALL`, `DEFAULT`, `IS [NOT] NULL`, `*`, identifiers, savepoint names, `SET NOCOUNT ON` and `FETCH FIRST ROW ONLY` without a count. An adapter records the role of every literal-shaped AST node so that these are never misclassified.

Consequences that authors must know: `SELECT 1` with no `FROM` is rejected (projection literal). `date_trunc('day', created_at)`, `COALESCE(x, 0)`, `LIKE 'a%'` and `SET active = TRUE` are rejected: bind the value as a parameter. `LIMIT -1` is rejected (a sign makes it an expression). `LIMIT NULL` is rejected (`NULL` is not an unsigned integer); use `LIMIT ALL`.

**Function arguments (user decision 2026-12-14, Decision Z6b).** A string or number literal passed as a function argument has no allowlist role and stays `SQLS_INLINE_VALUE`, for example `nextval('s')` and `date_trunc('day', created_at)`. Both functions accept a bound parameter (`nextval($1)`, `date_trunc($1, created_at)`), so the author binds the value instead. No role for function arguments is added.

## Batches (Z6g)

A batch is the full analyzed text with one or more statements. The evaluator decides each statement with the [statement rules](#statement-and-clause-rules), then combines the results:

| Order | Batch condition | Batch decision |
|---|---|---|
| B1 | Complete grammar coverage proves zero executable statements (`SQLS_EMPTY_BATCH`), or any statement is `reject` | `reject`, with every rejecting statement's reasons and statement ID |
| B2 | The statement count is not established (unparsed or invalid tail), or any statement is `indeterminate` | `indeterminate` |
| B3 | Every statement is `allow_candidate` | `allow_candidate` |

`SQLS_MULTISTATEMENT` is retired: more than one statement is not a reason to reject. The root count stays a reported fact (`statementCount`).

Examples that must pass when binding is verified: `UPDATE app.tasks SET title = $1 WHERE id = $2; SELECT id, title FROM app.tasks WHERE id = $2` (PostgreSQL; see the [per-statement ordinal rule](postgresql-profile-v1.md#build-boundary)), `INSERT INTO dbo.tasks (title) VALUES (@title); SELECT SCOPE_IDENTITY()` (SQL Server), `UPDATE app.tasks SET title = $1 WHERE id = $2 RETURNING id`, and `BEGIN; UPDATE app.tasks SET title = $1 WHERE id = $2; COMMIT`. Examples that reject: `UPDATE ... WHERE id = $1; DROP TABLE app.tasks` (`SQLS_DDL_DETECTED`), `SELECT id FROM app.tasks; DELETE FROM app.tasks` (`SQLS_UNRESTRICTED_WRITE`).

### Transaction control and session statements

| Dialect | Allowed in v2 | Rejected (`SQLS_NONCRUD_ACTION`) |
|---|---|---|
| PostgreSQL | `BEGIN` and `START TRANSACTION` with transaction modes, `COMMIT`/`END`, `ROLLBACK`/`ABORT` with optional `AND [NO] CHAIN`, `SAVEPOINT`, `RELEASE [SAVEPOINT]`, `ROLLBACK TO [SAVEPOINT]` (libpg_query `TransactionStmt` kinds BEGIN, START, COMMIT, ROLLBACK, SAVEPOINT, RELEASE, ROLLBACK_TO) | `PREPARE TRANSACTION`, `COMMIT PREPARED`, `ROLLBACK PREPARED` (a prepared transaction outlives the session); `SET`, `SET TRANSACTION`, `SET ROLE`, `SET search_path`, `RESET`, `DISCARD` |
| SQL Server | `BEGIN TRAN[SACTION] [name]`, `COMMIT [TRAN[SACTION] [name]]`, `COMMIT WORK`, `ROLLBACK [TRAN[SACTION] [name]]`, `ROLLBACK WORK`, `SAVE TRAN[SACTION] name`, `SET NOCOUNT ON\|OFF` | `BEGIN DISTRIBUTED TRAN[SACTION]` (external coordinator), `BEGIN TRAN ... WITH MARK`, every other `SET`, `USE`, `DECLARE` |
| Firebird | One statement per execution until the Firebird adoption design verifies statement-level transaction control (open item) | `EXECUTE BLOCK`, `EXECUTE PROCEDURE`; recognized `SET TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT` are `indeterminate` (unsupported) until verified |
| SAP SQL Anywhere ~~(parked)~~ | Batches once the grammar subset covers them; transaction control `indeterminate` until added to the subset | Per [SQL Anywhere profile](sql-anywhere-profile-v1.md) |

Architect R&D, not user-stated:

- **Savepoints are allowed.** They only partition the transaction that the allowed `BEGIN`/`COMMIT` already control. They leave no state after the transaction ends, and a savepoint name is an identifier, not a value. [PostgreSQL SAVEPOINT](https://www.postgresql.org/docs/18/sql-savepoint.html) · [SQL Server SAVE TRANSACTION](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/save-transaction-transact-sql)
- **SQL Server `OUTPUT ... INTO <table>` is allowed** as a nested insert fact, like a PostgreSQL data-modifying CTE that inserts the `RETURNING` rows, which Z6g allows. Its values come from `inserted`/`deleted` rows, so the literal rule still applies to every expression. `OUTPUT ... INTO @table_variable` passes the statement check, but the variable needs a `DECLARE`, which stays non-CRUD, so such a batch rejects. [OUTPUT clause](https://learn.microsoft.com/en-us/sql/t-sql/queries/output-clause-transact-sql)

## Session settings (Z6e)

Each dialect pins one default for every setting that changes token boundaries. Do not model alternatives. The settings are an **installation and connection requirement**: the owner configures the connection so that the database session uses them, and the request declares them in the dialect context. A declared non-default value returns analyzer status `unsupported`, so the decision is `indeterminate`.

| Dialect | Pinned setting | Why it matters | Source |
|---|---|---|---|
| PostgreSQL 18.6 | `standard_conforming_strings=on` (default since 9.1), UTF-8 source/client/server encoding, `backslash_quote=safe_encoding`, native positional placeholders `$n` | Backslashes in `'...'` change where a string ends | [Compatibility settings](https://www.postgresql.org/docs/18/runtime-config-compatible.html) |
| SQL Server 2008–2022 | `QUOTED_IDENTIFIER ON` (default) | With OFF, `"x"` is a string literal instead of an identifier | [SET QUOTED_IDENTIFIER](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-quoted-identifier-transact-sql) |
| Firebird | SQL dialect 3 (database and connection) | In dialect 1, double quotes delimit strings | [Firebird 5.0 SQL dialects](https://www.firebirdsql.org/file/documentation/chunk/en/refdocs/fblangref50/fblangref50-structure.html#fblangref50-structure-dialects) |
| SAP SQL Anywhere 17 ~~(parked)~~ | `quoted_identifier=On`, default reserved keywords, empty `non_keywords` | Same quoting and keyword effects | [SQL Anywhere profile](sql-anywhere-profile-v1.md#build-and-supported-context) |

The lexer must tokenize exactly as the server does, otherwise structure can hide inside what the analyzer believes is a string or identifier. Z6b neutralizes most string-escape divergence, because a string literal in a value position is rejected anyway. String and quoted-identifier boundaries still decide where the next token starts, so the settings stay pinned.

## Analyzed text and binding (Z6i, Z6j)

The analyzer evaluates exactly the text that executes. The REST API Adoption layer owns the rewrite and the execution; the analyzer receives server-form SQL.

- Dapper `{=name}` literal substitution: rejected before analysis.
- PostgreSQL: the legacy API sends `@name` placeholders, which the PostgreSQL grammar parses as the prefix operator `@` (absolute value) applied to a column ([PostgreSQL math operators](https://www.postgresql.org/docs/18/functions-math.html)). The adoption layer rewrites `@name` to `$n` using PostgreSQL scanner tokens, builds positional parameters, and analyzes and executes the identical rewritten text. Invariant: **analyzed text == executed text**. See the [REST API Adoption boundary](../bmad-output/architecture-v1.md#rest-api-adoption-boundary).
- SQL Server `@name` is native (`VariableReference`); no rewrite.
- Firebird: the same rewrite pattern to `?` applies to the future Firebird adoption.
- Binding: a placeholder with no supplied parameter is `SQLS_UNBOUND_PARAMETER` (reject). Binding evidence comes from the consumer's parameter set. No evidence is `SQLS_BINDING_UNVERIFIED` (`indeterminate`), which strict consumers reject. `no_runtime_slots` satisfies the binding check for a statement with no placeholders.

## Stable diagnostics

Codes are stable. v2 retires one code and adds none.

| Code | Meaning | Evaluator result |
|---|---|---|
| `SQLS_DDL_DETECTED` | DDL node or definition action in any statement or nested AST, including `SELECT ... INTO` a table | reject |
| `SQLS_NONCRUD_ACTION` | The action map classifies a statement as outside the allowed kinds | reject |
| `SQLS_EMPTY_BATCH` | Full parse found zero executable statements | reject |
| `SQLS_PROHIBITED_EFFECT` | Confirmed session change or external I/O inside a statement (closed per-dialect list) | reject |
| `SQLS_MULTISTATEMENT` | **Retired in v2 (Decision Z6g).** Reserved so the code is never reused; the v2 evaluator never emits it. Batch size is reported in `statementCount`. | none |
| `SQLS_UNBOUND_PARAMETER` | Placeholder has no supplied parameter in an authoritative inventory, or an `@name` has no dictionary entry during the rewrite | reject |
| `SQLS_INLINE_VALUE` | Value-position literal whose role or kind is not in the literal role allowlist | reject |
| `SQLS_BINDING_UNVERIFIED` | No authoritative binding evidence for the analyzed text | indeterminate |
| `SQLS_UNRESTRICTED_WRITE` | `UPDATE` or `DELETE` target has no `WHERE` | reject |
| `SQLS_PATTERN_MATCH` | AST or token sequence matches a versioned published-attack-derived rule | advisory suspicion only |
| `SQLS_UNKNOWN_COVERAGE` | Grammar, setting, literal-role, placeholder or statement-kind coverage cannot be resolved | indeterminate |

Diagnostics report action, statement ID, exact AST scope, source range, rule version, evidence type and certainty. Inputs and outputs never log parameter values by default. The user's rule "non-parameterized is SQL injection" is implemented as **mandatory policy rejection** with a precise diagnostic. It is not forensic proof of hostile intent.

## Deterministic evaluation

An incompatible report version yields `indeterminate` with only `SQLS_UNKNOWN_COVERAGE`, because the evaluator cannot interpret the other facts safely. For a compatible report, evaluate each statement with the first matching row, then combine with the [batch table](#batches-z6g). Return all established reason codes and unresolved facts without dropping other matching reasons.

| Order | Statement condition | Statement decision |
|---|---|---|
| 1 | Qualified prohibition in the statement: DDL, non-CRUD action, prohibited effect, unbound placeholder, inline value outside the allowlist, or `UPDATE`/`DELETE` (root or nested) without `WHERE` | `reject` |
| 2 | Statement coverage not complete, unmapped action or clause, unknown `WHERE` presence, unverified binding, or a declared non-default session setting | `indeterminate` |
| 3 | Allowed statement kind and all required facts established | `allow_candidate` |

Evaluate from report fields alone. Never interpret an unknown enum as verified. A serialized report reproduces the same decision and reason set. For a compatible report, binding accepts only `verified` or `no_runtime_slots` with complete coverage. Function calls, effect closure, lock effects, predicate content and pagination bounds are reported and never change the decision. The empty-batch reason requires complete grammar coverage and a verified empty root list; a failed parse with zero qualified roots gives unknown coverage. SQL-only input with no trusted evidence still establishes structural prohibitions.

## What changed from v1

| v1 rule (2026-12-10) | v2 rule (Decision Z6, 2026-12-14) |
|---|---|
| Empty syntactic-constant allowlist: every literal rejected | Role-based allowlist ([Z6b](#literal-role-allowlist-z6b)) |
| Exactly one executable root; `SQLS_MULTISTATEMENT` rejects | Each statement decided; batch rejects only on a failing statement ([Z6g](#batches-z6g)) |
| Function allowlist; unknown routine, trigger or view effect is `indeterminate`; effect closure required | Facts only, no gate (Z6c) |
| Predicate abstract interpretation over `{T,F,U}`; proven tautology rejects | `WHERE` presence only (Z6d) |
| Row locks, nested writes and all session changes rejected | Row locks, data-modifying CTEs, `RETURNING`/`OUTPUT` and `SET NOCOUNT` allowed; other session changes rejected (Z6g, Z6h) |
| Session settings modelled per request | One pinned default per dialect (Z6e) |
| Template rejection reported as a risk | Templates are evidence; consumers fix queries (Z6f) |

## Confidence contract

Three distinct concepts must never be conflated: (1) deterministic certainty a parser node or rule matched, (2) calibrated probability that a specimen matches a named detection target over a defined population, and (3) overall security. Only (1) is available without measurement. For (2), `score=null` and `calibration=unavailable` until model and dataset are independently validated. Calibration must define the event, sample/population, labeled provenance, attack prevalence, independent train/calibration/test splits, temporal/source separation, false-negative and abstention rates with uncertainty intervals, threshold choice, drift, version, expiration and recalibration. A threshold of 95% is a caller-configurable detection criterion only after calibration; it is never an assurance that a query is 95% safe. Unknown may carry an explicitly labelled confidence interval about a specific tested model prediction, not an arbitrary guessed score.

## Side effects and dry run

SELECT can call functions with side effects; a write can invoke triggers or functions. Under profile v2 these effects are the query author's responsibility (Decision Z6c): the report lists calls and references as facts, and the profile does not gate on them. An AST describes direct effects, not all dynamic database behavior. Do not execute arbitrary DML for a “dry run.” Even `EXPLAIN` without ANALYZE is a planner interaction with permissions, locks and potential planner-time effects; `EXPLAIN ANALYZE` executes the statement. Only an optional, explicitly requested adapter-specific plan capability may use a supplied isolated connection and must state limitations. Actual affected count and scan extent are unknown without verified runtime evidence.
