#!/bin/sh
set -eu

REPO="${BLOODGUARD_REPO:-sendilkumarn/bloodguard}"
VERSION="${BLOODGUARD_VERSION:-latest}"
PREFIX="${PREFIX:-$HOME/.local/bin}"
FROM_SOURCE=0

for arg in "$@"; do
    case "$arg" in
        --from-source) FROM_SOURCE=1 ;;
        --help|-h)
            cat <<EOF
Usage: install.sh [--from-source]

Installs bloodguard to \$PREFIX (default: \$HOME/.local/bin).

Options:
  --from-source   Build from local checkout using the Blood toolchain

Environment variables:
  PREFIX              Install directory (default: \$HOME/.local/bin)
  BLOODGUARD_VERSION  Release tag to install (default: latest, e.g. v0.1.0)
  BLOODGUARD_REPO     GitHub repository (default: sendilkumarn/bloodguard)
EOF
            exit 0
            ;;
        *)
            echo "bloodguard: unknown option '$arg'" >&2
            exit 1
            ;;
    esac
done

install_from_source() {
    if ! command -v blood >/dev/null 2>&1; then
        echo "bloodguard: 'blood' toolchain not found in PATH" >&2
        echo "Install Blood via: curl -fsSL https://blood-lang.org/install.sh | sh" >&2
        exit 1
    fi

    echo "Checking and testing bloodguard..."
    blood check
    blood test

    echo "Building release binary..."
    mkdir -p "$PREFIX"
    blood build --release -o "$PREFIX/bloodguard"
    chmod +x "$PREFIX/bloodguard"
    echo "Installed bloodguard to $PREFIX/bloodguard"
}

detect_target() {
    OS="$(uname -s)"
    ARCH="$(uname -m)"
    case "$OS" in
        Linux)  OS_PART="unknown-linux-gnu" ;;
        Darwin) OS_PART="apple-darwin" ;;
        *)
            echo "bloodguard: unsupported OS '$OS'" >&2
            exit 1
            ;;
    esac
    case "$ARCH" in
        x86_64|amd64)  ARCH_PART="x86_64" ;;
        arm64|aarch64) ARCH_PART="aarch64" ;;
        *)
            echo "bloodguard: unsupported architecture '$ARCH'" >&2
            exit 1
            ;;
    esac
    echo "${ARCH_PART}-${OS_PART}"
}

sha256_file() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    else
        echo ""
    fi
}

install_from_release() {
    if ! command -v curl >/dev/null 2>&1; then
        echo "bloodguard: 'curl' is required to download release binaries" >&2
        exit 1
    fi

    TARGET="$(detect_target)"
    if [ "$VERSION" = "latest" ]; then
        TAG="$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" \
            | sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
        if [ -z "$TAG" ]; then
            echo "bloodguard: could not determine latest release tag from GitHub" >&2
            exit 1
        fi
    else
        TAG="$VERSION"
    fi

    ARCHIVE="bloodguard-${TAG}-${TARGET}.tar.gz"
    BASE_URL="https://github.com/${REPO}/releases/download/${TAG}"
    TMPDIR="$(mktemp -d)"
    trap 'rm -rf "$TMPDIR"' EXIT

    echo "Downloading ${ARCHIVE}..."
    curl -fsSL "${BASE_URL}/${ARCHIVE}" -o "${TMPDIR}/${ARCHIVE}"

    if curl -fsSL "${BASE_URL}/SHA256SUMS.txt" -o "${TMPDIR}/SHA256SUMS.txt" 2>/dev/null; then
        EXPECTED="$(awk -v f="$ARCHIVE" '$2 == f || $2 == ("*" f) {print $1}' "${TMPDIR}/SHA256SUMS.txt" | head -n 1)"
        ACTUAL="$(sha256_file "${TMPDIR}/${ARCHIVE}")"
        if [ -n "$EXPECTED" ] && [ -n "$ACTUAL" ]; then
            if [ "$EXPECTED" != "$ACTUAL" ]; then
                echo "bloodguard: checksum mismatch for ${ARCHIVE}" >&2
                exit 1
            fi
            echo "Verified SHA-256 checksum."
        fi
    fi

    tar -xzf "${TMPDIR}/${ARCHIVE}" -C "$TMPDIR"
    mkdir -p "$PREFIX"
    install -m 755 "${TMPDIR}/bloodguard" "${PREFIX}/bloodguard"
    echo "Installed bloodguard ${TAG} to ${PREFIX}/bloodguard"
}

if [ "$FROM_SOURCE" -eq 1 ]; then
    install_from_source
elif [ -f "./package.blood" ] && command -v blood >/dev/null 2>&1; then
    install_from_source
else
    install_from_release
fi

echo "Run 'bloodguard doctor' or 'bloodguard init' to connect your coding agents."
