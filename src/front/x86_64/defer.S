/* defer.S — `defer close(fd)`: what has to be done when its block ends, however it ends (#718).
 *
 *     f/first(p:V[S,path])>Result[S,S]/io,fs{       f/first(p:V[S,path])>Result[S,S]/io,fs{
 *       fd:=open(p)?                                  fd:=open(p)?
 *       defer close(fd)                               defer 1:=read(fd)  ?defer?(defer 1){close(fd)}
 *       s:=read(fd)?                                  s:=defer 1?
 *       ^Ok(s)                                        close(fd)  ^Ok(s)
 *     }                                             }
 *
 * All is done while the text is read, so who comes after it (types, marks, names, the machine code) sees statements like any others. What a defer has is read
 * again in each place where its block is left: at its end, before a ^, a break or a continue, and when a ? hands an Err or a None up. defer?(e) says whether e? does that.
 * A name with a blank in it is of nobody else.
 *
 * What is worked out before a ? goes to a name of its own when it may do something, so that the order stays. What a ^ gives is worked out before what the defer has.
 * Statements are 128 bytes: 0 kind 4 line 8 name 16 expression 24 condition 32 40 what then. Expressions 88: 0 kind 8 number 16 name 24 who is called 32 40 arguments
 * 48 56 both sides 64 sign 72 80 a list.
 */
	.section	.note.GNU-stack,"",@progbits
	.set	DEFS, 64			/* open at once, at most */
	.set	PRES, 512			/* statements that wait for the one that they go before */
	.pushsection .bss.zz,"aw",@nobits
	.balign	16
df_pre:	.skip	128*PRES
	.popsection
	.bss
	.balign	8
	.globl	df_n, df_np
df_tok:	.skip	8*DEFS				/* where each one is in the text: first piece, and the one after it */
df_n:	.skip	4				/* how many there are, */
df_fn:	.skip	4				/* how many of those are of who has this function in it, */
df_loop: .skip	4				/* and out of this loop. -1: we are in what a defer has, and in no loop of it */
df_in:	.skip	4				/* in what a defer has */
df_np:	.skip	4
df_id:	.skip	4
df_line: .skip	4				/* of the statement that is read */
	.balign	8
	.text

/* each function starts with none. parse_block_into for a function, a closure and a loop */
	.globl	parse_fn_into, parse_clos_into, parse_loop_into
parse_fn_into:
	movl	$0, df_n(%rip)
	movl	$0, df_fn(%rip)
	movl	$0, df_loop(%rip)
	movl	$0, df_in(%rip)
	movl	$0, df_np(%rip)
	movl	$0, df_id(%rip)
	jmp	parse_block_into
parse_clos_into:
	pushq	df_fn(%rip)
	pushq	df_loop(%rip)			/* and df_in */
	subq	$8, %rsp
	movl	df_n(%rip), %eax
	movl	%eax, df_fn(%rip)
	movl	%eax, df_loop(%rip)
	movl	$0, df_in(%rip)
	call	parse_block_into
	addq	$8, %rsp
	popq	%rcx
	popq	%rax
	movq	%rcx, df_loop(%rip)
	movl	%eax, df_fn(%rip)
	ret
parse_loop_into:
	movl	df_loop(%rip), %eax
	pushq	%rax
	movl	df_n(%rip), %eax
	movl	%eax, df_loop(%rip)
	call	parse_block_into
	popq	%rax
	movl	%eax, df_loop(%rip)
	ret

/* does a defer begin here: the word, and then a name or a { ? The statement goes to rdi, that does nothing > eax 1 it was one */
	.globl	df_is
	.type	df_is, @function
