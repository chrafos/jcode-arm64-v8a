#!/usr/bin/env sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
SRC_BIN=""

if [ -f "$SCRIPT_DIR/jcode-arm64-v8a" ]; then
    SRC_BIN="$SCRIPT_DIR/jcode-arm64-v8a"
elif [ -f "$SCRIPT_DIR/jcode" ]; then
    SRC_BIN="$SCRIPT_DIR/jcode"
else
    echo "Error: jcode binary not found in $SCRIPT_DIR" >&2
    exit 1
fi

if [ -n "${PREFIX:-}" ]; then
    TARGET_DIR="$PREFIX/bin"
elif [ -d "/data/data/com.termux/files/usr/bin" ]; then
    TARGET_DIR="/data/data/com.termux/files/usr/bin"
else
    echo "Error: Termux PREFIX/bin not found. Run inside Termux or set PREFIX." >&2
    exit 1
fi

mkdir -p "$TARGET_DIR"
TARGET_BIN="$TARGET_DIR/jcode"

install -m 755 "$SRC_BIN" "$TARGET_BIN" 2>/dev/null || {
    cp -f "$SRC_BIN" "$TARGET_BIN"
    chmod +x "$TARGET_BIN"
}

echo "Installed jcode to $TARGET_BIN"
"$TARGET_BIN" --version || true
