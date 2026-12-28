/* Lines in order, and folders gone through.
 *   io_sort(fds, n, how) > I     all the lines of n files (their numbers, 8 bytes each) to the standard output, in order of
 *                                their bytes. how: 1 by the number they start with  2 backwards  4 equal ones once
 *   io_walk(job, path) > I       everything below a folder, by name. See wk_dir
 * Sorting: a line is its first 8 bytes as a number and where it is. Those numbers are put in order digit by digit, without
 * comparing; only the lines whose first 8 bytes are the same are looked at again, by the next 8.
 */
	.set	FEW, 40				/* so few are put in their places one by one */
	.section .note.GNU-stack,"",@progbits
	.bss
	.balign	64
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
so_h:	.skip	8*256*8	
	.popsection
so_long: .skip	8				/* a number was seen that a double cannot hold */
nc_same: .skip	8				/* not 0: num_cmp says 0 for the same number, without looking at the line */
	.section .rodata
	.balign	16
so_nl:	.fill	16, 1, 10
s_ii:	.string	"iii"
	.balign	8
so_10:	.double	1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10, 1e11, 1e12, 1e13, 1e14, 1e15, 1e16, 1e17, 1e18, 1e19, 1e20, 1e21, 1e22
	.text

/* rdi, rsi: two lines, each up to its line end > eax below, at or above 0 */
	.type	ln_cmp, @function
ln_cmp:
	movdqa	so_nl(%rip), %xmm2
1:	movdqu	(%rdi), %xmm0
	movdqu	(%rsi), %xmm1
	pcmpeqb	%xmm0, %xmm1
	pcmpeqb	%xmm2, %xmm0
	pmovmskb %xmm1, %eax
	pmovmskb %xmm0, %ecx
	xorl	$0xffff, %eax
	orl	%ecx, %eax
	jne	2f
	addq	$16, %rdi
	addq	$16, %rsi
	jmp	1b
2:	bsfl	%eax, %eax
	movzbl	(%rsi,%rax), %ecx
	movzbl	(%rdi,%rax), %eax
	cmpl	%ecx, %eax
	je	3f
	cmpl	$10, %eax
	je	4f
	cmpl	$10, %ecx
	je	5f
3:	subl	%ecx, %eax
	ret
4:	movl	$-1, %eax
	ret
5:	movl	$1, %eax
	ret
	.type	ln_cmp2, @function
ln_cmp2:				/* the same for qsort */
	movq	8(%rdi), %rdi
	movq	8(%rsi), %rsi
	jmp	ln_cmp

/* rdi a line > rax its first 8 bytes as a number, zeros after its end; rdx is not 0 when the end is there. r8 r9 r10 are used */
	.macro	KEY8
	movq	(%rdi), %rax
	movabsq	$0x0a0a0a0a0a0a0a0a, %r8
	xorq	%rax, %r8
	movabsq	$0x0101010101010101, %r9
	movq	%r8, %rdx
	subq	%r9, %rdx
	notq	%r8
	andq	%r8, %rdx
	movabsq	$0x8080808080808080, %r8
	andq	%r8, %rdx
	je	91f
	movq	%rdx, %r8
	negq	%r8
	andq	%rdx, %r8
	shrq	$7, %r8
	decq	%r8
	andq	%r8, %rax
91:	bswapq	%rax
	.endm

/* the number a line starts with, so that they are in order as numbers without sign. rdi line > rax. Keeps rdi */
	.type	ln_num, @function
ln_num:
	movq	%rdi, %rsi
1:	movzbl	(%rsi), %ecx
	cmpb	$' ', %cl
	je	2f
	cmpb	$9, %cl
	jne	3f
2:	incq	%rsi
	jmp	1b
3:	xorl	%r8d, %r8d			/* minus */
	cmpb	$'-', %cl
	jne	4f
	incl	%r8d
	incq	%rsi
4:	xorl	%eax, %eax
	xorl	%edx, %edx			/* digits after the point; r9: the point was there */
	xorl	%r9d, %r9d
5:	movzbl	(%rsi), %ecx
	incq	%rsi
	subl	$'0', %ecx
	cmpl	$9, %ecx
	ja	7f
	movabsq	$900000000000000000, %r11
	cmpq	%r11, %rax
	jae	6f
	leaq	(%rax,%rax,4), %rax
	leaq	(%rcx,%rax,2), %rax
	addl	%r9d, %edx
	jmp	5b
6:	jmp	5b				/* it does not fit any more */
7:	cmpl	$'.'-'0', %ecx
	jne	8f
	testl	%r9d, %r9d
	jne	8f
	incl	%r9d
	jmp	5b
8:	movabsq	$1000000000000000, %r11		/* up to 15 digits and one division: nearest, so in order. More: num_cmp */
	cmpq	%r11, %rax
	jae	9f
	cmpl	$22, %edx
	ja	9f
	cvtsi2sdq %rax, %xmm0
	testl	%edx, %edx
	je	12f
	leaq	so_10(%rip), %r11
	divsd	(%r11,%rdx,8), %xmm0
	jmp	12f
9:	movl	$1, so_long(%rip)
	xorl	%eax, %eax
	ret
12:	movq	%xmm0, %rax
	btcq	$63, %rax
	testl	%r8d, %r8d
	je	13f
	shlq	$1, %rax			/* zero has no sign */
	movq	%xmm0, %rax
	testq	%rax, %rax
	jne	14f
	btcq	$63, %rax
13:	ret
14:	btsq	$63, %rax
	notq	%rax
	ret

/* the number that the line rdi starts with: r8 below 0, 0 or above  rsi rcx its whole digits and how many, no zeros first
 * rdx rax those after the point, no zeros last. Uses r9 */
	.type	num_parts, @function
num_parts:
	movl	$1, %r8d
1:	movzbl	(%rdi), %eax
	incq	%rdi
	cmpb	$' ', %al
	je	1b
	cmpb	$9, %al
	je	1b
	cmpb	$'-', %al
	jne	2f
	movq	$-1, %r8
	incq	%rdi
