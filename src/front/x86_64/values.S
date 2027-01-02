/* values.S — what a module remembers: v/seen:I=0 (#1203).
 *
 * All of it is done on the pieces of the file, before they are read, so that who reads, checks and runs a program finds only what it knows already:
 *
 *   v/seen:I=0        f/`v/seen`()>I{^0}                 a function that other modules cannot see, and that gives the first value
 *                     f/`seen=`(seen:I)>I{^seen}     what it takes, looked at as what any function takes
 *   seen              `v//get`(N,`v/seen`())              the value of the place N; the first time, what that function gives
 *   seen=x            a call to `v//put`(N,`seen=`(x),`v/seen`())  mv_stmt, when the line was read: the piece has the name with its N before it
 *
 * Who reads it or changes it says so in its head: /state. Who calls that function does not, as with /ffi: what a module remembers is its own matter.
 *
 * No name of a program has a `/`, so that nobody writes those. A name is of the whole file: a parameter or a variable with the same one is an
 * error, because who reads `seen` has to know which one it is.
 */
	.section	.note.GNU-stack,"",@progbits
	.set	MV_MAX, 4096			/* values of all the modules of a program */
	.set	MV_ROW, 24			/* 0 its name, 8 the one with v/ and its N at -8 and the one with = at -16, 16 the line */
	.text

/* rdi a name, rsi how many > ZF and rax the row of a value of this file, or 0 */
	.type	mv_find, @function
mv_find:
	movq	mv_rows(%rip), %rax
	movl	mv_n(%rip), %ecx
1:	decl	%ecx
	js	8f
	movq	(%rax), %rsi
	xorl	%edx, %edx
2:	movb	(%rdi,%rdx), %r8b
	cmpb	(%rsi,%rdx), %r8b
	jne	3f
	incq	%rdx
	testb	%r8b, %r8b
	jne	2b
	ret
3:	addq	$MV_ROW, %rax
	jmp	1b
8:	xorl	%eax, %eax
	ret

/* the pieces of a file, when it has a v/: others in their place */
	.globl	mv_all
	.type	mv_all, @function
mv_all:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$40, %rsp
	movl	$0, mv_n(%rip)
	movq	$0, mv_rows(%rip)
	xorl	%ebp, %ebp			/* how deep */
	movq	toks(%rip), %rbx
	movl	tok_n(%rip), %r12d
	xorl	%r13d, %r13d			/* how many there are */
1:	decl	%r12d
	js	3f
	movl	(%rbx), %eax
	call	mv_deep
	testl	%ebp, %ebp
	jne	2f
	call	mv_is
	jne	2f
	incl	%r13d
2:	addq	$32, %rbx
	jmp	1b
3:	testl	%r13d, %r13d
	je	9f
	imull	$MV_ROW, %r13d, %edi
	call	al_aalloc
	movq	%rax, mv_rows(%rip)
	xorl	%ebp, %ebp
	movq	toks(%rip), %rbx
	movl	tok_n(%rip), %r12d
4:	decl	%r12d
	js	6f
	movl	(%rbx), %eax
	call	mv_deep
	testl	%ebp, %ebp
	jne	5f
	call	mv_is
	jne	5f
	call	mv_row
5:	addq	$32, %rbx
	jmp	4b
6:	movl	tok_n(%rip), %r12d		/* how much room: one that is read is 8 pieces, and one that is made 6 more */
	movq	toks(%rip), %rbx
	movl	%r12d, %r13d
61:	decl	%r12d
	js	63f
	cmpl	$1, (%rbx)
	jne	62f
	movq	8(%rbx), %rdi
	call	mv_find
	testq	%rax, %rax
	je	62f
	addl	$8, %r13d
62:	addq	$32, %rbx
	jmp	61b
63:	movq	toks(%rip), %rbx		/* each one knows which it was: what is said of a mistake is of the text (syntax.S) */
	xorl	%eax, %eax
