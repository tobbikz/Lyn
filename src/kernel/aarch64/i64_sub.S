/* F-ASM-14 G1b — hand asm wrapping sub (AAPCS64).
 * int64_t lyn_kernel_i64_sub(int64_t a, int64_t b);  // a=x0 b=x1 → x0
 */
        .text
        .global lyn_kernel_i64_sub
        .type   lyn_kernel_i64_sub, %function
lyn_kernel_i64_sub:
        sub     x0, x0, x1
        ret
        .size   lyn_kernel_i64_sub, .-lyn_kernel_i64_sub
	.section	.note.GNU-stack,"",%progbits
