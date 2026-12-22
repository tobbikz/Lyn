/* Decimals to text and back, exact: the text is the nearest of its length, and what is read is the nearest number.
 *   dg_make: xmm0, rdi 2048 bytes > rsi its digits, ecx how many (0 for a zero), eax where the point goes: 0.DIGITS times 10^eax
 *   dg_round: rsi ecx, edx how many to keep > rsi ecx, eax 1 when it got one digit more (9.96 is 10.0)
 *   strtod, atof, strtoll, strtoull, strtol, strtoul, atoi, atol, atoll
 */
	.section .note.GNU-stack,"",@progbits
	.text
	.macro	FN name
	.globl	\name
	.type	\name, @function
	.balign	16
\name:
	.endm

/* m times 2^e is written as a whole number: with e below 0 it is m times 5^-e, and the point goes -e digits to the left.
 * The number is in pieces of 9 digits, 4 bytes each, the lowest first: up to 86 of them at 1024(%rdi) */
	FN	dg_make
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%xmm0, %rax
	btrq	$63, %rax
	movq	%rax, %rbp
	shrq	$52, %rbp			/* rbp = e */
	movabsq	$0xfffffffffffff, %rcx
	andq	%rcx, %rax
	testl	%ebp, %ebp
	je	1f
	btsq	$52, %rax
	decl	%ebp
1:	testq	%rax, %rax
	je	.Ldg_zero
	bsfq	%rax, %rcx
	shrq	%cl, %rax
	leal	-1074(%rbp,%rcx), %ebp
	/* m in pieces */
	leaq	1024(%rbx), %r12
	xorl	%r13d, %r13d			/* r13 = how many pieces */
	movl	$1000000000, %r9d
2:	xorl	%edx, %edx
	divq	%r9
	movl	%edx, (%r12,%r13,4)
	incl	%r13d
	testq	%rax, %rax
	jne	2b
	movl	%ebp, %r10d			/* what is left to multiply */
	testl	%ebp, %ebp
	js	4f
3:	testl	%r10d, %r10d			/* by 2^29 each time */
	jle	6f
	movl	$29, %ecx
	cmpl	%ecx, %r10d
	cmovll	%r10d, %ecx
	subl	%ecx, %r10d
	movl	$1, %r11d
	shlq	%cl, %r11
	call	dg_mul
	jmp	3b
4:	negl	%r10d				/* by 5^13: more than a piece, and it fits in 64 bits with it */
5:	testl	%r10d, %r10d
	jle	6f
	movl	$1220703125, %r11d
	subl	$13, %r10d
	jns	51f
	leaq	dg_five(%rip), %rcx
	addl	$13, %r10d
	movl	(%rcx,%r10,4), %r11d
	xorl	%r10d, %r10d
51:	call	dg_mul
	jmp	5b
6:	/* to text, from the highest */
	movq	%rbx, %rdi
	leaq	pf_two(%rip), %r8
	movl	%r13d, %r10d
7:	decl	%r10d
	js	9f
	movl	(%r12,%r10,4), %eax
	leaq	9(%rdi), %rcx			/* 9 digits */
	movl	$4, %r11d
8:	movl	%eax, %esi
	imulq	$1374389535, %rsi, %rsi
	shrq	$37, %rsi
	imull	$100, %esi, %edx
	subl	%edx, %eax
	movzwl	(%r8,%rax,2), %edx
	subq	$2, %rcx
	movw	%dx, (%rcx)
	movl	%esi, %eax
	decl	%r11d
	jne	8b
	addl	$'0', %eax
	movb	%al, (%rdi)
	addq	$9, %rdi
	jmp	7b
9:	movq	%rbx, %rsi
10:	cmpb	$'0', (%rsi)
	jne	11f
	incq	%rsi
	jmp	10b
11:	movq	%rdi, %rcx
	subq	%rsi, %rcx
	movl	%ecx, %eax
	testl	%ebp, %ebp
	jns	12f
	addl	%ebp, %eax
12:	jmp	.Ldg_out
.Ldg_zero:
	movq	%rbx, %rsi
	xorl	%ecx, %ecx
	xorl	%eax, %eax
.Ldg_out:
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
dg_mul:					/* the pieces at r12 times r11. r9 is 10^9 */
	xorl	%edi, %edi
	xorl	%esi, %esi
