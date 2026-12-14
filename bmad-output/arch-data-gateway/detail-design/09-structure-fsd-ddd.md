# 09 — Monorepo, FSD + DDD structure and documentation layout

**Answer first.** The gateway backend, the BFF and the console frontend live in the `simple-rdbms-rest-api` repository beside the legacy service (decision 2026-12-12, OQ-4 closed). The legacy project under `src/SimpleRDBMSRestfulAPI` is not touched. Both backend and frontend are organized by **DDD bounded contexts** and **FSD capability slices** (decision 2026-12-12). Backend endpoints are **Minimal APIs returning `TypedResults`**. The repository `README.MD` is a functional landing page with a table index into `docs/`, which follows the same context → feature → capability route.

## Bounded contexts

| Context | Owns (model and rules) | Main terms | Detail |
|---|---|---|---|
| System Administration | System store provider, key ring and canary, runtime settings, background jobs (definitions, overrides, runs); the system mode is roadmap (Decision Z2) | system store, data dir, key ring, canary, setting, job, job run (system mode: roadmap) | [00](00-system-store-and-bootstrap.md), [12](12-background-jobs.md) |
| Connection Management | Target connections: secret, dialect, version, capabilities, policy, health conditions, check overrides; the environment is roadmap (Decision Z2) | connection, policy, capability, condition, health (environment: roadmap) | [01](01-connections.md) |
| Schema Catalog | Analyze runs, schema snapshots and annotations; SDL/CSDL projections | analyze run, snapshot, table, column, annotation, hidden flag | [06](06-analyze-and-annotations.md) |
| Data Access | QueryIR, GraphQL and OData parsing, dialect compilation, cursor pagination, execution | QueryIR, filter, orderBy, cursor, page, mutation | [02](02-query-ir-and-dialects.md), [03](03-graphql.md), [04](04-odata.md), [05](05-cursor-pagination.md) |
| Agent Access — roadmap, not in this plan (Decision Z2) | MCP tools, MCP API keys, execution rule | tool, API key, executable | [07](07-mcp.md) |
| Console (consumer) | No business rules; renders and calls the contexts above | page, widget | [08](08-bff-and-client.md) |

```mermaid
flowchart LR
  SA[System Administration] -->|key ring protector| CM[Connection Management]
  CM -->|decrypted connection, capabilities, policy| DA[Data Access]
  SC[Schema Catalog] -->|current snapshot + annotations| DA
  UI[Console] -.HTTP via BFF.-> SA & CM & SC & DA
  AA[Agent Access — roadmap, Decision Z2] -.same pipeline, caller=mcp.-> DA
  SA -.system mode, roadmap.-> AA
  CM -.connection id, environment, roadmap.-> AA
  SC -.schema, notes.-> AA
```

| Handoff | Provider → consumer | Contract | Rule owned by |
|---|---|---|---|
| Execute allowed? (roadmap, Decision Z2) | System Administration + Connection Management → Agent Access | `ISystemModeReader`, `IConnectionReader.Environment` | Agent Access (AD-20) |
| Open a target connection | Connection Management → Data Access | `IConnectionFactory.Open(connectionId)` (decrypt in-process) | Connection Management |
| Validate identifiers | Schema Catalog → Data Access | `ISnapshotProvider.Current(connectionId)` | Schema Catalog |

## Monorepo layout (decision 2026-12-12)

```
simple-rdbms-rest-api/
├── README.MD                         functional overview + docs index (no legacy content removed)
├── docs/                             see "Documentation layout" below
├── src/SimpleRDBMSRestfulAPI/        LEGACY .NET 8 service — untouched
├── dialect-parser/, sql-injections/  SQL Safety (separate plan for the SQL endpoints, Decision Z1) — untouched by this plan
├── gateway/
│   ├── Beehexa.Rdbms.Gateway.slnx
│   ├── Directory.Build.props         net10.0, nullable, warnings as errors
│   ├── Directory.Packages.props      central package versions (01, 00 stack tables)
│   ├── src/
│   │   ├── Beehexa.Rdbms.Gateway/            host (app layer): Program.cs, route groups, DI
│   │   ├── Beehexa.Rdbms.Core/               shared kernel: QueryIR, snapshot model, cursor codec, list contract
│   │   ├── Beehexa.Rdbms.GraphQL/            GraphQL translator on GraphQL-Parser 9.5.1 (formerly named package beehexa.graphql.query_parser; not published)
│   │   ├── Beehexa.Rdbms.OData/              OData translator on Microsoft.OData.Core 9.1.0 (formerly named package beehexa.odata.query_parser; not published)
│   │   ├── Beehexa.Rdbms.Dialects.Postgres/  … .Firebird (release 1, Decision Z3: PostgreSQL reference, then Firebird; dialect pack over the ADO.NET driver, no Dapper, Decision P2); roadmap packs .SqlAnywhere, .MySql, .MariaDb, .SqlServer arrive with their roadmap items; .Oracle only when the user brings Oracle back
│   │   ├── Beehexa.Rdbms.Store/              EF Core GatewayDbContext, entities config
│   │   └── Beehexa.Rdbms.Store.Migrations.{Sqlite,Postgres,SqlServer,Firebird}/   (.MySql is roadmap, Decision Z3)
│   └── tests/
│       ├── Beehexa.Rdbms.Testing/            test support: fixture snapshot, GoldenAssert, fake ISqlSyntax, FakeDialectPack, scripted ADO.NET doubles, GoldenSuite<TPack> (core pipeline epic)
│       ├── goldens/                          golden cases by folder: core/, fake/, then one folder per dialect pack
│       ├── Beehexa.Rdbms.Core.Tests/         unit + golden SQL
│       ├── Beehexa.Rdbms.Pipeline.Tests/     GraphQL/OData equivalence and golden suites through the pipeline
│       ├── Beehexa.Rdbms.Gateway.Tests/      WebApplicationFactory API tests
│       └── Beehexa.Rdbms.RealDb.Tests/       designated real-DB tests per dialect ([Trait("Category","RealDb")], skipped by default)
├── console/
│   ├── server/                       .NET 10 hexasync.bff, Dockerfile.bff
│   ├── src/                          Vue 3.5 FSD (below)
│   └── package.json
└── .github/workflows/gateway.yml, console.yml (path filters: gateway/**, console/**)
```

