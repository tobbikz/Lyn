	.file	"lyn_parse_hello.c"
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"module %s\n"
.LC1:
	.string	"fn %s\n"
.LC2:
	.string	"params 0"
.LC3:
	.string	"ret %s\n"
.LC4:
	.string	"effect %s\n"
.LC5:
	.string	"let %s\n"
.LC6:
	.string	"str %s\n"
.LC7:
	.string	"call %s\n"
.LC8:
	.string	"arg %s\n"
.LC9:
	.string	"end"
	.text
	.p2align 4
	.type	emit_hello, @function
emit_hello:
.LFB17:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	xorl	%eax, %eax
	movq	%rsi, %r15
	movq	%rdi, %rsi
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	leaq	.LC0(%rip), %rdi
	movq	%rdx, %r14
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	movq	%rcx, %r13
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	movq	%r9, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$24, %rsp
	.cfi_def_cfa_offset 80
	movq	80(%rsp), %rbp
	movq	88(%rsp), %rbx
	movq	%r8, 8(%rsp)
	call	printf@PLT
	movq	%r15, %rsi
	leaq	.LC1(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	.LC2(%rip), %rdi
	call	puts@PLT
	movq	%r14, %rsi
	leaq	.LC3(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	%r13, %rsi
	leaq	.LC4(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	8(%rsp), %rsi
	leaq	.LC5(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	%r12, %rsi
	leaq	.LC6(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	%rbp, %rsi
	leaq	.LC7(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	%rbx, %rsi
	leaq	.LC8(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	addq	$24, %rsp
	.cfi_def_cfa_offset 56
	leaq	.LC9(%rip), %rdi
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
	jmp	puts@PLT
	.cfi_endproc
.LFE17:
	.size	emit_hello, .-emit_hello
	.section	.rodata.str1.1
.LC10:
	.string	"lyn_parse_hello: %s\n"
	.text
	.p2align 4
	.type	die, @function
die:
.LFB10:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movq	%rdi, %rdx
	movq	stderr(%rip), %rdi
	xorl	%eax, %eax
	leaq	.LC10(%rip), %rsi
	call	fprintf@PLT
	movl	$2, %edi
	call	exit@PLT
	.cfi_endproc
.LFE10:
	.size	die, .-die
	.section	.rodata.str1.1
.LC11:
	.string	"module"
.LC12:
	.string	"let"
.LC13:
	.string	"%lld"
.LC14:
	.string	"unterminated string"
.LC15:
	.string	"bad char"
	.text
	.p2align 4
	.type	next, @function
next:
.LFB14:
	.cfi_startproc
	subq	$72, %rsp
	.cfi_def_cfa_offset 80
	movq	%rbx, 24(%rsp)
	movq	%r13, 48(%rsp)
	movq	%r12, 40(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 13, -32
	.cfi_offset 12, -40
	movq	8(%rdi), %r12
	movq	%rbp, 32(%rsp)
	.cfi_offset 6, -48
	movq	%rdi, %rbp
.L103:
	movq	16(%rbp), %rbx
.L14:
	cmpq	%r12, %rbx
	jnb	.L7
	call	__ctype_b_loc@PLT
	movq	0(%rbp), %rdx
	movq	(%rax), %rcx
	jmp	.L8
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L9:
	addq	$1, %rbx
	movq	%rbx, 16(%rbp)
	cmpq	%rbx, %r12
	je	.L7
.L8:
	movzbl	(%rdx,%rbx), %eax
	testb	$32, 1(%rcx,%rax,2)
	jne	.L9
.L7:
	leaq	1(%rbx), %r13
	cmpq	%r12, %r13
	jnb	.L10
	movq	0(%rbp), %rax
	cmpb	$47, (%rax,%rbx)
	jne	.L10
	cmpb	$47, 1(%rax,%rbx)
	je	.L106
.L10:
	cmpq	%r12, %rbx
	jnb	.L107
	movq	%r14, 56(%rsp)
	.cfi_offset 14, -24
	movq	0(%rbp), %r14
	movq	%r15, 64(%rsp)
	.cfi_offset 15, -16
	leaq	(%r14,%rbx), %rsi
	movzbl	(%rsi), %r15d
	movq	%rsi, 8(%rsp)
	call	__ctype_b_loc@PLT
	movq	8(%rsp), %rsi
	movq	(%rax), %rcx
	movzbl	%r15b, %eax
	movzwl	(%rcx,%rax,2), %eax
	testb	$4, %ah
	jne	.L17
	cmpb	$95, %r15b
	je	.L17
	testb	$8, %ah
	jne	.L108
	cmpb	$34, %r15b
	je	.L109
	cmpb	$45, %r15b
	je	.L110
	cmpb	$58, %r15b
	je	.L111
	cmpb	$61, %r15b
	je	.L112
	subl	$33, %r15d
	movq	%r13, 16(%rbp)
	movb	$0, 28(%rbp)
	cmpb	$93, %r15b
	ja	.L58
	leaq	.L60(%rip), %rdx
	movzbl	%r15b, %r15d
	movslq	(%rdx,%r15,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L60:
	.long	.L77-.L60
	.long	.L58-.L60
	.long	.L76-.L60
	.long	.L58-.L60
	.long	.L75-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L74-.L60
	.long	.L73-.L60
	.long	.L72-.L60
	.long	.L71-.L60
	.long	.L70-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L69-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L68-.L60
	.long	.L58-.L60
	.long	.L67-.L60
	.long	.L66-.L60
	.long	.L65-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L64-.L60
	.long	.L58-.L60
	.long	.L63-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L58-.L60
	.long	.L62-.L60
	.long	.L58-.L60
	.long	.L61-.L60
	.long	.L59-.L60
	.text
	.p2align 4,,10
	.p2align 3
.L17:
	cmpq	%r12, %r13
	jnb	.L82
	.p2align 4
	.p2align 3
.L23:
	movzbl	(%r14,%r13), %edx
	testb	$8, (%rcx,%rdx,2)
	jne	.L22
	cmpb	$95, %dl
	je	.L22
.L104:
	movq	%r13, %rax
	movl	$127, %edx
	subq	%rbx, %rax
	cmpq	%rdx, %rax
	cmova	%rdx, %rax
.L21:
	leaq	28(%rbp), %rbx
	movl	%eax, %edx
	cmpl	$64, %eax
	jnb	.L24
	testb	$32, %al
	jne	.L113
	testb	$16, %al
	jne	.L114
	testb	$8, %al
	jne	.L115
	testb	$4, %al
	jne	.L116
	testl	%eax, %eax
	jne	.L117
.L25:
	movb	$0, 28(%rbp,%rax)
	leaq	.LC11(%rip), %rsi
	movq	%rbx, %rdi
	movq	%r13, 16(%rbp)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L33
	movzbl	28(%rbp), %eax
	cmpl	$109, %eax
	jne	.L35
	cmpb	$0, 1(%rbx)
	jne	.L35
.L33:
	movl	$1, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
	.p2align 4,,10
	.p2align 3
.L22:
	.cfi_restore_state
	addq	$1, %r13
	cmpq	%r12, %r13
	jb	.L23
	jmp	.L104
	.p2align 4,,10
	.p2align 3
.L107:
	.cfi_restore 14
	.cfi_restore 15
	movl	$0, 24(%rbp)
	movb	$0, 28(%rbp)
	movq	$0, 160(%rbp)
.L6:
	movq	24(%rsp), %rbx
	movq	32(%rsp), %rbp
	movq	40(%rsp), %r12
	movq	48(%rsp), %r13
	addq	$72, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L106:
	.cfi_restore_state
	movq	16(%rbp), %rbx
	cmpq	%r12, %rbx
	jb	.L11
	jmp	.L7
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L13:
	addq	$1, %rbx
	movq	%rbx, 16(%rbp)
	cmpq	%r12, %rbx
	je	.L14
.L11:
	cmpb	$10, (%rax,%rbx)
	jne	.L13
	jmp	.L103
.L24:
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	%eax, %edx
	leaq	(%rbx,%rdx), %rcx
	addq	%rsi, %rdx
	movdqu	-64(%rdx), %xmm0
	movups	%xmm0, -64(%rcx)
	movdqu	-48(%rdx), %xmm0
	movups	%xmm0, -48(%rcx)
	movdqu	-32(%rdx), %xmm0
	movups	%xmm0, -32(%rcx)
	movdqu	-16(%rdx), %xmm0
	leal	-1(%rax), %edx
	movups	%xmm0, -16(%rcx)
	cmpl	$64, %edx
	jb	.L25
	andl	$-64, %edx
	xorl	%edi, %edi
.L31:
	movl	%edi, %ecx
	addl	$64, %edi
	movdqu	(%rsi,%rcx), %xmm3
	movdqu	16(%rsi,%rcx), %xmm2
	movdqu	32(%rsi,%rcx), %xmm1
	movdqu	48(%rsi,%rcx), %xmm0
	movups	%xmm3, (%rbx,%rcx)
	movups	%xmm2, 16(%rbx,%rcx)
	movups	%xmm1, 32(%rbx,%rcx)
	movups	%xmm0, 48(%rbx,%rcx)
	cmpl	%edx, %edi
	jb	.L31
	jmp	.L25
.L109:
	movq	%r13, 16(%rbp)
	xorl	%esi, %esi
	cmpq	%r12, %r13
	jnb	.L44
	.p2align 4
	.p2align 3
.L43:
	movzbl	(%r14,%r13), %eax
	cmpb	$34, %al
	je	.L118
	leaq	1(%r13), %rdx
	leaq	1(%rsi), %rcx
	cmpb	$92, %al
	je	.L119
	movq	%rdx, %r13
	cmpq	$127, %rcx
	ja	.L48
	movb	%al, 28(%rbp,%rsi)
	movq	%rcx, %rsi
.L48:
	movq	%r13, 16(%rbp)
	cmpq	%r12, %r13
	jb	.L43
	jmp	.L44
	.p2align 4,,10
	.p2align 3
.L119:
	cmpq	%r12, %rdx
	jb	.L120
	cmpq	$127, %rcx
	ja	.L105
	movb	$92, 28(%rbp,%rsi)
.L105:
	movq	%rdx, 16(%rbp)
.L44:
	leaq	.LC14(%rip), %rdi
	call	die
	.p2align 4,,10
	.p2align 3
.L108:
	movq	16(%rbp), %rdx
	xorl	%esi, %esi
	cmpq	%r12, %rdx
	jb	.L19
	jmp	.L20
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L41:
	subl	$48, %eax
	leaq	(%rsi,%rsi,4), %rsi
	addq	$1, %rdx
	cltq
	movq	%rdx, 16(%rbp)
	leaq	(%rax,%rsi,2), %rsi
	cmpq	%r12, %rdx
	je	.L20
.L19:
	movsbl	(%r14,%rdx), %eax
	movzbl	%al, %edi
	testb	$8, 1(%rcx,%rdi,2)
	jne	.L41
.L20:
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	leaq	28(%rbp), %rdi
	xorl	%eax, %eax
	movq	%rsi, 160(%rbp)
	movq	24(%rsp), %rbx
	movq	%rsi, %rcx
	leaq	.LC13(%rip), %rdx
	movq	40(%rsp), %r12
	movq	48(%rsp), %r13
	movl	$128, %esi
	movl	$6, 24(%rbp)
	movq	32(%rsp), %rbp
	addq	$72, %rsp
	.cfi_def_cfa_offset 8
	jmp	snprintf@PLT
.L120:
	.cfi_restore_state
	movq	%rdx, 16(%rbp)
	cmpq	$127, %rcx
	ja	.L47
	movzbl	(%r14,%rdx), %eax
	movb	%al, 28(%rbp,%rsi)
	movq	%rcx, %rsi
.L47:
	addq	$2, %r13
	jmp	.L48
.L110:
	cmpq	%r12, %r13
	jnb	.L53
	cmpb	$62, (%r14,%r13)
	je	.L121
.L53:
	movb	$0, 28(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	%r13, 16(%rbp)
	movq	64(%rsp), %r15
	.cfi_restore 15
	movl	$23, 24(%rbp)
	jmp	.L6
.L35:
	.cfi_restore_state
	cmpb	$102, 28(%rbp)
	je	.L122
.L85:
	cmpl	$102, %eax
	jne	.L39
	cmpb	$0, 1(%rbx)
	je	.L37
.L39:
	leaq	.LC12(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	cmpl	$1, %eax
	movl	$3, %eax
	sbbl	$-1, %eax
	movl	%eax, 24(%rbp)
	jmp	.L6
.L111:
	.cfi_restore_state
	cmpq	%r12, %r13
	jnb	.L55
	cmpb	$61, (%r14,%r13)
	je	.L123
.L55:
	movb	$0, 28(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	%r13, 16(%rbp)
	movq	64(%rsp), %r15
	.cfi_restore 15
	movl	$18, 24(%rbp)
	jmp	.L6
.L117:
	.cfi_restore_state
	movzbl	(%rsi), %edx
	movb	%dl, 28(%rbp)
	testb	$2, %al
	je	.L25
	movl	%eax, %edx
	movzwl	-2(%rsi,%rdx), %ecx
	movw	%cx, -2(%rbx,%rdx)
	jmp	.L25
.L122:
	cmpb	$110, 1(%rbx)
	jne	.L85
	cmpb	$0, 2(%rbx)
	jne	.L85
.L37:
	movl	$2, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L58:
	.cfi_restore_state
	leaq	.LC15(%rip), %rdi
	call	die
	.p2align 4,,10
	.p2align 3
.L59:
	movl	$27, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L61:
	.cfi_restore_state
	movl	$10, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L62:
	.cfi_restore_state
	movl	$9, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L63:
	.cfi_restore_state
	movl	$29, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L64:
	.cfi_restore_state
	movl	$28, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L65:
	.cfi_restore_state
	movl	$19, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L66:
	.cfi_restore_state
	movl	$20, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L67:
	.cfi_restore_state
	movl	$15, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L68:
	.cfi_restore_state
	movl	$17, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L69:
	.cfi_restore_state
	movl	$16, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L70:
	.cfi_restore_state
	movl	$11, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L71:
	.cfi_restore_state
	movl	$21, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L72:
	.cfi_restore_state
	movl	$22, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L73:
	.cfi_restore_state
	movl	$8, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L74:
	.cfi_restore_state
	movl	$7, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L75:
	.cfi_restore_state
	movl	$26, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L76:
	.cfi_restore_state
	movl	$30, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L77:
	.cfi_restore_state
	movl	$13, 24(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L118:
	.cfi_restore_state
	cmpq	%r12, %r13
	jnb	.L44
	addq	$1, %r13
	movq	%r13, 16(%rbp)
	movb	$0, 28(%rbp,%rsi)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	$5, 24(%rbp)
	movq	64(%rsp), %r15
	.cfi_restore 15
	jmp	.L6
.L112:
	.cfi_restore_state
	cmpq	%r12, %r13
	jnb	.L57
	cmpb	$61, (%r14,%r13)
	je	.L124
.L57:
	movb	$0, 28(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	%r13, 16(%rbp)
	movq	64(%rsp), %r15
	.cfi_restore 15
	movl	$14, 24(%rbp)
	jmp	.L6
.L82:
	.cfi_restore_state
	movl	$1, %eax
	jmp	.L21
.L113:
	movdqu	(%rsi), %xmm0
	leaq	32(%rbx,%rdx), %rcx
	leaq	32(%rsi,%rdx), %rdx
	movups	%xmm0, 28(%rbp)
	movdqu	16(%rsi), %xmm0
	movups	%xmm0, 16(%rbx)
	movdqu	-64(%rdx), %xmm0
	movups	%xmm0, -64(%rcx)
	movdqu	-48(%rdx), %xmm0
	movups	%xmm0, -48(%rcx)
	jmp	.L25
.L114:
	movdqu	(%rsi), %xmm0
	movups	%xmm0, 28(%rbp)
	movdqu	-16(%rsi,%rdx), %xmm0
	movups	%xmm0, -16(%rbx,%rdx)
	jmp	.L25
.L115:
	movq	(%rsi), %rcx
	movq	%rcx, 28(%rbp)
	movq	-8(%rsi,%rdx), %rcx
	movq	%rcx, -8(%rbx,%rdx)
	jmp	.L25
.L116:
	movl	(%rsi), %ecx
	movl	%ecx, 28(%rbp)
	movl	-4(%rsi,%rdx), %ecx
	movl	%ecx, -4(%rbx,%rdx)
	jmp	.L25
.L121:
	addq	$2, %rbx
	movb	$0, 28(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	%rbx, 16(%rbp)
	movq	64(%rsp), %r15
	.cfi_restore 15
	movl	$12, 24(%rbp)
	jmp	.L6
.L123:
	.cfi_restore_state
	addq	$2, %rbx
	movb	$0, 28(%rbp)
	movq	56(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movq	%rbx, 16(%rbp)
	movq	64(%rsp), %r15
	.cfi_restore 15
	movl	$25, 24(%rbp)
	jmp	.L6
.L124:
	.cfi_restore_state
	addq	$2, %rbx
	movb	$0, 28(%rbp)
	movq	56(%rsp), %r14
	.cfi_restore 14
	movq	%rbx, 16(%rbp)
	movq	64(%rsp), %r15
	.cfi_restore 15
	movl	$24, 24(%rbp)
	jmp	.L6
	.cfi_endproc
.LFE14:
	.size	next, .-next
	.section	.rodata.str1.1
.LC16:
	.string	"expected Ident"
.LC17:
	.string	"%s"
	.text
	.p2align 4
	.type	expect_ident.constprop.0, @function
expect_ident.constprop.0:
.LFB30:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %rbx
	cmpl	$4, 24(%rdi)
	jne	.L128
	movq	%rsi, %rdi
	leaq	28(%rbx), %rcx
	leaq	.LC17(%rip), %rdx
	xorl	%eax, %eax
	movl	$128, %esi
	call	snprintf@PLT
	movq	%rbx, %rdi
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	jmp	next
.L128:
	.cfi_restore_state
	leaq	.LC16(%rip), %rdi
	call	die
	.cfi_endproc
.LFE30:
	.size	expect_ident.constprop.0, .-expect_ident.constprop.0
	.section	.rodata.str1.1
.LC18:
	.string	")"
.LC19:
	.string	"push %lld\n"
.LC20:
	.string	"wrapping_mul"
.LC21:
	.string	"wrapping_add"
.LC22:
	.string	"wrapping_sub"
.LC23:
	.string	"("
.LC24:
	.string	","
.LC25:
	.string	"op %s\n"
.LC26:
	.string	"unknown call"
.LC27:
	.string	"load %s\n"
.LC28:
	.string	"primary"
	.text
	.p2align 4
	.type	parse_primary, @function
parse_primary:
.LFB21:
	.cfi_startproc
	subq	$168, %rsp
	.cfi_def_cfa_offset 176
	movl	24(%rdi), %eax
	movq	%rbx, 144(%rsp)
	.cfi_offset 3, -32
	movq	%fs:40, %rbx
	movq	%rbx, 136(%rsp)
	movq	%rdi, %rbx
	cmpl	$7, %eax
	je	.L164
	cmpl	$6, %eax
	je	.L165
	cmpl	$4, %eax
	jne	.L135
	leaq	28(%rbx), %rcx
	leaq	.LC17(%rip), %rdx
	movq	%rsp, %rdi
	xorl	%eax, %eax
	movl	$128, %esi
	call	snprintf@PLT
	movq	%rbx, %rdi
	call	next
	movabsq	$7453010364987437687, %rax
	cmpq	%rax, (%rsp)
	je	.L166
.L136:
	movl	$1, %edx
.L137:
	movl	24(%rbx), %eax
	testl	%edx, %edx
	je	.L138
	movabsq	$7453010364987437687, %rdx
	cmpq	%rdx, (%rsp)
	je	.L167
.L139:
	movabsq	$7453010364987437687, %rdx
	cmpq	%rdx, (%rsp)
	je	.L168
.L141:
	movq	%rbp, 152(%rsp)
	cmpl	$7, %eax
	.cfi_offset 6, -24
	je	.L169
	movl	nenum(%rip), %ebp
	testl	%ebp, %ebp
	jle	.L150
	movq	%r12, 160(%rsp)
	xorl	%ebx, %ebx
	.cfi_offset 12, -16
	leaq	enum_names(%rip), %r12
	jmp	.L152
	.p2align 4,,10
	.p2align 3
.L151:
	addq	$1, %rbx
	cmpq	%rbp, %rbx
	je	.L170
.L152:
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	salq	$6, %rdi
	addq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L151
	leaq	enum_tags(%rip), %rax
	movl	%ebx, %ebx
	leaq	.LC19(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movq	160(%rsp), %r12
	.cfi_restore 12
	jmp	.L129
	.p2align 4,,10
	.p2align 3
.L167:
	movabsq	$28257867046284905, %rdx
	cmpq	%rdx, 5(%rsp)
	jne	.L139
.L138:
	cmpl	$7, %eax
	jne	.L171
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_expr
	cmpl	$11, 24(%rbx)
	jne	.L172
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_expr
	cmpl	$8, 24(%rbx)
	jne	.L146
	movq	%rbx, %rdi
	call	next
	movq	%rsp, %rsi
	leaq	.LC25(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L129:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L162
	movq	144(%rsp), %rbx
	addq	$168, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L166:
	.cfi_restore_state
	movabsq	$30528410097249897, %rax
	xorl	%edx, %edx
	cmpq	%rax, 5(%rsp)
	jne	.L136
	jmp	.L137
	.p2align 4,,10
	.p2align 3
.L168:
	movabsq	$27713686099947113, %rdx
	cmpq	%rdx, 5(%rsp)
	jne	.L141
	jmp	.L138
	.p2align 4,,10
	.p2align 3
.L170:
	.cfi_offset 6, -24
	.cfi_offset 12, -16
	movq	160(%rsp), %r12
	.cfi_restore 12
.L150:
	movq	%rsp, %rsi
	leaq	.LC27(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	152(%rsp), %rbp
	.cfi_restore 6
	jmp	.L129
	.p2align 4,,10
	.p2align 3
.L164:
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_expr
	cmpl	$8, 24(%rbx)
	jne	.L146
.L163:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L162
	movq	%rbx, %rdi
	movq	144(%rsp), %rbx
	addq	$168, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	jmp	next
	.p2align 4,,10
	.p2align 3
.L165:
	.cfi_restore_state
	movq	160(%rbx), %rsi
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L163
.L162:
	movq	%rbp, 152(%rsp)
	movq	%r12, 160(%rsp)
	.cfi_remember_state
	.cfi_offset 6, -24
	.cfi_offset 12, -16
	call	__stack_chk_fail@PLT
.L171:
	.cfi_restore_state
	leaq	.LC23(%rip), %rdi
	movq	%rbp, 152(%rsp)
	movq	%r12, 160(%rsp)
	.cfi_remember_state
	.cfi_offset 6, -24
	.cfi_offset 12, -16
	call	die
.L146:
	.cfi_restore_state
	leaq	.LC18(%rip), %rdi
	movq	%rbp, 152(%rsp)
	movq	%r12, 160(%rsp)
	.cfi_remember_state
	.cfi_offset 6, -24
	.cfi_offset 12, -16
	call	die
.L172:
	.cfi_restore_state
	leaq	.LC24(%rip), %rdi
	movq	%rbp, 152(%rsp)
	movq	%r12, 160(%rsp)
	.cfi_offset 6, -24
	.cfi_offset 12, -16
	call	die
.L169:
	.cfi_restore 12
	leaq	.LC26(%rip), %rdi
	movq	%r12, 160(%rsp)
	.cfi_offset 12, -16
	call	die
.L135:
	.cfi_restore 6
	.cfi_restore 12
	leaq	.LC28(%rip), %rdi
	movq	%rbp, 152(%rsp)
	movq	%r12, 160(%rsp)
	.cfi_offset 6, -24
	.cfi_offset 12, -16
	call	die
	.cfi_endproc
.LFE21:
	.size	parse_primary, .-parse_primary
	.section	.rodata.str1.1
.LC29:
	.string	"op wrapping_add"
.LC30:
	.string	"op wrapping_mul"
.LC31:
	.string	"op wrapping_sub"
	.text
	.p2align 4
	.type	parse_expr, @function
parse_expr:
.LFB22:
	.cfi_startproc
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	movq	%rdi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	subq	$8, %rsp
	.cfi_def_cfa_offset 32
	call	parse_primary
.L181:
	movl	24(%rbp), %ebx
	leal	-21(%rbx), %eax
	cmpl	$2, %eax
	ja	.L173
.L184:
	movq	%rbp, %rdi
	call	next
	movq	%rbp, %rdi
	call	parse_primary
	cmpl	$21, %ebx
	je	.L182
	cmpl	$22, %ebx
	je	.L183
	leaq	.LC31(%rip), %rdi
	call	puts@PLT
	movl	24(%rbp), %ebx
	leal	-21(%rbx), %eax
	cmpl	$2, %eax
	jbe	.L184
.L173:
	addq	$8, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L183:
	.cfi_restore_state
	leaq	.LC30(%rip), %rdi
	call	puts@PLT
	jmp	.L181
	.p2align 4,,10
	.p2align 3
.L182:
	leaq	.LC29(%rip), %rdi
	call	puts@PLT
	jmp	.L181
	.cfi_endproc
.LFE22:
	.size	parse_expr, .-parse_expr
	.section	.rodata.str1.1
.LC32:
	.string	"cmp_lt"
.LC33:
	.string	"cmp_eq"
.LC34:
	.string	"cmp_gt"
.LC35:
	.string	"cond op"
	.text
	.p2align 4
	.type	parse_cond_inner, @function
parse_cond_inner:
.LFB23:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %rbx
	call	parse_expr
	movl	24(%rbx), %eax
	cmpl	$17, %eax
	je	.L190
	cmpl	$24, %eax
	je	.L191
	cmpl	$15, %eax
	jne	.L188
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_expr
	leaq	.LC34(%rip), %rdi
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	jmp	puts@PLT
	.p2align 4,,10
	.p2align 3
.L190:
	.cfi_restore_state
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_expr
	leaq	.LC32(%rip), %rdi
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	jmp	puts@PLT
	.p2align 4,,10
	.p2align 3
.L191:
	.cfi_restore_state
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_expr
	leaq	.LC33(%rip), %rdi
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	jmp	puts@PLT
.L188:
	.cfi_restore_state
	leaq	.LC35(%rip), %rdi
	call	die
	.cfi_endproc
.LFE23:
	.size	parse_cond_inner, .-parse_cond_inner
	.section	.rodata.str1.1
.LC36:
	.string	"store %s\n"
.LC37:
	.string	"print"
.LC38:
	.string	"call print_str"
.LC39:
	.string	"str_int"
.LC40:
	.string	"call str_int"
.LC41:
	.string	"call print"
.LC42:
	.string	"bad stmt ident"
.LC43:
	.string	"label L%d\n"
.LC44:
	.string	"jz L%d\n"
.LC45:
	.string	"{"
.LC46:
	.string	"jmp L%d\n"
.LC47:
	.string	":"
.LC48:
	.string	"~"
.LC49:
	.string	"range"
.LC50:
	.string	"range lo"
.LC51:
	.string	"range hi"
.LC52:
	.string	"push 1"
.LC53:
	.string	"list lit"
.LC54:
	.string	"list too long"
.LC55:
	.string	"for list body"
.LC56:
	.string	"oom"
.LC57:
	.string	"for iter"
.LC58:
	.string	">"
.LC59:
	.string	"match arm"
.LC60:
	.string	"stmt"
	.text
	.p2align 4
	.type	parse_stmt, @function
parse_stmt:
.LFB26:
	.cfi_startproc
	subq	$904, %rsp
	.cfi_def_cfa_offset 912
	movq	%fs:40, %rax
	movq	%rax, 840(%rsp)
	movl	24(%rdi), %eax
	movq	%rbx, 856(%rsp)
	movq	%rbp, 864(%rsp)
	movq	%r13, 880(%rsp)
	subl	$4, %eax
	cmpl	$26, %eax
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 13, -32
	ja	.L193
	leaq	.L195(%rip), %rdx
	movq	%rdi, %rbx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L195:
	.long	.L199-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L198-.L195
	.long	.L197-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L196-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L193-.L195
	.long	.L194-.L195
	.text
	.p2align 4,,10
	.p2align 3
.L199:
	leaq	28(%rdi), %rbp
	leaq	.LC17(%rip), %rdx
	movl	$128, %esi
	xorl	%eax, %eax
	movq	%rbp, %rcx
	leaq	448(%rsp), %rdi
	call	snprintf@PLT
	movq	%rbx, %rdi
	call	next
	movl	24(%rbx), %eax
	cmpl	$25, %eax
	je	.L202
	cmpl	$14, %eax
	je	.L202
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	cmpl	$1852404336, 448(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	je	.L310
.L203:
	leaq	.LC42(%rip), %rdi
	call	die
	.p2align 4,,10
	.p2align 3
.L198:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	call	next
	movl	label_seq(%rip), %ebp
	xorl	%eax, %eax
	leaq	.LC43(%rip), %rdi
	leal	1(%rbp), %r13d
	addl	$2, %ebp
	movl	%r13d, %esi
	movl	%ebp, label_seq(%rip)
	call	printf@PLT
	cmpl	$7, 24(%rbx)
	jne	.L299
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_cond_inner
	cmpl	$8, 24(%rbx)
	jne	.L294
	movq	%rbx, %rdi
	call	next
	xorl	%eax, %eax
	movl	%ebp, %esi
	leaq	.LC44(%rip), %rdi
	call	printf@PLT
	cmpl	$9, 24(%rbx)
	jne	.L296
	movq	%rbx, %rdi
	call	next
	cmpl	$10, 24(%rbx)
	je	.L218
.L219:
	movq	%rbx, %rdi
	call	parse_stmt
	cmpl	$10, 24(%rbx)
	jne	.L219
.L218:
	movq	%rbx, %rdi
	call	next
	xorl	%eax, %eax
	movl	%r13d, %esi
	leaq	.LC46(%rip), %rdi
	call	printf@PLT
	movq	840(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L308
	movl	%ebp, %esi
.L307:
	movq	856(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	movq	864(%rsp), %rbp
	.cfi_restore 6
	movq	880(%rsp), %r13
	.cfi_restore 13
	addq	$904, %rsp
	.cfi_def_cfa_offset 8
	jmp	printf@PLT
	.p2align 4,,10
	.p2align 3
.L196:
	.cfi_restore_state
	call	next
	cmpl	$4, 24(%rbx)
	jne	.L303
	leaq	28(%rbx), %rbp
	xorl	%eax, %eax
	leaq	576(%rsp), %rdi
	movl	$128, %esi
	movq	%rbp, %rcx
	leaq	.LC17(%rip), %rdx
	call	snprintf@PLT
	movq	%rbx, %rdi
	call	next
	cmpl	$27, 24(%rbx)
	jne	.L311
	movq	%rbx, %rdi
	call	next
	movl	24(%rbx), %eax
	cmpl	$4, %eax
	je	.L312
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	cmpl	$28, %eax
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	jne	.L233
	movq	%rbx, %rdi
	call	next
	movl	24(%rbx), %eax
	cmpl	$29, %eax
	je	.L267
	movl	$1, %ebp
	jmp	.L244
	.p2align 4,,10
	.p2align 3
.L243:
	cmpl	$29, %eax
	je	.L240
	addq	$1, %rbp
.L244:
	cmpl	$6, %eax
	jne	.L313
	cmpq	$33, %rbp
	je	.L314
	movq	160(%rbx), %rax
	movq	%rbx, %rdi
	movq	%rax, 184(%rsp,%rbp,8)
	call	next
	movl	24(%rbx), %eax
	cmpl	$11, %eax
	jne	.L243
	movq	%rbx, %rdi
	call	next
	movl	24(%rbx), %eax
	jmp	.L243
	.p2align 4,,10
	.p2align 3
.L197:
	.cfi_restore 12
	.cfi_restore 14
	call	next
	movl	label_seq(%rip), %ebp
	movq	%rbx, %rdi
	leal	2(%rbp), %r13d
	movl	%r13d, label_seq(%rip)
	cmpl	$7, 24(%rbx)
	je	.L315
	call	parse_cond_inner
.L222:
	addl	$1, %ebp
	xorl	%eax, %eax
	leaq	.LC44(%rip), %rdi
	movl	%ebp, %esi
	call	printf@PLT
	cmpl	$9, 24(%rbx)
	jne	.L296
	movq	%rbx, %rdi
	call	next
	cmpl	$10, 24(%rbx)
	je	.L224
.L225:
	movq	%rbx, %rdi
	call	parse_stmt
	cmpl	$10, 24(%rbx)
	jne	.L225
.L224:
	movq	%rbx, %rdi
	call	next
	movl	%r13d, %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	xorl	%eax, %eax
	movl	%ebp, %esi
	leaq	.LC43(%rip), %rdi
	call	printf@PLT
	cmpl	$18, 24(%rbx)
	jne	.L316
	movq	%rbx, %rdi
	call	next
	cmpl	$9, 24(%rbx)
	jne	.L296
	movq	%rbx, %rdi
	call	next
	cmpl	$10, 24(%rbx)
	je	.L227
.L228:
	movq	%rbx, %rdi
	call	parse_stmt
	cmpl	$10, 24(%rbx)
	jne	.L228
.L227:
	movq	%rbx, %rdi
	call	next
	movq	840(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L308
	movl	%r13d, %esi
	jmp	.L307
	.p2align 4,,10
	.p2align 3
.L194:
	call	next
	cmpl	$4, 24(%rbx)
	jne	.L303
	movq	%r12, 872(%rsp)
	.cfi_offset 12, -40
	leaq	28(%rbx), %r12
	xorl	%eax, %eax
	leaq	704(%rsp), %rdi
	movq	%r12, %rcx
	leaq	.LC17(%rip), %rdx
	movl	$128, %esi
	call	snprintf@PLT
	movq	%rbx, %rdi
	call	next
	cmpl	$9, 24(%rbx)
	jne	.L304
	movq	%rbx, %rdi
	call	next
	movl	label_seq(%rip), %eax
	leal	1(%rax), %r13d
	movl	24(%rbx), %eax
	movl	%r13d, label_seq(%rip)
	cmpl	$10, %eax
	je	.L258
	movl	%r13d, %ebp
	movq	%r15, 896(%rsp)
	addl	$1, %ebp
	movl	%ebp, label_seq(%rip)
	cmpl	$6, %eax
	.cfi_offset 15, -16
	je	.L317
	.p2align 4
	.p2align 3
.L259:
	cmpl	$4, %eax
	jne	.L262
	cmpb	$95, (%r12)
	je	.L318
.L262:
	leaq	.LC59(%rip), %rdi
	movq	%r14, 888(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
	.p2align 4,,10
	.p2align 3
.L318:
	.cfi_restore_state
	cmpb	$0, 1(%r12)
	jne	.L262
	movq	%rbx, %rdi
	call	next
	cmpl	$15, 24(%rbx)
	jne	.L264
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_stmt
	movl	%r13d, %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	24(%rbx), %eax
	cmpl	$10, %eax
	je	.L305
.L319:
	movl	label_seq(%rip), %ebp
	addl	$1, %ebp
	movl	%ebp, label_seq(%rip)
	cmpl	$6, %eax
	jne	.L259
.L317:
	movq	%rbx, %rdi
	movq	160(%rbx), %r15
	call	next
	cmpl	$15, 24(%rbx)
	jne	.L264
	movq	%rbx, %rdi
	call	next
	leaq	704(%rsp), %rsi
	leaq	.LC27(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	%r15, %rsi
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	.LC33(%rip), %rdi
	call	puts@PLT
	movl	%ebp, %esi
	leaq	.LC44(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	%rbx, %rdi
	call	parse_stmt
	movl	%r13d, %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	%ebp, %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	24(%rbx), %eax
	cmpl	$10, %eax
	jne	.L319
.L305:
	movq	896(%rsp), %r15
	.cfi_restore 15
.L258:
	movq	%rbx, %rdi
	call	next
	movl	%r13d, %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	872(%rsp), %r12
	.cfi_restore 12
.L192:
	movq	840(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L308
	movq	856(%rsp), %rbx
	.cfi_restore 3
	movq	864(%rsp), %rbp
	.cfi_restore 6
	movq	880(%rsp), %r13
	.cfi_restore 13
	addq	$904, %rsp
	.cfi_def_cfa_offset 8
	ret
.L267:
	.cfi_def_cfa_offset 912
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	xorl	%ebp, %ebp
	.p2align 4
	.p2align 3
.L240:
	movq	%rbx, %rdi
	call	next
	cmpl	$9, 24(%rbx)
	jne	.L306
	movq	16(%rbx), %r8
	movq	8(%rbx), %rcx
	cmpq	%rcx, %r8
	jnb	.L245
	movq	(%rbx), %rsi
	movq	%r8, %r12
	movl	$1, %edx
	.p2align 4
	.p2align 3
.L249:
	movzbl	(%rsi,%r12), %eax
	cmpb	$123, %al
	je	.L320
	cmpb	$125, %al
	je	.L321
.L247:
	addq	$1, %r12
	cmpq	%rcx, %r12
	jne	.L249
.L245:
	leaq	.LC55(%rip), %rdi
	movq	%r15, 896(%rsp)
	.cfi_remember_state
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L320:
	.cfi_restore_state
	addl	$1, %edx
	jmp	.L247
	.p2align 4,,10
	.p2align 3
.L321:
	subl	$1, %edx
	jne	.L247
	movq	%r12, %rax
	movq	%rsi, 8(%rsp)
	subq	%r8, %rax
	movq	%r8, (%rsp)
	leaq	1(%rax), %rdi
	movq	%rax, %r14
	call	malloc@PLT
	movq	8(%rsp), %rsi
	testq	%rax, %rax
	movq	%rax, %r13
	je	.L322
	addq	(%rsp), %rsi
	movq	%rax, %rdi
	addq	$1, %r12
	movq	%r14, %rdx
	call	memcpy@PLT
	movb	$0, 0(%r13,%r14)
	movq	%rbx, %rdi
	movq	%r12, 16(%rbx)
	call	next
	testl	%ebp, %ebp
	je	.L251
	movl	%ebp, %ebp
	leaq	192(%rsp), %rbx
	leaq	(%rbx,%rbp,8), %r12
	leaq	.LC36(%rip), %rbp
.L256:
	xorl	%eax, %eax
.L252:
	movl	%eax, %edx
	pxor	%xmm0, %xmm0
	addl	$64, %eax
	movaps	%xmm0, 32(%rsp,%rdx)
	movaps	%xmm0, 48(%rsp,%rdx)
	movaps	%xmm0, 64(%rsp,%rdx)
	movaps	%xmm0, 80(%rsp,%rdx)
	cmpl	$128, %eax
	jb	.L252
	pxor	%xmm1, %xmm1
	leaq	16(%rsp), %rdi
	movq	%r13, 16(%rsp)
	movaps	%xmm1, 32(%rsp,%rax)
	movq	$0, 48(%rsp,%rax)
	movq	%r14, 24(%rsp)
	call	next
	movq	(%rbx), %rsi
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	576(%rsp), %rsi
	movq	%rbp, %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	40(%rsp), %edx
	testl	%edx, %edx
	je	.L254
	.p2align 4
	.p2align 3
.L255:
	leaq	16(%rsp), %rdi
	call	parse_stmt
	movl	40(%rsp), %eax
	testl	%eax, %eax
	jne	.L255
.L254:
	addq	$8, %rbx
	cmpq	%r12, %rbx
	jne	.L256
.L251:
	movq	840(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L309
	movq	856(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	movq	864(%rsp), %rbp
	.cfi_restore 6
	movq	%r13, %rdi
	movq	872(%rsp), %r12
	.cfi_restore 12
	movq	880(%rsp), %r13
	.cfi_restore 13
	movq	888(%rsp), %r14
	.cfi_restore 14
	addq	$904, %rsp
	.cfi_def_cfa_offset 8
	jmp	free@PLT
	.p2align 4,,10
	.p2align 3
.L314:
	.cfi_restore_state
	leaq	.LC54(%rip), %rdi
	movq	%r15, 896(%rsp)
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L312:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC49(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L323
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
.L233:
	leaq	.LC57(%rip), %rdi
	movq	%r15, 896(%rsp)
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L315:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	call	next
	movq	%rbx, %rdi
	call	parse_cond_inner
	cmpl	$8, 24(%rbx)
	jne	.L294
	movq	%rbx, %rdi
	call	next
	jmp	.L222
	.p2align 4,,10
	.p2align 3
.L310:
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpw	$116, 452(%rsp)
	jne	.L203
	cmpl	$7, %eax
	jne	.L214
	movq	%rbx, %rdi
	call	next
	movl	24(%rbx), %eax
	cmpl	$5, %eax
	je	.L324
	cmpl	$4, %eax
	jne	.L230
	leaq	704(%rsp), %rdi
	movq	%rbp, %rcx
	movl	$128, %esi
	xorl	%eax, %eax
	leaq	.LC17(%rip), %rdx
	call	snprintf@PLT
	movq	%rbx, %rdi
	call	next
	movabsq	$32772496150393971, %rax
	cmpq	%rax, 704(%rsp)
	je	.L325
	leaq	.LC39(%rip), %rdi
	call	die
	.p2align 4,,10
	.p2align 3
.L325:
	cmpl	$7, 24(%rbx)
	jne	.L214
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_expr
	cmpl	$8, 24(%rbx)
	jne	.L215
	movq	%rbx, %rdi
	call	next
	cmpl	$8, 24(%rbx)
	jne	.L215
	movq	%rbx, %rdi
	call	next
	leaq	.LC40(%rip), %rdi
	call	puts@PLT
	leaq	.LC41(%rip), %rdi
	call	puts@PLT
	movq	872(%rsp), %r12
	.cfi_restore 12
	movq	888(%rsp), %r14
	.cfi_restore 14
	movq	896(%rsp), %r15
	.cfi_restore 15
	jmp	.L192
.L193:
	leaq	.LC60(%rip), %rdi
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_remember_state
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L323:
	.cfi_restore_state
	movq	%rbx, %rdi
	call	next
	cmpl	$7, 24(%rbx)
	jne	.L299
	movq	%rbx, %rdi
	call	next
	cmpl	$6, 24(%rbx)
	jne	.L326
	movq	%rbx, %rdi
	movq	160(%rbx), %rbp
	call	next
	cmpl	$11, 24(%rbx)
	jne	.L327
	movq	%rbx, %rdi
	call	next
	cmpl	$6, 24(%rbx)
	jne	.L328
	movq	%rbx, %rdi
	movq	%r15, 896(%rsp)
	.cfi_offset 15, -16
	movq	160(%rbx), %r15
	call	next
	cmpl	$8, 24(%rbx)
	jne	.L300
	movq	%rbx, %rdi
	movq	%r14, 888(%rsp)
	.cfi_offset 14, -24
	call	next
	movl	label_seq(%rip), %r13d
	movq	%rbp, %rsi
	xorl	%eax, %eax
	leaq	.LC19(%rip), %rdi
	leaq	.LC36(%rip), %rbp
	leal	1(%r13), %r14d
	addl	$2, %r13d
	movl	%r13d, label_seq(%rip)
	call	printf@PLT
	leaq	576(%rsp), %rsi
	movq	%rbp, %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	%r14d, %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	576(%rsp), %rsi
	leaq	.LC27(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	%r15, %rsi
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	.LC32(%rip), %rdi
	call	puts@PLT
	xorl	%eax, %eax
	movl	%r13d, %esi
	leaq	.LC44(%rip), %rdi
	call	printf@PLT
	cmpl	$9, 24(%rbx)
	jne	.L301
	movq	%rbx, %rdi
	call	next
	cmpl	$10, 24(%rbx)
	je	.L237
.L238:
	movq	%rbx, %rdi
	call	parse_stmt
	cmpl	$10, 24(%rbx)
	jne	.L238
.L237:
	movq	%rbx, %rdi
	call	next
	leaq	576(%rsp), %rsi
	leaq	.LC27(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	.LC52(%rip), %rdi
	call	puts@PLT
	leaq	.LC29(%rip), %rdi
	call	puts@PLT
	leaq	576(%rsp), %rsi
	movq	%rbp, %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	%r14d, %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	%r13d, %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	888(%rsp), %r14
	.cfi_restore 14
	movq	896(%rsp), %r15
	.cfi_restore 15
	jmp	.L192
	.p2align 4,,10
	.p2align 3
.L202:
	movq	%rbx, %rdi
	call	next
	movq	%rbx, %rdi
	call	parse_expr
	leaq	448(%rsp), %rsi
	leaq	.LC36(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L192
	.p2align 4,,10
	.p2align 3
.L324:
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	.LC6(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbp, %rsi
	call	printf@PLT
	movq	%rbx, %rdi
	call	next
	cmpl	$8, 24(%rbx)
	jne	.L215
	movq	%rbx, %rdi
	call	next
	leaq	.LC38(%rip), %rdi
	call	puts@PLT
	movq	872(%rsp), %r12
	.cfi_restore 12
	movq	888(%rsp), %r14
	.cfi_restore 14
	movq	896(%rsp), %r15
	.cfi_restore 15
	jmp	.L192
.L264:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	leaq	.LC58(%rip), %rdi
	movq	%r14, 888(%rsp)
	.cfi_offset 14, -24
	call	die
.L313:
	.cfi_restore 15
	leaq	.LC53(%rip), %rdi
	movq	%r15, 896(%rsp)
	.cfi_offset 15, -16
	call	die
.L303:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L230:
	leaq	.LC16(%rip), %rdi
	call	die
.L308:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
.L309:
	movq	%r15, 896(%rsp)
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L299:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L214:
	leaq	.LC23(%rip), %rdi
	call	die
.L294:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L215:
	leaq	.LC18(%rip), %rdi
	call	die
.L296:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L223:
	leaq	.LC45(%rip), %rdi
	call	die
.L300:
	.cfi_restore 12
	.cfi_restore 14
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	jmp	.L215
.L328:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC51(%rip), %rdi
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L301:
	.cfi_restore 12
	movq	%r12, 872(%rsp)
	.cfi_offset 12, -40
	jmp	.L223
.L311:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC48(%rip), %rdi
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L322:
	.cfi_restore 15
	leaq	.LC56(%rip), %rdi
	movq	%r15, 896(%rsp)
	.cfi_offset 15, -16
	call	die
.L304:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r14, 888(%rsp)
	.cfi_offset 14, -24
.L306:
	movq	%r15, 896(%rsp)
	.cfi_offset 15, -16
	jmp	.L223
.L316:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC47(%rip), %rdi
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_remember_state
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L327:
	.cfi_restore_state
	leaq	.LC24(%rip), %rdi
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_remember_state
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L326:
	.cfi_restore_state
	leaq	.LC50(%rip), %rdi
	movq	%r12, 872(%rsp)
	movq	%r14, 888(%rsp)
	movq	%r15, 896(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.cfi_endproc
.LFE26:
	.size	parse_stmt, .-parse_stmt
	.section	.rodata.str1.1
.LC61:
	.string	"examples/hello.lyn"
.LC62:
	.string	"rb"
.LC63:
	.string	"open failed"
.LC64:
	.string	"ftell"
.LC65:
	.string	"read"
.LC66:
	.string	"module|m"
.LC67:
	.string	"variant"
.LC68:
	.string	"too many variants"
.LC69:
	.string	"e"
.LC70:
	.string	"fn|f"
.LC71:
	.string	"U"
.LC72:
	.string	"/"
.LC73:
	.string	"->"
.LC74:
	.string	"!"
.LC75:
	.string	"="
.LC76:
	.string	"expected Str"
.LC77:
	.string	"}"
.LC78:
	.string	"trailing tokens"
.LC79:
	.string	"_lit"
.LC80:
	.string	"kind stack"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB28:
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
	subq	$1368, %rsp
	.cfi_def_cfa_offset 1408
	movq	%fs:40, %rdx
	movq	%rdx, 1352(%rsp)
	xorl	%edx, %edx
	cmpl	$1, %edi
	jle	.L398
	movq	8(%rsi), %rdi
.L330:
	leaq	.LC62(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.L402
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%rax, %rdi
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	xorl	%edx, %edx
	xorl	%esi, %esi
	movq	%rbx, %rdi
	movq	%rax, %rbp
	call	fseek@PLT
	testq	%rbp, %rbp
	js	.L403
	leaq	1(%rbp), %rdi
	call	malloc@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L404
	movq	%rbx, %rcx
	movq	%rbp, %rdx
	movl	$1, %esi
	movq	%rax, %rdi
	call	fread@PLT
	cmpq	%rax, %rbp
	jne	.L405
	movb	$0, 0(%r13,%rbp)
	movq	%rbx, %rdi
	call	fclose@PLT
	pxor	%xmm0, %xmm0
	xorl	%eax, %eax
.L335:
	movl	%eax, %edx
	addl	$64, %eax
	movaps	%xmm0, 160(%rsp,%rdx)
	movaps	%xmm0, 176(%rsp,%rdx)
	movaps	%xmm0, 192(%rsp,%rdx)
	movaps	%xmm0, 208(%rsp,%rdx)
	cmpl	$128, %eax
	jb	.L335
	xorl	%esi, %esi
	leaq	144(%rsp), %rdi
	movq	%r13, 144(%rsp)
	movq	%rsi, 176(%rsp,%rax)
	movq	%rbp, 152(%rsp)
	movaps	%xmm0, 160(%rsp,%rax)
	call	next
	cmpl	$1, 168(%rsp)
	jne	.L406
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$4, 168(%rsp)
	jne	.L341
	leaq	172(%rsp), %rcx
	movl	$128, %esi
	xorl	%eax, %eax
	leaq	.LC17(%rip), %rdx
	leaq	320(%rsp), %rdi
	call	snprintf@PLT
	leaq	144(%rsp), %rdi
	call	next
	movl	168(%rsp), %eax
	cmpl	$4, %eax
	jne	.L340
	leaq	enum_names(%rip), %r12
	leaq	enum_tags(%rip), %rbp
	.p2align 4
	.p2align 3
.L339:
	cmpw	$101, 172(%rsp)
	je	.L407
.L350:
	leaq	.LC70(%rip), %rdi
	call	die
	.p2align 4,,10
	.p2align 3
.L407:
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$4, 168(%rsp)
	jne	.L341
	leaq	1216(%rsp), %rdi
	xorl	%eax, %eax
	leaq	172(%rsp), %rcx
	movl	$128, %esi
	leaq	.LC17(%rip), %rdx
	call	snprintf@PLT
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$9, 168(%rsp)
	jne	.L357
	leaq	144(%rsp), %rdi
	call	next
	movl	168(%rsp), %eax
	cmpl	$10, %eax
	je	.L343
	xorl	%ebx, %ebx
	jmp	.L346
	.p2align 4,,10
	.p2align 3
.L378:
	addq	$1, %rbx
.L346:
	cmpl	$4, %eax
	jne	.L408
	movslq	nenum(%rip), %rdi
	cmpl	$63, %edi
	jg	.L409
	salq	$6, %rdi
	leaq	172(%rsp), %rcx
	leaq	.LC17(%rip), %rdx
	xorl	%eax, %eax
	addq	%r12, %rdi
	movl	$64, %esi
	call	snprintf@PLT
	movslq	nenum(%rip), %rdx
	leaq	144(%rsp), %rdi
	movq	%rdx, %rax
	movq	%rbx, 0(%rbp,%rdx,8)
	addl	$1, %eax
	movl	%eax, nenum(%rip)
	call	next
	movl	168(%rsp), %eax
	cmpl	$10, %eax
	jne	.L378
.L343:
	leaq	144(%rsp), %rdi
	call	next
	movl	168(%rsp), %eax
	cmpl	$4, %eax
	je	.L339
.L340:
	cmpl	$2, %eax
	jne	.L350
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$4, 168(%rsp)
	jne	.L341
	leaq	448(%rsp), %rdi
	xorl	%eax, %eax
	leaq	172(%rsp), %rcx
	movl	$128, %esi
	leaq	.LC17(%rip), %rdx
	call	snprintf@PLT
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$7, 168(%rsp)
	jne	.L365
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$8, 168(%rsp)
	jne	.L366
	leaq	144(%rsp), %rdi
	call	next
	movl	168(%rsp), %eax
	cmpl	$15, %eax
	je	.L410
	cmpl	$12, %eax
	jne	.L411
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$4, 168(%rsp)
	jne	.L341
	leaq	576(%rsp), %rbx
	xorl	%eax, %eax
	leaq	172(%rsp), %rcx
	movl	$128, %esi
	movq	%rbx, %rdi
	leaq	.LC17(%rip), %rdx
	call	snprintf@PLT
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$13, 168(%rsp)
	jne	.L412
.L360:
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$4, 168(%rsp)
	jne	.L341
	leaq	704(%rsp), %rdi
	xorl	%eax, %eax
	leaq	172(%rsp), %rcx
	movl	$128, %esi
	leaq	.LC17(%rip), %rdx
	call	snprintf@PLT
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$9, 168(%rsp)
	jne	.L357
	leaq	144(%rsp), %rdi
	call	next
	movl	168(%rsp), %eax
	cmpl	$3, %eax
	je	.L413
	movdqu	168(%rsp), %xmm0
	movq	160(%rsp), %rbp
	movaps	%xmm0, (%rsp)
	movdqu	184(%rsp), %xmm0
	movaps	%xmm0, 16(%rsp)
	movdqu	200(%rsp), %xmm0
	movaps	%xmm0, 32(%rsp)
	movdqu	216(%rsp), %xmm0
	movaps	%xmm0, 48(%rsp)
	movdqu	232(%rsp), %xmm0
	movaps	%xmm0, 64(%rsp)
	movdqu	248(%rsp), %xmm0
	movaps	%xmm0, 80(%rsp)
	movdqu	264(%rsp), %xmm0
	movaps	%xmm0, 96(%rsp)
	movdqu	280(%rsp), %xmm0
	movaps	%xmm0, 112(%rsp)
	movdqu	296(%rsp), %xmm0
	movaps	%xmm0, 128(%rsp)
	cmpl	$4, %eax
	jne	.L370
	leaq	.LC37(%rip), %r12
	leaq	172(%rsp), %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L414
.L370:
	movdqa	(%rsp), %xmm0
	leaq	320(%rsp), %rsi
	xorl	%eax, %eax
	leaq	.LC0(%rip), %rdi
	movq	%rbp, 160(%rsp)
	movups	%xmm0, 168(%rsp)
	movdqa	16(%rsp), %xmm0
	movups	%xmm0, 184(%rsp)
	movdqa	32(%rsp), %xmm0
	movups	%xmm0, 200(%rsp)
	movdqa	48(%rsp), %xmm0
	movups	%xmm0, 216(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, 232(%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 248(%rsp)
	movdqa	96(%rsp), %xmm0
	movups	%xmm0, 264(%rsp)
	movdqa	112(%rsp), %xmm0
	movups	%xmm0, 280(%rsp)
	movdqa	128(%rsp), %xmm0
	movups	%xmm0, 296(%rsp)
	call	printf@PLT
	leaq	448(%rsp), %rsi
	leaq	.LC1(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	.LC2(%rip), %rdi
	call	puts@PLT
	movq	%rbx, %rsi
	leaq	.LC3(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	704(%rsp), %rsi
	leaq	.LC4(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	.LC80(%rip), %rdi
	call	puts@PLT
	movl	168(%rsp), %eax
	cmpl	$10, %eax
	jne	.L400
	jmp	.L395
	.p2align 4,,10
	.p2align 3
.L415:
	leaq	144(%rsp), %rdi
	call	parse_stmt
	movl	168(%rsp), %eax
	cmpl	$10, %eax
	je	.L395
.L400:
	testl	%eax, %eax
	jne	.L415
	cmpl	$10, %eax
	jne	.L374
.L395:
	leaq	144(%rsp), %rdi
	call	next
	movl	168(%rsp), %eax
	testl	%eax, %eax
	jne	.L375
	leaq	.LC9(%rip), %rdi
	call	puts@PLT
	movq	%r13, %rdi
	call	free@PLT
.L369:
	movq	1352(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L416
	addq	$1368, %rsp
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
.L398:
	.cfi_restore_state
	leaq	.LC61(%rip), %rdi
	jmp	.L330
.L410:
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$4, 168(%rsp)
	jne	.L341
	leaq	576(%rsp), %rbx
	movl	$128, %esi
	leaq	.LC17(%rip), %rdx
	xorl	%eax, %eax
	leaq	172(%rsp), %rcx
	movq	%rbx, %rdi
	call	snprintf@PLT
	leaq	144(%rsp), %rdi
	call	next
	leaq	.LC71(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L417
.L355:
	cmpl	$16, 168(%rsp)
	je	.L360
	leaq	.LC72(%rip), %rdi
	call	die
.L413:
	leaq	144(%rsp), %rdi
	call	next
	leaq	832(%rsp), %rsi
	leaq	144(%rsp), %rdi
	call	expect_ident.constprop.0
	cmpl	$14, 168(%rsp)
	jne	.L418
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$5, 168(%rsp)
	jne	.L419
	movl	$128, %esi
	leaq	172(%rsp), %rcx
	xorl	%eax, %eax
	leaq	.LC17(%rip), %rdx
	leaq	1216(%rsp), %rdi
	call	snprintf@PLT
	leaq	960(%rsp), %rbp
	leaq	144(%rsp), %rdi
	call	next
	movq	%rbp, %rsi
	leaq	144(%rsp), %rdi
	call	expect_ident.constprop.0
	cmpl	$7, 168(%rsp)
	jne	.L365
	leaq	144(%rsp), %rdi
	leaq	1088(%rsp), %r12
	call	next
	movq	%r12, %rsi
	leaq	144(%rsp), %rdi
	call	expect_ident.constprop.0
	cmpl	$8, 168(%rsp)
	jne	.L366
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$10, 168(%rsp)
	jne	.L374
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$0, 168(%rsp)
	jne	.L375
	pushq	%r12
	.cfi_def_cfa_offset 1416
	pushq	%rbp
	.cfi_def_cfa_offset 1424
	leaq	1232(%rsp), %r9
	leaq	848(%rsp), %r8
.L401:
	leaq	720(%rsp), %rcx
	leaq	464(%rsp), %rsi
	movq	%rbx, %rdx
	leaq	336(%rsp), %rdi
	call	emit_hello
	movq	%r13, %rdi
	call	free@PLT
	popq	%rdx
	.cfi_def_cfa_offset 1416
	popq	%rcx
	.cfi_def_cfa_offset 1408
	jmp	.L369
.L414:
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$7, 168(%rsp)
	jne	.L370
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$5, 168(%rsp)
	jne	.L370
	leaq	1216(%rsp), %rdi
	xorl	%eax, %eax
	leaq	172(%rsp), %rcx
	movl	$128, %esi
	leaq	.LC17(%rip), %rdx
	call	snprintf@PLT
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$8, 168(%rsp)
	jne	.L370
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$10, 168(%rsp)
	jne	.L370
	leaq	144(%rsp), %rdi
	call	next
	cmpl	$0, 168(%rsp)
	jne	.L370
	leaq	.LC79(%rip), %r8
	pushq	%r8
	.cfi_remember_state
	.cfi_def_cfa_offset 1416
	pushq	%r12
	.cfi_def_cfa_offset 1424
	leaq	1232(%rsp), %r9
	jmp	.L401
.L417:
	.cfi_restore_state
	movl	$1953066581, 576(%rsp)
	movb	$0, 580(%rsp)
	jmp	.L355
.L409:
	leaq	.LC68(%rip), %rdi
	call	die
.L408:
	leaq	.LC67(%rip), %rdi
	call	die
.L419:
	leaq	.LC76(%rip), %rdi
	call	die
.L418:
	leaq	.LC75(%rip), %rdi
	call	die
.L375:
	leaq	.LC78(%rip), %rdi
	call	die
.L416:
	call	__stack_chk_fail@PLT
.L374:
	leaq	.LC77(%rip), %rdi
	call	die
.L412:
	leaq	.LC74(%rip), %rdi
	call	die
.L402:
	leaq	.LC63(%rip), %rdi
	call	die
.L405:
	leaq	.LC65(%rip), %rdi
	call	die
.L366:
	leaq	.LC18(%rip), %rdi
	call	die
.L411:
	leaq	.LC73(%rip), %rdi
	call	die
.L404:
	leaq	.LC56(%rip), %rdi
	call	die
.L403:
	leaq	.LC64(%rip), %rdi
	call	die
.L406:
	leaq	.LC66(%rip), %rdi
	call	die
.L341:
	leaq	.LC16(%rip), %rdi
	call	die
.L365:
	leaq	.LC23(%rip), %rdi
	call	die
.L357:
	leaq	.LC45(%rip), %rdi
	call	die
	.cfi_endproc
.LFE28:
	.size	main, .-main
	.local	label_seq
	.comm	label_seq,4,4
	.local	nenum
	.comm	nenum,4,4
	.local	enum_tags
	.comm	enum_tags,512,32
	.local	enum_names
	.comm	enum_names,4096,32
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
