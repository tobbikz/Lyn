/* Files with room in between, and text made by a shape: fopen, fwrite, printf and the like.
 * A file (128 bytes): 0 number  4 how: 1 it is read, 2 it is written, 4 at the end, 8 an error, 16 goes out at each line, 32 at once,
 *   64 to memory, 128 ours (not to be freed)   8 its room  16 the next byte  24 when it is read, after the last one; when it
 *   is written, the end of the room   32 how big the room is  40 the process behind it (popen)   48 56 where a text in memory
 *   and its size are told   64 the next open file   72 what is being done: 0 nothing, 1 reading, 2 writing
 */
	.section .note.GNU-stack,"",@progbits
	.set	ROOM, 8192
	.section .data.core,"aw"
	.balign	16
	.globl	stdin, stdout, stderr
stdin:	.quad	f_in
stdout:	.quad	f_out
stderr:	.quad	f_err
f_list:	.quad	0
f_in:	.long	0, 129
	.fill	120, 1, 0
f_out:	.long	1, 146
	.fill	120, 1, 0
f_err:	.long	2, 162
	.fill	120, 1, 0
	.section .bss.core,"aw",@nobits
	.balign	16
f_eroom: .skip	1024
f_room:	.skip	1024				/* of what is written with no room of its own, for one printf */
	.pushsection .bss.core,"aw",@nobits
	.balign	64
f_oroom: .skip	ROOM				/* of the standard output and input: no memory is asked for to say hello */
f_iroom: .skip	ROOM
	.popsection
	.text
	.macro	FN name
	.globl	\name
	.type	\name, @function
	.balign	16
\name:
	.endm

	FN	out_begin
	leaq	f_out(%rip), %rax
	movq	%rax, f_list(%rip)
	leaq	f_oroom(%rip), %rcx
	movq	%rcx, 8(%rax)
	movq	$ROOM, 32(%rax)
	leaq	f_in(%rip), %rax
	leaq	f_iroom(%rip), %rcx
	movq	%rcx, 8(%rax)
	movq	$ROOM, 32(%rax)
	leaq	f_err(%rip), %rax
	leaq	f_eroom(%rip), %rcx
	movq	%rcx, 8(%rax)
	movq	$1024, 32(%rax)
	ret

/* a file for the number edi, esi how > rax */
	FN	out_new
	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	movl	$1, %edi
	movl	$128, %esi
	call	calloc
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	testq	%rax, %rax
	je	1f
	movl	%edi, (%rax)
	movl	%esi, 4(%rax)
	movq	f_list(%rip), %rcx
	movq	%rcx, 64(%rax)
	movq	%rax, f_list(%rip)
1:	ret

	FN	fopen
	movzbl	(%rsi), %eax
	xorl	%edx, %edx			/* flags of open */
	movl	$1, %r8d
	cmpl	$'r', %eax
	je	1f
	movl	$2, %r8d
	movl	$01101, %edx			/* O_WRONLY O_CREAT O_TRUNC */
	cmpl	$'w', %eax
	je	1f
	movl	$02101, %edx			/* O_APPEND */
	cmpl	$'a', %eax
	je	1f
	movl	$22, errno(%rip)
	xorl	%eax, %eax
	ret
1:	incq	%rsi
	movzbl	(%rsi), %eax
	testl	%eax, %eax
	je	3f
	cmpl	$'+', %eax
	jne	2f
	andl	$~3, %edx
	orl	$2, %edx
	movl	$3, %r8d
2:	cmpl	$'e', %eax
	jne	1b
	orl	$0x80000, %edx
	jmp	1b
3:	pushq	%r8
	movl	%edx, %esi
	movl	$0666, %edx
	call	open
	popq	%rsi
	testl	%eax, %eax
	js	4f
	movl	%eax, %edi
	jmp	out_new
4:	xorl	%eax, %eax
	ret
	FN	fdopen
	movzbl	(%rsi), %eax
	movl	$1, %esi
	cmpl	$'r', %eax
	je	out_new
	movl	$2, %esi
	jmp	out_new
	FN	fileno
	movl	(%rdi), %eax
	ret

/* room for the file rdi. Keeps rdi rsi rdx */
	.type	f_need, @function
f_need:
	cmpq	$0, 8(%rdi)
	jne	1f
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	cmpq	$0, 32(%rdi)
	jne	2f
	movq	$ROOM, 32(%rdi)
2:	movq	32(%rdi), %rdi
	call	malloc
	popq	%rdx
	popq	%rsi
	popq	%rdi
	movq	%rax, 8(%rdi)
1:	ret

/* rdi a file, from now on it is written: what was read too far goes back. Keeps rdi rsi rdx */
	.type	f_write, @function
f_write:
	cmpl	$2, 72(%rdi)
	je	2f
	cmpl	$1, 72(%rdi)
	jne	1f
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	movq	16(%rdi), %rsi
	subq	24(%rdi), %rsi
	je	11f
	movl	(%rdi), %edi
	movl	$1, %edx
	call	lseek
11:	popq	%rdx
	popq	%rsi
	popq	%rdi
1:	call	f_need
	movl	$2, 72(%rdi)
	movq	8(%rdi), %rax
	movq	%rax, 16(%rdi)
	addq	32(%rdi), %rax
	movq	%rax, 24(%rdi)
2:	ret

/* edi number, rsi rdx: all of it > eax 0, -1 */
	.type	f_all, @function
f_all:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movq	%rsi, %r12
	movq	%rdx, %r13