Testing follows the [spine testing policy](../arch-data-gateway.md#testing-policy-decisions-n4-and-o2): golden SQL with mocked drivers by default; real-DB tests only when designated (`[Trait("Category","RealDb")]`), with mandatory cleanup. Default CI runs `Core.Tests`, `Pipeline.Tests`, each pack's test project and `Gateway.Tests`; a `RealDb.Tests` test runs only against a DevOps-provided environment when the user designates it, and removes everything it created (Decision O2).

| Rule | Reason |
|---|---|
| No project reference from `gateway/` or `console/` to `src/SimpleRDBMSRestfulAPI` | C-1, AD-1 |
| Separate solution file and CI workflows with path filters | Legacy build and release unchanged |
| Two images: `rdbms-gateway` (from `gateway/`) and `rdbms-console` (from `console/`) | Deployment table in the spine |

## Backend FSD + DDD

FSD layers map to the .NET host as follows. Dependencies point downward only (app → features → domain → shared).

| FSD layer | Backend location | Contents |
|---|---|---|
| app | `Beehexa.Rdbms.Gateway/Program.cs`, `App/RouteGroups.cs` | One Kestrel port, `MapGroup` per plane (code-level separation only, decision 2026-12-12), ProblemDetails, DI composition |
| features (capability slices) | `Beehexa.Rdbms.Gateway/Features/<Context>/<Capability>/` | `<Capability>Endpoint.cs` (Minimal API, `TypedResults`), `<Capability>Handler.cs`, `Contracts.cs` (request/response records), validator |
| entities / domain | `Beehexa.Rdbms.Gateway/Domain/<Context>/` | Aggregates and value objects: `Connection`, `ConnectionCondition`, `AnalyzeRun`, `SchemaSnapshot`, `Annotation`, `Setting`, `JobDefinition`, `JobOverride`, `JobRun`; roadmap with MCP (Decision Z2): `ConnectionEnvironment`, `SystemMode`, `McpApiKey` |
| shared | `Beehexa.Rdbms.Core` + `Beehexa.Rdbms.Gateway/Shared/` | QueryIR, cursor codec, `ListQuery`/`Page<T>` ([11](11-system-entity-list-contract.md)), error codes, data-plane read cache ([00](00-system-store-and-bootstrap.md#data-plane-read-cache-nfr-13-decision-l)) |

```
Features/
  SystemAdministration/  GetHealth/ GetStore/ TestStore/ SaveStore/ Restart/ ListSettings/ UpdateSetting/   (GetSystemMode/ SetSystemMode/: roadmap, Z2)
                         ListJobs/ GetJob/ UpdateJob/ EnableJob/ DisableJob/ RunJobNow/ ListJobRuns/
                         (hosted: JobSchedulerHost, JobScheduleReconciler, JobGuard, RetentionCleanupJob)
  ConnectionManagement/  TestConnectionString/ ListConnections/ GetConnection/ CreateConnection/ ReplaceConnection/ DeleteConnection/ RetestConnection/ UpdatePolicy/   (SetEnvironment/: roadmap, Z2)
                         ListConnectionChecks/ PutCheckOverride/ DeleteCheckOverride/ (hosted: ConnectionHealthCheckJob)
  SchemaCatalog/         Analyze/ GetAnalyzeRun/ ListAnalyzeRuns/ ListSnapshots/ GetSchema/ ListAnnotations/ UpsertAnnotations/ DeleteAnnotation/ GetAnnotationHistory/ RevertAnnotation/ GetSdl/ GetCsdl/
                         (hosted: AnalyzeExecutor, SchemaDriftCheckJob, AnalyzeRunStallReaperJob)
  DataAccess/            GraphQL/ OData/ DryRunQuery/ (shared use case: X-Dry-Run; MCP rdbms_validate_query when MCP returns)
  AgentAccess/           roadmap, not in this plan (Decision Z2): ListMcpKeys/ IssueMcpKey/ RevokeMcpKey/ GetMcpInfo/ McpServer/ (tools)
```

Endpoint shape (every slice):

```csharp
public static class CreateConnectionEndpoint
{
    public static RouteGroupBuilder MapCreateConnection(this RouteGroupBuilder g)
    {
        g.MapPost("/connections", Handle).WithName("CreateConnection").WithTags("ConnectionManagement");
        return g;
    }

    static async Task<Results<Created<ConnectionDto>, ValidationProblem, ProblemHttpResult>> Handle(
        CreateConnectionRequest req, CreateConnectionHandler handler, CancellationToken ct)
    {
        var r = await handler.Handle(req, ct);
        return r.Match<Results<Created<ConnectionDto>, ValidationProblem, ProblemHttpResult>>(
            ok => TypedResults.Created($"/api/v1/connections/{ok.Id}", ok),
            invalid => TypedResults.ValidationProblem(invalid.Errors),
            error => TypedResults.Problem(error.ToProblemDetails()));
    }
}
```

| Rule | Detail |
|---|---|
| Minimal APIs only | No MVC controllers in `gateway/` |
| Typed results | Handlers return `Results<…>` unions of `TypedResults` so OpenAPI metadata is inferred |
| One slice per capability | A slice never references another slice; shared logic moves to `Domain/` or `Shared/` |
| Persistence | Slices use `GatewayDbContext` (EF Core) for system entities; Data Access uses raw ADO.NET through `CommandExecutor` (Decision P2) |
| OpenAPI | `Microsoft.AspNetCore.OpenApi` document per plane: `/openapi/control.json`, `/openapi/data.json` |

## Frontend FSD

| FSD layer | Slices | Public API |
|---|---|---|
| app | router, providers (QueryClient, i18n, theme tokens), styles | `app/index.ts` |
| pages | `setup` (store setup + key ring), `connections` (health monitor), `connection-detail` (conditions, Checks, analyze runs), `schema`, `playground`, `background-jobs`, `settings`; `mcp` is roadmap (Decision Z2) | route component |
| widgets | `app-frame`, `entity-list`, `connection-monitor`, `connect-stepper`, `results-table`, `sql-preview`, `schema-tree`; `system-mode-bar` is roadmap (Decision Z2) | `index.ts` per slice |
| features | `test-connection`, `save-connection`, `retest-connection`, `set-policy`, `run-analyze`, `edit-annotation`, `revert-annotation`, `run-query`, `switch-store`, `filter-entities`, `edit-setting`, `job-edit`, `job-run-now`, `check-override`; roadmap (Decision Z2): `set-environment`, `switch-system-mode`, `issue-mcp-key` | `index.ts` (ui + model) |
| entities | `connection`, `schema`, `annotation`, `analyze-run`, `query`, `system` (health, store), `setting`, `job`, `job-run` (roadmap: `mcp-key`, system mode) — each mirrors one backend context aggregate | `api/`, `model/` (zod), `ui/` |
| shared | `api/fetchClient.ts`, `api/listContract.ts`, `ui/filters`, `ui/dialect-form`, `lib/` | `index.ts` |

Entity slices use the backend context vocabulary, so `entities/connection` calls only Connection Management routes. steiger enforces the import direction in CI.

## Documentation layout

The repository docs follow the Beehexa route **README landing index → context → feature → capability**. Legacy documents keep their paths and are listed under a Legacy section.

```
README.MD                                 What the product does + table index
docs/README.md                            Landing index: Data gateway contexts, then Legacy
docs/gateway/README.md                    Data gateway: one section per bounded context, capability tables, status
docs/DatabaseAccess.md, ServiceOperations.md, DatabaseCompatibility.md, ProductRoadmap.md,
docs/ProjectDocumentation.md, ProjectOverview.MD, MSSQL/, Logging/, RBAC/   Legacy (paths unchanged)
```

| Index level | File | Entry example |
|---|---|---|
| Landing | `docs/README.md` | Data gateway → Connection Management |
| Context | `docs/gateway/README.md#connection-management` | Capabilities: test a connection string, save, list/search/filter, set policy |
| Capability | Anchored section, later its own page when implemented | `#manage-connections` |

When a slice ships, its capability section moves from "Planned" to "Available" and gains the canonical contract (OpenAPI link). The architecture and design stay in the ideation hub.

## Notes

- Decision: 2026-12-14 (Decision P4, user). The `sensitivity` annotation field is removed: data sensitivity and masking are deferred; `hidden` stays.
- Decision: 2026-12-14 (Decisions Z2–Z5, user; architect r15). The Agent Access bounded context, its handoffs and slices (`AgentAccess/`, `pages/mcp`), the system mode (`SystemMode`, `GetSystemMode`/`SetSystemMode`, `system-mode-bar`, `switch-system-mode`), the connection environment (`ConnectionEnvironment`, `SetEnvironment`, `set-environment`) and the MCP key slices (`McpApiKey`, `issue-mcp-key`, `mcp-key`) are marked roadmap. Release-1 dialect projects are `.Postgres` (reference) and `.Firebird` (Decision Z3); the `.MySql` store migrations assembly is roadmap.
