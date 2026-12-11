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
	.string	"lyn 1.7.0-wave4\n  lyn <file> | --check | --fmt | harness | --compile | --vm | --aot in -o bin | --emit-asm in -o out.S | --version\n"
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
	.p2align 4
	.type	astr, @function
astr:
.LFB26:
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
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	addq	$8, %rsp
	.cfi_def_cfa_offset 24
	movq	%rbx, %rdx
	movq	%rbp, %rsi
	popq	%rbx
	.cfi_def_cfa_offset 16
	movq	%rax, %rdi
	popq	%rbp
	.cfi_def_cfa_offset 8
	jmp	memcpy@PLT
	.cfi_endproc
.LFE26:
	.size	astr, .-astr
	.p2align 4
	.type	acat, @function
acat:
.LFB28:
	.cfi_startproc
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	movq	%rdi, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	movq	%rsi, %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	call	strlen@PLT
	movq	%rbp, %rdi
	movq	%rax, %rbx
	call	strlen@PLT
	leaq	1(%rbx,%rax), %rdi
	call	aalloc
	movq	%r12, %rsi
	movq	%rax, %rdi
	movq	%rax, %rbx
	call	stpcpy@PLT
	movq	%rbp, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movq	%rbx, %rax
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE28:
	.size	acat, .-acat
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
	jle	.L117
	movq	%rbp, 288(%rsp)
	.cfi_offset 6, -32
	movq	fns(%rip), %rbp
	movq	%r12, 296(%rsp)
	.cfi_offset 12, -24
	movq	%rdi, %r12
	movq	%r13, 304(%rsp)
	.cfi_offset 13, -16
	xorl	%r13d, %r13d
	jmp	.L121
	.p2align 4,,10
	.p2align 3
.L131:
	movq	8(%rbx), %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L129
	addq	$1, %r13
	cmpl	%r13d, nfns(%rip)
	jle	.L130
.L121:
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
	jne	.L131
.L129:
	movq	288(%rsp), %rbp
	.cfi_restore 6
	movq	296(%rsp), %r12
	.cfi_restore 12
	movq	304(%rsp), %r13
	.cfi_restore 13
