/* `lyn --check`: does each name of a variable have a value where it is read (E311)? When nothing before that place gives it one, it is a mistake; when
 * only a block before it does, that may not be gone into, it is a warning. The program that runs asks the same there, in the code that jit.S makes: here it
 * is known without making any code, that nobody would use.
 *
 * All variables of a function are known first (vn_walk), in the order in which they come. Then its statements are gone through as they would run (vn_s), with
 * two things of each variable: is it sure that it has a value, and does something before give it one. Who has variables of its own, a loop or a case of a `#`,
 * hides those that are called the same, only inside. A closure sees those of who makes it, and it is run later: nothing is asked of them but that there is one.
 *
 * What is too big for the code of the machine (E518) is only known by making it, so that is done for the few functions that are near.
 */
	.section .note.GNU-stack,"",@progbits
	.set	NM, 8192				/* variables of a function and of the closures that it is in, at most */
	.set	NMH, 1024
	.set	NMF, 2046				/* one with more is for jit.S */
	.set	BIG, 20000				/* expressions and statements: a function, */
	.set	ALLBIG, 200000				/* and a program, that may have too much code */
	/* a variable, 32 bytes: */
	.set	V_NAME, 0
	.set	V_OF, 8					/* the loop, or the place in the pattern, that has it. 0 the function */
	.set	V_HASH, 16
	.set	V_NEXT, 20				/* the one before it with that hash, and one more */
	.set	V_IS, 24				/* it is seen here */
	.set	V_MADE, 25				/* 1 something before gives it a value  2 the warning was said */
	/* a function or a closure that is looked at, on the stack: */
	.set	R_BASE, 0
	.set	R_UP, 8
	.set	R_OWN, 16				/* the mistakes of a closure: first and last */
	.set	R_KIDS, 32				/* and those of the ones that it makes: the last one goes first, as jit.S makes them */
	.set	R_SIZE, 48

	.pushsection .bss.zz,"aw",@nobits
	.balign	64
vn_v:	.skip	32*NM
vn_sure: .skip	NM
vn_head: .skip	4*NMH
	.popsection
	.bss
	.balign	8
vn_r:	.skip	8				/* who is looked at now */
vn_f:	.skip	8				/* its function of the program */
vn_n:	.skip	4				/* how many variables there are */
vn_fn:	.skip	4				/* those of the function */
vn_line: .skip	4
vn_in:	.skip	4				/* in how many closures */
vn_dead: .skip	4				/* in a block whose condition is written and never true */
vn_many: .skip	4				/* expressions and statements of this function, */
vn_all_n: .skip	4				/* and of all */
	.text

/* the variable that is called rdi here > eax its number, -1 there is none. That of a loop or of a case goes first */
	.type	vn_find, @function
vn_find:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r12
	call	rk_hash
	movl	%eax, %r14d
	andl	$NMH-1, %eax
	leaq	vn_head(%rip), %rcx
	movl	(%rcx,%rax,4), %ebx
	movl	$-1, %r13d
	movq	vn_r(%rip), %r15
1:	decl	%ebx
	js	8f
2:	cmpl	R_BASE(%r15), %ebx
	jge	3f
	testl	%r13d, %r13d
	jns	8f
	movq	R_UP(%r15), %r15		/* who made this closure */
	jmp	2b
3:	movslq	%ebx, %rax
	shlq	$5, %rax
	leaq	vn_v(%rip), %rcx
	addq	%rcx, %rax
	movl	V_NEXT(%rax), %ebx
	cmpl	V_HASH(%rax), %r14d
	jne	1b
	cmpb	$0, V_IS(%rax)
	je	1b
	pushq	%rax
	pushq	%rax
	movq	V_NAME(%rax), %rdi
	cmpq	%r12, %rdi
	je	4f
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
4:	popq	%rcx
	popq	%rcx
	jne	1b
	leaq	vn_v(%rip), %rax
	subq	%rax, %rcx
	shrq	$5, %rcx
	movq	%rcx, %rdx
	shlq	$5, %rdx
	cmpq	$0, V_OF(%rax,%rdx)
	jne	5f
	testl	%r13d, %r13d
	jns	1b
	movl	%ecx, %r13d
	jmp	1b
