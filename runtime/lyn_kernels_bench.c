/* F-TL-17 — microbench harness for lyn_kernel_i64_add (compiled by kernel_profile). */
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <time.h>

#include "lyn_kernels.c"

int main(void) {
    const uint64_t iters = 2000000ULL;
    volatile int64_t acc = 0;
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (uint64_t i = 0; i < iters; i++) {
        acc = lyn_kernel_i64_add(acc, (int64_t)(i & 7));
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    uint64_t ns = (uint64_t)(t1.tv_sec - t0.tv_sec) * 1000000000ULL
        + (uint64_t)(t1.tv_nsec - t0.tv_nsec);
    printf("c_ns=%llu acc=%lld iters=%llu\n",
           (unsigned long long)ns,
           (long long)acc,
           (unsigned long long)iters);
    return 0;
}
