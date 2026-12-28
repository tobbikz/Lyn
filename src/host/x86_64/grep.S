/* Lines like a pattern, in bulk.
 *   io_grep(job, fd) > I     how many lines were chosen, printed as asked; -1 when it cannot be read
 * job (128 bytes, zeros where nothing is said):
 *   0 how: 1 the others  2 say nothing  4 numbers  8 whole word (only with `whole`)  16 only the part  32 the first is enough
 *   8 name before each line (text, 0 none)
 *  16 a text that every match has: its letters   24 the same letters in the other case   32 how many   40 it is all of the pattern
 *  48 program of std/pattern.lyn   56 its steps   64 at most so many (0: all)   72 lines after each   80 work memory of mem_match
 *  88 96 104 are ours   112 gives 1 when there was a zero: not a text, nothing of it is printed
 *
 * The pattern is followed as a table that is made while it is needed: one look for each byte, whatever the pattern is. A row
 * of the table is a set of steps of the program (those reached by the bytes so far), and whether the byte before was part
 * of a word or the line starts here. What a step says about the next byte ($ \b) is answered when that byte comes.
 */
	.set	ROWS, 4000
	.set	NL, 0x80000000		/* in an entry: the line ended */
	.set	HIT, 0x40000000			/* in an entry of a table of the second kind: a match ended before this byte */
	.section .note.GNU-stack,"",@progbits
	.section .rodata
g_ii:	.string	"ii"
	.balign	16
g_nl:	.fill	16, 1, 10
	.text

/* ---- the table ---------------------------------------------------------------------------------------
 * 0 entries  8 program  16 steps  24 words of a set  32 sets  40 rows used  48 index  56 kind  64 stack  72 marks
 * 80 the set being made  88 how many times it was emptied  96 104 112 rows to start from: line, after a sign, after a letter
 * An entry is row*256. Row 0: not known yet. Row 1: a match (kind 0), or nothing more can match (kind 1).
 * Kind 0 looks for a match that starts anywhere, kind 1 only where it is started, and goes on to the longest */
	.type	dt_new, @function
dt_new:					/* rdi program, rsi steps, edx kind > rax */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %r12
	movq	%rsi, %r13
	movl	%edx, %r14d
	movl	$1, %edi
	movl	$128, %esi
	call	calloc@PLT
	movq	%rax, %rbx
	movq	%r12, 8(%rbx)
	movq	%r13, 16(%rbx)
	movq	%r14, 56(%rbx)
	leaq	63(%r13), %rax
	shrq	$6, %rax
	movq	%rax, 24(%rbx)
	movl	$ROWS*1024, %esi
	call	.Ldt_room
	movq	%rax, (%rbx)
	movq	24(%rbx), %rsi
	incq	%rsi
	imulq	$ROWS*8, %rsi
	call	.Ldt_room
	movq	%rax, 32(%rbx)
	movq	$2, 40(%rbx)
	movl	$32768, %esi
	call	.Ldt_room
	movq	%rax, 48(%rbx)
	movq	%r13, %rdi
	shlq	$4, %rdi
	addq	$64, %rdi
	call	malloc@PLT
	movq	%rax, 64(%rbx)
	movq	24(%rbx), %rdi
	leaq	16(,%rdi,8), %rdi
	call	malloc@PLT
	movq	%rax, 72(%rbx)
	movq	24(%rbx), %rdi
	leaq	16(,%rdi,8), %rdi
	call	malloc@PLT
	movq	%rax, 80(%rbx)
	movq	%rbx, %rax
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ldt_room:				/* rsi bytes of zeros, that cost nothing until they are used */
	subq	$8, %rsp
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$0x4022, %ecx
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	addq	$8, %rsp
	cmpq	$-1, %rax
	je	1f
	ret
1:	movl	$2, %edi
	leaq	g_room(%rip), %rsi
	movl	$23, %edx
	call	write@PLT
	movl	$2, %edi
	call	exit@PLT

/* the row of the set at 80, made when it is not there. rbx table > eax its entry. Keeps r12 to r15 and rbp */
	.type	dt_row, @function
dt_row:
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	24(%rbx), %r12			/* r12 = words, the marks of the place are one more */
	incq	%r12
1:	movq	80(%rbx), %rsi
	movabsq	$0x9E3779B97F4A7C15, %r8
	xorl	%eax, %eax
	xorl	%ecx, %ecx
