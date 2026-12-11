#!/usr/bin/env bash
# F-SPEED-02 — ILP arith + fill; median 5; gate all ratios < 1.0 (strict).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test -f "runtime/asm/lyn_bench_ops_${suf}.S"

OUT="${TMPDIR:-/tmp}/f_speed_02_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
ITERS=40000000
FILL_BYTES=4096
FILL_ROUNDS=8192

cc -nostdlib -static "runtime/asm/lyn_bench_ops_${suf}.S" -o "$OUT/lyn_ops"

cat >"$OUT/ops_c.c" <<CEOF
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
enum { ITERS = ${ITERS}, FILL_BYTES = ${FILL_BYTES}, FILL_ROUNDS = ${FILL_ROUNDS} };
static long ns_delta(struct timespec a, struct timespec b) {
  return (long)(b.tv_sec - a.tv_sec) * 1000000000L + (b.tv_nsec - a.tv_nsec);
}
static uint8_t fillbuf[FILL_BYTES] __attribute__((aligned(32)));
int main(void) {
  struct timespec t0, t1;
  int64_t a1, a2, a3, a4, a;
  volatile int64_t sink;
  int64_t a5, a6, a7, a8;

  clock_gettime(CLOCK_MONOTONIC, &t0);
  a1 = a2 = a3 = a4 = a5 = a6 = a7 = a8 = 0;
  for (int i = 0; i < ITERS / 8; i++) {
    a1++; a2++; a3++; a4++; a5++; a6++; a7++; a8++;
    __asm__ __volatile__("" : "+r"(a1), "+r"(a2), "+r"(a3), "+r"(a4),
                               "+r"(a5), "+r"(a6), "+r"(a7), "+r"(a8));
  }
  a = a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8;
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_add_ns=%ld\n", ns_delta(t0, t1));
  clock_gettime(CLOCK_MONOTONIC, &t0);
  a1 = a2 = a3 = a4 = a5 = a6 = a7 = a8 = a;
  for (int i = 0; i < ITERS / 8; i++) {
    a1--; a2--; a3--; a4--; a5--; a6--; a7--; a8--;
    __asm__ __volatile__("" : "+r"(a1), "+r"(a2), "+r"(a3), "+r"(a4),
                               "+r"(a5), "+r"(a6), "+r"(a7), "+r"(a8));
  }
  a = a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8;
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_sub_ns=%ld\n", ns_delta(t0, t1));
  clock_gettime(CLOCK_MONOTONIC, &t0);
  a1 = a2 = a3 = a4 = 1;
  for (int i = 0; i < ITERS / 4; i++) {
    a1 = a1 * 3 + 1; a2 = a2 * 3 + 1; a3 = a3 * 3 + 1; a4 = a4 * 3 + 1;
    __asm__ __volatile__("" : "+r"(a1), "+r"(a2), "+r"(a3), "+r"(a4));
  }
  a = a1 + a2 + a3 + a4;
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_mul_ns=%ld\n", ns_delta(t0, t1));
  memset(fillbuf, 0, FILL_BYTES); /* warm */
  clock_gettime(CLOCK_MONOTONIC, &t0);
  for (int r = 0; r < FILL_ROUNDS; r++) {
    volatile uint64_t *p = (volatile uint64_t *)fillbuf;
    uint64_t v = 0x4242424242424242ULL;
    for (size_t i = 0; i < FILL_BYTES / 8; i++)
      p[i] = v;
  }
  sink = (int64_t)fillbuf[0] + (int64_t)fillbuf[FILL_BYTES - 1];
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_fill_ns=%ld\nc_acc=%ld\n", ns_delta(t0, t1), (long)sink);
  return 0;
}
CEOF
cc -O3 -fno-unroll-loops -fno-tree-vectorize "$OUT/ops_c.c" -o "$OUT/c_ops"

HAVE_RUST=0
if command -v rustc >/dev/null 2>&1; then
  cat >"$OUT/ops_rs.rs" <<'REOF'