1:	movl	(%r12,%rsi,4), %eax
	imulq	%r11, %rax
	addq	%rdi, %rax
	/* by 10^9: with its inverse, that division is slow */
	movq	%rax, %rcx
	shrq	$9, %rax
	movabsq	$0x44b82fa09b5a53, %r8
	mulq	%r8
	shrq	$11, %rdx
	movq	%rdx, %rdi
	imulq	%r9, %rdx
	subq	%rdx, %rcx
	movl	%ecx, (%r12,%rsi,4)
	incl	%esi
	cmpl	%r13d, %esi
	jb	1b
	testq	%rdi, %rdi
	je	3f
	movl	%edi, (%r12,%r13,4)
	incl	%r13d
	cmpq	%r9, %rdi
	jb	3f
	movq	%rdi, %rax			/* 5^13 carries more than a piece */
	xorl	%edx, %edx
	divq	%r9
	movl	%edx, -4(%r12,%r13,4)
	movl	%eax, (%r12,%r13,4)
	incl	%r13d
3:	ret

	FN	dg_round
	xorl	%eax, %eax
	cmpl	%edx, %ecx
	jle	6f				/* there are not that many */
	testl	%edx, %edx
	js	5f
	movslq	%edx, %rdx
	cmpb	$'5', (%rsi,%rdx)
	jb	3f
	ja	2f
	leaq	1(%rdx), %r8			/* half: exactly? */
1:	cmpq	%rcx, %r8
	jae	11f
	cmpb	$'0', (%rsi,%r8)
	jne	2f
	incq	%r8
	jmp	1b
11:	testl	%edx, %edx			/* then to the even one */
	je	3f
	testb	$1, -1(%rsi,%rdx)
	je	3f
2:	movl	%edx, %ecx			/* one more */
21:	decq	%rdx
	js	22f
	incb	(%rsi,%rdx)
	cmpb	$'9', (%rsi,%rdx)
	jbe	4f
	movb	$'0', (%rsi,%rdx)
	jmp	21b
22:	movb	$'1', (%rsi)			/* it was all nines: 1 and zeros */
	movl	$1, %eax
	testl	%ecx, %ecx
	jne	4f
	movl	$1, %ecx
	jmp	4f
3:	movl	%edx, %ecx
4:	/* zeros at the end say nothing */
	testl	%ecx, %ecx
	je	6f
	cmpb	$'0', -1(%rsi,%rcx)
	jne	6f
	decl	%ecx
	jmp	4b
5:	xorl	%ecx, %ecx
	ret
6:	testl	%ecx, %ecx
	je	7f
	cmpb	$'0', -1(%rsi,%rcx)
	jne	7f
	decl	%ecx
	jmp	6b
7:	ret

/* ---- from text ---------------------------------------------------------------------------------------------------
 * frame: 0 minus  8 where it ended  16 digits that count  24 power of ten  32 the first 19 of them  40 the text of the first one
 *  48 how many are looked at  56 the others are not all zeros     big numbers, 64 words each: 64 N, 640 D
 */
	FN	atof
	xorl	%esi, %esi
	FN	strtod
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$1240, %rsp
	movq	%rsi, %r15			/* r15 = where to say where it ended */
	movq	%rdi, 8(%rsp)
	movq	$0, (%rsp)
	xorl	%eax, %eax
1:	movb	(%rdi), %al
	cmpb	$' ', %al
	je	11f
	leal	-9(%rax), %ecx
	cmpl	$4, %ecx
	ja	2f
11:	incq	%rdi
	jmp	1b
2:	cmpb	$'-', %al
	jne	21f
	movq	$1, (%rsp)
	incq	%rdi
	jmp	22f
21:	cmpb	$'+', %al
	jne	22f
	incq	%rdi
22:	xorl	%r8d, %r8d			/* r8 the first 19 digits */
	xorl	%r9d, %r9d			/* r9 how many count */
	xorl	%r10d, %r10d			/* r10 power of ten */
	xorl	%r11d, %r11d			/* 1 some digit, 2 the point was there */
	movq	$0, 40(%rsp)
3:	movzbl	(%rdi), %eax
	leal	-'0'(%rax), %ecx
	cmpl	$9, %ecx
	ja	4f
	orl	$1, %r11d
	testl	$2, %r11d
	je	31f
	decq	%r10
