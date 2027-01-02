/* Real host kits for Lyn FE. What they give comes from outside: --check follows that (docs/MARKS.md), the text has no letters of it.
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
	cmpl	$6, %eax
	jne	.Lkits
	movq	16(%rbx), %rdi
	call	kg_call
	jmp	.Lret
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
	jne	.Lcore_again
	movl	$2, %edi
	xorl	%esi, %esi
	call	cs_note
	jmp	.Lcore_direct
.Lucb_no:

	leaq	kg_ad(%rip), %rax		/* what works out derivatives has more than one owner: its arguments are looked at before */
	call	kg_in
	testq	%rax, %rax
	je	1f
	movq	%rax, %rdi
	orl	$1, kg_only(%rip)
	call	kg_call
1:	movq	%r15, %rdi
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

.Lcore:
	call	kg_find
	testq	%rax, %rax
	je	2f
	movq	%rax, %rbx
	movq	%rax, %rsi
	movl	$6, %edi
	call	cs_note
	movq	%rbx, %rdi
	call	kg_call
	jmp	.Lret
2:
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
.Lcore_again:					/* another module has a function with that name */
	movq	%r14, %rdi			/* those that are made here, and not in the core */
	call	sp_row
	testq	%rax, %rax
	je	1f
	pushq	%r15
	subq	$8, %rsp
	call	*8(%rax)
	addq	$8, %rsp
	popq	%r15
	jmp	.Lret
1:
	call	kg_find
	testq	%rax, %rax
	je	.Lcore_direct
	movq	%rax, %rdi
	call	kg_call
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
	leaq	k_sql(%rip), %rax
	movq	%rax, k_who(%rip)
	movq	%rbx, %rdi
	call	kit_no_dots
	movq	%rbx, %rdi
	call	kit_sqlite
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
	call	kit_popen_text
	addq	$2048, %rsp
	jmp	.Lsetstr

.Lpg:
	call	kit_arg1_str
	movq	%rax, %rbx
	leaq	k_pg(%rip), %rax
	movq	%rax, k_who(%rip)
	movq	%rbx, %rdi
	leaq	pg_whole(%rip), %rsi
	call	kit_psql
	jmp	.Lsetstr

/* http_get(url): tools/fetch.lyn asks for it, and has the limits. The address is an argument of a program that starts without a shell */
	.globl	h_http_get
h_http_get:
	pushq	%rbx
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	leaq	1+k_fetch(%rip), %rdi
	call	self_need
	movq	%rbx, %rdi
	call	kit_fetch
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	popq	%rbx
	ret
.Lhtml:
	leaq	k_is_html(%rip), %r8
	jmp	1f
.Lcss:
	leaq	k_is_css(%rip), %r8
1:	pushq	%r8
	call	kit_arg1_str
	popq	%r8
	movq	%rax, %rbx
	leaq	1+k_markup(%rip), %rdi
	pushq	%r8
	pushq	%r8
	call	self_need
	popq	%r8
	popq	%r8
	subq	$32, %rsp
	leaq	k_markup(%rip), %rax		/* this same program runs it (native_try) */
	movq	%rax, (%rsp)
	movq	%r8, 8(%rsp)
	movq	$0, 16(%rsp)
	movq	%rsp, %rdi
	leaq	k_none(%rip), %rsi
	movq	%rbx, %rdx
	leaq	k_none(%rip), %rcx
	leaq	k_markwhy(%rip), %r8
	xorl	%r9d, %r9d
	call	kit_ask
	addq	$32, %rsp
	jmp	.Lsetstr

.Lhwrite:
	call	kit_arg2_str
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	kit_write
	testl	%eax, %eax
	js	.Lsqlfail
	movq	%rbx, %rdi
	call	al_astr
	jmp	.Lsetstr

.Lcwrite:
	call	kit_arg2_str
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	kit_write
	testl	%eax, %eax
	js	.Lsqlfail
	movq	%rbx, %rdi
	call	al_astr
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
	movl	$1, %edi
	call	sp_need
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

/* r14 a name > rax what it takes, a letter for each argument, 0 when it is not in kg_tab */
	.type	kg_find, @function
kg_find:
	leaq	kg_tab(%rip), %rax
kg_in:						/* the same in the table rax */
	pushq	%rbx
	movq	%rax, %rbx
1:	cmpb	$0, (%rbx)
	je	8f
	movq	%rbx, %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	movl	%eax, %ecx
2:	incq	%rbx				/* past the name */
	cmpb	$0, -1(%rbx)
	jne	2b
	movq	%rbx, %rax
	testl	%ecx, %ecx
	je	9f
3:	incq	%rbx				/* and past what it takes */
	cmpb	$0, -1(%rbx)
	jne	3b
	jmp	1b
8:	xorl	%eax, %eax
9:	popq	%rbx
	ret
	.size	kg_find, .-kg_find

/* a call of the core as kit_call has it (r12d r13 r14 r15), with what it takes at rdi: the core does not look at the kinds of its arguments, so
 * they are looked at here, each one once, and it gets them as values */
	.type	kg_call, @function
kg_call:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r13
	subq	$352, %rsp			/* 0 the arguments, 40 what they are in a call, 128 their values, 328 which */
	andq	$-16, %rsp
	movq	%rdi, %rbx
	call	strlen@PLT
	cmpl	%r12d, %eax
	jne	8f
	movq	$0, 328(%rsp)
1:	movq	328(%rsp), %rdi
	cmpl	%r12d, %edi
	jge	7f
	leaq	(%rdi,%rdi,4), %rdx
	leaq	128(%rsp,%rdx,8), %rdx
	movq	%rdi, %rcx
	shlq	$4, %rcx
	leaq	40(%rsp,%rcx), %rcx
	movq	$16, (%rcx)
	movq	%rdx, 8(%rcx)
	movq	%rcx, (%rsp,%rdi,8)
	call	sp_eval
	movq	328(%rsp), %rdi
	leaq	(%rdi,%rdi,4), %rdx
	leaq	128(%rsp,%rdx,8), %rdx
	movl	(%rdx), %ecx			/* what it is */
	movzbl	(%rbx,%rdi), %eax
	leaq	kg_i(%rip), %rsi
	cmpl	$'i', %eax
	jne	2f
	cmpl	$1, %ecx
	je	6f
	jmp	9f
2:	leaq	kg_s(%rip), %rsi
	cmpl	$'S', %eax
	je	21f
	cmpl	$'s', %eax
	jne	3f
21:	cmpl	$2, %ecx
	je	6f
	jmp	9f
3:	leaq	kg_l(%rip), %rsi
	cmpl	$'l', %eax
	jne	4f
	cmpl	$4, %ecx
	je	6f
	jmp	9f
