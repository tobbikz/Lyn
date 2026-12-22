/* F-ASM-15 — checked i64 add/sub/mul with overflow (AAPCS64).
 * int lyn_asm_{add,sub,mul}_ovf(int64_t a, int64_t b, int64_t *out);
 * a=x0 b=x1 out=x2 → w0 0/1; *out always written.
 */
        .text

        .global lyn_asm_add_ovf
        .type   lyn_asm_add_ovf, %function
lyn_asm_add_ovf:
        adds    x3, x0, x1
        str     x3, [x2]
        cset    w0, vs
        ret
        .size   lyn_asm_add_ovf, .-lyn_asm_add_ovf

        .global lyn_asm_sub_ovf
        .type   lyn_asm_sub_ovf, %function
lyn_asm_sub_ovf:
        subs    x3, x0, x1
        str     x3, [x2]
        cset    w0, vs
        ret
        .size   lyn_asm_sub_ovf, .-lyn_asm_sub_ovf

        .global lyn_asm_mul_ovf
        .type   lyn_asm_mul_ovf, %function
lyn_asm_mul_ovf:
        /* signed overflow: high 64 of smulh must be sign-extend of low */
        mul     x3, x0, x1
        smulh   x4, x0, x1
        str     x3, [x2]
        asr     x5, x3, #63
        cmp     x4, x5
        cset    w0, ne
        ret
        .size   lyn_asm_mul_ovf, .-lyn_asm_mul_ovf
	.section	.note.GNU-stack,"",%progbits
