#!/usr/bin/env bash
# F-ASM-12/13 — install C CLI via lyn_cli_min make install (primary `lyn` = C+asm).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export LYN_ROOT="$ROOT"
export LYN_INSTALL_ROOT="${LYN_INSTALL_ROOT:-$HOME/.local}"
TMP="${TMPDIR:-/tmp}/lyn_c_bootstrap_$$"
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT
cc -O2 -std=c11 "$ROOT/runtime/lyn_cli_min.c" -o "$TMP/lyn_cli_min"
LYN_ROOT="$ROOT" "$TMP/lyn_cli_min" make install
BIN="$LYN_INSTALL_ROOT/bin/lyn-c"
"$BIN" --version
echo "  tip: LYN_ROOT=$ROOT $BIN corpus/hello.lyn"
echo "OK install_lyn_c"