4:	leaq	kg_u(%rip), %rsi
	cmpl	$'u', %eax
	jne	5f
	decl	%ecx
	cmpl	$1, %ecx
	jbe	6f
	incl	%ecx
	jmp	9f
5:	leaq	kg_m(%rip), %rsi
	cmpl	$'m', %eax
	jne	51f
	cmpl	$12, %ecx
	je	6f
	jmp	9f
51:	leaq	kg_f(%rip), %rsi
	cmpl	$'f', %eax
	jne	52f
	cmpl	$5, %ecx
	je	6f
	jmp	9f
52:	leaq	w_n(%rip), %rsi
	cmpl	$'n', %eax
	jne	53f
	cmpl	$1, %ecx			/* and those that carry a derivative */
	je	6f
	cmpl	$5, %ecx
	je	6f
	cmpl	$11, %ecx
	je	6f
	cmpl	$13, %ecx
	je	6f
	jmp	9f
53:	cmpl	$'g', %eax
	jne	55f
	leaq	kg_fn(%rip), %rsi
	cmpl	$7, %ecx
	je	6f
	cmpl	$9, %ecx
	je	6f
	cmpl	$10, %ecx
	je	6f
	cmpl	$2, %ecx			/* its name */
	jne	9f
	movq	16(%rdx), %rdi
	movq	%rdi, 336(%rsp)
	call	find_fn
	testq	%rax, %rax
	jne	6f
	movq	336(%rsp), %rdi
	call	sp_row
	testq	%rax, %rax
	jne	6f
	movq	336(%rsp), %rdi
	call	cs_core
	testl	%eax, %eax
	jne	6f
	movq	336(%rsp), %rdi
	call	ma_find
	testq	%rax, %rax
	jne	6f
	leaq	kg_nofn(%rip), %rdi
	movq	336(%rsp), %rsi
	xorl	%eax, %eax
	call	al_die
55:	cmpl	$'w', %eax
	jne	6f
	movq	%rdx, %rdi
	call	kg_intent
	testl	%eax, %eax
	jne	6f
	movl	128(%rsp), %ecx
	leaq	kg_w(%rip), %rsi
	jmp	9f
6:	incq	328(%rsp)
	jmp	1b
7:	btrl	$0, kg_only(%rip)		/* only to look */
	jc	71f
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%rsp, %rdx
	movl	%r12d, %ecx
	call	surf_host_call
	testl	%eax, %eax
	jne	71f
	cmpb	$'S', (%rbx)
	je	72f
	movq	%r15, %rdi
	movq	%r14, %rsi
	movq	%rsp, %rdx
	movl	%r12d, %ecx
	call	kit_core
	jmp	71f
72:	leaq	kg_none(%rip), %rdi
	movq	%r14, %rsi
	xorl	%eax, %eax
	call	al_die
71:	leaq	-16(%rbp), %rsp
	popq	%r13
	popq	%rbx
	popq	%rbp
	ret
8:	leaq	kg_many(%rip), %rdi
	movq	%r14, %rsi
	movl	%eax, %edx
	movl	%r12d, %ecx
	xorl	%eax, %eax
	call	al_die
9:	movl	328(%rsp), %edi
	incl	%edi
/* the argument edi, from 1, of the function r14, that takes rsi, is ecx */
	.globl	kg_wrong