5:	movl	%ecx, %r13d
8:	movl	%r13d, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* a new variable: rdi its name, rsi whose, edx is it seen > eax its number. There are never more than NM: vn_fits */
	.type	vn_add, @function
vn_add:
	pushq	%rbx
	movslq	vn_n(%rip), %rbx
	cmpl	$NM-1, %ebx
	jge	9f
	incl	vn_n(%rip)
	leaq	vn_sure(%rip), %rax
	movb	$0, (%rax,%rbx)
	shlq	$5, %rbx
	leaq	vn_v(%rip), %rax
	addq	%rax, %rbx
	movq	%rdi, V_NAME(%rbx)
	movq	%rsi, V_OF(%rbx)
	movl	%edx, V_IS(%rbx)
	call	rk_hash
	movl	%eax, V_HASH(%rbx)
	andl	$NMH-1, %eax
	leaq	vn_head(%rip), %rcx
	movl	(%rcx,%rax,4), %edx
	movl	%edx, V_NEXT(%rbx)
	leaq	vn_v(%rip), %rdx
	subq	%rdx, %rbx
	shrq	$5, %rbx
	leal	1(%rbx), %edx
	movl	%edx, (%rcx,%rax,4)
9:	movl	%ebx, %eax
	popq	%rbx
	ret
/* only edi variables are left */
vn_cut:
	movslq	vn_n(%rip), %rcx
	movl	%edi, vn_n(%rip)
	leaq	vn_head(%rip), %r8
	leaq	vn_v(%rip), %r9
1:	cmpl	%edi, %ecx
	jle	9f
	decq	%rcx
	movq	%rcx, %rax
	shlq	$5, %rax
	addq	%r9, %rax
	movl	V_HASH(%rax), %edx
	andl	$NMH-1, %edx
	movl	V_NEXT(%rax), %eax
	movl	%eax, (%r8,%rdx,4)
	jmp	1b
9:	ret
/* the variable called rsi that rdi has: a loop, or a place in a pattern > rax what is known of it, rcx its number */
vn_of:
	pushq	%rdi
	movq	%rsi, %rdi
	call	rk_hash
	popq	%rdi
	andl	$NMH-1, %eax
	leaq	vn_head(%rip), %rcx
	movl	(%rcx,%rax,4), %ecx
	leaq	vn_v(%rip), %rdx
1:	decl	%ecx
	js	9f
	movslq	%ecx, %rax
	shlq	$5, %rax
	addq	%rdx, %rax
	cmpq	%rdi, V_OF(%rax)
	je	9f
	movl	V_NEXT(%rax), %ecx
	jmp	1b
9:	ret

/* the variables of the pattern rdi. esi 1 they are new  2 they are seen, and have a value  3 not any more  4 they are seen */
	.type	vn_pat, @function
vn_pat:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
	xorl	%r13d, %r13d
1:	cmpl	40(%rbx), %r13d
	jge	9f
	movl	(%rbx), %eax
	cmpl	$14, %eax
	je	3f
	cmpl	$15, %eax
	jne	9f
	movq	24(%rbx), %rax
	movq	(%rax,%r13,8), %rdi		/* Name(a, 1, Other(b)) */
	movl	(%rdi), %eax
	cmpl	$2, %eax
	je	2f
	cmpl	$14, %eax
	jb	8f
	movl	%r12d, %esi
	call	vn_pat
	jmp	8f
2:	movq	16(%rdi), %rsi
	jmp	4f
3:	movq	32(%rbx), %rdi			/* T{x: a, y: 1} */
	leaq	(%rdi,%r13,8), %rdi
	movq	(%rdi), %rsi
	cmpb	$'#', (%rsi)
	je	8f
4:	cmpw	$'_', (%rsi)
	je	8f
	cmpl	$1, %r12d
	jne	5f
	xchgq	%rdi, %rsi
	xorl	%edx, %edx
	call	vn_add
	jmp	8f
5:	call	vn_of
	js	8f
	cmpl	$3, %r12d
	setne	V_IS(%rax)
	cmpl	$4, %r12d
	je	8f
	cmpl	$2, %r12d
	sete	%al
	leaq	vn_sure(%rip), %rdx
	movslq	%ecx, %rcx
	movb	%al, (%rdx,%rcx)
