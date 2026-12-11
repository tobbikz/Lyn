#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export LYN_ROOT="$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test ! -f "$ROOT/crates/lyn/src/kernel_profile.rs"
test -f "$ROOT/runtime/asm/lyn_kernels_bench_${suf}.S"
OUT="${TMPDIR:-/tmp}/lyn_ksmoke_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
cc -O2 "$ROOT/runtime/asm/lyn_kernels_bench_${suf}.S" \
  "$ROOT/runtime/lyn_kernel_i64_add_${suf}.S" \
  "$ROOT/runtime/lyn_kernel_i64_sub_${suf}.S" \
  "$ROOT/runtime/lyn_kernel_i64_mul_${suf}.S" \
  -o "$OUT/bench"
"$OUT/bench" add >/dev/null
"$OUT/bench" mul >/dev/null
"$ROOT/scripts/build_lyn_c.sh" >/dev/null
"$ROOT/target/debug/lyn" kernel-profile | grep -q lyn_kernel_i64_mul
echo "OK asm_kernel_smoke"
