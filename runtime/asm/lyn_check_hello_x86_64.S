	.file	"lyn_check_hello.c"
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"%s"
	.text
	.p2align 4
	.type	starts, @function
starts:
.LFB9:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movq	%rdx, %r15
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	movq	%rcx, %r14
	pushq	%rbp
	.cfi_def_cfa_offset 32
	.cfi_offset 6, -32
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset 3, -40
	movq	%rdi, %rbx
	movq	%rsi, %rdi
	subq	$24, %rsp
	.cfi_def_cfa_offset 64
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	movq	8(%rsp), %rsi
	movq	%rbx, %rdi
	movq	%rax, %rdx
	movq	%rax, %rbp
	call	strncmp@PLT
	testl	%eax, %eax
	movl	$0, %eax
	jne	.L1
	leaq	(%rbx,%rbp), %rcx
	leaq	.LC0(%rip), %rdx
	movq	%r14, %rsi
	movq	%r15, %rdi
	call	snprintf@PLT
	movl	$1, %eax
.L1:
	addq	$24, %rsp
	.cfi_def_cfa_offset 40
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%rbp
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE9:
	.size	starts, .-starts
	.section	.rodata.str1.1
.LC1:
	.string	"check_fail %s\n"
	.text
	.p2align 4
	.type	fail, @function
