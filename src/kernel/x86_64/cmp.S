/* F-ASM-21 — hand-asm i64 compares → 0/1 (System V AMD64).
 * int64_t lyn_asm_cmp_lt(int64_t a, int64_t b);  // a=%rdi b=%rsi → %rax
 * int64_t lyn_asm_cmp_eq(int64_t a, int64_t b);
 * int64_t lyn_asm_cmp_gt(int64_t a, int64_t b);
 */
        .text

        .globl  lyn_asm_cmp_lt
        .type   lyn_asm_cmp_lt, @function
lyn_asm_cmp_lt:
        xorq    %rax, %rax
        cmpq    %rsi, %rdi
        setl    %al
        ret
        .size   lyn_asm_cmp_lt, .-lyn_asm_cmp_lt

        .globl  lyn_asm_cmp_eq
        .type   lyn_asm_cmp_eq, @function
lyn_asm_cmp_eq:
        xorq    %rax, %rax
        cmpq    %rsi, %rdi
        sete    %al
        ret
        .size   lyn_asm_cmp_eq, .-lyn_asm_cmp_eq

        .globl  lyn_asm_cmp_gt
        .type   lyn_asm_cmp_gt, @function
lyn_asm_cmp_gt:
        xorq    %rax, %rax
        cmpq    %rsi, %rdi
        setg    %al
        ret
        .size   lyn_asm_cmp_gt, .-lyn_asm_cmp_gt
	.section	.note.GNU-stack,"",@progbits
