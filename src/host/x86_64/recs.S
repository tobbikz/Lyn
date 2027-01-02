/* recs.S — loops that work with records, written another way before they are compiled.
 *
 * A record is a place of memory with a name and a value for each field. A loop that only asks for fields of the record p, or gives p another
 * one of the same kind, does not need it: here each field is a variable of the loop, and p is made again when it ends.
 *
 *     @i<n{ p=step(p) i=i+1 }      ?p is a P{ p:x:=p.x  p:v:=p.v  @i<n{ p:x'=..  p:v'=..  p:x=p:x' .. i=i+1 }  p=P{x:p:x v:p:v} }:{ as it was }
 *     %p~ps{ t=t+p.x }             the x of all of them one after another, as numbers (\1col), and a loop over those
 *     @j<m{ t=t+get(get(g,i),j) }  get(g,i) once, before the loop (\1row), when i does not change in it
 *
 * The question is asked when it runs: what is not as it was supposed goes the way that it always went. Names with ':' are of nobody else.
 * Statements are 128 bytes: 0 kind 4 line 8 name 16 expression 24 condition 32 40 what then 48 56 what else 64 72 the loop 80.. arms 112 120 its variable and its list.
 * Expressions 88: 0 kind 8 number 16 name 24 who is called, or names 32 40 arguments 48 56 both sides 64 sign 72 80 a list.
 */
	.section	.note.GNU-stack,"",@progbits
	.set	RN, 64				/* fields at most */
	.set	PKR, 49				/* a list of records that only this variable has */
	.text

	.macro	RIN n=8
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	%rbp
	subq	$\n, %rsp
	.endm
	.macro	ROUT_ n=8
	addq	$\n, %rsp
	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	.endm
	.macro	ROUT n=8
	addq	$\n, %rsp
	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.endm

/* rdi rsi two names > ZF the same. The others are kept */
rsame:	cmpq	%rdi, %rsi
	je	9f
	xorl	%ecx, %ecx
1:	movzbl	(%rdi,%rcx), %eax
	cmpb	(%rsi,%rcx), %al
	jne	9f
	incl	%ecx
	testl	%eax, %eax
	jne	1b
9:	ret
/* rdi bytes, zeros, that stay > rax */
rroom:	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	call	jalloc
	leave
	ret
/* rdi:rsi in one name, with ':' in the middle > rax */
rname:	RIN
	movq	%rdi, %rbx
	movq	%rsi, %r12
	call	tlen
	movq	%rax, %r13
	movq	%r12, %rdi
	call	tlen
	leaq	2(%r13,%rax), %rdi
	call	rroom
	movq	%rax, %rdi
1:	movb	(%rbx), %cl
	incq	%rbx
	testb	%cl, %cl
	je	2f
	movb	%cl, (%rdi)
	incq	%rdi
	jmp	1b
2:	movb	$':', (%rdi)
	incq	%rdi
3:	movb	(%r12), %cl
	incq	%r12
	movb	%cl, (%rdi)
	incq	%rdi
	testb	%cl, %cl
	jne	3b
	ROUT

/* ---- walking ------------------------------------------------------------------------------------------------------------------------- */

/* rdi statements, esi how many: r_s is called with each one in rdi, and r_e with the place of each expression; what gives 1 is not entered */
rwalk:
	RIN
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	9f
	cmpl	$0, r_stop(%rip)		/* it is not going to be used */
	jne	9f
	movq	%rbx, %rdi
	call	*r_s(%rip)
	testl	%eax, %eax
	jne	8f
	movl	(%rbx), %eax
	cmpl	$3, %eax
	jbe	2f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
	cmpl	$7, %eax
	je	7f
	cmpl	$9, %eax
	jbe	8f
	movl	$1, r_bad(%rip)
	jmp	8f
2:	leaq	16(%rbx), %rdi
	call	rwalke
8:	subq	$-128, %rbx
	jmp	1b
9:	ROUT
4:	leaq	24(%rbx), %rdi
	call	rwalke
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	rwalk
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8b
	call	rwalk
	jmp	8b
5:	leaq	24(%rbx), %rdi
	call	rwalke
51:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	rwalk
	jmp	8b
7:	leaq	120(%rbx), %rdi
	call	rwalke
	jmp	51b
6:	leaq	24(%rbx), %rdi
	call	rwalke
	movslq	104(%rbx), %r13
61:	decq	%r13
	js	8b
	movq	80(%rbx), %rdx			/* a pattern that has names in it: not here */
	movq	(%rdx,%r13,8), %rdx
	cmpl	$2, (%rdx)
	jb	62f
	je	63f
	cmpl	$14, (%rdx)
	jb	62f
63:	movl	$1, r_bad(%rip)
62:	movq	88(%rbx), %rdx
	movq	(%rdx,%r13,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%r13,4), %esi
	call	rwalk
	jmp	61b
/* rdi the place of an expression */
rwalke:
	RIN
	movq	(%rdi), %rbx
	testq	%rbx, %rbx
	je	9f
	cmpl	$0, r_stop(%rip)
	jne	9f
	call	*r_e(%rip)
	testl	%eax, %eax
	jne	9f
	movl	(%rbx), %eax
	cmpl	$3, %eax
	jb	9f
	je	3f
	cmpl	$5, %eax
	jbe	5f
	cmpl	$7, %eax
	je	7f
	cmpl	$10, %eax
	jb	9f
	je	3f
	cmpl	$11, %eax
	je	4f
	cmpl	$15, %eax
	je	5f
	movl	$1, r_bad(%rip)			/* a closure takes what it wants */
9:	ROUT
5:	leaq	56(%rbx), %rdi
	call	rwalke
4:	leaq	48(%rbx), %rdi
	call	rwalke
	jmp	9b
3:	movq	32(%rbx), %r12
	movslq	40(%rbx), %r13
	jmp	8f
7:	movq	72(%rbx), %r12
	movslq	80(%rbx), %r13
8:	decq	%r13
	js	9b
	leaq	(%r12,%r13,8), %rdi
	call	rwalke
	jmp	8b
	.globl	rwalk, rnone, r_s, r_e, r_stop
rnone:	xorl	%eax, %eax
	ret

/* a copy of the statements rdi, esi of them, down to its last expression > rax */
	.globl	rcopys
rcopys:
	RIN
	movq	%rdi, %rbx
	movslq	%esi, %r12
	movq	%r12, %rdi
	shlq	$7, %rdi
	addq	$8, %rdi
	call	rroom
	movq	%rax, %r13
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rcx
	shlq	$4, %rcx
	rep movsq
	movq	%r13, %rbx
1:	decq	%r12
	js	9f
	leaq	16(%rbx), %rdi			/* only what its kind has: the others say something else there, or nothing */
	movl	(%rbx), %eax
	cmpl	$3, %eax
	jbe	2f
	cmpl	$8, %eax
	jae	8f
	cmpl	$7, %eax
	je	7f
	leaq	24(%rbx), %rdi
	call	rcopyp
	movl	(%rbx), %eax
	cmpl	$5, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
	leaq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	3f
	leaq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	3f
	jmp	8f
2:	call	rcopyp
8:	subq	$-128, %rbx
	jmp	1b
9:	movq	%r13, %rax
	ROUT
7:	leaq	120(%rbx), %rdi
	call	rcopyp
5:	leaq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	3f
	jmp	8b
6:	movslq	104(%rbx), %r14
	leaq	8(,%r14,8), %rdi
	call	rroom
	movq	88(%rbx), %rsi
	movq	%rax, 88(%rbx)
	movq	%rax, %rdi
	movq	%r14, %rcx
	rep movsq
61:	decq	%r14
	js	8b
	movq	88(%rbx), %rdi
	leaq	(%rdi,%r14,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%r14,4), %esi
	call	3f
	jmp	61b
3:	cmpq	$0, (%rdi)			/* the statements told at rdi */
	je	31f
	pushq	%rdi
	movq	(%rdi), %rdi
	call	rcopys
	popq	%rdi
	movq	%rax, (%rdi)
31:	ret
/* the expression at the place rdi is a copy from now on */
rcopyp:	cmpq	$0, (%rdi)
	je	1f
	pushq	%rdi
	movq	(%rdi), %rdi
	call	rcopy
	popq	%rdi
	movq	%rax, (%rdi)
1:	ret
/* a copy of the expression rdi > rax */
rcopy:
	RIN
	movq	%rdi, %rbx
	movl	(%rdi), %eax
	cmpl	$12, %eax			/* those are never changed */
	je	1f
	cmpl	$3, %eax
	jae	2f
1:	movq	%rbx, %rax
	ROUT
2:	movl	$88, %edi
	call	rroom
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movl	$11, %ecx
	rep movsq
	movq	%rax, %rbx
	leaq	48(%rbx), %rdi
	call	rcopyp
	leaq	56(%rbx), %rdi
	movl	(%rbx), %eax
	cmpl	$4, %eax
	je	3f
	cmpl	$5, %eax
	jne	4f
3:	call	rcopyp
4:	leaq	32(%rbx), %r12
	movslq	40(%rbx), %r13
	movl	(%rbx), %eax
	cmpl	$3, %eax
	je	5f
	cmpl	$10, %eax
	je	5f
	cmpl	$13, %eax
	je	5f
	leaq	72(%rbx), %r12
	movslq	80(%rbx), %r13
	cmpl	$7, %eax
	jne	1b
5:	leaq	8(,%r13,8), %rdi
	call	rroom
	movq	(%r12), %rsi
	movq	%rax, (%r12)
	movq	%rax, %r12
	movq	%rax, %rdi
	movq	%r13, %rcx
	rep movsq
6:	decq	%r13
	js	1b
	leaq	(%r12,%r13,8), %rdi
	call	rcopyp
	jmp	6b

/* ---- making --------------------------------------------------------------------------------------------------------------------------- */

/* the variable rdi, the number rdi, the text rdi, as expressions > rax. rdi is kept in those */
rvar:	movl	$2, %esi
1:	pushq	%rdi
	pushq	%rsi
	movl	$88, %edi
	call	rroom
	popq	%rsi
	popq	%rdi
	movl	%esi, (%rax)
	movq	%rdi, 8(%rax)
	testl	%esi, %esi
	je	2f
	movq	%rdi, 16(%rax)
	movq	$0, 8(%rax)
2:	ret
rnum:	xorl	%esi, %esi
	jmp	1b
rtext:	movl	$1, %esi
	jmp	1b
/* rdi is called with rsi rdx rcx (0: no more) > rax */
rcall:	RIN
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	%rcx, %r14
	movl	$88+24, %edi
	call	rroom
	movl	$3, (%rax)
	movq	%rbx, 24(%rax)
	leaq	88(%rax), %rcx
	movq	%rcx, 32(%rax)
	movq	%r12, (%rcx)
	movq	%r13, 8(%rcx)
	movq	%r14, 16(%rcx)
	xorl	%edx, %edx
1:	cmpq	$0, (%rcx,%rdx,8)
	je	2f
	incl	%edx
	cmpl	$3, %edx
	jb	1b
2:	movl	%edx, 40(%rax)
	ROUT
/* rsi and rdx with the sign ecx, of the kind edi (4 5) > rax */
rtwo:	RIN
	movl	%edi, %ebx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, %r14d
	movl	$88, %edi
	call	rroom
	movl	%ebx, (%rax)
	movq	%r12, 48(%rax)
	movq	%r13, 56(%rax)
	movb	%r14b, 64(%rax)
	ROUT
/* a place for esi statements, that rput fills > r_at, and rax */
rblock:	movslq	%esi, %rdi
	shlq	$7, %rdi
	addq	$128, %rdi
	call	rroom
	movq	%rax, r_at(%rip)
	ret
/* one more: edi its kind, rsi its name, rdx its expression > rax it */
rput:	movq	r_at(%rip), %rax
	movl	%edi, (%rax)
	movl	r_line(%rip), %ecx
	movl	%ecx, 4(%rax)
	movq	%rsi, 8(%rax)
	movq	%rdx, 16(%rax)
	subq	$-128, r_at(%rip)
	ret
/* the statement rdi is `?rsi{rdx, ecx of them}:{r8, one}` */
rif:	movl	$4, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	%rsi, 24(%rdi)
	movq	%rdx, 32(%rdi)
	movl	%ecx, 40(%rdi)
	movq	%r8, 48(%rdi)
	xorl	%eax, %eax
	testq	%r8, %r8
	setne	%al
	movl	%eax, 56(%rdi)
	movq	$0, 64(%rdi)
	movl	$0, 72(%rdi)
	movq	$0, 120(%rdi)
	ret

/* ---- a record that is only its fields ------------------------------------------------------------------------------------------------- */

/* is there a variable called rdi for sure, here? > eax */
rbound:
	RIN
	movq	%rdi, %rbx
	movslq	r_n(%rip), %r12
	leaq	r_names(%rip), %r13
1:	decq	%r12
	js	2f
	movq	(%r13,%r12,8), %rsi
	movq	%rbx, %rdi
	call	rsame
	jne	1b
	movl	$1, %eax
	ROUT
2:	xorl	%eax, %eax
	ROUT

/* which field of r_dec is called rsi > eax, -1 none */
rfield:
	RIN
	movq	r_dec(%rip), %rbx
	movq	%rsi, %r12
	movslq	24(%rbx), %r13
