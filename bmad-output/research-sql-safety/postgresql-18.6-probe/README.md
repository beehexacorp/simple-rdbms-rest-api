# PostgreSQL 18.6 compiler boundary experiment

The SQL Analysis team can reproduce four engineering decisions using a version-matched offline parser and a real PostgreSQL server. The run used Linux x64, .NET 8, Npgquery 1.2.0, Npgsql 9.0.4, UTF-8 for client and server, standard-conforming strings on, and backslash_quote safe_encoding. It ran against a fresh local PostgreSQL 18.6 cluster on a private Unix socket, with no TCP listener. The console sets its session to read-only and uses fixed synthetic queries.

| Decision | Observed result | Consequence for the library |
|---|---|---|
| Which placeholder style should the first adapter support? | The native parser identifies one ParamRef for the positional query. It does not identify a ParamRef for the equivalent named Npgsql form. Typed named and positional binding both round-trip the same benign Unicode value. | Qualify native positional placeholders first. Add named markers after testing a provider-specific source map. |
| Can parse success establish catalog validity? | The raw parser accepted a SELECT against a nonexistent relation. PostgreSQL reported SQLSTATE 42P01. | Keep grammar success and catalog resolution separate. |
| Does a LIMIT node prove a finite result? | One AST with a parameterized LIMIT returned one row for a bound 1 and all three fixture rows when bound NULL. | Return clause presence and the effective bound as distinct facts. |
| What does a plan probe return? | Plain JSON EXPLAIN returned an estimated output of one row and no actual row counters for the bounded read fixture. | Report estimated values as estimates. Actual row counters require an execution observation. |

## Reproduce

Start a disposable PostgreSQL 18.6 server with UTF-8 and standard-conforming strings and a private Unix socket. The original run used the Linux amd64 [Zonky binary bundle](https://repo.maven.apache.org/maven2/io/zonky/test/postgres/embedded-postgres-binaries-linux-amd64/18.6.0/). Run from a scratch copy of this folder with your own test socket and test principal. The script expects a test principal matching the process user and a test database named postgres.

```sh
dotnet restore Probe.csproj --source https://api.nuget.org/v3/index.json
dotnet run --project Probe.csproj --no-restore -- /path/to/private/socket
```

The recorded run passed 18 of 18 checks. The PostgreSQL process stopped cleanly after the run. These checks exercise parser identity, server identity/settings, syntax and driver behavior. They do not exercise the proposed adapter, CRUD evaluator, application authorization, statistical calibration or production workloads. See the [PostgreSQL protocol](https://www.postgresql.org/docs/18/protocol-flow.html), [Npgsql parameter styles](https://www.npgsql.org/doc/basic-usage.html#positional-and-named-placeholders), and [PostgreSQL LIMIT semantics](https://www.postgresql.org/docs/18/queries-limit.html).
