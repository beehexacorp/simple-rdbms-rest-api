"""Verify a running API against the disposable PostgreSQL example."""

import argparse
import json
import re
import time
from urllib.error import URLError
from urllib.request import Request, urlopen


def request(base_url, path, payload=None):
    data = json.dumps(payload).encode() if payload is not None else None
    headers = {"Content-Type": "application/json"} if data else {}
    with urlopen(Request(base_url + path, data=data, headers=headers), timeout=5) as response:
        return response.read()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:5080")
    parser.add_argument("--db-host", default="postgres")
    parser.add_argument("--db-port", type=int, default=5432)
    parser.add_argument("--startup-only", action="store_true")
    args = parser.parse_args()

    for attempt in range(30):
        try:
            engines = json.loads(request(args.url, "/api/connection/db-type"))
            break
        except URLError:
            if attempt == 29:
                raise
            time.sleep(1)

    if "POSTGRES" not in engines.values():
        raise RuntimeError("The API did not advertise PostgreSQL.")
    dashboard = request(args.url, "/dashboard/")
    bundle = re.search(rb'<script[^>]+src="(/dashboard/[^"]+\.js)"', dashboard)
    if bundle is None:
        raise RuntimeError("The published dashboard entrypoint did not reference a JavaScript bundle.")
    script = request(args.url, bundle[1].decode())
    if not script or script.lstrip().startswith(b"<"):
        raise RuntimeError("The published dashboard JavaScript bundle did not load.")

    if args.startup_only:
        print("API and dashboard startup passed.")
        return

    connection = json.loads(request(args.url, "/api/connection", {
        "dbType": "POSTGRES",
        "connectionString": (
            f"Host={args.db_host};Port={args.db_port};Database=demo;"
            "Username=demo_reader;Password=demo-reader-only"
        ),
    }))
    public_connection = json.loads(request(args.url, f"/api/connection/{connection['id']}"))
    if public_connection["database"] != "demo" or public_connection["user"] != "demo_reader":
        raise RuntimeError("The saved PostgreSQL connection was not returned correctly.")
    if "connectionString" in public_connection:
        raise RuntimeError("The connection lookup returned a connection string.")

    rows = json.loads(request(args.url, f"/api/entity/{connection['id']}/query", {
        "tableName": "public.sample_items",
        "fields": ["id", "name"],
        "params": {"limit": 1, "offset": 0},
    }))

    if rows != [{"id": 1, "name": "Example record"}]:
        raise RuntimeError("The API did not return the expected demo record.")
    print("API, dashboard, saved PostgreSQL connection, and sample read passed.")


if __name__ == "__main__":
    main()
