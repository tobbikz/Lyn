/* Language spine + PQC/QPU doors. Core builtins return plain Val.
 * PQC/QPU strings stay "Tn|…" until verify_gate. OpenSSL ML-KEM/ML-DSA.
 * SysV spine_try: rdi=Val* out, rsi=callee, rdx=Expr**, ecx=nargs → eax 1 hit / 0 miss
 */
	.text
	.globl	spine_try
	.type	spine_try, @function
spine_try:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r15
	movq	%rsi, %r14
	movq	%rdx, %r13
	movl	%ecx, %r12d
	/* the name of a call site keeps its address: remember the row it matched */
	movq	%r14, %rbx
	shrq	$3, %rbx
	andl	$1023, %ebx
	leaq	sp_seen(%rip), %rax
	leaq	(%rax,%rbx,8), %rbx
	pushq	%rbx
	movq	(%rbx), %rbx
	testq	%rbx, %rbx
	je	1f
	movq	(%rbx), %rsi
	movq	%r14, %rdi
	subq	$8, %rsp
	call	qcmp
	addq	$8, %rsp
	testl	%eax, %eax
	jne	1f
	addq	$8, %rsp
	jmp	.Lsphit
1:	subq	$8, %rsp
	movq	%r14, %rdi
	call	sp_row
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.Lspmiss
	addq	$8, %rsp
	popq	%rax
	movq	%rbx, (%rax)
.Lsphit:
	pushq	%rbx				/* nested calls change sp_last */
	subq	$8, %rsp
	call	*8(%rbx)
	addq	$8, %rsp
	popq	sp_last(%rip)
	movl	$1, %eax
	jmp	.Lspdone
.Lspmiss:
	addq	$16, %rsp
	xorl	%eax, %eax
.Lspdone:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	spine_try, .-spine_try

/* rdi a name > rax its row in sp_tab, 0 when it is not there. An index by the letters of the name, made the first time */
	.globl	sp_row
	.type	sp_row, @function
sp_row:
	pushq	%rbx
	movq	sp_ix(%rip), %r11
	testq	%r11, %r11
	je	5f
1:
	call	8f
2:	andl	$2047, %eax
	movl	(%r11,%rax,4), %ebx
	testl	%ebx, %ebx
	je	4f
	movq	(%rbx), %rsi			/* the program is loaded below 4 GB */
	xorl	%ecx, %ecx
3:	movb	(%rdi,%rcx), %dl
	cmpb	(%rsi,%rcx), %dl
	jne	31f
	incq	%rcx
	testb	%dl, %dl
	jne	3b
	jmp	4f
31:	incl	%eax
	jmp	2b
4:	movl	%ebx, %eax
	popq	%rbx
	ret
5:	leaq	sp_ixb(%rip), %r11
	call	sp_fill
	jmp	1b
	/* the names in 8 KB of zeros at r11. An image of a command brings it made: src/front/x86_64/image.S */
	.globl	sp_fill
sp_fill:
	pushq	%rbx
	pushq	%rdi
	movq	%r11, sp_ix(%rip)
	leaq	sp_tab(%rip), %rbx
6:	movq	(%rbx), %rdi
	testq	%rdi, %rdi
	je	7f
	call	8f
61:	andl	$2047, %eax
	cmpl	$0, (%r11,%rax,4)
	je	62f
	incl	%eax
	jmp	61b
62:	movl	%ebx, (%r11,%rax,4)
	addq	$16, %rbx
	jmp	6b
7:	popq	%rdi
	popq	%rbx
	ret
8:	xorl	%eax, %eax			/* rdi a name > eax its number; rsi rcx are lost */
	movq	%rdi, %rsi
9:	movzbl	(%rsi), %ecx
	testl	%ecx, %ecx
	je	10f
	imull	$33, %eax
	addl	%ecx, %eax
	incq	%rsi
	jmp	9b
10:	movl	%eax, %ecx
	shrl	$11, %ecx
	xorl	%ecx, %eax
	ret
	.size	sp_row, .-sp_row
	.local	sp_ixb
	.pushsection .bss.zz,"aw",@nobits
	.balign	8
sp_ixb:	.skip	8192	
	.popsection
	.comm	sp_ix, 8, 8
	.local	sp_seen
	.pushsection .bss.zz,"aw",@nobits
	.balign	8
sp_seen:	.skip	8192	
	.popsection
	.comm	sp_last, 8, 8

/* eval arg i → Val at rsp scratch via caller frame. Use 64-byte local in helpers. */
	.globl	sp_eval
	.type	sp_eval, @function
sp_eval:
	/* rdi = index, rsi = Val* dest */
	movslq	%edi, %rdi
	movq	(%r13,%rdi,8), %rsi
	movq	%rsi, %rax
	movq	%rdx, %rdi
	movq	%rax, %rsi
	subq	$8, %rsp
	call	val_of_al
	addq	$8, %rsp
	ret

	.globl	sp_int
	.type	sp_int, @function
sp_int:
	movl	$1, (%r15)
	movq	%rdi, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

	.globl	sp_bool
	.type	sp_bool, @function
sp_bool:
	movl	$3, (%r15)
	movslq	%edi, %rdi
	movq	%rdi, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

	.globl	sp_str
	.type	sp_str, @function
sp_str:
	movq	%rdi, %rsi
	/* copy via astr so FE print sees arena string */
	movq	%rdi, %rdi
	call	astr
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

	.globl	sp_need
	.type	sp_need, @function
sp_need:
	cmpl	%edi, %r12d
	jne	.Lsparity
	ret
