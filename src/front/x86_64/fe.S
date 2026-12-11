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
	.string	"lyn 1.6.2-wave3\n  lyn <file> | --check | --fmt | harness | --compile | --vm | --aot in -o bin | --version\n"
	.text
	.p2align 4
	.type	usage, @function
usage:
.LFB100:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movl	$106, %edx
	movl	$1, %esi
	movq	stderr(%rip), %rcx
	leaq	.LC4(%rip), %rdi
	call	fwrite@PLT
	movl	$2, %edi
	call	exit@PLT
	.cfi_endproc
.LFE100:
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
	.string	"aot locs"
	.text
	.p2align 4
	.type	aot_loc, @function
aot_loc:
.LFB96:
	.cfi_startproc
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movq	%r14, 32(%rsp)
	.cfi_offset 14, -16
	movl	AOT_NL(%rip), %r14d
	movq	%rbp, 8(%rsp)
	.cfi_offset 6, -40
	movq	%rdi, %rbp
	movq	%r12, 16(%rsp)
	.cfi_offset 12, -32
	leaq	AOT_LOCS(%rip), %r12
	testl	%r14d, %r14d
	jle	.L194
	movq	%rbx, (%rsp)
	leaq	AOT_LOCS(%rip), %r12
	.cfi_offset 3, -48
	xorl	%ebx, %ebx
	movq	%r13, 24(%rsp)
	.cfi_offset 13, -24
	movl	%r14d, %r13d
	jmp	.L197
	.p2align 4,,10
	.p2align 3
.L195:
	addq	$1, %rbx
	cmpq	%r13, %rbx
	je	.L203
.L197:
	movq	(%r12,%rbx,8), %rdi
	movq	%rbp, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L195
	movl	%ebx, %r14d
	movq	24(%rsp), %r13
	.cfi_remember_state
	.cfi_restore 13
	movq	(%rsp), %rbx
	.cfi_restore 3
	jmp	.L193
	.p2align 4,,10
	.p2align 3
.L203:
	.cfi_restore_state
	cmpl	$64, %r14d
	je	.L204
	movq	(%rsp), %rbx
	.cfi_restore 3
	movq	24(%rsp), %r13
	.cfi_restore 13
.L194:
	movslq	%r14d, %rax
	movq	%rbp, (%r12,%rax,8)
	leal	1(%r14), %eax
	movl	%eax, AOT_NL(%rip)
