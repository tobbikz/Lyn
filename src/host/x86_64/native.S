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

	xorl	%eax, %eax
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
	.section	.note.GNU-stack,"",@progbits
