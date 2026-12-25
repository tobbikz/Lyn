/* Bytes and texts: what programs expect under the names of C, in our own code. No library is linked.
 * 16 bytes at a time; a text is read by aligned pieces, that never cross into a page that may not be there.
 */
	.section .note.GNU-stack,"",@progbits
	.text
	.macro	FN name
	.globl	\name
	.type	\name, @function
	.balign	16
\name:
	.endm

	FN	mempcpy
	leaq	(%rdi,%rdx), %r11
	jmp	mm_go
	FN	memcpy
	FN	memmove
	movq	%rdi, %r11
mm_go:					/* r11 is the answer */
	cmpq	$16, %rdx
	jb	3f
	cmpq	$32, %rdx
	ja	1f
	movdqu	(%rsi), %xmm0
	movdqu	-16(%rsi,%rdx), %xmm1
	movdqu	%xmm0, (%rdi)
	movdqu	%xmm1, -16(%rdi,%rdx)
	movq	%r11, %rax
	ret
1:	movq	%rdi, %rax
	subq	%rsi, %rax
	cmpq	%rdx, %rax			/* does it start inside of what is read? then from the end */
	jb	5f
	cmpq	$1024, %rdx
	jae	7f
	movdqu	-32(%rsi,%rdx), %xmm4		/* the last 32, whatever is written before */
	movdqu	-16(%rsi,%rdx), %xmm5
	leaq	-32(%rdi,%rdx), %r8
	subq	$32, %rdx
	cmpq	$64, %rdx
	jbe	2f
21:	movdqu	(%rsi), %xmm0
	movdqu	16(%rsi), %xmm1
	movdqu	32(%rsi), %xmm2
	movdqu	48(%rsi), %xmm3
	addq	$64, %rsi
	movdqu	%xmm0, (%rdi)
	movdqu	%xmm1, 16(%rdi)
	movdqu	%xmm2, 32(%rdi)
	movdqu	%xmm3, 48(%rdi)
	addq	$64, %rdi
	subq	$64, %rdx
	cmpq	$64, %rdx
	ja	21b
2:	movdqu	(%rsi), %xmm0
	movdqu	16(%rsi), %xmm1
	addq	$32, %rsi
	movdqu	%xmm0, (%rdi)
	movdqu	%xmm1, 16(%rdi)
	addq	$32, %rdi
	subq	$32, %rdx
	ja	2b
	movdqu	%xmm4, (%r8)
	movdqu	%xmm5, 16(%r8)
	movq	%r11, %rax
	ret
3:	cmpl	$8, %edx
	jb	4f
	movq	(%rsi), %rax
	movq	-8(%rsi,%rdx), %rcx
	movq	%rax, (%rdi)
	movq	%rcx, -8(%rdi,%rdx)
	movq	%r11, %rax
	ret
4:	cmpl	$4, %edx
	jb	41f
	movl	(%rsi), %eax
	movl	-4(%rsi,%rdx), %ecx
	movl	%eax, (%rdi)
	movl	%ecx, -4(%rdi,%rdx)
	movq	%r11, %rax
	ret
41:	testl	%edx, %edx
	je	42f
	movzbl	(%rsi), %eax
	movzbl	-1(%rsi,%rdx), %ecx
	shrl	$1, %edx
	movzbl	(%rsi,%rdx), %r8d
	movb	%r8b, (%rdi,%rdx)
	movb	%al, (%rdi)
	adcl	%edx, %edx			/* its size again */
	movb	%cl, -1(%rdi,%rdx)
42:	movq	%r11, %rax
	ret
5:	testq	%rax, %rax
	je	42b
	movdqu	(%rsi), %xmm4			/* the first 32 */
	movdqu	16(%rsi), %xmm5
	movq	%rdi, %r8
	subq	$32, %rdx
6:	movdqu	16(%rsi,%rdx), %xmm0
	movdqu	(%rsi,%rdx), %xmm1
	movdqu	%xmm0, 16(%rdi,%rdx)
	movdqu	%xmm1, (%rdi,%rdx)
	subq	$32, %rdx
	ja	6b
	movdqu	%xmm4, (%r8)
	movdqu	%xmm5, 16(%r8)
	movq	%r11, %rax
	ret
