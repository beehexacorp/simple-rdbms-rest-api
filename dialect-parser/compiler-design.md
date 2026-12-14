# Compiler and dialect adapter design

Status: proposed design. The [front end algorithm](frontend-algorithm.md) specifies scanner, grammar, scope binding and predicate analysis. The [compiler research](compiler-research.md) maps parser choices to the five database products in this repository. The [offline probe](parser-probe.md) records initial PostgreSQL and T-SQL AST evidence.

## Component boundaries (DDD and capability slices)

```mermaid
flowchart TD
  X[AnalysisRequest] --> N[Validate input and dialect context]
  N --> L[Dialect lexer: tokens, spans, channels]
  L --> P[Dialect grammar parser: full batch AST]
  P --> B[Binder: scopes, targets, references]
  B --> V[Effect and predicate visitor]
  V --> H[Parameterization and provenance analyzer]
  H --> M[Attack pattern matcher]
  M --> Q[Immutable AnalysisReport]
  Q --> Z[Optional pure reference profile evaluator]
```

Package naming is illustrative: `Beehexa.SqlSecure.Abstractions` (shared contracts); `Beehexa.SqlSecure.Core` (orchestration, visitor utilities and rule matcher); `Beehexa.SqlSecure.Dialect.PostgreSql`, `.MySql`, `.MariaDb`, `.SqlServer`, `.Oracle`, `.SqlAnywhere` as separate product adapters where implemented; `Beehexa.SqlSecure.Profiles.Crud` (optional pure reference profile); a shared test-kit and separate corpus. SQL Anywhere and Oracle appear in existing project code but have not been assessed; package names do not imply implemented support. No API endpoint integration is part of this deliverable.

Public façade: `Analyze(AnalysisRequest request, CancellationToken cancellationToken) -> AnalysisReport`. `AnalysisRequest` contains immutable `SqlText`, `DialectIdentity` (product, server version, lexical settings, encoding, driver mode), `ParameterEvidence` (name/position, declared type, bind origin, value separately supplied yes/no, evidence trust), optional `TrustedTemplateEvidence`, feature selections and budgets. No implicit network I/O. Distinct `AnalyzeAsync` is needed only for an explicitly provided planner; never hide I/O inside `Analyze`. Naming and exact language binding are proposals, and all packages must use identical contract semantics and versioning.

## Exact algorithm and uncertainty propagation

