/* F-ASM-14 G1b — hand asm wrapping add (AAPCS64).
 * int64_t lyn_kernel_i64_add(int64_t a, int64_t b);  // a=x0 b=x1 → x0
 */
        .text
        .global lyn_kernel_i64_add
        .type   lyn_kernel_i64_add, %function
lyn_kernel_i64_add:
        add     x0, x0, x1
        ret
        .size   lyn_kernel_i64_add, .-lyn_kernel_i64_add
	.section	.note.GNU-stack,"",%progbits