2:	xorq	(%rsi,%rcx,8), %rax
	imulq	%r8, %rax
	movq	%rax, %rdx
	shrq	$29, %rdx
	xorq	%rdx, %rax
	incq	%rcx
	cmpq	%r12, %rcx
	jb	2b
	andl	$8191, %eax
	movl	%eax, %r13d
3:	movq	48(%rbx), %rdx
	movl	(%rdx,%r13,4), %r14d
	testl	%r14d, %r14d
	je	5f
	movq	%r14, %rdi
	imulq	%r12, %rdi
	shlq	$3, %rdi
	addq	32(%rbx), %rdi
	xorl	%ecx, %ecx
4:	movq	(%rdi,%rcx,8), %rax
	cmpq	(%rsi,%rcx,8), %rax
	jne	41f
	incq	%rcx
	cmpq	%r12, %rcx
	jb	4b
	jmp	9f
41:	incl	%r13d
	andl	$8191, %r13d
	jmp	3b
5:	movq	40(%rbx), %r14
	cmpq	$ROWS, %r14
	jb	6f
	/* full: all is forgotten, and made again as it is needed */
	movq	$2, 40(%rbx)
	incq	88(%rbx)
	movq	$0, 96(%rbx)
	movq	$0, 104(%rbx)
	movq	$0, 112(%rbx)
	movq	(%rbx), %rdi
	movl	$ROWS*1024, %esi
	movl	$4, %edx
	call	madvise@PLT
	movq	48(%rbx), %rdi
	xorl	%esi, %esi
	movl	$32768, %edx
	call	memset@PLT
	jmp	1b
6:	movq	48(%rbx), %rdx
	movl	%r14d, (%rdx,%r13,4)
	incq	40(%rbx)
	movq	%r14, %rdi
	imulq	%r12, %rdi
	shlq	$3, %rdi
	addq	32(%rbx), %rdi
	xorl	%ecx, %ecx
7:	movq	(%rsi,%rcx,8), %rax
	movq	%rax, (%rdi,%rcx,8)
	incq	%rcx
	cmpq	%r12, %rcx
	jb	7b
9:	movl	%r14d, %eax
	shll	$8, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	ret

/* rdi table, esi 0 a line starts, 1 after a sign, 2 after a letter > eax the entry of that row */
	.type	dt_start, @function
dt_start:
	movl	%esi, %esi
	movq	96(%rdi,%rsi,8), %rax
	testq	%rax, %rax
	je	1f
	ret
1:	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	80(%rbx), %rdi
	movq	24(%rbx), %rcx
	xorl	%eax, %eax
	rep stosq
	movl	$2, %eax
	testl	%r12d, %r12d
	je	2f
	leal	-1(%r12), %eax
2:	movq	%rax, (%rdi)
	cmpq	$0, 56(%rbx)
	je	3f
	movq	80(%rbx), %rdi
	movq	$1, (%rdi)			/* the first step */
3:	call	dt_row
	movq	%rax, 96(%rbx,%r12,8)
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

	.type	is_word, @function
is_word:				/* eax a byte > eax 1 in a word: letters, digits, _ and anything above ASCII; r9 is lost */
	cmpl	$128, %eax
	jae	2f
	cmpl	$'_', %eax
	je	2f
	leal	-'0'(%rax), %r9d
	cmpl	$9, %r9d
	jbe	2f
	orl	$32, %eax
	subl	$'a', %eax
	cmpl	$25, %eax
	jbe	2f
	xorl	%eax, %eax
	ret
2:	movl	$1, %eax
	ret

/* an entry that is not known yet: rdi table, esi row*256, edx the byte > eax the entry, that is put in its place
 * r12 the set of the row  r13 the byte  r14 marks  r15 the set that is made  rbp program
 * 0 row and byte  8 how many times it was emptied  16 a match ends here  24 what the row knows  32 the next byte is in a word */
	.type	dt_step, @function
dt_step:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$40, %rsp
	movq	%rdi, %rbx
	movl	%edx, %r13d
	movl	%esi, %eax
	addl	%edx, %eax
	movq	%rax, (%rsp)
	movq	88(%rbx), %rax
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
	movl	%esi, %r12d
	shrl	$8, %r12d
	movq	24(%rbx), %rcx
	incq	%rcx
	imulq	%rcx, %r12
	shlq	$3, %r12
	addq	32(%rbx), %r12
	movq	-8(%r12,%rcx,8), %rax
	movq	%rax, 24(%rsp)
	movl	%r13d, %eax
	call	is_word
	movq	%rax, 32(%rsp)
	movq	8(%rbx), %rbp
	movq	72(%rbx), %r14
	movq	80(%rbx), %r15
	movq	%r14, %rdi
	xorl	%eax, %eax
	rep stosq
	movq	%r15, %rdi
	movq	24(%rbx), %rcx
	rep stosq
	movq	32(%rsp), %rax
	movq	%rax, (%rdi)
	cmpq	$0, 56(%rbx)
	jne	1f
	/* a match may start at every byte, but not in the middle of a letter */
	movl	%r13d, %eax
	andl	$0xc0, %eax
	cmpl	$0x80, %eax
	je	1f
	xorl	%edx, %edx
	call	.Lds_walk
