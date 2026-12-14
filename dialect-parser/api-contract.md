# Shared API and report contract v1 draft

This language-neutral specification is a proposal until implemented. All dialect adapters expose the same contracts. Analysis is offline and never executes SQL.

```csharp
public interface ISqlAnalyzer {
    AnalysisReport Analyze(AnalysisRequest request, CancellationToken cancellationToken = default);
}
public interface ISqlDialectAdapter : ISqlAnalyzer {
    DialectManifest Manifest { get; }
}
public interface IAnalysisProfile {
    ProfileResult Evaluate(AnalysisReport report);
}
```

The optional profile is a pure evaluator, separate from enforcement. An incomplete required pass cannot produce `complete`. Return the applicable analyzer status and preserve still-qualified findings.

| Request field | Required behavior |
|---|---|
| SQL and encoding | Preserve exact input; reject invalid encoding; no silent normalization. |
| Dialect | Product, server and parser versions, driver version, lexical and session settings; missing required settings yield analyzer status `unsupported`. Source format is explicit (`server_sql`, `odbc_command` or `provider_template`). PostgreSQL uses `server_sql` for server-form input. SQL Anywhere uses `odbc_command` for direct ODBC command text. The digest identifies the exact source representation. Provider transport and rewriting need separate evidence. |
| Parameters | Optional names/ordinals, types and binding evidence. See [binding evidence](#binding-evidence). SQL with no supplied metadata still produces a structural report. |
| Optional evidence handle | The request supplies an opaque host evidence key. The analyzer accepts evidence only from its trusted provider. |
| Optional provenance | Lookup reference and untrusted descriptive claims. Authoritative template and provenance facts come only from the host provider. |
| Limits | Optional consumer-supplied limits on input bytes, AST nodes, depth, elapsed time, number of findings and evidence items; the library sets no defaults and, without limits, analyzes the whole input. Cancellation is always supported. A supplied limit hit is explicit. |

## Report shape

Use these JSON field names whenever a binding serializes the typed .NET report. Package-local data can use native types. Report arrays are empty when no items are established. Null means unknown or absent where the field admits null. Use wire contract version `1.0-draft` for these acceptance gates. CRUD actions serialize as `SELECT`, `INSERT`, `UPDATE` and `DELETE`. Definition and utility actions use the versioned dialect mapping.

| Field | Value |
|---|---|
| `contractVersion` | Version identifier such as `1.0-draft` |
| `status` | Analyzer status defined below |
| `context` | Product, exact qualified server profile, source format, parser and provider identity if applicable |
| `inputDigest` | Lowercase hexadecimal SHA-256 of original UTF-8 bytes, or null when bytes are unavailable |
| `coverage` | Map keyed by `grammar`, `effects`, `predicates`, `binding` and `patterns`. Each value has `status` and `gaps` (scoped diagnostics) |
| `statementCount` | Exact executable root count when grammar establishes it, else null. The length of `statements` is the established lower bound. |
| `statements` | Ordered qualified root records with `id`, `action`, `category`, `span` and `queryBlocks` |
| `binding` | `status` and `occurrences` with each canonical ordinal/name and source span |
| `effectClosure` | `verified` or `unresolved` for the root operation and all its executable blocks, with unresolved object/scope references |
| `injection` | `assessment`, `suspicions`, `score` and `calibration` |
| `findings` | Facts with `code`, `scope`, `span` and `certainty` |
| `diagnostics` | Stable `code`, analysis stage, optional `scope` and optional `span` |

A query-block record includes `id`, `parentId`, `role`, dialect source kind, `span`, predicate facts, referenced/target object symbols, effects and pagination facts. Predicate facts carry `role` (`where`, `join_on`, `having` or adapter-defined), `status`, `certainty`, `span` and `truthSet` when established. The statement record exposes the owning root block through `mainBlockId`. UPDATE and DELETE expose `targetPredicate`, a reference to that block's WHERE fact, including explicit absent or unknown state. Scope IDs and role bindings must survive report serialization. Utility and definition root facts use their exact mapped action, category and certainty. Predicate status is `absent`, `always_true`, `never_true`, `may_filter` or `unknown`. Keep each fact's possible truth values separate from its coverage. Pagination reports `presence`, `expressionKind`, `effectiveUpperBound` (a `finite` bound with a nonnegative 64-bit integer, or `no_limit` or `unknown` with null), and ordering evidence. An optional `offset` records the expression kind, statically established zero-based row skip or null, native origin (`zero_based` or `one_based`), and source span. An explicit but unresolved offset has a null row skip and the known native origin. Omit the record when no offset clause is present. `no_limit` describes the covered SQL clause and carries no claim about session or storage limits. Spell effect categories as `read`, `insert`, `update`, `delete`, `definition`, `session`, `lock`, `external` or `unknown`. Effects carry their source scope, certainty, target identity when known and direct/transitive classification. An effect observable without a complete executable root is represented as a qualified finding with its source span. Root or child policy facts, including inline values and prohibited classes, use the stable `SQLS_*` codes in `findings`, with `certainty=proven` for facts that can establish a rejection. An unverified suspicion cannot populate these prohibition facts.

Source spans use zero-based UTF-8 byte positions in the original input. Emit `{start,end}` when both are known, `{start,end:null}` when only the start is known, and `null` when neither is known. End is exclusive. The optional profile returns a separate `ProfileResult` with `profileId`, `profileVersion`, `decision` (`reject`, `indeterminate`, `allow_candidate`), `reasons`, `suspicions` and unresolved findings. Strict consumers reject indeterminate. Unknown enums fail closed.

The future integration must ensure identical SQL bytes, dialect, driver, binding and session context at execution. An input digest supports comparison but does not prove execution integrity. The library cannot verify actual binding or prevent time-of-check/time-of-use changes by itself.


## Report status and coverage

The analyzer status enum is `complete`, `partial`, `unsupported`, `invalid`, `parse_rejected`, `budget_exceeded`, `cancelled`, or `internal_error`.

`complete` means the supported grammar consumed the whole input without recovery and every requested structural visitor completed. It can coexist with an unresolved semantic fact. An unmapped required AST node produces `partial` and identifies the affected pass. A proven malformed input or reliably typed syntax failure produces `invalid`. A backend rejection without a stable error kind produces `parse_rejected`. A reported cursor alone establishes no error kind. Missing dialect settings that affect grammar, or an unenforceable required backend capability, produce `unsupported`. Cancellation, exhaustion of a consumer-supplied limit and internal failure have distinct statuses. A native parser failure on extreme input, such as a libpg_query stack-depth error or a ScriptDom error, is a typed parse failure. Preserve qualified findings established before a later failure.

Report per-stage coverage for grammar, effects, predicates, binding and pattern rules. Binding coverage includes the completeness of grammatical slot collection and inline-value site mapping, independently of binding verification. Effect closure tracks the trusted catalog facts required to establish transitive effects. A complete structural effects pass can return unresolved effect closure. A statement with a proven empty set of relevant dependencies may report verified closure without a catalog. Each stage records `complete`, `partial`, `not_requested` or `unsupported`, with gaps scoped to the affected node when available. Report semantic facts as `proven`, `inferred` or `unknown` independently. The [CRUD profile](crud-security-profile.md) defines the coverage it needs and decision precedence.

## Binding evidence

Map each placeholder occurrence to a canonical identity and ordinal/name in the declared driver profile. Keep source-text spans and any provider rewrite map separate from wire encoding or protocol evidence. When the driver rewrites text, qualify the exact provider version and marker rules before treating the server grammar as equivalent.

Report `no_runtime_slots` only after a complete binding coverage pass establishes zero required markers. This does not waive inline-value findings. Report `unbound` only when an authoritative complete inventory lacks a required binding. Report `unverified` for absent or partial inventory, caller assertion alone, stale context or mismatch. Sparse or out-of-range markers follow the adapter manifest. With incomplete slot or literal mapping, return `unverified` with a scoped coverage gap. Report `verified` only when a host-owned, trusted integration supplies evidence tied to the exact analyzed command, dialect/session identity, driver/version, marker mapping and complete value-descriptor inventory. The standalone analyzer consumes this evidence and does not attest later execution. An unsigned assertion from a SQL author cannot supply verified provenance.

## Injection assessment

| Assessment | Evidence condition |
|---|---|
| `not_assessable` | Required trusted reference or provenance is absent. Heuristic evidence may still be reported separately. |
| `indeterminate` | Reference evidence exists, but mapping, grammar or analysis coverage cannot resolve the claim. |
| `evidence_of_structural_injection` | Trusted provenance links untrusted data to a structural departure outside its allowed typed slot. |
| `no_structural_deviation_observed` | A trusted reference and complete mapping agree across the assessed region. The assessment applies only to that boundary. |

Template comparison preserves object, function, operator and clause identities unless a typed, application-owned structural choice explicitly permits varying them. Any syntax-only pattern match remains an attributed suspicion. The report returns a calibrated numeric score only for a qualified detection population. See [confidence requirements](crud-security-profile.md#confidence-contract).


## Trusted evidence inputs

The host installs an in-process trusted evidence provider at construction. Its lookup is local, read-only and bounded only by evidence limits the consumer supplies. Pass cancellation through lookup and traversal. If an evidence lookup fails, keep prior syntax facts, record a sanitized diagnostic and mark the affected evidence unresolved. There is no default evidence cap. When the consumer supplies one, count visited records, graph edges, canonical template nodes, mapping ranges and descriptors in aggregate against it, including repeats. Validate evidence-provider declarations and account for actual items during traversal. Return `budget_exceeded` or `cancelled` when applicable and withhold affected proofs. A configured analysis deadline is cooperative. A caller that requires hard preemption must declare it as required, and these in-process profiles return `unsupported` before analysis. The request may supply an opaque lookup key or descriptive claims. Neither grants trust. The default provider returns no authoritative evidence. The offline analyzer has no database credentials, network client or implicit catalog connector.

The evidence provider can return a binding inventory, catalog snapshot and template/provenance artifact keyed by the same analysis context. The context has SHA-256 of the exact source UTF-8 bytes, product and server version, parser profile identifier, driver name/version, source format, encoding, lexical settings, and opaque database, role, session and schema-revision identifiers where relevant. Catalog, operator and routine evidence binds the effective dialect name-resolution context. Include PostgreSQL search path and temporary namespace identity, or SQL Anywhere effective owner and connection-local object identity, as applicable. Bind every session setting used by semantic transfer functions. The analyzer cannot infer these settings from an author assertion. A session-state revision can substitute only when it changes on every relevant resolution-context change. Compare structured fields and digests for equality. Bindings are sorted by native ordinal or provider-normalized name. An inventory records completeness, origin, expiry and all typed descriptors. The analyzer receives no parameter values. Unsupported, duplicate, extra, missing, incomplete or stale items have distinct status or diagnostics. Validate producer trust, context, freshness and inventory integrity first. Duplicate or extra descriptors make the entire inventory unverified. Only an authoritative, complete and otherwise valid inventory can prove that an expected slot is unbound.

Catalog evidence records the same bound context plus capture time and expiry. It supplies resolved relation identity, visible columns and types, and an effect record for each relevant object or callable semantic dependency. An eligible operation has authoritative closure over every referenced object, routine or operator whose effects matter, including the write target and read sources. Copy closure to the report only after checking all required reachable dependencies. Report unreviewed or missing closure as unresolved. The provider supplies evidence on relevant triggers, rules, dependencies and cascade effects. A single global boolean cannot establish this closure. Missing object definitions, ambiguous names, unreviewed object kinds or unresolved operator/routine identities remain unknown. Use a supplied test clock for expiry gates. Compare session and catalog metadata before resolving claims. A later caller must compare the actual execution context again.

The authoritative provenance artifact binds the same command/context digest, template identifier and revision, typed canonical template, covered regions and complete source/normalized mapping. The provider identifies trusted and untrusted ranges after any transformation. Reject expiry, context mismatch or out-of-bounds and ambiguous mappings as evidence failures. Caller claims may describe a requested template and never establish structural evidence. Match canonical nodes and child roles in order. Allow only substitutions declared in the typed slot specification. Treat unknown types, operators or object identities in a covered region as incomplete. No branch reordering, alpha renaming or SQL equivalence is assumed.

Parameterized bounds stay unknown in v1. Binding descriptors establish types and association. The analyzer receives no bound values and v1 has no value-bound attestation. A future extension needs evidence bound to the immutable binding instance and verified nullability before a finite bound can be inferred.

## Stable collections and failure ordering

Return roots and parameter occurrences in source order. Return deterministic findings in order of known source start, code, then scope identifier. With no source start, sort after located findings. Statement identifiers are `s0`, `s1` in original order. Within a statement, query block IDs use preorder of semantic child roles, including CTE definitions before the owning main body. Document the role order in the dialect mapping. An absent field is treated as unknown outside the explicit contract. Serialize status, coverage, binding status and decision with the exact codes in this spec. Large aborted inputs produce a small failure report.

Before entering the backend, check pre-cancellation, context validity and required capabilities, then validate source encoding and count UTF-8 bytes under any consumer-supplied input limit. An encoding failure is invalid. Reaching a supplied limit with source remaining is budget exhaustion; with no limit, the whole input is analyzed. Zero or negative requested limits and unsupported mandatory features are unsupported context. Do not allocate a full encoded copy before these checks. Require a declared `server_sql` format and normal settings for the first PostgreSQL profile. Encoding failure or an atomic backend rejection yields no qualified roots. A bounded frontend can preserve a separately completed root or a directly proven effect from earlier verified input. Profile-specific completion rules identify when hard lexical uncertainty invalidates earlier evidence. When a later pass fails, preserve prior qualified facts and mark remaining required coverage incomplete. Keep output and log diagnostics free of native messages containing SQL or parameter values.
