/* bytes.S — Bytes: as many bytes as it says, also the 0 that ends a text (#585).
 *
 * The value is a record with no fields (6) whose name is sp_bytes, and whose 24 is its cell, 32 bytes:
 *	16 is 0: the bytes are at 0, 8 says how many, and 24 how many cells had them before.
 *	16 is i+1: it is what the cell at 0 has, but for the byte i, that is the one at 24. 8 says how many.
 * byte_put gives a new cell that takes the bytes, changes one of them there, and leaves in the old cell what that one was. So each change is the same work
 * for a small one and for a large one, and who kept the old value still has it: the first time that it is read after that it gets bytes of its own.
 * Nobody writes in the bytes of a cell in any other way, so a part of them is always a copy.
 */
	.section	.note.GNU-stack,"",@progbits
	.text

/* rdi how many > rax a new cell with that many 0. Nothing else is kept but rbx, rbp, r12 to r15 */
	.type	by_new, @function
by_new:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movabsq	$1<<40, %rax
	cmpq	%rax, %rdi
	jae	9f				/* less than 0 too */
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, %r12
	movq	%rbx, 8(%r12)
	leaq	16(%rbx), %rdi			/* one 0 more at the end: who writes them out as a text finds it */
	call	al_aalloc
	movq	%rax, (%r12)
	movq	$0, 16(%r12)
	movq	$0, 24(%r12)
	movq	%r12, %rax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
9:	leaq	by_many(%rip), %rdi
	movq	%rbx, %rsi
	xorl	%eax, %eax
	call	al_die

/* rdi a cell > rax its bytes, rdx how many. It has them itself after this */
	.globl	by_root
	.type	by_root, @function
by_root:
	cmpq	$0, 16(%rdi)
	jne	1f
	movq	(%rdi), %rax
	movq	8(%rdi), %rdx
	ret
1:	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	xorl	%ebp, %ebp			/* how many cells are between this one and the bytes */
	movq	%rdi, %r12
2:	cmpq	$0, 16(%r12)
	je	3f
	movq	(%r12), %r12
	incq	%rbp
	jmp	2b
3:	leaq	(,%rbp,8), %rdi			/* those, the last one first when they are read from the end */
	call	al_aalloc
	movq	%rax, %r13
	movq	%rbx, %rcx
	xorl	%edx, %edx
4:	movq	%rcx, (%r13,%rdx,8)
	movq	(%rcx), %rcx
	incq	%rdx
	cmpq	%rbp, %rdx
	jb	4b
	movq	8(%rbx), %rdi
	call	by_new
	movq	(%rax), %r14
	movq	%r14, %rdi
	movq	(%r12), %rsi
	movq	8(%rbx), %rcx
	rep movsb
5:	decq	%rbp
	js	6f
	movq	(%r13,%rbp,8), %rcx
	movq	16(%rcx), %rdx
	movzbl	24(%rcx), %eax
	movb	%al, -1(%r14,%rdx)
	jmp	5b
