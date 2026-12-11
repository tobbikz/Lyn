#!/usr/bin/env bash
# F-ASM-02 G3 — AOT lowers wrapping_* via C/asm kernels; stdout ≡ eval.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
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

SRC=corpus/wrapping_ok.lyn
OUT="${TMPDIR:-/tmp}/lyn_aot_wrap_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

"$LYN" "$SRC" >"$OUT/eval.txt"
"$LYN" --build "$OUT/bin" "$SRC"
"$OUT/bin" >"$OUT/aot.txt"
diff -u "$OUT/eval.txt" "$OUT/aot.txt"

nm "$OUT/bin" >"$OUT/nm.txt"
grep -E ' lyn_kernel_i64_add$' "$OUT/nm.txt" >/dev/null
grep -E ' lyn_kernel_i64_sub$' "$OUT/nm.txt" >/dev/null
grep -E ' lyn_kernel_i64_mul$' "$OUT/nm.txt" >/dev/null

echo "aot_wrapping_smoke_ok"
echo "OK aot_wrapping_smoke"