8:	incq	%r13
	jmp	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* which variables the statements rdi have, esi of them */
	.type	vn_walk, @function
vn_walk:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	2f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
	cmpl	$7, %eax
	je	7f
8:	subq	$-128, %rbx
	jmp	1b
2:	movq	8(%rbx), %rdi
	call	vn_find
	testl	%eax, %eax
	jns	8b
	movq	8(%rbx), %rdi
	xorl	%esi, %esi
	movl	$1, %edx
	call	vn_add
	jmp	8b
4:	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	41f
	call	vn_walk
41:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	vn_walk
	jmp	8b
5:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	vn_walk
	jmp	8b
6:	movslq	104(%rbx), %r13
61:	decq	%r13
	js	8b
	movq	80(%rbx), %rax
	movq	(%rax,%r13,8), %r14
	movq	%r14, %rdi
	movl	$1, %esi
	call	vn_pat
	movq	%r14, %rdi
	movl	$4, %esi
	call	vn_pat
	movq	88(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r13,4), %esi
	call	vn_walk
	movq	%r14, %rdi
	movl	$3, %esi
	call	vn_pat
	jmp	61b
7:	movq	112(%rbx), %rdi
	movq	%rbx, %rsi
	movl	$1, %edx
	call	vn_add
	movl	%eax, %r13d
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	vn_walk
	movl	%r13d, %eax
	shlq	$5, %rax
	leaq	vn_v(%rip), %rcx
	movb	$0, V_IS(%rcx,%rax)
	jmp	8b
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the variables that the statements rdi, esi of them, give a value to: something before what comes next does it */
	.type	vn_marks, @function
vn_marks:
	cmpl	$0, vn_dead(%rip)
	jne	.Lvm_dead
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	2f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
8:	subq	$-128, %rbx
	jmp	1b
2:	movq	8(%rbx), %rdi
	call	vn_find
	testl	%eax, %eax
	js	8b
	shlq	$5, %rax
	leaq	vn_v(%rip), %rcx
	orb	$1, V_MADE(%rcx,%rax)
	jmp	8b
4:	movq	24(%rbx), %rdi			/* a condition that is written: the block that cannot run gives no value (#655) */
	call	rk_sureif
	movl	%eax, %r14d
	cmpl	$0, %r14d
	je	42f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	vn_marks
	cmpl	$1, %r14d
	je	8b
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8b
	call	vn_marks
	jmp	8b
42:	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8b
	call	vn_marks
	jmp	8b
5:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	vn_marks
	jmp	8b
6:	movslq	104(%rbx), %r13
61:	decq	%r13
	js	8b
	movq	88(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r13,4), %esi
	call	vn_marks
	jmp	61b
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lvm_dead:
	ret

/* the name rdi is read, and there is no such variable: is it a function, a Name, or nothing? */
	.type	vn_else, @function
vn_else:
	pushq	%rbx
	movq	%rdi, %rbx
	call	surf_is_ctor
	testl	%eax, %eax
	jne	9f
	movq	%rbx, %rdi
	call	find_fn
	testq	%rax, %rax
	jne	9f
	movq	%rbx, %rdi
	popq	%rbx
	jmp	vn_nobody
9:	popq	%rbx
	ret
/* the name rdi is nobody's. In a closure it is said after what is wrong in who makes it */
	.type	vn_nobody, @function
vn_nobody:
	cmpl	$0, vn_in(%rip)
	jne	1f
	movl	vn_line(%rip), %esi
vn_said:					/* rdi the name, esi the line. When --check says all of them it comes back */
	cmpl	$0, mist_on(%rip)
	je	vn_say
	movl	%esi, %edx
	movq	%rdi, %rsi
	leaq	vn_say(%rip), %rdi
	jmp	mist_try
vn_say:	subq	$8, %rsp
	movl	%esi, chk_loc(%rip)
	movq	vn_f(%rip), %rax
	movq	%rax, chk_fn(%rip)
	movq	%rdi, %rsi
	call	unb_text
	call	die