2:	decq	%rdi
3:	cmpb	$'0', (%rdi)
	jne	4f
	incq	%rdi
	jmp	3b
4:	movq	%rdi, %rsi
5:	movzbl	(%rdi), %eax
	leal	-'0'(%rax), %r9d
	cmpl	$9, %r9d
	ja	6f
	incq	%rdi
	jmp	5b
6:	movq	%rdi, %rcx
	subq	%rsi, %rcx
	xorl	%edx, %edx
	cmpb	$'.', %al
	movl	$0, %eax
	jne	9f
	incq	%rdi
	movq	%rdi, %rdx
7:	movzbl	(%rdi), %r9d
	subl	$'0', %r9d
	cmpl	$9, %r9d
	ja	9f
	incq	%rdi
	testl	%r9d, %r9d
	je	7b
	movq	%rdi, %rax			/* after the last one that counts */
	subq	%rdx, %rax
	jmp	7b
9:	movq	%rcx, %r9
	orq	%rax, %r9
	jne	10f
	xorl	%r8d, %r8d
10:	ret

/* line rdi > rax a number without sign that is in order with them: how big, and the first 15 digits. The same: num_cmp */
	.type	num_key, @function
num_key:
	subq	$8, %rsp
	call	num_parts
	movq	%rax, %r9
	leaq	(%rdx,%r9), %r10		/* r10 = the end of those after the point */
	leaq	(%rsi,%rcx), %r11		/* r11 = the end of the whole ones */
	xorl	%eax, %eax
	testq	%r8, %r8
	je	8f
	testq	%rcx, %rcx
	jne	2f
1:	cmpb	$'0', (%rdx)			/* below 1: so many zeros less */
	jne	2f
	incq	%rdx
	decq	%rcx
	jmp	1b
2:	cmpq	$1000, %rcx
	jg	6f
	cmpq	$-1000, %rcx
	jl	7f
	leaq	1024(%rcx), %rdi		/* rdi = how big */
	movl	$15, %ecx
3:	cmpq	%r11, %rsi
	jae	4f
	movzbl	(%rsi), %r9d
	incq	%rsi
	jmp	5f
4:	movl	$'0', %r9d
	cmpq	%r10, %rdx
	jae	5f
	movzbl	(%rdx), %r9d
	incq	%rdx
5:	leaq	(%rax,%rax,4), %rax
	leaq	-'0'(%r9,%rax,2), %rax
	decl	%ecx
	jne	3b
	shlq	$50, %rdi
	addq	%rdi, %rax
	jmp	8f
6:	movq	$2047, %rax
	shlq	$50, %rax
	jmp	8f
7:	movl	$1, %eax
	shlq	$50, %rax
8:	testq	%r8, %r8
	jns	9f
	negq	%rax
9:	btcq	$63, %rax
	addq	$8, %rsp
	ret

/* two pairs by the numbers of their lines, however long; the same number: the line itself, as GNU sort -n */
	.type	num_cmp, @function
num_cmp:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movq	8(%rdi), %rdi
	movq	8(%rsi), %rbx
	movq	%rdi, (%rsp)
	movq	%rbx, 8(%rsp)
	call	num_parts
	movq	%rsi, %r12
	movq	%rcx, %r13
	movq	%rdx, %r14
	movq	%rax, %r15
	movq	%r8, %rbp
	movq	%rbx, %rdi
	call	num_parts
	cmpq	%r8, %rbp
	jl	7f
	jg	8f
	testq	%rbp, %rbp
	je	6f
	cmpq	%rcx, %r13
	jb	3f
	ja	4f
	movq	%rdx, %rbx
	movq	%rax, 16(%rsp)
	movq	%r12, %rdi
	movq	%r13, %rdx
	call	memcmp@PLT
	testl	%eax, %eax
	js	3f
	jne	4f
	movq	%r14, %rdi
	movq	%rbx, %rsi
	movq	16(%rsp), %rdx
	cmpq	%rdx, %r15
	cmovb	%r15, %rdx
	testq	%rdx, %rdx
	je	2f
	call	memcmp@PLT
	testl	%eax, %eax
	js	3f
	jne	4f
2:	cmpq	16(%rsp), %r15
	jb	3f
	je	6f
4:	testq	%rbp, %rbp			/* the first one is further from zero */
	js	7f
	jmp	8f
3:	testq	%rbp, %rbp
	js	8f
7:	movl	$-1, %eax
	jmp	9f
6:	xorl	%eax, %eax
	cmpq	$0, nc_same(%rip)
	jne	9f
	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	call	ln_cmp
	jmp	9f
8:	movl	$1, %eax
9:	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* -n -u: the pairs from rdi on, rsi bytes apart, rdx of them > rdx how many have the number of the first, rax of those the line
 * that came first, as GNU sort -n -u keeps it */
	.type	num_run, @function
num_run:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movq	%rdx, %r12
	movq	8(%rdi), %r13
	movl	$1, %r14d
	movq	$1, nc_same(%rip)
1:	cmpq	%r12, %r14
	jae	9f
	movq	%r14, %rdi
	imulq	%rbp, %rdi
	addq	%rbx, %rdi
	movq	%rbx, %rsi
	call	num_cmp
	testl	%eax, %eax
	jne	9f
	movq	%r14, %rdi
	imulq	%rbp, %rdi
	movq	8(%rbx,%rdi), %rax
	cmpq	%r13, %rax
	cmovb	%rax, %r13
	incq	%r14
	jmp	1b
9:	movq	$0, nc_same(%rip)
	movq	%r13, %rax
	movq	%r14, %rdx
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* rdi pairs, rsi as much room, rdx how many: in order by the first of each pair; equal ones keep their places */
	.type	by_key, @function
by_key:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	leaq	so_h(%rip), %rbp
	movq	%rbp, %rdi
	xorl	%eax, %eax
	movl	$8*256, %ecx
	rep stosq
	/* how many there are of each digit, for the eight of them at once */
	xorl	%ecx, %ecx