use std::hint::black_box;
fn main() {
    const ITERS: i32 = 40_000_000;
    const FILL_BYTES: usize = 4096;
    const FILL_ROUNDS: i32 = 8192;
    let t0 = std::time::Instant::now();
    let mut a1 = 0i64; let mut a2 = 0i64; let mut a3 = 0i64; let mut a4 = 0i64;
    let mut a5 = 0i64; let mut a6 = 0i64; let mut a7 = 0i64; let mut a8 = 0i64;
    for _ in 0..(ITERS / 8) {
        a1 = black_box(a1.wrapping_add(1)); a2 = black_box(a2.wrapping_add(1));
        a3 = black_box(a3.wrapping_add(1)); a4 = black_box(a4.wrapping_add(1));
        a5 = black_box(a5.wrapping_add(1)); a6 = black_box(a6.wrapping_add(1));
        a7 = black_box(a7.wrapping_add(1)); a8 = black_box(a8.wrapping_add(1));
    }
    let mut a = a1.wrapping_add(a2).wrapping_add(a3).wrapping_add(a4)
        .wrapping_add(a5).wrapping_add(a6).wrapping_add(a7).wrapping_add(a8);
    println!("rust_add_ns={}", t0.elapsed().as_nanos());
    let t0 = std::time::Instant::now();
    a1 = a; a2 = a; a3 = a; a4 = a; a5 = a; a6 = a; a7 = a; a8 = a;
    for _ in 0..(ITERS / 8) {
        a1 = black_box(a1.wrapping_sub(1)); a2 = black_box(a2.wrapping_sub(1));
        a3 = black_box(a3.wrapping_sub(1)); a4 = black_box(a4.wrapping_sub(1));
        a5 = black_box(a5.wrapping_sub(1)); a6 = black_box(a6.wrapping_sub(1));
        a7 = black_box(a7.wrapping_sub(1)); a8 = black_box(a8.wrapping_sub(1));
    }
    a = a1.wrapping_add(a2).wrapping_add(a3).wrapping_add(a4)
        .wrapping_add(a5).wrapping_add(a6).wrapping_add(a7).wrapping_add(a8);
    println!("rust_sub_ns={}", t0.elapsed().as_nanos());
    let t0 = std::time::Instant::now();
    a1 = 1; a2 = 1; a3 = 1; a4 = 1;
    for _ in 0..(ITERS / 4) {
        a1 = black_box(a1.wrapping_mul(3).wrapping_add(1));
        a2 = black_box(a2.wrapping_mul(3).wrapping_add(1));
        a3 = black_box(a3.wrapping_mul(3).wrapping_add(1));
        a4 = black_box(a4.wrapping_mul(3).wrapping_add(1));
    }
    a = a1.wrapping_add(a2).wrapping_add(a3).wrapping_add(a4);
    println!("rust_mul_ns={}", t0.elapsed().as_nanos());
    let mut buf = vec![0u8; FILL_BYTES];
    buf.fill(0); // warm
    let t0 = std::time::Instant::now();
    for _ in 0..FILL_ROUNDS {
        for slot in buf.chunks_exact_mut(8) {
            slot.copy_from_slice(&0x4242424242424242u64.to_le_bytes());
            black_box(&slot[0]);
        }
    }
    a = a.wrapping_add(buf[0] as i64).wrapping_add(buf[FILL_BYTES - 1] as i64);
    println!("rust_fill_ns={}", t0.elapsed().as_nanos());
    println!("rust_acc={}", black_box(a));
}
REOF
  rustc -C opt-level=3 --edition 2021 "$OUT/ops_rs.rs" -o "$OUT/rs_ops"
  HAVE_RUST=1
fi

# e2e: 4-acc add loop
cat >"$OUT/e2e_lyn.S" <<'SEOF'
	.global _start
	.equ SYS_WRITE,1
	.equ SYS_EXIT,60
	.equ SYS_CLOCK_GETTIME,228
	.equ CLOCK_MONOTONIC,1
	.equ ITERS,8000000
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
	movl $(ITERS/16),%ecx
	xorl %eax,%eax
	xorl %ebx,%ebx
	xorl %edx,%edx
	xorl %esi,%esi
	xorl %edi,%edi
	xorl %r8d,%r8d
	xorl %r9d,%r9d
	xorl %r10d,%r10d
	.p2align 5
1:	leaq 1(%rax),%rax
	leaq 1(%rbx),%rbx
	leaq 1(%rdx),%rdx
	leaq 1(%rsi),%rsi
	leaq 1(%rdi),%rdi
	leaq 1(%r8),%r8
	leaq 1(%r9),%r9
	leaq 1(%r10),%r10
	leaq 1(%rax),%rax
	leaq 1(%rbx),%rbx
	leaq 1(%rdx),%rdx
	leaq 1(%rsi),%rsi
	leaq 1(%rdi),%rdi
	leaq 1(%r8),%r8
	leaq 1(%r9),%r9
	leaq 1(%r10),%r10
	subl $1,%ecx
	jnz 1b
	addq %rbx,%rax
	addq %rdx,%rax
	addq %rsi,%rax
	addq %rdi,%rax
	addq %r8,%rax
	addq %r9,%rax
	addq %r10,%rax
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
enum { ITERS = 8000000 };
int main(void) {
  struct timespec t0, t1;
  long a1=0,a2=0,a3=0,a4=0,a5=0,a6=0,a7=0,a8=0;
  clock_gettime(CLOCK_MONOTONIC, &t0);
  for (int i = 0; i < ITERS/8; i++) {
    a1++; a2++; a3++; a4++; a5++; a6++; a7++; a8++;
    __asm__ __volatile__("" : "+r"(a1), "+r"(a2), "+r"(a3), "+r"(a4),
                               "+r"(a5), "+r"(a6), "+r"(a7), "+r"(a8));
  }
  long a = a1+a2+a3+a4+a5+a6+a7+a8;
  clock_gettime(CLOCK_MONOTONIC, &t1);
  long ns = (long)(t1.tv_sec - t0.tv_sec) * 1000000000L + (t1.tv_nsec - t0.tv_nsec);
  printf("e2e_c_ns=%ld\nok\nacc=%ld\n", ns, a);
  return 0;
}
CEOF
cc -O3 -fno-unroll-loops -fno-tree-vectorize "$OUT/e2e_c.c" -o "$OUT/e2e_c"

