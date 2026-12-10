# Simple RDBMS RESTful API

[![Build and test](https://github.com/beehexacorp/simple-rdbms-rest-api/actions/workflows/build.yaml/badge.svg)](https://github.com/beehexacorp/simple-rdbms-rest-api/actions/workflows/build.yaml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/beehexacorp/simple-rdbms-rest-api)](https://github.com/beehexacorp/simple-rdbms-rest-api/releases)

A small, self-hosted REST API that gives modern applications **read-only** access to legacy relational
databases that have no API of their own: SQL Server, PostgreSQL, MySQL, SAP SQL Anywhere and Oracle.
It ships with a web dashboard to set up connections, browse tables and follow the logs.

- Run on the machine next to the database (Windows service, IIS, Linux, macOS or Docker).
- Callers authenticate with an API key.
- Queries are limited to a single `SELECT`, run in a read-only transaction where the engine supports it,
  with a timeout and a row limit.

> [!IMPORTANT]
> Always connect with a **read-only database user** and never expose the port directly to the internet.
> See [Security](#security).

## Contents

- [Quick start (Docker)](#quick-start-docker)
- [Install from a release](#install-from-a-release)
- [Configuration](#configuration)
- [Supported databases](#supported-databases)
- [API](#api)
- [Security](#security)
- [Build from source](#build-from-source)
- [Contributing](#contributing) · [License](#license)

## Quick start (Docker)

```bash
docker run -d --name simple-rdbms-api \
  -p 127.0.0.1:5000:5000 \
  -e RDBMS_API_KEY="$(openssl rand -hex 32)" \
  -v simple-rdbms-data:/app/data \
  ghcr.io/beehexacorp/simple-rdbms-rest-api:latest

docker exec simple-rdbms-api printenv RDBMS_API_KEY   # the key you will use below
```

1. Open http://localhost:5000/dashboard/, sign in with the API key.
2. **Settings → Add connection**: pick the database type and paste a connection string for a
   read-only user (examples in [Supported databases](#supported-databases)).
3. Copy the connection id and query it:

```bash
curl -s http://localhost:5000/api/sql/<connection-id>/query \
  -H "X-API-Key: <your key>" -H "Content-Type: application/json" \
  -d '{"query": "SELECT id, name FROM customers WHERE id > @minId ORDER BY id", "params": {"minId": 100}}'
```

The `/app/data` volume holds the encrypted connections (`credentials.enc`), the encryption key
(`secret.key`) and the logs. Keep it, and back it up.

## Install from a release

Download the archive for your platform from [Releases](https://github.com/beehexacorp/simple-rdbms-rest-api/releases)
(`win-x64`, `linux-x64`, `osx-x64`, `osx-arm64`). Archives are self-contained: no .NET runtime is needed.

**Windows (service or IIS)**

1. Extract the zip, for example to `C:\simple-rdbms-api`.
2. Create a `.env` file next to `SimpleRDBMSRestfulAPI.exe` with at least `RDBMS_API_KEY=...`
   (see [Configuration](#configuration)), or let the app generate `api-key.txt` on first start.
3. Run as a Windows service:
   ```powershell
   sc.exe create SimpleRdbmsApi binPath= "C:\simple-rdbms-api\SimpleRDBMSRestfulAPI.exe --urls http://127.0.0.1:5000" start= auto
   sc.exe start SimpleRdbmsApi
   ```
   Or host it in IIS: install the [ASP.NET Core Hosting Bundle](https://dotnet.microsoft.com/download/dotnet/10.0)
   and point a site at the folder (a `web.config` is included).

**Linux / macOS**

```bash
tar xzf simple-rdbms-rest-api-<version>-linux-x64.tar.gz
cd simple-rdbms-rest-api-<version>-linux-x64
RDBMS_API_KEY="$(openssl rand -hex 32)" ./SimpleRDBMSRestfulAPI --urls http://127.0.0.1:5000
```

Put it behind nginx, Caddy or a tunnel (see [Security](#security)) and run it with systemd or launchd.

## Configuration

Settings are environment variables. A `.env` file in the working directory is also read;
real environment variables win. See [`.env.example`](src/SimpleRDBMSRestfulAPI/.env.example).

| Variable | Default | Purpose |
|---|---|---|
| `RDBMS_API_KEY` | generated into `api-key.txt` | Key callers send in `X-API-Key` (or `Authorization: Bearer`). At least 16 characters. |
| `RDBMS_API_SERVICE_SECRET` | random `secret.key` (ON_PREM) | Secret for encrypting stored connection strings. Required in `MULTITENANT` mode. |
| `RDBMS_API_DATA_DIR` | working directory | Folder for `credentials.enc`, `secret.key`, `api-key.txt` and logs. |
| `RDBMS_API_MAX_ROWS` | `10000` | Rows returned per query. When cut, the response has `X-Result-Truncated: true`. |
| `RDBMS_API_COMMAND_TIMEOUT_SECONDS` | `30` | Database command timeout. |
| `RDBMS_API_RATE_LIMIT_PER_MINUTE` | `300` | Requests per minute per API key / IP. |
| `RDBMS_API_ENABLE_WRITES` | `false` | Enables the insert/update/delete row endpoints. |
| `RDBMS_API_LOG_BODIES` | `false` | Logs request/response bodies (they contain your data; never for `/api/connection`). |
| `RDBMS_API_ENABLE_SWAGGER` | `false` (on in Development) | Serves Swagger UI at `/swagger`. |
| `RUNNING_MODE` | `ON_PREM` | `ON_PREM`: connections in `credentials.enc`. `MULTITENANT`: in a PostgreSQL metadata DB. |
| `HEXASYNC_DB_CONNECTION` or `HEXASYNC_DB_HOST`/`_PORT`/`_NAME`/`_USER`/`_PWD` | – | Metadata database, `MULTITENANT` only. |
| `ASPNETCORE_URLS` / `--urls` | `http://localhost:5000` | Listen address. Keep it on localhost unless a proxy needs otherwise. |

## Supported databases

| Engine | Raw SQL | Entity query | Browse tables/fields | Row write endpoints | Read-only enforced by |
|---|---|---|---|---|---|
| SQL Server | ✅ | ✅ | ✅ | ✅ (opt-in) | SQL validator + T-SQL parser + DB user |
| PostgreSQL | ✅ | ✅ | ✅ (needs `pg_trgm` for search) | – | SQL validator + read-only transaction + DB user |
| MySQL / MariaDB | ✅ | – | – | – | SQL validator + read-only transaction + DB user |
| SAP SQL Anywhere (ODBC) | ✅ | ✅ | – | – | SQL validator + DB user |
| Oracle (ODBC) | ✅ | – | – | – | SQL validator + DB user |

"–" returns HTTP 501. SQL Anywhere and Oracle need their ODBC driver installed on the server.

**Create a read-only user** (examples; grant only the tables you want to expose):

```sql
-- SQL Server
CREATE LOGIN api_reader WITH PASSWORD = '<strong password>';
CREATE USER api_reader FOR LOGIN api_reader;
ALTER ROLE db_datareader ADD MEMBER api_reader;

-- PostgreSQL
CREATE ROLE api_reader LOGIN PASSWORD '<strong password>';
GRANT USAGE ON SCHEMA public TO api_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO api_reader;

-- MySQL
CREATE USER 'api_reader'@'%' IDENTIFIED BY '<strong password>';
GRANT SELECT ON mydb.* TO 'api_reader'@'%';
```

**Connection string examples**

| Engine | Example |
|---|---|
| SQL Server | `Server=db.local,1433;Database=Sales;User Id=api_reader;Password=...;TrustServerCertificate=True` |
| PostgreSQL | `Host=db.local;Port=5432;Database=sales;Username=api_reader;Password=...` |
| MySQL | `Server=db.local;Port=3306;Database=sales;User ID=api_reader;Password=...` |
| SQL Anywhere | `Driver={SQL Anywhere 17};Host=db.local:2638;DatabaseName=sales;Uid=api_reader;Pwd=...` |
| Oracle | `Driver={Oracle in OraClient19Home1};Dbq=//db.local:1521/ORCL;Uid=api_reader;Pwd=...` |

## API

Every endpoint needs the API key in the `X-API-Key` header. The full spec is in
[`docs/openapi.json`](docs/openapi.json); with `RDBMS_API_ENABLE_SWAGGER=true` it is also served at `/swagger`.

### Raw SQL: `POST /api/sql/{connectionId}/query`

```json
{ "query": "SELECT * FROM users WHERE age > @age", "params": { "age": 30 } }
```

Only one `SELECT` (or `WITH … SELECT`) statement is accepted. Always pass values as `params`
(`@name`), never by building the SQL string. Rejected queries return **422** with the reason.

### Entity query: `POST /api/entity/{connectionId}/query`

```json
{
  "tableName": "dbo.users",
  "fields": ["id", "name", "email"],
  "conditions": ["age > @age"],
  "orderBy": "name ASC",
  "params": { "age": 30, "limit": 50 }
}
```

`tableName` and `orderBy` must be plain identifiers. Paging parameters by engine:
SQL Server `limit` (optional, `TOP`), PostgreSQL `limit` + `offset` (required),
SQL Anywhere `top` + `startAt` (required).

### Other endpoints

| Method and path | Purpose |
|---|---|
| `GET /api/connection` · `POST /api/connection` | List / add connections (passwords are never returned) |
| `POST /api/connection/connect` · `POST /api/connection/{id}/connect` | Test a connection string / a saved connection |
| `GET /api/entity/{id}/tables` · `GET /api/entity/{id}/tables/detail` | Browse tables and their columns |
| `GET /api/entity/{id}/tables/{table}?col=value` | Read rows by column equality (SQL Server) |
| `POST` · `PUT` · `DELETE /api/entity/{id}/tables/{table}` | Insert / update / delete rows (SQL Server; only with `RDBMS_API_ENABLE_WRITES=true`) |
| `GET /api/history/logs` · `log-detail` · `download` | Log files |
| `GET /dashboard` | Web dashboard |

Status codes: `401` missing/invalid key · `403` writes disabled · `404` unknown connection ·
`422` query rejected · `429` rate limit · `501` not supported for this engine · `400` database or input error.

## Security

How the API protects your database, from the most to the least important:

1. **The database user.** The API can do whatever the user in the connection string can do.
   Use a user that can only `SELECT` the tables you want to expose. Nothing else replaces this.
2. **Network.** The API listens on `localhost` by default. Publish it only through an authenticated
   tunnel or reverse proxy with TLS (for example [Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/)
   with Cloudflare Access).
3. **API key** on every endpoint, the dashboard and the log stream. Rotate it by changing
   `RDBMS_API_KEY` (or deleting `api-key.txt`) and restarting.
4. **Read-only query checks.** Single `SELECT` statements only; data-changing keywords, multiple
   statements and dangerous server functions are rejected. The check understands each engine's quoting
   and comment rules, and SQL Server queries are parsed with Microsoft's T-SQL parser.
   PostgreSQL and MySQL queries also run in a read-only transaction that is always rolled back.
5. **Limits.** Command timeout, row limit, rate limit, 1 MB request size.
6. **Secrets at rest.** Connection strings are encrypted with AES-256-GCM. On Linux/macOS the data
   folder files (`secret.key`, `api-key.txt`, `credentials.enc`) are created readable by the service
   account only; on Windows, restrict the folder's ACL to the service account. Request bodies are not
   logged unless you turn it on.

Found a vulnerability? Please follow [SECURITY.md](SECURITY.md) and do not open a public issue.

## Build from source

Requirements: [.NET 10 SDK](https://dotnet.microsoft.com/download), Node.js 22.

```bash
git clone https://github.com/beehexacorp/simple-rdbms-rest-api.git
cd simple-rdbms-rest-api

# dashboard
cd src/SimpleRDBMSRestfulAPI/wwwroot/dashboard && npm ci && npm run build-only && cd -

# API + tests
dotnet build src/SimpleRDBMSRestfulAPI.sln
dotnet test src/SimpleRDBMSRestfulAPI.sln
dotnet run --project src/SimpleRDBMSRestfulAPI
```

PostgreSQL integration tests run when `TEST_POSTGRES_CONNECTION` is set, e.g.
`Host=localhost;Username=postgres;Password=postgres;Database=postgres`. Docker: `docker build -t simple-rdbms-api .`

## Contributing

Contributions are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md) and the
[Code of Conduct](CODE_OF_CONDUCT.md). Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## License

[MIT](LICENSE) © Beehexa. Developed by [Beehexa](https://www.beehexa.com/) —
project page: https://www.beehexa.com/resources/open-source/simple-rdbms-rest-api/ ·
questions: [hello@beehexa.com](mailto:hello@beehexa.com).
