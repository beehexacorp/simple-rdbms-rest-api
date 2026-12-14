# SAP SQL Anywhere engine availability check (r4)

Checked 2026-12-11. The package the user supplied is a **client-only installer**. It contains no database server, so it cannot run the engine differential that the SQL Anywhere qualification story needs.

| Check | Result | Evidence |
|---|---|---|
| Source | `github.com/gh-u14/sqlanywhere17`, single commit `93e21f3` (2024-12-03), no license, unknown publisher | `gh api` metadata |
| File | `sqla17_client_linux_x86x64.tar.gz`, 68,733,640 B, SHA-256 `097c870c29dc05b597879092e3911359779b2ad1b617ffaa8fa386148f6688d4` | `sha256sum` |
| Build | `17.0.11.7458 SP 1` (gzip name `sqla17_client_linux_x86+x64.17011_7458_l10n.tar`, built 2023-08-29) | `SAP_SQL_Anywhere_version.txt` |
| Contents | Installer (`setup`, `dbinstall`), ICU and task libraries, and a 57.9 MB proprietary `client_standalone.tic` archive. No `dbsrv17`, `dbeng17` or `dbinit` | `tar -tzvf` (155 entries) |
| Malware scan | ✅ 0 infected; ClamAV 1.5.5, 3,628,211 signatures updated 2026-12-11; 310.89 MiB scanned | [results/clamscan.txt](results/clamscan.txt) |
| Static review | ✅ No download, reverse-shell, privilege or persistence commands in `setup` and `res/scripts`. Binaries are stock x86-64 ELF; embedded URLs are SAP documentation, `sqlasupport.sap.com` update checker and freedesktop specs | `grep`, `file`, `strings` |
| License | Developer Edition license: internal evaluation, development and testing only; "you agree not to distribute, sublicense, or otherwise transfer the Program". A third-party GitHub copy is therefore a redistribution the license forbids | `dev_license.txt` lines 10, 32, 36 |

Limitations: ClamAV cannot unpack the proprietary `.tic` archive, so its contents were scanned only as raw data. The installer was not run.

## Consequence for qualification

The ODBC client alone cannot parse or prepare SQL; SQL Anywhere parses on the server. The engine differential still needs a server build (`dbsrv17` or `dbeng17`). The smallest compliant path is the Developer Edition server installer downloaded under the team's own SAP for Me account (KBA 3765604), installed on a disposable local machine. Until then, qualification can compare the parser offline against the public [SQL Anywhere 17.0.01 SQL Reference](https://help.sap.com/doc/0ad6ee207bdc48c58ab2acfcad1b2300/17.0.01/en-US/SQL-Anywhere-Server-SQL-Reference-en.pdf).
