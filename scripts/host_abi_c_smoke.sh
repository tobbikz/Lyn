#!/usr/bin/env bash
# F-ASM-05 G2 — Host ABI object + ovf asm (F-ASM-99: no crates/lyn).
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

test -f runtime/lyn_host_abi.c
if [[ -d crates/lyn ]]; then
  echo "E: crates/lyn still present (F-ASM-99)" >&2
  exit 1
fi

OUT="${TMPDIR:-/tmp}/lyn_host_abi_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

arch="$(uname -m)"
case "$arch" in
  x86_64|amd64) suf=x86_64 ;;
  aarch64|arm64) suf=aarch64 ;;
  *) echo "E: unsupported arch $arch" >&2; exit 1 ;;
esac
test -f "runtime/lyn_asm_ovf_${suf}.S"
grep -q lyn_asm_add_ovf runtime/lyn_host_abi.c
cc -c -O2 -std=c11 runtime/lyn_host_abi.c -o "$OUT/lyn_host_abi.o"
cc -c -O2 -fPIC "runtime/lyn_asm_ovf_${suf}.S" -o "$OUT/ovf.o"
nm "$OUT/lyn_host_abi.o" >"$OUT/abi_nm.txt"
nm "$OUT/ovf.o" >"$OUT/ovf_nm.txt"
grep -E ' lyn_print$' "$OUT/abi_nm.txt" >/dev/null
grep -E ' lyn_int_add$' "$OUT/abi_nm.txt" >/dev/null
grep -E ' lyn_int_sub$' "$OUT/abi_nm.txt" >/dev/null
grep -E ' lyn_int_mul$' "$OUT/abi_nm.txt" >/dev/null
grep -E ' lyn_asm_add_ovf$' "$OUT/ovf_nm.txt" >/dev/null
grep -E ' lyn_asm_mul_ovf$' "$OUT/ovf_nm.txt" >/dev/null

"$LYN" --version | grep -q lyn
"$LYN" examples/hello.lyn >"$OUT/out.txt"
grep -F 'hello from lyn' "$OUT/out.txt" >/dev/null
"$LYN" hello-c >"$OUT/hc.txt"
grep -qi hello "$OUT/hc.txt"
"$LYN" arith-c >"$OUT/ac.txt"

# E513 evidence: hand-asm ovf returns 1 on INT64_MAX+1
cat >"$OUT/ovf_driver.c" <<'CEOF'
#include <stdint.h>
#include <stdio.h>
extern int lyn_asm_add_ovf(int64_t a, int64_t b, int64_t *out);
int main(void) {
  int64_t o = 0;
  if (!lyn_asm_add_ovf(INT64_MAX, 1, &o)) {
    fprintf(stderr, "expected overflow\n");
    return 2;
  }
  puts("E513");
  return 0;
}
CEOF
cc -O2 -std=c11 "$OUT/ovf_driver.c" "$OUT/ovf.o" -o "$OUT/ovf_driver"
"$OUT/ovf_driver" >"$OUT/e513.txt"
grep -q E513 "$OUT/e513.txt"

echo "host_abi_c_smoke_ok (C/asm only; crates/lyn gone)"
echo "OK host_abi_c_smoke"
