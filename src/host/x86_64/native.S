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
	call	net_stat_arm			/* #633: lyn stat asks this run for its network */
	leaq	n_steps(%rip), %rdi		/* #871: LYN_STEPS=N, a program that may do N steps and no more (docs/GUEST.md) */
	call	getenv@PLT
	testq	%rax, %rax
	je	1f
	movq	%rax, %rdi
	call	atol@PLT
	movq	%rax, task_steps(%rip)
	movl	$1, task_used(%rip)
1:
	cmpq	$0, self_off(%rip)		/* a program made by --alone: all that follows are its arguments */
	je	1f
	movl	%r13d, %edi
	movq	%r12, %rsi
	call	self_begin
	leaq	8(%r12), %rax
	movq	%rax, tx_argv(%rip)
	leal	-1(%r13), %eax
	movl	%eax, tx_argc(%rip)
	movq	(%r12), %r14
	jmp	.Lnat_eval_quiet
1:	movq	(%r12), %rdi			/* its name is a byte 1 and tools/x.lyn: it was started by this same program (tx_run) to run that */
	cmpb	$1, (%rdi)
	jne	1f
	leaq	1(%rdi), %rbx
	call	lyn_root
	movq	%rax, %rcx
	leaq	cmd_text(%rip), %rdi
	movl	$1023, %esi
	leaq	n_toolfmt(%rip), %rdx
	movq	%rbx, %r8
	xorl	%eax, %eax
	call	al_snprintf
	leaq	cmd_text(%rip), %r14
	leaq	n_tcmd(%rip), %rdi		/* those of tools/cmd have an image */
	movq	%rbx, %rsi
	movl	$10, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	2f
	movq	%r14, cmd_path(%rip)
2:	leaq	8(%r12), %rax
	movq	%rax, tx_argv(%rip)
	leal	-1(%r13), %eax
	movl	%eax, tx_argc(%rip)
	jmp	.Lnat_eval_quiet
