#!/usr/bin/env bash
# F-LANG-08 — measured hot-path add bench: Lyn asm freestanding vs C vs Rust (tmp only).
# Prints JSON; no speed claims without these numbers.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test -f "runtime/asm/lyn_bench_add_${suf}.S"
test -f "runtime/lyn_kernel_i64_add_${suf}.S"

OUT="${TMPDIR:-/tmp}/f_lang_08_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

ITERS=5000000

cc -nostdlib -static -O2 \
  "runtime/asm/lyn_bench_add_${suf}.S" \
  "runtime/lyn_kernel_i64_add_${suf}.S" \
  -o "$OUT/lyn_bench"
lyn_line="$("$OUT/lyn_bench")"
lyn_ns="${lyn_line#lyn_asm_ns=}"
lyn_ns_per=$(awk -v t="$lyn_ns" -v n="$ITERS" 'BEGIN{printf "%.3f", t/n}')

# C competitor in /tmp only (not in-tree source)
cat >"$OUT/add_c.c" <<CEOF
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <time.h>
enum { ITERS = ${ITERS} };
static int64_t __attribute__((noinline)) add1(int64_t a) { return a + 1; }
int main(void) {
  struct timespec t0, t1;
  clock_gettime(CLOCK_MONOTONIC, &t0);
  int64_t a = 0;
  for (int i = 0; i < ITERS; i++) a = add1(a);
  clock_gettime(CLOCK_MONOTONIC, &t1);
  long ns = (long)(t1.tv_sec - t0.tv_sec) * 1000000000L + (t1.tv_nsec - t0.tv_nsec);
  printf("c_ns=%ld\\nc_acc=%ld\\n", ns, (long)a);
  return 0;
}
CEOF
cc -O2 "$OUT/add_c.c" -o "$OUT/c_bench"
c_line="$("$OUT/c_bench" | grep '^c_ns=')"
c_ns="${c_line#c_ns=}"
c_ns_per=$(awk -v t="$c_ns" -v n="$ITERS" 'BEGIN{printf "%.3f", t/n}')

rust_ns=""
rust_ns_per=""
if command -v rustc >/dev/null 2>&1; then
  cat >"$OUT/add_rs.rs" <<'REOF'
#[inline(never)]
fn add1(a: i64) -> i64 { a.wrapping_add(1) }
fn main() {
    let iters: u64 = 5_000_000;
    let t0 = std::time::Instant::now();
    let mut a: i64 = 0;
    let mut i = 0u64;
    while i < iters {
        a = add1(a);
        i += 1;
    }
    let ns = t0.elapsed().as_nanos();
    println!("rust_ns={ns}");
    println!("rust_acc={a}");
}
REOF
  rustc -C opt-level=2 "$OUT/add_rs.rs" -o "$OUT/rs_bench"
  rust_line="$("$OUT/rs_bench" | grep '^rust_ns=')"
  rust_ns="${rust_line#rust_ns=}"
  rust_ns_per=$(awk -v t="$rust_ns" -v n="$ITERS" 'BEGIN{printf "%.3f", t/n}')
fi

ratio_c=$(awk -v a="$lyn_ns" -v b="$c_ns" 'BEGIN{if(b+0>0)printf "%.3f", a/b; else print "na"}')
ratio_r="na"
if [[ -n "$rust_ns" ]]; then
  ratio_r=$(awk -v a="$lyn_ns" -v b="$rust_ns" 'BEGIN{if(b+0>0)printf "%.3f", a/b; else print "na"}')
fi

python3 - <<PY
import json
print(json.dumps({
  "feature": "F-LANG-08",
  "iters": ${ITERS},
  "op": "i64_add_loop",
  "lyn_asm_ns": int("${lyn_ns}"),
  "lyn_asm_ns_per_op": float("${lyn_ns_per}"),
  "c_O2_ns": int("${c_ns}"),
  "c_O2_ns_per_op": float("${c_ns_per}"),
  "rustc_O_ns": (int("${rust_ns}") if "${rust_ns}" not in ("",) else None),
  "rustc_O_ns_per_op": (float("${rust_ns_per}") if "${rust_ns_per}" not in ("",) else None),
  "ratio_lyn_over_c": "${ratio_c}",
  "ratio_lyn_over_rust": "${ratio_r}",
  "note": "lower ns is faster; ratio>1 means Lyn slower than baseline",
}, indent=2))
PY

echo "f_lang_08_bench_ok"
echo "OK f_lang_08_bench"