31:	testl	%ecx, %ecx
	jne	32f
	testq	%r9, %r9
	je	33f				/* zeros in front */
32:	testq	%r9, %r9
	jne	34f
	movq	%rdi, 40(%rsp)
34:	incq	%r9
	cmpq	$19, %r9
	ja	33f
	leaq	(%r8,%r8,4), %r8
	leaq	(%rcx,%r8,2), %r8
33:	incq	%rdi
	jmp	3b
4:	cmpl	$'.', %eax
	jne	5f
	testl	$2, %r11d
	jne	5f
	orl	$2, %r11d
	incq	%rdi
	jmp	3b
5:	testl	$1, %r11d
	je	.Lsd_word
	movq	%rdi, 8(%rsp)
	orl	$32, %eax
	cmpl	$'e', %eax
	jne	7f
	incq	%rdi				/* the power that is written */
	movzbl	(%rdi), %eax
	xorl	%esi, %esi
	cmpl	$'-', %eax
	jne	51f
	incl	%esi
	jmp	52f
51:	cmpl	$'+', %eax
	jne	53f
52:	incq	%rdi
53:	movzbl	(%rdi), %eax
	subl	$'0', %eax
	cmpl	$9, %eax
	ja	7f
	xorl	%edx, %edx
6:	cmpl	$100000000, %edx
	jae	61f
	leal	(%rdx,%rdx,4), %edx
	leal	(%rax,%rdx,2), %edx
61:	incq	%rdi
	movzbl	(%rdi), %eax
	subl	$'0', %eax
	cmpl	$9, %eax
	jbe	6b
	movq	%rdi, 8(%rsp)
	testl	%esi, %esi
	je	62f
	negq	%rdx
62:	addq	%rdx, %r10
7:	testq	%r9, %r9
	je	.Lsd_zero
	cmpq	$19, %r9
	ja	.Lsd_big
	/* few digits and a small power: one step, that is the nearest */
	movabsq	$0x20000000000000, %rax
	cmpq	%rax, %r8
	ja	.Lsd_big
	cvtsi2sdq %r8, %xmm0
	leaq	dg_ten(%rip), %rcx
	movq	%r10, %rax
	testq	%rax, %rax
	js	71f
	cmpq	$22, %rax
	ja	.Lsd_big
	mulsd	(%rcx,%rax,8), %xmm0
	jmp	.Lsd_sign
71:	negq	%rax
	cmpq	$22, %rax
	ja	.Lsd_big
	divsd	(%rcx,%rax,8), %xmm0
.Lsd_sign:
	cmpq	$0, (%rsp)
	je	1f
	movq	%xmm0, %rax
	btcq	$63, %rax
	movq	%rax, %xmm0
1:	testq	%r15, %r15
	je	2f
	movq	8(%rsp), %rax
	movq	%rax, (%r15)
2:	addq	$1240, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
.Lsd_zero:
	pxor	%xmm0, %xmm0
	jmp	.Lsd_sign
.Lsd_inf:
	movl	$34, errno(%rip)
.Lsd_inf1:
	movabsq	$0x7ff0000000000000, %rax
	movq	%rax, %xmm0
	jmp	.Lsd_sign
.Lsd_word:				/* inf, infinity, nan */
	movl	(%rdi), %eax
	andl	$0xdfdfdf, %eax
	cmpl	$'I'|'N'<<8|'F'<<16, %eax
	jne	1f
	addq	$3, %rdi
	movq	%rdi, 8(%rsp)
	leaq	dg_inity(%rip), %rsi
	movl	$5, %edx
	pushq	%rdi
	pushq	%rdi
	call	strncmp
	popq	%rdi
	popq	%rdi
	testl	%eax, %eax
	jne	.Lsd_inf1
	addq	$5, 8(%rsp)
	jmp	.Lsd_inf1
1:	cmpl	$'N'|'A'<<8|'N'<<16, %eax
	jne	.Lsd_none
	addq	$3, %rdi
	movq	%rdi, 8(%rsp)
	movabsq	$0x7ff8000000000000, %rax
	movq	%rax, %xmm0
	jmp	.Lsd_sign
.Lsd_none:
	movq	$0, (%rsp)
	jmp	.Lsd_zero
