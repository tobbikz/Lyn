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
.LFB88:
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
.LFE88:
	.size	is_prose_line, .-is_prose_line
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC4:
	.string	"lyn 1.5.0-wave2\n  lyn <file> | --check | --fmt | harness <in> | --compile | --vm | --version\n"
	.text
	.p2align 4
	.type	usage, @function
usage:
.LFB90:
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
.LFE90:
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
.LFB84:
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
.LFE84:
	.size	read_file, .-read_file
	.section	.rodata.str1.1
.LC10:
	.string	"check: bin Int"
.LC11:
	.string	"print"
.LC12:
	.string	"wire_out"
	.section	.rodata.str1.8
	.align 8
.LC13:
	.string	"E311: print/wire_out needs / io"
	.section	.rodata.str1.1
.LC14:
	.string	"read_file"
.LC15:
	.string	"write_file"
.LC16:
	.string	"E311: fs op needs / fs"
.LC17:
	.string	"http_get"
.LC18:
	.string	"E311: http_get needs / net"
.LC19:
	.string	"str_concat"
.LC20:
	.string	"str_len"
.LC21:
	.string	"abs"
.LC22:
	.string	"list_sum"
.LC23:
	.string	"list_rev"
	.text
	.p2align 4
	.type	check_expr, @function
check_expr:
.LFB62:
	.cfi_startproc
	cmpl	$8, (%rdi)
	ja	.L201
	subq	$40, %rsp
	.cfi_def_cfa_offset 48
	movl	(%rdi), %eax
	leaq	.L126(%rip), %rdx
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
.L126:
	.long	.L134-.L126
	.long	.L133-.L126
	.long	.L132-.L126
	.long	.L131-.L126
	.long	.L130-.L126
	.long	.L129-.L126
	.long	.L128-.L126
	.long	.L127-.L126
	.long	.L205-.L126
	.text
	.p2align 4,,10
	.p2align 3
.L129:
	movq	48(%rdi), %rdi
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	call	check_expr
.L205:
	movl	$3, 4(%rbx)
	movl	$3, %eax
.L123:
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
.L127:
	.cfi_restore_state
	movl	80(%rdi), %ecx
	xorl	%edx, %edx
	testl	%ecx, %ecx
	jle	.L137
