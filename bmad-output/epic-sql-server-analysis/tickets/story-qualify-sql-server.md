---
id: 4
type: story
title: "Qualify SQL Server"
parent: epic-sql-server-analysis
covers: [REQ-11, REQ-12]
okrs: []
invariants: [INV-1, INV-2, INV-3]
context: [simple-rdbms-rest-api/bmad-output/corpus/sql-server/manifest.jsonl, simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md]
after: [3]
refined: true
hitl: true
risk: high
---

# Qualify SQL Server

## Description

Publish the SQL Server qualification manifest from offline goldens, template distribution, a benchmark and an engine parity run. A reviewer independent of the POC author approves golden expectations, and an operator provisions a licensed isolated SQL Server.

## Requirements

- **REQ-11 — Offline qualification:** WHEN the offline suite completes, the harness shall record each golden result, the template decision distribution and the benchmark report.
- The manifest shall record the reviewer name and date for every authored golden expectation.
- The manifest shall label the 60-template decision distribution as information, not a pass threshold.
- The benchmark report shall record latency, allocation and exception count per parse for small, median and large inputs.
- **REQ-12 — Engine parity:** WHEN an operator runs the parity check, the harness shall record the SQL Server build, SqlClient version and per-case agreement.
- IF the parity run is absent, THEN the manifest shall mark engine parity as unverified.

## Invariants & Boundaries

- Binding invariants: `INV-1` (Offline), `INV-2` (No silent success), `INV-3` (Session match)
- Must not change: HexaSync templates; no template edits in this phase.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| REQ-11 | Full offline golden suite | Every golden has a recorded result and reviewer sign-off | Manifest review |
| REQ-11 | 60 templates from the corpus manifest | Distribution of allow, indeterminate and reject, labelled information | Manifest review |
| REQ-11 | BenchmarkDotNet run on 45 B, 180 B, 1,463 B inputs | Median, P95, allocated bytes, exceptions per parse, GC mode | Benchmark report |
| REQ-12 | Each licensed isolated SQL Server build the user provides, with Microsoft.Data.SqlClient 6.1.2, QI ON and OFF | Exact server build, driver version, per-case parse agreement | HITL parity run |
| REQ-12 | No licensed server available | Engine parity marked unverified | Manifest review |

Verify: Open the qualification manifest and confirm each row above, with exact ScriptDom, server and driver versions.

## References

- parent — simple-rdbms-rest-api/bmad-output/epic-sql-server-analysis/epic-sql-server-analysis.md, section Requirements
- poc — simple-rdbms-rest-api/bmad-output/research-sql-safety/poc-mssql-analyzer/README.md, section Performance
- corpus — simple-rdbms-rest-api/bmad-output/corpus/sql-server/manifest.jsonl
- research — simple-rdbms-rest-api/bmad-output/research-sql-safety/research-sql-safety.md, section 3

## Notes

- Decision: 2026-12-11 HexaSync templates are reference input; report decision distribution as information, never a pass threshold.
- Decision: 2026-12-11 Baselines are informational: 116 us to 3.0 ms by size, 39-347 KB per call, about 11 internal exceptions per parse.
- Decision: 2026-12-11 (decision B, SQL Server 2008 and later). Supported targets are SQL Server 2008 (compatibility level 100) through 2022 (160). The adapter selects the ScriptDom parser for the declared target version: TSql100Parser for 2008/2008 R2, TSql110 2012, TSql120 2014, TSql130 2016, TSql140 2017, TSql150 2019, TSql160 2022. Syntax invalid for that version (for example OFFSET/FETCH on 2008, STRING_AGG before 2017) is a typed parse failure. Allowlist entries carry a minimum version. Qualification covers at least the TSql100 and TSql160 parsers plus any engine builds the user provides.
- Note: SQL Server 2008 and 2008 R2 are past Microsoft extended support, which ended July 2019 (Microsoft Learn lifecycle: [2008](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008), [2008 R2](https://learn.microsoft.com/en-us/lifecycle/products/microsoft-sql-server-2008-r2), extended end 7/10/2019 6:59:59 AM PT). This is recorded as a risk note, not a blocker.
- Assumption: The benchmark compares workstation and server GC and records the guidance in the report.
- HITL step: an operator provisions the licensed isolated SQL Server and runs the parity check on fixture-owned data only.
- HITL step: a reviewer who did not author the POC approves each golden expectation.
- Extra check (high risk): confirm no golden expectation is copied from cases.jsonl without reviewer sign-off.