.Lsd_big:
	leaq	(%r9,%r10), %rax		/* it is below 10^rax */
	cmpq	$310, %rax
	jg	.Lsd_inf
	cmpq	$-330, %rax
	jl	.Lsd_zero
	movq	$0, 56(%rsp)
	movq	%r9, %rax
	cmpq	$800, %rax			/* after these, only whether there is something */
	jbe	1f
	movl	$800, %eax
	movq	$1, 56(%rsp)
	leaq	-800(%r9), %rcx
	addq	%rcx, %r10
1:	movq	%rax, 48(%rsp)
	movq	%r10, 24(%rsp)
	/* N: the digits, by 18 at a time */
	leaq	64(%rsp), %rbx
	xorl	%r12d, %r12d			/* r12 = words of N */
	movq	40(%rsp), %rbp
	movq	48(%rsp), %r13
2:	testq	%r13, %r13
	je	4f
	movl	$18, %ecx
	cmpq	%rcx, %r13
	cmovbq	%r13, %rcx
	subq	%rcx, %r13
	leaq	dg_whole(%rip), %rax
	movq	(%rax,%rcx,8), %r11
	xorl	%edx, %edx
3:	movzbl	(%rbp), %eax
	incq	%rbp
	cmpl	$'.', %eax
	je	3b
	leaq	(%rdx,%rdx,4), %rdx
	leaq	-'0'(%rax,%rdx,2), %rdx
	decl	%ecx
	jne	3b
	movq	%rdx, %rdi
	call	bg_mul
	jmp	2b
4:	/* times 5^power, N or D; the power of two is kept apart in r14 */
	movq	24(%rsp), %r14
	leaq	640(%rsp), %rbp			/* rbp = D, r13 its words */
	movq	$1, (%rbp)
	movl	$1, %r13d
	movq	%r14, %rcx
	testq	%r14, %r14
	jns	5f
	xchgq	%rbx, %rbp
	xchgq	%r12, %r13
	negq	%rcx
5:	movq	%rcx, 16(%rsp)
6:	movq	16(%rsp), %rcx
	testq	%rcx, %rcx
	je	7f
	movl	$27, %eax			/* 5^27 fits in 63 bits */
	cmpq	%rax, %rcx
	cmovaq	%rax, %rcx
	subq	%rcx, 16(%rsp)
	movl	$1, %r11d
61:	leaq	(%r11,%r11,4), %r11
	decl	%ecx
	jne	61b
	xorl	%edi, %edi
	call	bg_mul
	jmp	6b
7:	testq	%r14, %r14
	jns	8f
	xchgq	%rbx, %rbp
	xchgq	%r12, %r13
8:	/* rbx r12 N, rbp r13 D: with as many bits both */
	movq	-8(%rbx,%r12,8), %rax
	bsrq	%rax, %rax
	leaq	-1(%r12), %rcx
	shlq	$6, %rcx
	addq	%rcx, %rax
	movq	-8(%rbp,%r13,8), %rdx
	bsrq	%rdx, %rdx
	leaq	-1(%r13), %rcx
	shlq	$6, %rcx
	addq	%rcx, %rdx
	subq	%rax, %rdx			/* N is this many bits shorter */
	subq	%rdx, %r14
	movq	%rdx, %rcx
	testq	%rcx, %rcx
	jns	9f
	negq	%rcx
	xchgq	%rbx, %rbp
	xchgq	%r12, %r13
	call	bg_shl
	xchgq	%rbx, %rbp
	xchgq	%r12, %r13
	jmp	10f
9:	call	bg_shl
10:	/* the same words, and one more for what N grows */
	cmpq	%r13, %r12
	jae	11f
	movq	$0, (%rbx,%r12,8)
	incq	%r12
	jmp	10b
11:	cmpq	%r12, %r13
	jae	12f
	movq	$0, (%rbp,%r13,8)
	incq	%r13
	jmp	11b
12:	movq	$0, (%rbx,%r12,8)
	movq	$0, (%rbp,%r12,8)
	incq	%r12
	/* 64 bits of N/D; the first is worth 2^r14 */
	xorl	%r8d, %r8d
	movl	$64, %r9d
13:	leaq	-1(%r12), %rcx			/* N >= D? */
14:	movq	(%rbx,%rcx,8), %rax
	cmpq	(%rbp,%rcx,8), %rax
	ja	15f
	jb	17f
	decq	%rcx
	jns	14b