1:	testq	%r13, %r13
	je	3f
	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	write
	testq	%rax, %rax
	js	2f
	addq	%rax, %r12
	subq	%rax, %r13
	jmp	1b
2:	cmpl	$4, errno(%rip)
	je	1b
	movl	$-1, %eax
	jmp	4f
3:	xorl	%eax, %eax
4:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

	FN	fflush
	testq	%rdi, %rdi
	jne	1f
	pushq	%rbx				/* all of them */
	movq	f_list(%rip), %rbx
11:	testq	%rbx, %rbx
	je	12f
	movq	%rbx, %rdi
	cmpl	$2, 72(%rdi)
	jne	13f
	call	fflush
13:	movq	64(%rbx), %rbx
	jmp	11b
12:	popq	%rbx
	xorl	%eax, %eax
	ret
1:	xorl	%eax, %eax
	cmpl	$2, 72(%rdi)
	jne	3f
	testl	$64, 4(%rdi)
	jne	4f
	movq	8(%rdi), %rsi
	movq	16(%rdi), %rdx
	subq	%rsi, %rdx
	je	3f
	movq	%rsi, 16(%rdi)
	pushq	%rdi
	movl	(%rdi), %edi
	call	f_all
	popq	%rdi
	testl	%eax, %eax
	je	3f
	orl	$8, 4(%rdi)
3:	ret
4:	movq	8(%rdi), %rsi			/* in memory: where it is, how much, a 0 after it */
	movq	16(%rdi), %rdx
	movb	$0, (%rdx)
	subq	%rsi, %rdx
	movq	48(%rdi), %rcx
	movq	%rsi, (%rcx)
	movq	56(%rdi), %rcx
	movq	%rdx, (%rcx)
	ret

/* rsi rdx to the file rdi > rax 0, or -1 */
	.type	f_put, @function
f_put:
	call	f_write
	movq	24(%rdi), %rax
	subq	16(%rdi), %rax			/* what fits */
	cmpq	%rdx, %rax
	jb	3f
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	movq	16(%rdi), %rax
	addq	%rdx, 16(%rdi)
	movq	%rax, %rdi
	call	memcpy
	popq	%rdx
	popq	%rsi
	popq	%rdi
	testl	$48, 4(%rdi)
	je	2f
	testl	$32, 4(%rdi)
	jne	fflush
	testq	%rdx, %rdx
	je	2f
	cmpb	$10, -1(%rsi,%rdx)		/* a line that ended? it is often the last byte */
	je	fflush
	pushq	%rdi
	movq	%rsi, %rdi
	movl	$10, %esi
	call	memchr
	popq	%rdi
	testq	%rax, %rax
	jne	fflush
2:	xorl	%eax, %eax
	ret
3:	testl	$64, 4(%rdi)
	jne	5f
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	call	fflush
	popq	%rdx
	popq	%rsi
	popq	%rdi
	cmpq	32(%rdi), %rdx
	jb	f_put
	pushq	%rdi
	movl	(%rdi), %edi
	call	f_all
	popq	%rdi
	testl	%eax, %eax
	je	4f
	orl	$8, 4(%rdi)
4:	ret
5:	pushq	%rdi				/* in memory: more room, with one byte for the 0 */
	pushq	%rsi
	pushq	%rdx
	movq	32(%rdi), %rsi
	addq	%rsi, %rsi
	addq	%rdx, %rsi
	movq	%rsi, 32(%rdi)
	movq	16(%rdi), %rax
	subq	8(%rdi), %rax
	pushq	%rax
	movq	8(%rdi), %rdi
	incq	%rsi
	call	realloc
	popq	%rcx
	popq	%rdx
	popq	%rsi
	popq	%rdi
	movq	%rax, 8(%rdi)
	addq	%rax, %rcx
	movq	%rcx, 16(%rdi)
	addq	32(%rdi), %rax
	movq	%rax, 24(%rdi)
	jmp	f_put

	FN	fwrite				/* what, size, how many, file */
	movq	%rdi, %r8
	imulq	%rdx, %rsi
	pushq	%rdx
	movq	%rcx, %rdi
	movq	%rsi, %rdx
	movq	%r8, %rsi
	call	f_put
	popq	%rcx
	testl	%eax, %eax
	movl	$0, %eax
	cmoveq	%rcx, %rax
	ret
	FN	fputs
	pushq	%rdi
	pushq	%rsi
	call	strlen
	movq	%rax, %rdx
	popq	%rdi
	popq	%rsi
	jmp	f_put
	FN	puts
	movq	stdout(%rip), %rsi
	pushq	%rdi
	pushq	%rsi
	call	strlen
	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	/* text and end of line go together: it is one write when each line goes out */
	movq	24(%rdi), %rcx
	subq	16(%rdi), %rcx
	leaq	1(%rax), %rdx
	cmpl	$2, 72(%rdi)
	jne	1f
	cmpq	%rdx, %rcx
	jb	1f
	movq	16(%rdi), %rcx
	movb	$10, (%rcx,%rax)
	addq	%rdx, 16(%rdi)
	movq	%rcx, %rdi
	movq	%rax, %rdx
	call	memcpy
	popq	%rdi
	popq	%rsi
	xorl	%eax, %eax
	testl	$48, 4(%rdi)
	jne	fflush
	ret
