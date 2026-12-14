# SQL Safety architecture v1

> Separate plan for the legacy SQL endpoints, outside the data gateway plan (user decision 2026-12-14, Decision Z1; supersedes the P4 deferral). Not scheduled yet.

Status: proposed, updated 2026-12-11 from the [deepened research](research-sql-safety/research-sql-safety.md). SQL Analysis owns a synchronous, offline API for structured reports. Each standalone package supplies a parser and dialect semantic mapping. The common core supplies the report contract, portable analyses and the versioned function allowlist format. A pure CRUD evaluator reads the report. The consumer controls execution.

| Boundary | Owner and responsibility |
|---|---|
| Analysis request and report | Shared Core defines statuses, AST facts, source ranges, diagnostics, evidence and optional consumer-supplied limits (no defaults). |
| Scanner, parser and dialect semantics | Adapter matches a pinned product/version/mode. PostgreSQL uses libpg_query 18.1.0 through Npgquery 1.2.0. SQL Server uses Microsoft ScriptDom 180.154.0 and selects the parser for the declared target, SQL Server 2008 (`TSql100Parser`) through 2022 (`TSql160Parser`). SQL Anywhere uses a managed lexer and parser for the defined SAP grammar subset. |
| Function effects | Each adapter ships a versioned allowlist of built-in non-writing functions verified from official documentation or a recorded catalog. A function outside the allowlist yields unknown effect coverage. |
| CRUD policy | Versioned pure strict profile maps findings to a candidate decision and gives reasons. Inline literals stay prohibited. HexaSync templates are reference input for measurement only; no template change is required in this phase. |
| Actual command and binding | Trusted integration supplies evidence for the exact provider context. The REST API Adoption epic owns enforcement and execution. |

```mermaid
flowchart LR
  Q[Final command text and dialect profile] --> P[Dialect parser - singleton]
  P --> A[Complete AST walk: scope, effects, predicates, literals, placeholders]
  A --> L[Function allowlist lookup]
  L --> R[Versioned analysis report]
  R --> F[Strict CRUD evaluator]
  F --> C[Consumer decision]
```

```mermaid
sequenceDiagram
  participant C as REST API consumer
  participant A as Standalone analyzer
  participant D as Dialect adapter
  participant P as CRUD evaluator
  C->>C: Build final command text, reject Dapper {=name}
  C->>A: Analyze final text and dialect context
  A->>D: Parse full input and map scopes
  D-->>A: AST facts, coverage, parse errors as typed failure
  A-->>C: Analysis report
  C->>P: Evaluate report with binding evidence
  P-->>C: reject, indeterminate or allow_candidate with reasons
  C->>C: Execute only allow_candidate
```

## Technical decisions

| Decision | Rationale and evidence |
|---|---|
| One parser instance per process per target version and setting; no lock; per-request node storage. | ScriptDom `TSql160Parser` holds only a readonly flag, and libpg_query uses thread-local memory contexts. Parallel runs of 100,000 and 85,100 parses showed no divergence. [Verification](research-sql-safety/verify-r3/README.md) |
| A parser error result is a typed parse failure, never success. | Npgquery returns native failures as an `Error` string without throwing. ScriptDom returns an error list. |
| Constant folding under three-valued logic for write predicates; unresolved → unknown. | General predicate equivalence is undecidable. The folding approach matched all conformance cases. |
| Limits: the library sets no default or mandatory input-byte, AST-depth or node-count limit; a consumer may pass optional limits per request. Traversal is iterative; a native parser failure on extreme input is a typed parse failure. Cancellation is supported. | User decision 2026-12-11. Latency follows input size (r ≈ 0.82 on PostgreSQL); ScriptDom costs 3.0 ms on a 1,463 B template; maximum observed depth was 18. Consumers use these to choose their own limits. |
| SQL Server targets 2008 (compatibility level 100) through 2022 (160); the declared version selects TSql100–TSql160; syntax invalid for it is a typed parse failure; allowlist entries carry a minimum version. | User decision 2026-12-11. SQL Server 2008 and 2008 R2 are past Microsoft extended support, which ended July 2019 (Microsoft Learn lifecycle: [2008](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008), [2008 R2](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2), extended end 7/10/2019 6:59:59 AM PT); noted, not a blocker. |
| SQL Server adapter uses `QUOTED_IDENTIFIER` from the declared session profile (default ON). | The setting changes `"x"` from identifier to string literal and therefore the decision. |
| SQL Server binding evidence matches placeholders by `@name`. | `@name` and `DECLARE` variables are the same AST node. `DECLARE` and `SET` remain prohibited session effects. |
| Fingerprint is optional evidence, not a gate. | It detects OR, UNION and stacked breakouts but misses comment truncation and constant-only changes on PostgreSQL. |

Measured cost on the POC hosts: PostgreSQL full analysis p50 159 µs, p95 640 µs, p99 1.37 ms, 21.5 KB per call. SQL Server 116 µs to 3.0 ms by size, 39–347 KB per call, and about 11 internal parser exceptions per call. These are in-process microbenchmarks, not service p95. [PostgreSQL POC](research-sql-safety/poc-crud-analyzer/README.md) · [SQL Server POC](research-sql-safety/poc-mssql-analyzer/README.md)

## REST API Adoption boundary

The REST API currently passes caller SQL and a parameter dictionary to Dapper (`BaseDataHelper.cs`). Dapper replaces `{=name}` tokens with numeric or boolean literals after any analysis. SqlClient sends the full text as one `sp_executesql` call or raw batch without splitting. The consumer must therefore:

1. Reject `{=` tokens or analyze the exact final command text sent to the driver.
2. Supply binding evidence from the actual parameter dictionary.
3. Execute only `allow_candidate`; treat `indeterminate` as reject under the strict profile.
4. Rely on the analyzer's single-root rule; the driver does not block multiple statements.
5. Return HTTP 400 ProblemDetails with the decision and reason codes; never echo parameter values.
6. Reject dialects without a qualified adapter unless the API Owner enables a per-connection override, which logs a warning.
7. Remove the regex `SqlInjectionHelper` from the gated endpoint once the analyzer gate is active for that dialect.

Decisions 2026-12-11: only `POST /api/sql/{connectionId}/query` is gated in this phase. SQL built by `EntityController` is trusted code and parked for a later epic.

No consumer code changes are in scope for the analyzer epics. The REST API Adoption epic owns them.

Firebird (SQL Account) is second in the SQL Safety order after PostgreSQL (Decision O4, see the [dialect roadmap](dialect-roadmap-v1.md)) and reuses the shared Core built in PostgreSQL story 1. It is under research: a bounded offline parser that fails closed, with an optional engine prepare check whose side effects still need a POC. [Digest](research-sql-safety/digests/firebird-r1-1.md)

SQL Anywhere is in the plan since 2026-12-14 (Decision N1 supersedes the 2026-12-11 parking; it is third in the SQL Safety order PostgreSQL → Firebird → SAP SQL Anywhere per Decision O4, and stories without engine evidence stay `refined: false`). It uses a bounded recursive-descent front end with Pratt expression parsing over direct ODBC command text. Each request owns its token and node storage and introduces no locks or shared mutable caches. The first parser stories of all three dialects can proceed in parallel after the shared Core contract. [SQL Anywhere profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-profile-v1.md)

The [dialect roadmap](dialect-roadmap-v1.md) records implementation order and per-product gates. The [spec index](spec-v1.md) owns navigation to the behavior contracts.
