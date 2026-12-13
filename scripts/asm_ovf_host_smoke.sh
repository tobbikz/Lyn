#!/usr/bin/env bash
# F-ASM-15/100 — checked ovf + arith-c parity (asm-only sources).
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

test -f "runtime/lyn_asm_ovf_${suf}.S"
test -f "runtime/asm/lyn_arith_asm_${suf}.S"

OUT="${TMPDIR:-/tmp}/lyn_asm_ovf_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

cc -c -O2 -fPIC "runtime/lyn_asm_ovf_${suf}.S" -o "$OUT/ovf.o"
nm "$OUT/ovf.o" | grep -q ' lyn_asm_add_ovf$'

cc -O2 "runtime/asm/lyn_arith_asm_${suf}.S" \
  "runtime/lyn_kernel_i64_add_${suf}.S" \
  "runtime/lyn_kernel_i64_sub_${suf}.S" \
  "runtime/lyn_kernel_i64_mul_${suf}.S" \
  -o "$OUT/arith"
"$OUT/arith" >"$OUT/asm.txt"
"$LYN" corpus/wrapping_ok.lyn >"$OUT/lyn.txt"
diff -u "$OUT/lyn.txt" "$OUT/asm.txt"

cc -O2 "runtime/asm/lyn_cli_min_${suf}.S" -o "$OUT/lyn-c"
LYN_ROOT="$ROOT" "$OUT/lyn-c" arith-c >"$OUT/cli.txt"
diff -u "$OUT/lyn.txt" "$OUT/cli.txt"

cc -O2 "runtime/asm/lyn_ovf_driver_${suf}.S" "$OUT/ovf.o" -o "$OUT/ovf_driver"
"$OUT/ovf_driver" >"$OUT/ov.txt"
grep -q E513 "$OUT/ov.txt"

echo "asm_ovf_host_smoke_ok"
echo "OK asm_ovf_host_smoke"
