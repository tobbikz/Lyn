/* F-ASM-24 — C-native emit CLI + AOT kit lower (str_int / wrapping_*). */
	.text

	.globl	native_try
	.type	native_try, @function
native_try:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movl	%edi, %r13d
	movq	%rsi, %r12
	cmpl	$2, %r13d
	jl	.Lnno
	movq	8(%r12), %rbx

	leaq	n_obj(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lobj

	leaq	n_asm(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lasm

	leaq	n_build(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lbuild

	leaq	n_nat(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lnat

	leaq	n_dis(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Ldis

.Lnno:
	movl	$1, %eax
	jmp	.Lnret

.Lobj:
	call	n_paths
	movq	%r14, %rdi
	call	load_pipeline
	subq	$1024, %rsp
	movq	%rsp, %rdi
	movl	$1023, %esi
	leaq	n_asmsuf(%rip), %rdx
	movq	%r15, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	aot_emit_all
	leaq	512(%rsp), %rdi
	movl	$511, %esi
	leaq	n_cc_c(%rip), %rdx
	movq	%r15, %rcx
	movq	%rsp, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	512(%rsp), %rdi
	call	system@PLT
	addq	$1024, %rsp
	testl	%eax, %eax
	jne	.Lnfail
	xorl	%eax, %eax
	jmp	.Lnret

.Lasm:
	cmpl	$5, %r13d
	je	.Lasm_o
	call	n_paths
	movq	%r14, %rdi
	call	load_pipeline
	movq	%r15, %rdi
	call	aot_emit_all
	xorl	%eax, %eax
	jmp	.Lnret
.Lasm_o:
	/* --emit-asm SRC -o OUT : leave to FE */
	jmp	.Lnno

.Lbuild:
	cmpl	$4, %r13d
	jl	.Lnusage
	movq	24(%r12), %rdi
	leaq	n_o(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lnno
	movq	16(%r12), %r15			/* OUT */
	movq	24(%r12), %r14			/* SRC */
	movq	%r14, %rdi
	movq	%r15, %rsi
	call	aot_build
	xorl	%eax, %eax
	jmp	.Lnret

.Lnat:
	cmpl	$3, %r13d
	jl	.Lnusage
	movq	16(%r12), %r14
	leaq	n_tmp(%rip), %r15
	movl	$1, compile_soft(%rip)
	leaq	compile_jmp(%rip), %rdi
	call	setjmp@PLT
	testl	%eax, %eax
	jnz	.Lnat_eval
	movq	%r14, %rdi
	movq	%r15, %rsi
	call	aot_build
	movl	$0, compile_soft(%rip)
	movq	%r15, %rdi
	call	system@PLT
	xorl	%eax, %eax
	jmp	.Lnret
.Lnat_eval:
	# surface gap → eval (honest notice; #40 — no silent bridge)
	movl	$0, compile_soft(%rip)
	movq	stderr(%rip), %rdi
	leaq	n_bridge(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	%r14, %rdi
	call	load_pipeline
	subq	$80, %rsp
	movl	$0, (%rsp)			/* i */
	movq	$0, 8(%rsp)			/* main fn* */
	movl	nfns(%rip), %eax
	movl	%eax, 16(%rsp)
	movq	fns(%rip), %rax
	movq	%rax, 24(%rsp)
	jmp	.Lnat_el
.Lnat_en:
	movq	24(%rsp), %rax
	movq	8(%rax), %rdi
	leaq	n_main(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lnat_en1
	movq	24(%rsp), %rax
	movq	%rax, 8(%rsp)
.Lnat_en1:
	addl	$1, (%rsp)
	addq	$96, 24(%rsp)
.Lnat_el:
	movl	(%rsp), %eax
	cmpl	16(%rsp), %eax
	jl	.Lnat_en
	cmpq	$0, 8(%rsp)
	je	.Lnat_enone
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	8(%rsp), %rsi
	call	eval_fn
	addq	$80, %rsp
	xorl	%eax, %eax
	jmp	.Lnret
.Lnat_enone:
	addq	$80, %rsp
	jmp	.Lnusage

.Ldis:
	cmpl	$3, %r13d
	jl	.Lnusage
	movq	16(%r12), %rdi
	call	load_pipeline
	leaq	n_dhead(%rip), %rdi
	call	puts@PLT
	xorl	%eax, %eax
	jmp	.Lnret

.Lnusage:
	leaq	n_use(%rip), %rdi
	call	puts@PLT
	movl	$2, %edi
	call	exit@PLT
.Lnfail:
	leaq	n_fail(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Lnret:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	native_try, .-native_try

/* --flag OUT SRC  OR --flag SRC -o OUT → r15=OUT r14=SRC */
	.type	n_paths, @function
n_paths:
	cmpl	$4, %r13d
	jl	.Lnusage
	movq	24(%r12), %rdi
	leaq	n_o(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lppos
	cmpl	$5, %r13d
	jl	.Lnusage
	movq	16(%r12), %r14
	movq	32(%r12), %r15
	ret
.Lppos:
	movq	16(%r12), %r15
	movq	24(%r12), %r14
	ret
	.size	n_paths, .-n_paths

/* AOT unknown call: wrapping_* / str_int. rdi=call expr. eax=1 handled. */
	.globl	aot_kit_call
	.type	aot_kit_call, @function
aot_kit_call:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	24(%rbx), %r12

	leaq	n_si(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lsi

	leaq	n_sf(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lsf

	leaq	n_wa(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lwa

	leaq	n_ws(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lws

	leaq	n_wm(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lwm

	/* F-LANG-11: assert(cond) → test + exit(1) if false */
	leaq	n_assert(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lass

	/* F-AOT-100 slice: str_concat / str_len / str_slice */
	leaq	n_sconcat(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lscat

	leaq	n_slen(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lslen

	leaq	n_sslice(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lsslice

	leaq	n_wfile(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lwfile

	leaq	n_rfile(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lrfile

	leaq	n_rfiles(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lrfile

	leaq	n_envget(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lenvget

	leaq	n_len(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Llen

	leaq	n_get(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lget

	leaq	n_sleep(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lsleep

	leaq	n_lsum(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Llsum

	leaq	n_lset(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Llset

	leaq	n_lpop(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Llpop

	leaq	n_lslice(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Llslice

	leaq	n_http(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lhttp

	leaq	n_abs(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Labs

	leaq	n_psum(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpsum

	leaq	n_psumn(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lpsumn

	/* F-AOT-100 wire/intent surface (libc stubs in aot_rt.S) */
	leaq	n_wout(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lwout

	leaq	n_ik(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lik

	leaq	n_wiput(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lwiput

	leaq	n_wilast(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lwilast

	leaq	n_hclr(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lhclr

	leaq	n_hoff(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lhoff

	leaq	n_hclaim(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lhclaim

	leaq	n_sksum(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lsksum

	leaq	n_srI(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.LsrI

	leaq	n_iclr(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Liclr

	leaq	n_epi(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lepi

	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsleep:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sleep_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llsum:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lsum_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llset:
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lset_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llpop:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lpop_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llslice:
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lslice_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lhttp:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_http_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Labs:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_abs_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpsum:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_psum_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpsumn:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_psumn_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lwout:
	/* wire_out(k,c,r,b,f) — 5 str args */
	cmpl	$5, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	24(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	32(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_wout_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lik:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_ik_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lwiput:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_wiput_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lwilast:
	cmpl	$0, 40(%rbx)
	jne	.Lakno
	movq	AF(%rip), %rdi
	leaq	n_wilast_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lhclr:
	cmpl	$0, 40(%rbx)
	jne	.Lakno
	movq	AF(%rip), %rdi
	leaq	n_hclr_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lhoff:
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_hoff_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lhclaim:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_hclaim_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsksum:
	cmpl	$0, 40(%rbx)
	jne	.Lakno
	movq	AF(%rip), %rdi
	leaq	n_sksum_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.LsrI:
	cmpl	$0, 40(%rbx)
	jne	.Lakno
	movq	AF(%rip), %rdi
	leaq	n_srI_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Liclr:
	cmpl	$0, 40(%rbx)
	jne	.Lakno
	movq	AF(%rip), %rdi
	leaq	n_hclr_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lepi:
	/* epi_unwrap(x) — AOT identity (no taint tag in AOT values) */
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llen:
	/* len(list) → (%rax) */
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_len_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lget:
	/* get(list, i) → 8(list,i+1) */
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_get_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lwfile:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pop(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	leaq	n_wfile_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lrfile:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_rfile_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lenvget:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_env_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lscat:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pop(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	leaq	n_scat_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lslen:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_slen_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsslice:
	/* str_slice(s, lo, hi) — 3 args → lyn_aot_str_slice */
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sslice_call(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lass:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movl	aot_lbl(%rip), %edx
	leal	1(%edx), %eax
	movl	%eax, aot_lbl(%rip)
	movl	%edx, %ecx
	movq	AF(%rip), %rdi
	leaq	n_as_chk(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsi:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sitoa(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsf:
	/* str_float: bits in %rax → snprintf %g → cstr in %rax */
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sftoa(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lwa:
	leaq	n_kadd(%rip), %r12
	jmp	.Lwb
.Lws:
	leaq	n_ksub(%rip), %r12
	jmp	.Lwb
.Lwm:
	leaq	n_kmul(%rip), %r12
.Lwb:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pop(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	movq	%r12, %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_use_kernels(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lakno:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	aot_kit_call, .-aot_kit_call

	.section	.rodata
n_obj:	.string	"--emit-obj"
n_asm:	.string	"--emit-asm"
n_build: .string	"--build"
n_nat:	.string	"--native"
n_dis:	.string	"--disasm"
n_o:	.string	"-o"
n_cc_c:	.string	"cc -c -o '%s' '%s'"
n_asmsuf: .string	"%s.aot.S"
n_tmp:	.string	"/tmp/lyn_native_bin"
n_main:	.string	"main"
n_bridge: .string	"native: AOT gap → eval\n"
n_dhead: .string	"Constant\nSetLocal\nPrint\nReturn"
n_use:	.string	"native: bad argv"
n_fail:	.string	"native: emit failed"
n_si:	.string	"str_int"
n_sf:	.string	"str_float"
n_sftoa: .string	"  movq %%rax, %%xmm0\n  leaq .Ltoa(%%rip), %%rdi\n  movl $31, %%esi\n  leaq .Lftoa(%%rip), %%rdx\n  movb $1, %%al\n  call snprintf@PLT\n  leaq .Ltoa(%%rip), %%rax\n"
n_wa:	.string	"wrapping_add"
n_ws:	.string	"wrapping_sub"
n_wm:	.string	"wrapping_mul"
n_sitoa: .string	"  movq %%rax, %%rcx\n  leaq .Ltoa(%%rip), %%rdi\n  movl $31, %%esi\n  leaq .Litoa(%%rip), %%rdx\n  xorl %%eax, %%eax\n  call snprintf@PLT\n  leaq .Ltoa(%%rip), %%rax\n"
n_push:	.string	"  pushq %%rax\n"
n_pop:	.string	"  movq %%rax, %%rsi\n  popq %%rdi\n"
n_kadd:	.string	"  call lyn_kernel_i64_add\n"
n_ksub:	.string	"  call lyn_kernel_i64_sub\n"
n_kmul:	.string	"  call lyn_kernel_i64_mul\n"
n_assert: .string	"assert"
n_as_chk: .string	"  testq %%rax, %%rax\n  jnz .L%d\n  movl $1, %%edi\n  call exit@PLT\n.L%d:\n"
n_sconcat: .string	"str_concat"
n_slen:	.string	"str_len"
n_sslice: .string	"str_slice"
n_scat_call: .string	"  call lyn_aot_str_concat\n"
n_slen_call: .string	"  movq %%rax, %%rdi\n  call strlen@PLT\n"
n_sslice_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  popq %%rdi\n  call lyn_aot_str_slice\n"
n_wfile: .string	"write_file"
n_rfile: .string	"read_file"
n_rfiles: .string	"read_file_soft"
n_envget: .string	"env_get"
n_wfile_call: .string	"  call lyn_aot_write_file\n"
n_rfile_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_read_file\n"
n_env_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_env_get\n"
n_len:	.string	"len"
n_get:	.string	"get"
n_len_call: .string	"  movq (%%rax), %%rax\n"
n_get_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  movq 8(%%rdi,%%rsi,8), %%rax\n"
n_sleep: .string	"sleep_ms"
n_lsum:	.string	"list_sum"
n_lset:	.string	"list_set"
n_lpop:	.string	"list_pop"
n_lslice: .string	"list_slice"
n_http:	.string	"http_get"
n_abs:	.string	"abs"
n_psum:	.string	"par_sum"
n_psumn: .string	"par_sum_n"
n_sleep_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_sleep_ms\n"
n_lsum_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_list_sum\n"
n_psum_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_par_sum\n"
n_psumn_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_par_sum_n\n"
n_lset_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  popq %%rdi\n  call lyn_aot_list_set\n"
n_lpop_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_list_pop\n"
n_lslice_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  popq %%rdi\n  call lyn_aot_list_slice\n"
n_http_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_http_get\n"
n_abs_call: .string	"  cqto\n  movq %%rdx, %%rcx\n  xorq %%rcx, %%rax\n  subq %%rcx, %%rax\n"
n_wout:	.string	"wire_out"
n_ik:	.string	"intent_k"
n_wiput: .string	"wire_inbox_put"
n_wilast: .string	"wire_inbox_last"
n_hclr:	.string	"h_clear"
n_hoff:	.string	"h_offer"
n_hclaim: .string	"h_claim"
n_sksum: .string	"speak_k_sum"
n_srI:	.string	"speak_r_I"
n_iclr:	.string	"intent_clear_offers"
n_epi:	.string	"epi_unwrap"
n_wout_call: .string	"  movq %%rax, %%r8\n  popq %%rcx\n  popq %%rdx\n  popq %%rsi\n  popq %%rdi\n  call lyn_aot_wire_out\n"
n_ik_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_intent_k\n"
n_wiput_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_wire_inbox_put\n"
n_wilast_call: .string	"  call lyn_aot_wire_inbox_last\n"
n_hclr_call: .string	"  xorl %%eax, %%eax\n"
n_hoff_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  popq %%rdi\n  call lyn_aot_h_offer\n"
n_hclaim_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_h_claim\n"
n_sksum_call: .string	"  call lyn_aot_speak_k_sum\n"
n_srI_call: .string	"  call lyn_aot_speak_r_I\n"
	.section	.note.GNU-stack,"",@progbits
