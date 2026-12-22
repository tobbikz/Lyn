/* F-ASM-01 G1 — measured hand asm kernel (AAPCS64).
 * int64_t lyn_kernel_i64_mul(int64_t a, int64_t b);  // a=x0 b=x1 → x0
 */
        .text
        .global lyn_kernel_i64_mul
        .type   lyn_kernel_i64_mul, %function
lyn_kernel_i64_mul:
        mul     x0, x0, x1
        ret
        .size   lyn_kernel_i64_mul, .-lyn_kernel_i64_mul
	.section	.note.GNU-stack,"",%progbits
