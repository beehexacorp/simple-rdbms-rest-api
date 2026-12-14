# PostgreSQL native syntax oracle probe

Linux x64 and .NET 8, with the libpg_query 18.6 native asset from the pinned Npgquery 1.2.0 package. The probe calls the native parse API directly with fixed benign or invalid syntax fixtures. It reads and frees the result without connecting to any database. With SDK 10.0.201 targeting .NET 8, 16 cases passed: 15 returned matching native root types, byte ranges and parameter occurrences, and one returned a native parser rejection. The raw oracle includes positional gaps, ordinal zero, VALUES and FETCH WITH TIES to distinguish native syntax acceptance from public profile eligibility.

Run from a scratch copy of the probe folder. The argument is the repo's [pinned syntax oracle](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-18.6-oracle.json).

```sh
dotnet restore Probe.csproj --source https://api.nuget.org/v3/index.json
dotnet run --project Probe.csproj --no-restore -- /absolute/path/to/postgresql-18.6-oracle.json
```

The managed wrapper hides the native error envelope and can lose the token text when indexing UTF-8 offsets into a UTF-16 string. The [implementation profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/postgresql-profile-v1.md) therefore uses the native result boundary and reads validated lexemes from the original UTF-8 buffer. This experiment covers the backend ABI paths it calls. It does not run the adapter, pure CRUD evaluator or a production workload.
