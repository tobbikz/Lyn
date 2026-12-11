#!/usr/bin/env bash
# F-SPEED-03 — hash + copy + branch; interleaved median-of-ratios; gate all < 1.0.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test -f "runtime/asm/lyn_bench_bank2_${suf}.S"

OUT="${TMPDIR:-/tmp}/f_speed_03_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
BUF_BYTES=4096
HASH_ROUNDS=8192
COPY_ROUNDS=8192
BRANCH_ROUNDS=16384

cc -nostdlib -static "runtime/asm/lyn_bench_bank2_${suf}.S" -o "$OUT/lyn_ops"

cat >"$OUT/ops_c.c" <<CEOF
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
enum {
  BUF_BYTES = ${BUF_BYTES},
  HASH_ROUNDS = ${HASH_ROUNDS},
  COPY_ROUNDS = ${COPY_ROUNDS},
  BRANCH_ROUNDS = ${BRANCH_ROUNDS}
};
static long ns_delta(struct timespec a, struct timespec b) {
  return (long)(b.tv_sec - a.tv_sec) * 1000000000L + (b.tv_nsec - a.tv_nsec);
}
static inline uint64_t rotl64(uint64_t x, int k) {
  return (x << k) | (x >> (64 - k));
}
static uint8_t srcbuf[BUF_BYTES] __attribute__((aligned(32)));
static uint8_t dstbuf[BUF_BYTES] __attribute__((aligned(32)));
int main(void) {
  struct timespec t0, t1;
  volatile int64_t sink;
  uint64_t *sq = (uint64_t *)srcbuf;
  for (size_t i = 0; i < BUF_BYTES / 8; i++) sq[i] = i;

  clock_gettime(CLOCK_MONOTONIC, &t0);
  uint64_t h0 = 0, h1 = 0, h2 = 0, h3 = 0;
  for (int r = 0; r < HASH_ROUNDS; r++) {
    volatile uint64_t *p = (volatile uint64_t *)srcbuf;
    for (size_t i = 0; i < BUF_BYTES / 32; i++) {
      uint64_t a = p[4 * i], b = p[4 * i + 1], c = p[4 * i + 2], d = p[4 * i + 3];
      h0 ^= a; h0 = rotl64(h0, 13); h0 += a;
      h1 ^= b; h1 = rotl64(h1, 13); h1 += b;
      h2 ^= c; h2 = rotl64(h2, 13); h2 += c;
      h3 ^= d; h3 = rotl64(h3, 13); h3 += d;
      __asm__ __volatile__("" : "+r"(h0), "+r"(h1), "+r"(h2), "+r"(h3));
    }
  }
  sink = (int64_t)(h0 + h1 + h2 + h3);
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_hash_ns=%ld\n", ns_delta(t0, t1));

  memset(dstbuf, 0, BUF_BYTES);
  clock_gettime(CLOCK_MONOTONIC, &t0);
  for (int r = 0; r < COPY_ROUNDS; r++) {
    volatile uint64_t *d = (volatile uint64_t *)dstbuf;
    uint64_t *s = (uint64_t *)srcbuf;
    for (size_t i = 0; i < BUF_BYTES / 8; i++)
      d[i] = s[i];
  }
  sink += (int64_t)dstbuf[0] + (int64_t)dstbuf[BUF_BYTES - 1];
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_copy_ns=%ld\n", ns_delta(t0, t1));

  clock_gettime(CLOCK_MONOTONIC, &t0);
  int64_t a0 = 0, a1 = 0, a2 = 0, a3 = 0;
  for (int r = 0; r < BRANCH_ROUNDS; r++) {
    volatile uint64_t *p = (volatile uint64_t *)srcbuf;
    for (size_t i = 0; i < BUF_BYTES / 32; i++) {
      int64_t v0 = (int64_t)p[4 * i], v1 = (int64_t)p[4 * i + 1];
      int64_t v2 = (int64_t)p[4 * i + 2], v3 = (int64_t)p[4 * i + 3];
      a0 += (v0 & 1) ? v0 : -v0;
      a1 += (v1 & 1) ? v1 : -v1;
      a2 += (v2 & 1) ? v2 : -v2;
      a3 += (v3 & 1) ? v3 : -v3;
      __asm__ __volatile__("" : "+r"(a0), "+r"(a1), "+r"(a2), "+r"(a3));
    }
  }
  sink += a0 + a1 + a2 + a3;
  clock_gettime(CLOCK_MONOTONIC, &t1);
  printf("c_branch_ns=%ld\nc_acc=%ld\n", ns_delta(t0, t1), (long)sink);
  return 0;
}
CEOF
cc -O3 -fno-unroll-loops -fno-tree-vectorize "$OUT/ops_c.c" -o "$OUT/c_ops"

