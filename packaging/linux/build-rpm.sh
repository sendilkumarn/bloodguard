#!/bin/sh
set -eu

VERSION="${VERSION:-0.1.0}"
BINARY="${BINARY:-./bloodguard}"
OUT_DIR="${OUT_DIR:-dist}"

if [ ! -x "$BINARY" ]; then
    echo "bloodguard: binary not found or not executable at '$BINARY'" >&2
    exit 1
fi

TOPDIR="$(mktemp -d)"
trap 'rm -rf "$TOPDIR"' EXIT

mkdir -p "$TOPDIR/BUILD" "$TOPDIR/RPMS" "$TOPDIR/SOURCES" "$TOPDIR/SPECS" "$TOPDIR/SRPMS"
cp "$BINARY" "$TOPDIR/SOURCES/bloodguard"
cp LICENSE "$TOPDIR/SOURCES/LICENSE"
cp README.md "$TOPDIR/SOURCES/README.md"
cp assets/logo.png "$TOPDIR/SOURCES/logo.png"
cp packaging/linux/bloodguard.spec "$TOPDIR/SPECS/bloodguard.spec"

rpmbuild -bb \
    --define "_topdir $TOPDIR" \
    --define "_version $VERSION" \
    "$TOPDIR/SPECS/bloodguard.spec"

mkdir -p "$OUT_DIR"
find "$TOPDIR/RPMS" -name '*.rpm' -exec cp {} "$OUT_DIR/" \;
echo "Built RPM in $OUT_DIR/"
