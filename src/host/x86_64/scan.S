/* Text in bulk: what the commands need to go through big files without stopping at each line in Lyn.
 *   io_count(fd, what, out) > I       what: 1 lines, 2 words. out: lines, words, bytes. -1 when it cannot be read
 *   io_lines(fd, n) > I               the first n lines to the standard output
 *   io_last(fd, n) > I                where the last n lines start, for a file; -1 when it is not one
 *   io_number(fd, k, w) > I           all lines with their numbers from k+1 in w columns; gives the last one
 *   io_uniq(fd, how) > I              equal lines in a row once; how 1: with how many, 7 columns
 *   io_cmp(fda, fdb, out) > I         0 equal, 1 differ, 2 one ends first; out: byte and line where, from 1
 * Everything here reads pieces of 256 KB: a file of any size takes the same memory. SSE2 only, every x86-64 has it.
 */
	.set	PIECE, 262144
	.section .note.GNU-stack,"",@progbits
	.bss
	.balign	64
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
ob_b:	.skip	PIECE + 64	
	.popsection
ob_n:	.skip	8

	.section .rodata
	.balign	16
v_nl:	.fill	16, 1, 10
v_33:	.fill	16, 1, 33
s_iii:	.string	"iii"
	.text

/* ---- output: kept until there is a lot of it ------------------------------------------------------ */

/* rdi bytes, rsi how many, straight to the standard output; ends when nobody reads */
	.globl	ob_write
	.type	ob_write, @function
ob_write:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
1:	testq	%r12, %r12
	jle	2f
	movl	$1, %edi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	call	write@PLT
	testq	%rax, %rax
	jle	3f
	addq	%rax, %rbx
	subq	%rax, %r12
	jmp	1b
2:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
3:	call	__errno_location@PLT
	cmpl	$4, (%rax)
	je	1b
	movl	$1, %edi
	call	_exit@PLT

	.globl	ob_flush
	.type	ob_flush, @function
ob_flush:
	leaq	ob_b(%rip), %rdi
	movq	ob_n(%rip), %rsi
	movq	$0, ob_n(%rip)
	jmp	ob_write

/* rdi bytes, rsi how many. Up to 15 more bytes may be read after them */
	.globl	ob_put
	.type	ob_put, @function
ob_put:
	movq	ob_n(%rip), %rax
	leaq	(%rax,%rsi), %rdx
	cmpq	$PIECE, %rdx
	ja	3f
	movq	%rdx, ob_n(%rip)
	leaq	ob_b(%rip), %rcx
	addq	%rax, %rcx
	cmpq	$256, %rsi
	ja	2f
	addq	%rcx, %rsi
1:	movdqu	(%rdi), %xmm0
	movdqu	%xmm0, (%rcx)
	addq	$16, %rdi
	addq	$16, %rcx
	cmpq	%rsi, %rcx
	jb	1b
	ret
2:	movq	%rsi, %rdx
	movq	%rdi, %rsi
	movq	%rcx, %rdi
	jmp	memcpy@PLT
3:	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	call	ob_flush
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	cmpq	$PIECE, %rsi
	ja	ob_write
	jmp	ob_put

/* the same for bytes that may end at the end of what can be read */
	.globl	ob_put_any
	.type	ob_put_any, @function
ob_put_any:
	movq	ob_n(%rip), %rax
	leaq	(%rax,%rsi), %rdx
	cmpq	$PIECE, %rdx
	ja	ob_put
	movq	%rdx, ob_n(%rip)
	leaq	ob_b(%rip), %rcx
	addq	%rax, %rcx
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	movq	%rcx, %rdi
	jmp	memcpy@PLT

/* the number rdi in at least esi columns, then the byte dl (0: none) */
	.globl	ob_num
	.type	ob_num, @function
ob_num:
	subq	$72, %rsp
	leaq	48(%rsp), %rcx
	movq	%rcx, %r8
	testb	%dl, %dl
	je	1f
	movb	%dl, (%rcx)
	incq	%r8
1:	movq	%rdi, %rax
	movl	$10, %r9d
2:	xorl	%edx, %edx
	movq	%rax, %r10
	shrq	$32, %r10
	jne	21f
	divl	%r9d
	jmp	22f
21:	divq	%r9
22:	addb	$'0', %dl
	decq	%rcx
	movb	%dl, (%rcx)
	decl	%esi
	testq	%rax, %rax
	jne	2b