15:	xorl	%ecx, %ecx			/* N less D */
	movq	%r12, %rdx
	xorl	%eax, %eax
16:	movq	(%rbp,%rcx,8), %rax
	sbbq	%rax, (%rbx,%rcx,8)
	leaq	1(%rcx), %rcx
	decq	%rdx
	jne	16b
	stc
	jmp	18f
17:	clc
18:	adcq	%r8, %r8
	xorl	%ecx, %ecx			/* N twice */
	movq	%r12, %rdx
19:	movq	(%rbx,%rcx,8), %rax
	adcq	%rax, (%rbx,%rcx,8)
	leaq	1(%rcx), %rcx
	decq	%rdx
	jne	19b
	decl	%r9d
	jne	13b
	movq	56(%rsp), %rdi			/* rdi: is there anything after them? */
	xorl	%ecx, %ecx
20:	orq	(%rbx,%rcx,8), %rdi
	incq	%rcx
	cmpq	%r12, %rcx
	jb	20b
	testq	%r8, %r8
	js	21f
	addq	%r8, %r8
	decq	%r14
21:	/* r8 has its first bit, worth 2^r14: 53 bits, less when it is very small */
	leaq	1023(%r14), %rdx
	movl	$11, %ecx
	testq	%rdx, %rdx
	jg	22f
	movl	$12, %ecx
	subq	%rdx, %rcx
	xorl	%edx, %edx
	cmpq	$64, %rcx
	ja	.Lsd_zero
	je	24f
22:	movq	%r8, %rax
	shrq	%cl, %rax
	movq	%r8, %rsi			/* rsi = what goes away, from its first bit */
	negl	%ecx
	shlq	%cl, %rsi
	testq	%rsi, %rsi
	jns	25f
	addq	%rsi, %rsi
	orq	%rdi, %rsi
	jne	23f
	testb	$1, %al
	je	25f
23:	incq	%rax
	jmp	25f
24:	xorl	%eax, %eax			/* half of the smallest, or less */
	btrq	$63, %r8
	orq	%rdi, %r8
	je	25f
	incq	%rax
25:	testq	%rdx, %rdx
	je	26f
	decq	%rdx				/* its first bit adds one to the power */
26:	shlq	$52, %rdx
	addq	%rdx, %rax
	movabsq	$0x7ff0000000000000, %rcx
	cmpq	%rcx, %rax
	jae	.Lsd_inf
	movq	%rax, %xmm0
	jmp	.Lsd_sign

/* the number rbx, of r12 words, times r11 plus rdi */
bg_mul:	xorl	%ecx, %ecx
1:	cmpq	%r12, %rcx
	jae	2f
	movq	(%rbx,%rcx,8), %rax
	mulq	%r11
	addq	%rdi, %rax
	adcq	$0, %rdx
	movq	%rax, (%rbx,%rcx,8)
	movq	%rdx, %rdi
	incq	%rcx
	jmp	1b
2:	testq	%rdi, %rdi
	je	3f
	movq	%rdi, (%rbx,%r12,8)
	incq	%r12
3:	ret
/* the number rbx, of r12 words, rcx bits up */
bg_shl:	movq	%rcx, %rdx
	shrq	$6, %rdx
	je	3f
	movq	%r12, %rsi			/* whole words */
1:	decq	%rsi
	js	2f
	movq	(%rbx,%rsi,8), %rax
	leaq	(%rsi,%rdx), %rdi
	movq	%rax, (%rbx,%rdi,8)
	jmp	1b
2:	addq	%rdx, %r12
21:	movq	$0, -8(%rbx,%rdx,8)
	decq	%rdx
	jne	21b
3:	andl	$63, %ecx
	je	6f
	xorl	%edx, %edx
	xorl	%esi, %esi
4:	movq	(%rbx,%rsi,8), %rax
	movq	%rax, %rdi
	shlq	%cl, %rax
	orq	%rdx, %rax
	movq	%rax, (%rbx,%rsi,8)
	movq	%rdi, %rdx
	negl	%ecx
	shrq	%cl, %rdx
	negl	%ecx
	incq	%rsi
	cmpq	%r12, %rsi
	jb	4b
	testq	%rdx, %rdx
	je	6f
	movq	%rdx, (%rbx,%r12,8)
	incq	%r12
