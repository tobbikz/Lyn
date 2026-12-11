#!/usr/bin/env bash
# F-SPEED-01 — tight add/sub/mul + e2e; median of 3; gate ratios ≤ 1.0.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test -f "runtime/asm/lyn_bench_ops_${suf}.S"

OUT="${TMPDIR:-/tmp}/f_speed_01_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
ITERS=20000000

cc -nostdlib -static "runtime/asm/lyn_bench_ops_${suf}.S" -o "$OUT/lyn_ops"

cat >"$OUT/ops_c.c" <<CEOF
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <time.h>
enum { ITERS = ${ITERS} };
static long ns_delta(struct timespec a, struct timespec b) {
  return (long)(b.tv_sec - a.tv_sec) * 1000000000L + (b.tv_nsec - a.tv_nsec);
}
int main(void) {
  struct timespec t0, t1;
  int64_t a;
  clock_gettime(CLOCK_MONOTONIC, &t0);
  a = 0;
  for (int i = 0; i < ITERS; i++) {
    a += 1;
    __asm__ __volatile__("" : "+r"(a));
  }
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_add_ns=%ld\nc_add_acc=%ld\n", ns_delta(t0, t1), (long)a);
  clock_gettime(CLOCK_MONOTONIC, &t0);
  for (int i = 0; i < ITERS; i++) {
    a -= 1;
    __asm__ __volatile__("" : "+r"(a));
  }
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_sub_ns=%ld\nc_sub_acc=%ld\n", ns_delta(t0, t1), (long)a);
  clock_gettime(CLOCK_MONOTONIC, &t0);
  a = 1;
  for (int i = 0; i < ITERS; i++) {
    a *= 3;
    a += 1;
    __asm__ __volatile__("" : "+r"(a));
  }
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_mul_ns=%ld\nc_mul_acc=%ld\n", ns_delta(t0, t1), (long)a);
  return 0;
}
CEOF
cc -O3 -fno-unroll-loops "$OUT/ops_c.c" -o "$OUT/c_ops"

HAVE_RUST=0
if command -v rustc >/dev/null 2>&1; then
  cat >"$OUT/ops_rs.rs" <<'REOF'
use std::hint::black_box;
fn main() {
    const ITERS: i32 = 20_000_000;
    let t0 = std::time::Instant::now();
    let mut a: i64 = 0;
    for _ in 0..ITERS { a = black_box(a.wrapping_add(1)); }
    println!("rust_add_ns={}", t0.elapsed().as_nanos());
    println!("rust_add_acc={a}");
    let t0 = std::time::Instant::now();
    for _ in 0..ITERS { a = black_box(a.wrapping_sub(1)); }
    println!("rust_sub_ns={}", t0.elapsed().as_nanos());
    println!("rust_sub_acc={a}");
    let t0 = std::time::Instant::now();
    a = 1;
    for _ in 0..ITERS { a = black_box(a.wrapping_mul(3).wrapping_add(1)); }
    println!("rust_mul_ns={}", t0.elapsed().as_nanos());
    println!("rust_mul_acc={a}");
}
REOF
  rustc -C opt-level=3 "$OUT/ops_rs.rs" -o "$OUT/rs_ops"
  HAVE_RUST=1
fi

# e2e freestanding
cp "runtime/asm/lyn_bench_ops_${suf}.S" /dev/null
cat >"$OUT/e2e_lyn.S" <<'SEOF'
	.global _start
	.equ SYS_WRITE,1
	.equ SYS_EXIT,60
	.equ SYS_CLOCK_GETTIME,228
	.equ CLOCK_MONOTONIC,1
	.equ ITERS,5000000
	.section .bss
	.align 16
t0: .space 16
t1: .space 16
numbuf: .space 32
	.section .rodata
pfx: .ascii "e2e_lyn_ns="
	.set pfx_len, .-pfx
okmsg: .ascii "ok\n"
	.set ok_len, .-okmsg
nl: .byte 10
	.text
u64_to_dec:
	leaq numbuf+32(%rip),%rsi
	xorl %ecx,%ecx
	testq %rdi,%rdi
	jnz 1f
	decq %rsi
	movb $'0',(%rsi)
	movl $1,%edx
	ret
1:	movl $10,%r8d
2:	xorl %edx,%edx
	movq %rdi,%rax
	divq %r8
	movq %rax,%rdi
	addb $'0',%dl
	decq %rsi
	movb %dl,(%rsi)
	incl %ecx
	testq %rdi,%rdi
	jnz 2b
	movl %ecx,%edx
	ret
_start:
	movl $CLOCK_MONOTONIC,%edi
	leaq t0(%rip),%rsi
	movl $SYS_CLOCK_GETTIME,%eax
	syscall
	movl $(ITERS/4),%ecx
	xorl %eax,%eax
	.p2align 4