.L116:
	movq	264(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L132
	movq	%rbx, %rax
	movq	280(%rsp), %rbx
	addq	$312, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L130:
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
.L117:
	xorl	%ebx, %ebx
	jmp	.L116
.L132:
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
	je	.L134
	movaps	%xmm0, 80(%rsp)
	movaps	%xmm1, 96(%rsp)
	movaps	%xmm2, 112(%rsp)
	movaps	%xmm3, 128(%rsp)
	movaps	%xmm4, 144(%rsp)
	movaps	%xmm5, 160(%rsp)
	movaps	%xmm6, 176(%rsp)
	movaps	%xmm7, 192(%rsp)
.L134:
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
	je	.L140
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
.L140:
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
	subq	$12904, %rsp
	.cfi_def_cfa_offset 12912
	movq	%fs:40, %rsi
	movq	%rsi, 12840(%rsp)
	leaq	.LC10(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L203
	leaq	12832(%rsp), %rdi
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	movq	%r13, 12880(%rsp)
	.cfi_offset 13, -32
	movq	%rax, %r13
	call	fread@PLT
	movq	%rbx, 12856(%rsp)
	movabsq	$3544385972173953356, %rax
	cmpq	%rax, 12832(%rsp)
	movq	%rbp, 12864(%rsp)
	movq	%r12, 12872(%rsp)
	movq	%r14, 12888(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	jne	.L204
	leaq	24(%rsp), %rdi
	movq	%r13, %rcx
	movl	$1, %edx
	movl	$4, %esi
	call	fread@PLT
	movl	24(%rsp), %edi
	movl	$8, %esi
	leaq	28(%rsp), %r14
	movq	%rdi, %rbx
	call	calloc@PLT
	movq	%rax, %r12
	testl	%ebx, %ebx
	je	.L144
	xorl	%ebp, %ebp
	leaq	28(%rsp), %r14
	.p2align 4
	.p2align 3
.L145:
	movq	%r13, %rcx
	movl	$1, %edx
	movl	$4, %esi
	movq	%r14, %rdi
	call	fread@PLT
	movl	28(%rsp), %ebx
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
	cmpl	24(%rsp), %ebp
	jb	.L145
.L144:
	movq	%r13, %rcx
	movl	$1, %edx
	movl	$4, %esi
	movq	%r14, %rdi
	call	fread@PLT
	movl	28(%rsp), %ebx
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
	leaq	32(%rsp), %rdi
	movl	$2560, %edx
	xorl	%esi, %esi
	call	memset@PLT
	movl	28(%rsp), %r13d
	addq	%r14, %r13
	cmpq	%r13, %r14
	jnb	.L141
	movq	%r15, 12896(%rsp)
	movq	%r14, %rax
	xorl	%ebx, %ebx
	leaq	.L149(%rip), %rbp
	.cfi_offset 15, -16
	.p2align 4
	.p2align 3
.L174:
	movzbl	(%rax), %ecx
	leaq	1(%rax), %r15
	cmpb	$19, %cl
	ja	.L147
	movzbl	%cl, %edx
	movslq	0(%rbp,%rdx,4), %rdx
	addq	%rbp, %rdx
	jmp	*%rdx
	.section	.rodata
	.align 4
	.align 4
.L149:
	.long	.L202-.L149
	.long	.L178-.L149
	.long	.L179-.L149
	.long	.L157-.L149
	.long	.L157-.L149
	.long	.L157-.L149
	.long	.L157-.L149
	.long	.L156-.L149
	.long	.L155-.L149
	.long	.L180-.L149
	.long	.L181-.L149
	.long	.L152-.L149
	.long	.L152-.L149
	.long	.L152-.L149
	.long	.L152-.L149
	.long	.L152-.L149
	.long	.L152-.L149
	.long	.L182-.L149
	.long	.L183-.L149
	.long	.L148-.L149
	.text
	.p2align 4,,10
	.p2align 3
.L152:
	leal	-1(%rbx), %edx
	subl	$2, %ebx
	movslq	%edx, %rax
	movslq	%ebx, %rbx
	leaq	(%rax,%rax,4), %rax
	movq	2600(%rsp,%rax,8), %rsi
	leaq	(%rbx,%rbx,4), %rax
	movq	2600(%rsp,%rax,8), %rax
	cmpb	$11, %cl
	je	.L205
	cmpb	$12, %cl
	je	.L206
	cmpb	$13, %cl
	jne	.L172
	xorl	%edi, %edi
	cmpq	%rsi, %rax
	setl	%dil
	jmp	.L170
	.p2align 4,,10
	.p2align 3
.L157:
	leal	-1(%rbx), %edi
	subl	$2, %ebx
	movslq	%edi, %rax
	movslq	%ebx, %rbx
	leaq	(%rax,%rax,4), %rax
	movq	2600(%rsp,%rax,8), %rsi
	leaq	(%rbx,%rbx,4), %rax
	movq	2600(%rsp,%rax,8), %rax
	cmpb	$3, %cl
	je	.L207
	cmpb	$4, %cl
	je	.L163
	cmpb	$5, %cl
	je	.L208
	testq	%rsi, %rsi
	je	.L162
	cqto
	idivq	%rsi
	movq	%rax, %rsi
	jmp	.L162
	.p2align 4,,10
	.p2align 3
.L155:
	leal	-1(%rbx), %edx
	subl	$2, %ebx
	movslq	%edx, %rax
	movslq	%ebx, %rbx
	movl	%edx, 12(%rsp)
	leaq	(%rbx,%rbx,4), %rbx
	leaq	(%rax,%rax,4), %rax
	movq	2608(%rsp,%rbx,8), %rdi
	movq	2608(%rsp,%rax,8), %rsi
	call	acat
	movl	$2, 2592(%rsp,%rbx,8)
	movq	%rax, 2608(%rsp,%rbx,8)
	movq	%r15, %rax
	movq	$0, 2600(%rsp,%rbx,8)
	movq	$0, 2616(%rsp,%rbx,8)
	movl	$0, 2624(%rsp,%rbx,8)
	movl	12(%rsp), %ebx
	.p2align 4
	.p2align 3
.L160:
	cmpq	%r13, %rax
	jb	.L174
.L202:
	movq	12896(%rsp), %r15
	.cfi_restore 15
.L141:
	movq	12840(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L209
	movq	12856(%rsp), %rbx
	.cfi_restore 3
	movq	12864(%rsp), %rbp
	.cfi_restore 6
	movq	12872(%rsp), %r12
	.cfi_restore 12
	movq	12880(%rsp), %r13
	.cfi_restore 13
	movq	12888(%rsp), %r14
	.cfi_restore 14
	addq	$12904, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L148:
	.cfi_def_cfa_offset 12912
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
	jmp	.L160
	.p2align 4,,10
	.p2align 3
.L156:
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rdx
	imulq	$40, %rax, %rax
	cmpl	$2, 2592(%rsp,%rdx,8)
	je	.L210
	movq	2600(%rsp,%rax), %rsi
	leaq	.LC14(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L167:
	movq	%r15, %rax
	jmp	.L160
.L183:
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
	subl	$1, %ebx
	leaq	(%rdi,%rdi,4), %rsi
	addq	$9, %rax
	movslq	%ebx, %rcx
	leaq	(%rcx,%rcx,4), %rdi
	movdqu	2592(%rsp,%rdi,8), %xmm0
	movq	2624(%rsp,%rdi,8), %rcx
	movups	%xmm0, 32(%rsp,%rsi,8)
	movdqu	2608(%rsp,%rdi,8), %xmm0
	movq	%rcx, 64(%rsp,%rsi,8)
	movups	%xmm0, 48(%rsp,%rsi,8)
	jmp	.L160
.L182:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L151:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L151
	leaq	(%rdi,%rdi,4), %rdi
	movslq	%ebx, %rdx
	addq	$9, %rax
	addl	$1, %ebx
	movdqu	32(%rsp,%rdi,8), %xmm0
	leaq	(%rdx,%rdx,4), %rsi
	movq	64(%rsp,%rdi,8), %rcx
	movups	%xmm0, 2592(%rsp,%rsi,8)
	movdqu	48(%rsp,%rdi,8), %xmm0
	movq	%rcx, 2624(%rsp,%rsi,8)
	movups	%xmm0, 2608(%rsp,%rsi,8)
	jmp	.L160
.L181:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L153:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L153
	subl	$1, %ebx
	addq	%r14, %rdi
	addq	$9, %rax
	movslq	%ebx, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	cmpq	$0, 2600(%rsp,%rdx,8)
	cmove	%rdi, %rax
	jmp	.L160
.L180:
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
	leaq	(%r14,%rdi), %rax
	jmp	.L160
.L179:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L158:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L158
	movslq	%ebx, %rdx
	movq	(%r12,%rdi,8), %rcx
	addq	$9, %rax
	addl	$1, %ebx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$2, 2592(%rsp,%rdx,8)
	movq	$0, 2600(%rsp,%rdx,8)
	movq	%rcx, 2608(%rsp,%rdx,8)
	movq	$0, 2616(%rsp,%rdx,8)
	movl	$0, 2624(%rsp,%rdx,8)
	jmp	.L160
.L178:
	xorl	%edx, %edx
	xorl	%edi, %edi
	.p2align 5
	.p2align 4
	.p2align 3
.L159:
	movzbl	1(%rax,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.L159
	movslq	%ebx, %rdx
	pxor	%xmm0, %xmm0
	addq	$9, %rax
	addl	$1, %ebx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$1, 2592(%rsp,%rdx,8)
	movq	%rdi, 2600(%rsp,%rdx,8)
	movl	$0, 2624(%rsp,%rdx,8)
	movups	%xmm0, 2608(%rsp,%rdx,8)
	jmp	.L160
.L207:
	addq	%rax, %rsi
.L162:
	leaq	(%rbx,%rbx,4), %rax
	pxor	%xmm0, %xmm0
	movl	%edi, %ebx
	movl	$1, 2592(%rsp,%rax,8)
	movq	%rsi, 2600(%rsp,%rax,8)
	movl	$0, 2624(%rsp,%rax,8)
	movups	%xmm0, 2608(%rsp,%rax,8)
	movq	%r15, %rax
	jmp	.L160
.L210:
	movq	2608(%rsp,%rax), %rdi
	call	puts@PLT
	jmp	.L167
.L205:
	xorl	%edi, %edi
	cmpq	%rsi, %rax
	sete	%dil
.L170:
	leaq	(%rbx,%rbx,4), %rax
	pxor	%xmm0, %xmm0
	movl	%edi, %ebx
	movq	%rbx, 2600(%rsp,%rax,8)
	movl	%edx, %ebx
	movl	$1, 2592(%rsp,%rax,8)
	movl	$0, 2624(%rsp,%rax,8)
	movups	%xmm0, 2608(%rsp,%rax,8)
	movq	%r15, %rax
	jmp	.L160
.L208:
	imulq	%rax, %rsi
	jmp	.L162
.L163:
	subq	%rsi, %rax
	movq	%rax, %rsi
	jmp	.L162
.L172:
	cmpb	$14, %cl
	jne	.L173
	xorl	%edi, %edi
	cmpq	%rsi, %rax
	setg	%dil
	jmp	.L170
.L173:
	xorl	%edi, %edi
	cmpq	%rsi, %rax
	setle	%dil
	cmpb	$15, %cl
	je	.L170
	xorl	%edi, %edi
	cmpq	%rsi, %rax
	setge	%dil
	jmp	.L170
.L206:
	xorl	%edi, %edi
	cmpq	%rsi, %rax
	setne	%dil
	jmp	.L170
.L147:
	movzbl	%cl, %esi
	leaq	.LC15(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L203:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC12(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 12856(%rsp)
	movq	%rbp, 12864(%rsp)
	movq	%r12, 12872(%rsp)
	movq	%r13, 12880(%rsp)
	movq	%r14, 12888(%rsp)
	movq	%r15, 12896(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L209:
	.cfi_restore 15
	movq	%r15, 12896(%rsp)
	.cfi_remember_state
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L204:
	.cfi_restore_state
	leaq	.LC13(%rip), %rdi
	xorl	%eax, %eax
	movq	%r15, 12896(%rsp)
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
.LC19:
	.string	"zap_inbox_put"
	.section	.rodata.str1.8
	.align 8
.LC20:
	.string	"E311: print/wire_out/zap_inbox needs / io"
	.section	.rodata.str1.1
.LC21:
	.string	"read_file"
.LC22:
	.string	"write_file"
.LC23:
	.string	"read_file_soft"
.LC24:
	.string	"E311: fs op needs / fs"
.LC25:
	.string	"http_get"
.LC26:
	.string	"E311: http_get needs / net"
.LC27:
	.string	"str_concat"
.LC28:
	.string	"env_get"
.LC29:
	.string	"intent_k"
.LC30:
	.string	"zap_handle"
.LC31:
	.string	"zap_inbox_last"
.LC32:
	.string	"taint"
.LC33:
	.string	"verify_gate"
.LC34:
	.string	"epi_tag"
.LC35:
	.string	"epi_unwrap"
.LC36:
	.string	"str_len"
.LC37:
	.string	"abs"
.LC38:
	.string	"list_sum"
.LC39:
	.string	"h_offer"
.LC40:
	.string	"h_claim"
.LC41:
	.string	"handshake_offer"
.LC42:
	.string	"handshake_claim"
.LC43:
	.string	"h_clear"
.LC44:
	.string	"handshake_clear"
.LC45:
	.string	"list_rev"
.LC46:
	.string	"is_tainted"
	.text
	.p2align 4
	.type	check_expr, @function
check_expr:
.LFB62:
	.cfi_startproc
	movl	(%rdi), %ecx
	cmpl	$8, %ecx
	ja	.L339
	leaq	.L214(%rip), %rdx
	movl	%ecx, %eax
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movslq	(%rdx,%rax,4), %rax
	movq	%rbx, 16(%rsp)
	.cfi_offset 3, -32
	movq	%rdi, %rbx
	movq	%rbp, 24(%rsp)
	.cfi_offset 6, -24
	movq	%rsi, %rbp
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L214:
	.long	.L222-.L214
	.long	.L221-.L214
	.long	.L220-.L214
	.long	.L219-.L214
	.long	.L218-.L214
	.long	.L217-.L214
	.long	.L216-.L214
	.long	.L215-.L214
	.long	.L344-.L214
	.text
	.p2align 4,,10
	.p2align 3
.L217:
	movq	48(%rdi), %rdi
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	call	check_expr
.L344:
	movl	$3, 4(%rbx)
	movl	$3, %ecx
.L211:
	movq	16(%rsp), %rbx
	movq	24(%rsp), %rbp
	movl	%ecx, %eax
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
	movl	80(%rdi), %edi
	xorl	%edx, %edx
	testl	%edi, %edi
	jle	.L224
.L223:
	movq	72(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, (%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 80(%rbx)
	jg	.L223
.L224:
	movl	$5, 4(%rbx)
	movl	$5, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L222:
	movl	$1, 4(%rdi)
	movl	$1, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L219:
	movl	40(%rdi), %esi
	movq	%r14, 32(%rsp)
	xorl	%edx, %edx
	testl	%esi, %esi
	.cfi_offset 14, -16
	jle	.L226
.L225:
	movq	32(%rbx), %rax
	movq	%rbp, %rsi
	movl	%ecx, 12(%rsp)
	movq	%rdx, (%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	(%rsp), %rdx
	movl	12(%rsp), %ecx
	addq	$1, %rdx
	cmpl	%edx, 40(%rbx)
	jg	.L225
.L226:
	movq	24(%rbx), %rax
	leaq	.LC17(%rip), %rsi
	movl	%ecx, (%rsp)
	movq	%rax, %rdi
	movq	%rax, %r14
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L234
	testq	%rbp, %rbp
	je	.L235
	cmpb	$0, 40(%rbp)
	je	.L236
.L235:
	xorl	%ecx, %ecx
.L346:
	movl	%ecx, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L218:
	movq	48(%rdi), %rdi
	movq	%r14, 32(%rsp)
	.cfi_offset 14, -16
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	movl	%eax, %r14d
	call	check_expr
	cmpl	$1, %r14d
	je	.L252
	cmpl	$6, %r14d
	jne	.L231
.L252:
	cmpl	$1, %eax
	je	.L233
	cmpl	$6, %eax
	je	.L233
.L231:
	leaq	.LC16(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L216:
	.cfi_restore 14
	movl	$0, 4(%rdi)
	xorl	%ecx, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L221:
	movl	$2, 4(%rdi)
.L228:
	movl	$2, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L220:
	movl	$6, 4(%rdi)
.L212:
	movl	$6, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L233:
	.cfi_offset 14, -16
	movl	$1, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	$1, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L234:
	.cfi_restore_state
	leaq	.LC18(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L345
	leaq	.LC19(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L345
	leaq	.LC21(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L242
	leaq	.LC22(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L242
	leaq	.LC23(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L242
	leaq	.LC25(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L245
	testq	%rbp, %rbp
	je	.L244
	cmpb	$0, 42(%rbp)
	je	.L347
	.p2align 4
	.p2align 3
.L244:
	movl	$2, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L228
	.p2align 4,,10
	.p2align 3
.L345:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L239
	cmpb	$0, 40(%rbp)
	je	.L236
.L239:
	movl	$2, %ecx
	jmp	.L346
	.p2align 4,,10
	.p2align 3
.L242:
	testq	%rbp, %rbp
	je	.L244
	cmpb	$0, 41(%rbp)
	jne	.L244
	leaq	.LC24(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L245:
	leaq	.LC27(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC28(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC29(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC30(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC31(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC32(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC33(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC34(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC35(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC36(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L233
	leaq	.LC37(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L233
	leaq	.LC38(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L233
	leaq	.LC39(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC40(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC41(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC42(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L244
	leaq	.LC43(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L246
	leaq	.LC44(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L246
	leaq	.LC45(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L343
	leaq	.LC46(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	movl	(%rsp), %ecx
	testl	%eax, %eax
	je	.L348
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L249
	movq	24(%rbx), %rdi
	call	find_fn
	movl	36(%rax), %ecx
	jmp	.L346
.L347:
	leaq	.LC26(%rip), %rdi
	call	die
.L249:
	movl	$6, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L212
.L348:
	.cfi_restore_state
	movl	$3, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L211
.L343:
	.cfi_restore_state
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L224
.L246:
	.cfi_restore_state
	xorl	%eax, %eax
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	xorl	%ecx, %ecx
	movl	%eax, 4(%rbx)
	jmp	.L211
.L236:
	.cfi_restore_state
	leaq	.LC20(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L339:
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
	jle	.L381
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
.L359:
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L351
	movq	%r12, %rsi
	call	check_expr
.L351:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L352
	movq	%r12, %rsi
	call	check_expr
.L352:
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L353
	movq	%r12, %rsi
	call	check_expr
.L353:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L354
	movl	40(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L354:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L355
	movl	56(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L355:
	movq	64(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L356
	movl	72(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L356:
	movl	104(%rbx), %eax
	testl	%eax, %eax
	jle	.L357
	xorl	%ebp, %ebp
.L358:
	movq	96(%rbx), %rax
	movq	%r12, %rdx
	movl	(%rax,%rbp,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	addq	$1, %rbp
	call	check_stmts
	cmpl	%ebp, 104(%rbx)
	jg	.L358
.L357:
	subq	$-128, %rbx
	cmpq	%r13, %rbx
	jne	.L359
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
.L381:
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
	je	.L385
.L392:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L385:
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	.L392
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movq	%rdi, %rsi
	movq	%rax, %rdi
	movl	%edx, 12(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L395
	xorl	%eax, %eax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L395:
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
.LC47:
	.string	"lyn_f_%s"
	.text
	.p2align 4
	.type	aot_sym.constprop.0, @function
aot_sym.constprop.0:
.LFB116:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rsi, %rcx
	movq	%rdi, %rbx
	leaq	.LC47(%rip), %rdx
	movl	$128, %esi
	xorl	%eax, %eax
	call	snprintf@PLT
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L396
	.p2align 4
	.p2align 3
.L399:
	movl	%eax, %edx
	andl	$-33, %edx
	subl	$65, %edx
	cmpb	$25, %dl
	jbe	.L398
	cmpb	$95, %al
	je	.L398
	subl	$48, %eax
	cmpb	$9, %al
	jbe	.L398
	movb	$95, (%rbx)
	.p2align 4
	.p2align 3
.L398:
	movzbl	1(%rbx), %eax
	addq	$1, %rbx
	testb	%al, %al
	jne	.L399
.L396:
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE116:
	.size	aot_sym.constprop.0, .-aot_sym.constprop.0
	.section	.rodata.str1.1
.LC48:
	.string	"setne"
.LC49:
	.string	"setl"
.LC50:
	.string	"setg"
.LC51:
	.string	"setle"
.LC52:
	.string	"setge"
.LC53:
	.string	"sete"
.LC54:
	.string	"unsupported expr"
.LC55:
	.string	"  movq $%lld, %%rax\n"
.LC56:
	.string	"too many strings"
.LC57:
	.string	"  leaq .LS%d(%%rip), %%rax\n"
.LC58:
	.string	"  movq -%d(%%rbp), %%rax\n"
.LC59:
	.string	"  pushq %%rax\n"
	.section	.rodata.str1.8
	.align 8
.LC60:
	.string	"  movq %%rax, %%rsi\n  popq %%rdi\n"
	.section	.rodata.str1.1
.LC61:
	.string	"  call lyn_kernel_i64_add\n"
.LC62:
	.string	"  call lyn_kernel_i64_sub\n"
.LC63:
	.string	"  call lyn_kernel_i64_mul\n"
	.section	.rodata.str1.8
	.align 8
.LC64:
	.string	"  movq %%rdi, %%rax\n  cqto\n  idivq %%rsi\n"
	.align 8
.LC65:
	.string	"  movq %%rax, %%rcx\n  popq %%rax\n  cmpq %%rcx, %%rax\n"
	.align 8
.LC66:
	.string	"  %s %%al\n  movzbq %%al, %%rax\n"
	.align 8
.LC67:
	.string	"  movq %%rax, %%rdi\n  call puts@PLT\n"
	.align 8
.LC68:
	.string	"  movq %%rax, %%rsi\n  leaq .Lfmt(%%rip), %%rdi\n  xorl %%eax, %%eax\n  call printf@PLT\n"
	.section	.rodata.str1.1
.LC69:
	.string	"arity mismatch"
.LC70:
	.string	"user fn >6 args"
.LC71:
	.string	"  popq %%%s\n"
.LC72:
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
	ja	.L412
	movl	(%rdi), %eax
	leaq	.L414(%rip), %rdx
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	%rdi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L414:
	.long	.L413-.L414
	.long	.L419-.L414
	.long	.L418-.L414
	.long	.L417-.L414
	.long	.L416-.L414
	.long	.L415-.L414
	.long	.L468-.L414
	.long	.L468-.L414
	.long	.L413-.L414
	.text
	.p2align 4,,10
	.p2align 3
.L413:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L477
	movq	8(%rdi), %rdx
	leaq	.LC55(%rip), %rsi
.L471:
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
.L468:
	.cfi_restore_state
	movq	152(%rsp), %rbp
	.cfi_restore 6
.L412:
	movq	%rbx, 144(%rsp)
	leaq	.LC54(%rip), %rdi
	movq	%rbp, 152(%rsp)
	movq	%r12, 160(%rsp)
	movq	%r15, 176(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 15, -16
.L420:
	movq	%r14, 168(%rsp)
	.cfi_offset 14, -24
	call	aot_e400
	.p2align 4,,10
	.p2align 3
.L415:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movq	48(%rdi), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC59(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	56(%rbp), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC65(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movzbl	64(%rbp), %eax
	cmpb	$62, %al
	je	.L452
	jg	.L436
	leaq	.LC48(%rip), %rdx
	cmpb	$33, %al
	je	.L435
	cmpb	$60, %al
	leaq	.LC53(%rip), %rdx
	leaq	.LC49(%rip), %rax
	cmove	%rax, %rdx
.L435:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L477
	leaq	.LC66(%rip), %rsi
	jmp	.L471
	.p2align 4,,10
	.p2align 3
.L419:
	movl	AOT_NS(%rip), %eax
	movq	%r14, 168(%rsp)
	leaq	AOT_STRS(%rip), %rbp
	movq	%r15, 176(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	16(%rdi), %r14
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L422
	movq	%rbx, 144(%rsp)
	leaq	AOT_STRS(%rip), %rbp
	.cfi_offset 3, -48
	xorl	%ebx, %ebx
	movq	%r12, 160(%rsp)
	.cfi_offset 12, -32
	movl	%eax, %r12d
	jmp	.L425
	.p2align 4,,10
	.p2align 3
.L423:
	addq	$1, %rbx
	cmpq	%rbx, %r12
	je	.L478
.L425:
	movq	0(%rbp,%rbx,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L423
	movl	%ebx, %r15d
	movq	160(%rsp), %r12
	.cfi_restore 12
	movq	144(%rsp), %rbx
	.cfi_restore 3
.L424:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L479
	movq	AF(%rip), %rdi
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movl	%r15d, %edx
	xorl	%eax, %eax
	movq	168(%rsp), %r14
	.cfi_restore 14
	movq	176(%rsp), %r15
	.cfi_restore 15
	leaq	.LC57(%rip), %rsi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L418:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	movq	16(%rdi), %rdi
	call	aot_loc
	movq	136(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L477
	movq	AF(%rip), %rdi
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	leal	8(,%rax,8), %edx
	xorl	%eax, %eax
	leaq	.LC58(%rip), %rsi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L417:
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
	jne	.L438
	cmpl	$1, 40(%rbp)
	je	.L480
.L438:
	movq	%rbx, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L481
	movq	24(%rbp), %rdi
	call	find_fn
	movq	%rax, %rcx
	movq	%rax, %r15
	movl	40(%rbp), %eax
	cmpl	32(%rcx), %eax
	jne	.L482
	cmpl	$6, %eax
	jg	.L446
	xorl	%r12d, %r12d
	testl	%eax, %eax
	jle	.L448
.L447:
	movq	32(%rbp), %rax
	movq	(%rax,%r12,8), %rdi
	addq	$1, %r12
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC59(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	40(%rbp), %ebx
	cmpl	%r12d, %ebx
	jg	.L447
	subl	$1, %ebx
	js	.L448
	movl	%ebx, %ebx
	leaq	reg.0(%rip), %rbp
	.p2align 4
	.p2align 3
.L449:
	movq	0(%rbp,%rbx,8), %rdx
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	subq	$1, %rbx
	leaq	.LC71(%rip), %rsi
	call	fprintf@PLT
	testl	%ebx, %ebx
	jns	.L449
.L448:
	movq	8(%r15), %rsi
	movq	%rsp, %rdi
	call	aot_sym.constprop.0
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	movq	%rsp, %rdx
	leaq	.LC72(%rip), %rsi
	call	fprintf@PLT
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L476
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
.L416:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	movq	48(%rdi), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC59(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	56(%rbp), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC60(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movzbl	64(%rbp), %eax
	movq	AF(%rip), %rcx
	cmpb	$43, %al
	je	.L483
	cmpb	$45, %al
	je	.L484
	cmpb	$42, %al
	je	.L485
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L477
	movq	152(%rsp), %rbp
	.cfi_restore 6
	leaq	.LC64(%rip), %rsi
	movq	%rcx, %rdi
	xorl	%eax, %eax
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L478:
	.cfi_def_cfa_offset 192
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$256, %r15d
	je	.L486
	movq	144(%rsp), %rbx
	.cfi_restore 3
	movq	160(%rsp), %r12
	.cfi_restore 12
.L422:
	movslq	%r15d, %rax
	movq	%r14, 0(%rbp,%rax,8)
	leal	1(%r15), %eax
	movl	%eax, AOT_NS(%rip)
	jmp	.L424
	.p2align 4,,10
	.p2align 3
.L436:
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC52(%rip), %rdx
	cmpb	$71, %al
	je	.L435
	cmpb	$76, %al
	leaq	.LC53(%rip), %rdx
	leaq	.LC51(%rip), %rax
	cmove	%rax, %rdx
	jmp	.L435
.L480:
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	.cfi_offset 15, -16
	movq	32(%rbp), %rax
	movq	(%rax), %rbx
	movq	%rbx, %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	cmpl	$1, (%rbx)
	je	.L439
	cmpl	$2, 4(%rbx)
	je	.L439
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L476
	leaq	.LC68(%rip), %rsi
.L472:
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
.L485:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	movl	$1, aot_use_kernels(%rip)
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L477
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$26, %edx
	movl	$1, %esi
	leaq	.LC63(%rip), %rdi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fwrite@PLT
	.p2align 4,,10
	.p2align 3
.L483:
	.cfi_restore_state
	movl	$1, aot_use_kernels(%rip)
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L477
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$26, %edx
	movl	$1, %esi
	leaq	.LC61(%rip), %rdi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fwrite@PLT
	.p2align 4,,10
	.p2align 3
.L452:
	.cfi_restore_state
	leaq	.LC50(%rip), %rdx
	jmp	.L435
	.p2align 4,,10
	.p2align 3
.L484:
	movl	$1, aot_use_kernels(%rip)
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L477
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movl	$26, %edx
	movl	$1, %esi
	leaq	.LC62(%rip), %rdi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fwrite@PLT
.L439:
	.cfi_def_cfa_offset 192
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 15, -16
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L476
	leaq	.LC67(%rip), %rsi
	jmp	.L472
.L477:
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
.L476:
	.cfi_restore 14
	movq	%r14, 168(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L446:
	.cfi_restore_state
	leaq	.LC70(%rip), %rdi
	movq	%r14, 168(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	aot_e400
.L482:
	.cfi_restore_state
	leaq	.LC69(%rip), %rdi
	movq	%r14, 168(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	aot_e400
.L481:
	.cfi_restore_state
	cmpl	$3, 0(%rbp)
	je	.L487
	movq	144(%rsp), %rbx
	.cfi_restore 3
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movq	160(%rsp), %r12
	.cfi_restore 12
	movq	176(%rsp), %r15
	.cfi_restore 15
	jmp	.L412
.L479:
	.cfi_offset 6, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	%rbx, 144(%rsp)
	movq	%r12, 160(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	call	__stack_chk_fail@PLT
.L486:
	leaq	.LC56(%rip), %rdi
	call	aot_e400
.L487:
	.cfi_restore 14
	movq	24(%rbp), %rdi
	jmp	.L420
	.cfi_endproc
.LFE100:
	.size	aot_expr, .-aot_expr
	.section	.rodata.str1.1
.LC73:
	.string	"  movq %%rax, -%d(%%rbp)\n"
.LC74:
	.string	"  leave\n  ret\n"
	.section	.rodata.str1.8
	.align 8
.LC75:
	.string	"  testq %%rax, %%rax\n  jz .L%d\n"
	.section	.rodata.str1.1
.LC76:
	.string	"  jmp .L%d\n.L%d:\n"
.LC77:
	.string	".L%d:\n"
.LC78:
	.string	"for/%% not in AOT yet"
.LC79:
	.string	"match/# not in AOT yet"
.LC80:
	.string	"unsupported stmt"
	.text
	.p2align 4
	.type	aot_stmts, @function
aot_stmts:
.LFB101:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L507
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
	leaq	.L492(%rip), %r12
	pushq	%rbp
	.cfi_def_cfa_offset 40
	.cfi_offset 6, -40
	leaq	(%rdi,%rsi), %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	movq	%rdi, %rbx
.L501:
	movl	(%rbx), %eax
	cmpl	$5, %eax
	ja	.L490
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L492:
	.long	.L496-.L492
	.long	.L495-.L492
	.long	.L495-.L492
	.long	.L494-.L492
	.long	.L493-.L492
	.long	.L491-.L492
	.text
	.p2align 4,,10
	.p2align 3
.L495:
	movq	16(%rbx), %rdi
	call	aot_expr
	movq	8(%rbx), %rdi
	call	aot_loc
	movq	AF(%rip), %rdi
	leaq	.LC73(%rip), %rsi
	leal	8(,%rax,8), %edx
	xorl	%eax, %eax
	call	fprintf@PLT
.L497:
	subq	$-128, %rbx
	cmpq	%rbp, %rbx
	jne	.L501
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
.L496:
	.cfi_restore_state
	movq	16(%rbx), %rdi
	call	aot_expr
	jmp	.L497
	.p2align 4,,10
	.p2align 3
.L491:
	movl	aot_lbl(%rip), %r13d
	movq	AF(%rip), %rdi
	leaq	.LC77(%rip), %rsi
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
	leaq	.LC75(%rip), %rsi
	call	fprintf@PLT
	movl	72(%rbx), %esi
	movq	64(%rbx), %rdi
	call	aot_stmts
	leal	1(%r13), %ecx
	movl	%r13d, %edx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC76(%rip), %rsi
	call	fprintf@PLT
	jmp	.L497
	.p2align 4,,10
	.p2align 3
.L493:
	movl	aot_lbl(%rip), %r13d
	movq	24(%rbx), %rdi
	leal	2(%r13), %eax
	leal	1(%r13), %r14d
	movl	%eax, aot_lbl(%rip)
	call	aot_expr
	movq	AF(%rip), %rdi
	movl	%r13d, %edx
	xorl	%eax, %eax
	leaq	.LC75(%rip), %rsi
	call	fprintf@PLT
	movl	40(%rbx), %esi
	movq	32(%rbx), %rdi
	call	aot_stmts
	movl	%r13d, %ecx
	movl	%r14d, %edx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC76(%rip), %rsi
	call	fprintf@PLT
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L498
	movl	56(%rbx), %esi
	call	aot_stmts
.L498:
	movq	AF(%rip), %rdi
	movl	%r14d, %edx
	leaq	.LC77(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L497
	.p2align 4,,10
	.p2align 3
.L494:
	movq	16(%rbx), %rdi
	call	aot_expr
	movl	$14, %edx
	movq	AF(%rip), %rcx
	movl	$1, %esi
	leaq	.LC74(%rip), %rdi
	call	fwrite@PLT
	jmp	.L497
.L490:
	cmpl	$7, %eax
	je	.L510
	cmpl	$6, %eax
	je	.L511
	leaq	.LC80(%rip), %rdi
	call	aot_e400
	.p2align 4,,10
	.p2align 3
.L511:
	leaq	.LC79(%rip), %rdi
	call	aot_e400
	.p2align 4,,10
	.p2align 3
.L507:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	ret
.L510:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 13, -24
	.cfi_offset 14, -16
	leaq	.LC78(%rip), %rdi
	call	aot_e400
	.cfi_endproc
.LFE101:
	.size	aot_stmts, .-aot_stmts
	.section	.rodata.str1.1
.LC81:
	.string	"  .globl main\nmain:\n"
.LC82:
	.string	"  .globl %s\n%s:\n"
	.section	.rodata.str1.8
	.align 8
.LC83:
	.string	"  pushq %%rbp\n  movq %%rsp, %%rbp\n  subq $512, %%rsp\n"
	.section	.rodata.str1.1
.LC84:
	.string	"  movq %%%s, -%d(%%rbp)\n"
.LC85:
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
	je	.L513
	movq	AF(%rip), %rcx
	movl	$20, %edx
	movl	$1, %esi
	leaq	.LC81(%rip), %rdi
	call	fwrite@PLT
.L514:
	movq	AF(%rip), %rdi
	leaq	.LC83(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	32(%rbp), %eax
	testl	%eax, %eax
	jle	.L515
	movq	%rbx, 152(%rsp)
	.cfi_offset 3, -40
	xorl	%ebx, %ebx
	movq	%r12, 168(%rsp)
	.cfi_offset 12, -24
	leaq	reg.1(%rip), %r12
.L516:
	movq	%rbx, %rax
	salq	$4, %rax
	addq	24(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_loc
	movq	(%r12,%rbx,8), %rdx
	movq	AF(%rip), %rdi
	leaq	.LC84(%rip), %rsi
	leal	8(,%rax,8), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	leal	1(%rbx), %eax
	cmpl	%eax, 32(%rbp)
	jle	.L524
	addq	$1, %rbx
	cmpq	$6, %rbx
	jne	.L516
.L524:
	movq	152(%rsp), %rbx
	.cfi_restore 3
	movq	168(%rsp), %r12
	.cfi_restore 12
.L515:
	movl	88(%rbp), %esi
	movq	80(%rbp), %rdi
	call	aot_stmts
	testl	%r13d, %r13d
	jne	.L525
.L517:
	movq	AF(%rip), %rcx
	movl	$14, %edx
	movl	$1, %esi
	leaq	.LC74(%rip), %rdi
	call	fwrite@PLT
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L526
	movq	160(%rsp), %rbp
	movq	176(%rsp), %r13
	addq	$184, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L513:
	.cfi_restore_state
	movq	8(%rdi), %rsi
	movq	%rsp, %rdi
	call	aot_sym.constprop.0
	movq	%rsp, %rcx
	movq	%rsp, %rdx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC82(%rip), %rsi
	call	fprintf@PLT
	jmp	.L514
	.p2align 4,,10
	.p2align 3
.L525:
	movq	AF(%rip), %rdi
	leaq	.LC85(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L517
.L526:
	movq	%rbx, 152(%rsp)
	movq	%r12, 168(%rsp)
	.cfi_offset 3, -40
	.cfi_offset 12, -24
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE102:
	.size	aot_emit_fn, .-aot_emit_fn
	.section	.rodata.str1.1
.LC86:
	.string	"main"
.LC87:
	.string	"no main"
.LC88:
	.string	"w"
.LC89:
	.string	"aot open"
.LC90:
	.string	"  .text\n"
	.section	.rodata.str1.8
	.align 8
.LC91:
	.string	"  .section .rodata\n.Lfmt:\n  .string \"%%lld\\n\"\n"
	.section	.rodata.str1.1
.LC92:
	.string	".LS%d:\n  .string \""
.LC93:
	.string	"\\n"
.LC94:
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
	jle	.L528
	movq	fns(%rip), %rbx
	leaq	(%rax,%rax,2), %rbp
	movq	%rdi, %r12
	xorl	%r13d, %r13d
	salq	$5, %rbp
	addq	%rbx, %rbp
	.p2align 4
	.p2align 3
.L530:
	movq	8(%rbx), %rdi
	leaq	.LC86(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbx, %r13
	addq	$96, %rbx
	cmpq	%rbx, %rbp
	jne	.L530
	testq	%r13, %r13
	je	.L528
	leaq	.LC88(%rip), %rsi
	movq	%r12, %rdi
	movl	$0, AOT_NS(%rip)
	movl	$1, aot_lbl(%rip)
	movl	$0, aot_use_kernels(%rip)
	call	fopen@PLT
	movq	%rax, AF(%rip)
	testq	%rax, %rax
	je	.L560
	movl	$8, %edx
	movq	%rax, %rcx
	movl	$1, %esi
	leaq	.LC90(%rip), %rdi
	call	fwrite@PLT
	movl	nfns(%rip), %edx
	testl	%edx, %edx
	jle	.L533
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L535:
	movq	fns(%rip), %r12
	leaq	.LC86(%rip), %rsi
	addq	%rbp, %r12
	movq	8(%r12), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L534
	xorl	%esi, %esi
	movq	%r12, %rdi
	call	aot_emit_fn
.L534:
	addl	$1, %ebx
	addq	$96, %rbp
	cmpl	%ebx, nfns(%rip)
	jg	.L535
.L533:
	movl	$1, %esi
	movq	%r13, %rdi
	call	aot_emit_fn
	movq	AF(%rip), %rdi
	leaq	.LC91(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	AOT_NS(%rip), %eax
	testl	%eax, %eax
	jle	.L536
	xorl	%ebp, %ebp
	leaq	AOT_STRS(%rip), %r12
	.p2align 4
	.p2align 3
.L543:
	movq	AF(%rip), %rdi
	movl	%ebp, %edx
	leaq	.LC92(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	(%r12,%rbp,8), %rbx
	movzbl	(%rbx), %eax
	testb	%al, %al
	jne	.L542
	jmp	.L537
	.p2align 4,,10
	.p2align 3
.L540:
	call	fputc@PLT
	movzbl	1(%rbx), %eax
	addq	$1, %rbx
	testb	%al, %al
	je	.L537
.L542:
	cmpb	$92, %al
	je	.L545
	cmpb	$34, %al
	je	.L545
.L538:
	movsbl	(%rbx), %edi
	movq	AF(%rip), %rsi
	cmpb	$10, %dil
	jne	.L540
	movq	%rsi, %rcx
	movl	$2, %edx
	movl	$1, %esi
	addq	$1, %rbx
	leaq	.LC93(%rip), %rdi
	call	fwrite@PLT
	movzbl	(%rbx), %eax
	testb	%al, %al
	jne	.L542
	.p2align 4
	.p2align 3
.L537:
	movq	AF(%rip), %rcx
	movl	$2, %edx
	movl	$1, %esi
	leaq	.LC94(%rip), %rdi
	addq	$1, %rbp
	call	fwrite@PLT
	cmpl	%ebp, AOT_NS(%rip)
	jg	.L543
.L536:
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
.L545:
	.cfi_restore_state
	movq	AF(%rip), %rsi
	movl	$92, %edi
	call	fputc@PLT
	jmp	.L538
.L528:
	leaq	.LC87(%rip), %rdi
	call	aot_e400
.L560:
	leaq	.LC89(%rip), %rdi
	call	die
	.cfi_endproc
.LFE105:
	.size	aot_emit_all, .-aot_emit_all
	.section	.rodata.str1.1
.LC95:
	.string	"S"
	.section	.rodata.str1.8
	.align 8
.LC96:
	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
	.text
	.p2align 4
	.type	mk_wire.constprop.0, @function
mk_wire.constprop.0:
.LFB117:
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
	leaq	.LC95(%rip), %r9
	leaq	.LC96(%rip), %rdx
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
.LFE117:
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
	jmp	.L566
	.p2align 4,,10
	.p2align 3
.L571:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L565:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L564:
	leal	1(%rdx), %eax
	addl	$8, %ebp
	movl	%eax, 8(%rbx)
	movb	%r12b, (%rdi,%rdx)
	cmpl	$64, %ebp
	je	.L570
.L566:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%r13, %r12
	movl	%ebp, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r12
	cmpl	%eax, %edx
	jl	.L564
	testl	%eax, %eax
	jne	.L571
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L565
	.p2align 4,,10
	.p2align 3
.L570:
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
.LC97:
	.string	"."
.LC98:
	.string	"LYN_ROOT"
.LC99:
	.string	"HOME"
	.text
	.p2align 4
	.type	lyn_root, @function
lyn_root:
.LFB57:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	leaq	.LC98(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L573
	cmpb	$0, (%rax)
	jne	.L572
.L573:
	leaq	.LC99(%rip), %rdi
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	call	getenv@PLT
	testq	%rax, %rax
	je	.L576
	leaq	.LC99(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	14(%rax), %rdi
.L575:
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
.L572:
	.cfi_def_cfa_offset 32
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L576:
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	movl	$15, %edi
	leaq	.LC97(%rip), %rbp
	jmp	.L575
	.cfi_endproc
.LFE57:
	.size	lyn_root, .-lyn_root
	.section	.rodata.str1.1
.LC100:
	.string	"line %d: unterminated string"
.LC101:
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
	jnb	.L682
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
	jmp	.L583
	.p2align 4,,10
	.p2align 3
.L741:
	movl	$8388627, %edx
	movsbl	%cl, %ebx
	btq	%rax, %rdx
	jnc	.L587
	movq	%r13, src_i(%rip)
	movq	%r13, %rbp
	cmpb	$10, %cl
	je	.L740
.L584:
	cmpq	%r14, %rbp
	jnb	.L731
.L583:
	leaq	(%r15,%rbp), %r12
	leaq	1(%rbp), %r13
	movzbl	(%r12), %ecx
	leal	-9(%rcx), %eax
	cmpb	$23, %al
	jbe	.L741
	movzbl	%cl, %ebx
	cmpb	$47, %cl
	jne	.L587
	cmpq	%r14, %r13
	jnb	.L587
	cmpb	$47, (%r15,%r13)
	je	.L742
.L587:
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
	jne	.L743
	testw	$2048, %di
	jne	.L744
	cmpl	$34, %ebx
	je	.L745
	cmpl	$58, %ebx
	je	.L746
	cmpl	$61, %ebx
	je	.L747
	cmpl	$33, %ebx
	je	.L748
	cmpl	$60, %ebx
	je	.L749
	cmpl	$62, %ebx
	je	.L750
	cmpl	$45, %ebx
	jne	.L652
	cmpq	%r14, %r13
	jnb	.L653
	cmpb	$62, (%r15,%r13)
	je	.L654
.L653:
	movl	$31, %eax
	jmp	.L643
	.p2align 4,,10
	.p2align 3
.L743:
	movl	12(%rsp), %r11d
	movq	%r13, %rax
	xorl	%ebx, %ebx
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L594:
	cmpq	%r14, %rax
	jnb	.L751
.L597:
	movzbl	(%r15,%rax), %edi
	movq	%rdi, %rcx
	testb	$8, (%r9,%rdi,2)
	jne	.L601
	cmpb	$95, %dil
	jne	.L737
	addq	$1, %rax
	movl	%edx, %r10d
	cmpq	%r14, %rax
	jb	.L597
.L751:
	testb	$8, -2(%r9)
	jne	.L594
.L737:
	testb	%bl, %bl
	je	.L603
	movl	%r11d, line_no(%rip)
.L603:
	testb	%r10b, %r10b
	je	.L600
	movq	%rax, src_i(%rip)
	movq	%rax, %r13
.L600:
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
	jb	.L583
.L731:
	movq	72(%rsp), %rbx
	.cfi_restore 3
	movq	88(%rsp), %r12
	.cfi_restore 12
	movq	96(%rsp), %r13
	.cfi_restore 13
	movq	112(%rsp), %r15
	.cfi_restore 15
.L582:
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
.L601:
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
	jmp	.L594
	.p2align 4,,10
	.p2align 3
.L746:
	cmpq	%r14, %r13
	jnb	.L639
	cmpb	$61, (%r15,%r13)
	je	.L752
.L639:
	movl	$11, %eax
.L643:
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
	jmp	.L584
	.p2align 4,,10
	.p2align 3
.L747:
	cmpq	%r14, %r13
	jnb	.L641
	cmpb	$61, (%r15,%r13)
	je	.L642
.L681:
	movl	$27, %eax
	jmp	.L643
	.p2align 4,,10
	.p2align 3
.L744:
	subl	$48, %ebx
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	movq	%r13, %rbp
	movslq	%ebx, %rbx
	jmp	.L607
	.p2align 4,,10
	.p2align 3
.L754:
	subl	$48, %ebx
	movl	$1, %edx
	movslq	%ebx, %rbx
.L609:
	addq	%rdi, %rbx
.L607:
	cmpq	%r14, %rbp
	jnb	.L753
	movzbl	(%r15,%rbp), %edi
	movq	%rdi, %rax
	testb	$8, 1(%r9,%rdi,2)
	je	.L739
	leaq	(%rbx,%rbx,4), %rdi
	addq	$1, %rbp
	movzbl	%al, %ebx
	addq	%rdi, %rdi
	cmpb	$10, %al
	jne	.L754
	addl	$1, %ecx
	movl	$1, %esi
	movl	$1, %edx
	movq	$-38, %rbx
	jmp	.L609
	.p2align 4,,10
	.p2align 3
.L739:
	testb	%sil, %sil
	je	.L612
	movl	%ecx, line_no(%rip)
.L612:
	testb	%dl, %dl
	je	.L755
	movq	%rbp, src_i(%rip)
.L614:
	movl	$2, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rbx, 48(%rsp)
.L732:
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
	jmp	.L584
	.p2align 4,,10
	.p2align 3
.L740:
	addl	$1, 12(%rsp)
	movl	12(%rsp), %eax
	movl	%eax, line_no(%rip)
	jmp	.L584
	.p2align 4,,10
	.p2align 3
.L745:
	cmpq	%r14, %r13
	jnb	.L621
	movl	12(%rsp), %esi
	movq	%r13, %rbx
	movl	$1, %edi
	jmp	.L620
	.p2align 4,,10
	.p2align 3
.L622:
	cmpb	$10, %al
	leal	1(%rsi), %ecx
	movq	%rbp, %rbx
	cmove	%ecx, %esi
	cmove	%edi, %edx
.L625:
	cmpq	%r14, %rbx
	jnb	.L756
.L620:
	leaq	(%r15,%rbx), %rcx
	leaq	1(%rbx), %rbp
	movzbl	(%rcx), %eax
	cmpb	$34, %al
	je	.L757
	cmpb	$92, %al
	jne	.L622
	cmpq	%r14, %rbp
	jnb	.L758
	addq	$2, %rbx
	cmpb	$10, (%r15,%rbp)
	jne	.L625
	addl	$1, %esi
	movl	$1, %edx
	cmpq	%r14, %rbx
	jb	.L620
.L756:
	testb	%dl, %dl
	je	.L631
	movl	%esi, line_no(%rip)
.L631:
	movq	%rbx, src_i(%rip)
.L621:
	movl	12(%rsp), %esi
	leaq	.LC100(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L757:
	testb	%dl, %dl
	je	.L628
	movl	%esi, line_no(%rip)
.L628:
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
	je	.L759
.L630:
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	aalloc
	movq	%rax, %r9
	movzbl	0(%r13), %eax
	testb	%al, %al
	je	.L690
	movl	$1, %edx
	xorl	%edi, %edi
	movl	$9, %r11d
	jmp	.L637
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L633:
	movb	%al, -1(%r9,%rdx)
	movzbl	(%rsi), %eax
	movq	%rcx, %rdi
	testb	%al, %al
	je	.L760
.L693:
	addq	$1, %rdx
.L637:
	leaq	1(%rdi), %rcx
	leaq	0(%r13,%rcx), %rsi
	cmpb	$92, %al
	jne	.L633
	movzbl	(%rsi), %r10d
	testb	%r10b, %r10b
	je	.L633
	movl	$10, %eax
	cmpb	$110, %r10b
	je	.L636
	cmpb	$116, %r10b
	movl	%r10d, %eax
	cmove	%r11d, %eax
.L636:
	addq	$2, %rdi
	movb	%al, -1(%r9,%rdx)
	leaq	0(%r13,%rdi), %rsi
	movzbl	(%rsi), %eax
	testb	%al, %al
	jne	.L693
	.p2align 4
	.p2align 3
.L760:
	addq	%r9, %rdx
.L632:
	movb	$0, (%rdx)
	movl	$3, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L732
.L641:
	subl	$33, %ecx
	cmpb	$93, %cl
	ja	.L656
	leaq	.L658(%rip), %rsi
	movzbl	%cl, %ecx
	movslq	(%rsi,%rcx,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L658:
	.long	.L645-.L658
	.long	.L656-.L658
	.long	.L679-.L658
	.long	.L656-.L658
	.long	.L678-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L677-.L658
	.long	.L676-.L658
	.long	.L675-.L658
	.long	.L674-.L658
	.long	.L673-.L658
	.long	.L653-.L658
	.long	.L671-.L658
	.long	.L670-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L639-.L658
	.long	.L668-.L658
	.long	.L647-.L658
	.long	.L681-.L658
	.long	.L650-.L658
	.long	.L664-.L658
	.long	.L663-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L662-.L658
	.long	.L656-.L658
	.long	.L661-.L658
	.long	.L660-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L656-.L658
	.long	.L694-.L658
	.long	.L656-.L658
	.long	.L659-.L658
	.long	.L657-.L658
	.text
	.p2align 4,,10
	.p2align 3
.L748:
	cmpq	%r14, %r13
	jnb	.L641
	cmpb	$61, (%r15,%r13)
	je	.L761
.L645:
	movl	$34, %eax
	jmp	.L643
	.p2align 4,,10
	.p2align 3
.L749:
	cmpq	%r14, %r13
	jnb	.L647
	cmpb	$61, (%r15,%r13)
	je	.L648
.L647:
	movl	$21, %eax
	jmp	.L643
.L750:
	cmpq	%r14, %r13
	jnb	.L650
	cmpb	$61, (%r15,%r13)
	je	.L651
.L650:
	movl	$20, %eax
	jmp	.L643
.L673:
	movl	$10, %eax
	jmp	.L643
.L670:
	movl	$33, %eax
	jmp	.L643
.L671:
	movl	$13, %eax
	jmp	.L643
.L674:
	movl	$30, %eax
	jmp	.L643
.L675:
	movl	$32, %eax
	jmp	.L643
.L678:
	movl	$18, %eax
	jmp	.L643
.L679:
	movl	$15, %eax
	jmp	.L643
.L668:
	movl	$12, %eax
	jmp	.L643
.L664:
	movl	$16, %eax
	jmp	.L643
.L657:
	movl	$19, %eax
	jmp	.L643
.L659:
	movl	$7, %eax
	jmp	.L643
.L660:
	movl	$17, %eax
	jmp	.L643
.L661:
	movl	$9, %eax
	jmp	.L643
.L662:
	movl	$8, %eax
	jmp	.L643
.L663:
	movl	$14, %eax
	jmp	.L643
.L761:
	addq	$2, %rbp
	movl	$24, 32(%rsp)
	movq	%rbp, src_i(%rip)
	.p2align 4
	.p2align 3
.L733:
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
	jmp	.L584
.L648:
	addq	$2, %rbp
	movl	$25, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L733
.L651:
	addq	$2, %rbp
	movl	$26, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L733
.L755:
	movq	%r13, %rbp
	jmp	.L614
.L654:
	addq	$2, %rbp
	movl	$29, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L733
.L652:
	cmpl	$38, %ebx
	jne	.L655
	cmpq	%r14, %r13
	jnb	.L656
	cmpb	$38, (%r15,%r13)
	je	.L762
.L656:
	movl	12(%rsp), %esi
	movl	%ebx, %edx
	leaq	.LC101(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L655:
	cmpl	$124, %ebx
	jne	.L641
	cmpq	%r14, %r13
	jnb	.L656
	cmpb	$124, (%r15,%r13)
	jne	.L656
	addq	$2, %rbp
	movl	$36, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L733
.L742:
	movq	src_i(%rip), %rcx
	cmpq	%r14, %rcx
	jnb	.L731
	movq	%rcx, %rax
	xorl	%edx, %edx
	jmp	.L590
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L592:
	addq	$1, %rax
	movl	$1, %edx
	cmpq	%rax, %r14
	je	.L763
	movq	%rax, %rbp
.L590:
	cmpb	$10, (%r15,%rax)
	jne	.L592
	testb	%dl, %dl
	je	.L695
	movq	%rbp, src_i(%rip)
	jmp	.L584
.L759:
	addl	$1, line_no(%rip)
	jmp	.L630
.L753:
	testb	$8, -1(%r9)
	je	.L739
	leaq	(%rbx,%rbx,4), %rdi
	movq	$-49, %rbx
	addq	%rdi, %rdi
	jmp	.L609
.L752:
	addq	$2, %rbp
	movl	$28, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L733
.L642:
	addq	$2, %rbp
	movl	$23, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L733
.L762:
	addq	$2, %rbp
	movl	$35, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L733
.L695:
	movq	%rcx, %rbp
	jmp	.L584
.L690:
	movq	%r9, %rdx
	jmp	.L632
.L763:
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
	jmp	.L582
.L677:
	.cfi_restore_state
	movl	$4, %eax
	jmp	.L643
.L694:
	movl	$6, %eax
	jmp	.L643
.L758:
	testb	%dl, %dl
	je	.L624
	movl	%esi, line_no(%rip)
.L624:
	movq	%rbp, src_i(%rip)
	jmp	.L621
.L676:
	movl	$5, %eax
	jmp	.L643
.L682:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movl	$1, 12(%rsp)
	jmp	.L582
	.cfi_endproc
.LFE33:
	.size	lex_all, .-lex_all
	.section	.rodata.str1.1
.LC102:
	.string	"compile cmp"
	.section	.rodata.str1.8
	.align 8
.LC103:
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
	ja	.L847
	movl	(%rsi), %eax
	leaq	.L767(%rip), %rdx
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L767:
	.long	.L766-.L767
	.long	.L772-.L767
	.long	.L771-.L767
	.long	.L770-.L767
	.long	.L769-.L767
	.long	.L768-.L767
	.long	.L847-.L767
	.long	.L847-.L767
	.long	.L766-.L767
	.text
	.p2align 4,,10
	.p2align 3
.L766:
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	(%rdi), %rdi
	cmpl	%eax, %edx
	jl	.L786
	testl	%eax, %eax
	je	.L828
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
.L847:
	.cfi_restore_state
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
.L765:
	leaq	.LC103(%rip), %rdi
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
.L772:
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
	jl	.L778
	testl	%eax, %eax
	jne	.L853
	movl	$256, %esi
	movl	$256, %eax
.L779:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L778:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$2, (%rdi,%rdx)
	movl	24(%rbx), %eax
	movq	16(%rbp), %r14
	movq	16(%rbx), %r12
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L780
	movq	%r13, 32(%rsp)
	xorl	%ebp, %ebp
	.cfi_offset 13, -32
	movl	%eax, %r13d
	jmp	.L783
	.p2align 4,,10
	.p2align 3
.L781:
	addq	$1, %rbp
	cmpq	%rbp, %r13
	je	.L854
.L783:
	movq	(%r12,%rbp,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L781
	movq	32(%rsp), %r13
	.cfi_restore 13
	movslq	%ebp, %rsi
.L782:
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
.L771:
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
	jle	.L855
	movq	16(%rsi), %r14
	movl	%eax, %r12d
	xorl	%ebp, %ebp
	jmp	.L790
	.p2align 4,,10
	.p2align 3
.L788:
	addq	$1, %rbp
	cmpq	%rbp, %r12
	je	.L856
.L790:
	movq	0(%r13,%rbp,8), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L788
	movslq	%ebp, %rbp
.L789:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L794
	testl	%eax, %eax
	jne	.L857
	movl	$256, %esi
	movl	$256, %eax
.L795:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L794:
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
.L769:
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
	ja	.L796
	movzbl	%al, %eax
	leaq	CSWTCH.368(%rip), %rdx
	movzbl	(%rdx,%rax), %ebp
.L796:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L797
	testl	%eax, %eax
	jne	.L858
	movl	$256, %esi
	movl	$256, %eax
.L798:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L797:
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
.L768:
	.cfi_restore_state
	movq	48(%rsi), %rsi
	call	compile_expr
	movq	56(%rbp), %rsi
	movq	%rbx, %rdi
	call	compile_expr
	movzbl	64(%rbp), %eax
	subl	$33, %eax
	cmpb	$43, %al
	ja	.L800
	leaq	.L802(%rip), %rdx
	movzbl	%al, %eax
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L802:
	.long	.L807-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L806-.L802
	.long	.L805-.L802
	.long	.L804-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L803-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L800-.L802
	.long	.L801-.L802
	.text
	.p2align 4,,10
	.p2align 3
.L770:
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
	movq	24(%rsi), %r12
	leaq	.LC17(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L820
	cmpl	$1, 40(%rbp)
	je	.L859
.L820:
	leaq	.LC27(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L765
	cmpl	$2, 40(%rbp)
	jne	.L765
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
	jl	.L823
	testl	%eax, %eax
	je	.L839
	addl	%eax, %eax
	movslq	%eax, %rsi
.L824:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L823:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$8, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
.L764:
	movq	8(%rsp), %rbx
	.cfi_restore 3
	movq	16(%rsp), %rbp
	.cfi_restore 6
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L854:
	.cfi_def_cfa_offset 64
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	32(%rsp), %r13
	.cfi_restore 13
.L780:
	movl	28(%rbx), %eax
	cmpl	%eax, %r15d
	jl	.L784
	testl	%eax, %eax
	je	.L827
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$3, %rsi
.L785:
	movl	%eax, 28(%rbx)
	movq	%r12, %rdi
	call	realloc@PLT
	movl	24(%rbx), %r15d
	movq	%rax, 16(%rbx)
	movq	%rax, %r12
.L784:
	movslq	%r15d, %rsi
	leal	1(%r15), %eax
	movq	%r14, (%r12,%rsi,8)
	movl	%eax, 24(%rbx)
	jmp	.L782
	.p2align 4,,10
	.p2align 3
.L828:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L787
	.p2align 4,,10
	.p2align 3
.L839:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L824
	.p2align 4,,10
	.p2align 3
.L856:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$63, %r15d
	jg	.L860
.L792:
	movslq	%r15d, %rbp
	leal	1(%r15), %r12d
	movq	%r14, 0(%r13,%rbp,8)
	movl	%r12d, 40(%rbx)
	jmp	.L789
.L800:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC102(%rip), %rdi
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
.L853:
	.cfi_restore 13
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L779
	.p2align 4,,10
	.p2align 3
.L858:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L798
	.p2align 4,,10
	.p2align 3
.L857:
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L795
	.p2align 4,,10
	.p2align 3
.L859:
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
	jl	.L821
	testl	%eax, %eax
	je	.L838
	addl	%eax, %eax
	movslq	%eax, %rsi
.L822:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L821:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$7, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
	jmp	.L764
.L801:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L816
	testl	%eax, %eax
	je	.L836
	addl	%eax, %eax
	movslq	%eax, %rsi
.L817:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L816:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$15, (%rdi,%rdx)
	jmp	.L764
.L807:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L810
	testl	%eax, %eax
	je	.L833
	addl	%eax, %eax
	movslq	%eax, %rsi
.L811:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L810:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$12, (%rdi,%rdx)
	jmp	.L764
.L803:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L818
	testl	%eax, %eax
	je	.L837
	addl	%eax, %eax
	movslq	%eax, %rsi
.L819:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L818:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$16, (%rdi,%rdx)
	jmp	.L764
.L804:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L814
	testl	%eax, %eax
	je	.L835
	addl	%eax, %eax
	movslq	%eax, %rsi
.L815:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L814:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$14, (%rdi,%rdx)
	jmp	.L764
.L805:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L808
	testl	%eax, %eax
	je	.L832
	addl	%eax, %eax
	movslq	%eax, %rsi
.L809:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L808:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$11, (%rdi,%rdx)
	jmp	.L764
.L806:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L812
	testl	%eax, %eax
	je	.L834
	addl	%eax, %eax
	movslq	%eax, %rsi
.L813:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L812:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$13, (%rdi,%rdx)
	jmp	.L764
	.p2align 4,,10
	.p2align 3
.L827:
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	$256, %esi
	movl	$32, %eax
	jmp	.L785
.L855:
	.cfi_offset 13, -32
	testq	%r13, %r13
	jne	.L848
	movl	$8, %esi
	movl	$64, %edi
	call	calloc@PLT
	movq	%rax, 32(%rbx)
	movq	%rax, %r13
.L848:
	movq	16(%rbp), %r14
	jmp	.L792
.L833:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L811
.L837:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L819
.L835:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L815
.L832:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L809
.L834:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L813
.L836:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L817
.L838:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L822
.L860:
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
.LC104:
	.string	"locals"
	.section	.rodata.str1.8
	.align 8
.LC105:
	.string	"compile: stmt kind %d use eval"
	.text
	.p2align 4
	.type	compile_stmts, @function
compile_stmts:
.LFB84:
	.cfi_startproc
	testl	%edx, %edx
	jle	.L945
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movl	%edx, %edx
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	salq	$7, %rdx
	leaq	.L865(%rip), %r14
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
.L916:
	movl	0(%rbp), %esi
	cmpl	$5, %esi
	ja	.L863
	movslq	(%r14,%rsi,4), %rax
	addq	%r14, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L865:
	.long	.L867-.L865
	.long	.L868-.L865
	.long	.L868-.L865
	.long	.L867-.L865
	.long	.L866-.L865
	.long	.L864-.L865
	.text
	.p2align 4,,10
	.p2align 3
.L868:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movq	8(%rbp), %rax
	movq	32(%r13), %r15
	movq	%rax, 8(%rsp)
	movl	40(%r13), %eax
	movl	%eax, 28(%rsp)
	testl	%eax, %eax
	jle	.L869
	movl	%eax, %ebx
	xorl	%r12d, %r12d
	jmp	.L872
	.p2align 4,,10
	.p2align 3
.L870:
	addq	$1, %r12
	cmpq	%r12, %rbx
	je	.L949
.L872:
	movq	(%r15,%r12,8), %rdi
	movq	8(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L870
	movslq	%r12d, %rbx
.L871:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L877
	testl	%eax, %eax
	je	.L917
	addl	%eax, %eax
	movslq	%eax, %rsi
.L878:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L877:
	leal	1(%rdx), %eax
	xorl	%r12d, %r12d
	movl	%eax, 8(%r13)
	movb	$18, (%rdi,%rdx)
	jmp	.L881
	.p2align 4,,10
	.p2align 3
.L950:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L880:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L879:
	leal	1(%rdx), %eax
	addl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	%r15b, (%rdi,%rdx)
	cmpl	$64, %r12d
	je	.L882
.L881:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	%rbx, %r15
	movl	%r12d, %ecx
	movq	0(%r13), %rdi
	sarq	%cl, %r15
	cmpl	%eax, %edx
	jl	.L879
	testl	%eax, %eax
	jne	.L950
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L880
	.p2align 4,,10
	.p2align 3
.L867:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movl	0(%rbp), %edx
	testl	%edx, %edx
	jne	.L882
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	jne	.L951
.L883:
	movq	24(%rax), %rdi
	leaq	.LC17(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L952
	.p2align 4
	.p2align 3
.L882:
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L916
.L959:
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
.L864:
	.cfi_restore_state
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	movslq	8(%r13), %r15
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L902
	testl	%eax, %eax
	je	.L925
	addl	%eax, %eax
	movslq	%eax, %rsi
.L903:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L902:
	leal	1(%rdx), %eax
	movl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L907
	.p2align 4,,10
	.p2align 3
.L953:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L905:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L904:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %r12d
	je	.L906
	movslq	8(%r13), %rdx
.L907:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L904
	testl	%eax, %eax
	jne	.L953
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L905
	.p2align 4,,10
	.p2align 3
.L866:
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L888
	testl	%eax, %eax
	je	.L921
	addl	%eax, %eax
	movslq	%eax, %rsi
.L889:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L888:
	leal	1(%rdx), %eax
	movl	$8, %ebx
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movslq	%r12d, %rdx
	jmp	.L893
	.p2align 4,,10
	.p2align 3
.L954:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L891:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L890:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %ebx
	je	.L892
	movslq	8(%r13), %rdx
.L893:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L890
	testl	%eax, %eax
	jne	.L954
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L891
	.p2align 4,,10
	.p2align 3
.L949:
	cmpl	$63, 28(%rsp)
	jg	.L955
.L874:
	movslq	28(%rsp), %rbx
	movq	8(%rsp), %rcx
	movq	%rcx, (%r15,%rbx,8)
	leal	1(%rbx), %r15d
	movl	%r15d, 40(%r13)
	jmp	.L871
	.p2align 4,,10
	.p2align 3
.L892:
	movl	40(%rbp), %edx
	movq	32(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L956
.L894:
	leal	1(%rdx), %eax
	movl	$8, %r15d
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L898
	.p2align 4,,10
	.p2align 3
.L958:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L897:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L896:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	movslq	8(%r13), %rdx
	subl	$1, %r15d
	je	.L957
.L898:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L896
	testl	%eax, %eax
	jne	.L958
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L897
	.p2align 4,,10
	.p2align 3
.L956:
	testl	%eax, %eax
	je	.L923
	addl	%eax, %eax
	movslq	%eax, %rsi
.L895:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L894
	.p2align 4,,10
	.p2align 3
.L957:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L899:
	movq	0(%r13), %rax
	movq	%rdx, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L899
	movq	48(%rbp), %rsi
	testq	%rsi, %rsi
	je	.L900
	movl	56(%rbp), %edx
	movq	%r13, %rdi
	call	compile_stmts
.L900:
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L901:
	movl	%r15d, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdx
	addl	$8, %r15d
	sarq	%cl, %rdx
	movb	%dl, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %r15d
	jne	.L901
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L916
	jmp	.L959
	.p2align 4,,10
	.p2align 3
.L906:
	movl	72(%rbp), %edx
	movq	64(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L960
.L908:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movl	$8, %edx
	movslq	%r12d, %rax
	jmp	.L913
	.p2align 4,,10
	.p2align 3
.L961:
	addl	%ecx, %ecx
	movslq	%ecx, %rsi
.L911:
	movl	%ecx, 12(%r13)
	movl	%edx, 8(%rsp)
	call	realloc@PLT
	movl	8(%rsp), %edx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	movslq	8(%r13), %rax
.L910:
	leal	1(%rax), %ecx
	movl	%ecx, 8(%r13)
	movb	$0, (%rdi,%rax)
	subl	$1, %edx
	je	.L912
	movslq	8(%r13), %rax
.L913:
	movl	12(%r13), %ecx
	movq	0(%r13), %rdi
	cmpl	%eax, %ecx
	jg	.L910
	testl	%ecx, %ecx
	jne	.L961
	movl	$256, %esi
	movl	$256, %ecx
	jmp	.L911
	.p2align 4,,10
	.p2align 3
.L960:
	testl	%eax, %eax
	je	.L927
	addl	%eax, %eax
	movslq	%eax, %rsi
.L909:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L908
	.p2align 4,,10
	.p2align 3
.L912:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L914:
	movq	0(%r13), %rax
	movq	%r15, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L914
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L915:
	movl	%edx, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdi
	addl	$8, %edx
	sarq	%cl, %rdi
	movb	%dil, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %edx
	jne	.L915
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L916
	jmp	.L959
	.p2align 4,,10
	.p2align 3
.L927:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L909
	.p2align 4,,10
	.p2align 3
.L923:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L895
	.p2align 4,,10
	.p2align 3
.L925:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L903
	.p2align 4,,10
	.p2align 3
.L917:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L878
	.p2align 4,,10
	.p2align 3
.L921:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L889
	.p2align 4,,10
	.p2align 3
.L951:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L884
	testl	%eax, %eax
	jne	.L962
	movl	$256, %esi
	movl	$256, %eax
.L885:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L884:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	movl	0(%rbp), %eax
	testl	%eax, %eax
	jne	.L882
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	je	.L883
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L916
	jmp	.L959
.L952:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L886
	testl	%eax, %eax
	jne	.L963
	movl	$256, %esi
	movl	$256, %eax
.L887:
	movl	%eax, 12(%r13)
	call	realloc@PLT
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L886:
	leal	1(%rdx), %eax
	subq	$-128, %rbp
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	cmpq	16(%rsp), %rbp
	jne	.L916
	jmp	.L959
.L962:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L885
.L945:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	ret
.L869:
	.cfi_def_cfa_offset 96
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	testq	%r15, %r15
	jne	.L874
	movl	$8, %esi
	movl	$64, %edi
	call	calloc@PLT
	movq	%rax, 32(%r13)
	movq	%rax, %r15
	jmp	.L874
.L963:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L887
.L863:
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L955:
	leaq	.LC104(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE84:
	.size	compile_stmts, .-compile_stmts
	.section	.rodata.str1.1
.LC106:
	.string	"line %d: ident"
.LC107:
	.string	"Unit"
.LC108:
	.string	"Int"
.LC109:
	.string	"Str"
.LC110:
	.string	"Bool"
.LC111:
	.string	"Float"
.LC112:
	.string	"List"
.LC113:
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
	jne	.L1007
	movq	8(%rax), %rbx
	leal	1(%r13), %eax
	movl	%eax, tp(%rip)
	movzbl	(%rbx), %r15d
	cmpl	$85, %r15d
	jne	.L967
	cmpb	$0, 1(%rbx)
	jne	.L967
.L969:
	xorl	%r12d, %r12d
.L964:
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
.L967:
	.cfi_restore_state
	leaq	.LC107(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L969
	cmpl	$73, %r15d
	jne	.L971
	cmpb	$0, 1(%rbx)
	je	.L964
.L971:
	leaq	.LC108(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L964
	cmpl	$83, %r15d
	jne	.L974
	cmpb	$0, 1(%rbx)
	je	.L975
.L974:
	leaq	.LC109(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L975
	cmpl	$66, %r15d
	jne	.L977
	cmpb	$0, 1(%rbx)
	je	.L978
.L977:
	leaq	.LC110(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L978
	cmpl	$70, %r15d
	jne	.L980
	cmpb	$0, 1(%rbx)
	jne	.L980
.L981:
	movl	$4, %r12d
	jmp	.L964
	.p2align 4,,10
	.p2align 3
.L980:
	leaq	.LC111(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L981
	cmpl	$76, %r15d
	jne	.L987
	cmpb	$0, 1(%rbx)
	je	.L983
.L987:
	leaq	.LC112(%rip), %rsi
	movq	%rbx, %rdi
	movl	$6, %r12d
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L964
.L983:
	cmpl	$8, 32(%r14,%rbp)
	je	.L1008
.L984:
	movl	$5, %r12d
	jmp	.L964
	.p2align 4,,10
	.p2align 3
.L975:
	movl	$2, %r12d
	jmp	.L964
	.p2align 4,,10
	.p2align 3
.L978:
	movl	$3, %r12d
	jmp	.L964
.L1008:
	addl	$2, %r13d
	movl	%r13d, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %r14
	movl	(%r14), %ecx
	cmpl	$9, %ecx
	jne	.L1009
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L984
.L1007:
	movl	24(%rax), %esi
	leaq	.LC106(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1009:
	movl	24(%r14), %esi
	movl	$9, %edx
	leaq	.LC113(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE45:
	.size	parse_ty, .-parse_ty
	.section	.rodata.str1.1
.LC116:
	.string	"true"
.LC118:
	.string	"false"
.LC120:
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
	je	.L1011
	cmpl	$3, %ecx
	je	.L1045
	leaq	.LC116(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1046
	leaq	.LC118(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1047
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	leaq	0(%rbp,%rdx), %rsi
	movl	(%rsi), %eax
	cmpl	$8, %eax
	je	.L1048
	cmpl	$1, %eax
	je	.L1049
	cmpl	$4, %eax
	je	.L1050
	movl	24(%rsi), %esi
	leaq	.LC120(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L1046:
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
.L1010:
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
.L1011:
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
	jmp	.L1010
	.p2align 4,,10
	.p2align 3
.L1045:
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
	jmp	.L1010
	.p2align 4,,10
	.p2align 3
.L1047:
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
	jmp	.L1010
	.p2align 4,,10
	.p2align 3
.L1048:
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
	je	.L1051
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	movl	$32, %esi
	.cfi_offset 14, -24
	movl	$4, %r14d
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	xorl	%r15d, %r15d
.L1018:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L1024:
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
	je	.L1052
	cmpl	$9, %edx
	jne	.L1053
	leal	1(%r15), %edx
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	%rdx, %rbp
	salq	$3, %rdx
.L1019:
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
	jmp	.L1010
	.p2align 4,,10
	.p2align 3
.L1049:
	movl	32(%rbp,%rdx), %eax
	leal	1(%rcx), %ebx
	movq	8(%rsi), %r12
	movl	%ebx, tp(%rip)
	cmpl	$13, %eax
	je	.L1054
.L1026:
	cmpl	$4, %eax
	je	.L1055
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
	jmp	.L1010
	.p2align 4,,10
	.p2align 3
.L1050:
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
	jne	.L1056
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L1010
	.p2align 4,,10
	.p2align 3
.L1051:
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L1019
	.p2align 4,,10
	.p2align 3
.L1054:
	movq	%r14, 40(%rsp)
	leaq	64(%rbp,%rdx), %r8
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1028:
	cmpl	$1, (%r8)
	jne	.L1057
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
	je	.L1028
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L1026
	.p2align 4,,10
	.p2align 3
.L1055:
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
	je	.L1058
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	.cfi_offset 14, -24
	xorl	%r14d, %r14d
	movl	$32, %esi
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	movl	$4, %r15d
.L1030:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L1034:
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
	je	.L1059
	cmpl	$5, %ecx
	jne	.L1060
	leal	1(%r14), %ebp
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %rcx
	salq	$3, %rbp
.L1031:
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
	jmp	.L1010
	.p2align 4,,10
	.p2align 3
.L1052:
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	1(%r15), %rax
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	movq	%rax, %r15
	cmpl	%eax, %r14d
	jg	.L1024
	leal	(%r14,%r14), %esi
	movl	%esi, %r14d
	salq	$3, %rsi
	jmp	.L1018
	.p2align 4,,10
	.p2align 3
.L1059:
	leaq	1(%r14), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, %r14
	cmpl	%eax, %r15d
	jg	.L1034
	leal	(%r15,%r15), %esi
	movl	%esi, %r15d
	salq	$3, %rsi
	jmp	.L1030
.L1058:
	.cfi_restore 14
	.cfi_restore 15
	xorl	%ebp, %ebp
	xorl	%ecx, %ecx
	xorl	%r12d, %r12d
	jmp	.L1031
.L1056:
	movl	24(%rbp), %esi
	movl	$5, %edx
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	leaq	.LC113(%rip), %rdi
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1057:
	movl	24(%r8), %esi
	leal	1(%rbx), %edx
	leaq	.LC106(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, tp(%rip)
	call	die
.L1053:
	movl	24(%rax), %esi
	movl	%edx, %ecx
	leaq	.LC113(%rip), %rdi
	xorl	%eax, %eax
	movl	$9, %edx
	call	die
.L1060:
	movl	24(%rax), %eax
	movl	$5, %edx
	leaq	.LC113(%rip), %rdi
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
	jmp	.L1062
	.p2align 4,,10
	.p2align 3
.L1068:
	cmpl	$33, %edx
	jne	.L1067
	movl	$47, %r13d
.L1063:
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
.L1062:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$32, %edx
	jne	.L1068
	movl	$42, %r13d
	jmp	.L1063
	.p2align 4,,10
	.p2align 3
.L1067:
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
	jmp	.L1070
	.p2align 4,,10
	.p2align 3
.L1076:
	cmpl	$31, %edx
	jne	.L1075
	movl	$45, %r13d
.L1071:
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
.L1070:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$30, %edx
	jne	.L1076
	movl	$43, %r13d
	jmp	.L1071
	.p2align 4,,10
	.p2align 3
.L1075:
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
	je	.L1080
	cmpl	$24, %eax
	je	.L1081
	cmpl	$21, %eax
	je	.L1082
	cmpl	$20, %eax
	je	.L1083
	cmpl	$25, %eax
	je	.L1084
	movq	%rbp, %rbx
	movl	$71, %r12d
	cmpl	$26, %eax
	je	.L1078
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
.L1080:
	.cfi_restore_state
	movl	$61, %r12d
.L1078:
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
.L1082:
	.cfi_restore_state
	movl	$60, %r12d
	jmp	.L1078
	.p2align 4,,10
	.p2align 3
.L1081:
	movl	$33, %r12d
	jmp	.L1078
	.p2align 4,,10
	.p2align 3
.L1083:
	movl	$62, %r12d
	jmp	.L1078
	.p2align 4,,10
	.p2align 3
.L1084:
	movl	$76, %r12d
	jmp	.L1078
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
	je	.L1088
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1088:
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
	je	.L1088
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
	je	.L1094
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1094:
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
	je	.L1094
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE52:
	.size	parse_or, .-parse_or
	.section	.rodata.str1.1
.LC122:
	.string	"return"
.LC123:
	.string	"while"
.LC124:
	.string	"if"
.LC125:
	.string	"else"
.LC126:
	.string	"match"
.LC127:
	.string	"line %d: match pat"
.LC128:
	.string	"=>"
.LC129:
	.string	"line %d: match arm >"
.LC130:
	.string	"for"
.LC131:
	.string	"in"
.LC132:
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
	leaq	.LC122(%rip), %rdi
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
	jne	.L1100
	movslq	tp(%rip), %rdx
	movq	%rbp, 384(%rsp)
	.cfi_offset 6, -48
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$17, %edx
	je	.L1101
	cmpl	$14, %edx
	je	.L1176
	leaq	.LC123(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1105
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$16, 0(%rbp,%rdx)
	je	.L1177
	leaq	.LC124(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1112
	movslq	%eax, %rdx
	movq	%r12, 392(%rsp)
	salq	$5, %rdx
	cmpl	$15, 0(%rbp,%rdx)
	.cfi_offset 12, -40
	je	.L1178
	leaq	.LC126(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1123
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1122:
	call	parse_or
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$6, %ecx
	jne	.L1179
	leaq	32(%rbp,%rax), %rsi
	addl	$1, %edx
	xorl	%r12d, %r12d
	movl	(%rsi), %eax
	movl	%edx, tp(%rip)
	cmpl	$7, %eax
	je	.L1180
	movl	$0, 48(%rsp)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
.L1125:
	testl	%eax, %eax
	je	.L1181
	cmpl	$2, %eax
	je	.L1182
	cmpl	$1, %eax
	jne	.L1129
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
	jne	.L1175
	movq	8(%rsi), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, 16(%rcx)
.L1128:
	movslq	%edx, %rax
	salq	$5, %rax
	movl	0(%rbp,%rax), %eax
	cmpl	$20, %eax
	je	.L1171
	cmpl	$29, %eax
	je	.L1171
	leaq	.LC128(%rip), %rdi
	movq	%rcx, (%rsp)
	call	match_id
	movl	tp(%rip), %edx
	movq	(%rsp), %rcx
	testb	%al, %al
	jne	.L1133
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	je	.L1171
	movl	24(%rax), %esi
	leaq	.LC129(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1101:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movl	%eax, tp(%rip)
.L1100:
	call	parse_or
	movl	$3, 96(%rsp)
	movq	%rax, 112(%rsp)
.L1104:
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
	jne	.L1183
	movq	%rbx, %rax
	movq	376(%rsp), %rbx
	addq	$424, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1176:
	.cfi_def_cfa_offset 432
	.cfi_offset 6, -48
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1105:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1184
	call	parse_or
.L1110:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$5, 96(%rsp)
	call	parse_block_into
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1104
	.p2align 4,,10
	.p2align 3
.L1184:
	.cfi_restore_state
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1172
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1185
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1110
	.p2align 4,,10
	.p2align 3
.L1177:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1112:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1186
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
	call	parse_or
.L1117:
	leaq	136(%rsp), %rsi
	leaq	128(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$4, 96(%rsp)
	call	parse_block_into
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$11, 0(%rbp,%rax)
	je	.L1187
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	leaq	.LC125(%rip), %rdi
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
	je	.L1120
.L1119:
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
.L1120:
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
	jmp	.L1104
	.p2align 4,,10
	.p2align 3
.L1171:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
.L1133:
	movslq	%edx, %rdx
	movq	%rcx, (%rsp)
	salq	$5, %rdx
	cmpl	$6, 0(%rbp,%rdx)
	je	.L1188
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
.L1136:
	movl	48(%rsp), %eax
	cmpl	%r12d, %eax
	jg	.L1137
	testl	%eax, %eax
	je	.L1160
	addl	%eax, %eax
	movl	%eax, 48(%rsp)
	cltq
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, (%rsp)
.L1138:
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
.L1137:
	movslq	tp(%rip), %rsi
	movq	%rdx, (%r14,%r12,8)
	movq	%rcx, (%r15,%r12,8)
	movq	%rsi, %rdx
	salq	$5, %rsi
	movl	%r8d, 0(%r13,%r12,4)
	addq	%rbp, %rsi
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	.L1139
	addq	$1, %r12
	jmp	.L1125
	.p2align 4,,10
	.p2align 3
.L1188:
	leaq	92(%rsp), %rsi
	leaq	224(%rsp), %rdi
	call	parse_block_into
	movl	92(%rsp), %r8d
	movq	(%rsp), %rcx
	movq	224(%rsp), %rdx
	jmp	.L1136
	.p2align 4,,10
	.p2align 3
.L1123:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	cmpl	$18, 0(%rbp,%rdx)
	je	.L1189
	leaq	.LC130(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1144
	movl	tp(%rip), %eax
.L1143:
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	0(%rbp,%rcx), %rsi
	movl	(%rsi), %edi
	cmpl	$1, -32(%rbp,%rcx)
	je	.L1190
	cmpl	$1, %edi
	jne	.L1191
	leaq	32(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$19, %ecx
	jne	.L1192
	addl	$2, %eax
	movq	8(%rsi), %r12
	movl	%eax, tp(%rip)
	call	parse_or
.L1149:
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
	jmp	.L1104
	.p2align 4,,10
	.p2align 3
.L1182:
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
	jmp	.L1128
	.p2align 4,,10
	.p2align 3
.L1186:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1172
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
	jne	.L1174
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1117
	.p2align 4,,10
	.p2align 3
.L1160:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	$16, (%rsp)
	movl	$32, %esi
	movl	$4, 48(%rsp)
	jmp	.L1138
	.p2align 4,,10
	.p2align 3
.L1144:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC132(%rip), %rdi
	call	match_id
	movl	%eax, %esi
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rcx
	movl	(%rcx), %r12d
	testb	%sil, %sil
	jne	.L1193
	cmpl	$1, %r12d
	jne	.L1155
	movl	32(%rbp,%rax), %eax
	leal	-27(%rax), %esi
	cmpl	$1, %esi
	jbe	.L1194
.L1155:
	call	parse_or
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rax, 112(%rsp)
	jmp	.L1104
	.p2align 4,,10
	.p2align 3
.L1178:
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
	jmp	.L1122
	.p2align 4,,10
	.p2align 3
.L1187:
	.cfi_restore_state
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1119
	.p2align 4,,10
	.p2align 3
.L1139:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	1(%r12), %eax
	movq	%rax, %r9
	leaq	0(,%rax,8), %rbp
	leaq	0(,%rax,4), %r12
.L1126:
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
	jmp	.L1104
	.p2align 4,,10
	.p2align 3
.L1189:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L1143
	.p2align 4,,10
	.p2align 3
.L1190:
	cmpl	$4, %edi
	jne	.L1195
	leaq	32(%rbp,%rcx), %rdx
	cmpl	$1, (%rdx)
	jne	.L1196
	addl	$2, %eax
	leaq	.LC131(%rip), %rdi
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
	jne	.L1174
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1149
.L1180:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	xorl	%r9d, %r9d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L1126
.L1193:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	cmpl	$1, %r12d
	jne	.L1197
	leaq	32(%rbp,%rax), %rsi
	movl	(%rsi), %eax
	cmpl	$27, %eax
	jne	.L1198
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
	jmp	.L1104
.L1194:
	.cfi_restore_state
	movq	8(%rcx), %rbp
	addl	$2, %edx
	cmpl	$28, %eax
	je	.L1157
	movl	$2, %r12d
.L1157:
	movl	%edx, tp(%rip)
	call	parse_or
	movl	%r12d, 96(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rbp, 104(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L1104
.L1183:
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
.L1172:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	movl	$4, %edx
	leaq	.LC113(%rip), %rdi
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1191:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1175:
	movl	24(%rsi), %esi
	leaq	.LC106(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1185:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
.L1174:
	movl	24(%rdx), %eax
	movl	%esi, %ecx
	movl	$5, %edx
	leaq	.LC113(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1129:
	movl	24(%rsi), %esi
	leaq	.LC127(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1181:
	movl	24(%rsi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC113(%rip), %rdi
	call	die
.L1198:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %edx
	movl	24(%rsi), %esi
	movl	%eax, %ecx
	leaq	.LC113(%rip), %rdi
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
.L1197:
	.cfi_restore_state
	movl	24(%rcx), %esi
	leaq	.LC106(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1196:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC106(%rip), %rdi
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
.L1195:
	.cfi_restore_state
	movl	24(%rsi), %esi
	movl	%edi, %ecx
	movl	$4, %edx
	xorl	%eax, %eax
	leaq	.LC113(%rip), %rdi
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1192:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC113(%rip), %rdi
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
.L1179:
	movl	24(%rsi), %esi
	movl	$6, %edx
	leaq	.LC113(%rip), %rdi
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
	jne	.L1216
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	movl	(%rdi), %eax
	movl	%esi, tp(%rip)
	xorl	%ebx, %ebx
	cmpl	$7, %eax
	je	.L1202
	movq	%r14, 72(%rsp)
	testl	%eax, %eax
	.cfi_offset 14, -24
	je	.L1205
	xorl	%ebx, %ebx
	movl	$1024, %esi
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	movq	%rbx, %rdi
	movl	$8, %ebp
	call	realloc@PLT
	movq	%rax, %rbx
.L1207:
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
	je	.L1217
	cmpl	$7, %ecx
	je	.L1204
.L1218:
	testl	%ecx, %ecx
	je	.L1205
	addq	$1, %r14
	movl	%r14d, %r13d
	cmpl	%r14d, %ebp
	jg	.L1207
	leal	(%rbp,%rbp), %esi
	movq	%rbx, %rdi
	movq	%rsi, %rbp
	salq	$7, %rsi
	call	realloc@PLT
	movq	%rax, %rbx
	jmp	.L1207
	.p2align 4,,10
	.p2align 3
.L1217:
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	movl	(%rdi), %ecx
	movl	%esi, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1218
.L1204:
	leal	1(%r13), %ebp
	movq	72(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %r13
	salq	$7, %rbp
.L1202:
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
	jne	.L1219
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
.L1216:
	.cfi_restore_state
	movl	24(%rdx), %esi
	leaq	.LC113(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	movq	%r14, 72(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L1219:
	.cfi_restore_state
	movq	%r14, 72(%rsp)
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L1205:
	movl	24(%rdi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC113(%rip), %rdi
	call	die
	.cfi_endproc
.LFE55:
	.size	parse_block_into, .-parse_block_into
	.section	.rodata.str1.1
.LC133:
	.string	"net"
.LC134:
	.string	"post"
.LC135:
	.string	"fuel"
.LC136:
	.string	"fuel int"
.LC137:
	.string	"line %d: bad contract"
.LC138:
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
	jne	.L1229
	movq	8(%rcx), %rcx
	leal	1(%rax), %esi
	movl	%esi, tp(%rip)
	leaq	32(%r13,%rdx), %rsi
	movq	%rcx, 72(%rsp)
	movl	(%rsi), %ecx
	cmpl	$4, %ecx
	jne	.L1276
	leaq	64(%r13,%rdx), %rcx
	addl	$2, %eax
	movl	(%rcx), %edx
	movl	%eax, tp(%rip)
	cmpl	$5, %edx
	je	.L1258
	cmpl	$1, %edx
	jne	.L1229
	xorl	%r14d, %r14d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1224:
	leal	1(%rax), %edi
	movslq	%edi, %rdx
	salq	$5, %rdx
	addq	%r13, %rdx
	movl	(%rdx), %esi
	cmpl	$11, %esi
	jne	.L1277
	addl	$2, %eax
	movq	8(%rcx), %r12
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %r15d
	cmpl	%r14d, %ebp
	jg	.L1226
	testl	%ebp, %ebp
	je	.L1260
	leal	(%rbp,%rbp), %esi
	movq	%rsi, %rbp
	salq	$4, %rsi
.L1227:
	movq	%rbx, %rdi
	call	realloc@PLT
	movq	%rax, %rbx
.L1226:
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
	je	.L1278
	cmpl	$5, %ecx
	jne	.L1279
	leal	1(%r14), %ebp
	movq	%rbp, %r14
	salq	$4, %rbp
.L1223:
	leal	1(%rax), %r12d
	movslq	%r12d, %r15
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	cmpl	$20, %edx
	je	.L1231
	cmpl	$29, %edx
	je	.L1231
	movl	%r12d, tp(%rip)
.L1232:
	subl	$33, %edx
	cmpl	$1, %edx
	jbe	.L1280
.L1233:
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
	je	.L1241
.L1242:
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
	jl	.L1255
	testl	%eax, %eax
	je	.L1261
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$5, %rsi
.L1256:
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
.L1255:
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
	jne	.L1281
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
.L1278:
	.cfi_restore_state
	addl	$1, %eax
	leaq	32(%r13,%rdx), %rcx
	addq	$1, %r14
	movl	%eax, tp(%rip)
	cmpl	$1, (%rcx)
	je	.L1224
.L1229:
	movl	24(%rcx), %esi
	leaq	.LC106(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1260:
	movl	$64, %esi
	movl	$4, %ebp
	jmp	.L1227
	.p2align 4,,10
	.p2align 3
.L1282:
	leaq	.LC134(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1246
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1272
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
	jne	.L1274
	movq	%rdx, 120(%rsp)
	addl	$1, %r12d
.L1245:
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	cmpl	$14, 0(%r13,%rax)
	jne	.L1242
.L1241:
	addl	$1, %r12d
	leaq	.LC138(%rip), %rdi
	movl	%r12d, tp(%rip)
	call	match_id
	testb	%al, %al
	je	.L1282
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1272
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
	jne	.L1274
	movq	%rdx, 112(%rsp)
	addl	$1, %r12d
	jmp	.L1245
	.p2align 4,,10
	.p2align 3
.L1280:
	addl	$1, %r12d
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	leaq	0(%r13,%rax), %r15
	cmpl	$1, (%r15)
	jne	.L1233
	movq	8(%r15), %rdi
	leaq	64(%r13,%rax), %rdx
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	jne	.L1235
	.p2align 4
	.p2align 3
.L1283:
	cmpb	$111, 1(%rdi)
	jne	.L1235
	cmpb	$0, 2(%rdi)
	jne	.L1235
	movb	$1, 104(%rsp)
.L1236:
	movq	%rdx, %r15
	cmpl	$10, -32(%rdx)
	je	.L1239
	addl	$1, %r12d
	subq	$32, %r15
	movl	%r12d, tp(%rip)
	jmp	.L1233
	.p2align 4,,10
	.p2align 3
.L1239:
	addl	$2, %r12d
	addq	$64, %rdx
	movl	%r12d, tp(%rip)
	cmpl	$1, -64(%rdx)
	jne	.L1233
	movq	8(%r15), %rdi
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	je	.L1283
.L1235:
	cmpl	$102, %eax
	jne	.L1238
	cmpb	$115, 1(%rdi)
	jne	.L1238
	cmpb	$0, 2(%rdi)
	jne	.L1238
	movb	$1, 105(%rsp)
	jmp	.L1236
	.p2align 4,,10
	.p2align 3
.L1238:
	leaq	.LC133(%rip), %rsi
	movq	%rdx, 8(%rsp)
	call	strcmp@PLT
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1236
	movb	$1, 106(%rsp)
	jmp	.L1236
	.p2align 4,,10
	.p2align 3
.L1231:
	addl	$2, %eax
	movl	%eax, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %r15
	movl	%eax, 100(%rsp)
	movq	%r15, %r12
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	jmp	.L1232
	.p2align 4,,10
	.p2align 3
.L1258:
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L1223
	.p2align 4,,10
	.p2align 3
.L1261:
	movl	$3072, %esi
	movl	$32, %eax
	jmp	.L1256
	.p2align 4,,10
	.p2align 3
.L1246:
	leaq	.LC135(%rip), %rdi
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	leaq	0(%r13,%rax), %rdx
	testb	%cl, %cl
	je	.L1249
	movl	(%rdx), %ecx
	cmpl	$6, %ecx
	jne	.L1284
	leal	1(%r12), %edx
	movl	%edx, tp(%rip)
	leaq	32(%r13,%rax), %rdx
	cmpl	$2, (%rdx)
	jne	.L1285
	movq	16(%rdx), %rdx
	leaq	64(%r13,%rax), %rax
	movb	$1, 136(%rsp)
	movl	(%rax), %ecx
	movq	%rdx, 128(%rsp)
	leal	2(%r12), %edx
	movl	%edx, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1274
	addl	$3, %r12d
	jmp	.L1245
.L1277:
	movl	24(%rdx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC113(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1279:
	movl	24(%rsi), %esi
	movl	$5, %edx
	leaq	.LC113(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1276:
	movl	24(%rsi), %esi
	movl	$4, %edx
	leaq	.LC113(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1281:
	call	__stack_chk_fail@PLT
.L1272:
	movl	24(%rax), %esi
	movl	$6, %edx
	leaq	.LC113(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1274:
	movl	24(%rax), %esi
	movl	$7, %edx
	leaq	.LC113(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1285:
	leaq	.LC136(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1284:
	movl	24(%rdx), %esi
	leaq	.LC113(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	call	die
.L1249:
	movl	24(%rdx), %esi
	leaq	.LC137(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE56:
	.size	parse_fn, .-parse_fn
	.section	.rodata.str1.1
.LC139:
	.string	""
.LC140:
	.string	"_"
.LC141:
	.string	"m"
.LC142:
	.string	"module"
.LC143:
	.string	"i"
.LC144:
	.string	"import"
.LC145:
	.string	"r"
.LC146:
	.string	"record"
.LC147:
	.string	"e"
.LC148:
	.string	"enum"
.LC149:
	.string	"f"
.LC150:
	.string	"pub"
.LC151:
	.string	"line %d: expected .f"
.LC152:
	.string	"fn"
	.section	.rodata.str1.8
	.align 8
.LC153:
	.string	"line %d: unexpected top-level '%s' tok=%d"
	.text
	.p2align 4
	.type	parse_file_buf.isra.0, @function
parse_file_buf.isra.0:
.LFB121:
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
	leaq	.LC140(%rip), %rax
	leaq	.LC141(%rip), %rdi
	movq	%rax, cur_mod(%rip)
	call	match_id
	movq	toks(%rip), %rbx
	testb	%al, %al
	jne	.L1287
	leaq	.LC142(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1288
.L1287:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1358
.L1289:
	cmpl	$1, %esi
	jne	.L1359
	movq	8(%rcx), %rdx
	addl	$1, %eax
	movl	%eax, tp(%rip)
	movq	%rdx, cur_mod(%rip)
.L1291:
	cltq
	salq	$5, %rax
	movl	(%rbx,%rax), %edx
	testl	%edx, %edx
	je	.L1286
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
	jmp	.L1338
	.p2align 4,,10
	.p2align 3
.L1293:
	leaq	.LC145(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1301
	leaq	.LC146(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1301
	leaq	.LC147(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1314
	leaq	.LC148(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1314
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$13, (%rbx,%rax)
	je	.L1360
	leaq	.LC150(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1361
	leaq	.LC149(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1334
	leaq	.LC152(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1335
.L1334:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1362
.L1336:
	xorl	%edi, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	.p2align 4
	.p2align 3
.L1297:
	movq	toks(%rip), %rbx
	movslq	%r15d, %rax
	salq	$5, %rax
	movl	(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L1363
.L1338:
	leaq	.LC143(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1292
	leaq	.LC144(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1293
.L1292:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1364
.L1294:
	cmpl	$1, %esi
	jne	.L1354
	leal	1(%rax), %esi
	movslq	%esi, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rbx,%rdx)
	je	.L1296
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
.L1300:
	call	import_module
	movl	tp(%rip), %r15d
	jmp	.L1297
	.p2align 4,,10
	.p2align 3
.L1301:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1365
.L1303:
	cmpl	$1, %esi
	jne	.L1354
	leal	1(%rax), %r8d
	movslq	%r8d, %rdx
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rdi
	movl	(%rdi), %esi
	cmpl	$6, %esi
	jne	.L1366
	leaq	32(%rbx,%rdx), %rdx
	movq	8(%rcx), %rdi
	addl	$2, %eax
	movl	(%rdx), %ecx
	movl	%eax, tp(%rip)
	movq	%rdi, 24(%rsp)
	cmpl	$7, %ecx
	je	.L1367
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	jmp	.L1306
	.p2align 4,,10
	.p2align 3
.L1370:
	addl	%r13d, %r13d
	movslq	%r13d, %rax
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, 8(%rsp)
.L1311:
	movq	%r12, %rdi
	movl	%edx, 16(%rsp)
	call	realloc@PLT
	movq	8(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rax, %r12
	call	realloc@PLT
	movl	16(%rsp), %edx
	movq	%rax, %rbp
.L1310:
	movl	%edx, 0(%rbp,%r15,4)
	movslq	tp(%rip), %rdx
	movq	%r14, (%r12,%r15,8)
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbx, %rdx
	movl	(%rdx), %ecx
	cmpl	$7, %ecx
	je	.L1368
	addq	$1, %r15
.L1306:
	testl	%ecx, %ecx
	je	.L1350
	cmpl	$1, %ecx
	jne	.L1356
	leal	1(%rax), %edi
	movslq	%edi, %rcx
	salq	$5, %rcx
	addq	%rbx, %rcx
	movl	(%rcx), %esi
	cmpl	$11, %esi
	jne	.L1369
	addl	$2, %eax
	movq	8(%rdx), %r14
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %edx
	cmpl	%r15d, %r13d
	jg	.L1310
	testl	%r13d, %r13d
	jne	.L1370
	movq	$16, 8(%rsp)
	movl	$32, %esi
	movl	$4, %r13d
	jmp	.L1311
	.p2align 4,,10
	.p2align 3
.L1368:
	leal	1(%r15), %ecx
	leaq	0(,%rcx,4), %rdi
	movq	%rcx, %rbx
	leaq	0(,%rcx,8), %rdx
	movq	%rdi, 8(%rsp)
.L1307:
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
	jmp	.L1297
	.p2align 4,,10
	.p2align 3
.L1314:
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$33, %esi
	je	.L1371
.L1316:
	cmpl	$1, %esi
	jne	.L1356
	leal	1(%rcx), %r8d
	movslq	%r8d, %rsi
	salq	$5, %rsi
	leaq	(%rbx,%rsi), %rdi
	movl	(%rdi), %eax
	cmpl	$6, %eax
	jne	.L1372
	movq	8(%rdx), %rax
	leaq	32(%rbx,%rsi), %rdx
	leal	2(%rcx), %ebp
	movl	%ebp, tp(%rip)
	movq	%rax, 24(%rsp)
	movl	(%rdx), %eax
	cmpl	$7, %eax
	je	.L1373
	leaq	64(%rbx,%rsi), %r13
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	leal	3(%rcx), %r12d
	jmp	.L1324
	.p2align 4,,10
	.p2align 3
.L1375:
	addl	%r15d, %r15d
	movslq	%r15d, %rsi
	salq	$3, %rsi
.L1323:
	movq	%r14, %rdi
	movl	%r8d, 16(%rsp)
	movq	%rdx, 8(%rsp)
	call	realloc@PLT
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdx
	movq	%rax, %r14
.L1322:
	movl	0(%r13), %eax
	movq	%rdx, (%r14,%rbx,8)
	movq	%r13, %rdx
	addq	$1, %rbx
	addq	$32, %r13
	cmpl	$7, %eax
	je	.L1374
.L1324:
	testl	%eax, %eax
	je	.L1350
	cmpl	$1, %eax
	jne	.L1356
	leal	(%r12,%rbx), %ebp
	movq	8(%rdx), %rdx
	movl	%ebx, %r8d
	movl	%ebp, tp(%rip)
	cmpl	%ebx, %r15d
	jg	.L1322
	testl	%r15d, %r15d
	jne	.L1375
	movl	$32, %esi
	movl	$4, %r15d
	jmp	.L1323
	.p2align 4,,10
	.p2align 3
.L1296:
	addl	$3, %eax
	leaq	32(%rbx,%rdx), %rdx
	cltq
.L1299:
	movq	%rdx, %rcx
	cmpl	$1, (%rdx)
	jne	.L1376
	addq	$64, %rdx
	cmpl	$13, 32(%rcx)
	je	.L1340
	movl	%eax, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1300
	.p2align 4,,10
	.p2align 3
.L1364:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1294
	.p2align 4,,10
	.p2align 3
.L1361:
	leaq	.LC152(%rip), %rdi
	call	match_id
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1357
.L1333:
	movl	$1, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	jmp	.L1297
	.p2align 4,,10
	.p2align 3
.L1360:
	addl	$1, %edx
	leaq	.LC149(%rip), %rdi
	movl	%edx, tp(%rip)
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbx, %rax
	testb	%cl, %cl
	je	.L1377
	cmpl	$33, (%rax)
	jne	.L1333
.L1357:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1333
	.p2align 4,,10
	.p2align 3
.L1374:
	leal	1(%r8), %ebx
	movq	%rbx, %r12
	salq	$3, %rbx
.L1320:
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
	jmp	.L1297
	.p2align 4,,10
	.p2align 3
.L1365:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1303
	.p2align 4,,10
	.p2align 3
.L1363:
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
.L1286:
	movq	40(%rsp), %rbx
	addq	$88, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1362:
	.cfi_def_cfa_offset 96
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1336
	.p2align 4,,10
	.p2align 3
.L1371:
	addl	$1, %ecx
	leaq	32(%rbx,%rax), %rdx
	movl	%ecx, tp(%rip)
	movl	(%rdx), %esi
	jmp	.L1316
.L1340:
	addq	$2, %rax
	jmp	.L1299
.L1288:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	tp(%rip), %eax
	jmp	.L1291
.L1367:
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
	jmp	.L1307
.L1373:
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	jmp	.L1320
.L1358:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1289
.L1356:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	24(%rdx), %esi
	leaq	.LC106(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1369:
	movl	24(%rcx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC113(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1350:
	movl	24(%rdx), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC113(%rip), %rdi
	call	die
.L1354:
	movl	24(%rcx), %esi
	leaq	.LC106(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1366:
	movl	24(%rdi), %eax
	movl	%esi, %ecx
	movl	$6, %edx
	leaq	.LC113(%rip), %rdi
	movl	%r8d, tp(%rip)
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1376:
	subl	$1, %eax
	leaq	.LC106(%rip), %rdi
	movl	%eax, tp(%rip)
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	call	die
.L1372:
	movl	24(%rdi), %esi
	movl	%eax, %ecx
	xorl	%eax, %eax
	movl	$6, %edx
	leaq	.LC113(%rip), %rdi
	movl	%r8d, tp(%rip)
	call	die
.L1377:
	movl	24(%rax), %esi
	leaq	.LC151(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1359:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rcx), %esi
	leaq	.LC106(%rip), %rdi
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
.L1335:
	movslq	tp(%rip), %rax
	leaq	.LC139(%rip), %rsi
	leaq	.LC153(%rip), %rdi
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
.LFE121:
	.size	parse_file_buf.isra.0, .-parse_file_buf.isra.0
	.section	.rodata.str1.1
.LC154:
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
	leaq	.LC140(%rip), %rax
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
	jle	.L1379
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1380:
	leaq	0(%rbp,%rbp,2), %r12
	salq	$5, %r12
	leaq	(%rbx,%r12), %rdx
	movl	88(%rdx), %esi
	movq	80(%rdx), %rdi
	call	check_stmts
	movq	fns(%rip), %rbx
	leaq	.LC86(%rip), %rsi
	movq	8(%rbx,%r12), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	sete	%al
	addq	$1, %rbp
	orl	%eax, %r13d
	cmpl	%ebp, nfns(%rip)
	jg	.L1380
	testb	%r13b, %r13b
	je	.L1379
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
.L1379:
	.cfi_restore_state
	leaq	.LC154(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE91:
	.size	load_pipeline, .-load_pipeline
	.section	.rodata.str1.1
.LC155:
	.string	" +kernels"
.LC156:
	.string	"%s.aot.S"
	.section	.rodata.str1.8
	.align 8
.LC157:
	.string	"cc -O2 -o '%s' '%s' '%s/src/kernel/x86_64/i64_add.S' '%s/src/kernel/x86_64/i64_sub.S' '%s/src/kernel/x86_64/i64_mul.S'"
	.section	.rodata.str1.1
.LC158:
	.string	"cc -O2 -o '%s' '%s'"
.LC159:
	.string	"aot link failed"
.LC160:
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
	leaq	.LC156(%rip), %rdx
	movq	%rbx, %rcx
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	aot_emit_all
	leaq	.LC98(%rip), %rdi
	call	getenv@PLT
	leaq	.LC97(%rip), %r9
	testq	%rax, %rax
	je	.L1385
	cmpb	$0, (%rax)
	cmovne	%rax, %r9
.L1385:
	movl	aot_use_kernels(%rip), %esi
	leaq	512(%rsp), %rbp
	testl	%esi, %esi
	je	.L1386
	pushq	%r9
	.cfi_def_cfa_offset 2616
	movq	%rbx, %rcx
	leaq	.LC157(%rip), %rdx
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
.L1387:
	movq	%rbp, %rdi
	call	system@PLT
	testl	%eax, %eax
	jne	.L1394
	movl	aot_use_kernels(%rip), %eax
	movq	%rsp, %r8
	movq	%rbx, %rcx
	movq	%r12, %rdx
	leaq	.LC155(%rip), %r9
	movq	stderr(%rip), %rdi
	leaq	.LC160(%rip), %rsi
	testl	%eax, %eax
	leaq	.LC139(%rip), %rax
	cmove	%rax, %r9
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	2568(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1395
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
.L1386:
	.cfi_restore_state
	movq	%rsp, %r8
	movq	%rbx, %rcx
	leaq	.LC158(%rip), %rdx
	movq	%rbp, %rdi
	movl	$2048, %esi
	xorl	%eax, %eax
	call	snprintf@PLT
	jmp	.L1387
.L1394:
	leaq	.LC159(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1395:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE107:
	.size	aot_build, .-aot_build
	.section	.rodata.str1.1
.LC161:
	.string	"%s/src/lang/%s.lyn"
.LC162:
	.string	"%s/%s.lyn"
.LC163:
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
	leaq	.LC161(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	movq	%rbx, %r8
	call	snprintf@PLT
	leaq	.LC10(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L1407
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	.cfi_offset 6, -48
.L1397:
	movl	nloaded(%rip), %eax
	testl	%eax, %eax
	jle	.L1398
	movq	loaded(%rip), %rbx
	leaq	(%rbx,%rax,8), %rbp
	jmp	.L1400
	.p2align 4,,10
	.p2align 3
.L1408:
	addq	$8, %rbx
	cmpq	%rbp, %rbx
	je	.L1398
.L1400:
	movq	(%rbx), %rdi
	leaq	32(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1408
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L1396
	.p2align 4,,10
	.p2align 3
.L1398:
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
.L1396:
	movq	1064(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1409
	movq	1088(%rsp), %rbp
	.cfi_restore 6
	movq	1080(%rsp), %rbx
	movq	1096(%rsp), %r12
	addq	$1128, %rsp
	.cfi_def_cfa_offset 8
	ret
.L1407:
	.cfi_def_cfa_offset 1136
	call	lyn_root
	movq	%rbx, %r8
	movl	$1024, %esi
	leaq	.LC162(%rip), %rdx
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
	jne	.L1397
	movq	%rbx, %rsi
	leaq	.LC163(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1409:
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
.LC164:
	.string	"/tmp/lyn_zap_inbox.jsonl"
.LC166:
	.string	", "
.LC167:
	.string	"%lld"
.LC168:
	.string	"%s"
.LC169:
	.string	"]"
.LC170:
	.string	"clamp"
.LC171:
	.string	"speak_k_sum"
.LC172:
	.string	"speak_k_r_sum"
.LC173:
	.string	"speak_k_ok"
.LC174:
	.string	"speak_k_ping"
.LC175:
	.string	"speak_k_pong"
.LC176:
	.string	"speak_k_goal"
.LC177:
	.string	"speak_k_step"
.LC178:
	.string	"speak_r_I"
.LC179:
	.string	"speak_r_S"
.LC180:
	.string	"speak_r_U"
.LC181:
	.string	"speak_b_none"
.LC182:
	.string	"join3"
.LC183:
	.string	"read_file path"
.LC184:
	.string	"E_FS: open %s"
.LC185:
	.string	"wb"
.LC186:
	.string	"E_FS: write %s"
.LC187:
	.string	"\"k\""
.LC188:
	.string	"?"
.LC189:
	.string	"Tn|"
.LC190:
	.string	"V|"
.LC191:
	.string	"Inf|"
.LC192:
	.string	"-"
.LC193:
	.string	"Tn"
.LC194:
	.string	"V"
.LC195:
	.string	"Inf"
.LC196:
	.string	"http_get url"
.LC197:
	.string	"E_NET: bad url"
	.section	.rodata.str1.8
	.align 8
.LC198:
	.string	"curl -fsSL --max-time 5 --max-filesize 1048576 '%s' 2>/dev/null"
	.section	.rodata.str1.1
.LC199:
	.string	"E_NET: curl"
.LC200:
	.string	"E_NET: http_get failed"
.LC201:
	.string	"{}"
.LC202:
	.string	"chat.ping"
.LC203:
	.string	"16"
.LC204:
	.string	"{\"ack\":1,\"app\":\"zap\"}"
.LC205:
	.string	"1"
.LC206:
	.string	"chat.pong"
.LC207:
	.string	"zap.status"
.LC208:
	.string	"8"
.LC209:
	.string	"{\"ok\":1,\"peer\":\"zap\"}"
.LC210:
	.string	"zap.sql.dry"
.LC211:
	.string	"{\"dry\":1,\"fork_world\":1}"
.LC212:
	.string	"zap.sql"
.LC213:
	.string	"32"
.LC214:
	.string	"zap.bind"
.LC215:
	.string	"E541:unsupported %s"
.LC216:
	.string	"LYN_ZAP_INBOX"
.LC217:
	.string	"ab"
.LC218:
	.string	"E_FS: inbox %s"
.LC219:
	.string	"h.offer"
.LC220:
	.string	"h.claim"
.LC221:
	.string	"eval: unknown %s"
	.text
	.p2align 4
	.type	eval_call, @function
eval_call:
.LFB73:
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
	movq	%rdx, %r12
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	leaq	.LC17(%rip), %rsi
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	movq	%rdi, %rbx
	movq	%rbp, %rdi
	subq	$67416, %rsp
	.cfi_def_cfa_offset 67472
	movq	%fs:40, %r15
	movq	%r15, 67400(%rsp)
	movl	%ecx, %r15d
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1620
	leaq	.LC27(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1621
	leaq	.LC36(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1622
	leaq	.LC37(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1623
	leaq	.LC170(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1624
	leaq	.LC38(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1625
	leaq	.LC45(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1626
	leaq	.LC171(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1627
	leaq	.LC172(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1628
	leaq	.LC173(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1629
	leaq	.LC174(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1630
	leaq	.LC175(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1631
	leaq	.LC176(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1632
	leaq	.LC177(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1633
	leaq	.LC178(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1634
	leaq	.LC179(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1635
	leaq	.LC180(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1636
	leaq	.LC181(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1637
	leaq	.LC182(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1638
	leaq	.LC21(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1446
	leaq	.LC23(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1446
	leaq	.LC22(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1639
	leaq	.LC28(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1640
	leaq	.LC29(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1641
	leaq	.LC32(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1642
	leaq	.LC46(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1643
	leaq	.LC34(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1644
	leaq	.LC35(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1645
	leaq	.LC33(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1646
	leaq	.LC25(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1647
	leaq	.LC30(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1648
	leaq	.LC19(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1649
	leaq	.LC31(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1650
	leaq	.LC39(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1525
	leaq	.LC41(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1525
	leaq	.LC40(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1533
	leaq	.LC42(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1533
	leaq	.LC43(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1544
	leaq	.LC44(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1544
	leaq	.LC18(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1651
	movq	%rbp, %rdi
	call	find_fn
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L1652
.L1551:
	movslq	%r15d, %rdi
	xorl	%ebp, %ebp
	imulq	$40, %rdi, %rdi
	call	aalloc
	leaq	32(%rsp), %rdx
	movq	%rax, %r8
	jmp	.L1558
.L1559:
	movq	(%r12,%rbp,8), %rsi
	movq	%rdx, %rdi
	movq	%r8, 8(%rsp)
	addq	$1, %rbp
	movq	%rax, (%rsp)
	call	eval_expr
	movq	(%rsp), %rax
	leaq	32(%rsp), %rdx
	movl	$10, %ecx
	movq	%rdx, %rsi
	movq	8(%rsp), %r8
	movq	%rax, %rdi
	addq	$40, %rax
	rep movsl
.L1558:
	cmpl	%ebp, %r15d
	jg	.L1559
	movq	%r8, %rdx
	movq	%r13, %rsi
	movq	%rbx, %rdi
	call	eval_fn
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1620:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	movl	%eax, (%rsp)
	call	eval_expr
	movl	272(%rsp), %eax
	movl	(%rsp), %edx
	cmpl	$2, %eax
	je	.L1653
	movq	280(%rsp), %rsi
	cmpl	$1, %eax
	je	.L1654
	cmpl	$3, %eax
	je	.L1655
	cmpl	$4, %eax
	je	.L1656
	leaq	.LC139(%rip), %rdi
	call	puts@PLT
.L1614:
	movl	$0, (%rbx)
	pxor	%xmm0, %xmm0
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L1410:
	movq	67400(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1657
	addq	$67416, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 56
	movq	%rbx, %rax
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
.L1623:
	.cfi_restore_state
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movq	280(%rsp), %rdx
	movq	%rdx, %rax
	negq	%rax
	cmovs	%rdx, %rax
.L1615:
	pxor	%xmm0, %xmm0
	movl	$1, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1621:
	movq	(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movq	240(%rsp), %rsi
	movq	288(%rsp), %r12
	movq	%rsi, %rdi
	movq	%rsi, (%rsp)
	call	strlen@PLT
	movq	%r12, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	1(%rbp,%rax), %rdi
	call	aalloc
	movq	(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	stpcpy@PLT
	movq	%r12, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
.L1469:
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rbp, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1622:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movq	288(%rsp), %rdi
	call	strlen@PLT
	jmp	.L1615
	.p2align 4,,10
	.p2align 3
.L1624:
	movq	(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	272(%rsp), %rdi
	movq	232(%rsp), %rbp
	call	eval_expr
	pxor	%xmm0, %xmm0
	movq	184(%rsp), %rax
	movl	$1, (%rbx)
	movl	$0, 32(%rbx)
	cmpq	%rax, %rbp
	movups	%xmm0, 16(%rbx)
	cmovl	%rax, %rbp
	movq	280(%rsp), %rax
	cmpq	%rax, %rbp
	cmovg	%rax, %rbp
	movq	%rbp, 8(%rbx)
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1625:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movl	304(%rsp), %edx
	testl	%edx, %edx
	jle	.L1562
	movq	296(%rsp), %rax
	leaq	(%rdx,%rdx,4), %rdx
	addq	$8, %rax
	leaq	(%rax,%rdx,8), %rcx
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L1430:
	addq	(%rax), %rdx
	addq	$40, %rax
	cmpq	%rax, %rcx
	jne	.L1430
.L1429:
	pxor	%xmm0, %xmm0
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1626:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movslq	304(%rsp), %rax
	movq	%rax, %r12
	leaq	(%rax,%rax,4), %rax
	leaq	0(,%rax,8), %rbp
	movq	%rbp, %rdi
	call	aalloc
	movq	%rax, %rdi
	testl	%r12d, %r12d
	jle	.L1432
	movq	296(%rsp), %rax
	movq	%rdi, %rdx
	leaq	-40(%rax), %rsi
	leaq	(%rsi,%rbp), %rax
	.p2align 6
	.p2align 4
	.p2align 3
.L1433:
	movdqu	(%rax), %xmm0
	subq	$40, %rax
	addq	$40, %rdx
	movups	%xmm0, -40(%rdx)
	movdqu	56(%rax), %xmm0
	movups	%xmm0, -24(%rdx)
	movq	72(%rax), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rax, %rsi
	jne	.L1433
.L1432:
	movl	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%rdi, 24(%rbx)
	movl	%r12d, 32(%rbx)
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1627:
	movl	$6, %edi
	call	aalloc
	movl	$109, %ecx
	movl	$1970482804, (%rax)
	movw	%cx, 4(%rax)
.L1543:
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1410
	.p2align 4,,10
	.p2align 3
.L1653:
	movq	288(%rsp), %rdi
	call	puts@PLT
	jmp	.L1614
	.p2align 4,,10
	.p2align 3
.L1633:
	movl	$7, %edi
	call	aalloc
	movl	$1953705584, (%rax)
	movl	$7366004, 3(%rax)
	jmp	.L1543
	.p2align 4,,10
	.p2align 3
.L1655:
	testq	%rsi, %rsi
	leaq	.LC118(%rip), %rdi
	leaq	.LC116(%rip), %rax
	cmovne	%rax, %rdi
	call	puts@PLT
	jmp	.L1614
	.p2align 4,,10
	.p2align 3
.L1628:
	movl	$6, %edi
	call	aalloc
	movl	$109, %edx
	movl	$1970482802, (%rax)
	movw	%dx, 4(%rax)
	jmp	.L1543
	.p2align 4,,10
	.p2align 3
.L1654:
	leaq	.LC14(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1614
	.p2align 4,,10
	.p2align 3
.L1656:
	movl	304(%rsp), %r12d
	movl	$91, %edi
	movl	%edx, (%rsp)
	movq	296(%rsp), %rbp
	call	putchar@PLT
	testl	%r12d, %r12d
	jle	.L1418
	movl	0(%rbp), %eax
	movl	(%rsp), %edx
	cmpl	$1, %eax
	je	.L1658
.L1420:
	cmpl	$2, %eax
	je	.L1659
.L1421:
	addl	$1, %edx
	cmpl	%edx, %r12d
	je	.L1418
	addq	$40, %rbp
	leaq	.LC166(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, (%rsp)
	call	printf@PLT
	movl	0(%rbp), %eax
	movl	(%rsp), %edx
	cmpl	$1, %eax
	jne	.L1420
.L1658:
	movq	8(%rbp), %rsi
	leaq	.LC167(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, (%rsp)
	call	printf@PLT
	movl	(%rsp), %edx
	jmp	.L1421
	.p2align 4,,10
	.p2align 3
.L1659:
	movq	16(%rbp), %rsi
	leaq	.LC168(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, (%rsp)
	call	printf@PLT
	movl	(%rsp), %edx
	jmp	.L1421
	.p2align 4,,10
	.p2align 3
.L1418:
	leaq	.LC169(%rip), %rdi
	call	puts@PLT
	jmp	.L1614
	.p2align 4,,10
	.p2align 3
.L1629:
	movl	$5, %edi
	call	aalloc
	movl	$1802448481, (%rax)
	movb	$0, 4(%rax)
	jmp	.L1543
	.p2align 4,,10
	.p2align 3
.L1630:
	movl	$7, %edi
	call	aalloc
	movl	$1768959607, (%rax)
	movl	$6778473, 3(%rax)
	jmp	.L1543
	.p2align 4,,10
	.p2align 3
.L1631:
	movl	$7, %edi
	call	aalloc
	movl	$1869622903, (%rax)
	movl	$6778479, 3(%rax)
	jmp	.L1543
	.p2align 4,,10
	.p2align 3
.L1632:
	movl	$7, %edi
	call	aalloc
	movl	$1869033072, (%rax)
	movl	$7102831, 3(%rax)
	jmp	.L1543
.L1446:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1660
	movq	288(%rsp), %rdi
	leaq	.LC10(%rip), %rsi
	movq	288(%rsp), %r14
	call	fopen@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L1661
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%rax, %rdi
	call	fseek@PLT
	movq	%r12, %rdi
	call	ftell@PLT
	xorl	%edx, %edx
	xorl	%esi, %esi
	movq	%r12, %rdi
	movq	%rax, %r14
	call	fseek@PLT
	leaq	1(%r14), %rdi
	call	aalloc
	movq	%r12, %rcx
	movq	%r14, %rdx
	movl	$1, %esi
	movq	%rax, %rbp
	movq	%rax, %rdi
	call	fread@PLT
	movb	$0, 0(%rbp,%r14)
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L1469
.L1634:
	movl	$2, %edi
	movl	$73, %r15d
	call	aalloc
	movw	%r15w, (%rax)
	jmp	.L1543
.L1562:
	xorl	%edx, %edx
	jmp	.L1429
.L1635:
	movl	$2, %edi
	movl	$83, %r14d
	call	aalloc
	movw	%r14w, (%rax)
	jmp	.L1543
.L1636:
	movl	$2, %edi
	movl	$85, %r13d
	call	aalloc
	movw	%r13w, (%rax)
	jmp	.L1543
.L1637:
	movl	$2, %edi
	movl	$45, %r12d
	call	aalloc
	movw	%r12w, (%rax)
	jmp	.L1543
.L1638:
	movq	(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movq	192(%rsp), %rsi
	movq	240(%rsp), %r12
	movq	288(%rsp), %r14
	movq	%rsi, %rdi
	movq	%rsi, (%rsp)
	call	strlen@PLT
	movq	%r12, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	1(%rbp,%rax), %rdi
	call	aalloc
	movq	(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	stpcpy@PLT
	movq	%r12, %rsi
	movq	%rax, %rdi
	call	stpcpy@PLT
	movq	%r14, %rdi
	movq	%rax, %r12
	call	strlen@PLT
	subq	%rbp, %r12
	leaq	1(%r12,%rax), %rdi
	call	aalloc
	movq	%rbp, %rsi
	movq	%rax, %rdi
	movq	%rax, %r12
	call	stpcpy@PLT
	movq	%r14, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%r12, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1410
.L1639:
	movq	(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	eval_expr
	movq	240(%rsp), %r14
	movq	8(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	leaq	.LC185(%rip), %rsi
	movq	%r14, %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1662
	movq	288(%rsp), %rdi
	movq	%rax, %rsi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	fclose@PLT
	jmp	.L1614
.L1640:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1663
	movq	288(%rsp), %rdi
	call	getenv@PLT
	leaq	.LC139(%rip), %rdx
	testq	%rax, %rax
	cmovne	%rax, %rdx
	movq	%rdx, %rdi
	movq	%rdx, %rbp
	call	strlen@PLT
	leaq	1(%rax), %r12
	movq	%r12, %rdi
	call	aalloc
	movq	%r12, %rdx
	movq	%rbp, %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	jmp	.L1543
.L1641:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1664
	movq	288(%rsp), %rdi
	leaq	.LC187(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1461
	leaq	3(%rax), %rdi
	movl	$58, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.L1461
	movabsq	$288230380446679552, %rcx
	jmp	.L1462
.L1666:
	btq	%rdx, %rcx
	jnc	.L1665
	addq	$1, %rax
.L1462:
	movzbl	(%rax), %edx
	cmpb	$58, %dl
	jbe	.L1666
.L1461:
	leaq	.LC139(%rip), %rdi
	call	astr
	movq	%rax, %rcx
.L1460:
	xorl	%r10d, %r10d
	xorl	%r11d, %r11d
	xorl	%ebp, %ebp
	movl	$2, (%rbx)
	movq	%r10, 8(%rbx)
	movq	%rcx, 16(%rbx)
	movq	%r11, 24(%rbx)
	movl	%ebp, 32(%rbx)
	jmp	.L1410
.L1642:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1465
	movq	288(%rsp), %rbp
.L1466:
	movl	$3, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1469
	movl	$2, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1469
	movl	$4, %edx
	leaq	.LC191(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1469
	movq	%rbp, %rsi
	leaq	.LC189(%rip), %rdi
	call	acat
	movq	%rax, %rbp
	jmp	.L1469
.L1657:
	call	__stack_chk_fail@PLT
.L1665:
	cmpb	$34, %dl
	jne	.L1461
	leaq	1(%rax), %rbp
	movl	$34, %esi
	movq	%rbp, %rdi
	call	strchr@PLT
	testq	%rax, %rax
	je	.L1461
	subq	%rbp, %rax
	leaq	1(%rax), %rdi
	movq	%rax, %r12
	call	aalloc
	movq	%r12, %rdx
	movq	%rbp, %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	movb	$0, (%rax,%r12)
	movq	%rax, %rcx
	jmp	.L1460
.L1465:
	leaq	.LC188(%rip), %rdi
	call	astr
	movq	%rax, %rbp
	jmp	.L1466
.L1644:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1619
	movq	288(%rsp), %rbp
	movl	$3, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1667
	movl	$2, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1668
	movl	$4, %edx
	leaq	.LC191(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L1619
	leaq	.LC195(%rip), %rdi
	call	astr
	jmp	.L1543
.L1643:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	movl	%eax, (%rsp)
	call	eval_expr
	cmpl	$2, 272(%rsp)
	movl	(%rsp), %eax
	jne	.L1471
	movq	288(%rsp), %rdi
	movl	$3, %edx
	leaq	.LC189(%rip), %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
.L1471:
	pxor	%xmm0, %xmm0
	xorl	%r9d, %r9d
	movl	$3, (%rbx)
	movq	%rax, 8(%rbx)
	movl	%r9d, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1410
.L1645:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1669
	movq	288(%rsp), %rbp
	movl	$3, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1670
	movl	$2, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1671
	movl	$4, %edx
	leaq	.LC191(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1672
.L1617:
	movl	$10, %ecx
	movq	%rbx, %rdi
	leaq	272(%rsp), %rsi
	rep movsl
	jmp	.L1410
.L1646:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1673
	movq	288(%rsp), %rbp
	movl	$3, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1674
	movl	$4, %edx
	leaq	.LC191(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1675
	leaq	.LC190(%rip), %r12
	movl	$2, %edx
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1617
.L1487:
	movq	%rbp, %rsi
	movq	%r12, %rdi
	call	acat
	jmp	.L1543
.L1647:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1491
	movq	288(%rsp), %rcx
	movzbl	(%rcx), %eax
	movq	%rcx, %rdx
	testb	%al, %al
	jne	.L1492
	jmp	.L1493
.L1677:
	cmpb	$9, %al
	jg	.L1676
.L1495:
	movzbl	1(%rdx), %eax
	addq	$1, %rdx
	testb	%al, %al
	je	.L1493
.L1492:
	cmpb	$59, %al
	jle	.L1677
	cmpb	$96, %al
	je	.L1496
	cmpb	$124, %al
	jne	.L1495
.L1496:
	leaq	.LC197(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1493:
	leaq	.LC198(%rip), %rdx
	movl	$1536, %esi
	leaq	320(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	.LC145(%rip), %rsi
	leaq	320(%rsp), %rdi
	call	popen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1678
	leaq	1856(%rsp), %rdi
	movq	%rax, %rcx
	movl	$65535, %edx
	movl	$1, %esi
	call	fread@PLT
	movq	%rbp, %rdi
	movb	$0, 1856(%rsp,%rax)
	call	pclose@PLT
	testl	%eax, %eax
	jne	.L1679
	leaq	1856(%rsp), %rsi
	leaq	.LC189(%rip), %rdi
	call	acat
	jmp	.L1543
.L1619:
	leaq	.LC192(%rip), %rdi
	call	astr
	jmp	.L1543
.L1667:
	leaq	.LC193(%rip), %rdi
	call	astr
	jmp	.L1543
.L1491:
	leaq	.LC196(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1676:
	movabsq	$576461645656622080, %rsi
	btq	%rax, %rsi
	jnc	.L1495
	jmp	.L1496
.L1672:
	leaq	4(%rbp), %rdi
	call	astr
	jmp	.L1543
.L1671:
	leaq	2(%rbp), %rdi
	call	astr
	jmp	.L1543
.L1670:
	leaq	3(%rbp), %rdi
	call	astr
	jmp	.L1543
.L1669:
	leaq	.LC35(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1648:
	movq	(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	eval_expr
	subl	$1, %r15d
	jle	.L1500
	movq	8(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movl	272(%rsp), %edx
	movq	288(%rsp), %r12
.L1501:
	cmpl	$2, 224(%rsp)
	jne	.L1502
	movq	240(%rsp), %rbp
.L1503:
	cmpl	$2, %edx
	je	.L1504
	leaq	.LC201(%rip), %rdi
	call	astr
	movq	%rax, %r12
.L1504:
	leaq	.LC202(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1680
	leaq	.LC207(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1681
	leaq	.LC210(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1682
	leaq	.LC212(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1683
	leaq	.LC214(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1510
	leaq	.LC203(%rip), %rcx
	movq	%r12, %rdx
	leaq	.LC205(%rip), %rsi
	leaq	.LC214(%rip), %rdi
	call	mk_wire.constprop.0
	jmp	.L1543
.L1502:
	leaq	.LC188(%rip), %rdi
	movl	%edx, (%rsp)
	call	astr
	movl	(%rsp), %edx
	movq	%rax, %rbp
	jmp	.L1503
.L1510:
	movq	%rbp, %rsi
	leaq	.LC215(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1683:
	leaq	.LC213(%rip), %rcx
	movq	%r12, %rdx
	leaq	.LC205(%rip), %rsi
	leaq	.LC212(%rip), %rdi
	call	mk_wire.constprop.0
	jmp	.L1543
.L1682:
	leaq	.LC203(%rip), %rcx
	leaq	.LC211(%rip), %rdx
	leaq	.LC205(%rip), %rsi
	leaq	.LC210(%rip), %rdi
	call	mk_wire.constprop.0
	jmp	.L1543
.L1681:
	leaq	.LC208(%rip), %rcx
	leaq	.LC209(%rip), %rdx
	leaq	.LC205(%rip), %rsi
	leaq	.LC207(%rip), %rdi
	call	mk_wire.constprop.0
	jmp	.L1543
.L1680:
	leaq	.LC203(%rip), %rcx
	leaq	.LC204(%rip), %rdx
	leaq	.LC205(%rip), %rsi
	leaq	.LC206(%rip), %rdi
	call	mk_wire.constprop.0
	jmp	.L1543
.L1500:
	leaq	.LC201(%rip), %rdi
	call	astr
	movl	$2, %edx
	movq	%rax, %r12
	jmp	.L1501
.L1675:
	addq	$4, %rbp
	leaq	.LC190(%rip), %r12
	jmp	.L1487
.L1674:
	addq	$3, %rbp
	leaq	.LC190(%rip), %r12
	jmp	.L1487
.L1673:
	leaq	.LC33(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1652:
	movl	$46, %esi
	movq	%rbp, %rdi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.L1552
	movq	%rax, %rdx
	movl	$127, %ecx
	leaq	320(%rsp), %rdi
	movq	%rbp, %rsi
	subq	%rbp, %rdx
	cmpq	%rcx, %rdx
	cmova	%rcx, %rdx
	xorl	%r14d, %r14d
	movl	%edx, %ecx
	rep movsb
	movb	$0, 320(%rsp,%rdx)
	leaq	1(%rax), %rcx
	leaq	.LC168(%rip), %rdx
	movl	$128, %esi
	leaq	1856(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	nfns(%rip), %eax
	movq	fns(%rip), %rdx
	movl	%eax, (%rsp)
	jmp	.L1553
.L1556:
	movq	(%rdx), %rdi
	leaq	320(%rsp), %rsi
	movq	%rdx, 8(%rsp)
	movq	%rdx, %r13
	call	strcmp@PLT
	movq	%r13, %rdx
	testl	%eax, %eax
	jne	.L1554
	movq	8(%r13), %rdi
	leaq	1856(%rsp), %rsi
	call	strcmp@PLT
	movq	%r13, %rdx
	testl	%eax, %eax
	je	.L1551
.L1554:
	addl	$1, %r14d
	addq	$96, %rdx
.L1553:
	cmpl	(%rsp), %r14d
	jl	.L1556
.L1552:
	movq	%rbp, %rsi
	leaq	.LC221(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1651:
	movq	(%r12), %rsi
	leaq	80(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	movq	96(%rsp), %r15
	leaq	128(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	eval_expr
	movq	24(%r12), %rsi
	leaq	224(%rsp), %rdi
	movq	192(%rsp), %r14
	call	eval_expr
	movq	240(%rsp), %rax
	movq	32(%r12), %rsi
	leaq	272(%rsp), %rdi
	movq	%rax, (%rsp)
	call	eval_expr
	cmpl	$2, 128(%rsp)
	jne	.L1547
	movq	144(%rsp), %rbp
.L1548:
	cmpl	$2, 272(%rsp)
	jne	.L1549
	movq	288(%rsp), %r12
.L1550:
	movq	%r15, %rdi
	movq	%r15, %r13
	movq	%r14, %r15
	call	strlen@PLT
	movq	%rbp, %rdi
	movq	%rax, 8(%rsp)
	call	strlen@PLT
	movq	%r14, %rdi
	movq	%rax, 16(%rsp)
	call	strlen@PLT
	movq	(%rsp), %r14
	movq	%rax, 24(%rsp)
	movq	%r14, %rdi
	call	strlen@PLT
	movq	%r12, %rdi
	movq	%rax, (%rsp)
	call	strlen@PLT
	movq	8(%rsp), %rcx
	movq	16(%rsp), %rdx
	leaq	64(%rcx,%rdx), %rsi
	addq	24(%rsp), %rsi
	addq	(%rsp), %rsi
	addq	%rax, %rsi
	movq	%rsi, %rdi
	movq	%rsi, (%rsp)
	call	aalloc
	pushq	%r12
	.cfi_def_cfa_offset 67480
	movq	%r13, %rcx
	movq	%r15, %r9
	pushq	%r14
	.cfi_def_cfa_offset 67488
	movq	16(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rbp, %r8
	leaq	.LC96(%rip), %rdx
	movq	%rax, 16(%rsp)
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	16(%rsp), %rdi
	xorl	%eax, %eax
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	movl	$2, (%rbx)
	movq	%rax, 8(%rbx)
	movq	%rdi, 16(%rbx)
	movq	%rdx, 24(%rbx)
	movl	%ecx, 32(%rbx)
	popq	%rsi
	.cfi_def_cfa_offset 67480
	popq	%rdi
	.cfi_def_cfa_offset 67472
	jmp	.L1410
.L1544:
	xorl	%r8d, %r8d
	movl	%r8d, noffers(%rip)
	jmp	.L1614
.L1549:
	movq	280(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC167(%rip), %rdx
	leaq	1856(%rsp), %rdi
	leaq	1856(%rsp), %r12
	call	snprintf@PLT
	jmp	.L1550
.L1547:
	movq	136(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC167(%rip), %rdx
	leaq	320(%rsp), %rdi
	leaq	320(%rsp), %rbp
	call	snprintf@PLT
	jmp	.L1548
.L1533:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1535
	movq	288(%rsp), %r14
.L1536:
	movsd	.LC165(%rip), %xmm2
	xorl	%r12d, %r12d
	movl	$-1, %ebp
	movsd	%xmm2, (%rsp)
	jmp	.L1537
.L1541:
	imulq	$24, %r12, %rdx
	addq	offers(%rip), %rdx
	movq	%r14, %rsi
	movq	(%rdx), %rdi
	movq	%rdx, 8(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1540
	movq	8(%rsp), %rdx
	xorl	%esi, %esi
	movq	8(%rdx), %rdi
	call	strtod@PLT
	movsd	(%rsp), %xmm1
	comisd	%xmm1, %xmm0
	maxsd	%xmm1, %xmm0
	cmova	%r12d, %ebp
	movsd	%xmm0, (%rsp)
.L1540:
	addq	$1, %r12
.L1537:
	cmpl	%r12d, noffers(%rip)
	jg	.L1541
	cmpl	$-1, %ebp
	je	.L1619
	movl	%ebp, %eax
	leaq	.LC220(%rip), %rdi
	imulq	$24, %rax, %rax
	addq	offers(%rip), %rax
	movq	16(%rax), %rcx
	movq	8(%rax), %rsi
	movq	(%rax), %rdx
.L1616:
	call	mk_wire.constprop.0
	jmp	.L1543
.L1535:
	leaq	.LC188(%rip), %rdi
	call	astr
	movq	%rax, %r14
	jmp	.L1536
.L1525:
	movq	(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 176(%rsp)
	jne	.L1527
	movq	192(%rsp), %r14
.L1528:
	cmpl	$2, 224(%rsp)
	jne	.L1529
	movq	240(%rsp), %rbp
.L1530:
	cmpl	$2, 272(%rsp)
	jne	.L1531
	movq	288(%rsp), %r12
.L1532:
	movl	noffers(%rip), %eax
	movq	offers(%rip), %rdi
	leal	1(%rax), %ecx
	movslq	%ecx, %rdx
	movl	%ecx, 8(%rsp)
	imulq	$24, %rdx, %rdx
	movq	%rdx, %rsi
	movq	%rdx, (%rsp)
	call	realloc@PLT
	movq	(%rsp), %rdx
	movl	8(%rsp), %ecx
	movq	%r14, %rdi
	movq	%rax, offers(%rip)
	leaq	-24(%rax,%rdx), %rdx
	movl	%ecx, noffers(%rip)
	movq	%rdx, (%rsp)
	call	astr
	movq	%rbp, %rdi
	movq	%rax, %r15
	call	astr
	movq	%r12, %rdi
	movq	%rax, %r13
	call	astr
	movq	(%rsp), %rdx
	movq	%r12, %rcx
	movq	%rbp, %rsi
	leaq	.LC219(%rip), %rdi
	movq	%r15, (%rdx)
	movq	%r13, 8(%rdx)
	movq	%rax, 16(%rdx)
	movq	%r14, %rdx
	jmp	.L1616
.L1650:
	leaq	.LC216(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L1567
	cmpb	$0, (%rax)
	leaq	.LC164(%rip), %rdx
	cmovne	%rax, %rdx
	movq	%rdx, %rdi
.L1517:
	leaq	.LC10(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L1618
	movl	$2, %edx
	xorl	%esi, %esi
	movq	%rax, %rdi
	call	fseek@PLT
	movq	%r12, %rdi
	call	ftell@PLT
	xorl	%edx, %edx
	xorl	%esi, %esi
	movq	%r12, %rdi
	movq	%rax, %r14
	call	fseek@PLT
	leaq	1(%r14), %rdi
	call	aalloc
	movq	%r12, %rcx
	movq	%r14, %rdx
	movl	$1, %esi
	movq	%rax, %rbp
	movq	%rax, %rdi
	call	fread@PLT
	movb	$0, 0(%rbp,%r14)
	movq	%r12, %rdi
	movq	%rbp, %r12
	call	fclose@PLT
	testq	%r14, %r14
	je	.L1618
.L1519:
	movzbl	0(%rbp), %eax
	testb	%al, %al
	je	.L1684
	addq	$1, %rbp
	cmpb	$10, %al
	jne	.L1519
	cmpb	$0, 0(%rbp)
	cmovne	%rbp, %r12
	jmp	.L1519
.L1649:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1685
	leaq	.LC216(%rip), %rdi
	movq	288(%rsp), %r12
	call	getenv@PLT
	testq	%rax, %rax
	je	.L1565
	cmpb	$0, (%rax)
	leaq	.LC164(%rip), %rdx
	cmovne	%rax, %rdx
	movq	%rdx, %rbp
.L1513:
	leaq	.LC217(%rip), %rsi
	movq	%rbp, %rdi
	call	fopen@PLT
	movq	%rax, %r14
	testq	%rax, %rax
	je	.L1686
	movq	%rax, %rsi
	movq	%r12, %rdi
	call	fputs@PLT
	cmpb	$0, (%r12)
	je	.L1515
	movq	%r12, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%r12,%rax)
	je	.L1515
	movq	%r14, %rsi
	movl	$10, %edi
	call	fputc@PLT
.L1515:
	movq	%r14, %rdi
	call	fclose@PLT
	movq	%rbp, %rdi
	call	astr
	jmp	.L1543
.L1686:
	movq	%rbp, %rsi
	leaq	.LC218(%rip), %rdi
	call	die
.L1565:
	leaq	.LC164(%rip), %rbp
	jmp	.L1513
.L1685:
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1531:
	movq	280(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC167(%rip), %rdx
	leaq	1856(%rsp), %rdi
	leaq	1856(%rsp), %r12
	call	snprintf@PLT
	jmp	.L1532
.L1529:
	movq	232(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC167(%rip), %rdx
	leaq	320(%rsp), %rdi
	leaq	320(%rsp), %rbp
	call	snprintf@PLT
	jmp	.L1530
.L1527:
	leaq	.LC188(%rip), %rdi
	call	astr
	movq	%rax, %r14
	jmp	.L1528
.L1684:
	movq	%r12, %rdi
	call	strlen@PLT
	addq	%r12, %rax
	jmp	.L1522
.L1687:
	movzbl	-1(%rax), %edx
	cmpb	$10, %dl
	je	.L1524
	cmpb	$13, %dl
	jne	.L1523
.L1524:
	movb	$0, -1(%rax)
	subq	$1, %rax
.L1522:
	cmpq	%r12, %rax
	jne	.L1687
.L1523:
	movq	%r12, %rdi
	call	astr
	jmp	.L1543
.L1618:
	leaq	.LC139(%rip), %rdi
	call	astr
	jmp	.L1543
.L1567:
	leaq	.LC164(%rip), %rdi
	jmp	.L1517
.L1661:
	leaq	.LC23(%rip), %rsi
	movq	%rbp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1450
	leaq	.LC139(%rip), %rdi
	call	astr
	movq	%rax, %rbp
	jmp	.L1469
.L1660:
	leaq	.LC183(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1450:
	movq	%r14, %rsi
	leaq	.LC184(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1663:
	leaq	.LC28(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1664:
	leaq	.LC29(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1662:
	movq	%r14, %rsi
	leaq	.LC186(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1668:
	leaq	.LC194(%rip), %rdi
	call	astr
	jmp	.L1543
.L1679:
	leaq	.LC200(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1678:
	leaq	.LC199(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE73:
	.size	eval_call, .-eval_call
	.section	.rodata.str1.1
.LC223:
	.string	"unbound %s"
	.text
	.p2align 4
	.type	eval_expr, @function
eval_expr:
.LFB74:
	.cfi_startproc
	subq	$200, %rsp
	.cfi_def_cfa_offset 208
	pxor	%xmm0, %xmm0
	movq	%rbx, 168(%rsp)
	.cfi_offset 3, -40
	movq	%fs:40, %rbx
	movq	%rbx, 152(%rsp)
	movq	%rdi, %rbx
	cmpl	$8, (%rsi)
	ja	.L1689
	movl	(%rsi), %eax
	leaq	.L1691(%rip), %rdx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -32
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1691:
	.long	.L1698-.L1691
	.long	.L1697-.L1691
	.long	.L1696-.L1691
	.long	.L1695-.L1691
	.long	.L1694-.L1691
	.long	.L1693-.L1691
	.long	.L1766-.L1691
	.long	.L1692-.L1691
	.long	.L1690-.L1691
	.text
	.p2align 4,,10
	.p2align 3
.L1766:
	movq	176(%rsp), %rbp
	.cfi_restore 6
.L1689:
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L1688:
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1769
	movq	%rbx, %rax
	movq	168(%rsp), %rbx
	addq	$200, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1690:
	.cfi_def_cfa_offset 208
	.cfi_offset 6, -32
	movslq	8(%rsi), %rax
.L1722:
	movups	%xmm0, 16(%rbx)
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$3, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1698:
	.cfi_restore_state
	movq	8(%rsi), %rax
	movups	%xmm0, 16(%rbx)
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$1, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1697:
	.cfi_restore_state
	movq	16(%rsi), %rax
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1696:
	.cfi_restore_state
	movl	env_n(%rip), %edx
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	16(%rsi), %r14
	testl	%edx, %edx
	jle	.L1700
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
	movq	%rax, %r15
	jmp	.L1702
	.p2align 4,,10
	.p2align 3
.L1701:
	subq	$48, %rbp
	cmpq	%rbp, %r15
	je	.L1700
.L1702:
	movq	0(%rbp), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1701
	movdqu	8(%rbp), %xmm0
	movq	40(%rbp), %rax
	movq	184(%rsp), %r14
	.cfi_restore 14
	movq	192(%rsp), %r15
	.cfi_restore 15
	movups	%xmm0, (%rbx)
	movdqu	24(%rbp), %xmm0
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1695:
	.cfi_offset 6, -32
	movl	40(%rsi), %ecx
	movq	32(%rsi), %rdx
	movq	%rbx, %rdi
	movq	24(%rsi), %rsi
	call	eval_call
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1693:
	.cfi_restore_state
	movzbl	64(%rsi), %eax
	movq	48(%rsi), %rsi
	cmpb	$38, %al
	je	.L1770
	cmpb	$124, %al
	je	.L1771
	leaq	64(%rsp), %rdi
	movq	%r14, 184(%rsp)
	.cfi_offset 14, -24
	call	eval_expr
	movl	64(%rsp), %r14d
	movq	56(%rbp), %rsi
	leaq	112(%rsp), %rdi
	call	eval_expr
	cmpl	$2, %r14d
	movl	112(%rsp), %eax
	movzbl	64(%rbp), %ebp
	pxor	%xmm0, %xmm0
	je	.L1772
	movq	72(%rsp), %rcx
	xorl	%edx, %edx
	cmpl	$2, %eax
	je	.L1729
.L1727:
	movq	120(%rsp), %rdx
.L1729:
	leal	-33(%rbp), %eax
	movl	$3, (%rbx)
	cmpb	$43, %al
	ja	.L1731
	leaq	.L1733(%rip), %rsi
	movzbl	%al, %eax
	movslq	(%rsi,%rax,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1733:
	.long	.L1738-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1737-.L1733
	.long	.L1736-.L1733
	.long	.L1735-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1734-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1731-.L1733
	.long	.L1732-.L1733
	.text
	.p2align 4,,10
	.p2align 3
.L1692:
	.cfi_restore 14
	movslq	80(%rsi), %rax
	movq	%r15, 192(%rsp)
	leaq	(%rax,%rax,4), %rdi
	salq	$3, %rdi
	.cfi_offset 15, -16
	call	aalloc
	movl	80(%rbp), %ecx
	movq	%rax, %r15
	testl	%ecx, %ecx
	jle	.L1703
	xorl	%edx, %edx
.L1704:
	movq	72(%rbp), %rcx
	leaq	16(%rsp), %rdi
	movq	%rax, 8(%rsp)
	movq	%rdx, (%rsp)
	movq	(%rcx,%rdx,8), %rsi
	call	eval_expr
	movdqu	16(%rsp), %xmm0
	movq	8(%rsp), %rax
	movq	(%rsp), %rdx
	movups	%xmm0, (%rax)
	movdqu	32(%rsp), %xmm0
	addq	$40, %rax
	addq	$1, %rdx
	movups	%xmm0, -24(%rax)
	movq	48(%rsp), %rcx
	movq	%rcx, -8(%rax)
	movl	80(%rbp), %ecx
	cmpl	%edx, %ecx
	jg	.L1704
.L1703:
	movq	%r15, 24(%rbx)
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movl	$4, (%rbx)
	movq	192(%rsp), %r15
	.cfi_restore 15
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%ecx, 32(%rbx)
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1694:
	.cfi_offset 6, -32
	movq	48(%rsi), %rsi
	leaq	64(%rsp), %rdi
	movq	%r15, 192(%rsp)
	.cfi_offset 15, -16
	call	eval_expr
	movq	56(%rbp), %rsi
	leaq	112(%rsp), %rdi
	movq	72(%rsp), %r15
	call	eval_expr
	movzbl	64(%rbp), %eax
	movq	120(%rsp), %rcx
	pxor	%xmm0, %xmm0
	cmpb	$43, %al
	je	.L1773
	cmpb	$45, %al
	je	.L1774
	cmpb	$42, %al
	je	.L1775
	testq	%rcx, %rcx
	je	.L1706
	movq	%r15, %rax
	cqto
	idivq	%rcx
	movq	%rax, %rcx
.L1706:
	movups	%xmm0, 16(%rbx)
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	192(%rsp), %r15
	.cfi_restore 15
	movl	$1, (%rbx)
	movq	%rcx, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1731:
	.cfi_offset 6, -32
	.cfi_offset 14, -24
	movups	%xmm0, 16(%rbx)
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	184(%rsp), %r14
	.cfi_restore 14
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1772:
	.cfi_restore_state
	xorl	%ecx, %ecx
	cmpl	$2, %eax
	jne	.L1727
	movq	128(%rsp), %rsi
	movq	80(%rsp), %rdi
	movq	%rcx, (%rsp)
	call	strcmp@PLT
	cmpb	$61, %bpl
	movq	(%rsp), %rcx
	pxor	%xmm0, %xmm0
	je	.L1776
	xorl	%edx, %edx
	cmpb	$33, %bpl
	jne	.L1729
	movl	$3, (%rbx)
	testl	%eax, %eax
	setne	%al
	.p2align 4
	.p2align 3
.L1767:
	movzbl	%al, %eax
	movups	%xmm0, 16(%rbx)
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r14
	.cfi_restore 14
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1688
	.p2align 4,,10
	.p2align 3
.L1775:
	.cfi_offset 6, -32
	.cfi_offset 15, -16
	imulq	%r15, %rcx
	jmp	.L1706
.L1735:
	.cfi_offset 14, -24
	.cfi_restore 15
	cmpq	%rdx, %rcx
	setg	%al
	jmp	.L1767
.L1736:
	cmpq	%rdx, %rcx
	sete	%al
	jmp	.L1767
.L1737:
	cmpq	%rdx, %rcx
	setl	%al
	jmp	.L1767
.L1738:
	cmpq	%rdx, %rcx
	setne	%al
	jmp	.L1767
.L1732:
	cmpq	%rdx, %rcx
	setle	%al
	jmp	.L1767
.L1734:
	cmpq	%rdx, %rcx
	setge	%al
	jmp	.L1767
	.p2align 4,,10
	.p2align 3
.L1771:
	.cfi_restore 14
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1777
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L1721
	cmpl	$2, 64(%rsp)
	je	.L1778
.L1721:
	movq	56(%rbp), %rsi
	leaq	112(%rsp), %rdi
	call	eval_expr
	movl	112(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1779
	cmpl	$2, 112(%rsp)
	je	.L1780
.L1724:
	xorl	%eax, %eax
	jmp	.L1722
.L1780:
	movq	128(%rsp), %rax
	testq	%rax, %rax
	je	.L1724
.L1725:
	cmpb	$0, (%rax)
	setne	%al
	movzbl	%al, %eax
	jmp	.L1722
	.p2align 4,,10
	.p2align 3
.L1773:
	.cfi_offset 15, -16
	addq	%r15, %rcx
	jmp	.L1706
	.p2align 4,,10
	.p2align 3
.L1770:
	.cfi_restore 15
	leaq	112(%rsp), %rdi
	call	eval_expr
	movl	112(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1781
	movq	128(%rsp), %rdx
	cmpl	$2, 112(%rsp)
	jne	.L1724
	testq	%rdx, %rdx
	je	.L1724
	cmpb	$0, (%rdx)
	je	.L1724
.L1712:
	movq	56(%rbp), %rsi
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1782
	cmpl	$2, 64(%rsp)
	jne	.L1724
	movq	80(%rsp), %rax
	testq	%rax, %rax
	jne	.L1725
	xorl	%eax, %eax
	jmp	.L1722
	.p2align 4,,10
	.p2align 3
.L1774:
	.cfi_offset 15, -16
	movq	%r15, %rax
	subq	%rcx, %rax
	movq	%rax, %rcx
	jmp	.L1706
.L1777:
	.cfi_restore 15
	cmpq	$0, 72(%rsp)
	je	.L1721
.L1720:
	movl	$1, %eax
	jmp	.L1722
.L1781:
	movq	120(%rsp), %rax
	testq	%rax, %rax
	jne	.L1712
	jmp	.L1722
.L1779:
	xorl	%eax, %eax
	cmpq	$0, 120(%rsp)
	setne	%al
	jmp	.L1722
.L1778:
	cmpb	$0, (%rdx)
	je	.L1721
	jmp	.L1720
.L1782:
	xorl	%eax, %eax
	cmpq	$0, 72(%rsp)
	setne	%al
	jmp	.L1722
.L1776:
	.cfi_offset 14, -24
	testl	%eax, %eax
	movl	$3, (%rbx)
	sete	%al
	jmp	.L1767
.L1769:
	.cfi_restore 6
	.cfi_restore 14
	movq	%rbp, 176(%rsp)
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 6, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L1700:
	movq	%r14, %rsi
	leaq	.LC223(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE74:
	.size	eval_expr, .-eval_expr
	.section	.rodata.str1.1
.LC224:
	.string	"assign %s"
.LC225:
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
	jle	.L1824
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
	leaq	.L1787(%rip), %r12
	movq	%r13, 416(%rsp)
	.cfi_offset 13, -32
	movq	%rsi, %r13
	movaps	%xmm0, (%rsp)
.L1820:
	cmpl	$7, 0(%r13)
	ja	.L1785
	movl	0(%r13), %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1787:
	.long	.L1785-.L1787
	.long	.L1793-.L1787
	.long	.L1792-.L1787
	.long	.L1791-.L1787
	.long	.L1790-.L1787
	.long	.L1789-.L1787
	.long	.L1788-.L1787
	.long	.L1786-.L1787
	.text
	.p2align 4,,10
	.p2align 3
.L1871:
	cmpq	$0, 344(%rsp)
	je	.L1797
.L1805:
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
	jne	.L1867
.L1789:
	movq	24(%r13), %rsi
	leaq	336(%rsp), %rdi
	call	eval_expr
	movl	336(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1871
	cmpl	$2, 336(%rsp)
	je	.L1872
.L1797:
	subq	$-128, %r13
	cmpq	24(%rsp), %r13
	jne	.L1820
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
.L1784:
	movl	%r9d, 144(%rsp)
	movq	%r8, 152(%rsp)
	movdqa	144(%rsp), %xmm1
	movl	%ecx, 176(%rsp)
	movq	176(%rsp), %rax
	movups	%xmm1, (%r15)
	movq	%rax, 32(%r15)
	movups	%xmm0, 16(%r15)
	jmp	.L1783
	.p2align 4,,10
	.p2align 3
.L1786:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	120(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	cmpl	$4, 192(%rsp)
	jne	.L1807
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jle	.L1797
	movq	216(%rsp), %rbx
	leaq	(%rax,%rax,4), %rax
	movq	32(%rsp), %r15
	leaq	144(%rsp), %rbp
	leaq	(%rbx,%rax,8), %r14
.L1811:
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
	jne	.L1867
	addq	$40, %rbx
	cmpq	%rbx, %r14
	jne	.L1811
	movq	%rax, 48(%rsp)
	movl	%edx, 56(%rsp)
	movl	%ecx, 60(%rsp)
	jmp	.L1797
	.p2align 4,,10
	.p2align 3
.L1788:
	movq	24(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movl	104(%r13), %r9d
	testl	%r9d, %r9d
	jle	.L1797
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
	jmp	.L1818
	.p2align 4,,10
	.p2align 3
.L1813:
	testl	%eax, %eax
	jne	.L1817
	testb	%bpl, %bpl
	jne	.L1873
.L1817:
	addq	$1, %r13
	cmpq	%r14, %r13
	je	.L1874
.L1818:
	movq	(%r15,%r13,8), %rcx
	movl	(%rcx), %eax
	cmpl	$2, %eax
	jne	.L1813
	movq	16(%rcx), %rbx
	cmpb	$95, (%rbx)
	jne	.L1825
	cmpb	$0, 1(%rbx)
	je	.L1865
.L1825:
	leaq	.LC125(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1865
	cmpl	$2, 44(%rsp)
	jne	.L1817
	movq	80(%rsp), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1817
	.p2align 4
	.p2align 3
.L1865:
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
	jne	.L1867
	movdqa	160(%rsp), %xmm5
	movl	144(%rsp), %eax
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm5, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	jmp	.L1797
	.p2align 4,,10
	.p2align 3
.L1790:
	movq	24(%r13), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1875
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1802
	testq	%rdx, %rdx
	jne	.L1876
.L1802:
	movq	48(%r13), %rsi
	testq	%rsi, %rsi
	je	.L1803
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
.L1803:
	movq	32(%rsp), %rax
	cmpb	$0, (%rax)
	je	.L1797
.L1878:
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
	jmp	.L1869
	.p2align 4,,10
	.p2align 3
.L1791:
	movq	32(%rsp), %r14
	movq	72(%rsp), %r15
	movq	16(%r13), %rsi
	movb	$1, (%r14)
	movq	%r15, %rdi
	call	eval_expr
.L1868:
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
.L1783:
	movq	376(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1877
	movq	%r15, %rax
	movq	432(%rsp), %r15
	addq	$440, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1793:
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
	jmp	.L1797
	.p2align 4,,10
	.p2align 3
.L1792:
	movl	env_n(%rip), %esi
	movq	8(%r13), %rbp
	testl	%esi, %esi
	jle	.L1861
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
	jmp	.L1798
	.p2align 4,,10
	.p2align 3
.L1796:
	subq	$48, %r14
	cmpq	%rbx, %r14
	je	.L1861
.L1798:
	movq	(%r14), %rdi
	movq	%rbp, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1796
	movq	16(%r13), %rsi
	leaq	96(%rsp), %rdi
	call	eval_expr
	movdqu	96(%rsp), %xmm1
	movups	%xmm1, 8(%r14)
	movdqu	112(%rsp), %xmm1
	movups	%xmm1, 24(%r14)
	movq	128(%rsp), %rax
	movq	%rax, 40(%r14)
	jmp	.L1797
	.p2align 4,,10
	.p2align 3
.L1867:
	movdqa	144(%rsp), %xmm0
	movq	72(%rsp), %r15
	movups	%xmm0, (%r15)
	movdqa	160(%rsp), %xmm0
.L1869:
	movq	176(%rsp), %rax
	movups	%xmm0, 16(%r15)
	movq	%rax, 32(%r15)
	jmp	.L1868
	.p2align 4,,10
	.p2align 3
.L1873:
	movq	64(%rsp), %rax
	cmpq	%rax, 8(%rcx)
	je	.L1865
	addq	$1, %r13
	cmpq	%r14, %r13
	jne	.L1818
	.p2align 4
	.p2align 3
.L1874:
	movq	88(%rsp), %r13
	jmp	.L1797
.L1785:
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
	jmp	.L1797
	.p2align 4,,10
	.p2align 3
.L1872:
	movq	352(%rsp), %rax
	testq	%rax, %rax
	je	.L1797
	cmpb	$0, (%rax)
	jne	.L1805
	jmp	.L1797
	.p2align 4,,10
	.p2align 3
.L1861:
	movq	%rbp, %rsi
	leaq	.LC224(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1875:
	cmpq	$0, 296(%rsp)
	je	.L1802
.L1801:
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
	je	.L1797
	jmp	.L1878
	.p2align 4,,10
	.p2align 3
.L1876:
	cmpb	$0, (%rdx)
	je	.L1802
	jmp	.L1801
.L1824:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	.L1784
.L1807:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC225(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1877:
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
.LC226:
	.string	"E_PRE: precondition failed in %s"
	.section	.rodata.str1.1
.LC227:
	.string	"E_FUEL: %s"
.LC228:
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
	jle	.L1880
	movq	%rbx, 168(%rsp)
	.cfi_offset 3, -56
	movq	%rdx, %rbx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	xorl	%ebp, %ebp
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rdx, %r12
	jmp	.L1883
	.p2align 4,,10
	.p2align 3
.L1912:
	movdqu	(%rbx), %xmm0
	movq	32(%rbx), %rax
	movaps	%xmm0, 112(%rsp)
	movdqu	16(%rbx), %xmm0
	movq	%rax, 144(%rsp)
	movaps	%xmm0, 128(%rsp)
.L1882:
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
	jle	.L1911
.L1883:
	testq	%r12, %r12
	jne	.L1912
	pxor	%xmm1, %xmm1
	movl	$0, 112(%rsp)
	movq	$0, 120(%rsp)
	movl	$0, 144(%rsp)
	movaps	%xmm1, 128(%rsp)
	jmp	.L1882
	.p2align 4,,10
	.p2align 3
.L1911:
	movq	168(%rsp), %rbx
	.cfi_restore 3
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r12
	.cfi_restore 12
.L1880:
	movq	48(%r15), %rsi
	testq	%rsi, %rsi
	je	.L1884
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1913
	movq	80(%rsp), %rdx
	cmpl	$2, 64(%rsp)
	jne	.L1886
	testq	%rdx, %rdx
	jne	.L1914
.L1886:
	movq	8(%r15), %rsi
	leaq	.LC226(%rip), %rdi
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
.L1913:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1886
.L1884:
	cmpb	$0, 72(%r15)
	je	.L1888
	cmpq	$0, 64(%r15)
	jle	.L1915
.L1888:
	movl	88(%r15), %edx
	movq	80(%r15), %rsi
	leaq	16(%rsp), %rdi
	leaq	15(%rsp), %rcx
	movb	$0, 15(%rsp)
	call	eval_stmts
	cmpq	$0, 56(%r15)
	je	.L1889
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
	je	.L1916
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L1891
	cmpl	$2, 64(%rsp)
	je	.L1917
.L1891:
	movq	8(%r15), %rsi
	leaq	.LC228(%rip), %rdi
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
.L1916:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1891
.L1889:
	movdqa	16(%rsp), %xmm0
	movq	48(%rsp), %rax
	movl	%r14d, env_n(%rip)
	movups	%xmm0, 0(%r13)
	movdqa	32(%rsp), %xmm0
	movq	%rax, 32(%r13)
	movups	%xmm0, 16(%r13)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1918
	movq	%r13, %rax
	movq	200(%rsp), %r14
	movq	192(%rsp), %r13
	movq	208(%rsp), %r15
	addq	$216, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L1917:
	.cfi_restore_state
	cmpb	$0, (%rdx)
	jne	.L1889
	jmp	.L1891
.L1914:
	cmpb	$0, (%rdx)
	jne	.L1884
	jmp	.L1886
.L1915:
	movq	8(%r15), %rsi
	leaq	.LC227(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
.L1918:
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
.LC229:
	.string	" (needs kernels)"
.LC230:
	.string	"--version"
.LC231:
	.string	"lyn 1.7.0-wave4"
.LC232:
	.string	"--fmt"
.LC233:
	.string	"m %s\n\n"
.LC234:
	.string	"r %s {\n"
.LC235:
	.string	"  %s: I\n"
.LC236:
	.string	"}\n"
.LC237:
	.string	"e %s {\n"
.LC238:
	.string	"  %s\n"
.LC239:
	.string	".f "
.LC240:
	.string	"f "
.LC241:
	.string	"%s("
.LC242:
	.string	"%s: I"
.LC243:
	.string	") > U / io {\n  /* body */\n}\n"
.LC244:
	.string	"harness"
.LC245:
	.string	"li "
.LC246:
	.string	"\n#"
	.section	.rodata.str1.8
	.align 8
.LC247:
	.string	"E540: prose/markdown is not wire\n"
	.section	.rodata.str1.1
.LC248:
	.string	"E542:need-kind\n"
.LC249:
	.string	"\"li\""
.LC250:
	.string	"lyn_intent"
	.section	.rodata.str1.8
	.align 8
.LC251:
	.string	"E540: not a lyn_intent envelope\n"
	.section	.rodata.str1.1
.LC252:
	.string	"\"c\""
.LC253:
	.string	"\"r\""
.LC254:
	.string	"\"b\""
.LC255:
	.string	"\"f\""
.LC256:
	.string	"E542:need-kind-or-fields\n"
.LC257:
	.string	"b "
	.section	.rodata.str1.8
	.align 8
.LC258:
	.base64	"eyJsaSI6MSwiayI6IiVzIiwiYyI6JXMsInIiOiIlcyIsImIiOiIlcyIsImYiOiVzfQoA"
	.section	.rodata.str1.1
.LC259:
	.string	"--vm"
.LC260:
	.string	"--compile"
.LC261:
	.string	"-o"
.LC262:
	.string	"compile: no main"
.LC263:
	.string	"write"
.LC264:
	.string	"LYNBC001"
.LC265:
	.base64	"Y29tcGlsZWQgJXMg4oaSICVzCgA="
.LC266:
	.string	"--emit-asm"
.LC267:
	.string	"emit-asm %s \342\206\222 %s%s\n"
.LC268:
	.string	"--aot"
.LC269:
	.string	"--build"
.LC270:
	.string	"--check"
.LC271:
	.string	"--safe-check"
.LC272:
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
	jle	.L2087
	movq	8(%rsi), %rbx
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rsi, %r12
	leaq	.LC230(%rip), %rsi
	movq	%r13, 192(%rsp)
	.cfi_offset 13, -32
	movl	%edi, %r13d
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L2088
	leaq	.LC232(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	call	strcmp@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L1923
	cmpl	$2, %r13d
	je	.L2084
	movq	16(%r12), %rdi
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	load_pipeline
	movq	cur_mod(%rip), %rsi
	xorl	%eax, %eax
	leaq	.LC233(%rip), %rdi
	call	printf@PLT
	cmpl	$0, nrecs(%rip)
	jle	.L1925
	xorl	%r14d, %r14d
	leaq	.LC236(%rip), %r12
	.p2align 4
	.p2align 3
.L1928:
	movq	recs(%rip), %rax
	movq	%r14, %r13
	leaq	.LC234(%rip), %rdi
	salq	$5, %r13
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	movl	24(%rax), %esi
	testl	%esi, %esi
	jle	.L1926
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1927:
	movq	8(%rax), %rax
	leaq	.LC235(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 24(%rax)
	jg	.L1927
.L1926:
	movq	%r12, %rdi
	addq	$1, %r14
	call	puts@PLT
	cmpl	%r14d, nrecs(%rip)
	jg	.L1928
.L1925:
	cmpl	$0, nenums(%rip)
	jle	.L1929
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	leaq	.LC236(%rip), %r12
	.p2align 4
	.p2align 3
.L1932:
	movq	enums(%rip), %rax
	leaq	.LC237(%rip), %rdi
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	movl	16(%rax), %ecx
	testl	%ecx, %ecx
	jle	.L1930
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1931:
	movq	8(%rax), %rax
	leaq	.LC238(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 16(%rax)
	jg	.L1931
.L1930:
	movq	%r12, %rdi
	addl	$1, %r14d
	addq	$24, %r13
	call	puts@PLT
	cmpl	nenums(%rip), %r14d
	jl	.L1932
.L1929:
	cmpl	$0, nfns(%rip)
	jle	.L2073
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1938:
	movq	fns(%rip), %r12
	addq	%r13, %r12
	cmpb	$0, 16(%r12)
	je	.L1933
	leaq	.LC239(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L1934:
	movq	8(%r12), %rsi
	leaq	.LC241(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	32(%r12), %edx
	testl	%edx, %edx
	jle	.L1935
	xorl	%ebx, %ebx
	jmp	.L1937
	.p2align 4,,10
	.p2align 3
.L1936:
	movq	%rbx, %rax
	leaq	.LC242(%rip), %rdi
	addq	$1, %rbx
	salq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	cmpl	%ebx, 32(%r12)
	jle	.L1935
.L1937:
	testq	%rbx, %rbx
	je	.L1936
	leaq	.LC166(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1936
.L1923:
	.cfi_restore 14
	leaq	.LC244(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1939
	cmpl	$2, %r13d
	je	.L2084
	movq	16(%r12), %rdi
	call	read_file
	movl	$8388627, %edx
	movq	%rax, %rbx
	movq	%rax, %rbp
	jmp	.L1940
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1942:
	addq	$1, %rbp
.L1940:
	movzbl	0(%rbp), %r12d
	leal	-9(%r12), %eax
	cmpb	$23, %al
	ja	.L1941
	btq	%rax, %rdx
	jc	.L1942
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1994
.L1953:
	movq	%rbx, %r12
	testq	%rbx, %rbx
	jne	.L1945
	jmp	.L2089
	.p2align 4,,10
	.p2align 3
.L1954:
	movb	$0, (%rax)
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1955
	leaq	1(%r13), %r12
.L1945:
	cmpb	$0, (%r12)
	je	.L1949
	movl	$10, %esi
	movq	%r12, %rdi
	call	strchr@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1954
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1955
.L1949:
	cmpb	$123, 0(%rbp)
	je	.L1947
.L2075:
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	testq	%rbx, %rbx
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	je	.L1952
	xorl	%eax, %eax
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	xorl	%ebp, %ebp
	movq	%rax, 24(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.L1951
	.p2align 4,,10
	.p2align 3
.L2090:
	cmpb	$32, 1(%rbx)
	jne	.L1962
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
.L1963:
	testq	%r15, %r15
	je	.L1971
	movb	$10, (%r15)
	leaq	1(%r15), %rbx
.L1951:
	cmpb	$0, (%rbx)
	je	.L1971
	movl	$10, %esi
	movq	%rbx, %rdi
	call	strchr@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L1960
	movb	$0, (%rax)
.L1960:
	movzbl	(%rbx), %eax
	cmpl	$107, %eax
	je	.L2090
.L1962:
	cmpl	$99, %eax
	jne	.L1965
	cmpb	$32, 1(%rbx)
	jne	.L1965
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
	jmp	.L1963
	.p2align 4,,10
	.p2align 3
.L1935:
	.cfi_restore 15
	leaq	.LC243(%rip), %rdi
	addl	$1, %ebp
	addq	$96, %r13
	call	puts@PLT
	cmpl	nfns(%rip), %ebp
	jl	.L1938
.L2073:
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
.L1922:
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L2091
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
.L1933:
	.cfi_def_cfa_offset 224
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC240(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1934
.L2088:
	.cfi_restore 6
	.cfi_restore 14
	leaq	.LC231(%rip), %rdi
	call	puts@PLT
	jmp	.L1922
.L1939:
	.cfi_offset 6, -48
	leaq	.LC259(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1973
	cmpl	$2, %r13d
	je	.L2084
	movq	16(%r12), %rdi
	call	bc_run
	movq	176(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1922
	.p2align 4,,10
	.p2align 3
.L1965:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$114, %eax
	jne	.L1967
	cmpb	$32, 1(%rbx)
	jne	.L1967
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
	jmp	.L1963
.L1967:
	movl	$2, %edx
	leaq	.LC257(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L2092
	movl	$2, %edx
	leaq	.LC240(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L2093
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L1963
	cmpb	$108, %al
	je	.L1963
	movq	%rbx, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1963
.L2086:
	movq	stderr(%rip), %rcx
	movl	$33, %edx
	movl	$1, %esi
	leaq	.LC247(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L2092:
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
	jmp	.L1963
.L1971:
	testq	%rbp, %rbp
	je	.L1952
	testq	%r12, %r12
	je	.L1952
	movq	16(%rsp), %r8
	testq	%r13, %r13
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orb	%dl, %al
	jne	.L1952
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.L1952
	movq	%rax, %r9
	movq	%rbp, %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	leaq	.LC258(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1922
.L2093:
	.cfi_restore_state
	leaq	2(%rbx), %rdi
	call	astr
	movq	%rax, 24(%rsp)
	jmp	.L1963
.L1941:
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1953
	testb	%r12b, %r12b
	je	.L1949
	cmpb	$123, %r12b
	je	.L1949
.L1994:
	movl	$3, %edx
	leaq	.LC245(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L2075
	leaq	.LC246(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1953
	jmp	.L2075
.L1973:
	leaq	.LC260(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L2094
	leaq	.LC266(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1984
	cmpl	$4, %r13d
	jle	.L2084
	movq	24(%r12), %rdi
	leaq	.LC261(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L2084
	movq	16(%r12), %rbx
	movq	32(%r12), %rbp
	movq	%rbx, %rdi
	call	load_pipeline
	movq	%rbp, %rdi
	call	aot_emit_all
	cmpl	$0, aot_use_kernels(%rip)
	je	.L1999
	leaq	.LC229(%rip), %r8
.L1985:
	movq	stderr(%rip), %rdi
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	xorl	%eax, %eax
	leaq	.LC267(%rip), %rsi
	call	fprintf@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1922
.L1947:
	.cfi_restore_state
	leaq	.LC249(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L2095
.L1957:
	leaq	.LC187(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1958
	leaq	.LC252(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1958
	leaq	.LC253(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1958
	leaq	.LC254(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1958
	leaq	.LC255(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1958
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L2096
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1922
.L2094:
	.cfi_restore_state
	cmpl	$4, %r13d
	jle	.L2084
	movq	24(%r12), %rdi
	leaq	.LC261(%rip), %rsi
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	call	strcmp@PLT
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L1924
	movq	16(%r12), %rdi
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	$12, %ecx
	movl	%r15d, %eax
	leaq	96(%rsp), %rdi
	rep stosl
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1975
.L1977:
	movq	8(%rbp), %rdi
	leaq	.LC86(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r15d
	addq	$96, %rbp
.L1975:
	cmpl	%r13d, %r15d
	jl	.L1977
	testq	%rbx, %rbx
	je	.L2097
	movl	88(%rbx), %edx
	movq	80(%rbx), %rsi
	leaq	96(%rsp), %rdi
	call	compile_stmts
	movl	108(%rsp), %edx
	cmpl	%edx, 104(%rsp)
	jl	.L1979
	testl	%edx, %edx
	leal	(%rdx,%rdx), %eax
	movl	$256, %edx
	movq	96(%rsp), %rdi
	cmove	%edx, %eax
	movslq	%eax, %rsi
	movl	%eax, 108(%rsp)
	call	realloc@PLT
	movq	%rax, 96(%rsp)
.L1979:
	movslq	104(%rsp), %rax
	leaq	.LC185(%rip), %rsi
	leal	1(%rax), %edx
	movl	%edx, 104(%rsp)
	movq	96(%rsp), %rdx
	movb	$0, (%rdx,%rax)
	movq	32(%r12), %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L2098
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	xorl	%ebx, %ebx
	leaq	.LC264(%rip), %rdi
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
	jmp	.L1982
.L1983:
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
.L1982:
	cmpl	%ebx, 120(%rsp)
	jg	.L1983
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
	leaq	.LC265(%rip), %rsi
	call	fprintf@PLT
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1922
.L2096:
	.cfi_offset 6, -48
	movq	stdout(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1922
.L2095:
	.cfi_restore_state
	leaq	.LC250(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1957
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	leaq	.LC251(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1984:
	.cfi_restore_state
	leaq	.LC268(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1986
	leaq	.LC269(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1986
	leaq	.LC270(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1988
	leaq	.LC271(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1988
	cmpb	$45, (%rbx)
	je	.L2084
	movq	%rbx, %rdi
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1990
.L1992:
	movq	8(%rbp), %rdi
	leaq	.LC86(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r12d
	addq	$96, %rbp
.L1990:
	cmpl	%r12d, %r13d
	jg	.L1992
	testq	%rbx, %rbx
	je	.L2099
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1922
.L1986:
	.cfi_restore_state
	cmpl	$4, %r13d
	jle	.L2084
	movq	24(%r12), %rdi
	leaq	.LC261(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L2084
	movq	32(%r12), %rsi
	movq	16(%r12), %rdi
	call	aot_build
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1922
.L1999:
	.cfi_restore_state
	leaq	.LC139(%rip), %r8
	jmp	.L1985
.L1988:
	cmpl	$2, %r13d
	je	.L2084
	movq	16(%r12), %rdi
	call	load_pipeline
	leaq	.LC272(%rip), %rdi
	call	puts@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1922
.L2089:
	.cfi_restore_state
	cmpb	$123, 0(%rbp)
	je	.L1947
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1952:
	movq	stderr(%rip), %rcx
	movl	$15, %edx
	movl	$1, %esi
	leaq	.LC248(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1955:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L2086
.L2087:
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
.L1924:
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	usage
.L2084:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	jmp	.L1924
.L2091:
	.cfi_restore 6
	.cfi_restore 15
	movq	%rbp, 176(%rsp)
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L1958:
	.cfi_restore 14
	.cfi_restore 15
	movq	stderr(%rip), %rcx
	movl	$25, %edx
	leaq	.LC256(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L2099:
	.cfi_restore_state
	leaq	.LC87(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L2098:
	.cfi_restore 14
	leaq	.LC263(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L2097:
	.cfi_restore_state
	leaq	.LC262(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	die
	.cfi_endproc
.LFE110:
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.type	CSWTCH.368, @object
	.size	CSWTCH.368, 4
CSWTCH.368:
	.byte	5
	.byte	3
	.byte	6
	.byte	4
	.section	.rodata.str1.1
.LC273:
	.string	"rdi"
.LC274:
	.string	"rsi"
.LC275:
	.string	"rdx"
.LC276:
	.string	"rcx"
.LC277:
	.string	"r8"
.LC278:
	.string	"r9"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	reg.0, @object
	.size	reg.0, 48
reg.0:
	.quad	.LC273
	.quad	.LC274
	.quad	.LC275
	.quad	.LC276
	.quad	.LC277
	.quad	.LC278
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
	.quad	.LC140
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
.LC165:
	.long	0
	.long	-1074790400
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