1. Validate non-null inputs, valid encodings, SQL byte length and requested supported dialect/version/settings. Identify missing settings and reject as unsupported where they affect lexical decisions; do not guess. Verify parameter declarations are bounded, unique and correctly cased according to dialect/driver.
2. Apply a dialect-specific scanner as a state machine. States cover code, identifiers, ordinary string, quoted identifier, escape string, dollar quote with exact delimiter, line comment, nested/non-nested block comment and executable/version comment as applicable. Emit token kind, raw byte range and channel; preserve nested depth and input offsets. MySQL/MariaDB executable comments require server/version-specific handling, not blind comment removal. Correct token semantics apply to exact encoding and mode. Do not normalize Unicode into different SQL or unescape whole input before lexing. If lexer cannot match the database's scanner behavior, return unsupported.
3. Parse whole input with the selected grammar. Produce raw dialect AST and lexical boundaries; preserve statement count, syntax mode and all tokens, including comments for evidence. No recovery, truncation or leftover nontrivia text may produce `complete`. Parameter placeholders recognized in application syntax require a provider-aware, verified translation model: a driver can rewrite named placeholders into server placeholders, so naively parsing raw driver SQL with the server parser is not necessarily equivalent. No string-substitution of values.
4. Iteratively walk all nodes with lexical scope frames. Bind aliases and CTE names conservatively; resolve sources/targets, nested SELECT/INSERT/UPDATE/DELETE and DDL/utility nodes. Keep CTE write and root read separately. A node unknown to the visitor yields coverage `partial`, paths to unknown node and `SQLS_UNKNOWN_COVERAGE`; never silently treat its subtree as safe. Bind schema/object semantics only where trusted catalog evidence is supplied and explicitly scope its freshness.
5. Build a normalized intermediate representation (IR) preserving original dialect node/action and spans; never flatten away distinctions. Suggested IR fields: `StatementId`, `ParentId`, `Operation`, `Category`, `DialectOperation`, `TargetRefs`, `SourceRefs`, `PredicateRef`, `EffectFlags`, `LimitRef`, `Span`, `Completeness`. A directed scope graph models CTE/subquery ownership; an explicit stack avoids unbounded process stack growth. Do not recursively expand CTE graphs.
6. Compute the target predicate with a three-bit set of possible SQL truth values as specified in the [front end algorithm](frontend-algorithm.md#4-predicate-semantics-and-row-bounds). Use the dialect truth tables and conservative transfer functions. Join scopes conservatively: a WHERE inside a scalar subquery does not constrain outer UPDATE. Prove tautology only when all reachable valuations are TRUE; detect absent outer predicate separately. `WHERE NULL` has no qualifying rows but may still have side effects via triggers; avoid “safe” conclusion.
7. Inspect placeholders, literal nodes and trusted parameter metadata for each runtime value position. Identify allowed syntactic constants through a strictly specified dialect/version/mode rule table. Check duplicate/missing/extra binding references and whether actual binding can be attested. Parameter metadata supplied by a caller is an assertion, not proof that the later execution uses identical SQL, driver, session and values. Define a statement/evidence digest binding exact SQL bytes, dialect, mode and parameter descriptors for downstream use; profile cannot by itself prevent substitution or time-of-check/time-of-use changes.
8. Run a deterministic versioned token/AST matcher for each enabled, versioned rule. A token match is scoped to code, comments or string as appropriate; a literal `DROP TABLE` in a string is not a DDL node. Each matcher reports category, exact match predicate, spans, source and limitations, without treating syntax as malicious intent. Multi-pattern automata can prefilter O(n + matches); verify AST constraints afterward. Complexity is output-sensitive; budget matches and never silently truncate into success.
9. Materialize immutable report with status, statement analyses, rule findings, injection signals, binding evidence, limitations, per-stage metrics, budget overflows and digest. Optional pure `Evaluate(report, profile)` maps findings to reference decisions. It never changes or executes the SQL. Distinguish parser failure, timeout, unsupported grammar, partial evidence and complete analysis.

## Parser implementation strategy

| Option | Benefit | Cost / decision rule |
|---|---|---|
| Embed vendor parser, e.g. libpg_query | Closest available PostgreSQL grammar and scanner; version-specific. | Native lifecycle and compatibility; driver parameter rewrite and server settings still need evidence. Preferred PostgreSQL spike, pending interop/licensing/platform tests. |
| Generated parser from complete official or independently maintained dialect grammar | Shared generation toolchain, parse tree and maintainable rules. | Licensing and upstream grammar fidelity must be verified; grammars can omit extensions or differ from actual server. Use only after differential qualification. |
| Handwritten lexer and parser | Full control and custom diagnostics; useful for bounded grammar subsets or a prototype. | Maintaining correctness across SQL products, releases, precedence, ambiguities and modes requires substantial differential testing. Unknown syntax must be rejected; do not advertise full dialect support. |

No option is universally optimal without defined server range, operation workload, measured latency/memory and conformance evidence. A practical first slice is PostgreSQL, using a vendor-derived parser if a safe .NET adapter is qualified; remaining dialects follow the same contracts but need independent qualification.

## Change safety and isolation

Accept optional consumer-supplied limits on input size, AST nodes, nesting, parse time and result size; the library sets no defaults and analyzes the whole input when none are passed. Traverse iteratively so deep input cannot overflow the stack, report a native parser failure on extreme input as a typed parse failure, enforce memory safety around native components and test adversarial input. Cancellation cannot safely stop arbitrary native code unless the engine supports it; isolate process if preemption is required and prove recovery. Exceeding a consumer-supplied limit is indeterminate, never passed. Cache keys include exact SQL digest, server product/version, mode/encoding, parser/rule version, feature request and evidence context. Do not cache results containing tenant-specific parameters or provenance across principals; no shared cache until isolation and collision considerations are specified. No new lock is required by this design; use immutable reports and stateless requests. Thread safety must be proven per parser backend before shared instances are used.
