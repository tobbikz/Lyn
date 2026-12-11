	.file	"lyn.c"
	.text
	.p2align 4
	.type	tok_push, @function
tok_push:
.LFB30:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movslq	tok_n(%rip), %rdx
	movl	tok_cap(%rip), %eax
	movq	toks(%rip), %rdi
	cmpl	%eax, %edx
	jl	.L2
	testl	%eax, %eax
	jne	.L7
	movl	$8192, %esi
	movl	$256, %eax
.L3:
	movl	%edx, 12(%rsp)
	movl	%eax, tok_cap(%rip)
	call	realloc@PLT
	movslq	12(%rsp), %rdx
	movq	%rax, toks(%rip)
	movq	%rax, %rdi
.L2:
	movdqu	32(%rsp), %xmm0
	leal	1(%rdx), %eax
	salq	$5, %rdx
	movl	%eax, tok_n(%rip)
	movups	%xmm0, (%rdi,%rdx)
	movdqu	48(%rsp), %xmm0
	movups	%xmm0, 16(%rdi,%rdx)
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L7:
	.cfi_restore_state
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$5, %rsi
	jmp	.L3
	.cfi_endproc
.LFE30:
	.size	tok_push, .-tok_push
	.p2align 4
	.type	env_push, @function
env_push:
.LFB69:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movslq	env_n(%rip), %rdx
	movl	env_cap(%rip), %eax
	movq	%rdi, %rcx
	movq	env(%rip), %rdi
	cmpl	%eax, %edx
	jl	.L9
	testl	%eax, %eax
	jne	.L13
	movl	$3072, %esi
	movl	$64, %eax
.L10:
	movq	%rcx, 8(%rsp)
	movl	%edx, 4(%rsp)
	movl	%eax, env_cap(%rip)
	call	realloc@PLT
	movq	8(%rsp), %rcx
	movslq	4(%rsp), %rdx
	movq	%rax, env(%rip)
	movq	%rax, %rdi
.L9:
	leal	1(%rdx), %eax
	movdqu	32(%rsp), %xmm0
	movl	%eax, env_n(%rip)
	leaq	(%rdx,%rdx,2), %rax
	salq	$4, %rax
	addq	%rax, %rdi
	movq	64(%rsp), %rax
	movups	%xmm0, 8(%rdi)
	movdqu	48(%rsp), %xmm0
	movq	%rcx, (%rdi)
	movq	%rax, 40(%rdi)
	movups	%xmm0, 24(%rdi)
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L13:
	.cfi_restore_state
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$4, %rsi
	jmp	.L10
	.cfi_endproc
.LFE69:
	.size	env_push, .-env_push
	.section	.text.unlikely,"ax",@progbits
.LCOLDB0:
	.text
.LHOTB0:
	.p2align 4
	.type	aalloc, @function
aalloc:
.LFB25:
	.cfi_startproc
	leaq	7(%rdi), %rdx
	movq	arena_n(%rip), %rcx
	movq	arena_cap(%rip), %rax
	andq	$-8, %rdx
	movq	arena(%rip), %rdi
	addq	%rcx, %rdx
	cmpq	%rdx, %rax
	jnb	.L24
	leaq	(%rax,%rax), %rsi
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	testq	%rax, %rax
	movl	$1048576, %eax
	cmove	%rax, %rsi
	cmpq	%rdx, %rsi
	jnb	.L27
	.p2align 3
	.p2align 4
	.p2align 3
.L17:
	addq	%rsi, %rsi
	cmpq	%rdx, %rsi
	jb	.L17
.L27:
	movq	%rsi, arena_cap(%rip)
	movq	%rdx, 8(%rsp)
	movq	%rcx, (%rsp)
	call	realloc@PLT
	movq	%rax, arena(%rip)
	testq	%rax, %rax
	je	.L22
	movq	(%rsp), %rcx
	movq	8(%rsp), %rdx
	leaq	(%rax,%rcx), %rax
	movq	%rdx, arena_n(%rip)
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L24:
	movq	%rdx, arena_n(%rip)
	leaq	(%rdi,%rcx), %rax
	ret
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	aalloc.cold, @function
aalloc.cold:
.LFSB25:
.L22:
	.cfi_def_cfa_offset 32
	call	abort@PLT
	.cfi_endproc
.LFE25:
	.text
	.size	aalloc, .-aalloc
	.section	.text.unlikely
	.size	aalloc.cold, .-aalloc.cold
.LCOLDE0:
	.text
.LHOTE0:
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC1:
	.string	"lyn 1.4.0-wave1\n  lyn <file> | --check | --fmt | --compile in -o out | --vm out | --version\n"
	.text
	.p2align 4
	.type	usage, @function
usage:
.LFB88:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movl	$92, %edx
	movl	$1, %esi
	movq	stderr(%rip), %rcx
	leaq	.LC1(%rip), %rdi
	call	fwrite@PLT
	movl	$2, %edi
	call	exit@PLT
	.cfi_endproc
.LFE88:
	.size	usage, .-usage
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC2:
	.string	"%s.%s"
	.text
	.p2align 4
	.type	find_fn, @function
find_fn:
.LFB43:
	.cfi_startproc
	subq	$312, %rsp
	.cfi_def_cfa_offset 320
	movq	%rbx, 280(%rsp)
	movq	%fs:40, %rax
	movq	%rax, 264(%rsp)
	xorl	%eax, %eax
	movl	nfns(%rip), %eax
	testl	%eax, %eax
	.cfi_offset 3, -40
	jle	.L31
	movq	%rbp, 288(%rsp)
	.cfi_offset 6, -32
	movq	fns(%rip), %rbp
	movq	%r12, 296(%rsp)
	.cfi_offset 12, -24
	movq	%rdi, %r12
	movq	%r13, 304(%rsp)
	.cfi_offset 13, -16
	xorl	%r13d, %r13d
	jmp	.L35
	.p2align 4,,10
	.p2align 3
.L45:
	movq	8(%rbx), %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L43
	addq	$1, %r13
	cmpl	%r13d, nfns(%rip)
	jle	.L44
.L35:
	leaq	0(%r13,%r13,2), %rbx
	movl	$256, %esi
	movq	%rsp, %rdi
	xorl	%eax, %eax
	salq	$5, %rbx
	leaq	.LC2(%rip), %rdx
	addq	%rbx, %rbp
	movq	0(%rbp), %rcx
	movq	8(%rbp), %r8
	call	snprintf@PLT
	movq	%r12, %rsi
	movq	%rsp, %rdi
	call	strcmp@PLT
	movq	fns(%rip), %rbp
	addq	%rbp, %rbx
	testl	%eax, %eax
	jne	.L45
.L43:
	movq	288(%rsp), %rbp
	.cfi_restore 6
	movq	296(%rsp), %r12
	.cfi_restore 12
	movq	304(%rsp), %r13
	.cfi_restore 13