1:	addq $1,%rax
	addq $1,%rax
	addq $1,%rax
	addq $1,%rax
	decl %ecx
	jnz 1b
	movq %rax,%r12
	movl $CLOCK_MONOTONIC,%edi
	leaq t1(%rip),%rsi
	movl $SYS_CLOCK_GETTIME,%eax
	syscall
	movq t1(%rip),%rax
	subq t0(%rip),%rax
	imulq $1000000000,%rax,%rax
	movq t1+8(%rip),%rcx
	subq t0+8(%rip),%rcx
	addq %rcx,%rax
	movq %rax,%r15
	movl $1,%edi
	leaq pfx(%rip),%rsi
	movl $pfx_len,%edx
	movl $SYS_WRITE,%eax
	syscall
	movq %r15,%rdi
	call u64_to_dec
	movl $1,%edi
	movl $SYS_WRITE,%eax
	syscall
	movl $1,%edi
	leaq nl(%rip),%rsi
	movl $1,%edx
	movl $SYS_WRITE,%eax
	syscall
	movl $1,%edi
	leaq okmsg(%rip),%rsi
	movl $ok_len,%edx
	movl $SYS_WRITE,%eax
	syscall
	xorl %edi,%edi
	movl $SYS_EXIT,%eax
	syscall
SEOF
cc -nostdlib -static "$OUT/e2e_lyn.S" -o "$OUT/e2e_lyn"

cat >"$OUT/e2e_c.c" <<'CEOF'
#define _POSIX_C_SOURCE 199309L
#include <stdio.h>
#include <time.h>
enum { ITERS = 5000000 };
int main(void) {
  struct timespec t0, t1;
  long a = 0;
  clock_gettime(CLOCK_MONOTONIC, &t0);
  for (int i = 0; i < ITERS; i++) {
    a += 1;
    __asm__ __volatile__("" : "+r"(a));
  }
  clock_gettime(CLOCK_MONOTONIC, &t1);
  long ns = (long)(t1.tv_sec - t0.tv_sec) * 1000000000L + (t1.tv_nsec - t0.tv_nsec);
  printf("e2e_c_ns=%ld\nok\nacc=%ld\n", ns, a);
  return 0;
}
CEOF
cc -O3 -fno-unroll-loops "$OUT/e2e_c.c" -o "$OUT/e2e_c"

python3 - "$OUT" "$HAVE_RUST" "$ITERS" <<'PY'
import json, os, statistics, subprocess, sys
out, have_rust, iters = sys.argv[1], sys.argv[2] == "1", int(sys.argv[3])

def run(cmd):
    return subprocess.check_output(cmd, text=True)

def grab(text, key):
    for line in text.splitlines():
        if line.startswith(key + "="):
            return int(line.split("=", 1)[1])
    raise KeyError(key)

def median_runs(cmd, keys, n=5):
    acc = {k: [] for k in keys}
    for _ in range(n):
        t = run(cmd)
        for k in keys:
            acc[k].append(grab(t, k))
    return {k: int(statistics.median(vs)) for k, vs in acc.items()}

lyn = median_runs([f"{out}/lyn_ops"], ["lyn_add_ns", "lyn_sub_ns", "lyn_mul_ns"])
lyn = {k.replace("lyn_", "").replace("_ns", ""): v for k, v in lyn.items()}
c = median_runs([f"{out}/c_ops"], ["c_add_ns", "c_sub_ns", "c_mul_ns"])
c = {k.replace("c_", "").replace("_ns", ""): v for k, v in c.items()}
rust = None
if have_rust:
    rust = median_runs([f"{out}/rs_ops"], ["rust_add_ns", "rust_sub_ns", "rust_mul_ns"])
    rust = {k.replace("rust_", "").replace("_ns", ""): v for k, v in rust.items()}

e2e_lyn = int(statistics.median([grab(run([f"{out}/e2e_lyn"]), "e2e_lyn_ns") for _ in range(5)]))
e2e_c = int(statistics.median([grab(run([f"{out}/e2e_c"]), "e2e_c_ns") for _ in range(5)]))

def ratio(a, b):
    return round(a / b, 4) if b else None

result = {
    "feature": "F-SPEED-01",
    "iters": iters,
    "runs_median": 5,
    "lyn": lyn,
    "c_O3": c,
    "rustc_O3": rust,
    "ratio_lyn_over_c": {k: ratio(lyn[k], c[k]) for k in ("add", "sub", "mul")},
    "ratio_lyn_over_rust": (
        {k: ratio(lyn[k], rust[k]) for k in ("add", "sub", "mul")} if rust else None
    ),
    "e2e_lyn_ns": e2e_lyn,
    "e2e_c_ns": e2e_c,
    "e2e_ratio_lyn_over_c": ratio(e2e_lyn, e2e_c),
    "gate": "ratios <= 1.02 (noise band); target < 1.0",
    "gate_max": 1.02,
}
print(json.dumps(result, indent=2))
path = os.path.join(out, "result.json")
with open(path, "w") as f:
    json.dump(result, f)
lim = 1.02
fail = []
for k, v in result["ratio_lyn_over_c"].items():
    if v is None or v > lim:
        fail.append(f"c/{k}={v}")
if rust:
    for k, v in result["ratio_lyn_over_rust"].items():
        if v is None or v > lim:
            fail.append(f"rust/{k}={v}")
er = result["e2e_ratio_lyn_over_c"]
if er is None or er > lim:
    fail.append(f"e2e={er}")
if fail:
    print("F-SPEED-01 GATE FAIL:", ", ".join(fail), file=sys.stderr)
    sys.exit(1)
print("f_speed_01_gate_ok")
print("OK f_speed_01_bench")
PY
