# Injection technique catalogue and detection rules

Status: research-backed design, 2026-12-10. These rules produce evidence and a `SUSPECT` classification when a pattern matches. They are not yet implemented, tested, scored or exhaustive. Family categories use the taxonomy in [Halfond, Viegas and Orso, 2006](https://sites.cc.gatech.edu/fac/Alex.Orso/papers/halfond.viegas.orso.ISSSE06.pdf), with attack-surface and retrieval modes from the [OWASP Testing Guide](https://owasp.org/www-project-web-security-testing-guide/latest/4-Web_Application_Security_Testing/07-Injection/05-SQL_Injection). Each rule records version, dialect applicability, preconditions, pattern, confidence in **match**, not probability of malicious intent, and caveats. Apply CRUD profile rejection independently.

| Rule | Technique and proposed token/AST condition | Detection input and gap | Required example |
|---|---|---|---|
| `PAT-BOOL-01` | Tautology: predicate includes proven TRUE disjunction or `WHERE TRUE`. | AST + conservative constant folding; may be intentional and nullable semantics matter. | `bool-or`, `bool-update-true` |
| `PAT-BOOL-02` | Conditional logic placed after literal/parameter with `OR` or `AND`, abnormal compared with trusted template. | AST plus template or taint; without it pattern is weak. | `blind-predicate`, `crud-04` |
| `PAT-UNION-01` | UNION operation reaches a source not in trusted template. | AST scope + template; legitimate reporting UNION is common. | `union-query`, `union-ordered` |
| `PAT-STACK-01` | Additional statement in a batch or divergence from trusted single-statement template. | Lexer/parser batch plus actual driver behavior. | `stack-delete`, `crud-13` |
| `PAT-ERROR-01` | Suspicious casts or error-producing expressions in a template slot. | AST, dialect catalog, provenance; actual exception and response need runtime information. | `error-cast` |
| `PAT-INFER-01` | Boolean inference: database metadata/extraction function combined with predicate or paired variations. | AST plus request sequence/template to establish comparison; individual query can be legitimate. | `blind-predicate` |
| `PAT-TIME-01` | Delay-related function call or conditional wait. | AST and dialect-qualified function identity; legitimate use and effect depend on database. | `time-pg` |
| `PAT-ENC-01` | Alternate character encoding or conversion hiding keywords or fragments. | lexical state, dialect function semantics, data-flow; do not decode actual SQL more times than engine does. | add per-dialect fixtures before declaring coverage |
| `PAT-COMMENT-01` | Comment interrupts executable keyword sequence or masks trailing code, or executable version comment alters code. | dialect lexer plus exact mode/version; normal comments are common. | `lex-drop-comment`, `lex-mysql-version` |
| `PAT-DYNAMIC-01` | Dynamic SQL construction/evaluation inside routine or anonymous block. | AST identifies invocation, not opaque runtime body; mark unknown and non-CRUD. | `dynamic-pg` |
| `PAT-SECOND-01` | Stored value later becomes executable SQL. | taint across write, storage and later code sink, not inferable from one submitted statement. | `second-value` as an unknown, add paired lifecycle test |
| `PAT-OOB-01` | Network/file/external-access function in suspicious position. | qualified routine identity, catalog, privileges and taint; function name alone inadequate. | `oob-func` as unknown |
| `PAT-IDENT-01` | Untrusted structural identifier, operator, sort direction or SQL fragment. | provenance and fixed trusted structural choices; bind placeholders do not represent identifiers. | `identifier-order`; add tainted/allowlisted pairs |
| `PAT-QUOTE-01` | Input breaks literal boundary and introduces code/comment. | trusted template plus byte-accurate provenance and lexical state; same complete SQL can be legitimate. | add paired templates and binding evidence |
| `PAT-HTTP-01` | HTTP parameter pollution or fragmentation recombines pieces before SQL. | upstream request reconstruction + taint; SQL-only library cannot establish HTTP history. | separate integration corpus needed |

The OWASP [SQL injection bypass examples](https://owasp.org/www-community/attacks/SQL_Injection_Bypassing_WAF) discuss encodings and input fragmentation; use them as research leads, not evidence that this SQL-only adapter sees prior HTTP transformations. [libinjection](https://github.com/libinjection/libinjection) supplies a token fingerprint detector suitable for candidate evaluation, not an engine-specific grammar or validated probability of safety. Its match, if integrated, must be a separately attributed signal and tested against benign full queries, exact engine modes and license; no integration is selected.

## Intended-rule comparison and data provenance

- **AMNESIA** builds an expected query model by static analysis and monitors runtime queries against it ([authors' paper](https://sites.cc.gatech.edu/home/orso/papers/halfond.orso.ICSEDEMO06.pdf), ICSE 2006). Feasible here if trusted query authors publish a versioned template registry; the library compares normalized parsed shape with explicit, typed holes and returns mismatches. This is not inferable from an arbitrary final string.
- **CANDID** derives expected query structure from program runs and compares runtime structure ([paper DOI](https://doi.org/10.1145/1698750.1698754)). For this library, a trusted approved template can serve as evidence; do not claim to implement or reproduce CANDID without its instrumentation.
- **DIGLOSSIA** compares the parse trees of generated SQL and a shadow query tracking trusted/untrusted characters ([authors' paper](https://www.cs.utexas.edu/~shmat/shmat_ccs13.pdf), CCS 2013). It suggests an optional taint-aware structural comparison mode. The caller or instrumentation must supply correct shadow/provenance; source mapping through encoding/escaping must be proven.
- **Signature and tokenizer matching** covers known recognizable forms when no template is supplied, but matching syntax does not determine intent and a non-match does not prove absence of attack. Use versioned deterministic matchers and report exact rule, span and taxonomy category.

## Scope and honest completeness

The catalogue names major published classes and engineering subfamilies; the papers and techniques continue to evolve. A defensible completeness process must track the source, date, evidence level and concrete cases for every adopted technique, and maintain unresolved classes as explicit unknown coverage. Neither an exhaustive list of all techniques nor a universal probabilistic detector is established by this draft.


## PostgreSQL v1 rule baseline

Enable `PAT-BOOL-01/v1` in the first implementation. Its input is the classifier's target or query-block predicate fact, not raw text. A present predicate proven `always_true` emits a suspicion with the predicate scope, source range when available, rule version and deterministic match basis. A present predicate proven `never_true` or resolved as `may_filter` produces a completed no-match. An unresolved or unvisited predicate produces unknown rule coverage. An absent predicate is outside this rule and is handled by separate unrestricted-write findings. Verify each outcome using trusted or synthetic analysis facts. The confidence `score` is null and calibration is unavailable for this baseline.

For provenance comparisons in the first implementation, use the same canonical typed AST identity and coverage results. Compare a trusted reference with the actual tree recursively by operator, object, function and child role. The host evidence identifies bounded typed value slots and their source ranges. A difference outside a slot is structural-departure evidence only when trusted provenance links the change to untrusted data. An incomplete or contradictory map gives indeterminate. The test oracle uses inert synthetic AST facts for the negative and positive provenance cases.