64:	movl	%eax, 28(%rbx)
	addq	$32, %rbx
	incl	%eax
	cmpl	tok_n(%rip), %eax
	jb	64b
	movl	tok_n(%rip), %eax		/* a type is there three times */
	leal	(%r13,%rax,2), %edi
	imull	$24, mv_n(%rip), %eax
	leal	1(%rdi,%rax), %edi
	movq	%rdi, %rsi
	shlq	$5, %rsi
	xorl	%edi, %edi
	call	fe_realloc			/* as lex_all does: who reads a module frees them */
	movq	%rax, (%rsp)			/* the new ones */
	movq	%rax, %r15
	movq	toks(%rip), %rbx
	xorl	%ebp, %ebp
	movl	$0, 8(%rsp)			/* between the | | of a closure */
	movl	$0, 12(%rsp)			/* in the first value of one: 1, and its line */
7:	movl	(%rbx), %eax
	testl	%eax, %eax			/* the end */
	je	8f
	cmpl	$0, 12(%rsp)
	je	71f
	testl	%ebp, %ebp
	jne	71f
	movl	24(%rbx), %ecx
	cmpl	12(%rsp), %ecx
	je	71f
	call	mv_shut
	movl	$0, 12(%rsp)
	movl	(%rbx), %eax
71:	call	mv_deep
	movl	(%rbx), %eax
	cmpl	$37, %eax
	jne	72f
	xorl	$1, 8(%rsp)
72:	cmpl	$1, %eax
	jne	75f
	testl	%ebp, %ebp
	jne	73f
	cmpl	$0, 12(%rsp)
	jne	73f
	call	mv_is
	jne	74f
	call	mv_open				/* v/seen:I= */
	movl	-8(%rbx), %eax			/* the line of its = */
	movl	%eax, 12(%rsp)
	jmp	7b
74:	movq	8(%rbx), %rdi			/* f/seen(..) */
	cmpl	$33, -32(%rbx)
	jne	75f
	cmpl	$4, 32(%rbx)
	jne	75f
	call	mv_find
	testq	%rax, %rax
	jne	mv_twice
	jmp	75f
73:	movq	8(%rbx), %rdi
	call	mv_find
	testq	%rax, %rax
	je	75f
	movq	%rax, %r14
	cmpl	$13, -32(%rbx)			/* x.seen is of x */
	je	75f
	cmpl	$0, 8(%rsp)
	jne	mv_here
	movl	32(%rbx), %ecx
	cmpl	$28, %ecx			/* seen:=1 */
	je	mv_here
	cmpl	$19, %ecx
	jne	731f
	cmpl	$18, -32(%rbx)			/* %seen~xs */
	je	mv_here
731:	cmpl	$11, %ecx			/* seen:I of a function, or seen:1 of a record */
	jne	732f
	call	mv_out
	cmpl	$5, %eax
	je	mv_here
	jmp	75f
732:	cmpl	$27, %ecx
	jne	733f
	movl	$1, (%r15)			/* seen=x */
	movq	8(%r14), %rax
	movq	%rax, 8(%r15)
	movups	16(%rbx), %xmm0
	movups	%xmm0, 16(%r15)
	addq	$32, %r15
	jmp	76f
733:	cmpl	$20, %ecx			/* seen>{ of a match */
	jne	734f
	cmpl	$6, 64(%rbx)
	je	mv_here
734:	movl	-32(%rbx), %eax			/* Some(seen)>{  P{x:seen}>{ */
	cmpl	$4, %eax
	je	735f
	cmpl	$10, %eax
	je	735f
	cmpl	$11, %eax
	jne	736f
735:	call	mv_out
	cmpl	$20, 32(%rdx)
	jne	736f
	cmpl	$6, 64(%rdx)
	je	mv_here
736:	movq	8(%r14), %r14			/* it is read */
	movl	$1, %eax
	leaq	mv_get(%rip), %rcx
	call	mv_one
	movl	$4, %eax
	call	mv_one
	movl	$2, %eax
	movq	-8(%r14), %rcx
	call	mv_one
	movq	%rcx, -16(%r15)
	movl	$10, %eax
	call	mv_one
	movl	$1, %eax
	movq	%r14, %rcx
	call	mv_one
	movl	$4, %eax
	call	mv_one
	movl	$5, %eax
	call	mv_one
	movl	$5, %eax
	call	mv_one
	jmp	76f
75:	movdqu	(%rbx), %xmm0
	movdqu	16(%rbx), %xmm1
	movups	%xmm0, (%r15)
	movups	%xmm1, 16(%r15)
	addq	$32, %r15
76:	addq	$32, %rbx
	jmp	7b
8:	cmpl	$0, 12(%rsp)
	je	81f
	call	mv_shut
