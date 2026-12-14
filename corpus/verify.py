"""Verify the template SQL fixture index without executing any SQL."""

import hashlib
import json
from collections import defaultdict
from pathlib import Path


def verify_dialect(manifest: Path) -> tuple[int, int]:
    dialect = manifest.parent.name
    indexed = defaultdict(list)
    fixture_ids = set()
    source_count = 0
    for line in manifest.read_text(encoding="utf-8").splitlines():
        row = json.loads(line)
        fixture_id = row["id"]
        file_name = row["file"]
        assert Path(file_name).name == file_name and file_name.endswith(".sql"), fixture_id
        assert fixture_id not in fixture_ids, fixture_id
        assert row["sourceFormat"] in {"server_sql", "provider_template", "odbc_command", "unqualified_sql"}
        assert row["sources"], fixture_id
        for source in row["sources"]:
            assert set(source) <= {"fieldKind", "dialectEvidence", "derivation"}, fixture_id
            assert source["fieldKind"] and source["dialectEvidence"], fixture_id
        assert type(row["startByte"]) is int and row["startByte"] > 0, fixture_id
        assert type(row["lengthBytes"]) is int and row["lengthBytes"] > 0, fixture_id
        fixture_ids.add(fixture_id)
        source_count += len(row["sources"])
        indexed[file_name].append(row)

    assert set(indexed) == {path.name for path in manifest.parent.glob("*.sql")}
    for file_name, rows in indexed.items():
        data = manifest.with_name(file_name).read_bytes()
        cursor = 0
        for row in sorted(rows, key=lambda entry: entry["startByte"]):
            fixture_id = row["id"]
            marker = f"-- fixture {fixture_id}\n".encode()
            start = row["startByte"]
            end = start + row["lengthBytes"]
            assert start == cursor + len(marker) and data[cursor:start] == marker, fixture_id
            assert end < len(data) and data[end:end + 1] == b"\n", fixture_id
            sample = data[start:end]
            assert sample.decode("utf-8").strip() and b"\x00" not in sample, fixture_id
            digest = hashlib.sha256(sample).hexdigest()
            assert digest == row["sha256"] and fixture_id == f"{dialect}-{digest[:20]}", fixture_id
            cursor = end + 1
        assert cursor == len(data), file_name
    return len(fixture_ids), source_count


if __name__ == "__main__":
    corpus = Path(__file__).resolve().parent
    for manifest_path in sorted(corpus.glob("*/manifest.jsonl")):
        fixture_count, sources = verify_dialect(manifest_path)
        print(f"{manifest_path.parent.name}: {fixture_count} fixtures, {sources} source locations")