df_is:
	pushq	%rbx
	pushq	%rbp
	subq	$136, %rsp
	movq	%rdi, %rbx
	movslq	tp(%rip), %rax
	shlq	$5, %rax
	addq	toks(%rip), %rax
	xorl	%ecx, %ecx
	cmpl	$1, (%rax)
	jne	0f
	movq	8(%rax), %rdi
	leaq	df_word(%rip), %rsi
	call	qcmp
	movl	%eax, %ecx
	xorl	%eax, %eax
	testl	%ecx, %ecx
	jne	9f
	movslq	tp(%rip), %rax
	incq	%rax
	movq	%rax, %rbp
	shlq	$5, %rax
	addq	toks(%rip), %rax
	movl	(%rax), %ecx
	movl	24(%rax), %edx
	xorl	%eax, %eax
	cmpl	$6, %ecx
	je	1f
	cmpl	$1, %ecx
	jne	9f
1:	andl	$0xfffff, %edx
	movl	%edx, df_line(%rip)
	cmpl	$DEFS, df_n(%rip)
	jae	df_toomany
	movl	%ebp, tp(%rip)
	movslq	df_n(%rip), %rcx		/* once to see that it can be read, and where it ends */
	leaq	df_tok(%rip), %rax
	movl	%ebp, (%rax,%rcx,8)
	incl	df_n(%rip)
	movq	%rsp, %rdi
	call	df_read
	movslq	df_n(%rip), %rcx
	leaq	df_tok(%rip), %rax
	movl	tp(%rip), %edx
	movl	%edx, 4-8(%rax,%rcx,8)
	movq	%rbx, %rdi
	movl	$16, %ecx
	xorl	%eax, %eax
	rep stosq
	call	df_true
	movq	%rax, 16(%rbx)
	movl	$1, %eax
	jmp	9f
0:	xorl	%eax, %eax
9:	addq	$136, %rsp
	popq	%rbp
	popq	%rbx
	ret

/* what a defer has, that is at tp, to the 128 bytes rdi: a statement, or `?true{ .. }` */
	.type	df_read, @function
df_read:
	pushq	%rbx
	pushq	%rbp
	pushq	df_loop(%rip)
	movq	%rsp, %rbp
	andq	$-16, %rsp
	movq	%rdi, %rbx
	movl	$-1, df_loop(%rip)
	incl	df_in(%rip)
	movslq	tp(%rip), %rax
	shlq	$5, %rax
	addq	toks(%rip), %rax
	cmpl	$6, (%rax)
	je	1f
	call	parse_stmt_at
	jmp	9f
1:	movl	$16, %ecx
	xorl	%eax, %eax
	rep stosq
	movl	$4, (%rbx)
	call	df_true
	movq	%rax, 24(%rbx)
	leaq	32(%rbx), %rdi
	leaq	40(%rbx), %rsi
	call	parse_block_into
9:	movq	%rbp, %rsp
	popq	%rax
	movq	%rax, df_loop(%rip)
	popq	%rbp
	popq	%rbx
	ret

/* a new expression of the kind edi > rax. true  rdi the variable of that name */
df_node:
	pushq	%rdi
	call	surf_zero
	popq	%rdi
	movl	%edi, (%rax)
	ret
df_true:
	pushq	%rbx
	movl	$8, %edi
	call	df_node
	movl	$3, 4(%rax)
	movq	$1, 8(%rax)
	popq	%rbx
	ret
df_var:
	pushq	%rdi
	movl	$2, %edi
	call	df_node
	popq	%rdi
	movq	%rdi, 16(%rax)
	ret

/* one more statement that goes before: the 128 bytes rsi */
df_push:
	movslq	df_np(%rip), %rax
	cmpl	$PRES, %eax
	jae	df_toomany
	incl	df_np(%rip)
	shlq	$7, %rax
	leaq	df_pre(%rip), %rdi
	addq	%rax, %rdi
	movl	$16, %ecx
	rep movsq
	ret
/* `rdi:=rsi` goes before */
df_set:
	subq	$136, %rsp
	movq	%rdi, %rdx
	movq	%rsp, %rdi
	movl	$16, %ecx
	xorl	%eax, %eax
	rep stosq
	movl	$1, (%rsp)
	movl	df_line(%rip), %eax
	movl	%eax, 4(%rsp)
	movq	%rdx, 8(%rsp)
	movq	%rsi, 16(%rsp)
	movq	%rsp, %rsi
	call	df_push
	addq	$136, %rsp
	ret

