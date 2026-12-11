/* F-ASM-01 / F-TL-17 / F-ASM-02 — runtime kernel ABI (C + hand asm). */
#ifndef LYN_KERNELS_H
#define LYN_KERNELS_H
#include <stdint.h>

int64_t lyn_kernel_i64_add(int64_t a, int64_t b);
int64_t lyn_kernel_i64_sub(int64_t a, int64_t b);
int64_t lyn_kernel_i64_mul(int64_t a, int64_t b);

/* F-ASM-21 — compare kernels (hand asm) */
int64_t lyn_asm_cmp_lt(int64_t a, int64_t b);
int64_t lyn_asm_cmp_eq(int64_t a, int64_t b);
int64_t lyn_asm_cmp_gt(int64_t a, int64_t b);

#endif