1:	cmpl	$2, %r13d
	jl	.Lnno
	movq	8(%r12), %rbx
	movl	%r13d, %edi
	movq	%r12, %rsi
	call	nat_cj			/* --check --json FILE: tools/check_json.lyn (#798) */

	leaq	n_qa(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	leaq	lyn_qa_main(%rip), %rdx
	testl	%eax, %eax
	je	.Ltool
	leaq	n_guide(%rip), %rsi		/* #726: the cards are inside, no file is read */
	movq	%rbx, %rdi
	call	qcmp
	leaq	lyn_guide_main(%rip), %rdx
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
1:	leaq	n_part(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	cmpl	$4, %r13d
	jne	.Lnusage
	movq	16(%r12), %rdi
	movq	24(%r12), %rsi
	call	image_part
1:	leaq	n_aot(%rip), %rsi		/* --aot SRC -o OUT, --build OUT SRC: the same */
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	2f
	leaq	n_build(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	cmpl	$4, %r13d
	jne	2f
	movq	24(%r12), %rdi
	movq	16(%r12), %rsi
	call	image_alone
2:	cmpl	$5, %r13d
	jne	.Lnusage
	movq	24(%r12), %rdi
	leaq	n_o(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lnusage
	movq	16(%r12), %rdi
	movq	32(%r12), %rsi
	call	image_alone
1:
	leaq	n_eval(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Leval

.Lnno:
	/* lyn FILE.lyn */
	cmpl	$2, %r13d
	jne	.Lnno_args
	cmpb	$45, (%rbx)			/* leading '-' = flag */
	jne	.Lplain
	jmp	.Lnno_fe
.Lnno_args:
	/* lyn FILE.lyn ARG...: args() sees ARG... */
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
	/* --eval FILE ARG...: the same, for the first line of a script */
	cmpl	$3, %r13d
	jl	.Lnusage
	movq	16(%r12), %r14
	leaq	24(%r12), %rax
	movq	%rax, tx_argv(%rip)
	leal	-3(%r13), %eax
	movl	%eax, tx_argc(%rip)
	jmp	.Lnat_eval_quiet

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
	leaq	n_beside(%rip), %rdi		/* it begins with main; one that was started to work beside another one, with who that says */
	call	getenv@PLT
	leaq	n_main(%rip), %rcx
	testq	%rax, %rax
	cmoveq	%rcx, %rax
	movq	%rax, 32(%rsp)
	jmp	.Lnat_el
.Lnat_en:
	movq	24(%rsp), %rax
	movq	8(%rax), %rdi
	movq	32(%rsp), %rsi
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
	cmpq	$0, task_steps(%rip)
	jle	1f
	call	task_begin
	leaq	32(%rsp), %rdi
1:	xorl	%edx, %edx
	movq	8(%rsp), %rsi
	call	al_fn_call
	addq	$80, %rsp
	xorl	%eax, %eax
	jmp	.Lnret
.Lnat_enone:
	addq	$80, %rsp
	jmp	.Lnusage

.Lnusage:
	leaq	n_use(%rip), %rdi
	call	al_puts
	movl	$2, %edi
	call	exit@PLT
.Lnret:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	native_try, .-native_try

/* edi argc, rsi argv. When --check and --json are both there, run tools/check_json.lyn and never return. */
	.type	nat_cj, @function
nat_cj:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$4160, %rsp			/* 0 exe · 4096 helper · 4144 argv */
	movl	%edi, %r13d
	movq	%rsi, %r12
	xorl	%r14d, %r14d			/* json */
	xorl	%r15d, %r15d			/* check */
	xorl	%ebx, %ebx			/* file */
	movl	$1, %ebp
.Lcj_a:
	cmpl	%r13d, %ebp
	jge	.Lcj_g
	movq	(%r12,%rbp,8), %rdi
	leaq	n_json(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	movl	$1, %r14d
	jmp	2f
1:	movq	(%r12,%rbp,8), %rdi
	leaq	n_check(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	3f
	movl	$1, %r15d
	jmp	2f
3:	movq	(%r12,%rbp,8), %rdi
	cmpb	$45, (%rdi)
	je	2f
	testq	%rbx, %rbx
	jne	2f
	movq	%rdi, %rbx
2:	incl	%ebp
	jmp	.Lcj_a
.Lcj_g:
	cmpl	$0, %r14d
	je	.Lcj_no
	cmpl	$0, %r15d
	je	.Lcj_no
	leaq	n_self(%rip), %rdi
	movq	%rsp, %rsi
	movl	$4095, %edx
	call	readlink@PLT
	testq	%rax, %rax
	js	.Lcj_no
	movb	$0, (%rsp,%rax)
	call	lyn_root
	movq	%rax, %rcx
	leaq	4096(%rsp), %rdi
	movl	$256, %esi
	leaq	n_cjfmt(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	4144(%rsp), %rax
	movq	%rsp, (%rax)
	leaq	4096(%rsp), %rcx
	movq	%rcx, 8(%rax)
	testq	%rbx, %rbx
	je	4f
	movq	%rbx, 16(%rax)
	movq	$0, 24(%rax)
	jmp	5f
4:	movq	$0, 16(%rax)
5:	movq	%rsp, %rdi
	leaq	4144(%rsp), %rsi
	call	execv@PLT
	movl	$127, %edi
	call	exit@PLT
.Lcj_no:
	addq	$4160, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	nat_cj, .-nat_cj

	.section	.rodata
n_json:	.string	"--json"
n_check: .string	"--check"
n_self:	.string	"/proc/self/exe"
n_cjfmt: .string	"%s/tools/check_json.lyn"
n_qa:	.string	"qa"
n_word:	.string	"abcdefghijklmnopqrstuvwxyz"
n_images: .string	"--images"
n_alone: .string	"--alone"
n_part:	.string	"--part"
n_toolfmt: .string	"%s/%s"
n_tcmd:	.string	"tools/cmd/"
n_aot:	.string	"--aot"
n_cmdfmt: .string	"%s/tools/cmd/%s.lyn"
n_guide: .string	"guide"
n_build: .string	"--build"
n_eval:	.string	"--eval"
n_o:	.string	"-o"
n_main:	.string	"main"
n_beside: .string "LYN_BESIDE"
n_steps: .string "LYN_STEPS"
n_use:	.string	"usage: lyn FILE [ARG...] | --check FILE | --aot FILE -o OUT | debug FILE | prof FILE | code FILE FN | qa"
n_ws:	.string	"wrapping_sub"
n_push:	.string	"  leaq -8(%%rsp), %%rsp\n  pushq %%rax\n"
n_get:	.string	"get"
n_label: .string	"label"
n_lok:	.string	"label_ok"
n_lof:	.string	"label_of"
n_lu:	.string	"label_unwrap"
n_ver:	.string	"verified"
n_pv:	.string	"provenance"
n_ip:	.string	"intent_parse"
n_ten:	.string	"tensor"
n_trk:	.string	"tensor_rank"
n_tg:	.string	"tensor_get"
n_tsh:	.string	"tensor_shape"
n_trs:	.string	"tensor_reshape"
n_tad:	.string	"tensor_add"
n_mhash: .string	"mem_hash"
n_mref:	.string	"mem_ref"
n_macl:	.string	"mem_acl"
n_grad:	.string	"grad"
n_jvp:	.string	"jvp"
	.section	.note.GNU-stack,"",@progbits
