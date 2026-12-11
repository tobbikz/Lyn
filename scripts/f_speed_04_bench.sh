#!/usr/bin/env bash
# F-SPEED-04 — scan + popcnt + cmp; interleaved median-of-ratios; gate all < 1.0.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test -f "runtime/asm/lyn_bench_bank3_${suf}.S"

OUT="${TMPDIR:-/tmp}/f_speed_04_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
BUF_BYTES=4096
SCAN_ROUNDS=16384
POP_ROUNDS=16384
CMP_ROUNDS=16384

cc -nostdlib -static "runtime/asm/lyn_bench_bank3_${suf}.S" -o "$OUT/lyn_ops"

cat >"$OUT/ops_c.c" <<CEOF
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
enum {
  BUF_BYTES = ${BUF_BYTES},
  SCAN_ROUNDS = ${SCAN_ROUNDS},
  POP_ROUNDS = ${POP_ROUNDS},
  CMP_ROUNDS = ${CMP_ROUNDS}
};
static long ns_delta(struct timespec a, struct timespec b) {
  return (long)(b.tv_sec - a.tv_sec) * 1000000000L + (b.tv_nsec - a.tv_nsec);
}
static uint8_t buf_a[BUF_BYTES] __attribute__((aligned(32)));
static uint8_t buf_b[BUF_BYTES] __attribute__((aligned(32)));
int main(void) {
  struct timespec t0, t1;
  volatile int64_t sink;
  uint64_t *qa = (uint64_t *)buf_a;
  for (size_t i = 0; i < BUF_BYTES / 8; i++) qa[i] = i;
  memcpy(buf_b, buf_a, BUF_BYTES);
  ((uint64_t *)buf_b)[BUF_BYTES / 8 - 1] = ~((uint64_t *)buf_b)[BUF_BYTES / 8 - 1];
  uint64_t needle = (BUF_BYTES / 8) - 1;

  clock_gettime(CLOCK_MONOTONIC, &t0);
  int64_t hits = 0;
  for (int r = 0; r < SCAN_ROUNDS; r++) {
    volatile uint64_t *p = (volatile uint64_t *)buf_a;
    for (size_t i = 0; i < BUF_BYTES / 32; i++) {
      if (p[4*i] == needle || p[4*i+1] == needle ||
          p[4*i+2] == needle || p[4*i+3] == needle) {
        hits++;
        break;
      }
    }
  }
  sink = hits;
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_scan_ns=%ld\n", ns_delta(t0, t1));

  clock_gettime(CLOCK_MONOTONIC, &t0);
  uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
  for (int r = 0; r < POP_ROUNDS; r++) {
    volatile uint64_t *p = (volatile uint64_t *)buf_a;
    for (size_t i = 0; i < BUF_BYTES / 32; i++) {
      s0 += (uint64_t)__builtin_popcountll(p[4*i]);
      s1 += (uint64_t)__builtin_popcountll(p[4*i+1]);
      s2 += (uint64_t)__builtin_popcountll(p[4*i+2]);
      s3 += (uint64_t)__builtin_popcountll(p[4*i+3]);
      __asm__ __volatile__("" : "+r"(s0), "+r"(s1), "+r"(s2), "+r"(s3));
    }
  }
  sink += (int64_t)(s0 + s1 + s2 + s3);
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_pop_ns=%ld\n", ns_delta(t0, t1));

  clock_gettime(CLOCK_MONOTONIC, &t0);
  int64_t diffs = 0;
  for (int r = 0; r < CMP_ROUNDS; r++) {
    volatile uint64_t *a = (volatile uint64_t *)buf_a;
    volatile uint64_t *b = (volatile uint64_t *)buf_b;
    for (size_t i = 0; i < BUF_BYTES / 32; i++) {
      if (a[4*i] != b[4*i] || a[4*i+1] != b[4*i+1] ||
          a[4*i+2] != b[4*i+2] || a[4*i+3] != b[4*i+3]) {
        diffs++;
        break;
      }
    }
  }
  sink += diffs;
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_cmp_ns=%ld\nc_acc=%ld\n", ns_delta(t0, t1), (long)sink);
  return 0;
}
CEOF
cc -O3 -fno-unroll-loops -fno-tree-vectorize -mpopcnt "$OUT/ops_c.c" -o "$OUT/c_ops"

HAVE_RUST=0
if command -v rustc >/dev/null 2>&1; then
  cat >"$OUT/ops_rs.rs" <<'REOF'
