# SQL fixture corpus

The public checkout contains synthetic test inputs in the [PostgreSQL grammar oracle](../dialect-parser/postgresql-18.6-oracle.json), [SQL Anywhere grammar oracle](../dialect-parser/sql-anywhere-17-oracle.json) and [shared CRUD policy oracle](../dialect-parser/postgresql-crud-oracle.json). Use the [conformance protocol](../dialect-parser/adapter-conformance.md) to run these cases through the implementation.

An authorized profile-derived dataset can provide additional coverage in a separate test environment. Its dialect folders contain UTF-8 `*.sql` shards and `manifest.jsonl` entries with a fixture ID, source format, source file, byte offset, byte length and SHA-256. Read each declared range into the offline analyzer separately. Record provider-template inputs and reviewed coverage gaps alongside their fixture IDs.