1:	movq	%rax, %rdx
	movl	4(%rdi), %ecx
	pushq	%rcx
	andl	$~48, 4(%rdi)
	call	f_put
	popq	%rcx
	popq	%rsi
	movl	%ecx, 4(%rsi)
	addq	$8, %rsp
	movl	$10, %edi
	jmp	fputc
	FN	putchar
	movq	stdout(%rip), %rsi
	FN	putc
	FN	fputc
	movzbl	%dil, %eax
	cmpl	$2, 72(%rsi)
	jne	1f
	movq	16(%rsi), %rcx
	cmpq	24(%rsi), %rcx
	jae	1f
	testl	$32, 4(%rsi)
	jne	1f
	movb	%al, (%rcx)
	incq	16(%rsi)
	cmpl	$10, %eax
	jne	2f
	testl	$16, 4(%rsi)
	je	2f
	pushq	%rax
	movq	%rsi, %rdi
	call	fflush
	popq	%rax
2:	ret
1:	pushq	%rax
	movq	%rsi, %rdi
	movq	%rsp, %rsi
	movl	$1, %edx
	call	f_put
	popq	%rcx
	testl	%eax, %eax
	movl	$-1, %eax
	cmovel	%ecx, %eax
	ret

/* more bytes for the file rdi, that is read > eax 0 when there are none */
	.type	f_more, @function
f_more:
	pushq	%rdi
	cmpl	$2, 72(%rdi)
	jne	1f
	call	fflush
	movq	(%rsp), %rdi
1:	call	f_need
	movl	$1, 72(%rdi)
	movq	8(%rdi), %rsi
	movq	%rsi, 16(%rdi)
	movq	%rsi, 24(%rdi)
	movq	32(%rdi), %rdx
	movl	(%rdi), %edi
	call	read
	popq	%rdi
	testq	%rax, %rax
	jle	2f
	addq	%rax, 24(%rdi)
	ret
2:	je	3f
	orl	$8, 4(%rdi)
	xorl	%eax, %eax
	ret
3:	orl	$4, 4(%rdi)
	ret
	FN	getc
	FN	fgetc
	cmpl	$1, 72(%rdi)
	jne	2f
1:	movq	16(%rdi), %rcx
	cmpq	24(%rdi), %rcx
	jae	2f
	movzbl	(%rcx), %eax
	incq	16(%rdi)
	ret
2:	call	f_more
	testl	%eax, %eax
	jne	1b
	movl	$-1, %eax
	ret
	FN	ungetc
	movl	%edi, %eax
	movq	16(%rsi), %rcx
	cmpq	8(%rsi), %rcx
	jbe	1f
	decq	16(%rsi)
	movb	%al, -1(%rcx)
	andl	$~4, 4(%rsi)
	ret
1:	movl	$-1, %eax
	ret
	FN	fread				/* where, size, how many, file */
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rcx, %rbx
	movq	%rdi, %r12
	movq	%rsi, %rbp
	imulq	%rdx, %rsi
	movq	%rsi, %r13			/* r13 = how many are missing */
	xorl	%r14d, %r14d
1:	testq	%r13, %r13
	je	6f
	cmpl	$1, 72(%rbx)
	jne	3f
	movq	24(%rbx), %rdx
	subq	16(%rbx), %rdx
	je	3f
	cmpq	%r13, %rdx
	cmovaq	%r13, %rdx
	movq	16(%rbx), %rsi
	addq	%rdx, 16(%rbx)
	movq	%r12, %rdi
	addq	%rdx, %r12
	subq	%rdx, %r13
	addq	%rdx, %r14
	call	memcpy
	jmp	1b
3:	cmpq	$ROOM, %r13			/* a lot goes to its place at once */
	jb	4f
	cmpl	$1, 72(%rbx)
	jne	4f
	movl	(%rbx), %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	read
	testq	%rax, %rax
	jle	5f
	addq	%rax, %r12
	subq	%rax, %r13
	addq	%rax, %r14
	jmp	1b
4:	movq	%rbx, %rdi
	call	f_more
	testl	%eax, %eax
	jne	1b
	jmp	6f
5:	movl	$4, %ecx
	movl	$8, %edx
	cmovll	%edx, %ecx
	orl	%ecx, 4(%rbx)
6:	movq	%r14, %rax
	cmpq	$1, %rbp
	jbe	7f
	xorl	%edx, %edx
	divq	%rbp
7:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	FN	fgets				/* where, room, file */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rdi, %r12
	leaq	-1(%rdi), %r13
	movslq	%esi, %rsi
	addq	%rsi, %r13
	pushq	%rdx
1:	cmpq	%r13, %r12
	jae	2f
	movq	(%rsp), %rdi
	call	fgetc
	testl	%eax, %eax
	js	2f
	movb	%al, (%r12)
	incq	%r12
	cmpl	$10, %eax
	jne	1b
2:	movb	$0, (%r12)
	popq	%rdx
	xorl	%eax, %eax
	cmpq	%rbx, %r12
	cmovneq	%rbx, %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

	FN	rewind
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	fseek
	ret
	FN	fseek				/* file, how much, from where */
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	cmpl	$2, 72(%rdi)
	jne	1f
	call	fflush
	jmp	2f
1:	cmpl	$1, 72(%rdi)
	jne	2f
	cmpl	$1, %edx			/* from here: what was read too far does not count */
	jne	2f
	movq	24(%rdi), %rax
	subq	16(%rdi), %rax
	subq	%rax, 8(%rsp)
