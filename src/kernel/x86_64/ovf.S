/* F-ASM-15 — checked i64 add/sub/mul with overflow flag (System V AMD64).
 * int lyn_asm_{add,sub,mul}_ovf(int64_t a, int64_t b, int64_t *out);
 * returns 1 if overflow, 0 otherwise; *out always written.
 */
        .text

        .globl  lyn_asm_add_ovf
        .type   lyn_asm_add_ovf, @function
lyn_asm_add_ovf:
        movq    %rdi, %rax
        addq    %rsi, %rax
        movq    %rax, (%rdx)
        seto    %al
        movzbl  %al, %eax
        ret
        .size   lyn_asm_add_ovf, .-lyn_asm_add_ovf

        .globl  lyn_asm_sub_ovf
        .type   lyn_asm_sub_ovf, @function
lyn_asm_sub_ovf:
        movq    %rdi, %rax
        subq    %rsi, %rax
        movq    %rax, (%rdx)
        seto    %al
        movzbl  %al, %eax
        ret
        .size   lyn_asm_sub_ovf, .-lyn_asm_sub_ovf

        .globl  lyn_asm_mul_ovf
        .type   lyn_asm_mul_ovf, @function
lyn_asm_mul_ovf:
        movq    %rdi, %rax
        imulq   %rsi, %rax
        movq    %rax, (%rdx)
        seto    %al
        movzbl  %al, %eax
        ret
        .size   lyn_asm_mul_ovf, .-lyn_asm_mul_ovf
	.section	.note.GNU-stack,"",@progbits