/* the expression at the place rdi goes to a name of its own, that begins with rsi, and is that name there */
	.type	df_temp, @function
df_temp:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r13
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, %r12
	movq	%rax, %rdi
1:	movb	(%r13), %al			/* its name, and a number */
	testb	%al, %al
	je	2f
	movb	%al, (%rdi)
	incq	%r13
	incq	%rdi
	jmp	1b
2:	incl	df_id(%rip)
	movl	df_id(%rip), %eax
	xorl	%esi, %esi
	movl	$10, %ecx
3:	xorl	%edx, %edx
	divl	%ecx
	addl	$'0', %edx
	pushq	%rdx
	incl	%esi
	testl	%eax, %eax
	jne	3b
4:	popq	%rax
	movb	%al, (%rdi)
	incq	%rdi
	decl	%esi
	jne	4b
	movb	$0, (%rdi)
	movq	%r12, %rdi
	movq	(%rbx), %rsi
	call	df_set
	movq	%r12, %rdi
	call	df_var
	movq	%rax, (%rbx)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the place of what is in the expression rdi, number esi, in the order in which it is worked out > rax, 0 there is no more. A closure is worked out later */
df_kid:
	movl	(%rdi), %ecx
	xorl	%eax, %eax
	cmpl	$3, %ecx
	je	3f
	cmpl	$10, %ecx
	je	3f
	cmpl	$7, %ecx
	je	7f
	cmpl	$4, %ecx
	je	4f
	cmpl	$5, %ecx
	je	4f
	cmpl	$13, %ecx
	je	5f
	cmpl	$11, %ecx
	je	1f
	cmpl	$15, %ecx
	jne	9f
1:	testl	%esi, %esi
	jne	9f
	leaq	48(%rdi), %rax
	ret
5:	testl	%esi, %esi
	je	1b
	decl	%esi
3:	cmpl	40(%rdi), %esi
	jge	9f
	movq	32(%rdi), %rax
	jmp	8f
7:	cmpl	80(%rdi), %esi
	jge	9f
	movq	72(%rdi), %rax
8:	movslq	%esi, %rcx
	leaq	(%rax,%rcx,8), %rax
	ret
4:	cmpl	$1, %esi
	ja	9f
	leaq	48(%rdi), %rax
	je	41f
	ret
41:	addq	$8, %rax
9:	ret

/* is there a ? in the expression rdi? > eax */
	.type	df_has, @function
df_has:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	9f
	movl	$1, %eax
	cmpl	$15, (%rdi)
	je	9f
	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movq	%rdi, %rbx
	xorl	%ebp, %ebp
1:	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	df_kid
	testq	%rax, %rax
	je	8f
	movq	(%rax), %rdi
	call	df_has
	testl	%eax, %eax
	jne	8f
	incl	%ebp
	jmp	1b
8:	testq	%rax, %rax
	setne	%al
	movzbl	%al, %eax
	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
9:	ret

/* does the expression rdi nothing that somebody can see, and is it the same later? > eax */
	.type	df_still, @function
df_still:
	movl	(%rdi), %ecx
	movl	$1, %eax
	cmpl	$15, %ecx
	ja	8f
	movl	$1<<0|1<<1|1<<2|1<<8|1<<9|1<<12, %edx
	btl	%ecx, %edx
	jc	9f
	cmpl	$3, %ecx			/* Some(x), Ok(x), Dot(x) */
	jne	1f
	movq	24(%rdi), %rdx
	movzbl	(%rdx), %edx
	subl	$'A', %edx
	cmpl	$25, %edx
	ja	8f
	jmp	3f
1:	cmpl	$15, %ecx			/* defer 1? was looked at before */
	jne	2f
	movq	48(%rdi), %rdx
	cmpl	$2, (%rdx)
	jne	8f
	ret
