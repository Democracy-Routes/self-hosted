#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
version=$(python3 -c 'import json; print(json.load(open("version.json"))["bundle_version"])')
archive="democracyroutes-standalone-$version.zip"
output="dist/$archive"
mkdir -p dist
VERSION="$version" OUTPUT="$output" python3 - <<'PY'
import os
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile
root = Path.cwd()
output = Path(os.environ["OUTPUT"])
prefix = f"democracyroutes-standalone-{os.environ['VERSION']}"
with ZipFile(output, "w", ZIP_DEFLATED) as archive:
    for path in sorted(root.rglob("*")):
        if not path.is_file() or path.name == ".env" or any(part in {".git", "backups", "dist", "node_modules"} for part in path.parts):
            continue
        archive.write(path, str(Path(prefix) / path.relative_to(root)))
PY
(cd dist && sha256sum "$archive" > "$archive.sha256")
printf '%s\n' "$output"