81:	movdqu	(%rbx), %xmm0
	movdqu	16(%rbx), %xmm1
	movups	%xmm0, (%r15)
	movups	%xmm1, 16(%r15)
	movq	(%rsp), %rax
	subq	%rax, %r15
	shrq	$5, %r15
	incl	%r15d
	movq	syn_last(%rip), %rcx
	movq	toks(%rip), %rdx
	movq	%rdx, 24(%rcx)
	movl	tok_n(%rip), %edx
	movq	%rdx, 32(%rcx)
	movq	%rax, 8(%rcx)
	movq	%rax, toks(%rip)
	movl	%r15d, tok_n(%rip)
9:	addq	$40, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	mv_all, .-mv_all

/* eax the kind of a piece: ebp is how deep after it */
mv_deep:
	cmpl	$4, %eax
	jb	2f
	cmpl	$9, %eax
	ja	2f
	testb	$1, %al				/* 4 ( 5 ) 6 { 7 } 8 [ 9 ] */
	jne	1f
	incl	%ebp
	ret
1:	decl	%ebp
2:	ret
/* is rbx the v of v/name? > ZF. Another thing after the name than a type and a first value is said */
mv_is:
	cmpl	$1, (%rbx)
	jne	9f
	cmpl	$33, 32(%rbx)
	jne	9f
	cmpl	$1, 64(%rbx)
	jne	9f
	movq	8(%rbx), %rax
	cmpw	$'v', (%rax)
9:	ret
/* how the brackets that rbx is in end: eax the kind, rdx the piece */
mv_out:
	xorl	%ecx, %ecx
	movq	%rbx, %rdx
1:	addq	$32, %rdx
	movl	(%rdx), %eax
	testl	%eax, %eax
	je	9f
	cmpl	$4, %eax
	jb	1b
	cmpl	$9, %eax
	ja	1b
	testb	$1, %al
	jne	2f
	incl	%ecx
	jmp	1b
2:	decl	%ecx
	jns	1b
9:	ret
/* one more piece, of the kind eax and with the text rcx, in the place of rbx */
mv_one:
	movl	%eax, (%r15)
	movl	4(%rbx), %eax
	movl	%eax, 4(%r15)
	movq	%rcx, 8(%r15)
	movdqu	16(%rbx), %xmm0
	movups	%xmm0, 16(%r15)
	addq	$32, %r15
	ret
/* v/seen:I= at rbx: f/`seen=`(seen:I)>I{^seen} f/`v/seen`()>I{^ . rbx is after it */
mv_open:
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	64+8(%rbx), %r12
	movq	%r12, %rdi
	call	mv_find
	movq	8(%rax), %r14
	movq	-16(%r14), %r13
	call	9f
	movl	$1, %eax
	movq	%r12, %rcx
	call	mv_one
	movl	$11, %eax
	call	mv_one
	call	5f
	movl	$6, %eax
	call	mv_one
	movl	$17, %eax
	call	mv_one
	movl	$1, %eax
	movq	%r12, %rcx
	call	mv_one
	movl	$7, %eax
	call	mv_one
	movq	%r14, %r13
	call	9f
	call	6f
	movl	$6, %eax
	call	mv_one
	movl	$17, %eax
	call	mv_one
	movq	mv_eq(%rip), %rbx
	addq	$32, %rbx
	addq	$8, %rsp
	popq	%r13
	popq	%r12
	ret
9:	subq	$8, %rsp			/* f / r13 ( */
	movl	$1, %eax
	leaq	mv_f(%rip), %rcx
	call	mv_one
	movl	$33, %eax
	call	mv_one
	movl	$1, %eax
	movq	%r13, %rcx
	call	mv_one
	movl	$4, %eax
	call	mv_one
	addq	$8, %rsp
	ret
5:	call	7f				/* I ) > I */
6:	subq	$8, %rsp
	movl	$5, %eax
	call	mv_one
	movl	$20, %eax
	call	mv_one
	addq	$8, %rsp
7:	leaq	128(%rbx), %rdx			/* its type, up to the = */
1:	cmpl	$27, (%rdx)
	je	2f
	movdqu	(%rdx), %xmm0
	movdqu	16(%rdx), %xmm1
	movups	%xmm0, (%r15)
	movups	%xmm1, 16(%r15)
	addq	$32, %r15
	addq	$32, %rdx
	jmp	1b