7:	movq	%rdx, %rcx
	rep movsb
	movq	%r11, %rax
	ret

	FN	explicit_bzero
	movq	%rsi, %rdx
	xorl	%esi, %esi
	FN	memset
	movq	%rdi, %r11
	movzbl	%sil, %eax
	movabsq	$0x0101010101010101, %rcx
	imulq	%rcx, %rax
	cmpq	$16, %rdx
	jb	3f
	movq	%rax, %xmm0
	punpcklqdq %xmm0, %xmm0
	cmpq	$512, %rdx
	jae	7f
	movdqu	%xmm0, -16(%rdi,%rdx)
	subq	$16, %rdx
	je	2f
1:	movdqu	%xmm0, (%rdi)
	addq	$16, %rdi
	subq	$16, %rdx
	ja	1b
2:	movq	%r11, %rax
	ret
3:	cmpl	$8, %edx
	jb	4f
	movq	%rax, (%rdi)
	movq	%rax, -8(%rdi,%rdx)
	movq	%r11, %rax
	ret
4:	cmpl	$4, %edx
	jb	5f
	movl	%eax, (%rdi)
	movl	%eax, -4(%rdi,%rdx)
	movq	%r11, %rax
	ret
5:	testl	%edx, %edx
	je	2b
	movb	%al, (%rdi)
	movb	%al, -1(%rdi,%rdx)
	shrl	$1, %edx
	movb	%al, (%rdi,%rdx)
	movq	%r11, %rax
	ret
7:	movq	%rdx, %rcx
	rep stosb
	movq	%r11, %rax
	ret

	FN	memcmp
	xorl	%eax, %eax
0:	cmpq	$64, %rdx
	jb	1f
	movdqu	(%rdi), %xmm0
	movdqu	16(%rdi), %xmm1
	movdqu	32(%rdi), %xmm2
	movdqu	48(%rdi), %xmm3
	movdqu	(%rsi), %xmm4
	movdqu	16(%rsi), %xmm5
	movdqu	32(%rsi), %xmm6
	movdqu	48(%rsi), %xmm7
	pcmpeqb	%xmm4, %xmm0
	pcmpeqb	%xmm5, %xmm1
	pcmpeqb	%xmm6, %xmm2
	pcmpeqb	%xmm7, %xmm3
	pand	%xmm1, %xmm0
	pand	%xmm3, %xmm2
	pand	%xmm2, %xmm0
	pmovmskb %xmm0, %ecx
	cmpl	$0xffff, %ecx
	jne	1f
	addq	$64, %rdi
	addq	$64, %rsi
	subq	$64, %rdx
	jmp	0b
1:	cmpq	$16, %rdx
	jb	3f
	movdqu	(%rdi), %xmm0
	movdqu	(%rsi), %xmm1
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %ecx
	xorl	$0xffff, %ecx
	jne	2f
	addq	$16, %rdi
	addq	$16, %rsi
	subq	$16, %rdx
	jmp	1b
2:	bsfl	%ecx, %ecx
	movzbl	(%rdi,%rcx), %eax
	movzbl	(%rsi,%rcx), %edx
	subl	%edx, %eax
	ret
3:	testq	%rdx, %rdx
	je	5f
	xorl	%ecx, %ecx
4:	movzbl	(%rdi,%rcx), %eax
	movzbl	(%rsi,%rcx), %r8d
	subl	%r8d, %eax
	jne	5f
	incq	%rcx
	cmpq	%rdx, %rcx
	jb	4b
5:	ret

	FN	memchr
	testq	%rdx, %rdx
	je	8f
	movzbl	%sil, %eax
	movd	%eax, %xmm1
	punpcklbw %xmm1, %xmm1
	punpcklwd %xmm1, %xmm1
	pshufd	$0, %xmm1, %xmm1
	movq	%rdi, %r8
	addq	%rdx, %r8			/* the end */
	jnc	1f
	movq	$-1, %r8