2:	popq	%rdx
	popq	%rsi
	movq	(%rsp), %rax
	movl	(%rax), %edi
	call	lseek
	popq	%rdi
	testq	%rax, %rax
	js	3f
	movl	$0, 72(%rdi)
	andl	$~4, 4(%rdi)
	xorl	%eax, %eax
	ret
3:	movl	$-1, %eax
	ret
	FN	ftell
	pushq	%rdi
	movl	(%rdi), %edi
	xorl	%esi, %esi
	movl	$1, %edx
	call	lseek
	popq	%rdi
	testq	%rax, %rax
	js	2f
	cmpl	$1, 72(%rdi)
	jb	2f
	jne	1f
	subq	24(%rdi), %rax
	addq	16(%rdi), %rax
	ret
1:	addq	16(%rdi), %rax
	subq	8(%rdi), %rax
2:	ret
	FN	ferror
	movl	4(%rdi), %eax
	andl	$8, %eax
	ret
	FN	feof
	movl	4(%rdi), %eax
	andl	$4, %eax
	ret
	FN	clearerr
	andl	$~12, 4(%rdi)
	ret
	FN	setvbuf				/* file, room, 0 all 1 line 2 at once, size. The room is always ours */
	movl	4(%rdi), %eax
	andl	$~48, %eax
	testl	%edx, %edx
	je	1f
	orl	$16, %eax
	cmpl	$1, %edx
	je	1f
	xorl	$48, %eax
1:	movl	%eax, 4(%rdi)
	xorl	%eax, %eax
	ret
	FN	fclose
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	xorl	%r12d, %r12d
	call	fflush
	testl	$8, 4(%rbx)
	setne	%r12b
	leaq	f_list(%rip), %rcx
1:	movq	(%rcx), %rax			/* out of the list */
	testq	%rax, %rax
	je	2f
	cmpq	%rbx, %rax
	je	11f
	leaq	64(%rax), %rcx
	jmp	1b
11:	movq	64(%rbx), %rax
	movq	%rax, (%rcx)
2:	testl	$64, 4(%rbx)
	jne	4f
	movl	(%rbx), %edi
	call	close
	testl	%eax, %eax
	je	3f
	movl	$1, %r12d
3:	testl	$128, 4(%rbx)
	jne	5f
	movq	8(%rbx), %rdi
	call	free
4:	movq	%rbx, %rdi
	call	free
5:	movl	%r12d, %eax
	negl	%eax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	FN	open_memstream			/* where to tell the text, and its size */
	pushq	%rdi
	pushq	%rsi
	movl	$-1, %edi
	movl	$66, %esi
	call	out_new
	pushq	%rax
	movl	$257, %edi
	call	malloc
	movq	%rax, %rcx
	popq	%rax
	popq	56(%rax)
	popq	48(%rax)
	movq	%rcx, 8(%rax)
	movq	%rcx, 16(%rax)
	addq	$256, %rcx
	movq	%rcx, 24(%rax)
	movq	$256, 32(%rax)
	movl	$2, 72(%rax)
	ret

/* ---- text by a shape ------------------------------------------------------------------------------------------------
 * %[- + space 0 #][width or *][.digits or .*][hh h l ll z t j][d i u x X o c s p f F e E g G %]
 * pf_go: r12 the shape  r13 the arguments, as va_list has them  rbx where it goes: 0 a file, or 0  8 the next place  16 how many
 *   fit  24 how many there were
 * frame: 0 flags: 1 left, 2 plus, 4 space, 8 zeros, 16 other form, 32 capital  4 width  8 digits, -1 not said  12 size (8 4 2 1)
 *   16 the sign or 0x (its bytes, at most 2)  24 how many  32 what is said  40 how many  48 zeros in front  64 room (1200)
 */
	.type	pf_put, @function
pf_put:					/* rsi rdx go out */
	addq	%rdx, 24(%rbx)
	movq	(%rbx), %rdi
	testq	%rdi, %rdi
	jne	f_put
	movq	16(%rbx), %rax
	cmpq	%rdx, %rax
	cmovbq	%rax, %rdx
	testq	%rdx, %rdx
	je	1f
	subq	%rdx, 16(%rbx)
	movq	8(%rbx), %rdi
	addq	%rdx, 8(%rbx)
	jmp	memcpy
1:	ret
	.type	pf_fill, @function
pf_fill:				/* the byte sil, edx times */
	testl	%edx, %edx
	jle	2f
	pushq	%rbp
	movl	%edx, %ebp
	subq	$64, %rsp
	movq	%rsp, %rdi
	movl	$64, %edx
	call	memset
1:	movl	$64, %edx
	cmpl	%edx, %ebp
	cmovll	%ebp, %edx
	subl	%edx, %ebp
	movq	%rsp, %rsi
	call	pf_put
	testl	%ebp, %ebp
	jg	1b
	addq	$64, %rsp
	popq	%rbp
2:	ret
	/* the next argument > rax */
	.macro	ARG
	movl	(%r13), %ecx
	cmpl	$48, %ecx
	jae	91f
	movq	16(%r13), %rax
	movq	(%rax,%rcx), %rax
	addl	$8, (%r13)
	jmp	92f
91:	movq	8(%r13), %rcx
	movq	(%rcx), %rax
	addq	$8, 8(%r13)
92:
	.endm

	.type	pf_go, @function
pf_go:
	pushq	%rbp
	pushq	%r14
	pushq	%r15
	subq	$1280, %rsp
