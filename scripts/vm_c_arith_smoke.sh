#!/usr/bin/env bash
# F-ASM-03 G4 — arith via runtime C lyn_int_* / kernels (F-ASM-99: no Rust vm.rs).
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

test ! -e crates/lyn/src/vm.rs
test ! -d crates/lyn
grep -q 'lyn_int_add' runtime/lyn_host_abi.c
test -f runtime/lyn_arith_asm.c

OUT="${TMPDIR:-/tmp}/lyn_vm_c_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

for src in examples/hello.lyn corpus/wrapping_ok.lyn; do
  "$LYN" "$src" >"$OUT/out.txt"
  grep -E . "$OUT/out.txt" >/dev/null
done

# Single C frontend path ≡ arith-c (no separate --vm on C CLI)
"$LYN" corpus/wrapping_ok.lyn >"$OUT/run.txt"
"$LYN" arith-c >"$OUT/arith.txt"
diff -u "$OUT/run.txt" "$OUT/arith.txt"

echo "vm_c_arith_smoke_ok"
echo "OK vm_c_arith_smoke"
