#!/usr/bin/env bash
# F-ASM-18 — lyn Mode::Run prefers C+asm frontend; falls back to Rust.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
[[ -x "$LYN" ]] || LYN="$(command -v lyn)"
[[ -x "$LYN" ]] || { echo "E: lyn missing" >&2; exit 1; }

OUT="${TMPDIR:-/tmp}/lyn_c_prefer_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

# C-capable files must match Rust (and exercise prefer-C path)
for f in examples/hello.lyn corpus/hello.lyn examples/arith_mul.lyn corpus/wrapping_ok.lyn examples/print_int.lyn corpus/control.lyn corpus/for_range.lyn corpus/match_int.lyn corpus/enum_cmp_dense.lyn; do
  "$LYN" "$f" >"$OUT/c.txt"
  LYN_FORCE_RUST=1 "$LYN" "$f" >"$OUT/r.txt"
  diff -u "$OUT/r.txt" "$OUT/c.txt"
done

# Unsupported file still works via Rust fallback
"$LYN" corpus/label.lyn >"$OUT/lab.txt"
grep -qx public "$OUT/lab.txt"

echo "c_frontend_prefer_smoke_ok"
echo "OK c_frontend_prefer_smoke"
