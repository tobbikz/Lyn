#!/usr/bin/env bash
# F-ASM-05/100 — Host ABI + ovf asm (no .c sources).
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
test -f "runtime/lyn_asm_ovf_${suf}.S"
if find . \( -path ./target -o -path ./.git \) -prune -o -name '*.c' -print -quit | grep -q .; then
  echo "E: .c sources still in tree" >&2
  find . \( -path ./target -o -path ./.git \) -prune -o -name '*.c' -print >&2
  exit 1
fi

OUT="${TMPDIR:-/tmp}/lyn_host_abi_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

cc -c -O2 "runtime/asm/lyn_host_abi_${suf}.S" -o "$OUT/lyn_host_abi.o"
cc -c -O2 -fPIC "runtime/lyn_asm_ovf_${suf}.S" -o "$OUT/ovf.o"
nm "$OUT/lyn_host_abi.o" >"$OUT/abi_nm.txt"
nm "$OUT/ovf.o" >"$OUT/ovf_nm.txt"
grep -E ' lyn_print$' "$OUT/abi_nm.txt" >/dev/null
grep -E ' lyn_int_add$' "$OUT/abi_nm.txt" >/dev/null
grep -E ' lyn_asm_add_ovf$' "$OUT/ovf_nm.txt" >/dev/null

"$LYN" --version | grep -q lyn
"$LYN" examples/hello.lyn >"$OUT/out.txt"
grep -F 'hello from lyn' "$OUT/out.txt" >/dev/null
"$LYN" hello-c >"$OUT/hc.txt"
grep -qi hello "$OUT/hc.txt"
"$LYN" arith-c >"$OUT/ac.txt"

cc -O2 "runtime/asm/lyn_ovf_driver_${suf}.S" "runtime/lyn_asm_ovf_${suf}.S" -o "$OUT/ovf_driver"
"$OUT/ovf_driver" >"$OUT/e513.txt"
grep -q E513 "$OUT/e513.txt"

echo "host_abi_c_smoke_ok (asm-only)"
echo "OK host_abi_c_smoke"
