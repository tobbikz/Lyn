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
	.string	"{\"code\":\"E400\",\"msg\":\"AOT gap: %s\",\"hint\":\"use eval or --vm; AOT supports Int/Str/Bool, locals, + - * / cmp, if/while, print, user fns\342\211\2446 args \342\200\224 see CODEGEN\"}\n"
	.text
	.p2align 4
	.type	aot_e400, @function
aot_e400:
.LFB95:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movq	%rdi, %rdx
	movq	stderr(%rip), %rdi
	xorl	%eax, %eax
	leaq	.LC4(%rip), %rsi
	call	fprintf@PLT
	movl	$1, %edi
	call	exit@PLT
	.cfi_endproc
.LFE95:
	.size	aot_e400, .-aot_e400
	.section	.rodata.str1.1
.LC5:
	.string	"too many locals"
	.text
	.p2align 4
	.type	aot_loc, @function
aot_loc:
.LFB98:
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
	jle	.L73
	movq	%rbx, (%rsp)
	leaq	AOT_LOCS(%rip), %r12
	.cfi_offset 3, -48
	xorl	%ebx, %ebx
	movq	%r13, 24(%rsp)
	.cfi_offset 13, -24
	movl	%r14d, %r13d
	jmp	.L76
	.p2align 4,,10
	.p2align 3
.L74:
	addq	$1, %rbx
	cmpq	%r13, %rbx
	je	.L82
.L76:
	movq	(%r12,%rbx,8), %rdi
	movq	%rbp, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L74
	movl	%ebx, %r14d
	movq	24(%rsp), %r13
	.cfi_remember_state
	.cfi_restore 13
	movq	(%rsp), %rbx
	.cfi_restore 3
	jmp	.L72
	.p2align 4,,10
	.p2align 3
.L82:
	.cfi_restore_state
	cmpl	$64, %r14d
	je	.L83
	movq	(%rsp), %rbx
	.cfi_restore 3
	movq	24(%rsp), %r13
	.cfi_restore 13
.L73:
	movslq	%r14d, %rax
	movq	%rbp, (%r12,%rax,8)
	leal	1(%r14), %eax
	movl	%eax, AOT_NL(%rip)
.L72:
	movl	%r14d, %eax
	movq	8(%rsp), %rbp
	movq	16(%rsp), %r12
	movq	32(%rsp), %r14
	addq	$40, %rsp
	.cfi_def_cfa_offset 8
	ret
.L83:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	.cfi_offset 13, -24
	leaq	.LC5(%rip), %rdi
	call	aot_e400
	.cfi_endproc
.LFE98:
	.size	aot_loc, .-aot_loc
	.section	.rodata.str1.8
	.align 8
.LC6:
	.string	"lyn 1.6.3-wave3\n  lyn <file> | --check | --fmt | harness | --compile | --vm | --aot in -o bin | --emit-asm in -o out.S | --version\n"
	.text
	.p2align 4
	.type	usage, @function
usage:
.LFB109:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movl	$131, %edx
	movl	$1, %esi
	movq	stderr(%rip), %rcx
	leaq	.LC6(%rip), %rdi
	call	fwrite@PLT
	movl	$2, %edi
	call	exit@PLT
	.cfi_endproc
.LFE109:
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
	jl	.L87
	testl	%eax, %eax
	jne	.L91
	movl	$8192, %esi
	movl	$256, %eax
.L88:
	movl	%edx, 12(%rsp)
	movl	%eax, tok_cap(%rip)
	call	realloc@PLT
	movslq	12(%rsp), %rdx
	movq	%rax, toks(%rip)
	movq	%rax, %rdi
.L87:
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
.L91:
	.cfi_restore_state
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$5, %rsi
	jmp	.L88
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
	jl	.L93
	testl	%eax, %eax
	jne	.L97
	movl	$3072, %esi
	movl	$64, %eax
.L94:
	movq	%rcx, 8(%rsp)
	movl	%edx, 4(%rsp)
	movl	%eax, env_cap(%rip)
	call	realloc@PLT
	movq	8(%rsp), %rcx
	movslq	4(%rsp), %rdx
	movq	%rax, env(%rip)
	movq	%rax, %rdi
.L93:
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
.L97:
	.cfi_restore_state
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$4, %rsi
	jmp	.L94
	.cfi_endproc
.LFE69:
	.size	env_push, .-env_push
	.section	.text.unlikely,"ax",@progbits
.LCOLDB7:
	.text
.LHOTB7:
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
	jnb	.L108
	leaq	(%rax,%rax), %rsi
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	testq	%rax, %rax
	movl	$1048576, %eax
	cmove	%rax, %rsi
	cmpq	%rdx, %rsi
	jnb	.L111
	.p2align 3
	.p2align 4
	.p2align 3
.L101:
	addq	%rsi, %rsi
	cmpq	%rdx, %rsi
	jb	.L101
.L111:
	movq	%rsi, arena_cap(%rip)
	movq	%rdx, 8(%rsp)
	movq	%rcx, (%rsp)
	call	realloc@PLT
	movq	%rax, arena(%rip)
	testq	%rax, %rax
	je	.L106
	movq	(%rsp), %rcx
	movq	8(%rsp), %rdx
	leaq	(%rax,%rcx), %rax
	movq	%rdx, arena_n(%rip)
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L108:
	movq	%rdx, arena_n(%rip)
	leaq	(%rdi,%rcx), %rax
	ret
	.cfi_endproc
	.section	.text.unlikely
	.cfi_startproc
	.type	aalloc.cold, @function
aalloc.cold:
.LFSB25:
.L106:
	.cfi_def_cfa_offset 32
	call	abort@PLT
	.cfi_endproc
.LFE25:
	.text
	.size	aalloc, .-aalloc
	.section	.text.unlikely
	.size	aalloc.cold, .-aalloc.cold
.LCOLDE7:
	.text
.LHOTE7:
	.section	.rodata.str1.1
.LC8:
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
	jle	.L113
	movq	%rbp, 288(%rsp)
	.cfi_offset 6, -32
	movq	fns(%rip), %rbp
	movq	%r12, 296(%rsp)
	.cfi_offset 12, -24
	movq	%rdi, %r12
	movq	%r13, 304(%rsp)
	.cfi_offset 13, -16
	xorl	%r13d, %r13d
	jmp	.L117
	.p2align 4,,10
	.p2align 3
.L127:
	movq	8(%rbx), %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L125
	addq	$1, %r13
	cmpl	%r13d, nfns(%rip)
	jle	.L126
.L117:
	leaq	0(%r13,%r13,2), %rbx
	movl	$256, %esi
	movq	%rsp, %rdi
	xorl	%eax, %eax
	salq	$5, %rbx
	leaq	.LC8(%rip), %rdx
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
	jne	.L127
.L125:
	movq	288(%rsp), %rbp
	.cfi_restore 6
	movq	296(%rsp), %r12
	.cfi_restore 12
	movq	304(%rsp), %r13
	.cfi_restore 13
