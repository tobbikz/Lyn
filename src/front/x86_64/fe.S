	.file	"lyn.c"
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"Sure"
.LC1:
	.string	"Here"
.LC2:
	.string	"The "
.LC3:
	.string	"Please"
	.text
	.p2align 4
	.type	is_prose_line, @function
is_prose_line:
.LFB93:
	.cfi_startproc
	jmp	.L63
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L44:
	addq	$1, %rdi
.L63:
	movzbl	(%rdi), %edx
	cmpb	$32, %dl
	je	.L44
	cmpb	$9, %dl
	je	.L44
	testb	%dl, %dl
	je	.L58
	cmpb	$123, %dl
	je	.L58
	movzbl	(%rdi), %ecx
	cmpl	$108, %ecx
	je	.L66
.L16:
	movzbl	(%rdi), %r8d
	cmpl	$107, %r8d
	je	.L67
.L17:
	cmpb	$35, %dl
	je	.L60
	cmpl	$96, %ecx
	jne	.L11
	cmpb	$96, 1(%rdi)
	je	.L68
.L11:
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movl	$4, %edx
	leaq	.LC0(%rip), %rsi
	movl	%r8d, 12(%rsp)
	movq	%rdi, (%rsp)
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L9
	movq	(%rsp), %rdi
	movl	$4, %edx
	leaq	.LC1(%rip), %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L9
	cmpl	$73, 12(%rsp)
	movq	(%rsp), %rdi
	je	.L69
.L18:
	movl	$4, %edx
	leaq	.LC2(%rip), %rsi
	movq	%rdi, (%rsp)
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L9
	movq	(%rsp), %rdi
	movl	$6, %edx
	leaq	.LC3(%rip), %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L9
	movq	(%rsp), %rdi
	movzbl	(%rdi), %eax
	testb	%al, %al
	je	.L5
	addq	$1, %rdi
	.p2align 4
	.p2align 3
.L14:
	cmpb	$42, %al
	jne	.L15
	movzbl	(%rdi), %eax
	cmpb	$42, %al
	je	.L9
	testb	%al, %al
	je	.L5
	addq	$1, %rdi
.L15:
	movzbl	(%rdi), %eax
	addq	$1, %rdi
	testb	%al, %al
	jne	.L14
.L5:
	xorl	%eax, %eax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L66:
	cmpb	$105, 1(%rdi)
	jne	.L16
	movzbl	2(%rdi), %eax
	subl	$32, %eax
	jne	.L16
	ret
	.p2align 4,,10
	.p2align 3
.L58:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L67:
	movzbl	1(%rdi), %eax
	subl	$32, %eax
	jne	.L17
	ret
.L68:
	cmpb	$96, 2(%rdi)
	jne	.L11
.L60:
	movl	$1, %eax
	ret
.L69:
	.cfi_def_cfa_offset 32
	cmpb	$32, 1(%rdi)
	jne	.L18
.L9:
	movl	$1, %eax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE93:
	.size	is_prose_line, .-is_prose_line
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC4:
	.string	"lyn 1.6.0-wave3\n  lyn <file> | --check | --fmt | harness <in> | --compile | --vm | --version\n"
	.text
	.p2align 4
	.type	usage, @function
usage:
.LFB95:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movl	$93, %edx
	movl	$1, %esi
	movq	stderr(%rip), %rcx
	leaq	.LC4(%rip), %rdi
	call	fwrite@PLT
	movl	$2, %edi
	call	exit@PLT
	.cfi_endproc
.LFE95:
	.size	usage, .-usage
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
	jl	.L73
	testl	%eax, %eax
	jne	.L77
	movl	$8192, %esi
	movl	$256, %eax
.L74:
	movl	%edx, 12(%rsp)
	movl	%eax, tok_cap(%rip)
	call	realloc@PLT
	movslq	12(%rsp), %rdx
	movq	%rax, toks(%rip)
	movq	%rax, %rdi
.L73:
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
.L77:
	.cfi_restore_state
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$5, %rsi
	jmp	.L74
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
	jl	.L79
	testl	%eax, %eax
	jne	.L83
	movl	$3072, %esi
	movl	$64, %eax
.L80:
	movq	%rcx, 8(%rsp)
	movl	%edx, 4(%rsp)
	movl	%eax, env_cap(%rip)
	call	realloc@PLT
	movq	8(%rsp), %rcx
	movslq	4(%rsp), %rdx
	movq	%rax, env(%rip)
	movq	%rax, %rdi
.L79:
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
.L83:
	.cfi_restore_state
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$4, %rsi
	jmp	.L80
	.cfi_endproc
.LFE69:
	.size	env_push, .-env_push
	.section	.text.unlikely,"ax",@progbits
.LCOLDB5:
	.text
.LHOTB5:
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
	jnb	.L94
	leaq	(%rax,%rax), %rsi
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	testq	%rax, %rax
	movl	$1048576, %eax
	cmove	%rax, %rsi
	cmpq	%rdx, %rsi
	jnb	.L97
	.p2align 3
	.p2align 4
	.p2align 3
.L87:
	addq	%rsi, %rsi
	cmpq	%rdx, %rsi
	jb	.L87
.L97:
	movq	%rsi, arena_cap(%rip)
	movq	%rdx, 8(%rsp)
	movq	%rcx, (%rsp)
	call	realloc@PLT
	movq	%rax, arena(%rip)
	testq	%rax, %rax
	je	.L92
	movq	(%rsp), %rcx
	movq	8(%rsp), %rdx
	leaq	(%rax,%rcx), %rax
	movq	%rdx, arena_n(%rip)
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L94:
	movq	%rdx, arena_n(%rip)
	leaq	(%rdi,%rcx), %rax
	ret
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	aalloc.cold, @function
aalloc.cold:
.LFSB25:
.L92:
	.cfi_def_cfa_offset 32
	call	abort@PLT
	.cfi_endproc
.LFE25:
	.text
	.size	aalloc, .-aalloc
	.section	.text.unlikely
	.size	aalloc.cold, .-aalloc.cold
.LCOLDE5:
	.text
.LHOTE5:
	.section	.rodata.str1.1
.LC6:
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
	jle	.L99
	movq	%rbp, 288(%rsp)
	.cfi_offset 6, -32
	movq	fns(%rip), %rbp
	movq	%r12, 296(%rsp)
	.cfi_offset 12, -24
	movq	%rdi, %r12
	movq	%r13, 304(%rsp)
	.cfi_offset 13, -16
	xorl	%r13d, %r13d
	jmp	.L103
	.p2align 4,,10
	.p2align 3
.L113:
	movq	8(%rbx), %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L111
	addq	$1, %r13
	cmpl	%r13d, nfns(%rip)
	jle	.L112
.L103:
	leaq	0(%r13,%r13,2), %rbx
	movl	$256, %esi
	movq	%rsp, %rdi
	xorl	%eax, %eax
	salq	$5, %rbx
	leaq	.LC6(%rip), %rdx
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
	jne	.L113
.L111:
	movq	288(%rsp), %rbp
	.cfi_restore 6
	movq	296(%rsp), %r12
	.cfi_restore 12
	movq	304(%rsp), %r13
	.cfi_restore 13
