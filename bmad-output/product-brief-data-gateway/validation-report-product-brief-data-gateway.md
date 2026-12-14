# Validation report — Simple RDBMS data gateway product brief

Status: findings applied 2026-12-14 (see the [decision log](../arch-data-gateway/arch-data-gateway.md#decisions-log) / r13–r14).

| Item | Value |
|---|---|
| Document validated | [product-brief-data-gateway.md](product-brief-data-gateway.md) (read-only; not edited) |
| Date | 2026-12-14 |
| Skill and template | `bmad-agent-analyst` (Mary) → `bmad-facilitate`, intent `validate`, headless; template `brief` 1.4.0 (Product Brief), rubric `rubric-planning`, guidance `guidance-method` |
| Depth tier | Standard: one combined rubric and fresh-reader pass, plus structural checks |
| Settled decisions respected | Decision log in [arch spine](../arch-data-gateway/arch-data-gateway.md#decisions-log) (N, O1–O4, P1–P4); P5 (user, 2026-12-14): one fixed 1,000-row limit per write, configurable caps and the hard ceiling deferred; SQL Safety analyzers deferred; data sensitivity out of this phase; real-database tests opt-in on DevOps-provided environments only |

## Verdict

The brief is usable: the thesis, users, scope boundary and next documents are clear, and the problem claims match the code (`SqlInjectionHelper` regex check; `[Obsolete]` markers point to `/graphql` and `/odata`, which do not exist yet). It has no blocker. It does need three fixes: add the P5 write limit, state why the gateway beats the alternatives, and make the success criteria cover writes and be checkable.

**Top three fixes**

1. Add the P5 write limit to the Limits row (M1).
2. Add a short "why this, not the alternatives" statement (M2).
3. Make the success criteria checkable and cover the write path (M3).

## Structural checks

| Check | Result |
|---|---|
| Open markers, placeholders (`TBD`, `TODO`, `FIXME`, `XXX`, `{token}`) | Pass: none found |
| Links in "Next document" | Pass: PRD, spec and architecture spine files exist |
| Companions, TOC, forbidden id prefixes, lint hook | Not applicable: the template declares none |
| Frontmatter (`template`, `status`, `created`, `updated`, `sources`) | Missing (see m1) |
| Template sections | The brief uses one H1, an answer-first paragraph and a table instead of the template's `##` sections (see m7) |

## Findings

| ID | Severity | Location | Problem | Fix |
|---|---|---|---|---|
| M1 | Major | Table row "Limits" (line 15) | The row lists only reads ("1,000 rows per page, 30 s per command"). It omits the settled write limit (P5): one fixed limit of 1,000 rows for every write (INSERT, UPDATE, DELETE; upsert counts too), with an error when a write exceeds it. A reader sees no bound on the riskiest operation, which is a write to a customer database. The brief does not describe configurable write caps, so nothing has to be removed. | Change the row to: "Reads: 1,000 rows per page, 30 s per command. Writes: one fixed limit of 1,000 rows per INSERT, UPDATE, DELETE or upsert; a write over the limit returns an error (Decision P5)." Add "per-connection write caps and a hard ceiling" to the "Out of scope now" row (see m4). |
| M2 | Major | Missing "What makes it different" content (template section) | The brief does not say why the team should build this instead of the realistic alternatives: hardening the legacy regex check, or running Data API builder, which the architecture learns from (2026-12-11 decision, AD-19). Without that, the executive summary does not show "what makes it compelling" (template "done when"). | Add one row, "Why not alternatives", with the user's reasons in one line per alternative. Candidate reasons the user must confirm: the legacy regex check cannot make caller SQL safe; [ASSUMPTION: Data API builder does not cover Firebird, SAP SQL Anywhere or SQL Server 2008, and it does not offer the MCP execution rule (system mode × environment)]. |
| M3 | Major | Table row "Success" (line 14) | (a) "Zero-config start" is a goal, not a check. (b) Every criterion covers reads and agent safety. No criterion covers writes, which are in scope ("read and write" in the answer-first paragraph). (c) No criterion covers OData, which is a delivered protocol. | Replace "Zero-config start" with the spine's G0 measure: "first run with no environment variables creates the SQLite store, runs migrations and serves the console". Add one write criterion, for example: "a developer inserts, updates and upserts rows through GraphQL and OData in the console, and a write over 1,000 rows returns an error (P5)". Keep the existing paging and agent criteria. |
| m1 | Minor | Top of file (lines 1–3) | There is no YAML frontmatter, and the status line still says "approved for delivery planning, 2026-12-12" although the content cites decisions dated 2026-12-14 (N1, O1, O3, P1, P4). A reader cannot tell when the brief last changed or whether the approval covers the 2026-12-14 changes. | Add frontmatter: `title`, `template: brief`, `status`, `created: 2026-12-12`, `updated: <date of the P5 edit>` and `sources` (brainstorm, arch spine). In the status line, state whether the 2026-12-12 approval still holds after the 2026-12-14 decisions. |
| m2 | Minor | Status line, "Dialects" and "Out of scope now" rows | The brief cites decision IDs (N1, N2, O1, O3, P1, P4) but links none of them. The "Next document" table links the spine file, but not the decisions log. | Link the first decision reference to [`../arch-data-gateway/arch-data-gateway.md#decisions-log`](../arch-data-gateway/arch-data-gateway.md#decisions-log). Cite P5 only after the user records it in that log, because the log ends at P4 today. |
| m3 | Minor | Table row "Dialects" (line 12) | The row carries delivery-planning detail that belongs to the spine and the PRD: the dialect pack epic structure, R3–R6 and "Firebird first". It also cites O3, whose story structure P1 replaced, and an empty item ("other Linux-installable engines … (none today)"). | Shorten the row to: the order (Firebird → SAP SQL Anywhere → PostgreSQL → MySQL → MariaDB → SQL Server 2012+ → SQL Server 2008 / 2008 R2), "latest server version first", and "Oracle ignored for now" (Decision O1). Leave the epic structure to the spine's Delivery slices. |
| m4 | Minor | Table row "Out of scope now" (line 16) | The row does not record two deferrals that are already settled: data sensitivity and masking (P4(2)), and configurable write caps with a hard ceiling (P5). The PRD's Out of scope section records data sensitivity. The decisions themselves are not in question; only the brief's record of them is incomplete. "Older dialect versions" is undefined in the brief. | Add "data sensitivity and masking (P4)" and "per-connection write caps and a hard ceiling (P5)". Replace "older dialect versions" with a link to the [PRD Out of scope](../prd-data-gateway/prd-data-gateway.md#out-of-scope-later-plan) list, or name the minimum versions. |
| m5 | Minor | Mermaid diagram (lines 19–25) | The "Users" row says the integration developer uses the console and the API. The diagram shows only the console path. | Change the developer edge label to "console and API: connections, schema, GraphQL / OData". |
| m6 | Minor | Table row "Users" (line 10) | Users are listed by role only. The template asks what each user wants and what "great" looks like, so a builder can picture a real use. | Add one clause per role, for example: "integration developer: pages a customer table without writing SQL"; "AI agent: learns the schema and tests a query on a sandbox connection"; "operator: installs once, with no configuration". The user must confirm the wording. |
| m7 | Minor | Whole document | The brief uses one table instead of the template's `##` sections (Executive summary, Problem, Solution, What makes it different, Who it serves, Success criteria, Scope). The compact form fits internal stakes and makes the document easy to scan. The cost is that "What makes it different" disappeared without anyone noticing (M2). | Keep the compact form. Add the missing row (M2). Convert to `##` sections only if the user wants template conformance. |

## Rubric (rubric-planning)

| Dimension | Rating | Note |
|---|---|---|
| Decision-ready | Adequate | One clear thesis. The trade-off against the alternatives is missing (M2). |
| Earned | Adequate | No persona or vision theater. The Dialects row carries detail from a lower altitude (m3). |
| Testable | Adequate | Paging and agent-safety criteria can be checked. "Zero-config start" cannot, and writes have no criterion (M3). |
| Honest scope | Adequate | Non-goals are stated. The write limit and two settled deferrals are missing (M1, m4). |
| Usable downstream | Adequate | Terms match the spine and PRD, and the links resolve. Decision IDs are not linked, and the status date is stale (m1, m2). |

**Template "done when":** mostly met. The answer-first paragraph states what the gateway is, who it is for and what v1 delivers. It does not say why the gateway beats the alternatives (M2).

## Outside this brief (for information)

P5 conflicts with text in other documents, which this validation did not edit:

- Decision P4(1) in the [spine decisions log](../arch-data-gateway/arch-data-gateway.md#decisions-log) adopts per-connection `maxInsertRows` / `maxAffectedRows` (default 1,000, ceiling 10,000).
- [PRD](../prd-data-gateway/prd-data-gateway.md) FR-10 and NFR-03 describe the same configurable caps.
- The decisions log has no P5 entry yet.

## Possible new scope — needs user decision

These items are not findings, and the brief should not add them without a user decision:

- The future of the legacy SQL endpoints: whether and when integrations move from the `[Obsolete]` legacy endpoints to the gateway.
- Adoption or business success signals beyond the acceptance checks, such as which integrations move to the gateway.
- A Vision section (optional in the template), for example for the later plan's IAM, audit and telemetry work.
