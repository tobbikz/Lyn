/* F-ASM-14 G1b — hand asm wrapping add (System V AMD64).
 * int64_t lyn_kernel_i64_add(int64_t a, int64_t b);  // a=%rdi b=%rsi → %rax
 */
        .text
        .globl  lyn_kernel_i64_add
        .type   lyn_kernel_i64_add, @function
lyn_kernel_i64_add:
        movq    %rdi, %rax
        addq    %rsi, %rax
        ret
        .size   lyn_kernel_i64_add, .-lyn_kernel_i64_add
	.section	.note.GNU-stack,"",@progbits