6:	ret

/* whole numbers: text, where to say where it ended, base 0 2..36. One that does not fit stays at the end */
	FN	atoi
	FN	atol
	FN	atoll
	xorl	%esi, %esi
	movl	$10, %edx
	FN	strtol
	FN	strtoll
	xorl	%r11d, %r11d
	jmp	1f
	FN	strtoul
	FN	strtoull
	movl	$1, %r11d			/* without sign */
1:	pushq	%rbx
	pushq	%r12
	movq	%rdi, %r8
	movl	%edx, %ebx
2:	movzbl	(%rdi), %eax
	cmpl	$' ', %eax
	je	21f
	leal	-9(%rax), %ecx
	cmpl	$4, %ecx
	ja	3f
21:	incq	%rdi
	jmp	2b
3:	xorl	%r10d, %r10d			/* minus */
	cmpl	$'-', %eax
	jne	31f
	incl	%r10d
	jmp	32f
31:	cmpl	$'+', %eax
	jne	4f
32:	incq	%rdi
	movzbl	(%rdi), %eax
4:	testl	$~16, %ebx			/* 0x, or 0 in front, when the base may be that */
	jne	5f
	cmpl	$'0', %eax
	jne	41f
	movzbl	1(%rdi), %ecx
	orl	$32, %ecx
	cmpl	$'x', %ecx
	jne	42f
	movzbl	2(%rdi), %ecx
	call	st_digit
	cmpl	$16, %ecx
	jae	42f
	addq	$2, %rdi
	movl	$16, %ebx
	jmp	5f
42:	testl	%ebx, %ebx
	jne	5f
	movl	$8, %ebx
	jmp	5f
41:	testl	%ebx, %ebx
	jne	5f
	movl	$10, %ebx
5:	xorl	%eax, %eax
	xorl	%r9d, %r9d			/* too much */
	xorl	%r12d, %r12d			/* some digit */
6:	movzbl	(%rdi), %ecx
	call	st_digit
	cmpl	%ebx, %ecx
	jae	7f
	movl	$1, %r12d
	incq	%rdi
	mulq	%rbx
	jnc	61f
	movl	$1, %r9d
61:	addq	%rcx, %rax
	jnc	6b
	movl	$1, %r9d
	jmp	6b
7:	testl	%r12d, %r12d
	cmoveq	%r8, %rdi
	testq	%rsi, %rsi
	je	71f
	movq	%rdi, (%rsi)
71:	testl	%r11d, %r11d
	jne	8f
	movabsq	$0x7fffffffffffffff, %rcx	/* with sign: how far it goes */
	addq	%r10, %rcx
	testl	%r9d, %r9d
	jne	72f
	cmpq	%rcx, %rax
	jbe	73f
72:	movq	%rcx, %rax
	movl	$34, errno(%rip)
73:	testl	%r10d, %r10d
	je	9f
	negq	%rax
	jmp	9f
8:	testl	%r9d, %r9d
	je	73b
	movl	$34, errno(%rip)
	movq	$-1, %rax
9:	popq	%r12
	popq	%rbx
	ret
st_digit:				/* ecx a letter > its value, 99 when it has none */
	subl	$'0', %ecx
	cmpl	$9, %ecx
	jbe	1f
	addl	$'0', %ecx
	orl	$32, %ecx
	subl	$'a', %ecx
	cmpl	$25, %ecx
	ja	2f
	addl	$10, %ecx
1:	ret
2:	movl	$99, %ecx
	ret
	.section .rodata
	.balign	16
dg_ten:	.double	1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10, 1e11, 1e12, 1e13, 1e14, 1e15, 1e16, 1e17, 1e18, 1e19, 1e20, 1e21, 1e22
dg_whole: .quad	1, 10, 100, 1000, 10000, 100000, 1000000, 10000000, 100000000, 1000000000, 10000000000, 100000000000, 1000000000000
	.quad	10000000000000, 100000000000000, 1000000000000000, 10000000000000000, 100000000000000000, 1000000000000000000
dg_five: .long	1, 5, 25, 125, 625, 3125, 15625, 78125, 390625, 1953125, 9765625, 48828125, 244140625
dg_inity: .string "inity"
