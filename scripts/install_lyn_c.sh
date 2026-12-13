#!/usr/bin/env bash
# F-ASM-100 — install asm CLI to ~/.local/bin (or LYN_INSTALL_ROOT).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
suf="$("$ROOT/scripts/lyn_arch.sh")"
src="$ROOT/runtime/asm/lyn_cli_min_${suf}.S"
test -f "$src"
prefix="${LYN_INSTALL_ROOT:-$HOME/.local}"
bindir="$prefix/bin"
mkdir -p "$bindir"
TMP="${TMPDIR:-/tmp}/lyn_install_$$"
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT
cc -O2 "$src" -o "$TMP/lyn_cli_min"
install -m 0755 "$TMP/lyn_cli_min" "$bindir/lyn-c"
install -m 0755 "$TMP/lyn_cli_min" "$bindir/lyn"
echo "→ installed: $bindir/lyn (+ lyn-c)"
"$bindir/lyn" --version