1:	xorl	%r8d, %r8d
2:	cmpq	24(%rbx), %r8
	jae	4f
	movq	(%r12,%r8,8), %rcx
3:	testq	%rcx, %rcx
	je	31f
	bsfq	%rcx, %rdx
	leaq	-1(%rcx), %rax
	andq	%rax, %rcx
	movq	%r8, %rax
	shlq	$6, %rax
	addq	%rax, %rdx
	pushq	%rcx
	pushq	%r8
	call	.Lds_walk2
	popq	%r8
	popq	%rcx
	jmp	3b
31:	incq	%r8
	jmp	2b
4:	cmpq	$0, 56(%rbx)
	jne	6f
	cmpq	$0, 16(%rsp)
	je	5f
	movl	$256, %eax
	jmp	8f
5:	cmpl	$10, %r13d
	jne	7f
	movq	%rbx, %rdi
	xorl	%esi, %esi
	call	dt_start
	orl	$NL, %eax
	jmp	8f
6:	/* kind 1: is there anything left? */
	movl	$256, %eax
	cmpl	$10, %r13d
	je	62f
	xorl	%ecx, %ecx
	xorl	%edx, %edx
61:	orq	(%r15,%rcx,8), %rdx
	incq	%rcx
	cmpq	24(%rbx), %rcx
	jb	61b
	testq	%rdx, %rdx
	je	62f
	call	dt_row
62:	cmpq	$0, 16(%rsp)
	je	8f
	orl	$HIT, %eax
	jmp	8f
7:	call	dt_row
8:	movq	88(%rbx), %rcx
	cmpq	8(%rsp), %rcx
	jne	9f				/* emptied meanwhile: the row is not there any more */
	movq	(%rbx), %rcx
	movq	(%rsp), %rdx
	movl	%eax, (%rcx,%rdx,4)
9:	addq	$40, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* step rdx and all it leads to before the byte r13; the steps after that byte go to the set r15. Frame of dt_step */
.Lds_walk2:
	leaq	24(%rsp), %rsi			/* the frame, two pushes and the return below it */
	jmp	.Lds_go
.Lds_walk:
	leaq	8(%rsp), %rsi
.Lds_go:
	movq	64(%rbx), %rdi			/* rdi = top of the stack */
	movq	%rdx, (%rdi)
	addq	$8, %rdi
1:	cmpq	64(%rbx), %rdi
	jbe	9f
	subq	$8, %rdi
	movq	(%rdi), %rdx
	btsq	%rdx, (%r14)
	jc	1b
	leaq	(%rdx,%rdx,2), %rax
	leaq	(%rbp,%rax,8), %r10
	movq	(%r10), %rax
	cmpq	$2, %rax
	ja	4f
	je	3f
	testq	%rax, %rax
	jne	2f
	movq	$1, 16(%rsi)
	jmp	1b
2:	cmpq	%r13, 8(%r10)
	jne	1b
	jmp	31f
3:	cmpl	$10, %r13d			/* no set has the end of a line, whatever it says */
	je	1b
	movq	8(%r10), %rax
	btq	%r13, (%rax)
	jnc	1b
31:	incq	%rdx
	btsq	%rdx, (%r15)
	jmp	1b
4:	cmpq	$4, %rax
	ja	6f
	jb	5f
	movq	16(%r10), %rcx
	movq	%rcx, (%rdi)
	addq	$8, %rdi
5:	movq	8(%r10), %rcx
	movq	%rcx, (%rdi)
	addq	$8, %rdi
	jmp	1b
6:	cmpq	$6, %rax
	ja	8f
	je	7f
	testq	$2, 24(%rsi)			/* the line starts here */
	je	1b
	jmp	82f
7:	cmpl	$10, %r13d			/* it ends here */
	jne	1b
	jmp	82f
8:	movq	24(%rsi), %rcx
	cmpq	$9, %rax			/* 9 no letter before  10 no letter after */
	je	83f
	jb	84f
	movq	32(%rsi), %rcx
