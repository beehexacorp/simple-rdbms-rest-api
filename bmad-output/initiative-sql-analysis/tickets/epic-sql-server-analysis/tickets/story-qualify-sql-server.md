---
id: 4
type: story
title: "Qualify SQL Server"
parent: epic-sql-server-analysis
covers: [REQ-11, REQ-12]
okrs: []
invariants: [INV-1, INV-2, INV-3]
context: [simple-rdbms-rest-api/bmad-output/corpus/sql-server/manifest.jsonl, simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md]
after: [3, "1.4"]
refined: true
hitl: true
risk: high
---

# Qualify SQL Server

## Description

Publish the SQL Server qualification manifest from offline goldens (CRUD profile v2 expectations), template distribution~~, a benchmark~~ and an engine parity run. A benchmark is an opt-in measurement outside this story's acceptance (see Notes). A reviewer independent of the POC author approves golden expectations; DevOps provides the licensed SQL Server environment and the user designates the parity test.

## Requirements

- **REQ-11 — Offline qualification:** WHEN the offline suite completes, the harness shall record each golden result and the template decision distribution~~ and the benchmark report~~.
- The manifest shall record the reviewer name and date for every authored golden expectation.
- WHEN the conformance kit completes, the harness shall record E1 as IR-mapper coverage and E3 to E6 per parser version.
- The manifest shall label the 60-template decision distribution as information, not a pass threshold.
- ~~The benchmark report shall record latency, allocation and exception count per parse for small, median and large inputs.~~ (moved to an opt-in measurement in Notes)
- **REQ-12 — Engine parity:** WHEN an operator runs the parity check, the harness shall record the SQL Server build, SqlClient version and per-case agreement.
- IF the parity run is absent, THEN the manifest shall mark engine parity as unverified.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Offline), `INV-2` (No silent success), `INV-3` (Session match)
- Must not change: HexaSync templates; no template edits in this phase.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-11 | Full offline golden suite | Every golden has a recorded result and reviewer sign-off | Manifest review |
| REQ-11 | Conformance kit report for the package (epic-sql-analysis-framework story 4) | E1 IR-mapper coverage of the native node kinds the goldens reach; E3, E4 and E5 at 100%; E6 per `TSqlNNN` parser with `invalid_for_version` goldens on TSql100 versus TSql110 | Conformance kit |
| REQ-11 | 60 templates from the corpus manifest | Distribution of allow, indeterminate and reject, labelled information (evidence only, Decision Z6f) | Manifest review |
| REQ-12 | Designated real-DB test (opt-in `[Trait("Category","RealDb")]`) on each DevOps-provided SQL Server build the user designates, with Microsoft.Data.SqlClient 6.1.2 and QUOTED_IDENTIFIER ON; every resource the test created is removed afterwards and the removal is reported | Exact server build, driver version, per-case parse agreement | HITL parity run |
| REQ-12 | No licensed server available | Engine parity marked unverified | Manifest review |

Verify: Open the qualification manifest and confirm each row above, with exact ScriptDom, server and driver versions.

## References

- parent — simple-rdbms-rest-api/bmad-output/initiative-sql-analysis/tickets/epic-sql-server-analysis/epic-sql-server-analysis.md, section Requirements
- poc — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md, section Performance
- corpus — simple-rdbms-rest-api/bmad-output/corpus/sql-server/manifest.jsonl
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section 3

## Notes

- Decision: 2026-12-11 HexaSync templates are reference input; report decision distribution as information, never a pass threshold.
- Decision: 2026-12-11 Baselines are informational: 116 us to 3.0 ms by size, 39-347 KB per call, about 11 internal exceptions per parse.
- Decision: 2026-12-11 (decision B, SQL Server 2008 and later). Supported targets are SQL Server 2008 (compatibility level 100) through 2022 (160). The adapter selects the ScriptDom parser for the declared target version: TSql100Parser for 2008/2008 R2, TSql110 2012, TSql120 2014, TSql130 2016, TSql140 2017, TSql150 2019, TSql160 2022. Syntax invalid for that version (for example OFFSET/FETCH on 2008, STRING_AGG before 2017) is a typed parse failure. ~~Allowlist entries carry a minimum version.~~ (superseded by Decision Z6c: no allowlist) Qualification covers at least the TSql100 and TSql160 parsers plus any engine builds the user provides.
- Note: SQL Server 2008 and 2008 R2 are past Microsoft extended support, which ended July 2019 (Microsoft Learn lifecycle: [2008](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008), [2008 R2](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2), extended end 7/10/2019 6:59:59 AM PT). This is recorded as a risk note, not a blocker.
- ~~Assumption: The benchmark compares workstation and server GC and records the guidance in the report.~~ Applies only to an authorized opt-in run (below).
- ~~Verification row: REQ-11 · BenchmarkDotNet run on 45 B, 180 B, 1,463 B inputs · Median, P95, allocated bytes, exceptions per parse, GC mode · Benchmark report.~~ Removed from Verification by the R&D decision below.
- Decision (R&D, 2026-12-15): the BenchmarkDotNet workload is not an acceptance check. User-level policy allows performance and benchmark workloads only when explicitly authorized, and none has been. It is an opt-in measurement: it runs only after the user explicitly authorizes it, sits in a separate test category (for example `[Trait("Category","Benchmark")]`) excluded from the default test run, and is not part of Done-when. An authorized run on the 45 B, 180 B and 1,463 B inputs records median, P95, allocated bytes, exceptions per parse and GC mode as information. The measured 2026-12-11 baselines stay informational data.
- HITL step: (wording superseded by Decisions O2 and N4) ~~an operator provisions the licensed isolated SQL Server~~ DevOps provides the licensed SQL Server environment, the user designates the parity test, and the test runs on fixture-owned data only and removes everything it created.
- HITL step: a reviewer who did not author the POC approves each golden expectation.
- Extra check (high risk): confirm no golden expectation is copied from cases.jsonl without reviewer sign-off.
- Decision: 2026-12-15 (user, Decision Z7). Qualification runs through the shared conformance kit and records E1–E6; ScriptDom's MIT `TestScripts` are the offline oracle and `SET PARSEONLY ON` / `SET NOEXEC ON` the designated `RealDb` oracle ([test-oracle strategy](../../../../../dialect-parser/compiler-design.md#test-oracle-strategy)).
- ~~Waits on epic-sql-analysis-framework story 4 because: the conformance kit and manifest fields come from it. Standalone boards cannot declare cross-epic `after`; confirm it is merged first.~~ Superseded 2026-12-15 (SQL Analysis initiative): declared as `after: [3, "1.4"]` (framework story 4).
