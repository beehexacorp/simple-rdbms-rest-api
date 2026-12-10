# PostgreSQL Demo

Run the service on loopback, register a generated PostgreSQL database, and read a sample record over HTTP. The example uses disposable credentials and a target account with read-only access to the sample table.

From the repository root, run:

```sh
docker compose -f examples/postgresql/compose.yaml up --build -d
python3 examples/postgresql/smoke.py
```

The smoke check confirms the API responds, the dashboard loads, a target connection can be saved and looked up, and the entity query endpoint returns the sample record. Open [Swagger](http://127.0.0.1:5080/swagger) or the [dashboard](http://127.0.0.1:5080/dashboard/) to explore the same deployment.

To discard the sample database and stop the services, run:

```sh
docker compose -f examples/postgresql/compose.yaml down --volumes
```

For production network and database access requirements, see the [security policy](../../SECURITY.md#deployment-boundary).