6:	movq	%r14, (%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movq	%r14, %rax
	movq	8(%rbx), %rdx
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* r15 gets the value of the cell rax */
by_give:
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_bytes(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	%rax, 24(%r15)
	movq	$0, 32(%r15)
	ret
/* the argument edi has to be Bytes > rax its cell */
	.type	by_arg, @function
by_arg:
	subq	$56, %rsp
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$6, 8(%rsp)
	jne	9f
	leaq	sp_bytes(%rip), %rax
	cmpq	%rax, 24(%rsp)
	jne	9f
	movq	32(%rsp), %rax
	addq	$56, %rsp
	ret
9:	leaq	w_by(%rip), %rsi
	jmp	sp_wrong

/* bytes(x): x of them that are 0, or those of a text, or those that a list of I says */
	.globl	h_bytes
h_bytes:
	subq	$56, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	(%rsp), %eax
	cmpl	$1, %eax
	jne	1f
	movq	8(%rsp), %rdi
	call	by_new
	jmp	8f
1:	cmpl	$2, %eax
	jne	2f
	movq	16(%rsp), %rdi
	call	tlen
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	by_new
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	movq	%rbx, %rcx
	rep movsb
	jmp	8f
2:	cmpl	$4, %eax
	jne	4f
	movslq	32(%rsp), %rdi
	call	by_new
	movq	(%rax), %rdi
	movq	24(%rsp), %rsi
	movslq	32(%rsp), %rcx
3:	decq	%rcx
	js	8f
	cmpl	$1, (%rsi)
	jne	5f
	movq	8(%rsi), %rdx
	cmpq	$255, %rdx
	ja	by_nobyte
	movb	%dl, (%rdi)
	incq	%rdi
	addq	$40, %rsi
	jmp	3b
4:	cmpl	$6, %eax
	jne	5f
	leaq	sp_bytes(%rip), %rcx
	cmpq	%rcx, 16(%rsp)
	jne	5f
	movq	24(%rsp), %rax
8:	call	by_give
	addq	$56, %rsp
	ret
5:	leaq	w_bys(%rip), %rsi
	jmp	sp_wrong
by_nobyte:					/* rdx is no byte */
	movq	%rdx, %rsi
	leaq	by_no(%rip), %rdi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	al_die

/* byte_at(b,i): rdi the value b, rsi i > rax. Each of these, that compiled code calls, is for the function as well */
	.globl	nat_byat
	.type	nat_byat, @function
nat_byat:
	leaq	sp_bytes(%rip), %rax
	cmpq	%rax, 16(%rdi)
	jne	by_not2
	movq	24(%rdi), %rdi
	cmpq	$0, 16(%rdi)
	jne	1f
	cmpq	8(%rdi), %rsi
	jae	2f
	movq	(%rdi), %rax
	movzbl	(%rax,%rsi), %eax
	ret
1:	pushq	%rsi
	pushq	%rdi
	subq	$8, %rsp
	call	by_root
	addq	$8, %rsp
	popq	%rdi
	popq	%rsi
	cmpq	%rdx, %rsi
	jae	by_far
	movzbl	(%rax,%rsi), %eax
	ret
2:	movq	8(%rdi), %rdx
by_far:						/* rsi a place, rdx how many there are */
	leaq	by_nothere(%rip), %rdi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	al_die
by_not2:					/* rdi is no Bytes: the function itself says so */
	leaq	n_by_byte_at(%rip), %rax
	xorl	%edx, %edx
by_not:						/* rax its name, rdx a third argument */
	andq	$-16, %rsp
	subq	$128, %rsp
	movq	$1, (%rsp)
	movq	%rsi, 8(%rsp)
	movq	$1, 40(%rsp)
	movq	%rdx, 48(%rsp)
	xorl	%r8d, %r8d
	leaq	n_by_byte_at(%rip), %rsi
	cmpq	%rsi, %rax
	je	1f
	leaq	40(%rsp), %r8
1:	movq	%rax, %rsi
	movq	%rdi, %rdx
	movq	%rsp, %rcx
	leaq	80(%rsp), %rdi
	call	wkit
	ud2

	.globl	h_byte_at
h_byte_at:
	subq	$56, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	by_want
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rsi
	movq	%rsp, %rdi
	call	nat_byat
	movq	%rax, %rdi
	addq	$56, %rsp
	jmp	sp_int
/* the argument edi goes to the 40 bytes at rdx: it has to be Bytes */
by_want:
	pushq	%rdx
	call	sp_eval
	popq	%rdx
	cmpl	$6, (%rdx)
	jne	9f
	leaq	sp_bytes(%rip), %rax
	cmpq	%rax, 16(%rdx)
	jne	9f
	ret
9:	leaq	w_by(%rip), %rsi
	subq	$8, %rsp
	jmp	sp_wrong

/* byte_put(b,i,x): the same with x at i. rdi where it goes, rsi the value b, rdx i, rcx x. When the bytes changed hands as many times as 1 for each 32 of
 * them, the new cell gets a copy: so what the old cells take is never more than the bytes, and a copy costs each change what 32 bytes do */
	.globl	nat_byput
	.type	nat_byput, @function
nat_byput:
	leaq	sp_bytes(%rip), %rax
	cmpq	%rax, 16(%rsi)
	jne	9f
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r14
	movq	24(%rsi), %rbp
	movq	%rdx, %rbx
	movq	%rcx, %r12
	cmpq	$0, 16(%rbp)
	je	1f
	movq	%rbp, %rdi
	call	by_root
1:	movq	8(%rbp), %rdx
	cmpq	%rdx, %rbx
	movq	%rbx, %rsi
	jae	by_far
	cmpq	$255, %r12
	ja	8f
	shrq	$5, %rdx
	addq	$16, %rdx
	cmpq	%rdx, 24(%rbp)
	jae	3f
	movl	$32, %edi
	call	al_aalloc
	movq	(%rbp), %rcx			/* the new one takes the bytes */
	movq	%rcx, (%rax)
	movq	8(%rbp), %rdx
	movq	%rdx, 8(%rax)
	movq	$0, 16(%rax)
	movq	24(%rbp), %rdx
	incq	%rdx
	movq	%rdx, 24(%rax)
	movzbl	(%rcx,%rbx), %edx
	movb	%r12b, (%rcx,%rbx)
	movq	%rdx, 24(%rbp)			/* and the old one says what was there */
	incq	%rbx
	movq	%rbx, 16(%rbp)
	movq	%rax, (%rbp)
2:	movl	$6, (%r14)
	movq	$0, 8(%r14)
	leaq	sp_bytes(%rip), %rcx
	movq	%rcx, 16(%r14)
	movq	%rax, 24(%r14)
	movq	$0, 32(%r14)
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
3:	movq	8(%rbp), %rdi
	call	by_new
	movq	(%rax), %rdi
	movq	%rdi, %rdx
	movq	(%rbp), %rsi
	movq	8(%rbp), %rcx
	rep movsb
	movb	%r12b, (%rdx,%rbx)
	jmp	2b
8:	movq	%r12, %rdx
	jmp	by_nobyte
9:	movq	%rsi, %rdi
	movq	%rdx, %rsi
	movq	%rcx, %rdx
	leaq	n_by_byte_put(%rip), %rax
	jmp	by_not

	.globl	h_byte_put
h_byte_put:
	pushq	%rbx
	pushq	%rbx
	subq	$40, %rsp
	movl	$3, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	by_want
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$2, %edi
	call	sp_argi
	movq	%rax, %rcx
	movq	%rbx, %rdx
	movq	%rsp, %rsi
	movq	%r15, %rdi
	call	nat_byput
	addq	$40, %rsp
	popq	%rbx
	popq	%rbx
	ret

/* bytes_cut(b,from,to): those from from, without to */
	.globl	h_bytes_cut
h_bytes_cut:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movl	$3, %edi
	call	sp_need
	xorl	%edi, %edi
	call	by_arg
	movq	%rax, %rbp
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$2, %edi
	call	sp_argi
	movq	%rax, %r12
	movq	%rbp, %rdi
	call	by_root
	movq	%rdx, %rcx
	cmpq	%rdx, %r12
	ja	9f
	cmpq	%r12, %rbx
	ja	9f
	leaq	(%rax,%rbx), %rbp
	movq	%r12, %rdi
	subq	%rbx, %rdi
	movq	%rdi, %rbx
	call	by_new
	movq	(%rax), %rdi
	movq	%rbp, %rsi
	movq	%rbx, %rcx
	rep movsb
	call	by_give
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
9:	leaq	by_nopart(%rip), %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	al_die

/* bytes_join(a,b) */
	.globl	h_bytes_join
h_bytes_join:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	by_arg
	movq	%rax, %rbp
	movl	$1, %edi
	call	by_arg
	movq	%rax, %rdi
	movq	%rax, %rbx
	call	by_root
	movq	%rbp, %rdi
	call	by_root
	movq	8(%rbp), %rdi
	addq	8(%rbx), %rdi
	call	by_new
	movq	(%rax), %rdi
	movq	(%rbp), %rsi
	movq	8(%rbp), %rcx
	rep movsb
	movq	(%rbx), %rsi
	movq	8(%rbx), %rcx
	rep movsb
	call	by_give
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* big_at(b,i,n) little_at(b,i,n): the number of n bytes that is at i, with its largest part first or last. Of 1 to 7 bytes it is not less than 0.
 * rdi the value b, rsi i, rdx n > rax */
	.globl	nat_bybig, nat_bylit
	.type	nat_bybig, @function
nat_bybig:
	leaq	n_by_big_at(%rip), %rax
	call	by_open3
	xorl	%eax, %eax
	cmpl	$4, %ecx			/* most of them are of 4 */
	jne	1f
	movl	(%rsi), %eax
	bswapl	%eax
	ret
1:	shlq	$8, %rax
	movzbl	(%rsi), %edx
	orq	%rdx, %rax
	incq	%rsi
	decq	%rcx
	jne	1b
	ret
	.type	nat_bylit, @function
nat_bylit:
	leaq	n_by_little_at(%rip), %rax
	call	by_open3
	xorl	%eax, %eax
	cmpl	$4, %ecx
	jne	1f
	movl	(%rsi), %eax
	ret
1:	shlq	$8, %rax
	movzbl	-1(%rsi,%rcx), %edx
	orq	%rdx, %rax
	decq	%rcx
	jne	1b
	ret
/* rsi where they are, rcx how many */
by_open3:
	leaq	sp_bytes(%rip), %rcx
	cmpq	%rcx, 16(%rdi)
	jne	by_not
	movq	24(%rdi), %rdi
	leaq	-1(%rdx), %rcx
	cmpq	$8, %rcx
	jae	8f
	cmpq	$0, 16(%rdi)
	je	1f
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	subq	$8, %rsp
	call	by_root
	addq	$8, %rsp
	popq	%rdx
	popq	%rsi
	popq	%rdi
1:	movq	%rdx, %rcx
	movq	8(%rdi), %rdx
	cmpq	%rdx, %rsi			/* each one of them has to be there */
	jae	by_far
	movq	%rdx, %rax
	subq	%rsi, %rax
	cmpq	%rax, %rcx
	ja	2f
	addq	(%rdi), %rsi
	ret
2:	movq	%rdx, %rsi
	jmp	by_far
8:	movq	%rdx, %rsi
	leaq	by_size(%rip), %rdi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	al_die

	.globl	h_big_at, h_little_at
h_big_at:
	movl	$3, %edi
	subq	$8, %rsp
	call	sp_need
	addq	$8, %rsp
	leaq	nat_bybig(%rip), %rax
	jmp	by_num3
h_little_at:
	movl	$3, %edi
	subq	$8, %rsp
	call	sp_need
	addq	$8, %rsp
	leaq	nat_bylit(%rip), %rax
by_num3:
	pushq	%rbx
	pushq	%rbp
	subq	$40, %rsp
	movq	%rax, %rbp
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	by_want
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$2, %edi
	call	sp_argi
	movq	%rax, %rdx
	movq	%rbx, %rsi
	movq	%rsp, %rdi
	call	*%rbp
	movq	%rax, %rdi
	addq	$40, %rsp
	popq	%rbp
	popq	%rbx
	jmp	sp_int

/* the first three arguments: a b, a place, and how many > rax where that is, rcx how many, rdi the cell, rbx the place */
by_num:
	pushq	%rbp
	pushq	%r12
	subq	$8, %rsp
	xorl	%edi, %edi
	call	by_arg
	movq	%rax, %rbp
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$2, %edi
	call	sp_argi
	movq	%rax, %r12
	leaq	-1(%rax), %rcx
	cmpq	$8, %rcx
	jae	9f
	movq	%rbp, %rdi
	call	by_root
	movq	%rbx, %rsi
	cmpq	%rdx, %rsi
	jae	by_far
	movq	%rdx, %rcx
	subq	%rbx, %rcx
	cmpq	%rcx, %r12
	jbe	1f
	movq	%rdx, %rsi
	jmp	by_far
1:	addq	%rbx, %rax
	movq	%r12, %rcx
	movq	%rbp, %rdi
	addq	$8, %rsp
	popq	%r12
	popq	%rbp
	ret
9:	movq	%r12, %rsi
	leaq	by_size(%rip), %rdi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	al_die

/* big_put(b,i,n,x) little_put(b,i,n,x): a copy with x in those n bytes. It has to fit there, with its sign or without one */
	.globl	h_big_put, h_little_put
h_big_put:
	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movl	$4, %edi
	call	sp_need
	call	by_num4
1:	movb	%dl, -1(%rax,%rcx)
	shrq	$8, %rdx
	decq	%rcx
	jne	1b
	movq	%rbp, %rax
	call	by_give
	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
	ret
h_little_put:
	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movl	$4, %edi
	call	sp_need
	call	by_num4
1:	movb	%dl, (%rax)
	incq	%rax
	shrq	$8, %rdx
	decq	%rcx
	jne	1b
	movq	%rbp, %rax
	call	by_give
	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
	ret
/* the four arguments > rbp a cell with a copy, rax where the number goes in it, rcx its bytes, rdx it */
by_num4:
	subq	$24, %rsp
	call	by_num
	movq	%rdi, (%rsp)
	movq	%rcx, 8(%rsp)
	movl	$3, %edi
	call	sp_argi
	movq	%rax, 16(%rsp)
	movq	8(%rsp), %rcx
	cmpl	$8, %ecx
	je	1f
	shll	$3, %ecx
	movq	%rax, %rdx			/* from -2^(bits-1) up to 2^bits, without that one */
	sarq	%cl, %rdx
	je	1f
	decl	%ecx
	movq	%rax, %rdx
	sarq	%cl, %rdx
	cmpq	$-1, %rdx
	jne	9f
1:	movq	(%rsp), %rdi
	call	by_root
	movq	(%rsp), %rdi
	movq	8(%rdi), %rdi
	call	by_new
	movq	%rax, %rbp
	movq	(%rax), %rdi
	movq	(%rsp), %rcx
	movq	(%rcx), %rsi
	movq	8(%rcx), %rcx
	rep movsb
	movq	(%rbp), %rax
	addq	%rbx, %rax
	movq	8(%rsp), %rcx
	movq	16(%rsp), %rdx
	addq	$24, %rsp
	ret
9:	movq	16(%rsp), %rsi
	movq	8(%rsp), %rdx
	leaq	by_fit(%rip), %rdi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	al_die

/* text_of(b): Some of the text, or None when a byte is 0 or they are not UTF-8 */
	.globl	h_text_of
h_text_of:
	pushq	%rbx
	pushq	%rbp
	subq	$56, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	by_arg
	movq	%rax, %rdi
	call	by_root
	movq	%rax, %rbx
	movq	%rdx, %rbp
	leaq	(%rax,%rdx), %rsi
1:	cmpq	%rsi, %rax
	jae	5f
	movzbl	(%rax), %ecx
	incq	%rax
	testl	%ecx, %ecx
	je	8f
	cmpl	$0x80, %ecx
	jb	1b
	cmpl	$0xc2, %ecx
	jb	8f
	movl	$0x80, %r8d			/* between what and what the next one is */
	movl	$0xbf, %r9d
	movl	$1, %edi			/* and how many come */
	cmpl	$0xe0, %ecx
	jb	3f
	incl	%edi
	cmpl	$0xf0, %ecx
	jae	2f
	cmpl	$0xe0, %ecx
	movl	$0xa0, %edx
	cmove	%edx, %r8d
	cmpl	$0xed, %ecx
	movl	$0x9f, %edx
	cmove	%edx, %r9d
	jmp	3f
2:	incl	%edi
	cmpl	$0xf4, %ecx
	ja	8f
	movl	$0x8f, %edx
	cmove	%edx, %r9d
	cmpl	$0xf0, %ecx
	movl	$0x90, %edx
	cmove	%edx, %r8d
3:	cmpq	%rsi, %rax
	jae	8f
	movzbl	(%rax), %ecx
	incq	%rax
	cmpl	%r8d, %ecx
	jb	8f
	cmpl	%r9d, %ecx
	ja	8f
	movl	$0x80, %r8d
	movl	$0xbf, %r9d
	decl	%edi
	jne	3b
	jmp	1b
5:	leaq	1(%rbp), %rdi
	call	al_aalloc
	movq	$2, (%rsp)
	movq	$0, 8(%rsp)
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
	movq	$0, 32(%rsp)
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%rbp, %rcx
	rep movsb
	movb	$0, (%rdi)
	movq	%r15, %rdi
	movq	%rsp, %rsi
	call	surf_some
	jmp	9f
8:	movq	%r15, %rdi
	call	surf_none
9:	addq	$56, %rsp
	popq	%rbp
	popq	%rbx
	ret

/* read_bytes(path): all that is in a file */
	.globl	h_read_bytes
h_read_bytes:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movq	%rax, %rdi
	leaq	by_rb(%rip), %rsi
	call	fopen_text
	testq	%rax, %rax
	je	9f
	movq	%rax, %rbp
	movq	%rax, %rdi
	call	fread_raw
	movq	%rax, %rbx
	movq	%rdx, %r12
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	%r12, %rdi
	call	by_new
	movq	(%rax), %rdi
	movq	%rbx, %rsi
	movq	%r12, %rcx
	rep movsb
	call	by_give
	movq	%rbx, %rdi
	call	fe_free
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
9:	movq	%rbx, %rsi
	leaq	by_open(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* write_bytes(path,b): they are the whole file. It gives the path, as write_file */
	.globl	h_write_bytes
h_write_bytes:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r14
	subq	$8, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	$1, %edi
	call	by_arg
	movq	%rax, %rdi
	call	by_root
	movq	%rax, %rbp
	movq	%rdx, %r12
	movq	%rbx, %rdi
	leaq	by_wb(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	9f
	movq	%rax, %r14
	testq	%r12, %r12
	je	1f
	movq	%rbp, %rdi
	movl	$1, %esi
	movq	%r12, %rdx
	movq	%r14, %rcx
	call	fwrite@PLT
	cmpq	%r12, %rax
	jne	8f
1:	movq	%r14, %rdi
	call	fclose@PLT
	testl	%eax, %eax
	jne	9f
	movq	%rbx, %rdi
	addq	$8, %rsp
	popq	%r14
	popq	%r12
	popq	%rbp
	popq	%rbx
	jmp	sp_str
8:	movq	%r14, %rdi
	call	fclose@PLT
9:	movq	%rbx, %rsi
	leaq	by_write(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* mem_bytes(p,n): a copy of the n bytes at the address p. bytes_mem(b): where its bytes are, for who gives them to the system. Only to read them */
	.globl	h_mem_bytes, h_bytes_mem
h_mem_bytes:
	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rbp
	movq	%rax, %rdi
	call	by_new
	movq	(%rax), %rdi
	movq	%rbx, %rsi
	movq	%rbp, %rcx
	rep movsb
	call	by_give
	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
	ret
h_bytes_mem:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	by_arg
	movq	%rax, %rdi
	call	by_root
	movq	%rax, %rdi
	addq	$8, %rsp
	jmp	sp_int

/* are the Bytes of the values rdi and rsi the same? > eax */
	.globl	by_same
	.type	by_same, @function
by_same:
	pushq	%rbx
	movq	24(%rsi), %rbx
	movq	24(%rdi), %rdi
	call	by_root
	movq	%rbx, %rdi
	movq	%rax, %rbx
	movq	%rdx, %rcx
	pushq	%rcx
	pushq	%rcx
	call	by_root
	popq	%rcx
	popq	%rcx
	cmpq	%rcx, %rdx
	jne	8f
	movq	%rax, %rdi
	movq	%rbx, %rsi
	cmpq	%rax, %rax			/* none is the same as none */
	repe cmpsb
	jne	8f
	movl	$1, %eax
	popq	%rbx
	ret
8:	xorl	%eax, %eax
	popq	%rbx
	ret

	.section .rodata
	.globl	sp_bytes
sp_bytes: .string "Bytes"
w_by:	.string	"Bytes"
w_bys:	.string	"I, S or a list of I"
by_rb:	.string	"rb"
by_wb:	.string	"wb"
by_many: .string "E517: there cannot be %lld bytes"
by_no:	.string	"E517: a byte is a number from 0 to 255, and here it is %lld"
by_nothere: .string "E515: there is no byte %lld: there are %lld, from 0 on"
by_nopart: .string "E515: there are no bytes from %lld to %lld: there are %lld"
by_size: .string "E517: a number has from 1 to 8 bytes, and here it has %lld"
by_fit:	.string	"E517: %lld does not fit in %lld bytes"
by_open: .string "E_FS: open %s"
by_write: .string "E_FS: write %s"
	.globl	n_by_bytes
n_by_bytes: .string "bytes"
	.globl	n_by_byte_at
n_by_byte_at: .string "byte_at"
	.globl	n_by_byte_put
n_by_byte_put: .string "byte_put"
	.globl	n_by_bytes_cut
n_by_bytes_cut: .string "bytes_cut"
	.globl	n_by_bytes_join
n_by_bytes_join: .string "bytes_join"
	.globl	n_by_big_at
n_by_big_at: .string "big_at"
	.globl	n_by_little_at
n_by_little_at: .string "little_at"
	.globl	n_by_big_put
n_by_big_put: .string "big_put"
	.globl	n_by_little_put
n_by_little_put: .string "little_put"
	.globl	n_by_text_of
n_by_text_of: .string "text_of"
	.globl	n_by_read_bytes
n_by_read_bytes: .string "read_bytes"
	.globl	n_by_write_bytes
n_by_write_bytes: .string "write_bytes"
	.globl	n_by_mem_bytes
n_by_mem_bytes: .string "mem_bytes"
	.globl	n_by_bytes_mem
n_by_bytes_mem: .string "bytes_mem"