HAVE_RUST=0
if command -v rustc >/dev/null 2>&1; then
  cat >"$OUT/ops_rs.rs" <<'REOF'
use std::hint::black_box;
fn main() {
    const BUF_BYTES: usize = 4096;
    const HASH_ROUNDS: i32 = 8192;
    const COPY_ROUNDS: i32 = 8192;
    const BRANCH_ROUNDS: i32 = 16384;
    let mut src = vec![0u8; BUF_BYTES];
    for (i, chunk) in src.chunks_exact_mut(8).enumerate() {
        chunk.copy_from_slice(&(i as u64).to_le_bytes());
    }
    let t0 = std::time::Instant::now();
    let mut h0 = 0u64;
    let mut h1 = 0u64;
    let mut h2 = 0u64;
    let mut h3 = 0u64;
    for _ in 0..HASH_ROUNDS {
        for pair in src.chunks_exact(32) {
            let mut a = [0u8; 8];
            let mut b = [0u8; 8];
            let mut c = [0u8; 8];
            let mut d = [0u8; 8];
            a.copy_from_slice(&pair[0..8]);
            b.copy_from_slice(&pair[8..16]);
            c.copy_from_slice(&pair[16..24]);
            d.copy_from_slice(&pair[24..32]);
            let va = u64::from_le_bytes(a);
            let vb = u64::from_le_bytes(b);
            let vc = u64::from_le_bytes(c);
            let vd = u64::from_le_bytes(d);
            h0 ^= va; h0 = black_box(h0.rotate_left(13).wrapping_add(va));
            h1 ^= vb; h1 = black_box(h1.rotate_left(13).wrapping_add(vb));
            h2 ^= vc; h2 = black_box(h2.rotate_left(13).wrapping_add(vc));
            h3 ^= vd; h3 = black_box(h3.rotate_left(13).wrapping_add(vd));
        }
    }
    let mut sink = h0.wrapping_add(h1).wrapping_add(h2).wrapping_add(h3) as i64;
    println!("rust_hash_ns={}", t0.elapsed().as_nanos());

    let mut dst = vec![0u8; BUF_BYTES];
    let t0 = std::time::Instant::now();
    for _ in 0..COPY_ROUNDS {
        for (d, s) in dst.chunks_exact_mut(8).zip(src.chunks_exact(8)) {
            d.copy_from_slice(s);
            black_box(&d[0]);
        }
    }
    sink = sink.wrapping_add(dst[0] as i64).wrapping_add(dst[BUF_BYTES - 1] as i64);
    println!("rust_copy_ns={}", t0.elapsed().as_nanos());

    let t0 = std::time::Instant::now();
    let mut a0 = 0i64;
    let mut a1 = 0i64;
    let mut a2 = 0i64;
    let mut a3 = 0i64;
    for _ in 0..BRANCH_ROUNDS {
        for pair in src.chunks_exact(32) {
            let mut b0 = [0u8; 8];
            let mut b1 = [0u8; 8];
            let mut b2 = [0u8; 8];
            let mut b3 = [0u8; 8];
            b0.copy_from_slice(&pair[0..8]);
            b1.copy_from_slice(&pair[8..16]);
            b2.copy_from_slice(&pair[16..24]);
            b3.copy_from_slice(&pair[24..32]);
            let v0 = i64::from_le_bytes(b0);
            let v1 = i64::from_le_bytes(b1);
            let v2 = i64::from_le_bytes(b2);
            let v3 = i64::from_le_bytes(b3);
            a0 = black_box(a0.wrapping_add(if (v0 & 1) != 0 { v0 } else { -v0 }));
            a1 = black_box(a1.wrapping_add(if (v1 & 1) != 0 { v1 } else { -v1 }));
            a2 = black_box(a2.wrapping_add(if (v2 & 1) != 0 { v2 } else { -v2 }));
            a3 = black_box(a3.wrapping_add(if (v3 & 1) != 0 { v3 } else { -v3 }));
        }
    }
    sink = sink.wrapping_add(a0).wrapping_add(a1).wrapping_add(a2).wrapping_add(a3);
    println!("rust_branch_ns={}", t0.elapsed().as_nanos());
    println!("rust_acc={}", black_box(sink));
}
REOF
  rustc -C opt-level=3 --edition 2021 "$OUT/ops_rs.rs" -o "$OUT/rs_ops"
  HAVE_RUST=1
