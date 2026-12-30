#!/bin/sh
set -eu

# Updates version and SHA-256 checksums in packaging/homebrew/bloodguard.rb
# and flake.nix from a release SHA256SUMS.txt file.
#
# Usage:
#   sh packaging/update-checksums.sh <version> <path/to/SHA256SUMS.txt>

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <version> <SHA256SUMS.txt>" >&2
    exit 1
fi

VERSION="${1#v}"
SUMS_FILE="$2"

if [ ! -f "$SUMS_FILE" ]; then
    echo "bloodguard: checksums file not found: $SUMS_FILE" >&2
    exit 1
fi

python3 - "$VERSION" "$SUMS_FILE" <<'PY'
import pathlib
import re
import sys

version = sys.argv[1]
sums_path = pathlib.Path(sys.argv[2])

sums = {}
for line in sums_path.read_text(encoding="utf-8").splitlines():
    parts = line.strip().split()
    if len(parts) >= 2:
        digest = parts[0]
        filename = parts[1].lstrip("*")
        sums[filename] = digest

targets = {
    "aarch64-apple-darwin": f"bloodguard-v{version}-aarch64-apple-darwin.tar.gz",
    "x86_64-apple-darwin": f"bloodguard-v{version}-x86_64-apple-darwin.tar.gz",
    "aarch64-unknown-linux-gnu": f"bloodguard-v{version}-aarch64-unknown-linux-gnu.tar.gz",
    "x86_64-unknown-linux-gnu": f"bloodguard-v{version}-x86_64-unknown-linux-gnu.tar.gz",
}

def get_sha(triple):
    return sums.get(targets[triple])

# 1. Update Homebrew formula
hb_path = pathlib.Path("packaging/homebrew/bloodguard.rb")
if hb_path.exists():
    text = hb_path.read_text(encoding="utf-8")
    text = re.sub(r'version\s+"[^"]+"', f'version "{version}"', text, count=1)
    for triple in targets:
        sha = get_sha(triple)
        if sha:
            pattern = rf'(url\s+"[^"]*{re.escape(triple)}\.tar\.gz"\s*\n\s*sha256\s+")[^"]+(")'
            text = re.sub(pattern, rf'\g<1>{sha}\g<2>', text)
    hb_path.write_text(text, encoding="utf-8")
    print(f"Updated {hb_path}")

# 2. Update Nix flake
flake_path = pathlib.Path("flake.nix")
if flake_path.exists():
    text = flake_path.read_text(encoding="utf-8")
    text = re.sub(r'version\s*=\s*"[^"]+";', f'version = "{version}";', text, count=1)
    for triple in targets:
        sha = get_sha(triple)
        if sha:
            pattern = rf'(triple\s*=\s*"{re.escape(triple)}";\s*\n\s*sha256\s*=\s*")[^"]+(";)'
            text = re.sub(pattern, rf'\g<1>{sha}\g<2>', text)
    flake_path.write_text(text, encoding="utf-8")
    print(f"Updated {flake_path}")
PY