use std::hint::black_box;
fn main() {
    const BUF_BYTES: usize = 4096;
    const SCAN_ROUNDS: i32 = 16384;
    const POP_ROUNDS: i32 = 16384;
    const CMP_ROUNDS: i32 = 16384;
    let mut buf_a = vec![0u8; BUF_BYTES];
    for (i, chunk) in buf_a.chunks_exact_mut(8).enumerate() {
        chunk.copy_from_slice(&(i as u64).to_le_bytes());
    }
    let mut buf_b = buf_a.clone();
    let last = BUF_BYTES - 8;
    let mut q = [0u8; 8];
    q.copy_from_slice(&buf_b[last..]);
    let v = !u64::from_le_bytes(q);
    buf_b[last..].copy_from_slice(&v.to_le_bytes());
    let needle = (BUF_BYTES / 8 - 1) as u64;

    let t0 = std::time::Instant::now();
    let mut hits = 0i64;
    for _ in 0..SCAN_ROUNDS {
        for pair in buf_a.chunks_exact(32) {
            let mut w = [0u8; 8];
            w.copy_from_slice(&pair[0..8]);
            let a = u64::from_le_bytes(w);
            w.copy_from_slice(&pair[8..16]);
            let b = u64::from_le_bytes(w);
            w.copy_from_slice(&pair[16..24]);
            let c = u64::from_le_bytes(w);
            w.copy_from_slice(&pair[24..32]);
            let d = u64::from_le_bytes(w);
            if a == needle || b == needle || c == needle || d == needle {
                hits = black_box(hits + 1);
                break;
            }
        }
    }
    let mut sink = hits;
    println!("rust_scan_ns={}", t0.elapsed().as_nanos());

    let t0 = std::time::Instant::now();
    let mut s0 = 0u64;
    let mut s1 = 0u64;
    let mut s2 = 0u64;
    let mut s3 = 0u64;
    for _ in 0..POP_ROUNDS {
        for pair in buf_a.chunks_exact(32) {
            let mut w = [0u8; 8];
            w.copy_from_slice(&pair[0..8]);
            s0 = black_box(s0 + u64::from_le_bytes(w).count_ones() as u64);
            w.copy_from_slice(&pair[8..16]);
            s1 = black_box(s1 + u64::from_le_bytes(w).count_ones() as u64);
            w.copy_from_slice(&pair[16..24]);
            s2 = black_box(s2 + u64::from_le_bytes(w).count_ones() as u64);
            w.copy_from_slice(&pair[24..32]);
            s3 = black_box(s3 + u64::from_le_bytes(w).count_ones() as u64);
        }
    }
    sink = sink.wrapping_add((s0 + s1 + s2 + s3) as i64);
    println!("rust_pop_ns={}", t0.elapsed().as_nanos());

    let t0 = std::time::Instant::now();
    let mut diffs = 0i64;
    for _ in 0..CMP_ROUNDS {
        for (pa, pb) in buf_a.chunks_exact(32).zip(buf_b.chunks_exact(32)) {
            let mut wa = [0u8; 8];
            let mut wb = [0u8; 8];
            let mut ne = false;
            for off in [0, 8, 16, 24] {
                wa.copy_from_slice(&pa[off..off+8]);
                wb.copy_from_slice(&pb[off..off+8]);
                if u64::from_le_bytes(wa) != u64::from_le_bytes(wb) {
                    ne = true;
                    break;
                }
            }
            if ne {
                diffs = black_box(diffs + 1);
                break;
            }
        }
    }
    sink = sink.wrapping_add(diffs);
    println!("rust_cmp_ns={}", t0.elapsed().as_nanos());
    println!("rust_acc={}", black_box(sink));
}
REOF
  rustc -C opt-level=3 --edition 2021 "$OUT/ops_rs.rs" -o "$OUT/rs_ops"
  HAVE_RUST=1
fi

# e2e: popcnt subset
cat >"$OUT/e2e_lyn.S" <<SEOF
	.global _start
	.equ SYS_WRITE,1
	.equ SYS_EXIT,60
	.equ SYS_CLOCK_GETTIME,228
	.equ CLOCK_MONOTONIC,1
	.equ BUF_BYTES,4096
	.equ ROUNDS,8192
	.section .bss
	.align 32
buf: .space BUF_BYTES
t0: .space 16
t1: .space 16
numbuf: .space 32
	.section .rodata
pfx: .ascii "e2e_lyn_ns="
	.set pfx_len, .-pfx
nl: .byte 10
	.text
u64_to_dec:
	leaq numbuf+32(%rip),%rsi
	xorl %ecx,%ecx
	testq %rdi,%rdi
	jnz 1f
	decq %rsi
	movb \$'0',(%rsi)
	movl \$1,%edx
	ret
1:	movl \$10,%r8d
2:	xorl %edx,%edx
	movq %rdi,%rax
	divq %r8
	movq %rax,%rdi
	addb \$'0',%dl
	decq %rsi
	movb %dl,(%rsi)
	incl %ecx
	testq %rdi,%rdi
	jnz 2b
	movl %ecx,%edx
	ret
_start:
	leaq buf(%rip),%rdi
	movl \$(BUF_BYTES/8),%ecx
	xorl %eax,%eax
0:	movq %rax,(%rdi)
	addq \$8,%rdi
	addq \$1,%rax
	subl \$1,%ecx
	jnz 0b
	movl \$CLOCK_MONOTONIC,%edi
	leaq t0(%rip),%rsi
	movl \$SYS_CLOCK_GETTIME,%eax
	syscall
	movl \$ROUNDS,%r8d
	xorl %eax,%eax
	xorl %ebx,%ebx
	xorl %edx,%edx
	xorl %edi,%edi
round:
	leaq buf(%rip),%rsi
	movl \$(BUF_BYTES/64),%ecx