2:	movq	%rdx, mv_eq(%rip)
	ret
mv_shut:
	subq	$32, %rbx
	movl	$7, %eax
	call	mv_one
	addq	$32, %rbx
	ret
/* v/seen at rbx: its row */
mv_row:
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	64+8(%rbx), %rdi
	call	mv_find
	testq	%rax, %rax
	jne	7f
	leaq	96(%rbx), %rdx			/* a type and a first value, in its line */
	cmpl	$11, (%rdx)
	jne	8f
1:	addq	$32, %rdx
	movl	(%rdx), %eax
	testl	%eax, %eax
	je	8f
	movl	24(%rdx), %ecx
	cmpl	24(%rbx), %ecx
	jne	8f
	cmpl	$27, %eax
	jne	1b
	cmpl	$11, -32(%rdx)
	je	8f
	movl	56(%rdx), %ecx
	cmpl	24(%rbx), %ecx
	jne	8f
	cmpl	$0, 32(%rdx)
	je	8f
	movl	mv_last(%rip), %r13d
	cmpl	$MV_MAX, %r13d
	jae	6f
	incl	mv_last(%rip)
	movq	64+8(%rbx), %r12
	movq	%r12, %rdi
	call	strlen@PLT
	movq	%rax, %r14
	leaq	24(%rax,%rax), %rdi
	call	al_aalloc
	movq	%r13, 8(%rax)
	leaq	16(%rax), %rax
	leaq	3(%rax,%r14), %rdi		/* `seen=` is after it */
	movq	%rdi, -16(%rax)
	movq	%r12, %rsi
	movq	%r14, %rcx
	rep movsb
	movw	$'=', (%rdi)
	movw	$'v'|'/'<<8, (%rax)
	leaq	2(%rax), %rdi
	movq	%r12, %rsi
	leaq	1(%r14), %rcx
	rep movsb
	movl	mv_n(%rip), %ecx
	incl	mv_n(%rip)
	imulq	$MV_ROW, %rcx, %rcx
	addq	mv_rows(%rip), %rcx
	movq	%r12, (%rcx)
	movq	%rax, 8(%rcx)
	movl	24(%rbx), %eax
	movq	%rax, 16(%rcx)
	popq	%r14
	popq	%r13
	popq	%r12
	ret
6:	leaq	mv_many(%rip), %rdi
	movl	$MV_MAX, %edx
	jmp	9f
7:	addq	$64, %rbx
	jmp	mv_twice
8:	leaq	mv_how(%rip), %rdi
	movq	64+8(%rbx), %rdx
9:	movl	24(%rbx), %esi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	die
mv_here:
	movq	%r14, %rax
mv_twice:					/* rbx has the name of the row rax */
	movl	24(%rbx), %esi
	movq	(%rax), %rdx
	movq	16(%rax), %rcx
	leaq	mv_same(%rip), %rdi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	die

/* the line rdi was read: seen=x is a call */
	.globl	mv_stmt
	.type	mv_stmt, @function
mv_stmt:
	movq	8(%rdi), %rax
	testq	%rax, %rax
	je	9f
	cmpw	$'v'|'/'<<8, (%rax)
	jne	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rax, %r12
	movl	$24, %edi
	call	al_aalloc
	movq	%rax, %r13
	call	surf_zero			/* the place */
	movl	$1, 4(%rax)
	movq	-8(%r12), %rcx
	movq	%rcx, 8(%rax)
	movq	%rax, (%r13)
	call	surf_zero			/* what it gets */
	movl	$3, (%rax)
	movq	-16(%r12), %rcx
	movq	%rcx, 24(%rax)
	movq	%rax, 8(%r13)
	movl	$8, %edi
	call	al_aalloc
	movq	16(%rbx), %rcx
	movq	%rcx, (%rax)
	movq	8(%r13), %rcx
	movq	%rax, 32(%rcx)
	movl	$1, 40(%rcx)
	call	surf_zero			/* of which one */
	movl	$3, (%rax)
	movq	%r12, 24(%rax)
	movq	%rax, 16(%r13)
	call	surf_zero
	movl	$3, (%rax)
	leaq	mv_put(%rip), %rcx
	movq	%rcx, 24(%rax)
	movq	%r13, 32(%rax)
	movl	$3, 40(%rax)
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rax, 16(%rbx)
	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
	.size	mv_stmt, .-mv_stmt

