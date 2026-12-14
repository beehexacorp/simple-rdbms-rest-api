# SAP SQL Anywhere 17: legitimate engine access for the differential test (r4-1)

Researched 2026-12-11 using web search and fetch only. Nothing was downloaded or run.

| # | Question | Status | Finding | Evidence (fetched or searched 2026-12-11) |
|---|---|---|---|---|
| 1 | Free Developer Edition | ✅ Exists | SAP's fact sheet says the developer edition is "offered at no charge for development and testing" and has all features. It lists Linux x64. | https://images.g2crowd.com/uploads/attachment/file/89579/Fact-Sheet-SAP-SQL-Anywhere.pdf (search snippet only) |
| 1 | Official download route | ⚠️ Login required | KBA 3765604, "SAP SQL Anywhere Developer Edition free product download" (SQL Anywhere 17). The steps are visible only after logging in to SAP for Me. KBA 2523373, "Where to download Installation package" (16.0, 17.0), is also login-only. | https://userapps.support.sap.com/sap/support/knowledge/en/3765604 ; https://userapps.support.sap.com/sap/support/knowledge/en/2523373 (both fetched) |
| 1 | Product page | ❓ Unverified | Search snippet says "developer edition for free download". The fetch returned 403, so the exact registration form URL is not confirmed. | https://www.sap.com/products/data-cloud/sql-anywhere.html |
| 1 | Key and updates | ⚠️ From secondary sources | A forum answer says the 17 Developer Edition needs no install key. SP and EBF updates come from SAP Support and need S-user credentials. SAP refreshes the developer edition periodically, so the build you get is whatever is current. The fetch returned 403. | https://sqlanywhere-forum.sap.com/questions/31451/ |
| 1 | SP01 specifically | ❓ Unverified | Docs are published as 17.0.01, but no public source confirms a downloadable SP01 Linux build. An exact pin likely needs an S-user. | — |
| 2 | Official container image | ❌ None found | No SAP publisher on Docker Hub. Community images include superus/sqlanywhere (only tag 16-latest, no overview or license), superus/ipos-database-sql-anywhere, brenoandrader/sqlanywhere17 (empty overview), sgarneau/sqlanywhere17 ("not yet functional") and tnph/sqlany17. None states where the SAP binaries come from or a license. 🚩 Redistributing SAP binaries is likely outside the developer licence, so do not use these images. | https://hub.docker.com/r/superus/sqlanywhere (fetched); search results |
| 3 | Tools in the install | ❓ Not verified this run | The CentOS 17 install blog returned 403, so dbsrv17, dbeng17, dbinit, dbisql and libdbodbc17 are not confirmed from a fetched source. Check them in the installed bin64/lib64 directories. | https://blogs.sap.com/2015/12/13/how-to-install-sql-anywhere-17-on-centos-7x/ |
| 3 | Non-executing parse check | ✅ Candidate | sa_describe_query(query [, add_keys]) describes a query's result columns without running it. It accepts a single query, not BEGIN/END blocks, and complex queries may raise SQLCODE -894. Only v12 docs were found. For DML/DDL, use the ODBC SQLPrepare call without SQLExecute (a standard ODBC pattern, not checked against SAP docs this run). | https://infocenter.sybase.com/help/topic/com.sybase.help.sqlanywhere.12.0.0/dbreference/sa-describe-query-sysproc.html ; https://sqlanywhere-forum.sap.com/questions/31741/ |
| 4 | Offline grammar | ✅ Available | Public SQL Reference PDFs for 17.0 and 17.0.01 (the SQL Statements section starts around p.638) and the online SQL Reference. | https://help.sap.com/doc/0ad6ee207bdc48c58ab2acfcad1b2300/17.0.01/en-US/SQL-Anywhere-Server-SQL-Reference-en.pdf ; https://help.sap.com/docs/r/93079d4ba8e44920ae63ffb4def91f5b/17.0/en-US |

## Smallest action for the user
1. Log in to SAP for Me, with a free SAP Universal ID or an S-user, and open KBA 3765604.
2. Download the SQL Anywhere 17 Developer Edition Linux x64 installer it links to, and accept the developer licence.
3. Install it into a disposable VM or a locally built image that is never pushed.
4. Pinning SP01 exactly needs an S-user with SQL Anywhere support entitlement.
