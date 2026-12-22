/* F-ASM-21 — hand-asm i64 compares → 0/1 (AAPCS64). */
        .text

        .global lyn_asm_cmp_lt
        .type   lyn_asm_cmp_lt, %function
lyn_asm_cmp_lt:
        cmp     x0, x1
        cset    w0, lt
        ret
        .size   lyn_asm_cmp_lt, .-lyn_asm_cmp_lt

        .global lyn_asm_cmp_eq
        .type   lyn_asm_cmp_eq, %function
lyn_asm_cmp_eq:
        cmp     x0, x1
        cset    w0, eq
        ret
        .size   lyn_asm_cmp_eq, .-lyn_asm_cmp_eq

        .global lyn_asm_cmp_gt
        .type   lyn_asm_cmp_gt, %function
lyn_asm_cmp_gt:
        cmp     x0, x1
        cset    w0, gt
        ret
        .size   lyn_asm_cmp_gt, .-lyn_asm_cmp_gt
	.section	.note.GNU-stack,"",%progbits
