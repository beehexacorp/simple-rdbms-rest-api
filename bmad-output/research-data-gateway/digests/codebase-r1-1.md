# Codebase recon r1 (2026-12-11, read-only)

## dashboard-v2 (/config/workspaces/dashboard-v2) — recommended template
- Vue 3.5, Vite, TS, Ant Design Vue 4.2.6, TanStack Vue Query 5, Pinia, vue-router, vue-i18n, zod, Monaco (package.json:47-110). Yarn 4, single package; .NET BFF in `server/`.
- BFF: .NET 10 YARP via NuGet `hexasync.bff` 1.10.44 (`server/Program.cs:56-67`). Convention `<X>_SERVICE_URL` → `/proxy/<x>/**` → `{url}/api/**` with Bearer from HttpOnly cookie (`general.env:86-108`). New backend = `RDBMS_SERVICE_URL`.
- SSO hooks in `general.env:76-81`, handled by `hexasync.bff` — skip for now.
- Hand-written services + zod (`src/entities/mcp4retail/api/mcp4RetailService.ts`, `model/schemas.ts`); no codegen. Custom fetch client `src/shared/api/fetchClient.ts:579`.
- FSD enforced by steiger; entity slice = api/model/lib/ui. Vitest, Playwright, Stryker, knip.
- Single image: SPA built in `dotnet publish` (`server/Dockerfile.bff`).
- MCP install page: route `profiles/:id/mcp` (`src/app/router/modules/monitoring.ts:129-131`) → `McpSetupPage.vue`; per-client recipe tabs (`entities/mcp4retail/lib/recipes.ts:349-540`: claude, chatgpt, gemini, grok, claude-code, codex, other); OAuth public client id; HTTPS allowlist and server name `[A-Za-z0-9_-]{1,64}` with hash suffix (`model/schemas.ts:1-60`); tool naming `<systemKey>_<tool>`.
- beehexa.design: `@beehexa/design-tokens`, `ant-design-vue-tokens`, `vue-components`, `design-rules` (`src/main.ts:11-15`, `src/App.vue:36-37`, `ThemeProvider.vue`); `scripts/design-system.mjs check`.

## control-center (/config/workspaces/control-center)
- Vue 3.5 + Tailwind 4 + shadcn-vue, axios, CodeMirror; BFF same `hexasync.bff` (`src/hexasync.controlcenter.bff/Program.cs:41-55`), `TagScopeTransformProvider` header injection (:122+).
- AI gateway admin: mcp-servers, mcp-tools (declarative proxy tools `McpToolDetail`, `types/ai-gateway.ts:262-282`; submit→approval), recipes `ClientApp/src/lib/ai-gateway/connectionRecipes.ts` (claude, chatgpt, claude-code, codex, opencode, antigravity, other).
- Transport everywhere: streamable HTTP. No MCP server code in either repo; servers live in ai.gateway / mcp4retail.

## beehexa.design (/config/workspaces/beehexa.design)
- Astro docs + private npm packages v0.0.0 (consume via local `portal:` after `npm run build:packages`): design-tokens, ant-design-vue-tokens (`createAntDesignVueTheme`), shadcn-vue, vue-components (ResizablePanel), design-rules, mermaid/vueflow tokens.
- Docs: app frame `src/content/foundations/styles/layout/app-frame.mdx`, density, table usage (selected row rule D24), badge for row status. No data-grid, no query editor component; `editor` tokens + code-block (Shiki) + resizable-panel are the building blocks.

## simple-rdbms-rest-api (legacy, learn only)
- net8.0 single project, no tests. Dapper; drivers Npgsql 9.0.4, Microsoft.Data.SqlClient 6.1.2, MySql.Data 9.1.0, System.Data.Odbc for Oracle and SQL Anywhere.
- DbType {SQL_ANYWHERE, SQL_SERVER, ORACLE, MYSQL, POSTGRES}; keyed `IDataHelper` (Program.cs:75-86).
- Connections: MULTITENANT → PostgreSQL `connection_infos` via EF (Guid id, DbType, base64 AES-encrypted connection string); else file store. AES key `RDBMS_API_SERVICE_SECRET` or Windows MachineGuid.
- GetTables implemented only for PostgreSQL and SQL Server; NotImplemented for MySQL, Oracle, SQL Anywhere.
- Exception handler returns 400 `{errorMessage}`; Serilog + SignalR log sink; Vue 3 + AntDV dashboard at `/dashboard`.
- ⚠️ Tracked `src/SimpleRDBMSRestfulAPI/.env.example` line 5 holds a 16-character `HEXASYNC_DB_PWD` value.
