/* F-TL-17 S11 — hot runtime kernels (C). Profile evidence: docs/KERNEL_PERF.md */
#include <stdint.h>

/* Pure i64 add — candidate for host hot paths that today use Rust wrapping_add. */
int64_t lyn_kernel_i64_add(int64_t a, int64_t b) {
    return a + b;
}