83:	testl	$1, %ecx
	jne	1b
	jmp	82f
84:	xorq	32(%rsi), %rcx
	andl	$1, %ecx			/* one of them is in a word and the other is not */
	cmpq	$7, %rax
	je	81f
	xorl	$1, %ecx
81:	testl	%ecx, %ecx
	je	1b
82:	incq	%rdx
	movq	%rdx, (%rdi)
	addq	$8, %rdi
	jmp	1b
9:	ret

/* rdi table of kind 0, rsi bytes from the start of a line, rdx where they end, after the end of a line
 * > rax the byte after a match, 0 without one */
	.type	dt_run, @function
dt_run:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	xorl	%esi, %esi
	call	dt_start
	movq	(%rbx), %r14
	movl	$ROWS*256-512, %edi
	.balign	16
1:	movzbl	(%r12), %ecx
	addl	%eax, %ecx
	movl	(%r14,%rcx,4), %eax
	incq	%r12
	leal	-512(%rax), %edx
	cmpl	%edi, %edx
	jae	2f
	movzbl	(%r12), %ecx
	addl	%eax, %ecx
	movl	(%r14,%rcx,4), %eax
	incq	%r12
	leal	-512(%rax), %edx
	cmpl	%edi, %edx
	jb	1b
2:	testl	%eax, %eax
	jne	3f
	movl	%ecx, %esi
	andl	$~255, %esi
	movzbl	%cl, %edx
	movq	%rbx, %rdi
	call	dt_step
	movl	$ROWS*256-512, %edi
	leal	-512(%rax), %edx
	cmpl	%edi, %edx
	jb	1b
3:	testl	%eax, %eax
	js	4f
	leaq	-1(%r12), %rax
	jmp	9f
4:	andl	$~NL, %eax
	cmpq	%r13, %r12
	jb	1b
	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi table of kind 1, rsi where, edx which row to start from (as dt_start) > rax where the longest match that starts there
 * ends, 0 without one; rdx how many bytes were seen */
	.type	dt_long, @function
dt_long:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rsi, %r15
	xorl	%r13d, %r13d
	movl	%edx, %esi
	call	dt_start
1:	movq	(%rbx), %r14
2:	movzbl	(%r12), %ecx
	movl	%eax, %esi
	addl	%eax, %ecx
	movl	(%r14,%rcx,4), %eax
	testl	%eax, %eax
	jne	3f
	movzbl	(%r12), %edx
	movq	%rbx, %rdi
	call	dt_step
3:	testl	$HIT, %eax
	je	4f
	movq	%r12, %r13
	andl	$~HIT, %eax
4:	incq	%r12
	cmpl	$256, %eax
	jne	2b
	movq	%r13, %rax
	movq	%r12, %rdx
	subq	%r15, %rdx
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ---- a text as it is -------------------------------------------------------------------------------------- */

/* rbx job, rdi from, rsi end > rax where the text of the job is, 0 when it is not. Each letter may be one of two.
 * The first and the last letter are looked for together, 16 places at a time */
	.type	lit_find, @function
lit_find:
	movq	32(%rbx), %rdx
	subq	%rdx, %rsi			/* the last place where it can be */
	cmpq	%rsi, %rdi
	ja	8f
	movq	16(%rbx), %r8
	movq	24(%rbx), %r9
	movq	104(%rbx), %rax
	movdqu	208(%rax), %xmm4
	movdqu	224(%rax), %xmm5
	movdqu	240(%rax), %xmm6
	movdqu	256(%rax), %xmm7
	.balign	16
1:	movdqu	(%rdi), %xmm0
	movdqa	%xmm0, %xmm1
	pcmpeqb	%xmm4, %xmm0
	pcmpeqb	%xmm5, %xmm1
	por	%xmm1, %xmm0
	movdqu	-1(%rdi,%rdx), %xmm2
	movdqa	%xmm2, %xmm3
	pcmpeqb	%xmm6, %xmm2
	pcmpeqb	%xmm7, %xmm3
	por	%xmm3, %xmm2
	pand	%xmm2, %xmm0
	pmovmskb %xmm0, %ecx
	testl	%ecx, %ecx
	jne	3f
2:	addq	$16, %rdi
	cmpq	%rsi, %rdi
	jbe	1b
8:	xorl	%eax, %eax
	ret
3:	bsfl	%ecx, %eax
	addq	%rdi, %rax
	cmpq	%rsi, %rax
	ja	8b
	movl	$1, %r10d