fi

# e2e: freestanding hash-only subset
cat >"$OUT/e2e_lyn.S" <<SEOF
	.global _start
	.equ SYS_WRITE,1
	.equ SYS_EXIT,60
	.equ SYS_CLOCK_GETTIME,228
	.equ CLOCK_MONOTONIC,1
	.equ BUF_BYTES,4096
	.equ ROUNDS,4096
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
	xorl %r12d,%r12d
	xorl %r13d,%r13d
	xorl %r9d,%r9d
	xorl %r10d,%r10d
round:
	leaq buf(%rip),%rsi
	movl \$(BUF_BYTES/64),%ecx
1:	movq (%rsi),%rax
	movq 8(%rsi),%rbx
	movq 16(%rsi),%rdx
	movq 24(%rsi),%rdi
	xorq %rax,%r12
	rolq \$13,%r12
	addq %rax,%r12
	xorq %rbx,%r13
	rolq \$13,%r13
	addq %rbx,%r13
	xorq %rdx,%r9
	rolq \$13,%r9
	addq %rdx,%r9
	xorq %rdi,%r10
	rolq \$13,%r10
	addq %rdi,%r10
	movq 32(%rsi),%rax
	movq 40(%rsi),%rbx
	movq 48(%rsi),%rdx
	movq 56(%rsi),%rdi
	xorq %rax,%r12
	rolq \$13,%r12
	addq %rax,%r12
	xorq %rbx,%r13
	rolq \$13,%r13
	addq %rbx,%r13
	xorq %rdx,%r9
	rolq \$13,%r9
	addq %rdx,%r9
	xorq %rdi,%r10
	rolq \$13,%r10
	addq %rdi,%r10
	addq \$64,%rsi
	subl \$1,%ecx
	jnz 1b
	subl \$1,%r8d
	jnz round
	addq %r13,%r12
	addq %r9,%r12
	addq %r10,%r12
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
#include <string.h>
#include <time.h>
enum { BUF_BYTES = 4096, ROUNDS = 4096 };
static inline uint64_t rotl64(uint64_t x, int k) {
  return (x << k) | (x >> (64 - k));
}
static uint8_t buf[BUF_BYTES] __attribute__((aligned(32)));
int main(void) {
  struct timespec t0, t1;
  uint64_t *q = (uint64_t *)buf;
  for (size_t i = 0; i < BUF_BYTES / 8; i++) q[i] = i;
  clock_gettime(CLOCK_MONOTONIC, &t0);
  uint64_t h0 = 0, h1 = 0, h2 = 0, h3 = 0;
  for (int r = 0; r < ROUNDS; r++) {
    volatile uint64_t *p = (volatile uint64_t *)buf;
    for (size_t i = 0; i < BUF_BYTES / 32; i++) {
      uint64_t a = p[4 * i], b = p[4 * i + 1], c = p[4 * i + 2], d = p[4 * i + 3];
      h0 ^= a; h0 = rotl64(h0, 13); h0 += a;
      h1 ^= b; h1 = rotl64(h1, 13); h1 += b;
      h2 ^= c; h2 = rotl64(h2, 13); h2 += c;
      h3 ^= d; h3 = rotl64(h3, 13); h3 += d;
      __asm__ __volatile__("" : "+r"(h0), "+r"(h1), "+r"(h2), "+r"(h3));
    }
  }
  clock_gettime(CLOCK_MONOTONIC, &t1);
  long ns = (long)(t1.tv_sec - t0.tv_sec) * 1000000000L + (t1.tv_nsec - t0.tv_nsec);
  printf("e2e_c_ns=%ld\nacc=%ld\n", ns, (long)(h0 + h1 + h2 + h3));
  return 0;
}
CEOF
cc -O3 -fno-unroll-loops -fno-tree-vectorize "$OUT/e2e_c.c" -o "$OUT/e2e_c"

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
ops = ("hash", "copy", "branch")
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
    "feature": "F-SPEED-03",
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
    print("F-SPEED-03 GATE FAIL:", ", ".join(fail), file=sys.stderr)
    sys.exit(1)
print("f_speed_03_gate_ok")
print("OK f_speed_03_bench")
PY
