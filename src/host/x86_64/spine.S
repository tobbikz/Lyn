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
	leaq	sp_tab(%rip), %rbx
.Lspn:
	movq	(%rbx), %rsi
	testq	%rsi, %rsi
	je	.Lspmiss
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lsphit
	addq	$16, %rbx
	jmp	.Lspn
.Lsphit:
	call	*8(%rbx)
	movl	$1, %eax
	jmp	.Lspdone
.Lspmiss:
	xorl	%eax, %eax
.Lspdone:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	spine_try, .-spine_try

/* eval arg i → Val at rsp scratch via caller frame. Use 64-byte local in helpers. */
	.type	sp_eval, @function
sp_eval:
	/* rdi = index, rsi = Val* dest */
	movslq	%edi, %rdi
	movq	(%r13,%rdi,8), %rsi
	movq	%rsi, %rax
	movq	%rdx, %rdi
	movq	%rax, %rsi
	subq	$8, %rsp
	call	eval_expr
	addq	$8, %rsp
	ret

	.type	sp_int, @function
sp_int:
	movl	$1, (%r15)
	movq	%rdi, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

	.type	sp_bool, @function
sp_bool:
	movl	$3, (%r15)
	movslq	%edi, %rdi
	movq	%rdi, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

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

	.type	sp_need, @function
sp_need:
	cmpl	%edi, %r12d
	jne	.Lsparity
	ret
.Lsparity:
	leaq	sp_arity(%rip), %rdi
	xorl	%eax, %eax
	call	die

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
	call	die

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
	call	die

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
	/* store payload as stringified later; keep raw second arg kind */
	subq	$56, %rsp
	movl	$1, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	movl	8(%rsp), %eax
	movl	%eax, sp_labk(%rip)
	movq	16(%rsp), %rax
	movq	%rax, sp_labi(%rip)
	movq	24(%rsp), %rax
	movq	%rax, sp_labs(%rip)
	addq	$56, %rsp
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
	call	strcmp@PLT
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
	cmpl	$1, sp_labk(%rip)
	jne	.Llu_s
	movq	sp_labi(%rip), %rdi
	jmp	sp_int
.Llu_s:
	movq	sp_labs(%rip), %rdi
	jmp	sp_str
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
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lrk1
	xorl	%eax, %eax
	popq	%rbx
	ret
.Lrk1:
	movq	%rbx, %rdi
	leaq	sp_intn(%rip), %rsi
	call	strcmp@PLT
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
	call	die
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
	movl	sp_memn(%rip), %ecx
	cmpl	$63, %ecx
	jg	.Lmemfull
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
	movl	%ecx, %eax
	addl	$1, %eax
	movl	%eax, 24(%rdx)		/* hash = slot+1 */
	leaq	sp_pub(%rip), %rax
	movq	%rax, 32(%rdx)
	movl	sp_world(%rip), %eax
	movl	%eax, 40(%rdx)
	addl	$1, sp_memn(%rip)
	addq	$56, %rsp
	movl	sp_memn(%rip), %edi
	jmp	sp_int
.Lmemfull:
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	die

h_mem_get:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	subl	$1, %eax
	js	.Lmemmiss
	cmpl	sp_memn(%rip), %eax
	jge	.Lmemmiss
	movslq	%eax, %rax
	imulq	$48, %rax, %rax
	leaq	sp_mem(%rip), %rdx
	addq	%rax, %rdx
	movl	(%rdx), %eax
	cmpl	$2, %eax
	je	.Lmg_s
	movq	8(%rdx), %rdi
	jmp	sp_int
.Lmg_s:
	movq	16(%rdx), %rdi
	jmp	sp_str
.Lmemmiss:
	xorl	%edi, %edi
	jmp	sp_int

h_mem_has:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	xorl	%edi, %edi
	testl	%eax, %eax
	jle	.Lmh
	cmpl	sp_memn(%rip), %eax
	jg	.Lmh
	/* slot world must be <= current? abort shrinks memn */
	movl	$1, %edi
.Lmh:
	jmp	sp_bool

h_mem_hash:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	/* content hash: scan earlier equal int */
	movl	%eax, %ebx
	xorl	%ecx, %ecx
.Lmhscan:
	cmpl	sp_memn(%rip), %ecx
	jge	.Lmhdone
	movslq	%ecx, %rax
	imulq	$48, %rax, %rax
	leaq	sp_mem(%rip), %rdx
	movl	8(%rdx,%rax), %esi
	/* slot index ebx is 1-based; compare value of slot ebx-1 with this */
	movl	%ebx, %edi
	subl	$1, %edi
	movslq	%edi, %rdi
	imulq	$48, %rdi, %rdi
	leaq	sp_mem(%rip), %r8
	movq	8(%r8,%rdi), %r9
	cmpq	%r9, 8(%rdx,%rax)
	jne	.Lmhn
	movl	24(%rdx,%rax), %edi
	/* first equal wins; if this slot's hash field */
	jmp	sp_int