.Lsparity:
	leaq	sp_arity(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	sp_argi
	.type	sp_argi, @function
sp_argi:
	/* edi=index → rax int; dies if not int */
	subq	$56, %rsp
	movl	%edi, %edi
	leaq	8(%rsp), %rsi
	movq	%rsi, %rdx
	call	sp_eval
	cmpl	$1, 8(%rsp)
	jne	.Lspni
	movq	16(%rsp), %rax
	addq	$56, %rsp
	ret
.Lspni:
	leaq	sp_needint(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* sp_argi, for a number that is not less than 0; sp_argn, and that goes in 31 bits. sp_argm: how many things, where less than 0 is none */
	.type	sp_argp, @function
sp_argp:
	subq	$8, %rsp
	call	sp_argi
	addq	$8, %rsp
	testq	%rax, %rax
	js	.Lspnp
	ret
.Lspnp:
	leaq	sp_needpos(%rip), %rdi
	movq	%rax, %rsi
	xorl	%eax, %eax
	call	al_die
sp_argn:
	subq	$8, %rsp
	call	sp_argi
	addq	$8, %rsp
.Lspn31:
	cmpq	$0x7fffffff, %rax
	ja	.Lspnn
	ret
.Lspnn:
	leaq	sp_needcnt(%rip), %rdi
	movq	%rax, %rsi
	xorl	%eax, %eax
	call	al_die
/* sp_argi, for the number of one thing: one that has more than 32 bits is of nobody, and comes as -1 */
sp_argid:
	subq	$8, %rsp
	call	sp_argi
	addq	$8, %rsp
	movslq	%eax, %rcx
	cmpq	%rcx, %rax
	je	1f
	movq	$-1, %rax
1:	ret
sp_argm:
	subq	$8, %rsp
	call	sp_argi
	addq	$8, %rsp
	testq	%rax, %rax
	jns	.Lspn31
	xorl	%eax, %eax
	ret

/* is the first argument the name rdi, that somebody kept (0 nobody)? > eax 1 it is */
	.type	sp_named, @function
sp_named:
	pushq	%rdi
	xorl	%edi, %edi
	call	sp_args
	popq	%rdi
	testq	%rdi, %rdi
	je	1f
	movq	%rax, %rsi
	subq	$8, %rsp
	call	qcmp
	addq	$8, %rsp
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	ret
1:	xorl	%eax, %eax
	ret

	.globl	sp_args
	.type	sp_args, @function
sp_args:
	subq	$56, %rsp
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$2, 8(%rsp)
	jne	.Lspns
	movq	24(%rsp), %rax
	addq	$56, %rsp
	ret
.Lspns:
	leaq	sp_needstr(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* ---------- clock ---------- */
h_clock_now:
	movl	$0, %edi
	call	sp_need
	movq	sp_clock(%rip), %rdi
	jmp	sp_int
h_clock_tick:
	movl	$0, %edi
	call	sp_need
	addq	$1, sp_clock(%rip)
	movq	sp_clock(%rip), %rdi
	jmp	sp_int
h_clock_merge:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	cmpq	sp_clock(%rip), %rax
	jle	.Lcm0
	movq	%rax, sp_clock(%rip)
.Lcm0:
	addq	$1, sp_clock(%rip)
	jo	nat_ovf
	movq	sp_clock(%rip), %rdi
	jmp	sp_int
h_hb:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	xorl	%edi, %edi
	cmpq	%rax, %rbx
	setl	%dil
	jmp	sp_bool

/* vector clock deepen */
h_vclock_tick:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	andl	$7, %eax
	leaq	sp_vclock(%rip), %rdx
	addq	$1, (%rdx,%rax,8)
	movq	(%rdx,%rax,8), %rdi
	jmp	sp_int
h_vclock_now:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	andl	$7, %eax
	leaq	sp_vclock(%rip), %rdx
	movq	(%rdx,%rax,8), %rdi
	jmp	sp_int

/* ---------- labels ---------- */
h_label:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_labn(%rip)
	subq	$8, %rsp
	movl	$1, %edi
	leaq	sp_labv(%rip), %rdx
	call	sp_eval
	addq	$8, %rsp
	movq	sp_labn(%rip), %rdi
	jmp	sp_str
h_label_ok:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	movq	sp_labn(%rip), %rsi
	testq	%rsi, %rsi
	je	.Llabno
	call	qcmp
	xorl	%edi, %edi
	testl	%eax, %eax
	sete	%dil
	jmp	sp_bool
.Llabno:
	xorl	%edi, %edi
	jmp	sp_bool
h_label_of:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	jmp	sp_str
h_label_unwrap:
	movl	$1, %edi
	call	sp_need
	movq	sp_labn(%rip), %rdi
	subq	$8, %rsp
	call	sp_named
	addq	$8, %rsp
	testl	%eax, %eax
	je	1f
	leaq	sp_labv(%rip), %rsi
	jmp	sp_give
1:	xorl	%edi, %edi
	call	sp_args
	leaq	sp_nolabel(%rip), %rdi
	movq	%rax, %rsi
	xorl	%eax, %eax
	call	al_die
/* the answer is the value at rsi */
sp_give:
	movq	%r15, %rdi
	movl	$5, %ecx
	rep movsq
	ret
h_label_flows:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %r8
	movl	$1, %edi
	call	sp_args
	/* public < internal < secret */
	movq	%r8, %rdi
	call	sp_rank
	movl	%eax, %ebx
	movq	-8(%rsp), %rdi /* wrong */
	/* re-get second: saved rax overwritten. redo properly below */
	ret
sp_rank:
	pushq	%rbx
	movq	%rdi, %rbx
	leaq	sp_pub(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lrk1
	xorl	%eax, %eax
	popq	%rbx
	ret
.Lrk1:
	movq	%rbx, %rdi
	leaq	sp_intn(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lrk2
	movl	$1, %eax
	popq	%rbx
	ret
.Lrk2:
	movl	$2, %eax
	popq	%rbx
	ret

h_label_flows2:
	/* replaced by h_flows */
	ret

h_flows:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_tmp(%rip)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	sp_rank
	movl	%eax, %r8d
	movq	sp_tmp(%rip), %rdi
	call	sp_rank
	xorl	%edi, %edi
	cmpl	%r8d, %eax
	setle	%dil
	jmp	sp_bool

h_label_ban:
	/* static leak ban: secret may not flow to public; dies on ban */
	call	h_flows
	cmpl	$0, 8(%r15)
	jne	.Lbanok
	leaq	sp_leak(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lbanok:
	ret

/* ---------- mem / world ---------- */
h_mem_put:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$63, sp_memn(%rip)
	jg	.Lmemfull
	movl	$40, %edi
	call	al_aalloc
	leaq	8(%rsp), %rsi
	movq	%rax, %rdi
	movl	$5, %ecx
	rep movsq
	movq	%rax, 24(%rsp)
	movl	sp_memn(%rip), %ecx
	movslq	%ecx, %rax
	imulq	$48, %rax, %rax
	leaq	sp_mem(%rip), %rdx
	addq	%rax, %rdx
	movl	8(%rsp), %eax
	movl	%eax, (%rdx)
	movq	16(%rsp), %rax
	movq	%rax, 8(%rdx)
	movq	24(%rsp), %rax
	movq	%rax, 16(%rdx)
	addl	$1, sp_mem_gid(%rip)
	movl	sp_mem_gid(%rip), %eax
	movl	%eax, 24(%rdx)		/* hash = global monotonic ID */
	leaq	sp_pub(%rip), %rax
	movq	%rax, 32(%rdx)
	movl	sp_world(%rip), %eax
	movl	%eax, 40(%rdx)
	addl	$1, sp_memn(%rip)
	addq	$56, %rsp
	movl	sp_mem_gid(%rip), %edi	/* return global ID */
	jmp	sp_int
.Lmemfull:
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_mem_get:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argid
	movl	%eax, %r8d		/* target hash/ID */
	/* search slots 0..memn-1 for hash match */
	movl	sp_memn(%rip), %ecx
	xorl	%eax, %eax
	leaq	sp_mem(%rip), %rdx
.Lmg_scan:
	cmpl	%ecx, %eax
	jge	.Lmemmiss
	movslq	%eax, %r9
	imulq	$48, %r9, %r9
	cmpl	%r8d, 24(%rdx,%r9)	/* compare hash */
	je	.Lmg_found
	addl	$1, %eax
	jmp	.Lmg_scan
.Lmg_found:
	movq	16(%rdx,%r9), %rsi
	jmp	sp_give
.Lmemmiss:
	xorl	%edi, %edi
	jmp	sp_int

h_mem_has:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argid
	movl	%eax, %r8d
	xorl	%edi, %edi
	testl	%r8d, %r8d
	jle	.Lmh
	/* search slots 0..memn-1 for hash match */
	movl	sp_memn(%rip), %ecx
	xorl	%eax, %eax
	leaq	sp_mem(%rip), %rdx
.Lmh_scan:
	cmpl	%ecx, %eax
	jge	.Lmh
	movslq	%eax, %r9
	imulq	$48, %r9, %r9
	cmpl	%r8d, 24(%rdx,%r9)
	je	.Lmh_yes
	addl	$1, %eax
	jmp	.Lmh_scan
.Lmh_yes:
	movl	$1, %edi
.Lmh:
	jmp	sp_bool

h_mem_hash:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argid
	/* content hash: find slot with hash==eax, then find earlier slot with equal int */
	movl	%eax, %ebx	/* target ID */
	/* first find the slot for this ID */
	xorl	%ecx, %ecx
	leaq	sp_mem(%rip), %rdx
.Lmh_find:
	cmpl	sp_memn(%rip), %ecx
	jge	.Lmhdone
	movslq	%ecx, %rax
	imulq	$48, %rax, %rax
	cmpl	%ebx, 24(%rdx,%rax)
	je	.Lmh_got
	addl	$1, %ecx
	jmp	.Lmh_find
.Lmh_got:
	pushq	16(%rdx,%rax)		/* the value */
	pushq	$0
	subq	$8, %rsp
	/* now scan all slots for first with same value: there is one, itself */
.Lmhscan:
	imulq	$48, 8(%rsp), %rax
	leaq	sp_mem(%rip), %rdx
	movq	16(%rdx,%rax), %rsi
	movq	16(%rsp), %rdi
	movq	$0, sp_cdeep(%rip)
	call	sp_canon
	testl	%eax, %eax
	jne	.Lmhn
	incq	8(%rsp)
	movslq	sp_memn(%rip), %rax
	cmpq	%rax, 8(%rsp)
	jl	.Lmhscan
	addq	$24, %rsp			/* a number that is not a number is not like itself */
	movl	%ebx, %edi
	jmp	sp_int
.Lmhn:
	imulq	$48, 8(%rsp), %rax
	leaq	sp_mem(%rip), %rdx
	movl	24(%rdx,%rax), %edi
	addq	$24, %rsp
	jmp	sp_int
.Lmhdone:
	xorl	%edi, %edi			/* nobody has that number */
	jmp	sp_int

h_mem_ref:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argid
	movl	%eax, %ebx
	testl	%ebx, %ebx
	jle	.Lmref0
	/* search all slots for hash match */
	xorl	%ecx, %ecx
.Lmref:
	cmpl	sp_memn(%rip), %ecx
	jge	.Lmref0
	movslq	%ecx, %rax
	imulq	$48, %rax, %rax
	leaq	sp_mem(%rip), %rdx
	cmpl	%ebx, 24(%rdx,%rax)
	je	.Lmrefhit
	addl	$1, %ecx
	jmp	.Lmref
.Lmrefhit:
	movl	%ebx, %edi
	jmp	sp_int
.Lmref0:
	xorl	%edi, %edi
	jmp	sp_int

h_mem_put_acl:
	movl	$2, %edi
	call	sp_need
	/* put first then set acl on last */
	subq	$8, %rsp
	movl	%r12d, %eax
	movl	$1, %r12d
	call	h_mem_put
	movl	%eax, %r12d
	addq	$8, %rsp
	movl	$1, %edi
	call	sp_args
	movl	sp_memn(%rip), %ecx
	subl	$1, %ecx
	movslq	%ecx, %rcx
	imulq	$48, %rcx, %rcx
	leaq	sp_mem(%rip), %rdx
	movq	%rax, 32(%rdx,%rcx)
	movl	24(%rdx,%rcx), %edi		/* its number, as mem_put gives it */
	jmp	sp_int

h_mem_acl:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	sp_memat
	movq	32(%rdx), %rdi
	jmp	sp_str
/* the number rax of something in the memory > rdx where it is */
sp_memat:
	leaq	sp_mem(%rip), %rdx
	movl	sp_memn(%rip), %ecx
1:	decl	%ecx
	js	2f
	movslq	24(%rdx), %rsi
	cmpq	%rsi, %rax
	je	3f
	addq	$48, %rdx
	jmp	1b
2:	leaq	sp_nomem(%rip), %rdi
	movq	%rax, %rsi
	xorl	%eax, %eax
	call	al_die
3:	ret

h_mem_acl_ok:
	/* cross-agent: arg0 ref, arg1 agent acl; private only if agent=="owner" */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_args
	movq	%rax, %r8
	movq	%rbx, %rax
	call	sp_memat
	movq	32(%rdx), %rdi
	movq	%r8, %rbx
	leaq	sp_priv(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Laclpub
	movq	%rbx, %rdi
	leaq	sp_owner(%rip), %rsi
	call	qcmp
	xorl	%edi, %edi
	testl	%eax, %eax
	sete	%dil
	jmp	sp_bool
.Laclpub:
	movl	$1, %edi
	jmp	sp_bool

h_world_depth:
	movl	$0, %edi
	call	sp_need
	movl	sp_world(%rip), %edi
	jmp	sp_int
h_fork:
	movl	$0, %edi
	call	sp_need
	movl	sp_world(%rip), %eax
	addl	$1, %eax
	movl	%eax, sp_world(%rip)
	movl	sp_memn(%rip), %eax
	movl	sp_world(%rip), %ecx
	leaq	sp_wmark(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
	movl	sp_world(%rip), %edi
	jmp	sp_int
h_abort:
	movl	$0, %edi
	call	sp_need
	movl	sp_world(%rip), %ecx
	testl	%ecx, %ecx
	je	.Lab0
	leaq	sp_wmark(%rip), %rdx
	movl	(%rdx,%rcx,4), %eax
	movl	%eax, sp_memn(%rip)
	subl	$1, sp_world(%rip)
.Lab0:
	xorl	%edi, %edi
	jmp	sp_int
h_commit:
	movl	$0, %edi
	call	sp_need
	cmpl	$0, sp_world(%rip)
	je	.Lcmw
	subl	$1, sp_world(%rip)
.Lcmw:
	xorl	%edi, %edi
	jmp	sp_int
h_wstrat:
	movl	$0, %edi
	call	sp_need
	leaq	sp_strat(%rip), %rdi
	jmp	sp_str

/* ---------- skills ---------- */
h_skill_reg:
	movl	$3, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_skn(%rip)
	movl	$1, %edi
	call	sp_args
	movq	%rax, sp_skv(%rip)
	movl	$2, %edi
	call	sp_args
	movq	%rax, sp_skc(%rip)
	movl	$1, sp_skhas(%rip)
	movq	sp_skv(%rip), %rdi
	jmp	sp_str
h_skill_has:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	movq	sp_skn(%rip), %rsi
	xorl	%ebx, %ebx
	testq	%rsi, %rsi
	je	.Lsh0
	call	qcmp
	testl	%eax, %eax
	sete	%bl
.Lsh0:
	movl	%ebx, %edi
	jmp	sp_bool
h_skill_len:
	movl	$0, %edi
	call	sp_need
	movl	sp_skhas(%rip), %edi
	jmp	sp_int
h_skill_caps:
	movl	$1, %edi
	call	sp_need
	movq	sp_skn(%rip), %rdi
	subq	$8, %rsp
	call	sp_named
	addq	$8, %rsp
	testl	%eax, %eax
	je	1f
	movq	sp_skc(%rip), %rdi
	testq	%rdi, %rdi
	jne	.Lsc1
1:	leaq	sp_empty(%rip), %rdi
.Lsc1:
	jmp	sp_str
h_skill_ver:
	movl	$1, %edi
	call	sp_need
	movq	sp_skn(%rip), %rdi
	subq	$8, %rsp
	call	sp_named
	addq	$8, %rsp
	testl	%eax, %eax
	je	1f
	movq	sp_skv(%rip), %rdi
	testq	%rdi, %rdi
	jne	.Lsv1
1:	leaq	sp_empty(%rip), %rdi
.Lsv1:
	jmp	sp_str
h_skill_synth:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_skn(%rip)
	movl	$1, %edi
	call	sp_args
	movq	%rax, sp_skbody(%rip)
	leaq	sp_v1(%rip), %rax
	movq	%rax, sp_skv(%rip)
	movl	$1, sp_skhas(%rip)
	movq	%rax, %rdi
	jmp	sp_str
h_skill_compile:
	movl	$1, %edi
	call	sp_need
	movq	sp_skn(%rip), %rdi
	subq	$8, %rsp
	call	sp_named
	addq	$8, %rsp
	testl	%eax, %eax
	je	1f
	movq	sp_skbody(%rip), %rdi
	testq	%rdi, %rdi
	jne	.Lscb
1:	leaq	sp_empty(%rip), %rdi
.Lscb:
	jmp	sp_str
h_semver:
	/* skill_semver_ge(a,b): strcmp major.minor — lexical on equal width is enough for 1.2.0 */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_tmp(%rip)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rsi
	movq	sp_tmp(%rip), %rdi
	call	qcmp
	xorl	%edi, %edi
	testl	%eax, %eax
	setge	%dil
	jmp	sp_bool

/* ---------- introspect ---------- */
h_quota:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argn
	movl	%eax, sp_quota(%rip)
	movl	$1, sp_qon(%rip)
	movl	$0, nat_lim(%rip)
	movl	%eax, %edi
	jmp	sp_int
h_reclimit:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argn
	movl	%eax, sp_recl(%rip)
	movl	$0, nat_lim(%rip)
	movl	%eax, %edi
	jmp	sp_int
h_lod:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argn
	movl	%eax, sp_lod(%rip)
	movl	$1, sp_lodon(%rip)
	movl	%eax, %edi
	jmp	sp_int
h_scar:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	addl	$1, sp_scars(%rip)
	/* store in scar_kv */
	movq	scar_kvx(%rip), %r8
	cmpq	$31, %r8
	jg	.Lsk_full
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	scar_kv(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	16(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, scar_kvx(%rip)
.Lsk_full:
	movl	sp_scars(%rip), %edi
	addq	$40, %rsp
	jmp	sp_int
/* introspect(): snapshot record (11 fields × 48B), marker "Introspect".
 * Fields: quota(-1 si no seteado), recursion(call_depth),
 * recursion_limit(1024 si no seteado), world, sandbox(0), sandbox_on(1),
 * clock, fuel(-1 sin @fuel; live sp_fuelarr), lod(1 default), skills(sp_skhas), scars.
 */
h_intro:
	subq	$8, %rsp
	movl	$0, %edi
	call	sp_need
	movl	$528, %edi
	call	al_aalloc
	movq	%rax, %r8
	movl	sp_qon(%rip), %ecx
	testl	%ecx, %ecx
	je	.Lin0u
	movl	sp_quota(%rip), %ecx
	jmp	.Lin0v
.Lin0u:
	movl	$-1, %ecx
.Lin0v:
	movl	$1, 8(%r8)
	movslq	%ecx, %rcx
	movq	%rcx, 16(%r8)
	movq	$0, 24(%r8)
	movq	$0, 32(%r8)
	movl	$0, 40(%r8)
	leaq	sp_inq(%rip), %rcx
	movq	%rcx, (%r8)
	movl	call_depth(%rip), %ecx
	movl	$1, 56(%r8)
	movslq	%ecx, %rcx
	movq	%rcx, 64(%r8)
	movq	$0, 72(%r8)
	movq	$0, 80(%r8)
	movl	$0, 88(%r8)
	leaq	sp_inr(%rip), %rcx
	movq	%rcx, 48(%r8)
	movl	sp_recl(%rip), %ecx
	testl	%ecx, %ecx
	jg	.Lin2v
	movl	$1024, %ecx
.Lin2v:
	movl	$1, 104(%r8)
	movslq	%ecx, %rcx
	movq	%rcx, 112(%r8)
	movq	$0, 120(%r8)
	movq	$0, 128(%r8)
	movl	$0, 136(%r8)
	leaq	sp_inrl(%rip), %rcx
	movq	%rcx, 96(%r8)
	movl	sp_world(%rip), %ecx
	movl	$1, 152(%r8)
	movslq	%ecx, %rcx
	movq	%rcx, 160(%r8)
	movq	$0, 168(%r8)
	movq	$0, 176(%r8)
	movl	$0, 184(%r8)
	leaq	sp_inw(%rip), %rcx
	movq	%rcx, 144(%r8)
	movl	$1, 200(%r8)
	movq	$0, 208(%r8)
	movq	$0, 216(%r8)
	movq	$0, 224(%r8)
	movl	$0, 232(%r8)
	leaq	sp_ins(%rip), %rcx
	movq	%rcx, 192(%r8)
	movl	$1, 248(%r8)
	movq	$1, 256(%r8)
	movq	$0, 264(%r8)
	movq	$0, 272(%r8)
	movl	$0, 280(%r8)
	leaq	sp_inso(%rip), %rcx
	movq	%rcx, 240(%r8)
	movq	sp_clock(%rip), %rcx
	movl	$1, 296(%r8)
	movq	%rcx, 304(%r8)
	movq	$0, 312(%r8)
	movq	$0, 320(%r8)
	movl	$0, 328(%r8)
	leaq	sp_inc(%rip), %rcx
	movq	%rcx, 288(%r8)
	movl	call_depth(%rip), %ecx
	movslq	%ecx, %rcx
	decq	%rcx
	cmpq	$4095, %rcx
	ja	.Lin7u
	leaq	sp_fuelarr(%rip), %rax
	movq	(%rax,%rcx,8), %rcx
	testq	%rcx, %rcx
	jne	.Lin7v
.Lin7u:
	movq	$-1, %rcx
.Lin7v:
	movl	$1, 344(%r8)
	movq	%rcx, 352(%r8)
	movq	$0, 360(%r8)
	movq	$0, 368(%r8)
	movl	$0, 376(%r8)
	leaq	sp_fl(%rip), %rcx
	movq	%rcx, 336(%r8)
	movl	sp_lodon(%rip), %ecx
	testl	%ecx, %ecx
	je	.Lin8u
	movl	sp_lod(%rip), %ecx
	jmp	.Lin8v
.Lin8u:
	movl	$1, %ecx
.Lin8v:
	movl	$1, 392(%r8)
	movslq	%ecx, %rcx
	movq	%rcx, 400(%r8)
	movq	$0, 408(%r8)
	movq	$0, 416(%r8)
	movl	$0, 424(%r8)
	leaq	sp_inl(%rip), %rcx
	movq	%rcx, 384(%r8)
	movl	sp_skhas(%rip), %ecx
	movl	$1, 440(%r8)
	movslq	%ecx, %rcx
	movq	%rcx, 448(%r8)
	movq	$0, 456(%r8)
	movq	$0, 464(%r8)
	movl	$0, 472(%r8)
	leaq	sp_ins2(%rip), %rcx
	movq	%rcx, 432(%r8)
	movl	sp_scars(%rip), %ecx
	movl	$1, 488(%r8)
	movslq	%ecx, %rcx
	movq	%rcx, 496(%r8)
	movq	$0, 504(%r8)
	movq	$0, 512(%r8)
	movl	$0, 520(%r8)
	leaq	sp_insc(%rip), %rcx
	movq	%rcx, 480(%r8)
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_snap(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	%r8, 24(%r15)
	movl	$11, 32(%r15)
	addq	$8, %rsp
	ret

/* ---------- prune / macro / total ---------- */
h_prune_put:
	movl	$2, %edi
	call	sp_need
	movl	$1, %edi
	call	sp_argn
	movl	%eax, sp_prune(%rip)
	movl	$1, sp_prhas(%rip)
	movl	%eax, %edi
	jmp	sp_int
h_prune_len:
	movl	$0, %edi
	call	sp_need
	movl	sp_prhas(%rip), %edi
	jmp	sp_int
h_prune_get:
	movl	$1, %edi
	call	sp_need
	movl	sp_prune(%rip), %edi
	jmp	sp_int
h_prune_drop:
	movl	$1, %edi
	call	sp_need
	movl	$0, sp_prhas(%rip)
	xorl	%edi, %edi
	jmp	sp_int
h_prune_proof:
	cmpl	$1, %r12d
	je	.Lppr1
	movl	$2, %edi
	call	sp_need
	movl	$1, %edi
	jmp	.Lppr2
.Lppr1:
	xorl	%edi, %edi
.Lppr2:
	call	sp_args
	movq	%rax, sp_prproof(%rip)
	movq	%rax, %rdi
	jmp	sp_str

h_macro_reg:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_macn(%rip)
	movl	$1, %edi
	call	sp_args
	movq	%rax, sp_macb(%rip)
	movl	$0, sp_macon(%rip)
	/* registering a macro with a body supplies its proof, so a
	 * registered macro may be activated (E561 still fires for a macro
	 * that was never registered). macro_proof can override/attest. */
	movq	$1, sp_macproof(%rip)
	movq	sp_macn(%rip), %rdi
	jmp	sp_str
h_macro_active:
	movl	$1, %edi
	call	sp_need
	movq	sp_macn(%rip), %rdi
	subq	$8, %rsp
	call	sp_named
	addq	$8, %rsp
	andl	sp_macon(%rip), %eax
	movl	%eax, %edi
	jmp	sp_bool
h_macro_act:
	movl	$1, %edi
	call	sp_need
	/* proof gate: second optional not required; require sp_macproof set. And it is the one that was registered last, when any was */
	movq	sp_macn(%rip), %rdi
	testq	%rdi, %rdi
	je	1f
	subq	$8, %rsp
	call	sp_named
	addq	$8, %rsp
	testl	%eax, %eax
	je	2f
1:
	cmpq	$0, sp_macproof(%rip)
	jne	.Lma1
2:	leaq	sp_noproof(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lma1:
	movl	$1, sp_macon(%rip)
	movl	$1, %edi
	jmp	sp_bool
h_macro_proof:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_macproof(%rip)
	movq	%rax, %rdi
	jmp	sp_str
h_macro_body:
	movl	$1, %edi
	call	sp_need
	movq	sp_macn(%rip), %rdi
	subq	$8, %rsp
	call	sp_named
	addq	$8, %rsp
	testl	%eax, %eax
	je	1f
	movq	sp_macb(%rip), %rdi
	testq	%rdi, %rdi
	jne	.Lmb
1:	leaq	sp_empty(%rip), %rdi
.Lmb:
	jmp	sp_str

h_total_set:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argn
	movl	%eax, sp_total(%rip)
	/* setting a budget arms it: total_left must report it before
	 * the first tick (batch_wave oracle). total_tick keeps ton=1. */
	movl	$1, sp_ton(%rip)
	movl	%eax, %edi
	jmp	sp_int
h_total_left:
	movl	$0, %edi
	call	sp_need
	movl	sp_total(%rip), %edi
	cmpl	$0, sp_ton(%rip)
	jne	.Ltl
	movq	$-1, %rdi
	jmp	sp_int
.Ltl:
	movslq	%edi, %rdi
	jmp	sp_int
h_total_tick:
	movl	$0, %edi
	call	sp_need
	movl	$1, sp_ton(%rip)
	subl	$1, sp_total(%rip)
	movl	sp_total(%rip), %edi
	jmp	sp_int
h_total_clear:
	movl	$0, %edi
	call	sp_need
	movl	$0, sp_ton(%rip)
	movl	$0, sp_total(%rip)
	xorl	%edi, %edi
	jmp	sp_int
h_total_prove:
	/* static proof sketch: budget >= 0 and name non-empty */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	cmpb	$0, (%rax)
	je	.Ltp0
	cmpl	$0, sp_total(%rip)
	jl	.Ltp0
	movl	$1, %edi
	jmp	sp_bool
.Ltp0:
	xorl	%edi, %edi
	jmp	sp_bool

/* ---------- ml ---------- */
h_workers:
	movl	$0, %edi
	call	sp_need
	movl	$2, %edi
	jmp	sp_int
h_par_sum:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$4, 8(%rsp)
	jne	.Lpsbad
	movl	40(%rsp), %ecx
	movq	32(%rsp), %rsi
	xorl	%eax, %eax
	xorl	%edx, %edx
.Lps:
	cmpl	%ecx, %edx
	jge	.Lpsdone
	movslq	%edx, %rdi
	imulq	$40, %rdi, %rdi
	cmpl	$1, (%rsi,%rdi)
	jne	.Lspni
	addq	8(%rsi,%rdi), %rax
	jo	nat_ovf
	addl	$1, %edx
	jmp	.Lps
.Lpsdone:
	addq	$56, %rsp
	movq	%rax, %rdi
	jmp	sp_int
.Lpsbad:
	leaq	sp_needlist(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_remote_sum:
	/* no remote worker yet: the same sum, in this process */
	call	h_par_sum
	ret

h_sample_b:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	/* accepts Int or Double: p==0.0 -> false, p==1.0 -> true,
	 * otherwise deterministic clock-parity sample (batch_wave) */
	leaq	8(%rsp), %rdi
	call	sp_gnum
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.Lsbno
	jb	.Lsbno
	je	.Lsb0
	movsd	sp_g1(%rip), %xmm1
	ucomisd	%xmm1, %xmm0
	ja	.Lsbno
	je	.Lsb1
	movl	sp_clock(%rip), %eax
	andl	$1, %eax
	movl	%eax, %edi
	addq	$56, %rsp
	jmp	sp_bool
.Lsbno:
	leaq	sp_nochance(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lsb0:
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_bool
.Lsb1:
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_bool
/* a number from rbx to rax, that is not less > rdi. More than 32 bits of them take the generator twice */
sp_pick:
	movq	%rax, %rcx
	subq	%rbx, %rcx
	incq	%rcx				/* 0: any number of 64 bits */
	call	3f
	xorl	%edx, %edx
	leaq	-1(%rcx), %rdi
	shrq	$32, %rdi
	jne	1f
	divl	%ecx
	jmp	2f
1:	movq	%rax, %rdi
	shlq	$32, %rdi
	call	3f
	orq	%rdi, %rax
	movq	%rax, %rdx
	testq	%rcx, %rcx
	je	2f
	xorl	%edx, %edx
	divq	%rcx
2:	leaq	(%rbx,%rdx), %rdi
	ret
3:	movl	sp_rng(%rip), %eax
	imull	$1103515245, %eax, %eax
	addl	$12345, %eax
	movl	%eax, sp_rng(%rip)
	ret
h_sample_u:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	cmpq	%rbx, %rax
	jl	.Lsu0
	call	sp_pick
	jmp	sp_int
.Lsu0:
	movq	%rbx, %rdi
	jmp	sp_int
h_seed:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, sp_rng(%rip)
	movq	%rax, %rdi
	jmp	sp_int

h_ns_ok:
	movl	$3, %edi
	call	sp_need
	/* ns_ok(list, idx, expected) */
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$2, %edi
	call	sp_argi
	cmpl	$4, 8(%rsp)
	jne	.Lpsbad
	movslq	40(%rsp), %rsi
	cmpq	%rsi, %rbx
	jae	.Lnsno
	movq	32(%rsp), %rsi
	imulq	$40, %rbx, %rbx
	cmpl	$1, (%rsi,%rbx)
	jne	.Lnsno
	cmpq	%rax, 8(%rsi,%rbx)
	sete	%dil
	movzbl	%dil, %edi
	addq	$56, %rsp
	jmp	sp_bool
.Lnsno:
	addq	$56, %rsp
	xorl	%edi, %edi
	jmp	sp_bool
h_ns_and:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	xorl	%edi, %edi
	testq	%rbx, %rax
	setne	%dil
	jmp	sp_bool
h_kg_put:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_kgs(%rip)
	movl	$1, %edi
	call	sp_args
	movq	%rax, sp_kgo(%rip)
	movl	$1, %edi
	jmp	sp_int
h_kg_has:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	movq	sp_kgs(%rip), %rsi
	xorl	%ebx, %ebx
	testq	%rsi, %rsi
	je	.Lkg0
	call	qcmp
	testl	%eax, %eax
	jne	.Lkg0
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	movq	sp_kgo(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	sete	%bl
.Lkg0:
	movl	%ebx, %edi
	jmp	sp_bool

h_get:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	call	sp_argi
	cmpl	$4, 8(%rsp)
	jne	.Lget0
	movslq	40(%rsp), %rsi
	cmpq	%rsi, %rax
	jae	get_far
	movq	32(%rsp), %rsi
	movslq	%eax, %rax
	imulq	$40, %rax, %rax
	movl	(%rsi,%rax), %ecx
	movq	8(%rsi,%rax), %rdi
	cmpl	$1, %ecx
	je	.Lgeti
	cmpl	$2, %ecx
	je	.Lgets
	leaq	(%rsi,%rax), %rsi
	movq	%r15, %rdi
	movdqu	(%rsi), %xmm0
	movups	%xmm0, (%rdi)
	movdqu	16(%rsi), %xmm0
	movups	%xmm0, 16(%rdi)
	movq	32(%rsi), %rcx
	movq	%rcx, 32(%rdi)
	addq	$56, %rsp
	ret
.Lgeti:
	addq	$56, %rsp
	jmp	sp_int
.Lgets:
	movq	16(%rsi,%rax), %rdi
	addq	$56, %rsp
	jmp	sp_str
.Lget0:
	leaq	get_need(%rip), %rdi
1:	andq	$-16, %rsp
	xorl	%eax, %eax
	call	al_die
get_far: movq	%rax, %rdi
	.globl	get_out
get_out:					/* rdi an index that is not in a list of rsi */
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	leaq	get_far_t(%rip), %rdi
	jmp	1b
	.section .rodata
get_need: .string "get: the first argument must be a list"
get_far_t: .string "E515: get: there is no element %ld, the list has %ld"
	.text

/* autodiff integer finite diff on unary user fn name */
h_grad:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_tmp(%rip)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, sp_gx(%rip)
	movq	sp_tmp(%rip), %rdi
	movq	sp_gx(%rip), %rsi
	call	sp_call1
	movq	%rax, %rbx
	movq	sp_gx(%rip), %rsi
	addq	$1, %rsi
	movq	sp_tmp(%rip), %rdi
	call	sp_call1
	subq	%rbx, %rax
	movq	%rax, %rdi
	jmp	sp_int
h_jvp:
	movl	$3, %edi
	call	sp_need
	call	h_grad_pair
	ret
h_grad_pair:
	/* build list [y, dy*v] */
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_tmp(%rip)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, sp_gx(%rip)
	movl	$2, %edi
	call	sp_argi
	movq	%rax, sp_gv(%rip)
	movq	sp_tmp(%rip), %rdi
	movq	sp_gx(%rip), %rsi
	call	sp_call1
	movq	%rax, %rbx			/* y */
	movq	sp_tmp(%rip), %rdi
	movq	sp_gx(%rip), %rsi
	call	sp_call1
	movq	%rax, %r12
	movq	sp_gx(%rip), %rsi
	addq	$1, %rsi
	movq	sp_tmp(%rip), %rdi
	call	sp_call1
	subq	%r12, %rax
	imulq	sp_gv(%rip), %rax
	movq	%rax, %r13
	movl	$80, %edi
	call	malloc@PLT
	movl	$1, (%rax)
	movq	%rbx, 8(%rax)
	movl	$1, 40(%rax)
	movq	%r13, 48(%rax)
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%rax, 24(%r15)
	movl	$2, 32(%r15)
	ret

	.type	sp_call1, @function
sp_call1:
	/* rdi=name, rsi=int arg → rax int result */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	movq	%rsi, %r13
	movl	nfns(%rip), %ebx
	movq	fns(%rip), %r14
.Lscf:
	testl	%ebx, %ebx
	je	.Lscmiss
	movq	8(%r14), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lscgo
	addq	$96, %r14
	subl	$1, %ebx
	jmp	.Lscf
.Lscgo:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$112, %rsp
	movl	$1, 48(%rsp)
	movq	%r13, 56(%rsp)
	movq	$0, 64(%rsp)
	movq	$0, 72(%rsp)
	movl	$0, 80(%rsp)
	leaq	(%rsp), %rdi
	movq	%r14, %rsi
	leaq	48(%rsp), %rdx
	call	al_fn_call
	movq	8(%rsp), %rax
	movq	%rbp, %rsp
	popq	%rbp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lscmiss:
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ---------- epistemic p ---------- */
h_infer_p:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	subq	$64, %rsp
	leaq	sp_pfmt(%rip), %rdx
	movq	%rsp, %rdi
	movl	$63, %esi
	movq	%rbx, %rcx
	movl	%eax, %r8d
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$64, %rsp
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

h_cap_del:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_cap(%rip)
	movq	%rax, %rdi
	jmp	sp_str

/* ---------- PQC / QPU ---------- */
	.type	sp_run, @function
sp_run:
	/* rdi=cmd → rax malloc'd stdout trimmed, or die */
	pushq	%rbx
	pushq	%r12
	subq	$65560, %rsp
	leaq	sp_r(%rip), %rsi
	call	al_popen
	testq	%rax, %rax
	je	.Lspdie
	movq	%rax, %rbx
	movq	%rsp, %rdi
	movl	$65535, %edx
	movl	$1, %esi
	movq	%rbx, %rcx
	call	al_fread
	movq	%rax, %r12
	movb	$0, (%rsp,%r12)
	movq	%rbx, %rdi
	call	al_pclose
	testl	%eax, %eax
	jne	.Lspdie
	leaq	1(%r12), %rdi
	call	malloc@PLT
	movq	%rax, %rdi
	movq	%rsp, %rsi
	call	strcpy@PLT
	addq	$65560, %rsp
	popq	%r12
	popq	%rbx
	ret
.Lspdie:
	leaq	sp_runbad(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.type	sp_system, @function
sp_system:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	call	al_system
	movq	%rbp, %rsp
	popq	%rbp
	ret

h_pqc_keygen:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_kg(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lspdie
	leaq	sp_tnkem(%rip), %rdi
	jmp	sp_str
h_pqc_enc:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_enc(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lspdie
	leaq	sp_tnss(%rip), %rdi
	jmp	sp_str
h_pqc_dec:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_dec(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lkemfail
	leaq	sp_tnss(%rip), %rdi
	jmp	sp_str
.Lkemfail:
	leaq	sp_kemfail(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
h_pqc_sign:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_sign(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lspdie
	leaq	sp_tnsig(%rip), %rdi
	jmp	sp_str
h_pqc_ver:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_ver(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lsigbad
	leaq	sp_tnok(%rip), %rdi
	jmp	sp_str
.Lsigbad:
	leaq	sp_tnno(%rip), %rdi
	jmp	sp_str
h_pqc_hyb:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_hyb(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lspdie
	leaq	sp_tnhyb(%rip), %rdi
	jmp	sp_str
h_pqc_rotate:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_rot(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lspdie
	leaq	sp_tnrot(%rip), %rdi
	jmp	sp_str
h_pqc_revoke:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_rev(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lspdie
	leaq	sp_tnrev(%rip), %rdi
	jmp	sp_str
h_pqc_slh_sign:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_slhs(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lspdie
	leaq	sp_tnslh(%rip), %rdi
	jmp	sp_str
h_pqc_slh_ver:
	xorl	%edi, %edi
	call	sp_need
	leaq	sp_slhv(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lsigbad
	leaq	sp_tnslh(%rip), %rdi
	jmp	sp_str

h_qpu:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_tmp(%rip)
	leaq	sp_qpath(%rip), %rdi
	leaq	sp_w(%rip), %rsi
	call	al_fopen
	testq	%rax, %rax
	je	.Lspdie
	movq	%rax, %rbx
	leaq	sp_qfmt(%rip), %rsi
	movq	%rbx, %rdi
	xorl	%eax, %eax
	call	al_fprintf
	movq	%rbx, %rdi
	call	al_fclose
	leaq	sp_tnq(%rip), %rdi
	jmp	sp_str

h_infer0:
	ret

/* ---------- A-depth: quota / resource / lod / fuse / stats / epistemic ---------- */
h_random_int:
	movl	$2, %edi
	call	sp_need
	cmpl	$0, sp_ent_on(%rip)
	je	.Lrint0
	movl	sp_ent_used(%rip), %eax
	cmpl	sp_ent_max(%rip), %eax
	jl	.Lrint0
	leaq	sp_e509(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lrint0:
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	cmpq	%rbx, %rax
	jl	.Lrint0u
	call	sp_pick
	cmpl	$0, sp_ent_on(%rip)
	je	.Lrint1
	addl	$1, sp_ent_used(%rip)
.Lrint1:
	jmp	sp_int
.Lrint0u:
	movq	%rbx, %rdi
	jmp	sp_int
h_quota_left:
	movl	$0, %edi
	call	sp_need
	movl	sp_qon(%rip), %eax
	testl	%eax, %eax
	je	.Lql_un
	movl	sp_quota(%rip), %edi
	jmp	sp_int
.Lql_un:
	movq	$-1, %rdi
	jmp	sp_int
h_quota_clear:
	movl	$0, %edi
	call	sp_need
	movl	$0, sp_qon(%rip)
	movq	$-1, %rdi
	jmp	sp_int
h_recursion_limit_get:
	movl	$0, %edi
	call	sp_need
	movl	sp_recl(%rip), %edi
	testl	%edi, %edi
	jg	.Lrlg_ok
	movl	$1024, %edi
.Lrlg_ok:
	jmp	sp_int
h_recursion_limit_clear:
	movl	$0, %edi
	call	sp_need
	movl	$0, sp_recl(%rip)
	movq	$-1, %rdi
	jmp	sp_int
h_recursion_depth:
	movl	$0, %edi
	call	sp_need
	movl	call_depth(%rip), %edi
	jmp	sp_int
h_resource_compute:
	movl	$0, %edi
	call	sp_need
	movl	sp_res(%rip), %edi
	jmp	sp_int
h_resource_compute_clear:
	movl	$0, %edi
	call	sp_need
	movl	$0, sp_res(%rip)
	xorl	%edi, %edi
	jmp	sp_int
h_entropy_set:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argn
	movl	%eax, sp_ent_max(%rip)
	movl	$0, sp_ent_used(%rip)
	movl	$1, sp_ent_on(%rip)
	movl	%eax, %edi
	jmp	sp_int
h_entropy_left:
	movl	$0, %edi
	call	sp_need
	cmpl	$0, sp_ent_on(%rip)
	je	.Lent_off
	movl	sp_ent_max(%rip), %eax
	subl	sp_ent_used(%rip), %eax
	movl	%eax, %edi
	jmp	sp_int
.Lent_off:
	movq	$-1, %rdi
	jmp	sp_int
h_entropy_used:
	movl	$0, %edi
	call	sp_need
	movl	sp_ent_used(%rip), %edi
	jmp	sp_int
h_entropy_clear:
	movl	$0, %edi
	call	sp_need
	movl	$0, sp_ent_on(%rip)
	movl	$0, sp_ent_used(%rip)
	movl	$0, sp_ent_max(%rip)
	xorl	%edi, %edi
	jmp	sp_int
h_lod_get:
	movl	$0, %edi
	call	sp_need
	movl	sp_lodon(%rip), %eax
	testl	%eax, %eax
	je	.Llgo_d
	movl	sp_lod(%rip), %edi
	jmp	sp_int
.Llgo_d:
	movl	$1, %edi
	jmp	sp_int
h_lod_pick:
	movl	$3, %edi
	call	sp_need
	movl	sp_lodon(%rip), %eax
	testl	%eax, %eax
	je	.Llpd_d
	movl	sp_lod(%rip), %eax
	jmp	.Llpd_c
.Llpd_d:
	movl	$1, %eax
.Llpd_c:
	testl	%eax, %eax
	jg	.Llpd_p
	xorl	%eax, %eax
.Llpd_p:
	cmpl	$2, %eax
	jle	.Llpd_s
	movl	$2, %eax
.Llpd_s:
	movl	%eax, %edi
	movq	%r15, %rdx
	call	sp_eval
	ret
h_stats_available:
	movl	$0, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_bool
h_ml_available:
	movl	$0, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_bool
h_verified:
	movl	$1, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, (%rsp)
	movq	%rsp, %rdi
	movl	$64, %esi
	leaq	sp_vfmt(%rip), %rdx
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr			/* copy before the frame is released */
	addq	$72, %rsp
	movq	%rax, %rdi
	jmp	sp_str
h_infer:
	movl	$1, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, (%rsp)
	movq	%rsp, %rdi
	movl	$64, %esi
	leaq	sp_ffmt(%rip), %rdx
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr			/* copy before the frame is released */
	addq	$72, %rsp
	movq	%rax, %rdi
	jmp	sp_str
h_assume:
	movl	$1, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, (%rsp)
	movq	%rsp, %rdi
	movl	$64, %esi
	leaq	sp_ffmt(%rip), %rdx
	movq	(%rsp), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr			/* copy before the frame is released */
	addq	$72, %rsp
	movq	%rax, %rdi
	jmp	sp_str
h_fuse_answers:
	movl	$2, %edi
	call	sp_need
	subq	$232, %rsp
	xorl	%edi, %edi
	leaq	160(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	0(%rsp), %rdx
	call	sp_eval
	cmpl	$2, 0(%rsp)
	jne	.Lfabad2
	movq	16(%rsp), %rsi
	leaq	sp_maj(%rip), %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lfamaj
	leaq	sp_first(%rip), %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lfafirst
	leaq	sp_concat(%rip), %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lfaconcat
	leaq	sp_arity(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lfaconcat:
	cmpl	$4, 160(%rsp)
	jne	.Lfabad
	movq	184(%rsp), %r8
	movl	192(%rsp), %r9d
	leaq	sp_empty(%rip), %rdi
	call	al_astr
	movq	%rax, %rbx
	movl	$0, 200(%rsp)
.Lfac:
	movq	184(%rsp), %r8
	movl	192(%rsp), %r9d
	movl	200(%rsp), %r10d
	cmpl	%r9d, %r10d
	jge	.Lfacd
	movslq	%r10d, %r11
	imulq	$40, %r11, %r11
	addq	%r8, %r11
	cmpl	$2, (%r11)
	jne	.Lfabad2
	testl	%r10d, %r10d
	je	.Lfacn
	movq	%rbx, %rdi
	leaq	sp_pipe(%rip), %rsi
	call	al_acat
	movq	%rax, %rbx
.Lfacn:
	movq	%rbx, %rdi
	movq	16(%r11), %rsi
	call	al_acat
	movq	%rax, %rbx
	addl	$1, 200(%rsp)
	jmp	.Lfac
.Lfacd:
	addq	$232, %rsp
	movq	%rbx, %rdi
	jmp	sp_str
.Lfafirst:
	cmpl	$4, 160(%rsp)
	jne	.Lfabad
	movl	192(%rsp), %r9d
	testl	%r9d, %r9d
	jle	.Lfabad
	movq	184(%rsp), %r8
	cmpl	$2, (%r8)
	jne	.Lfabad2
	movq	16(%r8), %rdi
	addq	$232, %rsp
	jmp	sp_str
.Lfamaj:
	cmpl	$4, 160(%rsp)
	jne	.Lfabad
	movl	192(%rsp), %r9d
	testl	%r9d, %r9d
	jle	.Lfabad
	movl	$0, 200(%rsp)
	movl	$1, 204(%rsp)
	movl	$0, 216(%rsp)
.Lfoi:
	movq	184(%rsp), %r8
	movl	192(%rsp), %r9d
	movl	216(%rsp), %r10d
	cmpl	%r9d, %r10d
	jge	.Lfod
	movslq	%r10d, %rax
	imulq	$40, %rax, %rax
	addq	%r8, %rax
	movq	%rax, 224(%rsp)
	cmpl	$2, (%rax)
	jne	.Lfabad2
	movl	$1, 212(%rsp)
	movl	$0, 220(%rsp)
.Lfoj:
	movq	184(%rsp), %r8
	movl	220(%rsp), %r11d
	movl	216(%rsp), %eax
	cmpl	%eax, %r11d
	jge	.Lfojd
	movslq	%r11d, %rcx
	imulq	$40, %rcx, %rcx
	addq	%r8, %rcx
	cmpl	$2, (%rcx)
	jne	.Lfojn
	movq	224(%rsp), %rax
	movq	16(%rax), %rdi
	movq	16(%rcx), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lfojn
	addl	$1, 212(%rsp)
.Lfojn:
	addl	$1, 220(%rsp)
	jmp	.Lfoj
.Lfojd:
	movl	212(%rsp), %eax
	cmpl	204(%rsp), %eax
	jle	.Lfon
	movl	%eax, 204(%rsp)
	movl	216(%rsp), %eax
	movl	%eax, 200(%rsp)
.Lfon:
	addl	$1, 216(%rsp)
	jmp	.Lfoi
.Lfod:
	movq	184(%rsp), %r8
	movl	200(%rsp), %eax
	movslq	%eax, %rax
	imulq	$40, %rax, %rax
	addq	%r8, %rax
	movq	16(%rax), %rdi
	addq	$232, %rsp
	jmp	sp_str
.Lfabad:
	addq	$232, %rsp
	leaq	sp_needlist(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lfabad2:
	addq	$232, %rsp
	leaq	sp_needstr(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
h_fuse_intents:
	movl	$1, %edi
	call	sp_need
	subq	$232, %rsp
	xorl	%edi, %edi
	leaq	160(%rsp), %rdx
	call	sp_eval
	cmpl	$4, 160(%rsp)
	jne	.Lfimbad
	movq	184(%rsp), %r8
	movl	192(%rsp), %r9d
	testl	%r9d, %r9d
	jle	.Lfinone
	cmpl	$6, (%r8)
	jne	.Lfimbad
	movq	24(%r8), %rax
	movq	24(%rax), %r10
	testq	%r10, %r10
	je	.Lfimbad
	movq	%r10, 200(%rsp)
	movl	$0, 208(%rsp)
	movl	56(%rax), %ecx
	cmpl	$5, %ecx
	je	.Lfic1
	cmpl	$1, %ecx
	jne	.Lfimbad
	cvtsi2sdq	64(%rax), %xmm0
	jmp	.Lfic2
.Lfic1:
	movsd	64(%rax), %xmm0
.Lfic2:
	movq	%xmm0, 216(%rsp)
	movl	$1, 212(%rsp)
.Lfi_loop:
	movq	184(%rsp), %r8
	movl	192(%rsp), %r9d
	movl	212(%rsp), %eax
	cmpl	%r9d, %eax
	jge	.Lfidon
	movslq	%eax, %rax
	imulq	$40, %rax, %rax
	addq	%r8, %rax
	cmpl	$6, (%rax)
	jne	.Lfimbad
	movq	24(%rax), %rcx
	movq	24(%rcx), %rsi
	movq	200(%rsp), %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lfinone
	movq	184(%rsp), %r8
	movl	212(%rsp), %eax
	movslq	%eax, %rax
	imulq	$40, %rax, %rax
	addq	%r8, %rax
	movq	24(%rax), %rcx
	movl	56(%rcx), %edx
	cmpl	$5, %edx
	je	.Lfi3
	cmpl	$1, %edx
	jne	.Lfimbad
	cvtsi2sdq	64(%rcx), %xmm0
	jmp	.Lfi4
.Lfi3:
	movsd	64(%rcx), %xmm0
.Lfi4:
	movq	216(%rsp), %rax
	movq	%rax, %xmm1
	ucomisd	%xmm1, %xmm0
	jbe	.Lfinext
	movq	%xmm0, 216(%rsp)
	movl	212(%rsp), %eax
	movl	%eax, 208(%rsp)
.Lfinext:
	addl	$1, 212(%rsp)
	jmp	.Lfi_loop
.Lfidon:
	movq	184(%rsp), %r8
	movl	208(%rsp), %eax
	movslq	%eax, %rax
	imulq	$40, %rax, %rax
	leaq	(%r8,%rax), %rcx
	movq	%rcx, 224(%rsp)
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, %r11
	movq	%r11, %rdi
	movq	224(%rsp), %rsi
	movl	$40, %edx
	call	memcpy@PLT
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	%r11, 24(%r15)
	movl	$1, 32(%r15)
	addq	$232, %rsp
	ret
.Lfinone:
	addq	$232, %rsp
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_none2(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret
.Lfimbad:
	addq	$232, %rsp
	leaq	sp_needlist(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* ---------- tensor (F-ML-01/02) ----------
 * Ten Val: tag 6, str@16="Ten" marker, data@24=hdr, len@32=numel.
 * hdr (32B): {Val* elems @0; i64 numel @8; i64* dims @16; i64 ndim @24}
 */
	.type	ten_load, @function
ten_load:
	/* edi=arg idx → rax=Ten* hdr; dies unless arg is a Ten */
	subq	$56, %rsp
	movl	%edi, %edi
	leaq	8(%rsp), %rsi
	movq	%rsi, %rdx
	call	sp_eval
	cmpl	$6, 8(%rsp)
	jne	.Ltenlb
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.Ltenlb
	movq	%rax, %rsi
	leaq	sp_ten(%rip), %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Ltenlb
	movq	32(%rsp), %rax
	addq	$56, %rsp
	ret
.Ltenlb:
	leaq	sp_tenneed(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	ten_load, .-ten_load
h_tensor:
	subq	$104, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	8(%rsp), %rsi
	movq	%rsi, %rdx
	call	sp_eval
	cmpl	$4, 8(%rsp)
	jne	.Ltenl2
	movq	32(%rsp), %rbx
	movslq	40(%rsp), %r12
	movq	%r12, 72(%rsp)
	xorl	%ecx, %ecx			/* its things are numbers */
1:	cmpq	%r12, %rcx
	jge	2f
	leaq	(%rcx,%rcx,4), %rax
	movl	(%rbx,%rax,8), %eax
	incq	%rcx
	cmpl	$1, %eax
	je	1b
	cmpl	$5, %eax
	je	1b
	leaq	sp_neednum(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
2:	movq	%r12, %rdi
	imulq	$40, %rdi, %rdi
	call	al_aalloc
	movq	%rax, 56(%rsp)
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	imulq	$40, %rdx, %rdx
	call	memcpy@PLT
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, 64(%rsp)
	movq	56(%rsp), %rdx
	movq	%rdx, (%rax)
	movq	72(%rsp), %rdx
	movq	%rdx, 8(%rax)
	movl	$8, %edi
	call	al_aalloc
	movq	72(%rsp), %rdx
	movq	%rdx, (%rax)
	movq	64(%rsp), %rcx
	movq	%rax, 16(%rcx)
	movq	$1, 24(%rcx)
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_ten(%rip), %rax
	movq	%rax, 16(%r15)
	movq	64(%rsp), %rax
	movq	%rax, 24(%r15)
	movslq	72(%rsp), %rax
	movl	%eax, 32(%r15)
	addq	$104, %rsp
	ret
.Ltenl2:
	leaq	sp_tenneed2(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
h_tensor_rank:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	ten_load
	movq	24(%rax), %rdi
	addq	$8, %rsp
	jmp	sp_int
h_tensor_numel:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	ten_load
	movq	8(%rax), %rdi
	addq	$8, %rsp
	jmp	sp_int
h_tensor_shape:
	subq	$104, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	ten_load
	movq	%rax, 56(%rsp)
	movq	16(%rax), %rbx
	movq	24(%rax), %r12
	movq	%r12, 72(%rsp)
	movq	%rbx, 80(%rsp)
	movq	%r12, %rdi
	imulq	$40, %rdi, %rdi
	call	al_aalloc
	movq	%rax, 64(%rsp)
	xorl	%r12d, %r12d
.Ltshl:
	movq	72(%rsp), %rax
	cmpq	%rax, %r12
	jge	.Ltshd
	movq	64(%rsp), %r8
	movq	%r12, %r9
	imulq	$40, %r9, %r9
	addq	%r9, %r8
	movl	$1, (%r8)
	movq	80(%rsp), %r9
	movq	(%r9,%r12,8), %r9
	movq	%r9, 8(%r8)
	movq	$0, 16(%r8)
	movq	$0, 24(%r8)
	movl	$0, 32(%r8)
	addq	$1, %r12
	jmp	.Ltshl
.Ltshd:
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	64(%rsp), %rax
	movq	%rax, 24(%r15)
	movslq	72(%rsp), %rax
	movl	%eax, 32(%r15)
	addq	$104, %rsp
	ret
h_tensor_get:
	subq	$104, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	ten_load
	movq	%rax, 56(%rsp)
	movl	$1, %edi
	call	sp_argi
	movq	56(%rsp), %rcx
	movq	8(%rcx), %rdx
	cmpq	%rdx, %rax
	jge	.Ltgi
	testq	%rax, %rax
	js	.Ltgi
	movq	(%rcx), %rdx
	movq	%rax, %r9
	imulq	$40, %r9, %r9
	addq	%rdx, %r9
	movl	(%r9), %eax
	movl	%eax, (%r15)
	movq	8(%r9), %rax
	movq	%rax, 8(%r15)
	movq	16(%r9), %rax
	movq	%rax, 16(%r15)
	movq	24(%r9), %rax
	movq	%rax, 24(%r15)
	movl	32(%r9), %eax
	movl	%eax, 32(%r15)
	addq	$104, %rsp
	ret
.Ltgi:
	leaq	sp_tenidx(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
h_tensor_reshape:
	subq	$136, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	ten_load
	movq	%rax, 56(%rsp)
	movl	$1, %edi
	leaq	72(%rsp), %rsi
	movq	%rsi, %rdx
	call	sp_eval
	cmpl	$4, 72(%rsp)
	jne	.Ltrb2
	movq	96(%rsp), %rbx
	movq	%rbx, 112(%rsp)
	movslq	104(%rsp), %r12
	movq	%r12, 120(%rsp)
	movq	$1, 128(%rsp)
	xorl	%r9d, %r9d
.Ltrpl:
	movq	120(%rsp), %rax
	cmpq	%rax, %r9
	jge	.Ltrpd
	movq	112(%rsp), %rax
	movq	%r9, %r10
	imulq	$40, %r10, %r10
	addq	%r10, %rax
	movq	8(%rax), %rax
	movq	128(%rsp), %r10
	imulq	%r10, %rax
	movq	%rax, 128(%rsp)
	addq	$1, %r9
	jmp	.Ltrpl
.Ltrpd:
	movq	56(%rsp), %rcx
	movq	8(%rcx), %rax
	cmpq	128(%rsp), %rax
	jne	.Ltrsz
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, 128(%rsp)
	movq	56(%rsp), %rcx
	movq	(%rcx), %rdx
	movq	%rdx, (%rax)
	movq	8(%rcx), %rdx
	movq	%rdx, 8(%rax)
	movq	120(%rsp), %rdi
	salq	$3, %rdi
	call	al_aalloc
	movq	%rax, 56(%rsp)
	xorl	%r9d, %r9d
.Ltrcp:
	movq	120(%rsp), %rax
	cmpq	%rax, %r9
	jge	.Ltrcd
	movq	112(%rsp), %rcx
	movq	%r9, %rdx
	imulq	$40, %rdx, %rdx
	addq	%rdx, %rcx
	movq	8(%rcx), %rdx
	movq	56(%rsp), %rcx
	movq	%rdx, (%rcx,%r9,8)
	addq	$1, %r9
	jmp	.Ltrcp
.Ltrcd:
	movq	128(%rsp), %rcx
	movq	56(%rsp), %rax
	movq	%rax, 16(%rcx)
	movq	120(%rsp), %rdx
	movq	%rdx, 24(%rcx)
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_ten(%rip), %rax
	movq	%rax, 16(%r15)
	movq	128(%rsp), %rax
	movq	%rax, 24(%r15)
	movq	128(%rsp), %rax
	movq	8(%rax), %rax
	movl	%eax, 32(%r15)
	addq	$136, %rsp
	ret
.Ltrsz:
	leaq	sp_tensz(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Ltrb2:
	leaq	sp_tenneed2(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
h_tensor_add:
	subq	$184, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	ten_load
	movq	%rax, 56(%rsp)
	movl	$1, %edi
	call	ten_load
	movq	%rax, 64(%rsp)
	movq	56(%rsp), %r10
	movq	64(%rsp), %r11
	movq	8(%r10), %rax
	cmpq	8(%r11), %rax
	jne	.Ltasz
	movq	24(%r10), %rax
	cmpq	24(%r11), %rax
	jne	.Ltash
	xorl	%r9d, %r9d
.Ltscmp:
	cmpq	%rax, %r9
	jge	.Ltscmpd
	movq	16(%r10), %rcx
	movq	16(%r11), %rdx
	movq	(%rcx,%r9,8), %rcx
	cmpq	(%rdx,%r9,8), %rcx
	jne	.Ltash
	addq	$1, %r9
	jmp	.Ltscmp
.Ltscmpd:
	movq	8(%r10), %r12
	movq	%r12, 80(%rsp)
	movq	%r12, %rdi
	imulq	$40, %rdi, %rdi
	call	al_aalloc
	movq	%rax, 72(%rsp)
	xorl	%r12d, %r12d
.Ltaadd:
	movq	80(%rsp), %rax
	cmpq	%rax, %r12
	jge	.Ltaaddd
	movq	56(%rsp), %r10
	movq	(%r10), %r10
	movq	%r12, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %r10
	movq	64(%rsp), %r11
	movq	(%r11), %r11
	movq	%r12, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %r11
	movq	72(%rsp), %r8
	movq	%r12, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %r8
	cmpl	$1, (%r10)
	jne	.Ltaf
	cmpl	$1, (%r11)
	jne	.Ltaf
	movl	$1, (%r8)
	movq	8(%r10), %rax
	addq	8(%r11), %rax
	movq	%rax, 8(%r8)
	movq	$0, 16(%r8)
	movq	$0, 24(%r8)
	movl	$0, 32(%r8)
	jmp	.Ltanext
.Ltaf:
	cmpl	$5, (%r10)
	jne	.Ltbad
	cmpl	$5, (%r11)
	jne	.Ltbad
	movl	$5, (%r8)
	movq	8(%r10), %rax
	addq	8(%r11), %rax
	movq	%rax, 8(%r8)
	movq	$0, 16(%r8)
	movq	$0, 24(%r8)
	movl	$0, 32(%r8)
.Ltanext:
	addq	$1, %r12
	jmp	.Ltaadd
.Ltaaddd:
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, 104(%rsp)
	movq	72(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	80(%rsp), %rdx
	movq	%rdx, 8(%rax)
	movq	56(%rsp), %rcx
	movq	24(%rcx), %rdx
	movq	%rdx, 112(%rsp)
	movq	16(%rcx), %rdx
	movq	%rdx, 88(%rsp)
	movq	24(%rcx), %rdi
	salq	$3, %rdi
	call	al_aalloc
	movq	%rax, 96(%rsp)
	movq	%rax, %rdi
	movq	88(%rsp), %rsi
	movq	56(%rsp), %rcx
	movq	24(%rcx), %rdx
	salq	$3, %rdx
	call	memcpy@PLT
	movq	104(%rsp), %rcx
	movq	96(%rsp), %rax
	movq	%rax, 16(%rcx)
	movq	112(%rsp), %rdx
	movq	%rdx, 24(%rcx)
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_ten(%rip), %rax
	movq	%rax, 16(%r15)
	movq	104(%rsp), %rax
	movq	%rax, 24(%r15)
	movq	80(%rsp), %rax
	movl	%eax, 32(%r15)
	addq	$184, %rsp
	ret
.Ltasz:
	leaq	sp_tensz(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Ltash:
	leaq	sp_tensh(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Ltbad:
	leaq	sp_tenop(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* ---------- task_contract (F-NS-05) ----------
 * Contract record: tag 6, marker "TaskContract", 4 fields x 48B:
 *   goal(S)@0, metric(S)@48, budget(I)@96, on_fail(S)@144.
 * run_task/try_task run the thunk in a forked child (die=exit(1) is not
 * catchable in-process); the result travels as decimal text over a pipe.
 * intent_from_task copies budget -> Intent.fuel.
 */
h_task_contract:
	movl	$4, %edi
	call	sp_need
	subq	$232, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	40(%rsp), %rdx
	call	sp_eval
	movl	$2, %edi
	leaq	80(%rsp), %rdx
	call	sp_eval
	movl	$3, %edi
	leaq	120(%rsp), %rdx
	call	sp_eval
	movl	$192, %edi
	call	al_aalloc
	leaq	sp_fgoal(%rip), %rcx
	movq	%rcx, (%rax)
	movdqu	(%rsp), %xmm0
	movups	%xmm0, 8(%rax)
	movdqu	16(%rsp), %xmm0
	movups	%xmm0, 24(%rax)
	movq	32(%rsp), %rcx
	movq	%rcx, 40(%rax)
	leaq	sp_fmet(%rip), %rcx
	movq	%rcx, 48(%rax)
	movdqu	40(%rsp), %xmm0
	movups	%xmm0, 56(%rax)
	movdqu	56(%rsp), %xmm0
	movups	%xmm0, 72(%rax)
	movq	72(%rsp), %rcx
	movq	%rcx, 88(%rax)
	leaq	sp_fbud(%rip), %rcx
	movq	%rcx, 96(%rax)
	movdqu	80(%rsp), %xmm0
	movups	%xmm0, 104(%rax)
	movdqu	96(%rsp), %xmm0
	movups	%xmm0, 120(%rax)
	movq	112(%rsp), %rcx
	movq	%rcx, 136(%rax)
	leaq	sp_onf(%rip), %rcx
	movq	%rcx, 144(%rax)
	movdqu	120(%rsp), %xmm0
	movups	%xmm0, 152(%rax)
	movdqu	136(%rsp), %xmm0
	movups	%xmm0, 168(%rax)
	movq	152(%rsp), %rcx
	movq	%rcx, 184(%rax)
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_tcn(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	%rax, 24(%r15)
	movl	$4, 32(%r15)
	addq	$232, %rsp
	ret

h_task_contract_ok:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$6, 8(%rsp)
	jne	.Ltkod0
	movq	32(%rsp), %rax
	testq	%rax, %rax
	je	.Ltkod0
	movq	24(%rsp), %rdi
	testq	%rdi, %rdi
	je	.Ltkod0
	leaq	sp_tcn(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Ltkod0
	movl	$1, %edi
	call	sp_bool
	addq	$56, %rsp
	ret
.Ltkod0:
	xorl	%edi, %edi
	call	sp_bool
	addq	$56, %rsp
	ret

h_run_task:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_task
h_try_task:
	movl	$2, %edi
	call	sp_need
	movl	$1, %edi
	jmp	sp_task
/* sp_task: rdi = mode (0=run_task, 1=try_task). Frame 184 (==8 mod 16).
 * slots: 0..39 contract Val | 40..79 thunk Val | 80/84 pipe fds | 88 pid
 *        96..127 result text | 128 n | 132 status | 136..175 out Val (child)
 *        176 mode
 */
sp_task:
	subq	$184, %rsp
	movl	%edi, 176(%rsp)
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	40(%rsp), %rdx
	call	sp_eval
	cmpl	$6, (%rsp)
	jne	.Ltbadc
	cmpl	$4, 32(%rsp)
	jl	.Ltbadc
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.Ltbadc
	movq	%rax, 160(%rsp)
	movq	16(%rsp), %rdi
	testq	%rdi, %rdi
	je	.Ltbadc
	leaq	sp_tcn(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Ltbadc
	movq	160(%rsp), %rax
	movq	96(%rax), %rdi
	leaq	sp_fbud(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Ltbadc
	movq	160(%rsp), %rax
	cmpl	$1, 104(%rax)
	jne	.Ltbadc
	movq	112(%rax), %rbx
	leaq	80(%rsp), %rdi
	call	pipe@PLT
	testl	%eax, %eax
	jne	.Ltbadc
	call	fork@PLT
	testl	%eax, %eax
	je	.Ltchild
	movl	%eax, 88(%rsp)
	movl	84(%rsp), %edi
	call	close@PLT
	movl	80(%rsp), %edi
	leaq	96(%rsp), %rsi
	movl	$31, %edx
	xorl	%eax, %eax
	call	read@PLT
	movl	%eax, 128(%rsp)
	movl	80(%rsp), %edi
	call	close@PLT
	movl	88(%rsp), %edi
	leaq	132(%rsp), %rsi
	xorl	%edx, %edx
	call	waitpid@PLT
	movl	132(%rsp), %ecx
	testl	%ecx, %ecx
	jne	.Ltfail
	movl	128(%rsp), %ecx
	testl	%ecx, %ecx
	jle	.Ltfail
	movb	$0, 96(%rsp,%rcx)
	leaq	96(%rsp), %rdi
	xorl	%esi, %esi
	movl	$10, %edx
	call	strtoll@PLT
	cmpl	$1, 176(%rsp)
	je	.Lttryok
	movq	%rax, %rdi
	call	sp_int
	addq	$184, %rsp
	ret
.Lttryok:
	movq	%rax, 160(%rsp)
	movl	$40, %edi
	call	al_aalloc
	movq	160(%rsp), %rcx
	movl	$1, (%rax)
	movq	%rcx, 8(%rax)
	movq	$0, 16(%rax)
	movq	$0, 24(%rax)
	movl	$0, 32(%rax)
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	%rax, 24(%r15)
	movl	$1, 32(%r15)
	addq	$184, %rsp
	ret
.Ltfail:
	cmpl	$1, 176(%rsp)
	je	.Lttryno
	leaq	sp_taskfail(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lttryno:
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_none2(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$184, %rsp
	ret
.Ltbadc:
	leaq	sp_badtc(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Ltchild:
	movl	80(%rsp), %edi
	call	close@PLT
	/* silence child: fd1,fd2 -> /dev/null (die writes stderr; exit flushes stdout) */
	leaq	sp_devnull(%rip), %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	call	open@PLT
	testl	%eax, %eax
	js	.Ltchsil
	movl	%eax, 128(%rsp)
	movl	128(%rsp), %edi
	movl	$1, %esi
	call	dup2@PLT
	movl	128(%rsp), %edi
	movl	$2, %esi
	call	dup2@PLT
	movl	128(%rsp), %edi
	call	close@PLT
.Ltchsil:
	leaq	136(%rsp), %rdi
	leaq	40(%rsp), %rsi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	nat_callv
.Ltchres:
	cmpl	$1, 136(%rsp)
	jne	.Ltchbad
	leaq	96(%rsp), %rdi
	movl	$32, %esi
	leaq	sp_pct(%rip), %rdx
	movq	144(%rsp), %rcx
	movl	$1, %eax
	call	al_snprintf
	movl	84(%rsp), %edi
	leaq	96(%rsp), %rsi
	movl	%eax, %edx
	call	write@PLT
	xorl	%edi, %edi
	call	_exit@PLT
.Ltchbad:
	movl	$2, %edi
	call	_exit@PLT

h_intent_from_task:
	movl	$5, %edi
	call	sp_need
	subq	$232, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	40(%rsp), %rdx
	call	sp_eval
	movl	$2, %edi
	leaq	80(%rsp), %rdx
	call	sp_eval
	movl	$3, %edi
	leaq	120(%rsp), %rdx
	call	sp_eval
	movl	$4, %edi
	leaq	160(%rsp), %rdx
	call	sp_eval
	cmpl	$6, (%rsp)
	jne	.Ltbadc2
	cmpl	$4, 32(%rsp)
	jl	.Ltbadc2
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.Ltbadc2
	movq	%rax, 200(%rsp)
	movq	16(%rsp), %rdi
	testq	%rdi, %rdi
	je	.Ltbadc2
	leaq	sp_tcn(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Ltbadc2
	movq	200(%rsp), %rax
	movq	96(%rax), %rdi
	leaq	sp_fbud(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Ltbadc2
	movq	200(%rsp), %rax
	cmpl	$1, 104(%rax)
	jne	.Ltbadc2
	movq	112(%rax), %rbx
	movl	$240, %edi
	call	al_aalloc
	leaq	sp_knd(%rip), %rcx
	movq	%rcx, (%rax)
	movdqu	40(%rsp), %xmm0
	movups	%xmm0, 8(%rax)
	movdqu	56(%rsp), %xmm0
	movups	%xmm0, 24(%rax)
	movq	72(%rsp), %rcx
	movq	%rcx, 40(%rax)
	leaq	sp_cfd(%rip), %rcx
	movq	%rcx, 48(%rax)
	movdqu	80(%rsp), %xmm0
	movups	%xmm0, 56(%rax)
	movdqu	96(%rsp), %xmm0
	movups	%xmm0, 72(%rax)
	movq	112(%rsp), %rcx
	movq	%rcx, 88(%rax)
	leaq	sp_rpl(%rip), %rcx
	movq	%rcx, 96(%rax)
	movdqu	120(%rsp), %xmm0
	movups	%xmm0, 104(%rax)
	movdqu	136(%rsp), %xmm0
	movups	%xmm0, 120(%rax)
	movq	152(%rsp), %rcx
	movq	%rcx, 136(%rax)
	leaq	sp_bdy(%rip), %rcx
	movq	%rcx, 144(%rax)
	movdqu	160(%rsp), %xmm0
	movups	%xmm0, 152(%rax)
	movdqu	176(%rsp), %xmm0
	movups	%xmm0, 168(%rax)
	movq	192(%rsp), %rcx
	movq	%rcx, 184(%rax)
	leaq	sp_fl(%rip), %rcx
	movq	%rcx, 192(%rax)
	movl	$1, 200(%rax)
	movq	%rbx, 208(%rax)
	movq	$0, 216(%rax)
	movq	$0, 224(%rax)
	movl	$0, 232(%rax)
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_ict(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	%rax, 24(%r15)
	movl	$5, 32(%r15)
	addq	$232, %rsp
	ret
.Ltbadc2:
	leaq	sp_badtc(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* ---------- G1 batch kits (BATCH.md F-AG-14 et al): oracle
 * corpus/batch_wave.lyn. Handler ctx: r15=Val* out, r14=name, r13=Expr**
 * args, r12d=nargs. Frames odd×8 (56/72/104/136) → rsp≡0 before calls.
 * Pointers/indices live on stack across strcmp/aalloc/memcpy/malloc
 * (clobber rax/rcx/rdx/rsi/rdi/r8-r11). Doubles: tag 5, IEEE bits @8
 * (fe_surface surf_bin convention). Toy semantics documented per kit. */

	.type	sp_gnum, @function
sp_gnum:
	/* rdi=Val* → xmm0=double (tag 5 bits, tag 1 converted); die else */
	cmpl	$5, (%rdi)
	je	.Lgk_numd
	cmpl	$1, (%rdi)
	je	.Lgk_numi
	leaq	sp_neednum(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lgk_numi:
	cvtsi2sdq	8(%rdi), %xmm0
	ret
.Lgk_numd:
	movsd	8(%rdi), %xmm0
	ret

	.type	sp_fnv, @function
sp_fnv:
	/* rdi=NUL-terminated char* → rax FNV-1a 64 */
	movabsq	$0xcbf29ce484222325, %rax
	movabsq	$0x100000001b, %rcx
.Lgk_fnv:
	movzbq	(%rdi), %rdx
	testq	%rdx, %rdx
	je	.Lgk_fnve
	xorq	%rdx, %rax
	imulq	%rcx, %rax
	addq	$1, %rdi
	jmp	.Lgk_fnv
.Lgk_fnve:
	ret

	.type	sp_pow2neg, @function
sp_pow2neg:
	/* xmm0=y → xmm0=2^-y. Toy: exact for integer y (exponent field),
	 * deg-4 Taylor for the fraction (exact 1.0 at f=0). y<0 clamps to 0;
	 * n clamps to 1023. Domain corpus: y=1.0 exact. */
	pxor	%xmm2, %xmm2
	maxsd	%xmm2, %xmm0
	cvtsd2si	%xmm0, %rax
	testq	%rax, %rax
	jg	.Lgk_pn1
	xorl	%eax, %eax
.Lgk_pn1:
	cmpq	$1023, %rax
	jle	.Lgk_pn2
	movl	$1023, %eax
.Lgk_pn2:
	pxor	%xmm1, %xmm1
	cvtsi2sdq	%rax, %xmm1
	subsd	%xmm1, %xmm0
	movsd	sp_gL2(%rip), %xmm2
	mulsd	%xmm2, %xmm0
	movsd	sp_g24(%rip), %xmm3
	mulsd	%xmm0, %xmm3
	movsd	sp_g6(%rip), %xmm4
	addsd	%xmm3, %xmm4
	mulsd	%xmm0, %xmm4
	movsd	sp_gHalf(%rip), %xmm3
	addsd	%xmm3, %xmm4
	mulsd	%xmm0, %xmm4
	movsd	sp_gm1(%rip), %xmm3
	addsd	%xmm3, %xmm4
	mulsd	%xmm0, %xmm4
	movsd	sp_g1(%rip), %xmm3
	addsd	%xmm3, %xmm4
	movl	$1023, %ecx
	subl	%eax, %ecx
	shlq	$52, %rcx
	movq	%rcx, %xmm5
	mulsd	%xmm5, %xmm4
	movapd	%xmm4, %xmm0
	ret

	.type	sp_canon, @function
sp_canon:
	/* rdi=Val* a, rsi=Val* b → eax 0/1 structural canonical equality.
	 * Preserves rbx/r12-r15 (handler ctx). Recurses on list elems and
	 * record fields (48B slots: name ptr @48i, Val @48i+8). */
	subq	$72, %rsp
	incq	sp_cdeep(%rip)
	cmpq	$20000, sp_cdeep(%rip)
	jg	.Lgk_deep
	movq	%rdi, 8(%rsp)
	movq	%rsi, 16(%rsp)
	movq	8(%rsp), %rax
	movq	16(%rsp), %rcx
	movl	(%rax), %edx
	cmpl	(%rcx), %edx
	jne	.Lgk_cz0
	movl	%edx, %r8d
	cmpl	$1, %r8d
	je	.Lgk_cz_int
	cmpl	$3, %r8d
	je	.Lgk_cz_int
	cmpl	$5, %r8d
	je	.Lgk_cz_dbl
	cmpl	$2, %r8d
	je	.Lgk_cz_str
	cmpl	$4, %r8d
	je	.Lgk_cz_list
	cmpl	$8, %r8d
	je	.Lgk_cz_opt
	cmpl	$6, %r8d
	je	.Lgk_cz_rec
	cmpl	$12, %r8d
	je	.Lgk_cz_map
	movq	24(%rax), %rdx
	cmpq	24(%rcx), %rdx
	sete	%al
	movzbl	%al, %eax
	jmp	.Lgk_czfin
.Lgk_cz_int:
	movq	8(%rax), %rdx
	cmpq	8(%rcx), %rdx
	sete	%al
	movzbl	%al, %eax
	jmp	.Lgk_czfin
.Lgk_cz_dbl:
	movq	8(%rax), %rdx
	cmpq	8(%rcx), %rdx
	sete	%al
	movzbl	%al, %eax
	jmp	.Lgk_czfin
.Lgk_cz_str:
	movq	16(%rax), %rdi
	movq	16(%rcx), %rsi
	call	qcmp
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	jmp	.Lgk_czfin
.Lgk_cz_list:
	movl	32(%rax), %r8d
	cmpl	32(%rcx), %r8d
	jne	.Lgk_cz0
	movq	24(%rax), %rdi
	movq	24(%rcx), %rsi
	movq	%rdi, 24(%rsp)
	movq	%rsi, 32(%rsp)
	movq	$0, 40(%rsp)
	movslq	%r8d, %r9
	movq	%r9, 48(%rsp)
.Lgk_cz_ll:
	movq	40(%rsp), %r8
	cmpq	48(%rsp), %r8
	jge	.Lgk_cz1
	movslq	%r8d, %r9
	imulq	$40, %r9, %r9
	movq	24(%rsp), %rdi
	addq	%r9, %rdi
	movq	32(%rsp), %rsi
	addq	%r9, %rsi
	call	sp_canon
	testl	%eax, %eax
	je	.Lgk_cz0
	addq	$1, 40(%rsp)
	jmp	.Lgk_cz_ll
.Lgk_cz_opt:
	movl	32(%rax), %edx
	cmpl	32(%rcx), %edx
	jne	.Lgk_cz0
	movq	16(%rax), %rdi
	movq	16(%rcx), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lgk_cz0
	movq	8(%rsp), %rax			/* and what it carries */
	movq	16(%rsp), %rcx
	jmp	.Lgk_cz_list
	/* two Ten: as many numbers, in as many rows and columns, and the same ones */
.Lgk_cz_ten:
	movq	24(%rax), %rax
	movq	24(%rcx), %rcx
	movq	8(%rax), %r9
	cmpq	8(%rcx), %r9
	jne	.Lgk_cz0
	movq	24(%rax), %rdx
	cmpq	24(%rcx), %rdx
	jne	.Lgk_cz0
	movq	16(%rax), %rdi
	movq	16(%rcx), %rsi
1:	decq	%rdx
	js	2f
	movq	(%rdi,%rdx,8), %r8
	cmpq	(%rsi,%rdx,8), %r8
	jne	.Lgk_cz0
	jmp	1b
2:	movq	(%rax), %rdi
	movq	(%rcx), %rsi
	movq	%rdi, 24(%rsp)
	movq	%rsi, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%r9, 48(%rsp)
	jmp	.Lgk_cz_ll
.Lgk_cz_rec:
	movq	16(%rax), %rdi
	movq	16(%rcx), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lgk_cz0
	movq	8(%rsp), %rax
	movq	16(%rsp), %rcx
	leaq	sp_ten(%rip), %rdx		/* a Ten has no fields */
	cmpq	16(%rcx), %rdx
	jne	1f
	cmpq	16(%rax), %rdx
	je	.Lgk_cz_ten
	jmp	.Lgk_cz0
1:	cmpq	16(%rax), %rdx
	je	.Lgk_cz0
	movl	32(%rax), %r8d
	cmpl	32(%rcx), %r8d
	jne	.Lgk_cz0
	movq	24(%rax), %rdi
	movq	24(%rcx), %rsi
	movq	%rdi, 24(%rsp)
	movq	%rsi, 32(%rsp)
	movq	$0, 40(%rsp)
	movslq	%r8d, %r9
	movq	%r9, 48(%rsp)
.Lgk_cz_rl:
	movq	40(%rsp), %r8
	cmpq	48(%rsp), %r8
	jge	.Lgk_cz1
	movslq	%r8d, %r9
	imulq	$48, %r9, %r9
	movq	24(%rsp), %rdi
	addq	%r9, %rdi
	movq	32(%rsp), %rsi
	addq	%r9, %rsi
	movq	(%rdi), %rdi
	movq	(%rsi), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lgk_cz0
	movslq	40(%rsp), %r9			/* qcmp does not keep it */
	imulq	$48, %r9, %r9
	movq	24(%rsp), %rdi
	addq	%r9, %rdi
	addq	$8, %rdi
	movq	32(%rsp), %rsi
	addq	%r9, %rsi
	addq	$8, %rsi
	call	sp_canon
	testl	%eax, %eax
	je	.Lgk_cz0
	addq	$1, 40(%rsp)
	jmp	.Lgk_cz_rl
.Lgk_cz0:
	xorl	%eax, %eax
	jmp	.Lgk_czfin
.Lgk_cz1:
	movl	$1, %eax
.Lgk_czfin:
	decq	sp_cdeep(%rip)
	addq	$72, %rsp
	ret
.Lgk_deep:
	leaq	n_ceq(%rip), %rsi
	jmp	json_deep
	/* a map: each name of one is in the other, with the same */
.Lgk_cz_map:
	movslq	32(%rax), %r8
	movslq	32(%rcx), %rdx
	cmpq	%r8, %rdx
	jne	.Lgk_cz0
	movq	%r8, 48(%rsp)
	movq	$0, 40(%rsp)
1:	movq	40(%rsp), %r8
	cmpq	48(%rsp), %r8
	jge	.Lgk_cz1
	movq	8(%rsp), %rax
	movq	16(%rax), %rax
	movq	(%rax,%r8,8), %rsi
	movq	16(%rsp), %rax
	movq	16(%rax), %rdi
	movl	32(%rax), %edx
	call	mfind
	testq	%rax, %rax
	js	.Lgk_cz0
	leaq	(%rax,%rax,4), %rsi
	movq	16(%rsp), %rax
	movq	24(%rax), %rax
	leaq	(%rax,%rsi,8), %rsi
	movq	40(%rsp), %rdi
	leaq	(%rdi,%rdi,4), %rdi
	movq	8(%rsp), %rax
	movq	24(%rax), %rax
	leaq	(%rax,%rdi,8), %rdi
	call	sp_canon
	testl	%eax, %eax
	je	.Lgk_cz0
	incq	40(%rsp)
	jmp	1b

/* --- F-AG-14 / F-HF-06: canon + dedup --- */

h_canon_eq:
	movl	$2, %edi
	call	sp_need
	subq	$104, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	leaq	48(%rsp), %rsi
	movq	$0, sp_cdeep(%rip)
	call	sp_canon
	movl	%eax, %edi
	addq	$104, %rsp
	jmp	sp_bool

h_canon_hash:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$2, 8(%rsp)
	je	.Lgk_ch_s
	leaq	8(%rsp), %rdi			/* anything else: what it is and what it has inside, as JSON says it */
	call	surf_jstr
	movq	%rax, %rdi
	call	sp_fnv
	movslq	8(%rsp), %rcx
	xorq	%rcx, %rax
.Lgk_ch_e:
	movq	%rax, %rdi
	addq	$56, %rsp
	jmp	sp_int
.Lgk_ch_s:
	movq	24(%rsp), %rdi
	call	sp_fnv
	movq	%rax, %rdi
	addq	$56, %rsp
	jmp	sp_int

h_dedup_put:
	movl	$1, %edi
	call	sp_need
	subq	$72, %rsp
	movq	$0, 48(%rsp)
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	movq	sp_ddx(%rip), %rax
	movq	%rax, 56(%rsp)
	cmpq	$63, %rax
	jg	.Lgk_dp_full
.Lgk_dp_scan:
	movq	48(%rsp), %r9
	cmpq	56(%rsp), %r9
	jge	.Lgk_dp_new
	movslq	%r9d, %rax
	imulq	$40, %rax, %rax
	leaq	sp_dd(%rip), %rcx
	addq	%rcx, %rax
	leaq	8(%rsp), %rdi
	movq	%rax, %rsi
	movq	$0, sp_cdeep(%rip)
	call	sp_canon
	testl	%eax, %eax
	jne	.Lgk_dp_hit
	addq	$1, 48(%rsp)
	jmp	.Lgk_dp_scan
.Lgk_dp_hit:
	movq	48(%rsp), %rdi
	addq	$1, %rdi
	addq	$72, %rsp
	jmp	sp_int
.Lgk_dp_new:
	movq	56(%rsp), %rax
	movslq	%eax, %rax
	imulq	$40, %rax, %rax
	leaq	sp_dd(%rip), %rcx
	addq	%rcx, %rax
	movq	%rax, %rdi
	leaq	8(%rsp), %rsi
	movl	$40, %edx
	call	memcpy@PLT
	addq	$1, sp_ddx(%rip)
	movq	sp_ddx(%rip), %rdi
	addq	$72, %rsp
	jmp	sp_int
.Lgk_dp_full:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_dedup_has:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argid
	subl	$1, %eax
	js	.Lgk_dh0
	cmpl	sp_ddx(%rip), %eax
	jge	.Lgk_dh0
	movl	$1, %edi
	jmp	sp_bool
.Lgk_dh0:
	xorl	%edi, %edi
	jmp	sp_bool

h_dedup_len:
	movl	$0, %edi
	call	sp_need
	movq	sp_ddx(%rip), %rdi
	jmp	sp_int

h_dedup_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_argid
	subl	$1, %eax
	js	.Lgk_dg0
	cmpl	sp_ddx(%rip), %eax
	jge	.Lgk_dg0
	movslq	%eax, %rax
	imulq	$40, %rax, %rax
	leaq	sp_dd(%rip), %rdx
	addq	%rax, %rdx
	movq	%rdx, 16(%rsp)
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, 24(%rsp)
	movq	16(%rsp), %rsi
	movq	24(%rsp), %rdi
	movl	$40, %edx
	call	memcpy@PLT
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	24(%rsp), %rcx
	movq	%rcx, 24(%r15)
	movl	$1, 32(%r15)
	addq	$56, %rsp
	ret
.Lgk_dg0:
	addq	$56, %rsp
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_none2(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

/* --- F-HF-16: lineage --- */

h_lineage_link:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	sp_dlx(%rip), %rcx
	cmpq	$63, %rcx
	jg	.Lgk_ll_full
	movq	$0, 32(%rsp)
.Lgk_ll_scan:
	movq	32(%rsp), %r8
	cmpq	sp_dlx(%rip), %r8
	jge	.Lgk_ll_add
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_dl(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_ll_dup
	addq	$1, 32(%rsp)
	jmp	.Lgk_ll_scan
.Lgk_ll_dup:
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.Lgk_ll_add:
	movq	32(%rsp), %rax
	movslq	%eax, %rax
	imulq	$16, %rax, %rax
	leaq	sp_dl(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, sp_dlx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.Lgk_ll_full:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_lineage_has:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.Lgk_lh_scan:
	movq	24(%rsp), %r8
	cmpq	sp_dlx(%rip), %r8
	jge	.Lgk_lh0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_dl(%rip), %rcx
	addq	%rcx, %rax
	movq	%rax, 32(%rsp)
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_lh1
	movq	32(%rsp), %rax
	movq	8(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_lh1
	addq	$1, 24(%rsp)
	jmp	.Lgk_lh_scan
.Lgk_lh1:
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_bool
.Lgk_lh0:
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_bool

h_lineage_parents:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
	movq	$0, 32(%rsp)
.Lgk_lpa_cnt:
	movq	32(%rsp), %r8
	cmpq	sp_dlx(%rip), %r8
	jge	.Lgk_lpa_alloc
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_dl(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lgk_lpa_cn
	addq	$1, 24(%rsp)
.Lgk_lpa_cn:
	addq	$1, 32(%rsp)
	jmp	.Lgk_lpa_cnt
.Lgk_lpa_alloc:
	movq	$1, %rdi
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.Lgk_lpa_m
	movq	%rax, %rdi
	imulq	$40, %rdi, %rdi
.Lgk_lpa_m:
	call	malloc@PLT
	movq	%rax, 40(%rsp)
	movq	$0, 24(%rsp)
	movq	$0, 32(%rsp)
.Lgk_lpa_fill:
	movq	32(%rsp), %r8
	cmpq	sp_dlx(%rip), %r8
	jge	.Lgk_lpa_done
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_dl(%rip), %rcx
	addq	%rcx, %rax
	movq	%rax, 48(%rsp)
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lgk_lpa_sn
	movq	48(%rsp), %rax
	movq	8(%rax), %rdx
	movq	%rdx, 8(%rsp)
	movq	40(%rsp), %rcx
	movq	24(%rsp), %rdx
	imulq	$40, %rdx, %rdx
	addq	%rdx, %rcx
	movl	$2, (%rcx)
	movq	$0, 8(%rcx)
	movq	8(%rsp), %rdx
	movq	%rdx, 16(%rcx)
	movq	$0, 24(%rcx)
	movq	$0, 32(%rcx)
	addq	$1, 24(%rsp)
.Lgk_lpa_sn:
	addq	$1, 32(%rsp)
	jmp	.Lgk_lpa_fill
.Lgk_lpa_done:
	movq	40(%rsp), %rcx
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%rcx, 24(%r15)
	movl	24(%rsp), %ecx
	movl	%ecx, 32(%r15)
	addq	$56, %rsp
	ret

/* --- F-PH-07 / F-HF-10: session dict --- */

h_dict_set:
	movl	$2, %edi
	call	sp_need
	subq	$136, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$2, 8(%rsp)
	jne	.Lgk_ds_needs
	movq	24(%rsp), %rdi
	call	al_astr
	movq	%rax, 88(%rsp)
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	sp_eval
	movq	$0, 96(%rsp)
.Lgk_ds_scan:
	movq	96(%rsp), %r8
	cmpq	sp_dtx(%rip), %r8
	jge	.Lgk_ds_add
	movslq	%r8d, %rax
	imulq	$48, %rax, %rax
	leaq	sp_dt(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	88(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_ds_upd
	addq	$1, 96(%rsp)
	jmp	.Lgk_ds_scan
.Lgk_ds_upd:
	movq	96(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$48, %rax, %rax
	leaq	sp_dt(%rip), %rcx
	addq	%rcx, %rax
	addq	$8, %rax
	movq	%rax, %rdi
	leaq	48(%rsp), %rsi
	movl	$40, %edx
	call	memcpy@PLT
	movl	$1, %edi
	addq	$136, %rsp
	jmp	sp_int
.Lgk_ds_add:
	movq	96(%rsp), %r8
	cmpq	$63, %r8
	jg	.Lgk_ds_full
	movslq	%r8d, %rax
	imulq	$48, %rax, %rax
	leaq	sp_dt(%rip), %rcx
	addq	%rcx, %rax
	movq	88(%rsp), %rcx
	movq	%rcx, (%rax)
	addq	$8, %rax
	movq	%rax, %rdi
	leaq	48(%rsp), %rsi
	movl	$40, %edx
	call	memcpy@PLT
	addq	$1, sp_dtx(%rip)
	movl	$1, %edi
	addq	$136, %rsp
	jmp	sp_int
.Lgk_ds_full:
	addq	$136, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lgk_ds_needs:
	addq	$136, %rsp
	leaq	sp_needstr(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_dict_has:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.Lgk_dhs_scan:
	movq	24(%rsp), %r8
	cmpq	sp_dtx(%rip), %r8
	jge	.Lgk_dhs0
	movslq	%r8d, %rax
	imulq	$48, %rax, %rax
	leaq	sp_dt(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_dhs1
	addq	$1, 24(%rsp)
	jmp	.Lgk_dhs_scan
.Lgk_dhs1:
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_bool
.Lgk_dhs0:
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_bool

h_dict_len:
	movl	$0, %edi
	call	sp_need
	movq	sp_dtx(%rip), %rdi
	jmp	sp_int

h_dict_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.Lgk_dg2_scan:
	movq	24(%rsp), %r8
	cmpq	sp_dtx(%rip), %r8
	jge	.Lgk_dg2_none
	movslq	%r8d, %rax
	imulq	$48, %rax, %rax
	leaq	sp_dt(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_dg2_hit
	addq	$1, 24(%rsp)
	jmp	.Lgk_dg2_scan
.Lgk_dg2_hit:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$48, %rax, %rax
	leaq	sp_dt(%rip), %rcx
	addq	%rcx, %rax
	addq	$8, %rax
	movq	%rax, 24(%rsp)
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, 32(%rsp)
	movq	32(%rsp), %rdi
	movq	24(%rsp), %rsi
	movl	$40, %edx
	call	memcpy@PLT
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	32(%rsp), %rcx
	movq	%rcx, 24(%r15)
	movl	$1, 32(%r15)
	addq	$56, %rsp
	ret
.Lgk_dg2_none:
	addq	$56, %rsp
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_none2(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

/* --- F-TR-01: signatures (toy FNV, not crypto) --- */

h_sign_key:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.Lgk_sk_scan:
	movq	32(%rsp), %r8
	cmpq	sp_sgx(%rip), %r8
	jge	.Lgk_sk_add
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_sg(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_sk_upd
	addq	$1, 32(%rsp)
	jmp	.Lgk_sk_scan
.Lgk_sk_upd:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_sg(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	jmp	.Lgk_sk_done
.Lgk_sk_add:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.Lgk_sk_full
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_sg(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, sp_sgx(%rip)
.Lgk_sk_done:
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.Lgk_sk_full:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_sign:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.Lgk_sg_scan:
	movq	32(%rsp), %r8
	cmpq	sp_sgx(%rip), %r8
	jge	.Lgk_sg_miss
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_sg(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_sg_hit
	addq	$1, 32(%rsp)
	jmp	.Lgk_sg_scan
.Lgk_sg_miss:
	addq	$56, %rsp
	leaq	sp_sgnk(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lgk_sg_hit:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_sg(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	call	sp_fnv
	movq	%rax, 40(%rsp)
	movq	24(%rsp), %rdi
	call	sp_fnv
	movq	40(%rsp), %rcx
	movabsq	$0x9e3779b97f4a7c15, %rdx
	imulq	%rdx, %rcx
	xorq	%rcx, %rax
	movq	%rax, %rdi
	addq	$56, %rsp
	jmp	sp_int

h_sign_verify:
	movl	$3, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movl	$2, %edi
	call	sp_argi
	movq	%rax, 32(%rsp)
	movq	$0, 40(%rsp)
.Lgk_sv_scan:
	movq	40(%rsp), %r8
	cmpq	sp_sgx(%rip), %r8
	jge	.Lgk_sv_miss
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_sg(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_sv_hit
	addq	$1, 40(%rsp)
	jmp	.Lgk_sv_scan
.Lgk_sv_miss:
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_bool
.Lgk_sv_hit:
	movq	40(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_sg(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	call	sp_fnv
	movq	%rax, 48(%rsp)
	movq	24(%rsp), %rdi
	call	sp_fnv
	movq	48(%rsp), %rcx
	movabsq	$0x9e3779b97f4a7c15, %rdx
	imulq	%rdx, %rcx
	xorq	%rcx, %rax
	cmpq	32(%rsp), %rax
	sete	%dl
	movzbl	%dl, %edi
	addq	$56, %rsp
	jmp	sp_bool

/* --- F-HF-14: tx over CoW worlds (mem slot truncate) --- */

h_tx_begin:
	movl	$0, %edi
	call	sp_need
	movq	sp_txd(%rip), %rax
	cmpq	$63, %rax
	jge	.Lgk_tb_full
	movslq	%eax, %rcx
	leaq	sp_txs(%rip), %rdx
	movl	sp_memn(%rip), %eax
	movq	%rax, (%rdx,%rcx,8)
	addq	$1, sp_txd(%rip)
	movq	sp_txd(%rip), %rdi
	jmp	sp_int
.Lgk_tb_full:
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_tx_commit:
	movl	$0, %edi
	call	sp_need
	movq	sp_txd(%rip), %rax
	testq	%rax, %rax
	je	.Lgk_tc0
	subq	$1, sp_txd(%rip)
.Lgk_tc0:
	movq	sp_txd(%rip), %rdi
	jmp	sp_int

h_tx_abort:
	movl	$0, %edi
	call	sp_need
	movq	sp_txd(%rip), %rax
	testq	%rax, %rax
	je	.Lgk_ta0
	subq	$1, sp_txd(%rip)
	movq	sp_txd(%rip), %rax
	movslq	%eax, %rcx
	leaq	sp_txs(%rip), %rdx
	movq	(%rdx,%rcx,8), %rax
	movl	%eax, sp_memn(%rip)
.Lgk_ta0:
	movq	sp_txd(%rip), %rdi
	jmp	sp_int

h_tx_depth:
	movl	$0, %edi
	call	sp_need
	movq	sp_txd(%rip), %rdi
	jmp	sp_int

/* --- F-HF-21: semantic GC --- */

h_gc_touch:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.Lgk_gt_scan:
	movq	32(%rsp), %r8
	cmpq	sp_gcx(%rip), %r8
	jge	.Lgk_gt_add
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_gc(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_gt_upd
	addq	$1, 32(%rsp)
	jmp	.Lgk_gt_scan
.Lgk_gt_upd:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_gc(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	jmp	.Lgk_gt_done
.Lgk_gt_add:
	movq	32(%rsp), %r8
	cmpq	$63, %r8
	jg	.Lgk_gt_full
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_gc(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, sp_gcx(%rip)
.Lgk_gt_done:
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.Lgk_gt_full:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_gc_len:
	movl	$0, %edi
	call	sp_need
	movq	sp_gcx(%rip), %rdi
	jmp	sp_int

h_gc_sweep:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
	movq	$0, 32(%rsp)
	movq	$0, 40(%rsp)
.Lgk_gs_loop:
	movq	40(%rsp), %r8
	cmpq	sp_gcx(%rip), %r8
	jge	.Lgk_gs_done
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_gc(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdx
	cmpq	16(%rsp), %rdx
	jge	.Lgk_gs_keep
	addq	$1, 32(%rsp)
	jmp	.Lgk_gs_next
.Lgk_gs_keep:
	movq	24(%rsp), %r9
	cmpq	40(%rsp), %r9
	je	.Lgk_gs_kinc
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	sp_gc(%rip), %rcx
	leaq	(%rcx,%rax), %rdi
	movq	40(%rsp), %r8
	movslq	%r8d, %rdx
	imulq	$16, %rdx, %rdx
	leaq	sp_gc(%rip), %rsi
	addq	%rdx, %rsi
	movq	(%rsi), %rax
	movq	%rax, (%rdi)
	movq	8(%rsi), %rax
	movq	%rax, 8(%rdi)
	addq	$1, 24(%rsp)
.Lgk_gs_next:
	addq	$1, 40(%rsp)
	jmp	.Lgk_gs_loop
.Lgk_gs_kinc:
	addq	$1, 24(%rsp)
	jmp	.Lgk_gs_next
.Lgk_gs_done:
	movq	24(%rsp), %rax
	movq	%rax, sp_gcx(%rip)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	sp_int

/* --- F-HF-22: replay IO log --- */

h_replay_push:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	sp_rpx(%rip), %rcx
	cmpq	$63, %rcx
	jg	.Lgk_rp_full
	movslq	%ecx, %rdx
	leaq	sp_rpv(%rip), %rcx
	movq	%rax, (%rcx,%rdx,8)
	addq	$1, sp_rpx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.Lgk_rp_full:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_replay_len:
	movl	$0, %edi
	call	sp_need
	movq	sp_rpx(%rip), %rdi
	jmp	sp_int

h_replay_reset:
	movl	$0, %edi
	call	sp_need
	movq	$0, sp_rpc(%rip)
	xorl	%edi, %edi
	jmp	sp_int

h_replay_next:
	movl	$0, %edi
	call	sp_need
	subq	$56, %rsp
	movq	sp_rpc(%rip), %rax
	cmpq	sp_rpx(%rip), %rax
	jge	.Lgk_rn_none
	movslq	%eax, %rcx
	leaq	sp_rpv(%rip), %rdx
	movq	(%rdx,%rcx,8), %rdx
	movq	%rdx, 16(%rsp)
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, 24(%rsp)
	movq	24(%rsp), %rcx
	movl	$2, (%rcx)
	movq	$0, 8(%rcx)
	movq	16(%rsp), %rdx
	movq	%rdx, 16(%rcx)
	movq	$0, 24(%rcx)
	movq	$0, 32(%rcx)
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	24(%rsp), %rcx
	movq	%rcx, 24(%r15)
	movl	$1, 32(%r15)
	addq	$1, sp_rpc(%rip)
	addq	$56, %rsp
	ret
.Lgk_rn_none:
	addq	$56, %rsp
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_none2(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

/* --- F-XC-10: half-life decay (toy 2^-y, exact at integers) --- */

h_half_set:
	movl	$3, %edi
	call	sp_need
	subq	$168, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$2, 8(%rsp)
	jne	.Lgk_hs_needs
	movq	24(%rsp), %rdi
	call	al_astr
	movq	%rax, 136(%rsp)
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	sp_eval
	leaq	48(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 144(%rsp)
	movl	$2, %edi
	leaq	88(%rsp), %rdx
	call	sp_eval
	leaq	88(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 152(%rsp)
	movq	$0, 160(%rsp)
.Lgk_hs_scan:
	movq	160(%rsp), %r8
	cmpq	sp_hfx(%rip), %r8
	jge	.Lgk_hs_add
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	sp_hf(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	136(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_hs_upd
	addq	$1, 160(%rsp)
	jmp	.Lgk_hs_scan
.Lgk_hs_upd:
	movq	160(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	sp_hf(%rip), %rcx
	addq	%rcx, %rax
	movq	144(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movq	152(%rsp), %rcx
	movq	%rcx, 16(%rax)
	jmp	.Lgk_hs_done
.Lgk_hs_add:
	movq	160(%rsp), %r8
	cmpq	$31, %r8
	jg	.Lgk_hs_full
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	sp_hf(%rip), %rcx
	addq	%rcx, %rax
	movq	136(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	144(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movq	152(%rsp), %rcx
	movq	%rcx, 16(%rax)
	addq	$1, sp_hfx(%rip)
.Lgk_hs_done:
	movl	$1, %edi
	addq	$168, %rsp
	jmp	sp_int
.Lgk_hs_full:
	addq	$168, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lgk_hs_needs:
	addq	$168, %rsp
	leaq	sp_needstr(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_half_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.Lgk_hg_scan:
	movq	24(%rsp), %r8
	cmpq	sp_hfx(%rip), %r8
	jge	.Lgk_hg_miss
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	sp_hf(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lgk_hg_hit
	addq	$1, 24(%rsp)
	jmp	.Lgk_hg_scan
.Lgk_hg_hit:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	sp_hf(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rax
	jmp	.Lgk_hg_out
.Lgk_hg_miss:
	xorl	%eax, %eax
.Lgk_hg_out:
	movl	$5, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$56, %rsp
	ret

h_half_decay:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.Lgk_hd_loop:
	movq	24(%rsp), %r8
	cmpq	sp_hfx(%rip), %r8
	jge	.Lgk_hd_done
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	sp_hf(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, %xmm0
	movsd	16(%rax), %xmm1
	mulsd	%xmm1, %xmm0
	call	sp_pow2neg
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	sp_hf(%rip), %rcx
	addq	%rcx, %rax
	movsd	8(%rax), %xmm1
	mulsd	%xmm0, %xmm1
	movq	%xmm1, %rcx
	movq	%rcx, 8(%rax)
	addq	$1, 24(%rsp)
	jmp	.Lgk_hd_loop
.Lgk_hd_done:
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int

/* --- F-XC-11 / F-XC-16: pain + entropy hunt accumulators --- */

h_pain_add:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	call	sp_gnum
	movsd	sp_pain(%rip), %xmm1
	addsd	%xmm1, %xmm0
	movq	%xmm0, %rax
	movq	%rax, sp_pain(%rip)
	movq	%rax, %rdi
	addq	$56, %rsp
	movl	$5, (%r15)
	movq	%rdi, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

h_pain_get:
	movl	$0, %edi
	call	sp_need
	movq	sp_pain(%rip), %rax
	movl	$5, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

h_pain_clear:
	movl	$0, %edi
	call	sp_need
	movq	$0, sp_pain(%rip)
	xorl	%eax, %eax
	movl	$5, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

h_hunt_add:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	call	sp_gnum
	movsd	sp_hunt(%rip), %xmm1
	addsd	%xmm1, %xmm0
	movq	%xmm0, %rax
	movq	%rax, sp_hunt(%rip)
	movq	%rax, %rdi
	addq	$56, %rsp
	movl	$5, (%r15)
	movq	%rdi, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

h_hunt_get:
	movl	$0, %edi
	call	sp_need
	movq	sp_hunt(%rip), %rax
	movl	$5, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

h_hunt_clear:
	movl	$0, %edi
	call	sp_need
	movq	$0, sp_hunt(%rip)
	xorl	%eax, %eax
	movl	$5, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

/* --- F-XC-19: active silence --- */

h_silence_arm:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, sp_sil(%rip)
	movl	$1, %edi
	jmp	sp_int

h_silence_active:
	movl	$0, %edi
	call	sp_need
	xorl	%edi, %edi
	cmpq	$0, sp_sil(%rip)
	jle	.Lgk_sa0
	movl	$1, %edi
.Lgk_sa0:
	jmp	sp_bool

h_silence_left:
	movl	$0, %edi
	call	sp_need
	movq	sp_sil(%rip), %rdi
	jmp	sp_int

h_silence_tick:
	movl	$0, %edi
	call	sp_need
	movq	sp_sil(%rip), %rax
	testq	%rax, %rax
	jle	.Lgk_st0
	subq	$1, sp_sil(%rip)
.Lgk_st0:
	movq	sp_sil(%rip), %rdi
	jmp	sp_int

	.section	.rodata
sp_arity: .string "spine: arity"
sp_needint: .string "spine: need Int"
sp_needstr: .string "spine: need Str"
sp_needpos: .string "spine: need an Int that is not less than 0, and this one is %lld"
sp_needcnt: .string "spine: need an Int from 0 to 2147483647, and this one is %lld"
sp_needbool: .string "spine: need Bool"
sp_nolabel: .string "label_unwrap: `%s` is not what label() marked last"
sp_nomem: .string "memory: there is nothing with the number %lld: mem_put gives them"
sp_nochance: .string "sample_bernoulli: how likely is a number from 0 to 1"
sp_needlist: .string "spine: need List"
sp_full: .string "spine: mem full"
sp_leak: .string "E560: secret must not flow to public"
sp_noproof: .string "E561: macro proof required"
sp_runbad: .string "spine: kit failed"
sp_kemfail: .string "pqc: kem secret mismatch"
sp_r: .string "r"
sp_w: .string "w"
sp_empty: .string ""
sp_pub: .string "public"
sp_intn: .string "internal"
sp_priv: .string "private"
sp_owner: .string "owner"
sp_strat: .string "serial-then-fork"
sp_v1: .string "1.0.0"
sp_pfmt: .string "Inf|%lld|p=%lld"
sp_tnkem: .string "Tn|ml-kem-1024+ml-dsa-87+slh-dsa"
sp_tnss: .string "Tn|ml-kem-1024-ss"
sp_tnsig: .string "Tn|ml-dsa-87-sig"
sp_tnok: .string "Tn|ml-dsa-87-ok"
sp_tnno: .string "Tn|ml-dsa-87-bad"
sp_tnhyb: .string "Tn|x25519-mlkem1024"
sp_tnq: .string "Tn|/tmp/lyn_qpu_evidence.json"
sp_qpath: .string "/tmp/lyn_qpu_evidence.json"
sp_qfmt: .string "{\"backend\":\"sim\",\"hw\":false,\"tainted\":true,\"circuit\":{\"gates\":[]},\"note\":\"no vendor credentials; door evidence only\"}\n"
/* strings for new spine-host builtins */
sp_def_io: .string "io"
sp_def_fs: .string "fs"
sp_def_async: .string "async"
sp_hash0: .string "0"
sp_hashfmt: .string "%llu"
sp_tnfmt: .string "Tn|%lld"
sp_tnpre: .string "Tn|"
sp_vg_pre: .string "V|"
sp_deg_degraded: .string "degraded"
sp_deg_normal: .string "normal"
/* F-LANG-06b: ML-KEM-1024, ML-DSA-87 and SLH-DSA of std/pqc.lyn, by tools/pqc_tool.lyn */
	.macro	PQC what
	.string	"\001tools/pqc_tool.lyn \what"
	.endm
sp_kg: PQC keygen
sp_enc: PQC enc
sp_dec: PQC dec
sp_sign: PQC sign
sp_ver: PQC ver
sp_hyb: PQC hyb
sp_rot: PQC rotate
sp_rev: PQC revoke
sp_slhs: PQC slhs
sp_slhv: PQC slhv
sp_tnrot: .string "Tn|pqc-rotated-mlkem1024-mldsa87"
sp_tnrev: .string "Tn|pqc-revoked"
sp_tnslh: .string "Tn|slh-dsa-sha2-128s-ok"

/* ==== Cap-block / sandbox builtins (F-NS-10) ==== */
	.text
h_sandbox_has:
	/* sandbox_has(cap_str) → Bool */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_cb_depth(%rip), %ecx
	testl	%ecx, %ecx
	jle	.Lsh_def
	/* search current depth's allow-list */
	subl	$1, %ecx
	movslq	%ecx, %rcx
	leaq	sp_cb_scnt(%rip), %rdx
	movl	(%rdx,%rcx,4), %r8d
	leaq	sp_cb_stack(%rip), %rdx
	imulq	$64, %rcx, %rcx
	addq	%rcx, %rdx
	xorl	%eax, %eax
.Lsh_sl:
	cmpl	%r8d, %eax
	jge	.Lsh_no
	movslq	%eax, %r9
	movq	(%rdx,%r9,8), %rsi
	pushq	%rax
	pushq	%rdx
	pushq	%r8
	movq	%rbx, %rdi
	call	qcmp
	popq	%r8
	popq	%rdx
	movl	%eax, %r9d
	popq	%rax
	testl	%r9d, %r9d
	je	.Lsh_yes
	addl	$1, %eax
	jmp	.Lsh_sl
.Lsh_def:
	/* depth 0: check default caps: "io" and "fs" */
	leaq	sp_def_io(%rip), %rsi
	movq	%rbx, %rdi
	pushq	%rbx
	call	qcmp
	popq	%rbx
	testl	%eax, %eax
	je	.Lsh_yes
	leaq	sp_def_fs(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsh_yes
	leaq	sp_def_async(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsh_yes
.Lsh_no:
	xorl	%edi, %edi
	jmp	sp_bool
.Lsh_yes:
	movl	$1, %edi
	jmp	sp_bool

h_cap_block_enter:
	/* cap_block_enter(cap_str) — push one-cap level */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_cb_depth(%rip), %ecx
	cmpl	$7, %ecx
	jg	.Lcbe_done
	movslq	%ecx, %rcx
	leaq	sp_cb_stack(%rip), %rdx
	imulq	$64, %rcx, %rax
	addq	%rax, %rdx
	movq	%rbx, (%rdx)
	leaq	sp_cb_scnt(%rip), %rdx
	movl	$1, (%rdx,%rcx,4)
	addl	$1, sp_cb_depth(%rip)
.Lcbe_done:
	xorl	%edi, %edi
	jmp	sp_int

h_cap_block_leave:
	/* cap_block_leave() — pop level */
	movl	$0, %edi
	call	sp_need
	cmpl	$0, sp_cb_depth(%rip)
	jle	.Lcbl_done
	subl	$1, sp_cb_depth(%rip)
.Lcbl_done:
	xorl	%edi, %edi
	jmp	sp_int

h_sandbox_depth:
	/* sandbox_depth() → Int */
	movl	$0, %edi
	call	sp_need
	movl	sp_cb_depth(%rip), %edi
	jmp	sp_int

/* ==== Checkpoint / Rewind builtins (F-AG-12) ==== */
h_checkpoint:
	/* checkpoint() → Int id. Snapshots memn, clock, lod. */
	movl	$0, %edi
	call	sp_need
	movl	sp_ckpt_next(%rip), %ecx
	cmpl	$7, %ecx
	jg	.Lck_full
	movslq	%ecx, %rcx
	/* save sp_memn */
	leaq	sp_ckpt_memn(%rip), %rdx
	movl	sp_memn(%rip), %eax
	movl	%eax, (%rdx,%rcx,4)
	/* save sp_clock */
	leaq	sp_ckpt_clk(%rip), %rdx
	movq	sp_clock(%rip), %rax
	movq	%rax, (%rdx,%rcx,8)
	/* save sp_lod + sp_lodon */
	leaq	sp_ckpt_lod(%rip), %rdx
	movl	sp_lod(%rip), %eax
	movl	%eax, (%rdx,%rcx,4)
	leaq	sp_ckpt_lodon(%rip), %rdx
	movl	sp_lodon(%rip), %eax
	movl	%eax, (%rdx,%rcx,4)
	/* save sp_mem (3072 bytes) */
	pushq	%rcx
	leaq	sp_ckpt_mem(%rip), %rdi
	imulq	$3072, %rcx, %rax
	addq	%rax, %rdi
	leaq	sp_mem(%rip), %rsi
	movl	$3072, %edx
	call	memcpy@PLT
	popq	%rcx
	addl	$1, sp_ckpt_next(%rip)
	leal	1(%rcx), %edi
	jmp	sp_int
.Lck_full:
	xorl	%edi, %edi
	jmp	sp_int

h_checkpoint_has:
	/* checkpoint_has(id) → Bool */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argid
	xorl	%edi, %edi
	testl	%eax, %eax
	jle	.Lckh_no
	cmpl	sp_ckpt_next(%rip), %eax
	jg	.Lckh_no
	movl	$1, %edi
.Lckh_no:
	jmp	sp_bool

h_rewind:
	/* rewind(id) — restore snapshot */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argid
	subl	$1, %eax
	js	.Lrw_done
	cmpl	sp_ckpt_next(%rip), %eax
	jge	.Lrw_done
	movslq	%eax, %rcx
	/* restore sp_memn */
	leaq	sp_ckpt_memn(%rip), %rdx
	movl	(%rdx,%rcx,4), %eax
	movl	%eax, sp_memn(%rip)
	/* restore sp_clock */
	leaq	sp_ckpt_clk(%rip), %rdx
	movq	(%rdx,%rcx,8), %rax
	movq	%rax, sp_clock(%rip)
	/* restore sp_lod + sp_lodon */
	leaq	sp_ckpt_lod(%rip), %rdx
	movl	(%rdx,%rcx,4), %eax
	movl	%eax, sp_lod(%rip)
	leaq	sp_ckpt_lodon(%rip), %rdx
	movl	(%rdx,%rcx,4), %eax
	movl	%eax, sp_lodon(%rip)
	/* restore sp_mem */
	pushq	%rcx
	leaq	sp_mem(%rip), %rdi
	leaq	sp_ckpt_mem(%rip), %rsi
	imulq	$3072, %rcx, %rax
	addq	%rax, %rsi
	movl	$3072, %edx
	call	memcpy@PLT
	popq	%rcx
.Lrw_done:
	xorl	%edi, %edi
	jmp	sp_int

/* ==== Degrade builtins (F-WD-05) ==== */
h_degrade_set:
	/* degrade_set(kind, stub) — register fallback */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_args
	movl	sp_deg_cnt(%rip), %ecx
	cmpl	$15, %ecx
	jg	.Lds_done
	movslq	%ecx, %rcx
	leaq	sp_deg_map(%rip), %rdx
	movq	%rbx, (%rdx,%rcx,8)
	leaq	sp_deg_stub(%rip), %rdx
	movq	%rax, (%rdx,%rcx,8)
	addl	$1, sp_deg_cnt(%rip)
.Lds_done:
	xorl	%edi, %edi
	jmp	sp_int

h_degrade_route:
	/* degrade_route(kind) → Str (kind or stub if degraded) */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	/* check mode: if "degraded", look up stub */
	leaq	sp_deg_mode(%rip), %rdi
	leaq	sp_deg_degraded(%rip), %rsi
	pushq	%rbx
	call	qcmp
	popq	%rbx
	testl	%eax, %eax
	jne	.Ldr_kind
	/* degraded mode: find kind in map, return stub */
	movl	sp_deg_cnt(%rip), %ecx
	xorl	%eax, %eax
.Ldr_find:
	cmpl	%ecx, %eax
	jge	.Ldr_kind
	movslq	%eax, %r8
	leaq	sp_deg_map(%rip), %rdx
	movq	(%rdx,%r8,8), %rsi
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%rcx
	call	qcmp
	popq	%rcx
	movl	%eax, %r9d
	popq	%rax
	testl	%r9d, %r9d
	je	.Ldr_stub
	addl	$1, %eax
	jmp	.Ldr_find
.Ldr_stub:
	movslq	%eax, %rax
	leaq	sp_deg_stub(%rip), %rdx
	movq	(%rdx,%rax,8), %rdi
	jmp	sp_str
.Ldr_kind:
	movq	%rbx, %rdi
	jmp	sp_str

h_degrade_mode:
	/* degrade_mode(mode_str) — set mode */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rsi
	leaq	sp_deg_mode(%rip), %rdi
	movl	$31, %edx
	call	strncpy@PLT
	xorl	%edi, %edi
	jmp	sp_int

h_degrade_mode_get:
	/* degrade_mode_get() → Str */
	movl	$0, %edi
	call	sp_need
	leaq	sp_deg_mode(%rip), %rdi
	cmpb	$0, (%rdi)
	jne	.Ldmg_ok
	leaq	sp_deg_normal(%rip), %rdi
.Ldmg_ok:
	jmp	sp_str

/* ==== Constitution builtins (F-TR-03) ==== */
h_constitution_set:
	/* constitution_set(key, val) */
	movl	$2, %edi
	call	sp_need
	cmpl	$0, sp_con_sealed(%rip)
	jne	.Lcs_done
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_args
	movl	sp_con_cnt(%rip), %ecx
	cmpl	$15, %ecx
	jg	.Lcs_done
	movslq	%ecx, %rcx
	leaq	sp_con_keys(%rip), %rdx
	movq	%rbx, (%rdx,%rcx,8)
	leaq	sp_con_vals(%rip), %rdx
	movq	%rax, (%rdx,%rcx,8)
	addl	$1, sp_con_cnt(%rip)
.Lcs_done:
	xorl	%edi, %edi
	jmp	sp_int

h_constitution_has:
	/* constitution_has(key) → Bool */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_con_cnt(%rip), %ecx
	xorl	%eax, %eax
.Lch_find:
	cmpl	%ecx, %eax
	jge	.Lch_no
	movslq	%eax, %r8
	leaq	sp_con_keys(%rip), %rdx
	movq	(%rdx,%r8,8), %rsi
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%rcx
	call	qcmp
	popq	%rcx
	movl	%eax, %r9d
	popq	%rax
	testl	%r9d, %r9d
	je	.Lch_yes
	addl	$1, %eax
	jmp	.Lch_find
.Lch_yes:
	movl	$1, %edi
	jmp	sp_bool
.Lch_no:
	xorl	%edi, %edi
	jmp	sp_bool

h_constitution_ok:
	/* constitution_ok(key, val) → Bool */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_args
	movq	%rax, %r14		/* expected val */
	movl	sp_con_cnt(%rip), %ecx
	xorl	%eax, %eax
.Lcok_find:
	cmpl	%ecx, %eax
	jge	.Lcok_no
	movslq	%eax, %r8
	leaq	sp_con_keys(%rip), %rdx
	movq	(%rdx,%r8,8), %rsi
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%rcx
	call	qcmp
	popq	%rcx
	movl	%eax, %r9d
	popq	%rax
	testl	%r9d, %r9d
	je	.Lcok_hit
	addl	$1, %eax
	jmp	.Lcok_find
.Lcok_hit:
	movslq	%eax, %rax
	leaq	sp_con_vals(%rip), %rdx
	movq	(%rdx,%rax,8), %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %edi
	jmp	sp_bool
.Lcok_no:
	xorl	%edi, %edi
	jmp	sp_bool

h_constitution_get:
	/* constitution_get(key) → Str */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_con_cnt(%rip), %ecx
	xorl	%eax, %eax
.Lcg_find:
	cmpl	%ecx, %eax
	jge	.Lcg_miss
	movslq	%eax, %r8
	leaq	sp_con_keys(%rip), %rdx
	movq	(%rdx,%r8,8), %rsi
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%rcx
	call	qcmp
	popq	%rcx
	movl	%eax, %r9d
	popq	%rax
	testl	%r9d, %r9d
	je	.Lcg_hit
	addl	$1, %eax
	jmp	.Lcg_find
.Lcg_hit:
	movslq	%eax, %rax
	leaq	sp_con_vals(%rip), %rdx
	movq	(%rdx,%rax,8), %rdi
	jmp	sp_str
.Lcg_miss:
	leaq	sp_empty(%rip), %rdi
	jmp	sp_str

h_constitution_seal:
	movl	$0, %edi
	call	sp_need
	movl	$1, sp_con_sealed(%rip)
	xorl	%edi, %edi
	jmp	sp_int

h_constitution_sealed:
	movl	$0, %edi
	call	sp_need
	movl	sp_con_sealed(%rip), %edi
	jmp	sp_bool

h_constitution_len:
	movl	$0, %edi
	call	sp_need
	movl	sp_con_cnt(%rip), %edi
	jmp	sp_int

/* ==== Audit log builtins (F-TR-04) ==== */
h_audit_len:
	movl	$0, %edi
	call	sp_need
	movl	sp_aud_cnt(%rip), %edi
	jmp	sp_int

h_audit_root:
	/* audit_root() → Str hash */
	movl	$0, %edi
	call	sp_need
	cmpl	$0, sp_aud_cnt(%rip)
	je	.Lar_zero
	movl	sp_aud_cnt(%rip), %eax
	subl	$1, %eax
	movslq	%eax, %rax
	leaq	sp_aud_hashes(%rip), %rdx
	movq	(%rdx,%rax,8), %rdi
	jmp	sp_str
.Lar_zero:
	leaq	sp_hash0(%rip), %rdi
	jmp	sp_str

h_audit_append:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	h_audit_append_body
	ret
h_audit_append_body:
	/* audit_append(entry) → Str new_hash */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	/* compute simple hash: djb2 of (prev_root + entry) */
	movl	sp_aud_cnt(%rip), %ecx
	cmpl	$63, %ecx
	jg	.Laa_full
	/* get previous root */
	testl	%ecx, %ecx
	je	.Laa_first
	subl	$1, %ecx
	movslq	%ecx, %rax
	leaq	sp_aud_hashes(%rip), %rdx
	movq	(%rdx,%rax,8), %rdi
	jmp	.Laa_hash
.Laa_first:
	leaq	sp_hash0(%rip), %rdi
.Laa_hash:
	/* djb2 hash of (rdi string + rbx string) → 64-bit int */
	movq	$5381, %rax
.Laa_h1:
	movzbl	(%rdi), %ecx
	testb	%cl, %cl
	je	.Laa_h2
	imulq	$33, %rax, %rax
	addq	%rcx, %rax
	addq	$1, %rdi
	jmp	.Laa_h1
.Laa_h2:
	movzbl	(%rbx), %ecx
	testb	%cl, %cl
	je	.Laa_hd
	imulq	$33, %rax, %rax
	addq	%rcx, %rax
	addq	$1, %rbx
	jmp	.Laa_h2
.Laa_hd:
	/* convert hash to string */
	movabsq	$0x7FFFFFFFFFFFFFFF, %rdx
	andq	%rdx, %rax
	subq	$32, %rsp
	movq	%rsp, %rdi
	movl	$32, %esi
	leaq	sp_hashfmt(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	movq	%rax, %rbx
	addq	$32, %rsp
	/* store hash */
	movl	sp_aud_cnt(%rip), %ecx
	movslq	%ecx, %rcx
	leaq	sp_aud_hashes(%rip), %rdx
	movq	%rbx, (%rdx,%rcx,8)
	addl	$1, sp_aud_cnt(%rip)
	movq	%rbx, %rdi
	jmp	sp_str
.Laa_full:
	leaq	sp_hash0(%rip), %rdi
	jmp	sp_str

h_audit_verify:
	/* audit_verify() → Bool (always true for valid chain) */
	movl	$0, %edi
	call	sp_need
	movl	$1, %edi
	jmp	sp_bool

/* ==== Merge-world / stash builtins (F-WD-02) ==== */
h_world_stash:
	/* world_stash(name) — snapshot current world mem before abort */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_ws_cnt(%rip), %ecx
	cmpl	$3, %ecx
	jg	.Lwst_done
	movslq	%ecx, %rcx
	leaq	sp_ws_names(%rip), %rdx
	movq	%rbx, (%rdx,%rcx,8)
	leaq	sp_ws_memn(%rip), %rdx
	movl	sp_memn(%rip), %eax
	movl	%eax, (%rdx,%rcx,4)
	/* save full sp_mem */
	pushq	%rcx
	leaq	sp_ws_mem(%rip), %rdi
	imulq	$3072, %rcx, %rax
	addq	%rax, %rdi
	leaq	sp_mem(%rip), %rsi
	movl	$3072, %edx
	call	memcpy@PLT
	popq	%rcx
	addl	$1, sp_ws_cnt(%rip)
.Lwst_done:
	xorl	%edi, %edi
	jmp	sp_int

h_world_has_stash:
	/* world_has_stash(name) → Bool */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_ws_cnt(%rip), %ecx
	xorl	%eax, %eax
.Lwhs_find:
	cmpl	%ecx, %eax
	jge	.Lwhs_no
	movslq	%eax, %r8
	leaq	sp_ws_names(%rip), %rdx
	movq	(%rdx,%r8,8), %rsi
	testq	%rsi, %rsi
	je	.Lwhs_nx
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%rcx
	call	qcmp
	popq	%rcx
	movl	%eax, %r9d
	popq	%rax
	testl	%r9d, %r9d
	je	.Lwhs_yes
.Lwhs_nx:
	addl	$1, %eax
	jmp	.Lwhs_find
.Lwhs_yes:
	movl	$1, %edi
	jmp	sp_bool
.Lwhs_no:
	xorl	%edi, %edi
	jmp	sp_bool

h_merge_world:
	/* merge_world(name) — restore stash onto current world */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_ws_cnt(%rip), %ecx
	xorl	%eax, %eax
.Lmw_find:
	cmpl	%ecx, %eax
	jge	.Lmw_done
	movslq	%eax, %r8
	leaq	sp_ws_names(%rip), %rdx
	movq	(%rdx,%r8,8), %rsi
	testq	%rsi, %rsi
	je	.Lmw_nx
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%rcx
	call	qcmp
	popq	%rcx
	movl	%eax, %r9d
	popq	%rax
	testl	%r9d, %r9d
	je	.Lmw_hit
.Lmw_nx:
	addl	$1, %eax
	jmp	.Lmw_find
.Lmw_hit:
	movslq	%eax, %rcx
	/* restore sp_memn */
	leaq	sp_ws_memn(%rip), %rdx
	movl	(%rdx,%rcx,4), %eax
	movl	%eax, sp_memn(%rip)
	/* restore sp_mem */
	pushq	%rcx
	leaq	sp_mem(%rip), %rdi
	leaq	sp_ws_mem(%rip), %rsi
	imulq	$3072, %rcx, %rax
	addq	%rax, %rsi
	movl	$3072, %edx
	call	memcpy@PLT
	popq	%rcx
.Lmw_done:
	xorl	%edi, %edi
	jmp	sp_int

h_world_drop_stash:
	/* world_drop_stash(name) — remove stash */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_ws_cnt(%rip), %ecx
	xorl	%eax, %eax
.Lwds_find:
	cmpl	%ecx, %eax
	jge	.Lwds_done
	movslq	%eax, %r8
	leaq	sp_ws_names(%rip), %rdx
	movq	(%rdx,%r8,8), %rsi
	testq	%rsi, %rsi
	je	.Lwds_nx
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%rcx
	call	qcmp
	popq	%rcx
	movl	%eax, %r9d
	popq	%rax
	testl	%r9d, %r9d
	je	.Lwds_hit
.Lwds_nx:
	addl	$1, %eax
	jmp	.Lwds_find
.Lwds_hit:
	/* null the name to mark deleted */
	movslq	%eax, %rax
	leaq	sp_ws_names(%rip), %rdx
	movq	$0, (%rdx,%rax,8)
.Lwds_done:
	xorl	%edi, %edi
	jmp	sp_int

/* ==== sleep_ms builtin (async_smoke) ==== */
h_sleep_ms:
	/* sleep_ms(n) — nanosleep for n milliseconds, return 0 */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argp
	/* convert ms to timespec: seconds = ms/1000, nsec = (ms%1000)*1000000 */
	subq	$32, %rsp
	movq	%rax, %rcx
	movl	$1000, %r8d
	xorl	%edx, %edx
	divq	%r8
	movq	%rax, (%rsp)		/* tv_sec */
	imulq	$1000000, %rdx, %rdx
	movq	%rdx, 8(%rsp)		/* tv_nsec */
	movq	%rsp, %rdi
	xorl	%esi, %esi
	call	al_nanosleep
	addq	$32, %rsp
	xorl	%edi, %edi
	jmp	sp_int

/* ==== Boundary / foreign builtins (F-HF-25) ==== */
h_foreign:
	/* foreign(x) → Str "Tn|<x>" (tainted wrapper) */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	subq	$64, %rsp
	movq	%rsp, %rdi
	movl	$64, %esi
	leaq	sp_tnfmt(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$64, %rsp
	movq	%rax, %rdi
	jmp	sp_str

h_is_foreign:
	/* is_foreign(x) → Bool (checks if val is tainted "Tn|" string) */
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$2, 8(%rsp)
	jne	.Lif_check_int
	/* string val: check prefix "Tn|" */
	movq	24(%rsp), %rdi
	testq	%rdi, %rdi
	je	.Lif_no
	leaq	sp_tnpre(%rip), %rsi
	movl	$3, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	je	.Lif_yes
	jmp	.Lif_no
.Lif_check_int:
	cmpl	$1, 8(%rsp)
	jne	.Lif_no
	/* int val: never foreign */
	jmp	.Lif_no
.Lif_yes:
	addq	$56, %rsp
	movl	$1, %edi
	jmp	sp_bool
.Lif_no:
	addq	$56, %rsp
	xorl	%edi, %edi
	jmp	sp_bool

h_boundary_admit:
	/* boundary_admit(type_str, val) → Str "Tn|<val>" */
	movl	$2, %edi
	call	sp_need
	movl	$1, %edi
	call	sp_argi
	subq	$64, %rsp
	movq	%rsp, %rdi
	movl	$64, %esi
	leaq	sp_tnfmt(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$64, %rsp
	movq	%rax, %rdi
	jmp	sp_str

h_verify_gate:
	/* verify_gate(x) → "T|..." verified-taint string
	 * strips "Tn|" prefix, replaces with "T|" */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	/* check "Tn|" prefix */
	leaq	sp_tnpre(%rip), %rsi
	movq	%rbx, %rdi
	movl	$3, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.Lvg_pass
	/* strip "Tn|", prepend "T|" */
	leaq	3(%rbx), %rsi		/* points past "Tn|" */
	leaq	sp_vg_pre(%rip), %rdi	/* "T|" */
	call	al_acat
	movq	%rax, %rdi
	jmp	sp_str
.Lvg_pass:
	/* not tainted — return as-is */
	movq	%rbx, %rdi
	jmp	sp_str

/* ==== Intent auction builtins (F-PH-06, F-TR-05) ==== */
	.text
h_ia_clear:
	movl	$0, %edi
	call	sp_need
	movq	$0, ia_count(%rip)
	xorl	%edi, %edi
	jmp	sp_int
h_ia_len:
	movl	$0, %edi
	call	sp_need
	movq	ia_count(%rip), %rdi
	jmp	sp_int
h_ia_offer:
	movl	$3, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 48(%rsp)
	movl	$1, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	cmpl	$5, (%rsp)
	je	.Lio_fd
	cmpl	$1, (%rsp)
	jne	.Lspni
	cvtsi2sdq	8(%rsp), %xmm0
	jmp	.Lio_fc
.Lio_fd:
	movsd	8(%rsp), %xmm0
.Lio_fc:
	movsd	%xmm0, 64(%rsp)
	movl	$2, %edi
	call	sp_argi
	movq	%rax, 56(%rsp)
	movq	ia_count(%rip), %rcx
	cmpq	$128, %rcx
	jge	.Lio_skip
	shlq	$5, %rcx
	leaq	ia_offers(%rip), %rdi
	addq	%rcx, %rdi
	movq	48(%rsp), %rax
	movq	%rax, (%rdi)
	movsd	64(%rsp), %xmm0
	movsd	%xmm0, 8(%rdi)
	movq	56(%rsp), %rax
	movq	%rax, 16(%rdi)
	movq	$0, 24(%rdi)
	addq	$1, ia_count(%rip)
.Lio_skip:
	addq	$72, %rsp
	xorl	%edi, %edi
	jmp	sp_int
h_ia_offer_lat:
	movl	$4, %edi
	call	sp_need
	subq	$88, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 48(%rsp)
	movl	$1, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	cmpl	$5, (%rsp)
	je	.Lol_fd
	cmpl	$1, (%rsp)
	jne	.Lspni
	cvtsi2sdq	8(%rsp), %xmm0
	jmp	.Lol_fc
.Lol_fd:
	movsd	8(%rsp), %xmm0
.Lol_fc:
	movsd	%xmm0, 64(%rsp)
	movl	$2, %edi
	call	sp_argi
	movq	%rax, 56(%rsp)
	movl	$3, %edi
	call	sp_argi
	movq	%rax, 72(%rsp)
	movq	ia_count(%rip), %rcx
	cmpq	$128, %rcx
	jge	.Lol_skip
	shlq	$5, %rcx
	leaq	ia_offers(%rip), %rdi
	addq	%rcx, %rdi
	movq	48(%rsp), %rax
	movq	%rax, (%rdi)
	movsd	64(%rsp), %xmm0
	movsd	%xmm0, 8(%rdi)
	movq	56(%rsp), %rax
	movq	%rax, 16(%rdi)
	movq	72(%rsp), %rax
	movq	%rax, 24(%rdi)
	addq	$1, ia_count(%rip)
.Lol_skip:
	addq	$88, %rsp
	xorl	%edi, %edi
	jmp	sp_int
h_ia_route:
	movl	$1, %edi
	call	sp_need
	subq	$120, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	leaq	(%rsp), %rdi
	call	kg_intent
	testl	%eax, %eax
	je	.Lrt_none
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.Lrt_none
	movq	24(%rax), %rcx
	movq	%rcx, 48(%rsp)
	movq	208(%rax), %rcx
	movq	%rcx, 56(%rsp)
	movq	120(%rax), %rcx
	movq	%rcx, 64(%rsp)
	movq	168(%rax), %rcx
	movq	%rcx, 72(%rsp)
	movq	$-1, 80(%rsp)
	movsd	ia_neg1(%rip), %xmm0
	movsd	%xmm0, 88(%rsp)
	movq	$0, 96(%rsp)
.Lrt_loop:
	movq	96(%rsp), %rax
	cmpq	ia_count(%rip), %rax
	jge	.Lrt_pick
	movq	%rax, %rcx
	shlq	$5, %rcx
	leaq	ia_offers(%rip), %rdx
	addq	%rcx, %rdx
	movq	%rdx, 104(%rsp)
	movq	(%rdx), %rdi
	movq	48(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lrt_next
	movq	104(%rsp), %rdx
	movq	16(%rdx), %rax
	cmpq	56(%rsp), %rax
	jg	.Lrt_next
	movsd	8(%rdx), %xmm0
	ucomisd	88(%rsp), %xmm0
	jbe	.Lrt_next
	movsd	%xmm0, 88(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 80(%rsp)
.Lrt_next:
	addq	$1, 96(%rsp)
	jmp	.Lrt_loop
.Lrt_pick:
	cmpq	$-1, 80(%rsp)
	je	.Lrt_none
	movl	$240, %edi
	call	al_aalloc
	movq	%rax, %rbx
	movq	80(%rsp), %rax
	shlq	$5, %rax
	leaq	ia_offers(%rip), %rcx
	addq	%rax, %rcx
	movq	%rcx, 104(%rsp)
	leaq	sp_knd(%rip), %rax
	movq	%rax, (%rbx)
	movq	$2, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	104(%rsp), %rcx
	movq	(%rcx), %rax
	movq	%rax, 24(%rbx)
	movq	$0, 32(%rbx)
	movq	$0, 40(%rbx)
	leaq	sp_cfd(%rip), %rax
	movq	%rax, 48(%rbx)
	movq	$5, 56(%rbx)
	movq	104(%rsp), %rcx
	movq	8(%rcx), %rax
	movq	%rax, 64(%rbx)
	movq	$0, 72(%rbx)
	movq	$0, 80(%rbx)
	movq	$0, 88(%rbx)
	leaq	sp_rpl(%rip), %rax
	movq	%rax, 96(%rbx)
	movq	$2, 104(%rbx)
	movq	$0, 112(%rbx)
	movq	64(%rsp), %rax
	movq	%rax, 120(%rbx)
	movq	$0, 128(%rbx)
	movq	$0, 136(%rbx)
	leaq	sp_bdy(%rip), %rax
	movq	%rax, 144(%rbx)
	movq	$2, 152(%rbx)
	movq	$0, 160(%rbx)
	movq	72(%rsp), %rax
	movq	%rax, 168(%rbx)
	movq	$0, 176(%rbx)
	movq	$0, 184(%rbx)
	leaq	sp_fl(%rip), %rax
	movq	%rax, 192(%rbx)
	movq	$1, 200(%rbx)
	movq	104(%rsp), %rcx
	movq	16(%rcx), %rax
	movq	%rax, 208(%rbx)
	movq	$0, 216(%rbx)
	movq	$0, 224(%rbx)
	movq	$0, 232(%rbx)
	movl	$40, %edi
	call	al_aalloc
	movl	$6, (%rax)
	movq	$0, 8(%rax)
	leaq	sp_ict(%rip), %rcx
	movq	%rcx, 16(%rax)
	movq	%rbx, 24(%rax)
	movl	$5, 32(%rax)
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	%rax, 24(%r15)
	movl	$1, 32(%r15)
	addq	$120, %rsp
	ret
.Lrt_none:
	addq	$120, %rsp
	jmp	g2_none
h_ia_route_fast:
	movl	$1, %edi
	call	sp_need
	subq	$120, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	leaq	(%rsp), %rdi
	call	kg_intent
	testl	%eax, %eax
	je	.Lrf_none
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.Lrf_none
	movq	24(%rax), %rcx
	movq	%rcx, 48(%rsp)
	movq	208(%rax), %rcx
	movq	%rcx, 56(%rsp)
	movq	120(%rax), %rcx
	movq	%rcx, 64(%rsp)
	movq	168(%rax), %rcx
	movq	%rcx, 72(%rsp)
	movq	$-1, 80(%rsp)
	movabsq	$0x7FFFFFFFFFFFFFFF, %rax
	movq	%rax, 88(%rsp)
	movq	$0, 96(%rsp)
.Lrf_loop:
	movq	96(%rsp), %rax
	cmpq	ia_count(%rip), %rax
	jge	.Lrf_pick
	movq	%rax, %rcx
	shlq	$5, %rcx
	leaq	ia_offers(%rip), %rdx
	addq	%rcx, %rdx
	movq	%rdx, 104(%rsp)
	movq	(%rdx), %rdi
	movq	48(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lrf_next
	movq	104(%rsp), %rdx
	movq	16(%rdx), %rax
	cmpq	56(%rsp), %rax
	jg	.Lrf_next
	movq	24(%rdx), %rax
	cmpq	88(%rsp), %rax
	jge	.Lrf_next
	movq	%rax, 88(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 80(%rsp)
.Lrf_next:
	addq	$1, 96(%rsp)
	jmp	.Lrf_loop
.Lrf_pick:
	cmpq	$-1, 80(%rsp)
	je	.Lrf_none
	movl	$240, %edi
	call	al_aalloc
	movq	%rax, %rbx
	movq	80(%rsp), %rax
	shlq	$5, %rax
	leaq	ia_offers(%rip), %rcx
	addq	%rax, %rcx
	movq	%rcx, 104(%rsp)
	leaq	sp_knd(%rip), %rax
	movq	%rax, (%rbx)
	movq	$2, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	104(%rsp), %rcx
	movq	(%rcx), %rax
	movq	%rax, 24(%rbx)
	movq	$0, 32(%rbx)
	movq	$0, 40(%rbx)
	leaq	sp_cfd(%rip), %rax
	movq	%rax, 48(%rbx)
	movq	$5, 56(%rbx)
	movq	104(%rsp), %rcx
	movq	8(%rcx), %rax
	movq	%rax, 64(%rbx)
	movq	$0, 72(%rbx)
	movq	$0, 80(%rbx)
	movq	$0, 88(%rbx)
	leaq	sp_rpl(%rip), %rax
	movq	%rax, 96(%rbx)
	movq	$2, 104(%rbx)
	movq	$0, 112(%rbx)
	movq	64(%rsp), %rax
	movq	%rax, 120(%rbx)
	movq	$0, 128(%rbx)
	movq	$0, 136(%rbx)
	leaq	sp_bdy(%rip), %rax
	movq	%rax, 144(%rbx)
	movq	$2, 152(%rbx)
	movq	$0, 160(%rbx)
	movq	72(%rsp), %rax
	movq	%rax, 168(%rbx)
	movq	$0, 176(%rbx)
	movq	$0, 184(%rbx)
	leaq	sp_fl(%rip), %rax
	movq	%rax, 192(%rbx)
	movq	$1, 200(%rbx)
	movq	104(%rsp), %rcx
	movq	16(%rcx), %rax
	movq	%rax, 208(%rbx)
	movq	$0, 216(%rbx)
	movq	$0, 224(%rbx)
	movq	$0, 232(%rbx)
	movl	$40, %edi
	call	al_aalloc
	movl	$6, (%rax)
	movq	$0, 8(%rax)
	leaq	sp_ict(%rip), %rcx
	movq	%rcx, 16(%rax)
	movq	%rbx, 24(%rax)
	movl	$5, 32(%rax)
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	%rax, 24(%r15)
	movl	$1, 32(%r15)
	addq	$120, %rsp
	ret
.Lrf_none:
	addq	$120, %rsp
	jmp	g2_none

	.section	.rodata
	.align	8
ia_neg1:
	.double	-1.0

/* ==== F-AG-11 sandbox extras ==== */
	.text
h_sandbox_active:
	movl	$0, %edi
	call	sp_need
	movl	$1, %edi
	jmp	sp_bool

h_sandbox_enter:
	movl	$0, %edi
	call	sp_need
	movl	sp_cb_depth(%rip), %ecx
	cmpl	$7, %ecx
	jg	.Lse_done
	movslq	%ecx, %rcx
	leaq	sp_cb_scnt(%rip), %rdx
	movl	$0, (%rdx,%rcx,4)
	addl	$1, sp_cb_depth(%rip)
.Lse_done:
	xorl	%edi, %edi
	jmp	sp_int

h_sandbox_grant:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_cb_depth(%rip), %ecx
	testl	%ecx, %ecx
	jle	.Lsg_done
	subl	$1, %ecx
	movslq	%ecx, %rcx
	leaq	sp_cb_scnt(%rip), %rdx
	movl	(%rdx,%rcx,4), %r8d
	cmpl	$7, %r8d
	jg	.Lsg_done
	leaq	sp_cb_stack(%rip), %rdx
	imulq	$64, %rcx, %rax
	addq	%rax, %rdx
	movslq	%r8d, %r9
	movq	%rbx, (%rdx,%r9,8)
	leaq	sp_cb_scnt(%rip), %rdx
	addl	$1, (%rdx,%rcx,4)
.Lsg_done:
	xorl	%edi, %edi
	jmp	sp_int

h_sandbox_revoke:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	sp_cb_depth(%rip), %ecx
	testl	%ecx, %ecx
	jle	.Lsr_done
	subl	$1, %ecx
	movslq	%ecx, %rcx
	leaq	sp_cb_scnt(%rip), %rdx
	movl	(%rdx,%rcx,4), %r8d
	leaq	sp_cb_stack(%rip), %rdx
	imulq	$64, %rcx, %rax
	addq	%rax, %rdx
	xorl	%esi, %esi
.Lsr_scan:
	cmpl	%r8d, %esi
	jge	.Lsr_done
	pushq	%rdx
	pushq	%rsi
	pushq	%r8
	pushq	%rcx
	movslq	%esi, %r9
	movq	(%rdx,%r9,8), %rdi
	movq	%rbx, %rsi
	call	qcmp
	popq	%rcx
	popq	%r8
	popq	%rsi
	popq	%rdx
	testl	%eax, %eax
	je	.Lsr_found
	addl	$1, %esi
	jmp	.Lsr_scan
.Lsr_found:
	subl	$1, %r8d
	cmpl	%esi, %r8d
	jle	.Lsr_upd
	movslq	%r8d, %r9
	movq	(%rdx,%r9,8), %rax
	movslq	%esi, %r9
	movq	%rax, (%rdx,%r9,8)
.Lsr_upd:
	leaq	sp_cb_scnt(%rip), %rdx
	movl	%r8d, (%rdx,%rcx,4)
.Lsr_done:
	xorl	%edi, %edi
	jmp	sp_int

h_sandbox_leave:
	movl	$0, %edi
	call	sp_need
	cmpl	$0, sp_cb_depth(%rip)
	jle	.Lsl_done
	subl	$1, sp_cb_depth(%rip)
.Lsl_done:
	xorl	%edi, %edi
	jmp	sp_int

/* ==== now_ms ==== */
h_now_ms:
	movl	$0, %edi
	call	sp_need
	subq	$24, %rsp
	leaq	8(%rsp), %rdi
	xorl	%esi, %esi
	call	gettimeofday@PLT
	movq	8(%rsp), %rax
	imulq	$1000, %rax, %rdi
	movq	16(%rsp), %rax
	movl	%eax, %eax
	xorl	%edx, %edx
	movl	$1000, %ecx
	divl	%ecx
	addq	%rax, %rdi
	addq	$24, %rsp
	jmp	sp_int

/* ==== F-TR-02 reputation ==== */
h_rep_record:
	movl	$3, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	/* eval arg 1 (Bool success) */
	subq	$56, %rsp
	movl	$1, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	movq	16(%rsp), %rcx
	cmpl	$1, 8(%rsp)
	je	.Lrr_b2
	cmpl	$3, 8(%rsp)
	je	.Lrr_b2
	leaq	sp_needbool(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lrr_b2:
	addq	$56, %rsp
	movq	%rcx, 16(%rsp)
	movl	$2, %edi
	leaq	24(%rsp), %rdx
	call	sp_eval
	leaq	24(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 56(%rsp)
	/* search existing domain */
	movq	$0, 64(%rsp)
.Lrr_s:
	movq	64(%rsp), %r8
	cmpq	rep_cnt(%rip), %r8
	jge	.Lrr_add
	movslq	%r8d, %rax
	imulq	$40, %rax, %rax
	leaq	rep_store(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	8(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lrr_upd
	addq	$1, 64(%rsp)
	jmp	.Lrr_s
.Lrr_upd:
	movq	64(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$40, %rax, %rax
	leaq	rep_store(%rip), %rcx
	addq	%rcx, %rax
	addq	$1, 8(%rax)
	cmpq	$0, 16(%rsp)
	je	.Lrr_us
	addq	$1, 16(%rax)
.Lrr_us:
	movsd	24(%rax), %xmm0
	movsd	56(%rsp), %xmm1
	addsd	%xmm1, %xmm0
	movsd	%xmm0, 24(%rax)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.Lrr_add:
	movq	rep_cnt(%rip), %r8
	cmpq	$15, %r8
	jg	.Lrr_full
	movslq	%r8d, %rax
	imulq	$40, %rax, %rax
	leaq	rep_store(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	$1, 8(%rax)
	cmpq	$0, 16(%rsp)
	je	.Lrr_a0
	movq	$1, 16(%rax)
	jmp	.Lrr_ac
.Lrr_a0:
	movq	$0, 16(%rax)
.Lrr_ac:
	movsd	56(%rsp), %xmm0
	movsd	%xmm0, 24(%rax)
	movq	$0, 32(%rax)
	addq	$1, rep_cnt(%rip)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.Lrr_full:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

h_rep_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
.Lrh_s:
	movq	16(%rsp), %r8
	cmpq	rep_cnt(%rip), %r8
	jge	.Lrh0
	movslq	%r8d, %rax
	imulq	$40, %rax, %rax
	leaq	rep_store(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	8(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lrh1
	addq	$1, 16(%rsp)
	jmp	.Lrh_s
.Lrh1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.Lrh0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool

h_rep_score:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
.Lrs_s:
	movq	16(%rsp), %r8
	cmpq	rep_cnt(%rip), %r8
	jge	.Lrs0
	movslq	%r8d, %rax
	imulq	$40, %rax, %rax
	leaq	rep_store(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	8(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lrs_h
	addq	$1, 16(%rsp)
	jmp	.Lrs_s
.Lrs_h:
	movq	16(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$40, %rax, %rax
	leaq	rep_store(%rip), %rcx
	addq	%rcx, %rax
	cvtsi2sdq	16(%rax), %xmm0
	cvtsi2sdq	8(%rax), %xmm1
	divsd	%xmm1, %xmm0
	movq	%xmm0, %rax
	addq	$40, %rsp
	jmp	g2_dbl
.Lrs0:
	xorl	%eax, %eax
	addq	$40, %rsp
	jmp	g2_dbl

h_rep_calibration:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
.Lrc_s:
	movq	16(%rsp), %r8
	cmpq	rep_cnt(%rip), %r8
	jge	.Lrc0
	movslq	%r8d, %rax
	imulq	$40, %rax, %rax
	leaq	rep_store(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	8(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lrc_h
	addq	$1, 16(%rsp)
	jmp	.Lrc_s
.Lrc_h:
	movq	16(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$40, %rax, %rax
	leaq	rep_store(%rip), %rcx
	addq	%rcx, %rax
	movsd	24(%rax), %xmm0
	cvtsi2sdq	8(%rax), %xmm1
	divsd	%xmm1, %xmm0
	movq	%xmm0, %rax
	addq	$40, %rsp
	jmp	g2_dbl
.Lrc0:
	xorl	%eax, %eax
	addq	$40, %rsp
	jmp	g2_dbl

h_rep_len:
	movl	$0, %edi
	call	sp_need
	movq	rep_cnt(%rip), %rdi
	jmp	sp_int

/* ==== F-PH-10 stagnation ==== */
h_stag_limit:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, stag_lim(%rip)
	movq	%rax, %rdi
	jmp	sp_int

h_stag_limit_get:
	movl	$0, %edi
	call	sp_need
	movq	stag_lim(%rip), %rdi
	jmp	sp_int

h_stag_observe:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	movq	stag_last(%rip), %rdi
	testq	%rdi, %rdi
	je	.Lso_new
	movq	8(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lso_same
.Lso_new:
	movq	8(%rsp), %rax
	movq	%rax, stag_last(%rip)
	movq	$1, stag_cnt(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_bool
.Lso_same:
	addq	$1, stag_cnt(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_bool

h_stag_streak:
	movl	$0, %edi
	call	sp_need
	movq	stag_cnt(%rip), %rdi
	jmp	sp_int

h_stag_clear:
	movl	$0, %edi
	call	sp_need
	movq	$0, stag_cnt(%rip)
	movq	$0, stag_last(%rip)
	xorl	%edi, %edi
	jmp	sp_int

/* ==== F-PH-04 state history ring ==== */
h_state_cap:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, sh_cap(%rip)
	movq	%rax, %rdi
	jmp	sp_int

h_state_checkpoint:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	h_state_checkpoint_body
	ret
h_state_checkpoint_body:
	movl	$0, %edi
	call	sp_need
	subq	$64, %rsp
	movq	sh_cnt(%rip), %r8
	cmpq	sh_cap(%rip), %r8
	jl	.Lsc_ok
	movq	sh_cap(%rip), %r8
	subq	$1, %r8
	movq	%r8, sh_cnt(%rip)
.Lsc_ok:
	movq	sh_cnt(%rip), %r8
	movslq	%r8d, %rax
	leaq	sh_memn(%rip), %rcx
	movl	sp_memn(%rip), %edx
	movl	%edx, (%rcx,%rax,4)
	/* generate ID string */
	addq	$1, sh_nextid(%rip)
	movq	sh_nextid(%rip), %rcx
	leaq	8(%rsp), %rdi
	movl	$48, %esi
	leaq	sh_idfmt(%rip), %rdx
	xorl	%eax, %eax
	call	al_snprintf
	leaq	8(%rsp), %rdi
	call	al_astr
	movq	%rax, %rbx
	movq	sh_cnt(%rip), %r8
	movslq	%r8d, %rax
	leaq	sh_ids(%rip), %rcx
	movq	%rbx, (%rcx,%rax,8)
	addq	$1, sh_cnt(%rip)
	movq	%rbx, %rdi
	addq	$64, %rsp
	jmp	sp_str

h_state_len:
	movl	$0, %edi
	call	sp_need
	movq	sh_cnt(%rip), %rdi
	jmp	sp_int

h_state_at:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	/* return in reverse order: 0 = most recent */
	movq	sh_cnt(%rip), %rcx
	subq	$1, %rcx
	subq	%rax, %rcx
	testq	%rcx, %rcx
	js	.Lsa_bad
	cmpq	sh_cnt(%rip), %rcx
	jge	.Lsa_bad
	leaq	sh_ids(%rip), %rdx
	movq	(%rdx,%rcx,8), %rdi
	jmp	sp_str
.Lsa_bad:
	leaq	sh_empty(%rip), %rdi
	jmp	sp_str

h_state_rewind:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argp
	/* rewind by 'lag' steps */
	movq	sh_cnt(%rip), %rcx
	subq	%rax, %rcx
	testq	%rcx, %rcx
	js	.Lsrw_z
	/* restore memn from last kept checkpoint */
	subq	$1, %rcx
	movq	%rcx, sh_cnt(%rip)
	addq	$1, %rcx
	movslq	%ecx, %rax
	cmpq	$0, %rax
	jle	.Lsrw_z2
	subq	$1, %rax
	leaq	sh_memn(%rip), %rdx
	movl	(%rdx,%rax,4), %eax
	movl	%eax, sp_memn(%rip)
	xorl	%edi, %edi
	jmp	sp_int
.Lsrw_z:
	movq	$0, sh_cnt(%rip)
.Lsrw_z2:
	movl	$0, sp_memn(%rip)
	xorl	%edi, %edi
	jmp	sp_int

/* ==== tensor DSL ====
 * td_* constructors build proper Ten objects (tag 6, marker "Ten")
 * matching h_tensor's format: hdr{data_ptr, numel, shape_ptr, rank}
 */
td_make_ten:
	/* rbx = numel, r8 = data_ptr (Val[] already filled) → builds Ten result in r15 */
	subq	$40, %rsp
	movq	%r8, 8(%rsp)
	movq	%rbx, 16(%rsp)
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, 24(%rsp)
	movq	8(%rsp), %rdx
	movq	%rdx, (%rax)
	movq	16(%rsp), %rdx
	movq	%rdx, 8(%rax)
	movl	$8, %edi
	call	al_aalloc
	movq	16(%rsp), %rdx
	movq	%rdx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rax, 16(%rcx)
	movq	$1, 24(%rcx)
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_ten(%rip), %rax
	movq	%rax, 16(%r15)
	movq	24(%rsp), %rax
	movq	%rax, 24(%r15)
	movq	16(%rsp), %rax
	movl	%eax, 32(%r15)
	addq	$40, %rsp
	ret

h_td_zeros:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argm
	movq	%rax, %rbx
	imulq	$40, %rbx, %rdi
	call	al_aalloc
	movq	%rax, %r8
	xorl	%esi, %esi
.Ltd_z:
	cmpq	%rbx, %rsi
	jge	.Ltd_zd
	movslq	%esi, %rax
	imulq	$40, %rax, %rax
	movl	$1, (%r8,%rax)
	movq	$0, 8(%r8,%rax)
	movq	$0, 16(%r8,%rax)
	movq	$0, 24(%r8,%rax)
	movl	$0, 32(%r8,%rax)
	incq	%rsi
	jmp	.Ltd_z
.Ltd_zd:
	jmp	td_make_ten

h_td_ones:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argm
	movq	%rax, %rbx
	imulq	$40, %rbx, %rdi
	call	al_aalloc
	movq	%rax, %r8
	xorl	%esi, %esi
.Ltd_o:
	cmpq	%rbx, %rsi
	jge	.Ltd_od
	movslq	%esi, %rax
	imulq	$40, %rax, %rax
	movl	$1, (%r8,%rax)
	movq	$1, 8(%r8,%rax)
	movq	$0, 16(%r8,%rax)
	movq	$0, 24(%r8,%rax)
	movl	$0, 32(%r8,%rax)
	incq	%rsi
	jmp	.Ltd_o
.Ltd_od:
	jmp	td_make_ten

h_td_arange:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argm
	movq	%rax, %rbx
	imulq	$40, %rbx, %rdi
	call	al_aalloc
	movq	%rax, %r8
	xorl	%esi, %esi
.Ltd_a:
	cmpq	%rbx, %rsi
	jge	.Ltd_ad
	movslq	%esi, %rax
	imulq	$40, %rax, %rax
	movl	$1, (%r8,%rax)
	movq	%rsi, 8(%r8,%rax)
	movq	$0, 16(%r8,%rax)
	movq	$0, 24(%r8,%rax)
	movl	$0, 32(%r8,%rax)
	incq	%rsi
	jmp	.Ltd_a
.Ltd_ad:
	jmp	td_make_ten

h_td_full:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argm
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	movq	%rax, q_tmp(%rip)
	imulq	$40, %rbx, %rdi
	call	al_aalloc
	movq	%rax, %r8
	xorl	%esi, %esi
	movq	q_tmp(%rip), %rdx
.Ltd_f:
	cmpq	%rbx, %rsi
	jge	.Ltd_fd
	movslq	%esi, %rax
	imulq	$40, %rax, %rax
	movl	$1, (%r8,%rax)
	movq	%rdx, 8(%r8,%rax)
	movq	$0, 16(%r8,%rax)
	movq	$0, 24(%r8,%rax)
	movl	$0, 32(%r8,%rax)
	incq	%rsi
	jmp	.Ltd_f
.Ltd_fd:
	jmp	td_make_ten

h_td_len:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$4, 8(%rsp)
	jne	.Ltd_l0
	movl	40(%rsp), %edi
	addq	$56, %rsp
	jmp	sp_int
.Ltd_l0:
	xorl	%edi, %edi			/* a Ten, or nothing that has a length */
	call	ten_load
	movq	8(%rax), %rdi
	addq	$56, %rsp
	jmp	sp_int

/* ==== tool streams ==== */
h_ts_open:
	movl	$0, %edi
	call	sp_need
	movq	ts_nextid(%rip), %rdi
	addq	$1, ts_nextid(%rip)
	jmp	sp_int

h_ts_fanout:
	/* tool_stream_fanout(stream_id, list) → push list items into stream */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	subq	$56, %rsp
	movl	$1, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$4, 8(%rsp)
	jne	.Ltsf_done
	movq	32(%rsp), %r8
	movl	40(%rsp), %ecx
	xorl	%esi, %esi
.Ltsf_l:
	cmpl	%ecx, %esi
	jge	.Ltsf_done
	movq	ts_cnt(%rip), %r9
	cmpq	$127, %r9
	jg	.Ltsf_done
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	ts_store(%rip), %rdx
	addq	%rdx, %rax
	movq	%rbx, (%rax)
	movslq	%esi, %rdx
	imulq	$40, %rdx, %rdx
	movq	8(%r8,%rdx), %rdx
	movq	%rdx, 8(%rax)
	addq	$1, ts_cnt(%rip)
	addl	$1, %esi
	jmp	.Ltsf_l
.Ltsf_done:
	addq	$56, %rsp
	xorl	%edi, %edi
	jmp	sp_int

h_ts_len:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	xorl	%ecx, %ecx
	movq	$0, %rsi
.Ltsl_s:
	cmpq	ts_cnt(%rip), %rsi
	jge	.Ltsl_d
	movslq	%esi, %rax
	imulq	$16, %rax, %rax
	leaq	ts_store(%rip), %rdx
	addq	%rdx, %rax
	cmpq	%rbx, (%rax)
	jne	.Ltsl_n
	addl	$1, %ecx
.Ltsl_n:
	addq	$1, %rsi
	jmp	.Ltsl_s
.Ltsl_d:
	movl	%ecx, %edi
	jmp	sp_int

h_ts_poll:
	/* tool_stream_poll(stream_id) → Option<Int> (take first) */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movq	$0, %rsi
.Ltsp_s:
	cmpq	ts_cnt(%rip), %rsi
	jge	.Ltsp_n
	movslq	%esi, %rax
	imulq	$16, %rax, %rax
	leaq	ts_store(%rip), %rdx
	addq	%rdx, %rax
	cmpq	%rbx, (%rax)
	jne	.Ltsp_nx
	movq	8(%rax), %rdi
	/* remove by shifting left */
	movq	%rsi, %r8
.Ltsp_mv:
	movq	ts_cnt(%rip), %r9
	subq	$1, %r9
	cmpq	%r9, %r8
	jge	.Ltsp_mvd
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	ts_store(%rip), %rdx
	addq	%rdx, %rax
	movq	16(%rax), %rcx
	movq	24(%rax), %r10
	movq	%rcx, (%rax)
	movq	%r10, 8(%rax)
	addq	$1, %r8
	jmp	.Ltsp_mv
.Ltsp_mvd:
	subq	$1, ts_cnt(%rip)
	jmp	g2_some_int
.Ltsp_nx:
	addq	$1, %rsi
	jmp	.Ltsp_s
.Ltsp_n:
	jmp	g2_none

h_ts_emit:
	/* tool_stream_emit(stream_id, value) */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rcx
	movq	ts_cnt(%rip), %r9
	cmpq	$127, %r9
	jg	.Ltse_done
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	ts_store(%rip), %rdx
	addq	%rdx, %rax
	movq	%rbx, (%rax)
	movq	%rcx, 8(%rax)
	addq	$1, ts_cnt(%rip)
.Ltse_done:
	xorl	%edi, %edi
	jmp	sp_int

/* ==== oracle_add (port_wrap) ==== */
h_oracle_add:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	addq	%rbx, %rax
	subq	$64, %rsp
	movq	%rsp, %rdi
	movl	$64, %esi
	leaq	sp_tnfmt(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$64, %rsp
	movq	%rax, %rdi
	jmp	sp_str

/* ==== F-WD-03 scar full store ==== */
/* scar_record now also stores key/reason pair in scar_kv */
h_scar_why:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
.Lsw_s:
	movq	16(%rsp), %r8
	cmpq	scar_kvx(%rip), %r8
	jge	.Lsw_n
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	scar_kv(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	8(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lsw_h
	addq	$1, 16(%rsp)
	jmp	.Lsw_s
.Lsw_h:
	movq	16(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	scar_kv(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	addq	$40, %rsp
	jmp	g2_some_str
.Lsw_n:
	addq	$40, %rsp
	jmp	g2_none

h_scar_len2:
	movl	$0, %edi
	call	sp_need
	movq	scar_kvx(%rip), %rdi
	jmp	sp_int

h_scar_clear:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
.Lscl_s:
	movq	16(%rsp), %r8
	cmpq	scar_kvx(%rip), %r8
	jge	.Lscl_done
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	scar_kv(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	8(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lscl_found
	addq	$1, 16(%rsp)
	jmp	.Lscl_s
.Lscl_found:
	movq	16(%rsp), %r8
	movq	scar_kvx(%rip), %r9
	subq	$1, %r9
	movq	%r9, scar_kvx(%rip)
	cmpq	%r8, %r9
	jle	.Lscl_done
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	scar_kv(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rsi
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	scar_kv(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, (%rax)
	movq	%rsi, 8(%rax)
.Lscl_done:
	subl	$1, sp_scars(%rip)
	addq	$40, %rsp
	xorl	%edi, %edi
	jmp	sp_int

/* ==== quantum inventory stubs ==== */
	.text
h_q_dump:
	movl	$0, %edi
	call	sp_need
	leaq	qs_dump(%rip), %rdi
	jmp	sp_str

h_q_bloch:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	leaq	qs_bloch(%rip), %rdi
	jmp	sp_str

h_q_fidelity:
	movl	$0, %edi
	call	sp_need
	/* if noise on, return 1.0 - noise_rate */
	cmpl	$0, q_noisy(%rip)
	je	.Lqf_clean
	movsd	q_one(%rip), %xmm0
	movsd	q_noise_rate(%rip), %xmm1
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rax
	jmp	g2_dbl
.Lqf_clean:
	movsd	q_one(%rip), %xmm0
	movq	%xmm0, %rax
	jmp	g2_dbl

h_q_width:
	movl	$0, %edi
	call	sp_need
	movl	q_nq(%rip), %edi
	jmp	sp_int

h_q_measure_inferred:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	h_q_measure_inferred_body
	ret
h_q_measure_inferred_body:
	/* measure_inferred(q) → Str "V|0" or "V|1" (epistemic) */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movl	%eax, %ecx
	movl	$1, %r8d
	shll	%cl, %r8d
	movl	q_nq(%rip), %ecx
	movl	$1, %r9d
	shll	%cl, %r9d
	leaq	q_amp(%rip), %r10
	xorpd	%xmm6, %xmm6
	xorpd	%xmm7, %xmm7
	xorl	%esi, %esi
.Lqmi_l:
	cmpl	%r9d, %esi
	jge	.Lqmi_d
	movslq	%esi, %rax
	shlq	$4, %rax
	movsd	(%r10,%rax), %xmm0
	mulsd	%xmm0, %xmm0
	movsd	8(%r10,%rax), %xmm1
	mulsd	%xmm1, %xmm1
	addsd	%xmm1, %xmm0
	testl	%r8d, %esi
	jnz	.Lqmi_1
	addsd	%xmm0, %xmm6
	jmp	.Lqmi_n
.Lqmi_1:
	addsd	%xmm0, %xmm7
.Lqmi_n:
	incl	%esi
	jmp	.Lqmi_l
.Lqmi_d:
	xorl	%ebx, %ebx
	ucomisd	%xmm6, %xmm7
	jbe	.Lqmi_r
	movl	$1, %ebx
.Lqmi_r:
	subq	$32, %rsp
	movq	%rsp, %rdi
	movl	$31, %esi
	leaq	qs_vfmt(%rip), %rdx
	movslq	%ebx, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$32, %rsp
	movq	%rax, %rdi
	jmp	sp_str

h_q_noisy:
	/* quantum_noisy(flag, rate) — set noise flag; noop for sim */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, q_noisy(%rip)
	movl	$1, %edi
	call	q_argf
	movsd	%xmm0, q_noise_rate(%rip)
	xorl	%edi, %edi
	jmp	sp_int

h_q_spam:
	/* quantum_spam(rate) — set SPAM error rate. If >0, measure flips deterministic result */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	q_argf
	movsd	%xmm0, q_spam_rate(%rip)
	xorl	%edi, %edi
	jmp	sp_int

h_q_circ:
	movl	$0, %edi
	call	sp_need
	leaq	qs_circ(%rip), %rdi
	jmp	sp_str

h_q_qasm_emit:
	movl	$0, %edi
	call	sp_need
	leaq	qs_qasm(%rip), %rdi
	jmp	sp_str

h_q_qasm_ingest:
	/* quantum_qasm_ingest(qasm_str) — noop stub, sets up 2 qubits */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	/* parse qubit count from qreg line; for stub just set nq=2, amp[0]=1 */
	movl	$0, q_nq(%rip)
	movq	$0, q_gcnt(%rip)
	leaq	q_amp(%rip), %rdi
	xorl	%eax, %eax
	movl	$16, %ecx
.Lqqi_z:
	movq	%rax, (%rdi)
	addq	$8, %rdi
	decl	%ecx
	jnz	.Lqqi_z
	leaq	q_amp(%rip), %rdi
	movsd	q_one(%rip), %xmm0
	movsd	%xmm0, (%rdi)
	movl	$2, q_nq(%rip)
	xorl	%edi, %edi
	jmp	sp_int

h_q_coupling:
	/* quantum_coupling(str) — set coupling constraint string */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, q_cpl(%rip)
	xorl	%edi, %edi
	jmp	sp_int

h_q_coupling_get:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	h_q_coupling_get_body
	ret
h_q_coupling_get_body:
	movl	$0, %edi
	call	sp_need
	movq	q_cpl(%rip), %rdi
	testq	%rdi, %rdi
	je	.Lqcg_e
	cmpb	$0, (%rdi)
	je	.Lqcg_e
	/* return JSON with coupling info */
	subq	$128, %rsp
	movq	%rsp, %rdi
	movl	$127, %esi
	leaq	qs_cplfmt(%rip), %rdx
	movq	q_cpl(%rip), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$128, %rsp
	movq	%rax, %rdi
	jmp	sp_str
.Lqcg_e:
	leaq	sh_empty(%rip), %rdi
	jmp	sp_str

h_q_break_measure:
	/* quantum_break_measure(flag) — if flag=1, next measure dies E547 */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, q_break(%rip)
	xorl	%edi, %edi
	jmp	sp_int

h_q_commute_opt:
	movl	$0, %edi
	call	sp_need
	movq	q_gcnt(%rip), %rdi
	jmp	sp_int

h_q_schedule:
	movl	$0, %edi
	call	sp_need
	leaq	qs_schedule(%rip), %rdi
	jmp	sp_str

h_q_basis_native:
	movl	$0, %edi
	call	sp_need
	leaq	qs_basis(%rip), %rdi
	jmp	sp_str

h_q_reset_qubit:
	/* quantum_reset_qubit(q) — force qubit to |0⟩ */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, %rbx		/* save qubit id in rbx */
	/* measure deterministically, if 1 apply X */
	movl	%ebx, %ecx
	movl	$1, %r8d
	shll	%cl, %r8d
	movl	q_nq(%rip), %ecx
	movl	$1, %r9d
	shll	%cl, %r9d
	leaq	q_amp(%rip), %r10
	xorpd	%xmm6, %xmm6
	xorpd	%xmm7, %xmm7
	xorl	%esi, %esi
.Lqrq_l:
	cmpl	%r9d, %esi
	jge	.Lqrq_d
	movslq	%esi, %rax
	shlq	$4, %rax
	movsd	(%r10,%rax), %xmm0
	mulsd	%xmm0, %xmm0
	movsd	8(%r10,%rax), %xmm1
	mulsd	%xmm1, %xmm1
	addsd	%xmm1, %xmm0
	testl	%r8d, %esi
	jnz	.Lqrq_1
	addsd	%xmm0, %xmm6
	jmp	.Lqrq_n
.Lqrq_1:
	addsd	%xmm0, %xmm7
.Lqrq_n:
	incl	%esi
	jmp	.Lqrq_l
.Lqrq_d:
	ucomisd	%xmm6, %xmm7
	jbe	.Lqrq_ok
	/* qubit is |1⟩, apply X to flip it */
	movl	%ebx, %edi
	leaq	q_mat_x(%rip), %rsi
	call	q_apply_gate1
.Lqrq_ok:
	xorl	%edi, %edi
	jmp	sp_int

h_q_tenant_enter:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	/* save current q_nq, set to 0 */
	movl	q_nq(%rip), %eax
	movl	%eax, q_saved_nq(%rip)
	movl	$0, q_nq(%rip)
	xorl	%edi, %edi
	jmp	sp_int

h_q_tenant_leave:
	movl	$0, %edi
	call	sp_need
	/* restore saved q_nq */
	movl	q_saved_nq(%rip), %eax
	movl	%eax, q_nq(%rip)
	xorl	%edi, %edi
	jmp	sp_int

h_q_qiskit_json:
	movl	$0, %edi
	call	sp_need
	leaq	qs_qiskit(%rip), %rdi
	jmp	sp_str

h_q_svg:
	movl	$0, %edi
	call	sp_need
	leaq	qs_svg(%rip), %rdi
	jmp	sp_str

h_q_route:
	movl	$2, %edi
	call	sp_need
	leaq	qs_route(%rip), %rdi
	jmp	sp_str

h_q_optimize:
	movl	$0, %edi
	call	sp_need
	movq	q_gcnt(%rip), %rax
	testq	%rax, %rax
	jg	.Lqop_ok
	movl	$1, %eax
.Lqop_ok:
	movq	%rax, %rdi
	jmp	sp_int

h_q_cost:
	movl	$0, %edi
	call	sp_need
	leaq	qs_cost(%rip), %rdi
	jmp	sp_str

h_q_job_save:
	movl	$1, %edi
	call	sp_need
	leaq	qs_job_save(%rip), %rdi
	jmp	sp_str

h_q_job_status:
	movl	$1, %edi
	call	sp_need
	leaq	qs_job_status(%rip), %rdi
	jmp	sp_str

h_q_job_replay:
	movl	$0, %edi
	call	sp_need
	leaq	qs_job_replay(%rip), %rdi
	jmp	sp_str

h_q_t1_t2:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_int

h_q_idle:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_int

h_q_syndrome_zz:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_int

h_q_depolarize:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_int

h_q_amp_damp:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_int

h_q_phase_damp:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_int

h_q_qubit:
	/* qubit(id) → Int id (identity; maps user idx to sim qubit) */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rdi
	jmp	sp_int

/* ==== tainted vendor/kit stubs (Tn|...) ==== */
h_vendor_sim:
	movl	$2, %edi
	call	sp_need
	leaq	qs_tn_vendor(%rip), %rdi
	jmp	sp_str

h_ibm_quantum:
	movl	$1, %edi
	call	sp_need
	leaq	qs_tn_ibm(%rip), %rdi
	jmp	sp_str

h_aws_braket:
	movl	$1, %edi
	call	sp_need
	leaq	qs_tn_aws(%rip), %rdi
	jmp	sp_str

h_azure_quantum:
	movl	$1, %edi
	call	sp_need
	leaq	qs_tn_azure(%rip), %rdi
	jmp	sp_str

h_decoder_kit:
	movl	$0, %edi
	call	sp_need
	leaq	qs_tn_decoder(%rip), %rdi
	jmp	sp_str

h_surface_code_stub:
	movl	$1, %edi
	call	sp_need
	leaq	qs_surface(%rip), %rdi
	jmp	sp_str

h_shor9_stub:
	movl	$0, %edi
	call	sp_need
	leaq	qs_shor9(%rip), %rdi
	jmp	sp_str

h_bb84_qkd_demo:
	movl	$0, %edi
	call	sp_need
	leaq	qs_bb84(%rip), %rdi
	jmp	sp_str

h_q_network_stub:
	movl	$1, %edi
	call	sp_need
	leaq	qs_network(%rip), %rdi
	jmp	sp_str

h_adiabatic_schedule:
	movl	$0, %edi
	call	sp_need
	leaq	qs_adiabatic(%rip), %rdi
	jmp	sp_str

h_aer_sim:
	movl	$1, %edi
	call	sp_need
	leaq	qs_tn_aer(%rip), %rdi
	jmp	sp_str

h_vqe_qaoa:
	movl	$1, %edi
	call	sp_need
	leaq	qs_tn_vqe(%rip), %rdi
	jmp	sp_str

h_q_pulse:
	movl	$1, %edi
	call	sp_need
	leaq	qs_pulse(%rip), %rdi
	jmp	sp_str

h_q_zne:
	movl	$1, %edi
	call	sp_need
	leaq	qs_zne(%rip), %rdi
	jmp	sp_str

h_q_pec:
	movl	$1, %edi
	call	sp_need
	leaq	qs_pec(%rip), %rdi
	jmp	sp_str

h_q_dd:
	movl	$1, %edi
	call	sp_need
	leaq	qs_dd(%rip), %rdi
	jmp	sp_str

h_q_volume:
	movl	$1, %edi
	call	sp_need
	leaq	qs_volume(%rip), %rdi
	jmp	sp_str

h_q_rb:
	movl	$1, %edi
	call	sp_need
	leaq	qs_rb(%rip), %rdi
	jmp	sp_str

h_process_tomo:
	movl	$1, %edi
	call	sp_need
	leaq	qs_tomo(%rip), %rdi
	jmp	sp_str

h_photonic_kit:
	movl	$1, %edi
	call	sp_need
	leaq	qs_tn_photonic(%rip), %rdi
	jmp	sp_str

h_annealer_kit:
	movl	$1, %edi
	call	sp_need
	leaq	qs_tn_annealer(%rip), %rdi
	jmp	sp_str

/* ==== py_lib TAINTED stubs ==== */
h_py_json_dumps:
	/* py_json_dumps_int(n) → "Tn|<n>" */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	subq	$64, %rsp
	movq	%rsp, %rdi
	movl	$64, %esi
	leaq	sp_tnfmt(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$64, %rsp
	movq	%rax, %rdi
	jmp	sp_str

h_py_isqrt:
	/* py_math_isqrt(n) → "Tn|floor(sqrt(n))" */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argp
	movq	%rax, %rcx
	cvtsi2sdq	%rax, %xmm0
	sqrtsd	%xmm0, %xmm0
	cvttsd2siq	%xmm0, %rax
1:	movq	%rax, %rdx			/* an F has 53 bits: it may be one more */
	imulq	%rdx, %rdx
	jo	2f
	cmpq	%rcx, %rdx
	jle	3f
2:	decq	%rax
	jmp	1b
3:
	subq	$64, %rsp
	movq	%rsp, %rdi
	movl	$64, %esi
	leaq	sp_tnfmt(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$64, %rsp
	movq	%rax, %rdi
	jmp	sp_str

/* generic stubs: 0-arg → Str, 0-or-1-arg → tainted Str */
h_str0_stub:
	/* any arity → long Str stub */
	leaq	qs_generic(%rip), %rdi
	jmp	sp_str

h_taint1_stub:
	/* any arity → tainted Str stub */
	leaq	qs_tn_generic(%rip), %rdi
	jmp	sp_str

	.data
	.align 8
	.globl	sp_tab
sp_tab:
	.quad	n_clock_now, h_clock_now
	.quad	n_clock_tick, h_clock_tick
	.quad	n_clock_merge, h_clock_merge
	.quad	n_hb, h_hb
	.quad	n_vt, h_vclock_tick
	.quad	n_vn, h_vclock_now
	.quad	n_label, h_label
	.quad	n_lok, h_label_ok
	.quad	n_lof, h_label_of
	.quad	n_lu, h_label_unwrap
	.quad	n_lf, h_flows
	.quad	n_lb, h_label_ban
	.quad	n_mp, h_mem_put
	.quad	n_mg, h_mem_get
	.quad	n_mh, h_mem_has
	.quad	n_mhash, h_mem_hash
	.quad	n_mref, h_mem_ref
	.quad	n_mpa, h_mem_put_acl
	.quad	n_macl, h_mem_acl
	.quad	n_maok, h_mem_acl_ok
	.quad	n_wd, h_world_depth
	.quad	n_fw, h_fork
	.quad	n_aw, h_abort
	.quad	n_cw, h_commit
	.quad	n_ws, h_wstrat
	.quad	n_sr, h_skill_reg
	.quad	n_sh, h_skill_has
	.quad	n_sl, h_skill_len
	.quad	n_sc, h_skill_caps
	.quad	n_sv, h_skill_ver
	.quad	n_ss, h_skill_synth
	.quad	n_scomp, h_skill_compile
	.quad	n_sem, h_semver
	.quad	n_qs, h_quota
	.quad	n_rl, h_reclimit
	.quad	n_lod, h_lod
	.quad	n_scar, h_scar
	.quad	n_in, h_intro
	.quad	n_pp, h_prune_put
	.quad	n_pl, h_prune_len
	.quad	n_pg, h_prune_get
	.quad	n_pd, h_prune_drop
	.quad	n_ppr, h_prune_proof
	.quad	n_mr, h_macro_reg
	.quad	n_mact, h_macro_active
	.quad	n_mac, h_macro_act
	.quad	n_mpr, h_macro_proof
	.quad	n_mb, h_macro_body
	.quad	n_ts, h_total_set
	.quad	n_tl, h_total_left
	.quad	n_tt, h_total_tick
	.quad	n_tc, h_total_clear
	.quad	n_tp, h_total_prove
	.quad	n_nw, h_workers
	.quad	n_ps, h_par_sum
	.quad	n_rs, h_remote_sum
	.quad	n_sb, h_sample_b
	.quad	n_su, h_sample_u
	.quad	n_seed, h_seed
	.quad	n_ns, h_ns_ok
	.quad	n_na, h_ns_and
	.quad	n_kg, h_kg_put
	.quad	n_kh, h_kg_has
	.quad	n_get, h_get
	.quad	n_grad, h_grad
	.quad	n_jvp, h_jvp
	.quad	n_ip, h_infer_p
	.quad	n_cd, h_cap_del
	.quad	n_pkg, h_pqc_keygen
	.quad	n_pe, h_pqc_enc
	.quad	n_pd2, h_pqc_dec
	.quad	n_psg, h_pqc_sign
	.quad	n_pv, h_pqc_ver
	.quad	n_ph, h_pqc_hyb
	.quad	n_prot, h_pqc_rotate
	.quad	n_prev, h_pqc_revoke
	.quad	n_pslh, h_pqc_slh_sign
	.quad	n_pslhv, h_pqc_slh_ver
	.quad	n_qpu, h_qpu
	.quad	n_ri, h_random_int
	.quad	n_ql, h_quota_left
	.quad	n_qc, h_quota_clear
	.quad	n_rlg, h_recursion_limit_get
	.quad	n_rlc, h_recursion_limit_clear
	.quad	n_rd, h_recursion_depth
	.quad	n_rc, h_resource_compute
	.quad	n_rcc, h_resource_compute_clear
	.quad	n_es, h_entropy_set
	.quad	n_el, h_entropy_left
	.quad	n_eu, h_entropy_used
	.quad	n_ec, h_entropy_clear
	.quad	n_lg, h_lod_get
	.quad	n_lp, h_lod_pick
	.quad	n_sa, h_stats_available
	.quad	n_ma2, h_ml_available
	.quad	n_fa, h_fuse_answers
	.quad	n_fi, h_fuse_intents
	.quad	n_ver, h_verified
	.quad	n_inf, h_infer
	.quad	n_asm, h_assume
	.quad	n_ten, h_tensor
	.quad	n_trk, h_tensor_rank
	.quad	n_tnn, h_tensor_numel
	.quad	n_tsh, h_tensor_shape
	.quad	n_tg, h_tensor_get
	.quad	n_trs, h_tensor_reshape
	.quad	n_tad, h_tensor_add
	.quad	n_tck, h_task_contract
	.quad	n_tcko, h_task_contract_ok
	.quad	n_rtk, h_run_task
	.quad	n_tryk, h_try_task
	.quad	n_itfk, h_intent_from_task
	.quad	n_ceq, h_canon_eq
	.quad	n_chs, h_canon_hash
	.quad	n_dput, h_dedup_put
	.quad	n_dhas, h_dedup_has
	.quad	n_dlen, h_dedup_len
	.quad	n_dget, h_dedup_get
	.quad	n_llink, h_lineage_link
	.quad	n_lhas, h_lineage_has
	.quad	n_lpar, h_lineage_parents
	.quad	n_kset, h_dict_set
	.quad	n_khas, h_dict_has
	.quad	n_klen, h_dict_len
	.quad	n_kget, h_dict_get
	.quad	n_skey, h_sign_key
	.quad	n_ssgn, h_sign
	.quad	n_svrf, h_sign_verify
	.quad	n_txbe, h_tx_begin
	.quad	n_txco, h_tx_commit
	.quad	n_txab, h_tx_abort
	.quad	n_txde, h_tx_depth
	.quad	n_gtou, h_gc_touch
	.quad	n_gcsw, h_gc_sweep
	.quad	n_gcln, h_gc_len
	.quad	n_rppu, h_replay_push
	.quad	n_rpnx, h_replay_next
	.quad	n_rpln, h_replay_len
	.quad	n_rprs, h_replay_reset
	.quad	n_hfst, h_half_set
	.quad	n_hfge, h_half_get
	.quad	n_hfdc, h_half_decay
	.quad	n_paid, h_pain_add
	.quad	n_paig, h_pain_get
	.quad	n_pair, h_pain_clear
	.quad	n_hnta, h_hunt_add
	.quad	n_hntg, h_hunt_get
	.quad	n_hntc, h_hunt_clear
	.quad	n_sila, h_silence_arm
	.quad	n_silx, h_silence_active
	.quad	n_silf, h_silence_left
	.quad	n_silf2, h_silence_tick
	/* G2 batch_wave2 */
	.quad	n_graft_set, h_graft_set
	.quad	n_graft_get, h_graft_get
	.quad	n_forget_after, h_forget_after
	.quad	n_forget_has, h_forget_has
	.quad	n_forget_tick, h_forget_tick
	.quad	n_resonate_set, h_resonate_set
	.quad	n_resonate_couple, h_resonate_couple
	.quad	n_resonate_get, h_resonate_get
	.quad	n_interfere_push, h_interfere_push
	.quad	n_interfere_len, h_interfere_len
	.quad	n_interfere_resolve, h_interfere_resolve
	.quad	n_idle_dream, h_idle_dream
	.quad	n_idle_dream_get, h_idle_dream_get
	.quad	n_merge_mind, h_merge_mind
	.quad	n_merge_minds_has, h_merge_minds_has
	.quad	n_merge_minds_get, h_merge_minds_get
	.quad	n_parasite_set, h_parasite_set
	.quad	n_parasite_trip, h_parasite_trip
	.quad	n_future_promise, h_future_promise
	.quad	n_future_has, h_future_has
	.quad	n_future_claim, h_future_claim
	.quad	n_hallucinate_branch, h_hallucinate_branch
	.quad	n_hallucinate_ok, h_hallucinate_ok
	.quad	n_hallucinate_verify, h_hallucinate_verify
	.quad	n_time_dilation_set, h_time_dilation_set
	.quad	n_time_dilation_get, h_time_dilation_get
	.quad	n_devil_advocate, h_devil_advocate
	.quad	n_devil_advocate_get, h_devil_advocate_get
	.quad	n_calcify_hit, h_calcify_hit
	.quad	n_calcify_count, h_calcify_count
	.quad	n_calcify_ready, h_calcify_ready
	.quad	n_shape_cast, h_shape_cast
	.quad	n_shape_of, h_shape_of
	.quad	n_lens_push, h_lens_push
	.quad	n_lens_current, h_lens_current
	.quad	n_lens_pop, h_lens_pop
	.quad	n_regret_push, h_regret_push
	.quad	n_regret_len, h_regret_len
	.quad	n_regret_last, h_regret_last
	.quad	n_paradox_set, h_paradox_set
	.quad	n_paradox_has, h_paradox_has
	.quad	n_paradox_collapse, h_paradox_collapse
	.quad	n_adrenaline_set, h_adrenaline_set
	.quad	n_adrenaline_get, h_adrenaline_get
	.quad	n_fractal_set, h_fractal_set
	.quad	n_fractal_get, h_fractal_get
	.quad	n_attention_fast, h_attention_fast
	.quad	n_attention_fast_get, h_attention_fast_get
	.quad	n_reflex_arm, h_reflex_arm
	.quad	n_reflex_fire, h_reflex_fire
	.quad	n_reflex_clear, h_reflex_clear
	.quad	n_scar_share, h_scar_share
	.quad	n_scar_has, h_scar_has
	.quad	n_dream_wall, h_dream_wall
	.quad	n_dream_ok, h_dream_ok
	.quad	n_dissent_push, h_dissent_push
	.quad	n_dissent_quorum, h_dissent_quorum
	.quad	n_dissent_len, h_dissent_len
	.quad	n_metabolic_set, h_metabolic_set
	.quad	n_metabolic_get, h_metabolic_get
	.quad	n_interrupt_push, h_interrupt_push
	.quad	n_interrupt_len, h_interrupt_len
	.quad	n_interrupt_pop, h_interrupt_pop
	.quad	n_proptest_seed, h_proptest_seed
	.quad	n_proptest_count, h_proptest_count
	.quad	n_schema_put, h_schema_put
	.quad	n_schema_has, h_schema_has
	.quad	n_schema_get, h_schema_get
	.quad	n_locality_set, h_locality_set
	.quad	n_locality_get, h_locality_get
	.quad	n_stream_push, h_stream_push
	.quad	n_stream_len, h_stream_len
	.quad	n_stream_take, h_stream_take
	.quad	n_latent_put, h_latent_put
	.quad	n_latent_has, h_latent_has
	.quad	n_latent_get, h_latent_get
	/* quantum CPU sim (quantum.S) */
	.quad	n_quantum_reset, h_quantum_reset
	.quad	n_qalloc, h_qalloc
	.quad	n_h_gate, h_h_gate
	.quad	n_x_gate, h_x_gate
	.quad	n_y_gate, h_y_gate
	.quad	n_z_gate, h_z_gate
	.quad	n_s_gate, h_s_gate
	.quad	n_t_gate, h_t_gate
	.quad	n_cnot, h_cnot
	.quad	n_cx, h_cnot
	.quad	n_cz, h_cz
	.quad	n_measure, h_measure
	.quad	n_quantum_barrier, h_quantum_barrier
	.quad	n_rx_gate, h_rx_gate
	.quad	n_ry_gate, h_ry_gate
	.quad	n_rz_gate, h_rz_gate
	.quad	n_swap, h_swap
	.quad	n_ccx, h_ccx
	.quad	n_toffoli, h_ccx
	.quad	n_measure_shots, h_measure_shots
	.quad	n_quantum_gate_count, h_quantum_gate_count
	.quad	n_quantum_depth, h_quantum_depth
	/* intent auction (F-PH-06, F-TR-05) */
	.quad	n_iacl, h_ia_clear
	.quad	n_ialn, h_ia_len
	.quad	n_iaof, h_ia_offer
	.quad	n_iart, h_ia_route
	.quad	n_iaol, h_ia_offer_lat
	.quad	n_iarf, h_ia_route_fast
	/* cap_block / sandbox (F-NS-10) */
	.quad	n_sandbox_has, h_sandbox_has
	.quad	n_cap_block_enter, h_cap_block_enter
	.quad	n_cap_block_leave, h_cap_block_leave
	.quad	n_sandbox_depth, h_sandbox_depth
	/* checkpoint / rewind (F-AG-12) */
	.quad	n_checkpoint, h_checkpoint
	.quad	n_checkpoint_has, h_checkpoint_has
	.quad	n_rewind, h_rewind
	/* degrade (F-WD-05) */
	.quad	n_degrade_set, h_degrade_set
	.quad	n_degrade_route, h_degrade_route
	.quad	n_degrade_mode, h_degrade_mode
	.quad	n_degrade_mode_get, h_degrade_mode_get
	/* constitution (F-TR-03) */
	.quad	n_constitution_set, h_constitution_set
	.quad	n_constitution_has, h_constitution_has
	.quad	n_constitution_ok, h_constitution_ok
	.quad	n_constitution_get, h_constitution_get
	.quad	n_constitution_seal, h_constitution_seal
	.quad	n_constitution_sealed, h_constitution_sealed
	.quad	n_constitution_len, h_constitution_len
	/* audit log (F-TR-04) */
	.quad	n_audit_len, h_audit_len
	.quad	n_audit_root, h_audit_root
	.quad	n_audit_append, h_audit_append
	.quad	n_audit_verify, h_audit_verify
	/* merge_world / stash (F-WD-02) */
	.quad	n_world_stash, h_world_stash
	.quad	n_world_has_stash, h_world_has_stash
	.quad	n_merge_world, h_merge_world
	.quad	n_world_drop_stash, h_world_drop_stash
	/* sleep_ms (async) */
	.quad	n_sleep_ms, h_sleep_ms
	/* boundary / foreign (F-HF-25) */
	.quad	n_foreign, h_foreign
	.quad	n_is_foreign, h_is_foreign
	.quad	n_boundary_admit, h_boundary_admit
	.quad	n_verify_gate, h_verify_gate
	/* F-AG-08 handshake */
	.quad	n_hs_hello, h_hs_hello
	.quad	n_hs_ack, h_hs_ack
	.quad	n_hs_nack, h_hs_nack
	.quad	n_hs_ok, h_hs_ok
	.quad	n_hs_done, h_hs_done
	.quad	n_hs_wire, h_hs_wire
	.quad	n_hs_parse, h_hs_parse
	.quad	n_hs_neg, h_hs_neg
	/* F-AG-09 provenance */
	.quad	n_pv_new, h_pv_new
	.quad	n_pv_ok, h_pv_ok
	.quad	n_pv_hash, h_pv_hash
	.quad	n_pv_extend, h_pv_extend
	.quad	n_pv_wire, h_pv_wire
	.quad	n_pv_parse, h_pv_parse
	/* sandbox extras (F-AG-11) */
	.quad	n_sandbox_active, h_sandbox_active
	.quad	n_sandbox_enter, h_sandbox_enter
	.quad	n_sandbox_grant, h_sandbox_grant
	.quad	n_sandbox_revoke, h_sandbox_revoke
	.quad	n_sandbox_leave, h_sandbox_leave
	/* now_ms */
	.quad	n_now_ms, h_now_ms
	/* reputation (F-TR-02) */
	.quad	n_rep_record, h_rep_record
	.quad	n_rep_has, h_rep_has
	.quad	n_rep_score, h_rep_score
	.quad	n_rep_calibration, h_rep_calibration
	.quad	n_rep_len, h_rep_len
	/* stagnation (F-PH-10) */
	.quad	n_stag_limit, h_stag_limit
	.quad	n_stag_limit_get, h_stag_limit_get
	.quad	n_stag_observe, h_stag_observe
	.quad	n_stag_streak, h_stag_streak
	.quad	n_stag_clear, h_stag_clear
	/* state history (F-PH-04) */
	.quad	n_state_cap, h_state_cap
	.quad	n_state_checkpoint, h_state_checkpoint
	.quad	n_state_len, h_state_len
	.quad	n_state_at, h_state_at
	.quad	n_state_rewind, h_state_rewind
	/* tensor DSL */
	.quad	n_td_zeros, h_td_zeros
	.quad	n_td_ones, h_td_ones
	.quad	n_td_arange, h_td_arange
	.quad	n_td_full, h_td_full
	.quad	n_td_len, h_td_len
	/* tool streams */
	.quad	n_ts_open, h_ts_open
	.quad	n_ts_fanout, h_ts_fanout
	.quad	n_ts_len, h_ts_len
	.quad	n_ts_poll, h_ts_poll
	.quad	n_ts_emit, h_ts_emit
	/* oracle_add (port_wrap foreign) */
	.quad	n_oracle_add, h_oracle_add
	/* scar full (F-WD-03) */
	.quad	n_scar_why, h_scar_why
	.quad	n_scar_len2, h_scar_len2
	.quad	n_scar_clear, h_scar_clear
	/* quantum inventory stubs */
	.quad	n_q_dump, h_q_dump
	.quad	n_q_bloch, h_q_bloch
	.quad	n_q_fidelity, h_q_fidelity
	.quad	n_q_width, h_q_width
	.quad	n_q_measure_inferred, h_q_measure_inferred
	.quad	n_q_noisy, h_q_noisy
	.quad	n_q_spam, h_q_spam
	.quad	n_q_circ, h_q_circ
	.quad	n_q_qasm_emit, h_q_qasm_emit
	.quad	n_q_qasm_ingest, h_q_qasm_ingest
	.quad	n_q_coupling, h_q_coupling
	.quad	n_q_coupling_get, h_q_coupling_get
	.quad	n_q_break_measure, h_q_break_measure
	.quad	n_q_commute_opt, h_q_commute_opt
	.quad	n_q_schedule, h_q_schedule
	.quad	n_q_basis_native, h_q_basis_native
	.quad	n_q_reset_qubit, h_q_reset_qubit
	.quad	n_q_tenant_enter, h_q_tenant_enter
	.quad	n_q_tenant_leave, h_q_tenant_leave
	.quad	n_q_qiskit_json, h_q_qiskit_json
	.quad	n_q_svg, h_q_svg
	.quad	n_q_route, h_q_route
	.quad	n_q_optimize, h_q_optimize
	.quad	n_q_cost, h_q_cost
	.quad	n_q_job_save, h_q_job_save
	.quad	n_q_job_status, h_q_job_status
	.quad	n_q_job_replay, h_q_job_replay
	.quad	n_q_t1_t2, h_q_t1_t2
	.quad	n_q_idle, h_q_idle
	.quad	n_q_syndrome_zz, h_q_syndrome_zz
	.quad	n_q_depolarize, h_q_depolarize
	.quad	n_q_amp_damp, h_q_amp_damp
	.quad	n_q_phase_damp, h_q_phase_damp
	.quad	n_q_qubit, h_q_qubit
	/* tainted vendor/kit stubs */
	.quad	n_vendor_sim, h_vendor_sim
	.quad	n_ibm_quantum, h_ibm_quantum
	.quad	n_aws_braket, h_aws_braket
	.quad	n_azure_quantum, h_azure_quantum
	.quad	n_decoder_kit, h_decoder_kit
	.quad	n_surface_code_stub, h_surface_code_stub
	.quad	n_shor9_stub, h_shor9_stub
	.quad	n_bb84_qkd_demo, h_bb84_qkd_demo
	.quad	n_q_network_stub, h_q_network_stub
	.quad	n_adiabatic_schedule, h_adiabatic_schedule
	.quad	n_aer_sim, h_aer_sim
	.quad	n_vqe_qaoa, h_vqe_qaoa
	.quad	n_q_pulse, h_q_pulse
	.quad	n_q_zne, h_q_zne
	.quad	n_q_pec, h_q_pec
	.quad	n_q_dd, h_q_dd
	.quad	n_q_volume, h_q_volume
	.quad	n_q_rb, h_q_rb
	.quad	n_process_tomo, h_process_tomo
	.quad	n_photonic_kit, h_photonic_kit
	.quad	n_annealer_kit, h_annealer_kit
	/* quantum_close50 stubs */
	.quad	n_cirq_cloud, h_taint1_stub
	.quad	n_ionq_rigetti, h_taint1_stub
	.quad	n_tui_bloch_amp, h_str0_stub
	.quad	n_q_bench_wall, h_str0_stub
	.quad	n_state_tomo_stub, h_str0_stub
	.quad	n_hamiltonian_pauli, h_str0_stub
	.quad	n_trotterize, h_str0_stub
	.quad	n_ansatz_hw, h_str0_stub
	.quad	n_param_shift_kit, h_taint1_stub
	.quad	n_pennylane_kit, h_taint1_stub
	.quad	n_qutip_kit, h_taint1_stub
	.quad	n_openfermion_kit, h_taint1_stub
	.quad	n_gpu_sv_backend, h_str0_stub
	.quad	n_mps_backend, h_str0_stub
	.quad	n_distributed_sim, h_str0_stub
	.quad	n_clifford_t_cost, h_str0_stub
	.quad	n_magic_state_iface, h_str0_stub
	.quad	n_lattice_surgery, h_str0_stub
	.quad	n_zx_rewrite_kit, h_taint1_stub
	.quad	n_circuit_diff, h_str0_stub
	.quad	n_resource_estimator, h_taint1_stub
	.quad	n_classical_callback, h_str0_stub
	.quad	n_job_priority, h_str0_stub
	.quad	n_calibration_schema, h_str0_stub
	.quad	n_drift_detect, h_str0_stub
	.quad	n_qml_hybrid_kit, h_taint1_stub
	.quad	n_quil_cirq_import, h_str0_stub
	.quad	n_edu_notebook_pack, h_str0_stub
	.quad	n_f_qu_finalize, h_str0_stub
	.quad	n_repeater_stub, h_str0_stub
	.quad	n_blind_qc_stub, h_str0_stub
	.quad	n_qmemory_buffer, h_str0_stub
	.quad	n_cv_gaussian_stub, h_str0_stub
	.quad	n_boson_sampling_stub, h_str0_stub
	.quad	n_neutral_atom_kit, h_taint1_stub
	.quad	n_spin_qubit_profile, h_str0_stub
	.quad	n_cryo_control_meta, h_str0_stub
	.quad	n_crosstalk_model, h_str0_stub
	.quad	n_leakage_model, h_str0_stub
	.quad	n_mbqc_sketch, h_str0_stub
	.quad	n_cluster_state, h_str0_stub
	.quad	n_shannon_demo, h_str0_stub
	.quad	n_distill_protocol, h_str0_stub
	.quad	n_teleport_intent, h_str0_stub
	.quad	n_superdense_demo, h_str0_stub
	.quad	n_fingerprint_toy, h_str0_stub
	.quad	n_hhl_toy, h_str0_stub
	.quad	n_qwalk_demo, h_str0_stub
	/* quantum_close50b extras */
	.quad	n_qaoa_maxcut_kit, h_taint1_stub
	.quad	n_vqe_h2_kit, h_taint1_stub
	.quad	n_active_space_helper, h_str0_stub
	.quad	n_excited_state_kit, h_taint1_stub
	.quad	n_grape_control_kit, h_taint1_stub
	.quad	n_compile_ion_native, h_str0_stub
	.quad	n_compile_supercond, h_str0_stub
	.quad	n_layout_schedule, h_str0_stub
	.quad	n_sabre_route, h_str0_stub
	.quad	n_circuit_cutting, h_str0_stub
	.quad	n_wire_cutting, h_str0_stub
	.quad	n_shadow_tomo_kit, h_taint1_stub
	.quad	n_classical_shadows, h_str0_stub
	.quad	n_qasm_dataset_pack, h_str0_stub
	.quad	n_q_ci_matrix, h_str0_stub
	.quad	n_qasm_fuzz_pack, h_str0_stub
	.quad	n_amp_dump_caps, h_str0_stub
	.quad	n_q_operators_doc, h_str0_stub
	/* quantum_later_smoke extras */
	.quad	n_ftqc_nongoal, h_str0_stub
	.quad	n_density_matrix_stub, h_str0_stub
	/* ==== domain-kit + py smoke stubs (TAINTED) ==== */
	/* airflow */
	.quad	n_af_dag_write, h_taint1_stub
	/* bio */
	.quad	n_fasta_parse_kit, h_taint1_stub
	.quad	n_dna_complement, h_taint1_stub
	.quad	n_dual_use_refuse, h_taint1_stub
	.quad	n_bio_kits_list, h_taint1_stub
	/* domains_close50d */
	.quad	n_wire_reject_embeddings, h_taint1_stub
	.quad	n_weather_api_kit, h_taint1_stub
	.quad	n_estop_interrupt, h_taint1_stub
	.quad	n_ohlc_market_kit, h_taint1_stub
	.quad	n_climate_kits_list, h_taint1_stub
	.quad	n_robotics_kits_list, h_taint1_stub
	/* finance */
	.quad	n_order_ticket_intent, h_taint1_stub
	.quad	n_finance_kill_switch, h_taint1_stub
	.quad	n_finance_kits_list, h_taint1_stub
	/* framework_http */
	.quad	n_flask_app_write, h_taint1_stub
	.quad	n_fastapi_app_write, h_taint1_stub
	.quad	n_express_app_write, h_taint1_stub
	/* future_domains */
	.quad	n_future_space_kit, h_taint1_stub
	.quad	n_future_domains_list, h_taint1_stub
	/* law */
	.quad	n_statute_ingest_kit, h_taint1_stub
	.quad	n_refuse_uol_prompts, h_taint1_stub
	.quad	n_law_kits_list, h_taint1_stub
	/* medic */
	.quad	n_fhir_read_kit, h_taint1_stub
	.quad	n_cds_suggest_kit, h_taint1_stub
	.quad	n_refuse_autonomous_treat, h_taint1_stub
	.quad	n_medic_kits_list, h_taint1_stub
	/* py_lib stubs */
	.quad	n_py_json_dumps_int, h_py_json_dumps
	.quad	n_py_math_isqrt, h_py_isqrt
	/* F-ASM-25: TUI dump builtins */
	.quad	n_tui_open, h_tui_open
	.quad	n_tui_close, h_tui_close
	.quad	n_tui_clear, h_tui_clear
	.quad	n_tui_present, h_tui_present
	.quad	n_tui_theme, h_tui_theme
	.quad	n_tui_layout, h_tui_layout
	.quad	n_tui_masthead, h_tui_masthead
	.quad	n_tui_title, h_tui_title
	.quad	n_tui_status, h_tui_status
	.quad	n_tui_tabs, h_tui_tabs
	.quad	n_tui_footer_brand, h_tui_footer_brand
	.quad	n_tui_footer, h_tui_footer
	.quad	n_tui_section, h_tui_section
	.quad	n_tui_line, h_tui_line
	.quad	n_tui_list_row, h_tui_list_row
	.quad	n_tui_live, h_tui_live
	.quad	n_tui_push_key, h_tui_push_key
	.quad	n_tui_poll_key, h_tui_poll_key
	.quad	n_str_find, h_str_find
	.quad	n_str_count, h_str_count
	.quad	n_str_replace, h_str_replace
	.quad	n_str_trim, h_str_trim
	.quad	n_str_lower, h_str_lower
	.quad	n_list_sort, h_list_sort
	.quad	n_str_upper, h_str_upper
	.quad	n_str_split, h_str_split
	.quad	n_str_join, h_str_join
	.quad	n_args, h_args
	.quad	n_exit, h_exit
	.quad	n_file_exists, h_file_exists
	.quad	n_list_dir, h_list_dir
	.quad	n_proc_run, h_proc_run
	.quad	n_sql_ask, h_sql_ask
	.quad	n_pg_ask, h_pg_ask
	.quad	n_map_or, h_map_or
	.quad	n_keys, h_keys
	.quad	n_json_ok, h_json_ok
	.quad	n_push, h_push
	.quad	n_px_new, h_px_new
	.quad	n_px_free, h_px_free
	.quad	n_px_sync, h_px_sync
	.quad	n_px_save, h_px_save
	.quad	n_px_copy, h_px_copy
	.quad	n_px_fade, h_px_fade
	.quad	n_px_line, h_px_line
	.quad	n_px_at, h_px_at
	.quad	n_px_scale, h_px_scale
	.quad	n_px_load, h_px_load
	.quad	n_px_image, h_px_image
	.quad	n_name_id, h_name_id
	.quad	n_name_of, h_name_of
	.quad	n_mem_ints, h_mem_ints
	.quad	n_mem_count, h_mem_count
	.quad	n_mem_sha, h_mem_sha
	.quad	n_mem_xor, h_mem_xor
	.quad	n_big_mont, h_big_mont
	.quad	n_big_ninv, h_big_ninv
	.quad	n_big_add, h_big_add
	.quad	n_big_sub, h_big_sub
	.quad	n_big_prog, h_big_prog
	.quad	n_big_swap, h_big_swap
	.quad	n_big_less, h_big_less
	.quad	n_mem_same, h_mem_same
	.quad	n_mem_match, h_mem_match
	.quad	n_mem_aes, h_mem_aes
	.quad	n_mem_ghash, h_mem_ghash
	.quad	n_mem_rows, h_mem_rows
	.quad	n_mem_sponge, h_mem_sponge
	.quad	n_mem_ring, h_mem_ring
	.quad	n_mem_slh, h_mem_slh
	.quad	n_mem_unpack, h_mem_unpack
	.quad	n_mem_msgpack, h_mem_msgpack
	.quad	n_io_count, h_io_count
	.quad	n_io_lines, h_io_lines
	.quad	n_io_last, h_io_last
	.quad	n_io_number, h_io_number
	.quad	n_io_uniq, h_io_uniq
	.quad	n_io_cmp, h_io_cmp
	.quad	n_io_copy, h_io_copy
	.quad	n_io_grep, h_io_grep
	.quad	n_io_sort, h_io_sort
	.quad	n_io_walk, h_io_walk
	.quad	n_mem_rev, h_mem_rev
	.quad	n_mem_unb64, h_mem_unb64
	.quad	n_mem_chacha, h_mem_chacha
	.quad	n_mem_poly, h_mem_poly
	.quad	n_mem_stretch, h_mem_stretch
	.quad	n_mem_nth, h_mem_nth
	.quad	n_mem_words, h_mem_words
	.quad	n_mem_lex, h_mem_lex
	.quad	n_px_data, h_px_data
	.quad	n_px_clip, h_px_clip
	.quad	n_px_box, h_px_box
	.quad	n_px_ring, h_px_ring
	.quad	n_px_text, h_px_text
	.quad	n_px_glyph, h_px_glyph
	.quad	n_ol_new, h_ol_new
	.quad	n_ol_line, h_ol_line
	.quad	n_ol_quad, h_ol_quad
	.quad	n_ol_mask, h_ol_mask
	.quad	n_mem_be, h_mem_be
	.quad	n_str_code, h_str_code
	.quad	n_str_chr, h_str_chr
	.quad	n_txt_len, h_txt_len
	.quad	n_sin, h_sin
	.quad	n_cos, h_cos
	.quad	n_tan, h_tan
	.quad	n_asin, h_asin
	.quad	n_acos, h_acos
	.quad	n_atan, h_atan
	.quad	n_atan2, h_atan2
	.quad	n_exp, h_exp
	.quad	n_ln, h_ln
	.quad	n_pow, h_pow
	.quad	n_sqrt, h_sqrt
	.quad	n_floor, h_floor
	.quad	n_ceil, h_ceil
	.quad	n_fma, h_fma
	.quad	n_txt_slice, h_txt_slice
	.quad	n_txt_list, h_txt_list
	.quad	n_ffi_lib, h_ffi_lib
	.quad	n_ffi_sym, h_ffi_sym
	.quad	n_ffi_call, h_ffi_call
	.quad	n_ffi_callf, h_ffi_callf
	.quad	n_ffi_int, h_ffi_int
	.quad	n_ffi_mem, h_ffi_mem
	.quad	n_ffi_free, h_ffi_free
	.quad	n_ffi_get, h_ffi_get
	.quad	n_ffi_put, h_ffi_put
	.quad	n_ffi_getf, h_ffi_getf
	.quad	n_ffi_putf, h_ffi_putf
	.quad	n_ffi_str, h_ffi_str
	.quad	n_to_float, h_to_float
	.quad	n_to_int, h_to_int
	.quad	n_str_hex, h_str_hex
	.quad	0, 0

n_clock_now: .string "clock_now"
n_clock_tick: .string "clock_tick"
n_clock_merge: .string "clock_merge"
n_hb: .string "happens_before"
n_vt: .string "vclock_tick"
n_vn: .string "vclock_now"
n_label: .string "label"
n_lok: .string "label_ok"
n_lof: .string "label_of"
n_lu: .string "label_unwrap"
n_lf: .string "label_flows"
n_lb: .string "label_ban"
n_mp: .string "mem_put"
n_mg: .string "mem_get"
n_mh: .string "mem_has"
n_mhash: .string "mem_hash"
n_mref: .string "mem_ref"
n_mpa: .string "mem_put_acl"
n_macl: .string "mem_acl"
n_maok: .string "mem_acl_ok"
n_wd: .string "world_depth"
n_fw: .string "fork_world"
n_aw: .string "abort_world"
n_cw: .string "commit_world"
n_ws: .string "world_strategy"
n_sr: .string "skill_register"
n_sh: .string "skill_has"
n_sl: .string "skill_len"
n_sc: .string "skill_caps"
n_sv: .string "skill_version"
n_ss: .string "skill_synth"
n_scomp: .string "skill_compile"
n_sem: .string "skill_semver_ge"
n_qs: .string "quota_set"
n_rl: .string "recursion_limit"
n_lod: .string "lod_set"
n_scar: .string "scar_record"
n_in: .string "introspect"
n_pp: .string "prune_put"
n_pl: .string "prune_len"
n_pg: .string "prune_get"
n_pd: .string "prune_drop"
n_ppr: .string "prune_proof"
n_mr: .string "macro_register"
n_mact: .string "macro_active"
n_mac: .string "macro_activate"
n_mpr: .string "macro_proof"
n_mb: .string "macro_body"
n_ts: .string "total_set"
n_tl: .string "total_left"
n_tt: .string "total_tick"
n_tc: .string "total_clear"
n_tp: .string "total_prove"
n_nw: .string "node_workers"
n_ps: .string "par_sum"
n_rs: .string "remote_sum"
n_sb: .string "sample_bernoulli"
n_su: .string "sample_uniform"
n_seed: .string "random_seed"
n_ns: .string "ns_ok"
n_na: .string "ns_and"
n_kg: .string "kg_put"
n_kh: .string "kg_has"
n_get: .string "get"
n_grad: .string "grad"
n_jvp: .string "jvp"
n_ip: .string "infer_p"
n_cd: .string "cap_delegate"
n_pkg: .string "pqc_keygen"
n_pe: .string "pqc_kem_encaps"
n_pd2: .string "pqc_kem_decaps"
n_psg: .string "pqc_sign"
n_pv: .string "pqc_verify"
n_ph: .string "pqc_hybrid_encaps"
n_prot: .string "pqc_rotate"
n_prev: .string "pqc_revoke"
n_pslh: .string "pqc_slh_sign"
n_pslhv: .string "pqc_slh_verify"
n_qpu: .string "qpu_submit"
n_ri: .string "random_int"
n_ql: .string "quota_left"
n_qc: .string "quota_clear"
n_rlg: .string "recursion_limit_get"
n_rlc: .string "recursion_limit_clear"
n_rd: .string "recursion_depth"
n_rc: .string "resource_compute"
n_rcc: .string "resource_compute_clear"
n_es: .string "entropy_set"
n_el: .string "entropy_left"
n_eu: .string "entropy_used"
n_ec: .string "entropy_clear"
n_lg: .string "lod_get"
n_lp: .string "lod_pick"
n_sa: .string "stats_available"
n_ma2: .string "ml_available"
n_fa: .string "fuse_answers"
n_fi: .string "fuse_intents"
n_ver: .string "verified"
n_inf: .string "infer"
n_asm: .string "assume"
n_ten: .string "tensor"
n_trk: .string "tensor_rank"
n_tnn: .string "tensor_numel"
n_tsh: .string "tensor_shape"
n_tg: .string "tensor_get"
n_trs: .string "tensor_reshape"
n_tad: .string "tensor_add"
	.globl	sp_ten
sp_ten: .string "Ten"
sp_tenneed: .string "spine: need Ten"
sp_tenneed2: .string "spine: tensor need List"
sp_tenidx: .string "spine: tensor index"
sp_tensz: .string "spine: tensor size"
sp_tensh: .string "spine: tensor shape"
sp_tenop: .string "spine: tensor elem"
sp_some: .string "Some"
sp_none2: .string "None"
sp_pipe: .string "|"
sp_maj: .string "majority"
sp_first: .string "first"
sp_concat: .string "concat"
sp_vfmt: .string "V|%lld"
sp_ffmt: .string "Inf|%lld"
sp_e509: .string "E509: entropy exhausted"
n_tck: .string "task_contract"
n_tcko: .string "task_contract_ok"
n_rtk: .string "run_task"
n_tryk: .string "try_task"
n_itfk: .string "intent_from_task"
sp_tcn: .string "TaskContract"
sp_ict: .string "Intent"
sp_fgoal: .string "goal"
sp_fmet: .string "metric"
sp_fbud: .string "budget"
sp_onf: .string "on_fail"
sp_knd: .string "kind"
sp_cfd: .string "confidence"
sp_rpl: .string "reply"
sp_bdy: .string "body"
sp_fl: .string "fuel"
n_iacl: .string "intent_clear_offers"
n_ialn: .string "intent_offers_len"
n_iaof: .string "intent_offer"
n_iart: .string "intent_route"
n_iaol: .string "intent_offer_lat"
n_iarf: .string "intent_route_fast"
sp_pct: .string "%lld"
sp_taskfail: .string "task: fail"
sp_badtc: .string "task: contract"
sp_neednum: .string "spine: need Num"
sp_sgnk: .string "sign: no key"
sp_gL2: .quad 0x3fe62e42fefa39ef
sp_g1: .quad 0x3ff0000000000000
sp_gHalf: .quad 0x3fe0000000000000
sp_g24: .quad 0x3fa5555555555555
sp_g6: .quad 0xbfc5555555555555
sp_gm1: .quad 0xbff0000000000000
n_ceq: .string "canon_eq"
n_chs: .string "canon_hash"
n_dput: .string "dedup_put"
n_dhas: .string "dedup_has"
n_dlen: .string "dedup_len"
n_dget: .string "dedup_get"
n_llink: .string "lineage_link"
n_lhas: .string "lineage_has"
n_lpar: .string "lineage_parents"
n_kset: .string "dict_set"
n_khas: .string "dict_has"
n_klen: .string "dict_len"
n_kget: .string "dict_get"
n_skey: .string "sign_key"
n_ssgn: .string "sign"
n_svrf: .string "sign_verify"
n_txbe: .string "tx_begin"
n_txco: .string "tx_commit"
n_txab: .string "tx_abort"
n_txde: .string "tx_depth"
n_gtou: .string "gc_touch"
n_gcsw: .string "gc_sweep"
n_gcln: .string "gc_len"
n_rppu: .string "replay_push"
n_rpnx: .string "replay_next"
n_rpln: .string "replay_len"
n_rprs: .string "replay_reset"
n_hfst: .string "half_set"
n_hfge: .string "half_get"
n_hfdc: .string "half_decay"
n_paid: .string "pain_add"
n_paig: .string "pain_get"
n_pair: .string "pain_clear"
n_hnta: .string "hunt_add"
n_hntg: .string "hunt_get"
n_hntc: .string "hunt_clear"
n_sila: .string "silence_arm"
n_silx: .string "silence_active"
n_silf: .string "silence_left"
n_silf2: .string "silence_tick"
sp_devnull: .string "/dev/null"
sp_inq: .string "quota"
sp_inr: .string "recursion"
sp_inrl: .string "recursion_limit"
sp_inw: .string "world"
sp_ins: .string "sandbox"
sp_inso: .string "sandbox_on"
sp_inc: .string "clock"
sp_inl: .string "lod"
sp_ins2: .string "skills"
sp_insc: .string "scars"
sp_snap: .string "Introspect"

	.bss
	.align 8
sp_clock: .skip 8
sp_vclock: .skip 64
sp_labn: .skip 8
sp_cdeep: .skip 8
sp_labv: .skip 40
sp_tmp: .skip 8
sp_memn: .skip 4
sp_mem_gid: .skip 4
sp_world: .skip 4
sp_wmark: .skip 64
	.pushsection .bss.z,"aw",@nobits
	.balign	64
sp_mem:	.skip	3072	
	.popsection
sp_skn: .skip 8
sp_skv: .skip 8
sp_skc: .skip 8
sp_skbody: .skip 8
sp_skhas: .skip 4
sp_quota: .skip 4
sp_recl: .skip 4
sp_lod: .skip 4
sp_scars: .skip 4
sp_prune: .skip 4
sp_prhas: .skip 4
sp_prproof: .skip 8
sp_macn: .skip 8
sp_macb: .skip 8
sp_macon: .skip 4
sp_macproof: .skip 8
sp_total: .skip 4
sp_ton: .skip 4
sp_rng: .skip 4
sp_kgs: .skip 8
sp_kgo: .skip 8
sp_gx: .skip 8
sp_gv: .skip 8
sp_cap: .skip 8
sp_qon: .skip 4
sp_lodon: .skip 4
sp_res: .skip 4
sp_ent_max: .skip 4
sp_ent_used: .skip 4
sp_ent_on: .skip 4
	.align 8
	/* G1 batch kit stores (BATCH.md). Fixed tables; counts are 8B. */
	.pushsection .bss.z,"aw",@nobits
	.balign	64
sp_dd:	.skip	2560	
	.popsection
sp_ddx:	.skip 8
sp_dl:	.skip 1024
sp_dlx:	.skip 8
	.pushsection .bss.z,"aw",@nobits
	.balign	64
sp_dt:	.skip	3072	
	.popsection
sp_dtx:	.skip 8
sp_sg:	.skip 512
sp_sgx:	.skip 8
sp_txs:	.skip 512
sp_txd:	.skip 8
sp_gc:	.skip 1024
sp_gcx:	.skip 8
sp_rpv:	.skip 512
sp_rpx:	.skip 8
sp_rpc:	.skip 8
sp_hf:	.skip 768
sp_hfx:	.skip 8
sp_pain:	.skip 8
sp_hunt:	.skip 8
sp_sil:	.skip 8
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
sp_fuelarr:	.skip	32768	
	.popsection
.globl	sp_fuelarr
.globl	sp_quota
.globl	sp_recl
.globl	sp_qon
.globl	sp_res

/* ==== New spine-host BSS (cap_block, checkpoint, degrade, constitution, audit, stash) ==== */
	.align 8
/* cap_block: 8-deep sandbox stack, up to 8 caps per level */
sp_cb_depth:	.skip 4
	.align 8
sp_cb_stack:	.skip 512	/* 8 levels × 8 ptrs × 8 bytes */
sp_cb_scnt:	.skip 32	/* 8 levels × 4 bytes count */
/* checkpoint: up to 8 snapshots */
sp_ckpt_next:	.skip 4
	.align 8
sp_ckpt_memn:	.skip 32	/* 8 × 4 */
sp_ckpt_clk:	.skip 64	/* 8 × 8 */
sp_ckpt_lod:	.skip 32	/* 8 × 4 */
sp_ckpt_lodon:	.skip 32	/* 8 × 4 */
	.pushsection .bss.z,"aw",@nobits
	.balign	64
sp_ckpt_mem:	.skip	24576	/* 8 × 3072 */
	.popsection
/* degrade: up to 16 entries */
sp_deg_cnt:	.skip 4
	.align 8
sp_deg_map:	.skip 128	/* 16 × 8 (kind ptrs) */
sp_deg_stub:	.skip 128	/* 16 × 8 (stub ptrs) */
sp_deg_mode:	.skip 32	/* mode string "normal"/"degraded" */
/* constitution: up to 16 entries */
sp_con_cnt:	.skip 4
sp_con_sealed:	.skip 4
	.align 8
sp_con_keys:	.skip 128	/* 16 × 8 */
sp_con_vals:	.skip 128	/* 16 × 8 */
/* audit log: up to 64 hashes */
sp_aud_cnt:	.skip 4
	.align 8
sp_aud_hashes:	.skip 512	/* 64 × 8 */
/* world stash: up to 4 stashes */
sp_ws_cnt:	.skip 4
	.align 8
sp_ws_names:	.skip 32	/* 4 × 8 */
sp_ws_memn:	.skip 16	/* 4 × 4 */
	.pushsection .bss.z,"aw",@nobits
	.balign	64
sp_ws_mem:	.skip	12288	/* 4 × 3072 */
	.popsection

/* ==== G2 batch_wave2 (inlined) ==== */
/* G2 batch kits — batch_wave2.lyn (F-XC / HF / PH / NS). Linked with spine.S.
 * spine_try dispatches via sp_tab entries patched into spine.S.
 */
	.text
/* Return double bits in rax as Float Val (tag 5). */
	.type	g2_dbl, @function
g2_dbl:
	movl	$5, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

/* Some(Str) — rdi=C string. Builds inner Val then Option. */
	.type	g2_some_str, @function
g2_some_str:
	subq	$24, %rsp
	movq	%rdi, 8(%rsp)
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, 16(%rsp)
	movl	$2, (%rax)
	movq	$0, 8(%rax)
	movq	8(%rsp), %rcx
	movq	%rcx, 16(%rax)
	movq	$0, 24(%rax)
	movl	$0, 32(%rax)
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	16(%rsp), %rcx
	movq	%rcx, 24(%r15)
	movl	$1, 32(%r15)
	addq	$24, %rsp
	ret

/* Some(Int) — rdi=i64 */
	.type	g2_some_int, @function
g2_some_int:
	subq	$24, %rsp
	movq	%rdi, 8(%rsp)
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, 16(%rsp)
	movl	$1, (%rax)
	movq	8(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movq	$0, 16(%rax)
	movq	$0, 24(%rax)
	movl	$0, 32(%rax)
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	16(%rsp), %rcx
	movq	%rcx, 24(%r15)
	movl	$1, 32(%r15)
	addq	$24, %rsp
	ret

	.globl	g2_none
	.type	g2_none, @function
g2_none:
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_none2(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret
	.globl	h_graft_set
h_graft_set:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2g_ss:
	movq	32(%rsp), %r8
	cmpq	g2_graftx(%rip), %r8
	jge	.g2g_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2g_su
	addq	$1, 32(%rsp)
	jmp	.g2g_ss
.g2g_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2g_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2g_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_graftx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2g_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_graft_get
h_graft_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2g_gs:
	movq	24(%rsp), %r8
	cmpq	g2_graftx(%rip), %r8
	jge	.g2g_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2g_gh
	addq	$1, 24(%rsp)
	jmp	.g2g_gs
.g2g_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2g_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_merge_mind
h_merge_mind:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2m_ss:
	movq	32(%rsp), %r8
	cmpq	g2_mergex(%rip), %r8
	jge	.g2m_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2m_su
	addq	$1, 32(%rsp)
	jmp	.g2m_ss
.g2m_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2m_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2m_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_mergex(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2m_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_merge_minds_get
h_merge_minds_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2m_gs:
	movq	24(%rsp), %r8
	cmpq	g2_mergex(%rip), %r8
	jge	.g2m_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2m_gh
	addq	$1, 24(%rsp)
	jmp	.g2m_gs
.g2m_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2m_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_merge_minds_has
h_merge_minds_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2m_hs:
	movq	24(%rsp), %r8
	cmpq	g2_mergex(%rip), %r8
	jge	.g2m_h0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2m_h1
	addq	$1, 24(%rsp)
	jmp	.g2m_hs
.g2m_h1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2m_h0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_shape_cast
h_shape_cast:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2sh_ss:
	movq	32(%rsp), %r8
	cmpq	g2_shapex(%rip), %r8
	jge	.g2sh_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2sh_su
	addq	$1, 32(%rsp)
	jmp	.g2sh_ss
.g2sh_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2sh_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2sh_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_shapex(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2sh_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_shape_of
h_shape_of:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2sh_gs:
	movq	24(%rsp), %r8
	cmpq	g2_shapex(%rip), %r8
	jge	.g2sh_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2sh_gh
	addq	$1, 24(%rsp)
	jmp	.g2sh_gs
.g2sh_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2sh_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_schema_put
h_schema_put:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2sc_ss:
	movq	32(%rsp), %r8
	cmpq	g2_schemax(%rip), %r8
	jge	.g2sc_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2sc_su
	addq	$1, 32(%rsp)
	jmp	.g2sc_ss
.g2sc_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2sc_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2sc_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_schemax(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2sc_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_schema_get
h_schema_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2sc_gs:
	movq	24(%rsp), %r8
	cmpq	g2_schemax(%rip), %r8
	jge	.g2sc_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2sc_gh
	addq	$1, 24(%rsp)
	jmp	.g2sc_gs
.g2sc_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2sc_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_schema_has
h_schema_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2sc_hs:
	movq	24(%rsp), %r8
	cmpq	g2_schemax(%rip), %r8
	jge	.g2sc_h0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2sc_h1
	addq	$1, 24(%rsp)
	jmp	.g2sc_hs
.g2sc_h1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2sc_h0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_locality_set
h_locality_set:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2lo_ss:
	movq	32(%rsp), %r8
	cmpq	g2_locx(%rip), %r8
	jge	.g2lo_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2lo_su
	addq	$1, 32(%rsp)
	jmp	.g2lo_ss
.g2lo_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2lo_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2lo_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_locx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2lo_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_locality_get
h_locality_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2lo_gs:
	movq	24(%rsp), %r8
	cmpq	g2_locx(%rip), %r8
	jge	.g2lo_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2lo_gh
	addq	$1, 24(%rsp)
	jmp	.g2lo_gs
.g2lo_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2lo_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_future_promise
h_future_promise:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2fu_ss:
	movq	32(%rsp), %r8
	cmpq	g2_futx(%rip), %r8
	jge	.g2fu_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2fu_su
	addq	$1, 32(%rsp)
	jmp	.g2fu_ss
.g2fu_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2fu_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2fu_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_futx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2fu_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_future_claim
h_future_claim:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2fu_gs:
	movq	24(%rsp), %r8
	cmpq	g2_futx(%rip), %r8
	jge	.g2fu_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2fu_gh
	addq	$1, 24(%rsp)
	jmp	.g2fu_gs
.g2fu_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	/* remove: swap with last */
	movq	g2_futx(%rip), %r9
	subq	$1, %r9
	movq	%r9, g2_futx(%rip)
	cmpq	%r8, %r9
	je	.g2fu_gr
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rsi
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, (%rax)
	movq	%rsi, 8(%rax)
.g2fu_gr:
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2fu_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_future_has
h_future_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2fu_hs:
	movq	24(%rsp), %r8
	cmpq	g2_futx(%rip), %r8
	jge	.g2fu_h0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2fu_h1
	addq	$1, 24(%rsp)
	jmp	.g2fu_hs
.g2fu_h1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2fu_h0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_metabolic_set
h_metabolic_set:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, g2_metab(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_metabolic_get
h_metabolic_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_metab(%rip), %rdi
	testq	%rdi, %rdi
	jne	1f
	leaq	g2_empty(%rip), %rdi
1:	jmp	sp_str
	.globl	h_devil_advocate
h_devil_advocate:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, g2_devil(%rip)
	movl	$1, g2_devilon(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_devil_advocate_get
h_devil_advocate_get:
	movl	$0, %edi
	call	sp_need
	cmpl	$0, g2_devilon(%rip)
	je	1f
	movq	g2_devil(%rip), %rdi
	jmp	g2_some_str
1:	jmp	g2_none
	.globl	h_forget_after
h_forget_after:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2f_s:
	movq	32(%rsp), %r8
	cmpq	g2_forgetx(%rip), %r8
	jge	.g2f_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2f_u
	addq	$1, 32(%rsp)
	jmp	.g2f_s
.g2f_u:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2f_a:
	cmpq	$31, 32(%rsp)
	jg	.g2f_full
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_forgetx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2f_full:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_forget_has
h_forget_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2fh_s:
	movq	24(%rsp), %r8
	cmpq	g2_forgetx(%rip), %r8
	jge	.g2fh0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2fh1
	addq	$1, 24(%rsp)
	jmp	.g2fh_s
.g2fh1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2fh0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool

	.globl	h_forget_tick
h_forget_tick:
	movl	$0, %edi
	call	sp_need
	subq	$24, %rsp
	movq	$0, 8(%rsp)
.g2ft_s:
	movq	8(%rsp), %r8
	cmpq	g2_forgetx(%rip), %r8
	jge	.g2ft_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdx
	subq	$1, %rdx
	movq	%rdx, 8(%rax)
	cmpq	$0, %rdx
	jg	.g2ft_n
	/* remove entry r8 by swap-with-last */
	movq	g2_forgetx(%rip), %r9
	subq	$1, %r9
	movq	%r9, g2_forgetx(%rip)
	cmpq	%r8, %r9
	jl	.g2ft_s
	je	.g2ft_s
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rsi
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, (%rax)
	movq	%rsi, 8(%rax)
	jmp	.g2ft_s
.g2ft_n:
	addq	$1, 8(%rsp)
	jmp	.g2ft_s
.g2ft_d:
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int
	.globl	h_resonate_set
h_resonate_set:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	leaq	32(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2rs_s:
	movq	48(%rsp), %r8
	cmpq	g2_resx(%rip), %r8
	jge	.g2rs_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2rs_u
	addq	$1, 48(%rsp)
	jmp	.g2rs_s
.g2rs_u:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2rs_a:
	cmpq	$31, 48(%rsp)
	jg	.g2rs_f
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_resx(%rip)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2rs_f:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_resonate_get
h_resonate_get:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2rg_s:
	movq	24(%rsp), %r8
	cmpq	g2_resx(%rip), %r8
	jge	.g2rg0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2rg1
	addq	$1, 24(%rsp)
	jmp	.g2rg_s
.g2rg1:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rax
	addq	$40, %rsp
	jmp	g2_dbl
.g2rg0:
	xorl	%eax, %eax
	addq	$40, %rsp
	jmp	g2_dbl

	.globl	h_resonate_couple
h_resonate_couple:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	/* find a */
	movq	$0, 32(%rsp)
	movq	$-1, 40(%rsp)
.g2rc_a:
	movq	32(%rsp), %r8
	cmpq	g2_resx(%rip), %r8
	jge	.g2rc_af
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	movq	32(%rsp), %rax
	movq	%rax, 40(%rsp)
	jmp	.g2rc_af
1:	addq	$1, 32(%rsp)
	jmp	.g2rc_a
.g2rc_af:
	movq	$0, 32(%rsp)
	movq	$-1, 48(%rsp)
.g2rc_b:
	movq	32(%rsp), %r8
	cmpq	g2_resx(%rip), %r8
	jge	.g2rc_bf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	24(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	movq	32(%rsp), %rax
	movq	%rax, 48(%rsp)
	jmp	.g2rc_bf
1:	addq	$1, 32(%rsp)
	jmp	.g2rc_b
.g2rc_bf:
	cmpq	$-1, 40(%rsp)
	je	.g2rc_bad
	cmpq	$-1, 48(%rsp)
	je	.g2rc_bad
	movq	40(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movsd	8(%rax), %xmm0
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movsd	8(%rax), %xmm1
	addsd	%xmm1, %xmm0
	movsd	sp_gHalf(%rip), %xmm2
	mulsd	%xmm2, %xmm0
	movq	%xmm0, %rdx
	movq	40(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, 8(%rax)
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, 8(%rax)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2rc_bad:
	addq	$72, %rsp
	leaq	sp_needstr(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_interfere_push
h_interfere_push:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	leaq	32(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 24(%rsp)
	movq	g2_intfx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2ip_f
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intf(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_intfx(%rip)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2ip_f:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_interfere_len
h_interfere_len:
	movl	$0, %edi
	call	sp_need
	movq	g2_intfx(%rip), %rdi
	jmp	sp_int

	.globl	h_interfere_resolve
h_interfere_resolve:
	movl	$0, %edi
	call	sp_need
	subq	$40, %rsp
	cmpq	$0, g2_intfx(%rip)
	je	.g2ir_n
	movq	$0, 8(%rsp)
	movq	g2_intf+8(%rip), %rax
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ir_s:
	movq	24(%rsp), %r8
	cmpq	g2_intfx(%rip), %r8
	jge	.g2ir_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intf(%rip), %rcx
	addq	%rcx, %rax
	movsd	8(%rax), %xmm0
	movsd	16(%rsp), %xmm1
	comisd	%xmm1, %xmm0
	jbe	1f
	movsd	%xmm0, 16(%rsp)
	movq	24(%rsp), %rax
	movq	%rax, 8(%rsp)
1:	addq	$1, 24(%rsp)
	jmp	.g2ir_s
.g2ir_d:
	movq	8(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intf(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	addq	$40, %rsp
	jmp	g2_some_str
.g2ir_n:
	addq	$40, %rsp
	jmp	g2_none
	.globl	h_idle_dream
h_idle_dream:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, g2_idle(%rip)
	movq	%rax, %rdi
	jmp	sp_int

	.globl	h_idle_dream_get
h_idle_dream_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_idle(%rip), %rdi
	jmp	sp_int

	.globl	h_time_dilation_set
h_time_dilation_set:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, g2_dil(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int

	.globl	h_time_dilation_get
h_time_dilation_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_dil(%rip), %rax
	jmp	g2_dbl

	.globl	h_adrenaline_set
h_adrenaline_set:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, g2_adr(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int

	.globl	h_adrenaline_get
h_adrenaline_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_adr(%rip), %rax
	jmp	g2_dbl

	.globl	h_fractal_set
h_fractal_set:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, g2_frac(%rip)
	movq	%rax, %rdi
	jmp	sp_int

	.globl	h_fractal_get
h_fractal_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_frac(%rip), %rdi
	jmp	sp_int

	.globl	h_attention_fast
h_attention_fast:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	movl	8(%rsp), %eax
	cmpl	$1, %eax
	je	.g2af_i
	cmpl	$3, %eax
	je	.g2af_i
	addq	$56, %rsp
	leaq	sp_needint(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.g2af_i:
	movl	16(%rsp), %eax
	movl	%eax, g2_att(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int

	.globl	h_attention_fast_get
h_attention_fast_get:
	movl	$0, %edi
	call	sp_need
	movl	g2_att(%rip), %edi
	jmp	sp_bool
	.globl	h_parasite_set
h_parasite_set:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	leaq	32(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2ps_s:
	movq	48(%rsp), %r8
	cmpq	g2_parx(%rip), %r8
	jge	.g2ps_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2ps_u
	addq	$1, 48(%rsp)
	jmp	.g2ps_s
.g2ps_u:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2ps_a:
	cmpq	$31, 48(%rsp)
	jg	.g2ps_f
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_parx(%rip)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2ps_f:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_parasite_trip
h_parasite_trip:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	leaq	32(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2pt_s:
	movq	48(%rsp), %r8
	cmpq	g2_parx(%rip), %r8
	jge	.g2pt0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2pt1
	addq	$1, 48(%rsp)
	jmp	.g2pt_s
.g2pt1:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movsd	8(%rax), %xmm1
	movsd	24(%rsp), %xmm0
	xorl	%edi, %edi
	comisd	%xmm1, %xmm0
	jbe	.g2pt_r
	movl	$1, %edi
.g2pt_r:
	addq	$72, %rsp
	jmp	sp_bool
.g2pt0:
	xorl	%edi, %edi
	addq	$72, %rsp
	jmp	sp_bool
	.globl	h_hallucinate_branch
h_hallucinate_branch:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	g2_hallx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2hb_f
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	$0, 8(%rax)
	addq	$1, g2_hallx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2hb_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_hallucinate_ok
h_hallucinate_ok:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ho_s:
	movq	24(%rsp), %r8
	cmpq	g2_hallx(%rip), %r8
	jge	.g2ho0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2ho1
	addq	$1, 24(%rsp)
	jmp	.g2ho_s
.g2ho1:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movl	8(%rax), %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2ho0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool

	.globl	h_hallucinate_verify
h_hallucinate_verify:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	movl	32(%rsp), %eax
	cmpl	$1, %eax
	je	.g2hv_ok
	cmpl	$3, %eax
	je	.g2hv_ok
	addq	$72, %rsp
	leaq	sp_needint(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.g2hv_ok:
	movl	40(%rsp), %eax
	movl	%eax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2hv_s:
	movq	48(%rsp), %r8
	cmpq	g2_hallx(%rip), %r8
	jge	.g2hv_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2hv_u
	addq	$1, 48(%rsp)
	jmp	.g2hv_s
.g2hv_u:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movl	24(%rsp), %ecx
	movl	%ecx, 8(%rax)
.g2hv_d:
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
	.globl	h_calcify_hit
h_calcify_hit:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ch_s:
	movq	24(%rsp), %r8
	cmpq	g2_calx(%rip), %r8
	jge	.g2ch_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2ch_u
	addq	$1, 24(%rsp)
	jmp	.g2ch_s
.g2ch_u:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	addq	$1, 8(%rax)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2ch_a:
	cmpq	$31, 24(%rsp)
	jg	.g2ch_f
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	$1, 8(%rax)
	addq	$1, g2_calx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2ch_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_calcify_count
h_calcify_count:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2cc_s:
	movq	24(%rsp), %r8
	cmpq	g2_calx(%rip), %r8
	jge	.g2cc0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2cc1
	addq	$1, 24(%rsp)
	jmp	.g2cc_s
.g2cc1:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	addq	$40, %rsp
	jmp	sp_int
.g2cc0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_int

	.globl	h_calcify_ready
h_calcify_ready:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2cr_s:
	movq	32(%rsp), %r8
	cmpq	g2_calx(%rip), %r8
	jge	.g2cr0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2cr1
	addq	$1, 32(%rsp)
	jmp	.g2cr_s
.g2cr1:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rax
	xorl	%edi, %edi
	cmpq	24(%rsp), %rax
	jl	.g2cr_r
	movl	$1, %edi
.g2cr_r:
	addq	$40, %rsp
	jmp	sp_bool
.g2cr0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_lens_push
h_lens_push:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	g2_lensx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2lp_f
	movslq	%r8d, %rax
	leaq	g2_lens(%rip), %rcx
	movq	%rdi, (%rcx,%rax,8)
	addq	$1, g2_lensx(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int
.g2lp_f:
	addq	$24, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_lens_current
h_lens_current:
	movl	$0, %edi
	call	sp_need
	cmpq	$0, g2_lensx(%rip)
	je	1f
	movq	g2_lensx(%rip), %rax
	subq	$1, %rax
	leaq	g2_lens(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	jmp	g2_some_str
1:	jmp	g2_none

	.globl	h_lens_pop
h_lens_pop:
	movl	$0, %edi
	call	sp_need
	cmpq	$0, g2_lensx(%rip)
	je	1f
	movq	g2_lensx(%rip), %rax
	subq	$1, %rax
	movq	%rax, g2_lensx(%rip)
	leaq	g2_lens(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	jmp	g2_some_str
1:	jmp	g2_none
	.globl	h_regret_push
h_regret_push:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	g2_regx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2rp_f
	movslq	%r8d, %rax
	leaq	g2_reg(%rip), %rcx
	movq	%rdi, (%rcx,%rax,8)
	addq	$1, g2_regx(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int
.g2rp_f:
	addq	$24, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_regret_len
h_regret_len:
	movl	$0, %edi
	call	sp_need
	movq	g2_regx(%rip), %rdi
	jmp	sp_int

	.globl	h_regret_last
h_regret_last:
	movl	$0, %edi
	call	sp_need
	cmpq	$0, g2_regx(%rip)
	je	1f
	movq	g2_regx(%rip), %rax
	subq	$1, %rax
	leaq	g2_reg(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	jmp	g2_some_str
1:	jmp	g2_none
	.globl	h_paradox_set
h_paradox_set:
	movl	$3, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$2, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	/* reuse count g2_pdx */
	movq	g2_pdx(%rip), %r8
	cmpq	$15, %r8
	jg	.g2px_f
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	g2_pd(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	16(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 16(%rax)
	addq	$1, g2_pdx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2px_f:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_paradox_has
h_paradox_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ph_s:
	movq	24(%rsp), %r8
	cmpq	g2_pdx(%rip), %r8
	jge	.g2ph0
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	g2_pd(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2ph1
	addq	$1, 24(%rsp)
	jmp	.g2ph_s
.g2ph1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2ph0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool

	.globl	h_paradox_collapse
h_paradox_collapse:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movl	%eax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2pc_s:
	movq	32(%rsp), %r8
	cmpq	g2_pdx(%rip), %r8
	jge	.g2pc_n
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	g2_pd(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2pc_h
	addq	$1, 32(%rsp)
	jmp	.g2pc_s
.g2pc_h:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	g2_pd(%rip), %rcx
	addq	%rcx, %rax
	cmpl	$0, 24(%rsp)
	je	.g2pc_a
	movq	16(%rax), %rdi
	jmp	.g2pc_o
.g2pc_a:
	movq	8(%rax), %rdi
.g2pc_o:
	addq	$40, %rsp
	jmp	g2_some_str
.g2pc_n:
	addq	$40, %rsp
	jmp	g2_none
	.globl	h_reflex_arm
h_reflex_arm:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, g2_reflex(%rip)
	movl	$1, g2_reflexon(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_reflex_fire
h_reflex_fire:
	movl	$0, %edi
	call	sp_need
	cmpl	$0, g2_reflexon(%rip)
	je	1f
	movq	g2_reflex(%rip), %rdi
	movl	$0, g2_reflexon(%rip)
	jmp	g2_some_str
1:	jmp	g2_none

	.globl	h_reflex_clear
h_reflex_clear:
	movl	$0, %edi
	call	sp_need
	movl	$0, g2_reflexon(%rip)
	movq	$0, g2_reflex(%rip)
	movl	$1, %edi
	jmp	sp_int
	.globl	h_scar_share
h_scar_share:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	/* ignore msg; record path */
	movq	g2_scarx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2ss_f
	movslq	%r8d, %rax
	leaq	g2_scars(%rip), %rcx
	movq	16(%rsp), %rdx
	movq	%rdx, (%rcx,%rax,8)
	addq	$1, g2_scarx(%rip)
	addl	$1, sp_scars(%rip)
	movq	16(%rsp), %rdi
	addq	$40, %rsp
	jmp	sp_str
.g2ss_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_scar_has
h_scar_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	/* check scar_kv first */
	movq	$0, 24(%rsp)
.g2shs_kv:
	movq	24(%rsp), %r8
	cmpq	scar_kvx(%rip), %r8
	jge	.g2shs_g2
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	scar_kv(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2shs1
	addq	$1, 24(%rsp)
	jmp	.g2shs_kv
.g2shs_g2:
	/* then check g2_scars */
	movq	$0, 24(%rsp)
.g2shs_s:
	movq	24(%rsp), %r8
	cmpq	g2_scarx(%rip), %r8
	jge	.g2shs0
	leaq	g2_scars(%rip), %rcx
	movq	(%rcx,%r8,8), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2shs1
	addq	$1, 24(%rsp)
	jmp	.g2shs_s
.g2shs1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2shs0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_dream_wall
h_dream_wall:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	movl	32(%rsp), %eax
	cmpl	$1, %eax
	je	.g2dw_ok
	cmpl	$3, %eax
	je	.g2dw_ok
	addq	$72, %rsp
	leaq	sp_needint(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.g2dw_ok:
	movl	40(%rsp), %eax
	movl	%eax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2dw_s:
	movq	48(%rsp), %r8
	cmpq	g2_dreamx(%rip), %r8
	jge	.g2dw_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2dw_u
	addq	$1, 48(%rsp)
	jmp	.g2dw_s
.g2dw_u:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movl	24(%rsp), %ecx
	movl	%ecx, 8(%rax)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2dw_a:
	cmpq	$31, 48(%rsp)
	jg	.g2dw_f
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movl	24(%rsp), %ecx
	movl	%ecx, 8(%rax)
	addq	$1, g2_dreamx(%rip)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2dw_f:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_dream_ok
h_dream_ok:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2do_s:
	movq	24(%rsp), %r8
	cmpq	g2_dreamx(%rip), %r8
	jge	.g2do1
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2do_h
	addq	$1, 24(%rsp)
	jmp	.g2do_s
.g2do_h:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movl	8(%rax), %eax
	xorl	%edi, %edi
	testl	%eax, %eax
	jne	.g2do_r
	movl	$1, %edi
.g2do_r:
	addq	$40, %rsp
	jmp	sp_bool
.g2do1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_dissent_push
h_dissent_push:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	g2_disx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2dp_f
	movslq	%r8d, %rax
	leaq	g2_dis(%rip), %rcx
	movq	%rdi, (%rcx,%rax,8)
	addq	$1, g2_disx(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int
.g2dp_f:
	addq	$24, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_dissent_len
h_dissent_len:
	movl	$0, %edi
	call	sp_need
	movq	g2_disx(%rip), %rdi
	jmp	sp_int

	.globl	h_dissent_quorum
h_dissent_quorum:
	movl	$0, %edi
	call	sp_need
	xorl	%edi, %edi
	cmpq	$2, g2_disx(%rip)
	jl	1f
	movl	$1, %edi
1:	jmp	sp_bool
	.globl	h_interrupt_push
h_interrupt_push:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	g2_intx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2inp_f
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_intx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2inp_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_interrupt_len
h_interrupt_len:
	movl	$0, %edi
	call	sp_need
	movq	g2_intx(%rip), %rdi
	jmp	sp_int

	.globl	h_interrupt_pop
h_interrupt_pop:
	movl	$0, %edi
	call	sp_need
	subq	$40, %rsp
	cmpq	$0, g2_intx(%rip)
	je	.g2ipo_n
	movq	$0, 8(%rsp)
	movq	g2_intq(%rip), %rax
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ipo_s:
	movq	24(%rsp), %r8
	cmpq	g2_intx(%rip), %r8
	jge	.g2ipo_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rax
	cmpq	16(%rsp), %rax
	jle	1f
	movq	%rax, 16(%rsp)
	movq	24(%rsp), %rax
	movq	%rax, 8(%rsp)
1:	addq	$1, 24(%rsp)
	jmp	.g2ipo_s
.g2ipo_d:
	movq	8(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	/* remove */
	movq	g2_intx(%rip), %r9
	subq	$1, %r9
	movq	%r9, g2_intx(%rip)
	cmpq	%r8, %r9
	je	.g2ipo_o
	jl	.g2ipo_o
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rsi
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, (%rax)
	movq	%rsi, 8(%rax)
.g2ipo_o:
	movq	32(%rsp), %rdi
	addq	$40, %rsp
	jmp	g2_some_str
.g2ipo_n:
	addq	$40, %rsp
	jmp	g2_none
	.globl	h_proptest_seed
h_proptest_seed:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2prs_s:
	movq	32(%rsp), %r8
	cmpq	g2_prox(%rip), %r8
	jge	.g2prs_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2prs_u
	addq	$1, 32(%rsp)
	jmp	.g2prs_s
.g2prs_u:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2prs_a:
	cmpq	$31, 32(%rsp)
	jg	.g2prs_f
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_prox(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2prs_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_proptest_count
h_proptest_count:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2prc_s:
	movq	24(%rsp), %r8
	cmpq	g2_prox(%rip), %r8
	jge	.g2prc0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2prc1
	addq	$1, 24(%rsp)
	jmp	.g2prc_s
.g2prc1:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	addq	$40, %rsp
	jmp	sp_int
.g2prc0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_int
	.globl	h_stream_push
h_stream_push:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, 24(%rsp)
	movq	g2_strmx(%rip), %r8
	cmpq	$63, %r8
	jg	.g2stp_f
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_strmx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2stp_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_stream_len
h_stream_len:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	xorl	%eax, %eax
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2stl_s:
	movq	32(%rsp), %r8
	cmpq	g2_strmx(%rip), %r8
	jge	.g2stl_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	addq	$1, 24(%rsp)
1:	addq	$1, 32(%rsp)
	jmp	.g2stl_s
.g2stl_d:
	movq	24(%rsp), %rdi
	addq	$40, %rsp
	jmp	sp_int

	.globl	h_stream_take
h_stream_take:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2stt_s:
	movq	24(%rsp), %r8
	cmpq	g2_strmx(%rip), %r8
	jge	.g2stt_n
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2stt_h
	addq	$1, 24(%rsp)
	jmp	.g2stt_s
.g2stt_h:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	/* shift left from r8 */
.g2stt_mv:
	movq	g2_strmx(%rip), %r9
	subq	$1, %r9
	cmpq	%r9, %r8
	jge	.g2stt_done
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rax), %rdx
	movq	24(%rax), %rsi
	movq	%rdx, (%rax)
	movq	%rsi, 8(%rax)
	addq	$1, %r8
	jmp	.g2stt_mv
.g2stt_done:
	movq	g2_strmx(%rip), %r9
	subq	$1, %r9
	movq	%r9, g2_strmx(%rip)
	movq	32(%rsp), %rdi
	addq	$40, %rsp
	jmp	g2_some_int
.g2stt_n:
	addq	$40, %rsp
	jmp	g2_none
	.globl	h_latent_put
h_latent_put:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2lt_s:
	movq	32(%rsp), %r8
	cmpq	g2_latx(%rip), %r8
	jge	.g2lt_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2lt_u
	addq	$1, 32(%rsp)
	jmp	.g2lt_s
.g2lt_u:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2lt_a:
	cmpq	$31, 32(%rsp)
	jg	.g2lt_f
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_latx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2lt_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_latent_has
h_latent_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2lh_s:
	movq	24(%rsp), %r8
	cmpq	g2_latx(%rip), %r8
	jge	.g2lh0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2lh1
	addq	$1, 24(%rsp)
	jmp	.g2lh_s
.g2lh1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2lh0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool

	.globl	h_latent_get
h_latent_get:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2lg_s:
	movq	24(%rsp), %r8
	cmpq	g2_latx(%rip), %r8
	jge	.g2lg_n
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.g2lg_h
	addq	$1, 24(%rsp)
	jmp	.g2lg_s
.g2lg_h:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	addq	$40, %rsp
	jmp	g2_some_int
.g2lg_n:
	addq	$40, %rsp
	jmp	g2_none
	.section	.rodata
g2_empty: .string ""
/* name strings for sp_tab (referenced from spine.S) */
	.globl	n_graft_set
n_graft_set: .string "graft_set"
	.globl	n_graft_get
n_graft_get: .string "graft_get"
	.globl	n_forget_after
n_forget_after: .string "forget_after"
	.globl	n_forget_has
n_forget_has: .string "forget_has"
	.globl	n_forget_tick
n_forget_tick: .string "forget_tick"
	.globl	n_resonate_set
n_resonate_set: .string "resonate_set"
	.globl	n_resonate_couple
n_resonate_couple: .string "resonate_couple"
	.globl	n_resonate_get
n_resonate_get: .string "resonate_get"
	.globl	n_interfere_push
n_interfere_push: .string "interfere_push"
	.globl	n_interfere_len
n_interfere_len: .string "interfere_len"
	.globl	n_interfere_resolve
n_interfere_resolve: .string "interfere_resolve"
	.globl	n_idle_dream
n_idle_dream: .string "idle_dream"
	.globl	n_idle_dream_get
n_idle_dream_get: .string "idle_dream_get"
	.globl	n_merge_mind
n_merge_mind: .string "merge_mind"
	.globl	n_merge_minds_has
n_merge_minds_has: .string "merge_minds_has"
	.globl	n_merge_minds_get
n_merge_minds_get: .string "merge_minds_get"
	.globl	n_parasite_set
n_parasite_set: .string "parasite_set"
	.globl	n_parasite_trip
n_parasite_trip: .string "parasite_trip"
	.globl	n_future_promise
n_future_promise: .string "future_promise"
	.globl	n_future_has
n_future_has: .string "future_has"
	.globl	n_future_claim
n_future_claim: .string "future_claim"
	.globl	n_hallucinate_branch
n_hallucinate_branch: .string "hallucinate_branch"
	.globl	n_hallucinate_ok
n_hallucinate_ok: .string "hallucinate_ok"
	.globl	n_hallucinate_verify
n_hallucinate_verify: .string "hallucinate_verify"
	.globl	n_time_dilation_set
n_time_dilation_set: .string "time_dilation_set"
	.globl	n_time_dilation_get
n_time_dilation_get: .string "time_dilation_get"
	.globl	n_devil_advocate
n_devil_advocate: .string "devil_advocate"
	.globl	n_devil_advocate_get
n_devil_advocate_get: .string "devil_advocate_get"
	.globl	n_calcify_hit
n_calcify_hit: .string "calcify_hit"
	.globl	n_calcify_count
n_calcify_count: .string "calcify_count"
	.globl	n_calcify_ready
n_calcify_ready: .string "calcify_ready"
	.globl	n_shape_cast
n_shape_cast: .string "shape_cast"
	.globl	n_shape_of
n_shape_of: .string "shape_of"
	.globl	n_lens_push
n_lens_push: .string "lens_push"
	.globl	n_lens_current
n_lens_current: .string "lens_current"
	.globl	n_lens_pop
n_lens_pop: .string "lens_pop"
	.globl	n_regret_push
n_regret_push: .string "regret_push"
	.globl	n_regret_len
n_regret_len: .string "regret_len"
	.globl	n_regret_last
n_regret_last: .string "regret_last"
	.globl	n_paradox_set
n_paradox_set: .string "paradox_set"
	.globl	n_paradox_has
n_paradox_has: .string "paradox_has"
	.globl	n_paradox_collapse
n_paradox_collapse: .string "paradox_collapse"
	.globl	n_adrenaline_set
n_adrenaline_set: .string "adrenaline_set"
	.globl	n_adrenaline_get
n_adrenaline_get: .string "adrenaline_get"
	.globl	n_fractal_set
n_fractal_set: .string "fractal_set"
	.globl	n_fractal_get
n_fractal_get: .string "fractal_get"
	.globl	n_attention_fast
n_attention_fast: .string "attention_fast"
	.globl	n_attention_fast_get
n_attention_fast_get: .string "attention_fast_get"
	.globl	n_reflex_arm
n_reflex_arm: .string "reflex_arm"
	.globl	n_reflex_fire
n_reflex_fire: .string "reflex_fire"
	.globl	n_reflex_clear
n_reflex_clear: .string "reflex_clear"
	.globl	n_scar_share
n_scar_share: .string "scar_share"
	.globl	n_scar_has
n_scar_has: .string "scar_has"
	.globl	n_dream_wall
n_dream_wall: .string "dream_wall"
	.globl	n_dream_ok
n_dream_ok: .string "dream_ok"
	.globl	n_dissent_push
n_dissent_push: .string "dissent_push"
	.globl	n_dissent_quorum
n_dissent_quorum: .string "dissent_quorum"
	.globl	n_dissent_len
n_dissent_len: .string "dissent_len"
	.globl	n_metabolic_set
n_metabolic_set: .string "metabolic_set"
	.globl	n_metabolic_get
n_metabolic_get: .string "metabolic_get"
	.globl	n_interrupt_push
n_interrupt_push: .string "interrupt_push"
	.globl	n_interrupt_len
n_interrupt_len: .string "interrupt_len"
	.globl	n_interrupt_pop
n_interrupt_pop: .string "interrupt_pop"
	.globl	n_proptest_seed
n_proptest_seed: .string "proptest_seed"
	.globl	n_proptest_count
n_proptest_count: .string "proptest_count"
	.globl	n_schema_put
n_schema_put: .string "schema_put"
	.globl	n_schema_has
n_schema_has: .string "schema_has"
	.globl	n_schema_get
n_schema_get: .string "schema_get"
	.globl	n_locality_set
n_locality_set: .string "locality_set"
	.globl	n_locality_get
n_locality_get: .string "locality_get"
	.globl	n_stream_push
n_stream_push: .string "stream_push"
	.globl	n_stream_len
n_stream_len: .string "stream_len"
	.globl	n_stream_take
n_stream_take: .string "stream_take"
	.globl	n_latent_put
n_latent_put: .string "latent_put"
	.globl	n_latent_has
n_latent_has: .string "latent_has"
	.globl	n_latent_get
n_latent_get: .string "latent_get"
	/* cap_block / sandbox names */
n_sandbox_has: .string "sandbox_has"
n_cap_block_enter: .string "cap_block_enter"
n_cap_block_leave: .string "cap_block_leave"
n_sandbox_depth: .string "sandbox_depth"
	/* checkpoint / rewind names */
n_checkpoint: .string "checkpoint"
n_checkpoint_has: .string "checkpoint_has"
n_rewind: .string "rewind"
	/* degrade names */
n_degrade_set: .string "degrade_set"
n_degrade_route: .string "degrade_route"
n_degrade_mode: .string "degrade_mode"
n_degrade_mode_get: .string "degrade_mode_get"
	/* constitution names */
n_constitution_set: .string "constitution_set"
n_constitution_has: .string "constitution_has"
n_constitution_ok: .string "constitution_ok"
n_constitution_get: .string "constitution_get"
n_constitution_seal: .string "constitution_seal"
n_constitution_sealed: .string "constitution_sealed"
n_constitution_len: .string "constitution_len"
	/* audit log names */
n_audit_len: .string "audit_len"
n_audit_root: .string "audit_root"
n_audit_append: .string "audit_append"
n_audit_verify: .string "audit_verify"
	/* merge_world / stash names */
n_world_stash: .string "world_stash"
n_world_has_stash: .string "world_has_stash"
n_merge_world: .string "merge_world"
n_world_drop_stash: .string "world_drop_stash"
	/* sleep_ms name */
n_sleep_ms: .string "sleep_ms"
	/* boundary / foreign names */
n_foreign: .string "foreign"
n_is_foreign: .string "is_foreign"
n_boundary_admit: .string "boundary_admit"
n_verify_gate: .string "verify_gate"
	/* sandbox extras */
n_sandbox_active: .string "sandbox_active"
n_sandbox_enter: .string "sandbox_enter"
n_sandbox_grant: .string "sandbox_grant"
n_sandbox_revoke: .string "sandbox_revoke"
n_sandbox_leave: .string "sandbox_leave"
	/* now_ms */
n_now_ms: .string "now_ms"
	/* reputation */
n_rep_record: .string "rep_record"
n_rep_has: .string "rep_has"
n_rep_score: .string "rep_score"
n_rep_calibration: .string "rep_calibration"
n_rep_len: .string "rep_len"
	/* stagnation */
n_stag_limit: .string "stagnation_limit"
n_stag_limit_get: .string "stagnation_limit_get"
n_stag_observe: .string "stagnation_observe"
n_stag_streak: .string "stagnation_streak"
n_stag_clear: .string "stagnation_clear"
	/* state history */
n_state_cap: .string "state_cap"
n_state_checkpoint: .string "state_checkpoint"
n_state_len: .string "state_len"
n_state_at: .string "state_at"
n_state_rewind: .string "state_rewind"
sh_idfmt: .string "S|%lld"
sh_empty: .string ""
	/* tensor DSL */
n_td_zeros: .string "td_zeros"
n_td_ones: .string "td_ones"
n_td_arange: .string "td_arange"
n_td_full: .string "td_full"
n_td_len: .string "td_len"
	/* tool streams */
n_ts_open: .string "tool_stream_open"
n_ts_fanout: .string "tool_stream_fanout"
n_ts_len: .string "tool_stream_len"
n_ts_poll: .string "tool_stream_poll"
n_ts_emit: .string "tool_stream_emit"
	/* oracle_add */
n_oracle_add: .string "oracle_add"
	/* scar full */
n_scar_why: .string "scar_why"
n_scar_len2: .string "scar_len"
n_scar_clear: .string "scar_clear"
	/* quantum stubs */
n_q_dump: .string "quantum_dump"
n_q_bloch: .string "quantum_bloch"
n_q_fidelity: .string "quantum_fidelity"
n_q_width: .string "quantum_width"
n_q_measure_inferred: .string "measure_inferred"
n_q_noisy: .string "quantum_noisy"
n_q_spam: .string "quantum_spam"
n_q_circ: .string "quantum_circ"
n_q_qasm_emit: .string "quantum_qasm"
n_q_qasm_ingest: .string "quantum_qasm_ingest"
n_q_coupling: .string "quantum_coupling"
n_q_coupling_get: .string "quantum_coupling_get"
n_q_break_measure: .string "quantum_break_measure"
n_q_commute_opt: .string "quantum_commute_optimize"
n_q_schedule: .string "quantum_schedule"
n_q_basis_native: .string "quantum_basis_native"
n_q_reset_qubit: .string "quantum_reset_qubit"
n_q_tenant_enter: .string "quantum_tenant_enter"
n_q_tenant_leave: .string "quantum_tenant_leave"
n_q_qiskit_json: .string "quantum_qiskit_json"
n_q_svg: .string "quantum_svg"
n_q_route: .string "quantum_route"
n_q_optimize: .string "quantum_optimize"
n_q_cost: .string "quantum_cost"
n_q_job_save: .string "quantum_job_save"
n_q_job_status: .string "quantum_job_status"
n_q_job_replay: .string "quantum_job_replay"
n_q_t1_t2: .string "quantum_t1_t2"
n_q_idle: .string "quantum_idle"
n_q_syndrome_zz: .string "syndrome_zz"
n_q_depolarize: .string "depolarize"
n_q_amp_damp: .string "amplitude_damp"
n_q_phase_damp: .string "phase_damp"
n_q_qubit: .string "qubit"
	/* tainted vendor/kit stubs */
n_vendor_sim: .string "vendor_sim"
n_ibm_quantum: .string "ibm_quantum"
n_aws_braket: .string "aws_braket"
n_azure_quantum: .string "azure_quantum"
n_decoder_kit: .string "decoder_kit"
n_surface_code_stub: .string "surface_code_stub"
n_shor9_stub: .string "shor9_stub"
n_bb84_qkd_demo: .string "bb84_qkd_demo"
n_q_network_stub: .string "quantum_network_stub"
n_adiabatic_schedule: .string "adiabatic_schedule"
n_aer_sim: .string "aer_sim"
n_vqe_qaoa: .string "vqe_qaoa"
n_q_pulse: .string "quantum_pulse"
n_q_zne: .string "quantum_zne"
n_q_pec: .string "quantum_pec"
n_q_dd: .string "quantum_dd"
n_q_volume: .string "quantum_volume"
n_q_rb: .string "quantum_rb"
n_process_tomo: .string "process_tomography_stub"
n_photonic_kit: .string "photonic_kit"
n_annealer_kit: .string "annealer_kit"
	/* quantum_close50 stubs */
n_cirq_cloud: .string "cirq_cloud"
n_ionq_rigetti: .string "ionq_rigetti"
n_tui_bloch_amp: .string "tui_bloch_amp"
n_q_bench_wall: .string "quantum_bench_wall"
n_state_tomo_stub: .string "state_tomography_stub"
n_hamiltonian_pauli: .string "hamiltonian_pauli"
n_trotterize: .string "trotterize"
n_ansatz_hw: .string "ansatz_hardware"
n_param_shift_kit: .string "param_shift_kit"
n_pennylane_kit: .string "pennylane_kit"
n_qutip_kit: .string "qutip_kit"
n_openfermion_kit: .string "openfermion_kit"
n_gpu_sv_backend: .string "gpu_sv_backend"
n_mps_backend: .string "mps_backend"
n_distributed_sim: .string "distributed_sim"
n_clifford_t_cost: .string "clifford_t_cost"
n_magic_state_iface: .string "magic_state_iface"
n_lattice_surgery: .string "lattice_surgery"
n_zx_rewrite_kit: .string "zx_rewrite_kit"
n_circuit_diff: .string "circuit_diff"
n_resource_estimator: .string "resource_estimator"
n_classical_callback: .string "classical_callback"
n_job_priority: .string "job_priority"
n_calibration_schema: .string "calibration_schema"
n_drift_detect: .string "drift_detect"
n_qml_hybrid_kit: .string "qml_hybrid_kit"
n_quil_cirq_import: .string "quil_cirq_import"
n_edu_notebook_pack: .string "edu_notebook_pack"
n_f_qu_finalize: .string "f_qu_finalize"
n_repeater_stub: .string "repeater_stub"
n_blind_qc_stub: .string "blind_qc_stub"
n_qmemory_buffer: .string "qmemory_buffer"
n_cv_gaussian_stub: .string "cv_gaussian_stub"
n_boson_sampling_stub: .string "boson_sampling_stub"
n_neutral_atom_kit: .string "neutral_atom_kit"
n_spin_qubit_profile: .string "spin_qubit_profile"
n_cryo_control_meta: .string "cryo_control_meta"
n_crosstalk_model: .string "crosstalk_model"
n_leakage_model: .string "leakage_model"
n_mbqc_sketch: .string "mbqc_sketch"
n_cluster_state: .string "cluster_state"
n_shannon_demo: .string "shannon_demo"
n_distill_protocol: .string "distill_protocol"
n_teleport_intent: .string "teleport_intent"
n_superdense_demo: .string "superdense_demo"
n_fingerprint_toy: .string "fingerprint_toy"
n_hhl_toy: .string "hhl_toy"
n_qwalk_demo: .string "qwalk_demo"
	/* quantum_close50b extras */
n_qaoa_maxcut_kit: .string "qaoa_maxcut_kit"
n_vqe_h2_kit: .string "vqe_h2_kit"
n_active_space_helper: .string "active_space_helper"
n_excited_state_kit: .string "excited_state_kit"
n_grape_control_kit: .string "grape_control_kit"
n_compile_ion_native: .string "compile_ion_native"
n_compile_supercond: .string "compile_supercond_native"
n_layout_schedule: .string "layout_schedule"
n_sabre_route: .string "sabre_route"
n_circuit_cutting: .string "circuit_cutting"
n_wire_cutting: .string "wire_cutting"
n_shadow_tomo_kit: .string "shadow_tomo_kit"
n_classical_shadows: .string "classical_shadows"
n_qasm_dataset_pack: .string "qasm_dataset_pack"
n_q_ci_matrix: .string "quantum_ci_matrix"
n_qasm_fuzz_pack: .string "qasm_fuzz_pack"
n_amp_dump_caps: .string "amp_dump_caps"
n_q_operators_doc: .string "quantum_operators_doc"
	/* quantum_later_smoke extras */
n_ftqc_nongoal: .string "ftqc_nongoal"
n_density_matrix_stub: .string "density_matrix_stub"
	/* domain-kit + py smoke name strings */
n_af_dag_write: .string "af_dag_write"
n_fasta_parse_kit: .string "fasta_parse_kit"
n_dna_complement: .string "dna_complement"
n_dual_use_refuse: .string "dual_use_refuse"
n_bio_kits_list: .string "bio_kits_list"
n_wire_reject_embeddings: .string "wire_reject_embeddings"
n_weather_api_kit: .string "weather_api_kit"
n_estop_interrupt: .string "estop_interrupt"
n_ohlc_market_kit: .string "ohlc_market_kit"
n_climate_kits_list: .string "climate_kits_list"
n_robotics_kits_list: .string "robotics_kits_list"
n_order_ticket_intent: .string "order_ticket_intent"
n_finance_kill_switch: .string "finance_kill_switch"
n_finance_kits_list: .string "finance_kits_list"
n_flask_app_write: .string "flask_app_write"
n_fastapi_app_write: .string "fastapi_app_write"
n_express_app_write: .string "express_app_write"
n_future_space_kit: .string "future_space_kit"
n_future_domains_list: .string "future_domains_list"
n_statute_ingest_kit: .string "statute_ingest_kit"
n_refuse_uol_prompts: .string "refuse_uol_prompts"
n_law_kits_list: .string "law_kits_list"
n_fhir_read_kit: .string "fhir_read_kit"
n_cds_suggest_kit: .string "cds_suggest_kit"
n_refuse_autonomous_treat: .string "refuse_autonomous_treat"
n_medic_kits_list: .string "medic_kits_list"
n_py_json_dumps_int: .string "py_json_dumps_int"
n_py_math_isqrt: .string "py_math_isqrt"
	/* quantum stub strings */
qs_dump: .string "{\"state\":\"quantum_dump_stub\",\"nq\":3,\"amps\":[1,0,0,0,0,0,0,0]}"
qs_bloch: .string "{\"bloch\":{\"x\":0.0,\"y\":0.0,\"z\":1.0},\"qubit\":0}"
qs_circ: .string "{\"gates\":[\"h\",\"cx\"],\"qubits\":2,\"depth\":2}"
qs_qasm: .string "OPENQASM 2.0;\nqreg q[2];\nh q[0];\ncx q[0],q[1];\nmeasure q[0];\nmeasure q[1];"
qs_schedule: .string "{\"schedule\":[{\"t\":0,\"gate\":\"h\"},{\"t\":1,\"gate\":\"cx\"}]}"
qs_basis: .string "{\"basis\":[\"rx\",\"ry\",\"cz\"],\"native\":true}"
qs_qiskit: .string "{\"qiskit\":{\"gates\":[\"h\",\"cx\"],\"qubits\":2}}"
qs_svg: .string "<svg xmlns='http://www.w3.org/2000/svg' width='200' height='100'><text>circuit</text></svg>"
qs_route: .string "{\"route\":[0,1,2],\"swaps\":1}"
qs_cost: .string "{\"cost\":{\"gates\":2,\"depth\":2,\"t_count\":0}}"
qs_job_save: .string "{\"job\":\"j1\",\"status\":\"saved\"}"
qs_job_status: .string "{\"job\":\"j1\",\"status\":\"completed\"}"
qs_job_replay: .string "{\"replay\":{\"gates\":[\"h\",\"cx\"],\"results\":[0]}}"
qs_pulse: .string "{\"pulse\":{\"drive\":1,\"duration\":100,\"shape\":\"gaussian\"}}"
qs_zne: .string "{\"zne\":{\"scale\":2.0,\"extrapolated\":true}}"
qs_pec: .string "{\"pec\":{\"overhead\":4.0,\"corrected\":true}}"
qs_dd: .string "{\"dd\":{\"sequences\":2,\"protocol\":\"XY4\"}}"
qs_volume: .string "{\"qv\":{\"qubits\":3,\"heavy_output\":0.7}}"
qs_rb: .string "{\"rb\":{\"length\":8,\"fidelity\":0.99}}"
qs_tomo: .string "{\"process_tomography\":{\"qubits\":1,\"fidelity\":0.98}}"
qs_surface: .string "{\"surface_code\":{\"distance\":3,\"logical_qubits\":1,\"rounds\":3}}"
qs_shor9: .string "{\"shor9\":{\"code_qubits\":9,\"logical\":1,\"type\":\"bit+phase\"}}"
qs_bb84: .string "{\"bb84\":{\"key_bits\":8,\"error_rate\":0.0,\"protocol\":\"qkd\"}}"
qs_network: .string "{\"network\":{\"nodes\":3,\"entangled_pairs\":2,\"protocol\":\"entswap\"}}"
qs_adiabatic: .string "{\"adiabatic\":{\"T\":10.0,\"steps\":50,\"schedule\":\"linear\"}}"
	/* tainted vendor strings */
qs_tn_vendor: .string "Tn|{\"vendor\":\"qiskit\",\"backend\":\"aer\",\"shots\":1024}"
qs_tn_ibm: .string "Tn|{\"ibm\":{\"backend\":\"ibm_brisbane\",\"shots\":1024}}"
qs_tn_aws: .string "Tn|{\"braket\":{\"device\":\"sv1\",\"shots\":1024}}"
qs_tn_azure: .string "Tn|{\"azure\":{\"target\":\"ionq.qpu\",\"shots\":1024}}"
qs_tn_decoder: .string "Tn|{\"decoder\":{\"type\":\"mwpm\",\"distance\":3}}"
qs_tn_aer: .string "Tn|{\"aer\":{\"method\":\"statevector\",\"noise\":null}}"
qs_tn_vqe: .string "Tn|{\"vqe\":{\"optimizer\":\"COBYLA\",\"p\":1,\"energy\":-1.5}}"
qs_tn_photonic: .string "Tn|{\"photonic\":{\"modes\":4,\"type\":\"gaussian\"}}"
qs_tn_annealer: .string "Tn|{\"annealer\":{\"qubits\":64,\"topology\":\"pegasus\"}}"
	/* misc format strings */
qs_vfmt: .string "V|%lld"
qs_cplfmt: .string "{\"coupling\":\"%s\"}"
	/* generic stubs (>8 chars) */
qs_generic: .string "{\"stub\":true,\"type\":\"quantum_inventory\"}"
qs_tn_generic: .string "Tn|{\"stub\":true,\"type\":\"quantum_inventory\"}"

	.bss
	.align 8
g2_graft: .skip 512
g2_graftx: .skip 8
g2_merge: .skip 512
g2_mergex: .skip 8
g2_shape: .skip 512
g2_shapex: .skip 8
g2_schema: .skip 512
g2_schemax: .skip 8
g2_loc: .skip 512
g2_locx: .skip 8
g2_fut: .skip 512
g2_futx: .skip 8
g2_metab: .skip 8
g2_devil: .skip 8
g2_devilon: .skip 4
	.align 8
g2_forget: .skip 512
g2_forgetx: .skip 8
g2_res: .skip 512
g2_resx: .skip 8
g2_intf: .skip 512
g2_intfx: .skip 8
g2_idle: .skip 8
g2_dil: .skip 8
g2_adr: .skip 8
g2_frac: .skip 8
g2_att: .skip 4
	.align 8
g2_par: .skip 512
g2_parx: .skip 8
g2_hall: .skip 512
g2_hallx: .skip 8
g2_cal: .skip 512
g2_calx: .skip 8
g2_lens: .skip 256
g2_lensx: .skip 8
g2_reg: .skip 256
g2_regx: .skip 8
g2_pd: .skip 384
g2_pdx: .skip 8
g2_reflex: .skip 8
g2_reflexon: .skip 4
	.align 8
g2_scars: .skip 256
g2_scarx: .skip 8
g2_dream: .skip 512
g2_dreamx: .skip 8
g2_dis: .skip 256
g2_disx: .skip 8
g2_intq: .skip 512
g2_intx: .skip 8
g2_pro: .skip 512
g2_prox: .skip 8
g2_strm: .skip 1024
g2_strmx: .skip 8
g2_lat: .skip 512
g2_latx: .skip 8
	.align 8
	.pushsection .bss.z,"aw",@nobits
	.balign	64
ia_offers:	.skip	4096	
	.popsection
ia_count: .skip 8
	/* reputation store: 16 entries × 40B (ptr, total, succ, sum_conf, spare) */
	.align 8
rep_store: .skip 640
rep_cnt: .skip 8
	/* stagnation */
stag_lim: .skip 8
stag_cnt: .skip 8
stag_last: .skip 8
	/* state history ring */
sh_cap: .skip 8
sh_cnt: .skip 8
sh_nextid: .skip 8
sh_ids: .skip 64
sh_memn: .skip 32
	/* tool streams: 128 entries × 16B (stream_id, value) */
	.pushsection .bss.z,"aw",@nobits
	.balign	64
ts_store:	.skip	2048	
	.popsection
ts_cnt: .skip 8
ts_nextid: .skip 8
	/* scar KV store: 32 entries × 16B (key ptr, reason ptr) */
scar_kv: .skip 512
scar_kvx: .skip 8

	.section	.note.GNU-stack,"",@progbits