1:	movq	%rcx, %rdx
	shlq	$4, %rdx
	movq	(%rbx,%rdx), %rax
	.macro	COUNT k
	movzbl	%al, %edx
	incq	\k*2048(%rbp,%rdx,8)
	.if	\k < 7
	shrq	$8, %rax
	.endif
	.endm
	COUNT 0
	COUNT 1
	COUNT 2
	COUNT 3
	COUNT 4
	COUNT 5
	COUNT 6
	COUNT 7
	incq	%rcx
	cmpq	%r13, %rcx
	jb	1b
	xorl	%r14d, %r14d			/* r14 = which digit, in bits */
2:	movl	%r14d, %ecx
	andl	$~1, %ecx
	movq	(%rbx), %rax
	shrq	%cl, %rax
	movzbl	%al, %eax
	cmpq	%r13, (%rbp,%rax,8)
	je	6f				/* all have the same one */
	xorl	%eax, %eax
	xorl	%edx, %edx
3:	movq	(%rbp,%rdx,8), %rsi
	movq	%rax, (%rbp,%rdx,8)
	addq	%rsi, %rax
	incl	%edx
	cmpl	$256, %edx
	jb	3b
	movq	%rbx, %rsi
	movq	%r13, %rdx
	shlq	$4, %rdx
	addq	%rbx, %rdx
4:	movdqu	(%rsi), %xmm0
	movq	(%rsi), %rax
	shrq	%cl, %rax
	movzbl	%al, %eax
	movq	(%rbp,%rax,8), %rdi
	incq	(%rbp,%rax,8)
	shlq	$4, %rdi
	movdqu	%xmm0, (%r12,%rdi)
	addq	$16, %rsi
	cmpq	%rdx, %rsi
	jb	4b
	xchgq	%rbx, %r12
	xorl	$1, %r14d			/* the lowest bit: they are in the other place now */
6:	addq	$2048, %rbp
	addl	$8, %r14d
	cmpl	$64, %r14d
	jb	2b
	testl	$1, %r14d
	je	7f
	movq	%r12, %rdi			/* back to where they were */
	movq	%rbx, %rsi
	movq	%r13, %rdx
	shlq	$4, %rdx
	call	memcpy@PLT
7:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* pairs already in order by their number: those with the same number, by the line. rdi pairs, rsi how many */
	.type	by_same, @function
by_same:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r14
	shlq	$4, %r14
	addq	%rbx, %r14
1:	cmpq	%r14, %rbx
	jae	9f
	movq	(%rbx), %rax
	leaq	16(%rbx), %r13
2:	cmpq	%r14, %r13
	jae	3f
	cmpq	%rax, (%r13)
	jne	3f
	addq	$16, %r13
	jmp	2b
3:	movq	%r13, %rsi
	subq	%rbx, %rsi
	shrq	$4, %rsi
	movq	%rbx, %rdi
	movq	%r13, %rbx
	cmpq	$1, %rsi
	je	1b
	movl	$16, %edx
	leaq	ln_pair_cmp(%rip), %rcx
	call	qsort@PLT
	jmp	1b
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* qsort of pairs: the lines, which are the second of each pair */
	.type	ln_pair_cmp, @function
ln_pair_cmp:
	movq	8(%rdi), %rdi
	movq	8(%rsi), %rsi
	jmp	ln_cmp

/* a few of them, each to its place: by number, and when ecx is not 0 by the lines after that. rdi pairs, rsi how many */
	.type	by_place, @function
by_place:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	leaq	(,%rsi,8), %rbp
	addq	%rbp, %rbp
	addq	%rbx, %rbp			/* rbp = end */
	movl	%ecx, %r14d
	leaq	16(%rbx), %r12
1:	cmpq	%rbp, %r12
	jae	9f
	movq	%r12, %r13
2:	movq	(%r12), %rax
3:	cmpq	%rbx, %r13
	je	5f
	cmpq	-16(%r13), %rax
	ja	5f
	jb	4f
	testl	%r14d, %r14d
	je	5f
	movq	-8(%r13), %rsi
	movq	8(%r12), %rdi
	call	ln_cmp
	testl	%eax, %eax
	movq	(%r12), %rax
	jge	5f
4:	subq	$16, %r13
	jmp	3b
5:	cmpq	%r12, %r13
	je	7f
	movdqu	(%r12), %xmm3
	movq	%r12, %rcx
6:	movdqu	-16(%rcx), %xmm0
	movdqu	%xmm0, (%rcx)
	subq	$16, %rcx
	cmpq	%r13, %rcx
	ja	6b
	movdqu	%xmm3, (%rcx)
7:	addq	$16, %r12
	jmp	1b
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* lines in order of their bytes. rdi pairs (only the second of each is there), rsi as much room, rdx how many, ecx how many
 * bytes are known to be the same already */
	.type	ln_sort, @function
ln_sort:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, %r14d
	cmpl	$512, %ecx
	jae	8f
	movq	%rbx, %rsi
	movq	%r13, %rcx
	xorl	%r11d, %r11d			/* r11 = an end was seen, or a zero: see below */
1:	movq	8(%rsi), %rdi
	addq	%r14, %rdi
	KEY8
	movq	%rax, (%rsi)
	addq	$16, %rsi
	decq	%rcx
	jne	1b
	cmpq	$FEW, %r13
	ja	2f
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movl	$1, %ecx
	call	by_place
	jmp	9f
2:	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	by_key
	/* those with the same number once more, by what follows */
	xorl	%r15d, %r15d
3:	movq	%r15, %rcx
	shlq	$4, %rcx
	movq	(%rbx,%rcx), %rax
	leaq	16(%rbx,%rcx), %rsi
	leaq	1(%r15), %rbp
4:	cmpq	%r13, %rbp
	jae	5f
	cmpq	(%rsi), %rax
	jne	5f
	incq	%rbp
	addq	$16, %rsi
	jmp	4b