2:	cmpl	$4, %ecx			/* -1, that is 0-1 */
	jne	21f
	movq	48(%rdi), %rdx
	cmpl	$0, (%rdx)
	jne	8f
	movq	56(%rdi), %rdx
	cmpl	$0, (%rdx)
	jne	8f
	ret
21:	movl	$1<<7|1<<10|1<<11, %edx
	btl	%ecx, %edx
	jnc	8f
3:	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movq	%rdi, %rbx
	xorl	%ebp, %ebp
4:	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	df_kid
	testq	%rax, %rax
	je	5f
	movq	(%rax), %rdi
	call	df_still
	testl	%eax, %eax
	je	6f
	incl	%ebp
	jmp	4b
5:	movl	$1, %eax
6:	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
	ret
8:	xorl	%eax, %eax
9:	ret

/* the expression at the place rdi, that has a ? in it: all that has to be before goes before */
	.type	df_walk, @function
df_walk:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$152, %rsp
	movq	(%rdi), %rbx
	movl	(%rbx), %eax
	cmpl	$15, %eax
	jne	3f
	movq	48(%rbx), %rdi			/* e? */
	call	df_has
	testl	%eax, %eax
	je	1f
	leaq	48(%rbx), %rdi
	call	df_walk
1:	movq	48(%rbx), %rax
	cmpl	$2, (%rax)
	je	2f
	leaq	48(%rbx), %rdi
	leaq	df_name(%rip), %rsi
	call	df_temp
2:	movl	df_np(%rip), %r12d		/* ?defer?(it){ .. } */
	movl	df_fn(%rip), %edi
	call	df_clean
	movl	df_np(%rip), %r13d
	subl	%r12d, %r13d
	movl	%r12d, df_np(%rip)
	movslq	%r13d, %rdi
	shlq	$7, %rdi
	call	al_aalloc
	movq	%rax, %rbp
	movq	%rax, %rdi
	movslq	%r12d, %rsi
	shlq	$7, %rsi
	leaq	df_pre(%rip), %rax
	addq	%rax, %rsi
	movslq	%r13d, %rcx
	shlq	$4, %rcx
	rep movsq
	movq	%rsp, %rdi
	movl	$16, %ecx
	xorl	%eax, %eax
	rep stosq
	movl	$4, (%rsp)
	movl	df_line(%rip), %eax
	movl	%eax, 4(%rsp)
	movq	%rbp, 32(%rsp)
	movl	%r13d, 40(%rsp)
	movl	$3, %edi
	call	df_node
	movq	%rax, 24(%rsp)
	movq	%rax, %r12
	leaq	df_asks(%rip), %rax
	movq	%rax, 24(%r12)
	movl	$1, 40(%r12)
	movl	$8, %edi
	call	al_aalloc
	movq	%rax, 32(%r12)
	movq	%rax, %r13
	movq	48(%rbx), %rax
	movq	16(%rax), %rdi
	call	df_var
	movq	%rax, (%r13)
	movq	%rsp, %rsi
	call	df_push
	jmp	9f
3:	cmpb	$'&', 64(%rbx)			/* a and b?: b is not always worked out */
	je	31f
	cmpb	$'|', 64(%rbx)
	jne	4f
31:	cmpl	$4, %eax
	je	32f
	cmpl	$5, %eax
	jne	4f
32:	movq	56(%rbx), %rdi
	call	df_has
	testl	%eax, %eax
	jne	df_notthere
4:	xorl	%ebp, %ebp			/* the last one with a ? */
	movl	$-1, %r12d
5:	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	df_kid
	testq	%rax, %rax
	je	6f
	movq	(%rax), %rdi
	call	df_has
	testl	%eax, %eax
	cmovne	%ebp, %r12d
	incl	%ebp
	jmp	5b
6:	xorl	%ebp, %ebp
7:	cmpl	%r12d, %ebp
	jg	9f
	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	df_kid
	movq	%rax, %r13
	movq	(%rax), %rdi
	call	df_has
	testl	%eax, %eax
	je	8f
	movq	%r13, %rdi
	call	df_walk
