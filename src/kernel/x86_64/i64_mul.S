/* F-ASM-01 G1 — measured hand asm kernel (System V AMD64).
 * int64_t lyn_kernel_i64_mul(int64_t a, int64_t b);  // a=%rdi b=%rsi → %rax
 */
        .text
        .globl  lyn_kernel_i64_mul
        .type   lyn_kernel_i64_mul, @function
lyn_kernel_i64_mul:
        movq    %rdi, %rax
        imulq   %rsi, %rax
        ret
        .size   lyn_kernel_i64_mul, .-lyn_kernel_i64_mul
	.section	.note.GNU-stack,"",@progbits