5:	movq	%rbp, %rdx
	subq	%r15, %rdx			/* rdx = how many */
	cmpq	$1, %rdx
	je	7f
	leaq	(%rbx,%rcx), %rdi
	testb	%al, %al
	je	61f
6:	movq	%r12, %rsi
	leal	8(%r14), %ecx
	call	ln_sort
	jmp	7f
61:	/* they end inside these 8 bytes: they are equal. But a zero may be in a line too: then one by one */
	movq	%rdi, 8(%rsp)
	movq	%rdx, 16(%rsp)
	movq	%rdx, %rcx
	movq	%rdi, %rsi
62:	movq	8(%rsi), %rdi
	addq	%r14, %rdi
	KEY8
	testq	%rdx, %rdx
	je	63f
	/* the end is where the number has its first zero? */
	bsfq	%rdx, %rdx
	andl	$~7, %edx
	bswapq	%rax
	movabsq	$0x0101010101010101, %r9
	movq	%rax, %r8
	subq	%r9, %r8
	notq	%rax
	andq	%rax, %r8
	movabsq	$0x8080808080808080, %rax
	andq	%rax, %r8
	bsfq	%r8, %r8
	andl	$~7, %r8d
	cmpl	%edx, %r8d
	jne	63f
	addq	$16, %rsi
	decq	%rcx
	jne	62b
	jmp	7f
63:	movq	8(%rsp), %rdi
	movq	16(%rsp), %rsi
	movl	$16, %edx
	leaq	ln_cmp2(%rip), %rcx
	call	qsort@PLT
7:	movq	%rbp, %r15
	cmpq	%r13, %r15
	jb	3b
	jmp	9f
8:	/* very long and very alike */
	movq	%rbx, %rdi
	movq	%r13, %rsi
	movl	$16, %edx
	leaq	ln_cmp2(%rip), %rcx
	call	qsort@PLT
9:	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* 0 arguments  24 text  32 its size  40 room  48 pairs  56 room for as many  64 what fstat says (144) */
	.globl	h_io_sort
h_io_sort:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$216, %rsp
	leaq	s_ii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	$65536, 40(%rsp)
	movq	$0, 32(%rsp)
	/* all the files, one after another */
	xorl	%ebx, %ebx
1:	cmpq	8(%rsp), %rbx
	jae	2f
	movq	(%rsp), %rax
	movl	(%rax,%rbx,8), %edi
	leaq	64(%rsp), %rsi
	call	fstat@PLT
	movq	112(%rsp), %rax
	testq	%rax, %rax
	jle	11f
	addq	%rax, 40(%rsp)
11:	incq	%rbx
	jmp	1b
2:	movq	40(%rsp), %rdi
	addq	$64, %rdi
	call	malloc@PLT
	movq	%rax, 24(%rsp)
	xorl	%ebx, %ebx
3:	cmpq	8(%rsp), %rbx
	jae	6f
	movq	32(%rsp), %rbp
4:	movq	40(%rsp), %rdx
	subq	32(%rsp), %rdx
	cmpq	$4096, %rdx
	jae	41f
	shlq	40(%rsp)
	movq	24(%rsp), %rdi
	movq	40(%rsp), %rsi
	addq	$64, %rsi
	call	realloc@PLT
	movq	%rax, 24(%rsp)
	jmp	4b
41:	decq	%rdx
	movq	(%rsp), %rax
	movl	(%rax,%rbx,8), %edi
	movq	24(%rsp), %rsi
	addq	32(%rsp), %rsi
	call	read@PLT
	testq	%rax, %rax
	js	.Lso_bad
	je	5f
	addq	%rax, 32(%rsp)
	jmp	4b
5:	incq	%rbx
	movq	32(%rsp), %rax
	cmpq	%rbp, %rax
	je	3b
	movq	24(%rsp), %rcx
	cmpb	$10, -1(%rcx,%rax)
	je	3b
	movb	$10, (%rcx,%rax)
	incq	32(%rsp)
	jmp	3b
6:	movq	24(%rsp), %rdi
	movq	32(%rsp), %rsi
	movl	$10, %edx
	call	n_bytes
	movq	%rax, %r12			/* r12 = how many lines */
	xorl	%edi, %edi
	testq	%rax, %rax
	je	.Lso_ret
	movq	%rax, %rdi
	shlq	$4, %rdi
	call	malloc@PLT
	movq	%rax, 48(%rsp)
	movq	%r12, %rdi
	shlq	$4, %rdi
	call	malloc@PLT
	movq	%rax, 56(%rsp)
	movq	48(%rsp), %rbx
	movq	24(%rsp), %rdi
	movq	%r12, %r13
	movl	$0, so_long(%rip)
	testb	$1, 16(%rsp)
	jne	71f
7:	movq	%rdi, 8(%rbx)
	call	eol
	movq	%rax, %rdi
	addq	$16, %rbx
	decq	%r13
	jne	7b
	movq	48(%rsp), %rdi
	movq	56(%rsp), %rsi
	movq	%r12, %rdx
	xorl	%ecx, %ecx
	call	ln_sort
	jmp	8f
71:	movq	%rdi, 8(%rbx)
	call	ln_num
	movq	%rax, (%rbx)
	call	eol
	movq	%rax, %rdi
	addq	$16, %rbx
	decq	%r13
	jne	71b
	movq	48(%rsp), %rdi
	cmpl	$0, so_long(%rip)
	je	73f
	movq	%rdi, %rbx
	movq	%r12, %r13
74:	movq	8(%rbx), %rdi
	call	num_key
	movq	%rax, (%rbx)
	addq	$16, %rbx
	decq	%r13
	jne	74b
	movq	48(%rsp), %rdi
	movq	56(%rsp), %rsi
	movq	%r12, %rdx
	call	by_key
	movq	48(%rsp), %rbx
	movq	%r12, %r14
	shlq	$4, %r14
	addq	%rbx, %r14
75:	cmpq	%r14, %rbx			/* those with the same key, by all of their digits */
	jae	8f
	movq	(%rbx), %rax
	leaq	16(%rbx), %r13
