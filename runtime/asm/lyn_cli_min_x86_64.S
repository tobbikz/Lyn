	.file	"lyn_cli_min.c"
	.text
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC0:
	.ascii	"lyn_cli_min: C ent"
	.string	"ry (F-ASM-08\342\200\24622/99)\n  lyn_cli_min --version\n  LYN_ROOT=\342\200\246 lyn_cli_min demo | hello-c | arith-c | test | kernel-profile\n  LYN_ROOT=\342\200\246 lyn_cli_min --diagnose <file.lyn>\n  LYN_ROOT=\342\200\246 lyn_cli_min <file.lyn>\n  LYN_ROOT=\342\200\246 lyn_cli_min make | make install\n"
	.text
	.p2align 4
	.type	usage, @function
usage:
.LFB20:
	.cfi_startproc
	movq	stderr(%rip), %rcx
	movl	$274, %edx
	movl	$1, %esi
	leaq	.LC0(%rip), %rdi
	jmp	fwrite@PLT
	.cfi_endproc
.LFE20:
	.size	usage, .-usage
	.p2align 4
	.type	run_child, @function
run_child:
.LFB8:
	.cfi_startproc
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	movq	%rdi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	subq	$24, %rsp
	.cfi_def_cfa_offset 48
	movq	%fs:40, %rbx
	movq	%rbx, 8(%rsp)
	movq	%rsi, %rbx
	call	fork@PLT
	testl	%eax, %eax
	js	.L9
	jne	.L6
	testq	%rbx, %rbx
	je	.L7
	movq	%rbx, %rdi
	movl	$420, %edx
	movl	$577, %esi
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %ebx
	testl	%eax, %eax
	js	.L15
	movl	%eax, %edi
	movl	$1, %esi
	call	dup2@PLT
	movl	%ebx, %edi
	call	close@PLT
.L7:
	movq	0(%rbp), %rdi
	movq	%rbp, %rsi
	call	execvp@PLT
.L15:
	movl	$127, %edi
	call	_exit@PLT
	.p2align 4,,10
	.p2align 3
.L6:
	xorl	%edx, %edx
	leaq	4(%rsp), %rsi
	movl	%eax, %edi
	movl	$0, 4(%rsp)
	call	waitpid@PLT
	testl	%eax, %eax
	js	.L9
	movl	4(%rsp), %eax
	testb	$127, %al
	jne	.L9
	movzbl	%ah, %eax
	jmp	.L3
	.p2align 4,,10
	.p2align 3
.L9:
	movl	$1, %eax