.L193:
	movl	%r14d, %eax
	movq	8(%rsp), %rbp
	movq	16(%rsp), %r12
	movq	32(%rsp), %r14
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	ret
.L204:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	.cfi_offset 13, -24
	leaq	.LC14(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE96:
	.size	aot_loc, .-aot_loc
	.section	.rodata.str1.1
.LC15:
	.string	"setne"
.LC16:
	.string	"setl"
.LC17:
	.string	"setg"
.LC18:
	.string	"setle"
.LC19:
	.string	"setge"
.LC20:
	.string	"sete"
.LC21:
	.string	"  movq $%lld, %%rax\n"
.LC22:
	.string	"aot strs"
.LC23:
	.string	"  leaq .LS%d(%%rip), %%rax\n"
.LC24:
	.string	"  movq -%d(%%rbp), %%rax\n"
.LC25:
	.string	"  pushq %%rax\n"
	.section	.rodata.str1.8
	.align 8
.LC26:
	.string	"  movq %%rax, %%rcx\n  popq %%rax\n"
	.section	.rodata.str1.1
.LC27:
	.string	"  addq %%rcx, %%rax\n"
.LC28:
	.string	"  subq %%rcx, %%rax\n"
.LC29:
	.string	"  imulq %%rcx, %%rax\n"
.LC30:
	.string	"  cqto\n  idivq %%rcx\n"
	.section	.rodata.str1.8
	.align 8
.LC31:
	.string	"  movq %%rax, %%rcx\n  popq %%rax\n  cmpq %%rcx, %%rax\n"
	.align 8
.LC32:
	.string	"  %s %%al\n  movzbq %%al, %%rax\n"
	.section	.rodata.str1.1
.LC33:
	.string	"print"
	.section	.rodata.str1.8
	.align 8
.LC34:
	.string	"  movq %%rax, %%rdi\n  call puts@PLT\n"
	.align 8
.LC35:
	.string	"  movq %%rax, %%rsi\n  leaq .Lfmt(%%rip), %%rdi\n  xorl %%eax, %%eax\n  call printf@PLT\n"
	.section	.rodata.str1.1
.LC36:
	.string	"aot: unsupported expr"
	.text
	.p2align 4
	.type	aot_expr, @function
aot_expr:
.LFB97:
	.cfi_startproc
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	cmpl	$8, (%rdi)
	movq	%rbx, (%rsp)
	.cfi_offset 3, -48
	ja	.L206
	movl	(%rdi), %eax
	leaq	.L208(%rip), %rdx
	movq	%rdi, %rbx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L208:
	.long	.L207-.L208
	.long	.L213-.L208
	.long	.L212-.L208
	.long	.L211-.L208
	.long	.L210-.L208
	.long	.L209-.L208
	.long	.L206-.L208
	.long	.L206-.L208
	.long	.L207-.L208
	.text
	.p2align 4,,10
	.p2align 3
.L207:
	movq	8(%rdi), %rdx
	leaq	.LC21(%rip), %rsi
.L238:
	movq	AF(%rip), %rdi
	movq	(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	xorl	%eax, %eax
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L209:
	.cfi_restore_state
	movq	48(%rdi), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC25(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	56(%rbx), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC31(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movzbl	64(%rbx), %eax
	cmpb	$62, %al
	je	.L225
	jg	.L222
	leaq	.LC15(%rip), %rdx
	cmpb	$33, %al
	je	.L221
	cmpb	$60, %al
	leaq	.LC20(%rip), %rdx
	leaq	.LC16(%rip), %rax
	cmove	%rax, %rdx
.L221:
	leaq	.LC32(%rip), %rsi
	jmp	.L238
	.p2align 4,,10
	.p2align 3
.L213:
	movl	AOT_NS(%rip), %eax
	movq	%rbp, 8(%rsp)
	.cfi_offset 6, -40
	leaq	AOT_STRS(%rip), %rbp
	movq	%r14, 24(%rsp)
	.cfi_offset 14, -24
	movq	16(%rdi), %r14
	movq	%r15, 32(%rsp)
	.cfi_offset 15, -16
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L214
	movq	%r12, 16(%rsp)
	xorl	%ebx, %ebx
	.cfi_offset 12, -32
	movl	%eax, %r12d
	leaq	AOT_STRS(%rip), %rbp
	jmp	.L217
	.p2align 4,,10
	.p2align 3
.L215:
	addq	$1, %rbx
	cmpq	%r12, %rbx
	je	.L239
.L217:
	movq	0(%rbp,%rbx,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L215
	movq	16(%rsp), %r12
	.cfi_restore 12
	movl	%ebx, %r15d
.L216:
	movq	AF(%rip), %rdi
	movq	(%rsp), %rbx
	.cfi_restore 3
	movl	%r15d, %edx
	xorl	%eax, %eax
	movq	8(%rsp), %rbp
	.cfi_restore 6
	movq	24(%rsp), %r14
	.cfi_restore 14
	leaq	.LC23(%rip), %rsi
	movq	32(%rsp), %r15
	.cfi_restore 15
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L212:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	movq	16(%rdi), %rdi
	call	aot_loc
	movq	AF(%rip), %rdi
	movq	(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	leaq	.LC24(%rip), %rsi
	leal	8(,%rax,8), %edx
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	xorl	%eax, %eax
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L211:
	.cfi_restore_state
	movq	24(%rdi), %rdi
	leaq	.LC33(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L206
	cmpl	$1, 40(%rbx)
	jne	.L206
	movq	32(%rbx), %rax
	movq	(%rax), %rbx
	movq	%rbx, %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	cmpl	$1, (%rbx)
	je	.L223
	cmpl	$2, 4(%rbx)
	je	.L223
	movq	(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	leaq	.LC35(%rip), %rsi
	xorl	%eax, %eax
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L210:
	.cfi_restore_state
	movq	48(%rdi), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC25(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	56(%rbx), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC26(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movzbl	64(%rbx), %eax
	movq	AF(%rip), %rdi
	cmpb	$43, %al
	je	.L240
	cmpb	$45, %al
	je	.L241
	cmpb	$42, %al
	je	.L242
	movq	(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	leaq	.LC30(%rip), %rsi
	xorl	%eax, %eax
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L223:
	.cfi_restore_state
	movq	(%rsp), %rbx
	.cfi_restore 3
	leaq	.LC34(%rip), %rsi
	xorl	%eax, %eax
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L239:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$256, %r15d
	je	.L243
	movq	16(%rsp), %r12
	.cfi_restore 12
.L214:
	movslq	%r15d, %rax
	movq	%r14, 0(%rbp,%rax,8)
	leal	1(%r15), %eax
	movl	%eax, AOT_NS(%rip)
	jmp	.L216
	.p2align 4,,10
	.p2align 3
.L222:
	.cfi_restore 6
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC19(%rip), %rdx
	cmpb	$71, %al
	je	.L221
	cmpb	$76, %al
	leaq	.LC20(%rip), %rdx
	leaq	.LC18(%rip), %rax
	cmove	%rax, %rdx
	jmp	.L221
.L206:
	leaq	.LC36(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbp, 8(%rsp)
	movq	%r12, 16(%rsp)
	movq	%r14, 24(%rsp)
	movq	%r15, 32(%rsp)
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L242:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movq	(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	leaq	.LC29(%rip), %rsi
	xorl	%eax, %eax
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L240:
	.cfi_restore_state
	movq	(%rsp), %rbx
	.cfi_remember_state
	.cfi_restore 3
	leaq	.LC27(%rip), %rsi
	xorl	%eax, %eax
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L225:
	.cfi_restore_state
	leaq	.LC17(%rip), %rdx
	jmp	.L221
	.p2align 4,,10
	.p2align 3
.L241:
	movq	(%rsp), %rbx
	.cfi_restore 3
	leaq	.LC28(%rip), %rsi
	xorl	%eax, %eax
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
.L243:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	.LC22(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE97:
	.size	aot_expr, .-aot_expr
	.section	.rodata.str1.1
.LC37:
	.string	"  movq %%rax, -%d(%%rbp)\n"
	.section	.rodata.str1.8
	.align 8
.LC38:
	.string	"  testq %%rax, %%rax\n  jz .L%d\n"
	.section	.rodata.str1.1
.LC39:
	.string	"  jmp .L%d\n.L%d:\n"
.LC40:
	.string	".L%d:\n"
.LC41:
	.string	"aot: stmt"
	.text
	.p2align 4
	.type	aot_stmts, @function
aot_stmts:
.LFB98:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L260
	movl	%esi, %esi
	pushq	%r14
	.cfi_def_cfa_offset 16
	.cfi_offset 14, -16
	salq	$7, %rsi
	pushq	%r13
	.cfi_def_cfa_offset 24
	.cfi_offset 13, -24
	pushq	%r12
	.cfi_def_cfa_offset 32
	.cfi_offset 12, -32
	leaq	.L248(%rip), %r12
	pushq	%rbp
	.cfi_def_cfa_offset 40
	.cfi_offset 6, -40
	leaq	(%rdi,%rsi), %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	movq	%rdi, %rbx
	.p2align 4
	.p2align 3
.L254:
	cmpl	$5, (%rbx)
	ja	.L246
	movl	(%rbx), %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L248:
	.long	.L250-.L248
	.long	.L251-.L248
	.long	.L251-.L248
	.long	.L250-.L248
	.long	.L249-.L248
	.long	.L247-.L248
	.text
	.p2align 4,,10
	.p2align 3
.L251:
	movq	16(%rbx), %rdi
	call	aot_expr
	movq	8(%rbx), %rdi
	call	aot_loc
	movq	AF(%rip), %rdi
	leaq	.LC37(%rip), %rsi
	leal	8(,%rax,8), %edx
	xorl	%eax, %eax
	call	fprintf@PLT
.L252:
	subq	$-128, %rbx
	cmpq	%rbp, %rbx
	jne	.L254
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 40
	popq	%rbp
	.cfi_def_cfa_offset 32
	popq	%r12
	.cfi_def_cfa_offset 24
	popq	%r13
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L250:
	.cfi_restore_state
	movq	16(%rbx), %rdi
	call	aot_expr
	jmp	.L252
	.p2align 4,,10
	.p2align 3
.L247:
	movl	aot_lbl(%rip), %r13d
	movq	AF(%rip), %rdi
	leaq	.LC40(%rip), %rsi
	leal	2(%r13), %eax
	movl	%r13d, %edx
	movl	%eax, aot_lbl(%rip)
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	24(%rbx), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leal	1(%r13), %edx
	xorl	%eax, %eax
	leaq	.LC38(%rip), %rsi
	call	fprintf@PLT
	movl	72(%rbx), %esi
	movq	64(%rbx), %rdi
	call	aot_stmts
	leal	1(%r13), %ecx
	movl	%r13d, %edx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC39(%rip), %rsi
	call	fprintf@PLT
	jmp	.L252
	.p2align 4,,10
	.p2align 3
.L249:
	movl	aot_lbl(%rip), %r13d
	movq	24(%rbx), %rdi
	leal	2(%r13), %eax
	leal	1(%r13), %r14d
	movl	%eax, aot_lbl(%rip)
	call	aot_expr
	movq	AF(%rip), %rdi
	movl	%r13d, %edx
	xorl	%eax, %eax
	leaq	.LC38(%rip), %rsi
	call	fprintf@PLT
	movl	40(%rbx), %esi
	movq	32(%rbx), %rdi
	call	aot_stmts
	movl	%r13d, %ecx
	movl	%r14d, %edx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC39(%rip), %rsi
	call	fprintf@PLT
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L253
	movl	56(%rbx), %esi
	call	aot_stmts
.L253:
	movq	AF(%rip), %rdi
	movl	%r14d, %edx
	leaq	.LC40(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L252
	.p2align 4,,10
	.p2align 3
.L260:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	ret
.L246:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 13, -24
	.cfi_offset 14, -16
	leaq	.LC41(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE98:
	.size	aot_stmts, .-aot_stmts
	.section	.rodata.str1.1
.LC42:
	.string	"check: bin Int"
.LC43:
	.string	"wire_out"
	.section	.rodata.str1.8
	.align 8
.LC44:
	.string	"E311: print/wire_out needs / io"
	.section	.rodata.str1.1
.LC45:
	.string	"read_file"
.LC46:
	.string	"write_file"
.LC47:
	.string	"E311: fs op needs / fs"
.LC48:
	.string	"http_get"
.LC49:
	.string	"E311: http_get needs / net"
.LC50:
	.string	"str_concat"
.LC51:
	.string	"str_len"
.LC52:
	.string	"abs"
.LC53:
	.string	"list_sum"
.LC54:
	.string	"h_offer"
.LC55:
	.string	"h_claim"
.LC56:
	.string	"handshake_offer"
.LC57:
	.string	"handshake_claim"
.LC58:
	.string	"h_clear"
.LC59:
	.string	"handshake_clear"
.LC60:
	.string	"list_rev"
	.text
	.p2align 4
	.type	check_expr, @function
check_expr:
.LFB62:
	.cfi_startproc
	cmpl	$8, (%rdi)
	ja	.L359
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movl	(%rdi), %eax
	leaq	.L266(%rip), %rdx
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
.L266:
	.long	.L274-.L266
	.long	.L273-.L266
	.long	.L272-.L266
	.long	.L271-.L266
	.long	.L270-.L266
	.long	.L269-.L266
	.long	.L268-.L266
	.long	.L267-.L266
	.long	.L364-.L266
	.text
	.p2align 4,,10
	.p2align 3
.L269:
	movq	48(%rdi), %rdi
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	call	check_expr
.L364:
	movl	$3, 4(%rbx)
	movl	$3, %eax
.L263:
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
.L267:
	.cfi_restore_state
	movl	80(%rdi), %esi
	xorl	%edx, %edx
	testl	%esi, %esi
	jle	.L276
.L275:
	movq	72(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 80(%rbx)
	jg	.L275
.L276:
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
.L274:
	.cfi_restore_state
	movl	$1, 4(%rdi)
.L279:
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
.L271:
	.cfi_restore_state
	movl	40(%rdi), %ecx
	movq	%r14, 32(%rsp)
	xorl	%edx, %edx
	testl	%ecx, %ecx
	.cfi_offset 14, -16
	jle	.L278
.L277:
	movq	32(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 40(%rbx)
	jg	.L277
.L278:
	movq	24(%rbx), %r14
	leaq	.LC33(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L287
	leaq	.LC43(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L287
	leaq	.LC45(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L290
	leaq	.LC46(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L290
	leaq	.LC48(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L293
	testq	%rbp, %rbp
	je	.L292
	cmpb	$0, 42(%rbp)
	je	.L365
	.p2align 4
	.p2align 3
.L292:
	movl	$2, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L280
	.p2align 4,,10
	.p2align 3
.L270:
	movq	48(%rdi), %rdi
	movq	%r14, 32(%rsp)
	.cfi_offset 14, -16
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	movl	%eax, %r14d
	call	check_expr
	cmpl	$1, %r14d
	je	.L299
	cmpl	$6, %r14d
	jne	.L284
.L299:
	cmpl	$1, %eax
	je	.L286
	cmpl	$6, %eax
	je	.L286
.L284:
	leaq	.LC42(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L268:
	.cfi_restore 14
	movl	$0, 4(%rdi)
	xorl	%eax, %eax
.L367:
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
.L273:
	.cfi_restore_state
	movl	$2, 4(%rdi)
.L280:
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
.L272:
	.cfi_restore_state
	movl	$6, 4(%rdi)
.L264:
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
.L286:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	movl	$1, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L279
	.p2align 4,,10
	.p2align 3
.L287:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L289
	cmpb	$0, 40(%rbp)
	je	.L366
.L289:
	movq	%r14, %rdi
	leaq	.LC43(%rip), %rsi
	call	strcmp@PLT
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	addl	%eax, %eax
	movl	%eax, 4(%rbx)
	jmp	.L263
	.p2align 4,,10
	.p2align 3
.L290:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L292
	cmpb	$0, 41(%rbp)
	jne	.L292
	leaq	.LC47(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L293:
	leaq	.LC50(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L292
	leaq	.LC51(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L286
	leaq	.LC52(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L286
	leaq	.LC53(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L286
	leaq	.LC54(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L292
	leaq	.LC55(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L292
	leaq	.LC56(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L292
	leaq	.LC57(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L292
	leaq	.LC58(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L294
	leaq	.LC59(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L294
	leaq	.LC60(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L363
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L296
	movq	24(%rbx), %rdi
	call	find_fn
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	36(%rax), %eax
	movl	%eax, 4(%rbx)
	jmp	.L263
.L294:
	.cfi_restore_state
	xorl	%eax, %eax
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	%eax, 4(%rbx)
	xorl	%eax, %eax
	jmp	.L367
.L365:
	.cfi_restore_state
	leaq	.LC49(%rip), %rdi
	call	die
.L359:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 14
	movl	$6, %eax
	ret
.L366:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	leaq	.LC44(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L296:
	movl	$6, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L264
.L363:
	.cfi_restore_state
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L276
	.cfi_endproc
.LFE62:
	.size	check_expr, .-check_expr
	.p2align 4
	.type	check_stmts, @function
check_stmts:
.LFB63:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L400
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
.L378:
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L370
	movq	%r12, %rsi
	call	check_expr
.L370:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L371
	movq	%r12, %rsi
	call	check_expr
.L371:
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L372
	movq	%r12, %rsi
	call	check_expr
.L372:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L373
	movl	40(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L373:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L374
	movl	56(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L374:
	movq	64(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L375
	movl	72(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L375:
	movl	104(%rbx), %eax
	testl	%eax, %eax
	jle	.L376
	xorl	%ebp, %ebp
.L377:
	movq	96(%rbx), %rax
	movq	%r12, %rdx
	movl	(%rax,%rbp,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	addq	$1, %rbp
	call	check_stmts
	cmpl	%ebp, 104(%rbx)
	jg	.L377
.L376:
	subq	$-128, %rbx
	cmpq	%r13, %rbx
	jne	.L378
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
.L400:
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
	je	.L404
.L411:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L404:
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	.L411
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movq	%rdi, %rsi
	movq	%rax, %rdi
	movl	%edx, 12(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L414
	xorl	%eax, %eax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L414:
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
.LC61:
	.string	"S"
	.section	.rodata.str1.8
	.align 8
.LC62:
	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
	.text
	.p2align 4
	.type	mk_wire.constprop.0, @function
mk_wire.constprop.0:
.LFB105:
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
	leaq	.LC61(%rip), %r9
	leaq	.LC62(%rip), %rdx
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
.LFE105:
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
	jmp	.L420
	.p2align 4,,10
	.p2align 3
.L425:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L419:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L418:
	leal	1(%rdx), %eax
	addl	$8, %ebp
	movl	%eax, 8(%rbx)
	movb	%r12b, (%rdi,%rdx)
	cmpl	$64, %ebp
	je	.L424
.L420:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%r13, %r12
	movl	%ebp, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r12
	cmpl	%eax, %edx
	jl	.L418
	testl	%eax, %eax
	jne	.L425
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L419
	.p2align 4,,10
	.p2align 3
.L424:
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
.LC63:
	.string	"."
.LC64:
	.string	"LYN_ROOT"
.LC65:
	.string	"HOME"
	.text
	.p2align 4
	.type	lyn_root, @function
lyn_root:
.LFB57:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	leaq	.LC64(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L427
	cmpb	$0, (%rax)
	jne	.L426
.L427:
	leaq	.LC65(%rip), %rdi
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	call	getenv@PLT
	testq	%rax, %rax
	je	.L430
	leaq	.LC65(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	14(%rax), %rdi
.L429:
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
.L426:
	.cfi_def_cfa_offset 32
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L430:
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	movl	$15, %edi
	leaq	.LC63(%rip), %rbp
	jmp	.L429
	.cfi_endproc
.LFE57:
	.size	lyn_root, .-lyn_root
	.section	.rodata.str1.1
.LC66:
	.string	"line %d: unterminated string"
.LC67:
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
	jnb	.L536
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
	jmp	.L437
	.p2align 4,,10
	.p2align 3
.L595:
	movl	$8388627, %edx
	movsbl	%cl, %ebx
	btq	%rax, %rdx
	jnc	.L441
	movq	%r13, src_i(%rip)
	movq	%r13, %rbp
	cmpb	$10, %cl
	je	.L594
.L438:
	cmpq	%r14, %rbp
	jnb	.L585
.L437:
	leaq	(%r15,%rbp), %r12
	leaq	1(%rbp), %r13
	movzbl	(%r12), %ecx
	leal	-9(%rcx), %eax
	cmpb	$23, %al
	jbe	.L595
	movzbl	%cl, %ebx
	cmpb	$47, %cl
	jne	.L441
	cmpq	%r14, %r13
	jnb	.L441
	cmpb	$47, (%r15,%r13)
	je	.L596
.L441:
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
	jne	.L597
	testw	$2048, %di
	jne	.L598
	cmpl	$34, %ebx
	je	.L599
	cmpl	$58, %ebx
	je	.L600
	cmpl	$61, %ebx
	je	.L601
	cmpl	$33, %ebx
	je	.L602
	cmpl	$60, %ebx
	je	.L603
	cmpl	$62, %ebx
	je	.L604
	cmpl	$45, %ebx
	jne	.L506
	cmpq	%r14, %r13
	jnb	.L507
	cmpb	$62, (%r15,%r13)
	je	.L508
.L507:
	movl	$31, %eax
	jmp	.L497
	.p2align 4,,10
	.p2align 3
.L597:
	movl	12(%rsp), %r11d
	movq	%r13, %rax
	xorl	%ebx, %ebx
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L448:
	cmpq	%r14, %rax
	jnb	.L605
.L451:
	movzbl	(%r15,%rax), %edi
	movq	%rdi, %rcx
	testb	$8, (%r9,%rdi,2)
	jne	.L455
	cmpb	$95, %dil
	jne	.L591
	addq	$1, %rax
	movl	%edx, %r10d
	cmpq	%r14, %rax
	jb	.L451
.L605:
	testb	$8, -2(%r9)
	jne	.L448
.L591:
	testb	%bl, %bl
	je	.L457
	movl	%r11d, line_no(%rip)
.L457:
	testb	%r10b, %r10b
	je	.L454
	movq	%rax, src_i(%rip)
	movq	%rax, %r13
.L454:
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
	jb	.L437
.L585:
	movq	72(%rsp), %rbx
	.cfi_restore 3
	movq	88(%rsp), %r12
	.cfi_restore 12
	movq	96(%rsp), %r13
	.cfi_restore 13
	movq	112(%rsp), %r15
	.cfi_restore 15
.L436:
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
.L455:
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
	jmp	.L448
	.p2align 4,,10
	.p2align 3
.L600:
	cmpq	%r14, %r13
	jnb	.L493
	cmpb	$61, (%r15,%r13)
	je	.L606
.L493:
	movl	$11, %eax
.L497:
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
	jmp	.L438
	.p2align 4,,10
	.p2align 3
.L601:
	cmpq	%r14, %r13
	jnb	.L495
	cmpb	$61, (%r15,%r13)
	je	.L496
.L535:
	movl	$27, %eax
	jmp	.L497
	.p2align 4,,10
	.p2align 3
.L598:
	subl	$48, %ebx
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	movq	%r13, %rbp
	movslq	%ebx, %rbx
	jmp	.L461
	.p2align 4,,10
	.p2align 3
.L608:
	subl	$48, %ebx
	movl	$1, %edx
	movslq	%ebx, %rbx
.L463:
	addq	%rdi, %rbx
.L461:
	cmpq	%r14, %rbp
	jnb	.L607
	movzbl	(%r15,%rbp), %edi
	movq	%rdi, %rax
	testb	$8, 1(%r9,%rdi,2)
	je	.L593
	leaq	(%rbx,%rbx,4), %rdi
	addq	$1, %rbp
	movzbl	%al, %ebx
	addq	%rdi, %rdi
	cmpb	$10, %al
	jne	.L608
	addl	$1, %ecx
	movl	$1, %esi
	movl	$1, %edx
	movq	$-38, %rbx
	jmp	.L463
	.p2align 4,,10
	.p2align 3
.L593:
	testb	%sil, %sil
	je	.L466
	movl	%ecx, line_no(%rip)
.L466:
	testb	%dl, %dl
	je	.L609
	movq	%rbp, src_i(%rip)
.L468:
	movl	$2, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rbx, 48(%rsp)
.L586:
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
	jmp	.L438
	.p2align 4,,10
	.p2align 3
.L594:
	addl	$1, 12(%rsp)
	movl	12(%rsp), %eax
	movl	%eax, line_no(%rip)
	jmp	.L438
	.p2align 4,,10
	.p2align 3
.L599:
	cmpq	%r14, %r13
	jnb	.L475
	movl	12(%rsp), %esi
	movq	%r13, %rbx
	movl	$1, %edi
	jmp	.L474
	.p2align 4,,10
	.p2align 3
.L476:
	cmpb	$10, %al
	leal	1(%rsi), %ecx
	movq	%rbp, %rbx
	cmove	%ecx, %esi
	cmove	%edi, %edx
.L479:
	cmpq	%r14, %rbx
	jnb	.L610
.L474:
	leaq	(%r15,%rbx), %rcx
	leaq	1(%rbx), %rbp
	movzbl	(%rcx), %eax
	cmpb	$34, %al
	je	.L611
	cmpb	$92, %al
	jne	.L476
	cmpq	%r14, %rbp
	jnb	.L612
	addq	$2, %rbx
	cmpb	$10, (%r15,%rbp)
	jne	.L479
	addl	$1, %esi
	movl	$1, %edx
	cmpq	%r14, %rbx
	jb	.L474
.L610:
	testb	%dl, %dl
	je	.L485
	movl	%esi, line_no(%rip)
.L485:
	movq	%rbx, src_i(%rip)
.L475:
	movl	12(%rsp), %esi
	leaq	.LC66(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L611:
	testb	%dl, %dl
	je	.L482
	movl	%esi, line_no(%rip)
.L482:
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
	je	.L613
.L484:
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	aalloc
	movq	%rax, %r9
	movzbl	0(%r13), %eax
	testb	%al, %al
	je	.L544
	movl	$1, %edx
	xorl	%edi, %edi
	movl	$9, %r11d
	jmp	.L491
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L487:
	movb	%al, -1(%r9,%rdx)
	movzbl	(%rsi), %eax
	movq	%rcx, %rdi
	testb	%al, %al
	je	.L614
.L547:
	addq	$1, %rdx
.L491:
	leaq	1(%rdi), %rcx
	leaq	0(%r13,%rcx), %rsi
	cmpb	$92, %al
	jne	.L487
	movzbl	(%rsi), %r10d
	testb	%r10b, %r10b
	je	.L487
	movl	$10, %eax
	cmpb	$110, %r10b
	je	.L490
	cmpb	$116, %r10b
	movl	%r10d, %eax
	cmove	%r11d, %eax
.L490:
	addq	$2, %rdi
	movb	%al, -1(%r9,%rdx)
	leaq	0(%r13,%rdi), %rsi
	movzbl	(%rsi), %eax
	testb	%al, %al
	jne	.L547
	.p2align 4
	.p2align 3
.L614:
	addq	%r9, %rdx
.L486:
	movb	$0, (%rdx)
	movl	$3, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L586
.L495:
	subl	$33, %ecx
	cmpb	$93, %cl
	ja	.L510
	leaq	.L512(%rip), %rsi
	movzbl	%cl, %ecx
	movslq	(%rsi,%rcx,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L512:
	.long	.L499-.L512
	.long	.L510-.L512
	.long	.L533-.L512
	.long	.L510-.L512
	.long	.L532-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L531-.L512
	.long	.L530-.L512
	.long	.L529-.L512
	.long	.L528-.L512
	.long	.L527-.L512
	.long	.L507-.L512
	.long	.L525-.L512
	.long	.L524-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L493-.L512
	.long	.L522-.L512
	.long	.L501-.L512
	.long	.L535-.L512
	.long	.L504-.L512
	.long	.L518-.L512
	.long	.L517-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L516-.L512
	.long	.L510-.L512
	.long	.L515-.L512
	.long	.L514-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L510-.L512
	.long	.L548-.L512
	.long	.L510-.L512
	.long	.L513-.L512
	.long	.L511-.L512
	.text
	.p2align 4,,10
	.p2align 3
.L602:
	cmpq	%r14, %r13
	jnb	.L495
	cmpb	$61, (%r15,%r13)
	je	.L615
.L499:
	movl	$34, %eax
	jmp	.L497
	.p2align 4,,10
	.p2align 3
.L603:
	cmpq	%r14, %r13
	jnb	.L501
	cmpb	$61, (%r15,%r13)
	je	.L502
.L501:
	movl	$21, %eax
	jmp	.L497
.L604:
	cmpq	%r14, %r13
	jnb	.L504
	cmpb	$61, (%r15,%r13)
	je	.L505
.L504:
	movl	$20, %eax
	jmp	.L497
.L527:
	movl	$10, %eax
	jmp	.L497
.L524:
	movl	$33, %eax
	jmp	.L497
.L525:
	movl	$13, %eax
	jmp	.L497
.L528:
	movl	$30, %eax
	jmp	.L497
.L529:
	movl	$32, %eax
	jmp	.L497
.L532:
	movl	$18, %eax
	jmp	.L497
.L533:
	movl	$15, %eax
	jmp	.L497
.L522:
	movl	$12, %eax
	jmp	.L497
.L518:
	movl	$16, %eax
	jmp	.L497
.L511:
	movl	$19, %eax
	jmp	.L497
.L513:
	movl	$7, %eax
	jmp	.L497
.L514:
	movl	$17, %eax
	jmp	.L497
.L515:
	movl	$9, %eax
	jmp	.L497
.L516:
	movl	$8, %eax
	jmp	.L497
.L517:
	movl	$14, %eax
	jmp	.L497
.L615:
	addq	$2, %rbp
	movl	$24, 32(%rsp)
	movq	%rbp, src_i(%rip)
	.p2align 4
	.p2align 3
.L587:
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
	jmp	.L438
.L502:
	addq	$2, %rbp
	movl	$25, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L587
.L505:
	addq	$2, %rbp
	movl	$26, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L587
.L609:
	movq	%r13, %rbp
	jmp	.L468
.L508:
	addq	$2, %rbp
	movl	$29, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L587
.L506:
	cmpl	$38, %ebx
	jne	.L509
	cmpq	%r14, %r13
	jnb	.L510
	cmpb	$38, (%r15,%r13)
	je	.L616
.L510:
	movl	12(%rsp), %esi
	movl	%ebx, %edx
	leaq	.LC67(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L509:
	cmpl	$124, %ebx
	jne	.L495
	cmpq	%r14, %r13
	jnb	.L510
	cmpb	$124, (%r15,%r13)
	jne	.L510
	addq	$2, %rbp
	movl	$36, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L587
.L596:
	movq	src_i(%rip), %rcx
	cmpq	%r14, %rcx
	jnb	.L585
	movq	%rcx, %rax
	xorl	%edx, %edx
	jmp	.L444
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L446:
	addq	$1, %rax
	movl	$1, %edx
	cmpq	%rax, %r14
	je	.L617
	movq	%rax, %rbp
.L444:
	cmpb	$10, (%r15,%rax)
	jne	.L446
	testb	%dl, %dl
	je	.L549
	movq	%rbp, src_i(%rip)
	jmp	.L438
.L613:
	addl	$1, line_no(%rip)
	jmp	.L484
.L607:
	testb	$8, -1(%r9)
	je	.L593
	leaq	(%rbx,%rbx,4), %rdi
	movq	$-49, %rbx
	addq	%rdi, %rdi
	jmp	.L463
.L606:
	addq	$2, %rbp
	movl	$28, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L587
.L496:
	addq	$2, %rbp
	movl	$23, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L587
.L616:
	addq	$2, %rbp
	movl	$35, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L587
.L549:
	movq	%rcx, %rbp
	jmp	.L438
.L544:
	movq	%r9, %rdx
	jmp	.L486
.L617:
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
	jmp	.L436
.L531:
	.cfi_restore_state
	movl	$4, %eax
	jmp	.L497
.L548:
	movl	$6, %eax
	jmp	.L497
.L612:
	testb	%dl, %dl
	je	.L478
	movl	%esi, line_no(%rip)
.L478:
	movq	%rbp, src_i(%rip)
	jmp	.L475
.L530:
	movl	$5, %eax
	jmp	.L497
.L536:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movl	$1, 12(%rsp)
	jmp	.L436
	.cfi_endproc
.LFE33:
	.size	lex_all, .-lex_all
	.section	.rodata.str1.1
.LC68:
	.string	"too many locals"
.LC69:
	.string	"compile cmp"
	.section	.rodata.str1.8
	.align 8
.LC70:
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
	ja	.L701
	movl	(%rsi), %eax
	leaq	.L621(%rip), %rdx
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L621:
	.long	.L620-.L621
	.long	.L626-.L621
	.long	.L625-.L621
	.long	.L624-.L621
	.long	.L623-.L621
	.long	.L622-.L621
	.long	.L701-.L621
	.long	.L701-.L621
	.long	.L620-.L621
	.text
	.p2align 4,,10
	.p2align 3
.L620:
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	(%rdi), %rdi
	cmpl	%eax, %edx
	jl	.L640
	testl	%eax, %eax
	je	.L682
	addl	%eax, %eax
	movslq	%eax, %rsi
.L641:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L640:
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
.L701:
	.cfi_restore_state
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
.L619:
	leaq	.LC70(%rip), %rdi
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
.L626:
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
	jl	.L632
	testl	%eax, %eax
	jne	.L707
	movl	$256, %esi
	movl	$256, %eax
.L633:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L632:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$2, (%rdi,%rdx)
	movl	24(%rbx), %eax
	movq	16(%rbp), %r14
	movq	16(%rbx), %r12
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L634
	movq	%r13, 32(%rsp)
	xorl	%ebp, %ebp
	.cfi_offset 13, -32
	movl	%eax, %r13d
	jmp	.L637
	.p2align 4,,10
	.p2align 3
.L635:
	addq	$1, %rbp
	cmpq	%rbp, %r13
	je	.L708
.L637:
	movq	(%r12,%rbp,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L635
	movq	32(%rsp), %r13
	.cfi_restore 13
	movslq	%ebp, %rsi
.L636:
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
.L625:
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
	jle	.L709
	movq	16(%rsi), %r14
	movl	%eax, %r12d
	xorl	%ebp, %ebp
	jmp	.L644
	.p2align 4,,10
	.p2align 3
.L642:
	addq	$1, %rbp
	cmpq	%rbp, %r12
	je	.L710
.L644:
	movq	0(%r13,%rbp,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L642
	movslq	%ebp, %rbp
.L643:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L648
	testl	%eax, %eax
	jne	.L711
	movl	$256, %esi
	movl	$256, %eax
.L649:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L648:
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
.L623:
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
	ja	.L650
	movzbl	%al, %eax
	leaq	CSWTCH.330(%rip), %rdx
	movzbl	(%rdx,%rax), %ebp
.L650:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L651
	testl	%eax, %eax
	jne	.L712
	movl	$256, %esi
	movl	$256, %eax
.L652:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L651:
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
.L622:
	.cfi_restore_state
	movq	48(%rsi), %rsi
	call	compile_expr
	movq	56(%rbp), %rsi
	movq	%rbx, %rdi
	call	compile_expr
	movzbl	64(%rbp), %eax
	subl	$33, %eax
	cmpb	$43, %al
	ja	.L654
	leaq	.L656(%rip), %rdx
	movzbl	%al, %eax
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L656:
	.long	.L661-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L660-.L656
	.long	.L659-.L656
	.long	.L658-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L657-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L654-.L656
	.long	.L655-.L656
	.text
	.p2align 4,,10
	.p2align 3
.L624:
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
	movq	24(%rsi), %r12
	leaq	.LC33(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L674
	cmpl	$1, 40(%rbp)
	je	.L713
.L674:
	leaq	.LC50(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L619
	cmpl	$2, 40(%rbp)
	jne	.L619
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
	jl	.L677
	testl	%eax, %eax
	je	.L693
	addl	%eax, %eax
	movslq	%eax, %rsi
.L678:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L677:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$8, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
.L618:
	movq	8(%rsp), %rbx
	.cfi_restore 3
	movq	16(%rsp), %rbp
	.cfi_restore 6
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L708:
	.cfi_def_cfa_offset 64
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	32(%rsp), %r13
	.cfi_restore 13
.L634:
	movl	28(%rbx), %eax
	cmpl	%eax, %r15d
	jl	.L638
	testl	%eax, %eax
	je	.L681
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$3, %rsi
.L639:
	movl	%eax, 28(%rbx)
	movq	%r12, %rdi
	call	realloc@PLT
	movl	24(%rbx), %r15d
	movq	%rax, 16(%rbx)
	movq	%rax, %r12
.L638:
	movslq	%r15d, %rsi
	leal	1(%r15), %eax
	movq	%r14, (%r12,%rsi,8)
	movl	%eax, 24(%rbx)
	jmp	.L636
	.p2align 4,,10
	.p2align 3
.L682:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L641
	.p2align 4,,10
	.p2align 3
.L693:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L678
	.p2align 4,,10
	.p2align 3
.L710:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$63, %r15d
	jg	.L714
.L646:
	movslq	%r15d, %rbp
	leal	1(%r15), %r12d
	movq	%r14, 0(%r13,%rbp,8)
	movl	%r12d, 40(%rbx)
	jmp	.L643
.L654:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC69(%rip), %rdi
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
.L707:
	.cfi_restore 13
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L633
	.p2align 4,,10
	.p2align 3
.L712:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L652
	.p2align 4,,10
	.p2align 3
.L711:
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L649
	.p2align 4,,10
	.p2align 3
.L713:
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
	jl	.L675
	testl	%eax, %eax
	je	.L692
	addl	%eax, %eax
	movslq	%eax, %rsi
.L676:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L675:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$7, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
	jmp	.L618
.L655:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L670
	testl	%eax, %eax
	je	.L690
	addl	%eax, %eax
	movslq	%eax, %rsi
.L671:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L670:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$15, (%rdi,%rdx)
	jmp	.L618
.L661:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L664
	testl	%eax, %eax
	je	.L687
	addl	%eax, %eax
	movslq	%eax, %rsi
.L665:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L664:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$12, (%rdi,%rdx)
	jmp	.L618
.L657:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L672
	testl	%eax, %eax
	je	.L691
	addl	%eax, %eax
	movslq	%eax, %rsi
.L673:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L672:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$16, (%rdi,%rdx)
	jmp	.L618
.L658:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L668
	testl	%eax, %eax
	je	.L689
	addl	%eax, %eax
	movslq	%eax, %rsi
.L669:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L668:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$14, (%rdi,%rdx)
	jmp	.L618
.L659:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L662
	testl	%eax, %eax
	je	.L686
	addl	%eax, %eax
	movslq	%eax, %rsi
.L663:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L662:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$11, (%rdi,%rdx)
	jmp	.L618
.L660:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L666
	testl	%eax, %eax
	je	.L688
	addl	%eax, %eax
	movslq	%eax, %rsi
.L667:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L666:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$13, (%rdi,%rdx)
	jmp	.L618
	.p2align 4,,10
	.p2align 3
.L681:
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	$256, %esi
	movl	$32, %eax
	jmp	.L639
.L709:
	.cfi_offset 13, -32
	testq	%r13, %r13
	jne	.L702
	movl	$8, %esi
	movl	$64, %edi
	call	calloc@PLT
	movq	%rax, 32(%rbx)
	movq	%rax, %r13
.L702:
	movq	16(%rbp), %r14
	jmp	.L646
.L687:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L665
.L691:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L673
.L689:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L669
.L686:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L663
.L688:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L667
.L690:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L671
.L692:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L676
.L714:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	.LC68(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE82:
	.size	compile_expr, .-compile_expr
	.section	.rodata.str1.1
.LC71:
	.string	"locals"
	.section	.rodata.str1.8
	.align 8
.LC72:
	.string	"compile: stmt kind %d use eval"
	.text
	.p2align 4
	.type	compile_stmts, @function
compile_stmts:
.LFB84:
	.cfi_startproc
	testl	%edx, %edx
	jle	.L799
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movl	%edx, %edx
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	salq	$7, %rdx
	leaq	.L719(%rip), %r14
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
.L770:
	movl	0(%rbp), %esi
	cmpl	$5, %esi
	ja	.L717
	movslq	(%r14,%rsi,4), %rax
	addq	%r14, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L719:
	.long	.L721-.L719
	.long	.L722-.L719
	.long	.L722-.L719
	.long	.L721-.L719
	.long	.L720-.L719
	.long	.L718-.L719
	.text
	.p2align 4,,10
	.p2align 3
.L722:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movq	8(%rbp), %rax
	movq	32(%r13), %r15
	movq	%rax, 8(%rsp)
	movl	40(%r13), %eax
	movl	%eax, 28(%rsp)
	testl	%eax, %eax
	jle	.L723
	movl	%eax, %ebx
	xorl	%r12d, %r12d
	jmp	.L726
	.p2align 4,,10
	.p2align 3
.L724:
	addq	$1, %r12
	cmpq	%r12, %rbx
	je	.L803
.L726:
	movq	(%r15,%r12,8), %rdi
	movq	8(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L724
	movslq	%r12d, %rbx
.L725:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L731
	testl	%eax, %eax
	je	.L771
	addl	%eax, %eax
	movslq	%eax, %rsi
.L732:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L731:
	leal	1(%rdx), %eax
	xorl	%r12d, %r12d
	movl	%eax, 8(%r13)
	movb	$18, (%rdi,%rdx)
	jmp	.L735
	.p2align 4,,10
	.p2align 3
.L804:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L734:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L733:
	leal	1(%rdx), %eax
	addl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	%r15b, (%rdi,%rdx)
	cmpl	$64, %r12d
	je	.L736
.L735:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	%rbx, %r15
	movl	%r12d, %ecx
	movq	0(%r13), %rdi
	sarq	%cl, %r15
	cmpl	%eax, %edx
	jl	.L733
	testl	%eax, %eax
	jne	.L804
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L734
	.p2align 4,,10
	.p2align 3
.L721:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movl	0(%rbp), %edx
	testl	%edx, %edx
	jne	.L736
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	jne	.L805
.L737:
	movq	24(%rax), %rdi
	leaq	.LC33(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L806
	.p2align 4
	.p2align 3
.L736:
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L770
.L813:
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
.L718:
	.cfi_restore_state
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	movslq	8(%r13), %r15
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L756
	testl	%eax, %eax
	je	.L779
	addl	%eax, %eax
	movslq	%eax, %rsi
.L757:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L756:
	leal	1(%rdx), %eax
	movl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L761
	.p2align 4,,10
	.p2align 3
.L807:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L759:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L758:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %r12d
	je	.L760
	movslq	8(%r13), %rdx
.L761:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L758
	testl	%eax, %eax
	jne	.L807
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L759
	.p2align 4,,10
	.p2align 3
.L720:
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L742
	testl	%eax, %eax
	je	.L775
	addl	%eax, %eax
	movslq	%eax, %rsi
.L743:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L742:
	leal	1(%rdx), %eax
	movl	$8, %ebx
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movslq	%r12d, %rdx
	jmp	.L747
	.p2align 4,,10
	.p2align 3
.L808:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L745:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L744:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %ebx
	je	.L746
	movslq	8(%r13), %rdx
.L747:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L744
	testl	%eax, %eax
	jne	.L808
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L745
	.p2align 4,,10
	.p2align 3
.L803:
	cmpl	$63, 28(%rsp)
	jg	.L809
.L728:
	movslq	28(%rsp), %rbx
	movq	8(%rsp), %rcx
	movq	%rcx, (%r15,%rbx,8)
	leal	1(%rbx), %r15d
	movl	%r15d, 40(%r13)
	jmp	.L725
	.p2align 4,,10
	.p2align 3
.L746:
	movl	40(%rbp), %edx
	movq	32(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L810
.L748:
	leal	1(%rdx), %eax
	movl	$8, %r15d
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L752
	.p2align 4,,10
	.p2align 3
.L812:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L751:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L750:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	movslq	8(%r13), %rdx
	subl	$1, %r15d
	je	.L811
.L752:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L750
	testl	%eax, %eax
	jne	.L812
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L751
	.p2align 4,,10
	.p2align 3
.L810:
	testl	%eax, %eax
	je	.L777
	addl	%eax, %eax
	movslq	%eax, %rsi
.L749:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L748
	.p2align 4,,10
	.p2align 3
.L811:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L753:
	movq	0(%r13), %rax
	movq	%rdx, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L753
	movq	48(%rbp), %rsi
	testq	%rsi, %rsi
	je	.L754
	movl	56(%rbp), %edx
	movq	%r13, %rdi
	call	compile_stmts
.L754:
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L755:
	movl	%r15d, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdx
	addl	$8, %r15d
	sarq	%cl, %rdx
	movb	%dl, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %r15d
	jne	.L755
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L770
	jmp	.L813
	.p2align 4,,10
	.p2align 3
.L760:
	movl	72(%rbp), %edx
	movq	64(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L814
.L762:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movl	$8, %edx
	movslq	%r12d, %rax
	jmp	.L767
	.p2align 4,,10
	.p2align 3
.L815:
	addl	%ecx, %ecx
	movslq	%ecx, %rsi
.L765:
	movl	%ecx, 12(%r13)
	movl	%edx, 8(%rsp)
	call	realloc@PLT
	movl	8(%rsp), %edx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	movslq	8(%r13), %rax
.L764:
	leal	1(%rax), %ecx
	movl	%ecx, 8(%r13)
	movb	$0, (%rdi,%rax)
	subl	$1, %edx
	je	.L766
	movslq	8(%r13), %rax
.L767:
	movl	12(%r13), %ecx
	movq	0(%r13), %rdi
	cmpl	%eax, %ecx
	jg	.L764
	testl	%ecx, %ecx
	jne	.L815
	movl	$256, %esi
	movl	$256, %ecx
	jmp	.L765
	.p2align 4,,10
	.p2align 3
.L814:
	testl	%eax, %eax
	je	.L781
	addl	%eax, %eax
	movslq	%eax, %rsi
.L763:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L762
	.p2align 4,,10
	.p2align 3
.L766:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L768:
	movq	0(%r13), %rax
	movq	%r15, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L768
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L769:
	movl	%edx, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdi
	addl	$8, %edx
	sarq	%cl, %rdi
	movb	%dil, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %edx
	jne	.L769
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L770
	jmp	.L813
	.p2align 4,,10
	.p2align 3
.L781:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L763
	.p2align 4,,10
	.p2align 3
.L777:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L749
	.p2align 4,,10
	.p2align 3
.L779:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L757
	.p2align 4,,10
	.p2align 3
.L771:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L732
	.p2align 4,,10
	.p2align 3
.L775:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L743
	.p2align 4,,10
	.p2align 3
.L805:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L738
	testl	%eax, %eax
	jne	.L816
	movl	$256, %esi
	movl	$256, %eax
.L739:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L738:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	movl	0(%rbp), %eax
	testl	%eax, %eax
	jne	.L736
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	je	.L737
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L770
	jmp	.L813
.L806:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L740
	testl	%eax, %eax
	jne	.L817
	movl	$256, %esi
	movl	$256, %eax
.L741:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L740:
	leal	1(%rdx), %eax
	subq	$-128, %rbp
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	cmpq	16(%rsp), %rbp
	jne	.L770
	jmp	.L813
.L816:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L739
.L799:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	ret
.L723:
	.cfi_def_cfa_offset 96
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	testq	%r15, %r15
	jne	.L728
	movl	$8, %esi
	movl	$64, %edi
	call	calloc@PLT
	movq	%rax, 32(%r13)
	movq	%rax, %r15
	jmp	.L728
.L817:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L741
.L717:
	leaq	.LC72(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L809:
	leaq	.LC71(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE84:
	.size	compile_stmts, .-compile_stmts
	.section	.rodata.str1.1
.LC73:
	.string	"line %d: ident"
.LC74:
	.string	"Unit"
.LC75:
	.string	"Int"
.LC76:
	.string	"Str"
.LC77:
	.string	"Bool"
.LC78:
	.string	"Float"
.LC79:
	.string	"List"
.LC80:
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
	jne	.L861
	movq	8(%rax), %rbx
	leal	1(%r13), %eax
	movl	%eax, tp(%rip)
	movzbl	(%rbx), %r15d
	cmpl	$85, %r15d
	jne	.L821
	cmpb	$0, 1(%rbx)
	jne	.L821
.L823:
	xorl	%r12d, %r12d
.L818:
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
.L821:
	.cfi_restore_state
	leaq	.LC74(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L823
	cmpl	$73, %r15d
	jne	.L825
	cmpb	$0, 1(%rbx)
	je	.L818
.L825:
	leaq	.LC75(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L818
	cmpl	$83, %r15d
	jne	.L828
	cmpb	$0, 1(%rbx)
	je	.L829
.L828:
	leaq	.LC76(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L829
	cmpl	$66, %r15d
	jne	.L831
	cmpb	$0, 1(%rbx)
	je	.L832
.L831:
	leaq	.LC77(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L832
	cmpl	$70, %r15d
	jne	.L834
	cmpb	$0, 1(%rbx)
	jne	.L834
.L835:
	movl	$4, %r12d
	jmp	.L818
	.p2align 4,,10
	.p2align 3
.L834:
	leaq	.LC78(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L835
	cmpl	$76, %r15d
	jne	.L841
	cmpb	$0, 1(%rbx)
	je	.L837
.L841:
	leaq	.LC79(%rip), %rsi
	movq	%rbx, %rdi
	movl	$6, %r12d
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L818
.L837:
	cmpl	$8, 32(%r14,%rbp)
	je	.L862
.L838:
	movl	$5, %r12d
	jmp	.L818
	.p2align 4,,10
	.p2align 3
.L829:
	movl	$2, %r12d
	jmp	.L818
	.p2align 4,,10
	.p2align 3
.L832:
	movl	$3, %r12d
	jmp	.L818
.L862:
	addl	$2, %r13d
	movl	%r13d, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %r14
	movl	(%r14), %ecx
	cmpl	$9, %ecx
	jne	.L863
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L838
.L861:
	movl	24(%rax), %esi
	leaq	.LC73(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L863:
	movl	24(%r14), %esi
	movl	$9, %edx
	leaq	.LC80(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE45:
	.size	parse_ty, .-parse_ty
	.section	.rodata.str1.1
.LC83:
	.string	"true"
.LC85:
	.string	"false"
.LC87:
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
	je	.L865
	cmpl	$3, %ecx
	je	.L899
	leaq	.LC83(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L900
	leaq	.LC85(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L901
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	leaq	0(%rbp,%rdx), %rsi
	movl	(%rsi), %eax
	cmpl	$8, %eax
	je	.L902
	cmpl	$1, %eax
	je	.L903
	cmpl	$4, %eax
	je	.L904
	movl	24(%rsi), %esi
	leaq	.LC87(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L900:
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
.L864:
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
.L865:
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
	jmp	.L864
	.p2align 4,,10
	.p2align 3
.L899:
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
	jmp	.L864
	.p2align 4,,10
	.p2align 3
.L901:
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
	jmp	.L864
	.p2align 4,,10
	.p2align 3
.L902:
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
	je	.L905
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	movl	$32, %esi
	.cfi_offset 14, -24
	movl	$4, %r14d
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	xorl	%r15d, %r15d
.L872:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L878:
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
	je	.L906
	cmpl	$9, %edx
	jne	.L907
	leal	1(%r15), %edx
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	%rdx, %rbp
	salq	$3, %rdx
.L873:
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
	jmp	.L864
	.p2align 4,,10
	.p2align 3
.L903:
	movl	32(%rbp,%rdx), %eax
	leal	1(%rcx), %ebx
	movq	8(%rsi), %r12
	movl	%ebx, tp(%rip)
	cmpl	$13, %eax
	je	.L908
.L880:
	cmpl	$4, %eax
	je	.L909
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
	jmp	.L864
	.p2align 4,,10
	.p2align 3
.L904:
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
	jne	.L910
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L864
	.p2align 4,,10
	.p2align 3
.L905:
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L873
	.p2align 4,,10
	.p2align 3
.L908:
	movq	%r14, 40(%rsp)
	leaq	64(%rbp,%rdx), %r8
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L882:
	cmpl	$1, (%r8)
	jne	.L911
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
	je	.L882
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L880
	.p2align 4,,10
	.p2align 3
.L909:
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
	je	.L912
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	.cfi_offset 14, -24
	xorl	%r14d, %r14d
	movl	$32, %esi
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	movl	$4, %r15d
.L884:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L888:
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
	je	.L913
	cmpl	$5, %ecx
	jne	.L914
	leal	1(%r14), %ebp
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %rcx
	salq	$3, %rbp
.L885:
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
	jmp	.L864
	.p2align 4,,10
	.p2align 3
.L906:
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	1(%r15), %rax
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	movq	%rax, %r15
	cmpl	%eax, %r14d
	jg	.L878
	leal	(%r14,%r14), %esi
	movl	%esi, %r14d
	salq	$3, %rsi
	jmp	.L872
	.p2align 4,,10
	.p2align 3
.L913:
	leaq	1(%r14), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, %r14
	cmpl	%eax, %r15d
	jg	.L888
	leal	(%r15,%r15), %esi
	movl	%esi, %r15d
	salq	$3, %rsi
	jmp	.L884
.L912:
	.cfi_restore 14
	.cfi_restore 15
	xorl	%ebp, %ebp
	xorl	%ecx, %ecx
	xorl	%r12d, %r12d
	jmp	.L885
.L910:
	movl	24(%rbp), %esi
	movl	$5, %edx
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	leaq	.LC80(%rip), %rdi
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L911:
	movl	24(%r8), %esi
	leal	1(%rbx), %edx
	leaq	.LC73(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, tp(%rip)
	call	die
.L907:
	movl	24(%rax), %esi
	movl	%edx, %ecx
	leaq	.LC80(%rip), %rdi
	xorl	%eax, %eax
	movl	$9, %edx
	call	die
.L914:
	movl	24(%rax), %eax
	movl	$5, %edx
	leaq	.LC80(%rip), %rdi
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
	jmp	.L916
	.p2align 4,,10
	.p2align 3
.L922:
	cmpl	$33, %edx
	jne	.L921
	movl	$47, %r13d
.L917:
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
.L916:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$32, %edx
	jne	.L922
	movl	$42, %r13d
	jmp	.L917
	.p2align 4,,10
	.p2align 3
.L921:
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
	jmp	.L924
	.p2align 4,,10
	.p2align 3
.L930:
	cmpl	$31, %edx
	jne	.L929
	movl	$45, %r13d
.L925:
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
.L924:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$30, %edx
	jne	.L930
	movl	$43, %r13d
	jmp	.L925
	.p2align 4,,10
	.p2align 3
.L929:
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
	je	.L934
	cmpl	$24, %eax
	je	.L935
	cmpl	$21, %eax
	je	.L936
	cmpl	$20, %eax
	je	.L937
	cmpl	$25, %eax
	je	.L938
	movq	%rbp, %rbx
	movl	$71, %r12d
	cmpl	$26, %eax
	je	.L932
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
.L934:
	.cfi_restore_state
	movl	$61, %r12d
.L932:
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
.L936:
	.cfi_restore_state
	movl	$60, %r12d
	jmp	.L932
	.p2align 4,,10
	.p2align 3
.L935:
	movl	$33, %r12d
	jmp	.L932
	.p2align 4,,10
	.p2align 3
.L937:
	movl	$62, %r12d
	jmp	.L932
	.p2align 4,,10
	.p2align 3
.L938:
	movl	$76, %r12d
	jmp	.L932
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
	je	.L942
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L942:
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
	je	.L942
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
	je	.L948
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L948:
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
	je	.L948
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE52:
	.size	parse_or, .-parse_or
	.section	.rodata.str1.1
.LC89:
	.string	"return"
.LC90:
	.string	"while"
.LC91:
	.string	"if"
.LC92:
	.string	"else"
.LC93:
	.string	"match"
.LC94:
	.string	"line %d: match pat"
.LC95:
	.string	"=>"
.LC96:
	.string	"line %d: match arm >"
.LC97:
	.string	"for"
.LC98:
	.string	"in"
.LC99:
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
	leaq	.LC89(%rip), %rdi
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
	jne	.L954
	movslq	tp(%rip), %rdx
	movq	%rbp, 384(%rsp)
	.cfi_offset 6, -48
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$17, %edx
	je	.L955
	cmpl	$14, %edx
	je	.L1030
	leaq	.LC90(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L959
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$16, 0(%rbp,%rdx)
	je	.L1031
	leaq	.LC91(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L966
	movslq	%eax, %rdx
	movq	%r12, 392(%rsp)
	salq	$5, %rdx
	cmpl	$15, 0(%rbp,%rdx)
	.cfi_offset 12, -40
	je	.L1032
	leaq	.LC93(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L977
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L976:
	call	parse_or
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$6, %ecx
	jne	.L1033
	leaq	32(%rbp,%rax), %rsi
	addl	$1, %edx
	xorl	%r12d, %r12d
	movl	(%rsi), %eax
	movl	%edx, tp(%rip)
	cmpl	$7, %eax
	je	.L1034
	movl	$0, 48(%rsp)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
.L979:
	testl	%eax, %eax
	je	.L1035
	cmpl	$2, %eax
	je	.L1036
	cmpl	$1, %eax
	jne	.L983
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
	jne	.L1029
	movq	8(%rsi), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, 16(%rcx)
.L982:
	movslq	%edx, %rax
	salq	$5, %rax
	movl	0(%rbp,%rax), %eax
	cmpl	$20, %eax
	je	.L1025
	cmpl	$29, %eax
	je	.L1025
	leaq	.LC95(%rip), %rdi
	movq	%rcx, (%rsp)
	call	match_id
	movl	tp(%rip), %edx
	movq	(%rsp), %rcx
	testb	%al, %al
	jne	.L987
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	je	.L1025
	movl	24(%rax), %esi
	leaq	.LC96(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L955:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movl	%eax, tp(%rip)
.L954:
	call	parse_or
	movl	$3, 96(%rsp)
	movq	%rax, 112(%rsp)
.L958:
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
	jne	.L1037
	movq	%rbx, %rax
	movq	376(%rsp), %rbx
	addq	$424, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1030:
	.cfi_def_cfa_offset 432
	.cfi_offset 6, -48
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L959:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1038
	call	parse_or
.L964:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$5, 96(%rsp)
	call	parse_block_into
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L958
	.p2align 4,,10
	.p2align 3
.L1038:
	.cfi_restore_state
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1026
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1039
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L964
	.p2align 4,,10
	.p2align 3
.L1031:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L966:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1040
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
	call	parse_or
.L971:
	leaq	136(%rsp), %rsi
	leaq	128(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$4, 96(%rsp)
	call	parse_block_into
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$11, 0(%rbp,%rax)
	je	.L1041
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	leaq	.LC92(%rip), %rdi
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
	je	.L974
.L973:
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
.L974:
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
	jmp	.L958
	.p2align 4,,10
	.p2align 3
.L1025:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
.L987:
	movslq	%edx, %rdx
	movq	%rcx, (%rsp)
	salq	$5, %rdx
	cmpl	$6, 0(%rbp,%rdx)
	je	.L1042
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
.L990:
	movl	48(%rsp), %eax
	cmpl	%r12d, %eax
	jg	.L991
	testl	%eax, %eax
	je	.L1014
	addl	%eax, %eax
	movl	%eax, 48(%rsp)
	cltq
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, (%rsp)
.L992:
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
.L991:
	movslq	tp(%rip), %rsi
	movq	%rdx, (%r14,%r12,8)
	movq	%rcx, (%r15,%r12,8)
	movq	%rsi, %rdx
	salq	$5, %rsi
	movl	%r8d, 0(%r13,%r12,4)
	addq	%rbp, %rsi
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	.L993
	addq	$1, %r12
	jmp	.L979
	.p2align 4,,10
	.p2align 3
.L1042:
	leaq	92(%rsp), %rsi
	leaq	224(%rsp), %rdi
	call	parse_block_into
	movl	92(%rsp), %r8d
	movq	(%rsp), %rcx
	movq	224(%rsp), %rdx
	jmp	.L990
	.p2align 4,,10
	.p2align 3
.L977:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	cmpl	$18, 0(%rbp,%rdx)
	je	.L1043
	leaq	.LC97(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L998
	movl	tp(%rip), %eax
.L997:
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	0(%rbp,%rcx), %rsi
	movl	(%rsi), %edi
	cmpl	$1, -32(%rbp,%rcx)
	je	.L1044
	cmpl	$1, %edi
	jne	.L1045
	leaq	32(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$19, %ecx
	jne	.L1046
	addl	$2, %eax
	movq	8(%rsi), %r12
	movl	%eax, tp(%rip)
	call	parse_or
.L1003:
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
	jmp	.L958
	.p2align 4,,10
	.p2align 3
.L1036:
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
	jmp	.L982
	.p2align 4,,10
	.p2align 3
.L1040:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1026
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
	jne	.L1028
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L971
	.p2align 4,,10
	.p2align 3
.L1014:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	$16, (%rsp)
	movl	$32, %esi
	movl	$4, 48(%rsp)
	jmp	.L992
	.p2align 4,,10
	.p2align 3
.L998:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC99(%rip), %rdi
	call	match_id
	movl	%eax, %esi
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rcx
	movl	(%rcx), %r12d
	testb	%sil, %sil
	jne	.L1047
	cmpl	$1, %r12d
	jne	.L1009
	movl	32(%rbp,%rax), %eax
	leal	-27(%rax), %esi
	cmpl	$1, %esi
	jbe	.L1048
.L1009:
	call	parse_or
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rax, 112(%rsp)
	jmp	.L958
	.p2align 4,,10
	.p2align 3
.L1032:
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
	jmp	.L976
	.p2align 4,,10
	.p2align 3
.L1041:
	.cfi_restore_state
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L973
	.p2align 4,,10
	.p2align 3
.L993:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	1(%r12), %eax
	movq	%rax, %r9
	leaq	0(,%rax,8), %rbp
	leaq	0(,%rax,4), %r12
.L980:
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
	jmp	.L958
	.p2align 4,,10
	.p2align 3
.L1043:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L997
	.p2align 4,,10
	.p2align 3
.L1044:
	cmpl	$4, %edi
	jne	.L1049
	leaq	32(%rbp,%rcx), %rdx
	cmpl	$1, (%rdx)
	jne	.L1050
	addl	$2, %eax
	leaq	.LC98(%rip), %rdi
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
	jne	.L1028
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1003
.L1034:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	xorl	%r9d, %r9d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L980
.L1047:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	cmpl	$1, %r12d
	jne	.L1051
	leaq	32(%rbp,%rax), %rsi
	movl	(%rsi), %eax
	cmpl	$27, %eax
	jne	.L1052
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
	jmp	.L958
.L1048:
	.cfi_restore_state
	movq	8(%rcx), %rbp
	addl	$2, %edx
	cmpl	$28, %eax
	je	.L1011
	movl	$2, %r12d
.L1011:
	movl	%edx, tp(%rip)
	call	parse_or
	movl	%r12d, 96(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rbp, 104(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L958
.L1037:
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
.L1026:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	movl	$4, %edx
	leaq	.LC80(%rip), %rdi
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1045:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1029:
	movl	24(%rsi), %esi
	leaq	.LC73(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1039:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
.L1028:
	movl	24(%rdx), %eax
	movl	%esi, %ecx
	movl	$5, %edx
	leaq	.LC80(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L983:
	movl	24(%rsi), %esi
	leaq	.LC94(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1035:
	movl	24(%rsi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC80(%rip), %rdi
	call	die
.L1052:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %edx
	movl	24(%rsi), %esi
	movl	%eax, %ecx
	leaq	.LC80(%rip), %rdi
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
.L1051:
	.cfi_restore_state
	movl	24(%rcx), %esi
	leaq	.LC73(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1050:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC73(%rip), %rdi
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
.L1049:
	.cfi_restore_state
	movl	24(%rsi), %esi
	movl	%edi, %ecx
	movl	$4, %edx
	xorl	%eax, %eax
	leaq	.LC80(%rip), %rdi
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1046:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC80(%rip), %rdi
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
.L1033:
	movl	24(%rsi), %esi
	movl	$6, %edx
	leaq	.LC80(%rip), %rdi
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
	jne	.L1070
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	movl	(%rdi), %eax
	movl	%esi, tp(%rip)
	xorl	%ebx, %ebx
	cmpl	$7, %eax
	je	.L1056
	movq	%r14, 72(%rsp)
	testl	%eax, %eax
	.cfi_offset 14, -24
	je	.L1059
	xorl	%ebx, %ebx
	movl	$1024, %esi
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	movq	%rbx, %rdi
	movl	$8, %ebp
	call	realloc@PLT
	movq	%rax, %rbx
.L1061:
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
	je	.L1071
	cmpl	$7, %ecx
	je	.L1058
.L1072:
	testl	%ecx, %ecx
	je	.L1059
	addq	$1, %r14
	movl	%r14d, %r13d
	cmpl	%r14d, %ebp
	jg	.L1061
	leal	(%rbp,%rbp), %esi
	movq	%rbx, %rdi
	movq	%rsi, %rbp
	salq	$7, %rsi
	call	realloc@PLT
	movq	%rax, %rbx
	jmp	.L1061
	.p2align 4,,10
	.p2align 3
.L1071:
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	movl	(%rdi), %ecx
	movl	%esi, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1072
.L1058:
	leal	1(%r13), %ebp
	movq	72(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %r13
	salq	$7, %rbp
.L1056:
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
	jne	.L1073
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
.L1070:
	.cfi_restore_state
	movl	24(%rdx), %esi
	leaq	.LC80(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	movq	%r14, 72(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L1073:
	.cfi_restore_state
	movq	%r14, 72(%rsp)
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L1059:
	movl	24(%rdi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC80(%rip), %rdi
	call	die
	.cfi_endproc
.LFE55:
	.size	parse_block_into, .-parse_block_into
	.section	.rodata.str1.1
.LC100:
	.string	"net"
.LC101:
	.string	"post"
.LC102:
	.string	"fuel"
.LC103:
	.string	"fuel int"
.LC104:
	.string	"line %d: bad contract"
.LC105:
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
	jne	.L1083
	movq	8(%rcx), %rcx
	leal	1(%rax), %esi
	movl	%esi, tp(%rip)
	leaq	32(%r13,%rdx), %rsi
	movq	%rcx, 72(%rsp)
	movl	(%rsi), %ecx
	cmpl	$4, %ecx
	jne	.L1130
	leaq	64(%r13,%rdx), %rcx
	addl	$2, %eax
	movl	(%rcx), %edx
	movl	%eax, tp(%rip)
	cmpl	$5, %edx
	je	.L1112
	cmpl	$1, %edx
	jne	.L1083
	xorl	%r14d, %r14d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1078:
	leal	1(%rax), %edi
	movslq	%edi, %rdx
	salq	$5, %rdx
	addq	%r13, %rdx
	movl	(%rdx), %esi
	cmpl	$11, %esi
	jne	.L1131
	addl	$2, %eax
	movq	8(%rcx), %r12
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %r15d
	cmpl	%r14d, %ebp
	jg	.L1080
	testl	%ebp, %ebp
	je	.L1114
	leal	(%rbp,%rbp), %esi
	movq	%rsi, %rbp
	salq	$4, %rsi
.L1081:
	movq	%rbx, %rdi
	call	realloc@PLT
	movq	%rax, %rbx
.L1080:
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
	je	.L1132
	cmpl	$5, %ecx
	jne	.L1133
	leal	1(%r14), %ebp
	movq	%rbp, %r14
	salq	$4, %rbp
.L1077:
	leal	1(%rax), %r12d
	movslq	%r12d, %r15
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	cmpl	$20, %edx
	je	.L1085
	cmpl	$29, %edx
	je	.L1085
	movl	%r12d, tp(%rip)
.L1086:
	subl	$33, %edx
	cmpl	$1, %edx
	jbe	.L1134
.L1087:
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
	je	.L1095
.L1096:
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
	jl	.L1109
	testl	%eax, %eax
	je	.L1115
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$5, %rsi
.L1110:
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
.L1109:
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
	jne	.L1135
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
.L1132:
	.cfi_restore_state
	addl	$1, %eax
	leaq	32(%r13,%rdx), %rcx
	addq	$1, %r14
	movl	%eax, tp(%rip)
	cmpl	$1, (%rcx)
	je	.L1078
.L1083:
	movl	24(%rcx), %esi
	leaq	.LC73(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1114:
	movl	$64, %esi
	movl	$4, %ebp
	jmp	.L1081
	.p2align 4,,10
	.p2align 3
.L1136:
	leaq	.LC101(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1100
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1126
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
	jne	.L1128
	movq	%rdx, 120(%rsp)
	addl	$1, %r12d
.L1099:
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	cmpl	$14, 0(%r13,%rax)
	jne	.L1096
.L1095:
	addl	$1, %r12d
	leaq	.LC105(%rip), %rdi
	movl	%r12d, tp(%rip)
	call	match_id
	testb	%al, %al
	je	.L1136
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1126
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
	jne	.L1128
	movq	%rdx, 112(%rsp)
	addl	$1, %r12d
	jmp	.L1099
	.p2align 4,,10
	.p2align 3
.L1134:
	addl	$1, %r12d
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	leaq	0(%r13,%rax), %r15
	cmpl	$1, (%r15)
	jne	.L1087
	movq	8(%r15), %rdi
	leaq	64(%r13,%rax), %rdx
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	jne	.L1089
	.p2align 4
	.p2align 3
.L1137:
	cmpb	$111, 1(%rdi)
	jne	.L1089
	cmpb	$0, 2(%rdi)
	jne	.L1089
	movb	$1, 104(%rsp)
.L1090:
	movq	%rdx, %r15
	cmpl	$10, -32(%rdx)
	je	.L1093
	addl	$1, %r12d
	subq	$32, %r15
	movl	%r12d, tp(%rip)
	jmp	.L1087
	.p2align 4,,10
	.p2align 3
.L1093:
	addl	$2, %r12d
	addq	$64, %rdx
	movl	%r12d, tp(%rip)
	cmpl	$1, -64(%rdx)
	jne	.L1087
	movq	8(%r15), %rdi
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	je	.L1137
.L1089:
	cmpl	$102, %eax
	jne	.L1092
	cmpb	$115, 1(%rdi)
	jne	.L1092
	cmpb	$0, 2(%rdi)
	jne	.L1092
	movb	$1, 105(%rsp)
	jmp	.L1090
	.p2align 4,,10
	.p2align 3
.L1092:
	leaq	.LC100(%rip), %rsi
	movq	%rdx, 8(%rsp)
	call	strcmp@PLT
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1090
	movb	$1, 106(%rsp)
	jmp	.L1090
	.p2align 4,,10
	.p2align 3
.L1085:
	addl	$2, %eax
	movl	%eax, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %r15
	movl	%eax, 100(%rsp)
	movq	%r15, %r12
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	jmp	.L1086
	.p2align 4,,10
	.p2align 3
.L1112:
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L1077
	.p2align 4,,10
	.p2align 3
.L1115:
	movl	$3072, %esi
	movl	$32, %eax
	jmp	.L1110
	.p2align 4,,10
	.p2align 3
.L1100:
	leaq	.LC102(%rip), %rdi
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	leaq	0(%r13,%rax), %rdx
	testb	%cl, %cl
	je	.L1103
	movl	(%rdx), %ecx
	cmpl	$6, %ecx
	jne	.L1138
	leal	1(%r12), %edx
	movl	%edx, tp(%rip)
	leaq	32(%r13,%rax), %rdx
	cmpl	$2, (%rdx)
	jne	.L1139
	movq	16(%rdx), %rdx
	leaq	64(%r13,%rax), %rax
	movb	$1, 136(%rsp)
	movl	(%rax), %ecx
	movq	%rdx, 128(%rsp)
	leal	2(%r12), %edx
	movl	%edx, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1128
	addl	$3, %r12d
	jmp	.L1099
.L1131:
	movl	24(%rdx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC80(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1133:
	movl	24(%rsi), %esi
	movl	$5, %edx
	leaq	.LC80(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1130:
	movl	24(%rsi), %esi
	movl	$4, %edx
	leaq	.LC80(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1135:
	call	__stack_chk_fail@PLT
.L1126:
	movl	24(%rax), %esi
	movl	$6, %edx
	leaq	.LC80(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1128:
	movl	24(%rax), %esi
	movl	$7, %edx
	leaq	.LC80(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1139:
	leaq	.LC103(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1138:
	movl	24(%rdx), %esi
	leaq	.LC80(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	call	die
.L1103:
	movl	24(%rdx), %esi
	leaq	.LC104(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE56:
	.size	parse_fn, .-parse_fn
	.section	.rodata.str1.1
.LC106:
	.string	""
.LC107:
	.string	"_"
.LC108:
	.string	"m"
.LC109:
	.string	"module"
.LC110:
	.string	"i"
.LC111:
	.string	"import"
.LC112:
	.string	"r"
.LC113:
	.string	"record"
.LC114:
	.string	"e"
.LC115:
	.string	"enum"
.LC116:
	.string	"f"
.LC117:
	.string	"pub"
.LC118:
	.string	"line %d: expected .f"
.LC119:
	.string	"fn"
	.section	.rodata.str1.8
	.align 8
.LC120:
	.string	"line %d: unexpected top-level '%s' tok=%d"
	.text
	.p2align 4
	.type	parse_file_buf.isra.0, @function
parse_file_buf.isra.0:
.LFB109:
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
	leaq	.LC107(%rip), %rax
	leaq	.LC108(%rip), %rdi
	movq	%rax, cur_mod(%rip)
	call	match_id
	movq	toks(%rip), %rbx
	testb	%al, %al
	jne	.L1141
	leaq	.LC109(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1142
.L1141:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1212
.L1143:
	cmpl	$1, %esi
	jne	.L1213
	movq	8(%rcx), %rdx
	addl	$1, %eax
	movl	%eax, tp(%rip)
	movq	%rdx, cur_mod(%rip)
.L1145:
	cltq
	salq	$5, %rax
	movl	(%rbx,%rax), %edx
	testl	%edx, %edx
	je	.L1140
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
	jmp	.L1192
	.p2align 4,,10
	.p2align 3
.L1147:
	leaq	.LC112(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1155
	leaq	.LC113(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1155
	leaq	.LC114(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1168
	leaq	.LC115(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1168
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$13, (%rbx,%rax)
	je	.L1214
	leaq	.LC117(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1215
	leaq	.LC116(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1188
	leaq	.LC119(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1189
.L1188:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1216
.L1190:
	xorl	%edi, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	.p2align 4
	.p2align 3
.L1151:
	movq	toks(%rip), %rbx
	movslq	%r15d, %rax
	salq	$5, %rax
	movl	(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L1217
.L1192:
	leaq	.LC110(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1146
	leaq	.LC111(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1147
.L1146:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1218
.L1148:
	cmpl	$1, %esi
	jne	.L1208
	leal	1(%rax), %esi
	movslq	%esi, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rbx,%rdx)
	je	.L1150
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
.L1154:
	call	import_module
	movl	tp(%rip), %r15d
	jmp	.L1151
	.p2align 4,,10
	.p2align 3
.L1155:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1219
.L1157:
	cmpl	$1, %esi
	jne	.L1208
	leal	1(%rax), %r8d
	movslq	%r8d, %rdx
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rdi
	movl	(%rdi), %esi
	cmpl	$6, %esi
	jne	.L1220
	leaq	32(%rbx,%rdx), %rdx
	movq	8(%rcx), %rdi
	addl	$2, %eax
	movl	(%rdx), %ecx
	movl	%eax, tp(%rip)
	movq	%rdi, 24(%rsp)
	cmpl	$7, %ecx
	je	.L1221
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	jmp	.L1160
	.p2align 4,,10
	.p2align 3
.L1224:
	addl	%r13d, %r13d
	movslq	%r13d, %rax
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, 8(%rsp)
.L1165:
	movq	%r12, %rdi
	movl	%edx, 16(%rsp)
	call	realloc@PLT
	movq	8(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rax, %r12
	call	realloc@PLT
	movl	16(%rsp), %edx
	movq	%rax, %rbp
.L1164:
	movl	%edx, 0(%rbp,%r15,4)
	movslq	tp(%rip), %rdx
	movq	%r14, (%r12,%r15,8)
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbx, %rdx
	movl	(%rdx), %ecx
	cmpl	$7, %ecx
	je	.L1222
	addq	$1, %r15
.L1160:
	testl	%ecx, %ecx
	je	.L1204
	cmpl	$1, %ecx
	jne	.L1210
	leal	1(%rax), %edi
	movslq	%edi, %rcx
	salq	$5, %rcx
	addq	%rbx, %rcx
	movl	(%rcx), %esi
	cmpl	$11, %esi
	jne	.L1223
	addl	$2, %eax
	movq	8(%rdx), %r14
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %edx
	cmpl	%r15d, %r13d
	jg	.L1164
	testl	%r13d, %r13d
	jne	.L1224
	movq	$16, 8(%rsp)
	movl	$32, %esi
	movl	$4, %r13d
	jmp	.L1165
	.p2align 4,,10
	.p2align 3
.L1222:
	leal	1(%r15), %ecx
	leaq	0(,%rcx,4), %rdi
	movq	%rcx, %rbx
	leaq	0(,%rcx,8), %rdx
	movq	%rdi, 8(%rsp)
.L1161:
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
	jmp	.L1151
	.p2align 4,,10
	.p2align 3
.L1168:
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$33, %esi
	je	.L1225
.L1170:
	cmpl	$1, %esi
	jne	.L1210
	leal	1(%rcx), %r8d
	movslq	%r8d, %rsi
	salq	$5, %rsi
	leaq	(%rbx,%rsi), %rdi
	movl	(%rdi), %eax
	cmpl	$6, %eax
	jne	.L1226
	movq	8(%rdx), %rax
	leaq	32(%rbx,%rsi), %rdx
	leal	2(%rcx), %ebp
	movl	%ebp, tp(%rip)
	movq	%rax, 24(%rsp)
	movl	(%rdx), %eax
	cmpl	$7, %eax
	je	.L1227
	leaq	64(%rbx,%rsi), %r13
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	leal	3(%rcx), %r12d
	jmp	.L1178
	.p2align 4,,10
	.p2align 3
.L1229:
	addl	%r15d, %r15d
	movslq	%r15d, %rsi
	salq	$3, %rsi
.L1177:
	movq	%r14, %rdi
	movl	%r8d, 16(%rsp)
	movq	%rdx, 8(%rsp)
	call	realloc@PLT
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdx
	movq	%rax, %r14
.L1176:
	movl	0(%r13), %eax
	movq	%rdx, (%r14,%rbx,8)
	movq	%r13, %rdx
	addq	$1, %rbx
	addq	$32, %r13
	cmpl	$7, %eax
	je	.L1228
.L1178:
	testl	%eax, %eax
	je	.L1204
	cmpl	$1, %eax
	jne	.L1210
	leal	(%r12,%rbx), %ebp
	movq	8(%rdx), %rdx
	movl	%ebx, %r8d
	movl	%ebp, tp(%rip)
	cmpl	%ebx, %r15d
	jg	.L1176
	testl	%r15d, %r15d
	jne	.L1229
	movl	$32, %esi
	movl	$4, %r15d
	jmp	.L1177
	.p2align 4,,10
	.p2align 3
.L1150:
	addl	$3, %eax
	leaq	32(%rbx,%rdx), %rdx
	cltq
.L1153:
	movq	%rdx, %rcx
	cmpl	$1, (%rdx)
	jne	.L1230
	addq	$64, %rdx
	cmpl	$13, 32(%rcx)
	je	.L1194
	movl	%eax, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1154
	.p2align 4,,10
	.p2align 3
.L1218:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1148
	.p2align 4,,10
	.p2align 3
.L1215:
	leaq	.LC119(%rip), %rdi
	call	match_id
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1211
.L1187:
	movl	$1, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	jmp	.L1151
	.p2align 4,,10
	.p2align 3
.L1214:
	addl	$1, %edx
	leaq	.LC116(%rip), %rdi
	movl	%edx, tp(%rip)
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbx, %rax
	testb	%cl, %cl
	je	.L1231
	cmpl	$33, (%rax)
	jne	.L1187
.L1211:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1187
	.p2align 4,,10
	.p2align 3
.L1228:
	leal	1(%r8), %ebx
	movq	%rbx, %r12
	salq	$3, %rbx
.L1174:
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
	jmp	.L1151
	.p2align 4,,10
	.p2align 3
.L1219:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1157
	.p2align 4,,10
	.p2align 3
.L1217:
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
.L1140:
	movq	40(%rsp), %rbx
	addq	$88, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1216:
	.cfi_def_cfa_offset 96
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1190
	.p2align 4,,10
	.p2align 3
.L1225:
	addl	$1, %ecx
	leaq	32(%rbx,%rax), %rdx
	movl	%ecx, tp(%rip)
	movl	(%rdx), %esi
	jmp	.L1170
.L1194:
	addq	$2, %rax
	jmp	.L1153
.L1142:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	tp(%rip), %eax
	jmp	.L1145
.L1221:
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
	jmp	.L1161
.L1227:
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	jmp	.L1174
.L1212:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1143
.L1210:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	24(%rdx), %esi
	leaq	.LC73(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1223:
	movl	24(%rcx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC80(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1204:
	movl	24(%rdx), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC80(%rip), %rdi
	call	die
.L1208:
	movl	24(%rcx), %esi
	leaq	.LC73(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1220:
	movl	24(%rdi), %eax
	movl	%esi, %ecx
	movl	$6, %edx
	leaq	.LC80(%rip), %rdi
	movl	%r8d, tp(%rip)
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1230:
	subl	$1, %eax
	leaq	.LC73(%rip), %rdi
	movl	%eax, tp(%rip)
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	call	die
.L1226:
	movl	24(%rdi), %esi
	movl	%eax, %ecx
	xorl	%eax, %eax
	movl	$6, %edx
	leaq	.LC80(%rip), %rdi
	movl	%r8d, tp(%rip)
	call	die
.L1231:
	movl	24(%rax), %esi
	leaq	.LC118(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1213:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rcx), %esi
	leaq	.LC73(%rip), %rdi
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
.L1189:
	movslq	tp(%rip), %rax
	leaq	.LC106(%rip), %rsi
	leaq	.LC120(%rip), %rdi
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
.LFE109:
	.size	parse_file_buf.isra.0, .-parse_file_buf.isra.0
	.section	.rodata.str1.1
.LC121:
	.string	"main"
.LC122:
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
	leaq	.LC107(%rip), %rax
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
	jle	.L1233
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1234:
	leaq	0(%rbp,%rbp,2), %r12
	salq	$5, %r12
	leaq	(%rbx,%r12), %rdx
	movl	88(%rdx), %esi
	movq	80(%rdx), %rdi
	call	check_stmts
	movq	fns(%rip), %rbx
	leaq	.LC121(%rip), %rsi
	movq	8(%rbx,%r12), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	sete	%al
	addq	$1, %rbp
	orl	%eax, %r13d
	cmpl	%ebp, nfns(%rip)
	jg	.L1234
	testb	%r13b, %r13b
	je	.L1233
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
.L1233:
	.cfi_restore_state
	leaq	.LC122(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE91:
	.size	load_pipeline, .-load_pipeline
	.section	.rodata.str1.1
.LC123:
	.string	"aot: no main"
.LC124:
	.string	"%s.aot.S"
.LC125:
	.string	"w"
.LC126:
	.string	"aot open"
	.section	.rodata.str1.8
	.align 8
.LC127:
	.string	"  .text\n  .globl main\nmain:\n  pushq %%rbp\n  movq %%rsp, %%rbp\n  subq $512, %%rsp\n"
	.align 8
.LC128:
	.string	"  xorl %%eax, %%eax\n  leave\n  ret\n"
	.align 8
.LC129:
	.string	"  .section .rodata\n.Lfmt:\n  .string \"%%lld\\n\"\n"
	.section	.rodata.str1.1
.LC130:
	.string	".LS%d:\n  .string \""
.LC131:
	.string	"\\n"
.LC132:
	.string	"\"\n"
.LC133:
	.string	"cc -O2 -o '%s' '%s'"
.LC134:
	.string	"aot link failed"
.LC135:
	.base64	"YW90ICVzIOKGkiAlcyAoYXNtICVzKQoA"
	.text
	.p2align 4
	.type	aot_build, @function
aot_build:
.LFB99:
	.cfi_startproc
	pushq	%r14
	.cfi_def_cfa_offset 16
	.cfi_offset 14, -16
	pushq	%r13
	.cfi_def_cfa_offset 24
	.cfi_offset 13, -24
	movq	%rdi, %r13
	pushq	%r12
	.cfi_def_cfa_offset 32
	.cfi_offset 12, -32
	pushq	%rbp
	.cfi_def_cfa_offset 40
	.cfi_offset 6, -40
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	subq	$1552, %rsp
	.cfi_def_cfa_offset 1600
	movq	%fs:40, %r12
	movq	%r12, 1544(%rsp)
	movq	%rsi, %r12
	call	load_pipeline
	movl	nfns(%rip), %eax
	testl	%eax, %eax
	jle	.L1239
	movq	fns(%rip), %rbx
	leaq	(%rax,%rax,2), %r14
	xorl	%ebp, %ebp
	salq	$5, %r14
	addq	%rbx, %r14
	.p2align 4
	.p2align 3
.L1241:
	movq	8(%rbx), %rdi
	leaq	.LC121(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbx, %rbp
	addq	$96, %rbx
	cmpq	%r14, %rbx
	jne	.L1241
	testq	%rbp, %rbp
	je	.L1239
	movq	%r12, %rcx
	leaq	.LC124(%rip), %rdx
	movq	%rsp, %rdi
	xorl	%eax, %eax
	movl	$0, AOT_NS(%rip)
	movl	$512, %esi
	movl	$0, AOT_NL(%rip)
	movl	$1, aot_lbl(%rip)
	call	snprintf@PLT
	leaq	.LC125(%rip), %rsi
	movq	%rsp, %rdi
	call	fopen@PLT
	movq	%rax, AF(%rip)
	testq	%rax, %rax
	je	.L1266
	movq	%rax, %rdi
	leaq	.LC127(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	88(%rbp), %esi
	movq	80(%rbp), %rdi
	call	aot_stmts
	movq	AF(%rip), %rdi
	leaq	.LC128(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	leaq	.LC129(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	AOT_NS(%rip), %eax
	testl	%eax, %eax
	jle	.L1244
	xorl	%ebx, %ebx
	leaq	AOT_STRS(%rip), %rbp
	.p2align 4
	.p2align 3
.L1251:
	movq	AF(%rip), %rdi
	movl	%ebx, %edx
	leaq	.LC130(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	0(%rbp,%rbx,8), %r14
	movzbl	(%r14), %eax
	testb	%al, %al
	jne	.L1250
	jmp	.L1245
	.p2align 4,,10
	.p2align 3
.L1248:
	call	fputc@PLT
	movzbl	1(%r14), %eax
	addq	$1, %r14
	testb	%al, %al
	je	.L1245
.L1250:
	cmpb	$92, %al
	je	.L1255
	cmpb	$34, %al
	je	.L1255
.L1246:
	movsbl	(%r14), %edi
	movq	AF(%rip), %rsi
	cmpb	$10, %dil
	jne	.L1248
	movq	%rsi, %rcx
	movl	$2, %edx
	movl	$1, %esi
	addq	$1, %r14
	leaq	.LC131(%rip), %rdi
	call	fwrite@PLT
	movzbl	(%r14), %eax
	testb	%al, %al
	jne	.L1250
	.p2align 4
	.p2align 3
.L1245:
	movq	AF(%rip), %rcx
	movl	$2, %edx
	movl	$1, %esi
	leaq	.LC132(%rip), %rdi
	addq	$1, %rbx
	call	fwrite@PLT
	cmpl	%ebx, AOT_NS(%rip)
	jg	.L1251
.L1244:
	movq	AF(%rip), %rdi
	call	fclose@PLT
	xorl	%eax, %eax
	movq	%rsp, %r8
	movq	%r12, %rcx
	leaq	512(%rsp), %rdi
	leaq	.LC133(%rip), %rdx
	movl	$1024, %esi
	call	snprintf@PLT
	leaq	512(%rsp), %rdi
	call	system@PLT
	testl	%eax, %eax
	jne	.L1267
	movq	stderr(%rip), %rdi
	xorl	%eax, %eax
	movq	%rsp, %r8
	movq	%r12, %rcx
	movq	%r13, %rdx
	leaq	.LC135(%rip), %rsi
	call	fprintf@PLT
	movq	1544(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1268
	addq	$1552, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 48
	popq	%rbx
	.cfi_def_cfa_offset 40
	popq	%rbp
	.cfi_def_cfa_offset 32
	popq	%r12
	.cfi_def_cfa_offset 24
	popq	%r13
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1255:
	.cfi_restore_state
	movq	AF(%rip), %rsi
	movl	$92, %edi
	call	fputc@PLT
	jmp	.L1246
.L1239:
	leaq	.LC123(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1268:
	call	__stack_chk_fail@PLT
.L1267:
	leaq	.LC134(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1266:
	leaq	.LC126(%rip), %rdi
	call	die
	.cfi_endproc
.LFE99:
	.size	aot_build, .-aot_build
	.section	.rodata.str1.1
.LC136:
	.string	"%s/src/lang/%s.lyn"
.LC137:
	.string	"%s/%s.lyn"
.LC138:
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
	leaq	.LC136(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	movq	%rbx, %r8
	call	snprintf@PLT
	leaq	.LC8(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L1280
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	.cfi_offset 6, -48
.L1270:
	movl	nloaded(%rip), %eax
	testl	%eax, %eax
	jle	.L1271
	movq	loaded(%rip), %rbx
	leaq	(%rbx,%rax,8), %rbp
	jmp	.L1273
	.p2align 4,,10
	.p2align 3
.L1281:
	addq	$8, %rbx
	cmpq	%rbp, %rbx
	je	.L1271
.L1273:
	movq	(%rbx), %rdi
	leaq	32(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1281
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L1269
	.p2align 4,,10
	.p2align 3
.L1271:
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
.L1269:
	movq	1064(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1282
	movq	1088(%rsp), %rbp
	.cfi_restore 6
	movq	1080(%rsp), %rbx
	movq	1096(%rsp), %r12
	addq	$1128, %rsp
	.cfi_def_cfa_offset 8
	ret
.L1280:
	.cfi_def_cfa_offset 1136
	call	lyn_root
	movq	%rbx, %r8
	movl	$1024, %esi
	leaq	.LC137(%rip), %rdx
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
	jne	.L1270
	movq	%rbx, %rsi
	leaq	.LC138(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1282:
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
.LC140:
	.string	"unbound %s"
.LC141:
	.string	", "
.LC142:
	.string	"%lld"
.LC143:
	.string	"%s"
.LC144:
	.string	"]"
.LC145:
	.string	"clamp"
.LC146:
	.string	"speak_k_sum"
.LC147:
	.string	"speak_k_r_sum"
.LC148:
	.string	"speak_k_ok"
.LC149:
	.string	"speak_k_ping"
.LC150:
	.string	"speak_k_pong"
.LC151:
	.string	"speak_k_goal"
.LC152:
	.string	"speak_k_step"
.LC153:
	.string	"speak_r_I"
.LC154:
	.string	"speak_r_S"
.LC155:
	.string	"speak_r_U"
.LC156:
	.string	"speak_b_none"
.LC157:
	.string	"join3"
.LC158:
	.string	"read_file path"
.LC159:
	.string	"E_FS: open %s"
.LC160:
	.string	"wb"
.LC161:
	.string	"E_FS: write %s"
	.section	.rodata.str1.8
	.align 8
.LC162:
	.string	"E_NET: http_get not linked in this build"
	.section	.rodata.str1.1
.LC163:
	.string	"h.offer"
.LC164:
	.string	"h.claim"
.LC165:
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
	ja	.L1284
	movl	(%rsi), %eax
	leaq	.L1286(%rip), %rdx
	movq	%rbp, 624(%rsp)
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1286:
	.long	.L1293-.L1286
	.long	.L1292-.L1286
	.long	.L1291-.L1286
	.long	.L1290-.L1286
	.long	.L1289-.L1286
	.long	.L1288-.L1286
	.long	.L1455-.L1286
	.long	.L1287-.L1286
	.long	.L1285-.L1286
	.text
	.p2align 4,,10
	.p2align 3
.L1455:
	movq	624(%rsp), %rbp
	.cfi_restore 6
.L1284:
	movl	$0, (%rbx)
	pxor	%xmm0, %xmm0
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L1283:
	movq	600(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1470
	movq	%rbx, %rax
	movq	616(%rsp), %rbx
	addq	$664, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1285:
	.cfi_def_cfa_offset 672
	.cfi_offset 6, -48
	movslq	8(%rsi), %rax
.L1461:
	movl	$3, (%rbx)
.L1459:
	pxor	%xmm0, %xmm0
	movq	%rax, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$0, 32(%rbx)
	jmp	.L1283
	.p2align 4,,10
	.p2align 3
.L1293:
	.cfi_restore_state
	movl	$1, (%rbx)
	movq	8(%rsi), %rax
	jmp	.L1459
	.p2align 4,,10
	.p2align 3
.L1292:
	movq	16(%rsi), %rax
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1283
	.p2align 4,,10
	.p2align 3
.L1291:
	.cfi_restore_state
	movl	env_n(%rip), %edx
	movq	%r15, 656(%rsp)
	.cfi_offset 15, -16
	movq	16(%rsi), %r15
	movq	%r14, 648(%rsp)
	testl	%edx, %edx
	.cfi_offset 14, -24
	jle	.L1295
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
	jmp	.L1297
	.p2align 4,,10
	.p2align 3
.L1296:
	subq	$48, %rbp
	cmpq	%r14, %rbp
	je	.L1295
.L1297:
	movq	0(%rbp), %rdi
	movq	%r15, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1296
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
	jmp	.L1283
	.p2align 4,,10
	.p2align 3
.L1290:
	.cfi_offset 6, -48
	movq	24(%rsi), %rax
	movq	%r12, 632(%rsp)
	.cfi_offset 12, -40
	movq	32(%rsi), %r12
	leaq	.LC33(%rip), %rsi
	movq	%r15, 656(%rsp)
	movq	%rax, %rdi
	.cfi_offset 15, -16
	movq	%rax, %r15
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1471
	leaq	.LC50(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1472
	leaq	.LC51(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1473
	leaq	.LC52(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1474
	leaq	.LC145(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1475
	leaq	.LC53(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1476
	leaq	.LC60(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1477
	leaq	.LC146(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1478
	leaq	.LC147(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1479
	leaq	.LC148(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1480
	leaq	.LC149(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1481
	leaq	.LC150(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1482
	leaq	.LC151(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1483
	leaq	.LC152(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1484
	leaq	.LC153(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1485
	leaq	.LC154(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1486
	leaq	.LC155(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1487
	leaq	.LC156(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1488
	leaq	.LC157(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1489
	leaq	.LC45(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1490
	leaq	.LC46(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1491
	leaq	.LC48(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1492
	leaq	.LC54(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1374
	leaq	.LC56(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1374
	leaq	.LC55(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1382
	leaq	.LC57(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1382
	leaq	.LC58(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1391
	leaq	.LC59(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1391
	leaq	.LC43(%rip), %rsi
	movq	%r15, %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1493
	movq	%r15, %rdi
	movl	40(%rbp), %r13d
	call	find_fn
	movq	%rax, 8(%rsp)
	testq	%rax, %rax
	je	.L1494
.L1398:
	movslq	%r13d, %rdi
	xorl	%ebp, %ebp
	imulq	$40, %rdi, %rdi
	call	aalloc
	leaq	48(%rsp), %rdx
	movq	%rax, %r8
	jmp	.L1405
.L1406:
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
.L1405:
	cmpl	%ebp, %r13d
	jg	.L1406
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
	jmp	.L1283
	.p2align 4,,10
	.p2align 3
.L1288:
	.cfi_offset 6, -48
	movzbl	64(%rsi), %eax
	movq	48(%rsi), %rsi
	cmpb	$38, %al
	je	.L1495
	cmpb	$124, %al
	je	.L1496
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
	je	.L1497
	movq	248(%rsp), %rcx
	xorl	%edx, %edx
	cmpl	$2, %eax
	je	.L1324
.L1322:
	movq	296(%rsp), %rdx
.L1324:
	leal	-33(%rbp), %eax
	movl	$3, (%rbx)
	cmpb	$43, %al
	ja	.L1326
	leaq	.L1328(%rip), %rsi
	movzbl	%al, %eax
	movslq	(%rsi,%rax,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1328:
	.long	.L1333-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1332-.L1328
	.long	.L1331-.L1328
	.long	.L1330-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1329-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1326-.L1328
	.long	.L1327-.L1328
	.text
	.p2align 4,,10
	.p2align 3
.L1287:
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
	jle	.L1298
	xorl	%edx, %edx
.L1299:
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
	jg	.L1299
.L1298:
	movq	%r15, 24(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movl	$4, (%rbx)
	movq	656(%rsp), %r15
	.cfi_restore 15
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%ecx, 32(%rbx)
	jmp	.L1283
	.p2align 4,,10
	.p2align 3
.L1289:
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
	je	.L1498
	cmpb	$45, %al
	je	.L1499
	cmpb	$42, %al
	je	.L1500
	testq	%rcx, %rcx
	je	.L1301
	movq	%r14, %rax
	cqto
	idivq	%rcx
	movq	%rax, %rcx
.L1301:
	movl	$1, (%rbx)
	movq	%rcx, 8(%rbx)
.L1460:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L1283
	.p2align 4,,10
	.p2align 3
.L1326:
	.cfi_restore_state
	movq	$0, 8(%rbx)
	jmp	.L1460
	.p2align 4,,10
	.p2align 3
.L1497:
	xorl	%ecx, %ecx
	cmpl	$2, %eax
	jne	.L1322
	movq	304(%rsp), %rsi
	movq	256(%rsp), %rdi
	movq	%rcx, 8(%rsp)
	call	strcmp@PLT
	cmpb	$61, %bpl
	movq	8(%rsp), %rcx
	je	.L1501
	xorl	%edx, %edx
	cmpb	$33, %bpl
	jne	.L1324
	movl	$3, (%rbx)
	testl	%eax, %eax
	setne	%al
	.p2align 4
	.p2align 3
.L1464:
	movzbl	%al, %eax
	movq	%rax, 8(%rbx)
	jmp	.L1460
	.p2align 4,,10
	.p2align 3
.L1500:
	imulq	%r14, %rcx
	jmp	.L1301
	.p2align 4,,10
	.p2align 3
.L1474:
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
.L1467:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1283
.L1327:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	cmpq	%rdx, %rcx
	setle	%al
	jmp	.L1464
.L1329:
	cmpq	%rdx, %rcx
	setge	%al
	jmp	.L1464
.L1330:
	cmpq	%rdx, %rcx
	setg	%al
	jmp	.L1464
.L1331:
	cmpq	%rdx, %rcx
.L1466:
	sete	%al
	jmp	.L1464
.L1332:
	cmpq	%rdx, %rcx
	setl	%al
	jmp	.L1464
.L1333:
	cmpq	%rdx, %rcx
	setne	%al
	jmp	.L1464
	.p2align 4,,10
	.p2align 3
.L1496:
	.cfi_restore 14
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1502
	movq	256(%rsp), %rdx
	cmpl	$2, 240(%rsp)
	jne	.L1316
	testq	%rdx, %rdx
	jne	.L1503
.L1316:
	movq	56(%rbp), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1504
	cmpl	$2, 288(%rsp)
	je	.L1505
.L1319:
	xorl	%eax, %eax
	jmp	.L1461
.L1505:
	movq	304(%rsp), %rax
	testq	%rax, %rax
	je	.L1319
.L1320:
	cmpb	$0, (%rax)
	setne	%al
	movzbl	%al, %eax
	jmp	.L1461
	.p2align 4,,10
	.p2align 3
.L1498:
	.cfi_offset 14, -24
	addq	%r14, %rcx
	jmp	.L1301
	.p2align 4,,10
	.p2align 3
.L1495:
	.cfi_restore 14
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1506
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1319
	testq	%rdx, %rdx
	je	.L1319
	cmpb	$0, (%rdx)
	je	.L1319
.L1307:
	movq	56(%rbp), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1507
	cmpl	$2, 240(%rsp)
	jne	.L1319
	movq	256(%rsp), %rax
	testq	%rax, %rax
	jne	.L1320
	xorl	%eax, %eax
	jmp	.L1461
	.p2align 4,,10
	.p2align 3
.L1471:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movl	%eax, 8(%rsp)
	call	eval_expr
	movl	288(%rsp), %eax
	movl	8(%rsp), %edx
	cmpl	$2, %eax
	je	.L1508
	movq	296(%rsp), %rsi
	cmpl	$1, %eax
	je	.L1509
	cmpl	$3, %eax
	je	.L1510
	cmpl	$4, %eax
	je	.L1511
	leaq	.LC106(%rip), %rdi
	call	puts@PLT
.L1468:
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	jmp	.L1467
	.p2align 4,,10
	.p2align 3
.L1499:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movq	%r14, %rax
	subq	%rcx, %rax
	movq	%rax, %rcx
	jmp	.L1301
	.p2align 4,,10
	.p2align 3
.L1472:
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
.L1463:
	movl	$0, 32(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1283
	.p2align 4,,10
	.p2align 3
.L1473:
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
	jmp	.L1467
.L1502:
	.cfi_restore 12
	.cfi_restore 15
	cmpq	$0, 248(%rsp)
	je	.L1316
.L1315:
	movl	$1, %eax
	jmp	.L1461
.L1475:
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
	jmp	.L1467
.L1506:
	.cfi_restore 12
	.cfi_restore 15
	movq	296(%rsp), %rax
	testq	%rax, %rax
	jne	.L1307
	jmp	.L1461
.L1476:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	320(%rsp), %edx
	testl	%edx, %edx
	jle	.L1412
	movq	312(%rsp), %rax
	leaq	(%rdx,%rdx,4), %rdx
	addq	$8, %rax
	leaq	(%rax,%rdx,8), %rcx
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L1352:
	addq	(%rax), %rdx
	addq	$40, %rax
	cmpq	%rax, %rcx
	jne	.L1352
.L1351:
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.L1467
.L1477:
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
	jle	.L1354
	movq	312(%rsp), %rax
	movq	%rdi, %rdx
	leaq	-40(%rax), %rsi
	leaq	(%rsi,%rbp), %rax
	.p2align 6
	.p2align 4
	.p2align 3
.L1355:
	movdqu	(%rax), %xmm0
	subq	$40, %rax
	addq	$40, %rdx
	movups	%xmm0, -40(%rdx)
	movdqu	56(%rax), %xmm0
	movups	%xmm0, -24(%rdx)
	movq	72(%rax), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rsi, %rax
	jne	.L1355
.L1354:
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
	jmp	.L1283
.L1510:
	.cfi_restore_state
	testq	%rsi, %rsi
	leaq	.LC85(%rip), %rdi
	leaq	.LC83(%rip), %rax
	cmovne	%rax, %rdi
	call	puts@PLT
	jmp	.L1468
.L1478:
	movl	$6, %edi
	call	aalloc
	movl	$109, %ecx
	movl	$1970482804, (%rax)
	movw	%cx, 4(%rax)
.L1465:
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
	jmp	.L1283
.L1508:
	.cfi_restore_state
	movq	304(%rsp), %rdi
	call	puts@PLT
	jmp	.L1468
.L1509:
	leaq	.LC12(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1468
.L1479:
	movl	$6, %edi
	call	aalloc
	movl	$109, %edx
	movl	$1970482802, (%rax)
	movw	%dx, 4(%rax)
	jmp	.L1465
.L1504:
	.cfi_restore 12
	.cfi_restore 15
	xorl	%eax, %eax
	cmpq	$0, 296(%rsp)
	setne	%al
	jmp	.L1461
.L1511:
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
	jle	.L1341
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	je	.L1512
.L1343:
	cmpl	$2, %eax
	je	.L1513
.L1344:
	addl	$1, %edx
	cmpl	%r15d, %edx
	je	.L1341
	addq	$40, %rbp
	leaq	.LC141(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	jne	.L1343
.L1512:
	movq	8(%rbp), %rsi
	leaq	.LC142(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L1344
.L1513:
	movq	16(%rbp), %rsi
	leaq	.LC143(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L1344
.L1341:
	leaq	.LC144(%rip), %rdi
	call	puts@PLT
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L1468
.L1480:
	movl	$5, %edi
	call	aalloc
	movl	$1802448481, (%rax)
	movb	$0, 4(%rax)
	jmp	.L1465
.L1503:
	.cfi_restore 12
	.cfi_restore 15
	cmpb	$0, (%rdx)
	je	.L1316
	jmp	.L1315
.L1507:
	xorl	%eax, %eax
	cmpq	$0, 248(%rsp)
	setne	%al
	jmp	.L1461
.L1481:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1768959607, (%rax)
	movl	$6778473, 3(%rax)
	jmp	.L1465
.L1482:
	movl	$7, %edi
	call	aalloc
	movl	$1869622903, (%rax)
	movl	$6778479, 3(%rax)
	jmp	.L1465
.L1501:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movl	$3, (%rbx)
	testl	%eax, %eax
	jmp	.L1466
.L1483:
	.cfi_offset 12, -40
	.cfi_restore 14
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1869033072, (%rax)
	movl	$7102831, 3(%rax)
	jmp	.L1465
.L1484:
	movl	$7, %edi
	call	aalloc
	movl	$1953705584, (%rax)
	movl	$7366004, 3(%rax)
	jmp	.L1465
.L1485:
	movl	$2, %edi
	call	aalloc
	movw	$73, (%rax)
	jmp	.L1465
.L1412:
	xorl	%edx, %edx
	jmp	.L1351
.L1486:
	movl	$2, %edi
	call	aalloc
	movw	$83, (%rax)
	jmp	.L1465
.L1487:
	movl	$2, %edi
	call	aalloc
	movw	$85, (%rax)
	jmp	.L1465
.L1488:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L1465
.L1470:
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
.L1490:
	.cfi_restore 13
	.cfi_restore 14
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 288(%rsp)
	jne	.L1514
	movq	304(%rsp), %rdx
	leaq	.LC8(%rip), %rsi
	movq	%rdx, %rdi
	movq	%rdx, 8(%rsp)
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1515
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
	jmp	.L1463
.L1489:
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
	jmp	.L1463
.L1374:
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
	jne	.L1376
	movq	208(%rsp), %rbp
.L1377:
	cmpl	$2, 240(%rsp)
	jne	.L1378
	movq	256(%rsp), %r15
.L1379:
	cmpl	$2, 288(%rsp)
	jne	.L1380
	movq	304(%rsp), %r13
.L1381:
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
	leaq	.LC163(%rip), %rdi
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
.L1462:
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
	jmp	.L1283
.L1491:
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
	leaq	.LC160(%rip), %rsi
	movq	%r14, %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1516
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
	jmp	.L1463
.L1382:
	.cfi_restore_state
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	eval_expr
	cmpl	$2, 288(%rsp)
	jne	.L1384
	movq	304(%rsp), %r15
.L1385:
	movl	noffers(%rip), %eax
	movl	%eax, %r13d
	testl	%eax, %eax
	jle	.L1386
	movq	offers(%rip), %rax
	movsd	.LC139(%rip), %xmm2
	movl	$-1, %ebp
	xorl	%edx, %edx
	movq	%r14, 648(%rsp)
	movq	%rax, %rcx
	.cfi_offset 14, -24
	movq	%rax, %r14
	movsd	%xmm2, 8(%rsp)
.L1388:
	movq	(%rcx), %rdi
	movq	%r15, %rsi
	movl	%edx, 24(%rsp)
	movq	%rcx, 16(%rsp)
	call	strcmp@PLT
	movq	16(%rsp), %rcx
	movl	24(%rsp), %edx
	testl	%eax, %eax
	jne	.L1387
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
.L1387:
	addl	$1, %edx
	addq	$24, %rcx
	cmpl	%r13d, %edx
	jne	.L1388
	cmpl	$-1, %ebp
	je	.L1517
	movl	%ebp, %eax
	leaq	.LC164(%rip), %rdi
	imulq	$24, %rax, %rax
	addq	%r14, %rax
	movq	16(%rax), %rcx
	movq	8(%rax), %rsi
	movq	(%rax), %rdx
	call	mk_wire.constprop.0
	movq	648(%rsp), %r14
	.cfi_restore 14
.L1390:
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
	jmp	.L1283
.L1517:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	648(%rsp), %r14
	.cfi_restore 14
.L1386:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L1390
.L1384:
	movl	$2, %edi
	call	aalloc
	movw	$63, (%rax)
	movq	%rax, %r15
	jmp	.L1385
.L1391:
	.cfi_restore 13
	xorl	%r8d, %r8d
	movl	%r8d, noffers(%rip)
	jmp	.L1468
.L1380:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC142(%rip), %rdx
	leaq	464(%rsp), %rdi
	leaq	464(%rsp), %r13
	call	snprintf@PLT
	jmp	.L1381
.L1378:
	movq	248(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC142(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L1379
.L1376:
	movl	$2, %edi
	call	aalloc
	movw	$63, (%rax)
	movq	%rax, %rbp
	jmp	.L1377
.L1492:
	.cfi_restore 13
	.cfi_restore 14
	leaq	.LC162(%rip), %rdi
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1515:
	.cfi_restore_state
	movq	8(%rsp), %rsi
	leaq	.LC159(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1514:
	.cfi_restore_state
	leaq	.LC158(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1295:
	.cfi_restore 12
	.cfi_restore 13
	movq	%r15, %rsi
	leaq	.LC140(%rip), %rdi
	xorl	%eax, %eax
	movq	%r12, 632(%rsp)
	movq	%r13, 640(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	call	die
.L1516:
	.cfi_restore 13
	movq	%r14, %rsi
	leaq	.LC161(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	die
.L1493:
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
	jne	.L1394
	movq	160(%rsp), %r15
.L1395:
	cmpl	$2, 288(%rsp)
	jne	.L1396
	movq	304(%rsp), %rax
	movq	%rax, 16(%rsp)
.L1397:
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
	leaq	.LC62(%rip), %rdx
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
	jmp	.L1462
.L1494:
	.cfi_restore 14
	movl	$46, %esi
	movq	%r15, %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	strrchr@PLT
	testq	%rax, %rax
	je	.L1399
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
	leaq	.LC143(%rip), %rdx
	movl	$128, %esi
	leaq	464(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	nfns(%rip), %eax
	movq	fns(%rip), %rbp
	movl	%eax, 16(%rsp)
	jmp	.L1400
.L1403:
	movq	0(%rbp), %rdi
	leaq	336(%rsp), %rsi
	movq	%rbp, 8(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1401
	movq	8(%rbp), %rdi
	leaq	464(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1457
.L1401:
	addl	$1, %r14d
	addq	$96, %rbp
.L1400:
	cmpl	16(%rsp), %r14d
	jl	.L1403
.L1399:
	movq	%r15, %rsi
	leaq	.LC165(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1457:
	movq	648(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L1398
.L1396:
	.cfi_restore_state
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC142(%rip), %rdx
	leaq	464(%rsp), %rdi
	call	snprintf@PLT
	leaq	464(%rsp), %rax
	movq	%rax, 16(%rsp)
	jmp	.L1397
.L1394:
	movq	152(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC142(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L1395
	.cfi_endproc
.LFE74:
	.size	eval_expr, .-eval_expr
	.section	.rodata.str1.1
.LC167:
	.string	"assign %s"
.LC168:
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
	jle	.L1559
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
	leaq	.L1522(%rip), %r12
	movq	%r13, 416(%rsp)
	.cfi_offset 13, -32
	movq	%rsi, %r13
	movaps	%xmm0, (%rsp)
.L1555:
	cmpl	$7, 0(%r13)
	ja	.L1520
	movl	0(%r13), %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1522:
	.long	.L1520-.L1522
	.long	.L1528-.L1522
	.long	.L1527-.L1522
	.long	.L1526-.L1522
	.long	.L1525-.L1522
	.long	.L1524-.L1522
	.long	.L1523-.L1522
	.long	.L1521-.L1522
	.text
	.p2align 4,,10
	.p2align 3
.L1606:
	cmpq	$0, 344(%rsp)
	je	.L1532
.L1540:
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
	jne	.L1602
.L1524:
	movq	24(%r13), %rsi
	leaq	336(%rsp), %rdi
	call	eval_expr
	movl	336(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1606
	cmpl	$2, 336(%rsp)
	je	.L1607
.L1532:
	subq	$-128, %r13
	cmpq	24(%rsp), %r13
	jne	.L1555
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
.L1519:
	movl	%r9d, 144(%rsp)
	movq	%r8, 152(%rsp)
	movdqa	144(%rsp), %xmm1
	movl	%ecx, 176(%rsp)
	movq	176(%rsp), %rax
	movups	%xmm1, (%r15)
	movq	%rax, 32(%r15)
	movups	%xmm0, 16(%r15)
	jmp	.L1518
	.p2align 4,,10
	.p2align 3
.L1521:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	120(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	cmpl	$4, 192(%rsp)
	jne	.L1542
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jle	.L1532
	movq	216(%rsp), %rbx
	leaq	(%rax,%rax,4), %rax
	movq	32(%rsp), %r15
	leaq	144(%rsp), %rbp
	leaq	(%rbx,%rax,8), %r14
.L1546:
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
	jne	.L1602
	addq	$40, %rbx
	cmpq	%rbx, %r14
	jne	.L1546
	movq	%rax, 48(%rsp)
	movl	%edx, 56(%rsp)
	movl	%ecx, 60(%rsp)
	jmp	.L1532
	.p2align 4,,10
	.p2align 3
.L1523:
	movq	24(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movl	104(%r13), %r9d
	testl	%r9d, %r9d
	jle	.L1532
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
	jmp	.L1553
	.p2align 4,,10
	.p2align 3
.L1548:
	testl	%eax, %eax
	jne	.L1552
	testb	%bpl, %bpl
	jne	.L1608
.L1552:
	addq	$1, %r13
	cmpq	%r14, %r13
	je	.L1609
.L1553:
	movq	(%r15,%r13,8), %rcx
	movl	(%rcx), %eax
	cmpl	$2, %eax
	jne	.L1548
	movq	16(%rcx), %rbx
	cmpb	$95, (%rbx)
	jne	.L1560
	cmpb	$0, 1(%rbx)
	je	.L1600
.L1560:
	leaq	.LC92(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1600
	cmpl	$2, 44(%rsp)
	jne	.L1552
	movq	80(%rsp), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1552
	.p2align 4
	.p2align 3
.L1600:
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
	jne	.L1602
	movdqa	160(%rsp), %xmm5
	movl	144(%rsp), %eax
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm5, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	jmp	.L1532
	.p2align 4,,10
	.p2align 3
.L1525:
	movq	24(%r13), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1610
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1537
	testq	%rdx, %rdx
	jne	.L1611
.L1537:
	movq	48(%r13), %rsi
	testq	%rsi, %rsi
	je	.L1538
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
.L1538:
	movq	32(%rsp), %rax
	cmpb	$0, (%rax)
	je	.L1532
.L1613:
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
	jmp	.L1604
	.p2align 4,,10
	.p2align 3
.L1526:
	movq	32(%rsp), %r14
	movq	72(%rsp), %r15
	movq	16(%r13), %rsi
	movb	$1, (%r14)
	movq	%r15, %rdi
	call	eval_expr
.L1603:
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
.L1518:
	movq	376(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1612
	movq	%r15, %rax
	movq	432(%rsp), %r15
	addq	$440, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1528:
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
	jmp	.L1532
	.p2align 4,,10
	.p2align 3
.L1527:
	movl	env_n(%rip), %esi
	movq	8(%r13), %rbp
	testl	%esi, %esi
	jle	.L1596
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
	jmp	.L1533
	.p2align 4,,10
	.p2align 3
.L1531:
	subq	$48, %r14
	cmpq	%rbx, %r14
	je	.L1596
.L1533:
	movq	(%r14), %rdi
	movq	%rbp, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1531
	movq	16(%r13), %rsi
	leaq	96(%rsp), %rdi
	call	eval_expr
	movdqu	96(%rsp), %xmm1
	movups	%xmm1, 8(%r14)
	movdqu	112(%rsp), %xmm1
	movups	%xmm1, 24(%r14)
	movq	128(%rsp), %rax
	movq	%rax, 40(%r14)
	jmp	.L1532
	.p2align 4,,10
	.p2align 3
.L1602:
	movdqa	144(%rsp), %xmm0
	movq	72(%rsp), %r15
	movups	%xmm0, (%r15)
	movdqa	160(%rsp), %xmm0
.L1604:
	movq	176(%rsp), %rax
	movups	%xmm0, 16(%r15)
	movq	%rax, 32(%r15)
	jmp	.L1603
	.p2align 4,,10
	.p2align 3
.L1608:
	movq	64(%rsp), %rax
	cmpq	%rax, 8(%rcx)
	je	.L1600
	addq	$1, %r13
	cmpq	%r14, %r13
	jne	.L1553
	.p2align 4
	.p2align 3
.L1609:
	movq	88(%rsp), %r13
	jmp	.L1532
.L1520:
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
	jmp	.L1532
	.p2align 4,,10
	.p2align 3
.L1607:
	movq	352(%rsp), %rax
	testq	%rax, %rax
	je	.L1532
	cmpb	$0, (%rax)
	jne	.L1540
	jmp	.L1532
	.p2align 4,,10
	.p2align 3
.L1596:
	movq	%rbp, %rsi
	leaq	.LC167(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1610:
	cmpq	$0, 296(%rsp)
	je	.L1537
.L1536:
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
	je	.L1532
	jmp	.L1613
	.p2align 4,,10
	.p2align 3
.L1611:
	cmpb	$0, (%rdx)
	je	.L1537
	jmp	.L1536
.L1559:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	.L1519
.L1542:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC168(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1612:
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
.LC169:
	.string	"E_PRE: precondition failed in %s"
	.section	.rodata.str1.1
.LC170:
	.string	"E_FUEL: %s"
.LC171:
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
	jle	.L1615
	movq	%rbx, 168(%rsp)
	.cfi_offset 3, -56
	movq	%rdx, %rbx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	xorl	%ebp, %ebp
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rdx, %r12
	jmp	.L1618
	.p2align 4,,10
	.p2align 3
.L1647:
	movdqu	(%rbx), %xmm0
	movq	32(%rbx), %rax
	movaps	%xmm0, 112(%rsp)
	movdqu	16(%rbx), %xmm0
	movq	%rax, 144(%rsp)
	movaps	%xmm0, 128(%rsp)
.L1617:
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
	jle	.L1646
.L1618:
	testq	%r12, %r12
	jne	.L1647
	pxor	%xmm1, %xmm1
	movl	$0, 112(%rsp)
	movq	$0, 120(%rsp)
	movl	$0, 144(%rsp)
	movaps	%xmm1, 128(%rsp)
	jmp	.L1617
	.p2align 4,,10
	.p2align 3
.L1646:
	movq	168(%rsp), %rbx
	.cfi_restore 3
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r12
	.cfi_restore 12
.L1615:
	movq	48(%r15), %rsi
	testq	%rsi, %rsi
	je	.L1619
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1648
	movq	80(%rsp), %rdx
	cmpl	$2, 64(%rsp)
	jne	.L1621
	testq	%rdx, %rdx
	jne	.L1649
.L1621:
	movq	8(%r15), %rsi
	leaq	.LC169(%rip), %rdi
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
.L1648:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1621
.L1619:
	cmpb	$0, 72(%r15)
	je	.L1623
	cmpq	$0, 64(%r15)
	jle	.L1650
.L1623:
	movl	88(%r15), %edx
	movq	80(%r15), %rsi
	leaq	16(%rsp), %rdi
	leaq	15(%rsp), %rcx
	movb	$0, 15(%rsp)
	call	eval_stmts
	cmpq	$0, 56(%r15)
	je	.L1624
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
	je	.L1651
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L1626
	cmpl	$2, 64(%rsp)
	je	.L1652
.L1626:
	movq	8(%r15), %rsi
	leaq	.LC171(%rip), %rdi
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
.L1651:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1626
.L1624:
	movdqa	16(%rsp), %xmm0
	movq	48(%rsp), %rax
	movl	%r14d, env_n(%rip)
	movups	%xmm0, 0(%r13)
	movdqa	32(%rsp), %xmm0
	movq	%rax, 32(%r13)
	movups	%xmm0, 16(%r13)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1653
	movq	%r13, %rax
	movq	200(%rsp), %r14
	movq	192(%rsp), %r13
	movq	208(%rsp), %r15
	addq	$216, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L1652:
	.cfi_restore_state
	cmpb	$0, (%rdx)
	jne	.L1624
	jmp	.L1626
.L1649:
	cmpb	$0, (%rdx)
	jne	.L1619
	jmp	.L1621
.L1650:
	movq	8(%r15), %rsi
	leaq	.LC170(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
.L1653:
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
.LC172:
	.string	"--version"
.LC173:
	.string	"lyn 1.6.2-wave3"
.LC174:
	.string	"--fmt"
.LC175:
	.string	"m %s\n\n"
.LC176:
	.string	"r %s {\n"
.LC177:
	.string	"  %s: I\n"
.LC178:
	.string	"}\n"
.LC179:
	.string	"e %s {\n"
.LC180:
	.string	"  %s\n"
.LC181:
	.string	".f "
.LC182:
	.string	"f "
.LC183:
	.string	"%s("
.LC184:
	.string	"%s: I"
.LC185:
	.string	") > U / io {\n  /* body */\n}\n"
.LC186:
	.string	"harness"
.LC187:
	.string	"li "
.LC188:
	.string	"\n#"
	.section	.rodata.str1.8
	.align 8
.LC189:
	.string	"E540: prose/markdown is not wire\n"
	.section	.rodata.str1.1
.LC190:
	.string	"E542:need-kind\n"
.LC191:
	.string	"\"li\""
.LC192:
	.string	"lyn_intent"
	.section	.rodata.str1.8
	.align 8
.LC193:
	.string	"E540: not a lyn_intent envelope\n"
	.section	.rodata.str1.1
.LC194:
	.string	"\"k\""
.LC195:
	.string	"\"c\""
.LC196:
	.string	"\"r\""
.LC197:
	.string	"\"b\""
.LC198:
	.string	"\"f\""
.LC199:
	.string	"E542:need-kind-or-fields\n"
.LC200:
	.string	"b "
	.section	.rodata.str1.8
	.align 8
.LC201:
	.base64	"eyJsaSI6MSwiayI6IiVzIiwiYyI6JXMsInIiOiIlcyIsImIiOiIlcyIsImYiOiVzfQoA"
	.section	.rodata.str1.1
.LC202:
	.string	"--vm"
.LC203:
	.string	"--compile"
.LC204:
	.string	"-o"
.LC205:
	.string	"compile: no main"
.LC206:
	.string	"write"
.LC207:
	.string	"LYNBC001"
.LC208:
	.base64	"Y29tcGlsZWQgJXMg4oaSICVzCgA="
.LC209:
	.string	"--aot"
.LC210:
	.string	"--build"
.LC211:
	.string	"--check"
.LC212:
	.string	"--safe-check"
.LC213:
	.string	"check ok"
.LC214:
	.string	"no main"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB101:
	.cfi_startproc
	subq	$216, %rsp
	.cfi_def_cfa_offset 224
	movq	%fs:40, %rax
	movq	%rax, 152(%rsp)
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	cmpl	$1, %edi
	.cfi_offset 3, -56
	jle	.L1817
	movq	8(%rsi), %rbx
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rsi, %r12
	leaq	.LC172(%rip), %rsi
	movq	%r13, 192(%rsp)
	.cfi_offset 13, -32
	movl	%edi, %r13d
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1818
	leaq	.LC174(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	call	strcmp@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L1658
	cmpl	$2, %r13d
	je	.L1814
	movq	16(%r12), %rdi
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	load_pipeline
	movq	cur_mod(%rip), %rsi
	xorl	%eax, %eax
	leaq	.LC175(%rip), %rdi
	call	printf@PLT
	cmpl	$0, nrecs(%rip)
	jle	.L1660
	xorl	%r14d, %r14d
	leaq	.LC178(%rip), %r12
	.p2align 4
	.p2align 3
.L1663:
	movq	recs(%rip), %rax
	movq	%r14, %r13
	leaq	.LC176(%rip), %rdi
	salq	$5, %r13
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	movl	24(%rax), %esi
	testl	%esi, %esi
	jle	.L1661
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1662:
	movq	8(%rax), %rax
	leaq	.LC177(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 24(%rax)
	jg	.L1662
.L1661:
	movq	%r12, %rdi
	addq	$1, %r14
	call	puts@PLT
	cmpl	%r14d, nrecs(%rip)
	jg	.L1663
.L1660:
	cmpl	$0, nenums(%rip)
	jle	.L1664
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	leaq	.LC178(%rip), %r12
	.p2align 4
	.p2align 3
.L1667:
	movq	enums(%rip), %rax
	leaq	.LC179(%rip), %rdi
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	movl	16(%rax), %ecx
	testl	%ecx, %ecx
	jle	.L1665
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1666:
	movq	8(%rax), %rax
	leaq	.LC180(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 16(%rax)
	jg	.L1666
.L1665:
	movq	%r12, %rdi
	addl	$1, %r14d
	addq	$24, %r13
	call	puts@PLT
	cmpl	nenums(%rip), %r14d
	jl	.L1667
.L1664:
	cmpl	$0, nfns(%rip)
	jle	.L1805
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1673:
	movq	fns(%rip), %r12
	addq	%r13, %r12
	cmpb	$0, 16(%r12)
	je	.L1668
	leaq	.LC181(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L1669:
	movq	8(%r12), %rsi
	leaq	.LC183(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	32(%r12), %edx
	testl	%edx, %edx
	jle	.L1670
	xorl	%ebx, %ebx
	jmp	.L1672
	.p2align 4,,10
	.p2align 3
.L1671:
	movq	%rbx, %rax
	leaq	.LC184(%rip), %rdi
	addq	$1, %rbx
	salq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	cmpl	%ebx, 32(%r12)
	jle	.L1670
.L1672:
	testq	%rbx, %rbx
	je	.L1671
	leaq	.LC141(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1671
.L1658:
	.cfi_restore 14
	leaq	.LC186(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1674
	cmpl	$2, %r13d
	je	.L1814
	movq	16(%r12), %rdi
	call	read_file
	movl	$8388627, %edx
	movq	%rax, %rbx
	movq	%rax, %rbp
	jmp	.L1675
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1677:
	addq	$1, %rbp
.L1675:
	movzbl	0(%rbp), %r12d
	leal	-9(%r12), %eax
	cmpb	$23, %al
	ja	.L1676
	btq	%rax, %rdx
	jc	.L1677
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1727
.L1688:
	movq	%rbx, %r12
	testq	%rbx, %rbx
	jne	.L1680
	jmp	.L1819
	.p2align 4,,10
	.p2align 3
.L1689:
	movb	$0, (%rax)
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1690
	leaq	1(%r13), %r12
.L1680:
	cmpb	$0, (%r12)
	je	.L1684
	movl	$10, %esi
	movq	%r12, %rdi
	call	strchr@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1689
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1690
.L1684:
	cmpb	$123, 0(%rbp)
	je	.L1682
.L1807:
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	testq	%rbx, %rbx
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	je	.L1687
	xorl	%eax, %eax
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	xorl	%ebp, %ebp
	movq	%rax, 24(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.L1686
	.p2align 4,,10
	.p2align 3
.L1820:
	cmpb	$32, 1(%rbx)
	jne	.L1697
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
.L1698:
	testq	%r15, %r15
	je	.L1706
	movb	$10, (%r15)
	leaq	1(%r15), %rbx
.L1686:
	cmpb	$0, (%rbx)
	je	.L1706
	movl	$10, %esi
	movq	%rbx, %rdi
	call	strchr@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L1695
	movb	$0, (%rax)
.L1695:
	movzbl	(%rbx), %eax
	cmpl	$107, %eax
	je	.L1820
.L1697:
	cmpl	$99, %eax
	jne	.L1700
	cmpb	$32, 1(%rbx)
	jne	.L1700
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
	jmp	.L1698
	.p2align 4,,10
	.p2align 3
.L1670:
	.cfi_restore 15
	leaq	.LC185(%rip), %rdi
	addl	$1, %ebp
	addq	$96, %r13
	call	puts@PLT
	cmpl	nfns(%rip), %ebp
	jl	.L1673
.L1805:
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
.L1657:
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1821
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
.L1668:
	.cfi_def_cfa_offset 224
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC182(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1669
.L1818:
	.cfi_restore 6
	.cfi_restore 14
	leaq	.LC173(%rip), %rdi
	call	puts@PLT
	jmp	.L1657
.L1674:
	.cfi_offset 6, -48
	leaq	.LC202(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1708
	cmpl	$2, %r13d
	je	.L1814
	movq	16(%r12), %rdi
	call	bc_run
	movq	176(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1657
	.p2align 4,,10
	.p2align 3
.L1700:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$114, %eax
	jne	.L1702
	cmpb	$32, 1(%rbx)
	jne	.L1702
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
	jmp	.L1698
.L1702:
	movl	$2, %edx
	leaq	.LC200(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1822
	movl	$2, %edx
	leaq	.LC182(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1823
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L1698
	cmpb	$108, %al
	je	.L1698
	movq	%rbx, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1698
.L1816:
	movq	stderr(%rip), %rcx
	movl	$33, %edx
	movl	$1, %esi
	leaq	.LC189(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1822:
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
	jmp	.L1698
.L1706:
	testq	%rbp, %rbp
	je	.L1687
	testq	%r12, %r12
	je	.L1687
	movq	16(%rsp), %r8
	testq	%r13, %r13
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orb	%dl, %al
	jne	.L1687
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.L1687
	movq	%rax, %r9
	movq	%rbp, %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	leaq	.LC201(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1657
.L1823:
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
	jmp	.L1698
.L1676:
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1688
	testb	%r12b, %r12b
	je	.L1684
	cmpb	$123, %r12b
	je	.L1684
.L1727:
	movl	$3, %edx
	leaq	.LC187(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1807
	leaq	.LC188(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1688
	jmp	.L1807
.L1708:
	leaq	.LC203(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1824
	leaq	.LC209(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1719
	leaq	.LC210(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1719
	leaq	.LC211(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1721
	leaq	.LC212(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1721
	cmpb	$45, (%rbx)
	je	.L1814
	movq	%rbx, %rdi
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1723
.L1725:
	movq	8(%rbp), %rdi
	leaq	.LC121(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r12d
	addq	$96, %rbp
.L1723:
	cmpl	%r12d, %r13d
	jg	.L1725
	testq	%rbx, %rbx
	je	.L1825
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1657
.L1682:
	.cfi_restore_state
	leaq	.LC191(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1826
.L1692:
	leaq	.LC194(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1693
	leaq	.LC195(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1693
	leaq	.LC196(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1693
	leaq	.LC197(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1693
	leaq	.LC198(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1693
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L1827
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1657
.L1824:
	.cfi_restore_state
	cmpl	$4, %r13d
	jle	.L1814
	movq	24(%r12), %rdi
	leaq	.LC204(%rip), %rsi
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	call	strcmp@PLT
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L1659
	movq	16(%r12), %rdi
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	$12, %ecx
	movl	%r15d, %eax
	leaq	96(%rsp), %rdi
	rep stosl
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1710
.L1712:
	movq	8(%rbp), %rdi
	leaq	.LC121(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r15d
	addq	$96, %rbp
.L1710:
	cmpl	%r13d, %r15d
	jl	.L1712
	testq	%rbx, %rbx
	je	.L1828
	movl	88(%rbx), %edx
	movq	80(%rbx), %rsi
	leaq	96(%rsp), %rdi
	call	compile_stmts
	movl	108(%rsp), %edx
	cmpl	%edx, 104(%rsp)
	jl	.L1714
	testl	%edx, %edx
	leal	(%rdx,%rdx), %eax
	movl	$256, %edx
	movq	96(%rsp), %rdi
	cmove	%edx, %eax
	movslq	%eax, %rsi
	movl	%eax, 108(%rsp)
	call	realloc@PLT
	movq	%rax, 96(%rsp)
.L1714:
	movslq	104(%rsp), %rax
	leaq	.LC160(%rip), %rsi
	leal	1(%rax), %edx
	movl	%edx, 104(%rsp)
	movq	96(%rsp), %rdx
	movb	$0, (%rdx,%rax)
	movq	32(%r12), %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1829
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	xorl	%ebx, %ebx
	leaq	.LC207(%rip), %rdi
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
	jmp	.L1717
.L1718:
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
.L1717:
	cmpl	%ebx, 120(%rsp)
	jg	.L1718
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
	leaq	.LC208(%rip), %rsi
	call	fprintf@PLT
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1657
.L1827:
	.cfi_offset 6, -48
	movq	stdout(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1657
.L1826:
	.cfi_restore_state
	leaq	.LC192(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1692
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	leaq	.LC193(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1719:
	.cfi_restore_state
	cmpl	$4, %r13d
	jle	.L1814
	movq	24(%r12), %rdi
	leaq	.LC204(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1814
	movq	32(%r12), %rsi
	movq	16(%r12), %rdi
	call	aot_build
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1657
.L1721:
	.cfi_restore_state
	cmpl	$2, %r13d
	je	.L1814
	movq	16(%r12), %rdi
	call	load_pipeline
	leaq	.LC213(%rip), %rdi
	call	puts@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1657
.L1819:
	.cfi_restore_state
	cmpb	$123, 0(%rbp)
	je	.L1682
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1687:
	movq	stderr(%rip), %rcx
	movl	$15, %edx
	movl	$1, %esi
	leaq	.LC190(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1690:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L1816
.L1828:
	.cfi_restore 14
	leaq	.LC205(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	die
.L1817:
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
.L1659:
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	usage
.L1821:
	.cfi_restore 6
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, 176(%rsp)
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L1829:
	.cfi_restore 14
	leaq	.LC206(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	die
.L1825:
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC214(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1814:
	.cfi_restore_state
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 15, -16
	jmp	.L1659
.L1693:
	.cfi_restore_state
	movq	stderr(%rip), %rcx
	movl	$25, %edx
	leaq	.LC199(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
	.cfi_endproc
.LFE101:
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.type	CSWTCH.330, @object
	.size	CSWTCH.330, 4
CSWTCH.330:
	.byte	5
	.byte	3
	.byte	6
	.byte	4
	.local	aot_lbl
	.comm	aot_lbl,4,4
	.local	AOT_NL
	.comm	AOT_NL,4,4
	.local	AOT_LOCS
	.comm	AOT_LOCS,512,32
	.local	AOT_NS
	.comm	AOT_NS,4,4
	.local	AOT_STRS
	.comm	AOT_STRS,2048,32
	.local	AF
	.comm	AF,8,8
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
	.quad	.LC107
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
.LC139:
	.long	0
	.long	-1074790400
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
