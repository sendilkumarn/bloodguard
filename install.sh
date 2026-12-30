#!/bin/sh
set -eu

PREFIX="${PREFIX:-$HOME/.local/bin}"

if ! command -v blood >/dev/null 2>&1; then
    echo "bloodguard: 'blood' toolchain not found in PATH" >&2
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
echo "Run 'bloodguard doctor' or 'bloodguard init' to connect your coding agents."
