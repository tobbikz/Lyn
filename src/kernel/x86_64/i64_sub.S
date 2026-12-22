/* F-ASM-14 G1b — hand asm wrapping sub (System V AMD64).
 * int64_t lyn_kernel_i64_sub(int64_t a, int64_t b);  // a=%rdi b=%rsi → %rax
 */
        .text
        .globl  lyn_kernel_i64_sub
        .type   lyn_kernel_i64_sub, @function
lyn_kernel_i64_sub:
        movq    %rdi, %rax
        subq    %rsi, %rax
        ret
        .size   lyn_kernel_i64_sub, .-lyn_kernel_i64_sub
	.section	.note.GNU-stack,"",@progbits