.Lpf_next:
	movq	%r12, %rdi
	movl	$'%', %esi
	call	strchrnul
	movq	%r12, %rsi
	movq	%rax, %r12
	movq	%rax, %rdx
	subq	%rsi, %rdx
	je	1f
	call	pf_put
1:	cmpb	$0, (%r12)
	je	.Lpf_end
	incq	%r12
	xorl	%ebp, %ebp			/* ebp flags */
	movl	$0, 4(%rsp)
	movl	$-1, 8(%rsp)
	movl	$4, 12(%rsp)
	movq	$0, 24(%rsp)
	movl	$0, 48(%rsp)
2:	movzbl	(%r12), %eax
	incq	%r12
	movl	$1, %ecx
	cmpl	$'-', %eax
	je	3f
	movl	$2, %ecx
	cmpl	$'+', %eax
	je	3f
	movl	$4, %ecx
	cmpl	$' ', %eax
	je	3f
	movl	$8, %ecx
	cmpl	$'0', %eax
	je	3f
	movl	$16, %ecx
	cmpl	$'#', %eax
	jne	4f
3:	orl	%ecx, %ebp
	jmp	2b
4:	cmpl	$'*', %eax
	jne	5f
	ARG
	testl	%eax, %eax
	jns	41f
	negl	%eax
	orl	$1, %ebp
41:	movl	%eax, 4(%rsp)
	movzbl	(%r12), %eax
	incq	%r12
	jmp	6f
5:	leal	-'0'(%rax), %ecx
	cmpl	$9, %ecx
	ja	6f
	imull	$10, 4(%rsp), %edx
	addl	%ecx, %edx
	movl	%edx, 4(%rsp)
	movzbl	(%r12), %eax
	incq	%r12
	jmp	5b
6:	cmpl	$'.', %eax
	jne	8f
	movzbl	(%r12), %eax
	incq	%r12
	cmpl	$'*', %eax
	jne	61f
	ARG
	movl	%eax, 8(%rsp)
	movzbl	(%r12), %eax
	incq	%r12
	jmp	8f
61:	movl	$0, 8(%rsp)
7:	leal	-'0'(%rax), %ecx
	cmpl	$9, %ecx
	ja	8f
	imull	$10, 8(%rsp), %edx
	addl	%ecx, %edx
	movl	%edx, 8(%rsp)
	movzbl	(%r12), %eax
	incq	%r12
	jmp	7b
8:	cmpl	$'l', %eax
	je	81f
	cmpl	$'z', %eax
	je	81f
	cmpl	$'j', %eax
	je	81f
	cmpl	$'t', %eax
	je	81f
	cmpl	$'h', %eax
	jne	9f
	shrl	$1, 12(%rsp)
	jmp	82f
81:	movl	$8, 12(%rsp)
82:	movzbl	(%r12), %eax
	incq	%r12
	jmp	8b
9:	cmpl	$'s', %eax
	je	.Lpf_s
	cmpl	$'d', %eax
	je	.Lpf_d
	cmpl	$'i', %eax
	je	.Lpf_d
	cmpl	$'c', %eax
	je	.Lpf_c
	cmpl	$'u', %eax
	je	.Lpf_u
	cmpl	$'x', %eax
	je	.Lpf_x
	cmpl	$'X', %eax
	je	.Lpf_X
	cmpl	$'o', %eax
	je	.Lpf_o
	cmpl	$'p', %eax
	je	.Lpf_p
	cmpl	$'%', %eax
	je	.Lpf_pc
	movl	%eax, %ecx
	orl	$32, %ecx
	subl	$'e', %ecx
	cmpl	$2, %ecx
	jbe	.Lpf_flt
	testl	%eax, %eax
	jne	.Lpf_next
	jmp	.Lpf_end
.Lpf_pc: leaq	-1(%r12), %rsi
	movl	$1, %edx
	call	pf_put
	jmp	.Lpf_next
