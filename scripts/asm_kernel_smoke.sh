#!/usr/bin/env bash
# F-ASM-01 / F-ASM-14 / F-ASM-99 — hand-asm kernels + C CLI kernel-profile (no Rust driver).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$(./scripts/resolve_lyn.sh)}"
[[ -x "${LYN}" ]] || { echo "E: lyn missing — ./scripts/build_lyn_c.sh" >&2; exit 1; }

arch="$(uname -m)"
case "$arch" in
  x86_64|amd64) suf=x86_64 ;;
  aarch64|arm64) suf=aarch64 ;;
  *) echo "E: unsupported arch $arch for F-ASM-14" >&2; exit 1 ;;
esac
for k in add sub mul; do
  test -f "$ROOT/runtime/lyn_kernel_i64_${k}_${suf}.S"
done
test -f "$ROOT/runtime/lyn_kernels.h"
test -f "$ROOT/runtime/lyn_kernels_bench.c"
# F-ASM-99: Rust kernel_profile.rs peeled — driver is C CLI
test ! -f "$ROOT/crates/lyn/src/kernel_profile.rs"

OUT="${TMPDIR:-/tmp}/lyn_asm_kernel_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
cc -O2 -std=c11 -D_POSIX_C_SOURCE=199309L -I"$ROOT/runtime" \
  "$ROOT/runtime/lyn_kernels_bench.c" \
  "$ROOT/runtime/lyn_kernel_i64_add_${suf}.S" \
  "$ROOT/runtime/lyn_kernel_i64_sub_${suf}.S" \
  "$ROOT/runtime/lyn_kernel_i64_mul_${suf}.S" \
  -o "$OUT/bench"
"$OUT/bench" add | grep -q '^kernel=add '
"$OUT/bench" sub | grep -q '^kernel=sub '
"$OUT/bench" mul | grep -q '^kernel=mul '

export LYN_ROOT="$ROOT"
out=$("$LYN" kernel-profile)
echo "$out" | grep -q '"lyn_kernel_i64_add"'
echo "$out" | grep -q '"lyn_kernel_i64_mul"'
echo "$out" | grep -A6 '"kernel": "lyn_kernel_i64_add"' | grep -q '"impl_lang": "asm"'
echo "$out" | grep -A6 '"kernel": "lyn_kernel_i64_mul"' | grep -q '"impl_lang": "asm"'
echo "$out" | grep -q '\.S'

echo "asm_kernel_smoke_ok arch=$arch"
echo "OK asm_kernel_smoke"
