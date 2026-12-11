#!/usr/bin/env bash
# F-ASM-101 — freestanding --version: no libc.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test -f "runtime/asm/lyn_fs_${suf}.S"

OUT="${TMPDIR:-/tmp}/f_asm_101_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

./scripts/build_lyn_fs.sh "$OUT/lyn" "$OUT/lyn-hosted"
"$OUT/lyn" --version | grep -qx 'lyn 1.0.0'
"$OUT/lyn" -V | grep -qx 'lyn 1.0.0'
"$OUT/lyn" version | grep -qx 'lyn 1.0.0'

# Static / no libc.so (ldd exits 1 on static binaries)
ldd_out="$(ldd "$OUT/lyn" 2>&1 || true)"
if ! echo "$ldd_out" | grep -qi 'not a dynamic'; then
  if echo "$ldd_out" | grep -E 'libc\.so'; then
    echo "E: freestanding lyn still needs libc.so" >&2
    echo "$ldd_out" >&2
    exit 1
  fi
fi
if nm -D "$OUT/lyn" 2>/dev/null | grep -E ' printf$| puts$'; then
  echo "E: dynamic libc imports" >&2
  exit 1
fi


set +e
"$OUT/lyn" >"$OUT/usage.txt"
ec=$?
set -e
[[ "$ec" -eq 2 ]]
grep -q freestanding "$OUT/usage.txt"

echo "f_asm_101_smoke_ok"
echo "OK f_asm_101_smoke"