.L136:
	movq	72(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 80(%rbx)
	jg	.L136
.L137:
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
.L134:
	.cfi_restore_state
	movl	$1, 4(%rdi)
.L140:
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
.L131:
	.cfi_restore_state
	movl	40(%rdi), %eax
	movq	%r14, 32(%rsp)
	xorl	%edx, %edx
	testl	%eax, %eax
	.cfi_offset 14, -16
	jle	.L139
.L138:
	movq	32(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 40(%rbx)
	jg	.L138
.L139:
	movq	24(%rbx), %r14
	leaq	.LC11(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L146
	leaq	.LC12(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L146
	leaq	.LC14(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L149
	leaq	.LC15(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L149
	leaq	.LC17(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L152
	testq	%rbp, %rbp
	je	.L151
	cmpb	$0, 42(%rbp)
	je	.L206
	.p2align 4
	.p2align 3
.L151:
	movl	$2, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L141
	.p2align 4,,10
	.p2align 3
.L130:
	movq	48(%rdi), %rdi
	movq	%r14, 32(%rsp)
	.cfi_offset 14, -16
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	movl	%eax, %r14d
	call	check_expr
	cmpl	$1, %r14d
	je	.L156
	cmpl	$6, %r14d
	jne	.L143
.L156:
	cmpl	$1, %eax
	je	.L145
	cmpl	$6, %eax
	je	.L145
.L143:
	leaq	.LC10(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L128:
	.cfi_restore 14
	movl	$0, 4(%rdi)
	movq	16(%rsp), %rbx
	xorl	%eax, %eax
	movq	24(%rsp), %rbp
	addq	$40, %rsp
	.cfi_remember_state
	.cfi_restore 3
	.cfi_restore 6
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L133:
	.cfi_restore_state
	movl	$2, 4(%rdi)
.L141:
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
.L132:
	.cfi_restore_state
	movl	$6, 4(%rdi)
.L124:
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
.L145:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	movl	$1, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L140
	.p2align 4,,10
	.p2align 3
.L146:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L148
	cmpb	$0, 40(%rbp)
	je	.L207
.L148:
	movq	%r14, %rdi
	leaq	.LC12(%rip), %rsi
	call	strcmp@PLT
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	addl	%eax, %eax
	movl	%eax, 4(%rbx)
	jmp	.L123
	.p2align 4,,10
	.p2align 3
.L149:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L151
	cmpb	$0, 41(%rbp)
	jne	.L151
	leaq	.LC16(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L152:
	leaq	.LC19(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L151
	leaq	.LC20(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L145
	leaq	.LC21(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L145
	leaq	.LC22(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L145
	leaq	.LC23(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L204
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L153
	movq	24(%rbx), %rdi
	call	find_fn
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	36(%rax), %eax
	movl	%eax, 4(%rbx)
	jmp	.L123
.L204:
	.cfi_restore_state
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L137
.L153:
	.cfi_restore_state
	movl	$6, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L124
.L206:
	.cfi_restore_state
	leaq	.LC18(%rip), %rdi
	call	die
.L201:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 14
	movl	$6, %eax
	ret
.L207:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	leaq	.LC13(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE62:
	.size	check_expr, .-check_expr
	.p2align 4
	.type	check_stmts, @function
check_stmts:
.LFB63:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L240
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
.L218:
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L210
	movq	%r12, %rsi
	call	check_expr
.L210:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L211
	movq	%r12, %rsi
	call	check_expr
.L211:
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L212
	movq	%r12, %rsi
	call	check_expr
.L212:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L213
	movl	40(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L213:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L214
	movl	56(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L214:
	movq	64(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L215
	movl	72(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L215:
	movl	104(%rbx), %eax
	testl	%eax, %eax
	jle	.L216
	xorl	%ebp, %ebp
.L217:
	movq	96(%rbx), %rax
	movq	%r12, %rdx
	movl	(%rax,%rbp,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	addq	$1, %rbp
	call	check_stmts
	cmpl	%ebp, 104(%rbx)
	jg	.L217
.L216:
	subq	$-128, %rbx
	cmpq	%r13, %rbx
	jne	.L218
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
.L240:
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
	je	.L244
.L251:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L244:
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	.L251
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movq	%rdi, %rsi
	movq	%rax, %rdi
	movl	%edx, 12(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L254
	xorl	%eax, %eax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L254:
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
.LC24:
	.string	"."
.LC25:
	.string	"LYN_ROOT"
.LC26:
	.string	"HOME"
	.text
	.p2align 4
	.type	lyn_root, @function
lyn_root:
.LFB57:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	leaq	.LC25(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L256
	cmpb	$0, (%rax)
	jne	.L255
.L256:
	leaq	.LC26(%rip), %rdi
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	call	getenv@PLT
	testq	%rax, %rax
	je	.L259
	leaq	.LC26(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	14(%rax), %rdi
.L258:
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
.L255:
	.cfi_def_cfa_offset 32
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L259:
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	movl	$15, %edi
	leaq	.LC24(%rip), %rbp
	jmp	.L258
	.cfi_endproc
.LFE57:
	.size	lyn_root, .-lyn_root
	.section	.rodata.str1.1
.LC27:
	.string	"open"
.LC28:
	.string	"bad bc"
.LC29:
	.string	"%lld\n"
.LC30:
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
	leaq	.LC8(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L302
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
	jne	.L303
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
	je	.L267
	xorl	%ebp, %ebp
	leaq	44(%rsp), %r14
	.p2align 4
	.p2align 3
.L268:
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
	jb	.L268
.L267:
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
	jnb	.L264
	movq	%r15, 10352(%rsp)
	xorl	%r14d, %r14d
	leaq	.L272(%rip), %rbp
	.cfi_offset 15, -16
	.p2align 4
	.p2align 3
.L285:
	movzbl	(%rbx), %edx
	leaq	1(%rbx), %r15
	cmpb	$8, %dl
	ja	.L270
	movzbl	%dl, %eax
	movslq	0(%rbp,%rax,4), %rax
	addq	%rbp, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L272:
	.long	.L301-.L272
	.long	.L287-.L272
	.long	.L288-.L272
	.long	.L274-.L272
	.long	.L274-.L272
	.long	.L274-.L272
	.long	.L274-.L272
	.long	.L273-.L272
	.long	.L271-.L272
	.text
	.p2align 4,,10
	.p2align 3
.L274:
	leal	-1(%r14), %esi
	subl	$2, %r14d
	movslq	%esi, %rax
	movslq	%r14d, %r14
	leaq	(%rax,%rax,4), %rax
	movq	56(%rsp,%rax,8), %rcx
	leaq	(%r14,%r14,4), %rax
	movq	56(%rsp,%rax,8), %rax
	cmpb	$3, %dl
	je	.L304
	cmpb	$4, %dl
	jne	.L305
	subq	%rcx, %rax
	movq	%rax, %rcx
.L279:
	leaq	(%r14,%r14,4), %rax
	pxor	%xmm0, %xmm0
	movq	%r15, %rbx
	movl	%esi, %r14d
	movl	$1, 48(%rsp,%rax,8)
	movq	%rcx, 56(%rsp,%rax,8)
	movl	$0, 80(%rsp,%rax,8)
	movups	%xmm0, 64(%rsp,%rax,8)
	cmpq	%r13, %rbx
	jb	.L285
	.p2align 4
	.p2align 3
.L301:
	movq	10352(%rsp), %r15
	.cfi_restore 15
.L264:
	movq	10296(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L306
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
.L271:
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
.L277:
	cmpq	%r13, %rbx
	jb	.L285
	jmp	.L301
	.p2align 4,,10
	.p2align 3
.L273:
	subl	$1, %r14d
	movslq	%r14d, %rax
	leaq	(%rax,%rax,4), %rdx
	imulq	$40, %rax, %rax
	cmpl	$2, 48(%rsp,%rdx,8)
	je	.L307
	movq	56(%rsp,%rax), %rsi
	leaq	.LC29(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L284:
	movq	%r15, %rbx
	jmp	.L277
.L288:
	xorl	%eax, %eax
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L275:
	movzbl	1(%rbx,%rax), %edx
	leal	0(,%rax,8), %ecx
	addq	$1, %rax
	salq	%cl, %rdx
	orq	%rdx, %rsi
	cmpq	$8, %rax
	jne	.L275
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
	jmp	.L277
.L287:
	xorl	%eax, %eax
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L276:
	movzbl	1(%rbx,%rax), %edx
	leal	0(,%rax,8), %ecx
	addq	$1, %rax
	salq	%cl, %rdx
	orq	%rdx, %rsi
	cmpq	$8, %rax
	jne	.L276
	movslq	%r14d, %rax
	pxor	%xmm0, %xmm0
	addq	$9, %rbx
	addl	$1, %r14d
	leaq	(%rax,%rax,4), %rax
	movl	$1, 48(%rsp,%rax,8)
	movq	%rsi, 56(%rsp,%rax,8)
	movl	$0, 80(%rsp,%rax,8)
	movups	%xmm0, 64(%rsp,%rax,8)
	jmp	.L277
.L305:
	cmpb	$5, %dl
	je	.L308
	testq	%rcx, %rcx
	je	.L279
	cqto
	idivq	%rcx
	movq	%rax, %rcx
	jmp	.L279
.L308:
	imulq	%rax, %rcx
	jmp	.L279
.L304:
	addq	%rax, %rcx
	jmp	.L279
.L307:
	movq	64(%rsp,%rax), %rdi
	call	puts@PLT
	jmp	.L284
.L270:
	movzbl	%dl, %esi
	leaq	.LC30(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L302:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC27(%rip), %rdi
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
.L306:
	.cfi_restore 15
	movq	%r15, 10352(%rsp)
	.cfi_remember_state
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L303:
	.cfi_restore_state
	leaq	.LC28(%rip), %rdi
	xorl	%eax, %eax
	movq	%r15, 10352(%rsp)
	.cfi_offset 15, -16
	call	die
	.cfi_endproc
.LFE83:
	.size	bc_run, .-bc_run
	.section	.rodata.str1.1
.LC31:
	.string	"line %d: unterminated string"
.LC32:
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
	jnb	.L410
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
	jmp	.L311
	.p2align 4,,10
	.p2align 3
.L469:
	movl	$8388627, %edx
	movsbl	%cl, %ebx
	btq	%rax, %rdx
	jnc	.L315
	movq	%r13, src_i(%rip)
	movq	%r13, %rbp
	cmpb	$10, %cl
	je	.L468
.L312:
	cmpq	%r14, %rbp
	jnb	.L459
.L311:
	leaq	(%r15,%rbp), %r12
	leaq	1(%rbp), %r13
	movzbl	(%r12), %ecx
	leal	-9(%rcx), %eax
	cmpb	$23, %al
	jbe	.L469
	movzbl	%cl, %ebx
	cmpb	$47, %cl
	jne	.L315
	cmpq	%r14, %r13
	jnb	.L315
	cmpb	$47, (%r15,%r13)
	je	.L470
.L315:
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
	jne	.L471
	testw	$2048, %di
	jne	.L472
	cmpl	$34, %ebx
	je	.L473
	cmpl	$58, %ebx
	je	.L474
	cmpl	$61, %ebx
	je	.L475
	cmpl	$33, %ebx
	je	.L476
	cmpl	$60, %ebx
	je	.L477
	cmpl	$62, %ebx
	je	.L478
	cmpl	$45, %ebx
	jne	.L380
	cmpq	%r14, %r13
	jnb	.L381
	cmpb	$62, (%r15,%r13)
	je	.L382
.L381:
	movl	$31, %eax
	jmp	.L371
	.p2align 4,,10
	.p2align 3
.L471:
	movl	12(%rsp), %r11d
	movq	%r13, %rax
	xorl	%ebx, %ebx
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L322:
	cmpq	%r14, %rax
	jnb	.L479
.L325:
	movzbl	(%r15,%rax), %edi
	movq	%rdi, %rcx
	testb	$8, (%r9,%rdi,2)
	jne	.L329
	cmpb	$95, %dil
	jne	.L465
	addq	$1, %rax
	movl	%edx, %r10d
	cmpq	%r14, %rax
	jb	.L325
.L479:
	testb	$8, -2(%r9)
	jne	.L322
.L465:
	testb	%bl, %bl
	je	.L331
	movl	%r11d, line_no(%rip)
.L331:
	testb	%r10b, %r10b
	je	.L328
	movq	%rax, src_i(%rip)
	movq	%rax, %r13
.L328:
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
	jb	.L311
.L459:
	movq	72(%rsp), %rbx
	.cfi_restore 3
	movq	88(%rsp), %r12
	.cfi_restore 12
	movq	96(%rsp), %r13
	.cfi_restore 13
	movq	112(%rsp), %r15
	.cfi_restore 15
.L310:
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
.L329:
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
	jmp	.L322
	.p2align 4,,10
	.p2align 3
.L474:
	cmpq	%r14, %r13
	jnb	.L367
	cmpb	$61, (%r15,%r13)
	je	.L480
.L367:
	movl	$11, %eax
.L371:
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
	jmp	.L312
	.p2align 4,,10
	.p2align 3
.L475:
	cmpq	%r14, %r13
	jnb	.L369
	cmpb	$61, (%r15,%r13)
	je	.L370
.L409:
	movl	$27, %eax
	jmp	.L371
	.p2align 4,,10
	.p2align 3
.L472:
	subl	$48, %ebx
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	movq	%r13, %rbp
	movslq	%ebx, %rbx
	jmp	.L335
	.p2align 4,,10
	.p2align 3
.L482:
	subl	$48, %ebx
	movl	$1, %edx
	movslq	%ebx, %rbx
.L337:
	addq	%rdi, %rbx
.L335:
	cmpq	%r14, %rbp
	jnb	.L481
	movzbl	(%r15,%rbp), %edi
	movq	%rdi, %rax
	testb	$8, 1(%r9,%rdi,2)
	je	.L467
	leaq	(%rbx,%rbx,4), %rdi
	addq	$1, %rbp
	movzbl	%al, %ebx
	addq	%rdi, %rdi
	cmpb	$10, %al
	jne	.L482
	addl	$1, %ecx
	movl	$1, %esi
	movl	$1, %edx
	movq	$-38, %rbx
	jmp	.L337
	.p2align 4,,10
	.p2align 3
.L467:
	testb	%sil, %sil
	je	.L340
	movl	%ecx, line_no(%rip)
.L340:
	testb	%dl, %dl
	je	.L483
	movq	%rbp, src_i(%rip)
.L342:
	movl	$2, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rbx, 48(%rsp)
.L460:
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
	jmp	.L312
	.p2align 4,,10
	.p2align 3
.L468:
	addl	$1, 12(%rsp)
	movl	12(%rsp), %eax
	movl	%eax, line_no(%rip)
	jmp	.L312
	.p2align 4,,10
	.p2align 3
.L473:
	cmpq	%r14, %r13
	jnb	.L349
	movl	12(%rsp), %esi
	movq	%r13, %rbx
	movl	$1, %edi
	jmp	.L348
	.p2align 4,,10
	.p2align 3
.L350:
	cmpb	$10, %al
	leal	1(%rsi), %ecx
	movq	%rbp, %rbx
	cmove	%ecx, %esi
	cmove	%edi, %edx
.L353:
	cmpq	%r14, %rbx
	jnb	.L484
.L348:
	leaq	(%r15,%rbx), %rcx
	leaq	1(%rbx), %rbp
	movzbl	(%rcx), %eax
	cmpb	$34, %al
	je	.L485
	cmpb	$92, %al
	jne	.L350
	cmpq	%r14, %rbp
	jnb	.L486
	addq	$2, %rbx
	cmpb	$10, (%r15,%rbp)
	jne	.L353
	addl	$1, %esi
	movl	$1, %edx
	cmpq	%r14, %rbx
	jb	.L348
.L484:
	testb	%dl, %dl
	je	.L359
	movl	%esi, line_no(%rip)
.L359:
	movq	%rbx, src_i(%rip)
.L349:
	movl	12(%rsp), %esi
	leaq	.LC31(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L485:
	testb	%dl, %dl
	je	.L356
	movl	%esi, line_no(%rip)
.L356:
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
	je	.L487
.L358:
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	aalloc
	movq	%rax, %r9
	movzbl	0(%r13), %eax
	testb	%al, %al
	je	.L418
	movl	$1, %edx
	xorl	%edi, %edi
	movl	$9, %r11d
	jmp	.L365
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L361:
	movb	%al, -1(%r9,%rdx)
	movzbl	(%rsi), %eax
	movq	%rcx, %rdi
	testb	%al, %al
	je	.L488
.L421:
	addq	$1, %rdx
.L365:
	leaq	1(%rdi), %rcx
	leaq	0(%r13,%rcx), %rsi
	cmpb	$92, %al
	jne	.L361
	movzbl	(%rsi), %r10d
	testb	%r10b, %r10b
	je	.L361
	movl	$10, %eax
	cmpb	$110, %r10b
	je	.L364
	cmpb	$116, %r10b
	movl	%r10d, %eax
	cmove	%r11d, %eax
.L364:
	addq	$2, %rdi
	movb	%al, -1(%r9,%rdx)
	leaq	0(%r13,%rdi), %rsi
	movzbl	(%rsi), %eax
	testb	%al, %al
	jne	.L421
	.p2align 4
	.p2align 3
.L488:
	addq	%r9, %rdx
.L360:
	movb	$0, (%rdx)
	movl	$3, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L460
.L369:
	subl	$33, %ecx
	cmpb	$93, %cl
	ja	.L384
	leaq	.L386(%rip), %rsi
	movzbl	%cl, %ecx
	movslq	(%rsi,%rcx,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L386:
	.long	.L373-.L386
	.long	.L384-.L386
	.long	.L407-.L386
	.long	.L384-.L386
	.long	.L406-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L405-.L386
	.long	.L404-.L386
	.long	.L403-.L386
	.long	.L402-.L386
	.long	.L401-.L386
	.long	.L381-.L386
	.long	.L399-.L386
	.long	.L398-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L367-.L386
	.long	.L396-.L386
	.long	.L375-.L386
	.long	.L409-.L386
	.long	.L378-.L386
	.long	.L392-.L386
	.long	.L391-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L390-.L386
	.long	.L384-.L386
	.long	.L389-.L386
	.long	.L388-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L384-.L386
	.long	.L422-.L386
	.long	.L384-.L386
	.long	.L387-.L386
	.long	.L385-.L386
	.text
	.p2align 4,,10
	.p2align 3
.L476:
	cmpq	%r14, %r13
	jnb	.L369
	cmpb	$61, (%r15,%r13)
	je	.L489
.L373:
	movl	$34, %eax
	jmp	.L371
	.p2align 4,,10
	.p2align 3
.L477:
	cmpq	%r14, %r13
	jnb	.L375
	cmpb	$61, (%r15,%r13)
	je	.L376
.L375:
	movl	$21, %eax
	jmp	.L371
.L478:
	cmpq	%r14, %r13
	jnb	.L378
	cmpb	$61, (%r15,%r13)
	je	.L379
.L378:
	movl	$20, %eax
	jmp	.L371
.L401:
	movl	$10, %eax
	jmp	.L371
.L398:
	movl	$33, %eax
	jmp	.L371
.L399:
	movl	$13, %eax
	jmp	.L371
.L402:
	movl	$30, %eax
	jmp	.L371
.L403:
	movl	$32, %eax
	jmp	.L371
.L406:
	movl	$18, %eax
	jmp	.L371
.L407:
	movl	$15, %eax
	jmp	.L371
.L396:
	movl	$12, %eax
	jmp	.L371
.L392:
	movl	$16, %eax
	jmp	.L371
.L385:
	movl	$19, %eax
	jmp	.L371
.L387:
	movl	$7, %eax
	jmp	.L371
.L388:
	movl	$17, %eax
	jmp	.L371
.L389:
	movl	$9, %eax
	jmp	.L371
.L390:
	movl	$8, %eax
	jmp	.L371
.L391:
	movl	$14, %eax
	jmp	.L371
.L489:
	addq	$2, %rbp
	movl	$24, 32(%rsp)
	movq	%rbp, src_i(%rip)
	.p2align 4
	.p2align 3
.L461:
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
	jmp	.L312
.L376:
	addq	$2, %rbp
	movl	$25, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L461
.L379:
	addq	$2, %rbp
	movl	$26, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L461
.L483:
	movq	%r13, %rbp
	jmp	.L342
.L382:
	addq	$2, %rbp
	movl	$29, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L461
.L380:
	cmpl	$38, %ebx
	jne	.L383
	cmpq	%r14, %r13
	jnb	.L384
	cmpb	$38, (%r15,%r13)
	je	.L490
.L384:
	movl	12(%rsp), %esi
	movl	%ebx, %edx
	leaq	.LC32(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L383:
	cmpl	$124, %ebx
	jne	.L369
	cmpq	%r14, %r13
	jnb	.L384
	cmpb	$124, (%r15,%r13)
	jne	.L384
	addq	$2, %rbp
	movl	$36, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L461
.L470:
	movq	src_i(%rip), %rcx
	cmpq	%r14, %rcx
	jnb	.L459
	movq	%rcx, %rax
	xorl	%edx, %edx
	jmp	.L318
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L320:
	addq	$1, %rax
	movl	$1, %edx
	cmpq	%rax, %r14
	je	.L491
	movq	%rax, %rbp
.L318:
	cmpb	$10, (%r15,%rax)
	jne	.L320
	testb	%dl, %dl
	je	.L423
	movq	%rbp, src_i(%rip)
	jmp	.L312
.L487:
	addl	$1, line_no(%rip)
	jmp	.L358
.L481:
	testb	$8, -1(%r9)
	je	.L467
	leaq	(%rbx,%rbx,4), %rdi
	movq	$-49, %rbx
	addq	%rdi, %rdi
	jmp	.L337
.L480:
	addq	$2, %rbp
	movl	$28, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L461
.L370:
	addq	$2, %rbp
	movl	$23, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L461
.L490:
	addq	$2, %rbp
	movl	$35, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L461
.L423:
	movq	%rcx, %rbp
	jmp	.L312
.L418:
	movq	%r9, %rdx
	jmp	.L360
.L491:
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
	jmp	.L310
.L405:
	.cfi_restore_state
	movl	$4, %eax
	jmp	.L371
.L422:
	movl	$6, %eax
	jmp	.L371
.L486:
	testb	%dl, %dl
	je	.L352
	movl	%esi, line_no(%rip)
.L352:
	movq	%rbp, src_i(%rip)
	jmp	.L349
.L404:
	movl	$5, %eax
	jmp	.L371
.L410:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movl	$1, 12(%rsp)
	jmp	.L310
	.cfi_endproc
.LFE33:
	.size	lex_all, .-lex_all
	.section	.rodata.str1.1
.LC33:
	.string	""
	.section	.rodata.str1.8
	.align 8
.LC34:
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
	je	.L542
	cmpl	$1, %ebp
	je	.L543
	cmpl	$4, %ebp
	je	.L544
	movq	%r13, 32(%rsp)
	.cfi_offset 13, -32
	movq	24(%rsi), %r13
	cmpl	$3, %ebp
	je	.L545
	testq	%r13, %r13
	leaq	.LC33(%rip), %rax
	movq	%r14, 40(%rsp)
	cmove	%rax, %r13
	.cfi_offset 14, -24
.L524:
	movq	%r13, %rdx
	movl	%ebp, %esi
	xorl	%eax, %eax
	movq	%r15, 48(%rsp)
	leaq	.LC34(%rip), %rdi
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L542:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	%r13, 32(%rsp)
	movq	(%rdi), %rdi
	cmpl	%eax, %edx
	.cfi_offset 13, -32
	jge	.L546
.L494:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$1, (%rdi,%rdx)
	movq	8(%r12), %r12
	jmp	.L498
	.p2align 4,,10
	.p2align 3
.L547:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L497:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L496:
	leal	1(%rdx), %eax
	addl	$8, %ebp
	movl	%eax, 8(%rbx)
	movb	%r13b, (%rdi,%rdx)
	cmpl	$64, %ebp
	je	.L541
.L498:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%r12, %r13
	movl	%ebp, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r13
	cmpl	%eax, %edx
	jl	.L496
	testl	%eax, %eax
	jne	.L547
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L497
	.p2align 4,,10
	.p2align 3
.L545:
	leaq	.LC11(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L517
	movq	%r14, 40(%rsp)
	.cfi_offset 14, -24
	movl	40(%r12), %r14d
	cmpl	$1, %r14d
	je	.L548
	leaq	.LC19(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L524
	cmpl	$2, %r14d
	jne	.L524
	movq	40(%rsp), %r14
	.cfi_restore 14
.L526:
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
	jl	.L522
	testl	%eax, %eax
	je	.L535
	addl	%eax, %eax
	movslq	%eax, %rsi
.L523:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L522:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$8, (%rdi,%rdx)
.L541:
	movq	32(%rsp), %r13
	.cfi_restore 13
.L492:
	movq	8(%rsp), %rbx
	movq	16(%rsp), %rbp
	movq	24(%rsp), %r12
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L546:
	.cfi_def_cfa_offset 64
	.cfi_offset 13, -32
	testl	%eax, %eax
	je	.L527
	addl	%eax, %eax
	movslq	%eax, %rsi
.L495:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
	jmp	.L494
	.p2align 4,,10
	.p2align 3
.L544:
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
	ja	.L513
	movzbl	%al, %eax
	leaq	CSWTCH.256(%rip), %rdx
	movzbl	(%rdx,%rax), %ebp
.L513:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L514
	testl	%eax, %eax
	jne	.L549
	movl	$256, %esi
	movl	$256, %eax
.L515:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L514:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	%bpl, (%rdi,%rdx)
	jmp	.L492
	.p2align 4,,10
	.p2align 3
.L543:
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
	jl	.L501
	testl	%eax, %eax
	jne	.L550
	movl	$256, %esi
	movl	$256, %eax
.L502:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L501:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$2, (%rdi,%rdx)
	movl	24(%rbx), %eax
	movq	16(%r12), %r12
	movq	16(%rbx), %r14
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L503
	movl	%eax, %r13d
	xorl	%ebp, %ebp
	jmp	.L506
	.p2align 4,,10
	.p2align 3
.L504:
	addq	$1, %rbp
	cmpq	%rbp, %r13
	je	.L503
.L506:
	movq	(%r14,%rbp,8), %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L504
	movslq	%ebp, %rbp
.L505:
	xorl	%r12d, %r12d
	jmp	.L511
	.p2align 4,,10
	.p2align 3
.L552:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L510:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L509:
	leal	1(%rdx), %eax
	addl	$8, %r12d
	movl	%eax, 8(%rbx)
	movb	%r13b, (%rdi,%rdx)
	cmpl	$64, %r12d
	je	.L551
.L511:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%rbp, %r13
	movl	%r12d, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r13
	cmpl	%eax, %edx
	jl	.L509
	testl	%eax, %eax
	jne	.L552
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L510
	.p2align 4,,10
	.p2align 3
.L551:
	movq	32(%rsp), %r13
	.cfi_restore 13
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L492
	.p2align 4,,10
	.p2align 3
.L535:
	.cfi_offset 13, -32
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L523
	.p2align 4,,10
	.p2align 3
.L527:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L495
	.p2align 4,,10
	.p2align 3
.L517:
	leaq	.LC19(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L540
	cmpl	$2, 40(%r12)
	je	.L526
.L540:
	movq	%r14, 40(%rsp)
	.cfi_offset 14, -24
	jmp	.L524
	.p2align 4,,10
	.p2align 3
.L503:
	.cfi_offset 15, -16
	movl	28(%rbx), %eax
	cmpl	%eax, %r15d
	jl	.L507
	testl	%eax, %eax
	je	.L530
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$3, %rsi
.L508:
	movl	%eax, 28(%rbx)
	movq	%r14, %rdi
	call	realloc@PLT
	movl	24(%rbx), %r15d
	movq	%rax, 16(%rbx)
	movq	%rax, %r14
.L507:
	movslq	%r15d, %rbp
	leal	1(%r15), %r13d
	movq	%r12, (%r14,%rbp,8)
	movl	%r13d, 24(%rbx)
	jmp	.L505
	.p2align 4,,10
	.p2align 3
.L550:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L502
.L549:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L515
.L530:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	$256, %esi
	movl	$32, %eax
	jmp	.L508
.L548:
	.cfi_restore 15
	movq	32(%r12), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L519
	testl	%eax, %eax
	je	.L534
	addl	%eax, %eax
	movslq	%eax, %rsi
.L520:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L519:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$7, (%rdi,%rdx)
	movq	32(%rsp), %r13
	.cfi_remember_state
	.cfi_restore 13
	movq	40(%rsp), %r14
	.cfi_restore 14
	jmp	.L492
.L534:
	.cfi_restore_state
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L520
	.cfi_endproc
.LFE79:
	.size	compile_expr, .-compile_expr
	.section	.rodata.str1.1
.LC35:
	.string	"line %d: ident"
.LC36:
	.string	"Unit"
.LC37:
	.string	"Int"
.LC38:
	.string	"Str"
.LC39:
	.string	"Bool"
.LC40:
	.string	"Float"
.LC41:
	.string	"List"
.LC42:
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
	jne	.L596
	movq	8(%rax), %rbx
	leal	1(%r13), %eax
	movl	%eax, tp(%rip)
	movzbl	(%rbx), %r15d
	cmpl	$85, %r15d
	jne	.L556
	cmpb	$0, 1(%rbx)
	jne	.L556
.L558:
	xorl	%r12d, %r12d
.L553:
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
.L556:
	.cfi_restore_state
	leaq	.LC36(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L558
	cmpl	$73, %r15d
	jne	.L560
	cmpb	$0, 1(%rbx)
	je	.L553
.L560:
	leaq	.LC37(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L553
	cmpl	$83, %r15d
	jne	.L563
	cmpb	$0, 1(%rbx)
	je	.L564
.L563:
	leaq	.LC38(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L564
	cmpl	$66, %r15d
	jne	.L566
	cmpb	$0, 1(%rbx)
	je	.L567
.L566:
	leaq	.LC39(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L567
	cmpl	$70, %r15d
	jne	.L569
	cmpb	$0, 1(%rbx)
	jne	.L569
.L570:
	movl	$4, %r12d
	jmp	.L553
	.p2align 4,,10
	.p2align 3
.L569:
	leaq	.LC40(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L570
	cmpl	$76, %r15d
	jne	.L576
	cmpb	$0, 1(%rbx)
	je	.L572
.L576:
	leaq	.LC41(%rip), %rsi
	movq	%rbx, %rdi
	movl	$6, %r12d
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L553
.L572:
	cmpl	$8, 32(%r14,%rbp)
	je	.L597
.L573:
	movl	$5, %r12d
	jmp	.L553
	.p2align 4,,10
	.p2align 3
.L564:
	movl	$2, %r12d
	jmp	.L553
	.p2align 4,,10
	.p2align 3
.L567:
	movl	$3, %r12d
	jmp	.L553
.L597:
	addl	$2, %r13d
	movl	%r13d, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %r14
	movl	(%r14), %ecx
	cmpl	$9, %ecx
	jne	.L598
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L573
.L596:
	movl	24(%rax), %esi
	leaq	.LC35(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L598:
	movl	24(%r14), %esi
	movl	$9, %edx
	leaq	.LC42(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE45:
	.size	parse_ty, .-parse_ty
	.section	.rodata.str1.1
.LC45:
	.string	"true"
.LC47:
	.string	"false"
.LC49:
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
	je	.L600
	cmpl	$3, %ecx
	je	.L634
	leaq	.LC45(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L635
	leaq	.LC47(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L636
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	leaq	0(%rbp,%rdx), %rsi
	movl	(%rsi), %eax
	cmpl	$8, %eax
	je	.L637
	cmpl	$1, %eax
	je	.L638
	cmpl	$4, %eax
	je	.L639
	movl	24(%rsi), %esi
	leaq	.LC49(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L635:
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
.L599:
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
.L600:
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
	jmp	.L599
	.p2align 4,,10
	.p2align 3
.L634:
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
	jmp	.L599
	.p2align 4,,10
	.p2align 3
.L636:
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
	jmp	.L599
	.p2align 4,,10
	.p2align 3
.L637:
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
	je	.L640
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	movl	$32, %esi
	.cfi_offset 14, -24
	movl	$4, %r14d
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	xorl	%r15d, %r15d
.L607:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L613:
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
	je	.L641
	cmpl	$9, %edx
	jne	.L642
	leal	1(%r15), %edx
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	%rdx, %rbp
	salq	$3, %rdx
.L608:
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
	jmp	.L599
	.p2align 4,,10
	.p2align 3
.L638:
	movl	32(%rbp,%rdx), %eax
	leal	1(%rcx), %ebx
	movq	8(%rsi), %r12
	movl	%ebx, tp(%rip)
	cmpl	$13, %eax
	je	.L643
.L615:
	cmpl	$4, %eax
	je	.L644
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
	jmp	.L599
	.p2align 4,,10
	.p2align 3
.L639:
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
	jne	.L645
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L599
	.p2align 4,,10
	.p2align 3
.L640:
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L608
	.p2align 4,,10
	.p2align 3
.L643:
	movq	%r14, 40(%rsp)
	leaq	64(%rbp,%rdx), %r8
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L617:
	cmpl	$1, (%r8)
	jne	.L646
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
	je	.L617
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L615
	.p2align 4,,10
	.p2align 3
.L644:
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
	je	.L647
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	.cfi_offset 14, -24
	xorl	%r14d, %r14d
	movl	$32, %esi
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	movl	$4, %r15d
.L619:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L623:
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
	je	.L648
	cmpl	$5, %ecx
	jne	.L649
	leal	1(%r14), %ebp
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %rcx
	salq	$3, %rbp
.L620:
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
	jmp	.L599
	.p2align 4,,10
	.p2align 3
.L641:
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	1(%r15), %rax
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	movq	%rax, %r15
	cmpl	%eax, %r14d
	jg	.L613
	leal	(%r14,%r14), %esi
	movl	%esi, %r14d
	salq	$3, %rsi
	jmp	.L607
	.p2align 4,,10
	.p2align 3
.L648:
	leaq	1(%r14), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, %r14
	cmpl	%eax, %r15d
	jg	.L623
	leal	(%r15,%r15), %esi
	movl	%esi, %r15d
	salq	$3, %rsi
	jmp	.L619
.L647:
	.cfi_restore 14
	.cfi_restore 15
	xorl	%ebp, %ebp
	xorl	%ecx, %ecx
	xorl	%r12d, %r12d
	jmp	.L620
.L645:
	movl	24(%rbp), %esi
	movl	$5, %edx
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	leaq	.LC42(%rip), %rdi
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L646:
	movl	24(%r8), %esi
	leal	1(%rbx), %edx
	leaq	.LC35(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, tp(%rip)
	call	die
.L642:
	movl	24(%rax), %esi
	movl	%edx, %ecx
	leaq	.LC42(%rip), %rdi
	xorl	%eax, %eax
	movl	$9, %edx
	call	die
.L649:
	movl	24(%rax), %eax
	movl	$5, %edx
	leaq	.LC42(%rip), %rdi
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
	jmp	.L651
	.p2align 4,,10
	.p2align 3
.L657:
	cmpl	$33, %edx
	jne	.L656
	movl	$47, %r13d
.L652:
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
.L651:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$32, %edx
	jne	.L657
	movl	$42, %r13d
	jmp	.L652
	.p2align 4,,10
	.p2align 3
.L656:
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
	jmp	.L659
	.p2align 4,,10
	.p2align 3
.L665:
	cmpl	$31, %edx
	jne	.L664
	movl	$45, %r13d
.L660:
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
.L659:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$30, %edx
	jne	.L665
	movl	$43, %r13d
	jmp	.L660
	.p2align 4,,10
	.p2align 3
.L664:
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
	je	.L669
	cmpl	$24, %eax
	je	.L670
	cmpl	$21, %eax
	je	.L671
	cmpl	$20, %eax
	je	.L672
	cmpl	$25, %eax
	je	.L673
	movq	%rbp, %rbx
	movl	$71, %r12d
	cmpl	$26, %eax
	je	.L667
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
.L669:
	.cfi_restore_state
	movl	$61, %r12d
.L667:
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
.L671:
	.cfi_restore_state
	movl	$60, %r12d
	jmp	.L667
	.p2align 4,,10
	.p2align 3
.L670:
	movl	$33, %r12d
	jmp	.L667
	.p2align 4,,10
	.p2align 3
.L672:
	movl	$62, %r12d
	jmp	.L667
	.p2align 4,,10
	.p2align 3
.L673:
	movl	$76, %r12d
	jmp	.L667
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
	je	.L677
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L677:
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
	je	.L677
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
	je	.L683
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L683:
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
	je	.L683
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE52:
	.size	parse_or, .-parse_or
	.section	.rodata.str1.1
.LC51:
	.string	"unbound %s"
.LC52:
	.string	", "
.LC53:
	.string	"%lld"
.LC54:
	.string	"%s"
.LC55:
	.string	"]"
.LC56:
	.string	"clamp"
.LC57:
	.string	"speak_k_sum"
.LC58:
	.string	"speak_k_r_sum"
.LC59:
	.string	"speak_k_ok"
.LC60:
	.string	"speak_k_ping"
.LC61:
	.string	"speak_k_pong"
.LC62:
	.string	"speak_k_goal"
.LC63:
	.string	"speak_k_step"
.LC64:
	.string	"speak_r_I"
.LC65:
	.string	"speak_r_S"
.LC66:
	.string	"speak_r_U"
.LC67:
	.string	"speak_b_none"
.LC68:
	.string	"join3"
.LC69:
	.string	"read_file path"
.LC70:
	.string	"E_FS: open %s"
.LC71:
	.string	"wb"
.LC72:
	.string	"E_FS: write %s"
	.section	.rodata.str1.8
	.align 8
.LC73:
	.string	"E_NET: http_get not linked in this build"
	.align 8
.LC74:
	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
	.section	.rodata.str1.1
.LC75:
	.string	"eval: unknown %s"
	.text
	.p2align 4
	.type	eval_expr, @function
eval_expr:
.LFB73:
	.cfi_startproc
	subq	$664, %rsp
	.cfi_def_cfa_offset 672
	movq	%rbx, 616(%rsp)
	.cfi_offset 3, -56
	movq	%fs:40, %rbx
	movq	%rbx, 600(%rsp)
	movq	%rdi, %rbx
	cmpl	$8, (%rsi)
	ja	.L689
	movl	(%rsi), %eax
	leaq	.L691(%rip), %rdx
	movq	%rbp, 624(%rsp)
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L691:
	.long	.L698-.L691
	.long	.L697-.L691
	.long	.L696-.L691
	.long	.L695-.L691
	.long	.L694-.L691
	.long	.L693-.L691
	.long	.L832-.L691
	.long	.L692-.L691
	.long	.L690-.L691
	.text
	.p2align 4,,10
	.p2align 3
.L832:
	movq	624(%rsp), %rbp
	.cfi_restore 6
.L689:
	movl	$0, (%rbx)
	pxor	%xmm0, %xmm0
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L688:
	movq	600(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L845
	movq	%rbx, %rax
	movq	616(%rsp), %rbx
	addq	$664, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L690:
	.cfi_def_cfa_offset 672
	.cfi_offset 6, -48
	movslq	8(%rsi), %rax
.L840:
	movl	$3, (%rbx)
.L835:
	pxor	%xmm0, %xmm0
	movq	%rax, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$0, 32(%rbx)
	jmp	.L688
	.p2align 4,,10
	.p2align 3
.L698:
	.cfi_restore_state
	movl	$1, (%rbx)
	movq	8(%rsi), %rax
	jmp	.L835
	.p2align 4,,10
	.p2align 3
.L697:
	movq	16(%rsi), %rax
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L688
	.p2align 4,,10
	.p2align 3
.L696:
	.cfi_restore_state
	movl	env_n(%rip), %edx
	movq	%r15, 656(%rsp)
	.cfi_offset 15, -16
	movq	16(%rsi), %r15
	movq	%r14, 648(%rsp)
	testl	%edx, %edx
	.cfi_offset 14, -24
	jle	.L700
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
	jmp	.L702
	.p2align 4,,10
	.p2align 3
.L701:
	subq	$48, %rbp
	cmpq	%rbp, %r14
	je	.L700
.L702:
	movq	0(%rbp), %rdi
	movq	%r15, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L701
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
	jmp	.L688
	.p2align 4,,10
	.p2align 3
.L695:
	.cfi_offset 6, -48
	movq	24(%rsi), %rax
	movq	%r12, 632(%rsp)
	.cfi_offset 12, -40
	movq	32(%rsi), %r12
	leaq	.LC11(%rip), %rsi
	movq	%r15, 656(%rsp)
	movq	%rax, %rdi
	.cfi_offset 15, -16
	movq	%rax, %r15
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L846
	leaq	.LC19(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L847
	leaq	.LC20(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L848
	leaq	.LC21(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L849
	leaq	.LC56(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L850
	leaq	.LC22(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L851
	leaq	.LC23(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L852
	leaq	.LC57(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L853
	leaq	.LC58(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L854
	leaq	.LC59(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L855
	leaq	.LC60(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L856
	leaq	.LC61(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L857
	leaq	.LC62(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L858
	leaq	.LC63(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L859
	leaq	.LC64(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L860
	leaq	.LC65(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L861
	leaq	.LC66(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L862
	leaq	.LC67(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L863
	leaq	.LC68(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L864
	leaq	.LC14(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L865
	leaq	.LC15(%rip), %rsi
	movq	%r15, %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L866
	leaq	.LC17(%rip), %rsi
	movq	%r15, %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L867
	leaq	.LC12(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L868
	movl	40(%rbp), %eax
	movq	%r15, %rdi
	movl	%eax, 8(%rsp)
	call	find_fn
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L869
.L784:
	movslq	8(%rsp), %rcx
	imulq	$40, %rcx, %rdi
	movq	%rcx, 8(%rsp)
	movq	%rcx, %r15
	call	aalloc
	movq	%rax, 16(%rsp)
	testl	%r15d, %r15d
	jle	.L791
	movq	8(%rsp), %rcx
	movq	%r12, %rbp
	movq	%rax, %rdx
	leaq	48(%rsp), %r15
	leaq	(%r12,%rcx,8), %r14
.L792:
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
	cmpq	%r14, %rbp
	jne	.L792
.L791:
	movq	16(%rsp), %rdx
	movq	%r13, %rsi
	movq	%rbx, %rdi
	call	eval_fn
.L836:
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
	jmp	.L688
	.p2align 4,,10
	.p2align 3
.L693:
	.cfi_offset 6, -48
	movzbl	64(%rsi), %eax
	movq	48(%rsi), %rsi
	cmpb	$38, %al
	je	.L870
	cmpb	$124, %al
	je	.L871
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
	je	.L872
	movq	248(%rsp), %rcx
	xorl	%edx, %edx
	cmpl	$2, %eax
	je	.L729
.L727:
	movq	296(%rsp), %rdx
.L729:
	leal	-33(%rbp), %eax
	movl	$3, (%rbx)
	cmpb	$43, %al
	ja	.L731
	leaq	.L733(%rip), %rsi
	movzbl	%al, %eax
	movslq	(%rsi,%rax,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L733:
	.long	.L738-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L737-.L733
	.long	.L736-.L733
	.long	.L735-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L734-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L731-.L733
	.long	.L732-.L733
	.text
	.p2align 4,,10
	.p2align 3
.L692:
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
	jle	.L703
	movq	%r15, 656(%rsp)
	xorl	%edx, %edx
	.cfi_offset 15, -16
	leaq	48(%rsp), %r15
.L704:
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
	jg	.L704
	movq	656(%rsp), %r15
	.cfi_restore 15
.L703:
	movq	%r14, 24(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movl	$4, (%rbx)
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%ecx, 32(%rbx)
	jmp	.L688
	.p2align 4,,10
	.p2align 3
.L694:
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
	je	.L873
	cmpb	$45, %al
	je	.L874
	cmpb	$42, %al
	je	.L875
	testq	%rcx, %rcx
	je	.L706
	movq	%r14, %rax
	cqto
	idivq	%rcx
	movq	%rax, %rcx
.L706:
	movl	$1, (%rbx)
	movq	%rcx, 8(%rbx)
.L838:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L688
	.p2align 4,,10
	.p2align 3
.L731:
	.cfi_restore_state
	movq	$0, 8(%rbx)
	jmp	.L838
	.p2align 4,,10
	.p2align 3
.L872:
	xorl	%ecx, %ecx
	cmpl	$2, %eax
	jne	.L727
	movq	304(%rsp), %rsi
	movq	256(%rsp), %rdi
	movq	%rcx, 8(%rsp)
	call	strcmp@PLT
	cmpb	$61, %bpl
	movq	8(%rsp), %rcx
	je	.L876
	xorl	%edx, %edx
	cmpb	$33, %bpl
	jne	.L729
	movl	$3, (%rbx)
	testl	%eax, %eax
	setne	%al
	.p2align 4
	.p2align 3
.L842:
	movzbl	%al, %eax
	movq	%rax, 8(%rbx)
	jmp	.L838
	.p2align 4,,10
	.p2align 3
.L875:
	imulq	%r14, %rcx
	jmp	.L706
	.p2align 4,,10
	.p2align 3
.L849:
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
.L841:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L688
.L735:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	cmpq	%rcx, %rdx
	setl	%al
	jmp	.L842
.L736:
	cmpq	%rcx, %rdx
.L843:
	sete	%al
	jmp	.L842
.L737:
	cmpq	%rcx, %rdx
	setg	%al
	jmp	.L842
.L738:
	cmpq	%rcx, %rdx
	setne	%al
	jmp	.L842
.L732:
	cmpq	%rcx, %rdx
	setge	%al
	jmp	.L842
.L734:
	cmpq	%rcx, %rdx
	setle	%al
	jmp	.L842
	.p2align 4,,10
	.p2align 3
.L871:
	.cfi_restore 14
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L877
	movq	256(%rsp), %rdx
	cmpl	$2, 240(%rsp)
	jne	.L721
	testq	%rdx, %rdx
	jne	.L878
.L721:
	movq	56(%rbp), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L879
	cmpl	$2, 288(%rsp)
	je	.L880
.L724:
	xorl	%eax, %eax
	jmp	.L840
.L880:
	movq	304(%rsp), %rax
	testq	%rax, %rax
	je	.L724
.L725:
	cmpb	$0, (%rax)
	setne	%al
	movzbl	%al, %eax
	jmp	.L840
	.p2align 4,,10
	.p2align 3
.L873:
	.cfi_offset 14, -24
	addq	%r14, %rcx
	jmp	.L706
	.p2align 4,,10
	.p2align 3
.L870:
	.cfi_restore 14
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L881
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L724
	testq	%rdx, %rdx
	je	.L724
	cmpb	$0, (%rdx)
	je	.L724
.L712:
	movq	56(%rbp), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L882
	cmpl	$2, 240(%rsp)
	jne	.L724
	movq	256(%rsp), %rax
	testq	%rax, %rax
	jne	.L725
	xorl	%eax, %eax
	jmp	.L840
	.p2align 4,,10
	.p2align 3
.L846:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movl	%eax, 8(%rsp)
	call	eval_expr
	movl	288(%rsp), %eax
	movl	8(%rsp), %edx
	cmpl	$2, %eax
	je	.L883
	movq	296(%rsp), %rsi
	cmpl	$1, %eax
	je	.L884
	cmpl	$3, %eax
	je	.L885
	cmpl	$4, %eax
	je	.L886
	leaq	.LC33(%rip), %rdi
	call	puts@PLT
.L741:
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	jmp	.L841
	.p2align 4,,10
	.p2align 3
.L874:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movq	%r14, %rax
	subq	%rcx, %rax
	movq	%rax, %rcx
	jmp	.L706
	.p2align 4,,10
	.p2align 3
.L847:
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
.L837:
	movl	$0, 32(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L688
	.p2align 4,,10
	.p2align 3
.L848:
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
	jmp	.L841
.L877:
	.cfi_restore 12
	.cfi_restore 15
	cmpq	$0, 248(%rsp)
	je	.L721
.L720:
	movl	$1, %eax
	jmp	.L840
.L850:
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
	jmp	.L841
.L881:
	.cfi_restore 12
	.cfi_restore 15
	movq	296(%rsp), %rax
	testq	%rax, %rax
	jne	.L712
	jmp	.L840
.L851:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	320(%rsp), %edx
	testl	%edx, %edx
	jle	.L798
	movq	312(%rsp), %rax
	leaq	(%rdx,%rdx,4), %rdx
	addq	$8, %rax
	leaq	(%rax,%rdx,8), %rcx
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L757:
	addq	(%rax), %rdx
	addq	$40, %rax
	cmpq	%rax, %rcx
	jne	.L757
.L756:
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.L841
.L852:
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
	jle	.L759
	movq	312(%rsp), %rax
	movq	%rdi, %rdx
	leaq	-40(%rax), %rsi
	leaq	(%rsi,%rbp), %rax
	.p2align 6
	.p2align 4
	.p2align 3
.L760:
	movdqu	(%rax), %xmm0
	subq	$40, %rax
	addq	$40, %rdx
	movups	%xmm0, -40(%rdx)
	movdqu	56(%rax), %xmm0
	movups	%xmm0, -24(%rdx)
	movq	72(%rax), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rax, %rsi
	jne	.L760
.L759:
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
	jmp	.L688
.L885:
	.cfi_restore_state
	testq	%rsi, %rsi
	leaq	.LC47(%rip), %rdi
	leaq	.LC45(%rip), %rax
	cmovne	%rax, %rdi
	call	puts@PLT
	jmp	.L741
.L853:
	movl	$6, %edi
	call	aalloc
	movl	$109, %edx
	movl	$1970482804, (%rax)
	movw	%dx, 4(%rax)
.L839:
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
	jmp	.L688
.L883:
	.cfi_restore_state
	movq	304(%rsp), %rdi
	call	puts@PLT
	jmp	.L741
.L884:
	leaq	.LC29(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L741
.L854:
	movl	$6, %edi
	movl	$109, %r15d
	call	aalloc
	movl	$1970482802, (%rax)
	movw	%r15w, 4(%rax)
	jmp	.L839
.L879:
	.cfi_restore 12
	.cfi_restore 15
	xorl	%eax, %eax
	cmpq	$0, 296(%rsp)
	setne	%al
	jmp	.L840
.L886:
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
	jle	.L746
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	je	.L887
.L748:
	cmpl	$2, %eax
	je	.L888
.L749:
	addl	$1, %edx
	cmpl	%r15d, %edx
	je	.L746
	addq	$40, %rbp
	leaq	.LC52(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	jne	.L748
.L887:
	movq	8(%rbp), %rsi
	leaq	.LC53(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L749
.L888:
	movq	16(%rbp), %rsi
	leaq	.LC54(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L749
.L746:
	leaq	.LC55(%rip), %rdi
	call	puts@PLT
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L741
.L855:
	movl	$5, %edi
	call	aalloc
	movl	$1802448481, (%rax)
	movb	$0, 4(%rax)
	jmp	.L839
.L878:
	.cfi_restore 12
	.cfi_restore 15
	cmpb	$0, (%rdx)
	je	.L721
	jmp	.L720
.L882:
	xorl	%eax, %eax
	cmpq	$0, 248(%rsp)
	setne	%al
	jmp	.L840
.L856:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1768959607, (%rax)
	movl	$6778473, 3(%rax)
	jmp	.L839
.L857:
	movl	$7, %edi
	call	aalloc
	movl	$1869622903, (%rax)
	movl	$6778479, 3(%rax)
	jmp	.L839
.L876:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movl	$3, (%rbx)
	testl	%eax, %eax
	jmp	.L843
.L858:
	.cfi_offset 12, -40
	.cfi_restore 14
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1869033072, (%rax)
	movl	$7102831, 3(%rax)
	jmp	.L839
.L859:
	movl	$7, %edi
	call	aalloc
	movl	$1953705584, (%rax)
	movl	$7366004, 3(%rax)
	jmp	.L839
.L860:
	movl	$2, %edi
	call	aalloc
	movw	$73, (%rax)
	jmp	.L839
.L798:
	xorl	%edx, %edx
	jmp	.L756
.L861:
	movl	$2, %edi
	call	aalloc
	movw	$83, (%rax)
	jmp	.L839
.L862:
	movl	$2, %edi
	call	aalloc
	movw	$85, (%rax)
	jmp	.L839
.L863:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L839
.L845:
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
.L865:
	.cfi_restore 13
	.cfi_restore 14
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 288(%rsp)
	jne	.L889
	movq	304(%rsp), %rdx
	leaq	.LC8(%rip), %rsi
	movq	%rdx, %rdi
	movq	%rdx, 8(%rsp)
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L890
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
	xorl	%r10d, %r10d
	xorl	%r11d, %r11d
	movq	%r15, 16(%rbx)
	movl	$2, (%rbx)
	movq	%r10, 8(%rbx)
	movq	%r11, 24(%rbx)
	jmp	.L837
.L864:
	.cfi_restore_state
	movq	(%r12), %rsi
	leaq	192(%rsp), %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	xorl	%r12d, %r12d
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
	xorl	%ebp, %ebp
	movq	%rax, %rdi
	movq	%rax, 8(%rsp)
	call	stpcpy@PLT
	movq	%r15, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movq	8(%rsp), %rdx
	movl	$2, (%rbx)
	movq	%rbp, 8(%rbx)
	movq	%rdx, 16(%rbx)
	movq	%r12, 24(%rbx)
	jmp	.L837
.L866:
	movq	(%r12), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movq	256(%rsp), %r14
	movq	8(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	leaq	.LC71(%rip), %rsi
	movq	%r14, %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L891
	movq	304(%rsp), %rdi
	movq	%rax, %rsi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	fclose@PLT
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	pxor	%xmm0, %xmm0
	movl	%r8d, (%rbx)
	movq	%r9, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L837
.L869:
	.cfi_offset 13, -32
	movl	$46, %esi
	movq	%r15, %rdi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.L785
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
	leaq	.LC54(%rip), %rdx
	movl	$128, %esi
	leaq	464(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	nfns(%rip), %eax
	testl	%eax, %eax
	jle	.L785
	imulq	$96, %rax, %rax
	movq	fns(%rip), %rbp
	leaq	(%rax,%rbp), %r14
.L789:
	movq	0(%rbp), %rdi
	leaq	336(%rsp), %rsi
	movq	%rbp, %r13
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L787
	movq	8(%rbp), %rdi
	leaq	464(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L784
.L787:
	addq	$96, %rbp
	cmpq	%r14, %rbp
	jne	.L789
.L785:
	movq	%r15, %rsi
	leaq	.LC75(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L868:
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
	jne	.L780
	movq	160(%rsp), %r15
.L781:
	cmpl	$2, 288(%rsp)
	jne	.L782
	movq	304(%rsp), %rax
	movq	%rax, 16(%rsp)
.L783:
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
	leaq	.LC74(%rip), %rdx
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
	jmp	.L836
.L780:
	movq	152(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC53(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L781
.L782:
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC53(%rip), %rdx
	leaq	464(%rsp), %rdi
	call	snprintf@PLT
	leaq	464(%rsp), %rax
	movq	%rax, 16(%rsp)
	jmp	.L783
.L891:
	.cfi_restore 13
	movq	%r14, %rsi
	leaq	.LC72(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	die
.L890:
	.cfi_restore 13
	.cfi_restore 14
	movq	8(%rsp), %rsi
	leaq	.LC70(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L889:
	.cfi_restore_state
	leaq	.LC69(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L700:
	.cfi_restore 12
	.cfi_restore 13
	movq	%r15, %rsi
	leaq	.LC51(%rip), %rdi
	xorl	%eax, %eax
	movq	%r12, 632(%rsp)
	movq	%r13, 640(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	call	die
.L867:
	leaq	.LC73(%rip), %rdi
	call	die
	.cfi_endproc
.LFE73:
	.size	eval_expr, .-eval_expr
	.section	.rodata.str1.1
.LC76:
	.string	"assign %s"
.LC77:
	.string	"for needs list"
.LC78:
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
	jle	.L933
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
	leaq	.L896(%rip), %r12
	movq	%r13, 416(%rsp)
	.cfi_offset 13, -32
	movq	%rsi, %r13
	movaps	%xmm0, (%rsp)
.L929:
	cmpl	$7, 0(%r13)
	ja	.L894
	movl	0(%r13), %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L896:
	.long	.L894-.L896
	.long	.L902-.L896
	.long	.L901-.L896
	.long	.L900-.L896
	.long	.L899-.L896
	.long	.L898-.L896
	.long	.L897-.L896
	.long	.L895-.L896
	.text
	.p2align 4,,10
	.p2align 3
.L980:
	cmpq	$0, 344(%rsp)
	je	.L906
.L914:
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
	jne	.L976
.L898:
	movq	24(%r13), %rsi
	leaq	336(%rsp), %rdi
	call	eval_expr
	movl	336(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L980
	cmpl	$2, 336(%rsp)
	je	.L981
.L906:
	subq	$-128, %r13
	cmpq	24(%rsp), %r13
	jne	.L929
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
.L893:
	movl	%r9d, 144(%rsp)
	movq	%r8, 152(%rsp)
	movdqa	144(%rsp), %xmm1
	movl	%ecx, 176(%rsp)
	movq	176(%rsp), %rax
	movups	%xmm1, (%r15)
	movq	%rax, 32(%r15)
	movups	%xmm0, 16(%r15)
	jmp	.L892
	.p2align 4,,10
	.p2align 3
.L895:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	120(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	cmpl	$4, 192(%rsp)
	jne	.L916
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jle	.L906
	movq	216(%rsp), %rbx
	leaq	(%rax,%rax,4), %rax
	movq	32(%rsp), %r15
	leaq	144(%rsp), %rbp
	leaq	(%rbx,%rax,8), %r14
.L920:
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
	jne	.L976
	addq	$40, %rbx
	cmpq	%rbx, %r14
	jne	.L920
	movq	%rax, 48(%rsp)
	movl	%edx, 56(%rsp)
	movl	%ecx, 60(%rsp)
	jmp	.L906
	.p2align 4,,10
	.p2align 3
.L897:
	movq	24(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movl	104(%r13), %r9d
	testl	%r9d, %r9d
	jle	.L906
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
	jmp	.L927
	.p2align 4,,10
	.p2align 3
.L922:
	testl	%eax, %eax
	jne	.L926
	testb	%bpl, %bpl
	jne	.L982
.L926:
	addq	$1, %r13
	cmpq	%r14, %r13
	je	.L983
.L927:
	movq	(%r15,%r13,8), %rcx
	movl	(%rcx), %eax
	cmpl	$2, %eax
	jne	.L922
	movq	16(%rcx), %rbx
	cmpb	$95, (%rbx)
	jne	.L934
	cmpb	$0, 1(%rbx)
	je	.L974
.L934:
	leaq	.LC78(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L974
	cmpl	$2, 44(%rsp)
	jne	.L926
	movq	80(%rsp), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L926
	.p2align 4
	.p2align 3
.L974:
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
	jne	.L976
	movdqa	160(%rsp), %xmm5
	movl	144(%rsp), %eax
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm5, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	jmp	.L906
	.p2align 4,,10
	.p2align 3
.L899:
	movq	24(%r13), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L984
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L911
	testq	%rdx, %rdx
	jne	.L985
.L911:
	movq	48(%r13), %rsi
	testq	%rsi, %rsi
	je	.L912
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
.L912:
	movq	32(%rsp), %rax
	cmpb	$0, (%rax)
	je	.L906
.L987:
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
	jmp	.L978
	.p2align 4,,10
	.p2align 3
.L900:
	movq	32(%rsp), %r14
	movq	72(%rsp), %r15
	movq	16(%r13), %rsi
	movb	$1, (%r14)
	movq	%r15, %rdi
	call	eval_expr
.L977:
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
.L892:
	movq	376(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L986
	movq	%r15, %rax
	movq	432(%rsp), %r15
	addq	$440, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L902:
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
	jmp	.L906
	.p2align 4,,10
	.p2align 3
.L901:
	movl	env_n(%rip), %esi
	movq	8(%r13), %rbp
	testl	%esi, %esi
	jle	.L970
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
	jmp	.L907
	.p2align 4,,10
	.p2align 3
.L905:
	subq	$48, %r14
	cmpq	%rbx, %r14
	je	.L970
.L907:
	movq	(%r14), %rdi
	movq	%rbp, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L905
	movq	16(%r13), %rsi
	leaq	96(%rsp), %rdi
	call	eval_expr
	movdqu	96(%rsp), %xmm1
	movups	%xmm1, 8(%r14)
	movdqu	112(%rsp), %xmm1
	movups	%xmm1, 24(%r14)
	movq	128(%rsp), %rax
	movq	%rax, 40(%r14)
	jmp	.L906
	.p2align 4,,10
	.p2align 3
.L976:
	movdqa	144(%rsp), %xmm0
	movq	72(%rsp), %r15
	movups	%xmm0, (%r15)
	movdqa	160(%rsp), %xmm0
.L978:
	movq	176(%rsp), %rax
	movups	%xmm0, 16(%r15)
	movq	%rax, 32(%r15)
	jmp	.L977
	.p2align 4,,10
	.p2align 3
.L982:
	movq	64(%rsp), %rax
	cmpq	%rax, 8(%rcx)
	je	.L974
	addq	$1, %r13
	cmpq	%r14, %r13
	jne	.L927
	.p2align 4
	.p2align 3
.L983:
	movq	88(%rsp), %r13
	jmp	.L906
.L894:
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
	jmp	.L906
	.p2align 4,,10
	.p2align 3
.L981:
	movq	352(%rsp), %rax
	testq	%rax, %rax
	je	.L906
	cmpb	$0, (%rax)
	jne	.L914
	jmp	.L906
	.p2align 4,,10
	.p2align 3
.L970:
	movq	%rbp, %rsi
	leaq	.LC76(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L984:
	cmpq	$0, 296(%rsp)
	je	.L911
.L910:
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
	je	.L906
	jmp	.L987
	.p2align 4,,10
	.p2align 3
.L985:
	cmpb	$0, (%rdx)
	je	.L911
	jmp	.L910
.L933:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	.L893
.L916:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC77(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L986:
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
.LC79:
	.string	"E_PRE: precondition failed in %s"
	.section	.rodata.str1.1
.LC80:
	.string	"E_FUEL: %s"
.LC81:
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
	jle	.L989
	movq	%rbx, 168(%rsp)
	.cfi_offset 3, -56
	movq	%rdx, %rbx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	xorl	%ebp, %ebp
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rdx, %r12
	jmp	.L992
	.p2align 4,,10
	.p2align 3
.L1021:
	movdqu	(%rbx), %xmm0
	movq	32(%rbx), %rax
	movaps	%xmm0, 112(%rsp)
	movdqu	16(%rbx), %xmm0
	movq	%rax, 144(%rsp)
	movaps	%xmm0, 128(%rsp)
.L991:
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
	jle	.L1020
.L992:
	testq	%r12, %r12
	jne	.L1021
	pxor	%xmm1, %xmm1
	movl	$0, 112(%rsp)
	movq	$0, 120(%rsp)
	movl	$0, 144(%rsp)
	movaps	%xmm1, 128(%rsp)
	jmp	.L991
	.p2align 4,,10
	.p2align 3
.L1020:
	movq	168(%rsp), %rbx
	.cfi_restore 3
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r12
	.cfi_restore 12
.L989:
	movq	48(%r15), %rsi
	testq	%rsi, %rsi
	je	.L993
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1022
	movq	80(%rsp), %rdx
	cmpl	$2, 64(%rsp)
	jne	.L995
	testq	%rdx, %rdx
	jne	.L1023
.L995:
	movq	8(%r15), %rsi
	leaq	.LC79(%rip), %rdi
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
.L1022:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L995
.L993:
	cmpb	$0, 72(%r15)
	je	.L997
	cmpq	$0, 64(%r15)
	jle	.L1024
.L997:
	movl	88(%r15), %edx
	movq	80(%r15), %rsi
	leaq	16(%rsp), %rdi
	leaq	15(%rsp), %rcx
	movb	$0, 15(%rsp)
	call	eval_stmts
	cmpq	$0, 56(%r15)
	je	.L998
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
	je	.L1025
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L1000
	cmpl	$2, 64(%rsp)
	je	.L1026
.L1000:
	movq	8(%r15), %rsi
	leaq	.LC81(%rip), %rdi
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
.L1025:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1000
.L998:
	movdqa	16(%rsp), %xmm0
	movq	48(%rsp), %rax
	movl	%r14d, env_n(%rip)
	movups	%xmm0, 0(%r13)
	movdqa	32(%rsp), %xmm0
	movq	%rax, 32(%r13)
	movups	%xmm0, 16(%r13)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1027
	movq	%r13, %rax
	movq	200(%rsp), %r14
	movq	192(%rsp), %r13
	movq	208(%rsp), %r15
	addq	$216, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L1026:
	.cfi_restore_state
	cmpb	$0, (%rdx)
	jne	.L998
	jmp	.L1000
.L1023:
	cmpb	$0, (%rdx)
	jne	.L993
	jmp	.L995
.L1024:
	movq	8(%r15), %rsi
	leaq	.LC80(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
.L1027:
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
.LC82:
	.string	"return"
.LC83:
	.string	"while"
.LC84:
	.string	"if"
.LC85:
	.string	"match"
.LC86:
	.string	"line %d: match pat"
.LC87:
	.string	"=>"
.LC88:
	.string	"line %d: match arm >"
.LC89:
	.string	"for"
.LC90:
	.string	"in"
.LC91:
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
	leaq	.LC82(%rip), %rdi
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
	jne	.L1029
	movslq	tp(%rip), %rdx
	movq	%rbp, 384(%rsp)
	.cfi_offset 6, -48
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$17, %edx
	je	.L1030
	cmpl	$14, %edx
	je	.L1105
	leaq	.LC83(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1034
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$16, 0(%rbp,%rdx)
	je	.L1106
	leaq	.LC84(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1041
	movslq	%eax, %rdx
	movq	%r12, 392(%rsp)
	salq	$5, %rdx
	cmpl	$15, 0(%rbp,%rdx)
	.cfi_offset 12, -40
	je	.L1107
	leaq	.LC85(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1052
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1051:
	call	parse_or
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$6, %ecx
	jne	.L1108
	leaq	32(%rbp,%rax), %rsi
	addl	$1, %edx
	xorl	%r12d, %r12d
	movl	(%rsi), %eax
	movl	%edx, tp(%rip)
	cmpl	$7, %eax
	je	.L1109
	movl	$0, 48(%rsp)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
.L1054:
	testl	%eax, %eax
	je	.L1110
	cmpl	$2, %eax
	je	.L1111
	cmpl	$1, %eax
	jne	.L1058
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
	jne	.L1104
	movq	8(%rsi), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, 16(%rcx)
.L1057:
	movslq	%edx, %rax
	salq	$5, %rax
	movl	0(%rbp,%rax), %eax
	cmpl	$20, %eax
	je	.L1100
	cmpl	$29, %eax
	je	.L1100
	leaq	.LC87(%rip), %rdi
	movq	%rcx, (%rsp)
	call	match_id
	movl	tp(%rip), %edx
	movq	(%rsp), %rcx
	testb	%al, %al
	jne	.L1062
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	je	.L1100
	movl	24(%rax), %esi
	leaq	.LC88(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1030:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movl	%eax, tp(%rip)
.L1029:
	call	parse_or
	movl	$3, 96(%rsp)
	movq	%rax, 112(%rsp)
.L1033:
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
	jne	.L1112
	movq	%rbx, %rax
	movq	376(%rsp), %rbx
	addq	$424, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1105:
	.cfi_def_cfa_offset 432
	.cfi_offset 6, -48
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1034:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1113
	call	parse_or
.L1039:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$5, 96(%rsp)
	call	parse_block_into
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1033
	.p2align 4,,10
	.p2align 3
.L1113:
	.cfi_restore_state
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1101
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1114
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1039
	.p2align 4,,10
	.p2align 3
.L1106:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1041:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1115
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
	call	parse_or
.L1046:
	leaq	136(%rsp), %rsi
	leaq	128(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$4, 96(%rsp)
	call	parse_block_into
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$11, 0(%rbp,%rax)
	je	.L1116
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	leaq	.LC78(%rip), %rdi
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
	je	.L1049
.L1048:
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
.L1049:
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
	jmp	.L1033
	.p2align 4,,10
	.p2align 3
.L1100:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
.L1062:
	movslq	%edx, %rdx
	movq	%rcx, (%rsp)
	salq	$5, %rdx
	cmpl	$6, 0(%rbp,%rdx)
	je	.L1117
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
.L1065:
	movl	48(%rsp), %eax
	cmpl	%r12d, %eax
	jg	.L1066
	testl	%eax, %eax
	je	.L1089
	addl	%eax, %eax
	movl	%eax, 48(%rsp)
	cltq
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, (%rsp)
.L1067:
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
.L1066:
	movslq	tp(%rip), %rsi
	movq	%rdx, (%r14,%r12,8)
	movq	%rcx, (%r15,%r12,8)
	movq	%rsi, %rdx
	salq	$5, %rsi
	movl	%r8d, 0(%r13,%r12,4)
	addq	%rbp, %rsi
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	.L1068
	addq	$1, %r12
	jmp	.L1054
	.p2align 4,,10
	.p2align 3
.L1117:
	leaq	92(%rsp), %rsi
	leaq	224(%rsp), %rdi
	call	parse_block_into
	movl	92(%rsp), %r8d
	movq	(%rsp), %rcx
	movq	224(%rsp), %rdx
	jmp	.L1065
	.p2align 4,,10
	.p2align 3
.L1052:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	cmpl	$18, 0(%rbp,%rdx)
	je	.L1118
	leaq	.LC89(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1073
	movl	tp(%rip), %eax
.L1072:
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	0(%rbp,%rcx), %rsi
	movl	(%rsi), %edi
	cmpl	$1, -32(%rbp,%rcx)
	je	.L1119
	cmpl	$1, %edi
	jne	.L1120
	leaq	32(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$19, %ecx
	jne	.L1121
	addl	$2, %eax
	movq	8(%rsi), %r12
	movl	%eax, tp(%rip)
	call	parse_or
.L1078:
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
	jmp	.L1033
	.p2align 4,,10
	.p2align 3
.L1111:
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
	jmp	.L1057
	.p2align 4,,10
	.p2align 3
.L1115:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L1101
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
	jne	.L1103
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1046
	.p2align 4,,10
	.p2align 3
.L1089:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	$16, (%rsp)
	movl	$32, %esi
	movl	$4, 48(%rsp)
	jmp	.L1067
	.p2align 4,,10
	.p2align 3
.L1073:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC91(%rip), %rdi
	call	match_id
	movl	%eax, %esi
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rcx
	movl	(%rcx), %r12d
	testb	%sil, %sil
	jne	.L1122
	cmpl	$1, %r12d
	jne	.L1084
	movl	32(%rbp,%rax), %eax
	leal	-27(%rax), %esi
	cmpl	$1, %esi
	jbe	.L1123
.L1084:
	call	parse_or
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rax, 112(%rsp)
	jmp	.L1033
	.p2align 4,,10
	.p2align 3
.L1107:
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
	jmp	.L1051
	.p2align 4,,10
	.p2align 3
.L1116:
	.cfi_restore_state
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1048
	.p2align 4,,10
	.p2align 3
.L1068:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	1(%r12), %eax
	movq	%rax, %r9
	leaq	0(,%rax,8), %rbp
	leaq	0(,%rax,4), %r12
.L1055:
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
	jmp	.L1033
	.p2align 4,,10
	.p2align 3
.L1118:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L1072
	.p2align 4,,10
	.p2align 3
.L1119:
	cmpl	$4, %edi
	jne	.L1124
	leaq	32(%rbp,%rcx), %rdx
	cmpl	$1, (%rdx)
	jne	.L1125
	addl	$2, %eax
	leaq	.LC90(%rip), %rdi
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
	jne	.L1103
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1078
.L1109:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	xorl	%r9d, %r9d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L1055
.L1122:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	cmpl	$1, %r12d
	jne	.L1126
	leaq	32(%rbp,%rax), %rsi
	movl	(%rsi), %eax
	cmpl	$27, %eax
	jne	.L1127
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
	jmp	.L1033
.L1123:
	.cfi_restore_state
	movq	8(%rcx), %rbp
	addl	$2, %edx
	cmpl	$28, %eax
	je	.L1086
	movl	$2, %r12d
.L1086:
	movl	%edx, tp(%rip)
	call	parse_or
	movl	%r12d, 96(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rbp, 104(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L1033
.L1112:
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
.L1101:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	movl	$4, %edx
	leaq	.LC42(%rip), %rdi
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1120:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1104:
	movl	24(%rsi), %esi
	leaq	.LC35(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1114:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
.L1103:
	movl	24(%rdx), %eax
	movl	%esi, %ecx
	movl	$5, %edx
	leaq	.LC42(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1058:
	movl	24(%rsi), %esi
	leaq	.LC86(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1110:
	movl	24(%rsi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC42(%rip), %rdi
	call	die
.L1127:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %edx
	movl	24(%rsi), %esi
	movl	%eax, %ecx
	leaq	.LC42(%rip), %rdi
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
.L1126:
	.cfi_restore_state
	movl	24(%rcx), %esi
	leaq	.LC35(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1125:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC35(%rip), %rdi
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
.L1124:
	.cfi_restore_state
	movl	24(%rsi), %esi
	movl	%edi, %ecx
	movl	$4, %edx
	xorl	%eax, %eax
	leaq	.LC42(%rip), %rdi
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1121:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC42(%rip), %rdi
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
.L1108:
	movl	24(%rsi), %esi
	movl	$6, %edx
	leaq	.LC42(%rip), %rdi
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
	jne	.L1145
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	movl	(%rdi), %eax
	movl	%esi, tp(%rip)
	xorl	%ebx, %ebx
	cmpl	$7, %eax
	je	.L1131
	movq	%r14, 72(%rsp)
	testl	%eax, %eax
	.cfi_offset 14, -24
	je	.L1134
	xorl	%ebx, %ebx
	movl	$1024, %esi
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	movq	%rbx, %rdi
	movl	$8, %ebp
	call	realloc@PLT
	movq	%rax, %rbx
.L1136:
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
	je	.L1146
	cmpl	$7, %ecx
	je	.L1133
.L1147:
	testl	%ecx, %ecx
	je	.L1134
	addq	$1, %r14
	movl	%r14d, %r13d
	cmpl	%r14d, %ebp
	jg	.L1136
	leal	(%rbp,%rbp), %esi
	movq	%rbx, %rdi
	movq	%rsi, %rbp
	salq	$7, %rsi
	call	realloc@PLT
	movq	%rax, %rbx
	jmp	.L1136
	.p2align 4,,10
	.p2align 3
.L1146:
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	movl	(%rdi), %ecx
	movl	%esi, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1147
.L1133:
	leal	1(%r13), %ebp
	movq	72(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %r13
	salq	$7, %rbp
.L1131:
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
	jne	.L1148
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
.L1145:
	.cfi_restore_state
	movl	24(%rdx), %esi
	leaq	.LC42(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	movq	%r14, 72(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L1148:
	.cfi_restore_state
	movq	%r14, 72(%rsp)
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L1134:
	movl	24(%rdi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC42(%rip), %rdi
	call	die
	.cfi_endproc
.LFE55:
	.size	parse_block_into, .-parse_block_into
	.section	.rodata.str1.1
.LC92:
	.string	"net"
.LC93:
	.string	"post"
.LC94:
	.string	"fuel"
.LC95:
	.string	"fuel int"
.LC96:
	.string	"line %d: bad contract"
.LC97:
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
	jne	.L1158
	movq	8(%rcx), %rcx
	leal	1(%rax), %esi
	movl	%esi, tp(%rip)
	leaq	32(%r13,%rdx), %rsi
	movq	%rcx, 72(%rsp)
	movl	(%rsi), %ecx
	cmpl	$4, %ecx
	jne	.L1205
	leaq	64(%r13,%rdx), %rcx
	addl	$2, %eax
	movl	(%rcx), %edx
	movl	%eax, tp(%rip)
	cmpl	$5, %edx
	je	.L1187
	cmpl	$1, %edx
	jne	.L1158
	xorl	%r14d, %r14d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1153:
	leal	1(%rax), %edi
	movslq	%edi, %rdx
	salq	$5, %rdx
	addq	%r13, %rdx
	movl	(%rdx), %esi
	cmpl	$11, %esi
	jne	.L1206
	addl	$2, %eax
	movq	8(%rcx), %r12
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %r15d
	cmpl	%r14d, %ebp
	jg	.L1155
	testl	%ebp, %ebp
	je	.L1189
	leal	(%rbp,%rbp), %esi
	movq	%rsi, %rbp
	salq	$4, %rsi
.L1156:
	movq	%rbx, %rdi
	call	realloc@PLT
	movq	%rax, %rbx
.L1155:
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
	je	.L1207
	cmpl	$5, %ecx
	jne	.L1208
	leal	1(%r14), %ebp
	movq	%rbp, %r14
	salq	$4, %rbp
.L1152:
	leal	1(%rax), %r12d
	movslq	%r12d, %r15
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	cmpl	$20, %edx
	je	.L1160
	cmpl	$29, %edx
	je	.L1160
	movl	%r12d, tp(%rip)
.L1161:
	subl	$33, %edx
	cmpl	$1, %edx
	jbe	.L1209
.L1162:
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
	je	.L1170
.L1171:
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
	jl	.L1184
	testl	%eax, %eax
	je	.L1190
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$5, %rsi
.L1185:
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
.L1184:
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
	jne	.L1210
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
.L1207:
	.cfi_restore_state
	addl	$1, %eax
	leaq	32(%r13,%rdx), %rcx
	addq	$1, %r14
	movl	%eax, tp(%rip)
	cmpl	$1, (%rcx)
	je	.L1153
.L1158:
	movl	24(%rcx), %esi
	leaq	.LC35(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1189:
	movl	$64, %esi
	movl	$4, %ebp
	jmp	.L1156
	.p2align 4,,10
	.p2align 3
.L1211:
	leaq	.LC93(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1175
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1201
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
	jne	.L1203
	movq	%rdx, 120(%rsp)
	addl	$1, %r12d
.L1174:
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	cmpl	$14, 0(%r13,%rax)
	jne	.L1171
.L1170:
	addl	$1, %r12d
	leaq	.LC97(%rip), %rdi
	movl	%r12d, tp(%rip)
	call	match_id
	testb	%al, %al
	je	.L1211
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L1201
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
	jne	.L1203
	movq	%rdx, 112(%rsp)
	addl	$1, %r12d
	jmp	.L1174
	.p2align 4,,10
	.p2align 3
.L1209:
	addl	$1, %r12d
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	leaq	0(%r13,%rax), %r15
	cmpl	$1, (%r15)
	jne	.L1162
	movq	8(%r15), %rdi
	leaq	64(%r13,%rax), %rdx
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	jne	.L1164
	.p2align 4
	.p2align 3
.L1212:
	cmpb	$111, 1(%rdi)
	jne	.L1164
	cmpb	$0, 2(%rdi)
	jne	.L1164
	movb	$1, 104(%rsp)
.L1165:
	movq	%rdx, %r15
	cmpl	$10, -32(%rdx)
	je	.L1168
	addl	$1, %r12d
	subq	$32, %r15
	movl	%r12d, tp(%rip)
	jmp	.L1162
	.p2align 4,,10
	.p2align 3
.L1168:
	addl	$2, %r12d
	addq	$64, %rdx
	movl	%r12d, tp(%rip)
	cmpl	$1, -64(%rdx)
	jne	.L1162
	movq	8(%r15), %rdi
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	je	.L1212
.L1164:
	cmpl	$102, %eax
	jne	.L1167
	cmpb	$115, 1(%rdi)
	jne	.L1167
	cmpb	$0, 2(%rdi)
	jne	.L1167
	movb	$1, 105(%rsp)
	jmp	.L1165
	.p2align 4,,10
	.p2align 3
.L1167:
	leaq	.LC92(%rip), %rsi
	movq	%rdx, 8(%rsp)
	call	strcmp@PLT
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1165
	movb	$1, 106(%rsp)
	jmp	.L1165
	.p2align 4,,10
	.p2align 3
.L1160:
	addl	$2, %eax
	movl	%eax, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %r15
	movl	%eax, 100(%rsp)
	movq	%r15, %r12
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	jmp	.L1161
	.p2align 4,,10
	.p2align 3
.L1187:
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L1152
	.p2align 4,,10
	.p2align 3
.L1190:
	movl	$3072, %esi
	movl	$32, %eax
	jmp	.L1185
	.p2align 4,,10
	.p2align 3
.L1175:
	leaq	.LC94(%rip), %rdi
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	leaq	0(%r13,%rax), %rdx
	testb	%cl, %cl
	je	.L1178
	movl	(%rdx), %ecx
	cmpl	$6, %ecx
	jne	.L1213
	leal	1(%r12), %edx
	movl	%edx, tp(%rip)
	leaq	32(%r13,%rax), %rdx
	cmpl	$2, (%rdx)
	jne	.L1214
	movq	16(%rdx), %rdx
	leaq	64(%r13,%rax), %rax
	movb	$1, 136(%rsp)
	movl	(%rax), %ecx
	movq	%rdx, 128(%rsp)
	leal	2(%r12), %edx
	movl	%edx, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1203
	addl	$3, %r12d
	jmp	.L1174
.L1206:
	movl	24(%rdx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC42(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1208:
	movl	24(%rsi), %esi
	movl	$5, %edx
	leaq	.LC42(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1205:
	movl	24(%rsi), %esi
	movl	$4, %edx
	leaq	.LC42(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1210:
	call	__stack_chk_fail@PLT
.L1201:
	movl	24(%rax), %esi
	movl	$6, %edx
	leaq	.LC42(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1203:
	movl	24(%rax), %esi
	movl	$7, %edx
	leaq	.LC42(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1214:
	leaq	.LC95(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1213:
	movl	24(%rdx), %esi
	leaq	.LC42(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	call	die
.L1178:
	movl	24(%rdx), %esi
	leaq	.LC96(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE56:
	.size	parse_fn, .-parse_fn
	.section	.rodata.str1.1
.LC98:
	.string	"_"
.LC99:
	.string	"m"
.LC100:
	.string	"module"
.LC101:
	.string	"i"
.LC102:
	.string	"import"
.LC103:
	.string	"r"
.LC104:
	.string	"record"
.LC105:
	.string	"e"
.LC106:
	.string	"enum"
.LC107:
	.string	"f"
.LC108:
	.string	"pub"
.LC109:
	.string	"line %d: expected .f"
.LC110:
	.string	"fn"
	.section	.rodata.str1.8
	.align 8
.LC111:
	.string	"line %d: unexpected top-level '%s' tok=%d"
	.text
	.p2align 4
	.type	parse_file_buf.isra.0, @function
parse_file_buf.isra.0:
.LFB98:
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
	leaq	.LC98(%rip), %rax
	leaq	.LC99(%rip), %rdi
	movq	%rax, cur_mod(%rip)
	call	match_id
	movq	toks(%rip), %rbx
	testb	%al, %al
	jne	.L1216
	leaq	.LC100(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1217
.L1216:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1287
.L1218:
	cmpl	$1, %esi
	jne	.L1288
	movq	8(%rcx), %rdx
	addl	$1, %eax
	movl	%eax, tp(%rip)
	movq	%rdx, cur_mod(%rip)
.L1220:
	cltq
	salq	$5, %rax
	movl	(%rbx,%rax), %edx
	testl	%edx, %edx
	je	.L1215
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
	jmp	.L1267
	.p2align 4,,10
	.p2align 3
.L1222:
	leaq	.LC103(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1230
	leaq	.LC104(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1230
	leaq	.LC105(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1243
	leaq	.LC106(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1243
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$13, (%rbx,%rax)
	je	.L1289
	leaq	.LC108(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1290
	leaq	.LC107(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1263
	leaq	.LC110(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1264
.L1263:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1291
.L1265:
	xorl	%edi, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	.p2align 4
	.p2align 3
.L1226:
	movq	toks(%rip), %rbx
	movslq	%r15d, %rax
	salq	$5, %rax
	movl	(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L1292
.L1267:
	leaq	.LC101(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1221
	leaq	.LC102(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1222
.L1221:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1293
.L1223:
	cmpl	$1, %esi
	jne	.L1283
	leal	1(%rax), %esi
	movslq	%esi, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rbx,%rdx)
	je	.L1225
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
.L1229:
	call	import_module
	movl	tp(%rip), %r15d
	jmp	.L1226
	.p2align 4,,10
	.p2align 3
.L1230:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1294
.L1232:
	cmpl	$1, %esi
	jne	.L1283
	leal	1(%rax), %r8d
	movslq	%r8d, %rdx
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rdi
	movl	(%rdi), %esi
	cmpl	$6, %esi
	jne	.L1295
	leaq	32(%rbx,%rdx), %rdx
	movq	8(%rcx), %rdi
	addl	$2, %eax
	movl	(%rdx), %ecx
	movl	%eax, tp(%rip)
	movq	%rdi, 24(%rsp)
	cmpl	$7, %ecx
	je	.L1296
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	jmp	.L1235
	.p2align 4,,10
	.p2align 3
.L1299:
	addl	%r13d, %r13d
	movslq	%r13d, %rax
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, 8(%rsp)
.L1240:
	movq	%r12, %rdi
	movl	%edx, 16(%rsp)
	call	realloc@PLT
	movq	8(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rax, %r12
	call	realloc@PLT
	movl	16(%rsp), %edx
	movq	%rax, %rbp
.L1239:
	movl	%edx, 0(%rbp,%r15,4)
	movslq	tp(%rip), %rdx
	movq	%r14, (%r12,%r15,8)
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbx, %rdx
	movl	(%rdx), %ecx
	cmpl	$7, %ecx
	je	.L1297
	addq	$1, %r15
.L1235:
	testl	%ecx, %ecx
	je	.L1279
	cmpl	$1, %ecx
	jne	.L1285
	leal	1(%rax), %edi
	movslq	%edi, %rcx
	salq	$5, %rcx
	addq	%rbx, %rcx
	movl	(%rcx), %esi
	cmpl	$11, %esi
	jne	.L1298
	addl	$2, %eax
	movq	8(%rdx), %r14
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %edx
	cmpl	%r15d, %r13d
	jg	.L1239
	testl	%r13d, %r13d
	jne	.L1299
	movq	$16, 8(%rsp)
	movl	$32, %esi
	movl	$4, %r13d
	jmp	.L1240
	.p2align 4,,10
	.p2align 3
.L1297:
	leal	1(%r15), %ecx
	leaq	0(,%rcx,4), %rdi
	movq	%rcx, %rbx
	leaq	0(,%rcx,8), %rdx
	movq	%rdi, 8(%rsp)
.L1236:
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
	jmp	.L1226
	.p2align 4,,10
	.p2align 3
.L1243:
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$33, %esi
	je	.L1300
.L1245:
	cmpl	$1, %esi
	jne	.L1285
	leal	1(%rcx), %r8d
	movslq	%r8d, %rsi
	salq	$5, %rsi
	leaq	(%rbx,%rsi), %rdi
	movl	(%rdi), %eax
	cmpl	$6, %eax
	jne	.L1301
	movq	8(%rdx), %rax
	leaq	32(%rbx,%rsi), %rdx
	leal	2(%rcx), %ebp
	movl	%ebp, tp(%rip)
	movq	%rax, 24(%rsp)
	movl	(%rdx), %eax
	cmpl	$7, %eax
	je	.L1302
	leaq	64(%rbx,%rsi), %r13
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	leal	3(%rcx), %r12d
	jmp	.L1253
	.p2align 4,,10
	.p2align 3
.L1304:
	addl	%r15d, %r15d
	movslq	%r15d, %rsi
	salq	$3, %rsi
.L1252:
	movq	%r14, %rdi
	movl	%r8d, 16(%rsp)
	movq	%rdx, 8(%rsp)
	call	realloc@PLT
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdx
	movq	%rax, %r14
.L1251:
	movl	0(%r13), %eax
	movq	%rdx, (%r14,%rbx,8)
	movq	%r13, %rdx
	addq	$1, %rbx
	addq	$32, %r13
	cmpl	$7, %eax
	je	.L1303
.L1253:
	testl	%eax, %eax
	je	.L1279
	cmpl	$1, %eax
	jne	.L1285
	leal	(%r12,%rbx), %ebp
	movq	8(%rdx), %rdx
	movl	%ebx, %r8d
	movl	%ebp, tp(%rip)
	cmpl	%ebx, %r15d
	jg	.L1251
	testl	%r15d, %r15d
	jne	.L1304
	movl	$32, %esi
	movl	$4, %r15d
	jmp	.L1252
	.p2align 4,,10
	.p2align 3
.L1225:
	addl	$3, %eax
	leaq	32(%rbx,%rdx), %rdx
	cltq
.L1228:
	movq	%rdx, %rcx
	cmpl	$1, (%rdx)
	jne	.L1305
	addq	$64, %rdx
	cmpl	$13, 32(%rcx)
	je	.L1269
	movl	%eax, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1229
	.p2align 4,,10
	.p2align 3
.L1293:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1223
	.p2align 4,,10
	.p2align 3
.L1290:
	leaq	.LC110(%rip), %rdi
	call	match_id
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1286
.L1262:
	movl	$1, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	jmp	.L1226
	.p2align 4,,10
	.p2align 3
.L1289:
	addl	$1, %edx
	leaq	.LC107(%rip), %rdi
	movl	%edx, tp(%rip)
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbx, %rax
	testb	%cl, %cl
	je	.L1306
	cmpl	$33, (%rax)
	jne	.L1262
.L1286:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1262
	.p2align 4,,10
	.p2align 3
.L1303:
	leal	1(%r8), %ebx
	movq	%rbx, %r12
	salq	$3, %rbx
.L1249:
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
	jmp	.L1226
	.p2align 4,,10
	.p2align 3
.L1294:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1232
	.p2align 4,,10
	.p2align 3
.L1292:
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
.L1215:
	movq	40(%rsp), %rbx
	addq	$88, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1291:
	.cfi_def_cfa_offset 96
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1265
	.p2align 4,,10
	.p2align 3
.L1300:
	addl	$1, %ecx
	leaq	32(%rbx,%rax), %rdx
	movl	%ecx, tp(%rip)
	movl	(%rdx), %esi
	jmp	.L1245
.L1269:
	addq	$2, %rax
	jmp	.L1228
.L1217:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	tp(%rip), %eax
	jmp	.L1220
.L1296:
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
	jmp	.L1236
.L1302:
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	jmp	.L1249
.L1287:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1218
.L1285:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	24(%rdx), %esi
	leaq	.LC35(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1298:
	movl	24(%rcx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC42(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1279:
	movl	24(%rdx), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC42(%rip), %rdi
	call	die
.L1283:
	movl	24(%rcx), %esi
	leaq	.LC35(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1295:
	movl	24(%rdi), %eax
	movl	%esi, %ecx
	movl	$6, %edx
	leaq	.LC42(%rip), %rdi
	movl	%r8d, tp(%rip)
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1305:
	subl	$1, %eax
	leaq	.LC35(%rip), %rdi
	movl	%eax, tp(%rip)
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	call	die
.L1301:
	movl	24(%rdi), %esi
	movl	%eax, %ecx
	xorl	%eax, %eax
	movl	$6, %edx
	leaq	.LC42(%rip), %rdi
	movl	%r8d, tp(%rip)
	call	die
.L1306:
	movl	24(%rax), %esi
	leaq	.LC109(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1288:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rcx), %esi
	leaq	.LC35(%rip), %rdi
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
.L1264:
	movslq	tp(%rip), %rax
	leaq	.LC33(%rip), %rsi
	leaq	.LC111(%rip), %rdi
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
.LFE98:
	.size	parse_file_buf.isra.0, .-parse_file_buf.isra.0
	.section	.rodata.str1.1
.LC112:
	.string	"main"
.LC113:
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
	leaq	.LC98(%rip), %rax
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
	jle	.L1308
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1309:
	leaq	0(%rbp,%rbp,2), %r12
	salq	$5, %r12
	leaq	(%rbx,%r12), %rdx
	movl	88(%rdx), %esi
	movq	80(%rdx), %rdi
	call	check_stmts
	movq	fns(%rip), %rbx
	leaq	.LC112(%rip), %rsi
	movq	8(%rbx,%r12), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	sete	%al
	addq	$1, %rbp
	orl	%eax, %r13d
	cmpl	%ebp, nfns(%rip)
	jg	.L1309
	testb	%r13b, %r13b
	je	.L1308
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
.L1308:
	.cfi_restore_state
	leaq	.LC113(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE86:
	.size	load_pipeline, .-load_pipeline
	.section	.rodata.str1.1
.LC114:
	.string	"%s/src/lang/%s.lyn"
.LC115:
	.string	"%s/%s.lyn"
.LC116:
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
	leaq	.LC114(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	movq	%rbx, %r8
	call	snprintf@PLT
	leaq	.LC8(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L1324
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	.cfi_offset 6, -48
.L1314:
	movl	nloaded(%rip), %eax
	testl	%eax, %eax
	jle	.L1315
	movq	loaded(%rip), %rbx
	leaq	(%rbx,%rax,8), %rbp
	jmp	.L1317
	.p2align 4,,10
	.p2align 3
.L1325:
	addq	$8, %rbx
	cmpq	%rbp, %rbx
	je	.L1315
.L1317:
	movq	(%rbx), %rdi
	leaq	32(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1325
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L1313
	.p2align 4,,10
	.p2align 3
.L1315:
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
.L1313:
	movq	1064(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1326
	movq	1088(%rsp), %rbp
	.cfi_restore 6
	movq	1080(%rsp), %rbx
	movq	1096(%rsp), %r12
	addq	$1128, %rsp
	.cfi_def_cfa_offset 8
	ret
.L1324:
	.cfi_def_cfa_offset 1136
	call	lyn_root
	movq	%rbx, %r8
	movl	$1024, %esi
	leaq	.LC115(%rip), %rdx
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
	jne	.L1314
	movq	%rbx, %rsi
	leaq	.LC116(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1326:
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
.LC117:
	.string	"--version"
.LC118:
	.string	"lyn 1.5.0-wave2"
.LC119:
	.string	"--fmt"
.LC120:
	.string	"m %s\n\n"
.LC121:
	.string	"r %s {\n"
.LC122:
	.string	"  %s: I\n"
.LC123:
	.string	"}\n"
.LC124:
	.string	"e %s {\n"
.LC125:
	.string	"  %s\n"
.LC126:
	.string	".f "
.LC127:
	.string	"f "
.LC128:
	.string	"%s("
.LC129:
	.string	"%s: I"
.LC130:
	.string	") > U / io {\n  /* body */\n}\n"
.LC131:
	.string	"harness"
.LC132:
	.string	"li "
.LC133:
	.string	"\n#"
	.section	.rodata.str1.8
	.align 8
.LC134:
	.string	"E540: prose/markdown is not wire\n"
	.section	.rodata.str1.1
.LC135:
	.string	"E542:need-kind\n"
.LC136:
	.string	"\"li\""
.LC137:
	.string	"lyn_intent"
	.section	.rodata.str1.8
	.align 8
.LC138:
	.string	"E540: not a lyn_intent envelope\n"
	.section	.rodata.str1.1
.LC139:
	.string	"\"k\""
.LC140:
	.string	"\"c\""
.LC141:
	.string	"\"r\""
.LC142:
	.string	"\"b\""
.LC143:
	.string	"\"f\""
.LC144:
	.string	"E542:need-kind-or-fields\n"
.LC145:
	.string	"b "
	.section	.rodata.str1.8
	.align 8
.LC146:
	.base64	"eyJsaSI6MSwiayI6IiVzIiwiYyI6JXMsInIiOiIlcyIsImIiOiIlcyIsImYiOiVzfQoA"
	.section	.rodata.str1.1
.LC147:
	.string	"--vm"
.LC148:
	.string	"--compile"
.LC149:
	.string	"-o"
.LC150:
	.string	"compile: no main"
	.section	.rodata.str1.8
	.align 8
.LC151:
	.string	"compile: control-flow use eval for now"
	.section	.rodata.str1.1
.LC152:
	.string	"write"
.LC153:
	.string	"LYNBC001"
.LC154:
	.base64	"Y29tcGlsZWQgJXMg4oaSICVzCgA="
.LC155:
	.string	"--check"
.LC156:
	.string	"--safe-check"
.LC157:
	.string	"check ok"
.LC158:
	.string	"no main"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB91:
	.cfi_startproc
	subq	$200, %rsp
	.cfi_def_cfa_offset 208
	movq	%fs:40, %rax
	movq	%rax, 136(%rsp)
	xorl	%eax, %eax
	movq	%rbx, 152(%rsp)
	cmpl	$1, %edi
	.cfi_offset 3, -56
	jle	.L1491
	movq	8(%rsi), %rbx
	movq	%r12, 168(%rsp)
	.cfi_offset 12, -40
	movq	%rsi, %r12
	leaq	.LC117(%rip), %rsi
	movq	%r13, 176(%rsp)
	.cfi_offset 13, -32
	movl	%edi, %r13d
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1492
	leaq	.LC119(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 160(%rsp)
	.cfi_offset 6, -48
	call	strcmp@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L1331
	cmpl	$2, %r13d
	je	.L1488
	movq	16(%r12), %rdi
	movq	%r14, 184(%rsp)
	.cfi_offset 14, -24
	call	load_pipeline
	movq	cur_mod(%rip), %rsi
	xorl	%eax, %eax
	leaq	.LC120(%rip), %rdi
	call	printf@PLT
	cmpl	$0, nrecs(%rip)
	jle	.L1333
	xorl	%r14d, %r14d
	leaq	.LC123(%rip), %r12
	.p2align 4
	.p2align 3
.L1336:
	movq	recs(%rip), %rax
	movq	%r14, %r13
	leaq	.LC121(%rip), %rdi
	salq	$5, %r13
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	movl	24(%rax), %esi
	testl	%esi, %esi
	jle	.L1334
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1335:
	movq	8(%rax), %rax
	leaq	.LC122(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 24(%rax)
	jg	.L1335
.L1334:
	movq	%r12, %rdi
	addq	$1, %r14
	call	puts@PLT
	cmpl	%r14d, nrecs(%rip)
	jg	.L1336
.L1333:
	cmpl	$0, nenums(%rip)
	jle	.L1337
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	leaq	.LC123(%rip), %r12
	.p2align 4
	.p2align 3
.L1340:
	movq	enums(%rip), %rax
	leaq	.LC124(%rip), %rdi
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	movl	16(%rax), %ecx
	testl	%ecx, %ecx
	jle	.L1338
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1339:
	movq	8(%rax), %rax
	leaq	.LC125(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 16(%rax)
	jg	.L1339
.L1338:
	movq	%r12, %rdi
	addl	$1, %r14d
	addq	$24, %r13
	call	puts@PLT
	cmpl	nenums(%rip), %r14d
	jl	.L1340
.L1337:
	cmpl	$0, nfns(%rip)
	jle	.L1482
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1346:
	movq	fns(%rip), %r12
	addq	%r13, %r12
	cmpb	$0, 16(%r12)
	je	.L1341
	leaq	.LC126(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L1342:
	movq	8(%r12), %rsi
	leaq	.LC128(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	32(%r12), %edx
	testl	%edx, %edx
	jle	.L1343
	xorl	%ebx, %ebx
	jmp	.L1345
	.p2align 4,,10
	.p2align 3
.L1344:
	movq	%rbx, %rax
	leaq	.LC129(%rip), %rdi
	addq	$1, %rbx
	salq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	cmpl	%ebx, 32(%r12)
	jle	.L1343
.L1345:
	testq	%rbx, %rbx
	je	.L1344
	leaq	.LC52(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1344
.L1331:
	.cfi_restore 14
	leaq	.LC131(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1347
	cmpl	$2, %r13d
	je	.L1488
	movq	16(%r12), %rdi
	call	read_file
	movl	$8388627, %edx
	movq	%rax, %rbx
	movq	%rax, %rbp
	jmp	.L1348
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1350:
	addq	$1, %rbp
.L1348:
	movzbl	0(%rbp), %r12d
	leal	-9(%r12), %eax
	cmpb	$23, %al
	ja	.L1349
	btq	%rax, %rdx
	jc	.L1350
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1403
.L1361:
	movq	%rbx, %r12
	testq	%rbx, %rbx
	jne	.L1353
	jmp	.L1493
	.p2align 4,,10
	.p2align 3
.L1362:
	movb	$0, (%rax)
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1363
	leaq	1(%r13), %r12
.L1353:
	cmpb	$0, (%r12)
	je	.L1357
	movl	$10, %esi
	movq	%r12, %rdi
	call	strchr@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1362
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1363
.L1357:
	cmpb	$123, 0(%rbp)
	je	.L1355
.L1484:
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	testq	%rbx, %rbx
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	je	.L1360
	xorl	%eax, %eax
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	xorl	%ebp, %ebp
	movq	%rax, 24(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.L1359
	.p2align 4,,10
	.p2align 3
.L1494:
	cmpb	$32, 1(%rbx)
	jne	.L1370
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
.L1371:
	testq	%r15, %r15
	je	.L1379
	movb	$10, (%r15)
	leaq	1(%r15), %rbx
.L1359:
	cmpb	$0, (%rbx)
	je	.L1379
	movl	$10, %esi
	movq	%rbx, %rdi
	call	strchr@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L1368
	movb	$0, (%rax)
.L1368:
	movzbl	(%rbx), %eax
	cmpl	$107, %eax
	je	.L1494
.L1370:
	cmpl	$99, %eax
	jne	.L1373
	cmpb	$32, 1(%rbx)
	jne	.L1373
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
	jmp	.L1371
	.p2align 4,,10
	.p2align 3
.L1343:
	.cfi_restore 15
	leaq	.LC130(%rip), %rdi
	addl	$1, %ebp
	addq	$96, %r13
	call	puts@PLT
	cmpl	nfns(%rip), %ebp
	jl	.L1346
.L1482:
	movq	160(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r14
	.cfi_restore 14
.L1330:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1495
	movq	152(%rsp), %rbx
	.cfi_restore 3
	movq	168(%rsp), %r12
	.cfi_restore 12
	xorl	%eax, %eax
	movq	176(%rsp), %r13
	.cfi_restore 13
	addq	$200, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1341:
	.cfi_def_cfa_offset 208
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC127(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1342
.L1492:
	.cfi_restore 6
	.cfi_restore 14
	leaq	.LC118(%rip), %rdi
	call	puts@PLT
	jmp	.L1330
.L1347:
	.cfi_offset 6, -48
	leaq	.LC147(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1381
	cmpl	$2, %r13d
	je	.L1488
	movq	16(%r12), %rdi
	call	bc_run
	movq	160(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1330
	.p2align 4,,10
	.p2align 3
.L1373:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$114, %eax
	jne	.L1375
	cmpb	$32, 1(%rbx)
	jne	.L1375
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
	jmp	.L1371
.L1375:
	movl	$2, %edx
	leaq	.LC145(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1496
	movl	$2, %edx
	leaq	.LC127(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1497
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L1371
	cmpb	$108, %al
	je	.L1371
	movq	%rbx, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1371
	jmp	.L1490
.L1496:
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
	jmp	.L1371
.L1379:
	testq	%rbp, %rbp
	je	.L1360
	testq	%r12, %r12
	je	.L1360
	movq	16(%rsp), %r8
	testq	%r13, %r13
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orb	%dl, %al
	jne	.L1360
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.L1360
	movq	%rax, %r9
	movq	%rbp, %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	leaq	.LC146(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	184(%rsp), %r14
	.cfi_restore 14
	movq	192(%rsp), %r15
	.cfi_restore 15
	jmp	.L1330
.L1497:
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
	jmp	.L1371
.L1349:
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1361
	testb	%r12b, %r12b
	je	.L1357
	cmpb	$123, %r12b
	je	.L1357
.L1403:
	movl	$3, %edx
	leaq	.LC132(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1484
	leaq	.LC133(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1361
	jmp	.L1484
.L1381:
	leaq	.LC148(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1498
	leaq	.LC155(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1397
	leaq	.LC156(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1397
	cmpb	$45, (%rbx)
	je	.L1488
	movq	%rbx, %rdi
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1399
.L1401:
	movq	8(%rbp), %rdi
	leaq	.LC112(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r12d
	addq	$96, %rbp
.L1399:
	cmpl	%r12d, %r13d
	jg	.L1401
	testq	%rbx, %rbx
	je	.L1499
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1330
.L1355:
	.cfi_restore_state
	leaq	.LC136(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1500
.L1365:
	leaq	.LC139(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1366
	leaq	.LC140(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1366
	leaq	.LC141(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1366
	leaq	.LC142(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1366
	leaq	.LC143(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1366
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L1501
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1330
.L1498:
	.cfi_restore_state
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	cmpl	$4, %r13d
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jle	.L1332
	movq	24(%r12), %rdi
	leaq	.LC149(%rip), %rsi
	call	strcmp@PLT
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L1332
	movq	16(%r12), %rdi
	xorl	%ebp, %ebp
	call	load_pipeline
	movl	$8, %ecx
	movl	%r15d, %eax
	leaq	96(%rsp), %rdi
	rep stosl
	movl	nfns(%rip), %r14d
	movq	fns(%rip), %rbx
	jmp	.L1383
.L1385:
	movq	8(%rbx), %rdi
	leaq	.LC112(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbx, %rbp
	addl	$1, %r15d
	addq	$96, %rbx
.L1383:
	cmpl	%r14d, %r15d
	jl	.L1385
	testq	%rbp, %rbp
	je	.L1502
	xorl	%ebx, %ebx
	cmpl	$0, 88(%rbp)
	jle	.L1392
	.p2align 4
	.p2align 3
.L1389:
	movq	%rbx, %rax
	salq	$7, %rax
	addq	80(%rbp), %rax
	movl	(%rax), %edx
	testl	%edx, %edx
	je	.L1409
	cmpl	$3, %edx
	jne	.L1387
.L1409:
	movq	16(%rax), %rsi
	leaq	96(%rsp), %rdi
	addq	$1, %rbx
	call	compile_expr
	cmpl	%ebx, 88(%rbp)
	jg	.L1389
.L1392:
	movl	108(%rsp), %edx
	cmpl	%edx, 104(%rsp)
	jl	.L1391
	testl	%edx, %edx
	leal	(%rdx,%rdx), %eax
	movl	$256, %edx
	movq	96(%rsp), %rdi
	cmove	%edx, %eax
	movslq	%eax, %rsi
	movl	%eax, 108(%rsp)
	call	realloc@PLT
	movq	%rax, 96(%rsp)
.L1391:
	movslq	104(%rsp), %rax
	leaq	.LC71(%rip), %rsi
	leal	1(%rax), %edx
	movl	%edx, 104(%rsp)
	movq	96(%rsp), %rdx
	movb	$0, (%rdx,%rax)
	movq	32(%r12), %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1503
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	xorl	%ebx, %ebx
	leaq	.LC153(%rip), %rdi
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
	jmp	.L1395
.L1396:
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
.L1395:
	cmpl	%ebx, 120(%rsp)
	jg	.L1396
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
	leaq	.LC154(%rip), %rsi
	call	fprintf@PLT
	movq	160(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r14
	.cfi_restore 14
	movq	192(%rsp), %r15
	.cfi_restore 15
	jmp	.L1330
.L1501:
	.cfi_offset 6, -48
	movq	stdout(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1330
.L1500:
	.cfi_restore_state
	leaq	.LC137(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1365
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	leaq	.LC138(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1397:
	.cfi_restore_state
	cmpl	$2, %r13d
	je	.L1488
	movq	16(%r12), %rdi
	call	load_pipeline
	leaq	.LC157(%rip), %rdi
	call	puts@PLT
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1330
.L1493:
	.cfi_restore_state
	cmpb	$123, 0(%rbp)
	je	.L1355
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1360:
	movq	stderr(%rip), %rcx
	movl	$15, %edx
	movl	$1, %esi
	leaq	.LC135(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1363:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1490:
	movq	stderr(%rip), %rcx
	movl	$33, %edx
	movl	$1, %esi
	leaq	.LC134(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1503:
	leaq	.LC152(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1502:
	leaq	.LC150(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1387:
	leaq	.LC151(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1495:
	.cfi_restore 6
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, 160(%rsp)
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L1491:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, 160(%rsp)
	movq	%r12, 168(%rsp)
	movq	%r13, 176(%rsp)
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1332:
	call	usage
.L1499:
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC158(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1488:
	.cfi_restore_state
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L1332
.L1366:
	.cfi_restore_state
	movq	stderr(%rip), %rcx
	movl	$25, %edx
	leaq	.LC144(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
	.cfi_endproc
.LFE91:
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.type	CSWTCH.256, @object
	.size	CSWTCH.256, 4
CSWTCH.256:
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
	.quad	.LC98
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