.L3:
	movq	8(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L16
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	ret
.L16:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE8:
	.size	run_child, .-run_child
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	"/tmp"
.LC2:
	.string	"cc"
.LC3:
	.string	"-O2"
.LC4:
	.string	"-o"
.LC5:
	.string	"TMPDIR"
.LC6:
	.string	"%s/lyn_arith_asm_%d"
.LC7:
	.string	"x86_64"
	.section	.rodata.str1.8
	.align 8
.LC8:
	.string	"%s/runtime/asm/lyn_arith_asm_%s.S"
	.align 8
.LC9:
	.string	"%s/runtime/lyn_kernel_i64_add_%s.S"
	.align 8
.LC10:
	.string	"%s/runtime/lyn_kernel_i64_sub_%s.S"
	.align 8
.LC11:
	.string	"%s/runtime/lyn_kernel_i64_mul_%s.S"
	.align 8
.LC12:
	.string	"lyn_cli_min: arith-c assemble failed\n"
	.text
	.p2align 4
	.type	arith_c, @function
arith_c:
.LFB16:
	.cfi_startproc
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	leaq	.LC1(%rip), %r12
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	subq	$2720, %rsp
	.cfi_def_cfa_offset 2752
	movq	.LC13(%rip), %xmm3
	leaq	656(%rsp), %rax
	leaq	144(%rsp), %rbp
	movq	%fs:40, %rbx
	movq	%rbx, 2712(%rsp)
	movq	%rdi, %rbx
	movq	%rax, %xmm1
	movq	%rbp, %xmm4
	leaq	1168(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	1680(%rsp), %rax
	punpcklqdq	%xmm4, %xmm3
	movhps	(%rsp), %xmm1
	movq	%rax, %xmm2
	leaq	.LC5(%rip), %rdi
	movaps	%xmm1, 32(%rsp)
	leaq	2192(%rsp), %rax
	movq	%rax, (%rsp)
	movhps	(%rsp), %xmm2
	movaps	%xmm3, (%rsp)
	movaps	%xmm2, 16(%rsp)
	call	getenv@PLT
	testq	%rax, %rax
	je	.L18
	cmpb	$0, (%rax)
	cmovne	%rax, %r12
.L18:
	call	getpid@PLT
	movq	%r12, %rcx
	movl	$512, %esi
	movq	%rbp, %rdi
	movl	%eax, %r8d
	leaq	.LC6(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rbx, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC8(%rip), %rdx
	leaq	656(%rsp), %rdi
	call	snprintf@PLT
	movq	%rbx, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC9(%rip), %rdx
	leaq	1168(%rsp), %rdi
	call	snprintf@PLT
	movq	%rbx, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC10(%rip), %rdx
	leaq	1680(%rsp), %rdi
	call	snprintf@PLT
	movl	$512, %esi
	xorl	%eax, %eax
	movq	%rbx, %rcx
	leaq	2192(%rsp), %rdi
	leaq	.LC7(%rip), %r8
	leaq	.LC11(%rip), %rdx
	call	snprintf@PLT
	leaq	.LC3(%rip), %rax
	movdqa	32(%rsp), %xmm6
	xorl	%esi, %esi
	movdqa	16(%rsp), %xmm7
	movdqa	(%rsp), %xmm4
	movq	%rax, %xmm5
	leaq	64(%rsp), %rdi
	movq	.LC14(%rip), %xmm0
	movaps	%xmm6, 80(%rsp)
	movq	$0, 128(%rsp)
	punpcklqdq	%xmm5, %xmm0
	movaps	%xmm7, 96(%rsp)
	movaps	%xmm0, 64(%rsp)
	movaps	%xmm4, 112(%rsp)
	call	run_child
	testl	%eax, %eax
	jne	.L25
	movq	%rbp, %xmm0
	leaq	48(%rsp), %rdi
	xorl	%esi, %esi
	movaps	%xmm0, 48(%rsp)
	call	run_child
.L17:
	movq	2712(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L26
	addq	$2720, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 32
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
.L25:
	.cfi_restore_state
	movq	stderr(%rip), %rcx
	movl	$37, %edx
	movl	$1, %esi
	leaq	.LC12(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %eax
	jmp	.L17
.L26:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE16:
	.size	arith_c, .-arith_c
	.section	.rodata.str1.1
.LC15:
	.string	"%s/lyn_cli_min_parse_%d"
.LC16:
	.string	"%s/lyn_cli_min_check_%d"
.LC17:
	.string	"%s/lyn_cli_min_run_%d"
.LC18:
	.string	"%s/lyn_cli_min_ast_%d.txt"
	.section	.rodata.str1.8
	.align 8
.LC19:
	.string	"%s/runtime/asm/lyn_parse_hello_%s.S"
	.align 8
.LC20:
	.string	"%s/runtime/asm/lyn_check_hello_%s.S"
	.align 8
.LC21:
	.string	"%s/runtime/asm/lyn_run_hello_%s.S"
	.section	.rodata.str1.1
.LC22:
	.string	"%s/runtime/lyn_asm_cmp_%s.S"
	.section	.rodata.str1.8
	.align 8
.LC23:
	.string	"lyn_cli_min: assemble .S failed\n"
	.text
	.p2align 4
	.type	build_ctools, @function
build_ctools:
.LFB11:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	leaq	.LC3(%rip), %rax
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	movq	%rax, %xmm7
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	leaq	.LC1(%rip), %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	movq	%rdi, %rbx
	leaq	.LC5(%rip), %rdi
	subq	$3880, %rsp
	.cfi_def_cfa_offset 3936
	movq	.LC14(%rip), %xmm0
	movq	%fs:40, %r12
	movq	%r12, 3864(%rsp)
	movq	%rsi, %r12
	leaq	1296(%rsp), %rax
	movq	%rax, %xmm2
	leaq	1808(%rsp), %rax
	punpcklqdq	%xmm7, %xmm0
	movq	%rax, (%rsp)
	leaq	2320(%rsp), %rax
	movhps	(%rsp), %xmm2
	movq	%rax, %xmm3
	leaq	2832(%rsp), %rax
	movaps	%xmm0, 80(%rsp)
	movq	%rax, (%rsp)
	leaq	.LC4(%rip), %rax
	movhps	(%rsp), %xmm3
	movq	%rax, %xmm1
	leaq	3344(%rsp), %rax
	movaps	%xmm2, 64(%rsp)
	movq	%rax, %xmm4
	leaq	784(%rsp), %rax
	movaps	%xmm3, 48(%rsp)
	movq	%rax, %xmm5
	leaq	272(%rsp), %rax
	punpcklqdq	%xmm1, %xmm4
	movq	%rax, %xmm6
	punpcklqdq	%xmm1, %xmm5
	movaps	%xmm4, 32(%rsp)
	punpcklqdq	%xmm1, %xmm6
	movaps	%xmm5, 16(%rsp)
	movaps	%xmm6, (%rsp)
	call	getenv@PLT
	movdqa	80(%rsp), %xmm0
	testq	%rax, %rax
	je	.L28
	cmpb	$0, (%rax)
	cmovne	%rax, %rbp
.L28:
	movaps	%xmm0, 80(%rsp)
	leaq	512(%r12), %r15
	leaq	1024(%r12), %r14
	call	getpid@PLT
	movq	%rbp, %rcx
	movl	$512, %esi
	movq	%r12, %rdi
	movl	%eax, %r13d
	movl	%eax, %r8d
	leaq	.LC15(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	%r13d, %r8d
	movq	%rbp, %rcx
	movl	$512, %esi
	leaq	.LC16(%rip), %rdx
	movq	%r15, %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	%r13d, %r8d
	movq	%rbp, %rcx
	movl	$512, %esi
	leaq	.LC17(%rip), %rdx
	movq	%r14, %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	%r13d, %r8d
	movq	%rbp, %rcx
	movl	$512, %esi
	leaq	1536(%r12), %rdi
	leaq	.LC18(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rbx, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC19(%rip), %rdx
	leaq	272(%rsp), %rdi
	call	snprintf@PLT
	movq	%rbx, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC20(%rip), %rdx
	leaq	784(%rsp), %rdi
	call	snprintf@PLT
	movq	%rbx, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC21(%rip), %rdx
	leaq	1296(%rsp), %rdi
	call	snprintf@PLT
	movq	%rbx, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC9(%rip), %rdx
	leaq	1808(%rsp), %rdi
	call	snprintf@PLT
	movq	%rbx, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC10(%rip), %rdx
	leaq	2320(%rsp), %rdi
	call	snprintf@PLT
	movq	%rbx, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC11(%rip), %rdx
	leaq	2832(%rsp), %rdi
	call	snprintf@PLT
	movl	$512, %esi
	xorl	%eax, %eax
	movq	%rbx, %rcx
	leaq	3344(%rsp), %rdi
	leaq	.LC7(%rip), %r8
	leaq	.LC22(%rip), %rdx
	call	snprintf@PLT
	movdqa	(%rsp), %xmm7
	xorl	%esi, %esi
	movdqa	80(%rsp), %xmm0
	movdqa	16(%rsp), %xmm1
	movdqa	48(%rsp), %xmm2
	leaq	96(%rsp), %rdi
	movq	%r12, 128(%rsp)
	movdqa	32(%rsp), %xmm3
	movaps	%xmm7, 112(%rsp)
	movdqa	64(%rsp), %xmm7
	movq	$0, 136(%rsp)
	movq	%r15, 176(%rsp)
	movq	$0, 184(%rsp)
	movq	%r14, 256(%rsp)
	movq	$0, 264(%rsp)
	movaps	%xmm0, 96(%rsp)
	movaps	%xmm0, 144(%rsp)
	movaps	%xmm1, 160(%rsp)
	movaps	%xmm0, 192(%rsp)
	movaps	%xmm7, 208(%rsp)
	movaps	%xmm2, 224(%rsp)
	movaps	%xmm3, 240(%rsp)
	call	run_child
	testl	%eax, %eax
	jne	.L31
	xorl	%esi, %esi
	leaq	144(%rsp), %rdi
	call	run_child
	testl	%eax, %eax
	je	.L36
.L31:
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	movl	$1, %esi
	leaq	.LC23(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %eax
.L27:
	movq	3864(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L37
	addq	$3880, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%rbp
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r13
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	ret
.L36:
	.cfi_restore_state
	xorl	%esi, %esi
	leaq	192(%rsp), %rdi
	call	run_child
	testl	%eax, %eax
	je	.L27
	jmp	.L31
.L37:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE11:
	.size	build_ctools, .-build_ctools
	.section	.rodata.str1.1
.LC24:
	.string	"/dev/null"
	.text
	.p2align 4
	.type	run_with_tools, @function
run_with_tools:
.LFB12:
	.cfi_startproc
	pushq	%r14
	.cfi_def_cfa_offset 16
	.cfi_offset 14, -16
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	leaq	1536(%rdi), %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	movq	%rdi, %rbx
	subq	$96, %rsp
	.cfi_def_cfa_offset 128
	movq	%fs:40, %r14
	movq	%r14, 88(%rsp)
	movq	%rdx, %r14
	movq	%rdi, (%rsp)
	movq	%rsp, %rdi
	movq	%rsi, 8(%rsp)
	movq	%rbp, %rsi
	movq	$0, 16(%rsp)
	call	run_child
	testl	%eax, %eax
	je	.L39
.L41:
	movl	$1, %eax
.L38:
	movq	88(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L44
	addq	$96, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 32
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L39:
	.cfi_restore_state
	leaq	512(%rbx), %rax
	leaq	32(%rsp), %rdi
	movq	%rbp, 40(%rsp)
	leaq	.LC24(%rip), %rsi
	movq	%rax, 32(%rsp)
	movq	$0, 48(%rsp)
	call	run_child
	testl	%eax, %eax
	jne	.L41
	addq	$1024, %rbx
	leaq	64(%rsp), %rdi
	movq	%r14, %rsi
	movq	%rbp, 72(%rsp)
	movq	%rbx, 64(%rsp)
	movq	$0, 80(%rsp)
	call	run_child
	jmp	.L38
.L44:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE12:
	.size	run_with_tools, .-run_with_tools
	.section	.rodata.str1.1
.LC25:
	.string	"corpus/hello.lyn"
.LC26:
	.string	"%s"
.LC27:
	.string	"%s/%s"
.LC28:
	.string	"ok   %s\n"
.LC29:
	.string	"FAIL %s\n"
.LC30:
	.string	"skip %s  (missing)\n"
	.section	.rodata.str1.8
	.align 8
.LC31:
	.string	"c_test  passed=%d failed=%d skipped=%d\n"
	.text
	.p2align 4
	.type	test_c, @function
test_c:
.LFB14:
	.cfi_startproc
	subq	$2648, %rsp
	.cfi_def_cfa_offset 2656
	movq	%r12, 2616(%rsp)
	movq	%r13, 2624(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	movq	%rdi, %r13
	movq	%rbx, 2600(%rsp)
	.cfi_offset 3, -56
	movq	%fs:40, %rbx
	movq	%rbx, 2584(%rsp)
	movq	%rsi, %rbx
	leaq	16(%rsp), %rsi
	call	build_ctools
	movl	%eax, %r12d
	testl	%eax, %eax
	jne	.L45
	movq	%rbp, 2608(%rsp)
	movq	%r14, 2632(%rsp)
	testq	%rbx, %rbx
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	je	.L47
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L47
	leaq	2064(%rsp), %rbp
	cmpb	$47, %al
	je	.L65
	movq	%rbx, %r8
	movq	%r13, %rcx
	leaq	.LC27(%rip), %rdx
	movq	%rbp, %rdi
	movl	$512, %esi
	xorl	%eax, %eax
	call	snprintf@PLT
.L49:
	movq	%rbp, %rsi
	leaq	.LC24(%rip), %rdx
	leaq	16(%rsp), %rdi
	call	run_with_tools
	movq	%rbp, %rsi
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.L50
	leaq	.LC28(%rip), %rdi
	xorl	%eax, %eax
	movl	$1, %r12d
	call	printf@PLT
	xorl	%ecx, %ecx
	movl	%ecx, 12(%rsp)
	jmp	.L51
.L67:
	.cfi_offset 15, -16
	movq	2640(%rsp), %r15
	.cfi_restore 15
.L51:
	movl	12(%rsp), %ecx
	movl	%r14d, %edx
	movl	%r12d, %esi
	xorl	%eax, %eax
	leaq	.LC31(%rip), %rdi
	xorl	%r12d, %r12d
	call	printf@PLT
	testl	%r14d, %r14d
	movq	2608(%rsp), %rbp
	.cfi_restore 6
	movq	2632(%rsp), %r14
	.cfi_restore 14
	setne	%r12b
.L45:
	movq	2584(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L66
	movl	%r12d, %eax
	movq	2600(%rsp), %rbx
	movq	2616(%rsp), %r12
	movq	2624(%rsp), %r13
	addq	$2648, %rsp
	.cfi_def_cfa_offset 8
	ret
.L47:
	.cfi_def_cfa_offset 2656
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	xorl	%eax, %eax
	movq	%r15, 2640(%rsp)
	xorl	%r14d, %r14d
	leaq	defaults.1(%rip), %rbx
	movl	%eax, 12(%rsp)
	.cfi_offset 15, -16
	leaq	.LC25(%rip), %r15
	leaq	2064(%rsp), %rbp
	jmp	.L55
	.p2align 4,,10
	.p2align 3
.L69:
	leaq	.LC28(%rip), %rdi
	addl	$1, %r12d
	call	printf@PLT
.L53:
	movq	8(%rbx), %r15
	addq	$8, %rbx
	testq	%r15, %r15
	je	.L67
.L55:
	movl	$512, %esi
	movq	%rbp, %rdi
	xorl	%eax, %eax
	movq	%r15, %r8
	movq	%r13, %rcx
	leaq	.LC27(%rip), %rdx
	call	snprintf@PLT
	movl	$4, %esi
	movq	%rbp, %rdi
	call	access@PLT
	testl	%eax, %eax
	jne	.L68
	movq	%rbp, %rsi
	leaq	.LC24(%rip), %rdx
	leaq	16(%rsp), %rdi
	call	run_with_tools
	movq	%r15, %rsi
	testl	%eax, %eax
	je	.L69
	leaq	.LC29(%rip), %rdi
	xorl	%eax, %eax
	addl	$1, %r14d
	call	printf@PLT
	jmp	.L53
	.p2align 4,,10
	.p2align 3
.L68:
	movq	%r15, %rsi
	leaq	.LC30(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	addl	$1, 12(%rsp)
	jmp	.L53
.L65:
	.cfi_restore 15
	movq	%rbx, %rcx
	leaq	.LC26(%rip), %rdx
	movq	%rbp, %rdi
	xorl	%eax, %eax
	movl	$512, %esi
	call	snprintf@PLT
	jmp	.L49
.L50:
	leaq	.LC29(%rip), %rdi
	xorl	%eax, %eax
	movl	$1, %r14d
	call	printf@PLT
	xorl	%edx, %edx
	movl	%edx, 12(%rsp)
	jmp	.L51
.L66:
	.cfi_restore 6
	.cfi_restore 14
	movq	%rbp, 2608(%rsp)
	movq	%r14, 2632(%rsp)
	movq	%r15, 2640(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE14:
	.size	test_c, .-test_c
	.section	.rodata.str1.1
.LC32:
	.string	"%s/examples/hello.lyn"
	.text
	.p2align 4
	.type	hello_c, @function
hello_c:
.LFB13:
	.cfi_startproc
	subq	$2600, %rsp
	.cfi_def_cfa_offset 2608
	movq	%rbx, 2576(%rsp)
	.cfi_offset 3, -32
	movq	%rdi, %rbx
	movq	%rbp, 2584(%rsp)
	.cfi_offset 6, -24
	movq	%fs:40, %rbp
	movq	%rbp, 2568(%rsp)
	movq	%rsi, %rbp
	movq	%rsp, %rsi
	call	build_ctools
	testl	%eax, %eax
	jne	.L70
	movq	%r12, 2592(%rsp)
	.cfi_offset 12, -16
	leaq	2048(%rsp), %r12
	testq	%rbp, %rbp
	je	.L72
	movzbl	0(%rbp), %eax
	testb	%al, %al
	jne	.L83
.L72:
	movq	%rbx, %rcx
	leaq	.LC32(%rip), %rdx
	movq	%r12, %rdi
	xorl	%eax, %eax
	movl	$512, %esi
	call	snprintf@PLT
.L74:
	movq	%r12, %rsi
	xorl	%edx, %edx
	movq	%rsp, %rdi
	call	run_with_tools
	movq	2592(%rsp), %r12
	.cfi_restore 12
.L70:
	movq	2568(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L84
	movq	2576(%rsp), %rbx
	movq	2584(%rsp), %rbp
	addq	$2600, %rsp
	.cfi_def_cfa_offset 8
	ret
.L83:
	.cfi_def_cfa_offset 2608
	.cfi_offset 12, -16
	cmpb	$47, %al
	je	.L85
	movq	%rbp, %r8
	movq	%rbx, %rcx
	leaq	.LC27(%rip), %rdx
	movq	%r12, %rdi
	movl	$512, %esi
	xorl	%eax, %eax
	call	snprintf@PLT
	jmp	.L74
.L85:
	movq	%rbp, %rcx
	leaq	.LC26(%rip), %rdx
	movq	%r12, %rdi
	xorl	%eax, %eax
	movl	$512, %esi
	call	snprintf@PLT
	jmp	.L74
.L84:
	.cfi_restore 12
	movq	%r12, 2592(%rsp)
	.cfi_offset 12, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE13:
	.size	hello_c, .-hello_c
	.section	.rodata.str1.1
.LC33:
	.string	"%s/lyn_kprof_%d"
	.section	.rodata.str1.8
	.align 8
.LC34:
	.string	"%s/runtime/asm/lyn_kernels_bench_%s.S"
	.align 8
.LC35:
	.string	"lyn_cli_min: kernel-profile assemble failed\n"
	.section	.rodata.str1.1
.LC36:
	.string	"mul"
.LC37:
	.string	"add"
.LC38:
	.string	"%s/kadd_%d.txt"
.LC39:
	.string	"%s/kmul_%d.txt"
.LC40:
	.string	"["
.LC41:
	.string	"  {"
	.section	.rodata.str1.8
	.align 8
.LC42:
	.string	"    \"kernel\": \"lyn_kernel_i64_add\","
	.section	.rodata.str1.1
.LC43:
	.string	"    \"impl_lang\": \"asm\","
	.section	.rodata.str1.8
	.align 8
.LC44:
	.string	"    \"source\": \"runtime/lyn_kernel_i64_add_%s.S\",\n"
	.align 8
.LC45:
	.string	"    \"note\": \"F-ASM-13 C CLI kernel-profile\""
	.section	.rodata.str1.1
.LC46:
	.string	"  },"
	.section	.rodata.str1.8
	.align 8
.LC47:
	.string	"    \"kernel\": \"lyn_kernel_i64_mul\","
	.align 8
.LC48:
	.string	"    \"source\": \"runtime/lyn_kernel_i64_mul_%s.S\",\n"
	.section	.rodata.str1.1
.LC49:
	.string	"    \"note\": \"F-ASM-01/13\""
.LC50:
	.string	"  }"
.LC51:
	.string	"]"
	.text
	.p2align 4
	.type	kernel_profile_c, @function
kernel_profile_c:
.LFB17:
	.cfi_startproc
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	leaq	.LC1(%rip), %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	subq	$3280, %rsp
	.cfi_def_cfa_offset 3312
	movq	.LC13(%rip), %xmm4
	leaq	1216(%rsp), %rax
	leaq	704(%rsp), %rbx
	movq	%fs:40, %r12
	movq	%r12, 3272(%rsp)
	movq	%rdi, %r12
	movq	%rax, %xmm2
	movq	%rbx, %xmm5
	leaq	1728(%rsp), %rax
	movq	%rax, (%rsp)
	leaq	2240(%rsp), %rax
	punpcklqdq	%xmm5, %xmm4
	movhps	(%rsp), %xmm2
	movq	%rax, %xmm3
	leaq	.LC5(%rip), %rdi
	movaps	%xmm2, 32(%rsp)
	leaq	2752(%rsp), %rax
	movq	%rax, (%rsp)
	movhps	(%rsp), %xmm3
	movaps	%xmm4, (%rsp)
	movaps	%xmm3, 16(%rsp)
	call	getenv@PLT
	testq	%rax, %rax
	je	.L87
	cmpb	$0, (%rax)
	cmovne	%rax, %rbp
.L87:
	call	getpid@PLT
	movq	%rbp, %rcx
	movl	$512, %esi
	movq	%rbx, %rdi
	movl	%eax, %r8d
	leaq	.LC33(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%r12, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC34(%rip), %rdx
	leaq	1216(%rsp), %rdi
	call	snprintf@PLT
	movq	%r12, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC9(%rip), %rdx
	leaq	1728(%rsp), %rdi
	call	snprintf@PLT
	movq	%r12, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC7(%rip), %r8
	leaq	.LC10(%rip), %rdx
	leaq	2240(%rsp), %rdi
	call	snprintf@PLT
	movl	$512, %esi
	xorl	%eax, %eax
	movq	%r12, %rcx
	leaq	2752(%rsp), %rdi
	leaq	.LC7(%rip), %r8
	leaq	.LC11(%rip), %rdx
	call	snprintf@PLT
	leaq	.LC3(%rip), %rax
	movdqa	32(%rsp), %xmm7
	xorl	%esi, %esi
	movq	%rax, %xmm6
	movdqa	16(%rsp), %xmm5
	leaq	112(%rsp), %rdi
	movq	.LC14(%rip), %xmm0
	movq	$0, 176(%rsp)
	punpcklqdq	%xmm6, %xmm0
	movdqa	(%rsp), %xmm6
	movaps	%xmm7, 128(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm5, 144(%rsp)
	movaps	%xmm6, 160(%rsp)
	call	run_child
	testl	%eax, %eax
	jne	.L95
	leaq	.LC36(%rip), %rax
	movq	%rbx, %xmm1
	movq	%rbx, %xmm0
	movq	%rax, %xmm7
	leaq	.LC37(%rip), %rax
	punpcklqdq	%xmm7, %xmm1
	movq	%rax, %xmm7
	punpcklqdq	%xmm7, %xmm0
	movaps	%xmm1, 16(%rsp)
	movaps	%xmm0, (%rsp)
	call	getpid@PLT
	movq	%rbp, %rcx
	leaq	.LC38(%rip), %rdx
	movl	$256, %esi
	movl	%eax, %r8d
	leaq	192(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	call	getpid@PLT
	leaq	.LC39(%rip), %rdx
	movl	$256, %esi
	movq	%rbp, %rcx
	movl	%eax, %r8d
	leaq	448(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movdqa	(%rsp), %xmm0
	xorl	%eax, %eax
	xorl	%edx, %edx
	movdqa	16(%rsp), %xmm1
	leaq	48(%rsp), %rdi
	movq	%rax, 64(%rsp)
	leaq	192(%rsp), %rsi
	movq	%rdx, 96(%rsp)
	movaps	%xmm0, 48(%rsp)
	movaps	%xmm1, 80(%rsp)
	call	run_child
	testl	%eax, %eax
	je	.L96
.L90:
	movl	$1, %ebx
.L86:
	movq	3272(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L97
	addq	$3280, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 32
	movl	%ebx, %eax
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
.L96:
	.cfi_restore_state
	leaq	80(%rsp), %rdi
	leaq	448(%rsp), %rsi
	call	run_child
	movl	%eax, %ebx
	testl	%eax, %eax
	jne	.L90
	leaq	.LC40(%rip), %rdi
	call	puts@PLT
	leaq	.LC41(%rip), %rdi
	call	puts@PLT
	leaq	.LC42(%rip), %rdi
	call	puts@PLT
	leaq	.LC43(%rip), %rdi
	call	puts@PLT
	leaq	.LC7(%rip), %rsi
	leaq	.LC44(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	.LC45(%rip), %rdi
	call	puts@PLT
	leaq	.LC46(%rip), %rdi
	call	puts@PLT
	leaq	.LC41(%rip), %rdi
	call	puts@PLT
	leaq	.LC47(%rip), %rdi
	call	puts@PLT
	leaq	.LC43(%rip), %rdi
	call	puts@PLT
	leaq	.LC7(%rip), %rsi
	leaq	.LC48(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	.LC49(%rip), %rdi
	call	puts@PLT
	leaq	.LC50(%rip), %rdi
	call	puts@PLT
	leaq	.LC51(%rip), %rdi
	call	puts@PLT
	jmp	.L86
.L95:
	movq	stderr(%rip), %rcx
	movl	$44, %edx
	movl	$1, %esi
	leaq	.LC35(%rip), %rdi
	call	fwrite@PLT
	jmp	.L90
.L97:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE17:
	.size	kernel_profile_c, .-kernel_profile_c
	.section	.rodata.str1.1
.LC52:
	.string	"r"
.LC53:
	.string	"diagnose: open %s failed\n"
.LC54:
	.string	"read_file"
.LC55:
	.string	"write_file"
.LC56:
	.string	"ensure_dir"
.LC57:
	.string	"/fs"
.LC58:
	.string	">U/io{"
.LC59:
	.string	"! fs"
.LC60:
	.string	",fs"
.LC61:
	.string	"/io{"
	.section	.rodata.str1.8
	.align 8
.LC62:
	.string	"{\"code\":\"E301\",\"severity\":\"error\",\"message\":\"needs effect fs\"}"
	.section	.rodata.str1.1
.LC63:
	.string	"{\"ok\":true,\"path\":\"%s\"}\n"
.LC64:
	.string	">U/io "
.LC65:
	.string	")>U/io{"
	.text
	.p2align 4
	.type	diagnose_c, @function
diagnose_c:
.LFB19:
	.cfi_startproc
	subq	$8776, %rsp
	.cfi_def_cfa_offset 8784
	movq	%rbp, 8752(%rsp)
	.cfi_offset 6, -32
	leaq	16(%rsp), %rbp
	movq	%rbx, 8744(%rsp)
	movq	%r12, 8760(%rsp)
	movq	%fs:40, %rax
	movq	%rax, 8728(%rsp)
	xorl	%eax, %eax
	cmpb	$47, (%rsi)
	.cfi_offset 3, -40
	.cfi_offset 12, -24
	je	.L139
	movq	%rsi, %r8
	movq	%rdi, %rcx
	leaq	.LC27(%rip), %rdx
	movq	%rbp, %rdi
	movl	$512, %esi
	xorl	%eax, %eax
	call	snprintf@PLT
.L100:
	leaq	.LC52(%rip), %rsi
	movq	%rbp, %rdi
	call	fopen@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L140
	movq	%rax, %rcx
	movl	$8191, %edx
	movl	$1, %esi
	movq	%r13, 8768(%rsp)
	leaq	528(%rsp), %rdi
	.cfi_offset 13, -16
	call	fread@PLT
	movq	%r12, %rdi
	leaq	code.0(%rip), %r12
	movq	%rax, %rbx
	movb	$0, 528(%rsp,%rax)
	call	fclose@PLT
	testq	%rbx, %rbx
	je	.L103
	xorl	%eax, %eax
	xorl	%edx, %edx
	leaq	code.0(%rip), %r12
	.p2align 6
	.p2align 4
	.p2align 3
.L110:
	movzbl	528(%rsp,%rax), %ecx
	leaq	1(%rax), %rsi
	cmpb	$47, %cl
	je	.L141
	movb	%cl, (%r12,%rdx)
	movq	%rsi, %rax
	addq	$1, %rdx
.L109:
	cmpq	%rbx, %rax
	jb	.L110
.L124:
	movq	%rdx, %rbx
	jmp	.L103
	.p2align 4,,10
	.p2align 3
.L141:
	cmpq	%rbx, %rsi
	jnb	.L105
	cmpb	$47, 528(%rsp,%rsi)
	je	.L106
	movb	$47, (%r12,%rdx)
	movq	%rsi, %rax
	addq	$1, %rdx
	jmp	.L110
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L106:
	cmpb	$10, 528(%rsp,%rax)
	je	.L109
	addq	$1, %rax
	cmpq	%rax, %rbx
	jne	.L106
	jmp	.L124
	.p2align 4,,10
	.p2align 3
.L105:
	movb	$47, (%r12,%rdx)
	leaq	1(%rdx), %rbx
.L103:
	leaq	.LC54(%rip), %rsi
	movq	%r12, %rdi
	movb	$0, (%r12,%rbx)
	call	strstr@PLT
	testq	%rax, %rax
	je	.L142
.L111:
	movl	$1, %ebx
.L113:
	leaq	.LC57(%rip), %rsi
	movq	%r12, %rdi
	call	strstr@PLT
	leaq	.LC58(%rip), %rsi
	movq	%r12, %rdi
	movq	%rax, %r13
	call	strstr@PLT
	movq	%rax, %rdx
	testq	%r13, %r13
	je	.L143
.L114:
	testq	%rdx, %rdx
	je	.L144
.L116:
	movq	%rbp, %rsi
	leaq	.LC63(%rip), %rdi
	xorl	%eax, %eax
	xorl	%ebx, %ebx
	call	printf@PLT
	movq	8768(%rsp), %r13
	.cfi_restore 13
.L98:
	movq	8728(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L145
	movl	%ebx, %eax
	movq	8752(%rsp), %rbp
	movq	8744(%rsp), %rbx
	movq	8760(%rsp), %r12
	addq	$8776, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L139:
	.cfi_restore_state
	movq	%rsi, %rcx
	leaq	.LC26(%rip), %rdx
	movl	$512, %esi
	movq	%rbp, %rdi
	call	snprintf@PLT
	jmp	.L100
.L143:
	.cfi_offset 13, -16
	leaq	.LC59(%rip), %rsi
	movq	%r12, %rdi
	movq	%rax, 8(%rsp)
	call	strstr@PLT
	movq	8(%rsp), %rdx
	testq	%rax, %rax
	jne	.L114
	leaq	.LC60(%rip), %rsi
	movq	%r12, %rdi
	movq	%rdx, 8(%rsp)
	call	strstr@PLT
	movq	8(%rsp), %rdx
	testq	%rax, %rax
	jne	.L114
	testq	%rdx, %rdx
	jne	.L118
	leaq	.LC64(%rip), %rsi
	movq	%r12, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L118
	leaq	.LC65(%rip), %rsi
	movq	%r12, %rdi
	xorl	%r13d, %r13d
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L118
	jmp	.L121
.L142:
	leaq	.LC55(%rip), %rsi
	movq	%r12, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L111
	leaq	.LC56(%rip), %rsi
	movq	%r12, %rdi
	xorl	%ebx, %ebx
	call	strstr@PLT
	testq	%rax, %rax
	setne	%bl
	jmp	.L113
.L144:
	leaq	.LC64(%rip), %rsi
	movq	%r12, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L116
	leaq	.LC65(%rip), %rsi
	movq	%r12, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L116
	movl	$1, %r13d
.L121:
	leaq	.LC61(%rip), %rsi
	movq	%r12, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L116
	testl	%r13d, %r13d
	jne	.L116
.L118:
	testl	%ebx, %ebx
	je	.L116
	leaq	.LC62(%rip), %rdi
	call	puts@PLT
	movq	8768(%rsp), %r13
	.cfi_restore 13
	jmp	.L98
.L140:
	movq	stderr(%rip), %rdi
	movq	%rbp, %rdx
	leaq	.LC53(%rip), %rsi
	xorl	%eax, %eax
	movl	$1, %ebx
	call	fprintf@PLT
	jmp	.L98
.L145:
	movq	%r13, 8768(%rsp)
	.cfi_offset 13, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE19:
	.size	diagnose_c, .-diagnose_c
	.p2align 4
	.type	mkdir_p, @function
mkdir_p:
.LFB10:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	subq	$528, %rsp
	.cfi_def_cfa_offset 544
	movq	%fs:40, %rbx
	movq	%rbx, 520(%rsp)
	movq	%rdi, %rbx
	call	strlen@PLT
	cmpq	$511, %rax
	jbe	.L147
.L152:
	movl	$1, %eax
.L146:
	movq	520(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L166
	addq	$528, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 16
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
.L147:
	.cfi_restore_state
	leaq	1(%rax), %rdx
	movq	%rbx, %rsi
	movq	%rsp, %rdi
	call	memcpy@PLT
	movzbl	1(%rsp), %eax
	testb	%al, %al
	je	.L149
	leaq	1(%rsp), %rbx
	jmp	.L153
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L150:
	movzbl	1(%rbx), %eax
	addq	$1, %rbx
	testb	%al, %al
	je	.L149
.L153:
	cmpb	$47, %al
	jne	.L150
	movb	$0, (%rbx)
	movl	$493, %esi
	movq	%rsp, %rdi
	call	mkdir@PLT
	testl	%eax, %eax
	je	.L151
	call	__errno_location@PLT
	cmpl	$17, (%rax)
	jne	.L152
.L151:
	movb	$47, (%rbx)
	movzbl	1(%rbx), %eax
	addq	$1, %rbx
	testb	%al, %al
	jne	.L153
.L149:
	movl	$493, %esi
	movq	%rsp, %rdi
	call	mkdir@PLT
	testl	%eax, %eax
	je	.L146
	call	__errno_location@PLT
	cmpl	$17, (%rax)
	setne	%al
	movzbl	%al, %eax
	jmp	.L146
.L166:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE10:
	.size	mkdir_p, .-mkdir_p
	.section	.rodata.str1.1
.LC66:
	.string	"rb"
.LC67:
	.string	"wb"
	.text
	.p2align 4
	.type	copy_file, @function
copy_file:
.LFB9:
	.cfi_startproc
	subq	$4136, %rsp
	.cfi_def_cfa_offset 4144
	movq	%rbx, 4112(%rsp)
	.cfi_offset 3, -32
	movq	%fs:40, %rbx
	movq	%rbx, 4104(%rsp)
	movq	%rsi, %rbx
	leaq	.LC66(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L168
	leaq	.LC67(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 4120(%rsp)
	.cfi_offset 6, -24
	movq	%rax, %rbp
	movq	%r12, 4128(%rsp)
	.cfi_offset 12, -16
	call	fopen@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	jne	.L169
	jmp	.L180
	.p2align 4,,10
	.p2align 3
.L171:
	movq	%r12, %rcx
	movq	%rbx, %rdx
	movl	$1, %esi
	movq	%rsp, %rdi
	call	fwrite@PLT
	cmpq	%rbx, %rax
	jne	.L181
.L169:
	movq	%rbp, %rcx
	movl	$4096, %edx
	movl	$1, %esi
	movq	%rsp, %rdi
	call	fread@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	jne	.L171
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	%r12, %rdi
	call	fclose@PLT
	movq	4120(%rsp), %rbp
	.cfi_restore 6
	movq	4128(%rsp), %r12
	.cfi_restore 12
	xorl	%eax, %eax
.L167:
	movq	4104(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L182
	movq	4112(%rsp), %rbx
	addq	$4136, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L181:
	.cfi_def_cfa_offset 4144
	.cfi_offset 6, -24
	.cfi_offset 12, -16
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	%r12, %rdi
	call	fclose@PLT
	movq	4120(%rsp), %rbp
	.cfi_restore 6
	movq	4128(%rsp), %r12
	.cfi_restore 12
.L168:
	movl	$1, %eax
	jmp	.L167
.L182:
	movq	%rbp, 4120(%rsp)
	movq	%r12, 4128(%rsp)
	.cfi_offset 6, -24
	.cfi_offset 12, -16
	call	__stack_chk_fail@PLT
.L180:
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	4120(%rsp), %rbp
	.cfi_restore 6
	movq	4128(%rsp), %r12
	.cfi_restore 12
	jmp	.L168
	.cfi_endproc
.LFE9:
	.size	copy_file, .-copy_file
	.section	.rodata.str1.1
.LC68:
	.string	"main.lyn"
.LC69:
	.string	"LYN_INSTALL_ROOT"
.LC70:
	.string	"HOME"
.LC71:
	.string	"%s/.local"
.LC72:
	.string	"%s/bin"
.LC73:
	.string	"%s/lyn-c"
	.section	.rodata.str1.8
	.align 8
.LC74:
	.string	"%s/runtime/asm/lyn_cli_min_%s.S"
	.section	.rodata.str1.1
.LC75:
	.string	"lyn_cli_min: mkdir %s failed\n"
	.section	.rodata.str1.8
	.align 8
.LC76:
	.string	"lyn_cli_min: assemble install failed\n"
	.section	.rodata.str1.1
.LC77:
	.base64	"4oaSIGJ1aWx0OiAlcwoA"
	.section	.rodata.str1.8
	.align 8
.LC78:
	.string	"%s/share/lyn/examples/show_demo"
	.align 8
.LC79:
	.string	"lyn_cli_min: mkdir share failed\n"
	.section	.rodata.str1.1
.LC80:
	.string	"smoke.lyn"
.LC81:
	.string	"PRODUCT_DIGEST.md"
.LC82:
	.string	"%s/examples/show_demo/%s"
.LC83:
	.string	"lyn_cli_min: copy %s failed\n"
.LC84:
	.string	"\342\206\222 installed: %s\n"
.LC85:
	.base64	"4oaSIHNoYXJlOiAlcwoA"
.LC86:
	.string	"%s/lyn"
	.section	.rodata.str1.8
	.align 8
.LC87:
	.string	"lyn_cli_min: copy lyn-c \342\206\222 lyn failed\n"
	.align 8
.LC88:
	.string	"lyn_cli_min: chmod lyn failed\n"
	.align 8
.LC89:
	.string	"\342\206\222 primary: %s  (C+asm CLI; F-ASM-13)\n"
	.text
	.p2align 4
	.type	make_install, @function
make_install:
.LFB15:
	.cfi_startproc
	subq	$3736, %rsp
	.cfi_def_cfa_offset 3744
	movq	%rbp, 3712(%rsp)
	.cfi_offset 6, -32
	movq	%rdi, %rbp
	leaq	.LC69(%rip), %rdi
	movq	%rbx, 3704(%rsp)
	movq	%r12, 3720(%rsp)
	.cfi_offset 3, -40
	.cfi_offset 12, -24
	movq	%fs:40, %rbx
	movq	%rbx, 3688(%rsp)
	movl	%esi, %ebx
	call	getenv@PLT
	testq	%rax, %rax
	je	.L184
	movq	%rax, %r12
	cmpb	$0, (%rax)
	je	.L184
.L185:
	movq	%r12, %rcx
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	.LC72(%rip), %rdx
	leaq	608(%rsp), %rdi
	call	snprintf@PLT
	leaq	608(%rsp), %rcx
	xorl	%eax, %eax
	leaq	.LC73(%rip), %rdx
	movl	$512, %esi
	leaq	1120(%rsp), %rdi
	call	snprintf@PLT
	xorl	%eax, %eax
	movq	%rbp, %rcx
	movl	$512, %esi
	leaq	1632(%rsp), %rdi
	leaq	.LC7(%rip), %r8
	leaq	.LC74(%rip), %rdx
	call	snprintf@PLT
	leaq	608(%rsp), %rdi
	call	mkdir_p
	testl	%eax, %eax
	jne	.L209
	leaq	.LC3(%rip), %rax
	leaq	1632(%rsp), %rdx
	xorl	%esi, %esi
	movq	.LC14(%rip), %xmm0
	movq	%rax, %xmm1
	leaq	.LC4(%rip), %rax
	leaq	48(%rsp), %rdi
	punpcklqdq	%xmm1, %xmm0
	movq	%rax, %xmm2
	leaq	1120(%rsp), %rax
	movaps	%xmm0, 48(%rsp)
	movq	%rdx, %xmm0
	punpcklqdq	%xmm2, %xmm0
	movaps	%xmm0, 64(%rsp)
	movq	%rax, %xmm0
	movaps	%xmm0, 80(%rsp)
	call	run_child
	testl	%eax, %eax
	jne	.L210
	xorl	%eax, %eax
	leaq	1120(%rsp), %rsi
	leaq	.LC77(%rip), %rdi
	call	printf@PLT
	testl	%ebx, %ebx
	je	.L197
	leaq	2144(%rsp), %rdi
	xorl	%eax, %eax
	movq	%r12, %rcx
	movl	$512, %esi
	leaq	.LC78(%rip), %rdx
	call	snprintf@PLT
	leaq	2144(%rsp), %rdi
	call	mkdir_p
	testl	%eax, %eax
	jne	.L211
	leaq	.LC81(%rip), %rax
	movq	%r13, 3728(%rsp)
	movq	.LC90(%rip), %xmm0
	.cfi_offset 13, -16
	leaq	16(%rsp), %r13
	movq	%rax, %xmm3
	xorl	%eax, %eax
	leaq	.LC68(%rip), %r12
	punpcklqdq	%xmm3, %xmm0
	movq	%rax, 40(%rsp)
	movups	%xmm0, 24(%rsp)
	jmp	.L193
	.p2align 4,,10
	.p2align 3
.L192:
	movq	8(%r13), %r12
	addq	$8, %r13
	testq	%r12, %r12
	je	.L212
.L193:
	movq	%r12, %r8
	movq	%rbp, %rcx
	leaq	.LC82(%rip), %rdx
	xorl	%eax, %eax
	movl	$512, %esi
	leaq	2656(%rsp), %rdi
	call	snprintf@PLT
	movl	$512, %esi
	xorl	%eax, %eax
	movq	%r12, %r8
	leaq	3168(%rsp), %rdi
	leaq	2144(%rsp), %rcx
	leaq	.LC27(%rip), %rdx
	call	snprintf@PLT
	movl	$4, %esi
	leaq	2656(%rsp), %rdi
	call	access@PLT
	testl	%eax, %eax
	jne	.L192
	leaq	3168(%rsp), %rsi
	leaq	2656(%rsp), %rdi
	call	copy_file
	testl	%eax, %eax
	je	.L192
	movq	stderr(%rip), %rdi
	movl	%eax, 12(%rsp)
	xorl	%eax, %eax
	movq	%r12, %rdx
	leaq	.LC83(%rip), %rsi
	call	fprintf@PLT
	movl	12(%rsp), %r8d
	movq	3728(%rsp), %r13
	.cfi_restore 13
	jmp	.L183
.L184:
	leaq	.LC70(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L199
	cmpb	$0, (%rax)
	leaq	.LC1(%rip), %rdx
	cmovne	%rax, %rdx
	movq	%rdx, %rcx
.L186:
	leaq	.LC71(%rip), %rdx
	movl	$512, %esi
	leaq	96(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	96(%rsp), %r12
	jmp	.L185
.L210:
	movq	stderr(%rip), %rcx
	movl	$37, %edx
	movl	$1, %esi
	leaq	.LC76(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %r8d
.L183:
	movq	3688(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L213
	movq	3704(%rsp), %rbx
	movq	3712(%rsp), %rbp
	movl	%r8d, %eax
	movq	3720(%rsp), %r12
	addq	$3736, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L209:
	.cfi_restore_state
	movq	stderr(%rip), %rdi
	movl	%eax, 12(%rsp)
	xorl	%eax, %eax
	leaq	608(%rsp), %rdx
	leaq	.LC75(%rip), %rsi
	call	fprintf@PLT
	movl	12(%rsp), %r8d
	jmp	.L183
.L214:
	.cfi_offset 13, -16
	movq	stderr(%rip), %rcx
	movl	$39, %edx
	movl	$1, %esi
	leaq	.LC87(%rip), %rdi
	call	fwrite@PLT
	movq	3728(%rsp), %r13
	.cfi_restore 13
.L197:
	movl	%ebx, %r8d
	jmp	.L183
.L199:
	leaq	.LC1(%rip), %rcx
	jmp	.L186
.L212:
	.cfi_offset 13, -16
	leaq	1120(%rsp), %rsi
	leaq	.LC84(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	2144(%rsp), %rsi
	leaq	.LC85(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	$512, %esi
	xorl	%eax, %eax
	leaq	3168(%rsp), %rdi
	leaq	608(%rsp), %rcx
	leaq	.LC86(%rip), %rdx
	call	snprintf@PLT
	leaq	3168(%rsp), %rsi
	leaq	1120(%rsp), %rdi
	call	copy_file
	testl	%eax, %eax
	jne	.L214
	movl	$493, %esi
	leaq	3168(%rsp), %rdi
	call	chmod@PLT
	testl	%eax, %eax
	jne	.L215
	movl	%eax, 12(%rsp)
	leaq	.LC89(%rip), %rdi
	xorl	%eax, %eax
	leaq	3168(%rsp), %rsi
	call	printf@PLT
	movl	12(%rsp), %r8d
	movq	3728(%rsp), %r13
	.cfi_restore 13
	jmp	.L183
.L211:
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	movl	$1, %esi
	leaq	.LC79(%rip), %rdi
	movl	%eax, 12(%rsp)
	call	fwrite@PLT
	movl	12(%rsp), %r8d
	jmp	.L183
.L215:
	.cfi_offset 13, -16
	movq	stderr(%rip), %rcx
	movl	$30, %edx
	movl	$1, %esi
	leaq	.LC88(%rip), %rdi
	call	fwrite@PLT
	movq	3728(%rsp), %r13
	.cfi_restore 13
	jmp	.L197
.L213:
	movq	%r13, 3728(%rsp)
	.cfi_offset 13, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE15:
	.size	make_install, .-make_install
	.section	.rodata.str1.8
	.align 8
.LC91:
	.string	"%s/examples/show_demo/PRODUCT_DIGEST.md"
	.section	.rodata.str1.1
.LC92:
	.string	"LYN"
	.section	.rodata.str1.8
	.align 8
.LC93:
	.string	"show_demo \302\267 C frontend (F-ASM-21) \302\267 no Rust TUI"
	.align 8
.LC94:
	.base64	"4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSA4pSAAA=="
	.align 8
.LC95:
	.string	"dense author     0.66\303\227   vs verbose"
	.align 8
.LC96:
	.string	"wire / prose     0.28\303\227   3-turn harness"
	.align 8
.LC97:
	.string	"E540 / E301 / TAINTED     pass"
	.align 8
.LC98:
	.base64	"Qythc20gc3Vic2V0ICAgICBoZWxsb8K3d3JhcMK3Y29udHJvbMK3Zm9ywrdtYXRjaMK3ZW51bQA="
	.align 8
.LC99:
	.string	"hand .S kernels  add/sub/mul/ovf/cmp"
	.align 8
.LC100:
	.string	"lyn-c test       C-capable corpus without Rust"
	.align 8
.LC101:
	.string	"tip: LYN_ROOT=%s lyn-c corpus/control.lyn\n"
	.align 8
.LC102:
	.string	"     lyn make c-install   # pure C CLI"
	.section	.rodata.str1.1
.LC103:
	.string	"digest: %s\n"
	.text
	.p2align 4
	.type	demo_c.isra.0, @function
demo_c.isra.0:
.LFB22:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %rcx
	leaq	.LC91(%rip), %rdx
	movl	$512, %esi
	movq	%rdi, %rbx
	subq	$528, %rsp
	.cfi_def_cfa_offset 544
	movq	%fs:40, %rax
	movq	%rax, 520(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %rdi
	call	snprintf@PLT
	leaq	.LC92(%rip), %rdi
	call	puts@PLT
	leaq	.LC93(%rip), %rdi
	call	puts@PLT
	leaq	.LC94(%rip), %rdi
	call	puts@PLT
	leaq	.LC95(%rip), %rdi
	call	puts@PLT
	leaq	.LC96(%rip), %rdi
	call	puts@PLT
	leaq	.LC97(%rip), %rdi
	call	puts@PLT
	leaq	.LC98(%rip), %rdi
	call	puts@PLT
	leaq	.LC99(%rip), %rdi
	call	puts@PLT
	leaq	.LC100(%rip), %rdi
	call	puts@PLT
	leaq	.LC94(%rip), %rdi
	call	puts@PLT
	movq	%rbx, %rsi
	leaq	.LC101(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	.LC102(%rip), %rdi
	call	puts@PLT
	movl	$4, %esi
	movq	%rsp, %rdi
	call	access@PLT
	testl	%eax, %eax
	je	.L220
.L216:
	movq	520(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L221
	addq	$528, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 16
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
.L220:
	.cfi_restore_state
	movq	%rsp, %rsi
	leaq	.LC103(%rip), %rdi
	call	printf@PLT
	jmp	.L216
.L221:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE22:
	.size	demo_c.isra.0, .-demo_c.isra.0
	.section	.rodata.str1.1
.LC104:
	.string	"."
.LC105:
	.string	"LYN_ROOT"
	.section	.rodata.str1.8
	.align 8
.LC106:
	.string	"runtime/asm/lyn_parse_hello_x86_64.S"
	.align 8
.LC107:
	.string	"runtime/asm/lyn_parse_hello_aarch64.S"
	.section	.rodata.str1.1
.LC108:
	.string	"--version"
.LC109:
	.string	"-V"
.LC110:
	.string	"version"
.LC111:
	.string	"1.0.0"
.LC112:
	.string	"lyn %s\n"
.LC113:
	.string	"demo"
.LC114:
	.string	"show"
.LC115:
	.string	"show-demo"
.LC116:
	.string	"hello-c"
.LC117:
	.string	"--hello-c"
.LC118:
	.string	"arith-c"
.LC119:
	.string	"--arith-c"
.LC120:
	.string	"test"
.LC121:
	.string	"--test"
.LC122:
	.string	"kernel-profile"
.LC123:
	.string	"--kernel-profile"
.LC124:
	.string	"--diagnose"
.LC125:
	.string	"diagnose"
.LC126:
	.string	"make"
.LC127:
	.string	"install"
.LC128:
	.string	".lyn"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB21:
	.cfi_startproc
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -24
	movl	%edi, %r12d
	leaq	.LC105(%rip), %rdi
	movq	%r13, 32(%rsp)
	.cfi_offset 13, -16
	movq	%rsi, %r13
	movq	%rbx, 8(%rsp)
	.cfi_offset 3, -40
	call	getenv@PLT
	testq	%rax, %rax
	je	.L223
	movq	%rax, %rbx
	cmpb	$0, (%rax)
	je	.L223
.L224:
	cmpl	$1, %r12d
	jle	.L227
	movq	%rbp, 16(%rsp)
	.cfi_offset 6, -32
	movq	8(%r13), %rbp
	leaq	.LC108(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L228
	leaq	.LC109(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L228
	leaq	.LC110(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L228
	leaq	.LC113(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L231
	leaq	.LC114(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L231
	leaq	.LC115(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L231
	leaq	.LC116(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L234
	leaq	.LC117(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L234
	leaq	.LC118(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L236
	leaq	.LC119(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L236
	leaq	.LC120(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L238
	leaq	.LC121(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L238
	leaq	.LC122(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L241
	leaq	.LC123(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L241
	cmpl	$2, %r12d
	je	.L243
	leaq	.LC124(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC125(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC126(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L247
	movq	16(%r13), %rdi
	leaq	.LC127(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L250
.L286:
	movq	16(%rsp), %rbp
	.cfi_restore 6
.L227:
	call	usage
	movl	$2, %eax
	jmp	.L222
.L223:
	movl	$4, %esi
	leaq	.LC106(%rip), %rdi
	call	access@PLT
	testl	%eax, %eax
	jne	.L225
.L226:
	leaq	.LC104(%rip), %rbx
	jmp	.L224
.L228:
	.cfi_offset 6, -32
	leaq	.LC111(%rip), %rsi
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L233:
	movq	16(%rsp), %rbp
	.cfi_restore 6
	xorl	%eax, %eax
.L222:
	movq	8(%rsp), %rbx
	movq	24(%rsp), %r12
	movq	32(%rsp), %r13
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L225:
	.cfi_restore_state
	movl	$4, %esi
	leaq	.LC107(%rip), %rdi
	call	access@PLT
	jmp	.L226
.L231:
	.cfi_offset 6, -32
	movq	%rbx, %rdi
	call	demo_c.isra.0
	jmp	.L233
.L234:
	xorl	%esi, %esi
.L287:
	movq	16(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	24(%rsp), %r12
	movq	%rbx, %rdi
	movq	32(%rsp), %r13
	movq	8(%rsp), %rbx
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	hello_c
.L236:
	.cfi_restore_state
	movq	16(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	24(%rsp), %r12
	movq	%rbx, %rdi
	movq	32(%rsp), %r13
	movq	8(%rsp), %rbx
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	arith_c
.L238:
	.cfi_restore_state
	cmpl	$2, %r12d
	je	.L249
	movq	16(%r13), %rsi
.L240:
	movq	16(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	24(%rsp), %r12
	movq	%rbx, %rdi
	movq	32(%rsp), %r13
	movq	8(%rsp), %rbx
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	test_c
.L243:
	.cfi_restore_state
	leaq	.LC126(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L247
.L246:
	movq	16(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	24(%rsp), %r12
	movq	%rbx, %rdi
	movl	%eax, %esi
	movq	8(%rsp), %rbx
	movq	32(%rsp), %r13
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	make_install
.L247:
	.cfi_restore_state
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpq	$4, %rax
	jbe	.L286
	leaq	-4(%rbp,%rax), %rdi
	leaq	.LC128(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L286
	movq	%rbp, %rsi
	jmp	.L287
.L250:
	movl	$1, %eax
	jmp	.L246
.L241:
	movq	16(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	24(%rsp), %r12
	movq	%rbx, %rdi
	movq	32(%rsp), %r13
	movq	8(%rsp), %rbx
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	kernel_profile_c
.L249:
	.cfi_restore_state
	xorl	%esi, %esi
	jmp	.L240
.L244:
	movq	16(%r13), %rsi
	movq	16(%rsp), %rbp
	.cfi_restore 6
	movq	%rbx, %rdi
	movq	24(%rsp), %r12
	movq	8(%rsp), %rbx
	movq	32(%rsp), %r13
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	diagnose_c
	.cfi_endproc
.LFE21:
	.size	main, .-main
	.local	code.0
	.comm	code.0,8192,32
	.section	.rodata.str1.1
.LC129:
	.string	"corpus/wrapping_ok.lyn"
.LC130:
	.string	"corpus/control.lyn"
.LC131:
	.string	"corpus/for_range.lyn"
.LC132:
	.string	"corpus/match_int.lyn"
.LC133:
	.string	"corpus/enum_cmp_dense.lyn"
.LC134:
	.string	"examples/arith_mul.lyn"
.LC135:
	.string	"examples/print_int.lyn"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	defaults.1, @object
	.size	defaults.1, 72
defaults.1:
	.quad	.LC25
	.quad	.LC129
	.quad	.LC130
	.quad	.LC131
	.quad	.LC132
	.quad	.LC133
	.quad	.LC134
	.quad	.LC135
	.quad	0
	.align 8
.LC13:
	.quad	.LC4
	.align 8
.LC14:
	.quad	.LC2
	.align 8
.LC90:
	.quad	.LC80
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
