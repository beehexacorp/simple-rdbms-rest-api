"""Package a published application, then launch the extracted artifact."""

import argparse
import os
from pathlib import Path
import shutil
import socket
import subprocess
import sys


def available_port():
    with socket.socket() as listener:
        listener.bind(("127.0.0.1", 0))
        return listener.getsockname()[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("package", type=Path)
    parser.add_argument("artifacts", type=Path)
    parser.add_argument("extracted", type=Path)
    parser.add_argument("runtime")
    parser.add_argument("tag")
    args = parser.parse_args()

    windows = args.runtime.startswith("win-")
    archive = args.artifacts / f"simple-rdbms-rest-api-{args.tag}-{args.runtime}"
    archive_path = shutil.make_archive(
        str(archive), "zip" if windows else "gztar", root_dir=args.package
    )
    shutil.unpack_archive(archive_path, args.extracted)
    executable = args.extracted.resolve() / f"SimpleRDBMSRestfulAPI{'.exe' if windows else ''}"
    url = f"http://127.0.0.1:{available_port()}"
    with subprocess.Popen(
        [str(executable), "--urls", url],
        cwd=args.extracted,
        env={**os.environ, "RUNNING_MODE": "ON_PREM"},
    ) as app:
        try:
            subprocess.run([
                sys.executable, str(Path(__file__).with_name("smoke.py")),
                "--startup-only", "--url", url,
            ], check=True)
        finally:
            app.terminate()


if __name__ == "__main__":
    main()
