# SQL injection techniques and regression corpus

Status: **starter research corpus**, not exhaustive and not executed. Injection is a change in intended query structure or semantics caused by untrusted data; dangerous SQL and injection are separate properties. The same SQL bytes may be an authorized administrator's query or an injected query. The `corpus.jsonl` cases record SQL and observable parser facts; labels do not establish provenance. They are synthetic and contain no customer data. Each adapter must declare applicability and fill dialect-specific expected behavior before using cases as conformance gates. Do not run against production or shared databases.

For detailed published-technique rule definitions, see [techniques and rules](techniques-and-rules.md). The [template SQL corpus](../corpus/README.md) holds separately sourced real-profile parser inputs with no attack or safety labels.

| Fixture | Records | Intended use |
|---|---:|---|
| [Parser examples](corpus.jsonl) | 32 | Research coverage ideas and parser facts |
| [CRUD profile examples](conformance-cases.jsonl) | 18 | Draft pinned PostgreSQL 18.6 profile outcomes |
| [Technique cases](technique-cases.jsonl) | 40 | Proposed pattern, evidence and unknown outcomes |

## Technique and evidence matrix

| Family | Example evidence / corpus prefix | Essential caveat |
|---|---|---|
| Boolean/tautology | `bool-*` | `OR 1=1` is not proof of malicious intent; WHERE alone does not establish a row bound. |
| UNION/in-band extraction | `union-*` | UNION is legitimate SQL too; nested scope and type compatibility matter. |
| Error-based | `error-*` | Errors depend on runtime, DB version and types; static parser does not observe an error. |
| Time-based blind | `time-*` | Calls can be legitimate and function resolution or timing needs runtime context. |
| Boolean blind | `blind-*` | Varying predicates over repeated requests require provenance and multiple observations. |
| Stacked statements | `stack-*` | Driver/server support and binding mode determine whether multiple statements execute. |
| Comments, whitespace, lexical evasion | `lex-*` | Dialect-specific nested, line and executable comments differ; do not strip comments first. |
| Quote, escape, dollar strings, Unicode and encodings | `quote-*` | Exact session settings and input decoding matter; text after transformation can lose provenance. |
| Stored or second-order injection | `second-*` | First storage can be harmless; later dynamic SQL requires cross-boundary data flow. |
| Dynamic SQL / stored routines | `dynamic-*` | Routine source/body, privileges and dynamic evaluation may be unavailable. |
| Identifier, sort/order injection | `identifier-*` | Bound value placeholders usually cannot replace identifiers or SQL keywords. |
| Out-of-band exfiltration | `oob-*` | DNS/network effects require engine/platform, privileges and environment; static detection is incomplete. |
| Privilege and destructive actions | `effect-*` | DDL/DML are effects, not automatically injection; detect cascade and target. |
| Nested/CTE/subquery | `nested-*` | Classify every scope; inner filters do not constrain outer writes. |
| NoSQL, ORM or server-side template injection | outside SQL parser | Track separately; generated SQL can still be inspected after provenance is preserved. |

OWASP documents in-band, inferential and out-of-band approaches, many input positions and encoding variants: [testing guide](https://owasp.org/www-project-web-security-testing-guide/latest/4-Web_Application_Security_Testing/07-Injection/05-SQL_Injection). This matrix covers major families rather than claiming to enumerate all payloads. Sources for safe query construction: [OWASP prevention](https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html). Query shape comparison is related to [CANDID](https://doi.org/10.1145/1698750.1698754); it requires a credible intended query and does not infer intent from final text alone.

## Corpus schema

Each record in `corpus.jsonl` has a unique `id`, `dialects`, `sql`, `expected` fact, and `limitations`; SQL is never an instruction to execute. Names with `pgsql` apply only to a compatible PostgreSQL version/mode; `generic` cases need dialect qualification, not blind copying. Cases pair legitimate and suspicious-looking text, including deliberately identical bytes where intent differs. A future harness must add exact expected spans, AST paths, parser and server versions, lexical settings, trusted template, taint and binding metadata, seed, labels, expected coverage and negative pairs. Mark unsupported constructs unknown, not passing.

## Evaluation contract

Keep held-out benign and attack samples from distinct sources and realistic construction paths. Include actual intended templates, taint paths and driver binding metadata when assessing detection; classify unknown separately and report false negatives, false positives, abstentions, confusion matrix, confidence intervals and dataset composition. No score is an individual probability of safety without validated calibration, independent testing and a defined population; no existing score has been measured here. Tests must include absent-provenance counterexamples and driver/server mismatch. Do not present static corpus size as a security guarantee.

The separate [CRUD profile conformance examples](conformance-cases.jsonl) contain 18 proposed expected outcomes, including attested, absent and unverified binding; all remain unexecuted and need implementation-level exact assertions. `allow_candidate` is not authorization.

[Technique-focused examples](technique-cases.jsonl) add 40 proposed positive, negative and unknown signals across rule families and dialect-dependent lexical cases. They are research fixtures; exact versions, modes, provenance, spans and reviewed expected outputs are still required before declaring conformance.