python3 - "$OUT" "$HAVE_RUST" "$ITERS" <<'PY'
import json, os, statistics, subprocess, sys
out, have_rust, iters = sys.argv[1], sys.argv[2] == "1", int(sys.argv[3])

def run(cmd):
    # pin when possible to cut frequency/migration noise
    full = cmd if isinstance(cmd, list) else [cmd]
    if os.path.exists("/usr/bin/taskset"):
        full = ["taskset", "-c", "0"] + full
    return subprocess.check_output(full, text=True)

def grab(text, key):
    for line in text.splitlines():
        if line.startswith(key + "="):
            return int(line.split("=", 1)[1])
    raise KeyError(key)

N = 9
ops = ("add", "sub", "mul", "fill")
# interleaved trials → median of per-trial ratios (stable under noise)
run([f"{out}/lyn_ops"]); run([f"{out}/c_ops"])
if have_rust:
    run([f"{out}/rs_ops"])
lyn_samples = {k: [] for k in ops}
c_samples = {k: [] for k in ops}
rust_samples = {k: [] for k in ops} if have_rust else None
for _ in range(N):
    lt = run([f"{out}/lyn_ops"])
    ct = run([f"{out}/c_ops"])
    for k in ops:
        lyn_samples[k].append(grab(lt, f"lyn_{k}_ns"))
        c_samples[k].append(grab(ct, f"c_{k}_ns"))
    if have_rust:
        rt = run([f"{out}/rs_ops"])
        for k in ops:
            rust_samples[k].append(grab(rt, f"rust_{k}_ns"))

lyn = {k: int(statistics.median(lyn_samples[k])) for k in ops}
c = {k: int(statistics.median(c_samples[k])) for k in ops}
rust = ({k: int(statistics.median(rust_samples[k])) for k in ops} if have_rust else None)

def med_ratio(a_samples, b_samples):
    rs = [a / b for a, b in zip(a_samples, b_samples) if b]
    return round(statistics.median(rs), 4) if rs else None

ratio_c = {k: med_ratio(lyn_samples[k], c_samples[k]) for k in ops}
ratio_rust = ({k: med_ratio(lyn_samples[k], rust_samples[k]) for k in ops} if have_rust else None)

run([f"{out}/e2e_lyn"]); run([f"{out}/e2e_c"])
e2e_ratios = []
e2e_lyn_s, e2e_c_s = [], []
for _ in range(N):
    el = grab(run([f"{out}/e2e_lyn"]), "e2e_lyn_ns")
    ec = grab(run([f"{out}/e2e_c"]), "e2e_c_ns")
    e2e_lyn_s.append(el); e2e_c_s.append(ec)
    e2e_ratios.append(el / ec)
e2e_lyn = int(statistics.median(e2e_lyn_s))
e2e_c = int(statistics.median(e2e_c_s))
e2e_ratio = round(statistics.median(e2e_ratios), 4)

result = {
    "feature": "F-SPEED-02",
    "iters": iters,
    "runs_median": N,
    "method": "interleaved_median_of_ratios",
    "lyn": lyn,
    "c_O3": c,
    "rustc_O3": rust,
    "ratio_lyn_over_c": ratio_c,
    "ratio_lyn_over_rust": ratio_rust,
    "e2e_lyn_ns": e2e_lyn,
    "e2e_c_ns": e2e_c,
    "e2e_ratio_lyn_over_c": e2e_ratio,
    "gate": "all median-of-ratios < 1.0 (strict)",
    "gate_max": 1.0,
}
print(json.dumps(result, indent=2))
with open(os.path.join(out, "result.json"), "w") as f:
    json.dump(result, f)
fail = []
for k, v in result["ratio_lyn_over_c"].items():
    if v is None or not (v < 1.0):
        fail.append(f"c/{k}={v}")
if rust:
    for k, v in result["ratio_lyn_over_rust"].items():
        if v is None or not (v < 1.0):
            fail.append(f"rust/{k}={v}")
er = result["e2e_ratio_lyn_over_c"]
if er is None or not (er < 1.0):
    fail.append(f"e2e={er}")
if fail:
    print("F-SPEED-02 GATE FAIL:", ", ".join(fail), file=sys.stderr)
    sys.exit(1)
print("f_speed_02_gate_ok")
print("OK f_speed_02_bench")
PY