1:	pushq	%rdi
	movl	$24, %edi
	call	aalloc
	popq	%rdi
	movq	%rdi, 8(%rax)
	movl	vn_line(%rip), %ecx
	movl	%ecx, 16(%rax)
	movq	$0, (%rax)
	movq	vn_r(%rip), %rcx
	movq	R_OWN+8(%rcx), %rdx
	testq	%rdx, %rdx
	je	2f
	movq	%rax, (%rdx)
	jmp	3f
2:	movq	%rax, R_OWN(%rcx)
3:	movq	%rax, R_OWN+8(%rcx)
	ret

/* the variable called rdi is read here: eax its number, -1 none of that name */
	.type	vn_read, @function
vn_read:
	testl	%eax, %eax
	js	vn_else
vn_read1:
	cmpl	$0, vn_in(%rip)
	jne	9f
	leaq	vn_sure(%rip), %rcx
	cmpb	$0, (%rcx,%rax)
	je	1f
9:	ret
1:	shlq	$5, %rax
	leaq	vn_v(%rip), %rcx
	addq	%rcx, %rax
	testb	$1, V_MADE(%rax)
	je	vn_nobody
	testb	$2, V_MADE(%rax)		/* once for each variable of a function */
	jne	9b
	orb	$2, V_MADE(%rax)
	subq	$8, %rsp
	movl	vn_line(%rip), %eax
	movl	%eax, chk_loc(%rip)
	movq	vn_f(%rip), %rax
	movq	%rax, chk_fn(%rip)
	movq	(%rax), %rcx
	movq	8(%rax), %r8
	movq	%rdi, %rdx
	movq	stderr(%rip), %rdi
	leaq	vn_perhaps(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	call	dbg_die_ctx
	movl	$10, %edi
	movq	stderr(%rip), %rsi
	call	fputc@PLT
	movq	$0, chk_fn(%rip)
	addq	$8, %rsp
	ret

/* the expression rdi, 0 none, in the order in which it is worked out */
	.type	vn_e, @function
vn_e:
	testq	%rdi, %rdi
	je	9f
	incl	vn_many(%rip)
	movl	(%rdi), %eax
	cmpl	$15, %eax
	ja	9f
	leaq	.Lvn_t(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Lvn_t:	.long	9f-.Lvn_t, 9f-.Lvn_t, .Lvn_name-.Lvn_t, .Lvn_call-.Lvn_t, .Lvn_two-.Lvn_t, .Lvn_two-.Lvn_t, 9f-.Lvn_t, .Lvn_list-.Lvn_t
	.long	9f-.Lvn_t, 9f-.Lvn_t, .Lvn_args-.Lvn_t, .Lvn_one-.Lvn_t, vn_clos-.Lvn_t, .Lvn_apply-.Lvn_t, 9f-.Lvn_t, .Lvn_two-.Lvn_t
	.text
9:	ret
.Lvn_name:
	movq	16(%rdi), %rdi
	pushq	%rdi
	call	vn_find
	popq	%rdi
	jmp	vn_read
.Lvn_two:
	pushq	56(%rdi)
	movq	48(%rdi), %rdi
	call	vn_e
	popq	%rdi
	jmp	vn_e
.Lvn_one:
	movq	48(%rdi), %rdi
	jmp	vn_e
.Lvn_list:
	movl	80(%rdi), %esi
	movq	72(%rdi), %rdi
	jmp	vn_es
.Lvn_args:
	movl	40(%rdi), %esi
	movq	32(%rdi), %rdi
/* the expressions that are in rdi, esi of them */
vn_es:	testl	%esi, %esi
	jle	9f
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	movq	(%rbx), %rdi
	call	vn_e
	addq	$8, %rbx
	decl	%r12d
	jne	1b
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
9:	ret
.Lvn_apply:					/* e(a, b) */
	movq	48(%rdi), %rax
	cmpl	$2, (%rax)
	je	1f
	pushq	%rdi
	movq	%rax, %rdi
	call	vn_e
	popq	%rdi
	jmp	.Lvn_args
1:	movq	16(%rax), %rsi
	jmp	2f
.Lvn_call:
	leaq	n_asf(%rip), %rax
	movq	24(%rdi), %rsi
	cmpq	%rax, %rsi
	je	.Lvn_args
2:	pushq	%rdi
	movq	%rsi, %rdi
	call	vn_who
	popq	%rdi
	jmp	.Lvn_args
/* the name rdi is called: is it a variable, or that of a method of one, a.m(b)? The others were looked at by call_check */
vn_who:
	pushq	%rdi
	call	vn_find
	popq	%rdi
	testl	%eax, %eax
	jns	vn_read1
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	$'.', %esi
	call	strrchr@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	je	9f
	movq	%rbx, %rdi
	call	find_fn
	testq	%rax, %rax
	jne	9f
	movq	%rbx, %rdi
	call	sp_row
	testq	%rax, %rax
	jne	9f
	movq	%rbx, %rdi
	call	surf_is_ctor
	testl	%eax, %eax
	jne	9f
	subq	%rbx, %r12
	leaq	1(%r12), %rdi
	call	aalloc
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rcx
	rep movsb
	movb	$0, (%rdi)
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	vn_find
	testl	%eax, %eax
	js	9f
	movq	%rbx, %rdi
	call	vn_read1
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* the closure rdi. What is wrong in it is kept, for who makes it */
	.type	vn_clos, @function
vn_clos:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$R_SIZE, %rsp
	movq	%rdi, %rbx
	movl	vn_n(%rip), %eax
	movq	%rax, R_BASE(%rsp)
	movq	vn_r(%rip), %rax
	movq	%rax, R_UP(%rsp)
	xorl	%eax, %eax
	movq	%rax, R_OWN(%rsp)
	movq	%rax, R_OWN+8(%rsp)
	movq	%rax, R_KIDS(%rsp)
	movq	%rax, R_KIDS+8(%rsp)
	movq	%rsp, vn_r(%rip)
	incl	vn_in(%rip)
	addl	$8, vn_many(%rip)		/* it is a function for jit.S */
	movl	vn_line(%rip), %r13d
	xorl	%r12d, %r12d
1:	cmpl	8(%rbx), %r12d
	jge	2f
	movq	16(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	xorl	%esi, %esi
	movl	$1, %edx
	call	vn_add
	incq	%r12
	jmp	1b
2:	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	3f
	call	vn_e
	jmp	4f
3:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	vn_walk
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	vn_s
4:	movl	%r13d, vn_line(%rip)
	movl	R_BASE(%rsp), %edi
	call	vn_cut
	decl	vn_in(%rip)
	movq	R_UP(%rsp), %rcx
	movq	%rcx, vn_r(%rip)
	leaq	R_OWN(%rsp), %rdi		/* what is its own, what is of those that it makes, */
	leaq	R_KIDS(%rsp), %rsi
	call	5f
	leaq	R_KIDS(%rcx), %rsi		/* and then of the ones before it */
	call	5f
	movq	(%rdi), %rax
	movq	%rax, R_KIDS(%rcx)
	movq	8(%rdi), %rax
	movq	%rax, R_KIDS+8(%rcx)
	addq	$R_SIZE, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
5:	movq	(%rsi), %rax			/* the row rsi goes after rdi */
	testq	%rax, %rax
	je	7f
	movq	8(%rdi), %rdx
	testq	%rdx, %rdx
	je	6f
	movq	%rax, (%rdx)
	jmp	61f
6:	movq	%rax, (%rdi)
61:	movq	8(%rsi), %rax
	movq	%rax, 8(%rdi)
7:	ret

/* do these statements end the function, or the round, for sure? */
vn_ends:
	testl	%esi, %esi
	jle	1f
	movslq	%esi, %rsi
	shlq	$7, %rsi
	movl	-128(%rdi,%rsi), %ecx
	cmpl	$3, %ecx
	je	2f
	cmpl	$8, %ecx
	jae	2f
1:	xorl	%eax, %eax
	ret
2:	movl	$1, %eax
	ret

/* what is sure of the variables of the function: a row on the stack, of who asks. rdi gets the one of rsi */
vn_copy:
	movl	vn_fn(%rip), %ecx
1:	movdqu	(%rsi), %xmm0
	movdqu	%xmm0, (%rdi)
	addq	$16, %rsi
	addq	$16, %rdi
	subl	$16, %ecx
	jg	1b
	ret
	.macro	ROOM				/* > rsp one more */
	movl	vn_fn(%rip), %eax
	addq	$31, %rax
	andq	$-16, %rax
	subq	%rax, %rsp
	.endm
	.macro	KEEP to
	leaq	vn_sure(%rip), %rsi
	movq	\to, %rdi
	call	vn_copy
	.endm
	.macro	BACK from
	movq	\from, %rsi
	leaq	vn_sure(%rip), %rdi
	call	vn_copy
	.endm

/* the statements rdi, esi of them */
	.type	vn_s, @function
vn_s:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp			/* -64(%rbp) the stack as it is now */
	movq	%rsp, -64(%rbp)
	movq	%rdi, %rbx
	movl	%esi, %r12d
.Lvs_next:
	decl	%r12d
	js	.Lvs_out
	incl	vn_many(%rip)
	movl	4(%rbx), %eax
	movl	%eax, vn_line(%rip)
	movl	(%rbx), %eax
	cmpl	$9, %eax
	ja	.Lvs_done
	leaq	.Lvs_t(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Lvs_t:	.long	.Lvs_ex-.Lvs_t, .Lvs_set-.Lvs_t, .Lvs_as-.Lvs_t, .Lvs_ex-.Lvs_t, .Lvs_if-.Lvs_t, .Lvs_wh-.Lvs_t, .Lvs_m-.Lvs_t, .Lvs_for-.Lvs_t
	.long	.Lvs_done-.Lvs_t, .Lvs_done-.Lvs_t
	.text
.Lvs_done:
	movq	-64(%rbp), %rsp
	cmpl	$0, vn_in(%rip)
	jne	1f
	cmpl	$0, vn_dead(%rip)
	jne	1f
	movq	%rbx, %rdi
	movl	$1, %esi
	call	vn_marks
1:	subq	$-128, %rbx
	jmp	.Lvs_next
.Lvs_out:
	leaq	-40(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
.Lvs_ex:
	movq	16(%rbx), %rdi
	call	vn_e
	jmp	.Lvs_done
.Lvs_as:					/* x = e: x has a value already */
	movq	8(%rbx), %rdi
	call	vn_find
	testl	%eax, %eax
	jns	1f
	movq	8(%rbx), %rdi
	call	vn_nobody
	jmp	.Lvs_ex
1:	leaq	vn_sure(%rip), %rcx
	cmpb	$0, (%rcx,%rax)
	jne	.Lvs_ex
	movq	8(%rbx), %rdi
	call	vn_read1
	jmp	.Lvs_ex
.Lvs_set:					/* x := e */
	movq	16(%rbx), %rdi
	call	vn_e
	movq	8(%rbx), %rdi
	call	vn_find
	testl	%eax, %eax
	js	.Lvs_done
	cmpl	$0, vn_in(%rip)			/* a closure is run later */
	jne	.Lvs_done
	leaq	vn_sure(%rip), %rcx
	movb	$1, (%rcx,%rax)
	jmp	.Lvs_done
.Lvs_if:
	movq	24(%rbx), %rdi
	call	vn_e
	movq	24(%rbx), %rdi
	call	rk_sureif
	movl	%eax, %r15d			/* 1 always, 0 never, -1 not known */
	ROOM
	movq	%rsp, %r13			/* before it */
	KEEP	%r13
	cmpl	$0, %r15d
	je	.Lvs_never
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	vn_s
	cmpl	$1, %r15d			/* the block always runs: what it gives stays */
	je	.Lvs_always
	cmpq	$0, 48(%rbx)
	jne	1f
	BACK	%r13
	jmp	.Lvs_done
1:	ROOM
	movq	%rsp, %r14			/* after one way */
	KEEP	%r14
	BACK	%r13
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	vn_s
	movq	48(%rbx), %rdi			/* sure is what both did; one that ends in ^ says nothing */
	movl	56(%rbx), %esi
	call	vn_ends
	testl	%eax, %eax
	je	2f
	BACK	%r14
	jmp	.Lvs_done
2:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	vn_ends
	testl	%eax, %eax
	jne	.Lvs_done
	movq	%r14, %rsi
	call	vn_both
	jmp	.Lvs_done
.Lvs_always:					/* the then block always runs: a read in the else is still seen, and it gives no value after */
	cmpq	$0, 48(%rbx)
	je	.Lvs_done
	ROOM
	movq	%rsp, %r14
	KEEP	%r14
	incl	vn_dead(%rip)
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	vn_s
	decl	vn_dead(%rip)
	BACK	%r14
	jmp	.Lvs_done
.Lvs_never:					/* the block cannot run: a read in it is still seen, and it gives no value after */
	incl	vn_dead(%rip)
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	vn_s
	decl	vn_dead(%rip)
	BACK	%r13
	cmpq	$0, 48(%rbx)
	je	.Lvs_done
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	vn_s
	jmp	.Lvs_done
/* sure is only what is sure in the row rsi too */
vn_both:
	leaq	vn_sure(%rip), %rdi
	movl	vn_fn(%rip), %ecx
1:	movdqu	(%rsi), %xmm0
	movdqu	(%rdi), %xmm1
	pand	%xmm1, %xmm0
	movdqu	%xmm0, (%rdi)
	addq	$16, %rsi
	addq	$16, %rdi
	subl	$16, %ecx
	jg	1b
	ret
.Lvs_wh:
	call	.Lvs_round
	ROOM
	movq	%rsp, %r13
	KEEP	%r13
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	vn_s
	BACK	%r13
	movl	4(%rbx), %eax
	movl	%eax, vn_line(%rip)
	movq	24(%rbx), %rdi
	call	vn_e
	jmp	.Lvs_done
.Lvs_round:					/* a round comes after another one. A loop takes more room than what is in it */
	addl	$8, vn_many(%rip)
	cmpl	$0, vn_in(%rip)
	jne	1f
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	jmp	vn_marks
1:	ret
.Lvs_for:
	call	.Lvs_round
	movq	120(%rbx), %rdi
	call	vn_e
	ROOM
	movq	%rsp, %r13
	KEEP	%r13
	movq	%rbx, %rdi
	movq	112(%rbx), %rsi
	call	vn_of
	movslq	%ecx, %r14
	leaq	vn_sure(%rip), %rcx
	movb	$1, (%rcx,%r14)
	movb	$1, V_IS(%rax)
	movq	%rax, %r14
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	vn_s
	BACK	%r13
	movb	$0, V_IS(%r14)			/* it is not seen after the loop */
	jmp	.Lvs_done
.Lvs_m:
	movq	24(%rbx), %rdi
	call	vn_e
	ROOM
	movq	%rsp, %r13			/* before it */
	KEEP	%r13
	ROOM
	movq	%rsp, %r14			/* what all of its cases do */
	movq	%r14, %rdi
	movl	vn_fn(%rip), %ecx
	addl	$15, %ecx
	movb	$1, %al
	rep stosb
	xorl	%r15d, %r15d
1:	cmpl	104(%rbx), %r15d
	jge	6f
	movq	80(%rbx), %rax
	movq	(%rax,%r15,8), %rdi
	movl	(%rdi), %eax
	xorl	%ecx, %ecx			/* 1 it takes anything */
	cmpl	$1, %eax
	jbe	3f				/* a number, a text */
	cmpl	$14, %eax
	jae	2f
	cmpl	$2, %eax
	jne	5f				/* never the case */
	movl	$1, %ecx
	movq	16(%rdi), %rdi
	cmpw	$'_', (%rdi)
	je	3f
	leaq	vn_other(%rip), %rsi
	call	qcmp
	xorl	%ecx, %ecx
	testl	%eax, %eax
	sete	%cl
	jmp	3f
2:	movl	$2, %esi
	call	vn_pat
	xorl	%ecx, %ecx
3:	movl	%ecx, -48(%rbp)
	movq	88(%rbx), %rax
	movq	(%rax,%r15,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r15,4), %esi
	call	vn_s
	movq	88(%rbx), %rax
	movq	(%rax,%r15,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r15,4), %esi
	call	vn_ends
	testl	%eax, %eax
	jne	4f
	movq	%r14, %rsi			/* r14 = r14 and what is sure now */
	call	vn_both
	KEEP	%r14
4:	BACK	%r13
	movq	80(%rbx), %rax
	movq	(%rax,%r15,8), %rdi
	cmpl	$14, (%rdi)
	jb	41f
	movl	$3, %esi
	call	vn_pat
41:	cmpl	$0, -48(%rbp)
	jne	7f
5:	incl	%r15d
	jmp	1b
6:	jmp	.Lvs_done			/* nothing may be the case */
7:	BACK	%r14
	jmp	.Lvs_done

/* all functions of the program. nat_checks is 1 */
	.globl	vn_run
	.type	vn_run, @function
vn_run:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$R_SIZE+32, %rsp
	movl	$0, vn_all_n(%rip)
	xorl	%ebx, %ebx
1:	cmpl	nfns(%rip), %ebx
	jge	8f
	imulq	$96, %rbx, %r12
	addq	fns(%rip), %r12
	incl	%ebx
	movq	%r12, vn_f(%rip)
	movq	(%r12), %rax			/* names are looked for from its module */
	movq	%rax, chk_mod(%rip)
	xorl	%edi, %edi
	call	vn_cut
	xorl	%eax, %eax
	movl	%eax, vn_in(%rip)
	movl	%eax, vn_many(%rip)
	movq	%rax, R_BASE(%rsp)
	movq	%rax, R_UP(%rsp)
	movq	%rax, R_KIDS(%rsp)
	movq	%rax, R_KIDS+8(%rsp)
	movq	%rsp, vn_r(%rip)
	xorl	%r13d, %r13d
2:	cmpl	32(%r12), %r13d
	jge	3f
	movslq	%r13d, %rax
	shlq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rdi
	xorl	%esi, %esi
	movl	$1, %edx
	call	vn_add
	leaq	vn_sure(%rip), %rcx
	movb	$1, (%rcx,%rax)
	incl	%r13d
	jmp	2b
3:	movq	80(%r12), %rdi
	movl	88(%r12), %esi
	call	vn_walk
	leaq	vn_retn(%rip), %rdi		/* `ret`, for @post */
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	vn_add
	movl	%eax, R_SIZE(%rsp)
	movl	vn_n(%rip), %eax
	movl	%eax, vn_fn(%rip)
	cmpl	$NMF, %eax
	jge	7f
	movl	$0, vn_line(%rip)
	cmpl	$0, 88(%r12)			/* contracts are at the line of the first statement */
	jle	31f
	movq	80(%r12), %rax
	movl	4(%rax), %eax
	movl	%eax, vn_line(%rip)
31:	movq	48(%r12), %rdi
	call	vn_e
	movq	80(%r12), %rdi
	movl	88(%r12), %esi
	call	vn_s
	movq	56(%r12), %rdi
	testq	%rdi, %rdi
	je	5f
	movslq	32(%r12), %rcx			/* it comes from anywhere: only its arguments are sure */
	leaq	vn_sure(%rip), %rdx
4:	cmpl	vn_fn(%rip), %ecx
	jge	41f
	movb	$0, (%rdx,%rcx)
	incq	%rcx
	jmp	4b
41:	movslq	R_SIZE(%rsp), %rax
	movb	$1, (%rdx,%rax)
	shlq	$5, %rax
	leaq	vn_v(%rip), %rcx
	movb	$1, V_IS(%rcx,%rax)
	call	vn_e
5:	movq	R_KIDS(%rsp), %r13		/* and what is wrong in its closures */
51:	testq	%r13, %r13
	je	6f
	movq	8(%r13), %rdi
	movl	16(%r13), %esi
	call	vn_said
	movq	(%r13), %r13
	jmp	51b
6:	movl	vn_many(%rip), %eax
	addl	%eax, vn_all_n(%rip)
	cmpl	$BIG, %eax
	jl	1b
	movl	$0, nat_checks(%rip)		/* only its size */
7:	movq	%r12, %rdi
	call	nat_one
	movl	$1, nat_checks(%rip)
	jmp	1b
8:	xorl	%edi, %edi
	call	vn_cut
	movq	$0, chk_mod(%rip)
	cmpl	$ALLBIG, vn_all_n(%rip)
	jl	9f
	movl	$0, nat_checks(%rip)
	leaq	R_SIZE(%rsp), %rdi
	call	nat_all
	movl	$1, nat_checks(%rip)
9:	call	mist_end
	addq	$R_SIZE+32, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

	.section .rodata
vn_retn: .string "ret"
vn_other: .string "else"
vn_perhaps: .string "lyn: warning: `%s` may have no value here: only a block before it gives it one (in fn %s.%s)"
