# Digest r4-1: how mature products model connection health

**Answer first.** Mature products do not use one status enum. They keep several independent dimensions (setup/credentials, activity, freshness, schema), each with a machine reason and a human message, and derive a short summary for lists. Unknown is a first-class value. Schema drift is detected by comparing a fresh discovery with the stored schema, then the UI offers a review/refresh action. These findings drove the per-connection **conditions** design in [01-connections](../../arch-data-gateway/detail-design/01-connections.md#connection-health-conditions-decision-2026-12-12).

Retrieved 2026-12-12.

| # | Source | Finding | Design consequence |
|---|---|---|---|
| 1 | Kubernetes API conventions, `contributors/devel/sig-architecture/api-conventions.md` (master, retrieved 2026-12-12) https://github.com/kubernetes/community/blob/master/contributors/devel/sig-architecture/api-conventions.md | Condition = `type`, `status` (True/False/Unknown), `reason` (required, programmatic), `message`, `lastTransitionTime`, `observedGeneration`. "The absence of a condition should be interpreted the same as `Unknown`." "Conditions are observations and not, themselves, state machines." Recommends a top-level summary condition (`Ready`) | Per-dimension conditions with reason code + message + `lastTransitionAt`; missing = unknown; overall health is a derived summary, not a stored state machine |
| 2 | Fivetran REST API, Connection details https://fivetran.com/docs/rest-api/api-reference/connections/connection-details | Separate fields: `setup_state` (incomplete/connected/broken), `sync_state` (scheduled/syncing/paused/rescheduled), `update_state` (on_schedule/delayed), plus `tasks[]` (code, message e.g. "Reconnect", details) for required user actions and `warnings[]` (same shape) for non-blocking issues | Split blocking problems (failing) from warnings (degraded); each problem carries a code and a recommended action label |
| 3 | Airbyte, Schema change management https://docs.airbyte.com/platform/using-airbyte/schema-change-management | Schema is checked before each sync (Cloud at most every 15 min, self-managed at most every 24 h) and manually via "Refresh source schema"; breaking (PK/cursor removed) vs non-breaking (columns/streams added/removed, type changes); blue vs red icon on Schema tab; "Review changes" dialog | Drift is detected on discovery (our analyze: hash + diff vs current snapshot) and on demand; show the diff and offer Re-analyze; no background scheduler needed for a single-instance gateway |
| 4 | Airbyte, Review connection status https://docs.airbyte.com/platform/cloud/managing-airbyte-cloud/review-connection-status | List status Healthy / Failed / Running / Paused / Queued from the most recent sync; for configuration errors "re-test and save the source"; per-stream "Refresh stream" | Last analyze outcome is its own dimension (Analyzed); Retest is the action for connectivity failures |
| 5 | Grafana plugin SDK `backend/diagnostics.go` (main, retrieved 2026-12-12) https://github.com/grafana/grafana-plugin-sdk-go/blob/main/backend/diagnostics.go (lines ~36-44 HealthStatus Unknown/Ok/Error; ~106-118 CheckHealthResult Status, Message, JSONDetails, ErrorSource) | Data-source health check is on demand ("Save & test"), returns status + message + details; Unknown is the zero value | Reachability is set by explicit retest, not polling; zero value is unknown |
| 6 | Azure Resource Health overview (updated 2026-09-22) https://learn.microsoft.com/en-us/azure/service-health/resource-health-overview | Available / Unavailable / Degraded / Unknown; Unknown = "doesn't have information about the resource for more than 10 minutes"; "Recently resolved" note; "Diagnose and solve problems" action | Four-value summary (healthy/failing/degraded/unknown); staleness shown as age of last check, not a separate stored state |

Not verified: Hightouch/Census (not fetched, tool budget); how Airbyte computes the schema comparison (the page does not say).

## Extracted model

| Aspect | Common pattern | Evidence |
|---|---|---|
| Dimensions | Setup/credentials, reachability/activity, freshness, schema | 1, 2, 3 |
| Summary | Derived from dimensions with fixed precedence; blocking > warning > unknown > ok | 1, 2, 6 |
| Unknown/stale | Explicit Unknown; absence = Unknown; age of last observation shown | 1, 5, 6 |
| Timestamps | `lastTransitionTime` per dimension; last check time | 1, 2 |
| Drift | Compare fresh discovery with stored schema; diff shown; manual refresh | 3 |
| Actions | Reconnect/re-enter, retest, refresh schema, review changes | 2, 3, 4, 6 |
