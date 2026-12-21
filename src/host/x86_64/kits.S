/* Real host kits for Lyn FE. Results are TAINTED ("Tn|…") until verify_gate.
 * eval_call trampoline: host kits + assert → core FE.
 * SysV: rdi=Val* out, rsi=callee, rdx=Expr**, ecx=nargs
 *
 * LAW (#530): product SSOT is .lyn — not Python/Rust product engines.
 * This .S file is HostCall/kit surface only. Polyglot language doors → E541.
 * Desktop GUI → raster.S + std/host.lyn (#531). Do not grow product apps here in C/py.
 */
	.text
	.globl	eval_call
	.type	eval_call, @function
eval_call:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r15			/* out */
	movq	%rsi, %r14			/* callee */
	movq	%rdx, %r13			/* args */
	movl	%ecx, %r12d			/* nargs */

	/* a user-defined function shadows spine/surface/kit builtins of the same
	 * unqualified name (#535): bloom prefilter, then find_fn to confirm */
	movl	nfns(%rip), %eax
	cmpl	%eax, ucb_n(%rip)
	je	.Lucb_ok
	call	ucb_rebuild
.Lucb_ok:
	movq	%r14, %rdi
	call	ucb_hash
	movl	%eax, %ecx
	shrl	$3, %eax
	andl	$7, %ecx
	leaq	ucb_bits(%rip), %rdx
	movzbl	(%rdx,%rax), %eax
	btl	%ecx, %eax
	jnc	.Lucb_no
	movq	%r14, %rdi
	movl	$46, %esi
	call	strchr@PLT
	testq	%rax, %rax
	jne	.Lucb_no
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	jne	.Lcore_direct
.Lucb_no:

	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movl	%r12d, %ecx
	call	surf_ad
	testl	%eax, %eax
	jne	.Lret

	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movl	%r12d, %ecx
	call	spine_try
	testl	%eax, %eax
	jne	.Lret

	/* polyglot language doors removed (Lyn-jealous): py/js/c/asm/lua/perl/deno */
	leaq	k_py(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpoly_gone

	leaq	k_sql(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lsql

	leaq	k_sh(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lsh

	leaq	k_js(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpoly_gone

	leaq	k_c(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpoly_gone

	leaq	k_asm(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpoly_gone

	leaq	k_pg(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpg

	leaq	k_lua(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpoly_gone

	leaq	k_perl(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpoly_gone

	leaq	k_deno(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpoly_gone

	leaq	k_html(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lhtml

	leaq	k_css(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lcss

	leaq	k_hwrite(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lhwrite

	leaq	k_cwrite(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lcwrite

	leaq	k_browser(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lbrowser

	leaq	k_assert(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lassert

	leaq	k_si(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lsi

	leaq	k_wa(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lwa

	leaq	k_ws(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lws

	leaq	k_wm(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lwm

	leaq	k_foreign(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lcore
	leaq	k_tainted(%rip), %r14
.Lcore:
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movl	%r12d, %ecx
	call	surf_host_call
	testl	%eax, %eax
	jne	.Lret
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movl	%r12d, %ecx
	call	eval_call_core
	jmp	.Lret
.Lcore_direct:
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movl	%r12d, %ecx
	call	eval_call_core
	jmp	.Lret

.Lpoly_gone:
	/* Lyn-jealous: foreign language eval doors removed */
	leaq	e_poly(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

.Lpy:
	/* unreachable — dispatch → .Lpoly_gone */
	jmp	.Lpoly_gone

.Lsql:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	sql_path(%rip), %rdi
	movq	%rbx, %rsi
	call	kit_write
	leaq	sql_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr

.Lsh:
	call	kit_arg1_str
	movq	%rax, %rbx
	movq	%rbx, %rdi
	call	kit_safe
	subq	$2048, %rsp
	movq	%rsp, %rdi
	movl	$2047, %esi
	leaq	sh_fmt(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	kit_popen_taint
	addq	$2048, %rsp
	jmp	.Lsetstr

.Ljs:
	call	kit_arg1_str
	movq	%rax, %rbx
	movq	%rbx, %rdi
	call	kit_safe
	subq	$2048, %rsp
	movq	%rsp, %rdi
	movl	$2047, %esi
	leaq	js_fmt(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	kit_popen_taint
	addq	$2048, %rsp
	jmp	.Lsetstr

.Lc:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	c_path(%rip), %rdi
	leaq	c_pre(%rip), %rsi
	movq	%rbx, %rdx
	leaq	c_suf(%rip), %rcx
	leaq	c_main(%rip), %r8
	call	kit_write_wrap
	leaq	c_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr

.Lasm:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	asm_path(%rip), %rdi
	leaq	asm_pre(%rip), %rsi
	movq	%rbx, %rdx
	leaq	asm_suf(%rip), %rcx
	leaq	asm_main(%rip), %r8
	call	kit_write_wrap
	leaq	asm_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr

.Lpg:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	pg_path(%rip), %rdi
	leaq	pg_pre(%rip), %rsi
	movq	%rbx, %rdx
	leaq	pg_suf(%rip), %rcx
	xorl	%r8d, %r8d
	call	kit_write_wrap
	leaq	pg_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr

.Llua:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	lua_path(%rip), %rdi
	movq	%rbx, %rsi
	call	kit_write
	leaq	lua_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr

.Lperl:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	perl_path(%rip), %rdi
	movq	%rbx, %rsi
	call	kit_write
	leaq	perl_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr

.Ldeno:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	deno_path(%rip), %rdi
	leaq	deno_pre(%rip), %rsi
	movq	%rbx, %rdx
	leaq	deno_suf(%rip), %rcx
	xorl	%r8d, %r8d
	call	kit_write_wrap
	leaq	deno_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr

.Lhtml:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	html_path(%rip), %rdi
	movq	%rbx, %rsi
	call	kit_write
	leaq	html_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr

.Lcss:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	css_path(%rip), %rdi
	movq	%rbx, %rsi
	call	kit_write
	leaq	css_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr

.Lhwrite:
	call	kit_arg2_str
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	kit_write
	leaq	tn(%rip), %rdi
	movq	%rbx, %rsi
	call	al_acat
	jmp	.Lsetstr

.Lcwrite:
	call	kit_arg2_str
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	kit_write
	leaq	tn(%rip), %rdi
	movq	%rbx, %rsi
	call	al_acat
	jmp	.Lsetstr

.Lbrowser:
	leaq	k_ffox(%rip), %rbx
	cmpl	$2, %r12d
	je	.Lbr2
	cmpl	$3, %r12d
	jne	.Larity
	movq	16(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	cmpl	$2, (%rsp)
	jne	.Lneedstr
	movq	16(%rsp), %rbx
	movq	%rbx, %rdi
	leaq	k_ffox(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lbrok
	movq	%rbx, %rdi
	leaq	k_chrom(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lbrbad
.Lbrok:
	addq	$48, %rsp
.Lbr2:
	leaq	br_eng(%rip), %rdi
	movq	%rbx, %rsi
	call	kit_write
	movq	(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	cmpl	$2, (%rsp)
	jne	.Lneedstr
	movq	16(%rsp), %rbx
	addq	$48, %rsp
	movq	8(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	cmpl	$2, (%rsp)
	jne	.Lneedstr
	movq	16(%rsp), %r12
	addq	$48, %rsp
	leaq	br_html(%rip), %rdi
	movq	%rbx, %rsi
	call	kit_write
	leaq	br_js(%rip), %rdi
	movq	%r12, %rsi
	call	kit_write
	leaq	br_cmd(%rip), %rdi
	call	kit_popen_taint
	jmp	.Lsetstr
.Lbrbad:
	addq	$48, %rsp
	leaq	e_browser(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

.Lsi:
	call	kit_arg1_int
	subq	$32, %rsp
	movq	%rsp, %rdi
	movl	$31, %esi
	leaq	k_ifmt(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$32, %rsp
	jmp	.Lsetstr

.Lwa:
	call	kit_arg2_int
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	lyn_kernel_i64_add
	jmp	.Lsetint
.Lws:
	call	kit_arg2_int
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	lyn_kernel_i64_sub
	jmp	.Lsetint
.Lwm:
	call	kit_arg2_int
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	lyn_kernel_i64_mul
.Lsetint:
	movl	$1, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	movq	%r15, %rax
	jmp	.Lret

.Lassert:
	cmpl	$1, %r12d
	jne	.Larity
	movq	(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	movl	(%rsp), %eax
	xorl	%edx, %edx
	cmpl	$3, %eax
	je	.Latruth
	cmpl	$1, %eax
	je	.Latruth
	cmpl	$2, %eax
	jne	.Ladone
	movq	16(%rsp), %rsi
	testq	%rsi, %rsi
	je	.Ladone
	cmpb	$0, (%rsi)
	setne	%dl
	movzbl	%dl, %edx
	jmp	.Ladone
.Latruth:
	cmpq	$0, 8(%rsp)
	setne	%dl
	movzbl	%dl, %edx
.Ladone:
	addq	$48, %rsp
	testl	%edx, %edx
	je	.Lafail
	movl	$3, (%r15)
	movq	$1, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	movq	%r15, %rax
	jmp	.Lret

.Lsetstr:
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	movq	%r15, %rax
.Lret:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

.Larity:
	leaq	e_arity(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lneedstr:
	leaq	e_str(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lneedint:
	leaq	e_int(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lsqlfail:
	leaq	e_sql(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lafail:
	leaq	e_assert(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	eval_call, .-eval_call

/* check_expr helper: rdi=callee, rsi=fn effects (40=io 41=fs).
 * eax=0 unknown, 2 Str kit, 3 Bool. Dies on E311. */
	.globl	kit_check_call
	.type	kit_check_call, @function
kit_check_call:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	/* assert is an effect, not a value: fall through to unknown (type 6)
	   so it may end a block regardless of the declared return type. */
	leaq	k_foreign(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lkbool
	leaq	k_si(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lkstr
	leaq	k_wa(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkint
	leaq	k_ws(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkint
	leaq	k_wm(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkint
	leaq	k_hwrite(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lkfs
	leaq	k_cwrite(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lkfs
	leaq	k_py(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_sql(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_sh(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_js(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_c(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_asm(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_pg(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_lua(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_perl(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_deno(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_html(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_css(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	leaq	k_browser(%rip), %rsi
	call	kit_is
	testl	%eax, %eax
	jne	.Lkio
	movq	%rbx, %rdi
	movq	%r12, %rsi
	popq	%r12
	popq	%rbx
	jmp	text_check
.Lkbool:
	movl	$3, %eax
	popq	%r12
	popq	%rbx
	ret
.Lkfs:
	testq	%r12, %r12
	je	.Lkstr
	cmpb	$0, 41(%r12)
	jne	.Lkstr
	leaq	e_kitfs(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lkio:
	testq	%r12, %r12
	je	.Lkstr
	cmpb	$0, 40(%r12)
	jne	.Lkstr
	leaq	e_kitio(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lkint:
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lkstr:
	movl	$2, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	kit_check_call, .-kit_check_call

	.type	kit_is, @function
kit_is:
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	ret
	.size	kit_is, .-kit_is

/* first arg → Str in rax */
	.type	kit_arg1_str, @function
kit_arg1_str:
	cmpl	$1, %r12d
	jne	.Larity
	movq	(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	cmpl	$2, (%rsp)
	jne	.Lneedstr
	movq	16(%rsp), %rax
	addq	$48, %rsp
	ret
	.size	kit_arg1_str, .-kit_arg1_str

/* html_write/css_write: path in rbx, body in r12 */
	.type	kit_arg2_str, @function
kit_arg2_str:
	cmpl	$2, %r12d
	jne	.Larity
	movq	(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	cmpl	$2, (%rsp)
	jne	.Lneedstr
	movq	16(%rsp), %rbx
	addq	$48, %rsp
	movq	8(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	cmpl	$2, (%rsp)
	jne	.Lneedstr
	movq	16(%rsp), %r12
	addq	$48, %rsp
	ret
	.size	kit_arg2_str, .-kit_arg2_str

	.type	kit_arg1_int, @function
kit_arg1_int:
	cmpl	$1, %r12d
	jne	.Larity
	subq	$8, %rsp			/* 16-byte align for nested eval_fn movaps */
	movq	(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	movl	(%rsp), %eax
	andl	$-3, %eax		/* Int or Bool (#540) */
	cmpl	$1, %eax
	jne	.Lneedint
	movq	8(%rsp), %rax
	addq	$56, %rsp
	ret
	.size	kit_arg1_int, .-kit_arg1_int

	.type	kit_arg2_int, @function
kit_arg2_int:
	cmpl	$2, %r12d
	jne	.Larity
	subq	$8, %rsp
	movq	(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	movl	(%rsp), %eax
	andl	$-3, %eax		/* Int or Bool (#540) */
	cmpl	$1, %eax
	jne	.Lneedint
	movq	8(%rsp), %rbx
	addq	$48, %rsp
	movq	8(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	movl	(%rsp), %eax
	andl	$-3, %eax		/* Int or Bool (#540) */
	cmpl	$1, %eax
	jne	.Lneedint
	movq	8(%rsp), %r12
	addq	$56, %rsp
	ret
	.size	kit_arg2_int, .-kit_arg2_int

/* write path=rdi, body=rsi */
	.type	kit_write, @function
kit_write:
	pushq	%rbx
	pushq	%r12
	movq	%rsi, %rbx
	leaq	sql_w(%rip), %rsi
	call	al_fopen
	testq	%rax, %rax
	je	.Lsqlfail
	movq	%rax, %r12
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	al_fputs
	movq	%r12, %rdi
	call	al_fclose
	popq	%r12
	popq	%rbx
	ret
	.size	kit_write, .-kit_write

/* path=rdi pre=rsi body=rdx suf=rcx needle=r8 (0 → always wrap) */
	.type	kit_write_wrap, @function
kit_write_wrap:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r15
	movq	%rsi, %r14
	movq	%rdx, %rbx
	movq	%rcx, %r13
	movq	%r8, %r12
	testq	%r12, %r12
	je	.Lwwrap
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.Lwraw
.Lwwrap:
	movq	%r15, %rdi
	leaq	sql_w(%rip), %rsi
	call	al_fopen
	testq	%rax, %rax
	je	.Lsqlfail
	movq	%rax, %r15
	movq	%r14, %rdi
	movq	%r15, %rsi
	call	al_fputs
	movq	%rbx, %rdi
	movq	%r15, %rsi
	call	al_fputs
	movq	%r13, %rdi
	movq	%r15, %rsi
	call	al_fputs
	movq	%r15, %rdi
	call	al_fclose
	jmp	.Lwout
.Lwraw:
	movq	%r15, %rdi
	movq	%rbx, %rsi
	call	kit_write
.Lwout:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	kit_write_wrap, .-kit_write_wrap

/* reject quotes/shell metas */
	.type	kit_safe, @function
kit_safe:
	movq	%rdi, %rsi
	movq	%rdi, %r8
.Ls:
	movzbl	(%rsi), %eax
	testb	%al, %al
	je	.Lsok
	cmpb	$39, %al			/* ' */
	je	.Lsbad
	cmpb	$34, %al
	je	.Lsbad
	cmpb	$59, %al
	je	.Lsbad
	cmpb	$124, %al
	je	.Lsbad
	cmpb	$38, %al
	je	.Lsbad
	cmpb	$96, %al
	je	.Lsbad
	cmpb	$36, %al
	je	.Lsbad
	cmpb	$10, %al
	je	.Lsbad
	addq	$1, %rsi
	jmp	.Ls
.Lsok:
	ret
.Lsbad:
	movzbl	(%rsi), %edx
	movq	%rsi, %rcx
	subq	%r8, %rcx
	movl	%edx, %esi
	leaq	e_bad(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	kit_safe, .-kit_safe

/* json: allow [] {},. digits quotes already in payload — reject shell metas only */
	.type	kit_safe_json, @function
kit_safe_json:
	movq	%rdi, %rsi
	movq	%rdi, %r8
.Lj:
	movzbl	(%rsi), %eax
	testb	%al, %al
	je	.Ljok
	cmpb	$39, %al
	je	.Ljbad
	cmpb	$59, %al
	je	.Ljbad
	cmpb	$124, %al
	je	.Ljbad
	cmpb	$38, %al
	je	.Ljbad
	cmpb	$96, %al
	je	.Ljbad
	cmpb	$36, %al
	je	.Ljbad
	cmpb	$10, %al
	je	.Ljbad
	addq	$1, %rsi
	jmp	.Lj
.Ljok:
	ret
.Ljbad:
	movzbl	(%rsi), %edx
	movq	%rsi, %rcx
	subq	%r8, %rcx
	movl	%edx, %esi
	leaq	e_bad(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	kit_safe_json, .-kit_safe_json

/* popen cmd → "Tn|"+stdout (trim trailing CR/LF) */
	.type	kit_popen_taint, @function
kit_popen_taint:
	pushq	%rbx
	pushq	%r12
	subq	$65560, %rsp			/* keep SysV 16-byte align for popen */
	leaq	k_r(%rip), %rsi
	call	al_popen
	testq	%rax, %rax
	je	.Lpbad
	movq	%rax, %rbx
	movq	%rsp, %rdi
	movq	%rbx, %rcx
	movl	$65535, %edx
	movl	$1, %esi
	call	al_fread
	movq	%rax, %r12
.Ltrim:
	testq	%r12, %r12
	je	.Ltrimmed
	movzbl	-1(%rsp,%r12), %eax
	cmpb	$10, %al
	je	.Ltrim1
	cmpb	$13, %al
	jne	.Ltrimmed
.Ltrim1:
	subq	$1, %r12
	jmp	.Ltrim
.Ltrimmed:
	movb	$0, (%rsp,%r12)
	movq	%rbx, %rdi
	call	al_pclose
	testl	%eax, %eax
	jne	.Lpbad
	leaq	tn(%rip), %rdi
	movq	%rsp, %rsi
	call	al_acat
	addq	$65560, %rsp
	popq	%r12
	popq	%rbx
	ret
.Lpbad:
	leaq	e_run(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	kit_popen_taint, .-kit_popen_taint

	.section	.rodata
k_py:	.string	"py_call"
k_sql:	.string	"sql_eval"
k_sh:	.string	"sh_eval"
k_js:	.string	"js_eval"
k_c:	.string	"c_eval"
k_asm:	.string	"asm_eval"
k_pg:	.string	"pg_eval"
k_lua:	.string	"lua_eval"
k_perl:	.string	"perl_eval"
k_deno:	.string	"deno_eval"
k_html:	.string	"html_eval"
k_css:	.string	"css_eval"
k_hwrite: .string	"html_write"
k_cwrite: .string	"css_write"
k_browser: .string	"browser_eval"
k_ffox:	.string	"firefox"
k_chrom: .string	"chromium"
k_assert: .string	"assert"
k_si:	.string	"str_int"
k_wa:	.string	"wrapping_add"
k_ws:	.string	"wrapping_sub"
k_wm:	.string	"wrapping_mul"
k_ifmt:	.string	"%lld"
k_foreign: .string	"is_foreign"
k_tainted: .string	"is_tainted"
k_r:	.string	"r"
tn:	.string	"Tn|"
sql_path: .string	"/tmp/lyn_sql_q.sql"
sql_w:	.string	"w"
sql_cmd: .string	"sqlite3 -batch -json :memory: \".read /tmp/lyn_sql_q.sql\" 2>/dev/null"
py_fmt:	.string	"python3 -c 'import importlib,json,sys; m=importlib.import_module(sys.argv[1]); f=getattr(m,sys.argv[2]); a=json.loads(sys.argv[3]); r=f(*a) if isinstance(a,list) else f(a); sys.stdout.write(json.dumps(r) if not isinstance(r,str) else r)' '%s' '%s' '%s' 2>/dev/null"
sh_fmt:	.string	"bash -lc '%s' 2>/dev/null"
js_fmt:	.string	"node -p '%s' 2>/dev/null"
c_path:	.string	"/tmp/lyn_c_kit.c"
c_main:	.string	"main("
c_pre:	.string	"#include <stdio.h>\nint main(void){\n"
c_suf:	.string	"\nreturn 0;\n}\n"
c_cmd:	.string	"cc -O0 -o /tmp/lyn_c_kit.bin /tmp/lyn_c_kit.c && /tmp/lyn_c_kit.bin 2>/dev/null | python3 -c 'import json,sys; sys.stdout.write(json.dumps(sys.stdin.read().rstrip(\"\\r\\n\")))'"
asm_path: .string	"/tmp/lyn_asm_kit.S"
asm_main: .string	"main:"
asm_pre: .string	"\t.globl main\n\t.text\nmain:\n\tpushq %rbp\n\tmovq %rsp, %rbp\n"
asm_suf: .string	"\n\tmovq %rax, %rsi\n\tleaq .Llynfmt(%rip), %rdi\n\txorl %eax, %eax\n\tcall printf\n\txorl %eax, %eax\n\tpopq %rbp\n\tret\n\t.section .rodata\n.Llynfmt:\n\t.string \"%ld\"\n"
asm_cmd: .string	"cc -O0 -o /tmp/lyn_asm_kit.bin /tmp/lyn_asm_kit.S && /tmp/lyn_asm_kit.bin 2>/dev/null | python3 -c 'import json,sys; sys.stdout.write(json.dumps(sys.stdin.read().rstrip(\"\\r\\n\")))'"
pg_path: .string	"/tmp/lyn_pg_wrap.sql"
pg_pre:	.string	"select coalesce(json_agg(t), '[]'::json) from (\n"
pg_suf:	.string	"\n) t;\n"
pg_cmd:	.string	"db=${LYN_PG_DB:-postgres}; psql -X -q -d \"$db\" -t -A -f /tmp/lyn_pg_wrap.sql 2>/dev/null"
lua_path: .string	"/tmp/lyn_lua_kit.lua"
lua_cmd: .string	"lua /tmp/lyn_lua_kit.lua 2>/dev/null"
perl_path: .string	"/tmp/lyn_perl_kit.pl"
perl_cmd: .string	"perl /tmp/lyn_perl_kit.pl 2>/dev/null"
deno_path: .string	"/tmp/lyn_deno_kit.js"
deno_pre: .string	"const r=("
deno_suf: .string	");\nconsole.log(typeof r===\"string\"?r:JSON.stringify(r));\n"
deno_cmd: .string	"NO_COLOR=1 deno run --quiet --no-prompt /tmp/lyn_deno_kit.js 2>/dev/null"
html_path: .string	"/tmp/lyn_html_kit.html"
html_cmd: .string	"python3 \"${LYN_ROOT:-$HOME/Projects/lyn}/src/host/html_css_eval.py\" html 2>/dev/null"
css_path: .string	"/tmp/lyn_css_kit.css"
css_cmd: .string	"python3 \"${LYN_ROOT:-$HOME/Projects/lyn}/src/host/html_css_eval.py\" css 2>/dev/null"
br_html: .string	"/tmp/lyn_browser.html"
br_js:	.string	"/tmp/lyn_browser.js"
br_eng:	.string	"/tmp/lyn_browser_eng"
br_cmd:	.string	"python3 \"${LYN_ROOT:-$HOME/Projects/lyn}/src/host/browser_eval_ff.py\" 2>/dev/null"
e_arity: .string	"kit: arity"
e_str:	.string	"kit: need Str args"
e_int:	.string	"kit: need Int args"
e_bad:	.string	"kit: bad char 0x%02x at offset %ld (shell metacharacters ' \" ; | & ` $ and newline are rejected)"
e_poly:	.string	"E541: polyglot removed — author in Lyn (sql/net/pg hosts remain)"
e_run:	.string	"kit: child failed"
e_sql:	.string	"kit: sql open"
e_assert: .string	"assert failed"
e_browser: .string	"E543: browser_eval engine firefox|chromium"
e_kitio: .string	"E311: kit needs / io"
e_kitfs: .string	"E311: html_write/css_write needs / fs"
	.section	.note.GNU-stack,"",@progbits

/* eval_expr_al: hand-written asm may reach eval_expr with rsp%16 != 0 (depends on the
 * call depth parity of the caller). eval_expr is compiler output and uses aligned vector
 * stores, so every hand-written caller goes through this realigning trampoline (rdi/rsi
 * pass through untouched). Fixes SIGSEGV for nested user calls inside kit args (#544). */
	.text
	.globl	eval_expr_al
	.type	eval_expr_al, @function
eval_expr_al:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	call	eval_expr
	movq	%rbp, %rsp
	popq	%rbp
	ret
	.size	eval_expr_al, .-eval_expr_al

/* ---- alignment trampolines (#548, #544) ------------------------------------------
 * Hand-written handlers reach libc and compiler-generated functions with rsp%16 that
 * depends on how many registers each handler pushed; glibc / gcc code use aligned vector
 * stores (movaps / vmovdqa) and fault when the call is misaligned (SIGSEGV in snprintf,
 * vfprintf, fopen, sin ...). Every hand-written call to such a function goes through
 * al_<fn>: it realigns the stack, forwards the register arguments untouched (rax / al
 * keep the vararg count) and copies up to 6 stack arguments. */
	.macro	ALW name, target
	.text
	.globl	al_\name
	.type	al_\name, @function
al_\name:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$64, %rsp
	andq	$-16, %rsp
	movq	16(%rbp), %r10
	movq	%r10, 0(%rsp)
	movq	24(%rbp), %r10
	movq	%r10, 8(%rsp)
	movq	32(%rbp), %r10
	movq	%r10, 16(%rsp)
	movq	40(%rbp), %r10
	movq	%r10, 24(%rsp)
	movq	48(%rbp), %r10
	movq	%r10, 32(%rsp)
	movq	56(%rbp), %r10
	movq	%r10, 40(%rsp)
	call	\target
	movq	%rbp, %rsp
	popq	%rbp
	ret
	.size	al_\name, .-al_\name
	.endm
	ALW	snprintf, snprintf@PLT
	ALW	fprintf, fprintf@PLT
	ALW	printf, printf@PLT
	ALW	putchar, putchar@PLT
	ALW	puts, puts@PLT
	ALW	fputs, fputs@PLT
	ALW	fputc, fputc@PLT
	ALW	fopen, fopen@PLT
	ALW	fclose, fclose@PLT
	ALW	fread, fread@PLT
	ALW	fwrite, fwrite@PLT
	ALW	fseek, fseek@PLT
	ALW	ftell, ftell@PLT
	ALW	sin, sin@PLT
	ALW	cos, cos@PLT
	ALW	popen, popen@PLT
	ALW	pclose, pclose@PLT
	ALW	system, system@PLT
	ALW	sscanf, sscanf@PLT
	ALW	atof, atof@PLT
	ALW	strtod, strtod@PLT
	ALW	nanosleep, nanosleep@PLT
	ALW	die, die
	ALW	eval_fn, eval_fn
	ALW	find_fn, find_fn
	ALW	env_push, env_push
	ALW	aot_expr, aot_expr
	ALW	acat, acat
	ALW	astr, astr
	ALW	aalloc, aalloc

/* ---- user-fn name bloom (4096 bits) for #535 ---- */
	.text
/* ucb_hash(name) -> eax in [0,4096) */
ucb_hash:
	movl	$5381, %eax
.Lucbh:
	movzbl	(%rdi), %ecx
	testl	%ecx, %ecx
	je	.Lucbh_d
	imull	$33, %eax, %eax
	addl	%ecx, %eax
	incq	%rdi
	jmp	.Lucbh
.Lucbh_d:
	andl	$4095, %eax
	ret
/* rebuild from fns table (plain names at +8 of 96-byte entries) */
ucb_rebuild:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	leaq	ucb_bits(%rip), %rdi
	xorl	%esi, %esi
	movl	$512, %edx
	call	memset@PLT
	xorl	%ebx, %ebx
.Lucbr:
	cmpl	nfns(%rip), %ebx
	jge	.Lucbr_d
	leaq	(%rbx,%rbx,2), %rax
	salq	$5, %rax
	addq	fns(%rip), %rax
	movq	8(%rax), %rdi
	call	ucb_hash
	movl	%eax, %ecx
	shrl	$3, %eax
	andl	$7, %ecx
	movl	$1, %edx
	shll	%cl, %edx
	leaq	ucb_bits(%rip), %rcx
	orb	%dl, (%rcx,%rax)
	incl	%ebx
	jmp	.Lucbr
.Lucbr_d:
	movl	nfns(%rip), %eax
	movl	%eax, ucb_n(%rip)
	addq	$8, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.bss
	.p2align 4
ucb_bits:	.zero	512
ucb_n:		.zero	4
	.text