kg_wrong:
	pushq	%rdi
	movl	%ecx, %edi
	call	kg_kind
	popq	%rcx
	movq	%rax, %r8
	movq	%rsi, %rdx
	movq	%r14, %rsi
	leaq	kg_no(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	kg_call, .-kg_call

/* is the value rdi what intent() makes, with a text, a number, two texts and an I? > eax 1. Who has one takes its fields by their place */
	.globl	kg_intent
	.type	kg_intent, @function
kg_intent:
	cmpl	$6, (%rdi)
	jne	8f
	cmpl	$5, 32(%rdi)
	jne	8f
	pushq	24(%rdi)
	movq	16(%rdi), %rdi
	leaq	kg_int(%rip), %rsi
	call	strcmp@PLT
	popq	%rdx
	testl	%eax, %eax
	jne	8f
	cmpl	$2, 8(%rdx)
	jne	8f
	cmpl	$2, 104(%rdx)
	jne	8f
	cmpl	$2, 152(%rdx)
	jne	8f
	cmpl	$1, 200(%rdx)
	jne	8f
	movl	$1, %eax
	cmpl	$1, 56(%rdx)
	je	9f
	cmpl	$5, 56(%rdx)
	je	9f
8:	xorl	%eax, %eax
9:	ret
	.size	kg_intent, .-kg_intent

	.local	kg_only
	.comm	kg_only, 4, 4
/* edi what a value is > rax how it is said. The others are kept */
	.globl	kg_kind
	.type	kg_kind, @function
kg_kind:
	leaq	kg_kinds(%rip), %rax
	cmpl	$12, %edi
	ja	2f
1:	decl	%edi
	js	3f
11:	incq	%rax
	cmpb	$0, -1(%rax)
	jne	11b
	jmp	1b
2:	leaq	kg_kinds(%rip), %rax
3:	ret
	.size	kg_kind, .-kg_kind
	.section	.rodata
kg_kinds: .string "something else", "I", "S", "B", "L", "F", "a record", "a function", "None, or a value of an enum", "a function", "a function", "F", "M"
kg_i:	.string	"I"
kg_s:	.string	"S"
kg_l:	.string	"L"
kg_u:	.string	"S or I"
kg_w:	.string	"an intent with a text, a number, two texts and an I"
kg_int:	.string	"Intent"
kg_no:	.string	"E319: `%s` takes %s as argument %d, and here it gets %s"
	.globl	kg_many
kg_many: .string "E303: %s takes %d arguments, not %d"
kg_m:	.string	"M"
kg_f:	.string	"F"
kg_fn:	.string	"a function"
kg_none: .string "E517: `%s` cannot make anything of what it gets"
kg_nofn: .string "E300: there is no function `%s`"
kg_ad:	.string	"grad", "gn", "grad_rev", "gn", "jvp", "gnn", "vjp", "gnn"
	.byte	0
kg_tab:						/* i I  s S  l L  m M  f F  g a function, or its name  n I or F  S as s, and nobody else knows what to do with a bad one  u S or I  w an Intent  . anything */
	.string	"range", "ii", "str_format", "su", "map_set", "ms.", "list_map", "lg", "list_filter", "lg", "json_parse", "s", "intent_parse", "S", "str_float", "f"
	.string	"env_get", "s", "intent_k", "s", "read_file", "s", "read_file_soft", "s", "write_file", "ss"
	.string	"abs", "i", "clamp", "iii", "list_sum", "l", "list_rev", "l", "list_pop", "l", "list_set", "li.", "list_slice", "lii"
	.string	"str_len", "s", "str_concat", "ss", "join3", "sss", "str_slice", "sii", "str_contains", "ss"
	.string	"wire_inbox_put", "s", "wire_out", "sussu", "h_offer", "suu", "handshake_offer", "suu", "h_claim", "s", "handshake_claim", "s"
	.string	"intent_wire", "w"
	.byte	0
	.text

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
	.irp	n, print, str_slice, str_contains, str_concat, str_len, abs, clamp, list_sum, list_rev, speak_k_sum, speak_k_r_sum, speak_k_ok, speak_k_ping, speak_k_pong, speak_k_goal, speak_k_step, speak_r_I, speak_r_S, speak_r_U, speak_b_none, join3, read_file, read_file_soft, write_file, env_get, intent_k, taint, dbg, is_tainted, epi_tag, epi_unwrap, verify_gate, http_get, wire_inbox_put, wire_inbox_last, h_offer, handshake_offer, h_claim, handshake_claim, h_clear, handshake_clear, wire_out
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


.Lsqlfail:
	leaq	e_sql(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lafail:
	movq	(%r13), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	val_of_al
	leaq	(%rsp), %rdi
	call	ja_text
	movq	%rax, %rsi
	leaq	e_assert1(%rip), %rdi
	xorl	%eax, %eax
	call	die
	addq	$48, %rsp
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
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	addq	$8, %rsp
	ret
	.size	kit_arg1_str, .-kit_arg1_str

/* html_write/css_write: path in rbx, body in r12 */
	.type	kit_arg2_str, @function
kit_arg2_str:
	subq	$8, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_args
	movq	%rax, %r12
	addq	$8, %rsp
	ret
	.size	kit_arg2_str, .-kit_arg2_str

/* an I, or a B as one (#540) */
	.type	kit_arg_num, @function
kit_arg_num:
	subq	$56, %rsp
	movq	%rsp, %rdx
	call	sp_eval
	movl	(%rsp), %eax
	andl	$-3, %eax
	cmpl	$1, %eax
	jne	1f
	movq	8(%rsp), %rax
	addq	$56, %rsp
	ret
1:	leaq	w_ib(%rip), %rsi
	jmp	sp_wrong
	.size	kit_arg_num, .-kit_arg_num

	.type	kit_arg1_int, @function
kit_arg1_int:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	kit_arg_num
	addq	$8, %rsp
	ret
	.size	kit_arg1_int, .-kit_arg1_int

	.type	kit_arg2_int, @function
kit_arg2_int:
	subq	$8, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	kit_arg_num
	movq	%rax, %rbx
	movl	$1, %edi
	call	kit_arg_num
	movq	%rax, %r12
	addq	$8, %rsp
	ret
	.size	kit_arg2_int, .-kit_arg2_int

/* write path=rdi, body=rsi. The new bytes go beside the file, then the name is replaced,
 * so a stop in the middle leaves the old file or the new one complete (#991).
 * A link is followed, and the file it names is the one replaced, as fopen does; the mode of the file that was there is kept.
 * The path is copied first: its folder is cut from the copy to sync it, never from the string of the program. */
	.globl	kit_write
	.type	kit_write, @function
kit_write:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r15			/* the path as given */
	movq	%rsi, %rbx			/* body */
	xorl	%r13d, %r13d			/* the path that is written: a copy, or what a link leads to */
	xorl	%r14d, %r14d			/* the name beside it */
	movl	$-1, %r12d			/* the mode to keep, -1 a new file */
	subq	$160, %rsp			/* 0 stat, 144 the path that is written */
	movq	%r15, %rdi
	movq	%rsp, %rsi
	call	al_lstat
	testl	%eax, %eax
	jne	1f
	movl	24(%rsp), %edx
	andl	$61440, %edx
	cmpl	$40960, %edx			/* S_IFLNK */
	jne	1f
	movq	%r15, %rdi
	xorl	%esi, %esi
	call	al_realpath
	testq	%rax, %rax
	jne	9f
	/* a link to nothing: the file it names is made, as fopen does */
	movq	%r15, %rdi
	movq	%rsp, %rsi
	movl	$144, %edx
	call	al_readlink
	testq	%rax, %rax
	jle	.Lkw_fail
	cmpq	$144, %rax
	jge	.Lkw_fail
	movb	$0, (%rsp,%rax)
	cmpb	$'/', (%rsp)
	je	10f
	movq	%r15, %rdi
	call	al_strlen
	leaq	146(%rax), %rdi
	call	al_malloc
	testq	%rax, %rax
	je	.Lkw_fail
	movq	%rax, %r13
	movq	%r13, %rdi
	movq	%r15, %rsi
	call	al_strcpy
	movq	%r13, %rdi
	call	al_strlen
	movq	%rax, %rcx
11:	testq	%rcx, %rcx
	je	12f
	decq	%rcx
	cmpb	$'/', (%r13,%rcx)
	jne	11b
	movb	$0, (%r13,%rcx)
	jmp	13f
12:	leaq	sql_dot(%rip), %rsi
	movq	%r13, %rdi
	call	al_strcpy
13:	movq	%r13, %rdi
	leaq	sql_slash(%rip), %rsi
	call	al_strcat
	movq	%r13, %rdi
	movq	%rsp, %rsi
	call	al_strcat
	jmp	1f
10:	leaq	1(%rax), %rdi
	call	al_malloc
	testq	%rax, %rax
	je	.Lkw_fail
	movq	%rax, %r13
	movq	%r13, %rdi
	movq	%rsp, %rsi
	call	al_strcpy
	jmp	1f
9:	movq	%rax, %r13
1:	testq	%r13, %r13
	jne	2f
	movq	%r15, %rdi
	call	al_strlen
	leaq	1(%rax), %rdi
	call	al_malloc
	testq	%rax, %rax
	je	.Lkw_fail
	movq	%rax, %r13
	movq	%r13, %rdi
	movq	%r15, %rsi
	call	al_strcpy
2:	movq	%r13, 144(%rsp)
	movq	%r15, 152(%rsp)			/* the path as given, kept: r15 is used below */
	/* a pipe or a device is written where it is: a new name cannot replace it */
	movq	%r13, %rdi
	movq	%rsp, %rsi
	call	al_stat
	movl	%eax, %ecx
	movl	24(%rsp), %edx
	testl	%ecx, %ecx
	jne	3f
	movl	%edx, %r12d
	andl	$4095, %r12d
	andl	$61440, %edx			/* S_IFMT */
	cmpl	$32768, %edx			/* S_IFREG */
	jne	.Lkw_direct
	jmp	.Lkw_tmp
3:	/* the resolved path is not there. A link whose target cannot be opened as a file (a pipe by /proc/self/fd) is written where it is */
	movq	152(%rsp), %rdi
	movq	%rsp, %rsi
	call	al_lstat
	testl	%eax, %eax
	jne	.Lkw_tmp
	movl	24(%rsp), %edx
	andl	$61440, %edx
	cmpl	$40960, %edx
	je	.Lkw_direct
.Lkw_tmp:
	movq	%r13, %rdi
	call	al_strlen
	movq	%rax, %r15
	leaq	32(%rax), %rdi
	call	al_malloc
	testq	%rax, %rax
	je	.Lkw_fail
	movq	%rax, %r14
	movq	%r14, %rdi
	movq	%r13, %rsi
	call	al_strcpy
	call	al_getpid
	movl	%eax, %ecx
	leaq	(%r14,%r15), %rdi
	movl	$32, %esi
	leaq	sql_tmp(%rip), %rdx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%r14, %rdi
	leaq	sql_w(%rip), %rsi
	call	al_fopen
	testq	%rax, %rax
	je	.Lkw_drop
	movq	%rax, %r15
	movq	%rbx, %rdi
	movq	%r15, %rsi
	call	al_fputs
	cmpl	$0, %eax
	js	.Lkw_bad
	movq	%r15, %rdi
	call	al_fflush
	testl	%eax, %eax
	jne	.Lkw_bad
	cmpl	$0, %r12d
	js	3f
	movq	%r15, %rdi
	call	al_fileno
	movl	%eax, %edi
	movl	%r12d, %esi
	call	al_fchmod
	testl	%eax, %eax
	jne	.Lkw_bad
3:	movq	%r15, %rdi
	call	al_fileno
	movl	%eax, %edi
	call	al_fsync
	testl	%eax, %eax
	jne	.Lkw_bad
	movq	%r15, %rdi
	call	al_fclose
	movq	%r14, %rdi
	movq	%r13, %rsi
	call	al_rename
	testl	%eax, %eax
	jne	.Lkw_drop
	/* the folder, so the new name stays */
	movq	%r13, %rdi
	call	al_strlen
	movq	%rax, %r12
4:	testq	%r12, %r12
	je	6f
	decq	%r12
	cmpb	$'/', (%r13,%r12)
	jne	4b
	movb	$0, (%r13,%r12)
	movq	%r13, %rdi
	testq	%r12, %r12
	jne	7f
	leaq	sql_root(%rip), %rdi
	jmp	7f
6:	leaq	sql_dot(%rip), %rdi
7:	movl	$65536, %esi			/* O_RDONLY|O_DIRECTORY */
	xorl	%eax, %eax
	call	al_open
	cmpl	$0, %eax
	js	8f
	movl	%eax, %r12d
	movl	%r12d, %edi
	call	al_fsync
	movl	%r12d, %edi
	call	al_close
8:	xorl	%eax, %eax
	jmp	.Lkw_out
.Lkw_bad:
	movq	%r15, %rdi
	call	al_fclose
.Lkw_drop:
	testq	%r14, %r14
	je	.Lkw_fail
	movq	%r14, %rdi
	call	al_unlink
.Lkw_fail:
	movl	$-1, %eax
	jmp	.Lkw_out
.Lkw_direct:
	/* the path as given: a pipe or a device, also by /proc/self/fd, is written where it is */
	movq	152(%rsp), %rdi
	leaq	sql_w(%rip), %rsi
	call	al_fopen
	testq	%rax, %rax
	je	.Lkw_fail
	movq	%rax, %r15
	movq	%rbx, %rdi
	movq	%r15, %rsi
	call	al_fputs
	movl	%eax, %r12d
	movq	%r15, %rdi
	call	al_fclose
	xorl	%eax, %eax
	cmpl	$0, %r12d
	jns	.Lkw_out
	movl	$-1, %eax
.Lkw_out:
	movl	%eax, 152(%rsp)
	movq	%r14, %rdi
	call	al_free
	movq	%r13, %rdi
	call	al_free
	movl	152(%rsp), %eax
	addq	$160, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	kit_write, .-kit_write

/* sql_eval is for questions that the program wrote whole: what comes from outside goes as a value of sql_ask, below.
 * What the walls of both leave open: the safe mode of sqlite3 (3.45) lets a question read files of this user with fsdir(), a table that its program has:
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
3:	movl	%esi, %edx
	movq	k_who(%rip), %rsi
	leaq	e_dot(%rip), %rdi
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

/* what sqlite3 says to the text rdi > rax */
	.type	kit_sqlite, @function
kit_sqlite:
	pushq	%rbx
	movq	%rdi, %rbx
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
	popq	%rbx
	ret
	.size	kit_sqlite, .-kit_sqlite

/* sql_ask: sqlite3 3.55 ends .parameter with 1 and says nothing. A real mistake still writes on stderr. */
	.type	kit_sqlite_ask, @function
kit_sqlite_ask:
	pushq	%rbx
	movq	%rdi, %rbx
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
	movl	$3, %r9d
	call	kit_ask
	addq	$48, %rsp
	popq	%rbx
	ret
	.size	kit_sqlite_ask, .-kit_sqlite_ask

/* what PostgreSQL says to the question rdi, with rsi what goes after it in the text of ours > rax */
	.type	kit_psql, @function
kit_psql:
	pushq	%rbx
	pushq	%r12
	movq	%rsi, %r12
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
	movq	%r12, %rcx
	leaq	pg_why(%rip), %r8
	movl	$1, %r9d
	call	kit_ask
	addq	$80, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	kit_psql, .-kit_psql

/* ---- sql_ask(question, values) and pg_ask(question, values): the values go apart ------------------------------------------------------------------
 * sql_eval and pg_eval are for questions that the program wrote whole. Whatever comes from outside is a value here: ? in the question for sqlite3, $1 $2 for
 * PostgreSQL. A value never touches the text of the question: a text goes as hexadecimal digits, in a line of ours, to the table where the shell of sqlite3
 * looks for its parameters, or to the USING of plpgsql; so there is nothing in it for the shell, nor for the SQL. All of it goes by the input, as in *_eval.
 * A value is I, F, B, S or None (NULL). sqlite3 has no B: it is 1 or 0. PostgreSQL gets int8, float8, bool and text, and does not guess: $1::date.
 * To count the marks the question is read here: texts, names and comments are skipped as each engine does. A mistake in that would be a wrong count, no more. */
	.local	kb_at, kb_n, kb_room, kb_used
	.comm	kb_at, 8, 8
	.comm	kb_n, 8, 8
	.comm	kb_room, 8, 8
	.comm	kb_used, 8192, 16			/* a bit for each $n that is in the question */

/* rsi, rdx bytes: to the end of what is being written. rbx rbp r12-r15 are kept */
	.type	kb_add, @function
kb_add:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rsi, %rbx
	movq	%rdx, %r12
	movq	kb_n(%rip), %rax
	leaq	1(%rax,%rdx), %rax
	cmpq	kb_room(%rip), %rax
	jbe	1f
	leaq	4096(%rax,%rax), %rsi
	movq	%rsi, kb_room(%rip)
	movq	kb_at(%rip), %rdi
	call	realloc@PLT
	testq	%rax, %rax
	je	.Lpbad
	movq	%rax, kb_at(%rip)
1:	movq	kb_at(%rip), %rdi
	addq	kb_n(%rip), %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	call	memcpy@PLT
	addq	%r12, kb_n(%rip)
	movq	kb_at(%rip), %rax
	movq	kb_n(%rip), %rcx
	movb	$0, (%rax,%rcx)
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
kb_text:					/* rsi a text */
	pushq	%rsi
	movq	%rsi, %rdi
	call	strlen@PLT
	popq	%rsi
	movq	%rax, %rdx
	jmp	kb_add
	.size	kb_add, .-kb_add

/* al a letter > ZF 0 it goes on with a name (letters, digits, _, $ and all above 127) */
	.type	kb_word, @function
kb_word:
	cmpb	$'$', %al
	je	1f
kb_word1:					/* the same without $ */
	cmpb	$'_', %al
	je	1f
	testb	%al, %al
	js	1f
	leal	-'0'(%rax), %ecx
	cmpb	$9, %cl
	jbe	1f
	movl	%eax, %ecx
	orl	$32, %ecx
	subl	$'a', %ecx
	cmpb	$25, %cl
	jbe	1f
	xorl	%ecx, %ecx
	ret
1:	movl	$1, %ecx
	testl	%ecx, %ecx
	ret
	.size	kb_word, .-kb_word

/* What both read in the same way. rbx where > rbx after a text, a name between " ", or a comment of one line; CF it was none of them. r8 the end of what
 * was closed. rax rcx are lost */
	.type	kb_over, @function
kb_over:
	movzbl	(%rbx), %eax
	cmpb	$39, %al
	je	1f
	cmpb	$'"', %al
	je	1f
	cmpw	$'-'|'-'<<8, (%rbx)
	je	3f
	stc
	ret
1:	incq	%rbx				/* two together inside of it are one text after another: the same for who counts */
2:	movzbl	(%rbx), %ecx
	testl	%ecx, %ecx
	je	4f
	incq	%rbx
	cmpb	%al, %cl
	jne	2b
	clc
	ret
3:	movzbl	(%rbx), %ecx
	testl	%ecx, %ecx
	je	4f
	incq	%rbx
	cmpb	$10, %cl
	jne	3b
4:	clc
	ret
	.size	kb_over, .-kb_over

/* rdi a question for sqlite3 > eax how many marks. It is written again with their numbers, ?1 ?2: they go on from one statement to the next one */
	.type	kb_sqlite, @function
kb_sqlite:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$40, %rsp
	movq	%rdi, %rbx
	movq	%rdi, %rbp			/* from here on nothing is written yet */
	xorl	%r12d, %r12d
1:	movzbl	(%rbx), %eax
	testl	%eax, %eax
	je	9f
	call	kb_over
	jnc	1b
	cmpb	$'`', %al
	je	2f
	cmpb	$'[', %al
	je	3f
	cmpw	$'/'|'*'<<8, (%rbx)
	je	4f
	cmpb	$'?', %al
	je	6f
	cmpb	$':', %al
	je	5f
	cmpb	$'@', %al
	je	5f
	cmpb	$'$', %al
	je	5f
	call	kb_word
	je	11f
10:	incq	%rbx
	movzbl	(%rbx), %eax
	call	kb_word
	jne	10b
	jmp	1b
11:	incq	%rbx
	jmp	1b
2:	movl	$'`', %ecx
	jmp	31f
3:	movl	$']', %ecx
31:	incq	%rbx
32:	movzbl	(%rbx), %eax
	testl	%eax, %eax
	je	9f
	incq	%rbx
	cmpb	%cl, %al
	jne	32b
	jmp	1b
4:	addq	$2, %rbx
41:	cmpb	$0, (%rbx)
	je	9f
	incq	%rbx
	cmpw	$'*'|'/'<<8, -1(%rbx)
	jne	41b
	incq	%rbx
	jmp	1b
5:	movzbl	1(%rbx), %eax			/* :name @name $name: sqlite3 would take them as NULL */
	call	kb_word
	je	11b
	jmp	.Lkb_named
6:	movzbl	1(%rbx), %eax
	leal	-'0'(%rax), %ecx
	cmpb	$9, %cl
	jbe	.Lkb_named
	movq	%rbp, %rsi
	movq	%rbx, %rdx
	subq	%rbp, %rdx
	call	kb_add
	incl	%r12d
	incq	%rbx
	movq	%rbx, %rbp
	movq	%rsp, %rdi
	movl	$32, %esi
	leaq	ka_mark(%rip), %rdx
	movl	%r12d, %ecx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rsi
	call	kb_text
	jmp	1b
9:	movq	%rbp, %rsi
	call	kb_text
	movl	%r12d, %eax
	addq	$40, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
.Lkb_named:
	movq	%rbx, %rcx
	movl	$12, %edx
	leaq	e_named(%rip), %rdi
	jmp	.Lka_die
	.size	kb_sqlite, .-kb_sqlite

/* rdi a question for PostgreSQL > eax the highest $n; kb_used which ones there are */
	.type	kb_postgres, @function
kb_postgres:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	leaq	kb_used(%rip), %rdi
	xorl	%esi, %esi
	movl	$8192, %edx
	call	memset@PLT
	xorl	%r12d, %r12d
1:	movzbl	(%rbx), %eax
	testl	%eax, %eax
	je	9f
	call	kb_over
	jnc	1b
	cmpw	$'/'|'*'<<8, (%rbx)
	je	4f
	cmpb	$'$', %al
	je	5f
	call	kb_word1
	je	11f
	movq	%rbx, %r8
10:	incq	%rbx
	movzbl	(%rbx), %eax
	call	kb_word
	jne	10b
	cmpb	$39, %al			/* E'...': \' does not end it */
	jne	1b
	leaq	1(%r8), %rcx
	cmpq	%rcx, %rbx
	jne	1b
	movzbl	(%r8), %ecx
	orl	$32, %ecx
	cmpb	$'e', %cl
	jne	1b
2:	incq	%rbx
	movzbl	(%rbx), %eax
	testl	%eax, %eax
	je	9f
	cmpb	$39, %al
	je	11f
	cmpb	$92, %al
	jne	2b
	incq	%rbx
	cmpb	$0, (%rbx)
	jne	2b
	jmp	9f
11:	incq	%rbx
	jmp	1b
4:	xorl	%ecx, %ecx			/* they go one inside of another */
41:	cmpb	$0, (%rbx)
	je	9f
	cmpw	$'/'|'*'<<8, (%rbx)
	je	42f
	cmpw	$'*'|'/'<<8, (%rbx)
	je	43f
	incq	%rbx
	jmp	41b
42:	incl	%ecx
	addq	$2, %rbx
	jmp	41b
43:	addq	$2, %rbx
	decl	%ecx
	jne	41b
	jmp	1b
5:	movzbl	1(%rbx), %eax
	leal	-'0'(%rax), %ecx
	cmpb	$9, %cl
	ja	7f
	xorl	%edx, %edx
6:	incq	%rbx
	movzbl	(%rbx), %eax
	leal	-'0'(%rax), %ecx
	cmpb	$9, %cl
	ja	61f
	leal	(%rdx,%rdx,4), %edx
	leal	(%rcx,%rdx,2), %edx
	andl	$0xff, %ecx
	cmpl	$65535, %edx
	jbe	6b
	movl	$65535, %edx
	jmp	6b
61:	cmpl	%r12d, %edx
	cmoval	%edx, %r12d
	leaq	kb_used(%rip), %rcx
	btsl	%edx, (%rcx)
	jmp	1b
7:	movq	%rbx, %r8			/* $$ ... $$ or $name$ ... $name$ */
	incq	%rbx
71:	movzbl	(%rbx), %eax
	incq	%rbx
	cmpb	$'$', %al
	je	72f
	call	kb_word1
	jne	71b
	leaq	1(%r8), %rbx			/* only a $ */
	jmp	1b
72:	movq	%rbx, %r9
	subq	%r8, %r9			/* how long its mark is */
73:	cmpb	$0, (%rbx)
	je	9f
	xorl	%ecx, %ecx
74:	movzbl	(%r8,%rcx), %eax
	cmpb	(%rbx,%rcx), %al
	jne	75f
	incq	%rcx
	cmpq	%r9, %rcx
	jb	74b
	addq	%r9, %rbx
	jmp	1b
75:	incq	%rbx
	jmp	73b
9:	movl	%r12d, %eax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	kb_postgres, .-kb_postgres

/* rdi a value (40 bytes), esi which one, rdx how each kind is written: five pairs of texts, for I F B S and None > it is written */
	.type	kb_value, @function
kb_value:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$48, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movq	%rdx, %r13
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	1f
	cmpl	$5, %eax
	je	2f
	cmpl	$3, %eax
	je	3f
	cmpl	$2, %eax
	je	4f
	cmpl	$8, %eax
	jne	.Lkb_kind
	cmpl	$0, 32(%rbx)
	jne	.Lkb_kind
	movq	64(%r13), %rsi			/* None */
	call	kb_text
	jmp	9f
1:	movq	%rsp, %rdi
	movl	$48, %esi
	leaq	k_ifmt(%rip), %rdx
	movq	8(%rbx), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	jmp	8f
2:	movq	8(%rbx), %rax
	shrq	$52, %rax
	andl	$0x7ff, %eax
	cmpl	$0x7ff, %eax			/* no end, or no number */
	je	.Lkb_kind
	addq	$16, %r13
	movq	%rsp, %rdi			/* 17 digits say which one it is */
	movl	$48, %esi
	leaq	ka_float(%rip), %rdx
	movsd	8(%rbx), %xmm0
	movl	$1, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	leaq	ka_point(%rip), %rsi
	call	strcspn@PLT
	cmpb	$0, (%rsp,%rax)
	jne	8f				/* 2 is 2.0: it goes on being an F */
	movl	$'.'|'0'<<8, (%rsp,%rax)
	jmp	8f
3:	movq	32(%r13), %rsi
	cmpq	$0, 8(%rbx)
	jne	31f
	movq	40(%r13), %rsi
31:	call	kb_text
	jmp	9f
4:	movq	48(%r13), %rsi
	call	kb_text
	movq	16(%rbx), %rdi
	call	kit_hex
	movq	%rax, %rsi
	call	kb_text
	movq	56(%r13), %rsi
	call	kb_text
	jmp	9f
8:	movq	(%r13), %rsi
	call	kb_text
	movq	%rsp, %rsi
	call	kb_text
	movq	8(%r13), %rsi
	call	kb_text
9:	addq	$48, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lkb_kind:
	movl	%r12d, %edx
	leaq	e_kind(%rip), %rdi
.Lka_die:
	movq	k_who(%rip), %rsi
	xorl	%eax, %eax
	call	al_die
	.size	kb_value, .-kb_value

/* the two arguments: rbx the question, r13 the values, r12d how many. Only for the two that follow, that have pushed those registers */
	.type	ka_given, @function
ka_given:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$64, %rsp
	movq	$0, kb_n(%rip)
	movq	$0, kb_room(%rip)
	movq	$0, kb_at(%rip)
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	$1, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	leaq	e_list(%rip), %rdi
	cmpl	$4, (%rsp)
	jne	.Lka_die
	movq	24(%rsp), %r13
	movl	32(%rsp), %r12d
	leave
	ret
	.size	ka_given, .-ka_given

/* eax marks and r12d values are not the same */
.Lka_count:
	movl	%eax, %edx
	movl	%r12d, %ecx
	leaq	e_count(%rip), %rdi
	jmp	.Lka_die

	.globl	h_sql_ask
	.type	h_sql_ask, @function
h_sql_ask:
	movl	$2, %edi
	call	sp_need
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	leaq	k_sqlask(%rip), %rax
	movq	%rax, k_who(%rip)
	call	ka_given
	movq	%rbx, %rdi
	call	kit_no_dots
	testl	%r12d, %r12d
	je	3f
	leaq	ka_init(%rip), %rsi
	call	kb_text
	movl	$1, %r14d
1:	movq	%rsp, %rbp
	subq	$32, %rsp
	movq	%rsp, %rdi
	movl	$32, %esi
	leaq	ka_row(%rip), %rdx
	leaq	ka_comma(%rip), %rcx
	cmpl	$1, %r14d
	jne	2f
	leaq	k_none(%rip), %rcx
2:	movl	%r14d, %r8d
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rsi
	call	kb_text
	movq	%rbp, %rsp
	movq	%r13, %rdi
	movl	%r14d, %esi
	leaq	ka_lite(%rip), %rdx
	call	kb_value
	leaq	ka_close(%rip), %rsi
	call	kb_text
	addq	$40, %r13
	incl	%r14d
	cmpl	%r12d, %r14d
	jbe	1b
	leaq	ka_end(%rip), %rsi
	call	kb_text
3:	movq	%rbx, %rdi
	call	kb_sqlite
	cmpl	%r12d, %eax
	jne	.Lka_count
	movq	kb_at(%rip), %rdi
	call	kit_sqlite_ask
	jmp	.Lka_out

	.globl	h_pg_ask
	.type	h_pg_ask, @function
h_pg_ask:
	movl	$2, %edi
	call	sp_need
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	leaq	k_pgask(%rip), %rax
	movq	%rax, k_who(%rip)
	call	ka_given
	leaq	pg_mid(%rip), %rsi
	call	kb_text
	movl	$1, %r14d
1:	cmpl	%r12d, %r14d
	ja	3f
	leaq	ka_using(%rip), %rsi
	cmpl	$1, %r14d
	je	2f
	leaq	ka_comma(%rip), %rsi
2:	call	kb_text
	movq	%r13, %rdi
	movl	%r14d, %esi
	leaq	ka_pg(%rip), %rdx
	call	kb_value
	addq	$40, %r13
	incl	%r14d
	jmp	1b
3:	leaq	pg_suf(%rip), %rsi
	call	kb_text
	movq	%rbx, %rdi
	call	kb_postgres
	cmpl	%r12d, %eax
	jne	.Lka_count
	movl	$1, %edx			/* each one is for somebody */
4:	cmpl	%r12d, %edx
	ja	5f
	leaq	kb_used(%rip), %rcx
	btl	%edx, (%rcx)
	jnc	.Lka_nobody
	incl	%edx
	jmp	4b
5:	movq	%rbx, %rdi
	movq	kb_at(%rip), %rsi
	call	kit_psql
.Lka_out:
	movq	%rax, %rbx
	movq	kb_at(%rip), %rdi
	call	free@PLT
	movq	$0, kb_at(%rip)
	movq	%rbx, %rdi
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	jmp	sp_str
.Lka_nobody:
	leaq	e_nobody(%rip), %rdi
	jmp	.Lka_die

/* Asks a program that Lyn calls and does not bring. The question goes by its input: no file of it for others to put a link at or to mix with theirs, and not in
 * the arguments, that every user sees in the list of processes. rdi what to run (pointers and a zero), rsi rdx rcx the three parts of the question, r8 what it
 * may be when it ends badly, r9d 1 when it is psql, and the server says why, 2 when what it says is given as it came, 3 when sqlite3 ends with 1 and says nothing on stderr > what it wrote, without the ends of line at its end */
	.type	kit_ask, @function
kit_ask:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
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
	cmpb	$2, (%rsi)			/* the byte 1 of a tool of ours is not said */
	adcq	$0, %rsi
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
	cmpl	$2, 32(%rsp)			/* as it came */
	je	3f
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
	movq	%rbx, %rdi
	call	al_astr
	movq	%rax, %r12
	movq	%rbx, %rdi
	call	free@PLT
	movq	%r12, %rax
	leaq	-40(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
.Lka_start:
	movq	(%rbx), %rsi
	cmpb	$2, (%rsi)			/* the byte 1 of a tool of ours is not said */
	adcq	$0, %rsi
	leaq	e_start(%rip), %rdi
	jmp	9f
.Lka_none:
	leaq	e_none(%rip), %rdi
	jmp	9f
.Lka_bad:
	movl	%ecx, 28(%rsp)
	movq	%rax, %r15
	movq	%rdx, %r13
	cmpl	$1, 32(%rsp)
	je	.Lka_pg
	cmpl	$3, 32(%rsp)
	jne	8f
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
	js	.Lka_said
	cmpq	$0, %rax
	jne	.Lka_said
	movq	%r12, %rdi
	call	free@PLT
	movl	24(%rsp), %edi
	testl	%edi, %edi
	js	.Lka_keep
	call	close@PLT
.Lka_keep:
	movq	%r15, %rbx
	movq	%r13, %r12
	jmp	12b
.Lka_said:
	movq	%r12, %rdi
	call	free@PLT
	jmp	8f
.Lka_pg:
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
	movq	%rax, %rdx
	movq	k_who(%rip), %rsi
	leaq	e_server(%rip), %rdi
	jmp	9f
8:	movl	28(%rsp), %edx
	movq	(%rbx), %rsi
	cmpb	$2, (%rsi)			/* the byte 1 of a tool of ours is not said */
	adcq	$0, %rsi
	movq	%r14, %rcx
	leaq	e_ended(%rip), %rdi
9:	xorl	%eax, %eax
	call	al_die
	.size	kit_ask, .-kit_ask

/* http_get: rdi an address > rax the page. tools/fetch.lyn brings it, and what that says when it cannot goes in the error */
	.globl	kit_fetch
	.type	kit_fetch, @function
kit_fetch:
	pushq	%rbx
	pushq	%r12
	subq	$8232, %rsp			/* 0 what to run (3)  24 its errors  32 what they say */
	cmpl	$0, sy_on(%rip)			/* in a world of its own no program is started: std/fake.lyn has the page, + and it, or - and why not */
	je	1f
	movl	$9001, %eax
	call	sy_go
	cmpb	$'+', (%rax)
	leaq	1(%rax), %rsi
	leaq	e_fetch(%rip), %rdi
	jne	9f
	leaq	k_none(%rip), %rdi
	call	al_acat
	addq	$8232, %rsp
	popq	%r12
	popq	%rbx
	ret
1:	leaq	k_fetch(%rip), %rax
	movq	%rax, (%rsp)
	movq	%rdi, 8(%rsp)
	movq	$0, 16(%rsp)
	call	tx_mem
	movl	%eax, %ebx
	testl	%eax, %eax
	js	.Lkf_start
	call	tx_mem
	movl	%eax, %r12d
	testl	%eax, %eax
	js	.Lkf_start
	movq	%rsp, %rdi
	movl	%ebx, %esi
	movl	%r12d, %edx
	call	tx_run
	testq	%rax, %rax
	je	.Lkf_start
	testl	%ecx, %ecx
	jne	1f
	movq	%rax, %rbx
	movl	%r12d, %edi
	call	close@PLT
	leaq	k_none(%rip), %rdi
	movq	%rbx, %rsi
	call	al_acat
	movq	%rax, %r12
	movq	%rbx, %rdi
	call	free@PLT
	movq	%r12, %rax
	addq	$8232, %rsp
	popq	%r12
	popq	%rbx
	ret
1:	cmpl	$128+14, %ecx			/* its alarm: it had no time to say it */
	leaq	e_late(%rip), %rdi
	je	9f
	movl	%ecx, %ebx
	movl	%r12d, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	lseek@PLT
	movl	%r12d, %edi
	leaq	32(%rsp), %rsi
	movl	$8191, %edx
	call	read@PLT
	testq	%rax, %rax
	jle	3f
	movb	$0, 32(%rsp,%rax)
	leaq	32(%rsp), %rsi
	cmpl	$'l'|'y'<<8|'n'<<16|':'<<24, (%rsi)
	jne	2f
	addq	$5, %rsi
2:	movq	%rsi, %rcx			/* its first line */
21:	movzbl	(%rcx), %eax
	incq	%rcx
	testl	%eax, %eax
	je	22f
	cmpl	$10, %eax
	jne	21b
	movb	$0, -1(%rcx)
22:	leaq	e_fetch(%rip), %rdi
	jmp	9f
3:	leaq	e_mute(%rip), %rdi
	movl	%ebx, %esi
	jmp	9f
.Lkf_start:
	call	__errno_location@PLT
	movl	(%rax), %edi
	call	strerror@PLT
	movq	%rax, %rsi
	leaq	e_nofetch(%rip), %rdi
9:	xorl	%eax, %eax
	call	al_die
	.size	kit_fetch, .-kit_fetch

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

/* popen cmd → stdout (trim trailing CR/LF) */
	.type	kit_popen_text, @function
kit_popen_text:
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
	movq	%rsp, %rdi
	call	al_astr
	addq	$65560, %rsp
	popq	%r12
	popq	%rbx
	ret
.Lpbad:
	leaq	e_run(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	kit_popen_text, .-kit_popen_text

	.data
	.balign	8
k_who:	.quad	0				/* which one it is, for the errors */
	.section	.rodata
k_sqlask: .string "sql_ask"
k_pgask: .string "pg_ask"
ka_mark: .string "?%d"
ka_float: .string "%.17g"
ka_point: .string ".e"
ka_init: .string ".parameter init\ninsert into temp.sqlite_parameters values"
ka_row:	.string	"%s('?%d',"
ka_close: .string ")"
ka_end:	.string	";\n"
ka_comma: .string ","
ka_using: .string " using "
ka_1:	.string	"1"
ka_0:	.string	"0"
ka_null: .string "null"
ka_l1:	.string	"cast(x'"
ka_l2:	.string	"' as text)"
ka_true: .string "true"
ka_false: .string "false"
ka_pnull: .string "null::pg_catalog.text"
ka_q:	.string	"'"
ka_pi:	.string	"'::pg_catalog.int8"
ka_pf:	.string	"'::pg_catalog.float8"
ka_p1:	.string	"pg_catalog.convert_from(pg_catalog.decode('"
ka_p2:	.string	"', 'hex'), 'UTF8')"
	.balign	8
ka_lite: .quad	k_none, k_none, k_none, k_none, ka_1, ka_0, ka_l1, ka_l2, ka_null
ka_pg:	.quad	ka_q, ka_pi, ka_q, ka_pf, ka_true, ka_false, ka_p1, ka_p2, ka_pnull
e_list:	.string	"E517: kit: %s: its values go in a list"
e_kind:	.string	"E517: kit: %s: value %d cannot go in a question: a value is I, F (a number, and not without end), B, S or None"
e_count: .string "E517: kit: %s: the question has %d marks, and there are %d values"
e_nobody: .string "E517: kit: %s: value %d is for nobody: the question has no mark for it"
e_named: .string "E517: kit: %s: the marks of sqlite3 are ? alone, one for each value, and here there is `%.*s`"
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
sql_w:	.string	"w"
sql_tmp:	.string	".lyn-w.%d"
sql_root:	.string	"/"
sql_dot:	.string	"."
sql_slash:	.string	"/"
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
pg_mid:	.string	"', 'hex'), 'UTF8')"
	/* after it, the USING of pg_ask */
pg_suf:	.ascii	" loop\n"
	.ascii	"a := pg_catalog.array_append(a, pg_catalog.row_to_json(r)::text);\n"
	.ascii	"end loop;\n"
	.ascii	"open o for select pg_catalog.concat('[', pg_catalog.array_to_string(a, E', \\n '), ']');\n"
	.ascii	"end $lyn$;\n"
	.string	"fetch all from lyn_answer;\n"
pg_whole: .ascii "', 'hex'), 'UTF8') loop\n"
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
k_is_html: .string "html"
k_is_css: .string "css"
k_fetch: .string "\001tools/fetch.lyn"
e_fetch: .string "E_NET: http_get: %s"
e_late:	.string "E_NET: http_get: the time is over: it takes 5 seconds at most, with all of the page"
e_mute:	.string "E_NET: http_get: its tool ended with %d and said nothing (128 and more: a signal)"
e_nofetch: .string "E_NET: http_get: its tool cannot be started: %s"
k_markup: .string "\001tools/markup.lyn"
k_markwhy: .string "tools/markup.lyn has to be beside this Lyn"
e_bad:	.string	"E517: kit: bad char 0x%02x at offset %ld (shell metacharacters ' \" ; | & ` $ and newline are rejected)"
e_poly:	.string	"E541: removed: no other languages or browsers inside Lyn — author in Lyn (sql/net/pg hosts remain)"
e_run:	.string	"E519: kit: child failed"
e_start: .string "E519: kit: child failed: cannot start %s"
e_none:	.string	"E519: kit: child failed: %s is not in PATH. Lyn calls it and does not bring it"
e_ended: .string "E519: kit: child failed: %s ended with %d: %s"
e_server: .string "E519: kit: %s: %s"
e_dot:	.string	"E517: kit: %s: line %d starts with a dot: sqlite3 would take it as an order. Inside of a text, write char(10)||'.'"
e_sql:	.string	"E517: kit: sql open"
e_assert: .string	"assert failed"
e_assert1: .string	"assert failed: %s"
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
	ALW	fflush, fflush@PLT
	ALW	fileno, fileno@PLT
	ALW	fsync, fsync@PLT
	ALW	rename, rename@PLT
	ALW	unlink, unlink@PLT
	ALW	strlen, strlen@PLT
	ALW	strcpy, strcpy@PLT
	ALW	malloc, malloc@PLT
	ALW	free, free@PLT
	ALW	getpid, getpid@PLT
	ALW	open, open@PLT
	ALW	close, close@PLT
	ALW	stat, stat@PLT
	ALW	lstat, lstat@PLT
	ALW	realpath, realpath@PLT
	ALW	readlink, readlink@PLT
	ALW	strcat, strcat@PLT
	ALW	fchmod, fchmod@PLT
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
	.globl	ucb_may, ucb_n, ucb_bits, ucb_bits_end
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
ucb_bits_end:
ucb_n:		.zero	4
	.text
