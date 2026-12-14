# CRUD security profile: normative requirements

Status: design draft, 2026-12-10. The user supplied this product profile: data CRUD only, trusted query authors, private access over internal VPN or tunnel; all schema definition operations must be rejected, SQL showing non-parameterization must be rejected, published attack patterns are suspects, and unknowns require explicit confidence/evidence. This is a profile consumed by a future caller, not authorization performed by the analysis library.

## Exact separation

`Core` and each dialect adapter return observations and rule evaluations. The separately versioned `CrudStrictProfile` is a **declarative reference policy**, evaluated by a pure optional policy evaluator returning decisions with explanations, or interpreted by the consumer. The core parser and adapters do not execute or block SQL. Applying the profile at the API and restricting database privileges are future consumer work, outside this task. The profile is required and consistent across adapters; an analysis result does not silently authorize anything.

| Rule | Evidence emitted by library | Reference profile behavior |
|---|---|---|
| Definition action anywhere | exact action, object and AST path, nested/opaque uncertainty | `REJECT` for all CREATE / ALTER / DROP of database, schema, table, column, index and other definition objects, including definition effects expressed in another root node such as PostgreSQL `SELECT ... INTO` creating a table. No exception based on comments, casing or WHERE. `TRUNCATE` is data-destroying, separate action and rejected as non-CRUD. |
| Other root statements | action family and full batch | `REJECT` non-CRUD utility, DCL, TCL, `CALL`, `DO`, dynamic SQL and COPY when recognized; allow candidate is exclusively SELECT/INSERT/UPDATE/DELETE, with no nested writes in either initial adapter. Within the first PostgreSQL profile, recognized MERGE, UPSERT and other unsupported variants yield indeterminate unless a separately proven prohibition applies. Only positively mapped prohibited actions yield the non-CRUD action diagnostic. Exactly one executable root is required in this profile. |
| Parameterization | lexical placeholder inventory, bound-parameter metadata and trust/evidence status; inline value candidates with AST locations | Reject a proven unbound placeholder or an inline runtime value. Return `indeterminate` for unverified binding. Strict consumers reject that outcome. Reject every inline value outside the versioned syntactic-constant allowlist. The initial profile declares an empty allowlist. Absence of placeholders alone cannot prove nonparameterized construction and even a placeholder cannot prove actual binding. |
| Published injection technique | rule ID, sources, AST/token evidence, scope and match certainty | emit a suspicion for a matched pattern. Supply calibrated detection confidence when qualified evidence exists; strict profile cannot bypass independent reject rules. Similarity does not establish attack intent. Data inside actual bound parameters is not executable SQL and is not matched as command text. |
| Unknown / unsupported | coverage and unresolved assumptions | `INDETERMINATE` when required evidence is incomplete. Strict consumers reject this outcome. |

Evaluate proven prohibitions first, even when an unrelated area is incomplete. Then return `indeterminate` for incomplete grammar, direct effects or binding coverage, unresolved UPDATE/DELETE target predicate, or unresolved effect closure. Optional pattern and pagination coverage are reported independently. Return `allow_candidate` only for one supported CRUD root after those checks. An uncalibrated suspicion is an independent finding. It cannot override a proven rejection. An unresolved relevant effect must stay indeterminate until a trusted catalog snapshot establishes the effect for the target revision and session. The initial profile rejects explicitly classified session changes, external I/O, schema changes, row locks and nested writes.

For the first slice, `no_runtime_slots` satisfies the binding check on otherwise eligible statements with no embedded values and no bind sites. This is a proposed policy interpretation for static SQL with no runtime values. A parsed placeholder without authoritative complete binding evidence remains unverified.

**Unrestricted writes:** `DELETE FROM users`, `UPDATE users SET role='admin'`, and `UPDATE ... WHERE TRUE` are CRUD but have materially different effect from DDL. The strict reference profile rejects writes with absent predicates or proven tautology. A nontrivial `WHERE` does not prove bounded impact, tenancy or authorization; report `potential_unbounded` when cardinality cannot be established. The requested prohibition of DDL and lack of parameterization still apply independently. No one should infer that parameterized `UPDATE users SET role=@role` is therefore acceptable: it is an unrestricted write.

