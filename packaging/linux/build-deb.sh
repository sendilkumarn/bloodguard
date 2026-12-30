#!/bin/sh
set -eu

VERSION="${VERSION:-0.1.0}"
ARCH="${ARCH:-$(dpkg --print-architecture 2>/dev/null || uname -m)}"
case "$ARCH" in
    x86_64)  ARCH="amd64" ;;
    aarch64) ARCH="arm64" ;;
esac

BINARY="${BINARY:-./bloodguard}"
OUT_DIR="${OUT_DIR:-dist}"

if [ ! -x "$BINARY" ]; then
    echo "bloodguard: binary not found or not executable at '$BINARY'" >&2
    exit 1
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

mkdir -p "$STAGE/DEBIAN" \
         "$STAGE/usr/bin" \
         "$STAGE/usr/share/doc/bloodguard" \
         "$STAGE/usr/share/icons/hicolor/512x512/apps"

install -m 755 "$BINARY" "$STAGE/usr/bin/bloodguard"
install -m 644 LICENSE "$STAGE/usr/share/doc/bloodguard/copyright"
install -m 644 README.md "$STAGE/usr/share/doc/bloodguard/README.md"
if [ -f assets/logo.png ]; then
    install -m 644 assets/logo.png "$STAGE/usr/share/icons/hicolor/512x512/apps/bloodguard.png"
fi

INSTALLED_SIZE="$(du -sk "$STAGE/usr" | awk '{print $1}')"

cat > "$STAGE/DEBIAN/control" <<EOF
Package: bloodguard
Version: ${VERSION}
Section: devel
Priority: optional
Architecture: ${ARCH}
Installed-Size: ${INSTALLED_SIZE}
Maintainer: Sendil Kumar N <https://github.com/sendilkumarn/bloodguard>
Homepage: https://github.com/sendilkumarn/bloodguard
Description: Catch common dangerous actions by coding agents before they run
 A pure-Blood implementation of diffguard that analyses what a shell command
 would do and guards Claude Code, OpenAI Codex CLI, and Antigravity hooks
 locally with zero external network calls and no AI model.
EOF

mkdir -p "$OUT_DIR"
OUT_DEB="${OUT_DIR}/bloodguard_${VERSION}_${ARCH}.deb"
dpkg-deb --build --root-owner-group "$STAGE" "$OUT_DEB"
echo "Built $OUT_DEB"
