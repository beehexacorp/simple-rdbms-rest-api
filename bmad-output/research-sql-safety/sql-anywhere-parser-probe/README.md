# SQL Anywhere .NET backend probe

On 2026-12-10, Linux x64 and .NET SDK 10.0.201 targeting .NET 8, the probe inspected the NuGet Gudu netstandard2.0 artifact and parsed benign SQL text offline. It compared clause interpretation as well as error counts.

| Backend | Observed | Consequence |
|---|---|---|
| Gudu .NET 4.1.0.20, `dbvsqlanywhere` | The enum is present. Construction throws `NotSupportedException` with an explicit missing grammar diagnostic. | Generic vendor enums do not prove a parser capability. |
| Gudu .NET 4.1.0.20, `dbvsybase` | Parsed control ODBC marker and nested SELECT samples. Rejected the documented TOP START AT sample. Parsed FIRST as a column expression. | Loss of row-limitation meaning makes this mode unsuitable. |
| ScriptDOM 180.154.0, `TSql160Parser` | Parsed the SQL Server TOP control. Reported an error on TOP START AT. Returned zero errors for FIRST while mapping it to column FIRST with alias id and no TOP clause. | Checking parse success would incorrectly report the SQL Anywhere AST. |
| Gudu Java | Gudu documents a dedicated SAP SQL Anywhere grammar. | The candidate uses Java and a separate commercial dependency. The .NET-only profile uses its own bounded compiler. |

Run on a scratch copy with package restore. The probe inspects the Gudu assembly loaded from the restored package. The probe opens no database and performs no SQL execution.

```sh
dotnet restore Probe.csproj --source https://api.nuget.org/v3/index.json
dotnet run --project Probe.csproj --no-restore
```

[Gudu 4.1.0.20](https://www.nuget.org/packages/gudusoft.gsqlparser/4.1.0.20) · [Gudu SQL Anywhere Java and .NET support](https://www.sqlparser.com/sqlanywhere-sql-parser/) · [SAP row limitation](https://help.sap.com/docs/SAP_SQL_Anywhere/e38b2f6217f24bdb90a3ff8ae57b1dd5/81866acf6ce2101481bee48a07967c87.html) · [Implementation profile](https://github.com/beehexacorp/simple-rdbms-rest-api/blob/2482db3976da7e9e475c04fda435a75ba514497a/dialect-parser/sql-anywhere-profile-v1.md)