76:	cmpq	%r14, %r13
	jae	77f
	cmpq	%rax, (%r13)
	jne	77f
	addq	$16, %r13
	jmp	76b
77:	movq	%r13, %rsi
	subq	%rbx, %rsi
	shrq	$4, %rsi
	movq	%rbx, %rdi
	movq	%r13, %rbx
	cmpq	$1, %rsi
	je	75b
	movl	$16, %edx
	leaq	num_cmp(%rip), %rcx
	call	qsort@PLT
	jmp	75b
73:
	cmpq	$FEW, %r12
	jbe	72f
	movq	56(%rsp), %rsi
	movq	%r12, %rdx
	call	by_key
	movq	48(%rsp), %rdi
	movq	%r12, %rsi
	call	by_same			/* #811: the same number, then the line itself */
	jmp	8f
72:	movq	%r12, %rsi
	movl	$1, %ecx			/* #811: the same number, then the line itself, as GNU sort -n */
	call	by_place
8:	/* out, from the first or from the last */
	movq	48(%rsp), %rbx
	movl	$16, %ebp
	testb	$2, 16(%rsp)
	je	81f
	movq	%r12, %rax
	decq	%rax
	shlq	$4, %rax
	addq	%rax, %rbx
	negq	%rbp
81:	xorl	%r14d, %r14d			/* r14 = the last one that was printed */
	leaq	(%rbp,%rbp,2), %r15
82:	leaq	(%rbx,%r15,4), %rax
	cmpq	$13, %r12
	jb	83f
	movq	8(%rax), %rax
	prefetcht0 (%rax)
	prefetcht0 63(%rax)
83:	movq	8(%rbx), %r13
	testb	$4, 16(%rsp)
	je	84f
	testb	$1, 16(%rsp)
	je	86f
	movq	%rbx, %rdi			/* -n -u: once for each number */
	movq	%rbp, %rsi
	movq	%r12, %rdx
	call	num_run
	movq	%rax, %r13
	decq	%rdx
	subq	%rdx, %r12
	imulq	%rbp, %rdx
	addq	%rdx, %rbx
	jmp	84f
86:	testq	%r14, %r14
	je	84f
	movq	%r13, %rdi
	movq	%r14, %rsi
	call	ln_cmp
	testl	%eax, %eax
	je	85f
84:	movq	%r13, %r14
	movq	%r13, %rdi
	call	eol
	movq	%rax, %rsi
	subq	%rdi, %rsi
	call	ob_put
85:	addq	%rbp, %rbx
	decq	%r12
	jne	82b
	call	ob_flush
	xorl	%edi, %edi
	jmp	.Lso_ret
.Lso_bad:
	movq	$-1, %rdi
.Lso_ret:
	addq	$216, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	jmp	sp_int

/* ---- folders ---------------------------------------------------------------------------------------------
 * job (128): 0 what: 0 print the paths  1 look for lines in the files (32)  2 add their sizes  3 print the names of this
 *  folder only, a / after those of folders  4 the same with permissions, size and date (both: 16 not 0, hidden ones too)
 *   8 only names like this (* ?), 0 any   16 only 1 files, 2 folders, 0 any   24 how deep: 1 what is in the folder, -1 all
 *  32 job of io_grep  40 how: 1 with the name  2 only names  4 how many  8 say nothing   48 bytes of the path that are not shown
 *  56 gives lines found  64 what could not be read  72 bytes   80 88 96 are ours: path, its room, its size
 */
	.type	wk_room, @function
wk_room:				/* room in the path for rsi bytes more. rbx job */
	addq	96(%rbx), %rsi
	addq	$16, %rsi
	cmpq	88(%rbx), %rsi
	ja	1f
	ret
1:	addq	%rsi, %rsi
	movq	%rsi, 88(%rbx)
	movq	80(%rbx), %rdi
	subq	$8, %rsp
	call	realloc@PLT
	addq	$8, %rsp
	movq	%rax, 80(%rbx)
	ret

/* the path cannot be read: say so, and go on */
	.type	wk_bad, @function
wk_bad:
	pushq	%r12
	call	__errno_location@PLT
	movl	(%rax), %edi
	call	strerror@PLT
	movq	%rax, %rcx
	movl	$2, %edi
	leaq	wk_say(%rip), %rsi
	movq	80(%rbx), %rdx
	xorl	%eax, %eax
	call	dprintf@PLT
	incq	64(%rbx)
	popq	%r12
	ret

/* is the name rdi like rsi? * any text, ? one byte > eax */
	.type	wk_like, @function
wk_like:
	xorl	%r8d, %r8d			/* r8 = after the last star, r9 where it was tried */
1:	movzbl	(%rdi), %eax
	movzbl	(%rsi), %ecx
	cmpb	$'*', %cl
	je	3f
	testb	%al, %al
	je	5f
	cmpb	$'?', %cl
	je	2f
	cmpb	%cl, %al
	jne	4f
2:	incq	%rdi
	incq	%rsi
	jmp	1b
3:	incq	%rsi
	movq	%rsi, %r8
	movq	%rdi, %r9
	jmp	1b
4:	testq	%r8, %r8
	je	6f
	incq	%r9
	movq	%r9, %rdi
	movq	%r8, %rsi
	jmp	1b
5:	testb	%cl, %cl
	jne	6f
	movl	$1, %eax
	ret
6:	xorl	%eax, %eax
	ret

/* everything in the folder that is open as edi, whose path is the one of the job; esi how deep. rbx job. Closes it
 * 0 what the system gave  8 its room  16 pairs  24 how deep  32 size of the path before  40 the name in the path  48 what lstat says
 * 208 which folder it is, when it is closed while what is below is looked at
 * r12 fd  r13 how many bytes, then how many names  r14 which pair  r15 where a record is  rbp kind */
	.set	WKOPEN, 128			/* so many levels stay open. Further down each folder is closed before the one below, and opened again as its .. */
	.set	WKDEEP, 20000			/* the stack has room for these, and not for many more */
	.type	wk_dir, @function
