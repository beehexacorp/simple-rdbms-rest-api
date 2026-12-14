# Adapter conformance and test protocol

Every claimed supported product/version/mode must pass this protocol and ship a machine-readable report. This protocol specifies tests; none have been executed by this document.

## Required interface capability manifest

Manifest fields: `contractVersion`, adapter package/version, dialect product, supported database version ranges, server grammar build identity, lexer/parser engine build and license, runtime architectures, lexical settings with supported values, driver/binding modes, placeholder translations, statement actions and AST-node coverage, source-offset support, literal categories, known unsupported features, planner capabilities and known false-negative classes. No broad “PostgreSQL compatible” claim without a major/version boundary. A feature is `supported`, `partial`, `unsupported` or `unverified`.

## Goldens and result assertions

- Each test is a `Case` with id, dialect/product/version/mode, exact bytes and encoding, binding metadata, trust/provenance, expected parser status, statement tree/actions, scopes and source spans, condition/limit/effect evidence, matched rules, profile decision and required unknowns. Explicit `not_applicable` is distinct from passing. Positive and benign counterparts are required per rule.
- Mandatory known cases include DELETE, TRUNCATE, commented DROP TABLE, DROP SCHEMA CASCADE, unfiltered administrator UPDATE, `WHERE 1=1`, multi-statement writes, CTE writes with outer SELECT, dollar-quoted and nested-comment text, executable MySQL/MariaDB comments, invalid and incomplete SQL, placeholders inside quoted text/comments, fake placeholder plus inline payload, correct actual binding, parameter-free SQL, unknown functions and objects, syntactic constants and empty parameter sets.
- Binding tests differentiate template placeholders from proof of binding: `SELECT * FROM users WHERE id=@id` with verified parameter is different evidence from same SQL with metadata missing; a query containing one proper placeholder plus concatenated malicious predicate is not fully parameterized. A supplied statement digest must correspond to exact input and evidence.
- Inspect parse status, expected AST and source ranges, scopes, categories, `SQLS_*` reason codes, scoring availability and strict profile decision. Compare actual protocol bytes and offsets; dialects with `?`, `$1`, `@x` or `:x` need declared driver-specific placeholder behavior.

## Differential and metamorphic verification

For each declared configuration create a clean disposable isolated database and least-privileged test account. Do not send destructive cases to shared databases. Record product, patch version, exact mode, driver, schema/data seed, role, parser revision and configuration. Compare scanner token boundaries, parser acceptance and parse-tree shape when exposed by safe observation. Record plan comparison as not applicable for the initial offline profiles. Qualify optional planning as a separate capability with its own tested boundary. A server accepting a query does not prove adapter semantics, and server rejecting a query does not imply malicious intent. Separate dialect parse acceptance from driver rewriting and Dapper behavior; mismatches become fixtures and block support.

For offline regression, use only dialect-qualified equivalences: keyword casing, permissible whitespace, parentheses and ordinary comments. For changes in quotes, escape flags, executable comments, Unicode, collation or character encoding, do not presume equivalence: compare to the configured engine. For each test, check no prohibited action disappears through normalization or nesting. Seed-based grammar/property fuzzing must use bounded inputs and capture minimized reproductions, timeouts, memory failures and crashes. Separate server-backed tests from offline corpus validation and never auto-execute external attack corpora.

## Measurement and gating

Record precision/recall, false-negative count, false-positive count, abstentions, confusion matrix and source/dialect/attack-family breakdown; define positives as *labeled attacks under a declared threat model*, not every dangerous administrative statement. Split datasets by independent source, template and attack family to limit leakage; use blinded held-out provenance, benign trusted CRUD, actual driver binding and time-based evaluation where available. Report class prevalence, labeled data provenance, confidence intervals, distribution drift and untested features. A perfect pass over this starter corpus is not representative evidence.

For a future calibrated model, report calibration curves, Brier score, expected calibration error with binning specification and confidence intervals. Example: if n independent representative attack samples all pass, the one-sided 95% lower bound on detection probability is `0.05^(1/n)`; n=59 yields approximately 95.05%. This illustrative bound assumes independent identically distributed samples and no tuning on this set; it is not a per-query safety probability and says nothing about unrepresented attacks or system security. No numeric score or production guarantee can be asserted before independently validated evidence exists.

Document business throughput and latency requirements before benchmarks; user authorization is needed for performance/load workloads under workspace conventions. Measure cold/warm parse, allocations, max and tail latency, adversarial inputs, concurrency and cache eviction across environments. Parser correctness and fail-closed unknowns are release gates independent of performance.


## Qualification for PostgreSQL v1

Use the exact backend, modes and limits in the [PostgreSQL profile](postgresql-profile-v1.md). Run every case in the [syntax oracle](postgresql-18.6-oracle.json) and [shared pure-policy oracle](postgresql-crud-oracle.json) against the implemented public adapter and evaluator as applicable. Preserve fixtures for the named portable profile, including unsupported markers, missing settings, cancelled work, invalid encoding and exhausted limits. Verify supported scoped CTE/subquery, write predicate, inline expression, parameter and effective-limit semantics independently of syntax acceptance.

The version-matched runtime check uses reviewed read-only synthetic queries through the declared Npgsql profile. Keep prohibited statement classification and policy assertions offline with inert report evidence. Record `passed`, `failed`, `not_applicable` or `not_run` for each gate with the exact package, server, SDK/platform, driver, configuration and fixture revision. Critical results require zero false allows on the policy oracle and the [public adapter-to-profile acceptance gates](postgresql-semantic-gates-v1.md), plus zero unexplained differences on applicable syntax and driver fixtures. No fallback silently swaps grammar, marker modes or scope. Run the templates corpus coverage procedure and record counts separately from contract goldens.

## Qualification for SAP SQL Anywhere v1

1. Run the offline [syntax oracle](sql-anywhere-17-oracle.json), [public acceptance gates](sql-anywhere-semantic-gates-v1.md) and shared evaluator vectors using the test-owned manifest and evidence seam.
2. Run the SQL Anywhere corpus coverage procedure. Capture direct ODBC and provider-template outcomes separately.
3. Run fixed read-only SAP engine/driver probes on isolated, authorized test media against the exact [SQL Anywhere profile](sql-anywhere-profile-v1.md). Record each check and block the supported-build claim on a failed or unrun required gate.

## Template coverage for both profiles

Run `python corpus/verify.py` before analysis. Load each [corpus manifest](../corpus/README.md) range as one UTF-8 input. Compare PostgreSQL static samples against the recorded raw parser outcome, independently of the public mapped subset. For both adapters, record public status by fixture ID and source format, supported cases, typed gaps and parser disagreements. Label provider templates unsupported in v1. Fixture coverage does not substitute for policy or engine qualification. Keep the template corpus in the offline harness.

Named-marker rewriting, hard native deadlines, calibrated scoring, production binding introspection, performance claims and optional live planning are separate qualifications. Unit tests may use synthetic qualified evidence. An adapter release must publish the tested manifest and test results for its supported scope.