3:	testl	%esi, %esi
	jle	4f
	decq	%rcx
	movb	$' ', (%rcx)
	decl	%esi
	jmp	3b
4:	movq	%rcx, %rdi
	movq	%r8, %rsi
	subq	%rcx, %rsi
	call	ob_put
	addq	$72, %rsp
	ret

/* ---- input: whole lines ------------------------------------------------------------------------------ */

/* a reader: 0 fd  8 buffer  16 room  24 where what is left starts  32 where it ends  40 the file ended  48 bytes so far */
	.globl	rd_open
	.type	rd_open, @function
rd_open:				/* rdi reader, esi fd. Keeps a buffer that is there already */
	movslq	%esi, %rsi
	movq	%rsi, (%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 32(%rdi)
	movq	$0, 40(%rdi)
	movq	$0, 48(%rdi)
	cmpq	$0, 8(%rdi)
	jne	1f
	pushq	%rdi
	movq	$PIECE, 16(%rdi)
	movl	$PIECE + 64, %edi
	call	malloc@PLT
	popq	%rdi
	movq	%rax, 8(%rdi)
1:	ret

/* rdi reader > rax where whole lines start, rdx where they end (each with its line end, one is added to the last
 * of the file). rax 0 when there are no more, -1 when it cannot be read. Valid until the next call */
	.globl	rd_lines
	.type	rd_lines, @function
rd_lines:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	/* what is left goes to the front */
	movq	8(%rbx), %rdi
	movq	24(%rbx), %rsi
	movq	32(%rbx), %r12
	subq	%rsi, %r12			/* r12 = bytes that are there, without a line end */
	je	1f
	testq	%rsi, %rsi
	je	1f
	addq	%rdi, %rsi
	movq	%r12, %rdx
	call	memmove@PLT
1:	movq	$0, 24(%rbx)
	movq	%r12, 32(%rbx)
	cmpq	$0, 40(%rbx)
	jne	.Lrd_end
2:	movq	16(%rbx), %rdx
	subq	%r12, %rdx
	cmpq	$16384, %rdx
	jae	3f
	shlq	16(%rbx)			/* a line longer than the buffer */
	movq	8(%rbx), %rdi
	movq	16(%rbx), %rsi
	addq	$64, %rsi
	call	realloc@PLT
	movq	%rax, 8(%rbx)
	jmp	2b
3:	movl	(%rbx), %edi
	movq	8(%rbx), %rsi
	addq	%r12, %rsi
	movq	%rsi, %r13
	call	read@PLT
	testq	%rax, %rax
	js	.Lrd_bad
	je	.Lrd_eof
	addq	%rax, 48(%rbx)
	addq	%rax, %r12
	movq	%r12, 32(%rbx)
	movq	%r13, %rdi
	movl	$10, %esi
	movq	%rax, %rdx
	call	memrchr@PLT
	testq	%rax, %rax
	je	2b
	leaq	1(%rax), %rdx
	movq	8(%rbx), %rax
	movq	%rdx, %rcx
	subq	%rax, %rcx
	movq	%rcx, 24(%rbx)
	jmp	.Lrd_ret
.Lrd_bad:
	call	__errno_location@PLT
	cmpl	$4, (%rax)
	je	2b
	movq	$-1, %rax
	jmp	.Lrd_ret
.Lrd_eof:
	movq	$1, 40(%rbx)
.Lrd_end:
	xorl	%eax, %eax
	testq	%r12, %r12
	je	.Lrd_ret
	movq	8(%rbx), %rax
	leaq	(%rax,%r12), %rdx
	movb	$10, (%rdx)
	incq	%rdx
	movq	$0, 32(%rbx)
.Lrd_ret:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ---- counting ------------------------------------------------------------------------------------------ */

/* rdi bytes, rsi how many > rax how many are dl */
	.globl	n_bytes
	.type	n_bytes, @function
n_bytes:
	xorl	%eax, %eax
	movzbl	%dl, %edx
	movd	%edx, %xmm5
	punpcklbw %xmm5, %xmm5
	punpcklwd %xmm5, %xmm5
	pshufd	$0, %xmm5, %xmm5
	pxor	%xmm4, %xmm4
	pxor	%xmm6, %xmm6
	pxor	%xmm8, %xmm8
	pxor	%xmm9, %xmm9
1:	movq	%rsi, %rcx
	shrq	$6, %rcx
	je	4f
	cmpq	$255, %rcx
	jbe	2f
	movl	$255, %ecx
2:	movq	%rcx, %r8
	shlq	$6, %r8
	subq	%r8, %rsi
	/* four sums of bytes, that hold for 255 turns */
	pxor	%xmm0, %xmm0
	pxor	%xmm7, %xmm7
3:	movdqu	(%rdi), %xmm1
	movdqu	16(%rdi), %xmm2
	pcmpeqb	%xmm5, %xmm1
	pcmpeqb	%xmm5, %xmm2
	psubb	%xmm1, %xmm0
	psubb	%xmm2, %xmm7
	movdqu	32(%rdi), %xmm1
	movdqu	48(%rdi), %xmm2
	pcmpeqb	%xmm5, %xmm1
	pcmpeqb	%xmm5, %xmm2
	psubb	%xmm1, %xmm8
	psubb	%xmm2, %xmm9
	addq	$64, %rdi
	decl	%ecx
	jne	3b
	psadbw	%xmm4, %xmm0
	psadbw	%xmm4, %xmm7
	paddq	%xmm0, %xmm6
	paddq	%xmm7, %xmm6
	psadbw	%xmm4, %xmm8
	psadbw	%xmm4, %xmm9
	paddq	%xmm8, %xmm6
	paddq	%xmm9, %xmm6
	pxor	%xmm8, %xmm8
	pxor	%xmm9, %xmm9
	jmp	1b
4:	movq	%xmm6, %rax
	psrldq	$8, %xmm6
	movq	%xmm6, %rcx
	addq	%rcx, %rax
5:	testq	%rsi, %rsi
	je	7f
	xorl	%ecx, %ecx
	cmpb	(%rdi), %dl
	sete	%cl
	addq	%rcx, %rax
	incq	%rdi
	decq	%rsi
	jmp	5b
7:	ret

/* rdi bytes, rsi how many, edx 1 when the byte before was a blank > rax words that start, edx the same for the next */
	.type	n_words, @function
n_words:
	xorl	%eax, %eax
	movdqa	v_33(%rip), %xmm3
1:	subq	$16, %rsi
	jb	2f
	movdqu	(%rdi), %xmm0
	movdqa	%xmm0, %xmm1
	pmaxub	%xmm3, %xmm1
	pcmpeqb	%xmm0, %xmm1			/* above a space */
	pmovmskb %xmm1, %ecx
	movl	%ecx, %r8d
	notl	%r8d
	andl	$0xffff, %r8d			/* blanks */
	leal	(%rdx,%r8,2), %r9d
	andl	%ecx, %r9d			/* a letter after a blank */
	movl	%r8d, %edx
	shrl	$15, %edx
	/* popcnt without the instruction: not every x86-64 has it */
	movl	%r9d, %ecx
	shrl	$1, %ecx
	andl	$0x5555, %ecx
	subl	%ecx, %r9d
	movl	%r9d, %ecx
	shrl	$2, %ecx
	andl	$0x3333, %ecx
	andl	$0x3333, %r9d
	addl	%ecx, %r9d
	movl	%r9d, %ecx
	shrl	$4, %ecx
	addl	%ecx, %r9d
	andl	$0x0f0f, %r9d
	movl	%r9d, %ecx
	shrl	$8, %ecx
	addl	%ecx, %r9d
	andl	$0x1f, %r9d
	addq	%r9, %rax
	addq	$16, %rdi
	jmp	1b
2:	addq	$16, %rsi
3:	je	5f
	movl	%edx, %ecx
	xorl	%edx, %edx
	cmpb	$33, (%rdi)
	setb	%dl
	movl	%edx, %r8d
	xorl	$1, %r8d
	andl	%ecx, %r8d
	addq	%r8, %rax
	incq	%rdi
	decq	%rsi
	jmp	3b
5:	ret

	.globl	h_io_count
h_io_count:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$176, %rsp
	leaq	s_iii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	16(%rsp), %rbx
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	8(%rsp), %ebp
	leaq	ob_b(%rip), %r13		/* nothing is waiting there: every kit flushes at its end */
	movl	$1, %r14d
	testl	%ebp, %ebp
	jne	1f
	/* only the bytes: a file knows them */
	movl	(%rsp), %edi
	leaq	24(%rsp), %rsi
	call	fstat@PLT
	testl	%eax, %eax
	jne	1f
	movl	48(%rsp), %eax			/* st_mode */
	andl	$0170000, %eax
	cmpl	$0100000, %eax
	jne	1f
	movl	(%rsp), %edi
	xorl	%esi, %esi
	movl	$1, %edx
	call	lseek@PLT
	movq	72(%rsp), %rcx			/* st_size; 0 is said by files that do not know (/proc) */
	testq	%rcx, %rcx
	jle	1f
	subq	%rax, %rcx
	jl	1f
	movq	%rcx, 16(%rbx)
	xorl	%edi, %edi
	jmp	9f
1:	movl	(%rsp), %edi
	movq	%r13, %rsi
	movl	$PIECE, %edx
	call	read@PLT
	movq	%rax, %r12
	xorl	%edi, %edi
	testq	%rax, %rax
	je	9f
	jns	2f
	call	__errno_location@PLT
	cmpl	$4, (%rax)
	je	1b
	movq	$-1, %rdi
	jmp	9f
2:	addq	%r12, 16(%rbx)
	testl	$1, %ebp
	je	3f
	movq	%r13, %rdi
	movq	%r12, %rsi
	movl	$10, %edx
	call	n_bytes
	addq	%rax, (%rbx)
3:	testl	$2, %ebp
	je	1b
	movq	%r13, %rdi
	movq	%r12, %rsi
	movl	%r14d, %edx
	call	n_words
	addq	%rax, 8(%rbx)
	movl	%edx, %r14d
	jmp	1b
9:	addq	$176, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	jmp	sp_int

/* io_copy(from, to) > I     all that is left of one file to another: how many bytes, -1 when it cannot be read; ends when it
 * cannot be written. Between files the system does it without passing them through here */
	.globl	h_io_copy
h_io_copy:
	pushq	%rbx
	pushq	%r12
	subq	$24, %rsp
	leaq	s_iii+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	xorl	%ebx, %ebx
1:	movl	(%rsp), %edi
	xorl	%esi, %esi
	movl	8(%rsp), %edx
	xorl	%ecx, %ecx
	movl	$0x40000000, %r8d
	xorl	%r9d, %r9d
	call	copy_file_range@PLT
	testq	%rax, %rax
	jle	2f
	addq	%rax, %rbx
	jmp	1b
2:	jne	3f				/* 0 is the end, but /proc says 0 at the start too */
	testq	%rbx, %rbx
	jne	8f
3:	movl	(%rsp), %edi
	leaq	ob_b(%rip), %rsi
	movl	$PIECE, %edx
	call	read@PLT
	testq	%rax, %rax
	je	8f
	js	7f
	addq	%rax, %rbx
	movq	%rax, %r12
	leaq	ob_b(%rip), %rcx
	movq	%rcx, 16(%rsp)
4:	movl	8(%rsp), %edi
	movq	16(%rsp), %rsi
	movq	%r12, %rdx
	call	write@PLT
	testq	%rax, %rax
	jle	5f
	addq	%rax, 16(%rsp)
	subq	%rax, %r12
	jne	4b
	jmp	3b
5:	call	__errno_location@PLT
	cmpl	$4, (%rax)
	je	4b
	movl	$1, %edi
	call	_exit@PLT
7:	call	__errno_location@PLT
	cmpl	$4, (%rax)
	je	3b
	movq	$-1, %rbx
8:	movq	%rbx, %rdi
	addq	$24, %rsp
	popq	%r12
	popq	%rbx
	jmp	sp_int

/* ---- pieces of a file ------------------------------------------------------------------------------------ */

/* rdi bytes, rsi where they end, rdx n > rax after the line end number n, or 0; rdx how many are missing then */
	.type	nth_line, @function
nth_line:
	movdqa	v_nl(%rip), %xmm3
1:	leaq	16(%rdi), %rax
	cmpq	%rsi, %rax
	ja	3f
	movdqu	(%rdi), %xmm0
	pcmpeqb	%xmm3, %xmm0
	pmovmskb %xmm0, %ecx
	testl	%ecx, %ecx
	jne	2f
	movq	%rax, %rdi
	jmp	1b
2:	decq	%rdx
	je	21f
	leal	-1(%rcx), %r8d
	andl	%r8d, %ecx
	jne	2b
	movq	%rax, %rdi
	jmp	1b
21:	bsfl	%ecx, %ecx
	leaq	1(%rdi,%rcx), %rax
	ret
3:	cmpq	%rsi, %rdi
	jae	5f
	incq	%rdi
	cmpb	$10, -1(%rdi)
	jne	3b
	decq	%rdx
	jne	3b
	movq	%rdi, %rax
	ret
5:	xorl	%eax, %eax
	ret

	.globl	h_io_lines
h_io_lines:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$32, %rsp
	leaq	s_iii+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	8(%rsp), %rbx
	leaq	ob_b(%rip), %r12
	/* a few lines are in the first bytes: a small piece first */
	movl	$8192, %r13d
1:	testq	%rbx, %rbx
	jle	8f
	movl	(%rsp), %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	read@PLT
	testq	%rax, %rax
	js	9f
	je	8f
	movl	$PIECE, %r13d
	movq	%rax, 16(%rsp)
	movq	%r12, %rdi
	leaq	(%r12,%rax), %rsi
	movq	%rbx, %rdx
	call	nth_line
	movq	%rdx, %rbx
	movq	16(%rsp), %rsi
	testq	%rax, %rax
	je	2f
	movq	%rax, %rsi
	subq	%r12, %rsi
	xorl	%ebx, %ebx
2:	movq	%r12, %rdi
	call	ob_write
	jmp	1b
8:	xorl	%edi, %edi
	jmp	10f
9:	movq	$-1, %rdi
10:	addq	$32, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	jmp	sp_int

	.globl	h_io_last
h_io_last:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%rbp
	subq	$16, %rsp
	leaq	s_iii+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	leaq	ob_b(%rip), %r12
	movl	(%rsp), %edi
	xorl	%esi, %esi
	movl	$2, %edx
	call	lseek@PLT
	movq	%rax, %rbx			/* rbx = where the piece starts */
	testq	%rax, %rax
	js	8f
	je	7f
	movq	8(%rsp), %rbp			/* rbp = line ends still to see */
	testq	%rbp, %rbp
	jle	7f
	movq	%rax, %r14
	/* the last byte: when it ends the last line it does not count */
	movl	$1, %r13d
1:	movq	%rbx, %rax
	xorl	%edx, %edx
	movl	$65536, %ecx
	movl	$65536, %r8d
	cmpq	%r8, %rax
	cmovb	%rax, %r8			/* r8 = size of this piece */
	subq	%r8, %rbx
	movl	(%rsp), %edi
	movq	%r12, %rsi
	movq	%r8, %rdx
	movq	%rbx, %rcx
	pushq	%r8
	subq	$8, %rsp
	call	pread@PLT
	addq	$8, %rsp
	popq	%r8
	cmpq	%r8, %rax
	jne	8f
	leaq	(%r12,%rax), %rdx		/* one after */
	testl	%r13d, %r13d
	je	2f
	xorl	%r13d, %r13d
	decq	%rdx
2:	/* back from rdx */
	movq	%r12, %rdi
	subq	%r12, %rdx
	jle	4f
	movl	$10, %esi
	call	memrchr@PLT
	testq	%rax, %rax
	je	4f
	movq	%rax, %rdx
	decq	%rbp
	jne	2b
	subq	%r12, %rax
	leaq	1(%rbx,%rax), %rbx
	jmp	7f
4:	testq	%rbx, %rbx
	jne	1b
7:	movq	%rbx, %rdi
	jmp	9f
8:	movq	$-1, %rdi
9:	addq	$16, %rsp
	popq	%rbp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	jmp	sp_int

/* one after the line end at or after rdi: there is one always. Gives it in rax; only rcx, xmm0 and xmm1 are lost */
	.globl	eol
	.type	eol, @function
eol:
	movdqa	v_nl(%rip), %xmm1
	movq	%rdi, %rax
1:	movdqu	(%rax), %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %ecx
	addq	$16, %rax
	testl	%ecx, %ecx
	je	1b
	bsfl	%ecx, %ecx
	leaq	-15(%rax,%rcx), %rax
	ret

	.globl	h_io_number
h_io_number:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%rbp
	subq	$136, %rsp
	leaq	s_iii(%rip), %rdi
	leaq	64(%rsp), %rsi
	call	rs_args
	movq	72(%rsp), %rbx
	/* the number as text at 96: it grows by one there, that is faster than dividing. rbp = its first digit */
	leaq	96(%rsp), %rdi
	movdqa	.Lblank(%rip), %xmm0
	movdqu	%xmm0, 96(%rsp)
	movdqu	%xmm0, 112(%rsp)
	leaq	127(%rsp), %rcx
	movq	%rbx, %rax
	movl	$10, %r9d
1:	xorl	%edx, %edx
	divq	%r9
	addb	$'0', %dl
	decq	%rcx
	movb	%dl, (%rcx)
	testq	%rax, %rax
	jne	1b
	movq	%rcx, %rbp			/* the last digit is at 126, two blanks after it: 127 and 128 */
	movb	$' ', 127(%rsp)
	movb	$' ', 128(%rsp)
	movq	$0, 8(%rsp)
	movq	%rsp, %rdi
	movl	64(%rsp), %esi
	call	rd_open
2:	movq	%rsp, %rdi
	call	rd_lines
	testq	%rax, %rax
	jle	8f
	movq	%rax, %r12
	movq	%rdx, %r13
3:	incq	%rbx
	leaq	126(%rsp), %rcx
4:	cmpq	%rbp, %rcx
	jb	5f
	incb	(%rcx)
	cmpb	$'9', (%rcx)
	jbe	6f
	movb	$'0', (%rcx)
	decq	%rcx
	jmp	4b
5:	movb	$'1', (%rcx)
	movq	%rcx, %rbp
6:	leaq	127(%rsp), %rdi
	subq	80(%rsp), %rdi
	cmpq	%rbp, %rdi
	cmova	%rbp, %rdi
	leaq	129(%rsp), %rsi
	subq	%rdi, %rsi
	call	ob_put
	movq	%r12, %rdi
	call	eol
	movq	%rax, %rsi
	subq	%rdi, %rsi
	movq	%rax, %r12
	call	ob_put
	cmpq	%r13, %r12
	jb	3b
	jmp	2b
8:	movq	8(%rsp), %rdi
	call	free@PLT
	call	ob_flush
	movq	%rbx, %rdi
	addq	$136, %rsp
	popq	%rbp
	popq	%r13
	popq	%r12
	popq	%rbx
	jmp	sp_int
	.section .rodata
	.balign	16
.Lblank: .fill	16, 1, 32
	.text

/* 0 reader  56 the line before, copied (0 when it is in the piece)  64 room of it  72 arguments  96 lines of this kind */
	.globl	h_io_uniq
h_io_uniq:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$104, %rsp
	leaq	s_iii+1(%rip), %rdi
	leaq	72(%rsp), %rsi
	call	rs_args
	movq	$0, 8(%rsp)
	movq	$0, 56(%rsp)
	movq	$0, 64(%rsp)
	movq	$0, 96(%rsp)
	movq	%rsp, %rdi
	movl	72(%rsp), %esi
	call	rd_open
	xorl	%r14d, %r14d			/* r14, r15 = the line before and its size with its end; 0: none */
	xorl	%r15d, %r15d
.Luq_more:
	testq	%r14, %r14
	je	2f
	/* the piece goes away: the line before is copied */
	cmpq	64(%rsp), %r15
	jbe	1f
	leaq	(%r15,%r15), %rsi
	movq	%rsi, 64(%rsp)
	addq	$64, %rsi
	cmpq	56(%rsp), %r14
	je	1f
	movq	56(%rsp), %rdi
	call	realloc@PLT
	movq	%rax, 56(%rsp)
1:	movq	56(%rsp), %rdi
	movq	%r14, %rsi
	movq	%r15, %rdx
	call	memmove@PLT
	movq	56(%rsp), %r14
2:	movq	%rsp, %rdi
	call	rd_lines
	testq	%rax, %rax
	jle	.Luq_end
	movq	%rax, %r12
	movq	%rdx, %r13
.Luq_l:
	movq	%r12, %rdi
	call	eol
	movq	%rax, %rbp
	subq	%r12, %rbp			/* rbp = size of this one */
	cmpq	%rbp, %r15
	jne	.Luq_new
	/* the same? 16 by 16 and then the last 16 again would read before; the ends are padded */
	xorl	%ecx, %ecx
3:	movdqu	(%r12,%rcx), %xmm0
	movdqu	(%r14,%rcx), %xmm1
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	xorl	$0xffff, %eax
	jne	4f
	addq	$16, %rcx
	cmpq	%rbp, %rcx
	jb	3b
	jmp	.Luq_same
4:	bsfl	%eax, %eax
	addq	%rcx, %rax
	cmpq	%rbp, %rax
	jb	.Luq_new
.Luq_same:
	incq	96(%rsp)
	jmp	.Luq_next
.Luq_new:
	call	.Luq_out
	movq	%r12, %r14
	movq	%rbp, %r15
	movq	$1, 96(%rsp)
.Luq_next:
	addq	%rbp, %r12
	cmpq	%r13, %r12
	jb	.Luq_l
	jmp	.Luq_more
.Luq_end:
	movq	%rax, %rbx
	call	.Luq_out
	call	ob_flush
	movq	8(%rsp), %rdi
	call	free@PLT
	movq	56(%rsp), %rdi
	call	free@PLT
	movq	%rbx, %rdi
	addq	$104, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	jmp	sp_int
.Luq_out:				/* rsp is 8 lower here */
	testq	%r14, %r14
	je	2f
	cmpq	$0, 88(%rsp)
	je	1f
	movq	104(%rsp), %rdi
	movl	$7, %esi
	movl	$' ', %edx
	subq	$8, %rsp
	call	ob_num
	addq	$8, %rsp
1:	movq	%r14, %rdi
	movq	%r15, %rsi
	jmp	ob_put
2:	ret

/* 0 arguments  24 which byte  32 which line  40 read of a  48 read of b */
	.globl	h_io_cmp
h_io_cmp:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%rbp
	subq	$64, %rsp
	leaq	s_iii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	$0, 24(%rsp)
	movq	$1, 32(%rsp)
	leaq	ob_b(%rip), %r12
	leaq	ob_b+PIECE/2(%rip), %r13
.Lcm_l:
	movl	(%rsp), %edi
	movq	%r12, %rsi
	call	.Lcm_fill
	movq	%rax, 40(%rsp)
	movl	8(%rsp), %edi
	movq	%r13, %rsi
	call	.Lcm_fill
	movq	%rax, 48(%rsp)
	movq	40(%rsp), %rbx
	cmpq	%rbx, %rax
	cmovb	%rax, %rbx			/* rbx = what both have */
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%rbx, %rdx
	call	memcmp@PLT
	testl	%eax, %eax
	jne	.Lcm_diff
	movq	%rbx, %rax
	call	.Lcm_past
	movq	40(%rsp), %rax
	cmpq	48(%rsp), %rax
	movl	$2, %edi
	jne	.Lcm_ret
	testq	%rax, %rax
	jne	.Lcm_l
	xorl	%edi, %edi
	jmp	.Lcm_ret
.Lcm_diff:
	xorl	%eax, %eax
1:	movb	(%r12,%rax), %cl
	cmpb	(%r13,%rax), %cl
	jne	2f
	incq	%rax
	jmp	1b
2:	call	.Lcm_past
	movl	$1, %edi
.Lcm_ret:
	movq	16(%rsp), %rcx
	movq	24(%rsp), %rax
	incq	%rax
	movq	%rax, (%rcx)
	movq	32(%rsp), %rax
	movq	%rax, 8(%rcx)
	addq	$64, %rsp
	popq	%rbp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	jmp	sp_int
.Lcm_past:				/* rax bytes were the same */
	addq	%rax, 32(%rsp)
	movq	%r12, %rdi
	movq	%rax, %rsi
	movl	$10, %edx
	call	n_bytes
	addq	%rax, 40(%rsp)
	ret
.Lcm_fill:				/* edi fd, rsi where > rax how many: less than a piece only at the end */
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	movl	%edi, %ebx
	movq	%rsi, %rbp
	xorl	%r14d, %r14d
1:	movl	$PIECE/2, %edx
	subq	%r14, %rdx
	je	2f
	movl	%ebx, %edi
	leaq	(%rbp,%r14), %rsi
	call	read@PLT
	testq	%rax, %rax
	jle	2f
	addq	%rax, %r14
	jmp	1b
2:	movq	%r14, %rax
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret

	.section .rodata
n_io_copy: .string "io_copy"
	.globl	n_io_copy, n_io_count, n_io_lines, n_io_last, n_io_number, n_io_uniq, n_io_cmp
n_io_count: .string "io_count"
n_io_lines: .string "io_lines"
n_io_last: .string "io_last"
n_io_number: .string "io_number"
n_io_uniq: .string "io_uniq"
n_io_cmp: .string "io_cmp"