4:	cmpq	%rdx, %r10
	jae	9f
	movb	(%rax,%r10), %r11b
	cmpb	(%r8,%r10), %r11b
	je	5f
	cmpb	(%r9,%r10), %r11b
	jne	6f
5:	incq	%r10
	jmp	4b
6:	leal	-1(%rcx), %eax
	andl	%eax, %ecx
	jne	3b
	jmp	2b
9:	ret

/* rbx job, rax a place of its text, r12 where all starts > ZF clear when it stands between signs. Keeps rax */
	.type	lit_alone, @function
lit_alone:
	movq	%rax, %rdx
	movq	32(%rbx), %r8
	movzbl	(%rdx,%r8), %eax
	call	is_word
	movl	%eax, %r8d
	xorl	%eax, %eax
	cmpq	%r12, %rdx
	jbe	1f
	movzbl	-1(%rdx), %eax
	call	is_word
1:	orl	%r8d, %eax
	xorl	$1, %eax
	testl	%eax, %eax
	movq	%rdx, %rax
	ret

/* ---- line by line ------------------------------------------------------------------------------------------- */

/* the first line like the pattern from r12 on, before r13: rax its start, 0 when there is none; rdx after its end */
	.type	gr_find, @function
gr_find:
	pushq	%rbp
	pushq	%r14
	pushq	%r15
	movq	%r12, %rdi
	cmpq	$0, 32(%rbx)
	je	5f
1:	movq	%r13, %rsi
	call	lit_find
	testq	%rax, %rax
	je	9f
	movq	%rax, %rbp
	cmpq	$0, 40(%rbx)
	je	3f
	testb	$8, (%rbx)
	je	2f
	call	lit_alone
	jne	2f
	leaq	1(%rbp), %rdi
	jmp	1b
2:	call	.Lgf_line
	jmp	9f
3:	/* the text is there: is the rest of the pattern too? */
	call	.Lgf_line
	movq	%rax, %r14
	movq	%rdx, %r15
	movq	88(%rbx), %rdi
	movq	%rax, %rsi
	call	dt_run
	testq	%rax, %rax
	movq	%r14, %rax
	movq	%r15, %rdx
	jne	9f
	movq	%r15, %rdi
	cmpq	%r13, %rdi
	jb	1b
	xorl	%eax, %eax
	jmp	9f
5:	movq	88(%rbx), %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	dt_run
	testq	%rax, %rax
	je	9f
	movq	%rax, %rbp
	call	.Lgf_line
9:	popq	%r15
	popq	%r14
	popq	%rbp
	ret
.Lgf_line:				/* rbp a byte of a line > rax its start, rdx after its end */
	movq	%rbp, %rcx
	movdqa	g_nl(%rip), %xmm1
	movq	%rbp, %rdx
1:	subq	$16, %rcx
	cmpq	%r12, %rcx
	jb	3f
	movdqu	(%rcx), %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	testl	%eax, %eax
	je	1b
	bsrl	%eax, %eax
	leaq	1(%rcx,%rax), %r8
	jmp	5f
3:	leaq	16(%rcx), %r8
4:	cmpq	%r12, %r8
	jbe	5f
	cmpb	$10, -1(%r8)
	je	5f
	decq	%r8
	jmp	4b
5:	movq	%rbp, %rdi
	call	eol
	movq	%rax, %rdx
	movq	%r8, %rax
	ret

/* What a search keeps, at 104 of the job: 0 reader (56)  64 the lines are not to be printed  72 all that were asked for are there
 * 80 88 the line found  96 lines before the next  104 where they were counted to  112 the sign after names and numbers  120 steps left
 * 128 job of mem_match (64)  200 where to go on  208 224 240 256 the first and the last letter of the text (16 of each)
 * rbx job  rbp this  r12 where we are  r13 end  r14 how many  r15 lines still to print after the last one */
	.globl	gr_run
	.type	gr_run, @function
gr_run:					/* rdi job, esi fd > rax */
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
	movq	$0, gr_end(%rip)		/* gr_seen stays: -- also comes between files */
	movq	104(%rbx), %rbp
	testq	%rbp, %rbp
	jne	1f
	movl	$1, %edi
	movl	$320, %esi
	call	calloc@PLT
	movq	%rax, %rbp
	movq	%rax, 104(%rbx)
	movq	32(%rbx), %rdx
	testq	%rdx, %rdx
	je	11f
	/* the first and the last letter of the text, sixteen times each */
	movq	16(%rbx), %r8
	movq	24(%rbx), %r9
	.macro	EACH from, x
	movzbl	\from, %eax
	movd	%eax, \x
	punpcklbw \x, \x
	punpcklwd \x, \x
	pshufd	$0, \x, \x
	.endm
	EACH	(%r8), %xmm0
	EACH	(%r9), %xmm1
	EACH	"-1(%r8,%rdx)", %xmm2
	EACH	"-1(%r9,%rdx)", %xmm3
	movdqu	%xmm0, 208(%rbp)
	movdqu	%xmm1, 224(%rbp)
	movdqu	%xmm2, 240(%rbp)
	movdqu	%xmm3, 256(%rbp)
