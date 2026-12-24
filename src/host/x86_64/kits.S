/* Real host kits for Lyn FE. Results are TAINTED ("Tn|…") until verify_gate.
 * kit_call trampoline: host kits + assert → core FE.
 * SysV: rdi=Val* out, rsi=callee, rdx=Expr**, ecx=nargs
 *
 * LAW (#530): product SSOT is .lyn — not Python/Rust product engines.
 * This .S file is HostCall/kit surface only. Polyglot language doors → E541.
 * Desktop GUI → raster.S + std/host.lyn (#531). Do not grow product apps here in C/py.
 */
	.text
	.globl	kit_call
	.type	kit_call, @function
kit_call:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r15			/* out */
	movq	%rsi, %r14			/* callee */
	movq	%rdx, %r13			/* args */
	movl	%ecx, %r12d			/* nargs */

	/* a call site keeps the address of its name: go straight to what it was last time.
	 * entry: name, kind, target, copy of the name */
	movq	%r14, %rax
	shrq	$12, %rax
	xorq	%r14, %rax
	andl	$4095, %eax
	shlq	$5, %rax
	leaq	cs_seen(%rip), %rbx
	addq	%rax, %rbx
	cmpq	(%rbx), %r14
	jne	.Lcs_new
	movl	12(%rbx), %eax
	cmpl	nfns(%rip), %eax
	jne	.Lcs_new
	movq	%r14, %rdi
	movq	24(%rbx), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lcs_new
	movl	8(%rbx), %eax
	cmpl	$1, %eax
	je	.Lcs_spine
	cmpl	$3, %eax
	jbe	.Lcs_user
	cmpl	$4, %eax
	je	.Lcore_direct
	jmp	.Lkits
.Lcs_spine:
	movq	16(%rbx), %rbx
	pushq	%r15
	subq	$8, %rsp
	call	*8(%rbx)
	addq	$8, %rsp
	popq	%r15
	jmp	.Lret
.Lcs_user:
	decl	%eax				/* 1 a plain name, 2 module.name */
	movl	%eax, ec_user(%rip)
	jmp	.Lcore_direct
.Lcs_new:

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
	je	.Lucb_no
	movq	%r14, %rdi
	call	cs_core
	testl	%eax, %eax
	jne	.Lcore_direct
	movl	$2, %edi
	xorl	%esi, %esi
	call	cs_note
	jmp	.Lcore_direct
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
	je	.Lcs_miss
	movl	$1, %edi
	movq	sp_last(%rip), %rsi
	call	cs_note
	jmp	.Lret
.Lcs_miss:
	movq	%r14, %rdi
	movl	$46, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	1f
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	1f
	movl	$3, %edi
	xorl	%esi, %esi
	call	cs_note
	jmp	2f
1:	movl	$5, %edi
	xorl	%esi, %esi
	call	cs_note
2:
.Lkits:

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
	je	.Lpoly_gone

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
	movq	%r14, %rdi
	call	cs_core
	testl	%eax, %eax
	je	1f
	movl	$4, %edi
	xorl	%esi, %esi
	call	cs_note
1:
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movl	%r12d, %ecx
	call	kit_core
	jmp	.Lret
.Lcore_direct:
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movl	%r12d, %ecx
	call	kit_core
	jmp	.Lret

