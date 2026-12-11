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
.LFB89:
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
.LFE89:
	.size	is_prose_line, .-is_prose_line
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC4:
	.string	"lyn 1.5.1-wave2\n  lyn <file> | --check | --fmt | harness <in> | --compile | --vm | --version\n"
	.text
	.p2align 4
	.type	usage, @function
usage:
.LFB91:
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
.LFE91:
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
.LFB85:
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
.LFE85:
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
	.string	"h_offer"
.LC24:
	.string	"h_claim"
.LC25:
	.string	"handshake_offer"
.LC26:
	.string	"handshake_claim"
.LC27:
	.string	"h_clear"
.LC28:
	.string	"handshake_clear"
.LC29:
	.string	"list_rev"
	.text
	.p2align 4
	.type	check_expr, @function
check_expr:
.LFB62:
	.cfi_startproc
	cmpl	$8, (%rdi)
	ja	.L219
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
	.long	.L224-.L126
	.text
	.p2align 4,,10
	.p2align 3
.L129:
	movq	48(%rdi), %rdi
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	call	check_expr
.L224:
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
	movl	80(%rdi), %esi
	xorl	%edx, %edx
	testl	%esi, %esi
	jle	.L136
.L135:
	movq	72(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 80(%rbx)
	jg	.L135
.L136:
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
.L139:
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
	movl	40(%rdi), %ecx
	movq	%r14, 32(%rsp)
	xorl	%edx, %edx
	testl	%ecx, %ecx
	.cfi_offset 14, -16
	jle	.L138
.L137:
	movq	32(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, 8(%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	8(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 40(%rbx)
	jg	.L137
.L138:
	movq	24(%rbx), %r14
	leaq	.LC11(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L147
	leaq	.LC12(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L147
	leaq	.LC14(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L150
	leaq	.LC15(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L150
	leaq	.LC17(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L153
	testq	%rbp, %rbp
	je	.L152
	cmpb	$0, 42(%rbp)
	je	.L225
	.p2align 4
	.p2align 3
.L152:
	movl	$2, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L140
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
	je	.L159
	cmpl	$6, %r14d
	jne	.L144
.L159:
	cmpl	$1, %eax
	je	.L146
	cmpl	$6, %eax
	je	.L146
.L144:
	leaq	.LC10(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L128:
	.cfi_restore 14
	movl	$0, 4(%rdi)
	xorl	%eax, %eax
.L227:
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
.L133:
	.cfi_restore_state
	movl	$2, 4(%rdi)
.L140:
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
.L146:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	movl	$1, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L139
	.p2align 4,,10
	.p2align 3
.L147:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L149
	cmpb	$0, 40(%rbp)
	je	.L226
.L149:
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
.L150:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L152
	cmpb	$0, 41(%rbp)
	jne	.L152
	leaq	.LC16(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L153:
	leaq	.LC19(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L152
	leaq	.LC20(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L146
	leaq	.LC21(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L146
	leaq	.LC22(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L146
	leaq	.LC23(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L152
	leaq	.LC24(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L152
	leaq	.LC25(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L152
	leaq	.LC26(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L152
	leaq	.LC27(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L154
	leaq	.LC28(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L154
	leaq	.LC29(%rip), %rsi
	movq	%r14, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L223
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L156
	movq	24(%rbx), %rdi
	call	find_fn
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	36(%rax), %eax
	movl	%eax, 4(%rbx)
	jmp	.L123
.L154:
	.cfi_restore_state
	xorl	%eax, %eax
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	movl	%eax, 4(%rbx)
	xorl	%eax, %eax
	jmp	.L227
.L225:
	.cfi_restore_state
	leaq	.LC18(%rip), %rdi
	call	die
.L219:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 14
	movl	$6, %eax
	ret
.L226:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -32
	.cfi_offset 6, -24
	.cfi_offset 14, -16
	leaq	.LC13(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L156:
	movl	$6, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L124
.L223:
	.cfi_restore_state
	movq	32(%rsp), %r14
	.cfi_restore 14
	jmp	.L136
	.cfi_endproc
.LFE62:
	.size	check_expr, .-check_expr
	.p2align 4
	.type	check_stmts, @function
check_stmts:
.LFB63:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L260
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
.L238:
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L230
	movq	%r12, %rsi
	call	check_expr
.L230:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L231
	movq	%r12, %rsi
	call	check_expr
.L231:
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L232
	movq	%r12, %rsi
	call	check_expr
.L232:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L233
	movl	40(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L233:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L234
	movl	56(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L234:
	movq	64(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L235
	movl	72(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L235:
	movl	104(%rbx), %eax
	testl	%eax, %eax
	jle	.L236
	xorl	%ebp, %ebp
.L237:
	movq	96(%rbx), %rax
	movq	%r12, %rdx
	movl	(%rax,%rbp,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	addq	$1, %rbp
	call	check_stmts
	cmpl	%ebp, 104(%rbx)
	jg	.L237
.L236:
	subq	$-128, %rbx
	cmpq	%r13, %rbx
	jne	.L238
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
.L260:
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
	je	.L264
.L271:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L264:
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	.L271
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movq	%rdi, %rsi
	movq	%rax, %rdi
	movl	%edx, 12(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L274
	xorl	%eax, %eax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L274:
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
.LC30:
	.string	"S"
	.section	.rodata.str1.8
	.align 8
.LC31:
	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
	.text
	.p2align 4
	.type	mk_wire.constprop.0, @function
mk_wire.constprop.0:
.LFB96:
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
	leaq	.LC30(%rip), %r9
	leaq	.LC31(%rip), %rdx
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
.LFE96:
	.size	mk_wire.constprop.0, .-mk_wire.constprop.0
	.section	.rodata.str1.1
.LC32:
	.string	"open"
.LC33:
	.string	"bad bc"
.LC34:
	.string	"%lld\n"
.LC35:
	.string	"vm op %u"
	.text
	.p2align 4
	.type	bc_run, @function
bc_run:
.LFB84:
	.cfi_startproc
	subq	$10360, %rsp
	.cfi_def_cfa_offset 10368
	movq	%fs:40, %rsi
	movq	%rsi, 10296(%rsp)
	leaq	.LC8(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L315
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
	jne	.L316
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
	je	.L280
	xorl	%ebp, %ebp
	leaq	44(%rsp), %r14
	.p2align 4
	.p2align 3
.L281:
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
	jb	.L281
.L280:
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
	jnb	.L277
	movq	%r15, 10352(%rsp)
	xorl	%r14d, %r14d
	leaq	.L285(%rip), %rbp
	.cfi_offset 15, -16
	.p2align 4
	.p2align 3
.L298:
	movzbl	(%rbx), %edx
	leaq	1(%rbx), %r15
	cmpb	$8, %dl
	ja	.L283
	movzbl	%dl, %eax
	movslq	0(%rbp,%rax,4), %rax
	addq	%rbp, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L285:
	.long	.L314-.L285
	.long	.L300-.L285
	.long	.L301-.L285
	.long	.L287-.L285
	.long	.L287-.L285
	.long	.L287-.L285
	.long	.L287-.L285
	.long	.L286-.L285
	.long	.L284-.L285
	.text
	.p2align 4,,10
	.p2align 3
.L287:
	leal	-1(%r14), %esi
	subl	$2, %r14d
	movslq	%esi, %rax
	movslq	%r14d, %r14
	leaq	(%rax,%rax,4), %rax
	movq	56(%rsp,%rax,8), %rcx
	leaq	(%r14,%r14,4), %rax
	movq	56(%rsp,%rax,8), %rax
	cmpb	$3, %dl
	je	.L317
	cmpb	$4, %dl
	jne	.L318
	subq	%rcx, %rax
	movq	%rax, %rcx
.L292:
	leaq	(%r14,%r14,4), %rax
	pxor	%xmm0, %xmm0
	movq	%r15, %rbx
	movl	%esi, %r14d
	movl	$1, 48(%rsp,%rax,8)
	movq	%rcx, 56(%rsp,%rax,8)
	movl	$0, 80(%rsp,%rax,8)
	movups	%xmm0, 64(%rsp,%rax,8)
	cmpq	%r13, %rbx
	jb	.L298
	.p2align 4
	.p2align 3
.L314:
	movq	10352(%rsp), %r15
	.cfi_restore 15
.L277:
	movq	10296(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L319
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
.L284:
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
.L290:
	cmpq	%r13, %rbx
	jb	.L298
	jmp	.L314
	.p2align 4,,10
	.p2align 3
.L286:
	subl	$1, %r14d
	movslq	%r14d, %rax
	leaq	(%rax,%rax,4), %rdx
	imulq	$40, %rax, %rax
	cmpl	$2, 48(%rsp,%rdx,8)
	je	.L320
	movq	56(%rsp,%rax), %rsi
	leaq	.LC34(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L297:
	movq	%r15, %rbx
	jmp	.L290
.L301:
	xorl	%eax, %eax
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L288:
	movzbl	1(%rbx,%rax), %edx
	leal	0(,%rax,8), %ecx
	addq	$1, %rax
	salq	%cl, %rdx
	orq	%rdx, %rsi
	cmpq	$8, %rax
	jne	.L288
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
	jmp	.L290
.L300:
	xorl	%eax, %eax
	xorl	%esi, %esi
	.p2align 5
	.p2align 4
	.p2align 3
.L289:
	movzbl	1(%rbx,%rax), %edx
	leal	0(,%rax,8), %ecx
	addq	$1, %rax
	salq	%cl, %rdx
	orq	%rdx, %rsi
	cmpq	$8, %rax
	jne	.L289
	movslq	%r14d, %rax
	pxor	%xmm0, %xmm0
	addq	$9, %rbx
	addl	$1, %r14d
	leaq	(%rax,%rax,4), %rax
	movl	$1, 48(%rsp,%rax,8)
	movq	%rsi, 56(%rsp,%rax,8)
	movl	$0, 80(%rsp,%rax,8)
	movups	%xmm0, 64(%rsp,%rax,8)
	jmp	.L290
.L318:
	cmpb	$5, %dl
	je	.L321
	testq	%rcx, %rcx
	je	.L292
	cqto
	idivq	%rcx
	movq	%rax, %rcx
	jmp	.L292
.L321:
	imulq	%rax, %rcx
	jmp	.L292
.L317:
	addq	%rax, %rcx
	jmp	.L292
.L320:
	movq	64(%rsp,%rax), %rdi
	call	puts@PLT
	jmp	.L297
.L283:
	movzbl	%dl, %esi
	leaq	.LC35(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L315:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC32(%rip), %rdi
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
.L319:
	.cfi_restore 15
	movq	%r15, 10352(%rsp)
	.cfi_remember_state
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L316:
	.cfi_restore_state
	leaq	.LC33(%rip), %rdi
	xorl	%eax, %eax
	movq	%r15, 10352(%rsp)
	.cfi_offset 15, -16
	call	die
	.cfi_endproc
.LFE84:
	.size	bc_run, .-bc_run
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
	je	.L323
	cmpb	$0, (%rax)
	jne	.L322
.L323:
	leaq	.LC38(%rip), %rdi
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	call	getenv@PLT
	testq	%rax, %rax
	je	.L326
	leaq	.LC38(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	14(%rax), %rdi
.L325:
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
.L322:
	.cfi_def_cfa_offset 32
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L326:
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	movl	$15, %edi
	leaq	.LC36(%rip), %rbp
	jmp	.L325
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
	jnb	.L432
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
	jmp	.L333
	.p2align 4,,10
	.p2align 3
.L491:
	movl	$8388627, %edx
	movsbl	%cl, %ebx
	btq	%rax, %rdx
	jnc	.L337
	movq	%r13, src_i(%rip)
	movq	%r13, %rbp
	cmpb	$10, %cl
	je	.L490
.L334:
	cmpq	%r14, %rbp
	jnb	.L481
.L333:
	leaq	(%r15,%rbp), %r12
	leaq	1(%rbp), %r13
	movzbl	(%r12), %ecx
	leal	-9(%rcx), %eax
	cmpb	$23, %al
	jbe	.L491
	movzbl	%cl, %ebx
	cmpb	$47, %cl
	jne	.L337
	cmpq	%r14, %r13
	jnb	.L337
	cmpb	$47, (%r15,%r13)
	je	.L492
.L337:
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
	jne	.L493
	testw	$2048, %di
	jne	.L494
	cmpl	$34, %ebx
	je	.L495
	cmpl	$58, %ebx
	je	.L496
	cmpl	$61, %ebx
	je	.L497
	cmpl	$33, %ebx
	je	.L498
	cmpl	$60, %ebx
	je	.L499
	cmpl	$62, %ebx
	je	.L500
	cmpl	$45, %ebx
	jne	.L402
	cmpq	%r14, %r13
	jnb	.L403
	cmpb	$62, (%r15,%r13)
	je	.L404
.L403:
	movl	$31, %eax
	jmp	.L393
	.p2align 4,,10
	.p2align 3
.L493:
	movl	12(%rsp), %r11d
	movq	%r13, %rax
	xorl	%ebx, %ebx
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L344:
	cmpq	%r14, %rax
	jnb	.L501
.L347:
	movzbl	(%r15,%rax), %edi
	movq	%rdi, %rcx
	testb	$8, (%r9,%rdi,2)
	jne	.L351
	cmpb	$95, %dil
	jne	.L487
	addq	$1, %rax
	movl	%edx, %r10d
	cmpq	%r14, %rax
	jb	.L347
.L501:
	testb	$8, -2(%r9)
	jne	.L344
.L487:
	testb	%bl, %bl
	je	.L353
	movl	%r11d, line_no(%rip)
.L353:
	testb	%r10b, %r10b
	je	.L350
	movq	%rax, src_i(%rip)
	movq	%rax, %r13
.L350:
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
	jb	.L333
.L481:
	movq	72(%rsp), %rbx
	.cfi_restore 3
	movq	88(%rsp), %r12
	.cfi_restore 12
	movq	96(%rsp), %r13
	.cfi_restore 13
	movq	112(%rsp), %r15
	.cfi_restore 15
.L332:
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
.L351:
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
	jmp	.L344
	.p2align 4,,10
	.p2align 3
.L496:
	cmpq	%r14, %r13
	jnb	.L389
	cmpb	$61, (%r15,%r13)
	je	.L502
.L389:
	movl	$11, %eax
.L393:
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
	jmp	.L334
	.p2align 4,,10
	.p2align 3
.L497:
	cmpq	%r14, %r13
	jnb	.L391
	cmpb	$61, (%r15,%r13)
	je	.L392
.L431:
	movl	$27, %eax
	jmp	.L393
	.p2align 4,,10
	.p2align 3
.L494:
	subl	$48, %ebx
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	movq	%r13, %rbp
	movslq	%ebx, %rbx
	jmp	.L357
	.p2align 4,,10
	.p2align 3
.L504:
	subl	$48, %ebx
	movl	$1, %edx
	movslq	%ebx, %rbx
.L359:
	addq	%rdi, %rbx
.L357:
	cmpq	%r14, %rbp
	jnb	.L503
	movzbl	(%r15,%rbp), %edi
	movq	%rdi, %rax
	testb	$8, 1(%r9,%rdi,2)
	je	.L489
	leaq	(%rbx,%rbx,4), %rdi
	addq	$1, %rbp
	movzbl	%al, %ebx
	addq	%rdi, %rdi
	cmpb	$10, %al
	jne	.L504
	addl	$1, %ecx
	movl	$1, %esi
	movl	$1, %edx
	movq	$-38, %rbx
	jmp	.L359
	.p2align 4,,10
	.p2align 3
.L489:
	testb	%sil, %sil
	je	.L362
	movl	%ecx, line_no(%rip)
.L362:
	testb	%dl, %dl
	je	.L505
	movq	%rbp, src_i(%rip)
.L364:
	movl	$2, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rbx, 48(%rsp)
.L482:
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
	jmp	.L334
	.p2align 4,,10
	.p2align 3
.L490:
	addl	$1, 12(%rsp)
	movl	12(%rsp), %eax
	movl	%eax, line_no(%rip)
	jmp	.L334
	.p2align 4,,10
	.p2align 3
.L495:
	cmpq	%r14, %r13
	jnb	.L371
	movl	12(%rsp), %esi
	movq	%r13, %rbx
	movl	$1, %edi
	jmp	.L370
	.p2align 4,,10
	.p2align 3
.L372:
	cmpb	$10, %al
	leal	1(%rsi), %ecx
	movq	%rbp, %rbx
	cmove	%ecx, %esi
	cmove	%edi, %edx
.L375:
	cmpq	%r14, %rbx
	jnb	.L506
.L370:
	leaq	(%r15,%rbx), %rcx
	leaq	1(%rbx), %rbp
	movzbl	(%rcx), %eax
	cmpb	$34, %al
	je	.L507
	cmpb	$92, %al
	jne	.L372
	cmpq	%r14, %rbp
	jnb	.L508
	addq	$2, %rbx
	cmpb	$10, (%r15,%rbp)
	jne	.L375
	addl	$1, %esi
	movl	$1, %edx
	cmpq	%r14, %rbx
	jb	.L370
.L506:
	testb	%dl, %dl
	je	.L381
	movl	%esi, line_no(%rip)
.L381:
	movq	%rbx, src_i(%rip)
.L371:
	movl	12(%rsp), %esi
	leaq	.LC39(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L507:
	testb	%dl, %dl
	je	.L378
	movl	%esi, line_no(%rip)
.L378:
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
	je	.L509
.L380:
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	aalloc
	movq	%rax, %r9
	movzbl	0(%r13), %eax
	testb	%al, %al
	je	.L440
	movl	$1, %edx
	xorl	%edi, %edi
	movl	$9, %r11d
	jmp	.L387
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L383:
	movb	%al, -1(%r9,%rdx)
	movzbl	(%rsi), %eax
	movq	%rcx, %rdi
	testb	%al, %al
	je	.L510
.L443:
	addq	$1, %rdx
.L387:
	leaq	1(%rdi), %rcx
	leaq	0(%r13,%rcx), %rsi
	cmpb	$92, %al
	jne	.L383
	movzbl	(%rsi), %r10d
	testb	%r10b, %r10b
	je	.L383
	movl	$10, %eax
	cmpb	$110, %r10b
	je	.L386
	cmpb	$116, %r10b
	movl	%r10d, %eax
	cmove	%r11d, %eax
.L386:
	addq	$2, %rdi
	movb	%al, -1(%r9,%rdx)
	leaq	0(%r13,%rdi), %rsi
	movzbl	(%rsi), %eax
	testb	%al, %al
	jne	.L443
	.p2align 4
	.p2align 3
.L510:
	addq	%r9, %rdx
.L382:
	movb	$0, (%rdx)
	movl	$3, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L482
.L391:
	subl	$33, %ecx
	cmpb	$93, %cl
	ja	.L406
	leaq	.L408(%rip), %rsi
	movzbl	%cl, %ecx
	movslq	(%rsi,%rcx,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L408:
	.long	.L395-.L408
	.long	.L406-.L408
	.long	.L429-.L408
	.long	.L406-.L408
	.long	.L428-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L427-.L408
	.long	.L426-.L408
	.long	.L425-.L408
	.long	.L424-.L408
	.long	.L423-.L408
	.long	.L403-.L408
	.long	.L421-.L408
	.long	.L420-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L389-.L408
	.long	.L418-.L408
	.long	.L397-.L408
	.long	.L431-.L408
	.long	.L400-.L408
	.long	.L414-.L408
	.long	.L413-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L412-.L408
	.long	.L406-.L408
	.long	.L411-.L408
	.long	.L410-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L406-.L408
	.long	.L444-.L408
	.long	.L406-.L408
	.long	.L409-.L408
	.long	.L407-.L408
	.text
	.p2align 4,,10
	.p2align 3
.L498:
	cmpq	%r14, %r13
	jnb	.L391
	cmpb	$61, (%r15,%r13)
	je	.L511
.L395:
	movl	$34, %eax
	jmp	.L393
	.p2align 4,,10
	.p2align 3
.L499:
	cmpq	%r14, %r13
	jnb	.L397
	cmpb	$61, (%r15,%r13)
	je	.L398
.L397:
	movl	$21, %eax
	jmp	.L393
.L500:
	cmpq	%r14, %r13
	jnb	.L400
	cmpb	$61, (%r15,%r13)
	je	.L401
.L400:
	movl	$20, %eax
	jmp	.L393
.L423:
	movl	$10, %eax
	jmp	.L393
.L420:
	movl	$33, %eax
	jmp	.L393
.L421:
	movl	$13, %eax
	jmp	.L393
.L424:
	movl	$30, %eax
	jmp	.L393
.L425:
	movl	$32, %eax
	jmp	.L393
.L428:
	movl	$18, %eax
	jmp	.L393
.L429:
	movl	$15, %eax
	jmp	.L393
.L418:
	movl	$12, %eax
	jmp	.L393
.L414:
	movl	$16, %eax
	jmp	.L393
.L407:
	movl	$19, %eax
	jmp	.L393
.L409:
	movl	$7, %eax
	jmp	.L393
.L410:
	movl	$17, %eax
	jmp	.L393
.L411:
	movl	$9, %eax
	jmp	.L393
.L412:
	movl	$8, %eax
	jmp	.L393
.L413:
	movl	$14, %eax
	jmp	.L393
.L511:
	addq	$2, %rbp
	movl	$24, 32(%rsp)
	movq	%rbp, src_i(%rip)
	.p2align 4
	.p2align 3
.L483:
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
	jmp	.L334
.L398:
	addq	$2, %rbp
	movl	$25, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L483
.L401:
	addq	$2, %rbp
	movl	$26, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L483
.L505:
	movq	%r13, %rbp
	jmp	.L364
.L404:
	addq	$2, %rbp
	movl	$29, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L483
.L402:
	cmpl	$38, %ebx
	jne	.L405
	cmpq	%r14, %r13
	jnb	.L406
	cmpb	$38, (%r15,%r13)
	je	.L512
.L406:
	movl	12(%rsp), %esi
	movl	%ebx, %edx
	leaq	.LC40(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L405:
	cmpl	$124, %ebx
	jne	.L391
	cmpq	%r14, %r13
	jnb	.L406
	cmpb	$124, (%r15,%r13)
	jne	.L406
	addq	$2, %rbp
	movl	$36, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L483
.L492:
	movq	src_i(%rip), %rcx
	cmpq	%r14, %rcx
	jnb	.L481
	movq	%rcx, %rax
	xorl	%edx, %edx
	jmp	.L340
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L342:
	addq	$1, %rax
	movl	$1, %edx
	cmpq	%rax, %r14
	je	.L513
	movq	%rax, %rbp
.L340:
	cmpb	$10, (%r15,%rax)
	jne	.L342
	testb	%dl, %dl
	je	.L445
	movq	%rbp, src_i(%rip)
	jmp	.L334
.L509:
	addl	$1, line_no(%rip)
	jmp	.L380
.L503:
	testb	$8, -1(%r9)
	je	.L489
	leaq	(%rbx,%rbx,4), %rdi
	movq	$-49, %rbx
	addq	%rdi, %rdi
	jmp	.L359
.L502:
	addq	$2, %rbp
	movl	$28, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L483
.L392:
	addq	$2, %rbp
	movl	$23, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L483
.L512:
	addq	$2, %rbp
	movl	$35, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L483
.L445:
	movq	%rcx, %rbp
	jmp	.L334
.L440:
	movq	%r9, %rdx
	jmp	.L382
.L513:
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
	jmp	.L332
.L427:
	.cfi_restore_state
	movl	$4, %eax
	jmp	.L393
.L444:
	movl	$6, %eax
	jmp	.L393
.L508:
	testb	%dl, %dl
	je	.L374
	movl	%esi, line_no(%rip)
.L374:
	movq	%rbp, src_i(%rip)
	jmp	.L371
.L426:
	movl	$5, %eax
	jmp	.L393
.L432:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movl	$1, 12(%rsp)
	jmp	.L332
	.cfi_endproc
.LFE33:
	.size	lex_all, .-lex_all
	.section	.rodata.str1.1
.LC41:
	.string	""
	.section	.rodata.str1.8
	.align 8
.LC42:
	.string	"compile: unsupported (use eval) %d %s"
	.text
	.p2align 4
	.type	compile_expr, @function
compile_expr:
.LFB80:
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
	je	.L564
	cmpl	$1, %ebp
	je	.L565
	cmpl	$4, %ebp
	je	.L566
	movq	%r13, 32(%rsp)
	.cfi_offset 13, -32
	movq	24(%rsi), %r13
	cmpl	$3, %ebp
	je	.L567
	testq	%r13, %r13
	leaq	.LC41(%rip), %rax
	movq	%r14, 40(%rsp)
	cmove	%rax, %r13
	.cfi_offset 14, -24
.L546:
	movq	%r13, %rdx
	movl	%ebp, %esi
	xorl	%eax, %eax
	movq	%r15, 48(%rsp)
	leaq	.LC42(%rip), %rdi
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L564:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	%r13, 32(%rsp)
	movq	(%rdi), %rdi
	cmpl	%eax, %edx
	.cfi_offset 13, -32
	jge	.L568
.L516:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$1, (%rdi,%rdx)
	movq	8(%r12), %r12
	jmp	.L520
	.p2align 4,,10
	.p2align 3
.L569:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L519:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L518:
	leal	1(%rdx), %eax
	addl	$8, %ebp
	movl	%eax, 8(%rbx)
	movb	%r13b, (%rdi,%rdx)
	cmpl	$64, %ebp
	je	.L563
.L520:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%r12, %r13
	movl	%ebp, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r13
	cmpl	%eax, %edx
	jl	.L518
	testl	%eax, %eax
	jne	.L569
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L519
	.p2align 4,,10
	.p2align 3
.L567:
	leaq	.LC11(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L539
	movq	%r14, 40(%rsp)
	.cfi_offset 14, -24
	movl	40(%r12), %r14d
	cmpl	$1, %r14d
	je	.L570
	leaq	.LC19(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L546
	cmpl	$2, %r14d
	jne	.L546
	movq	40(%rsp), %r14
	.cfi_restore 14
.L548:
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
	jl	.L544
	testl	%eax, %eax
	je	.L557
	addl	%eax, %eax
	movslq	%eax, %rsi
.L545:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L544:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$8, (%rdi,%rdx)
.L563:
	movq	32(%rsp), %r13
	.cfi_restore 13
.L514:
	movq	8(%rsp), %rbx
	movq	16(%rsp), %rbp
	movq	24(%rsp), %r12
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L568:
	.cfi_def_cfa_offset 64
	.cfi_offset 13, -32
	testl	%eax, %eax
	je	.L549
	addl	%eax, %eax
	movslq	%eax, %rsi
.L517:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
	jmp	.L516
	.p2align 4,,10
	.p2align 3
.L566:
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
	ja	.L535
	movzbl	%al, %eax
	leaq	CSWTCH.266(%rip), %rdx
	movzbl	(%rdx,%rax), %ebp
.L535:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L536
	testl	%eax, %eax
	jne	.L571
	movl	$256, %esi
	movl	$256, %eax
.L537:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L536:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	%bpl, (%rdi,%rdx)
	jmp	.L514
	.p2align 4,,10
	.p2align 3
.L565:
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
	jl	.L523
	testl	%eax, %eax
	jne	.L572
	movl	$256, %esi
	movl	$256, %eax
.L524:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L523:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$2, (%rdi,%rdx)
	movl	24(%rbx), %eax
	movq	16(%r12), %r12
	movq	16(%rbx), %r14
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L525
	movl	%eax, %r13d
	xorl	%ebp, %ebp
	jmp	.L528
	.p2align 4,,10
	.p2align 3
.L526:
	addq	$1, %rbp
	cmpq	%rbp, %r13
	je	.L525
.L528:
	movq	(%r14,%rbp,8), %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L526
	movslq	%ebp, %rbp
.L527:
	xorl	%r12d, %r12d
	jmp	.L533
	.p2align 4,,10
	.p2align 3
.L574:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L532:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L531:
	leal	1(%rdx), %eax
	addl	$8, %r12d
	movl	%eax, 8(%rbx)
	movb	%r13b, (%rdi,%rdx)
	cmpl	$64, %r12d
	je	.L573
.L533:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%rbp, %r13
	movl	%r12d, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r13
	cmpl	%eax, %edx
	jl	.L531
	testl	%eax, %eax
	jne	.L574
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L532
	.p2align 4,,10
	.p2align 3
.L573:
	movq	32(%rsp), %r13
	.cfi_restore 13
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L514
	.p2align 4,,10
	.p2align 3
.L557:
	.cfi_offset 13, -32
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L545
	.p2align 4,,10
	.p2align 3
.L549:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L517
	.p2align 4,,10
	.p2align 3
.L539:
	leaq	.LC19(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L562
	cmpl	$2, 40(%r12)
	je	.L548
.L562:
	movq	%r14, 40(%rsp)
	.cfi_offset 14, -24
	jmp	.L546
	.p2align 4,,10
	.p2align 3
.L525:
	.cfi_offset 15, -16
	movl	28(%rbx), %eax
	cmpl	%eax, %r15d
	jl	.L529
	testl	%eax, %eax
	je	.L552
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$3, %rsi
.L530:
	movl	%eax, 28(%rbx)
	movq	%r14, %rdi
	call	realloc@PLT
	movl	24(%rbx), %r15d
	movq	%rax, 16(%rbx)
	movq	%rax, %r14
.L529:
	movslq	%r15d, %rbp
	leal	1(%r15), %r13d
	movq	%r12, (%r14,%rbp,8)
	movl	%r13d, 24(%rbx)
	jmp	.L527
	.p2align 4,,10
	.p2align 3
.L572:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L524
.L571:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L537
.L552:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	$256, %esi
	movl	$32, %eax
	jmp	.L530
.L570:
	.cfi_restore 15
	movq	32(%r12), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L541
	testl	%eax, %eax
	je	.L556
	addl	%eax, %eax
	movslq	%eax, %rsi
.L542:
	movl	%eax, 12(%rbx)
	call	realloc@PLT
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L541:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$7, (%rdi,%rdx)
	movq	32(%rsp), %r13
	.cfi_remember_state
	.cfi_restore 13
	movq	40(%rsp), %r14
	.cfi_restore 14
	jmp	.L514
.L556:
	.cfi_restore_state
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L542
	.cfi_endproc
.LFE80:
	.size	compile_expr, .-compile_expr
	.section	.rodata.str1.1
.LC43:
	.string	"line %d: ident"
.LC44:
	.string	"Unit"
.LC45:
	.string	"Int"
.LC46:
	.string	"Str"
.LC47:
	.string	"Bool"
.LC48:
	.string	"Float"
.LC49:
	.string	"List"
.LC50:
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
	jne	.L618
	movq	8(%rax), %rbx
	leal	1(%r13), %eax
	movl	%eax, tp(%rip)
	movzbl	(%rbx), %r15d
	cmpl	$85, %r15d
	jne	.L578
	cmpb	$0, 1(%rbx)
	jne	.L578
.L580:
	xorl	%r12d, %r12d
.L575:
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
.L578:
	.cfi_restore_state
	leaq	.LC44(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L580
	cmpl	$73, %r15d
	jne	.L582
	cmpb	$0, 1(%rbx)
	je	.L575
.L582:
	leaq	.LC45(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L575
	cmpl	$83, %r15d
	jne	.L585
	cmpb	$0, 1(%rbx)
	je	.L586
.L585:
	leaq	.LC46(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L586
	cmpl	$66, %r15d
	jne	.L588
	cmpb	$0, 1(%rbx)
	je	.L589
.L588:
	leaq	.LC47(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L589
	cmpl	$70, %r15d
	jne	.L591
	cmpb	$0, 1(%rbx)
	jne	.L591
.L592:
	movl	$4, %r12d
	jmp	.L575
	.p2align 4,,10
	.p2align 3
.L591:
	leaq	.LC48(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L592
	cmpl	$76, %r15d
	jne	.L598
	cmpb	$0, 1(%rbx)
	je	.L594
.L598:
	leaq	.LC49(%rip), %rsi
	movq	%rbx, %rdi
	movl	$6, %r12d
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L575
.L594:
	cmpl	$8, 32(%r14,%rbp)
	je	.L619
.L595:
	movl	$5, %r12d
	jmp	.L575
	.p2align 4,,10
	.p2align 3
.L586:
	movl	$2, %r12d
	jmp	.L575
	.p2align 4,,10
	.p2align 3
.L589:
	movl	$3, %r12d
	jmp	.L575
.L619:
	addl	$2, %r13d
	movl	%r13d, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %r14
	movl	(%r14), %ecx
	cmpl	$9, %ecx
	jne	.L620
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L595
.L618:
	movl	24(%rax), %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L620:
	movl	24(%r14), %esi
	movl	$9, %edx
	leaq	.LC50(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE45:
	.size	parse_ty, .-parse_ty
	.section	.rodata.str1.1
.LC53:
	.string	"true"
.LC55:
	.string	"false"
.LC57:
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
	je	.L622
	cmpl	$3, %ecx
	je	.L656
	leaq	.LC53(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L657
	leaq	.LC55(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L658
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	leaq	0(%rbp,%rdx), %rsi
	movl	(%rsi), %eax
	cmpl	$8, %eax
	je	.L659
	cmpl	$1, %eax
	je	.L660
	cmpl	$4, %eax
	je	.L661
	movl	24(%rsi), %esi
	leaq	.LC57(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L657:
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
.L621:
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
.L622:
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
	jmp	.L621
	.p2align 4,,10
	.p2align 3
.L656:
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
	jmp	.L621
	.p2align 4,,10
	.p2align 3
.L658:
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
	jmp	.L621
	.p2align 4,,10
	.p2align 3
.L659:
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
	je	.L662
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	movl	$32, %esi
	.cfi_offset 14, -24
	movl	$4, %r14d
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	xorl	%r15d, %r15d
.L629:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L635:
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
	je	.L663
	cmpl	$9, %edx
	jne	.L664
	leal	1(%r15), %edx
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	%rdx, %rbp
	salq	$3, %rdx
.L630:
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
	jmp	.L621
	.p2align 4,,10
	.p2align 3
.L660:
	movl	32(%rbp,%rdx), %eax
	leal	1(%rcx), %ebx
	movq	8(%rsi), %r12
	movl	%ebx, tp(%rip)
	cmpl	$13, %eax
	je	.L665
.L637:
	cmpl	$4, %eax
	je	.L666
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
	jmp	.L621
	.p2align 4,,10
	.p2align 3
.L661:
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
	jne	.L667
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L621
	.p2align 4,,10
	.p2align 3
.L662:
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L630
	.p2align 4,,10
	.p2align 3
.L665:
	movq	%r14, 40(%rsp)
	leaq	64(%rbp,%rdx), %r8
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L639:
	cmpl	$1, (%r8)
	jne	.L668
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
	je	.L639
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L637
	.p2align 4,,10
	.p2align 3
.L666:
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
	je	.L669
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	.cfi_offset 14, -24
	xorl	%r14d, %r14d
	movl	$32, %esi
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	movl	$4, %r15d
.L641:
	movq	%r12, %rdi
	call	realloc@PLT
	movq	%rax, %r12
.L645:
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
	je	.L670
	cmpl	$5, %ecx
	jne	.L671
	leal	1(%r14), %ebp
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %rcx
	salq	$3, %rbp
.L642:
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
	jmp	.L621
	.p2align 4,,10
	.p2align 3
.L663:
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	1(%r15), %rax
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	movq	%rax, %r15
	cmpl	%eax, %r14d
	jg	.L635
	leal	(%r14,%r14), %esi
	movl	%esi, %r14d
	salq	$3, %rsi
	jmp	.L629
	.p2align 4,,10
	.p2align 3
.L670:
	leaq	1(%r14), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, %r14
	cmpl	%eax, %r15d
	jg	.L645
	leal	(%r15,%r15), %esi
	movl	%esi, %r15d
	salq	$3, %rsi
	jmp	.L641
.L669:
	.cfi_restore 14
	.cfi_restore 15
	xorl	%ebp, %ebp
	xorl	%ecx, %ecx
	xorl	%r12d, %r12d
	jmp	.L642
.L667:
	movl	24(%rbp), %esi
	movl	$5, %edx
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	leaq	.LC50(%rip), %rdi
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L668:
	movl	24(%r8), %esi
	leal	1(%rbx), %edx
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, tp(%rip)
	call	die
.L664:
	movl	24(%rax), %esi
	movl	%edx, %ecx
	leaq	.LC50(%rip), %rdi
	xorl	%eax, %eax
	movl	$9, %edx
	call	die
.L671:
	movl	24(%rax), %eax
	movl	$5, %edx
	leaq	.LC50(%rip), %rdi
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
	jmp	.L673
	.p2align 4,,10
	.p2align 3
.L679:
	cmpl	$33, %edx
	jne	.L678
	movl	$47, %r13d
.L674:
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
.L673:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$32, %edx
	jne	.L679
	movl	$42, %r13d
	jmp	.L674
	.p2align 4,,10
	.p2align 3
.L678:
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
	jmp	.L681
	.p2align 4,,10
	.p2align 3
.L687:
	cmpl	$31, %edx
	jne	.L686
	movl	$45, %r13d
.L682:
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
.L681:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$30, %edx
	jne	.L687
	movl	$43, %r13d
	jmp	.L682
	.p2align 4,,10
	.p2align 3
.L686:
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
	je	.L691
	cmpl	$24, %eax
	je	.L692
	cmpl	$21, %eax
	je	.L693
	cmpl	$20, %eax
	je	.L694
	cmpl	$25, %eax
	je	.L695
	movq	%rbp, %rbx
	movl	$71, %r12d
	cmpl	$26, %eax
	je	.L689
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
.L691:
	.cfi_restore_state
	movl	$61, %r12d
.L689:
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
.L693:
	.cfi_restore_state
	movl	$60, %r12d
	jmp	.L689
	.p2align 4,,10
	.p2align 3
.L692:
	movl	$33, %r12d
	jmp	.L689
	.p2align 4,,10
	.p2align 3
.L694:
	movl	$62, %r12d
	jmp	.L689
	.p2align 4,,10
	.p2align 3
.L695:
	movl	$76, %r12d
	jmp	.L689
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
	je	.L699
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L699:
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
	je	.L699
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
	je	.L705
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L705:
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
	je	.L705
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE52:
	.size	parse_or, .-parse_or
	.section	.rodata.str1.1
.LC59:
	.string	"return"
.LC60:
	.string	"while"
.LC61:
	.string	"if"
.LC62:
	.string	"else"
.LC63:
	.string	"match"
.LC64:
	.string	"line %d: match pat"
.LC65:
	.string	"=>"
.LC66:
	.string	"line %d: match arm >"
.LC67:
	.string	"for"
.LC68:
	.string	"in"
.LC69:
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
	leaq	.LC59(%rip), %rdi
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
	jne	.L711
	movslq	tp(%rip), %rdx
	movq	%rbp, 384(%rsp)
	.cfi_offset 6, -48
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$17, %edx
	je	.L712
	cmpl	$14, %edx
	je	.L787
	leaq	.LC60(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L716
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$16, 0(%rbp,%rdx)
	je	.L788
	leaq	.LC61(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L723
	movslq	%eax, %rdx
	movq	%r12, 392(%rsp)
	salq	$5, %rdx
	cmpl	$15, 0(%rbp,%rdx)
	.cfi_offset 12, -40
	je	.L789
	leaq	.LC63(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L734
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L733:
	call	parse_or
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$6, %ecx
	jne	.L790
	leaq	32(%rbp,%rax), %rsi
	addl	$1, %edx
	xorl	%r12d, %r12d
	movl	(%rsi), %eax
	movl	%edx, tp(%rip)
	cmpl	$7, %eax
	je	.L791
	movl	$0, 48(%rsp)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
.L736:
	testl	%eax, %eax
	je	.L792
	cmpl	$2, %eax
	je	.L793
	cmpl	$1, %eax
	jne	.L740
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
	jne	.L786
	movq	8(%rsi), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, 16(%rcx)
.L739:
	movslq	%edx, %rax
	salq	$5, %rax
	movl	0(%rbp,%rax), %eax
	cmpl	$20, %eax
	je	.L782
	cmpl	$29, %eax
	je	.L782
	leaq	.LC65(%rip), %rdi
	movq	%rcx, (%rsp)
	call	match_id
	movl	tp(%rip), %edx
	movq	(%rsp), %rcx
	testb	%al, %al
	jne	.L744
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	je	.L782
	movl	24(%rax), %esi
	leaq	.LC66(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L712:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movl	%eax, tp(%rip)
.L711:
	call	parse_or
	movl	$3, 96(%rsp)
	movq	%rax, 112(%rsp)
.L715:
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
	jne	.L794
	movq	%rbx, %rax
	movq	376(%rsp), %rbx
	addq	$424, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L787:
	.cfi_def_cfa_offset 432
	.cfi_offset 6, -48
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L716:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L795
	call	parse_or
.L721:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$5, 96(%rsp)
	call	parse_block_into
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L715
	.p2align 4,,10
	.p2align 3
.L795:
	.cfi_restore_state
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L783
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L796
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L721
	.p2align 4,,10
	.p2align 3
.L788:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L723:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L797
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
	call	parse_or
.L728:
	leaq	136(%rsp), %rsi
	leaq	128(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$4, 96(%rsp)
	call	parse_block_into
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$11, 0(%rbp,%rax)
	je	.L798
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	leaq	.LC62(%rip), %rdi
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
	je	.L731
.L730:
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
.L731:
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
	jmp	.L715
	.p2align 4,,10
	.p2align 3
.L782:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
.L744:
	movslq	%edx, %rdx
	movq	%rcx, (%rsp)
	salq	$5, %rdx
	cmpl	$6, 0(%rbp,%rdx)
	je	.L799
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
.L747:
	movl	48(%rsp), %eax
	cmpl	%r12d, %eax
	jg	.L748
	testl	%eax, %eax
	je	.L771
	addl	%eax, %eax
	movl	%eax, 48(%rsp)
	cltq
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, (%rsp)
.L749:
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
.L748:
	movslq	tp(%rip), %rsi
	movq	%rdx, (%r14,%r12,8)
	movq	%rcx, (%r15,%r12,8)
	movq	%rsi, %rdx
	salq	$5, %rsi
	movl	%r8d, 0(%r13,%r12,4)
	addq	%rbp, %rsi
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	.L750
	addq	$1, %r12
	jmp	.L736
	.p2align 4,,10
	.p2align 3
.L799:
	leaq	92(%rsp), %rsi
	leaq	224(%rsp), %rdi
	call	parse_block_into
	movl	92(%rsp), %r8d
	movq	(%rsp), %rcx
	movq	224(%rsp), %rdx
	jmp	.L747
	.p2align 4,,10
	.p2align 3
.L734:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	cmpl	$18, 0(%rbp,%rdx)
	je	.L800
	leaq	.LC67(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L755
	movl	tp(%rip), %eax
.L754:
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	0(%rbp,%rcx), %rsi
	movl	(%rsi), %edi
	cmpl	$1, -32(%rbp,%rcx)
	je	.L801
	cmpl	$1, %edi
	jne	.L802
	leaq	32(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$19, %ecx
	jne	.L803
	addl	$2, %eax
	movq	8(%rsi), %r12
	movl	%eax, tp(%rip)
	call	parse_or
.L760:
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
	jmp	.L715
	.p2align 4,,10
	.p2align 3
.L793:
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
	jmp	.L739
	.p2align 4,,10
	.p2align 3
.L797:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.L783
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
	jne	.L785
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L728
	.p2align 4,,10
	.p2align 3
.L771:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	$16, (%rsp)
	movl	$32, %esi
	movl	$4, 48(%rsp)
	jmp	.L749
	.p2align 4,,10
	.p2align 3
.L755:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC69(%rip), %rdi
	call	match_id
	movl	%eax, %esi
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rcx
	movl	(%rcx), %r12d
	testb	%sil, %sil
	jne	.L804
	cmpl	$1, %r12d
	jne	.L766
	movl	32(%rbp,%rax), %eax
	leal	-27(%rax), %esi
	cmpl	$1, %esi
	jbe	.L805
.L766:
	call	parse_or
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rax, 112(%rsp)
	jmp	.L715
	.p2align 4,,10
	.p2align 3
.L789:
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
	jmp	.L733
	.p2align 4,,10
	.p2align 3
.L798:
	.cfi_restore_state
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L730
	.p2align 4,,10
	.p2align 3
.L750:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	1(%r12), %eax
	movq	%rax, %r9
	leaq	0(,%rax,8), %rbp
	leaq	0(,%rax,4), %r12
.L737:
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
	jmp	.L715
	.p2align 4,,10
	.p2align 3
.L800:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L754
	.p2align 4,,10
	.p2align 3
.L801:
	cmpl	$4, %edi
	jne	.L806
	leaq	32(%rbp,%rcx), %rdx
	cmpl	$1, (%rdx)
	jne	.L807
	addl	$2, %eax
	leaq	.LC68(%rip), %rdi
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
	jne	.L785
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L760
.L791:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	xorl	%r9d, %r9d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L737
.L804:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	cmpl	$1, %r12d
	jne	.L808
	leaq	32(%rbp,%rax), %rsi
	movl	(%rsi), %eax
	cmpl	$27, %eax
	jne	.L809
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
	jmp	.L715
.L805:
	.cfi_restore_state
	movq	8(%rcx), %rbp
	addl	$2, %edx
	cmpl	$28, %eax
	je	.L768
	movl	$2, %r12d
.L768:
	movl	%edx, tp(%rip)
	call	parse_or
	movl	%r12d, 96(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rbp, 104(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L715
.L794:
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
.L783:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	movl	$4, %edx
	leaq	.LC50(%rip), %rdi
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L802:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L786:
	movl	24(%rsi), %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L796:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
.L785:
	movl	24(%rdx), %eax
	movl	%esi, %ecx
	movl	$5, %edx
	leaq	.LC50(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L740:
	movl	24(%rsi), %esi
	leaq	.LC64(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L792:
	movl	24(%rsi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC50(%rip), %rdi
	call	die
.L809:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %edx
	movl	24(%rsi), %esi
	movl	%eax, %ecx
	leaq	.LC50(%rip), %rdi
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
.L808:
	.cfi_restore_state
	movl	24(%rcx), %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L807:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC43(%rip), %rdi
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
.L806:
	.cfi_restore_state
	movl	24(%rsi), %esi
	movl	%edi, %ecx
	movl	$4, %edx
	xorl	%eax, %eax
	leaq	.LC50(%rip), %rdi
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L803:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC50(%rip), %rdi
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
.L790:
	movl	24(%rsi), %esi
	movl	$6, %edx
	leaq	.LC50(%rip), %rdi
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
	jne	.L827
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	movl	(%rdi), %eax
	movl	%esi, tp(%rip)
	xorl	%ebx, %ebx
	cmpl	$7, %eax
	je	.L813
	movq	%r14, 72(%rsp)
	testl	%eax, %eax
	.cfi_offset 14, -24
	je	.L816
	xorl	%ebx, %ebx
	movl	$1024, %esi
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	movq	%rbx, %rdi
	movl	$8, %ebp
	call	realloc@PLT
	movq	%rax, %rbx
.L818:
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
	je	.L828
	cmpl	$7, %ecx
	je	.L815
.L829:
	testl	%ecx, %ecx
	je	.L816
	addq	$1, %r14
	movl	%r14d, %r13d
	cmpl	%r14d, %ebp
	jg	.L818
	leal	(%rbp,%rbp), %esi
	movq	%rbx, %rdi
	movq	%rsi, %rbp
	salq	$7, %rsi
	call	realloc@PLT
	movq	%rax, %rbx
	jmp	.L818
	.p2align 4,,10
	.p2align 3
.L828:
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	movl	(%rdi), %ecx
	movl	%esi, tp(%rip)
	cmpl	$7, %ecx
	jne	.L829
.L815:
	leal	1(%r13), %ebp
	movq	72(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %r13
	salq	$7, %rbp
.L813:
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
	jne	.L830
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
.L827:
	.cfi_restore_state
	movl	24(%rdx), %esi
	leaq	.LC50(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	movq	%r14, 72(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L830:
	.cfi_restore_state
	movq	%r14, 72(%rsp)
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L816:
	movl	24(%rdi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC50(%rip), %rdi
	call	die
	.cfi_endproc
.LFE55:
	.size	parse_block_into, .-parse_block_into
	.section	.rodata.str1.1
.LC70:
	.string	"net"
.LC71:
	.string	"post"
.LC72:
	.string	"fuel"
.LC73:
	.string	"fuel int"
.LC74:
	.string	"line %d: bad contract"
.LC75:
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
	jne	.L840
	movq	8(%rcx), %rcx
	leal	1(%rax), %esi
	movl	%esi, tp(%rip)
	leaq	32(%r13,%rdx), %rsi
	movq	%rcx, 72(%rsp)
	movl	(%rsi), %ecx
	cmpl	$4, %ecx
	jne	.L887
	leaq	64(%r13,%rdx), %rcx
	addl	$2, %eax
	movl	(%rcx), %edx
	movl	%eax, tp(%rip)
	cmpl	$5, %edx
	je	.L869
	cmpl	$1, %edx
	jne	.L840
	xorl	%r14d, %r14d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L835:
	leal	1(%rax), %edi
	movslq	%edi, %rdx
	salq	$5, %rdx
	addq	%r13, %rdx
	movl	(%rdx), %esi
	cmpl	$11, %esi
	jne	.L888
	addl	$2, %eax
	movq	8(%rcx), %r12
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %r15d
	cmpl	%r14d, %ebp
	jg	.L837
	testl	%ebp, %ebp
	je	.L871
	leal	(%rbp,%rbp), %esi
	movq	%rsi, %rbp
	salq	$4, %rsi
.L838:
	movq	%rbx, %rdi
	call	realloc@PLT
	movq	%rax, %rbx
.L837:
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
	je	.L889
	cmpl	$5, %ecx
	jne	.L890
	leal	1(%r14), %ebp
	movq	%rbp, %r14
	salq	$4, %rbp
.L834:
	leal	1(%rax), %r12d
	movslq	%r12d, %r15
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	cmpl	$20, %edx
	je	.L842
	cmpl	$29, %edx
	je	.L842
	movl	%r12d, tp(%rip)
.L843:
	subl	$33, %edx
	cmpl	$1, %edx
	jbe	.L891
.L844:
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
	je	.L852
.L853:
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
	jl	.L866
	testl	%eax, %eax
	je	.L872
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$5, %rsi
.L867:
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
.L866:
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
	jne	.L892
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
.L889:
	.cfi_restore_state
	addl	$1, %eax
	leaq	32(%r13,%rdx), %rcx
	addq	$1, %r14
	movl	%eax, tp(%rip)
	cmpl	$1, (%rcx)
	je	.L835
.L840:
	movl	24(%rcx), %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L871:
	movl	$64, %esi
	movl	$4, %ebp
	jmp	.L838
	.p2align 4,,10
	.p2align 3
.L893:
	leaq	.LC71(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L857
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L883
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
	jne	.L885
	movq	%rdx, 120(%rsp)
	addl	$1, %r12d
.L856:
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	cmpl	$14, 0(%r13,%rax)
	jne	.L853
.L852:
	addl	$1, %r12d
	leaq	.LC75(%rip), %rdi
	movl	%r12d, tp(%rip)
	call	match_id
	testb	%al, %al
	je	.L893
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	movl	(%rax), %ecx
	cmpl	$6, %ecx
	jne	.L883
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
	jne	.L885
	movq	%rdx, 112(%rsp)
	addl	$1, %r12d
	jmp	.L856
	.p2align 4,,10
	.p2align 3
.L891:
	addl	$1, %r12d
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	leaq	0(%r13,%rax), %r15
	cmpl	$1, (%r15)
	jne	.L844
	movq	8(%r15), %rdi
	leaq	64(%r13,%rax), %rdx
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	jne	.L846
	.p2align 4
	.p2align 3
.L894:
	cmpb	$111, 1(%rdi)
	jne	.L846
	cmpb	$0, 2(%rdi)
	jne	.L846
	movb	$1, 104(%rsp)
.L847:
	movq	%rdx, %r15
	cmpl	$10, -32(%rdx)
	je	.L850
	addl	$1, %r12d
	subq	$32, %r15
	movl	%r12d, tp(%rip)
	jmp	.L844
	.p2align 4,,10
	.p2align 3
.L850:
	addl	$2, %r12d
	addq	$64, %rdx
	movl	%r12d, tp(%rip)
	cmpl	$1, -64(%rdx)
	jne	.L844
	movq	8(%r15), %rdi
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	je	.L894
.L846:
	cmpl	$102, %eax
	jne	.L849
	cmpb	$115, 1(%rdi)
	jne	.L849
	cmpb	$0, 2(%rdi)
	jne	.L849
	movb	$1, 105(%rsp)
	jmp	.L847
	.p2align 4,,10
	.p2align 3
.L849:
	leaq	.LC70(%rip), %rsi
	movq	%rdx, 8(%rsp)
	call	strcmp@PLT
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L847
	movb	$1, 106(%rsp)
	jmp	.L847
	.p2align 4,,10
	.p2align 3
.L842:
	addl	$2, %eax
	movl	%eax, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %r15
	movl	%eax, 100(%rsp)
	movq	%r15, %r12
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	jmp	.L843
	.p2align 4,,10
	.p2align 3
.L869:
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L834
	.p2align 4,,10
	.p2align 3
.L872:
	movl	$3072, %esi
	movl	$32, %eax
	jmp	.L867
	.p2align 4,,10
	.p2align 3
.L857:
	leaq	.LC72(%rip), %rdi
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	leaq	0(%r13,%rax), %rdx
	testb	%cl, %cl
	je	.L860
	movl	(%rdx), %ecx
	cmpl	$6, %ecx
	jne	.L895
	leal	1(%r12), %edx
	movl	%edx, tp(%rip)
	leaq	32(%r13,%rax), %rdx
	cmpl	$2, (%rdx)
	jne	.L896
	movq	16(%rdx), %rdx
	leaq	64(%r13,%rax), %rax
	movb	$1, 136(%rsp)
	movl	(%rax), %ecx
	movq	%rdx, 128(%rsp)
	leal	2(%r12), %edx
	movl	%edx, tp(%rip)
	cmpl	$7, %ecx
	jne	.L885
	addl	$3, %r12d
	jmp	.L856
.L888:
	movl	24(%rdx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC50(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L890:
	movl	24(%rsi), %esi
	movl	$5, %edx
	leaq	.LC50(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L887:
	movl	24(%rsi), %esi
	movl	$4, %edx
	leaq	.LC50(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L892:
	call	__stack_chk_fail@PLT
.L883:
	movl	24(%rax), %esi
	movl	$6, %edx
	leaq	.LC50(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L885:
	movl	24(%rax), %esi
	movl	$7, %edx
	leaq	.LC50(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L896:
	leaq	.LC73(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L895:
	movl	24(%rdx), %esi
	leaq	.LC50(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	call	die
.L860:
	movl	24(%rdx), %esi
	leaq	.LC74(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE56:
	.size	parse_fn, .-parse_fn
	.section	.rodata.str1.1
.LC76:
	.string	"_"
.LC77:
	.string	"m"
.LC78:
	.string	"module"
.LC79:
	.string	"i"
.LC80:
	.string	"import"
.LC81:
	.string	"r"
.LC82:
	.string	"record"
.LC83:
	.string	"e"
.LC84:
	.string	"enum"
.LC85:
	.string	"f"
.LC86:
	.string	"pub"
.LC87:
	.string	"line %d: expected .f"
.LC88:
	.string	"fn"
	.section	.rodata.str1.8
	.align 8
.LC89:
	.string	"line %d: unexpected top-level '%s' tok=%d"
	.text
	.p2align 4
	.type	parse_file_buf.isra.0, @function
parse_file_buf.isra.0:
.LFB99:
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
	leaq	.LC76(%rip), %rax
	leaq	.LC77(%rip), %rdi
	movq	%rax, cur_mod(%rip)
	call	match_id
	movq	toks(%rip), %rbx
	testb	%al, %al
	jne	.L898
	leaq	.LC78(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L899
.L898:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L969
.L900:
	cmpl	$1, %esi
	jne	.L970
	movq	8(%rcx), %rdx
	addl	$1, %eax
	movl	%eax, tp(%rip)
	movq	%rdx, cur_mod(%rip)
.L902:
	cltq
	salq	$5, %rax
	movl	(%rbx,%rax), %edx
	testl	%edx, %edx
	je	.L897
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
	jmp	.L949
	.p2align 4,,10
	.p2align 3
.L904:
	leaq	.LC81(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L912
	leaq	.LC82(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L912
	leaq	.LC83(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L925
	leaq	.LC84(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L925
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$13, (%rbx,%rax)
	je	.L971
	leaq	.LC86(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L972
	leaq	.LC85(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L945
	leaq	.LC88(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L946
.L945:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L973
.L947:
	xorl	%edi, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	.p2align 4
	.p2align 3
.L908:
	movq	toks(%rip), %rbx
	movslq	%r15d, %rax
	salq	$5, %rax
	movl	(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L974
.L949:
	leaq	.LC79(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L903
	leaq	.LC80(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L904
.L903:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L975
.L905:
	cmpl	$1, %esi
	jne	.L965
	leal	1(%rax), %esi
	movslq	%esi, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rbx,%rdx)
	je	.L907
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
.L911:
	call	import_module
	movl	tp(%rip), %r15d
	jmp	.L908
	.p2align 4,,10
	.p2align 3
.L912:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L976
.L914:
	cmpl	$1, %esi
	jne	.L965
	leal	1(%rax), %r8d
	movslq	%r8d, %rdx
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rdi
	movl	(%rdi), %esi
	cmpl	$6, %esi
	jne	.L977
	leaq	32(%rbx,%rdx), %rdx
	movq	8(%rcx), %rdi
	addl	$2, %eax
	movl	(%rdx), %ecx
	movl	%eax, tp(%rip)
	movq	%rdi, 24(%rsp)
	cmpl	$7, %ecx
	je	.L978
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	jmp	.L917
	.p2align 4,,10
	.p2align 3
.L981:
	addl	%r13d, %r13d
	movslq	%r13d, %rax
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, 8(%rsp)
.L922:
	movq	%r12, %rdi
	movl	%edx, 16(%rsp)
	call	realloc@PLT
	movq	8(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rax, %r12
	call	realloc@PLT
	movl	16(%rsp), %edx
	movq	%rax, %rbp
.L921:
	movl	%edx, 0(%rbp,%r15,4)
	movslq	tp(%rip), %rdx
	movq	%r14, (%r12,%r15,8)
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbx, %rdx
	movl	(%rdx), %ecx
	cmpl	$7, %ecx
	je	.L979
	addq	$1, %r15
.L917:
	testl	%ecx, %ecx
	je	.L961
	cmpl	$1, %ecx
	jne	.L967
	leal	1(%rax), %edi
	movslq	%edi, %rcx
	salq	$5, %rcx
	addq	%rbx, %rcx
	movl	(%rcx), %esi
	cmpl	$11, %esi
	jne	.L980
	addl	$2, %eax
	movq	8(%rdx), %r14
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %edx
	cmpl	%r15d, %r13d
	jg	.L921
	testl	%r13d, %r13d
	jne	.L981
	movq	$16, 8(%rsp)
	movl	$32, %esi
	movl	$4, %r13d
	jmp	.L922
	.p2align 4,,10
	.p2align 3
.L979:
	leal	1(%r15), %ecx
	leaq	0(,%rcx,4), %rdi
	movq	%rcx, %rbx
	leaq	0(,%rcx,8), %rdx
	movq	%rdi, 8(%rsp)
.L918:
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
	jmp	.L908
	.p2align 4,,10
	.p2align 3
.L925:
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$33, %esi
	je	.L982
.L927:
	cmpl	$1, %esi
	jne	.L967
	leal	1(%rcx), %r8d
	movslq	%r8d, %rsi
	salq	$5, %rsi
	leaq	(%rbx,%rsi), %rdi
	movl	(%rdi), %eax
	cmpl	$6, %eax
	jne	.L983
	movq	8(%rdx), %rax
	leaq	32(%rbx,%rsi), %rdx
	leal	2(%rcx), %ebp
	movl	%ebp, tp(%rip)
	movq	%rax, 24(%rsp)
	movl	(%rdx), %eax
	cmpl	$7, %eax
	je	.L984
	leaq	64(%rbx,%rsi), %r13
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	leal	3(%rcx), %r12d
	jmp	.L935
	.p2align 4,,10
	.p2align 3
.L986:
	addl	%r15d, %r15d
	movslq	%r15d, %rsi
	salq	$3, %rsi
.L934:
	movq	%r14, %rdi
	movl	%r8d, 16(%rsp)
	movq	%rdx, 8(%rsp)
	call	realloc@PLT
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdx
	movq	%rax, %r14
.L933:
	movl	0(%r13), %eax
	movq	%rdx, (%r14,%rbx,8)
	movq	%r13, %rdx
	addq	$1, %rbx
	addq	$32, %r13
	cmpl	$7, %eax
	je	.L985
.L935:
	testl	%eax, %eax
	je	.L961
	cmpl	$1, %eax
	jne	.L967
	leal	(%r12,%rbx), %ebp
	movq	8(%rdx), %rdx
	movl	%ebx, %r8d
	movl	%ebp, tp(%rip)
	cmpl	%ebx, %r15d
	jg	.L933
	testl	%r15d, %r15d
	jne	.L986
	movl	$32, %esi
	movl	$4, %r15d
	jmp	.L934
	.p2align 4,,10
	.p2align 3
.L907:
	addl	$3, %eax
	leaq	32(%rbx,%rdx), %rdx
	cltq
.L910:
	movq	%rdx, %rcx
	cmpl	$1, (%rdx)
	jne	.L987
	addq	$64, %rdx
	cmpl	$13, 32(%rcx)
	je	.L951
	movl	%eax, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L911
	.p2align 4,,10
	.p2align 3
.L975:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L905
	.p2align 4,,10
	.p2align 3
.L972:
	leaq	.LC88(%rip), %rdi
	call	match_id
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L968
.L944:
	movl	$1, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	jmp	.L908
	.p2align 4,,10
	.p2align 3
.L971:
	addl	$1, %edx
	leaq	.LC85(%rip), %rdi
	movl	%edx, tp(%rip)
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbx, %rax
	testb	%cl, %cl
	je	.L988
	cmpl	$33, (%rax)
	jne	.L944
.L968:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L944
	.p2align 4,,10
	.p2align 3
.L985:
	leal	1(%r8), %ebx
	movq	%rbx, %r12
	salq	$3, %rbx
.L931:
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
	jmp	.L908
	.p2align 4,,10
	.p2align 3
.L976:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L914
	.p2align 4,,10
	.p2align 3
.L974:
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
.L897:
	movq	40(%rsp), %rbx
	addq	$88, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L973:
	.cfi_def_cfa_offset 96
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L947
	.p2align 4,,10
	.p2align 3
.L982:
	addl	$1, %ecx
	leaq	32(%rbx,%rax), %rdx
	movl	%ecx, tp(%rip)
	movl	(%rdx), %esi
	jmp	.L927
.L951:
	addq	$2, %rax
	jmp	.L910
.L899:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	tp(%rip), %eax
	jmp	.L902
.L978:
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
	jmp	.L918
.L984:
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	jmp	.L931
.L969:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L900
.L967:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	24(%rdx), %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L980:
	movl	24(%rcx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC50(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L961:
	movl	24(%rdx), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC50(%rip), %rdi
	call	die
.L965:
	movl	24(%rcx), %esi
	leaq	.LC43(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L977:
	movl	24(%rdi), %eax
	movl	%esi, %ecx
	movl	$6, %edx
	leaq	.LC50(%rip), %rdi
	movl	%r8d, tp(%rip)
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L987:
	subl	$1, %eax
	leaq	.LC43(%rip), %rdi
	movl	%eax, tp(%rip)
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	call	die
.L983:
	movl	24(%rdi), %esi
	movl	%eax, %ecx
	xorl	%eax, %eax
	movl	$6, %edx
	leaq	.LC50(%rip), %rdi
	movl	%r8d, tp(%rip)
	call	die
.L988:
	movl	24(%rax), %esi
	leaq	.LC87(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L970:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rcx), %esi
	leaq	.LC43(%rip), %rdi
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
.L946:
	movslq	tp(%rip), %rax
	leaq	.LC41(%rip), %rsi
	leaq	.LC89(%rip), %rdi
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
.LFE99:
	.size	parse_file_buf.isra.0, .-parse_file_buf.isra.0
	.section	.rodata.str1.1
.LC90:
	.string	"main"
.LC91:
	.string	"check: missing main"
	.text
	.p2align 4
	.type	load_pipeline, @function
load_pipeline:
.LFB87:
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
	leaq	.LC76(%rip), %rax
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
	jle	.L990
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L991:
	leaq	0(%rbp,%rbp,2), %r12
	salq	$5, %r12
	leaq	(%rbx,%r12), %rdx
	movl	88(%rdx), %esi
	movq	80(%rdx), %rdi
	call	check_stmts
	movq	fns(%rip), %rbx
	leaq	.LC90(%rip), %rsi
	movq	8(%rbx,%r12), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	sete	%al
	addq	$1, %rbp
	orl	%eax, %r13d
	cmpl	%ebp, nfns(%rip)
	jg	.L991
	testb	%r13b, %r13b
	je	.L990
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
.L990:
	.cfi_restore_state
	leaq	.LC91(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE87:
	.size	load_pipeline, .-load_pipeline
	.section	.rodata.str1.1
.LC92:
	.string	"%s/src/lang/%s.lyn"
.LC93:
	.string	"%s/%s.lyn"
.LC94:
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
	leaq	.LC92(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	movq	%rbx, %r8
	call	snprintf@PLT
	leaq	.LC8(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L1006
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	.cfi_offset 6, -48
.L996:
	movl	nloaded(%rip), %eax
	testl	%eax, %eax
	jle	.L997
	movq	loaded(%rip), %rbx
	leaq	(%rbx,%rax,8), %rbp
	jmp	.L999
	.p2align 4,,10
	.p2align 3
.L1007:
	addq	$8, %rbx
	cmpq	%rbp, %rbx
	je	.L997
.L999:
	movq	(%rbx), %rdi
	leaq	32(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1007
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L995
	.p2align 4,,10
	.p2align 3
.L997:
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
.L995:
	movq	1064(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1008
	movq	1088(%rsp), %rbp
	.cfi_restore 6
	movq	1080(%rsp), %rbx
	movq	1096(%rsp), %r12
	addq	$1128, %rsp
	.cfi_def_cfa_offset 8
	ret
.L1006:
	.cfi_def_cfa_offset 1136
	call	lyn_root
	movq	%rbx, %r8
	movl	$1024, %esi
	leaq	.LC93(%rip), %rdx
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
	jne	.L996
	movq	%rbx, %rsi
	leaq	.LC94(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1008:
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
.LC96:
	.string	"unbound %s"
.LC97:
	.string	", "
.LC98:
	.string	"%lld"
.LC99:
	.string	"%s"
.LC100:
	.string	"]"
.LC101:
	.string	"clamp"
.LC102:
	.string	"speak_k_sum"
.LC103:
	.string	"speak_k_r_sum"
.LC104:
	.string	"speak_k_ok"
.LC105:
	.string	"speak_k_ping"
.LC106:
	.string	"speak_k_pong"
.LC107:
	.string	"speak_k_goal"
.LC108:
	.string	"speak_k_step"
.LC109:
	.string	"speak_r_I"
.LC110:
	.string	"speak_r_S"
.LC111:
	.string	"speak_r_U"
.LC112:
	.string	"speak_b_none"
.LC113:
	.string	"join3"
.LC114:
	.string	"read_file path"
.LC115:
	.string	"E_FS: open %s"
.LC116:
	.string	"wb"
.LC117:
	.string	"E_FS: write %s"
	.section	.rodata.str1.8
	.align 8
.LC118:
	.string	"E_NET: http_get not linked in this build"
	.section	.rodata.str1.1
.LC119:
	.string	"h.offer"
.LC120:
	.string	"h.claim"
.LC121:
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
	ja	.L1010
	movl	(%rsi), %eax
	leaq	.L1012(%rip), %rdx
	movq	%rbp, 624(%rsp)
	.cfi_offset 6, -48
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1012:
	.long	.L1019-.L1012
	.long	.L1018-.L1012
	.long	.L1017-.L1012
	.long	.L1016-.L1012
	.long	.L1015-.L1012
	.long	.L1014-.L1012
	.long	.L1181-.L1012
	.long	.L1013-.L1012
	.long	.L1011-.L1012
	.text
	.p2align 4,,10
	.p2align 3
.L1181:
	movq	624(%rsp), %rbp
	.cfi_restore 6
.L1010:
	movl	$0, (%rbx)
	pxor	%xmm0, %xmm0
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L1009:
	movq	600(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1196
	movq	%rbx, %rax
	movq	616(%rsp), %rbx
	addq	$664, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1011:
	.cfi_def_cfa_offset 672
	.cfi_offset 6, -48
	movslq	8(%rsi), %rax
.L1187:
	movl	$3, (%rbx)
.L1185:
	pxor	%xmm0, %xmm0
	movq	%rax, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$0, 32(%rbx)
	jmp	.L1009
	.p2align 4,,10
	.p2align 3
.L1019:
	.cfi_restore_state
	movl	$1, (%rbx)
	movq	8(%rsi), %rax
	jmp	.L1185
	.p2align 4,,10
	.p2align 3
.L1018:
	movq	16(%rsi), %rax
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1009
	.p2align 4,,10
	.p2align 3
.L1017:
	.cfi_restore_state
	movl	env_n(%rip), %edx
	movq	%r15, 656(%rsp)
	.cfi_offset 15, -16
	movq	16(%rsi), %r15
	movq	%r14, 648(%rsp)
	testl	%edx, %edx
	.cfi_offset 14, -24
	jle	.L1021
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
	jmp	.L1023
	.p2align 4,,10
	.p2align 3
.L1022:
	subq	$48, %rbp
	cmpq	%r14, %rbp
	je	.L1021
.L1023:
	movq	0(%rbp), %rdi
	movq	%r15, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1022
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
	jmp	.L1009
	.p2align 4,,10
	.p2align 3
.L1016:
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
	je	.L1197
	leaq	.LC19(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1198
	leaq	.LC20(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1199
	leaq	.LC21(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1200
	leaq	.LC101(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1201
	leaq	.LC22(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1202
	leaq	.LC29(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1203
	leaq	.LC102(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1204
	leaq	.LC103(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1205
	leaq	.LC104(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1206
	leaq	.LC105(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1207
	leaq	.LC106(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1208
	leaq	.LC107(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1209
	leaq	.LC108(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1210
	leaq	.LC109(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1211
	leaq	.LC110(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1212
	leaq	.LC111(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1213
	leaq	.LC112(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1214
	leaq	.LC113(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1215
	leaq	.LC14(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1216
	leaq	.LC15(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1217
	leaq	.LC17(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1218
	leaq	.LC23(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1100
	leaq	.LC25(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1100
	leaq	.LC24(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1108
	leaq	.LC26(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1108
	leaq	.LC27(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1117
	leaq	.LC28(%rip), %rsi
	movq	%r15, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1117
	leaq	.LC12(%rip), %rsi
	movq	%r15, %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1219
	movq	%r15, %rdi
	movl	40(%rbp), %r13d
	call	find_fn
	movq	%rax, 8(%rsp)
	testq	%rax, %rax
	je	.L1220
.L1124:
	movslq	%r13d, %rdi
	xorl	%ebp, %ebp
	imulq	$40, %rdi, %rdi
	call	aalloc
	leaq	48(%rsp), %rdx
	movq	%rax, %r8
	jmp	.L1131
.L1132:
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
.L1131:
	cmpl	%ebp, %r13d
	jg	.L1132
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
	jmp	.L1009
	.p2align 4,,10
	.p2align 3
.L1014:
	.cfi_offset 6, -48
	movzbl	64(%rsi), %eax
	movq	48(%rsi), %rsi
	cmpb	$38, %al
	je	.L1221
	cmpb	$124, %al
	je	.L1222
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
	je	.L1223
	movq	248(%rsp), %rcx
	xorl	%edx, %edx
	cmpl	$2, %eax
	je	.L1050
.L1048:
	movq	296(%rsp), %rdx
.L1050:
	leal	-33(%rbp), %eax
	movl	$3, (%rbx)
	cmpb	$43, %al
	ja	.L1052
	leaq	.L1054(%rip), %rsi
	movzbl	%al, %eax
	movslq	(%rsi,%rax,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1054:
	.long	.L1059-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1058-.L1054
	.long	.L1057-.L1054
	.long	.L1056-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1055-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1052-.L1054
	.long	.L1053-.L1054
	.text
	.p2align 4,,10
	.p2align 3
.L1013:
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
	jle	.L1024
	xorl	%edx, %edx
.L1025:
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
	jg	.L1025
.L1024:
	movq	%r15, 24(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movl	$4, (%rbx)
	movq	656(%rsp), %r15
	.cfi_restore 15
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%ecx, 32(%rbx)
	jmp	.L1009
	.p2align 4,,10
	.p2align 3
.L1015:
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
	je	.L1224
	cmpb	$45, %al
	je	.L1225
	cmpb	$42, %al
	je	.L1226
	testq	%rcx, %rcx
	je	.L1027
	movq	%r14, %rax
	cqto
	idivq	%rcx
	movq	%rax, %rcx
.L1027:
	movl	$1, (%rbx)
	movq	%rcx, 8(%rbx)
.L1186:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L1009
	.p2align 4,,10
	.p2align 3
.L1052:
	.cfi_restore_state
	movq	$0, 8(%rbx)
	jmp	.L1186
	.p2align 4,,10
	.p2align 3
.L1223:
	xorl	%ecx, %ecx
	cmpl	$2, %eax
	jne	.L1048
	movq	304(%rsp), %rsi
	movq	256(%rsp), %rdi
	movq	%rcx, 8(%rsp)
	call	strcmp@PLT
	cmpb	$61, %bpl
	movq	8(%rsp), %rcx
	je	.L1227
	xorl	%edx, %edx
	cmpb	$33, %bpl
	jne	.L1050
	movl	$3, (%rbx)
	testl	%eax, %eax
	setne	%al
	.p2align 4
	.p2align 3
.L1190:
	movzbl	%al, %eax
	movq	%rax, 8(%rbx)
	jmp	.L1186
	.p2align 4,,10
	.p2align 3
.L1226:
	imulq	%r14, %rcx
	jmp	.L1027
	.p2align 4,,10
	.p2align 3
.L1200:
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
.L1193:
	pxor	%xmm0, %xmm0
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1009
.L1053:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	cmpq	%rdx, %rcx
	setle	%al
	jmp	.L1190
.L1055:
	cmpq	%rdx, %rcx
	setge	%al
	jmp	.L1190
.L1056:
	cmpq	%rdx, %rcx
	setg	%al
	jmp	.L1190
.L1057:
	cmpq	%rdx, %rcx
.L1192:
	sete	%al
	jmp	.L1190
.L1058:
	cmpq	%rdx, %rcx
	setl	%al
	jmp	.L1190
.L1059:
	cmpq	%rdx, %rcx
	setne	%al
	jmp	.L1190
	.p2align 4,,10
	.p2align 3
.L1222:
	.cfi_restore 14
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1228
	movq	256(%rsp), %rdx
	cmpl	$2, 240(%rsp)
	jne	.L1042
	testq	%rdx, %rdx
	jne	.L1229
.L1042:
	movq	56(%rbp), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1230
	cmpl	$2, 288(%rsp)
	je	.L1231
.L1045:
	xorl	%eax, %eax
	jmp	.L1187
.L1231:
	movq	304(%rsp), %rax
	testq	%rax, %rax
	je	.L1045
.L1046:
	cmpb	$0, (%rax)
	setne	%al
	movzbl	%al, %eax
	jmp	.L1187
	.p2align 4,,10
	.p2align 3
.L1224:
	.cfi_offset 14, -24
	addq	%r14, %rcx
	jmp	.L1027
	.p2align 4,,10
	.p2align 3
.L1221:
	.cfi_restore 14
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1232
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1045
	testq	%rdx, %rdx
	je	.L1045
	cmpb	$0, (%rdx)
	je	.L1045
.L1033:
	movq	56(%rbp), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	movl	240(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1233
	cmpl	$2, 240(%rsp)
	jne	.L1045
	movq	256(%rsp), %rax
	testq	%rax, %rax
	jne	.L1046
	xorl	%eax, %eax
	jmp	.L1187
	.p2align 4,,10
	.p2align 3
.L1197:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movl	%eax, 8(%rsp)
	call	eval_expr
	movl	288(%rsp), %eax
	movl	8(%rsp), %edx
	cmpl	$2, %eax
	je	.L1234
	movq	296(%rsp), %rsi
	cmpl	$1, %eax
	je	.L1235
	cmpl	$3, %eax
	je	.L1236
	cmpl	$4, %eax
	je	.L1237
	leaq	.LC41(%rip), %rdi
	call	puts@PLT
.L1194:
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	jmp	.L1193
	.p2align 4,,10
	.p2align 3
.L1225:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movq	%r14, %rax
	subq	%rcx, %rax
	movq	%rax, %rcx
	jmp	.L1027
	.p2align 4,,10
	.p2align 3
.L1198:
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
.L1189:
	movl	$0, 32(%rbx)
	movq	624(%rsp), %rbp
	.cfi_restore 6
	movq	632(%rsp), %r12
	.cfi_restore 12
	movq	648(%rsp), %r14
	.cfi_restore 14
	movq	656(%rsp), %r15
	.cfi_restore 15
	jmp	.L1009
	.p2align 4,,10
	.p2align 3
.L1199:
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
	jmp	.L1193
.L1228:
	.cfi_restore 12
	.cfi_restore 15
	cmpq	$0, 248(%rsp)
	je	.L1042
.L1041:
	movl	$1, %eax
	jmp	.L1187
.L1201:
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
	jmp	.L1193
.L1232:
	.cfi_restore 12
	.cfi_restore 15
	movq	296(%rsp), %rax
	testq	%rax, %rax
	jne	.L1033
	jmp	.L1187
.L1202:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	320(%rsp), %edx
	testl	%edx, %edx
	jle	.L1138
	movq	312(%rsp), %rax
	leaq	(%rdx,%rdx,4), %rdx
	addq	$8, %rax
	leaq	(%rax,%rdx,8), %rcx
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L1078:
	addq	(%rax), %rdx
	addq	$40, %rax
	cmpq	%rax, %rcx
	jne	.L1078
.L1077:
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	jmp	.L1193
.L1203:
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
	jle	.L1080
	movq	312(%rsp), %rax
	movq	%rdi, %rdx
	leaq	-40(%rax), %rsi
	leaq	(%rsi,%rbp), %rax
	.p2align 6
	.p2align 4
	.p2align 3
.L1081:
	movdqu	(%rax), %xmm0
	subq	$40, %rax
	addq	$40, %rdx
	movups	%xmm0, -40(%rdx)
	movdqu	56(%rax), %xmm0
	movups	%xmm0, -24(%rdx)
	movq	72(%rax), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rsi, %rax
	jne	.L1081
.L1080:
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
	jmp	.L1009
.L1236:
	.cfi_restore_state
	testq	%rsi, %rsi
	leaq	.LC55(%rip), %rdi
	leaq	.LC53(%rip), %rax
	cmovne	%rax, %rdi
	call	puts@PLT
	jmp	.L1194
.L1204:
	movl	$6, %edi
	call	aalloc
	movl	$109, %ecx
	movl	$1970482804, (%rax)
	movw	%cx, 4(%rax)
.L1191:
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
	jmp	.L1009
.L1234:
	.cfi_restore_state
	movq	304(%rsp), %rdi
	call	puts@PLT
	jmp	.L1194
.L1235:
	leaq	.LC34(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1194
.L1205:
	movl	$6, %edi
	call	aalloc
	movl	$109, %edx
	movl	$1970482802, (%rax)
	movw	%dx, 4(%rax)
	jmp	.L1191
.L1230:
	.cfi_restore 12
	.cfi_restore 15
	xorl	%eax, %eax
	cmpq	$0, 296(%rsp)
	setne	%al
	jmp	.L1187
.L1237:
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
	jle	.L1067
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	je	.L1238
.L1069:
	cmpl	$2, %eax
	je	.L1239
.L1070:
	addl	$1, %edx
	cmpl	%r15d, %edx
	je	.L1067
	addq	$40, %rbp
	leaq	.LC97(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	0(%rbp), %eax
	movl	8(%rsp), %edx
	cmpl	$1, %eax
	jne	.L1069
.L1238:
	movq	8(%rbp), %rsi
	leaq	.LC98(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L1070
.L1239:
	movq	16(%rbp), %rsi
	leaq	.LC99(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, 8(%rsp)
	call	printf@PLT
	movl	8(%rsp), %edx
	jmp	.L1070
.L1067:
	leaq	.LC100(%rip), %rdi
	call	puts@PLT
	movq	648(%rsp), %r14
	.cfi_restore 14
	jmp	.L1194
.L1206:
	movl	$5, %edi
	call	aalloc
	movl	$1802448481, (%rax)
	movb	$0, 4(%rax)
	jmp	.L1191
.L1229:
	.cfi_restore 12
	.cfi_restore 15
	cmpb	$0, (%rdx)
	je	.L1042
	jmp	.L1041
.L1233:
	xorl	%eax, %eax
	cmpq	$0, 248(%rsp)
	setne	%al
	jmp	.L1187
.L1207:
	.cfi_offset 12, -40
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1768959607, (%rax)
	movl	$6778473, 3(%rax)
	jmp	.L1191
.L1208:
	movl	$7, %edi
	call	aalloc
	movl	$1869622903, (%rax)
	movl	$6778479, 3(%rax)
	jmp	.L1191
.L1227:
	.cfi_restore 12
	.cfi_offset 14, -24
	.cfi_restore 15
	movl	$3, (%rbx)
	testl	%eax, %eax
	jmp	.L1192
.L1209:
	.cfi_offset 12, -40
	.cfi_restore 14
	.cfi_offset 15, -16
	movl	$7, %edi
	call	aalloc
	movl	$1869033072, (%rax)
	movl	$7102831, 3(%rax)
	jmp	.L1191
.L1210:
	movl	$7, %edi
	call	aalloc
	movl	$1953705584, (%rax)
	movl	$7366004, 3(%rax)
	jmp	.L1191
.L1211:
	movl	$2, %edi
	call	aalloc
	movw	$73, (%rax)
	jmp	.L1191
.L1138:
	xorl	%edx, %edx
	jmp	.L1077
.L1212:
	movl	$2, %edi
	call	aalloc
	movw	$83, (%rax)
	jmp	.L1191
.L1213:
	movl	$2, %edi
	call	aalloc
	movw	$85, (%rax)
	jmp	.L1191
.L1214:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L1191
.L1196:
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
.L1216:
	.cfi_restore 13
	.cfi_restore 14
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 288(%rsp)
	jne	.L1240
	movq	304(%rsp), %rdx
	leaq	.LC8(%rip), %rsi
	movq	%rdx, %rdi
	movq	%rdx, 8(%rsp)
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1241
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
	jmp	.L1189
.L1215:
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
	jmp	.L1189
.L1100:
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
	jne	.L1102
	movq	208(%rsp), %rbp
.L1103:
	cmpl	$2, 240(%rsp)
	jne	.L1104
	movq	256(%rsp), %r15
.L1105:
	cmpl	$2, 288(%rsp)
	jne	.L1106
	movq	304(%rsp), %r13
.L1107:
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
	leaq	.LC119(%rip), %rdi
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
.L1188:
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
	jmp	.L1009
.L1217:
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
	leaq	.LC116(%rip), %rsi
	movq	%r14, %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1242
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
	jmp	.L1189
.L1108:
	.cfi_restore_state
	movq	(%r12), %rsi
	leaq	288(%rsp), %rdi
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	eval_expr
	cmpl	$2, 288(%rsp)
	jne	.L1110
	movq	304(%rsp), %r15
.L1111:
	movl	noffers(%rip), %eax
	movl	%eax, %r13d
	testl	%eax, %eax
	jle	.L1112
	movq	offers(%rip), %rax
	movsd	.LC95(%rip), %xmm2
	movl	$-1, %ebp
	xorl	%edx, %edx
	movq	%r14, 648(%rsp)
	movq	%rax, %rcx
	.cfi_offset 14, -24
	movq	%rax, %r14
	movsd	%xmm2, 8(%rsp)
.L1114:
	movq	(%rcx), %rdi
	movq	%r15, %rsi
	movl	%edx, 24(%rsp)
	movq	%rcx, 16(%rsp)
	call	strcmp@PLT
	movq	16(%rsp), %rcx
	movl	24(%rsp), %edx
	testl	%eax, %eax
	jne	.L1113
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
.L1113:
	addl	$1, %edx
	addq	$24, %rcx
	cmpl	%r13d, %edx
	jne	.L1114
	cmpl	$-1, %ebp
	je	.L1243
	movl	%ebp, %eax
	leaq	.LC120(%rip), %rdi
	imulq	$24, %rax, %rax
	addq	%r14, %rax
	movq	16(%rax), %rcx
	movq	8(%rax), %rsi
	movq	(%rax), %rdx
	call	mk_wire.constprop.0
	movq	648(%rsp), %r14
	.cfi_restore 14
.L1116:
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
	jmp	.L1009
.L1243:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	648(%rsp), %r14
	.cfi_restore 14
.L1112:
	movl	$2, %edi
	call	aalloc
	movw	$45, (%rax)
	jmp	.L1116
.L1110:
	movl	$2, %edi
	call	aalloc
	movw	$63, (%rax)
	movq	%rax, %r15
	jmp	.L1111
.L1117:
	.cfi_restore 13
	xorl	%r8d, %r8d
	movl	%r8d, noffers(%rip)
	jmp	.L1194
.L1106:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC98(%rip), %rdx
	leaq	464(%rsp), %rdi
	leaq	464(%rsp), %r13
	call	snprintf@PLT
	jmp	.L1107
.L1104:
	movq	248(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC98(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L1105
.L1102:
	movl	$2, %edi
	call	aalloc
	movw	$63, (%rax)
	movq	%rax, %rbp
	jmp	.L1103
.L1218:
	.cfi_restore 13
	.cfi_restore 14
	leaq	.LC118(%rip), %rdi
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1241:
	.cfi_restore_state
	movq	8(%rsp), %rsi
	leaq	.LC115(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1240:
	.cfi_restore_state
	leaq	.LC114(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	movq	%r14, 648(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	call	die
.L1021:
	.cfi_restore 12
	.cfi_restore 13
	movq	%r15, %rsi
	leaq	.LC96(%rip), %rdi
	xorl	%eax, %eax
	movq	%r12, 632(%rsp)
	movq	%r13, 640(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	call	die
.L1242:
	.cfi_restore 13
	movq	%r14, %rsi
	leaq	.LC117(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 640(%rsp)
	.cfi_offset 13, -32
	call	die
.L1219:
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
	jne	.L1120
	movq	160(%rsp), %r15
.L1121:
	cmpl	$2, 288(%rsp)
	jne	.L1122
	movq	304(%rsp), %rax
	movq	%rax, 16(%rsp)
.L1123:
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
	leaq	.LC31(%rip), %rdx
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
	jmp	.L1188
.L1220:
	.cfi_restore 14
	movl	$46, %esi
	movq	%r15, %rdi
	movq	%r14, 648(%rsp)
	.cfi_offset 14, -24
	call	strrchr@PLT
	testq	%rax, %rax
	je	.L1125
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
	leaq	.LC99(%rip), %rdx
	movl	$128, %esi
	leaq	464(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	nfns(%rip), %eax
	movq	fns(%rip), %rbp
	movl	%eax, 16(%rsp)
	jmp	.L1126
.L1129:
	movq	0(%rbp), %rdi
	leaq	336(%rsp), %rsi
	movq	%rbp, 8(%rsp)
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1127
	movq	8(%rbp), %rdi
	leaq	464(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1183
.L1127:
	addl	$1, %r14d
	addq	$96, %rbp
.L1126:
	cmpl	16(%rsp), %r14d
	jl	.L1129
.L1125:
	movq	%r15, %rsi
	leaq	.LC121(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1183:
	movq	648(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L1124
.L1122:
	.cfi_restore_state
	movq	296(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC98(%rip), %rdx
	leaq	464(%rsp), %rdi
	call	snprintf@PLT
	leaq	464(%rsp), %rax
	movq	%rax, 16(%rsp)
	jmp	.L1123
.L1120:
	movq	152(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC98(%rip), %rdx
	leaq	336(%rsp), %rdi
	leaq	336(%rsp), %r15
	call	snprintf@PLT
	jmp	.L1121
	.cfi_endproc
.LFE74:
	.size	eval_expr, .-eval_expr
	.section	.rodata.str1.1
.LC123:
	.string	"assign %s"
.LC124:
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
	jle	.L1285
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
	leaq	.L1248(%rip), %r12
	movq	%r13, 416(%rsp)
	.cfi_offset 13, -32
	movq	%rsi, %r13
	movaps	%xmm0, (%rsp)
.L1281:
	cmpl	$7, 0(%r13)
	ja	.L1246
	movl	0(%r13), %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1248:
	.long	.L1246-.L1248
	.long	.L1254-.L1248
	.long	.L1253-.L1248
	.long	.L1252-.L1248
	.long	.L1251-.L1248
	.long	.L1250-.L1248
	.long	.L1249-.L1248
	.long	.L1247-.L1248
	.text
	.p2align 4,,10
	.p2align 3
.L1332:
	cmpq	$0, 344(%rsp)
	je	.L1258
.L1266:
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
	jne	.L1328
.L1250:
	movq	24(%r13), %rsi
	leaq	336(%rsp), %rdi
	call	eval_expr
	movl	336(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1332
	cmpl	$2, 336(%rsp)
	je	.L1333
.L1258:
	subq	$-128, %r13
	cmpq	24(%rsp), %r13
	jne	.L1281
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
.L1245:
	movl	%r9d, 144(%rsp)
	movq	%r8, 152(%rsp)
	movdqa	144(%rsp), %xmm1
	movl	%ecx, 176(%rsp)
	movq	176(%rsp), %rax
	movups	%xmm1, (%r15)
	movq	%rax, 32(%r15)
	movups	%xmm0, 16(%r15)
	jmp	.L1244
	.p2align 4,,10
	.p2align 3
.L1247:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	120(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	cmpl	$4, 192(%rsp)
	jne	.L1268
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jle	.L1258
	movq	216(%rsp), %rbx
	leaq	(%rax,%rax,4), %rax
	movq	32(%rsp), %r15
	leaq	144(%rsp), %rbp
	leaq	(%rbx,%rax,8), %r14
.L1272:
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
	jne	.L1328
	addq	$40, %rbx
	cmpq	%rbx, %r14
	jne	.L1272
	movq	%rax, 48(%rsp)
	movl	%edx, 56(%rsp)
	movl	%ecx, 60(%rsp)
	jmp	.L1258
	.p2align 4,,10
	.p2align 3
.L1249:
	movq	24(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movl	104(%r13), %r9d
	testl	%r9d, %r9d
	jle	.L1258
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
	jmp	.L1279
	.p2align 4,,10
	.p2align 3
.L1274:
	testl	%eax, %eax
	jne	.L1278
	testb	%bpl, %bpl
	jne	.L1334
.L1278:
	addq	$1, %r13
	cmpq	%r14, %r13
	je	.L1335
.L1279:
	movq	(%r15,%r13,8), %rcx
	movl	(%rcx), %eax
	cmpl	$2, %eax
	jne	.L1274
	movq	16(%rcx), %rbx
	cmpb	$95, (%rbx)
	jne	.L1286
	cmpb	$0, 1(%rbx)
	je	.L1326
.L1286:
	leaq	.LC62(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1326
	cmpl	$2, 44(%rsp)
	jne	.L1278
	movq	80(%rsp), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1278
	.p2align 4
	.p2align 3
.L1326:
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
	jne	.L1328
	movdqa	160(%rsp), %xmm5
	movl	144(%rsp), %eax
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm5, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	jmp	.L1258
	.p2align 4,,10
	.p2align 3
.L1251:
	movq	24(%r13), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1336
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1263
	testq	%rdx, %rdx
	jne	.L1337
.L1263:
	movq	48(%r13), %rsi
	testq	%rsi, %rsi
	je	.L1264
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
.L1264:
	movq	32(%rsp), %rax
	cmpb	$0, (%rax)
	je	.L1258
.L1339:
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
	jmp	.L1330
	.p2align 4,,10
	.p2align 3
.L1252:
	movq	32(%rsp), %r14
	movq	72(%rsp), %r15
	movq	16(%r13), %rsi
	movb	$1, (%r14)
	movq	%r15, %rdi
	call	eval_expr
.L1329:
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
.L1244:
	movq	376(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1338
	movq	%r15, %rax
	movq	432(%rsp), %r15
	addq	$440, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1254:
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
	jmp	.L1258
	.p2align 4,,10
	.p2align 3
.L1253:
	movl	env_n(%rip), %esi
	movq	8(%r13), %rbp
	testl	%esi, %esi
	jle	.L1322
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
	jmp	.L1259
	.p2align 4,,10
	.p2align 3
.L1257:
	subq	$48, %r14
	cmpq	%rbx, %r14
	je	.L1322
.L1259:
	movq	(%r14), %rdi
	movq	%rbp, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1257
	movq	16(%r13), %rsi
	leaq	96(%rsp), %rdi
	call	eval_expr
	movdqu	96(%rsp), %xmm1
	movups	%xmm1, 8(%r14)
	movdqu	112(%rsp), %xmm1
	movups	%xmm1, 24(%r14)
	movq	128(%rsp), %rax
	movq	%rax, 40(%r14)
	jmp	.L1258
	.p2align 4,,10
	.p2align 3
.L1328:
	movdqa	144(%rsp), %xmm0
	movq	72(%rsp), %r15
	movups	%xmm0, (%r15)
	movdqa	160(%rsp), %xmm0
.L1330:
	movq	176(%rsp), %rax
	movups	%xmm0, 16(%r15)
	movq	%rax, 32(%r15)
	jmp	.L1329
	.p2align 4,,10
	.p2align 3
.L1334:
	movq	64(%rsp), %rax
	cmpq	%rax, 8(%rcx)
	je	.L1326
	addq	$1, %r13
	cmpq	%r14, %r13
	jne	.L1279
	.p2align 4
	.p2align 3
.L1335:
	movq	88(%rsp), %r13
	jmp	.L1258
.L1246:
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
	jmp	.L1258
	.p2align 4,,10
	.p2align 3
.L1333:
	movq	352(%rsp), %rax
	testq	%rax, %rax
	je	.L1258
	cmpb	$0, (%rax)
	jne	.L1266
	jmp	.L1258
	.p2align 4,,10
	.p2align 3
.L1322:
	movq	%rbp, %rsi
	leaq	.LC123(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1336:
	cmpq	$0, 296(%rsp)
	je	.L1263
.L1262:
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
	je	.L1258
	jmp	.L1339
	.p2align 4,,10
	.p2align 3
.L1337:
	cmpb	$0, (%rdx)
	je	.L1263
	jmp	.L1262
.L1285:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	.L1245
.L1268:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC124(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1338:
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
.LC125:
	.string	"E_PRE: precondition failed in %s"
	.section	.rodata.str1.1
.LC126:
	.string	"E_FUEL: %s"
.LC127:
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
	jle	.L1341
	movq	%rbx, 168(%rsp)
	.cfi_offset 3, -56
	movq	%rdx, %rbx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	xorl	%ebp, %ebp
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rdx, %r12
	jmp	.L1344
	.p2align 4,,10
	.p2align 3
.L1373:
	movdqu	(%rbx), %xmm0
	movq	32(%rbx), %rax
	movaps	%xmm0, 112(%rsp)
	movdqu	16(%rbx), %xmm0
	movq	%rax, 144(%rsp)
	movaps	%xmm0, 128(%rsp)
.L1343:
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
	jle	.L1372
.L1344:
	testq	%r12, %r12
	jne	.L1373
	pxor	%xmm1, %xmm1
	movl	$0, 112(%rsp)
	movq	$0, 120(%rsp)
	movl	$0, 144(%rsp)
	movaps	%xmm1, 128(%rsp)
	jmp	.L1343
	.p2align 4,,10
	.p2align 3
.L1372:
	movq	168(%rsp), %rbx
	.cfi_restore 3
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r12
	.cfi_restore 12
.L1341:
	movq	48(%r15), %rsi
	testq	%rsi, %rsi
	je	.L1345
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1374
	movq	80(%rsp), %rdx
	cmpl	$2, 64(%rsp)
	jne	.L1347
	testq	%rdx, %rdx
	jne	.L1375
.L1347:
	movq	8(%r15), %rsi
	leaq	.LC125(%rip), %rdi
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
.L1374:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1347
.L1345:
	cmpb	$0, 72(%r15)
	je	.L1349
	cmpq	$0, 64(%r15)
	jle	.L1376
.L1349:
	movl	88(%r15), %edx
	movq	80(%r15), %rsi
	leaq	16(%rsp), %rdi
	leaq	15(%rsp), %rcx
	movb	$0, 15(%rsp)
	call	eval_stmts
	cmpq	$0, 56(%r15)
	je	.L1350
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
	je	.L1377
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L1352
	cmpl	$2, 64(%rsp)
	je	.L1378
.L1352:
	movq	8(%r15), %rsi
	leaq	.LC127(%rip), %rdi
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
.L1377:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1352
.L1350:
	movdqa	16(%rsp), %xmm0
	movq	48(%rsp), %rax
	movl	%r14d, env_n(%rip)
	movups	%xmm0, 0(%r13)
	movdqa	32(%rsp), %xmm0
	movq	%rax, 32(%r13)
	movups	%xmm0, 16(%r13)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1379
	movq	%r13, %rax
	movq	200(%rsp), %r14
	movq	192(%rsp), %r13
	movq	208(%rsp), %r15
	addq	$216, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L1378:
	.cfi_restore_state
	cmpb	$0, (%rdx)
	jne	.L1350
	jmp	.L1352
.L1375:
	cmpb	$0, (%rdx)
	jne	.L1345
	jmp	.L1347
.L1376:
	movq	8(%r15), %rsi
	leaq	.LC126(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
.L1379:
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
.LC128:
	.string	"--version"
.LC129:
	.string	"lyn 1.5.1-wave2"
.LC130:
	.string	"--fmt"
.LC131:
	.string	"m %s\n\n"
.LC132:
	.string	"r %s {\n"
.LC133:
	.string	"  %s: I\n"
.LC134:
	.string	"}\n"
.LC135:
	.string	"e %s {\n"
.LC136:
	.string	"  %s\n"
.LC137:
	.string	".f "
.LC138:
	.string	"f "
.LC139:
	.string	"%s("
.LC140:
	.string	"%s: I"
.LC141:
	.string	") > U / io {\n  /* body */\n}\n"
.LC142:
	.string	"harness"
.LC143:
	.string	"li "
.LC144:
	.string	"\n#"
	.section	.rodata.str1.8
	.align 8
.LC145:
	.string	"E540: prose/markdown is not wire\n"
	.section	.rodata.str1.1
.LC146:
	.string	"E542:need-kind\n"
.LC147:
	.string	"\"li\""
.LC148:
	.string	"lyn_intent"
	.section	.rodata.str1.8
	.align 8
.LC149:
	.string	"E540: not a lyn_intent envelope\n"
	.section	.rodata.str1.1
.LC150:
	.string	"\"k\""
.LC151:
	.string	"\"c\""
.LC152:
	.string	"\"r\""
.LC153:
	.string	"\"b\""
.LC154:
	.string	"\"f\""
.LC155:
	.string	"E542:need-kind-or-fields\n"
.LC156:
	.string	"b "
	.section	.rodata.str1.8
	.align 8
.LC157:
	.base64	"eyJsaSI6MSwiayI6IiVzIiwiYyI6JXMsInIiOiIlcyIsImIiOiIlcyIsImYiOiVzfQoA"
	.section	.rodata.str1.1
.LC158:
	.string	"--vm"
.LC159:
	.string	"--compile"
.LC160:
	.string	"-o"
.LC161:
	.string	"compile: no main"
	.section	.rodata.str1.8
	.align 8
.LC162:
	.string	"compile: control-flow use eval for now"
	.section	.rodata.str1.1
.LC163:
	.string	"write"
.LC164:
	.string	"LYNBC001"
.LC165:
	.base64	"Y29tcGlsZWQgJXMg4oaSICVzCgA="
.LC166:
	.string	"--check"
.LC167:
	.string	"--safe-check"
.LC168:
	.string	"check ok"
.LC169:
	.string	"no main"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB92:
	.cfi_startproc
	subq	$200, %rsp
	.cfi_def_cfa_offset 208
	movq	%fs:40, %rax
	movq	%rax, 136(%rsp)
	xorl	%eax, %eax
	movq	%rbx, 152(%rsp)
	cmpl	$1, %edi
	.cfi_offset 3, -56
	jle	.L1544
	movq	8(%rsi), %rbx
	movq	%r12, 168(%rsp)
	.cfi_offset 12, -40
	movq	%rsi, %r12
	leaq	.LC128(%rip), %rsi
	movq	%r13, 176(%rsp)
	.cfi_offset 13, -32
	movl	%edi, %r13d
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1545
	leaq	.LC130(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 160(%rsp)
	.cfi_offset 6, -48
	call	strcmp@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L1384
	cmpl	$2, %r13d
	je	.L1541
	movq	16(%r12), %rdi
	movq	%r14, 184(%rsp)
	.cfi_offset 14, -24
	call	load_pipeline
	movq	cur_mod(%rip), %rsi
	xorl	%eax, %eax
	leaq	.LC131(%rip), %rdi
	call	printf@PLT
	cmpl	$0, nrecs(%rip)
	jle	.L1386
	xorl	%r14d, %r14d
	leaq	.LC134(%rip), %r12
	.p2align 4
	.p2align 3
.L1389:
	movq	recs(%rip), %rax
	movq	%r14, %r13
	leaq	.LC132(%rip), %rdi
	salq	$5, %r13
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	movl	24(%rax), %esi
	testl	%esi, %esi
	jle	.L1387
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1388:
	movq	8(%rax), %rax
	leaq	.LC133(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 24(%rax)
	jg	.L1388
.L1387:
	movq	%r12, %rdi
	addq	$1, %r14
	call	puts@PLT
	cmpl	%r14d, nrecs(%rip)
	jg	.L1389
.L1386:
	cmpl	$0, nenums(%rip)
	jle	.L1390
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	leaq	.LC134(%rip), %r12
	.p2align 4
	.p2align 3
.L1393:
	movq	enums(%rip), %rax
	leaq	.LC135(%rip), %rdi
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	movl	16(%rax), %ecx
	testl	%ecx, %ecx
	jle	.L1391
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1392:
	movq	8(%rax), %rax
	leaq	.LC136(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 16(%rax)
	jg	.L1392
.L1391:
	movq	%r12, %rdi
	addl	$1, %r14d
	addq	$24, %r13
	call	puts@PLT
	cmpl	nenums(%rip), %r14d
	jl	.L1393
.L1390:
	cmpl	$0, nfns(%rip)
	jle	.L1535
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1399:
	movq	fns(%rip), %r12
	addq	%r13, %r12
	cmpb	$0, 16(%r12)
	je	.L1394
	leaq	.LC137(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L1395:
	movq	8(%r12), %rsi
	leaq	.LC139(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	32(%r12), %edx
	testl	%edx, %edx
	jle	.L1396
	xorl	%ebx, %ebx
	jmp	.L1398
	.p2align 4,,10
	.p2align 3
.L1397:
	movq	%rbx, %rax
	leaq	.LC140(%rip), %rdi
	addq	$1, %rbx
	salq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	cmpl	%ebx, 32(%r12)
	jle	.L1396
.L1398:
	testq	%rbx, %rbx
	je	.L1397
	leaq	.LC97(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1397
.L1384:
	.cfi_restore 14
	leaq	.LC142(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1400
	cmpl	$2, %r13d
	je	.L1541
	movq	16(%r12), %rdi
	call	read_file
	movl	$8388627, %edx
	movq	%rax, %rbx
	movq	%rax, %rbp
	jmp	.L1401
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1403:
	addq	$1, %rbp
.L1401:
	movzbl	0(%rbp), %r12d
	leal	-9(%r12), %eax
	cmpb	$23, %al
	ja	.L1402
	btq	%rax, %rdx
	jc	.L1403
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1456
.L1414:
	movq	%rbx, %r12
	testq	%rbx, %rbx
	jne	.L1406
	jmp	.L1546
	.p2align 4,,10
	.p2align 3
.L1415:
	movb	$0, (%rax)
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1416
	leaq	1(%r13), %r12
.L1406:
	cmpb	$0, (%r12)
	je	.L1410
	movl	$10, %esi
	movq	%r12, %rdi
	call	strchr@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1415
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1416
.L1410:
	cmpb	$123, 0(%rbp)
	je	.L1408
.L1537:
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	testq	%rbx, %rbx
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	je	.L1413
	xorl	%eax, %eax
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	xorl	%ebp, %ebp
	movq	%rax, 24(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.L1412
	.p2align 4,,10
	.p2align 3
.L1547:
	cmpb	$32, 1(%rbx)
	jne	.L1423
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
.L1424:
	testq	%r15, %r15
	je	.L1432
	movb	$10, (%r15)
	leaq	1(%r15), %rbx
.L1412:
	cmpb	$0, (%rbx)
	je	.L1432
	movl	$10, %esi
	movq	%rbx, %rdi
	call	strchr@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L1421
	movb	$0, (%rax)
.L1421:
	movzbl	(%rbx), %eax
	cmpl	$107, %eax
	je	.L1547
.L1423:
	cmpl	$99, %eax
	jne	.L1426
	cmpb	$32, 1(%rbx)
	jne	.L1426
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
	jmp	.L1424
	.p2align 4,,10
	.p2align 3
.L1396:
	.cfi_restore 15
	leaq	.LC141(%rip), %rdi
	addl	$1, %ebp
	addq	$96, %r13
	call	puts@PLT
	cmpl	nfns(%rip), %ebp
	jl	.L1399
.L1535:
	movq	160(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r14
	.cfi_restore 14
.L1383:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1548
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
.L1394:
	.cfi_def_cfa_offset 208
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC138(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1395
.L1545:
	.cfi_restore 6
	.cfi_restore 14
	leaq	.LC129(%rip), %rdi
	call	puts@PLT
	jmp	.L1383
.L1400:
	.cfi_offset 6, -48
	leaq	.LC158(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L1434
	cmpl	$2, %r13d
	je	.L1541
	movq	16(%r12), %rdi
	call	bc_run
	movq	160(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1383
	.p2align 4,,10
	.p2align 3
.L1426:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$114, %eax
	jne	.L1428
	cmpb	$32, 1(%rbx)
	jne	.L1428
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
	jmp	.L1424
.L1428:
	movl	$2, %edx
	leaq	.LC156(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1549
	movl	$2, %edx
	leaq	.LC138(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1550
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L1424
	cmpb	$108, %al
	je	.L1424
	movq	%rbx, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1424
	jmp	.L1543
.L1549:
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
	jmp	.L1424
.L1432:
	testq	%rbp, %rbp
	je	.L1413
	testq	%r12, %r12
	je	.L1413
	movq	16(%rsp), %r8
	testq	%r13, %r13
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orb	%dl, %al
	jne	.L1413
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.L1413
	movq	%rax, %r9
	movq	%rbp, %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	leaq	.LC157(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	184(%rsp), %r14
	.cfi_restore 14
	movq	192(%rsp), %r15
	.cfi_restore 15
	jmp	.L1383
.L1550:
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
	jmp	.L1424
.L1402:
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1414
	testb	%r12b, %r12b
	je	.L1410
	cmpb	$123, %r12b
	je	.L1410
.L1456:
	movl	$3, %edx
	leaq	.LC143(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1537
	leaq	.LC144(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1414
	jmp	.L1537
.L1434:
	leaq	.LC159(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1551
	leaq	.LC166(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1450
	leaq	.LC167(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L1450
	cmpb	$45, (%rbx)
	je	.L1541
	movq	%rbx, %rdi
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1452
.L1454:
	movq	8(%rbp), %rdi
	leaq	.LC90(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r12d
	addq	$96, %rbp
.L1452:
	cmpl	%r12d, %r13d
	jg	.L1454
	testq	%rbx, %rbx
	je	.L1552
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1383
.L1408:
	.cfi_restore_state
	leaq	.LC147(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1553
.L1418:
	leaq	.LC150(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1419
	leaq	.LC151(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1419
	leaq	.LC152(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1419
	leaq	.LC153(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1419
	leaq	.LC154(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1419
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L1554
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1383
.L1551:
	.cfi_restore_state
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	cmpl	$4, %r13d
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jle	.L1385
	movq	24(%r12), %rdi
	leaq	.LC160(%rip), %rsi
	call	strcmp@PLT
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L1385
	movq	16(%r12), %rdi
	xorl	%ebp, %ebp
	call	load_pipeline
	movl	$8, %ecx
	movl	%r15d, %eax
	leaq	96(%rsp), %rdi
	rep stosl
	movl	nfns(%rip), %r14d
	movq	fns(%rip), %rbx
	jmp	.L1436
.L1438:
	movq	8(%rbx), %rdi
	leaq	.LC90(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	cmove	%rbx, %rbp
	addl	$1, %r15d
	addq	$96, %rbx
.L1436:
	cmpl	%r14d, %r15d
	jl	.L1438
	testq	%rbp, %rbp
	je	.L1555
	xorl	%ebx, %ebx
	cmpl	$0, 88(%rbp)
	jle	.L1445
	.p2align 4
	.p2align 3
.L1442:
	movq	%rbx, %rax
	salq	$7, %rax
	addq	80(%rbp), %rax
	movl	(%rax), %edx
	testl	%edx, %edx
	je	.L1462
	cmpl	$3, %edx
	jne	.L1440
.L1462:
	movq	16(%rax), %rsi
	leaq	96(%rsp), %rdi
	addq	$1, %rbx
	call	compile_expr
	cmpl	%ebx, 88(%rbp)
	jg	.L1442
.L1445:
	movl	108(%rsp), %edx
	cmpl	%edx, 104(%rsp)
	jl	.L1444
	testl	%edx, %edx
	leal	(%rdx,%rdx), %eax
	movl	$256, %edx
	movq	96(%rsp), %rdi
	cmove	%edx, %eax
	movslq	%eax, %rsi
	movl	%eax, 108(%rsp)
	call	realloc@PLT
	movq	%rax, 96(%rsp)
.L1444:
	movslq	104(%rsp), %rax
	leaq	.LC116(%rip), %rsi
	leal	1(%rax), %edx
	movl	%edx, 104(%rsp)
	movq	96(%rsp), %rdx
	movb	$0, (%rdx,%rax)
	movq	32(%r12), %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1556
	movq	%rax, %rcx
	movl	$8, %edx
	movl	$1, %esi
	xorl	%ebx, %ebx
	leaq	.LC164(%rip), %rdi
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
	jmp	.L1448
.L1449:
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
.L1448:
	cmpl	%ebx, 120(%rsp)
	jg	.L1449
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
	leaq	.LC165(%rip), %rsi
	call	fprintf@PLT
	movq	160(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r14
	.cfi_restore 14
	movq	192(%rsp), %r15
	.cfi_restore 15
	jmp	.L1383
.L1554:
	.cfi_offset 6, -48
	movq	stdout(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1383
.L1553:
	.cfi_restore_state
	leaq	.LC148(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1418
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	leaq	.LC149(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1450:
	.cfi_restore_state
	cmpl	$2, %r13d
	je	.L1541
	movq	16(%r12), %rdi
	call	load_pipeline
	leaq	.LC168(%rip), %rdi
	call	puts@PLT
	movq	160(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1383
.L1546:
	.cfi_restore_state
	cmpb	$123, 0(%rbp)
	je	.L1408
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1413:
	movq	stderr(%rip), %rcx
	movl	$15, %edx
	movl	$1, %esi
	leaq	.LC146(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1416:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1543:
	movq	stderr(%rip), %rcx
	movl	$33, %edx
	movl	$1, %esi
	leaq	.LC145(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1556:
	leaq	.LC163(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1555:
	leaq	.LC161(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1440:
	leaq	.LC162(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1548:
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
.L1544:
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
.L1385:
	call	usage
.L1552:
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC169(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1541:
	.cfi_restore_state
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L1385
.L1419:
	.cfi_restore_state
	movq	stderr(%rip), %rcx
	movl	$25, %edx
	leaq	.LC155(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
	.cfi_endproc
.LFE92:
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.type	CSWTCH.266, @object
	.size	CSWTCH.266, 4
CSWTCH.266:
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
	.quad	.LC76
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
.LC95:
	.long	0
	.long	-1074790400
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