11:
	cmpq	$0, 40(%rbx)
	jne	1f
	movq	48(%rbx), %rdi
	movq	56(%rbx), %rsi
	xorl	%edx, %edx
	call	dt_new
	movq	%rax, 88(%rbx)
	testb	$16, (%rbx)
	je	1f
	movq	48(%rbx), %rdi
	movq	56(%rbx), %rsi
	movl	$1, %edx
	call	dt_new
	movq	%rax, 96(%rbx)
1:	movq	%rbp, %rdi
	movl	%r12d, %esi
	call	rd_open
	movq	$0, 72(%rbp)
	movq	$0, 96(%rbp)
	movq	$0, 104(%rbp)
	movq	$0, 112(%rbx)
	movl	(%rbx), %eax
	andl	$2, %eax
	movq	%rax, 64(%rbp)
.Lgr_piece:
	testb	$4, (%rbx)
	je	1f
	movq	104(%rbp), %rdi
	testq	%rdi, %rdi
	je	1f
	movq	%r13, %rsi
	subq	%rdi, %rsi
	movl	$10, %edx
	call	n_bytes
	addq	%rax, 96(%rbp)
1:	movq	%rbp, %rdi
	call	rd_lines
	testq	%rax, %rax
	jl	.Lgr_bad
	je	.Lgr_done
	/* gr_end was in the piece before: it touches this one only when it was its end */
	cmpq	%r13, gr_end(%rip)
	jne	1f
	movq	%rax, gr_end(%rip)
	jmp	2f
1:	movq	$0, gr_end(%rip)
2:	movq	%rax, %r12
	movq	%rax, 104(%rbp)
	movq	%rdx, %r13
	cmpq	$0, 112(%rbx)
	jne	.Lgr_next
	movq	%r12, %rdi
	xorl	%esi, %esi
	subq	%r12, %rdx
	call	memchr@PLT
	testq	%rax, %rax
	je	.Lgr_next
	movq	$1, 112(%rbx)
	movq	$1, 64(%rbp)
.Lgr_next:
	cmpq	%r13, %r12
	jae	.Lgr_piece
	cmpq	$0, 72(%rbp)
	je	1f
	movq	%r13, %rsi			/* only what comes after the last one */
	call	.Lgr_after
	movq	%r13, %r12
	testl	%eax, %eax
	je	.Lgr_piece
	jmp	.Lgr_done
1:
	call	gr_find
	movq	%rdx, 88(%rbp)
	testq	%rax, %rax
	jne	1f
	movq	%r13, %rax
	movq	$0, 88(%rbp)
1:	movq	%rax, 80(%rbp)
	cmpq	%r12, %rax
	je	4f
	movq	%rax, %rsi
	testb	$1, (%rbx)
	jne	2f
	call	.Lgr_after
	jmp	3f
2:	call	.Lgr_take
3:	testl	%eax, %eax
	jne	7f
4:	movq	80(%rbp), %r12
	movq	88(%rbp), %rsi
	testq	%rsi, %rsi
	je	.Lgr_piece
	testb	$1, (%rbx)
	jne	5f
	call	.Lgr_take
	jmp	6f
5:	call	.Lgr_after
6:	testl	%eax, %eax
	jne	7f
	movq	88(%rbp), %r12
	jmp	.Lgr_next
7:	cmpl	$2, %eax
	jne	.Lgr_done
	movq	200(%rbp), %r12
	jmp	.Lgr_next
.Lgr_bad:
	movq	$-1, %r14
.Lgr_done:
	movq	%r14, %rax
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* lines from r12 to rsi, that were chosen > eax 1 when it is time to stop, 2 to go on at 200 of ours */
.Lgr_take:
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rsi, %r13
	call	gr_sep				/* #811: -- between groups that -A does not join */
	cmpq	$0, 112(%rbx)
	je	1f
	testb	$2, (%rbx)
	jne	1f
	movl	$1, %r14d			/* not a text: one is enough to say so */
	jmp	9f
