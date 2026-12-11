#!/usr/bin/env bash
# F-ASM-11/16/17 — hello + arith_mul + wrapping_ok without Rust (C + hand-asm).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OUT="${TMPDIR:-/tmp}/lyn_run_hello_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

arch="$(uname -m)"
case "$arch" in
  x86_64|amd64) suf=x86_64 ;;
  aarch64|arm64) suf=aarch64 ;;
  *) echo "E: arch $arch" >&2; exit 1 ;;
esac

cc -O2 -std=c11 runtime/lyn_parse_hello.c -o "$OUT/parse"
cc -O2 -std=c11 runtime/lyn_check_hello.c -o "$OUT/check"
cc -O2 -std=c11 -Iruntime runtime/lyn_run_hello.c \
  "runtime/lyn_kernel_i64_add_${suf}.S" \
  "runtime/lyn_kernel_i64_sub_${suf}.S" \
  "runtime/lyn_kernel_i64_mul_${suf}.S" \
  "runtime/lyn_asm_cmp_${suf}.S" \
  -o "$OUT/run"

"$OUT/parse" examples/hello.lyn >"$OUT/ast.txt"
"$OUT/check" "$OUT/ast.txt" | grep -q '^check_ok '
"$OUT/run" "$OUT/ast.txt" >"$OUT/out.txt"
grep -qx 'hello from lyn' "$OUT/out.txt"

"$OUT/parse" corpus/hello.lyn >"$OUT/dense_ast.txt"
"$OUT/check" "$OUT/dense_ast.txt" | grep -q '^check_ok '
"$OUT/run" "$OUT/dense_ast.txt" >"$OUT/dense_out.txt"
diff -u "$OUT/out.txt" "$OUT/dense_out.txt"

"$OUT/parse" examples/arith_mul.lyn >"$OUT/arith_ast.txt"
diff -u pack/hello_arith_mul_ast_gold.txt "$OUT/arith_ast.txt"
"$OUT/check" "$OUT/arith_ast.txt" | grep -q 'kind=stack'
"$OUT/run" "$OUT/arith_ast.txt" >"$OUT/arith_out.txt"
grep -qx '42' "$OUT/arith_out.txt"

"$OUT/parse" corpus/wrapping_ok.lyn >"$OUT/wrap_ast.txt"
diff -u pack/wrapping_ok_ast_gold.txt "$OUT/wrap_ast.txt"
"$OUT/check" "$OUT/wrap_ast.txt" | grep -q 'kind=stack'
"$OUT/run" "$OUT/wrap_ast.txt" >"$OUT/wrap_out.txt"

LYN_BIN="$ROOT/target/debug/lyn"
[[ -x "$LYN_BIN" ]] || LYN_BIN="$(command -v lyn)"
"$LYN_BIN" examples/hello.lyn >"$OUT/lyn.txt"
diff -u "$OUT/out.txt" "$OUT/lyn.txt"
"$LYN_BIN" examples/arith_mul.lyn >"$OUT/lyn_arith.txt"
diff -u "$OUT/arith_out.txt" "$OUT/lyn_arith.txt"
"$LYN_BIN" corpus/wrapping_ok.lyn >"$OUT/lyn_wrap.txt"
diff -u "$OUT/wrap_out.txt" "$OUT/lyn_wrap.txt"

"$OUT/parse" corpus/control.lyn >"$OUT/ctl_ast.txt"
diff -u pack/control_ast_gold.txt "$OUT/ctl_ast.txt"
"$OUT/check" "$OUT/ctl_ast.txt" | grep -q 'kind=stack'
"$OUT/run" "$OUT/ctl_ast.txt" >"$OUT/ctl_out.txt"
grep -qx 'looped' "$OUT/ctl_out.txt"
"$LYN_BIN" corpus/control.lyn >"$OUT/lyn_ctl.txt"
diff -u "$OUT/ctl_out.txt" "$OUT/lyn_ctl.txt"

"$OUT/parse" corpus/for_range.lyn >"$OUT/fr_ast.txt"
diff -u pack/for_range_ast_gold.txt "$OUT/fr_ast.txt"
"$OUT/run" "$OUT/fr_ast.txt" >"$OUT/fr_out.txt"
"$LYN_BIN" corpus/for_range.lyn >"$OUT/lyn_fr.txt"
diff -u "$OUT/fr_out.txt" "$OUT/lyn_fr.txt"

"$OUT/parse" corpus/match_int.lyn >"$OUT/mi_ast.txt"
diff -u pack/match_int_ast_gold.txt "$OUT/mi_ast.txt"
"$OUT/run" "$OUT/mi_ast.txt" >"$OUT/mi_out.txt"
"$LYN_BIN" corpus/match_int.lyn >"$OUT/lyn_mi.txt"
diff -u "$OUT/mi_out.txt" "$OUT/lyn_mi.txt"

echo "asm_run_hello_smoke_ok"
echo "OK asm_run_hello_smoke"
