#!/usr/bin/env bash
# F-ASM-06 G5 — arith via runtime C/asm (F-ASM-99: no Rust eval.rs).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export LYN_ROOT="$ROOT"
if [[ -z "${LYN:-}" ]]; then
  if [[ -x "$ROOT/target/debug/lyn" ]]; then
    LYN="$ROOT/target/debug/lyn"
  elif [[ -x "$ROOT/target/release/lyn" ]]; then
    LYN="$ROOT/target/release/lyn"
  else
    LYN="$(command -v lyn 2>/dev/null || true)"
  fi
fi
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing" >&2; exit 1; }

test ! -e crates/lyn/src/eval.rs
test ! -d crates/lyn
grep -q lyn_int_add runtime/lyn_host_abi.c
test -f runtime/lyn_arith_asm.c

OUT="${TMPDIR:-/tmp}/lyn_eval_c_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

"$LYN" examples/hello.lyn >"$OUT/h.txt"
grep -qi hello "$OUT/h.txt"

"$LYN" corpus/wrapping_ok.lyn >"$OUT/w_lyn.txt"
"$LYN" arith-c >"$OUT/w_arith.txt"
diff -u "$OUT/w_lyn.txt" "$OUT/w_arith.txt"

arch="$(uname -m)"
case "$arch" in
  x86_64|amd64) suf=x86_64 ;;
  aarch64|arm64) suf=aarch64 ;;
  *) echo "E: unsupported arch $arch" >&2; exit 1 ;;
esac
cc -O2 -std=c11 -Iruntime runtime/lyn_arith_asm.c \
  "runtime/lyn_kernel_i64_add_${suf}.S" \
  "runtime/lyn_kernel_i64_sub_${suf}.S" \
  "runtime/lyn_kernel_i64_mul_${suf}.S" \
  -o "$OUT/arith"
"$OUT/arith" >"$OUT/w_asm.txt"
diff -u "$OUT/w_lyn.txt" "$OUT/w_asm.txt"

echo "eval_c_arith_smoke_ok"
echo "OK eval_c_arith_smoke"
