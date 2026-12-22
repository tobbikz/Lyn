	.file	"fe.S"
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
	.string	"{\"code\":\"E400\",\"msg\":\"AOT gap: %s\",\"hint\":\"use eval or --vm; AOT supports Int/Str/Bool, locals, + - * / cmp, if/while, print, user fns \342\200\224 see CODEGEN\"}\n"
	.text
	.p2align 4
	.type	aot_e400, @function
aot_e400:
.LFB95:
	.cfi_startproc
	cmpl	$0, compile_soft(%rip)
	je	.Laot_e400_hard
	cmpl	$0, aot_trace(%rip)		/* #552: LYN_TRACE=1 names the construct */
	je	.Laot_e400_jmp
	subq	$8, %rsp
	movq	%rdi, %rdx
	movq	stderr(%rip), %rdi
	leaq	.LCgap(%rip), %rsi
	movq	chk_fn(%rip), %rax
	testq	%rax, %rax
	je	.Laot_e400_nf
	movq	0(%rax), %rcx
	movq	8(%rax), %r8
	leaq	.LCgap2(%rip), %rsi
.Laot_e400_nf:
	xorl	%eax, %eax
	call	fprintf@PLT
	call	dbg_die_ctx
	movq	stderr(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	addq	$8, %rsp
.Laot_e400_jmp:
	leaq	compile_jmp(%rip), %rdi
	movl	$1, %esi
	call	longjmp@PLT
.Laot_e400_hard:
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
	call	qcmp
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

/* rdi=name of a local that must already exist → slot index. aot_loc creates the
 * slot on a miss, which turned unknown names into reads of stack garbage (#553
 * E311, #554 E300). A miss here is an AOT gap: eval reports the real error. */
	.p2align 4
	.type	aot_need, @function
aot_need:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %r12
	xorl	%ebx, %ebx
.Lanl_l:
	cmpl	AOT_NL(%rip), %ebx
	jge	.Lanl_miss
	leaq	AOT_LOCS(%rip), %rax
	movq	(%rax,%rbx,8), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lanl_hit
	incl	%ebx
	jmp	.Lanl_l
.Lanl_hit:
	movl	%ebx, %eax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
.Lanl_miss:
	movq	%r12, %rdi
	call	aot_e400
	.size	aot_need, .-aot_need
	.section	.rodata.str1.8
	.align 8
.LC6:
	.string	"lyn 1.10.0-wave5-kits\n  lyn <file> | --tree <file> | --native <file> | --alone in out | --hot-patch base patch | --check | --fmt | harness | --compile | --vm | --aot in -o bin | --emit-asm in -o out.S | --version\n  lyn help  (commands: cat ls cp find ...)\n"
.LChot_patch:
	.string	"--hot-patch"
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
	call	fe_realloc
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
	.globl	env_push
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
	/* The env stack must never move: evaluators hold pointers to variable slots (assignment
	   targets, argument values) across calls that push more locals, and a realloc at cap 64
	   left them writing into freed memory (#547). Reserve a big virtual range once
	   (MAP_NORESERVE, 4M entries * 48 B) and bump inside it; out of reserve -> E507. */
	testl	%eax, %eax
	jne	.Lenv_full
	movq	%rcx, 8(%rsp)
	movl	%edx, 4(%rsp)
	xorl	%edi, %edi
	movl	$201326592, %esi
	movl	$3, %edx
	movl	$16418, %ecx
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	je	.Lenv_full
	movl	$4194304, env_cap(%rip)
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
.Lenv_full:
	.cfi_restore_state
	leaq	.Lenv_ovf(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE69:
	.size	env_push, .-env_push

/* env_push for `x := e`: reuse the entry when this call already bound the name.
 * Pushing a new one per loop iteration made loops quadratic and ended in E507. */
	.type	env_drop, @function
env_drop:					/* rdi = env_n right after the push */
	cmpl	env_n(%rip), %edi
	jne	1f
	subl	$1, env_n(%rip)
	ret
1:	leaq	(%rdi,%rdi,2), %rax		/* names bound by the body stay visible */
	salq	$4, %rax
	addq	env(%rip), %rax
	leaq	.Lenv_dead(%rip), %rcx
	movq	%rcx, -48(%rax)
	ret
.Lenv_dead:
	.string	""
	.size	env_drop, .-env_drop

	.type	env_bind, @function
env_bind:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movslq	eval_depth(%rip), %rax
	cmpq	$4095, %rax
	ja	.Lebn_new
	leaq	run_env_arr(%rip), %rcx
	movslq	(%rcx,%rax,4), %r13
	movslq	env_n(%rip), %rbx
	movq	%rdi, %r12
.Lebn_l:
	decq	%rbx
	cmpq	%r13, %rbx
	jl	.Lebn_miss
	leaq	(%rbx,%rbx,2), %rax
	salq	$4, %rax
	addq	env(%rip), %rax
	movq	(%rax), %rdi
	cmpq	%r12, %rdi
	je	.Lebn_hit
	movzbl	(%rdi), %ecx
	cmpb	(%r12), %cl
	jne	.Lebn_l
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lebn_l
.Lebn_hit:
	leaq	(%rbx,%rbx,2), %rax
	salq	$4, %rax
	addq	env(%rip), %rax
	movdqu	32(%rsp), %xmm0
	movups	%xmm0, 8(%rax)
	movdqu	48(%rsp), %xmm0
	movups	%xmm0, 24(%rax)
	movq	64(%rsp), %rcx
	movq	%rcx, 40(%rax)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lebn_miss:
	movq	%r12, %rdi
.Lebn_new:
	popq	%r13
	popq	%r12
	popq	%rbx
	jmp	env_push
	.size	env_bind, .-env_bind
	.section	.rodata
.Lenv_ovf:
	.string	"E507: environment stack exhausted (too many live locals / recursion)"
	.text
	.section	.text.unlikely,"ax",@progbits
.LCOLDB7:
	.text
.LHOTB7:
	.p2align 4
	.globl	aalloc
	.type	aalloc, @function
aalloc:
.LFB25:
	.cfi_startproc
	cmpl	$0, gc_on(%rip)			/* run time: collected heap (gc.S) */
	jne	gc_alloc
	leaq	7(%rdi), %rdx
	movq	arena_n(%rip), %rcx
	movq	arena_cap(%rip), %rax
	andq	$-8, %rdx
	movq	arena(%rip), %rdi
	addq	%rcx, %rdx
	cmpq	%rdx, %rax
	jnb	.L108
	/* The arena must never move (AST nodes, strings and env values point into it):
	   no realloc. Reserve a big virtual range once (MAP_NORESERVE, 8 GiB, fallback 2 GiB) and bump inside it;
	   pages are committed only when touched. Out of reserve -> abort (clean, no dangling pointers). */
	testq	%rdi, %rdi
	jne	.L106
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movq	%rdx, 8(%rsp)
	movq	%rcx, (%rsp)
	movabsq	$8589934592, %rsi
	movq	img_at(%rip), %rdi		/* 0, or where an image wants it */
	movl	$3, %edx
	movl	$16418, %ecx
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	jne	.Lar_ok
	movabsq	$2147483648, %rsi
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$16418, %ecx
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	je	.L106
	movq	%rax, arena(%rip)
	movabsq	$2147483648, %rsi
	jmp	.Lar_set
.Lar_ok:
	movq	%rax, arena(%rip)
	movabsq	$8589934592, %rsi
.Lar_set:
	movq	%rsi, arena_cap(%rip)
	movq	8(%rsp), %rdx
	cmpq	%rdx, %rsi
	jb	.L106
	movq	(%rsp), %rcx
	movq	arena(%rip), %rax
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
	.globl	astr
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
	.globl	acat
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
	.type	find_fn0, @function
find_fn0:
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
	call	qcmp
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
	call	qcmp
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
	.size	find_fn0, .-find_fn0

/* find_fn(name): an unqualified name is first a function of the CALLER'S module (checker:
 * chk_mod; evaluator: run_mod_arr[eval_depth], set by eval_fn), then one of the language, then
 * the first match in any import. A `get` in one module never hides the language's `get` in
 * another. Answers are remembered per call site: a name in the tree keeps its address.
 * (#549, #534) */
	.text
	.p2align 4
	.globl	find_fn
	.type	find_fn, @function
find_fn:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	chk_mod(%rip), %r12
	testq	%r12, %r12
	jne	1f
	movslq	eval_depth(%rip), %rax
	cmpq	$4095, %rax
	ja	1f
	leaq	run_mod_arr(%rip), %rcx
	movq	(%rcx,%rax,8), %r12
1:	movq	%rbx, %rax
	leaq	(%rax,%r12,2), %rax
	shrq	$3, %rax
	andl	$4095, %eax
	leaq	(%rax,%rax,4), %rax
	leaq	ff_seen(%rip), %r15
	leaq	(%r15,%rax,8), %r15		/* name module nfns copy answer */
	cmpq	(%r15), %rbx
	jne	2f
	cmpq	8(%r15), %r12
	jne	2f
	movslq	nfns(%rip), %rax
	cmpq	16(%r15), %rax
	jne	2f
	movq	%rbx, %rdi
	movq	24(%r15), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2f
	movq	32(%r15), %rax
	jmp	9f
2:	call	find_fn_slow
	movq	%rax, %r13
	movq	24(%r15), %rdi
	call	fe_free
	movq	%rbx, %rdi
	call	fe_strdup
	movq	%rax, 24(%r15)
	movq	%rbx, (%r15)
	movq	%r12, 8(%r15)
	movslq	nfns(%rip), %rax
	movq	%rax, 16(%r15)
	movq	%r13, 32(%r15)
	movq	%r13, %rax
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	find_fn, .-find_fn

/* rbx=name r12=module or 0 → rax. Keeps rbx r12 r15 */
	.type	find_fn_slow, @function
find_fn_slow:
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rbx, %rdi
	movl	$46, %esi
	call	strchr@PLT
	testq	%rax, %rax
	jne	.Lff_orig
	testq	%r12, %r12
	je	.Lff_orig
	xorl	%r13d, %r13d
.Lff_l:
	cmpl	nfns(%rip), %r13d
	jge	.Lff_core
	leaq	(%r13,%r13,2), %r14
	salq	$5, %r14
	addq	fns(%rip), %r14
	movq	8(%r14), %rdi
	movq	%rbx, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lff_n
	movq	0(%r14), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lff_n
	movq	%r14, %rax
	jmp	.Lff_ret
.Lff_n:
	addl	$1, %r13d
	jmp	.Lff_l
.Lff_core:
	leaq	ff_core(%rip), %r14
3:	cmpb	$0, (%r14)
	je	4f
	movq	%r14, %rdi
	movq	%rbx, %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lff_none
	movq	%r14, %rdi
	call	strlen@PLT
	leaq	1(%r14,%rax), %r14
	jmp	3b
4:	movq	%rbx, %rdi
	call	sp_row
	testq	%rax, %rax
	je	.Lff_orig
.Lff_none:
	xorl	%eax, %eax
	jmp	.Lff_ret
.Lff_orig:
	movq	%rbx, %rdi
	call	find_fn0
.Lff_ret:
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	ret
	.size	find_fn_slow, .-find_fn_slow
	.section	.rodata
ff_core:
	.string	"get"
	.string	"len"
	.string	"print"
	.string	"range"
	.string	"abs"
	.string	"clamp"
	.string	"str_len"
	.string	"str_int"
	.string	"str_float"
	.string	"str_concat"
	.string	"str_slice"
	.string	"str_contains"
	.string	"str_format"
	.string	"list_filter"
	.string	"list_map"
	.string	"list_pop"
	.string	"list_rev"
	.string	"list_set"
	.string	"list_slice"
	.string	"list_sum"
	.string	"map_new"
	.string	"map_get"
	.string	"map_set"
	.string	"json_parse"
	.string	"json_stringify"
	.string	"env_get"
	.string	"read_file"
	.string	"read_file_soft"
	.string	"write_file"
	.string	"http_get"
	.byte	0
	.text
	.local	ff_seen
	.pushsection .bss.z,"aw",@nobits
	.balign	16
ff_seen:	.skip	163840	
	.popsection
	.bss
	.comm	chk_mod,8,8
	.comm	chk_fn,8,8
	.comm	aot_trace,4,4
	.pushsection .bss.z,"aw",@nobits
	.globl	run_fn_arr
	.balign	8
run_fn_arr:	.skip	32768	
	.popsection
	.pushsection .bss.z,"aw",@nobits
	.globl	run_mod_arr
	.balign	8
run_mod_arr:	.skip	32768	
	.popsection
	.text

/* rdi=method short name (e.g. "tag"). rax=fn* whose name ends with .meth, else 0 */
	.globl	find_method
	.type	find_method, @function
find_method:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	movl	nfns(%rip), %r13d
	testl	%r13d, %r13d
	jle	.Lfm0
	xorl	%r14d, %r14d
	movq	fns(%rip), %rbx
.Lfm_loop:
	cmpl	%r13d, %r14d
	jge	.Lfm0
	/* fn stride 96 (3*32): name @8 */
	leaq	(%r14,%r14,2), %rax
	salq	$5, %rax
	leaq	(%rbx,%rax), %r8
	movq	8(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lfm_next
	pushq	%r8
	movl	$46, %esi
	call	strrchr@PLT
	popq	%r8
	testq	%rax, %rax
	je	.Lfm_next
	leaq	1(%rax), %rdi
	movq	%r12, %rsi
	pushq	%r8
	call	qcmp
	popq	%r8
	testl	%eax, %eax
	jne	.Lfm_next
	movq	%r8, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lfm_next:
	incl	%r14d
	jmp	.Lfm_loop
.Lfm0:
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	find_method, .-find_method

	.section	.rodata.str1.1
.LC9:
	.string	"lyn: "
	.text
	.p2align 4
	.globl	die
	.bss
	.globl	compile_soft
	.align 4
compile_soft:
	.long	0
	.globl	aot_quiet
	.align 4
aot_quiet:
	.long	0
	.align 16
	.globl	compile_jmp
compile_jmp:
	.skip	256

	.text
	.type	die, @function
die:
.LFB29:
	.cfi_startproc
	# soft compile: longjmp to --vm/--native surface fallback instead of exit
	cmpl	$0, compile_soft(%rip)
	je	.Ldie_hard
	cmpl	$0, aot_trace(%rip)		/* #552: LYN_TRACE=1 prints why AOT gave up */
	jne	.Ldie_hard
	leaq	compile_jmp(%rip), %rdi
	movl	$1, %esi
	call	longjmp@PLT
.Ldie_hard:
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	leaq	16(%rsp), %r10			/* arguments on the stack */
	movq	%rdi, %rbx
	subq	$208, %rsp
	.cfi_def_cfa_offset 224
	andq	$-16, %rsp			/* some callers are misaligned; never crash here */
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
	movq	%r10, %rax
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
	/* #536: name the function being checked / evaluated */
	movq	chk_fn(%rip), %rax
	testq	%rax, %rax
	jne	.Ldie_ctx
	movslq	eval_depth(%rip), %rcx
	testq	%rcx, %rcx
	jle	.Ldie_nl
	cmpq	$4095, %rcx
	ja	.Ldie_nl
	leaq	run_fn_arr(%rip), %rdx
	movq	(%rdx,%rcx,8), %rax
	testq	%rax, %rax
	je	.Ldie_nl
.Ldie_ctx:
	movq	stderr(%rip), %rdi
	leaq	.LCdie_in(%rip), %rsi
	movq	0(%rax), %rdx
	movq	8(%rax), %rcx
	xorl	%eax, %eax
	call	fprintf@PLT
.Ldie_nl:
	call	dbg_die_ctx
	movq	stderr(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	cmpl	$0, compile_soft(%rip)
	je	.Ldie_exit
	leaq	compile_jmp(%rip), %rdi
	movl	$1, %esi
	call	longjmp@PLT
.Ldie_exit:
	movl	$1, %edi
	call	exit@PLT
	.cfi_endproc
.LFE29:
	.size	die, .-die
	.section	.rodata.str1.1
.LC10:
	.string	"rb"
.LCgap:
	.string	"lyn: AOT gap: %s"
.LCgap2:
	.string	"lyn: AOT gap: %s (in fn %s.%s)"
.LCtrace:
	.string	"LYN_TRACE"
.LCdie_in:
	.string	" (in fn %s.%s)"
.LC11:
	.string	"open %s"
	.text
	.p2align 4
	.type	fopen_text, @function
fopen_text:				/* fopen, but a folder is a miss: its size is not one */
	pushq	%rbx
	call	fopen@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	1f
	movq	%rax, %rdi
	call	fgetc@PLT
	movq	%rbx, %rdi
	call	ferror@PLT
	testl	%eax, %eax
	je	1f
	movq	%rbx, %rdi
	call	fclose@PLT
	xorl	%ebx, %ebx
1:	movq	%rbx, %rax
	popq	%rbx
	ret
	.size	fopen_text, .-fopen_text

	.type	fread_all, @function
fread_all:				/* FILE* > text in the arena: to the end, for /proc and pipes say no size */
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rdi, %rbx
	xorl	%esi, %esi
	movl	$2, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	jg	1f
	movl	$65536, %r12d
1:	addq	$1, %r12			/* one more, to see the end without growing */
	movq	%rbx, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	clearerr@PLT
	movq	%r12, %rdi
	call	fe_malloc
	movq	%rax, %rbp
	xorl	%r13d, %r13d			/* r13 = bytes so far */
2:	testq	%rbp, %rbp
	je	4f
	leaq	0(%rbp,%r13), %rdi
	movl	$1, %esi
	movq	%r12, %rdx
	subq	%r13, %rdx
	movq	%rbx, %rcx
	call	fread@PLT
	addq	%rax, %r13
	testq	%rax, %rax
	je	3f
	cmpq	%r12, %r13
	jb	2b
	addq	%r12, %r12
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call	fe_realloc
	movq	%rax, %rbp
	jmp	2b
3:	leaq	1(%r13), %rdi
	call	aalloc
	movq	%rax, %r12
	movq	%rax, %rdi
	movq	%rbp, %rsi
	movq	%r13, %rdx
	call	memcpy@PLT
	movb	$0, (%r12,%r13)
	movq	%rbp, %rdi
	call	fe_free
	movq	%r12, %rax
	jmp	5f
4:	leaq	.LC_nomem(%rip), %rdi
	xorl	%eax, %eax
	call	die
5:	addq	$8, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
.LC_nomem: .string "read_file: no memory for the file"
	.size	fread_all, .-fread_all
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
	call	fe_malloc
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
	.globl	read_stdin
	.type	read_stdin, @function
read_stdin:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	read_stdin_body
	ret
read_stdin_body:
	pushq	%rbx
	pushq	%r12
	xorl	%r12d, %r12d
	movl	$4096, %edi
	call	fe_malloc
	movq	%rax, %rbx
	testq	%rbx, %rbx
	je	.Lrsbad
.Lrsloop:
	movq	stdin(%rip), %rcx
	leaq	(%rbx,%r12), %rdi
	movl	$4095, %edx
	movl	$1, %esi
	call	fread@PLT
	addq	%rax, %r12
	testq	%rax, %rax
	je	.Lrsdone
	movq	%rbx, %rdi
	leaq	8192(%r12), %rsi
	call	fe_realloc
	testq	%rax, %rax
	je	.Lrsbad
	movq	%rax, %rbx
	jmp	.Lrsloop
.Lrsdone:
	movb	$0, (%rbx,%r12)
	movq	%rbx, %rax
	popq	%r12
	popq	%rbx
	ret
.Lrsbad:
	leaq	.LC12(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	read_stdin, .-read_stdin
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
	call	fe_calloc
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
	call	fe_calloc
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
	call	fe_malloc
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
	je	.Lbcdiv0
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
.Lbcdiv0:
	leaq	.Le514s(%rip), %rdi
	xorl	%eax, %eax
	call	die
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
.LCty:
	.string	"check: type"
.LCfuel_use:
	.string	"  subq $1, -%d(%%rbp)\n  lyntrap jle, lyn_aot_fuel\n"
.LCfuel_set:
	.string	"  movq $%lld, %%rax\n  movq %%rax, -%d(%%rbp)\n"
.LCfuel_nm:
	.string	"$fuel"
.LClen:
	.string	"len"
.LCprof:
	.string	"prof"
.LCdebug:
	.string	"debug"
.LCsafe_own:
	.string	"--safe-own"
.LCargm:
	.string	"  movq %d(%%rsp), %%%s\n"
.LCargp:
	.string	"  leaq %d(%%rsp), %%rsp\n"
.LCargi:
	.string	"  movq %d(%%rbp), %%rax\n"
.LCrax:
	.string	"rax"
.LCprty:
	.string	"print of a value whose type is only known at run time"
.LCcontract:
	.string	"@post on a function that may end without a value"
.LCconstr:
	.string	"contract on a Str"
.LCret:
	.string	"ret"
.LCpre_t:
	.string	"  testq %%rax, %%rax\n  jnz 77f\n  lynfail lyn_aot_pre\n77:\n"
.LCpost_t:
	.string	"  testq %%rax, %%rax\n  jnz 77f\n  lynfail lyn_aot_post\n77:\n"
.LCstrord:
	.string	"string ordering (< > <= >=)"
.LC17:
	.string	"print"
.LC18:
	.string	"wire_out"
.LC19:
	.string	"wire_inbox_put"
	.section	.rodata.str1.8
	.align 8
.LC20:
	.string	"E311: print/wire_out/wire_inbox needs / io"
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
.LCxc_gs: .string "graft_set"
.LCxc_as: .string "adrenaline_set"
.LCxc_fa: .string "forget_after"
.LCe301: .string "E301: xc mutator needs / xc"
.LCxc_eff: .string "xc"
.LCtui_eff: .string "tui"
.LC27:
	.string	"str_concat"
.LC28:
	.string	"env_get"
.LC29:
	.string	"intent_k"
.LC30:
	.string	"wire_inbox_last"
.LC31:
	.string	"taint"
.LCta:
	.string	"Tn|%lld"
.LC32:
	.string	"verify_gate"
.LC33:
	.string	"epi_tag"
.LC34:
	.string	"epi_unwrap"
.LC35:
	.string	"str_len"
.LC36:
	.string	"abs"
.LC37:
	.string	"list_sum"
.LC38:
	.string	"h_offer"
.LC39:
	.string	"h_claim"
.LC40:
	.string	"handshake_offer"
.LC41:
	.string	"handshake_claim"
.LC42:
	.string	"h_clear"
.LC43:
	.string	"handshake_clear"
.LC44:
	.string	"list_rev"
.LC45:
	.string	"is_tainted"
	.text
	.p2align 4
	.type	ty_find, @function
ty_find:
	subq	$8, %rsp
	movl	chk_n(%rip), %ecx
	testl	%ecx, %ecx
	jle	.Ltynone
	subl	$1, %ecx
.Ltylp:
	movslq	%ecx, %rax
	leaq	chk_nm(%rip), %rdx
	movq	(%rdx,%rax,8), %rsi
	testq	%rsi, %rsi
	je	.Ltynx
	pushq	%rdi
	pushq	%rcx
	call	qcmp
	popq	%rcx
	popq	%rdi
	testl	%eax, %eax
	je	.Ltyhit
.Ltynx:
	subl	$1, %ecx
	jns	.Ltylp
.Ltynone:
	addq	$8, %rsp
	movl	$-1, %eax
	ret
.Ltyhit:
	movslq	%ecx, %rax
	leaq	chk_ty(%rip), %rdx
	movl	(%rdx,%rax,4), %eax
	addq	$8, %rsp
	ret
	.size	ty_find, .-ty_find

	.type	ty_push, @function
ty_push:
	movl	chk_n(%rip), %eax
	cmpl	$127, %eax
	jg	.Ltyfull
	movslq	%eax, %rdx
	leaq	chk_nm(%rip), %rcx
	movq	%rdi, (%rcx,%rdx,8)
	leaq	chk_ty(%rip), %rcx
	movl	%esi, (%rcx,%rdx,4)
	addl	$1, %eax
	movl	%eax, chk_n(%rip)
.Ltyfull:
	ret
	.size	ty_push, .-ty_push

	.type	ty_set, @function
ty_set:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	ty_set_body
	ret
ty_set_body:
	pushq	%rbx
	pushq	%rbp
	movq	%rdi, %rbx
	movl	%esi, %ebp
	call	ty_find
	cmpl	$-1, %eax
	je	.Ltynew
	movl	chk_n(%rip), %ecx
	subl	$1, %ecx
.Ltys:
	movslq	%ecx, %rax
	leaq	chk_nm(%rip), %rdx
	movq	(%rdx,%rax,8), %rsi
	testq	%rsi, %rsi
	je	.Ltysn
	movq	%rbx, %rdi
	pushq	%rcx
	call	qcmp
	popq	%rcx
	testl	%eax, %eax
	je	.Ltysw
.Ltysn:
	subl	$1, %ecx
	jns	.Ltys
.Ltynew:
	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	ty_push
	popq	%rbp
	popq	%rbx
	ret
.Ltysw:
	movslq	%ecx, %rax
	leaq	chk_ty(%rip), %rdx
	movl	%ebp, (%rdx,%rax,4)
	popq	%rbp
	popq	%rbx
	ret
	.size	ty_set, .-ty_set

	.type	ty_ok, @function
ty_ok:
	movl	%edi, ty_got(%rip)
	movl	%esi, ty_want(%rip)
	cmpl	%esi, %edi
	je	.Ltyyes
	cmpl	$6, %edi
	je	.Ltyyes
	cmpl	$6, %esi
	je	.Ltyyes
	xorl	%eax, %eax
	ret
.Ltyyes:
	movl	$1, %eax
	ret
	.size	ty_ok, .-ty_ok

	.type	ty_bind_fn, @function
ty_bind_fn:
	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	32(%rbx), %ebp
	xorl	%ecx, %ecx
.Ltybf:
	cmpl	%ebp, %ecx
	jge	.Ltybd
	movq	24(%rbx), %rax
	movslq	%ecx, %rdx
	salq	$4, %rdx
	addq	%rdx, %rax
	movq	(%rax), %rdi
	movl	8(%rax), %esi
	movl	%ecx, (%rsp)
	call	ty_push
	movl	(%rsp), %ecx
	addl	$1, %ecx
	jmp	.Ltybf
.Ltybd:
	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
	ret
	.size	ty_bind_fn, .-ty_bind_fn

	.type	check_user_args, @function
check_user_args:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	40(%rbx), %r13d
	cmpl	%r13d, 32(%r12)
	jne	.Ltydie_n
	xorl	%r14d, %r14d
.Ltyarg:
	cmpl	%r13d, %r14d
	jge	.Ltyargd
	movq	32(%rbx), %rax
	movslq	%r14d, %rdx
	movq	(%rax,%rdx,8), %rax
	testq	%rax, %rax
	je	.Ltydie
	movl	4(%rax), %edi
	movq	24(%r12), %rax
	movslq	%r14d, %rdx
	salq	$4, %rdx
	movl	8(%rax,%rdx), %esi
	call	ty_ok
	testl	%eax, %eax
	je	.Ltydie
	addl	$1, %r14d
	jmp	.Ltyarg
.Ltyargd:
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ltydie:
	call	ty_die
.Ltydie_n:
	movq	%r12, %rdi
	movq	%rbx, %rsi
	call	ty_die_arity
	.size	check_user_args, .-check_user_args

	.type	rec_field_ty, @function
rec_field_ty:					/* rdi=field name → eax type, 6 = unknown */
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	xorl	%ebx, %ebx
	movl	$-1, %ebp
1:	cmpl	nrecs(%rip), %ebx
	jge	5f
	movslq	%ebx, %r13
	salq	$5, %r13
	addq	recs(%rip), %r13		/* name, fields, types, count */
	xorl	%r14d, %r14d
2:	cmpl	24(%r13), %r14d
	jge	4f
	movq	8(%r13), %rax
	movq	(%rax,%r14,8), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	3f
	movq	16(%r13), %rax
	movl	(%rax,%r14,4), %eax
	cmpl	$-1, %ebp
	je	6f
	cmpl	%eax, %ebp
	je	3f
	movl	$6, %ebp
	jmp	5f
6:	movl	%eax, %ebp
3:	incl	%r14d
	jmp	2b
4:	incl	%ebx
	jmp	1b
5:	movl	$6, %eax
	cmpl	$-1, %ebp
	cmovne	%ebp, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	rec_field_ty, .-rec_field_ty

	.type	check_expr, @function
check_expr:
.LFB62:
	.cfi_startproc
	movl	(%rdi), %ecx
	cmpl	$8, %ecx
	ja	.L336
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
	.long	.L341-.L214
	.text
	.p2align 4,,10
	.p2align 3
.L217:
	movq	48(%rdi), %rdi
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	call	check_expr
.L341:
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
	movl	%ecx, 12(%rsp)
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call	call_check			/* text.S: is there such a function, with so many arguments, and may we call it */
	movl	12(%rsp), %ecx
	movq	24(%rbx), %rax
	leaq	.LC17(%rip), %rsi
	movl	%ecx, (%rsp)
	movq	%rax, %rdi
	movq	%rax, %r14
	call	qcmp
	testl	%eax, %eax
	jne	.L234
	testq	%rbp, %rbp
	je	.L235
	cmpb	$0, 40(%rbp)
	je	.L236
.L235:
	xorl	%ecx, %ecx
.L343:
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
	cmpl	$4, %r14d
	je	.L252
	cmpl	$6, %r14d
	jne	.L231
.L252:
	cmpl	$1, %eax
	je	.L233b
	cmpl	$4, %eax
	je	.L233b
	cmpl	$6, %eax
	jne	.L231
.L233b:
	cmpl	$1, %r14d
	jne	.L233f
	cmpl	$4, %eax
	je	.L231
.L233f:
	cmpl	$4, %r14d
	jne	.L233
	cmpl	$1, %eax
	je	.L231
	jmp	.L233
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
	movq	16(%rbx), %rdi
	call	ty_find
	cmpl	$-1, %eax
	jne	.L220g
	movl	$6, %eax
.L220g:
	movl	%eax, 4(%rbx)
	movl	%eax, %ecx
	jmp	.L211
.L212:
	movl	$6, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L233:
	.cfi_offset 14, -16
	movl	$1, %ecx
	cmpl	$4, %r14d
	je	.L233r
	cmpl	$4, %eax
	jne	.L233s
.L233r:
	movl	$4, %ecx
.L233s:
	movl	%ecx, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L234:
	.cfi_restore_state
	leaq	.LC18(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L342
	leaq	.LC19(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L342
	leaq	.LC21(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L242
	leaq	.LC22(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L242
	leaq	.LC23(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L242
	leaq	.LC25(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lchk_xc
	testq	%rbp, %rbp
	je	.L244
	cmpb	$0, 42(%rbp)
	je	.L344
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
.L342:
	.cfi_restore_state
	testq	%rbp, %rbp
	je	.L239
	cmpb	$0, 40(%rbp)
	je	.L236
.L239:
	movl	$2, %ecx
	jmp	.L343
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
.Lchk_xc:
	leaq	.LCxc_gs(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lchk_xc_need
	leaq	.LCxc_as(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lchk_xc_need
	leaq	.LCxc_fa(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L245
.Lchk_xc_need:
	testq	%rbp, %rbp
	je	.L244
	cmpb	$0, 43(%rbp)
	jne	.L244
	leaq	.LCe301(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L245:
	leaq	.LC27(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC28(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC29(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC30(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC31(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC32(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC33(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC34(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L249u
	leaq	.LC35(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L233
	leaq	.LC36(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L233
	leaq	.LC37(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L233
	leaq	.LC38(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC39(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC40(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC41(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC42(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L246
	leaq	.LC43(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L246
	leaq	.LC44(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L340
	leaq	.LC45(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	movl	(%rsp), %ecx
	testl	%eax, %eax
	je	.L345
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L249
	movq	24(%rbx), %rdi
	call	find_fn
	movq	%rax, (%rsp)
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	check_user_args
	movq	(%rsp), %rax
	movl	36(%rax), %ecx
	jmp	.L343
.L344:
	leaq	.LC26(%rip), %rdi
	call	die
.L249:
	movq	%r14, %rdi
	movq	%rbp, %rsi
	call	kit_check_call
	testl	%eax, %eax
	jne	.L249k
	leaq	.LClen(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L249u
	movl	$1, %eax
.L249k:
	movl	%eax, 4(%rbx)
	movl	%eax, %ecx
	movq	32(%rsp), %r14
	jmp	.L211
.L249u:
	movl	$6, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L212
.L345:
	.cfi_restore_state
	movl	$3, 4(%rbx)
	movq	32(%rsp), %r14
	.cfi_remember_state
	.cfi_restore 14
	jmp	.L211
.L340:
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
.L336:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 14
	cmpl	$9, %ecx
	jne	.L336u
	movl	$4, 4(%rdi)
	movl	$4, %eax
	ret
.L336u:
	cmpl	$11, %ecx
	jne	.L336x
	pushq	%rdi
	movq	16(%rdi), %rdi
	call	rec_field_ty
	popq	%rdi
	movl	%eax, 4(%rdi)
	ret
.L336x:
	movl	$6, 4(%rdi)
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
	jle	.L378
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
	subq	$24, %rsp
	.cfi_def_cfa_offset 64
	movl	chk_n(%rip), %eax
	movl	%eax, 8(%rsp)
.L356:
	movl	4(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	cmpl	$8, (%rbx)
	jb	1f
	cmpl	$0, chk_loops(%rip)
	je	.Lck_noloop
1:	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L348
	movq	%r12, %rsi
	call	check_expr
.L348:
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	.Ltybind
	cmpl	$2, %eax
	je	.Ltybind
	cmpl	$3, %eax
	jne	.L348b
	testq	%r12, %r12
	je	.L348b
	movq	16(%rbx), %rax
	testq	%rax, %rax
	je	.L348b
	movl	4(%rax), %edi
	movl	36(%r12), %esi
	call	ty_ok
	testl	%eax, %eax
	jne	.L348b
	call	ty_die
.Ltybind:
	movq	8(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L348b
	movq	16(%rbx), %rax
	movl	$6, %esi
	testq	%rax, %rax
	je	.Ltybp
	movl	4(%rax), %esi
.Ltybp:
	call	ty_set
.L348b:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L349
	movq	%r12, %rsi
	call	check_expr
.L349:
	movl	chk_n(%rip), %eax
	movl	%eax, 12(%rsp)
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L350
	movq	%r12, %rsi
	call	check_expr
	/* loop variable: Int over range(), element type over a list literal */
	movq	112(%rbx), %rax
	testq	%rax, %rax
	je	.L350
	movq	120(%rbx), %rax
	movl	$6, %esi
	cmpl	$7, (%rax)
	je	.Lforty_list
	cmpl	$3, (%rax)
	jne	.Lforty_go
	movq	24(%rax), %rdi
	leaq	.LCrange(%rip), %rsi
	call	qcmp
	movl	$6, %esi
	testl	%eax, %eax
	jne	.Lforty_go
	movl	$1, %esi
	jmp	.Lforty_go
.Lforty_list:
	cmpl	$0, 80(%rax)
	jle	.Lforty_go
	movl	80(%rax), %ecx
	movq	72(%rax), %rax
	movq	(%rax), %rdx
	movl	4(%rdx), %esi
.Lforty_all:
	decl	%ecx
	js	.Lforty_go
	movslq	%ecx, %rdx
	movq	(%rax,%rdx,8), %rdx
	cmpl	4(%rdx), %esi
	je	.Lforty_all
	movl	$6, %esi			/* mixed */
.Lforty_go:
	movq	112(%rbx), %rdi
	call	ty_push
.L350:
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L351
	movl	40(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L351:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L352
	movl	56(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L352:
	movq	64(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L353
	movl	72(%rbx), %esi
	movq	%r12, %rdx
	incl	chk_loops(%rip)
	call	check_stmts
	decl	chk_loops(%rip)
.L353:
	movl	12(%rsp), %eax
	movl	%eax, chk_n(%rip)
	movl	104(%rbx), %eax
	testl	%eax, %eax
	jle	.L354
	xorl	%ebp, %ebp
.L355:
	movq	96(%rbx), %rax
	movq	%r12, %rdx
	movl	(%rax,%rbp,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	addq	$1, %rbp
	call	check_stmts
	cmpl	%ebp, 104(%rbx)
	jg	.L355
.L354:
	subq	$-128, %rbx
	cmpq	%r13, %rbx
	jne	.L356
	movl	8(%rsp), %eax
	movl	%eax, chk_n(%rip)
	addq	$24, %rsp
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
.L378:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	ret
	.cfi_endproc
.LFE63:
	.size	check_stmts, .-check_stmts
	.p2align 4
	.globl	match_id
	.type	match_id, @function
match_id:
.LFB39:
	.cfi_startproc
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	toks(%rip), %rax
	cmpl	$1, (%rax)
	je	.L382
.L389:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L382:
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	.L389
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	movq	%rdi, %rsi
	movq	%rax, %rdi
	movl	%edx, 12(%rsp)
	call	qcmp
	testl	%eax, %eax
	je	.L392
	xorl	%eax, %eax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L392:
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
.LC46:
	.string	"lyn_f_%u_%s"
	.text
	.p2align 4
	.globl	aot_sym
	.type	aot_sym, @function
aot_sym:
aot_sym.constprop.0:
.LFB116:
	.cfi_startproc
	/* rdi=buf rsi=fn* → "lyn_f_<idx>_<name>" (idx unique across imports) */
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	pushq	%r12
	.cfi_def_cfa_offset 24
	.cfi_offset 12, -24
	subq	$8, %rsp			/* keep %rsp 16-byte aligned for snprintf (SysV) */
	.cfi_def_cfa_offset 32
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%r12, %rax
	subq	fns(%rip), %rax
	xorl	%edx, %edx
	movq	$96, %rcx
	divq	%rcx				/* idx → rax */
	movq	%rax, %rcx			/* %u */
	movq	8(%r12), %r8			/* %s name */
	movq	%rbx, %rdi
	movl	$128, %esi
	leaq	.LC46(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L393
	.p2align 4
	.p2align 3
.L396:
	movl	%eax, %edx
	andl	$-33, %edx
	subl	$65, %edx
	cmpb	$25, %dl
	jbe	.L395
	cmpb	$95, %al
	je	.L395
	subl	$48, %eax
	cmpb	$9, %al
	jbe	.L395
	movb	$95, (%rbx)
	.p2align 4
	.p2align 3
.L395:
	movzbl	1(%rbx), %eax
	addq	$1, %rbx
	testb	%al, %al
	jne	.L396
.L393:
	addq	$8, %rsp
	.cfi_def_cfa_offset 24
	popq	%r12
	.cfi_def_cfa_offset 16
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE116:
	.size	aot_sym.constprop.0, .-aot_sym.constprop.0
	.section	.rodata.str1.1
.LC47:
	.string	"setne"
.LC48:
	.string	"setl"
.LC49:
	.string	"setg"
.LC50:
	.string	"setle"
.LC51:
	.string	"setge"
.LC52:
	.string	"sete"
.LC53:
	.string	"unsupported expr"
.LCaot_fsetup:
	.string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n"
.LCaot_fadd:
	.string	"  call lyn_aot_fadd\n"
.LCaot_fsub:
	.string	"  call lyn_aot_fsub\n"
.LCaot_fmul:
	.string	"  call lyn_aot_fmul\n"
.LCaot_fdiv:
	.string	"  call lyn_aot_fdiv\n"
.LCaot_fdone:
	.string	""
.LCaot_fsetup_rbx:
	.string	"  movq %%rax, %%rsi\n  movq %%rbx, %%rdi\n"
.LCaot_fsetup_mem:
	.string	"  movq %%rax, %%rdi\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n"
.LCaot_boxf:
	.string	"  movq %%rax, %%rdi\n  call lyn_aot_box_float\n"
.LC54:
	.string	"  movq $%lld, %%rax\n"
.LC55:
	.string	"too many strings"
.LC56:
	.string	"  leaq .LS%d(%%rip), %%rax\n"
.LC57:
	.string	"  movq -%d(%%rbp), %%rax\n"
.LC57rbx:
	.string	"  movq %%rbx, %%rax\n"
/* Temporaries are pushed as 16 bytes (pad + value) and every pop template drops the
 * pad: %rsp is then 16-byte aligned at any call, however deep the nesting. */
.LC58:
	.string	"  leaq -8(%%rsp), %%rsp\n  pushq %%rax\n"
	.section	.rodata.str1.8
	.align 8
.LC59:
	.string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n"
.LC59id:
	.string	"  movq %%rax, %%rsi\n  movq -%d(%%rbp), %%rdi\n"
.LC59idrbx:
	.string	"  movq %%rax, %%rsi\n  movq %%rbx, %%rdi\n"
.LC59arg1:
	.string	"  movq %%rax, %%rdi\n"
.LC82rbx:
	.string	"  pushq %%rbp\n  movq %%rsp, %%rbp\n  pushq %%rbx\n  subq $8, %%rsp\n  andq $-16, %%rsp\n  movq %%rdi, %%rbx\n"
.LC73rbx:
	.string	"  movq -8(%%rbp), %%rbx\n  leave\n  ret\n"
.LC72rbx:
	.string	"  movq %%rax, %%rbx\n"
.LC64icrbx:
	.string	"  cmpq $%lld, %%rbx\n"
.LC71tco_rbx:
	.string	"  movq %%rdi, %%rbx\n  jmp .L%d\n"
	.section	.rodata.str1.1
/* Hot Int + - * : inline (same ops as lyn_kernel_i64_*), no call overhead.
 * Checked: signed overflow jumps to lyn_aot_ovf (E513), same as eval (#553).
 * wrapping_* builtins still call the kernels. Lengths must match fwrite edx.
 */
.LC60:
	.string	"  addq %rsi, %rdi\n  lyntrap jo, lyn_aot_ovf\n  movq %rdi, %rax\n"
.LC60_end:
.LC61:
	.string	"  subq %rsi, %rdi\n  lyntrap jo, lyn_aot_ovf\n  movq %rdi, %rax\n"
.LC61_end:
.LC61lea:
	.string	"  movq %%rbx, %%rax\n  subq $1, %%rax\n  lyntrap jo, lyn_aot_ovf\n"
.LC62:
	.string	"  imulq %rsi, %rdi\n  lyntrap jo, lyn_aot_ovf\n  movq %rdi, %rax\n"
.LC62_end:
.LC62rbx:
	.string	"  imulq %%rbx, %%rax\n  lyntrap jo, lyn_aot_ovf\n"
.LC74jg:
	.string	"  jg .L%d\n"
.LC74jle:
	.string	"  jle .L%d\n"
.LC74jne:
	.string	"  jne .L%d\n"
.LC74jl:
	.string	"  jl .L%d\n"
.LC74jge:
	.string	"  jge .L%d\n"
.LC74je:
	.string	"  je .L%d\n"
	.section	.rodata.str1.8
	.align 8
.LC63:
	.string	"  movq %%rdi, %%rax\n  testq %%rsi, %%rsi\n  lyntrap jz, lyn_aot_div0\n  cmpq $-1, %%rsi\n  je 77f\n  cqto\n  idivq %%rsi\n  jmp 78f\n77:\n  negq %%rax\n  lyntrap jo, lyn_aot_ovf\n78:\n"
	.align 8
.LC64:
	.string	"  movq %%rax, %%rcx\n  popq %%rax\n  leaq 8(%%rsp), %%rsp\n  cmpq %%rcx, %%rax\n"
.LC64f:
	.string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_fcmp\n  cmpq $0, %%rax\n"
.LC64streq:
	.string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_val_eq\n  cmpq $1, %%rax\n"
.LC64ic:
	.string	"  cmpq $%lld, -%d(%%rbp)\n"
	.align 8
.LC65:
	.string	"  %s %%al\n  movzbq %%al, %%rax\n"
	.align 8
.LC66:
	.string	"  movq %%rax, %%rdi\n  call puts@PLT\n"
	.align 8
.LC67:
	.string	"  movq %%rax, %%rdi\n  call lyn_aot_print_val\n"
.LC67i:
	.string	"  movq %%rax, %%rdi\n  call lyn_aot_print_int\n"
.LC67b:
	.string	"  movq %%rax, %%rdi\n  call lyn_aot_print_bool\n"
.LC67f:
	.string	"  movq %%rax, %%rdi\n  call lyn_aot_print_float\n"
	.section	.rodata.str1.1
.LC68:
	.string	"arity mismatch"
.LC69:
	.string	"user fn with more than 48 args"
.LC70:
	.string	"  popq %%%s\n  leaq 8(%%rsp), %%rsp\n"
.LC71:
	.string	"  call %s\n"
.LC71jmp:
	.string	"  jmp .L%d\n"
.LC71slot:
	.string	"  movq %%%s, -%d(%%rbp)\n"
	.text
	.p2align 4
	.bss
	.globl	aot_float
	.align 4
aot_float:
	.long	0
	.globl	aot_fn_float
	.align 4
aot_fn_float:
	.long	0
	.globl	aot_str
	.align 4
aot_str:
	.long	0
	.globl	aot_tail_pos
	.align 4
aot_tail_pos:
	.long	0
	.globl	aot_tail_lbl
	.align 4
aot_tail_lbl:
	.long	0
	.globl	aot_cur_fn
	.align 8
aot_cur_fn:
	.quad	0
	.globl	aot_param_rbx
	.align 4
aot_param_rbx:
	.long	0
	.globl	aot_fuel_off
	.align 4
aot_fuel_off:
	.long	0
	.globl	aot_cmp_op
	.align 4
aot_cmp_op:
	.long	0
	.globl	aot_cmp_only
	.align 4
aot_cmp_only:
	.long	0

	.text
	.globl	aot_expr
	.type	aot_expr, @function
aot_expr:
.LFB100:
	.cfi_startproc
	subq	$184, %rsp
	.cfi_def_cfa_offset 192
	movq	%fs:40, %rax
	movq	%rax, 136(%rsp)
	xorl	%eax, %eax
	# kind 9 Float · 10 record lit · 11 field get · 12 closure · 13 apply · 15 try
	cmpl	$9, (%rdi)
	je	.Laot_f9
	cmpl	$10, (%rdi)
	je	.Laot_rec
	cmpl	$11, (%rdi)
	je	.Laot_field
	cmpl	$13, (%rdi)
	je	.Laot_apply
	cmpl	$15, (%rdi)
	je	.Laot_try
	cmpl	$12, (%rdi)
	je	.Laot_clos
	cmpl	$8, (%rdi)
	ja	.L409
	movl	$0, aot_float(%rip)
	movl	(%rdi), %eax
	leaq	.L411(%rip), %rdx
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	%rdi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
/* kind 13 apply: None[I]() / fn(args) / clos(args) / recv.meth() */
.Laot_apply:
	movq	48(%rdi), %rax
	testq	%rax, %rax
	je	.L409
	cmpl	$11, (%rax)
	je	.Laot_meth
	cmpl	$2, (%rax)
	jne	.Laot_apply_c
	movq	16(%rax), %rcx
	movq	%rcx, 24(%rdi)
	movl	$3, (%rdi)
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	aot_expr
.Laot_meth:
	/* recv.meth() → Type.meth(recv) — 0 extra args (corpus Shape.tag / Point.sum) */
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	%rbx, 144(%rsp)
	movq	%r15, 176(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 15, -16
	movq	%rdi, %rbp
	cmpl	$0, 40(%rbp)
	jne	.L409
	movq	48(%rbp), %rax		/* field expr */
	movq	16(%rax), %rdi		/* method short name */
	call	find_method
	testq	%rax, %rax
	je	.L409
	movq	%rax, %r15
	cmpl	$1, 32(%r15)
	jne	.L409
	movq	48(%rbp), %rax
	movq	48(%rax), %rdi		/* receiver */
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC59arg1(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	%r15, %rsi
	movq	%rsp, %rdi
	call	aot_sym.constprop.0
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	movq	%rsp, %rdx
	leaq	.LC71(%rip), %rsi
	call	fprintf@PLT
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L473
	movq	144(%rsp), %rbx
	movq	152(%rsp), %rbp
	movq	176(%rsp), %r15
	addq	$184, %rsp
	ret
.Laot_apply_c:
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	%rbx, 144(%rsp)
	movq	%r12, 160(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	movq	%rdi, %rbp
	movl	40(%rbp), %r12d
	cmpl	$2, %r12d
	jg	.L409
	testl	%r12d, %r12d
	jle	.L409
	cmpl	$2, %r12d
	je	.Laot_ap2
	movq	32(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	48(%rbp), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LCaot_apply1(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Laot_apd
.Laot_ap2:
	movq	32(%rbp), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	48(%rbp), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LCaot_apply2(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Laot_apd:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L473
	movq	144(%rsp), %rbx
	movq	152(%rsp), %rbp
	movq	160(%rsp), %r12
	addq	$184, %rsp
	ret
/* kind 15 try (?): Err → leave/ret; else payload */
.Laot_try:
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	48(%rdi), %rdi
	testq	%rdi, %rdi
	je	.L409
	call	aot_expr
	movl	aot_lbl(%rip), %edx
	leal	1(%edx), %eax
	movl	%eax, aot_lbl(%rip)
	movq	AF(%rip), %rdi
	leaq	.LCaot_try(%rip), %rsi
	movl	%edx, %ecx
	/* %edx and %ecx both = L_ok label */
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	152(%rsp), %rbp
	.cfi_restore 6
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	ret
/* kind 12 closure |params|(body) — hoist fn; optional 1 capture via free local */
.Laot_clos:
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	%rbx, 144(%rsp)
	movq	%r12, 160(%rsp)
	movq	%r14, 168(%rsp)
	movq	%r15, 176(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	%rdi, %rbp
	movl	8(%rbp), %r12d		/* nparams */
	cmpl	$2, %r12d
	jg	.L409
	movq	48(%rbp), %r14		/* body expr */
	testq	%r14, %r14
	je	.L409
	movl	aot_lbl(%rip), %r15d
	leal	2(%r15), %eax
	movl	%eax, aot_lbl(%rip)
	/* jmp after ; .LclosID: */
	movq	AF(%rip), %rdi
	leaq	.LCaot_clos_jmp(%rip), %rsi
	leal	1(%r15), %edx
	movl	%r15d, %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	/* body: params in rdi(/rsi); if capture, env in ... handled by call_clos */
	/* For 1-param body: bind param name as temp — emit body with aot_param_rbx style */
	/* save/restore aot_param and locals is heavy; require body uses only param regs:
	 * rewrite: move rdi→ known; call aot_expr on body with param as local 0 */
	cmpl	$1, %r12d
	jne	.Laot_clos2
	/* 1 param: install as local name temporarily via aot_param_rbx path —
	 * emit: movq %rdi,%rax / body expecting param load — use direct:
	 * for (x+1) style, evaluate body after aliasing */
	movq	16(%rbp), %rax
	movq	(%rax), %rdi		/* param name */
	/* emit body with aot_expr — param loads need local slot; set up fake:
	 * force body to see param as %rdi by making aot_loc return -1 sentinel — skip.
	 * Instead: only support bodies that are binops on param+lit or param+local */
	movq	%r14, %rdi
	call	aot_clos_body1
	testl	%eax, %eax
	je	.L409
	jmp	.Laot_clos_fin
.Laot_clos2:
	cmpl	$2, %r12d
	jne	.L409
	movq	%r14, %rdi
	call	aot_clos_body2
	testl	%eax, %eax
	je	.L409
.Laot_clos_fin:
	movq	AF(%rip), %rdi
	leaq	.LCaot_clos_end(%rip), %rsi
	leal	1(%r15), %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	/* mk_clos — if body needed capture, aot_clos_cap set */
	cmpl	$0, aot_clos_cap(%rip)
	je	.Laot_clos_ncap
	movq	aot_clos_cap(%rip), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LCaot_clos1(%rip), %rsi
	movl	%r15d, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Laot_clos_done
.Laot_clos_ncap:
	movq	AF(%rip), %rdi
	leaq	.LCaot_clos0(%rip), %rsi
	movl	%r15d, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
.Laot_clos_done:
	movq	$0, aot_clos_cap(%rip)
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L473
	movq	144(%rsp), %rbx
	movq	152(%rsp), %rbp
	movq	160(%rsp), %r12
	movq	176(%rsp), %r15
	addq	$184, %rsp
	ret
.Laot_f9:
	movl	$1, aot_float(%rip)
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	8(%rdi), %rdx
	leaq	.LC54(%rip), %rsi
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	call	fprintf@PLT
	/* box if dual_mode (float bits must not look like dual*) */
	movq	AF(%rip), %rdi
	leaq	.LCaot_boxf(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	152(%rsp), %rbp
	.cfi_restore 6
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	ret
/* kind 10 record lit — int field values; heap [n][name*][val]… */
.Laot_rec:
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	%rbx, 144(%rsp)
	movq	%r12, 160(%rsp)
	movq	%r14, 168(%rsp)
	movq	%r15, 176(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	%rdi, %rbp
	movl	40(%rbp), %r12d
	cmpl	$32, %r12d
	jg	.L409
	testl	%r12d, %r12d
	js	.L409
	movq	24(%rbp), %r14		/* names */
	movq	32(%rbp), %r13		/* vals */
	/* bytes = 8 + n*16 */
	movslq	%r12d, %rax
	salq	$4, %rax
	addq	$8, %rax
	movq	AF(%rip), %rdi
	leaq	.LCaot_rec_alloc(%rip), %rsi
	movq	%rax, %rdx
	movslq	%r12d, %rcx
	xorl	%eax, %eax
	call	fprintf@PLT
	xorl	%r15d, %r15d
.Laot_rec_loop:
	cmpl	%r12d, %r15d
	jge	.Laot_rec_done
	/* intern name → .LS idx in edx via temp string expr path */
	movslq	%r15d, %rax
	movq	(%r14,%rax,8), %rsi	/* name cstr */
	/* push name into AOT_STRS */
	movl	AOT_NS(%rip), %ecx
	cmpl	$256, %ecx
	jge	.L409
	movslq	%ecx, %rax
	leaq	AOT_STRS(%rip), %rdi
	movq	%rsi, (%rdi,%rax,8)
	leal	1(%ecx), %edx
	movl	%edx, AOT_NS(%rip)
	/* movq name lea + val — offset 8+i*16 name, 16+i*16 val */
	movq	AF(%rip), %rdi
	leaq	.LCaot_rec_name(%rip), %rsi
	movl	%ecx, %edx		/* .LS index */
	movslq	%r15d, %rax
	salq	$4, %rax
	addq	$8, %rax		/* name slot offset */
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	fprintf@PLT
	movslq	%r15d, %rax
	movq	(%r13,%rax,8), %rdi	/* val expr */
	testq	%rdi, %rdi
	je	.L409
	cmpl	$0, (%rdi)
	jne	.Laot_rec_vx
	/* int lit fast path */
	movq	8(%rdi), %rdx
	movslq	%r15d, %rax
	salq	$4, %rax
	addq	$16, %rax
	movq	AF(%rip), %rdi
	leaq	.LCaot_rec_val(%rip), %rsi
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%r15d
	jmp	.Laot_rec_loop
.Laot_rec_vx:
	/* general expr: push rec, eval val, store */
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movslq	%r15d, %rax
	movq	(%r13,%rax,8), %rdi
	call	aot_expr
	movslq	%r15d, %rax
	salq	$4, %rax
	addq	$16, %rax
	movq	AF(%rip), %rdi
	leaq	.LCaot_rec_valx(%rip), %rsi
	movq	%rax, %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%r15d
	jmp	.Laot_rec_loop
.Laot_rec_done:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L473
	movq	144(%rsp), %rbx
	movq	152(%rsp), %rbp
	movq	160(%rsp), %r12
	movq	176(%rsp), %r15
	addq	$184, %rsp
	ret
/* kind 11 field get */
.Laot_field:
	movq	%rbp, 152(%rsp)
	.cfi_offset 6, -40
	movq	%rbx, 144(%rsp)
	movq	%r12, 160(%rsp)
	movq	%r14, 168(%rsp)
	movq	%r15, 176(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	%rdi, %rbp
	movq	48(%rbp), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	/* intern field name */
	movq	16(%rbp), %rsi
	movl	AOT_NS(%rip), %ecx
	cmpl	$256, %ecx
	jge	.L409
	movslq	%ecx, %rax
	leaq	AOT_STRS(%rip), %rdi
	movq	%rsi, (%rdi,%rax,8)
	leal	1(%ecx), %edx
	movl	%edx, AOT_NS(%rip)
	movq	AF(%rip), %rdi
	leaq	.LCaot_field_get(%rip), %rsi
	movl	%ecx, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L473
	movq	144(%rsp), %rbx
	movq	152(%rsp), %rbp
	movq	160(%rsp), %r12
	movq	176(%rsp), %r15
	addq	$184, %rsp
	ret
	.section	.rodata
.LCaot_rec_alloc:
	.string	"  movq $%lld, %%rdi\n  call lyn_aot_malloc@PLT\n  testq %%rax, %%rax\n  jz 1f\n  movq $%lld, (%%rax)\n"
.LCaot_rec_name:
	.string	"  leaq .LS%d(%%rip), %%rcx\n  movq %%rcx, %lld(%%rax)\n"
.LCaot_rec_val:
	.string	"  movq $%lld, %lld(%%rax)\n"
.LCaot_rec_valx:
	.string	"  popq %%rdx\n  leaq 8(%%rsp), %%rsp\n  movq %%rax, %lld(%%rdx)\n  movq %%rdx, %%rax\n"
.LCaot_field_get:
	.string	"  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  leaq .LS%d(%%rip), %%rsi\n  call lyn_aot_field_get\n"
.LCaot_try:
	.string	"  cmpq $3, (%%rax)\n  jne .L%d\n  leave\n  ret\n.L%d:\n  movq 8(%%rax), %%rax\n"
.LCaot_clos_jmp:
	.string	"  jmp .L%d\n.Lclos%d:\n"
.LCaot_clos_end:
	.string	"  ret\n.L%d:\n"
.LCaot_clos0:
	.string	"  leaq .Lclos%d(%%rip), %%rdi\n  xorl %%esi, %%esi\n  call lyn_aot_mk_clos\n"
.LCaot_clos1:
	.string	"  movq %%rax, %%rsi\n  leaq .Lclos%d(%%rip), %%rdi\n  call lyn_aot_mk_clos\n"
.LCaot_apply1:
	.string	"  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  movq %%rax, %%rdi\n  call lyn_aot_call_clos1\n"
.LCaot_apply2:
	.string	"  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdx\n  leaq 8(%%rsp), %%rsp\n  movq %%rax, %%rdi\n  call lyn_aot_call_clos2\n"
	.align 4
	.align 4
.L411:
	.long	.L410-.L411
	.long	.L416-.L411
	.long	.L415-.L411
	.long	.L414-.L411
	.long	.L413-.L411
	.long	.L412-.L411
	.long	.L465-.L411
	.long	.Laot_list-.L411
	.long	.L410-.L411
.LCaot_list_alloc:
	.string	"  movq $%lld, %%rdi\n  call lyn_aot_malloc@PLT\n  testq %%rax, %%rax\n  jz 1f\n  movq $%lld, (%%rax)\n"
.LCaot_list_store:
	.string	"  movabsq $%lld, %%rcx\n  movq %%rcx, %lld(%%rax)\n"
.LCaot_list_done:
	.string	"1:\n"
	.text
	.p2align 4,,10
	.p2align 3
.L410:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	8(%rdi), %rdx
	leaq	.LC54(%rip), %rsi
.L468:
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
/* kind 7 list lit — int elems only; heap [n][e0..] */
.Laot_list:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	movq	%rbx, 144(%rsp)
	movq	%r12, 160(%rsp)
	movq	%r14, 168(%rsp)
	movq	%r15, 176(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	80(%rbp), %r12d
	cmpl	$64, %r12d
	jg	.L409
	testl	%r12d, %r12d
	js	.L409
	movq	72(%rbp), %r13
	testl	%r12d, %r12d
	je	.Laot_list_empty
	testq	%r13, %r13
	je	.L409
	xorl	%r15d, %r15d
.Laot_list_chk:
	cmpl	%r12d, %r15d
	jge	.Laot_list_ok
	movslq	%r15d, %rax
	movq	(%r13,%rax,8), %rdx
	testq	%rdx, %rdx
	je	.L409
	/* int lit (0) or float lit (9) — store raw 8-byte payload */
	cmpl	$0, (%rdx)
	je	.Laot_list_cel
	cmpl	$9, (%rdx)
	jne	.L409
.Laot_list_cel:
	incl	%r15d
	jmp	.Laot_list_chk
.Laot_list_empty:
	xorl	%r13d, %r13d
.Laot_list_ok:
	/* bytes = (n+1)*8 */
	movslq	%r12d, %rdx
	leaq	8(,%rdx,8), %rdx
	movq	AF(%rip), %rdi
	leaq	.LCaot_list_alloc(%rip), %rsi
	/* %lld bytes, %lld n */
	movslq	%r12d, %rcx
	xorl	%eax, %eax
	call	fprintf@PLT
	testl	%r12d, %r12d
	jle	.Laot_list_fin
	xorl	%r15d, %r15d
.Laot_list_em:
	cmpl	%r12d, %r15d
	jge	.Laot_list_fin
	movslq	%r15d, %rax
	movq	(%r13,%rax,8), %rdx
	movq	8(%rdx), %rdx		/* int value */
	/* offset = 8*(i+1) */
	leal	1(%r15), %ecx
	movslq	%ecx, %rcx
	shlq	$3, %rcx
	movq	AF(%rip), %rdi
	leaq	.LCaot_list_store(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%r15d
	jmp	.Laot_list_em
.Laot_list_fin:
	movq	AF(%rip), %rdi
	leaq	.LCaot_list_done(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L473
	movq	144(%rsp), %rbx
	movq	152(%rsp), %rbp
	movq	160(%rsp), %r12
	movq	176(%rsp), %r15
	addq	$184, %rsp
	ret
.L465:
	.cfi_restore_state
	movq	152(%rsp), %rbp
	.cfi_restore 6
.L409:
	movq	%rbx, 144(%rsp)
	leaq	.LC53(%rip), %rdi
	movq	%rbp, 152(%rsp)
	movq	%r12, 160(%rsp)
	movq	%r15, 176(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 15, -16
.L417:
	movq	%r14, 168(%rsp)
	.cfi_offset 14, -24
	call	aot_e400
	.p2align 4,,10
	.p2align 3
.L412:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movl	$0, aot_tail_pos(%rip)
	/* local ? const → cmpq $lit, %rbx / -slot (tight fact/down headers) */
	movq	48(%rdi), %rax
	movq	56(%rbp), %rcx
	cmpl	$2, (%rax)
	jne	.L412_push
	cmpl	$0, (%rcx)
	jne	.L412_push
	movq	8(%rcx), %rdx
	movq	%rdx, 112(%rsp)
	movq	16(%rax), %rdi
	call	aot_need
	cmpl	$0, aot_param_rbx(%rip)
	je	.L412icmem
	testl	%eax, %eax
	jne	.L412icmem
	movq	112(%rsp), %rdx
	movq	AF(%rip), %rdi
	leaq	.LC64icrbx(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L412_set
.L412icmem:
	leal	8(,%rax,8), %ecx
	movq	112(%rsp), %rdx
	movq	AF(%rip), %rdi
	leaq	.LC64ic(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L412_set
.L412_push:
	movq	48(%rbp), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	56(%rbp), %rdi
	call	aot_expr
	/* #538: AOT values are untyped words: < > <= >= on strings would compare pointers.
	   Leave string ordering to the evaluator (soft AOT gap). */
	movzbl	64(%rbp), %eax
	cmpb	$61, %al
	je	.L412_ordok
	cmpb	$33, %al
	je	.L412_ordok
	movq	48(%rbp), %rax
	cmpl	$2, 4(%rax)
	je	.L412_strord
	movq	56(%rbp), %rax
	cmpl	$2, 4(%rax)
	jne	.L412_ordok
.L412_strord:
	leaq	.LCstrord(%rip), %rdi
	call	aot_e400
.L412_ordok:
	/* Float operands compare as numbers, Int/Bool as words; only the rest needs
	 * lyn_aot_val_eq (strcmp when both are C-strings). */
	movq	48(%rbp), %rax
	movl	4(%rax), %ecx
	movq	56(%rbp), %rax
	movl	4(%rax), %edx
	cmpl	$4, %ecx
	je	.L412_fcmp
	cmpl	$4, %edx
	je	.L412_fcmp
	movl	aot_float(%rip), %eax
	orl	aot_fn_float(%rip), %eax
	jnz	.L412_untyped
	cmpl	$1, %ecx
	je	.L412_li
	cmpl	$3, %ecx
	jne	.L412_untyped
.L412_li:
	cmpl	$1, %edx
	je	.L412_icmp
	cmpl	$3, %edx
	je	.L412_icmp
.L412_untyped:
	movzbl	64(%rbp), %eax
	cmpb	$61, %al
	je	.L412_streq
	cmpb	$33, %al
	je	.L412_streq
	/* float/dual fn: compare primals (not dual* ptr bits) */
	movl	aot_float(%rip), %eax
	orl	aot_fn_float(%rip), %eax
	testl	%eax, %eax
	jz	.L412_icmp
.L412_fcmp:
	movq	AF(%rip), %rdi
	leaq	.LC64f(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L412_set
.L412_icmp:
	movq	AF(%rip), %rdi
	leaq	.LC64(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L412_set
.L412_streq:
	movq	AF(%rip), %rdi
	leaq	.LC64streq(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.L412_set:
	movzbl	64(%rbp), %eax
	movzbl	%al, %edx
	movl	%edx, aot_cmp_op(%rip)
	cmpb	$62, %al
	je	.L449
	jg	.L433
	leaq	.LC47(%rip), %rdx
	cmpb	$33, %al
	je	.L432
	cmpb	$60, %al
	leaq	.LC52(%rip), %rdx
	leaq	.LC48(%rip), %rax
	cmove	%rax, %rdx
.L432:
	cmpl	$0, aot_cmp_only(%rip)
	je	.L432set
	/* if-cond: leave flags live; no setcc */
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	152(%rsp), %rbp
	addq	$184, %rsp
	ret
.L432set:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	leaq	.LC65(%rip), %rsi
	jmp	.L468
	.p2align 4,,10
	.p2align 3
.L416:
	movl	AOT_NS(%rip), %eax
	movq	%r14, 168(%rsp)
	leaq	AOT_STRS(%rip), %rbp
	movq	%r15, 176(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	16(%rdi), %r14
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L419
	movq	%rbx, 144(%rsp)
	leaq	AOT_STRS(%rip), %rbp
	.cfi_offset 3, -48
	xorl	%ebx, %ebx
	movq	%r12, 160(%rsp)
	.cfi_offset 12, -32
	movl	%eax, %r12d
	jmp	.L422
	.p2align 4,,10
	.p2align 3
.L420:
	addq	$1, %rbx
	cmpq	%rbx, %r12
	je	.L475
.L422:
	movq	0(%rbp,%rbx,8), %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L420
	movl	%ebx, %r15d
	movq	160(%rsp), %r12
	.cfi_restore 12
	movq	144(%rsp), %rbx
	.cfi_restore 3
.L421:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L476
	movq	AF(%rip), %rdi
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movl	%r15d, %edx
	xorl	%eax, %eax
	movq	168(%rsp), %r14
	.cfi_restore 14
	movq	176(%rsp), %r15
	.cfi_restore 15
	leaq	.LC56(%rip), %rsi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L415:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	movq	16(%rdi), %rdi
	call	aot_need
	movq	136(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L474
	movq	AF(%rip), %rdi
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	/* sole param in %rbx → no stack load */
	cmpl	$0, aot_param_rbx(%rip)
	je	.L415mem
	testl	%eax, %eax
	jne	.L415mem
	leaq	.LC57rbx(%rip), %rsi
	xorl	%eax, %eax
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
.L415mem:
	.cfi_def_cfa_offset 192
	leal	8(,%rax,8), %edx
	xorl	%eax, %eax
	leaq	.LC57(%rip), %rsi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
	.p2align 4,,10
	.p2align 3
.L414:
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
	call	qcmp
	testl	%eax, %eax
	jne	.L435
	cmpl	$1, 40(%rbp)
	je	.L477
.L435:
	movq	%rbx, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L478
	movq	24(%rbp), %rdi
	call	find_fn
	movq	%rax, %rcx
	movq	%rax, %r15
	movl	40(%rbp), %eax
	cmpl	32(%rcx), %eax
	jne	.L479
	cmpl	$48, %eax
	jg	.L443
	/* save tail flag — arg eval (binop) clears aot_tail_pos */
	movl	aot_tail_pos(%rip), %eax
	movl	%eax, 120(%rsp)
	movl	$0, aot_tail_pos(%rip)
	xorl	%r12d, %r12d
	testl	%eax, %eax
	/* EAX was tail flag; need nargs — reload */
	movl	40(%rbp), %eax
	testl	%eax, %eax
	jle	.L445
	/* 1-arg: leave result in rax → rdi (skip push/pop) */
	cmpl	$1, %eax
	jne	.L444
	movq	32(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC59arg1(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L445
.L444:
	movq	32(%rbp), %rax
	movq	(%rax,%r12,8), %rdi
	addq	$1, %r12
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	40(%rbp), %ebx
	cmpl	%r12d, %ebx
	jg	.L444
	cmpl	$6, %ebx
	jg	.Largs_mem
	subl	$1, %ebx
	js	.L445
	movl	%ebx, %ebx
	leaq	reg.0(%rip), %rbp
	.p2align 4
	.p2align 3
.L446:
	movq	0(%rbp,%rbx,8), %rdx
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	subq	$1, %rbx
	leaq	.LC70(%rip), %rsi
	call	fprintf@PLT
	testl	%ebx, %ebx
	jns	.L446
.L445:
	/* restore call-site tail flag for TCO decision */
	movl	120(%rsp), %eax
	movl	%eax, aot_tail_pos(%rip)
	/* Self-tail-call → TCO: rewrite args into frame + jmp prologue tail label */
	cmpl	$0, aot_tail_pos(%rip)
	je	.Laot_call_normal
	movq	aot_cur_fn(%rip), %rsi
	testq	%rsi, %rsi
	jz	.Laot_call_normal
	movq	8(%r15), %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Laot_call_normal
	/* args already in rdi.. (reg.0); spill to frame slots. arity from callee. */
	cmpl	$0, aot_param_rbx(%rip)
	jne	.Laot_tco_jmp
	movl	32(%r15), %eax
	testl	%eax, %eax
	jle	.Laot_tco_jmp
	movl	%eax, 124(%rsp)
	leaq	reg.0(%rip), %r12
	xorl	%ebx, %ebx
.Laot_tco_spill:
	cmpl	124(%rsp), %ebx
	jge	.Laot_tco_jmp
	movq	(%r12,%rbx,8), %rdx
	leal	8(,%rbx,8), %ecx
	movq	AF(%rip), %rdi
	leaq	.LC71slot(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%ebx
	jmp	.Laot_tco_spill
.Laot_tco_jmp:
	cmpl	$0, aot_param_rbx(%rip)
	je	.Laot_tco_jmp_mem
	/* 1-arg already in rdi */
	movq	AF(%rip), %rdi
	movl	aot_tail_lbl(%rip), %edx
	leaq	.LC71tco_rbx(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Laot_call_done
.Laot_tco_jmp_mem:
	movq	AF(%rip), %rdi
	movl	aot_tail_lbl(%rip), %edx
	leaq	.LC71jmp(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Laot_call_done
.Laot_call_normal:
	movq	%r15, %rsi
	movq	%rsp, %rdi
	call	aot_sym.constprop.0
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	movq	%rsp, %rdx
	leaq	.LC71(%rip), %rsi
	call	fprintf@PLT
	jmp	.Laot_call_done
.Largs_mem:
	/* more than six: values stay pushed until the call returns */
	xorl	%r12d, %r12d
.Largs_ml:
	movl	%ebx, %edx
	subl	%r12d, %edx
	decl	%edx
	shll	$4, %edx			/* 16*(n-1-i)(%rsp) */
	leaq	reg.0(%rip), %rcx
	movq	(%rcx,%r12,8), %rcx
	movq	AF(%rip), %rdi
	leaq	.LCargm(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%r12d
	cmpl	$6, %r12d
	jl	.Largs_ml
	movq	%r15, %rsi
	movq	%rsp, %rdi
	call	aot_sym.constprop.0
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	movq	%rsp, %rdx
	leaq	.LC71(%rip), %rsi
	call	fprintf@PLT
	movl	%ebx, %edx
	shll	$4, %edx
	movq	AF(%rip), %rdi
	leaq	.LCargp(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Laot_call_done:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L473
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
.L413:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	/* binop operands are never tail */
	movl	$0, aot_tail_pos(%rip)
	/* rbx - 1 → lea before eval (fact hot path) */
	movq	48(%rdi), %rax
	cmpl	$2, (%rax)
	jne	.L413_push
	cmpl	$0, aot_param_rbx(%rip)
	je	.L413_id
	cmpb	$45, 64(%rbp)
	jne	.L413_id
	movq	56(%rbp), %rcx
	cmpl	$0, (%rcx)
	jne	.L413_id
	cmpq	$1, 8(%rcx)
	jne	.L413_id
	movq	AF(%rip), %rdi
	leaq	.LC61lea(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L413_done
.L413_id:
	/* left-ident: reload from slot/rbx after right */
	movq	48(%rbp), %rax
	movq	16(%rax), %rdi
	call	aot_need
	movl	%eax, 124(%rsp)
	movq	56(%rbp), %rdi
	call	aot_expr
	movl	aot_float(%rip), %eax
	orl	aot_fn_float(%rip), %eax
	testl	%eax, %eax
	jz	.L413_id_int
	/* float/dual: right in %rax; left in %rbx or -slot(%rbp) */
	cmpl	$0, aot_param_rbx(%rip)
	je	.L413_id_fmem
	cmpl	$0, 124(%rsp)
	jne	.L413_id_fmem
	movq	AF(%rip), %rdi
	leaq	.LCaot_fsetup_rbx(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Laot_fop_only
.L413_id_fmem:
	/* push right; load left; rdi=left rsi=right */
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	124(%rsp), %eax
	leal	8(,%rax,8), %edx
	movq	AF(%rip), %rdi
	leaq	.LC57(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	leaq	.LCaot_fsetup_mem(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Laot_fop_only
.L413_id_int:
	cmpl	$0, aot_param_rbx(%rip)
	je	.L413idmem
	cmpl	$0, 124(%rsp)
	jne	.L413idmem
	cmpb	$42, 64(%rbp)
	jne	.L413idrbx2
	movq	AF(%rip), %rdi
	leaq	.LC62rbx(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L413_done
.L413idrbx2:
	movq	AF(%rip), %rdi
	leaq	.LC59idrbx(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L413_op
.L413idmem:
	movl	124(%rsp), %eax
	leal	8(,%rax,8), %edx
	movq	AF(%rip), %rdi
	leaq	.LC59id(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L413_op
.L413_push:
	movq	48(%rdi), %rdi
	call	aot_expr
	movl	aot_float(%rip), %eax
	movl	%eax, 128(%rsp)
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	56(%rbp), %rdi
	call	aot_expr
	movl	aot_float(%rip), %eax
	orl	128(%rsp), %eax
	orl	aot_fn_float(%rip), %eax
	movl	%eax, aot_float(%rip)
	testl	%eax, %eax
	jnz	.Laot_fbin
	movq	AF(%rip), %rdi
	leaq	.LC59(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.L413_op:
	movzbl	64(%rbp), %eax
	movq	AF(%rip), %rcx
	cmpb	$43, %al
	je	.L480
	cmpb	$45, %al
	je	.L481
	cmpb	$42, %al
	je	.L482
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	152(%rsp), %rbp
	.cfi_restore 6
	leaq	.LC63(%rip), %rsi
	movq	%rcx, %rdi
	xorl	%eax, %eax
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fprintf@PLT
.L413_done:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	152(%rsp), %rbp
	.cfi_restore 6
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	ret
/* Float binop: left on stack, right in %rax → lyn_aot_f* (dual-aware) */
.Laot_fbin:
	movq	AF(%rip), %rdi
	leaq	.LCaot_fsetup(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Laot_fop_only:
	movzbl	64(%rbp), %eax
	leaq	.LCaot_fadd(%rip), %rsi
	cmpb	$43, %al
	je	.Laot_fop
	leaq	.LCaot_fsub(%rip), %rsi
	cmpb	$45, %al
	je	.Laot_fop
	leaq	.LCaot_fmul(%rip), %rsi
	cmpb	$42, %al
	je	.Laot_fop
	leaq	.LCaot_fdiv(%rip), %rsi
.Laot_fop:
	movq	AF(%rip), %rdi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, aot_float(%rip)
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	152(%rsp), %rbp
	.cfi_restore 6
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L475:
	.cfi_def_cfa_offset 192
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$256, %r15d
	je	.L483
	movq	144(%rsp), %rbx
	.cfi_restore 3
	movq	160(%rsp), %r12
	.cfi_restore 12
.L419:
	movslq	%r15d, %rax
	movq	%r14, 0(%rbp,%rax,8)
	leal	1(%r15), %eax
	movl	%eax, AOT_NS(%rip)
	jmp	.L421
	.p2align 4,,10
	.p2align 3
.L433:
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC51(%rip), %rdx
	cmpb	$71, %al
	je	.L432
	cmpb	$76, %al
	leaq	.LC52(%rip), %rdx
	leaq	.LC50(%rip), %rax
	cmove	%rax, %rdx
	jmp	.L432
.L477:
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	.cfi_offset 15, -16
	movl	$0, aot_str(%rip)
	movq	32(%rbp), %rax
	movq	(%rax), %rbx
	movq	%rbx, %rdi
	call	aot_expr
	/* Pick the printer from the checker's type (node+4: 1 I 2 S 3 B 4 F 5 L 6 ?).
	 * AOT words are untyped: guessing at run time printed Float bits, Bool as 1 and
	 * list pointers. An unknown type is a gap when eval can take over. */
	movl	4(%rbx), %eax
	leaq	.LC66(%rip), %rsi
	cmpl	$2, %eax
	je	.Lpr_go
	leaq	.LC67b(%rip), %rsi
	cmpl	$3, %eax
	je	.Lpr_go
	leaq	.LC67f(%rip), %rsi
	cmpl	$4, %eax
	je	.Lpr_go
	cmpl	$5, %eax
	je	.Lpr_gap
	cmpl	$0, aot_float(%rip)
	jne	.Lpr_go
	leaq	.LC67i(%rip), %rsi
	cmpl	$1, %eax
	je	.Lpr_go
	leaq	.LC66(%rip), %rsi
	cmpl	$0, aot_str(%rip)
	jne	.Lpr_go
	leaq	.LC67(%rip), %rsi
	cmpl	$0, compile_soft(%rip)
	je	.Lpr_go
.Lpr_gap:
	leaq	.LCprty(%rip), %rdi
	call	aot_e400
.Lpr_go:
	movq	AF(%rip), %rdi
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L473
.L469:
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
.L482:
	.cfi_def_cfa_offset 192
	.cfi_offset 6, -40
	/* inline imul — no kernel link required */
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$.LC62_end-.LC62-1, %edx
	movl	$1, %esi
	leaq	.LC62(%rip), %rdi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fwrite@PLT
	.p2align 4,,10
	.p2align 3
.L480:
	.cfi_restore_state
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	152(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$.LC60_end-.LC60-1, %edx
	movl	$1, %esi
	leaq	.LC60(%rip), %rdi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fwrite@PLT
	.p2align 4,,10
	.p2align 3
.L449:
	.cfi_restore_state
	leaq	.LC49(%rip), %rdx
	jmp	.L432
	.p2align 4,,10
	.p2align 3
.L481:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L474
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movl	$.LC61_end-.LC61-1, %edx
	movl	$1, %esi
	leaq	.LC61(%rip), %rdi
	addq	$184, %rsp
	.cfi_def_cfa_offset 8
	jmp	fwrite@PLT
.L474:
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
.L473:
	.cfi_restore 14
	movq	%r14, 168(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L443:
	.cfi_restore_state
	leaq	.LC69(%rip), %rdi
	movq	%r14, 168(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	aot_e400
.L479:
	.cfi_restore_state
	leaq	.LC68(%rip), %rdi
	movq	%r14, 168(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	aot_e400
.L478:
	.cfi_restore_state
	movq	%rbp, %rdi
	call	aot_kit_call
	testl	%eax, %eax
	jne	.Lakit
	/* UFCS c.tag() · user enum ctor · then local-clos fallback */
	cmpl	$3, 0(%rbp)
	jne	.L478miss
	movq	%rbp, %rdi
	call	aot_try_ufcs
	testl	%eax, %eax
	jne	.Lakit
	movq	24(%rbp), %rdi
	testq	%rdi, %rdi
	je	.L484
	call	surf_is_ctor
	testl	%eax, %eax
	je	.L484
	movq	%rbp, %rdi
	call	aot_emit_enum_ctor
	testl	%eax, %eax
	jne	.Lakit
	jmp	.L409
.L478miss:
	movq	144(%rsp), %rbx
	.cfi_restore 3
	movq	152(%rsp), %rbp
	.cfi_restore 6
	movq	160(%rsp), %r12
	.cfi_restore 12
	movq	176(%rsp), %r15
	.cfi_restore 15
	jmp	.L409
.L476:
	.cfi_offset 6, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	%rbx, 144(%rsp)
	movq	%r12, 160(%rsp)
	.cfi_offset 3, -48
	.cfi_offset 12, -32
	call	__stack_chk_fail@PLT
.L483:
	leaq	.LC55(%rip), %rdi
	call	aot_e400
.Lakit:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L473
	movq	144(%rsp), %rbx
	movq	152(%rsp), %rbp
	movq	160(%rsp), %r12
	movq	176(%rsp), %r15
	addq	$184, %rsp
	ret
.L484:
	.cfi_restore 14
	/* local closure call: name is local holding clos */
	movq	24(%rbp), %rdi
	call	aot_need
	movl	40(%rbp), %r12d
	cmpl	$1, %r12d
	je	.L484_1
	cmpl	$2, %r12d
	jne	.L484e
	/* 2 args: push clos, a0, a1 → pop rdx=a1,rsi=a0,rdi=clos */
	leal	8(,%rax,8), %edx
	movq	AF(%rip), %rdi
	leaq	.LC57(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbp), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	leaq	.LCaot_lclos2(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Lakit
.L484_1:
	leal	8(,%rax,8), %edx
	movq	AF(%rip), %rdi
	leaq	.LC57(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LCaot_lclos1(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Lakit
.L484e:
	movq	24(%rbp), %rdi
	jmp	.L417
	.cfi_endproc
.LFE100:
	.size	aot_expr, .-aot_expr
.LCaot_lclos1:
	.string	"  movq %%rax, %%rsi\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_call_clos1\n"
.LCaot_lclos2:
	.string	"  popq %%rdx\n  leaq 8(%%rsp), %%rsp\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  popq %%rdi\n  leaq 8(%%rsp), %%rsp\n  call lyn_aot_call_clos2\n"
	.section	.rodata.str1.1
.LC72:
	.string	"  movq %%rax, -%d(%%rbp)\n"
/* LC72rbx / LC73rbx defined near LC59 */
.LCaot_addq_imm:
	.string	"  addq $%lld, -%d(%%rbp)\n  lyntrap jo, lyn_aot_ovf\n"
/* Lowered loops run in caller-saved regs (no calls inside): generated fns do not
 * save r12-r15, so using those corrupted callers and runtime helpers. */
.LCaot_hot_hdr:
	.string	"  movq -%d(%%rbp), %%r8\n  movq -%d(%%rbp), %%r9\n  movq -%d(%%rbp), %%r10\n"
.LCaot_hot_loop:
	.string	".L%d:\n  cmpq %%r9, %%r8\n  jge .L%d\n  addq $1, %%r10\n  lyntrap jo, lyn_aot_ovf\n  addq $1, %%r8\n  jmp .L%d\n.L%d:\n  movq %%r8, -%d(%%rbp)\n  movq %%r10, -%d(%%rbp)\n"
.LCafr_hdr:
	.string	"  movq $%lld, %%rax\n  movq %%rax, -%d(%%rbp)\n"
.LCafr_top:
	.string	".L%d:\n  cmpq $%lld, -%d(%%rbp)\n  jge .L%d\n"
.LCafr_bind:
	.string	"  movq -%d(%%rbp), %%rax\n  movq %%rax, -%d(%%rbp)\n"
.LCafr_end:
	.string	"  addq $1, -%d(%%rbp)\n  jmp .L%d\n.L%d:\n"
.LCafr_slot:
	.string	"$for%d"
.LCafl_bind:
	.string	"  movq $%lld, -%d(%%rbp)\n"
.LCafsum_hdr:
	.string	"  movq $%lld, %%r8\n  movq -%d(%%rbp), %%r10\n"
.LCafsum_loop:
	.string	".L%d:\n  cmpq $%lld, %%r8\n  jge .L%d\n  addq %%r8, %%r10\n  lyntrap jo, lyn_aot_ovf\n  addq $1, %%r8\n  jmp .L%d\n.L%d:\n  movq %%r10, -%d(%%rbp)\n"
.LCafhash_hdr:
	.string	"  movq $%lld, %%r8\n  movq -%d(%%rbp), %%r10\n"
.LCafhash_loop:
	/* 2× unroll (even span); args: L, hi, Lend, K, K, L, Lend, slot */
	.string	".L%d:\n  cmpq $%lld, %%r8\n  jge .L%d\n  addq %%r8, %%r10\n  lyntrap jo, lyn_aot_ovf\n  imulq $%lld, %%r10\n  lyntrap jo, lyn_aot_ovf\n  addq $1, %%r8\n  addq %%r8, %%r10\n  lyntrap jo, lyn_aot_ovf\n  imulq $%lld, %%r10\n  lyntrap jo, lyn_aot_ovf\n  addq $1, %%r8\n  jmp .L%d\n.L%d:\n  movq %%r10, -%d(%%rbp)\n"
.LCafsax_hdr:
	.string	"  movq $%lld, %%r8\n  movq -%d(%%rbp), %%r9\n  movq -%d(%%rbp), %%r10\n  movq -%d(%%rbp), %%r11\n"
.LCafsax_loop:
	.string	".L%d:\n  cmpq $%lld, %%r8\n  jge .L%d\n  addq $1, %%r9\n  lyntrap jo, lyn_aot_ovf\n  movq %%r11, %%rax\n  imulq %%r9, %%rax\n  lyntrap jo, lyn_aot_ovf\n  addq %%rax, %%r10\n  lyntrap jo, lyn_aot_ovf\n  addq $1, %%r8\n  jmp .L%d\n.L%d:\n  movq %%r9, -%d(%%rbp)\n  movq %%r10, -%d(%%rbp)\n"
.LC73:
	.string	"  leave\n  ret\n"
	.section	.rodata.str1.8
	.align 8
.LC74:
	.string	"  testq %%rax, %%rax\n  jz .L%d\n"
	.section	.rodata.str1.1
.LC75:
	.string	"  jmp .L%d\n.L%d:\n"
.LC76:
	.string	".L%d:\n"
.LC77:
	.string	"for/%% not in AOT yet"
.LC78:
	.string	"match/# not in AOT yet"
.LC79:
	.string	"unsupported stmt"
.LCam_scr:
	.string	"  movq %%rax, %%r12\n"
.LCam_cmp:
	.string	"  cmpq $%lld, %%r12\n  jne .L%d\n"
.LCam_jmp:
	.string	"  jmp .L%d\n.L%d:\n"
.LCam_lab:
	.string	".L%d:\n"
.LCam_tag:
	.string	"  cmpq $%lld, (%%r12)\n  jne .L%d\n  movq 8(%%r12), %%rax\n"
.LCam_tag0:
	.string	"  cmpq $%lld, (%%r12)\n  jne .L%d\n"
.LCam_cname:
	.string	"  movq (%%r12), %%rdi\n  leaq .LS%d(%%rip), %%rsi\n  call strcmp@PLT\n  testl %%eax, %%eax\n  jne .L%d\n"
.LCam_cpload:
	.string	"  movq %d(%%r12), %%rax\n"
.LCam_rget:
	.string	"  movq %%r12, %%rdi\n  leaq .LS%d(%%rip), %%rsi\n  call lyn_aot_field_get\n"
.LCam_rcmp:
	.string	"  cmpq $%lld, %%rax\n  jne .L%d\n"
.LCsome:	.string	"Some"
.LCnone:	.string	"None"
.LCok:	.string	"Ok"
.LCerr:	.string	"Err"
.LCaot_enum0:
	.string	"  leaq .LS%d(%%rip), %%rdi\n  call lyn_aot_enum0\n"
.LCaot_enum1:
	.string	"  movq %%rax, %%rsi\n  leaq .LS%d(%%rip), %%rdi\n  call lyn_aot_enum1\n"
.LCaot_enum2:
	.string	"  movq %%rax, %%rdx\n  popq %%rsi\n  leaq 8(%%rsp), %%rsp\n  leaq .LS%d(%%rip), %%rdi\n  call lyn_aot_enum2\n"
	.text
/* F-LANG-09: #match int-lit arms (+ optional trailing _) → cmp chain.
 * rdi=match-stmt. eax=1 if lowered.
 * Layout: scrut@24 pats@80 bodies@88 ns@96 narms@104 */
	.type	aot_try_match_int, @function
aot_try_match_int:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$16, %rsp
	movq	%rdi, %rbx
	movl	104(%rbx), %r12d
	testl	%r12d, %r12d
	jle	.Latm0
	/* validate arms: int lit or _ only */
	xorl	%r13d, %r13d
.Latm_v:
	cmpl	%r12d, %r13d
	jge	.Latm_ok
	movq	80(%rbx), %rax
	movslq	%r13d, %rcx
	movq	(%rax,%rcx,8), %rdi
	testq	%rdi, %rdi
	je	.Latm0
	movl	(%rdi), %eax
	cmpl	$0, %eax
	je	.Latm_vi
	cmpl	$2, %eax
	jne	.Latm0
	movq	16(%rdi), %rdi
	testq	%rdi, %rdi
	je	.Latm0
	leaq	.LCmunder(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Latm0
	incl	%r13d
	jmp	.Latm_v
.Latm_vi:
	incl	%r13d
	jmp	.Latm_v
.Latm_ok:
	/* emit scrut → %r12 */
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Latm0
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LCam_scr(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	/* L_end = aot_lbl; bump by narms+1 */
	movl	aot_lbl(%rip), %r14d
	leal	1(%r12,%r14), %eax
	movl	%eax, aot_lbl(%rip)
	movl	%r14d, 8(%rsp)		/* L_end */
	xorl	%r13d, %r13d
.Latm_arm:
	cmpl	%r12d, %r13d
	jge	.Latm_done
	movq	80(%rbx), %rax
	movslq	%r13d, %rcx
	movq	(%rax,%rcx,8), %r15
	/* L_next = L_end + 1 + arm */
	leal	1(%r14,%r13), %eax
	movl	%eax, 12(%rsp)
	cmpl	$0, (%r15)
	jne	.Latm_wild
	/* int arm */
	movq	8(%r15), %rdx
	movl	12(%rsp), %ecx
	movq	AF(%rip), %rdi
	leaq	.LCam_cmp(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	96(%rbx), %rax
	movslq	%r13d, %rcx
	movl	(%rax,%rcx,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rcx,8), %rdi
	call	aot_stmts
	movl	8(%rsp), %edx
	movl	12(%rsp), %ecx
	movq	AF(%rip), %rdi
	leaq	.LCam_jmp(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%r13d
	jmp	.Latm_arm
.Latm_wild:
	/* wildcard: body then jmp end (unless last) */
	movq	96(%rbx), %rax
	movslq	%r13d, %rcx
	movl	(%rax,%rcx,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rcx,8), %rdi
	call	aot_stmts
	leal	1(%r13), %eax
	cmpl	%r12d, %eax
	jge	.Latm_wdone
	movl	8(%rsp), %edx
	movl	12(%rsp), %ecx
	movq	AF(%rip), %rdi
	leaq	.LCam_jmp(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%r13d
	jmp	.Latm_arm
.Latm_wdone:
	incl	%r13d
	jmp	.Latm_arm
.Latm_done:
	movl	8(%rsp), %edx
	movq	AF(%rip), %rdi
	leaq	.LCam_lab(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	addq	$16, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Latm0:
	xorl	%eax, %eax
	addq	$16, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	aot_try_match_int, .-aot_try_match_int

/* Match Some/None/Ok/Err ctor arms (tagged heap [tag][payload]). */
	.type	aot_try_match_tagged, @function
aot_try_match_tagged:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$32, %rsp
	movq	%rdi, %rbx
	movl	104(%rbx), %r12d
	testl	%r12d, %r12d
	jle	.Latt0
	/* validate: ctor (15), record (14), or any ident (None/_/nullary Dot…) */
	xorl	%r13d, %r13d
.Latt_v:
	cmpl	%r12d, %r13d
	jge	.Latt_ok
	movq	80(%rbx), %rax
	movslq	%r13d, %rcx
	movq	(%rax,%rcx,8), %rdi
	testq	%rdi, %rdi
	je	.Latt0
	movl	(%rdi), %eax
	cmpl	$15, %eax
	je	.Latt_vc
	cmpl	$14, %eax
	je	.Latt_vn
	cmpl	$2, %eax
	jne	.Latt0
	movq	16(%rdi), %rdi
	testq	%rdi, %rdi
	je	.Latt0
.Latt_vn:
	incl	%r13d
	jmp	.Latt_v
.Latt_vc:
	/* any ctor name (Some/None/Ok/Err numeric · user enums name-based) */
	movq	16(%rdi), %rdi
	testq	%rdi, %rdi
	je	.Latt0
	incl	%r13d
	jmp	.Latt_v
.Latt_ok:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Latt0
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LCam_scr(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	aot_lbl(%rip), %r14d
	leal	1(%r12,%r14), %eax
	movl	%eax, aot_lbl(%rip)
	movl	%r14d, 8(%rsp)
	xorl	%r13d, %r13d
.Latt_arm:
	cmpl	%r12d, %r13d
	jge	.Latt_done
	movq	80(%rbx), %rax
	movslq	%r13d, %rcx
	movq	(%rax,%rcx,8), %r15
	leal	1(%r14,%r13), %eax
	movl	%eax, 12(%rsp)
	cmpl	$15, (%r15)
	je	.Latt_ctor
	cmpl	$14, (%r15)
	je	.Latt_rec
	/* ident: _ | None | nullary enum name (Dot) */
	movq	16(%r15), %rdi
	leaq	.LCmunder(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Latt_wild
	movq	16(%r15), %rdi
	leaq	.LCnone(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Latt_nullary
	/* None ident → tag 0 */
	movq	AF(%rip), %rdi
	leaq	.LCam_tag0(%rip), %rsi
	xorl	%edx, %edx
	movl	12(%rsp), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Latt_body
.Latt_nullary:
	/* Dot-style: strcmp name @0(%r12) */
	movq	16(%r15), %rsi
	movl	AOT_NS(%rip), %ecx
	cmpl	$256, %ecx
	jge	.Latt0
	movslq	%ecx, %rax
	leaq	AOT_STRS(%rip), %rdi
	movq	%rsi, (%rdi,%rax,8)
	leal	1(%ecx), %edx
	movl	%edx, AOT_NS(%rip)
	movq	AF(%rip), %rdi
	leaq	.LCam_cname(%rip), %rsi
	movl	%ecx, %edx
	movl	12(%rsp), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Latt_body
.Latt_wild:
	jmp	.Latt_body
.Latt_rec:
	/* record pat: for each field — lit cmp or bind ident; fail → L_next */
	movl	40(%r15), %eax
	movl	%eax, 16(%rsp)
	xorl	%eax, %eax
	movl	%eax, 20(%rsp)
.Latt_rf:
	movl	20(%rsp), %eax
	cmpl	16(%rsp), %eax
	jge	.Latt_body
	movq	24(%r15), %rax
	movslq	20(%rsp), %rcx
	movq	(%rax,%rcx,8), %rsi
	/* intern field name */
	movl	AOT_NS(%rip), %ecx
	cmpl	$256, %ecx
	jge	.Latt0
	movslq	%ecx, %rax
	leaq	AOT_STRS(%rip), %rdi
	movq	%rsi, (%rdi,%rax,8)
	leal	1(%ecx), %edx
	movl	%edx, AOT_NS(%rip)
	movl	%ecx, 24(%rsp)
	movq	AF(%rip), %rdi
	leaq	.LCam_rget(%rip), %rsi
	movl	24(%rsp), %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%r15), %rax
	movslq	20(%rsp), %rcx
	movq	(%rax,%rcx,8), %rdi
	/* lit: "#N" (surf_plit) or digits → cmp; else bind ident */
	testq	%rdi, %rdi
	je	.Latt_rfn
	movzbl	(%rdi), %eax
	cmpb	$35, %al			/* '#' from "#%lld" */
	jne	.Latt_rdig
	incq	%rdi
	movzbl	(%rdi), %eax
.Latt_rdig:
	cmpb	$48, %al
	jl	.Latt_rbind
	cmpb	$57, %al
	jg	.Latt_rbind
	/* parse lit */
	call	atol@PLT
	movq	%rax, %rdx
	movl	12(%rsp), %ecx
	movq	AF(%rip), %rdi
	leaq	.LCam_rcmp(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Latt_rfn
.Latt_rbind:
	call	aot_loc
	leal	8(,%rax,8), %edx
	movq	AF(%rip), %rdi
	leaq	.LC72(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Latt_rfn:
	incl	20(%rsp)
	jmp	.Latt_rf
.Latt_ctor:
	movq	16(%r15), %rdi
	leaq	.LCsome(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	movl	$1, %edx
	jmp	.Latt_ctag
1:	movq	16(%r15), %rdi
	leaq	.LCnone(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2f
	movl	$0, %edx
	jmp	.Latt_ctag0
2:	movq	16(%r15), %rdi
	leaq	.LCok(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	3f
	movl	$2, %edx
	jmp	.Latt_ctag
3:	movq	16(%r15), %rdi
	leaq	.LCerr(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Latt_cname
	movl	$3, %edx
	jmp	.Latt_ctag
.Latt_cname:
	/* user enum: strcmp name @0(%r12); bind payloads @8,%16,… */
	movq	16(%r15), %rsi
	movl	AOT_NS(%rip), %ecx
	cmpl	$256, %ecx
	jge	.Latt0
	movslq	%ecx, %rax
	leaq	AOT_STRS(%rip), %rdi
	movq	%rsi, (%rdi,%rax,8)
	leal	1(%ecx), %edx
	movl	%edx, AOT_NS(%rip)
	movq	AF(%rip), %rdi
	leaq	.LCam_cname(%rip), %rsi
	movl	%ecx, %edx
	movl	12(%rsp), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	/* bind ident subpats (skip _) */
	xorl	%eax, %eax
	movl	%eax, 20(%rsp)
.Latt_cbind:
	movl	20(%rsp), %eax
	cmpl	40(%r15), %eax
	jge	.Latt_body
	movq	24(%r15), %rax
	movslq	20(%rsp), %rcx
	movq	(%rax,%rcx,8), %rdi
	testq	%rdi, %rdi
	je	.Latt_cnext
	cmpl	$2, (%rdi)
	jne	.Latt_cnext
	movq	16(%rdi), %rdi
	testq	%rdi, %rdi
	je	.Latt_cnext
	leaq	.LCmunder(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Latt_cnext
	/* load payload then store to local */
	movl	20(%rsp), %eax
	leal	8(,%eax,8), %edx
	movq	AF(%rip), %rdi
	leaq	.LCam_cpload(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	24(%r15), %rax
	movslq	20(%rsp), %rcx
	movq	(%rax,%rcx,8), %rdi
	movq	16(%rdi), %rdi
	call	aot_loc
	leal	8(,%rax,8), %edx
	movq	AF(%rip), %rdi
	leaq	.LC72(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Latt_cnext:
	incl	20(%rsp)
	jmp	.Latt_cbind
.Latt_ctag:
	/* tag with payload bind */
	movq	AF(%rip), %rdi
	leaq	.LCam_tag(%rip), %rsi
	movl	12(%rsp), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	/* bind first subpat ident if present */
	cmpl	$0, 40(%r15)
	jle	.Latt_body
	movq	24(%r15), %rax
	movq	(%rax), %rdi
	testq	%rdi, %rdi
	je	.Latt_body
	cmpl	$2, (%rdi)
	jne	.Latt_body
	movq	16(%rdi), %rdi
	leaq	.LCmunder(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Latt_body
	movq	24(%r15), %rax
	movq	(%rax), %rdi
	movq	16(%rdi), %rdi
	call	aot_loc
	leal	8(,%rax,8), %edx
	movq	AF(%rip), %rdi
	leaq	.LC72(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Latt_body
.Latt_ctag0:
	movq	AF(%rip), %rdi
	leaq	.LCam_tag0(%rip), %rsi
	movl	12(%rsp), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
.Latt_body:
	movq	96(%rbx), %rax
	movslq	%r13d, %rcx
	movl	(%rax,%rcx,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rcx,8), %rdi
	call	aot_stmts
	/* always define L_next (tag jne target); jmp L_end when more arms */
	movl	8(%rsp), %edx
	movl	12(%rsp), %ecx
	movq	AF(%rip), %rdi
	leaq	.LCam_jmp(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%r13d
	jmp	.Latt_arm
.Latt_done:
	movl	8(%rsp), %edx
	movq	AF(%rip), %rdi
	leaq	.LCam_lab(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	addq	$32, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Latt0:
	xorl	%eax, %eax
	addq	$32, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	aot_try_match_tagged, .-aot_try_match_tagged

/* rdi=call expr. UFCS recv.meth() → Type.meth(recv). eax=1 ok.
 * Name is "c.tag"; recv local; method via find_method(suffix). 0 extra args. */
	.type	aot_try_ufcs, @function
aot_try_ufcs:
	call	aot_try_ufcs_body
	ret
	.size	aot_try_ufcs, .-aot_try_ufcs

	.type	aot_try_ufcs_body, @function
aot_try_ufcs_body:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	cmpl	$0, 40(%rbx)
	jne	.Luf0			/* only 0-arg UFCS for now */
	movq	24(%rbx), %r12
	testq	%r12, %r12
	je	.Luf0
	movq	%r12, %rdi
	movl	$46, %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.Luf0
	movq	%rax, %r13		/* ptr to '.' */
	cmpq	%r12, %r13
	je	.Luf0			/* leading dot */
	/* copy recv name (bytes before .) */
	movq	%r13, %rdi
	subq	%r12, %rdi
	pushq	%rdi
	addq	$1, %rdi
	call	aalloc
	popq	%rdx
	testq	%rax, %rax
	je	.Luf0
	movq	%rax, %r14
	movq	%rax, %rdi
	movq	%r12, %rsi
	pushq	%rdx
	call	memcpy@PLT
	popq	%rdx
	movb	$0, (%r14,%rdx)
	/* method suffix after . */
	leaq	1(%r13), %rdi
	cmpb	$0, (%rdi)
	je	.Luf0
	call	find_method
	testq	%rax, %rax
	je	.Luf0
	movq	%rax, %r12
	cmpl	$1, 32(%r12)
	jne	.Luf0
	/* load recv local */
	movq	%r14, %rdi
	call	aot_loc
	leal	8(,%rax,8), %edx
	movq	AF(%rip), %rdi
	leaq	.LC57(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	leaq	.LC59arg1(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	%r12, %rsi
	subq	$128, %rsp
	movq	%rsp, %rdi
	call	aot_sym.constprop.0
	movq	AF(%rip), %rdi
	movq	%rsp, %rdx
	leaq	.LC71(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$128, %rsp
	movl	$1, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Luf0:
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	aot_try_ufcs_body, .-aot_try_ufcs_body

/* rdi=call expr (kind 3). Emit lyn_aot_enum{0,1,2}. eax=1 ok. */
	.type	aot_emit_enum_ctor, @function
aot_emit_enum_ctor:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	40(%rbx), %r12d
	cmpl	$2, %r12d
	jg	.Laec0
	/* intern ctor name */
	movq	24(%rbx), %rsi
	movl	AOT_NS(%rip), %ecx
	cmpl	$256, %ecx
	jge	.Laec0
	movslq	%ecx, %rax
	leaq	AOT_STRS(%rip), %rdi
	movq	%rsi, (%rdi,%rax,8)
	leal	1(%ecx), %edx
	movl	%edx, AOT_NS(%rip)
	movl	%ecx, %r13d
	testl	%r12d, %r12d
	jle	.Laec0a
	cmpl	$1, %r12d
	je	.Laec1
	/* 2 args: push a0, eval a1 → rdx; pop rsi; lea name; enum2 */
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC58(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LCaot_enum2(%rip), %rsi
	movl	%r13d, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	jmp	.Laecr
.Laec1:
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LCaot_enum1(%rip), %rsi
	movl	%r13d, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	jmp	.Laecr
.Laec0a:
	movq	AF(%rip), %rdi
	leaq	.LCaot_enum0(%rip), %rsi
	movl	%r13d, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	jmp	.Laecr
.Laec0:
	xorl	%eax, %eax
.Laecr:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	aot_emit_enum_ctor, .-aot_emit_enum_ctor

	.globl	aot_clos_cap
	.bss
	.align 8
aot_clos_cap:
	.quad	0
	.text

/* rdi=body. 1-param closure body. eax=1 ok. Sets aot_clos_cap if free local. */
	.type	aot_clos_body1, @function
aot_clos_body1:
	call	aot_clos_body1_body
	ret
	.size	aot_clos_body1, .-aot_clos_body1

	.type	aot_clos_body1_body, @function
aot_clos_body1_body:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	$0, aot_clos_cap(%rip)
	/* kind 5 cmp (x>lit / x<lit) — same layout as binop */
	cmpl	$5, (%rbx)
	je	.Lacb_cmp
	/* (x op lit) or (x+y): kind 4 binop — op ∈ + - * */
	cmpl	$4, (%rbx)
	jne	.Lacb0
	cmpb	$43, 64(%rbx)
	je	.Lacb_add
	cmpb	$42, 64(%rbx)
	je	.Lacb_add
	cmpb	$45, 64(%rbx)
	je	.Lacb_add
	jmp	.Lacb0
.Lacb_cmp:
	/* fall into shared param+lit path; only < > allowed */
	movzbl	64(%rbx), %eax
	cmpb	$62, %al
	je	.Lacb_add
	cmpb	$60, %al
	jne	.Lacb0
.Lacb_add:
	movq	48(%rbx), %r12
	movq	56(%rbx), %rax
	/* left param ident (kind 2) — caller param in %rdi at runtime */
	cmpl	$2, (%r12)
	jne	.Lacb0
	cmpl	$0, (%rax)
	je	.Lacb_lit
	cmpl	$2, (%rax)
	jne	.Lacb0
	/* capture free local name — only + for now */
	cmpb	$43, 64(%rbx)
	jne	.Lacb0
	movq	%rax, aot_clos_cap(%rip)
	/* emit: movq 8(%rdi),%rax; addq %rsi,%rax  — call_clos1 puts env in rdi, arg in rsi */
	movq	AF(%rip), %rdi
	leaq	.LAcb_cap(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lacb_lit:
	movq	8(%rax), %rdx
	movzbl	64(%rbx), %eax
	cmpb	$42, %al
	je	.Lacb_mul
	cmpb	$45, %al
	je	.Lacb_sub
	cmpb	$62, %al
	je	.Lacb_gt
	cmpb	$60, %al
	je	.Lacb_lt
	movq	AF(%rip), %rdi
	leaq	.LAcb_addi(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lacb_mul:
	movq	AF(%rip), %rdi
	leaq	.LAcb_muli(%rip), %rsi
	/* rdx still lit */
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lacb_sub:
	movq	AF(%rip), %rdi
	leaq	.LAcb_subi(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lacb_gt:
	movq	AF(%rip), %rdi
	leaq	.LAcb_gti(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lacb_lt:
	movq	AF(%rip), %rdi
	leaq	.LAcb_lti(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lacb0:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	aot_clos_body1_body, .-aot_clos_body1_body

/* rdi=body. 2-param (a op b) where op ∈ {+,-,*}. eax=1 */
	.type	aot_clos_body2, @function
aot_clos_body2:
	pushq	%rbx
	movq	%rdi, %rbx
	movq	$0, aot_clos_cap(%rip)
	cmpl	$4, (%rbx)
	jne	.Lac2_0
	/* left/right must be idents — call_clos2: rdi=env(unused), rsi=a, rdx=b */
	movq	48(%rbx), %rax
	cmpl	$2, (%rax)
	jne	.Lac2_0
	movq	56(%rbx), %rax
	cmpl	$2, (%rax)
	jne	.Lac2_0
	movzbl	64(%rbx), %eax
	cmpb	$42, %al
	je	.Lac2_mul
	cmpb	$43, %al
	je	.Lac2_add
	cmpb	$45, %al
	je	.Lac2_sub
	jmp	.Lac2_0
.Lac2_mul:
	movq	AF(%rip), %rdi
	leaq	.LAcb_mul2(%rip), %rsi
	jmp	.Lac2_emit
.Lac2_add:
	movq	AF(%rip), %rdi
	leaq	.LAcb_add2(%rip), %rsi
	jmp	.Lac2_emit
.Lac2_sub:
	movq	AF(%rip), %rdi
	leaq	.LAcb_sub2(%rip), %rsi
.Lac2_emit:
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %eax
	popq	%rbx
	ret
.Lac2_0:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	aot_clos_body2, .-aot_clos_body2

.LAcb_addi:
	.string	"  movq %%rdi, %%rax\n  addq $%lld, %%rax\n  lyntrap jo, lyn_aot_ovf\n"
.LAcb_muli:
	.string	"  movq %%rdi, %%rax\n  imulq $%lld, %%rax\n  lyntrap jo, lyn_aot_ovf\n"
.LAcb_subi:
	.string	"  movq %%rdi, %%rax\n  subq $%lld, %%rax\n  lyntrap jo, lyn_aot_ovf\n"
.LAcb_gti:
	.string	"  movq %%rdi, %%rax\n  cmpq $%lld, %%rax\n  setg %%al\n  movzbq %%al, %%rax\n"
.LAcb_lti:
	.string	"  movq %%rdi, %%rax\n  cmpq $%lld, %%rax\n  setl %%al\n  movzbq %%al, %%rax\n"
.LAcb_cap:
	.string	"  movq 8(%%rdi), %%rax\n  addq %%rsi, %%rax\n  lyntrap jo, lyn_aot_ovf\n"
.LAcb_mul2:
	.string	"  movq %%rsi, %%rax\n  imulq %%rdx, %%rax\n  lyntrap jo, lyn_aot_ovf\n"
.LAcb_add2:
	.string	"  movq %%rsi, %%rax\n  addq %%rdx, %%rax\n  lyntrap jo, lyn_aot_ovf\n"
.LAcb_sub2:
	.string	"  movq %%rsi, %%rax\n  subq %%rdx, %%rax\n  lyntrap jo, lyn_aot_ovf\n"

/* F-SUP-02: x := x + imm → addq $imm, slot (Lyn AOT peephole, no foreign IR).
 * eax=1 if emitted. */
	.type	aot_try_inc, @function
aot_try_inc:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	8(%rbx), %r12
	movq	16(%rbx), %r13
	testq	%r13, %r13
	je	.Lati0
	cmpl	$4, (%r13)
	jne	.Lati0
	cmpb	$43, 64(%r13)
	jne	.Lati0
	movq	48(%r13), %rax
	testq	%rax, %rax
	je	.Lati0
	cmpl	$2, (%rax)
	jne	.Lati0
	movq	16(%rax), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lati0
	movq	56(%r13), %rax
	testq	%rax, %rax
	je	.Lati0
	cmpl	$0, (%rax)
	jne	.Lati0
	movq	8(%rax), %r13
	movq	%r12, %rdi
	call	aot_need
	leal	8(,%rax,8), %edx
	movq	AF(%rip), %rdi
	movq	%r13, %rsi
	/* fprintf(AF, "  addq $%lld, -%d(%%rbp)\n", imm, off) — rsi is wrong, use stack */
	subq	$16, %rsp			/* 3 pushes + 8 misaligned fprintf; keep 16 */
	movl	%edx, (%rsp)
	movq	AF(%rip), %rdi
	leaq	.LCaot_addq_imm(%rip), %rsi
	movq	%r13, %rdx
	movl	(%rsp), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$16, %rsp
	movl	$1, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lati0:
	xorl	%eax, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	aot_try_inc, .-aot_try_inc

/* Hot while: @i<n { a:=a+1; i:=i+1 } → regs r12=i r13=n r14=a */
	.type	aot_try_hot_while, @function
aot_try_hot_while:
	cmpl	$0, aot_fuel_off(%rip)
	je	.Lath_go
	xorl	%eax, %eax
	ret
.Lath_go:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	/* cond at 24: cmp kind 5, op < */
	movq	24(%rbx), %rax
	testq	%rax, %rax
	je	.Lath0
	cmpl	$5, (%rax)
	jne	.Lath0
	cmpb	$60, 64(%rax)
	jne	.Lath0
	movq	48(%rax), %r12
	movq	56(%rax), %r13
	testq	%r12, %r12
	je	.Lath0
	testq	%r13, %r13
	je	.Lath0
	cmpl	$2, (%r12)
	jne	.Lath0
	cmpl	$2, (%r13)
	jne	.Lath0
	/* body: exactly 2 stmts, both inc of form x:=x+1 */
	cmpl	$2, 72(%rbx)
	jne	.Lath0
	movq	64(%rbx), %r14
	testq	%r14, %r14
	je	.Lath0
	/* stmt0 must be a:=a+1, stmt1 i:=i+1 (or reverse) */
	movl	(%r14), %eax
	cmpl	$1, %eax
	je	1f
	cmpl	$2, %eax
	jne	.Lath0
1:
	/* reuse aot_try_inc pattern checks inline for +1 only */
	movq	16(%r14), %rax
	cmpl	$4, (%rax)
	jne	.Lath0
	cmpb	$43, 64(%rax)
	jne	.Lath0
	movq	56(%rax), %rcx
	cmpl	$0, (%rcx)
	jne	.Lath0
	cmpq	$1, 8(%rcx)
	jne	.Lath0
	movq	48(%rax), %rcx
	cmpl	$2, (%rcx)
	jne	.Lath0
	movq	8(%r14), %rdi
	movq	16(%rcx), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lath0
	movq	8(%r14), %r15
	/* second stmt */
	leaq	128(%r14), %r14
	movl	(%r14), %eax
	cmpl	$1, %eax
	je	2f
	cmpl	$2, %eax
	jne	.Lath0
2:
	movq	16(%r14), %rax
	cmpl	$4, (%rax)
	jne	.Lath0
	cmpb	$43, 64(%rax)
	jne	.Lath0
	movq	56(%rax), %rcx
	cmpq	$1, 8(%rcx)
	jne	.Lath0
	movq	48(%rax), %rcx
	movq	8(%r14), %rdi
	movq	16(%rcx), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lath0
	/* Map: cond left=i, right=n; find which stmt incs i vs a */
	movq	16(%r12), %rdi
	movq	8(%r14), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lath_order_ok
	/* maybe stmt0 is i and stmt1 is a — then r15 is a, need swap names */
	movq	16(%r12), %rdi
	movq	%r15, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lath0
	/* r15=i name, 8(%r14)=a name — swap into r15=a, keep i from r12 */
	movq	8(%r14), %r15
	jmp	.Lath_got
.Lath_order_ok:
	/* stmt1 incs i; r15 is a from stmt0 */
.Lath_got:
	/* r12 expr=i ident, r13=n ident, r15=a name */
	movq	16(%r12), %rdi
	call	aot_need
	movl	%eax, %r12d
	movq	16(%r13), %rdi
	call	aot_need
	movl	%eax, %r13d
	movq	%r15, %rdi
	call	aot_need
	movl	%eax, %r15d
	movl	aot_lbl(%rip), %r14d
	leal	2(%r14), %eax
	movl	%eax, aot_lbl(%rip)
	/* header loads */
	movq	AF(%rip), %rdi
	leaq	.LCaot_hot_hdr(%rip), %rsi
	leal	8(,%r12,8), %edx
	leal	8(,%r13,8), %ecx
	leal	8(,%r15,8), %r8d
	xorl	%eax, %eax
	call	fprintf@PLT
	/* loop: .L%d / jge .L%d / jmp .L%d / .L%d / store i / store a */
	movq	AF(%rip), %rdi
	leaq	.LCaot_hot_loop(%rip), %rsi
	movl	%r14d, %edx
	leal	1(%r14), %ecx
	movl	%r14d, %r8d
	leal	1(%r14), %r9d
	/* 5th=i_off 6th=a_off → push a then i */
	leal	8(,%r15,8), %eax
	pushq	%rax
	leal	8(,%r12,8), %eax
	pushq	%rax
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$16, %rsp
	movl	$1, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lath0:
	xorl	%eax, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	aot_try_hot_while, .-aot_try_hot_while

	.p2align 4
	.type	aot_stmts, @function
aot_stmts:
.LFB101:
	.cfi_startproc
	testl	%esi, %esi
	jle	.L504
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
	leaq	.L489(%rip), %r12
	pushq	%rbp
	.cfi_def_cfa_offset 40
	.cfi_offset 6, -40
	leaq	(%rdi,%rsi), %rbp
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	movq	%rdi, %rbx
.L498:
	/* last stmt in this block → tail position for its value */
	leaq	128(%rbx), %rax
	xorl	%edx, %edx
	cmpq	%rbp, %rax
	sete	%dl
	movl	%edx, aot_tail_pos(%rip)
	movq	%rbx, %rdi
	call	dbg_aot_stmt
	movl	aot_fuel_off(%rip), %edx
	testl	%edx, %edx
	jz	.Lnofuel_st
	movq	AF(%rip), %rdi
	leaq	.LCfuel_use(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Lnofuel_st:
	movl	(%rbx), %eax
	cmpl	$5, %eax
	ja	.L487
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L489:
	.long	.L493-.L489
	.long	.L492-.L489
	.long	.L492-.L489
	.long	.L491-.L489
	.long	.L490-.L489
	.long	.L488-.L489
	.text
	.p2align 4,,10
	.p2align 3
.L492:
	movq	%rbx, %rdi
	call	aot_try_inc
	testl	%eax, %eax
	jne	.L494
	movq	16(%rbx), %rdi
	call	aot_expr
	cmpl	$2, (%rbx)		/* `x = e` needs an existing local; `x := e` binds */
	jne	.L492bind
	movq	8(%rbx), %rdi
	call	aot_need
.L492bind:
	movq	8(%rbx), %rdi
	call	aot_loc
	cmpl	$0, aot_param_rbx(%rip)
	je	.L492mem
	testl	%eax, %eax
	jne	.L492mem
	movq	AF(%rip), %rdi
	leaq	.LC72rbx(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L494
.L492mem:
	movq	AF(%rip), %rdi
	leaq	.LC72(%rip), %rsi
	leal	8(,%rax,8), %edx
	xorl	%eax, %eax
	call	fprintf@PLT
.L494:
	subq	$-128, %rbx
	cmpq	%rbp, %rbx
	jne	.L498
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
.L493:
	.cfi_restore_state
	movq	16(%rbx), %rdi
	call	aot_expr
	jmp	.L494
	.p2align 4,,10
	.p2align 3
.L488:
	movq	%rbx, %rdi
	call	aot_try_hot_while
	testl	%eax, %eax
	jne	.L494
	movl	aot_lbl(%rip), %r13d
	movq	AF(%rip), %rdi
	leaq	.LC76(%rip), %rsi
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
	leaq	.LC74(%rip), %rsi
	call	fprintf@PLT
	movl	72(%rbx), %esi
	movq	64(%rbx), %rdi
	call	aot_stmts
	leal	1(%r13), %ecx
	movl	%r13d, %edx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC75(%rip), %rsi
	call	fprintf@PLT
	jmp	.L494
	.p2align 4,,10
	.p2align 3
.L490:
	movl	aot_lbl(%rip), %r13d
	movq	24(%rbx), %rdi
	leal	2(%r13), %eax
	leal	1(%r13), %r14d
	movl	%eax, aot_lbl(%rip)
	movl	$0, aot_cmp_op(%rip)
	movl	$1, aot_cmp_only(%rip)
	call	aot_expr
	movl	$0, aot_cmp_only(%rip)
	/* Prefer jcc on live flags after cmp (skip setcc/test) */
	movl	aot_cmp_op(%rip), %eax
	movq	AF(%rip), %rdi
	movl	%r13d, %edx
	leaq	.LC74(%rip), %rsi
	cmpl	$60, %eax
	je	.L490jl
	cmpl	$76, %eax
	je	.L490jle
	cmpl	$62, %eax
	je	.L490jg
	cmpl	$71, %eax
	je	.L490jge
	cmpl	$61, %eax
	je	.L490je
	cmpl	$33, %eax
	je	.L490jne
	jmp	.L490test
.L490jl:
	leaq	.LC74jge(%rip), %rsi
	jmp	.L490jcc
.L490jle:
	leaq	.LC74jg(%rip), %rsi
	jmp	.L490jcc
.L490jg:
	leaq	.LC74jle(%rip), %rsi
	jmp	.L490jcc
.L490jge:
	leaq	.LC74jl(%rip), %rsi
	jmp	.L490jcc
.L490je:
	leaq	.LC74jne(%rip), %rsi
	jmp	.L490jcc
.L490jne:
	leaq	.LC74je(%rip), %rsi
	jmp	.L490jcc
.L490jcc:
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$0, aot_cmp_op(%rip)
	jmp	.L490then
.L490test:
	xorl	%eax, %eax
	call	fprintf@PLT
.L490then:
	movl	40(%rbx), %esi
	movq	32(%rbx), %rdi
	call	aot_stmts
	movl	%r13d, %ecx
	movl	%r14d, %edx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC75(%rip), %rsi
	call	fprintf@PLT
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L495
	movl	56(%rbx), %esi
	call	aot_stmts
.L495:
	movq	AF(%rip), %rdi
	movl	%r14d, %edx
	leaq	.LC76(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L494
	.p2align 4,,10
	.p2align 3
.L491:
	movq	16(%rbx), %rdi
	call	aot_expr
	movq	chk_fn(%rip), %rdi
	call	aot_emit_post
	/* param lives in %rbx (callee-saved): every early return must restore the caller's %rbx */
	cmpl	$0, aot_param_rbx(%rip)
	je	.L491plain
	movq	AF(%rip), %rdi
	leaq	.LC73rbx(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L494
.L491plain:
	movl	$14, %edx
	movq	AF(%rip), %rcx
	movl	$1, %esi
	leaq	.LC73(%rip), %rdi
	call	fwrite@PLT
	jmp	.L494
.L487:
	cmpl	$7, %eax
	je	.L507
	cmpl	$6, %eax
	je	.L508
	leaq	.LC79(%rip), %rdi
	call	aot_e400
	.p2align 4,,10
	.p2align 3
.L508:
	/* F-LANG-09: match int-lit arms · tagged Some/None/Ok/Err */
	movq	%rbx, %rdi
	call	aot_try_match_int
	testl	%eax, %eax
	jne	.L494
	movq	%rbx, %rdi
	call	aot_try_match_tagged
	testl	%eax, %eax
	jne	.L494
	leaq	.LC78(%rip), %rdi
	call	aot_e400
	.p2align 4,,10
	.p2align 3
.L504:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	ret
.L507:
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	.cfi_offset 6, -40
	.cfi_offset 12, -32
	.cfi_offset 13, -24
	.cfi_offset 14, -16
	/* AOT for-range: %v~range(lo,hi){body} with int lits → while in regs */
	movq	%rbx, %rdi
	call	aot_try_for_range
	testl	%eax, %eax
	jne	.L494
	leaq	.LC77(%rip), %rdi
	call	aot_e400
	.cfi_endproc
.LFE101:
	.size	aot_stmts, .-aot_stmts

/* rdi=for-stmt. eax=1 if lowered. Layout: name@112 iter@120 body@64 n@72
   range call: kind=3 name@24 args@32 nargs@40
   list lit: kind=7 elems@72 n@80 (VM .Lvmfl) — int lits only, unrolled */
	.type	aot_try_for_range, @function
aot_try_for_range:
	pushq	%rdi
	movq	112(%rdi), %rdi
	call	aot_has
	popq	%rdi
	cmpl	$-1, %eax			/* shadowing needs a second slot: gap */
	jne	.Lafr_shadow
	pushq	%rdi
	call	aot_for_body
	popq	%rdi
	pushq	%rax
	movq	112(%rdi), %rdi
	call	aot_has
	cmpl	$-1, %eax
	je	1f
	leaq	AOT_LOCS(%rip), %rcx
	leaq	.LCaot_dead(%rip), %rdx
	movq	%rdx, (%rcx,%rax,8)
1:	popq	%rax
	ret
.Lafr_shadow:
	xorl	%eax, %eax
	ret
.LCaot_dead:
	.string	""
	.size	aot_try_for_range, .-aot_try_for_range

/* rdi=name → eax slot index or -1 */
	.type	aot_has, @function
aot_has:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %r12
	xorl	%ebx, %ebx
1:	cmpl	AOT_NL(%rip), %ebx
	jge	2f
	leaq	AOT_LOCS(%rip), %rax
	movq	(%rax,%rbx,8), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	3f
	incl	%ebx
	jmp	1b
2:	movl	$-1, %ebx
3:	movl	%ebx, %eax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	aot_has, .-aot_has

	.type	aot_for_body, @function
aot_for_body:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	120(%rbx), %rax
	testq	%rax, %rax
	je	.Lafr0
	cmpl	$7, (%rax)
	je	.Lafl_list
	cmpl	$3, (%rax)
	jne	.Lafr0
	cmpl	$2, 40(%rax)
	jne	.Lafr0
	movq	24(%rax), %rdi
	testq	%rdi, %rdi
	je	.Lafr0
	leaq	.LCrange(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lafr0
	movq	120(%rbx), %rax
	movq	32(%rax), %rcx
	testq	%rcx, %rcx
	je	.Lafr0
	movq	(%rcx), %rax
	testq	%rax, %rax
	je	.Lafr0
	/* int lit kind 0 (AST) */
	cmpl	$0, (%rax)
	jne	.Lafr0
	movq	8(%rcx), %rdx
	testq	%rdx, %rdx
	je	.Lafr0
	cmpl	$0, (%rdx)
	jne	.Lafr0
	movq	8(%rax), %r12
	movq	8(%rdx), %r13
	/* hot sum: one stmt s=(s+v) with v=loop var → regs */
	cmpl	$0, aot_fuel_off(%rip)
	jne	.Lafr_gen
	cmpl	$1, 72(%rbx)
	jne	.Lafr_sax
	movq	64(%rbx), %rax
	testq	%rax, %rax
	je	.Lafr_gen
	movl	(%rax), %edx
	cmpl	$1, %edx
	je	.Lafr_hs0
	cmpl	$2, %edx
	jne	.Lafr_gen
.Lafr_hs0:
	movq	16(%rax), %rdx
	testq	%rdx, %rdx
	je	.Lafr_gen
	cmpl	$4, (%rdx)
	jne	.Lafr_gen
	/* try hash h=((h+v)*K) before plain sum */
	cmpb	$42, 64(%rdx)
	je	.Lafr_hash
	cmpb	$43, 64(%rdx)
	jne	.Lafr_gen
	movq	48(%rdx), %rsi
	movq	56(%rdx), %rdi
	testq	%rsi, %rsi
	je	.Lafr_gen
	testq	%rdi, %rdi
	je	.Lafr_gen
	cmpl	$2, (%rsi)
	jne	.Lafr_gen
	cmpl	$2, (%rdi)
	jne	.Lafr_gen
	movq	8(%rax), %r14
	movq	16(%rsi), %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lafr_gen
	movq	112(%rbx), %rsi
	movq	64(%rbx), %rax
	movq	16(%rax), %rdx
	movq	56(%rdx), %rdi
	movq	16(%rdi), %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lafr_gen
	/* r12=lo r13=hi; acc name @ 8(stmt) */
	movq	64(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_need
	movl	%eax, %r14d
	movl	aot_lbl(%rip), %r15d
	leal	2(%r15), %eax
	movl	%eax, aot_lbl(%rip)
	movq	AF(%rip), %rdi
	leaq	.LCafsum_hdr(%rip), %rsi
	movq	%r12, %rdx
	leal	8(,%r14,8), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	/* fprintf args: L, hi, Lend, L, Lend, slot — 5th/6th on stack */
	leal	8(,%r14,8), %eax
	pushq	%rax
	leal	1(%r15), %eax
	pushq	%rax
	movq	AF(%rip), %rdi
	leaq	.LCafsum_loop(%rip), %rsi
	movl	%r15d, %edx
	movq	%r13, %rcx
	leal	1(%r15), %r8d
	movl	%r15d, %r9d
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$16, %rsp
	movl	$1, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* hot hash: h=((h+v)*K) — rdx is * node; spill lo/hi/K */
.Lafr_hash:
	/* 5 pushes + 24 left %rsp misaligned at every call below; 32 keeps SysV 16-byte alignment (spills stay at 0..23(%rsp)) */
	subq	$32, %rsp
	movq	%r12, (%rsp)
	movq	%r13, 8(%rsp)
	movq	48(%rdx), %rsi
	movq	56(%rdx), %rdi
	testq	%rsi, %rsi
	je	.Lafr_hash_bad
	testq	%rdi, %rdi
	je	.Lafr_hash_bad
	cmpl	$0, (%rdi)
	jne	.Lafr_hash_bad
	movq	8(%rdi), %rax
	movq	%rax, 16(%rsp)
	cmpl	$4, (%rsi)
	jne	.Lafr_hash_bad
	cmpb	$43, 64(%rsi)
	jne	.Lafr_hash_bad
	movq	48(%rsi), %r12
	movq	56(%rsi), %r13
	testq	%r12, %r12
	je	.Lafr_hash_bad
	testq	%r13, %r13
	je	.Lafr_hash_bad
	cmpl	$2, (%r12)
	jne	.Lafr_hash_bad
	cmpl	$2, (%r13)
	jne	.Lafr_hash_bad
	movq	64(%rbx), %rax
	movq	8(%rax), %rdi
	movq	16(%r12), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lafr_hash_bad
	movq	112(%rbx), %rsi
	movq	16(%r13), %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lafr_hash_bad
	movq	64(%rbx), %rax
	movq	8(%rax), %rdi
	call	aot_need
	movl	%eax, %r14d
	movl	aot_lbl(%rip), %r15d
	leal	2(%r15), %eax
	movl	%eax, aot_lbl(%rip)
	movq	AF(%rip), %rdi
	leaq	.LCafhash_hdr(%rip), %rsi
	movq	(%rsp), %rdx
	leal	8(,%r14,8), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	/* fmt: L, hi, Lend, K, K, L, Lend, slot — spill 0=lo 8=hi 16=K */
	leal	8(,%r14,8), %eax
	pushq	%rax			/* slot */
	leal	1(%r15), %eax
	pushq	%rax			/* Lend */
	pushq	%r15			/* L */
	pushq	16+24(%rsp)		/* K (spill+3 pushes) */
	movq	AF(%rip), %rdi
	leaq	.LCafhash_loop(%rip), %rsi
	movl	%r15d, %edx
	movq	8+32(%rsp), %rcx	/* hi */
	leal	1(%r15), %r8d
	movq	16+32(%rsp), %r9	/* K */
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$32, %rsp
	addq	$32, %rsp
	movl	$1, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lafr_hash_bad:
	addq	$32, %rsp
	jmp	.Lafr_gen
.Lafr_sax:
	cmpl	$2, 72(%rbx)
	jne	.Lafr_gen
	jmp	.Lafr_gen
.Lafr_gen:
	movq	112(%rbx), %rdi
	call	aot_loc
	movl	%eax, %r14d
	movl	aot_lbl(%rip), %r15d
	leal	2(%r15), %eax
	movl	%eax, aot_lbl(%rip)
	/* The counter lives in a hidden frame slot "$forN": the body may hold another
	 * loop or call a fn that has one, so no register survives it. */
	subq	$32, %rsp
	movl	$24, %edi
	call	aalloc
	movq	%rax, 8(%rsp)
	movq	%rax, %rdi
	movl	$24, %esi
	leaq	.LCafr_slot(%rip), %rdx
	movl	%r15d, %ecx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	8(%rsp), %rdi
	call	aot_loc
	leal	8(,%rax,8), %eax
	movl	%eax, (%rsp)
	movq	AF(%rip), %rdi
	leaq	.LCafr_hdr(%rip), %rsi
	movq	%r12, %rdx
	movl	(%rsp), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	AF(%rip), %rdi
	leaq	.LCafr_top(%rip), %rsi
	movl	%r15d, %edx
	movq	%r13, %rcx
	movl	(%rsp), %r8d
	leal	1(%r15), %r9d
	xorl	%eax, %eax
	call	fprintf@PLT
	/* bind loop var from the counter slot */
	movq	AF(%rip), %rdi
	leaq	.LCafr_bind(%rip), %rsi
	movl	(%rsp), %edx
	leal	8(,%r14,8), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	72(%rbx), %esi
	movq	64(%rbx), %rdi
	call	aot_stmts
	movq	AF(%rip), %rdi
	leaq	.LCafr_end(%rip), %rsi
	movl	(%rsp), %edx
	movl	%r15d, %ecx
	leal	1(%r15), %r8d
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$32, %rsp
	movl	$1, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* list for: unroll int-lit elems (spill count/elems — aot_stmts clobbers r12/r13) */
.Lafl_list:
	subq	$32, %rsp
	movl	80(%rax), %r12d
	testl	%r12d, %r12d
	jle	.Lafl_bad
	cmpl	$16, %r12d
	jg	.Lafl_bad
	movq	72(%rax), %r13
	testq	%r13, %r13
	je	.Lafl_bad
	movl	%r12d, (%rsp)
	movq	%r13, 8(%rsp)
	xorl	%r15d, %r15d
.Lafl_chk:
	cmpl	(%rsp), %r15d
	jge	.Lafl_ok
	movslq	%r15d, %rax
	movq	8(%rsp), %r13
	movq	(%r13,%rax,8), %rdx
	testq	%rdx, %rdx
	je	.Lafl_bad
	movl	(%rdx), %eax			/* Int Str Bool Float literals */
	cmpl	$9, %eax
	ja	.Lafl_bad
	movl	$0x303, %ecx
	btl	%eax, %ecx
	jnc	.Lafl_bad
	incl	%r15d
	jmp	.Lafl_chk
.Lafl_ok:
	movq	112(%rbx), %rdi
	call	aot_loc
	movl	%eax, 16(%rsp)
	xorl	%r15d, %r15d
.Lafl_em:
	cmpl	(%rsp), %r15d
	jge	.Lafl_done
	movslq	%r15d, %rax
	movq	8(%rsp), %r13
	movq	(%r13,%rax,8), %rdi
	call	aot_expr
	movq	AF(%rip), %rdi
	leaq	.LC72(%rip), %rsi
	movl	16(%rsp), %eax
	leal	8(,%rax,8), %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	72(%rbx), %esi
	movq	64(%rbx), %rdi
	call	aot_stmts
	incl	%r15d
	jmp	.Lafl_em
.Lafl_done:
	addq	$32, %rsp
	movl	$1, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lafl_bad:
	addq	$32, %rsp
	jmp	.Lafr0
.Lafr0:
	xorl	%eax, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	aot_for_body, .-aot_for_body
	.section	.rodata.str1.1
.LC80:
	.string	"  .globl lyn_main\n  .globl main\n  .set lyn_main, main\nmain:\n"
.LC81:
	.string	"  .globl %s\n%s:\n"
	.section	.rodata.str1.8
	.align 8
.LC82:
	.string	"  pushq %%rbp\n  movq %%rsp, %%rbp\n  andq $-16, %%rsp\n  subq $%d, %%rsp\n"
.LC82dev:
	.string	"/dev/null"
.LC82mode:
	.string	"w"
	.section	.rodata.str1.1
.LC83:
	.string	"  movq %%%s, -%d(%%rbp)\n"
.LC84:
	.string	"  xorl %%eax, %%eax\n"
	.text
	.p2align 4
	.type	aot_contract, @function
/* rdi=contract expr rsi=trap template */
aot_contract:
	pushq	%rbx
	movq	%rsi, %rbx
	cmpl	$2, 4(%rdi)
	je	1f
	movl	$0, aot_tail_pos(%rip)
	call	aot_expr
	movq	AF(%rip), %rdi
	movq	%rbx, %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$0, aot_str(%rip)
	movl	$0, aot_float(%rip)
	popq	%rbx
	ret
1:	leaq	.LCconstr(%rip), %rdi
	call	aot_e400
	.size	aot_contract, .-aot_contract

	.type	aot_emit_pre, @function
aot_emit_pre:					/* rbp=fn; after the tail label: checked per call */
	cmpq	$0, 56(%rbp)
	je	1f
	movq	$0, aot_cur_fn(%rip)		/* @post must see every return: no tail jumps */
1:	movq	48(%rbp), %rdi
	leaq	.LCpre_t(%rip), %rsi
	testq	%rdi, %rdi
	jne	aot_contract
	ret
	.size	aot_emit_pre, .-aot_emit_pre

	.type	aot_emit_post, @function
aot_emit_post:					/* rdi=fn, value in the emitted rax */
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	56(%rdi), %r12
	testq	%r12, %r12
	je	1f
	leaq	.LCret(%rip), %rdi
	call	aot_loc
	leal	8(,%rax,8), %ebx
	movq	AF(%rip), %rdi
	leaq	.LC72(%rip), %rsi
	movl	%ebx, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	%r12, %rdi
	leaq	.LCpost_t(%rip), %rsi
	call	aot_contract
	movq	AF(%rip), %rdi
	leaq	.LC57(%rip), %rsi
	movl	%ebx, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
1:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	aot_emit_post, .-aot_emit_post

	.type	aot_emit_post_end, @function
aot_emit_post_end:				/* rbp=fn: value of the last statement */
	cmpq	$0, 56(%rbp)
	je	1f
	movl	88(%rbp), %eax
	testl	%eax, %eax
	jle	2f
	decl	%eax
	cltq
	shlq	$7, %rax
	addq	80(%rbp), %rax
	movl	(%rax), %eax
	movq	%rbp, %rdi
	testl	%eax, %eax			/* expression */
	je	aot_emit_post
	cmpl	$3, %eax			/* return: already checked */
	jne	2f
1:	ret
2:	leaq	.LCcontract(%rip), %rdi
	subq	$8, %rsp
	call	aot_e400
	.size	aot_emit_post_end, .-aot_emit_post_end

	.type	aot_param_src, @function
/* rbx=param index, rbp=fn, eax=its slot (kept) → rdx = register name to store.
 * From the seventh on, first load it from the caller's pushes into rax. */
aot_param_src:
	leaq	reg.1(%rip), %rdx
	cmpq	$6, %rbx
	jge	1f
	movq	(%rdx,%rbx,8), %rdx
	ret
1:	pushq	%rax
	movl	32(%rbp), %edx
	subl	%ebx, %edx
	decl	%edx
	shll	$4, %edx
	addl	$16, %edx
	movq	AF(%rip), %rdi
	leaq	.LCargi(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	popq	%rax
	leaq	.LCrax(%rip), %rdx
	ret
	.size	aot_param_src, .-aot_param_src

	.type	aot_emit_fn, @function
aot_emit_fn:
.LFB102:
	.cfi_startproc
	subq	$184, %rsp
	.cfi_def_cfa_offset 192
	movq	%rbp, 160(%rsp)
	.cfi_offset 6, -32
	movq	%rdi, %rbp
	movq	0(%rdi), %rax
	movq	%rax, chk_mod(%rip)
	movq	%rdi, chk_fn(%rip)
	movq	%r13, 176(%rsp)
	.cfi_offset 13, -16
	movq	%fs:40, %r13
	movq	%r13, 136(%rsp)
	movl	%esi, %r13d
.Laot_nocontract:
	cmpl	$0, 88(%rbp)			/* prologue belongs to the first statement */
	jle	.Laot_noloc
	movq	80(%rbp), %rdi
	call	dbg_aot_stmt
.Laot_noloc:
	movl	%r13d, %esi
	movl	$0, AOT_NL(%rip)
	/* Float params → dual-aware float ops for whole body */
	movl	$0, aot_fn_float(%rip)
	movl	32(%rbp), %ecx
	testl	%ecx, %ecx
	jle	.Laot_fnf_done
	movq	24(%rbp), %rdx
	xorl	%eax, %eax
.Laot_fnf_sc:
	cmpl	%ecx, %eax
	jge	.Laot_fnf_done
	cmpl	$4, 8(%rdx)			/* parse_ty Float */
	jne	.Laot_fnf_nx
	movl	$1, aot_fn_float(%rip)
	jmp	.Laot_fnf_done
.Laot_fnf_nx:
	addq	$16, %rdx
	incl	%eax
	jmp	.Laot_fnf_sc
.Laot_fnf_done:
	testl	%esi, %esi
	je	.L510
	movq	AF(%rip), %rcx
	movl	$60, %edx
	movl	$1, %esi
	leaq	.LC80(%rip), %rdi
	call	fwrite@PLT
.L511:
	/* Dry-run body → size frame to 8*nlocs (16-aligned), not fixed 512.
	 * Deep recursion was ~90× slow vs C from 512B frames. */
	movq	%rbx, 152(%rsp)
	movq	%r12, 168(%rsp)
	movq	AF(%rip), %rax
	movq	%rax, 128(%rsp)
	leaq	.LC82dev(%rip), %rdi
	leaq	.LC82mode(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	jz	.Laot_frame_fallback
	movq	%rax, AF(%rip)
	movl	$0, AOT_NL(%rip)
	movl	32(%rbp), %eax
	testl	%eax, %eax
	jle	.Laot_dry_stmts
	xorl	%ebx, %ebx
	leaq	reg.1(%rip), %r12
.Laot_dry_args:
	movq	%rbx, %rax
	salq	$4, %rax
	addq	24(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_loc
	call	aot_param_src
	movq	AF(%rip), %rdi
	leaq	.LC83(%rip), %rsi
	leal	8(,%rax,8), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	leal	1(%rbx), %eax
	cmpl	%eax, 32(%rbp)
	jle	.Laot_dry_stmts
	addq	$1, %rbx
	cmpq	$48, %rbx
	jne	.Laot_dry_args
.Laot_dry_stmts:
	/* @fuel{N}: (re)arm after the tail label, so a self tail call gets a new budget */
	movl	$0, aot_fuel_off(%rip)
	cmpb	$0, 72(%rbp)
	je	.Lfuel_no1
	leaq	.LCfuel_nm(%rip), %rdi
	call	aot_loc
	leal	8(,%rax,8), %ecx
	movl	%ecx, aot_fuel_off(%rip)
	movq	64(%rbp), %rdx
	movq	AF(%rip), %rdi
	leaq	.LCfuel_set(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Lfuel_no1:
	call	aot_emit_pre
	movl	88(%rbp), %esi
	movq	80(%rbp), %rdi
	call	aot_stmts
	call	aot_emit_post_end
	movq	AF(%rip), %rdi
	call	fclose@PLT
	movl	AOT_NL(%rip), %eax
	movl	%eax, 120(%rsp)
	leal	0(,%eax,8), %eax
	addl	$15, %eax
	andl	$-16, %eax
	movl	%eax, 124(%rsp)
	jmp	.Laot_frame_ready
.Laot_frame_fallback:
	movl	$0, 120(%rsp)
	movl	$128, 124(%rsp)
.Laot_frame_ready:
	movq	128(%rsp), %rax
	movq	%rax, AF(%rip)
	movq	152(%rsp), %rbx
	movq	168(%rsp), %r12
	movl	$0, AOT_NL(%rip)
	/* 1 param ≡ 1 local → keep param in %rbx (C-like fact/down) */
	movl	$0, aot_param_rbx(%rip)
	testl	%r13d, %r13d
	jnz	.Laot_pro_norm
	cmpl	$1, 32(%rbp)
	jne	.Laot_pro_norm
	cmpl	$1, 120(%rsp)
	jne	.Laot_pro_norm
	movl	$1, aot_param_rbx(%rip)
	movq	AF(%rip), %rdi
	leaq	.LC82rbx(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	24(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_loc
	jmp	.L512
.Laot_pro_norm:
	movq	AF(%rip), %rdi
	movl	124(%rsp), %edx
	leaq	.LC82(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	32(%rbp), %eax
	testl	%eax, %eax
	jle	.L512
	movq	%rbx, 152(%rsp)
	.cfi_offset 3, -40
	xorl	%ebx, %ebx
	movq	%r12, 168(%rsp)
	.cfi_offset 12, -24
	leaq	reg.1(%rip), %r12
.L513:
	movq	%rbx, %rax
	salq	$4, %rax
	addq	24(%rbp), %rax
	movq	(%rax), %rdi
	call	aot_loc
	call	aot_param_src
	movq	AF(%rip), %rdi
	leaq	.LC83(%rip), %rsi
	leal	8(,%rax,8), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	leal	1(%rbx), %eax
	cmpl	%eax, 32(%rbp)
	jle	.L521
	addq	$1, %rbx
	cmpq	$48, %rbx
	jne	.L513
.L521:
	movq	152(%rsp), %rbx
	.cfi_restore 3
	movq	168(%rsp), %r12
	.cfi_restore 12
.L512:
	/* Tail-call target: label after param stores (TCO re-enters here). */
	movq	8(%rbp), %rax
	testl	%r13d, %r13d
	jnz	.Laot_cur_main
	movq	%rax, aot_cur_fn(%rip)
	jmp	.Laot_cur_set
.Laot_cur_main:
	movq	$0, aot_cur_fn(%rip)
.Laot_cur_set:
	movl	aot_lbl(%rip), %edx
	leal	1(%edx), %eax
	movl	%eax, aot_lbl(%rip)
	movl	%edx, aot_tail_lbl(%rip)
	movq	AF(%rip), %rdi
	leaq	.LC76(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	/* @fuel{N}: (re)arm after the tail label, so a self tail call gets a new budget */
	movl	$0, aot_fuel_off(%rip)
	cmpb	$0, 72(%rbp)
	je	.Lfuel_no2
	leaq	.LCfuel_nm(%rip), %rdi
	call	aot_loc
	leal	8(,%rax,8), %ecx
	movl	%ecx, aot_fuel_off(%rip)
	movq	64(%rbp), %rdx
	movq	AF(%rip), %rdi
	leaq	.LCfuel_set(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Lfuel_no2:
	call	aot_emit_pre
	movl	88(%rbp), %esi
	movq	80(%rbp), %rdi
	call	aot_stmts
	call	aot_emit_post_end
	movq	$0, aot_cur_fn(%rip)
	testl	%r13d, %r13d
	jne	.L522
.L514:
	cmpl	$0, aot_param_rbx(%rip)
	je	.L514leave
	movq	AF(%rip), %rdi
	leaq	.LC73rbx(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$0, aot_param_rbx(%rip)
	jmp	.L514done
.L514leave:
	movq	AF(%rip), %rcx
	movl	$14, %edx
	movl	$1, %esi
	leaq	.LC73(%rip), %rdi
	call	fwrite@PLT
.L514done:
	movq	136(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L523
	movq	160(%rsp), %rbp
	movq	176(%rsp), %r13
	addq	$184, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L510:
	.cfi_restore_state
	movq	%rbp, %rsi			/* fn* */
	movq	%rsp, %rdi
	call	aot_sym.constprop.0
	movq	%rsp, %rcx
	movq	%rsp, %rdx
	xorl	%eax, %eax
	movq	AF(%rip), %rdi
	leaq	.LC81(%rip), %rsi
	call	fprintf@PLT
	jmp	.L511
	.p2align 4,,10
	.p2align 3
.L522:
	movq	AF(%rip), %rdi
	leaq	.LC84(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L514
.L523:
	movq	%rbx, 152(%rsp)
	movq	%r12, 168(%rsp)
	.cfi_offset 3, -40
	.cfi_offset 12, -24
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE102:
	.size	aot_emit_fn, .-aot_emit_fn
	.section	.rodata.str1.1
.LC85:
	.string	"main"
.LC86:
	.string	"no main"
.LC87:
	.string	"w"
.LC88:
	.string	"aot open"
.LC89:
	.byte	35
	.string	" lyn --emit-asm\n  .text\n"
	.section	.rodata.str1.8
	.align 8
.LC90:
	.string	"  .section .rodata\n.Lfmt:\n  .string \"%%lld\\n\"\n"
	.section	.rodata.str1.1
.LC91:
	.string	".LS%d:\n  .string \""
.LC92:
	.string	"\\n"
.LC93:
	.string	"\"\n"
.LCaotfoot:
	/* length must match fwrite edx in aot_emit_all (incl. NUL omitted — fwrite uses explicit len) */
	.string	".Litoa:\n  .string \"%lld\"\n.Lftoa:\n  .string \"%g\"\n  .bss\n.Ltoa:\n  .skip 32\n  .text\n  .globl lyn_print\nlyn_print:\n  jmp puts@PLT\n  .globl lyn_box_str\nlyn_box_str:\n  movq %rdi, %rax\n  ret\n  .globl lyn_aot_str_concat\nlyn_aot_str_concat:\n  pushq %rbx\n  pushq %r12\n  pushq %r13\n  movq %rdi, %rbx\n  movq %rsi, %r12\n  call strlen@PLT\n  movq %rax, %r13\n  movq %r12, %rdi\n  call strlen@PLT\n  leaq 1(%rax,%r13), %rdi\n  call lyn_aot_malloc@PLT\n  testq %rax, %rax\n  jz 1f\n  movq %rax, %r13\n  movq %rax, %rdi\n  movq %rbx, %rsi\n  call strcpy@PLT\n  movq %r13, %rdi\n  movq %r12, %rsi\n  call strcat@PLT\n  movq %r13, %rax\n  popq %r13\n  popq %r12\n  popq %rbx\n  ret\n1:\n  xorl %eax, %eax\n  popq %r13\n  popq %r12\n  popq %rbx\n  ret\n  .globl lyn_aot_str_slice\nlyn_aot_str_slice:\n  pushq %rbx\n  pushq %r12\n  pushq %r13\n  movq %rdi, %rbx\n  movq %rsi, %r12\n  movq %rdx, %r13\n  call strlen@PLT\n  xorl %ecx, %ecx\n  testq %r12, %r12\n  cmovs %rcx, %r12\n  cmpq %rax, %r12\n  cmovg %rax, %r12\n  testq %r13, %r13\n  cmovs %rcx, %r13\n  cmpq %rax, %r13\n  cmovg %rax, %r13\n  cmpq %r12, %r13\n  cmovl %r12, %r13\n  subq %r12, %r13\n  leaq 1(%r13), %rdi\n  call lyn_aot_malloc@PLT\n  testq %rax, %rax\n  jz 2f\n  movq %rax, %rdi\n  leaq (%rbx,%r12), %rsi\n  movq %r13, %rdx\n  call memcpy@PLT\n  movb $0, (%rax,%r13)\n  popq %r13\n  popq %r12\n  popq %rbx\n  ret\n2:\n  xorl %eax, %eax\n  popq %r13\n  popq %r12\n  popq %rbx\n  ret\n"
.LCaotfoot_end:
	.text
	.p2align 4
	.globl	aot_emit_all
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
	jle	.L525
	movq	fns(%rip), %rbx
	leaq	(%rax,%rax,2), %rbp
	movq	%rdi, %r12
	xorl	%r13d, %r13d
	salq	$5, %rbp
	addq	%rbx, %rbp
	.p2align 4
	.p2align 3
.L527:
	movq	8(%rbx), %rdi
	leaq	.LC85(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	cmove	%rbx, %r13
	addq	$96, %rbx
	cmpq	%rbx, %rbp
	jne	.L527
	testq	%r13, %r13
	je	.L525
	leaq	.LC87(%rip), %rsi
	movq	%r12, %rdi
	movl	$0, AOT_NS(%rip)
	movl	$1, aot_lbl(%rip)
	movl	$0, aot_use_kernels(%rip)
	call	fopen@PLT
	movq	%rax, AF(%rip)
	testq	%rax, %rax
	je	.L557
	movl	$25, %edx
	movq	%rax, %rcx
	movl	$1, %esi
	leaq	.LC89(%rip), %rdi
	call	fwrite@PLT
	call	dbg_aot_head
	movl	nfns(%rip), %edx
	testl	%edx, %edx
	jle	.L530
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L532:
	movq	fns(%rip), %r12
	leaq	.LC85(%rip), %rsi
	addq	%rbp, %r12
	movq	8(%r12), %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L531
	xorl	%esi, %esi
	movq	%r12, %rdi
	call	aot_emit_fn
.L531:
	addl	$1, %ebx
	addq	$96, %rbp
	cmpl	%ebx, nfns(%rip)
	jg	.L532
.L530:
	movl	$1, %esi
	movq	%r13, %rdi
	call	aot_emit_fn
	movq	AF(%rip), %rdi
	leaq	.LC90(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	AOT_NS(%rip), %eax
	testl	%eax, %eax
	jle	.L533
	xorl	%ebp, %ebp
	leaq	AOT_STRS(%rip), %r12
	.p2align 4
	.p2align 3
.L540:
	movq	AF(%rip), %rdi
	movl	%ebp, %edx
	leaq	.LC91(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	(%r12,%rbp,8), %rbx
	movzbl	(%rbx), %eax
	testb	%al, %al
	jne	.L539
	jmp	.L534
	.p2align 4,,10
	.p2align 3
.L537:
	call	fputc@PLT
	movzbl	1(%rbx), %eax
	addq	$1, %rbx
	testb	%al, %al
	je	.L534
.L539:
	cmpb	$92, %al
	je	.L542
	cmpb	$34, %al
	je	.L542
.L535:
	movsbl	(%rbx), %edi
	movq	AF(%rip), %rsi
	cmpb	$10, %dil
	jne	.L537
	movq	%rsi, %rcx
	movl	$2, %edx
	movl	$1, %esi
	addq	$1, %rbx
	leaq	.LC92(%rip), %rdi
	call	fwrite@PLT
	movzbl	(%rbx), %eax
	testb	%al, %al
	jne	.L539
	.p2align 4
	.p2align 3
.L534:
	movq	AF(%rip), %rcx
	movl	$2, %edx
	movl	$1, %esi
	leaq	.LC93(%rip), %rdi
	addq	$1, %rbp
	call	fwrite@PLT
	cmpl	%ebp, AOT_NS(%rip)
	jg	.L540
.L533:
	movq	AF(%rip), %rcx
	movl	$.LCaotfoot_end-.LCaotfoot-1, %edx	/* was a stale constant: it cut str_slice in half */
	movl	$1, %esi
	leaq	.LCaotfoot(%rip), %rdi
	call	fwrite@PLT
	call	dbg_aot_tail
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
.L542:
	.cfi_restore_state
	movq	AF(%rip), %rsi
	movl	$92, %edi
	call	fputc@PLT
	jmp	.L535
.L525:
	leaq	.LC86(%rip), %rdi
	call	aot_e400
.L557:
	leaq	.LC88(%rip), %rdi
	call	die
	.cfi_endproc
.LFE105:
	.size	aot_emit_all, .-aot_emit_all
	.section	.rodata.str1.1
.LC94:
	.string	"S"
	.section	.rodata.str1.8
	.align 8
.LC95:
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
	leaq	.LC94(%rip), %r9
	leaq	.LC95(%rip), %rdx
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
	jmp	.L563
	.p2align 4,,10
	.p2align 3
.L568:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L562:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L561:
	leal	1(%rdx), %eax
	addl	$8, %ebp
	movl	%eax, 8(%rbx)
	movb	%r12b, (%rdi,%rdx)
	cmpl	$64, %ebp
	je	.L567
.L563:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%r13, %r12
	movl	%ebp, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r12
	cmpl	%eax, %edx
	jl	.L561
	testl	%eax, %eax
	jne	.L568
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L562
	.p2align 4,,10
	.p2align 3
.L567:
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
.LC96:
	.string	"."
.LC97:
	.string	"LYN_ROOT"
.LC98:
	.string	"HOME"
	.text
	.p2align 4
	.type	lyn_root0, @function
lyn_root0:
.LFB57:
	.cfi_startproc
	subq	$24, %rsp
	.cfi_def_cfa_offset 32
	leaq	.LC97(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L570
	cmpb	$0, (%rax)
	jne	.L569
.L570:
	leaq	.LC98(%rip), %rdi
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	call	getenv@PLT
	testq	%rax, %rax
	je	.L573
	leaq	.LC98(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	14(%rax), %rdi
.L572:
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
.L569:
	.cfi_def_cfa_offset 32
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L573:
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -24
	.cfi_offset 6, -16
	movl	$15, %edi
	leaq	.LC96(%rip), %rbp
	jmp	.L572
	.cfi_endproc
.LFE57:
	.size	lyn_root0, .-lyn_root0

/* lyn_root: $LYN_ROOT, else <checkout> when the binary lives in <checkout>/target/…,
 * else $HOME/Projects/lyn, else "." (#550) */
	.section	.rodata.str1.1
.LCroot_exe:
	.string	"/proc/self/exe"
.LCroot_tgt:
	.string	"/target/"
	.text
	.p2align 4
	.type	lyn_root, @function
	.globl	lyn_root
lyn_root:
	subq	$8, %rsp
	leaq	.LC97(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.Lrt_exe
	cmpb	$0, (%rax)
	jne	.Lrt_ret
.Lrt_exe:
	leaq	.LCroot_exe(%rip), %rdi
	leaq	lyn_root_buf(%rip), %rsi
	movl	$4095, %edx
	call	readlink@PLT
	testq	%rax, %rax
	jle	.Lrt_home
	leaq	lyn_root_buf(%rip), %rdi
	movb	$0, (%rdi,%rax)
	leaq	.LCroot_tgt(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	.Lrt_home
	movb	$0, (%rax)
	leaq	lyn_root_buf(%rip), %rax
	cmpb	$0, (%rax)
	jne	.Lrt_ret
.Lrt_home:
	addq	$8, %rsp
	jmp	lyn_root0
.Lrt_ret:
	addq	$8, %rsp
	ret
	.size	lyn_root, .-lyn_root
	.bss
	.pushsection .bss.z,"aw",@nobits
	.globl	lyn_root_buf
	.balign	8
lyn_root_buf:	.skip	4096	
	.popsection
	.text
	.section	.rodata.str1.1
.LC99:
	.string	"line %d: unterminated string"
.LC100:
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
	jnb	.L679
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
	jmp	.L580
	.p2align 4,,10
	.p2align 3
.L738:
	movl	$8388627, %edx
	movsbl	%cl, %ebx
	btq	%rax, %rdx
	jnc	.L584
	movq	%r13, src_i(%rip)
	movq	%r13, %rbp
	cmpb	$10, %cl
	je	.L737
.L581:
	cmpq	%r14, %rbp
	jnb	.L728
.L580:
	leaq	(%r15,%rbp), %r12
	leaq	1(%rbp), %r13
	movzbl	(%r12), %ecx
	leal	-9(%rcx), %eax
	cmpb	$23, %al
	jbe	.L738
	movzbl	%cl, %ebx
	cmpb	$47, %cl
	jne	.L584
	cmpq	%r14, %r13
	jnb	.L584
	cmpb	$47, (%r15,%r13)
	je	.L739
.L584:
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
	jne	.L740
	testw	$2048, %di
	jne	.L741
	cmpl	$34, %ebx
	je	.L742
	cmpl	$58, %ebx
	je	.L743
	cmpl	$61, %ebx
	je	.L744
	cmpl	$33, %ebx
	je	.L745
	cmpl	$60, %ebx
	je	.L746
	cmpl	$62, %ebx
	je	.L747
	cmpl	$45, %ebx
	jne	.L649
	cmpq	%r14, %r13
	jnb	.L650
	cmpb	$62, (%r15,%r13)
	je	.L651
.L650:
	movl	$31, %eax
	jmp	.L640
	.p2align 4,,10
	.p2align 3
.L740:
	movl	12(%rsp), %r11d
	movq	%r13, %rax
	xorl	%ebx, %ebx
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L591:
	cmpq	%r14, %rax
	jnb	.L748
.L594:
	movzbl	(%r15,%rax), %edi
	movq	%rdi, %rcx
	testb	$8, (%r9,%rdi,2)
	jne	.L598
	cmpb	$95, %dil
	jne	.L734
	addq	$1, %rax
	movl	%edx, %r10d
	cmpq	%r14, %rax
	jb	.L594
.L748:
	testb	$8, -2(%r9)
	jne	.L591
.L734:
	testb	%bl, %bl
	je	.L600
	movl	%r11d, line_no(%rip)
.L600:
	testb	%r10b, %r10b
	je	.L597
	movq	%rax, src_i(%rip)
	movq	%rax, %r13
.L597:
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
	jb	.L580
.L728:
	movq	72(%rsp), %rbx
	.cfi_restore 3
	movq	88(%rsp), %r12
	.cfi_restore 12
	movq	96(%rsp), %r13
	.cfi_restore 13
	movq	112(%rsp), %r15
	.cfi_restore 15
.L579:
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
.L598:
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
	jmp	.L591
	.p2align 4,,10
	.p2align 3
.L743:
	cmpq	%r14, %r13
	jnb	.L636
	cmpb	$61, (%r15,%r13)
	je	.L749
.L636:
	movl	$11, %eax
.L640:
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
	jmp	.L581
	.p2align 4,,10
	.p2align 3
.L744:
	cmpq	%r14, %r13
	jnb	.L638
	cmpb	$61, (%r15,%r13)
	je	.L639
.L678:
	movl	$27, %eax
	jmp	.L640
	.p2align 4,,10
	.p2align 3
.L741:
	subl	$48, %ebx
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	movq	%r13, %rbp
	movslq	%ebx, %rbx
	jmp	.L604
	.p2align 4,,10
	.p2align 3
.L751:
	subl	$48, %ebx
	movl	$1, %edx
	movslq	%ebx, %rbx
.L606:
	addq	%rdi, %rbx
.L604:
	cmpq	%r14, %rbp
	jnb	.L750
	movzbl	(%r15,%rbp), %edi
	movq	%rdi, %rax
	testb	$8, 1(%r9,%rdi,2)
	je	.L736
	leaq	(%rbx,%rbx,4), %rdi
	addq	$1, %rbp
	movzbl	%al, %ebx
	addq	%rdi, %rdi
	cmpb	$10, %al
	jne	.L751
	addl	$1, %ecx
	movl	$1, %esi
	movl	$1, %edx
	movq	$-38, %rbx
	jmp	.L606
	.p2align 4,,10
	.p2align 3
.L736:
	testb	%sil, %sil
	je	.L609
	movl	%ecx, line_no(%rip)
.L609:
	cmpq	%r14, %rbp
	jnb	.L611
	cmpb	$46, (%r15,%rbp)
	jne	.Lsurf_notfrac
	leaq	1(%rbp), %rax
	cmpq	%r14, %rax
	jnb	.Lsurf_notfrac
	movzbl	(%r15,%rax), %edi
	subb	$48, %dil
	cmpb	$9, %dil
	ja	.Lsurf_notfrac
	movq	%rax, %rbp
.Lsurf_frac:
	addq	$1, %rbp
	cmpq	%r14, %rbp
	jnb	.Lsurf_fracdone
	movzbl	(%r15,%rbp), %edi
	subb	$48, %dil
	cmpb	$9, %dil
	jbe	.Lsurf_frac
.Lsurf_fracdone:
	movq	%rbp, src_i(%rip)
	movq	%r15, 56(%rsp)
	movq	%r14, 64(%rsp)
	movq	%rbp, 72(%rsp)
	movq	%rbx, 88(%rsp)
	movq	%rbp, %rax
.Lsurf_back:
	subq	$1, %rax
	movzbl	(%r15,%rax), %edi
	cmpb	$46, %dil
	je	.Lsurf_back
	subb	$48, %dil
	cmpb	$9, %dil
	jbe	.Lsurf_back
	addq	$1, %rax
	movq	%rbp, %rdx
	subq	%rax, %rdx
	movq	%rax, 16(%rsp)
	movq	%rdx, 24(%rsp)
	leaq	1(%rdx), %rdi
	call	aalloc
	movq	%rax, 40(%rsp)
	movq	16(%rsp), %rsi
	addq	%r15, %rsi
	movq	24(%rsp), %rdx
	movq	%rax, %rdi
	call	memcpy@PLT
	movq	40(%rsp), %rax
	movq	24(%rsp), %rdx
	movb	$0, (%rax,%rdx)
	movq	%rax, %rdi
	call	surf_atof
	movq	56(%rsp), %r15
	movq	64(%rsp), %r14
	movq	72(%rsp), %rbp
	movq	88(%rsp), %rbx
	movsd	%xmm0, 48(%rsp)
	movl	$38, 32(%rsp)
	movq	$0, 40(%rsp)
	jmp	.L729
.Lsurf_notfrac:
	testb	%dl, %dl
	je	.L752
	movq	%rbp, src_i(%rip)
.L611:
	movl	$2, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rbx, 48(%rsp)
.L729:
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
	jmp	.L581
	.p2align 4,,10
	.p2align 3
.L737:
	addl	$1, 12(%rsp)
	movl	12(%rsp), %eax
	movl	%eax, line_no(%rip)
	jmp	.L581
	.p2align 4,,10
	.p2align 3
.L742:
	cmpq	%r14, %r13
	jnb	.L618
	movl	12(%rsp), %esi
	movq	%r13, %rbx
	movl	$1, %edi
	jmp	.L617
	.p2align 4,,10
	.p2align 3
.L619:
	cmpb	$10, %al
	leal	1(%rsi), %ecx
	movq	%rbp, %rbx
	cmove	%ecx, %esi
	cmove	%edi, %edx
.L622:
	cmpq	%r14, %rbx
	jnb	.L753
.L617:
	leaq	(%r15,%rbx), %rcx
	leaq	1(%rbx), %rbp
	movzbl	(%rcx), %eax
	cmpb	$34, %al
	je	.L754
	cmpb	$92, %al
	jne	.L619
	cmpq	%r14, %rbp
	jnb	.L755
	addq	$2, %rbx
	cmpb	$10, (%r15,%rbp)
	jne	.L622
	addl	$1, %esi
	movl	$1, %edx
	cmpq	%r14, %rbx
	jb	.L617
.L753:
	testb	%dl, %dl
	je	.L628
	movl	%esi, line_no(%rip)
.L628:
	movq	%rbx, src_i(%rip)
.L618:
	movl	12(%rsp), %esi
	leaq	.LC99(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L754:
	testb	%dl, %dl
	je	.L625
	movl	%esi, line_no(%rip)
.L625:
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
	je	.L756
.L627:
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	aalloc
	movq	%rax, %r9
	movzbl	0(%r13), %eax
	testb	%al, %al
	je	.L687
	movl	$1, %edx
	xorl	%edi, %edi
	movl	$9, %r11d
	jmp	.L634
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L630:
	movb	%al, -1(%r9,%rdx)
	movzbl	(%rsi), %eax
	movq	%rcx, %rdi
	testb	%al, %al
	je	.L757
.L690:
	addq	$1, %rdx
.L634:
	leaq	1(%rdi), %rcx
	leaq	0(%r13,%rcx), %rsi
	cmpb	$92, %al
	jne	.L630
	movzbl	(%rsi), %r10d
	testb	%r10b, %r10b
	je	.L630
	movl	$10, %eax
	cmpb	$110, %r10b
	je	.L633
	movl	$13, %eax			/* \\r was read as the letter r */
	cmpb	$114, %r10b
	je	.L633
	cmpb	$116, %r10b
	movl	%r10d, %eax
	cmove	%r11d, %eax
.L633:
	addq	$2, %rdi
	movb	%al, -1(%r9,%rdx)
	leaq	0(%r13,%rdi), %rsi
	movzbl	(%rsi), %eax
	testb	%al, %al
	jne	.L690
	.p2align 4
	.p2align 3
.L757:
	addq	%r9, %rdx
.L629:
	movb	$0, (%rdx)
	movl	$3, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L729
.L638:
	subl	$33, %ecx
	cmpb	$93, %cl
	ja	.L653
	leaq	.L655(%rip), %rsi
	movzbl	%cl, %ecx
	movslq	(%rsi,%rcx,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L655:
	.long	.L642-.L655
	.long	.L653-.L655
	.long	.L676-.L655
	.long	.L653-.L655
	.long	.L675-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L674-.L655
	.long	.L673-.L655
	.long	.L672-.L655
	.long	.L671-.L655
	.long	.L670-.L655
	.long	.L650-.L655
	.long	.L668-.L655
	.long	.L667-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L636-.L655
	.long	.L665-.L655
	.long	.L644-.L655
	.long	.L678-.L655
	.long	.L647-.L655
	.long	.L661-.L655
	.long	.L660-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L659-.L655
	.long	.L653-.L655
	.long	.L658-.L655
	.long	.L657-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L691-.L655
	.long	.L653-.L655
	.long	.L656-.L655
	.long	.L654-.L655
	.text
	.p2align 4,,10
	.p2align 3
.L745:
	cmpq	%r14, %r13
	jnb	.L638
	cmpb	$61, (%r15,%r13)
	je	.L758
.L642:
	movl	$34, %eax
	jmp	.L640
	.p2align 4,,10
	.p2align 3
.L746:
	cmpq	%r14, %r13
	jnb	.L644
	cmpb	$61, (%r15,%r13)
	je	.L645
.L644:
	movl	$21, %eax
	jmp	.L640
.L747:
	cmpq	%r14, %r13
	jnb	.L647
	cmpb	$61, (%r15,%r13)
	je	.L648
.L647:
	movl	$20, %eax
	jmp	.L640
.L670:
	movl	$10, %eax
	jmp	.L640
.L667:
	movl	$33, %eax
	jmp	.L640
.L668:
	movl	$13, %eax
	jmp	.L640
.L671:
	movl	$30, %eax
	jmp	.L640
.L672:
	movl	$32, %eax
	jmp	.L640
.L675:
	movl	$18, %eax
	jmp	.L640
.L676:
	movl	$15, %eax
	jmp	.L640
.L665:
	movl	$12, %eax
	jmp	.L640
.L661:
	movl	$16, %eax
	jmp	.L640
.L654:
	movl	$19, %eax
	jmp	.L640
.L656:
	movl	$7, %eax
	jmp	.L640
.L657:
	movl	$17, %eax
	jmp	.L640
.L658:
	movl	$9, %eax
	jmp	.L640
.L659:
	movl	$8, %eax
	jmp	.L640
.L660:
	movl	$14, %eax
	jmp	.L640
.L758:
	addq	$2, %rbp
	movl	$24, 32(%rsp)
	movq	%rbp, src_i(%rip)
	.p2align 4
	.p2align 3
.L730:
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
	jmp	.L581
.L645:
	addq	$2, %rbp
	movl	$25, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L648:
	addq	$2, %rbp
	movl	$26, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L752:
	movq	%r13, %rbp
	jmp	.L611
.L651:
	addq	$2, %rbp
	movl	$29, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L649:
	cmpl	$38, %ebx
	jne	.L652
	cmpq	%r14, %r13
	jnb	.L653
	cmpb	$38, (%r15,%r13)
	je	.L759
.L653:
	movl	12(%rsp), %esi
	movl	%ebx, %edx
	leaq	.LC100(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L652:
	cmpl	$124, %ebx
	jne	.L638
	cmpq	%r14, %r13
	jnb	.L653
	cmpb	$124, (%r15,%r13)
	jne	.Lsurf_bar
	addq	$2, %rbp
	movl	$36, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.Lsurf_bar:
	addq	$1, %rbp
	movl	$37, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L739:
	movq	src_i(%rip), %rcx
	cmpq	%r14, %rcx
	jnb	.L728
	movq	%rcx, %rax
	xorl	%edx, %edx
	jmp	.L587
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L589:
	addq	$1, %rax
	movl	$1, %edx
	cmpq	%rax, %r14
	je	.L760
	movq	%rax, %rbp
.L587:
	cmpb	$10, (%r15,%rax)
	jne	.L589
	testb	%dl, %dl
	je	.L692
	movq	%rbp, src_i(%rip)
	jmp	.L581
.L756:
	addl	$1, line_no(%rip)
	jmp	.L627
.L750:
	testb	$8, -1(%r9)
	je	.L736
	leaq	(%rbx,%rbx,4), %rdi
	movq	$-49, %rbx
	addq	%rdi, %rdi
	jmp	.L606
.L749:
	addq	$2, %rbp
	movl	$28, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L639:
	addq	$2, %rbp
	movl	$23, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L759:
	addq	$2, %rbp
	movl	$35, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L692:
	movq	%rcx, %rbp
	jmp	.L581
.L687:
	movq	%r9, %rdx
	jmp	.L629
.L760:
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
	jmp	.L579
.L674:
	.cfi_restore_state
	movl	$4, %eax
	jmp	.L640
.L691:
	movl	$6, %eax
	jmp	.L640
.L755:
	testb	%dl, %dl
	je	.L621
	movl	%esi, line_no(%rip)
.L621:
	movq	%rbp, src_i(%rip)
	jmp	.L618
.L673:
	movl	$5, %eax
	jmp	.L640
.L679:
	.cfi_restore 3
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movl	$1, 12(%rsp)
	jmp	.L579
	.cfi_endproc
.LFE33:
	.size	lex_all, .-lex_all
	.section	.rodata.str1.1
.LC101:
	.string	"compile cmp"
	.section	.rodata.str1.8
	.align 8
.LC102:
	.string	"compile: unsupported call/expr (use eval)"
.LCsi:
	.string	"str_int"
.LCsf:
	.string	"str_float"
.LCassert:
	.string	"assert"
.LCgrad:
	.string	"grad"
.LCjvp:
	.string	"jvp"
.LCget:
	.string	"get"
.LCwa:
	.string	"wrapping_add"
.LCws:
	.string	"wrapping_sub"
.LCwm:
	.string	"wrapping_mul"
.LCbc2:
	.string	"LYNBC002"
.LCautovm:
	.string	"/tmp/lyn_vm_auto.bc"
.LCbridge_vm:
	.string	"vm: compile gap → eval\n"
.LCmunder:
	.string	"_"
.LCscr:
	.string	"__scr"
.LCrange:
	.string	"range"
.LCloan:
	.string	"loan"
.LCstdin:
	.string	"/dev/stdin"
.LCkind:
	.string	"\"kind\""
.LCconf:
	.string	"\"confidence\""
.LCreply:
	.string	"\"reply\""
.LCbody:
	.string	"\"body\""
.LCfuel:
	.string	"\"fuel\""
.LCquantum:
	.string	"quantum"
.LClayered:
	.string	"layered-ir"
.LCqstatus:
	.string	"{\"backend\":\"sim\",\"qubits\":3,\"qpu_hw\":false,\"door\":\"qpu_submit\",\"evidence\":\"/tmp/lyn_qpu_evidence.json\"}\n"
.LClayers:
	.string	"agent\ntensor\ncpu\ndialect mlir.agent\ndialect mlir.tensor\ndialect mlir.cpu\n"
	.text
	.p2align 4
	.type	compile_expr, @function
compile_expr:
.LFB82:
	.cfi_startproc
	subq	$56, %rsp
	.cfi_def_cfa_offset 64
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	# kind 9 = Float lit → PUSH_F64 (op 23)
	cmpl	$9, (%rsi)
	je	.Lce_f64
	cmpl	$8, (%rsi)
	ja	.L844
	movl	(%rsi), %eax
	leaq	.L764(%rip), %rdx
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
.Lce_f64:
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lcef1
	testl	%eax, %eax
	jne	.Lcef2a
	movl	$256, %esi
	movl	$256, %eax
	jmp	.Lcef3
.Lcef2a:
	addl	%eax, %eax
	movslq	%eax, %rsi
.Lcef3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lcef1:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$23, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	8(%rbp), %rsi
	movq	8(%rsp), %rbx
	.cfi_restore 3
	movq	16(%rsp), %rbp
	.cfi_restore 6
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	jmp	em_i64
	.section	.rodata
	.align 4
	.align 4
.L764:
	.long	.L763-.L764
	.long	.L769-.L764
	.long	.L768-.L764
	.long	.L767-.L764
	.long	.L766-.L764
	.long	.L765-.L764
	.long	.L844-.L764
	.long	.L844-.L764
	.long	.L763-.L764
	.text
	.p2align 4,,10
	.p2align 3
.L763:
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	(%rdi), %rdi
	cmpl	%eax, %edx
	jl	.L783
	testl	%eax, %eax
	je	.L825
	addl	%eax, %eax
	movslq	%eax, %rsi
.L784:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L783:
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
.L844:
	.cfi_restore_state
	movq	%r12, 24(%rsp)
	.cfi_offset 12, -40
.L762:
	leaq	.LC102(%rip), %rdi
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
.L769:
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
	jl	.L775
	testl	%eax, %eax
	jne	.L850
	movl	$256, %esi
	movl	$256, %eax
.L776:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L775:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$2, (%rdi,%rdx)
	movl	24(%rbx), %eax
	movq	16(%rbp), %r14
	movq	16(%rbx), %r12
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L777
	movq	%r13, 32(%rsp)
	xorl	%ebp, %ebp
	.cfi_offset 13, -32
	movl	%eax, %r13d
	jmp	.L780
	.p2align 4,,10
	.p2align 3
.L778:
	addq	$1, %rbp
	cmpq	%rbp, %r13
	je	.L851
.L780:
	movq	(%r12,%rbp,8), %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L778
	movq	32(%rsp), %r13
	.cfi_restore 13
	movslq	%ebp, %rsi
.L779:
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
.L768:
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
	jle	.L852
	movq	16(%rsi), %r14
	movl	%eax, %r12d
	xorl	%ebp, %ebp
	jmp	.L787
	.p2align 4,,10
	.p2align 3
.L785:
	addq	$1, %rbp
	cmpq	%rbp, %r12
	je	.L853
.L787:
	movq	0(%r13,%rbp,8), %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L785
	movslq	%ebp, %rbp
.L786:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L791
	testl	%eax, %eax
	jne	.L854
	movl	$256, %esi
	movl	$256, %eax
.L792:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L791:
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
.L766:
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
	ja	.L793
	movzbl	%al, %eax
	leaq	CSWTCH.368(%rip), %rdx
	movzbl	(%rdx,%rax), %ebp
.L793:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L794
	testl	%eax, %eax
	jne	.L855
	movl	$256, %esi
	movl	$256, %eax
.L795:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L794:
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
.L765:
	.cfi_restore_state
	movq	48(%rsi), %rsi
	call	compile_expr
	movq	56(%rbp), %rsi
	movq	%rbx, %rdi
	call	compile_expr
	movzbl	64(%rbp), %eax
	subl	$33, %eax
	cmpb	$43, %al
	ja	.L797
	leaq	.L799(%rip), %rdx
	movzbl	%al, %eax
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L799:
	.long	.L804-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L803-.L799
	.long	.L802-.L799
	.long	.L801-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L800-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L798-.L799
	.text
	.p2align 4,,10
	.p2align 3
.L767:
	movq	%r12, 24(%rsp)
	movq	%r13, 32(%rsp)
	movq	%r14, 40(%rsp)
	.cfi_offset 12, -40
	movq	24(%rsi), %r12
	leaq	.LC17(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L817
	cmpl	$1, 40(%rbp)
	je	.L856
.L817:
	leaq	.LCsi(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmsf
	cmpl	$1, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmsie
	testl	%eax, %eax
	jne	.Lvmsie2
	movl	$256, %esi
	movl	$256, %eax
.Lvmsie3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmsie:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$20, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmsie2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmsie3
.Lvmsf:
	/* str_float → op 24 */
	leaq	.LCsf(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmassert
	cmpl	$1, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmsfe
	testl	%eax, %eax
	jne	.Lvmsfe2
	movl	$256, %esi
	movl	$256, %eax
.Lvmsfe3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmsfe:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$24, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmsfe2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmsfe3
.Lvmassert:
	/* assert(cond) → compile cond; op 25 */
	leaq	.LCassert(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmgrad
	cmpl	$1, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmase
	testl	%eax, %eax
	jne	.Lvmase2
	movl	$256, %esi
	movl	$256, %eax
.Lvmase3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmase:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$25, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmase2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmase3
.Lvmgrad:
	/* grad(fn,x) → compile x; op 26 + fn_index ; returns tangent Float */
	leaq	.LCgrad(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmjvp
	cmpl	$2, 40(%rbp)
	jne	.L762
	/* arg0 must be bare ident of user fn */
	movq	32(%rbp), %rax
	movq	(%rax), %rax
	cmpl	$2, (%rax)			/* ident? */
	jne	.L762
	movq	16(%rax), %rdi			/* name */
	call	find_fn
	testq	%rax, %rax
	je	.L762
	movq	%rax, vm_c_fn(%rip)
	/* compile x (arg1) */
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	/* resolve fn index */
	movq	vm_c_fn(%rip), %r8
	movq	fns(%rip), %r9
	xorl	%eax, %eax
.Lvmgi:
	cmpq	%r8, %r9
	je	.Lvmgf
	addq	$96, %r9
	addl	$1, %eax
	cmpl	nfns(%rip), %eax
	jl	.Lvmgi
	jmp	.L762
.Lvmgf:
	movslq	%eax, %rsi
	movq	%rsi, vm_c_fn(%rip)
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmge
	testl	%eax, %eax
	jne	.Lvmge2
	movl	$256, %esi
	movl	$256, %eax
.Lvmge3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmge:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$26, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	vm_c_fn(%rip), %rsi
	call	em_i64
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmge2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmge3
.Lvmjvp:
	/* jvp(fn,x,seed) → op 27 + fn_idx; returns list [y, dy] */
	leaq	.LCjvp(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmget
	cmpl	$3, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	(%rax), %rax
	cmpl	$2, (%rax)
	jne	.L762
	movq	16(%rax), %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L762
	movq	%rax, vm_c_fn(%rip)
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	16(%rax), %rsi
	call	compile_expr
	movq	vm_c_fn(%rip), %r8
	movq	fns(%rip), %r9
	xorl	%eax, %eax
.Lvmji:
	cmpq	%r8, %r9
	je	.Lvmjf
	addq	$96, %r9
	addl	$1, %eax
	cmpl	nfns(%rip), %eax
	jl	.Lvmji
	jmp	.L762
.Lvmjf:
	movslq	%eax, %rsi
	movq	%rsi, vm_c_fn(%rip)
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmje
	testl	%eax, %eax
	jne	.Lvmje2
	movl	$256, %esi
	movl	$256, %eax
.Lvmje3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmje:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$27, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	vm_c_fn(%rip), %rsi
	call	em_i64
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmje2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmje3
.Lvmget:
	/* get(list, idx) → op 28 */
	leaq	.LCget(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmw
	cmpl	$2, 40(%rbp)
	jne	.L762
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
	jl	.Lvmgte
	testl	%eax, %eax
	jne	.Lvmgte2
	movl	$256, %esi
	movl	$256, %eax
.Lvmgte3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmgte:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$28, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmgte2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmgte3
.Lvmw:
	leaq	.LCwa(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmw2
	movl	$3, %r13d
	jmp	.Lvmwgo
.Lvmw2:
	leaq	.LCws(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmw3
	movl	$4, %r13d
	jmp	.Lvmwgo
.Lvmw3:
	leaq	.LCwm(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmuser
	movl	$5, %r13d
.Lvmwgo:
	cmpl	$2, 40(%rbp)
	jne	.L762
	movl	%r13d, vm_c_op(%rip)
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	movl	vm_c_op(%rip), %r13d
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmwe
	testl	%eax, %eax
	jne	.Lvmwe2
	movl	$256, %esi
	movl	$256, %eax
.Lvmwe3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmwe:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	%r13b, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmwe2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmwe3
.Lvmuser:
	movq	%r12, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.Lvmcat
	movq	%rax, vm_c_fn(%rip)
	movl	$0, vm_c_i(%rip)
	movl	40(%rbp), %eax
	testl	%eax, %eax
	jle	.Lvmua
.Lvmul:
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movslq	vm_c_i(%rip), %rcx
	movq	(%rax,%rcx,8), %rsi
	call	compile_expr
	addl	$1, vm_c_i(%rip)
	movl	40(%rbp), %eax
	cmpl	%eax, vm_c_i(%rip)
	jl	.Lvmul
.Lvmua:
	# fn index
	movq	vm_c_fn(%rip), %r8
	movq	fns(%rip), %r9
	xorl	%eax, %eax
.Lvmui:
	cmpq	%r8, %r9
	je	.Lvmuf
	addq	$96, %r9
	addl	$1, %eax
	cmpl	nfns(%rip), %eax
	jl	.Lvmui
	jmp	.L762
.Lvmuf:
	movslq	%eax, %rsi
	movq	%rsi, vm_c_fn(%rip)
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmue
	testl	%eax, %eax
	jne	.Lvmue2
	movl	$256, %esi
	movl	$256, %eax
.Lvmue3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmue:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$21, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	vm_c_fn(%rip), %rsi
	call	em_i64
	movslq	40(%rbp), %rsi
	movq	%rbx, %rdi
	call	em_i64
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmue2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmue3
.Lvmcat:
	leaq	.LC27(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L762
	cmpl	$2, 40(%rbp)
	jne	.L762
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
	jl	.L820
	testl	%eax, %eax
	je	.L836
	addl	%eax, %eax
	movslq	%eax, %rsi
.L821:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L820:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$8, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
	jmp	.L761c
.L761:
	movq	8(%rsp), %rbx
	.cfi_restore 3
	movq	16(%rsp), %rbp
	.cfi_restore 6
	addq	$56, %rsp
	.cfi_def_cfa_offset 8
	ret
.L761c:
	movq	32(%rsp), %r13
	movq	40(%rsp), %r14
	jmp	.L761
	.p2align 4,,10
	.p2align 3
.L851:
	.cfi_def_cfa_offset 64
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	32(%rsp), %r13
	.cfi_restore 13
.L777:
	movl	28(%rbx), %eax
	cmpl	%eax, %r15d
	jl	.L781
	testl	%eax, %eax
	je	.L824
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$3, %rsi
.L782:
	movl	%eax, 28(%rbx)
	movq	%r12, %rdi
	call	fe_realloc
	movl	24(%rbx), %r15d
	movq	%rax, 16(%rbx)
	movq	%rax, %r12
.L781:
	movslq	%r15d, %rsi
	leal	1(%r15), %eax
	movq	%r14, (%r12,%rsi,8)
	movl	%eax, 24(%rbx)
	jmp	.L779
	.p2align 4,,10
	.p2align 3
.L825:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L784
	.p2align 4,,10
	.p2align 3
.L836:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L821
	.p2align 4,,10
	.p2align 3
.L853:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$63, %r15d
	jg	.L857
.L789:
	movslq	%r15d, %rbp
	leal	1(%r15), %r12d
	movq	%r14, 0(%r13,%rbp,8)
	movl	%r12d, 40(%rbx)
	jmp	.L786
.L797:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC101(%rip), %rdi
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
.L850:
	.cfi_restore 13
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L776
	.p2align 4,,10
	.p2align 3
.L855:
	.cfi_restore 12
	.cfi_restore 14
	.cfi_restore 15
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L795
	.p2align 4,,10
	.p2align 3
.L854:
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L792
	.p2align 4,,10
	.p2align 3
.L856:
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
	jl	.L818
	testl	%eax, %eax
	je	.L835
	addl	%eax, %eax
	movslq	%eax, %rsi
.L819:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L818:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$7, (%rdi,%rdx)
	movq	24(%rsp), %r12
	.cfi_restore 12
	jmp	.L761c
.L798:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L813
	testl	%eax, %eax
	je	.L833
	addl	%eax, %eax
	movslq	%eax, %rsi
.L814:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L813:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$15, (%rdi,%rdx)
	jmp	.L761
.L804:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L807
	testl	%eax, %eax
	je	.L830
	addl	%eax, %eax
	movslq	%eax, %rsi
.L808:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L807:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$12, (%rdi,%rdx)
	jmp	.L761
.L800:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L815
	testl	%eax, %eax
	je	.L834
	addl	%eax, %eax
	movslq	%eax, %rsi
.L816:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L815:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$16, (%rdi,%rdx)
	jmp	.L761
.L801:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L811
	testl	%eax, %eax
	je	.L832
	addl	%eax, %eax
	movslq	%eax, %rsi
.L812:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L811:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$14, (%rdi,%rdx)
	jmp	.L761
.L802:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L805
	testl	%eax, %eax
	je	.L829
	addl	%eax, %eax
	movslq	%eax, %rsi
.L806:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L805:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$11, (%rdi,%rdx)
	jmp	.L761
.L803:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L809
	testl	%eax, %eax
	je	.L831
	addl	%eax, %eax
	movslq	%eax, %rsi
.L810:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L809:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$13, (%rdi,%rdx)
	jmp	.L761
	.p2align 4,,10
	.p2align 3
.L824:
	.cfi_offset 12, -40
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	$256, %esi
	movl	$32, %eax
	jmp	.L782
.L852:
	.cfi_offset 13, -32
	testq	%r13, %r13
	jne	.L845
	movl	$8, %esi
	movl	$64, %edi
	call	fe_calloc
	movq	%rax, 32(%rbx)
	movq	%rax, %r13
.L845:
	movq	16(%rbp), %r14
	jmp	.L789
.L830:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L808
.L834:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L816
.L832:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L812
.L829:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L806
.L831:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L810
.L833:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L814
.L835:
	.cfi_offset 12, -40
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L819
.L857:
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
.LC103:
	.string	"locals"
	.section	.rodata.str1.8
	.align 8
.LC104:
	.string	"compile: stmt kind %d use eval"
	.text
	.p2align 4
	.type	compile_stmts, @function
compile_stmts:
.LFB84:
	.cfi_startproc
	testl	%edx, %edx
	jle	.L942
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movl	%edx, %edx
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	salq	$7, %rdx
	leaq	.L862(%rip), %r14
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
.L913:
	movl	0(%rbp), %esi
	cmpl	$7, %esi
	ja	.L860
	movslq	(%r14,%rsi,4), %rax
	addq	%r14, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L862:
	.long	.L864-.L862
	.long	.L865-.L862
	.long	.L865-.L862
	.long	.L864-.L862
	.long	.L863-.L862
	.long	.L861-.L862
	.long	.Lvmmatch-.L862
	.long	.Lvmfor-.L862
	.text
	.p2align 4,,10
	.p2align 3
.L865:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movq	8(%rbp), %rax
	movq	32(%r13), %r15
	movq	%rax, 8(%rsp)
	movl	40(%r13), %eax
	movl	%eax, 28(%rsp)
	testl	%eax, %eax
	jle	.L866
	movl	%eax, %ebx
	xorl	%r12d, %r12d
	jmp	.L869
	.p2align 4,,10
	.p2align 3
.L867:
	addq	$1, %r12
	cmpq	%r12, %rbx
	je	.L946
.L869:
	movq	(%r15,%r12,8), %rdi
	movq	8(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L867
	movslq	%r12d, %rbx
.L868:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L874
	testl	%eax, %eax
	je	.L914
	addl	%eax, %eax
	movslq	%eax, %rsi
.L875:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L874:
	leal	1(%rdx), %eax
	xorl	%r12d, %r12d
	movl	%eax, 8(%r13)
	movb	$18, (%rdi,%rdx)
	jmp	.L878
	.p2align 4,,10
	.p2align 3
.L947:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L877:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L876:
	leal	1(%rdx), %eax
	addl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	%r15b, (%rdi,%rdx)
	cmpl	$64, %r12d
	je	.L879
.L878:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	%rbx, %r15
	movl	%r12d, %ecx
	movq	0(%r13), %rdi
	sarq	%cl, %r15
	cmpl	%eax, %edx
	jl	.L876
	testl	%eax, %eax
	jne	.L947
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L877
	.p2align 4,,10
	.p2align 3
.L864:
	movq	16(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movl	0(%rbp), %edx
	testl	%edx, %edx
	jne	.L879
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	jne	.L948
.L880:
	movq	24(%rax), %rdi
	leaq	.LC17(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L949
	.p2align 4
	.p2align 3
.L879:
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L913
.L956:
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
.L861:
	.cfi_restore_state
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	movslq	8(%r13), %r15
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L899
	testl	%eax, %eax
	je	.L922
	addl	%eax, %eax
	movslq	%eax, %rsi
.L900:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L899:
	leal	1(%rdx), %eax
	movl	$8, %r12d
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L904
	.p2align 4,,10
	.p2align 3
.L950:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L902:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L901:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %r12d
	je	.L903
	movslq	8(%r13), %rdx
.L904:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L901
	testl	%eax, %eax
	jne	.L950
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L902
	.p2align 4,,10
	.p2align 3
.L863:
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L885
	testl	%eax, %eax
	je	.L918
	addl	%eax, %eax
	movslq	%eax, %rsi
.L886:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L885:
	leal	1(%rdx), %eax
	movl	$8, %ebx
	movl	%eax, 8(%r13)
	movb	$10, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movslq	%r12d, %rdx
	jmp	.L890
	.p2align 4,,10
	.p2align 3
.L951:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L888:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L887:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	subl	$1, %ebx
	je	.L889
	movslq	8(%r13), %rdx
.L890:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L887
	testl	%eax, %eax
	jne	.L951
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L888
	.p2align 4,,10
	.p2align 3
.L946:
	cmpl	$63, 28(%rsp)
	jg	.L952
.L871:
	movslq	28(%rsp), %rbx
	movq	8(%rsp), %rcx
	movq	%rcx, (%r15,%rbx,8)
	leal	1(%rbx), %r15d
	movl	%r15d, 40(%r13)
	jmp	.L868
	.p2align 4,,10
	.p2align 3
.L889:
	movl	$1, vm_keep(%rip)
	movl	40(%rbp), %edx
	movq	32(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L953
.L891:
	leal	1(%rdx), %eax
	movl	$8, %r15d
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %rbx
	movslq	%ebx, %rdx
	jmp	.L895
	.p2align 4,,10
	.p2align 3
.L955:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L894:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L893:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$0, (%rdi,%rdx)
	movslq	8(%r13), %rdx
	subl	$1, %r15d
	je	.L954
.L895:
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%edx, %eax
	jg	.L893
	testl	%eax, %eax
	jne	.L955
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L894
	.p2align 4,,10
	.p2align 3
.L953:
	testl	%eax, %eax
	je	.L920
	addl	%eax, %eax
	movslq	%eax, %rsi
.L892:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L891
	.p2align 4,,10
	.p2align 3
.L954:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L896:
	movq	0(%r13), %rax
	movq	%rdx, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L896
	movq	48(%rbp), %rsi
	testq	%rsi, %rsi
	je	.L897
	movl	$1, vm_keep(%rip)
	movl	56(%rbp), %edx
	movq	%r13, %rdi
	call	compile_stmts
.L897:
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L898:
	movl	%r15d, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdx
	addl	$8, %r15d
	sarq	%cl, %rdx
	movb	%dl, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %r15d
	jne	.L898
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L913
	jmp	.L956
	.p2align 4,,10
	.p2align 3
.L903:
	movl	$0, vm_keep(%rip)
	movl	72(%rbp), %edx
	movq	64(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	movl	$1, vm_keep(%rip)
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jge	.L957
.L905:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$9, (%rdi,%rdx)
	movslq	8(%r13), %r12
	movl	$8, %edx
	movslq	%r12d, %rax
	jmp	.L910
	.p2align 4,,10
	.p2align 3
.L958:
	addl	%ecx, %ecx
	movslq	%ecx, %rsi
.L908:
	movl	%ecx, 12(%r13)
	movl	%edx, 8(%rsp)
	call	fe_realloc
	movl	8(%rsp), %edx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	movslq	8(%r13), %rax
.L907:
	leal	1(%rax), %ecx
	movl	%ecx, 8(%r13)
	movb	$0, (%rdi,%rax)
	subl	$1, %edx
	je	.L909
	movslq	8(%r13), %rax
.L910:
	movl	12(%r13), %ecx
	movq	0(%r13), %rdi
	cmpl	%eax, %ecx
	jg	.L907
	testl	%ecx, %ecx
	jne	.L958
	movl	$256, %esi
	movl	$256, %ecx
	jmp	.L908
	.p2align 4,,10
	.p2align 3
.L957:
	testl	%eax, %eax
	je	.L924
	addl	%eax, %eax
	movslq	%eax, %rsi
.L906:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
	jmp	.L905
	.p2align 4,,10
	.p2align 3
.L909:
	xorl	%ecx, %ecx
	.p2align 5
	.p2align 4
	.p2align 3
.L911:
	movq	0(%r13), %rax
	movq	%r15, %rsi
	sarq	%cl, %rsi
	addl	$8, %ecx
	movb	%sil, (%rax,%r12)
	addq	$1, %r12
	cmpl	$64, %ecx
	jne	.L911
	movslq	8(%r13), %rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L912:
	movl	%edx, %ecx
	movq	0(%r13), %rax
	movq	%rsi, %rdi
	addl	$8, %edx
	sarq	%cl, %rdi
	movb	%dil, (%rax,%rbx)
	addq	$1, %rbx
	cmpl	$64, %edx
	jne	.L912
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L913
	jmp	.L956
	.p2align 4,,10
	.p2align 3
.L924:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L906
	.p2align 4,,10
	.p2align 3
.L920:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L892
	.p2align 4,,10
	.p2align 3
.L922:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L900
	.p2align 4,,10
	.p2align 3
.L914:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L875
	.p2align 4,,10
	.p2align 3
.L918:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L886
	.p2align 4,,10
	.p2align 3
.L948:
	cmpl	$0, vm_keep(%rip)
	je	.L948p
	leaq	128(%rbp), %rax
	cmpq	16(%rsp), %rax
	je	.L879
.L948p:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L881
	testl	%eax, %eax
	jne	.L959
	movl	$256, %esi
	movl	$256, %eax
.L882:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L881:
	leal	1(%rdx), %eax
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	movl	0(%rbp), %eax
	testl	%eax, %eax
	jne	.L879
	movq	16(%rbp), %rax
	cmpl	$3, (%rax)
	je	.L880
	subq	$-128, %rbp
	cmpq	16(%rsp), %rbp
	jne	.L913
	jmp	.L956
.L949:
	cmpl	$0, vm_keep(%rip)
	je	.L949p
	leaq	128(%rbp), %rax
	cmpq	16(%rsp), %rax
	je	.L879
.L949p:
	movslq	8(%r13), %rdx
	movl	12(%r13), %eax
	movq	0(%r13), %rdi
	cmpl	%eax, %edx
	jl	.L883
	testl	%eax, %eax
	jne	.L960
	movl	$256, %esi
	movl	$256, %eax
.L884:
	movl	%eax, 12(%r13)
	call	fe_realloc
	movslq	8(%r13), %rdx
	movq	%rax, 0(%r13)
	movq	%rax, %rdi
.L883:
	leal	1(%rdx), %eax
	subq	$-128, %rbp
	movl	%eax, 8(%r13)
	movb	$19, (%rdi,%rdx)
	cmpq	16(%rsp), %rbp
	jne	.L913
	jmp	.L956
.L959:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L882
.Lvmmatch:
	.cfi_def_cfa_offset 96
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	pushq	%r12
	pushq	%r14
	pushq	%r15
	movq	24(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movq	%r13, %rdi
	leaq	.LCscr(%rip), %rsi
	call	vm_local
	movl	%eax, %ebx
	movq	%r13, %rdi
	movl	$18, %esi
	call	vm_op
	movq	%r13, %rdi
	movslq	%ebx, %rsi
	call	em_i64
	movl	104(%rbp), %r12d
	xorl	%r14d, %r14d
	movq	$0, 32(%rsp)
	movl	$0, 56(%rsp)
.Lvmar:
	cmpl	%r12d, %r14d
	jge	.Lvmend
	movq	80(%rbp), %rax
	movslq	%r14d, %rcx
	movq	(%rax,%rcx,8), %r15
	movl	(%r15), %eax
	cmpl	$2, %eax
	jne	.Lvmint
	movq	16(%r15), %rdi
	leaq	.LCmunder(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lvmbody
.Lvmint:
	cmpl	$0, (%r15)
	jne	.Lvmnext
	movq	%r13, %rdi
	movl	$17, %esi
	call	vm_op
	movq	%r13, %rdi
	movslq	%ebx, %rsi
	call	em_i64
	movq	%r13, %rdi
	movq	%r15, %rsi
	call	compile_expr
	movq	%r13, %rdi
	movl	$11, %esi
	call	vm_op
	movq	%r13, %rdi
	movl	$10, %esi
	call	vm_op
	movslq	8(%r13), %rax
	movq	%rax, %rcx
	movl	$8, %edx
.Lvmz:
	movq	%r13, %rdi
	xorl	%esi, %esi
	pushq	%rcx
	pushq	%rdx
	call	vm_op
	popq	%rdx
	popq	%rcx
	subl	$1, %edx
	jne	.Lvmz
	movq	%rcx, 32(%rsp)
.Lvmbody:
	movl	$0, vm_keep(%rip)
	movq	96(%rbp), %rax
	movslq	%r14d, %rcx
	movl	(%rax,%rcx,4), %edx
	movq	88(%rbp), %rax
	movq	(%rax,%rcx,8), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	cmpl	$2, (%r15)
	jne	.Lvmb2
	movq	16(%r15), %rdi
	leaq	.LCmunder(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lvmnext
.Lvmb2:
	movq	%r13, %rdi
	movl	$9, %esi
	call	vm_op
	movslq	8(%r13), %rax
	# record end-jmp patch slot
	movl	56(%rsp), %edx
	cmpl	$7, %edx
	jg	.Lvmnext
	leaq	40(%rsp), %rdi
	# use heap list via vm_c scratch: store at a small array in .bss via vm_p*
	movslq	%edx, %rdx
	leaq	vm_p0(%rip), %rdi
	movq	%rax, (%rdi,%rdx,8)
	addl	$1, 56(%rsp)
	movl	$8, %edx
.Lvmj:
	movq	%r13, %rdi
	xorl	%esi, %esi
	pushq	%rdx
	call	vm_op
	popq	%rdx
	subl	$1, %edx
	jne	.Lvmj
	# patch jz of this arm to next
	movq	32(%rsp), %rdi
	movslq	8(%r13), %rsi
	movq	0(%r13), %rax
	xorl	%ecx, %ecx
.Lvmp:
	movq	%rsi, %rdx
	sarq	%cl, %rdx
	movb	%dl, (%rax,%rdi)
	addq	$1, %rdi
	addl	$8, %ecx
	cmpl	$64, %ecx
	jne	.Lvmp
.Lvmnext:
	addl	$1, %r14d
	jmp	.Lvmar
.Lvmend:
	movslq	8(%r13), %rsi
	movl	56(%rsp), %edx
	xorl	%r14d, %r14d
.Lvmpe:
	cmpl	%edx, %r14d
	jge	.Lvmrest
	movslq	%r14d, %rax
	leaq	vm_p0(%rip), %rdi
	movq	(%rdi,%rax,8), %rdi
	movq	0(%r13), %rax
	xorl	%ecx, %ecx
.Lvmp2:
	movq	%rsi, %r8
	sarq	%cl, %r8
	movb	%r8b, (%rax,%rdi)
	addq	$1, %rdi
	addl	$8, %ecx
	cmpl	$64, %ecx
	jne	.Lvmp2
	addl	$1, %r14d
	jmp	.Lvmpe

.Lvmfor:
	pushq	%r12
	pushq	%r14
	pushq	%r15
	movq	120(%rbp), %r15
	movl	(%r15), %eax
	cmpl	$7, %eax
	je	.Lvmfl
	cmpl	$3, %eax
	jne	.L860
	movq	24(%r15), %rdi
	leaq	.LCrange(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L860
	cmpl	$2, 40(%r15)
	jne	.L860
	movq	32(%r15), %rax
	movq	(%rax), %rsi
	cmpl	$0, (%rsi)
	jne	.L860
	movq	8(%rax), %rdi
	cmpl	$0, (%rdi)
	jne	.L860
	movq	8(%rsi), %r12
	movq	8(%rdi), %r14
.Lvmfr:
	cmpq	%r14, %r12
	jge	.Lvmrest
	movq	%r13, %rdi
	movl	$1, %esi
	call	vm_op
	movq	%r13, %rdi
	movq	%r12, %rsi
	call	em_i64
	movq	112(%rbp), %rsi
	movq	%r13, %rdi
	call	vm_local
	movq	%r13, %rdi
	movl	$18, %esi
	pushq	%rax
	call	vm_op
	popq	%rsi
	movq	%r13, %rdi
	call	em_i64
	movl	$0, vm_keep(%rip)
	movl	72(%rbp), %edx
	movq	64(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	addq	$1, %r12
	jmp	.Lvmfr
.Lvmfl:
	movl	80(%r15), %r12d
	xorl	%r14d, %r14d
.Lvmfli:
	cmpl	%r12d, %r14d
	jge	.Lvmrest
	movq	72(%r15), %rax
	movslq	%r14d, %rcx
	movq	(%rax,%rcx,8), %rsi
	movq	%r13, %rdi
	call	compile_expr
	movq	112(%rbp), %rsi
	movq	%r13, %rdi
	call	vm_local
	movq	%r13, %rdi
	movl	$18, %esi
	pushq	%rax
	call	vm_op
	popq	%rsi
	movq	%r13, %rdi
	call	em_i64
	movl	$0, vm_keep(%rip)
	movl	72(%rbp), %edx
	movq	64(%rbp), %rsi
	movq	%r13, %rdi
	call	compile_stmts
	addl	$1, %r14d
	jmp	.Lvmfli
.Lvmrest:
	popq	%r15
	popq	%r14
	popq	%r12
	jmp	.L879

.L942:
	.cfi_def_cfa_offset 8
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	ret
.L866:
	.cfi_def_cfa_offset 96
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	testq	%r15, %r15
	jne	.L871
	movl	$8, %esi
	movl	$64, %edi
	call	fe_calloc
	movq	%rax, 32(%r13)
	movq	%rax, %r15
	jmp	.L871
.L960:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L884
.L860:
	leaq	.LC104(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L952:
	leaq	.LC103(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE84:
	.size	compile_stmts, .-compile_stmts

	# seed param names as locals 0..n-1
	.type	vm_seed_params, @function
vm_seed_params:
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbp
	movq	%rsi, %rbx
	movl	$0, 40(%rbp)
	movl	32(%rbx), %r12d
	xorl	%ecx, %ecx
.Lvsp:
	cmpl	%r12d, %ecx
	jge	.Lvsp0
	cmpl	$0, 40(%rbp)
	jne	.Lvsp1
	movq	32(%rbp), %rdi
	testq	%rdi, %rdi
	jne	.Lvsp1
	pushq	%rcx
	movl	$64, %edi
	movl	$8, %esi
	call	fe_calloc
	popq	%rcx
	movq	%rax, 32(%rbp)
.Lvsp1:
	movq	32(%rbp), %rdi
	movq	24(%rbx), %rax
	movslq	%ecx, %rdx
	movq	%rdx, %r8
	salq	$4, %rdx
	movq	(%rax,%rdx), %rax
	movq	%rax, (%rdi,%r8,8)
	addl	$1, %ecx
	movl	%ecx, 40(%rbp)
	jmp	.Lvsp
.Lvsp0:
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	vm_seed_params, .-vm_seed_params

	.type	vm_em_ret, @function
vm_em_ret:
	pushq	%rbx
	movq	%rdi, %rbx
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lver
	testl	%eax, %eax
	leal	(%rax,%rax), %esi
	movl	$256, %eax
	cmove	%eax, %esi
	movl	%esi, %eax
	movslq	%esi, %rsi
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lver:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$22, (%rdi,%rdx)
	popq	%rbx
	ret
	.size	vm_em_ret, .-vm_em_ret

	.type	vm_op, @function
vm_op:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	vm_op_body
	ret
vm_op_body:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	%esi, %r8d
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmo
	testl	%eax, %eax
	leal	(%rax,%rax), %esi
	movl	$256, %eax
	cmove	%eax, %esi
	movl	%esi, %eax
	movslq	%esi, %rsi
	movl	%eax, 12(%rbx)
	pushq	%r8
	call	fe_realloc
	popq	%r8
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmo:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	%r8b, (%rdi,%rdx)
	popq	%rbx
	ret
	.size	vm_op, .-vm_op

	.type	vm_local, @function
vm_local:
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbp
	movq	%rsi, %rbx
	movl	40(%rbp), %r12d
	xorl	%ecx, %ecx
	movq	32(%rbp), %r8
	testl	%r12d, %r12d
	jle	.Lvln
.Lvll:
	movq	(%r8,%rcx,8), %rdi
	movq	%rbx, %rsi
	pushq	%rcx
	pushq	%r8
	call	qcmp
	popq	%r8
	popq	%rcx
	testl	%eax, %eax
	je	.Lvlok
	addl	$1, %ecx
	cmpl	%r12d, %ecx
	jl	.Lvll
.Lvln:
	cmpl	$63, %r12d
	jg	.Lvldie
	testq	%r8, %r8
	jne	.Lvla
	movl	$64, %edi
	movl	$8, %esi
	call	fe_calloc
	movq	%rax, 32(%rbp)
	movq	%rax, %r8
.Lvla:
	movslq	%r12d, %rcx
	movq	%rbx, (%r8,%rcx,8)
	leal	1(%r12), %eax
	movl	%eax, 40(%rbp)
	movl	%r12d, %eax
	jmp	.Lvlx
.Lvlok:
	movl	%ecx, %eax
.Lvlx:
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
.Lvldie:
	leaq	.LC103(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	vm_local, .-vm_local

	# compile all fns → LYNBC002 file. rdi=out path
	.globl	compile_v2_file
	.type	compile_v2_file, @function
compile_v2_file:
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$88, %rsp
	movq	%rdi, 64(%rsp)
	movl	$12, %ecx
	xorl	%eax, %eax
	leaq	(%rsp), %rdi
	rep stosl
	movl	nfns(%rip), %r15d
	movl	%r15d, %edi
	movl	$16, %esi
	call	fe_calloc
	movq	%rax, 48(%rsp)
	xorl	%r14d, %r14d
	movl	$-1, 56(%rsp)
.Lcvf:
	cmpl	%r15d, %r14d
	jge	.Lcvw
	# reset code buf keep string table
	movq	(%rsp), %rdi
	call	fe_free
	movq	$0, (%rsp)
	movl	$0, 8(%rsp)
	movl	$0, 12(%rsp)
	movq	32(%rsp), %rdi
	call	fe_free
	movq	$0, 32(%rsp)
	movl	$0, 40(%rsp)
	movq	fns(%rip), %rbp
	movslq	%r14d, %rax
	imulq	$96, %rax, %rax
	addq	%rax, %rbp
	movq	8(%rbp), %rdi
	leaq	.LC85(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lcvn
	movl	%r14d, 56(%rsp)
.Lcvn:
	movq	%rsp, %rdi
	movq	%rbp, %rsi
	call	vm_seed_params
	movl	$1, vm_keep(%rip)
	movl	88(%rbp), %edx
	movq	80(%rbp), %rsi
	movq	%rsp, %rdi
	call	compile_stmts
	movq	%rsp, %rdi
	call	vm_em_ret
	movq	48(%rsp), %rbx
	movslq	%r14d, %rax
	salq	$4, %rax
	movl	32(%rbp), %edx
	movl	%edx, (%rbx,%rax)
	movl	8(%rsp), %edx
	movl	%edx, 4(%rbx,%rax)
	movq	(%rsp), %rdx
	movq	%rdx, 8(%rbx,%rax)
	movq	$0, (%rsp)
	addl	$1, %r14d
	jmp	.Lcvf
.Lcvw:
	cmpl	$0, 56(%rsp)
	jge	.Lcvw2
	leaq	.LC247(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Lcvw2:
	movq	64(%rsp), %rdi
	leaq	.LC184(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.Lcvdie
	movq	%rbx, %rcx
	movl	$8, %edx
	movl	$1, %esi
	leaq	.LCbc2(%rip), %rdi
	call	fwrite@PLT
	movl	24(%rsp), %eax
	movl	%eax, 60(%rsp)
	leaq	60(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fwrite@PLT
	xorl	%r12d, %r12d
.Lcvs:
	cmpl	24(%rsp), %r12d
	jge	.Lcvf2
	movq	16(%rsp), %rax
	movq	(%rax,%r12,8), %rdi
	call	strlen@PLT
	movl	%eax, 60(%rsp)
	leaq	60(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fwrite@PLT
	movq	16(%rsp), %rax
	movl	60(%rsp), %edx
	movq	(%rax,%r12,8), %rdi
	movq	%rbx, %rcx
	movl	$1, %esi
	call	fwrite@PLT
	addl	$1, %r12d
	jmp	.Lcvs
.Lcvf2:
	movl	%r15d, 60(%rsp)
	leaq	60(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fwrite@PLT
	xorl	%r12d, %r12d
.Lcvwf:
	cmpl	%r15d, %r12d
	jge	.Lcve
	movq	48(%rsp), %rax
	movslq	%r12d, %rcx
	salq	$4, %rcx
	addq	%rax, %rcx
	movq	%rcx, 40(%rsp)
	leaq	(%rcx), %rdi
	movq	%rbx, %rdx
	# nparams
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	movq	40(%rsp), %rdi
	call	fwrite@PLT
	movq	40(%rsp), %rdi
	addq	$4, %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fwrite@PLT
	movq	40(%rsp), %rax
	movl	4(%rax), %edx
	movq	8(%rax), %rdi
	movq	%rbx, %rcx
	movl	$1, %esi
	call	fwrite@PLT
	addl	$1, %r12d
	jmp	.Lcvwf
.Lcve:
	leaq	56(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fwrite@PLT
	movq	%rbx, %rdi
	call	fclose@PLT
	addq	$88, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
.Lcvdie:
	leaq	.LC12(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	compile_v2_file, .-compile_v2_file
	.section	.rodata.str1.1
.LC105:
	.string	"line %d: ident"
.LC106:
	.string	"Unit"
.LC107:
	.string	"Int"
.LC108:
	.string	"Str"
.LC109:
	.string	"Bool"
.LC110:
	.string	"Float"
.LC111:
	.string	"List"
.LC112:
	.string	"line %d: expected %d got %d"
	.text
	.p2align 4
	.type	parse_ty, @function
	.globl	parse_ty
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
	jne	.L1004
	movq	8(%rax), %rbx
	leal	1(%r13), %eax
	movl	%eax, tp(%rip)
	movzbl	(%rbx), %r15d
	cmpl	$85, %r15d
	jne	.L964
	cmpb	$0, 1(%rbx)
	jne	.L964
.L966:
	xorl	%r12d, %r12d
	.L961:
	pushq	%r12
	call	surf_ty_args
	popq	%r12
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
.L964:
	.cfi_restore_state
	leaq	.LC106(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L966
	cmpl	$73, %r15d
	jne	.L968
	cmpb	$0, 1(%rbx)
	je	.L961
.L968:
	leaq	.LC107(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L961
	cmpl	$83, %r15d
	jne	.L971
	cmpb	$0, 1(%rbx)
	je	.L972
.L971:
	leaq	.LC108(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L972
	cmpl	$66, %r15d
	jne	.L974
	cmpb	$0, 1(%rbx)
	je	.L975
.L974:
	leaq	.LC109(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L975
	cmpl	$70, %r15d
	jne	.L977
	cmpb	$0, 1(%rbx)
	jne	.L977
.L978:
	movl	$4, %r12d
	jmp	.L961
	.p2align 4,,10
	.p2align 3
.L977:
	leaq	.LC110(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L978
	cmpl	$76, %r15d
	jne	.L984
	cmpb	$0, 1(%rbx)
	je	.L980
.L984:
	leaq	.LC111(%rip), %rsi
	movq	%rbx, %rdi
	movl	$6, %r12d
	call	qcmp
	testl	%eax, %eax
	jne	.L961
.L980:
	cmpl	$8, 32(%r14,%rbp)
	je	.L1005
.L981:
	movl	$5, %r12d
	jmp	.L961
	.p2align 4,,10
	.p2align 3
.L972:
	movl	$2, %r12d
	jmp	.L961
	.p2align 4,,10
	.p2align 3
.L975:
	movl	$3, %r12d
	jmp	.L961
.L1005:
	addl	$2, %r13d
	movl	%r13d, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %r14
	movl	(%r14), %ecx
	cmpl	$9, %ecx
	jne	.L1006
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L981
.L1004:
	movl	24(%rax), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1006:
	movl	24(%r14), %esi
	movl	$9, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE45:
	.size	parse_ty, .-parse_ty
	.section	.rodata.str1.1
.LC115:
	.string	"true"
.LC117:
	.string	"false"
.LC119:
	.string	"line %d: expr"
	.text
	.p2align 4
	.globl	parse_primary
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
	je	.L1008
	cmpl	$3, %ecx
	je	.L1042
	leaq	.LC115(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1043
	leaq	.LC117(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1044
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	leaq	0(%rbp,%rdx), %rsi
	movl	(%rsi), %eax
	cmpl	$8, %eax
	je	.L1045
	cmpl	$1, %eax
	je	.L1046
	cmpl	$4, %eax
	je	.L1047
	call	surf_primary_extra
	testq	%rax, %rax
	je	.Lsurf_prim_die
	movq	%rax, %rbx
	jmp	.L1007
.Lsurf_prim_die:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	24(%rdx), %esi
	leaq	.LC119(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
	.p2align 4,,10
	.p2align 3
.L1043:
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
.L1007:
	movq	%rbx, %rdi
	call	surf_postfix
	movq	%rax, %rbx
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
.L1008:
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
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1042:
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
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1044:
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
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1045:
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
	je	.L1048
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	movl	$32, %esi
	.cfi_offset 14, -24
	movl	$4, %r14d
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	xorl	%r15d, %r15d
.L1015:
	movq	%r12, %rdi
	call	fe_realloc
	movq	%rax, %r12
.L1021:
	leaq	(%r12,%r15,8), %rdx
	movq	%rdx, (%rsp)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movq	(%rsp), %rdx
	movq	%rax, (%rdx)
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	addq	%rbp, %rax
	movl	(%rax), %edx
	cmpl	$10, %edx
	je	.L1049
	cmpl	$9, %edx
	jne	.L1050
	leal	1(%r15), %edx
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	%rdx, %rbp
	salq	$3, %rdx
.L1016:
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
	call	fe_free
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1046:
	movl	32(%rbp,%rdx), %eax
	leal	1(%rcx), %ebx
	movq	8(%rsi), %r12
	movl	%ebx, tp(%rip)
	cmpl	$13, %eax
	jne	.Lsurf_ident_rec
	movq	%rdx, 8(%rsp)
	call	surf_dot_is_call
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1051
	jmp	.Lsurf_ident_name
.Lsurf_ident_rec:
	cmpl	$6, %eax
	jne	.L1023
	movq	%r12, %rdi
	call	surf_record_lit
	testq	%rax, %rax
	je	.L1023
	movq	%rax, %rbx
	jmp	.L1007
.Lsurf_ident_name:
	movslq	tp(%rip), %rdx
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %eax
.L1023:
	cmpl	$4, %eax
	je	.L1052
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
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1047:
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movslq	tp(%rip), %rdx
	movq	%rax, %rbx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %rbp
	movl	0(%rbp), %ecx
	cmpl	$5, %ecx
	jne	.L1053
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1048:
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L1016
	.p2align 4,,10
	.p2align 3
.L1051:
	movq	%r14, 40(%rsp)
	leaq	64(%rbp,%rdx), %r8
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1025:
	cmpl	$1, (%r8)
	jne	.L1054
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
	je	.L1025
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	48(%rsp), %r15
	.cfi_restore 15
	jmp	.L1023
	.p2align 4,,10
	.p2align 3
.L1052:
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
	je	.L1055
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	.cfi_offset 14, -24
	xorl	%r14d, %r14d
	movl	$32, %esi
	movq	%r15, 48(%rsp)
	.cfi_offset 15, -16
	movl	$4, %r15d
.L1027:
	movq	%r12, %rdi
	call	fe_realloc
	movq	%rax, %r12
.L1031:
	leaq	(%r12,%r14,8), %rdx
	movq	%rdx, (%rsp)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movq	(%rsp), %rdx
	movq	%rax, (%rdx)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbp, %rax
	movl	(%rax), %ecx
	cmpl	$10, %ecx
	je	.L1056
	cmpl	$5, %ecx
	jne	.L1057
	leal	1(%r14), %ebp
	movq	48(%rsp), %r15
	.cfi_restore 15
	movq	40(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %rcx
	salq	$3, %rbp
.L1028:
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
	call	fe_free
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1049:
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	1(%r15), %rax
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	movq	%rax, %r15
	cmpl	%eax, %r14d
	jg	.L1021
	leal	(%r14,%r14), %esi
	movl	%esi, %r14d
	salq	$3, %rsi
	jmp	.L1015
	.p2align 4,,10
	.p2align 3
.L1056:
	leaq	1(%r14), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, %r14
	cmpl	%eax, %r15d
	jg	.L1031
	leal	(%r15,%r15), %esi
	movl	%esi, %r15d
	salq	$3, %rsi
	jmp	.L1027
.L1055:
	.cfi_restore 14
	.cfi_restore 15
	xorl	%ebp, %ebp
	xorl	%ecx, %ecx
	xorl	%r12d, %r12d
	jmp	.L1028
.L1053:
	movl	24(%rbp), %esi
	movl	$5, %edx
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	leaq	.LC112(%rip), %rdi
	movq	%r15, 48(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1054:
	movl	24(%r8), %esi
	leal	1(%rbx), %edx
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, tp(%rip)
	call	die
.L1050:
	movl	24(%rax), %esi
	movl	%edx, %ecx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	movl	$9, %edx
	call	die
.L1057:
	movl	24(%rax), %eax
	movl	$5, %edx
	leaq	.LC112(%rip), %rdi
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
	jmp	.L1059
	.p2align 4,,10
	.p2align 3
.L1065:
	cmpl	$33, %edx
	jne	.L1064
	movl	$47, %r13d
.L1060:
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
.L1059:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$32, %edx
	jne	.L1065
	movl	$42, %r13d
	jmp	.L1060
	.p2align 4,,10
	.p2align 3
.L1064:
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
	jmp	.L1067
	.p2align 4,,10
	.p2align 3
.L1073:
	cmpl	$31, %edx
	jne	.L1072
	movl	$45, %r13d
.L1068:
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
.L1067:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$30, %edx
	jne	.L1073
	movl	$43, %r13d
	jmp	.L1068
	.p2align 4,,10
	.p2align 3
.L1072:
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
	.type	parse_cmp0, @function
parse_cmp0:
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
	je	.L1077
	cmpl	$24, %eax
	je	.L1078
	cmpl	$21, %eax
	je	.L1079
	cmpl	$20, %eax
	je	.L1080
	cmpl	$25, %eax
	je	.L1081
	movq	%rbp, %rbx
	movl	$71, %r12d
	cmpl	$26, %eax
	je	.L1075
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
.L1077:
	.cfi_restore_state
	movl	$61, %r12d
.L1075:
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
.L1079:
	.cfi_restore_state
	movl	$60, %r12d
	jmp	.L1075
	.p2align 4,,10
	.p2align 3
.L1078:
	movl	$33, %r12d
	jmp	.L1075
	.p2align 4,,10
	.p2align 3
.L1080:
	movl	$62, %r12d
	jmp	.L1075
	.p2align 4,,10
	.p2align 3
.L1081:
	movl	$76, %r12d
	jmp	.L1075
	.cfi_endproc
.LFE50:
	.size	parse_cmp0, .-parse_cmp0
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
	je	.L1085
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1085:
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
	je	.L1085
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE51:
	.size	parse_and, .-parse_and
	.p2align 4
	.globl	parse_or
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
	je	.L1091
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1091:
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
	je	.L1091
	movq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE52:
	.size	parse_or, .-parse_or
	.section	.rodata.str1.1
.LC121:
	.string	"return"
.LC122:
	.string	"while"
.LC123:
	.string	"if"
.LC124:
	.string	"else"
.LC125:
	.string	"match"
.LC126:
	.string	"line %d: match pat"
.LC127:
	.string	"=>"
.LC128:
	.string	"line %d: match arm >"
.LC129:
	.string	"for"
.LC130:
	.string	"in"
.LC131:
	.string	"let"
	.text
	.p2align 4
	.globl	parse_one_stmt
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
	leaq	.LC121(%rip), %rdi
	movaps	%xmm0, 96(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 128(%rsp)
	movaps	%xmm0, 144(%rsp)
	movaps	%xmm0, 160(%rsp)
	movaps	%xmm0, 176(%rsp)
	movaps	%xmm0, 192(%rsp)
	movaps	%xmm0, 208(%rsp)
	call	stmt_leave			/* break, continue */
	testl	%eax, %eax
	je	.Lpos_other
	movl	%eax, 96(%rsp)
	movq	%rdx, 112(%rsp)
	jmp	.L1101
.Lpos_other:
	leaq	.LC121(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1097
	movslq	tp(%rip), %rdx
	movq	%rbp, 384(%rsp)
	.cfi_offset 6, -48
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$17, %edx
	je	.L1098
	cmpl	$14, %edx
	je	.L1173
	leaq	.LC122(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1102
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$16, 0(%rbp,%rdx)
	je	.L1174
	leaq	.LC123(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1109
	movslq	%eax, %rdx
	movq	%r12, 392(%rsp)
	salq	$5, %rdx
	cmpl	$15, 0(%rbp,%rdx)
	.cfi_offset 12, -40
	je	.L1175
	leaq	.LC125(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1120
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1119:
	call	parse_or
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$6, %ecx
	jne	.L1176
	leaq	32(%rbp,%rax), %rsi
	addl	$1, %edx
	xorl	%r12d, %r12d
	movl	(%rsi), %eax
	movl	%edx, tp(%rip)
	cmpl	$7, %eax
	je	.L1177
	movl	$0, 48(%rsp)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
.L1122:
	testl	%eax, %eax
	je	.L1178
	cmpl	$2, %eax
	je	.L1179
	cmpl	$3, %eax			/* a text */
	jne	.Lpat_name
	movl	$88, %edi
	movq	%rsi, (%rsp)
	movl	%edx, 16(%rsp)
	call	aalloc
	movq	(%rsp), %rsi
	movl	16(%rsp), %edx
	movq	%rax, %rcx
	movl	$1, (%rcx)
	movl	$2, 4(%rcx)
	movq	8(%rsi), %rax
	movq	%rax, 16(%rcx)
	incl	%edx
	movl	%edx, tp(%rip)
	jmp	.L1125
.Lpat_name:
	cmpl	$1, %eax
	jne	.L1126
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
	jne	.L1172
	movq	8(%rsi), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, 16(%rcx)
.L1125:
	movq	%rcx, %rdi
	movl	%edx, 16(%rsp)
	call	surf_pat_record
	movq	%rax, %rdi
	call	surf_pat_ctor
	movq	%rax, %rcx
	movl	16(%rsp), %edx
	movl	tp(%rip), %edx
	movslq	%edx, %rax
	salq	$5, %rax
	movl	0(%rbp,%rax), %eax
	cmpl	$20, %eax
	je	.L1168
	cmpl	$29, %eax
	je	.L1168
	leaq	.LC127(%rip), %rdi
	movq	%rcx, (%rsp)
	call	match_id
	movl	tp(%rip), %edx
	movq	(%rsp), %rcx
	testb	%al, %al
	jne	.L1130
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	je	.L1168
	cmpl	$27, (%rax)
	jne	.Lsurf_arm_bad
	addl	$1, %edx
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	jne	.Lsurf_arm_bad
	movl	%edx, tp(%rip)
	jmp	.L1168
.Lsurf_arm_bad:
	movslq	tp(%rip), %rax
	salq	$5, %rax
	addq	%rbp, %rax
	movl	24(%rax), %esi
	leaq	.LC128(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1098:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movl	%eax, tp(%rip)
.L1097:
	call	parse_or
	movl	$3, 96(%rsp)
	movq	%rax, 112(%rsp)
.L1101:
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
	jne	.L1180
	movq	%rbx, %rax
	movq	376(%rsp), %rbx
	addq	$424, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1173:
	.cfi_def_cfa_offset 432
	.cfi_offset 6, -48
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1102:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1181
.Lsurf_while_u:
	call	parse_or
.L1107:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$5, 96(%rsp)
	call	parse_block_into
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1181:
	.cfi_restore_state
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.Lsurf_while_u
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1182
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1107
	.p2align 4,,10
	.p2align 3
.L1174:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1109:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1183
.Lsurf_if_u:
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
	call	parse_or
.L1114:
	leaq	136(%rsp), %rsi
	leaq	128(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$4, 96(%rsp)
	call	parse_block_into
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$11, 0(%rbp,%rax)
	je	.L1184
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	leaq	.LC124(%rip), %rdi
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
	je	.L1117
.L1116:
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
.L1117:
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
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1168:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
.L1130:
	movslq	%edx, %rdx
	movq	%rcx, (%rsp)
	salq	$5, %rdx
	cmpl	$6, 0(%rbp,%rdx)
	je	.L1185
	leaq	224(%rsp), %rdi
	call	parse_stmt_at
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
.L1133:
	movl	48(%rsp), %eax
	cmpl	%r12d, %eax
	jg	.L1134
	testl	%eax, %eax
	je	.L1157
	addl	%eax, %eax
	movl	%eax, 48(%rsp)
	cltq
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, (%rsp)
.L1135:
	movq	%r15, %rdi
	movl	%r8d, 68(%rsp)
	movq	%rcx, 56(%rsp)
	movq	%rdx, 32(%rsp)
	movq	%rsi, 16(%rsp)
	call	fe_realloc
	movq	16(%rsp), %rsi
	movq	%r14, %rdi
	movq	%rax, %r15
	call	fe_realloc
	movq	(%rsp), %rsi
	movq	%r13, %rdi
	movq	%rax, %r14
	call	fe_realloc
	movl	68(%rsp), %r8d
	movq	56(%rsp), %rcx
	movq	32(%rsp), %rdx
	movq	%rax, %r13
.L1134:
	movslq	tp(%rip), %rsi
	movq	%rdx, (%r14,%r12,8)
	movq	%rcx, (%r15,%r12,8)
	movq	%rsi, %rdx
	salq	$5, %rsi
	movl	%r8d, 0(%r13,%r12,4)
	addq	%rbp, %rsi
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	.L1136
	addq	$1, %r12
	jmp	.L1122
	.p2align 4,,10
	.p2align 3
.L1185:
	leaq	92(%rsp), %rsi
	leaq	224(%rsp), %rdi
	call	parse_block_into
	movl	92(%rsp), %r8d
	movq	(%rsp), %rcx
	movq	224(%rsp), %rdx
	jmp	.L1133
	.p2align 4,,10
	.p2align 3
.L1120:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	cmpl	$18, 0(%rbp,%rdx)
	je	.L1186
	leaq	.LC129(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1141
	movl	tp(%rip), %eax
.L1140:
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	0(%rbp,%rcx), %rsi
	movl	(%rsi), %edi
	cmpl	$1, -32(%rbp,%rcx)
	je	.L1187
.Lsurf_for_u:
	cmpl	$1, %edi
	jne	.L1188
	leaq	32(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$19, %ecx
	jne	.Lsurf_for_in
	addl	$2, %eax
	movq	8(%rsi), %r12
	movl	%eax, tp(%rip)
	call	parse_or
	jmp	.L1146
.Lsurf_for_in:
	movq	8(%rsi), %r12
	addl	$1, %eax
	movl	%eax, tp(%rip)
	leaq	.LC130(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.Lsurf_for_inbad
	call	parse_or
	jmp	.L1146
.Lsurf_for_inbad:
	movslq	tp(%rip), %rax
	salq	$5, %rax
	addq	toks(%rip), %rax
	movq	%rax, %rdx
	jmp	.L1189
.L1146:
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
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1179:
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
	jmp	.L1125
	.p2align 4,,10
	.p2align 3
.L1183:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.Lsurf_if_u
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	movq	%r12, 392(%rsp)
	cmpl	$5, %esi
	.cfi_offset 12, -40
	jne	.L1171
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1114
	.p2align 4,,10
	.p2align 3
.L1157:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	$16, (%rsp)
	movl	$32, %esi
	movl	$4, 48(%rsp)
	jmp	.L1135
	.p2align 4,,10
	.p2align 3
.L1141:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	leaq	.LC131(%rip), %rdi
	call	match_id
	movl	%eax, %esi
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rcx
	movl	(%rcx), %r12d
	testb	%sil, %sil
	jne	.L1190
	cmpl	$1, %r12d
	jne	.L1152
	movl	32(%rbp,%rax), %eax
	leal	-27(%rax), %esi
	cmpl	$1, %esi
	jbe	.L1191
.L1152:
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movq	384(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rax, 112(%rsp)
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1175:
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
	jmp	.L1119
	.p2align 4,,10
	.p2align 3
.L1184:
	.cfi_restore_state
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1116
	.p2align 4,,10
	.p2align 3
.L1136:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leal	1(%r12), %eax
	movq	%rax, %r9
	leaq	0(,%rax,8), %rbp
	leaq	0(,%rax,4), %r12
.L1123:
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
	call	fe_free
	movq	%r14, %rdi
	call	fe_free
	movq	%r13, %rdi
	call	fe_free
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
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1186:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L1140
	.p2align 4,,10
	.p2align 3
.L1187:
	cmpl	$4, %edi
	jne	.Lsurf_for_u
	leaq	32(%rbp,%rcx), %rdx
	cmpl	$1, (%rdx)
	jne	.L1193
	addl	$2, %eax
	leaq	.LC130(%rip), %rdi
	movq	8(%rdx), %r12
	movl	%eax, tp(%rip)
	call	match_id
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1171
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1146
.L1177:
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	xorl	%r9d, %r9d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L1123
.L1190:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	cmpl	$1, %r12d
	jne	.L1194
	leaq	32(%rbp,%rax), %rsi
	movl	(%rsi), %eax
	cmpl	$27, %eax
	jne	.L1195
	movq	8(%rcx), %rbp
	addl	$2, %edx
	movl	%edx, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movq	%rbp, 104(%rsp)
	movq	392(%rsp), %r12
	.cfi_remember_state
	.cfi_restore 12
	movl	$1, 96(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L1101
.L1191:
	.cfi_restore_state
	movq	8(%rcx), %rbp
	addl	$2, %edx
	cmpl	$28, %eax
	je	.L1154
	movl	$2, %r12d
.L1154:
	movl	%edx, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movl	%r12d, 96(%rsp)
	movq	392(%rsp), %r12
	.cfi_restore 12
	movq	%rbp, 104(%rsp)
	movq	384(%rsp), %rbp
	.cfi_restore 6
	movq	%rax, 112(%rsp)
	jmp	.L1101
.L1180:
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
.L1169:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	movl	$4, %edx
	leaq	.LC112(%rip), %rdi
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1188:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1172:
	movl	24(%rsi), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1182:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	%r12, 392(%rsp)
	.cfi_offset 12, -40
.L1171:
	movl	24(%rdx), %eax
	movl	%esi, %ecx
	movl	$5, %edx
	leaq	.LC112(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1126:
	movl	24(%rsi), %esi
	leaq	.LC126(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1178:
	movl	24(%rsi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC112(%rip), %rdi
	call	die
.L1195:
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %edx
	movl	24(%rsi), %esi
	movl	%eax, %ecx
	leaq	.LC112(%rip), %rdi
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
.L1194:
	.cfi_restore_state
	movl	24(%rcx), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1193:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC105(%rip), %rdi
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
.L1192:
	.cfi_restore_state
	movl	24(%rsi), %esi
	movl	%edi, %ecx
	movl	$4, %edx
	xorl	%eax, %eax
	leaq	.LC112(%rip), %rdi
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	.cfi_remember_state
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1189:
	.cfi_restore_state
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC112(%rip), %rdi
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
.L1176:
	movl	24(%rsi), %esi
	movl	$6, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE54:
	.size	parse_one_stmt, .-parse_one_stmt
	.p2align 4
	.globl	parse_block_into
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
	jne	.L1213
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	movl	(%rdi), %eax
	movl	%esi, tp(%rip)
	xorl	%ebx, %ebx
	cmpl	$7, %eax
	je	.L1199
	movq	%r14, 72(%rsp)
	testl	%eax, %eax
	.cfi_offset 14, -24
	je	.L1202
	xorl	%ebx, %ebx
	movl	$1024, %esi
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	movq	%rbx, %rdi
	movl	$8, %ebp
	call	fe_realloc
	movq	%rax, %rbx
.L1204:
	movq	%r14, %rdi
	salq	$7, %rdi
	addq	%rbx, %rdi
	call	parse_stmt_at
	movslq	tp(%rip), %rax
	movq	%rax, %rsi
	salq	$5, %rax
	leaq	(%r12,%rax), %rdi
	movl	(%rdi), %ecx
	cmpl	$12, %ecx
	je	.L1214
	cmpl	$7, %ecx
	je	.L1201
.L1215:
	testl	%ecx, %ecx
	je	.L1202
	addq	$1, %r14
	movl	%r14d, %r13d
	cmpl	%r14d, %ebp
	jg	.L1204
	leal	(%rbp,%rbp), %esi
	movq	%rbx, %rdi
	movq	%rsi, %rbp
	salq	$7, %rsi
	call	fe_realloc
	movq	%rax, %rbx
	jmp	.L1204
	.p2align 4,,10
	.p2align 3
.L1214:
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	movl	(%rdi), %ecx
	movl	%esi, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1215
.L1201:
	leal	1(%r13), %ebp
	movq	72(%rsp), %r14
	.cfi_restore 14
	movq	%rbp, %r13
	salq	$7, %rbp
.L1199:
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
	jne	.L1216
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
	jmp	fe_free
.L1213:
	.cfi_restore_state
	movl	24(%rdx), %esi
	leaq	.LC112(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	movq	%r14, 72(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L1216:
	.cfi_restore_state
	movq	%r14, 72(%rsp)
	.cfi_offset 14, -24
	call	__stack_chk_fail@PLT
.L1202:
	movl	24(%rdi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC112(%rip), %rdi
	call	die
	.cfi_endproc
.LFE55:
	.size	parse_block_into, .-parse_block_into
	.section	.rodata.str1.1
.LC132:
	.string	"net"
.LC133:
	.string	"post"
.LC134:
	.string	"fuel"
.LC135:
	.string	"fuel int"
.LC136:
	.string	"line %d: bad contract"
.LC137:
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
	jne	.L1226
	movq	8(%rcx), %rcx
	leal	1(%rax), %esi
	movl	%esi, tp(%rip)
	leaq	32(%r13,%rdx), %rsi
	movq	%rcx, 72(%rsp)
	movq	%rcx, %rdi
	call	surf_fn_after_name
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	salq	$5, %rax
	leaq	(%r13,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$4, %ecx
	jne	.L1273
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rdx
	leaq	32(%r13,%rdx), %rcx
	addl	$1, %eax
	movl	(%rcx), %edx
	movl	%eax, tp(%rip)
	cmpl	$5, %edx
	je	.L1255
	cmpl	$1, %edx
	jne	.L1226
	xorl	%r14d, %r14d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1221:
	leal	1(%rax), %edi
	movslq	%edi, %rdx
	salq	$5, %rdx
	addq	%r13, %rdx
	movl	(%rdx), %esi
	cmpl	$11, %esi
	jne	.L1274
	addl	$2, %eax
	movq	8(%rcx), %r12
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %r15d
	cmpl	%r14d, %ebp
	jg	.L1223
	testl	%ebp, %ebp
	je	.L1257
	leal	(%rbp,%rbp), %esi
	movq	%rsi, %rbp
	salq	$4, %rsi
.L1224:
	movq	%rbx, %rdi
	call	fe_realloc
	movq	%rax, %rbx
.L1223:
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
	je	.L1275
	cmpl	$5, %ecx
	jne	.L1276
	leal	1(%r14), %ebp
	movq	%rbp, %r14
	salq	$4, %rbp
.L1220:
	leal	1(%rax), %r12d
	movslq	%r12d, %r15
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	cmpl	$20, %edx
	je	.L1228
	cmpl	$29, %edx
	je	.L1228
	movl	%r12d, tp(%rip)
.L1229:
	subl	$33, %edx
	cmpl	$1, %edx
	jbe	.L1277
.L1230:
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	movq	%rax, %rdi
	movq	%rax, 88(%rsp)
	call	memcpy@PLT
	movq	%rbx, %rdi
	movl	%r14d, 96(%rsp)
	call	fe_free
	movq	$1000000, 128(%rsp)
	cmpl	$14, (%r15)
	je	.L1238
.L1239:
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
	jl	.L1252
	testl	%eax, %eax
	je	.L1258
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$5, %rsi
.L1253:
	movl	%edx, 44(%rsp)
	movq	%rcx, 32(%rsp)
	movb	%r9b, 43(%rsp)
	movq	%r8, 8(%rsp)
	movaps	%xmm0, 48(%rsp)
	movaps	%xmm1, 16(%rsp)
	movl	%eax, fn_cap(%rip)
	call	fe_realloc
	movdqa	48(%rsp), %xmm0
	movslq	44(%rsp), %rdx
	movq	%rax, fns(%rip)
	movdqa	16(%rsp), %xmm1
	movq	%rax, %rdi
	movq	32(%rsp), %rcx
	movzbl	43(%rsp), %r9d
	movq	8(%rsp), %r8
.L1252:
	/* F-HOT-01: replace stmts of existing fn by name when hot_fn_replace≠0 */
	cmpl	$0, hot_fn_replace(%rip)
	je	.L1252_append
	subq	$32, %rsp
	movaps	%xmm1, (%rsp)
	movq	%rbp, 16(%rsp)
	movl	%ebx, 24(%rsp)
	movq	8(%rsp), %rdi
	testq	%rdi, %rdi
	je	.L1252_hotmiss
	xorl	%r10d, %r10d
	movq	fns(%rip), %r11
.L1252_hotf:
	cmpl	nfns(%rip), %r10d
	jge	.L1252_hotmiss
	movslq	%r10d, %rax
	leaq	(%rax,%rax,2), %rax
	salq	$5, %rax
	leaq	(%r11,%rax), %r12
	movq	8(%r12), %rsi
	pushq	%r10
	pushq	%r11
	call	qcmp
	popq	%r11
	popq	%r10
	testl	%eax, %eax
	je	.L1252_hothit
	incl	%r10d
	jmp	.L1252_hotf
.L1252_hothit:
	movq	16(%rsp), %rax
	movq	%rax, 80(%r12)
	movl	24(%rsp), %eax
	movl	%eax, 88(%r12)
	addq	$32, %rsp
	jmp	.L1252_done
.L1252_hotmiss:
	movdqa	(%rsp), %xmm1
	movq	16(%rsp), %rbp
	movl	24(%rsp), %ebx
	addq	$32, %rsp
	movq	fns(%rip), %rdi
	movslq	nfns(%rip), %rdx
.L1252_append:
	leal	1(%rdx), %eax
	leaq	(%rdx,%rdx,2), %rdx
	salq	$5, %rdx
	movl	%eax, nfns(%rip)
	movb	%r9b, 16(%rdi,%rdx)
	movq	%r8, 24(%rdi,%rdx)
	movq	%rcx, 32(%rdi,%rdx)
	movw	%r15w, 40(%rdi,%rdx)
	movb	%r14b, 42(%rdi,%rdx)
	movzbl	107(%rsp), %eax
	movb	%al, 43(%rdi,%rdx)
	movzbl	108(%rsp), %eax
	movb	%al, 44(%rdi,%rdx)
	movq	%r13, 64(%rdi,%rdx)
	movb	%r12b, 72(%rdi,%rdx)
	movq	%rbp, 80(%rdi,%rdx)
	movl	%ebx, 88(%rdi,%rdx)
	movups	%xmm1, (%rdi,%rdx)
	movups	%xmm0, 48(%rdi,%rdx)
.L1252_done:
	movq	168(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1278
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
.L1275:
	.cfi_restore_state
	addl	$1, %eax
	leaq	32(%r13,%rdx), %rcx
	addq	$1, %r14
	movl	%eax, tp(%rip)
	cmpl	$1, (%rcx)
	je	.L1221
.L1226:
	movl	24(%rcx), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1257:
	movl	$64, %esi
	movl	$4, %ebp
	jmp	.L1224
	.p2align 4,,10
	.p2align 3
.L1279:
	leaq	.LC133(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1243
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	call	surf_contract_open
	testl	%eax, %eax
	je	.L1269
	movl	%eax, 160(%rsp)
	call	parse_or
	movq	%rax, %rdx
	movl	160(%rsp), %edi
	movq	%rdx, 144(%rsp)
	call	surf_contract_close
	movq	144(%rsp), %rdx
	testl	%eax, %eax
	je	.L1271
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	movq	%rdx, 120(%rsp)
.L1242:
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	cmpl	$14, 0(%r13,%rax)
	jne	.L1239
.L1238:
	addl	$1, %r12d
	leaq	.LC137(%rip), %rdi
	movl	%r12d, tp(%rip)
	call	match_id
	testb	%al, %al
	je	.L1279
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	call	surf_contract_open
	testl	%eax, %eax
	je	.L1269
	movl	%eax, 160(%rsp)
	call	parse_or
	movq	%rax, %rdx
	movl	160(%rsp), %edi
	movq	%rdx, 152(%rsp)
	call	surf_contract_close
	movq	152(%rsp), %rdx
	testl	%eax, %eax
	je	.L1271
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	movq	%rdx, 112(%rsp)
	jmp	.L1242
	.p2align 4,,10
	.p2align 3
.L1277:
	addl	$1, %r12d
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	leaq	0(%r13,%rax), %r15
	cmpl	$1, (%r15)
	jne	.L1230
	movq	8(%r15), %rdi
	leaq	64(%r13,%rax), %rdx
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	jne	.L1232
	.p2align 4
	.p2align 3
.L1280:
	cmpb	$111, 1(%rdi)
	jne	.L1232
	cmpb	$0, 2(%rdi)
	jne	.L1232
	movb	$1, 104(%rsp)
.L1233:
	movq	%rdx, %r15
	cmpl	$10, -32(%rdx)
	je	.L1236
	addl	$1, %r12d
	subq	$32, %r15
	movl	%r12d, tp(%rip)
	jmp	.L1230
	.p2align 4,,10
	.p2align 3
.L1236:
	addl	$2, %r12d
	addq	$64, %rdx
	movl	%r12d, tp(%rip)
	cmpl	$1, -64(%rdx)
	jne	.L1230
	movq	8(%r15), %rdi
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	je	.L1280
.L1232:
	cmpl	$102, %eax
	jne	.L1235
	cmpb	$115, 1(%rdi)
	jne	.L1235
	cmpb	$0, 2(%rdi)
	jne	.L1235
	movb	$1, 105(%rsp)
	jmp	.L1233
	.p2align 4,,10
	.p2align 3
.L1235:
	leaq	.LC132(%rip), %rsi
	movq	%rdi, (%rsp)
	movq	%rdx, 8(%rsp)
	call	qcmp
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1235b
	movb	$1, 106(%rsp)
	jmp	.L1233
.L1235b:
	movq	(%rsp), %rdi
	leaq	.LCxc_eff(%rip), %rsi
	call	qcmp
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1235c
	movb	$1, 107(%rsp)
	jmp	.L1233
.L1235c:
	movq	(%rsp), %rdi
	leaq	.LCtui_eff(%rip), %rsi
	call	qcmp
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1233
	movb	$1, 108(%rsp)
	jmp	.L1233
	.p2align 4,,10
	.p2align 3
.L1228:
	addl	$2, %eax
	movl	%eax, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %r15
	movl	%eax, 100(%rsp)
	movq	%r15, %r12
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	jmp	.L1229
	.p2align 4,,10
	.p2align 3
.L1255:
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L1220
	.p2align 4,,10
	.p2align 3
.L1258:
	movl	$3072, %esi
	movl	$32, %eax
	jmp	.L1253
	.p2align 4,,10
	.p2align 3
.L1243:
	leaq	.LC134(%rip), %rdi
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	leaq	0(%r13,%rax), %rdx
	testb	%cl, %cl
	je	.L1246
	call	surf_contract_open
	testl	%eax, %eax
	je	.L1281
	movl	%eax, 160(%rsp)
	call	surf_tok
	cmpl	$2, (%rax)
	jne	.L1282
	movq	16(%rax), %rdx
	movb	$1, 136(%rsp)
	movq	%rdx, 128(%rsp)
	addl	$1, tp(%rip)
	movl	160(%rsp), %edi
	call	surf_contract_close
	testl	%eax, %eax
	je	.L1271
	movslq	tp(%rip), %r12
	jmp	.L1242
.L1274:
	movl	24(%rdx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC112(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1276:
	movl	24(%rsi), %esi
	movl	$5, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1273:
	movl	24(%rsi), %esi
	movl	$4, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1278:
	call	__stack_chk_fail@PLT
.L1269:
	movl	24(%rax), %esi
	movl	$6, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1271:
	movl	24(%rax), %esi
	movl	$7, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1282:
	leaq	.LC135(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1281:
	movl	24(%rdx), %esi
	leaq	.LC112(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	call	die
.L1246:
	movl	24(%rdx), %esi
	leaq	.LC136(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE56:
	.size	parse_fn, .-parse_fn
	.section	.rodata.str1.1
.LC138:
	.string	""
.LC139:
	.string	"_"
.LC140:
	.string	"m"
.LC141:
	.string	"module"
.LC142:
	.string	"i"
.LC143:
	.string	"import"
.LC144:
	.string	"r"
.LC145:
	.string	"record"
.LC146:
	.string	"e"
.LC147:
	.string	"enum"
.LC148:
	.string	"f"
.LC149:
	.string	"pub"
.LC150:
	.string	"line %d: expected .f"
.LC151:
	.string	"fn"
	.section	.rodata.str1.8
	.align 8
.LC152:
	.string	"line %d: unexpected top-level '%s' tok=%d (items start with m/ i/ r/ e/ f/ or .f/)"
	.text
	.section	.rodata
.Lcg_drop:	.string	"line %d: dropped spelling"
.Lcg_slash:	.string	"line %d: compact item needs /"
.Lcg_w0:	.string	"module"
.Lcg_w1:	.string	"fn"
.Lcg_w2:	.string	"import"
.Lcg_w4:	.string	"record"
.Lcg_w5:	.string	"enum"
.Lcg_w6:	.string	"let"
.Lcg_w7:	.string	"if"
.Lcg_w8:	.string	"else"
.Lcg_w9:	.string	"while"
.Lcg_w10:	.string	"match"
.Lcg_w11:	.string	"for"
.Lcg_w12:	.string	"return"
.Lcg_w13:	.string	"Unit"
.Lcg_w14:	.string	"Int"
.Lcg_w15:	.string	"Str"
.Lcg_w16:	.string	"Bool"
.Lcg_w17:	.string	"Float"
.Lcg_w18:	.string	"List"
.Lcg_m:	.string	"m"
.Lcg_f:	.string	"f"
.Lcg_i:	.string	"i"
.Lcg_r:	.string	"r"
.Lcg_e:	.string	"e"
	.align 8
.Lcg_words:
	.quad	.Lcg_w0, .Lcg_w1, .Lcg_w2, .Lcg_w4, .Lcg_w5
	.quad	.Lcg_w6, .Lcg_w7, .Lcg_w8, .Lcg_w9, .Lcg_w10, .Lcg_w11
	.quad	.Lcg_w12, .Lcg_w13, .Lcg_w14, .Lcg_w15, .Lcg_w16, .Lcg_w17
	.quad	.Lcg_w18, 0
	.text
	.type	compact_only_gate, @function
compact_only_gate:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	toks(%rip), %r12
	movl	tok_n(%rip), %r13d
	xorl	%ebx, %ebx
.Lcg:
	cmpl	%r13d, %ebx
	jge	.Lcg_done
	movslq	%ebx, %rax
	salq	$5, %rax
	leaq	(%r12,%rax), %r14
	movl	(%r14), %edx
	cmpl	$29, %edx
	je	.Lcg_bad
	cmpl	$34, %edx
	je	.Lcg_bad
	cmpl	$27, %edx
	jne	.Lcg_id
	leal	1(%ebx), %eax
	cmpl	%r13d, %eax
	jge	.Lcg_next
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$20, (%r12,%rcx)
	je	.Lcg_bad
	jmp	.Lcg_next
.Lcg_id:
	cmpl	$1, %edx
	jne	.Lcg_next
	movq	8(%r14), %rdi
	testq	%rdi, %rdi
	je	.Lcg_next
	leaq	.Lcg_words(%rip), %r8
	movzbl	(%rdi), %eax
.Lcg_w:
	movq	(%r8), %rsi
	testq	%rsi, %rsi
	je	.Lcg_item
	addq	$8, %r8
	cmpb	(%rsi), %al			/* nearly always the first letter tells */
	jne	.Lcg_w
	subq	$8, %r8
	pushq	%r8
	call	qcmp
	popq	%r8
	testl	%eax, %eax
	je	.Lcg_bad
	movq	8(%r14), %rdi
	addq	$8, %r8
	movzbl	(%rdi), %eax
	jmp	.Lcg_w
.Lcg_item:
	cmpb	$0, 1(%rdi)			/* the names of items have one letter */
	jne	.Lcg_next
	movq	8(%r14), %rdi
	leaq	.Lcg_m(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	jne	.Lcg_need
	movq	8(%r14), %rdi
	leaq	.Lcg_i(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	jne	.Lcg_need
	movq	8(%r14), %rdi
	leaq	.Lcg_f(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	jne	.Lcg_pub
	movq	8(%r14), %rdi
	leaq	.Lcg_r(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	jne	.Lcg_pub
	movq	8(%r14), %rdi
	leaq	.Lcg_e(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	je	.Lcg_next
.Lcg_pub:
	testl	%ebx, %ebx
	je	.Lcg_need
	leal	-1(%ebx), %eax
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$13, (%r12,%rcx)
	je	.Lcg_need
	# bare f/r/e still an item keyword in this dialect
	jmp	.Lcg_need
.Lcg_need:
	/* #533: an item keyword is first on its line (or follows the `.` of a private item);
	   a variable named i / m / f / r / e at the end of a line must not swallow the next line */
	testl	%ebx, %ebx
	je	.Lcg_need2
	leal	-1(%ebx), %eax
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$13, (%r12,%rcx)
	je	.Lcg_need2
	movl	24(%r12,%rcx), %eax
	cmpl	24(%r14), %eax
	jge	.Lcg_next
.Lcg_need2:
	leal	1(%ebx), %eax
	cmpl	%r13d, %eax
	jge	.Lcg_next
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, (%r12,%rcx)
	jne	.Lcg_next
	movl	24(%r14), %esi
	leaq	.Lcg_slash(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Lcg_bad:
	movl	24(%r14), %esi
	leaq	.Lcg_drop(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Lcg_next:
	addl	$1, %ebx
	jmp	.Lcg
.Lcg_done:
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	compact_only_gate, .-compact_only_gate

	.type	.Lcg_eq, @function
.Lcg_eq:
	subq	$8, %rsp
	call	qcmp
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	addq	$8, %rsp
	ret

	.p2align 4
	.type	parse_file_buf.isra.0, @function
parse_file_buf.isra.0:
.LFB121:
	.cfi_startproc
	subq	$88, %rsp
	.cfi_def_cfa_offset 96
	movq	%rdi, src(%rip)
	cmpw	$0x2123, (%rdi)			/* "#!", the line that makes a file a program, */
	jne	.Lno_hashbang
	movw	$0x2f2f, (%rdi)			/* is a comment for us */
.Lno_hashbang:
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
	call	words_all
	call	compact_only_gate
	leaq	.LC139(%rip), %rax
	leaq	.LC140(%rip), %rdi
	movq	%rax, cur_mod(%rip)
	call	match_id
	movq	toks(%rip), %rbx
	testb	%al, %al
	jne	.L1284
	leaq	.LC141(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1285
.L1284:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1355
.L1286:
	cmpl	$1, %esi
	jne	.L1356
	movq	8(%rcx), %rdx
	addl	$1, %eax
	movl	%eax, tp(%rip)
	movq	%rdx, cur_mod(%rip)
.L1288:
	cltq
	salq	$5, %rax
	movl	(%rbx,%rax), %edx
	testl	%edx, %edx
	je	.L1283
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
	jmp	.L1335
	.p2align 4,,10
	.p2align 3
.L1290:
	leaq	.LC144(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1298
	leaq	.LC145(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1298
	leaq	.LC146(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1311
	leaq	.LC147(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1311
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$13, (%rbx,%rax)
	je	.L1357
	leaq	.LC149(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1358
	leaq	.LC148(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1331
	leaq	.LC151(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1332
.L1331:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1359
.L1333:
	xorl	%edi, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	.p2align 4
	.p2align 3
.L1294:
	movq	toks(%rip), %rbx
	movslq	%r15d, %rax
	salq	$5, %rax
	movl	(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L1360
.L1335:
	leaq	.LC142(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1289
	leaq	.LC143(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1290
.L1289:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1361
.L1291:
	cmpl	$1, %esi
	jne	.L1351
	leal	1(%rax), %esi
	movslq	%esi, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rbx,%rdx)
	jne	.Lsurf_imp_plain
	movl	%eax, %edi
	movq	%rcx, 8(%rsp)
	movl	%esi, 16(%rsp)
	call	surf_import_item
	movq	8(%rsp), %rcx
	movl	16(%rsp), %esi
	testl	%eax, %eax
	je	.L1293
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1297
.Lsurf_imp_plain:
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
.L1297:
	call	import_module
	movl	tp(%rip), %r15d
	jmp	.L1294
	.p2align 4,,10
	.p2align 3
.L1298:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1362
.L1300:
	call	surf_ty_args
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$1, %esi
	jne	.L1351
	movq	%rcx, 8(%rsp)
	leal	1(%rax), %r8d
	movl	%r8d, tp(%rip)
	call	surf_ty_args
	movq	8(%rsp), %rcx
	movq	toks(%rip), %rbx
	movslq	tp(%rip), %rdx
	movq	%rdx, %r8
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rdi
	movl	(%rdi), %esi
	cmpl	$6, %esi
	jne	.L1363
	movslq	tp(%rip), %rax
	subl	$1, %eax
	leaq	32(%rbx,%rdx), %rdx
	movq	8(%rcx), %rdi
	addl	$2, %eax
	movl	(%rdx), %ecx
	movl	%eax, tp(%rip)
	movq	%rdi, 24(%rsp)
	cmpl	$7, %ecx
	je	.L1364
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	jmp	.L1303
	.p2align 4,,10
	.p2align 3
.L1367:
	addl	%r13d, %r13d
	movslq	%r13d, %rax
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, 8(%rsp)
.L1308:
	movq	%r12, %rdi
	movl	%edx, 16(%rsp)
	call	fe_realloc
	movq	8(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rax, %r12
	call	fe_realloc
	movl	16(%rsp), %edx
	movq	%rax, %rbp
.L1307:
	movl	%edx, 0(%rbp,%r15,4)
	movslq	tp(%rip), %rdx
	movq	%r14, (%r12,%r15,8)
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbx, %rdx
	movl	(%rdx), %ecx
	cmpl	$7, %ecx
	je	.L1365
	addq	$1, %r15
.L1303:
	testl	%ecx, %ecx
	je	.L1347
	cmpl	$1, %ecx
	jne	.L1353
	leal	1(%rax), %edi
	movslq	%edi, %rcx
	salq	$5, %rcx
	addq	%rbx, %rcx
	movl	(%rcx), %esi
	cmpl	$11, %esi
	jne	.L1366
	addl	$2, %eax
	movq	8(%rdx), %r14
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %edx
	cmpl	%r15d, %r13d
	jg	.L1307
	testl	%r13d, %r13d
	jne	.L1367
	movq	$16, 8(%rsp)
	movl	$32, %esi
	movl	$4, %r13d
	jmp	.L1308
	.p2align 4,,10
	.p2align 3
.L1365:
	leal	1(%r15), %ecx
	leaq	0(,%rcx,4), %rdi
	movq	%rcx, %rbx
	leaq	0(,%rcx,8), %rdx
	movq	%rdi, 8(%rsp)
.L1304:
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
	call	fe_free
	movq	%rbp, %rdi
	call	fe_free
	movl	nrecs(%rip), %eax
	movq	recs(%rip), %rdi
	leal	1(%rax), %r12d
	movslq	%r12d, %rbp
	salq	$5, %rbp
	movq	%rbp, %rsi
	call	fe_realloc
	movq	24(%rsp), %rsi
	movl	%r12d, nrecs(%rip)
	movq	%rax, recs(%rip)
	movq	%rsi, -32(%rax,%rbp)
	movq	%r14, -24(%rax,%rbp)
	movq	%r13, -16(%rax,%rbp)
	movl	%ebx, -8(%rax,%rbp)
	jmp	.L1294
	.p2align 4,,10
	.p2align 3
.L1311:
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$33, %esi
	je	.L1368
.L1313:
	call	surf_ty_args
	movslq	tp(%rip), %rcx
	movq	%rcx, %rax
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$1, %esi
	jne	.L1353
	leal	1(%rcx), %r8d
	movslq	%r8d, %rsi
	salq	$5, %rsi
	leaq	(%rbx,%rsi), %rdi
	movl	(%rdi), %eax
	cmpl	$6, %eax
	jne	.L1369
	movq	8(%rdx), %rax
	leaq	32(%rbx,%rsi), %rdx
	leal	2(%rcx), %ebp
	movl	%ebp, tp(%rip)
	movq	%rax, 24(%rsp)
	movl	(%rdx), %eax
	cmpl	$7, %eax
	je	.L1370
	leaq	32(%rbx,%rsi), %r13
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	leal	3(%rcx), %r12d
	jmp	.L1321
	.p2align 4,,10
	.p2align 3
.L1372:
	addl	%r15d, %r15d
	movslq	%r15d, %rsi
	salq	$3, %rsi
.L1320:
	movq	%r14, %rdi
	movl	%r8d, 16(%rsp)
	movq	%rdx, 8(%rsp)
	call	fe_realloc
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdx
	movq	%rax, %r14
.L1319:
	movl	0(%r13), %eax
	movq	%rdx, (%r14,%rbx,8)
	movq	%r13, %rdx
	addq	$1, %rbx
	addq	$32, %r13
	cmpl	$7, %eax
	je	.L1371
.L1321:
	movq	%r13, %rax
	subq	toks(%rip), %rax
	sarq	$5, %rax
	movl	%eax, tp(%rip)
	call	surf_skip_payload
	movslq	tp(%rip), %rax
	movq	toks(%rip), %rdx
	salq	$5, %rax
	addq	%rax, %rdx
	movq	%rdx, %r13
	movl	(%rdx), %eax
	testl	%eax, %eax
	je	.L1347
	cmpl	$7, %eax
	jne	.Lsurf_var_ident
	movl	%ebx, %r8d
	subl	$1, %r8d
	movl	tp(%rip), %ebp
	jmp	.L1371
.Lsurf_var_ident:
	cmpl	$1, %eax
	jne	.L1353
	leal	(%r12,%rbx), %ebp
	movq	8(%rdx), %rdx
	movl	%ebx, %r8d
	movl	%ebp, tp(%rip)
	cmpl	%ebx, %r15d
	jg	.L1319
	testl	%r15d, %r15d
	jne	.L1372
	movl	$32, %esi
	movl	$4, %r15d
	jmp	.L1320
	.p2align 4,,10
	.p2align 3
.L1293:
	addl	$3, %eax
	leaq	32(%rbx,%rdx), %rdx
	cltq
.L1296:
	movq	%rdx, %rcx
	cmpl	$1, (%rdx)
	jne	.L1373
	addq	$64, %rdx
	cmpl	$13, 32(%rcx)
	je	.L1337
	movl	%eax, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1297
	.p2align 4,,10
	.p2align 3
.L1361:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1291
	.p2align 4,,10
	.p2align 3
.L1358:
	leaq	.LC151(%rip), %rdi
	call	match_id
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1354
.L1330:
	movl	$1, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	jmp	.L1294
	.p2align 4,,10
	.p2align 3
.L1357:
	addl	$1, %edx
	leaq	.LC148(%rip), %rdi
	movl	%edx, tp(%rip)
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbx, %rax
	testb	%cl, %cl
	je	.L1374
	cmpl	$33, (%rax)
	jne	.L1330
.L1354:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1330
	.p2align 4,,10
	.p2align 3
.L1371:
	leal	1(%r8), %ebx
	movq	%rbx, %r12
	salq	$3, %rbx
.L1317:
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
	call	fe_free
	movl	nenums(%rip), %eax
	movq	enums(%rip), %rdi
	leal	1(%rax), %ebp
	movslq	%ebp, %rax
	leaq	(%rax,%rax,2), %rbx
	leaq	0(,%rbx,8), %rsi
	call	fe_realloc
	movl	%ebp, nenums(%rip)
	movq	%rax, enums(%rip)
	leaq	-24(%rax,%rbx,8), %rax
	movq	24(%rsp), %rbx
	movq	%r13, 8(%rax)
	movq	%rbx, (%rax)
	movl	%r12d, 16(%rax)
	jmp	.L1294
	.p2align 4,,10
	.p2align 3
.L1362:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1300
	.p2align 4,,10
	.p2align 3
.L1360:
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
.L1283:
	movq	40(%rsp), %rbx
	addq	$88, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1359:
	.cfi_def_cfa_offset 96
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1333
	.p2align 4,,10
	.p2align 3
.L1368:
	addl	$1, %ecx
	leaq	32(%rbx,%rax), %rdx
	movl	%ecx, tp(%rip)
	movl	(%rdx), %esi
	jmp	.L1313
.L1337:
	addq	$2, %rax
	jmp	.L1296
.L1285:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	tp(%rip), %eax
	jmp	.L1288
.L1364:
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
	jmp	.L1304
.L1370:
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	jmp	.L1317
.L1355:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1286
.L1353:
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movl	24(%rdx), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1366:
	movl	24(%rcx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC112(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1347:
	movl	24(%rdx), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC112(%rip), %rdi
	call	die
.L1351:
	movl	24(%rcx), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1363:
	movl	24(%rdi), %eax
	movl	%esi, %ecx
	movl	$6, %edx
	leaq	.LC112(%rip), %rdi
	movl	%r8d, tp(%rip)
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1373:
	subl	$1, %eax
	leaq	.LC105(%rip), %rdi
	movl	%eax, tp(%rip)
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	call	die
.L1369:
	movl	24(%rdi), %esi
	movl	%eax, %ecx
	xorl	%eax, %eax
	movl	$6, %edx
	leaq	.LC112(%rip), %rdi
	movl	%r8d, tp(%rip)
	call	die
.L1374:
	movl	24(%rax), %esi
	leaq	.LC150(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1356:
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movl	24(%rcx), %esi
	leaq	.LC105(%rip), %rdi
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
.L1332:
	movslq	tp(%rip), %rax
	leaq	.LC138(%rip), %rsi
	leaq	.LC152(%rip), %rdi
	salq	$5, %rax
	addq	%rbx, %rax
	movq	8(%rax), %rdx
	movl	(%rax), %ecx
	cmpl	$1, %ecx			/* only names carry text: anything else crashed %s */
	cmovne	%rsi, %rdx
	testq	%rdx, %rdx
	cmove	%rsi, %rdx
	movl	24(%rax), %esi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE121:
	.size	parse_file_buf.isra.0, .-parse_file_buf.isra.0
	.section	.rodata.str1.1
.LC153:
	.string	"check: missing main"
	.text
	.p2align 4
	.globl	load_pipeline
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
	movq	%rdi, cur_src_path(%rip)
	movl	$0, gc_on(%rip)
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset 3, -40
	subq	$8, %rsp
	.cfi_def_cfa_offset 48
	movq	toks(%rip), %rdi
	movq	$0, arena(%rip)
	movq	$0, arena_cap(%rip)
	movq	$0, arena_n(%rip)
	call	fe_free
	leaq	.LC139(%rip), %rax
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
	call	fe_realloc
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
	jle	.L1376
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1377:
	leaq	0(%rbp,%rbp,2), %r12
	salq	$5, %r12
	leaq	(%rbx,%r12), %rdx
	movq	%rdx, (%rsp)
	cmpq	$0, cmd_path(%rip)		/* our own commands were checked by the tests: `lyn --check tools/cmd/...` */
	jne	.Ltyfn
	movl	$0, chk_n(%rip)
	movq	0(%rdx), %rax
	movq	%rax, chk_mod(%rip)
	movq	%rdx, chk_fn(%rip)
	movq	%rdx, %rdi
	call	ty_bind_fn
	movq	(%rsp), %rsi
	movq	48(%rsi), %rdi
	testq	%rdi, %rdi
	je	.Lck_nopre
	call	check_expr
.Lck_nopre:
	movq	(%rsp), %rdx
	cmpq	$0, 56(%rdx)
	je	.Lck_nopost
	leaq	.LCret(%rip), %rdi
	movl	36(%rdx), %esi
	call	ty_push
	movq	(%rsp), %rsi
	movq	56(%rsi), %rdi
	call	check_expr
	subl	$1, chk_n(%rip)
.Lck_nopost:
	movq	(%rsp), %rdx
	movl	88(%rdx), %esi
	movq	80(%rdx), %rdi
	call	check_stmts
	movq	(%rsp), %rdx
	movl	88(%rdx), %eax
	testl	%eax, %eax
	jle	.Ltyfn
	subl	$1, %eax
	cltq
	salq	$7, %rax
	addq	80(%rdx), %rax
	cmpl	$0, (%rax)
	jne	.Ltyfn
	movq	16(%rax), %rax
	testq	%rax, %rax
	je	.Ltyfn
	movl	4(%rax), %edi
	movq	(%rsp), %rdx
	movl	36(%rdx), %esi
	testl	%esi, %esi			/* U: a final call is a statement, its value is dropped */
	jne	.Ltyfn_c
	cmpl	$3, (%rax)
	je	.Ltyfn
.Ltyfn_c:
	call	ty_ok
	testl	%eax, %eax
	jne	.Ltyfn
	call	ty_die
.Ltyfn:
	movl	$0, chk_n(%rip)
	movq	fns(%rip), %rbx
	leaq	.LC85(%rip), %rsi
	movq	8(%rbx,%r12), %rdi
	call	qcmp
	testl	%eax, %eax
	sete	%al
	addq	$1, %rbp
	orl	%eax, %r13d
	cmpl	%ebp, nfns(%rip)
	jg	.L1377
	movq	$0, chk_mod(%rip)
	movq	$0, chk_fn(%rip)
	testb	%r13b, %r13b
	je	.L1376
	cmpq	$0, img_at(%rip)
	jne	2f
	cmpl	$16384, tok_cap(%rip)		/* the pieces of the text of a big program are not needed any more: 32 bytes each */
	jl	1f
2:	movq	toks(%rip), %rdi
	call	fe_free
	movq	$0, toks(%rip)
	movl	$0, tok_cap(%rip)
	movl	$0, tok_n(%rip)
	xorl	%edi, %edi
	call	malloc_trim@PLT
1:	movl	$1, gc_on(%rip)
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
.L1376:
	.cfi_restore_state
	leaq	.LC153(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE91:
	.size	load_pipeline, .-load_pipeline

/* F-HOT-01: re-parse patch file into same arena; replace fn bodies by name */
	.globl	merge_patch_pipeline
	.type	merge_patch_pipeline, @function
merge_patch_pipeline:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	toks(%rip), %rdi
	call	fe_free
	movq	$0, toks(%rip)
	movl	$0, tok_cap(%rip)
	movl	$0, tok_n(%rip)
	movq	%rbx, %rdi
	movq	%rbx, cur_src_path(%rip)
	call	read_file
	movq	%rax, %r12
	movl	$1, hot_fn_replace(%rip)
	movq	%r12, %rdi
	call	parse_file_buf.isra.0
	movl	$0, hot_fn_replace(%rip)
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	merge_patch_pipeline, .-merge_patch_pipeline

	.section	.rodata.str1.1
.LC154:
	.string	" +kernels"
.LC155:
	.string	"%s.aot.S"
	.section	.rodata.str1.8
	.align 8
.LC156:
	.string	"cc -O2 -pthread -Wa,--noexecstack -o '%s' '%s' '%s/src/kernel/x86_64/i64_add.S' '%s/src/kernel/x86_64/i64_sub.S' '%s/src/kernel/x86_64/i64_mul.S' '%s/src/host/x86_64/aot_rt.S'"
	.section	.rodata.str1.1
.LC157:
	.string	"cc -O2 -pthread -Wa,--noexecstack -o '%s' '%s' '%s/src/host/x86_64/aot_rt.S'"
.LC158:
	.string	"aot link failed"
.LC159:
	.string	"aot %s \342\206\222 %s (asm %s%s)\n"
	.text
	.p2align 4
	.globl	aot_build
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
	leaq	.LC155(%rip), %rdx
	movq	%rbx, %rcx
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	aot_emit_all
	call	lyn_root			/* #550: LYN_ROOT, else $HOME/Projects/lyn, else . */
	movq	%rax, %r9
.L1382:
	movl	aot_use_kernels(%rip), %esi
	leaq	512(%rsp), %rbp
	testl	%esi, %esi
	je	.L1383
	/* stack args: root×3 (2 kernels + aot_rt); r9=root for 1st kernel; r8=asm.
	   3 args = 24 bytes would leave %rsp misaligned at the call: pad 8 above them. */
	subq	$8, %rsp
	.cfi_def_cfa_offset 2616
	pushq	%r9
	.cfi_def_cfa_offset 2624
	pushq	%r9
	.cfi_def_cfa_offset 2632
	pushq	%r9
	.cfi_def_cfa_offset 2640
	movq	%rbx, %rcx
	leaq	.LC156(%rip), %rdx
	movq	%rbp, %rdi
	movl	$2048, %esi
	xorl	%eax, %eax
	leaq	32(%rsp), %r8
	call	snprintf@PLT
	addq	$32, %rsp
	.cfi_def_cfa_offset 2608
.L1384:
	movq	%rbp, %rdi
	call	system@PLT
	testl	%eax, %eax
	jne	.L1391
	movl	aot_use_kernels(%rip), %eax
	movq	%rsp, %r8
	movq	%rbx, %rcx
	movq	%r12, %rdx
	leaq	.LC154(%rip), %r9
	cmpl	$0, aot_quiet(%rip)
	jne	.Laot_built_quiet
	movq	stderr(%rip), %rdi
	leaq	.LC159(%rip), %rsi
	testl	%eax, %eax
	leaq	.LC138(%rip), %rax
	cmove	%rax, %r9
	xorl	%eax, %eax
	call	fprintf@PLT
.Laot_built_quiet:
	movq	2568(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1392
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
.L1383:
	.cfi_restore_state
	movq	%rsp, %r8
	movq	%rbx, %rcx
	leaq	.LC157(%rip), %rdx
	movq	%rbp, %rdi
	movl	$2048, %esi
	xorl	%eax, %eax
	call	snprintf@PLT
	jmp	.L1384
.L1391:
	leaq	.LC158(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1392:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE107:
	.size	aot_build, .-aot_build
	.section	.rodata.str1.1
.LC160:
	.string	"%s/src/lang/%s.lyn"
.LC161:
	.string	"%s/%s.lyn"
.LC162:
	.string	"import: cannot open %s"
.LC162b:
	.string	"%s/%s.lyn"
.LCimp_std:
	.string	"%s/std/%s.lyn"
.LCimp_inlang:
	.string	"/src/lang/"
.LCimp_shadow:
	.string	"lyn: warning: import `%s` loads the built-in src/lang/%s.lyn and ignores %s (rename your module)\n"
	.section	.rodata.str1.8
	.align 8
.LC300:
	.string	"E300: module `%s` has no member `%s`"
	.section	.rodata.str1.1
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
	/* #532: warn when a file beside the importer is shadowed by a src/lang built-in */
	movq	cur_src_path(%rip), %rdi
	testq	%rdi, %rdi
	je	.Limp0_no
	leaq	.LCimp_inlang(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.Limp0_no
	call	lyn_root
	movl	$1024, %esi
	leaq	32(%rsp), %rdi
	leaq	.LC160(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	movq	%rbx, %r8
	call	snprintf@PLT
	leaq	.LC10(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.Limp0_no
	movq	%rax, %rdi
	call	fclose@PLT
	movq	cur_src_path(%rip), %rdi
	testq	%rdi, %rdi
	je	.Limp0_no
	movl	$47, %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.Limp0_cwd
	movb	$0, (%rax)
	movq	%rax, %r12
	leaq	32(%rsp), %rdi
	movl	$1024, %esi
	leaq	.LC162b(%rip), %rdx
	movq	cur_src_path(%rip), %rcx
	movq	%rbx, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	movb	$47, (%r12)
	jmp	.Limp0_try
.Limp0_cwd:
	leaq	32(%rsp), %rdi
	movl	$1024, %esi
	leaq	.LC162b(%rip), %rdx
	leaq	.LC96(%rip), %rcx
	movq	%rbx, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
.Limp0_try:
	leaq	.LC10(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.Limp0_no
	movq	%rax, %rdi
	call	fclose@PLT
	movq	stderr(%rip), %rdi
	leaq	.LCimp_shadow(%rip), %rsi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	leaq	32(%rsp), %r8
	xorl	%eax, %eax
	call	fprintf@PLT
.Limp0_no:
	call	lyn_root
	movl	$1024, %esi
	leaq	32(%rsp), %rdi
	leaq	.LC160(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	movq	%rbx, %r8
	call	snprintf@PLT
	leaq	.LC10(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	testq	%rax, %rax
	je	.L1404
	movq	%rbp, 1088(%rsp)
	movq	%rax, %r12
	.cfi_offset 6, -48
.L1394:
	movl	nloaded(%rip), %eax
	testl	%eax, %eax
	jle	.L1395
	movq	loaded(%rip), %rbx
	leaq	(%rbx,%rax,8), %rbp
	jmp	.L1397
	.p2align 4,,10
	.p2align 3
.L1405:
	addq	$8, %rbx
	cmpq	%rbp, %rbx
	je	.L1395
.L1397:
	movq	(%rbx), %rdi
	leaq	32(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L1405
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L1393
	.p2align 4,,10
	.p2align 3
.L1395:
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
	call	fe_malloc
	movq	%r12, %rcx
	movq	%rbp, %rdx
	movl	$1, %esi
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	fread@PLT
	movb	$0, (%rbx,%rbp)
	movq	%r12, %rdi
	call	fclose@PLT
	movq	%rbx, %rdi			/* a command: only what it uses of the module */
	movq	%rbp, %rsi
	leaq	32(%rsp), %rdx
	call	prune
	movl	nloaded(%rip), %eax
	movq	loaded(%rip), %rdi
	leal	1(%rax), %r12d
	movslq	%r12d, %rbp
	salq	$3, %rbp
	movq	%rbp, %rsi
	call	fe_realloc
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
	/* nested imports resolve beside THIS module: cur_src_path := its path */
	movl	nloaded(%rip), %eax
	movq	loaded(%rip), %rdx
	movq	-8(%rdx,%rax,8), %rdx
	movq	cur_src_path(%rip), %rcx
	movq	%rcx, (%rsp)
	movq	%rdx, cur_src_path(%rip)
	call	parse_file_buf.isra.0
	movq	(%rsp), %rcx
	movq	%rcx, cur_src_path(%rip)
	movq	%rbx, %rdi
	call	fe_free
	movq	toks(%rip), %rdi		/* those of the module */
	call	fe_free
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
.L1393:
	movq	1064(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1406
	movq	1088(%rsp), %rbp
	.cfi_restore 6
	movq	1080(%rsp), %rbx
	movq	1096(%rsp), %r12
	addq	$1128, %rsp
	.cfi_def_cfa_offset 8
	ret
.L1404:
	.cfi_def_cfa_offset 1136
	call	lyn_root
	movq	%rbx, %r8
	movl	$1024, %esi
	leaq	.LC161(%rip), %rdx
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
	jne	.L1394
	/* third path: dirname(cur_src_path)/name.lyn */
	movq	cur_src_path(%rip), %rdi
	testq	%rdi, %rdi
	je	.Limp_std
	movl	$47, %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.Limp_cwd
	/* NUL-terminate the dirname temporarily */
	movb	$0, (%rax)
	movq	%rax, %r12		/* save slash pos to restore */
	/* snprintf(buf, 1024, "%s/%s.lyn", dirname, name) */
	leaq	32(%rsp), %rdi
	movl	$1024, %esi
	leaq	.LC162b(%rip), %rdx
	movq	cur_src_path(%rip), %rcx
	movq	%rbx, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	/* restore the '/' */
	movb	$47, (%r12)
	jmp	.Limp_try3
.Limp_cwd:
	/* no slash: file is in cwd; try "./%s.lyn" */
	leaq	32(%rsp), %rdi
	movl	$1024, %esi
	leaq	.LC162b(%rip), %rdx
	leaq	.LC96(%rip), %rcx
	movq	%rbx, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
.Limp_try3:
	leaq	.LC10(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	jne	.L1394
.Limp_std:
	/* fourth path: $LYN_ROOT/std/name.lyn */
	call	lyn_root
	leaq	32(%rsp), %rdi
	movl	$1024, %esi
	leaq	.LCimp_std(%rip), %rdx
	movq	%rax, %rcx
	movq	%rbx, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	.LC10(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	jne	.L1394
	/* fifth path: ./name.lyn (cwd) */
	leaq	32(%rsp), %rdi
	movl	$1024, %esi
	leaq	.LC162b(%rip), %rdx
	leaq	.LC96(%rip), %rcx
	movq	%rbx, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	.LC10(%rip), %rsi
	leaq	32(%rsp), %rdi
	call	fopen@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	jne	.L1394
.Limp_die:
	movq	%rbx, %rsi
	leaq	.LC162(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L1406:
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
.LC163:
	.string	"/tmp/lyn_wire_inbox.jsonl"
.LC165:
	.string	", "
.LC166:
	.string	"%lld"
.LC167:
	.string	"%s"
.LC168:
	.string	"]"
.LC169:
	.string	"clamp"
.LC170:
	.string	"speak_k_sum"
.LC171:
	.string	"speak_k_r_sum"
.LC172:
	.string	"speak_k_ok"
.LC173:
	.string	"speak_k_ping"
.LC174:
	.string	"speak_k_pong"
.LC175:
	.string	"speak_k_goal"
.LC176:
	.string	"speak_k_step"
.LC177:
	.string	"speak_r_I"
.LC178:
	.string	"speak_r_S"
.LC179:
	.string	"speak_r_U"
.LC180:
	.string	"speak_b_none"
.LC181:
	.string	"join3"
.LC182:
	.string	"read_file path"
.LC183:
	.string	"E_FS: open %s"
.LC184:
	.string	"wb"
.LC185:
	.string	"E_FS: write %s"
.LC186:
	.string	"\"k\""
.LC187:
	.string	"?"
.LC188:
	.string	"Tn|"
.LC189:
	.string	"V|"
.LC190:
	.string	"Inf|"
.LC191:
	.string	"-"
.LC192:
	.string	"Tn"
.LC193:
	.string	"V"
.LC194:
	.string	"Inf"
.LC195:
	.string	"http_get url"
.LC196:
	.string	"E_NET: bad url"
	.section	.rodata.str1.8
	.align 8
.LC197:
	.string	"e=$(readlink /proc/$PPID/exe); \"$e\" --eval \"${LYN_ROOT:-${e%%/target/*}}/tools/fetch.lyn\" '%s' 2>/dev/null"
	.section	.rodata.str1.1
.LC198:
	.string	"E_NET: tools/fetch.lyn"
.LC199:
	.string	"E_NET: http_get failed"
.LC200:
	.string	"LYN_WIRE_INBOX"
.LC201:
	.string	"LYN_ZAP_INBOX"
.LC202:
	.string	"ab"
.LC203:
	.string	"E_FS: inbox %s"
.LC204:
	.string	"h.offer"
.LC205:
	.string	"h.claim"
.LC206:
	.string	"eval: unknown %s"
.LCev_ss:
	.string	"str_slice"
.LCev_sc:
	.string	"str_contains"
.LCev_ssb:
	.string	"str_slice: need (Str, Int, Int)"
.LCev_scb:
	.string	"str_contains: need (Str, Str)"
	.text
	.p2align 4
	.globl	eval_call_core
	.type	eval_call_core, @function
eval_call_core:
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
	subq	$2056, %rsp
	.cfi_def_cfa_offset 2112
	movq	%fs:40, %r15
	movq	%r15, 2048(%rsp)
	movl	%ecx, %r15d
	movl	ec_user(%rip), %eax		/* known to be a user function (kits.S) */
	testl	%eax, %eax
	jne	.Lec_user
	call	qcmp
	testl	%eax, %eax
	je	.L1607
	leaq	.LCev_ss(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lev_str_slice
	leaq	.LCev_sc(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lev_str_contains
	leaq	.LC27(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1608
	leaq	.LC35(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1609
	leaq	.LC36(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1610
	leaq	.LC169(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1611
	leaq	.LC37(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1612
	leaq	.LC44(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1613
	leaq	.LC170(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1614
	leaq	.LC171(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1615
	leaq	.LC172(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1616
	leaq	.LC173(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1617
	leaq	.LC174(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1618
	leaq	.LC175(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1619
	leaq	.LC176(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1620
	leaq	.LC177(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1621
	leaq	.LC178(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1622
	leaq	.LC179(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1623
	leaq	.LC180(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1624
	leaq	.LC181(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1625
	leaq	.LC21(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1443
	leaq	.LC23(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1443
	leaq	.LC22(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1626
	leaq	.LC28(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1627
	leaq	.LC29(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1628
	leaq	.LC31(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1629
	leaq	.LC45(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1630
	leaq	.LC33(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1631
	leaq	.LC34(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1632
	leaq	.LC32(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1633
	leaq	.LC25(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1634
	leaq	.LC19(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1496
	leaq	.LC30(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1496
	leaq	.LC38(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1511
	leaq	.LC40(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1511
	leaq	.LC39(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1519
	leaq	.LC41(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1519
	leaq	.LC42(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1530
	leaq	.LC43(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1530
	leaq	.LC18(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1635
	jmp	.Lec_try
.Lec_user:
	movl	$0, ec_user(%rip)
	cmpl	$2, %eax
	je	.Lec_find			/* no variable has a dot in its name */
.Lec_try:
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	movq	%r12, %rdx
	movl	%r15d, %ecx
	call	surf_try_closure
	testl	%eax, %eax
	jne	.L1407
.Lec_find:
	movq	%rbp, %rdi
	call	find_fn
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L1636
.L1537:
	movslq	%r15d, %rdi
	xorl	%ebp, %ebp
	imulq	$40, %rdi, %rdi
	call	aalloc
	leaq	32(%rsp), %rdx
	movq	%rax, %r8
	jmp	.L1544
.L1545:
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
.L1544:
	cmpl	%ebp, %r15d
	jg	.L1545
	movq	%r8, %rdx
	movq	%r13, %rsi
	movq	%rbx, %rdi
	call	eval_fn
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1607:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	movl	%eax, (%rsp)
	call	eval_expr
	movl	272(%rsp), %eax
	movl	(%rsp), %edx
	cmpl	$2, %eax
	je	.L1637
	movq	280(%rsp), %rsi
	cmpl	$1, %eax
	je	.L1638
	cmpl	$3, %eax
	je	.L1639
	cmpl	$4, %eax
	je	.L1640
	leaq	272(%rsp), %rdi
	call	surf_print
	testl	%eax, %eax
	jne	.L1601
	leaq	.LC138(%rip), %rdi
	call	puts@PLT
.L1601:
	movl	$0, (%rbx)
	pxor	%xmm0, %xmm0
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L1407:
	movq	2048(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1641
	addq	$2056, %rsp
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
.L1610:
	.cfi_restore_state
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movq	280(%rsp), %rdx
	movq	%rdx, %rax
	negq	%rax
	cmovs	%rdx, %rax
.L1602:
	pxor	%xmm0, %xmm0
	movl	$1, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1407
.Lev_str_slice:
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
	jne	.Lev_ss_bad
	cmpl	$1, 224(%rsp)
	jne	.Lev_ss_bad
	cmpl	$1, 272(%rsp)
	jne	.Lev_ss_bad
	movq	192(%rsp), %rdi
	testq	%rdi, %rdi
	je	.Lev_ss_bad
	call	strlen@PLT
	movq	%rax, %r13
	movq	232(%rsp), %rcx
	movq	280(%rsp), %rdx
	xorl	%esi, %esi
	testq	%rcx, %rcx
	cmovs	%rsi, %rcx
	cmpq	%r13, %rcx
	cmovg	%r13, %rcx
	testq	%rdx, %rdx
	cmovs	%rsi, %rdx
	cmpq	%r13, %rdx
	cmovg	%r13, %rdx
	cmpq	%rcx, %rdx
	cmovl	%rcx, %rdx
	movq	%rcx, %rbp
	subq	%rcx, %rdx
	movq	%rdx, %r14
	leaq	1(%rdx), %rdi
	call	aalloc
	movq	%rax, %r13
	movq	%rax, %rdi
	movq	192(%rsp), %rsi
	addq	%rbp, %rsi
	movq	%r14, %rdx
	call	memcpy@PLT
	movb	$0, (%r13,%r14)
	movq	%r13, %rbp
	jmp	.L1466
.Lev_ss_bad:
	leaq	.LCev_ssb(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Lev_str_contains:
	movq	(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 176(%rsp)
	jne	.Lev_sc_bad
	cmpl	$2, 224(%rsp)
	jne	.Lev_sc_bad
	movq	192(%rsp), %rdi
	movq	240(%rsp), %rsi
	testq	%rdi, %rdi
	je	.Lev_sc_bad
	testq	%rsi, %rsi
	je	.Lev_sc_bad
	call	strstr@PLT
	testq	%rax, %rax
	setne	%al
	movzbl	%al, %eax
	jmp	.L1468
.Lev_sc_bad:
	leaq	.LCev_scb(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1608:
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
.L1466:
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rbp, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1609:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movq	288(%rsp), %rdi
	call	strlen@PLT
	jmp	.L1602
	.p2align 4,,10
	.p2align 3
.L1611:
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
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1612:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	movl	304(%rsp), %edx
	testl	%edx, %edx
	jle	.L1548
	movq	296(%rsp), %rax
	leaq	(%rdx,%rdx,4), %rdx
	addq	$8, %rax
	leaq	(%rax,%rdx,8), %rcx
	xorl	%edx, %edx
	.p2align 4
	.p2align 4
	.p2align 3
.L1427:
	addq	(%rax), %rdx
	addq	$40, %rax
	cmpq	%rax, %rcx
	jne	.L1427
.L1426:
	pxor	%xmm0, %xmm0
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1613:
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
	jle	.L1429
	movq	296(%rsp), %rax
	movq	%rdi, %rdx
	leaq	-40(%rax), %rsi
	leaq	(%rsi,%rbp), %rax
	.p2align 6
	.p2align 4
	.p2align 3
.L1430:
	movdqu	(%rax), %xmm0
	subq	$40, %rax
	addq	$40, %rdx
	movups	%xmm0, -40(%rdx)
	movdqu	56(%rax), %xmm0
	movups	%xmm0, -24(%rdx)
	movq	72(%rax), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rsi, %rax
	jne	.L1430
.L1429:
	movl	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%rdi, 24(%rbx)
	movl	%r12d, 32(%rbx)
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1614:
	movl	$6, %edi
	call	aalloc
	movl	$109, %ecx
	movl	$1970482804, (%rax)
	movw	%cx, 4(%rax)
.L1529:
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1637:
	movq	288(%rsp), %rdi
	call	puts@PLT
	jmp	.L1601
	.p2align 4,,10
	.p2align 3
.L1620:
	movl	$7, %edi
	call	aalloc
	movl	$1953705584, (%rax)
	movl	$7366004, 3(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1639:
	testq	%rsi, %rsi
	leaq	.LC117(%rip), %rdi
	leaq	.LC115(%rip), %rax
	cmovne	%rax, %rdi
	call	puts@PLT
	jmp	.L1601
	.p2align 4,,10
	.p2align 3
.L1615:
	movl	$6, %edi
	call	aalloc
	movl	$109, %edx
	movl	$1970482802, (%rax)
	movw	%dx, 4(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1638:
	leaq	.LC14(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1601
	.p2align 4,,10
	.p2align 3
.L1640:
	movl	304(%rsp), %r12d
	movl	$91, %edi
	movl	%edx, (%rsp)
	movq	296(%rsp), %rbp
	call	putchar@PLT
	testl	%r12d, %r12d
	jle	.L1415
	movl	0(%rbp), %eax
	movl	(%rsp), %edx
	cmpl	$1, %eax
	je	.L1642
.L1417:
	cmpl	$2, %eax
	je	.L1643
.L1418:
	addl	$1, %edx
	cmpl	%edx, %r12d
	je	.L1415
	addq	$40, %rbp
	leaq	.LC165(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, (%rsp)
	call	printf@PLT
	movl	0(%rbp), %eax
	movl	(%rsp), %edx
	cmpl	$1, %eax
	jne	.L1417
.L1642:
	movq	8(%rbp), %rsi
	leaq	.LC166(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, (%rsp)
	call	printf@PLT
	movl	(%rsp), %edx
	jmp	.L1418
	.p2align 4,,10
	.p2align 3
.L1643:
	movq	16(%rbp), %rsi
	leaq	.LC167(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, (%rsp)
	call	printf@PLT
	movl	(%rsp), %edx
	jmp	.L1418
	.p2align 4,,10
	.p2align 3
.L1415:
	leaq	.LC168(%rip), %rdi
	call	puts@PLT
	jmp	.L1601
	.p2align 4,,10
	.p2align 3
.L1616:
	movl	$5, %edi
	call	aalloc
	movl	$1802448481, (%rax)
	movb	$0, 4(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1617:
	movl	$7, %edi
	call	aalloc
	movl	$1768959607, (%rax)
	movl	$6778473, 3(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1618:
	movl	$7, %edi
	call	aalloc
	movl	$1869622903, (%rax)
	movl	$6778479, 3(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1619:
	movl	$7, %edi
	call	aalloc
	movl	$1869033072, (%rax)
	movl	$7102831, 3(%rax)
	jmp	.L1529
.L1443:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1644
	movq	288(%rsp), %rdi
	leaq	.LC10(%rip), %rsi
	movq	288(%rsp), %r14
	call	fopen_text
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L1645
	movq	%rax, %rdi
	call	fread_all
	movq	%rax, %rbp
	movq	%r12, %rdi
	call	fclose@PLT
	jmp	.L1466
.L1621:
	movl	$2, %edi
	movl	$73, %r15d
	call	aalloc
	movw	%r15w, (%rax)
	jmp	.L1529
.L1548:
	xorl	%edx, %edx
	jmp	.L1426
.L1622:
	movl	$2, %edi
	movl	$83, %r14d
	call	aalloc
	movw	%r14w, (%rax)
	jmp	.L1529
.L1623:
	movl	$2, %edi
	movl	$85, %r13d
	call	aalloc
	movw	%r13w, (%rax)
	jmp	.L1529
.L1624:
	movl	$2, %edi
	movl	$45, %r12d
	call	aalloc
	movw	%r12w, (%rax)
	jmp	.L1529
.L1625:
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
	jmp	.L1407
.L1626:
	movq	(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	eval_expr
	movq	240(%rsp), %r14
	movq	8(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	leaq	.LC184(%rip), %rsi
	movq	%r14, %rdi
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1646
	movq	288(%rsp), %rdi
	movq	%rax, %rsi
	call	fputs@PLT
	movl	%eax, %r12d
	movq	%rbp, %rdi			/* a full disk may show only when it closes */
	call	fclose@PLT
	orl	%r12d, %eax
	js	.L1646
	leaq	.LC138(%rip), %rbp		/* --check says that it gives a text: an empty one */
	jmp	.L1466
.L1627:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1647
	movq	288(%rsp), %rdi
	call	getenv@PLT
	leaq	.LC138(%rip), %rdx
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
	jmp	.L1529
.L1628:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1648
	movq	288(%rsp), %rdi
	leaq	.LC186(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1458
	leaq	3(%rax), %rdi
	movl	$58, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.L1458
	movabsq	$288230380446679552, %rcx
	jmp	.L1459
.L1650:
	btq	%rdx, %rcx
	jnc	.L1649
	addq	$1, %rax
.L1459:
	movzbl	(%rax), %edx
	cmpb	$58, %dl
	jbe	.L1650
.L1458:
	leaq	.LC138(%rip), %rdi
	call	astr
	movq	%rax, %rcx
.L1457:
	xorl	%r10d, %r10d
	xorl	%r11d, %r11d
	xorl	%ebp, %ebp
	movl	$2, (%rbx)
	movq	%r10, 8(%rbx)
	movq	%rcx, 16(%rbx)
	movq	%r11, 24(%rbx)
	movl	%ebp, 32(%rbx)
	jmp	.L1407
.L1629:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1629i
	movq	288(%rsp), %rbp
.L1463:
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1466
	movl	$2, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1466
	movl	$4, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1466
	movq	%rbp, %rsi
	leaq	.LC188(%rip), %rdi
	call	acat
	movq	%rax, %rbp
	jmp	.L1466
.L1641:
	call	__stack_chk_fail@PLT
.L1649:
	cmpb	$34, %dl
	jne	.L1458
	leaq	1(%rax), %rbp
	movl	$34, %esi
	movq	%rbp, %rdi
	call	strchr@PLT
	testq	%rax, %rax
	je	.L1458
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
	jmp	.L1457
.L1631:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1606
	movq	288(%rsp), %rbp
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1651
	movl	$2, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1652
	movl	$4, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L1606
	leaq	.LC194(%rip), %rdi
	call	astr
	jmp	.L1529
.L1630:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	movl	%eax, (%rsp)
	call	eval_expr
	cmpl	$2, 272(%rsp)
	movl	(%rsp), %eax
	jne	.L1468
	movq	288(%rsp), %rdi
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
.L1468:
	pxor	%xmm0, %xmm0
	xorl	%r9d, %r9d
	movl	$3, (%rbx)
	movq	%rax, 8(%rbx)
	movl	%r9d, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1407
.L1462:
	leaq	.LC187(%rip), %rdi
	call	astr
	movq	%rax, %rbp
	jmp	.L1463
.L1629i:
	cmpl	$1, 272(%rsp)
	jne	.L1462
	movq	280(%rsp), %rcx
	leaq	ta_iobuf(%rip), %rdi
	movl	$32, %esi
	leaq	.LCta(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	ta_iobuf(%rip), %rbp
	jmp	.L1463
ta_parse_int:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rdi, %rbp
	movq	$0, %r12
.Ltpi_v:
	movzbl	(%rbx), %ecx
	testl	%ecx, %ecx
	je	.Ltpi_y
	cmpl	$48, %ecx
	jl	.Ltpi_n
	cmpl	$57, %ecx
	jg	.Ltpi_n
	subl	$48, %ecx
	imulq	$10, %r12
	addq	%rcx, %r12
	addq	$1, %rbx
	jmp	.Ltpi_v
.Ltpi_n:
	xorl	%eax, %eax
	jmp	.Ltpi_d
.Ltpi_y:
	cmpq	%rbp, %rbx
	je	.Ltpi_n
	movq	%r12, ta_pval(%rip)
	movl	$1, %eax
.Ltpi_d:
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
.L1632:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1653
	movq	288(%rsp), %rbp
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1654
	movl	$2, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1655
	movl	$4, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1656
.L1604:
	movl	$10, %ecx
	movq	%rbx, %rdi
	leaq	272(%rsp), %rsi
	rep movsl
	jmp	.L1407
.L1633:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1657
	movq	288(%rsp), %rbp
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1658
	movl	$4, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1659
	leaq	.LC189(%rip), %r12
	movl	$2, %edx
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1604
.L1484:
	movq	%rbp, %rsi
	movq	%r12, %rdi
	call	acat
	jmp	.L1529
.L1606:
	leaq	.LC191(%rip), %rdi
	call	astr
	jmp	.L1529
.L1496:
	leaq	.LC200(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %r14
	testq	%rax, %rax
	je	.L1498
	cmpb	$0, (%rax)
	jne	.L1499
.L1498:
	leaq	.LC201(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L1551
	cmpb	$0, (%rax)
	leaq	.LC163(%rip), %rdx
	cmovne	%rax, %rdx
	movq	%rdx, %r14
.L1499:
	leaq	.LC19(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1500
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1660
	leaq	.LC202(%rip), %rsi
	movq	%r14, %rdi
	movq	288(%rsp), %r12
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1661
	movq	%rax, %rsi
	movq	%r12, %rdi
	call	fputs@PLT
	cmpb	$0, (%r12)
	je	.L1503
	movq	%r12, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%r12,%rax)
	je	.L1503
	movq	%rbp, %rsi
	movl	$10, %edi
	call	fputc@PLT
.L1503:
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	%r14, %rdi
	call	astr
	jmp	.L1529
.L1634:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1488
	movq	288(%rsp), %rcx
	movzbl	(%rcx), %eax
	movq	%rcx, %rdx
	testb	%al, %al
	jne	.L1489
	jmp	.L1490
.L1663:
	cmpb	$9, %al
	jg	.L1662
.L1492:
	movzbl	1(%rdx), %eax
	addq	$1, %rdx
	testb	%al, %al
	je	.L1490
.L1489:
	cmpb	$59, %al
	jle	.L1663
	cmpb	$96, %al
	je	.L1493
	cmpb	$124, %al
	jne	.L1492
.L1493:
	leaq	.LC196(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1490:
	leaq	.LC197(%rip), %rdx
	movl	$1536, %esi
	leaq	320(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	.LC144(%rip), %rsi
	leaq	320(%rsp), %rdi
	call	popen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1664
	leaq	http_buf(%rip), %rdi
	movq	%rax, %rcx
	movl	$65535, %edx
	movl	$1, %esi
	call	fread@PLT
	movq	%rbp, %rdi
	leaq	http_buf(%rip), %rdx
	movb	$0, (%rdx,%rax)
	call	pclose@PLT
	testl	%eax, %eax
	jne	.L1665
	leaq	http_buf(%rip), %rsi
	leaq	.LC188(%rip), %rdi
	call	acat
	jmp	.L1529
.L1488:
	leaq	.LC195(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1662:
	movabsq	$576461645656622080, %rsi
	btq	%rax, %rsi
	jnc	.L1492
	jmp	.L1493
.L1665:
	leaq	.LC199(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1664:
	leaq	.LC198(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1661:
	movq	%r14, %rsi
	leaq	.LC203(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1551:
	leaq	.LC163(%rip), %r14
	jmp	.L1499
.L1660:
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1500:
	leaq	.LC10(%rip), %rsi
	movq	%r14, %rdi
	call	fopen_text
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L1605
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
	je	.L1605
.L1505:
	movzbl	0(%rbp), %eax
	testb	%al, %al
	je	.L1666
	addq	$1, %rbp
	cmpb	$10, %al
	jne	.L1505
	cmpb	$0, 0(%rbp)
	cmovne	%rbp, %r12
	jmp	.L1505
.L1666:
	movq	%r12, %rdi
	call	strlen@PLT
	addq	%r12, %rax
	jmp	.L1508
.L1667:
	movzbl	-1(%rax), %edx
	cmpb	$10, %dl
	je	.L1510
	cmpb	$13, %dl
	jne	.L1509
.L1510:
	movb	$0, -1(%rax)
	subq	$1, %rax
.L1508:
	cmpq	%r12, %rax
	jne	.L1667
.L1509:
	movq	%r12, %rdi
	call	astr
	jmp	.L1529
.L1605:
	leaq	.LC138(%rip), %rdi
	call	astr
	jmp	.L1529
.L1656:
	leaq	4(%rbp), %rdi
	jmp	.Lta1660
.L1655:
	leaq	2(%rbp), %rdi
	jmp	.Lta1660
.L1654:
	leaq	3(%rbp), %rdi
.Lta1660:
	subq	$16, %rsp
	movq	%rdi, (%rsp)
	call	ta_parse_int
	testl	%eax, %eax
	je	.Lta1661
	movl	$1, (%rbx)
	movq	ta_pval(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	addq	$16, %rsp
	jmp	.L1407
.Lta1661:
	movq	(%rsp), %rdi
	addq	$16, %rsp
	call	astr
	jmp	.L1529
.L1653:
	leaq	.LC34(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1635:
	movq	(%r12), %rsi
	leaq	80(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	movq	96(%rsp), %r14
	leaq	128(%rsp), %rdi
	call	eval_expr
	movq	16(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	eval_expr
	movq	24(%r12), %rsi
	leaq	224(%rsp), %rdi
	movq	192(%rsp), %r15
	call	eval_expr
	movq	240(%rsp), %rax
	movq	32(%r12), %rsi
	leaq	272(%rsp), %rdi
	movq	%rax, (%rsp)
	call	eval_expr
	cmpl	$2, 128(%rsp)
	jne	.L1533
	movq	144(%rsp), %rbp
.L1534:
	cmpl	$2, 272(%rsp)
	jne	.L1535
	movq	288(%rsp), %r12
.L1536:
	movq	%r14, %rdi
	movq	%r14, %r13
	call	strlen@PLT
	movq	%rbp, %rdi
	movq	%rax, 8(%rsp)
	call	strlen@PLT
	movq	%r15, %rdi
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
	leaq	.LC95(%rip), %rdx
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
	jmp	.L1407
.L1530:
	xorl	%r8d, %r8d
	movl	%r8d, noffers(%rip)
	jmp	.L1601
.L1535:
	movq	280(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC166(%rip), %rdx
	leaq	1856(%rsp), %rdi
	leaq	1856(%rsp), %r12
	call	snprintf@PLT
	jmp	.L1536
.L1533:
	movq	136(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC166(%rip), %rdx
	leaq	320(%rsp), %rdi
	leaq	320(%rsp), %rbp
	call	snprintf@PLT
	jmp	.L1534
.L1519:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	eval_expr
	cmpl	$2, 272(%rsp)
	jne	.L1521
	movq	288(%rsp), %r14
.L1522:
	movsd	.LC164(%rip), %xmm2
	xorl	%r12d, %r12d
	movl	$-1, %ebp
	movsd	%xmm2, (%rsp)
	jmp	.L1523
.L1527:
	imulq	$24, %r12, %rdx
	addq	offers(%rip), %rdx
	movq	%r14, %rsi
	movq	(%rdx), %rdi
	movq	%rdx, 8(%rsp)
	call	qcmp
	testl	%eax, %eax
	jne	.L1526
	movq	8(%rsp), %rdx
	xorl	%esi, %esi
	movq	8(%rdx), %rdi
	call	strtod@PLT
	movsd	(%rsp), %xmm1
	comisd	%xmm1, %xmm0
	maxsd	%xmm1, %xmm0
	cmova	%r12d, %ebp
	movsd	%xmm0, (%rsp)
.L1526:
	addq	$1, %r12
.L1523:
	cmpl	%r12d, noffers(%rip)
	jg	.L1527
	cmpl	$-1, %ebp
	je	.L1606
	movl	%ebp, %eax
	leaq	.LC205(%rip), %rdi
	imulq	$24, %rax, %rax
	addq	offers(%rip), %rax
	movq	16(%rax), %rcx
	movq	8(%rax), %rsi
	movq	(%rax), %rdx
.L1603:
	call	mk_wire.constprop.0
	jmp	.L1529
.L1521:
	leaq	.LC187(%rip), %rdi
	call	astr
	movq	%rax, %r14
	jmp	.L1522
.L1511:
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
	jne	.L1513
	movq	192(%rsp), %r14
.L1514:
	cmpl	$2, 224(%rsp)
	jne	.L1515
	movq	240(%rsp), %rbp
.L1516:
	cmpl	$2, 272(%rsp)
	jne	.L1517
	movq	288(%rsp), %r12
.L1518:
	movl	noffers(%rip), %eax
	movq	offers(%rip), %rdi
	leal	1(%rax), %ecx
	movslq	%ecx, %rdx
	movl	%ecx, 8(%rsp)
	imulq	$24, %rdx, %rdx
	movq	%rdx, %rsi
	movq	%rdx, (%rsp)
	call	fe_realloc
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
	leaq	.LC204(%rip), %rdi
	movq	%r15, (%rdx)
	movq	%r13, 8(%rdx)
	movq	%rax, 16(%rdx)
	movq	%r14, %rdx
	jmp	.L1603
.L1645:
	leaq	.LC23(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1447
	leaq	.LC138(%rip), %rdi
	call	astr
	movq	%rax, %rbp
	jmp	.L1466
.L1644:
	leaq	.LC182(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1447:
	movq	%r14, %rsi
	leaq	.LC183(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1636:
	movl	$46, %esi
	movq	%rbp, %rdi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.L1538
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
	leaq	.LC167(%rip), %rdx
	movl	$128, %esi
	leaq	1856(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	nfns(%rip), %eax
	movq	fns(%rip), %rdx
	movl	%eax, (%rsp)
	jmp	.L1539
.L1542:
	movq	(%rdx), %rdi
	leaq	320(%rsp), %rsi
	movq	%rdx, 8(%rsp)
	movq	%rdx, %r13
	call	qcmp
	movq	%r13, %rdx
	testl	%eax, %eax
	jne	.L1540
	movq	8(%r13), %rdi
	leaq	1856(%rsp), %rsi
	call	qcmp
	movq	%r13, %rdx
	testl	%eax, %eax
	je	.L1537
.L1540:
	addl	$1, %r14d
	addq	$96, %rdx
.L1539:
	cmpl	(%rsp), %r14d
	jl	.L1542
.L1538:
	leaq	.LCrange(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1538d
	cmpl	$2, %r15d
	jne	.L1538d
	movq	(%r12), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movq	8(%r12), %rsi
	leaq	240(%rsp), %rdi
	call	eval_expr
	cmpl	$1, 192(%rsp)
	jne	.L1538d
	cmpl	$1, 240(%rsp)
	jne	.L1538d
	movq	200(%rsp), %r13
	movq	248(%rsp), %r14
	xorl	%ebp, %ebp
	cmpq	%r14, %r13
	jge	.Lrng0
	movq	%r14, %rbp
	subq	%r13, %rbp
.Lrng0:
	leaq	(%rbp,%rbp,4), %rdi
	salq	$3, %rdi
	call	aalloc
	movq	%rax, %r12
	xorl	%ecx, %ecx
.Lrng1:
	cmpl	%ebp, %ecx
	jge	.Lrng2
	movslq	%ecx, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$1, (%r12,%rdx,8)
	movq	%r13, 8(%r12,%rdx,8)
	movq	$0, 16(%r12,%rdx,8)
	movq	$0, 24(%r12,%rdx,8)
	movl	$0, 32(%r12,%rdx,8)
	addq	$1, %r13
	addl	$1, %ecx
	jmp	.Lrng1
.Lrng2:
	movl	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%r12, 24(%rbx)
	movl	%ebp, 32(%rbx)
	jmp	.L1407
.L1538d:
	/* loan(x) — identity (F-SAFE-04); checker tracks loan separately */
	leaq	.LCloan(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1538e
	cmpl	$1, %r15d
	jne	.L1538e
	movq	(%r12), %rsi
	movq	%rbx, %rdi
	call	eval_expr
	jmp	.L1407
.L1538e:
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	movq	%r12, %rdx
	movl	%r15d, %ecx
	call	surf_try_ctor
	testl	%eax, %eax
	jne	.L1407
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	movq	%r12, %rdx
	movl	%r15d, %ecx
	call	surf_try_method
	testl	%eax, %eax
	jne	.L1407
	/* E300: check if callee is "mod.member" — emit specific error */
	movq	%rbp, %rdi
	movl	$46, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.Leval_unknown
	/* dot found at %rax — split into module (rbp..rax) and member (rax+1) */
	leaq	1(%rax), %rdx		/* member name */
	movq	%rbp, %rsi		/* full "mod.member" — but we need just mod */
	movb	$0, (%rax)		/* NUL-terminate module name in place */
	leaq	.LC300(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Leval_unknown:
	movq	%rbp, %rsi
	leaq	.LC206(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1517:
	movq	280(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC166(%rip), %rdx
	leaq	1856(%rsp), %rdi
	leaq	1856(%rsp), %r12
	call	snprintf@PLT
	jmp	.L1518
.L1515:
	movq	232(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC166(%rip), %rdx
	leaq	320(%rsp), %rdi
	leaq	320(%rsp), %rbp
	call	snprintf@PLT
	jmp	.L1516
.L1513:
	leaq	.LC187(%rip), %rdi
	call	astr
	movq	%rax, %r14
	jmp	.L1514
.L1652:
	leaq	.LC193(%rip), %rdi
	call	astr
	jmp	.L1529
.L1646:
	movq	%r14, %rsi
	leaq	.LC185(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1647:
	leaq	.LC28(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1648:
	leaq	.LC29(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1651:
	leaq	.LC192(%rip), %rdi
	call	astr
	jmp	.L1529
.L1659:
	addq	$4, %rbp
	leaq	.LC189(%rip), %r12
	jmp	.L1484
.L1658:
	addq	$3, %rbp
	leaq	.LC189(%rip), %r12
	jmp	.L1484
.L1657:
	leaq	.LC32(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.cfi_endproc
.LFE73:
	.size	eval_call_core, .-eval_call_core
	.section	.rodata.str1.1
.LC208:
	.string	"E311: unbound %s"
	.text
	.p2align 4
	.globl	eval_expr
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
	jbe	.Lsurf_ek
	cmpl	$15, (%rsi)
	ja	.Leval_there
	movq	%rbp, 176(%rsp)
	movq	%rsi, %rbp
	movq	%rbx, %rdi
	call	surf_eval_extra
	movq	176(%rsp), %rbp
	jmp	.L1668
.Lsurf_ek:
	movl	(%rsi), %eax
	leaq	.L1671(%rip), %rdx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -32
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1671:
	.long	.L1678-.L1671
	.long	.L1677-.L1671
	.long	.L1676-.L1671
	.long	.L1675-.L1671
	.long	.L1674-.L1671
	.long	.L1673-.L1671
	.long	.L1746-.L1671
	.long	.L1672-.L1671
	.long	.L1670-.L1671
	.text
	.p2align 4,,10
	.p2align 3
.Leval_there:				/* 16: a value that jit.S has already */
	cmpl	$16, (%rsi)
	jne	.L1669
	movq	8(%rsi), %rax
	movdqu	(%rax), %xmm0
	movups	%xmm0, (%rbx)
	movdqu	16(%rax), %xmm0
	movups	%xmm0, 16(%rbx)
	movq	32(%rax), %rax
	movq	%rax, 32(%rbx)
	jmp	.L1668
.L1746:
	movq	176(%rsp), %rbp
	.cfi_restore 6
.L1669:
	movl	$0, (%rbx)
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L1668:
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1749
	movq	%rbx, %rax
	movq	168(%rsp), %rbx
	addq	$200, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1670:
	.cfi_def_cfa_offset 208
	.cfi_offset 6, -32
	movslq	8(%rsi), %rax
.L1702:
	movups	%xmm0, 16(%rbx)
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$3, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1668
	.p2align 4,,10
	.p2align 3
.L1678:
	.cfi_restore_state
	movq	8(%rsi), %rax
	movups	%xmm0, 16(%rbx)
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movl	$1, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1668
	.p2align 4,,10
	.p2align 3
.L1677:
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
	jmp	.L1668
	.p2align 4,,10
	.p2align 3
.L1676:
	.cfi_restore_state
	movl	env_n(%rip), %edx
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	movq	16(%rsi), %r14
	testl	%edx, %edx
	jle	.L1680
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
	jmp	.L1682
	.p2align 4,,10
	.p2align 3
.L1681:
	subq	$48, %rbp
	cmpq	%rbp, %r15
	je	.L1680
.L1682:
	movq	0(%rbp), %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L1681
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
	jmp	.L1668
	.p2align 4,,10
	.p2align 3
.L1675:
	.cfi_offset 6, -32
	movl	40(%rsi), %ecx
	movq	32(%rsi), %rdx
	movq	%rbx, %rdi
	movq	24(%rsi), %rsi
	call	eval_call
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1668
	.p2align 4,,10
	.p2align 3
.L1673:
	.cfi_restore_state
	movzbl	64(%rsi), %eax
	movq	48(%rsi), %rsi
	cmpb	$38, %al
	je	.L1750
	cmpb	$124, %al
	je	.L1751
	leaq	64(%rsp), %rdi
	movq	%r14, 184(%rsp)
	.cfi_offset 14, -24
	call	eval_expr
	movl	64(%rsp), %r14d
	movq	56(%rbp), %rsi
	leaq	112(%rsp), %rdi
	call	eval_expr
	movq	%rbx, %rdi
	leaq	64(%rsp), %rsi
	leaq	112(%rsp), %rdx
	movzbl	64(%rbp), %ecx
	call	surf_cmp
	testl	%eax, %eax
	je	.Lsurf_cmp_int
	movq	176(%rsp), %rbp
	movq	184(%rsp), %r14
	jmp	.L1668
.Lsurf_cmp_int:
	cmpl	$2, %r14d
	movl	112(%rsp), %eax
	movzbl	64(%rbp), %ebp
	pxor	%xmm0, %xmm0
	je	.L1752
	movq	72(%rsp), %rcx
	xorl	%edx, %edx
	cmpl	$2, %eax
	je	.L1709
.L1707:
	movq	120(%rsp), %rdx
.L1709:
	leal	-33(%rbp), %eax
	movl	$3, (%rbx)
	cmpb	$43, %al
	ja	.L1711
	leaq	.L1713(%rip), %rsi
	movzbl	%al, %eax
	movslq	(%rsi,%rax,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1713:
	.long	.L1718-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1717-.L1713
	.long	.L1716-.L1713
	.long	.L1715-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1714-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1711-.L1713
	.long	.L1712-.L1713
	.text
	.p2align 4,,10
	.p2align 3
.L1672:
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
	jle	.L1683
	xorl	%edx, %edx
.L1684:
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
	jg	.L1684
.L1683:
	movq	%r15, 24(%rbx)
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movl	$4, (%rbx)
	movq	192(%rsp), %r15
	.cfi_restore 15
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%ecx, 32(%rbx)
	jmp	.L1668
	.p2align 4,,10
	.p2align 3
.L1674:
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
	movq	%rbx, %rdi
	leaq	64(%rsp), %rsi
	leaq	112(%rsp), %rdx
	movzbl	64(%rbp), %ecx
	call	surf_bin
	testl	%eax, %eax
	je	.Lsurf_bin_int
	movq	176(%rsp), %rbp
	movq	192(%rsp), %r15
	jmp	.L1668
.Lsurf_bin_int:
	movzbl	64(%rbp), %eax
	movq	120(%rsp), %rcx
	pxor	%xmm0, %xmm0
	cmpb	$43, %al
	je	.L1753
	cmpb	$45, %al
	je	.L1754
	cmpb	$42, %al
	je	.L1755
	testq	%rcx, %rcx
	je	.Ldiv0
	movq	%r15, %rax
	cmpq	$-1, %rcx
	je	.Ldivneg
	cqto
	idivq	%rcx
	movq	%rax, %rcx
	jmp	.L1686
.Ldivneg:
	negq	%rax
	jo	.Ldivovf
	movq	%rax, %rcx
	jmp	.L1686
.Ldiv0:
	leaq	.Le514s(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Ldivovf:
	leaq	.Le513s(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1686:
	movups	%xmm0, 16(%rbx)
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	192(%rsp), %r15
	.cfi_restore 15
	movl	$1, (%rbx)
	movq	%rcx, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1668
	.p2align 4,,10
	.p2align 3
.L1711:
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
	jmp	.L1668
	.p2align 4,,10
	.p2align 3
.L1752:
	.cfi_restore_state
	xorl	%ecx, %ecx
	cmpl	$2, %eax
	jne	.L1707
	movq	128(%rsp), %rsi
	movq	80(%rsp), %rdi
	movq	%rcx, (%rsp)
	call	qcmp
	cmpb	$61, %bpl
	movq	(%rsp), %rcx
	pxor	%xmm0, %xmm0
	je	.L1756
	xorl	%edx, %edx
	cmpb	$33, %bpl
	jne	.Lstr_ord
	movl	$3, (%rbx)
	testl	%eax, %eax
	setne	%al
	.p2align 4
	.p2align 3
.L1747:
	movzbl	%al, %eax
	movups	%xmm0, 16(%rbx)
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r14
	.cfi_restore 14
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1668
	.p2align 4,,10
	.p2align 3
.Lstr_ord:
	/* #538: string ordering < > <= >= : strcmp sign against 0 (was silently false) */
	movslq	%eax, %rcx
	jmp	.L1709
.L1755:
	.cfi_offset 6, -32
	.cfi_offset 15, -16
	imulq	%r15, %rcx
	jo	.Le513_ovf
	jmp	.L1686
.L1715:
	.cfi_offset 14, -24
	.cfi_restore 15
	cmpq	%rdx, %rcx
	setg	%al
	jmp	.L1747
.L1716:
	cmpq	%rdx, %rcx
	sete	%al
	jmp	.L1747
.L1717:
	cmpq	%rdx, %rcx
	setl	%al
	jmp	.L1747
.L1718:
	cmpq	%rdx, %rcx
	setne	%al
	jmp	.L1747
.L1712:
	cmpq	%rdx, %rcx
	setle	%al
	jmp	.L1747
.L1714:
	cmpq	%rdx, %rcx
	setge	%al
	jmp	.L1747
	.p2align 4,,10
	.p2align 3
.L1751:
	.cfi_restore 14
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1757
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L1701
	cmpl	$2, 64(%rsp)
	je	.L1758
.L1701:
	movq	56(%rbp), %rsi
	leaq	112(%rsp), %rdi
	call	eval_expr
	movl	112(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1759
	cmpl	$2, 112(%rsp)
	je	.L1760
.L1704:
	xorl	%eax, %eax
	jmp	.L1702
.L1760:
	movq	128(%rsp), %rax
	testq	%rax, %rax
	je	.L1704
.L1705:
	cmpb	$0, (%rax)
	setne	%al
	movzbl	%al, %eax
	jmp	.L1702
	.p2align 4,,10
	.p2align 3
.L1753:
	.cfi_offset 15, -16
	addq	%r15, %rcx
	jo	.Le513_ovf
	jmp	.L1686
	.p2align 4,,10
	.p2align 3
.L1750:
	.cfi_restore 15
	leaq	112(%rsp), %rdi
	call	eval_expr
	movl	112(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1761
	movq	128(%rsp), %rdx
	cmpl	$2, 112(%rsp)
	jne	.L1704
	testq	%rdx, %rdx
	je	.L1704
	cmpb	$0, (%rdx)
	je	.L1704
.L1692:
	movq	56(%rbp), %rsi
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	pxor	%xmm0, %xmm0
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1762
	cmpl	$2, 64(%rsp)
	jne	.L1704
	movq	80(%rsp), %rax
	testq	%rax, %rax
	jne	.L1705
	xorl	%eax, %eax
	jmp	.L1702
	.p2align 4,,10
	.p2align 3
.L1754:
	.cfi_offset 15, -16
	movq	%r15, %rax
	subq	%rcx, %rax
	jo	.Le513_ovf
	movq	%rax, %rcx
	jmp	.L1686
.Le513_ovf:
	leaq	.Le513s(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1757:
	.cfi_restore 15
	cmpq	$0, 72(%rsp)
	je	.L1701
.L1700:
	movl	$1, %eax
	jmp	.L1702
.L1761:
	movq	120(%rsp), %rax
	testq	%rax, %rax
	jne	.L1692
	jmp	.L1702
.L1759:
	xorl	%eax, %eax
	cmpq	$0, 120(%rsp)
	setne	%al
	jmp	.L1702
.L1758:
	cmpb	$0, (%rdx)
	je	.L1701
	jmp	.L1700
.L1762:
	xorl	%eax, %eax
	cmpq	$0, 72(%rsp)
	setne	%al
	jmp	.L1702
.L1756:
	.cfi_offset 14, -24
	testl	%eax, %eax
	movl	$3, (%rbx)
	sete	%al
	jmp	.L1747
.L1749:
	.cfi_restore 6
	.cfi_restore 14
	movq	%rbp, 176(%rsp)
	movq	%r14, 184(%rsp)
	movq	%r15, 192(%rsp)
	.cfi_offset 6, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L1680:
	movq	%rbx, %rdi
	movq	%r14, %rsi
	call	surf_unbound
	testl	%eax, %eax
	jne	.Lsurf_ub_ok
	movq	%r14, %rsi
	leaq	.LC208(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Lsurf_ub_ok:
	movq	184(%rsp), %r14
	movq	192(%rsp), %r15
	movq	176(%rsp), %rbp
	jmp	.L1668
	.cfi_endproc
.LFE74:
	.size	eval_expr, .-eval_expr
	.section	.rodata.str1.1
.LC209:
	.string	"assign %s"
.LC210:
	.string	"for needs list"
	.text
	.p2align 4
	.globl	eval_stmts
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
	jle	.L1804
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
	leaq	.L1767(%rip), %r12
	movq	%r13, 416(%rsp)
	.cfi_offset 13, -32
	movq	%rsi, %r13
	movaps	%xmm0, (%rsp)
.L1800:
/* fuel consumption (F-HF-04): one unit per statement in the current frame.
 * arr[depth-1] > 0 → decrement; hits 0 on next statement → E504. 0 = frame
 * has no @fuel budget → skip. Balanced push/pop keeps rsp aligned for die. */
	pushq	%rax
	pushq	%rcx
	pushq	%rdx
	pushq	%rsi
	movl	eval_depth(%rip), %eax
	movslq	%eax, %rax
	cmpq	$4095, %rax
	ja	.L1803
	leaq	run_loc_arr(%rip), %rcx
	movl	4(%r13), %edx
	movl	%edx, (%rcx,%rax,4)
	cmpl	$0, dbg_on(%rip)
	jne	.Ldbg_hook
.Ldbg_back:
	decq	%rax
	js	.L1803
	leaq	sp_fuelarr(%rip), %rcx
	movq	(%rcx,%rax,8), %rdx
	testq	%rdx, %rdx
	je	.L1803
	subq	$1, %rdx
	movq	%rdx, (%rcx,%rax,8)
	jg	.L1803
	leaq	.Le504s(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Ldbg_hook:
	pushq	%rax
	pushq	%rdi
	pushq	%r8
	pushq	%r9
	pushq	%r10
	pushq	%r11
	subq	$16, %rsp
	movups	%xmm0, (%rsp)
	movq	%r13, %rdi
	call	dbg_stmt
	movups	(%rsp), %xmm0
	addq	$16, %rsp
	popq	%r11
	popq	%r10
	popq	%r9
	popq	%r8
	popq	%rdi
	popq	%rax
	jmp	.Ldbg_back
.L1803:
	popq	%rsi
	popq	%rdx
	popq	%rcx
	popq	%rax
	cmpl	$7, 0(%r13)
	ja	.Lev_leave
	movl	0(%r13), %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L1767:
	.long	.L1765-.L1767
	.long	.L1773-.L1767
	.long	.L1772-.L1767
	.long	.L1771-.L1767
	.long	.L1770-.L1767
	.long	.L1769-.L1767
	.long	.L1768-.L1767
	.long	.L1766-.L1767
	.text
	.p2align 4,,10
	.p2align 3
.L1851:
	cmpq	$0, 344(%rsp)
	je	.L1777
.L1785:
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
	jne	.Lev_wh_left
.L1769:
	movq	24(%r13), %rsi
	leaq	336(%rsp), %rdi
	call	eval_expr
	movl	336(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1851
	cmpl	$2, 336(%rsp)
	je	.L1852
.L1777:
	cmpl	$0, surf_early(%rip)
	je	.L1777n
	movl	surf_early_v(%rip), %eax
	movl	%eax, 56(%rsp)
	movq	surf_early_v+8(%rip), %rax
	movq	%rax, 48(%rsp)
	movdqu	surf_early_v+16(%rip), %xmm0
	movaps	%xmm0, (%rsp)
	movl	surf_early_v+32(%rip), %eax
	movl	%eax, 60(%rsp)
	movq	32(%rsp), %rax
	movb	$1, (%rax)
	movl	$0, surf_early(%rip)
	movq	24(%rsp), %r13
	subq	$128, %r13
.L1777n:
	subq	$-128, %r13
	cmpq	24(%rsp), %r13
	jne	.L1800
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
.L1764:
	movl	%r9d, 144(%rsp)
	movq	%r8, 152(%rsp)
	movdqa	144(%rsp), %xmm1
	movl	%ecx, 176(%rsp)
	movq	176(%rsp), %rax
	movups	%xmm1, (%r15)
	movq	%rax, 32(%r15)
	movups	%xmm0, 16(%r15)
	jmp	.L1763
	.p2align 4,,10
	.p2align 3
.L1766:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	movq	120(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	cmpl	$4, 192(%rsp)
	jne	.L1787
	movl	224(%rsp), %eax
	testl	%eax, %eax
	jle	.L1777
	movq	216(%rsp), %rbx
	leaq	(%rax,%rax,4), %rax
	movq	32(%rsp), %r15
	leaq	144(%rsp), %rbp
	leaq	(%rbx,%rax,8), %r14
.L1791:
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
	movslq	env_n(%rip), %rax
	pushq	%rax
	pushq	%rax
	call	eval_stmts
	popq	%rdi
	popq	%rdi
	call	env_drop
	movdqa	160(%rsp), %xmm3
	movl	144(%rsp), %edx
	movq	152(%rsp), %rax
	movl	176(%rsp), %ecx
	movaps	%xmm3, (%rsp)
	cmpb	$0, (%r15)
	jne	.Lev_for_left
.Lev_for_next:
	addq	$40, %rbx
	cmpq	%rbx, %r14
	jne	.L1791
.Lev_for_end:
	movq	%rax, 48(%rsp)
	movl	%edx, 56(%rsp)
	movl	%ecx, 60(%rsp)
	jmp	.L1777
	.p2align 4,,10
	.p2align 3
.L1768:
	movq	24(%r13), %rsi
	leaq	192(%rsp), %rdi
	call	eval_expr
	movl	104(%r13), %r9d
	testl	%r9d, %r9d
	jle	.L1777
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
	jmp	.L1798
	.p2align 4,,10
	.p2align 3
.L1793:
	cmpl	$1, %eax			/* a text */
	jne	.L1793n
	cmpl	$2, 44(%rsp)
	jne	.L1797
	movq	16(%rcx), %rdi
	movq	80(%rsp), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L1797
	jmp	.L1845
.L1793n:

	testl	%eax, %eax
	jne	.L1797
	testb	%bpl, %bpl
	jne	.L1853
.L1797:
	addq	$1, %r13
	cmpq	%r14, %r13
	je	.L1854
.L1798:
	movq	(%r15,%r13,8), %rcx
	movl	(%rcx), %eax
	cmpl	$14, %eax
	je	.Lsurf_pat_rec
	cmpl	$15, %eax
	jne	.Lsurf_pat_str
	movq	%rcx, %rdi
	leaq	192(%rsp), %rsi
	call	surf_ctor_match
	testl	%eax, %eax
	je	.L1797
	jmp	.L1845
.Lsurf_pat_rec:
	cmpl	$14, %eax
	jne	.Lsurf_pat_str
	movq	%rcx, %rdi
	leaq	192(%rsp), %rsi
	call	surf_record_match
	testl	%eax, %eax
	je	.L1797
	jmp	.L1845
.Lsurf_pat_str:
	cmpl	$2, %eax
	jne	.L1793
	movq	16(%rcx), %rbx
	cmpb	$95, (%rbx)
	jne	.L1805
	cmpb	$0, 1(%rbx)
	je	.L1845
.L1805:
	leaq	.LC124(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1845
	cmpl	$2, 44(%rsp)
	je	.Lsurf_pat_tag
	cmpl	$8, 44(%rsp)
	jne	.L1797
	cmpl	$0, 224(%rsp)
	jne	.L1797
.Lsurf_pat_tag:
	movq	80(%rsp), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1797
	.p2align 4
	.p2align 3
.L1845:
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
	call	surf_pat_unbind
	cmpb	$0, (%rbx)
	jne	.L1847
	movdqa	160(%rsp), %xmm5
	movl	144(%rsp), %eax
	movl	%eax, 56(%rsp)
	movq	152(%rsp), %rax
	movaps	%xmm5, (%rsp)
	movq	%rax, 48(%rsp)
	movl	176(%rsp), %eax
	movl	%eax, 60(%rsp)
	jmp	.L1777
	.p2align 4,,10
	.p2align 3
.L1770:
	movq	24(%r13), %rsi
	leaq	288(%rsp), %rdi
	call	eval_expr
	movl	288(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1855
	movq	304(%rsp), %rdx
	cmpl	$2, 288(%rsp)
	jne	.L1782
	testq	%rdx, %rdx
	jne	.L1856
.L1782:
	movq	48(%r13), %rsi
	testq	%rsi, %rsi
	je	.L1783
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
.L1783:
	movq	32(%rsp), %rax
	cmpb	$0, (%rax)
	je	.L1777
.L1858:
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
	jmp	.L1849
	.p2align 4,,10
	.p2align 3
.L1771:
	movq	32(%rsp), %r14
	movq	72(%rsp), %r15
	movq	16(%r13), %rsi
	movb	$1, (%r14)
	movq	%r15, %rdi
	call	eval_expr
.L1848:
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
.L1763:
	movq	376(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1857
	movq	%r15, %rax
	movq	432(%rsp), %r15
	addq	$440, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L1773:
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
	call	env_bind
	addq	$48, %rsp
	.cfi_def_cfa_offset 448
	jmp	.L1777
	.p2align 4,,10
	.p2align 3
.L1772:
	movl	env_n(%rip), %esi
	movq	8(%r13), %rbp
	testl	%esi, %esi
	jle	.L1841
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
	jmp	.L1778
	.p2align 4,,10
	.p2align 3
.L1776:
	subq	$48, %r14
	cmpq	%rbx, %r14
	je	.L1841
.L1778:
	movq	(%r14), %rdi
	movq	%rbp, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L1776
	movq	16(%r13), %rsi
	leaq	96(%rsp), %rdi
	call	eval_expr
	movdqu	96(%rsp), %xmm1
	movups	%xmm1, 8(%r14)
	movdqu	112(%rsp), %xmm1
	movups	%xmm1, 24(%r14)
	movq	128(%rsp), %rax
	movq	%rax, 40(%r14)
	jmp	.L1777
	.p2align 4,,10
	.p2align 3
.L1847:
	movdqa	144(%rsp), %xmm0
	movq	72(%rsp), %r15
	movups	%xmm0, (%r15)
	movdqa	160(%rsp), %xmm0
.L1849:
	movq	176(%rsp), %rax
	movups	%xmm0, 16(%r15)
	movq	%rax, 32(%r15)
	jmp	.L1848
	.p2align 4,,10
	.p2align 3
.L1853:
	movq	64(%rsp), %rax
	cmpq	%rax, 8(%rcx)
	je	.L1845
	addq	$1, %r13
	cmpq	%r14, %r13
	jne	.L1798
	.p2align 4
	.p2align 3
.L1854:
	movq	88(%rsp), %r13
	jmp	.L1777
.Lev_leave:				/* break and continue: 2 and 3 where ^ says 1, until a loop takes it */
	movl	0(%r13), %eax
	subl	$6, %eax
	movq	32(%rsp), %rcx
	movb	%al, (%rcx)
	pxor	%xmm0, %xmm0
	movq	72(%rsp), %r15
	movups	%xmm0, (%r15)
	movups	%xmm0, 16(%r15)
	movq	$0, 32(%r15)
	jmp	.L1848
.Lev_wh_left:
	cmpb	$2, (%rbx)
	jb	.L1847
	movb	$0, (%rbx)
	je	.L1777
	jmp	.L1769
.Lev_for_left:
	cmpb	$2, (%r15)
	jb	.L1847
	movb	$0, (%r15)
	je	.Lev_for_end
	jmp	.Lev_for_next
.L1765:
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
	jmp	.L1777
	.p2align 4,,10
	.p2align 3
.L1852:
	movq	352(%rsp), %rax
	testq	%rax, %rax
	je	.L1777
	cmpb	$0, (%rax)
	jne	.L1785
	jmp	.L1777
	.p2align 4,,10
	.p2align 3
.L1841:
	movq	%rbp, %rsi
	leaq	.LC209(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1855:
	cmpq	$0, 296(%rsp)
	je	.L1782
.L1781:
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
	je	.L1777
	jmp	.L1858
	.p2align 4,,10
	.p2align 3
.L1856:
	cmpb	$0, (%rdx)
	je	.L1782
	jmp	.L1781
.L1804:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	.L1764
.L1787:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC210(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1857:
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
.LC211:
	.string	"E503: precondition failed in %s"
	.section	.rodata.str1.1
.LC212:
	.string	"E504: fuel exhausted in %s"
.LC213:
	.string	"E503: postcondition failed in %s"
.Le513s:
	.string	"E513: integer overflow"
	.globl	sp_e514s
sp_e514s:
.Le514s:
	.string	"E514: division by zero"
.Le506s:
	.string	"E506: recursion limit"
.Le505s:
	.string	"E505: quota exhausted"
.Le504s:
	.string	"E504: fuel exhausted"
	.text
	.p2align 4
	.type	eval_fn, @function
	.globl	eval_fn
eval_fn:
	jmp	nat_go				/* jit.S: as machine code, or here */
	.globl	eval_fn_body
eval_fn_body:
.LFB76:
	.cfi_startproc
	addl	$1, eval_depth(%rip)
	movl	sp_recl(%rip), %eax
	testl	%eax, %eax
	jle	.Lspqd1
	movl	%eax, %ecx
	jmp	.Lspqd2
.Lspqd1:
	movl	$1024, %ecx
.Lspqd2:
	cmpl	%ecx, eval_depth(%rip)
	jg	.Le506
	movl	sp_qon(%rip), %eax
	testl	%eax, %eax
	je	.Lspqd3
	movl	sp_quota(%rip), %eax
	testl	%eax, %eax
	jle	.Le505
	subl	$1, sp_quota(%rip)
.Lspqd3:
	addl	$1, sp_res(%rip)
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
	movq	$0, chk_mod(%rip)
	movq	$0, chk_fn(%rip)
	/* module of the running function, indexed by depth (find_fn: caller-module-first) */
	movl	eval_depth(%rip), %edi
	cmpl	$4095, %edi
	ja	.Lrm_skip
	movq	0(%r15), %rax
	leaq	run_mod_arr(%rip), %r8
	movslq	%edi, %rdi
	movq	%rax, (%r8,%rdi,8)
	leaq	run_fn_arr(%rip), %r8
	movq	%r15, (%r8,%rdi,8)
	xorl	%eax, %eax			/* contracts report the first statement */
	cmpl	$0, 88(%r15)
	jle	.Lrl_none
	movq	80(%r15), %rax
	movl	4(%rax), %eax
.Lrl_none:
	leaq	run_loc_arr(%rip), %r8
	movl	%eax, (%r8,%rdi,4)
	leaq	run_env_arr(%rip), %r8
	movl	%r14d, (%r8,%rdi,4)
	cmpl	$0, prof_on(%rip)
	je	.Lnoprof
	call	prof_call
.Lnoprof:
.Lrm_skip:
/* fuel frame arming (F-HF-04): arr[depth-1] = @fuel amount (0 = no fuel
 * frame at this depth). Depth-indexed → no save/restore needed; nested
 * non-fuel frames read 0. Scratch: rax/rdi/r8 only (rcx=argc, rdx=args,
 * rsi/r15=fn, r14=env_n, rbx/rbp/r12-r15 live). eval_depth is i32! */
	movl	eval_depth(%rip), %edi
	movslq	%edi, %rdi
	decq	%rdi
	cmpq	$4095, %rdi
	ja	.Lfuelpro_end
	leaq	sp_fuelarr(%rip), %r8
	cmpb	$0, 72(%r15)
	je	.Lfuelpro_zero
	movq	64(%r15), %rax
	testq	%rax, %rax
	jg	.Lfuelpro_st
.Lfuelpro_zero:
	xorl	%eax, %eax
.Lfuelpro_st:
	movq	%rax, (%r8,%rdi,8)
.Lfuelpro_end:
	testl	%ecx, %ecx
	jle	.L1860
	movq	%rbx, 168(%rsp)
	.cfi_offset 3, -56
	movq	%rdx, %rbx
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	xorl	%ebp, %ebp
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rdx, %r12
	jmp	.L1863
	.p2align 4,,10
	.p2align 3
.L1892:
	movdqu	(%rbx), %xmm0
	movq	32(%rbx), %rax
	movaps	%xmm0, 112(%rsp)
	movdqu	16(%rbx), %xmm0
	movq	%rax, 144(%rsp)
	movaps	%xmm0, 128(%rsp)
.L1862:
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
	jle	.L1891
.L1863:
	testq	%r12, %r12
	jne	.L1892
	pxor	%xmm1, %xmm1
	movl	$0, 112(%rsp)
	movq	$0, 120(%rsp)
	movl	$0, 144(%rsp)
	movaps	%xmm1, 128(%rsp)
	jmp	.L1862
	.p2align 4,,10
	.p2align 3
.L1891:
	movq	168(%rsp), %rbx
	.cfi_restore 3
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	184(%rsp), %r12
	.cfi_restore 12
.L1860:
	movq	48(%r15), %rsi
	testq	%rsi, %rsi
	je	.L1864
	leaq	64(%rsp), %rdi
	call	eval_expr
	movl	64(%rsp), %edx
	andl	$-3, %edx
	cmpl	$1, %edx
	je	.L1893
	movq	80(%rsp), %rdx
	cmpl	$2, 64(%rsp)
	jne	.L1866
	testq	%rdx, %rdx
	jne	.L1894
.L1866:
	movq	8(%r15), %rsi
	leaq	.LC211(%rip), %rdi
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
.L1893:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1866
.L1864:
	cmpb	$0, 72(%r15)
	je	.L1868
	cmpq	$0, 64(%r15)
	jle	.L1895
.L1868:
	movl	88(%r15), %edx
	movq	80(%r15), %rsi
	leaq	16(%rsp), %rdi
	leaq	15(%rsp), %rcx
	movb	$0, 15(%rsp)
	call	eval_stmts
	cmpq	$0, 56(%r15)
	je	.L1869
	movl	$2, %edi
	call	aalloc
	subq	$48, %rsp
	.cfi_def_cfa_offset 272
	movl	$0x00746572, %edx
	movl	%edx, (%rax)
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
	je	.L1896
	movq	80(%rsp), %rdx
	testq	%rdx, %rdx
	je	.L1871
	cmpl	$2, 64(%rsp)
	je	.L1897
.L1871:
	movq	8(%r15), %rsi
	leaq	.LC213(%rip), %rdi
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
.L1896:
	.cfi_restore_state
	cmpq	$0, 72(%rsp)
	je	.L1871
.L1869:
	movdqa	16(%rsp), %xmm0
	movq	48(%rsp), %rax
	movl	%r14d, env_n(%rip)
	movups	%xmm0, 0(%r13)
	movdqa	32(%rsp), %xmm0
	movq	%rax, 32(%r13)
	movups	%xmm0, 16(%r13)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L1898
	movq	%r13, %rax
	movq	200(%rsp), %r14
	movq	192(%rsp), %r13
	movq	208(%rsp), %r15
	addq	$216, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	subl	$1, eval_depth(%rip)
	ret
	.globl	nat_e505, nat_e506, nat_e507
nat_e506: leaq	.Le506s(%rip), %rdi
	jmp	1f
nat_e505: leaq	.Le505s(%rip), %rdi
	jmp	1f
nat_e507: leaq	.Lenv_ovf(%rip), %rdi
1:	xorl	%eax, %eax
	call	die
.Le506:
	leaq	.Le506s(%rip), %rdi
	xorl	%eax, %eax
	subq	$8, %rsp		/* die needs rsp%16==0 (entered before the frame is set up) */
	call	die
.Le505:
	leaq	.Le505s(%rip), %rdi
	xorl	%eax, %eax
	subq	$8, %rsp		/* die needs rsp%16==0 (entered before the frame is set up) */
	call	die
.L1897:
	.cfi_restore_state
	cmpb	$0, (%rdx)
	jne	.L1869
	jmp	.L1871
.L1894:
	cmpb	$0, (%rdx)
	jne	.L1864
	jmp	.L1866
.L1895:
	movq	8(%r15), %rsi
	leaq	.LC212(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	.cfi_remember_state
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	call	die
.L1898:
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
.LC214:
	.string	" (needs kernels)"
.LC215:
	.string	"--version"
.LC216:
	.string	"lyn 1.10.0-wave5-kits"
.LC217:
	.string	"--fmt"
.Lfmt_compact:
	.string	"--compact"
.LC218:
	.string	"m %s\n\n"
.LC219:
	.string	"r %s {\n"
.LC220:
	.string	"  %s: I\n"
.LC221:
	.string	"}\n"
.LC222:
	.string	"e %s {\n"
.LC223:
	.string	"  %s\n"
.LC224:
	.string	".f "
.LC225:
	.string	"f "
.LC226:
	.string	"%s("
.LC227:
	.string	"%s: I"
.LC228:
	.string	") > U / io {\n  /* body */\n}\n"
.LC229:
	.string	"harness"
.LC230:
	.string	"li "
.LC231:
	.string	"\n#"
	.section	.rodata.str1.8
	.align 8
.LC232:
	.string	"E540: prose/markdown is not wire\n"
	.section	.rodata.str1.1
.LC233:
	.string	"E542:need-kind\n"
.LC234:
	.string	"\"li\""
.LC235:
	.string	"lyn_intent"
	.section	.rodata.str1.8
	.align 8
.LC236:
	.string	"E540: not a lyn_intent envelope\n"
	.section	.rodata.str1.1
.LC237:
	.string	"\"c\""
.LC238:
	.string	"\"r\""
.LC239:
	.string	"\"b\""
.LC240:
	.string	"\"f\""
.LC241:
	.string	"E542:need-kind-or-fields\n"
.LC242:
	.string	"b "
	.section	.rodata.str1.8
	.align 8
.LC243:
	.byte	123,34,108,105,34,58,49,44,34,107,34,58,34,37,115,34,44,34,99,34,58,37,115,44,34,114,34,58,34,37,115,34,44,34,98,34,58,34,37,115,34,44,34,102,34,58,37,115,125,10,0
	.section	.rodata.str1.1
.Lv2rb2:
	.string	"rb"
.LC244:
	.string	"--vm"
.LC245:
	.string	"--compile"
.LC246:
	.string	"-o"
.LC247:
	.string	"compile: no main"
.LC248:
	.string	"write"
.LC249:
	.string	"LYNBC001"
.LC250:
	.byte	99,111,109,112,105,108,101,100,32,37,115,32,226,134,146,32,37,115,10,0
.LC251:
	.string	"--emit-asm"
.LC252:
	.string	"emit-asm %s \342\206\222 %s%s\n"
.LC253:
	.string	"--aot"
.LC254:
	.string	"--build"
.LC255:
	.string	"--check"
.LC256:
	.string	"--safe-check"
.LC257:
	.string	"check ok"
.LCsc_ok:
	.string	"safe-check ok"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB110:
	.cfi_startproc
	subq	$216, %rsp
	.cfi_def_cfa_offset 224
	/* #551: line-buffer stdout so output survives a crash / reads well in pipes */
	movq	%rdi, 8(%rsp)
	movq	%rsi, 16(%rsp)
	movq	stdout(%rip), %rdi
	xorl	%esi, %esi
	movl	$1, %edx
	xorl	%ecx, %ecx
	call	setvbuf@PLT
	leaq	.LCtrace(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	setne	%al
	movzbl	%al, %eax
	movl	%eax, aot_trace(%rip)
	movq	8(%rsp), %rdi
	movq	16(%rsp), %rsi
	movq	%fs:40, %rax
	movq	%rax, 152(%rsp)
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	cmpl	$1, %edi
	.cfi_offset 3, -56
	jg	.Lmain_go
	cmpq	$0, self_off(%rip)		/* a program made by --alone */
	je	.L2067
.Lmain_go:
	movq	8(%rsi), %rbx
	movq	%r12, 184(%rsp)
	.cfi_offset 12, -40
	movq	%rsi, %r12
	movq	%r13, 192(%rsp)
	.cfi_offset 13, -32
	movl	%edi, %r13d
	call	native_try
	testl	%eax, %eax
	je	.L1902
	leaq	.LC215(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L2068
	leaq	.LC217(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 176(%rsp)
	.cfi_offset 6, -48
	call	qcmp
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L1903
	cmpl	$2, %r13d
	je	.L2064
	movl	$0, surf_fmt_compact(%rip)
	movq	16(%r12), %rdi
	cmpl	$3, %r13d
	jle	.Lfmt_file
	movq	%rdi, %r14
	leaq	.Lfmt_compact(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lfmt_file0
	cmpl	$4, %r13d
	jl	.L2064
	movl	$1, surf_fmt_compact(%rip)
	movq	24(%r12), %rdi
	jmp	.Lfmt_file
.Lfmt_file0:
	movq	%r14, %rdi
.Lfmt_file:
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	load_pipeline
	call	surf_fmt
	jmp	.L1905fmt
	movq	cur_mod(%rip), %rsi
	xorl	%eax, %eax
	leaq	.LC218(%rip), %rdi
	call	printf@PLT
	cmpl	$0, nrecs(%rip)
	jle	.L1905
	xorl	%r14d, %r14d
	leaq	.LC221(%rip), %r12
	.p2align 4
	.p2align 3
.L1908:
	movq	recs(%rip), %rax
	movq	%r14, %r13
	leaq	.LC219(%rip), %rdi
	salq	$5, %r13
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	movl	24(%rax), %esi
	testl	%esi, %esi
	jle	.L1906
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1907:
	movq	8(%rax), %rax
	leaq	.LC220(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 24(%rax)
	jg	.L1907
.L1906:
	movq	%r12, %rdi
	addq	$1, %r14
	call	puts@PLT
	cmpl	%r14d, nrecs(%rip)
	jg	.L1908
.L1905:
	cmpl	$0, nenums(%rip)
	jle	.L1909
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	leaq	.LC221(%rip), %r12
	.p2align 4
	.p2align 3
.L1912:
	movq	enums(%rip), %rax
	leaq	.LC222(%rip), %rdi
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	movl	16(%rax), %ecx
	testl	%ecx, %ecx
	jle	.L1910
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1911:
	movq	8(%rax), %rax
	leaq	.LC223(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 16(%rax)
	jg	.L1911
.L1910:
	movq	%r12, %rdi
	addl	$1, %r14d
	addq	$24, %r13
	call	puts@PLT
	cmpl	nenums(%rip), %r14d
	jl	.L1912
.L1909:
	cmpl	$0, nfns(%rip)
	jle	.L2053
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1918:
	movq	fns(%rip), %r12
	addq	%r13, %r12
	cmpb	$0, 16(%r12)
	je	.L1913
	leaq	.LC224(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L1914:
	movq	8(%r12), %rsi
	leaq	.LC226(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	32(%r12), %edx
	testl	%edx, %edx
	jle	.L1915
	xorl	%ebx, %ebx
	jmp	.L1917
	.p2align 4,,10
	.p2align 3
.L1916:
	movq	%rbx, %rax
	leaq	.LC227(%rip), %rdi
	addq	$1, %rbx
	salq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	cmpl	%ebx, 32(%r12)
	jle	.L1915
.L1917:
	testq	%rbx, %rbx
	je	.L1916
	leaq	.LC165(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1916
.L1903:
	.cfi_restore 14
	leaq	.LCquantum(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lnotquantum
	movq	stdout(%rip), %rsi
	leaq	.LCqstatus(%rip), %rdi
	call	fputs@PLT
	movq	176(%rsp), %rbp
	jmp	.L1902
.Lnotquantum:
	leaq	.LClayered(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lnotlayered
	movq	stdout(%rip), %rsi
	leaq	.LClayers(%rip), %rdi
	call	fputs@PLT
	movq	176(%rsp), %rbp
	jmp	.L1902
.Lnotlayered:
	leaq	.LC229(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1919
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	leaq	.LC191(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lharnessfile
	call	read_stdin
	jmp	.Lharnessgot
.Lharnessfile:
	movq	16(%r12), %rdi
	call	read_file
.Lharnessgot:
	movl	$8388627, %edx
	movq	%rax, %rbx
	movq	%rax, %rbp
	jmp	.L1920
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1922:
	addq	$1, %rbp
.L1920:
	movzbl	0(%rbp), %r12d
	leal	-9(%r12), %eax
	cmpb	$23, %al
	ja	.L1921
	btq	%rax, %rdx
	jc	.L1922
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1974
.L1933:
	movq	%rbx, %r12
	testq	%rbx, %rbx
	jne	.L1925
	jmp	.L2069
	.p2align 4,,10
	.p2align 3
.L1934:
	movb	$0, (%rax)
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1935
	leaq	1(%r13), %r12
.L1925:
	cmpb	$0, (%r12)
	je	.L1929
	movl	$10, %esi
	movq	%r12, %rdi
	call	strchr@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1934
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1935
.L1929:
	cmpb	$123, 0(%rbp)
	je	.L1927
.L2055:
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	testq	%rbx, %rbx
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	je	.L1932
	xorl	%eax, %eax
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	xorl	%ebp, %ebp
	movq	%rax, 24(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.L1931
	.p2align 4,,10
	.p2align 3
.L2070:
	cmpb	$32, 1(%rbx)
	jne	.L1942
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
.L1943:
	testq	%r15, %r15
	je	.L1951
	movb	$10, (%r15)
	leaq	1(%r15), %rbx
.L1931:
	cmpb	$0, (%rbx)
	je	.L1951
	movl	$10, %esi
	movq	%rbx, %rdi
	call	strchr@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L1940
	movb	$0, (%rax)
.L1940:
	movzbl	(%rbx), %eax
	cmpl	$107, %eax
	je	.L2070
.L1942:
	cmpl	$99, %eax
	jne	.L1945
	cmpb	$32, 1(%rbx)
	jne	.L1945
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
	jmp	.L1943
	.p2align 4,,10
	.p2align 3
.L1915:
	.cfi_restore 15
	leaq	.LC228(%rip), %rdi
	addl	$1, %ebp
	addq	$96, %r13
	call	puts@PLT
	cmpl	nfns(%rip), %ebp
	jl	.L1918
.L2053:
.L1905fmt:
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
.L1902:
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L2071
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
.L1913:
	.cfi_def_cfa_offset 224
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	leaq	.LC225(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1914
.L2068:
	.cfi_restore 6
	.cfi_restore 14
	leaq	.LC216(%rip), %rdi
	call	puts@PLT
	jmp	.L1902
.L1919:
	.cfi_offset 6, -48
	leaq	.LC244(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1953
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	leaq	.Lv2rb2(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.Lvmopen
	movq	%rax, %rbx
	leaq	8(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$8, %edx
	movl	$1, %esi
	call	fread@PLT
	movq	%rbx, %rdi
	call	fclose@PLT
	leaq	.LCbc2(%rip), %rsi
	leaq	8(%rsp), %rdi
	movl	$8, %edx
	call	memcmp@PLT
	testl	%eax, %eax
	je	.Lvmv2
	leaq	.LC249(%rip), %rsi
	leaq	8(%rsp), %rdi
	movl	$8, %edx
	call	memcmp@PLT
	testl	%eax, %eax
	je	.Lvmv1
	movq	16(%r12), %rdi
	call	load_pipeline
	movl	$1, compile_soft(%rip)
	leaq	compile_jmp(%rip), %rdi
	call	setjmp@PLT
	testl	%eax, %eax
	jnz	.Lvm_eval_fb
	leaq	.LCautovm(%rip), %rdi
	call	compile_v2_file
	movl	$0, compile_soft(%rip)
	leaq	.LCautovm(%rip), %rdi
	call	bc_run_v2
	movq	176(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1902
.Lvm_eval_fb:
	# surface gap → eval (honest notice; #40 family)
	movl	$0, compile_soft(%rip)
	movq	stderr(%rip), %rdi
	leaq	.LCbridge_vm(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.Lvm_fb_l
.Lvm_fb_n:
	movq	8(%rbp), %rdi
	leaq	.LC85(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r14d
	addq	$96, %rbp
.Lvm_fb_l:
	cmpl	%r14d, %r13d
	jg	.Lvm_fb_n
	testq	%rbx, %rbx
	je	.L2079
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	176(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1902
.Lvmv2:
	movq	16(%r12), %rdi
	call	bc_run_v2
	movq	176(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1902
.Lvmv1:
	movq	16(%r12), %rdi
	call	bc_run
	movq	176(%rsp), %rbp
	.cfi_restore 6
	jmp	.L1902
.Lvmopen:
	leaq	.LC12(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1945:
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	cmpl	$114, %eax
	jne	.L1947
	cmpb	$32, 1(%rbx)
	jne	.L1947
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
	jmp	.L1943
.L1947:
	movl	$2, %edx
	leaq	.LC242(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L2072
	movl	$2, %edx
	leaq	.LC225(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L2073
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L1943
	cmpb	$108, %al
	je	.L1943
	movq	%rbx, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1943
.L2066:
	movq	stderr(%rip), %rcx
	movl	$33, %edx
	movl	$1, %esi
	leaq	.LC232(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L2072:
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
	jmp	.L1943
.L1951:
	testq	%rbp, %rbp
	je	.L1932
	testq	%r12, %r12
	je	.L1932
	movq	16(%rsp), %r8
	testq	%r13, %r13
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orb	%dl, %al
	jne	.L1932
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.L1932
	movq	%rax, %r9
	movq	%rbp, %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	leaq	.LC243(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	movq	200(%rsp), %r14
	.cfi_restore 14
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1902
.L2073:
	.cfi_restore_state
	leaq	2(%rbx), %rdi
	call	astr
	movq	%rax, 24(%rsp)
	jmp	.L1943
.L1921:
	.cfi_restore 14
	.cfi_restore 15
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1933
	testb	%r12b, %r12b
	je	.L1929
	cmpb	$123, %r12b
	je	.L1929
.L1974:
	movl	$3, %edx
	leaq	.LC230(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L2055
	leaq	.LC231(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1933
	jmp	.L2055
.L1953:
	leaq	.LC245(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L2074
	leaq	.LC251(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1964
	cmpl	$4, %r13d
	jle	.L2064
	movq	24(%r12), %rdi
	leaq	.LC246(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L2064
	movq	16(%r12), %rbx
	movq	32(%r12), %rbp
	movq	%rbx, %rdi
	call	load_pipeline
	movq	%rbp, %rdi
	call	aot_emit_all
	cmpl	$0, aot_use_kernels(%rip)
	je	.L1979
	leaq	.LC214(%rip), %r8
.L1965:
	movq	stderr(%rip), %rdi
	movq	%rbp, %rcx
	movq	%rbx, %rdx
	xorl	%eax, %eax
	leaq	.LC252(%rip), %rsi
	call	fprintf@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1902
.L1927:
	.cfi_restore_state
	leaq	.LC234(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L2075
.L1937:
	leaq	.LC186(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1937k
	leaq	.LCkind(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LCconf(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LCreply(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LCbody(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LCfuel(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L2076
	movq	176(%rsp), %rbp
	jmp	.L1902
.L1937k:
	leaq	.LC237(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LC238(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LC239(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LC240(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L2076
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1902
.L2074:
	.cfi_restore_state
	cmpl	$4, %r13d
	jle	.L2064
	movq	24(%r12), %rdi
	leaq	.LC246(%rip), %rsi
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	call	qcmp
	movl	%eax, %r15d
	testl	%eax, %eax
	jne	.L1904
	movq	16(%r12), %rdi
	call	load_pipeline
	movq	32(%r12), %rdi
	call	compile_v2_file
	movq	32(%r12), %rcx
	xorl	%eax, %eax
	movq	16(%r12), %rdx
	movq	stderr(%rip), %rdi
	leaq	.LC250(%rip), %rsi
	call	fprintf@PLT
	movq	176(%rsp), %rbp
	.cfi_restore 6
	movq	208(%rsp), %r15
	.cfi_restore 15
	jmp	.L1902
.L2076:
	.cfi_offset 6, -48
	movq	stdout(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1902
.L2075:
	.cfi_restore_state
	leaq	.LC235(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1937
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	leaq	.LC236(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1964:
	.cfi_restore_state
	leaq	.LC253(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1966
	leaq	.LC254(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1966
	leaq	.LC255(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1968
	leaq	.LC256(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsafe_check
	leaq	.LCprof(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lprof
	leaq	.LCdebug(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ldebug
	leaq	.LCsafe_own(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsafe_own
	leaq	.LChot_patch(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lhot_patch
	cmpb	$45, (%rbx)
	je	.L2064
	movq	%rbx, %rdi
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	call	load_pipeline
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	jmp	.L1970
.L1972:
	movq	8(%rbp), %rdi
	leaq	.LC85(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r12d
	addq	$96, %rbp
.L1970:
	cmpl	%r12d, %r13d
	jg	.L1972
	testq	%rbx, %rbx
	je	.L2079
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1902
.L1966:
	.cfi_restore_state
	cmpl	$4, %r13d
	jle	.L2064
	movq	24(%r12), %rdi
	leaq	.LC246(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L2064
	movq	32(%r12), %rsi
	movq	16(%r12), %rdi
	call	aot_build
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1902
.L1979:
	.cfi_restore_state
	leaq	.LC138(%rip), %r8
	jmp	.L1965
.Lhot_patch:
	/* lyn --hot-patch base.lyn patch.lyn — run, merge patch, run again */
	cmpl	$4, %r13d
	jl	.L2064
	movq	16(%r12), %rdi
	call	load_pipeline
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.Lhp_find
.Lhp_next:
	movq	8(%rbp), %rdi
	leaq	.LC85(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r14d
	addq	$96, %rbp
.Lhp_find:
	cmpl	%r14d, %r13d
	jg	.Lhp_next
	testq	%rbx, %rbx
	je	.L2079
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	24(%r12), %rdi
	call	merge_patch_pipeline
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1902
.Lprof:
	cmpl	$2, %r13d
	je	.L2064
	movl	$1, prof_on(%rip)
	movl	$3, %ebp			/* what follows the file is for the program */
	call	own_args
	jmp	.Lsafe_own
.Ldebug:
	/* debug FILE [LINE|FN ...]: stop at the first statement, or at the breakpoints */
	cmpl	$2, %r13d
	je	.L2064
	movl	$1, dbg_on(%rip)
	movl	$1, dbg_mode(%rip)
	movq	%rbp, 176(%rsp)
	movl	$3, %ebp
.Ldebug_a:
	cmpl	%r13d, %ebp
	jge	.Lsafe_own
	movl	$0, dbg_mode(%rip)
	movq	(%r12,%rbp,8), %rdi
	cmpw	$0x2d2d, (%rdi)			/* -- : from here on they are for the program */
	jne	1f
	cmpb	$0, 2(%rdi)
	jne	1f
	incl	%ebp
	call	own_args
	cmpl	$4, %ebp			/* none before it: stop at the first statement */
	jne	.Lsafe_own
	movl	$1, dbg_mode(%rip)
	jmp	.Lsafe_own
1:	call	dbg_add_bp
	incl	%ebp
	jmp	.Ldebug_a
.Lsafe_own:
	/* --safe-own FILE: ownership seals (E570-E572) on every fn, then run (#553) */
	cmpl	$0, dbg_on(%rip)
	jne	.Lsow_sv
	movq	%rbp, 176(%rsp)
.Lsow_sv:
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	call	load_pipeline
	xorl	%ebx, %ebx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
.Lsow_l:
	cmpl	nfns(%rip), %ebp
	jge	.Lsow_run
	movslq	%ebp, %rax
	leaq	(%rax,%rax,2), %rax
	salq	$5, %rax
	addq	fns(%rip), %rax
	movq	%rax, %r12
	movq	8(%rax), %rdi
	leaq	.LC85(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	cmove	%r12, %rbx
	movl	dbg_on(%rip), %eax
	orl	prof_on(%rip), %eax
	jne	.Lsow_n
	movq	%r12, %rdi
	call	safe_own_scan
.Lsow_n:
	incl	%ebp
	jmp	.Lsow_l
.Lsow_run:
	testq	%rbx, %rbx
	je	.L2079
	cmpl	$0, dbg_on(%rip)
	je	1f
	call	prof_dbg_begin
1:	cmpl	$0, prof_on(%rip)
	je	1f
	call	prof_start
1:
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
	movq	176(%rsp), %rbp
	jmp	.L1902
.Lsafe_check:
	.cfi_restore_state
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	call	load_pipeline
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	jmp	.Lsc_find
.Lsc_next:
	movq	8(%rbp), %rdi
	leaq	.LC85(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r12d
	addq	$96, %rbp
.Lsc_find:
	cmpl	%r12d, %r13d
	jg	.Lsc_next
	testq	%rbx, %rbx
	je	.Lsc_ok
	/* F-SAFE-02/03: Lyn uniq/move seal before eval */
	movq	%rbx, %rdi
	call	safe_own_scan
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	eval_fn
.Lsc_ok:
	leaq	.LCsc_ok(%rip), %rdi
	call	puts@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1902
.L1968:
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	call	load_pipeline
	leaq	.LC257(%rip), %rdi
	call	puts@PLT
	movq	176(%rsp), %rbp
	.cfi_remember_state
	.cfi_restore 6
	jmp	.L1902
.L2069:
	.cfi_restore_state
	cmpb	$123, 0(%rbp)
	je	.L1927
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
.L1932:
	movq	stderr(%rip), %rcx
	movl	$15, %edx
	movl	$1, %esi
	leaq	.LC233(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1935:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	jmp	.L2066
.L2067:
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
.L1904:
	movq	%r14, 200(%rsp)
	.cfi_offset 14, -24
	call	usage
.L2064:
	.cfi_restore 14
	.cfi_restore 15
	movq	%r15, 208(%rsp)
	.cfi_offset 15, -16
	jmp	.L1904
.L2071:
	.cfi_restore 6
	.cfi_restore 15
	movq	%rbp, 176(%rsp)
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L1938:
	.cfi_restore 14
	.cfi_restore 15
	movq	stderr(%rip), %rcx
	movl	$25, %edx
	leaq	.LC241(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L2079:
	.cfi_restore_state
	leaq	.LC86(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	die
.L2078:
	.cfi_restore 14
	leaq	.LC248(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	.cfi_remember_state
	.cfi_offset 14, -24
	call	die
.L2077:
	.cfi_restore_state
	leaq	.LC247(%rip), %rdi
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
.LC258:
	.string	"rdi"
.LC259:
	.string	"rsi"
.LC260:
	.string	"rdx"
.LC261:
	.string	"rcx"
.LC262:
	.string	"r8"
.LC263:
	.string	"r9"
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	reg.0, @object
	.size	reg.0, 48
reg.0:
	.quad	.LC258
	.quad	.LC259
	.quad	.LC260
	.quad	.LC261
	.quad	.LC262
	.quad	.LC263
	.set	reg.1,reg.0
	.globl	aot_use_kernels
	.comm	aot_use_kernels,4,4
	.globl	aot_lbl
	.comm	aot_lbl,4,4

	.local	AOT_NL
	.comm	AOT_NL,4,4
	.local	AOT_LOCS
	.comm	AOT_LOCS,512,32
	.local	AOT_NS
	.comm	AOT_NS,4,4
	.local	AOT_STRS
	.pushsection .bss.z,"aw",@nobits
	.balign	32
AOT_STRS:	.skip	2048	
	.popsection
	.globl	AF
	.comm	AF,8,8
	.comm	env_cap,4,4
	.globl	env_n
	.comm	env_n,4,4
	.comm	eval_depth,4,4
	.local	chk_n
	.comm	chk_n,4,4
	.local	chk_nm
	.comm	chk_nm,1024,8
	.local	chk_ty
	.comm	chk_ty,512,4
	.pushsection .bss.z,"aw",@nobits
	.globl	http_buf
	.balign	32
http_buf:	.skip	65536	
	.popsection
	.globl	env
	.comm	env,8,8
	.local	noffers
	.comm	noffers,4,4
	.local	offers
	.comm	offers,8,8
	.comm	nloaded,4,4
	.comm	loaded,8,8
	.section	.data.rel.local,"aw"
	.align 8
	.globl	cur_mod
	.type	cur_mod, @object
	.size	cur_mod, 8
cur_mod:
	.quad	.LC139
	.local	vm_keep
	.comm	vm_keep,4,4
	.local	vm_c_op
	.comm	vm_c_op,4,4
	.local	vm_c_i
	.comm	vm_c_i,4,4
	.local	vm_c_fn
	.comm	vm_c_fn,8,8
	.local	vm_p0
	.comm	vm_p0,64,8
	.local	fn_cap
	.comm	fn_cap,4,4
	.globl	nfns
	.comm	nfns,4,4
	.globl	fns
	.comm	fns,8,8
	.comm	hot_fn_replace,4,4
	.globl	nenums
	.comm	nenums,4,4
	.globl	enums
	.comm	enums,8,8
	.globl	nrecs
	.comm	nrecs,4,4
	.globl	recs
	.comm	recs,8,8
	.globl	tp
	.comm	tp,4,4
	.local	tok_cap
	.comm	tok_cap,4,4
	.comm	tok_n,4,4
	.globl	toks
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
	.globl	arena_n
	.comm	arena_n,8,8
	.globl	arena
	.comm	arena,8,8
	.local	ta_iobuf
	.comm	ta_iobuf,32,1
	.local	ta_pval
	.comm	ta_pval,8,8
	.globl	cur_src_path
	.comm	cur_src_path,8,8
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC164:
	.long	0
	.long	-1074790400
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits

/* used by jit.S */
	.globl	eval_stmts, eval_expr, eval_fn_body, env_push, env, env_n, env_cap, fns, nfns, chk_mod, chk_fn, eval_depth, die, find_fn
	.globl	run_mod_arr, run_fn_arr, run_loc_arr, run_env_arr, aalloc
	.globl	ty_find
	.globl	toks, tok_n, tp, parse_cmp0
	.local	chk_loops
	.comm	chk_loops, 4, 4
	.text
.Lck_noloop:
	leaq	wo_break(%rip), %rsi
	leaq	wo_cont(%rip), %rax
	cmpl	$8, (%rbx)
	cmovne	%rax, %rsi
	leaq	.Lck_nl(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
.Lck_nl: .string "E304: `%s` outside of a loop"
	.text

	.text
	/* the arguments from number ebp on, of r13d at r12, are the ones that args() gives */
	.type	own_args, @function
own_args:
	leaq	(%r12,%rbp,8), %rax
	movq	%rax, tx_argv(%rip)
	movl	%r13d, %eax
	subl	%ebp, %eax
	jns	1f
	xorl	%eax, %eax
1:	movl	%eax, tx_argc(%rip)
	ret