1:	testb	$32, (%rbx)
	jne	2f
	cmpq	$0, 64(%rbx)
	jne	5f
	testb	$16, (%rbx)
	je	2f
	cmpq	$0, 64(%rbp)
	je	5f
2:	/* all of them together. One, when they are not the others */
	testb	$1, (%rbx)
	movl	$1, %eax
	je	3f
	movq	%r12, %rdi
	movq	%r13, %rsi
	subq	%r12, %rsi
	movl	$10, %edx
	call	n_bytes
3:	addq	%rax, %r14
	movq	72(%rbx), %r15
	testb	$32, (%rbx)
	movl	$1, %eax
	jne	9f
	cmpq	$0, 64(%rbp)
	jne	4f
	movb	$':', 112(%rbp)
	call	.Lgr_print
4:	xorl	%eax, %eax
	jmp	9f
5:	/* one by one */
	cmpq	%r13, %r12
	jae	4b
	incq	%r14
	movq	72(%rbx), %r15
	movq	%r12, %rdi
	call	eol
	movq	%r13, (%rsp)
	movq	%rax, %r13
	cmpq	$0, 64(%rbp)
	jne	7f
	movb	$':', 112(%rbp)
	testb	$16, (%rbx)
	jne	6f
	call	.Lgr_print
	jmp	7f
6:	call	.Lgr_parts
7:	movq	%r13, %r12
	movq	(%rsp), %r13
	movq	64(%rbx), %rcx
	testq	%rcx, %rcx
	je	5b
	cmpq	%rcx, %r14
	jb	5b
	movq	$1, 72(%rbp)
	movq	%r12, 200(%rbp)
	movl	$1, %eax
	testq	%r15, %r15
	je	9f
	movl	$2, %eax
9:	addq	$8, %rsp
	popq	%r13
	popq	%r12
	ret

/* the lines from r12 to rsi were not chosen: those that come after one that was, if asked > eax 1 to stop */
.Lgr_after:
	testq	%r15, %r15
	je	8f
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rsi, %r13
	movq	%r12, %rdi
2:	call	eol
	movq	%rax, %rdi
	decq	%r15
	je	3f
	cmpq	%r13, %rdi
	jb	2b
3:	movq	%rdi, %r13
	movq	%r13, gr_end(%rip)
	movb	$'-', 112(%rbp)
	cmpq	$0, 64(%rbp)
	jne	4f
	testb	$16, (%rbx)
	jne	4f
	call	.Lgr_print
4:	addq	$8, %rsp
	popq	%r13
	popq	%r12
8:	xorl	%eax, %eax
	testq	%r15, %r15
	jne	9f
	movl	72(%rbp), %eax
9:	ret

/* prints the lines from r12 to r13, with the name and the number. r12 is lost */
.Lgr_print:
	subq	$8, %rsp
	testb	$4, (%rbx)
	jne	2f
	cmpq	$0, 8(%rbx)
	jne	2f
	movq	%r12, %rdi
	movq	%r13, %rsi
	subq	%r12, %rsi
	call	ob_put
	jmp	9f
2:	cmpq	%r13, %r12
	jae	9f
	call	.Lgr_head
	movq	%r12, %rdi
	call	eol
	movq	%rax, %rsi
	subq	%rdi, %rsi
	movq	%rax, %r12
	call	ob_put
	jmp	2b
9:	addq	$8, %rsp
	ret

/* the name and the number of the line at r12, with the sign after each */
.Lgr_head:
	subq	$8, %rsp
	movq	8(%rbx), %rdi
	testq	%rdi, %rdi
	je	1f
	call	strlen@PLT
	movq	8(%rbx), %rdi
	movq	%rax, %rsi
	call	ob_put_any
	leaq	112(%rbp), %rdi
	movl	$1, %esi
	call	ob_put
1:	testb	$4, (%rbx)
	je	2f
	movq	104(%rbp), %rdi
	movq	%r12, %rsi
	subq	%rdi, %rsi
	movq	%r12, 104(%rbp)
	movl	$10, %edx
	call	n_bytes
	addq	96(%rbp), %rax
	movq	%rax, 96(%rbp)
	leaq	1(%rax), %rdi
	movl	$1, %esi
	movzbl	112(%rbp), %edx
	call	ob_num
2:	addq	$8, %rsp
	ret

/* the parts of the line from r12 to r13 that are like the pattern, each in a line. r14: where to go on, r15: where one ends */
.Lgr_parts:
	pushq	%r14
	pushq	%r15
	pushq	%r12
	movq	%r12, %r14
	cmpq	$0, 40(%rbx)
	je	.Lgp_like