wk_dir:
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$224, %rsp
	incl	wk_level(%rip)
	movl	%edi, %r12d
	movslq	%esi, %rsi
	movq	%rsi, 24(%rsp)
	movq	96(%rbx), %rax
	movq	%rax, 32(%rsp)
	movq	$32768, 8(%rsp)
	movl	$32768+64, %edi
	call	malloc@PLT
	movq	%rax, (%rsp)
	xorl	%r13d, %r13d
1:	movq	8(%rsp), %rcx
	subq	%r13, %rcx
	cmpq	$4096, %rcx
	jae	2f
	shlq	8(%rsp)
	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	addq	$64, %rsi
	call	realloc@PLT
	movq	%rax, (%rsp)
	jmp	1b
2:	movl	$217, %edi			/* getdents64 */
	movl	%r12d, %esi
	movq	(%rsp), %rdx
	addq	%r13, %rdx
	xorl	%eax, %eax
	call	syscall@PLT
	testq	%rax, %rax
	js	3f
	je	4f
	addq	%rax, %r13
	jmp	1b
3:	call	wk_bad
4:	/* each record: 8 what we need no more, its size goes there  16 bytes to the next (2)  18 kind  19 name */
	movq	%r13, %rdi			/* a record has 24 bytes at least: 16 for its pair and 16 of room fit in twice as many */
	shlq	$1, %rdi
	addq	$64, %rdi
	call	malloc@PLT
	movq	%rax, 16(%rsp)
	movq	(%rsp), %r15
	leaq	(%r15,%r13), %rbp
	xorl	%r14d, %r14d
5:	cmpq	%rbp, %r15
	jae	7f
	cmpb	$'.', 19(%r15)
	jne	6f
	cmpq	$1, (%rbx)			/* those that start with a dot are not looked into */
	je	61f
	jb	62f
	cmpq	$2, (%rbx)			/* nor said, unless asked */
	je	62f
	cmpq	$0, 16(%rbx)
	je	61f
62:	cmpb	$0, 20(%r15)
	je	61f
	cmpb	$'.', 20(%r15)
	jne	6f
	cmpb	$0, 21(%r15)
	je	61f
6:	leaq	19(%r15), %rdi
	call	strlen@PLT
	movq	%rax, 8(%r15)
	movb	$10, 19(%r15,%rax)
	movq	%r14, %rcx
	shlq	$4, %rcx
	addq	16(%rsp), %rcx
	leaq	19(%r15), %rax
	movq	%rax, 8(%rcx)
	incq	%r14
61:	movzwl	16(%r15), %eax
	addq	%rax, %r15
	jmp	5b
7:	movq	%r14, %r13
	xorl	%r14d, %r14d
	testq	%r13, %r13
	je	.Lwd_end
	movq	16(%rsp), %rdi
	movq	%r13, %rsi
	shlq	$4, %rsi
	addq	%rdi, %rsi
	movq	%r13, %rdx
	xorl	%ecx, %ecx
	call	ln_sort
.Lwd_each:
	movq	%r14, %rax
	shlq	$4, %rax
	addq	16(%rsp), %rax
	movq	8(%rax), %r15
	subq	$19, %r15
	movq	32(%rsp), %rax
	movq	%rax, 96(%rbx)
	movq	8(%r15), %rsi
	call	wk_room
	movq	80(%rbx), %rdi
	movq	96(%rbx), %rcx
	testq	%rcx, %rcx
	je	1f
	cmpb	$'/', -1(%rdi,%rcx)
	je	1f
	movb	$'/', (%rdi,%rcx)
	incq	%rcx
1:	addq	%rcx, %rdi
	movq	%rdi, 40(%rsp)
	movq	8(%r15), %rdx
	addq	%rdx, %rcx
	movq	%rcx, 96(%rbx)
	leaq	19(%r15), %rsi
	movb	$0, (%rdi,%rdx)
	call	memcpy@PLT
	movzbl	18(%r15), %ebp
	testl	%ebp, %ebp
	jne	2f
	/* this system of files does not say what it is */
	movl	%r12d, %edi
	movq	40(%rsp), %rsi
	leaq	48(%rsp), %rdx
	movl	$256, %ecx
	call	fstatat@PLT
	testl	%eax, %eax
	jne	.Lwd_bad
	movl	72(%rsp), %ebp
	shrl	$12, %ebp
	andl	$15, %ebp
2:	movq	(%rbx), %rax
	testq	%rax, %rax
	je	.Lwd_print
	cmpq	$3, %rax
	jae	.Lwd_list
	cmpl	$4, %ebp
	je	.Lwd_down
	cmpq	$1, %rax
	je	.Lwd_grep
	movl	%r12d, %edi
	movq	40(%rsp), %rsi
	leaq	48(%rsp), %rdx
	movl	$256, %ecx
	call	fstatat@PLT
	testl	%eax, %eax
	jne	.Lwd_bad
	movq	96(%rsp), %rax
	addq	%rax, 72(%rbx)
	jmp	.Lwd_next
/* rwxrwxrwx       size 2026-12-24 10:30 name. The frame: 48 what lstat says (mode 72, size 96, changed 136)  144 what localtime
 * says, over what is not needed */
.Lwd_list:
	jne	1f
	call	.Lwd_say
	jmp	.Lwd_next
1:	movl	%r12d, %edi
	movq	40(%rsp), %rsi
	leaq	48(%rsp), %rdx
	movl	$256, %ecx
	call	fstatat@PLT
	testl	%eax, %eax
	jne	.Lwd_bad
	movl	72(%rsp), %ecx
	movb	$'-', 176(%rsp)
	movl	%ecx, %eax
	shrl	$12, %eax
	andl	$15, %eax
	cmpl	$4, %eax
	jne	2f
	movb	$'d', 176(%rsp)
2:	cmpl	$10, %eax
	jne	3f
	movb	$'l', 176(%rsp)
3:	leaq	177(%rsp), %rdi
	leaq	wk_rwx(%rip), %rsi
	movl	$8, %edx