8:	cmpl	%r12d, %ebp
	je	9f
	incl	%ebp
	movq	(%r13), %rdi
	call	df_still
	testl	%eax, %eax
	jne	7b
	movq	%r13, %rdi
	leaq	df_name(%rip), %rsi
	call	df_temp
	jmp	7b
9:	addq	$152, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the expression at the place rdi, that may be 0, is worked out once, before the statement does anything else */
df_hoist:
	pushq	%rbx
	movq	%rdi, %rbx
	movq	(%rdi), %rdi
	call	df_has
	testl	%eax, %eax
	je	9f
	cmpl	$0, df_in(%rip)
	jne	df_leaves
	movq	%rbx, %rdi
	call	df_walk
9:	popq	%rbx
	ret

/* what the defers from the number edi on have, the last one first, goes before */
	.type	df_clean, @function
df_clean:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$136, %rsp
	movl	%edi, %r12d
	movl	tp(%rip), %r13d
	movl	df_n(%rip), %ebp
	movl	df_line(%rip), %ebx
1:	decl	%ebp
	cmpl	%r12d, %ebp
	jl	2f
	movslq	%ebp, %rax
	leaq	df_tok(%rip), %rcx
	movl	(%rcx,%rax,8), %eax
	movl	%eax, tp(%rip)
	movq	%rsp, %rdi
	call	df_read
	cmpl	$0, 4(%rsp)			/* { .. } has no line yet */
	jne	11f
	movl	%ebx, 4(%rsp)
11:	movq	%rsp, %rsi
	call	df_push
	jmp	1b
2:	movl	%r13d, tp(%rip)
	movl	%ebx, df_line(%rip)
	addq	$136, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* does what a defer has give a value to a name of the expression rdi? > eax */
	.type	df_dirty, @function
df_dirty:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movq	%rdi, %rbx
	cmpl	$2, (%rdi)
	jne	4f
	movslq	df_fn(%rip), %rbp
1:	cmpl	df_n(%rip), %ebp
	jge	8f
	leaq	df_tok(%rip), %rcx
	movslq	(%rcx,%rbp,8), %r12
2:	leaq	df_tok(%rip), %rcx
	cmpl	4(%rcx,%rbp,8), %r12d
	jge	3f
	movq	%r12, %rax
	shlq	$5, %rax
	addq	toks(%rip), %rax
	incq	%r12
	cmpl	$1, (%rax)
	jne	2b
	movl	32(%rax), %ecx			/* := and = */
	subl	$27, %ecx
	cmpl	$1, %ecx
	ja	2b
	movq	8(%rax), %rdi
	movq	16(%rbx), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2b
	jmp	7f
3:	incq	%rbp
	jmp	1b
4:	xorl	%ebp, %ebp
5:	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	df_kid
	testq	%rax, %rax
	je	8f
	movq	(%rax), %rdi
	call	df_dirty
	testl	%eax, %eax
	jne	7f
	incl	%ebp
	jmp	5b
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the statement rdi was read: what a defer has to do before it goes before */
	.globl	df_after
	.type	df_after, @function
df_after:
	movl	df_n(%rip), %eax
	subl	df_fn(%rip), %eax
	orl	df_in(%rip), %eax
	jne	1f
	ret
1:	pushq	%rbx
	movq	%rdi, %rbx
	movl	4(%rbx), %eax
	movl	%eax, df_line(%rip)
	movl	(%rbx), %eax
	cmpl	$3, %eax
	je	3f
	cmpl	$8, %eax
	je	8f
	cmpl	$9, %eax
	je	8f
	cmpl	$5, %eax
	je	5f
	leaq	16(%rbx), %rdi
	call	df_hoist
	leaq	24(%rbx), %rdi
	call	df_hoist
	leaq	120(%rbx), %rdi
	call	df_hoist
	jmp	9f
