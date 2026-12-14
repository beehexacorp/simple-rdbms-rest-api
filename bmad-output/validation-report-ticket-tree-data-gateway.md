# Data gateway ticket tree: validation report

Status: findings applied 2026-12-14 (see the [decision log](arch-data-gateway/arch-data-gateway.md#decisions-log) / r13–r14).

> **Superseded counts (replan 2026-12-14, Decisions Z2–Z5).** The tree this report checked (16 epics, 74 entries) was re-cut by the product owner. Release 1 is now 9 UI-visible epics U1–U9 (initiative epic ids 17–25) holding 50 entries (49 stories and 1 spike), all `refined: true`; epics 1–7, 9 and 11 are kept as dropped history, and 28 entries (MCP 8.1–8.4 and the dialect pack epics 10, 12–16) moved to [initiative-data-gateway-roadmap](initiative-data-gateway-roadmap/initiative-data-gateway-roadmap.md). Story refs below are pre-replan refs; the old → new table is in the [sprint plan](initiative-data-gateway/sprint-plan.md#old--new-refs-decision-z4-re-cut-2026-12-14). The findings themselves are unchanged history.

Date: 2026-12-14. Mode: read-only. No ticket, epic, spec or design file was changed. This report is the only file written.
Workflow: `bmad-agent-po` (Sofia, the product owner) → VALIDATE, run headless. The checks are the **Ticket**, **Set** and **Dependencies** sections of `validate-checks.md`, applied to each epic, plus the Tree check applied to the spec index.
Scope: 16 epic folders under `bmad-output/`. That is 7 slice epics (R1–R7), the core pipeline epic, and 8 dialect pack epics; the brief said 15, but 7 + 1 + 8 = 16. The spec index `spec-data-gateway/spec-data-gateway.md` is also in scope. The deferred SQL Safety epics are out of scope and were not opened.
Binding inputs: the PRD; the architecture spine and its decisions log (N1–N5, O1–O3, P1–P4); and **user Decision P5 (2026-12-14)**, which arrived during the run and supersedes P4 item 1.

## Answer first

The tree passes the mechanical checks. It fails the content checks. It is not yet a safe basis for a sprint.

| Check | Result |
|---|---|
| Mechanical coverage (`tickets.py status` / `next` / `trace`) | ✅ Clean in all 16 epics: zero uncovered or dangling ids, zero drift, cycles, `unpinned_after`, `undeclared_after`, `order_conflict` or problems. |
| Refinement | All 70 stories and spikes outside Oracle are `refined: true`. Oracle (4 stories) is a correct unrefined placeholder. |
| Decision P5 (fixed 1,000-row write limit) | ❌ 18 epic/ticket files still describe per-connection write caps or the 10,000 ceiling. The source documents (spine, PRD, designs 01/02/07/08/10/13) do too, and the spine has no P5 row yet. |
| Cross-epic order R1→R7 and O1 | ❌ Not machine-readable. The 16 epics are standalone top-level containers, so no cross-epic `after` can be declared, and an epic-file `after` is silently ignored (verified on a scratch copy). `next` therefore reports 20 stories ready to start, when under R1→R7 only R1 story 1 truly is. |
| Prerequisites | ❌ 10 missing in-epic `after` links: R2 story 3; R3 story 6; R4 stories 2, 8 and 9; R7 story 5; core stories 4–7. R4 story 6's Verify also depends on a later story. There are also missing cross-epic waits: core story 7 for the Connect and Analyze stories of 3 packs, core stories 7 and 8 for R3 story 1, and a wait cycle between R3 story 1 and Connect to Firebird. |
| Refined Story standard | ⚠️ Broken in every epic: requirements are not atomic EARS (842 advisory lint warnings), stories carry C# contracts and file paths (they act as second specs), risk reasons are missing, and Descriptions are mini-specs. |
| Slicing | ⚠️ Layered (API story, then screen story; engine, then management page) in R3, R4 and the core epic, with no dated `Decision:` accepting it. Dialect packs are justified by P1. |
| Sprint order from `after`/`status` | ❌ Not possible from the data today. See [Sprint order](#can-the-board-produce-a-sprint-order). |

Severity totals: **26 blockers** (16 of them P5-related), **63 majors** and **63 minors**. These are unique rows: repeated problems are grouped into one row, and per-epic "see B…" pointers are not counted.

## Board status per epic

Every row is in the `backlog` state, with no plans and nothing in progress. "Ready" and "blocked" are taken from `tickets.py next` and are in-epic only, because the tool cannot see cross-epic waits.

| Build position | Epic | Stories | Refined | Ready to start | Blocked (waiting on) | Longest chain |
|---|---|---|---|---|---|---|
| R1 | epic-gw-r1-console-shell | 2 | 2 | 1 | 2 (on 1) | 1→2 |
| R2 | epic-gw-r2-system-store | 4 | 4 | 1 | 2, 3, 4 (on 1) | 1→2 |
| Core | epic-gw-core-pipeline | 8 | 8 | 1 | 2, 3, 4, 5, 7 (on 1); 6 (on 5); 8 (on 2, 3, 4, 6, 7) | 1→5→6→8 |
| R3 | epic-gw-r3-connections | 6 | 6 | 1 | 2 (1); 3, 4, 6 (2); 5 (3, 4) | 1→2→3→5 |
| R4 | epic-gw-r4-schema-and-monitoring | 8 (ids 2–9) | 8 | 2, 3, 6 | 4 (3); 5 (2, 4); 7, 8 (6); 9 (3, 6) | 3→4→5 |
| R5 | epic-gw-r5-query | 5 (ids 2–6) | 5 | 2 | 3 (2); 4 (2, 3); 5 (3); 6 (4, 5) | 2→3→4→6 |
| R6 | epic-gw-r6-mutations | 3 (ids 1, 2, 4) | 3 | 1, 2 | 4 (1, 2) | 1→4 |
| R7 | epic-gw-r7-mcp-and-remaining | 6 (5 stories + 1 spike) | 6 | 1, 5, 6 | 2 (1); 3 (2); 4 (1) | 1→2→3 |
| O1-1 | epic-gw-dialect-firebird | 4 | 4 | 6 (Connect) | 1 (6); 7 (1); 8 (7) | 6→1→7→8 |
| O1-2 | epic-gw-dialect-sql-anywhere | 4 | 4 | 6 | same chain | 6→1→7→8 |
| O1-3 | epic-gw-dialect-postgresql | 4 | 4 | 6 | same chain | 6→1→7→8 |
| O1-4 | epic-gw-dialect-mysql | 4 | 4 | 6 | same chain | 6→1→7→8 |
| O1-5 | epic-gw-dialect-mariadb | 4 | 4 | 6 | same chain | 6→1→7→8 |
| O1-6 | epic-gw-dialect-sql-server | 4 | 4 | 6 | same chain | 6→1→7→8 |
| O1-8 | epic-gw-dialect-sql-server-2008 | 4 | 4 | 6 | same chain | 6→1→7→8 |
| Ignored | epic-gw-dialect-oracle | 4 | 0 | — (6 is ready to refine) | 1 (6); 7 (1); 8 (7) | 6→1→7→8 |

Totals: 74 tickets. 70 are refined. 20 are reported ready to start and 1 ready to refine. `open_questions_count` is 0 everywhere, and no epic has `okrs`, `companions` or unadopted runs.

### Can the board produce a sprint order?

**No.** The `after` and `status` data give a correct order **inside** each epic only.

- **Why.** Each epic is a standalone top-level container. `tickets.py` resolves `epic-<slug>` and `<epic id>.<entry id>` only inside an initiative's `[[epic]]` breakdown.
  - An entry-level cross-epic `after` fails with "names no epic in this initiative".
  - An epic-file `after:` is accepted but ignored: no gating, no error. Verified on a scratch copy outside the repository.
  - The spine admits this ("standalone boards cannot declare cross-epic `after`") and keeps cross-epic waits in prose Notes, which the tool cannot read.
- **Effect.** `next` offers 20 stories as ready. Among them are R4 story 2 (it needs core 1–6 and 8 and R3 story 2), R5 story 2, R6 stories 1 and 2, R7 stories 1 and 5, and all 7 dialect Connect stories (they need core stories 1 and 7 and R3 story 1). An unattended builder that follows `next` would start out of order.
- **Fix (structural, needs a user yes).** Create one container `initiative-data-gateway/` whose `tickets/tickets.toml` lists the 16 epics as `[[epic]]` tables in build order (R1, R2, Core, R3, R4, R5, R6, R7, then the packs in O1 order, Oracle last), each with `after = [{ epic = …, needs = … }]`. Move the epic folders under its `tickets/`. Then pin the entry-level cross-epic prerequisites (`"<epic id>.<entry id>"`) named in each epic's Notes. This is a REPLAN/board move, not new scope.
- **Hand-derived order until then.** This is the order the Notes and the spine imply after the in-epic fixes below:
  1. R1 (1→2).
  2. R2 (1 → 2 → 3, 4).
  3. Core 1.
  4. In parallel: Core 2–7 and R3 1. R3 1 also needs core 7 and 8 (see the R3 findings).
  5. Firebird Connect (needs core 1 and 7, and R3 1).
  6. R3 2–6.
  7. Core 8.
  8. Firebird Analyze and R4.
  9. R5, then Firebird Read SQL.
  10. R6, then Firebird Write SQL.
  11. R7.
  12. The remaining packs in O1 order. Each Connect → Analyze → Read SQL → Write SQL step waits on the same core and slice stories as Firebird. MariaDB waits on MySQL; SQL Server 2008 waits on SQL Server 2012+.
  13. The R7 spike runs only when the user provides a DevOps environment.

## Findings

Paths are relative to `simple-rdbms-rest-api/bmad-output/`. "Fix" is the concrete change. No fix was applied.

### A. Cross-cutting (tree, spec index, sources)

| # | Severity | File | Problem | Fix |
|---|---|---|---|---|
| A1 | blocker | `arch-data-gateway/arch-data-gateway.md` (Decisions log), `prd-data-gateway/prd-data-gateway.md` (FR-10, NFR-03) | Decision P5 is not recorded. The spine log ends at P4, whose item 1 adopts per-connection `maxInsertRows`/`maxAffectedRows` with a 10,000 ceiling. PRD FR-10 and NFR-03 state the same. Stories cannot cite P5 until it has a home. | Add a dated P5 row to the spine (fixed 1,000-row limit for INSERT, UPDATE, DELETE and upsert; over it → error; per-connection caps and ceiling deferred; `WriteForm.SuppliedKeyQuery` accepted) that supersedes P4 item 1. Update FR-10, NFR-03 and the "Explicitly deferred decisions" table. |
| A2 | blocker | `arch-data-gateway/detail-design/01-connections.md` (policy limits), `02-query-ir-and-dialects.md` (validator V15), `07-mcp.md`, `08-bff-and-client.md`, `10-minimal-api-catalog.md`, `13-core-pipeline-and-dialect-packs.md` (L65, L67, L289–291) | Every design that stories cite in `context:` still describes the P4 per-connection caps and the 10,000 guard. | The design owner rewrites each for P5 and settles where the 1,000 constant lives (candidate: `GatewayLimits`, owned by R1 story 1). Settle whether `write-limit-exceeded` keeps its `limit`/`affected` payload. |
| A3 | major | All 16 epic folders (tree shape) | Standalone epics make cross-epic order invisible to the board (see [Sprint order](#can-the-board-produce-a-sprint-order)). | Create `initiative-data-gateway/` with an `[[epic]]` breakdown and cross-epic `after`, then pin entry-level prerequisites. Needs a user decision. |
| A4 | major | `spec-data-gateway/spec-data-gateway.md` (dialect section), spine "Delivery slices" | The index says "Connect waits on core story 1" and the spine says "only its story 1 … blocks R3". Connect and Analyze checks in Firebird, SQL Anywhere and PostgreSQL, and R3 story 1's test plan, use the scripted ADO.NET doubles of core story 7 and the fake pack of core story 8. | Change to "Connect and Analyze wait on core stories 1 and 7; R3 story 1 on core 1, 7 and 8". Or move the doubles into core story 1 (possible new scope S5). |
| A5 | minor | `arch-data-gateway/arch-data-gateway.md` "Delivery slices" | Stale counts: Core "Refined 0", R6 and R7 "0", R4 "7", packs "Refined 1" and "the other three are `refined: false` with a To refine list". All of these are now refined. AD-14 says 2008 upsert "uses `MERGE`", which contradicts FR-35 and the 2008 stories. The P1 consolidation row says PostgreSQL `42883` → `schema-drift`; the PostgreSQL pack maps it to `database-error`. | Refresh the counts from `tickets.py status`. Correct AD-14. Reword the `42883` row. |
| A6 | minor | `spec-data-gateway/spec-data-gateway.md` | The PRD traces disagree among the index, the epics and the PRD owner column. Core: the index lists FR-14–17, FR-21, FR-22, NFR-01, NFR-04; the epic lists FR-12, FR-15–17, FR-21–23, FR-25, FR-36, NFR-01/04/11/14; NFR-03 is in neither. R4 omits FR-24, FR-27 and NFR-14. R5 and R6 list FR-23 and FR-33–35, which belong to R3 and the packs. R7 omits FR-02, FR-11, NFR-02, NFR-03 and NFR-13. | Make one list per epic, identical in the epic and the index. Add NFR-03, which carries the P5 limit, wherever writes are enforced. |
| A7 | minor | All UI-bearing epics (R1–R7; pack Connect stories that enable the console picker) | No `DESIGN.md` or `EXPERIENCE.md` exists, and no dated `Decision:` declines UX. A builder would follow `08-bff-and-client.md` and beehexa.design and guess the layout. | Record one dated Decision (UX declined; 08 plus beehexa.design are the layout source), or run the UX designer in a fresh chat. |
| A8 | major | Every epic (systemic) | The Refined Story standard is broken: requirement lines bundle several responses or have no `shall`; stories carry "Owned contracts" C#/TS blocks, sequence diagrams and test plans with `gateway/…` and `console/…` paths; there are no one-line risk reasons; high-risk stories name no extra check. Lint (advisory) gives 842 warnings: 429 sentence length, 322 missing EARS pattern, 86 multiple `shall`, 5 passive. The missing-pattern and multiple-`shall` warnings are mostly real; the length warnings are mostly noise from code identifiers. Worst files: core (186), Firebird (101), SQL Anywhere (71), R4 (68). | Per story: rewrite Requirements as one `shall` per line (≤ 25 words, named actor, REQ id); move contract code to designs 13/02/05/07/00 or to the builder's `-plan.md`; move test-file paths to the plan; keep the AC and golden tables as the verification contract; add `Risk: <level> — <reason>` and, for high risk, one extra check. |
| A9 | minor | Every `tickets.toml` and most story Descriptions | Entry `description`s are mini-specs: 3–6 sentences with class names, SQL, versions and decision letters. Story Descriptions run 3–6 sentences. | Cut each to 1–2 outcome sentences. |
| A10 | major | Core, R1–R7 and the four refined pack epics (INV-1) | Binding INV-1 (legacy untouched) is in the frontmatter, but no story binds or proves it. Only Done when asserts it. | Bind INV-1 to one story per epic with a CI reference-check row, or note in each epic that the R1 architecture test proves it and cite that test. |

### B. Decision P5: stale per-connection write caps (all blockers unless noted)

| # | Severity | File | Stale text | Fix |
|---|---|---|---|---|
| B1 | blocker | `epic-gw-core-pipeline/tickets/story-define-neutral-contracts-and-registry.md` L218–220, AC1-16b L407, L457, Note L507 | `MaxInsertRows = 1000, MaxAffectedRows = 1000 … 1..WriteRowsCeiling`, `WriteRowsCeiling = 10_000`, AC1-16b tests the ceiling | Remove both policy parameters and the ceiling; add one fixed 1,000-row write limit constant; replace AC1-16b; re-cite Note L507 to P5. |
| B2 | blocker | `epic-gw-core-pipeline/tickets/story-validate-queryir.md` L27, V15 L66, AC2-7d L83, L115, Note L144 | V15 uses `policy.MaxInsertRows` (default 1,000, ceiling 10,000) | V15: an insert of more than 1,000 rows → `write-limit-exceeded` (`limit 1000`). AC2-7d: 1,000 rows pass; 1,001 rows fail. |
| B3 | blocker | `epic-gw-core-pipeline/tickets/story-execute-compiled-commands.md` L25, L59, AC7-15 L112, L149, L174, L184; `tickets.toml` entry 7 `verify` L92 | Rollback when the count exceeds `policy.MaxAffectedRows` | Compare the normalized count with the fixed 1,000. AC7-15: `NonQuery(1001)` rolls back; `NonQuery(1000)` commits. |
| B4 | major | `epic-gw-core-pipeline/epic-gw-core-pipeline.md` Note L93, INV-3 L31, Done when L64; `story-generate-write-sql.md` L166 | Note still records the P4 caps; INV-3 and Done when omit the write limit | Add a dated P5 Note; extend INV-3 with "IF a write inserts or affects more than 1,000 rows, THEN the gateway shall reject it with `write-limit-exceeded`"; add the limit to Done when. |
| B5 | blocker | `epic-gw-r3-connections/epic-gw-r3-connections.md` REQ-05 L40, matrix L51, Notes L87 | "write caps `maxInsertRows` and `maxAffectedRows` between 1 and 10,000" | REQ-05 keeps only `maxPageSize` (1–1,000) and `timeoutSeconds` (1–30); Notes get a P5 Decision. |
| B6 | blocker | `epic-gw-r3-connections/tickets/tickets.toml` entry 3 L35–36 | "write-cap policy"; verify PATCHes `maxInsertRows 10000/10001` | Rewrite the description and verify around environment, `maxPageSize` and `timeoutSeconds` only. |
| B7 | blocker | `epic-gw-r3-connections/tickets/story-set-environment-and-policy.md` L20, L26, L27, L42, Verify L44, Note L56 | Six write-cap clauses and rows | Remove them. Add rows for a successful policy PATCH, the defaults (`production`, 50/30/false/false) and `timeoutSeconds: 0` → 400. Add a P5 Decision and the open question S3. |
| B8 | blocker | `epic-gw-r6-mutations/epic-gw-r6-mutations.md` Note L85, INV-3 L30, Done when L56 | "Write caps adopted: … `policy.maxInsertRows` or `policy.maxAffectedRows`" | Add a P5 Decision; add "a write over 1,000 rows returns `write-limit-exceeded`" to INV-3 and Done when. |
| B9 | blocker | `epic-gw-r6-mutations/tickets/story-graphql-create-update-delete.md` L27, AC1-18 L98, L125, Verify L128, Note L147 | Configurable caps; AC1-18 sets `maxInsertRows = 2` | Two EARS lines: create over 1,000 items → 400 before any driver call; update, delete or upsert affecting over 1,000 → rollback + 400. Rescript AC1-18 with 1,001 rows, and check the body stays under the 256 KB request limit. |
| B10 | blocker | `epic-gw-r6-mutations/tickets/story-odata-key-writes.md` L33, AC2-17 L87, Verify L116, L132, L139 | `policy.maxAffectedRows`; AC2-17 sets it to 1 | Use the fixed 1,000 limit; AC2-17: PATCH scripted `NonQuery(1001)` → 400, rollback. |
| B11 | blocker | `epic-gw-r6-mutations/tickets/tickets.toml` L8, L22 | Verify text names `maxInsertRows`/`maxAffectedRows` | Change to the fixed 1,000 wording. |
| B12 | blocker | `epic-gw-r7-mcp-and-remaining/tickets/story-mcp-execute-under-system-mode.md` REQ-03 L30, AC3-13 L84, L63, L108, Verify L112, L128 | "Write caps (Decision P4)"; AC3-13 sets `maxInsertRows = 2` | Write a P5 EARS line for MCP mutate. AC3-13: 1,001 items → `write-limit-exceeded`, zero target calls; `NonQuery(1001)` → rollback. |
| B13 | blocker | `epic-gw-r7-mcp-and-remaining/epic-gw-r7-mcp-and-remaining.md` Notes L85, matrix L50, INV-3 L30, Done when L59; `tickets.toml` L36 | "adds the write caps" | Add a P5 Note; matrix: "mutate tools under the 1,000-row write limit"; extend INV-3 and Done when; update the toml verify. |
| B14 | blocker | `epic-gw-dialect-firebird/tickets/story-write-sql-firebird.md` L201, L246; `epic-gw-dialect-sql-anywhere/tickets/story-write-sql-sql-anywhere.md` L126, L156, L167; `epic-gw-dialect-postgresql/tickets/story-write-sql-postgresql.md` L115, L153, L157 | "the core validator rejects an insert over the connection's `maxInsertRows` … (default 1,000, at most 10,000)" | "The fixed 1,000-row limit for every write is a core rule (Decision P5); the pack adds no limit." |
| B15 | blocker | `epic-gw-dialect-sql-server/tickets/story-write-sql-sql-server.md` L33 (`MaxValuesRows = 1000`), L51, AC8-1 L105, real-DB row L143; `epic-gw-dialect-sql-server-2008/tickets/story-write-sql-sql-server-2008.md` L20, L34 (AC8-2); `epic-gw-dialect-sql-server-2008/tickets/tickets.toml` L49; designs `dialects/sql-server.md` L212, `dialects/sql-server-2008.md` L32 | The stories build and test a derived-table `VALUES` insert for more than 1,000 rows. Under P5 that branch is unreachable. | Drop the derived-table branch and the 1,001-row halves. State that the P5 limit keeps `VALUES` at 1,000 rows or fewer. The real-DB row expects the limit error with no row written. |
| B16 | minor | `epic-gw-dialect-mysql/tickets/story-write-sql-mysql.md` L156; `epic-gw-dialect-oracle/tickets/story-write-sql-oracle.md` L71 | "Write caps … are core rules"; Oracle placeholder "connection's `maxInsertRows` … at most 10,000" | Reword to the fixed limit (Decision P5). |
| B17 | minor | `epic-gw-dialect-postgresql/tickets/story-write-sql-postgresql.md` AC8-2 L92 | A 16,383-row insert is now refused before generation | Use 1,000 rows × 66 columns to exercise `too-many-parameters`. |
| B18 | minor | P5 item 2: core stories 1 (L280, L507) and 6 (L52, L107, L167); MySQL write L27, L32, L43; MariaDB write L27, L129; MySQL and MariaDB epic Notes L88/L89; `spike-real-db-verification.md` L153; design 13 L293 | `WriteForm.SuppliedKeyQuery` is attributed to "Decision P4". P4 item 3 holds only the behaviour; P5 item 2 accepted the mechanism. No file calls it unsettled. | Cite "Decision P5 item 2 (2026-12-14), implementing P4 item 3". |

### C. Per epic

#### R1 `epic-gw-r1-console-shell`: ⚠️ pass with findings

Altitude is right. Story 1 is a backend-only skeleton (health API). It is tolerable because story 2 makes it clickable, but no dated Decision records that.

| Severity | File | Problem | Fix |
|---|---|---|---|
| minor | `epic-gw-r1-console-shell.md` | Story 1 is a standalone skeleton story with no Decision justifying it. | Record a dated Decision, or fold story 1 into story 2. |
| minor | `tickets/story-gateway-skeleton-and-health.md` L33, L60 | A code namespace sits in Invariants. A settled `Assumption:` is still labelled as an assumption. `GatewayLimits` has no P5 write limit. | Drop the namespace; turn the Assumption into a dated Decision; add the P5 constant if `GatewayLimits` is chosen (A2). |
| minor | `tickets/story-console-shell-and-navigation.md` L26–28 | REQ-03 and REQ-04 bundle responses. INV-2, ProblemDetails display and the 30 s refetch have no Verification row. | Split the clauses; add the rows. |

#### R2 `epic-gw-r2-system-store`: ⚠️ pass with findings

Altitude is right. The stories are good vertical slices.

| Severity | File | Problem | Fix |
|---|---|---|---|
| major | `tickets/story-switch-system-store.md`, `tickets/tickets.toml` entry 3 | `after = [1]`, but the story encrypts `system.env` under the key-ring purpose from story 2, and both stories change the startup sequence. | `after = [1, 2]` in the file and the entry. |
| major | `tickets/story-manage-system-mode-and-settings.md` (and R3 stories 2, 3) | No story owns the NFR-13 data-plane read-through cache, including uncached → 503 `store-unavailable`. R2 story 4 only invalidates it, and has no row for that. | Make R2 story 4 own the cache kernel, with a row: store down + cached → served, uncached → 503. Add invalidation clauses to R3 stories 2 and 3. |
| minor | `story-manage-system-mode-and-settings.md` L29 | 3 IF…THEN paths under one `shall`. No rows for `filter-invalid`, `updatedAt`/caller kind, the mode-bar 412 reload, or settings 412. | Split the clauses; add the rows. |
| minor | `story-start-with-zero-config.md`, `story-protect-secrets-with-key-ring.md`, `story-switch-system-store.md` L31 | No rows for store-ready raised once, the SQLite network-volume warning, or the protector per OS. "Providers" has no `shall` and says Oracle waits "until R7 verifies" (O1 ignores Oracle). REQ-03 "flag every connection" is proven only in R3 story 6. | Add the rows; rewrite L31 ("Oracle stays flagged, Decision O1"); state the R3 story 6 handoff on both sides. |

#### Core `epic-gw-core-pipeline`: ❌ fails

The epic is "not clickable on its own", which P1 justifies. Its 8 component-layer stories have no dated Decision behind that split. Story 1 is 58 KB of C#, and design 13 now points down to it ("signatures … owned by core story 1"), which inverts the source of truth.

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | B1–B3 above | P5. | See B1–B3. |
| major | `tickets/tickets.toml` entries 4–7 and story frontmatter | Stories use other stories' output without waiting on them. Story 4 uses story 3's IR goldens and `FakeCursorCodec`. Story 5 uses story 2's `QueryIrBuilder`. Story 6 uses story 3's goldens. Story 7 loads story 5 and 6 goldens. Epic L88 ("2–8 can run in parallel once story 1 is done") is wrong. | Story 4 `after=[1,3]`, story 5 `[1,2]`, story 6 `[3,5]`, story 7 `[5,6]`; or move the shared builders and goldens into story 1. Reword L88. |
| major | All 8 stories; design 13 L105 | Second spec: full contracts, JSON formats, CLR table, the V1–V15 table (it diverges from 02 §Validator rules), seek and ReselectByKey tables, golden formats, test plans. | Move them into 13, 02 and 05 so 13 owns the contracts again. Stories keep EARS lines and the AC/golden tables. |
| major | `epic-gw-core-pipeline.md` matrix, Notes L81 | Horizontal slicing (contracts, 2 translators, validator, read generator, write generator, executor, wiring) with no Decision. | User choice: (a) a dated Decision accepting component slicing (reasons: cross-epic unblocking, parallel work, golden-verifiable); or (b) re-slice into contracts / read path end to end / write path end to end. Option (b) renumbers references in R3–R6 and in the 8 packs. |
| major | All 8 stories | Not EARS: 128 missing-pattern and 6 multiple-`shall` warnings, all real. Story 7 L39–45 puts a six-step classification in one clause. Epic Note L82 says the criteria are "Given/When/Then". | Rewrite as atomic EARS. |
| major | All 8 stories | No risk reasons; seven `risk: high` stories name no extra check. | Add both. |
| minor | `epic-gw-core-pipeline.md` L88 | "story 6 blocks each pack's Write SQL"; the index and the packs say stories 6 **and 7**. | Fix the Note. |
| minor | `epic-gw-core-pipeline.md` L21, L38–45, L53–58 | Design detail in the epic (interface names, library versions). No IF…THEN epic REQs. REQ-01 bundles four deliverables. | Move the detail to 13; add failure REQs (registry not available, write limit, timeout); split REQ-01. |
| minor | `story-translate-graphql-to-queryir.md` L86 vs `story-run-pipeline-end-to-end-with-fake-pack.md` L56, L125 | Two different golden roots. | One root, kept in 13 §Testing at the seams. |

#### R3 `epic-gw-r3-connections`: ❌ fails

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | B5–B7 above | P5. | See B5–B7. |
| blocker | `tickets/story-connections-page.md` L43 | The row expects ✅ `Connected` with the version right after test → save. Nothing writes it: story 1 saves nothing, and story 2 stores `never-tested`. The row cannot pass. | After save expect ⚪ `Not tested`; Retest turns it ✅. Or record a Decision that the stepper retests after the save. |
| major | `tickets/story-test-connection-string.md` AC1-14, Notes L156 ↔ `epic-gw-dialect-firebird/tickets/story-connect-firebird.md` L194 | Cross-epic wait cycle: R3 story 1 waits on Connect to Firebird for AC1-14, and Connect to Firebird waits on R3 story 1. AC1-14 duplicates CF-13. | R3 story 1 completes on the fake pack; drop AC1-14 and point to CF-13; update epic Notes L85. |
| major | `story-connect-firebird.md` L130 (CF-13) vs R3 story 1 and 01 | `"fetchFirst"`/`"orExpanded"` vs kebab-case `"fetch-first"`/`"or-expanded"`. | Use kebab-case in CF-13. |
| major | `tickets/story-test-connection-string.md` Notes L156, epic Notes L85 | Missing waits on core story 7 (`FakeDbConnection`) and core story 8 (`FakeDialectPack`). | List them in the epic and story Notes and in the spine (A4). |
| major | `story-test-connection-string.md` | Second spec: 158 lines, a C# contract block, a sequence diagram, a test plan with paths, and 17 G/W/T rows beside a separate Verification table. | Move the contract and diagram to 01 "API contract" and the test plan to the build plan. |
| major | Epic, `tickets.toml` stories 1–5 | Slicing: stories 1–4 are API layers and story 5 is the only screen story. That contradicts N3 (vertical, UI-first), and no Decision accepts it. | Re-slice into journeys (connect and save with the stepper; find; environment and policy; recover), or record a dated Decision. |
| major | `tickets/story-save-and-manage-connections.md` | REQ-03 replace lacks a happy-path row (new key, `Reachable` unknown, pool cleared), a 428 row, pool and cache invalidation on delete, and Retest storing `server_version`/capabilities. | Add the clauses and rows. |
| major | `story-test-connection-string.md` L28 ↔ `story-save-and-manage-connections.md` | No story stores the `Complete`d connection string. This breaks MySQL/MariaDB later. | `Open question:` in epic Notes; settle by Decision (possible new scope S2). |
| major | `tickets/story-recover-unreadable-credentials.md`, `tickets.toml` entry 6 | `after = [2]`, but the console clause needs the story 5 page, and both edit the same row. | `after = [2, 5]`. |
| major | Epic REQ-07, `story-connections-page.md` | No rows for edit, delete, search `q` or the Design clause. The policy form (08 L94) is built by no story, so REQ-05 has no console surface. | Add the rows; decide on the policy form (S1). |
| minor | Epic Notes L84, L86; story 1 L155 | Stale: `refined: false`, "14 G/W/T cases" (now 17), "requested change … not edited here" (resolved). | Mark resolved or superseded. |
| minor | Epic REQ-07 L42; `story-connections-page.md` L20 | Cites "decision L"; it should be N3. | Fix. |
| minor | `story-save-and-manage-connections.md` L24 | Stores `never-analyzed`, but the `Analyzed` condition arrives in R4. | Write `Reachable never-tested`; note the R4 addition. |
| minor | Epic Notes; `tickets.toml` entry 2 verify | Retest on Firebird needs Connect to Firebird, but story 2 does not list that wait. | Add the wait, or verify on the fake pack. |
| minor | `story-recover-unreadable-credentials.md`, `story-search-filter-page-connections.md` | No rows for canary reset, search text updated on replace/delete, or `filter-invalid`. | Add the rows. |

#### R4 `epic-gw-r4-schema-and-monitoring`: ❌ fails (local fixes)

No P5 conflict. The REQ-01 gap is explained (P1). The 8 stories are split by layer (API 3/4 → UI 5; engine 6 → page 7) with no Decision.

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | `tickets/story-generate-sdl-and-csdl.md` L10, `tickets.toml` entry 2 | `after: []`, but AC2-4, AC2-5 and AC2-17 patch annotations (story 4) and AC2-8 needs snapshot tables (story 3). Notes L178 admit it. The board shows the story ready. | `after = [4]`; state the handoff in stories 3 and 4. |
| blocker | `tickets/story-run-background-jobs.md` L54, L67, toml entry 6 verify | Verify uses the jobs PUT API, which story 7 delivers after story 6. | Verify through a store edit plus a reconciler signal, or move PUT into story 6. |
| blocker | `tickets/story-background-drift-and-stall-checks.md` L10, `story-background-health-check.md` L10, toml | Story 9 uses Run now (7) and Refresh schema (8) but has `after: [3, 6]`. Story 8 uses Run now but has `after: [6]`. | Story 9 `after = [3, 7, 8]`; story 8 `after = [7]`. |
| blocker | `story-background-drift-and-stall-checks.md` L20, L25, L45, L62 | "folded … by the gateway"; "this story keeps the fold"; a golden fingerprint query. This contradicts P1 (the pack folds inside `FingerprintAsync`) and the O3 addendum (no catalog SQL in R4). `live_fingerprint` storage is owned twice (story 3 L32). | The drift job calls `ISchemaReader.FingerprintAsync` and compares with the stored value. Drop the fold and the golden-query row. "keeps the comparison". |
| major | `story-run-background-jobs.md` L50 vs L24, L79 | The row expects one seeded job; REQ-07 and designs 12/00 seed four. | Expect four rows, with only `retention-cleanup` scheduled. |
| major | `story-run-background-jobs.md` L37, row 65 | The stale migration-lock clause duplicates R2 story 1 (collision). | Remove it; keep only the `Interrupt` before `Shutdown` clause. |
| major | `story-run-background-jobs.md` Notes | `risk: high` with no extra check. | Add one, e.g. a 24 h fake-clock soak. |
| major | Epic Notes L87, L90, L92, L93 | Stale after P1: "Stories 1 and 2 are planned (`refined: false`)", "R4 keeps … `IDialect`", "stories 1–4 for story 2", "Requested shared changes". | Mark superseded; L92 → "core 1–6 and 8 for story 2; core 1 for 3, 8, 9"; L93 → "Applied". |
| major | `story-generate-sdl-and-csdl.md` | Second spec (C# listing, route table, mermaid, test-plan paths); a 5-sentence Description; not EARS. | Move the design to 03/04/13; rewrite REQ-02 as EARS. |
| major | `story-annotate-tables-and-columns.md` L29; epic REQ-05 L40 | Annotation history listing (REQ-05, FR-11) has no clause or row; story 5's history popover depends on it. | Add the clause and a row. |
| major | Stories 3, 4, 8 | Failure clauses without rows: `statement-timeout`, `schema-drift` → `SchemaCurrent=false`, 428, `unknown-table`, 404 `annotation-version-not-found`, `credentials-unreadable`, `ClearPool` + retry, override PUT with a stale `If-Match`. | One I/O row per clause. |
| major | `story-annotate-tables-and-columns.md` L43 | "PATCH … on each release-1 store" implies PostgreSQL and SQL Server stores with no opt-in label (N4/O2). | "on SQLite; other stores in the Real-DB claims list". |
| major | Epic matrix, story `invariants` | INV-4 is bound to no story; INV-1 only by Done when. | Bind INV-4 to story 2 with a no-literals row; handle INV-1 per A10. |
| major | Epic slicing | Layered split; story 6 is a platform baseline with no user-visible outcome. | Merge 6 into 7 and fold the console parts into 3/4, or record a dated Decision. |
| major | `story-background-health-check.md` L20, row 49 | Firebird SQL and a Firebird real-DB row inside R4 (contradicts O3). | Use "the pack's `HealthCheckSql`"; move the row to the Firebird pack or the claims list. |
| minor | `story-generate-sdl-and-csdl.md` Notes L173, L175, L176 | `Assumption:` lines on a refined story; two are already resolved. | Mark resolved; get the user to confirm the rest as Decisions. |
| minor | Stories 3, 6, 8 Notes | Incomplete waits: story 3 misses core 1; story 6 misses R2 story 1; story 8 has none (needs R3 2 and 5, core 1, Firebird Connect). | Add "Waits on" lines. |
| minor | `story-analyze-schema-snapshot.md` L28, row 57 | "List runs" is tagged REQ-03; the epic assigns it to REQ-05. | Re-tag. |
| minor | Stories 3, 6 | The claims-list link targets the R7 epic, not the spike. | Point at `epic-gw-r7-mcp-and-remaining/tickets/spike-real-db-verification.md`. |
| minor | Stories 5, 7, 9 | Smaller gaps: story 7 cites `NFR-02` instead of `INV-2`, and `skipped-capacity` has no row; story 5 Design/`not-analyzed`/tree markers have no rows; story 9 "skip without snapshot" has no row. | Add the rows; cite INV-2. |

#### R5 `epic-gw-r5-query`: ⚠️ pass with findings

The REQ-01 gap is explained. 5 stories (protocol × API/UI) is defensible but not recorded.

| Severity | File | Problem | Fix |
|---|---|---|---|
| major | `tickets/story-read-through-graphql.md` L24, L27, L29, L30 | Ownership overlap (collision): dry run and `connection-id-missing`/`not-found` are owned by R4 story 2; `one-root-field-only`/`orderby-invalid` by core story 3. | "Surfaces … delivered by R4 story 2 / core story 3"; keep the rows as end-to-end checks. |
| major | `story-odata-playground.md` L121 ↔ `story-graphql-playground.md` | Story 6 assumes the page-size field, the headers panel and the production destructive style from story 4; story 4 does not define them. | Add those clauses and rows to story 4. |
| major | `tickets/story-page-with-keyset-cursors.md` | High risk, but no rows for `cursor-expired`, `cursor-column-type`, NULL normalization, or `hasNextPage` without a count. | Add the four rows. |
| major | Stories 2, 3 (high) and all others | No risk reasons and no extra check. | Add both. |
| major | `story-read-through-odata.md`, `story-odata-playground.md` | Second spec (C#/TS signatures, source paths, test plans); not EARS (L25–30). | Move the code to 04/08; split into EARS lines. |
| major | `story-read-through-odata.md` L151–155; `story-odata-playground.md` L119–121 | Unconfirmed `Assumption (judgment call …)` lines on refined stories. | Confirm with the user as dated Decisions. |
| minor | Epic L81, L82, L84, L85; `story-read-through-odata.md` L146 | Stale "stories 5–12 planned (`refined: false`)", "dialect read compiler". | Mark superseded; use "base generator with the dialect pack". |
| minor | Epic REQ-05 L40 | `$count` and key-addressed GET are in story 5 but not in REQ-05 or FR-17. | Add them to REQ-05 or record a Decision (S6). |
| minor | `story-read-through-odata.md` L134 | Verify claims a dry run that no AC tests. | Drop it or add an AC. |
| minor | `story-graphql-playground.md` | Editor SDL completion, "no validate button" and errors have no rows. | Add Playwright rows. |
| minor | R5 stories 2, 4 | Not stated that R6 stories 1 and 4 extend them; 08 is missing from References. | Add both. |

#### R6 `epic-gw-r6-mutations`: ❌ fails (P5)

The REQ-03 gap is explained. Slicing is fine (GraphQL endpoint, OData endpoint, playground).

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | B8–B11 above | P5. | See B8–B11. |
| major | All 3 stories | Second spec (Owned contracts, paths, test plans); not EARS (story 1 L25–31, story 2 L27–33, story 4 L26). | As A8. |
| major | `story-graphql-create-update-delete.md` L145; `story-odata-key-writes.md` L134, L136, L137; `story-playground-mutation-confirm.md` L121–123; epic L81 | Unconfirmed assumptions drive acceptance: no idempotency key, dry-run preflight before the production confirm, Dry run re-checked after a write, `If-None-Match` → 412, Decimal number vs string. L134 says "Resolved" but is labelled Assumption. | Confirm as dated Decisions; list them in epic Notes until confirmed. |
| major | Epic L74, L77, L79, L80; story 1 L140; story 2 L128 | Stale: "Gap to refine before start (2026-12-12)", "reuse … dialect compilers … from R5", "stay `refined: false`". | Close or mark superseded. |
| minor | Epic REQ-02 L38; `story-odata-key-writes.md` L34, AC2-12 | Dry run on OData writes is missing from REQ-02; POST and PATCH dry-run rows are missing. | Add them. |
| minor | Story 1 L26; story 2 L27 | The supplied `0` key behaviour is stated as an endpoint requirement with no row (it is pack behaviour). | Reference the MySQL/MariaDB Write SQL stories instead. |
| minor | `story-odata-key-writes.md` L136 | The `UseAffectedRows=false` handoff is missing from MariaDB Connect. | Add it to MariaDB Connect, or point to the shared builder. |
| minor | Epic L82 | The waits list omits R4 story 2 and R5 stories 4 and 6. | Add them. |

#### R7 `epic-gw-r7-mcp-and-remaining`: ❌ fails (P5 and a missing prerequisite)

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | B12, B13 above | P5. | See B12, B13. |
| blocker | `tickets/story-verify-flagged-store-providers.md` L10, toml L67, epic L80 | `after: []`, but the golden DDL includes `R7_Mcp` from story 1 and the R2–R4 migrations. Epic L80: "stories 5 and 6 can start at any time". | `after = [1]`; Notes name the R2–R4 migration waits. |
| major | `tickets/spike-real-db-verification.md` L12, toml L82 | `hitl: false`, but every run needs DevOps to provide an environment and the user to designate the test. `next` lists it as ready for unattended builds. | `hitl: true` in both. |
| major | `spike-real-db-verification.md` | Not in the spike-template shape: no question, no Approach, no numbered criteria with `Verify:`, no sign-off owner, no "source story done first" rule. HARD RULE conformance is otherwise good: no environment setup, mandatory cleanup with an evidence query per row; 72 claims in O1 order; no Oracle claims; no SQL Safety section. | Add a question, an Approach, criteria 1–4 and an exit. |
| major | `story-verify-flagged-store-providers.md` L100, L102; epic Done when L57 | Verify depends on a designated real-DB run (AC5-8/9), but the epic says "every Verify passes in CI". | Make Verify CI-only and move AC5-8/9 to the spike; or `hitl: true`. |
| major | `story-issue-and-revoke-mcp-keys.md` L27, AC1-4 L87 vs 07 and the 10 registry | Re-revoke: the story returns 204; 07 and 10 return 404 `mcp-key-not-found`. | Get a user decision; align. |
| major | `story-mcp-install-page.md` L24, L29, AC4-2, AC4-6, L131 vs 00 L17 and 07 | Unset `RDBMS_PUBLIC_URL`: the story returns null and asks for a URL; 00 and 07 fall back to the request host. | Get a user decision; align. |
| major | Stories 1–5 | Second spec. Some contracts exist only in stories (story 2 tool schemas, story 4 `McpInfoDto` and recipes). | Move them to 07/00. |
| major | Stories 1–5 and the spike | Not atomic EARS (bundled responses; lines with no `shall`). | Rewrite. |
| major | `story-mcp-execute-under-system-mode.md` | INV-3 is not proven: no `pageSize: 1001` → `page-size-exceeded` AC. | Add the AC and the row. |
| minor | Epic L82, L83; story 5 L119; stories 1, 2, 4 Notes | Stale "refined: false while story 6 is open", "66 claims … 6 SQL Safety", "requested change … not edited here". | Collapse into one dated line, or delete. |
| minor | Spike L121, L300, L302, L304, L101; SA-RDB-5 L113 | "dialect stories still name 18 first" (they say 19); `IdentityZeroGenerates`; "story 5 fixes no version"; SA LIKE > 126 bytes "passed through" (SA read now returns `query-too-complex`). | Delete or correct. |
| minor | Epic L35 | The PRD trace omits FR-02, FR-11, NFR-02, NFR-03, NFR-13. | Add them. |
| minor | Epic matrix, stories 2, 3, 5, spike | INV-1 has no owner; INV-2 and INV-4 rows are missing. | Add them. |
| minor | Epic Notes | Key management is API-only in story 1; its screen arrives in story 4. | Record a Decision or move AC4-8/9 to story 1. |
| minor | `story-issue-and-revoke-mcp-keys.md` L29 vs 00 L262 | Cache key: by id vs by secret hash. | Align. |
| minor | Epic Boundaries | No `Touch point:` lines (R2 mode, R3 environment and policy, R4 dry run and annotations, R5/R6 pipeline). | Add them. |
| minor | Spike RD-SS-ID-2 | The test user has no server-principal evidence query. | `CREATE USER … WITHOUT LOGIN`, or add a `sys.server_principals` query. |
| minor | Story 3 L84–85 | AC3-13 comes before AC3-12. | Reorder. |
| minor | All 6 tickets | No risk reasons; story 3 (agent writes on production) may deserve `high`. | Add the reasons; the user decides the level. |

#### Firebird `epic-gw-dialect-firebird` (O1-1): ❌ fails

The four pack-part stories are justified by P1, and the 6→1→7→8 chain is real. These are the heaviest stories (20–28 KB) and act as second specs.

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | B14 above | P5. | See B14. |
| blocker | `story-connect-firebird.md` L114, L194; `story-analyze-firebird.md` L124, L263; epic Notes | Connect and Analyze verify on the core story 7 doubles but wait only on core story 1. | Add a core story 7 wait (A4). |
| major | All 4 epics' Done when L59 + Notes L81 (Firebird, SA, PG; MySQL, MariaDB, SQL Server, 2008 likewise) | Done when requires a console journey (connect, analyze, page in GraphQL and OData, write through the playground). No story proves it per pack, and the waits omit R5 stories 2/4/5/6 and R6 stories 1/2/4. | Firebird: cite the R3–R6 Playwright acceptance that runs on it. Other packs: add one console row to the Write SQL story, or drop the bullet (S4). Add the waits. |
| major | All 4 stories | Not EARS; "Owned contracts" with `gateway/src` paths; test-plan paths. | As A8. |
| minor | `story-connect-firebird.md` L165 | "timeout helper" is stale (now the `SqlStateOf` fallback). | Fix. |
| minor | `story-analyze-firebird.md` L88, L192 | `FirebirdCatalogSql.Version` and "10 goldens" are stale. | Remove; 9 goldens. |
| minor | `story-read-sql-firebird.md` L216–218 | "Decision (judgment call)", "Open item" are not template markers. | Use `Assumption:` / `Open question:`. |
| minor | `story-connect-firebird.md` L195 | Evidence links into `research-sql-safety/` (deferred plan). | Cite the gateway digest, or mark it historical. |
| minor | Epic REQ-04, matrix, Notes C-1…C-19 | Design detail in the epic. | Point to the dialect design. |

#### SAP SQL Anywhere `epic-gw-dialect-sql-anywhere` (O1-2): ❌ fails

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | B14 above | P5 (the write story). `story-analyze-sql-anywhere.md` is clean; its "1000000" is an autoincrement seed. | See B14. |
| blocker | `story-analyze-sql-anywhere.md` L102, L167; epic Notes | Missing wait on the core story 7 doubles. | Add it. |
| major | `epic-gw-dialect-sql-anywhere.md` L43 | REQ-04 says "one … DML statement per request"; the story emits one `INSERT` per row plus `@@identity` and a read-back. | "shall make the core base generator emit parameterized DML with its returned-row strategy". |
| major | `story-connect-sql-anywhere.md` L50 | REQ-01 Pool (`ClearPool`) has no row. | Add a row. |
| major | All 4 stories | Second spec; not EARS; mini-spec entries. | As A8/A9. |
| minor | Epic L83–84; read L159–160; write L157–158 | "Decision (judgment call)" markers. | `Assumption:` until confirmed. |
| minor | `story-connect-sql-anywhere.md` L116 | `research-sql-safety` evidence link. | As Firebird. |
| minor | Write story L126, L156 vs PG L115 | The idempotency owner is inconsistent across the packs (R6 vs core story 6). | Name one owner. |

#### PostgreSQL `epic-gw-dialect-postgresql` (O1-3): ❌ fails

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | B14 above | P5. | See B14. |
| blocker | `story-connect-postgresql.md` L51, L96; `story-analyze-postgresql.md` L34, L110 | Missing wait on the core story 7 doubles. | Add it. |
| blocker | `story-write-sql-postgresql.md` L94 (AC8-4) | Expects `AffectedRows 0` for a `DO NOTHING` conflict; P1 and core story 7 normalize upsert counts to 1. | Expect `AffectedRows 1`. |
| major | `tickets.toml` L7; `story-connect-postgresql.md` L94 | "PostgreSQL 18 first" (P3 U3 says 19 first); the note says "keeps id 3 … moved to R3 story 1" (the id is 6, and the content moved to the Firebird pack). | Fix both. |
| major | Epic L79, L84/L86 | "the others stay `refined: false`" is stale; the P3 note appears twice. | Fix; merge. |
| major | Epic L43; `tickets.toml` L49; write story L20 | "one … DML statement per request" contradicts the `DO NOTHING` + read-back form. | As SQL Anywhere. |
| minor | `story-analyze-postgresql.md` L110 | "R4 story 2 … not yet refined" is stale. | Remove. |
| minor | Analyze L103–105, read L137–139, write L145–148 | Non-template markers. | As above. |

#### MySQL `epic-gw-dialect-mysql` (O1-4): ⚠️ pass with findings

| Severity | File | Problem | Fix |
|---|---|---|---|
| major | `story-analyze-mysql.md` L115, `story-read-sql-mysql.md` L136, `story-write-sql-mysql.md` L131 (and MariaDB analyze L96, read L94, write L105) | The cleanup evidence query `LIKE 'gw\_rdb\_…'` does not escape under `NO_BACKSLASH_ESCAPES`, so it can report 0 while tables remain. That makes the cleanup evidence false (HARD RULE). The R7 spike L303 records the fix, but the stories lack it. | Use `LIKE 'gw\|_rdb\|_<runId>\|_%' ESCAPE '\|'`. The `NO_BACKSLASH_ESCAPES` case runs only on a DevOps-configured server and never changes `sql_mode`. |
| major | All 4 stories; epic REQ-01…04 | Second spec; not EARS; no epic IF…THEN REQs. | As A8. |
| minor | Write L117 (also MariaDB L92, SQL Server L129) | INV-3 is redefined as "no write without a `Where`". | Cite V10 as a core rule, not INV-3. |
| minor | Analyze, Read, Write | The MariaDB reuse handoff is stated only in code comments. | One Notes sentence per story. |
| minor | Epic L82, L84 | Design detail in Notes. | Link instead. |

#### MariaDB `epic-gw-dialect-mariadb` (O1-5): ⚠️ pass with findings

Lean delta stories. The wait on MySQL is correctly named.

| Severity | File | Problem | Fix |
|---|---|---|---|
| major | Cleanup query (as MySQL) | Same escape defect. | Same fix. |
| minor | `story-connect-mariadb.md` L73, L80 vs L55 | Version `11.8.2` vs CA-1 `12.3.2`. | Align on 12.3.2. |
| minor | Connect story | `UseAffectedRows=false` handoff missing (see R6). | Add it. |

#### SQL Server 2012+ `epic-gw-dialect-sql-server` (O1-6): ❌ fails (P5)

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | B15 above | The derived-table insert over 1,000 rows. | See B15. |
| major | Epic L79 | "the others stay `refined: false`" is stale. | Fix. |
| major | Stories | Code blocks inside Requirements ("REQ-0x — Members"); write L51–57 have no `shall`. | As A8. |
| minor | `story-read-sql-sql-server.md` REQ-03, AC7-3 vs the 2008 read story | Both own the `V2008` variant (2008 scope built in slot 6). Connect has no rule for major version 10 before the 2008 Connect story. | One owner; an interim rule (`server-version-unsupported` until 2008 Connect ships). |
| minor | Epic L83 | Design detail in Notes. | Link instead. |

#### SQL Server 2008 `epic-gw-dialect-sql-server-2008` (O1-8, last): ❌ fails (inherits P5)

Thin delta stories. The wait on 2012+ is correct. Test policy is compliant and nothing blocks on the missing environment.

| Severity | File | Problem | Fix |
|---|---|---|---|
| blocker | B15 above | P5. | See B15. |
| major | Epic L79 | Stale "refined: false". | Fix. |
| minor | `story-analyze-sql-server-2008.md` L36, L46 | "seven" catalog texts; there are six. | "six". |
| minor | `story-connect-sql-server-2008.md` L64 | "simply waits for DevOps" reads as blocking. The driver matrix is wider than the tested row. | "the real-DB case waits; the story is done on mocked-driver evidence"; align the matrix. |

#### Oracle `epic-gw-dialect-oracle`: ✅ confirmed placeholder

The epic and all 4 stories are `refined: false` and marked "Ignored for now by user decision O1". Oracle is in no other epic's Done when, and no cross-epic wait schedules it. Two minor items: the stale P5 text in the write story L71 (B16), and epic L78 "Only story 6 keeps its earlier refinement state" (Connect is `refined: false` too; say all four are unrefined).

## Possible new scope: needs user decision

None of these was added to any ticket.

| # | Question | Where it came from |
|---|---|---|
| S1 | Build the console connection policy form in R3 (P5 fields only), or defer it with a Decision? | 08 L94 places it in R3; no R3 REQ owns it. |
| S2 | Which story stores the `Complete`d connection string? (Retest re-stores it, or every data-plane open calls `Complete`.) | R3 stories 1 and 2; design 13 L128. |
| S3 | After P5, is a policy PATCH that still sends `maxInsertRows`/`maxAffectedRows` rejected or ignored? Does `write-limit-exceeded` keep its `limit`/`affected` payload? | R3 story 3; R6; registry 10. |
| S4 | A per-pack console end-to-end Playwright run for each non-reference pack, or drop that Done-when bullet? | All pack epics, Done when bullet 2. |
| S5 | Move the scripted ADO.NET doubles (`FakeDbConnection`, `FakeTargetConnectionFactory`) from core story 7 into core story 1, so Connect and Analyze wait only on core 1? | Firebird, SQL Anywhere, PostgreSQL Connect and Analyze; R3 story 1. |
| S6 | Are OData `$count` and key-addressed GET in R5 scope? | Design 04 and R5 story 5; absent from FR-17 and REQ-05. |
| S7 | An idempotency key for retried `createX` / OData POST? (Currently an unconfirmed assumption: none in v1.) | Core story 6 L162; R6 stories. |
| S8 | A registry code for "the pack has not shipped Analyze yet"? | Core story 1 L485; R4 story 3. |

## Recommended next steps

1. **Record P5** in the spine and the PRD (A1), then in designs 01/02/07/08/10/13 (A2). Owner: the architect in a fresh chat.
2. **Fix the P5 blockers** in the stories (B1–B15) and the 10 missing in-epic `after` links plus the missing cross-epic waits. This is a REPLAN pass through the product owner.
3. **Decide the board shape** (A3): put the 16 epics under one initiative so the board itself carries R1→R7 and O1.
4. **Decide the slicing** in core, R3 and R4: accept the layered splits with a dated Decision, or re-slice.
5. **Do the altitude clean-up** (A8, A9), epic by epic, before each epic starts. It does not block R1 story 1.

## Evidence

- Board: `tickets.py status`, `next` and `trace` were run on each of the 16 folders with `uv run /config/.agents/skills/bmod-method/scripts/tickets.py --project-root /config/feats/sql-safety`. Every exit code was 0.
- Lint: `spec_lint.py` was run on each folder (advisory).
- Cross-epic `after` behaviour was tested on a scratch copy outside the repository, then deleted.
- Content checks: seven fresh-context validators read every file in their assigned epics, together with the PRD, the spine and the cited designs. Several blockers were spot-checked against the files: R4 story 9 "folded by the gateway"; SQL Server `MaxValuesRows = 1000` and AC8-1; PostgreSQL AC8-4 `AffectedRows 0`; spike `hitl: false`.
- Setup note: the renderer reported that module `method` has unanswered setup questions (`repo_topology`) and that `_bmad/method/scripts/` is missing. The vendored scripts under `/config/.agents/skills/bmod-method/scripts/` were used instead, as instructed. `bmad setup` was not run.