1:	movq	%rdi, %rax
	andq	$-16, %rax
	movl	%edi, %ecx
	andl	$15, %ecx
	movdqa	(%rax), %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %edx
	shrl	%cl, %edx
	shll	%cl, %edx
	testl	%edx, %edx
	jne	5f
	addq	$16, %rax
	testl	$16, %eax
	je	2f
	cmpq	%r8, %rax
	jae	8f
	movdqa	(%rax), %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %edx
	testl	%edx, %edx
	jne	5f
	addq	$16, %rax
	testl	$32, %eax
	jne	2f
20:	cmpq	%r8, %rax			/* 64 at a time, that are 64 of the same page */
	jae	8f
	movdqa	(%rax), %xmm0
	movdqa	16(%rax), %xmm2
	movdqa	32(%rax), %xmm3
	movdqa	48(%rax), %xmm4
	pcmpeqb	%xmm1, %xmm0
	pcmpeqb	%xmm1, %xmm2
	pcmpeqb	%xmm1, %xmm3
	pcmpeqb	%xmm1, %xmm4
	por	%xmm2, %xmm0
	por	%xmm4, %xmm3
	por	%xmm3, %xmm0
	pmovmskb %xmm0, %ecx
	addq	$64, %rax
	testl	%ecx, %ecx
	je	20b
	subq	$64, %rax
2:	cmpq	%r8, %rax			/* 32 at a time */
	jae	8f
	movdqa	(%rax), %xmm0
	movdqa	16(%rax), %xmm2
	pcmpeqb	%xmm1, %xmm0
	pcmpeqb	%xmm1, %xmm2
	movdqa	%xmm0, %xmm3
	por	%xmm2, %xmm3
	pmovmskb %xmm3, %ecx
	addq	$32, %rax
	testl	%ecx, %ecx
	jne	21f
	testl	$32, %eax
	je	20b
	jmp	2b
21:	pmovmskb %xmm0, %edx
	pmovmskb %xmm2, %ecx
	shll	$16, %ecx
	orl	%ecx, %edx
	subq	$32, %rax
5:	bsfl	%edx, %edx
	addq	%rdx, %rax
	cmpq	%r8, %rax
	jae	8f
	ret
8:	xorl	%eax, %eax
	ret

	FN	memrchr
	movzbl	%sil, %eax
	movd	%eax, %xmm1
	punpcklbw %xmm1, %xmm1
	punpcklwd %xmm1, %xmm1
	pshufd	$0, %xmm1, %xmm1
1:	cmpq	$16, %rdx
	jb	3f
	movdqu	-16(%rdi,%rdx), %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	testl	%eax, %eax
	jne	2f
	subq	$16, %rdx
	jmp	1b
2:	bsrl	%eax, %eax
	addq	%rdx, %rax
	leaq	-16(%rdi,%rax), %rax
	ret
3:	decq	%rdx
	js	8b
	cmpb	%sil, (%rdi,%rdx)
	jne	3b
	leaq	(%rdi,%rdx), %rax
	ret

/* where the text rdx (rcx bytes) is in rdi (rsi bytes): the first and the last byte of it are looked for together */
	FN	memmem
	testq	%rcx, %rcx
	je	9f
	cmpq	%rcx, %rsi
	jb	8f
	cmpq	$1, %rcx
	jne	1f
	xchgq	%rsi, %rdx
	movzbl	(%rsi), %esi
	jmp	memchr
1:	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	movq	%rdx, %r12
	movq	%rcx, %r13
	movzbl	(%rdx), %eax
	movd	%eax, %xmm4
	punpcklbw %xmm4, %xmm4
	punpcklwd %xmm4, %xmm4
	pshufd	$0, %xmm4, %xmm4
	movzbl	-1(%rdx,%rcx), %eax
	movd	%eax, %xmm5
	punpcklbw %xmm5, %xmm5
	punpcklwd %xmm5, %xmm5
	pshufd	$0, %xmm5, %xmm5
	leaq	1(%rsi), %rbp
	subq	%rcx, %rbp			/* rbp = how many places it can start at */
	leaq	-1(%rdi,%rcx), %rbx		/* rbx = where the last byte of it would be */