.L98:
	movq	264(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L114
	movq	%rbx, %rax
	movq	280(%rsp), %rbx
	addq	$312, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L112:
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
.L99:
	xorl	%ebx, %ebx
	jmp	.L98
.L114:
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
.LC7:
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
	je	.L116
	movaps	%xmm0, 80(%rsp)
	movaps	%xmm1, 96(%rsp)
	movaps	%xmm2, 112(%rsp)
	movaps	%xmm3, 128(%rsp)
	movaps	%xmm4, 144(%rsp)
	movaps	%xmm5, 160(%rsp)
	movaps	%xmm6, 176(%rsp)
	movaps	%xmm7, 192(%rsp)
.L116:
	movq	%fs:40, %rax
	movq	%rax, 24(%rsp)
	xorl	%eax, %eax
	movl	$5, %edx
	movl	$1, %esi
	movq	stderr(%rip), %rcx
	leaq	224(%rsp), %rax
	leaq	.LC7(%rip), %rdi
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
.LC8:
	.string	"rb"
.LC9:
	.string	"open %s"
	.text
	.p2align 4
	.type	read_file, @function
read_file:
.LFB89:
	.cfi_startproc
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	leaq	.LC8(%rip), %rsi
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	movq	%rdi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	call	fopen@PLT
	testq	%rax, %rax
	je	.L122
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
	movq	%rax, %r12
	call	fseek@PLT
	leaq	1(%r12), %rdi
	call	malloc@PLT
	movq	%rbx, %rcx
	movq	%r12, %rdx
	movl	$1, %esi
	movq	%rax, %rbp
	movq	%rax, %rdi
	call	fread@PLT
	movb	$0, 0(%rbp,%r12)
	movq	%rbx, %rdi
	call	fclose@PLT
	movq	%rbp, %rax
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
.L122:
	.cfi_restore_state
	movq	%rbp, %rsi
	leaq	.LC9(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE89:
	.size	read_file, .-read_file
	.section	.rodata.str1.1
.LC10:
	.string	"open"
.LC11:
	.string	"bad bc"
.LC12:
	.string	"%lld\n"
.LC13:
	.string	"vm op %u"
	.text
	.p2align 4
	.type	bc_run, @function
bc_run:
.LFB88:
	.cfi_startproc
	subq	$12920, %rsp
	.cfi_def_cfa_offset 12928
	movq	%fs:40, %rsi
	movq	%rsi, 12856(%rsp)
	leaq	.LC8(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L185
	leaq	12848(%rsp), %rdi
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	movq	%r13, 12896(%rsp)
	.cfi_offset 13, -32
	movq	%rax, %r13
	call	fread@PLT
	movq	%rbx, 12872(%rsp)
	movabsq	$3544385972173953356, %rax
	cmpq	%rax, 12848(%rsp)
	movq	%rbp, 12880(%rsp)
	movq	%r12, 12888(%rsp)
	movq	%r14, 12904(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	jne	.L186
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
	je	.L126
	xorl	%ebp, %ebp
	leaq	44(%rsp), %r14
	.p2align 4
	.p2align 3
.L127:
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
	jb	.L127
.L126:
	movq	%r13, %rcx
	movl	$1, %edx
	movl	$4, %esi
	movq	%r14, %rdi
	call	fread@PLT
	movl	44(%rsp), %ebx
	movq	%rbx, %rdi
	call	malloc@PLT
	movq	%r13, %rcx
	movq	%rbx, %rdx
	movl	$1, %esi
	movq	%rax, %rdi
	movq	%rax, %r14
	call	fread@PLT
	movq	%r13, %rdi
	call	fclose@PLT
	leaq	48(%rsp), %rdi
	movl	$2560, %edx
	xorl	%esi, %esi
	call	memset@PLT
	movl	44(%rsp), %r13d
	addq	%r14, %r13
	cmpq	%r13, %r14
	jnb	.L123
	movq	%r15, 12912(%rsp)
	movq	%r14, %rax
	xorl	%ebx, %ebx
	leaq	.L131(%rip), %rbp
	.cfi_offset 15, -16
	.p2align 4
	.p2align 3
.L156:
	movzbl	(%rax), %esi
	leaq	1(%rax), %r15
	cmpb	$19, %sil
	ja	.L129
	movzbl	%sil, %edx
	movslq	0(%rbp,%rdx,4), %rdx
	addq	%rbp, %rdx
	jmp	*%rdx
	.section	.rodata
	.align 4
	.align 4
.L131:
	.long	.L184-.L131
	.long	.L160-.L131
	.long	.L161-.L131
	.long	.L139-.L131
	.long	.L139-.L131
	.long	.L139-.L131
	.long	.L139-.L131
	.long	.L138-.L131
	.long	.L137-.L131
	.long	.L162-.L131
	.long	.L163-.L131
	.long	.L134-.L131
	.long	.L134-.L131
	.long	.L134-.L131
	.long	.L134-.L131
	.long	.L134-.L131
	.long	.L134-.L131
	.long	.L164-.L131
	.long	.L165-.L131
	.long	.L130-.L131
	.text
	.p2align 4,,10
	.p2align 3
.L134:
	leal	-1(%rbx), %edx
	subl	$2, %ebx
	movslq	%edx, %rax
	movslq	%ebx, %rbx
	leaq	(%rax,%rax,4), %rax
	movq	2616(%rsp,%rax,8), %rdi
	leaq	(%rbx,%rbx,4), %rax
	movq	2616(%rsp,%rax,8), %rax
	cmpb	$11, %sil
	je	.L187
	cmpb	$12, %sil
	je	.L188
	cmpb	$13, %sil
	jne	.L154
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setl	%r8b
	jmp	.L152
	.p2align 4,,10
	.p2align 3
.L139:
	leal	-1(%rbx), %r8d
	subl	$2, %ebx
	movslq	%r8d, %rax
	movslq	%ebx, %rbx
	leaq	(%rax,%rax,4), %rax
	movq	2616(%rsp,%rax,8), %rdi
	leaq	(%rbx,%rbx,4), %rax
	movq	2616(%rsp,%rax,8), %rax
	cmpb	$3, %sil
	je	.L189
	cmpb	$4, %sil
	je	.L145
	cmpb	$5, %sil
	je	.L190
	testq	%rdi, %rdi
	je	.L144
	cqto
	idivq	%rdi
	movq	%rax, %rdi
	jmp	.L144
	.p2align 4,,10
	.p2align 3
.L137:
	leal	-1(%rbx), %r8d
	subl	$2, %ebx
	movslq	%ebx, %rbx
	movslq	%r8d, %rax
	movl	%r8d, 28(%rsp)
	leaq	(%rbx,%rbx,4), %rdx
	leaq	(%rax,%rax,4), %rax
	movq	2624(%rsp,%rdx,8), %rsi
	movq	2624(%rsp,%rax,8), %rax
	movq	%rdx, 16(%rsp)
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	movq	%rax, (%rsp)
	call	strlen@PLT
	movq	(%rsp), %rdi
	movq	%rax, %rbx
	call	strlen@PLT
	leaq	1(%rbx,%rax), %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rax, %rbx
	call	stpcpy@PLT
	movq	(%rsp), %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movq	16(%rsp), %rdx
	movq	%r15, %rax
	movl	$2, 2608(%rsp,%rdx,8)
	movq	$0, 2616(%rsp,%rdx,8)
	movq	$0, 2632(%rsp,%rdx,8)
	movl	$0, 2640(%rsp,%rdx,8)
	movq	%rbx, 2624(%rsp,%rdx,8)
	movl	28(%rsp), %ebx
	.p2align 4
	.p2align 3
.L142:
	cmpq	%r13, %rax
	jb	.L156
.L184:
	movq	12912(%rsp), %r15
	.cfi_restore 15
.L123:
	movq	12856(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L191
	movq	12872(%rsp), %rbx
	.cfi_restore 3
	movq	12880(%rsp), %rbp
	.cfi_restore 6
	movq	12888(%rsp), %r12
	.cfi_restore 12
	movq	12896(%rsp), %r13
	.cfi_restore 13
	movq	12904(%rsp), %r14
	.cfi_restore 14
	addq	$12920, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L130:
	.cfi_def_cfa_offset 12928
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	-1(%rbx), %edx
	testl	%ebx, %ebx
	movq	%r15, %rax
	cmovg	%edx, %ebx
	jmp	.L142
	.p2align 4,,10
	.p2align 3
.L138:
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rdx
	imulq	$40, %rax, %rax
	cmpl	$2, 2608(%rsp,%rdx,8)
	je	.L192
	movq	2616(%rsp,%rax), %rsi
	leaq	.LC12(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L149:
	movq	%r15, %rax
	jmp	.L142
.L165:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L132:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L132
	subl	$1, %ebx
	leaq	(%rdi,%rdi,4), %rsi
	addq	$9, %rax
	movslq	%ebx, %rcx
	leaq	(%rcx,%rcx,4), %rdi
	movdqu	2608(%rsp,%rdi,8), %xmm0
	movq	2640(%rsp,%rdi,8), %rcx
	movups	%xmm0, 48(%rsp,%rsi,8)
	movdqu	2624(%rsp,%rdi,8), %xmm0
	movq	%rcx, 80(%rsp,%rsi,8)
	movups	%xmm0, 64(%rsp,%rsi,8)
	jmp	.L142
.L164:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L133:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L133
	leaq	(%rdi,%rdi,4), %rdi
	movslq	%ebx, %rdx
	addq	$9, %rax
	addl	$1, %ebx
	movdqu	48(%rsp,%rdi,8), %xmm0
	leaq	(%rdx,%rdx,4), %rsi
	movq	80(%rsp,%rdi,8), %rcx
	movups	%xmm0, 2608(%rsp,%rsi,8)
	movdqu	64(%rsp,%rdi,8), %xmm0
	movq	%rcx, 2640(%rsp,%rsi,8)
	movups	%xmm0, 2624(%rsp,%rsi,8)
	jmp	.L142
.L163:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L135:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L135
	subl	$1, %ebx
	addq	%r14, %rdi
	addq	$9, %rax
	movslq	%ebx, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	cmpq	$0, 2616(%rsp,%rdx,8)
	cmove	%rdi, %rax
	jmp	.L142
.L162:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L136:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L136
	leaq	(%r14,%rdi), %rax
	jmp	.L142
.L161:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L140:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L140
	movslq	%ebx, %rdx
	movq	(%r12,%rdi,8), %rcx
	addq	$9, %rax
	addl	$1, %ebx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$2, 2608(%rsp,%rdx,8)
	movq	$0, 2616(%rsp,%rdx,8)
	movq	%rcx, 2624(%rsp,%rdx,8)
	movq	$0, 2632(%rsp,%rdx,8)
	movl	$0, 2640(%rsp,%rdx,8)
	jmp	.L142
.L160:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L141:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L141
	movslq	%ebx, %rdx
	pxor	%xmm0, %xmm0
	addq	$9, %rax
	addl	$1, %ebx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$1, 2608(%rsp,%rdx,8)
	movq	%rdi, 2616(%rsp,%rdx,8)
	movl	$0, 2640(%rsp,%rdx,8)
	movups	%xmm0, 2624(%rsp,%rdx,8)
	jmp	.L142
.L189:
	addq	%rax, %rdi
.L144:
	leaq	(%rbx,%rbx,4), %rax
	pxor	%xmm0, %xmm0
	movl	%r8d, %ebx
	movl	$1, 2608(%rsp,%rax,8)
	movq	%rdi, 2616(%rsp,%rax,8)
	movl	$0, 2640(%rsp,%rax,8)
	movups	%xmm0, 2624(%rsp,%rax,8)
	movq	%r15, %rax
	jmp	.L142
.L192:
	movq	2624(%rsp,%rax), %rdi
	call	puts@PLT
	jmp	.L149
.L187:
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	sete	%r8b
.L152:
	leaq	(%rbx,%rbx,4), %rax
	pxor	%xmm0, %xmm0
	movl	%r8d, %ebx
	movq	%rbx, 2616(%rsp,%rax,8)
	movl	%edx, %ebx
	movl	$1, 2608(%rsp,%rax,8)
	movl	$0, 2640(%rsp,%rax,8)
	movups	%xmm0, 2624(%rsp,%rax,8)
	movq	%r15, %rax
	jmp	.L142
.L190:
	imulq	%rax, %rdi
	jmp	.L144
.L145:
	subq	%rdi, %rax
	movq	%rax, %rdi
	jmp	.L144
.L154:
	cmpb	$14, %sil
	jne	.L155
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setg	%r8b
	jmp	.L152
.L155:
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setle	%r8b
	cmpb	$15, %sil
	je	.L152
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setge	%r8b
	jmp	.L152
.L188:
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setne	%r8b
	jmp	.L152
.L129:
	leaq	.LC13(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L185:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC10(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 12872(%rsp)
	movq	%rbp, 12880(%rsp)
	movq	%r12, 12888(%rsp)
	movq	%r13, 12896(%rsp)
	movq	%r14, 12904(%rsp)
	movq	%r15, 12912(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L191:
	.cfi_restore 15
	movq	%r15, 12912(%rsp)
	.cfi_remember_state
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L186:
	.cfi_restore_state
	leaq	.LC11(%rip), %rdi
	xorl	%eax, %eax
	movq	%r15, 12912(%rsp)
	.cfi_offset 15, -16
	call	die
	.cfi_endproc
.LFE88:
	.size	bc_run, .-bc_run
	.section	.rodata.str1.1
.LC14:
	.string	"check: bin Int"
.LC15:
	.string	"print"
.LC16:
	.string	"wire_out"
	.section	.rodata.str1.8
	.align 8
.LC17:
	.string	"E311: print/wire_out needs / io"
	.section	.rodata.str1.1
.LC18:
	.string	"read_file"
.LC19:
	.string	"write_file"
.LC20:
	.string	"E311: fs op needs / fs"
.LC21:
	.string	"http_get"
.LC22:
	.string	"E311: http_get needs / net"
.LC23:
	.string	"str_concat"
.LC24:
	.string	"str_len"
.LC25:
	.string	"abs"
.LC26:
	.string	"list_sum"
.LC27:
	.string	"h_offer"
.LC28:
	.string	"h_claim"
.LC29:
	.string	"handshake_offer"
.LC30:
	.string	"handshake_claim"
.LC31:
	.string	"h_clear"
.LC32:
	.string	"handshake_clear"
.LC33:
	.string	"list_rev"
	.text
	.p2align 4
	.type	check_expr, @function
check_expr:
.LFB62:
	.cfi_startproc
	cmpl	$8, (%rdi)
	ja	.L289
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movl	(%rdi), %eax
	leaq	.L196(%rip), %rdx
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
.L196:
	.long	.L204-.L196
	.long	.L203-.L196
	.long	.L202-.L196
	.long	.L201-.L196
	.long	.L200-.L196
	.long	.L199-.L196
	.long	.L198-.L196
	.long	.L197-.L196
	.long	.L294-.L196
	.text
	.p2align 4,,10
	.p2align 3
.L199:
	movq	48(%rdi), %rdi
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	call	check_expr
.L294:
	movl	$3, 4(%rbx)
	movl	$3, %eax
.L193:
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
.L197:
	.cfi_restore_state
	movl	80(%rdi), %esi
	xorl	%edx, %edx
	testl	%esi, %esi
	jle	.L206
.L205:
	movq	72(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 80(%rbx)
	jg	.L205
.L206:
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
.L204:
	.cfi_restore_state
	movl	$1, 4(%rdi)
.L209:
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
.L201:
	.cfi_restore_state
	movl	40(%rdi), %ecx
	movq	%r14, 32(%rsp)
	xorl	%edx, %edx
	testl	%ecx, %ecx
	.cfi_offset 14, -16
	jle	.L208
.L207:
	movq	32(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 40(%rbx)
	jg	.L207
.L208:
	movq	24(%rbx), %r14
	leaq	.LC15(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L217
	leaq	.LC16(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L217
	leaq	.LC18(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L220
	leaq	.LC19(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L220
	leaq	.LC21(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L223
	testq	%rbp, %rbp
	je	.L222
	cmpb	$0, 42(%rbp)
	je	.L295
	.p2align 4
	.p2align 3
.L222:
	movl	$2, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L210
	.p2align 4,,10
	.p2align 3
.L200:
	movq	48(%rdi), %rdi
	movq	%r14, 32(%rsp)
	.cfi_offset 14, -16
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	movl	%eax, %r14d
	call	check_expr
	cmpl	$1, %r14d
	je	.L229
	cmpl	$6, %r14d
	jne	.L214
.L229:
	cmpl	$1, %eax
	je	.L216
	cmpl	$6, %eax
	je	.L216
.L214:
	leaq	.LC14(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L198:
	.cfi_restore 14
	movl	$0, 4(%rdi)
	xorl	%eax, %eax
.L297:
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
.L203:
	.cfi_restore_state
	movl	$2, 4(%rdi)
.L210:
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
.L202:
	.cfi_restore_state
	movl	$6, 4(%rdi)
.L194:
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
.L216:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	movl	$1, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L209
	.p2align 4,,10
	.p2align 3
.L217:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L219
	cmpb	$0, 40(%rbp)
	je	.L296
.L219:
	movq	%r14, %rdi
	leaq	.LC16(%rip), %rsi
	call	strcmp@PLT
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	addl	%eax, %eax
	movl	%eax, 4(%rbx)
	jmp	.L193
	.p2align 4,,10
	.p2align 3
.L220:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L222
	cmpb	$0, 41(%rbp)
	jne	.L222
	leaq	.LC20(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L223:
	leaq	.LC23(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L222
	leaq	.LC24(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L216
	leaq	.LC25(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L216
	leaq	.LC26(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L216
	leaq	.LC27(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L222
	leaq	.LC28(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L222
	leaq	.LC29(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L222
	leaq	.LC30(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L222
	leaq	.LC31(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L224
	leaq	.LC32(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L224
	leaq	.LC33(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L293
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L226
	movq	24(%rbx), %rdi
	call	find_fn
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	36(%rax), %eax
	movl	%eax, 4(%rbx)
	jmp	.L193
.L224:
	.cfi_restore_state
	xorl	%eax, %eax
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	%eax, 4(%rbx)
	xorl	%eax, %eax
	jmp	.L297
.L295:
	.cfi_restore_state
	leaq	.LC22(%rip), %rdi
	call	die
.L289:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 14
	movl	$6, %eax
	ret
.L296:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	leaq	.LC17(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L226:
	movl	$6, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L194
.L293:
	.cfi_restore_state
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L206
	.cfi_endproc
.LFE62:
	.size	check_expr, .-check_expr
	.p2align 4
	.type	check_stmts, @function
check_stmts:
.LFB63:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L330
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
.L308:
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L300
	movq	%r12, %rsi
	call	check_expr
.L300:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L301
	movq	%r12, %rsi
	call	check_expr
.L301:
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L302
	movq	%r12, %rsi
	call	check_expr
.L302:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L303
	movl	40(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L303:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L304
	movl	56(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L304:
	movq	64(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L305
	movl	72(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L305:
	movl	104(%rbx), %eax
	testl	%eax, %eax
	jle	.L306
	xorl	%ebp, %ebp
.L307:
	movq	96(%rbx), %rax
	movq	%r12, %rdx
	movl	(%rax,%rbp,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	addq	$1, %rbp
	call	check_stmts
	cmpl	%ebp, 104(%rbx)
	jg	.L307
.L306:
	subq	$-128, %rbx
	cmpq	%r13, %rbx
	jne	.L308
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
.L330:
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
	je	.L334
.L341:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L334:
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	.L341
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movq	%rdi, %rsi
	movq	%rax, %rdi
	movl	%edx, 12(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L344
	xorl	%eax, %eax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L344:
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
.LC34:
	.string	"S"
	.section	.rodata.str1.8
	.align 8
.LC35:
	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
	.text
	.p2align 4
	.type	mk_wire.constprop.0, @function
mk_wire.constprop.0:
.LFB100:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movq	%rdi, %r15
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	movq	%rsi, %r13
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	movq	%rcx, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	movq	%rdx, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$24, %rsp
	.cfi_def_cfa_offset 80
	call	strlen@PLT
	movq	%r13, %rdi
	movq	%rax, %rbx
	call	strlen@PLT
	movq	%rbp, %rdi
	movq	%rax, %r14
	call	strlen@PLT
	movq	%r12, %rdi
	movq	%rax, 8(%rsp)
	call	strlen@PLT
	leaq	65(%rbx,%r14), %rsi
	movq	8(%rsp), %rbx
	addq	%rsi, %rbx
	addq	%rax, %rbx
	movq	%rbx, %rdi
	call	aalloc
	pushq	%r12
	.cfi_def_cfa_offset 88
	movq	%r13, %r8
	movq	%r15, %rcx
	pushq	%rbp
	.cfi_def_cfa_offset 96
	movq	%rax, %r14
	movq	%rbx, %rsi
	movq	%rax, %rdi
	leaq	.LC34(%rip), %r9
	leaq	.LC35(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	addq	$40, %rsp
	.cfi_def_cfa_offset 56
	movq	%r14, %rax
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
	.cfi_endproc
.LFE100:
	.size	mk_wire.constprop.0, .-mk_wire.constprop.0
	.p2align 4
	.type	em_i64, @function
em_i64:
.LFB78:
	.cfi_startproc
	pushq	%r13
	.cfi_def_cfa_offset 16
	.cfi_offset 13, -16
	movq	%rsi, %r13
	pushq	%r12
	.cfi_def_cfa_offset 24
	.cfi_offset 12, -24
	pushq	%rbp
	.cfi_def_cfa_offset 32
	.cfi_offset 6, -32
	xorl	%ebp, %ebp
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset 3, -40
	movq	%rdi, %rbx
	subq	$8, %rsp
	.cfi_def_cfa_offset 48
	jmp	.L350
	.p2align 4,,10
	.p2align 3
.L355:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L349:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L348:
	leal	1(%rdx), %eax
	addl	$8, %ebp
	movl	%eax, 8(%rbx)
	movb	%r12b, (%rdi,%rdx)
	cmpl	$64, %ebp
	je	.L354
.L350:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%r13, %r12
	movl	%ebp, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r12
	cmpl	%eax, %edx
	jl	.L348
	testl	%eax, %eax
	jne	.L355
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L349
	.p2align 4,,10
	.p2align 3
.L354:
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
	.cfi_endproc
.LFE78:
	.size	em_i64, .-em_i64
	.section	.rodata.str1.1
.LC36:
	.string	"."
.LC37:
	.string	"LYN_ROOT"
.LC38:
	.string	"HOME"
	.text
	.p2align 4
	.type	lyn_root, @function
lyn_root:
.LFB57:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	leaq	.LC37(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L357
	cmpb	$0, (%rax)
	jne	.L356
.L357:
	leaq	.LC38(%rip), %rdi
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	call	getenv@PLT
	testq	%rax, %rax
	je	.L360
	leaq	.LC38(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	14(%rax), %rdi
.L359:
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
.L356:
	.cfi_def_cfa_offset 32
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L360:
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	movl	$15, %edi
	leaq	.LC36(%rip), %rbp
	jmp	.L359
	.cfi_endproc
.LFE57:
	.size	lyn_root, .-lyn_root
	.section	.rodata.str1.1
.LC39:
	.string	"line %d: unterminated string"
.LC40:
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
	jnb	.L466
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
	jmp	.L367
	.p2align 4,,10
	.p2align 3
.L525:
	movl	$8388627, %edx
	movsbl	%cl, %ebx
	btq	%rax, %rdx
	jnc	.L371
	movq	%r13, src_i(%rip)
	movq	%r13, %rbp
	cmpb	$10, %cl
	je	.L524
.L368:
	cmpq	%r14, %rbp
	jnb	.L515
.L367:
	leaq	(%r15,%rbp), %r12
	leaq	1(%rbp), %r13
	movzbl	(%r12), %ecx
	leal	-9(%rcx), %eax
	cmpb	$23, %al
	jbe	.L525
	movzbl	%cl, %ebx
	cmpb	$47, %cl
	jne	.L371
	cmpq	%r14, %r13
	jnb	.L371
	cmpb	$47, (%r15,%r13)
	je	.L526
.L371:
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
	jne	.L527
	testw	$2048, %di
	jne	.L528
	cmpl	$34, %ebx
	je	.L529
	cmpl	$58, %ebx
	je	.L530
	cmpl	$61, %ebx
	je	.L531
	cmpl	$33, %ebx
	je	.L532
	cmpl	$60, %ebx
	je	.L533
	cmpl	$62, %ebx
	je	.L534
	cmpl	$45, %ebx
	jne	.L436
	cmpq	%r14, %r13
	jnb	.L437
	cmpb	$62, (%r15,%r13)
	je	.L438
.L437:
	movl	$31, %eax
	jmp	.L427
	.p2align 4,,10
	.p2align 3
.L527:
	movl	12(%rsp), %r11d
	movq	%r13, %rax
	xorl	%ebx, %ebx
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L378:
	cmpq	%r14, %rax
	jnb	.L535
.L381:
	movzbl	(%r15,%rax), %edi
	movq	%rdi, %rcx
	testb	$8, (%r9,%rdi,2)
	jne	.L385
	cmpb	$95, %dil
	jne	.L521
	addq	$1, %rax
	movl	%edx, %r10d
	cmpq	%r14, %rax
	jb	.L381
.L535:
	testb	$8, -2(%r9)
	jne	.L378
.L521:
	testb	%bl, %bl
	je	.L387
	movl	%r11d, line_no(%rip)
.L387:
	testb	%r10b, %r10b
	je	.L384
	movq	%rax, src_i(%rip)
	movq	%rax, %r13
.L384:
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
	jb	.L367
.L515:
	movq	72(%rsp), %rbx
	.cfi_restore 3
	movq	88(%rsp), %r12
	.cfi_restore 12
	movq	96(%rsp), %r13
	.cfi_restore 13
	movq	112(%rsp), %r15
	.cfi_restore 15
.L366:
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
.L385:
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
	jmp	.L378
	.p2align 4,,10
	.p2align 3
.L530:
	cmpq	%r14, %r13
	jnb	.L423
	cmpb	$61, (%r15,%r13)
	je	.L536
.L423:
	movl	$11, %eax
.L427:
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
	jmp	.L368
	.p2align 4,,10
	.p2align 3
.L531:
	cmpq	%r14, %r13
	jnb	.L425
	cmpb	$61, (%r15,%r13)
	je	.L426
.L465:
	movl	$27, %eax
	jmp	.L427
	.p2align 4,,10
	.p2align 3
.L528:
	subl	$48, %ebx
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	movq	%r13, %rbp
	movslq	%ebx, %rbx
	jmp	.L391
	.p2align 4,,10
	.p2align 3
.L538:
	subl	$48, %ebx
	movl	$1, %edx
	movslq	%ebx, %rbx
.L393:
	addq	%rdi, %rbx
.L391:
	cmpq	%r14, %rbp
	jnb	.L537
	movzbl	(%r15,%rbp), %edi
	movq	%rdi, %rax
	testb	$8, 1(%r9,%rdi,2)
	je	.L523
	leaq	(%rbx,%rbx,4), %rdi
	addq	$1, %rbp
	movzbl	%al, %ebx
	addq	%rdi, %rdi
	cmpb	$10, %al
	jne	.L538
	addl	$1, %ecx
	movl	$1, %esi
	movl	$1, %edx
	movq	$-38, %rbx
	jmp	.L393
	.p2align 4,,10
	.p2align 3
.L523:
	testb	%sil, %sil
	je	.L396
	movl	%ecx, line_no(%rip)
.L396:
	testb	%dl, %dl
	je	.L539
	movq	%rbp, src_i(%rip)
.L398:
	movl	$2, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rbx, 48(%rsp)
.L516:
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
	jmp	.L368
	.p2align 4,,10
	.p2align 3
.L524:
	addl	$1, 12(%rsp)
	movl	12(%rsp), %eax
	movl	%eax, line_no(%rip)
	jmp	.L368
	.p2align 4,,10
	.p2align 3
.L529:
	cmpq	%r14, %r13
	jnb	.L405
	movl	12(%rsp), %esi
	movq	%r13, %rbx
	movl	$1, %edi
	jmp	.L404
	.p2align 4,,10
	.p2align 3
.L406:
	cmpb	$10, %al
	leal	1(%rsi), %ecx
	movq	%rbp, %rbx
	cmove	%ecx, %esi
	cmove	%edi, %edx
.L409:
	cmpq	%r14, %rbx
	jnb	.L540
.L404:
	leaq	(%r15,%rbx), %rcx
	leaq	1(%rbx), %rbp
	movzbl	(%rcx), %eax
	cmpb	$34, %al
	je	.L541
	cmpb	$92, %al
	jne	.L406
	cmpq	%r14, %rbp
	jnb	.L542
	addq	$2, %rbx
	cmpb	$10, (%r15,%rbp)
	jne	.L409
	addl	$1, %esi
	movl	$1, %edx
	cmpq	%r14, %rbx
	jb	.L404
.L540:
	testb	%dl, %dl
	je	.L415
	movl	%esi, line_no(%rip)
.L415:
	movq	%rbx, src_i(%rip)
.L405:
	movl	12(%rsp), %esi
	leaq	.LC39(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L541:
	testb	%dl, %dl
	je	.L412
	movl	%esi, line_no(%rip)
.L412:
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
	je	.L543
.L414:
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	aalloc
	movq	%rax, %r9
	movzbl	0(%r13), %eax
	testb	%al, %al
	je	.L474
	movl	$1, %edx
	xorl	%edi, %edi
	movl	$9, %r11d
	jmp	.L421
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L417:
	movb	%al, -1(%r9,%rdx)
	movzbl	(%rsi), %eax
	movq	%rcx, %rdi
	testb	%al, %al
	je	.L544
.L477:
	addq	$1, %rdx
.L421:
	leaq	1(%rdi), %rcx
	leaq	0(%r13,%rcx), %rsi
	cmpb	$92, %al
	jne	.L417
	movzbl	(%rsi), %r10d
	testb	%r10b, %r10b
	je	.L417
	movl	$10, %eax
	cmpb	$110, %r10b
	je	.L420
	cmpb	$116, %r10b
	movl	%r10d, %eax
	cmove	%r11d, %eax
.L420:
	addq	$2, %rdi
	movb	%al, -1(%r9,%rdx)
	leaq	0(%r13,%rdi), %rsi
	movzbl	(%rsi), %eax
	testb	%al, %al
	jne	.L477
	.p2align 4
	.p2align 3
.L544:
	addq	%r9, %rdx
.L416:
	movb	$0, (%rdx)
	movl	$3, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L516
.L425:
	subl	$33, %ecx
	cmpb	$93, %cl
	ja	.L440
	leaq	.L442(%rip), %rsi
	movzbl	%cl, %ecx
	movslq	(%rsi,%rcx,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L442:
	.long	.L429-.L442
	.long	.L440-.L442
	.long	.L463-.L442
	.long	.L440-.L442
	.long	.L462-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L461-.L442
	.long	.L460-.L442
	.long	.L459-.L442
	.long	.L458-.L442
	.long	.L457-.L442
	.long	.L437-.L442
	.long	.L455-.L442
	.long	.L454-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L423-.L442
	.long	.L452-.L442
	.long	.L431-.L442
	.long	.L465-.L442
	.long	.L434-.L442
	.long	.L448-.L442
	.long	.L447-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L446-.L442
	.long	.L440-.L442
	.long	.L445-.L442
	.long	.L444-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L440-.L442
	.long	.L478-.L442
	.long	.L440-.L442
	.long	.L443-.L442
	.long	.L441-.L442
	.text
	.p2align 4,,10
	.p2align 3
.L532:
	cmpq	%r14, %r13
	jnb	.L425
	cmpb	$61, (%r15,%r13)
	je	.L545
.L429:
	movl	$34, %eax
	jmp	.L427
	.p2align 4,,10
	.p2align 3
.L533:
	cmpq	%r14, %r13
	jnb	.L431
	cmpb	$61, (%r15,%r13)
	je	.L432
.L431:
	movl	$21, %eax
	jmp	.L427
.L534:
	cmpq	%r14, %r13
	jnb	.L434
	cmpb	$61, (%r15,%r13)
	je	.L435
.L434:
	movl	$20, %eax
	jmp	.L427
.L457:
	movl	$10, %eax
	jmp	.L427
.L454:
	movl	$33, %eax
	jmp	.L427
.L455:
	movl	$13, %eax
	jmp	.L427
.L458:
	movl	$30, %eax
	jmp	.L427
.L459:
	movl	$32, %eax
	jmp	.L427
.L462:
	movl	$18, %eax
	jmp	.L427
.L463:
	movl	$15, %eax
	jmp	.L427
.L452:
	movl	$12, %eax
	jmp	.L427
.L448:
	movl	$16, %eax
	jmp	.L427
.L441:
	movl	$19, %eax
	jmp	.L427
.L443:
	movl	$7, %eax
	jmp	.L427
.L444:
	movl	$17, %eax
	jmp	.L427
.L445:
	movl	$9, %eax
	jmp	.L427
.L446:
	movl	$8, %eax
	jmp	.L427
.L447:
	movl	$14, %eax
	jmp	.L427
.L545:
	addq	$2, %rbp
	movl	$24, 32(%rsp)
	movq	%rbp, src_i(%rip)
	.p2align 4
	.p2align 3
.L517:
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
	jmp	.L368
.L432:
	addq	$2, %rbp
	movl	$25, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L517
.L435:
	addq	$2, %rbp
	movl	$26, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L517
.L539:
	movq	%r13, %rbp
	jmp	.L398
.L438:
	addq	$2, %rbp
	movl	$29, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L517
.L436:
	cmpl	$38, %ebx
	jne	.L439
	cmpq	%r14, %r13
	jnb	.L440
	cmpb	$38, (%r15,%r13)
	je	.L546
.L440:
	movl	12(%rsp), %esi
	movl	%ebx, %edx
	leaq	.LC40(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L439:
	cmpl	$124, %ebx
	jne	.L425
	cmpq	%r14, %r13
	jnb	.L440
	cmpb	$124, (%r15,%r13)
	jne	.L440
	addq	$2, %rbp
	movl	$36, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L517
.L526:
	movq	src_i(%rip), %rcx
	cmpq	%r14, %rcx
	jnb	.L515
	movq	%rcx, %rax
	xorl	%edx, %edx
	jmp	.L374
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L376:
	addq	$1, %rax
	movl	$1, %edx
	cmpq	%rax, %r14
	je	.L547
	movq	%rax, %rbp
.L374:
	cmpb	$10, (%r15,%rax)
	jne	.L376
	testb	%dl, %dl
	je	.L479
	movq	%rbp, src_i(%rip)
	jmp	.L368
.L543:
	addl	$1, line_no(%rip)
	jmp	.L414
.L537:
	testb	$8, -1(%r9)
	je	.L523
	leaq	(%rbx,%rbx,4), %rdi
	movq	$-49, %rbx
	addq	%rdi, %rdi
	jmp	.L393
.L536:
	addq	$2, %rbp
	movl	$28, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L517
.L426:
	addq	$2, %rbp
	movl	$23, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L517
.L546:
	addq	$2, %rbp
	movl	$35, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L517
.L479:
	movq	%rcx, %rbp
	jmp	.L368
.L474:
	movq	%r9, %rdx
	jmp	.L416
.L547:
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
	jmp	.L366
.L461:
	.cfi_restore_state
	movl	$4, %eax
	jmp	.L427
.L478:
	movl	$6, %eax
	jmp	.L427
.L542:
	testb	%dl, %dl
	je	.L408
	movl	%esi, line_no(%rip)
.L408:
	movq	%rbp, src_i(%rip)
	jmp	.L405
.L460:
	movl	$5, %eax
	jmp	.L427
.L466:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movl	$1, 12(%rsp)
	jmp	.L366
	.cfi_endproc
.LFE33:
	.size	lex_all, .-lex_all
	.section	.rodata.str1.1
.LC41:
	.string	"too many locals"
.LC42:
	.string	"compile cmp"
	.section	.rodata.str1.8
	.align 8
.LC43:
	.string	"compile: unsupported call/expr (use eval)"
	.text
	.p2align 4
	.type	compile_expr, @function
compile_expr:
.LFB82:
	.cfi_startproc
	subq	$56, %rsp
	.cfi_def_cfa_offset 64
	cmpl	$8, (%rsi)
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	ja	.L631
	movl	(%rsi), %eax
	leaq	.L551(%rip), %rdx
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L551:
	.long	.L550-.L551
	.long	.L556-.L551
	.long	.L555-.L551
	.long	.L554-.L551
	.long	.L553-.L551
	.long	.L552-.L551
	.long	.L631-.L551
	.long	.L631-.L551
	.long	.L550-.L551
	.text
	.p2align 4,,10
	.p2align 3
.L550:
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	(%rdi), %rdi
	cmpl	%eax, %edx
	jl	.L570
	testl	%eax, %eax
	je	.L612
	addl	%eax, %eax
	movslq	%eax, %rsi
.L571:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L570:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$1, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	8(%rbp), %rsi
	movq	8(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	movq	16(%rsp), %rbp
	.cfi_restore 6
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	jmp	em_i64
	.p2align 4,,10
	.p2align 3
.L631:
	.cfi_restore_state
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
.L549:
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 32(%rsp)
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L556:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	%r12, 24(%rsp)
	movq	%r14, 40(%rsp)
	movq	(%rdi), %rdi
	movq	%r15, 48(%rsp)
	cmpl	%eax, %edx
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jl	.L562
	testl	%eax, %eax
	jne	.L637
	movl	$256, %esi
	movl	$256, %eax
.L563:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L562:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$2, (%rdi,%rdx)
	movl	24(%rbx), %eax
	movq	16(%rbp), %r14
	movq	16(%rbx), %r12
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L564
	movq	%r13, 32(%rsp)
	xorl	%ebp, %ebp
	.cfi_offset 13, -32
	movl	%eax, %r13d
	jmp	.L567
	.p2align 4,,10
	.p2align 3
.L565:
	addq	$1, %rbp
	cmpq	%rbp, %r13
	je	.L638
.L567:
	movq	(%r12,%rbp,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L565
	movq	32(%rsp), %r13
	.cfi_restore 13
	movslq	%ebp, %rsi
.L566:
	movq	16(%rsp), %rbp
	.cfi_restore 6
	movq	24(%rsp), %r12
	.cfi_restore 12
	movq	%rbx, %rdi
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	8(%rsp), %rbx
	.cfi_restore 3
	movq	48(%rsp), %r15
	.cfi_restore 15
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	jmp	em_i64
	.p2align 4,,10
	.p2align 3
.L555:
	.cfi_def_cfa_offset 64
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	movl	40(%rdi), %eax
	movq	%r13, 32(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 15, -16
	movq	32(%rdi), %r13
	movq	%r12, 24(%rsp)
	movl	%eax, %r15d
	movq	%r14, 40(%rsp)
	testl	%eax, %eax
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	jle	.L639
	movq	16(%rsi), %r14
	movl	%eax, %r12d
	xorl	%ebp, %ebp
	jmp	.L574
	.p2align 4,,10
	.p2align 3
.L572:
	addq	$1, %rbp
	cmpq	%rbp, %r12
	je	.L640
.L574:
	movq	0(%r13,%rbp,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L572
	movslq	%ebp, %rbp
.L573:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L578
	testl	%eax, %eax
	jne	.L641
	movl	$256, %esi
	movl	$256, %eax
.L579:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L578:
	leal	1(%rdx), %eax
	movq	%rbp, %rsi
	movl	%eax, 8(%rbx)
	movb	$17, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	16(%rsp), %rbp
	.cfi_restore 6
	movq	8(%rsp), %rbx
	.cfi_restore 3
	movq	24(%rsp), %r12
	.cfi_restore 12
	movq	32(%rsp), %r13
	.cfi_restore 13
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	jmp	em_i64
	.p2align 4,,10
	.p2align 3
.L553:
	.cfi_def_cfa_offset 64
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	movq	48(%rsi), %rsi
	call	compile_expr
	movq	56(%rbp), %rsi
	movq	%rbx, %rdi
	call	compile_expr
	movzbl	64(%rbp), %eax
	movl	$6, %ebp
	subl	$42, %eax
	cmpb	$3, %al
	ja	.L580
	movzbl	%al, %eax
	leaq	CSWTCH.275(%rip), %rdx
	movzbl	(%rdx,%rax), %ebp
.L580:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L581
	testl	%eax, %eax
	jne	.L642
	movl	$256, %esi
	movl	$256, %eax
.L582:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L581:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	%bpl, (%rdi,%rdx)
	movq	8(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	movq	16(%rsp), %rbp
	.cfi_restore 6
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L552:
	.cfi_restore_state
	movq	48(%rsi), %rsi
	call	compile_expr
	movq	56(%rbp), %rsi
	movq	%rbx, %rdi
	call	compile_expr
	movzbl	64(%rbp), %eax
	subl	$33, %eax
	cmpb	$43, %al
	ja	.L584
	leaq	.L586(%rip), %rdx
	movzbl	%al, %eax
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L586:
	.long	.L591-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L590-.L586
	.long	.L589-.L586
	.long	.L588-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L587-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L584-.L586
	.long	.L585-.L586
	.text
	.p2align 4,,10
	.p2align 3
.L554:
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
	movq	24(%rsi), %r12
	leaq	.LC15(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L604
	cmpl	$1, 40(%rbp)
	je	.L643
.L604:
	leaq	.LC23(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L549
	cmpl	$2, 40(%rbp)
	jne	.L549
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L607
	testl	%eax, %eax
	je	.L623
	addl	%eax, %eax
	movslq	%eax, %rsi
.L608:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L607:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$8, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
.L548:
	movq	8(%rsp), %rbx
	.cfi_restore 3
	movq	16(%rsp), %rbp
	.cfi_restore 6
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L638:
	.cfi_def_cfa_offset 64
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	32(%rsp), %r13
	.cfi_restore 13
.L564:
	movl	28(%rbx), %eax
	cmpl	%eax, %r15d
	jl	.L568
	testl	%eax, %eax
	je	.L611
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$3, %rsi
.L569:
	movl	%eax, 28(%rbx)
	movq	%r12, %rdi
	call	realloc@PLT
	movl	24(%rbx), %r15d
	movq	%rax, 16(%rbx)
	movq	%rax, %r12
.L568:
	movslq	%r15d, %rsi
	leal	1(%r15), %eax
	movq	%r14, (%r12,%rsi,8)
	movl	%eax, 24(%rbx)
	jmp	.L566
	.p2align 4,,10
	.p2align 3
.L612:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L571
	.p2align 4,,10
	.p2align 3
.L623:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L608
	.p2align 4,,10
	.p2align 3
.L640:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$63, %r15d
	jg	.L644
.L576:
	movslq	%r15d, %rbp
	leal	1(%r15), %r12d
	movq	%r14, 0(%r13,%rbp,8)
	movl	%r12d, 40(%rbx)
	jmp	.L573
.L584:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC42(%rip), %rdi
	xorl	%eax, %eax
	movq	%r12, 24(%rsp)
	movq	%r13, 32(%rsp)
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L637:
	.cfi_restore 13
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L563
	.p2align 4,,10
	.p2align 3
.L642:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L582
	.p2align 4,,10
	.p2align 3
.L641:
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L579
	.p2align 4,,10
	.p2align 3
.L643:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L605
	testl	%eax, %eax
	je	.L622
	addl	%eax, %eax
	movslq	%eax, %rsi
.L606:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L605:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$7, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
	jmp	.L548
.L585:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L600
	testl	%eax, %eax
	je	.L620
	addl	%eax, %eax
	movslq	%eax, %rsi
.L601:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L600:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$15, (%rdi,%rdx)
	jmp	.L548
.L591:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L594
	testl	%eax, %eax
	je	.L617
	addl	%eax, %eax
	movslq	%eax, %rsi
.L595:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L594:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$12, (%rdi,%rdx)
	jmp	.L548
.L587:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L602
	testl	%eax, %eax
	je	.L621
	addl	%eax, %eax
	movslq	%eax, %rsi
.L603:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L602:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$16, (%rdi,%rdx)
	jmp	.L548
.L588:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L598
	testl	%eax, %eax
	je	.L619
	addl	%eax, %eax
	movslq	%eax, %rsi
.L599:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L598:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$14, (%rdi,%rdx)
	jmp	.L548
.L589:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L592
	testl	%eax, %eax
	je	.L616
	addl	%eax, %eax
	movslq	%eax, %rsi
.L593:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L592:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$11, (%rdi,%rdx)
	jmp	.L548
.L590:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L596
	testl	%eax, %eax
	je	.L618
	addl	%eax, %eax
	movslq	%eax, %rsi
.L597:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L596:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$13, (%rdi,%rdx)
	jmp	.L548
	.p2align 4,,10
	.p2align 3
.L611:
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	$256, %esi
	movl	$32, %eax
	jmp	.L569
.L639:
	.cfi_offset 13, -32
	testq	%r13, %r13
	jne	.L632
	movl	$8, %esi
	movl	$64, %edi
	call	calloc@PLT
	movq	%rax, 32(%rbx)
	movq	%rax, %r13
.L632:
	movq	16(%rbp), %r14
	jmp	.L576
.L617:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L595
.L621:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L603
.L619:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L599
.L616:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L593
.L618:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L597
.L620:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L601
.L622:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L606
.L644:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	.LC41(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE82:
	.size	compile_expr, .-compile_expr
	.section	.rodata.str1.1
.LC44:
	.string	"locals"
	.section	.rodata.str1.8
	.align 8
.LC45:
	.string	"compile: stmt kind %d use eval"
	.text
	.p2align 4
	.type	compile_stmts, @function
compile_stmts:
.LFB84:
	.cfi_startproc
	testl	%edx, %edx
	jle	.L729
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movl	%edx, %edx
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	salq	$7, %rdx
	leaq	.L649(%rip), %r14
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	leaq	(%rsi,%rdx), %rax
	movq	%rdi, %r13
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	subq	$40, %rsp
	.cfi_def_cfa_offset 96
	movq	%rax, 16(%rsp)
	.p2align 4
	.p2align 3
.L700:
	movl	0(%rbp), %esi
	cmpl	$5, %esi
	ja	.L647
	movslq	(%r14,%rsi,4), %rax
	addq	%r14, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L649:
	.long	.L651-.L649
	.long	.L652-.L649
	.long	.L652-.L649
	.long	.L651-.L649
	.long	.L650-.L649
	.long	.L648-.L649
	.text
	.p2align 4,,10
	.p2align 3
.L652:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movq	8(%rbp), %rax
	movq	32(%r13), %r15
	movq	%rax, 8(%rsp)
	movl	40(%r13), %eax
	movl	%eax, 28(%rsp)
	testl	%eax, %eax
	jle	.L653
	movl	%eax, %ebx
	xorl	%r12d, %r12d
	jmp	.L656
	.p2align 4,,10
	.p2align 3
.L654:
	addq	$1, %r12
	cmpq	%r12, %rbx
	je	.L733
.L656:
	movq	(%r15,%r12,8), %rdi
	movq	8(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L654
	movslq	%r12d, %rbx
.L655:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L661
	testl	%eax, %eax
	je	.L701
	addl	%eax, %eax
	movslq	%eax, %rsi
.L662:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L661:
	leal	1(%rdx), %eax
	xorl	%r12d, %r12d
	movl	%eax, 8(%r13)
	movb	$18, (%rdi,%rdx)
	jmp	.L665
	.p2align 4,,10
	.p2align 3
.L734:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L664:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L663:
	leal	1(%rdx), %eax
	addl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	%r15b, (%rdi,%rdx)
	cmpl	$64, %r12d
	je	.L666
.L665:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	%rbx, %r15
	movl	%r12d, %ecx
	movq	0(%r13), %rdi
	sarq	%cl, %r15
	cmpl	%eax, %edx
	jl	.L663
	testl	%eax, %eax
	jne	.L734
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L664
	.p2align 4,,10
	.p2align 3
.L651:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movl	0(%rbp), %edx
	testl	%edx, %edx
	jne	.L666
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	jne	.L735
.L667:
	movq	24(%rax), %rdi
	leaq	.LC15(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L736
	.p2align 4
	.p2align 3
.L666:
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L700
.L743:
	addq	$40, %rsp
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
.L648:
	.cfi_restore_state
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	movslq	8(%r13), %r15
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L686
	testl	%eax, %eax
	je	.L709
	addl	%eax, %eax
	movslq	%eax, %rsi
.L687:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L686:
	leal	1(%rdx), %eax
	movl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L691
	.p2align 4,,10
	.p2align 3
.L737:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L689:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L688:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %r12d
	je	.L690
	movslq	8(%r13), %rdx
.L691:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L688
	testl	%eax, %eax
	jne	.L737
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L689
	.p2align 4,,10
	.p2align 3
.L650:
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L672
	testl	%eax, %eax
	je	.L705
	addl	%eax, %eax
	movslq	%eax, %rsi
.L673:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L672:
	leal	1(%rdx), %eax
	movl	$8, %ebx
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movslq	%r12d, %rdx
	jmp	.L677
	.p2align 4,,10
	.p2align 3
.L738:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L675:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L674:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %ebx
	je	.L676
	movslq	8(%r13), %rdx
.L677:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L674
	testl	%eax, %eax
	jne	.L738
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L675
	.p2align 4,,10
	.p2align 3
.L733:
	cmpl	$63, 28(%rsp)
	jg	.L739
.L658:
	movslq	28(%rsp), %rbx
	movq	8(%rsp), %rcx
	movq	%rcx, (%r15,%rbx,8)
	leal	1(%rbx), %r15d
	movl	%r15d, 40(%r13)
	jmp	.L655
	.p2align 4,,10
	.p2align 3
.L676:
	movl	40(%rbp), %edx
	movq	32(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L740
.L678:
	leal	1(%rdx), %eax
	movl	$8, %r15d
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L682
	.p2align 4,,10
	.p2align 3
.L742:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L681:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L680:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	movslq	8(%r13), %rdx
	subl	$1, %r15d
	je	.L741
.L682:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L680
	testl	%eax, %eax
	jne	.L742
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L681
	.p2align 4,,10
	.p2align 3
.L740:
	testl	%eax, %eax
	je	.L707
	addl	%eax, %eax
	movslq	%eax, %rsi
.L679:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L678
	.p2align 4,,10
	.p2align 3
.L741:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L683:
	movq	0(%r13), %rax
	movq	%rdx, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L683
	movq	48(%rbp), %rsi
	testq	%rsi, %rsi
	je	.L684
	movl	56(%rbp), %edx
	movq	%r13, %rdi
	call	compile_stmts
.L684:
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L685:
	movl	%r15d, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdx
	addl	$8, %r15d
	sarq	%cl, %rdx
	movb	%dl, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %r15d
	jne	.L685
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L700
	jmp	.L743
	.p2align 4,,10
	.p2align 3
.L690:
	movl	72(%rbp), %edx
	movq	64(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L744
.L692:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movl	$8, %edx
	movslq	%r12d, %rax
	jmp	.L697
	.p2align 4,,10
	.p2align 3
.L745:
	addl	%ecx, %ecx
	movslq	%ecx, %rsi
.L695:
	movl	%ecx, 12(%r13)
	movl	%edx, 8(%rsp)
	call	realloc@PLT
	movl	8(%rsp), %edx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	movslq	8(%r13), %rax
.L694:
	leal	1(%rax), %ecx
	movl	%ecx, 8(%r13)
	movb	$0, (%rdi,%rax)
	subl	$1, %edx
	je	.L696
	movslq	8(%r13), %rax
.L697:
	movl	12(%r13), %ecx
	movq	0(%r13), %rdi
	cmpl	%eax, %ecx
	jg	.L694
	testl	%ecx, %ecx
	jne	.L745
	movl	$256, %esi
	movl	$256, %ecx
	jmp	.L695
	.p2align 4,,10
	.p2align 3
.L744:
	testl	%eax, %eax
	je	.L711
	addl	%eax, %eax
	movslq	%eax, %rsi
.L693:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L692
	.p2align 4,,10
	.p2align 3
.L696:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L698:
	movq	0(%r13), %rax
	movq	%r15, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L698
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L699:
	movl	%edx, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdi
	addl	$8, %edx
	sarq	%cl, %rdi
	movb	%dil, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %edx
	jne	.L699
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L700
	jmp	.L743
	.p2align 4,,10
	.p2align 3
.L711:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L693
	.p2align 4,,10
	.p2align 3
.L707:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L679
	.p2align 4,,10
	.p2align 3
.L709:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L687
	.p2align 4,,10
	.p2align 3
.L701:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L662
	.p2align 4,,10
	.p2align 3
.L705:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L673
	.p2align 4,,10
	.p2align 3
.L735:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L668
	testl	%eax, %eax
	jne	.L746
	movl	$256, %esi
	movl	$256, %eax
.L669:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L668:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	movl	0(%rbp), %eax
	testl	%eax, %eax
	jne	.L666
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	je	.L667
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L700
	jmp	.L743
.L736:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L670
	testl	%eax, %eax
	jne	.L747
	movl	$256, %esi
	movl	$256, %eax
.L671:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L670:
	leal	1(%rdx), %eax
	subq	$-128, %rbp
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	cmpq	16(%rsp), %rbp
	jne	.L700
	jmp	.L743
.L746:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L669
.L729:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	ret
.L653:
	.cfi_def_cfa_offset 96
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	testq	%r15, %r15
	jne	.L658
	movl	$8, %esi
	movl	$64, %edi
	call	calloc@PLT
	movq	%rax, 32(%r13)
	movq	%rax, %r15
	jmp	.L658
.L747:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L671
.L647:
	leaq	.LC45(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L739:
	leaq	.LC44(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE84:
	.size	compile_stmts, .-compile_stmts
	.section	.rodata.str1.1
.LC46:
	.string	"line %d: ident"
.LC47:
	.string	"Unit"
.LC48:
	.string	"Int"
.LC49:
	.string	"Str"
.LC50:
	.string	"Bool"
.LC51:
	.string	"Float"
.LC52:
	.string	"List"
.LC53:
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
	jne	.L791
	movq	8(%rax), %rbx
	leal	1(%r13), %eax
	movl	%eax, tp(%rip)
	movzbl	(%rbx), %r15d
	cmpl	$85, %r15d
	jne	.L751
	cmpb	$0, 1(%rbx)
	jne	.L751
.L753:
	xorl	%r12d, %r12d
.L748:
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
.L751:
	.cfi_restore_state
	leaq	.LC47(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L753
	cmpl	$73, %r15d
	jne	.L755
	cmpb	$0, 1(%rbx)
	je	.L748
.L755:
	leaq	.LC48(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L748
	cmpl	$83, %r15d
	jne	.L758
	cmpb	$0, 1(%rbx)
	je	.L759
.L758:
	leaq	.LC49(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L759
	cmpl	$66, %r15d
	jne	.L761
	cmpb	$0, 1(%rbx)
	je	.L762
.L761:
	leaq	.LC50(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L762
	cmpl	$70, %r15d
	jne	.L764
	cmpb	$0, 1(%rbx)
	jne	.L764
.L765:
	movl	$4, %r12d
	jmp	.L748
	.p2align 4,,10
	.p2align 3
.L764:
	leaq	.LC51(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L765
	cmpl	$76, %r15d
	jne	.L771
	cmpb	$0, 1(%rbx)
	je	.L767
.L771:
	leaq	.LC52(%rip), %rsi
	movq	%rbx, %rdi
	movl	$6, %r12d
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L748
.L767:
	cmpl	$8, 32(%r14,%rbp)
	je	.L792
.L768:
	movl	$5, %r12d
	jmp	.L748
	.p2align 4,,10
	.p2align 3
.L759:
	movl	$2, %r12d
	jmp	.L748
	.p2align 4,,10
	.p2align 3
.L762:
	movl	$3, %r12d
	jmp	.L748
.L792:
	addl	$2, %r13d
	movl	%r13d, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %r14
	movl	(%r14), %ecx
	cmpl	$9, %ecx
	jne	.L793
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L768
.L791:
	movl	24(%rax), %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L793:
	movl	24(%r14), %esi
	movl	$9, %edx
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE45:
	.size	parse_ty, .-parse_ty
	.section	.rodata.str1.1
.LC56:
	.string	"true"
.LC58:
	.string	"false"
.LC60:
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
	je	.L795
	cmpl	$3, %ecx
	je	.L829
	leaq	.LC56(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L830
	leaq	.LC58(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L831
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	leaq	0(%rbp,%rdx), %rsi
	movl	(%rsi), %eax
	cmpl	$8, %eax
	je	.L832
	cmpl	$1, %eax
	je	.L833
	cmpl	$4, %eax
	je	.L834
	movl	24(%rsi), %esi
	leaq	.LC60(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L830:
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
.L794:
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
.L795:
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
	jmp	.L794
	.p2align 4,,10
	.p2align 3
.L829:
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
	jmp	.L794
	.p2align 4,,10
	.p2align 3
.L831:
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
	jmp	.L794
	.p2align 4,,10
	.p2align 3
.L832:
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
	je	.L835
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	movl	$32, %esi
	.cfi_offset 14, -24
	movl	$4, %r14d
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	xorl	%r15d, %r15d
.L802:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L808:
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
	je	.L836
	cmpl	$9, %edx
	jne	.L837
	leal	1(%r15), %edx
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	%rdx, %rbp
	salq	$3, %rdx
.L803:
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
	jmp	.L794
	.p2align 4,,10
	.p2align 3
.L833:
	movl	32(%rbp,%rdx), %eax
	leal	1(%rcx), %ebx
	movq	8(%rsi), %r12
	movl	%ebx, tp(%rip)
	cmpl	$13, %eax
	je	.L838
.L810:
	cmpl	$4, %eax
	je	.L839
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
	jmp	.L794
	.p2align 4,,10
	.p2align 3
.L834:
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
	jne	.L840
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L794
	.p2align 4,,10
	.p2align 3
.L835:
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L803
	.p2align 4,,10
	.p2align 3
.L838:
	movq	%r14, 40(%rsp)
	leaq	64(%rbp,%rdx), %r8
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L812:
	cmpl	$1, (%r8)
	jne	.L841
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
	je	.L812
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L810
	.p2align 4,,10
	.p2align 3
.L839:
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
	je	.L842
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	.cfi_offset 14, -24
	xorl	%r14d, %r14d
	movl	$32, %esi
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	movl	$4, %r15d
.L814:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L818:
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
	je	.L843
	cmpl	$5, %ecx
	jne	.L844
	leal	1(%r14), %ebp
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %rcx
	salq	$3, %rbp
.L815:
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
	jmp	.L794
	.p2align 4,,10
	.p2align 3
.L836:
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	1(%r15), %rax
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	movq	%rax, %r15
	cmpl	%eax, %r14d
	jg	.L808
	leal	(%r14,%r14), %esi
	movl	%esi, %r14d
	salq	$3, %rsi
	jmp	.L802
	.p2align 4,,10
	.p2align 3
.L843:
	leaq	1(%r14), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, %r14
	cmpl	%eax, %r15d
	jg	.L818
	leal	(%r15,%r15), %esi
	movl	%esi, %r15d
	salq	$3, %rsi
	jmp	.L814
.L842:
	.cfi_restore 14
	.cfi_restore 15
	xorl	%ebp, %ebp
	xorl	%ecx, %ecx
	xorl	%r12d, %r12d
	jmp	.L815
.L840:
	movl	24(%rbp), %esi
	movl	$5, %edx
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	leaq	.LC53(%rip), %rdi
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L841:
	movl	24(%r8), %esi
	leal	1(%rbx), %edx
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, tp(%rip)
	call	die
.L837:
	movl	24(%rax), %esi
	movl	%edx, %ecx
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	movl	$9, %edx
	call	die
.L844:
	movl	24(%rax), %eax
	movl	$5, %edx
	leaq	.LC53(%rip), %rdi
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
	jmp	.L846
	.p2align 4,,10
	.p2align 3
.L852:
	cmpl	$33, %edx
	jne	.L851
	movl	$47, %r13d
.L847:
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
.L846:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$32, %edx
	jne	.L852
	movl	$42, %r13d
	jmp	.L847
	.p2align 4,,10
	.p2align 3
.L851:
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
	jmp	.L854
	.p2align 4,,10
	.p2align 3
.L860:
	cmpl	$31, %edx
	jne	.L859
	movl	$45, %r13d
.L855:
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
.L854:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$30, %edx
	jne	.L860
	movl	$43, %r13d
	jmp	.L855
	.p2align 4,,10
	.p2align 3
.L859:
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
	je	.L864
	cmpl	$24, %eax
	je	.L865
	cmpl	$21, %eax
	je	.L866
	cmpl	$20, %eax
	je	.L867
	cmpl	$25, %eax
	je	.L868
	movq	%rbp, %rbx
	movl	$71, %r12d
	cmpl	$26, %eax
	je	.L862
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
.L864:
	.cfi_restore_state
	movl	$61, %r12d
.L862:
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
.L866:
	.cfi_restore_state
	movl	$60, %r12d
	jmp	.L862
	.p2align 4,,10
	.p2align 3
.L865:
	movl	$33, %r12d
	jmp	.L862
	.p2align 4,,10
	.p2align 3
.L867:
	movl	$62, %r12d
	jmp	.L862
	.p2align 4,,10
	.p2align 3
.L868:
	movl	$76, %r12d
	jmp	.L862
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
	je	.L872
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L872:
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
	je	.L872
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
	je	.L878
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L878:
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
	je	.L878
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE52:
	.size	parse_or, .-parse_or
	.section	.rodata.str1.1
.LC62:
	.string	"return"
.LC63:
	.string	"while"
.LC64:
	.string	"if"
.LC65:
	.string	"else"
.LC66:
	.string	"match"
.LC67:
	.string	"line %d: match pat"
.LC68:
	.string	"=>"
.LC69:
	.string	"line %d: match arm >"
.LC70:
	.string	"for"
.LC71:
	.string	"in"
.LC72:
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
	leaq	.LC62(%rip), %rdi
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
	jne	.L884
	movslq	tp(%rip), %rdx
	movq	%rbp, 384(%rsp)
	.cfi_offset 6, -48
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$17, %edx
	je	.L885
	cmpl	$14, %edx
	je	.L960
	leaq	.LC63(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L889
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$16, 0(%rbp,%rdx)
	je	.L961
	leaq	.LC64(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L896
	movslq	%eax, %rdx
	movq	%r12, 392(%rsp)
	salq	$5, %rdx
	cmpl	$15, 0(%rbp,%rdx)
	.cfi_offset 12, -40
	je	.L962
	leaq	.LC66(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L907
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L906:
	call	parse_or
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$6, %ecx
	jne	.L963
	leaq	32(%rbp,%rax), %rsi
	addl	$1, %edx
	xorl	%r12d, %r12d
	movl	(%rsi), %eax
	movl	%edx, tp(%rip)
	cmpl	$7, %eax
	je	.L964
	movl	$0, 48(%rsp)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
.L909:
	testl	%eax, %eax
	je	.L965
	cmpl	$2, %eax
	je	.L966
	cmpl	$1, %eax
	jne	.L913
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
	jne	.L959
	movq	8(%rsi), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, 16(%rcx)
.L912:
	movslq	%edx, %rax
	salq	$5, %rax
	movl	0(%rbp,%rax), %eax
	cmpl	$20, %eax
	je	.L955
	cmpl	$29, %eax
	je	.L955
	leaq	.LC68(%rip), %rdi
	movq	%rcx, (%rsp)
	call	match_id
	movl	tp(%rip), %edx
	movq	(%rsp), %rcx
	testb	%al, %al
	jne	.L917
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	je	.L955
	movl	24(%rax), %esi
	leaq	.LC69(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L885:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movl	%eax, tp(%rip)
.L884:
	call	parse_or
	movl	$3, 96(%rsp)
	movq	%rax, 112(%rsp)
.L888:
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
	jne	.L967
	movq	%rbx, %rax
	movq	376(%rsp), %rbx
	addq	$424, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L960:
	.cfi_def_cfa_offset 432
	.cfi_offset 6, -48
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L889:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L968
	call	parse_or
.L894:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$5, 96(%rsp)
	call	parse_block_into
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L888
	.p2align 4,,10
	.p2align 3
.L968:
	.cfi_restore_state
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L956
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L969
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L894
	.p2align 4,,10
	.p2align 3
.L961:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L896:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L970
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
	call	parse_or
.L901:
	leaq	136(%rsp), %rsi
	leaq	128(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$4, 96(%rsp)
	call	parse_block_into
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$11, 0(%rbp,%rax)
	je	.L971
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	leaq	.LC65(%rip), %rdi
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
	je	.L904
.L903:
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
.L904:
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
	jmp	.L888
	.p2align 4,,10
	.p2align 3
.L955:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
.L917:
	movslq	%edx, %rdx
	movq	%rcx, (%rsp)
	salq	$5, %rdx
	cmpl	$6, 0(%rbp,%rdx)
	je	.L972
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
.L920:
	movl	48(%rsp), %eax
	cmpl	%r12d, %eax
	jg	.L921
	testl	%eax, %eax
	je	.L944
	addl	%eax, %eax
	movl	%eax, 48(%rsp)
	cltq
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, (%rsp)
.L922:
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
.L921:
	movslq	tp(%rip), %rsi
	movq	%rdx, (%r14,%r12,8)
	movq	%rcx, (%r15,%r12,8)
	movq	%rsi, %rdx
	salq	$5, %rsi
	movl	%r8d, 0(%r13,%r12,4)
	addq	%rbp, %rsi
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	.L923
	addq	$1, %r12
	jmp	.L909
	.p2align 4,,10
	.p2align 3
.L972:
	leaq	92(%rsp), %rsi
	leaq	224(%rsp), %rdi
	call	parse_block_into
	movl	92(%rsp), %r8d
	movq	(%rsp), %rcx
	movq	224(%rsp), %rdx
	jmp	.L920
	.p2align 4,,10
	.p2align 3
.L907:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	cmpl	$18, 0(%rbp,%rdx)
	je	.L973
	leaq	.LC70(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L928
	movl	tp(%rip), %eax
.L927:
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	0(%rbp,%rcx), %rsi
	movl	(%rsi), %edi
	cmpl	$1, -32(%rbp,%rcx)
	je	.L974
	cmpl	$1, %edi
	jne	.L975
	leaq	32(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$19, %ecx
	jne	.L976
	addl	$2, %eax
	movq	8(%rsi), %r12
	movl	%eax, tp(%rip)
	call	parse_or
.L933:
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
	jmp	.L888
	.p2align 4,,10
	.p2align 3
.L966:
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
	jmp	.L912
	.p2align 4,,10
	.p2align 3
.L970:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L956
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
	jne	.L958
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L901
	.p2align 4,,10
	.p2align 3
.L944:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	$16, (%rsp)
	movl	$32, %esi
	movl	$4, 48(%rsp)
	jmp	.L922
	.p2align 4,,10
	.p2align 3
.L928:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC72(%rip), %rdi
	call	match_id
	movl	%eax, %esi
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rcx
	movl	(%rcx), %r12d
	testb	%sil, %sil
	jne	.L977
	cmpl	$1, %r12d
	jne	.L939
	movl	32(%rbp,%rax), %eax
	leal	-27(%rax), %esi
	cmpl	$1, %esi
	jbe	.L978
.L939:
	call	parse_or
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rax, 112(%rsp)
	jmp	.L888
	.p2align 4,,10
	.p2align 3
.L962:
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
	jmp	.L906
	.p2align 4,,10
	.p2align 3
.L971:
	.cfi_restore_state
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L903
	.p2align 4,,10
	.p2align 3
.L923:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	1(%r12), %eax
	movq	%rax, %r9
	leaq	0(,%rax,8), %rbp
	leaq	0(,%rax,4), %r12
.L910:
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
	jmp	.L888
	.p2align 4,,10
	.p2align 3
.L973:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L927
	.p2align 4,,10
	.p2align 3
.L974:
	cmpl	$4, %edi
	jne	.L979
	leaq	32(%rbp,%rcx), %rdx
	cmpl	$1, (%rdx)
	jne	.L980
	addl	$2, %eax
	leaq	.LC71(%rip), %rdi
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
	jne	.L958
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L933
.L964:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	xorl	%r9d, %r9d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L910
.L977:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	cmpl	$1, %r12d
	jne	.L981
	leaq	32(%rbp,%rax), %rsi
	movl	(%rsi), %eax
	cmpl	$27, %eax
	jne	.L982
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
	jmp	.L888
.L978:
	.cfi_restore_state
	movq	8(%rcx), %rbp
	addl	$2, %edx
	cmpl	$28, %eax
	je	.L941
	movl	$2, %r12d
.L941:
	movl	%edx, tp(%rip)
	call	parse_or
	movl	%r12d, 96(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rbp, 104(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L888
.L967:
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
.L956:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	movl	$4, %edx
	leaq	.LC53(%rip), %rdi
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L975:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L959:
	movl	24(%rsi), %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L969:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
.L958:
	movl	24(%rdx), %eax
	movl	%esi, %ecx
	movl	$5, %edx
	leaq	.LC53(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L913:
	movl	24(%rsi), %esi
	leaq	.LC67(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L965:
	movl	24(%rsi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC53(%rip), %rdi
	call	die
.L982:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %edx
	movl	24(%rsi), %esi
	movl	%eax, %ecx
	leaq	.LC53(%rip), %rdi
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
.L981:
	.cfi_restore_state
	movl	24(%rcx), %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L980:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC46(%rip), %rdi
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
.L979:
	.cfi_restore_state
	movl	24(%rsi), %esi
	movl	%edi, %ecx
	movl	$4, %edx
	xorl	%eax, %eax
	leaq	.LC53(%rip), %rdi
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L976:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC53(%rip), %rdi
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
.L963:
	movl	24(%rsi), %esi
	movl	$6, %edx
	leaq	.LC53(%rip), %rdi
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
	jne	.L1000
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	movl	(%rdi), %eax
	movl	%esi, tp(%rip)
	xorl	%ebx, %ebx
	cmpl	$7, %eax
	je	.L986
	movq	%r14, 72(%rsp)
	testl	%eax, %eax
	.cfi_offset 14, -24
	je	.L989
	xorl	%ebx, %ebx
	movl	$1024, %esi
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	movq	%rbx, %rdi
	movl	$8, %ebp
	call	realloc@PLT
	movq	%rax, %rbx
.L991:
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
	je	.L1001
	cmpl	$7, %ecx
	je	.L988
.L1002:
	testl	%ecx, %ecx
	je	.L989
	addq	$1, %r14
	movl	%r14d, %r13d
	cmpl	%r14d, %ebp
	jg	.L991
	leal	(%rbp,%rbp), %esi
	movq	%rbx, %rdi
	movq	%rsi, %rbp
	salq	$7, %rsi
	call	realloc@PLT
	movq	%rax, %rbx
	jmp	.L991
	.p2align 4,,10
	.p2align 3
.L1001:
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	movl	(%rdi), %ecx
	movl	%esi, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1002
.L988:
	leal	1(%r13), %ebp
	movq	72(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %r13
	salq	$7, %rbp
.L986:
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
	jne	.L1003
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
.L1000:
	.cfi_restore_state
	movl	24(%rdx), %esi
	leaq	.LC53(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	movq	%r14, 72(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L1003:
	.cfi_restore_state
	movq	%r14, 72(%rsp)
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L989:
	movl	24(%rdi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC53(%rip), %rdi
	call	die
	.cfi_endproc
.LFE55:
	.size	parse_block_into, .-parse_block_into
	.section	.rodata.str1.1
.LC73:
	.string	"net"
.LC74:
	.string	"post"
.LC75:
	.string	"fuel"
.LC76:
	.string	"fuel int"
.LC77:
	.string	"line %d: bad contract"
.LC78:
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
	subq	$184, %rsp
	.cfi_def_cfa_offset 240
	movslq	tp(%rip), %rdx
	movq	toks(%rip), %r13
	movq	%fs:40, %rax
	movq	%rax, 168(%rsp)
	xorl	%eax, %eax
	movq	cur_mod(%rip), %rax
	movaps	%xmm0, 80(%rsp)
	movaps	%xmm0, 96(%rsp)
	movq	%rax, 64(%rsp)
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	0(%r13,%rdx), %rcx
	movb	%dil, 80(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 128(%rsp)
	movaps	%xmm0, 144(%rsp)
	cmpl	$1, (%rcx)
	jne	.L1013
	movq	8(%rcx), %rcx
	leal	1(%rax), %esi
	movl	%esi, tp(%rip)
	leaq	32(%r13,%rdx), %rsi
	movq	%rcx, 72(%rsp)
	movl	(%rsi), %ecx
	cmpl	$4, %ecx
	jne	.L1060
	leaq	64(%r13,%rdx), %rcx
	addl	$2, %eax
	movl	(%rcx), %edx
	movl	%eax, tp(%rip)
	cmpl	$5, %edx
	je	.L1042
	cmpl	$1, %edx
	jne	.L1013
	xorl	%r14d, %r14d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1008:
	leal	1(%rax), %edi
	movslq	%edi, %rdx
	salq	$5, %rdx
	addq	%r13, %rdx
	movl	(%rdx), %esi
	cmpl	$11, %esi
	jne	.L1061
	addl	$2, %eax
	movq	8(%rcx), %r12
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %r15d
	cmpl	%r14d, %ebp
	jg	.L1010
	testl	%ebp, %ebp
	je	.L1044
	leal	(%rbp,%rbp), %esi
	movq	%rsi, %rbp
	salq	$4, %rsi
.L1011:
	movq	%rbx, %rdi
	call	realloc@PLT
	movq	%rax, %rbx
.L1010:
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
	je	.L1062
	cmpl	$5, %ecx
	jne	.L1063
	leal	1(%r14), %ebp
	movq	%rbp, %r14
	salq	$4, %rbp
.L1007:
	leal	1(%rax), %r12d
	movslq	%r12d, %r15
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	cmpl	$20, %edx
	je	.L1015
	cmpl	$29, %edx
	je	.L1015
	movl	%r12d, tp(%rip)
.L1016:
	subl	$33, %edx
	cmpl	$1, %edx
	jbe	.L1064
.L1017:
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	movq	%rax, %rdi
	movq	%rax, 88(%rsp)
	call	memcpy@PLT
	movq	%rbx, %rdi
	movl	%r14d, 96(%rsp)
	call	free@PLT
	movq	$1000000, 128(%rsp)
	cmpl	$14, (%r15)
	je	.L1025
.L1026:
	leaq	144(%rsp), %rdi
	leaq	152(%rsp), %rsi
	call	parse_block_into
	movl	fn_cap(%rip), %eax
	movq	88(%rsp), %r8
	movslq	nfns(%rip), %rdx
	movdqa	64(%rsp), %xmm1
	movzbl	80(%rsp), %r9d
	movzwl	104(%rsp), %r15d
	movzbl	106(%rsp), %r14d
	movq	96(%rsp), %rcx
	movdqa	112(%rsp), %xmm0
	movq	128(%rsp), %r13
	movzbl	136(%rsp), %r12d
	movq	144(%rsp), %rbp
	movl	152(%rsp), %ebx
	movq	fns(%rip), %rdi
	cmpl	%eax, %edx
	jl	.L1039
	testl	%eax, %eax
	je	.L1045
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$5, %rsi
.L1040:
	movl	%edx, 44(%rsp)
	movq	%rcx, 32(%rsp)
	movb	%r9b, 43(%rsp)
	movq	%r8, 8(%rsp)
	movaps	%xmm0, 48(%rsp)
	movaps	%xmm1, 16(%rsp)
	movl	%eax, fn_cap(%rip)
	call	realloc@PLT
	movdqa	48(%rsp), %xmm0
	movslq	44(%rsp), %rdx
	movq	%rax, fns(%rip)
	movdqa	16(%rsp), %xmm1
	movq	%rax, %rdi
	movq	32(%rsp), %rcx
	movzbl	43(%rsp), %r9d
	movq	8(%rsp), %r8
.L1039:
	leal	1(%rdx), %eax
	leaq	(%rdx,%rdx,2), %rdx
	salq	$5, %rdx
	movl	%eax, nfns(%rip)
	movb	%r9b, 16(%rdi,%rdx)
	movq	%r8, 24(%rdi,%rdx)
	movq	%rcx, 32(%rdi,%rdx)
	movw	%r15w, 40(%rdi,%rdx)
	movb	%r14b, 42(%rdi,%rdx)
	movq	%r13, 64(%rdi,%rdx)
	movb	%r12b, 72(%rdi,%rdx)
	movq	%rbp, 80(%rdi,%rdx)
	movl	%ebx, 88(%rdi,%rdx)
	movups	%xmm1, (%rdi,%rdx)
	movups	%xmm0, 48(%rdi,%rdx)
	movq	168(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1065
	addq	$184, %rsp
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
.L1062:
	.cfi_restore_state
	addl	$1, %eax
	leaq	32(%r13,%rdx), %rcx
	addq	$1, %r14
	movl	%eax, tp(%rip)
	cmpl	$1, (%rcx)
	je	.L1008
.L1013:
	movl	24(%rcx), %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1044:
	movl	$64, %esi
	movl	$4, %ebp
	jmp	.L1011
	.p2align 4,,10
	.p2align 3
.L1066:
	leaq	.LC74(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1030
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1056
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
	jne	.L1058
	movq	%rdx, 120(%rsp)
	addl	$1, %r12d
.L1029:
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	cmpl	$14, 0(%r13,%rax)
	jne	.L1026
.L1025:
	addl	$1, %r12d
	leaq	.LC78(%rip), %rdi
	movl	%r12d, tp(%rip)
	call	match_id
	testb	%al, %al
	je	.L1066
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1056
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
	jne	.L1058
	movq	%rdx, 112(%rsp)
	addl	$1, %r12d
	jmp	.L1029
	.p2align 4,,10
	.p2align 3
.L1064:
	addl	$1, %r12d
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	leaq	0(%r13,%rax), %r15
	cmpl	$1, (%r15)
	jne	.L1017
	movq	8(%r15), %rdi
	leaq	64(%r13,%rax), %rdx
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	jne	.L1019
	.p2align 4
	.p2align 3
.L1067:
	cmpb	$111, 1(%rdi)
	jne	.L1019
	cmpb	$0, 2(%rdi)
	jne	.L1019
	movb	$1, 104(%rsp)
.L1020:
	movq	%rdx, %r15
	cmpl	$10, -32(%rdx)
	je	.L1023
	addl	$1, %r12d
	subq	$32, %r15
	movl	%r12d, tp(%rip)
	jmp	.L1017
	.p2align 4,,10
	.p2align 3
.L1023:
	addl	$2, %r12d
	addq	$64, %rdx
	movl	%r12d, tp(%rip)
	cmpl	$1, -64(%rdx)
	jne	.L1017
	movq	8(%r15), %rdi
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	je	.L1067
.L1019:
	cmpl	$102, %eax
	jne	.L1022
	cmpb	$115, 1(%rdi)
	jne	.L1022
	cmpb	$0, 2(%rdi)
	jne	.L1022
	movb	$1, 105(%rsp)
	jmp	.L1020
	.p2align 4,,10
	.p2align 3
.L1022:
	leaq	.LC73(%rip), %rsi
	movq	%rdx, 8(%rsp)
	call	strcmp@PLT
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1020
	movb	$1, 106(%rsp)
	jmp	.L1020
	.p2align 4,,10
	.p2align 3
.L1015:
	addl	$2, %eax
	movl	%eax, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %r15
	movl	%eax, 100(%rsp)
	movq	%r15, %r12
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	jmp	.L1016
	.p2align 4,,10
	.p2align 3
.L1042:
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1045:
	movl	$3072, %esi
	movl	$32, %eax
	jmp	.L1040
	.p2align 4,,10
	.p2align 3
.L1030:
	leaq	.LC75(%rip), %rdi
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	leaq	0(%r13,%rax), %rdx
	testb	%cl, %cl
	je	.L1033
	movl	(%rdx), %ecx
	cmpl	$6, %ecx
	jne	.L1068
	leal	1(%r12), %edx
	movl	%edx, tp(%rip)
	leaq	32(%r13,%rax), %rdx
	cmpl	$2, (%rdx)
	jne	.L1069
	movq	16(%rdx), %rdx
	leaq	64(%r13,%rax), %rax
	movb	$1, 136(%rsp)
	movl	(%rax), %ecx
	movq	%rdx, 128(%rsp)
	leal	2(%r12), %edx
	movl	%edx, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1058
	addl	$3, %r12d
	jmp	.L1029
.L1061:
	movl	24(%rdx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC53(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1063:
	movl	24(%rsi), %esi
	movl	$5, %edx
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1060:
	movl	24(%rsi), %esi
	movl	$4, %edx
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1065:
	call	__stack_chk_fail@PLT
.L1056:
	movl	24(%rax), %esi
	movl	$6, %edx
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1058:
	movl	24(%rax), %esi
	movl	$7, %edx
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1069:
	leaq	.LC76(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1068:
	movl	24(%rdx), %esi
	leaq	.LC53(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	call	die
.L1033:
	movl	24(%rdx), %esi
	leaq	.LC77(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE56:
	.size	parse_fn, .-parse_fn
	.section	.rodata.str1.1
.LC79:
	.string	""
.LC80:
	.string	"_"
.LC81:
	.string	"m"
.LC82:
	.string	"module"
.LC83:
	.string	"i"
.LC84:
	.string	"import"
.LC85:
	.string	"r"
.LC86:
	.string	"record"
.LC87:
	.string	"e"
.LC88:
	.string	"enum"
.LC89:
	.string	"f"
.LC90:
	.string	"pub"
.LC91:
	.string	"line %d: expected .f"
.LC92:
	.string	"fn"
	.section	.rodata.str1.8
	.align 8
.LC93:
	.string	"line %d: unexpected top-level '%s' tok=%d"
	.text
	.p2align 4
	.type	parse_file_buf.isra.0, @function
parse_file_buf.isra.0:
.LFB104:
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
	leaq	.LC80(%rip), %rax
	leaq	.LC81(%rip), %rdi
	movq	%rax, cur_mod(%rip)
	call	match_id
	movq	toks(%rip), %rbx
	testb	%al, %al
	jne	.L1071
	leaq	.LC82(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1072
.L1071:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1142
.L1073:
	cmpl	$1, %esi
	jne	.L1143
	movq	8(%rcx), %rdx
	addl	$1, %eax
	movl	%eax, tp(%rip)
	movq	%rdx, cur_mod(%rip)
.L1075:
	cltq
	salq	$5, %rax
	movl	(%rbx,%rax), %edx
	testl	%edx, %edx
	je	.L1070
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
	jmp	.L1122
	.p2align 4,,10
	.p2align 3
.L1077:
	leaq	.LC85(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1085
	leaq	.LC86(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1085
	leaq	.LC87(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1098
	leaq	.LC88(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1098
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$13, (%rbx,%rax)
	je	.L1144
	leaq	.LC90(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1145
	leaq	.LC89(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1118
	leaq	.LC92(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1119
.L1118:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1146
.L1120:
	xorl	%edi, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	.p2align 4
	.p2align 3
.L1081:
	movq	toks(%rip), %rbx
	movslq	%r15d, %rax
	salq	$5, %rax
	movl	(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L1147
.L1122:
	leaq	.LC83(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1076
	leaq	.LC84(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1077
.L1076:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1148
.L1078:
	cmpl	$1, %esi
	jne	.L1138
	leal	1(%rax), %esi
	movslq	%esi, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rbx,%rdx)
	je	.L1080
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
.L1084:
	call	import_module
	movl	tp(%rip), %r15d
	jmp	.L1081
	.p2align 4,,10
	.p2align 3
.L1085:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1149
.L1087:
	cmpl	$1, %esi
	jne	.L1138
	leal	1(%rax), %r8d
	movslq	%r8d, %rdx
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rdi
	movl	(%rdi), %esi
	cmpl	$6, %esi
	jne	.L1150
	leaq	32(%rbx,%rdx), %rdx
	movq	8(%rcx), %rdi
	addl	$2, %eax
	movl	(%rdx), %ecx
	movl	%eax, tp(%rip)
	movq	%rdi, 24(%rsp)
	cmpl	$7, %ecx
	je	.L1151
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	jmp	.L1090
	.p2align 4,,10
	.p2align 3
.L1154:
	addl	%r13d, %r13d
	movslq	%r13d, %rax
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, 8(%rsp)
.L1095:
	movq	%r12, %rdi
	movl	%edx, 16(%rsp)
	call	realloc@PLT
	movq	8(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rax, %r12
	call	realloc@PLT
	movl	16(%rsp), %edx
	movq	%rax, %rbp
.L1094:
	movl	%edx, 0(%rbp,%r15,4)
	movslq	tp(%rip), %rdx
	movq	%r14, (%r12,%r15,8)
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbx, %rdx
	movl	(%rdx), %ecx
	cmpl	$7, %ecx
	je	.L1152
	addq	$1, %r15
.L1090:
	testl	%ecx, %ecx
	je	.L1134
	cmpl	$1, %ecx
	jne	.L1140
	leal	1(%rax), %edi
	movslq	%edi, %rcx
	salq	$5, %rcx
	addq	%rbx, %rcx
	movl	(%rcx), %esi
	cmpl	$11, %esi
	jne	.L1153
	addl	$2, %eax
	movq	8(%rdx), %r14
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %edx
	cmpl	%r15d, %r13d
	jg	.L1094
	testl	%r13d, %r13d
	jne	.L1154
	movq	$16, 8(%rsp)
	movl	$32, %esi
	movl	$4, %r13d
	jmp	.L1095
	.p2align 4,,10
	.p2align 3
.L1152:
	leal	1(%r15), %ecx
	leaq	0(,%rcx,4), %rdi
	movq	%rcx, %rbx
	leaq	0(,%rcx,8), %rdx
	movq	%rdi, 8(%rsp)
.L1091:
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
	jmp	.L1081
	.p2align 4,,10
	.p2align 3
.L1098:
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$33, %esi
	je	.L1155
.L1100:
	cmpl	$1, %esi
	jne	.L1140
	leal	1(%rcx), %r8d
	movslq	%r8d, %rsi
	salq	$5, %rsi
	leaq	(%rbx,%rsi), %rdi
	movl	(%rdi), %eax
	cmpl	$6, %eax
	jne	.L1156
	movq	8(%rdx), %rax
	leaq	32(%rbx,%rsi), %rdx
	leal	2(%rcx), %ebp
	movl	%ebp, tp(%rip)
	movq	%rax, 24(%rsp)
	movl	(%rdx), %eax
	cmpl	$7, %eax
	je	.L1157
	leaq	64(%rbx,%rsi), %r13
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	leal	3(%rcx), %r12d
	jmp	.L1108
	.p2align 4,,10
	.p2align 3
.L1159:
	addl	%r15d, %r15d
	movslq	%r15d, %rsi
	salq	$3, %rsi
.L1107:
	movq	%r14, %rdi
	movl	%r8d, 16(%rsp)
	movq	%rdx, 8(%rsp)
	call	realloc@PLT
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdx
	movq	%rax, %r14
.L1106:
	movl	0(%r13), %eax
	movq	%rdx, (%r14,%rbx,8)
	movq	%r13, %rdx
	addq	$1, %rbx
	addq	$32, %r13
	cmpl	$7, %eax
	je	.L1158
.L1108:
	testl	%eax, %eax
	je	.L1134
	cmpl	$1, %eax
	jne	.L1140
	leal	(%r12,%rbx), %ebp
	movq	8(%rdx), %rdx
	movl	%ebx, %r8d
	movl	%ebp, tp(%rip)
	cmpl	%ebx, %r15d
	jg	.L1106
	testl	%r15d, %r15d
	jne	.L1159
	movl	$32, %esi
	movl	$4, %r15d
	jmp	.L1107
	.p2align 4,,10
	.p2align 3
.L1080:
	addl	$3, %eax
	leaq	32(%rbx,%rdx), %rdx
	cltq
.L1083:
	movq	%rdx, %rcx
	cmpl	$1, (%rdx)
	jne	.L1160
	addq	$64, %rdx
	cmpl	$13, 32(%rcx)
	je	.L1124
	movl	%eax, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1084
	.p2align 4,,10
	.p2align 3
.L1148:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1078
	.p2align 4,,10
	.p2align 3
.L1145:
	leaq	.LC92(%rip), %rdi
	call	match_id
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1141
.L1117:
	movl	$1, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	jmp	.L1081
	.p2align 4,,10
	.p2align 3
.L1144:
	addl	$1, %edx
	leaq	.LC89(%rip), %rdi
	movl	%edx, tp(%rip)
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbx, %rax
	testb	%cl, %cl
	je	.L1161
	cmpl	$33, (%rax)
	jne	.L1117
.L1141:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1117
	.p2align 4,,10
	.p2align 3
.L1158:
	leal	1(%r8), %ebx
	movq	%rbx, %r12
	salq	$3, %rbx
.L1104:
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
	jmp	.L1081
	.p2align 4,,10
	.p2align 3
.L1149:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1087
	.p2align 4,,10
	.p2align 3
.L1147:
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
.L1070:
	movq	40(%rsp), %rbx
	addq	$88, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1146:
	.cfi_def_cfa_offset 96
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1120
	.p2align 4,,10
	.p2align 3
.L1155:
	addl	$1, %ecx
	leaq	32(%rbx,%rax), %rdx
	movl	%ecx, tp(%rip)
	movl	(%rdx), %esi
	jmp	.L1100
.L1124:
	addq	$2, %rax
	jmp	.L1083
.L1072:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	tp(%rip), %eax
	jmp	.L1075
.L1151:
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
	jmp	.L1091
.L1157:
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	jmp	.L1104
.L1142:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1073
.L1140:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	24(%rdx), %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1153:
	movl	24(%rcx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC53(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1134:
	movl	24(%rdx), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC53(%rip), %rdi
	call	die
.L1138:
	movl	24(%rcx), %esi
	leaq	.LC46(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1150:
	movl	24(%rdi), %eax
	movl	%esi, %ecx
	movl	$6, %edx
	leaq	.LC53(%rip), %rdi
	movl	%r8d, tp(%rip)
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1160:
	subl	$1, %eax
	leaq	.LC46(%rip), %rdi
	movl	%eax, tp(%rip)
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	call	die
.L1156:
	movl	24(%rdi), %esi
	movl	%eax, %ecx
	xorl	%eax, %eax
	movl	$6, %edx
	leaq	.LC53(%rip), %rdi
	movl	%r8d, tp(%rip)
	call	die
.L1161:
	movl	24(%rax), %esi
	leaq	.LC91(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1143:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rcx), %esi
	leaq	.LC46(%rip), %rdi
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
.L1119:
	movslq	tp(%rip), %rax
	leaq	.LC79(%rip), %rsi
	leaq	.LC93(%rip), %rdi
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
.LFE104:
	.size	parse_file_buf.isra.0, .-parse_file_buf.isra.0
	.section	.rodata.str1.1
.LC94:
	.string	"main"
.LC95:
	.string	"check: missing main"
	.text
	.p2align 4
	.type	load_pipeline, @function
load_pipeline:
.LFB91:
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
	leaq	.LC80(%rip), %rax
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
	movq	$0, offers(%rip)
	movl	$0, noffers(%rip)
	call	read_file
	movq	loaded(%rip), %rdi
	movq	%rax, %r12
	movl	nloaded(%rip), %eax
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
	jle	.L1163
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1164:
	leaq	0(%rbp,%rbp,2), %r12
	salq	$5, %r12
	leaq	(%rbx,%r12), %rdx
	movl	88(%rdx), %esi
	movq	80(%rdx), %rdi
	call	check_stmts
	movq	fns(%rip), %rbx
	leaq	.LC94(%rip), %rsi
	movq	8(%rbx,%r12), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	sete	%al
	addq	$1, %rbp
	orl	%eax, %r13d
	cmpl	%ebp, nfns(%rip)
	jg	.L1164
	testb	%r13b, %r13b
	je	.L1163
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
.L1163:
	.cfi_restore_state
	leaq	.LC95(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE91:
	.size	load_pipeline, .-load_pipeline
	.section	.rodata.str1.1
.LC96:
	.string	"%s/src/lang/%s.lyn"
.LC97:
	.string	"%s/%s.lyn"
.LC98:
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
	leaq	.LC96(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	movq	%rbx, %r8
	call	snprintf@PLT
	leaq	.LC8(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L1179
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	.cfi_offset 6, -48
.L1169:
	movl	nloaded(%rip), %eax
	testl	%eax, %eax
	jle	.L1170
	movq	loaded(%rip), %rbx
	leaq	(%rbx,%rax,8), %rbp
	jmp	.L1172
	.p2align 4,,10
	.p2align 3
.L1180:
	addq	$8, %rbx
	cmpq	%rbp, %rbx
	je	.L1170
.L1172:
	movq	(%rbx), %rdi
	leaq	32(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1180
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L1168
	.p2align 4,,10
	.p2align 3
.L1170:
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
.L1168:
	movq	1064(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1181
	movq	1088(%rsp), %rbp
	.cfi_restore 6
	movq	1080(%rsp), %rbx
	movq	1096(%rsp), %r12
	addq	$1128, %rsp
	.cfi_def_cfa_offset 8
	ret
.L1179:
	.cfi_def_cfa_offset 1136
	call	lyn_root
	movq	%rbx, %r8
	movl	$1024, %esi
	leaq	.LC97(%rip), %rdx
	movq	%rax, %rcx
	leaq	32(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	.LC8(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	testq	%rax, %rax
	.cfi_offset 6, -48
	jne	.L1169
	movq	%rbx, %rsi
	leaq	.LC98(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1181:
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
.LC100:
	.string	"unbound %s"
.LC101:
	.string	", "
.LC102:
	.string	"%lld"
.LC103:
	.string	"%s"
.LC104:
	.string	"]"
.LC105:
	.string	"clamp"
.LC106:
	.string	"speak_k_sum"
.LC107:
	.string	"speak_k_r_sum"
.LC108:
	.string	"speak_k_ok"
.LC109:
	.string	"speak_k_ping"
.LC110:
	.string	"speak_k_pong"
.LC111:
	.string	"speak_k_goal"
.LC112:
	.string	"speak_k_step"
.LC113:
	.string	"speak_r_I"
.LC114:
	.string	"speak_r_S"
.LC115:
	.string	"speak_r_U"
.LC116:
	.string	"speak_b_none"
.LC117:
	.string	"join3"
.LC118:
	.string	"read_file path"
.LC119:
	.string	"E_FS: open %s"
.LC120:
	.string	"wb"
.LC121:
	.string	"E_FS: write %s"
	.section	.rodata.str1.8
	.align 8
.LC122:
	.string	"E_NET: http_get not linked in this build"
	.section	.rodata.str1.1
.LC123:
	.string	"h.offer"
.LC124:
	.string	"h.claim"
.LC125:
	.string	"eval: unknown %s"
	.text
	.p2align 4
	.type	eval_expr, @function
eval_expr:
.LFB74:
	.cfi_startproc
	subq	$664, %rsp
	.cfi_def_cfa_offset 672
	movq	%rbx, 616(%rsp)
	.cfi_offset 3, -56
	movq	%fs:40, %rbx
	movq	%rbx, 600(%rsp)
	movq	%rdi, %rbx
	cmpl	$8, (%rsi)
	ja	.L1183
	movl	(%rsi), %eax
	leaq	.L1185(%rip), %rdx
	movq	%rbp, 624(%rsp)
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1185:
	.long	.L1192-.L1185
	.long	.L1191-.L1185
	.long	.L1190-.L1185
	.long	.L1189-.L1185
	.long	.L1188-.L1185
	.long	.L1187-.L1185
	.long	.L1354-.L1185
	.long	.L1186-.L1185
	.long	.L1184-.L1185
	.text
	.p2align 4,,10
	.p2align 3
.L1354:
	movq	624(%rsp), %rbp
	.cfi_restore 6
.L1183:
	movl	$0, (%rbx)
	pxor	%xmm0, %xmm0
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L1182:
	movq	600(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1369
	movq	%rbx, %rax
	movq	616(%rsp), %rbx
	addq	$664, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1184:
	.cfi_def_cfa_offset 672
	.cfi_offset 6, -48
	movslq	8(%rsi), %rax
.L1360:
	movl	$3, (%rbx)
.L1358:
	pxor	%xmm0, %xmm0
	movq	%rax, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$0, 32(%rbx)
	jmp	.L1182
	.p2align 4,,10
	.p2align 3
.L1192:
	.cfi_restore_state
	movl	$1, (%rbx)
	movq	8(%rsi), %rax
	jmp	.L1358
	.p2align 4,,10
	.p2align 3
.L1191:
	movq	16(%rsi), %rax
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1182
	.p2align 4,,10
	.p2align 3
.L1190:
	.cfi_restore_state
	movl	env_n(%rip), %edx
	movq	%r15, 656(%rsp)
	.cfi_offset 15, -16
	movq	16(%rsi), %r15
	movq	%r14, 648(%rsp)
	testl	%edx, %edx
	.cfi_offset 14, -24
	jle	.L1194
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
	jmp	.L1196
	.p2align 4,,10
	.p2align 3
.L1195:
	subq	$48, %rbp
	cmpq	%r14, %rbp
	je	.L1194
.L1196:
	movq	0(%rbp), %rdi
	movq	%r15, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1195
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
	jmp	.L1182
	.p2align 4,,10
	.p2align 3
.L1189:
	.cfi_offset 6, -48
	movq	24(%rsi), %rax
	movq	%r12, 632(%rsp)
	.cfi_offset 12, -40
	movq	32(%rsi), %r12
	leaq	.LC15(%rip), %rsi
	movq	%r15, 656(%rsp)
	movq	%rax, %rdi
	.cfi_offset 15, -16
	movq	%rax, %r15
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1370
	leaq	.LC23(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1371
	leaq	.LC24(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1372
	leaq	.LC25(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1373
	leaq	.LC105(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1374
	leaq	.LC26(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1375
	leaq	.LC33(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1376
	leaq	.LC106(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1377
	leaq	.LC107(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1378
	leaq	.LC108(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1379
	leaq	.LC109(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1380
	leaq	.LC110(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1381
	leaq	.LC111(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1382
	leaq	.LC112(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1383
	leaq	.LC113(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1384
	leaq	.LC114(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1385
	leaq	.LC115(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1386
	leaq	.LC116(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1387
	leaq	.LC117(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1388
	leaq	.LC18(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1389
	leaq	.LC19(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1390
	leaq	.LC21(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1391
	leaq	.LC27(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1273
	leaq	.LC29(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1273
	leaq	.LC28(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1281
	leaq	.LC30(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1281
	leaq	.LC31(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1290
	leaq	.LC32(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1290
	leaq	.LC16(%rip), %rsi
	movq	%r15, %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1392
	movq	%r15, %rdi
	movl	40(%rbp), %r13d
	call	find_fn
	movq	%rax, 8(%rsp)
	testq	%rax, %rax
	je	.L1393
.L1297:
	movslq	%r13d, %rdi
	xorl	%ebp, %ebp
	imulq	$40, %rdi, %rdi
	call	aalloc
	leaq	48(%rsp), %rdx
	movq	%rax, %r8
	jmp	.L1304
.L1305:
	movq	(%r12,%rbp,8), %rsi
	movq	%rdx, %rdi
	movq	%r8, 24(%rsp)
	addq	$1, %rbp
	movq	%rax, 16(%rsp)
	call	eval_expr
	movq	16(%rsp), %rax
	leaq	48(%rsp), %rdx
	movl	$10, %ecx
	movq	%rdx, %rsi
	movq	24(%rsp), %r8
	movq	%rax, %rdi
	addq	$40, %rax
	rep movsl
.L1304:
	cmpl	%ebp, %r13d
	jg	.L1305
	movq	8(%rsp), %rsi
	movq	%r8, %rdx
	movq	%rbx, %rdi
	call	eval_fn
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	640(%rsp), %r13
	.cfi_restore 13
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1182
	.p2align 4,,10
	.p2align 3
.L1187:
	.cfi_offset 6, -48
	movzbl	64(%rsi), %eax
	movq	48(%rsi), %rsi
	cmpb	$38, %al
	je	.L1394
	cmpb	$124, %al
	je	.L1395
	leaq	240(%rsp), %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	eval_expr
	movq	56(%rbp), %rsi
	movl	240(%rsp), %r14d
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %eax
	movzbl	64(%rbp), %ebp
	cmpl	$2, %r14d
	je	.L1396
	movq	248(%rsp), %rcx
	xorl	%edx, %edx
	cmpl	$2, %eax
	je	.L1223
.L1221:
	movq	296(%rsp), %rdx
.L1223:
	leal	-33(%rbp), %eax
	movl	$3, (%rbx)
	cmpb	$43, %al
	ja	.L1225
	leaq	.L1227(%rip), %rsi
	movzbl	%al, %eax
	movslq	(%rsi,%rax,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1227:
	.long	.L1232-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1231-.L1227
	.long	.L1230-.L1227
	.long	.L1229-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1228-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1225-.L1227
	.long	.L1226-.L1227
	.text
	.p2align 4,,10
	.p2align 3
.L1186:
	.cfi_restore 14
	movslq	80(%rsi), %rax
	movq	%r15, 656(%rsp)
	leaq	(%rax,%rax,4), %rdi
	salq	$3, %rdi
	.cfi_offset 15, -16
	call	aalloc
	movl	80(%rbp), %ecx
	movq	%rax, %r15
	testl	%ecx, %ecx
	jle	.L1197
	xorl	%edx, %edx
.L1198:
	movq	72(%rbp), %rcx
	leaq	48(%rsp), %rdi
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
	jg	.L1198
.L1197:
	movq	%r15, 24(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movl	$4, (%rbx)
	movq	656(%rsp), %r15
	.cfi_restore 15
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%ecx, 32(%rbx)
	jmp	.L1182
	.p2align 4,,10
	.p2align 3
.L1188:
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
	movq	296(%rsp), %rcx
	cmpb	$43, %al
	je	.L1397
	cmpb	$45, %al
	je	.L1398
	cmpb	$42, %al
	je	.L1399
	testq	%rcx, %rcx
	je	.L1200
	movq	%r14, %rax
	cqto
	idivq	%rcx
	movq	%rax, %rcx
.L1200:
	movl	$1, (%rbx)
	movq	%rcx, 8(%rbx)
.L1359:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L1182
	.p2align 4,,10
	.p2align 3
.L1225:
	.cfi_restore_state
	movq	$0, 8(%rbx)
	jmp	.L1359
	.p2align 4,,10
	.p2align 3
.L1396:
	xorl	%ecx, %ecx
	cmpl	$2, %eax
	jne	.L1221
	movq	304(%rsp), %rsi
	movq	256(%rsp), %rdi
	movq	%rcx, 8(%rsp)
	call	strcmp@PLT
	cmpb	$61, %bpl
	movq	8(%rsp), %rcx
	je	.L1400
	xorl	%edx, %edx
	cmpb	$33, %bpl
	jne	.L1223
	movl	$3, (%rbx)
	testl	%eax, %eax
	setne	%al
	.p2align 4
	.p2align 3
.L1363:
	movzbl	%al, %eax
	movq	%rax, 8(%rbx)
	jmp	.L1359
	.p2align 4,,10
	.p2align 3
.L1399:
	imulq	%r14, %rcx
	jmp	.L1200
	.p2align 4,,10
	.p2align 3
.L1373:
	.cfi_offset 12, -40
	.cfi_restore 14
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movq	296(%rsp), %rdx
	movl	$1, (%rbx)
	movq	%rdx, %rax
	negq	%rax
	cmovs	%rdx, %rax
	movq	%rax, 8(%rbx)
	.p2align 4
	.p2align 3
.L1366:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1182
.L1226:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	cmpq	%rdx, %rcx
	setle	%al
	jmp	.L1363
.L1228:
	cmpq	%rdx, %rcx
	setge	%al
	jmp	.L1363
.L1229:
	cmpq	%rdx, %rcx
	setg	%al
	jmp	.L1363
.L1230:
	cmpq	%rdx, %rcx
.L1365:
	sete	%al
	jmp	.L1363
.L1231:
	cmpq	%rdx, %rcx
	setl	%al
	jmp	.L1363
.L1232:
	cmpq	%rdx, %rcx
	setne	%al
	jmp	.L1363
	.p2align 4,,10
	.p2align 3
.L1395:
	.cfi_restore 14
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1401
	movq	256(%rsp), %rdx
	cmpl	$2, 240(%rsp)
	jne	.L1215
	testq	%rdx, %rdx
	jne	.L1402
.L1215:
	movq	56(%rbp), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1403
	cmpl	$2, 288(%rsp)
	je	.L1404
.L1218:
	xorl	%eax, %eax
	jmp	.L1360
.L1404:
	movq	304(%rsp), %rax
	testq	%rax, %rax
	je	.L1218
.L1219:
	cmpb	$0, (%rax)
	setne	%al
	movzbl	%al, %eax
	jmp	.L1360
	.p2align 4,,10
	.p2align 3
.L1397:
	.cfi_offset 14, -24
	addq	%r14, %rcx
	jmp	.L1200
	.p2align 4,,10
	.p2align 3
.L1394:
	.cfi_restore 14
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1405
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1218
	testq	%rdx, %rdx
	je	.L1218
	cmpb	$0, (%rdx)
	je	.L1218
.L1206:
	movq	56(%rbp), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1406
	cmpl	$2, 240(%rsp)
	jne	.L1218
	movq	256(%rsp), %rax
	testq	%rax, %rax
	jne	.L1219
	xorl	%eax, %eax
	jmp	.L1360
	.p2align 4,,10
	.p2align 3
.L1370:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movl	%eax, 8(%rsp)
	call	eval_expr
	movl	288(%rsp), %eax
	movl	8(%rsp), %edx
	cmpl	$2, %eax
	je	.L1407
	movq	296(%rsp), %rsi
	cmpl	$1, %eax
	je	.L1408
	cmpl	$3, %eax
	je	.L1409
	cmpl	$4, %eax
	je	.L1410
	leaq	.LC79(%rip), %rdi
	call	puts@PLT
.L1367:
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	jmp	.L1366
	.p2align 4,,10
	.p2align 3
.L1398:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movq	%r14, %rax
	subq	%rcx, %rax
	movq	%rax, %rcx
	jmp	.L1200
	.p2align 4,,10
	.p2align 3
.L1371:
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
	movq	$0, 24(%rbx)
.L1362:
	movl	$0, 32(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1182
	.p2align 4,,10
	.p2align 3
.L1372:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movq	304(%rsp), %rdi
	call	strlen@PLT
	movl	$1, (%rbx)
	movq	%rax, 8(%rbx)
	jmp	.L1366
.L1401:
	.cfi_restore 12
	.cfi_restore 15
	cmpq	$0, 248(%rsp)
	je	.L1215
.L1214:
	movl	$1, %eax
	jmp	.L1360
.L1374:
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
	movq	200(%rsp), %rax
	movl	$1, (%rbx)
	cmpq	%rax, %rbp
	cmovl	%rax, %rbp
	movq	296(%rsp), %rax
	cmpq	%rax, %rbp
	cmovg	%rax, %rbp
	movq	%rbp, 8(%rbx)
	jmp	.L1366
.L1405:
	.cfi_restore 12
	.cfi_restore 15
	movq	296(%rsp), %rax
	testq	%rax, %rax
	jne	.L1206
	jmp	.L1360
.L1375:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	320(%rsp), %edx
	testl	%edx, %edx
	jle	.L1311
	movq	312(%rsp), %rax
	leaq	(%rdx,%rdx,4), %rdx
	addq	$8, %rax
	leaq	(%rax,%rdx,8), %rcx
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L1251:
	addq	(%rax), %rdx
	addq	$40, %rax
	cmpq	%rax, %rcx
	jne	.L1251
.L1250:
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.L1366
.L1376:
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
	jle	.L1253
	movq	312(%rsp), %rax
	movq	%rdi, %rdx
	leaq	-40(%rax), %rsi
	leaq	(%rsi,%rbp), %rax
	.p2align 6
	.p2align 4
	.p2align 3
.L1254:
	movdqu	(%rax), %xmm0
	subq	$40, %rax
	addq	$40, %rdx
	movups	%xmm0, -40(%rdx)
	movdqu	56(%rax), %xmm0
	movups	%xmm0, -24(%rdx)
	movq	72(%rax), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rsi, %rax
	jne	.L1254
.L1253:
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
	jmp	.L1182
.L1409:
	.cfi_restore_state
	testq	%rsi, %rsi
	leaq	.LC58(%rip), %rdi
	leaq	.LC56(%rip), %rax
	cmovne	%rax, %rdi
	call	puts@PLT
	jmp	.L1367
.L1377:
	movl	$6, %edi
	call	aalloc
	movl	$109, %ecx
	movl	$1970482804, (%rax)
	movw	%cx, 4(%rax)
.L1364:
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
	jmp	.L1182
.L1407:
	.cfi_restore_state
	movq	304(%rsp), %rdi
	call	puts@PLT
	jmp	.L1367
.L1408:
	leaq	.LC12(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1367
.L1378:
	movl	$6, %edi
	call	aalloc
	movl	$109, %edx
	movl	$1970482802, (%rax)
	movw	%dx, 4(%rax)
	jmp	.L1364
.L1403:
	.cfi_restore 12
	.cfi_restore 15
	xorl	%eax, %eax
	cmpq	$0, 296(%rsp)
	setne	%al
	jmp	.L1360
.L1410:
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
	jle	.L1240
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	je	.L1411
.L1242:
	cmpl	$2, %eax
	je	.L1412
.L1243:
	addl	$1, %edx
	cmpl	%r15d, %edx
	je	.L1240
	addq	$40, %rbp
	leaq	.LC101(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	jne	.L1242
.L1411:
	movq	8(%rbp), %rsi
	leaq	.LC102(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L1243
.L1412:
	movq	16(%rbp), %rsi
	leaq	.LC103(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L1243
.L1240:
	leaq	.LC104(%rip), %rdi
	call	puts@PLT
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L1367
.L1379:
	movl	$5, %edi
	call	aalloc
	movl	$1802448481, (%rax)
	movb	$0, 4(%rax)
	jmp	.L1364
.L1402:
	.cfi_restore 12
	.cfi_restore 15
	cmpb	$0, (%rdx)
	je	.L1215
	jmp	.L1214
.L1406:
	xorl	%eax, %eax
	cmpq	$0, 248(%rsp)
	setne	%al
	jmp	.L1360
.L1380:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1768959607, (%rax)
	movl	$6778473, 3(%rax)
	jmp	.L1364
.L1381:
	movl	$7, %edi
	call	aalloc
	movl	$1869622903, (%rax)
	movl	$6778479, 3(%rax)
	jmp	.L1364
.L1400:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movl	$3, (%rbx)
	testl	%eax, %eax
	jmp	.L1365
.L1382:
	.cfi_offset 12, -40
	.cfi_restore 14
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1869033072, (%rax)
	movl	$7102831, 3(%rax)
	jmp	.L1364
.L1383:
	movl	$7, %edi
	call	aalloc
	movl	$1953705584, (%rax)
	movl	$7366004, 3(%rax)
	jmp	.L1364
.L1384:
	movl	$2, %edi
	call	aalloc
	movw	$73, (%rax)
	jmp	.L1364
.L1311:
	xorl	%edx, %edx
	jmp	.L1250
.L1385:
	movl	$2, %edi
	call	aalloc
	movw	$83, (%rax)
	jmp	.L1364
.L1386:
	movl	$2, %edi
	call	aalloc
	movw	$85, (%rax)
	jmp	.L1364
.L1387:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L1364
.L1369:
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
.L1389:
	.cfi_restore 13
	.cfi_restore 14
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 288(%rsp)
	jne	.L1413
	movq	304(%rsp), %rdx
	leaq	.LC8(%rip), %rsi
	movq	%rdx, %rdi
	movq	%rdx, 8(%rsp)
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1414
	movl	$2, %edx
	xorl	%esi, %esi
	movq	%rax, %rdi
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	fseek@PLT
	movq	%rbp, %rdi
	call	ftell@PLT
	xorl	%edx, %edx
	xorl	%esi, %esi
	movq	%rbp, %rdi
	movq	%rax, %r14
	call	fseek@PLT
	leaq	1(%r14), %rdi
	call	aalloc
	movq	%rbp, %rcx
	movq	%r14, %rdx
	movl	$1, %esi
	movq	%rax, %r15
	movq	%rax, %rdi
	call	fread@PLT
	movb	$0, (%r15,%r14)
	movq	%rbp, %rdi
	call	fclose@PLT
	xorl	%eax, %eax
	movl	$2, (%rbx)
	movq	%rax, 8(%rbx)
	xorl	%eax, %eax
	movq	%r15, 16(%rbx)
	movq	%rax, 24(%rbx)
	jmp	.L1362
.L1388:
	.cfi_restore_state
	movq	(%r12), %rsi
	leaq	192(%rsp), %rdi
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movq	208(%rsp), %rsi
	movq	256(%rsp), %r14
	movq	304(%rsp), %r15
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
	call	stpcpy@PLT
	movq	%r15, %rdi
	movq	%rax, %r14
	call	strlen@PLT
	movq	%rax, %rdx
	movq	%r14, %rax
	subq	%rbp, %rax
	leaq	1(%rax,%rdx), %rdi
	call	aalloc
	movq	%rbp, %rsi
	movq	%rax, %rdi
	movq	%rax, 8(%rsp)
	call	stpcpy@PLT
	movq	%r15, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	xorl	%eax, %eax
	movq	8(%rsp), %rdx
	movl	$2, (%rbx)
	movq	%rax, 8(%rbx)
	xorl	%eax, %eax
	movq	%rdx, 16(%rbx)
	movq	%rax, 24(%rbx)
	jmp	.L1362
.L1273:
	.cfi_restore_state
	movq	(%r12), %rsi
	leaq	192(%rsp), %rdi
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 192(%rsp)
	jne	.L1275
	movq	208(%rsp), %rbp
.L1276:
	cmpl	$2, 240(%rsp)
	jne	.L1277
	movq	256(%rsp), %r15
.L1278:
	cmpl	$2, 288(%rsp)
	jne	.L1279
	movq	304(%rsp), %r13
.L1280:
	movl	noffers(%rip), %eax
	movq	offers(%rip), %rdi
	xorl	%r12d, %r12d
	leal	1(%rax), %ecx
	movslq	%ecx, %rdx
	movl	%ecx, 16(%rsp)
	imulq	$24, %rdx, %rdx
	movq	%rdx, %rsi
	movq	%rdx, 8(%rsp)
	call	realloc@PLT
	movq	8(%rsp), %rdx
	movl	16(%rsp), %ecx
	movq	%rbp, %rdi
	movq	%rax, offers(%rip)
	movl	%ecx, noffers(%rip)
	leaq	-24(%rax,%rdx), %rcx
	movq	%rcx, 32(%rsp)
	call	strlen@PLT
	leaq	1(%rax), %rdx
	movq	%rdx, %rdi
	movq	%rdx, 8(%rsp)
	call	aalloc
	movq	8(%rsp), %rdx
	movq	%rbp, %rsi
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call	memcpy@PLT
	movq	%r15, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdx
	movq	%rdx, %rdi
	movq	%rdx, 8(%rsp)
	call	aalloc
	movq	8(%rsp), %rdx
	movq	%r15, %rsi
	movq	%rax, %rdi
	movq	%rax, 16(%rsp)
	call	memcpy@PLT
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdx
	movq	%rdx, %rdi
	movq	%rdx, 8(%rsp)
	call	aalloc
	movq	8(%rsp), %rdx
	movq	%r13, %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	movq	32(%rsp), %rcx
	movq	%rbp, %rdx
	movq	%r15, %rsi
	movq	24(%rsp), %r8
	movq	16(%rsp), %r9
	leaq	.LC123(%rip), %rdi
	xorl	%ebp, %ebp
	movq	%rax, 16(%rcx)
	movq	%r8, (%rcx)
	movq	%r9, 8(%rcx)
	movq	%r13, %rcx
	xorl	%r13d, %r13d
	call	mk_wire.constprop.0
	movl	$2, (%rbx)
	movq	%rbp, 8(%rbx)
	movq	%rax, 16(%rbx)
	movq	%r12, 24(%rbx)
	movl	%r13d, 32(%rbx)
.L1361:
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
	jmp	.L1182
.L1390:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	240(%rsp), %rdi
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	eval_expr
	movq	256(%rsp), %r14
	movq	8(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	leaq	.LC120(%rip), %rsi
	movq	%r14, %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1415
	movq	304(%rsp), %rdi
	movq	%rax, %rsi
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
	call	fputs@PLT
	movq	%rbp, %rdi
	call	fclose@PLT
	pxor	%xmm0, %xmm0
	movl	%r14d, (%rbx)
	movq	%r15, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1362
.L1281:
	.cfi_restore_state
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	eval_expr
	cmpl	$2, 288(%rsp)
	jne	.L1283
	movq	304(%rsp), %r15
.L1284:
	movl	noffers(%rip), %eax
	movl	%eax, %r13d
	testl	%eax, %eax
	jle	.L1285
	movq	offers(%rip), %rax
	movsd	.LC99(%rip), %xmm2
	movl	$-1, %ebp
	xorl	%edx, %edx
	movq	%r14, 648(%rsp)
	movq	%rax, %rcx
	.cfi_offset 14, -24
	movq	%rax, %r14
	movsd	%xmm2, 8(%rsp)
.L1287:
	movq	(%rcx), %rdi
	movq	%r15, %rsi
	movl	%edx, 24(%rsp)
	movq	%rcx, 16(%rsp)
	call	strcmp@PLT
	movq	16(%rsp), %rcx
	movl	24(%rsp), %edx
	testl	%eax, %eax
	jne	.L1286
	movq	8(%rcx), %rdi
	xorl	%esi, %esi
	call	strtod@PLT
	movsd	8(%rsp), %xmm1
	movl	24(%rsp), %edx
	movq	16(%rsp), %rcx
	comisd	%xmm1, %xmm0
	maxsd	%xmm1, %xmm0
	cmova	%edx, %ebp
	movsd	%xmm0, 8(%rsp)
.L1286:
	addl	$1, %edx
	addq	$24, %rcx
	cmpl	%r13d, %edx
	jne	.L1287
	cmpl	$-1, %ebp
	je	.L1416
	movl	%ebp, %eax
	leaq	.LC124(%rip), %rdi
	imulq	$24, %rax, %rax
	addq	%r14, %rax
	movq	16(%rax), %rcx
	movq	8(%rax), %rsi
	movq	(%rax), %rdx
	call	mk_wire.constprop.0
	movq	648(%rsp), %r14
	.cfi_restore 14
.L1289:
	xorl	%r9d, %r9d
	xorl	%r10d, %r10d
	xorl	%r11d, %r11d
	movl	$2, (%rbx)
	movq	%r9, 8(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 16(%rbx)
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	%r10, 24(%rbx)
	movq	640(%rsp), %r13
	.cfi_restore 13
	movl	%r11d, 32(%rbx)
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1182
.L1416:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	648(%rsp), %r14
	.cfi_restore 14
.L1285:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L1289
.L1283:
	movl	$2, %edi
	call	aalloc
	movw	$63, (%rax)
	movq	%rax, %r15
	jmp	.L1284
.L1290:
	.cfi_restore 13
	xorl	%r8d, %r8d
	movl	%r8d, noffers(%rip)
	jmp	.L1367
.L1279:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC102(%rip), %rdx
	leaq	464(%rsp), %rdi
	leaq	464(%rsp), %r13
	call	snprintf@PLT
	jmp	.L1280
.L1277:
	movq	248(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC102(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L1278
.L1275:
	movl	$2, %edi
	call	aalloc
	movw	$63, (%rax)
	movq	%rax, %rbp
	jmp	.L1276
.L1391:
	.cfi_restore 13
	.cfi_restore 14
	leaq	.LC122(%rip), %rdi
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1414:
	.cfi_restore_state
	movq	8(%rsp), %rsi
	leaq	.LC119(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1413:
	.cfi_restore_state
	leaq	.LC118(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1194:
	.cfi_restore 12
	.cfi_restore 13
	movq	%r15, %rsi
	leaq	.LC100(%rip), %rdi
	xorl	%eax, %eax
	movq	%r12, 632(%rsp)
	movq	%r13, 640(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	call	die
.L1415:
	.cfi_restore 13
	movq	%r14, %rsi
	leaq	.LC121(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	die
.L1392:
	.cfi_restore 14
	movq	(%r12), %rsi
	leaq	96(%rsp), %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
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
	jne	.L1293
	movq	160(%rsp), %r15
.L1294:
	cmpl	$2, 288(%rsp)
	jne	.L1295
	movq	304(%rsp), %rax
	movq	%rax, 16(%rsp)
.L1296:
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
	leaq	.LC35(%rip), %rdx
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
	jmp	.L1361
.L1393:
	.cfi_restore 14
	movl	$46, %esi
	movq	%r15, %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	strrchr@PLT
	testq	%rax, %rax
	je	.L1298
	movq	%rax, %rdx
	movl	$127, %ecx
	movq	%r15, %rsi
	subq	%r15, %rdx
	leaq	336(%rsp), %rdi
	cmpq	%rcx, %rdx
	cmova	%rcx, %rdx
	xorl	%r14d, %r14d
	movl	%edx, %ecx
	rep movsb
	movb	$0, 336(%rsp,%rdx)
	leaq	1(%rax), %rcx
	leaq	.LC103(%rip), %rdx
	movl	$128, %esi
	leaq	464(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	nfns(%rip), %eax
	movq	fns(%rip), %rbp
	movl	%eax, 16(%rsp)
	jmp	.L1299
.L1302:
	movq	0(%rbp), %rdi
	leaq	336(%rsp), %rsi
	movq	%rbp, 8(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1300
	movq	8(%rbp), %rdi
	leaq	464(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1356
.L1300:
	addl	$1, %r14d
	addq	$96, %rbp
.L1299:
	cmpl	16(%rsp), %r14d
	jl	.L1302
.L1298:
	movq	%r15, %rsi
	leaq	.LC125(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1356:
	movq	648(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L1297
.L1295:
	.cfi_restore_state
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC102(%rip), %rdx
	leaq	464(%rsp), %rdi
	call	snprintf@PLT
	leaq	464(%rsp), %rax
	movq	%rax, 16(%rsp)
	jmp	.L1296
.L1293:
	movq	152(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC102(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L1294
	.cfi_endproc
.LFE74:
	.size	eval_expr, .-eval_expr
	.section	.rodata.str1.1
.LC127:
	.string	"assign %s"
.LC128:
	.string	"for needs list"
	.text
	.p2align 4
	.type	eval_stmts, @function
eval_stmts:
.LFB75:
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
	jle	.L1458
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
	leaq	.L1421(%rip), %r12
	movq	%r13, 416(%rsp)
	.cfi_offset 13, -32
	movq	%rsi, %r13
	movaps	%xmm0, (%rsp)
.L1454:
	cmpl	$7, 0(%r13)
	ja	.L1419
	movl	0(%r13), %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1421:
	.long	.L1419-.L1421
	.long	.L1427-.L1421
	.long	.L1426-.L1421
	.long	.L1425-.L1421
	.long	.L1424-.L1421
	.long	.L1423-.L1421
	.long	.L1422-.L1421
	.long	.L1420-.L1421
	.text
	.p2align 4,,10
	.p2align 3
.L1505:
	cmpq	$0, 344(%rsp)
	je	.L1431
.L1439:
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
	jne	.L1501
.L1423:
	movq	24(%r13), %rsi
	leaq	336(%rsp), %rdi
	call	eval_expr
	movl	336(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1505
	cmpl	$2, 336(%rsp)
	je	.L1506
.L1431:
	subq	$-128, %r13
	cmpq	24(%rsp), %r13
	jne	.L1454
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
.L1418:
	movl	%r9d, 144(%rsp)
	movq	%r8, 152(%rsp)
	movdqa	144(%rsp), %xmm1
	movl	%ecx, 176(%rsp)
	movq	176(%rsp), %rax
	movups	%xmm1, (%r15)
	movq	%rax, 32(%r15)
	movups	%xmm0, 16(%r15)
	jmp	.L1417
	.p2align 4,,10
	.p2align 3
.L1420:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	120(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	cmpl	$4, 192(%rsp)
	jne	.L1441
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jle	.L1431
	movq	216(%rsp), %rbx
	leaq	(%rax,%rax,4), %rax
	movq	32(%rsp), %r15
	leaq	144(%rsp), %rbp
	leaq	(%rbx,%rax,8), %r14
.L1445:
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
	jne	.L1501
	addq	$40, %rbx
	cmpq	%rbx, %r14
	jne	.L1445
	movq	%rax, 48(%rsp)
	movl	%edx, 56(%rsp)
	movl	%ecx, 60(%rsp)
	jmp	.L1431
	.p2align 4,,10
	.p2align 3
.L1422:
	movq	24(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movl	104(%r13), %r9d
	testl	%r9d, %r9d
	jle	.L1431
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
	jmp	.L1452
	.p2align 4,,10
	.p2align 3
.L1447:
	testl	%eax, %eax
	jne	.L1451
	testb	%bpl, %bpl
	jne	.L1507
.L1451:
	addq	$1, %r13
	cmpq	%r14, %r13
	je	.L1508
.L1452:
	movq	(%r15,%r13,8), %rcx
	movl	(%rcx), %eax
	cmpl	$2, %eax
	jne	.L1447
	movq	16(%rcx), %rbx
	cmpb	$95, (%rbx)
	jne	.L1459
	cmpb	$0, 1(%rbx)
	je	.L1499
.L1459:
	leaq	.LC65(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1499
	cmpl	$2, 44(%rsp)
	jne	.L1451
	movq	80(%rsp), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1451
	.p2align 4
	.p2align 3
.L1499:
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
	jne	.L1501
	movdqa	160(%rsp), %xmm5
	movl	144(%rsp), %eax
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm5, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	jmp	.L1431
	.p2align 4,,10
	.p2align 3
.L1424:
	movq	24(%r13), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1509
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1436
	testq	%rdx, %rdx
	jne	.L1510
.L1436:
	movq	48(%r13), %rsi
	testq	%rsi, %rsi
	je	.L1437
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
.L1437:
	movq	32(%rsp), %rax
	cmpb	$0, (%rax)
	je	.L1431
.L1512:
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
	jmp	.L1503
	.p2align 4,,10
	.p2align 3
.L1425:
	movq	32(%rsp), %r14
	movq	72(%rsp), %r15
	movq	16(%r13), %rsi
	movb	$1, (%r14)
	movq	%r15, %rdi
	call	eval_expr
.L1502:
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
.L1417:
	movq	376(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1511
	movq	%r15, %rax
	movq	432(%rsp), %r15
	addq	$440, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1427:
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
	jmp	.L1431
	.p2align 4,,10
	.p2align 3
.L1426:
	movl	env_n(%rip), %esi
	movq	8(%r13), %rbp
	testl	%esi, %esi
	jle	.L1495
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
	jmp	.L1432
	.p2align 4,,10
	.p2align 3
.L1430:
	subq	$48, %r14
	cmpq	%rbx, %r14
	je	.L1495
.L1432:
	movq	(%r14), %rdi
	movq	%rbp, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1430
	movq	16(%r13), %rsi
	leaq	96(%rsp), %rdi
	call	eval_expr
	movdqu	96(%rsp), %xmm1
	movups	%xmm1, 8(%r14)
	movdqu	112(%rsp), %xmm1
	movups	%xmm1, 24(%r14)
	movq	128(%rsp), %rax
	movq	%rax, 40(%r14)
	jmp	.L1431
	.p2align 4,,10
	.p2align 3
.L1501:
	movdqa	144(%rsp), %xmm0
	movq	72(%rsp), %r15
	movups	%xmm0, (%r15)
	movdqa	160(%rsp), %xmm0
.L1503:
	movq	176(%rsp), %rax
	movups	%xmm0, 16(%r15)
	movq	%rax, 32(%r15)
	jmp	.L1502
	.p2align 4,,10
	.p2align 3
.L1507:
	movq	64(%rsp), %rax
	cmpq	%rax, 8(%rcx)
	je	.L1499
	addq	$1, %r13
	cmpq	%r14, %r13
	jne	.L1452
	.p2align 4
	.p2align 3
.L1508:
	movq	88(%rsp), %r13
	jmp	.L1431
.L1419:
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
	jmp	.L1431
	.p2align 4,,10
	.p2align 3
.L1506:
	movq	352(%rsp), %rax
	testq	%rax, %rax
	je	.L1431
	cmpb	$0, (%rax)
	jne	.L1439
	jmp	.L1431
	.p2align 4,,10
	.p2align 3
.L1495:
	movq	%rbp, %rsi
	leaq	.LC127(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1509:
	cmpq	$0, 296(%rsp)
	je	.L1436
.L1435:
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
	je	.L1431
	jmp	.L1512
	.p2align 4,,10
	.p2align 3
.L1510:
	cmpb	$0, (%rdx)
	je	.L1436
	jmp	.L1435
.L1458:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	.L1418
.L1441:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC128(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1511:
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
.LFE75:
	.size	eval_stmts, .-eval_stmts
	.section	.rodata.str1.8
	.align 8
.LC129:
	.string	"E_PRE: precondition failed in %s"
	.section	.rodata.str1.1
.LC130:
	.string	"E_FUEL: %s"
.LC131:
	.string	"E_POST: %s"
	.text
	.p2align 4
	.type	eval_fn, @function
eval_fn:
.LFB76:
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
	jle	.L1514
	movq	%rbx, 168(%rsp)
	.cfi_offset 3, -56
	movq	%rdx, %rbx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	xorl	%ebp, %ebp
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rdx, %r12
	jmp	.L1517
	.p2align 4,,10
	.p2align 3
.L1546:
	movdqu	(%rbx), %xmm0
	movq	32(%rbx), %rax
	movaps	%xmm0, 112(%rsp)
	movdqu	16(%rbx), %xmm0
	movq	%rax, 144(%rsp)
	movaps	%xmm0, 128(%rsp)
.L1516:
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
	jle	.L1545
.L1517:
	testq	%r12, %r12
	jne	.L1546
	pxor	%xmm1, %xmm1
	movl	$0, 112(%rsp)
	movq	$0, 120(%rsp)
	movl	$0, 144(%rsp)
	movaps	%xmm1, 128(%rsp)
	jmp	.L1516
	.p2align 4,,10
	.p2align 3
.L1545:
	movq	168(%rsp), %rbx
	.cfi_restore 3
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r12
	.cfi_restore 12
.L1514:
	movq	48(%r15), %rsi
	testq	%rsi, %rsi
	je	.L1518
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1547
	movq	80(%rsp), %rdx
	cmpl	$2, 64(%rsp)
	jne	.L1520
	testq	%rdx, %rdx
	jne	.L1548
.L1520:
	movq	8(%r15), %rsi
	leaq	.LC129(%rip), %rdi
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
.L1547:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1520
.L1518:
	cmpb	$0, 72(%r15)
	je	.L1522
	cmpq	$0, 64(%r15)
	jle	.L1549
.L1522:
	movl	88(%r15), %edx
	movq	80(%r15), %rsi
	leaq	16(%rsp), %rdi
	leaq	15(%rsp), %rcx
	movb	$0, 15(%rsp)
	call	eval_stmts
	cmpq	$0, 56(%r15)
	je	.L1523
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
	je	.L1550
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L1525
	cmpl	$2, 64(%rsp)
	je	.L1551
.L1525:
	movq	8(%r15), %rsi
	leaq	.LC131(%rip), %rdi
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
.L1550:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1525
.L1523:
	movdqa	16(%rsp), %xmm0
	movq	48(%rsp), %rax
	movl	%r14d, env_n(%rip)
	movups	%xmm0, 0(%r13)
	movdqa	32(%rsp), %xmm0
	movq	%rax, 32(%r13)
	movups	%xmm0, 16(%r13)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1552
	movq	%r13, %rax
	movq	200(%rsp), %r14
	movq	192(%rsp), %r13
	movq	208(%rsp), %r15
	addq	$216, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L1551:
	.cfi_restore_state
	cmpb	$0, (%rdx)
	jne	.L1523
	jmp	.L1525
.L1548:
	cmpb	$0, (%rdx)
	jne	.L1518
	jmp	.L1520
.L1549:
	movq	8(%r15), %rsi
	leaq	.LC130(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
.L1552:
	.cfi_restore_state
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE76:
	.size	eval_fn, .-eval_fn
	.section	.rodata.str1.1
.LC132:
	.string	"--version"
.LC133:
	.string	"lyn 1.6.0-wave3"
.LC134:
	.string	"--fmt"
.LC135:
	.string	"m %s\n\n"
.LC136:
	.string	"r %s {\n"
.LC137:
	.string	"  %s: I\n"
.LC138:
	.string	"}\n"
.LC139:
	.string	"e %s {\n"
.LC140:
	.string	"  %s\n"
.LC141:
	.string	".f "
.LC142:
	.string	"f "
.LC143:
	.string	"%s("
.LC144:
	.string	"%s: I"
.LC145:
	.string	") > U / io {\n  /* body */\n}\n"
.LC146:
	.string	"harness"
.LC147:
	.string	"li "
.LC148:
	.string	"\n#"
	.section	.rodata.str1.8
	.align 8
.LC149:
	.string	"E540: prose/markdown is not wire\n"
	.section	.rodata.str1.1
.LC150:
	.string	"E542:need-kind\n"
.LC151:
	.string	"\"li\""
.LC152:
	.string	"lyn_intent"
	.section	.rodata.str1.8
	.align 8
.LC153:
	.string	"E540: not a lyn_intent envelope\n"
	.section	.rodata.str1.1
.LC154:
	.string	"\"k\""
.LC155:
	.string	"\"c\""
.LC156:
	.string	"\"r\""
.LC157:
	.string	"\"b\""
.LC158:
	.string	"\"f\""
.LC159:
	.string	"E542:need-kind-or-fields\n"
.LC160:
	.string	"b "
	.section	.rodata.str1.8
	.align 8
.LC161:
	.base64	"eyJsaSI6MSwiayI6IiVzIiwiYyI6JXMsInIiOiIlcyIsImIiOiIlcyIsImYiOiVzfQoA"
	.section	.rodata.str1.1
.LC162:
	.string	"--vm"
.LC163:
	.string	"--compile"
.LC164:
	.string	"-o"
.LC165:
	.string	"compile: no main"
.LC166:
	.string	"write"
.LC167:
	.string	"LYNBC001"
.LC168:
	.base64	"Y29tcGlsZWQgJXMg4oaSICVzCgA="
.LC169:
	.string	"--check"
.LC170:
	.string	"--safe-check"
.LC171:
	.string	"check ok"
.LC172:
	.string	"no main"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB96:
	.cfi_startproc
	subq	$216, %rsp
	.cfi_def_cfa_offset 224
	movq	%fs:40, %rax
	movq	%rax, 152(%rsp)
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	cmpl	$1, %edi
	.cfi_offset 3, -56
	jle	.L1709
	movq	8(%rsi), %rbx
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rsi, %r12
	leaq	.LC132(%rip), %rsi
	movq	%r13, 192(%rsp)
	.cfi_offset 13, -32
	movl	%edi, %r13d
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1710
	leaq	.LC134(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	call	strcmp@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L1557
	cmpl	$2, %r13d
	je	.L1706
	movq	16(%r12), %rdi
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	load_pipeline
	movq	cur_mod(%rip), %rsi
	xorl	%eax, %eax
	leaq	.LC135(%rip), %rdi
	call	printf@PLT
	cmpl	$0, nrecs(%rip)
	jle	.L1559
	xorl	%r14d, %r14d
	leaq	.LC138(%rip), %r12
	.p2align 4
	.p2align 3
.L1562:
	movq	recs(%rip), %rax
	movq	%r14, %r13
	leaq	.LC136(%rip), %rdi
	salq	$5, %r13
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	movl	24(%rax), %esi
	testl	%esi, %esi
	jle	.L1560
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1561:
	movq	8(%rax), %rax
	leaq	.LC137(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 24(%rax)
	jg	.L1561
.L1560:
	movq	%r12, %rdi
	addq	$1, %r14
	call	puts@PLT
	cmpl	%r14d, nrecs(%rip)
	jg	.L1562
.L1559:
	cmpl	$0, nenums(%rip)
	jle	.L1563
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	leaq	.LC138(%rip), %r12
	.p2align 4
	.p2align 3
.L1566:
	movq	enums(%rip), %rax
	leaq	.LC139(%rip), %rdi
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	movl	16(%rax), %ecx
	testl	%ecx, %ecx
	jle	.L1564
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1565:
	movq	8(%rax), %rax
	leaq	.LC140(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 16(%rax)
	jg	.L1565
.L1564:
	movq	%r12, %rdi
	addl	$1, %r14d
	addq	$24, %r13
	call	puts@PLT
	cmpl	nenums(%rip), %r14d
	jl	.L1566
.L1563:
	cmpl	$0, nfns(%rip)
	jle	.L1699
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1572:
	movq	fns(%rip), %r12
	addq	%r13, %r12
	cmpb	$0, 16(%r12)
	je	.L1567
	leaq	.LC141(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L1568:
	movq	8(%r12), %rsi
	leaq	.LC143(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	32(%r12), %edx
	testl	%edx, %edx
	jle	.L1569
	xorl	%ebx, %ebx
	jmp	.L1571
	.p2align 4,,10
	.p2align 3
.L1570:
	movq	%rbx, %rax
	leaq	.LC144(%rip), %rdi
	addq	$1, %rbx
	salq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	cmpl	%ebx, 32(%r12)
	jle	.L1569
.L1571:
	testq	%rbx, %rbx
	je	.L1570
	leaq	.LC101(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1570
.L1557:
	.cfi_restore 14
	leaq	.LC146(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1573
	cmpl	$2, %r13d
	je	.L1706
	movq	16(%r12), %rdi
	call	read_file
	movl	$8388627, %edx
	movq	%rax, %rbx
	movq	%rax, %rbp
	jmp	.L1574
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1576:
	addq	$1, %rbp
.L1574:
	movzbl	0(%rbp), %r12d
	leal	-9(%r12), %eax
	cmpb	$23, %al
	ja	.L1575
	btq	%rax, %rdx
	jc	.L1576
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1624
.L1587:
	movq	%rbx, %r12
	testq	%rbx, %rbx
	jne	.L1579
	jmp	.L1711
	.p2align 4,,10
	.p2align 3
.L1588:
	movb	$0, (%rax)
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1589
	leaq	1(%r13), %r12
.L1579:
	cmpb	$0, (%r12)
	je	.L1583
	movl	$10, %esi
	movq	%r12, %rdi
	call	strchr@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1588
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1589
.L1583:
	cmpb	$123, 0(%rbp)
	je	.L1581
.L1701:
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	testq	%rbx, %rbx
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	je	.L1586
	xorl	%eax, %eax
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	xorl	%ebp, %ebp
	movq	%rax, 24(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.L1585
	.p2align 4,,10
	.p2align 3
.L1712:
	cmpb	$32, 1(%rbx)
	jne	.L1596
	leaq	2(%rbx), %r14
	movq	%r14, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	%rbx, %rdx
	movq	%r14, %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	memcpy@PLT
.L1597:
	testq	%r15, %r15
	je	.L1605
	movb	$10, (%r15)
	leaq	1(%r15), %rbx
.L1585:
	cmpb	$0, (%rbx)
	je	.L1605
	movl	$10, %esi
	movq	%rbx, %rdi
	call	strchr@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L1594
	movb	$0, (%rax)
.L1594:
	movzbl	(%rbx), %eax
	cmpl	$107, %eax
	je	.L1712
.L1596:
	cmpl	$99, %eax
	jne	.L1599
	cmpb	$32, 1(%rbx)
	jne	.L1599
	leaq	2(%rbx), %rsi
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rax, %rdi
	movq	%rax, %r12
	call	memcpy@PLT
	jmp	.L1597
	.p2align 4,,10
	.p2align 3
.L1569:
	.cfi_restore 15
	leaq	.LC145(%rip), %rdi
	addl	$1, %ebp
	addq	$96, %r13
	call	puts@PLT
	cmpl	nfns(%rip), %ebp
	jl	.L1572
.L1699:
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
.L1556:
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1713
	movq	168(%rsp), %rbx
	.cfi_restore 3
	movq	184(%rsp), %r12
	.cfi_restore 12
	xorl	%eax, %eax
	movq	192(%rsp), %r13
	.cfi_restore 13
	addq	$216, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1567:
	.cfi_def_cfa_offset 224
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC142(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1568
.L1710:
	.cfi_restore 6
	.cfi_restore 14
	leaq	.LC133(%rip), %rdi
	call	puts@PLT
	jmp	.L1556
.L1573:
	.cfi_offset 6, -48
	leaq	.LC162(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1607
	cmpl	$2, %r13d
	je	.L1706
	movq	16(%r12), %rdi
	call	bc_run
	movq	176(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1556
	.p2align 4,,10
	.p2align 3
.L1599:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$114, %eax
	jne	.L1601
	cmpb	$32, 1(%rbx)
	jne	.L1601
	leaq	2(%rbx), %rsi
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rax, %rdi
	movq	%rax, %r13
	call	memcpy@PLT
	jmp	.L1597
.L1601:
	movl	$2, %edx
	leaq	.LC160(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1714
	movl	$2, %edx
	leaq	.LC142(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1715
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L1597
	cmpb	$108, %al
	je	.L1597
	movq	%rbx, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1597
.L1708:
	movq	stderr(%rip), %rcx
	movl	$33, %edx
	movl	$1, %esi
	leaq	.LC149(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1714:
	leaq	2(%rbx), %rsi
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rax, %rdi
	movq	%rax, 16(%rsp)
	call	memcpy@PLT
	jmp	.L1597
.L1605:
	testq	%rbp, %rbp
	je	.L1586
	testq	%r12, %r12
	je	.L1586
	movq	16(%rsp), %r8
	testq	%r13, %r13
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orb	%dl, %al
	jne	.L1586
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.L1586
	movq	%rax, %r9
	movq	%rbp, %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	leaq	.LC161(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1556
.L1715:
	.cfi_restore_state
	leaq	2(%rbx), %rsi
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rax, %rdi
	movq	%rax, 24(%rsp)
	call	memcpy@PLT
	jmp	.L1597
.L1575:
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1587
	testb	%r12b, %r12b
	je	.L1583
	cmpb	$123, %r12b
	je	.L1583
.L1624:
	movl	$3, %edx
	leaq	.LC147(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1701
	leaq	.LC148(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1587
	jmp	.L1701
.L1607:
	leaq	.LC163(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1716
	leaq	.LC169(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1618
	leaq	.LC170(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1618
	cmpb	$45, (%rbx)
	je	.L1706
	movq	%rbx, %rdi
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1620
.L1622:
	movq	8(%rbp), %rdi
	leaq	.LC94(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r12d
	addq	$96, %rbp
.L1620:
	cmpl	%r12d, %r13d
	jg	.L1622
	testq	%rbx, %rbx
	je	.L1717
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1556
.L1581:
	.cfi_restore_state
	leaq	.LC151(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1718
.L1591:
	leaq	.LC154(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1592
	leaq	.LC155(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1592
	leaq	.LC156(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1592
	leaq	.LC157(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1592
	leaq	.LC158(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1592
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L1719
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1556
.L1716:
	.cfi_restore_state
	cmpl	$4, %r13d
	jle	.L1706
	movq	24(%r12), %rdi
	leaq	.LC164(%rip), %rsi
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	call	strcmp@PLT
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L1558
	movq	16(%r12), %rdi
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	$12, %ecx
	movl	%r15d, %eax
	leaq	96(%rsp), %rdi
	rep stosl
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1609
.L1611:
	movq	8(%rbp), %rdi
	leaq	.LC94(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r15d
	addq	$96, %rbp
.L1609:
	cmpl	%r13d, %r15d
	jl	.L1611
	testq	%rbx, %rbx
	je	.L1720
	movl	88(%rbx), %edx
	movq	80(%rbx), %rsi
	leaq	96(%rsp), %rdi
	call	compile_stmts
	movl	108(%rsp), %edx
	cmpl	%edx, 104(%rsp)
	jl	.L1613
	testl	%edx, %edx
	leal	(%rdx,%rdx), %eax
	movl	$256, %edx
	movq	96(%rsp), %rdi
	cmove	%edx, %eax
	movslq	%eax, %rsi
	movl	%eax, 108(%rsp)
	call	realloc@PLT
	movq	%rax, 96(%rsp)
.L1613:
	movslq	104(%rsp), %rax
	leaq	.LC120(%rip), %rsi
	leal	1(%rax), %edx
	movl	%edx, 104(%rsp)
	movq	96(%rsp), %rdx
	movb	$0, (%rdx,%rax)
	movq	32(%r12), %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1721
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	xorl	%ebx, %ebx
	leaq	.LC167(%rip), %rdi
	call	fwrite@PLT
	movl	120(%rsp), %eax
	leaq	84(%rsp), %rdi
	movq	%rbp, %rcx
	movl	$1, %edx
	movl	$4, %esi
	movl	%eax, 84(%rsp)
	movl	104(%rsp), %eax
	movl	%eax, 88(%rsp)
	call	fwrite@PLT
	jmp	.L1616
.L1617:
	movq	112(%rsp), %rax
	movq	(%rax,%rbx,8), %rdi
	call	strlen@PLT
	movq	%rbp, %rcx
	movl	$1, %edx
	movl	$4, %esi
	leaq	92(%rsp), %rdi
	movl	%eax, 92(%rsp)
	call	fwrite@PLT
	movq	112(%rsp), %rax
	movl	92(%rsp), %edx
	movq	%rbp, %rcx
	movl	$1, %esi
	movq	(%rax,%rbx,8), %rdi
	addq	$1, %rbx
	call	fwrite@PLT
.L1616:
	cmpl	%ebx, 120(%rsp)
	jg	.L1617
	movq	%rbp, %rcx
	leaq	88(%rsp), %rdi
	movl	$1, %edx
	movl	$4, %esi
	call	fwrite@PLT
	movslq	104(%rsp), %rdx
	movq	96(%rsp), %rdi
	movq	%rbp, %rcx
	movl	$1, %esi
	call	fwrite@PLT
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	32(%r12), %rcx
	xorl	%eax, %eax
	movq	16(%r12), %rdx
	movq	stderr(%rip), %rdi
	leaq	.LC168(%rip), %rsi
	call	fprintf@PLT
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1556
.L1719:
	.cfi_offset 6, -48
	movq	stdout(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1556
.L1718:
	.cfi_restore_state
	leaq	.LC152(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1591
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	leaq	.LC153(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1618:
	.cfi_restore_state
	cmpl	$2, %r13d
	je	.L1706
	movq	16(%r12), %rdi
	call	load_pipeline
	leaq	.LC171(%rip), %rdi
	call	puts@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1556
.L1711:
	.cfi_restore_state
	cmpb	$123, 0(%rbp)
	je	.L1581
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1586:
	movq	stderr(%rip), %rcx
	movl	$15, %edx
	movl	$1, %esi
	leaq	.LC150(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1589:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L1708
.L1592:
	.cfi_restore_state
	movq	stderr(%rip), %rcx
	movl	$25, %edx
	leaq	.LC159(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1717:
	.cfi_restore_state
	leaq	.LC172(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1721:
	.cfi_restore 14
	leaq	.LC166(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L1720:
	.cfi_restore_state
	leaq	.LC165(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	die
.L1709:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	movq	%r13, 192(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 15, -16
.L1558:
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	usage
.L1706:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	jmp	.L1558
.L1713:
	.cfi_restore 6
	.cfi_restore 15
	movq	%rbp, 176(%rsp)
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE96:
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.type	CSWTCH.275, @object
	.size	CSWTCH.275, 4
CSWTCH.275:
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
	.local	noffers
	.comm	noffers,4,4
	.local	offers
	.comm	offers,8,8
	.local	nloaded
	.comm	nloaded,4,4
	.local	loaded
	.comm	loaded,8,8
	.section	.data.rel.local,"aw"
	.align 8
	.type	cur_mod, @object
	.size	cur_mod, 8
cur_mod:
	.quad	.LC80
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
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC99:
	.long	0
	.long	-1074790400
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