.L30:
	movq	264(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L46
	movq	%rbx, %rax
	movq	280(%rsp), %rbx
	addq	$312, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L44:
	.cfi_def_cfa_offset 320
	.cfi_offset 6, -32
	.cfi_offset 12, -24
	.cfi_offset 13, -16
	movq	288(%rsp), %rbp
	.cfi_restore 6
	movq	296(%rsp), %r12
	.cfi_restore 12
	movq	304(%rsp), %r13
	.cfi_restore 13
.L31:
	xorl	%ebx, %ebx
	jmp	.L30
.L46:
	movq	%rbp, 288(%rsp)
	movq	%r12, 296(%rsp)
	movq	%r13, 304(%rsp)
	.cfi_offset 6, -32
	.cfi_offset 12, -24
	.cfi_offset 13, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE43:
	.size	find_fn, .-find_fn
	.section	.rodata.str1.1
.LC3:
	.string	"lyn: "
	.text
	.p2align 4
	.type	die, @function
die:
.LFB29:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %rbx
	subq	$208, %rsp
	.cfi_def_cfa_offset 224
	movq	%rsi, 40(%rsp)
	movq	%rdx, 48(%rsp)
	movq	%rcx, 56(%rsp)
	movq	%r8, 64(%rsp)
	movq	%r9, 72(%rsp)
	testb	%al, %al
	je	.L48
	movaps	%xmm0, 80(%rsp)
	movaps	%xmm1, 96(%rsp)
	movaps	%xmm2, 112(%rsp)
	movaps	%xmm3, 128(%rsp)
	movaps	%xmm4, 144(%rsp)
	movaps	%xmm5, 160(%rsp)
	movaps	%xmm6, 176(%rsp)
	movaps	%xmm7, 192(%rsp)
.L48:
	movq	%fs:40, %rax
	movq	%rax, 24(%rsp)
	xorl	%eax, %eax
	movl	$5, %edx
	movl	$1, %esi
	movq	stderr(%rip), %rcx
	leaq	224(%rsp), %rax
	leaq	.LC3(%rip), %rdi
	movl	$8, (%rsp)
	movq	%rax, 8(%rsp)
	leaq	32(%rsp), %rax
	movl	$48, 4(%rsp)
	movq	%rax, 16(%rsp)
	call	fwrite@PLT
	movq	stderr(%rip), %rdi
	movq	%rsp, %rdx
	movq	%rbx, %rsi
	call	vfprintf@PLT
	movq	stderr(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	movl	$1, %edi
	call	exit@PLT
	.cfi_endproc
.LFE29:
	.size	die, .-die
	.section	.rodata.str1.1
.LC4:
	.string	"check: bin Int"
.LC5:
	.string	"print"
.LC6:
	.string	"check: print needs / io"
.LC7:
	.string	"str_concat"
.LC8:
	.string	"str_len"
.LC9:
	.string	"abs"
.LC10:
	.string	"list_sum"
.LC11:
	.string	"wire_out"
.LC12:
	.string	"list_rev"
	.text
	.p2align 4
	.type	check_expr, @function
check_expr:
.LFB62:
	.cfi_startproc
	cmpl	$8, (%rdi)
	ja	.L115
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movl	(%rdi), %eax
	leaq	.L54(%rip), %rdx
	movq	%rbx, 16(%rsp)
	.cfi_offset 3, -32
	movq	%rdi, %rbx
	movslq	(%rdx,%rax,4), %rax
	movq	%rbp, 24(%rsp)
	.cfi_offset 6, -24
	movq	%rsi, %rbp
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L54:
	.long	.L62-.L54
	.long	.L61-.L54
	.long	.L60-.L54
	.long	.L59-.L54
	.long	.L58-.L54
	.long	.L57-.L54
	.long	.L56-.L54
	.long	.L55-.L54
	.long	.L120-.L54
	.text
	.p2align 4,,10
	.p2align 3
.L57:
	movq	48(%rdi), %rdi
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	call	check_expr
.L120:
	movl	$3, 4(%rbx)
	movl	$3, %eax
.L51:
	movq	16(%rsp), %rbx
	movq	24(%rsp), %rbp
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_restore 3
	.cfi_restore 6
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L55:
	.cfi_restore_state
	movl	80(%rdi), %ecx
	xorl	%edx, %edx
	testl	%ecx, %ecx
	jle	.L64
.L63:
	movq	72(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 80(%rbx)
	jg	.L63
.L64:
	movl	$5, 4(%rbx)
	movq	24(%rsp), %rbp
	movl	$5, %eax
	movq	16(%rsp), %rbx
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_restore 3
	.cfi_restore 6
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L62:
	.cfi_restore_state
	movl	$1, 4(%rdi)
.L67:
	movq	16(%rsp), %rbx
	movq	24(%rsp), %rbp
	movl	$1, %eax
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_restore 3
	.cfi_restore 6
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L59:
	.cfi_restore_state
	movl	40(%rdi), %eax
	movq	%r14, 32(%rsp)
	xorl	%edx, %edx
	testl	%eax, %eax
	.cfi_offset 14, -16
	jle	.L66
.L65:
	movq	32(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 40(%rbx)
	jg	.L65
.L66:
	movq	24(%rbx), %rax
	leaq	.LC5(%rip), %rsi
	movq	%rax, %rdi
	movq	%rax, %r14
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L75
	testq	%rbp, %rbp
	je	.L76
	cmpb	$0, 40(%rbp)
	je	.L121
.L76:
	movl	$0, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_restore 14
	xorl	%eax, %eax
.L122:
	movq	16(%rsp), %rbx
	movq	24(%rsp), %rbp
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_restore 3
	.cfi_restore 6
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L58:
	.cfi_restore_state
	movq	48(%rdi), %rdi
	movq	%r14, 32(%rsp)
	.cfi_offset 14, -16
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	movl	%eax, %r14d
	call	check_expr
	cmpl	$1, %r14d
	je	.L82
	cmpl	$6, %r14d
	jne	.L72
.L82:
	cmpl	$1, %eax
	je	.L74
	cmpl	$6, %eax
	je	.L74
.L72:
	leaq	.LC4(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L56:
	.cfi_restore 14
	movl	$0, 4(%rdi)
	xorl	%eax, %eax
	jmp	.L122
	.p2align 4,,10
	.p2align 3
.L61:
	movl	$2, 4(%rdi)
.L68:
	movq	16(%rsp), %rbx
	movq	24(%rsp), %rbp
	movl	$2, %eax
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_restore 3
	.cfi_restore 6
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L60:
	.cfi_restore_state
	movl	$6, 4(%rdi)
.L52:
	movq	16(%rsp), %rbx
	movq	24(%rsp), %rbp
	movl	$6, %eax
	addq	$40, %rsp
	.cfi_restore 3
	.cfi_restore 6
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L74:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	movl	$1, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L67
	.p2align 4,,10
	.p2align 3
.L75:
	.cfi_restore_state
	leaq	.LC7(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L78
	leaq	.LC8(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L74
	leaq	.LC9(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L74
	leaq	.LC10(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L74
	leaq	.LC11(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L78
	leaq	.LC12(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L119
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L79
	movq	24(%rbx), %rdi
	call	find_fn
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	36(%rax), %eax
	movl	%eax, 4(%rbx)
	jmp	.L51
	.p2align 4,,10
	.p2align 3
.L78:
	.cfi_restore_state
	movl	$2, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L68
.L119:
	.cfi_restore_state
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L64
.L79:
	.cfi_restore_state
	movl	$6, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L52
.L121:
	.cfi_restore_state
	leaq	.LC6(%rip), %rdi
	call	die
.L115:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 14
	movl	$6, %eax
	ret
	.cfi_endproc
.LFE62:
	.size	check_expr, .-check_expr
	.p2align 4
	.type	check_stmts, @function
check_stmts:
.LFB63:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L155
	pushq	%r13
	.cfi_def_cfa_offset 16
	.cfi_offset 13, -16
	movl	%esi, %esi
	pushq	%r12
	.cfi_def_cfa_offset 24
	.cfi_offset 12, -24
	salq	$7, %rsi
	movq	%rdx, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 32
	.cfi_offset 6, -32
	leaq	(%rdi,%rsi), %r13
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset 3, -40
	movq	%rdi, %rbx
	subq	$8, %rsp
	.cfi_def_cfa_offset 48
.L133:
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L125
	movq	%r12, %rsi
	call	check_expr
.L125:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L126
	movq	%r12, %rsi
	call	check_expr
.L126:
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L127
	movq	%r12, %rsi
	call	check_expr
.L127:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L128
	movl	40(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L128:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L129
	movl	56(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L129:
	movq	64(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L130
	movl	72(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L130:
	movl	104(%rbx), %eax
	testl	%eax, %eax
	jle	.L131
	xorl	%ebp, %ebp
.L132:
	movq	96(%rbx), %rax
	movq	%r12, %rdx
	movl	(%rax,%rbp,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	addq	$1, %rbp
	call	check_stmts
	cmpl	%ebp, 104(%rbx)
	jg	.L132
.L131:
	subq	$-128, %rbx
	cmpq	%r13, %rbx
	jne	.L133
	addq	$8, %rsp
	.cfi_def_cfa_offset 40
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%rbp
	.cfi_def_cfa_offset 24
	popq	%r12
	.cfi_def_cfa_offset 16
	popq	%r13
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L155:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	ret
	.cfi_endproc
.LFE63:
	.size	check_stmts, .-check_stmts
	.p2align 4
	.type	match_id, @function
match_id:
.LFB39:
	.cfi_startproc
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	toks(%rip), %rax
	cmpl	$1, (%rax)
	je	.L159
.L166:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L159:
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	.L166
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movq	%rdi, %rsi
	movq	%rax, %rdi
	movl	%edx, 12(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L169
	xorl	%eax, %eax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L169:
	.cfi_restore_state
	movl	12(%rsp), %edx
	movl	$1, %eax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE39:
	.size	match_id, .-match_id
	.section	.rodata.str1.1
.LC13:
	.string	"."
.LC14:
	.string	"LYN_ROOT"
.LC15:
	.string	"HOME"
	.text
	.p2align 4
	.type	lyn_root, @function
lyn_root:
.LFB57:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	leaq	.LC14(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L171
	cmpb	$0, (%rax)
	jne	.L170
.L171:
	leaq	.LC15(%rip), %rdi
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	call	getenv@PLT
	testq	%rax, %rax
	je	.L174
	leaq	.LC15(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	14(%rax), %rdi
.L173:
	call	aalloc
	movq	%rbp, %rsi
	movq	%rax, %rdi
	movq	%rax, %rbx
	call	stpcpy@PLT
	movabsq	$31095752997696611, %rdx
	movabsq	$8386658438904696879, %rcx
	movq	%rcx, (%rax)
	movq	%rdx, 6(%rax)
	subq	%rbx, %rax
	leaq	14(%rax), %rbp
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	movq	16(%rsp), %rbp
	.cfi_restore 6
	movq	8(%rsp), %rbx
	.cfi_restore 3
	movq	%rax, %rdi
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	jmp	memcpy@PLT
	.p2align 4,,10
	.p2align 3
.L170:
	.cfi_def_cfa_offset 32
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L174:
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	movl	$15, %edi
	leaq	.LC13(%rip), %rbp
	jmp	.L173
	.cfi_endproc
.LFE57:
	.size	lyn_root, .-lyn_root
	.section	.rodata.str1.1
.LC16:
	.string	"rb"
.LC17:
	.string	"open"
.LC18:
	.string	"bad bc"
.LC19:
	.string	"%lld\n"
.LC20:
	.string	"vm op %u"
	.text
	.p2align 4
	.type	bc_run, @function
bc_run:
.LFB83:
	.cfi_startproc
	subq	$10360, %rsp
	.cfi_def_cfa_offset 10368
	movq	%fs:40, %rsi
	movq	%rsi, 10296(%rsp)
	leaq	.LC16(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L217
	leaq	10288(%rsp), %rdi
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	movq	%r13, 10336(%rsp)
	.cfi_offset 13, -32
	movq	%rax, %r13
	call	fread@PLT
	movq	%rbx, 10312(%rsp)
	movabsq	$3544385972173953356, %rax
	cmpq	%rax, 10288(%rsp)
	movq	%rbp, 10320(%rsp)
	movq	%r12, 10328(%rsp)
	movq	%r14, 10344(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	jne	.L218
	leaq	40(%rsp), %rdi
	movq	%r13, %rcx
	movl	$1, %edx
	movl	$4, %esi
	call	fread@PLT
	movl	40(%rsp), %edi
	movl	$8, %esi
	leaq	44(%rsp), %r14
	movq	%rdi, %rbx
	call	calloc@PLT
	movq	%rax, %r12
	testl	%ebx, %ebx
	je	.L182
	xorl	%ebp, %ebp
	leaq	44(%rsp), %r14
	.p2align 4
	.p2align 3
.L183:
	movq	%r13, %rcx
	movl	$1, %edx
	movl	$4, %esi
	movq	%r14, %rdi
	call	fread@PLT
	movl	44(%rsp), %ebx
	movl	$1, %edi
	leal	1(%rbx), %esi
	call	calloc@PLT
	movl	%ebx, %edx
	movq	%r13, %rcx
	movl	$1, %esi
	movq	%rax, (%r12,%rbp,8)
	movq	%rax, %rdi
	addq	$1, %rbp
	call	fread@PLT
	cmpl	40(%rsp), %ebp
	jb	.L183
.L182:
	movq	%r13, %rcx
	movl	$1, %edx
	movl	$4, %esi
	movq	%r14, %rdi
	call	fread@PLT
	movl	44(%rsp), %ebp
	movq	%rbp, %rdi
	call	malloc@PLT
	movq	%r13, %rcx
	movq	%rbp, %rdx
	movl	$1, %esi
	movq	%rax, %rdi
	movq	%rax, %rbx
	call	fread@PLT
	movq	%r13, %rdi
	call	fclose@PLT
	movl	44(%rsp), %r13d
	addq	%rbx, %r13
	cmpq	%r13, %rbx
	jnb	.L179
	movq	%r15, 10352(%rsp)
	xorl	%r14d, %r14d
	leaq	.L187(%rip), %rbp
	.cfi_offset 15, -16
	.p2align 4
	.p2align 3
.L200:
	movzbl	(%rbx), %edx
	leaq	1(%rbx), %r15
	cmpb	$8, %dl
	ja	.L185
	movzbl	%dl, %eax
	movslq	0(%rbp,%rax,4), %rax
	addq	%rbp, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L187:
	.long	.L216-.L187
	.long	.L202-.L187
	.long	.L203-.L187
	.long	.L189-.L187
	.long	.L189-.L187
	.long	.L189-.L187
	.long	.L189-.L187
	.long	.L188-.L187
	.long	.L186-.L187
	.text
	.p2align 4,,10
	.p2align 3
.L189:
	leal	-1(%r14), %esi
	subl	$2, %r14d
	movslq	%esi, %rax
	movslq	%r14d, %r14
	leaq	(%rax,%rax,4), %rax
	movq	56(%rsp,%rax,8), %rcx
	leaq	(%r14,%r14,4), %rax
	movq	56(%rsp,%rax,8), %rax
	cmpb	$3, %dl
	je	.L219
	cmpb	$4, %dl
	jne	.L220
	subq	%rcx, %rax
	movq	%rax, %rcx
.L194:
	leaq	(%r14,%r14,4), %rax
	pxor	%xmm0, %xmm0
	movq	%r15, %rbx
	movl	%esi, %r14d
	movl	$1, 48(%rsp,%rax,8)
	movq	%rcx, 56(%rsp,%rax,8)
	movl	$0, 80(%rsp,%rax,8)
	movups	%xmm0, 64(%rsp,%rax,8)
	cmpq	%r13, %rbx
	jb	.L200
	.p2align 4
	.p2align 3
.L216:
	movq	10352(%rsp), %r15
	.cfi_restore 15
.L179:
	movq	10296(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L221
	movq	10312(%rsp), %rbx
	.cfi_restore 3
	movq	10320(%rsp), %rbp
	.cfi_restore 6
	movq	10328(%rsp), %r12
	.cfi_restore 12
	movq	10336(%rsp), %r13
	.cfi_restore 13
	movq	10344(%rsp), %r14
	.cfi_restore 14
	addq	$10360, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L186:
	.cfi_def_cfa_offset 10368
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	-1(%r14), %ecx
	subl	$2, %r14d
	movslq	%r14d, %r14
	movslq	%ecx, %rax
	movl	%ecx, 28(%rsp)
	leaq	(%r14,%r14,4), %rdx
	leaq	(%rax,%rax,4), %rax
	movq	64(%rsp,%rdx,8), %rsi
	movq	64(%rsp,%rax,8), %rbx
	movq	%rdx, 16(%rsp)
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	movq	%rbx, %rdi
	movq	%rax, %r14
	call	strlen@PLT
	leaq	1(%r14,%rax), %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rax, %r14
	call	stpcpy@PLT
	movq	%rbx, %rsi
	movq	%r15, %rbx
	movq	%rax, %rdi
	call	strcpy@PLT
	movq	16(%rsp), %rdx
	movl	$2, 48(%rsp,%rdx,8)
	movq	$0, 56(%rsp,%rdx,8)
	movq	$0, 72(%rsp,%rdx,8)
	movl	$0, 80(%rsp,%rdx,8)
	movq	%r14, 64(%rsp,%rdx,8)
	movl	28(%rsp), %r14d
.L192:
	cmpq	%r13, %rbx
	jb	.L200
	jmp	.L216
	.p2align 4,,10
	.p2align 3
.L188:
	subl	$1, %r14d
	movslq	%r14d, %rax
	leaq	(%rax,%rax,4), %rdx
	imulq	$40, %rax, %rax
	cmpl	$2, 48(%rsp,%rdx,8)
	je	.L222
	movq	56(%rsp,%rax), %rsi
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L199:
	movq	%r15, %rbx
	jmp	.L192
.L203:
	xorl	%eax, %eax
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L190:
	movzbl	1(%rbx,%rax), %edx
	leal	0(,%rax,8), %ecx
	addq	$1, %rax
	salq	%cl, %rdx
	orq	%rdx, %rsi
	cmpq	$8, %rax
	jne	.L190
	movslq	%r14d, %rax
	movq	(%r12,%rsi,8), %rdx
	addq	$9, %rbx
	addl	$1, %r14d
	leaq	(%rax,%rax,4), %rax
	movl	$2, 48(%rsp,%rax,8)
	movq	$0, 56(%rsp,%rax,8)
	movq	%rdx, 64(%rsp,%rax,8)
	movq	$0, 72(%rsp,%rax,8)
	movl	$0, 80(%rsp,%rax,8)
	jmp	.L192
.L202:
	xorl	%eax, %eax
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L191:
	movzbl	1(%rbx,%rax), %edx
	leal	0(,%rax,8), %ecx
	addq	$1, %rax
	salq	%cl, %rdx
	orq	%rdx, %rsi
	cmpq	$8, %rax
	jne	.L191
	movslq	%r14d, %rax
	pxor	%xmm0, %xmm0
	addq	$9, %rbx
	addl	$1, %r14d
	leaq	(%rax,%rax,4), %rax
	movl	$1, 48(%rsp,%rax,8)
	movq	%rsi, 56(%rsp,%rax,8)
	movl	$0, 80(%rsp,%rax,8)
	movups	%xmm0, 64(%rsp,%rax,8)
	jmp	.L192
.L220:
	cmpb	$5, %dl
	je	.L223
	testq	%rcx, %rcx
	je	.L194
	cqto
	idivq	%rcx
	movq	%rax, %rcx
	jmp	.L194
.L223:
	imulq	%rax, %rcx
	jmp	.L194
.L219:
	addq	%rax, %rcx
	jmp	.L194
.L222:
	movq	64(%rsp,%rax), %rdi
	call	puts@PLT
	jmp	.L199
.L185:
	movzbl	%dl, %esi
	leaq	.LC20(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L217:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC17(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 10312(%rsp)
	movq	%rbp, 10320(%rsp)
	movq	%r12, 10328(%rsp)
	movq	%r13, 10336(%rsp)
	movq	%r14, 10344(%rsp)
	movq	%r15, 10352(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L221:
	.cfi_restore 15
	movq	%r15, 10352(%rsp)
	.cfi_remember_state
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L218:
	.cfi_restore_state
	leaq	.LC18(%rip), %rdi
	xorl	%eax, %eax
	movq	%r15, 10352(%rsp)
	.cfi_offset 15, -16
	call	die
	.cfi_endproc
.LFE83:
	.size	bc_run, .-bc_run
	.section	.rodata.str1.1
.LC21:
	.string	"line %d: unterminated string"
.LC22:
	.string	"line %d: bad char '%c'"
	.text
	.p2align 4
	.type	lex_all, @function
lex_all:
.LFB33:
	.cfi_startproc
	subq	$120, %rsp
	.cfi_def_cfa_offset 128
	movl	$1, line_no(%rip)
	movq	%rbp, 80(%rsp)
	.cfi_offset 6, -48
	movq	src_i(%rip), %rbp
	movq	%r14, 104(%rsp)
	.cfi_offset 14, -24
	movq	src_n(%rip), %r14
	movl	$0, tok_n(%rip)
	cmpq	%r14, %rbp
	jnb	.L325
	movq	%r15, 112(%rsp)
	.cfi_offset 15, -16
	movq	src(%rip), %r15
	movq	%rbx, 72(%rsp)
	movq	%r12, 88(%rsp)
	movq	%r13, 96(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	movl	$1, 12(%rsp)
	jmp	.L226
	.p2align 4,,10
	.p2align 3
.L384:
	movl	$8388627, %edx
	movsbl	%cl, %ebx
	btq	%rax, %rdx
	jnc	.L230
	movq	%r13, src_i(%rip)
	movq	%r13, %rbp
	cmpb	$10, %cl
	je	.L383
.L227:
	cmpq	%r14, %rbp
	jnb	.L374
.L226:
	leaq	(%r15,%rbp), %r12
	leaq	1(%rbp), %r13
	movzbl	(%r12), %ecx
	leal	-9(%rcx), %eax
	cmpb	$23, %al
	jbe	.L384
	movzbl	%cl, %ebx
	cmpb	$47, %cl
	jne	.L230
	cmpq	%r14, %r13
	jnb	.L230
	cmpb	$47, (%r15,%r13)
	je	.L385
.L230:
	movb	%cl, 16(%rsp)
	movq	%r13, src_i(%rip)
	call	__ctype_b_loc@PLT
	movq	(%rax), %r9
	movzbl	16(%rsp), %eax
	movzwl	(%r9,%rax,2), %edi
	movq	%rax, %rcx
	movl	%edi, %edx
	shrw	$10, %dx
	andl	$1, %edx
	cmpl	$95, %ebx
	sete	%al
	orb	%al, %dl
	jne	.L386
	testw	$2048, %di
	jne	.L387
	cmpl	$34, %ebx
	je	.L388
	cmpl	$58, %ebx
	je	.L389
	cmpl	$61, %ebx
	je	.L390
	cmpl	$33, %ebx
	je	.L391
	cmpl	$60, %ebx
	je	.L392
	cmpl	$62, %ebx
	je	.L393
	cmpl	$45, %ebx
	jne	.L295
	cmpq	%r14, %r13
	jnb	.L296
	cmpb	$62, (%r15,%r13)
	je	.L297
.L296:
	movl	$31, %eax
	jmp	.L286
	.p2align 4,,10
	.p2align 3
.L386:
	movl	12(%rsp), %r11d
	movq	%r13, %rax
	xorl	%ebx, %ebx
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L237:
	cmpq	%r14, %rax
	jnb	.L394
.L240:
	movzbl	(%r15,%rax), %edi
	movq	%rdi, %rcx
	testb	$8, (%r9,%rdi,2)
	jne	.L244
	cmpb	$95, %dil
	jne	.L380
	addq	$1, %rax
	movl	%edx, %r10d
	cmpq	%r14, %rax
	jb	.L240
.L394:
	testb	$8, -2(%r9)
	jne	.L237
.L380:
	testb	%bl, %bl
	je	.L246
	movl	%r11d, line_no(%rip)
.L246:
	testb	%r10b, %r10b
	je	.L243
	movq	%rax, src_i(%rip)
	movq	%rax, %r13
.L243:
	subq	%rbp, %rax
	movl	$1, 32(%rsp)
	movq	%r13, %rbp
	leaq	1(%rax), %rdi
	movq	%rax, %rbx
	call	aalloc
	movq	%rbx, %rdx
	movq	%r12, %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	subq	$32, %rsp
	.cfi_def_cfa_offset 160
	movq	$0, 80(%rsp)
	movb	$0, (%rax,%rbx)
	movq	%rax, 72(%rsp)
	movl	44(%rsp), %eax
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	movl	line_no(%rip), %eax
	movl	%eax, 44(%rsp)
	addq	$32, %rsp
	.cfi_def_cfa_offset 128
	cmpq	%r14, %rbp
	jb	.L226
.L374:
	movq	72(%rsp), %rbx
	.cfi_restore 3
	movq	88(%rsp), %r12
	.cfi_restore 12
	movq	96(%rsp), %r13
	.cfi_restore 13
	movq	112(%rsp), %r15
	.cfi_restore 15
.L225:
	movl	12(%rsp), %eax
	subq	$32, %rsp
	.cfi_def_cfa_offset 160
	movl	$0, 64(%rsp)
	movq	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	movq	112(%rsp), %rbp
	movq	136(%rsp), %r14
	addq	$152, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L244:
	.cfi_def_cfa_offset 128
	.cfi_offset 3, -56
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 15, -16
	addq	$1, %rax
	leal	1(%r11), %edi
	cmpb	$10, %cl
	movl	%edx, %r10d
	cmove	%edi, %r11d
	cmove	%edx, %ebx
	jmp	.L237
	.p2align 4,,10
	.p2align 3
.L389:
	cmpq	%r14, %r13
	jnb	.L282
	cmpb	$61, (%r15,%r13)
	je	.L395
.L282:
	movl	$11, %eax
.L286:
	movl	%eax, 32(%rsp)
	movl	12(%rsp), %eax
	subq	$32, %rsp
	.cfi_def_cfa_offset 160
	movq	%r13, %rbp
	movq	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	addq	$32, %rsp
	.cfi_def_cfa_offset 128
	jmp	.L227
	.p2align 4,,10
	.p2align 3
.L390:
	cmpq	%r14, %r13
	jnb	.L284
	cmpb	$61, (%r15,%r13)
	je	.L285
.L324:
	movl	$27, %eax
	jmp	.L286
	.p2align 4,,10
	.p2align 3
.L387:
	subl	$48, %ebx
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	movq	%r13, %rbp
	movslq	%ebx, %rbx
	jmp	.L250
	.p2align 4,,10
	.p2align 3
.L397:
	subl	$48, %ebx
	movl	$1, %edx
	movslq	%ebx, %rbx
.L252:
	addq	%rdi, %rbx
.L250:
	cmpq	%r14, %rbp
	jnb	.L396
	movzbl	(%r15,%rbp), %edi
	movq	%rdi, %rax
	testb	$8, 1(%r9,%rdi,2)
	je	.L382
	leaq	(%rbx,%rbx,4), %rdi
	addq	$1, %rbp
	movzbl	%al, %ebx
	addq	%rdi, %rdi
	cmpb	$10, %al
	jne	.L397
	addl	$1, %ecx
	movl	$1, %esi
	movl	$1, %edx
	movq	$-38, %rbx
	jmp	.L252
	.p2align 4,,10
	.p2align 3
.L382:
	testb	%sil, %sil
	je	.L255
	movl	%ecx, line_no(%rip)
.L255:
	testb	%dl, %dl
	je	.L398
	movq	%rbp, src_i(%rip)
.L257:
	movl	$2, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rbx, 48(%rsp)
.L375:
	movl	12(%rsp), %eax
	subq	$32, %rsp
	.cfi_def_cfa_offset 160
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	movl	line_no(%rip), %eax
	movl	%eax, 44(%rsp)
	addq	$32, %rsp
	.cfi_def_cfa_offset 128
	jmp	.L227
	.p2align 4,,10
	.p2align 3
.L383:
	addl	$1, 12(%rsp)
	movl	12(%rsp), %eax
	movl	%eax, line_no(%rip)
	jmp	.L227
	.p2align 4,,10
	.p2align 3
.L388:
	cmpq	%r14, %r13
	jnb	.L264
	movl	12(%rsp), %esi
	movq	%r13, %rbx
	movl	$1, %edi
	jmp	.L263
	.p2align 4,,10
	.p2align 3
.L265:
	cmpb	$10, %al
	leal	1(%rsi), %ecx
	movq	%rbp, %rbx
	cmove	%ecx, %esi
	cmove	%edi, %edx
.L268:
	cmpq	%r14, %rbx
	jnb	.L399
.L263:
	leaq	(%r15,%rbx), %rcx
	leaq	1(%rbx), %rbp
	movzbl	(%rcx), %eax
	cmpb	$34, %al
	je	.L400
	cmpb	$92, %al
	jne	.L265
	cmpq	%r14, %rbp
	jnb	.L401
	addq	$2, %rbx
	cmpb	$10, (%r15,%rbp)
	jne	.L268
	addl	$1, %esi
	movl	$1, %edx
	cmpq	%r14, %rbx
	jb	.L263
.L399:
	testb	%dl, %dl
	je	.L274
	movl	%esi, line_no(%rip)
.L274:
	movq	%rbx, src_i(%rip)
.L264:
	movl	12(%rsp), %esi
	leaq	.LC21(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L400:
	testb	%dl, %dl
	je	.L271
	movl	%esi, line_no(%rip)
.L271:
	subq	%r13, %rbx
	leaq	(%r15,%r13), %rsi
	movq	%rcx, 24(%rsp)
	leaq	1(%rbx), %rdi
	movq	%rsi, 16(%rsp)
	call	aalloc
	movq	16(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rax, %rdi
	movq	%rax, %r13
	call	memcpy@PLT
	movq	24(%rsp), %rcx
	movb	$0, 0(%r13,%rbx)
	movq	%rbp, src_i(%rip)
	cmpb	$10, (%rcx)
	je	.L402
.L273:
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	aalloc
	movq	%rax, %r9
	movzbl	0(%r13), %eax
	testb	%al, %al
	je	.L333
	movl	$1, %edx
	xorl	%edi, %edi
	movl	$9, %r11d
	jmp	.L280
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L276:
	movb	%al, -1(%r9,%rdx)
	movzbl	(%rsi), %eax
	movq	%rcx, %rdi
	testb	%al, %al
	je	.L403
.L336:
	addq	$1, %rdx
.L280:
	leaq	1(%rdi), %rcx
	leaq	0(%r13,%rcx), %rsi
	cmpb	$92, %al
	jne	.L276
	movzbl	(%rsi), %r10d
	testb	%r10b, %r10b
	je	.L276
	movl	$10, %eax
	cmpb	$110, %r10b
	je	.L279
	cmpb	$116, %r10b
	movl	%r10d, %eax
	cmove	%r11d, %eax
.L279:
	addq	$2, %rdi
	movb	%al, -1(%r9,%rdx)
	leaq	0(%r13,%rdi), %rsi
	movzbl	(%rsi), %eax
	testb	%al, %al
	jne	.L336
	.p2align 4
	.p2align 3
.L403:
	addq	%r9, %rdx
.L275:
	movb	$0, (%rdx)
	movl	$3, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L375
.L284:
	subl	$33, %ecx
	cmpb	$93, %cl
	ja	.L299
	leaq	.L301(%rip), %rsi
	movzbl	%cl, %ecx
	movslq	(%rsi,%rcx,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L301:
	.long	.L288-.L301
	.long	.L299-.L301
	.long	.L322-.L301
	.long	.L299-.L301
	.long	.L321-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L320-.L301
	.long	.L319-.L301
	.long	.L318-.L301
	.long	.L317-.L301
	.long	.L316-.L301
	.long	.L296-.L301
	.long	.L314-.L301
	.long	.L313-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L282-.L301
	.long	.L311-.L301
	.long	.L290-.L301
	.long	.L324-.L301
	.long	.L293-.L301
	.long	.L307-.L301
	.long	.L306-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L305-.L301
	.long	.L299-.L301
	.long	.L304-.L301
	.long	.L303-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L299-.L301
	.long	.L337-.L301
	.long	.L299-.L301
	.long	.L302-.L301
	.long	.L300-.L301
	.text
	.p2align 4,,10
	.p2align 3
.L391:
	cmpq	%r14, %r13
	jnb	.L284
	cmpb	$61, (%r15,%r13)
	je	.L404
.L288:
	movl	$34, %eax
	jmp	.L286
	.p2align 4,,10
	.p2align 3
.L392:
	cmpq	%r14, %r13
	jnb	.L290
	cmpb	$61, (%r15,%r13)
	je	.L291
.L290:
	movl	$21, %eax
	jmp	.L286
.L393:
	cmpq	%r14, %r13
	jnb	.L293
	cmpb	$61, (%r15,%r13)
	je	.L294
.L293:
	movl	$20, %eax
	jmp	.L286
.L316:
	movl	$10, %eax
	jmp	.L286
.L313:
	movl	$33, %eax
	jmp	.L286
.L314:
	movl	$13, %eax
	jmp	.L286
.L317:
	movl	$30, %eax
	jmp	.L286
.L318:
	movl	$32, %eax
	jmp	.L286
.L321:
	movl	$18, %eax
	jmp	.L286
.L322:
	movl	$15, %eax
	jmp	.L286
.L311:
	movl	$12, %eax
	jmp	.L286
.L307:
	movl	$16, %eax
	jmp	.L286
.L300:
	movl	$19, %eax
	jmp	.L286
.L302:
	movl	$7, %eax
	jmp	.L286
.L303:
	movl	$17, %eax
	jmp	.L286
.L304:
	movl	$9, %eax
	jmp	.L286
.L305:
	movl	$8, %eax
	jmp	.L286
.L306:
	movl	$14, %eax
	jmp	.L286
.L404:
	addq	$2, %rbp
	movl	$24, 32(%rsp)
	movq	%rbp, src_i(%rip)
	.p2align 4
	.p2align 3
.L376:
	movl	12(%rsp), %eax
	subq	$32, %rsp
	.cfi_def_cfa_offset 160
	movq	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	addq	$32, %rsp
	.cfi_def_cfa_offset 128
	jmp	.L227
.L291:
	addq	$2, %rbp
	movl	$25, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L376
.L294:
	addq	$2, %rbp
	movl	$26, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L376
.L398:
	movq	%r13, %rbp
	jmp	.L257
.L297:
	addq	$2, %rbp
	movl	$29, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L376
.L295:
	cmpl	$38, %ebx
	jne	.L298
	cmpq	%r14, %r13
	jnb	.L299
	cmpb	$38, (%r15,%r13)
	je	.L405
.L299:
	movl	12(%rsp), %esi
	movl	%ebx, %edx
	leaq	.LC22(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L298:
	cmpl	$124, %ebx
	jne	.L284
	cmpq	%r14, %r13
	jnb	.L299
	cmpb	$124, (%r15,%r13)
	jne	.L299
	addq	$2, %rbp
	movl	$36, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L376
.L385:
	movq	src_i(%rip), %rcx
	cmpq	%r14, %rcx
	jnb	.L374
	movq	%rcx, %rax
	xorl	%edx, %edx
	jmp	.L233
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L235:
	addq	$1, %rax
	movl	$1, %edx
	cmpq	%rax, %r14
	je	.L406
	movq	%rax, %rbp
.L233:
	cmpb	$10, (%r15,%rax)
	jne	.L235
	testb	%dl, %dl
	je	.L338
	movq	%rbp, src_i(%rip)
	jmp	.L227
.L402:
	addl	$1, line_no(%rip)
	jmp	.L273
.L396:
	testb	$8, -1(%r9)
	je	.L382
	leaq	(%rbx,%rbx,4), %rdi
	movq	$-49, %rbx
	addq	%rdi, %rdi
	jmp	.L252
.L395:
	addq	$2, %rbp
	movl	$28, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L376
.L285:
	addq	$2, %rbp
	movl	$23, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L376
.L405:
	addq	$2, %rbp
	movl	$35, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L376
.L338:
	movq	%rcx, %rbp
	jmp	.L227
.L333:
	movq	%r9, %rdx
	jmp	.L275
.L406:
	movq	%r14, src_i(%rip)
	movq	72(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	movq	88(%rsp), %r12
	.cfi_restore 12
	movq	96(%rsp), %r13
	.cfi_restore 13
	movq	112(%rsp), %r15
	.cfi_restore 15
	jmp	.L225
.L320:
	.cfi_restore_state
	movl	$4, %eax
	jmp	.L286
.L337:
	movl	$6, %eax
	jmp	.L286
.L401:
	testb	%dl, %dl
	je	.L267
	movl	%esi, line_no(%rip)
.L267:
	movq	%rbp, src_i(%rip)
	jmp	.L264
.L319:
	movl	$5, %eax
	jmp	.L286
.L325:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movl	$1, 12(%rsp)
	jmp	.L225
	.cfi_endproc
.LFE33:
	.size	lex_all, .-lex_all
	.section	.rodata.str1.1
.LC23:
	.string	""
	.section	.rodata.str1.8
	.align 8
.LC24:
	.string	"compile: unsupported (use eval) %d %s"
	.text
	.p2align 4
	.type	compile_expr, @function
compile_expr:
.LFB79:
	.cfi_startproc
	subq	$56, %rsp
	.cfi_def_cfa_offset 64
	movq	%rbp, 16(%rsp)
	.cfi_offset 6, -48
	movl	(%rsi), %ebp
	movq	%rbx, 8(%rsp)
	.cfi_offset 3, -56
	movq	%rdi, %rbx
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
	movq	%rsi, %r12
	testl	%ebp, %ebp
	je	.L457
	cmpl	$1, %ebp
	je	.L458
	cmpl	$4, %ebp
	je	.L459
	movq	%r13, 32(%rsp)
	.cfi_offset 13, -32
	movq	24(%rsi), %r13
	cmpl	$3, %ebp
	je	.L460
	testq	%r13, %r13
	leaq	.LC23(%rip), %rax
	movq	%r14, 40(%rsp)
	cmove	%rax, %r13
	.cfi_offset 14, -24
.L439:
	movq	%r13, %rdx
	movl	%ebp, %esi
	xorl	%eax, %eax
	movq	%r15, 48(%rsp)
	leaq	.LC24(%rip), %rdi
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L457:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	%r13, 32(%rsp)
	movq	(%rdi), %rdi
	cmpl	%eax, %edx
	.cfi_offset 13, -32
	jge	.L461
.L409:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$1, (%rdi,%rdx)
	movq	8(%r12), %r12
	jmp	.L413
	.p2align 4,,10
	.p2align 3
.L462:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L412:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L411:
	leal	1(%rdx), %eax
	addl	$8, %ebp
	movl	%eax, 8(%rbx)
	movb	%r13b, (%rdi,%rdx)
	cmpl	$64, %ebp
	je	.L456
.L413:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%r12, %r13
	movl	%ebp, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r13
	cmpl	%eax, %edx
	jl	.L411
	testl	%eax, %eax
	jne	.L462
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L412
	.p2align 4,,10
	.p2align 3
.L460:
	leaq	.LC5(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L432
	movq	%r14, 40(%rsp)
	.cfi_offset 14, -24
	movl	40(%r12), %r14d
	cmpl	$1, %r14d
	je	.L463
	leaq	.LC7(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L439
	cmpl	$2, %r14d
	jne	.L439
	movq	40(%rsp), %r14
	.cfi_restore 14
.L441:
	movq	32(%r12), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movq	32(%r12), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L437
	testl	%eax, %eax
	je	.L450
	addl	%eax, %eax
	movslq	%eax, %rsi
.L438:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L437:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$8, (%rdi,%rdx)
.L456:
	movq	32(%rsp), %r13
	.cfi_restore 13
.L407:
	movq	8(%rsp), %rbx
	movq	16(%rsp), %rbp
	movq	24(%rsp), %r12
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L461:
	.cfi_def_cfa_offset 64
	.cfi_offset 13, -32
	testl	%eax, %eax
	je	.L442
	addl	%eax, %eax
	movslq	%eax, %rsi
.L410:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
	jmp	.L409
	.p2align 4,,10
	.p2align 3
.L459:
	.cfi_restore 13
	movq	48(%rsi), %rsi
	movl	$6, %ebp
	call	compile_expr
	movq	56(%r12), %rsi
	movq	%rbx, %rdi
	call	compile_expr
	movzbl	64(%r12), %eax
	subl	$42, %eax
	cmpb	$3, %al
	ja	.L428
	movzbl	%al, %eax
	leaq	CSWTCH.242(%rip), %rdx
	movzbl	(%rdx,%rax), %ebp
.L428:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L429
	testl	%eax, %eax
	jne	.L464
	movl	$256, %esi
	movl	$256, %eax
.L430:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L429:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	%bpl, (%rdi,%rdx)
	jmp	.L407
	.p2align 4,,10
	.p2align 3
.L458:
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	%r13, 32(%rsp)
	movq	%r14, 40(%rsp)
	movq	(%rdi), %rdi
	movq	%r15, 48(%rsp)
	cmpl	%eax, %edx
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jl	.L416
	testl	%eax, %eax
	jne	.L465
	movl	$256, %esi
	movl	$256, %eax
.L417:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L416:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$2, (%rdi,%rdx)
	movl	24(%rbx), %eax
	movq	16(%r12), %r12
	movq	16(%rbx), %r14
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L418
	movl	%eax, %r13d
	xorl	%ebp, %ebp
	jmp	.L421
	.p2align 4,,10
	.p2align 3
.L419:
	addq	$1, %rbp
	cmpq	%rbp, %r13
	je	.L418
.L421:
	movq	(%r14,%rbp,8), %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L419
	movslq	%ebp, %rbp
.L420:
	xorl	%r12d, %r12d
	jmp	.L426
	.p2align 4,,10
	.p2align 3
.L467:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L425:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L424:
	leal	1(%rdx), %eax
	addl	$8, %r12d
	movl	%eax, 8(%rbx)
	movb	%r13b, (%rdi,%rdx)
	cmpl	$64, %r12d
	je	.L466
.L426:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%rbp, %r13
	movl	%r12d, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r13
	cmpl	%eax, %edx
	jl	.L424
	testl	%eax, %eax
	jne	.L467
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L425
	.p2align 4,,10
	.p2align 3
.L466:
	movq	32(%rsp), %r13
	.cfi_restore 13
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L407
	.p2align 4,,10
	.p2align 3
.L450:
	.cfi_offset 13, -32
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L438
	.p2align 4,,10
	.p2align 3
.L442:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L410
	.p2align 4,,10
	.p2align 3
.L432:
	leaq	.LC7(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L455
	cmpl	$2, 40(%r12)
	je	.L441
.L455:
	movq	%r14, 40(%rsp)
	.cfi_offset 14, -24
	jmp	.L439
	.p2align 4,,10
	.p2align 3
.L418:
	.cfi_offset 15, -16
	movl	28(%rbx), %eax
	cmpl	%eax, %r15d
	jl	.L422
	testl	%eax, %eax
	je	.L445
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$3, %rsi
.L423:
	movl	%eax, 28(%rbx)
	movq	%r14, %rdi
	call	realloc@PLT
	movl	24(%rbx), %r15d
	movq	%rax, 16(%rbx)
	movq	%rax, %r14
.L422:
	movslq	%r15d, %rbp
	leal	1(%r15), %r13d
	movq	%r12, (%r14,%rbp,8)
	movl	%r13d, 24(%rbx)
	jmp	.L420
	.p2align 4,,10
	.p2align 3
.L465:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L417
.L464:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L430
.L445:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	$256, %esi
	movl	$32, %eax
	jmp	.L423
.L463:
	.cfi_restore 15
	movq	32(%r12), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L434
	testl	%eax, %eax
	je	.L449
	addl	%eax, %eax
	movslq	%eax, %rsi
.L435:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L434:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$7, (%rdi,%rdx)
	movq	32(%rsp), %r13
	.cfi_remember_state
	.cfi_restore 13
	movq	40(%rsp), %r14
	.cfi_restore 14
	jmp	.L407
.L449:
	.cfi_restore_state
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L435
	.cfi_endproc
.LFE79:
	.size	compile_expr, .-compile_expr
	.section	.rodata.str1.1
.LC25:
	.string	"true"
.LC26:
	.string	"false"
.LC27:
	.string	"unbound %s"
.LC28:
	.string	", "
.LC29:
	.string	"%lld"
.LC30:
	.string	"%s"
.LC31:
	.string	"]"
.LC32:
	.string	"clamp"
.LC33:
	.string	"speak_k_sum"
.LC34:
	.string	"speak_k_r_sum"
.LC35:
	.string	"speak_k_ok"
.LC36:
	.string	"speak_k_ping"
.LC37:
	.string	"speak_k_pong"
.LC38:
	.string	"speak_k_goal"
.LC39:
	.string	"speak_k_step"
.LC40:
	.string	"speak_r_I"
.LC41:
	.string	"speak_r_S"
.LC42:
	.string	"speak_r_U"
.LC43:
	.string	"speak_b_none"
.LC44:
	.string	"join3"
	.section	.rodata.str1.8
	.align 8
.LC45:
	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
	.section	.rodata.str1.1
.LC46:
	.string	"eval: unknown %s"
	.text
	.p2align 4
	.type	eval_expr, @function
eval_expr:
.LFB73:
	.cfi_startproc
	subq	$664, %rsp
	.cfi_def_cfa_offset 672
	pxor	%xmm0, %xmm0
	movq	%rbx, 616(%rsp)
	.cfi_offset 3, -56
	movq	%fs:40, %rbx
	movq	%rbx, 600(%rsp)
	movq	%rdi, %rbx
	cmpl	$8, (%rsi)
	ja	.L469
	movl	(%rsi), %eax
	leaq	.L471(%rip), %rdx
	movq	%rbp, 624(%rsp)
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L471:
	.long	.L478-.L471
	.long	.L477-.L471
	.long	.L476-.L471
	.long	.L475-.L471
	.long	.L474-.L471
	.long	.L473-.L471
	.long	.L606-.L471
	.long	.L472-.L471
	.long	.L470-.L471
	.text
	.p2align 4,,10
	.p2align 3
.L606:
	movq	624(%rsp), %rbp
	.cfi_restore 6
.L469:
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L468:
	movq	600(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L616
	movq	%rbx, %rax
	movq	616(%rsp), %rbx
	addq	$664, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L470:
	.cfi_def_cfa_offset 672
	.cfi_offset 6, -48
	movslq	8(%rsi), %rax
.L502:
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$3, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L478:
	.cfi_restore_state
	movq	8(%rsi), %rax
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$1, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L477:
	.cfi_restore_state
	movq	16(%rsi), %rax
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L476:
	.cfi_restore_state
	movl	env_n(%rip), %edx
	movq	%r15, 656(%rsp)
	.cfi_offset 15, -16
	movq	16(%rsi), %r15
	movq	%r14, 648(%rsp)
	testl	%edx, %edx
	.cfi_offset 14, -24
	jle	.L480
	movl	%edx, %eax
	movq	env(%rip), %rcx
	subl	$1, %edx
	leaq	(%rax,%rax,2), %rax
	leaq	(%rdx,%rdx,2), %rdx
	salq	$4, %rax
	salq	$4, %rdx
	leaq	-48(%rcx,%rax), %rbp
	leaq	-96(%rcx,%rax), %rax
	subq	%rdx, %rax
	movq	%rax, %r14
	jmp	.L482
	.p2align 4,,10
	.p2align 3
.L481:
	subq	$48, %rbp
	cmpq	%rbp, %r14
	je	.L480
.L482:
	movq	0(%rbp), %rdi
	movq	%r15, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L481
	movdqu	8(%rbp), %xmm0
	movq	40(%rbp), %rax
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	656(%rsp), %r15
	.cfi_restore 15
	movups	%xmm0, (%rbx)
	movdqu	24(%rbp), %xmm0
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L475:
	.cfi_offset 6, -48
	movq	24(%rsi), %rax
	movq	%r12, 632(%rsp)
	.cfi_offset 12, -40
	movq	32(%rsi), %r12
	leaq	.LC5(%rip), %rsi
	movq	%r15, 656(%rsp)
	movq	%rax, %rdi
	.cfi_offset 15, -16
	movq	%rax, %r15
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L617
	leaq	.LC7(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L618
	leaq	.LC8(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L619
	leaq	.LC9(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L620
	leaq	.LC32(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L621
	leaq	.LC10(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L622
	leaq	.LC12(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L623
	leaq	.LC33(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L624
	leaq	.LC34(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L625
	leaq	.LC35(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L626
	leaq	.LC36(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L627
	leaq	.LC37(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L628
	leaq	.LC38(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L629
	leaq	.LC39(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L630
	leaq	.LC40(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L631
	leaq	.LC41(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L632
	leaq	.LC42(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L633
	leaq	.LC43(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L634
	leaq	.LC44(%rip), %rsi
	movq	%r15, %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L635
	leaq	.LC11(%rip), %rsi
	movq	%r15, %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L636
	movl	40(%rbp), %eax
	movq	%r15, %rdi
	movl	%eax, 8(%rsp)
	call	find_fn
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L637
.L558:
	movslq	8(%rsp), %rcx
	imulq	$40, %rcx, %rdi
	movq	%rcx, 8(%rsp)
	movq	%rcx, %r15
	call	aalloc
	movq	%rax, 16(%rsp)
	testl	%r15d, %r15d
	jle	.L565
	movq	8(%rsp), %rcx
	movq	%r12, %rbp
	movq	%rax, %rdx
	leaq	48(%rsp), %r15
	leaq	(%r12,%rcx,8), %r14
.L566:
	movq	0(%rbp), %rsi
	movq	%r15, %rdi
	movq	%rdx, 8(%rsp)
	addq	$8, %rbp
	call	eval_expr
	movdqu	48(%rsp), %xmm0
	movq	8(%rsp), %rdx
	movups	%xmm0, (%rdx)
	movdqu	64(%rsp), %xmm0
	addq	$40, %rdx
	movups	%xmm0, -24(%rdx)
	movq	80(%rsp), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rbp, %r14
	jne	.L566
.L565:
	movq	16(%rsp), %rdx
	movq	%r13, %rsi
	movq	%rbx, %rdi
	call	eval_fn
.L609:
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	640(%rsp), %r13
	.cfi_restore 13
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L473:
	.cfi_offset 6, -48
	movzbl	64(%rsi), %eax
	movq	48(%rsi), %rsi
	cmpb	$38, %al
	je	.L638
	cmpb	$124, %al
	je	.L639
	leaq	240(%rsp), %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	eval_expr
	movl	240(%rsp), %r14d
	movq	56(%rbp), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	cmpl	$2, %r14d
	movl	288(%rsp), %eax
	movzbl	64(%rbp), %ebp
	pxor	%xmm0, %xmm0
	je	.L640
	movq	248(%rsp), %rcx
	xorl	%edx, %edx
	cmpl	$2, %eax
	je	.L509
.L507:
	movq	296(%rsp), %rdx
.L509:
	leal	-33(%rbp), %eax
	movl	$3, (%rbx)
	cmpb	$43, %al
	ja	.L511
	leaq	.L513(%rip), %rsi
	movzbl	%al, %eax
	movslq	(%rsi,%rax,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L513:
	.long	.L518-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L517-.L513
	.long	.L516-.L513
	.long	.L515-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L514-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L511-.L513
	.long	.L512-.L513
	.text
	.p2align 4,,10
	.p2align 3
.L472:
	.cfi_restore 14
	movslq	80(%rsi), %rax
	movq	%r14, 648(%rsp)
	leaq	(%rax,%rax,4), %rdi
	salq	$3, %rdi
	.cfi_offset 14, -24
	call	aalloc
	movl	80(%rbp), %ecx
	movq	%rax, %r14
	testl	%ecx, %ecx
	jle	.L483
	movq	%r15, 656(%rsp)
	xorl	%edx, %edx
	.cfi_offset 15, -16
	leaq	48(%rsp), %r15
.L484:
	movq	72(%rbp), %rcx
	movq	%r15, %rdi
	movq	%rax, 16(%rsp)
	movq	%rdx, 8(%rsp)
	movq	(%rcx,%rdx,8), %rsi
	call	eval_expr
	movdqu	48(%rsp), %xmm0
	movq	16(%rsp), %rax
	movq	8(%rsp), %rdx
	movups	%xmm0, (%rax)
	movdqu	64(%rsp), %xmm0
	addq	$40, %rax
	addq	$1, %rdx
	movups	%xmm0, -24(%rax)
	movq	80(%rsp), %rcx
	movq	%rcx, -8(%rax)
	movl	80(%rbp), %ecx
	cmpl	%edx, %ecx
	jg	.L484
	movq	656(%rsp), %r15
	.cfi_restore 15
.L483:
	movq	%r14, 24(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movl	$4, (%rbx)
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%ecx, 32(%rbx)
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L474:
	.cfi_offset 6, -48
	movq	48(%rsi), %rsi
	leaq	240(%rsp), %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	eval_expr
	movq	56(%rbp), %rsi
	leaq	288(%rsp), %rdi
	movq	248(%rsp), %r14
	call	eval_expr
	movzbl	64(%rbp), %eax
	pxor	%xmm0, %xmm0
	movq	296(%rsp), %rcx
	cmpb	$43, %al
	je	.L641
	cmpb	$45, %al
	je	.L642
	cmpb	$42, %al
	je	.L643
	testq	%rcx, %rcx
	je	.L486
	movq	%r14, %rax
	cqto
	idivq	%rcx
	movq	%rax, %rcx
.L486:
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	648(%rsp), %r14
	.cfi_restore 14
	movl	$1, (%rbx)
	movq	%rcx, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L511:
	.cfi_restore_state
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L640:
	.cfi_restore_state
	xorl	%ecx, %ecx
	cmpl	$2, %eax
	jne	.L507
	movq	304(%rsp), %rsi
	movq	256(%rsp), %rdi
	movq	%rcx, 8(%rsp)
	call	strcmp@PLT
	cmpb	$61, %bpl
	movq	8(%rsp), %rcx
	pxor	%xmm0, %xmm0
	je	.L644
	xorl	%edx, %edx
	cmpb	$33, %bpl
	jne	.L509
	movl	$3, (%rbx)
	testl	%eax, %eax
.L614:
	setne	%al
	.p2align 4
	.p2align 3
.L611:
	movzbl	%al, %eax
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L643:
	.cfi_restore_state
	imulq	%r14, %rcx
	jmp	.L486
	.p2align 4,,10
	.p2align 3
.L620:
	.cfi_offset 12, -40
	.cfi_restore 14
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	$1, (%rbx)
	pxor	%xmm0, %xmm0
	movq	296(%rsp), %rdx
	movq	%rdx, %rax
	negq	%rax
	cmovs	%rdx, %rax
	movq	%rax, 8(%rbx)
	.p2align 4
	.p2align 3
.L612:
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movl	$0, 32(%rbx)
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L468
.L512:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	cmpq	%rcx, %rdx
	setge	%al
	jmp	.L611
.L514:
	cmpq	%rcx, %rdx
	setle	%al
	jmp	.L611
.L515:
	cmpq	%rcx, %rdx
	setl	%al
	jmp	.L611
.L516:
	cmpq	%rcx, %rdx
	sete	%al
	jmp	.L611
.L517:
	cmpq	%rcx, %rdx
	setg	%al
	jmp	.L611
.L518:
	cmpq	%rcx, %rdx
	jmp	.L614
	.p2align 4,,10
	.p2align 3
.L639:
	.cfi_restore 14
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L645
	movq	256(%rsp), %rdx
	cmpl	$2, 240(%rsp)
	jne	.L501
	testq	%rdx, %rdx
	jne	.L646
.L501:
	movq	56(%rbp), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L647
	cmpl	$2, 288(%rsp)
	je	.L648
.L504:
	xorl	%eax, %eax
	jmp	.L502
.L648:
	movq	304(%rsp), %rax
	testq	%rax, %rax
	je	.L504
.L505:
	cmpb	$0, (%rax)
	setne	%al
	movzbl	%al, %eax
	jmp	.L502
	.p2align 4,,10
	.p2align 3
.L641:
	.cfi_offset 14, -24
	addq	%r14, %rcx
	jmp	.L486
	.p2align 4,,10
	.p2align 3
.L638:
	.cfi_restore 14
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L649
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L504
	testq	%rdx, %rdx
	je	.L504
	cmpb	$0, (%rdx)
	je	.L504
.L492:
	movq	56(%rbp), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L650
	cmpl	$2, 240(%rsp)
	jne	.L504
	movq	256(%rsp), %rax
	testq	%rax, %rax
	jne	.L505
	xorl	%eax, %eax
	jmp	.L502
	.p2align 4,,10
	.p2align 3
.L617:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movl	%eax, 8(%rsp)
	call	eval_expr
	movl	288(%rsp), %eax
	movl	8(%rsp), %edx
	cmpl	$2, %eax
	je	.L651
	movq	296(%rsp), %rsi
	cmpl	$1, %eax
	je	.L652
	cmpl	$3, %eax
	je	.L653
	cmpl	$4, %eax
	je	.L654
	leaq	.LC23(%rip), %rdi
	call	puts@PLT
	pxor	%xmm0, %xmm0
.L521:
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	jmp	.L612
	.p2align 4,,10
	.p2align 3
.L642:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movq	%r14, %rax
	subq	%rcx, %rax
	movq	%rax, %rcx
	jmp	.L486
	.p2align 4,,10
	.p2align 3
.L618:
	.cfi_offset 12, -40
	.cfi_restore 14
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	240(%rsp), %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movq	256(%rsp), %rsi
	movq	304(%rsp), %r14
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	movq	%r14, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	1(%rbp,%rax), %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	stpcpy@PLT
	movq	%r14, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rbp, 16(%rbx)
.L613:
	movq	$0, 24(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movl	$0, 32(%rbx)
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L619:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movq	304(%rsp), %rdi
	call	strlen@PLT
	movl	$1, (%rbx)
	pxor	%xmm0, %xmm0
	movq	%rax, 8(%rbx)
	jmp	.L612
.L645:
	.cfi_restore 12
	.cfi_restore 15
	cmpq	$0, 248(%rsp)
	je	.L501
.L500:
	movl	$1, %eax
	jmp	.L502
.L621:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	288(%rsp), %rdi
	movq	248(%rsp), %rbp
	call	eval_expr
	movl	$1, (%rbx)
	pxor	%xmm0, %xmm0
	movq	200(%rsp), %rax
	cmpq	%rax, %rbp
	cmovl	%rax, %rbp
	movq	296(%rsp), %rax
	cmpq	%rax, %rbp
	cmovg	%rax, %rbp
	movq	%rbp, 8(%rbx)
	jmp	.L612
.L649:
	.cfi_restore 12
	.cfi_restore 15
	movq	296(%rsp), %rax
	testq	%rax, %rax
	jne	.L492
	jmp	.L502
.L622:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	320(%rsp), %edx
	pxor	%xmm0, %xmm0
	testl	%edx, %edx
	jle	.L572
	movq	312(%rsp), %rax
	leaq	(%rdx,%rdx,4), %rdx
	addq	$8, %rax
	leaq	(%rax,%rdx,8), %rcx
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L537:
	addq	(%rax), %rdx
	addq	$40, %rax
	cmpq	%rax, %rcx
	jne	.L537
.L536:
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.L612
.L623:
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movslq	320(%rsp), %rax
	movl	%eax, 8(%rsp)
	leaq	(%rax,%rax,4), %rax
	leaq	0(,%rax,8), %rbp
	movq	%rbp, %rdi
	call	aalloc
	movl	8(%rsp), %r8d
	movq	%rax, %rdi
	testl	%r8d, %r8d
	jle	.L539
	movq	312(%rsp), %rax
	movq	%rdi, %rdx
	leaq	-40(%rax), %rsi
	leaq	(%rsi,%rbp), %rax
	.p2align 6
	.p2align 4
	.p2align 3
.L540:
	movdqu	(%rax), %xmm0
	subq	$40, %rax
	addq	$40, %rdx
	movups	%xmm0, -40(%rdx)
	movdqu	56(%rax), %xmm0
	movups	%xmm0, -24(%rdx)
	movq	72(%rax), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rax, %rsi
	jne	.L540
.L539:
	movl	$4, (%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	$0, 8(%rbx)
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	$0, 16(%rbx)
	movq	656(%rsp), %r15
	.cfi_restore 15
	movq	%rdi, 24(%rbx)
	movl	%r8d, 32(%rbx)
	jmp	.L468
.L653:
	.cfi_restore_state
	testq	%rsi, %rsi
	leaq	.LC25(%rip), %rax
	leaq	.LC26(%rip), %rdi
	cmovne	%rax, %rdi
	call	puts@PLT
	pxor	%xmm0, %xmm0
	jmp	.L521
.L624:
	movl	$6, %edi
	call	aalloc
	movl	$109, %r10d
	movl	$1970482804, (%rax)
	movw	%r10w, 4(%rax)
.L610:
	movl	$2, (%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	$0, 8(%rbx)
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	%rax, 16(%rbx)
	movq	656(%rsp), %r15
	.cfi_restore 15
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L468
.L651:
	.cfi_restore_state
	movq	304(%rsp), %rdi
	call	puts@PLT
	pxor	%xmm0, %xmm0
	jmp	.L521
.L652:
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	pxor	%xmm0, %xmm0
	jmp	.L521
.L625:
	movl	$6, %edi
	call	aalloc
	movl	$109, %r9d
	movl	$1970482802, (%rax)
	movw	%r9w, 4(%rax)
	jmp	.L610
.L647:
	.cfi_restore 12
	.cfi_restore 15
	xorl	%eax, %eax
	cmpq	$0, 296(%rsp)
	setne	%al
	jmp	.L502
.L654:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	movl	320(%rsp), %r14d
	movl	$91, %edi
	movl	%edx, 8(%rsp)
	movq	312(%rsp), %rbp
	movl	%r14d, %r15d
	call	putchar@PLT
	testl	%r14d, %r14d
	jle	.L526
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	je	.L655
.L528:
	cmpl	$2, %eax
	je	.L656
.L529:
	addl	$1, %edx
	cmpl	%r15d, %edx
	je	.L526
	addq	$40, %rbp
	leaq	.LC28(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	jne	.L528
.L655:
	movq	8(%rbp), %rsi
	leaq	.LC29(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L529
.L656:
	movq	16(%rbp), %rsi
	leaq	.LC30(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L529
.L526:
	leaq	.LC31(%rip), %rdi
	call	puts@PLT
	movq	648(%rsp), %r14
	.cfi_restore 14
	pxor	%xmm0, %xmm0
	jmp	.L521
.L646:
	.cfi_restore 12
	.cfi_restore 15
	cmpb	$0, (%rdx)
	je	.L501
	jmp	.L500
.L626:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movl	$5, %edi
	call	aalloc
	movl	$1802448481, (%rax)
	movb	$0, 4(%rax)
	jmp	.L610
.L650:
	.cfi_restore 12
	.cfi_restore 15
	xorl	%eax, %eax
	cmpq	$0, 248(%rsp)
	setne	%al
	jmp	.L502
.L627:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1768959607, (%rax)
	movl	$6778473, 3(%rax)
	jmp	.L610
.L628:
	movl	$7, %edi
	call	aalloc
	movl	$1869622903, (%rax)
	movl	$6778479, 3(%rax)
	jmp	.L610
.L644:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	testl	%eax, %eax
	movl	$3, (%rbx)
	sete	%al
	jmp	.L611
.L629:
	.cfi_offset 12, -40
	.cfi_restore 14
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1869033072, (%rax)
	movl	$7102831, 3(%rax)
	jmp	.L610
.L630:
	movl	$7, %edi
	call	aalloc
	movl	$1953705584, (%rax)
	movl	$7366004, 3(%rax)
	jmp	.L610
.L631:
	movl	$2, %edi
	call	aalloc
	movw	$73, (%rax)
	jmp	.L610
.L632:
	movl	$2, %edi
	call	aalloc
	movw	$83, (%rax)
	jmp	.L610
.L572:
	xorl	%edx, %edx
	jmp	.L536
.L636:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	(%r12), %rsi
	leaq	96(%rsp), %rdi
	movq	%r12, %r14
	call	eval_expr
	movq	112(%rsp), %rax
	movq	8(%r12), %rsi
	leaq	144(%rsp), %rdi
	movq	%rax, 8(%rsp)
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movq	24(%r14), %rsi
	leaq	240(%rsp), %rdi
	movq	208(%rsp), %r12
	call	eval_expr
	movq	256(%rsp), %rax
	movq	32(%r14), %rsi
	leaq	288(%rsp), %rdi
	movq	%rax, 24(%rsp)
	call	eval_expr
	cmpl	$2, 144(%rsp)
	jne	.L554
	movq	160(%rsp), %r15
.L555:
	cmpl	$2, 288(%rsp)
	jne	.L556
	movq	304(%rsp), %rax
	movq	%rax, 16(%rsp)
.L557:
	movq	8(%rsp), %rdi
	movq	%r15, %r13
	call	strlen@PLT
	movq	%r15, %rdi
	movq	%rax, 32(%rsp)
	call	strlen@PLT
	movq	%r12, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	movq	24(%rsp), %r14
	movq	%rax, 40(%rsp)
	movq	%r14, %rdi
	call	strlen@PLT
	movq	16(%rsp), %r15
	movq	%rax, 24(%rsp)
	movq	%r15, %rdi
	call	strlen@PLT
	movq	32(%rsp), %rsi
	leaq	64(%rsi,%rbp), %rbp
	addq	40(%rsp), %rbp
	addq	24(%rsp), %rbp
	addq	%rax, %rbp
	movq	%rbp, %rdi
	call	aalloc
	pushq	%r15
	.cfi_def_cfa_offset 680
	movq	%rbp, %rsi
	movq	%r12, %r9
	pushq	%r14
	.cfi_def_cfa_offset 688
	movq	24(%rsp), %rcx
	movq	%rax, %rdi
	movq	%r13, %r8
	leaq	.LC45(%rip), %rdx
	movq	%rax, 24(%rsp)
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	24(%rsp), %rdi
	xorl	%eax, %eax
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	movl	$2, (%rbx)
	movq	%rax, 8(%rbx)
	movq	%rdi, 16(%rbx)
	movq	%rdx, 24(%rbx)
	movl	%ecx, 32(%rbx)
	popq	%rsi
	.cfi_def_cfa_offset 680
	popq	%rdi
	.cfi_def_cfa_offset 672
	jmp	.L609
.L633:
	.cfi_restore 13
	.cfi_restore 14
	movl	$2, %edi
	call	aalloc
	movw	$85, (%rax)
	jmp	.L610
.L634:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L610
.L616:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 15
	movq	%rbp, 624(%rsp)
	movq	%r12, 632(%rsp)
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	movq	%r15, 656(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L637:
	movl	$46, %esi
	movq	%r15, %rdi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.L559
	movq	%rax, %rdx
	movl	$127, %ecx
	movq	%r15, %rsi
	subq	%r15, %rdx
	leaq	336(%rsp), %rdi
	cmpq	%rcx, %rdx
	cmova	%rcx, %rdx
	movl	%edx, %ecx
	rep movsb
	movb	$0, 336(%rsp,%rdx)
	leaq	1(%rax), %rcx
	leaq	.LC30(%rip), %rdx
	movl	$128, %esi
	leaq	464(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	nfns(%rip), %eax
	testl	%eax, %eax
	jle	.L559
	imulq	$96, %rax, %rax
	movq	fns(%rip), %rbp
	leaq	(%rax,%rbp), %r14
.L563:
	movq	0(%rbp), %rdi
	leaq	336(%rsp), %rsi
	movq	%rbp, %r13
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L561
	movq	8(%rbp), %rdi
	leaq	464(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L558
.L561:
	addq	$96, %rbp
	cmpq	%r14, %rbp
	jne	.L563
.L559:
	movq	%r15, %rsi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L635:
	.cfi_restore 13
	movq	(%r12), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movq	208(%rsp), %rsi
	movq	256(%rsp), %r15
	movq	304(%rsp), %r14
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	movq	%r15, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	1(%rbp,%rax), %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	stpcpy@PLT
	movq	%r15, %rsi
	movq	%rax, %rdi
	call	stpcpy@PLT
	movq	%r14, %rdi
	movq	%rax, %r15
	call	strlen@PLT
	movq	%rax, %rdx
	movq	%r15, %rax
	subq	%rbp, %rax
	leaq	1(%rax,%rdx), %rdi
	call	aalloc
	movq	%rbp, %rsi
	movq	%rax, %rdi
	movq	%rax, 8(%rsp)
	call	stpcpy@PLT
	movq	%r14, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movq	8(%rsp), %rdx
	xorl	%r8d, %r8d
	movl	$2, (%rbx)
	movq	%r8, 8(%rbx)
	movq	%rdx, 16(%rbx)
	jmp	.L613
.L556:
	.cfi_offset 13, -32
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC29(%rip), %rdx
	leaq	464(%rsp), %rdi
	call	snprintf@PLT
	leaq	464(%rsp), %rax
	movq	%rax, 16(%rsp)
	jmp	.L557
.L554:
	movq	152(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC29(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L555
.L480:
	.cfi_restore 12
	.cfi_restore 13
	movq	%r15, %rsi
	leaq	.LC27(%rip), %rdi
	xorl	%eax, %eax
	movq	%r12, 632(%rsp)
	movq	%r13, 640(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	call	die
	.cfi_endproc
.LFE73:
	.size	eval_expr, .-eval_expr
	.section	.rodata.str1.1
.LC47:
	.string	"assign %s"
.LC48:
	.string	"for needs list"
.LC49:
	.string	"else"
	.text
	.p2align 4
	.type	eval_stmts, @function
eval_stmts:
.LFB74:
	.cfi_startproc
	subq	$440, %rsp
	.cfi_def_cfa_offset 448
	pxor	%xmm0, %xmm0
	movq	%r15, 432(%rsp)
	.cfi_offset 15, -16
	movq	%fs:40, %r15
	movq	%r15, 376(%rsp)
	movq	%rdi, %r15
	testl	%edx, %edx
	jle	.L698
	movl	%edx, %edx
	movq	%rbx, 392(%rsp)
	salq	$7, %rdx
	movq	%r15, 72(%rsp)
	leaq	(%rsi,%rdx), %rax
	movq	%rcx, 32(%rsp)
	movq	%rbp, 400(%rsp)
	movq	%r14, 424(%rsp)
	movq	%rax, 24(%rsp)
	movq	$0, 48(%rsp)
	movl	$0, 56(%rsp)
	movl	$0, 60(%rsp)
	movq	%r12, 408(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 12, -40
	leaq	.L661(%rip), %r12
	movq	%r13, 416(%rsp)
	.cfi_offset 13, -32
	movq	%rsi, %r13
	movaps	%xmm0, (%rsp)
.L694:
	cmpl	$7, 0(%r13)
	ja	.L659
	movl	0(%r13), %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L661:
	.long	.L659-.L661
	.long	.L667-.L661
	.long	.L666-.L661
	.long	.L665-.L661
	.long	.L664-.L661
	.long	.L663-.L661
	.long	.L662-.L661
	.long	.L660-.L661
	.text
	.p2align 4,,10
	.p2align 3
.L745:
	cmpq	$0, 344(%rsp)
	je	.L671
.L679:
	movl	72(%r13), %edx
	movq	32(%rsp), %rbx
	leaq	144(%rsp), %rdi
	movq	64(%r13), %rsi
	movq	%rbx, %rcx
	call	eval_stmts
	movl	144(%rsp), %eax
	movdqa	160(%rsp), %xmm2
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm2, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	cmpb	$0, (%rbx)
	jne	.L741
.L663:
	movq	24(%r13), %rsi
	leaq	336(%rsp), %rdi
	call	eval_expr
	movl	336(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L745
	cmpl	$2, 336(%rsp)
	je	.L746
.L671:
	subq	$-128, %r13
	cmpq	24(%rsp), %r13
	jne	.L694
	movq	48(%rsp), %r8
	movl	56(%rsp), %r9d
	movl	60(%rsp), %ecx
	movdqa	(%rsp), %xmm0
	movq	72(%rsp), %r15
	movq	392(%rsp), %rbx
	.cfi_restore 3
	movq	400(%rsp), %rbp
	.cfi_restore 6
	movq	408(%rsp), %r12
	.cfi_restore 12
	movq	416(%rsp), %r13
	.cfi_restore 13
	movq	424(%rsp), %r14
	.cfi_restore 14
.L658:
	movl	%r9d, 144(%rsp)
	movq	%r8, 152(%rsp)
	movdqa	144(%rsp), %xmm1
	movl	%ecx, 176(%rsp)
	movq	176(%rsp), %rax
	movups	%xmm1, (%r15)
	movq	%rax, 32(%r15)
	movups	%xmm0, 16(%r15)
	jmp	.L657
	.p2align 4,,10
	.p2align 3
.L660:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	120(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	cmpl	$4, 192(%rsp)
	jne	.L681
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jle	.L671
	movq	216(%rsp), %rbx
	leaq	(%rax,%rax,4), %rax
	movq	32(%rsp), %r15
	leaq	144(%rsp), %rbp
	leaq	(%rbx,%rax,8), %r14
.L685:
	movdqu	(%rbx), %xmm0
	subq	$48, %rsp
	.cfi_def_cfa_offset 496
	movq	112(%r13), %rdi
	movups	%xmm0, (%rsp)
	movdqu	16(%rbx), %xmm0
	movups	%xmm0, 16(%rsp)
	movq	32(%rbx), %rax
	movq	%rax, 32(%rsp)
	call	env_push
	movl	72(%r13), %edx
	movq	64(%r13), %rsi
	movq	%r15, %rcx
	addq	$48, %rsp
	.cfi_def_cfa_offset 448
	movq	%rbp, %rdi
	call	eval_stmts
	subl	$1, env_n(%rip)
	movdqa	160(%rsp), %xmm3
	movl	144(%rsp), %edx
	movq	152(%rsp), %rax
	movl	176(%rsp), %ecx
	movaps	%xmm3, (%rsp)
	cmpb	$0, (%r15)
	jne	.L741
	addq	$40, %rbx
	cmpq	%rbx, %r14
	jne	.L685
	movq	%rax, 48(%rsp)
	movl	%edx, 56(%rsp)
	movl	%ecx, 60(%rsp)
	jmp	.L671
	.p2align 4,,10
	.p2align 3
.L662:
	movq	24(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movl	104(%r13), %r9d
	testl	%r9d, %r9d
	jle	.L671
	movl	192(%rsp), %esi
	movq	80(%r13), %r14
	movq	%r13, 88(%rsp)
	movq	200(%rsp), %rax
	cmpl	$1, %esi
	movq	%r14, %r15
	movl	%r9d, %r14d
	movq	%rax, 64(%rsp)
	movq	208(%rsp), %rax
	sete	44(%rsp)
	xorl	%r13d, %r13d
	movzbl	44(%rsp), %ebp
	movq	%rax, 80(%rsp)
	movl	%esi, 44(%rsp)
	jmp	.L692
	.p2align 4,,10
	.p2align 3
.L687:
	testl	%eax, %eax
	jne	.L691
	testb	%bpl, %bpl
	jne	.L747
.L691:
	addq	$1, %r13
	cmpq	%r14, %r13
	je	.L748
.L692:
	movq	(%r15,%r13,8), %rcx
	movl	(%rcx), %eax
	cmpl	$2, %eax
	jne	.L687
	movq	16(%rcx), %rbx
	cmpb	$95, (%rbx)
	jne	.L699
	cmpb	$0, 1(%rbx)
	je	.L739
.L699:
	leaq	.LC49(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L739
	cmpl	$2, 44(%rsp)
	jne	.L691
	movq	80(%rsp), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L691
	.p2align 4
	.p2align 3
.L739:
	movq	%r13, %r15
	movq	88(%rsp), %r13
	movq	32(%rsp), %rbx
	leaq	144(%rsp), %rbp
	movl	%r15d, %edx
	movq	96(%r13), %rcx
	movl	(%rcx,%rdx,4), %edi
	movq	88(%r13), %rcx
	movq	(%rcx,%rdx,8), %rsi
	movl	%edi, %edx
	movq	%rbx, %rcx
	movq	%rbp, %rdi
	call	eval_stmts
	cmpb	$0, (%rbx)
	jne	.L741
	movdqa	160(%rsp), %xmm5
	movl	144(%rsp), %eax
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm5, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	jmp	.L671
	.p2align 4,,10
	.p2align 3
.L664:
	movq	24(%r13), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L749
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L676
	testq	%rdx, %rdx
	jne	.L750
.L676:
	movq	48(%r13), %rsi
	testq	%rsi, %rsi
	je	.L677
	movl	56(%r13), %edx
	movq	32(%rsp), %rcx
	leaq	144(%rsp), %rbp
	movq	%rbp, %rdi
	call	eval_stmts
	movl	144(%rsp), %eax
	movdqa	160(%rsp), %xmm6
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm6, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
.L677:
	movq	32(%rsp), %rax
	cmpb	$0, (%rax)
	je	.L671
.L752:
	movq	48(%rsp), %r8
	movl	56(%rsp), %r9d
	movl	60(%rsp), %ecx
	movq	72(%rsp), %r15
	movl	%r9d, 144(%rsp)
	movdqa	(%rsp), %xmm0
	movq	%r8, 152(%rsp)
	movdqa	144(%rsp), %xmm1
	movl	%ecx, 176(%rsp)
	movups	%xmm1, (%r15)
	jmp	.L743
	.p2align 4,,10
	.p2align 3
.L665:
	movq	32(%rsp), %r14
	movq	72(%rsp), %r15
	movq	16(%r13), %rsi
	movb	$1, (%r14)
	movq	%r15, %rdi
	call	eval_expr
.L742:
	movq	392(%rsp), %rbx
	.cfi_restore 3
	movq	400(%rsp), %rbp
	.cfi_restore 6
	movq	408(%rsp), %r12
	.cfi_restore 12
	movq	416(%rsp), %r13
	.cfi_restore 13
	movq	424(%rsp), %r14
	.cfi_restore 14
.L657:
	movq	376(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L751
	movq	%r15, %rax
	movq	432(%rsp), %r15
	addq	$440, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L667:
	.cfi_def_cfa_offset 448
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	16(%r13), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	subq	$48, %rsp
	.cfi_def_cfa_offset 496
	movq	8(%r13), %rdi
	movdqa	288(%rsp), %xmm1
	movq	320(%rsp), %rax
	movups	%xmm1, (%rsp)
	movdqa	304(%rsp), %xmm1
	movq	%rax, 32(%rsp)
	movups	%xmm1, 16(%rsp)
	call	env_push
	addq	$48, %rsp
	.cfi_def_cfa_offset 448
	jmp	.L671
	.p2align 4,,10
	.p2align 3
.L666:
	movl	env_n(%rip), %esi
	movq	8(%r13), %rbp
	testl	%esi, %esi
	jle	.L735
	movl	%esi, %eax
	movq	env(%rip), %rdi
	leaq	(%rax,%rax,2), %rax
	salq	$4, %rax
	leaq	-96(%rdi,%rax), %rbx
	leaq	-48(%rdi,%rax), %r14
	leal	-1(%rsi), %eax
	leaq	(%rax,%rax,2), %rax
	salq	$4, %rax
	subq	%rax, %rbx
	jmp	.L672
	.p2align 4,,10
	.p2align 3
.L670:
	subq	$48, %r14
	cmpq	%rbx, %r14
	je	.L735
.L672:
	movq	(%r14), %rdi
	movq	%rbp, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L670
	movq	16(%r13), %rsi
	leaq	96(%rsp), %rdi
	call	eval_expr
	movdqu	96(%rsp), %xmm1
	movups	%xmm1, 8(%r14)
	movdqu	112(%rsp), %xmm1
	movups	%xmm1, 24(%r14)
	movq	128(%rsp), %rax
	movq	%rax, 40(%r14)
	jmp	.L671
	.p2align 4,,10
	.p2align 3
.L741:
	movdqa	144(%rsp), %xmm0
	movq	72(%rsp), %r15
	movups	%xmm0, (%r15)
	movdqa	160(%rsp), %xmm0
.L743:
	movq	176(%rsp), %rax
	movups	%xmm0, 16(%r15)
	movq	%rax, 32(%r15)
	jmp	.L742
	.p2align 4,,10
	.p2align 3
.L747:
	movq	64(%rsp), %rax
	cmpq	%rax, 8(%rcx)
	je	.L739
	addq	$1, %r13
	cmpq	%r14, %r13
	jne	.L692
	.p2align 4
	.p2align 3
.L748:
	movq	88(%rsp), %r13
	jmp	.L671
.L659:
	movq	16(%r13), %rsi
	leaq	144(%rsp), %rbp
	movq	%rbp, %rdi
	call	eval_expr
	movl	144(%rsp), %eax
	movdqa	160(%rsp), %xmm4
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm4, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	jmp	.L671
	.p2align 4,,10
	.p2align 3
.L746:
	movq	352(%rsp), %rax
	testq	%rax, %rax
	je	.L671
	cmpb	$0, (%rax)
	jne	.L679
	jmp	.L671
	.p2align 4,,10
	.p2align 3
.L735:
	movq	%rbp, %rsi
	leaq	.LC47(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L749:
	cmpq	$0, 296(%rsp)
	je	.L676
.L675:
	movl	40(%r13), %edx
	movq	32(%r13), %rsi
	leaq	144(%rsp), %rbp
	movq	32(%rsp), %rcx
	movq	%rbp, %rdi
	call	eval_stmts
	movl	144(%rsp), %eax
	movdqa	160(%rsp), %xmm7
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm7, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	movq	32(%rsp), %rax
	cmpb	$0, (%rax)
	je	.L671
	jmp	.L752
	.p2align 4,,10
	.p2align 3
.L750:
	cmpb	$0, (%rdx)
	je	.L676
	jmp	.L675
.L698:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	.L658
.L681:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC48(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L751:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	movq	%rbx, 392(%rsp)
	movq	%rbp, 400(%rsp)
	movq	%r12, 408(%rsp)
	movq	%r13, 416(%rsp)
	movq	%r14, 424(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE74:
	.size	eval_stmts, .-eval_stmts
	.section	.rodata.str1.8
	.align 8
.LC50:
	.string	"E_PRE: precondition failed in %s"
	.section	.rodata.str1.1
.LC51:
	.string	"E_FUEL: %s"
.LC52:
	.string	"E_POST: %s"
	.text
	.p2align 4
	.type	eval_fn, @function
eval_fn:
.LFB75:
	.cfi_startproc
	subq	$216, %rsp
	.cfi_def_cfa_offset 224
	movl	32(%rsi), %ecx
	movq	%r13, 192(%rsp)
	.cfi_offset 13, -32
	movq	%rdi, %r13
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	movl	env_n(%rip), %r14d
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	movq	%fs:40, %r15
	movq	%r15, 152(%rsp)
	movq	%rsi, %r15
	testl	%ecx, %ecx
	jle	.L754
	movq	%rbx, 168(%rsp)
	.cfi_offset 3, -56
	movq	%rdx, %rbx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	xorl	%ebp, %ebp
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rdx, %r12
	jmp	.L757
	.p2align 4,,10
	.p2align 3
.L786:
	movdqu	(%rbx), %xmm0
	movq	32(%rbx), %rax
	movaps	%xmm0, 112(%rsp)
	movdqu	16(%rbx), %xmm0
	movq	%rax, 144(%rsp)
	movaps	%xmm0, 128(%rsp)
.L756:
	movq	%rbp, %rax
	subq	$48, %rsp
	.cfi_def_cfa_offset 272
	addq	$1, %rbp
	addq	$40, %rbx
	movdqa	160(%rsp), %xmm0
	salq	$4, %rax
	addq	24(%r15), %rax
	movq	(%rax), %rdi
	movq	192(%rsp), %rax
	movups	%xmm0, (%rsp)
	movdqa	176(%rsp), %xmm0
	movq	%rax, 32(%rsp)
	movups	%xmm0, 16(%rsp)
	call	env_push
	addq	$48, %rsp
	.cfi_def_cfa_offset 224
	cmpl	%ebp, 32(%r15)
	jle	.L785
.L757:
	testq	%r12, %r12
	jne	.L786
	pxor	%xmm1, %xmm1
	movl	$0, 112(%rsp)
	movq	$0, 120(%rsp)
	movl	$0, 144(%rsp)
	movaps	%xmm1, 128(%rsp)
	jmp	.L756
	.p2align 4,,10
	.p2align 3
.L785:
	movq	168(%rsp), %rbx
	.cfi_restore 3
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r12
	.cfi_restore 12
.L754:
	movq	48(%r15), %rsi
	testq	%rsi, %rsi
	je	.L758
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L787
	movq	80(%rsp), %rdx
	cmpl	$2, 64(%rsp)
	jne	.L760
	testq	%rdx, %rdx
	jne	.L788
.L760:
	movq	8(%r15), %rsi
	leaq	.LC50(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
	.p2align 4,,10
	.p2align 3
.L787:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L760
.L758:
	cmpb	$0, 72(%r15)
	je	.L762
	cmpq	$0, 64(%r15)
	jle	.L789
.L762:
	movl	88(%r15), %edx
	movq	80(%r15), %rsi
	leaq	16(%rsp), %rdi
	leaq	15(%rsp), %rcx
	movb	$0, 15(%rsp)
	call	eval_stmts
	cmpq	$0, 56(%r15)
	je	.L763
	movl	$2, %edi
	call	aalloc
	subq	$48, %rsp
	.cfi_def_cfa_offset 272
	movl	$95, %edx
	movw	%dx, (%rax)
	movdqa	64(%rsp), %xmm0
	movq	%rax, %rdi
	movq	96(%rsp), %rdx
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movq	%rdx, 32(%rsp)
	movups	%xmm0, 16(%rsp)
	call	env_push
	movq	56(%r15), %rsi
	leaq	112(%rsp), %rdi
	addq	$48, %rsp
	.cfi_def_cfa_offset 224
	call	eval_expr
	movl	64(%rsp), %edx
	subl	$1, env_n(%rip)
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L790
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L765
	cmpl	$2, 64(%rsp)
	je	.L791
.L765:
	movq	8(%r15), %rsi
	leaq	.LC52(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
	.p2align 4,,10
	.p2align 3
.L790:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L765
.L763:
	movdqa	16(%rsp), %xmm0
	movq	48(%rsp), %rax
	movl	%r14d, env_n(%rip)
	movups	%xmm0, 0(%r13)
	movdqa	32(%rsp), %xmm0
	movq	%rax, 32(%r13)
	movups	%xmm0, 16(%r13)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L792
	movq	%r13, %rax
	movq	200(%rsp), %r14
	movq	192(%rsp), %r13
	movq	208(%rsp), %r15
	addq	$216, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L791:
	.cfi_restore_state
	cmpb	$0, (%rdx)
	jne	.L763
	jmp	.L765
.L788:
	cmpb	$0, (%rdx)
	jne	.L758
	jmp	.L760
.L789:
	movq	8(%r15), %rsi
	leaq	.LC51(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
.L792:
	.cfi_restore_state
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE75:
	.size	eval_fn, .-eval_fn
	.section	.rodata.str1.1
.LC53:
	.string	"line %d: ident"
.LC54:
	.string	"Unit"
.LC55:
	.string	"Int"
.LC56:
	.string	"Str"
.LC57:
	.string	"Bool"
.LC58:
	.string	"Float"
.LC59:
	.string	"List"
.LC60:
	.string	"line %d: expected %d got %d"
	.text
	.p2align 4
	.type	parse_ty, @function
parse_ty:
.LFB45:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$8, %rsp
	.cfi_def_cfa_offset 64
	movslq	tp(%rip), %rbp
	movq	toks(%rip), %r14
	movq	%rbp, %r13
	salq	$5, %rbp
	leaq	(%r14,%rbp), %rax
	movl	(%rax), %r12d
	cmpl	$1, %r12d
	jne	.L836
	movq	8(%rax), %rbx
	leal	1(%r13), %eax
	movl	%eax, tp(%rip)
	movzbl	(%rbx), %r15d
	cmpl	$85, %r15d
	jne	.L796
	cmpb	$0, 1(%rbx)
	jne	.L796
.L798:
	xorl	%r12d, %r12d
.L793:
	addq	$8, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	movl	%r12d, %eax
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
	.p2align 4,,10
	.p2align 3
.L796:
	.cfi_restore_state
	leaq	.LC54(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L798
	cmpl	$73, %r15d
	jne	.L800
	cmpb	$0, 1(%rbx)
	je	.L793
.L800:
	leaq	.LC55(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L793
	cmpl	$83, %r15d
	jne	.L803
	cmpb	$0, 1(%rbx)
	je	.L804
.L803:
	leaq	.LC56(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L804
	cmpl	$66, %r15d
	jne	.L806
	cmpb	$0, 1(%rbx)
	je	.L807
.L806:
	leaq	.LC57(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L807
	cmpl	$70, %r15d
	jne	.L809
	cmpb	$0, 1(%rbx)
	jne	.L809
.L810:
	movl	$4, %r12d
	jmp	.L793
	.p2align 4,,10
	.p2align 3
.L809:
	leaq	.LC58(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L810
	cmpl	$76, %r15d
	jne	.L816
	cmpb	$0, 1(%rbx)
	je	.L812
.L816:
	leaq	.LC59(%rip), %rsi
	movq	%rbx, %rdi
	movl	$6, %r12d
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L793
.L812:
	cmpl	$8, 32(%r14,%rbp)
	je	.L837
.L813:
	movl	$5, %r12d
	jmp	.L793
	.p2align 4,,10
	.p2align 3
.L804:
	movl	$2, %r12d
	jmp	.L793
	.p2align 4,,10
	.p2align 3
.L807:
	movl	$3, %r12d
	jmp	.L793
.L837:
	addl	$2, %r13d
	movl	%r13d, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %r14
	movl	(%r14), %ecx
	cmpl	$9, %ecx
	jne	.L838
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L813
.L836:
	movl	24(%rax), %esi
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L838:
	movl	24(%r14), %esi
	movl	$9, %edx
	leaq	.LC60(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE45:
	.size	parse_ty, .-parse_ty
	.section	.rodata.str1.1
.LC65:
	.string	"line %d: expr"
	.text
	.p2align 4
	.type	parse_primary, @function
parse_primary:
.LFB47:
	.cfi_startproc
	subq	$56, %rsp
	.cfi_def_cfa_offset 64
	movslq	tp(%rip), %rdx
	movq	%rbp, 24(%rsp)
	.cfi_offset 6, -40
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movq	%r12, 32(%rsp)
	.cfi_offset 12, -32
	leaq	0(%rbp,%rdx), %r12
	movq	%rbx, 16(%rsp)
	movl	(%r12), %ecx
	cmpl	$2, %ecx
	.cfi_offset 3, -48
	je	.L840
	cmpl	$3, %ecx
	je	.L874
	leaq	.LC25(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L875
	leaq	.LC26(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L876
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	leaq	0(%rbp,%rdx), %rsi
	movl	(%rsi), %eax
	cmpl	$8, %eax
	je	.L877
	cmpl	$1, %eax
	je	.L878
	cmpl	$4, %eax
	je	.L879
	movl	24(%rsi), %esi
	leaq	.LC65(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L875:
	.cfi_restore 14
	.cfi_restore 15
	movl	$88, %edi
	call	aalloc
	pxor	%xmm0, %xmm0
	movq	$0, 80(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 16(%rax)
	movups	%xmm0, 32(%rax)
	movups	%xmm0, 48(%rax)
	movups	%xmm0, 64(%rax)
	movabsq	$12884901896, %rax
	movq	%rax, (%rbx)
	movq	$1, 8(%rbx)
.L839:
	movq	%rbx, %rax
	movq	24(%rsp), %rbp
	movq	16(%rsp), %rbx
	movq	32(%rsp), %r12
	addq	$56, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L840:
	.cfi_restore_state
	addl	$1, %eax
	movl	$88, %edi
	movl	%eax, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 8(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 24(%rax)
	movups	%xmm0, 40(%rax)
	movups	%xmm0, 56(%rax)
	movups	%xmm0, 72(%rax)
	movabsq	$4294967296, %rax
	movq	%rax, (%rbx)
	movq	16(%r12), %rax
	movq	%rax, 8(%rbx)
	jmp	.L839
	.p2align 4,,10
	.p2align 3
.L874:
	addl	$1, %eax
	movl	$88, %edi
	movl	%eax, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 8(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 24(%rax)
	movups	%xmm0, 40(%rax)
	movups	%xmm0, 56(%rax)
	movups	%xmm0, 72(%rax)
	movabsq	$8589934593, %rax
	movq	%rax, (%rbx)
	movq	8(%r12), %rax
	movq	%rax, 16(%rbx)
	jmp	.L839
	.p2align 4,,10
	.p2align 3
.L876:
	movl	$88, %edi
	call	aalloc
	pxor	%xmm0, %xmm0
	movq	%rax, %rbx
	movups	%xmm0, 8(%rax)
	movups	%xmm0, 24(%rax)
	movups	%xmm0, 40(%rax)
	movups	%xmm0, 56(%rax)
	movups	%xmm0, 72(%rax)
	movabsq	$12884901896, %rax
	movq	%rax, (%rbx)
	jmp	.L839
	.p2align 4,,10
	.p2align 3
.L877:
	addl	$1, %ecx
	movl	$88, %edi
	movq	%rdx, 8(%rsp)
	movl	%ecx, tp(%rip)
	movl	%ecx, (%rsp)
	call	aalloc
	pxor	%xmm0, %xmm0
	movq	8(%rsp), %rdx
	movl	(%rsp), %ecx
	movups	%xmm0, 8(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 24(%rax)
	movups	%xmm0, 40(%rax)
	movups	%xmm0, 56(%rax)
	movups	%xmm0, 72(%rax)
	movabsq	$21474836487, %rax
	movq	%rax, (%rbx)
	cmpl	$9, 32(%rbp,%rdx)
	je	.L880
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	movl	$32, %esi
	.cfi_offset 14, -24
	movl	$4, %r14d
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	xorl	%r15d, %r15d
.L847:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L853:
	leaq	(%r12,%r15,8), %rdx
	movq	%rdx, (%rsp)
	call	parse_or
	movq	(%rsp), %rdx
	movq	%rax, (%rdx)
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	addq	%rbp, %rax
	movl	(%rax), %edx
	cmpl	$10, %edx
	je	.L881
	cmpl	$9, %edx
	jne	.L882
	leal	1(%r15), %edx
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	%rdx, %rbp
	salq	$3, %rdx
.L848:
	addl	$1, %ecx
	movq	%rdx, %rdi
	movq	%rdx, (%rsp)
	movl	%ecx, tp(%rip)
	call	aalloc
	movq	(%rsp), %rdx
	movq	%r12, %rsi
	movq	%rax, 72(%rbx)
	movq	%rax, %rdi
	call	memcpy@PLT
	movl	%ebp, 80(%rbx)
	movq	%r12, %rdi
	call	free@PLT
	jmp	.L839
	.p2align 4,,10
	.p2align 3
.L878:
	movl	32(%rbp,%rdx), %eax
	leal	1(%rcx), %ebx
	movq	8(%rsi), %r12
	movl	%ebx, tp(%rip)
	cmpl	$13, %eax
	je	.L883
.L855:
	cmpl	$4, %eax
	je	.L884
	movl	$88, %edi
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 4(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 20(%rax)
	movl	$0, 84(%rax)
	movl	$2, (%rax)
	movq	%r12, 16(%rax)
	movups	%xmm0, 36(%rax)
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 68(%rax)
	jmp	.L839
	.p2align 4,,10
	.p2align 3
.L879:
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rax, %rbx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %rbp
	movl	0(%rbp), %ecx
	cmpl	$5, %ecx
	jne	.L885
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L839
	.p2align 4,,10
	.p2align 3
.L880:
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L848
	.p2align 4,,10
	.p2align 3
.L883:
	movq	%r14, 40(%rsp)
	leaq	64(%rbp,%rdx), %r8
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L857:
	cmpl	$1, (%r8)
	jne	.L886
	movq	%r12, %rdi
	addl	$2, %ebx
	movq	8(%r8), %r15
	movq	%r8, (%rsp)
	movl	%ebx, tp(%rip)
	call	strlen@PLT
	leaq	2(%rax), %rdi
	call	aalloc
	movq	%r12, %rsi
	movq	%rax, %rdi
	movq	%rax, %r14
	call	stpcpy@PLT
	movq	%r15, %rdi
	movq	%rax, %r12
	movl	$46, %eax
	movw	%ax, (%r12)
	subq	%r14, %r12
	call	strlen@PLT
	leaq	2(%r12,%rax), %rdi
	call	aalloc
	movq	%r14, %rsi
	movq	%rax, %rdi
	movq	%rax, %r12
	call	stpcpy@PLT
	movq	%r15, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movq	(%rsp), %r8
	movl	32(%r8), %eax
	addq	$64, %r8
	cmpl	$13, %eax
	je	.L857
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L855
	.p2align 4,,10
	.p2align 3
.L884:
	leal	1(%rbx), %edx
	movl	$88, %edi
	movl	%edx, tp(%rip)
	movl	%edx, (%rsp)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 20(%rax)
	movq	%rax, %rbx
	movl	$0, 84(%rax)
	movl	$3, (%rax)
	movq	%r12, 24(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 36(%rax)
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 68(%rax)
	movslq	(%rsp), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$5, 0(%rbp,%rax)
	je	.L887
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	.cfi_offset 14, -24
	xorl	%r14d, %r14d
	movl	$32, %esi
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	movl	$4, %r15d
.L859:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L863:
	leaq	(%r12,%r14,8), %rdx
	movq	%rdx, (%rsp)
	call	parse_or
	movq	(%rsp), %rdx
	movq	%rax, (%rdx)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbp, %rax
	movl	(%rax), %ecx
	cmpl	$10, %ecx
	je	.L888
	cmpl	$5, %ecx
	jne	.L889
	leal	1(%r14), %ebp
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %rcx
	salq	$3, %rbp
.L860:
	addl	$1, %edx
	movq	%rbp, %rdi
	movl	%ecx, (%rsp)
	movl	%edx, tp(%rip)
	call	aalloc
	movq	%rbp, %rdx
	movq	%r12, %rsi
	movq	%rax, 32(%rbx)
	movq	%rax, %rdi
	call	memcpy@PLT
	movl	(%rsp), %ecx
	movq	%r12, %rdi
	movl	%ecx, 40(%rbx)
	call	free@PLT
	jmp	.L839
	.p2align 4,,10
	.p2align 3
.L881:
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	1(%r15), %rax
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	movq	%rax, %r15
	cmpl	%eax, %r14d
	jg	.L853
	leal	(%r14,%r14), %esi
	movl	%esi, %r14d
	salq	$3, %rsi
	jmp	.L847
	.p2align 4,,10
	.p2align 3
.L888:
	leaq	1(%r14), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, %r14
	cmpl	%eax, %r15d
	jg	.L863
	leal	(%r15,%r15), %esi
	movl	%esi, %r15d
	salq	$3, %rsi
	jmp	.L859
.L887:
	.cfi_restore 14
	.cfi_restore 15
	xorl	%ebp, %ebp
	xorl	%ecx, %ecx
	xorl	%r12d, %r12d
	jmp	.L860
.L885:
	movl	24(%rbp), %esi
	movl	$5, %edx
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	leaq	.LC60(%rip), %rdi
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L886:
	movl	24(%r8), %esi
	leal	1(%rbx), %edx
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, tp(%rip)
	call	die
.L882:
	movl	24(%rax), %esi
	movl	%edx, %ecx
	leaq	.LC60(%rip), %rdi
	xorl	%eax, %eax
	movl	$9, %edx
	call	die
.L889:
	movl	24(%rax), %eax
	movl	$5, %edx
	leaq	.LC60(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE47:
	.size	parse_primary, .-parse_primary
	.p2align 4
	.type	parse_mul, @function
parse_mul:
.LFB48:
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
	subq	$8, %rsp
	.cfi_def_cfa_offset 48
	call	parse_primary
	movq	toks(%rip), %rbp
	movq	%rax, %r12
	jmp	.L891
	.p2align 4,,10
	.p2align 3
.L897:
	cmpl	$33, %edx
	jne	.L896
	movl	$47, %r13d
.L892:
	addl	$1, %eax
	movl	$88, %edi
	movl	%eax, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%r12, 48(%rax)
	movq	%rbx, %r12
	movl	$4, (%rax)
	movb	%r13b, 64(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	call	parse_primary
	movl	$1, 4(%rbx)
	movq	%rax, 56(%rbx)
.L891:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$32, %edx
	jne	.L897
	movl	$42, %r13d
	jmp	.L892
	.p2align 4,,10
	.p2align 3
.L896:
	addq	$8, %rsp
	.cfi_def_cfa_offset 40
	movq	%r12, %rax
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%rbp
	.cfi_def_cfa_offset 24
	popq	%r12
	.cfi_def_cfa_offset 16
	popq	%r13
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE48:
	.size	parse_mul, .-parse_mul
	.p2align 4
	.type	parse_add, @function
parse_add:
.LFB49:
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
	subq	$8, %rsp
	.cfi_def_cfa_offset 48
	call	parse_mul
	movq	toks(%rip), %rbp
	movq	%rax, %r12
	jmp	.L899
	.p2align 4,,10
	.p2align 3
.L905:
	cmpl	$31, %edx
	jne	.L904
	movl	$45, %r13d
.L900:
	addl	$1, %eax
	movl	$88, %edi
	movl	%eax, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%r12, 48(%rax)
	movq	%rbx, %r12
	movl	$4, (%rax)
	movb	%r13b, 64(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	call	parse_mul
	movl	$1, 4(%rbx)
	movq	%rax, 56(%rbx)
.L899:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$30, %edx
	jne	.L905
	movl	$43, %r13d
	jmp	.L900
	.p2align 4,,10
	.p2align 3
.L904:
	addq	$8, %rsp
	.cfi_def_cfa_offset 40
	movq	%r12, %rax
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%rbp
	.cfi_def_cfa_offset 24
	popq	%r12
	.cfi_def_cfa_offset 16
	popq	%r13
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE49:
	.size	parse_add, .-parse_add
	.p2align 4
	.type	parse_cmp, @function
parse_cmp:
.LFB50:
	.cfi_startproc
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	call	parse_add
	movq	%rax, %rbp
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	toks(%rip), %rax
	movl	(%rax), %eax
	cmpl	$23, %eax
	je	.L909
	cmpl	$24, %eax
	je	.L910
	cmpl	$21, %eax
	je	.L911
	cmpl	$20, %eax
	je	.L912
	cmpl	$25, %eax
	je	.L913
	movq	%rbp, %rbx
	movl	$71, %r12d
	cmpl	$26, %eax
	je	.L907
	movq	%rbx, %rax
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L909:
	.cfi_restore_state
	movl	$61, %r12d
.L907:
	addl	$1, %edx
	movl	$88, %edi
	movl	%edx, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movq	%rax, %rbx
	movb	%r12b, 64(%rax)
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%rbp, 48(%rax)
	movl	$5, (%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	call	parse_add
	movl	$3, 4(%rbx)
	movq	%rax, 56(%rbx)
	movq	%rbx, %rax
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L911:
	.cfi_restore_state
	movl	$60, %r12d
	jmp	.L907
	.p2align 4,,10
	.p2align 3
.L910:
	movl	$33, %r12d
	jmp	.L907
	.p2align 4,,10
	.p2align 3
.L912:
	movl	$62, %r12d
	jmp	.L907
	.p2align 4,,10
	.p2align 3
.L913:
	movl	$76, %r12d
	jmp	.L907
	.cfi_endproc
.LFE50:
	.size	parse_cmp, .-parse_cmp
	.p2align 4
	.type	parse_and, @function
parse_and:
.LFB51:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	call	parse_cmp
	movq	toks(%rip), %rsi
	movq	%rax, %rdx
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	cmpl	$35, (%rsi,%rax)
	je	.L917
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L917:
	.cfi_restore_state
	addl	$1, %ecx
	movl	$88, %edi
	movq	%rsi, 8(%rsp)
	movq	%rdx, (%rsp)
	movl	%ecx, tp(%rip)
	call	aalloc
	movq	(%rsp), %rcx
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%rcx, 48(%rax)
	movl	$5, (%rax)
	movb	$38, 64(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	movq	%rax, (%rsp)
	call	parse_cmp
	movq	(%rsp), %rdx
	movq	8(%rsp), %rsi
	movq	%rax, 56(%rdx)
	movslq	tp(%rip), %rax
	movl	$3, 4(%rdx)
	movq	%rax, %rcx
	salq	$5, %rax
	cmpl	$35, (%rsi,%rax)
	je	.L917
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE51:
	.size	parse_and, .-parse_and
	.p2align 4
	.type	parse_or, @function
parse_or:
.LFB52:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	call	parse_and
	movq	toks(%rip), %rsi
	movq	%rax, %rdx
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	cmpl	$36, (%rsi,%rax)
	je	.L923
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L923:
	.cfi_restore_state
	addl	$1, %ecx
	movl	$88, %edi
	movq	%rsi, 8(%rsp)
	movq	%rdx, (%rsp)
	movl	%ecx, tp(%rip)
	call	aalloc
	movq	(%rsp), %rcx
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%rcx, 48(%rax)
	movl	$5, (%rax)
	movb	$124, 64(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	movq	%rax, (%rsp)
	call	parse_and
	movq	(%rsp), %rdx
	movq	8(%rsp), %rsi
	movq	%rax, 56(%rdx)
	movslq	tp(%rip), %rax
	movl	$3, 4(%rdx)
	movq	%rax, %rcx
	salq	$5, %rax
	cmpl	$36, (%rsi,%rax)
	je	.L923
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE52:
	.size	parse_or, .-parse_or
	.section	.rodata.str1.1
.LC67:
	.string	"return"
.LC68:
	.string	"while"
.LC69:
	.string	"if"
.LC70:
	.string	"match"
.LC71:
	.string	"line %d: match pat"
.LC72:
	.string	"=>"
.LC73:
	.string	"line %d: match arm >"
.LC74:
	.string	"for"
.LC75:
	.string	"in"
.LC76:
	.string	"let"
	.text
	.p2align 4
	.type	parse_one_stmt, @function
parse_one_stmt:
.LFB54:
	.cfi_startproc
	subq	$424, %rsp
	.cfi_def_cfa_offset 432
	pxor	%xmm0, %xmm0
	movq	%rbx, 376(%rsp)
	.cfi_offset 3, -56
	movq	%fs:40, %rbx
	movq	%rbx, 360(%rsp)
	movq	%rdi, %rbx
	leaq	.LC67(%rip), %rdi
	movaps	%xmm0, 96(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 128(%rsp)
	movaps	%xmm0, 144(%rsp)
	movaps	%xmm0, 160(%rsp)
	movaps	%xmm0, 176(%rsp)
	movaps	%xmm0, 192(%rsp)
	movaps	%xmm0, 208(%rsp)
	call	match_id
	testb	%al, %al
	jne	.L929
	movslq	tp(%rip), %rdx
	movq	%rbp, 384(%rsp)
	.cfi_offset 6, -48
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$17, %edx
	je	.L930
	cmpl	$14, %edx
	je	.L1005
	leaq	.LC68(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L934
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$16, 0(%rbp,%rdx)
	je	.L1006
	leaq	.LC69(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L941
	movslq	%eax, %rdx
	movq	%r12, 392(%rsp)
	salq	$5, %rdx
	cmpl	$15, 0(%rbp,%rdx)
	.cfi_offset 12, -40
	je	.L1007
	leaq	.LC70(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L952
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L951:
	call	parse_or
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$6, %ecx
	jne	.L1008
	leaq	32(%rbp,%rax), %rsi
	addl	$1, %edx
	xorl	%r12d, %r12d
	movl	(%rsi), %eax
	movl	%edx, tp(%rip)
	cmpl	$7, %eax
	je	.L1009
	movl	$0, 48(%rsp)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
.L954:
	testl	%eax, %eax
	je	.L1010
	cmpl	$2, %eax
	je	.L1011
	cmpl	$1, %eax
	jne	.L958
	movl	$88, %edi
	movq	%rsi, (%rsp)
	movl	%edx, 16(%rsp)
	call	aalloc
	movq	(%rsp), %rsi
	pxor	%xmm0, %xmm0
	movl	16(%rsp), %edx
	movl	$0, 84(%rax)
	movq	%rax, %rcx
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 36(%rax)
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 68(%rax)
	cmpl	$1, (%rsi)
	movl	$2, (%rax)
	jne	.L1004
	movq	8(%rsi), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, 16(%rcx)
.L957:
	movslq	%edx, %rax
	salq	$5, %rax
	movl	0(%rbp,%rax), %eax
	cmpl	$20, %eax
	je	.L1000
	cmpl	$29, %eax
	je	.L1000
	leaq	.LC72(%rip), %rdi
	movq	%rcx, (%rsp)
	call	match_id
	movl	tp(%rip), %edx
	movq	(%rsp), %rcx
	testb	%al, %al
	jne	.L962
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	je	.L1000
	movl	24(%rax), %esi
	leaq	.LC73(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L930:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movl	%eax, tp(%rip)
.L929:
	call	parse_or
	movl	$3, 96(%rsp)
	movq	%rax, 112(%rsp)
.L933:
	movdqa	96(%rsp), %xmm0
	movups	%xmm0, (%rbx)
	movdqa	112(%rsp), %xmm0
	movups	%xmm0, 16(%rbx)
	movdqa	128(%rsp), %xmm0
	movups	%xmm0, 32(%rbx)
	movdqa	144(%rsp), %xmm0
	movups	%xmm0, 48(%rbx)
	movdqa	160(%rsp), %xmm0
	movups	%xmm0, 64(%rbx)
	movdqa	176(%rsp), %xmm0
	movups	%xmm0, 80(%rbx)
	movdqa	192(%rsp), %xmm0
	movups	%xmm0, 96(%rbx)
	movdqa	208(%rsp), %xmm0
	movups	%xmm0, 112(%rbx)
	movq	360(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1012
	movq	%rbx, %rax
	movq	376(%rsp), %rbx
	addq	$424, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1005:
	.cfi_def_cfa_offset 432
	.cfi_offset 6, -48
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L934:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1013
	call	parse_or
.L939:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$5, 96(%rsp)
	call	parse_block_into
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L933
	.p2align 4,,10
	.p2align 3
.L1013:
	.cfi_restore_state
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1001
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1014
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L939
	.p2align 4,,10
	.p2align 3
.L1006:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L941:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1015
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
	call	parse_or
.L946:
	leaq	136(%rsp), %rsi
	leaq	128(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$4, 96(%rsp)
	call	parse_block_into
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$11, 0(%rbp,%rax)
	je	.L1016
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	leaq	.LC49(%rip), %rdi
	movq	120(%rsp), %rdx
	movq	192(%rsp), %r12
	movdqa	176(%rsp), %xmm1
	movl	200(%rsp), %ebp
	movl	%ecx, 56(%rsp)
	movdqa	208(%rsp), %xmm0
	movq	%rdx, 48(%rsp)
	movaps	%xmm2, 32(%rsp)
	movaps	%xmm1, 16(%rsp)
	movaps	%xmm0, (%rsp)
	call	match_id
	movdqa	(%rsp), %xmm0
	movq	48(%rsp), %rdx
	testb	%al, %al
	movdqa	16(%rsp), %xmm1
	movdqa	32(%rsp), %xmm2
	movl	56(%rsp), %ecx
	je	.L949
.L948:
	leaq	152(%rsp), %rsi
	leaq	144(%rsp), %rdi
	call	parse_block_into
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	movq	120(%rsp), %rdx
	movq	192(%rsp), %r12
	movdqa	176(%rsp), %xmm1
	movl	200(%rsp), %ebp
	movdqa	208(%rsp), %xmm0
.L949:
	movq	%r12, 192(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movl	%ebp, 200(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movl	%ecx, 96(%rsp)
	movq	%rdx, 120(%rsp)
	movups	%xmm2, 104(%rsp)
	movaps	%xmm1, 176(%rsp)
	movaps	%xmm0, 208(%rsp)
	jmp	.L933
	.p2align 4,,10
	.p2align 3
.L1000:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
.L962:
	movslq	%edx, %rdx
	movq	%rcx, (%rsp)
	salq	$5, %rdx
	cmpl	$6, 0(%rbp,%rdx)
	je	.L1017
	leaq	224(%rsp), %rdi
	call	parse_one_stmt
	movl	$128, %edi
	call	aalloc
	movq	(%rsp), %rcx
	movl	$1, %r8d
	movdqa	224(%rsp), %xmm0
	movq	%rax, %rdx
	movups	%xmm0, (%rax)
	movdqa	240(%rsp), %xmm0
	movups	%xmm0, 16(%rax)
	movdqa	256(%rsp), %xmm0
	movups	%xmm0, 32(%rax)
	movdqa	272(%rsp), %xmm0
	movups	%xmm0, 48(%rax)
	movdqa	288(%rsp), %xmm0
	movups	%xmm0, 64(%rax)
	movdqa	304(%rsp), %xmm0
	movups	%xmm0, 80(%rax)
	movdqa	320(%rsp), %xmm0
	movups	%xmm0, 96(%rax)
	movdqa	336(%rsp), %xmm0
	movups	%xmm0, 112(%rax)
.L965:
	movl	48(%rsp), %eax
	cmpl	%r12d, %eax
	jg	.L966
	testl	%eax, %eax
	je	.L989
	addl	%eax, %eax
	movl	%eax, 48(%rsp)
	cltq
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, (%rsp)
.L967:
	movq	%r15, %rdi
	movl	%r8d, 68(%rsp)
	movq	%rcx, 56(%rsp)
	movq	%rdx, 32(%rsp)
	movq	%rsi, 16(%rsp)
	call	realloc@PLT
	movq	16(%rsp), %rsi
	movq	%r14, %rdi
	movq	%rax, %r15
	call	realloc@PLT
	movq	(%rsp), %rsi
	movq	%r13, %rdi
	movq	%rax, %r14
	call	realloc@PLT
	movl	68(%rsp), %r8d
	movq	56(%rsp), %rcx
	movq	32(%rsp), %rdx
	movq	%rax, %r13
.L966:
	movslq	tp(%rip), %rsi
	movq	%rdx, (%r14,%r12,8)
	movq	%rcx, (%r15,%r12,8)
	movq	%rsi, %rdx
	salq	$5, %rsi
	movl	%r8d, 0(%r13,%r12,4)
	addq	%rbp, %rsi
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	.L968
	addq	$1, %r12
	jmp	.L954
	.p2align 4,,10
	.p2align 3
.L1017:
	leaq	92(%rsp), %rsi
	leaq	224(%rsp), %rdi
	call	parse_block_into
	movl	92(%rsp), %r8d
	movq	(%rsp), %rcx
	movq	224(%rsp), %rdx
	jmp	.L965
	.p2align 4,,10
	.p2align 3
.L952:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	cmpl	$18, 0(%rbp,%rdx)
	je	.L1018
	leaq	.LC74(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L973
	movl	tp(%rip), %eax
.L972:
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	0(%rbp,%rcx), %rsi
	movl	(%rsi), %edi
	cmpl	$1, -32(%rbp,%rcx)
	je	.L1019
	cmpl	$1, %edi
	jne	.L1020
	leaq	32(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$19, %ecx
	jne	.L1021
	addl	$2, %eax
	movq	8(%rsi), %r12
	movl	%eax, tp(%rip)
	call	parse_or
.L978:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%r12, 208(%rsp)
	movl	$7, 96(%rsp)
	movq	%rax, 216(%rsp)
	call	parse_block_into
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	392(%rsp), %r12
	.cfi_restore 12
	jmp	.L933
	.p2align 4,,10
	.p2align 3
.L1011:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	$88, %edi
	movq	%rsi, 16(%rsp)
	movl	%edx, tp(%rip)
	movl	%edx, (%rsp)
	call	aalloc
	movq	16(%rsp), %rsi
	pxor	%xmm0, %xmm0
	movl	(%rsp), %edx
	movl	$0, 84(%rax)
	movq	%rax, %rcx
	movl	$0, (%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 36(%rax)
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 68(%rax)
	movq	16(%rsi), %rax
	movq	%rax, 8(%rcx)
	jmp	.L957
	.p2align 4,,10
	.p2align 3
.L1015:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1001
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	movq	%r12, 392(%rsp)
	cmpl	$5, %esi
	.cfi_offset 12, -40
	jne	.L1003
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L946
	.p2align 4,,10
	.p2align 3
.L989:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	$16, (%rsp)
	movl	$32, %esi
	movl	$4, 48(%rsp)
	jmp	.L967
	.p2align 4,,10
	.p2align 3
.L973:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC76(%rip), %rdi
	call	match_id
	movl	%eax, %esi
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rcx
	movl	(%rcx), %r12d
	testb	%sil, %sil
	jne	.L1022
	cmpl	$1, %r12d
	jne	.L984
	movl	32(%rbp,%rax), %eax
	leal	-27(%rax), %esi
	cmpl	$1, %esi
	jbe	.L1023
.L984:
	call	parse_or
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rax, 112(%rsp)
	jmp	.L933
	.p2align 4,,10
	.p2align 3
.L1007:
	.cfi_restore_state
	addl	$1, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	movl	%eax, tp(%rip)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L951
	.p2align 4,,10
	.p2align 3
.L1016:
	.cfi_restore_state
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L948
	.p2align 4,,10
	.p2align 3
.L968:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	1(%r12), %eax
	movq	%rax, %r9
	leaq	0(,%rax,8), %rbp
	leaq	0(,%rax,4), %r12
.L955:
	addl	$1, %edx
	movq	%rbp, %rdi
	movl	%r9d, 48(%rsp)
	movl	%edx, tp(%rip)
	call	aalloc
	movq	%rbp, %rdx
	movq	%r15, %rsi
	movq	%rax, %rdi
	movq	%rax, 16(%rsp)
	call	memcpy@PLT
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	movq	%r14, %rsi
	movq	%rax, %rdi
	movq	%rax, (%rsp)
	call	memcpy@PLT
	movq	%r12, %rdi
	call	aalloc
	movq	%r12, %rdx
	movq	%r13, %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	memcpy@PLT
	movq	%r15, %rdi
	call	free@PLT
	movq	%r14, %rdi
	call	free@PLT
	movq	%r13, %rdi
	call	free@PLT
	movq	72(%rsp), %rax
	movq	16(%rsp), %r8
	movq	%rbp, 192(%rsp)
	movq	(%rsp), %rcx
	movl	48(%rsp), %r9d
	movl	$6, 96(%rsp)
	movq	%rax, 120(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%r8, 176(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rcx, 184(%rsp)
	movq	400(%rsp), %r13
	.cfi_restore 13
	movl	%r9d, 200(%rsp)
	movq	408(%rsp), %r14
	.cfi_restore 14
	movq	416(%rsp), %r15
	.cfi_restore 15
	jmp	.L933
	.p2align 4,,10
	.p2align 3
.L1018:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L972
	.p2align 4,,10
	.p2align 3
.L1019:
	cmpl	$4, %edi
	jne	.L1024
	leaq	32(%rbp,%rcx), %rdx
	cmpl	$1, (%rdx)
	jne	.L1025
	addl	$2, %eax
	leaq	.LC75(%rip), %rdi
	movq	8(%rdx), %r12
	movl	%eax, tp(%rip)
	call	match_id
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1003
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L978
.L1009:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	xorl	%r9d, %r9d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L955
.L1022:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	cmpl	$1, %r12d
	jne	.L1026
	leaq	32(%rbp,%rax), %rsi
	movl	(%rsi), %eax
	cmpl	$27, %eax
	jne	.L1027
	movq	8(%rcx), %rbp
	addl	$2, %edx
	movl	%edx, tp(%rip)
	call	parse_or
	movq	%rbp, 104(%rsp)
	movq	392(%rsp), %r12
	.cfi_remember_state
	.cfi_restore 12
	movl	$1, 96(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L933
.L1023:
	.cfi_restore_state
	movq	8(%rcx), %rbp
	addl	$2, %edx
	cmpl	$28, %eax
	je	.L986
	movl	$2, %r12d
.L986:
	movl	%edx, tp(%rip)
	call	parse_or
	movl	%r12d, 96(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rbp, 104(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L933
.L1012:
	movq	%rbp, 384(%rsp)
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L1001:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	movl	$4, %edx
	leaq	.LC60(%rip), %rdi
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1020:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1004:
	movl	24(%rsi), %esi
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1014:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
.L1003:
	movl	24(%rdx), %eax
	movl	%esi, %ecx
	movl	$5, %edx
	leaq	.LC60(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L958:
	movl	24(%rsi), %esi
	leaq	.LC71(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1010:
	movl	24(%rsi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC60(%rip), %rdi
	call	die
.L1027:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %edx
	movl	24(%rsi), %esi
	movl	%eax, %ecx
	leaq	.LC60(%rip), %rdi
	movl	%edx, tp(%rip)
	xorl	%eax, %eax
	movl	$27, %edx
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1026:
	.cfi_restore_state
	movl	24(%rcx), %esi
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1025:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC53(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, tp(%rip)
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1024:
	.cfi_restore_state
	movl	24(%rsi), %esi
	movl	%edi, %ecx
	movl	$4, %edx
	xorl	%eax, %eax
	leaq	.LC60(%rip), %rdi
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1021:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC60(%rip), %rdi
	movl	$19, %edx
	movl	%eax, tp(%rip)
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1008:
	movl	24(%rsi), %esi
	movl	$6, %edx
	leaq	.LC60(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE54:
	.size	parse_one_stmt, .-parse_one_stmt
	.p2align 4
	.type	parse_block_into, @function
parse_block_into:
.LFB55:
	.cfi_startproc
	subq	$88, %rsp
	.cfi_def_cfa_offset 96
	movslq	tp(%rip), %rax
	movq	%r12, 56(%rsp)
	.cfi_offset 12, -40
	movq	toks(%rip), %r12
	movq	%r15, 80(%rsp)
	movq	%rdi, 8(%rsp)
	.cfi_offset 15, -16
	movq	%fs:40, %r15
	movq	%r15, 24(%rsp)
	movq	%rsi, %r15
	movq	%rax, %rsi
	salq	$5, %rax
	leaq	(%r12,%rax), %rdx
	movl	(%rdx), %ecx
	movq	%rbx, 40(%rsp)
	movq	%rbp, 48(%rsp)
	movq	%r13, 64(%rsp)
	cmpl	$6, %ecx
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 13, -32
	jne	.L1045
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	movl	(%rdi), %eax
	movl	%esi, tp(%rip)
	xorl	%ebx, %ebx
	cmpl	$7, %eax
	je	.L1031
	movq	%r14, 72(%rsp)
	testl	%eax, %eax
	.cfi_offset 14, -24
	je	.L1034
	xorl	%ebx, %ebx
	movl	$1024, %esi
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	movq	%rbx, %rdi
	movl	$8, %ebp
	call	realloc@PLT
	movq	%rax, %rbx
.L1036:
	movq	%r14, %rdi
	salq	$7, %rdi
	addq	%rbx, %rdi
	call	parse_one_stmt
	movslq	tp(%rip), %rax
	movq	%rax, %rsi
	salq	$5, %rax
	leaq	(%r12,%rax), %rdi
	movl	(%rdi), %ecx
	cmpl	$12, %ecx
	je	.L1046
	cmpl	$7, %ecx
	je	.L1033
.L1047:
	testl	%ecx, %ecx
	je	.L1034
	addq	$1, %r14
	movl	%r14d, %r13d
	cmpl	%r14d, %ebp
	jg	.L1036
	leal	(%rbp,%rbp), %esi
	movq	%rbx, %rdi
	movq	%rsi, %rbp
	salq	$7, %rsi
	call	realloc@PLT
	movq	%rax, %rbx
	jmp	.L1036
	.p2align 4,,10
	.p2align 3
.L1046:
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	movl	(%rdi), %ecx
	movl	%esi, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1047
.L1033:
	leal	1(%r13), %ebp
	movq	72(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %r13
	salq	$7, %rbp
.L1031:
	addl	$1, %esi
	movq	%rbp, %rdi
	movl	%esi, tp(%rip)
	call	aalloc
	movq	8(%rsp), %rdx
	movq	%rbx, %rsi
	movq	%rax, %rdi
	movq	%rax, (%rdx)
	movq	%rbp, %rdx
	call	memcpy@PLT
	movl	%r13d, (%r15)
	movq	24(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1048
	movq	48(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	64(%rsp), %r13
	.cfi_restore 13
	movq	%rbx, %rdi
	movq	56(%rsp), %r12
	movq	40(%rsp), %rbx
	.cfi_restore 3
	movq	80(%rsp), %r15
	addq	$88, %rsp
	.cfi_def_cfa_offset 8
	jmp	free@PLT
.L1045:
	.cfi_restore_state
	movl	24(%rdx), %esi
	leaq	.LC60(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	movq	%r14, 72(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L1048:
	.cfi_restore_state
	movq	%r14, 72(%rsp)
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L1034:
	movl	24(%rdi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC60(%rip), %rdi
	call	die
	.cfi_endproc
.LFE55:
	.size	parse_block_into, .-parse_block_into
	.section	.rodata.str1.1
.LC77:
	.string	"post"
.LC78:
	.string	"fuel"
.LC79:
	.string	"fuel int"
.LC80:
	.string	"line %d: bad contract"
.LC81:
	.string	"pre"
	.text
	.p2align 4
	.type	parse_fn, @function
parse_fn:
.LFB56:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	pxor	%xmm0, %xmm0
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$168, %rsp
	.cfi_def_cfa_offset 224
	movslq	tp(%rip), %rdx
	movq	toks(%rip), %r13
	movq	%fs:40, %rax
	movq	%rax, 152(%rsp)
	xorl	%eax, %eax
	movq	cur_mod(%rip), %rax
	movaps	%xmm0, 64(%rsp)
	movaps	%xmm0, 80(%rsp)
	movq	%rax, 48(%rsp)
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	0(%r13,%rdx), %rcx
	movb	%dil, 64(%rsp)
	movaps	%xmm0, 96(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 128(%rsp)
	cmpl	$1, (%rcx)
	jne	.L1058
	movq	8(%rcx), %rcx
	leal	1(%rax), %esi
	movl	%esi, tp(%rip)
	leaq	32(%r13,%rdx), %rsi
	movq	%rcx, 56(%rsp)
	movl	(%rsi), %ecx
	cmpl	$4, %ecx
	jne	.L1101
	leaq	64(%r13,%rdx), %rcx
	addl	$2, %eax
	movl	(%rcx), %edx
	movl	%eax, tp(%rip)
	cmpl	$5, %edx
	je	.L1084
	cmpl	$1, %edx
	jne	.L1058
	xorl	%r14d, %r14d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1053:
	leal	1(%rax), %edi
	movslq	%edi, %rdx
	salq	$5, %rdx
	addq	%r13, %rdx
	movl	(%rdx), %esi
	cmpl	$11, %esi
	jne	.L1102
	addl	$2, %eax
	movq	8(%rcx), %r12
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %r15d
	cmpl	%r14d, %ebp
	jg	.L1055
	testl	%ebp, %ebp
	je	.L1086
	leal	(%rbp,%rbp), %esi
	movq	%rsi, %rbp
	salq	$4, %rsi
.L1056:
	movq	%rbx, %rdi
	call	realloc@PLT
	movq	%rax, %rbx
.L1055:
	movslq	tp(%rip), %rdx
	movq	%r14, %rax
	pxor	%xmm0, %xmm0
	salq	$4, %rax
	movups	%xmm0, (%rbx,%rax)
	movq	%r12, (%rbx,%rax)
	movl	%r15d, 8(%rbx,%rax)
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	0(%r13,%rdx), %rsi
	movl	(%rsi), %ecx
	cmpl	$10, %ecx
	je	.L1103
	cmpl	$5, %ecx
	jne	.L1104
	leal	1(%r14), %ebp
	movq	%rbp, %r14
	salq	$4, %rbp
.L1052:
	leal	1(%rax), %r12d
	movslq	%r12d, %r15
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	cmpl	$20, %edx
	je	.L1060
	cmpl	$29, %edx
	je	.L1060
	movl	%r12d, tp(%rip)
.L1061:
	subl	$33, %edx
	cmpl	$1, %edx
	jbe	.L1105
.L1062:
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	movq	%rax, %rdi
	movq	%rax, 72(%rsp)
	call	memcpy@PLT
	movq	%rbx, %rdi
	movl	%r14d, 80(%rsp)
	call	free@PLT
	movq	$1000000, 112(%rsp)
	cmpl	$14, (%r15)
	je	.L1067
.L1068:
	leaq	128(%rsp), %rdi
	leaq	136(%rsp), %rsi
	call	parse_block_into
	movl	fn_cap(%rip), %eax
	movq	72(%rsp), %rcx
	movslq	nfns(%rip), %rdx
	movdqa	48(%rsp), %xmm1
	movzbl	64(%rsp), %r8d
	movzbl	88(%rsp), %r14d
	movq	80(%rsp), %r15
	movdqa	96(%rsp), %xmm0
	movq	112(%rsp), %r13
	movzbl	120(%rsp), %r12d
	movq	128(%rsp), %rbp
	movl	136(%rsp), %ebx
	movq	fns(%rip), %rdi
	cmpl	%eax, %edx
	jl	.L1081
	testl	%eax, %eax
	je	.L1087
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$5, %rsi
.L1082:
	movl	%edx, 44(%rsp)
	movb	%r8b, 43(%rsp)
	movq	%rcx, 32(%rsp)
	movaps	%xmm0, 16(%rsp)
	movaps	%xmm1, (%rsp)
	movl	%eax, fn_cap(%rip)
	call	realloc@PLT
	movslq	44(%rsp), %rdx
	movdqa	(%rsp), %xmm1
	movq	%rax, fns(%rip)
	movdqa	16(%rsp), %xmm0
	movq	%rax, %rdi
	movzbl	43(%rsp), %r8d
	movq	32(%rsp), %rcx
.L1081:
	leal	1(%rdx), %eax
	leaq	(%rdx,%rdx,2), %rdx
	salq	$5, %rdx
	movl	%eax, nfns(%rip)
	movb	%r8b, 16(%rdi,%rdx)
	movq	%rcx, 24(%rdi,%rdx)
	movq	%r15, 32(%rdi,%rdx)
	movb	%r14b, 40(%rdi,%rdx)
	movq	%r13, 64(%rdi,%rdx)
	movb	%r12b, 72(%rdi,%rdx)
	movq	%rbp, 80(%rdi,%rdx)
	movl	%ebx, 88(%rdi,%rdx)
	movups	%xmm1, (%rdi,%rdx)
	movups	%xmm0, 48(%rdi,%rdx)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1106
	addq	$168, %rsp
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
	.p2align 4,,10
	.p2align 3
.L1103:
	.cfi_restore_state
	addl	$1, %eax
	leaq	32(%r13,%rdx), %rcx
	addq	$1, %r14
	movl	%eax, tp(%rip)
	cmpl	$1, (%rcx)
	je	.L1053
.L1058:
	movl	24(%rcx), %esi
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1086:
	movl	$64, %esi
	movl	$4, %ebp
	jmp	.L1056
	.p2align 4,,10
	.p2align 3
.L1107:
	leaq	.LC77(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1072
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1098
	addl	$1, %edx
	movl	%edx, tp(%rip)
	call	parse_or
	movq	%rax, %rdx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$7, %ecx
	jne	.L1100
	movq	%rdx, 104(%rsp)
	addl	$1, %r12d
.L1071:
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	cmpl	$14, 0(%r13,%rax)
	jne	.L1068
.L1067:
	addl	$1, %r12d
	leaq	.LC81(%rip), %rdi
	movl	%r12d, tp(%rip)
	call	match_id
	testb	%al, %al
	je	.L1107
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1098
	addl	$1, %edx
	movl	%edx, tp(%rip)
	call	parse_or
	movq	%rax, %rdx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$7, %ecx
	jne	.L1100
	movq	%rdx, 96(%rsp)
	addl	$1, %r12d
	jmp	.L1071
	.p2align 4,,10
	.p2align 3
.L1105:
	addl	$1, %r12d
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	leaq	0(%r13,%rax), %r15
	cmpl	$1, (%r15)
	jne	.L1062
	leaq	64(%r13,%rax), %rax
	.p2align 4
	.p2align 3
.L1066:
	movq	8(%r15), %rdx
	cmpb	$105, (%rdx)
	jne	.L1064
	cmpb	$111, 1(%rdx)
	jne	.L1064
	cmpb	$0, 2(%rdx)
	jne	.L1064
	movb	$1, 88(%rsp)
.L1064:
	movq	%rax, %r15
	cmpl	$10, -32(%rax)
	je	.L1065
	addl	$1, %r12d
	subq	$32, %r15
	movl	%r12d, tp(%rip)
	jmp	.L1062
	.p2align 4,,10
	.p2align 3
.L1065:
	addl	$2, %r12d
	addq	$64, %rax
	movl	%r12d, tp(%rip)
	cmpl	$1, -64(%rax)
	je	.L1066
	jmp	.L1062
	.p2align 4,,10
	.p2align 3
.L1060:
	addl	$2, %eax
	movl	%eax, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %r15
	movl	%eax, 84(%rsp)
	movq	%r15, %r12
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	jmp	.L1061
	.p2align 4,,10
	.p2align 3
.L1084:
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L1052
	.p2align 4,,10
	.p2align 3
.L1087:
	movl	$3072, %esi
	movl	$32, %eax
	jmp	.L1082
	.p2align 4,,10
	.p2align 3
.L1072:
	leaq	.LC78(%rip), %rdi
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	leaq	0(%r13,%rax), %rdx
	testb	%cl, %cl
	je	.L1075
	movl	(%rdx), %ecx
	cmpl	$6, %ecx
	jne	.L1108
	leal	1(%r12), %edx
	movl	%edx, tp(%rip)
	leaq	32(%r13,%rax), %rdx
	cmpl	$2, (%rdx)
	jne	.L1109
	movq	16(%rdx), %rdx
	leaq	64(%r13,%rax), %rax
	movb	$1, 120(%rsp)
	movl	(%rax), %ecx
	movq	%rdx, 112(%rsp)
	leal	2(%r12), %edx
	movl	%edx, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1100
	addl	$3, %r12d
	jmp	.L1071
.L1102:
	movl	24(%rdx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC60(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1104:
	movl	24(%rsi), %esi
	movl	$5, %edx
	leaq	.LC60(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1101:
	movl	24(%rsi), %esi
	movl	$4, %edx
	leaq	.LC60(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1106:
	call	__stack_chk_fail@PLT
.L1098:
	movl	24(%rax), %esi
	movl	$6, %edx
	leaq	.LC60(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1100:
	movl	24(%rax), %esi
	movl	$7, %edx
	leaq	.LC60(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1109:
	leaq	.LC79(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1108:
	movl	24(%rdx), %esi
	leaq	.LC60(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	call	die
.L1075:
	movl	24(%rdx), %esi
	leaq	.LC80(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE56:
	.size	parse_fn, .-parse_fn
	.section	.rodata.str1.1
.LC82:
	.string	"_"
.LC83:
	.string	"m"
.LC84:
	.string	"module"
.LC85:
	.string	"i"
.LC86:
	.string	"import"
.LC87:
	.string	"r"
.LC88:
	.string	"record"
.LC89:
	.string	"e"
.LC90:
	.string	"enum"
.LC91:
	.string	"f"
.LC92:
	.string	"pub"
.LC93:
	.string	"line %d: expected .f"
.LC94:
	.string	"fn"
	.section	.rodata.str1.8
	.align 8
.LC95:
	.string	"line %d: unexpected top-level '%s' tok=%d"
	.text
	.p2align 4
	.type	parse_file_buf.isra.0, @function
parse_file_buf.isra.0:
.LFB96:
	.cfi_startproc
	subq	$88, %rsp
	.cfi_def_cfa_offset 96
	movq	%rdi, src(%rip)
	movq	%rbx, 40(%rsp)
	.cfi_offset 3, -56
	call	strlen@PLT
	movq	$0, src_i(%rip)
	movq	%rax, src_n(%rip)
	movq	$0, toks(%rip)
	movl	$0, tok_cap(%rip)
	movl	$0, tok_n(%rip)
	movl	$0, tp(%rip)
	call	lex_all
	leaq	.LC82(%rip), %rax
	leaq	.LC83(%rip), %rdi
	movq	%rax, cur_mod(%rip)
	call	match_id
	movq	toks(%rip), %rbx
	testb	%al, %al
	jne	.L1111
	leaq	.LC84(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1112
.L1111:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1182
.L1113:
	cmpl	$1, %esi
	jne	.L1183
	movq	8(%rcx), %rdx
	addl	$1, %eax
	movl	%eax, tp(%rip)
	movq	%rdx, cur_mod(%rip)
.L1115:
	cltq
	salq	$5, %rax
	movl	(%rbx,%rax), %edx
	testl	%edx, %edx
	je	.L1110
	movq	%rbp, 48(%rsp)
	movq	%r12, 56(%rsp)
	movq	%r13, 64(%rsp)
	movq	%r14, 72(%rsp)
	movq	%r15, 80(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L1162
	.p2align 4,,10
	.p2align 3
.L1117:
	leaq	.LC87(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1125
	leaq	.LC88(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1125
	leaq	.LC89(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1138
	leaq	.LC90(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1138
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$13, (%rbx,%rax)
	je	.L1184
	leaq	.LC92(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1185
	leaq	.LC91(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1158
	leaq	.LC94(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1159
.L1158:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1186
.L1160:
	xorl	%edi, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	.p2align 4
	.p2align 3
.L1121:
	movq	toks(%rip), %rbx
	movslq	%r15d, %rax
	salq	$5, %rax
	movl	(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L1187
.L1162:
	leaq	.LC85(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1116
	leaq	.LC86(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1117
.L1116:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1188
.L1118:
	cmpl	$1, %esi
	jne	.L1178
	leal	1(%rax), %esi
	movslq	%esi, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rbx,%rdx)
	je	.L1120
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
.L1124:
	call	import_module
	movl	tp(%rip), %r15d
	jmp	.L1121
	.p2align 4,,10
	.p2align 3
.L1125:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1189
.L1127:
	cmpl	$1, %esi
	jne	.L1178
	leal	1(%rax), %r8d
	movslq	%r8d, %rdx
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rdi
	movl	(%rdi), %esi
	cmpl	$6, %esi
	jne	.L1190
	leaq	32(%rbx,%rdx), %rdx
	movq	8(%rcx), %rdi
	addl	$2, %eax
	movl	(%rdx), %ecx
	movl	%eax, tp(%rip)
	movq	%rdi, 24(%rsp)
	cmpl	$7, %ecx
	je	.L1191
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	jmp	.L1130
	.p2align 4,,10
	.p2align 3
.L1194:
	addl	%r13d, %r13d
	movslq	%r13d, %rax
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, 8(%rsp)
.L1135:
	movq	%r12, %rdi
	movl	%edx, 16(%rsp)
	call	realloc@PLT
	movq	8(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rax, %r12
	call	realloc@PLT
	movl	16(%rsp), %edx
	movq	%rax, %rbp
.L1134:
	movl	%edx, 0(%rbp,%r15,4)
	movslq	tp(%rip), %rdx
	movq	%r14, (%r12,%r15,8)
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbx, %rdx
	movl	(%rdx), %ecx
	cmpl	$7, %ecx
	je	.L1192
	addq	$1, %r15
.L1130:
	testl	%ecx, %ecx
	je	.L1174
	cmpl	$1, %ecx
	jne	.L1180
	leal	1(%rax), %edi
	movslq	%edi, %rcx
	salq	$5, %rcx
	addq	%rbx, %rcx
	movl	(%rcx), %esi
	cmpl	$11, %esi
	jne	.L1193
	addl	$2, %eax
	movq	8(%rdx), %r14
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %edx
	cmpl	%r15d, %r13d
	jg	.L1134
	testl	%r13d, %r13d
	jne	.L1194
	movq	$16, 8(%rsp)
	movl	$32, %esi
	movl	$4, %r13d
	jmp	.L1135
	.p2align 4,,10
	.p2align 3
.L1192:
	leal	1(%r15), %ecx
	leaq	0(,%rcx,4), %rdi
	movq	%rcx, %rbx
	leaq	0(,%rcx,8), %rdx
	movq	%rdi, 8(%rsp)
.L1131:
	movq	%rdx, %rdi
	leal	1(%rax), %r15d
	movq	%rdx, 16(%rsp)
	movl	%r15d, tp(%rip)
	call	aalloc
	movq	8(%rsp), %rdi
	movq	%rax, %r14
	call	aalloc
	movq	16(%rsp), %rdx
	movq	%r12, %rsi
	movq	%r14, %rdi
	movq	%rax, %r13
	call	memcpy@PLT
	movq	8(%rsp), %rdx
	movq	%rbp, %rsi
	movq	%r13, %rdi
	call	memcpy@PLT
	movq	%r12, %rdi
	call	free@PLT
	movq	%rbp, %rdi
	call	free@PLT
	movl	nrecs(%rip), %eax
	movq	recs(%rip), %rdi
	leal	1(%rax), %r12d
	movslq	%r12d, %rbp
	salq	$5, %rbp
	movq	%rbp, %rsi
	call	realloc@PLT
	movq	24(%rsp), %rsi
	movl	%r12d, nrecs(%rip)
	movq	%rax, recs(%rip)
	movq	%rsi, -32(%rax,%rbp)
	movq	%r14, -24(%rax,%rbp)
	movq	%r13, -16(%rax,%rbp)
	movl	%ebx, -8(%rax,%rbp)
	jmp	.L1121
	.p2align 4,,10
	.p2align 3
.L1138:
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$33, %esi
	je	.L1195
.L1140:
	cmpl	$1, %esi
	jne	.L1180
	leal	1(%rcx), %r8d
	movslq	%r8d, %rsi
	salq	$5, %rsi
	leaq	(%rbx,%rsi), %rdi
	movl	(%rdi), %eax
	cmpl	$6, %eax
	jne	.L1196
	movq	8(%rdx), %rax
	leaq	32(%rbx,%rsi), %rdx
	leal	2(%rcx), %ebp
	movl	%ebp, tp(%rip)
	movq	%rax, 24(%rsp)
	movl	(%rdx), %eax
	cmpl	$7, %eax
	je	.L1197
	leaq	64(%rbx,%rsi), %r13
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	leal	3(%rcx), %r12d
	jmp	.L1148
	.p2align 4,,10
	.p2align 3
.L1199:
	addl	%r15d, %r15d
	movslq	%r15d, %rsi
	salq	$3, %rsi
.L1147:
	movq	%r14, %rdi
	movl	%r8d, 16(%rsp)
	movq	%rdx, 8(%rsp)
	call	realloc@PLT
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdx
	movq	%rax, %r14
.L1146:
	movl	0(%r13), %eax
	movq	%rdx, (%r14,%rbx,8)
	movq	%r13, %rdx
	addq	$1, %rbx
	addq	$32, %r13
	cmpl	$7, %eax
	je	.L1198
.L1148:
	testl	%eax, %eax
	je	.L1174
	cmpl	$1, %eax
	jne	.L1180
	leal	(%r12,%rbx), %ebp
	movq	8(%rdx), %rdx
	movl	%ebx, %r8d
	movl	%ebp, tp(%rip)
	cmpl	%ebx, %r15d
	jg	.L1146
	testl	%r15d, %r15d
	jne	.L1199
	movl	$32, %esi
	movl	$4, %r15d
	jmp	.L1147
	.p2align 4,,10
	.p2align 3
.L1120:
	addl	$3, %eax
	leaq	32(%rbx,%rdx), %rdx
	cltq
.L1123:
	movq	%rdx, %rcx
	cmpl	$1, (%rdx)
	jne	.L1200
	addq	$64, %rdx
	cmpl	$13, 32(%rcx)
	je	.L1164
	movl	%eax, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1124
	.p2align 4,,10
	.p2align 3
.L1188:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1118
	.p2align 4,,10
	.p2align 3
.L1185:
	leaq	.LC94(%rip), %rdi
	call	match_id
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1181
.L1157:
	movl	$1, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	jmp	.L1121
	.p2align 4,,10
	.p2align 3
.L1184:
	addl	$1, %edx
	leaq	.LC91(%rip), %rdi
	movl	%edx, tp(%rip)
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbx, %rax
	testb	%cl, %cl
	je	.L1201
	cmpl	$33, (%rax)
	jne	.L1157
.L1181:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1157
	.p2align 4,,10
	.p2align 3
.L1198:
	leal	1(%r8), %ebx
	movq	%rbx, %r12
	salq	$3, %rbx
.L1144:
	movq	%rbx, %rdi
	leal	1(%rbp), %r15d
	movl	%r15d, tp(%rip)
	call	aalloc
	movq	%rbx, %rdx
	movq	%r14, %rsi
	movq	%rax, %rdi
	movq	%rax, %r13
	call	memcpy@PLT
	movq	%r14, %rdi
	call	free@PLT
	movl	nenums(%rip), %eax
	movq	enums(%rip), %rdi
	leal	1(%rax), %ebp
	movslq	%ebp, %rax
	leaq	(%rax,%rax,2), %rbx
	leaq	0(,%rbx,8), %rsi
	call	realloc@PLT
	movl	%ebp, nenums(%rip)
	movq	%rax, enums(%rip)
	leaq	-24(%rax,%rbx,8), %rax
	movq	24(%rsp), %rbx
	movq	%r13, 8(%rax)
	movq	%rbx, (%rax)
	movl	%r12d, 16(%rax)
	jmp	.L1121
	.p2align 4,,10
	.p2align 3
.L1189:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1127
	.p2align 4,,10
	.p2align 3
.L1187:
	movq	48(%rsp), %rbp
	.cfi_restore 6
	movq	56(%rsp), %r12
	.cfi_restore 12
	movq	64(%rsp), %r13
	.cfi_restore 13
	movq	72(%rsp), %r14
	.cfi_restore 14
	movq	80(%rsp), %r15
	.cfi_restore 15
.L1110:
	movq	40(%rsp), %rbx
	addq	$88, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1186:
	.cfi_def_cfa_offset 96
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1160
	.p2align 4,,10
	.p2align 3
.L1195:
	addl	$1, %ecx
	leaq	32(%rbx,%rax), %rdx
	movl	%ecx, tp(%rip)
	movl	(%rdx), %esi
	jmp	.L1140
.L1164:
	addq	$2, %rax
	jmp	.L1123
.L1112:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	tp(%rip), %eax
	jmp	.L1115
.L1191:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	$0, 8(%rsp)
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	jmp	.L1131
.L1197:
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	jmp	.L1144
.L1182:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1113
.L1180:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	24(%rdx), %esi
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1193:
	movl	24(%rcx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC60(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1174:
	movl	24(%rdx), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC60(%rip), %rdi
	call	die
.L1178:
	movl	24(%rcx), %esi
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1190:
	movl	24(%rdi), %eax
	movl	%esi, %ecx
	movl	$6, %edx
	leaq	.LC60(%rip), %rdi
	movl	%r8d, tp(%rip)
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1200:
	subl	$1, %eax
	leaq	.LC53(%rip), %rdi
	movl	%eax, tp(%rip)
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	call	die
.L1196:
	movl	24(%rdi), %esi
	movl	%eax, %ecx
	xorl	%eax, %eax
	movl	$6, %edx
	leaq	.LC60(%rip), %rdi
	movl	%r8d, tp(%rip)
	call	die
.L1201:
	movl	24(%rax), %esi
	leaq	.LC93(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1183:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rcx), %esi
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbp, 48(%rsp)
	movq	%r12, 56(%rsp)
	movq	%r13, 64(%rsp)
	movq	%r14, 72(%rsp)
	movq	%r15, 80(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1159:
	movslq	tp(%rip), %rax
	leaq	.LC23(%rip), %rsi
	leaq	.LC95(%rip), %rdi
	salq	$5, %rax
	addq	%rbx, %rax
	movq	8(%rax), %rdx
	movl	(%rax), %ecx
	testq	%rdx, %rdx
	cmove	%rsi, %rdx
	movl	24(%rax), %esi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE96:
	.size	parse_file_buf.isra.0, .-parse_file_buf.isra.0
	.section	.rodata.str1.1
.LC96:
	.string	"open %s"
.LC97:
	.string	"main"
.LC98:
	.string	"check: missing main"
	.text
	.p2align 4
	.type	load_pipeline, @function
load_pipeline:
.LFB86:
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
	movq	%rdi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset 3, -40
	subq	$8, %rsp
	.cfi_def_cfa_offset 48
	movq	toks(%rip), %rdi
	movq	$0, arena(%rip)
	movq	$0, arena_cap(%rip)
	movq	$0, arena_n(%rip)
	call	free@PLT
	leaq	.LC82(%rip), %rax
	leaq	.LC16(%rip), %rsi
	movq	%rbp, %rdi
	movq	$0, toks(%rip)
	movl	$0, tok_cap(%rip)
	movl	$0, tok_n(%rip)
	movq	$0, fns(%rip)
	movl	$0, fn_cap(%rip)
	movl	$0, nfns(%rip)
	movl	$0, env_n(%rip)
	movq	$0, loaded(%rip)
	movl	$0, nloaded(%rip)
	movq	%rax, cur_mod(%rip)
	movq	$0, recs(%rip)
	movl	$0, nrecs(%rip)
	movq	$0, enums(%rip)
	movl	$0, nenums(%rip)
	call	fopen@PLT
	testq	%rax, %rax
	je	.L1209
	movq	%rax, %rbx
	movl	$2, %edx
	xorl	%esi, %esi
	movq	%rax, %rdi
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	xorl	%edx, %edx
	xorl	%esi, %esi
	movq	%rbx, %rdi
	movq	%rax, %r13
	call	fseek@PLT
	leaq	1(%r13), %rdi
	call	malloc@PLT
	movq	%rbx, %rcx
	movq	%r13, %rdx
	movl	$1, %esi
	movq	%rax, %r12
	movq	%rax, %rdi
	call	fread@PLT
	movb	$0, (%r12,%r13)
	movq	%rbx, %rdi
	call	fclose@PLT
	movl	nloaded(%rip), %eax
	movq	loaded(%rip), %rdi
	leal	1(%rax), %r13d
	movslq	%r13d, %rbx
	leaq	0(,%rbx,8), %rsi
	call	realloc@PLT
	movq	%rbp, %rdi
	movl	%r13d, nloaded(%rip)
	movq	%rax, loaded(%rip)
	leaq	-8(%rax,%rbx,8), %r13
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	%rbx, %rdx
	movq	%rbp, %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	movq	%r12, %rdi
	movq	%rax, 0(%r13)
	call	parse_file_buf.isra.0
	movl	nfns(%rip), %eax
	testl	%eax, %eax
	jle	.L1204
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1205:
	leaq	0(%rbp,%rbp,2), %r12
	salq	$5, %r12
	leaq	(%rbx,%r12), %rdx
	movl	88(%rdx), %esi
	movq	80(%rdx), %rdi
	call	check_stmts
	movq	fns(%rip), %rbx
	leaq	.LC97(%rip), %rsi
	movq	8(%rbx,%r12), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	sete	%al
	addq	$1, %rbp
	orl	%eax, %r13d
	cmpl	%ebp, nfns(%rip)
	jg	.L1205
	testb	%r13b, %r13b
	je	.L1204
	addq	$8, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 40
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%rbp
	.cfi_def_cfa_offset 24
	popq	%r12
	.cfi_def_cfa_offset 16
	popq	%r13
	.cfi_def_cfa_offset 8
	ret
.L1209:
	.cfi_restore_state
	movq	%rbp, %rsi
	leaq	.LC96(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1204:
	leaq	.LC98(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE86:
	.size	load_pipeline, .-load_pipeline
	.section	.rodata.str1.1
.LC99:
	.string	"%s/src/lang/%s.lyn"
.LC100:
	.string	"%s/%s.lyn"
.LC101:
	.string	"import: cannot open %s"
	.text
	.p2align 4
	.type	import_module, @function
import_module:
.LFB60:
	.cfi_startproc
	subq	$1128, %rsp
	.cfi_def_cfa_offset 1136
	movq	%rbx, 1080(%rsp)
	movq	%r12, 1096(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 12, -40
	movq	%fs:40, %rbx
	movq	%rbx, 1064(%rsp)
	movq	%rdi, %rbx
	call	lyn_root
	movl	$1024, %esi
	leaq	32(%rsp), %rdi
	leaq	.LC99(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	movq	%rbx, %r8
	call	snprintf@PLT
	leaq	.LC16(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L1221
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	.cfi_offset 6, -48
.L1211:
	movl	nloaded(%rip), %eax
	testl	%eax, %eax
	jle	.L1212
	movq	loaded(%rip), %rbx
	leaq	(%rbx,%rax,8), %rbp
	jmp	.L1214
	.p2align 4,,10
	.p2align 3
.L1222:
	addq	$8, %rbx
	cmpq	%rbp, %rbx
	je	.L1212
.L1214:
	movq	(%rbx), %rdi
	leaq	32(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1222
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L1210
	.p2align 4,,10
	.p2align 3
.L1212:
	movl	$2, %edx
	xorl	%esi, %esi
	movq	%r12, %rdi
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fseek@PLT
	movq	%r12, %rdi
	call	ftell@PLT
	xorl	%edx, %edx
	xorl	%esi, %esi
	movq	%r12, %rdi
	movq	%rax, %rbp
	call	fseek@PLT
	leaq	1(%rbp), %rdi
	call	malloc@PLT
	movq	%r12, %rcx
	movq	%rbp, %rdx
	movl	$1, %esi
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	fread@PLT
	movb	$0, (%rbx,%rbp)
	movq	%r12, %rdi
	call	fclose@PLT
	movl	nloaded(%rip), %eax
	movq	loaded(%rip), %rdi
	leal	1(%rax), %r12d
	movslq	%r12d, %rbp
	salq	$3, %rbp
	movq	%rbp, %rsi
	call	realloc@PLT
	leaq	32(%rsp), %rdi
	movl	%r12d, nloaded(%rip)
	movq	%rax, loaded(%rip)
	leaq	-8(%rax,%rbp), %r12
	call	strlen@PLT
	leaq	1(%rax), %rbp
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	leaq	32(%rsp), %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	movq	toks(%rip), %rsi
	movl	tok_n(%rip), %ecx
	movq	%rbx, %rdi
	movq	%rax, (%r12)
	movl	tok_cap(%rip), %edx
	movl	tp(%rip), %eax
	movq	%rsi, 24(%rsp)
	movl	%ecx, 20(%rsp)
	movl	line_no(%rip), %r15d
	movl	%edx, 16(%rsp)
	movq	src(%rip), %r14
	movl	%eax, 12(%rsp)
	movq	src_n(%rip), %r13
	movq	cur_mod(%rip), %rbp
	movq	src_i(%rip), %r12
	call	parse_file_buf.isra.0
	movq	%rbx, %rdi
	call	free@PLT
	movq	24(%rsp), %rsi
	movl	20(%rsp), %ecx
	movq	%r12, src_i(%rip)
	movl	16(%rsp), %edx
	movl	12(%rsp), %eax
	movq	%rbp, cur_mod(%rip)
	movq	%rsi, toks(%rip)
	movl	%ecx, tok_n(%rip)
	movl	%edx, tok_cap(%rip)
	movl	%eax, tp(%rip)
	movl	%r15d, line_no(%rip)
	movq	1120(%rsp), %r15
	.cfi_restore 15
	movq	%r14, src(%rip)
	movq	1112(%rsp), %r14
	.cfi_restore 14
	movq	%r13, src_n(%rip)
	movq	1104(%rsp), %r13
	.cfi_restore 13
.L1210:
	movq	1064(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1223
	movq	1088(%rsp), %rbp
	.cfi_restore 6
	movq	1080(%rsp), %rbx
	movq	1096(%rsp), %r12
	addq	$1128, %rsp
	.cfi_def_cfa_offset 8
	ret
.L1221:
	.cfi_def_cfa_offset 1136
	call	lyn_root
	movq	%rbx, %r8
	movl	$1024, %esi
	leaq	.LC100(%rip), %rdx
	movq	%rax, %rcx
	leaq	32(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	.LC16(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	testq	%rax, %rax
	.cfi_offset 6, -48
	jne	.L1211
	movq	%rbx, %rsi
	leaq	.LC101(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1223:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE60:
	.size	import_module, .-import_module
	.section	.rodata.str1.1
.LC102:
	.string	"--version"
.LC103:
	.string	"lyn 1.4.0-wave1"
.LC104:
	.string	"--fmt"
.LC105:
	.string	"m %s\n\n"
.LC106:
	.string	"r %s {\n"
.LC107:
	.string	"  %s: I\n"
.LC108:
	.string	"}\n"
.LC109:
	.string	"e %s {\n"
.LC110:
	.string	"  %s\n"
.LC111:
	.string	".f "
.LC112:
	.string	"f "
.LC113:
	.string	"%s("
.LC114:
	.string	"%s: I"
.LC115:
	.string	") > U / io {\n  /* body */\n}\n"
.LC116:
	.string	"--vm"
.LC117:
	.string	"--compile"
.LC118:
	.string	"-o"
.LC119:
	.string	"compile: no main"
	.section	.rodata.str1.8
	.align 8
.LC120:
	.string	"compile: control-flow use eval for now"
	.section	.rodata.str1.1
.LC121:
	.string	"wb"
.LC122:
	.string	"write"
.LC123:
	.string	"LYNBC001"
.LC124:
	.base64	"Y29tcGlsZWQgJXMg4oaSICVzCgA="
.LC125:
	.string	"--check"
.LC126:
	.string	"--safe-check"
.LC127:
	.string	"check ok"
.LC128:
	.string	"no main"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB89:
	.cfi_startproc
	subq	$168, %rsp
	.cfi_def_cfa_offset 176
	movq	%fs:40, %rax
	movq	%rax, 104(%rsp)
	xorl	%eax, %eax
	movq	%rbx, 120(%rsp)
	cmpl	$1, %edi
	.cfi_offset 3, -56
	jle	.L1307
	movq	8(%rsi), %rbx
	movq	%r12, 136(%rsp)
	.cfi_offset 12, -40
	movq	%rsi, %r12
	leaq	.LC102(%rip), %rsi
	movq	%r13, 144(%rsp)
	.cfi_offset 13, -32
	movl	%edi, %r13d
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1308
	leaq	.LC104(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 128(%rsp)
	.cfi_offset 6, -48
	call	strcmp@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L1228
	cmpl	$2, %r13d
	je	.L1306
	movq	16(%r12), %rdi
	movq	%r14, 152(%rsp)
	.cfi_offset 14, -24
	call	load_pipeline
	movq	cur_mod(%rip), %rsi
	xorl	%eax, %eax
	leaq	.LC105(%rip), %rdi
	call	printf@PLT
	cmpl	$0, nrecs(%rip)
	jle	.L1230
	xorl	%r14d, %r14d
	leaq	.LC108(%rip), %r12
	.p2align 4
	.p2align 3
.L1233:
	movq	recs(%rip), %rax
	movq	%r14, %r13
	leaq	.LC106(%rip), %rdi
	salq	$5, %r13
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	movl	24(%rax), %ecx
	testl	%ecx, %ecx
	jle	.L1231
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1232:
	movq	8(%rax), %rax
	leaq	.LC107(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 24(%rax)
	jg	.L1232
.L1231:
	movq	%r12, %rdi
	addq	$1, %r14
	call	puts@PLT
	cmpl	%r14d, nrecs(%rip)
	jg	.L1233
.L1230:
	cmpl	$0, nenums(%rip)
	jle	.L1234
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	leaq	.LC108(%rip), %r12
	.p2align 4
	.p2align 3
.L1237:
	movq	enums(%rip), %rax
	leaq	.LC109(%rip), %rdi
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	movl	16(%rax), %edx
	testl	%edx, %edx
	jle	.L1235
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1236:
	movq	8(%rax), %rax
	leaq	.LC110(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 16(%rax)
	jg	.L1236
.L1235:
	movq	%r12, %rdi
	addl	$1, %r14d
	addq	$24, %r13
	call	puts@PLT
	cmpl	nenums(%rip), %r14d
	jl	.L1237
.L1234:
	cmpl	$0, nfns(%rip)
	jle	.L1304
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1243:
	movq	fns(%rip), %r12
	addq	%r13, %r12
	cmpb	$0, 16(%r12)
	je	.L1238
	leaq	.LC111(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L1239:
	movq	8(%r12), %rsi
	leaq	.LC113(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	32(%r12), %eax
	testl	%eax, %eax
	jle	.L1240
	xorl	%ebx, %ebx
	jmp	.L1242
	.p2align 4,,10
	.p2align 3
.L1241:
	movq	%rbx, %rax
	leaq	.LC114(%rip), %rdi
	addq	$1, %rbx
	salq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	cmpl	%ebx, 32(%r12)
	jle	.L1240
.L1242:
	testq	%rbx, %rbx
	je	.L1241
	leaq	.LC28(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1241
.L1228:
	.cfi_restore 14
	leaq	.LC116(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1309
	leaq	.LC117(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1245
	movq	%r14, 152(%rsp)
	movq	%r15, 160(%rsp)
	cmpl	$4, %r13d
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jle	.L1229
	movq	24(%r12), %rdi
	leaq	.LC118(%rip), %rsi
	call	strcmp@PLT
	movl	%eax, %ebx
	testl	%eax, %eax
	jne	.L1229
	movq	16(%r12), %rdi
	call	load_pipeline
	movl	%ebx, %eax
	movl	$8, %ecx
	leaq	64(%rsp), %rdi
	rep stosl
	movl	nfns(%rip), %eax
	testl	%eax, %eax
	jle	.L1246
	imulq	$96, %rax, %rax
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	leaq	.LC97(%rip), %r14
	leaq	(%rax,%rbx), %r15
	.p2align 4
	.p2align 3
.L1248:
	movq	8(%rbx), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbx, %rbp
	addq	$96, %rbx
	cmpq	%rbx, %r15
	jne	.L1248
	testq	%rbp, %rbp
	je	.L1246
	xorl	%ebx, %ebx
	cmpl	$0, 88(%rbp)
	jle	.L1255
	.p2align 4
	.p2align 3
.L1252:
	movq	%rbx, %rax
	salq	$7, %rax
	addq	80(%rbp), %rax
	movl	(%rax), %edx
	testl	%edx, %edx
	je	.L1273
	cmpl	$3, %edx
	jne	.L1250
.L1273:
	movq	16(%rax), %rsi
	leaq	64(%rsp), %rdi
	addq	$1, %rbx
	call	compile_expr
	cmpl	%ebx, 88(%rbp)
	jg	.L1252
.L1255:
	movl	76(%rsp), %eax
	cmpl	%eax, 72(%rsp)
	jge	.L1253
.L1254:
	movslq	72(%rsp), %rax
	leaq	.LC121(%rip), %rsi
	leal	1(%rax), %edx
	movl	%edx, 72(%rsp)
	movq	64(%rsp), %rdx
	movb	$0, (%rdx,%rax)
	movq	32(%r12), %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1310
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	leaq	.LC123(%rip), %rdi
	call	fwrite@PLT
	movl	88(%rsp), %eax
	leaq	52(%rsp), %rdi
	movq	%rbp, %rcx
	movl	$1, %edx
	movl	$4, %esi
	movl	%eax, 52(%rsp)
	movl	72(%rsp), %eax
	movl	%eax, 56(%rsp)
	call	fwrite@PLT
	cmpl	$0, 88(%rsp)
	jle	.L1258
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1259:
	movq	80(%rsp), %rax
	movq	(%rax,%rbx,8), %rdi
	call	strlen@PLT
	movq	%rbp, %rcx
	movl	$1, %edx
	movl	$4, %esi
	leaq	60(%rsp), %rdi
	movl	%eax, 60(%rsp)
	call	fwrite@PLT
	movq	80(%rsp), %rax
	movl	60(%rsp), %edx
	movq	%rbp, %rcx
	movl	$1, %esi
	movq	(%rax,%rbx,8), %rdi
	addq	$1, %rbx
	call	fwrite@PLT
	cmpl	%ebx, 88(%rsp)
	jg	.L1259
.L1258:
	movq	%rbp, %rcx
	leaq	56(%rsp), %rdi
	movl	$1, %edx
	movl	$4, %esi
	call	fwrite@PLT
	movslq	72(%rsp), %rdx
	movq	64(%rsp), %rdi
	movq	%rbp, %rcx
	movl	$1, %esi
	call	fwrite@PLT
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	32(%r12), %rcx
	xorl	%eax, %eax
	movq	16(%r12), %rdx
	movq	stderr(%rip), %rdi
	leaq	.LC124(%rip), %rsi
	call	fprintf@PLT
	movq	128(%rsp), %rbp
	.cfi_restore 6
	movq	152(%rsp), %r14
	.cfi_restore 14
	movq	160(%rsp), %r15
	.cfi_restore 15
	jmp	.L1227
	.p2align 4,,10
	.p2align 3
.L1240:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	leaq	.LC115(%rip), %rdi
	addl	$1, %ebp
	addq	$96, %r13
	call	puts@PLT
	cmpl	nfns(%rip), %ebp
	jl	.L1243
.L1304:
	movq	128(%rsp), %rbp
	.cfi_restore 6
	movq	152(%rsp), %r14
	.cfi_restore 14
.L1227:
	movq	104(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1311
	movq	120(%rsp), %rbx
	.cfi_restore 3
	movq	136(%rsp), %r12
	.cfi_restore 12
	xorl	%eax, %eax
	movq	144(%rsp), %r13
	.cfi_restore 13
	addq	$168, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1238:
	.cfi_def_cfa_offset 176
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1239
.L1308:
	.cfi_restore 6
	.cfi_restore 14
	leaq	.LC103(%rip), %rdi
	call	puts@PLT
	jmp	.L1227
.L1309:
	.cfi_offset 6, -48
	cmpl	$2, %r13d
	je	.L1306
	movq	16(%r12), %rdi
	call	bc_run
	movq	128(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1227
.L1245:
	.cfi_restore_state
	leaq	.LC125(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1260
	leaq	.LC126(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1260
	cmpb	$45, (%rbx)
	je	.L1306
	movq	%rbx, %rdi
	call	load_pipeline
	movl	nfns(%rip), %eax
	testl	%eax, %eax
	jle	.L1267
	movl	%eax, %r12d
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	imulq	$96, %r12, %r12
	addq	%rbx, %r12
.L1264:
	movq	8(%rbx), %rdi
	leaq	.LC97(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbx, %rbp
	addq	$96, %rbx
	cmpq	%rbx, %r12
	jne	.L1264
	testq	%rbp, %rbp
	je	.L1267
	movq	%rbp, %rsi
	movq	%rsp, %rdi
	xorl	%edx, %edx
	call	eval_fn
	movq	128(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1227
.L1260:
	.cfi_restore_state
	cmpl	$2, %r13d
	je	.L1306
	movq	16(%r12), %rdi
	call	load_pipeline
	leaq	.LC127(%rip), %rdi
	call	puts@PLT
	movq	128(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1227
.L1253:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	(%rax,%rax), %edx
	testl	%eax, %eax
	movl	$256, %eax
	movq	64(%rsp), %rdi
	cmovne	%edx, %eax
	movslq	%eax, %rsi
	movl	%eax, 76(%rsp)
	call	realloc@PLT
	movq	%rax, 64(%rsp)
	jmp	.L1254
.L1267:
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC128(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 152(%rsp)
	movq	%r15, 160(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1310:
	leaq	.LC122(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1250:
	leaq	.LC120(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1246:
	leaq	.LC119(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1307:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, 128(%rsp)
	movq	%r12, 136(%rsp)
	movq	%r13, 144(%rsp)
	movq	%r14, 152(%rsp)
	movq	%r15, 160(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1229:
	call	usage
.L1306:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r14, 152(%rsp)
	movq	%r15, 160(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L1229
.L1311:
	.cfi_restore 6
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, 128(%rsp)
	movq	%r14, 152(%rsp)
	movq	%r15, 160(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE89:
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.type	CSWTCH.242, @object
	.size	CSWTCH.242, 4
CSWTCH.242:
	.byte	5
	.byte	3
	.byte	6
	.byte	4
	.local	env_cap
	.comm	env_cap,4,4
	.local	env_n
	.comm	env_n,4,4
	.local	env
	.comm	env,8,8
	.local	nloaded
	.comm	nloaded,4,4
	.local	loaded
	.comm	loaded,8,8
	.section	.data.rel.local,"aw"
	.align 8
	.type	cur_mod, @object
	.size	cur_mod, 8
cur_mod:
	.quad	.LC82
	.local	fn_cap
	.comm	fn_cap,4,4
	.local	nfns
	.comm	nfns,4,4
	.local	fns
	.comm	fns,8,8
	.local	nenums
	.comm	nenums,4,4
	.local	enums
	.comm	enums,8,8
	.local	nrecs
	.comm	nrecs,4,4
	.local	recs
	.comm	recs,8,8
	.local	tp
	.comm	tp,4,4
	.local	tok_cap
	.comm	tok_cap,4,4
	.local	tok_n
	.comm	tok_n,4,4
	.local	toks
	.comm	toks,8,8
	.data
	.align 4
	.type	line_no, @object
	.size	line_no, 4
line_no:
	.long	1
	.local	src_i
	.comm	src_i,8,8
	.local	src_n
	.comm	src_n,8,8
	.local	src
	.comm	src,8,8
	.local	arena_cap
	.comm	arena_cap,8,8
	.local	arena_n
	.comm	arena_n,8,8
	.local	arena
	.comm	arena,8,8
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
