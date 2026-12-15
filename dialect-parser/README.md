# SQL analysis library: specification and research

Status: **research draft**, 2026-12-10. This is an implementation contract proposal, not a released library or evidence that any attack is blocked. The user-specified [CRUD security profile v2](crud-security-profile.md) (Decision Z6, user, 2026-12-14) defines mandatory rejection conditions and advisory suspect reporting: role-based literal allowlist, per-statement batch decisions, function calls as facts, WHERE-presence check, pinned session settings, and analysis of exactly the text that executes. The bounded context is **SQL Analysis**: it describes statements and evidence; execution authorization belongs to a separate context. This specification applies to every adapter. Decision Z7 (user, 2026-12-15) makes the library an extensible framework: Core (contracts, shared IR, registry, pipeline, profile v2 evaluator, conformance kit), a Toolkit (lexer kit, recursive-descent + Pratt parser base, version flags) and one dialect package per dialect, so adding a dialect changes no Core, evaluator or REST API code.

| Capability | Canonical specification |
|---|---|
| Use the common interface and report | [API contract](api-contract.md) |
| Build the framework and a dialect package: components, runtime selection, contracts, extension points, how to add a dialect, test oracles and the grammar-source rule (Decision Z7, refining Z6a; Decision Z8) | [Compiler design](compiler-design.md#framework-and-dialect-packages-decision-z7) · [Parser strategy per dialect](compiler-design.md#parser-implementation-strategy) · [Front end algorithm](frontend-algorithm.md) |
| Review the evidence for the framework decision (vendor parsers vs own parsers, licensing, effort) | [Dialect compiler research](../bmad-output/research-dialect-compiler/research-dialect-compiler.md) |
| Analyze a dialect-specific statement, classify effects, conditions and pagination | [Analysis contract and algorithm](analysis-contract.md) |
| Assess injection evidence and evaluate cases | [Injection research and corpus](../sql-injections/README.md) |
| Apply the user-specified CRUD and security rules | [CRUD security profile](crud-security-profile.md) |
| Review the initial parser evaluation | [Historical research](research-and-qualification.md) |
| Choose a parser for the five repository database types | [Compiler research](compiler-research.md) |
| Inspect offline parser evidence | [Parser probe](parser-probe.md) |
| Review primary research and design implications | [Deep research findings](research-findings.md) |
| Implement an initial dialect | [PostgreSQL 18.6](postgresql-profile-v1.md) · [SAP SQL Anywhere 17.0 SP01](sql-anywhere-profile-v1.md) |
| Measure parser coverage with profile SQL | [Templates corpus](../corpus/README.md) |
| Verify adapters against the shared contract | [Adapter conformance](adapter-conformance.md) · [PostgreSQL gates](postgresql-semantic-gates-v1.md) · [SQL Anywhere gates](sql-anywhere-semantic-gates-v1.md) |

User request: standalone, consistently callable `beehexa.sql_secure.dialect.*` packages, accepting SQL and returning detailed facts, with no execution decision in libraries. Initial language is an assumption: .NET is a plausible first binding because the existing API is .NET; package identities and public casing remain proposals, not registered packages. The first implementation tranche includes PostgreSQL and SAP SQL Anywhere; ~~Firebird ports its official grammar after a license gate~~ (superseded by Decision Z7: Firebird gets our own parser written from the Firebird Language Reference; Decision Z8 removed the former approval step). Each has a separate release qualification gate. Follow the same contract and conformance tests for every dialect.

The previous session reported that PostgreSQL test statements including DELETE, TRUNCATE, comment-obfuscated DROP TABLE, DROP SCHEMA CASCADE and unrestricted UPDATE succeeded; this document does not independently reproduce them. Existing [BaseDataHelper.cs](../src/SimpleRDBMSRestfulAPI/Helpers/RDBMS/BaseDataHelper.cs) passes query text and converted parameters to Dapper. This is context only; modifying consumers is out of scope.