.L112:
	movq	264(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L128
	movq	%rbx, %rax
	movq	280(%rsp), %rbx
	addq	$312, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L126:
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
.L113:
	xorl	%ebx, %ebx
	jmp	.L112
.L128:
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
.LC9:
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
	je	.L130
	movaps	%xmm0, 80(%rsp)
	movaps	%xmm1, 96(%rsp)
	movaps	%xmm2, 112(%rsp)
	movaps	%xmm3, 128(%rsp)
	movaps	%xmm4, 144(%rsp)
	movaps	%xmm5, 160(%rsp)
	movaps	%xmm6, 176(%rsp)
	movaps	%xmm7, 192(%rsp)
.L130:
	movq	%fs:40, %rax
	movq	%rax, 24(%rsp)
	xorl	%eax, %eax
	movl	$5, %edx
	movl	$1, %esi
	movq	stderr(%rip), %rcx
	leaq	224(%rsp), %rax
	leaq	.LC9(%rip), %rdi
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
.LC10:
	.string	"rb"
.LC11:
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
	leaq	.LC10(%rip), %rsi
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	movq	%rdi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	call	fopen@PLT
	testq	%rax, %rax
	je	.L136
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
.L136:
	.cfi_restore_state
	movq	%rbp, %rsi
	leaq	.LC11(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE89:
	.size	read_file, .-read_file
	.section	.rodata.str1.1
.LC12:
	.string	"open"
.LC13:
	.string	"bad bc"
.LC14:
	.string	"%lld\n"
.LC15:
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
	leaq	.LC10(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L199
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
	jne	.L200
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
	je	.L140
	xorl	%ebp, %ebp
	leaq	44(%rsp), %r14
	.p2align 4
	.p2align 3
.L141:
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
	jb	.L141
.L140:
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
	jnb	.L137
	movq	%r15, 12912(%rsp)
	movq	%r14, %rax
	xorl	%ebx, %ebx
	leaq	.L145(%rip), %rbp
	.cfi_offset 15, -16
	.p2align 4
	.p2align 3
.L170:
	movzbl	(%rax), %esi
	leaq	1(%rax), %r15
	cmpb	$19, %sil
	ja	.L143
	movzbl	%sil, %edx
	movslq	0(%rbp,%rdx,4), %rdx
	addq	%rbp, %rdx
	jmp	*%rdx
	.section	.rodata
	.align 4
	.align 4
.L145:
	.long	.L198-.L145
	.long	.L174-.L145
	.long	.L175-.L145
	.long	.L153-.L145
	.long	.L153-.L145
	.long	.L153-.L145
	.long	.L153-.L145
	.long	.L152-.L145
	.long	.L151-.L145
	.long	.L176-.L145
	.long	.L177-.L145
	.long	.L148-.L145
	.long	.L148-.L145
	.long	.L148-.L145
	.long	.L148-.L145
	.long	.L148-.L145
	.long	.L148-.L145
	.long	.L178-.L145
	.long	.L179-.L145
	.long	.L144-.L145
	.text
	.p2align 4,,10
	.p2align 3
.L148:
	leal	-1(%rbx), %edx
	subl	$2, %ebx
	movslq	%edx, %rax
	movslq	%ebx, %rbx
	leaq	(%rax,%rax,4), %rax
	movq	2616(%rsp,%rax,8), %rdi
	leaq	(%rbx,%rbx,4), %rax
	movq	2616(%rsp,%rax,8), %rax
	cmpb	$11, %sil
	je	.L201
	cmpb	$12, %sil
	je	.L202
	cmpb	$13, %sil
	jne	.L168
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setl	%r8b
	jmp	.L166
	.p2align 4,,10
	.p2align 3
.L153:
	leal	-1(%rbx), %r8d
	subl	$2, %ebx
	movslq	%r8d, %rax
	movslq	%ebx, %rbx
	leaq	(%rax,%rax,4), %rax
	movq	2616(%rsp,%rax,8), %rdi
	leaq	(%rbx,%rbx,4), %rax
	movq	2616(%rsp,%rax,8), %rax
	cmpb	$3, %sil
	je	.L203
	cmpb	$4, %sil
	je	.L159
	cmpb	$5, %sil
	je	.L204
	testq	%rdi, %rdi
	je	.L158
	cqto
	idivq	%rdi
	movq	%rax, %rdi
	jmp	.L158
	.p2align 4,,10
	.p2align 3
.L151:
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
.L156:
	cmpq	%r13, %rax
	jb	.L170
.L198:
	movq	12912(%rsp), %r15
	.cfi_restore 15
.L137:
	movq	12856(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L205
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
.L144:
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
	jmp	.L156
	.p2align 4,,10
	.p2align 3
.L152:
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rdx
	imulq	$40, %rax, %rax
	cmpl	$2, 2608(%rsp,%rdx,8)
	je	.L206
	movq	2616(%rsp,%rax), %rsi
	leaq	.LC14(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L163:
	movq	%r15, %rax
	jmp	.L156
.L179:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L146:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L146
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
	jmp	.L156
.L178:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L147:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L147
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
	jmp	.L156
.L177:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L149:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L149
	subl	$1, %ebx
	addq	%r14, %rdi
	addq	$9, %rax
	movslq	%ebx, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	cmpq	$0, 2616(%rsp,%rdx,8)
	cmove	%rdi, %rax
	jmp	.L156
.L176:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L150:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L150
	leaq	(%r14,%rdi), %rax
	jmp	.L156
.L175:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L154:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L154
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
	jmp	.L156
.L174:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L155:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L155
	movslq	%ebx, %rdx
	pxor	%xmm0, %xmm0
	addq	$9, %rax
	addl	$1, %ebx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$1, 2608(%rsp,%rdx,8)
	movq	%rdi, 2616(%rsp,%rdx,8)
	movl	$0, 2640(%rsp,%rdx,8)
	movups	%xmm0, 2624(%rsp,%rdx,8)
	jmp	.L156
.L203:
	addq	%rax, %rdi
.L158:
	leaq	(%rbx,%rbx,4), %rax
	pxor	%xmm0, %xmm0
	movl	%r8d, %ebx
	movl	$1, 2608(%rsp,%rax,8)
	movq	%rdi, 2616(%rsp,%rax,8)
	movl	$0, 2640(%rsp,%rax,8)
	movups	%xmm0, 2624(%rsp,%rax,8)
	movq	%r15, %rax
	jmp	.L156
.L206:
	movq	2624(%rsp,%rax), %rdi
	call	puts@PLT
	jmp	.L163
.L201:
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	sete	%r8b
.L166:
	leaq	(%rbx,%rbx,4), %rax
	pxor	%xmm0, %xmm0
	movl	%r8d, %ebx
	movq	%rbx, 2616(%rsp,%rax,8)
	movl	%edx, %ebx
	movl	$1, 2608(%rsp,%rax,8)
	movl	$0, 2640(%rsp,%rax,8)
	movups	%xmm0, 2624(%rsp,%rax,8)
	movq	%r15, %rax
	jmp	.L156
.L204:
	imulq	%rax, %rdi
	jmp	.L158
.L159:
	subq	%rdi, %rax
	movq	%rax, %rdi
	jmp	.L158
.L168:
	cmpb	$14, %sil
	jne	.L169
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setg	%r8b
	jmp	.L166
.L169:
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setle	%r8b
	cmpb	$15, %sil
	je	.L166
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setge	%r8b
	jmp	.L166
.L202:
	xorl	%r8d, %r8d
	cmpq	%rdi, %rax
	setne	%r8b
	jmp	.L166
.L143:
	leaq	.LC15(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L199:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC12(%rip), %rdi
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
.L205:
	.cfi_restore 15
	movq	%r15, 12912(%rsp)
	.cfi_remember_state
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L200:
	.cfi_restore_state
	leaq	.LC13(%rip), %rdi
	xorl	%eax, %eax
	movq	%r15, 12912(%rsp)
	.cfi_offset 15, -16
	call	die
	.cfi_endproc
.LFE88:
	.size	bc_run, .-bc_run
	.section	.rodata.str1.1
.LC16:
	.string	"check: bin Int"
.LC17:
	.string	"print"
.LC18:
	.string	"wire_out"
	.section	.rodata.str1.8
	.align 8
.LC19:
	.string	"E311: print/wire_out needs / io"
	.section	.rodata.str1.1
.LC20:
	.string	"read_file"
.LC21:
	.string	"write_file"
.LC22:
	.string	"E311: fs op needs / fs"
.LC23:
	.string	"http_get"
.LC24:
	.string	"E311: http_get needs / net"
.LC25:
	.string	"str_concat"
.LC26:
	.string	"str_len"
.LC27:
	.string	"abs"
.LC28:
	.string	"list_sum"
.LC29:
	.string	"h_offer"
.LC30:
	.string	"h_claim"
.LC31:
	.string	"handshake_offer"
.LC32:
	.string	"handshake_claim"
.LC33:
	.string	"h_clear"
.LC34:
	.string	"handshake_clear"
.LC35:
	.string	"list_rev"
	.text
	.p2align 4
	.type	check_expr, @function
check_expr:
.LFB62:
	.cfi_startproc
	cmpl	$8, (%rdi)
	ja	.L303
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movl	(%rdi), %eax
	leaq	.L210(%rip), %rdx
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
.L210:
	.long	.L218-.L210
	.long	.L217-.L210
	.long	.L216-.L210
	.long	.L215-.L210
	.long	.L214-.L210
	.long	.L213-.L210
	.long	.L212-.L210
	.long	.L211-.L210
	.long	.L308-.L210
	.text
	.p2align 4,,10
	.p2align 3
.L213:
	movq	48(%rdi), %rdi
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	call	check_expr
.L308:
	movl	$3, 4(%rbx)
	movl	$3, %eax
.L207:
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
.L211:
	.cfi_restore_state
	movl	80(%rdi), %esi
	xorl	%edx, %edx
	testl	%esi, %esi
	jle	.L220
.L219:
	movq	72(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 80(%rbx)
	jg	.L219
.L220:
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
.L218:
	.cfi_restore_state
	movl	$1, 4(%rdi)
.L223:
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
.L215:
	.cfi_restore_state
	movl	40(%rdi), %ecx
	movq	%r14, 32(%rsp)
	xorl	%edx, %edx
	testl	%ecx, %ecx
	.cfi_offset 14, -16
	jle	.L222
.L221:
	movq	32(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 40(%rbx)
	jg	.L221
.L222:
	movq	24(%rbx), %r14
	leaq	.LC17(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L231
	leaq	.LC18(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L231
	leaq	.LC20(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L234
	leaq	.LC21(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L234
	leaq	.LC23(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L237
	testq	%rbp, %rbp
	je	.L236
	cmpb	$0, 42(%rbp)
	je	.L309
	.p2align 4
	.p2align 3
.L236:
	movl	$2, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L224
	.p2align 4,,10
	.p2align 3
.L214:
	movq	48(%rdi), %rdi
	movq	%r14, 32(%rsp)
	.cfi_offset 14, -16
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	movl	%eax, %r14d
	call	check_expr
	cmpl	$1, %r14d
	je	.L243
	cmpl	$6, %r14d
	jne	.L228
.L243:
	cmpl	$1, %eax
	je	.L230
	cmpl	$6, %eax
	je	.L230
.L228:
	leaq	.LC16(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L212:
	.cfi_restore 14
	movl	$0, 4(%rdi)
	xorl	%eax, %eax
.L311:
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
.L217:
	.cfi_restore_state
	movl	$2, 4(%rdi)
.L224:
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
.L216:
	.cfi_restore_state
	movl	$6, 4(%rdi)
.L208:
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
.L230:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	movl	$1, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L223
	.p2align 4,,10
	.p2align 3
.L231:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L233
	cmpb	$0, 40(%rbp)
	je	.L310
.L233:
	movq	%r14, %rdi
	leaq	.LC18(%rip), %rsi
	call	strcmp@PLT
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	addl	%eax, %eax
	movl	%eax, 4(%rbx)
	jmp	.L207
	.p2align 4,,10
	.p2align 3
.L234:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L236
	cmpb	$0, 41(%rbp)
	jne	.L236
	leaq	.LC22(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L237:
	leaq	.LC25(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L236
	leaq	.LC26(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L230
	leaq	.LC27(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L230
	leaq	.LC28(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L230
	leaq	.LC29(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L236
	leaq	.LC30(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L236
	leaq	.LC31(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L236
	leaq	.LC32(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L236
	leaq	.LC33(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L238
	leaq	.LC34(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L238
	leaq	.LC35(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L307
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L240
	movq	24(%rbx), %rdi
	call	find_fn
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	36(%rax), %eax
	movl	%eax, 4(%rbx)
	jmp	.L207
.L238:
	.cfi_restore_state
	xorl	%eax, %eax
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	%eax, 4(%rbx)
	xorl	%eax, %eax
	jmp	.L311
.L309:
	.cfi_restore_state
	leaq	.LC24(%rip), %rdi
	call	die
.L303:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 14
	movl	$6, %eax
	ret
.L310:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L240:
	movl	$6, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L208
.L307:
	.cfi_restore_state
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L220
	.cfi_endproc
.LFE62:
	.size	check_expr, .-check_expr
	.p2align 4
	.type	check_stmts, @function
check_stmts:
.LFB63:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L344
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
.L322:
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L314
	movq	%r12, %rsi
	call	check_expr
.L314:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L315
	movq	%r12, %rsi
	call	check_expr
.L315:
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L316
	movq	%r12, %rsi
	call	check_expr
.L316:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L317
	movl	40(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L317:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L318
	movl	56(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L318:
	movq	64(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L319
	movl	72(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L319:
	movl	104(%rbx), %eax
	testl	%eax, %eax
	jle	.L320
	xorl	%ebp, %ebp
.L321:
	movq	96(%rbx), %rax
	movq	%r12, %rdx
	movl	(%rax,%rbp,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	addq	$1, %rbp
	call	check_stmts
	cmpl	%ebp, 104(%rbx)
	jg	.L321
.L320:
	subq	$-128, %rbx
	cmpq	%r13, %rbx
	jne	.L322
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
.L344:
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
	je	.L348
.L355:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L348:
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	.L355
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movq	%rdi, %rsi
	movq	%rax, %rdi
	movl	%edx, 12(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L358
	xorl	%eax, %eax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L358:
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
.LC36:
	.string	"lyn_f_%s"
	.text
	.p2align 4
	.type	aot_sym.constprop.0, @function
aot_sym.constprop.0:
.LFB114:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rsi, %rcx
	movq	%rdi, %rbx
	leaq	.LC36(%rip), %rdx
	movl	$128, %esi
	xorl	%eax, %eax
	call	snprintf@PLT
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L359
	.p2align 4
	.p2align 3
.L362:
	movl	%eax, %edx
	andl	$-33, %edx
	subl	$65, %edx
	cmpb	$25, %dl
	jbe	.L361
	cmpb	$95, %al
	je	.L361
	subl	$48, %eax
	cmpb	$9, %al
	jbe	.L361
	movb	$95, (%rbx)
	.p2align 4
	.p2align 3
.L361:
	movzbl	1(%rbx), %eax
	addq	$1, %rbx
	testb	%al, %al
	jne	.L362
.L359:
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE114:
	.size	aot_sym.constprop.0, .-aot_sym.constprop.0
	.section	.rodata.str1.1
.LC37:
	.string	"setne"
.LC38:
	.string	"setl"
.LC39:
	.string	"setg"
.LC40:
	.string	"setle"
.LC41:
	.string	"setge"
.LC42:
	.string	"sete"
.LC43:
	.string	"unsupported expr"
.LC44:
	.string	"  movq $%lld, %%rax\n"
.LC45:
	.string	"too many strings"
.LC46:
	.string	"  leaq .LS%d(%%rip), %%rax\n"
.LC47:
	.string	"  movq -%d(%%rbp), %%rax\n"
.LC48:
	.string	"  pushq %%rax\n"
	.section	.rodata.str1.8
	.align 8
.LC49:
	.string	"  movq %%rax, %%rsi\n  popq %%rdi\n"
	.section	.rodata.str1.1
.LC50:
	.string	"  call lyn_kernel_i64_add\n"
.LC51:
	.string	"  call lyn_kernel_i64_sub\n"
.LC52:
	.string	"  call lyn_kernel_i64_mul\n"
	.section	.rodata.str1.8
	.align 8
.LC53:
	.string	"  movq %%rdi, %%rax\n  cqto\n  idivq %%rsi\n"
	.align 8
.LC54:
	.string	"  movq %%rax, %%rcx\n  popq %%rax\n  cmpq %%rcx, %%rax\n"
	.align 8
.LC55:
	.string	"  %s %%al\n  movzbq %%al, %%rax\n"
	.align 8
.LC56:
	.string	"  movq %%rax, %%rdi\n  call puts@PLT\n"
	.align 8
.LC57:
	.string	"  movq %%rax, %%rsi\n  leaq .Lfmt(%%rip), %%rdi\n  xorl %%eax, %%eax\n  call printf@PLT\n"
	.section	.rodata.str1.1
.LC58:
	.string	"arity mismatch"
.LC59:
	.string	"user fn >6 args"
.LC60:
	.string	"  popq %%%s\n"
.LC61:
	.string	"  call %s\n"
	.text
	.p2align 4
	.type	aot_expr, @function
aot_expr:
.LFB100:
	.cfi_startproc
	subq	$184, %rsp
	.cfi_def_cfa_offset 192
	movq	%fs:40, %rax
	movq	%rax, 136(%rsp)
	xorl	%eax, %eax
	cmpl	$8, (%rdi)
	ja	.L375
	movl	(%rdi), %eax
	leaq	.L377(%rip), %rdx
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	%rdi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L377:
	.long	.L376-.L377
	.long	.L382-.L377
	.long	.L381-.L377
	.long	.L380-.L377
	.long	.L379-.L377
	.long	.L378-.L377
	.long	.L431-.L377
	.long	.L431-.L377
	.long	.L376-.L377
	.text
	.p2align 4,,10
	.p2align 3
.L376:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L440
	movq	8(%rdi), %rdx
	leaq	.LC44(%rip), %rsi
.L434:
	movq	AF(%rip), %rdi
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	xorl	%eax, %eax
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L431:
	.cfi_restore_state
	movq	152(%rsp), %rbp
	.cfi_restore 6
.L375:
	movq	%rbx, 144(%rsp)
	leaq	.LC43(%rip), %rdi
	movq	%rbp, 152(%rsp)
	movq	%r12, 160(%rsp)
	movq	%r15, 176(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 15, -16
.L383:
	movq	%r14, 168(%rsp)
	.cfi_offset 14, -24
	call	aot_e400
	.p2align 4,,10
	.p2align 3
.L378:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movq	48(%rdi), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC48(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	56(%rbp), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC54(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movzbl	64(%rbp), %eax
	cmpb	$62, %al
	je	.L415
	jg	.L399
	leaq	.LC37(%rip), %rdx
	cmpb	$33, %al
	je	.L398
	cmpb	$60, %al
	leaq	.LC42(%rip), %rdx
	leaq	.LC38(%rip), %rax
	cmove	%rax, %rdx
.L398:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L440
	leaq	.LC55(%rip), %rsi
	jmp	.L434
	.p2align 4,,10
	.p2align 3
.L382:
	movl	AOT_NS(%rip), %eax
	movq	%r14, 168(%rsp)
	leaq	AOT_STRS(%rip), %rbp
	movq	%r15, 176(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	16(%rdi), %r14
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L385
	movq	%rbx, 144(%rsp)
	leaq	AOT_STRS(%rip), %rbp
	.cfi_offset 3, -48
	xorl	%ebx, %ebx
	movq	%r12, 160(%rsp)
	.cfi_offset 12, -32
	movl	%eax, %r12d
	jmp	.L388
	.p2align 4,,10
	.p2align 3
.L386:
	addq	$1, %rbx
	cmpq	%rbx, %r12
	je	.L441
.L388:
	movq	0(%rbp,%rbx,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L386
	movl	%ebx, %r15d
	movq	160(%rsp), %r12
	.cfi_restore 12
	movq	144(%rsp), %rbx
	.cfi_restore 3
.L387:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L442
	movq	AF(%rip), %rdi
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movl	%r15d, %edx
	xorl	%eax, %eax
	movq	168(%rsp), %r14
	.cfi_restore 14
	movq	176(%rsp), %r15
	.cfi_restore 15
	leaq	.LC46(%rip), %rsi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L381:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	movq	16(%rdi), %rdi
	call	aot_loc
	movq	136(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L440
	movq	AF(%rip), %rdi
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	leal	8(,%rax,8), %edx
	xorl	%eax, %eax
	leaq	.LC47(%rip), %rsi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L380:
	.cfi_restore_state
	movq	%rbx, 144(%rsp)
	.cfi_offset 3, -48
	movq	24(%rdi), %rbx
	leaq	.LC17(%rip), %rsi
	movq	%r12, 160(%rsp)
	movq	%rbx, %rdi
	movq	%r15, 176(%rsp)
	.cfi_offset 12, -32
	.cfi_offset 15, -16
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L401
	cmpl	$1, 40(%rbp)
	je	.L443
.L401:
	movq	%rbx, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L444
	movq	24(%rbp), %rdi
	call	find_fn
	movq	%rax, %rcx
	movq	%rax, %r15
	movl	40(%rbp), %eax
	cmpl	32(%rcx), %eax
	jne	.L445
	cmpl	$6, %eax
	jg	.L409
	xorl	%r12d, %r12d
	testl	%eax, %eax
	jle	.L411
.L410:
	movq	32(%rbp), %rax
	movq	(%rax,%r12,8), %rdi
	addq	$1, %r12
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC48(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	40(%rbp), %ebx
	cmpl	%r12d, %ebx
	jg	.L410
	subl	$1, %ebx
	js	.L411
	movl	%ebx, %ebx
	leaq	reg.0(%rip), %rbp
	.p2align 4
	.p2align 3
.L412:
	movq	0(%rbp,%rbx,8), %rdx
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	subq	$1, %rbx
	leaq	.LC60(%rip), %rsi
	call	fprintf@PLT
	testl	%ebx, %ebx
	jns	.L412
.L411:
	movq	8(%r15), %rsi
	movq	%rsp, %rdi
	call	aot_sym.constprop.0
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	movq	%rsp, %rdx
	leaq	.LC61(%rip), %rsi
	call	fprintf@PLT
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L439
	movq	144(%rsp), %rbx
	.cfi_restore 3
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movq	160(%rsp), %r12
	.cfi_restore 12
	movq	176(%rsp), %r15
	.cfi_restore 15
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L379:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	movq	48(%rdi), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC48(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	56(%rbp), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC49(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movzbl	64(%rbp), %eax
	movq	AF(%rip), %rcx
	cmpb	$43, %al
	je	.L446
	cmpb	$45, %al
	je	.L447
	cmpb	$42, %al
	je	.L448
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L440
	movq	152(%rsp), %rbp
	.cfi_restore 6
	leaq	.LC53(%rip), %rsi
	movq	%rcx, %rdi
	xorl	%eax, %eax
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L441:
	.cfi_def_cfa_offset 192
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$256, %r15d
	je	.L449
	movq	144(%rsp), %rbx
	.cfi_restore 3
	movq	160(%rsp), %r12
	.cfi_restore 12
.L385:
	movslq	%r15d, %rax
	movq	%r14, 0(%rbp,%rax,8)
	leal	1(%r15), %eax
	movl	%eax, AOT_NS(%rip)
	jmp	.L387
	.p2align 4,,10
	.p2align 3
.L399:
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC41(%rip), %rdx
	cmpb	$71, %al
	je	.L398
	cmpb	$76, %al
	leaq	.LC42(%rip), %rdx
	leaq	.LC40(%rip), %rax
	cmove	%rax, %rdx
	jmp	.L398
.L443:
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	.cfi_offset 15, -16
	movq	32(%rbp), %rax
	movq	(%rax), %rbx
	movq	%rbx, %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	cmpl	$1, (%rbx)
	je	.L402
	cmpl	$2, 4(%rbx)
	je	.L402
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L439
	leaq	.LC57(%rip), %rsi
.L435:
	movq	144(%rsp), %rbx
	.cfi_restore 3
	movq	152(%rsp), %rbp
	.cfi_restore 6
	xorl	%eax, %eax
	movq	160(%rsp), %r12
	.cfi_restore 12
	movq	176(%rsp), %r15
	.cfi_restore 15
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L448:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	movl	$1, aot_use_kernels(%rip)
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L440
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$26, %edx
	movl	$1, %esi
	leaq	.LC52(%rip), %rdi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fwrite@PLT
	.p2align 4,,10
	.p2align 3
.L446:
	.cfi_restore_state
	movl	$1, aot_use_kernels(%rip)
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L440
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$26, %edx
	movl	$1, %esi
	leaq	.LC50(%rip), %rdi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fwrite@PLT
	.p2align 4,,10
	.p2align 3
.L415:
	.cfi_restore_state
	leaq	.LC39(%rip), %rdx
	jmp	.L398
	.p2align 4,,10
	.p2align 3
.L447:
	movl	$1, aot_use_kernels(%rip)
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L440
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movl	$26, %edx
	movl	$1, %esi
	leaq	.LC51(%rip), %rdi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fwrite@PLT
.L402:
	.cfi_def_cfa_offset 192
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 15, -16
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L439
	leaq	.LC56(%rip), %rsi
	jmp	.L435
.L440:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 15
	movq	%rbx, 144(%rsp)
	movq	%r12, 160(%rsp)
	movq	%r14, 168(%rsp)
	movq	%r15, 176(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L439:
	.cfi_restore 14
	movq	%r14, 168(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L409:
	.cfi_restore_state
	leaq	.LC59(%rip), %rdi
	movq	%r14, 168(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	aot_e400
.L445:
	.cfi_restore_state
	leaq	.LC58(%rip), %rdi
	movq	%r14, 168(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	aot_e400
.L444:
	.cfi_restore_state
	cmpl	$3, 0(%rbp)
	je	.L450
	movq	144(%rsp), %rbx
	.cfi_restore 3
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movq	160(%rsp), %r12
	.cfi_restore 12
	movq	176(%rsp), %r15
	.cfi_restore 15
	jmp	.L375
.L442:
	.cfi_offset 6, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	%rbx, 144(%rsp)
	movq	%r12, 160(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	call	__stack_chk_fail@PLT
.L449:
	leaq	.LC45(%rip), %rdi
	call	aot_e400
.L450:
	.cfi_restore 14
	movq	24(%rbp), %rdi
	jmp	.L383
	.cfi_endproc
.LFE100:
	.size	aot_expr, .-aot_expr
	.section	.rodata.str1.1
.LC62:
	.string	"  movq %%rax, -%d(%%rbp)\n"
.LC63:
	.string	"  leave\n  ret\n"
	.section	.rodata.str1.8
	.align 8
.LC64:
	.string	"  testq %%rax, %%rax\n  jz .L%d\n"
	.section	.rodata.str1.1
.LC65:
	.string	"  jmp .L%d\n.L%d:\n"
.LC66:
	.string	".L%d:\n"
.LC67:
	.string	"for/%% not in AOT yet"
.LC68:
	.string	"match/# not in AOT yet"
.LC69:
	.string	"unsupported stmt"
	.text
	.p2align 4
	.type	aot_stmts, @function
aot_stmts:
.LFB101:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L470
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
	leaq	.L455(%rip), %r12
	pushq	%rbp
	.cfi_def_cfa_offset 40
	.cfi_offset 6, -40
	leaq	(%rdi,%rsi), %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	movq	%rdi, %rbx
.L464:
	movl	(%rbx), %eax
	cmpl	$5, %eax
	ja	.L453
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L455:
	.long	.L459-.L455
	.long	.L458-.L455
	.long	.L458-.L455
	.long	.L457-.L455
	.long	.L456-.L455
	.long	.L454-.L455
	.text
	.p2align 4,,10
	.p2align 3
.L458:
	movq	16(%rbx), %rdi
	call	aot_expr
	movq	8(%rbx), %rdi
	call	aot_loc
	movq	AF(%rip), %rdi
	leaq	.LC62(%rip), %rsi
	leal	8(,%rax,8), %edx
	xorl	%eax, %eax
	call	fprintf@PLT
.L460:
	subq	$-128, %rbx
	cmpq	%rbp, %rbx
	jne	.L464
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
.L459:
	.cfi_restore_state
	movq	16(%rbx), %rdi
	call	aot_expr
	jmp	.L460
	.p2align 4,,10
	.p2align 3
.L454:
	movl	aot_lbl(%rip), %r13d
	movq	AF(%rip), %rdi
	leaq	.LC66(%rip), %rsi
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
	leaq	.LC64(%rip), %rsi
	call	fprintf@PLT
	movl	72(%rbx), %esi
	movq	64(%rbx), %rdi
	call	aot_stmts
	leal	1(%r13), %ecx
	movl	%r13d, %edx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC65(%rip), %rsi
	call	fprintf@PLT
	jmp	.L460
	.p2align 4,,10
	.p2align 3
.L456:
	movl	aot_lbl(%rip), %r13d
	movq	24(%rbx), %rdi
	leal	2(%r13), %eax
	leal	1(%r13), %r14d
	movl	%eax, aot_lbl(%rip)
	call	aot_expr
	movq	AF(%rip), %rdi
	movl	%r13d, %edx
	xorl	%eax, %eax
	leaq	.LC64(%rip), %rsi
	call	fprintf@PLT
	movl	40(%rbx), %esi
	movq	32(%rbx), %rdi
	call	aot_stmts
	movl	%r13d, %ecx
	movl	%r14d, %edx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC65(%rip), %rsi
	call	fprintf@PLT
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L461
	movl	56(%rbx), %esi
	call	aot_stmts
.L461:
	movq	AF(%rip), %rdi
	movl	%r14d, %edx
	leaq	.LC66(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L460
	.p2align 4,,10
	.p2align 3
.L457:
	movq	16(%rbx), %rdi
	call	aot_expr
	movl	$14, %edx
	movq	AF(%rip), %rcx
	movl	$1, %esi
	leaq	.LC63(%rip), %rdi
	call	fwrite@PLT
	jmp	.L460
.L453:
	cmpl	$7, %eax
	je	.L473
	cmpl	$6, %eax
	je	.L474
	leaq	.LC69(%rip), %rdi
	call	aot_e400
	.p2align 4,,10
	.p2align 3
.L474:
	leaq	.LC68(%rip), %rdi
	call	aot_e400
	.p2align 4,,10
	.p2align 3
.L470:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	ret
.L473:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 13, -24
	.cfi_offset 14, -16
	leaq	.LC67(%rip), %rdi
	call	aot_e400
	.cfi_endproc
.LFE101:
	.size	aot_stmts, .-aot_stmts
	.section	.rodata.str1.1
.LC70:
	.string	"  .globl main\nmain:\n"
.LC71:
	.string	"  .globl %s\n%s:\n"
	.section	.rodata.str1.8
	.align 8
.LC72:
	.string	"  pushq %%rbp\n  movq %%rsp, %%rbp\n  subq $512, %%rsp\n"
	.section	.rodata.str1.1
.LC73:
	.string	"  movq %%%s, -%d(%%rbp)\n"
.LC74:
	.string	"  xorl %%eax, %%eax\n"
	.text
	.p2align 4
	.type	aot_emit_fn, @function
aot_emit_fn:
.LFB102:
	.cfi_startproc
	subq	$184, %rsp
	.cfi_def_cfa_offset 192
	movq	%rbp, 160(%rsp)
	.cfi_offset 6, -32
	movq	%rdi, %rbp
	movq	%r13, 176(%rsp)
	.cfi_offset 13, -16
	movq	%fs:40, %r13
	movq	%r13, 136(%rsp)
	movl	%esi, %r13d
	movl	$0, AOT_NL(%rip)
	testl	%esi, %esi
	je	.L476
	movq	AF(%rip), %rcx
	movl	$20, %edx
	movl	$1, %esi
	leaq	.LC70(%rip), %rdi
	call	fwrite@PLT
.L477:
	movq	AF(%rip), %rdi
	leaq	.LC72(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	32(%rbp), %eax
	testl	%eax, %eax
	jle	.L478
	movq	%rbx, 152(%rsp)
	.cfi_offset 3, -40
	xorl	%ebx, %ebx
	movq	%r12, 168(%rsp)
	.cfi_offset 12, -24
	leaq	reg.1(%rip), %r12
.L479:
	movq	%rbx, %rax
	salq	$4, %rax
	addq	24(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_loc
	movq	(%r12,%rbx,8), %rdx
	movq	AF(%rip), %rdi
	leaq	.LC73(%rip), %rsi
	leal	8(,%rax,8), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	leal	1(%rbx), %eax
	cmpl	%eax, 32(%rbp)
	jle	.L487
	addq	$1, %rbx
	cmpq	$6, %rbx
	jne	.L479
.L487:
	movq	152(%rsp), %rbx
	.cfi_restore 3
	movq	168(%rsp), %r12
	.cfi_restore 12
.L478:
	movl	88(%rbp), %esi
	movq	80(%rbp), %rdi
	call	aot_stmts
	testl	%r13d, %r13d
	jne	.L488
.L480:
	movq	AF(%rip), %rcx
	movl	$14, %edx
	movl	$1, %esi
	leaq	.LC63(%rip), %rdi
	call	fwrite@PLT
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L489
	movq	160(%rsp), %rbp
	movq	176(%rsp), %r13
	addq	$184, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L476:
	.cfi_restore_state
	movq	8(%rdi), %rsi
	movq	%rsp, %rdi
	call	aot_sym.constprop.0
	movq	%rsp, %rcx
	movq	%rsp, %rdx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC71(%rip), %rsi
	call	fprintf@PLT
	jmp	.L477
	.p2align 4,,10
	.p2align 3
.L488:
	movq	AF(%rip), %rdi
	leaq	.LC74(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L480
.L489:
	movq	%rbx, 152(%rsp)
	movq	%r12, 168(%rsp)
	.cfi_offset 3, -40
	.cfi_offset 12, -24
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE102:
	.size	aot_emit_fn, .-aot_emit_fn
	.section	.rodata.str1.1
.LC75:
	.string	"main"
.LC76:
	.string	"no main"
.LC77:
	.string	"w"
.LC78:
	.string	"aot open"
.LC79:
	.string	"  .text\n"
	.section	.rodata.str1.8
	.align 8
.LC80:
	.string	"  .section .rodata\n.Lfmt:\n  .string \"%%lld\\n\"\n"
	.section	.rodata.str1.1
.LC81:
	.string	".LS%d:\n  .string \""
.LC82:
	.string	"\\n"
.LC83:
	.string	"\"\n"
	.text
	.p2align 4
	.type	aot_emit_all, @function
aot_emit_all:
.LFB105:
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
	movl	nfns(%rip), %eax
	testl	%eax, %eax
	jle	.L491
	movq	fns(%rip), %rbx
	leaq	(%rax,%rax,2), %rbp
	movq	%rdi, %r12
	xorl	%r13d, %r13d
	salq	$5, %rbp
	addq	%rbx, %rbp
	.p2align 4
	.p2align 3
.L493:
	movq	8(%rbx), %rdi
	leaq	.LC75(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbx, %r13
	addq	$96, %rbx
	cmpq	%rbx, %rbp
	jne	.L493
	testq	%r13, %r13
	je	.L491
	leaq	.LC77(%rip), %rsi
	movq	%r12, %rdi
	movl	$0, AOT_NS(%rip)
	movl	$1, aot_lbl(%rip)
	movl	$0, aot_use_kernels(%rip)
	call	fopen@PLT
	movq	%rax, AF(%rip)
	testq	%rax, %rax
	je	.L523
	movl	$8, %edx
	movq	%rax, %rcx
	movl	$1, %esi
	leaq	.LC79(%rip), %rdi
	call	fwrite@PLT
	movl	nfns(%rip), %edx
	testl	%edx, %edx
	jle	.L496
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L498:
	movq	fns(%rip), %r12
	leaq	.LC75(%rip), %rsi
	addq	%rbp, %r12
	movq	8(%r12), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L497
	xorl	%esi, %esi
	movq	%r12, %rdi
	call	aot_emit_fn
.L497:
	addl	$1, %ebx
	addq	$96, %rbp
	cmpl	%ebx, nfns(%rip)
	jg	.L498
.L496:
	movl	$1, %esi
	movq	%r13, %rdi
	call	aot_emit_fn
	movq	AF(%rip), %rdi
	leaq	.LC80(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	AOT_NS(%rip), %eax
	testl	%eax, %eax
	jle	.L499
	xorl	%ebp, %ebp
	leaq	AOT_STRS(%rip), %r12
	.p2align 4
	.p2align 3
.L506:
	movq	AF(%rip), %rdi
	movl	%ebp, %edx
	leaq	.LC81(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	(%r12,%rbp,8), %rbx
	movzbl	(%rbx), %eax
	testb	%al, %al
	jne	.L505
	jmp	.L500
	.p2align 4,,10
	.p2align 3
.L503:
	call	fputc@PLT
	movzbl	1(%rbx), %eax
	addq	$1, %rbx
	testb	%al, %al
	je	.L500
.L505:
	cmpb	$92, %al
	je	.L508
	cmpb	$34, %al
	je	.L508
.L501:
	movsbl	(%rbx), %edi
	movq	AF(%rip), %rsi
	cmpb	$10, %dil
	jne	.L503
	movq	%rsi, %rcx
	movl	$2, %edx
	movl	$1, %esi
	addq	$1, %rbx
	leaq	.LC82(%rip), %rdi
	call	fwrite@PLT
	movzbl	(%rbx), %eax
	testb	%al, %al
	jne	.L505
	.p2align 4
	.p2align 3
.L500:
	movq	AF(%rip), %rcx
	movl	$2, %edx
	movl	$1, %esi
	leaq	.LC83(%rip), %rdi
	addq	$1, %rbp
	call	fwrite@PLT
	cmpl	%ebp, AOT_NS(%rip)
	jg	.L506
.L499:
	movq	AF(%rip), %rdi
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
	jmp	fclose@PLT
	.p2align 4,,10
	.p2align 3
.L508:
	.cfi_restore_state
	movq	AF(%rip), %rsi
	movl	$92, %edi
	call	fputc@PLT
	jmp	.L501
.L491:
	leaq	.LC76(%rip), %rdi
	call	aot_e400
.L523:
	leaq	.LC78(%rip), %rdi
	call	die
	.cfi_endproc
.LFE105:
	.size	aot_emit_all, .-aot_emit_all
	.section	.rodata.str1.1
.LC84:
	.string	"S"
	.section	.rodata.str1.8
	.align 8
.LC85:
	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
	.text
	.p2align 4
	.type	mk_wire.constprop.0, @function
mk_wire.constprop.0:
.LFB115:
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
	leaq	.LC84(%rip), %r9
	leaq	.LC85(%rip), %rdx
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
.LFE115:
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
	jmp	.L529
	.p2align 4,,10
	.p2align 3
.L534:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L528:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L527:
	leal	1(%rdx), %eax
	addl	$8, %ebp
	movl	%eax, 8(%rbx)
	movb	%r12b, (%rdi,%rdx)
	cmpl	$64, %ebp
	je	.L533
.L529:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%r13, %r12
	movl	%ebp, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r12
	cmpl	%eax, %edx
	jl	.L527
	testl	%eax, %eax
	jne	.L534
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L528
	.p2align 4,,10
	.p2align 3
.L533:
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
.LC86:
	.string	"."
.LC87:
	.string	"LYN_ROOT"
.LC88:
	.string	"HOME"
	.text
	.p2align 4
	.type	lyn_root, @function
lyn_root:
.LFB57:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	leaq	.LC87(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L536
	cmpb	$0, (%rax)
	jne	.L535
.L536:
	leaq	.LC88(%rip), %rdi
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	call	getenv@PLT
	testq	%rax, %rax
	je	.L539
	leaq	.LC88(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	14(%rax), %rdi
.L538:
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
.L535:
	.cfi_def_cfa_offset 32
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L539:
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	movl	$15, %edi
	leaq	.LC86(%rip), %rbp
	jmp	.L538
	.cfi_endproc
.LFE57:
	.size	lyn_root, .-lyn_root
	.section	.rodata.str1.1
.LC89:
	.string	"line %d: unterminated string"
.LC90:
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
	jnb	.L645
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
	jmp	.L546
	.p2align 4,,10
	.p2align 3
.L704:
	movl	$8388627, %edx
	movsbl	%cl, %ebx
	btq	%rax, %rdx
	jnc	.L550
	movq	%r13, src_i(%rip)
	movq	%r13, %rbp
	cmpb	$10, %cl
	je	.L703
.L547:
	cmpq	%r14, %rbp
	jnb	.L694
.L546:
	leaq	(%r15,%rbp), %r12
	leaq	1(%rbp), %r13
	movzbl	(%r12), %ecx
	leal	-9(%rcx), %eax
	cmpb	$23, %al
	jbe	.L704
	movzbl	%cl, %ebx
	cmpb	$47, %cl
	jne	.L550
	cmpq	%r14, %r13
	jnb	.L550
	cmpb	$47, (%r15,%r13)
	je	.L705
.L550:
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
	jne	.L706
	testw	$2048, %di
	jne	.L707
	cmpl	$34, %ebx
	je	.L708
	cmpl	$58, %ebx
	je	.L709
	cmpl	$61, %ebx
	je	.L710
	cmpl	$33, %ebx
	je	.L711
	cmpl	$60, %ebx
	je	.L712
	cmpl	$62, %ebx
	je	.L713
	cmpl	$45, %ebx
	jne	.L615
	cmpq	%r14, %r13
	jnb	.L616
	cmpb	$62, (%r15,%r13)
	je	.L617
.L616:
	movl	$31, %eax
	jmp	.L606
	.p2align 4,,10
	.p2align 3
.L706:
	movl	12(%rsp), %r11d
	movq	%r13, %rax
	xorl	%ebx, %ebx
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L557:
	cmpq	%r14, %rax
	jnb	.L714
.L560:
	movzbl	(%r15,%rax), %edi
	movq	%rdi, %rcx
	testb	$8, (%r9,%rdi,2)
	jne	.L564
	cmpb	$95, %dil
	jne	.L700
	addq	$1, %rax
	movl	%edx, %r10d
	cmpq	%r14, %rax
	jb	.L560
.L714:
	testb	$8, -2(%r9)
	jne	.L557
.L700:
	testb	%bl, %bl
	je	.L566
	movl	%r11d, line_no(%rip)
.L566:
	testb	%r10b, %r10b
	je	.L563
	movq	%rax, src_i(%rip)
	movq	%rax, %r13
.L563:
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
	jb	.L546
.L694:
	movq	72(%rsp), %rbx
	.cfi_restore 3
	movq	88(%rsp), %r12
	.cfi_restore 12
	movq	96(%rsp), %r13
	.cfi_restore 13
	movq	112(%rsp), %r15
	.cfi_restore 15
.L545:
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
.L564:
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
	jmp	.L557
	.p2align 4,,10
	.p2align 3
.L709:
	cmpq	%r14, %r13
	jnb	.L602
	cmpb	$61, (%r15,%r13)
	je	.L715
.L602:
	movl	$11, %eax
.L606:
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
	jmp	.L547
	.p2align 4,,10
	.p2align 3
.L710:
	cmpq	%r14, %r13
	jnb	.L604
	cmpb	$61, (%r15,%r13)
	je	.L605
.L644:
	movl	$27, %eax
	jmp	.L606
	.p2align 4,,10
	.p2align 3
.L707:
	subl	$48, %ebx
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	movq	%r13, %rbp
	movslq	%ebx, %rbx
	jmp	.L570
	.p2align 4,,10
	.p2align 3
.L717:
	subl	$48, %ebx
	movl	$1, %edx
	movslq	%ebx, %rbx
.L572:
	addq	%rdi, %rbx
.L570:
	cmpq	%r14, %rbp
	jnb	.L716
	movzbl	(%r15,%rbp), %edi
	movq	%rdi, %rax
	testb	$8, 1(%r9,%rdi,2)
	je	.L702
	leaq	(%rbx,%rbx,4), %rdi
	addq	$1, %rbp
	movzbl	%al, %ebx
	addq	%rdi, %rdi
	cmpb	$10, %al
	jne	.L717
	addl	$1, %ecx
	movl	$1, %esi
	movl	$1, %edx
	movq	$-38, %rbx
	jmp	.L572
	.p2align 4,,10
	.p2align 3
.L702:
	testb	%sil, %sil
	je	.L575
	movl	%ecx, line_no(%rip)
.L575:
	testb	%dl, %dl
	je	.L718
	movq	%rbp, src_i(%rip)
.L577:
	movl	$2, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rbx, 48(%rsp)
.L695:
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
	jmp	.L547
	.p2align 4,,10
	.p2align 3
.L703:
	addl	$1, 12(%rsp)
	movl	12(%rsp), %eax
	movl	%eax, line_no(%rip)
	jmp	.L547
	.p2align 4,,10
	.p2align 3
.L708:
	cmpq	%r14, %r13
	jnb	.L584
	movl	12(%rsp), %esi
	movq	%r13, %rbx
	movl	$1, %edi
	jmp	.L583
	.p2align 4,,10
	.p2align 3
.L585:
	cmpb	$10, %al
	leal	1(%rsi), %ecx
	movq	%rbp, %rbx
	cmove	%ecx, %esi
	cmove	%edi, %edx
.L588:
	cmpq	%r14, %rbx
	jnb	.L719
.L583:
	leaq	(%r15,%rbx), %rcx
	leaq	1(%rbx), %rbp
	movzbl	(%rcx), %eax
	cmpb	$34, %al
	je	.L720
	cmpb	$92, %al
	jne	.L585
	cmpq	%r14, %rbp
	jnb	.L721
	addq	$2, %rbx
	cmpb	$10, (%r15,%rbp)
	jne	.L588
	addl	$1, %esi
	movl	$1, %edx
	cmpq	%r14, %rbx
	jb	.L583
.L719:
	testb	%dl, %dl
	je	.L594
	movl	%esi, line_no(%rip)
.L594:
	movq	%rbx, src_i(%rip)
.L584:
	movl	12(%rsp), %esi
	leaq	.LC89(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L720:
	testb	%dl, %dl
	je	.L591
	movl	%esi, line_no(%rip)
.L591:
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
	je	.L722
.L593:
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	aalloc
	movq	%rax, %r9
	movzbl	0(%r13), %eax
	testb	%al, %al
	je	.L653
	movl	$1, %edx
	xorl	%edi, %edi
	movl	$9, %r11d
	jmp	.L600
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L596:
	movb	%al, -1(%r9,%rdx)
	movzbl	(%rsi), %eax
	movq	%rcx, %rdi
	testb	%al, %al
	je	.L723
.L656:
	addq	$1, %rdx
.L600:
	leaq	1(%rdi), %rcx
	leaq	0(%r13,%rcx), %rsi
	cmpb	$92, %al
	jne	.L596
	movzbl	(%rsi), %r10d
	testb	%r10b, %r10b
	je	.L596
	movl	$10, %eax
	cmpb	$110, %r10b
	je	.L599
	cmpb	$116, %r10b
	movl	%r10d, %eax
	cmove	%r11d, %eax
.L599:
	addq	$2, %rdi
	movb	%al, -1(%r9,%rdx)
	leaq	0(%r13,%rdi), %rsi
	movzbl	(%rsi), %eax
	testb	%al, %al
	jne	.L656
	.p2align 4
	.p2align 3
.L723:
	addq	%r9, %rdx
.L595:
	movb	$0, (%rdx)
	movl	$3, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L695
.L604:
	subl	$33, %ecx
	cmpb	$93, %cl
	ja	.L619
	leaq	.L621(%rip), %rsi
	movzbl	%cl, %ecx
	movslq	(%rsi,%rcx,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L621:
	.long	.L608-.L621
	.long	.L619-.L621
	.long	.L642-.L621
	.long	.L619-.L621
	.long	.L641-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L640-.L621
	.long	.L639-.L621
	.long	.L638-.L621
	.long	.L637-.L621
	.long	.L636-.L621
	.long	.L616-.L621
	.long	.L634-.L621
	.long	.L633-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L602-.L621
	.long	.L631-.L621
	.long	.L610-.L621
	.long	.L644-.L621
	.long	.L613-.L621
	.long	.L627-.L621
	.long	.L626-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L625-.L621
	.long	.L619-.L621
	.long	.L624-.L621
	.long	.L623-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L619-.L621
	.long	.L657-.L621
	.long	.L619-.L621
	.long	.L622-.L621
	.long	.L620-.L621
	.text
	.p2align 4,,10
	.p2align 3
.L711:
	cmpq	%r14, %r13
	jnb	.L604
	cmpb	$61, (%r15,%r13)
	je	.L724
.L608:
	movl	$34, %eax
	jmp	.L606
	.p2align 4,,10
	.p2align 3
.L712:
	cmpq	%r14, %r13
	jnb	.L610
	cmpb	$61, (%r15,%r13)
	je	.L611
.L610:
	movl	$21, %eax
	jmp	.L606
.L713:
	cmpq	%r14, %r13
	jnb	.L613
	cmpb	$61, (%r15,%r13)
	je	.L614
.L613:
	movl	$20, %eax
	jmp	.L606
.L636:
	movl	$10, %eax
	jmp	.L606
.L633:
	movl	$33, %eax
	jmp	.L606
.L634:
	movl	$13, %eax
	jmp	.L606
.L637:
	movl	$30, %eax
	jmp	.L606
.L638:
	movl	$32, %eax
	jmp	.L606
.L641:
	movl	$18, %eax
	jmp	.L606
.L642:
	movl	$15, %eax
	jmp	.L606
.L631:
	movl	$12, %eax
	jmp	.L606
.L627:
	movl	$16, %eax
	jmp	.L606
.L620:
	movl	$19, %eax
	jmp	.L606
.L622:
	movl	$7, %eax
	jmp	.L606
.L623:
	movl	$17, %eax
	jmp	.L606
.L624:
	movl	$9, %eax
	jmp	.L606
.L625:
	movl	$8, %eax
	jmp	.L606
.L626:
	movl	$14, %eax
	jmp	.L606
.L724:
	addq	$2, %rbp
	movl	$24, 32(%rsp)
	movq	%rbp, src_i(%rip)
	.p2align 4
	.p2align 3
.L696:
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
	jmp	.L547
.L611:
	addq	$2, %rbp
	movl	$25, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L696
.L614:
	addq	$2, %rbp
	movl	$26, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L696
.L718:
	movq	%r13, %rbp
	jmp	.L577
.L617:
	addq	$2, %rbp
	movl	$29, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L696
.L615:
	cmpl	$38, %ebx
	jne	.L618
	cmpq	%r14, %r13
	jnb	.L619
	cmpb	$38, (%r15,%r13)
	je	.L725
.L619:
	movl	12(%rsp), %esi
	movl	%ebx, %edx
	leaq	.LC90(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L618:
	cmpl	$124, %ebx
	jne	.L604
	cmpq	%r14, %r13
	jnb	.L619
	cmpb	$124, (%r15,%r13)
	jne	.L619
	addq	$2, %rbp
	movl	$36, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L696
.L705:
	movq	src_i(%rip), %rcx
	cmpq	%r14, %rcx
	jnb	.L694
	movq	%rcx, %rax
	xorl	%edx, %edx
	jmp	.L553
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L555:
	addq	$1, %rax
	movl	$1, %edx
	cmpq	%rax, %r14
	je	.L726
	movq	%rax, %rbp
.L553:
	cmpb	$10, (%r15,%rax)
	jne	.L555
	testb	%dl, %dl
	je	.L658
	movq	%rbp, src_i(%rip)
	jmp	.L547
.L722:
	addl	$1, line_no(%rip)
	jmp	.L593
.L716:
	testb	$8, -1(%r9)
	je	.L702
	leaq	(%rbx,%rbx,4), %rdi
	movq	$-49, %rbx
	addq	%rdi, %rdi
	jmp	.L572
.L715:
	addq	$2, %rbp
	movl	$28, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L696
.L605:
	addq	$2, %rbp
	movl	$23, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L696
.L725:
	addq	$2, %rbp
	movl	$35, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L696
.L658:
	movq	%rcx, %rbp
	jmp	.L547
.L653:
	movq	%r9, %rdx
	jmp	.L595
.L726:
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
	jmp	.L545
.L640:
	.cfi_restore_state
	movl	$4, %eax
	jmp	.L606
.L657:
	movl	$6, %eax
	jmp	.L606
.L721:
	testb	%dl, %dl
	je	.L587
	movl	%esi, line_no(%rip)
.L587:
	movq	%rbp, src_i(%rip)
	jmp	.L584
.L639:
	movl	$5, %eax
	jmp	.L606
.L645:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movl	$1, 12(%rsp)
	jmp	.L545
	.cfi_endproc
.LFE33:
	.size	lex_all, .-lex_all
	.section	.rodata.str1.1
.LC91:
	.string	"compile cmp"
	.section	.rodata.str1.8
	.align 8
.LC92:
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
	ja	.L810
	movl	(%rsi), %eax
	leaq	.L730(%rip), %rdx
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L730:
	.long	.L729-.L730
	.long	.L735-.L730
	.long	.L734-.L730
	.long	.L733-.L730
	.long	.L732-.L730
	.long	.L731-.L730
	.long	.L810-.L730
	.long	.L810-.L730
	.long	.L729-.L730
	.text
	.p2align 4,,10
	.p2align 3
.L729:
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	(%rdi), %rdi
	cmpl	%eax, %edx
	jl	.L749
	testl	%eax, %eax
	je	.L791
	addl	%eax, %eax
	movslq	%eax, %rsi
.L750:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L749:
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
.L810:
	.cfi_restore_state
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
.L728:
	leaq	.LC92(%rip), %rdi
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
.L735:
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
	jl	.L741
	testl	%eax, %eax
	jne	.L816
	movl	$256, %esi
	movl	$256, %eax
.L742:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L741:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$2, (%rdi,%rdx)
	movl	24(%rbx), %eax
	movq	16(%rbp), %r14
	movq	16(%rbx), %r12
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L743
	movq	%r13, 32(%rsp)
	xorl	%ebp, %ebp
	.cfi_offset 13, -32
	movl	%eax, %r13d
	jmp	.L746
	.p2align 4,,10
	.p2align 3
.L744:
	addq	$1, %rbp
	cmpq	%rbp, %r13
	je	.L817
.L746:
	movq	(%r12,%rbp,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L744
	movq	32(%rsp), %r13
	.cfi_restore 13
	movslq	%ebp, %rsi
.L745:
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
.L734:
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
	jle	.L818
	movq	16(%rsi), %r14
	movl	%eax, %r12d
	xorl	%ebp, %ebp
	jmp	.L753
	.p2align 4,,10
	.p2align 3
.L751:
	addq	$1, %rbp
	cmpq	%rbp, %r12
	je	.L819
.L753:
	movq	0(%r13,%rbp,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L751
	movslq	%ebp, %rbp
.L752:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L757
	testl	%eax, %eax
	jne	.L820
	movl	$256, %esi
	movl	$256, %eax
.L758:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L757:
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
.L732:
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
	ja	.L759
	movzbl	%al, %eax
	leaq	CSWTCH.363(%rip), %rdx
	movzbl	(%rdx,%rax), %ebp
.L759:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L760
	testl	%eax, %eax
	jne	.L821
	movl	$256, %esi
	movl	$256, %eax
.L761:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L760:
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
.L731:
	.cfi_restore_state
	movq	48(%rsi), %rsi
	call	compile_expr
	movq	56(%rbp), %rsi
	movq	%rbx, %rdi
	call	compile_expr
	movzbl	64(%rbp), %eax
	subl	$33, %eax
	cmpb	$43, %al
	ja	.L763
	leaq	.L765(%rip), %rdx
	movzbl	%al, %eax
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L765:
	.long	.L770-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L769-.L765
	.long	.L768-.L765
	.long	.L767-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L766-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L763-.L765
	.long	.L764-.L765
	.text
	.p2align 4,,10
	.p2align 3
.L733:
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
	movq	24(%rsi), %r12
	leaq	.LC17(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L783
	cmpl	$1, 40(%rbp)
	je	.L822
.L783:
	leaq	.LC25(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L728
	cmpl	$2, 40(%rbp)
	jne	.L728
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
	jl	.L786
	testl	%eax, %eax
	je	.L802
	addl	%eax, %eax
	movslq	%eax, %rsi
.L787:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L786:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$8, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
.L727:
	movq	8(%rsp), %rbx
	.cfi_restore 3
	movq	16(%rsp), %rbp
	.cfi_restore 6
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L817:
	.cfi_def_cfa_offset 64
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	32(%rsp), %r13
	.cfi_restore 13
.L743:
	movl	28(%rbx), %eax
	cmpl	%eax, %r15d
	jl	.L747
	testl	%eax, %eax
	je	.L790
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$3, %rsi
.L748:
	movl	%eax, 28(%rbx)
	movq	%r12, %rdi
	call	realloc@PLT
	movl	24(%rbx), %r15d
	movq	%rax, 16(%rbx)
	movq	%rax, %r12
.L747:
	movslq	%r15d, %rsi
	leal	1(%r15), %eax
	movq	%r14, (%r12,%rsi,8)
	movl	%eax, 24(%rbx)
	jmp	.L745
	.p2align 4,,10
	.p2align 3
.L791:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L750
	.p2align 4,,10
	.p2align 3
.L802:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L787
	.p2align 4,,10
	.p2align 3
.L819:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$63, %r15d
	jg	.L823
.L755:
	movslq	%r15d, %rbp
	leal	1(%r15), %r12d
	movq	%r14, 0(%r13,%rbp,8)
	movl	%r12d, 40(%rbx)
	jmp	.L752
.L763:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC91(%rip), %rdi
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
.L816:
	.cfi_restore 13
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L742
	.p2align 4,,10
	.p2align 3
.L821:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L761
	.p2align 4,,10
	.p2align 3
.L820:
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L758
	.p2align 4,,10
	.p2align 3
.L822:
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
	jl	.L784
	testl	%eax, %eax
	je	.L801
	addl	%eax, %eax
	movslq	%eax, %rsi
.L785:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L784:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$7, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
	jmp	.L727
.L764:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L779
	testl	%eax, %eax
	je	.L799
	addl	%eax, %eax
	movslq	%eax, %rsi
.L780:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L779:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$15, (%rdi,%rdx)
	jmp	.L727
.L770:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L773
	testl	%eax, %eax
	je	.L796
	addl	%eax, %eax
	movslq	%eax, %rsi
.L774:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L773:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$12, (%rdi,%rdx)
	jmp	.L727
.L766:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L781
	testl	%eax, %eax
	je	.L800
	addl	%eax, %eax
	movslq	%eax, %rsi
.L782:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L781:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$16, (%rdi,%rdx)
	jmp	.L727
.L767:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L777
	testl	%eax, %eax
	je	.L798
	addl	%eax, %eax
	movslq	%eax, %rsi
.L778:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L777:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$14, (%rdi,%rdx)
	jmp	.L727
.L768:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L771
	testl	%eax, %eax
	je	.L795
	addl	%eax, %eax
	movslq	%eax, %rsi
.L772:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L771:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$11, (%rdi,%rdx)
	jmp	.L727
.L769:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L775
	testl	%eax, %eax
	je	.L797
	addl	%eax, %eax
	movslq	%eax, %rsi
.L776:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L775:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$13, (%rdi,%rdx)
	jmp	.L727
	.p2align 4,,10
	.p2align 3
.L790:
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	$256, %esi
	movl	$32, %eax
	jmp	.L748
.L818:
	.cfi_offset 13, -32
	testq	%r13, %r13
	jne	.L811
	movl	$8, %esi
	movl	$64, %edi
	call	calloc@PLT
	movq	%rax, 32(%rbx)
	movq	%rax, %r13
.L811:
	movq	16(%rbp), %r14
	jmp	.L755
.L796:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L774
.L800:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L782
.L798:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L778
.L795:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L772
.L797:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L776
.L799:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L780
.L801:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L785
.L823:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	.LC5(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE82:
	.size	compile_expr, .-compile_expr
	.section	.rodata.str1.1
.LC93:
	.string	"locals"
	.section	.rodata.str1.8
	.align 8
.LC94:
	.string	"compile: stmt kind %d use eval"
	.text
	.p2align 4
	.type	compile_stmts, @function
compile_stmts:
.LFB84:
	.cfi_startproc
	testl	%edx, %edx
	jle	.L908
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movl	%edx, %edx
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	salq	$7, %rdx
	leaq	.L828(%rip), %r14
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
.L879:
	movl	0(%rbp), %esi
	cmpl	$5, %esi
	ja	.L826
	movslq	(%r14,%rsi,4), %rax
	addq	%r14, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L828:
	.long	.L830-.L828
	.long	.L831-.L828
	.long	.L831-.L828
	.long	.L830-.L828
	.long	.L829-.L828
	.long	.L827-.L828
	.text
	.p2align 4,,10
	.p2align 3
.L831:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movq	8(%rbp), %rax
	movq	32(%r13), %r15
	movq	%rax, 8(%rsp)
	movl	40(%r13), %eax
	movl	%eax, 28(%rsp)
	testl	%eax, %eax
	jle	.L832
	movl	%eax, %ebx
	xorl	%r12d, %r12d
	jmp	.L835
	.p2align 4,,10
	.p2align 3
.L833:
	addq	$1, %r12
	cmpq	%r12, %rbx
	je	.L912
.L835:
	movq	(%r15,%r12,8), %rdi
	movq	8(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L833
	movslq	%r12d, %rbx
.L834:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L840
	testl	%eax, %eax
	je	.L880
	addl	%eax, %eax
	movslq	%eax, %rsi
.L841:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L840:
	leal	1(%rdx), %eax
	xorl	%r12d, %r12d
	movl	%eax, 8(%r13)
	movb	$18, (%rdi,%rdx)
	jmp	.L844
	.p2align 4,,10
	.p2align 3
.L913:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L843:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L842:
	leal	1(%rdx), %eax
	addl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	%r15b, (%rdi,%rdx)
	cmpl	$64, %r12d
	je	.L845
.L844:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	%rbx, %r15
	movl	%r12d, %ecx
	movq	0(%r13), %rdi
	sarq	%cl, %r15
	cmpl	%eax, %edx
	jl	.L842
	testl	%eax, %eax
	jne	.L913
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L843
	.p2align 4,,10
	.p2align 3
.L830:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movl	0(%rbp), %edx
	testl	%edx, %edx
	jne	.L845
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	jne	.L914
.L846:
	movq	24(%rax), %rdi
	leaq	.LC17(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L915
	.p2align 4
	.p2align 3
.L845:
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L879
.L922:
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
.L827:
	.cfi_restore_state
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	movslq	8(%r13), %r15
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L865
	testl	%eax, %eax
	je	.L888
	addl	%eax, %eax
	movslq	%eax, %rsi
.L866:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L865:
	leal	1(%rdx), %eax
	movl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L870
	.p2align 4,,10
	.p2align 3
.L916:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L868:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L867:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %r12d
	je	.L869
	movslq	8(%r13), %rdx
.L870:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L867
	testl	%eax, %eax
	jne	.L916
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L868
	.p2align 4,,10
	.p2align 3
.L829:
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L851
	testl	%eax, %eax
	je	.L884
	addl	%eax, %eax
	movslq	%eax, %rsi
.L852:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L851:
	leal	1(%rdx), %eax
	movl	$8, %ebx
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movslq	%r12d, %rdx
	jmp	.L856
	.p2align 4,,10
	.p2align 3
.L917:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L854:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L853:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %ebx
	je	.L855
	movslq	8(%r13), %rdx
.L856:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L853
	testl	%eax, %eax
	jne	.L917
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L854
	.p2align 4,,10
	.p2align 3
.L912:
	cmpl	$63, 28(%rsp)
	jg	.L918
.L837:
	movslq	28(%rsp), %rbx
	movq	8(%rsp), %rcx
	movq	%rcx, (%r15,%rbx,8)
	leal	1(%rbx), %r15d
	movl	%r15d, 40(%r13)
	jmp	.L834
	.p2align 4,,10
	.p2align 3
.L855:
	movl	40(%rbp), %edx
	movq	32(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L919
.L857:
	leal	1(%rdx), %eax
	movl	$8, %r15d
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L861
	.p2align 4,,10
	.p2align 3
.L921:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L860:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L859:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	movslq	8(%r13), %rdx
	subl	$1, %r15d
	je	.L920
.L861:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L859
	testl	%eax, %eax
	jne	.L921
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L860
	.p2align 4,,10
	.p2align 3
.L919:
	testl	%eax, %eax
	je	.L886
	addl	%eax, %eax
	movslq	%eax, %rsi
.L858:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L857
	.p2align 4,,10
	.p2align 3
.L920:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L862:
	movq	0(%r13), %rax
	movq	%rdx, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L862
	movq	48(%rbp), %rsi
	testq	%rsi, %rsi
	je	.L863
	movl	56(%rbp), %edx
	movq	%r13, %rdi
	call	compile_stmts
.L863:
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L864:
	movl	%r15d, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdx
	addl	$8, %r15d
	sarq	%cl, %rdx
	movb	%dl, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %r15d
	jne	.L864
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L879
	jmp	.L922
	.p2align 4,,10
	.p2align 3
.L869:
	movl	72(%rbp), %edx
	movq	64(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L923
.L871:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movl	$8, %edx
	movslq	%r12d, %rax
	jmp	.L876
	.p2align 4,,10
	.p2align 3
.L924:
	addl	%ecx, %ecx
	movslq	%ecx, %rsi
.L874:
	movl	%ecx, 12(%r13)
	movl	%edx, 8(%rsp)
	call	realloc@PLT
	movl	8(%rsp), %edx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	movslq	8(%r13), %rax
.L873:
	leal	1(%rax), %ecx
	movl	%ecx, 8(%r13)
	movb	$0, (%rdi,%rax)
	subl	$1, %edx
	je	.L875
	movslq	8(%r13), %rax
.L876:
	movl	12(%r13), %ecx
	movq	0(%r13), %rdi
	cmpl	%eax, %ecx
	jg	.L873
	testl	%ecx, %ecx
	jne	.L924
	movl	$256, %esi
	movl	$256, %ecx
	jmp	.L874
	.p2align 4,,10
	.p2align 3
.L923:
	testl	%eax, %eax
	je	.L890
	addl	%eax, %eax
	movslq	%eax, %rsi
.L872:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L871
	.p2align 4,,10
	.p2align 3
.L875:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L877:
	movq	0(%r13), %rax
	movq	%r15, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L877
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L878:
	movl	%edx, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdi
	addl	$8, %edx
	sarq	%cl, %rdi
	movb	%dil, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %edx
	jne	.L878
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L879
	jmp	.L922
	.p2align 4,,10
	.p2align 3
.L890:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L872
	.p2align 4,,10
	.p2align 3
.L886:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L858
	.p2align 4,,10
	.p2align 3
.L888:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L866
	.p2align 4,,10
	.p2align 3
.L880:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L841
	.p2align 4,,10
	.p2align 3
.L884:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L852
	.p2align 4,,10
	.p2align 3
.L914:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L847
	testl	%eax, %eax
	jne	.L925
	movl	$256, %esi
	movl	$256, %eax
.L848:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L847:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	movl	0(%rbp), %eax
	testl	%eax, %eax
	jne	.L845
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	je	.L846
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L879
	jmp	.L922
.L915:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L849
	testl	%eax, %eax
	jne	.L926
	movl	$256, %esi
	movl	$256, %eax
.L850:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L849:
	leal	1(%rdx), %eax
	subq	$-128, %rbp
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	cmpq	16(%rsp), %rbp
	jne	.L879
	jmp	.L922
.L925:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L848
.L908:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	ret
.L832:
	.cfi_def_cfa_offset 96
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	testq	%r15, %r15
	jne	.L837
	movl	$8, %esi
	movl	$64, %edi
	call	calloc@PLT
	movq	%rax, 32(%r13)
	movq	%rax, %r15
	jmp	.L837
.L926:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L850
.L826:
	leaq	.LC94(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L918:
	leaq	.LC93(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE84:
	.size	compile_stmts, .-compile_stmts
	.section	.rodata.str1.1
.LC95:
	.string	"line %d: ident"
.LC96:
	.string	"Unit"
.LC97:
	.string	"Int"
.LC98:
	.string	"Str"
.LC99:
	.string	"Bool"
.LC100:
	.string	"Float"
.LC101:
	.string	"List"
.LC102:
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
	jne	.L970
	movq	8(%rax), %rbx
	leal	1(%r13), %eax
	movl	%eax, tp(%rip)
	movzbl	(%rbx), %r15d
	cmpl	$85, %r15d
	jne	.L930
	cmpb	$0, 1(%rbx)
	jne	.L930
.L932:
	xorl	%r12d, %r12d
.L927:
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
.L930:
	.cfi_restore_state
	leaq	.LC96(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L932
	cmpl	$73, %r15d
	jne	.L934
	cmpb	$0, 1(%rbx)
	je	.L927
.L934:
	leaq	.LC97(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L927
	cmpl	$83, %r15d
	jne	.L937
	cmpb	$0, 1(%rbx)
	je	.L938
.L937:
	leaq	.LC98(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L938
	cmpl	$66, %r15d
	jne	.L940
	cmpb	$0, 1(%rbx)
	je	.L941
.L940:
	leaq	.LC99(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L941
	cmpl	$70, %r15d
	jne	.L943
	cmpb	$0, 1(%rbx)
	jne	.L943
.L944:
	movl	$4, %r12d
	jmp	.L927
	.p2align 4,,10
	.p2align 3
.L943:
	leaq	.LC100(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L944
	cmpl	$76, %r15d
	jne	.L950
	cmpb	$0, 1(%rbx)
	je	.L946
.L950:
	leaq	.LC101(%rip), %rsi
	movq	%rbx, %rdi
	movl	$6, %r12d
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L927
.L946:
	cmpl	$8, 32(%r14,%rbp)
	je	.L971
.L947:
	movl	$5, %r12d
	jmp	.L927
	.p2align 4,,10
	.p2align 3
.L938:
	movl	$2, %r12d
	jmp	.L927
	.p2align 4,,10
	.p2align 3
.L941:
	movl	$3, %r12d
	jmp	.L927
.L971:
	addl	$2, %r13d
	movl	%r13d, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %r14
	movl	(%r14), %ecx
	cmpl	$9, %ecx
	jne	.L972
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L947
.L970:
	movl	24(%rax), %esi
	leaq	.LC95(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L972:
	movl	24(%r14), %esi
	movl	$9, %edx
	leaq	.LC102(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE45:
	.size	parse_ty, .-parse_ty
	.section	.rodata.str1.1
.LC105:
	.string	"true"
.LC107:
	.string	"false"
.LC109:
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
	je	.L974
	cmpl	$3, %ecx
	je	.L1008
	leaq	.LC105(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1009
	leaq	.LC107(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1010
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	leaq	0(%rbp,%rdx), %rsi
	movl	(%rsi), %eax
	cmpl	$8, %eax
	je	.L1011
	cmpl	$1, %eax
	je	.L1012
	cmpl	$4, %eax
	je	.L1013
	movl	24(%rsi), %esi
	leaq	.LC109(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L1009:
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
.L973:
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
.L974:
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
	jmp	.L973
	.p2align 4,,10
	.p2align 3
.L1008:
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
	jmp	.L973
	.p2align 4,,10
	.p2align 3
.L1010:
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
	jmp	.L973
	.p2align 4,,10
	.p2align 3
.L1011:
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
	je	.L1014
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	movl	$32, %esi
	.cfi_offset 14, -24
	movl	$4, %r14d
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	xorl	%r15d, %r15d
.L981:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L987:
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
	je	.L1015
	cmpl	$9, %edx
	jne	.L1016
	leal	1(%r15), %edx
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	%rdx, %rbp
	salq	$3, %rdx
.L982:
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
	jmp	.L973
	.p2align 4,,10
	.p2align 3
.L1012:
	movl	32(%rbp,%rdx), %eax
	leal	1(%rcx), %ebx
	movq	8(%rsi), %r12
	movl	%ebx, tp(%rip)
	cmpl	$13, %eax
	je	.L1017
.L989:
	cmpl	$4, %eax
	je	.L1018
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
	jmp	.L973
	.p2align 4,,10
	.p2align 3
.L1013:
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
	jne	.L1019
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L973
	.p2align 4,,10
	.p2align 3
.L1014:
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L982
	.p2align 4,,10
	.p2align 3
.L1017:
	movq	%r14, 40(%rsp)
	leaq	64(%rbp,%rdx), %r8
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L991:
	cmpl	$1, (%r8)
	jne	.L1020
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
	je	.L991
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L989
	.p2align 4,,10
	.p2align 3
.L1018:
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
	je	.L1021
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	.cfi_offset 14, -24
	xorl	%r14d, %r14d
	movl	$32, %esi
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	movl	$4, %r15d
.L993:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L997:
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
	je	.L1022
	cmpl	$5, %ecx
	jne	.L1023
	leal	1(%r14), %ebp
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %rcx
	salq	$3, %rbp
.L994:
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
	jmp	.L973
	.p2align 4,,10
	.p2align 3
.L1015:
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	1(%r15), %rax
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	movq	%rax, %r15
	cmpl	%eax, %r14d
	jg	.L987
	leal	(%r14,%r14), %esi
	movl	%esi, %r14d
	salq	$3, %rsi
	jmp	.L981
	.p2align 4,,10
	.p2align 3
.L1022:
	leaq	1(%r14), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, %r14
	cmpl	%eax, %r15d
	jg	.L997
	leal	(%r15,%r15), %esi
	movl	%esi, %r15d
	salq	$3, %rsi
	jmp	.L993
.L1021:
	.cfi_restore 14
	.cfi_restore 15
	xorl	%ebp, %ebp
	xorl	%ecx, %ecx
	xorl	%r12d, %r12d
	jmp	.L994
.L1019:
	movl	24(%rbp), %esi
	movl	$5, %edx
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	leaq	.LC102(%rip), %rdi
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1020:
	movl	24(%r8), %esi
	leal	1(%rbx), %edx
	leaq	.LC95(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, tp(%rip)
	call	die
.L1016:
	movl	24(%rax), %esi
	movl	%edx, %ecx
	leaq	.LC102(%rip), %rdi
	xorl	%eax, %eax
	movl	$9, %edx
	call	die
.L1023:
	movl	24(%rax), %eax
	movl	$5, %edx
	leaq	.LC102(%rip), %rdi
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
	jmp	.L1025
	.p2align 4,,10
	.p2align 3
.L1031:
	cmpl	$33, %edx
	jne	.L1030
	movl	$47, %r13d
.L1026:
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
.L1025:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$32, %edx
	jne	.L1031
	movl	$42, %r13d
	jmp	.L1026
	.p2align 4,,10
	.p2align 3
.L1030:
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
	jmp	.L1033
	.p2align 4,,10
	.p2align 3
.L1039:
	cmpl	$31, %edx
	jne	.L1038
	movl	$45, %r13d
.L1034:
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
.L1033:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$30, %edx
	jne	.L1039
	movl	$43, %r13d
	jmp	.L1034
	.p2align 4,,10
	.p2align 3
.L1038:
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
	je	.L1043
	cmpl	$24, %eax
	je	.L1044
	cmpl	$21, %eax
	je	.L1045
	cmpl	$20, %eax
	je	.L1046
	cmpl	$25, %eax
	je	.L1047
	movq	%rbp, %rbx
	movl	$71, %r12d
	cmpl	$26, %eax
	je	.L1041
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
.L1043:
	.cfi_restore_state
	movl	$61, %r12d
.L1041:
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
.L1045:
	.cfi_restore_state
	movl	$60, %r12d
	jmp	.L1041
	.p2align 4,,10
	.p2align 3
.L1044:
	movl	$33, %r12d
	jmp	.L1041
	.p2align 4,,10
	.p2align 3
.L1046:
	movl	$62, %r12d
	jmp	.L1041
	.p2align 4,,10
	.p2align 3
.L1047:
	movl	$76, %r12d
	jmp	.L1041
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
	je	.L1051
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1051:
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
	je	.L1051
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
	je	.L1057
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1057:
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
	je	.L1057
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE52:
	.size	parse_or, .-parse_or
	.section	.rodata.str1.1
.LC111:
	.string	"return"
.LC112:
	.string	"while"
.LC113:
	.string	"if"
.LC114:
	.string	"else"
.LC115:
	.string	"match"
.LC116:
	.string	"line %d: match pat"
.LC117:
	.string	"=>"
.LC118:
	.string	"line %d: match arm >"
.LC119:
	.string	"for"
.LC120:
	.string	"in"
.LC121:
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
	leaq	.LC111(%rip), %rdi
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
	jne	.L1063
	movslq	tp(%rip), %rdx
	movq	%rbp, 384(%rsp)
	.cfi_offset 6, -48
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$17, %edx
	je	.L1064
	cmpl	$14, %edx
	je	.L1139
	leaq	.LC112(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1068
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$16, 0(%rbp,%rdx)
	je	.L1140
	leaq	.LC113(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1075
	movslq	%eax, %rdx
	movq	%r12, 392(%rsp)
	salq	$5, %rdx
	cmpl	$15, 0(%rbp,%rdx)
	.cfi_offset 12, -40
	je	.L1141
	leaq	.LC115(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1086
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1085:
	call	parse_or
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$6, %ecx
	jne	.L1142
	leaq	32(%rbp,%rax), %rsi
	addl	$1, %edx
	xorl	%r12d, %r12d
	movl	(%rsi), %eax
	movl	%edx, tp(%rip)
	cmpl	$7, %eax
	je	.L1143
	movl	$0, 48(%rsp)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
.L1088:
	testl	%eax, %eax
	je	.L1144
	cmpl	$2, %eax
	je	.L1145
	cmpl	$1, %eax
	jne	.L1092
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
	jne	.L1138
	movq	8(%rsi), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, 16(%rcx)
.L1091:
	movslq	%edx, %rax
	salq	$5, %rax
	movl	0(%rbp,%rax), %eax
	cmpl	$20, %eax
	je	.L1134
	cmpl	$29, %eax
	je	.L1134
	leaq	.LC117(%rip), %rdi
	movq	%rcx, (%rsp)
	call	match_id
	movl	tp(%rip), %edx
	movq	(%rsp), %rcx
	testb	%al, %al
	jne	.L1096
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	je	.L1134
	movl	24(%rax), %esi
	leaq	.LC118(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1064:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movl	%eax, tp(%rip)
.L1063:
	call	parse_or
	movl	$3, 96(%rsp)
	movq	%rax, 112(%rsp)
.L1067:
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
	jne	.L1146
	movq	%rbx, %rax
	movq	376(%rsp), %rbx
	addq	$424, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1139:
	.cfi_def_cfa_offset 432
	.cfi_offset 6, -48
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1068:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1147
	call	parse_or
.L1073:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$5, 96(%rsp)
	call	parse_block_into
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1067
	.p2align 4,,10
	.p2align 3
.L1147:
	.cfi_restore_state
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1135
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1148
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1073
	.p2align 4,,10
	.p2align 3
.L1140:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1075:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1149
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
	call	parse_or
.L1080:
	leaq	136(%rsp), %rsi
	leaq	128(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$4, 96(%rsp)
	call	parse_block_into
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$11, 0(%rbp,%rax)
	je	.L1150
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	leaq	.LC114(%rip), %rdi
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
	je	.L1083
.L1082:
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
.L1083:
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
	jmp	.L1067
	.p2align 4,,10
	.p2align 3
.L1134:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
.L1096:
	movslq	%edx, %rdx
	movq	%rcx, (%rsp)
	salq	$5, %rdx
	cmpl	$6, 0(%rbp,%rdx)
	je	.L1151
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
.L1099:
	movl	48(%rsp), %eax
	cmpl	%r12d, %eax
	jg	.L1100
	testl	%eax, %eax
	je	.L1123
	addl	%eax, %eax
	movl	%eax, 48(%rsp)
	cltq
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, (%rsp)
.L1101:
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
.L1100:
	movslq	tp(%rip), %rsi
	movq	%rdx, (%r14,%r12,8)
	movq	%rcx, (%r15,%r12,8)
	movq	%rsi, %rdx
	salq	$5, %rsi
	movl	%r8d, 0(%r13,%r12,4)
	addq	%rbp, %rsi
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	.L1102
	addq	$1, %r12
	jmp	.L1088
	.p2align 4,,10
	.p2align 3
.L1151:
	leaq	92(%rsp), %rsi
	leaq	224(%rsp), %rdi
	call	parse_block_into
	movl	92(%rsp), %r8d
	movq	(%rsp), %rcx
	movq	224(%rsp), %rdx
	jmp	.L1099
	.p2align 4,,10
	.p2align 3
.L1086:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	cmpl	$18, 0(%rbp,%rdx)
	je	.L1152
	leaq	.LC119(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1107
	movl	tp(%rip), %eax
.L1106:
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	0(%rbp,%rcx), %rsi
	movl	(%rsi), %edi
	cmpl	$1, -32(%rbp,%rcx)
	je	.L1153
	cmpl	$1, %edi
	jne	.L1154
	leaq	32(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$19, %ecx
	jne	.L1155
	addl	$2, %eax
	movq	8(%rsi), %r12
	movl	%eax, tp(%rip)
	call	parse_or
.L1112:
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
	jmp	.L1067
	.p2align 4,,10
	.p2align 3
.L1145:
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
	jmp	.L1091
	.p2align 4,,10
	.p2align 3
.L1149:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1135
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
	jne	.L1137
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1080
	.p2align 4,,10
	.p2align 3
.L1123:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	$16, (%rsp)
	movl	$32, %esi
	movl	$4, 48(%rsp)
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1107:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC121(%rip), %rdi
	call	match_id
	movl	%eax, %esi
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rcx
	movl	(%rcx), %r12d
	testb	%sil, %sil
	jne	.L1156
	cmpl	$1, %r12d
	jne	.L1118
	movl	32(%rbp,%rax), %eax
	leal	-27(%rax), %esi
	cmpl	$1, %esi
	jbe	.L1157
.L1118:
	call	parse_or
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rax, 112(%rsp)
	jmp	.L1067
	.p2align 4,,10
	.p2align 3
.L1141:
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
	jmp	.L1085
	.p2align 4,,10
	.p2align 3
.L1150:
	.cfi_restore_state
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1082
	.p2align 4,,10
	.p2align 3
.L1102:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	1(%r12), %eax
	movq	%rax, %r9
	leaq	0(,%rax,8), %rbp
	leaq	0(,%rax,4), %r12
.L1089:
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
	jmp	.L1067
	.p2align 4,,10
	.p2align 3
.L1152:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L1106
	.p2align 4,,10
	.p2align 3
.L1153:
	cmpl	$4, %edi
	jne	.L1158
	leaq	32(%rbp,%rcx), %rdx
	cmpl	$1, (%rdx)
	jne	.L1159
	addl	$2, %eax
	leaq	.LC120(%rip), %rdi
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
	jne	.L1137
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1112
.L1143:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	xorl	%r9d, %r9d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L1089
.L1156:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	cmpl	$1, %r12d
	jne	.L1160
	leaq	32(%rbp,%rax), %rsi
	movl	(%rsi), %eax
	cmpl	$27, %eax
	jne	.L1161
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
	jmp	.L1067
.L1157:
	.cfi_restore_state
	movq	8(%rcx), %rbp
	addl	$2, %edx
	cmpl	$28, %eax
	je	.L1120
	movl	$2, %r12d
.L1120:
	movl	%edx, tp(%rip)
	call	parse_or
	movl	%r12d, 96(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rbp, 104(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L1067
.L1146:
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
.L1135:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	movl	$4, %edx
	leaq	.LC102(%rip), %rdi
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1154:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1138:
	movl	24(%rsi), %esi
	leaq	.LC95(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1148:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
.L1137:
	movl	24(%rdx), %eax
	movl	%esi, %ecx
	movl	$5, %edx
	leaq	.LC102(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1092:
	movl	24(%rsi), %esi
	leaq	.LC116(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1144:
	movl	24(%rsi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC102(%rip), %rdi
	call	die
.L1161:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %edx
	movl	24(%rsi), %esi
	movl	%eax, %ecx
	leaq	.LC102(%rip), %rdi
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
.L1160:
	.cfi_restore_state
	movl	24(%rcx), %esi
	leaq	.LC95(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1159:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC95(%rip), %rdi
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
.L1158:
	.cfi_restore_state
	movl	24(%rsi), %esi
	movl	%edi, %ecx
	movl	$4, %edx
	xorl	%eax, %eax
	leaq	.LC102(%rip), %rdi
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1155:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC102(%rip), %rdi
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
.L1142:
	movl	24(%rsi), %esi
	movl	$6, %edx
	leaq	.LC102(%rip), %rdi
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
	jne	.L1179
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	movl	(%rdi), %eax
	movl	%esi, tp(%rip)
	xorl	%ebx, %ebx
	cmpl	$7, %eax
	je	.L1165
	movq	%r14, 72(%rsp)
	testl	%eax, %eax
	.cfi_offset 14, -24
	je	.L1168
	xorl	%ebx, %ebx
	movl	$1024, %esi
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	movq	%rbx, %rdi
	movl	$8, %ebp
	call	realloc@PLT
	movq	%rax, %rbx
.L1170:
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
	je	.L1180
	cmpl	$7, %ecx
	je	.L1167
.L1181:
	testl	%ecx, %ecx
	je	.L1168
	addq	$1, %r14
	movl	%r14d, %r13d
	cmpl	%r14d, %ebp
	jg	.L1170
	leal	(%rbp,%rbp), %esi
	movq	%rbx, %rdi
	movq	%rsi, %rbp
	salq	$7, %rsi
	call	realloc@PLT
	movq	%rax, %rbx
	jmp	.L1170
	.p2align 4,,10
	.p2align 3
.L1180:
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	movl	(%rdi), %ecx
	movl	%esi, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1181
.L1167:
	leal	1(%r13), %ebp
	movq	72(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %r13
	salq	$7, %rbp
.L1165:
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
	jne	.L1182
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
.L1179:
	.cfi_restore_state
	movl	24(%rdx), %esi
	leaq	.LC102(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	movq	%r14, 72(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L1182:
	.cfi_restore_state
	movq	%r14, 72(%rsp)
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L1168:
	movl	24(%rdi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC102(%rip), %rdi
	call	die
	.cfi_endproc
.LFE55:
	.size	parse_block_into, .-parse_block_into
	.section	.rodata.str1.1
.LC122:
	.string	"net"
.LC123:
	.string	"post"
.LC124:
	.string	"fuel"
.LC125:
	.string	"fuel int"
.LC126:
	.string	"line %d: bad contract"
.LC127:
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
	jne	.L1192
	movq	8(%rcx), %rcx
	leal	1(%rax), %esi
	movl	%esi, tp(%rip)
	leaq	32(%r13,%rdx), %rsi
	movq	%rcx, 72(%rsp)
	movl	(%rsi), %ecx
	cmpl	$4, %ecx
	jne	.L1239
	leaq	64(%r13,%rdx), %rcx
	addl	$2, %eax
	movl	(%rcx), %edx
	movl	%eax, tp(%rip)
	cmpl	$5, %edx
	je	.L1221
	cmpl	$1, %edx
	jne	.L1192
	xorl	%r14d, %r14d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1187:
	leal	1(%rax), %edi
	movslq	%edi, %rdx
	salq	$5, %rdx
	addq	%r13, %rdx
	movl	(%rdx), %esi
	cmpl	$11, %esi
	jne	.L1240
	addl	$2, %eax
	movq	8(%rcx), %r12
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %r15d
	cmpl	%r14d, %ebp
	jg	.L1189
	testl	%ebp, %ebp
	je	.L1223
	leal	(%rbp,%rbp), %esi
	movq	%rsi, %rbp
	salq	$4, %rsi
.L1190:
	movq	%rbx, %rdi
	call	realloc@PLT
	movq	%rax, %rbx
.L1189:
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
	je	.L1241
	cmpl	$5, %ecx
	jne	.L1242
	leal	1(%r14), %ebp
	movq	%rbp, %r14
	salq	$4, %rbp
.L1186:
	leal	1(%rax), %r12d
	movslq	%r12d, %r15
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	cmpl	$20, %edx
	je	.L1194
	cmpl	$29, %edx
	je	.L1194
	movl	%r12d, tp(%rip)
.L1195:
	subl	$33, %edx
	cmpl	$1, %edx
	jbe	.L1243
.L1196:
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
	je	.L1204
.L1205:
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
	jl	.L1218
	testl	%eax, %eax
	je	.L1224
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$5, %rsi
.L1219:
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
.L1218:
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
	jne	.L1244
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
.L1241:
	.cfi_restore_state
	addl	$1, %eax
	leaq	32(%r13,%rdx), %rcx
	addq	$1, %r14
	movl	%eax, tp(%rip)
	cmpl	$1, (%rcx)
	je	.L1187
.L1192:
	movl	24(%rcx), %esi
	leaq	.LC95(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1223:
	movl	$64, %esi
	movl	$4, %ebp
	jmp	.L1190
	.p2align 4,,10
	.p2align 3
.L1245:
	leaq	.LC123(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1209
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1235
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
	jne	.L1237
	movq	%rdx, 120(%rsp)
	addl	$1, %r12d
.L1208:
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	cmpl	$14, 0(%r13,%rax)
	jne	.L1205
.L1204:
	addl	$1, %r12d
	leaq	.LC127(%rip), %rdi
	movl	%r12d, tp(%rip)
	call	match_id
	testb	%al, %al
	je	.L1245
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1235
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
	jne	.L1237
	movq	%rdx, 112(%rsp)
	addl	$1, %r12d
	jmp	.L1208
	.p2align 4,,10
	.p2align 3
.L1243:
	addl	$1, %r12d
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	leaq	0(%r13,%rax), %r15
	cmpl	$1, (%r15)
	jne	.L1196
	movq	8(%r15), %rdi
	leaq	64(%r13,%rax), %rdx
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	jne	.L1198
	.p2align 4
	.p2align 3
.L1246:
	cmpb	$111, 1(%rdi)
	jne	.L1198
	cmpb	$0, 2(%rdi)
	jne	.L1198
	movb	$1, 104(%rsp)
.L1199:
	movq	%rdx, %r15
	cmpl	$10, -32(%rdx)
	je	.L1202
	addl	$1, %r12d
	subq	$32, %r15
	movl	%r12d, tp(%rip)
	jmp	.L1196
	.p2align 4,,10
	.p2align 3
.L1202:
	addl	$2, %r12d
	addq	$64, %rdx
	movl	%r12d, tp(%rip)
	cmpl	$1, -64(%rdx)
	jne	.L1196
	movq	8(%r15), %rdi
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	je	.L1246
.L1198:
	cmpl	$102, %eax
	jne	.L1201
	cmpb	$115, 1(%rdi)
	jne	.L1201
	cmpb	$0, 2(%rdi)
	jne	.L1201
	movb	$1, 105(%rsp)
	jmp	.L1199
	.p2align 4,,10
	.p2align 3
.L1201:
	leaq	.LC122(%rip), %rsi
	movq	%rdx, 8(%rsp)
	call	strcmp@PLT
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1199
	movb	$1, 106(%rsp)
	jmp	.L1199
	.p2align 4,,10
	.p2align 3
.L1194:
	addl	$2, %eax
	movl	%eax, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %r15
	movl	%eax, 100(%rsp)
	movq	%r15, %r12
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	jmp	.L1195
	.p2align 4,,10
	.p2align 3
.L1221:
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L1186
	.p2align 4,,10
	.p2align 3
.L1224:
	movl	$3072, %esi
	movl	$32, %eax
	jmp	.L1219
	.p2align 4,,10
	.p2align 3
.L1209:
	leaq	.LC124(%rip), %rdi
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	leaq	0(%r13,%rax), %rdx
	testb	%cl, %cl
	je	.L1212
	movl	(%rdx), %ecx
	cmpl	$6, %ecx
	jne	.L1247
	leal	1(%r12), %edx
	movl	%edx, tp(%rip)
	leaq	32(%r13,%rax), %rdx
	cmpl	$2, (%rdx)
	jne	.L1248
	movq	16(%rdx), %rdx
	leaq	64(%r13,%rax), %rax
	movb	$1, 136(%rsp)
	movl	(%rax), %ecx
	movq	%rdx, 128(%rsp)
	leal	2(%r12), %edx
	movl	%edx, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1237
	addl	$3, %r12d
	jmp	.L1208
.L1240:
	movl	24(%rdx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC102(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1242:
	movl	24(%rsi), %esi
	movl	$5, %edx
	leaq	.LC102(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1239:
	movl	24(%rsi), %esi
	movl	$4, %edx
	leaq	.LC102(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1244:
	call	__stack_chk_fail@PLT
.L1235:
	movl	24(%rax), %esi
	movl	$6, %edx
	leaq	.LC102(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1237:
	movl	24(%rax), %esi
	movl	$7, %edx
	leaq	.LC102(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1248:
	leaq	.LC125(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1247:
	movl	24(%rdx), %esi
	leaq	.LC102(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	call	die
.L1212:
	movl	24(%rdx), %esi
	leaq	.LC126(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE56:
	.size	parse_fn, .-parse_fn
	.section	.rodata.str1.1
.LC128:
	.string	""
.LC129:
	.string	"_"
.LC130:
	.string	"m"
.LC131:
	.string	"module"
.LC132:
	.string	"i"
.LC133:
	.string	"import"
.LC134:
	.string	"r"
.LC135:
	.string	"record"
.LC136:
	.string	"e"
.LC137:
	.string	"enum"
.LC138:
	.string	"f"
.LC139:
	.string	"pub"
.LC140:
	.string	"line %d: expected .f"
.LC141:
	.string	"fn"
	.section	.rodata.str1.8
	.align 8
.LC142:
	.string	"line %d: unexpected top-level '%s' tok=%d"
	.text
	.p2align 4
	.type	parse_file_buf.isra.0, @function
parse_file_buf.isra.0:
.LFB119:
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
	leaq	.LC129(%rip), %rax
	leaq	.LC130(%rip), %rdi
	movq	%rax, cur_mod(%rip)
	call	match_id
	movq	toks(%rip), %rbx
	testb	%al, %al
	jne	.L1250
	leaq	.LC131(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1251
.L1250:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1321
.L1252:
	cmpl	$1, %esi
	jne	.L1322
	movq	8(%rcx), %rdx
	addl	$1, %eax
	movl	%eax, tp(%rip)
	movq	%rdx, cur_mod(%rip)
.L1254:
	cltq
	salq	$5, %rax
	movl	(%rbx,%rax), %edx
	testl	%edx, %edx
	je	.L1249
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
	jmp	.L1301
	.p2align 4,,10
	.p2align 3
.L1256:
	leaq	.LC134(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1264
	leaq	.LC135(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1264
	leaq	.LC136(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1277
	leaq	.LC137(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1277
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$13, (%rbx,%rax)
	je	.L1323
	leaq	.LC139(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1324
	leaq	.LC138(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1297
	leaq	.LC141(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1298
.L1297:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1325
.L1299:
	xorl	%edi, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	.p2align 4
	.p2align 3
.L1260:
	movq	toks(%rip), %rbx
	movslq	%r15d, %rax
	salq	$5, %rax
	movl	(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L1326
.L1301:
	leaq	.LC132(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1255
	leaq	.LC133(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1256
.L1255:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1327
.L1257:
	cmpl	$1, %esi
	jne	.L1317
	leal	1(%rax), %esi
	movslq	%esi, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rbx,%rdx)
	je	.L1259
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
.L1263:
	call	import_module
	movl	tp(%rip), %r15d
	jmp	.L1260
	.p2align 4,,10
	.p2align 3
.L1264:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1328
.L1266:
	cmpl	$1, %esi
	jne	.L1317
	leal	1(%rax), %r8d
	movslq	%r8d, %rdx
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rdi
	movl	(%rdi), %esi
	cmpl	$6, %esi
	jne	.L1329
	leaq	32(%rbx,%rdx), %rdx
	movq	8(%rcx), %rdi
	addl	$2, %eax
	movl	(%rdx), %ecx
	movl	%eax, tp(%rip)
	movq	%rdi, 24(%rsp)
	cmpl	$7, %ecx
	je	.L1330
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	jmp	.L1269
	.p2align 4,,10
	.p2align 3
.L1333:
	addl	%r13d, %r13d
	movslq	%r13d, %rax
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, 8(%rsp)
.L1274:
	movq	%r12, %rdi
	movl	%edx, 16(%rsp)
	call	realloc@PLT
	movq	8(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rax, %r12
	call	realloc@PLT
	movl	16(%rsp), %edx
	movq	%rax, %rbp
.L1273:
	movl	%edx, 0(%rbp,%r15,4)
	movslq	tp(%rip), %rdx
	movq	%r14, (%r12,%r15,8)
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbx, %rdx
	movl	(%rdx), %ecx
	cmpl	$7, %ecx
	je	.L1331
	addq	$1, %r15
.L1269:
	testl	%ecx, %ecx
	je	.L1313
	cmpl	$1, %ecx
	jne	.L1319
	leal	1(%rax), %edi
	movslq	%edi, %rcx
	salq	$5, %rcx
	addq	%rbx, %rcx
	movl	(%rcx), %esi
	cmpl	$11, %esi
	jne	.L1332
	addl	$2, %eax
	movq	8(%rdx), %r14
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %edx
	cmpl	%r15d, %r13d
	jg	.L1273
	testl	%r13d, %r13d
	jne	.L1333
	movq	$16, 8(%rsp)
	movl	$32, %esi
	movl	$4, %r13d
	jmp	.L1274
	.p2align 4,,10
	.p2align 3
.L1331:
	leal	1(%r15), %ecx
	leaq	0(,%rcx,4), %rdi
	movq	%rcx, %rbx
	leaq	0(,%rcx,8), %rdx
	movq	%rdi, 8(%rsp)
.L1270:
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
	jmp	.L1260
	.p2align 4,,10
	.p2align 3
.L1277:
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$33, %esi
	je	.L1334
.L1279:
	cmpl	$1, %esi
	jne	.L1319
	leal	1(%rcx), %r8d
	movslq	%r8d, %rsi
	salq	$5, %rsi
	leaq	(%rbx,%rsi), %rdi
	movl	(%rdi), %eax
	cmpl	$6, %eax
	jne	.L1335
	movq	8(%rdx), %rax
	leaq	32(%rbx,%rsi), %rdx
	leal	2(%rcx), %ebp
	movl	%ebp, tp(%rip)
	movq	%rax, 24(%rsp)
	movl	(%rdx), %eax
	cmpl	$7, %eax
	je	.L1336
	leaq	64(%rbx,%rsi), %r13
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	leal	3(%rcx), %r12d
	jmp	.L1287
	.p2align 4,,10
	.p2align 3
.L1338:
	addl	%r15d, %r15d
	movslq	%r15d, %rsi
	salq	$3, %rsi
.L1286:
	movq	%r14, %rdi
	movl	%r8d, 16(%rsp)
	movq	%rdx, 8(%rsp)
	call	realloc@PLT
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdx
	movq	%rax, %r14
.L1285:
	movl	0(%r13), %eax
	movq	%rdx, (%r14,%rbx,8)
	movq	%r13, %rdx
	addq	$1, %rbx
	addq	$32, %r13
	cmpl	$7, %eax
	je	.L1337
.L1287:
	testl	%eax, %eax
	je	.L1313
	cmpl	$1, %eax
	jne	.L1319
	leal	(%r12,%rbx), %ebp
	movq	8(%rdx), %rdx
	movl	%ebx, %r8d
	movl	%ebp, tp(%rip)
	cmpl	%ebx, %r15d
	jg	.L1285
	testl	%r15d, %r15d
	jne	.L1338
	movl	$32, %esi
	movl	$4, %r15d
	jmp	.L1286
	.p2align 4,,10
	.p2align 3
.L1259:
	addl	$3, %eax
	leaq	32(%rbx,%rdx), %rdx
	cltq
.L1262:
	movq	%rdx, %rcx
	cmpl	$1, (%rdx)
	jne	.L1339
	addq	$64, %rdx
	cmpl	$13, 32(%rcx)
	je	.L1303
	movl	%eax, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1263
	.p2align 4,,10
	.p2align 3
.L1327:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1257
	.p2align 4,,10
	.p2align 3
.L1324:
	leaq	.LC141(%rip), %rdi
	call	match_id
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1320
.L1296:
	movl	$1, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	jmp	.L1260
	.p2align 4,,10
	.p2align 3
.L1323:
	addl	$1, %edx
	leaq	.LC138(%rip), %rdi
	movl	%edx, tp(%rip)
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbx, %rax
	testb	%cl, %cl
	je	.L1340
	cmpl	$33, (%rax)
	jne	.L1296
.L1320:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1296
	.p2align 4,,10
	.p2align 3
.L1337:
	leal	1(%r8), %ebx
	movq	%rbx, %r12
	salq	$3, %rbx
.L1283:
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
	jmp	.L1260
	.p2align 4,,10
	.p2align 3
.L1328:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1266
	.p2align 4,,10
	.p2align 3
.L1326:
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
.L1249:
	movq	40(%rsp), %rbx
	addq	$88, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1325:
	.cfi_def_cfa_offset 96
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1299
	.p2align 4,,10
	.p2align 3
.L1334:
	addl	$1, %ecx
	leaq	32(%rbx,%rax), %rdx
	movl	%ecx, tp(%rip)
	movl	(%rdx), %esi
	jmp	.L1279
.L1303:
	addq	$2, %rax
	jmp	.L1262
.L1251:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	tp(%rip), %eax
	jmp	.L1254
.L1330:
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
	jmp	.L1270
.L1336:
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	jmp	.L1283
.L1321:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1252
.L1319:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	24(%rdx), %esi
	leaq	.LC95(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1332:
	movl	24(%rcx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC102(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1313:
	movl	24(%rdx), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC102(%rip), %rdi
	call	die
.L1317:
	movl	24(%rcx), %esi
	leaq	.LC95(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1329:
	movl	24(%rdi), %eax
	movl	%esi, %ecx
	movl	$6, %edx
	leaq	.LC102(%rip), %rdi
	movl	%r8d, tp(%rip)
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1339:
	subl	$1, %eax
	leaq	.LC95(%rip), %rdi
	movl	%eax, tp(%rip)
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	call	die
.L1335:
	movl	24(%rdi), %esi
	movl	%eax, %ecx
	xorl	%eax, %eax
	movl	$6, %edx
	leaq	.LC102(%rip), %rdi
	movl	%r8d, tp(%rip)
	call	die
.L1340:
	movl	24(%rax), %esi
	leaq	.LC140(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1322:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rcx), %esi
	leaq	.LC95(%rip), %rdi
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
.L1298:
	movslq	tp(%rip), %rax
	leaq	.LC128(%rip), %rsi
	leaq	.LC142(%rip), %rdi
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
.LFE119:
	.size	parse_file_buf.isra.0, .-parse_file_buf.isra.0
	.section	.rodata.str1.1
.LC143:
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
	leaq	.LC129(%rip), %rax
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
	jle	.L1342
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1343:
	leaq	0(%rbp,%rbp,2), %r12
	salq	$5, %r12
	leaq	(%rbx,%r12), %rdx
	movl	88(%rdx), %esi
	movq	80(%rdx), %rdi
	call	check_stmts
	movq	fns(%rip), %rbx
	leaq	.LC75(%rip), %rsi
	movq	8(%rbx,%r12), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	sete	%al
	addq	$1, %rbp
	orl	%eax, %r13d
	cmpl	%ebp, nfns(%rip)
	jg	.L1343
	testb	%r13b, %r13b
	je	.L1342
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
.L1342:
	.cfi_restore_state
	leaq	.LC143(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE91:
	.size	load_pipeline, .-load_pipeline
	.section	.rodata.str1.1
.LC144:
	.string	" +kernels"
.LC145:
	.string	"%s.aot.S"
	.section	.rodata.str1.8
	.align 8
.LC146:
	.string	"cc -O2 -o '%s' '%s' '%s/src/kernel/x86_64/i64_add.S' '%s/src/kernel/x86_64/i64_sub.S' '%s/src/kernel/x86_64/i64_mul.S'"
	.section	.rodata.str1.1
.LC147:
	.string	"cc -O2 -o '%s' '%s'"
.LC148:
	.string	"aot link failed"
.LC149:
	.string	"aot %s \342\206\222 %s (asm %s%s)\n"
	.text
	.p2align 4
	.type	aot_build, @function
aot_build:
.LFB107:
	.cfi_startproc
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	movq	%rdi, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	subq	$2576, %rsp
	.cfi_def_cfa_offset 2608
	movq	%fs:40, %rbx
	movq	%rbx, 2568(%rsp)
	movq	%rsi, %rbx
	call	load_pipeline
	movl	$512, %esi
	movq	%rsp, %rdi
	xorl	%eax, %eax
	leaq	.LC145(%rip), %rdx
	movq	%rbx, %rcx
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	aot_emit_all
	leaq	.LC87(%rip), %rdi
	call	getenv@PLT
	leaq	.LC86(%rip), %r9
	testq	%rax, %rax
	je	.L1348
	cmpb	$0, (%rax)
	cmovne	%rax, %r9
.L1348:
	movl	aot_use_kernels(%rip), %esi
	leaq	512(%rsp), %rbp
	testl	%esi, %esi
	je	.L1349
	pushq	%r9
	.cfi_def_cfa_offset 2616
	movq	%rbx, %rcx
	leaq	.LC146(%rip), %rdx
	movq	%rbp, %rdi
	pushq	%r9
	.cfi_def_cfa_offset 2624
	movl	$2048, %esi
	xorl	%eax, %eax
	leaq	16(%rsp), %r8
	call	snprintf@PLT
	popq	%rdx
	.cfi_def_cfa_offset 2616
	popq	%rcx
	.cfi_def_cfa_offset 2608
.L1350:
	movq	%rbp, %rdi
	call	system@PLT
	testl	%eax, %eax
	jne	.L1357
	movl	aot_use_kernels(%rip), %eax
	movq	%rsp, %r8
	movq	%rbx, %rcx
	movq	%r12, %rdx
	leaq	.LC144(%rip), %r9
	movq	stderr(%rip), %rdi
	leaq	.LC149(%rip), %rsi
	testl	%eax, %eax
	leaq	.LC128(%rip), %rax
	cmove	%rax, %r9
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	2568(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1358
	addq	$2576, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 32
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
.L1349:
	.cfi_restore_state
	movq	%rsp, %r8
	movq	%rbx, %rcx
	leaq	.LC147(%rip), %rdx
	movq	%rbp, %rdi
	movl	$2048, %esi
	xorl	%eax, %eax
	call	snprintf@PLT
	jmp	.L1350
.L1357:
	leaq	.LC148(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1358:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE107:
	.size	aot_build, .-aot_build
	.section	.rodata.str1.1
.LC150:
	.string	"%s/src/lang/%s.lyn"
.LC151:
	.string	"%s/%s.lyn"
.LC152:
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
	leaq	.LC150(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	movq	%rbx, %r8
	call	snprintf@PLT
	leaq	.LC10(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L1370
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	.cfi_offset 6, -48
.L1360:
	movl	nloaded(%rip), %eax
	testl	%eax, %eax
	jle	.L1361
	movq	loaded(%rip), %rbx
	leaq	(%rbx,%rax,8), %rbp
	jmp	.L1363
	.p2align 4,,10
	.p2align 3
.L1371:
	addq	$8, %rbx
	cmpq	%rbp, %rbx
	je	.L1361
.L1363:
	movq	(%rbx), %rdi
	leaq	32(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1371
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L1359
	.p2align 4,,10
	.p2align 3
.L1361:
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
.L1359:
	movq	1064(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1372
	movq	1088(%rsp), %rbp
	.cfi_restore 6
	movq	1080(%rsp), %rbx
	movq	1096(%rsp), %r12
	addq	$1128, %rsp
	.cfi_def_cfa_offset 8
	ret
.L1370:
	.cfi_def_cfa_offset 1136
	call	lyn_root
	movq	%rbx, %r8
	movl	$1024, %esi
	leaq	.LC151(%rip), %rdx
	movq	%rax, %rcx
	leaq	32(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	.LC10(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	testq	%rax, %rax
	.cfi_offset 6, -48
	jne	.L1360
	movq	%rbx, %rsi
	leaq	.LC152(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1372:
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
.LC154:
	.string	"unbound %s"
.LC155:
	.string	", "
.LC156:
	.string	"%lld"
.LC157:
	.string	"%s"
.LC158:
	.string	"]"
.LC159:
	.string	"clamp"
.LC160:
	.string	"speak_k_sum"
.LC161:
	.string	"speak_k_r_sum"
.LC162:
	.string	"speak_k_ok"
.LC163:
	.string	"speak_k_ping"
.LC164:
	.string	"speak_k_pong"
.LC165:
	.string	"speak_k_goal"
.LC166:
	.string	"speak_k_step"
.LC167:
	.string	"speak_r_I"
.LC168:
	.string	"speak_r_S"
.LC169:
	.string	"speak_r_U"
.LC170:
	.string	"speak_b_none"
.LC171:
	.string	"join3"
.LC172:
	.string	"read_file path"
.LC173:
	.string	"E_FS: open %s"
.LC174:
	.string	"wb"
.LC175:
	.string	"E_FS: write %s"
	.section	.rodata.str1.8
	.align 8
.LC176:
	.string	"E_NET: http_get not linked in this build"
	.section	.rodata.str1.1
.LC177:
	.string	"h.offer"
.LC178:
	.string	"h.claim"
.LC179:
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
	ja	.L1374
	movl	(%rsi), %eax
	leaq	.L1376(%rip), %rdx
	movq	%rbp, 624(%rsp)
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1376:
	.long	.L1383-.L1376
	.long	.L1382-.L1376
	.long	.L1381-.L1376
	.long	.L1380-.L1376
	.long	.L1379-.L1376
	.long	.L1378-.L1376
	.long	.L1545-.L1376
	.long	.L1377-.L1376
	.long	.L1375-.L1376
	.text
	.p2align 4,,10
	.p2align 3
.L1545:
	movq	624(%rsp), %rbp
	.cfi_restore 6
.L1374:
	movl	$0, (%rbx)
	pxor	%xmm0, %xmm0
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L1373:
	movq	600(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1560
	movq	%rbx, %rax
	movq	616(%rsp), %rbx
	addq	$664, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1375:
	.cfi_def_cfa_offset 672
	.cfi_offset 6, -48
	movslq	8(%rsi), %rax
.L1551:
	movl	$3, (%rbx)
.L1549:
	pxor	%xmm0, %xmm0
	movq	%rax, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$0, 32(%rbx)
	jmp	.L1373
	.p2align 4,,10
	.p2align 3
.L1383:
	.cfi_restore_state
	movl	$1, (%rbx)
	movq	8(%rsi), %rax
	jmp	.L1549
	.p2align 4,,10
	.p2align 3
.L1382:
	movq	16(%rsi), %rax
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1373
	.p2align 4,,10
	.p2align 3
.L1381:
	.cfi_restore_state
	movl	env_n(%rip), %edx
	movq	%r15, 656(%rsp)
	.cfi_offset 15, -16
	movq	16(%rsi), %r15
	movq	%r14, 648(%rsp)
	testl	%edx, %edx
	.cfi_offset 14, -24
	jle	.L1385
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
	jmp	.L1387
	.p2align 4,,10
	.p2align 3
.L1386:
	subq	$48, %rbp
	cmpq	%r14, %rbp
	je	.L1385
.L1387:
	movq	0(%rbp), %rdi
	movq	%r15, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1386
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
	jmp	.L1373
	.p2align 4,,10
	.p2align 3
.L1380:
	.cfi_offset 6, -48
	movq	24(%rsi), %rax
	movq	%r12, 632(%rsp)
	.cfi_offset 12, -40
	movq	32(%rsi), %r12
	leaq	.LC17(%rip), %rsi
	movq	%r15, 656(%rsp)
	movq	%rax, %rdi
	.cfi_offset 15, -16
	movq	%rax, %r15
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1561
	leaq	.LC25(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1562
	leaq	.LC26(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1563
	leaq	.LC27(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1564
	leaq	.LC159(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1565
	leaq	.LC28(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1566
	leaq	.LC35(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1567
	leaq	.LC160(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1568
	leaq	.LC161(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1569
	leaq	.LC162(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1570
	leaq	.LC163(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1571
	leaq	.LC164(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1572
	leaq	.LC165(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1573
	leaq	.LC166(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1574
	leaq	.LC167(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1575
	leaq	.LC168(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1576
	leaq	.LC169(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1577
	leaq	.LC170(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1578
	leaq	.LC171(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1579
	leaq	.LC20(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1580
	leaq	.LC21(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1581
	leaq	.LC23(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1582
	leaq	.LC29(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1464
	leaq	.LC31(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1464
	leaq	.LC30(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1472
	leaq	.LC32(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1472
	leaq	.LC33(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1481
	leaq	.LC34(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1481
	leaq	.LC18(%rip), %rsi
	movq	%r15, %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1583
	movq	%r15, %rdi
	movl	40(%rbp), %r13d
	call	find_fn
	movq	%rax, 8(%rsp)
	testq	%rax, %rax
	je	.L1584
.L1488:
	movslq	%r13d, %rdi
	xorl	%ebp, %ebp
	imulq	$40, %rdi, %rdi
	call	aalloc
	leaq	48(%rsp), %rdx
	movq	%rax, %r8
	jmp	.L1495
.L1496:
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
.L1495:
	cmpl	%ebp, %r13d
	jg	.L1496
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
	jmp	.L1373
	.p2align 4,,10
	.p2align 3
.L1378:
	.cfi_offset 6, -48
	movzbl	64(%rsi), %eax
	movq	48(%rsi), %rsi
	cmpb	$38, %al
	je	.L1585
	cmpb	$124, %al
	je	.L1586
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
	je	.L1587
	movq	248(%rsp), %rcx
	xorl	%edx, %edx
	cmpl	$2, %eax
	je	.L1414
.L1412:
	movq	296(%rsp), %rdx
.L1414:
	leal	-33(%rbp), %eax
	movl	$3, (%rbx)
	cmpb	$43, %al
	ja	.L1416
	leaq	.L1418(%rip), %rsi
	movzbl	%al, %eax
	movslq	(%rsi,%rax,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1418:
	.long	.L1423-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1422-.L1418
	.long	.L1421-.L1418
	.long	.L1420-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1419-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1416-.L1418
	.long	.L1417-.L1418
	.text
	.p2align 4,,10
	.p2align 3
.L1377:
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
	jle	.L1388
	xorl	%edx, %edx
.L1389:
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
	jg	.L1389
.L1388:
	movq	%r15, 24(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movl	$4, (%rbx)
	movq	656(%rsp), %r15
	.cfi_restore 15
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%ecx, 32(%rbx)
	jmp	.L1373
	.p2align 4,,10
	.p2align 3
.L1379:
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
	je	.L1588
	cmpb	$45, %al
	je	.L1589
	cmpb	$42, %al
	je	.L1590
	testq	%rcx, %rcx
	je	.L1391
	movq	%r14, %rax
	cqto
	idivq	%rcx
	movq	%rax, %rcx
.L1391:
	movl	$1, (%rbx)
	movq	%rcx, 8(%rbx)
.L1550:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L1373
	.p2align 4,,10
	.p2align 3
.L1416:
	.cfi_restore_state
	movq	$0, 8(%rbx)
	jmp	.L1550
	.p2align 4,,10
	.p2align 3
.L1587:
	xorl	%ecx, %ecx
	cmpl	$2, %eax
	jne	.L1412
	movq	304(%rsp), %rsi
	movq	256(%rsp), %rdi
	movq	%rcx, 8(%rsp)
	call	strcmp@PLT
	cmpb	$61, %bpl
	movq	8(%rsp), %rcx
	je	.L1591
	xorl	%edx, %edx
	cmpb	$33, %bpl
	jne	.L1414
	movl	$3, (%rbx)
	testl	%eax, %eax
	setne	%al
	.p2align 4
	.p2align 3
.L1554:
	movzbl	%al, %eax
	movq	%rax, 8(%rbx)
	jmp	.L1550
	.p2align 4,,10
	.p2align 3
.L1590:
	imulq	%r14, %rcx
	jmp	.L1391
	.p2align 4,,10
	.p2align 3
.L1564:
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
.L1557:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1373
.L1417:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	cmpq	%rdx, %rcx
	setle	%al
	jmp	.L1554
.L1419:
	cmpq	%rdx, %rcx
	setge	%al
	jmp	.L1554
.L1420:
	cmpq	%rdx, %rcx
	setg	%al
	jmp	.L1554
.L1421:
	cmpq	%rdx, %rcx
.L1556:
	sete	%al
	jmp	.L1554
.L1422:
	cmpq	%rdx, %rcx
	setl	%al
	jmp	.L1554
.L1423:
	cmpq	%rdx, %rcx
	setne	%al
	jmp	.L1554
	.p2align 4,,10
	.p2align 3
.L1586:
	.cfi_restore 14
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1592
	movq	256(%rsp), %rdx
	cmpl	$2, 240(%rsp)
	jne	.L1406
	testq	%rdx, %rdx
	jne	.L1593
.L1406:
	movq	56(%rbp), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1594
	cmpl	$2, 288(%rsp)
	je	.L1595
.L1409:
	xorl	%eax, %eax
	jmp	.L1551
.L1595:
	movq	304(%rsp), %rax
	testq	%rax, %rax
	je	.L1409
.L1410:
	cmpb	$0, (%rax)
	setne	%al
	movzbl	%al, %eax
	jmp	.L1551
	.p2align 4,,10
	.p2align 3
.L1588:
	.cfi_offset 14, -24
	addq	%r14, %rcx
	jmp	.L1391
	.p2align 4,,10
	.p2align 3
.L1585:
	.cfi_restore 14
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1596
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1409
	testq	%rdx, %rdx
	je	.L1409
	cmpb	$0, (%rdx)
	je	.L1409
.L1397:
	movq	56(%rbp), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1597
	cmpl	$2, 240(%rsp)
	jne	.L1409
	movq	256(%rsp), %rax
	testq	%rax, %rax
	jne	.L1410
	xorl	%eax, %eax
	jmp	.L1551
	.p2align 4,,10
	.p2align 3
.L1561:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movl	%eax, 8(%rsp)
	call	eval_expr
	movl	288(%rsp), %eax
	movl	8(%rsp), %edx
	cmpl	$2, %eax
	je	.L1598
	movq	296(%rsp), %rsi
	cmpl	$1, %eax
	je	.L1599
	cmpl	$3, %eax
	je	.L1600
	cmpl	$4, %eax
	je	.L1601
	leaq	.LC128(%rip), %rdi
	call	puts@PLT
.L1558:
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	jmp	.L1557
	.p2align 4,,10
	.p2align 3
.L1589:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movq	%r14, %rax
	subq	%rcx, %rax
	movq	%rax, %rcx
	jmp	.L1391
	.p2align 4,,10
	.p2align 3
.L1562:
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
.L1553:
	movl	$0, 32(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1373
	.p2align 4,,10
	.p2align 3
.L1563:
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
	jmp	.L1557
.L1592:
	.cfi_restore 12
	.cfi_restore 15
	cmpq	$0, 248(%rsp)
	je	.L1406
.L1405:
	movl	$1, %eax
	jmp	.L1551
.L1565:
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
	jmp	.L1557
.L1596:
	.cfi_restore 12
	.cfi_restore 15
	movq	296(%rsp), %rax
	testq	%rax, %rax
	jne	.L1397
	jmp	.L1551
.L1566:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	320(%rsp), %edx
	testl	%edx, %edx
	jle	.L1502
	movq	312(%rsp), %rax
	leaq	(%rdx,%rdx,4), %rdx
	addq	$8, %rax
	leaq	(%rax,%rdx,8), %rcx
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L1442:
	addq	(%rax), %rdx
	addq	$40, %rax
	cmpq	%rax, %rcx
	jne	.L1442
.L1441:
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.L1557
.L1567:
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
	jle	.L1444
	movq	312(%rsp), %rax
	movq	%rdi, %rdx
	leaq	-40(%rax), %rsi
	leaq	(%rsi,%rbp), %rax
	.p2align 6
	.p2align 4
	.p2align 3
.L1445:
	movdqu	(%rax), %xmm0
	subq	$40, %rax
	addq	$40, %rdx
	movups	%xmm0, -40(%rdx)
	movdqu	56(%rax), %xmm0
	movups	%xmm0, -24(%rdx)
	movq	72(%rax), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rsi, %rax
	jne	.L1445
.L1444:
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
	jmp	.L1373
.L1600:
	.cfi_restore_state
	testq	%rsi, %rsi
	leaq	.LC107(%rip), %rdi
	leaq	.LC105(%rip), %rax
	cmovne	%rax, %rdi
	call	puts@PLT
	jmp	.L1558
.L1568:
	movl	$6, %edi
	call	aalloc
	movl	$109, %ecx
	movl	$1970482804, (%rax)
	movw	%cx, 4(%rax)
.L1555:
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
	jmp	.L1373
.L1598:
	.cfi_restore_state
	movq	304(%rsp), %rdi
	call	puts@PLT
	jmp	.L1558
.L1599:
	leaq	.LC14(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1558
.L1569:
	movl	$6, %edi
	call	aalloc
	movl	$109, %edx
	movl	$1970482802, (%rax)
	movw	%dx, 4(%rax)
	jmp	.L1555
.L1594:
	.cfi_restore 12
	.cfi_restore 15
	xorl	%eax, %eax
	cmpq	$0, 296(%rsp)
	setne	%al
	jmp	.L1551
.L1601:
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
	jle	.L1431
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	je	.L1602
.L1433:
	cmpl	$2, %eax
	je	.L1603
.L1434:
	addl	$1, %edx
	cmpl	%r15d, %edx
	je	.L1431
	addq	$40, %rbp
	leaq	.LC155(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	jne	.L1433
.L1602:
	movq	8(%rbp), %rsi
	leaq	.LC156(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L1434
.L1603:
	movq	16(%rbp), %rsi
	leaq	.LC157(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L1434
.L1431:
	leaq	.LC158(%rip), %rdi
	call	puts@PLT
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L1558
.L1570:
	movl	$5, %edi
	call	aalloc
	movl	$1802448481, (%rax)
	movb	$0, 4(%rax)
	jmp	.L1555
.L1593:
	.cfi_restore 12
	.cfi_restore 15
	cmpb	$0, (%rdx)
	je	.L1406
	jmp	.L1405
.L1597:
	xorl	%eax, %eax
	cmpq	$0, 248(%rsp)
	setne	%al
	jmp	.L1551
.L1571:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1768959607, (%rax)
	movl	$6778473, 3(%rax)
	jmp	.L1555
.L1572:
	movl	$7, %edi
	call	aalloc
	movl	$1869622903, (%rax)
	movl	$6778479, 3(%rax)
	jmp	.L1555
.L1591:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movl	$3, (%rbx)
	testl	%eax, %eax
	jmp	.L1556
.L1573:
	.cfi_offset 12, -40
	.cfi_restore 14
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1869033072, (%rax)
	movl	$7102831, 3(%rax)
	jmp	.L1555
.L1574:
	movl	$7, %edi
	call	aalloc
	movl	$1953705584, (%rax)
	movl	$7366004, 3(%rax)
	jmp	.L1555
.L1575:
	movl	$2, %edi
	call	aalloc
	movw	$73, (%rax)
	jmp	.L1555
.L1502:
	xorl	%edx, %edx
	jmp	.L1441
.L1576:
	movl	$2, %edi
	call	aalloc
	movw	$83, (%rax)
	jmp	.L1555
.L1577:
	movl	$2, %edi
	call	aalloc
	movw	$85, (%rax)
	jmp	.L1555
.L1578:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L1555
.L1560:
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
.L1580:
	.cfi_restore 13
	.cfi_restore 14
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 288(%rsp)
	jne	.L1604
	movq	304(%rsp), %rdx
	leaq	.LC10(%rip), %rsi
	movq	%rdx, %rdi
	movq	%rdx, 8(%rsp)
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1605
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
	jmp	.L1553
.L1579:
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
	jmp	.L1553
.L1464:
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
	jne	.L1466
	movq	208(%rsp), %rbp
.L1467:
	cmpl	$2, 240(%rsp)
	jne	.L1468
	movq	256(%rsp), %r15
.L1469:
	cmpl	$2, 288(%rsp)
	jne	.L1470
	movq	304(%rsp), %r13
.L1471:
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
	leaq	.LC177(%rip), %rdi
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
.L1552:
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
	jmp	.L1373
.L1581:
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
	leaq	.LC174(%rip), %rsi
	movq	%r14, %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1606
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
	jmp	.L1553
.L1472:
	.cfi_restore_state
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	eval_expr
	cmpl	$2, 288(%rsp)
	jne	.L1474
	movq	304(%rsp), %r15
.L1475:
	movl	noffers(%rip), %eax
	movl	%eax, %r13d
	testl	%eax, %eax
	jle	.L1476
	movq	offers(%rip), %rax
	movsd	.LC153(%rip), %xmm2
	movl	$-1, %ebp
	xorl	%edx, %edx
	movq	%r14, 648(%rsp)
	movq	%rax, %rcx
	.cfi_offset 14, -24
	movq	%rax, %r14
	movsd	%xmm2, 8(%rsp)
.L1478:
	movq	(%rcx), %rdi
	movq	%r15, %rsi
	movl	%edx, 24(%rsp)
	movq	%rcx, 16(%rsp)
	call	strcmp@PLT
	movq	16(%rsp), %rcx
	movl	24(%rsp), %edx
	testl	%eax, %eax
	jne	.L1477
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
.L1477:
	addl	$1, %edx
	addq	$24, %rcx
	cmpl	%r13d, %edx
	jne	.L1478
	cmpl	$-1, %ebp
	je	.L1607
	movl	%ebp, %eax
	leaq	.LC178(%rip), %rdi
	imulq	$24, %rax, %rax
	addq	%r14, %rax
	movq	16(%rax), %rcx
	movq	8(%rax), %rsi
	movq	(%rax), %rdx
	call	mk_wire.constprop.0
	movq	648(%rsp), %r14
	.cfi_restore 14
.L1480:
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
	jmp	.L1373
.L1607:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	648(%rsp), %r14
	.cfi_restore 14
.L1476:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L1480
.L1474:
	movl	$2, %edi
	call	aalloc
	movw	$63, (%rax)
	movq	%rax, %r15
	jmp	.L1475
.L1481:
	.cfi_restore 13
	xorl	%r8d, %r8d
	movl	%r8d, noffers(%rip)
	jmp	.L1558
.L1470:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC156(%rip), %rdx
	leaq	464(%rsp), %rdi
	leaq	464(%rsp), %r13
	call	snprintf@PLT
	jmp	.L1471
.L1468:
	movq	248(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC156(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L1469
.L1466:
	movl	$2, %edi
	call	aalloc
	movw	$63, (%rax)
	movq	%rax, %rbp
	jmp	.L1467
.L1582:
	.cfi_restore 13
	.cfi_restore 14
	leaq	.LC176(%rip), %rdi
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1605:
	.cfi_restore_state
	movq	8(%rsp), %rsi
	leaq	.LC173(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1604:
	.cfi_restore_state
	leaq	.LC172(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1385:
	.cfi_restore 12
	.cfi_restore 13
	movq	%r15, %rsi
	leaq	.LC154(%rip), %rdi
	xorl	%eax, %eax
	movq	%r12, 632(%rsp)
	movq	%r13, 640(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	call	die
.L1606:
	.cfi_restore 13
	movq	%r14, %rsi
	leaq	.LC175(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	die
.L1583:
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
	jne	.L1484
	movq	160(%rsp), %r15
.L1485:
	cmpl	$2, 288(%rsp)
	jne	.L1486
	movq	304(%rsp), %rax
	movq	%rax, 16(%rsp)
.L1487:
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
	leaq	.LC85(%rip), %rdx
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
	jmp	.L1552
.L1584:
	.cfi_restore 14
	movl	$46, %esi
	movq	%r15, %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	strrchr@PLT
	testq	%rax, %rax
	je	.L1489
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
	leaq	.LC157(%rip), %rdx
	movl	$128, %esi
	leaq	464(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	nfns(%rip), %eax
	movq	fns(%rip), %rbp
	movl	%eax, 16(%rsp)
	jmp	.L1490
.L1493:
	movq	0(%rbp), %rdi
	leaq	336(%rsp), %rsi
	movq	%rbp, 8(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1491
	movq	8(%rbp), %rdi
	leaq	464(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1547
.L1491:
	addl	$1, %r14d
	addq	$96, %rbp
.L1490:
	cmpl	16(%rsp), %r14d
	jl	.L1493
.L1489:
	movq	%r15, %rsi
	leaq	.LC179(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1547:
	movq	648(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L1488
.L1486:
	.cfi_restore_state
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC156(%rip), %rdx
	leaq	464(%rsp), %rdi
	call	snprintf@PLT
	leaq	464(%rsp), %rax
	movq	%rax, 16(%rsp)
	jmp	.L1487
.L1484:
	movq	152(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC156(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L1485
	.cfi_endproc
.LFE74:
	.size	eval_expr, .-eval_expr
	.section	.rodata.str1.1
.LC181:
	.string	"assign %s"
.LC182:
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
	jle	.L1649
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
	leaq	.L1612(%rip), %r12
	movq	%r13, 416(%rsp)
	.cfi_offset 13, -32
	movq	%rsi, %r13
	movaps	%xmm0, (%rsp)
.L1645:
	cmpl	$7, 0(%r13)
	ja	.L1610
	movl	0(%r13), %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1612:
	.long	.L1610-.L1612
	.long	.L1618-.L1612
	.long	.L1617-.L1612
	.long	.L1616-.L1612
	.long	.L1615-.L1612
	.long	.L1614-.L1612
	.long	.L1613-.L1612
	.long	.L1611-.L1612
	.text
	.p2align 4,,10
	.p2align 3
.L1696:
	cmpq	$0, 344(%rsp)
	je	.L1622
.L1630:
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
	jne	.L1692
.L1614:
	movq	24(%r13), %rsi
	leaq	336(%rsp), %rdi
	call	eval_expr
	movl	336(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1696
	cmpl	$2, 336(%rsp)
	je	.L1697
.L1622:
	subq	$-128, %r13
	cmpq	24(%rsp), %r13
	jne	.L1645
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
.L1609:
	movl	%r9d, 144(%rsp)
	movq	%r8, 152(%rsp)
	movdqa	144(%rsp), %xmm1
	movl	%ecx, 176(%rsp)
	movq	176(%rsp), %rax
	movups	%xmm1, (%r15)
	movq	%rax, 32(%r15)
	movups	%xmm0, 16(%r15)
	jmp	.L1608
	.p2align 4,,10
	.p2align 3
.L1611:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	120(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	cmpl	$4, 192(%rsp)
	jne	.L1632
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jle	.L1622
	movq	216(%rsp), %rbx
	leaq	(%rax,%rax,4), %rax
	movq	32(%rsp), %r15
	leaq	144(%rsp), %rbp
	leaq	(%rbx,%rax,8), %r14
.L1636:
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
	jne	.L1692
	addq	$40, %rbx
	cmpq	%rbx, %r14
	jne	.L1636
	movq	%rax, 48(%rsp)
	movl	%edx, 56(%rsp)
	movl	%ecx, 60(%rsp)
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1613:
	movq	24(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movl	104(%r13), %r9d
	testl	%r9d, %r9d
	jle	.L1622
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
	jmp	.L1643
	.p2align 4,,10
	.p2align 3
.L1638:
	testl	%eax, %eax
	jne	.L1642
	testb	%bpl, %bpl
	jne	.L1698
.L1642:
	addq	$1, %r13
	cmpq	%r14, %r13
	je	.L1699
.L1643:
	movq	(%r15,%r13,8), %rcx
	movl	(%rcx), %eax
	cmpl	$2, %eax
	jne	.L1638
	movq	16(%rcx), %rbx
	cmpb	$95, (%rbx)
	jne	.L1650
	cmpb	$0, 1(%rbx)
	je	.L1690
.L1650:
	leaq	.LC114(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1690
	cmpl	$2, 44(%rsp)
	jne	.L1642
	movq	80(%rsp), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1642
	.p2align 4
	.p2align 3
.L1690:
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
	jne	.L1692
	movdqa	160(%rsp), %xmm5
	movl	144(%rsp), %eax
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm5, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1615:
	movq	24(%r13), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1700
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1627
	testq	%rdx, %rdx
	jne	.L1701
.L1627:
	movq	48(%r13), %rsi
	testq	%rsi, %rsi
	je	.L1628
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
.L1628:
	movq	32(%rsp), %rax
	cmpb	$0, (%rax)
	je	.L1622
.L1703:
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
	jmp	.L1694
	.p2align 4,,10
	.p2align 3
.L1616:
	movq	32(%rsp), %r14
	movq	72(%rsp), %r15
	movq	16(%r13), %rsi
	movb	$1, (%r14)
	movq	%r15, %rdi
	call	eval_expr
.L1693:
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
.L1608:
	movq	376(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1702
	movq	%r15, %rax
	movq	432(%rsp), %r15
	addq	$440, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1618:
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
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1617:
	movl	env_n(%rip), %esi
	movq	8(%r13), %rbp
	testl	%esi, %esi
	jle	.L1686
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
	jmp	.L1623
	.p2align 4,,10
	.p2align 3
.L1621:
	subq	$48, %r14
	cmpq	%rbx, %r14
	je	.L1686
.L1623:
	movq	(%r14), %rdi
	movq	%rbp, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1621
	movq	16(%r13), %rsi
	leaq	96(%rsp), %rdi
	call	eval_expr
	movdqu	96(%rsp), %xmm1
	movups	%xmm1, 8(%r14)
	movdqu	112(%rsp), %xmm1
	movups	%xmm1, 24(%r14)
	movq	128(%rsp), %rax
	movq	%rax, 40(%r14)
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1692:
	movdqa	144(%rsp), %xmm0
	movq	72(%rsp), %r15
	movups	%xmm0, (%r15)
	movdqa	160(%rsp), %xmm0
.L1694:
	movq	176(%rsp), %rax
	movups	%xmm0, 16(%r15)
	movq	%rax, 32(%r15)
	jmp	.L1693
	.p2align 4,,10
	.p2align 3
.L1698:
	movq	64(%rsp), %rax
	cmpq	%rax, 8(%rcx)
	je	.L1690
	addq	$1, %r13
	cmpq	%r14, %r13
	jne	.L1643
	.p2align 4
	.p2align 3
.L1699:
	movq	88(%rsp), %r13
	jmp	.L1622
.L1610:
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
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1697:
	movq	352(%rsp), %rax
	testq	%rax, %rax
	je	.L1622
	cmpb	$0, (%rax)
	jne	.L1630
	jmp	.L1622
	.p2align 4,,10
	.p2align 3
.L1686:
	movq	%rbp, %rsi
	leaq	.LC181(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1700:
	cmpq	$0, 296(%rsp)
	je	.L1627
.L1626:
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
	je	.L1622
	jmp	.L1703
	.p2align 4,,10
	.p2align 3
.L1701:
	cmpb	$0, (%rdx)
	je	.L1627
	jmp	.L1626
.L1649:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	.L1609
.L1632:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC182(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1702:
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
.LC183:
	.string	"E_PRE: precondition failed in %s"
	.section	.rodata.str1.1
.LC184:
	.string	"E_FUEL: %s"
.LC185:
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
	jle	.L1705
	movq	%rbx, 168(%rsp)
	.cfi_offset 3, -56
	movq	%rdx, %rbx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	xorl	%ebp, %ebp
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rdx, %r12
	jmp	.L1708
	.p2align 4,,10
	.p2align 3
.L1737:
	movdqu	(%rbx), %xmm0
	movq	32(%rbx), %rax
	movaps	%xmm0, 112(%rsp)
	movdqu	16(%rbx), %xmm0
	movq	%rax, 144(%rsp)
	movaps	%xmm0, 128(%rsp)
.L1707:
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
	jle	.L1736
.L1708:
	testq	%r12, %r12
	jne	.L1737
	pxor	%xmm1, %xmm1
	movl	$0, 112(%rsp)
	movq	$0, 120(%rsp)
	movl	$0, 144(%rsp)
	movaps	%xmm1, 128(%rsp)
	jmp	.L1707
	.p2align 4,,10
	.p2align 3
.L1736:
	movq	168(%rsp), %rbx
	.cfi_restore 3
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r12
	.cfi_restore 12
.L1705:
	movq	48(%r15), %rsi
	testq	%rsi, %rsi
	je	.L1709
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1738
	movq	80(%rsp), %rdx
	cmpl	$2, 64(%rsp)
	jne	.L1711
	testq	%rdx, %rdx
	jne	.L1739
.L1711:
	movq	8(%r15), %rsi
	leaq	.LC183(%rip), %rdi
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
.L1738:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1711
.L1709:
	cmpb	$0, 72(%r15)
	je	.L1713
	cmpq	$0, 64(%r15)
	jle	.L1740
.L1713:
	movl	88(%r15), %edx
	movq	80(%r15), %rsi
	leaq	16(%rsp), %rdi
	leaq	15(%rsp), %rcx
	movb	$0, 15(%rsp)
	call	eval_stmts
	cmpq	$0, 56(%r15)
	je	.L1714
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
	je	.L1741
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L1716
	cmpl	$2, 64(%rsp)
	je	.L1742
.L1716:
	movq	8(%r15), %rsi
	leaq	.LC185(%rip), %rdi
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
.L1741:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1716
.L1714:
	movdqa	16(%rsp), %xmm0
	movq	48(%rsp), %rax
	movl	%r14d, env_n(%rip)
	movups	%xmm0, 0(%r13)
	movdqa	32(%rsp), %xmm0
	movq	%rax, 32(%r13)
	movups	%xmm0, 16(%r13)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1743
	movq	%r13, %rax
	movq	200(%rsp), %r14
	movq	192(%rsp), %r13
	movq	208(%rsp), %r15
	addq	$216, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L1742:
	.cfi_restore_state
	cmpb	$0, (%rdx)
	jne	.L1714
	jmp	.L1716
.L1739:
	cmpb	$0, (%rdx)
	jne	.L1709
	jmp	.L1711
.L1740:
	movq	8(%r15), %rsi
	leaq	.LC184(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
.L1743:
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
.LC186:
	.string	" (needs kernels)"
.LC187:
	.string	"--version"
.LC188:
	.string	"lyn 1.6.3-wave3"
.LC189:
	.string	"--fmt"
.LC190:
	.string	"m %s\n\n"
.LC191:
	.string	"r %s {\n"
.LC192:
	.string	"  %s: I\n"
.LC193:
	.string	"}\n"
.LC194:
	.string	"e %s {\n"
.LC195:
	.string	"  %s\n"
.LC196:
	.string	".f "
.LC197:
	.string	"f "
.LC198:
	.string	"%s("
.LC199:
	.string	"%s: I"
.LC200:
	.string	") > U / io {\n  /* body */\n}\n"
.LC201:
	.string	"harness"
.LC202:
	.string	"li "
.LC203:
	.string	"\n#"
	.section	.rodata.str1.8
	.align 8
.LC204:
	.string	"E540: prose/markdown is not wire\n"
	.section	.rodata.str1.1
.LC205:
	.string	"E542:need-kind\n"
.LC206:
	.string	"\"li\""
.LC207:
	.string	"lyn_intent"
	.section	.rodata.str1.8
	.align 8
.LC208:
	.string	"E540: not a lyn_intent envelope\n"
	.section	.rodata.str1.1
.LC209:
	.string	"\"k\""
.LC210:
	.string	"\"c\""
.LC211:
	.string	"\"r\""
.LC212:
	.string	"\"b\""
.LC213:
	.string	"\"f\""
.LC214:
	.string	"E542:need-kind-or-fields\n"
.LC215:
	.string	"b "
	.section	.rodata.str1.8
	.align 8
.LC216:
	.base64	"eyJsaSI6MSwiayI6IiVzIiwiYyI6JXMsInIiOiIlcyIsImIiOiIlcyIsImYiOiVzfQoA"
	.section	.rodata.str1.1
.LC217:
	.string	"--vm"
.LC218:
	.string	"--compile"
.LC219:
	.string	"-o"
.LC220:
	.string	"compile: no main"
.LC221:
	.string	"write"
.LC222:
	.string	"LYNBC001"
.LC223:
	.base64	"Y29tcGlsZWQgJXMg4oaSICVzCgA="
.LC224:
	.string	"--emit-asm"
.LC225:
	.string	"emit-asm %s \342\206\222 %s%s\n"
.LC226:
	.string	"--aot"
.LC227:
	.string	"--build"
.LC228:
	.string	"--check"
.LC229:
	.string	"--safe-check"
.LC230:
	.string	"check ok"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB110:
	.cfi_startproc
	subq	$216, %rsp
	.cfi_def_cfa_offset 224
	movq	%fs:40, %rax
	movq	%rax, 152(%rsp)
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	cmpl	$1, %edi
	.cfi_offset 3, -56
	jle	.L1912
	movq	8(%rsi), %rbx
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rsi, %r12
	leaq	.LC187(%rip), %rsi
	movq	%r13, 192(%rsp)
	.cfi_offset 13, -32
	movl	%edi, %r13d
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1913
	leaq	.LC189(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	call	strcmp@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L1748
	cmpl	$2, %r13d
	je	.L1909
	movq	16(%r12), %rdi
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	load_pipeline
	movq	cur_mod(%rip), %rsi
	xorl	%eax, %eax
	leaq	.LC190(%rip), %rdi
	call	printf@PLT
	cmpl	$0, nrecs(%rip)
	jle	.L1750
	xorl	%r14d, %r14d
	leaq	.LC193(%rip), %r12
	.p2align 4
	.p2align 3
.L1753:
	movq	recs(%rip), %rax
	movq	%r14, %r13
	leaq	.LC191(%rip), %rdi
	salq	$5, %r13
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	movl	24(%rax), %esi
	testl	%esi, %esi
	jle	.L1751
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1752:
	movq	8(%rax), %rax
	leaq	.LC192(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 24(%rax)
	jg	.L1752
.L1751:
	movq	%r12, %rdi
	addq	$1, %r14
	call	puts@PLT
	cmpl	%r14d, nrecs(%rip)
	jg	.L1753
.L1750:
	cmpl	$0, nenums(%rip)
	jle	.L1754
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	leaq	.LC193(%rip), %r12
	.p2align 4
	.p2align 3
.L1757:
	movq	enums(%rip), %rax
	leaq	.LC194(%rip), %rdi
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	movl	16(%rax), %ecx
	testl	%ecx, %ecx
	jle	.L1755
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1756:
	movq	8(%rax), %rax
	leaq	.LC195(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 16(%rax)
	jg	.L1756
.L1755:
	movq	%r12, %rdi
	addl	$1, %r14d
	addq	$24, %r13
	call	puts@PLT
	cmpl	nenums(%rip), %r14d
	jl	.L1757
.L1754:
	cmpl	$0, nfns(%rip)
	jle	.L1898
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1763:
	movq	fns(%rip), %r12
	addq	%r13, %r12
	cmpb	$0, 16(%r12)
	je	.L1758
	leaq	.LC196(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L1759:
	movq	8(%r12), %rsi
	leaq	.LC198(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	32(%r12), %edx
	testl	%edx, %edx
	jle	.L1760
	xorl	%ebx, %ebx
	jmp	.L1762
	.p2align 4,,10
	.p2align 3
.L1761:
	movq	%rbx, %rax
	leaq	.LC199(%rip), %rdi
	addq	$1, %rbx
	salq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	cmpl	%ebx, 32(%r12)
	jle	.L1760
.L1762:
	testq	%rbx, %rbx
	je	.L1761
	leaq	.LC155(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1761
.L1748:
	.cfi_restore 14
	leaq	.LC201(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1764
	cmpl	$2, %r13d
	je	.L1909
	movq	16(%r12), %rdi
	call	read_file
	movl	$8388627, %edx
	movq	%rax, %rbx
	movq	%rax, %rbp
	jmp	.L1765
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1767:
	addq	$1, %rbp
.L1765:
	movzbl	0(%rbp), %r12d
	leal	-9(%r12), %eax
	cmpb	$23, %al
	ja	.L1766
	btq	%rax, %rdx
	jc	.L1767
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1819
.L1778:
	movq	%rbx, %r12
	testq	%rbx, %rbx
	jne	.L1770
	jmp	.L1914
	.p2align 4,,10
	.p2align 3
.L1779:
	movb	$0, (%rax)
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1780
	leaq	1(%r13), %r12
.L1770:
	cmpb	$0, (%r12)
	je	.L1774
	movl	$10, %esi
	movq	%r12, %rdi
	call	strchr@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1779
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1780
.L1774:
	cmpb	$123, 0(%rbp)
	je	.L1772
.L1900:
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	testq	%rbx, %rbx
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	je	.L1777
	xorl	%eax, %eax
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	xorl	%ebp, %ebp
	movq	%rax, 24(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.L1776
	.p2align 4,,10
	.p2align 3
.L1915:
	cmpb	$32, 1(%rbx)
	jne	.L1787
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
.L1788:
	testq	%r15, %r15
	je	.L1796
	movb	$10, (%r15)
	leaq	1(%r15), %rbx
.L1776:
	cmpb	$0, (%rbx)
	je	.L1796
	movl	$10, %esi
	movq	%rbx, %rdi
	call	strchr@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L1785
	movb	$0, (%rax)
.L1785:
	movzbl	(%rbx), %eax
	cmpl	$107, %eax
	je	.L1915
.L1787:
	cmpl	$99, %eax
	jne	.L1790
	cmpb	$32, 1(%rbx)
	jne	.L1790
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
	jmp	.L1788
	.p2align 4,,10
	.p2align 3
.L1760:
	.cfi_restore 15
	leaq	.LC200(%rip), %rdi
	addl	$1, %ebp
	addq	$96, %r13
	call	puts@PLT
	cmpl	nfns(%rip), %ebp
	jl	.L1763
.L1898:
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
.L1747:
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1916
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
.L1758:
	.cfi_def_cfa_offset 224
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC197(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1759
.L1913:
	.cfi_restore 6
	.cfi_restore 14
	leaq	.LC188(%rip), %rdi
	call	puts@PLT
	jmp	.L1747
.L1764:
	.cfi_offset 6, -48
	leaq	.LC217(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1798
	cmpl	$2, %r13d
	je	.L1909
	movq	16(%r12), %rdi
	call	bc_run
	movq	176(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1747
	.p2align 4,,10
	.p2align 3
.L1790:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$114, %eax
	jne	.L1792
	cmpb	$32, 1(%rbx)
	jne	.L1792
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
	jmp	.L1788
.L1792:
	movl	$2, %edx
	leaq	.LC215(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1917
	movl	$2, %edx
	leaq	.LC197(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1918
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L1788
	cmpb	$108, %al
	je	.L1788
	movq	%rbx, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1788
.L1911:
	movq	stderr(%rip), %rcx
	movl	$33, %edx
	movl	$1, %esi
	leaq	.LC204(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1917:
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
	jmp	.L1788
.L1796:
	testq	%rbp, %rbp
	je	.L1777
	testq	%r12, %r12
	je	.L1777
	movq	16(%rsp), %r8
	testq	%r13, %r13
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orb	%dl, %al
	jne	.L1777
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.L1777
	movq	%rax, %r9
	movq	%rbp, %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	leaq	.LC216(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1747
.L1918:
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
	jmp	.L1788
.L1766:
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1778
	testb	%r12b, %r12b
	je	.L1774
	cmpb	$123, %r12b
	je	.L1774
.L1819:
	movl	$3, %edx
	leaq	.LC202(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1900
	leaq	.LC203(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1778
	jmp	.L1900
.L1798:
	leaq	.LC218(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1919
	leaq	.LC224(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1809
	cmpl	$4, %r13d
	jle	.L1909
	movq	24(%r12), %rdi
	leaq	.LC219(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1909
	movq	16(%r12), %rbx
	movq	32(%r12), %rbp
	movq	%rbx, %rdi
	call	load_pipeline
	movq	%rbp, %rdi
	call	aot_emit_all
	cmpl	$0, aot_use_kernels(%rip)
	je	.L1824
	leaq	.LC186(%rip), %r8
.L1810:
	movq	stderr(%rip), %rdi
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	xorl	%eax, %eax
	leaq	.LC225(%rip), %rsi
	call	fprintf@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1747
.L1772:
	.cfi_restore_state
	leaq	.LC206(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1920
.L1782:
	leaq	.LC209(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1783
	leaq	.LC210(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1783
	leaq	.LC211(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1783
	leaq	.LC212(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1783
	leaq	.LC213(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1783
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L1921
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1747
.L1919:
	.cfi_restore_state
	cmpl	$4, %r13d
	jle	.L1909
	movq	24(%r12), %rdi
	leaq	.LC219(%rip), %rsi
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	call	strcmp@PLT
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L1749
	movq	16(%r12), %rdi
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	$12, %ecx
	movl	%r15d, %eax
	leaq	96(%rsp), %rdi
	rep stosl
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1800
.L1802:
	movq	8(%rbp), %rdi
	leaq	.LC75(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r15d
	addq	$96, %rbp
.L1800:
	cmpl	%r13d, %r15d
	jl	.L1802
	testq	%rbx, %rbx
	je	.L1922
	movl	88(%rbx), %edx
	movq	80(%rbx), %rsi
	leaq	96(%rsp), %rdi
	call	compile_stmts
	movl	108(%rsp), %edx
	cmpl	%edx, 104(%rsp)
	jl	.L1804
	testl	%edx, %edx
	leal	(%rdx,%rdx), %eax
	movl	$256, %edx
	movq	96(%rsp), %rdi
	cmove	%edx, %eax
	movslq	%eax, %rsi
	movl	%eax, 108(%rsp)
	call	realloc@PLT
	movq	%rax, 96(%rsp)
.L1804:
	movslq	104(%rsp), %rax
	leaq	.LC174(%rip), %rsi
	leal	1(%rax), %edx
	movl	%edx, 104(%rsp)
	movq	96(%rsp), %rdx
	movb	$0, (%rdx,%rax)
	movq	32(%r12), %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1923
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	xorl	%ebx, %ebx
	leaq	.LC222(%rip), %rdi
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
	jmp	.L1807
.L1808:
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
.L1807:
	cmpl	%ebx, 120(%rsp)
	jg	.L1808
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
	leaq	.LC223(%rip), %rsi
	call	fprintf@PLT
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1747
.L1921:
	.cfi_offset 6, -48
	movq	stdout(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1747
.L1920:
	.cfi_restore_state
	leaq	.LC207(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1782
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	leaq	.LC208(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1809:
	.cfi_restore_state
	leaq	.LC226(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1811
	leaq	.LC227(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1811
	leaq	.LC228(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1813
	leaq	.LC229(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1813
	cmpb	$45, (%rbx)
	je	.L1909
	movq	%rbx, %rdi
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1815
.L1817:
	movq	8(%rbp), %rdi
	leaq	.LC75(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r12d
	addq	$96, %rbp
.L1815:
	cmpl	%r12d, %r13d
	jg	.L1817
	testq	%rbx, %rbx
	je	.L1924
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1747
.L1811:
	.cfi_restore_state
	cmpl	$4, %r13d
	jle	.L1909
	movq	24(%r12), %rdi
	leaq	.LC219(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1909
	movq	32(%r12), %rsi
	movq	16(%r12), %rdi
	call	aot_build
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1747
.L1824:
	.cfi_restore_state
	leaq	.LC128(%rip), %r8
	jmp	.L1810
.L1813:
	cmpl	$2, %r13d
	je	.L1909
	movq	16(%r12), %rdi
	call	load_pipeline
	leaq	.LC230(%rip), %rdi
	call	puts@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1747
.L1914:
	.cfi_restore_state
	cmpb	$123, 0(%rbp)
	je	.L1772
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1777:
	movq	stderr(%rip), %rcx
	movl	$15, %edx
	movl	$1, %esi
	leaq	.LC205(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1780:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L1911
.L1912:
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
.L1749:
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	usage
.L1909:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	jmp	.L1749
.L1916:
	.cfi_restore 6
	.cfi_restore 15
	movq	%rbp, 176(%rsp)
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L1783:
	.cfi_restore 14
	.cfi_restore 15
	movq	stderr(%rip), %rcx
	movl	$25, %edx
	leaq	.LC214(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1924:
	.cfi_restore_state
	leaq	.LC76(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1923:
	.cfi_restore 14
	leaq	.LC221(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L1922:
	.cfi_restore_state
	leaq	.LC220(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	die
	.cfi_endproc
.LFE110:
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.type	CSWTCH.363, @object
	.size	CSWTCH.363, 4
CSWTCH.363:
	.byte	5
	.byte	3
	.byte	6
	.byte	4
	.section	.rodata.str1.1
.LC231:
	.string	"rdi"
.LC232:
	.string	"rsi"
.LC233:
	.string	"rdx"
.LC234:
	.string	"rcx"
.LC235:
	.string	"r8"
.LC236:
	.string	"r9"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	reg.0, @object
	.size	reg.0, 48
reg.0:
	.quad	.LC231
	.quad	.LC232
	.quad	.LC233
	.quad	.LC234
	.quad	.LC235
	.quad	.LC236
	.set	reg.1,reg.0
	.local	aot_use_kernels
	.comm	aot_use_kernels,4,4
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
	.quad	.LC129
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
.LC153:
	.long	0
	.long	-1074790400
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