.Lpoly_gone:
	/* Lyn-jealous: foreign language eval doors removed */
	leaq	e_poly(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

.Lsql:
	call	kit_arg1_str
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	kit_no_dots
	subq	$48, %rsp
	leaq	sql_prog(%rip), %rax
	movq	%rax, (%rsp)
	leaq	sql_o1(%rip), %rax
	movq	%rax, 8(%rsp)
	leaq	sql_o2(%rip), %rax
	movq	%rax, 16(%rsp)
	leaq	sql_o3(%rip), %rax
	movq	%rax, 24(%rsp)
	leaq	sql_o4(%rip), %rax
	movq	%rax, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rsp, %rdi
	leaq	k_none(%rip), %rsi
	movq	%rbx, %rdx
	leaq	k_none(%rip), %rcx
	leaq	sql_why(%rip), %r8
	xorl	%r9d, %r9d
	call	kit_ask
	addq	$48, %rsp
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

.Lpg:
	call	kit_arg1_str
	movq	%rax, %rdi
	call	kit_hex
	movq	%rax, %rbx
	subq	$80, %rsp
	leaq	pg_env(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	1f
	cmpb	$0, (%rax)
	jne	2f
1:	leaq	pg_db(%rip), %rax
2:	movq	%rax, 32(%rsp)
	leaq	pg_prog(%rip), %rax
	movq	%rax, (%rsp)
	leaq	pg_o1(%rip), %rax
	movq	%rax, 8(%rsp)
	leaq	pg_o2(%rip), %rax
	movq	%rax, 16(%rsp)
	leaq	pg_o3(%rip), %rax
	movq	%rax, 24(%rsp)
	leaq	pg_o5(%rip), %rax
	movq	%rax, 40(%rsp)
	leaq	pg_o6(%rip), %rax
	movq	%rax, 48(%rsp)
	leaq	pg_o7(%rip), %rax
	movq	%rax, 56(%rsp)
	leaq	pg_o8(%rip), %rax
	movq	%rax, 64(%rsp)
	movq	$0, 72(%rsp)
	movq	%rsp, %rdi
	leaq	pg_pre(%rip), %rsi
	movq	%rbx, %rdx
	leaq	pg_suf(%rip), %rcx
	leaq	pg_why(%rip), %r8
	movl	$1, %r9d
	call	kit_ask
	addq	$80, %rsp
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
	movq	%rdi, %rax
	addq	%rsi, %rax
	jmp	.Lsetint
.Lws:
	call	kit_arg2_int
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%rdi, %rax
	subq	%rsi, %rax
	jmp	.Lsetint
.Lwm:
	call	kit_arg2_int
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%rdi, %rax
	imulq	%rsi, %rax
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
	call	val_of_al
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

/* remember r14 as kind edi, target rsi. Any stack alignment */
	.type	cs_note, @function
cs_note:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	andq	$-16, %rsp
	movq	%r14, %rax
	shrq	$12, %rax
	xorq	%r14, %rax
	andl	$4095, %eax
	shlq	$5, %rax
	leaq	cs_seen(%rip), %rbx
	addq	%rax, %rbx
	movq	$0, (%rbx)
	movq	24(%rbx), %rdi
	call	free@PLT
	movq	%r14, %rdi
	call	strdup@PLT
	movq	%rax, 24(%rbx)
	movq	-24(%rbp), %rax
	movq	%rax, 16(%rbx)
	movq	-16(%rbp), %rax
	movl	%eax, 8(%rbx)
	movl	nfns(%rip), %eax
	movl	%eax, 12(%rbx)
	movq	%r14, (%rbx)
	movq	-8(%rbp), %rbx
	leave
	ret
	.size	cs_note, .-cs_note

/* rdi=name > eax 1 when the language itself answers it (kit_core), before any function of another module with that name. One of the module that
 * asks goes first: there it is a function like any other (#746) */
	.globl	cs_core
	.type	cs_core, @function
cs_core:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %r12
	leaq	cs_names(%rip), %rbx
1:	cmpb	$0, (%rbx)
	je	2f
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	3f
	movq	%rbx, %rdi
	call	strlen@PLT
	leaq	1(%rbx,%rax), %rbx
	jmp	1b
2:	xorl	%eax, %eax
	jmp	4f
3:	movq	%r12, %rdi
	call	own_fn
	testq	%rax, %rax
	sete	%al
	movzbl	%al, %eax
4:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	cs_core, .-cs_core
	.section	.rodata
cs_names:
	.irp	n, print, str_slice, str_contains, str_concat, str_len, abs, clamp, list_sum, list_rev, speak_k_sum, speak_k_r_sum, speak_k_ok, speak_k_ping, speak_k_pong, speak_k_goal, speak_k_step, speak_r_I, speak_r_S, speak_r_U, speak_b_none, join3, read_file, read_file_soft, write_file, env_get, intent_k, taint, is_tainted, epi_tag, epi_unwrap, verify_gate, http_get, wire_inbox_put, wire_inbox_last, h_offer, handshake_offer, h_claim, handshake_claim, h_clear, handshake_clear, wire_out
	.string	"\n"
	.endr
	.byte	0
	.text
	.local	cs_seen
	.pushsection .bss.zz,"aw",@nobits
	.balign	32
cs_seen:	.skip	131072	
	.popsection
	.globl	ec_user
	.comm	ec_user, 4, 4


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
	.size	kit_call, .-kit_call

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
	call	val_of_al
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
	call	val_of_al
	cmpl	$2, (%rsp)
	jne	.Lneedstr
	movq	16(%rsp), %rbx
	addq	$48, %rsp
	movq	8(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	val_of_al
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
	subq	$8, %rsp			/* 16-byte align for nested fn_call movaps */
	movq	(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	val_of_al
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
	call	val_of_al
	movl	(%rsp), %eax
	andl	$-3, %eax		/* Int or Bool (#540) */
	cmpl	$1, %eax
	jne	.Lneedint
	movq	8(%rsp), %rbx
	addq	$48, %rsp
	movq	8(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	val_of_al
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

/* What the walls of sql_eval leave open: the safe mode of sqlite3 (3.45) lets a question read files of this user with fsdir(), a table that its program has:
 * select data from fsdir('/etc/hostname'). Files are not written, and no program is run.
 * sqlite3 obeys a line that starts with a dot (.shell, .read, .output) as an order to itself. It only looks at the first byte of a line, and a line ends in \n.
 * Such a line inside of a text of several lines is refused too: to know that it is inside, the SQL would have to be read just as each sqlite3 does. rdi the SQL */
	.type	kit_no_dots, @function
kit_no_dots:
	movl	$1, %esi			/* which line */
1:	cmpb	$'.', (%rdi)
	je	3f
2:	movzbl	(%rdi), %eax
	testl	%eax, %eax
	je	4f
	incq	%rdi
	cmpl	$10, %eax
	jne	2b
	incl	%esi
	jmp	1b
3:	leaq	e_dot(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
4:	ret
	.size	kit_no_dots, .-kit_no_dots

/* The text rdi as hexadecimal digits > rax. pg_eval sends the question so: psql has nothing to obey in it (\! \o \copy :name `...`), nor our own SQL to close */
	.type	kit_hex, @function
kit_hex:
	pushq	%rbx
	movq	%rdi, %rbx
	call	strlen@PLT
	leaq	1(%rax,%rax), %rdi
	call	al_aalloc
	movq	%rax, %rdx
1:	movzbl	(%rbx), %ecx
	testl	%ecx, %ecx
	je	2f
	movl	%ecx, %esi
	shrl	$4, %ecx
	andl	$15, %esi
	leaq	hex_16(%rip), %rdi
	movzbl	(%rdi,%rcx), %ecx
	movb	%cl, (%rdx)
	movzbl	(%rdi,%rsi), %ecx
	movb	%cl, 1(%rdx)
	addq	$2, %rdx
	incq	%rbx
	jmp	1b
2:	movb	$0, (%rdx)
	popq	%rbx
	ret
	.size	kit_hex, .-kit_hex

/* What psql said that went wrong, rdi > rax: from where the server speaks on. 0 when it is only of psql: it may bring pieces of LYN_PG_DB, with its password */
	.type	kit_pg_said, @function
kit_pg_said:
	pushq	%rbx
	movq	%rdi, %rbx
	leaq	pg_line(%rip), %rsi		/* psql:<stdin>:12: ERROR:  ... */
	call	strstr@PLT
	testq	%rax, %rax
	je	3f
	addq	$13, %rax
1:	movzbl	(%rax), %ecx			/* the number of a line of ours says nothing to others */
	subl	$'0', %ecx
	cmpl	$10, %ecx
	jae	2f
	incq	%rax
	jmp	1b
2:	cmpw	$':'|' '<<8, (%rax)
	jne	9f
	leaq	2(%rax), %rbx
	leaq	pg_next(%rip), %rsi
	jmp	4f
3:	movq	%rbx, %rdi			/* the server did not let it in */
	leaq	pg_fatal(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	9f
	movq	%rax, %rbx
	leaq	pg_nl(%rip), %rsi
4:	movq	%rbx, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	5f
	movq	%rbx, %rdi
	call	strlen@PLT
	addq	%rbx, %rax
5:	cmpq	%rbx, %rax			/* without the ends of line at its end */
	jbe	9f
	movzbl	-1(%rax), %ecx
	cmpl	$10, %ecx
	je	6f
	cmpl	$13, %ecx
	jne	7f
6:	decq	%rax
	jmp	5b
7:	movb	$0, (%rax)
	movq	%rbx, %rax
	jmp	10f
9:	xorl	%eax, %eax
10:	popq	%rbx
	ret
	.size	kit_pg_said, .-kit_pg_said

/* Asks a program that Lyn calls and does not bring. The question goes by its input: no file of it for others to put a link at or to mix with theirs, and not in
 * the arguments, that every user sees in the list of processes. rdi what to run (pointers and a zero), rsi rdx rcx the three parts of the question, r8 what it
 * may be when it ends badly, r9d 1 when it is psql, and the server says why > "Tn|" and what it wrote, without the ends of line at its end */
	.type	kit_ask, @function
kit_ask:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$48, %rsp			/* 0 the three parts  24 where its errors go  28 how it ended  32 what it is */
	andq	$-16, %rsp
	movq	%rdi, %rbx
	movq	%rsi, (%rsp)
	movq	%rdx, 8(%rsp)
	movq	%rcx, 16(%rsp)
	movl	%r9d, 32(%rsp)
	movq	%r8, %r14
	call	tx_mem
	movl	%eax, %r12d
	testl	%eax, %eax
	js	.Lka_start
	xorl	%r13d, %r13d
1:	movl	%r12d, %edi
	movq	(%rsp,%r13,8), %rsi
	call	tx_feed
	testl	%eax, %eax
	jne	.Lka_start			/* half of a question is another question */
	incl	%r13d
	cmpl	$3, %r13d
	jb	1b
	movl	$-2, %eax
	cmpl	$0, 32(%rsp)
	je	11f
	call	tx_mem
	testl	%eax, %eax
	js	.Lka_start
11:	movl	%eax, 24(%rsp)
	movq	%rbx, %rdi
	movl	%r12d, %esi
	movl	%eax, %edx
	call	tx_run
	testq	%rax, %rax
	je	.Lka_start
	movq	(%rbx), %rsi
	cmpl	$127, %ecx
	je	.Lka_none
	testl	%ecx, %ecx
	jne	.Lka_bad
	movq	%rax, %rbx
	movq	%rdx, %r12
	movl	24(%rsp), %edi
	testl	%edi, %edi
	js	12f
	call	close@PLT
12:	movq	%r12, %rdx
2:	testq	%rdx, %rdx
	je	3f
	movzbl	-1(%rbx,%rdx), %eax
	cmpl	$10, %eax
	je	21f
	cmpl	$13, %eax
	jne	3f
21:	decq	%rdx
	jmp	2b
3:	movb	$0, (%rbx,%rdx)
	leaq	tn(%rip), %rdi
	movq	%rbx, %rsi
	call	al_acat
	movq	%rax, %r12
	movq	%rbx, %rdi
	call	free@PLT
	movq	%r12, %rax
	leaq	-32(%rbp), %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
.Lka_start:
	movq	(%rbx), %rsi
	leaq	e_start(%rip), %rdi
	jmp	9f
.Lka_none:
	leaq	e_none(%rip), %rdi
	jmp	9f
.Lka_bad:
	movl	%ecx, 28(%rsp)
	cmpl	$0, 32(%rsp)
	je	8f
	movl	24(%rsp), %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	lseek@PLT
	movl	$8192, %edi
	call	malloc@PLT
	movq	%rax, %r12
	movl	24(%rsp), %edi
	movq	%rax, %rsi
	movl	$8191, %edx
	call	read@PLT
	testq	%rax, %rax
	js	8f
	movb	$0, (%r12,%rax)
	movq	%r12, %rdi
	call	kit_pg_said
	testq	%rax, %rax
	je	8f
	movq	%rax, %rsi
	leaq	e_server(%rip), %rdi
	jmp	9f
8:	movl	28(%rsp), %edx
	movq	(%rbx), %rsi
	movq	%r14, %rcx
	leaq	e_ended(%rip), %rdi
9:	xorl	%eax, %eax
	call	al_die
	.size	kit_ask, .-kit_ask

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
sql_w:	.string	"w"
sql_prog: .string	"sqlite3"
sql_o1:	.string	"-safe"				/* the second wall: no files, no programs, no extensions */
sql_o2:	.string	"-batch"
sql_o3:	.string	"-json"
sql_o4:	.string	":memory:"
sql_why: .string "a mistake in the SQL, something that its safe mode refuses, or older than 3.37, that has no safe mode"
k_none:	.string	""
sh_fmt:	.string	"%s 2>/dev/null"
/* The question is data, never part of this text, and the server runs it as one single question that gives rows, in a transaction that only reads: COMMIT, SET and
 * two questions in one are refused before they run, and set_config() cannot turn it off, as something was asked before. That stops what writes in this
 * database. It does not stop functions that do something else, for whom may call them. A superuser may read and write files of the server
 * (pg_read_file, pg_file_write) and set things (pg_reload_conf); dblink writes by another connection; anybody may end sessions of their own user
 * (pg_terminate_backend). pg_eval is not a wall for who connects as superuser: connect as somebody who may only read.
 * `\;` sends all of it at once. With a password in LYN_PG_DB others see it in the list of processes: PGPASSWORD or ~/.pgpass are for that */
pg_pre:	.ascii	"\\set ON_ERROR_STOP 1\n\\set VERBOSITY terse\n"
	.ascii	"begin transaction read only\\;\n"
	.ascii	"set local client_encoding to 'UTF8'\\;\n"
	.ascii	"set local client_min_messages to error\\;\n"
	.ascii	"do $lyn$\n"
	.ascii	"declare r record; a text[]; o refcursor := 'lyn_answer';\n"
	.ascii	"begin\n"
	.string	"for r in execute pg_catalog.convert_from(pg_catalog.decode('"
pg_suf:	.ascii	"', 'hex'), 'UTF8') loop\n"
	.ascii	"a := pg_catalog.array_append(a, pg_catalog.row_to_json(r)::text);\n"
	.ascii	"end loop;\n"
	.ascii	"open o for select pg_catalog.concat('[', pg_catalog.array_to_string(a, E', \\n '), ']');\n"
	.ascii	"end $lyn$;\n"
	.string	"fetch all from lyn_answer;\n"
pg_line: .string "psql:<stdin>:"
pg_next: .string "\npsql:"
pg_nl:	.string	"\n"
pg_fatal: .string "FATAL:"
hex_16:	.string	"0123456789abcdef"
pg_env:	.string	"LYN_PG_DB"
pg_db:	.string	"postgres"
pg_prog: .string	"psql"
pg_o1:	.string	"-X"
pg_o2:	.string	"-q"
pg_o3:	.string	"-d"
pg_o5:	.string	"-t"
pg_o6:	.string	"-A"
pg_o7:	.string	"-f"
pg_o8:	.string	"-"				/* its input */
pg_why:	.string	"it could not ask the database (LYN_PG_DB, PGHOST, PGUSER...)"
html_path: .string	"/tmp/lyn_html_kit.html"
html_cmd:	.string	"\002tools/markup.lyn html"
css_path: .string	"/tmp/lyn_css_kit.css"
css_cmd:	.string	"\002tools/markup.lyn css"
e_arity: .string	"kit: arity"
e_str:	.string	"kit: need Str args"
e_int:	.string	"kit: need Int args"
e_bad:	.string	"kit: bad char 0x%02x at offset %ld (shell metacharacters ' \" ; | & ` $ and newline are rejected)"
e_poly:	.string	"E541: removed: no other languages or browsers inside Lyn — author in Lyn (sql/net/pg hosts remain)"
e_run:	.string	"kit: child failed"
e_start: .string "kit: child failed: cannot start %s"
e_none:	.string	"kit: child failed: %s is not in PATH. Lyn calls it and does not bring it"
e_ended: .string "kit: child failed: %s ended with %d: %s"
e_server: .string "kit: pg_eval: %s"
e_dot:	.string	"kit: sql_eval: line %d starts with a dot: sqlite3 would take it as an order. Inside of a text, write char(10)||'.'"
e_sql:	.string	"kit: sql open"
e_assert: .string	"assert failed"
e_kitio: .string	"E311: kit needs / io"
e_kitfs: .string	"E311: html_write/css_write needs / fs"
	.section	.note.GNU-stack,"",@progbits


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
	ALW	fopen, fopen@PLT
	ALW	fclose, fclose@PLT
	ALW	fread, fread@PLT
/* rdi a name of C's mathematics > rax our function for it (mathf.S), 0 when we have none. For ffi_sym(0,"sin"): no library is opened */
	.text
	.globl	math_sym
math_sym:
	subq	$8, %rsp
	cmpl	$'l'|'o'<<8|'g'<<16, (%rdi)
	jne	1f
	leaq	n_ln(%rip), %rdi		/* log is ln */
1:	call	ma_find
	testq	%rax, %rax
	je	2f
	movq	8(%rax), %rax
2:	addq	$8, %rsp
	ret
	ALW	popen, popen@PLT
	ALW	pclose, pclose@PLT
	ALW	system, system@PLT
	ALW	nanosleep, nanosleep@PLT
	ALW	die, die
	ALW	fn_call, fn_call
	ALW	find_fn, find_fn
	ALW	acat, acat
	ALW	astr, astr
	ALW	aalloc, aalloc

/* ---- user-fn name bloom (4096 bits) for #535 ---- */
	.text
/* ucb_hash(name) -> eax in [0,32768) */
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
	andl	$32767, %eax
	ret
/* ucb_may(name) > eax 0 when no function of the program has that name. It may say 1 when none has it */
	.globl	ucb_may, ucb_n
	.type	ucb_may, @function
ucb_may:
	pushq	%rdi
	movl	nfns(%rip), %eax
	cmpl	%eax, ucb_n(%rip)
	je	1f
	call	ucb_rebuild
	movq	(%rsp), %rdi
1:	call	ucb_hash
	movl	%eax, %ecx
	shrl	$3, %eax
	andl	$7, %ecx
	leaq	ucb_bits(%rip), %rdx
	movzbl	(%rdx,%rax), %eax
	shrl	%cl, %eax
	andl	$1, %eax
	popq	%rdi
	ret
/* rebuild from fns table (plain names at +8 of 96-byte entries) */
ucb_rebuild:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	leaq	ucb_bits(%rip), %rdi
	xorl	%esi, %esi
	movl	$4096, %edx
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
ucb_bits:	.zero	4096
ucb_n:		.zero	4
	.text
