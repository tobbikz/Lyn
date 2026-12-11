/* F-TL-17 / F-ASM-01 / F-ASM-14 — microbench: hand-asm add/mul vs Rust driver. */
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <time.h>

#include "lyn_kernels.h"

static uint64_t now_ns(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (uint64_t)t.tv_sec * 1000000000ULL + (uint64_t)t.tv_nsec;
}

int main(int argc, char **argv) {
    const uint64_t iters = 2000000ULL;
    const char *which = "add";
    if (argc > 1) {
        which = argv[1];
    }

    volatile int64_t acc = 0;
    uint64_t t0 = now_ns();
    if (strcmp(which, "mul") == 0) {
        acc = 1;
        for (uint64_t i = 0; i < iters; i++) {
            acc = lyn_kernel_i64_mul(acc, (int64_t)((i & 3) + 1));
            if ((i & 0xfff) == 0) {
                acc = (acc & 0xffff) | 1;
            }
        }
    } else if (strcmp(which, "sub") == 0) {
        acc = 0;
        for (uint64_t i = 0; i < iters; i++) {
            acc = lyn_kernel_i64_sub(acc, (int64_t)(i & 7));
        }
    } else {
        for (uint64_t i = 0; i < iters; i++) {
            acc = lyn_kernel_i64_add(acc, (int64_t)(i & 7));
        }
    }
    uint64_t ns = now_ns() - t0;
    printf("kernel=%s ns=%llu acc=%lld iters=%llu\n",
           which,
           (unsigned long long)ns,
           (long long)acc,
           (unsigned long long)iters);
    return 0;
}