Root `SELECT` is not automatically read-only: PostgreSQL `SELECT INTO` creates a table, and MySQL `SELECT INTO OUTFILE` can write a file. Each dialect adapter must inspect clauses and nested statements, rejecting definition or non-CRUD effects even when the root action is `SELECT`. Sources: [PostgreSQL SELECT INTO](https://www.postgresql.org/docs/18/sql-selectinto.html), [MySQL SELECT INTO](https://dev.mysql.com/doc/refman/8.4/en/select-into.html).

**Trusted-authored constant tension:** hard-coded `1`, `TRUE`, dates, wildcard patterns, `LIMIT` etc. may be legitimate syntax or deliberate query constants, but cannot be reliably distinguished from interpolated input from text alone. The no-exception strict interpretation rejects literal values in data/filter expression positions and returns indeterminate for unverified binding; enumerate dialect-specific syntactic-only exceptions with tests, rather than assuming query authors' intent. `SELECT 1` with no parameters is therefore rejected in the conservative profile unless a future explicitly approved trusted-static-template exception is introduced. This is a documented operational consequence, not a claim that every static literal is an actual exploit.

## Stable diagnostics

| Code | Meaning | Evaluator result |
|---|---|---|
| `SQLS_DDL_DETECTED` | DDL node or definition action in any statement or nested AST | reject |
| `SQLS_NONCRUD_ACTION` | action mapping explicitly classifies the operation as prohibited by this profile | reject |
| `SQLS_EMPTY_BATCH` | full parse found zero executable statements | reject |
| `SQLS_PROHIBITED_EFFECT` | confirmed non-CRUD clause effect including a row lock, nested write, session change or external I/O | reject |
| `SQLS_MULTISTATEMENT` | more than one executable statement | reject |
| `SQLS_UNBOUND_PARAMETER` | placeholder has no matching declared binding | reject |
| `SQLS_INLINE_VALUE` | runtime value position contains a non-allowlisted literal | reject |
| `SQLS_BINDING_UNVERIFIED` | actual driver binding cannot be established from supplied evidence | indeterminate |
| `SQLS_UNRESTRICTED_WRITE` | UPDATE/DELETE target filter absent or always true | reject |
| `SQLS_PATTERN_MATCH` | AST/token sequence matches a versioned published-attack-derived rule | suspect, subject to other rules |
| `SQLS_UNKNOWN_COVERAGE` | grammar, setting, capability, nested effect or dynamic SQL cannot be resolved | indeterminate |

Diagnostics report action, exact AST scope, source range, rule version, evidence type, factual certainty and unknowns. Inputs and outputs never log parameter values by default. User's label “non-parameterized is SQL injection” is implemented as **mandatory policy rejection**, with a precise diagnostic: absence of verified binding is a violation or uncertainty, not forensic proof of hostile intent. This distinction prevents claims that the analyzer could know who constructed a string.

## Deterministic evaluation

An incompatible report version yields indeterminate with `SQLS_UNKNOWN_COVERAGE`. Compatible reports evaluate only qualified findings. Use the first matching decision row for the overall outcome. Return all established reason codes and unresolved facts without dropping other matching reasons.

| Order | Condition | Decision |
|---|---|---|
| 1 | Qualified prohibition, including a confirmed DDL/non-CRUD effect, empty or multiple roots, unbound slot, inline value or absent or always-true write predicate | `reject` |
| 2 | Any analyzer status except `complete`, incomplete required coverage, unmapped action or effect, unresolved write predicate, unverified binding, or unresolved effect closure | `indeterminate` |
| 3 | One mapped CRUD root and all required facts established for that profile | `allow_candidate` |

Evaluate from report fields alone. Interpret proven `findings` using the mapped reason table, `statementCount` for a qualified empty result, and `statements.length >= 2` for multiple qualified roots. For a compatible report, collect all established reasons including unresolved binding or coverage when encountered. Select the first applicable decision row. Never interpret an unknown enum as verified. A serialized report must reproduce the same decision and reason set.

A format/version mismatch is handled before the table. Return only `SQLS_UNKNOWN_COVERAGE` for that case because the evaluator cannot interpret the other facts safely. For a compatible report, binding accepts only `verified` or `no_runtime_slots` with complete coverage. The match signal and provenance assessment remain separate outputs. SQL-only inputs with no trusted evidence can still establish structural prohibitions.

The empty-batch reason requires complete grammar coverage and a verified empty root list. A failed parse with zero qualified roots gives unknown coverage.

A predicate that may filter can still affect an unknown number of rows. This profile rejects a missing or proven always-true predicate. It reports unknown row count separately. The first PostgreSQL profile treats every explicit literal expression as an inline value, including a projection, limit value, Boolean or NULL constant. Grammar modifiers and identifiers are structural elements. Wildcards and type names are not literals. A missing map for a node's role remains unknown. A recognized LIMIT ALL grammar modifier is structurally distinct from a literal limit, even when the parser AST represents both as a NULL constant. Preserve that distinction with verified token evidence.

## Confidence contract

Three distinct concepts must never be conflated: (1) deterministic certainty a parser node or rule matched, (2) calibrated probability that a specimen matches a named detection target over a defined population, and (3) overall security. Only (1) is available without measurement. For (2), `score=null` and `calibration=unavailable` until model and dataset are independently validated. Calibration must define the event, sample/population, labeled provenance, attack prevalence, independent train/calibration/test splits, temporal/source separation, false-negative and abstention rates with uncertainty intervals, threshold choice, drift, version, expiration and recalibration. A threshold of 95% is a caller-configurable detection criterion only after calibration; it is never an assurance that a query is 95% safe. Unknown may carry an explicitly labelled confidence interval about a specific tested model prediction, not an arbitrary guessed score.

## Side effects and dry run

SELECT can call functions with unknown side effects; a write can invoke triggers or functions. An AST describes direct effects, not all dynamic database behavior. Treat unresolved routine/trigger effect as unknown; decide allowed routine and schema categories in later policy work. Do not execute arbitrary DML for a “dry run.” Even `EXPLAIN` without ANALYZE is a planner interaction with permissions, locks and potential planner-time effects; `EXPLAIN ANALYZE` executes the statement. Only an optional, explicitly requested adapter-specific plan capability may use a supplied isolated connection and must state limitations. Actual affected count and scan extent are unknown without verified runtime evidence.
