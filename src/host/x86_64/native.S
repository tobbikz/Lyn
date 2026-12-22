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
	movq	%rsi, gc_base(%rip)		/* argv lies above every frame */
	cmpq	$0, self_off(%rip)		/* a program made by --alone: all that follows are its arguments */
	je	1f
	leaq	8(%r12), %rax
	movq	%rax, tx_argv(%rip)
	leal	-1(%r13), %eax
	movl	%eax, tx_argc(%rip)
	movq	(%r12), %r14
	jmp	.Lnat_eval_quiet
1:	cmpl	$2, %r13d
	jl	.Lnno
	movq	8(%r12), %rbx

	leaq	n_qa(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	leaq	lyn_qa_main(%rip), %rdx
	testl	%eax, %eax
	je	.Ltool
	leaq	n_stat(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	leaq	lyn_stat_main(%rip), %rdx
	testl	%eax, %eax
	jne	.Lntool
.Ltool:
	movl	%r13d, %edi
	movq	%r12, %rsi
	call	*%rdx
	movl	%eax, %edi
	call	exit@PLT
.Lntool:
	/* `lyn cat ...` runs tools/cmd/cat.lyn: a plain word that names a command there */
	movq	%rbx, %rdi
	leaq	n_word(%rip), %rsi
	call	strspn@PLT
	cmpb	$0, (%rbx,%rax)
	jne	.Lncmd
	movq	%rbx, %rdi
	movl	$4, %esi
	call	access@PLT
	testl	%eax, %eax
	jne	2f
	movq	%rbx, %rdi			/* a file with that name wins, a folder does not */
	movl	$0x090000, %esi
	xorl	%eax, %eax
	call	open@PLT
	testl	%eax, %eax
	js	.Lncmd
	movl	%eax, %edi
	call	close@PLT
2:
	call	lyn_root
	movq	%rax, %rcx
	leaq	cmd_text(%rip), %rdi
	movl	$1023, %esi
	leaq	n_cmdfmt(%rip), %rdx
	movq	%rbx, %r8
	xorl	%eax, %eax
	call	al_snprintf
	leaq	cmd_text(%rip), %rdi
	movl	$4, %esi
	call	access@PLT
	testl	%eax, %eax
	jne	.Lncmd
	leaq	cmd_text(%rip), %rax
	movq	%rax, %r14
	movq	%rax, cmd_path(%rip)
	leaq	16(%r12), %rax
	movq	%rax, tx_argv(%rip)
	leal	-2(%r13), %eax
	movl	%eax, tx_argc(%rip)
	jmp	.Lnat_eval_quiet
.Lncmd:
	leaq	n_images(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	call	images_all
	movl	%eax, %edi
	call	exit@PLT
1:
	leaq	n_alone(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	cmpl	$4, %r13d
	jne	.Lnusage
	movq	16(%r12), %rdi
	movq	24(%r12), %rsi
	call	image_alone
1:	leaq	n_aot(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	cmpl	$5, %r13d
	jne	1f
	movq	24(%r12), %rdi
	leaq	n_o(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	movl	$1, compile_soft(%rip)
	leaq	compile_jmp(%rip), %rdi
	call	setjmp@PLT
	testl	%eax, %eax
	jne	2f
	movq	16(%r12), %rdi
	movq	32(%r12), %rsi
	call	aot_build
	xorl	%edi, %edi
	call	exit@PLT
2:	leaq	n_exe(%rip), %rdi		/* what the compiler for cc does not take yet: as one file, with our runtime */
	leaq	n_lyn(%rip), %rsi
	leaq	n_alone(%rip), %rdx
	movq	16(%r12), %rcx
	movq	32(%r12), %r8
	xorl	%r9d, %r9d
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	execl@PLT
	movl	$1, %edi
	call	exit@PLT
1:	leaq	n_tree(%rip), %rsi		/* --tree FILE: the evaluator alone, without machine code */
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	movl	$2, nat_state(%rip)
	jmp	.Leval
1:	leaq	n_obj(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lobj

	leaq	n_asm(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lasm

	leaq	n_build(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lbuild

	leaq	n_nat(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lnat

	leaq	n_dis(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ldis

	leaq	n_eval(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Leval

.Lnno:
	/* bare `lyn file.lyn`: machine code made here (jit.S), the same as --eval. --native goes by `cc` */
	cmpl	$2, %r13d
	jne	.Lnno_args
	cmpb	$45, (%rbx)			/* leading '-' = flag */
	je	.Lnno_fe
	leaq	n_force_eval(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	jz	.Lplain
	cmpb	$0, (%rax)
	je	.Lplain
	/* LYN_FORCE_EVAL set → FE tree-walk */
	jmp	.Lnno_fe
.Lnno_args:
	/* lyn FILE.lyn ARG...: run in eval, args() sees ARG... */
	cmpb	$45, (%rbx)
	je	.Lnno_fe
	movq	%rbx, %rdi
	call	strlen@PLT
	cmpq	$4, %rax
	jbe	.Lnno_fe
	cmpl	$0x6e796c2e, -4(%rbx,%rax)
	jne	.Lnno_fe
	leaq	16(%r12), %rax
	movq	%rax, tx_argv(%rip)
	leal	-2(%r13), %eax
	movl	%eax, tx_argc(%rip)
	movq	%rbx, %r14
	jmp	.Lnat_eval_quiet
.Lnno_fe:
	movl	$1, %eax
	jmp	.Lnret
.Lplain:
	movq	%rbx, %r14
	jmp	.Lnat_eval_quiet
.Leval:
	/* --eval FILE → force tree-walk (skip auto-AOT) */
	cmpl	$3, %r13d
	jl	.Lnusage
	movq	16(%r12), %r14
	leaq	24(%r12), %rax
	movq	%rax, tx_argv(%rip)
	leal	-3(%r13), %eax
	movl	%eax, tx_argc(%rip)
	jmp	.Lnat_eval_quiet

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
	call	al_snprintf
	movq	%rsp, %rdi
	call	aot_emit_all
	leaq	512(%rsp), %rdi
	movl	$511, %esi
	leaq	n_cc_c(%rip), %rdx
	movq	%r15, %rcx
	movq	%rsp, %r8
	xorl	%eax, %eax
	call	al_snprintf
	leaq	512(%rsp), %rdi
	call	al_system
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
	call	qcmp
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
	movl	$1, aot_quiet(%rip)
.Lnat_go:
	/* own directory per run: a fixed /tmp path let two `lyn` run each other's binary */
	leaq	nat_dir(%rip), %rdi
	call	mkdtemp@PLT
	testq	%rax, %rax
	jz	.Lnat_eval
	leaq	nat_bin(%rip), %rdi
	movl	$64, %esi
	leaq	n_tmpfmt(%rip), %rdx
	leaq	nat_dir(%rip), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	leaq	nat_bin(%rip), %r15
	movl	$1, compile_soft(%rip)
	leaq	compile_jmp(%rip), %rdi
	call	setjmp@PLT
	testl	%eax, %eax
	jnz	.Lnat_eval
	movq	%r14, %rdi
	movq	%r15, %rsi
	call	aot_build
	movl	$0, compile_soft(%rip)
	movl	$0, aot_quiet(%rip)
	movq	%r15, %rdi
	call	al_system
	movl	%eax, %r15d
	call	nat_clean
	movl	%r15d, %eax
	/* propagate the child's status: exit code, or 128+signal (crash must not look like success) */
	movl	%eax, %ecx
	movl	%ecx, %edx
	andl	$0x7f, %edx
	jnz	.Lnat_sig
	movl	%ecx, %eax
	shrl	$8, %eax
	andl	$0xff, %eax
	jz	.Lnret
	jmp	.Lnat_exit
.Lnat_sig:
	leal	128(%rdx), %eax
	/* The program ran: exit with its status. Returning non-zero means "not handled"
	 * to main, which then ran the whole program a second time in eval. */
.Lnat_exit:
	movl	%eax, %edi
	call	exit@PLT
.Lnat_eval:
	# surface gap → eval (honest notice; #40 — no silent bridge)
	movl	$0, compile_soft(%rip)
	movl	$0, aot_quiet(%rip)
	call	nat_clean
	movq	stderr(%rip), %rdi
	leaq	n_bridge(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
.Lnat_eval_quiet:
	movq	%r14, %rdi
	call	image_load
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
	call	qcmp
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
	call	al_eval_fn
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
	call	al_puts
	xorl	%eax, %eax
	jmp	.Lnret

.Lnusage:
	leaq	n_use(%rip), %rdi
	call	al_puts
	movl	$2, %edi
	call	exit@PLT
.Lnfail:
	leaq	n_fail(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lnret:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	native_try, .-native_try

	.type	nat_clean, @function
nat_clean:
	subq	$136, %rsp
	leaq	nat_bin(%rip), %rdi
	cmpb	$0, (%rdi)
	je	1f
	call	unlink@PLT
	movq	%rsp, %rdi
	movl	$128, %esi
	leaq	n_asmsuf(%rip), %rdx
	leaq	nat_bin(%rip), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	unlink@PLT
	leaq	nat_dir(%rip), %rdi
	call	rmdir@PLT
1:	addq	$136, %rsp
	ret
	.size	nat_clean, .-nat_clean
	.data
nat_dir: .string "/tmp/lyn-XXXXXX"
	.local	nat_bin
	.comm	nat_bin,64,8
	.text

/* --flag OUT SRC  OR --flag SRC -o OUT → r15=OUT r14=SRC */
	.type	n_paths, @function
n_paths:
	cmpl	$4, %r13d
	jl	.Lnusage
	movq	24(%r12), %rdi
	leaq	n_o(%rip), %rsi
	call	qcmp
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
/* SysV: the body does 2 pushes, which leaves %rsp 16-byte MISaligned at every call below (aot_expr ->
   snprintf then faults on vmovdqa). The extra return address pushed by this wrapper flips the parity
   once, instead of touching ~40 epilogues. */
aot_kit_call:
	call	aot_kit_call_body
	ret
	.size	aot_kit_call, .-aot_kit_call

	.type	aot_kit_call_body, @function
aot_kit_call_body:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	24(%rbx), %r12

	leaq	n_si(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsi

	leaq	n_sf(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsf

	leaq	n_wa(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lwa

	leaq	n_ws(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lws

	leaq	n_wm(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lwm

	/* F-LANG-11: assert(cond) → test + exit(1) if false */
	leaq	n_assert(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lass

	/* F-AOT-100 slice: str_concat / str_len / str_slice */
	leaq	n_sconcat(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lscat

	leaq	n_slen(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lslen

	leaq	n_sslice(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsslice

	leaq	n_wfile(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lwfile

	leaq	n_rfile(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lrfile

	leaq	n_rfiles(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lrfile

	leaq	n_envget(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lenvget

	leaq	n_len(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llen

	leaq	n_get(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lget

	leaq	n_sleep(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsleep

	leaq	n_lsum(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llsum

	leaq	n_lset(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llset

	leaq	n_lpop(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llpop

	leaq	n_lslice(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llslice

	leaq	n_http(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lhttp

	leaq	n_abs(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Labs

	leaq	n_psum(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lpsum

	leaq	n_psumn(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lpsumn

	/* F-AOT-100 wire/intent surface (libc stubs in aot_rt.S) */
	leaq	n_wout(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lwout

	leaq	n_ik(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lik

	leaq	n_wiput(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lwiput

	leaq	n_wilast(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lwilast

	leaq	n_hclr(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lhclr

	leaq	n_hoff(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lhoff

	leaq	n_hclaim(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lhclaim

	leaq	n_sksum(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsksum

	leaq	n_srI(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.LsrI

	leaq	n_iclr(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Liclr

	leaq	n_epi(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lepi

	leaq	n_etag(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Letag

	leaq	n_isfor(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lisfor

	leaq	n_sqleval(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsqleval

	leaq	n_sheval(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsheval

	/* label / epistemic / provenance */
	leaq	n_label(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llabel

	leaq	n_lok(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llok

	leaq	n_lof(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llof

	leaq	n_lu(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llu

	leaq	n_lfl(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llfl

	leaq	n_ver(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lver

	leaq	n_taint(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ltaint

	leaq	n_infer(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Linfer

	leaq	n_assume(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lassume

	leaq	n_vg(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lvg

	leaq	n_pv(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lpv

	leaq	n_pvok(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lpvok

	leaq	n_pvh(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lpvh

	leaq	n_pve(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lpve

	leaq	n_pvw(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lpvw

	leaq	n_pvp(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lpvp

	/* F-AG-07 Intent schema */
	leaq	n_intent(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lintent

	leaq	n_iok(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Liok

	leaq	n_iw(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Liw

	leaq	n_ip(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lip

	leaq	n_some(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsome

	leaq	n_none(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lnone

	leaq	n_ok(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lok

	leaq	n_err(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lerr

	/* F-AOT-DATA columnar / mmap / Ten */
	leaq	n_coli(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lcoli

	leaq	n_cfl(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lcfl

	leaq	n_cget(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lcget

	leaq	n_cset(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lcset

	leaq	n_csum(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lcsum

	leaq	n_cma(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lcma

	leaq	n_cfg(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lcfg

	leaq	n_mmf(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmmf

	leaq	n_mml(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmml

	leaq	n_mmi(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmmi

	leaq	n_mms(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmms

	leaq	n_ten(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lten

	leaq	n_tnul(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ltnul

	leaq	n_trk(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ltrk

	leaq	n_tg(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ltg

	leaq	n_tsh(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ltsh

	leaq	n_trs(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ltrs

	leaq	n_tad(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ltad

	/* #522 builtins: map / json / str_format / list_map|filter */
	leaq	n_mnew(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmnew

	leaq	n_mset(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmset

	leaq	n_mget(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmget

	/* json_parse and json_stringify are not made here (#603): the ones there were knew neither escapes, nor lists, nor lengths.
	 * They are a gap: the program goes as one file with our runtime (image.S) */

	leaq	n_sfmt(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsfmt

	leaq	n_lmap(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llmap

	leaq	n_lfilt(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Llfilt

	leaq	n_mput(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmput

	leaq	n_mgetm(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmgetm

	leaq	n_mhas(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmhas

	leaq	n_mhash(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmhash

	leaq	n_mref(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmref

	leaq	n_mpacl(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmpacl

	leaq	n_macl(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lmacl

	leaq	n_grad(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lgrad

	leaq	n_jvp(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ljvp

	/* scalar R→R: grad_rev ≡ grad (cotangent 1); full tape later */
	leaq	n_grad_rev(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lgrad

	leaq	n_vjp(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lvjp

	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsleep:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sleep_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llsum:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lsum_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llset:
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lset_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llpop:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lpop_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llslice:
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lslice_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lhttp:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_http_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_abs_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpsum:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_psum_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpsumn:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_psumn_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	24(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	32(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_wout_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_ik_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_wiput_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_fprintf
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
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lhoff:
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_hoff_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_hclaim_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_fprintf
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
	call	al_fprintf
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
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lepi:
	/* AOT keeps epistemic values as "V|7" text, so the payload comes back as a string
	 * while eval yields Int (#555). Gap until values carry a type. */
	jmp	.Lakno

.Letag:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_etag_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lisfor:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_isfor_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsqleval:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sqleval_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsheval:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sheval_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llabel:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_label_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llok:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lok_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llof:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lof_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llu:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lu_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llfl:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lfl_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lver:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_ver_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Ltaint:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_taint_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Linfer:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_infer_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lassume:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_assume_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lvg:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_vg_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpv:
	cmpl	$5, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	24(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	32(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pv_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpvok:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pvok_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpvh:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pvh_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpve:
	cmpl	$4, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	24(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pve_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpvw:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pvw_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lpvp:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pvp_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lintent:
	/* intent(kind, conf, reply, body, fuel) — 5 args like provenance */
	cmpl	$5, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	24(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	32(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_intent_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Liok:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_iok_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Liw:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_iw_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lip:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_ip_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

/* ---- F-AOT-DATA helpers: 1-arg → rdi call; 2-arg push+call ---- */
.Lcoli:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_coli_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lcfl:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_cfl_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lcget:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_cget_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lcset:
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_cset_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lcsum:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_csum_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lcma:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_cma_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lcfg:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_cfg_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lmmf:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mmf_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lmml:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mml_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lmmi:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mmi_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lmms:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mms_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lten:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_ten_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Ltnul:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_tnul_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Ltrk:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_trk_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Ltg:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_tg_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Ltsh:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_tsh_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Ltrs:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_trs_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Ltad:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_tad_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsome:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_some_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lnone:
	/* None() or None[T]() — 0 args */
	cmpl	$0, 40(%rbx)
	jg	.Lakno
	movq	AF(%rip), %rdi
	leaq	n_none_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lok:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_ok_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lerr:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_err_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_len_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_get_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lwfile:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pop(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	AF(%rip), %rdi
	leaq	n_wfile_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lrfile:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_rfile_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_env_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pop(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	AF(%rip), %rdi
	leaq	n_scat_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_slen_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sslice_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movl	aot_lbl(%rip), %edx
	leal	1(%edx), %eax
	movl	%eax, aot_lbl(%rip)
	movl	%edx, %ecx
	movq	AF(%rip), %rdi
	leaq	n_as_chk(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsi:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sitoa(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sftoa(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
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
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_pop(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	AF(%rip), %rdi
	movq	%r12, %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_use_kernels(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lmnew:
	/* map_new() / map_new[T]() — 0 args */
	cmpl	$0, 40(%rbx)
	jg	.Lakno
	movq	AF(%rip), %rdi
	leaq	n_mnew_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lmset:
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mset_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lmget:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mget_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Ljparse:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_jparse_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Ljstr:
	/* values carry no type here: Bool and Float would come out wrong. Gap to eval. */
	jmp	.Lakno
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_jstr_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lsfmt:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_sfmt_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llmap:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lmap_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Llfilt:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_lfilt_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lmput:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mput_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lmgetm:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mgetm_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lmhas:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mhas_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lmhash:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mhash_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lmref:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mref_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lmpacl:
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_mpacl_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lmacl:
	cmpl	$1, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_macl_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_str(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lgrad:
	/* grad(fn,x) — fn bare ident; eval x first then lea fn (rdi must stay) */
	cmpl	$2, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rax
	cmpl	$2, (%rax)
	jne	.Lakno
	movq	16(%rax), %rdi
	call	al_find_fn
	testq	%rax, %rax
	jz	.Lakno
	movq	%rax, %r12			/* save fn* */
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	subq	$128, %rsp
	movq	%r12, %rsi
	movq	%rsp, %rdi
	call	aot_sym
	movq	AF(%rip), %rdi
	movq	%rsp, %rdx
	leaq	n_grad_lea(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	addq	$128, %rsp
	movq	AF(%rip), %rdi
	leaq	n_grad_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_float(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Ljvp:
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rax
	cmpl	$2, (%rax)
	jne	.Lakno
	movq	16(%rax), %rdi
	call	al_find_fn
	testq	%rax, %rax
	jz	.Lakno
	movq	%rax, %r12
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	subq	$128, %rsp
	movq	%r12, %rsi
	movq	%rsp, %rdi
	call	aot_sym
	movq	AF(%rip), %rdi
	movq	%rsp, %rdx
	leaq	n_grad_lea(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	addq	$128, %rsp
	movq	AF(%rip), %rdi
	leaq	n_jvp_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lvjp:
	/* vjp(fn,x,cot) — same arg shape as jvp; scalar cot*f' */
	cmpl	$3, 40(%rbx)
	jne	.Lakno
	movq	32(%rbx), %rax
	movq	(%rax), %rax
	cmpl	$2, (%rax)
	jne	.Lakno
	movq	16(%rax), %rdi
	call	al_find_fn
	testq	%rax, %rax
	jz	.Lakno
	movq	%rax, %r12
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	al_aot_expr
	movq	AF(%rip), %rdi
	leaq	n_push(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	subq	$128, %rsp
	movq	%r12, %rsi
	movq	%rsp, %rdi
	call	aot_sym
	movq	AF(%rip), %rdi
	movq	%rsp, %rdx
	leaq	n_grad_lea(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	addq	$128, %rsp
	movq	AF(%rip), %rdi
	leaq	n_vjp_call(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, aot_float(%rip)
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret

.Lakno:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	aot_kit_call_body, .-aot_kit_call_body

	.section	.rodata
n_qa:	.string	"qa"
n_word:	.string	"abcdefghijklmnopqrstuvwxyz"
n_images: .string	"--images"
n_alone: .string	"--alone"
n_aot:	.string	"--aot"
n_tree:	.string	"--tree"
n_exe:	.string	"/proc/self/exe"
n_lyn:	.string	"lyn"
n_cmdfmt: .string	"%s/tools/cmd/%s.lyn"
n_stat:	.string	"stat"
n_obj:	.string	"--emit-obj"
n_asm:	.string	"--emit-asm"
n_build: .string	"--build"
n_nat:	.string	"--native"
n_eval:	.string	"--eval"
n_force_eval: .string	"LYN_FORCE_EVAL"
n_dis:	.string	"--disasm"
n_o:	.string	"-o"
n_cc_c:	.string	"cc -Wa,--noexecstack -c -o '%s' '%s'"
n_asmsuf: .string	"%s.aot.S"
n_tmpfmt: .string	"%s/run"
n_main:	.string	"main"
n_bridge: .string	"AOT gap → eval\n"
n_dhead: .string	"Constant\nSetLocal\nPrint\nReturn"
n_use:	.string	"usage: lyn [--tree|--native] FILE | --aot SRC -o OUT | --alone SRC OUT | --check FILE"
n_fail:	.string	"native: emit failed"
n_si:	.string	"str_int"
n_sf:	.string	"str_float"
n_sftoa: .string	"  movq %%rax, %%rdi\n  call lyn_aot_str_float\n"
n_wa:	.string	"wrapping_add"
n_ws:	.string	"wrapping_sub"
n_wm:	.string	"wrapping_mul"
n_sitoa: .string	"  movq %%rax, %%rdi\n  call lyn_aot_str_int\n"
n_push:	.string	"  leaq -8(%%rsp), %%rsp\n  pushq %%rax\n"
n_pop:	.string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n"
n_kadd:	.string	"  call lyn_kernel_i64_add\n"
n_ksub:	.string	"  call lyn_kernel_i64_sub\n"
n_kmul:	.string	"  call lyn_kernel_i64_mul\n"
n_assert: .string	"assert"
n_as_chk: .string	"  testq %%rax, %%rax\n  jnz .L%d\n  lynfail lyn_aot_assert_fail\n.L%d:\n"
n_sconcat: .string	"str_concat"
n_slen:	.string	"str_len"
n_sslice: .string	"str_slice"
n_scat_call: .string	"  call lyn_aot_str_concat\n"
n_slen_call: .string	"  movq %%rax, %%rdi\n  call strlen@PLT\n"
n_sslice_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_str_slice\n"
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
n_get_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  movq 8(%%rdi,%%rsi,8), %%rax\n"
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
n_lset_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_list_set\n"
n_lpop_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_list_pop\n"
n_lslice_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_list_slice\n"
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
n_etag:	.string	"epi_tag"
n_isfor: .string	"is_foreign"
n_sqleval: .string	"sql_eval"
n_sheval: .string	"sh_eval"
n_label: .string	"label"
n_lok:	.string	"label_ok"
n_lof:	.string	"label_of"
n_lu:	.string	"label_unwrap"
n_lfl:	.string	"label_flows"
n_ver:	.string	"verified"
n_taint: .string	"taint"
n_infer: .string	"infer"
n_assume: .string	"assume"
n_vg:	.string	"verify_gate"
n_pv:	.string	"provenance"
n_pvok:	.string	"provenance_ok"
n_pvh:	.string	"provenance_hash"
n_pve:	.string	"provenance_extend"
n_pvw:	.string	"provenance_wire"
n_pvp:	.string	"provenance_parse"
n_intent: .string	"intent"
n_iok:	.string	"intent_ok"
n_iw:	.string	"intent_wire"
n_ip:	.string	"intent_parse"
n_wout_call: .string	"  movq %%rax, %%r8\n  popq %%rcx\n  leaq 8(%%rsp), %%rsp\n  popq %%rdx\n  leaq 8(%%rsp), %%rsp\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_wire_out\n"
n_ik_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_intent_k\n"
n_wiput_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_wire_inbox_put\n"
n_wilast_call: .string	"  call lyn_aot_wire_inbox_last\n"
n_hclr_call: .string	"  xorl %%eax, %%eax\n"
n_hoff_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_h_offer\n"
n_hclaim_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_h_claim\n"
n_sksum_call: .string	"  call lyn_aot_speak_k_sum\n"
n_srI_call: .string	"  call lyn_aot_speak_r_I\n"
n_etag_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_epi_tag\n"
n_isfor_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_is_foreign\n"
n_sqleval_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_sql_eval\n"
n_sheval_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_sh_eval\n"
n_label_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_label\n"
n_lok_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_label_ok\n"
n_lof_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_label_of\n"
n_lu_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_label_unwrap\n"
n_lfl_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_label_flows\n"
n_ver_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_verified\n"
n_taint_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_taint\n"
n_infer_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_infer\n"
n_assume_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_assume\n"
n_vg_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_verify_gate\n"
n_pv_call: .string	"  movq %%rax, %%r8\n  popq %%rcx\n  leaq 8(%%rsp), %%rsp\n  popq %%rdx\n  leaq 8(%%rsp), %%rsp\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_provenance\n"
n_pvok_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_provenance_ok\n"
n_pvh_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_provenance_hash\n"
n_pve_call: .string	"  movq %%rax, %%rcx\n  popq %%rdx\n  leaq 8(%%rsp), %%rsp\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_provenance_extend\n"
n_pvw_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_provenance_wire\n"
n_pvp_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_provenance_parse\n"
n_intent_call: .string	"  movq %%rax, %%r8\n  popq %%rcx\n  leaq 8(%%rsp), %%rsp\n  popq %%rdx\n  leaq 8(%%rsp), %%rsp\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_intent\n"
n_iok_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_intent_ok\n"
n_iw_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_intent_wire\n"
n_ip_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_intent_parse\n"
n_some:	.string	"Some"
n_none:	.string	"None"
n_ok:	.string	"Ok"
n_err:	.string	"Err"
n_some_call: .string	"  movq %%rax, %%rsi\n  movl $1, %%edi\n  call lyn_aot_tagged\n"
n_none_call: .string	"  xorl %%esi, %%esi\n  xorl %%edi, %%edi\n  call lyn_aot_tagged\n"
n_ok_call: .string	"  movq %%rax, %%rsi\n  movl $2, %%edi\n  call lyn_aot_tagged\n"
n_err_call: .string	"  movq %%rax, %%rsi\n  movl $3, %%edi\n  call lyn_aot_tagged\n"
n_coli:	.string	"col_i64"
n_cfl:	.string	"col_from_list"
n_cget:	.string	"col_get"
n_cset:	.string	"col_set"
n_csum:	.string	"col_sum"
n_cma:	.string	"col_map_add"
n_cfg:	.string	"col_filter_gt"
n_mmf:	.string	"mmap_file"
n_mml:	.string	"mmap_len"
n_mmi:	.string	"mmap_i64"
n_mms:	.string	"mmap_sum_i64"
n_ten:	.string	"tensor"
n_tnul:	.string	"tensor_numel"
n_trk:	.string	"tensor_rank"
n_tg:	.string	"tensor_get"
n_tsh:	.string	"tensor_shape"
n_trs:	.string	"tensor_reshape"
n_tad:	.string	"tensor_add"
n_coli_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_col_i64\n"
n_cfl_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_col_from_list\n"
n_cget_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_col_get\n"
n_cset_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_col_set\n"
n_csum_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_col_sum\n"
n_cma_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_col_map_add\n"
n_cfg_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_col_filter_gt\n"
n_mmf_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_mmap_file\n"
n_mml_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_mmap_len\n"
n_mmi_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_mmap_i64\n"
n_mms_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_mmap_sum_i64\n"
n_ten_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_tensor\n"
n_tnul_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_tensor_numel\n"
n_trk_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_tensor_rank\n"
n_tg_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_tensor_get\n"
n_tsh_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_tensor_shape\n"
n_trs_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_tensor_reshape\n"
n_tad_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_tensor_add\n"
n_mnew:	.string	"map_new"
n_mset:	.string	"map_set"
n_mget:	.string	"map_get"
n_jparse: .string	"json_parse"
n_jstr:	.string	"json_stringify"
n_sfmt:	.string	"str_format"
n_lmap:	.string	"list_map"
n_lfilt: .string	"list_filter"
n_mnew_call: .string	"  call lyn_aot_map_new\n"
n_mset_call: .string	"  movq %%rax, %%rdx\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_map_set\n"
n_mget_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_map_get\n"
n_jparse_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_json_parse\n"
n_jstr_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_json_stringify\n"
n_sfmt_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_str_format\n"
n_lmap_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_list_map\n"
n_lfilt_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_list_filter\n"
n_mput:	.string	"mem_put"
n_mgetm: .string	"mem_get"
n_mhas:	.string	"mem_has"
n_mhash: .string	"mem_hash"
n_mref:	.string	"mem_ref"
n_mpacl: .string	"mem_put_acl"
n_macl:	.string	"mem_acl"
n_mput_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_mem_put\n"
n_mgetm_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_mem_get\n"
n_mhas_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_mem_has\n"
n_mhash_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_mem_hash\n"
n_mref_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_mem_ref\n"
n_mpacl_call: .string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_mem_put_acl\n"
n_macl_call: .string	"  movq %%rax, %%rdi\n  call lyn_aot_mem_acl\n"
n_grad:	.string	"grad"
n_jvp:	.string	"jvp"
n_grad_rev: .string	"grad_rev"
n_vjp:	.string	"vjp"
n_grad_lea: .string	"  leaq %s(%%rip), %%rdi\n"
n_grad_call: .string	"  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_grad\n"
n_jvp_call: .string	"  popq %%rdx\n  leaq 8(%%rsp), %%rsp\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_jvp\n"
n_vjp_call: .string	"  popq %%rdx\n  leaq 8(%%rsp), %%rsp\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_vjp\n"
	.section	.note.GNU-stack,"",@progbits