4:	movb	$'-', %al
	btl	%edx, %ecx
	jnc	5f
	movb	(%rsi), %al
5:	movb	%al, (%rdi)
	incq	%rdi
	incq	%rsi
	decl	%edx
	jns	4b
	movb	$' ', (%rdi)
	leaq	176(%rsp), %rdi
	movl	$11, %esi
	call	ob_put_any
	movq	96(%rsp), %rdi
	movl	$10, %esi
	movl	$' ', %edx
	call	ob_num
	/* a date takes long: the one before is often in the same minute */
	movq	136(%rsp), %rax
	movl	$60, %ecx
	cqto
	idivq	%rcx
	testq	%rdx, %rdx
	jns	6f
	decq	%rax
6:	cmpq	%rax, wk_min(%rip)
	je	7f
	movq	%rax, wk_min(%rip)
	leaq	136(%rsp), %rdi
	leaq	144(%rsp), %rsi
	call	localtime_r@PLT
	leaq	wk_date(%rip), %rdi
	movl	$24, %esi
	leaq	wk_shape(%rip), %rdx
	leaq	144(%rsp), %rcx
	call	strftime@PLT
7:	leaq	wk_date(%rip), %rdi
	movl	$17, %esi
	call	ob_put_any
	movl	72(%rsp), %ebp
	shrl	$12, %ebp
	andl	$15, %ebp
	call	.Lwd_say
	jmp	.Lwd_next
/* the name, and what comes after it. The frame is 8 further */
.Lwd_say:
	subq	$8, %rsp
	movq	40+16(%rsp), %rdi
	movq	8(%r15), %rsi
	call	ob_put_any
	leaq	wk_slash(%rip), %rdi
	movl	$2, %esi
	cmpl	$4, %ebp
	je	1f
	incq	%rdi
	movl	$1, %esi
	cmpl	$10, %ebp
	jne	1f
	cmpq	$4, (%rbx)
	jne	1f
	leaq	wk_to(%rip), %rdi		/* a link: where it goes */
	movl	$4, %esi
	call	ob_put_any
	movl	%r12d, %edi
	movq	40+16(%rsp), %rsi
	leaq	wk_link(%rip), %rdx
	movl	$4096, %ecx
	call	readlinkat@PLT
	testq	%rax, %rax
	jns	2f
	xorl	%eax, %eax
2:	leaq	wk_link(%rip), %rdi
	movq	%rax, %rsi
	call	ob_put_any
	leaq	wk_slash+1(%rip), %rdi
	movl	$1, %esi
1:	call	ob_put_any
	addq	$8, %rsp
	ret
.Lwd_print:
	movq	16(%rbx), %rax
	testq	%rax, %rax
	je	2f
	movl	$8, %ecx
	cmpq	$1, %rax
	je	1f
	movl	$4, %ecx
1:	cmpl	%ecx, %ebp
	jne	3f
2:	movq	8(%rbx), %rsi
	testq	%rsi, %rsi
	je	21f
	movq	40(%rsp), %rdi
	call	wk_like
	testl	%eax, %eax
	je	3f
21:	movq	80(%rbx), %rdi
	movq	96(%rbx), %rsi
	movb	$10, (%rdi,%rsi)
	incq	%rsi
	call	ob_put_any
	movq	80(%rbx), %rdi
	movq	96(%rbx), %rsi
	movb	$0, (%rdi,%rsi)
3:	cmpl	$4, %ebp
	jne	.Lwd_next
.Lwd_down:
	movq	24(%rsp), %rax
	cmpq	$1, %rax
	je	.Lwd_next
	cmpl	$WKDEEP, wk_level(%rip)
	jae	5f
	movl	%r12d, %edi
	movq	40(%rsp), %rsi
	movl	$0x0b0000, %edx			/* O_DIRECTORY O_NOFOLLOW O_CLOEXEC */
	xorl	%eax, %eax
	call	openat@PLT
	testl	%eax, %eax
	js	.Lwd_bad
	movl	%eax, %ebp
	cmpl	$WKOPEN, wk_level(%rip)
	jbe	2f
	movl	%r12d, %edi			/* there may be thousands of levels, and a process has some 1,000 files */
	leaq	48(%rsp), %rsi
	call	fstat@PLT
	movdqu	48(%rsp), %xmm0
	movups	%xmm0, 208(%rsp)
	movl	%r12d, %edi
	call	close@PLT
	movl	$-1, %r12d
2:	movl	%ebp, %edi
	movq	24(%rsp), %rsi
	decq	%rsi
	testq	%rsi, %rsi
	jns	1f
	movq	$-1, %rsi
1:	call	wk_dir
	testl	%r12d, %r12d
	jns	.Lwd_stop
	movq	32(%rsp), %rax			/* the way to this one, in the place of what was below */
	movq	%rax, 96(%rbx)
	movq	80(%rbx), %rcx
	movb	$0, (%rcx,%rax)
	movl	wk_up(%rip), %r12d
	call	.Lwd_same
	je	.Lwd_stop
	movq	80(%rbx), %rdi			/* by its name: Windows does not have the .. of what is very deep */
	movl	$0x090000, %esi
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %r12d
	call	.Lwd_same
	je	.Lwd_stop
	call	__errno_location@PLT		/* somebody moved it: the rest of it cannot be seen */
	movl	$2, (%rax)
	call	wk_bad
	jmp	.Lwd_end
5:	call	__errno_location@PLT
	movl	$36, (%rax)			/* the name is too long */
	jmp	.Lwd_bad
.Lwd_grep:
	cmpl	$8, %ebp
	jne	.Lwd_next
	movl	%r12d, %edi
	movq	40(%rsp), %rsi
	movl	$0x080000, %edx
	xorl	%eax, %eax
	call	openat@PLT
	testl	%eax, %eax
	js	.Lwd_bad
	movl	%eax, %ebp
	movq	32(%rbx), %rdi
	movq	80(%rbx), %rax
	addq	48(%rbx), %rax
	testb	$1, 40(%rbx)
	jne	1f
	xorl	%eax, %eax