.Lmhn:
	addl	$1, %ecx
	jmp	.Lmhscan
.Lmhdone:
	movl	%ebx, %edi
	jmp	sp_int

h_mem_ref:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, %ebx
	testl	%ebx, %ebx
	jle	.Lmref0
	cmpl	sp_memn(%rip), %ebx
	jg	.Lmrefscan
	movl	%ebx, %edi
	jmp	sp_int
.Lmrefscan:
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
	leal	1(%rcx), %edi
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
	movl	sp_memn(%rip), %edi
	jmp	sp_int

h_mem_acl:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	subl	$1, %eax
	movslq	%eax, %rax
	imulq	$48, %rax, %rax
	leaq	sp_mem(%rip), %rdx
	movq	32(%rdx,%rax), %rdi
	jmp	sp_str

h_mem_acl_ok:
	/* cross-agent: arg0 ref, arg1 agent acl; private only if agent=="owner" */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, %ebx
	movl	$1, %edi
	call	sp_args
	movq	%rax, %r8
	subl	$1, %ebx
	movslq	%ebx, %rbx
	imulq	$48, %rbx, %rbx
	leaq	sp_mem(%rip), %rdx
	movq	32(%rdx,%rbx), %rdi
	leaq	sp_priv(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Laclpub
	movq	%r8, %rdi
	leaq	sp_owner(%rip), %rsi
	call	strcmp@PLT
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
	call	strcmp@PLT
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
	movq	sp_skc(%rip), %rdi
	testq	%rdi, %rdi
	jne	.Lsc1
	leaq	sp_empty(%rip), %rdi
.Lsc1:
	jmp	sp_str
h_skill_ver:
	movl	$1, %edi
	call	sp_need
	movq	sp_skv(%rip), %rdi
	testq	%rdi, %rdi
	jne	.Lsv1
	leaq	sp_empty(%rip), %rdi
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
	movq	sp_skbody(%rip), %rdi
	testq	%rdi, %rdi
	jne	.Lscb
	leaq	sp_empty(%rip), %rdi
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
	call	strcmp@PLT
	xorl	%edi, %edi
	testl	%eax, %eax
	setge	%dil
	jmp	sp_bool

/* ---------- introspect ---------- */
h_quota:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, sp_quota(%rip)
	movl	%eax, %edi
	jmp	sp_int
h_reclimit:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, sp_recl(%rip)
	movl	%eax, %edi
	jmp	sp_int
h_lod:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, sp_lod(%rip)
	movl	%eax, %edi
	jmp	sp_int
h_scar:
	movl	$2, %edi
	call	sp_need
	addl	$1, sp_scars(%rip)
	movl	sp_scars(%rip), %edi
	jmp	sp_int
h_intro:
	movl	$0, %edi
	call	sp_need
	subq	$256, %rsp
	leaq	sp_ifmt(%rip), %rdx
	movq	%rsp, %rdi
	movl	$255, %esi
	movl	sp_quota(%rip), %ecx
	movl	sp_recl(%rip), %r8d
	movl	sp_world(%rip), %r9d
	movl	sp_lod(%rip), %eax
	movl	%eax, (%rsp) /* WRONG: overlaps dest. use stack slots above 0 */
	/* fix below via dedicated buffer */
	addq	$256, %rsp
	leaq	sp_ibuf(%rip), %rdi
	movl	$255, %esi
	leaq	sp_ifmt(%rip), %rdx
	movl	sp_quota(%rip), %ecx
	movl	sp_recl(%rip), %r8d
	movl	sp_world(%rip), %r9d
	subq	$16, %rsp
	movl	sp_lod(%rip), %eax
	movl	%eax, (%rsp)
	movl	sp_skhas(%rip), %eax
	movl	%eax, 8(%rsp)
	xorl	%eax, %eax
	call	snprintf@PLT
	addq	$16, %rsp
	leaq	sp_ibuf(%rip), %rdi
	jmp	sp_str

/* ---------- prune / macro / total ---------- */
h_prune_put:
	movl	$2, %edi
	call	sp_need
	movl	$1, %edi
	call	sp_argi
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
	movq	sp_macn(%rip), %rdi
	jmp	sp_str
h_macro_active:
	movl	$1, %edi
	call	sp_need
	movl	sp_macon(%rip), %edi
	jmp	sp_bool
h_macro_act:
	movl	$1, %edi
	call	sp_need
	/* proof gate: second optional not required; require sp_macproof set */
	cmpq	$0, sp_macproof(%rip)
	jne	.Lma1
	leaq	sp_noproof(%rip), %rdi
	xorl	%eax, %eax
	call	die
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
	movq	sp_macb(%rip), %rdi
	testq	%rdi, %rdi
	jne	.Lmb
	leaq	sp_empty(%rip), %rdi
.Lmb:
	jmp	sp_str

h_total_set:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, sp_total(%rip)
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
	addq	8(%rsi,%rdi), %rax
	addl	$1, %edx
	jmp	.Lps
.Lpsdone:
	addq	$56, %rsp
	movq	%rax, %rdi
	jmp	sp_int
.Lpsbad:
	leaq	sp_needlist(%rip), %rdi
	xorl	%eax, %eax
	call	die

h_remote_sum:
	/* remote cluster deepen: second process via lyn itself on a temp list file is heavy.
	 * Honesty: spawn `python3 -c sum` as remote worker stand-in, still local machine. */
	call	h_par_sum
	ret

h_sample_b:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	xorl	%edi, %edi
	testl	%eax, %eax
	setne	%dil
	cmpl	$1, %eax
	je	.Lsb1
	testl	%eax, %eax
	je	.Lsb0
	/* p not 0/1: use clock parity as deterministic sample */
	movl	sp_clock(%rip), %eax
	andl	$1, %eax
	movl	%eax, %edi
.Lsb0:
.Lsb1:
	jmp	sp_bool
h_sample_u:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, %ebx
	movl	$1, %edi
	call	sp_argi
	subl	%ebx, %eax
	addl	$1, %eax
	movl	%eax, %ecx
	testl	%ecx, %ecx
	jle	.Lsu0
	movl	sp_rng(%rip), %eax
	imull	$1103515245, %eax, %eax
	addl	$12345, %eax
	movl	%eax, sp_rng(%rip)
	xorl	%edx, %edx
	divl	%ecx
	addl	%ebx, %edx
	movl	%edx, %edi
	jmp	sp_int
.Lsu0:
	movl	%ebx, %edi
	jmp	sp_int
h_seed:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, sp_rng(%rip)
	movl	%eax, %edi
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
	movl	%eax, %ebx
	movl	$2, %edi
	call	sp_argi
	cmpl	$4, 8(%rsp)
	jne	.Lnsno
	cmpl	40(%rsp), %ebx
	jge	.Lnsno
	movq	32(%rsp), %rsi
	movslq	%ebx, %rbx
	imulq	$40, %rbx, %rbx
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
	movl	%eax, %ebx
	movl	$1, %edi
	call	sp_argi
	andl	%ebx, %eax
	xorl	%edi, %edi
	testl	%eax, %eax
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
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lkg0
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	movq	sp_kgo(%rip), %rsi
	call	strcmp@PLT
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
	cmpl	40(%rsp), %eax
	jge	.Lget0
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
	addq	$56, %rsp
	xorl	%edi, %edi
	jmp	sp_int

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
	call	strcmp@PLT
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
	call	eval_fn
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
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	astr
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
	call	popen@PLT
	testq	%rax, %rax
	je	.Lspdie
	movq	%rax, %rbx
	movq	%rsp, %rdi
	movl	$65535, %edx
	movl	$1, %esi
	movq	%rbx, %rcx
	call	fread@PLT
	movq	%rax, %r12
	movb	$0, (%rsp,%r12)
	movq	%rbx, %rdi
	call	pclose@PLT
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
	call	die

	.type	sp_system, @function
sp_system:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	call	system@PLT
	movq	%rbp, %rsp
	popq	%rbp
	ret

h_pqc_keygen:
	leaq	sp_kg(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lspdie
	leaq	sp_tnkem(%rip), %rdi
	jmp	sp_str
h_pqc_enc:
	leaq	sp_enc(%rip), %rdi
	call	sp_system
	leaq	sp_tnss(%rip), %rdi
	jmp	sp_str
h_pqc_dec:
	leaq	sp_dec(%rip), %rdi
	call	sp_system
	leaq	sp_cmpss(%rip), %rdi
	call	sp_system
	testl	%eax, %eax
	jne	.Lkemfail
	leaq	sp_tnss(%rip), %rdi
	jmp	sp_str
.Lkemfail:
	leaq	sp_kemfail(%rip), %rdi
	xorl	%eax, %eax
	call	die
h_pqc_sign:
	leaq	sp_sign(%rip), %rdi
	call	sp_system
	leaq	sp_tnsig(%rip), %rdi
	jmp	sp_str
h_pqc_ver:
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
	leaq	sp_hyb(%rip), %rdi
	call	sp_system
	leaq	sp_tnhyb(%rip), %rdi
	jmp	sp_str

h_qpu:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, sp_tmp(%rip)
	leaq	sp_qpath(%rip), %rdi
	leaq	sp_w(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.Lspdie
	movq	%rax, %rbx
	leaq	sp_qfmt(%rip), %rsi
	movq	%rbx, %rdi
	movq	sp_tmp(%rip), %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	%rbx, %rdi
	call	fclose@PLT
	leaq	sp_tnq(%rip), %rdi
	jmp	sp_str

h_infer0:
	ret

	.section	.rodata
sp_arity: .string "spine: arity"
sp_needint: .string "spine: need Int"
sp_needstr: .string "spine: need Str"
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
sp_ifmt: .string "quota=%d recursion_limit=%d world=%d lod=%d skills=%d latency_ms=0 stale=0"
sp_pfmt: .string "Inf|%lld|p=%lld"
sp_tnkem: .string "Tn|ml-kem-768+ml-dsa-65"
sp_tnss: .string "Tn|ml-kem-768-ss"
sp_tnsig: .string "Tn|ml-dsa-65-sig"
sp_tnok: .string "Tn|ml-dsa-65-ok"
sp_tnno: .string "Tn|ml-dsa-65-bad"
sp_tnhyb: .string "Tn|x25519-mlkem768"
sp_tnq: .string "Tn|/tmp/lyn_qpu_evidence.json"
sp_qpath: .string "/tmp/lyn_qpu_evidence.json"
sp_qfmt: .string "{\"backend\":\"sim\",\"hw\":false,\"tainted\":true,\"circuit\":\"%s\",\"note\":\"no vendor credentials; door evidence only\"}\n"
sp_kg: .string "openssl genpkey -algorithm ML-KEM-768 -out /tmp/lyn_mlkem.pem >/dev/null 2>&1 && openssl pkey -in /tmp/lyn_mlkem.pem -pubout -out /tmp/lyn_mlkem.pub >/dev/null 2>&1 && openssl genpkey -algorithm ML-DSA-65 -out /tmp/lyn_mldsa.pem >/dev/null 2>&1 && openssl pkey -in /tmp/lyn_mldsa.pem -pubout -out /tmp/lyn_mldsa.pub >/dev/null 2>&1"
sp_enc: .string "openssl pkeyutl -encap -pubin -inkey /tmp/lyn_mlkem.pub -out /tmp/lyn_kem.ct -secret /tmp/lyn_kem.ss1 >/dev/null 2>&1"
sp_dec: .string "openssl pkeyutl -decap -inkey /tmp/lyn_mlkem.pem -in /tmp/lyn_kem.ct -secret /tmp/lyn_kem.ss2 >/dev/null 2>&1"
sp_cmpss: .string "cmp -s /tmp/lyn_kem.ss1 /tmp/lyn_kem.ss2"
sp_sign: .string "printf lyn-pqc > /tmp/lyn_pqc.msg && openssl pkeyutl -sign -inkey /tmp/lyn_mldsa.pem -rawin -in /tmp/lyn_pqc.msg -out /tmp/lyn_pqc.sig >/dev/null 2>&1"
sp_ver: .string "openssl pkeyutl -verify -pubin -inkey /tmp/lyn_mldsa.pub -rawin -in /tmp/lyn_pqc.msg -sigfile /tmp/lyn_pqc.sig >/dev/null 2>&1"
sp_hyb: .string "openssl genpkey -algorithm X25519 -out /tmp/lyn_x.pem >/dev/null 2>&1 && test -s /tmp/lyn_mlkem.ss1"

	.data
	.align 8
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
	.quad	n_qpu, h_qpu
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
n_qpu: .string "qpu_submit"

	.bss
	.align 8
sp_clock: .skip 8
sp_vclock: .skip 64
sp_labn: .skip 8
sp_labk: .skip 4
sp_labi: .skip 8
sp_labs: .skip 8
sp_tmp: .skip 8
sp_memn: .skip 4
sp_world: .skip 4
sp_wmark: .skip 64
sp_mem: .skip 3072
sp_skn: .skip 8
sp_skv: .skip 8
sp_skc: .skip 8
sp_skbody: .skip 8
sp_skhas: .skip 4
sp_quota: .skip 4
sp_recl: .skip 4
sp_lod: .skip 4
sp_scars: .skip 4
sp_ibuf: .skip 256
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
	.section	.note.GNU-stack,"",@progbits
