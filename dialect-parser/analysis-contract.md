# Analysis contract and algorithm

## Boundary and invariants

The parser and adapters report SQL observations and structured evidence. The [CRUD security profile](crud-security-profile.md) defines deterministic policy outcomes. Classification of an injection event requires trusted construction evidence. Execution authority and database access stay with the caller.

```mermaid
flowchart LR
  R[SQL and dialect context] --> P[Dialect lexer and parser]
  P --> A[AST and token coverage]
  A --> W[Bounded semantic traversal]
  W --> F[Statements, effects and predicates]
  R --> E[Optional provenance or trusted template evidence]
  E --> I[Injection evidence analysis]
  F --> O[Immutable analysis report]
  I --> O
  O --> C[External caller makes its own decision]
```

## Observable analysis facts

The [public API contract](api-contract.md) owns request fields, report statuses, coverage, binding evidence and injection states.

Each statement: source span; original dialect action and broad categories (`DQL`, `DML`, `DDL`, `DCL`, `TCL`, `session`, `utility`, `unknown`); nested statements and CTEs; direct and potential effects, targets and sources, object kinds, `CASCADE`, privilege-changing operations, routines and dynamic SQL; transaction/session effects; syntactic predicates by scope and target; output limits, offset, ordering, dialect-equivalent fetch/top, row locks; list of unavailable facts. `WITH ... DELETE` records the write as a nested operation even when the outer statement reads. Do not flatten inner WHERE into an outer update predicate. Unknown routines, triggers, views, extensions and dynamic SQL have unknown transitive effects.

For predicates report presence (`present`, `absent`, `unknown`), scope, truth-set bounds and semantic coverage under dialect SQL three-valued semantics. See the [predicate analysis](frontend-algorithm.md#4-predicate-semantics-and-row-bounds) for the canonical classifications. A WHERE clause does not prove a limited or tenant-scoped change. Function calls, NULL, collation, casts, operator overloading, subqueries, joins and runtime parameters make broad conclusions unknown unless demonstrated. Pagination presence is not evidence of deterministic pages, index access or cheap execution. LIMIT on one branch of a union is not necessarily a limit on the full result.

## Execution plan (not execution)

Default is offline parsing only: no connection, I/O, execution, EXPLAIN or SQL rewrite. An optional separate planner interface may accept an explicitly provided connection and settings, permitted statement classes and resource budgets. It must report engine/version, identity, timestamp, settings and estimates as estimates. PostgreSQL `EXPLAIN ANALYZE` runs the statement; do not use it as a dry run. Even plain planning can invoke database code or acquire locks, so do not claim zero side effects. DDL support, permissions, volatile function behavior, failures, timeouts and guarantees must be documented and verified separately for each adapter. Neither transaction rollback nor read-only mode constitutes a universal sandbox. Actual scan and affected rows cannot be known offline.

## Analysis limits

The [front end algorithm](frontend-algorithm.md) owns parser budgets, uncertainty propagation and complexity.

## Example findings

| Parsed fact | Required report |
|---|---|
| An UPDATE target has no WHERE clause | DML/UPDATE, target predicate absent, row impact unknown. |
| A definition node has an object identity | DDL with target and scope. Report cascade only when established. |
| A SELECT owns a data-changing child block | Preserve the root read and independently scoped child effect. |
| A SELECT has a qualified literal row limit | Report the output cap and keep scan cost unknown. |

## Evolution

The contract is versioned independently of adapter and database versions. Publish a dialect/version feature matrix and machine-readable conformance results for every release; retain unknown nodes and diagnostics. Adding findings is additive; altering meanings, spans or evidence guarantees requires a major contract revision. No library may promise exact behavior for an unsupported server version or session mode.