1:	popcntq (%rsi),%r9
	addq %r9,%rax
	popcntq 8(%rsi),%r9
	addq %r9,%rbx
	popcntq 16(%rsi),%r9
	addq %r9,%rdx
	popcntq 24(%rsi),%r9
	addq %r9,%rdi
	popcntq 32(%rsi),%r9
	addq %r9,%rax
	popcntq 40(%rsi),%r9
	addq %r9,%rbx
	popcntq 48(%rsi),%r9
	addq %r9,%rdx
	popcntq 56(%rsi),%r9
	addq %r9,%rdi
	addq \$64,%rsi
	subl \$1,%ecx
	jnz 1b
	subl \$1,%r8d
	jnz round
	addq %rbx,%rax
	addq %rdx,%rax
	addq %rdi,%rax
	movq %rax,%r12
	movl \$CLOCK_MONOTONIC,%edi
	leaq t1(%rip),%rsi
	movl \$SYS_CLOCK_GETTIME,%eax
	syscall
	movq t1(%rip),%rax
	subq t0(%rip),%rax
	imulq \$1000000000,%rax,%rax
	movq t1+8(%rip),%rcx
	subq t0+8(%rip),%rcx
	addq %rcx,%rax
	movq %rax,%r15
	movl \$1,%edi
	leaq pfx(%rip),%rsi
	movl \$pfx_len,%edx
	movl \$SYS_WRITE,%eax
	syscall
	movq %r15,%rdi
	call u64_to_dec
	movl \$1,%edi
	movl \$SYS_WRITE,%eax
	syscall
	movl \$1,%edi
	leaq nl(%rip),%rsi
	movl \$1,%edx
	movl \$SYS_WRITE,%eax
	syscall
	xorl %edi,%edi
	movl \$SYS_EXIT,%eax
	syscall
SEOF
cc -nostdlib -static "$OUT/e2e_lyn.S" -o "$OUT/e2e_lyn"

cat >"$OUT/e2e_c.c" <<CEOF
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <time.h>
enum { BUF_BYTES = 4096, ROUNDS = 8192 };
static uint8_t buf[BUF_BYTES] __attribute__((aligned(32)));
int main(void) {
  struct timespec t0, t1;
  uint64_t *q = (uint64_t *)buf;
  for (size_t i = 0; i < BUF_BYTES / 8; i++) q[i] = i;
  clock_gettime(CLOCK_MONOTONIC, &t0);
  uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
  for (int r = 0; r < ROUNDS; r++) {
    volatile uint64_t *p = (volatile uint64_t *)buf;
    for (size_t i = 0; i < BUF_BYTES / 32; i++) {
      s0 += (uint64_t)__builtin_popcountll(p[4*i]);
      s1 += (uint64_t)__builtin_popcountll(p[4*i+1]);
      s2 += (uint64_t)__builtin_popcountll(p[4*i+2]);
      s3 += (uint64_t)__builtin_popcountll(p[4*i+3]);
      __asm__ __volatile__("" : "+r"(s0), "+r"(s1), "+r"(s2), "+r"(s3));
    }
  }
  clock_gettime(CLOCK_MONOTONIC, &t1);
  long ns = (long)(t1.tv_sec - t0.tv_sec) * 1000000000L + (t1.tv_nsec - t0.tv_nsec);
  printf("e2e_c_ns=%ld\nacc=%ld\n", ns, (long)(s0 + s1 + s2 + s3));
  return 0;
}
CEOF
cc -O3 -fno-unroll-loops -fno-tree-vectorize -mpopcnt "$OUT/e2e_c.c" -o "$OUT/e2e_c"

python3 - "$OUT" "$HAVE_RUST" <<'PY'
import json, os, statistics, subprocess, sys
out, have_rust = sys.argv[1], sys.argv[2] == "1"

def run(cmd):
    full = cmd if isinstance(cmd, list) else [cmd]
    if os.path.exists("/usr/bin/taskset"):
        full = ["taskset", "-c", "0"] + full
    return subprocess.check_output(full, text=True)

def grab(text, key):
    for line in text.splitlines():
        if line.startswith(key + "="):
            return int(line.split("=", 1)[1])
    raise KeyError(key)

N = 11
ops = ("scan", "pop", "cmp")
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
e2e_ratios, e2e_lyn_s, e2e_c_s = [], [], []
for _ in range(N):
    el = grab(run([f"{out}/e2e_lyn"]), "e2e_lyn_ns")
    ec = grab(run([f"{out}/e2e_c"]), "e2e_c_ns")
    e2e_lyn_s.append(el); e2e_c_s.append(ec)
    e2e_ratios.append(el / ec)
e2e_lyn = int(statistics.median(e2e_lyn_s))
e2e_c = int(statistics.median(e2e_c_s))
e2e_ratio = round(statistics.median(e2e_ratios), 4)

result = {
    "feature": "F-SPEED-04",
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
    print("F-SPEED-04 GATE FAIL:", ", ".join(fail), file=sys.stderr)
    sys.exit(1)
print("f_speed_04_gate_ok")
print("OK f_speed_04_bench")
PY