/* rdi the name of a call > ZF: it is v//get or v//put, and not the first value of one */
	.globl	mv_call
mv_call:
	cmpw	$'v'|'/'<<8, (%rdi)
	jne	9f
	cmpb	$'/', 2(%rdi)
9:	ret

/* ---- while it runs: the place N, and the first value when nobody was there yet */
	.globl	h_v_get, h_v_put
h_v_get:
	subq	$56, %rsp
	movl	$2, %edi
	call	sp_need
	call	mv_place
	cmpb	$0, (%rcx)
	jne	1f
	movl	$1, %edi
	movq	%rsp, %rdx
	call	sp_eval
	call	mv_place
	movq	%rsp, %rsi
	call	mv_copy
	movb	$1, (%rcx)
1:	movq	%rax, %rsi
	movq	%r15, %rax
	call	mv_copy
	addq	$56, %rsp
	ret
h_v_put:
	subq	$56, %rsp
	movl	$3, %edi
	call	sp_need
	movl	$1, %edi
	movq	%rsp, %rdx
	call	sp_eval
	call	mv_place
	movq	%rsp, %rsi
	call	mv_copy
	movb	$1, (%rcx)
	movl	$0, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movq	$0, 32(%r15)
	addq	$56, %rsp
	ret
/* the same for the code of jit.S. rdi gets what is in the place esi > eax 1, or 0: nothing is there yet */
	.globl	nat_vget, nat_vset, nat_vput
nat_vget:
	movslq	%esi, %rcx
	leaq	mv_has(%rip), %rdx
	movzbl	(%rdx,%rcx), %r8d
	testl	%r8d, %r8d
	je	1f
	leaq	(%rcx,%rcx,4), %rcx
	leaq	mv_vals(%rip), %rsi
	leaq	(%rsi,%rcx,8), %rsi
	movq	%rdi, %rax
	call	mv_copy
1:	movl	%r8d, %eax
	ret
nat_vput:					/* the place edx gets rsi, and rdi nothing */
	pxor	%xmm0, %xmm0
	movups	%xmm0, (%rdi)
	movups	%xmm0, 16(%rdi)
	movq	$0, 32(%rdi)
nat_vset:					/* the place edx gets rsi */
	movslq	%edx, %rcx
	leaq	(%rcx,%rcx,4), %rax
	leaq	mv_vals(%rip), %rdx
	leaq	(%rdx,%rax,8), %rax
	leaq	mv_has(%rip), %rdx
	movb	$1, (%rdx,%rcx)
	jmp	mv_copy
/* the place that the first argument says: rax it, rcx whether it has something */
mv_place:
	movq	(%r13), %rax
	movq	8(%rax), %rcx
	leaq	(%rcx,%rcx,4), %rax
	leaq	mv_vals(%rip), %rdx
	leaq	(%rdx,%rax,8), %rax
	leaq	mv_has(%rip), %rdx
	addq	%rdx, %rcx
	ret
mv_copy:
	movdqu	(%rsi), %xmm0
	movdqu	16(%rsi), %xmm1
	movq	32(%rsi), %rdx
	movups	%xmm0, (%rax)
	movups	%xmm1, 16(%rax)
	movq	%rdx, 32(%rax)
	ret

	.globl	mv_vals, mv_has
	.local	mv_rows, mv_n
	.comm	mv_rows, 8, 8
	.comm	mv_n, 4, 4
	.local	mv_eq
	.comm	mv_eq, 8, 8
	.globl	mv_last
	.comm	mv_last, 4, 4
	.comm	mv_vals, 40*MV_MAX, 16		/* the collector looks for what is in use in all of this section */
	.comm	mv_has, MV_MAX, 16
	.section .rodata
	.globl	mv_get, mv_put
mv_f:	.string	"f"
	.globl	mv_some
mv_some: .string "what a module remembers"
mv_get:	.string	"v//get"
mv_put:	.string	"v//put"
mv_same: .string "line %d: E315: `%s` is already what this module remembers, at line %d: give this one another name"
mv_how:	.string	"line %d: a module remembers a value with its type and its first value, in one line: v/%s:I=0"
mv_many: .string "line %d: a program remembers up to %d values"