1:	movq	%r14, %rdi
	movq	%r13, %rsi
	call	lit_find
	testq	%rax, %rax
	je	.Lgp_ret
	testb	$8, (%rbx)
	je	2f
	call	lit_alone
	jne	2f
	leaq	1(%rax), %r14
	jmp	1b
2:	movq	%rax, %r14
	movq	32(%rbx), %r15
	addq	%rax, %r15
	call	.Lgp_one
	jmp	1b
.Lgp_like:
	movq	%r13, %rax
	subq	%r12, %rax
	shlq	$6, %rax
	addq	$4096, %rax
	movq	%rax, 120(%rbp)			/* so many looks for this line; more is a hard pattern, see .Lgp_hard */
3:	leaq	-1(%r13), %rax
	cmpq	%rax, %r14
	jae	.Lgp_ret
	movzbl	(%r14), %eax
	movl	%eax, %ecx
	andl	$0xc0, %ecx
	cmpl	$0x80, %ecx
	je	6f
	xorl	%edx, %edx
	cmpq	(%rsp), %r14
	je	4f
	movzbl	-1(%r14), %eax
	call	is_word
	leal	1(%rax), %edx
4:	movq	96(%rbx), %rdi
	movq	%r14, %rsi
	call	dt_long
	subq	%rdx, 120(%rbp)
	js	.Lgp_hard
	testq	%rax, %rax
	je	6f
	cmpq	%r14, %rax
	je	6f
	movq	%rax, %r15
	call	.Lgp_one
	jmp	3b
6:	incq	%r14
	jmp	3b
/* many places that go on to the end without a match: all of them are followed at once, slower but only once each */
.Lgp_hard:
	movq	48(%rbx), %rax
	movq	%rax, 128(%rbp)
	movq	56(%rbx), %rax
	movq	%rax, 136(%rbp)
	movq	(%rsp), %rax
	movq	%rax, 144(%rbp)
	leaq	-1(%r13), %rax
	movq	%rax, 152(%rbp)
	movq	80(%rbx), %rax
	movq	%rax, 168(%rbp)
7:	cmpq	152(%rbp), %r14
	jae	.Lgp_ret
	movq	%r14, 160(%rbp)
	leaq	128(%rbp), %rdi
	call	mt_run
	testl	%eax, %eax
	je	.Lgp_ret
	movq	176(%rbp), %rax
	movq	184(%rbp), %r15
	leaq	1(%rax), %r14
	cmpq	%rax, %r15
	je	7b
	movq	%rax, %r14
	call	.Lgp_one
	jmp	7b
.Lgp_ret:
	popq	%r12
	popq	%r15
	popq	%r14
	ret
.Lgp_one:				/* from r14 to r15; goes on there. The place of r12 is 16 further, its line start is there */
	movq	8(%rsp), %r12
	subq	$8, %rsp
	call	.Lgr_head
	movq	%r14, %rdi
	movq	%r15, %rsi
	subq	%r14, %rsi
	call	ob_put
	leaq	g_nl(%rip), %rdi
	movl	$1, %esi
	call	ob_put
	movq	%r15, %r14
	addq	$8, %rsp
	ret

	.globl	h_io_grep
h_io_grep:
	subq	$24, %rsp
	leaq	g_ii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movl	8(%rsp), %esi
	call	gr_run
	movq	%rax, (%rsp)
	call	ob_flush
	movq	(%rsp), %rdi
	addq	$24, %rsp
	jmp	sp_int

/* #811: a group that -A does not join the one before it starts with -- */
	.type	gr_sep, @function
gr_sep:
	cmpq	$0, 72(%rbx)
	je	9f
	cmpq	$0, gr_seen(%rip)
	je	8f
	cmpq	gr_end(%rip), %r12
	jbe	8f
	pushq	%rdi
	pushq	%rsi
	leaq	g_sep(%rip), %rdi
	movl	$3, %esi
	call	ob_put
	popq	%rsi
	popq	%rdi
8:	movq	$1, gr_seen(%rip)
	movq	%r13, gr_end(%rip)
9:	ret
	.size	gr_sep, .-gr_sep

	.section .rodata
	.globl	n_io_grep
n_io_grep: .string "io_grep"
g_room:	.string	"lyn: no memory is left\n"
g_sep:	.string	"--\n"
	.bss
gr_seen: .skip 8
gr_end:	.skip 8