1:	movq	%rax, 8(%rdi)
	movl	%ebp, %esi
	call	gr_run
	movq	%rax, %r15
	movl	%ebp, %edi
	call	close@PLT
	testq	%r15, %r15
	js	.Lwd_bad
	je	.Lwd_next
	addq	%r15, 56(%rbx)
	testb	$8, 40(%rbx)
	jne	.Lwd_end
	movq	32(%rbx), %rax
	testb	$2, 40(%rbx)
	jne	3f
	testb	$4, 40(%rbx)
	jne	2f
	cmpq	$0, 112(%rax)
	je	.Lwd_next
	leaq	wk_bin1(%rip), %rdi
	movl	$12, %esi
	call	ob_put_any
	call	.Lwd_name
	leaq	wk_bin2(%rip), %rdi
	movl	$8, %esi
	call	ob_put_any
	jmp	.Lwd_next
2:	testb	$1, 40(%rbx)
	je	21f
	call	.Lwd_name
	leaq	wk_colon(%rip), %rdi
	movl	$1, %esi
	call	ob_put_any
21:	movq	%r15, %rdi
	movl	$1, %esi
	movl	$10, %edx
	call	ob_num
	jmp	.Lwd_next
3:	call	.Lwd_name
	leaq	so_nl(%rip), %rdi
	movl	$1, %esi
	call	ob_put
	jmp	.Lwd_next
.Lwd_bad:
	call	wk_bad
.Lwd_next:
	incq	%r14
	cmpq	%r13, %r14
	jb	.Lwd_each
.Lwd_end:
	decl	wk_level(%rip)
	cmpl	$WKOPEN, wk_level(%rip)		/* the one above was closed */
	jbe	1f
	movl	$-1, wk_up(%rip)
	testl	%r12d, %r12d
	js	2f
	movl	%r12d, %edi
	leaq	wk_dots(%rip), %rsi
	movl	$0x090000, %edx
	xorl	%eax, %eax
	call	openat@PLT
	movl	%eax, wk_up(%rip)
1:	testl	%r12d, %r12d
	js	2f
	movl	%r12d, %edi
	call	close@PLT
2:
	movq	(%rsp), %rdi
	call	free@PLT
	movq	16(%rsp), %rdi
	call	free@PLT
	addq	$224, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	ret
/* is r12 the folder that was closed? ZF. When it is not, r12 is closed and below 0. The frame is 8 further */
.Lwd_same:
	testl	%r12d, %r12d
	js	8f
	subq	$8, %rsp
	movl	%r12d, %edi
	leaq	48+16(%rsp), %rsi
	call	fstat@PLT
	addq	$8, %rsp
	movdqu	48+8(%rsp), %xmm0
	movdqu	208+8(%rsp), %xmm1
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	cmpl	$0xffff, %eax
	je	9f
	subq	$8, %rsp
	movl	%r12d, %edi
	call	close@PLT
	addq	$8, %rsp
	movl	$-1, %r12d
8:	testl	%r12d, %r12d			/* it is below 0 */
9:	ret
.Lwd_stop:				/* back from a folder: is it enough? */
	cmpq	$1, (%rbx)
	jne	.Lwd_next
	testb	$8, 40(%rbx)
	je	.Lwd_next
	cmpq	$0, 56(%rbx)
	je	.Lwd_next
	jmp	.Lwd_end
.Lwd_name:
	movq	80(%rbx), %rdi
	movq	96(%rbx), %rsi
	addq	48(%rbx), %rdi
	subq	48(%rbx), %rsi
	jmp	ob_put_any

	.globl	h_io_walk
h_io_walk:
	pushq	%rbx
	pushq	%r12
	subq	$24, %rsp
	leaq	wk_is(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx
	movq	$0, 56(%rbx)
	movq	$0, 64(%rbx)
	movq	$0, 72(%rbx)
	movq	$0, 80(%rbx)
	movq	$0, 88(%rbx)
	movq	$0, 96(%rbx)
	movl	$0, wk_level(%rip)
	movq	8(%rsp), %rdi
	call	strlen@PLT
	movq	%rax, %r12
	leaq	4096(%rax), %rsi
	call	wk_room
	movq	%r12, 96(%rbx)
	movq	80(%rbx), %rdi
	movq	8(%rsp), %rsi
	leaq	1(%r12), %rdx
	call	memcpy@PLT
	movq	80(%rbx), %rdi
	movl	$0x090000, %esi
	xorl	%eax, %eax
	call	open@PLT
	testl	%eax, %eax
	js	1f
	movl	%eax, %edi
	movq	24(%rbx), %rsi
	testq	%rsi, %rsi
	je	2f
	call	wk_dir
	jmp	2f
1:	call	wk_bad
2:	call	ob_flush
	movq	80(%rbx), %rdi
	call	free@PLT
	movq	72(%rbx), %rdi
	cmpq	$2, (%rbx)
	je	3f
	movq	56(%rbx), %rdi
3:	addq	$24, %rsp
	popq	%r12
	popq	%rbx
	jmp	sp_int

	.section .rodata
	.globl	n_io_sort, n_io_walk
n_io_sort: .string "io_sort"
n_io_walk: .string "io_walk"
wk_is:	.string	"is"
wk_say:	.string	"lyn: %s: %s\n"
wk_bin1: .string "binary file "
wk_bin2: .string " has it\n"
wk_colon: .string ":"
wk_rwx:	.string	"rwxrwxrwx"
wk_slash: .string "/\n"
wk_to:	.string	" -> "
wk_dots: .string ".."
wk_shape: .string "%Y-%m-%d %H:%M "
	.data
	.balign	8
wk_min:	.quad	-0x7fffffffffffffff
	.bss
wk_date: .skip	32
	.balign	4
wk_level: .skip	4				/* how many of wk_dir are one inside of the other */
wk_up:	.skip	4				/* the folder above the one that was just left, below 0 none */
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
wk_link:	.skip	4112	
	.popsection