2:	cmpq	$16, %rbp
	jb	5f
	movdqu	(%rdi), %xmm0
	movdqu	(%rbx), %xmm1
	pcmpeqb	%xmm4, %xmm0
	pcmpeqb	%xmm5, %xmm1
	pand	%xmm1, %xmm0
	pmovmskb %xmm0, %r8d
	testl	%r8d, %r8d
	jne	3f
21:	addq	$16, %rdi
	addq	$16, %rbx
	subq	$16, %rbp
	jmp	2b
3:	bsfl	%r8d, %r9d
	leaq	(%rdi,%r9), %rax
	movl	$1, %ecx
4:	cmpq	%r13, %rcx
	jae	7f
	movzbl	(%rax,%rcx), %edx
	cmpb	(%r12,%rcx), %dl
	jne	41f
	incq	%rcx
	jmp	4b
41:	leal	-1(%r8), %edx
	andl	%edx, %r8d
	jne	3b
	jmp	21b
5:	testq	%rbp, %rbp
	je	6f
	movq	%rdi, %rax
	xorl	%ecx, %ecx
51:	cmpq	%r13, %rcx
	jae	7f
	movzbl	(%rax,%rcx), %edx
	cmpb	(%r12,%rcx), %dl
	jne	52f
	incq	%rcx
	jmp	51b
52:	incq	%rdi
	decq	%rbp
	jmp	5b
6:	xorl	%eax, %eax
7:	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
8:	xorl	%eax, %eax
	ret
9:	movq	%rdi, %rax
	ret

	FN	strlen
	pxor	%xmm1, %xmm1
	movq	%rdi, %rax
	andq	$-16, %rax
	movl	%edi, %ecx
	andl	$15, %ecx
	movdqa	(%rax), %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %edx
	shrl	%cl, %edx
	testl	%edx, %edx
	jne	2f
1:	addq	$16, %rax
	testl	$63, %eax
	je	3f
11:	movdqa	(%rax), %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %edx
	testl	%edx, %edx
	je	1b
	bsfl	%edx, %edx
	addq	%rdx, %rax
	subq	%rdi, %rax
	ret
3:	movdqa	(%rax), %xmm0			/* 64 at a time: the smallest byte of each place is 0 when one is */
	movdqa	32(%rax), %xmm2
	pminub	16(%rax), %xmm0
	pminub	48(%rax), %xmm2
	pminub	%xmm2, %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %edx
	addq	$64, %rax
	testl	%edx, %edx
	je	3b
	subq	$64, %rax
	jmp	11b
2:	bsfl	%edx, %eax
	ret

	FN	strnlen
	pushq	%rdi
	pushq	%rsi
	movq	%rsi, %rdx
	xorl	%esi, %esi
	call	memchr
	popq	%rcx
	popq	%rdi
	testq	%rax, %rax
	je	1f
	subq	%rdi, %rax
	ret
1:	movq	%rcx, %rax
	ret

	FN	strcmp
1:	movl	%edi, %eax
	andl	$4095, %eax
	movl	%esi, %ecx
	andl	$4095, %ecx
	cmpl	$4080, %eax
	ja	3f
	cmpl	$4080, %ecx
	ja	3f
	movdqu	(%rdi), %xmm0
	movdqu	(%rsi), %xmm1
	pxor	%xmm2, %xmm2
	pcmpeqb	%xmm0, %xmm2
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	pmovmskb %xmm2, %ecx
	xorl	$0xffff, %eax
	orl	%ecx, %eax
	jne	2f
	addq	$16, %rdi
	addq	$16, %rsi
	jmp	1b
2:	bsfl	%eax, %ecx
	movzbl	(%rdi,%rcx), %eax
	movzbl	(%rsi,%rcx), %ecx
	subl	%ecx, %eax
	ret
3:	movzbl	(%rdi), %eax
	movzbl	(%rsi), %ecx
	incq	%rdi
	incq	%rsi
	testl	%eax, %eax
	je	4f
	cmpl	%ecx, %eax
	je	1b
