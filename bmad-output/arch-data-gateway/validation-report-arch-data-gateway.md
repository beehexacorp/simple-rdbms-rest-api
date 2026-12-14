# Validate (read-only) — arch-data-gateway.md against arch-spine, 2026-12-14

Status: findings applied 2026-12-14 (see the [decision log](arch-data-gateway.md#decisions-log) / r13–r14).

Verdict: the spine and its companions are buildable and mostly consistent with the settled decisions P1–P4, O1, O2. Two contract drifts can make independent builders diverge: the write limit still follows the superseded P4 per-connection caps instead of P5, and the SQL Server upsert form is `MERGE` in AD-14 but "never `MERGE`" everywhere else.

Top fixes:
1. Rewrite every write-cap spot to P5: one fixed 1,000-row write limit; no policy fields; no 10,000 ceiling; caps and ceiling listed as deferred.
2. AD-14: replace "upsert uses `MERGE`" with the `UPDLOCK, SERIALIZABLE` + `INSERT … WHERE NOT EXISTS` form; fix docs/gateway/README.md "SQL Server `MERGE`".
3. Upsert with an omitted identity key: 02 and 03 refuse it (`validation-failed`), but P3 says an omitted key is generated in insert and upsert.

## Findings by dimension

| # | Dimension | Severity | Location | Problem | Fix |
|---|---|---|---|---|---|
| 1 | 3 Enforceable contracts | major | spine decisions log P4 row; AI boundaries "Breakers"; Cross-cutting conventions "Limits"; AD-25 | Per-connection `maxInsertRows`/`maxAffectedRows`, ceiling 10,000 (superseded by P5) | Add P5 row; AD-25 gains "write rows ≤ 1,000 per request"; remove policy fields; add deferral row |
| 2 | 3 | major | 01 policy table (l.20), "Policy limits (Decision P4)" (l.162–171), example JSON (l.244), Notes (l.292) | Same | Remove the two policy fields and the ceiling; point to AD-25 |
| 3 | 3 | major | 02 validator rule (l.56), upsert guards (l.144), Execution "Affected-row cap" (l.155), Notes (l.170) | Same | Validator: insert rows > 1,000; executor: affected > 1,000 → rollback; constant, not policy |
| 4 | 3 | major | 13 step table (l.65, l.67), Notes P4 table (l.289–291) | `ConnectionPolicy.MaxInsertRows/MaxAffectedRows`, ctor guard 1..10,000 | Replace with one core constant (for example `Limits.MaxWriteRows = 1000`) |
| 5 | 3 | major | 07 (l.107, l.123, l.132, l.179); 08 Notes (l.231, policy form); 10 UpdatePolicy (l.34), Limits (l.68), registry `write-limit-exceeded` (l.145), Notes (l.174) | Same | Same rule; drop the policy form fields and PATCH validation; registry text "over the 1,000-row write limit" |
| 6 | 4 Reality | major | spine AD-14; decisions log O1 row (Firebird "/ `MERGE`") | AD-14 says 2008 upsert uses `MERGE`; 13, 01, 03, sql-server.md, sql-server-2008.md, PRD FR-35/36 say no `MERGE`; the 2008 guard test bans `MERGE` | AD-14: "upsert uses `UPDATE … WITH (UPDLOCK, SERIALIZABLE)` then `INSERT … SELECT … WHERE NOT EXISTS`; never `MERGE`" |
| 7 | 2 Invariant alignment | major | 02 upsert guards (l.144); 03 upsert rules (l.108–117) | "Missing PK column (identity included) → `validation-failed`" contradicts P3 "omitted key is generated … insert and upsert" (spine P3 row, 13 Notes, 02 Notes l.169) | Omitted single-column identity PK in upsert → render the Insert form (database generates the key); keep `validation-failed` for a missing non-identity PK. Or record that P3 for upsert covers only the supplied key (user call) |
| 8 | 3 | major | spine Container view diagram (l.156–157), module table (l.178–180) | Names `beehexa.graphql.query_parser` / `beehexa.odata.query_parser` / `beehexa.rdbms.dialects.{…,pg,…,oracle}`; 09 and 13 Notes say projects are `Beehexa.Rdbms.GraphQL`, `Beehexa.Rdbms.OData`, `Beehexa.Rdbms.Dialects.*` (.Oracle only when brought back) | Use the 09 project names; drop `oracle` from the active list |
| 9 | 5 Scope | minor | 13 dialect table (l.181), mysql.md (l.139, 151, 155), mariadb.md (l.111) | `SuppliedKeyQuery` `IF(@p0, @p0, LAST_INSERT_ID())` (accepted, P5): under `NO_AUTO_VALUE_ON_ZERO` a stored `0` returns the previous row's `LAST_INSERT_ID()` in a multi-row request; RDB-MY-5 covers only the default `sql_mode` | Add a golden plus a Real-DB claim for `NO_AUTO_VALUE_ON_ZERO`; if confirmed, guard the branch: `IF(@p0 IS NOT NULL AND (@p0 <> 0 OR FIND_IN_SET('NO_AUTO_VALUE_ON_ZERO', @@SESSION.sql_mode) > 0), @p0, LAST_INSERT_ID())` |
| 10 | 2 | minor | spine Context and goals | "Measure (Assumption until a PRD sets bounds)"; the PRD now exists with NFR bounds; no OKR-N | Map G0–G6 to FR/NFR IDs; remove "Assumption" |
| 11 | 6 Clarity | minor | spine Invariants table | AD rows not ascending; no separate `Rule`; `Binds` names detail docs, not epics; P1 base generator and P3 identity rule only in the decisions log | Sort AD-1..AD-26; add AD-27 (own base `SqlGenerator`, P1) and AD-28 (identity keys, P3); Binds = epics |
| 12 | 5 | minor | spine | No Contract index or Capability map (template sections); README partly covers it | Add a pointer table: registry (10), list contract (11), neutral contracts (13 / core story 1), dialect pack table (13) |
| 13 | 3 | minor | 02 Execution "Timeout" (l.157); spine Timeouts | `CommandTimeout = policy.timeoutSeconds`; 13 Notes say `CommandTimeout` is advisory and the budget token is authoritative | Align on 13 |
| 14 | 5 | minor | postgresql.md Open items | `DEFERRABLE` PK upsert item has owner "—" | Name the owner story |

Outside the architecture folder (route to PM/PO, not this spine): PRD FR-10, NFR-03; docs/gateway/README.md l.7 (caps and ceiling) and l.66 (SQL Server `MERGE`); tickets with the caps: core stories 1 (l.219–220 `WriteRowsCeiling = 10_000`, l.507), 2, 6, 7, epic-gw-core-pipeline, R3 epic + story-set-environment-and-policy, R6 epic + 2 stories, R7 epic + story-mcp-execute-under-system-mode, Write SQL stories of Firebird, SQL Anywhere, PostgreSQL (and the Oracle placeholder).

Done when: structural check clean (0 open markers, 0 placeholders, all relative links and anchors resolve); AD/OKR verification thin (no OKR-N in PRD); deferred decisions list lacks the P5 deferral.
