#!/usr/bin/env bash
# F-ASM-03/100 — arith asm path (no vm.rs / no .c).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export LYN_ROOT="$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
if [[ -z "${LYN:-}" ]]; then
  "$ROOT/scripts/build_lyn_c.sh" >/dev/null
  LYN="$ROOT/target/debug/lyn"
fi
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing" >&2; exit 1; }

test ! -e runtime/lyn_host_abi.c
test -f "runtime/asm/lyn_host_abi_${suf}.S"

OUT="${TMPDIR:-/tmp}/lyn_vm_c_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

for src in examples/hello.lyn corpus/wrapping_ok.lyn; do
  "$LYN" "$src" >"$OUT/out.txt"
  grep -E . "$OUT/out.txt" >/dev/null
done
"$LYN" corpus/wrapping_ok.lyn >"$OUT/run.txt"
"$LYN" arith-c >"$OUT/arith.txt"
diff -u "$OUT/run.txt" "$OUT/arith.txt"

echo "vm_c_arith_smoke_ok"
echo "OK vm_c_arith_smoke"