1:	decq	%r13
	js	2f
	movq	8(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	%r12, %rsi
	call	rsame
	jne	1b
2:	movl	%r13d, %eax
	ROUT

/* the expression rdi is of a field of r_p? > ZF */
rofp:	cmpl	$11, (%rdi)
	jne	1f
	movq	48(%rdi), %rax
	cmpl	$2, (%rax)
	jne	1f
	pushq	%rdi
	movq	16(%rax), %rdi
	movq	r_p(%rip), %rsi
	call	rsame
	popq	%rdi
1:	ret

/* the first look: which variables have fields that are asked for, and in rc_dec what kind of record some says that it is */
rcand_e:
	movq	(%rdi), %rdi
	cmpl	$11, (%rdi)
	jne	rnone
	movq	48(%rdi), %rax
	cmpl	$2, (%rax)
	jne	rnone
	movq	16(%rax), %rdi
	jmp	rcand
rcand_s:
	cmpl	$2, (%rdi)
	jne	rnone
	movq	16(%rdi), %rax
	cmpl	$3, (%rax)
	je	1f
	cmpl	$10, (%rax)
	jne	rnone
1:	movq	8(%rdi), %rdi
rcand:	RIN					/* rdi: if it is not there yet */
	movq	%rdi, %rbx
	movslq	r_cn(%rip), %r12
	leaq	r_cand(%rip), %r13
1:	decq	%r12
	js	2f
	movq	(%r13,%r12,8), %rsi
	movq	%rbx, %rdi
	call	rsame
	jne	1b
	jmp	9f
2:	movslq	r_cn(%rip), %r12
	cmpl	$32, %r12d
	jae	9f
	movq	%rbx, (%r13,%r12,8)
	incl	r_cn(%rip)
9:	xorl	%eax, %eax
	ROUT

/* what is asked of r_p: all has to be a field, or a record that takes its place. r_dec what kind it is, when something says it */
rlook_e:
	RIN
	movq	(%rdi), %rbx
	movq	%rbx, %rdi
	call	rofp
	jne	2f
	movslq	r_fn(%rip), %rax		/* a field: its name is kept */
	cmpl	$RN, %eax
	jae	8f
	incl	r_fn(%rip)
	leaq	r_flds(%rip), %rcx
	movq	16(%rbx), %rdx
	movq	%rdx, (%rcx,%rax,8)
1:	movl	$1, %eax
	ROUT
2:	cmpl	$2, (%rbx)
	jne	3f
	movq	16(%rbx), %rdi
	movq	r_p(%rip), %rsi
	call	rsame
	jne	3f
8:	movl	$1, r_bad(%rip)			/* as it is: somebody wants the record */
	movl	r_dry(%rip), %eax
	movl	%eax, r_stop(%rip)
3:	xorl	%eax, %eax
	ROUT
rlook_s:
	RIN
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	1f
	cmpl	$2, %eax
	je	1f
	cmpl	$7, %eax
	jne	3f
	movq	112(%rbx), %rdi			/* the variable of a loop */
	jmp	11f
1:	movq	8(%rbx), %rdi
11:	movq	r_p(%rip), %rsi
	call	rsame
	jne	3f
	cmpl	$2, (%rbx)
	jne	8f
	movl	$1, r_sets(%rip)
	leaq	16(%rbx), %rdi
	call	rmade				/* p = a record? In r_rec what is made, with the arguments in their places */
	testq	%rax, %rax
	je	8f
	movq	16(%rax), %rdi
	pushq	%rax
	pushq	%rax
	call	rdecl
	movq	%rax, %rcx
	popq	%rdx
	popq	%rdx
	testq	%rcx, %rcx
	je	8f
	movl	24(%rcx), %eax
	cmpl	%eax, 40(%rdx)
	jne	8f
	cmpq	$0, r_dec(%rip)
	je	2f
	cmpq	%rcx, r_dec(%rip)
	jne	8f
2:	movq	%rcx, r_dec(%rip)
	cmpl	$0, r_dry(%rip)
	jne	61f
	movq	%rdx, 16(%rbx)			/* this is a copy: it may change */
61:
	movq	%rdx, %rbp
	movslq	40(%rbp), %r13			/* its names in the order in which they were declared: so it is printed */
6:	decq	%r13
	js	7f
	movq	24(%rbp), %rax
	movq	(%rax,%r13,8), %rsi
	call	rfield
	cmpl	%eax, %r13d
	jne	8f
	jmp	6b
7:	movq	32(%rbp), %r12
	movslq	40(%rbp), %r13
4:	decq	%r13
	js	5f
	leaq	(%r12,%r13,8), %rdi
	call	rwalke
	jmp	4b
5:	movl	$1, %eax
	ROUT
8:	movl	$1, r_bad(%rip)
3:	xorl	%eax, %eax
	ROUT

/* the kind of record rdi > rax what is said of it (32 bytes: name, fields, kinds, how many), 0 nobody knows it */
rdecl:
	RIN
	movq	%rdi, %rbx
	movslq	nrecs(%rip), %r12
	xorl	%r14d, %r14d
1:	decq	%r12
	js	2f
	movq	%r12, %r13
	shlq	$5, %r13
	addq	recs(%rip), %r13
	movq	(%r13), %rdi
	movq	%rbx, %rsi
	call	rsame
	jne	1b
	testq	%r14, %r14			/* two modules have one with that name: neither */
	jne	3f
	movq	%r13, %r14
	jmp	1b
3:	xorl	%r14d, %r14d
2:	movq	%r14, %rax
	testq	%rax, %rax
	je	4f
	cmpl	$48, 24(%rax)
	jbe	4f
	xorl	%eax, %eax
4:	ROUT

/* the expression at rdi: a record written there, or a call of a function that only is one > rax the record, with the arguments in it; 0 no */
rmade:
	RIN	24
	movq	(%rdi), %rbx
	movq	%rbx, %rax
	cmpl	$10, (%rbx)
	je	9f
	cmpl	$3, (%rbx)
	jne	8f
	movq	24(%rbx), %rdi
	call	jres
	movq	16(%r11), %r12
	testq	%r12, %r12
	je	8f
	movl	40(%rbx), %eax
	cmpl	%eax, 32(%r12)
	jne	8f
	cmpl	$1, 88(%r12)
	jne	8f
	cmpq	$0, 48(%r12)
	jne	8f
	cmpq	$0, 56(%r12)
	jne	8f
	cmpb	$0, 72(%r12)
	jne	8f
	movq	(%r12), %rax			/* of this module: names mean the same */
	cmpq	chk_mod(%rip), %rax
	jne	8f
	movq	80(%r12), %rdi
	cmpl	$3, (%rdi)
	jne	8f
	movq	16(%rdi), %rdi
	testq	%rdi, %rdi
	je	8f
	cmpl	$10, (%rdi)
	jne	8f
	movq	24(%rbx), %rdi			/* and not a variable with that name */
	call	risvar
	testl	%eax, %eax
	jne	8f
	movq	80(%r12), %rdi
	movq	16(%rdi), %rdi
	call	rcopy
	movq	%rax, 8(%rsp)
	movq	80(%r12), %rcx			/* where it is written: an error says that line */
	movl	4(%rcx), %ecx
	movl	%ecx, 84(%rax)
	movslq	32(%r12), %r13			/* each argument may be written as many times as it is asked for? */
1:	decq	%r13
	js	2f
	movq	32(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	%r13, %rcx
	shlq	$4, %rcx
	addq	24(%r12), %rcx
	movl	8(%rcx), %esi
	call	rplain
	testl	%eax, %eax
	je	8f
	jmp	1b
2:	pushq	r_s(%rip)
	pushq	r_e(%rip)
	leaq	rnone(%rip), %rax
	movq	%rax, r_s(%rip)
	leaq	rarg_e(%rip), %rax
	movq	%rax, r_e(%rip)
	movq	%rbx, r_call(%rip)
	movq	%r12, r_fun(%rip)
	leaq	8+16(%rsp), %rdi
	call	rwalke
	popq	r_e(%rip)
	popq	r_s(%rip)
	movq	8(%rsp), %rax
9:	ROUT	24
8:	xorl	%eax, %eax
	ROUT	24
/* the expression rdi for a parameter of the kind esi: is it of that kind for sure, and does it cost nothing? > eax */
rplain:	movl	(%rdi), %eax
	cmpl	$2, %esi
	je	2f
	cmpl	$5, %esi
	ja	3f
	testl	%eax, %eax
	jne	1f
	cmpl	$1, %esi
	je	8f
1:	cmpl	$8, %eax
	jne	11f
	cmpl	$3, %esi
	je	8f
11:	cmpl	$9, %eax
	jne	7f
	cmpl	$4, %esi
	je	8f
7:	xorl	%eax, %eax
	ret
2:	cmpl	$1, %eax
	jne	7b
8:	movl	$1, %eax
	ret
3:	cmpl	$2, %eax			/* it takes anything */
	je	8b
	cmpl	$1, %eax
	jbe	8b
	cmpl	$8, %eax
	je	8b
	cmpl	$9, %eax
	je	8b
	jmp	7b
/* in the text of the function: its parameters are the arguments of the call */
rarg_e:
	RIN
	movq	%rdi, %rbp
	movq	(%rdi), %rbx
	cmpl	$2, (%rbx)
	jne	9f
	movq	r_fun(%rip), %r12
	movslq	32(%r12), %r13
1:	decq	%r13
	js	8f
	movq	%r13, %rax
	shlq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rdi
	movq	16(%rbx), %rsi
	call	rsame
	jne	1b
	movq	r_call(%rip), %rax
	movq	32(%rax), %rax
	movq	(%rax,%r13,8), %rax
	movq	%rax, (%rbp)
	movl	$1, %eax
	ROUT
8:	/* the name of a case or of a function: as it is */
9:	xorl	%eax, %eax
	ROUT
/* is rdi a variable, or a parameter, of the function r_f? > eax */
risvar:
	RIN
	movq	%rdi, %rbx
	call	rbound
	testl	%eax, %eax
	jne	9f
	movq	r_f(%rip), %rax
	movq	80(%rax), %rdi
	movl	88(%rax), %esi
	pushq	r_s(%rip)
	pushq	r_e(%rip)
	leaq	rvar_s(%rip), %rcx
	movq	%rcx, r_s(%rip)
	leaq	rvar_e(%rip), %rcx
	movq	%rcx, r_e(%rip)
	pushq	r_bad(%rip)
	pushq	r_want(%rip)
	movq	%rbx, r_want(%rip)
	movl	$0, r_found(%rip)
	call	rwalk
	popq	r_want(%rip)
	popq	r_bad(%rip)
	popq	r_e(%rip)
	popq	r_s(%rip)
	movl	r_found(%rip), %eax
9:	ROUT
rvar_e:	movl	$1, %eax
	ret
rvar_s:	movl	(%rdi), %eax
	cmpl	$1, %eax
	je	1f
	cmpl	$7, %eax
	jne	rnone
	movq	112(%rdi), %rdi
	jmp	11f
1:	movq	8(%rdi), %rdi
11:
	movq	r_want(%rip), %rsi
	call	rsame
	jne	rnone
	movl	$1, r_found(%rip)
	jmp	rnone

/* the name of the variable of the field number edi of r_p, esi 1 the one that waits > rax */
rfvar:	RIN
	movslq	%edi, %rbx
	movl	%esi, %r12d
	leaq	r_vars(%rip), %r13
	leaq	(%rbx,%rbx), %rax
	addq	%r12, %rax
	leaq	(%r13,%rax,8), %r13
	movq	(%r13), %rax
	testq	%rax, %rax
	jne	9f
	movq	r_dec(%rip), %rax
	movq	8(%rax), %rax
	movq	(%rax,%rbx,8), %rsi
	movq	r_p(%rip), %rdi
	testl	%r12d, %r12d
	je	1f
	pushq	%rsi
	leaq	r_new(%rip), %rsi
	call	rname
	popq	%rsi
	movq	%rax, %rdi
1:	call	rname
	movq	%rax, (%r13)
9:	ROUT

/* and now it is written again */
rdo_e:
	RIN
	movq	%rdi, %rbx
	movq	(%rdi), %rdi
	call	rofp
	jne	1f
	movq	16(%rdi), %rsi
	call	rfield
	movl	%eax, %edi
	xorl	%esi, %esi
	call	rfvar
	movq	%rax, %rdi
	call	rvar
	movq	%rax, (%rbx)
	movl	$1, %eax
	ROUT
1:	xorl	%eax, %eax
	ROUT
rdo_s:						/* p = P{x: a ...}: ?true{ new:=a ... p:x=new ... } */
	RIN	24
	movq	%rdi, %rbx
	cmpl	$2, (%rbx)
	jne	9f
	movq	8(%rbx), %rdi
	movq	r_p(%rip), %rsi
	call	rsame
	jne	9f
	movq	16(%rbx), %r12
	movslq	40(%r12), %r13
	movl	4(%rbx), %eax
	movl	84(%r12), %ecx
	testl	%ecx, %ecx
	je	12f
	movl	r_sn(%rip), %edx		/* what another function made: both lines, of there and of here, for run_marks */
	cmpl	$SITES, %edx
	cmovaeq	%rcx, %rax
	jae	12f
	leaq	r_site(%rip), %rsi
	movl	%ecx, (%rsi,%rdx,8)
	movl	%eax, 4(%rsi,%rdx,8)
	leal	0x7d000000(%rdx), %eax
	incl	%edx
	movl	%edx, r_sn(%rip)
12:	movl	%eax, r_line(%rip)
	leal	(%r13,%r13), %esi
	call	rblock
	movq	%rax, (%rsp)
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
1:	cmpq	%r13, %r14			/* in the order in which they are written */
	jge	3f
	movq	24(%r12), %rax
	movq	(%rax,%r14,8), %rsi
	call	rfield
	leaq	r_to(%rip), %rcx
	movl	%eax, (%rcx,%r14,4)
	movl	%eax, %ebp
	movq	32(%r12), %rax
	movq	(%rax,%r14,8), %rdi		/* itself: nothing to do */
	call	rofp
	jne	2f
	movq	16(%rdi), %rsi
	call	rfield
	cmpl	%eax, %ebp
	jne	2f
	leaq	r_to(%rip), %rcx
	movl	$-1, (%rcx,%r14,4)
	jmp	21f
2:	movq	32(%r12), %rax
	leaq	(%rax,%r14,8), %rdi
	call	rwalke
	movl	%ebp, %edi
	movl	$1, %esi
	call	rfvar
	movq	%rax, %rsi
	movq	32(%r12), %rax
	movq	(%rax,%r14,8), %rdx
	movl	$1, %edi
	call	rput
	incl	%r15d
21:	incq	%r14
	jmp	1b
3:	xorl	%r14d, %r14d
4:	cmpq	%r13, %r14
	jge	5f
	leaq	r_to(%rip), %rcx
	movl	(%rcx,%r14,4), %ebp
	incq	%r14
	testl	%ebp, %ebp
	js	4b
	movl	%ebp, %edi
	movl	$1, %esi
	call	rfvar
	movq	%rax, %rdi
	call	rvar
	movq	%rax, 8(%rsp)
	movl	%ebp, %edi
	xorl	%esi, %esi
	call	rfvar
	movq	%rax, %rsi
	movq	8(%rsp), %rdx
	movl	$2, %edi
	call	rput
	incl	%r15d
	jmp	4b
5:	movl	$88, %edi
	call	rroom
	movl	$8, (%rax)			/* true */
	movq	$1, 8(%rax)
	movq	%rax, %rsi
	movq	%rbx, %rdi
	movq	(%rsp), %rdx
	movl	%r15d, %ecx
	xorl	%r8d, %r8d
	call	rif
	movl	$1, %eax
	ROUT	24
9:	xorl	%eax, %eax
	ROUT	24

	.macro	RVIS s, e
	leaq	\s(%rip), %rax
	movq	%rax, r_s(%rip)
	leaq	\e(%rip), %rax
	movq	%rax, r_e(%rip)
	.endm

/* the loop rdi with one of its records as variables > rax the loop, that is somewhere else now; 0 nothing was done */
rrecord:
	RIN	24
	movq	%rdi, %rbx
	movl	$0, r_cn(%rip)
	movl	$0, r_bad(%rip)
	RVIS	rcand_s, rcand_e
	movl	$1, %esi
	call	rwalk
	cmpl	$0, r_bad(%rip)
	jne	8f
	movl	$0, 8(%rsp)
1:	movslq	8(%rsp), %rax			/* one after another, until one can be */
	cmpl	r_cn(%rip), %eax
	jge	8f
	incl	8(%rsp)
	leaq	r_cand(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	movq	%rdi, r_p(%rip)
	call	rbound
	testl	%eax, %eax
	je	1b
	movl	$1, r_dry(%rip)			/* most cannot be: it is looked at first, and copied when it can */
	movq	%rbx, %r12
11:	movl	$0, r_fn(%rip)
	movl	$0, r_sets(%rip)
	movq	$0, r_dec(%rip)
	RVIS	rlook_s, rlook_e
	movq	%r12, %rdi
	movl	$1, %esi
	call	rwalk
	movl	$0, r_stop(%rip)
	cmpl	$0, r_bad(%rip)
	movl	$0, r_bad(%rip)
	jne	1b
	cmpl	$0, r_dry(%rip)
	je	12f
	movl	$0, r_dry(%rip)
	movq	%rbx, %rdi
	movl	$1, %esi
	call	rcopys
	movq	%rax, %r12
	jmp	11b
12:
	cmpq	$0, r_dec(%rip)
	jne	3f
	movslq	nrecs(%rip), %r13		/* only read: the first kind of record that has all of those fields */
2:	decq	%r13
	js	1b
	movq	%r13, %rax
	shlq	$5, %rax
	addq	recs(%rip), %rax
	movq	%rax, r_dec(%rip)
	cmpl	$48, 24(%rax)
	ja	2b
	call	rall
	testl	%eax, %eax
	je	2b
	jmp	31f
3:	call	rall
	testl	%eax, %eax
	je	1b
31:	leaq	r_vars(%rip), %rdi
	movl	$RN*2, %ecx
	xorl	%eax, %eax
	rep stosq
	RVIS	rdo_s, rdo_e
	movq	%r12, %rdi
	movl	$1, %esi
	call	rwalk
	/* ?\1is(p,P){ p:x:=.. ; the loop ; p=P{..} }:{ as it was } */
	movl	4(%rbx), %eax
	movl	%eax, r_line(%rip)
	movq	r_dec(%rip), %rbp
	movl	24(%rbp), %esi
	addl	$3, %esi
	call	rblock
	movq	%rax, %r13
	xorl	%r14d, %r14d
4:	cmpl	24(%rbp), %r14d
	jge	5f
	movl	%r14d, %edi
	call	rused
	testl	%eax, %eax
	je	41f
	movl	%r14d, %edi
	call	rgive
	movq	%rax, %r15
	movl	%r14d, %edi
	xorl	%esi, %esi
	call	rfvar
	movq	%rax, %rsi
	movq	%r15, %rdx
	movl	$1, %edi
	call	rput
41:	incl	%r14d
	jmp	4b
5:	movq	r_at(%rip), %rdi		/* the loop */
	movq	%rdi, 16(%rsp)
	movq	%r12, %rsi
	movl	$16, %ecx
	rep movsq
	subq	$-128, r_at(%rip)
	cmpl	$0, r_sets(%rip)
	je	6f
	movl	$88, %edi
	call	rroom
	movq	%rax, %r15
	movl	$10, (%r15)
	movq	(%rbp), %rax
	movq	%rax, 16(%r15)
	movq	8(%rbp), %rax
	movq	%rax, 24(%r15)
	movslq	24(%rbp), %rdi
	movl	%edi, 40(%r15)
	leaq	8(,%rdi,8), %rdi
	call	rroom
	movq	%rax, 32(%r15)
	xorl	%r14d, %r14d
51:	cmpl	24(%rbp), %r14d
	jge	52f
	movl	%r14d, %edi
	xorl	%esi, %esi
	call	rfvar
	movq	%rax, %rdi
	call	rvar
	movq	32(%r15), %rcx
	movq	%rax, (%rcx,%r14,8)
	incl	%r14d
	jmp	51b
52:	movl	$2, %edi
	movq	r_p(%rip), %rsi
	movq	%r15, %rdx
	call	rput
6:	movl	$1, %esi			/* as it was, somewhere else */
	movl	$256, %edi
	call	rroom
	movq	%rax, %r15
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movl	$16, %ecx
	rep movsq
	movq	r_p(%rip), %rdi
	call	rvar
	movq	%rax, %r14
	movq	%rbp, %rdi
	call	rnum
	movq	%rax, %rdx
	movq	%r14, %rsi
	leaq	k_is(%rip), %rdi
	xorl	%ecx, %ecx
	call	rcall
	movq	%rax, %rsi
	movq	%rbx, %rdi
	movq	%r13, %rdx
	movq	r_at(%rip), %rcx
	subq	%r13, %rcx
	shrq	$7, %rcx
	movq	%r15, %r8
	call	rif
	movq	16(%rsp), %rax
	ROUT	24
8:	xorl	%eax, %eax
	ROUT	24
/* are all of r_flds fields of r_dec? > eax */
rall:	RIN
	movslq	r_fn(%rip), %rbx
1:	decq	%rbx
	js	2f
	leaq	r_flds(%rip), %rax
	movq	(%rax,%rbx,8), %rsi
	call	rfield
	testl	%eax, %eax
	jns	1b
	xorl	%eax, %eax
	ROUT
2:	movl	$1, %eax
	ROUT
/* is the field number edi wanted? All are when p gets another one > eax */
rused:	RIN
	movl	$1, %eax
	cmpl	$0, r_sets(%rip)
	jne	9f
	movl	%edi, %r12d
	movslq	r_fn(%rip), %rbx
1:	decq	%rbx
	js	2f
	leaq	r_flds(%rip), %rax
	movq	(%rax,%rbx,8), %rsi
	call	rfield
	cmpl	%eax, %r12d
	jne	1b
	movl	$1, %eax
	jmp	9f
2:	xorl	%eax, %eax
9:	ROUT
/* the field number edi of p, that is a P: when it is a number, of a kind that is known > rax */
rgive:	RIN
	movslq	%edi, %rbx
	movq	r_dec(%rip), %r12
	movq	r_p(%rip), %rdi
	call	rvar
	movq	%rax, %r13
	movq	16(%r12), %rax
	movl	(%rax,%rbx,4), %r14d
	cmpl	$1, %r14d
	je	1f
	cmpl	$3, %r14d
	je	1f
	cmpl	$4, %r14d
	je	1f
	movl	$88, %edi			/* p.f */
	call	rroom
	movl	$11, (%rax)
	movq	8(%r12), %rcx
	movq	(%rcx,%rbx,8), %rcx
	movq	%rcx, 16(%rax)
	movq	%r13, 48(%rax)
	ROUT
1:	movq	%rbx, %rdi
	call	rnum
	movq	%rax, %rdx
	movq	%r13, %rsi
	leaq	k_int(%rip), %rdi
	cmpl	$1, %r14d
	je	2f
	leaq	k_bool(%rip), %rdi
	cmpl	$3, %r14d
	je	2f
	leaq	k_flo(%rip), %rdi
2:	xorl	%ecx, %ecx
	call	rcall
	ROUT

/* ---- lists of records, one field after another ----------------------------------------------------------------------------------------- */

/* the loop rdi, `%p~list{..}`, over the numbers of the fields that it wants > rax the loop; 0 */
rcols:
	RIN	56				/* 0 list  8 the loop of numbers  16 its body  24 i  32 the condition  40 how many fields 48 first column */
	movq	%rdi, %rbx
	cmpl	$7, (%rbx)
	jne	8f
	movq	120(%rbx), %rax
	movl	(%rax), %ecx
	cmpl	$2, %ecx
	je	1f
	cmpl	$11, %ecx
	je	1f
	cmpl	$3, %ecx
	jne	8f
	movq	24(%rax), %rdi
	leaq	jk_range(%rip), %rsi
	call	rsame
	je	8f
1:	movq	112(%rbx), %rax
	movq	%rax, r_p(%rip)
	movq	64(%rbx), %r12
	movl	$1, r_dry(%rip)
	movl	$0, r_fn(%rip)
	movl	$0, r_sets(%rip)
	movl	$0, r_bad(%rip)
	movq	$0, r_dec(%rip)
	RVIS	rlook_s, rlook_e
	movq	%r12, %rdi
	movl	72(%rbx), %esi
	call	rwalk
	movl	$0, r_dry(%rip)
	movl	$0, r_stop(%rip)
	movl	r_bad(%rip), %eax
	orl	r_sets(%rip), %eax
	jne	8f
	cmpl	$0, r_fn(%rip)
	je	8f
	movslq	nrecs(%rip), %r13		/* a kind of record that has them all, and as numbers */
2:	decq	%r13
	js	8f
	movq	%r13, %rax
	shlq	$5, %rax
	addq	recs(%rip), %rax
	movq	%rax, r_dec(%rip)
	cmpl	$48, 24(%rax)
	ja	2b
	call	rall
	testl	%eax, %eax
	je	2b
	movq	r_dec(%rip), %rbp
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
3:	cmpl	24(%rbp), %r14d
	jge	4f
	movl	%r14d, %edi
	call	rused
	testl	%eax, %eax
	je	31f
	incl	%r15d
	movq	16(%rbp), %rax
	movl	(%rax,%r14,4), %eax
	cmpl	$1, %eax
	je	31f
	cmpl	$4, %eax
	jne	2b
31:	incl	%r14d
	jmp	3b
4:	cmpl	$8, %r15d
	ja	8f
	movl	%r15d, 40(%rsp)
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	rcopys
	movq	%rax, %r12
	leaq	r_vars(%rip), %rdi
	movl	$RN*2, %ecx
	xorl	%eax, %eax
	rep stosq
	RVIS	rnone, rdo_e
	movq	%r12, %rdi
	movl	72(%rbx), %esi
	call	rwalk
	movl	4(%rbx), %eax
	movl	%eax, r_line(%rip)
	movq	r_p(%rip), %rdi
	leaq	r_i(%rip), %rsi
	call	rname
	movq	%rax, 24(%rsp)
	/* the loop: p:x:=get(p:new:x, i) ... i=i+1 and what it had */
	movl	72(%rbx), %esi
	addl	%r15d, %esi
	incl	%esi
	call	rblock
	movq	%rax, 16(%rsp)
	movq	$0, 32(%rsp)
	xorl	%r14d, %r14d
5:	cmpl	24(%rbp), %r14d
	jge	6f
	movl	%r14d, %edi
	call	rused
	testl	%eax, %eax
	je	51f
	movl	%r14d, %edi
	movl	$1, %esi
	call	rfvar
	movq	%rax, %rdi
	movq	%rax, 48(%rsp)
	call	rvar
	movq	%rax, %r13
	movq	24(%rsp), %rdi
	call	rvar
	movq	%rax, %rdx
	movq	%r13, %rsi
	leaq	k_get(%rip), %rdi
	xorl	%ecx, %ecx
	call	rcall
	movq	%rax, %r15
	movl	%r14d, %edi
	xorl	%esi, %esi
	call	rfvar
	movq	%rax, %rsi
	movq	%r15, %rdx
	movl	$1, %edi
	call	rput
	leaq	k_ok(%rip), %rdi		/* and that column is there */
	movq	%r13, %rsi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	rcall
	cmpq	$0, 32(%rsp)
	je	50f
	movl	$5, %edi
	movq	32(%rsp), %rsi
	movq	%rax, %rdx
	movl	$'&', %ecx
	call	rtwo
50:	movq	%rax, 32(%rsp)
51:	incl	%r14d
	jmp	5b
6:	movq	24(%rsp), %rdi
	call	rvar
	movq	%rax, %r13
	movl	$1, %edi
	call	rnum
	movq	%rax, %rdx
	movq	%r13, %rsi
	movl	$4, %edi
	movl	$'+', %ecx
	call	rtwo
	movq	%rax, %rdx
	movl	$2, %edi
	movq	24(%rsp), %rsi
	call	rput
	movq	r_at(%rip), %rdi
	movq	%r12, %rsi
	movslq	72(%rbx), %rcx
	shlq	$4, %rcx
	rep movsq
	/* before it: i:=0 */
	movl	40(%rsp), %esi
	addl	$2, %esi
	call	rblock
	movq	%rax, %r12
	xorl	%edi, %edi
	call	rnum
	movq	%rax, %rdx
	movl	$1, %edi
	movq	24(%rsp), %rsi
	call	rput
	movl	$5, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	rput
	movq	%rax, 8(%rsp)
	movq	16(%rsp), %rcx
	movq	%rcx, 64(%rax)
	movl	72(%rbx), %ecx
	addl	40(%rsp), %ecx
	incl	%ecx
	movl	%ecx, 72(%rax)
	movq	48(%rsp), %rdi			/* i < len(a column) */
	call	rvar
	movq	%rax, %rsi
	leaq	k_len(%rip), %rdi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	rcall
	movq	%rax, %rdx
	movq	%r13, %rsi
	movl	$5, %edi
	movl	$'<', %ecx
	call	rtwo
	movq	8(%rsp), %rcx
	movq	%rax, 24(%rcx)
	xorl	%r14d, %r14d			/* and after it nobody reads the columns */
611:	cmpl	24(%rbp), %r14d
	jge	613f
	movl	%r14d, %edi
	call	rused
	testl	%eax, %eax
	je	612f
	movl	$88, %edi
	call	rroom
	movl	$7, (%rax)
	pushq	%rax
	pushq	%rax
	movl	%r14d, %edi
	movl	$1, %esi
	call	rfvar
	movq	%rax, %rsi
	popq	%rdx
	popq	%rdx
	movl	$2, %edi
	call	rput
612:	incl	%r14d
	jmp	611b
613:
	/* and before: the list, its columns, and the question */
	movl	40(%rsp), %esi
	addl	$2, %esi
	call	rblock
	movq	%rax, %r15
	movq	120(%rbx), %rax
	movl	$1, rl_more(%rip)
	cmpl	$2, (%rax)			/* a variable: from there */
	jne	60f
	movl	$0, rl_more(%rip)
	movq	16(%rax), %rax
	movq	%rax, (%rsp)
	jmp	61f
60:	movq	r_p(%rip), %rdi
	leaq	r_l(%rip), %rsi
	call	rname
	movq	%rax, (%rsp)
	movq	%rax, %rsi
	movq	120(%rbx), %rdx
	movl	$1, %edi
	call	rput
61:	xorl	%r14d, %r14d
7:	cmpl	24(%rbp), %r14d
	jge	72f
	movl	%r14d, %edi
	call	rused
	testl	%eax, %eax
	je	71f
	movq	(%rsp), %rdi
	call	rvar
	movq	%rax, %r13
	movq	8(%rbp), %rax
	movq	(%rax,%r14,8), %rdi
	call	rtext
	movq	%rax, 24(%rsp)
	movq	16(%rbp), %rax
	movslq	(%rax,%r14,4), %rdi
	call	rnum
	movq	%rax, %rcx
	movq	24(%rsp), %rdx
	movq	%r13, %rsi
	leaq	k_col(%rip), %rdi
	call	rcall
	movq	%rax, %r13
	movl	%r14d, %edi
	movl	$1, %esi
	call	rfvar
	movq	%rax, %rsi
	movq	%r13, %rdx
	movl	$1, %edi
	call	rput
71:	incl	%r14d
	jmp	7b
72:	movl	$256, %edi			/* as it was, over the same list */
	call	rroom
	movq	%rax, %r13
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movl	$16, %ecx
	rep movsq
	movq	(%rsp), %rdi
	call	rvar
	movq	%rax, 120(%r13)
	movl	$4, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	rput
	movq	%rax, %rdi
	movq	32(%rsp), %rsi
	movq	%r12, %rdx
	movl	40(%rsp), %ecx
	addl	$2, %ecx
	movq	%r13, %r8
	call	rif
	movl	$88, %edi
	call	rroom
	movl	$8, (%rax)
	movq	$1, 8(%rax)
	movq	%rax, %rsi
	movq	%rbx, %rdi
	movq	%r15, %rdx
	movl	40(%rsp), %ecx
	incl	%ecx
	addl	rl_more(%rip), %ecx
	xorl	%r8d, %r8d
	call	rif
	movq	8(%rsp), %rax
	ROUT	56
8:	movl	$0, r_bad(%rip)
	xorl	%eax, %eax
	ROUT	56

	.local	rl_more
	.comm	rl_more, 4, 4			/* 1 the list was no variable: it has one now */
/* ---- the row of a list of lists ---------------------------------------------------------------------------------------------------------- */

/* get(g, i) with g and i that do not change in the loop, first argument of get or of len: r_row */
rrow_e:
	RIN
	movq	(%rdi), %rbx
	cmpq	$0, r_row(%rip)
	jne	9f
	call	rgetlen
	testl	%eax, %eax
	je	9f
	movq	32(%rbx), %rax
	movq	(%rax), %r12
	cmpl	$3, (%r12)
	jne	9f
	cmpl	$2, 40(%r12)
	jne	9f
	movq	24(%r12), %rdi
	leaq	k_get(%rip), %rsi
	call	rsame
	jne	9f
	movq	32(%r12), %rax
	movq	(%rax), %rdi
	cmpl	$2, (%rdi)
	jne	9f
	movq	16(%rdi), %rdi
	call	rfixed
	testl	%eax, %eax
	je	9f
	movq	32(%r12), %rax
	movq	8(%rax), %rdi
	cmpl	$0, (%rdi)
	je	1f
	cmpl	$2, (%rdi)
	jne	9f
	movq	16(%rdi), %rdi
	call	rfixed
	testl	%eax, %eax
	je	9f
1:	movq	%r12, r_row(%rip)
9:	xorl	%eax, %eax
	ROUT
/* rbx a call of get or len > eax */
rgetlen:
	xorl	%eax, %eax
	cmpl	$3, (%rbx)
	jne	9f
	cmpl	$1, 40(%rbx)
	jl	9f
	movq	24(%rbx), %rdi
	leaq	k_get(%rip), %rsi
	call	rsame
	je	1f
	leaq	k_len(%rip), %rsi
	call	rsame
	je	1f
	xorl	%eax, %eax
	ret
1:	movl	$1, %eax
9:	ret
/* is the variable rdi there before the loop r_loop, and does nothing in it write it? > eax */
rfixed:
	RIN
	movq	%rdi, %rbx
	call	rbound
	testl	%eax, %eax
	je	9f
	pushq	r_s(%rip)
	pushq	r_e(%rip)
	leaq	rset_s(%rip), %rcx
	movq	%rcx, r_s(%rip)
	leaq	rvar_e(%rip), %rcx
	movq	%rcx, r_e(%rip)
	pushq	r_want(%rip)
	pushq	r_want(%rip)
	movq	%rbx, r_want(%rip)
	movl	$0, r_found(%rip)
	movq	r_loop(%rip), %rdi
	movl	$1, %esi
	call	rwalk
	popq	r_want(%rip)
	popq	r_want(%rip)
	popq	r_e(%rip)
	popq	r_s(%rip)
	movl	r_found(%rip), %eax
	xorl	$1, %eax
9:	ROUT
rset_s:	cmpl	$2, (%rdi)
	jne	rvar_s
	movq	8(%rdi), %rdi
	movq	r_want(%rip), %rsi
	call	rsame
	jne	rnone
	movl	$1, r_found(%rip)
	jmp	rnone
/* and those that are the same one are the variable r_p */
rrdo_e:
	RIN
	movq	%rdi, %r13
	movq	(%rdi), %rbx
	cmpl	$3, (%rbx)
	jne	9f
	cmpl	$2, 40(%rbx)
	jne	9f
	movq	24(%rbx), %rdi
	leaq	k_get(%rip), %rsi
	call	rsame
	jne	9f
	movq	r_row(%rip), %r12
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	movq	32(%r12), %rcx
	movq	(%rcx), %rsi
	cmpl	$2, (%rdi)
	jne	9f
	movq	16(%rdi), %rdi
	movq	16(%rsi), %rsi
	call	rsame
	jne	9f
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	movq	32(%r12), %rcx
	movq	8(%rcx), %rsi
	movl	(%rdi), %eax
	cmpl	%eax, (%rsi)
	jne	9f
	testl	%eax, %eax
	jne	1f
	movq	8(%rdi), %rax
	cmpq	%rax, 8(%rsi)
	jne	9f
	jmp	2f
1:	movq	16(%rdi), %rdi
	movq	16(%rsi), %rsi
	call	rsame
	jne	9f
2:	movq	r_p(%rip), %rdi
	call	rvar
	movq	%rax, (%r13)
	movl	$1, %eax
	ROUT
9:	xorl	%eax, %eax
	ROUT

/* the loop rdi with its first row before it > rax the loop; 0 */
rrow:
	RIN
	movq	%rdi, %rbx
	movq	%rdi, r_loop(%rip)
	movq	$0, r_row(%rip)
	movl	$0, r_bad(%rip)
	RVIS	rnone, rrow_e
	movl	$1, %esi
	call	rwalk
	cmpl	$0, r_bad(%rip)
	jne	8f
	movq	r_row(%rip), %r12
	testq	%r12, %r12
	je	8f
	cmpl	$70, r_rows(%rip)
	ja	8f
	movslq	r_rows(%rip), %rdi		/* its name: g:number */
	incl	r_rows(%rip)
	addl	$'0', %edi
	pushq	%rdi
	movq	%rsp, %rsi
	movq	32(%r12), %rax
	movq	(%rax), %rax
	movq	16(%rax), %rdi
	call	rname
	popq	%rdi
	movq	%rax, r_p(%rip)
	movq	%rbx, %rdi
	movl	$1, %esi
	call	rcopys
	movq	%rax, %r13
	RVIS	rnone, rrdo_e
	movq	%r13, %rdi
	movl	$1, %esi
	call	rwalk
	movl	4(%rbx), %eax
	movl	%eax, r_line(%rip)
	movl	$2, %esi
	call	rblock
	movq	%rax, %r14
	movq	32(%r12), %rax
	movq	(%rax), %rsi
	movq	8(%rax), %rdx
	leaq	k_row(%rip), %rdi
	xorl	%ecx, %ecx
	call	rcall
	movq	%rax, %rdx
	movq	r_p(%rip), %rsi
	movl	$1, %edi
	call	rput
	movl	$256, %edi
	call	rroom
	movq	%rax, %r15
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movl	$16, %ecx
	rep movsq
	movq	r_p(%rip), %rdi
	call	rvar
	movq	%rax, %rsi
	leaq	k_ok(%rip), %rdi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	rcall
	movq	%rax, %r12
	movl	$4, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	rput
	movq	%rax, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	movl	$1, %ecx
	movq	%r15, %r8
	call	rif
	movl	$88, %edi
	call	rroom
	movl	$8, (%rax)
	movq	$1, 8(%rax)
	movq	%rax, %rsi
	movq	%rbx, %rdi
	movq	%r14, %rdx
	movl	$2, %ecx
	xorl	%r8d, %r8d
	call	rif
	movq	%r13, %rax
	ROUT
8:	movl	$0, r_bad(%rip)
	xorl	%eax, %eax
	ROUT

/* ---- a sum --------------------------------------------------------------------------------------------------------------------------- */

/* the loop rbx is `@j<n{t=t+get(xs,j) j=j+1}`: `?j==0&&len(xs)==n{%x~xs{t=t+x} j=n}:{as it was}`, and all of them are added at once > rax the loop, 0 */
rsum:
	RIN	24				/* 0 j  8 n  16 get(xs,j) */
	movq	%rdi, %rbx
	cmpl	$5, (%rbx)
	jne	8f
	cmpl	$2, 72(%rbx)
	jne	8f
	movq	24(%rbx), %r12
	cmpl	$5, (%r12)
	jne	8f
	cmpb	$'<', 64(%r12)
	jne	8f
	movq	48(%r12), %rax
	cmpl	$2, (%rax)
	jne	8f
	movq	16(%rax), %rax
	movq	%rax, (%rsp)
	movq	56(%r12), %rax
	movq	%rax, 8(%rsp)
	cmpl	$0, (%rax)			/* n: a number, or a variable that is not t */
	je	1f
	cmpl	$2, (%rax)
	jne	8f
1:	movq	64(%rbx), %r13
	cmpl	$2, (%r13)
	jne	8f
	cmpl	$2, 128(%r13)
	jne	8f
	movq	128+8(%r13), %rdi		/* j = j + 1 */
	movq	(%rsp), %rsi
	call	rsame
	jne	8f
	movq	128+16(%r13), %rdi
	cmpl	$4, (%rdi)
	jne	8f
	cmpb	$'+', 64(%rdi)
	jne	8f
	movq	56(%rdi), %rax
	cmpl	$0, (%rax)
	jne	8f
	cmpq	$1, 8(%rax)
	jne	8f
	movq	48(%rdi), %rax
	cmpl	$2, (%rax)
	jne	8f
	movq	16(%rax), %rdi
	call	rsame
	jne	8f
	movq	16(%r13), %r14			/* t = t + get(xs, j) */
	cmpl	$4, (%r14)
	jne	8f
	cmpb	$'+', 64(%r14)
	jne	8f
	movq	48(%r14), %rax
	cmpl	$2, (%rax)
	jne	8f
	movq	16(%rax), %rdi
	movq	8(%r13), %rsi
	call	rsame
	jne	8f
	movq	(%rsp), %rdi			/* t is not j, nor n, nor the list */
	call	rsame
	je	8f
	movq	8(%rsp), %rax
	cmpl	$2, (%rax)
	jne	2f
	movq	16(%rax), %rdi
	call	rsame
	je	8f
2:	movq	56(%r14), %r15
	movq	%r15, 16(%rsp)
	cmpl	$3, (%r15)
	jne	8f
	cmpl	$2, 40(%r15)
	jne	8f
	movq	24(%r15), %rdi
	leaq	k_get(%rip), %rsi
	call	rsame
	jne	8f
	movq	32(%r15), %rcx
	movq	(%rcx), %rax
	cmpl	$2, (%rax)
	jne	8f
	movq	16(%rax), %rdi
	movq	%rdi, r_p(%rip)
	movq	8(%r13), %rsi
	call	rsame
	je	8f
	movq	(%rsp), %rsi
	call	rsame
	je	8f
	movq	32(%r15), %rcx
	movq	8(%rcx), %rax
	cmpl	$2, (%rax)
	jne	8f
	movq	16(%rax), %rdi
	call	rsame
	jne	8f
	movq	r_p(%rip), %rdi
	call	rbound
	testl	%eax, %eax
	je	8f
	/* it is one */
	movq	r_p(%rip), %rdi
	leaq	r_i(%rip), %rsi
	call	rname
	movq	%rax, %rbp			/* x */
	movl	4(%r13), %eax
	movl	%eax, r_line(%rip)
	movl	$1, %esi
	call	rblock
	movq	%rax, %r15
	movq	%rbp, %rdi
	call	rvar
	movq	%rax, %rdx
	movq	48(%r14), %rsi
	movl	$4, %edi
	movl	$'+', %ecx
	call	rtwo
	movq	%rax, %rdx
	movq	8(%r13), %rsi
	movl	$2, %edi
	call	rput
	movl	4(%rbx), %eax
	movl	%eax, r_line(%rip)
	movl	$2, %esi
	call	rblock
	movq	%rax, %r14
	movl	$7, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	rput
	movq	%rax, %r13
	movq	%r15, 64(%r13)
	movl	$1, 72(%r13)
	movq	%rbp, 112(%r13)
	movq	r_p(%rip), %rdi
	call	rvar
	movq	%rax, 120(%r13)
	movl	$2, %edi
	movq	(%rsp), %rsi
	movq	8(%rsp), %rdx
	call	rput
	movl	$256, %edi
	call	rroom
	movq	%rax, %r15
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movl	$16, %ecx
	rep movsq
	movq	r_p(%rip), %rdi			/* the question */
	call	rvar
	movq	%rax, %rsi
	leaq	k_len(%rip), %rdi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	rcall
	movq	%rax, %rsi
	movq	8(%rsp), %rdx
	movl	$5, %edi
	movl	$'=', %ecx
	call	rtwo
	movq	%rax, %rbp
	xorl	%edi, %edi
	call	rnum
	movq	%rax, %rdx
	movq	48(%r12), %rsi
	movl	$5, %edi
	movl	$'=', %ecx
	call	rtwo
	movq	%rax, %rsi
	movq	%rbp, %rdx
	movl	$5, %edi
	movl	$'&', %ecx
	call	rtwo
	movq	%rax, %rbp
	movq	r_p(%rip), %rdi			/* and it is a list */
	call	rvar
	movq	%rax, %rsi
	leaq	k_ok(%rip), %rdi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	rcall
	movq	%rax, %rsi
	movq	%rbp, %rdx
	movl	$5, %edi
	movl	$'&', %ecx
	call	rtwo
	movq	%rax, %rsi
	movq	%rbx, %rdi
	movq	%r14, %rdx
	movl	$2, %ecx
	movq	%r15, %r8
	call	rif
	movq	%r13, %rax
	ROUT	24
8:	xorl	%eax, %eax
	ROUT	24

/* ---- a list that gets records ----------------------------------------------------------------------------------------------------------------
 *
 *     @i<n{ .. ps=push(ps,P{x:i y:i*3 name:"p"}) .. }    ps:x:=[] ps:y:=[]  @i<n{ .. ps:x=push(ps:x,i) ps:y=push(ps:y,i*3) .. }  ps=\1rows(ps,P{x:ps:x y:ps:y name:"p"})
 *
 * when the loop does not look at ps, and each field is a number, or always the same text. Then opt.S sees a loop of numbers and lists of them.
 */
/* what each statement and each expression says about it. r_dry 1 they are only looked at: who finds what cannot be sets r_bad */
rmk_s:
	RIN
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$2, %eax
	ja	3f
	movq	16(%rbx), %r12
	testq	%r12, %r12
	je	9f
	cmpl	$2, %eax
	jne	1f
	call	rmk_q
	testl	%eax, %eax
	jne	5f
1:	cmpq	$0, r_p(%rip)			/* another thing goes to it */
	je	9f
	movq	8(%rbx), %rdi
	movq	r_p(%rip), %rsi
	testq	%rdi, %rdi
	je	9f
	call	rsame
	je	8f
	jmp	9f
3:	cmpl	$7, %eax
	jne	9f
	cmpq	$0, r_p(%rip)
	je	9f
	movq	112(%rbx), %rdi
	movq	r_p(%rip), %rsi
	call	rsame
	jne	9f
8:	movl	$1, r_bad(%rip)
9:	xorl	%eax, %eax
	ROUT
5:	movq	32(%r12), %rax			/* a record for it. What it has inside is looked at too */
	movq	8(%rax), %rbp
	xorl	%r14d, %r14d
51:	cmpl	40(%rbp), %r14d
	jge	52f
	movq	32(%rbp), %rax
	leaq	(%rax,%r14,8), %rdi
	call	rwalke
	incl	%r14d
	jmp	51b
52:	cmpl	$0, r_bad(%rip)
	jne	7f
	cmpl	$0, r_dry(%rip)
	jne	7f
	movl	4(%rbx), %eax			/* written again: one push for each number */
	movl	%eax, r_line(%rip)
	movl	40(%rbp), %esi
	call	rblock
	movq	%rax, %r15
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
6:	cmpl	40(%rbp), %r14d
	jge	62f
	movq	32(%rbp), %rax
	movq	(%rax,%r14,8), %rdx
	cmpl	$1, (%rdx)
	je	61f
	pushq	%rdx
	pushq	%rdx
	movq	24(%rbp), %rax
	movq	(%rax,%r14,8), %rsi
	call	rmk_col
	movq	%rax, %r12
	movq	%rax, %rdi
	call	rvar
	movq	%rax, %rsi
	popq	%rdx
	popq	%rdx
	leaq	n_push(%rip), %rdi
	xorl	%ecx, %ecx
	call	rcall
	movq	%rax, %rdx
	movq	%r12, %rsi
	movl	$2, %edi
	call	rput
	incl	%r13d
61:	incl	%r14d
	jmp	6b
62:	movl	$88, %edi
	call	rroom
	movl	$8, (%rax)
	movq	$1, 8(%rax)
	movq	%rax, %rsi
	movq	%rbx, %rdi
	movq	%r15, %rdx
	movl	%r13d, %ecx
	xorl	%r8d, %r8d
	call	rif
7:	movl	$1, %eax
	ROUT
/* is the statement rbx, that gives r12, a push of a record to itself, as the other ones? > eax. The first one says which: r_p, r_mk */
rmk_q:
	pushq	%r13
	pushq	%r14
	pushq	%rbp
	cmpl	$3, (%r12)
	jne	8f
	cmpl	$2, 40(%r12)
	jne	8f
	movq	24(%r12), %rdi
	leaq	n_push(%rip), %rsi
	call	rsame
	jne	8f
	movq	32(%r12), %rax
	movq	8(%rax), %rbp
	movq	(%rax), %rax
	cmpl	$2, (%rax)
	jne	8f
	cmpl	$10, (%rbp)
	jne	8f
	movq	16(%rax), %rdi
	movq	8(%rbx), %rsi
	call	rsame
	jne	8f
	cmpq	$0, r_p(%rip)
	jne	1f
	cmpl	$0, r_dry(%rip)
	je	8f
	movq	16(%rbp), %rdi
	call	rdecl
	testq	%rax, %rax
	je	8f
	movq	%rax, r_dec(%rip)
	movl	40(%rbp), %ecx
	cmpl	24(%rax), %ecx
	jne	8f
	decl	%ecx
	cmpl	$8, %ecx
	jae	8f
	movq	8(%rbx), %rdi
	call	rmk_here
	testl	%eax, %eax
	je	8f
	movq	8(%rbx), %rax
	movq	%rax, r_p(%rip)
	movq	%rbp, r_mk(%rip)
	jmp	2f
1:	movq	8(%rbx), %rdi
	movq	r_p(%rip), %rsi
	call	rsame
	jne	8f
	cmpq	%rbp, r_mk(%rip)
	je	7f
	movq	r_mk(%rip), %rax		/* another one, the same fields in the same places */
	movq	16(%rax), %rdi
	movq	16(%rbp), %rsi
	call	rsame
	jne	8f
	movq	r_mk(%rip), %rax
	movl	40(%rax), %eax
	cmpl	%eax, 40(%rbp)
	jne	8f
2:	cmpl	$0, r_dry(%rip)
	je	7f
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d			/* how many are numbers */
3:	cmpl	40(%rbp), %r13d
	jge	6f
	movq	24(%rbp), %rax
	movq	(%rax,%r13,8), %rdi
	movq	r_mk(%rip), %rax
	movq	24(%rax), %rax
	movq	(%rax,%r13,8), %rsi
	call	rsame
	jne	5f
	movq	24(%rbp), %rax
	movq	(%rax,%r13,8), %rsi
	call	rfield				/* > which one of its kind, or -1 */
	testl	%eax, %eax
	js	5f
	movq	r_dec(%rip), %rcx
	movq	16(%rcx), %rcx
	movslq	%eax, %rdx
	movl	(%rcx,%rdx,4), %edx
	movq	32(%rbp), %rax
	movq	(%rax,%r13,8), %rdi
	cmpl	$1, (%rdi)
	je	4f
	incl	%r14d
	cmpl	$1, %edx
	je	31f
	cmpl	$4, %edx
	jne	5f
31:	incl	%r13d
	jmp	3b
4:	cmpl	$1, %edx			/* a text */
	je	5f
	cmpl	$3, %edx
	je	5f
	cmpl	$4, %edx
	je	5f
	movq	16(%rdi), %rdi
	movq	r_mk(%rip), %rax
	movq	32(%rax), %rax
	movq	(%rax,%r13,8), %rax
	cmpl	$1, (%rax)
	jne	5f
	movq	16(%rax), %rsi
	call	rsame
	je	31b
5:	movl	$1, r_bad(%rip)
	jmp	8f
6:	testl	%r14d, %r14d
	je	5b
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%rbp
	popq	%r14
	popq	%r13
	ret
rmk_e:
	movq	(%rdi), %rax
	movl	(%rax), %ecx
	cmpl	$12, %ecx
	je	1f
	cmpl	$13, %ecx
	je	1f
	cmpl	$14, %ecx
	je	1f
	cmpl	$15, %ecx
	je	1f
	cmpl	$2, %ecx
	jne	2f
	cmpl	$2, r_dry(%rip)			/* the second time: who is it */
	jne	2f
	movq	16(%rax), %rdi
	movq	r_p(%rip), %rsi
	subq	$8, %rsp
	call	rsame
	leaq	8(%rsp), %rsp
	jne	2f
1:	movl	$1, r_bad(%rip)
2:	xorl	%eax, %eax
	ret
/* the variable of the field rsi */
rmk_col:
	movq	r_p(%rip), %rdi
	jmp	rname
/* does the variable rdi begin in the loop that we are in, or in no loop? > eax */
rmk_here:
	RIN
	movq	%rdi, %rbx
	movslq	r_n(%rip), %r12
	leaq	r_names(%rip), %r13
1:	decq	%r12
	cmpl	r_lb(%rip), %r12d
	jl	2f
	movq	(%r13,%r12,8), %rsi
	movq	%rbx, %rdi
	call	rsame
	jne	1b
	movl	$1, %eax
	ROUT
2:	xorl	%eax, %eax
	ROUT
/* the loop rdi > rax it, that is somewhere else now, or 0 */
rmakes:
	RIN	8
	movq	%rdi, %rbx
	movq	$0, r_p(%rip)
	movl	$0, r_bad(%rip)
	movl	$0, r_stop(%rip)
	movl	$1, r_dry(%rip)
	RVIS	rmk_s, rmk_e
	movl	$1, %esi
	call	rwalk
	cmpl	$0, r_bad(%rip)
	jne	8f
	cmpq	$0, r_p(%rip)
	je	8f
	movl	$2, r_dry(%rip)
	movq	%rbx, %rdi
	movl	$1, %esi
	call	rwalk
	cmpl	$0, r_bad(%rip)
	jne	8f
	movq	r_mk(%rip), %rbp
	movq	%rbx, %rdi
	movl	$1, %esi
	call	rcopys
	movq	%rax, %r12
	movl	$0, r_dry(%rip)
	movq	%r12, %rdi
	movl	$1, %esi
	call	rwalk
	movl	4(%rbx), %eax
	movl	%eax, r_line(%rip)
	movl	$88, %edi			/* the record of the lists */
	call	rroom
	movq	%rax, %r13
	movq	%rax, %rdi
	movq	%rbp, %rsi
	movl	$11, %ecx
	rep	movsq
	movslq	40(%rbp), %rdi
	shlq	$3, %rdi
	addq	$8, %rdi
	call	rroom
	movq	%rax, 32(%r13)
	movl	40(%rbp), %esi
	addl	$2, %esi
	call	rblock
	movq	%rax, %r14
	xorl	%r15d, %r15d
1:	cmpl	40(%rbp), %r15d
	jge	3f
	movq	32(%rbp), %rax
	movq	(%rax,%r15,8), %rdx
	cmpl	$1, (%rdx)
	je	2f
	movq	24(%rbp), %rax
	movq	(%rax,%r15,8), %rsi
	call	rmk_col
	movq	%rax, (%rsp)
	movl	$88, %edi
	call	rroom
	movl	$7, (%rax)			/* [] */
	movq	%rax, %rdx
	movq	(%rsp), %rsi
	movl	$1, %edi
	call	rput
	movq	(%rsp), %rdi
	call	rbind
	movq	(%rsp), %rdi
	call	rvar
	movq	%rax, %rdx
2:	movq	32(%r13), %rax
	movq	%rdx, (%rax,%r15,8)
	incl	%r15d
	jmp	1b
3:	movq	r_at(%rip), %rdi		/* the loop */
	movq	%rdi, (%rsp)
	movq	%r12, %rsi
	movl	$16, %ecx
	rep	movsq
	subq	$-128, r_at(%rip)
	movq	r_p(%rip), %rdi
	call	rvar
	movq	%rax, %rsi
	movq	%r13, %rdx
	leaq	k_rows(%rip), %rdi
	xorl	%ecx, %ecx
	call	rcall
	movq	%rax, %rdx
	movq	r_p(%rip), %rsi
	movl	$2, %edi
	call	rput
	movl	$88, %edi
	call	rroom
	movl	$8, (%rax)
	movq	$1, 8(%rax)
	movq	%rax, %rsi
	movq	%r14, %rdx
	movq	r_at(%rip), %rcx
	subq	%r14, %rcx
	shrq	$7, %rcx
	movq	%rbx, %rdi
	xorl	%r8d, %r8d
	call	rif
	movq	(%rsp), %rax
	ROUT	8
8:	movl	$0, r_bad(%rip)
	movl	$0, r_dry(%rip)
	xorl	%eax, %eax
	ROUT	8
	.local	r_mk, r_lb
	.comm	r_mk, 8, 8			/* the first of those records */
	.comm	r_lb, 4, 4			/* the names from here on are of the loop that we are in */

/* what those lists have goes to the variable rdi, a list: rsi the name of the record, rdx 16 for each field (its name, the variable of its list or the
 * text), ecx how many, r8d which ones are texts */
	.globl	nat_rows
	.type	nat_rows, @function
nat_rows:
	RIN	56+48*8				/* 0 the name  8 texts  16 how many records  24 room  56 a record */
	movq	%rdi, %rbx
	movq	%rdx, %r12
	movl	%ecx, %r13d
	movq	%rsi, (%rsp)
	movl	%r8d, 8(%rsp)
	xorl	%r14d, %r14d
	movl	$1, %r15d			/* all of them are numbers here */
	movabsq	$9223372036854775807, %rax
	movq	%rax, 24(%rsp)
1:	cmpl	%r13d, %r14d
	jge	2f
	btl	%r14d, 8(%rsp)
	jc	13f
	movq	%r14, %rax
	shlq	$4, %rax
	movq	8(%r12,%rax), %rdi
	movslq	32(%rdi), %rcx
	movq	%rcx, 16(%rsp)
	testq	%rcx, %rcx
	je	.Lnw_out
	call	nat_wide
	movl	(%rdi), %eax
	subl	$44, %eax			/* PKI PKF */
	cmpl	$1, %eax
	jbe	11f
	xorl	%r15d, %r15d
11:	movq	8(%rdi), %rax
	cmpq	24(%rsp), %rax
	cmovgq	24(%rsp), %rax
	movq	%rax, 24(%rsp)
13:	incl	%r14d
	jmp	1b
2:	testl	%r15d, %r15d
	je	5f
	cmpl	$4, (%rbx)
	jne	5f
	cmpl	$0, 32(%rbx)
	jne	5f
	cmpl	$0, gc_on(%rip)
	je	5f
	leal	(%r13,%r13,2), %edi
	leal	24(,%rdi,8), %edi
	call	aalloc
	movq	%rax, %rbp
	movq	(%rsp), %rax
	movq	%rax, (%rbp)
	movq	%r13, 8(%rbp)
	movq	$0, 16(%rbp)
	xorl	%r14d, %r14d
3:	cmpl	%r13d, %r14d
	jge	4f
	movq	%r14, %rax
	shlq	$4, %rax
	leaq	(%r12,%rax), %rsi
	leaq	(%r14,%r14,2), %rax
	leaq	24(%rbp,%rax,8), %r15
	movq	(%rsi), %rax
	movq	%rax, (%r15)
	movq	8(%rsi), %rdi
	btl	%r14d, 8(%rsp)
	jc	32f
	movl	(%rdi), %eax
	subl	$44, %eax
	leaq	1(,%rax,4), %rax		/* 1 or 5 */
	movq	%rax, 8(%r15)
	movq	24(%rdi), %rax
	movq	%rax, 16(%r15)
	cmpq	$1, 16(%rdi)
	je	31f
	movq	$1, 16(%rbp)			/* somebody else has it: it stays */
31:	movq	$4, (%rdi)			/* that variable has nothing now */
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 32(%rdi)
	incl	%r14d
	jmp	3b
32:	movq	$2, 8(%r15)
	movq	%rdi, 32(%rsp)
	movq	24(%rsp), %rdi
	shlq	$3, %rdi
	call	aalloc
	movq	%rax, 16(%r15)
	movq	%rax, %rdi
	movq	32(%rsp), %rax
	movq	16(%rsp), %rcx
	rep	stosq
	incl	%r14d
	jmp	3b
4:	movq	$49, (%rbx)			/* PKR */
	movq	24(%rsp), %rax
	movq	%rax, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%rbp, 24(%rbx)
	movq	16(%rsp), %rax
	movq	%rax, 32(%rbx)
	jmp	.Lnw_out
5:	xorl	%r15d, %r15d			/* one after another */
51:	cmpq	16(%rsp), %r15
	jge	.Lnw_out
	xorl	%r14d, %r14d
52:	cmpl	%r13d, %r14d
	jge	56f
	leaq	(%r14,%r14,2), %rbp
	shlq	$4, %rbp
	leaq	56(%rsp,%rbp), %rbp
	movq	%r14, %rax
	shlq	$4, %rax
	leaq	(%r12,%rax), %rsi
	movq	(%rsi), %rax
	movq	%rax, (%rbp)
	movq	8(%rsi), %rsi
	btl	%r14d, 8(%rsp)
	jc	54f
	leaq	8(%rbp), %rdi
	movq	%r15, %rdx
	call	nat_get
	jmp	55f
54:	movq	$2, 8(%rbp)
	movq	$0, 16(%rbp)
	movq	%rsi, 24(%rbp)
	movq	$0, 32(%rbp)
	movq	$0, 40(%rbp)
55:	incl	%r14d
	jmp	52b
56:	movq	%rbx, %rdi
	movq	(%rsp), %rsi
	leaq	56(%rsp), %rdx
	movl	%r13d, %ecx
	call	nat_pushrec
	incq	%r15
	jmp	51b
.Lnw_out:
	ROUT	56+48*8

/* ---- all of a function ------------------------------------------------------------------------------------------------------------------- */

/* the statements rdi, esi of them */
rdo:
	RIN
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movl	r_n(%rip), %r13d		/* the names of a block end with it */
	incl	r_deep(%rip)
	cmpl	$200, r_deep(%rip)
	ja	9f
1:	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	2f
	cmpl	$4, %eax
	jb	8f
	je	4f
	cmpl	$7, %eax
	ja	8f
	cmpl	$6, %eax
	je	6f
	movq	%rbx, %rdi
	call	rloop
8:	subq	$-128, %rbx
	jmp	1b
9:	decl	r_deep(%rip)
	movl	%r13d, r_n(%rip)
	ROUT
2:	movq	8(%rbx), %rdi
	call	rbind
	jmp	8b
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	rdo
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8b
	call	rdo
	jmp	8b
6:	movslq	104(%rbx), %r14
61:	decq	%r14
	js	8b
	movq	88(%rbx), %rdx
	movq	(%rdx,%r14,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%r14,4), %esi
	call	rdo
	jmp	61b
rbind:	movslq	r_n(%rip), %rax
	cmpl	$510, %eax
	jae	1f
	leaq	r_names(%rip), %rcx
	movq	%rdi, (%rcx,%rax,8)
	incl	r_n(%rip)
1:	ret
/* the loop rdi, and then those inside of what it is now */
rloop:
	RIN
	movq	%rdi, %rbx
	movl	r_n(%rip), %r13d
	movl	r_lb(%rip), %r14d
	movl	$2, %r12d			/* lists that get records */
5:	movq	%rbx, %rdi
	call	rmakes
	testq	%rax, %rax
	je	6f
	movq	%rax, %rbx
	decl	%r12d
	jne	5b
6:	movl	$6, %r12d
1:	movq	%rbx, %rdi			/* a record at a time, a row at a time */
	call	rrecord
	testq	%rax, %rax
	jne	2f
	movq	%rbx, %rdi
	call	rcols
	testq	%rax, %rax
	jne	2f
	movq	%rbx, %rdi
	call	rrow
	testq	%rax, %rax
	je	3f
	movq	%rax, %rbx
	movq	r_p(%rip), %rdi			/* the row is there for sure */
	call	rbind
	movq	%rbx, %rax
2:	movq	%rax, %rbx
	decl	%r12d
	jne	1b
3:	movq	%rbx, %rdi
	call	rsum
	testq	%rax, %rax
	je	31f
	movl	%r13d, r_n(%rip)
	ROUT
31:	cmpl	$7, (%rbx)
	jne	4f
	movq	112(%rbx), %rdi
	call	rbind
4:	movl	r_n(%rip), %eax
	movl	%eax, r_lb(%rip)
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	rdo
	movl	%r13d, r_n(%rip)
	movl	%r14d, r_lb(%rip)
	ROUT

/* the function rdi, before it is compiled for the first time */
	.globl	recs_fn
	.type	recs_fn, @function
recs_fn:
	RIN
	movq	%rdi, %rbx
	cmpb	$0, 75(%rbx)
	jne	9f
	movl	dbg_on(%rip), %eax
	orl	prof_on(%rip), %eax
	orl	nat_checks(%rip), %eax
	orl	task_on(%rip), %eax
	jne	9f
	cmpb	$0, 72(%rbx)
	jne	9f
	cmpl	$-1, jplain(%rip)		/* a closure may write what is not its own */
	je	9f
	movb	$1, 75(%rbx)
	movq	%rbx, r_f(%rip)
	movl	$0, r_n(%rip)
	movl	$0, r_deep(%rip)
	movl	$0, r_lb(%rip)
	movl	$0, r_rows(%rip)
	movq	80(%rbx), %rdi			/* a closure in it may write any of its variables */
	movl	88(%rbx), %esi
	movl	$0, r_bad(%rip)
	RVIS	rnone, rclos_e
	movl	$0, r_found(%rip)
	call	rwalk
	cmpl	$0, r_found(%rip)
	jne	9f
	cmpl	$0, task_used(%rip)
	je	11f
	movq	%rbx, %rdi
	call	task_keep
11:	xorl	%r12d, %r12d
1:	cmpl	32(%rbx), %r12d
	jge	2f
	movslq	%r12d, %rax
	shlq	$4, %rax
	addq	24(%rbx), %rax
	movq	(%rax), %rdi
	call	rbind
	incl	%r12d
	jmp	1b
2:	leaq	i_know(%rip), %rdi
	xorl	%eax, %eax
	movl	$512, %ecx
	rep stosq
	movl	$0, i_n(%rip)
	movl	$0, i_in(%rip)
	movl	$0, i_dep(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	rins
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	rdo
9:	ROUT
rclos_e:
	movq	(%rdi), %rax
	cmpl	$12, (%rax)
	jne	rnone
	movl	$1, r_found(%rip)
	movl	$1, %eax
	ret

/* ---- a function of a text or a record, written in the loop that calls it -------------------------------------------------------------------
 *
 *     @i<n{ t=t+colour(s,i) .. }   @i<n{ ?true{ \2a:i:=i  \2a::=0  \2a:c:=str_packed(s,\2a:i)/8  ?\2a:c<48{\2a::=1}:{ .. }  t=t+\2a: } .. }
 *
 * opt.S writes those of numbers alone. Here a call that is worked out always, and before anything that somebody can see, goes before its statement: what it
 * is given that is a variable takes the place of the parameter, and for the rest there is a variable. `?c{^a} rest` is `?c{r=a}:{rest}`. The lines are marks
 * of both functions (r_site), so an error says the one that it was in. */
	.set	IMAX, 32				/* names of its own */
	.bss
	.balign	8
i_in:	.skip	4				/* how many loops we are in */
i_dep:	.skip	4				/* functions one in another */
i_n:	.skip	4				/* how many were written, in all */
i_vn:	.skip	4
i_fn:	.skip	8				/* the function, the call, the names of its own */
i_call:	.skip	8
i_v:	.skip	8*IMAX
i_pre:	.skip	8				/* what its names begin with, and the name of its answer */
i_res:	.skip	8
i_line:	.skip	8				/* the line of the call */
i_at:	.skip	8				/* the statements that go before: so many, and room */
i_an:	.skip	8
i_aset:	.skip	8				/* the parameters that it changes, a bit each */
i_cnt:	.skip	8
i_tn:	.skip	8				/* names whose kind is being looked for */
i_t:	.skip	8*16
i_know:	.skip	16*256				/* names that somebody asked for: rknown */
	.text

/* what is known of the name rdi in this function > rax: 8 is it a variable  9 its kind, or -1 nobody asked */
rknown:
	RIN
	movq	%rdi, %rbx
	xorl	%eax, %eax
	xorl	%ecx, %ecx
1:	movzbl	(%rbx,%rcx), %edx
	testl	%edx, %edx
	je	2f
	imull	$31, %eax, %eax
	addl	%edx, %eax
	incl	%ecx
	jmp	1b
2:	andl	$255, %eax
	shll	$4, %eax
	leaq	i_know(%rip), %r12
	addq	%rax, %r12
	movq	(%r12), %rsi
	testq	%rsi, %rsi
	je	3f
	movq	%rbx, %rdi
	call	rsame
	je	9f
3:	movq	%rbx, %rdi
	call	risvar
	movq	%rbx, (%r12)
	movb	%al, 8(%r12)
	movb	$-1, 9(%r12)
9:	movq	%r12, %rax
	ROUT

/* the statements rdi, esi of them: with the calls of the loops that there are */
rins:
	RIN
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$3, %eax
	jbe	2f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$6, %eax
	jne	8f
	movslq	104(%rbx), %r14
61:	decq	%r14
	js	8f
	movq	88(%rbx), %rdx
	movq	(%rdx,%r14,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%r14,4), %esi
	call	rins
	jmp	61b
2:	leaq	16(%rbx), %rsi
	jmp	3f
5:	incl	i_in(%rip)
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	rins
	decl	i_in(%rip)
	jmp	8f
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	rins
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	41f
	call	rins
41:	leaq	24(%rbx), %rsi
3:	cmpl	$0, i_in(%rip)
	je	8f
	movq	%rbx, %rdi
	call	rhoist
8:	subq	$-128, %rbx
	jmp	1b
9:	ROUT

/* the statement rdi, whose expression is at the place rsi: the calls that can be go before it, and it is `?true{ those, it }` */
rhoist:
	RIN
	cmpq	$0, (%rsi)
	je	9f
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	$0, i_an(%rip)
	movl	4(%rbx), %eax
	movl	%eax, i_line(%rip)
	movq	%r12, %rdi
	call	rlook
	movslq	i_an(%rip), %r13
	testl	%r13d, %r13d
	je	9f
	leal	1(%r13), %esi
	call	rblock
	movq	%rax, %r14
	movq	%rax, %rdi
	movq	i_at(%rip), %rsi
	movq	%r13, %rcx
	shlq	$4, %rcx
	rep movsq
	movq	%rbx, %rsi
	movl	$16, %ecx
	rep movsq
	movl	$88, %edi
	call	rroom
	movl	$8, (%rax)			/* true */
	movq	$1, 8(%rax)
	movq	%rax, %rsi
	movl	4(%rbx), %r12d
	movq	%rbx, %rdi
	movq	%r14, %rdx
	leal	1(%r13), %ecx
	xorl	%r8d, %r8d
	call	rif
	movl	%r12d, 4(%rbx)
	cmpl	$3, i_dep(%rip)			/* and those that are in what was written */
	jge	9f
	incl	i_dep(%rip)
	movq	%r14, %rdi
	leal	1(%r13), %esi
	call	rins
	decl	i_dep(%rip)
9:	ROUT

/* the expression at the place rdi, in the order in which it is worked out > eax 1 nothing after this can go before it */
rlook:
	RIN
	movq	%rdi, %rbp
	movq	(%rdi), %rbx
	testq	%rbx, %rbx
	je	8f
	movl	(%rbx), %eax
	cmpl	$2, %eax
	jbe	8f
	cmpl	$3, %eax
	je	3f
	cmpl	$5, %eax
	jbe	4f
	cmpl	$7, %eax
	je	7f
	cmpl	$8, %eax
	je	8f
	cmpl	$9, %eax
	je	8f
	cmpl	$10, %eax
	je	10f
	cmpl	$11, %eax
	jne	9f
	leaq	48(%rbx), %rdi
	call	rlook
	ROUT
4:	leaq	48(%rbx), %rdi
	call	rlook
	testl	%eax, %eax
	jne	9f
	movzbl	64(%rbx), %eax			/* and, or: the second one, not always */
	cmpl	$'&', %eax
	je	9f
	cmpl	$'|', %eax
	je	9f
	leaq	56(%rbx), %rdi
	call	rlook
	ROUT
7:	movq	72(%rbx), %r12
	movslq	80(%rbx), %r13
	jmp	31f
10:	movq	32(%rbx), %r12
	movslq	40(%rbx), %r13
	jmp	31f
3:	movq	32(%rbx), %r12
	movslq	40(%rbx), %r13
31:	xorl	%r14d, %r14d
32:	cmpq	%r13, %r14
	jge	33f
	leaq	(%r12,%r14,8), %rdi
	call	rlook
	testl	%eax, %eax
	jne	9f
	incq	%r14
	jmp	32b
33:	cmpl	$3, (%rbx)
	jne	8f
	movq	24(%rbx), %rdi
	call	jres
	movq	16(%r11), %rsi
	testq	%rsi, %rsi
	je	34f
	movq	%rbp, %rdi
	call	rwrite
	xorl	$1, %eax
	ROUT
34:	leaq	i_pure(%rip), %r12		/* those that only look */
35:	cmpb	$0, (%r12)
	je	9f
	movq	%r12, %rdi
	movq	24(%rbx), %rsi
	call	rsame
	jne	36f
	movq	24(%rbx), %rdi			/* and it is not a variable */
	call	rknown
	cmpb	$1, 8(%rax)
	je	9f
	jmp	8f
36:	incq	%r12
	cmpb	$0, -1(%r12)
	jne	36b
	jmp	35b
8:	xorl	%eax, %eax
	ROUT
9:	movl	$1, %eax
	ROUT
	.section	.rodata
i_pure:	.string	"str_packed"
	.string	"str_len"
	.string	"len"
	.string	"get"
	.string	"get_or"
	.string	"abs"
	.string	"min"
	.string	"max"
	.string	"str_slice"
	.string	"str_concat"
	.string	"str_int"
	.string	"str_chr"
	.string	"str_contains"
	.string	"map_or"
	.string	"map_at"
	.byte	0
	.text

/* the call at the place rdi, of the function rsi: written before the statement > eax 1 it is */
rwrite:
	RIN	40
	movq	%rdi, 8(%rsp)
	movq	(%rdi), %rbx
	movq	%rsi, %r12
	cmpq	r_f(%rip), %r12
	je	8f
	cmpl	$60, i_n(%rip)
	jae	8f
	movl	32(%r12), %r13d
	cmpl	40(%rbx), %r13d
	jne	8f
	cmpl	$12, %r13d
	ja	8f
	movl	36(%r12), %eax			/* it gives a number or a text, or a T: 20 what its answer is before there is one */
	movl	%eax, 20(%rsp)
	cmpl	$6, %eax
	je	102f
	decl	%eax
	cmpl	$3, %eax
	ja	8f
102:
	movslq	88(%r12), %rax
	decq	%rax
	cmpq	$30, %rax
	jae	8f
	cmpq	$0, 48(%r12)
	jne	8f
	cmpq	$0, 56(%r12)
	jne	8f
	cmpb	$0, 72(%r12)
	jne	8f
	movq	(%r12), %rax			/* of this module: names mean the same */
	cmpq	chk_mod(%rip), %rax
	jne	8f
	xorl	%r14d, %r14d			/* not only of numbers: those are for opt.S */
	movq	24(%r12), %rcx
101:	cmpl	%r13d, %r14d
	jge	8f
	movl	8(%rcx), %eax
	addq	$16, %rcx
	incl	%r14d
	cmpl	$1, %eax
	je	101b
	cmpl	$3, %eax
	je	101b
	cmpl	$4, %eax
	je	101b
	movq	24(%rbx), %rdi			/* and it is not a variable with that name */
	call	rknown
	cmpb	$1, 8(%rax)
	je	8f
	xorl	%r14d, %r14d			/* what it gets is of the kind that it says */
	xorl	%r15d, %r15d
1:	cmpl	%r13d, %r14d
	jge	2f
	movslq	%r14d, %rcx
	shlq	$4, %rcx
	addq	24(%r12), %rcx
	movl	8(%rcx), %ebp
	cmpl	$1, %ebp
	je	11f
	cmpl	$3, %ebp
	je	11f
	cmpl	$4, %ebp
	je	11f
	incl	%r15d
	cmpl	$5, %ebp			/* anything */
	ja	12f
11:	movq	32(%rbx), %rax
	movq	(%rax,%r14,8), %rdi
	movq	$0, i_tn(%rip)
	call	rkind
	cmpl	%ebp, %eax
	jne	8f
	jmp	13f
12:	cmpl	$6, 20(%rsp)			/* f/id[T](x:T)>T: what it gives is most times of the kind of its first T */
	jne	13f
	movq	32(%rbx), %rax
	movq	(%rax,%r14,8), %rdi
	movq	$0, i_tn(%rip)
	call	rkind
	cmpl	$4, %eax
	ja	13f
	testl	%eax, %eax
	je	13f
	movl	%eax, 20(%rsp)
13:	incl	%r14d
	jmp	1b
2:	testl	%r15d, %r15d
	je	8f
	cmpl	$6, 20(%rsp)
	je	8f
	/* its names, and only what is known here */
	movq	%rbx, i_call(%rip)
	movq	%r12, i_fn(%rip)
	movl	$0, i_vn(%rip)
	movq	$0, i_aset(%rip)
	movq	$0, i_cnt(%rip)
	leaq	rin_s(%rip), %rcx
	leaq	rin_e(%rip), %rdx
	movq	80(%r12), %rdi
	movl	88(%r12), %esi
	call	rvisit
	testl	%eax, %eax
	jne	8f
	cmpl	$160, i_cnt(%rip)
	ja	8f
	/* a copy, with the names of this one */
	movl	i_n(%rip), %eax
	incl	i_n(%rip)
	movl	$26, %ecx
	xorl	%edx, %edx
	divl	%ecx
	addl	$'a', %eax
	addl	$'a', %edx
	movb	$2, 24(%rsp)
	movb	%al, 25(%rsp)
	movb	%dl, 26(%rsp)
	movb	$0, 27(%rsp)
	leaq	24(%rsp), %rdi
	leaq	i_none(%rip), %rsi
	call	rname
	movq	%rax, i_res(%rip)
	leaq	24(%rsp), %rdi
	movq	%rdi, i_pre(%rip)
	movq	80(%r12), %rdi
	movl	88(%r12), %esi
	call	rcopys
	movq	%rax, %rbp
	leaq	ren_s(%rip), %rcx
	leaq	ren_e(%rip), %rdx
	movq	%rbp, %rdi
	movl	88(%r12), %esi
	call	rvisit
	testl	%eax, %eax
	jne	8f
	movq	%rbp, %rdi
	movl	88(%r12), %esi
	call	rret
	testl	%eax, %eax
	jle	8f
	movl	%eax, %r15d
	/* after what there is already: what it gets, its answer, and it */
	leal	1(%r13,%r15), %edi
	call	rmore
	movl	i_line(%rip), %eax
	movl	%eax, r_line(%rip)
	xorl	%r14d, %r14d
3:	cmpl	%r13d, %r14d
	jge	4f
	movl	%r14d, %edi
	call	rbyname
	testl	%eax, %eax
	jne	31f
	movslq	%r14d, %rcx
	shlq	$4, %rcx
	addq	24(%r12), %rcx
	movq	(%rcx), %rsi
	movq	i_pre(%rip), %rdi
	call	rname
	movq	%rax, %rsi
	movq	32(%rbx), %rax
	movq	(%rax,%r14,8), %rdx
	movl	$1, %edi
	call	rput
	incl	i_an(%rip)
31:	incl	%r14d
	jmp	3b
4:	movl	20(%rsp), %edi			/* 0, "", false or 0.0 */
	call	rzero
	movq	%rax, %rdx
	movq	i_res(%rip), %rsi
	movl	$1, %edi
	call	rput
	movq	r_at(%rip), %rdi
	movq	%rbp, %rsi
	movslq	%r15d, %rcx
	shlq	$4, %rcx
	rep movsq
	leal	1(%r15), %eax
	addl	%eax, i_an(%rip)
	movq	i_res(%rip), %rdi
	call	rvar
	movq	8(%rsp), %rcx
	movq	%rax, (%rcx)
	movl	$1, %eax
	ROUT	40
8:	xorl	%eax, %eax
	ROUT	40
	.section	.rodata
i_none:	.string	""
	.text

/* room for edi statements more after the i_an of i_at > r_at */
rmore:
	RIN
	movslq	i_an(%rip), %rbx
	leal	(%rdi,%rbx), %esi
	call	rblock
	movq	%rax, %rdi
	movq	i_at(%rip), %rsi
	movq	%rax, i_at(%rip)
	movq	%rbx, %rcx
	shlq	$4, %rcx
	rep movsq
	movq	%rdi, r_at(%rip)
	ROUT

/* what there is before there is an answer, of the kind edi > rax */
rzero:
	pushq	%rbx
	movl	%edi, %ebx
	movl	$88, %edi
	call	rroom
	cmpl	$1, %ebx
	je	9f
	cmpl	$2, %ebx
	je	2f
	cmpl	$3, %ebx
	je	3f
	movl	$9, (%rax)
	jmp	9f
3:	movl	$8, (%rax)
	jmp	9f
2:	movl	$1, (%rax)
	leaq	i_none(%rip), %rcx
	movq	%rcx, 8(%rax)
	movq	%rcx, 16(%rax)
9:	popq	%rbx
	ret

/* the statements rdi, esi of them, with who looks in rcx and rdx > eax 1 somebody said no. Who was looking goes on after it */
rvisit:
	pushq	r_s(%rip)
	pushq	r_e(%rip)
	pushq	r_bad(%rip)
	movq	%rcx, r_s(%rip)
	movq	%rdx, r_e(%rip)
	movl	$0, r_bad(%rip)
	call	rwalk
	movl	r_bad(%rip), %eax
	popq	r_bad(%rip)
	popq	r_e(%rip)
	popq	r_s(%rip)
	ret

/* its parameter with the name rdi > eax which one, -1 none */
rpar:
	RIN
	movq	%rdi, %rbx
	movq	i_fn(%rip), %r12
	movslq	32(%r12), %r13
1:	decq	%r13
	js	9f
	movq	%r13, %rax
	shlq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rdi
	movq	%rbx, %rsi
	call	rsame
	jne	1b
9:	movl	%r13d, %eax
	ROUT
/* the name rdi is one that it gives a value to */
rown:
	RIN
	movq	%rdi, %rbx
	call	rpar
	testl	%eax, %eax
	js	1f
	btsl	%eax, i_aset(%rip)
	ROUT
1:	movslq	i_vn(%rip), %r12
2:	decq	%r12
	js	3f
	leaq	i_v(%rip), %rcx
	movq	(%rcx,%r12,8), %rsi
	movq	%rbx, %rdi
	call	rsame
	jne	2b
	ROUT
3:	movslq	i_vn(%rip), %r12
	cmpl	$IMAX, %r12d
	jae	4f
	incl	i_vn(%rip)
	leaq	i_v(%rip), %rcx
	movq	%rbx, (%rcx,%r12,8)
	ROUT
4:	movl	$1, r_bad(%rip)
	ROUT
/* the first look: which names it has of its own */
rin_s:
	movl	(%rdi), %eax
	cmpl	$7, %eax
	ja	2f
	cmpl	$6, %eax
	je	2f
	cmpl	$1, %eax
	je	1f
	cmpl	$2, %eax
	je	1f
	cmpl	$7, %eax
	jne	rnone
	movq	112(%rdi), %rdi
	call	rown
	jmp	rnone
1:	movq	8(%rdi), %rdi
	call	rown
	jmp	rnone
2:	movl	$1, r_bad(%rip)
	jmp	rnone
rin_e:	incl	i_cnt(%rip)
	movq	(%rdi), %rax
	cmpl	$3, (%rax)			/* who is called is not one of its own */
	jne	1f
	movq	24(%rax), %rdi
	call	rpar
	testl	%eax, %eax
	js	rnone
	movl	$1, r_bad(%rip)
	jmp	rnone
1:	cmpl	$12, (%rax)
	jb	rnone
	movl	$1, r_bad(%rip)
	jmp	rnone

/* does what the parameter edi gets take its place? > eax */
rbyname:
	pushq	%rdi
	movslq	%edi, %rcx
	movq	i_fn(%rip), %rax
	movq	24(%rax), %rax
	movq	%rcx, %rdx
	shlq	$4, %rdx
	movl	8(%rax,%rdx), %edx		/* a text, or anything */
	xorl	%eax, %eax
	cmpl	$2, %edx
	je	1f
	cmpl	$5, %edx
	jbe	9f
1:	btl	%ecx, i_aset(%rip)
	jc	9f
	movq	i_call(%rip), %rdx
	movq	32(%rdx), %rdx
	movq	(%rdx,%rcx,8), %rdx
	cmpl	$2, (%rdx)
	sete	%al
9:	popq	%rdi
	ret

/* the copy: each name is another one, and its lines are of both functions */
ren_s:
	RIN
	movq	%rdi, %rbx
	movl	4(%rbx), %ecx
	movl	i_line(%rip), %eax
	call	rmark
	movl	%eax, 4(%rbx)
	movl	(%rbx), %eax
	leaq	8(%rbx), %r12
	cmpl	$1, %eax
	je	1f
	cmpl	$2, %eax
	je	1f
	leaq	112(%rbx), %r12
	cmpl	$7, %eax
	jne	9f
1:	movq	(%r12), %rsi
	movq	i_pre(%rip), %rdi
	call	rname
	movq	%rax, (%r12)
9:	xorl	%eax, %eax
	ROUT
ren_e:
	RIN
	movq	%rdi, %rbp
	movq	(%rdi), %rbx
	cmpl	$2, (%rbx)
	je	1f
	cmpl	$3, (%rbx)
	jne	9f
	movslq	i_vn(%rip), %r12
11:	decq	%r12
	js	9f
	leaq	i_v(%rip), %rcx
	movq	(%rcx,%r12,8), %rsi
	movq	24(%rbx), %rdi
	call	rsame
	jne	11b
	jmp	4f
1:	movq	16(%rbx), %rdi
	call	rpar
	testl	%eax, %eax
	js	2f
	movl	%eax, %r12d
	movl	%eax, %edi
	call	rbyname
	testl	%eax, %eax
	je	3f
	movq	i_call(%rip), %rax
	movq	32(%rax), %rax
	movq	(%rax,%r12,8), %rax
	movq	%rax, (%rbp)
	jmp	8f
2:	movslq	i_vn(%rip), %r12		/* one of its own, or nobody knows what it is */
21:	decq	%r12
	js	4f
	leaq	i_v(%rip), %rcx
	movq	(%rcx,%r12,8), %rsi
	movq	16(%rbx), %rdi
	call	rsame
	jne	21b
3:	movq	16(%rbx), %rsi
	movq	i_pre(%rip), %rdi
	call	rname
	movq	%rax, %rdi
	call	rvar
	movq	%rax, (%rbp)
8:	movl	$1, %eax
	ROUT
4:	movl	$1, r_bad(%rip)
9:	xorl	%eax, %eax
	ROUT

/* the line ecx, of a function that is written where the line eax is > eax what says both */
rmark:
	movl	r_sn(%rip), %edx
	leaq	r_site(%rip), %rsi
	testl	%edx, %edx
	je	1f
	cmpl	%ecx, -8(%rsi,%rdx,8)		/* the same as the last one */
	jne	1f
	cmpl	%eax, -4(%rsi,%rdx,8)
	jne	1f
	decl	%edx
	jmp	2f
1:	cmpl	$SITES, %edx
	cmovaeq	%rcx, %rax
	jae	3f
	movl	%ecx, (%rsi,%rdx,8)
	movl	%eax, 4(%rsi,%rdx,8)
	incl	r_sn(%rip)
2:	leal	0x7d000000(%rdx), %eax
3:	ret

/* the statements rdi, esi of them, that end with an answer: now they give it to i_res, and nothing comes after it > eax how many they are now, 0 there is
 * no answer in them, -1 it cannot be */
rret:
	RIN	24
	movq	%rdi, %rbx
	movl	%esi, %r12d
	xorl	%r13d, %r13d
1:	cmpl	%r12d, %r13d
	jge	7f
	movl	(%rbx), %eax
	cmpl	$3, %eax
	je	3f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$2, %eax
	ja	8f
2:	incl	%r13d
	subq	$-128, %rbx
	jmp	1b
5:	movq	64(%rbx), %rdi			/* none from inside of a loop */
	movl	72(%rbx), %esi
	call	rhas
	testl	%eax, %eax
	je	2b
	jmp	8f
3:	cmpq	$0, 16(%rbx)
	je	8f
	movl	$2, (%rbx)
	movq	i_res(%rip), %rax
	movq	%rax, 8(%rbx)
	leal	1(%r13), %eax
	ROUT	24
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	rret
	testl	%eax, %eax
	js	8f
	movl	%eax, %r14d
	xorl	%eax, %eax
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	41f
	call	rret
	testl	%eax, %eax
	js	8f
41:	movl	%eax, %r15d
	orl	%r14d, %eax
	je	2b
	testl	%r14d, %r14d
	je	42f
	movl	%r14d, 40(%rbx)
42:	testl	%r15d, %r15d
	je	43f
	movl	%r15d, 56(%rbx)
	testl	%r14d, %r14d
	jne	6f
43:	leaq	128(%rbx), %rdi			/* what comes after goes where there was no answer */
	movl	%r12d, %esi
	subl	%r13d, %esi
	decl	%esi
	call	rret
	testl	%eax, %eax
	jle	8f
	movl	%eax, %r12d
	leaq	48(%rbx), %rbp
	testl	%r14d, %r14d
	jne	44f
	leaq	32(%rbx), %rbp
44:	cmpq	$0, (%rbp)
	jne	45f
	leaq	128(%rbx), %rax
	movq	%rax, (%rbp)
	movl	%r12d, 8(%rbp)
	jmp	6f
45:	movslq	8(%rbp), %r14
	leal	(%r14,%r12), %esi
	call	rblock
	movq	%rax, %rdi
	movq	(%rbp), %rsi
	movq	%rax, (%rbp)
	movq	%r14, %rcx
	shlq	$4, %rcx
	rep movsq
	leaq	128(%rbx), %rsi
	movslq	%r12d, %rcx
	shlq	$4, %rcx
	rep movsq
	addl	%r12d, 8(%rbp)
6:	leal	1(%r13), %eax
	ROUT	24
7:	xorl	%eax, %eax
	ROUT	24
8:	movl	$-1, %eax
	ROUT	24
/* is there an answer in the statements rdi, esi of them? > eax */
rhas:
	leaq	rhas_s(%rip), %rcx
	leaq	rnone1(%rip), %rdx
	jmp	rvisit
rhas_s:	cmpl	$3, (%rdi)
	jne	rnone
	movl	$1, r_bad(%rip)
rnone1:	movl	$1, %eax
	ret

/* of what kind is the expression rdi for sure? > eax 1 Int 2 a text 3 Bool 4 Float, 0 nobody knows, 5 as what it is being asked about */
rkind:
	RIN
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$15, %eax
	ja	9f
	cmpl	$2, %eax
	je	2f
	cmpl	$3, %eax
	je	3f
	cmpl	$4, %eax
	je	4f
	leaq	i_kinds(%rip), %rcx
	movzbl	(%rcx,%rax), %eax
	ROUT
	.section	.rodata
i_kinds: .byte	1, 2, 0, 0, 0, 3, 0, 0, 3, 4, 0, 0, 0, 0, 0, 0
	.text
4:	movq	48(%rbx), %rdi
	call	rkind
	movl	%eax, %r12d
	movq	56(%rbx), %rdi
	call	rkind
	cmpl	$5, %r12d
	cmove	%eax, %r12d
	cmpl	$5, %eax
	cmove	%r12d, %eax
	cmpl	%eax, %r12d
	jne	9f
	cmpl	$2, %eax			/* texts are not added, and what is asked with and, or is a Bool */
	je	9f
	cmpl	$3, %eax
	je	9f
	ROUT
3:	movq	24(%rbx), %rdi
	call	rknown
	cmpb	$1, 8(%rax)
	je	9f
	movq	24(%rbx), %rdi
	call	jres
	movq	16(%r11), %rax
	testq	%rax, %rax
	je	31f
	movl	36(%rax), %eax
	cmpl	$4, %eax
	ja	9f
	ROUT
31:	leaq	i_gives(%rip), %r12
32:	movzbl	(%r12), %r13d
	testl	%r13d, %r13d
	je	9f
	incq	%r12
	movq	%r12, %rdi
	movq	24(%rbx), %rsi
	call	rsame
	je	34f
33:	incq	%r12
	cmpb	$0, -1(%r12)
	jne	33b
	jmp	32b
34:	movl	%r13d, %eax
	ROUT
	.section	.rodata
i_gives: .string "\1str_packed"
	.string	"\1str_len"
	.string	"\1len"
	.string	"\2str_concat"
	.string	"\2str_slice"
	.string	"\2str_int"
	.string	"\2str_chr"
	.string	"\2str_join"
	.string	"\2str_trim"
	.string	"\2read_file"
	.string	"\2str_replace"
	.byte	0
	.text
2:	movq	16(%rbx), %rdi			/* a variable, that somebody asked for before */
	call	rknown
	movsbl	9(%rax), %eax
	testl	%eax, %eax
	js	20f
	ROUT
20:	movslq	i_tn(%rip), %r12		/* is it being looked for already? */
	cmpl	$15, %r12d
	jae	9f
	leaq	i_t(%rip), %r13
21:	decq	%r12
	js	22f
	movq	(%r13,%r12,8), %rsi
	movq	16(%rbx), %rdi
	call	rsame
	jne	21b
	movl	$5, %eax
	ROUT
22:	movslq	i_tn(%rip), %r12
	incl	i_tn(%rip)
	movq	16(%rbx), %rax
	movq	%rax, (%r13,%r12,8)
	movl	$5, %r14d			/* what all of those who give it something say */
	movq	r_f(%rip), %r13
	movslq	32(%r13), %rbp
23:	decq	%rbp
	js	24f
	movq	%rbp, %rcx
	shlq	$4, %rcx
	addq	24(%r13), %rcx
	movq	(%rcx), %rdi
	movq	16(%rbx), %rsi
	call	rsame
	jne	23b
	movq	%rbp, %rcx
	shlq	$4, %rcx
	addq	24(%r13), %rcx
	movl	8(%rcx), %r14d
	cmpl	$4, %r14d
	ja	25f
24:	pushq	i_kn(%rip)
	pushq	i_kk(%rip)
	movq	16(%rbx), %rax
	movq	%rax, i_kn(%rip)
	movl	%r14d, i_kk(%rip)
	leaq	rkind_s(%rip), %rcx
	leaq	rnone1(%rip), %rdx
	movq	80(%r13), %rdi
	movl	88(%r13), %esi
	call	rvisit
	movl	i_kk(%rip), %r14d
	popq	i_kk(%rip)
	popq	i_kn(%rip)
25:	decl	i_tn(%rip)
	jne	251f
	movq	16(%rbx), %rdi			/* it is so for all */
	call	rknown
	movl	%r14d, %ecx
	xorl	%edx, %edx
	cmpl	$4, %ecx
	cmova	%edx, %ecx
	movb	%cl, 9(%rax)
251:	movl	%r14d, %eax
	cmpl	$4, %eax
	ja	26f
	ROUT
26:	cmpl	$0, i_tn(%rip)			/* only because of itself */
	je	9f
	cmpl	$5, %eax
	jne	9f
	ROUT
9:	xorl	%eax, %eax
	ROUT
	.bss
	.balign	8
i_kn:	.skip	8				/* the variable, and its kind until now */
i_kk:	.skip	8
	.text
rkind_s:
	RIN
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	1f
	cmpl	$2, %eax
	je	1f
	cmpl	$7, %eax
	jne	8f
	movq	112(%rbx), %rdi			/* that of a loop: only of a range */
	movq	i_kn(%rip), %rsi
	call	rsame
	jne	8f
	xorl	%r12d, %r12d
	movq	120(%rbx), %rax
	cmpl	$3, (%rax)
	jne	2f
	movq	24(%rax), %rdi
	leaq	jk_range(%rip), %rsi
	call	rsame
	jne	2f
	movl	$1, %r12d
	jmp	2f
1:	movq	8(%rbx), %rdi
	movq	i_kn(%rip), %rsi
	call	rsame
	jne	8f
	movq	16(%rbx), %rdi
	xorl	%r12d, %r12d
	testq	%rdi, %rdi
	je	2f
	call	rkind
	movl	%eax, %r12d
2:	cmpl	$5, %r12d
	je	8f
	movl	i_kk(%rip), %eax
	cmpl	$5, %eax
	je	3f
	cmpl	%eax, %r12d
	je	8f
	xorl	%r12d, %r12d
3:	movl	%r12d, i_kk(%rip)
8:	xorl	%eax, %eax
	ROUT

/* ---- what the loops ask when they run ----------------------------------------------------------------------------------------------------- */

/* is the value rdi a record of the kind rsi, with each number of the kind that it says? > rax */
	.globl	nat_recis
	.type	nat_recis, @function
nat_recis:
	RIN
	cmpl	$6, (%rdi)
	jne	8f
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movslq	32(%rbx), %r13
	cmpl	24(%r12), %r13d
	jne	8f
	movq	16(%rbx), %rdi
	leaq	sp_ten(%rip), %rsi		/* a Ten is not a record that is called Ten */
	cmpq	%rsi, %rdi
	je	8f
	movq	(%r12), %rsi
	call	rsame
	jne	8f
	movq	24(%rbx), %rbx
	xorl	%r14d, %r14d
1:	cmpq	%r13, %r14
	jge	7f
	movq	(%rbx), %rdi
	movq	8(%r12), %rax
	movq	(%rax,%r14,8), %rsi
	call	rsame
	jne	8f
	movq	16(%r12), %rax
	movl	(%rax,%r14,4), %eax
	cmpl	$4, %eax
	ja	3f
	jne	2f
	incl	%eax
2:	cmpl	%eax, 8(%rbx)
	jne	8f
3:	addq	$48, %rbx
	incq	%r14
	jmp	1b
7:	movl	$1, %eax
	ROUT
8:	xorl	%eax, %eax
	ROUT

/* the field rdx of all of the records of the value rsi, a list: their numbers one after another, for the variable at rdi, a new one. ecx their
 * kind: 1 3 4. When something is not so: false */
	.globl	nat_col
	.type	nat_col, @function
nat_col:
	RIN
	movq	%rdi, %rbx
	movq	$3, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movq	$0, 32(%rbx)
	cmpl	$PKR, (%rsi)
	je	rows_col
	cmpl	$50, (%rsi)			/* PKV, that list_set writes in: from now on it is a list like any other, as its column is kept */
	jne	11f
	cmpq	$1, 16(%rsi)
	jne	9f
	movq	$4, (%rsi)
	movq	$0, 8(%rsi)
	movq	$0, 16(%rsi)
11:	cmpl	$4, (%rsi)
	jne	9f
	movq	24(%rsi), %r12
	movslq	32(%rsi), %r13
	movq	%rdx, %r14
	movl	%ecx, %r15d
	movq	%r12, %rax			/* it was done already? */
	shrq	$4, %rax
	movq	%r14, %rcx
	leaq	(%rax,%rcx), %rax
	andl	$63, %eax
	leaq	(%rax,%rax,2), %rax
	shlq	$4, %rax
	leaq	co_tab(%rip), %rbp
	addq	%rax, %rbp
	movq	tl_epoch(%rip), %rax
	cmpq	%r12, (%rbp)
	jne	1f
	cmpq	%r13, 8(%rbp)
	jne	1f
	cmpq	%r14, 16(%rbp)
	jne	1f
	cmpq	%rax, 24(%rbp)
	jne	1f
	cmpl	%r15d, 40(%rbp)
	jne	1f
	movq	32(%rbp), %rax
	jmp	6f
1:	leaq	8(,%r13,8), %rdi
	call	gc_raw
	movq	%rax, %rdi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d			/* where that field was in the last one */
	movl	%r15d, %r10d
	cmpl	$4, %r10d
	jne	2f
	incl	%r10d
2:	cmpq	%r13, %r8
	jge	5f
	cmpl	$6, (%r12)
	jne	9f
	leaq	sp_ten(%rip), %rcx		/* a Ten has no fields */
	cmpq	%rcx, 16(%r12)
	je	9f
	movq	24(%r12), %rdx
	movslq	32(%r12), %rcx
	cmpq	%rcx, %r9
	jge	3f
	leaq	(%r9,%r9,2), %rsi
	shlq	$4, %rsi
	cmpq	%r14, (%rdx,%rsi)
	je	4f
3:	xorl	%r9d, %r9d
31:	cmpq	%rcx, %r9
	jge	9f
	leaq	(%r9,%r9,2), %rsi
	shlq	$4, %rsi
	pushq	%rdi
	pushq	%rsi
	movq	(%rdx,%rsi), %rdi
	movq	%r14, %rsi
	pushq	%rcx
	pushq	%rdx
	pushq	%r8
	pushq	%r9
	pushq	%r10
	call	rsame
	popq	%r10
	popq	%r9
	popq	%r8
	popq	%rdx
	popq	%rcx
	popq	%rsi
	popq	%rdi
	je	4f
	incq	%r9
	jmp	31b
4:	cmpl	%r10d, 8(%rdx,%rsi)
	jne	9f
	movq	16(%rdx,%rsi), %rax
	movq	%rax, (%rdi,%r8,8)
	addq	$40, %r12
	incq	%r8
	jmp	2b
5:	movq	%rdi, %rax
	leaq	(%r13,%r13,4), %rcx
	shlq	$3, %rcx
	subq	%rcx, %r12
	movq	%r12, (%rbp)
	movq	%r13, 8(%rbp)
	movq	%r14, 16(%rbp)
	movq	tl_epoch(%rip), %rcx
	movq	%rcx, 24(%rbp)
	movq	%rax, 32(%rbp)
	movl	%r15d, 40(%rbp)
6:	movq	%rax, 24(%rbx)
	movq	%r13, 32(%rbx)
	movq	%r13, 8(%rbx)
	movl	$44, %ecx			/* PKI, PKF */
	cmpl	$4, %r15d
	jne	7f
	incl	%ecx
7:	movq	%rcx, (%rbx)
9:	ROUT

/* ---- lists of records that are made here ----------------------------------------------------------------------------------------------------
 *
 * `ps = push(ps, P{x:.. y:..})`, when nobody else has the list: each field of all of them goes one after another, 8 bytes each. The variable has the
 * kind PKR: 24 what it has (below), 32 how many, 8 for how many there is room. Only a variable has that kind (jpk), as with those of numbers (jit.S):
 * who wants it as a value finds a list like any other (nat_unpack), and from then on it is one.
 *	0 the name of the record  8 how many fields  16 how many variables read its columns  24.. of each field: its name, its kind, where
 */
	.set	PKRN, 16			/* fields at most */
/* the variable at rdi, a list, gets one more: a record rsi, its fields at rdx (48 each: name, value), ecx how many */
	.globl	nat_pushrec
	.type	nat_pushrec, @function
nat_pushrec:
	cmpl	$PKR, (%rdi)
	jne	5f
	movq	24(%rdi), %r8
	cmpq	(%r8), %rsi
	jne	8f
	cmpq	8(%r8), %rcx
	jne	8f
	movslq	32(%rdi), %rax
	cmpq	8(%rdi), %rax
	jae	4f
1:	leaq	24(%r8), %r9			/* are they as the other ones? */
	movq	%rdx, %r10
	movl	%ecx, %r11d
2:	movq	(%r10), %rax
	cmpq	(%r9), %rax
	jne	8f
	movl	8(%r10), %eax
	cmpl	8(%r9), %eax
	jne	8f
	addq	$24, %r9
	addq	$48, %r10
	decl	%r11d
	jne	2b
	leaq	24(%r8), %r9
	movslq	32(%rdi), %rax
3:	xorl	%r10d, %r10d
	movl	8(%r9), %esi
	cmpl	$2, %esi
	sete	%r10b				/* a text is 8 later */
	movq	16(%rdx,%r10,8), %rsi
	movq	16(%r9), %r10
	movq	%rsi, (%r10,%rax,8)
	addq	$24, %r9
	addq	$48, %rdx
	decl	%ecx
	jne	3b
	incq	%rax
	movq	%rax, 32(%rdi)
	ret
4:	RIN					/* there is no room */
	movq	%rdi, %rbx
	movq	%rsi, %r14
	movq	%rdx, %r12
	movq	%rcx, %r13
	movq	8(%rbx), %rsi
	addq	%rsi, %rsi
	call	rows_room
	movq	%rbx, %rdi
	movq	%r12, %rdx
	movq	%r13, %rcx
	movq	24(%rbx), %r8
	movq	%r14, %rsi
	ROUT_
	jmp	1b
5:	cmpl	$4, (%rdi)			/* the first one? */
	jne	8f
	cmpl	$0, 32(%rdi)
	jne	8f
	cmpl	$0, gc_on(%rip)
	je	8f
	leal	-1(%rcx), %eax
	cmpl	$PKRN, %eax
	jae	8f
	movl	%ecx, %r11d
	movq	%rdx, %r10
6:	movl	8(%r10), %eax
	cmpl	$5, %eax
	ja	8f
	movl	$1<<1|1<<2|1<<3|1<<5, %r9d
	btl	%eax, %r9d
	jnc	8f
	addq	$48, %r10
	decl	%r11d
	jne	6b
	RIN
	movq	%rdi, %rbx
	movq	%rsi, %r14
	movq	%rdx, %r12
	movq	%rcx, %r13
	leaq	(%r13,%r13,2), %rdi
	leaq	24(,%rdi,8), %rdi
	call	aalloc
	movq	%r14, (%rax)
	movq	%r13, 8(%rax)
	movq	$0, 16(%rax)
	leaq	24(%rax), %r9
	movq	%r12, %r10
	movl	%r13d, %r11d
7:	movq	(%r10), %rcx
	movq	%rcx, (%r9)
	movl	8(%r10), %ecx
	movq	%rcx, 8(%r9)
	movq	$0, 16(%r9)
	addq	$24, %r9
	addq	$48, %r10
	decl	%r11d
	jne	7b
	movq	%rax, 24(%rbx)
	movq	$PKR, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 32(%rbx)
	movq	%rbx, %rdi
	movl	$8, %esi
	call	rows_room
	movq	%rbx, %rdi
	movq	%r12, %rdx
	movq	%r13, %rcx
	movq	24(%rbx), %r8
	movq	%r14, %rsi
	ROUT_
	jmp	1b
8:	RIN	40				/* a record as any other */
	movq	%rdi, %rbx
	movq	%rsp, %rdi
	call	nat_rec
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	call	nat_push
	ROUT	40

/* the columns of the variable rdi will have room for rsi */
rows_room:
	RIN
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	24(%rbx), %r13
	movslq	32(%rbx), %r14
	movq	8(%r13), %r15
	leaq	24(%r13), %rbp
1:	cmpl	$2, 8(%rbp)
	je	2f
	cmpq	$0, 16(%r13)
	jne	3f
	movq	16(%rbp), %rdi
	leaq	(,%r14,8), %rsi
	leaq	(,%r12,8), %rdx
	call	gc_grow
	jmp	5f
2:	leaq	(,%r12,8), %rdi			/* the collector looks at texts */
	call	aalloc
	jmp	4f
3:	leaq	(,%r12,8), %rdi
	call	gc_raw
4:	movq	16(%rbp), %rsi
	movq	%rax, %rdi
	movq	%r14, %rcx
	rep movsq
5:	movq	%rax, 16(%rbp)
	addq	$24, %rbp
	decq	%r15
	jne	1b
	movq	%r12, 8(%rbx)
	ROUT

/* the variable at rdi, of the kind PKR, is a list like any other */
	.globl	nat_unrows
	.type	nat_unrows, @function
nat_unrows:
	RIN	24
	movq	%rdi, %rbx
	movq	24(%rbx), %r12
	movslq	32(%rbx), %r13
	leaq	(%r13,%r13,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movq	%rax, (%rsp)
	movq	8(%r12), %r14
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp			/* the places for their fields: of 16 records at a time */
1:	cmpq	%r13, %r15
	jge	5f
	testl	$15, %r15d
	jne	2f
	movq	%r13, %rdi
	subq	%r15, %rdi
	movl	$16, %eax
	cmpq	%rax, %rdi
	cmovgq	%rax, %rdi
	imulq	%r14, %rdi
	leaq	(%rdi,%rdi,2), %rdi
	shlq	$4, %rdi
	call	aalloc
	movq	%rax, %rbp
2:	leaq	(%r15,%r15,4), %rax
	movq	(%rsp), %rdi
	leaq	(%rdi,%rax,8), %rdi
	movq	$6, (%rdi)
	movq	(%r12), %rax
	movq	%rax, 16(%rdi)
	movq	%rbp, 24(%rdi)
	movq	%r14, 32(%rdi)
	leaq	24(%r12), %r9
	movl	%r14d, %ecx
3:	movq	(%r9), %rax
	movq	%rax, (%rbp)
	movq	8(%r9), %rdx
	movq	%rdx, 8(%rbp)
	xorl	%esi, %esi
	cmpl	$2, %edx
	sete	%sil
	movq	16(%r9), %rax
	movq	(%rax,%r15,8), %rax
	movq	%rax, 16(%rbp,%rsi,8)
	addq	$24, %r9
	addq	$48, %rbp
	decl	%ecx
	jne	3b
	incq	%r15
	jmp	1b
5:	movq	(%rsp), %rax
	movq	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%rax, 24(%rbx)
	ROUT	24

/* nat_col of one of those: the column is there */
rows_col:
	movq	24(%rsi), %r12
	movslq	32(%rsi), %r13
	movq	%rdx, %r14
	movl	%ecx, %r15d
	movl	8(%r12), %ebp
	movq	%r12, %r9
1:	addq	$24, %r9
	decl	%ebp
	js	9f
	movq	(%r9), %rdi
	movq	%r14, %rsi
	call	rsame
	jne	1b
	movl	%r15d, %eax
	cmpl	$4, %eax
	jne	2f
	incl	%eax
2:	cmpl	%eax, 8(%r9)
	jne	9f
	incq	16(%r12)
	movq	16(%r9), %rax
	call	.Lnc_put
	movq	%r12, 16(%rbx)			/* whose it is */
	ROUT
/* the variable at rdi, one of those, gets another thing: its columns are free, when nobody else reads them */
	.globl	rows_drop
rows_drop:
	movq	$4, (%rdi)
	movq	24(%rdi), %rax
	movq	$0, 8(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 32(%rdi)
	cmpq	$0, 16(%rax)
	jne	2f
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	leaq	24(%rax), %rbx
	movq	8(%rax), %r12
1:	movq	16(%rbx), %rdi
	movq	$0, 16(%rbx)
	call	gc_drop
	addq	$24, %rbx
	decq	%r12
	jne	1b
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
2:	ret
.Lnc_put:
	movq	%rax, 24(%rbx)
	movq	%r13, 32(%rbx)
	movq	%r13, 8(%rbx)
	movl	$44, %ecx
	cmpl	$4, %r15d
	jne	1f
	incl	%ecx
1:	movq	%rcx, (%rbx)
	ret
9:	ROUT

/* element number rdx of the list rsi, when it is there and is a list, to rdi; false when not */
	.globl	nat_listrow
	.type	nat_listrow, @function
nat_listrow:
	cmpl	$4, (%rsi)
	je	2f
	cmpl	$50, (%rsi)			/* PKV */
	jne	1f
2:
	movslq	32(%rsi), %rax
	cmpq	%rax, %rdx
	jae	1f
	leaq	(%rdx,%rdx,4), %rax
	shlq	$3, %rax
	addq	24(%rsi), %rax
	cmpl	$4, (%rax)
	jne	1f
	movups	(%rax), %xmm0
	movups	16(%rax), %xmm1
	movq	32(%rax), %rcx
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rcx, 32(%rdi)
	ret
1:	pxor	%xmm0, %xmm0
	movq	$3, (%rdi)
	movq	$0, 8(%rdi)
	movups	%xmm0, 16(%rdi)
	movq	$0, 32(%rdi)
	ret

/* the same, which one is the value rdx */
	.globl	nat_rowv
nat_rowv:
	cmpl	$1, (%rdx)
	jne	1b
	movq	8(%rdx), %rdx
	jmp	nat_listrow
/* the field number edx of the record rsi to rdi */
	.globl	nat_rfld
nat_rfld:
	leaq	(%rdx,%rdx,2), %rax
	shlq	$4, %rax
	addq	24(%rsi), %rax
	movups	8(%rax), %xmm0
	movups	24(%rax), %xmm1
	movq	40(%rax), %rcx
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rcx, 32(%rdi)
	ret

	.section	.rodata
	.globl	k_is, k_int, k_bool, k_flo, k_col, k_row, k_ok, k_rows
k_is:	.byte	1
	.string	"is"
k_int:	.byte	1
	.string	"int"
k_bool:	.byte	1
	.string	"bool"
k_flo:	.byte	1
	.string	"float"
k_col:	.byte	1
	.string	"col"
k_row:	.byte	1
	.string	"row"
k_rows:	.byte	1
	.string	"rows"
k_ok:	.byte	1
	.string	"ok"
k_get:	.string	"get"
k_len:	.string	"len"
r_new:	.string	"new"
r_i:	.string	"at"
r_l:	.string	"list"
	.set	SITES, 2048
	.globl	r_site, r_sn
	.bss
	.balign	8
r_site:	.skip	8*SITES
r_sn:	.skip	4
	.balign	8
r_s:	.skip	8
r_e:	.skip	8
r_at:	.skip	8
r_p:	.skip	8
r_dec:	.skip	8
r_f:	.skip	8
r_call:	.skip	8
r_fun:	.skip	8
r_want:	.skip	8
r_row:	.skip	8
r_loop:	.skip	8
r_bad:	.skip	8
r_stop:	.skip	8				/* r_bad, for who has nothing to do with the rest once it is 1 */
r_line:	.skip	4
r_n:	.skip	4
r_cn:	.skip	4
r_fn:	.skip	4
r_sets:	.skip	4
r_found: .skip	4
r_deep:	.skip	4
r_rows:	.skip	4
r_dry:	.skip	4				/* 1: only to know whether it can be */
r_to:	.skip	4*RN
	.balign	8
r_cand:	.skip	8*32
r_flds:	.skip	8*RN
r_vars:	.skip	8*RN*2
r_names: .skip	8*512
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
co_tab:	.skip	48*64
	.popsection