.Lpf_c:	ARG
	movb	%al, 64(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 32(%rsp)
	movq	$1, 40(%rsp)
	andl	$~8, %ebp
	jmp	.Lpf_out
.Lpf_s:	ARG
	testq	%rax, %rax
	jne	1f
	leaq	pf_null(%rip), %rax
1:	movq	%rax, 32(%rsp)
	movq	%rax, %rdi
	movslq	8(%rsp), %rsi
	call	strnlen				/* -1 is as many as there are */
	movq	%rax, 40(%rsp)
	andl	$~8, %ebp
	jmp	.Lpf_out

.Lpf_d:	ARG
	movl	12(%rsp), %ecx
	cmpl	$8, %ecx
	je	1f
	cmpl	$4, %ecx
	jne	11f
	cltq
	jmp	1f
11:	cmpl	$2, %ecx
	jne	12f
	movswq	%ax, %rax
	jmp	1f
12:	movsbq	%al, %rax
1:	testq	%rax, %rax
	jns	2f
	negq	%rax
	movb	$'-', 16(%rsp)
	movl	$1, 24(%rsp)
	jmp	.Lpf_dec
2:	testl	$6, %ebp
	je	.Lpf_dec
	movb	$' ', 16(%rsp)
	testl	$2, %ebp
	je	3f
	movb	$'+', 16(%rsp)
3:	movl	$1, 24(%rsp)
	jmp	.Lpf_dec
.Lpf_u:	ARG
	call	pf_cut
.Lpf_dec:
	leaq	96(%rsp), %rdi			/* from the last digit; two by two */
	leaq	pf_two(%rip), %r9
	movabsq	$0x28f5c28f5c28f5c3, %r10
1:	cmpq	$100, %rax
	jb	2f
	movq	%rax, %r8
	shrq	$2, %rax
	mulq	%r10
	shrq	$2, %rdx			/* a hundredth */
	movq	%rdx, %rax
	imulq	$100, %rdx, %rcx
	subq	%rcx, %r8
	movzwl	(%r9,%r8,2), %ecx
	subq	$2, %rdi
	movw	%cx, (%rdi)
	jmp	1b
2:	cmpl	$10, %eax
	jb	3f
	movzwl	(%r9,%rax,2), %ecx
	subq	$2, %rdi
	movw	%cx, (%rdi)
	jmp	.Lpf_num
3:	addl	$'0', %eax
	decq	%rdi
	movb	%al, (%rdi)
.Lpf_num:				/* rdi the digits, up to 96(%rsp) */
	leaq	96(%rsp), %rcx
	subq	%rdi, %rcx
	movl	8(%rsp), %eax
	testl	%eax, %eax
	js	2f
	andl	$~8, %ebp
	jne	1f
1:	cmpl	$0, %eax			/* no digits at all for a 0 with .0 */
	jne	11f
	cmpq	$1, %rcx
	jne	11f
	cmpb	$'0', (%rdi)
	jne	11f
	xorl	%ecx, %ecx
11:	subl	%ecx, %eax
	jle	2f
	movl	%eax, 48(%rsp)
2:	movq	%rdi, 32(%rsp)
	movq	%rcx, 40(%rsp)
	jmp	.Lpf_out
pf_cut:					/* rax as wide as it was said */
	movl	12+8(%rsp), %ecx
	cmpl	$8, %ecx
	je	1f
	cmpl	$4, %ecx
	jne	2f
	movl	%eax, %eax
1:	ret
2:	cmpl	$2, %ecx
	jne	3f
	movzwl	%ax, %eax
	ret
3:	movzbl	%al, %eax
	ret
.Lpf_p:	orl	$16, %ebp
	movl	$8, 12(%rsp)
	jmp	.Lpf_x
.Lpf_X:	orl	$32, %ebp
.Lpf_x:	ARG
	call	pf_cut
	testq	%rax, %rax
	je	1f
	testl	$16, %ebp
	je	1f
	movw	$'0'|'x'<<8, 16(%rsp)
	movl	$2, 24(%rsp)
1:	leaq	96(%rsp), %rdi
2:	movl	%eax, %ecx
	andl	$15, %ecx
	addl	$'0', %ecx
	cmpl	$'9', %ecx
	jbe	3f
	addl	$39, %ecx
	testl	$32, %ebp
	je	3f
	subl	$32, %ecx
3:	decq	%rdi
	movb	%cl, (%rdi)
	shrq	$4, %rax
	jne	2b
	jmp	.Lpf_num
.Lpf_o:	ARG
	call	pf_cut
	leaq	96(%rsp), %rdi
4:	movl	%eax, %ecx
	andl	$7, %ecx
	addl	$'0', %ecx
	decq	%rdi
	movb	%cl, (%rdi)
	shrq	$3, %rax
	jne	4b
	jmp	.Lpf_num

/* what there is to say, with its sign and as wide as it was asked */
.Lpf_out:
	movl	4(%rsp), %r14d
	subl	24(%rsp), %r14d
	subl	40(%rsp), %r14d
	subl	48(%rsp), %r14d			/* what is missing */
	testl	$9, %ebp
	jne	1f
	movl	$' ', %esi
	movl	%r14d, %edx
	call	pf_fill
1:	movl	24(%rsp), %edx
	testl	%edx, %edx
	je	2f
	leaq	16(%rsp), %rsi
	call	pf_put
2:	movl	48(%rsp), %edx
	testl	$1, %ebp
	jne	3f
	testl	$8, %ebp
	je	3f
	testl	%r14d, %r14d
	jle	3f
	addl	%r14d, %edx
3:	movl	$'0', %esi
	call	pf_fill
	movq	32(%rsp), %rsi
	movq	40(%rsp), %rdx
	testq	%rdx, %rdx
	je	4f
	call	pf_put
4:	testl	$1, %ebp
	je	.Lpf_next
	movl	$' ', %esi
	movl	%r14d, %edx
	call	pf_fill
	jmp	.Lpf_next

.Lpf_flt:
	movl	%eax, %r15d			/* e f g, or in capitals */
	cmpl	$'a', %eax
	jae	1f
	orl	$32, %ebp
	orl	$32, %r15d
1:	movl	4(%r13), %ecx
	cmpl	$176, %ecx
	jae	2f
	movq	16(%r13), %rax
	movsd	(%rax,%rcx), %xmm0
	addl	$16, 4(%r13)
	jmp	3f
2:	movq	8(%r13), %rcx
	movsd	(%rcx), %xmm0
	addq	$8, 8(%r13)
3:	movq	%xmm0, %rax
	testq	%rax, %rax
	js	4f
	testl	$6, %ebp
	je	5f
	movb	$' ', 16(%rsp)
	testl	$2, %ebp
	je	41f
	movb	$'+', 16(%rsp)
	jmp	41f
4:	movb	$'-', 16(%rsp)
41:	movl	$1, 24(%rsp)
5:	btrq	$63, %rax
	movabsq	$0x7ff0000000000000, %rcx
	cmpq	%rcx, %rax
	jb	6f
	leaq	pf_inf(%rip), %rdx
	je	51f
	leaq	pf_nan(%rip), %rdx
	movl	$0, 24(%rsp)			/* what is no number has no sign that says anything */
51:	testl	$32, %ebp
	je	52f
	addq	$4, %rdx
52:	movq	%rdx, 32(%rsp)
	movq	$3, 40(%rsp)
	andl	$~8, %ebp
	jmp	.Lpf_out
6:	movl	8(%rsp), %ecx
	testl	%ecx, %ecx
	jns	7f
	movl	$6, 8(%rsp)
7:	/* its digits: rdi from 1; ecx how many, eax where the point goes */
	leaq	-1024(%rsp), %rsp
	leaq	-1024(%rsp), %rsp
	movq	%rsp, %rdi
	call	dg_make
	movl	%eax, %r14d			/* r14 where the point is, ecx how many digits, rsi they */
	/* how many of them are said */
	movl	2048+8(%rsp), %edx
	cmpl	$'f', %r15d
	je	71f
	cmpl	$'e', %r15d
	je	72f
	testl	%edx, %edx
	jne	73f
	incl	%edx
	movl	%edx, 2048+8(%rsp)
	jmp	73f
72:	incl	%edx
	jmp	73f
71:	addl	%r14d, %edx
73:	call	dg_round			/* rsi ecx, to edx digits > rsi ecx, eax 1 when it is one longer */
	addl	%eax, %r14d
	testl	%ecx, %ecx
	jne	8f
	cmpb	$'f', %r15b
	je	8f
	movl	$1, %r14d			/* 0: as 0e+00 */
8:	leaq	2048+64(%rsp), %rdi
	movl	2048+8(%rsp), %r8d		/* r8 = digits after the point */
	cmpl	$'g', %r15d
	jne	9f
	leal	-1(%r14), %eax			/* its power of ten */
	cmpl	$-4, %eax
	jl	81f
	cmpl	%r8d, %eax
	jge	81f
	subl	%r14d, %r8d			/* as f */
	movl	$'f', %r15d
	jmp	82f
81:	decl	%r8d
	movl	$'e', %r15d
82:	testl	$16, %ebp
	jne	9f
	/* no zeros at the end: not more digits than there are */
	movl	%ecx, %eax
	cmpl	$'e', %r15d
	je	83f
	subl	%r14d, %eax
	jmp	84f
83:	decl	%eax
84:	testl	%eax, %eax
	jns	85f
	xorl	%eax, %eax
85:	cmpl	%r8d, %eax
	jge	9f
	movl	%eax, %r8d
9:	/* long ones do not fit in the room: 300 digits and what is asked for. The rest are zeros */
	xorl	%r10d, %r10d			/* r10 = which digit */
	cmpl	$'e', %r15d
	je	.Lpf_e
	movl	%r14d, %r9d			/* before the point */
	testl	%r9d, %r9d
	jg	91f
	movb	$'0', (%rdi)
	incq	%rdi
	jmp	92f
91:	movb	$'0', %al
	cmpl	%ecx, %r10d
	jge	911f
	movb	(%rsi,%r10), %al
911:	movb	%al, (%rdi)
	incq	%rdi
	incl	%r10d
	decl	%r9d
	jne	91b
92:	testl	%r8d, %r8d
	jg	93f
	testl	$16, %ebp
	je	.Lpf_done
93:	movb	$'.', (%rdi)
	incq	%rdi
	xorl	%r11d, %r11d
	cmpl	$780, %r8d
	jle	94f
	leal	-780(%r8), %r11d
	movl	$780, %r8d
94:	decl	%r8d
	js	.Lpf_done
	movb	$'0', %al
	testl	%r14d, %r14d			/* zeros right after the point */
	jns	95f
	incl	%r14d
	jmp	96f
95:	cmpl	%ecx, %r10d
	jge	96f
	movb	(%rsi,%r10), %al
	incl	%r10d
96:	movb	%al, (%rdi)
	incq	%rdi
	jmp	94b
.Lpf_e:	movb	$'0', %al
	testl	%ecx, %ecx
	je	1f
	movb	(%rsi), %al
1:	movb	%al, (%rdi)
	incq	%rdi
	movl	$1, %r10d
	testl	%r8d, %r8d
	jg	2f
	testl	$16, %ebp
	je	4f
2:	movb	$'.', (%rdi)
	incq	%rdi
	cmpl	$780, %r8d
	jle	3f
	movl	$780, %r8d
3:	decl	%r8d
	js	4f
	movb	$'0', %al
	cmpl	%ecx, %r10d
	jge	31f
	movb	(%rsi,%r10), %al
31:	movb	%al, (%rdi)
	incq	%rdi
	incl	%r10d
	jmp	3b
4:	movb	$'e', (%rdi)
	testl	$32, %ebp
	je	41f
	movb	$'E', (%rdi)
41:	leal	-1(%r14), %eax
	movb	$'+', 1(%rdi)
	testl	%eax, %eax
	jns	5f
	negl	%eax
	movb	$'-', 1(%rdi)
5:	addq	$2, %rdi
	cmpl	$100, %eax
	jb	6f
	xorl	%edx, %edx
	movl	$100, %ecx
	divl	%ecx
	addl	$'0', %eax
	movb	%al, (%rdi)
	incq	%rdi
	movl	%edx, %eax
6:	leaq	pf_two(%rip), %rdx
	movzwl	(%rdx,%rax,2), %eax
	movw	%ax, (%rdi)
	addq	$2, %rdi
.Lpf_done:
	addq	$2048, %rsp
	leaq	64(%rsp), %rax
	movq	%rax, 32(%rsp)
	subq	%rax, %rdi
	movq	%rdi, 40(%rsp)
	jmp	.Lpf_out
.Lpf_end:
	addq	$1280, %rsp
	popq	%r15
	popq	%r14
	popq	%rbp
	ret

/* rdi a file, rsi the shape, rdx the va_list > eax */
	FN	vfprintf
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$32, %rsp
	movq	%rsp, %rbx
	movq	%rdi, (%rbx)
	movq	$0, 24(%rbx)
	movq	%rsi, %r12
	movq	%rdx, %r13
	/* at once: in one piece, not one write for each part */
	testl	$32, 4(%rdi)
	je	1f
	call	f_write
	andl	$~32, 4(%rdi)
	call	pf_go
	movq	(%rbx), %rdi
	orl	$32, 4(%rdi)
	call	fflush
	jmp	3f
1:	testl	$16, 4(%rdi)
	je	2f
	andl	$~16, 4(%rdi)
	movq	16(%rdi), %rax
	pushq	%rax
	pushq	%rax
	call	pf_go
	addq	$16, %rsp
	movq	(%rbx), %rdi
	orl	$16, 4(%rdi)
	movq	8(%rdi), %rax			/* is there a whole line? */
	movq	16(%rdi), %rdx
	subq	%rax, %rdx
	movq	%rax, %rdi
	movl	$10, %esi
	call	memchr
	testq	%rax, %rax
	je	3f
	movq	(%rbx), %rdi
	call	fflush
	jmp	3f
2:	call	pf_go
3:	movq	24(%rbx), %rax
	addq	$32, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* rdi where, rsi how much room, rdx the shape, rcx the va_list */
	FN	vsnprintf
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$32, %rsp
	movq	%rsp, %rbx
	movq	$0, (%rbx)
	movq	%rdi, 8(%rbx)
	movq	$0, 24(%rbx)
	movq	%rdx, %r12
	movq	%rcx, %r13
	movq	%rsi, %rax
	subq	$1, %rax
	jnc	1f
	xorl	%eax, %eax
1:	movq	%rax, 16(%rbx)
	pushq	%rsi
	pushq	%rsi
	call	pf_go
	popq	%rsi
	popq	%rsi
	testq	%rsi, %rsi
	je	2f
	movq	8(%rbx), %rdi
	movb	$0, (%rdi)
2:	movq	24(%rbx), %rax
	addq	$32, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	/* the arguments of a function with any number of them, n of them already known, as a va_list at 0(%rsp) */
	.macro	VAR n, fn, reg
	subq	$216, %rsp
	movq	%rdi, 32(%rsp)
	movq	%rsi, 40(%rsp)
	movq	%rdx, 48(%rsp)
	movq	%rcx, 56(%rsp)
	movq	%r8, 64(%rsp)
	movq	%r9, 72(%rsp)
	testb	%al, %al
	je	91f
	movups	%xmm0, 80(%rsp)
	movups	%xmm1, 96(%rsp)
	movups	%xmm2, 112(%rsp)
	movups	%xmm3, 128(%rsp)
	movups	%xmm4, 144(%rsp)
	movups	%xmm5, 160(%rsp)
	movups	%xmm6, 176(%rsp)
	movups	%xmm7, 192(%rsp)
91:	movl	$8*\n, (%rsp)
	movl	$48, 4(%rsp)
	leaq	224(%rsp), %rax
	movq	%rax, 8(%rsp)
	leaq	32(%rsp), %rax
	movq	%rax, 16(%rsp)
	movq	%rsp, \reg
	call	\fn
	addq	$216, %rsp
	ret
	.endm
	FN	fprintf
	VAR	2, vfprintf, %rdx
	FN	snprintf
	VAR	3, vsnprintf, %rcx
	FN	printf
	VAR	1, v_out, %rsi
v_out:	movq	%rsi, %rdx
	movq	%rdi, %rsi
	movq	stdout(%rip), %rdi
	jmp	vfprintf
	FN	sprintf
	VAR	2, v_any, %rdx
v_any:	movq	%rdx, %rcx
	movq	%rsi, %rdx
	movq	$0x7fffffff, %rsi
	jmp	vsnprintf
	FN	dprintf				/* to a number: one write */
	VAR	2, v_fd, %rdx
v_fd:	subq	$136, %rsp
	movq	%rdi, %rax
	movq	%rsp, %rdi
	pushq	%rdx
	pushq	%rsi
	pushq	%rax
	xorl	%esi, %esi
	movl	$128, %edx
	call	memset
	movq	%rax, %rdi
	popq	%rax
	movl	%eax, (%rdi)
	movl	$2, 4(%rdi)
	leaq	f_room(%rip), %rax
	movq	%rax, 8(%rdi)
	movq	$1024, 32(%rdi)
	popq	%rsi
	popq	%rdx
	call	vfprintf
	pushq	%rax
	leaq	8(%rsp), %rdi
	call	fflush
	popq	%rax
	addq	$136, %rsp
	ret
	.section .rodata
pf_null: .string "(null)"
pf_inf:	.string	"inf\0INF"
pf_nan:	.string	"nan\0NAN"
	.globl	pf_two
pf_two:	.irp	a, 0,1,2,3,4,5,6,7,8,9
	.irp	b, 0,1,2,3,4,5,6,7,8,9
	.byte	'0'+\a, '0'+\b
	.endr
	.endr