5:	movq	24(%rbx), %rdi			/* the condition of a loop is worked out each time */
	call	df_has
	testl	%eax, %eax
	jne	df_notthere
	jmp	9f
8:	movl	df_loop(%rip), %edi		/* those that the loop has */
	testl	%edi, %edi
	js	df_leaves
	call	df_clean
	jmp	9f
3:	cmpl	$0, df_in(%rip)
	jne	df_leaves
	leaq	16(%rbx), %rdi
	call	df_hoist
	movq	16(%rbx), %rdi
	call	df_still
	testl	%eax, %eax
	je	31f
	movq	16(%rbx), %rdi
	call	df_dirty
	testl	%eax, %eax
	je	32f
31:	leaq	16(%rbx), %rdi
	leaq	df_given(%rip), %rsi
	call	df_temp
32:	movl	df_fn(%rip), %edi
	call	df_clean
9:	popq	%rbx
	ret

/* the statement number esi of rdi, that has room for edx, comes after the ones that wait from the number ecx on > rax where they are now, edx their room,
 * ecx how many more */
	.globl	df_spread
	.type	df_spread, @function
df_spread:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movslq	%esi, %rbp
	movl	%edx, %r12d
	movslq	%ecx, %r13
	movslq	df_np(%rip), %r14
	subq	%r13, %r14
	leal	(%rbp,%r14), %eax
	cmpl	%r12d, %eax
	jl	2f
1:	addl	%r12d, %r12d
	cmpl	%r12d, %eax
	jge	1b
	movq	%rbx, %rdi
	movl	%r12d, %esi
	shlq	$7, %rsi
	call	fe_realloc
	movq	%rax, %rbx
2:	shlq	$7, %rbp
	addq	%rbx, %rbp
	movq	%rbp, %rsi
	movq	%r14, %rdi
	shlq	$7, %rdi
	addq	%rbp, %rdi
	movl	$16, %ecx
	rep movsq
	movq	%rbp, %rdi
	movq	%r13, %rsi
	shlq	$7, %rsi
	leaq	df_pre(%rip), %rax
	addq	%rax, %rsi
	movq	%r14, %rcx
	shlq	$4, %rcx
	rep movsq
	movl	%r13d, df_np(%rip)
	movq	%rbx, %rax
	movl	%r12d, %edx
	movl	%r14d, %ecx
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* does nobody go on after the statement rdi? > eax */
	.type	df_gone, @function
df_gone:
	movl	(%rdi), %ecx
	movl	$1, %eax
	cmpl	$3, %ecx
	je	9f
	cmpl	$8, %ecx
	je	9f
	cmpl	$9, %ecx
	je	9f
	xorl	%eax, %eax
	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movq	%rdi, %rbx
	cmpl	$6, %ecx
	je	2f
	cmpl	$4, %ecx
	jne	8f
	movslq	40(%rbx), %rcx
	movq	32(%rbx), %rdi
	call	1f
	testl	%eax, %eax
	je	8f
	movslq	56(%rbx), %rcx
	movq	48(%rbx), %rdi
	call	1f
8:	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
9:	ret
1:	xorl	%eax, %eax			/* the last one of the rcx at rdi */
	testq	%rcx, %rcx
	jle	9b
	decq	%rcx
	shlq	$7, %rcx
	addq	%rcx, %rdi
	jmp	df_gone
2:	movslq	104(%rbx), %rbp			/* each case of a # */
	testq	%rbp, %rbp
	je	8b
3:	decq	%rbp
	movl	$1, %eax
	js	8b
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	movq	96(%rbx), %rax
	movslq	(%rax,%rbp,4), %rcx
	call	1b
	testl	%eax, %eax
	jne	3b
	jmp	8b

/* a block ends: rdi its statements, the last one is number esi, edx their room, ecx how many defers there were before it > as df_spread */
	.globl	df_end
	.type	df_end, @function