4:	subl	%ecx, %eax
	ret

	FN	strncmp
1:	decq	%rdx
	js	3f
	movzbl	(%rdi), %eax
	movzbl	(%rsi), %ecx
	incq	%rdi
	incq	%rsi
	testl	%eax, %eax
	je	2f
	cmpl	%ecx, %eax
	je	1b
2:	subl	%ecx, %eax
	ret
3:	xorl	%eax, %eax
	ret

	FN	strncasecmp
	leaq	1(%rdx), %r8
	jmp	1f
	FN	strcasecmp
	xorl	%r8d, %r8d			/* no end */
1:	decq	%r8
	je	5f
	movzbl	(%rdi), %eax
	movzbl	(%rsi), %ecx
	incq	%rdi
	incq	%rsi
	leal	-'A'(%rax), %edx
	cmpl	$25, %edx
	ja	2f
	addl	$32, %eax
2:	leal	-'A'(%rcx), %edx
	cmpl	$25, %edx
	ja	3f
	addl	$32, %ecx
3:	testl	%eax, %eax
	je	4f
	cmpl	%ecx, %eax
	je	1b
4:	subl	%ecx, %eax
	ret
5:	xorl	%eax, %eax
	ret

	FN	strcpy
	pushq	%rdi
	pushq	%rsi
	movq	%rsi, %rdi
	call	strlen
	leaq	1(%rax), %rdx
	popq	%rsi
	popq	%rdi
	jmp	memcpy
	FN	stpcpy
	pushq	%rdi
	pushq	%rsi
	movq	%rsi, %rdi
	call	strlen
	popq	%rsi
	popq	%rdi
	leaq	(%rdi,%rax), %rdx
	pushq	%rdx
	leaq	1(%rax), %rdx
	call	memcpy
	popq	%rax
	ret
	FN	strcat
	pushq	%rdi
	pushq	%rsi
	call	strlen
	popq	%rsi
	movq	(%rsp), %rdi
	addq	%rax, %rdi
	call	strcpy
	popq	%rax
	ret
	FN	strncpy
	movq	%rdi, %rax
1:	testq	%rdx, %rdx
	je	3f
	movzbl	(%rsi), %ecx
	movb	%cl, (%rdi)
	incq	%rdi
	decq	%rdx
	testl	%ecx, %ecx
	je	2f
	incq	%rsi
	jmp	1b
2:	movq	%rdx, %rcx			/* zeros up to the end */
	movq	%rax, %rdx
	xorl	%eax, %eax
	rep stosb
	movq	%rdx, %rax
3:	ret

	FN	strchrnul
	movzbl	%sil, %eax
	movd	%eax, %xmm1
	punpcklbw %xmm1, %xmm1
	punpcklwd %xmm1, %xmm1
	pshufd	$0, %xmm1, %xmm1
	pxor	%xmm2, %xmm2
	movq	%rdi, %rax
	andq	$-16, %rax
	movl	%edi, %ecx
	andl	$15, %ecx
	movdqa	(%rax), %xmm0
	movdqa	%xmm0, %xmm3
	pcmpeqb	%xmm1, %xmm0
	pcmpeqb	%xmm2, %xmm3
	por	%xmm3, %xmm0
	pmovmskb %xmm0, %edx
	shrl	%cl, %edx
	shll	%cl, %edx
	testl	%edx, %edx
	jne	2f
1:	addq	$16, %rax
	movdqa	(%rax), %xmm0
	movdqa	%xmm0, %xmm3
	pcmpeqb	%xmm1, %xmm0
	pcmpeqb	%xmm2, %xmm3
	por	%xmm3, %xmm0
	pmovmskb %xmm0, %edx
	testl	%edx, %edx
	je	1b
2:	bsfl	%edx, %edx
	addq	%rdx, %rax
	ret
	FN	strchr
	call	strchrnul
	cmpb	%sil, (%rax)
	jne	1f
	ret
1:	xorl	%eax, %eax
	ret
	FN	strrchr
	pushq	%rdi
	pushq	%rsi
	call	strlen
	leaq	1(%rax), %rdx
	popq	%rsi
	popq	%rdi
	jmp	memrchr