fail:
.LFB8:
	.cfi_startproc
	movq	%rdi, %rsi
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	leaq	.LC1(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	$1, %edi
	call	exit@PLT
	.cfi_endproc
.LFE8:
	.size	fail, .-fail
	.section	.rodata.str1.1
.LC2:
	.string	"r"
.LC3:
	.string	"open_ast"
.LC4:
	.string	"module "
.LC5:
	.string	"ret "
.LC6:
	.string	"effect "
.LC7:
	.string	"kind "
.LC8:
	.string	"let "
.LC9:
	.string	"str "
.LC10:
	.string	"call "
.LC11:
	.string	"print"
.LC12:
	.string	"print_str"
.LC13:
	.string	"arg "
.LC14:
	.string	"op "
.LC15:
	.string	"push "
.LC16:
	.string	"params 0"
.LC17:
	.string	"end"
.LC18:
	.string	"load "
.LC19:
	.string	"store "
.LC20:
	.string	"label "
.LC21:
	.string	"jz "
.LC22:
	.string	"jmp "
.LC23:
	.string	"cmp_"
.LC24:
	.string	"lit "
.LC25:
	.string	"unknown_ast_line"
.LC26:
	.string	"incomplete_ast"
.LC27:
	.string	"Unit"
.LC28:
	.string	"ret_not_Unit"
.LC29:
	.string	"io"
.LC30:
	.string	"effect_not_io"
.LC31:
	.string	"stack"
.LC32:
	.string	"stack_incomplete"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC33:
	.string	"check_ok module=%s fn=%s effect=%s kind=stack\n"
	.section	.rodata.str1.1
.LC34:
	.string	"call_not_print"
.LC35:
	.string	"print_arg_unbound"
.LC36:
	.string	"empty_str"
	.section	.rodata.str1.8
	.align 8
.LC37:
	.string	"check_ok module=%s fn=%s effect=%s\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB12:
	.cfi_startproc
	pushq	%r13
	.cfi_def_cfa_offset 16
	.cfi_offset 13, -16
	pushq	%r12
	.cfi_def_cfa_offset 24
	.cfi_offset 12, -24
	pushq	%rbp
	.cfi_def_cfa_offset 32
	.cfi_offset 6, -32
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset 3, -40
	subq	$1416, %rsp
	.cfi_def_cfa_offset 1456
	movq	%fs:40, %rax
	movq	%rax, 1400(%rsp)
	xorl	%eax, %eax
	cmpl	$1, %edi
	jle	.L9
	movq	8(%rsi), %rdi
	leaq	.LC2(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %rbp
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L102
.L10:
	movl	$1136, %edx
	xorl	%esi, %esi
	movq	%rsp, %rdi
	call	memset@PLT
	leaq	1136(%rsp), %rbx
	leaq	1135(%rsp), %r12
	.p2align 4
	.p2align 3
.L11:
	movq	%rbp, %rdx
	movl	$256, %esi
	movq	%rbx, %rdi
	call	fgets@PLT
	testq	%rax, %rax
	je	.L103
	movq	%rbx, %rdi
	call	strlen@PLT
	testq	%rax, %rax
	je	.L12
	movl	$1, %ecx
	addq	%r12, %rax
	subq	%rbx, %rcx
	jmp	.L13
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L16:
	movb	$0, (%rax)
	movq	%rcx, %rsi
	subq	$1, %rax
	addq	%rax, %rsi
	je	.L12
.L13:
	movzbl	(%rax), %edx
	cmpb	$10, %dl
	je	.L16
	cmpb	$13, %dl
	je	.L16
.L12:
	movl	$7, %edx
	leaq	.LC4(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L104
	cmpb	$102, (%rbx)
	je	.L105
.L18:
	movl	$4, %edx
	leaq	.LC5(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L106
	leaq	384(%rsp), %rdx
	movl	$128, %ecx
	leaq	.LC6(%rip), %rsi
	movq	%rbx, %rdi
	call	starts
	testl	%eax, %eax
	je	.L22
	movl	$1, 1100(%rsp)
	jmp	.L11
	.p2align 4,,10
	.p2align 3
.L104:
	leaq	1143(%rsp), %rcx
	leaq	.LC0(%rip), %rdx
	movq	%rsp, %rdi
	xorl	%eax, %eax
	movl	$128, %esi
	call	snprintf@PLT
	movl	$1, 1088(%rsp)
	jmp	.L11
	.p2align 4,,10
	.p2align 3
.L105:
	cmpb	$110, 1(%rbx)
	jne	.L18
	cmpb	$32, 2(%rbx)
	jne	.L18
	leaq	1139(%rsp), %rcx
	leaq	128(%rsp), %rdi
	movl	$128, %esi
	xorl	%eax, %eax
	leaq	.LC0(%rip), %rdx
	call	snprintf@PLT
	movl	$1, 1092(%rsp)
	jmp	.L11
.L106:
	leaq	1140(%rsp), %rcx
	leaq	256(%rsp), %rdi
	movl	$128, %esi
	leaq	.LC0(%rip), %rdx
	call	snprintf@PLT
	movl	$1, 1096(%rsp)
	jmp	.L11
.L103:
	testq	%r13, %r13
	je	.L32
	movq	%r13, %rdi
	call	fclose@PLT
.L32:
	movl	1088(%rsp), %r11d
	testl	%r11d, %r11d
	je	.L33
	movl	1092(%rsp), %r10d
	testl	%r10d, %r10d
	je	.L33
	movl	1096(%rsp), %r9d
	testl	%r9d, %r9d
	je	.L33
	movl	1100(%rsp), %r8d
	testl	%r8d, %r8d
	je	.L33
	cmpl	$1953066581, 256(%rsp)
	je	.L107
.L35:
	leaq	.LC28(%rip), %rdi
	call	fail
.L9:
	movq	stdin(%rip), %rbp
	xorl	%r13d, %r13d
	jmp	.L10
.L107:
	cmpb	$0, 260(%rsp)
	jne	.L35
	cmpw	$28521, 384(%rsp)
	je	.L108
.L38:
	leaq	.LC30(%rip), %rdi
	call	fail
.L108:
	cmpb	$0, 386(%rsp)
	jne	.L38
	movl	1120(%rsp), %edi
	testl	%edi, %edi
	je	.L41
	leaq	512(%rsp), %rdi
	leaq	.LC31(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L41
	cmpl	$0, 1128(%rsp)
	jle	.L109
	leaq	384(%rsp), %rcx
	movq	%rsp, %rsi
	leaq	.LC33(%rip), %rdi
	xorl	%eax, %eax
	leaq	128(%rsp), %rdx
	call	printf@PLT
.L43:
	movq	1400(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L110
	addq	$1416, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 40
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%rbp
	.cfi_def_cfa_offset 24
	popq	%r12
	.cfi_def_cfa_offset 16
	popq	%r13
	.cfi_def_cfa_offset 8
	ret
.L41:
	.cfi_restore_state
	movl	1104(%rsp), %esi
	testl	%esi, %esi
	je	.L33
	movl	1108(%rsp), %ecx
	testl	%ecx, %ecx
	je	.L33
	movl	1112(%rsp), %edx
	testl	%edx, %edx
	je	.L33
	movl	1116(%rsp), %eax
	testl	%eax, %eax
	je	.L33
	cmpl	$1852404336, 832(%rsp)
	je	.L111
.L44:
	leaq	.LC34(%rip), %rdi
	call	fail
.L111:
	cmpw	$116, 836(%rsp)
	jne	.L44
	leaq	576(%rsp), %rsi
	leaq	960(%rsp), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L112
	cmpb	$0, 704(%rsp)
	je	.L113
	leaq	384(%rsp), %rcx
	movq	%rsp, %rsi
	leaq	.LC37(%rip), %rdi
	xorl	%eax, %eax
	leaq	128(%rsp), %rdx
	call	printf@PLT
	jmp	.L43
.L22:
	leaq	512(%rsp), %rdx
	movl	$64, %ecx
	leaq	.LC7(%rip), %rsi
	movq	%rbx, %rdi
	call	starts
	testl	%eax, %eax
	je	.L23
	movl	$1, 1120(%rsp)
	jmp	.L11
.L23:
	leaq	576(%rsp), %rdx
	movl	$128, %ecx
	leaq	.LC8(%rip), %rsi
	movq	%rbx, %rdi
	call	starts
	testl	%eax, %eax
	je	.L24
	movl	$1, 1104(%rsp)
	jmp	.L11
.L24:
	leaq	704(%rsp), %rdx
	movl	$128, %ecx
	leaq	.LC9(%rip), %rsi
	movq	%rbx, %rdi
	call	starts
	testl	%eax, %eax
	je	.L25
	movl	$1, 1108(%rsp)
	jmp	.L11
.L109:
	leaq	.LC32(%rip), %rdi
	call	fail
.L33:
	leaq	.LC26(%rip), %rdi
	call	fail
.L25:
	movl	$128, %ecx
	leaq	832(%rsp), %rdx
	leaq	.LC10(%rip), %rsi
	movq	%rbx, %rdi
	call	starts
	testl	%eax, %eax
	je	.L26
	leaq	.LC11(%rip), %rsi
	leaq	832(%rsp), %rdi
	movl	$1, 1112(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L27
	leaq	.LC12(%rip), %rsi
	leaq	832(%rsp), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L11
.L27:
	addl	$1, 1128(%rsp)
	jmp	.L11
.L26:
	leaq	960(%rsp), %rdx
	movl	$128, %ecx
	leaq	.LC13(%rip), %rsi
	movq	%rbx, %rdi
	call	starts
	testl	%eax, %eax
	je	.L28
	movl	$1, 1116(%rsp)
	jmp	.L11
.L102:
	leaq	.LC3(%rip), %rdi
	call	fail
.L113:
	leaq	.LC36(%rip), %rdi
	call	fail
.L110:
	call	__stack_chk_fail@PLT
.L112:
	leaq	.LC35(%rip), %rdi
	call	fail
.L28:
	movl	$3, %edx
	leaq	.LC14(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L29
	addl	$1, 1132(%rsp)
	jmp	.L11
.L29:
	movl	$5, %edx
	leaq	.LC15(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L30
	addl	$1, 1124(%rsp)
	jmp	.L11
.L30:
	leaq	.LC16(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L11
	leaq	.LC17(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L11
	cmpb	$0, 1136(%rsp)
	je	.L11
	movl	$5, %edx
	leaq	.LC18(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L11
	movl	$6, %edx
	leaq	.LC19(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L11
	movl	$6, %edx
	leaq	.LC20(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L11
	movl	$3, %edx
	leaq	.LC21(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L11
	movl	$4, %edx
	leaq	.LC22(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L11
	movl	$4, %edx
	leaq	.LC23(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L11
	movl	$4, %edx
	leaq	.LC9(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L11
	movl	$5, %edx
	leaq	.LC10(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L11
	movl	$4, %edx
	leaq	.LC24(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L11
	leaq	.LC25(%rip), %rdi
	call	fail
	.cfi_endproc
.LFE12:
	.size	main, .-main
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
