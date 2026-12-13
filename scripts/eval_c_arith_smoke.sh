#!/usr/bin/env bash
# F-ASM-06/100 — arith via asm (no Rust/C sources).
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

test ! -d crates/lyn
test ! -e runtime/lyn_arith_asm.c
test -f "runtime/asm/lyn_arith_asm_${suf}.S"

OUT="${TMPDIR:-/tmp}/lyn_eval_c_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

"$LYN" examples/hello.lyn >"$OUT/h.txt"
grep -qi hello "$OUT/h.txt"
"$LYN" corpus/wrapping_ok.lyn >"$OUT/w_lyn.txt"
"$LYN" arith-c >"$OUT/w_arith.txt"
diff -u "$OUT/w_lyn.txt" "$OUT/w_arith.txt"

cc -O2 "runtime/asm/lyn_arith_asm_${suf}.S" \
  "runtime/lyn_kernel_i64_add_${suf}.S" \
  "runtime/lyn_kernel_i64_sub_${suf}.S" \
  "runtime/lyn_kernel_i64_mul_${suf}.S" \
  -o "$OUT/arith"
"$OUT/arith" >"$OUT/w_asm.txt"
diff -u "$OUT/w_lyn.txt" "$OUT/w_asm.txt"

echo "eval_c_arith_smoke_ok"
echo "OK eval_c_arith_smoke"
