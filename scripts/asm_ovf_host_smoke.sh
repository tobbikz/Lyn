#!/usr/bin/env bash
# F-ASM-15 — checked Host ABI arith via hand-asm ovf helpers + arith-c parity.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export LYN_ROOT="$ROOT"
if [[ -z "${LYN:-}" ]]; then
  if [[ -x "$ROOT/target/debug/lyn" ]]; then
    LYN="$ROOT/target/debug/lyn"
  else
    LYN="$(command -v lyn 2>/dev/null || true)"
  fi
fi
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing" >&2; exit 1; }

arch="$(uname -m)"
case "$arch" in
  x86_64|amd64) suf=x86_64 ;;
  aarch64|arm64) suf=aarch64 ;;
  *) echo "E: unsupported arch $arch" >&2; exit 1 ;;
esac
test -f "runtime/lyn_asm_ovf_${suf}.S"
test -f runtime/lyn_arith_asm.c
grep -q lyn_asm_add_ovf runtime/lyn_host_abi.c

OUT="${TMPDIR:-/tmp}/lyn_asm_ovf_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

cc -c -O2 -fPIC "runtime/lyn_asm_ovf_${suf}.S" -o "$OUT/ovf.o"
nm "$OUT/ovf.o" | grep -q ' lyn_asm_add_ovf$'
nm "$OUT/ovf.o" | grep -q ' lyn_asm_sub_ovf$'
nm "$OUT/ovf.o" | grep -q ' lyn_asm_mul_ovf$'

cc -O2 -std=c11 -Iruntime runtime/lyn_arith_asm.c \
  "runtime/lyn_kernel_i64_add_${suf}.S" \
  "runtime/lyn_kernel_i64_sub_${suf}.S" \
  "runtime/lyn_kernel_i64_mul_${suf}.S" \
  -o "$OUT/arith"
"$OUT/arith" >"$OUT/asm.txt"
"$LYN" corpus/wrapping_ok.lyn >"$OUT/lyn.txt"
diff -u "$OUT/lyn.txt" "$OUT/asm.txt"

cc -O2 -std=c11 runtime/lyn_cli_min.c -o "$OUT/lyn-c"
LYN_ROOT="$ROOT" "$OUT/lyn-c" arith-c >"$OUT/cli.txt"
diff -u "$OUT/lyn.txt" "$OUT/cli.txt"

# E513 evidence via hand-asm ovf (C frontend lacks full fact() overflow corpus)
cat >"$OUT/ovf_driver.c" <<'CEOF'
#include <stdint.h>
#include <stdio.h>
extern int lyn_asm_add_ovf(int64_t a, int64_t b, int64_t *out);
int main(void) {
  int64_t o = 0;
  if (!lyn_asm_add_ovf(INT64_MAX, 1, &o)) return 2;
  puts("E513");
  return 0;
}
CEOF
cc -O2 -std=c11 "$OUT/ovf_driver.c" "$OUT/ovf.o" -o "$OUT/ovf_driver"
"$OUT/ovf_driver" >"$OUT/ov.txt"
grep -q E513 "$OUT/ov.txt"

echo "asm_ovf_host_smoke_ok"
echo "OK asm_ovf_host_smoke"
