# Validate (read-only): prd-data-gateway.md against the initiative `prd` template, 2026-12-14

Status: findings applied 2026-12-14 (see the [decision log](../arch-data-gateway/arch-data-gateway.md#decisions-log) / r13–r14).

Ran: `bmad-agent-pm` (John) → `bmad-facilitate`, intent validate, template `prd` 1.5.0, rubric `rubric-planning`, Standard depth. Verdict: 3 blockers, 4 major, 8 minor.

## Findings

| # | Severity | Location | Problem | Fix |
|---|---|---|---|---|
| B1 | blocker | FR-10 | Per-connection write caps `maxInsertRows`/`maxAffectedRows` (default 1,000, ≤ 10,000, P4) contradict Decision P5 | Remove caps from the per-connection policy; one fixed 1,000-row limit for every database write (INSERT, UPDATE, DELETE, upsert), over → `write-limit-exceeded` |
| B2 | blocker | NFR-03 | Uses dropped policy fields; says "else rollback" for insert | Insert over 1,000 rows rejected before SQL; update/delete/upsert affecting more than 1,000 rows rolls back; both `write-limit-exceeded`; cite P5 |
| B3 | blocker | Out of scope; status line | P5 deferrals missing; status lists decisions only to O3 | Add "per-connection write caps and write ceiling (deferred, P5)"; status cites P1–P5 |
| M1 | major | Whole document | FR/NFR register at initiative altitude; the nine `prd` sections are missing (Problem and users, OKRs, Scope and non-goals, Invariants, Shared nouns and seams, Journeys, Capabilities Matrix, Epic map, Deferred decisions and risks); `FR-` ids forbidden at this level; no frontmatter; no first epic named | User decision 2026-12-14: rewrite to the template (new ids) |
| M2 | major | OKRs | Brief success criteria appear only as acceptance evidence | User decision 2026-12-14: three pass/fail key results from the brief (zero-config start; paging with no duplicate or skipped rows; no agent execution on production in sandbox system mode), verified by tests; no invented bands |
| M3 | major | FR-33/34/35 vs FR-23 | Only MariaDB, SQL Anywhere, SQL Server 2008 have their own FR | Keep one dialect capability; move per-dialect detail to the dialect epics |
| M4 | major | NFR-12 evidence | "Load test with 100 connections" conflicts with NFR-14/AGENTS.md (no DB in CI, DevOps environments, restricted workloads) | Fake clock + mocked driver over 100 connections asserting concurrency ≤ 16, stagger, backoff; real-load claims go to the Real-DB claims list |
| m1 | minor | Status line | O1 order omits slot 7; "user decisions dated 2026-12-12" stale | Align with the dialect capability and the current decisions log |
| m2 | minor | Inputs | "O4" is not in the spine log; P5 not yet there | Cite only decisions in the log |
| m3 | minor | FR-21/FR-22 | P3 identity rule not stated for create | Omitted key → generated; supplied key → used; SQL Server `identity-override-denied` 403 |
| m4 | minor | FR order | FR-27 and FR-28–36 out of context order | Group by context |
| m5 | minor | FR-02 | "Others flagged" vague | Name the flagged system-store providers (Decision M) |
| m6 | minor | FR-15 evidence | "Same rows (mocked drivers)" proves nothing | Golden SQL per dialect; real same-rows checks on the Real-DB claims list |
| m7 | minor | All rows | Noun-phrase fragments, bundled behaviours | EARS statements in the rewrite |
| m8 | minor | FR-23 | P3 version points missing (PostgreSQL minimum 12, PostgreSQL 19 first) | Supported minimum per dialect |