df_end:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movslq	%esi, %rbp
	movl	%edx, %r12d
	movl	%ecx, %r13d
	xorl	%r14d, %r14d
	movq	%rbp, %rdi
	shlq	$7, %rdi
	addq	%rbx, %rdi
	movl	4(%rdi), %eax
	movl	%eax, df_line(%rip)
	call	df_gone
	testl	%eax, %eax
	jne	9f
	movl	df_np(%rip), %r14d
	movl	%r13d, %edi
	call	df_clean
	xorl	%edi, %edi			/* and what it has is not what a function gives */
	call	df_node
	movl	$1, 4(%rax)
	movq	%rax, %rsi
	leaq	df_over(%rip), %rdi
	call	df_set
	movl	%r14d, %ecx
	movl	df_np(%rip), %r14d
	subl	%ecx, %r14d
	movl	%ecx, df_np(%rip)
	leal	1(%rbp,%r14), %eax
	cmpl	%r12d, %eax
	jl	2f
1:	addl	%r12d, %r12d
	cmpl	%r12d, %eax
	jge	1b
	movq	%rbx, %rdi
	movl	%r12d, %esi
	shlq	$7, %rsi
	call	fe_realloc
	movq	%rax, %rbx
2:	leaq	1(%rbp), %rdi
	shlq	$7, %rdi
	addq	%rbx, %rdi
	movslq	df_np(%rip), %rsi
	shlq	$7, %rsi
	leaq	df_pre(%rip), %rax
	addq	%rax, %rsi
	movslq	%r14d, %rcx
	shlq	$4, %rcx
	rep movsq
9:	movl	%r13d, df_n(%rip)
	movq	%rbx, %rax
	movl	%r12d, %edx
	movl	%r14d, %ecx
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* a case of a # with one statement and no { }: it is a block too > rax its statements, ecx how many */
	.globl	df_one
	.type	df_one, @function
df_one:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	df_n(%rip), %r12d
	movl	df_np(%rip), %r13d
	xorl	%edi, %edi
	movl	$128*4, %esi
	call	fe_realloc
	movq	%rax, %rbx
	movl	$4, %ebp
	xorl	%r14d, %r14d
	movq	%rax, %rdi
	call	parse_stmt_at
	cmpl	df_np(%rip), %r13d
	je	1f
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movl	%ebp, %edx
	movl	%r13d, %ecx
	call	df_spread
	movq	%rax, %rbx
	movl	%edx, %ebp
	movl	%ecx, %r14d
1:	cmpl	df_n(%rip), %r12d
	je	2f
	movq	%rbx, %rdi
	movl	%r14d, %esi
	movl	%ebp, %edx
	movl	%r12d, %ecx
	call	df_end
	movq	%rax, %rbx
	addl	%ecx, %r14d
2:	incl	%r14d
	movslq	%r14d, %rdi
	shlq	$7, %rdi
	call	aalloc
	movq	%rax, %rbp
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movslq	%r14d, %rcx
	shlq	$4, %rcx
	rep movsq
	movq	%rbx, %rdi
	call	fe_free
	movq	%rbp, %rax
	movl	%r14d, %ecx
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

df_leaves:
	leaq	df_e1(%rip), %rdi
	jmp	1f
df_notthere:
	leaq	df_e2(%rip), %rdi
	jmp	1f
df_toomany:
	leaq	df_e3(%rip), %rdi
1:	movl	df_line(%rip), %esi
	andl	$0xfffff, %esi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	al_die
	.section .rodata
df_word: .string "defer"
df_name: .string "defer "
df_given: .string "defer ^"
df_over: .string "defer end"
	.globl	df_asks
df_asks: .string "defer?"
df_e1:	.string "line %d: E336: what a `defer` has ends by itself: a `^`, a `?`, and a `break` or a `continue` of a loop out of it, do not go there"
df_e2:	.string "line %d: E336: a `defer` came before, and this `?` is not worked out once: give it a name in a line of its own, x:=f()?"
df_e3:	.string "line %d: E336: there are too many `defer` one after another: 64 is the limit"
	.text