/* Where the text rsi is in rdi. Its first two bytes are looked for one after the other, 16 at once, and the end of rdi with them: who takes a long text apart asks
 * again for each piece, and to go to the end each time would be the square of it */
	FN	strstr
	movzbl	(%rsi), %eax
	testl	%eax, %eax
	je	9f
	movzbl	1(%rsi), %edx
	testl	%edx, %edx
	jne	1f
	movl	%eax, %esi
	jmp	strchr
1:	movd	%eax, %xmm4
	punpcklbw %xmm4, %xmm4
	punpcklwd %xmm4, %xmm4
	pshufd	$0, %xmm4, %xmm4
	movd	%edx, %xmm5
	punpcklbw %xmm5, %xmm5
	punpcklwd %xmm5, %xmm5
	pshufd	$0, %xmm5, %xmm5
	pxor	%xmm3, %xmm3
	movl	%edi, %ecx
	andl	$15, %ecx
	andq	$-16, %rdi
	movl	$-1, %r11d			/* what is before the text does not count */
	shll	%cl, %r11d
	xorl	%r10d, %r10d			/* 1: the 16 before end in the first one */
2:	movdqa	(%rdi), %xmm0
	movdqa	%xmm0, %xmm1
	movdqa	%xmm0, %xmm2
	pcmpeqb	%xmm4, %xmm0
	pcmpeqb	%xmm5, %xmm1
	pcmpeqb	%xmm3, %xmm2
	pmovmskb %xmm0, %eax
	pmovmskb %xmm1, %edx
	pmovmskb %xmm2, %r9d
	andl	%r11d, %eax
	andl	%r11d, %r9d
	leal	(%r10,%rax,2), %r8d		/* the second one here, with the first one before it */
	shrl	$15, %eax
	movl	%eax, %r10d
	andl	%edx, %r8d
	jne	4f
3:	movl	$-1, %r11d
	addq	$16, %rdi
	testl	%r9d, %r9d
	je	2b
	xorl	%eax, %eax
	ret
4:	testl	%r9d, %r9d			/* only those before its end */
	je	5f
	leal	-1(%r9), %edx
	xorl	%r9d, %edx
	andl	%edx, %r8d
	je	3b
5:	bsfl	%r8d, %ecx
	leaq	-1(%rdi,%rcx), %rax
	movl	$2, %ecx
6:	movzbl	(%rsi,%rcx), %edx
	testl	%edx, %edx
	je	8f
	cmpb	(%rax,%rcx), %dl
	jne	7f
	incq	%rcx
	jmp	6b
7:	leal	-1(%r8), %edx
	andl	%edx, %r8d
	jne	5b
	jmp	3b
8:	ret
9:	movq	%rdi, %rax
	ret

/* how many bytes at the start of rdi are in the text rsi, or are not */
	FN	strspn
	movl	$1, %r8d
	jmp	sp_go
	FN	strcspn
	xorl	%r8d, %r8d
sp_go:	subq	$40, %rsp			/* a bit for each byte */
	pxor	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movups	%xmm0, 16(%rsp)
1:	movzbl	(%rsi), %ecx
	testl	%ecx, %ecx
	je	2f
	btsl	%ecx, (%rsp)
	incq	%rsi
	jmp	1b
2:	xorl	%eax, %eax
3:	movzbl	(%rdi,%rax), %ecx
	testl	%ecx, %ecx
	je	4f
	xorl	%edx, %edx
	btl	%ecx, (%rsp)
	adcl	%edx, %edx
	cmpl	%r8d, %edx
	jne	4f
	incq	%rax
	jmp	3b
4:	addq	$40, %rsp
	ret

	FN	strndup
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	call	strnlen
	jmp	1f
	FN	strdup
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	call	strlen
1:	movq	%rax, %r12
	leaq	1(%rax), %rdi
	call	malloc
	movq	%rax, %r13
	testq	%rax, %rax
	je	2f
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	call	memcpy
	movb	$0, (%r13,%r12)
2:	movq	%r13, %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
