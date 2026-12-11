#!/usr/bin/env bash
# F-ASM-13 — full dogfood CLI without crates/lync (C+asm only).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# DoD: no Rust CLI sources under crates/lync
if [[ -d crates/lync ]]; then
  rs=$(find crates/lync -name '*.rs' 2>/dev/null | wc -l | tr -d ' ')
  if [[ "$rs" != "0" ]]; then
    echo "E: F-ASM-13 wants 0 .rs under crates/lync (found $rs)" >&2
    find crates/lync -name '*.rs' >&2
    exit 1
  fi
fi

OUT="${TMPDIR:-/tmp}/f_asm_13_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

# Build without cargo
./scripts/build_lyn_c.sh "$OUT/lyn"
"$OUT/lyn" --version | grep -qx 'lyn 1.0.0'

export LYN_ROOT="$ROOT"
export LYN_INSTALL_ROOT="$OUT/prefix"

"$OUT/lyn" demo | grep -q 'C frontend'
"$OUT/lyn" hello-c | grep -qx 'hello from lyn'
"$OUT/lyn" corpus/hello.lyn | grep -qx 'hello from lyn'
"$OUT/lyn" make
test -x "$OUT/prefix/bin/lyn-c"
"$OUT/lyn" make install
test -x "$OUT/prefix/bin/lyn"
"$OUT/prefix/bin/lyn" --version | grep -qx 'lyn 1.0.0'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn" demo | grep -q 'C frontend'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn" test | grep -q 'passed=8'
LYN_ROOT="$ROOT" "$OUT/prefix/bin/lyn" kernel-profile | grep -q '"impl_lang": "asm"'

# make must not invoke cargo
if command -v strace >/dev/null 2>&1; then
  strace -f -e execve -o "$OUT/strace.txt" \
    env LYN_ROOT="$ROOT" LYN_INSTALL_ROOT="$OUT/prefix2" \
    "$OUT/lyn" make install >/dev/null 2>&1 || true
  if grep -E 'execve\(".*/cargo"' "$OUT/strace.txt" >/dev/null 2>&1; then
    echo "E: make install still exec'd cargo" >&2
    exit 1
  fi
fi

echo "f_asm_13_smoke_ok"
echo "OK f_asm_13_smoke"
