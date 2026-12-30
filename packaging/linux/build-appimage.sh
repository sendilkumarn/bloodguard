#!/bin/sh
set -eu

VERSION="${VERSION:-0.1.0}"
ARCH="${ARCH:-$(uname -m)}"
BINARY="${BINARY:-./bloodguard}"
OUT_DIR="${OUT_DIR:-dist}"

if [ ! -x "$BINARY" ]; then
    echo "bloodguard: binary not found or not executable at '$BINARY'" >&2
    exit 1
fi

if ! command -v appimagetool >/dev/null 2>&1; then
    echo "bloodguard: 'appimagetool' not found in PATH" >&2
    echo "Download from https://github.com/AppImage/appimagetool/releases" >&2
    exit 1
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

APPDIR="$STAGE/bloodguard.AppDir"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/icons/hicolor/512x512/apps"

install -m 755 "$BINARY" "$APPDIR/usr/bin/bloodguard"
install -m 644 assets/logo.png "$APPDIR/bloodguard.png"
install -m 644 assets/logo.png "$APPDIR/usr/share/icons/hicolor/512x512/apps/bloodguard.png"

cat > "$APPDIR/AppRun" <<'EOF'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/bin/bloodguard" "$@"
EOF
chmod +x "$APPDIR/AppRun"

cat > "$APPDIR/bloodguard.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=bloodguard
Comment=Catch common dangerous actions by coding agents before they run
Exec=bloodguard
Icon=bloodguard
Terminal=true
Categories=Development;Security;Utility;
EOF

mkdir -p "$OUT_DIR"
OUT_APPIMAGE="${OUT_DIR}/bloodguard-${VERSION}-${ARCH}.AppImage"
ARCH="$ARCH" appimagetool "$APPDIR" "$OUT_APPIMAGE"
echo "Built $OUT_APPIMAGE"
