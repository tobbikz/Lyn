/* Language surface: Float, records/fields, closures, enum variants, postfix call.
 * Called from fe.S. Tree-walk eval only; VM/AOT stay fail-closed on these kinds.
 */
	.text

/* rdi = NUL string of digits and one dot. xmm0 = value. */
	.globl	surf_atof
	.type	surf_atof, @function
surf_atof:					/* the nearest one: digit by digit it was off in the last places */
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	xorl	%esi, %esi
	call	strtod@PLT
	leave
	ret
	.size	surf_atof, .-surf_atof

	.globl	surf_tok
	.type	surf_tok, @function
surf_tok:
	movslq	tp(%rip), %rax
	salq	$5, %rax
	addq	toks(%rip), %rax
	ret
	.size	surf_tok, .-surf_tok

	.type	surf_zero, @function
	.globl	surf_zero
surf_zero:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_zero_body
	ret
surf_zero_body:
	pxor	%xmm0, %xmm0
	movl	$88, %edi
	call	al_aalloc
	movups	%xmm0, (%rax)
	movups	%xmm0, 16(%rax)
	movups	%xmm0, 32(%rax)
	movups	%xmm0, 48(%rax)
	movups	%xmm0, 64(%rax)
	movq	$0, 80(%rax)
	ret
	.size	surf_zero, .-surf_zero

/* rdi = module-name token index. eax=1 if `.f`/`.r`/`.e` starts the next item. */
	.globl	surf_import_item
	.type	surf_import_item, @function
surf_import_item:
	movq	toks(%rip), %rcx
	leal	1(%rdi), %eax
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rcx,%rdx)
	jne	.Lsi0
	leal	2(%rdi), %eax
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$1, (%rcx,%rdx)
	jne	.Lsi0
	movq	8(%rcx,%rdx), %rsi
	testq	%rsi, %rsi
	je	.Lsi0
	movzbl	(%rsi), %eax
	cmpb	$0, 1(%rsi)
	jne	.Lsi0
	cmpb	$102, %al
	je	.Lsi1
	cmpb	$114, %al
	je	.Lsi1
	cmpb	$101, %al
	jne	.Lsi0
.Lsi1:
	leal	3(%rdi), %eax
	movslq	%eax, %rdx
	salq	$5, %rdx
	movl	(%rcx,%rdx), %eax
	cmpl	$1, %eax
	je	.Lsiyes
	cmpl	$6, %eax
	je	.Lsiyes
	cmpl	$33, %eax
	je	.Lsiyes
	cmpl	$14, %eax
	je	.Lsiyes
	cmpl	$20, %eax
	je	.Lsiyes
	testl	%eax, %eax
	je	.Lsiyes
.Lsi0:
	xorl	%eax, %eax
	ret
.Lsiyes:
	movl	$1, %eax
	ret
	.size	surf_import_item, .-surf_import_item

/* eax=1 if current `.ident` chain is followed by `(`. tp is just after the base ident. */
	.globl	surf_dot_is_call
	.type	surf_dot_is_call, @function
surf_dot_is_call:
	movl	tp(%rip), %edx
	movq	toks(%rip), %rcx
.Ldc:
	movslq	%edx, %rax
	salq	$5, %rax
	cmpl	$13, (%rcx,%rax)
	jne	.Ldcno
	addl	$1, %edx
	movslq	%edx, %rax
	salq	$5, %rax
	cmpl	$1, (%rcx,%rax)
	jne	.Ldcno
	addl	$1, %edx
	jmp	.Ldc
.Ldcno:
	movslq	%edx, %rax
	salq	$5, %rax
	cmpl	$4, (%rcx,%rax)
	sete	%al
	movzbl	%al, %eax
	ret
	.size	surf_dot_is_call, .-surf_dot_is_call

/* Consume `{` or `(`. eax = matching closer kind, or 0. */
	.globl	surf_contract_open
	.type	surf_contract_open, @function
surf_contract_open:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_contract_open_body
	ret
surf_contract_open_body:
	call	surf_tok
	movl	(%rax), %edx
	cmpl	$6, %edx
	je	.Lco_brace
	cmpl	$4, %edx
	je	.Lco_paren
	xorl	%eax, %eax
	ret
.Lco_brace:
	addl	$1, tp(%rip)
	movl	$7, %eax
	ret
.Lco_paren:
	addl	$1, tp(%rip)
	movl	$5, %eax
	ret
	.size	surf_contract_open, .-surf_contract_open

	.globl	surf_contract_close
	.type	surf_contract_close, @function
surf_contract_close:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_contract_close_body
	ret
surf_contract_close_body:
	movl	%edi, %r8d
	call	surf_tok
	cmpl	%r8d, (%rax)
	sete	%al
	movzbl	%al, %eax
	testl	%eax, %eax
	je	.Lcc
	addl	$1, tp(%rip)
.Lcc:
	ret
	.size	surf_contract_close, .-surf_contract_close

/* Extra primary: float token 38, closure `|`. rax=expr or 0. */
	.globl	surf_primary_extra
	.type	surf_primary_extra, @function
surf_primary_extra:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	call	surf_tok
	movl	(%rax), %ecx
	cmpl	$38, %ecx
	je	.Lpx_float
	cmpl	$36, %ecx
	je	.Lpx_null
	cmpl	$37, %ecx
	je	.Lpx_clos
	cmpl	$31, %ecx
	je	.Lpx_neg
	xorl	%eax, %eax
	jmp	.Lpx_ret
.Lpx_neg:
	/* unary minus (#537): `-x` / `-1` parse as `0 - x` */
	addl	$1, tp(%rip)
	movslq	tp(%rip), %rbx
	shlq	$5, %rbx
	addq	toks(%rip), %rbx
	call	parse_primary
	movq	%rax, %r12
	cmpl	$2, (%rbx)			/* -9223372036854775808 is one too: that number is only read after a - (surf_whole) */
	jne	2f
	cmpl	$0, (%r12)
	jne	2f
	movabsq	$-9223372036854775808, %rax
	cmpq	%rax, 8(%r12)
	je	.Lpx_ret12
2:	cmpl	$9, (%r12)			/* -1.5 is a number */
	jne	1f
	btcq	$63, 8(%r12)
.Lpx_ret12:
	movq	%r12, %rax
	jmp	.Lpx_ret
1:	call	surf_zero
	movq	%rax, %r13
	movl	$1, 4(%r13)			/* Int literal 0: node kind 0, type 1, value at +8 */
	call	surf_zero
	movq	%rax, %rbx
	movl	$4, (%rbx)
	movl	$1, 4(%rbx)
	movw	$0x100|45, 64(%rbx)		/* and that it was written like that: check_expr */
	movq	%r13, 48(%rbx)
	movq	%r12, 56(%rbx)
	movq	%rbx, %rax
	jmp	.Lpx_ret
.Lpx_null:
	/* `||` is one token. Nullary closure; `|` stays the param delimiter. */
	addl	$1, tp(%rip)
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	jmp	.Lpx_body
.Lpx_float:
	movq	16(%rax), %r12
	addl	$1, tp(%rip)
	call	surf_zero
	movl	$9, (%rax)
	movq	%r12, 8(%rax)
	jmp	.Lpx_ret
.Lpx_clos:
	addl	$1, tp(%rip)
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
.Lpx_p:
	call	surf_tok
	cmpl	$37, (%rax)
	je	.Lpx_pend
	cmpl	$1, (%rax)
	jne	.Lpx_bad
	movq	8(%rax), %rbx
	addl	$1, tp(%rip)
	cmpl	%r13d, %r14d
	jl	.Lpx_store				/* there is room: how many there are is less than how many fit */
	testl	%r13d, %r13d
	jne	.Lpx_grow
	movl	$4, %r13d
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, %r12
	jmp	.Lpx_store
.Lpx_grow:
	addl	%r13d, %r13d
	movslq	%r13d, %rdi
	salq	$3, %rdi
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r12, %rsi
	movslq	%r14d, %rdx
	salq	$3, %rdx
	call	memcpy@PLT
	movq	%rax, %r12
.Lpx_store:
	movslq	%r14d, %rax
	movq	%rbx, (%r12,%rax,8)
	addl	$1, %r14d
	call	surf_tok
	cmpl	$10, (%rax)
	jne	.Lpx_p
	addl	$1, tp(%rip)
	jmp	.Lpx_p
.Lpx_pend:
	addl	$1, tp(%rip)
.Lpx_body:
	call	surf_zero
	movq	%rax, %rbx
	movl	$12, (%rbx)
	movl	%r14d, 8(%rbx)
	movq	%r12, 16(%rbx)
	call	surf_tok
	cmpl	$6, (%rax)
	je	.Lpx_block
	call	parse_or
	movq	%rax, 48(%rbx)
	movq	%rbx, %rax
	jmp	.Lpx_ret
.Lpx_block:
	leaq	(%rsp), %rdi
	movq	$0, (%rsp)
	/* parse_block_into(stmts*, n*) — use two stack slots via heap */
	subq	$16, %rsp
	leaq	(%rsp), %rdi
	leaq	8(%rsp), %rsi
	movq	$0, (%rsp)
	movl	$0, 8(%rsp)
	call	parse_clos_into
	movq	(%rsp), %rax
	movl	8(%rsp), %edx
	addq	$16, %rsp
	movq	%rax, 32(%rbx)
	movl	%edx, 40(%rbx)
	movq	%rbx, %rax
	jmp	.Lpx_ret
.Lpx_bad:
	call	surf_tok
	movl	24(%rax), %esi
	leaq	.Lsurf_clos(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lpx_ret:
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_primary_extra, .-surf_primary_extra

/* rdi = ident name. If next is `{` and fields use `:`, parse a record literal. rax=expr or 0. */
	.globl	surf_record_lit
	.type	surf_record_lit, @function
surf_record_lit:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp			/* -48(%rbp): values */
	movq	%rdi, %r15
	call	surf_tok
	cmpl	$8, (%rax)
	jne	.Lrl_brace
	call	surf_ty_args
	call	surf_tok
.Lrl_brace:
	cmpl	$6, (%rax)
	jne	.Lrl0
	/* look ahead: ident ':' means record, else leave `{` for the caller */
	movq	toks(%rip), %rcx
	movl	tp(%rip), %edx
	addl	$1, %edx
	movslq	%edx, %rax
	salq	$5, %rax
	cmpl	$7, (%rcx,%rax)
	je	.Lrl_empty
	cmpl	$1, (%rcx,%rax)
	jne	.Lrl0
	addl	$1, %edx
	movslq	%edx, %rax
	salq	$5, %rax
	cmpl	$11, (%rcx,%rax)
	jne	.Lrl0
	addl	$1, tp(%rip)
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
.Lrl_loop:
	call	surf_tok
	cmpl	$7, (%rax)
	je	.Lrl_done
	cmpl	$1, (%rax)
	jne	.Lrl_bad
	movq	8(%rax), %rbx
	addl	$1, tp(%rip)
	call	surf_tok
	cmpl	$11, (%rax)
	jne	.Lrl_bad
	addl	$1, tp(%rip)
	call	parse_or
	movq	%rax, %r8
	cmpl	%r13d, %r14d
	jl	.Lrl_put				/* there is room: how many there are is less than how many fit */
	testl	%r13d, %r13d
	jne	.Lrl_grow
	movl	$4, %r13d
	movl	$32, %edi
	pushq	%r8
	pushq	%r8
	call	al_aalloc
	popq	%r8
	popq	%r8
	movq	%rax, %r12
	movl	$32, %edi
	pushq	%r8
	pushq	%r8
	call	al_aalloc
	popq	%r8
	popq	%r8
	movq	%rax, -48(%rbp)
	jmp	.Lrl_put
.Lrl_grow:
	addl	%r13d, %r13d
	movslq	%r13d, %rdi
	salq	$3, %rdi
	pushq	%r8
	pushq	%r8
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r12, %rsi
	movslq	%r14d, %rdx
	salq	$3, %rdx
	call	memcpy@PLT
	movq	%rax, %r12
	movslq	%r13d, %rdi
	salq	$3, %rdi
	call	al_aalloc
	movq	%rax, %rdi
	movq	-48(%rbp), %rsi
	movslq	%r14d, %rdx
	salq	$3, %rdx
	call	memcpy@PLT
	movq	%rax, -48(%rbp)
	popq	%r8
	popq	%r8
.Lrl_put:
	movq	-48(%rbp), %r9
	movslq	%r14d, %rax
	movq	%rbx, (%r12,%rax,8)
	movq	%r8, (%r9,%rax,8)
	addl	$1, %r14d
	call	surf_tok
	cmpl	$10, (%rax)
	jne	.Lrl_loop
	addl	$1, tp(%rip)
	jmp	.Lrl_loop
.Lrl_empty:
	addl	$2, tp(%rip)
	call	surf_zero
	movl	$10, (%rax)
	movq	%r15, 16(%rax)
	movl	$0, 40(%rax)
	jmp	.Lrl_ret
.Lrl_done:
	addl	$1, tp(%rip)
	call	surf_zero
	movq	%rax, %rbx
	movl	$10, (%rbx)
	movq	%r15, 16(%rbx)
	movq	%r12, 24(%rbx)
	movq	-48(%rbp), %r9
	movq	%r9, 32(%rbx)
	movl	%r14d, 40(%rbx)
	movq	%rbx, %rax
	jmp	.Lrl_ret
.Lrl_bad:
	call	surf_tok
	movl	24(%rax), %esi
	leaq	.Lsurf_rec(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lrl0:
	xorl	%eax, %eax
.Lrl_ret:
	leaq	-40(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	surf_record_lit, .-surf_record_lit

/* rdi=expr. Apply postfix `.field` and `(args)`. */
	.globl	surf_postfix
	.type	surf_postfix, @function
surf_postfix:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
.Lpf:
	call	surf_tok
	cmpl	$13, (%rax)
	je	.Lpf_field
	cmpl	$4, (%rax)
	je	.Lpf_call
	cmpl	$8, (%rax)
	je	.Lpf_ty
	cmpl	$16, (%rax)
	je	.Lpf_try
	movq	%rbx, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lpf_field:
	addl	$1, tp(%rip)
	call	surf_tok
	cmpl	$1, (%rax)
	jne	.Lpf_bad
	movq	8(%rax), %r12
	addl	$1, tp(%rip)
	call	surf_zero
	movl	$11, (%rax)
	movq	%r12, 16(%rax)
	movq	%rbx, 48(%rax)
	movq	%rax, %rbx
	jmp	.Lpf
.Lpf_call:
	addl	$1, tp(%rip)
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	call	surf_tok
	cmpl	$5, (%rax)
	je	.Lpf_cend
.Lpf_arg:
	subq	$8, %rsp			/* the stack as they want it, a whole block can be in there: h(1)(|x|{..}) */
	call	parse_or
	addq	$8, %rsp
	movq	%rax, %r8
	cmpl	%r13d, %r14d
	jl	.Lpf_put				/* there is room: how many there are is less than how many fit */
	testl	%r13d, %r13d
	jne	.Lpf_grow
	movl	$4, %r13d
	movl	$32, %edi
	pushq	%r8
	call	al_aalloc
	popq	%r8
	movq	%rax, %r12
	jmp	.Lpf_put
.Lpf_grow:
	addl	%r13d, %r13d
	movslq	%r13d, %rdi
	salq	$3, %rdi
	pushq	%r8
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r12, %rsi
	movslq	%r14d, %rdx
	salq	$3, %rdx
	call	memcpy@PLT
	movq	%rax, %r12
	popq	%r8
.Lpf_put:
	movslq	%r14d, %rax
	movq	%r8, (%r12,%rax,8)
	addl	$1, %r14d
	call	surf_tok
	cmpl	$10, (%rax)
	jne	.Lpf_endq
	addl	$1, tp(%rip)
	jmp	.Lpf_arg
.Lpf_endq:
	cmpl	$5, (%rax)
	jne	.Lpf_bad
.Lpf_cend:
	addl	$1, tp(%rip)
	call	surf_zero
	movl	$13, (%rax)
	movq	%rbx, 48(%rax)
	movq	%r12, 32(%rax)
	movl	%r14d, 40(%rax)
	movq	%rax, %rbx
	jmp	.Lpf
.Lpf_ty:
	cmpl	$2, (%rbx)
	jne	.Lpf_done_ty
	call	surf_tyargs_ahead
	testl	%eax, %eax
	je	.Lpf_done_ty
	call	surf_ty_args
	call	surf_tok
	cmpl	$6, (%rax)
	jne	.Lpf
	movq	16(%rbx), %rdi
	subq	$8, %rsp
	call	surf_record_lit
	addq	$8, %rsp
	testq	%rax, %rax
	je	.Lpf_bad
	movq	%rax, %rbx
	jmp	.Lpf
.Lpf_done_ty:
	movq	%rbx, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lpf_try:
	/* Try only when `?` stays on the expression line; next-line `?` is dense if. */
	movl	24(%rax), %ecx
	movl	tp(%rip), %edx
	subl	$1, %edx
	movslq	%edx, %rdx
	salq	$5, %rdx
	addq	toks(%rip), %rdx
	cmpl	%ecx, 24(%rdx)
	jne	.Lpf_try_leave
	addl	$1, tp(%rip)
	call	surf_zero
	movl	$15, (%rax)
	movq	%rbx, 48(%rax)
	movq	%rax, %rbx
	jmp	.Lpf
.Lpf_try_leave:
	movq	%rbx, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lpf_bad:
	call	surf_tok
	movl	24(%rax), %esi
	leaq	.Lsurf_post(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	surf_postfix, .-surf_postfix

	.type	surf_env_find, @function
	.globl	surf_env_find
surf_env_find:
	movl	env_n(%rip), %ecx
	testl	%ecx, %ecx
	jle	.Lef0
	movq	env(%rip), %rdx
	subl	$1, %ecx
	movslq	%ecx, %rcx
	leaq	(%rcx,%rcx,2), %rcx
	salq	$4, %rcx
	addq	%rcx, %rdx
.Lef:
	movq	(%rdx), %rsi
	movq	%rdi, %r8
	pushq	%rdx
	pushq	%rdi
	call	qcmp
	popq	%rdi
	popq	%rdx
	testl	%eax, %eax
	je	.Lef1
	subq	$48, %rdx
	cmpq	env(%rip), %rdx
	jb	.Lef0
	jmp	.Lef
.Lef1:
	movq	%rdx, %rax
	ret
.Lef0:
	xorl	%eax, %eax
	ret
	.size	surf_env_find, .-surf_env_find

	.type	surf_enum_of, @function
	.globl	surf_enum_of
surf_enum_of:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	nenums(%rip), %ecx
	testl	%ecx, %ecx
	jle	.Leo0
	movq	enums(%rip), %r8
	xorl	%edx, %edx
.Leo_e:
	movl	16(%r8), %r9d
	movq	8(%r8), %r10
	xorl	%eax, %eax
.Leo_v:
	cmpl	%r9d, %eax
	jge	.Leo_n
	movq	(%r10,%rax,8), %rsi
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%rcx
	pushq	%rdx
	pushq	%r8
	pushq	%r9
	pushq	%r10
	call	qcmp
	popq	%r10
	popq	%r9
	popq	%r8
	popq	%rdx
	popq	%rcx
	movl	%eax, %r11d
	popq	%rax
	testl	%r11d, %r11d
	je	.Leo1
	addl	$1, %eax
	jmp	.Leo_v
.Leo_n:
	addl	$1, %edx
	addq	$24, %r8
	cmpl	nenums(%rip), %edx
	jl	.Leo_e
.Leo0:
	xorl	%eax, %eax
	popq	%rbx
	ret
.Leo1:
	movq	(%r8), %rax
	popq	%rbx
	ret
	.size	surf_enum_of, .-surf_enum_of

	.type	surf_variant, @function
	.globl	surf_variant_there
surf_variant_there:
surf_variant:
	movl	nenums(%rip), %ecx
	testl	%ecx, %ecx
	jle	.Lsv0
	movq	enums(%rip), %r8
	xorl	%edx, %edx
.Lsv_e:
	movl	16(%r8), %r9d
	movq	8(%r8), %r10
	xorl	%eax, %eax
.Lsv_v:
	cmpl	%r9d, %eax
	jge	.Lsv_n
	movq	(%r10,%rax,8), %rsi
	pushq	%rdi
	pushq	%r8
	pushq	%r9
	pushq	%r10
	pushq	%rax
	call	qcmp
	movl	%eax, %r11d
	popq	%rax
	popq	%r10
	popq	%r9
	popq	%r8
	popq	%rdi
	testl	%r11d, %r11d
	je	.Lsv1
	addl	$1, %eax
	jmp	.Lsv_v
.Lsv_n:
	addl	$1, %edx
	addq	$24, %r8
	cmpl	nenums(%rip), %edx
	jl	.Lsv_e
.Lsv0:
	xorl	%eax, %eax
	ret
.Lsv1:
	movq	(%r10,%rax,8), %rax		/* not rsi: strcmp moves it, when the names are long or cross a line of memory */
	ret
	.size	surf_variant, .-surf_variant

	.globl	surf_unbound
	.type	surf_unbound, @function
surf_unbound:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_unbound_body
	ret
surf_unbound_body:
	pushq	%rbx
	pushq	%rsi
	movq	%rdi, %rbx
	movq	%rsi, %rdi
	call	surf_variant
	popq	%rsi
	testq	%rax, %rax
	je	.Lub
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	movl	$1, %eax
	popq	%rbx
	ret
.Lub:
	pushq	%rsi
	movq	%rsi, %rdi
	call	al_find_fn
	popq	%rsi
	testq	%rax, %rax
	je	.Lub0
	movl	$10, (%rbx)
	movq	$0, 8(%rbx)
	movq	8(%rax), %rcx
	movq	%rcx, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	movl	$1, %eax
	popq	%rbx
	ret
.Lub0:
	movq	%rsi, %rdi			/* None: print(None) is as x:=None print(x) */
	pushq	%rsi
	call	surf_is_ctor
	popq	%rsi
	testl	%eax, %eax
	je	.Lub1
	xorl	%ecx, %ecx
	movl	$8, (%rbx)
	movq	%rcx, 8(%rbx)
	movq	%rsi, 16(%rbx)
	movq	%rcx, 24(%rbx)
	movl	%ecx, 32(%rbx)
	movl	$1, %eax
.Lub1:	popq	%rbx
	ret
	.size	surf_unbound, .-surf_unbound

	.type	surf_num, @function
surf_num:
	movl	(%rdi), %eax
	cmpl	$5, %eax
	je	.Ln_f
	cmpl	$1, %eax
	je	.Ln_i
	cmpl	$11, %eax			/* one that carries its derivative */
	je	.Ln_f
	cmpl	$13, %eax
	je	.Ln_f
	xorl	%eax, %eax
	ret
.Ln_f:
	movsd	8(%rdi), %xmm0
	movl	$1, %eax
	ret
.Ln_i:
	cvtsi2sdq	8(%rdi), %xmm0
	movl	$1, %eax
	ret
	.size	surf_num, .-surf_num

/* rdi=out, rsi=left val, rdx=right val, ecx=op char. eax=1 if handled. */
	.globl	surf_bin
	.type	surf_bin, @function
surf_bin:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, %r8d
	movl	(%r12), %eax
	movl	(%r13), %edx
	cmpl	$13, %eax
	je	.Lb_tape
	cmpl	$13, %edx
	je	.Lb_tape
	cmpl	$11, %eax
	je	.Lb_dual
	cmpl	$11, %edx
	je	.Lb_dual
	cmpl	$5, (%r12)
	je	.Lb_go
	cmpl	$5, (%r13)
	jne	.Lb_no
.Lb_go:
	movq	%r12, %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lb_no
	movsd	%xmm0, %xmm1
	movq	%r13, %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lb_no
	cmpl	$43, %r8d
	je	.Lb_add
	cmpl	$45, %r8d
	je	.Lb_sub
	cmpl	$42, %r8d
	je	.Lb_mul
	cmpl	$47, %r8d
	jne	.Lb_no
	divsd	%xmm0, %xmm1
	jmp	.Lb_out
.Lb_add:
	addsd	%xmm0, %xmm1
	jmp	.Lb_out
.Lb_sub:
	subsd	%xmm0, %xmm1
	jmp	.Lb_out
.Lb_mul:
	mulsd	%xmm0, %xmm1
.Lb_out:
	movl	$5, (%rbx)
	movsd	%xmm1, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	movl	$1, %eax
	jmp	.Lb_ret
/* a value and its derivative beside it (grad, jvp): xmm1 xmm3 the left one, xmm0 xmm2 the right one */
.Lb_dual:
	movq	%r12, %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lb_no
	movsd	%xmm0, %xmm1
	pxor	%xmm3, %xmm3
	cmpl	$11, (%r12)
	jne	1f
	movsd	16(%r12), %xmm3
1:	movq	%r13, %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lb_no
	pxor	%xmm2, %xmm2
	cmpl	$11, (%r13)
	jne	1f
	movsd	16(%r13), %xmm2
1:	cmpl	$'+', %r8d
	jne	1f
	addsd	%xmm0, %xmm1
	addsd	%xmm2, %xmm3
	jmp	4f
1:	cmpl	$'-', %r8d
	jne	1f
	subsd	%xmm0, %xmm1
	subsd	%xmm2, %xmm3
	jmp	4f
1:	mulsd	%xmm0, %xmm3
	mulsd	%xmm1, %xmm2
	cmpl	$'*', %r8d
	jne	1f
	mulsd	%xmm0, %xmm1
	addsd	%xmm2, %xmm3
	jmp	4f
1:	divsd	%xmm0, %xmm1
	subsd	%xmm2, %xmm3
	mulsd	%xmm0, %xmm0
	divsd	%xmm0, %xmm3
4:	movl	$11, (%rbx)
	movsd	%xmm3, 16(%rbx)
	jmp	.Lb_ad
/* a value that remembers where it comes from (grad_rev, vjp): 16 its place on the tape */
.Lb_tape:
	subq	$32, %rsp
	movl	%r8d, 16(%rsp)
	movq	%r12, %rdi
	call	surf_tapeof
	testl	%eax, %eax
	js	.Lb_tno
	movl	%eax, (%rsp)
	movsd	%xmm0, 8(%rsp)
	movq	%r13, %rdi
	call	surf_tapeof
	testl	%eax, %eax
	js	.Lb_tno
	movl	%eax, %edx
	movl	(%rsp), %esi
	movsd	8(%rsp), %xmm1
	movl	16(%rsp), %r8d
	addq	$32, %rsp
	movl	$2, %edi
	cmpl	$'+', %r8d
	jne	1f
	addsd	%xmm0, %xmm1
	jmp	4f
1:	incl	%edi
	cmpl	$'-', %r8d
	jne	1f
	subsd	%xmm0, %xmm1
	jmp	4f
1:	incl	%edi
	cmpl	$'*', %r8d
	jne	1f
	mulsd	%xmm0, %xmm1
	jmp	4f
1:	incl	%edi
	divsd	%xmm0, %xmm1
4:	movsd	%xmm1, 8(%rbx)
	movsd	%xmm1, %xmm0
	call	surf_rev_push
	movsd	8(%rbx), %xmm1
	movl	$13, (%rbx)
	movslq	%eax, %rax
	movq	%rax, 16(%rbx)
.Lb_ad:	movsd	%xmm1, 8(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	movl	$1, %eax
	jmp	.Lb_ret
.Lb_tno:
	addq	$32, %rsp
.Lb_no:
	xorl	%eax, %eax
.Lb_ret:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_bin, .-surf_bin

/* rdi=out, rsi=left, rdx=right, ecx=op. Comparison ops encoded as the raw byte. eax=1 handled. */
	.globl	surf_cmp
	.type	surf_cmp, @function
surf_cmp:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	$1<<5|1<<11|1<<13, %eax
	movl	(%rsi), %r8d
	btl	%r8d, %eax
	jc	.Lc_go
	movl	(%rdx), %r8d
	btl	%r8d, %eax
	jnc	.Lc_no
.Lc_go:
	movl	%ecx, %r8d
	movq	%rdx, %r9
	movq	%rsi, %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lc_no
	movsd	%xmm0, %xmm1
	movq	%r9, %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lc_no
	cmpl	$60, %r8d
	je	.Lc_lt
	cmpl	$62, %r8d
	je	.Lc_gt
	cmpl	$33, %r8d
	je	.Lc_ne
	cmpl	$76, %r8d
	je	.Lc_le
	cmpl	$71, %r8d
	je	.Lc_ge
	ucomisd	%xmm0, %xmm1
	sete	%al
	jmp	.Lc_out
.Lc_lt:
	ucomisd	%xmm0, %xmm1
	setb	%al
	jmp	.Lc_out
.Lc_gt:
	ucomisd	%xmm0, %xmm1
	seta	%al
	jmp	.Lc_out
.Lc_ne:
	ucomisd	%xmm0, %xmm1
	setne	%al
	jmp	.Lc_out
.Lc_le:
	ucomisd	%xmm0, %xmm1
	setbe	%al
	jmp	.Lc_out
.Lc_ge:
	ucomisd	%xmm0, %xmm1
	setae	%al
.Lc_out:
	movzbl	%al, %eax
	movl	$3, (%rbx)
	movq	%rax, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	movl	$1, %eax
	popq	%rbx
	ret
.Lc_no:
	/* Int==Str / Str==Int cross-type coercion (== only) */
	cmpl	$61, %ecx
	jne	.Lc_miss
	movl	(%rsi), %eax
	cmpl	$1, %eax
	jne	.Lc_si
	cmpl	$2, (%rdx)
	jne	.Lc_miss
	/* Int(left) == Str(right): convert int→str, strcmp */
	pushq	%rdx
	subq	$32, %rsp
	movq	8(%rsi), %rcx
	leaq	(%rsp), %rdi
	movl	$31, %esi
	leaq	.Lsurf_lld(%rip), %rdx
	xorl	%eax, %eax
	call	al_snprintf
	movq	32(%rsp), %rdx
	movq	16(%rdx), %rdi
	leaq	(%rsp), %rsi
	call	qcmp
	addq	$40, %rsp
	testl	%eax, %eax
	sete	%al
	jmp	.Lc_xout
.Lc_si:
	cmpl	$2, %eax
	jne	.Lc_miss
	cmpl	$1, (%rdx)
	jne	.Lc_miss
	/* Str(left) == Int(right): convert int→str, strcmp */
	pushq	%rsi
	subq	$32, %rsp
	movq	8(%rdx), %rcx
	leaq	(%rsp), %rdi
	movl	$31, %esi
	leaq	.Lsurf_lld(%rip), %rdx
	xorl	%eax, %eax
	call	al_snprintf
	movq	32(%rsp), %rsi
	movq	16(%rsi), %rdi
	leaq	(%rsp), %rsi
	call	qcmp
	addq	$40, %rsp
	testl	%eax, %eax
	sete	%al
.Lc_xout:
	movzbl	%al, %eax
	movl	$3, (%rbx)
	movq	%rax, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	movl	$1, %eax
	popq	%rbx
	ret
.Lc_miss:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	surf_cmp, .-surf_cmp

/* rdi where, rsi a value, rdx a name that is not one of its fields: the method with that name, that has to be there */
	.globl	surf_method
	.type	surf_method, @function
surf_method:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	cmpl	$6, (%rsi)
	je	0f
	cmpl	$8, (%rsi)
	je	0f
	movl	(%rsi), %edi
	call	n_tagof
	movq	%rax, %rsi
	movq	%r13, %rdx
	leaq	.Lsurf_field(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
0:	movq	16(%r12), %rdi			/* P{..}, or Name(..), that has the methods of its enum */
	cmpl	$8, (%r12)
	jne	2f
	call	surf_enum_of
	movq	%rax, %rdi
	testq	%rax, %rax
	jne	2f
	movq	16(%r12), %rdi
2:	testq	%rdi, %rdi
	je	3f
	movq	%r13, %rsi
	call	rk_method
	testq	%rax, %rax
	jne	1f
3:	leaq	rk_none0(%rip), %rdi
	leaq	.LCanon(%rip), %rsi
	movq	16(%r12), %rax
	testq	%rax, %rax
	cmovne	%rax, %rsi
	movq	%r13, %rdx
	xorl	%eax, %eax
	call	al_die
1:	movl	$40, %edi
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r12, %rsi
	call	surf_vcopy
	movl	$9, (%rbx)
	movq	$0, 8(%rbx)
	movq	16(%r12), %rax
	movq	%rax, 16(%rbx)
	movq	%r13, 24(%rbx)
	movq	%rdi, 32(%rbx)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_method, .-surf_method

/* rdi=val. eax=1 if printed. */
/* fputs(str, stdout): surf_print used to call fputs with no stream (garbage %rsi -> segfault).
   Self-aligning (andq) because its callers push an odd number of saved regs around it. */
	.type	surf_puts, @function
surf_puts:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	leaq	stdout(%rip), %rax
	movq	(%rax), %rsi
	call	al_fputs
	leave
	ret
	.size	surf_puts, .-surf_puts

	.globl	surf_print
	.type	surf_print, @function
surf_print:
	cmpl	$0, (%rdi)
	jne	1f
	xorl	%eax, %eax
	ret
1:	subq	$8, %rsp
	call	surf_out
	movl	$10, %edi
	call	al_putchar
	movl	$1, %eax
	addq	$8, %rsp
	ret
/* any value, without an end of line: rdi it */
surf_out:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$56, %rsp
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	movq	16(%rbx), %rdi
	cmpl	$2, %eax
	je	.Lpr_text
	cmpl	$10, %eax
	je	.Lpr_text
	cmpl	$1, %eax
	jne	1f
	movq	8(%rbx), %rsi
	leaq	.Lsurf_lld(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	jmp	.Lpr_out
1:	cmpl	$3, %eax
	jne	1f
	leaq	.Lsurf_true(%rip), %rdi
	leaq	.Lsurf_false(%rip), %rax
	cmpq	$0, 8(%rbx)
	cmove	%rax, %rdi
.Lpr_text:
	call	surf_puts
	jmp	.Lpr_out
1:	cmpl	$5, %eax
	je	2f
	cmpl	$11, %eax
	je	2f
	cmpl	$13, %eax
	jne	3f
2:	movsd	8(%rbx), %xmm0
	movq	%rsp, %rdi
	call	flt_put
	movq	%rsp, %rdi
	jmp	.Lpr_text
3:	movl	$'[' | ']'<<8, %r14d		/* its letters, and 1 when its things have names */
	movl	$40, %r13d
	cmpl	$4, %eax
	je	5f
	movl	$'(' | ')'<<8, %r14d
	cmpl	$8, %eax
	je	4f
	movl	$'{' | '}'<<8 | 1<<16, %r14d
	movl	$48, %r13d
	movq	$0, 48(%rsp)
	cmpl	$6, %eax
	je	4f
	movl	$40, %r13d
	movq	%rdi, 48(%rsp)			/* a map: its names are beside */
	cmpl	$12, %eax
	je	5f
	leaq	.Lsurf_fnv(%rip), %rdi
	cmpl	$7, %eax
	je	.Lpr_text
	cmpl	$9, %eax
	jne	.Lpr_out
	jmp	.Lpr_text
4:	testq	%rdi, %rdi			/* what it is */
	je	5f
	leaq	sp_box(%rip), %rcx
	cmpq	%rcx, %rdi
	jne	46f
	leaq	.Lsurf_box(%rip), %rdi
	call	surf_puts
	movq	24(%rbx), %rbx
	cmpl	$0, 40(%rbx)			/* it has itself */
	leaq	.Lsurf_dots(%rip), %rdi
	jne	47f
	movl	$1, 40(%rbx)
	pushq	%rbx
	pushq	%rbx
	subq	$48, %rsp
	movq	%rsp, %rdi
	movq	%rbx, %rsi
	call	nat_cellval
	movq	%rsp, %rdi
	call	surf_out
	addq	$48, %rsp
	popq	%rbx
	popq	%rbx
	movl	$0, 40(%rbx)
	leaq	.Lsurf_close(%rip), %rdi
47:	call	surf_puts
	jmp	.Lpr_out
46:	leaq	sp_bytes(%rip), %rcx
	cmpq	%rcx, %rdi
	jne	42f
	call	surf_puts
	movl	$'[', %edi
	call	al_putchar
	movq	24(%rbx), %rdi
	call	by_root
	movq	%rax, %r12
	movq	%rdx, %r13
	xorl	%ebx, %ebx
43:	cmpq	%r13, %rbx
	jge	45f
	testq	%rbx, %rbx
	je	44f
	leaq	.Lsurf_comma(%rip), %rdi
	call	surf_puts
44:	movzbl	(%r12,%rbx), %esi
	leaq	.Lsurf_lld(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	incq	%rbx
	jmp	43b
45:	movl	$']', %edi
	call	al_putchar
	jmp	.Lpr_out
42:	leaq	sp_ten(%rip), %rcx
	cmpq	%rcx, %rdi
	jne	41f
	cmpl	$6, (%rbx)
	jne	41f
	call	surf_puts
	movl	$'[', %edi			/* a Ten: its numbers are one after another */
	movl	$'[' | ']'<<8, %r14d
	movl	$40, %r13d
	call	al_putchar
	movq	24(%rbx), %rax
	movq	(%rax), %r12
	movl	8(%rax), %ebx
	jmp	8f
41:	call	surf_puts
	cmpl	$8, (%rbx)
	jne	5f
	cmpl	$0, 32(%rbx)
	je	.Lpr_out
5:	movzbl	%r14b, %edi
	call	al_putchar
	movq	24(%rbx), %r12
	movl	32(%rbx), %ebx
	jmp	8f
6:	testl	$1<<16, %r14d
	je	7f
	movq	(%r12), %rdi
	movq	48(%rsp), %rax
	testq	%rax, %rax
	je	61f
	movq	(%rax), %rdi
	addq	$8, 48(%rsp)
61:	call	surf_puts
	movl	$':', %edi
	call	al_putchar
	leaq	-40(%r12,%r13), %rdi
	call	surf_out
	addq	%r13, %r12
	testl	%ebx, %ebx
	je	9f
	movl	$',', %edi
	call	al_putchar
	jmp	8f
7:	movq	%r12, %rdi
	call	surf_out
	addq	%r13, %r12
	testl	%ebx, %ebx
	je	9f
	leaq	.Lsurf_comma(%rip), %rdi
	call	surf_puts
8:	decl	%ebx
	jns	6b
9:	movl	%r14d, %edi
	shrl	$8, %edi
	movzbl	%dil, %edi
	call	al_putchar
.Lpr_out:
	addq	$56, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.section .rodata
.Lsurf_true: .string "true"
.Lsurf_false: .string "false"
.Lsurf_fnv: .string "<function>"
.Lsurf_comma: .string ", "
.Lsurf_box: .string "box("
.Lsurf_dots: .string "..)"
.Lsurf_close: .string ")"
	.text
	.size	surf_print, .-surf_print

	.data
	.align 4
	.text
/* rdi = ident pattern expr. If next is `{`, parse record pattern and return it. */
	.globl	surf_pat_record
	.type	surf_pat_record, @function
surf_pat_record:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	call	surf_tok
	cmpl	$6, (%rax)
	jne	.Lpr_keep
	addl	$1, tp(%rip)
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
.Lpr_loop:
	call	surf_tok
	cmpl	$7, (%rax)
	je	.Lpr_done
	cmpl	$1, (%rax)
	jne	.Lpr_bad
	movq	8(%rax), %r8
	addl	$1, tp(%rip)
	movq	%r8, %r9
	call	surf_tok
	cmpl	$11, (%rax)
	jne	.Lpr_store
	addl	$1, tp(%rip)
	call	surf_tok
	cmpl	$2, (%rax)
	je	.Lpr_lit
	cmpl	$1, (%rax)
	jne	.Lpr_bad
	movq	8(%rax), %r9
	addl	$1, tp(%rip)
	jmp	.Lpr_store
.Lpr_lit:
	movq	16(%rax), %rcx
	addl	$1, tp(%rip)
	movl	$24, %edi
	pushq	%r8
	pushq	%rcx
	call	al_aalloc
	popq	%rcx
	movq	%rax, %rdi
	movl	$24, %esi
	leaq	.Lsurf_plit(%rip), %rdx
	movq	%rcx, %r9
	movq	%r9, %rcx
	xorl	%eax, %eax
	pushq	%rdi
	call	al_snprintf
	popq	%r9
	popq	%r8
.Lpr_store:
	testl	%r13d, %r13d
	jne	.Lpr_growcheck
	movl	$4, %r13d
	movl	$32, %edi
	pushq	%r8
	pushq	%r9
	call	al_aalloc
	movq	%rax, %r12
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, %r15
	popq	%r9
	popq	%r8
	jmp	.Lpr_put
.Lpr_growcheck:
	cmpl	%r13d, %r14d
	jl	.Lpr_put
	addl	%r13d, %r13d
	movslq	%r13d, %rdi
	salq	$3, %rdi
	pushq	%r8
	pushq	%r9
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r12, %rsi
	movslq	%r14d, %rdx
	salq	$3, %rdx
	call	memcpy@PLT
	movq	%rax, %r12
	movslq	%r13d, %rdi
	salq	$3, %rdi
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r15, %rsi
	movslq	%r14d, %rdx
	salq	$3, %rdx
	call	memcpy@PLT
	movq	%rax, %r15
	popq	%r9
	popq	%r8
.Lpr_put:
	movslq	%r14d, %rax
	movq	%r8, (%r12,%rax,8)
	movq	%r9, (%r15,%rax,8)
	addl	$1, %r14d
	call	surf_tok
	cmpl	$10, (%rax)
	jne	.Lpr_loop
	addl	$1, tp(%rip)
	jmp	.Lpr_loop
.Lpr_done:
	addl	$1, tp(%rip)
	call	surf_zero
	movl	$14, (%rax)
	movq	16(%rbx), %rdx
	movq	%rdx, 16(%rax)
	movq	%r12, 24(%rax)
	movq	%r15, 32(%rax)
	movl	%r14d, 40(%rax)
	jmp	.Lpr_ret
.Lpr_keep:
	movq	%rbx, %rax
	jmp	.Lpr_ret
.Lpr_bad:
	call	surf_tok
	movl	24(%rax), %esi
	leaq	.Lsurf_pat(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lpr_ret:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_pat_record, .-surf_pat_record


	.globl	surf_ty_args
	.type	surf_ty_args, @function
surf_ty_args:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_ty_args_body
	ret
surf_ty_args_body:
	call	surf_tok
	cmpl	$4, (%rax)
	je	.Lta_fn
	cmpl	$8, (%rax)
	jne	.Lta0
	movl	$1, %ecx
	addl	$1, tp(%rip)
.Lta_l:
	call	surf_tok
	movl	(%rax), %edx
	testl	%edx, %edx
	je	.Lta0
	cmpl	$8, %edx
	jne	.Lta_c
	addl	$1, %ecx
.Lta_c:
	cmpl	$9, %edx
	jne	.Lta_n
	subl	$1, %ecx
	je	.Lta_d
.Lta_n:
	addl	$1, tp(%rip)
	jmp	.Lta_l
.Lta_d:
	addl	$1, tp(%rip)
.Lta0:
	ret
.Lta_fn:					/* Fn(I,S)>B: what it takes, and what it gives */
	cmpl	$1, -32(%rax)
	jne	.Lta0
	movq	-32+8(%rax), %rdi
	cmpw	$'F'|'n'<<8, (%rdi)
	jne	.Lta0
	cmpb	$0, 2(%rdi)
	jne	.Lta0
	subq	$8, %rsp
	addl	$1, tp(%rip)
2:	call	surf_tok
	cmpl	$5, (%rax)
	je	3f
	call	parse_ty0
	call	surf_tok
	cmpl	$10, (%rax)
	jne	4f
	addl	$1, tp(%rip)
	jmp	2b
4:	cmpl	$1, (%rax)
	je	2b
	movl	$5, %edx
	cmpl	$5, (%rax)
	jne	5f
3:	addl	$1, tp(%rip)
	call	surf_tok
	movl	$20, %edx
	cmpl	$20, (%rax)
	jne	5f
	addl	$1, tp(%rip)
	call	parse_ty0
	movl	$0, ty_in(%rip)
	addq	$8, %rsp
	ret
5:	movl	24(%rax), %esi
	leaq	rk_needs(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	surf_ty_args, .-surf_ty_args

/* eax=1 if `[` ... `]` is followed by `(` or `{` */
	.globl	surf_tyargs_ahead
	.type	surf_tyargs_ahead, @function
surf_tyargs_ahead:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_tyargs_ahead_body
	ret
surf_tyargs_ahead_body:
	call	surf_tok
	cmpl	$8, (%rax)
	jne	.Lth0
	movq	toks(%rip), %r8
	movl	tp(%rip), %ecx
	movl	$1, %edx
.Lth_l:
	addl	$1, %ecx
	movslq	%ecx, %rax
	salq	$5, %rax
	movl	(%r8,%rax), %eax
	testl	%eax, %eax
	je	.Lth0
	cmpl	$8, %eax
	jne	.Lth_c
	addl	$1, %edx
.Lth_c:
	cmpl	$9, %eax
	jne	.Lth_l
	subl	$1, %edx
	jne	.Lth_l
	addl	$1, %ecx
	movslq	%ecx, %rax
	salq	$5, %rax
	movl	(%r8,%rax), %eax
	cmpl	$4, %eax
	je	.Lth1
	cmpl	$6, %eax
	je	.Lth1
.Lth0:
	xorl	%eax, %eax
	ret
.Lth1:
	movl	$1, %eax
	ret
	.size	surf_tyargs_ahead, .-surf_tyargs_ahead

/* rdi = fn name. Skip `[T]` and join `Type.method`. rax = name. */
	.globl	surf_fn_after_name
	.type	surf_fn_after_name, @function
surf_fn_after_name:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_fn_after_name_body
	ret
surf_fn_after_name_body:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	call	surf_tok
	cmpl	$13, (%rax)
	jne	.Lfn_ty
	addl	$1, tp(%rip)
	call	surf_tok
	cmpl	$1, (%rax)
	jne	.Lfn_ty
	movq	8(%rax), %r12
	addl	$1, tp(%rip)
	movq	%rbx, %rdi
	call	strlen@PLT
	movq	%rax, %rcx
	movq	%r12, %rdi
	pushq	%rcx
	call	strlen@PLT
	popq	%rcx
	leaq	2(%rcx,%rax), %rdi
	pushq	%rax
	call	al_aalloc
	movq	%rax, %rdi
	movq	%rbx, %rsi
	pushq	%rax
	call	strcpy@PLT
	popq	%rdi
	movq	%rdi, %rbx
	movq	%rdi, %rax
	/* append dot */
	movq	%rbx, %rdi
	call	strlen@PLT
	movb	$46, (%rbx,%rax)
	leaq	1(%rbx,%rax), %rdi
	movq	%r12, %rsi
	call	strcpy@PLT
	popq	%rax
.Lfn_ty:
	call	surf_ty_args
	movq	%rbx, %rax
	popq	%r12
	popq	%rbx
	ret
	.size	surf_fn_after_name, .-surf_fn_after_name

/* If current token is `(`, skip a balanced payload list. */
	.globl	surf_skip_payload
	.type	surf_skip_payload, @function
surf_skip_payload:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_skip_payload_body
	ret
surf_skip_payload_body:
	call	surf_tok
	pushq	%rax
	call	rk_case_end
	popq	%rax
	cmpl	$4, (%rax)
	jne	.Lsp0
	movl	$1, %ecx
	addl	$1, tp(%rip)
.Lsp_l:
	call	surf_tok
	movl	(%rax), %edx
	testl	%edx, %edx
	je	.Lsp0
	cmpl	$4, %edx
	jne	.Lsp_c
	addl	$1, %ecx
.Lsp_c:
	cmpl	$5, %edx
	jne	.Lsp_n
	subl	$1, %ecx
	je	.Lsp_d
.Lsp_n:
	addl	$1, tp(%rip)
	jmp	.Lsp_l
.Lsp_d:
	addl	$1, tp(%rip)
.Lsp0:
	ret
	.size	surf_skip_payload, .-surf_skip_payload

	.globl	surf_skip_ascribe
	.type	surf_skip_ascribe, @function
surf_skip_ascribe:
	movq	%rax, rk_asce(%rip)		/* the expression before it */
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_skip_ascribe_body
	ret
surf_skip_ascribe_body:
	call	surf_tok
	cmpl	$11, (%rax)
	jne	.Lsa0
	addl	$1, tp(%rip)
	call	parse_ty
	call	rk_after
.Lsa0:
	ret
	.size	surf_skip_ascribe, .-surf_skip_ascribe

/* rdi = ident pattern expr. rax = same or ctor pattern. */
	.globl	surf_pat_ctor
	.type	surf_pat_ctor, @function
surf_pat_ctor:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_pat_ctor_body
	ret
surf_pat_ctor_body:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	call	surf_tok
	cmpl	$4, (%rax)
	jne	.Lpc_ret
	cmpl	$2, (%rbx)
	jne	.Lpc_ret
	addl	$1, tp(%rip)
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	call	surf_tok
	cmpl	$5, (%rax)
	je	.Lpc_end
.Lpc_one:
	call	surf_zero
	movq	%rax, %r8
	call	surf_tok
	cmpl	$2, (%rax)
	je	.Lpc_int
	cmpl	$1, (%rax)
	jne	.Lpc_bad
	movq	8(%rax), %rcx
	addl	$1, tp(%rip)
	movl	$2, (%r8)
	movq	%rcx, 16(%r8)
	movq	%r8, %rdi
	call	surf_pat_ctor
	movq	%rax, %r8
	jmp	.Lpc_put
.Lpc_int:
	movq	16(%rax), %rcx
	addl	$1, tp(%rip)
	movl	$0, (%r8)
	movq	%rcx, 8(%r8)
.Lpc_put:
	cmpl	%r13d, %r14d
	jl	.Lpc_st				/* there is room: how many there are is less than how many fit */
	testl	%r13d, %r13d
	jne	.Lpc_gr
	movl	$4, %r13d
	movl	$32, %edi
	pushq	%r8
	call	al_aalloc
	popq	%r8
	movq	%rax, %r12
	jmp	.Lpc_st
.Lpc_gr:
	addl	%r13d, %r13d
	movslq	%r13d, %rdi
	salq	$3, %rdi
	pushq	%r8
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r12, %rsi
	movslq	%r14d, %rdx
	salq	$3, %rdx
	call	memcpy@PLT
	movq	%rax, %r12
	popq	%r8
.Lpc_st:
	movslq	%r14d, %rax
	movq	%r8, (%r12,%rax,8)
	addl	$1, %r14d
	call	surf_tok
	cmpl	$10, (%rax)
	jne	.Lpc_cl
	addl	$1, tp(%rip)
	jmp	.Lpc_one
.Lpc_cl:
	cmpl	$5, (%rax)
	jne	.Lpc_bad
.Lpc_end:
	addl	$1, tp(%rip)
	movl	$15, (%rbx)
	movq	%r12, 24(%rbx)
	movl	%r14d, 40(%rbx)
.Lpc_ret:
	movq	%rbx, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lpc_bad:
	call	surf_tok
	movl	24(%rax), %esi
	leaq	.Lsurf_ctor(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	surf_pat_ctor, .-surf_pat_ctor

	.type	surf_vcopy, @function
surf_vcopy:
	movdqu	(%rsi), %xmm0
	movups	%xmm0, (%rdi)
	movdqu	16(%rsi), %xmm0
	movups	%xmm0, 16(%rdi)
	movq	32(%rsi), %rax
	movq	%rax, 32(%rdi)
	ret
	.size	surf_vcopy, .-surf_vcopy

/* e?  rdi where the value inside of Ok or Some goes, rsi e > eax 1 when it is Err or None: that goes to rdi, and the function ends */
	.globl	surf_try
	.type	surf_try, @function
surf_try:
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	surf_vcopy
	cmpl	$8, (%rsp)
	jne	.Ltr_bad
	movq	16(%rsp), %rdi
	leaq	.Lsurf_ok(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Ltr_yes
	movq	16(%rsp), %rdi
	leaq	.Lsurf_some(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Ltr_yes
	movq	16(%rsp), %rdi
	leaq	.Lsurf_err(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Ltr_no
	movq	16(%rsp), %rdi
	leaq	.Lsurf_none(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Ltr_bad
.Ltr_no:
	movq	%rbx, %rdi
	leaq	(%rsp), %rsi
	call	surf_vcopy
	movl	$1, %eax
	jmp	.Ltr_ret
.Ltr_yes:
	cmpl	$0, 32(%rsp)
	jle	.Ltr_bad
	movq	%rbx, %rdi
	movq	24(%rsp), %rsi
	call	surf_vcopy
	xorl	%eax, %eax
	jmp	.Ltr_ret
.Ltr_bad:
	movl	(%rsp), %edi
	call	n_tagof
	movq	%rax, %rsi
	leaq	rk_notry(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Ltr_ret:
	addq	$48, %rsp
	popq	%rbx
	ret
	.size	surf_try, .-surf_try

/* or_else(x,..)  rdi where what is in x goes, rsi x > eax 1 when there is nothing: None, an Err, a null of json. What is none of those is itself */
	.globl	surf_or
	.type	surf_or, @function
surf_or:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	(%r12), %eax
	testl	%eax, %eax
	je	.Lor_no
	cmpl	$8, %eax
	jne	.Lor_it
	movq	16(%r12), %rdi
	leaq	.Lsurf_none(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lor_no
	movq	16(%r12), %rdi
	leaq	.Lsurf_err(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lor_no
	movq	16(%r12), %rdi
	leaq	.Lsurf_ok(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lor_in
	movq	16(%r12), %rdi
	leaq	.Lsurf_some(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lor_it
.Lor_in:
	cmpl	$0, 32(%r12)
	jle	.Lor_no
	movq	24(%r12), %r12
.Lor_it:
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	surf_vcopy
	xorl	%eax, %eax
	jmp	.Lor_out
.Lor_no:
	movl	$1, %eax
.Lor_out:
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	surf_or, .-surf_or

	.globl	surf_is_ctor
	.type	surf_is_ctor, @function
	.globl	surf_is_ctor
surf_is_ctor:
	pushq	%rdi
	leaq	.Lsurf_some(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lic1
	movq	(%rsp), %rdi
	leaq	.Lsurf_ok(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lic1
	movq	(%rsp), %rdi
	leaq	.Lsurf_err(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lic1
	movq	(%rsp), %rdi
	leaq	.Lsurf_none(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lic1
	movq	(%rsp), %rdi
	call	surf_variant
	testq	%rax, %rax
	je	.Lic0
.Lic1:
	movl	$1, %eax
	addq	$8, %rsp
	ret
.Lic0:
	xorl	%eax, %eax
	addq	$8, %rsp
	ret
	.size	surf_is_ctor, .-surf_is_ctor

	.type	surf_arg, @function
surf_arg:
	/* edi=index rsi=dest ; uses caller r13 args */
	movslq	%edi, %rax
	movq	(%r13,%rax,8), %rsi
	movq	%rsi, %rax
	movq	%rdx, %rdi
	movq	%rax, %rsi
	jmp	val_of
	.size	surf_arg, .-surf_arg

	.globl	surf_host_call
	.type	surf_host_call, @function
surf_host_call:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r15
	movq	%rsi, %r14
	movq	%rdx, %r13
	movl	%ecx, %r12d
	movq	%r14, %rdi
	leaq	.Lsurf_len(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lh_len
	movq	%r14, %rdi
	leaq	.Lsurf_lset(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lh_set
	movq	%r14, %rdi
	leaq	.Lsurf_lpop(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lh_pop
	movq	%r14, %rdi
	leaq	.Lsurf_lslice(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lh_sl
	movq	%r14, %rdi
	leaq	.Lsurf_sf(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lh_sf
	movq	%r14, %rdi
	leaq	.Lsurf_intn(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lh_int
	movq	%r14, %rdi
	leaq	.Lsurf_iok(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lh_iok
	movq	%r14, %rdi
	leaq	.Lsurf_iw(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lh_iw
	movq	%r14, %rdi
	leaq	.Lsurf_ip(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lh_ip
	call	surf_std_call
	jmp	.Lh_ret
.Lh_len:
	cmpl	$1, %r12d
	jne	.Lh_miss
	xorl	%edi, %edi
	subq	$48, %rsp
	leaq	(%rsp), %rsi
	movq	%rsi, %rdx
	call	surf_arg
	movl	(%rsp), %eax
	cmpl	$4, %eax
	je	.Lh_ll
	cmpl	$12, %eax
	je	.Lh_ll
	cmpl	$2, %eax
	je	.Lh_ls
	cmpl	$6, %eax
	jne	1f
	leaq	sp_bytes(%rip), %rax
	cmpq	%rax, 16(%rsp)
	jne	1f
	movq	24(%rsp), %rax
	movl	8(%rax), %edi
	addq	$48, %rsp
	jmp	.Lh_by
1:
	addq	$48, %rsp
	jmp	.Lh_miss
.Lh_ll:
	movl	32(%rsp), %edi
	addq	$48, %rsp
.Lh_by:	movl	$1, (%r15)
	movslq	%edi, %rdi
	movq	%rdi, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_ls:
	movq	16(%rsp), %rdi
	call	strlen@PLT
	addq	$48, %rsp
	movl	$1, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_set:
	cmpl	$3, %r12d
	jne	.Lh_miss
	subq	$144, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	movl	$2, %edi
	leaq	96(%rsp), %rdx
	call	surf_arg
	cmpl	$4, (%rsp)
	jne	.Lh_setbad
	movslq	32(%rsp), %rsi
	movq	56(%rsp), %rdi
	cmpq	%rsi, %rdi			/* all of its 64 bits, and below 0 is outside too */
	jae	set_out
	movl	%esi, %ebx
	movslq	%ebx, %rdi
	imulq	$40, %rdi, %rdi
	call	al_aalloc
	movq	%rax, %r14
	movq	24(%rsp), %rsi
	xorl	%ecx, %ecx
.Lh_sc:
	cmpl	%ebx, %ecx
	jge	.Lh_sd
	movslq	%ecx, %rax
	imulq	$40, %rax, %rax
	leaq	(%r14,%rax), %rdi
	leaq	(%rsi,%rax), %rax
	pushq	%rsi
	pushq	%rcx
	movq	%rax, %rsi
	call	surf_vcopy
	popq	%rcx
	popq	%rsi
	addl	$1, %ecx
	jmp	.Lh_sc
.Lh_sd:
	imulq	$40, 56(%rsp), %rax
	leaq	(%r14,%rax), %rdi
	leaq	96(%rsp), %rsi
	call	surf_vcopy
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%r14, 24(%r15)
	movl	%ebx, 32(%r15)
	addq	$144, %rsp
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_setbad:
	addq	$144, %rsp
	jmp	.Lh_miss
.Lh_pop:
	cmpl	$1, %r12d
	jne	.Lh_miss
	subq	$48, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	cmpl	$4, (%rsp)
	jne	.Lh_popbad
	movl	32(%rsp), %ebx
	testl	%ebx, %ebx
	jle	.Lh_p0
	subl	$1, %ebx
.Lh_p0:
	movslq	%ebx, %rdi
	imulq	$40, %rdi, %rdi
	testq	%rdi, %rdi
	jne	.Lh_pa
	movl	$8, %edi
.Lh_pa:
	call	al_aalloc
	movq	%rax, %r14
	movq	24(%rsp), %rsi
	xorl	%ecx, %ecx
.Lh_pc:
	cmpl	%ebx, %ecx
	jge	.Lh_pd
	movslq	%ecx, %rax
	imulq	$40, %rax, %rax
	leaq	(%r14,%rax), %rdi
	pushq	%rsi
	pushq	%rcx
	leaq	(%rsi,%rax), %rsi
	call	surf_vcopy
	popq	%rcx
	popq	%rsi
	addl	$1, %ecx
	jmp	.Lh_pc
.Lh_pd:
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%r14, 24(%r15)
	movl	%ebx, 32(%r15)
	addq	$48, %rsp
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_popbad:
	addq	$48, %rsp
	jmp	.Lh_miss
.Lh_sl:
	cmpl	$3, %r12d
	jne	.Lh_miss
	subq	$144, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	movl	$2, %edi
	leaq	96(%rsp), %rdx
	call	surf_arg
	cmpl	$4, (%rsp)
	jne	.Lh_slbad
	movl	32(%rsp), %r8d
	movl	56(%rsp), %eax
	movl	104(%rsp), %ecx
	testl	%eax, %eax
	jns	.Lh_s1
	xorl	%eax, %eax
.Lh_s1:
	cmpl	%r8d, %eax
	jle	.Lh_s2
	movl	%r8d, %eax
.Lh_s2:
	testl	%ecx, %ecx
	jns	.Lh_s3
	xorl	%ecx, %ecx
.Lh_s3:
	cmpl	%r8d, %ecx
	jle	.Lh_s4
	movl	%r8d, %ecx
.Lh_s4:
	cmpl	%eax, %ecx
	jge	.Lh_s5
	movl	%eax, %ecx
.Lh_s5:
	movl	%ecx, %ebx
	subl	%eax, %ebx
	movl	%eax, 128(%rsp)
	movslq	%ebx, %rdi
	imulq	$40, %rdi, %rdi
	testq	%rdi, %rdi
	jne	.Lh_sa
	movl	$8, %edi
.Lh_sa:
	call	al_aalloc
	movq	%rax, %r14
	xorl	%ecx, %ecx
.Lh_slc:
	cmpl	%ebx, %ecx
	jge	.Lh_sld
	movl	128(%rsp), %eax
	addl	%ecx, %eax
	movslq	%eax, %rax
	imulq	$40, %rax, %rax
	movq	24(%rsp), %rsi
	leaq	(%rsi,%rax), %rsi
	movslq	%ecx, %rax
	imulq	$40, %rax, %rax
	leaq	(%r14,%rax), %rdi
	pushq	%rcx
	call	surf_vcopy
	popq	%rcx
	addl	$1, %ecx
	jmp	.Lh_slc
.Lh_sld:
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%r14, 24(%r15)
	movl	%ebx, 32(%r15)
	addq	$144, %rsp
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_slbad:
	addq	$144, %rsp
	jmp	.Lh_miss
.Lh_sf:
	cmpl	$1, %r12d
	jne	.Lh_miss
	subq	$48, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	cmpl	$5, (%rsp)
	jne	.Lh_sfbad
	movsd	8(%rsp), %xmm0
	addq	$48, %rsp
	movl	$64, %edi
	call	al_aalloc
	movq	%rax, %rdi
	movl	$64, %esi
	subq	$16, %rsp
	movq	%rdi, (%rsp)
	call	flt_put
	movq	(%rsp), %rdi
	addq	$16, %rsp
	call	al_astr
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_sfbad:
	addq	$48, %rsp
	jmp	.Lh_miss
.Lh_int:
	cmpl	$5, %r12d
	jne	.Lh_miss
	subq	$240, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	movl	$2, %edi
	leaq	96(%rsp), %rdx
	call	surf_arg
	movl	$3, %edi
	leaq	144(%rsp), %rdx
	call	surf_arg
	movl	$4, %edi
	leaq	192(%rsp), %rdx
	call	surf_arg
	movl	$240, %edi
	call	al_aalloc
	movq	%rax, %rbx
	leaq	.Lsurf_fk(%rip), %rax
	movq	%rax, (%rbx)
	movdqu	(%rsp), %xmm0
	movups	%xmm0, 8(%rbx)
	movdqu	16(%rsp), %xmm0
	movups	%xmm0, 24(%rbx)
	movq	32(%rsp), %rax
	movq	%rax, 40(%rbx)
	leaq	.Lsurf_fc(%rip), %rax
	movq	%rax, 48(%rbx)
	movdqu	48(%rsp), %xmm0
	movups	%xmm0, 56(%rbx)
	movdqu	64(%rsp), %xmm0
	movups	%xmm0, 72(%rbx)
	movq	80(%rsp), %rax
	movq	%rax, 88(%rbx)
	leaq	.Lsurf_fr(%rip), %rax
	movq	%rax, 96(%rbx)
	movdqu	96(%rsp), %xmm0
	movups	%xmm0, 104(%rbx)
	movdqu	112(%rsp), %xmm0
	movups	%xmm0, 120(%rbx)
	movq	128(%rsp), %rax
	movq	%rax, 136(%rbx)
	leaq	.Lsurf_fb(%rip), %rax
	movq	%rax, 144(%rbx)
	movdqu	144(%rsp), %xmm0
	movups	%xmm0, 152(%rbx)
	movdqu	160(%rsp), %xmm0
	movups	%xmm0, 168(%rbx)
	movq	176(%rsp), %rax
	movq	%rax, 184(%rbx)
	leaq	.Lsurf_ff(%rip), %rax
	movq	%rax, 192(%rbx)
	movdqu	192(%rsp), %xmm0
	movups	%xmm0, 200(%rbx)
	movdqu	208(%rsp), %xmm0
	movups	%xmm0, 216(%rbx)
	movq	224(%rsp), %rax
	movq	%rax, 232(%rbx)
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	.Lsurf_intent(%rip), %rax
	movq	%rax, 16(%r15)
	movq	%rbx, 24(%r15)
	movl	$5, 32(%r15)
	addq	$240, %rsp
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_iok:
	cmpl	$1, %r12d
	jne	.Lh_miss
	subq	$48, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	xorl	%ebx, %ebx
	cmpl	$6, (%rsp)
	jne	.Lh_iokd
	movq	24(%rsp), %rax
	/* conf field index 1 */
	cmpl	$5, 56(%rax)
	je	.Lh_cf
	cmpl	$1, 56(%rax)
	jne	.Lh_iokd
	cvtsi2sdq	64(%rax), %xmm0
	jmp	.Lh_cfc
.Lh_cf:
	movsd	64(%rax), %xmm0
.Lh_cfc:
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jb	.Lh_iokd
	movsd	.Lsurf_one(%rip), %xmm1
	ucomisd	%xmm1, %xmm0
	ja	.Lh_iokd
	movq	24(%rax), %rdi
	testq	%rdi, %rdi
	je	.Lh_iokd
	cmpb	$0, (%rdi)
	je	.Lh_iokd
	movl	$1, %ebx
.Lh_iokd:
	addq	$48, %rsp
	movl	$3, (%r15)
	movslq	%ebx, %rbx
	movq	%rbx, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_iw:
	cmpl	$1, %r12d
	jne	.Lh_miss
	subq	$48, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	cmpl	$6, (%rsp)
	jne	.Lh_iwbad
	movq	24(%rsp), %rbx
	movl	$256, %edi
	call	al_aalloc
	movq	%rax, 40(%rsp)
	movq	%rax, %rdi
	movq	24(%rbx), %rcx
	movsd	64(%rbx), %xmm0
	cmpl	$5, 56(%rbx)
	je	.Lh_iwf
	cvtsi2sdq	64(%rbx), %xmm0
.Lh_iwf:
	movq	120(%rbx), %r8
	movq	168(%rbx), %r9
	movq	208(%rbx), %rax
	movl	$256, %esi
	leaq	.Lsurf_wfmt(%rip), %rdx
	subq	$16, %rsp
	movq	%rax, 0(%rsp)
	movl	$1, %eax
	call	al_snprintf
	addq	$16, %rsp
	movq	40(%rsp), %rdi
	call	al_astr
	addq	$48, %rsp
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_iwbad:
	addq	$48, %rsp
	jmp	.Lh_miss
.Lh_ip:
	cmpl	$1, %r12d
	jne	.Lh_miss
	subq	$48, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	cmpl	$2, (%rsp)
	jne	.Lh_ipbad
	movq	16(%rsp), %rdi
	call	al_astr
	movq	%rax, %rbx
	/* kind */
	movq	%rbx, %rdi
	movl	$124, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.Lh_ipbad
	movb	$0, (%rax)
	leaq	1(%rax), %r12
	movq	%r12, %rdi
	movl	$124, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.Lh_ipbad
	movb	$0, (%rax)
	leaq	1(%rax), %r14
	movq	%r14, %rdi
	movl	$124, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.Lh_ipbad
	movb	$0, (%rax)
	leaq	1(%rax), %r8
	movq	%r8, 8(%rsp)
	movq	%r8, %rdi
	movl	$124, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.Lh_ipbad
	movb	$0, (%rax)
	leaq	1(%rax), %rdi
	call	atoi@PLT
	movl	%eax, 16(%rsp)
	movq	%r12, %rdi
	call	surf_atof
	movsd	%xmm0, 24(%rsp)
	movl	$240, %edi
	call	al_aalloc
	movq	%rax, %r9
	leaq	.Lsurf_fk(%rip), %rax
	movq	%rax, (%r9)
	movl	$2, 8(%r9)
	movq	%rbx, 24(%r9)
	leaq	.Lsurf_fc(%rip), %rax
	movq	%rax, 48(%r9)
	movl	$5, 56(%r9)
	movsd	24(%rsp), %xmm0
	movsd	%xmm0, 64(%r9)
	leaq	.Lsurf_fr(%rip), %rax
	movq	%rax, 96(%r9)
	movl	$2, 104(%r9)
	movq	%r14, 120(%r9)
	leaq	.Lsurf_fb(%rip), %rax
	movq	%rax, 144(%r9)
	movl	$2, 152(%r9)
	movq	8(%rsp), %rax
	movq	%rax, 168(%r9)
	leaq	.Lsurf_ff(%rip), %rax
	movq	%rax, 192(%r9)
	movl	$1, 200(%r9)
	movslq	16(%rsp), %rax
	movq	%rax, 208(%r9)
	addq	$48, %rsp
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	.Lsurf_intent(%rip), %rax
	movq	%rax, 16(%r15)
	movq	%r9, 24(%r15)
	movl	$5, 32(%r15)
	movl	$1, %eax
	jmp	.Lh_ret
.Lh_ipbad:
	addq	$48, %rsp
	jmp	.Lh_miss
.Lh_miss:
	xorl	%eax, %eax
.Lh_ret:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_host_call, .-surf_host_call

	.type	surf_vzero, @function
surf_vzero:
	movl	$0, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$0, 32(%rdi)
	ret
	.size	surf_vzero, .-surf_vzero

	.type	surf_mklist, @function
surf_mklist:
	/* rdi=out rsi=Val* edx=n */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	%edx, %r13d
	movslq	%r13d, %rdi
	imulq	$40, %rdi, %rdi
	testq	%rdi, %rdi
	jne	.Lml_a
	movl	$8, %edi
.Lml_a:
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r12, %rsi
	movslq	%r13d, %rdx
	imulq	$40, %rdx, %rdx
	testq	%rdx, %rdx
	je	.Lml_z
	call	memcpy@PLT
.Lml_z:
	movl	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%rax, 24(%rbx)
	movl	%r13d, 32(%rbx)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_mklist, .-surf_mklist

	.type	surf_some, @function
	.globl	surf_some, surf_none
surf_some:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_some_body
	ret
surf_some_body:
	/* rdi=out rsi=Val* payload */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$40, %edi
	call	al_aalloc
	movq	%r12, %rsi
	movq	%rax, %rdi
	pushq	%rax
	call	surf_vcopy
	popq	%rax
	movl	$8, (%rbx)
	movq	$0, 8(%rbx)
	leaq	.Lsurf_some(%rip), %rcx
	movq	%rcx, 16(%rbx)
	movq	%rax, 24(%rbx)
	movl	$1, 32(%rbx)
	popq	%r12
	popq	%rbx
	ret
	.size	surf_some, .-surf_some

	.type	surf_none, @function
surf_none:
	movl	$8, (%rdi)
	movq	$0, 8(%rdi)
	leaq	.Lsurf_none(%rip), %rax
	movq	%rax, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$0, 32(%rdi)
	ret
	.size	surf_none, .-surf_none

/* rdi=out rsi=name rdx=args ecx=nargs. uses r13/r12/r15 already set by host. eax hit. */
	.globl	surf_std_call
	.type	surf_std_call, @function
surf_std_call:
	pushq	%rbx
	movq	%r14, %rdi
	leaq	.Lsurf_lm(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lfmt_map
	movq	%r14, %rdi
	leaq	.Lsurf_lf(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lst_flt
	movq	%r14, %rdi
	leaq	.Lsurf_mn(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lst_mn
	movq	%r14, %rdi
	leaq	.Lsurf_ms(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lst_ms
	movq	%r14, %rdi
	leaq	.Lsurf_mg(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lst_mg
	movq	%r14, %rdi
	leaq	.Lsurf_jp(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lst_jp
	movq	%r14, %rdi
	leaq	.Lsurf_js(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lst_js
	movq	%r14, %rdi
	leaq	.Lsurf_sfmt(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lst_sfmt
	xorl	%eax, %eax
	popq	%rbx
	ret
.Lfmt_map:
	cmpl	$2, %r12d
	jne	.Lst0
	subq	$136, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	cmpl	$4, (%rsp)
	jne	.Lst_bad
	movl	32(%rsp), %ebx
	movslq	%ebx, %rdi
	imulq	$40, %rdi, %rdi
	testq	%rdi, %rdi
	jne	.Lst_ma
	movl	$8, %edi
.Lst_ma:
	call	al_aalloc
	movq	%rax, 96(%rsp)
	xorl	%r12d, %r12d
.Lst_mi:
	cmpl	%ebx, %r12d
	jge	.Lst_md
	movslq	%r12d, %rax
	imulq	$40, %rax, %rax
	movq	24(%rsp), %rsi
	leaq	(%rsi,%rax), %rsi
	leaq	48(%rsp), %rdi
	/* call fn with one val: build temp val already in list slot */
	movq	96(%rsp), %rdi
	movslq	%r12d, %rcx
	imulq	$40, %rcx, %rcx
	addq	%rcx, %rdi
	leaq	48(%rsp), %rsi
	movq	24(%rsp), %rdx
	movslq	%r12d, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %rdx
	movl	$1, %ecx
	call	nat_callv
	addl	$1, %r12d
	jmp	.Lst_mi
.Lst_md:
	movq	%r15, %rdi
	movq	96(%rsp), %rsi
	movl	%ebx, %edx
	call	surf_mklist
	addq	$136, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_flt:
	cmpl	$2, %r12d
	jne	.Lst0
	subq	$168, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	cmpl	$4, (%rsp)
	jne	.Lst_fbad
	movl	32(%rsp), %ebx
	movslq	%ebx, %rdi
	imulq	$40, %rdi, %rdi
	testq	%rdi, %rdi
	jne	.Lst_fa
	movl	$8, %edi
.Lst_fa:
	call	al_aalloc
	movq	%rax, 144(%rsp)
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
.Lst_fi:
	cmpl	%ebx, %r12d
	jge	.Lst_fd
	movq	24(%rsp), %rdx
	movslq	%r12d, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %rdx
	movq	%rdx, 152(%rsp)
	leaq	96(%rsp), %rdi
	leaq	48(%rsp), %rsi
	movl	$1, %ecx
	call	nat_callv
	cmpl	$3, 96(%rsp)
	jne	.Lst_fk
	cmpq	$0, 104(%rsp)
	je	.Lst_fk
	movq	144(%rsp), %rdi
	movslq	%r13d, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %rdi
	movq	152(%rsp), %rsi
	call	surf_vcopy
	addl	$1, %r13d
.Lst_fk:
	addl	$1, %r12d
	jmp	.Lst_fi
.Lst_fd:
	movq	%r15, %rdi
	movq	144(%rsp), %rsi
	movl	%r13d, %edx
	call	surf_mklist
	addq	$168, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_fbad:
	addq	$168, %rsp
	jmp	.Lst0
.Lst_mn:
	movl	$12, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_ms:
	cmpl	$3, %r12d
	jne	.Lst0
	subq	$152, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	movl	$2, %edi
	leaq	96(%rsp), %rdx
	call	surf_arg
	movl	$0, 132(%rsp)			/* after the args: it overlaps the padding of the third */
	cmpl	$12, (%rsp)
	jne	.Lst_bad2
	cmpl	$2, 48(%rsp)
	jne	.Lst_bad2
	movq	%r15, %rdi			/* words.S */
	movq	%rsp, %rsi
	leaq	48(%rsp), %rdx
	leaq	96(%rsp), %rcx
	call	nat_mapset
	addq	$152, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_mg:
	cmpl	$2, %r12d
	jne	.Lst0
	pushq	%r14
	pushq	%r14
	call	h_map_get			/* json.S: of a map, a record and JSON */
	popq	%r14
	popq	%r14
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_jp:
	cmpl	$1, %r12d
	jne	.Lst0
	subq	$48, %rsp
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	surf_arg
	cmpl	$2, (%rsp)
	jne	.Lst_bad1
	movq	16(%rsp), %rdi
	call	surf_json
	movdqu	(%rax), %xmm0
	movups	%xmm0, (%r15)
	movdqu	16(%rax), %xmm0
	movups	%xmm0, 16(%r15)
	movq	32(%rax), %rcx
	movq	%rcx, 32(%r15)
	addq	$48, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_js:
	cmpl	$1, %r12d
	jne	.Lst0
	subq	$48, %rsp
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	surf_arg
	movq	%rsp, %rdi
	call	surf_jstr
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$48, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_sfmt:
	/* str_format(fmt, arg) — replace "{0}" once */
	cmpl	$2, %r12d
	jne	.Lst0
	subq	$160, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	cmpl	$2, (%rsp)
	jne	.Lst_sfmt_bad
	/* arg → cstr in 112(%rsp) */
	cmpl	$2, 48(%rsp)
	je	.Lst_sfmt_s
	cmpl	$1, 48(%rsp)
	jne	.Lst_sfmt_bad
	leaq	112(%rsp), %rdi
	movl	$47, %esi
	leaq	.Lsurf_lld(%rip), %rdx
	movq	56(%rsp), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	leaq	112(%rsp), %rax
	movq	%rax, 104(%rsp)
	jmp	.Lst_sfmt_go
.Lst_sfmt_s:
	movq	64(%rsp), %rax
	movq	%rax, 104(%rsp)
.Lst_sfmt_go:
	movq	16(%rsp), %rbx			/* fmt */
	movq	104(%rsp), %r12			/* arg cstr */
	movq	%rbx, %rdi
	call	strlen@PLT
	movq	%rax, %r13
	movq	%r12, %rdi
	call	strlen@PLT
	addq	%r13, %rax
	addq	$8, %rax
	movq	%rax, %rdi
	call	al_aalloc
	movq	%rax, %r13
	movq	%rax, %rdi
.Lst_sfmt_c:
	movzbl	(%rbx), %eax
	testb	%al, %al
	jz	.Lst_sfmt_done
	cmpb	$123, %al
	jne	.Lst_sfmt_ch
	cmpb	$48, 1(%rbx)
	jne	.Lst_sfmt_ch
	cmpb	$125, 2(%rbx)
	jne	.Lst_sfmt_ch
	movq	%r12, %rsi
1:	movzbl	(%rsi), %eax
	testb	%al, %al
	jz	2f
	movb	%al, (%rdi)
	incq	%rdi
	incq	%rsi
	jmp	1b
2:	addq	$3, %rbx
3:	movzbl	(%rbx), %eax
	movb	%al, (%rdi)
	testb	%al, %al
	jz	.Lst_sfmt_ret
	incq	%rdi
	incq	%rbx
	jmp	3b
.Lst_sfmt_ch:
	movb	%al, (%rdi)
	incq	%rdi
	incq	%rbx
	jmp	.Lst_sfmt_c
.Lst_sfmt_done:
	movb	$0, (%rdi)
.Lst_sfmt_ret:
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%r13, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$160, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_sfmt_bad:
	addq	$160, %rsp
	jmp	.Lst0
.Lst_bad:
	addq	$136, %rsp
	jmp	.Lst0
.Lst_bad2:
	addq	$152, %rsp
	jmp	.Lst0
.Lst_badg:
	addq	$104, %rsp
	jmp	.Lst0
.Lst_bad1:
	addq	$48, %rsp
.Lst0:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	surf_std_call, .-surf_std_call

/* surf_json: json.S */

/* surf_jstr: json.S */

/* F-SAFE-02/03/04 — Lyn seal law (not full Rust borrow):
 *  E570 double-assign same local (single-writer)
 *  E571 use-after-move (y:=x transfers; x dead)
 *  E572 loan alias / transfer-while-loaned (second loan(x), or y:=x while loaned)
 * rdi = fn* (stmts@80, n@88). Exits on violation.
 */
	.globl	safe_own_scan
	.type	safe_own_scan, @function
safe_own_scan:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$1040, %rsp
	movl	$0, 1024(%rsp)
	movl	$0, 1028(%rsp)
	leaq	512(%rsp), %rax
	movq	%rax, so_moved_ptr(%rip)
	movl	$0, so_moved_n(%rip)
	leaq	768(%rsp), %rax
	movq	%rax, so_loaned_ptr(%rip)
	movl	$0, so_loaned_n(%rip)
	movq	80(%rdi), %rbx
	movl	88(%rdi), %r12d
	testq	%rbx, %rbx
	je	.Lso_ok
	xorl	%r13d, %r13d
.Lso_st:
	cmpl	%r12d, %r13d
	jge	.Lso_ok
	movslq	%r13d, %rax
	salq	$7, %rax
	leaq	(%rbx,%rax), %r14
	movl	(%r14), %eax
	cmpl	$1, %eax
	je	.Lso_as
	cmpl	$2, %eax
	je	.Lso_as
	cmpl	$0, %eax
	je	.Lso_ex
	cmpl	$3, %eax
	je	.Lso_ex
	jmp	.Lso_n
.Lso_ex:
	movq	16(%r14), %rdi
	call	safe_own_use
	jmp	.Lso_n
.Lso_as:
	movq	8(%r14), %r15
	movl	1024(%rsp), %ecx
	xorl	%edx, %edx
.Lso_af:
	cmpl	%ecx, %edx
	jge	.Lso_aok
	movslq	%edx, %rax
	movq	(%rsp,%rax,8), %rsi
	movq	%r15, %rdi
	pushq	%rcx
	pushq	%rdx
	call	qcmp
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	je	.Lso_e570
	incl	%edx
	jmp	.Lso_af
.Lso_aok:
	cmpl	$63, %ecx
	jg	.Lso_n
	movslq	%ecx, %rax
	movq	%r15, (%rsp,%rax,8)
	incl	1024(%rsp)
	movq	16(%r14), %rax
	testq	%rax, %rax
	je	.Lso_n
	/* loan(x): call kind 3, name@24, nargs@40, args@32 — no move */
	cmpl	$3, (%rax)
	jne	.Lso_asid
	cmpl	$1, 40(%rax)
	jne	.Lso_ur
	movq	24(%rax), %rdi
	testq	%rdi, %rdi
	je	.Lso_ur
	leaq	.Lso_loan(%rip), %rsi
	pushq	%rax
	call	qcmp
	popq	%rdx
	testl	%eax, %eax
	jne	.Lso_ur
	movq	32(%rdx), %rax
	testq	%rax, %rax
	je	.Lso_n
	movq	(%rax), %rdi
	testq	%rdi, %rdi
	je	.Lso_n
	cmpl	$2, (%rdi)
	jne	.Lso_ur
	/* E571 if moved; E572 if already loaned; else mark loaned */
	pushq	%rdi
	call	safe_own_use
	popq	%rdi
	movq	16(%rdi), %r8
	movl	so_loaned_n(%rip), %ecx
	xorl	%edx, %edx
	movq	so_loaned_ptr(%rip), %r9
.Lso_ldup:
	cmpl	%ecx, %edx
	jge	.Lso_lnew
	movslq	%edx, %rax
	movq	(%r9,%rax,8), %rsi
	movq	%r8, %rdi
	pushq	%rcx
	pushq	%rdx
	pushq	%r8
	pushq	%r9
	call	qcmp
	popq	%r9
	popq	%r8
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	je	.Lso_e572
	incl	%edx
	jmp	.Lso_ldup
.Lso_lnew:
	cmpl	$31, %ecx
	jg	.Lso_n
	movslq	%ecx, %rdx
	movq	%r8, (%r9,%rdx,8)
	incl	%ecx
	movl	%ecx, so_loaned_n(%rip)
	jmp	.Lso_n
.Lso_asid:
	cmpl	$2, (%rax)
	jne	.Lso_ur
	/* rhs ident: E571 if moved; E572 if loaned; else transfer */
	movq	%rax, %rdi
	call	safe_own_use
	movq	16(%r14), %rax
	movq	16(%rax), %r8
	movl	so_loaned_n(%rip), %ecx
	xorl	%edx, %edx
	movq	so_loaned_ptr(%rip), %r9
.Lso_tmv:
	cmpl	%ecx, %edx
	jge	.Lso_xfer
	movslq	%edx, %rax
	movq	(%r9,%rax,8), %rsi
	movq	%r8, %rdi
	pushq	%rcx
	pushq	%rdx
	pushq	%r8
	pushq	%r9
	call	qcmp
	popq	%r9
	popq	%r8
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	je	.Lso_e572
	incl	%edx
	jmp	.Lso_tmv
.Lso_xfer:
	movl	so_moved_n(%rip), %ecx
	cmpl	$31, %ecx
	jg	.Lso_n
	movq	so_moved_ptr(%rip), %rax
	movslq	%ecx, %rdx
	movq	%r8, (%rax,%rdx,8)
	incl	%ecx
	movl	%ecx, so_moved_n(%rip)
	jmp	.Lso_n
.Lso_ur:
	movq	16(%r14), %rdi
	call	safe_own_use
.Lso_n:
	incl	%r13d
	jmp	.Lso_st
.Lso_ok:
	addq	$1040, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lso_e570:
	movq	stderr(%rip), %rdi
	leaq	.Lso_e570s(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %edi
	call	exit@PLT
.Lso_e572:
	movq	stderr(%rip), %rdi
	leaq	.Lso_e572s(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %edi
	call	exit@PLT
	.size	safe_own_scan, .-safe_own_scan

	.bss
	.align 8
so_moved_ptr:
	.quad	0
so_moved_n:
	.long	0
	.align 8
so_loaned_ptr:
	.quad	0
so_loaned_n:
	.long	0
	.text
	.type	safe_own_use, @function
safe_own_use:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	je	.Lsu0
	movl	(%rbx), %eax
	cmpl	$2, %eax
	je	.Lsu_id
	cmpl	$4, %eax
	je	.Lsu_bin
	cmpl	$5, %eax
	je	.Lsu_bin
	cmpl	$3, %eax
	je	.Lsu_ap
	cmpl	$13, %eax
	je	.Lsu_ap
	jmp	.Lsu0
.Lsu_bin:
	movq	48(%rbx), %rdi
	call	safe_own_use
	movq	56(%rbx), %rdi
	call	safe_own_use
	jmp	.Lsu0
.Lsu_ap:
	/* call/apply: args ptr @32, nargs @40 */
	movl	40(%rbx), %r12d
	movq	32(%rbx), %r13
	xorl	%r8d, %r8d
.Lsu_ap_i:
	cmpl	%r12d, %r8d
	jge	.Lsu0
	movslq	%r8d, %rax
	movq	(%r13,%rax,8), %rdi
	pushq	%r8
	call	safe_own_use
	popq	%r8
	incl	%r8d
	jmp	.Lsu_ap_i
.Lsu_id:
	movq	16(%rbx), %r12
	movq	so_moved_ptr(%rip), %r13
	movl	so_moved_n(%rip), %ecx
	xorl	%ebx, %ebx
.Lsu_lp:
	cmpl	%ecx, %ebx
	jge	.Lsu0
	movslq	%ebx, %rax
	movq	(%r13,%rax,8), %rsi
	movq	%r12, %rdi
	pushq	%rcx
	call	qcmp
	popq	%rcx
	testl	%eax, %eax
	je	.Lsu_e571
	incl	%ebx
	jmp	.Lsu_lp
.Lsu0:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lsu_e571:
	movq	stderr(%rip), %rdi
	leaq	.Lso_e571s(%rip), %rsi
	xorl	%eax, %eax
	call	al_fprintf
	movl	$1, %edi
	call	exit@PLT
	.size	safe_own_use, .-safe_own_use

	.section	.rodata
.Lso_e570s:
	.string	"lyn: E570: double-assign (Lyn single-writer seal)\n"
.Lso_e571s:
	.string	"lyn: E571: use-after-move (Lyn transfer seal)\n"
.Lso_e572s:
	.string	"lyn: E572: loan alias / transfer-while-loaned (Lyn loan seal)\n"
.Lso_loan:
	.string	"loan"
	.text

	.globl	surf_ad
	.type	surf_ad, @function
surf_ad:
	pushq	%rbx
	movq	%rsi, %rbx
	movq	%rbx, %rdi
	leaq	.Lsurf_grad(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lad_g
	movq	%rbx, %rdi
	leaq	.Lsurf_jvp(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lad_j
	movq	%rbx, %rdi
	leaq	.Lsurf_grad_rev(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lad_gr
	movq	%rbx, %rdi
	leaq	.Lsurf_vjp(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lad_vj
	popq	%rbx
	xorl	%eax, %eax
	ret
.Lad_g:
	cmpl	$2, %r12d
	jne	.Lad_no
	movl	$11, %edi
	call	surf_ad_run
	jmp	.Lad_yes
.Lad_j:
	cmpl	$3, %r12d
	jne	.Lad_no
	movl	$11, %edi
	call	surf_ad_run
	jmp	.Lad_yes
.Lad_gr:
	cmpl	$2, %r12d
	jne	.Lad_no
	movl	$13, %edi
	call	surf_ad_run
	jmp	.Lad_yes
.Lad_vj:
	cmpl	$3, %r12d
	jne	.Lad_no
	movl	$13, %edi
	call	surf_ad_run
	jmp	.Lad_yes
.Lad_no:
	popq	%rbx
	xorl	%eax, %eax
	ret
.Lad_yes:
	popq	%rbx
	movl	$1, %eax
	ret
	.size	surf_ad, .-surf_ad

/* ---- reverse-mode AD (F-ML-03): tape + VJP --------------------------------
 * Tape entry 32B: op(i32) pad(i32) p0(i32) p1(i32) primal(f64) adj(f64)
 * op: 0=const 1=input 2=add 3=sub 4=mul 5=div
 * Env type 12 = tape index (i64 @ +16). Distinct from dual type 11.
 */
	.type	surf_rev_push, @function
surf_rev_push:
	/* edi=op esi=p0 edx=p1 xmm0=primal → eax=idx */
	movl	rev_tape_n(%rip), %eax
	cmpl	$65536, %eax
	jge	.Lrp_ov
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	rev_tape(%rip), %r8
	movl	%edi, (%r8,%rcx)
	movl	$0, 4(%r8,%rcx)
	movl	%esi, 8(%r8,%rcx)
	movl	%edx, 12(%r8,%rcx)
	movsd	%xmm0, 16(%r8,%rcx)
	pxor	%xmm1, %xmm1
	movsd	%xmm1, 24(%r8,%rcx)
	leal	1(%eax), %ecx
	movl	%ecx, rev_tape_n(%rip)
	ret
.Lrp_ov:
	leaq	.Lsurf_adfull(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	surf_rev_push, .-surf_rev_push

/* rdi a number > eax its place on the tape, xmm0 what it is; -1 when it is none */
	.type	surf_tapeof, @function
surf_tapeof:
	call	surf_num
	testl	%eax, %eax
	je	1f
	movl	16(%rdi), %eax
	cmpl	$13, (%rdi)
	je	2f
	xorl	%edi, %edi			/* one that does not depend on x */
	movl	$-1, %esi
	movl	$-1, %edx
	jmp	surf_rev_push
1:	movl	$-1, %eax
2:	ret

/* grad f x, jvp f x v (edi 11) and grad_rev, vjp (edi 13): the function is called with an x that carries its derivative, or that remembers
 * what is done with it; all of it is the usual code. r15 where, r13 arguments, r12 how many */
	.type	surf_ad_run, @function
surf_ad_run:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r14
	subq	$176, %rsp			/* 0 f  48 x or v  96 what goes in  136 what comes out */
	andq	$-16, %rsp
	movl	%edi, %ebx
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	leaq	48(%rsp), %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lar_bad
	movsd	%xmm0, 104(%rsp)
	movsd	.Lsurf_one(%rip), %xmm1
	movsd	%xmm1, 112(%rsp)
	cmpl	$3, %r12d
	jne	1f
	movl	$2, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	leaq	48(%rsp), %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lar_bad
	movsd	%xmm0, 112(%rsp)
1:	movq	112(%rsp), %r14
	movl	%ebx, 96(%rsp)
	movq	$0, 120(%rsp)
	movl	$0, 128(%rsp)
	cmpl	$13, %ebx
	jne	2f
	movl	$0, rev_tape_n(%rip)
	movl	$1, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	movsd	104(%rsp), %xmm0
	call	surf_rev_push
	movq	$0, 112(%rsp)
2:	leaq	136(%rsp), %rdi
	leaq	(%rsp), %rsi
	leaq	96(%rsp), %rdx
	movl	$1, %ecx
	call	nat_callv
	leaq	136(%rsp), %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lar_bad
	movsd	%xmm0, 104(%rsp)
	pxor	%xmm1, %xmm1			/* what does not depend on x */
	cmpl	%ebx, 136(%rsp)
	jne	3f
	movsd	152(%rsp), %xmm1
	cmpl	$13, %ebx
	jne	3f
	movl	152(%rsp), %edi
	movq	%r14, %xmm0
	call	surf_rev_back
	movsd	24+rev_tape(%rip), %xmm1	/* x is the first */
3:	movl	$5, (%r15)
	movsd	%xmm1, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	cmpl	$11, %ebx
	jne	4f
	cmpl	$3, %r12d
	jne	4f
	movl	$5, (%rsp)			/* [f(x), its derivative in the direction v] */
	movq	104(%rsp), %rax
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
	movq	$0, 24(%rsp)
	movl	$0, 32(%rsp)
	leaq	40(%rsp), %rdi
	movq	%r15, %rsi
	call	surf_vcopy
	movq	%r15, %rdi
	movq	%rsp, %rsi
	movl	$2, %edx
	call	surf_mklist
4:	leaq	-16(%rbp), %rsp
	popq	%r14
	popq	%rbx
	popq	%rbp
	ret
.Lar_bad:
	leaq	.Lsurf_adbad(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	surf_ad_run, .-surf_ad_run
	.section .rodata
.Lsurf_adbad: .string "a derivative is of a function that takes a number and gives one, at a number"
.Lsurf_adfull: .string "a derivative by grad_rev or vjp of more than 65536 operations"
	.text

	.type	surf_rev_back, @function
surf_rev_back:
	/* edi=out_idx xmm0=seed */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movslq	%edi, %rax
	salq	$5, %rax
	leaq	rev_tape(%rip), %rbx
	movsd	%xmm0, 24(%rbx,%rax)
	movl	%edi, %r12d
.Lrb_loop:
	cmpl	$0, %r12d
	jl	.Lrb_done
	movslq	%r12d, %rax
	salq	$5, %rax
	leaq	(%rbx,%rax), %r13
	movsd	24(%r13), %xmm0
	/* skip ~0 */
	xorpd	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jp	.Lrb_next
	je	.Lrb_next
	movl	(%r13), %eax
	cmpl	$2, %eax
	je	.Lrb_add
	cmpl	$3, %eax
	je	.Lrb_sub
	cmpl	$4, %eax
	je	.Lrb_mul
	cmpl	$5, %eax
	je	.Lrb_div
	jmp	.Lrb_next
.Lrb_add:
	movl	8(%r13), %eax
	movl	12(%r13), %edx
	movsd	24(%r13), %xmm0
	call	surf_rev_accum
	movl	%edx, %eax
	movsd	24(%r13), %xmm0
	call	surf_rev_accum
	jmp	.Lrb_next
.Lrb_sub:
	movl	8(%r13), %eax
	movsd	24(%r13), %xmm0
	call	surf_rev_accum
	movl	12(%r13), %eax
	movsd	24(%r13), %xmm0
	xorpd	%xmm1, %xmm1
	subsd	%xmm0, %xmm1
	movsd	%xmm1, %xmm0
	call	surf_rev_accum
	jmp	.Lrb_next
.Lrb_mul:
	movl	8(%r13), %eax
	movl	12(%r13), %ecx
	movslq	%ecx, %rdx
	salq	$5, %rdx
	movsd	16(%rbx,%rdx), %xmm1
	mulsd	24(%r13), %xmm1
	movsd	%xmm1, %xmm0
	call	surf_rev_accum
	movl	12(%r13), %eax
	movl	8(%r13), %ecx
	movslq	%ecx, %rdx
	salq	$5, %rdx
	movsd	16(%rbx,%rdx), %xmm1
	mulsd	24(%r13), %xmm1
	movsd	%xmm1, %xmm0
	call	surf_rev_accum
	jmp	.Lrb_next
.Lrb_div:
	/* y=a/b; da += gy/b; db += gy*(-a/b^2) */
	movl	8(%r13), %eax
	movl	12(%r13), %ecx
	movslq	%ecx, %rdx
	salq	$5, %rdx
	movsd	16(%rbx,%rdx), %xmm2
	movsd	24(%r13), %xmm0
	divsd	%xmm2, %xmm0
	call	surf_rev_accum
	movl	12(%r13), %eax
	movl	8(%r13), %ecx
	movslq	%ecx, %rdx
	salq	$5, %rdx
	movsd	16(%rbx,%rdx), %xmm1
	/* -a/b^2 * gy */
	mulsd	%xmm2, %xmm2
	divsd	%xmm2, %xmm1
	xorpd	%xmm0, %xmm0
	subsd	%xmm1, %xmm0
	mulsd	24(%r13), %xmm0
	call	surf_rev_accum
.Lrb_next:
	subl	$1, %r12d
	jmp	.Lrb_loop
.Lrb_done:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_rev_back, .-surf_rev_back

	.type	surf_rev_accum, @function
surf_rev_accum:
	/* eax=idx xmm0=delta; rbx=tape base. no-op if idx<0 */
	testl	%eax, %eax
	js	.Lra0
	movslq	%eax, %rcx
	salq	$5, %rcx
	addsd	24(%rbx,%rcx), %xmm0
	movsd	%xmm0, 24(%rbx,%rcx)
.Lra0:
	ret
	.size	surf_rev_accum, .-surf_rev_accum

	.section	.rodata
.Lsurf_clos:
	.string	"\001c"
.Lsurf_rec:
	.string	"\001r"
.Lsurf_post:
	.string	"\001x"
.Lsurf_field:
	.string	"E305: a value of type %s has no field, nor method, `%s`"
.LCanon:
	.string	"?"
.Lsurf_lld:
	.string	"%lld"
	.align 8
.Lsurf_pat:
	.string	"\001R"
.Lsurf_plit:
	.string	"#%lld"
.Lsurf_ctor:
	.string	"\001C"
.Lsurf_some:
	.string	"Some"
.Lsurf_ok:
	.string	"Ok"
.Lsurf_err:
	.string	"Err"
.Lsurf_none:
	.string	"None"
.Lsurf_len:
	.string	"len"
.Lsurf_lset:
	.string	"list_set"
.Lsurf_lpop:
	.string	"list_pop"
.Lsurf_lslice:
	.string	"list_slice"
.Lsurf_sf:
	.string	"str_float"
.Lsurf_intn:
	.string	"intent"
.Lsurf_iok:
	.string	"intent_ok"
.Lsurf_iw:
	.string	"intent_wire"
.Lsurf_ip:
	.string	"intent_parse"
.Lsurf_intent:
	.string	"Intent"
.Lsurf_fk:
	.string	"kind"
.Lsurf_fc:
	.string	"confidence"
.Lsurf_fr:
	.string	"reply"
.Lsurf_fb:
	.string	"body"
.Lsurf_ff:
	.string	"fuel"
.Lsurf_lm:
	.string	"list_map"
.Lsurf_lf:
	.string	"list_filter"
.Lsurf_mn:
	.string	"map_new"
.Lsurf_ms:
	.string	"map_set"
.Lsurf_mg:
	.string	"map_get"
.Lsurf_jp:
	.string	"json_parse"
.Lsurf_js:
	.string	"json_stringify"
.Lsurf_sfmt:
	.string	"str_format"
.Lsurf_grad:
	.string	"grad"
.Lsurf_jvp:
	.string	"jvp"
.Lsurf_grad_rev:
	.string	"grad_rev"
.Lsurf_vjp:
	.string	"vjp"
.Lsurf_wfmt:
	.string	"%s|%g|%s|%s|%lld"
	.align 8
.Lsurf_one:
	.double 1.0

	.bss
	.align 32
rev_tape:
	.zero	131072
	.align 4
rev_tape_n:
	.long	0

	.text
/* ---- records and lists: what they have, and of which kind each expression is ---------------------------------------------------------------
 * Before the types of a function are looked at, rk_check goes over it for the records of the program and what is in lists and maps (E305 to E310, E314 to E318). A name has
 * one kind in all of the function: what every value that it is given has in common. So the order does not matter, and what nobody can
 * know at this time (json, a closure, a list of different things) is of no kind, and nothing is said of it: surf_method says it at run time.
 *
 * A kind: 0 no value seen yet   1 nobody knows   2 I  3 S  4 B  5 F  6 I and F, only for what is in a list like [1,x]   the others are places of rk_kinds, 16 bytes each, and equal ones are
 * the same place: what it is (1 one of those, 2 list, 3 map, 4 record, 5 enum, 6 a function, 7 Option, 8 Result), of what (the kind of what it has, or its number), the
 * same for the values of a map and for the Err of a Result, and how deep it is. 10 is a function whose types are known (#1253): a kind of 9 with what it gives and then
 * what it takes, and how many it takes; -1 is Fn alone, of nobody knows what. 11 is what a function that says >U gives, 12 is Bytes, 13 a box: 4 what is in it
 * What the program declares is kept while it is read, beside recs and fns, that others know by their size:
 *	rk_d	each parameter of a function and each field of a record: its type
 *	rk_fn	each function: where its parameters start in rk_d; the type of what it gives
 *	rk_rec	each record: where its fields start in rk_d, its module
 *	rk_enum	each enum: its module, file and line
 *	rk_pay	each case of each enum, one after another: the type of the first thing that it carries, how many
 *	rk_fnl	each function: file and line   rk_recl	each record: file and line
 *	rk_asc	each type that is written after a value, (e:T): the type, its module
 *	rk_mods	each file: its path, its module    rk_imps	each i/: the module where it is, the path
 * A type is 0, or 40 bytes: 0 its name, 0 for the T of f/id[T]  8 file and line, and its kind when it was asked  16 the first one inside of its [ ]  24 the one after it
 * 32 which one of [T,U] it is, from 1  36 whether it is one of those, or has one inside
 * The T of a call (#717): what its arguments say of it (rk_uni) goes to rk_bound, and rk_gives puts it in the type that the function gives. A record of r/Box[T] has
 * in the third place of its kind what its T are: a kind of 9, the first one, and the others, that are a kind of 9 too, or 0. Inside of f/id[T] nobody knows what T is
 */
	.set	DEEP, 20500			/* how much there may be inside of something else (surf_deep): 20000, and what is around it */
	.set	RKV, 512			/* names in a function; the others are of no kind */
	.set	RKH, 1024
	.set	RKK, 1024
	.set	RKS, 1024
	.set	NESTED, 1<<2|1<<3|1<<7|1<<8|1<<9|1<<13	/* the kinds that say of what they are */
	.set	OPENED, 1<<5|1<<7|1<<8		/* and those that a match opens */
	.pushsection .bss.zz,"aw",@nobits
	.balign	8
	.globl	rk_ty, rk_give, rk_fh, rk_ch, rk_fn, rk_d, rk_fnl, rk_rec, rk_pay, rk_asc, rk_asx, rk_hash, rk_in, rk_of, rk_isrec, mod_ours
rk_from:
rk_d:	.skip	24				/* 0 where  8 bytes used  16 bytes there are */
rk_fn:	.skip	24
rk_rec:	.skip	24
rk_enum: .skip	24
rk_fnl:	.skip	24
rk_recl: .skip	24
rk_asc:	.skip	24
rk_mods: .skip	24
rk_imps: .skip	24
rk_kinds: .skip	24
rk_pay:	.skip	24
rk_asx:	.skip	24				/* the expression of each one of rk_asc */
rk_vecs_end:
rk_asce: .skip	8
rk_ty:	.skip	8				/* the last type that parse_ty read */
rk_give: .skip	8				/* what this function gives */
rk_tp:	.skip	8				/* the piece of the text that rk_tree looks at */
rk_file: .skip	8				/* the path of the file that is read, and its number */
rk_filen: .skip	8
rk_as:	.skip	16				/* as a function, for die: module, name. Where a type is that is in none */
rk_at:	.skip	8				/* where this function, or record, starts in rk_d */
rk_ln:	.skip	8				/* file and line of its name */
rk_gen:	.skip	8				/* the piece of the text after its [T], 0 it has none */
rk_vn:	.skip	8*RKV				/* names of the function */
rk_vk:	.skip	4*RKV				/* and their kinds */
rk_vr:	.skip	RKV				/* 1 somebody asked for it */
rk_dk:	.skip	4*RKV				/* the kind that it was made with (:=, a parameter, of a loop), */
rk_dl:	.skip	4*RKV				/* and where */
rk_vc:	.skip	4
rk_new:	.skip	4				/* the kind of a name changed after somebody asked for it */
rk_say:	.skip	4				/* 1 all kinds are known: say what is wrong  0 they may be: only see if something is */
rk_seen: .skip	4				/* 1 something is wrong, when they were  2 a number has to be written as an F */
	.globl	rk_in_clos
rk_in_clos: .skip 4				/* in how many closures this expression is */
	.globl	rk_trying
rk_trying: .skip 4				/* 1 the body of a closure is looked at for one of its calls (rk_body) */
rk_left: .skip	4				/* how many times more the body of a closure is looked at for one call, in this function */
	.balign	8
rk_vh:	.skip	2*RKH				/* the names by their hash: their number and one more */
rk_kh:	.skip	8*RKK				/* rk_known by its hash */
rk_learnt: .skip	8
rk_asked: .skip	4				/* how many times rk_sig was called, -1 rk_sh is made */
rk_sh:	.skip	16*RKS				/* rk_sigs by the hash of the name: name, what it takes */
rk_fh:	.skip	1024				/* a bit for the hash of the name of each function */
rk_ch:	.skip	1024				/* and of each name of rk_core */
rk_lost: .skip	4				/* some statement gives a Result */
rk_arms: .skip	4
rk_work: .skip	4				/* how many tables of patterns may be looked at yet */
rk_deep: .skip	4				/* how many functions rk_never is in */
	.globl	rk_want
rk_want: .skip	4				/* the kind that this function says that it gives, 1 inside of a closure */
rk_txt:	.skip	512				/* two kinds, as they are said */
	.balign	8
rk_blgave: .skip 8				/* what the ^ of the closure that is looked at give, all together */
rk_gets: .skip	4				/* what a function of the language gives to the one that it calls */
rk_num:	.skip	4				/* it was refused because an I is not an F */
rk_full: .skip	4				/* names of records with their modules */
rk_pars: .skip	4				/* how many of the names are parameters */
rk_line: .skip	72				/* what a name is compared with, letter by letter (rk_far) */
	.balign	8
rk_tpos: .skip	8				/* rk_free: which one of [T,U] it was */
rk_tnow: .skip	4*8				/* what T and U are now, 0 nobody knows */
rk_bound: .skip	4*8				/* what the arguments of a call say that they are */
rk_uname: .skip	8				/* and what is called */
rk_jn:	.skip	8				/* json_read: how many records its type has, */
rk_jr:	.skip	4*256				/* which ones, */
rk_jp:	.skip	8				/* where what is said of them goes, */
rk_jbad: .skip	8				/* and the name of a type that it cannot read */
rk_jd:	.skip	65536
rk_jend:
	.balign	8
rk_to:
	.popsection
	.text

/* one more at the end of rdi: rsi, rdx */
	.type	rk_put, @function
rk_put:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	8(%rbx), %rax
	cmpq	16(%rbx), %rax
	jb	1f
	leaq	1024(%rax,%rax), %rsi
	movq	%rsi, 16(%rbx)
	movq	(%rbx), %rdi
	call	fe_realloc
	movq	%rax, (%rbx)
1:	movq	8(%rbx), %rax
	addq	$16, 8(%rbx)
	addq	(%rbx), %rax
	movq	%r12, (%rax)
	movq	%r13, 8(%rax)
	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret

/* the number of the file that is read goes to rk_filen, 20 bits up: as in the line of a statement. Keeps rax */
rk_which:
	pushq	%rax
	pushq	%rbx
	movq	cur_src_path(%rip), %rdi
	cmpq	rk_file(%rip), %rdi
	je	3f
	movq	%rdi, rk_file(%rip)
	xorl	%ebx, %ebx
1:	cmpl	nloaded(%rip), %ebx
	jge	2f
	movq	loaded(%rip), %rax
	movq	(%rax,%rbx,8), %rdi
	movq	rk_file(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	2f
	incq	%rbx
	jmp	1b
2:	shlq	$20, %rbx
	movq	%rbx, rk_filen(%rip)
3:	popq	%rbx
	popq	%rax
	ret

/* parse_ty starts: what it is going to read, as a tree > rk_ty */
	.globl	rk_read
	.type	rk_read, @function
rk_read:
	movq	$0, rk_ty(%rip)
	pushq	%rbx
	call	rk_which
	movslq	tp(%rip), %rax
	movq	%rax, rk_tp(%rip)
	call	rk_tree
	movq	%rax, rk_ty(%rip)
	popq	%rbx
9:	ret

/* the type that is at rk_tp, that ends after it > rax, 0 it is no name */
	.type	rk_tree, @function
rk_tree:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	rk_tp(%rip), %r12
	shlq	$5, %r12
	addq	toks(%rip), %r12
	xorl	%eax, %eax
	cmpl	$1, (%r12)
	jne	9f
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, %rbx
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movq	$0, 32(%rbx)
	movl	24(%r12), %eax
	andl	$0xfffff, %eax
	orl	rk_filen(%rip), %eax
	movq	%rax, 8(%rbx)
	movq	8(%r12), %rdi
	call	rk_free
	movq	%rax, (%rbx)
	testq	%rax, %rax
	jne	0f
	movl	rk_tpos(%rip), %eax
	movl	%eax, 32(%rbx)
	movl	$1, 36(%rbx)
0:
	incq	rk_tp(%rip)
	cmpl	$4, 32(%r12)			/* Fn(I,S)>B: inside it has what it gives, and then what it takes */
	jne	101f
	movq	(%rbx), %rdi
	testq	%rdi, %rdi
	je	8f
	leaq	rk_fnw(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
	leaq	rk_fnt(%rip), %rax
	movq	%rax, (%rbx)
	incq	rk_tp(%rip)
	pushq	$0				/* the first one */
	movq	%rsp, %r13
102:	movq	rk_tp(%rip), %rax
	shlq	$5, %rax
	addq	toks(%rip), %rax
	movl	(%rax), %eax
	testl	%eax, %eax
	je	104f
	cmpl	$5, %eax
	je	104f
	cmpl	$1, %eax
	jne	103f
	pushq	%rax
	call	rk_tree
	popq	%rcx
	movq	%rax, (%r13)
	movl	36(%rax), %ecx
	orl	%ecx, 36(%rbx)
	leaq	24(%rax), %r13
	jmp	102b
103:	incq	rk_tp(%rip)
	jmp	102b
104:	addq	$2, rk_tp(%rip)			/* ) > */
	pushq	%rax
	call	rk_tree
	popq	%rcx
	popq	%rdx
	testq	%rax, %rax
	je	8f
	movq	%rax, 16(%rbx)
	movq	%rdx, 24(%rax)
	movl	36(%rax), %ecx
	orl	%ecx, 36(%rbx)
	jmp	8f
101:	cmpl	$8, 32(%r12)
	jne	8f
	leaq	16(%rbx), %r13			/* where the next one inside goes */
	incq	rk_tp(%rip)
1:	movq	rk_tp(%rip), %rax
	shlq	$5, %rax
	addq	toks(%rip), %rax
	movl	(%rax), %eax
	testl	%eax, %eax
	je	8f
	cmpl	$9, %eax
	je	3f
	cmpl	$1, %eax
	jne	2f
	call	rk_tree
	movq	%rax, (%r13)
	movl	36(%rax), %ecx
	orl	%ecx, 36(%rbx)
	leaq	24(%rax), %r13
	jmp	1b
2:	incq	rk_tp(%rip)
	jmp	1b
3:	incq	rk_tp(%rip)
8:	movq	%rbx, %rax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the name of a type, rdi > rax the same, 0 when it is the T of f/id[T] or r/Box[T] */
	.type	rk_free, @function
rk_free:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	rk_gen(%rip), %r12
	testq	%r12, %r12
	je	2f
	decq	%r12				/* its ] */
	shlq	$5, %r12
	addq	toks(%rip), %r12
1:	subq	$32, %r12
	cmpl	$8, (%r12)
	je	2f
	cmpl	$1, (%r12)
	jne	1b
	movq	8(%r12), %rdi
	movq	%rbx, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1b
	xorl	%ebx, %ebx
	xorl	%eax, %eax			/* how many there are from the first one to it */
3:	cmpl	$1, (%r12)
	jne	4f
	incl	%eax
4:	subq	$32, %r12
	cmpl	$8, 32(%r12)
	jne	3b
	movl	%eax, rk_tpos(%rip)
2:	movq	%rbx, %rax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* how many T there are in the [T] that was read > rax */
rk_tcount:
	xorl	%eax, %eax
	movq	rk_gen(%rip), %rcx
	testq	%rcx, %rcx
	je	9f
	decq	%rcx
	shlq	$5, %rcx
	addq	toks(%rip), %rcx
1:	subq	$32, %rcx
	cmpl	$8, (%rcx)
	je	8f
	cmpl	$1, (%rcx)
	jne	1b
	incl	%eax
	jmp	1b
8:	movl	$8, %ecx
	cmpl	%ecx, %eax
	cmova	%ecx, %eax
9:	ret

/* a function or a record starts: its name and its [T] were read. Keeps rax */
	.globl	rk_head
	.type	rk_head, @function
rk_head:
	movq	rk_d+8(%rip), %rcx
	movq	%rcx, rk_at(%rip)
	movq	$0, rk_give(%rip)
	movslq	tp(%rip), %rcx
	movq	%rcx, %rdx
	shlq	$5, %rdx
	addq	toks(%rip), %rdx
	cmpl	$9, -32(%rdx)
	je	1f
	xorl	%ecx, %ecx
1:	movq	%rcx, rk_gen(%rip)
	movl	-32+24(%rdx), %ecx
/* the piece of the text whose line is ecx is the name of something. Keeps rax */
rk_named:
	andl	$0xfffff, %ecx
	movq	%rcx, rk_ln(%rip)
	call	rk_which
	movq	rk_filen(%rip), %rcx
	orq	%rcx, rk_ln(%rip)
	ret

/* an enum starts: its name is what is read now */
	.globl	rk_enum_head
	.type	rk_enum_head, @function
rk_enum_head:
	call	surf_tok
	movl	24(%rax), %ecx
	jmp	rk_named

/* parse_ty read the type of a parameter or of a field. Keeps rax */
	.globl	rk_decl
	.type	rk_decl, @function
rk_decl:
	pushq	%rax
	leaq	rk_d(%rip), %rdi
	movq	rk_ty(%rip), %rsi
	xorl	%edx, %edx
	call	rk_put
	popq	%rax
	ret

/* the function was read */
	.globl	rk_fn_end
	.type	rk_fn_end, @function
rk_fn_end:
	cmpl	$0, hot_fn_replace(%rip)
	je	2f
	movslq	mod_ix(%rip), %rax		/* in the place of the one that was there */
	testl	%eax, %eax
	js	2f
	shlq	$4, %rax
	movq	rk_fnl(%rip), %rcx
	movq	rk_ln(%rip), %rdx
	movq	%rdx, (%rcx,%rax)
	movq	rk_fn(%rip), %rcx
	movq	rk_at(%rip), %rdx
	movq	%rdx, (%rcx,%rax)
	movq	8(%rcx,%rax), %rdi		/* #807: the patch may not change what it gives */
	movq	rk_give(%rip), %rsi
	pushq	%rax
	pushq	%rcx
	subq	$8, %rsp
	call	rk_ty_eq
	movl	%eax, %edx
	addq	$8, %rsp
	popq	%rcx
	popq	%rax
	testl	%edx, %edx
	je	rk_hp_give
1:	movq	rk_give(%rip), %rdx
	movq	%rdx, 8(%rcx,%rax)
	ret
2:	leaq	rk_fnl(%rip), %rdi
	movq	rk_ln(%rip), %rsi
	call	rk_put
	leaq	rk_fn(%rip), %rdi
	movq	rk_at(%rip), %rsi
	movq	rk_give(%rip), %rdx
	jmp	rk_put

/* #807: the function mod_ix of the patch gives another type than in the base, 8(%rcx,%rax). It says both, and the program ends.
 * Only the types as they are written: the kinds are not made yet while the patch is read */
rk_hp_give:
	pushq	%rbx
	movq	8(%rcx,%rax), %rdi
	movl	$0, rk_tyn(%rip)
	call	rk_tyout
	call	rk_tyend
	movslq	rk_tyn(%rip), %rbx
	movq	rk_give(%rip), %rdi
	call	rk_tyout
	call	rk_tyend
	movslq	mod_ix(%rip), %rax
	leaq	(%rax,%rax,2), %rax
	salq	$5, %rax
	addq	fns(%rip), %rax
	movq	8(%rax), %rsi
	leaq	rk_tybuf(%rip), %rdx
	leaq	rk_tybuf(%rip), %rcx
	addq	%rbx, %rcx
	leaq	hp_give(%rip), %rdi
	xorl	%eax, %eax
	call	die

/* are the types rdi and rsi, as they are written, the same? Int is I, Str is S, and so on > eax 1 they are */
	.type	rk_ty_eq, @function
rk_ty_eq:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
1:	cmpq	%rdi, %rsi
	je	7f
	testq	%rdi, %rdi
	je	8f
	testq	%rsi, %rsi
	je	8f
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	(%rbx), %rdi
	call	rk_short
	movq	%rax, (%rsp)
	movq	(%r12), %rdi
	call	rk_short
	movq	(%rsp), %rdi
	cmpq	%rdi, %rax
	je	2f
	testq	%rdi, %rdi
	je	8f
	testq	%rax, %rax
	je	8f
	movq	%rax, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
2:	movq	16(%rbx), %rdi
	movq	16(%r12), %rsi
	call	rk_ty_eq
	testl	%eax, %eax
	je	8f
	movq	24(%rbx), %rdi
	movq	24(%r12), %rsi
	jmp	1b
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	rk_ty_eq, .-rk_ty_eq

/* the name of a type rdi > rax: I for Int, S for Str, B for Bool, F for Float, U for Unit, L for List; else the same */
rk_short:
	testq	%rdi, %rdi
	je	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	leaq	rk_longs(%rip), %r12
1:	movq	(%r12), %rsi
	testq	%rsi, %rsi
	je	7f
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	8f
	addq	$16, %r12
	jmp	1b
7:	movq	%rbx, %rax
	jmp	6f
8:	movq	8(%r12), %rax
6:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
9:	xorl	%eax, %eax
	ret

/* writes the type rdi at rk_tybuf+rk_tyn as it is written: L[S], M[S,I]; T for a type that is given */
rk_tyout:
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	je	9f
	movq	(%rbx), %rdi
	testq	%rdi, %rdi
	jne	1f
	leaq	rk_tyT(%rip), %rdi
1:	call	rk_typut
	leaq	rk_fnt(%rip), %rax
	cmpq	%rax, (%rbx)
	movq	16(%rbx), %rbx
	je	4f
	testq	%rbx, %rbx
	je	9f
	leaq	rk_tyl(%rip), %rdi
	call	rk_typut
2:	movq	%rbx, %rdi
	call	rk_tyout
	movq	24(%rbx), %rbx
	testq	%rbx, %rbx
	je	3f
	leaq	rk_tyc(%rip), %rdi
	call	rk_typut
	jmp	2b
3:	leaq	rk_tyr(%rip), %rdi
	call	rk_typut
9:	popq	%rbx
	ret
4:	pushq	%rbx				/* Fn( is there: what it takes, and what it gives */
	pushq	%rbx
5:	movq	24(%rbx), %rbx
	testq	%rbx, %rbx
	je	6f
	movq	%rbx, %rdi
	call	rk_tyout
	cmpq	$0, 24(%rbx)
	je	5b
	leaq	rk_tyc(%rip), %rdi
	call	rk_typut
	jmp	5b
6:	leaq	rk_fne(%rip), %rdi
	call	rk_typut
	popq	%rdi
	popq	%rdi
	call	rk_tyout
	jmp	9b

/* the text rdi at rk_tybuf+rk_tyn, as much as there is room for */
rk_typut:
	movslq	rk_tyn(%rip), %rax
	leaq	rk_tybuf(%rip), %rcx
1:	movzbl	(%rdi), %edx
	testl	%edx, %edx
	je	2f
	cmpq	$250, %rax
	jge	2f
	movb	%dl, (%rcx,%rax)
	incq	%rax
	incq	%rdi
	jmp	1b
2:	movl	%eax, rk_tyn(%rip)
	ret

/* ends the text at rk_tybuf+rk_tyn */
rk_tyend:
	movslq	rk_tyn(%rip), %rax
	leaq	rk_tybuf(%rip), %rcx
	movb	$0, (%rcx,%rax)
	incl	rk_tyn(%rip)
	ret
	.pushsection .bss
	.balign	4
rk_tyn:	.skip	4
rk_tybuf: .skip	256
	.popsection

/* the record was read */
	.globl	rk_rec_end
	.type	rk_rec_end, @function
rk_rec_end:
	call	rk_tcount
	movq	%rax, %rdx			/* and how many T it has */
	leaq	rk_recl(%rip), %rdi
	movq	rk_ln(%rip), %rsi
	call	rk_put
	leaq	rk_rec(%rip), %rdi
	movq	rk_at(%rip), %rsi
	movq	cur_mod(%rip), %rdx
	jmp	rk_put

/* the enum was read */
	.globl	rk_enum_end
	.type	rk_enum_end, @function
rk_enum_end:
	leaq	rk_enum(%rip), %rdi
	movq	cur_mod(%rip), %rsi
	movq	rk_ln(%rip), %rdx
	jmp	rk_put

/* a case of an enum is read: rax the piece after its name, that may be a ( with the types of what it carries */
rk_case_end:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	xorl	%r12d, %r12d			/* the first type, and how many */
	xorl	%r13d, %r13d
	movq	%rax, %rbx
	cmpl	$4, (%rbx)
	jne	9f
	pushq	%rbx
	call	rk_which
	popq	%rbx
	subq	toks(%rip), %rbx
	shrq	$5, %rbx
	incl	%ebx
	pushq	$0				/* where the next one goes */
	movq	%rsp, %r12
1:	movl	%ebx, %eax
	shlq	$5, %rax
	addq	toks(%rip), %rax
	cmpl	$1, (%rax)
	jne	8f
	cmpl	$11, 32(%rax)			/* a:I */
	jne	2f
	addl	$2, %ebx
2:	movl	%ebx, rk_tp(%rip)
	movl	$0, rk_tp+4(%rip)
	call	rk_tree
	testq	%rax, %rax
	je	8f
	movq	%rax, (%r12)
	leaq	24(%rax), %r12
	incl	%r13d
	movl	rk_tp(%rip), %ebx
	movl	%ebx, %eax
	shlq	$5, %rax
	addq	toks(%rip), %rax
	incl	%ebx
	cmpl	$10, (%rax)
	je	1b
	cmpl	$5, (%rax)
	je	81f
8:	movl	$-1, %r13d			/* nobody knows */
81:	popq	%r12
9:	leaq	rk_pay(%rip), %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	rk_put
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* a value was read with its type after it. Keeps rax */
	.globl	rk_after
	.type	rk_after, @function
rk_after:
	pushq	%rax
	leaq	rk_asx(%rip), %rdi
	movq	rk_asce(%rip), %rsi
	xorl	%edx, %edx
	call	rk_put
	leaq	rk_asc(%rip), %rdi
	movq	rk_ty(%rip), %rsi
	movq	cur_mod(%rip), %rdx
	call	rk_put
	popq	%rax
	ret

/* the second argument of the call rbx, that is read now: when that is json_read, and what is written is a type, it is read here > rax a text that says
 * nothing yet, with the place of the type in rk_asc, and one more; 0 it is as any other */
	.globl	rk_argtype
	.type	rk_argtype, @function
rk_argtype:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	movq	24(%rbx), %rdi
	leaq	rk_jname(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
	movslq	tp(%rip), %rax
	shlq	$5, %rax
	addq	toks(%rip), %rax
	cmpl	$1, (%rax)
	jne	8f
	movq	8(%rax), %rcx
	movzbl	(%rcx), %ecx
	subl	$'A', %ecx
	cmpl	$25, %ecx
	ja	8f
	cmpl	$5, 32(%rax)
	je	1f
	cmpl	$8, 32(%rax)
	jne	8f
1:	call	parse_ty
	movq	$0, rk_asce(%rip)		/* no value has that type: it has to exist, and no more */
	call	rk_after
	movl	$88, %edi
	call	al_aalloc
	movq	%rax, %rdi
	movq	%rax, %rdx
	movl	$11, %ecx
	xorl	%eax, %eax
	rep stosq
	movl	$1, (%rdx)
	movl	$2, 4(%rdx)
	movq	rk_asc+8(%rip), %rax
	shrq	$4, %rax
	movq	%rax, 8(%rdx)
	leaq	rk_jyet(%rip), %rax
	movq	%rax, 16(%rdx)
	movq	%rdx, %rax
	leave
	ret
8:	xorl	%eax, %eax
	leave
	ret

/* the letters rsi go to rk_jp */
rk_jput:
	movq	rk_jp(%rip), %rdi
1:	movb	(%rsi), %al
	testb	%al, %al
	je	2f
	movb	%al, (%rdi)
	incq	%rdi
	incq	%rsi
	jmp	1b
2:	movq	%rdi, rk_jp(%rip)
	ret
/* the letter al goes to rk_jp */
rk_jlet:
	movq	rk_jp(%rip), %rdi
	movb	%al, (%rdi)
	incq	rk_jp(%rip)
	ret
/* the type rdi, that is written in the module rsi, for json_read: i f s b, j any value, l and o and m with what they have, r with the number of
 * a record and ; > eax 0, or 1 when it has something that no JSON says, and rk_jbad the name of that */
	.type	rk_jtype, @function
rk_jtype:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$'j', %eax			/* L, and nobody says of what */
	testq	%rbx, %rbx
	je	7f
	leaq	rk_jd+65536-1024(%rip), %rcx
	leaq	rk_jbig(%rip), %rax
	cmpq	%rcx, rk_jp(%rip)
	ja	81f
	movq	(%rbx), %rdi
	testq	%rdi, %rdi			/* the T of r/Box[T] */
	je	8f
	leaq	rk_jtn(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	1f
	movq	(%rbx), %rdi
	leaq	rk_jinf(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2f
1:	movq	16(%rbx), %rdi			/* Tn[S]: the mark is of the checker */
	jmp	61f
2:	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	rk_kind
	cmpl	$1, %eax
	jne	3f
	movq	(%rbx), %rdi
	leaq	rk_jjson(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
	movl	$'j', %eax
	jmp	7f
3:	cmpl	$5, %eax
	ja	4f
	leaq	rk_jlets(%rip), %rcx
	movzbl	(%rcx,%rax), %eax
	jmp	7f
4:	movl	%eax, %edi
	call	rk_at_kind
	movl	4(%rax), %edx
	movl	(%rax), %ecx
	cmpl	$4, %ecx
	je	5f
	movl	$'l', %eax
	cmpl	$2, %ecx
	je	6f
	movl	$'o', %eax
	cmpl	$7, %ecx
	je	6f
	cmpl	$3, %ecx
	jne	8f
	movl	$'m', %eax
	movq	16(%rbx), %rbx
	testq	%rbx, %rbx
	je	62f
	call	rk_jlet
	movq	%rbx, %rdi			/* the names of an object are texts */
	movq	%r12, %rsi
	call	rk_kind
	cmpl	$3, %eax
	jne	8f
	movq	24(%rbx), %rdi
	jmp	61f
5:	xorl	%eax, %eax			/* a record: which one of these */
	leaq	rk_jr(%rip), %rcx
51:	cmpq	rk_jn(%rip), %rax
	jae	52f
	cmpl	(%rcx,%rax,4), %edx
	je	53f
	incq	%rax
	jmp	51b
52:	cmpq	$255, %rax
	leaq	rk_jbig(%rip), %rsi
	jae	82f
	movl	%edx, (%rcx,%rax,4)
	incq	rk_jn(%rip)
53:	movl	%eax, %ebx
	movl	$'r', %eax
	call	rk_jlet
	movl	%ebx, %eax
	xorl	%edx, %edx
	movl	$100, %ecx
	divl	%ecx
	movl	%edx, %ebx
	addl	$'0', %eax
	call	rk_jlet
	movl	%ebx, %eax
	xorl	%edx, %edx
	movl	$10, %ecx
	divl	%ecx
	movl	%edx, %ebx
	addl	$'0', %eax
	call	rk_jlet
	leal	'0'(%rbx), %eax
	jmp	7f
62:	call	rk_jlet
	movl	$'j', %eax
	jmp	7f
6:	call	rk_jlet
	movq	16(%rbx), %rdi
61:	movq	%r12, %rsi
	call	rk_jtype
	jmp	9f
7:	call	rk_jlet
	xorl	%eax, %eax
	jmp	9f
82:	movq	%rsi, %rax
	jmp	81f
8:	movq	(%rbx), %rax
	testq	%rax, %rax
	jne	81f
	leaq	rk_jt(%rip), %rax
81:	movq	%rax, rk_jbad(%rip)
	movl	$1, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* all of the type rdi, that is written in the module rsi > rax the text that json_read gets, 0 it cannot be read (rk_jbad). The type, and in a line each
 * record that it has: Note{title:s,done:b,} */
	.type	rk_jdesc, @function
rk_jdesc:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	leaq	rk_jd(%rip), %rax
	movq	%rax, rk_jp(%rip)
	movq	$0, rk_jn(%rip)
	call	rk_jtype
	testl	%eax, %eax
	jne	8f
	xorl	%ebx, %ebx
1:	cmpq	rk_jn(%rip), %rbx
	jae	4f
	leaq	rk_jr(%rip), %rax
	movslq	(%rax,%rbx,4), %rbp
	incq	%rbx
	movq	%rbp, %r12
	shlq	$5, %r12
	addq	recs(%rip), %r12
	shlq	$4, %rbp
	addq	rk_rec(%rip), %rbp
	movl	$10, %eax
	call	rk_jlet
	movq	(%r12), %rsi
	call	rk_jput
	movl	$'{', %eax
	call	rk_jlet
	xorl	%r13d, %r13d
2:	cmpl	24(%r12), %r13d
	jge	3f
	movq	8(%r12), %rax
	movq	(%rax,%r13,8), %rsi
	call	rk_jput
	movl	$':', %eax
	call	rk_jlet
	movq	%r13, %rax
	shlq	$4, %rax
	addq	(%rbp), %rax
	addq	rk_d(%rip), %rax
	movq	(%rax), %rdi
	movq	8(%rbp), %rsi
	call	rk_jtype
	testl	%eax, %eax
	jne	8f
	movl	$',', %eax
	call	rk_jlet
	incq	%r13
	jmp	2b
3:	movl	$'}', %eax
	call	rk_jlet
	jmp	1b
4:	xorl	%eax, %eax
	call	rk_jlet
	leaq	rk_jd(%rip), %r12
	movq	rk_jp(%rip), %rdi
	subq	%r12, %rdi
	movq	%rdi, %r13
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r12, %rsi
	movq	%r13, %rcx
	rep movsb
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the file cur_src_path was read, and its module is known */
	.globl	rk_file_end
	.type	rk_file_end, @function
rk_file_end:
	leaq	rk_mods(%rip), %rdi
	movq	cur_src_path(%rip), %rsi
	movq	cur_mod(%rip), %rdx
	jmp	rk_put

/* this module imports the file rdi */
	.globl	rk_import
	.type	rk_import, @function
rk_import:
	pushq	%rbx
	call	fe_strdup
	leaq	rk_imps(%rip), %rdi
	movq	cur_mod(%rip), %rsi
	movq	%rax, %rdx
	call	rk_put
	popq	%rbx
9:	ret

/* a program starts to be read, or it is right: nothing of this is left */
	.globl	rk_end
	.type	rk_end, @function
rk_end:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	$0, rk_file(%rip)
	movq	$0, rk_gen(%rip)
	movq	rk_imps(%rip), %rbx
	movq	rk_imps+8(%rip), %r12
1:	subq	$16, %r12
	js	2f
	movq	8(%rbx,%r12), %rdi
	call	fe_free
	jmp	1b
2:	leaq	rk_d(%rip), %rbx
3:	movq	(%rbx), %rdi
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	call	fe_free
	addq	$24, %rbx
	leaq	rk_vecs_end(%rip), %rax
	cmpq	%rax, %rbx
	jb	3b
	cmpq	$0, img_on(%rip)		/* an image has each variable that is not as it was: none of these is of the program */
	je	4f
	leaq	rk_from(%rip), %rdi
	leaq	rk_to(%rip), %rcx
	call	5f
	leaq	ff_seen(%rip), %rdi
	leaq	ff_seen_end(%rip), %rcx
	call	5f
4:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
5:	subq	%rdi, %rcx
	shrq	$3, %rcx
	xorl	%eax, %eax
	rep stosq
	ret

/* ---- names of types ------------------------------------------------------------------------------------------------------------------- */

/* ---- which module is which ----------------------------------------------------------------------------------------------------------------
 * A module is its file. One of the program can have the name of one of ours (sys, pack, str ..), and then each module gets the one that it
 * imports: ours looks among ours, and who is of the program looks beside itself first. When two have the same name one of them gets another
 * one, that is its file without the .lyn (std/sys), and so do the words of who imports it: sys.why is std/sys.why there. All the rest, the
 * code, --aot and prof, only see two names. A program without two of them has nothing of this but a look at the names of its modules.
 */
	.set	MODS, 1024
	.bss
	.balign	8
	.globl	mod_prog, mod_n, mod_root, mod_hot, mod_hots
mod_hot: .skip	8				/* the file with what changes, --hot-patch */
mod_hots: .skip	8				/* how many functions of it were there, and how many are new */
mod_ix:	.skip	8				/* which one it is, -1 a new one */
mod_prog: .skip	8				/* the file of the program */
mod_root: .skip	8				/* where ours are */
mod_n:	.skip	8
mod_tab: .skip	24*MODS				/* file, the name that it says, the one that it has */
mod_buf: .skip	1040
mp_dir:	.skip	4096				/* mod_proj and mod_path: a folder, and a way made whole */
mp_up:	.skip	4096
	.text

/* the file that is in the way rdi, is it of ours, in std or in src/lang? > eax 0 no  1 std  2 src/lang. Loses rcx rdx r8 r9 */
	.globl	mod_ours
	.type	mod_ours, @function
mod_ours:
	pushq	%rbx
	movq	%rdi, %rbx
	movq	mod_root(%rip), %rsi
	testq	%rsi, %rsi
	jne	1f
	call	lyn_root
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, mod_root(%rip)
	movq	%rax, %rsi
1:	movq	%rbx, %rdi
2:	movzbl	(%rsi), %eax
	testb	%al, %al
	je	3f
	cmpb	(%rdi), %al
	jne	8f
	incq	%rdi
	incq	%rsi
	jmp	2b
3:	cmpl	$'/'|'s'<<8|'t'<<16|'d'<<24, (%rdi)
	je	4f
	movabsq	$0x6E616C2F6372732F, %rax	/* /src/lan */
	cmpq	%rax, (%rdi)
	jne	8f
	cmpw	$'g'|'/'<<8, 8(%rdi)
	jne	8f
	movl	$2, %eax
	jmp	9f
4:	cmpb	$'/', 4(%rdi)
	jne	8f
	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%rbx
	ret

/* the file rdi/rsi.lyn, where rdi has rdx letters of a way: to the 1024 bytes r8 > rax it open, 0 it is not there */
mod_open:
	pushq	%rbx
	movq	%r8, %rbx
	movq	%rdi, %r8
	movl	%edx, %ecx
	movq	%rsi, %r9
	movq	%rbx, %rdi
	movl	$1024, %esi
	leaq	mo_way(%rip), %rdx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rbx, %rdi
	leaq	mo_r(%rip), %rsi
	call	fopen_text
	popq	%rbx
	ret

/* who is in cur_src_path imports rdi: the way to its file goes to rsi, 1024 bytes > rax it open, 0 there is none. Ours look among ours; the
 * others beside themselves, then in std and src/lang, and then where they always did: with ours, and in this folder */
	.globl	mod_find
	.type	mod_find, @function
mod_find:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	cur_src_path(%rip), %rdi
	call	mod_ours
	movl	%eax, %r13d
	testl	%eax, %eax
	jne	3f
	movq	cur_src_path(%rip), %rdi	/* beside itself */
	xorl	%edx, %edx
	xorl	%eax, %eax
1:	movzbl	(%rdi,%rax), %ecx
	incq	%rax
	testl	%ecx, %ecx
	je	2f
	cmpl	$'/', %ecx
	jne	1b
	leaq	-1(%rax), %rdx
	movl	$1, %r13d
	jmp	1b
2:	testl	%r13d, %r13d
	jne	21f
	leaq	mo_here(%rip), %rdi
	movl	$1, %edx
21:	movq	%rbx, %rsi
	movq	%r12, %r8
	call	mod_open
	testq	%rax, %rax
	jne	9f
	call	mod_proj			/* the src/ of its project */
	testq	%rax, %rax
	jne	9f
	movl	$1, %r13d
	call	5f				/* std, src/lang */
	jne	9f
	movl	$2, %r13d
	call	5f
	jne	9f
	movq	mod_root(%rip), %rdi
	call	6f
	jne	9f
	leaq	mo_here(%rip), %rdi
	call	6f
	jmp	9f
3:	call	5f				/* one of ours: beside it, and then the other ones */
	jne	9f
	xorl	$3, %r13d
	call	5f
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
5:	leaq	mod_buf(%rip), %rdi		/* in the part r13d of ours > rax, ZF */
	movl	$1040, %esi
	leaq	mo_std(%rip), %rdx
	leaq	mo_lang(%rip), %rax
	cmpl	$2, %r13d
	cmove	%rax, %rdx
	movq	mod_root(%rip), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	leaq	mod_buf(%rip), %rdi
6:	movl	$1023, %edx
	movq	%rbx, %rsi
	movq	%r12, %r8
	call	mod_open
	testq	%rax, %rax
	ret

/* rbx the name, r12 the 1024 bytes of its way, for who is in cur_src_path: its project is the nearest folder up from it that has a
 * main.lyn, and the module is looked for in the src/ of it (lyn new makes that) > rax it open, 0 there is none. Keeps rbx r12 r13 */
	.globl	mod_proj
	.type	mod_proj, @function
mod_proj:
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movq	cur_src_path(%rip), %rsi
	testq	%rsi, %rsi
	je	8f
	leaq	mp_dir(%rip), %rdi
	movl	$4095, %edx
	call	strncpy@PLT
	movb	$0, mp_dir+4095(%rip)
	leaq	mp_dir(%rip), %rdi		/* its folder: up to the last /, or . */
	movl	$'/', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	jne	1f
	movw	$'.', mp_dir(%rip)
	jmp	2f
1:	leaq	mp_dir(%rip), %rcx
	cmpq	%rcx, %rax
	jne	11f
	incq	%rax				/* in / itself */
11:	movb	$0, (%rax)
2:	leaq	mp_dir(%rip), %rdi
	leaq	mp_up(%rip), %rsi
	call	realpath@PLT
	testq	%rax, %rax
	je	8f
	movl	$128, %r15d
3:	leaq	mod_buf(%rip), %rdi
	movl	$1040, %esi
	leaq	mp_main(%rip), %rdx
	leaq	mp_up(%rip), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	leaq	mod_buf(%rip), %rdi
	xorl	%esi, %esi			/* F_OK */
	call	access@PLT
	testl	%eax, %eax
	je	4f
	cmpw	$'/', mp_up(%rip)		/* the root, and no main.lyn on the way */
	je	8f
	decl	%r15d
	je	8f
	leaq	mp_up(%rip), %rdi
	movl	$'/', %esi
	call	strrchr@PLT
	leaq	mp_up(%rip), %rcx
	cmpq	%rcx, %rax
	jne	31f
	incq	%rax
31:	movb	$0, (%rax)
	jmp	3b
4:	leaq	mp_up(%rip), %r14		/* the way from here when it is below here, as the others are written */
	leaq	mp_dir(%rip), %rdi
	movl	$4096, %esi
	call	getcwd@PLT
	testq	%rax, %rax
	je	6f
	leaq	mp_dir(%rip), %rdi
	call	strlen@PLT
	movq	%rax, %r15
	leaq	mp_dir(%rip), %rdi
	leaq	mp_up(%rip), %rsi
	movq	%r15, %rdx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	6f
	movzbl	mp_up(%r15), %eax
	testl	%eax, %eax
	jne	5f
	leaq	mo_here(%rip), %r14
	jmp	6f
5:	cmpl	$'/', %eax
	jne	6f
	leaq	mp_up+1(%r15), %r14
6:	leaq	mod_buf(%rip), %rdi
	movl	$1040, %esi
	leaq	mp_src(%rip), %rdx
	movq	%r14, %rcx
	xorl	%eax, %eax
	call	al_snprintf
	leaq	mod_buf(%rip), %rdi
	movl	$1023, %edx
	movq	%rbx, %rsi
	movq	%r12, %r8
	call	mod_open
	jmp	9f
8:	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r15
	popq	%r14
	ret

/* are the ways rdi and rsi the same one, but for a ./ before? > eax 0 yes. Two ways to one file are one too (src/a.lyn of its project,
 * and the same beside a module of src/) */
	.globl	mod_path
	.type	mod_path, @function
mod_path:
	cmpw	$'.'|'/'<<8, (%rdi)
	jne	1f
	addq	$2, %rdi
	jmp	mod_path
1:	cmpw	$'.'|'/'<<8, (%rsi)
	jne	2f
	addq	$2, %rsi
	jmp	1b
2:	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	call	qcmp
	testl	%eax, %eax
	je	9f
	movq	%rbx, %rdi
	leaq	mp_dir(%rip), %rsi
	call	realpath@PLT
	testq	%rax, %rax
	je	8f
	movq	%r12, %rdi
	leaq	mp_up(%rip), %rsi
	call	realpath@PLT
	testq	%rax, %rax
	je	8f
	leaq	mp_dir(%rip), %rdi
	leaq	mp_up(%rip), %rsi
	call	strcmp@PLT
	jmp	9f
8:	movl	$1, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* --aot: the folders that mod_find wrote down are absolute, and must not stay in the image */
	.globl	mod_wipe
	.type	mod_wipe, @function
mod_wipe:
	leaq	mp_dir(%rip), %rdi
	xorl	%esi, %esi
	movl	$4096, %edx
	call	memset@PLT
	leaq	mp_up(%rip), %rdi
	xorl	%esi, %esi
	movl	$4096, %edx
	call	memset@PLT
	leaq	mod_buf(%rip), %rdi
	xorl	%esi, %esi
	movl	$1040, %edx
	call	memset@PLT
	ret

/* the name that the file rdi has when somebody else has its own: std/sys, src/lang/str, or its way for one of the program > rax. A point is
 * between a module and its function, so there is none in it */
mod_other:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	call	mod_ours
	testl	%eax, %eax
	je	1f
	movq	mod_root(%rip), %rdi
	call	strlen@PLT
	leaq	1(%rbx,%rax), %rbx
1:	movq	%rbx, %rdi
	call	al_astr
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	strlen@PLT
	leaq	-4(%rbx,%rax), %rcx
	cmpl	$'.'|'l'<<8|'y'<<16|'n'<<24, (%rcx)
	jne	2f
	movb	$0, (%rcx)
2:	movq	%rbx, %rcx
	cmpw	$'.'|'/'<<8, (%rcx)
	jne	3f
	addq	$2, %rcx
	movq	%rcx, %rbx
3:	movzbl	(%rcx), %eax
	incq	%rcx
	testl	%eax, %eax
	je	4f
	cmpl	$'.', %eax
	jne	3b
	movb	$'_', -1(%rcx)
	jmp	3b
4:	movq	%rbx, %rax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* the file that is read says that it is the module rdi > rax the name that it gets */
	.globl	mod_new
	.type	mod_new, @function
mod_new:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rdi, %r12			/* the one that it gets */
	cmpl	$0, hot_fn_replace(%rip)	/* new text for one that is there. When it does not say which, it is for the program */
	je	1f
	leaq	mod_tab(%rip), %r14
	movl	mod_n(%rip), %r13d
0:	decl	%r13d
	js	0f
	movq	16(%r14), %rdi
	movq	%rbx, %rsi
	call	qcmp
	testl	%eax, %eax
	je	9f
	addq	$24, %r14
	jmp	0b
0:	cmpl	$0, mod_n(%rip)
	je	9f
	movq	mod_tab+16(%rip), %r12
	jmp	9f
1:
	movq	cur_src_path(%rip), %rdi
	testq	%rdi, %rdi
	je	9f
	cmpl	$0, mod_n(%rip)			/* the first one is the program */
	je	8f
	call	mod_ours
	movl	%eax, %ebp
	testl	%eax, %eax
	je	2f
	movq	cur_src_path(%rip), %rdi	/* one of ours: is there one of the program that is called like its file? Then that one has the name */
	movl	$'/', %esi
	call	strrchr@PLT
	leaq	1(%rax), %r14
	movq	mod_prog(%rip), %rdi
	movl	$'/', %esi
	call	strrchr@PLT
	movq	mod_prog(%rip), %r8
	movq	%rax, %rcx
	subq	%r8, %rcx
	testq	%rax, %rax
	jne	1f
	leaq	mo_here(%rip), %r8
	movl	$1, %ecx
1:	movq	%r14, %r9
	leaq	mod_buf(%rip), %rdi
	movl	$1040, %esi
	leaq	mo_beside(%rip), %rdx
	xorl	%eax, %eax
	call	al_snprintf
	leaq	mod_buf(%rip), %rdi
	movq	cur_src_path(%rip), %rsi
	call	mod_path
	testl	%eax, %eax
	je	2f
	leaq	mod_buf(%rip), %rdi
	xorl	%esi, %esi
	call	access@PLT
	testl	%eax, %eax
	je	7f
2:	xorl	%r13d, %r13d			/* has another file that name? */
3:	cmpl	mod_n(%rip), %r13d
	jge	8f
	imulq	$24, %r13, %r14
	leaq	mod_tab(%rip), %rax
	addq	%rax, %r14
	incl	%r13d
	movq	16(%r14), %rdi
	movq	%rbx, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	3b
	movq	(%r14), %rdi
	movq	cur_src_path(%rip), %rsi
	call	mod_path
	testl	%eax, %eax
	je	9f
	testl	%ebp, %ebp
	jne	7f
	movq	(%r14), %rdi
	call	mod_ours
	testl	%eax, %eax
	jne	7f
	leaq	mo_two(%rip), %rdi		/* two of the program */
	movq	%rbx, %rsi
	movq	(%r14), %rdx
	movq	cur_src_path(%rip), %rcx
	xorl	%eax, %eax
	call	al_die
7:	movq	cur_src_path(%rip), %rdi
	call	mod_other
	movq	%rax, %r12
8:	movslq	mod_n(%rip), %rax
	cmpl	$MODS, %eax
	jge	9f
	incl	mod_n(%rip)
	imulq	$24, %rax, %rax
	leaq	mod_tab(%rip), %rcx
	addq	%rax, %rcx
	movq	cur_src_path(%rip), %rax
	movq	%rax, (%rcx)
	movq	%rbx, 8(%rcx)
	movq	%r12, 16(%rcx)
9:	movq	%r12, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the function rsi of the module rdi, that a patch has > eax its number in the program, -1 it is a new one */
	.globl	mod_hot_at
	.type	mod_hot_at, @function
mod_hot_at:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	movq	%rsi, %r13
	xorl	%ebx, %ebx
	movq	fns(%rip), %rbp
1:	movl	$-1, %r14d
	cmpl	nfns(%rip), %ebx
	jge	8f
	movq	8(%rbp), %rdi
	movq	%r13, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2f
	movq	(%rbp), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	7f
2:	incl	%ebx
	addq	$96, %rbp
	jmp	1b
7:	movl	%ebx, %r14d
8:	movl	%r14d, mod_ix(%rip)
	leaq	mod_hots(%rip), %rax
	cmpl	$0, %r14d
	jge	9f
	addq	$4, %rax
9:	incl	(%rax)
	movl	%r14d, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the module that is read imported the file rdi: when that one has another name than it says, its words say that one from here on */
	.globl	mod_say
	.type	mod_say, @function
mod_say:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movq	%rdi, %rbp
	movslq	mod_n(%rip), %rbx
	imulq	$24, %rbx, %rbx
	leaq	mod_tab(%rip), %rax
	addq	%rax, %rbx
1:	leaq	mod_tab(%rip), %rax
	subq	$24, %rbx
	cmpq	%rax, %rbx
	jb	9f
	movq	8(%rbx), %rax			/* nearly always all of them have their own */
	cmpq	16(%rbx), %rax
	je	1b
	movq	(%rbx), %rdi
	movq	%rbp, %rsi
	call	mod_path
	testl	%eax, %eax
	jne	1b
	movq	toks(%rip), %r12
	movslq	tok_n(%rip), %r13
	shlq	$5, %r13
	addq	%r12, %r13			/* where they end */
	movq	%r12, (%rsp)			/* what there is up to here */
	movslq	tp(%rip), %rax
	shlq	$5, %rax
	addq	%r12, %rax
	movq	%rax, 8(%rsp)
	/* item after item, as a variable of a function may have the name of a module: there it is the variable */
2:	cmpq	%r13, %r12
	jae	9f
	movq	%r12, %r14			/* r12 to r14: one item */
3:	addq	$32, %r14
	cmpq	%r13, %r14
	jae	4f
	movq	%r14, %rdi
	call	mod_item
	jne	3b
4:	movq	%r12, %r15
	xorl	%ebp, %ebp			/* 1 after its first { */
5:	cmpq	%r14, %r15			/* is there such a variable? */
	jae	6f
	cmpl	$6, (%r15)
	jne	51f
	movl	$1, %ebp
51:	movq	%r15, %rdi
	addq	$32, %r15
	call	mod_word
	jne	5b
	movl	32(%rdi), %eax
	cmpl	$13, %eax
	je	5b
	movl	-32(%rdi), %ecx			/* p.sys, f/sys, i/sys */
	cmpl	$13, %ecx
	je	5b
	cmpl	$33, %ecx
	je	5b
	cmpl	$11, %eax			/* f(sys:I), and not >S/io,sys{ .. In the body: not P{sys:1} */
	sete	%al
	movzbl	%al, %eax
	cmpl	%ebp, %eax
	je	5b
	jmp	8f
6:	movq	%r12, %r15
7:	cmpq	%r14, %r15
	jae	8f
	movq	%r15, %rdi
	addq	$32, %r15
	call	mod_word
	jne	7b
	cmpl	$13, 32(%rdi)
	jne	7b
	cmpl	$1, 64(%rdi)
	jne	7b
	movl	24(%rdi), %eax			/* i/sys, and the .f/ of the next line */
	cmpl	32+24(%rdi), %eax
	jne	7b
	cmpq	(%rsp), %rdi
	je	71f
	cmpl	$13, -32(%rdi)
	je	7b
71:	cmpq	8(%rsp), %rdi			/* it was read already */
	jb	10f
	call	mod_has
	jne	7b
	movq	16(%rbx), %rax
	movq	%rax, 8(%rdi)
	jmp	7b
8:	movq	%r14, %r12
	jmp	2b
9:	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
10:	movl	24(%rdi), %esi
	leaq	mo_late(%rip), %rdi
	movq	8(%rbx), %rdx
	movq	%rdx, %rcx
	xorl	%eax, %eax
	call	al_die
/* who imports the module rbx is called like it: does it have what is after the point of the piece rdi, or is it one of its own? > ZF. When they
 * are not, all of them are of rbx. Keeps rdi */
mod_has:
	pushq	%rdi
	pushq	%r12
	pushq	%r13
	movq	8+64(%rdi), %r12
	movq	8(%rbx), %rdi
	movq	cur_mod(%rip), %rsi
	call	qcmp
	xorl	%ecx, %ecx
	testl	%eax, %eax
	jne	8f
	xorl	%r13d, %r13d
1:	cmpl	nfns(%rip), %r13d
	jge	2f
	leaq	(%r13,%r13,2), %rsi
	shlq	$5, %rsi
	addq	fns(%rip), %rsi
	incl	%r13d
	movq	16(%rbx), %rax
	cmpq	%rax, (%rsi)
	jne	1b
	movq	8(%rsi), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1b
	jmp	8f
2:	xorl	%r13d, %r13d
3:	cmpl	nrecs(%rip), %r13d
	jge	4f
	movq	%r13, %rsi
	shlq	$4, %rsi
	addq	rk_rec(%rip), %rsi
	movq	8(%rsi), %rax
	movq	%r13, %rsi
	shlq	$5, %rsi
	addq	recs(%rip), %rsi
	incl	%r13d
	cmpq	16(%rbx), %rax
	jne	3b
	movq	(%rsi), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	3b
	jmp	8f
4:	movl	$1, %ecx
8:	xorl	%eax, %eax
	testl	%ecx, %ecx
	popq	%r13
	popq	%r12
	popq	%rdi
	ret
/* is the piece rdi the name that the module rbx says? > ZF. Keeps rdi */
mod_word:
	cmpl	$1, (%rdi)
	jne	1f
	movq	8(%rbx), %rsi
	movq	8(%rdi), %rax
	movzbl	(%rsi), %ecx
	cmpb	%cl, (%rax)
	jne	1f
	pushq	%rdi
	movq	%rax, %rdi
	call	qcmp
	popq	%rdi
	testl	%eax, %eax
1:	ret
/* does an item begin at the piece rdi: f/ r/ e/ i/ first on its line, or with a point before? > ZF */
mod_item:
	cmpl	$1, (%rdi)
	jne	1f
	cmpl	$33, 32(%rdi)
	jne	1f
	movq	8(%rdi), %rax
	cmpb	$0, 1(%rax)
	jne	1f
	movl	24(%rdi), %eax
	cmpl	-32+24(%rdi), %eax
	jne	2f
	cmpl	$13, -32(%rdi)			/* .f/ */
1:	ret
2:	xorl	%eax, %eax
	ret
	.section .rodata
mo_r:	.string	"r"
mo_here: .string "."
mo_way:	.string	"%.*s/%s.lyn"
mp_main: .string "%s/main.lyn"
mp_src:	.string	"%s/src"
mo_beside: .string "%.*s/%s"
mo_std:	.string	"%s/std"
mo_lang: .string "%s/src/lang"
mo_two:	.string	"E326: two modules of the program are called `%s`: %s and %s"
mo_late: .string "line %d: E326: there are two modules that are called `%s`: write i/%s before what uses it"
	.text

/* does the module rdi see what the module rsi declares: is it the same one, or does it import it? > eax */
	.type	rk_sees, @function
rk_sees:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r12
	movq	%rsi, %r13
	call	qcmp
	testl	%eax, %eax
	je	8f
	xorl	%ebx, %ebx
1:	cmpq	rk_imps+8(%rip), %rbx
	jae	7f
	movq	rk_imps(%rip), %r14
	addq	%rbx, %r14
	addq	$16, %rbx
	movq	(%r14), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1b
	xorl	%r15d, %r15d			/* the module of that file */
2:	cmpq	rk_mods+8(%rip), %r15
	jae	1b
	movq	rk_mods(%rip), %rax
	movq	(%rax,%r15), %rdi
	movq	8(%r14), %rsi
	addq	$16, %r15
	call	qcmp
	testl	%eax, %eax
	jne	2b
	movq	rk_mods(%rip), %rax
	movq	-8(%rax,%r15), %rdi
	movq	%r13, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2b
	jmp	8f
7:	xorl	%eax, %eax
	jmp	9f
8:	movl	$1, %eax
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the record, or with esi 1 also the enum, called rdi, for who is in the module rdx > eax 1 it is there, 0 it is not; rdx a module that has
 * it and is not seen from there, 0 none */
	.type	rk_there, @function
rk_there:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movq	%rdi, %r12
	movq	%rdx, %r13
	movl	%esi, %ebp
	xorl	%r15d, %r15d
	xorl	%r14d, %r14d
1:	cmpl	nrecs(%rip), %r14d
	jge	3f
	movq	%r14, %rbx
	shlq	$5, %rbx
	addq	recs(%rip), %rbx
	movq	(%rbx), %rdi
	movq	%r14, %rbx
	shlq	$4, %rbx
	addq	$8, %rbx
	addq	rk_rec(%rip), %rbx
	call	5f
	incq	%r14
	jmp	1b
3:	testl	%ebp, %ebp
	je	7f
	xorl	%r14d, %r14d
4:	cmpl	nenums(%rip), %r14d
	jge	7f
	leaq	(%r14,%r14,2), %rbx
	shlq	$3, %rbx
	addq	enums(%rip), %rbx
	movq	(%rbx), %rdi
	movq	%r14, %rbx
	shlq	$4, %rbx
	addq	rk_enum(%rip), %rbx
	call	5f
	incq	%r14
	jmp	4b
5:	subq	$8, %rsp			/* one called rdi, of the module (rbx) */
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	6f
	movq	%r13, %rdi
	movq	(%rbx), %rsi
	call	rk_sees
	testl	%eax, %eax
	jne	8f
	movq	(%rbx), %r15
6:	addq	$8, %rsp
	ret
7:	xorl	%eax, %eax
	jmp	9f
8:	addq	$16, %rsp			/* found, inside of the call */
	movl	$1, %eax
9:	movq	%r15, %rdx
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* is rdi in the list of texts rsi, that an empty one ends? > eax */
	.globl	rk_in
	.type	rk_in, @function
rk_in:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %r12
	movq	%rsi, %rbx
1:	xorl	%eax, %eax
	cmpb	$0, (%rbx)
	je	9f
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	8f
	movq	%rbx, %rdi
	call	strlen@PLT
	leaq	1(%rbx,%rax), %rbx
	jmp	1b
8:	movl	$1, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* the number from rdi to rsi, that is written in the text rdx, line ecx, is one of 64 bits, or ends the program (E323). 9223372036854775808 is
 * only right after the - of -9223372036854775808, that is one */
	.globl	surf_whole
	.type	surf_whole, @function
surf_whole:
	pushq	%rbx
	movq	%rdi, %r8
	movq	%rdx, %r9
	xorl	%eax, %eax
	movl	$10, %r10d
1:	cmpq	%rsi, %r8
	jae	2f
	movzbl	(%r8), %r11d
	subl	$'0', %r11d
	incq	%r8
	mulq	%r10
	jo	8f
	addq	%r11, %rax
	jc	8f
	jmp	1b
2:	testq	%rax, %rax
	jns	9f
	movabsq	$-9223372036854775808, %rdx
	cmpq	%rdx, %rax
	jne	8f
	movq	%rdi, %r8			/* is there a - before it, and nothing that it is taken from? */
	call	7f
	cmpl	$'-', %eax
	jne	8f
	call	7f
	leal	-'0'(%rax), %edx
	cmpl	$9, %edx
	jbe	8f
	cmpl	$'_', %eax
	je	8f
	cmpl	$')', %eax
	je	8f
	cmpl	$']', %eax
	je	8f
	cmpl	$'}', %eax
	je	8f
	orl	$32, %eax
	subl	$'a', %eax
	cmpl	$25, %eax
	jbe	8f
9:	popq	%rbx
	ret
7:	cmpq	%r9, %r8			/* the letter before r8 that is no space > eax */
	movl	$0, %eax
	jbe	71f
	decq	%r8
	movzbl	(%r8), %eax
	cmpl	$' ', %eax
	je	7b
71:	ret
8:	movl	%esi, %edx
	subl	%edi, %edx
	movl	%ecx, %esi
	leaq	rk_toobig(%rip), %rdi
	call	mist_die
	jmp	9b

/* What is inside of something else is read, checked and made code by functions that call themselves, so there is a limit (E324) before the stack
 * ends: ( and [ count 1, each operation of a chain 1 (a+b+c is two), | 3 and { 15, that needs that much more of it. A new expression begins
 * where two values are one after the other, and after , : := and = */
	.globl	surf_deep
	.type	surf_deep, @function
surf_deep:
	pushq	%rbx
	leaq	sd_kinds(%rip), %r8
	leaq	sd_open(%rip), %r9		/* how much there was before each one that is open */
	leaq	sd_begin(%rip), %r10
	movq	toks(%rip), %rdi
	movl	tok_n(%rip), %ecx
	xorl	%eax, %eax			/* how much there is */
	xorl	%edx, %edx			/* how many are open */
	xorl	%ebx, %ebx			/* how much there was where this expression began */
	xorl	%r11d, %r11d			/* 1 the last one was a value, or the end of one */
1:	decl	%ecx
	js	9f
	movl	(%rdi), %esi
	cmpl	$39, %esi
	ja	7f
	movzbl	(%r8,%rsi), %esi
	testl	%esi, %esi
	je	7f
	testl	$64, %esi			/* a value */
	jne	4f
	cmpl	$33, %esi			/* it closes */
	je	5f
	cmpl	$32, %esi			/* an expression ends */
	je	3f
	btl	$7, %esi
	jc	2f
	addl	%esi, %eax			/* an operation */
	jmp	6f
2:	andl	$127, %esi			/* it opens */
	movl	%eax, (%r9,%rdx,4)
	movl	%ebx, (%r10,%rdx,4)
	incl	%edx
	addl	%esi, %eax
	movl	%eax, %ebx
	jmp	6f
3:	movl	%ebx, %eax
	jmp	7f
4:	testl	%r11d, %r11d
	cmovne	%ebx, %eax
	movl	$1, %r11d
	jmp	8f
5:	movl	$1, %r11d
	testl	%edx, %edx
	je	8f
	decl	%edx
	movl	(%r9,%rdx,4), %eax
	movl	(%r10,%rdx,4), %ebx
	jmp	8f
6:	cmpl	$DEEP, %eax
	ja	10f
7:	xorl	%r11d, %r11d
8:	addq	$32, %rdi
	jmp	1b
9:	popq	%rbx
	ret
10:	movl	24(%rdi), %esi
	leaq	rk_toodeep(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
sd_kinds:	/* by the kind of the piece: 0 nothing, 64 a value, 32 , : := =, 33 ) ] }, 128 it opens and how much, or how much an operation is */
	.byte	0, 64, 64, 64, 128+1, 33, 128+15, 33, 128+1, 33, 32, 32, 32, 1, 0, 0, 0, 64, 1, 0
	.byte	1, 1, 0, 1, 1, 1, 1, 32, 32, 0, 1, 1, 1, 1, 0, 1, 1, 3, 64, 1
	.text
	.local	sd_open, sd_begin
	.comm	sd_open, 4*DEEP+8, 16
	.comm	sd_begin, 4*DEEP+8, 16

/* a function says that it has the effect rdi, that is not io, fs, net, xc nor tui, in the line esi: one that is only said, or it ends the
 * program (E322). > eax 1 it is ffi, 2 state */
	.globl	surf_effect
	.type	surf_effect, @function
surf_effect:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rdi, %r12
	movl	%esi, %ebp
	leaq	rk_effs(%rip), %rsi
	call	rk_in
	testl	%eax, %eax
	je	5f
	xorl	%eax, %eax
	cmpl	$'f'|'f'<<8|'i'<<16, (%r12)
	sete	%al
	cmpl	$'s'|'t'<<8|'a'<<16|'t'<<24, (%r12)	/* /state: 2 */
	jne	9f
	movl	$2, %eax
	jmp	9f
5:	leaq	rk_effs(%rip), %rbx		/* one with one letter that is another one */
	xorl	%r13d, %r13d
1:	cmpb	$0, (%rbx)
	je	2f
	movq	%r12, %rdi
	movq	%rbx, %rsi
	call	rk_far
	cmpl	$1, %eax
	cmovle	%rbx, %r13
	movq	%rbx, %rdi
	call	strlen@PLT
	leaq	1(%rbx,%rax), %rbx
	jmp	1b
2:	movl	%ebp, %esi
	movq	%r12, %rdx
	movq	%r13, %rcx
	leaq	rk_noeff(%rip), %rdi
	testq	%r13, %r13
	jne	3f
	leaq	rk_noeffs(%rip), %rdi
3:	xorl	%eax, %eax
	call	die
9:	addq	$8, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* The function rsi (0 outside of any) uses the name rdi. With ffi_call and the like it can do anything, so it has to say so: /ffi. Who calls
 * that function does not: what the functions of C can do is said once, where they are called */
	.globl	rk_ffi
	.type	rk_ffi, @function
rk_ffi:
	cmpl	$'f'|'f'<<8|'i'<<16|'_'<<24, (%rdi)
	jne	9f
	testq	%rsi, %rsi
	je	9f
	testb	$1, 45(%rsi)
	jne	9f
	pushq	%rbx
	movq	%rdi, %rbx
	leaq	rk_ffis(%rip), %rsi
	call	rk_in
	testl	%eax, %eax
	movq	%rbx, %rsi
	popq	%rbx
	je	9f
	leaq	rk_noffi(%rip), %rdi
	xorl	%eax, %eax
	subq	$8, %rsp
	call	die
9:	ret

/* how many letters have to be changed, put or taken away to make rsi of rdi > eax; big and small letters are the same. 99 for long names */
	.type	rk_far, @function
rk_far:
	pushq	%rbx
	pushq	%r12
	leaq	rk_line(%rip), %r8		/* of rsi, how far each start of it is from what was seen of rdi */
	xorl	%ecx, %ecx
1:	cmpq	$64, %rcx
	jae	8f
	movb	%cl, (%r8,%rcx)
	cmpb	$0, (%rsi,%rcx)
	leaq	1(%rcx), %rcx
	jne	1b
	xorl	%r9d, %r9d			/* the place in rdi */
2:	movzbl	(%rdi,%r9), %eax
	testl	%eax, %eax
	je	7f
	incq	%r9
	cmpq	$64, %r9
	jae	8f
	orl	$32, %eax
	movl	%r9d, %r10d			/* left of the new line */
	leal	-1(%r9), %r11d			/* what was up and left */
	movb	%r9b, (%r8)
	xorl	%ecx, %ecx
3:	movzbl	(%rsi,%rcx), %edx
	testl	%edx, %edx
	je	2b
	orl	$32, %edx
	incq	%rcx
	movzbl	(%r8,%rcx), %ebx		/* up */
	xorl	%r12d, %r12d
	cmpl	%eax, %edx
	setne	%r12b
	addl	%r11d, %r12d
	movl	%ebx, %r11d
	incl	%ebx
	cmpl	%ebx, %r12d
	cmovg	%ebx, %r12d
	incl	%r10d
	cmpl	%r10d, %r12d
	cmovg	%r10d, %r12d
	movl	%r12d, %r10d
	movb	%r12b, (%r8,%rcx)
	jmp	3b
7:	movl	%r9d, %eax
	cmpb	$0, (%rsi)
	je	9f
	xorl	%ecx, %ecx
71:	cmpb	$0, (%rsi,%rcx)
	leaq	1(%rcx), %rcx
	jne	71b
	movzbl	-1(%r8,%rcx), %eax
	jmp	9f
8:	movl	$99, %eax
9:	popq	%r12
	popq	%rbx
	ret

/* the name of a type that is like rdi, for who is in the module rdx: esi 0 only records, 1 all of them > rax, 0 none is like it */
	.type	rk_like, @function
rk_like:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movq	%rdi, %r12
	movq	%rdx, 8(%rsp)
	movl	%esi, (%rsp)
	xorl	%r15d, %r15d
	call	strlen@PLT
	leal	2(%rax), %eax			/* a third of its letters may be wrong */
	xorl	%edx, %edx
	movl	$3, %ecx
	divl	%ecx
	leal	1(%rax), %ebp			/* less than this */
	xorl	%r14d, %r14d
1:	cmpl	nrecs(%rip), %r14d
	jge	2f
	movq	%r14, %r13
	shlq	$5, %r13
	addq	recs(%rip), %r13
	movq	%r14, %rax
	shlq	$4, %rax
	addq	rk_rec(%rip), %rax
	movq	8(%rax), %rsi
	movq	(%r13), %r13
	call	7f
	incq	%r14
	jmp	1b
2:	cmpl	$0, (%rsp)
	je	9f
	xorl	%r14d, %r14d
3:	cmpl	nenums(%rip), %r14d
	jge	4f
	leaq	(%r14,%r14,2), %r13
	shlq	$3, %r13
	addq	enums(%rip), %r13
	movq	%r14, %rax
	shlq	$4, %rax
	addq	rk_enum(%rip), %rax
	movq	(%rax), %rsi
	movq	(%r13), %r13
	call	7f
	incq	%r14
	jmp	3b
4:	leaq	rk_lang(%rip), %r13
5:	cmpb	$0, (%r13)
	je	9f
	call	8f
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	1(%r13,%rax), %r13
	jmp	5b
7:	subq	$8, %rsp			/* r13, of the module rsi */
	movq	16+8(%rsp), %rdi
	call	rk_sees
	addq	$8, %rsp
	testl	%eax, %eax
	je	81f
8:	subq	$8, %rsp
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	rk_far
	movl	%eax, %ebx
	addq	$8, %rsp
	cmpl	%ebp, %ebx
	jge	81f
	subq	$8, %rsp			/* are all of the letters of the longer one others? */
	movq	%r13, %rdi
	call	strlen@PLT
	cmpl	%eax, %ebx
	jl	82f
	movq	%r12, %rdi
	call	strlen@PLT
	cmpl	%eax, %ebx
82:	leaq	8(%rsp), %rsp
	jge	81f
	movl	%ebx, %ebp
	movq	%r13, %r15
81:	ret
9:	movq	%r15, %rax
	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* ends the program: from the module rdx, nobody sees a record, or with esi 1 a type, called rdi */
	.type	rk_nobody, @function
rk_nobody:
	andq	$-16, %rsp
	movq	%rdi, %r12
	movl	%esi, %r13d
	movq	%rdx, %r14
	call	rk_there
	movq	%rdx, %rbx
	testq	%rdx, %rdx
	je	1f
	leaq	rk_unseen(%rip), %rdi
	movq	%rbx, %rdx
	movq	%r14, %rcx
	jmp	3f
1:	movq	%r12, %rdi
	movl	%r13d, %esi
	movq	%r14, %rdx
	call	rk_like
	leaq	rk_kindr(%rip), %rdx
	leaq	rk_kindt(%rip), %rcx
	testl	%r13d, %r13d
	cmovne	%rcx, %rdx
	leaq	rk_near(%rip), %rdi
	movq	%rax, %rcx
	testq	%rax, %rax
	jne	2f
	leaq	rk_nothing(%rip), %rdi
	leaq	rk_empty(%rip), %rcx
	leaq	rk_all_ty(%rip), %rax
	testl	%r13d, %r13d
	cmovne	%rax, %rcx
2:	xchgq	%rdx, %r12
	movq	%r12, %rsi
	xorl	%eax, %eax
	call	al_die
3:	movq	%r12, %rsi
	xorl	%eax, %eax
	call	al_die

/* the type rbx has others inside: when it is Option or Result it has one, or two */
rk_kind_two:
	movq	(%rbx), %rdi
	testq	%rdi, %rdi
	je	9f
	leaq	rk_nopt(%rip), %rsi
	call	qcmp
	leaq	rk_one(%rip), %rcx
	movq	16(%rbx), %rdx
	movq	24(%rdx), %rdx
	testl	%eax, %eax
	je	1f
	movq	(%rbx), %rdi
	leaq	rk_nres(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	9f
	leaq	rk_two(%rip), %rcx
	movq	16(%rbx), %rdx
	movq	24(%rdx), %rdx
	testq	%rdx, %rdx
	je	2f
	movq	24(%rdx), %rdx
1:	testq	%rdx, %rdx
	je	9f
2:	pushq	%rcx
	movq	(%rbx), %rdi			/* one of the program with that name has what it says */
	movl	$1, %esi
	movq	%r12, %rdx
	call	rk_there
	popq	%rdi
	testl	%eax, %eax
	jne	9f
	movl	8(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	xorl	%eax, %eax
	call	al_die
9:	ret

/* each name of the type rdi, that is written in the module rsi, is of something */
	.type	rk_names, @function
rk_names:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
1:	testq	%rbx, %rbx
	je	9f
	movq	(%rbx), %rdi
	testq	%rdi, %rdi
	je	2f
	leaq	rk_fnt(%rip), %rax
	cmpq	%rax, %rdi
	je	3f
	cmpq	$0, 16(%rbx)			/* Fn[I,I] */
	je	11f
	leaq	rk_fnw(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	11f
	movl	8(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	leaq	rk_fnhow(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
11:	movq	(%rbx), %rdi
	leaq	rk_lang(%rip), %rsi
	call	rk_in
	testl	%eax, %eax
	jne	2f
	movq	(%rbx), %rdi
	movl	$1, %esi
	movq	%r12, %rdx
	call	rk_there
	testl	%eax, %eax
	jne	2f
	movl	8(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	movq	(%rbx), %rdi
	movl	$1, %esi
	movq	%r12, %rdx
	call	rk_nobody
2:	movq	(%rbx), %rdi			/* V[S,path]: for what somebody looked at it, that is no type (marks.S) */
	testq	%rdi, %rdi
	je	3f
	cmpw	$'V', (%rdi)
	jne	3f
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	32f
	movq	24(%rdi), %rax
	testq	%rax, %rax
	je	32f
	movq	%rax, (%rsp)
	movq	%rbx, %rdi
	call	mk_use
	movq	(%rsp), %rcx
	testl	%eax, %eax
	je	4f
	cmpq	$0, 24(%rcx)
	jne	4f
	movq	16(%rbx), %rdi
	movq	$0, 24(%rdi)
	movq	%r12, %rsi
	call	rk_names
	movq	16(%rbx), %rdi
	movq	(%rsp), %rax
	movq	%rax, 24(%rdi)
	jmp	31f
3:	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	31f
	movq	%r12, %rsi
	call	rk_names
	call	rk_kind_two
31:	movq	24(%rbx), %rbx
	jmp	1b
32:	movq	(%rbx), %rdi			/* V, V[S]: one of the program, or nobody knows for what (E343) */
	movl	$1, %esi
	movq	%r12, %rdx
	call	rk_there
	testl	%eax, %eax
	jne	3b
	movl	8(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	leaq	mk_nofor(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
4:	movl	8(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	movq	(%rcx), %rsi
	leaq	mk_nouse(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* ---- names that are there twice (E315) -------------------------------------------------------------------------------------------------- */

/* the name rsi of the kind rdi (a text) is at rdx, and again at ecx: file and line. Ends the program */
	.type	rk_again, @function
rk_again:
	andq	$-16, %rsp
	movq	%rdi, %r12
	movq	%rsi, %r13
	movl	%ecx, chk_loc(%rip)
	movl	%edx, %edi
	call	dbg_unpack
	movl	%edx, %r8d
	movq	%rax, %rcx
	movq	%r12, %rsi
	movq	%r13, %rdx
	leaq	rk_double(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* are the names rdi and rsi, of the modules rdx and rcx and at the lines r8d and r9d, the same one twice? A file that was read twice, as a.lyn
 * and ./a.lyn, says the same twice and nothing is wrong > eax */
	.type	rk_same, @function
rk_same:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdx, %rbx
	movq	%rcx, %r12
	movl	%r8d, %r13d
	movl	%r9d, %r14d
	call	qcmp
	testl	%eax, %eax
	jne	8f
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
	movl	%r13d, %eax
	xorl	%r14d, %eax
	shrl	$20, %eax
	je	7f
	movl	%r13d, %edi
	call	rk_base
	movq	%rax, %rbx
	movl	%r14d, %edi
	call	rk_base
	movq	%rax, %rdi
	movq	%rbx, %rsi
	call	qcmp
	testl	%eax, %eax
	je	8f
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
rk_base:					/* the name of the file of the line edi, without its folders > rax */
	subq	$8, %rsp
	call	dbg_unpack
	addq	$8, %rsp
	movq	%rax, %rcx
1:	movzbl	(%rcx), %edx
	incq	%rcx
	cmpl	$'/', %edx
	cmove	%rcx, %rax
	testl	%edx, %edx
	jne	1b
	ret

/* rk_again, and when --check says all of them it comes back: what comes after that is of who has two of them, so it is not looked at */
rk_twice1:
	cmpl	$0, mist_on(%rip)
	je	rk_again
	movl	$1, mist_stop(%rip)
	movl	%ecx, %r8d
	movl	%edx, %ecx
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	leaq	rk_again(%rip), %rdi
	jmp	mist_try

/* two functions, two parameters, two fields, two records or enums */
	.type	rk_twins, @function
rk_twins:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movl	$64, %ebp			/* functions: by their hash, in twice as many places as there are */
1:	addl	%ebp, %ebp
	movl	nfns(%rip), %eax
	addl	%eax, %eax
	cmpl	%eax, %ebp
	jbe	1b
	movl	%ebp, %edi
	movl	$4, %esi
	call	fe_calloc
	movq	%rax, (%rsp)
	decl	%ebp
	xorl	%ebx, %ebx
2:	cmpl	nfns(%rip), %ebx
	jge	5f
	leaq	(%rbx,%rbx,2), %r12
	shlq	$5, %r12
	addq	fns(%rip), %r12
	movq	8(%r12), %rdi
	call	rk_hash
	movl	%eax, %r13d
3:	andl	%ebp, %r13d
	movq	(%rsp), %rax
	movslq	(%rax,%r13,4), %r14
	decq	%r14
	js	4f
	leaq	(%r14,%r14,2), %r15
	shlq	$5, %r15
	addq	fns(%rip), %r15
	movq	8(%r15), %rdi
	movq	8(%r12), %rsi
	movq	(%r15), %rdx
	movq	(%r12), %rcx
	movq	rk_fnl(%rip), %rax
	shlq	$4, %r14
	movl	(%rax,%r14), %r8d
	movq	%rbx, %r9
	shlq	$4, %r9
	movl	(%rax,%r9), %r9d
	movl	%r8d, 8(%rsp)
	movl	%r9d, 12(%rsp)
	call	rk_same
	incl	%r13d
	testl	%eax, %eax
	je	3b
	movq	%r12, chk_fn(%rip)
	leaq	rk_tfn(%rip), %rdi
	movq	8(%r12), %rsi
	movl	8(%rsp), %edx
	movl	12(%rsp), %ecx
	call	rk_twice1
	jmp	45f
4:	leal	1(%rbx), %ecx
	movl	%ecx, (%rax,%r13,4)
	/* its parameters; `_` is nobody */
	movq	%rbx, %rax
	shlq	$4, %rax
	addq	rk_fn(%rip), %rax
	movq	(%rax), %r13
	xorl	%r14d, %r14d
41:	cmpl	32(%r12), %r14d
	jge	45f
	xorl	%r15d, %r15d
42:	cmpl	%r14d, %r15d
	jge	44f
	movq	24(%r12), %rcx
	movq	%r14, %rax
	shlq	$4, %rax
	movq	(%rcx,%rax), %rdi
	movq	%r15, %rax
	shlq	$4, %rax
	movq	(%rcx,%rax), %rsi
	cmpw	$'_', (%rdi)
	je	44f
	movzbl	(%rdi), %eax			/* nearly always the first letter tells */
	cmpb	(%rsi), %al
	jne	43f
	call	qcmp
	testl	%eax, %eax
	je	46f
43:	incq	%r15
	jmp	42b
44:	incq	%r14
	jmp	41b
45:	incq	%rbx
	jmp	2b
46:	movq	%r12, chk_fn(%rip)
	leaq	rk_tpar(%rip), %rdi
	movq	24(%r12), %rcx
	movq	%r14, %rax
	shlq	$4, %rax
	movq	(%rcx,%rax), %rsi
	call	8f
	jmp	44b
5:	movq	(%rsp), %rdi
	call	fe_free
	leaq	rk_as(%rip), %rax
	movq	%rax, chk_fn(%rip)
	xorl	%ebx, %ebx			/* records and enums, all in a row: r12 how many are records */
	movslq	nrecs(%rip), %r12
6:	movslq	nenums(%rip), %rax
	addq	%r12, %rax
	cmpq	%rax, %rbx
	jge	7f
	movq	%rbx, %rdi
	call	9f
	movq	%rax, %r13			/* name, module, line */
	movq	%rdx, %r14
	movl	%ecx, 8(%rsp)
	movq	%rax, rk_as+8(%rip)
	movq	%rdx, rk_as(%rip)
	xorl	%r15d, %r15d
61:	cmpq	%rbx, %r15
	jge	63f
	movq	%r15, %rdi
	call	9f
	movl	%ecx, 12(%rsp)
	movl	%ecx, %r8d
	movl	8(%rsp), %r9d
	movq	%rax, %rdi
	movq	%rdx, %rcx
	movq	%r13, %rsi
	movq	%r14, %rdx
	call	rk_same
	testl	%eax, %eax
	jne	62f
	incq	%r15
	jmp	61b
62:	leaq	rk_ttype(%rip), %rdi
	movq	%r13, %rsi
	movl	12(%rsp), %edx
	movl	8(%rsp), %ecx
	call	rk_twice1
63:	cmpq	%r12, %rbx
	jge	68f
	movq	%rbx, %rbp			/* the fields of a record */
	shlq	$5, %rbp
	addq	recs(%rip), %rbp
	xorl	%r14d, %r14d
64:	cmpl	24(%rbp), %r14d
	jge	68f
	xorl	%r15d, %r15d
65:	cmpl	%r14d, %r15d
	jge	67f
	movq	8(%rbp), %rcx
	movq	(%rcx,%r14,8), %rdi
	movq	(%rcx,%r15,8), %rsi
	call	qcmp
	testl	%eax, %eax
	je	66f
	incq	%r15
	jmp	65b
66:	movq	%rbx, %rax
	shlq	$4, %rax
	addq	rk_rec(%rip), %rax
	movq	(%rax), %r13
	leaq	rk_tfield(%rip), %rdi
	movq	8(%rbp), %rcx
	movq	(%rcx,%r14,8), %rsi
	call	8f
67:	incq	%r14
	jmp	64b
68:	incq	%rbx
	jmp	6b
7:	movq	$0, chk_fn(%rip)
	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
8:	addq	rk_d(%rip), %r13		/* the numbers r15 and r14 of what starts at r13 in rk_d: their lines are those of their types */
	shlq	$4, %r15
	movq	(%r13,%r15), %rax
	movl	8(%rax), %edx
	shlq	$4, %r14
	movq	(%r13,%r14), %rax
	movl	8(%rax), %ecx
	jmp	rk_twice1
9:	cmpq	%r12, %rdi			/* the record or enum rdi > rax its name, rdx its module, ecx its line */
	jge	91f
	movq	%rdi, %rax
	shlq	$4, %rax
	movq	rk_recl(%rip), %rcx
	movl	(%rcx,%rax), %ecx
	movq	rk_rec(%rip), %rdx
	movq	8(%rdx,%rax), %rdx
	shlq	$5, %rdi
	addq	recs(%rip), %rdi
	movq	(%rdi), %rax
	ret
91:	subq	%r12, %rdi
	movq	%rdi, %rax
	shlq	$4, %rax
	addq	rk_enum(%rip), %rax
	movq	(%rax), %rdx
	movl	8(%rax), %ecx
	leaq	(%rdi,%rdi,2), %rdi
	shlq	$3, %rdi
	addq	enums(%rip), %rdi
	movq	(%rdi), %rax
	ret

/* the program was read: each type that is written in it exists (E308) */
	.globl	rk_all
	.type	rk_all, @function
rk_all:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	chk_loc(%rip), %r14d
	movslq	nfns(%rip), %rax		/* a command says nothing of its types */
	shlq	$4, %rax
	cmpq	rk_fn+8(%rip), %rax
	jne	9f
	call	rk_learn
	leaq	rk_fh(%rip), %rdi
	movl	$128, %ecx
	xorl	%eax, %eax
	rep stosq
	xorl	%ebp, %ebp
11:	cmpl	nfns(%rip), %ebp
	jge	13f
	leaq	(%rbp,%rbp,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	8(%rax), %rdi
	call	12f
	incq	%rbp
	jmp	11b
12:	call	rk_hash
	andl	$8191, %eax
	leaq	rk_fh(%rip), %rcx
	btsl	%eax, (%rcx)
	ret
13:	xorl	%ebp, %ebp
14:	cmpq	rk_mods+8(%rip), %rbp
	jae	15f
	movq	rk_mods(%rip), %rax
	movq	8(%rax,%rbp), %rdi
	call	12b
	addq	$16, %rbp
	jmp	14b
15:	xorl	%ebp, %ebp
0:	leaq	rk_kinds(%rip), %rdi		/* 0 to 6 */
	movq	%rbp, %rsi
	shlq	$32, %rsi
	orq	$1, %rsi
	xorl	%edx, %edx
	call	rk_put
	incq	%rbp
	cmpq	$7, %rbp
	jb	0b
	call	rk_twins
	xorl	%ebp, %ebp
1:	cmpl	nrecs(%rip), %ebp		/* the fields */
	jge	3f
	movq	%rbp, %r12
	shlq	$5, %r12
	addq	recs(%rip), %r12
	movq	%rbp, %rbx
	shlq	$4, %rbx
	addq	rk_rec(%rip), %rbx
	movq	(%r12), %rax			/* so it is said where: m.P */
	movq	%rax, rk_as+8(%rip)
	movq	8(%rbx), %rax
	movq	%rax, rk_as(%rip)
	leaq	rk_as(%rip), %rax
	movq	%rax, chk_fn(%rip)
	xorl	%r13d, %r13d
2:	cmpl	24(%r12), %r13d
	jge	21f
	movq	%r13, %rax
	shlq	$4, %rax
	addq	(%rbx), %rax
	addq	rk_d(%rip), %rax
	movq	(%rax), %rdi
	movq	8(%rbx), %rsi
	call	rk_names1
	incq	%r13
	jmp	2b
21:	incq	%rbp
	jmp	1b
3:	xorl	%ebp, %ebp
4:	cmpl	nfns(%rip), %ebp
	jge	6f
	leaq	(%rbp,%rbp,2), %r12
	shlq	$5, %r12
	addq	fns(%rip), %r12
	movq	%r12, chk_fn(%rip)
	movq	%rbp, %rbx
	shlq	$4, %rbx
	xorl	%r13d, %r13d
5:	cmpl	32(%r12), %r13d
	jge	51f
	movq	%r13, %rax
	shlq	$4, %rax
	movq	rk_fn(%rip), %rcx
	addq	(%rcx,%rbx), %rax
	addq	rk_d(%rip), %rax
	movq	(%rax), %rdi
	movq	(%r12), %rsi
	call	rk_names1
	incq	%r13
	jmp	5b
51:	movq	rk_fn(%rip), %rcx
	movq	8(%rcx,%rbx), %rdi
	movq	(%r12), %rsi
	call	rk_names1
	incq	%rbp
	jmp	4b
6:	xorl	%ebx, %ebx			/* the ones that are written after a value */
	leaq	rk_as(%rip), %rax
	movq	%rax, chk_fn(%rip)
	leaq	rk_value(%rip), %rax
	movq	%rax, rk_as+8(%rip)
7:	cmpq	rk_asc+8(%rip), %rbx
	jae	8f
	movq	rk_asc(%rip), %rax
	movq	(%rax,%rbx), %rdi
	movq	8(%rax,%rbx), %rsi
	movq	%rsi, rk_as(%rip)
	call	rk_names1
	addq	$16, %rbx
	jmp	7b
8:	xorl	%ebx, %ebx			/* and what the enums carry: rbx which one, r12 its cases, from r13 on in rk_pay */
	xorl	%r13d, %r13d
81:	cmpl	nenums(%rip), %ebx
	jge	89f
	leaq	(%rbx,%rbx,2), %rax
	shlq	$3, %rax
	addq	enums(%rip), %rax
	movq	(%rax), %rcx
	movq	%rcx, rk_as+8(%rip)
	movslq	16(%rax), %r12
	movq	%rbx, %rax
	shlq	$4, %rax
	addq	rk_enum(%rip), %rax
	movq	(%rax), %rax
	movq	%rax, rk_as(%rip)
	incq	%rbx
	testq	%r12, %r12
	je	81b
82:	incq	%r13				/* the first one is of no case */
	decq	%r12
	js	81b
	movq	%r13, %rax
	shlq	$4, %rax
	addq	rk_pay(%rip), %rax
	movq	(%rax), %rdi
	testq	%rdi, %rdi
	je	82b
	movq	rk_as(%rip), %rsi
	call	rk_names1
	jmp	82b
89:	movq	$0, chk_fn(%rip)
	movl	%r14d, chk_loc(%rip)
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* rk_names, of one type: the others are looked at too */
rk_names1:
	cmpl	$0, mist_on(%rip)
	je	rk_names
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	leaq	rk_names(%rip), %rdi
	jmp	mist_try

/* ---- the records of each expression ---------------------------------------------------------------------------------------------------- */

/* the kind that is edi (2 to 5), of esi and edx > eax. One that has more than 15 inside is nobody knows what: so lists that grow end */
	.type	rk_mk, @function
rk_mk:
	xorl	%r8d, %r8d
	cmpl	$4, %edi			/* a record whose T have too much inside: nobody knows what they are */
	jne	0f
	movslq	%edx, %rax
	shlq	$4, %rax
	addq	rk_kinds(%rip), %rax
	movl	12(%rax), %r8d
	incl	%r8d
	cmpl	$15, %r8d
	jbe	1f
	xorl	%edx, %edx
	jmp	1f
0:	cmpl	$10, %edi
	jne	101f
	movslq	%esi, %rax
	shlq	$4, %rax
	addq	rk_kinds(%rip), %rax
	movl	12(%rax), %r8d
	incl	%r8d
	movl	$1, %eax
	cmpl	$15, %r8d
	ja	9f
	jmp	1f
101:	movl	$NESTED, %eax
	btl	%edi, %eax
	jnc	1f
	movq	rk_kinds(%rip), %rcx
	movslq	%esi, %rax
	shlq	$4, %rax
	movl	12(%rcx,%rax), %r8d
	movslq	%edx, %rax
	shlq	$4, %rax
	movl	12(%rcx,%rax), %eax
	cmpl	%eax, %r8d
	cmovb	%eax, %r8d
	incl	%r8d
	movl	$1, %eax
	cmpl	$15, %r8d
	ja	9f
1:	movq	rk_kinds(%rip), %rcx
	movq	rk_kinds+8(%rip), %r9
	addq	%rcx, %r9
	movl	$7, %eax
	addq	$112, %rcx
2:	cmpq	%r9, %rcx
	jae	4f
	cmpl	(%rcx), %edi
	jne	3f
	cmpl	4(%rcx), %esi
	jne	3f
	cmpl	8(%rcx), %edx
	je	9f
3:	addq	$16, %rcx
	incl	%eax
	jmp	2b
4:	pushq	%rax
	movl	%edi, %edi
	shlq	$32, %rsi
	orq	%rdi, %rsi
	shlq	$32, %r8
	movl	%edx, %edx
	orq	%r8, %rdx
	leaq	rk_kinds(%rip), %rdi
	call	rk_put
	popq	%rax
9:	ret

/* the place of the kind edi > rax. Only rax is lost */
rk_at_kind:
	movslq	%edi, %rax
	shlq	$4, %rax
	addq	rk_kinds(%rip), %rax
	ret

/* is the kind edi a record? > ZF. Only rax is lost */
rk_isrec:
	call	rk_at_kind
	cmpl	$4, (%rax)
	ret

/* the type rdi, that is written in the module rsi > eax its kind */
	.type	rk_kind, @function
rk_kind:
	movl	$1, %eax
	testq	%rdi, %rdi
	je	9f
	cmpl	$0, 36(%rdi)			/* one with a T is another one each time */
	jne	0f
	movl	12(%rdi), %eax			/* asked before */
	testl	%eax, %eax
	jne	9f
0:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$1, %eax
	movq	(%rbx), %rdi
	testq	%rdi, %rdi
	jne	0f
	movl	32(%rbx), %ecx			/* T */
	decl	%ecx
	cmpl	$8, %ecx
	jae	8f
	leaq	rk_tnow(%rip), %rdx
	movl	(%rdx,%rcx,4), %ecx
	testl	%ecx, %ecx
	cmovne	%ecx, %eax
	jmp	8f
0:	leaq	rk_fnt(%rip), %rcx
	cmpq	%rcx, %rdi
	je	10f
	cmpb	$0, 1(%rdi)
	jne	5f
	movzbl	(%rdi), %ecx
	cmpl	$'U', %ecx
	je	8f
	incl	%eax
	cmpl	$'I', %ecx
	je	8f
	incl	%eax
	cmpl	$'S', %ecx
	je	8f
	incl	%eax
	cmpl	$'B', %ecx
	je	8f
	incl	%eax
	cmpl	$'F', %ecx
	je	8f
	cmpl	$'L', %ecx
	je	1f
	cmpl	$'M', %ecx
	jne	5f
	cmpq	$0, 16(%rbx)
	jne	2f
	call	rk_of				/* a record that is called M */
	cmpl	$1, %eax
	jne	8f
	movl	$1, %r13d
	jmp	3f
1:	movq	16(%rbx), %rdi
	call	rk_kind
	movl	%eax, %edi
	call	rk_list
	jmp	8f
2:	movq	16(%rbx), %rdi
	call	rk_kind
	movl	%eax, %r13d
	movq	16(%rbx), %rax
	movq	24(%rax), %rdi
	movq	%r12, %rsi
	call	rk_kind
	movl	%eax, %edx
	jmp	4f
3:	movl	$1, %edx
4:	movl	$3, %edi
	movl	%r13d, %esi
	call	rk_mk
	jmp	8f
5:	call	rk_of
	cmpl	$1, %eax
	jne	7f
	movq	(%rbx), %rdi
	movq	%r12, %rsi
	call	rk_enum_of
	cmpl	$1, %eax
	jne	8f
	call	rk_kind_or
	cmpl	$1, %eax
	jne	8f
	movq	(%rbx), %rdi
	leaq	sp_bytes(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	movl	$1, %eax
	jne	8f
	call	rk_bytes
	jmp	8f
7:	movl	%eax, %r13d			/* Box[I]: what is said there of its T */
	movl	%eax, %edi
	call	rk_at_kind
	cmpl	$0, 8(%rax)
	movl	%r13d, %eax
	je	8f
	cmpq	$0, 16(%rbx)
	je	8f
	movl	%r13d, %edi
	call	rk_tn
	movl	%eax, %esi
	movq	16(%rbx), %rdi
	movq	%r12, %rdx
	call	rk_tkinds
	movl	%r13d, %edi
	movl	%eax, %esi
	call	rk_with
8:	cmpl	$0, 36(%rbx)
	jne	81f
	movl	%eax, 12(%rbx)
81:	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
10:	movq	16(%rbx), %rdi			/* Fn(I)>S */
	call	rk_kindu
	pushq	%rax
	xorl	%r13d, %r13d
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	12f
11:	movq	24(%rdi), %rdi
	testq	%rdi, %rdi
	je	12f
	incl	%r13d
	jmp	11b
12:	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	13f
	movq	24(%rdi), %rdi
13:	movl	%r13d, %esi
	movq	%r12, %rdx
	subq	$8, %rsp
	call	rk_tkinds
	addq	$8, %rsp
	popq	%rdi
	movl	%eax, %esi
	movl	%r13d, %edx
	call	rk_fnk
	jmp	8b
/* what is in the box of the kind edi > eax */
rk_inbox:
	call	rk_at_kind
	cmpl	$13, (%rax)
	movl	4(%rax), %eax
	je	1f
	movl	$1, %eax
1:	ret
/* and one thing of what has the kind edi: of a list, of a map, of Bytes > eax, -1 it has none */
rk_ofwhat:
	call	rk_at_kind
	movl	(%rax), %ecx
	cmpl	$2, %ecx
	jne	1f
	movl	4(%rax), %eax
	ret
1:	cmpl	$3, %ecx
	jne	2f
	movl	8(%rax), %eax
	ret
2:	movl	$2, %eax
	cmpl	$12, %ecx
	je	3f
	movl	$-1, %eax
	cmpl	$1, %ecx
	jne	3f
	cmpl	$1, %edi			/* nobody knows it */
	ja	3f
	movl	$1, %eax
3:	ret
/* Bytes > eax its kind */
rk_bytes:
	movl	$12, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	jmp	rk_mk

/* what a function gives, the type rdi of the module rsi > eax its kind, a kind of 11 for U */
rk_kindu:
	testq	%rdi, %rdi
	je	rk_kind
	movq	(%rdi), %rax
	testq	%rax, %rax
	je	rk_kind
	cmpw	$'U', (%rax)
	je	1f
	cmpl	$'U'|'n'<<8|'i'<<16|'t'<<24, (%rax)
	jne	rk_kind
	cmpb	$0, 4(%rax)
	jne	rk_kind
1:	movl	$11, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	jmp	rk_mk
/* a function that gives the kind edi and takes the kinds esi, that are a kind of 9 or 0, edx of them > eax its kind */
rk_fnk:
	pushq	%rdx
	movl	%esi, %edx
	movl	%edi, %esi
	movl	$9, %edi
	call	rk_mk
	popq	%rdx
	movl	%eax, %esi
	movl	$10, %edi
	jmp	rk_mk
/* a function of nobody knows what > eax */
rk_fnany:
	movl	$10, %edi
	movl	$1, %esi
	movl	$-1, %edx
	jmp	rk_mk
/* the kind edi is of 10: what it gives (esi 0), or the thing number esi that it takes, from 1 > eax. 1 when nobody knows */
	.type	rk_fget, @function
rk_fget:
	call	rk_at_kind
	movl	4(%rax), %edi
1:	call	rk_at_kind
	cmpl	$9, (%rax)
	jne	8f
	movl	8(%rax), %edi
	decl	%esi
	jns	1b
	movl	4(%rax), %eax
	testl	%eax, %eax
	jne	9f
8:	movl	$1, %eax
9:	ret
/* what it gives to who calls it > eax */
rk_fout:
	xorl	%esi, %esi
	call	rk_fget
	movl	%eax, %edi
	movl	%eax, %ecx
	call	rk_at_kind
	cmpl	$11, (%rax)
	movl	$1, %eax
	cmovne	%ecx, %eax
	ret
/* the function rdi of the program, as a value > eax its kind */
	.type	rk_fnkind, @function
rk_fnkind:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rdi, %rax
	subq	fns(%rip), %rax
	xorl	%edx, %edx
	movl	$96, %ecx
	divq	%rcx
	shlq	$4, %rax
	cmpq	rk_fn+8(%rip), %rax
	jae	8f
	movl	32(%rbx), %r13d
	cmpl	$12, %r13d			/* more would be too much inside */
	ja	8f
	addq	rk_fn(%rip), %rax
	movq	%rax, %rbp
	xorl	%r12d, %r12d
1:	decl	%r13d
	js	2f
	movslq	%r13d, %rax
	shlq	$4, %rax
	addq	(%rbp), %rax
	addq	rk_d(%rip), %rax
	movq	(%rax), %rdi
	movq	(%rbx), %rsi
	call	rk_kind
	movl	%eax, %esi
	movl	%r12d, %edx
	movl	$9, %edi
	call	rk_mk
	movl	%eax, %r12d
	jmp	1b
2:	movq	8(%rbp), %rdi
	movq	(%rbx), %rsi
	call	rk_kindu
	movl	%eax, %edi
	movl	%r12d, %esi
	movl	32(%rbx), %edx
	call	rk_fnk
	jmp	9f
8:	call	rk_fnany
9:	addq	$8, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
/* is the kind edi a function, of types that are known or not? > ZF. Only rax is lost */
rk_isfn:
	call	rk_at_kind
	cmpl	$6, (%rax)
	je	1f
	cmpl	$10, (%rax)
1:	ret
/* the closure of the kind edi with things of the kinds rsi > eax what it gives, edx 1 it does not work with them. When it does not work with anything, that is
 * said of the closure and not here */
	.type	rk_cbody, @function
rk_cbody:
	pushq	%rbx
	pushq	%r12
	subq	$40, %rsp
	call	rk_at_kind
	movl	4(%rax), %ebx
	movl	8(%rax), %ecx
	shlq	$32, %rcx
	orq	%rcx, %rbx
	movq	%rbx, %rdi
	call	rk_body
	testl	%edx, %edx
	je	9f
	movq	%rsp, %rdi
	movl	$1, %eax
	movl	$8, %ecx
	rep stosl
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	call	rk_body
	xorl	$1, %edx
	movl	$1, %eax
9:	addq	$40, %rsp
	popq	%r12
	popq	%rbx
	ret
/* rk_fits, where a function is declared: edi the value, esi the kind of 10. It takes at least what it will be given, and gives what is wanted */
	.type	rk_fitsf, @function
rk_fitsf:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$32, %rsp			/* the kinds that a closure gets */
	movl	%edi, %ebx
	movl	%esi, %ebp
	movl	rk_num(%rip), %r14d
	call	rk_isfn
	jne	7f
	movq	%rax, %rcx
	movl	%ebp, %edi
	call	rk_at_kind
	movl	8(%rax), %r12d			/* how many */
	testl	%r12d, %r12d
	js	8f
	cmpl	$6, (%rcx)
	je	3f
	cmpl	$-1, 8(%rcx)
	je	8f
	cmpl	8(%rcx), %r12d
	jne	7f
	movl	%r12d, %r13d
1:	testl	%r13d, %r13d
	je	2f
	movl	%ebx, %edi
	movl	%r13d, %esi
	call	rk_fget
	pushq	%rax
	movl	%ebp, %edi
	movl	%r13d, %esi
	call	rk_fget
	movl	%eax, %edi
	popq	%rsi
	call	rk_fits
	testl	%eax, %eax
	je	7f
	decl	%r13d
	jmp	1b
2:	movl	%ebx, %edi
	xorl	%esi, %esi
	call	rk_fget
	jmp	5f
3:	movl	4(%rcx), %eax
	movl	8(%rcx), %r13d
	shlq	$32, %r13
	orq	%rax, %r13
	cmpl	8(%r13), %r12d
	jne	7f
	cmpl	$8, %r12d
	ja	8f
	xorl	%r13d, %r13d
4:	cmpl	%r12d, %r13d
	jge	41f
	movl	%ebp, %edi
	leal	1(%r13), %esi
	call	rk_fget
	movl	%eax, (%rsp,%r13,4)
	incl	%r13d
	jmp	4b
41:	movl	%ebx, %edi
	movq	%rsp, %rsi
	call	rk_cbody
	testl	%edx, %edx
	jne	7f
5:	movl	%eax, %ebx			/* what it gives */
	movl	%ebp, %edi
	xorl	%esi, %esi
	call	rk_fget
	movl	%eax, %ebp
	movl	%eax, %edi
	call	rk_at_kind
	cmpl	$11, (%rax)			/* nobody looks at it */
	je	8f
	movl	%ebx, %edi
	call	rk_at_kind
	cmpl	$11, (%rax)
	jne	51f
	cmpl	$1, %ebp
	ja	7f
	jmp	8f
51:	movl	%ebx, %edi
	movl	%ebp, %esi
	call	rk_fits
	testl	%eax, %eax
	jne	8f
	jmp	71f
7:	movl	%r14d, rk_num(%rip)		/* an I that is not an F is only said of what it gives */
71:	xorl	%eax, %eax
	jmp	9f
8:	movl	$1, %eax
9:	addq	$32, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* how many T the record of the kind edi has > eax */
rk_tn:	call	rk_at_kind
	movl	4(%rax), %eax
	shlq	$4, %rax
	addq	rk_recl(%rip), %rax
	movl	8(%rax), %eax
	ret
/* the types from rdi on, one after another, written in the module rdx, for esi T > eax their kinds, as a record has them. What is not written nobody knows */
	.type	rk_tkinds, @function
rk_tkinds:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	xorl	%eax, %eax
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movq	%rdx, %r13
	testl	%esi, %esi
	jle	9f
	movl	$1, %eax
	testq	%rbx, %rbx
	je	1f
	movq	%rdx, %rsi
	call	rk_kind
	movq	24(%rbx), %rbx
1:	pushq	%rax
	movq	%rbx, %rdi
	leal	-1(%r12), %esi
	movq	%r13, %rdx
	subq	$8, %rsp
	call	rk_tkinds
	addq	$8, %rsp
	popq	%rsi
	movl	%eax, %edx
	movl	$9, %edi
	call	rk_mk
	cmpl	$1, %eax			/* too much inside */
	jne	9f
	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* the record of the kind edi, whose T are the kinds esi > eax */
rk_with:
	movl	%esi, %edx
	call	rk_at_kind
	movl	4(%rax), %esi
	movl	$4, %edi
	jmp	rk_mk
/* rk_bound > eax those kinds, as a record with esi T has them. From the one number edi on */
	.type	rk_bounds, @function
rk_bounds:
	xorl	%eax, %eax
	cmpl	%esi, %edi
	jge	9f
	pushq	%rdi
	incl	%edi
	call	rk_bounds
	popq	%rdi
	pushq	%rsi
	leaq	rk_bound(%rip), %rcx
	movl	(%rcx,%rdi,4), %esi
	movl	%eax, %edx
	movl	$9, %edi
	call	rk_mk
	popq	%rsi
	cmpl	$1, %eax
	jne	9f
	xorl	%eax, %eax
9:	ret
/* rk_bound: nobody knows */
rk_unbound:
	movq	$0, rk_bound(%rip)
	movq	$0, 8+rk_bound(%rip)
	movq	$0, 16+rk_bound(%rip)
	movq	$0, 24+rk_bound(%rip)
	ret

/* a value of the kind esi goes where the type rdi is written, in the module rdx: what it says of the T that the type has goes to rk_bound. A T is one type in
 * all of a call (E310) */
	.type	rk_uni, @function
rk_uni:
	testq	%rdi, %rdi
	je	9f
	cmpl	$0, 36(%rdi)
	je	9f
	testl	%esi, %esi
	je	9f
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %ebp
	movq	%rdx, %r12
	cmpq	$0, (%rbx)
	jne	3f
	movl	32(%rbx), %ecx
	decl	%ecx
	cmpl	$8, %ecx
	jae	8f
	leaq	rk_bound(%rip), %r13
	leaq	(%r13,%rcx,4), %r13
	movl	(%r13), %edi
	testl	%edi, %edi
	je	2f
	movl	rk_num(%rip), %eax
	movl	%eax, (%rsp)
	call	rk_fits
	testl	%eax, %eax
	jne	1f
	movl	(%r13), %esi
	movl	%ebp, %edi
	call	rk_fits
	testl	%eax, %eax
	jne	1f
	cmpl	$6, %ebp			/* 1 and 2.5: any of them */
	ja	4f
	btl	%ebp, rk_nums(%rip)
	jnc	4f
	movl	(%r13), %edi
	cmpl	$6, %edi
	ja	4f
	btl	%edi, rk_nums(%rip)
	jnc	4f
1:	movl	(%rsp), %eax
	movl	%eax, rk_num(%rip)
	movl	(%r13), %edi
	movl	%ebp, %esi
	call	rk_both
	movl	%eax, (%r13)
	jmp	8f
2:	movl	%ebp, (%r13)
	jmp	8f
4:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	8f
	movl	(%r13), %edi
	movl	%ebp, %esi
	call	rk_words
	movq	%rdx, %rcx
	movq	%rax, %rdx
	movq	rk_uname(%rip), %rsi
	leaq	rk_onet(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	jmp	8f
3:	movq	16(%rbx), %rbx
	testq	%rbx, %rbx
	je	8f
	cmpl	$1, %ebp			/* nobody knows it: nor what it has */
	je	7f
	xorl	%r13d, %r13d
	pushq	%rdi
	subq	$8, %rsp
	movq	%r12, %rsi
	call	rk_kind
	addq	$8, %rsp
	popq	%rdi
	cmpl	$1, %eax
	je	7f				/* Tn[T] */
	movl	%eax, %edi
	call	rk_at_kind
	movq	%rax, %rcx
	movl	%ebp, %edi
	call	rk_at_kind
	movl	(%rax), %edx
	cmpl	$10, (%rcx)
	je	10f
	cmpl	(%rcx), %edx
	jne	8f
	cmpl	$4, %edx
	je	5f
	btl	%edx, rk_nested(%rip)
	jnc	8f
	movl	8(%rax), %ebp			/* L[T], M[S,T], Option[T], Result[T,U] */
	movl	4(%rax), %esi
	movq	%rbx, %rdi
	movq	%r12, %rdx
	call	rk_uni
	movq	24(%rbx), %rdi
	movl	%ebp, %esi
	movq	%r12, %rdx
	call	rk_uni
	jmp	8f
5:	movl	4(%rax), %edx			/* Box[T] */
	cmpl	4(%rcx), %edx
	jne	8f
	movl	8(%rax), %ebp
6:	testq	%rbx, %rbx
	je	8f
	testl	%ebp, %ebp
	je	8f
	movl	%ebp, %edi
	call	rk_at_kind
	movl	8(%rax), %ebp
	movl	4(%rax), %esi
	movq	%rbx, %rdi
	movq	%r12, %rdx
	call	rk_uni
	movq	24(%rbx), %rbx
	jmp	6b
7:	testq	%rbx, %rbx
	je	8f
	movl	%ebp, %esi
	movq	%rbx, %rdi
	movq	%r12, %rdx
	call	rk_uni
	movq	24(%rbx), %rbx
	jmp	7b
10:	movl	8(%rcx), %r13d			/* Fn(T)>U: rbx what it gives, and the others after it */
	testl	%r13d, %r13d
	js	8f
	cmpl	$6, %edx
	je	12f
	cmpl	$10, %edx
	jne	8f
	cmpl	8(%rax), %r13d
	jne	8f
	pushq	%rbx
	pushq	$0
11:	movq	24(%rbx), %rbx
	testq	%rbx, %rbx
	je	111f
	incl	(%rsp)
	movl	%ebp, %edi
	movl	(%rsp), %esi
	call	rk_fget
	movl	%eax, %esi
	movq	%rbx, %rdi
	movq	%r12, %rdx
	call	rk_uni
	jmp	11b
111:	popq	%rax
	popq	%rbx
	movl	%ebp, %edi
	call	rk_fout
	movl	%eax, %esi
	jmp	14f
12:	movl	4(%rax), %ecx			/* a closure: what does it give with what is known of T? */
	movl	8(%rax), %edx
	shlq	$32, %rdx
	orq	%rcx, %rdx
	cmpl	8(%rdx), %r13d
	jne	8f
	cmpl	$8, %r13d
	ja	8f
	subq	$48, %rsp
	movl	%r13d, 40(%rsp)
	movq	24(%rbx), %rdi
	xorl	%r13d, %r13d
13:	testq	%rdi, %rdi
	je	131f
	movups	rk_bound(%rip), %xmm0
	movups	16+rk_bound(%rip), %xmm1
	movups	%xmm0, rk_tnow(%rip)
	movups	%xmm1, 16+rk_tnow(%rip)
	pushq	%rdi
	pushq	%rdi
	movq	%r12, %rsi
	call	rk_kind
	call	rk_unbind
	popq	%rdi
	popq	%rdi
	movl	%eax, (%rsp,%r13,4)
	incl	%r13d
	movq	24(%rdi), %rdi
	jmp	13b
131:	movl	%ebp, %edi
	movq	%rsp, %rsi
	call	rk_cbody
	movl	(%rsp), %ecx
	addq	$48, %rsp
	movl	%eax, %esi
	testl	%edx, %edx
	je	14f
	movl	%ecx, rk_gets(%rip)
	movq	rk_uname(%rip), %rsi
	movl	%ebp, %edi
	call	rk_notwith
	jmp	8f
14:	movq	%rbx, %rdi
	movq	%r12, %rdx
	call	rk_uni
8:	addq	$8, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
9:	ret

/* the type rbx, that is written in the module r12: is it Option or Result, that no type of the program is called? > eax its kind, 1 it is not */
rk_kind_or:
	movl	$1, %eax
	movq	(%rbx), %rcx
	cmpl	$'O'|'p'<<8|'t'<<16|'i'<<24, (%rcx)
	je	1f
	cmpl	$'R'|'e'<<8|'s'<<16|'u'<<24, (%rcx)
	jne	9f
	cmpw	$'l'|'t'<<8, 4(%rcx)
	jne	9f
	cmpb	$0, 6(%rcx)
	jne	9f
	pushq	$8
	jmp	2f
1:	cmpw	$'o'|'n'<<8, 4(%rcx)
	jne	9f
	cmpb	$0, 6(%rcx)
	jne	9f
	pushq	$7
2:	pushq	$1				/* its two types, that may not be written */
	pushq	$1
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	3f
	movq	%r12, %rsi
	call	rk_kind
	movq	%rax, 8(%rsp)
	movq	16(%rbx), %rdi
	movq	24(%rdi), %rdi
	testq	%rdi, %rdi
	je	3f
	movq	%r12, %rsi
	call	rk_kind
	movq	%rax, (%rsp)
3:	popq	%rdx
	popq	%rsi
	popq	%rdi
	cmpl	$7, %edi
	jne	rk_mk
	xorl	%edx, %edx
	jmp	rk_mk
9:	cmpl	$'B'|'o'<<8|'x'<<16, (%rcx)
	jne	92f
	pushq	$13
	jmp	2b
92:	cmpw	$'F'|'n'<<8, (%rcx)
	jne	91f
	cmpb	$0, 2(%rcx)
	je	rk_fnany
91:	ret

/* the enum called rdi, that is written in the module rsi > eax its kind, when there is only one */
	.type	rk_enum_of, @function
rk_enum_of:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	movq	%rsi, %r13
	movl	$1, %ebp
	xorl	%ebx, %ebx
1:	cmpl	nenums(%rip), %ebx
	jge	9f
	leaq	(%rbx,%rbx,2), %rax
	shlq	$3, %rax
	addq	enums(%rip), %rax
	movq	(%rax), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2f
	movq	%rbx, %rax
	shlq	$4, %rax
	addq	rk_enum(%rip), %rax
	movq	(%rax), %rsi
	movq	%r13, %rdi
	call	rk_sees
	testl	%eax, %eax
	je	2f
	cmpl	$1, %ebp
	movl	$1, %ebp
	jne	9f
	movl	$5, %edi
	movl	%ebx, %esi
	xorl	%edx, %edx
	call	rk_mk
	movl	%eax, %ebp
2:	incq	%rbx
	jmp	1b
9:	movl	%ebp, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* rdi the name of a record, rsi the module where that is written > eax its kind. The one of that module; of those that it sees, only when
 * there is one with that name. rsi 0: of all of them */
	.type	rk_of, @function
rk_of:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movq	%rdi, %r12
	movq	%rsi, %r13
	movl	$1, %eax
	testq	%rdi, %rdi
	je	9f
	movslq	nrecs(%rip), %rcx
	shlq	$4, %rcx
	cmpq	%rcx, rk_rec+8(%rip)
	jne	9f
	movq	$-1, %rbx			/* the one of the module, and of the others: -1 none, -2 more than one */
	movq	$-1, %rbp
	xorl	%r14d, %r14d
1:	cmpl	nrecs(%rip), %r14d
	jge	5f
	movq	%r14, %r15
	shlq	$5, %r15
	addq	recs(%rip), %r15
	movq	(%r15), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	4f
	testq	%r13, %r13
	je	3f
	movq	%r14, %r15
	shlq	$4, %r15
	addq	rk_rec(%rip), %r15
	movq	8(%r15), %rdi
	movq	%r13, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2f
	cmpq	$-1, %rbx
	movq	$-2, %rbx
	jne	4f
	movq	%r14, %rbx
	jmp	4f
2:	movq	%r13, %rdi
	movq	8(%r15), %rsi
	call	rk_sees
	testl	%eax, %eax
	je	4f
3:	cmpq	$-1, %rbp
	movq	$-2, %rbp
	jne	4f
	movq	%r14, %rbp
4:	incq	%r14
	jmp	1b
5:	cmpq	$-1, %rbx
	cmove	%rbp, %rbx
	movl	$1, %eax
	testq	%rbx, %rbx
	js	9f
	xorl	%edi, %edi			/* nobody knows what its T are */
	movl	%ebx, %eax
	shlq	$4, %rax
	addq	rk_recl(%rip), %rax
	movl	8(%rax), %esi
	xorl	%edx, %edx
	call	rk_tkinds
	movl	%eax, %edx
	movl	$4, %edi
	movl	%ebx, %esi
	call	rk_mk
9:	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the record of the kind edi, that is one > rax, 32 bytes: name, fields, types, how many */
rk_row:	call	rk_at_kind
	movl	4(%rax), %eax
	shlq	$5, %rax
	addq	recs(%rip), %rax
	ret

/* the field called rsi of the kind edi, that is a record > eax its number, -1 it has none */
	.type	rk_field, @function
rk_field:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rsi, %r12
	call	rk_row
	movq	%rax, %rbx
	xorl	%r13d, %r13d
1:	cmpl	24(%rbx), %r13d
	jge	8f
	movq	8(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	9f
	incq	%r13
	jmp	1b
8:	movl	$-1, %r13d
9:	movl	%r13d, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the kind of the field number esi of the kind edi */
rk_inside:
	call	rk_at_kind
	movl	8(%rax), %edx
	testl	%edx, %edx
	jne	1f
	call	2f
	jmp	rk_kind
1:	pushq	%rax				/* its T are what the kind says */
	leaq	rk_tnow(%rip), %rcx
11:	testl	%edx, %edx
	je	12f
	movl	%edx, %edi
	call	rk_at_kind
	movl	8(%rax), %edx
	movl	4(%rax), %eax
	movl	%eax, (%rcx)
	addq	$4, %rcx
	jmp	11b
12:	popq	%rax
	call	2f
	call	rk_kind
	jmp	rk_unbind
2:	movl	4(%rax), %edi
	shlq	$4, %rdi
	addq	rk_rec(%rip), %rdi
	movq	8(%rdi), %rcx
	movslq	%esi, %rax
	shlq	$4, %rax
	addq	(%rdi), %rax
	addq	rk_d(%rip), %rax
	movq	(%rax), %rdi
	movq	%rcx, %rsi
	ret
/* rk_tnow: nobody knows. Only rcx is lost */
rk_unbind:
	xorl	%ecx, %ecx
	movq	%rcx, rk_tnow(%rip)
	movq	%rcx, 8+rk_tnow(%rip)
	movq	%rcx, 16+rk_tnow(%rip)
	movq	%rcx, 24+rk_tnow(%rip)
	ret

/* the function called P.m, for the record, or the type, called rdi and m rsi > rax, 0 there is none */
	.type	rk_method, @function
rk_method:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	call	strlen@PLT
	movq	%rax, %r13
	movq	%r12, %rdi
	call	strlen@PLT
	leaq	2(%r13,%rax), %rdi
	call	al_aalloc
	xchgq	%rax, %r13
	movq	%rbx, %rsi
	movq	%r13, %rdi
	movq	%rax, %rcx
	rep movsb
	movb	$'.', (%rdi)
	incq	%rdi
	movq	%r12, %rsi
	call	strcpy@PLT
	movq	%r13, %rdi
	call	find_fn
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* what the function rdi says that it gives > eax its kind */
rk_gives:
	movq	%rdi, %rax
	movq	(%rdi), %r8
	subq	fns(%rip), %rax
	xorl	%edx, %edx
	movl	$96, %ecx
	divq	%rcx
	shlq	$4, %rax
	addq	rk_fn(%rip), %rax
	movq	8(%rax), %rdi
	movq	%r8, %rsi
	testq	%rdi, %rdi
	je	rk_kind
	cmpl	$0, 36(%rdi)
	je	rk_kind
	movups	rk_bound(%rip), %xmm0		/* what this call said of its T */
	movups	16+rk_bound(%rip), %xmm1
	movups	%xmm0, rk_tnow(%rip)
	movups	%xmm1, 16+rk_tnow(%rip)
	call	rk_unbound
	call	rk_kind
	jmp	rk_unbind

/* the name rdi > eax its hash. Only rax rcx rdx are lost */
	.globl	rk_hash
rk_hash:
	movl	$5381, %eax
	movq	%rdi, %rcx
1:	movzbl	(%rcx), %edx
	testl	%edx, %edx
	je	2f
	incq	%rcx
	imull	$33, %eax, %eax
	addl	%edx, %eax
	jmp	1b
2:	movl	%eax, %edx
	shrl	$10, %edx
	xorl	%edx, %eax
	ret

/* the variable called rdi > eax its number, -1 none, and then ecx its place in rk_vh */
	.type	rk_var, @function
rk_var:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %r12
	call	rk_hash
	movl	%eax, %ebx
1:	andl	$RKH-1, %ebx
	leaq	rk_vh(%rip), %rax
	movzwl	(%rax,%rbx,2), %eax
	decl	%eax
	js	2f
	movl	%eax, (%rsp)
	leaq	rk_vn(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	movl	(%rsp), %eax
	je	2f
	incl	%ebx
	jmp	1b
2:	movl	%ebx, %ecx
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* the function rdi of the language, that gives always the same kind or one that depends on a list > eax its letter in rk_known, 0 it is not there */
	.type	rk_knows, @function
rk_knows:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %r12
	call	rk_hash
	movl	%eax, %ebx
1:	andl	$RKK-1, %ebx
	leaq	rk_kh(%rip), %rax
	movq	(%rax,%rbx,8), %rdi
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	2f
	movq	%r12, %rsi
	call	qcmp
	incl	%ebx
	testl	%eax, %eax
	jne	1b
	decl	%ebx
	leaq	rk_kh(%rip), %rax
	movq	(%rax,%rbx,8), %rax
	movzbl	-1(%rax), %eax
2:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* fills rk_sh */
	.type	rk_sigs_in, @function
rk_sigs_in:
	movl	$-1, rk_asked(%rip)
	leaq	rk_sigs(%rip), %r10
41:	cmpb	$0, (%r10)
	je	45f
	movq	%r10, %r9
42:	incq	%r10
	cmpb	$0, -1(%r10)
	jne	42b
43:	cmpb	$0, (%r10)
	leaq	1(%r10), %r10
	je	41b
	leaq	-1(%r10), %rdi
	call	rk_hash
	leaq	1(%rcx), %r10
	leaq	rk_sh(%rip), %rcx
44:	andl	$RKS-1, %eax
	movq	%rax, %rdx
	shlq	$4, %rdx
	addq	%rcx, %rdx
	incl	%eax
	cmpq	$0, (%rdx)
	jne	44b
	movq	%rdi, (%rdx)
	movq	%r9, 8(%rdx)
	jmp	43b
45:	ret

/* what the function rdi of the language takes: a letter for each argument (rk_sigs) > rax, 0 nobody wrote it */
	.globl	rk_sig
	.type	rk_sig, @function
rk_sig:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %r12
	cmpl	$0, rk_asked(%rip)		/* the first times all of them are looked at: a small program ends before the table would be made */
	jl	3f
	incl	rk_asked(%rip)
	cmpl	$8, rk_asked(%rip)
	jbe	4f
	call	rk_sigs_in
3:	movq	%r12, %rdi
	call	rk_hash
	movl	%eax, %ebx
1:	andl	$RKS-1, %ebx
	movq	%rbx, %rax
	shlq	$4, %rax
	leaq	rk_sh(%rip), %rcx
	movq	(%rcx,%rax), %rdi
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	2f
	movq	%r12, %rsi
	call	qcmp
	incl	%ebx
	testl	%eax, %eax
	jne	1b
	decl	%ebx
	movq	%rbx, %rax
	shlq	$4, %rax
	leaq	rk_sh(%rip), %rcx
	movq	8(%rcx,%rax), %rax
2:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
4:	leaq	rk_sigs(%rip), %rbx
	movzbl	(%r12), %r8d
41:	xorl	%eax, %eax
	cmpb	$0, (%rbx)
	je	2b
	movq	%rbx, %r9			/* what they take, and the names of who takes that */
42:	incq	%rbx
	cmpb	$0, -1(%rbx)
	jne	42b
43:	movzbl	(%rbx), %eax
	incq	%rbx
	testl	%eax, %eax
	je	41b
	cmpl	%r8d, %eax
	jne	42b
	leaq	-1(%rbx), %rdi
	movq	%r12, %rsi
	pushq	%r8
	pushq	%r9
	call	qcmp
	popq	%r9
	popq	%r8
	testl	%eax, %eax
	jne	42b
	movq	%r9, %rax
	jmp	2b

/* the call rdi of a function of the language, whose arguments are of the kinds rsi: each one of them can be there (E319). What nobody knows is
 * looked at when it runs */
	.type	rk_builtin, @function
rk_builtin:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	24(%rbx), %rdi
	call	rk_sig
	movq	%rax, %r13
	testq	%rax, %rax
	je	9f
	xorl	%r14d, %r14d
1:	cmpl	40(%rbx), %r14d
	jge	9f
	movzbl	(%r13,%r14), %ebp
	testl	%ebp, %ebp
	je	9f
	movl	(%r12,%r14,4), %edi
	incq	%r14
	cmpl	$1, %edi
	jbe	1b
	cmpl	$'.', %ebp
	je	1b
	cmpl	$5, %edi			/* I S B F are their own letters */
	ja	3f
	leaq	rk_lets(%rip), %rsi
2:	movzbl	(%rsi), %eax			/* the letter, and which kinds it is */
	testl	%eax, %eax
	je	7f
	movzbl	1(%rsi), %ecx
	addq	$2, %rsi
	cmpl	%ebp, %eax
	jne	2b
	btl	%edi, %ecx
	jc	1b
	jmp	6f
3:	call	rk_at_kind
	movl	(%rax), %ecx
	cmpl	$10, %ecx
	jne	31f
	movl	$6, %ecx
31:	cmpl	$8, %ecx			/* a Result is as an enum: no function asks for one, and a box has its place */
	jne	311f
	movl	$5, %ecx
311:	cmpl	$13, %ecx
	jne	312f
	movl	$8, %ecx
312:	cmpl	$12, %ecx			/* Bytes: in the place of 9, that no value is */
	jne	36f
	movl	$9, %ecx
36:	addl	$4, %ecx			/* 6 a list  7 a map  8 a record  9 an enum */
	leaq	rk_letc(%rip), %rsi
4:	movzbl	(%rsi), %eax
	testl	%eax, %eax
	je	7f
	movzbl	1(%rsi), %edx
	addq	$2, %rsi
	cmpl	%ebp, %eax
	jne	4b
	subl	$6, %ecx
	btl	%ecx, %edx
	jnc	7f
	cmpl	$'c', %ebp
	jne	1b
	movl	-4(%r12,%r14,4), %edi		/* the closure itself is in its kind: how many does it take? */
	call	rk_at_kind
	movl	8(%rax), %edx
	cmpl	$10, (%rax)
	jne	32f
	testl	%edx, %edx
	js	1b
	jmp	33f
32:	shlq	$32, %rdx
	movl	4(%rax), %eax
	orq	%rax, %rdx
	movl	8(%rdx), %edx
33:	cmpl	$1, %edx
	je	35f
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movq	24(%rbx), %rsi
	leaq	rk_one_of(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
35:	cmpb	$'l', (%r13)			/* list_map, list_filter: does it work with what the list has? */
	jne	1b
	movl	(%r12), %edi
	call	rk_elem
	cmpl	$1, %eax
	jbe	1b
	movl	%eax, rk_gets(%rip)
34:	movl	%eax, %ecx
	pushq	%rcx
	pushq	%rcx
	movl	%eax, %esi
	xorl	%edx, %edx
	movl	$9, %edi
	call	rk_mk
	movl	%eax, %esi
	movl	$1, %edi
	movl	$1, %edx
	call	rk_fnk
	movl	-4(%r12,%r14,4), %edi
	movl	%eax, %esi
	call	rk_fits
	popq	%rcx
	popq	%rcx
	testl	%eax, %eax
	jne	1b
	movl	$5, %eax			/* an I becomes an F where it goes to a function that takes one, when it runs */
	cmpl	$2, %ecx
	je	34b
	movq	24(%rbx), %rsi
	movl	-4(%r12,%r14,4), %edi
	call	rk_notwith
	jmp	9f
6:	cmpl	$'f', %ebp			/* a number that is written is an F there too */
	jne	7f
	cmpl	$2, %edi
	jne	7f
	movq	32(%rbx), %rax
	movq	-8(%rax,%r14,8), %rdi
	call	rk_float
	testl	%eax, %eax
	jne	1b
7:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	-4(%r12,%r14,4), %edi
	leaq	rk_txt(%rip), %rsi
	call	rk_word
	movl	%ebp, %edi
	call	rk_letw
	movq	%rax, %rdx
	movq	24(%rbx), %rsi
	movl	%r14d, %ecx
	leaq	rk_txt(%rip), %r8
	leaq	rk_takes_no(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
/* rsi calls the function of the kind edi with a thing of the kind rk_gets, and it does not work with that (E319) */
rk_notwith:
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	pushq	%rsi
	movl	%edi, %esi
	movl	rk_gets(%rip), %edi
	call	rk_words
	movq	%rdx, %rcx
	movq	%rax, %rdx
	popq	%rsi
	leaq	rk_notw(%rip), %rdi
	xorl	%eax, %eax
	jmp	al_die
9:	ret

/* the letter edi, in words > rax */
	.globl	rk_letw
rk_letw:
	leaq	rk_letn(%rip), %rax
1:	cmpb	%dil, (%rax)
	leaq	1(%rax), %rax
	je	9f
2:	incq	%rax
	cmpb	$0, -1(%rax)
	jne	2b
	cmpb	$0, (%rax)
	jne	1b
9:	ret

/* rk_known > rk_kh, the first time */
rk_learn:
	pushq	%rbx
	leaq	rk_known(%rip), %rbx
	cmpq	$0, rk_learnt(%rip)
	jne	9f
	movq	$1, rk_learnt(%rip)
1:	cmpb	$0, (%rbx)
	je	4f
	leaq	1(%rbx), %rdi
	call	rk_hash
	movq	%rcx, %r8			/* its end */
	leaq	rk_kh(%rip), %rcx
2:	andl	$RKK-1, %eax
	cmpq	$0, (%rcx,%rax,8)
	je	3f
	incl	%eax
	jmp	2b
3:	movq	%rdi, (%rcx,%rax,8)
	leaq	1(%r8), %rbx
	jmp	1b
4:	leaq	rk_core(%rip), %rbx
5:	cmpb	$0, (%rbx)
	je	9f
	movq	%rbx, %rdi
	call	rk_hash
	leaq	1(%rcx), %rbx			/* the next one */
	andl	$8191, %eax
	leaq	rk_ch(%rip), %rcx
	btsl	%eax, (%rcx)
	jmp	5b
9:	popq	%rbx
	ret

/* what the kinds edi and esi have in common > eax */
	.type	rk_both, @function
rk_both:
	movl	%edi, %eax
	cmpl	%esi, %edi
	je	9f
	testl	%esi, %esi
	je	9f
	movl	%esi, %eax
	testl	%edi, %edi
	je	9f
	call	rk_at_kind			/* two lists, or two maps, of different things */
	movq	%rax, %rcx
	movl	%esi, %edi
	call	rk_at_kind
	movl	(%rcx), %edx
	movl	$1, %r8d
	cmpl	$6, %edx			/* two functions: one, of nobody knows what */
	je	101f
	cmpl	$10, %edx
	jne	102f
101:	cmpl	$6, (%rax)
	je	rk_fnany
	cmpl	$10, (%rax)
	je	rk_fnany
102:	cmpl	(%rax), %edx
	jne	8f
	cmpl	$4, %edx			/* two Box, of different things */
	jne	1f
	movl	4(%rcx), %edx
	cmpl	4(%rax), %edx
	jne	8f
	pushq	%rdx
	movl	8(%rcx), %edi
	movl	8(%rax), %esi
	call	rk_both
	popq	%rsi
	movl	%eax, %edx
	movl	$4, %edi
	jmp	rk_mk
1:	btl	%edx, rk_nested(%rip)
	jnc	8f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edx, %ebx
	movl	8(%rcx), %r12d
	movl	8(%rax), %r13d
	movl	4(%rcx), %edi
	movl	4(%rax), %esi
	call	rk_both
	movl	%r12d, %edi
	movl	%r13d, %esi
	movl	%eax, %r12d
	call	rk_both
	movl	%ebx, %edi
	movl	%r12d, %esi
	movl	%eax, %edx
	call	rk_mk
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
8:	movl	%r8d, %eax
9:	ret

/* the kind of a list of things of the kind edi, and of what is in a list of the kind edi > eax */
rk_list:
	movl	%edi, %esi
	movl	$2, %edi
	xorl	%edx, %edx
	jmp	rk_mk
rk_elem:
	movl	%edi, %eax
	testl	%edi, %edi
	je	1f
	call	rk_at_kind
	movl	(%rax), %ecx
	movl	4(%rax), %eax
	cmpl	$2, %ecx
	jne	2f
	cmpl	$6, %eax
	jne	1f
2:	movl	$1, %eax
1:	ret

/* can a value of the kind edi be where the kind esi is declared? > eax. What nobody knows can be. A record can be asked as a map (map_or) */
	.type	rk_fits, @function
rk_fits:
	cmpl	%esi, %edi
	je	8f
	cmpl	$1, %edi
	jbe	8f
	cmpl	$1, %esi
	jbe	8f
	cmpl	$5, %esi			/* an I, that is not written there: rk_bad */
	jne	1f
	cmpl	$2, %edi
	sete	%al
	cmpl	$6, %edi
	sete	%cl
	orb	%cl, %al
	movzbl	%al, %eax
	orl	%eax, rk_num(%rip)
1:	call	rk_at_kind
	movq	%rax, %rcx
	movl	%esi, %edi
	call	rk_at_kind
	movl	(%rcx), %edx
	movl	(%rax), %r8d
	cmpl	$10, %r8d
	je	41f
	cmpl	$6, %r8d			/* as a closure is: any function */
	jne	42f
	cmpl	$10, %edx
	je	8f
	cmpl	$6, %edx
	je	8f
42:	cmpl	$4, %edx
	jne	2f
	cmpl	$3, %r8d
	je	8f
2:	cmpl	%edx, %r8d
	jne	7f
	cmpl	$4, %edx
	jne	3f
	movl	4(%rcx), %r9d			/* the same record: what are its T? */
	cmpl	4(%rax), %r9d
	jne	7f
	movl	8(%rcx), %edi
	movl	8(%rax), %esi
	jmp	rk_fits
3:	btl	%edx, rk_nested(%rip)
	jnc	7f
	pushq	8(%rcx)
	pushq	8(%rax)
	subq	$8, %rsp
	movl	4(%rcx), %edi
	movl	4(%rax), %esi
	call	rk_fits
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	testl	%eax, %eax
	je	7f
	movl	%edi, %edi
	movl	%esi, %esi
	jmp	rk_fits
7:	xorl	%eax, %eax
	ret
8:	movl	$1, %eax
	ret
41:	movq	%rcx, %rdi			/* the kind that it was */
	subq	rk_kinds(%rip), %rdi
	shrq	$4, %rdi
	jmp	rk_fitsf

/* is the expression rdi a whole number that is written: 1, -1, or a sum, a difference or a product of them? > eax 1 it is, rdx the number. Not a
 * division: 1/2 is 0 with I and 0.5 with F */
	.type	rk_const, @function
rk_const:
	movl	(%rdi), %eax
	testl	%eax, %eax
	je	1f
	cmpl	$4, %eax
	jne	8f
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	48(%rbx), %rdi
	call	rk_const
	testl	%eax, %eax
	je	7f
	movq	%rdx, %r12
	movq	56(%rbx), %rdi
	call	rk_const
	testl	%eax, %eax
	je	7f
	movzbl	64(%rbx), %ecx
	movl	$1, %eax
	cmpl	$'+', %ecx
	jne	2f
	addq	%r12, %rdx
	jno	7f
	jmp	6f
2:	cmpl	$'-', %ecx
	jne	3f
	subq	%rdx, %r12
	movq	%r12, %rdx
	jno	7f
	jmp	6f
3:	cmpl	$'*', %ecx
	jne	6f
	imulq	%r12, %rdx
	jno	7f
6:	xorl	%eax, %eax
7:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
1:	movq	8(%rdi), %rdx
	movl	$1, %eax
	ret
8:	xorl	%eax, %eax
	ret

/* the expression rdi is an I where an F is declared. A number that is written there is that F: it is written as one, once all kinds are known
 * > eax 1; 0 it is no such number. One that no F is ends the program (E317) */
	.type	rk_float, @function
rk_float:
	pushq	%rbx
	movq	%rdi, %rbx
	call	rk_const
	testl	%eax, %eax
	je	9f
	orl	$2, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	cvtsi2sdq	%rdx, %xmm0
	movabsq	$0x43e0000000000000, %rcx	/* 2^63 comes back as another one */
	movq	%xmm0, %rax
	cmpq	%rcx, %rax
	je	2f
	cvttsd2siq	%xmm0, %rcx
	cmpq	%rcx, %rdx
	jne	2f
	movl	$9, (%rbx)
	movl	$4, 4(%rbx)
	movq	%rax, 8(%rbx)
	movw	$0, 64(%rbx)
	movl	$1, %eax
9:	popq	%rbx
	ret
2:	movq	%rdx, %rsi
	leaq	rk_exact(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* the expression rdi is of the kind esi: can it be where edx is declared? > eax 0 yes, or the kind that cannot. Of a list that is written there
 * each thing is looked at: [1,"a"] is a list of nobody knows what, and it is no L[I]; [1,2.5] is a L[F] */
	.type	rk_bad, @function
rk_bad:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movl	%edx, %r13d
	xorl	%eax, %eax
	cmpl	%esi, %edx
	je	9f
	cmpl	$1, %edx
	jbe	9f
	cmpl	$5, %edx
	jne	1f
	cmpl	$2, %esi
	jne	3f
	call	rk_float
	testl	%eax, %eax
	je	3f
	jmp	8f
1:	cmpl	$3, (%rbx)			/* Some(1), Ok([1,2]): what is inside */
	jne	11f
	cmpl	$1, 40(%rbx)
	jne	3f
	movl	%r13d, %edi
	call	rk_at_kind
	movl	(%rax), %ecx
	cmpl	$7, %ecx
	jb	3f
	movl	4(%rax), %r14d
	movl	8(%rax), %ebp
	movl	%r12d, %edi
	call	rk_at_kind
	cmpl	(%rax), %ecx
	jne	3f
	movq	24(%rbx), %rdi
	call	rk_core2
	testl	%eax, %eax
	je	3f
	movq	24(%rbx), %rcx
	cmpb	$'E', (%rcx)
	cmove	%ebp, %r14d
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	rk_e
	movl	%eax, %esi
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	movl	%r14d, %edx
	call	rk_bad
	testl	%eax, %eax
	cmovne	%r12d, %eax
	jmp	9f
11:	cmpl	$7, (%rbx)
	jne	3f
	movl	%r13d, %edi
	call	rk_at_kind
	cmpl	$2, (%rax)
	jne	3f
	movl	4(%rax), %r13d
	cmpl	$1, %r13d
	jbe	8f
	xorl	%ebp, %ebp
2:	cmpl	80(%rbx), %ebp
	jge	8f
	movq	72(%rbx), %rax
	movq	(%rax,%rbp,8), %r14
	movq	%r14, %rdi
	call	rk_e
	movq	%r14, %rdi
	movl	%eax, %esi
	movl	%r13d, %edx
	call	rk_bad
	incq	%rbp
	testl	%eax, %eax
	je	2b
	movl	%eax, %edi
	call	rk_list
	jmp	9f
3:	movl	%r12d, %edi
	movl	%r13d, %esi
	call	rk_fits
	testl	%eax, %eax
	movl	%r12d, %eax
	je	9f
	movl	%r12d, %edi
	movl	%r13d, %esi
	call	rk_doubt
	testl	%eax, %eax
	je	8f
	movq	%rbx, %rdi
	movl	%r13d, %esi
	call	rk_later_f
8:	xorl	%eax, %eax
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* is rdi Some, Ok or Err, and no function of the program? > eax */
rk_core2:
	pushq	%rbx
	movq	%rdi, %rbx
	leaq	rk_pn0(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	1f
	movq	%rbx, %rdi
	leaq	rk_pn2(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	1f
	movq	%rbx, %rdi
	leaq	rk_pn3(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	1f
	xorl	%eax, %eax
	popq	%rbx
	ret
1:	movq	%rbx, %rdi
	call	find_fn
	testq	%rax, %rax
	sete	%al
	movzbl	%al, %eax
	popq	%rbx
	ret

rk_advice9:
	pushq	%rcx
	call	rk_advice
	popq	%rcx
	ret
/* are there only numbers in the expression rdi? > eax */
rk_written:
	movl	(%rdi), %eax
	testl	%eax, %eax
	je	1f
	cmpl	$4, %eax
	jne	2f
	pushq	%rdi
	movq	48(%rdi), %rdi
	call	rk_written
	popq	%rdi
	testl	%eax, %eax
	je	2f
	movq	56(%rdi), %rdi
	jmp	rk_written
1:	movl	$1, %eax
	ret
2:	xorl	%eax, %eax
	ret

/* the operation rbx is of the kinds edi and esi: a number that is written beside an F is that F, x*2 and 2<x. Another I is refused in + - * and /
 * (E318); a comparison knows both. Keeps eax */
	.type	rk_mix, @function
rk_mix:
	pushq	%rax
	pushq	%r12
	pushq	%r13
	movq	48(%rbx), %r12			/* the one that is an I */
	movl	%edi, %ecx
	shll	$4, %ecx
	orl	%esi, %ecx
	cmpl	$0x25, %ecx
	je	1f
	cmpl	$0x52, %ecx
	jne	9f
	movq	56(%rbx), %r12
1:	cmpb	$1, 65(%rbx)			/* -x: the 0 is the one that makes -0.0 of 0.0 */
	jne	2f
	orl	$2, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	$9, (%r12)
	movl	$4, 4(%r12)
	movabsq	$-9223372036854775808, %rcx
	movq	%rcx, 8(%r12)
	jmp	9f
2:	movq	%r12, %rdi
	call	rk_float
	testl	%eax, %eax
	jne	9f
	cmpl	$4, (%rbx)
	jne	9f
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movq	%r12, %rdi
	call	rk_written
	movzbl	64(%rbx), %esi
	leaq	rk_apart(%rip), %rdi
	leaq	rk_split(%rip), %rcx
	testl	%eax, %eax
	cmovne	%rcx, %rdi
	xorl	%eax, %eax
	call	al_die
9:	popq	%r13
	popq	%r12
	popq	%rax
	ret

/* the operation rbx is of the kinds esi and edx: + - * / are for numbers (E320), && and || for B, < and > for two numbers or two texts, and ==
 * does not look inside of a list, a map or a record (E321). What nobody knows can be there. Keeps eax */
	.type	rk_ops, @function
rk_ops:
	pushq	%rax
	pushq	%r12
	pushq	%r13
	movl	%esi, %r12d
	movl	%edx, %r13d
	movl	%r12d, %edi
	call	rk_class
	movl	%eax, %r8d
	movl	%r13d, %edi
	call	rk_class			/* r8d one, eax the other */
	movzbl	64(%rbx), %ecx
	cmpl	$4, (%rbx)
	je	3f
	cmpl	$'&', %ecx
	je	2f
	cmpl	$'|', %ecx
	je	2f
	cmpl	$'=', %ecx
	je	1f
	cmpl	$'!', %ecx
	je	1f
	cmpl	$3, %eax			/* < > <= >= */
	jae	7f
	cmpl	$3, %r8d
	jae	7f
	testl	%eax, %eax
	je	9f
	testl	%r8d, %r8d
	je	9f
	cmpl	%eax, %r8d
	jne	7f
	jmp	9f
1:	cmpl	$4, %r8d			/* lists, maps, records and enums: two of the same type */
	jne	12f
	movl	%r12d, %edi
	call	rk_afun_k
	je	8f
12:	movl	%r13d, %edi
	call	rk_afun_k
	je	8f
	movl	%r13d, %edi
	call	rk_class
	testl	%eax, %eax
	je	9f
	testl	%r8d, %r8d
	je	9f
	cmpl	$4, %eax
	je	13f
	cmpl	$4, %r8d
	jne	14f
13:	movl	%r12d, %edi
	movl	%r13d, %esi
	call	rk_alike
	testl	%eax, %eax
	je	7f
	jmp	9f
14:	cmpl	%eax, %r8d
	je	9f
	leal	(%r8,%rax), %ecx
	cmpl	$5, %ecx			/* a B and an S */
	je	7f
	cmpl	$3, %ecx			/* a number and a text */
	je	7f
	cmpl	$4, %ecx			/* a B and a number: is(x)==1 is what is(x) says. Not n==true, and not n is that with false */
	jne	9f
	movq	48(%rbx), %rcx
	cmpl	$8, (%rcx)
	je	7f
	movq	56(%rbx), %rcx
	cmpl	$8, (%rcx)
	je	7f
	jmp	9f
2:	testl	%r8d, %r8d
	je	21f
	cmpl	$3, %r8d
	jne	22f
21:	testl	%eax, %eax
	je	9f
	cmpl	$3, %eax
	je	9f
	movl	%r13d, %r12d
22:	movl	%r12d, %edi
	call	rk_cond
	jmp	9f
3:	cmpl	$1, %r8d
	ja	31f
	cmpl	$1, %eax
	jbe	9f
	movl	%r13d, %r12d
31:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	%r12d, %edi
	movl	%r12d, %esi
	call	rk_words
	movq	%rax, %rdx
	movzbl	64(%rbx), %esi
	leaq	rk_empty(%rip), %rcx
	leaq	rk_join(%rip), %rax
	cmpl	$'+', %esi
	jne	32f
	cmpl	$3, %r12d
	cmove	%rax, %rcx
32:	movl	%r12d, %edi
	call	rk_at_kind
	cmpl	$9, (%rax)			/* an Option or a Result, and no function */
	jae	101f
	cmpl	$7, (%rax)
	leaq	rk_openit(%rip), %rax
	cmovae	%rax, %rcx
101:
	leaq	rk_nonum(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
7:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	%r12d, %edi
	movl	%r13d, %esi
	call	rk_words
	cmpb	$0, 65(%rbx)			/* `not` of something that is no B: nobody wrote a == */
	je	70f
	movq	%rax, %rsi
	movl	%r12d, %edi
	movl	$1, %eax
	call	rk_hint
	call	rk_at_kind
	leaq	rk_nonot(%rip), %rdi
	cmpl	$9, (%rax)
	jae	701f
	cmpl	$7, (%rax)
	leaq	rk_nocond2(%rip), %rax
	cmovae	%rax, %rdi
701:
	xorl	%eax, %eax
	call	al_die
70:	movq	%rdx, %rcx
	movq	%rax, %rdx
	movzbl	64(%rbx), %eax
	leaq	rk_signs(%rip), %rsi		/* the sign as it is written */
71:	cmpb	%al, (%rsi)
	leaq	1(%rsi), %rsi
	je	72f
	addq	$3, %rsi
	jmp	71b
72:	leaq	rk_nocmp(%rip), %rdi
	leaq	rk_noeq(%rip), %rax
	cmpb	$'=', 1(%rsi)			/* == and !=, <= and >= */
	jne	73f
	cmpb	$'=', (%rsi)
	cmove	%rax, %rdi
	cmpb	$'!', (%rsi)
	cmove	%rax, %rdi
73:	xorl	%eax, %eax
	call	al_die
8:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	leaq	rk_nofuns(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
9:	popq	%r13
	popq	%r12
	popq	%rax
	ret
/* is the kind edi a function? > ZF */
rk_afun_k:
	jmp	rk_isfn
/* can values of the kinds edi and esi be equal? > eax: what is of the same type, with an I and an F inside too. What nobody knows can be */
	.type	rk_alike, @function
rk_alike:
	movl	$1, %eax
	cmpl	%edi, %esi
	je	9f
	cmpl	$1, %edi
	jbe	9f
	cmpl	$1, %esi
	jbe	9f
	cmpl	$6, %edi
	ja	1f
	cmpl	$6, %esi
	ja	1f
	btl	%edi, rk_nums(%rip)
	jnc	8f
	btl	%esi, rk_nums(%rip)
	jnc	8f
	ret
1:	call	rk_at_kind
	movq	%rax, %rcx
	movl	%esi, %edi
	call	rk_at_kind
	movl	(%rcx), %r8d
	cmpl	(%rax), %r8d
	jne	8f
	cmpl	$4, %r8d
	jne	2f
	movl	4(%rcx), %r9d			/* the same record: what are its T? */
	cmpl	4(%rax), %r9d
	jne	8f
	movl	8(%rcx), %edi
	movl	8(%rax), %esi
	jmp	rk_alike
2:	btl	%r8d, rk_nested(%rip)
	jnc	8f
	pushq	8(%rcx)
	pushq	8(%rax)
	subq	$8, %rsp
	movl	4(%rcx), %edi
	movl	4(%rax), %esi
	call	rk_alike
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	testl	%eax, %eax
	je	8f
	movl	%edi, %edi
	movl	%esi, %esi
	jmp	rk_alike
8:	xorl	%eax, %eax
9:	ret
/* the kind edi > eax 0 nobody knows  1 a number  2 S  3 B  4 a list, a map, a record, an enum or a function */
rk_class:
	movl	$4, %eax
	cmpl	$6, %edi
	ja	1f
	leaq	rk_classes(%rip), %rax
	movl	%edi, %edi
	movzbl	(%rax,%rdi), %eax
1:	ret
/* the kind edi is a condition: of a ? or a @, or a side of && or || (E321) */
rk_cond:
	cmpl	$1, %edi
	jbe	9f
	cmpl	$4, %edi
	je	9f
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	subq	$8, %rsp
	movl	%edi, %esi
	pushq	%rdi
	pushq	%rdi
	call	rk_words
	popq	%rdi
	popq	%rdi
	movq	%rax, %rsi
	xorl	%eax, %eax
	call	rk_hint
	call	rk_at_kind
	leaq	rk_nocond(%rip), %rdi
	cmpl	$9, (%rax)
	jae	101f
	cmpl	$7, (%rax)
	leaq	rk_nocond2(%rip), %rax
	cmovae	%rax, %rdi
101:
	xorl	%eax, %eax
	call	al_die
9:	ret

/* what is asked of a value of the kind edi, that is no B; eax 1 when it is the other way round > rdx. Only rax, rcx and rdx are lost */
rk_hint:	movl	%eax, %ecx
	leaq	rk_hints(%rip), %rdx
	cmpl	$6, %edi
	ja	1f
	cmpl	$3, %edi
	je	3f
	cmpl	$5, %edi
	je	4f
	jmp	2f
1:	call	rk_at_kind
	movl	(%rax), %eax
	cmpl	$2, %eax
	je	5f
	cmpl	$3, %eax
	je	6f
	jmp	2f
6:	addq	$16, %rdx
5:	addq	$16, %rdx
4:	addq	$16, %rdx
3:	addq	$16, %rdx
2:	testl	%ecx, %ecx
	je	9f
	addq	$5*16, %rdx
9:	ret

/* may there be an I in a value of the kind edi, that nobody could see, where the kind esi has an F: in it, or in what its lists have? > eax. As
 * with json, and with a list that got 1 and 2.5 one after another */
rk_doubt:
	cmpl	$5, %esi
	jne	1f
	xorl	%eax, %eax
	cmpl	$1, %edi
	sete	%al
	ret
1:	xchgl	%edi, %esi
	call	rk_at_kind
	cmpl	$2, (%rax)
	jne	3f
	movl	4(%rax), %ecx
	cmpl	$1, %esi			/* it may be a list of anything */
	je	2f
	movl	%esi, %edi
	call	rk_at_kind
	cmpl	$2, (%rax)
	jne	3f
	movl	4(%rax), %esi
2:	movl	%esi, %edi
	movl	%ecx, %esi
	jmp	rk_doubt
3:	xorl	%eax, %eax
	ret

/* the expression rdi goes where the kind esi is declared, and rk_doubt: once all is known it is written as a call that makes its I be F, when it
 * runs (nat_asf, jit.S). 8 in how many lists they are */
	.type	rk_later_f, @function
rk_later_f:
	orl	$2, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %edi
	xorl	%r12d, %r12d
1:	cmpl	$5, %edi
	je	2f
	call	rk_at_kind
	movl	4(%rax), %edi
	incl	%r12d
	jmp	1b
2:	movl	$96, %edi			/* the expression, and where the only argument is */
	call	al_aalloc
	movq	%rax, %r13
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movl	$11, %ecx
	rep movsq
	movq	%r13, 88(%r13)
	movq	%rbx, %rdi
	xorl	%eax, %eax
	movl	$11, %ecx
	rep stosq
	movl	$3, (%rbx)
	movl	$4, 4(%rbx)
	movl	$5, %eax
	testl	%r12d, %r12d
	cmovne	%eax, %ecx
	je	3f
	movl	%ecx, 4(%rbx)
3:	movq	%r12, 8(%rbx)
	leaq	n_asf(%rip), %rax
	movq	%rax, 24(%rbx)
	leaq	88(%r13), %rax
	movq	%rax, 32(%rbx)
	movl	$1, 40(%rbx)
	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret

/* > r9 what to do, for the end of a message, when it was an I */
rk_advice:
	leaq	rk_empty(%rip), %r9
	leaq	rk_how(%rip), %rcx
	cmpl	$0, rk_num(%rip)
	cmovne	%rcx, %r9
	ret

/* the kind edi, as it is written, goes to rsi, that has 256 bytes > rax its end */
	.type	rk_word, @function
rk_word:
	leaq	120(%rsi), %rdx
rk_word1:					/* no name starts after rdx */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movq	%rsi, %r12
	movq	%rdx, %r13
	call	rk_at_kind
	movl	(%rax), %ecx
	movl	4(%rax), %edx
	cmpq	%r13, %r12
	ja	1f
	cmpl	$1, %ecx
	jne	2f
	cmpl	$6, %ebx
	je	12f
	leaq	rk_letter(%rip), %rcx
	movzbl	(%rcx,%rbx), %eax
	jmp	11f
12:	leaq	rk_mixed(%rip), %rsi
	movl	$48, %ecx
	jmp	6f
1:	movl	$'?', %eax
11:	movb	%al, (%r12)
	incq	%r12
	jmp	9f
2:	cmpl	$13, %ecx
	je	4f
	cmpl	$9, %ecx
	ja	20f
	cmpl	$3, %ecx
	ja	4f
	movb	$'L', (%r12)
	je	3f
	incq	%r12
	cmpl	$1, %edx			/* L of who knows what */
	jbe	9f
	movb	$'[', (%r12)
	incq	%r12
	movl	%edx, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	rk_word1
	movq	%rax, %r12
	movl	$']', %eax
	jmp	11b
3:	movb	$'M', (%r12)
	movb	$'[', 1(%r12)
	leaq	2(%r12), %rsi
	movl	%edx, %edi
	movq	%r13, %rdx
	call	rk_word1
	movq	%rax, %r12
	movb	$',', (%r12)
	movl	%ebx, %edi
	call	rk_at_kind
	movl	8(%rax), %edi
	leaq	1(%r12), %rsi
	movq	%r13, %rdx
	call	rk_word1
	movq	%rax, %r12
	movl	$']', %eax
	jmp	11b
4:	cmpl	$7, %ecx
	jb	46f
	leaq	rk_nopt(%rip), %rsi
	je	45f
	leaq	sp_box(%rip), %rsi
	cmpl	$13, %ecx
	je	45f
	leaq	rk_nres(%rip), %rsi
45:	lodsb
	movb	%al, (%r12)
	incq	%r12
	testb	%al, %al
	jne	45b
	decq	%r12
	movl	%ebx, %edi
	call	rk_at_kind
	movl	8(%rax), %ecx
	orl	%edx, %ecx
	cmpl	$1, %ecx			/* of who knows what */
	jbe	9f
	movb	$'[', (%r12)
	leaq	1(%r12), %rsi
	movl	%edx, %edi
	movq	%r13, %rdx
	call	rk_word1
	movq	%rax, %r12
	movl	%ebx, %edi
	call	rk_at_kind
	movl	8(%rax), %edi
	cmpl	$8, (%rax)
	movl	$']', %eax
	jne	11b
	movb	$',', (%r12)
	leaq	1(%r12), %rsi
	movq	%r13, %rdx
	call	rk_word1
	movq	%rax, %r12
	movl	$']', %eax
	jmp	11b
20:	leaq	sp_bytes(%rip), %rsi
	cmpl	$12, %ecx
	movl	$48, %ecx
	je	6f
	movl	(%rax), %ecx
	movl	$'U', %eax			/* what it gives when it gives nothing */
	cmpl	$10, %ecx
	jne	11b
	movq	rk_kinds(%rip), %rax
	movslq	%ebx, %rcx
	shlq	$4, %rcx
	movl	8(%rax,%rcx), %edx
	leaq	rk_fnw(%rip), %rsi
	movl	$48, %ecx
	testl	%edx, %edx
	js	6f
	movl	$'F'|'n'<<8|'('<<16, (%r12)
	addq	$3, %r12
	pushq	%r14
	pushq	%r15
	movl	%edx, %r15d
	xorl	%r14d, %r14d
21:	cmpl	%r15d, %r14d
	jge	23f
	incl	%r14d
	cmpl	$1, %r14d
	je	22f
	movb	$',', (%r12)
	incq	%r12
22:	movl	%ebx, %edi
	movl	%r14d, %esi
	call	rk_fget
	movl	%eax, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	rk_word1
	movq	%rax, %r12
	jmp	21b
23:	popq	%r15
	popq	%r14
	movw	$')'|'>'<<8, (%r12)
	addq	$2, %r12
	movl	%ebx, %edi
	xorl	%esi, %esi
	call	rk_fget
	movl	%eax, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	rk_word1
	movq	%rax, %r12
	jmp	9f
46:	movslq	%edx, %rdx
	leaq	(%rdx,%rdx,2), %rax
	shlq	$3, %rax
	addq	enums(%rip), %rax
	movq	%rdx, %r8
	shlq	$4, %r8
	cmpl	$5, %ecx
	je	41f
	leaq	rk_afun(%rip), %rsi
	cmpl	$6, %ecx
	movl	$48, %ecx
	je	6f
	movq	%rdx, %rax
	shlq	$5, %rax
	addq	recs(%rip), %rax
	addq	rk_rec(%rip), %r8
	movq	8(%r8), %r8
	jmp	42f
41:	addq	rk_enum(%rip), %r8
	movq	(%r8), %r8
42:	cmpl	$0, rk_full(%rip)
	je	5f
	movl	$48, %ecx			/* its module */
43:	movb	(%r8), %dl
	testb	%dl, %dl
	je	44f
	movb	%dl, (%r12)
	incq	%r12
	incq	%r8
	decl	%ecx
	jne	43b
44:	movb	$'.', (%r12)
	incq	%r12
5:	movq	(%rax), %rsi
	movl	$48, %ecx
6:	lodsb
	testb	%al, %al
	je	7f
	movb	%al, (%r12)
	incq	%r12
	decl	%ecx
	jne	6b
7:	movl	%ebx, %edi			/* Box[I], when somebody knows one of its T */
	call	rk_at_kind
	cmpl	$4, (%rax)
	jne	9f
	movl	8(%rax), %ebx
	movl	%ebx, %edi
71:	testl	%edi, %edi
	je	9f
	call	rk_at_kind
	movl	8(%rax), %edi
	cmpl	$1, 4(%rax)
	jbe	71b
	movb	$'[', %cl
72:	movb	%cl, (%r12)
	incq	%r12
	movl	%ebx, %edi
	call	rk_at_kind
	movl	8(%rax), %ebx
	movl	4(%rax), %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	rk_word1
	movq	%rax, %r12
	movb	$',', %cl
	testl	%ebx, %ebx
	jne	72b
	movb	$']', (%r12)
	incq	%r12
9:	movb	$0, (%r12)
	movq	%r12, %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the kinds edi and esi as they are written > rax, rdx */
	.type	rk_words, @function
rk_words:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
2:	movl	%esi, %ebx
	movl	%edi, %r12d
	leaq	rk_txt(%rip), %rsi
	call	rk_word
	movl	%ebx, %edi
	leaq	rk_txt+256(%rip), %rsi
	call	rk_word
	leaq	rk_txt(%rip), %rdi		/* two with the same name: with their modules */
	leaq	rk_txt+256(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	xorl	$1, rk_full(%rip)
	movl	%r12d, %edi
	movl	%ebx, %esi
	jne	2b
1:	movl	$0, rk_full(%rip)
	movl	%ebx, %edi			/* a closure where the types of a function are written: what is wrong with it */
	call	rk_at_kind
	cmpl	$6, (%rax)
	jne	3f
	movl	%r12d, %edi
	call	rk_at_kind
	cmpl	$10, (%rax)
	jne	3f
	cmpl	$0, 8(%rax)
	js	3f
	movl	%ebx, %edi
	movl	%r12d, %esi
	call	rk_why
3:	leaq	rk_txt(%rip), %rax
	leaq	rk_txt+256(%rip), %rdx
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* the closure of the kind edi cannot be where the kind esi is written: how many it takes, what it does not work with, or what it gives, to the second text
 * of rk_txt */
	.type	rk_why, @function
rk_why:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$32, %rsp
	movl	%edi, %ebx
	movl	%esi, %ebp
	call	rk_at_kind
	movl	4(%rax), %ecx
	movl	8(%rax), %r13d
	shlq	$32, %r13
	orq	%rcx, %r13
	movl	%ebp, %edi
	call	rk_at_kind
	movl	8(%rax), %r12d
	cmpl	8(%r13), %r12d
	je	1f
	leaq	rk_txt+256(%rip), %rdi
	movl	$64, %esi
	leaq	rk_whyn(%rip), %rdx
	movl	8(%r13), %ecx
	xorl	%eax, %eax
	call	al_snprintf
	jmp	9f
1:	cmpl	$8, %r12d
	ja	9f
	xorl	%r14d, %r14d
2:	cmpl	%r12d, %r14d
	jge	3f
	incl	%r14d
	movl	%ebp, %edi
	movl	%r14d, %esi
	call	rk_fget
	movl	%eax, -4(%rsp,%r14,4)
	jmp	2b
3:	movl	%ebx, %edi
	movq	%rsp, %rsi
	call	rk_cbody
	movl	%eax, %ebx
	leaq	rk_whyw(%rip), %rsi
	testl	%edx, %edx
	jne	4f
	leaq	rk_whyg(%rip), %rsi
4:	leaq	rk_txt+256(%rip), %rdi
5:	lodsb
	movb	%al, (%rdi)
	incq	%rdi
	testb	%al, %al
	jne	5b
	leaq	-1(%rdi), %rsi
	testl	%edx, %edx
	jne	6f
	movl	%ebx, %edi
	call	rk_word
	jmp	9f
6:	xorl	%r14d, %r14d
7:	movl	(%rsp,%r14,4), %edi
	call	rk_word
	movq	%rax, %rsi
	incl	%r14d
	cmpl	%r12d, %r14d
	jge	9f
	movb	$',', (%rsi)
	incq	%rsi
	jmp	7b
9:	addq	$32, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the variable rdi gets a value of the kind esi */
	.type	rk_bind, @function
rk_bind:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
	testq	%rdi, %rdi
	je	9f
	call	rk_var
	movslq	%eax, %r13
	testl	%eax, %eax
	jns	1f
	movslq	rk_vc(%rip), %r13
	cmpl	$RKV, %r13d
	jge	9f
	incl	rk_vc(%rip)
	movslq	%ecx, %rcx
	leaq	1(%r13), %rsi
	leaq	rk_vh(%rip), %rax
	movw	%si, (%rax,%rcx,2)
	leaq	rk_vn(%rip), %rax
	movq	%rbx, (%rax,%r13,8)
	leaq	rk_vk(%rip), %rax
	movl	$0, (%rax,%r13,4)
	leaq	rk_vr(%rip), %rax
	movb	$0, (%rax,%r13)
	leaq	rk_dk(%rip), %rax
	movl	$0, (%rax,%r13,4)
	movq	%rbx, %rdi			/* one that is called as a function, or a module: who asked before got that one */
	call	rk_hash
	andl	$8191, %eax
	leaq	rk_fh(%rip), %rcx
	btl	%eax, (%rcx)
	jnc	1f
	movl	$1, rk_new(%rip)
1:	leaq	rk_vk(%rip), %rax
	movl	(%rax,%r13,4), %edi
	movl	%r12d, %esi
	call	rk_both
	leaq	rk_vk(%rip), %rcx
	cmpl	(%rcx,%r13,4), %eax
	je	9f
	movl	%eax, (%rcx,%r13,4)
	leaq	rk_vr(%rip), %rax
	movzbl	(%rax,%r13), %eax
	orl	%eax, rk_new(%rip)
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the variable rdi is made there with the kind esi, or it is a parameter, or of a loop */
rk_make:
	cmpl	$0, rk_trying(%rip)
	jne	rk_bind
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
	call	rk_bind
	testq	%rbx, %rbx
	je	9f
	movq	%rbx, %rdi
	call	rk_var
	movslq	%eax, %rbx
	testl	%eax, %eax
	js	9f
	leaq	rk_dk(%rip), %rcx
	movl	(%rcx,%rbx,4), %edi
	testl	%edi, %edi
	jne	1f
	leaq	rk_dl(%rip), %rcx
	movl	chk_loc(%rip), %eax
	movl	%eax, (%rcx,%rbx,4)
1:	movl	%r12d, %esi
	call	rk_both
	leaq	rk_dk(%rip), %rcx
	movl	%eax, (%rcx,%rbx,4)
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* is a value of the kind esi of the type that a variable of the kind edi has? > eax. What nobody knows is */
rk_same_ty:
	movl	$1, %eax
	cmpl	%edi, %esi
	je	9f
	cmpl	$1, %edi
	jbe	9f
	cmpl	$1, %esi
	jbe	9f
	call	rk_at_kind
	movq	%rax, %rcx
	xchgl	%esi, %edi
	cmpl	$6, (%rcx)			/* of two functions: it can be where the first one is */
	je	0f
	cmpl	$10, (%rcx)
	jne	101f
0:	call	rk_isfn
	je	rk_fits
101:	xchgl	%esi, %edi
	movl	%esi, %edi
	call	rk_at_kind
	movq	%rax, %rdx
	xorl	%eax, %eax
	movl	(%rcx), %r8d
	cmpl	(%rdx), %r8d
	jne	9f
	cmpl	$1, %r8d
	jne	1f
	cmpl	$6, %esi			/* I and F: [1,2.5] */
	je	11f
	leaq	6*16(,%rax), %rdx
	addq	rk_kinds(%rip), %rdx
	cmpq	%rdx, %rcx
	jne	9f
11:	incl	%eax
	ret
1:	cmpl	$4, %r8d
	jne	2f
	movl	4(%rcx), %r9d
	cmpl	4(%rdx), %r9d
	jne	9f
	movl	8(%rcx), %edi
	movl	8(%rdx), %esi
	jmp	rk_same_ty
2:	btl	%r8d, rk_nested(%rip)
	jnc	8f
	pushq	8(%rcx)
	pushq	8(%rdx)
	movl	4(%rcx), %edi
	movl	4(%rdx), %esi
	call	rk_same_ty
	popq	%rsi
	popq	%rdi
	testl	%eax, %eax
	je	9f
	movl	%edi, %edi
	jmp	rk_same_ty
8:	cmpl	$6, %r8d			/* two closures */
	sete	%al
9:	ret

rk_later:					/* the kinds may change yet: rk_check asks again when they do not */
	movl	$1, rk_seen(%rip)
	ret

/* the record of the kind edi has no field rsi, or method: the message rdx */
rk_wrong:
	cmpl	$0, rk_say(%rip)
	je	rk_later
	pushq	%rdx
	pushq	%rsi
	call	rk_row
	movq	(%rax), %rsi
	popq	%rdx
	popq	%rdi
	xorl	%eax, %eax
	call	al_die

/* e? of the kind edi > eax the kind of what is inside. Who has it hands None or the Err up: its head has to say so, and with that type (E329) */
	.type	rk_try, @function
rk_try:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movl	$1, %r13d
	call	rk_at_kind
	movl	(%rax), %r12d			/* what it is: 7 Option  8 Result  1 nobody knows */
	cmpl	$7, %r12d
	jb	1f
	movl	4(%rax), %r13d
	jmp	2f
1:	cmpl	$1, %ebx
	ja	7f
	movl	$1, %r12d
2:	cmpl	$0, rk_in_clos(%rip)		/* what a closure gives nobody writes */
	jne	9f
	movq	chk_fn(%rip), %rax
	testq	%rax, %rax
	je	9f
	movl	rk_want(%rip), %edi
	call	rk_at_kind
	movl	(%rax), %ecx
	cmpl	$7, %ecx
	jb	6f
	cmpl	$1, %r12d
	je	9f
	cmpl	%ecx, %r12d
	jne	6f
	cmpl	$8, %ecx
	jne	9f
	movl	8(%rax), %esi			/* the two types of Err */
	movl	%ebx, %edi
	call	rk_at_kind
	movl	8(%rax), %edi
	call	rk_fits
	testl	%eax, %eax
	jne	9f
6:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	rk_want(%rip), %edi
	leaq	rk_txt+256(%rip), %rsi
	call	rk_word
	leaq	rk_nothing1(%rip), %r8		/* what its head says: nothing, or a type that is no kind of ours */
	movq	chk_fn(%rip), %rcx
	cmpl	$0, 36(%rcx)
	je	62f
	leaq	rk_txt+256(%rip), %r8
	cmpl	$1, rk_want(%rip)
	jne	62f
	movq	%rcx, %rax
	subq	fns(%rip), %rax
	xorl	%edx, %edx
	movl	$96, %r9d
	divq	%r9
	shlq	$4, %rax
	addq	rk_fn(%rip), %rax
	movq	8(%rax), %rax
	movq	(%rax), %rax
	testq	%rax, %rax
	cmovne	%rax, %r8
62:	pushq	%r8
	pushq	8(%rcx)
	movl	%ebx, %edi
	call	rk_said
	leaq	rk_some2(%rip), %rcx
	cmpl	$1, %ebx
	cmovbe	%rcx, %rax
	movq	%rax, %rsi
	popq	%rdx
	popq	%rcx
	leaq	rk_up(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
7:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	%ebx, %edi
	call	rk_said
	movq	%rax, %rsi
	leaq	rk_notry(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
9:	movl	%r13d, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* or_else, the expression rbx: x is of the kind edi, other esi > eax the kind of what it gives. Both have one type (E329, E334) */
	.type	rk_orelse, @function
rk_orelse:
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	%edi, %r12d
	movl	%esi, %r13d
	movl	$1, %r14d
	cmpl	$1, %edi
	jbe	8f
	call	rk_at_kind
	cmpl	$7, (%rax)
	jb	7f
	movl	4(%rax), %r14d
	movl	$0, rk_num(%rip)
	movq	56(%rbx), %rdi
	movl	%r13d, %esi
	movl	%r14d, %edx
	call	rk_bad
	testl	%eax, %eax
	jne	5f
	cmpl	$1, %r14d			/* what x has says it, or other does when nobody knows */
	ja	9f
	testl	%r14d, %r14d
	cmove	%r13d, %r14d
	jmp	9f
5:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	%r14d, %edi
	movl	%eax, %esi
	call	rk_words
	movq	%rax, %rsi
	call	rk_advice9
	movq	%r9, %rcx
	leaq	rk_orno(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
7:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	%r12d, %edi
	call	rk_said
	movq	%rax, %rsi
	leaq	rk_noor(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
8:	movl	$1, %r14d
9:	movl	%r14d, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	ret

/* the record rdi, as it is written, is of the kind esi, and its values of the kinds rdx: each field once, of its type, and all of them */
	.type	rk_whole, @function
rk_whole:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movq	%rdx, %r15
	movq	%rdi, %rbx
	movl	%esi, %ebp
	xorl	%r12d, %r12d
1:	cmpl	40(%rbx), %r12d
	jge	4f
	movq	24(%rbx), %rax
	movq	(%rax,%r12,8), %r14
	movl	%ebp, %edi
	movq	%r14, %rsi
	call	rk_field
	leaq	rk_none(%rip), %rdx
	testl	%eax, %eax
	js	8f
	movl	%eax, (%rsp)
	movq	%r12, %r13
2:	decq	%r13
	js	3f
	movq	24(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	%r14, %rsi
	call	qcmp
	leaq	rk_twice(%rip), %rdx
	testl	%eax, %eax
	je	8f
	jmp	2b
3:	movl	%ebp, %edi
	movl	(%rsp), %esi
	call	rk_inside
	movl	%eax, (%rsp)
	movl	%eax, %edx
	movl	$0, rk_num(%rip)
	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	movl	(%r15,%r12,4), %esi
	call	rk_bad
	testl	%eax, %eax
	jne	31f
	incq	%r12
	jmp	1b
31:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	(%rsp), %edi			/* a value of another type */
	movl	%eax, %esi
	call	rk_words
	movq	%rax, %rcx
	movq	%rdx, %r8
	movl	%ebp, %edi
	call	rk_row
	movq	(%rax), %rdx
	movq	%r14, %rsi
	call	rk_advice9
	leaq	rk_other(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
4:	movl	%ebp, %edi
	call	rk_row
	movq	%rax, %r12
	xorl	%r13d, %r13d
5:	cmpl	24(%r12), %r13d
	jge	9f
	movq	8(%r12), %rax
	movq	(%rax,%r13,8), %r14
	movslq	40(%rbx), %rcx
6:	decq	%rcx
	js	7f
	movq	24(%rbx), %rax
	movq	(%rax,%rcx,8), %rdi
	movq	%r14, %rsi
	pushq	%rcx
	call	qcmp
	popq	%rcx
	testl	%eax, %eax
	jne	6b
	incq	%r13
	jmp	5b
7:	leaq	rk_less(%rip), %rdx
8:	movl	%ebp, %edi
	movq	%r14, %rsi
	call	rk_wrong
9:	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* rdi is written as the name of a record, P{..}: is there one? The language makes some too */
	.type	rk_made, @function
rk_made:
	pushq	%rbx
	movq	%rdi, %rbx
	leaq	rk_ours(%rip), %rsi
	call	rk_in
	testl	%eax, %eax
	jne	9f
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	chk_mod(%rip), %rdx
	call	rk_there
	testl	%eax, %eax
	jne	9f
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movq	chk_mod(%rip), %rdx
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	call	rk_nobody
9:	popq	%rbx
	ret

/* the function rdi is used here: it is of this module, or it is a .f/ (E314) */
	.type	rk_open, @function
rk_open:
	cmpb	$0, 16(%rdi)
	jne	9f
	pushq	%rbx
	movq	%rdi, %rbx
	movq	(%rdi), %rdi
	movq	chk_mod(%rip), %rsi
	cmpq	%rsi, %rdi
	je	8f
	call	qcmp
	testl	%eax, %eax
	je	8f
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	8f
	movq	8(%rbx), %rsi
	movq	(%rbx), %rdx
	movq	chk_mod(%rip), %rcx
	leaq	rk_shut(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
8:	popq	%rbx
9:	ret

/* the function rdi is called: rsi its arguments, rdx their kinds, ecx how many, r8 1 when the first one is what is before the point. A list, or
 * a map, whose things are of another type than the ones that it takes is refused (E310), and so is an I where it takes an F,
 * or another record than the one that it takes, although it has the same fields */
	.type	rk_takes, @function
rk_takes:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, (%rsp)
	movq	%r8, %r14
	movq	%rdi, %rax
	subq	fns(%rip), %rax
	xorl	%edx, %edx
	movl	$96, %ecx
	divq	%rcx
	shlq	$4, %rax
	addq	rk_fn(%rip), %rax
	movq	(%rax), %rbp			/* its parameters */
	xorl	%r15d, %r15d
1:	cmpl	(%rsp), %r15d
	jge	8f
	leaq	(%r15,%r14), %rax
	cmpl	32(%rbx), %eax
	jge	8f
	shlq	$4, %rax
	addq	%rbp, %rax
	addq	rk_d(%rip), %rax
	movq	(%rax), %rdi
	movq	(%rbx), %rsi
	call	rk_kind
	movl	%eax, 4(%rsp)
	movq	(%r12,%r15,8), %rdi
	movl	(%r13,%r15,4), %esi
	movl	%eax, %edx
	movl	$0, rk_num(%rip)
	cmpl	$5, %eax			/* one F alone is looked at when it is called: nat_loose, jit.S */
	jne	11f
	cmpl	$1, %esi
	je	12f
11:	call	rk_inner
	testl	%eax, %eax
	jne	2f
12:	incq	%r15
	jmp	1b
2:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	8f
	movl	4(%rsp), %edi
	movl	%eax, %esi
	call	rk_words
	movq	%rdx, %r8
	movq	%rax, %rdx
	leaq	(%r15,%r14), %rcx
	shlq	$4, %rcx
	addq	24(%rbx), %rcx
	movq	(%rcx), %rcx
	movq	8(%rbx), %rsi
	call	rk_advice9
	leaq	rk_args_no(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
8:	call	rk_unbound			/* what they say of its T */
	movq	8(%rbx), %rax
	movq	%rax, rk_uname(%rip)
	movl	$0, 4(%rsp)			/* first all but the functions: what they take is known then */
30:	xorl	%r15d, %r15d
3:	cmpl	(%rsp), %r15d
	jge	4f
	leaq	(%r15,%r14), %rax
	cmpl	32(%rbx), %eax
	jge	4f
	shlq	$4, %rax
	addq	%rbp, %rax
	addq	rk_d(%rip), %rax
	movq	(%rax), %rdi
	testq	%rdi, %rdi
	je	32f
	leaq	rk_fnt(%rip), %rax
	cmpq	%rax, (%rdi)
	sete	%al
	movzbl	%al, %eax
	cmpl	4(%rsp), %eax
	jne	32f
	movl	(%r13,%r15,4), %esi
	movq	(%rbx), %rdx
	call	rk_uni
32:	incq	%r15
	jmp	3b
4:	incl	4(%rsp)
	cmpl	$2, 4(%rsp)
	jb	30b
	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
9:	ret

/* rk_bad, only for two lists or two maps, for a record, and for an I where there is an F. The other ones are seen by the types (check_user_args) */
rk_inner:
	cmpl	$1, %esi
	jne	21f
	pushq	%rdi
	pushq	%rdx
	movl	%esi, %edi
	movl	%edx, %esi
	call	rk_doubt
	popq	%rdx
	popq	%rdi
	movl	$1, %esi
	testl	%eax, %eax
	movl	$0, %eax
	je	1f
	jmp	rk_bad
21:	cmpl	$5, %edx
	jne	2f
	cmpl	$2, %esi
	je	rk_bad
2:	pushq	%rdi
	movl	%edx, %edi
	call	rk_at_kind
	movl	(%rax), %ecx
	movl	%esi, %edi
	call	rk_at_kind
	popq	%rdi
	cmpl	$4, %ecx			/* a record: what is known not to be that one */
	jne	3f
	cmpl	$1, %esi
	ja	rk_bad
3:	movl	(%rax), %r8d			/* an enum, an Option, a Result: nothing else is one, and it is nothing else */
	btl	%ecx, rk_opened(%rip)
	jc	rk_bad
	btl	%r8d, rk_opened(%rip)
	jc	rk_bad
	cmpl	$6, %r8d			/* a closure is no number, no text and no list */
	je	rk_bad
	cmpl	$10, %r8d
	je	rk_bad
	cmpl	$10, %ecx			/* and nothing else is a function */
	je	rk_bad
	xorl	%eax, %eax
	cmpl	%r8d, %ecx
	jne	4f
	btl	%ecx, rk_nested(%rip)
	jc	rk_bad
4:	cmpl	$1, %esi			/* what a function that is a value gives: the types (check_user_args) do not see it */
	jbe	1f
	cmpl	$1, %edx
	jbe	1f
	cmpl	$13, (%rdi)
	je	rk_bad
	cmpl	$2, (%rdi)			/* nor a variable that has it, or one of a list */
	je	rk_bad
	cmpl	$3, (%rdi)
	jne	1f
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	movq	24(%rdi), %rdi
	movl	(%rdi), %eax
	xorl	%ecx, %ecx
	cmpl	$'g'|'e'<<8|'t'<<16, %eax
	je	5f
	cmpl	$'l'|'i'<<8|'s'<<16|'t'<<24, %eax	/* list_map */
	je	5f
	call	rk_var
	movl	%eax, %ecx
5:	popq	%rdx
	popq	%rsi
	popq	%rdi
	xorl	%eax, %eax
	testl	%ecx, %ecx
	jns	rk_bad
1:	ret

/* the function gives the expression rdi, of the kind esi */
	.type	rk_gave, @function
rk_gave:
	cmpl	$0, rk_trying(%rip)
	je	0f
	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	movl	rk_blgave(%rip), %edi
	call	rk_both
	movl	%eax, rk_blgave(%rip)
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
0:	movl	rk_want(%rip), %edx
	movl	$0, rk_num(%rip)
	subq	$8, %rsp
	call	rk_inner
	addq	$8, %rsp
	testl	%eax, %eax
	jne	2f
1:	ret
2:	cmpl	$0, rk_say(%rip)
	je	rk_later
	subq	$8, %rsp
	movl	rk_want(%rip), %edi
	movl	%eax, %esi
	call	rk_words
	movq	%rdx, %rcx
	movq	%rax, %rdx
	movq	chk_fn(%rip), %rsi
	movq	8(%rsi), %rsi
	call	rk_advice9
	movq	%r9, %r8
	leaq	rk_gives_no(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* the method rsi of a thing of the kind edi is called, with the arguments of the expression rdx, whose kinds are at rcx > eax the kind of
 * what it gives */
	.type	rk_ask, @function
rk_ask:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movl	%edi, %r15d
	movq	%rdx, %r13
	movq	%rcx, %r14
	movl	%edi, %ebx
	movq	%rsi, %r12
	call	rk_isrec
	je	2f
	movl	%ebx, %edi
	movq	%r12, %rsi
	call	rk_nofield
	movl	$1, %eax
	jmp	9f
2:	movl	%ebx, %edi
	call	rk_row
	movq	(%rax), %rdi
	movq	%r12, %rsi
	call	rk_method
	testq	%rax, %rax
	je	1f
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	rk_open
	movq	%rbx, %rdi
	movq	32(%r13), %rsi
	movq	%r14, %rdx
	movl	40(%r13), %ecx
	movl	$1, %r8d
	call	rk_takes
	movq	%rbx, %rax			/* and what is before the point */
	subq	fns(%rip), %rax
	xorl	%edx, %edx
	movl	$96, %ecx
	divq	%rcx
	shlq	$4, %rax
	addq	rk_fn(%rip), %rax
	movq	(%rax), %rax
	addq	rk_d(%rip), %rax
	movq	(%rax), %rdi
	movl	%r15d, %esi
	movq	(%rbx), %rdx
	call	rk_uni
	movq	%rbx, %rdi
	call	rk_gives
	jmp	9f
1:	movl	%ebx, %edi
	movq	%r12, %rsi
	leaq	rk_nomet(%rip), %rdx
	call	rk_wrong
	movl	$1, %eax
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the thing number r12 of the list rbx, that is written, is of the kind esi, and the ones before it edi: 84 of the list, 1 when it has several types */
	.type	rk_types, @function
rk_types:
	movq	72(%rbx), %rax
	movq	(%rax,%r12,8), %rax
	cmpl	$7, (%rax)
	jne	1f
	cmpl	$0, 84(%rax)
	jne	2f
1:	pushq	%rdi
	pushq	%rsi
	call	rk_alike			/* [1,2.5], and [[1],[2.5]] */
	popq	%rsi
	popq	%rdi
	testl	%eax, %eax
	jne	3f
	call	rk_same_ty
	testl	%eax, %eax
	jne	3f
2:	movl	$1, 84(%rbx)
3:	ret

/* The call rbx is in a closure: check_expr does not look there, as it does not know its parameters. So here it gets that call with arguments
 * that nobody knows: is there such a function, does it take that many, and does the function where the closure is written say what that one
 * does (/fs, /net). Everything stays as it was */
	.type	rk_does, @function
rk_does:
	cmpl	$0, rk_in_clos(%rip)
	je	9f
	cmpl	$0, rk_trying(%rip)
	jne	9f
	cmpq	$0, cmd_path(%rip)
	jne	9f
	cmpq	$0, chk_fn(%rip)
	je	9f
	cmpl	$0, rk_say(%rip)		/* once more, when all the names are known: h:=|n|h(n-1) */
	jne	1f
	orl	$2, rk_seen(%rip)
9:	ret
1:	leaq	n_asf(%rip), %rax
	cmpq	%rax, 24(%rbx)
	je	9f
	movslq	40(%rbx), %rcx
	cmpl	$32, %ecx
	ja	9f
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$88+256+88, %rsp
	andq	$-16, %rsp
	leaq	88+256(%rsp), %rax		/* an argument: a name that there is not */
	movq	%rax, %rdi
	movq	%rax, %rdx
	xorl	%eax, %eax
	movl	$11, %ecx
	rep stosq
	movl	$2, (%rdx)
	leaq	rk_any(%rip), %rax
	movq	%rax, 16(%rdx)
	leaq	88(%rsp), %rdi
	movq	%rdx, %rax
	movl	$32, %ecx
	rep stosq
	movq	%rbx, %rsi
	movq	%rsp, %rdi
	movl	$11, %ecx
	rep movsq
	leaq	88(%rsp), %rax
	movq	%rax, 32(%rsp)
	movq	%rsp, %rdi
	movq	chk_fn(%rip), %rsi
	call	check_expr
	leave
	ret

/* The closure of the kind edi (another one: nothing is said), that is called rsi, is called by the expression rdx with arguments of the kinds
 * rcx > eax the kind of what it gives. It has no types that are written, so what it does with those arguments is looked at: h:=|x|x+1 is wrong
 * for h("a"), and right for h(1) and h(1.5) */
	.type	rk_clos, @function
rk_clos:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$88, %rsp			/* 0 the kinds that are tried  32 its name  40 the ones there are  48 which arguments are written numbers, 80 how many */
	movq	%rsi, 32(%rsp)
	movq	%rcx, 40(%rsp)
	movq	%rdx, %r13
	movl	%edi, %ebx
	movl	$1, %ebp
	call	rk_at_kind
	cmpl	$6, (%rax)
	je	0f
	cmpl	$10, (%rax)
	je	10f
	movl	%ebx, %edi
	xorl	%esi, %esi
	leaq	rk_nocall(%rip), %rdx
	call	rk_nothere
	jmp	9f
0:
	movl	4(%rax), %ebx
	movl	8(%rax), %ecx
	shlq	$32, %rcx
	orq	%rcx, %rbx			/* where it is made */
	movl	40(%r13), %r12d
	cmpl	8(%rbx), %r12d
	jne	7f
	cmpl	$8, %r12d
	ja	9f
	xorl	%r14d, %r14d			/* the numbers that are written there can be I or F */
	xorl	%r15d, %r15d
1:	cmpl	%r12d, %r15d
	jge	2f
	movq	40(%rsp), %rax
	cmpl	$2, (%rax,%r15,4)
	jne	11f
	movq	32(%r13), %rax
	movq	(%rax,%r15,8), %rdi
	call	rk_const
	testl	%eax, %eax
	je	11f
	movl	%r15d, 48(%rsp,%r14,4)
	incl	%r14d
11:	incl	%r15d
	jmp	1b
2:	movl	%r14d, 80(%rsp)
	xorl	%r15d, %r15d			/* each way: a bit for each of them */
3:	call	8f
	xorl	%ecx, %ecx
31:	cmpl	80(%rsp), %ecx
	jge	32f
	btl	%ecx, %r15d
	jnc	33f
	movl	48(%rsp,%rcx,4), %eax
	movl	$5, (%rsp,%rax,4)
33:	incl	%ecx
	jmp	31b
32:	movq	%rbx, %rdi
	movq	%rsp, %rsi
	call	rk_body
	testl	%edx, %edx
	je	5f
	incl	%r15d
	movl	80(%rsp), %ecx
	movl	$1, %eax
	shll	%cl, %eax
	cmpl	%eax, %r15d
	jb	3b
	call	81f				/* does it say the same of anything? Then it is not of this call */
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	call	rk_body
	testl	%edx, %edx
	jne	9f
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	xorl	%r15d, %r15d			/* which one is it? */
4:	call	81f
	movq	40(%rsp), %rax
	movl	(%rax,%r15,4), %eax
	movl	%eax, (%rsp,%r15,4)
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	call	rk_body
	testl	%edx, %edx
	jne	41f
	incl	%r15d
	cmpl	%r12d, %r15d
	jb	4b
	movq	40(%rsp), %rax			/* only all of them together: the first that is known */
	movl	$-1, %r15d
42:	incl	%r15d
	cmpl	$1, (%rax,%r15,4)
	jbe	42b
41:	movl	$0, rk_num(%rip)
	movq	40(%rsp), %rax
	cmpl	$2, (%rax,%r15,4)		/* would it be right with an F? */
	jne	43f
	call	81f
	movl	$5, (%rsp,%r15,4)
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	call	rk_body
	xorl	$1, %edx
	movl	%edx, rk_num(%rip)
43:	movq	40(%rsp), %rax
	movl	(%rax,%r15,4), %edi
	leaq	rk_txt(%rip), %rsi
	call	rk_word
	call	rk_advice
	movq	%r9, %r8
	leaq	rk_txt(%rip), %rdx
	leal	1(%r15), %ecx
	movq	32(%rsp), %rsi
	leaq	rk_noclos(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
5:	testl	%r15d, %r15d			/* as an F: but it is an I that gets there */
	jne	9f
	movl	%eax, %ebp
	jmp	9f
7:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movq	32(%rsp), %rsi
	movl	8(%rbx), %edx
	movl	%r12d, %ecx
	leaq	rk_count(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
9:	movl	%ebp, %eax
	addq	$88, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
10:	movl	8(%rax), %r12d			/* its types are written */
	testl	%r12d, %r12d
	js	9b
	cmpl	40(%r13), %r12d
	jne	13f
	xorl	%r15d, %r15d
11:	cmpl	%r12d, %r15d
	jge	12f
	movl	%ebx, %edi
	leal	1(%r15), %esi
	call	rk_fget
	movl	%eax, (%rsp)
	movl	%eax, %edx
	movl	$0, rk_num(%rip)
	movq	32(%r13), %rax
	movq	(%rax,%r15,8), %rdi
	movq	40(%rsp), %rax
	movl	(%rax,%r15,4), %esi
	call	rk_bad
	testl	%eax, %eax
	jne	14f
	incq	%r15
	jmp	11b
12:	movl	%ebx, %edi
	call	rk_fout
	movl	%eax, %ebp
	jmp	9b
13:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9b
	movq	32(%rsp), %rsi
	movl	%r12d, %edx
	movl	40(%r13), %ecx
	leaq	rk_count(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
14:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9b
	movl	(%rsp), %edi
	movl	%eax, %esi
	call	rk_words
	movq	%rdx, %r8
	movq	%rax, %rdx
	leal	1(%r15), %ecx
	movq	32(%rsp), %rsi
	call	rk_advice9
	leaq	rk_takes_f(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
8:	movq	40+8(%rsp), %rsi			/* the kinds that there are */
	leaq	8(%rsp), %rdi
	movl	%r12d, %ecx
	rep movsl
	ret
81:	leaq	8(%rsp), %rdi			/* nobody knows any of them */
	movl	$1, %eax
	movl	$8, %ecx
	rep stosl
	ret

/* what is in the closure rdi when its parameters are of the kinds rsi > eax what it gives, edx 1 something is wrong then. Nothing is said, and
 * every kind is as it was before */
	.type	rk_body, @function
rk_body:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rsp, %rbp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$1, %eax
	xorl	%edx, %edx
	cmpl	$0, 84(%rbx)			/* it calls itself */
	jne	9f
	decl	rk_left(%rip)
	js	9f
	movl	$1, 84(%rbx)
	subq	$32, %rsp
	movl	rk_seen(%rip), %eax
	movl	%eax, (%rsp)
	movl	rk_say(%rip), %eax
	movl	%eax, 4(%rsp)
	movl	rk_new(%rip), %eax
	movl	%eax, 8(%rsp)
	movl	rk_want(%rip), %eax
	movl	%eax, 12(%rsp)
	movl	chk_loc(%rip), %eax
	movl	%eax, 16(%rsp)
	movq	%rsp, %r14
	movslq	rk_vc(%rip), %rcx
	leaq	15(,%rcx,4), %rax
	andq	$-16, %rax
	subq	%rax, %rsp
	andq	$-16, %rsp
	leaq	rk_vk(%rip), %rsi
	movq	%rsp, %rdi
	rep movsl
	xorl	%r13d, %r13d
1:	cmpl	8(%rbx), %r13d
	jge	2f
	movq	16(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	call	rk_var
	testl	%eax, %eax
	js	11f
	leaq	rk_vk(%rip), %rcx
	movl	(%r12,%r13,4), %edx
	movl	%edx, (%rcx,%rax,4)
11:	incl	%r13d
	jmp	1b
2:	movl	$0, rk_say(%rip)
	movl	$0, rk_seen(%rip)
	movl	$1, rk_want(%rip)
	incl	rk_trying(%rip)
	movq	48(%rbx), %rdi
	call	rk_e
	movl	%eax, %r12d
	pushq	rk_blgave(%rip)
	pushq	%rax
	movl	$0, rk_blgave(%rip)
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	rk_s
	cmpq	$0, 48(%rbx)			/* |x|{.. ^e}: what its ^ give, when that is how it ends */
	jne	3f
	movslq	40(%rbx), %rax
	testq	%rax, %rax
	jle	3f
	shlq	$7, %rax
	addq	32(%rbx), %rax
	cmpl	$3, -128(%rax)
	jne	3f
	movl	rk_blgave(%rip), %r12d
	testl	%r12d, %r12d
	jne	3f
	movl	$1, %r12d
3:	popq	%rax
	popq	rk_blgave(%rip)
	movl	rk_seen(%rip), %edx
	andl	$1, %edx
	decl	rk_trying(%rip)
	leaq	rk_vk(%rip), %rdi
	movq	%rsp, %rsi
	movslq	rk_vc(%rip), %rcx
	movq	%r14, %rax
	subq	%rsp, %rax
	shrq	$2, %rax
	cmpq	%rax, %rcx
	cmova	%rax, %rcx
	rep movsl
	movl	(%r14), %eax
	movl	%eax, rk_seen(%rip)
	movl	4(%r14), %eax
	movl	%eax, rk_say(%rip)
	movl	8(%r14), %eax
	movl	%eax, rk_new(%rip)
	movl	12(%r14), %eax
	movl	%eax, rk_want(%rip)
	movl	16(%r14), %eax
	movl	%eax, chk_loc(%rip)
	movl	$0, 84(%rbx)
	movl	%r12d, %eax
9:	movq	%rbp, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the expression rdi, and what is in it > eax its kind */
	.type	rk_e, @function
/* the thing of the kind edi has no field, no method, no round or is not called: rdx says it, and rsi is the name, 0 none (E305, E319). What to do is
 * told of an Option and a Result */
rk_nothere:
	cmpl	$1, %edi
	jbe	9f
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	pushq	%rbx
	pushq	%rsi
	pushq	%rdx
	movl	%edi, %ebx
	call	rk_said
	movq	%rax, %rsi
	movl	%ebx, %edi
	call	rk_at_kind
	leaq	rk_empty(%rip), %rcx
	cmpl	$9, (%rax)
	jae	101f
	cmpl	$7, (%rax)
	leaq	rk_openit(%rip), %rax
	cmovae	%rax, %rcx
101:
	popq	%rdi
	popq	%rdx
	testq	%rdx, %rdx
	cmove	%rcx, %rdx
	leaq	rk_txt(%rip), %rsi
	popq	%rbx
	xorl	%eax, %eax
	jmp	al_die
/* the same of a field or a method, when it is no record nor an enum */
rk_nofield:
	cmpl	$1, %edi
	jbe	9f
	pushq	%rdi
	call	rk_at_kind
	popq	%rdi
	movl	(%rax), %eax
	cmpl	$4, %eax
	je	9f
	cmpl	$5, %eax
	je	9f
	leaq	rk_nofld(%rip), %rdx
	jmp	rk_nothere
9:	ret
rk_e:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$152, %rsp			/* 0 the kinds of its arguments, 128 where they are when there are more than 32 */
	movl	$1, %ebp
	movq	%rdi, %rbx
	testq	%rdi, %rdi
	je	.Lrk_out
	movl	(%rbx), %eax
	cmpl	$2, %eax
	je	.Lrk_name
	cmpl	$3, %eax
	je	.Lrk_call
	cmpl	$4, %eax
	je	.Lrk_two
	cmpl	$5, %eax
	je	.Lrk_two
	cmpl	$7, %eax
	je	.Lrk_list
	cmpl	$10, %eax
	je	.Lrk_rec
	cmpl	$11, %eax
	je	.Lrk_field
	cmpl	$12, %eax
	je	.Lrk_clos
	cmpl	$13, %eax
	je	.Lrk_apply
	cmpl	$15, %eax
	je	1f
	cmpl	$9, %eax
	ja	.Lrk_out
	leaq	rk_plain(%rip), %rcx		/* what is written there: 1, "a", true, 1.5 */
	movzbl	(%rcx,%rax), %ebp
	jmp	.Lrk_out
1:	movq	48(%rbx), %rdi			/* e? */
	call	rk_e
	movl	%eax, %edi
	movq	56(%rbx), %rcx
	testq	%rcx, %rcx
	jne	2f
	call	rk_try
	movl	%eax, %ebp
	jmp	.Lrk_out
2:	movl	%eax, %r12d			/* or_else(x,other) */
	movq	%rcx, %rdi
	call	rk_e
	movl	%r12d, %edi
	movl	%eax, %esi
	call	rk_orelse
	movl	%eax, %ebp
	jmp	.Lrk_out
.Lrk_two:
	movq	48(%rbx), %rdi
	call	rk_e
	movl	%eax, %r12d
	movq	56(%rbx), %rdi
	call	rk_e
	movl	%eax, %esi
	movl	%r12d, %edi
	call	rk_mix
	movl	%eax, %edx
	movl	%r12d, %esi
	call	rk_ops
	pushq	%rax				/* rk_const gives eax again: the kind of the operation stays */
	cmpl	$4, (%rbx)			/* a divisor that is written and is 0 (#1046) */
	jne	.Lrk_div
	cmpb	$'/', 64(%rbx)
	jne	.Lrk_div
	movq	56(%rbx), %rdi
	call	rk_const
	testl	%eax, %eax
	je	.Lrk_div
	testq	%rdx, %rdx
	jne	.Lrk_div
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	.Lrk_div
	leaq	rk_div0(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lrk_div:
	popq	%rax
	movl	$4, %ebp			/* a==b, a && b */
	cmpl	$5, (%rbx)
	je	.Lrk_out
	movl	$5, %ebp			/* I with I is I, and anything with F is F */
	cmpl	$5, %eax
	je	.Lrk_out
	cmpl	$5, %r12d
	je	.Lrk_out
	movl	$1, %ebp
	cmpl	$2, %r12d
	je	1f
	cmpl	$5, %r12d
	jne	.Lrk_out
1:	cmpl	$2, %eax
	je	2f
	cmpl	$5, %eax
	jne	.Lrk_out
2:	movl	%r12d, %ebp
	cmpl	%ebp, %eax
	cmova	%eax, %ebp
	jmp	.Lrk_out
.Lrk_name:
	movq	16(%rbx), %rdi
	call	rk_var
	testl	%eax, %eax
	jns	1f
	movq	16(%rbx), %rdi			/* a function, as a value */
	call	rk_hash
	andl	$8191, %eax
	leaq	rk_fh(%rip), %rcx
	btl	%eax, (%rcx)
	jnc	.Lrk_none
	movq	16(%rbx), %rdi
	call	find_fn
	movq	%rax, %rdi
	testq	%rax, %rax
	je	.Lrk_none
	movq	%rax, %r12
	call	rk_open
	movq	%r12, %rdi
	call	rk_fnkind
	movl	%eax, %ebp
	cmpq	$0, cmd_path(%rip)		/* who takes it may call it: g:=w g(1) is what w(1) is */
	jne	.Lrk_out
	movq	chk_fn(%rip), %rdx
	testq	%rdx, %rdx
	je	.Lrk_out
	xorl	%ecx, %ecx
11:	cmpb	$0, 40(%r12,%rcx)
	je	12f
	cmpb	$0, 40(%rdx,%rcx)
	je	13f
12:	incl	%ecx
	cmpl	$3, %ecx
	jb	11b
	jmp	.Lrk_out
13:	leaq	rk_effs(%rip), %rdx
	leaq	(%rdx,%rcx,2), %rax
	leaq	(%rax,%rcx), %rdx		/* "io", "fs", "net" */
	movq	16(%rbx), %rsi
	leaq	rk_noeff1(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
1:
	cltq
	leaq	rk_vr(%rip), %rdx
	movb	$1, (%rdx,%rax)
	leaq	rk_vk(%rip), %rdx
	movl	(%rdx,%rax,4), %ebp
	jmp	.Lrk_out
.Lrk_none:					/* None, or a case that carries nothing */
	movq	16(%rbx), %rdi
	xorl	%esi, %esi
	movq	%rsp, %rdx
	call	rk_makes
	movl	%eax, %ebp
	jmp	.Lrk_out
.Lrk_list:					/* [a, b] */
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
1:	cmpl	80(%rbx), %r12d
	jge	2f
	movq	72(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	call	rk_e
	pushq	%rax
	pushq	%rax
	movl	%ebp, %edi
	movl	%eax, %esi
	call	rk_types
	popq	%rax
	popq	%rax
	movl	%ebp, %edi
	movl	%eax, %esi
	leal	-2(%rbp), %ecx			/* an I and an F */
	leal	-2(%rax), %edx
	orl	%ecx, %edx
	cmpl	$7, %edx
	ja	11f
	btl	%ebp, rk_nums(%rip)
	jnc	11f
	btl	%eax, rk_nums(%rip)
	jnc	11f
	cmpl	%ebp, %eax
	je	11f
	movl	$6, %ebp
	jmp	12f
11:	call	rk_both
	movl	%eax, %ebp
12:	incq	%r12
	jmp	1b
2:	movl	%ebp, %edi
	call	rk_list
	movl	%eax, %ebp
	jmp	.Lrk_out
.Lrk_rec:					/* P{a:1 b:2} */
	call	.Lrk_args
	movq	16(%rbx), %rdi
	movq	chk_mod(%rip), %rsi
	call	rk_of
	movl	%eax, %ebp
	movq	16(%rbx), %rdi
	call	rk_made
	cmpl	$1, %ebp
	je	.Lrk_out
	movq	%rbx, %rdi
	movl	%ebp, %esi
	movq	128(%rsp), %rdx
	call	rk_whole
	movl	%ebp, %edi			/* and what its T are */
	call	rk_tn
	testl	%eax, %eax
	je	.Lrk_out
	movl	%eax, %r15d
	call	rk_unbound
	movq	16(%rbx), %rax
	movq	%rax, rk_uname(%rip)
	xorl	%r12d, %r12d
2:	cmpl	40(%rbx), %r12d
	jge	3f
	movq	24(%rbx), %rax
	movq	(%rax,%r12,8), %rsi
	movl	%ebp, %edi
	call	rk_field
	testl	%eax, %eax
	js	21f
	movslq	%eax, %r13
	movl	%ebp, %edi
	call	rk_at_kind
	movl	4(%rax), %eax
	shlq	$4, %rax
	addq	rk_rec(%rip), %rax
	movq	8(%rax), %rdx
	shlq	$4, %r13
	addq	(%rax), %r13
	addq	rk_d(%rip), %r13
	movq	(%r13), %rdi
	movq	128(%rsp), %rax
	movl	(%rax,%r12,4), %esi
	call	rk_uni
21:	incq	%r12
	jmp	2b
3:	xorl	%edi, %edi
	movl	%r15d, %esi
	call	rk_bounds
	call	rk_unbound
	movl	%ebp, %edi
	movl	%eax, %esi
	call	rk_with
	movl	%eax, %ebp
	jmp	.Lrk_out
.Lrk_field:					/* e.name */
	movq	48(%rbx), %rdi
	call	rk_e
	movl	%eax, %r12d
	movl	%eax, %edi
	call	rk_at_kind			/* b.value of a box is box_get(b) from here on: what it gives may be another thing each time */
	cmpl	$13, (%rax)
	jne	4f
	movq	16(%rbx), %rcx
	cmpl	$'v'|'a'<<8|'l'<<16|'u'<<24, (%rcx)
	jne	4f
	cmpw	$'e', 4(%rcx)
	jne	4f
	movl	4(%rax), %ebp
	movl	$8, %edi
	call	al_aalloc
	movq	48(%rbx), %rcx
	movq	%rcx, (%rax)
	movq	%rax, 32(%rbx)
	movl	$1, 40(%rbx)
	leaq	n_by_box_get(%rip), %rax
	movq	%rax, 24(%rbx)
	movl	$3, (%rbx)
	jmp	.Lrk_out
4:	movl	%r12d, %edi
	call	rk_isrec
	je	3f
	movl	%r12d, %edi
	movq	16(%rbx), %rsi
	call	rk_nofield
	jmp	.Lrk_out
3:	movl	%r12d, %edi
	movq	16(%rbx), %rsi
	call	rk_field
	testl	%eax, %eax
	js	1f
	movl	%r12d, %edi
	movl	%eax, %esi
	call	rk_inside
	movl	%eax, %ebp
	jmp	.Lrk_out
1:	movl	%r12d, %edi			/* a method that is not called is a value too */
	call	rk_row
	movq	(%rax), %rdi
	movq	16(%rbx), %rsi
	call	rk_method
	movq	%rax, %rdi
	testq	%rax, %rax
	je	2f
	call	rk_open
	jmp	.Lrk_out
2:	movl	%r12d, %edi
	movq	16(%rbx), %rsi
	leaq	rk_none(%rip), %rdx
	call	rk_wrong
	jmp	.Lrk_out
.Lrk_clos:					/* |a| e */
	xorl	%r12d, %r12d
1:	cmpl	8(%rbx), %r12d
	jge	2f
	movq	16(%rbx), %rax
	movq	(%rax,%r12,8), %r13
	movq	%r12, %r14			/* is it one of those before it? */
11:	decq	%r14
	js	12f
	movq	16(%rbx), %rax
	movq	(%rax,%r14,8), %rdi
	movq	%r13, %rsi
	cmpw	$'_', (%rsi)
	je	12f
	call	qcmp
	testl	%eax, %eax
	jne	11b
	leaq	rk_tpar(%rip), %rdi
	movq	%r13, %rsi
	movl	chk_loc(%rip), %edx
	movl	%edx, %ecx
	call	rk_again
12:	movq	%r13, %rdi
	movl	$1, %esi
	call	rk_make
	incq	%r12
	jmp	1b
2:	incl	rk_in_clos(%rip)
	movq	48(%rbx), %rdi
	call	rk_e
	movl	rk_want(%rip), %r12d		/* its ^ is not of the function */
	movl	$1, rk_want(%rip)
	pushq	rk_blgave(%rip)
	pushq	%rax
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	rk_s
	popq	%rax
	popq	rk_blgave(%rip)
	cmpl	$0, rk_lost(%rip)		/* what is last in it is what it gives */
	je	21f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	movl	$1, %edx
	call	rk_alone
21:	movl	%r12d, rk_want(%rip)
	decl	rk_in_clos(%rip)
	movl	80(%rbx), %ebp			/* its kind is itself */
	testl	%ebp, %ebp
	jne	.Lrk_out
	movl	$6, %edi
	movl	%ebx, %esi
	movq	%rbx, %rdx
	shrq	$32, %rdx
	call	rk_mk
	movl	%eax, 80(%rbx)
	movl	%eax, %ebp
	jmp	.Lrk_out
.Lrk_apply:					/* e(a), and e.m(a) */
	call	.Lrk_args
	movq	48(%rbx), %r12
	movq	%r12, %rdi
	cmpl	$11, (%r12)
	je	1f
	call	rk_e
	leaq	rk_itself(%rip), %rsi
13:	movl	%eax, %edi			/* the closure of the kind edi, that is called rsi there */
	movq	%rbx, %rdx
	movq	128(%rsp), %rcx
	call	rk_clos
	movl	%eax, %ebp
	jmp	.Lrk_out
1:	movq	48(%r12), %rdi
	call	rk_e
	movl	%eax, %r13d
	movl	%eax, %edi
	call	rk_isrec
	je	2f
	movl	%r13d, %edi
	movq	16(%r12), %rsi
	call	rk_nofield
	jmp	.Lrk_out
2:	movl	%r13d, %edi			/* a closure that is in a field */
	movq	16(%r12), %rsi
	call	rk_field
	testl	%eax, %eax
	js	21f
	movl	%r13d, %edi
	movl	%eax, %esi
	call	rk_inside
	movq	16(%r12), %rsi
	jmp	13b
21:	movl	%r13d, %edi
	movq	16(%r12), %rsi
	movq	%rbx, %rdx
	movq	128(%rsp), %rcx
	call	rk_ask
	movl	%eax, %ebp
	jmp	.Lrk_out
.Lrk_call:					/* f(a), and v.m(a) */
	call	.Lrk_args
	leaq	n_asf(%rip), %rax
	cmpq	%rax, 24(%rbx)
	jne	0f
	movl	8(%rbx), %r12d
	movl	$5, %ebp
9:	decl	%r12d
	js	.Lrk_out
	movl	%ebp, %edi
	call	rk_list
	movl	%eax, %ebp
	jmp	9b
0:
	movq	24(%rbx), %rdi
	call	rk_var
	testl	%eax, %eax			/* a closure */
	js	14f
	cltq
	leaq	rk_vr(%rip), %rdx
	movb	$1, (%rdx,%rax)
	leaq	rk_vk(%rip), %rdx
	movl	(%rdx,%rax,4), %eax
	movq	24(%rbx), %rsi
	jmp	13b
14:
	movq	24(%rbx), %rcx			/* its last point */
	xorl	%r13d, %r13d
1:	movzbl	(%rcx), %eax
	cmpl	$'.', %eax
	cmove	%rcx, %r13
	incq	%rcx
	testl	%eax, %eax
	jne	1b
	xorl	%r15d, %r15d
	movq	24(%rbx), %rdi
	testq	%r13, %r13
	jne	11f
	call	rk_hash				/* no function has that name: one of the language, and nobody has to look for it */
	andl	$8191, %eax
	leaq	rk_fh(%rip), %rcx
	btl	%eax, (%rcx)
	jnc	12f
	leaq	rk_ch(%rip), %rcx
	btl	%eax, (%rcx)
	jnc	10f
	movq	24(%rbx), %rdi			/* one that no other module gives: this one, or the language */
	call	cs_core
	testl	%eax, %eax
	jne	12f
10:	movq	24(%rbx), %rdi
11:	call	find_fn
	movq	%rax, %r15
12:
	testq	%r13, %r13
	je	2f
	movb	$0, (%r13)			/* is there a variable before the point? */
	movq	24(%rbx), %rdi
	call	rk_var
	movb	$'.', (%r13)
	testl	%eax, %eax
	js	31f
	testq	%r15, %r15
	jne	.Lrk_out
	cltq
	leaq	rk_vr(%rip), %rdx
	movb	$1, (%rdx,%rax)
	leaq	rk_vk(%rip), %rdx
	movl	(%rdx,%rax,4), %edi
	leaq	1(%r13), %rsi
	movq	%rbx, %rdx
	movq	128(%rsp), %rcx
	call	rk_ask
	movl	%eax, %ebp
	jmp	.Lrk_out
2:	call	rk_does
	movq	24(%rbx), %rdi			/* one of the language? */
	call	rk_knows
	movl	%eax, %r13d
	testq	%r15, %r15
	jne	22f
	movq	%rbx, %rdi
	movq	128(%rsp), %rsi
	call	rk_builtin
	movq	24(%rbx), %rdi			/* get_or: other is of the kind the list has */
	leaq	gor_nm(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	22f
	cmpl	$3, 40(%rbx)
	jne	22f
	movq	128(%rsp), %rax
	movl	(%rax), %edi
	call	rk_elem
	movl	%eax, %ebp
	movq	128(%rsp), %rax
	movl	8(%rax), %edi
	movl	%ebp, %esi
	call	rk_fits
	testl	%eax, %eax
	jne	22f
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	22f
	movq	128(%rsp), %rax
	movl	(%rax), %edi
	call	rk_elem
	movl	%eax, %edi
	leaq	rk_txt+256(%rip), %rsi
	call	rk_word
	movq	128(%rsp), %rax
	movl	8(%rax), %edi
	leaq	rk_txt(%rip), %rsi
	call	rk_word
	leaq	rk_txt+256(%rip), %rdx
	movq	24(%rbx), %rsi
	movl	$3, %ecx
	leaq	rk_txt(%rip), %r8
	leaq	rk_takes_no(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
22:	testl	%r13d, %r13d
	jne	4f
	testq	%r15, %r15
	jne	31f
	movq	24(%rbx), %rdi			/* list_map gives a list of what its function gives */
	leaq	rk_lmap(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	31f
	cmpl	$2, 40(%rbx)
	jne	31f
	call	rk_does
	movq	128(%rsp), %rax
	movl	(%rax), %edi
	movl	4(%rax), %r12d
	call	rk_elem
	movl	%eax, rk_gets(%rip)
	movl	%r12d, %edi
	call	rk_isfn
	jne	223f
	cmpl	$10, (%rax)
	je	222f
	movl	4(%rax), %ecx			/* one that does not take one is said already */
	movl	8(%rax), %edx
	shlq	$32, %rdx
	orq	%rcx, %rdx
	cmpl	$1, 8(%rdx)
	jne	223f
	movl	%r12d, %edi
	leaq	rk_gets(%rip), %rsi
	cmpl	$0, (%rsi)			/* of a list with nothing */
	jne	221f
	movl	$1, (%rsi)
221:	call	rk_cbody
	testl	%edx, %edx
	je	224f
	movl	%r12d, %edi
	leaq	rk_gets(%rip), %rsi
	movl	$5, (%rsi)
	call	rk_cbody
	jmp	224f
222:	movl	%r12d, %edi
	call	rk_fout
	jmp	224f
223:	movl	$1, %eax
224:	movl	$1, %edi
	testl	%eax, %eax
	cmovne	%eax, %edi
	call	rk_list
	movl	%eax, %ebp
	jmp	.Lrk_out
31:	call	rk_does
3:	testq	%r15, %r15
	jne	32f
	testq	%r13, %r13
	jne	.Lrk_out
	movq	24(%rbx), %rdi			/* Some(x), Pt(3) */
	movl	40(%rbx), %esi
	movq	128(%rsp), %rdx
	call	rk_makes
	movl	%eax, %ebp
	jmp	.Lrk_out
32:	movq	%r15, %rdi
	call	rk_open
	movq	%r15, %rdi
	movq	32(%rbx), %rsi
	movq	128(%rsp), %rdx
	movl	40(%rbx), %ecx
	xorl	%r8d, %r8d
	call	rk_takes
	movq	%r15, %rdi
	call	rk_gives
	movl	%eax, %ebp
	jmp	.Lrk_out
4:	testq	%r15, %r15			/* this module has its own */
	jne	3b
	movl	%r13d, %ebp			/* always the same kind */
	subl	$'0', %ebp
	js	41f
	cmpl	$5, %ebp
	jbe	.Lrk_out
	movl	(%rsp), %ebp
	cmpl	$'j', %r13d
	je	44f
	cmpl	$'J', %r13d
	je	47f
	cmpl	$'O', %r13d
	je	451f
	cmpl	$'A', %r13d
	je	48f
	cmpl	$'D', %r13d
	je	49f
	cmpl	$'V', %r13d
	je	40f
	cmpl	$'X', %r13d
	je	481f
	cmpl	$'T', %r13d
	je	482f
	cmpl	$'B', %r13d
	je	60f
	cmpl	$'G', %r13d
	je	601f
	cmpl	$'E', %r13d
	je	602f
	cmpl	$'F', %r13d
	je	603f
	cmpl	$'W', %r13d
	je	605f
	cmpl	$'P', %r13d
	je	606f
	cmpl	$'H', %r13d
	je	607f
	cmpl	$'q', %r13d
	je	46f
	cmpl	$'o', %r13d
	je	45f
	cmpl	$'n', %r13d
	je	6f
	cmpl	$'p', %r13d
	je	61f
	cmpl	$'c', %r13d
	jae	51f
41:	movl	$3, %edi			/* a list of texts, or of numbers */
	cmpl	$'S', %r13d
	je	42f
	movl	$2, %edi
42:	call	rk_list
	movl	%eax, %ebp
	jmp	.Lrk_out
44:	movl	%ebp, %edi			/* json_stringify(x) */
	movl	$8, %esi
	call	rk_holds
	testl	%eax, %eax
	je	441f
	movl	%ebp, %edi
	call	rk_tellnot
441:	movl	$3, %ebp
	jmp	.Lrk_out
47:	movl	$1, %ebp			/* json_read(x,T): Result[T,S] */
	cmpl	$2, 40(%rbx)
	jne	.Lrk_out
	movq	32(%rbx), %rax
	movq	8(%rax), %r12
	cmpl	$1, (%r12)
	jne	471f
	movq	8(%r12), %r13
	testq	%r13, %r13
	je	471f
	shlq	$4, %r13
	addq	rk_asc(%rip), %r13
	movq	-16(%r13), %rdi
	movq	-8(%r13), %rsi
	movq	16(%r12), %rax
	cmpb	$1, (%rax)			/* it was done before */
	jne	470f
	call	rk_jdesc
	testq	%rax, %rax
	je	472f
	movq	%rax, 16(%r12)
	movq	-16(%r13), %rdi
	movq	-8(%r13), %rsi
470:	call	rk_kind
	movl	%eax, %esi
	movl	$3, %edx
	movl	$8, %edi
	call	rk_mk
	movl	%eax, %ebp
	jmp	.Lrk_out
471:	leaq	rk_jno(%rip), %rdi
	jmp	473f
472:	leaq	rk_jcannot(%rip), %rdi
	movq	rk_jbad(%rip), %rsi
473:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	.Lrk_out
	xorl	%eax, %eax
	call	al_die
	jmp	.Lrk_out
40:	movl	4(%rsp), %ebp			/* v//get(n,first): what first is (values.S) */
	jmp	.Lrk_out
60:	movl	%ebp, %esi			/* box(v) */
	xorl	%edx, %edx
	movl	$13, %edi
	call	rk_mk
	movl	%eax, %ebp
	jmp	.Lrk_out
601:	movl	%ebp, %edi			/* box_get(b): what is in it */
	call	rk_inbox
	movl	%eax, %ebp
	leaq	n_by_box_geti(%rip), %rcx
	leaq	n_by_box_get(%rip), %rdx
604:	cmpl	$2, %ebp			/* an I: the one that gives a number (box.S). Each time that it is looked at, as the last time all kinds are known */
	cmovne	%rdx, %rcx
	movl	rk_trying(%rip), %eax
	orl	rk_in_clos(%rip), %eax
	cmovne	%rdx, %rcx
	movq	%rcx, 24(%rbx)
	jmp	.Lrk_out
602:	movl	%ebp, %edi			/* box_at(b,i): one thing of that */
	call	rk_inbox
	movl	%eax, %r12d
	movl	%eax, %edi
	call	rk_ofwhat
	testl	%eax, %eax
	js	609f
	movl	%eax, %ebp
	movl	%r12d, %edi
	call	rk_at_kind
	cmpl	$3, (%rax)			/* the place of a map is a name */
	leaq	n_by_box_at(%rip), %rcx
	movq	%rcx, %rdx
	je	604b
	cmpl	$2, 4(%rsp)
	jne	604b
	leaq	n_by_box_ati(%rip), %rcx
	jmp	604b
603:	movl	%ebp, %edi			/* box_find(b,k): Some of one thing of its map */
	call	rk_inbox
	movl	%eax, %ebp
	jmp	45f
605:	movl	%ebp, %edi			/* box_set(b,v): v is of the type that the box has */
	call	rk_inbox
	movl	%eax, %edi
	movl	4(%rsp), %esi
	movl	$2, %ecx
	jmp	608f
607:	movl	%ebp, %edi			/* box_push(b,v) */
	call	rk_inbox
	movl	%eax, %edi
	call	rk_at_kind
	movl	$1, %edi
	cmpl	$1, (%rax)
	jne	6071f
	movl	4(%rax), %eax
	jmp	6072f
6071:	cmpl	$2, (%rax)
	jne	609f
	movl	4(%rax), %edi
6072:	movl	4(%rsp), %esi
	movl	$2, %ecx
	jmp	608f
606:	movl	%ebp, %edi			/* box_put(b,i,v) */
	call	rk_inbox
	movl	%eax, %r12d
	movl	%eax, %edi
	call	rk_ofwhat
	testl	%eax, %eax
	js	609f
	movl	%eax, %edi
	movl	8(%rsp), %esi
	movl	$3, %ecx
608:	movl	$1, %ebp			/* does esi go where edi is? It is the argument ecx */
	pushq	%rdi
	pushq	%rsi
	pushq	%rcx
	subq	$8, %rsp
	call	rk_fits
	addq	$8, %rsp
	popq	%rcx
	popq	%rsi
	popq	%rdi
	testl	%eax, %eax
	jne	.Lrk_out
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	.Lrk_out
	pushq	%rcx
	pushq	%rcx
	call	rk_words
	popq	%rcx
	popq	%rcx
	movq	%rdx, %r8
	movq	%rax, %rdx
	movq	24(%rbx), %rsi
	leaq	rk_takes_no(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	jmp	.Lrk_out
609:	movl	%ebp, %edi			/* the box has nothing with places */
	movl	$1, %ebp
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	.Lrk_out
	leaq	rk_txt(%rip), %rsi
	call	rk_word
	leaq	rk_txt(%rip), %r8
	movl	$1, %ecx
	leaq	rk_places(%rip), %rdx
	movq	24(%rbx), %rsi
	leaq	rk_takes_no(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	jmp	.Lrk_out
481:	call	rk_bytes
	movl	%eax, %ebp
	jmp	.Lrk_out
482:	movl	$3, %esi			/* text_of(b): Some of a text */
	jmp	452f
48:	movl	%ebp, %edi			/* map_at(m,k): what the map has */
	call	rk_at_kind
	movl	$1, %ebp
	cmpl	$3, (%rax)
	jne	.Lrk_out
	movl	8(%rax), %ebp
	jmp	.Lrk_out
49:	movl	%ebp, %edi			/* map_del(m,k): the same map */
	call	rk_at_kind
	cmpl	$3, (%rax)
	je	.Lrk_out
	movl	$1, %ebp
	jmp	.Lrk_out
45:	movl	%ebp, %edi			/* map_get(m,k): Some of what the map has */
	call	rk_at_kind
	movl	$1, %esi
	cmpl	$3, (%rax)
	jne	451f
	movl	8(%rax), %esi
	jmp	452f
451:	movl	$1, %esi
452:	xorl	%edx, %edx
	movl	$7, %edi
	call	rk_mk
	movl	%eax, %ebp
	jmp	.Lrk_out
46:	cmpl	$2, 40(%rbx)			/* or_else(x,other): from here on it is another thing, that works other out only when it has to */
	jne	461f
	movq	32(%rbx), %rax
	movq	(%rax), %rcx
	movq	8(%rax), %rdx
	movl	$15, (%rbx)
	movq	%rcx, 48(%rbx)
	movq	%rdx, 56(%rbx)
	movq	$0, 24(%rbx)
	movq	$0, 32(%rbx)
	movl	$0, 40(%rbx)
	movq	128(%rsp), %rax
	movl	(%rax), %edi
	movl	4(%rax), %esi
	call	rk_orelse
	movl	%eax, %ebp
	jmp	.Lrk_out
461:	movl	$1, %ebp			/* text.S says how many it takes */
	jmp	.Lrk_out
51:	cmpl	$'l', %r13d			/* the same list, or a part of it */
	je	7f
	call	.Lrk_said
	movl	4(%rsp), %edi			/* with one more, that is the second argument, or the third */
	cmpl	$'c', %r13d
	je	5f
	movl	8(%rsp), %edi
	cmpl	$'d', %r13d
	je	5f
	movl	%ebp, %edi			/* one of them */
	call	rk_elem
	movl	%eax, %ebp
	jmp	.Lrk_out
5:	call	rk_list
	movl	%eax, %esi
	movl	%ebp, %edi
	call	rk_both
	movl	%eax, %ebp
	jmp	.Lrk_out
6:	xorl	%edx, %edx			/* a map with nothing, */
	xorl	%ebp, %ebp
	jmp	62f
61:	call	.Lrk_said			/* and one with one more: its names are texts */
	movl	8(%rsp), %edx
62:	movl	$3, %edi
	movl	$3, %esi
	call	rk_mk
	movl	%eax, %esi
	movl	%ebp, %edi
	call	rk_both
	movl	%eax, %ebp
	jmp	.Lrk_out
7:	movl	%ebp, %edi
	testl	%edi, %edi
	je	.Lrk_out
	call	rk_at_kind
	cmpl	$2, (%rax)
	je	.Lrk_out
	movl	%ebp, %edi			/* it is no list, and that is said: what it gives is one */
	movl	$1, %ebp
	cmpl	%ebp, %edi
	je	.Lrk_out
	movl	%ebp, %edi
	call	rk_list
	movl	%eax, %ebp
.Lrk_out:
	call	rk_seen_get			/* get of a list that is written, at an index that is written (#1036) */
	movl	%ebp, %eax
	addq	$152, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* rbx the expression of rk_e. When it is get or list_set of a written list at a written index outside it, --check says E515. */
	.type	rk_seen_get, @function
rk_seen_get:
	testq	%rbx, %rbx
	je	9f
	cmpl	$3, (%rbx)
	jne	9f
	movl	40(%rbx), %eax
	subl	$2, %eax
	cmpl	$1, %eax
	ja	9f
	pushq	%rbx
	pushq	%r12
	movq	24(%rbx), %rdi
	call	rk_var
	testl	%eax, %eax
	jns	8f
	movq	24(%rbx), %rdi
	leaq	rk_getn(%rip), %rsi
	cmpl	$2, 40(%rbx)
	je	3f
	leaq	.Lsurf_lset(%rip), %rsi
3:	call	qcmp
	testl	%eax, %eax
	jne	8f
	movq	24(%rbx), %rdi
	call	find_fn
	testq	%rax, %rax
	jne	8f
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	cmpl	$7, (%rdi)
	jne	8f
	movl	80(%rdi), %r12d
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	rk_const
	testl	%eax, %eax
	je	8f
	testq	%rdx, %rdx
	js	1f
	movslq	%r12d, %rax
	cmpq	%rax, %rdx
	jl	8f
1:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	8f
	leaq	rk_getfar(%rip), %rdi
	movq	24(%rbx), %rsi
	movl	%r12d, %ecx
	xorl	%eax, %eax
	call	al_die
8:	popq	%r12
	popq	%rbx
9:	ret
/* push(xs,1), list_set(xs,i,1) and map_set(m,k,1): when xs or m was declared with F inside, that 1 is an F. Declared: a parameter that never is
 * something else, a field, what a function gives. In one that is only made here it is the I that it says */
.Lrk_said:
	movl	8(%rsp), %edi
	call	rk_at_kind
	movl	4(%rax), %ecx
	cmpl	$2, (%rax)
	je	1f
	movl	8(%rax), %ecx
	cmpl	$3, (%rax)
	jne	9f
1:	cmpl	$5, %ecx
	jne	9f
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	cmpl	$11, (%rdi)
	je	2f
	cmpl	$3, (%rdi)
	je	11f
	cmpl	$2, (%rdi)
	jne	9f
	movq	16(%rdi), %rdi
	call	rk_var
	cmpl	rk_pars(%rip), %eax
	jae	9f
	jmp	2f
11:	movq	24(%rdi), %rdi			/* not list_rev and those */
	call	rk_knows
	testl	%eax, %eax
	jne	9f
2:	movl	$1, %r12d			/* which one is the value */
	cmpl	$'c', %r13d
	je	3f
	movl	$2, %r12d
3:	cmpl	$2, 8(%rsp,%r12,4)
	jne	9f
	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	call	rk_float
	testl	%eax, %eax
	je	9f
	movl	$5, 8(%rsp,%r12,4)
9:	ret
.Lrk_args:					/* the arguments, or the values of the fields: 32 where, 40 how many */
	subq	$8, %rsp
	leaq	16(%rsp), %r14
	movl	$1, (%r14)
	movl	$1, 4(%r14)
	movl	$1, 8(%r14)
	movl	40(%rbx), %edi
	cmpl	$32, %edi
	jbe	1f
	shlq	$2, %rdi
	call	al_aalloc
	movq	%rax, %r14
1:	movq	%r14, 128+16(%rsp)
	xorl	%r12d, %r12d
2:	cmpl	40(%rbx), %r12d
	jge	3f
	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	call	rk_e
	movl	%eax, (%r14,%r12,4)
	incq	%r12
	jmp	2b
3:	addq	$8, %rsp
	ret

/* the pattern rdi, for a value of the kind esi */
	.type	rk_p, @function
rk_p:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movl	%esi, %ebp
	xorl	%r12d, %r12d
	movl	(%rbx), %eax
	cmpl	$14, %eax
	je	2f
	cmpl	$15, %eax
	je	1f
	cmpl	$2, %eax
	jne	9f
	movq	%rbx, %rdi
	call	rk_cell
	testl	%eax, %eax
	jne	9f
	movq	16(%rbx), %rdi
	movl	%ebp, %esi
	call	rk_make
	jmp	9f
1:	movl	$-1, %r14d			/* Some(v): which case of the kind it is */
	movl	%ebp, %edi
	call	rk_at_kind
	movl	(%rax), %eax
	btl	%eax, rk_opened(%rip)
	jnc	11f
	movl	%ebp, %edi
	movq	16(%rbx), %rsi
	call	rk_case_no
	movl	%eax, %r14d
11:	cmpl	40(%rbx), %r12d
	jge	9f
	movl	$1, %esi
	testl	%r14d, %r14d
	js	12f
	movl	%ebp, %edi
	movl	%r14d, %esi
	movl	%r12d, %edx
	call	rk_case_has
	movl	%eax, %esi
12:	movq	24(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	call	rk_p
	incq	%r12
	jmp	11b
2:	movl	%ebp, %edi			/* P{a:b}: the name is all that is looked at, so the kind of the value goes first */
	call	rk_isrec
	jne	3f
	call	rk_row
	movq	(%rax), %rdi
	movq	16(%rbx), %rsi
	call	qcmp
	testl	%eax, %eax
	je	4f
3:	movq	16(%rbx), %rdi
	call	rk_made
	movq	16(%rbx), %rdi
	xorl	%esi, %esi
	call	rk_of
	movl	%eax, %ebp
4:	cmpl	40(%rbx), %r12d
	jge	9f
	movl	$1, %r14d
	cmpl	$1, %ebp
	je	6f
	movl	%ebp, %edi
	movq	24(%rbx), %rax
	movq	(%rax,%r12,8), %rsi
	movq	%rsi, %r13
	call	rk_field
	testl	%eax, %eax
	jns	5f
	movl	%ebp, %edi
	movq	%r13, %rsi
	leaq	rk_none(%rip), %rdx
	call	rk_wrong
	jmp	6f
5:	movl	%ebp, %edi
	movl	%eax, %esi
	call	rk_inside
	movl	%eax, %r14d
6:	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	movl	%r14d, %esi
	call	rk_make
	incq	%r12
	jmp	4b
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the statement rbx, x = e, gives it a value of the kind esi: that is the type that x was made with, or E325. A number that is written can be an F,
 * and what nobody knows can be anything. > eax the kind that x gets */
	.type	rk_change, @function
rk_change:
	movl	%esi, %eax
	cmpl	$0, rk_trying(%rip)
	jne	9f
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	%esi, %r12d
	movq	8(%rbx), %rdi
	call	rk_var
	testl	%eax, %eax
	js	8f
	movslq	%eax, %r13
	leaq	rk_dk(%rip), %rcx
	movl	(%rcx,%r13,4), %r14d
	movl	%r14d, %edi
	call	rk_at_kind
	cmpl	$1, %r14d
	jbe	8f
	cmpl	$2, (%rax)
	jne	1f
	cmpl	$1, 4(%rax)			/* a list of anything */
	je	8f
1:	movq	16(%rbx), %rdi
	call	rk_several
	movl	%r14d, %edi
	movl	%r12d, %esi
	call	rk_same_ty
	testl	%eax, %eax
	jne	8f
	movl	$0, rk_num(%rip)
	cmpl	$5, %r14d
	je	2f
	movl	%r14d, %edi
	call	rk_at_kind
	cmpl	$2, (%rax)
	jne	3f
2:	movq	16(%rbx), %rdi
	movl	%r12d, %esi
	movl	%r14d, %edx
	call	rk_bad
	testl	%eax, %eax
	jne	3f
	movl	%r14d, %r12d			/* it is written as an F */
	jmp	8f
3:	cmpl	$0, rk_say(%rip)
	jne	4f
	call	rk_later
	jmp	8f
4:	movl	%r14d, %edi
	movl	%r12d, %esi
	call	rk_words
	movq	%rax, %rdx
	leaq	rk_txt+256(%rip), %r8
	leaq	rk_dl(%rip), %rax
	movl	(%rax,%r13,4), %ecx
	andl	$0xfffff, %ecx
	leaq	rk_turned(%rip), %rdi
	cmpl	rk_pars(%rip), %r13d
	jb	6f
	cmpl	$2, %r14d
	jne	7f
	cmpl	$5, %r12d
	jne	5f
	leaq	rk_turnedf(%rip), %rdi
	jmp	5f
7:	cmpl	$5, %r14d
	jne	5f
	cmpl	$2, %r12d
	jne	5f
	leaq	rk_turnedi(%rip), %rdi
	jmp	5f
6:	movq	%r8, %rcx
	leaq	rk_turnedp(%rip), %rdi
5:	movq	8(%rbx), %rsi
	xorl	%eax, %eax
	call	al_die
8:	movl	%r12d, %eax
	popq	%r14
	popq	%r13
	popq	%r12
9:	ret

/* is the expression rdi, that goes to a variable or that a loop goes over, a list that is written with several types? (E325) */
	.type	rk_several, @function
rk_several:
	testq	%rdi, %rdi
	je	9f
	cmpl	$7, (%rdi)
	jne	9f
	cmpl	$0, 84(%rdi)
	je	9f
	cmpl	$0, rk_trying(%rip)
	jne	9f
	cmpl	$0, rk_say(%rip)
	je	rk_later
	leaq	rk_severals(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
9:	ret

/* the statement rbx, without the blocks in it: what its cases look at, of a #, goes to rk_hd */
	.local	rk_hd
	.comm	rk_hd, 4, 4
	.type	rk_head1, @function
rk_head1:
	pushq	$0
	movl	4(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	movq	16(%rbx), %rdi
	call	rk_e
	movl	%eax, %esi
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	5f
51:	cmpl	$3, %eax
	jne	11f
	movq	16(%rbx), %rdi
	call	rk_gave
	jmp	2f
11:	decl	%eax				/* 1 := and 2 = */
	cmpl	$1, %eax
	ja	2f
	jb	12f
	call	rk_change			/* x = e */
	movl	%eax, %esi
	movq	8(%rbx), %rdi
	call	rk_bind
	jmp	13f
12:	movq	8(%rbx), %rdi
	movq	(%rdi), %rax			/* defer ^1: what the function gives, that waits for what a defer has (defer.S) */
	movabsq	$'d'|'e'<<8|'f'<<16|'e'<<24|'r'<<32|' '<<40|'^'<<48, %rcx
	shlq	$8, %rax
	shlq	$8, %rcx
	cmpq	%rcx, %rax
	jne	0f
	movq	16(%rbx), %rdi
	call	rk_gave
	movl	rk_want(%rip), %esi
	movq	8(%rbx), %rdi
0:	call	rk_make
	movq	16(%rbx), %rdi
	call	rk_several
13:
2:	movq	24(%rbx), %rdi
	call	rk_e
	movl	%eax, rk_hd(%rip)		/* of a #: what its cases look at */
	movl	(%rbx), %ecx			/* 4 a ?  5 a @ */
	subl	$4, %ecx
	cmpl	$1, %ecx
	ja	21f
	movl	%eax, %edi
	call	rk_cond
21:
	movq	120(%rbx), %rdi			/* the list of a loop, and its variable */
	call	rk_e
	pushq	%rax
	movq	120(%rbx), %rdi
	call	rk_several
	popq	%rax
	movl	%eax, %edi
	call	rk_round
	movl	%eax, %esi
	movq	112(%rbx), %rdi
	call	rk_make
	popq	%rax
	ret
5:	movl	$0, 108(%rbx)			/* a Result that nobody takes: rk_alone says it, when it is not what the function gives */
	cmpl	$1, %esi
	jbe	51b
	movl	%esi, %edi
	call	rk_at_kind
	cmpl	$8, (%rax)
	movl	$0, %eax
	jne	51b
	movl	%esi, 108(%rbx)
	movl	$1, rk_lost(%rip)
	jmp	51b

/* a loop goes over what is of the kind edi: a list (E319) > eax the kind of each round */
rk_round:
	pushq	%rdi
	call	rk_at_kind
	movq	(%rsp), %rdi
	cmpl	$2, (%rax)
	je	1f
	movl	(%rax), %ecx
	movl	$2, %eax			/* Bytes: each one is an I */
	cmpl	$12, %ecx
	je	2f
	xorl	%esi, %esi
	leaq	rk_noround(%rip), %rdx
	call	rk_nothere
1:	popq	%rdi
	jmp	rk_elem
2:	popq	%rdi
	ret

/* it has a mistake: nobody knows what its variables have, from here on */
rk_unknown:
	subq	$8, %rsp
	movl	$1, rk_hd(%rip)
	movl	(%rbx), %eax
	decl	%eax				/* 1 := and 2 = */
	cmpl	$1, %eax
	ja	1f
	movq	8(%rbx), %rdi
	call	2f
1:	movq	112(%rbx), %rdi
	addq	$8, %rsp
2:	testq	%rdi, %rdi
	je	3f
	pushq	%rdi
	movl	$1, %esi
	call	rk_make
	popq	%rdi
	subq	$8, %rsp
	call	rk_var
	addq	$8, %rsp
	testl	%eax, %eax
	js	3f
	leaq	rk_vk(%rip), %rcx
	movl	$1, (%rcx,%rax,4)
	leaq	rk_dk(%rip), %rcx
	movl	$1, (%rcx,%rax,4)
3:	ret
/* rdi(rsi, rdx), of the statement or expression r8, that is not looked at when it had a mistake > eax 1 it has one. Only when all are said */
rk_guard:
	pushq	%r8
	pushq	%rdi
	subq	$8, %rsp
	movq	%r8, %rdi
	call	mist_is
	testl	%eax, %eax
	jne	1f
	movq	8(%rsp), %rdi
	call	mist_try
	testl	%eax, %eax
	je	1f
	movq	16(%rsp), %rdi
	call	mist_bad
	movl	$1, %eax
1:	addq	$24, %rsp
	ret
/* is it time to say what is wrong, all of it? > ZF no */
rk_every1:
	movl	mist_on(%rip), %eax
	andl	rk_say(%rip), %eax
	ret
/* the expression rdi, of a contract */
rk_e1:	call	rk_every1
	je	rk_e
	testq	%rdi, %rdi
	je	rk_e
	movq	%rdi, %r8
	movq	%rdi, %rsi
	leaq	rk_e(%rip), %rdi
	jmp	rk_guard

/* the statements rdi, esi of them */
	.type	rk_s, @function
rk_s:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movslq	%esi, %rbp
	testq	%rdi, %rdi
	je	9f
1:	decq	%rbp
	js	9f
	call	rk_every1
	jne	2f
	call	rk_head1
	jmp	21f
2:	movq	%rbx, %r8
	leaq	rk_head1(%rip), %rdi
	call	rk_guard
	testl	%eax, %eax
	je	21f
	call	rk_unknown
21:	movl	rk_hd(%rip), %r14d
	xorl	%r12d, %r12d
	cmpl	%r12d, 104(%rbx)
	jle	3f
	cmpl	$1, %r14d
	jbe	3f
	movq	%rbx, %rdi			/* are they the ones that it has, and all of them? */
	movl	%r14d, %esi
	call	rk_every1
	jne	22f
	call	rk_cases
	jmp	3f
22:	movq	80(%rbx), %r8
	movl	%esi, %edx
	movq	%rdi, %rsi
	leaq	rk_cases(%rip), %rdi
	call	rk_guard
3:	cmpl	104(%rbx), %r12d		/* the cases of a # */
	jge	4f
	movl	4(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	movq	80(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	movl	%r14d, %esi
	call	rk_p1
	movq	88(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r12,4), %esi
	call	rk_s
	incq	%r12
	jmp	3b
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	rk_s
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	rk_s
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	rk_s
	subq	$-128, %rbx
	jmp	1b
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the pattern rdi of what is of the kind esi */
rk_p1:	call	rk_every1
	je	rk_p
	movq	%rdi, %r8
	movl	%esi, %edx
	movq	%rdi, %rsi
	leaq	rk_p(%rip), %rdi
	jmp	rk_guard

rk_last1:					/* the last statement, rbx, is an expression: what the function gives */
	subq	$8, %rsp
	movq	16(%rbx), %rdi
	call	rk_e
	movl	%eax, %esi
	movq	16(%rbx), %rdi
	addq	$8, %rsp
	jmp	rk_gave

/* f/a()>L[I]{[1]}: what is last in the rsi statements rdi is what the function gives, also in each case of a ? or a # */
	.type	rk_last, @function
rk_last:
	testl	%esi, %esi
	jle	9f
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movslq	%esi, %rbx
	decq	%rbx
	shlq	$7, %rbx
	addq	%rdi, %rbx
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	1f
	cmpl	$4, %eax
	je	2f
	cmpl	$6, %eax
	jne	8f
	xorl	%r12d, %r12d
3:	cmpl	104(%rbx), %r12d
	jge	8f
	movq	88(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r12,4), %esi
	call	rk_last
	incq	%r12
	jmp	3b
2:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	rk_last
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	rk_last
	jmp	8f
1:	movl	4(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	8f
	call	rk_every1
	jne	4f
	call	rk_last1
	jmp	8f
4:	movq	%rbx, %r8
	leaq	rk_last1(%rip), %rdi
	call	rk_guard
8:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
9:	ret

/* the function rdi, that is the number esi of the program. Ends the program when it asks a record for a field that it does not have,
 * makes one that is not whole, has a list of other things than it says, or uses what is private of another module */
	.globl	rk_check
	.type	rk_check, @function
rk_check:
	movslq	nfns(%rip), %rax
	shlq	$4, %rax
	cmpq	%rax, rk_fn+8(%rip)
	jne	8f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	chk_loc(%rip), %r13d
	movl	$0, rk_vc(%rip)
	movl	$0, rk_say(%rip)
	leaq	rk_vh(%rip), %rdi
	movl	$RKH/4, %ecx
	xorl	%eax, %eax
	rep stosq
	movslq	%esi, %rax
	shlq	$4, %rax
	addq	rk_fn(%rip), %rax
	movq	(%rax), %r12			/* its parameters */
	xorl	%ecx, %ecx
1:	cmpl	32(%rbx), %ecx
	jge	2f
	pushq	%rcx
	pushq	%rcx
	movq	rk_d(%rip), %rax
	movq	(%rax,%r12), %rdi
	addq	$16, %r12
	movq	(%rbx), %rsi
	call	rk_kind
	movl	%eax, %esi
	movslq	(%rsp), %rcx
	shlq	$4, %rcx
	addq	24(%rbx), %rcx
	movq	(%rcx), %rdi
	call	rk_make
	popq	%rcx
	popq	%rcx
	incl	%ecx
	jmp	1b
2:	movl	rk_vc(%rip), %eax
	movl	%eax, rk_pars(%rip)
	call	rk_unbound
	movq	%rbx, %rdi
	call	rk_gives
	movl	%eax, rk_want(%rip)
	cmpq	$0, 56(%rbx)			/* @post{ret.x>0} */
	je	3f
	leaq	rk_ret(%rip), %rdi
	movl	%eax, %esi
	call	rk_make
3:	movl	$4096, rk_left(%rip)
	movl	$0, rk_new(%rip)		/* until no kind changes that was asked for: nearly always once. If something is wrong then, once more to say it */
	movl	$0, rk_seen(%rip)
	movl	$0, chk_loc(%rip)
	movq	48(%rbx), %rdi
	call	rk_e1
	movq	56(%rbx), %rdi
	call	rk_e1
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	rk_s
	cmpl	$1, rk_want(%rip)
	je	4f
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	rk_last
4:	cmpl	$0, rk_lost(%rip)
	je	41f
	movl	$0, rk_lost(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	xorl	%edx, %edx
	cmpl	$0, 36(%rbx)
	setne	%dl
	call	rk_alone
41:	call	rk_every1			/* all of it was said */
	jne	5f
	cmpl	$0, rk_new(%rip)
	jne	3b
	cmpl	$0, rk_seen(%rip)
	je	5f
	movl	$1, rk_say(%rip)
	jmp	3b
5:
	movl	%r13d, chk_loc(%rip)
	popq	%r13
	popq	%r12
	popq	%rbx
8:	ret

/* ---- a function that says that it gives something, gives it -----------------------------------------------------------------------------
 * What a function gives is what a `^` says, or its last statement, when it is an expression. A `?` and a `#` that are last give what is last
 * in each case. A loop gives nothing: it may not have a round.
 */

/* is the condition rdi always true, always false, or not known? > eax 1, 0, or -1.
 * true, false, a written number, and == or != of two written numbers or of true and false. */
	.globl	rk_sureif
	.type	rk_sureif, @function
rk_sureif:
	testq	%rdi, %rdi
	je	8f
	movl	(%rdi), %ecx
	cmpl	$8, %ecx
	je	1f
	testl	%ecx, %ecx
	je	1f
	cmpl	$5, %ecx
	jne	8f
	movzbl	64(%rdi), %r8d
	cmpl	$'=', %r8d
	je	2f
	cmpl	$'!', %r8d
	jne	8f
2:	movq	48(%rdi), %rcx
	movq	56(%rdi), %rdx
	testq	%rcx, %rcx
	je	8f
	testq	%rdx, %rdx
	je	8f
	movl	(%rcx), %r9d
	cmpl	(%rdx), %r9d
	jne	8f
	testl	$~8, %r9d			/* two numbers, or two of true and false */
	jne	8f
	movq	8(%rcx), %rcx
	cmpq	8(%rdx), %rcx
	sete	%al
	movzbl	%al, %eax
	cmpl	$'!', %r8d
	jne	9f
	xorl	$1, %eax
	ret
1:	xorl	%eax, %eax
	cmpq	$0, 8(%rdi)
	setne	%al
	ret
8:	movl	$-1, %eax
9:	ret

/* is the condition rdi always true: true, 1, 1==1, not false? > eax */
	.type	rk_always, @function
rk_always:
	movl	(%rdi), %ecx
	cmpl	$8, %ecx
	je	1f
	testl	%ecx, %ecx
	je	1f
	xorl	%eax, %eax
	cmpl	$5, %ecx
	jne	9f
	cmpb	$'=', 64(%rdi)
	jne	9f
	movq	48(%rdi), %rcx
	movq	56(%rdi), %rdx
	movl	(%rcx), %r8d
	cmpl	(%rdx), %r8d
	jne	9f
	testl	$~8, %r8d			/* two numbers, or two of true and false */
	jne	9f
	movq	8(%rcx), %rcx
	cmpq	8(%rdx), %rcx
	sete	%al
	ret
1:	xorl	%eax, %eax
	cmpq	$0, 8(%rdi)
	setne	%al
9:	ret

/* is there a statement of the kind edx (3 ^, 8 break) in the rsi statements rdi? A break that is in another loop is of that one > eax */
	.type	rk_has, @function
rk_has:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rdi, %rbx
	movslq	%esi, %rbp
	movl	%edx, %r12d
	testq	%rdi, %rdi
	je	8f
1:	decq	%rbp
	js	8f
	movl	$1, %eax
	cmpl	%r12d, (%rbx)
	je	9f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	movl	%r12d, %edx
	call	rk_has
	testl	%eax, %eax
	jne	9f
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	movl	%r12d, %edx
	call	rk_has
	testl	%eax, %eax
	jne	9f
	cmpl	$8, %r12d
	je	2f
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	movl	%r12d, %edx
	call	rk_has
	testl	%eax, %eax
	jne	9f
2:	xorl	%r13d, %r13d
3:	cmpl	104(%rbx), %r13d
	jge	4f
	movq	88(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r13,4), %esi
	movl	%r12d, %edx
	call	rk_has
	testl	%eax, %eax
	jne	9f
	incq	%r13
	jmp	3b
4:	subq	$-128, %rbx
	jmp	1b
8:	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* does the program end in the expression rdi, that may be 0: is it exit(1), or a call of a function that always does that, or never ends? > eax */
	.type	rk_never, @function
rk_never:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	9f
	cmpl	$3, (%rdi)
	jne	9f
	cmpl	$8, rk_deep(%rip)		/* functions that call one another */
	jge	9f
	movq	24(%rbx), %rdi
	call	find_fn
	testq	%rax, %rax
	jne	1f
	movq	24(%rbx), %rdi
	leaq	rk_exit(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	jmp	9f
1:	movq	%rax, %r12
	movq	80(%r12), %rdi
	movl	88(%r12), %esi
	movl	$3, %edx
	call	rk_has
	xorl	$1, %eax
	je	9f
	movq	chk_mod(%rip), %rbx		/* its names mean what they mean there */
	movq	(%r12), %rax
	movq	%rax, chk_mod(%rip)
	incl	rk_deep(%rip)
	movq	80(%r12), %rdi
	movl	88(%r12), %esi
	xorl	%edx, %edx
	call	rk_ends
	decl	rk_deep(%rip)
	movq	%rbx, chk_mod(%rip)
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* does the pattern rdi take all that has its name? > eax */
	.type	rk_total, @function
rk_total:
	movl	$1, %eax
	movl	(%rdi), %ecx
	cmpl	$2, %ecx
	je	9f
	movslq	40(%rdi), %rdx
	cmpl	$14, %ecx
	je	2f
	xorl	%eax, %eax
	cmpl	$15, %ecx
	jne	9f
	movq	24(%rdi), %rcx			/* Some(v), and not Some(1) nor Some(Ok(v)) */
1:	decq	%rdx
	js	8f
	movq	(%rcx,%rdx,8), %rax
	cmpl	$2, (%rax)
	movl	$0, %eax
	jne	9f
	jmp	1b
2:	movq	32(%rdi), %rcx			/* P{x:a}, and not P{x:1} */
3:	decq	%rdx
	js	8f
	movq	(%rcx,%rdx,8), %rax
	cmpb	$'#', (%rax)
	movl	$0, %eax
	je	9f
	jmp	3b
8:	movl	$1, %eax
9:	ret


/* ---- Option, Result and the enums of the program: what they are made with, and what a match says of them ---------------------------------------- */

/* the case number esi of the kind edi, that is one of those > rax its name, 0 there are no more. edx how many things it carries, -1 nobody knows */
	.type	rk_case_at, @function
rk_case_at:
	call	rk_at_kind
	movl	(%rax), %ecx
	movl	4(%rax), %eax
	cmpl	$5, %ecx
	je	2f
	leaq	rk_pairs(%rip), %rdx		/* Some None Ok Err */
	cmpl	$8, %ecx
	jne	1f
	addq	$16, %rdx
1:	xorl	%eax, %eax
	cmpl	$2, %esi
	jae	9f
	movslq	%esi, %rcx
	movq	(%rdx,%rcx,8), %rax
	xorl	%edx, %edx
	cmpb	$'N', (%rax)
	setne	%dl
9:	ret
2:	movslq	%eax, %rcx
	leaq	(%rcx,%rcx,2), %rcx
	shlq	$3, %rcx
	movq	enums(%rip), %r8
	addq	%r8, %rcx
	xorl	%eax, %eax
	cmpl	16(%rcx), %esi
	jge	9b
	movq	8(%rcx), %rax
	movslq	%esi, %rdx
	movq	(%rax,%rdx,8), %rax
3:	cmpq	%rcx, %r8			/* those of the enums before it: one more for each, that surf_skip_payload was asked for before the first name */
	jae	4f
	movslq	16(%r8), %r9
	addq	$24, %r8
	testq	%r9, %r9
	je	3b
	leaq	1(%rdx,%r9), %rdx
	jmp	3b
4:	incq	%rdx
	shlq	$4, %rdx
	addq	rk_pay(%rip), %rdx
	movq	(%rdx), %rcx			/* rcx the type of the first one */
	movl	8(%rdx), %edx
	ret

/* the kind of the thing number edx that the case number esi of the kind edi carries > eax */
	.type	rk_case_has, @function
rk_case_has:
	pushq	%rbx
	pushq	%rdx
	movl	%edi, %ebx
	call	rk_at_kind
	movl	(%rax), %ecx
	cmpl	$5, %ecx
	je	1f
	movl	4(%rax), %ecx
	movl	8(%rax), %eax
	testl	%esi, %esi
	cmove	%ecx, %eax
	jmp	9f
1:	call	rk_case_at
	movq	(%rsp), %rax
2:	testq	%rcx, %rcx
	je	8f
	decl	%eax
	js	3f
	movq	24(%rcx), %rcx
	jmp	2b
3:	movl	%ebx, %edi
	call	rk_at_kind
	movslq	4(%rax), %rax
	shlq	$4, %rax
	addq	rk_enum(%rip), %rax
	movq	(%rax), %rsi
	movq	%rcx, %rdi
	call	rk_kind
	jmp	9f
8:	movl	$1, %eax
9:	popq	%rdx
	popq	%rbx
	ret

/* which case of the kind edi is called rsi > eax its number, -1 none */
	.type	rk_case_no, @function
rk_case_no:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movq	%rsi, %r12
	xorl	%r13d, %r13d
1:	movl	%ebx, %edi
	movl	%r13d, %esi
	call	rk_case_at
	testq	%rax, %rax
	je	8f
	movq	%rax, %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	9f
	incl	%r13d
	jmp	1b
8:	movl	$-1, %r13d
9:	movl	%r13d, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the enum that has a case called rdi, seen from this module > eax its kind, 1 there is none, or more than one. edx which case */
	.type	rk_case_of, @function
rk_case_of:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r12
	movl	$1, %r13d
	xorl	%ebx, %ebx
1:	cmpl	nenums(%rip), %ebx
	jge	9f
	movl	$5, %edi
	movl	%ebx, %esi
	xorl	%edx, %edx
	call	rk_mk
	movl	%eax, %r15d
	movl	%eax, %edi
	movq	%r12, %rsi
	call	rk_case_no
	testl	%eax, %eax
	js	2f
	movl	%eax, %r14d
	movq	%rbx, %rax
	shlq	$4, %rax
	addq	rk_enum(%rip), %rax
	movq	(%rax), %rsi
	movq	chk_mod(%rip), %rdi
	call	rk_sees
	testl	%eax, %eax
	je	2f
	cmpl	$1, %r13d
	movl	$1, %r13d
	jne	9f
	movl	%r15d, %r13d
2:	incl	%ebx
	jmp	1b
9:	movl	%r13d, %eax
	movl	%r14d, %edx
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi, that is no function and no variable, makes a value of esi things: the expression rbx, their kinds are at rdx > eax the kind of that, 1 nobody knows */
	.type	rk_makes, @function
rk_makes:
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	%rbp
	movq	%rdi, %r12
	movl	%esi, %r13d
	movq	%rdx, %r14
	movzbl	(%rdi), %eax
	subl	$'A', %eax
	cmpl	$25, %eax
	ja	3f
	leaq	rk_pairs(%rip), %rbp
	xorl	%r15d, %r15d
1:	movq	(%rbp,%r15,8), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	je	2f
	incl	%r15d
	cmpl	$4, %r15d
	jb	1b
3:	movl	$1, %eax
	cmpl	$0, nenums(%rip)
	je	9f
	movq	%r12, %rdi
	call	rk_case_of
	cmpl	$1, %eax
	je	9f
	movl	%eax, %ebp
	movl	%edx, %r15d
	movl	%eax, %edi
	movl	%edx, %esi
	call	rk_case_at
	testl	%edx, %edx
	js	8f
	cmpl	%edx, %r13d
	jne	7f
	pushq	$0
4:	movq	(%rsp), %rdx			/* each one is of the type that the enum says */
	cmpl	%r13d, %edx
	jge	6f
	movl	%ebp, %edi
	movl	%r15d, %esi
	call	rk_case_has
	movq	(%rsp), %rcx
	movl	%eax, 4(%rsp)
	movl	%eax, %edx
	movl	$0, rk_num(%rip)
	movq	32(%rbx), %rax
	movslq	%ecx, %rcx
	movq	(%rax,%rcx,8), %rdi
	movl	(%r14,%rcx,4), %esi
	call	rk_bad
	testl	%eax, %eax
	jne	5f
	movl	$0, 4(%rsp)
	incl	(%rsp)
	jmp	4b
5:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	6f
	movl	4(%rsp), %edi
	movl	%eax, %esi
	call	rk_words
	movq	%rdx, %rcx
	movq	%rax, %rdx
	movq	%r12, %rsi
	call	rk_advice9
	movq	%r9, %r8
	leaq	rk_carry(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
6:	popq	%rax
8:	movl	%ebp, %eax
9:	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	ret
2:	xorl	%eax, %eax			/* Some(x) is of the kind of x; None of any */
	testl	%r13d, %r13d
	je	21f
	movl	(%r14), %eax
21:	movl	%eax, %esi
	xorl	%edx, %edx
	cmpl	$3, %r15d
	jne	23f
	xchgl	%esi, %edx
23:	movl	$7, %edi
	cmpl	$2, %r15d
	jb	24f
	incl	%edi
24:	call	rk_mk
	jmp	9b
7:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	8b
	movq	%r12, %rsi
	movl	%r13d, %ecx
	leaq	rk_carries(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* the pattern rdi, 0 is `_` > eax 0 it takes everything  1 a case, called rdx, with r8d patterns at rcx  2 a number, a text, a record with one of those inside.
 * A name that begins with a capital letter is a case, also when there is none: it takes nothing */
	.type	rk_cell, @function
rk_cell:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	9f
	movl	(%rdi), %ecx
	cmpl	$2, %ecx
	je	2f
	cmpl	$15, %ecx
	je	1f
	movl	$2, %eax
	cmpl	$14, %ecx
	jne	9f
	call	rk_total
	xorl	$1, %eax
	addl	%eax, %eax
9:	ret
1:	movq	16(%rdi), %rdx
	movq	24(%rdi), %rcx
	movl	40(%rdi), %r8d
	movl	$1, %eax
	ret
2:	movq	16(%rdi), %rdx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	movzbl	(%rdx), %eax
	subl	$'A', %eax
	cmpl	$25, %eax
	movl	$1, %eax
	jbe	9b
	xorl	%eax, %eax
	cmpl	$0, nenums(%rip)
	je	9b
	pushq	%rdx
	movq	%rdx, %rdi
	call	surf_variant
	popq	%rdx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	testq	%rax, %rax
	setne	%al
	movzbl	%al, %eax
	ret

/* the first thing of the r12 rows of r13 patterns at rbx: which kind has all the cases that are there? > eax, 1 none */
	.type	rk_infer, @function
rk_infer:
	pushq	%rbp
	pushq	%r14
	pushq	%r15
	movl	$1, %esi			/* Option, Result, and each enum */
	xorl	%edx, %edx
	movl	$7, %edi
	call	rk_mk
	movl	%eax, %ebp
	xorl	%r15d, %r15d
1:	xorl	%r14d, %r14d
	pushq	$0				/* how many cases there are */
2:	cmpq	%r12, %r14
	jge	4f
	movq	%r14, %rax
	imulq	%r13, %rax
	movq	(%rbx,%rax,8), %rdi
	incq	%r14
	call	rk_cell
	cmpl	$1, %eax
	jne	2b
	incl	(%rsp)
	movl	%ebp, %edi
	movq	%rdx, %rsi
	call	rk_case_no
	testl	%eax, %eax
	jns	2b
	popq	%rax
3:	movl	$8, %edi
	movl	$1, %esi
	movl	$1, %edx
	testl	%r15d, %r15d
	je	31f
	leal	-1(%r15), %esi
	cmpl	nenums(%rip), %esi
	jge	8f
	movl	$5, %edi
	xorl	%edx, %edx
31:	call	rk_mk
	movl	%eax, %ebp
	incl	%r15d
	jmp	1b
4:	popq	%rax
	testl	%eax, %eax
	jne	9f
8:	movl	$1, %ebp
9:	movl	%ebp, %eax
	popq	%r15
	popq	%r14
	popq	%rbp
	ret

/* rows of patterns, esi of them at rdi, each one of edx, for values of the kinds at rcx: is there a value that none of them takes? > eax. edx which case of the
 * first kind it is, -1 of no case. It is the way of a table: for each case the rows that take it, with what it carries in its place */
	.type	rk_miss, @function
rk_miss:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$56, %rsp			/* -48 the kinds  -56 the first one  -64 which case  -72 how many it carries  -80 rows of it  -88 rsp */
	movq	%rdi, %rbx
	movslq	%esi, %r12
	movslq	%edx, %r13
	movq	%rcx, -48(%rbp)
	movq	%rsp, -88(%rbp)
	xorl	%eax, %eax
	movl	$-1, %edx
	decl	rk_work(%rip)			/* too many of them: nothing is said */
	js	.Lms_out
	testq	%r12, %r12
	sete	%al
	je	.Lms_out
	testq	%r13, %r13
	je	.Lms_out
	movl	(%rcx), %edi
	movl	%edi, -56(%rbp)
	call	rk_at_kind
	movl	(%rax), %eax
	btl	%eax, rk_opened(%rip)
	jc	1f
	call	rk_infer
	movl	%eax, -56(%rbp)
	cmpl	$1, %eax
	je	.Lms_rest
1:	movl	$0, -64(%rbp)
.Lms_case:
	movq	-88(%rbp), %rsp
	movl	-56(%rbp), %edi
	movl	-64(%rbp), %esi
	call	rk_case_at
	testq	%rax, %rax
	je	.Lms_no
	movq	%rax, %r14
	xorl	%r15d, %r15d			/* the first row with that case says how many it carries */
	movl	$0, -72(%rbp)
2:	cmpq	%r12, %r15
	jge	3f
	movq	%r15, %rax
	imulq	%r13, %rax
	movq	(%rbx,%rax,8), %rdi
	incq	%r15
	call	rk_cell
	cmpl	$1, %eax
	jne	2b
	movl	%r8d, -72(%rbp)
	movq	%rdx, %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	je	3f
	movl	$0, -72(%rbp)
	jmp	2b
3:	movslq	-72(%rbp), %rax			/* the rows of it: with room for all */
	leaq	-1(%rax,%r13), %rax
	leaq	1(,%rax,4), %rcx
	imulq	%r12, %rax
	leaq	32(%rcx,%rax,8), %rax
	andq	$-16, %rax
	movq	%rax, %rcx			/* the stack has 8 MB: with 5 of them for this nothing is said */
	shrq	$8, %rcx
	cmpq	$20000, %rcx
	ja	.Lms_no
	subl	%ecx, rk_work(%rip)
	js	.Lms_no
	subq	%rax, %rsp
	movl	$0, -80(%rbp)
	movq	%rsp, %r8
	xorl	%r15d, %r15d
4:	cmpq	%r12, %r15
	jge	7f
	movq	%r15, %rax
	imulq	%r13, %rax
	leaq	(%rbx,%rax,8), %r9
	incq	%r15
	pushq	%r8
	pushq	%r9
	movq	(%r9), %rdi
	call	rk_cell
	movl	%r8d, %r10d
	popq	%r9
	popq	%r8
	testl	%eax, %eax
	je	5f
	cmpl	$1, %eax
	jne	4b
	cmpl	-72(%rbp), %r10d
	jne	4b
	pushq	%rcx
	pushq	%r8
	pushq	%r9
	movq	%rdx, %rdi
	movq	%r14, %rsi
	call	qcmp
	popq	%r9
	popq	%r8
	popq	%rcx
	testl	%eax, %eax
	jne	4b
5:	movl	-72(%rbp), %edx			/* what it carries, or `_` for each one, and the rest of the row */
51:	decl	%edx
	js	6f
	movq	%rcx, %r10
	testl	%eax, %eax			/* 0 here: rcx is what the pattern said, 0 of one that takes everything */
	testq	%rcx, %rcx
	je	52f
	movq	(%rcx), %r10
	addq	$8, %rcx
52:	movq	%r10, (%r8)
	addq	$8, %r8
	jmp	51b
6:	movq	%r13, %rcx
	decq	%rcx
	leaq	8(%r9), %rsi
	movq	%r8, %rdi
	rep movsq
	movq	%rdi, %r8
	incl	-80(%rbp)
	jmp	4b
7:	movq	%r8, %r15			/* and their kinds */
	xorl	%r14d, %r14d
71:	cmpl	-72(%rbp), %r14d
	jge	72f
	movl	-56(%rbp), %edi
	movl	-64(%rbp), %esi
	movl	%r14d, %edx
	call	rk_case_has
	movl	%eax, (%r15,%r14,4)
	incl	%r14d
	jmp	71b
72:	leaq	(%r15,%r14,4), %rdi
	movq	-48(%rbp), %rsi
	addq	$4, %rsi
	movq	%r13, %rcx
	decq	%rcx
	rep movsl
	movq	%rsp, %rdi
	movl	-80(%rbp), %esi
	leal	-1(%r14,%r13), %edx
	movq	%r15, %rcx
	call	rk_miss
	testl	%eax, %eax
	jne	.Lms_yes
	incl	-64(%rbp)
	jmp	.Lms_case
.Lms_rest:					/* of a kind that has no cases: the rows that take everything */
	movq	%r13, %rax
	imulq	%r12, %rax
	leaq	16(,%rax,8), %rax
	andq	$-16, %rax
	movq	%rax, %rcx			/* the stack has 8 MB: with 5 of them for this nothing is said */
	shrq	$8, %rcx
	cmpq	$20000, %rcx
	ja	.Lms_no
	subl	%ecx, rk_work(%rip)
	js	.Lms_no
	subq	%rax, %rsp
	movq	%rsp, %r14
	xorl	%r15d, %r15d
	movl	$0, -80(%rbp)
1:	cmpq	%r12, %r15
	jge	2f
	movq	%r15, %rax
	imulq	%r13, %rax
	leaq	(%rbx,%rax,8), %r9
	incq	%r15
	pushq	%r9
	pushq	%r9
	movq	(%r9), %rdi
	call	rk_cell
	popq	%r9
	popq	%r9
	testl	%eax, %eax
	jne	1b
	leaq	8(%r9), %rsi
	movq	%r14, %rdi
	leaq	-1(%r13), %rcx
	rep movsq
	movq	%rdi, %r14
	incl	-80(%rbp)
	jmp	1b
2:	movq	%rsp, %rdi
	movl	-80(%rbp), %esi
	leal	-1(%r13), %edx
	movq	-48(%rbp), %rcx
	addq	$4, %rcx
	call	rk_miss
	movl	$-1, %edx
	jmp	.Lms_out
.Lms_yes:
	movl	$1, %eax
	movl	-64(%rbp), %edx
	jmp	.Lms_out
.Lms_no:
	xorl	%eax, %eax
	movl	$-1, %edx
.Lms_out:
	leaq	-40(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret

/* does some case of the # rdi always take the value? `_`, a record with only names, or all that an enum, an Option or a Result may be > eax */
	.type	rk_every, @function
rk_every:
	movl	$1, %esi
	call	rk_missed
	xorl	$1, %eax
	ret
/* the # rdi, of a value of the kind esi: is there one that no case takes? > eax, edx as rk_miss. Of the names alone only `_` takes everything here: the
 * others are cases, and x is none */
rk_missed:
	pushq	%rbx
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rsi
	pushq	%r12
	movslq	104(%rdi), %r12
	movq	80(%rdi), %rbx
	leaq	15(,%r12,8), %rax
	andq	$-16, %rax
	subq	%rax, %rsp
	movl	$20000, rk_work(%rip)
	movl	%r12d, rk_arms(%rip)
1:	decq	%r12
	js	2f
	movq	(%rbx,%r12,8), %rdi
	call	rk_top
	movq	%rax, (%rsp,%r12,8)
	jmp	1b
2:	movq	%rsp, %rdi
	movq	-16(%rbp), %r12
	leaq	-8(%rbp), %rcx
	xorl	%esi, %esi
	movslq	rk_arms(%rip), %rsi
	movl	$1, %edx
	call	rk_miss
	leaq	-16(%rbp), %rsp
	popq	%r12
	popq	%rsi
	popq	%rbp
	popq	%rbx
	ret
/* the pattern rdi of a case > rax the same, 0 of `_`, and of another name that is no case one that takes nothing */
rk_top:
	movq	%rdi, %rax
	cmpl	$2, (%rdi)
	jne	9f
	movq	16(%rdi), %rcx
	cmpw	$'_', (%rcx)
	movl	$0, %eax
	je	9f
	pushq	%rdi
	call	rk_cell
	popq	%rdi
	testl	%eax, %eax
	movq	%rdi, %rax
	jne	9f
	leaq	rk_never1(%rip), %rax
9:	ret

/* the pattern rdi is for a value of the kind esi: is it a case that this one has? (E328) */
	.type	rk_arm, @function
rk_arm:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movl	%esi, %ebx
	cmpl	$1, %esi
	jbe	9f
	call	rk_cell
	testl	%eax, %eax
	je	9f
	movl	%eax, %r12d
	movq	%rdx, %r13
	movq	%rcx, %r14
	movl	%r8d, %r15d
	movl	%ebx, %edi
	call	rk_at_kind
	movl	(%rax), %eax
	btl	%eax, rk_opened(%rip)
	jc	1f
	cmpl	$1, %r12d			/* Some(v) for an I */
	je	7f
	jmp	9f
1:	cmpl	$1, %r12d
	jne	6f				/* 5 for an Option */
	movl	%ebx, %edi
	movq	%r13, %rsi
	call	rk_case_no
	testl	%eax, %eax
	js	7f
	movl	%eax, %r12d
	movl	%ebx, %edi
	movl	%eax, %esi
	call	rk_case_at
	testl	%edx, %edx
	js	2f
	cmpl	%edx, %r15d
	jne	5f
2:	decl	%r15d				/* and what is inside */
	js	9f
	movl	%ebx, %edi
	movl	%r12d, %esi
	movl	%r15d, %edx
	call	rk_case_has
	movl	%eax, %esi
	movslq	%r15d, %rax
	movq	(%r14,%rax,8), %rdi
	call	rk_arm
	jmp	2b
5:	movl	$1, rk_seen(%rip)		/* Some, Two(a) of two things */
	cmpl	$0, rk_say(%rip)
	je	9f
	movq	%r13, %rsi
	movl	%r15d, %ecx
	leaq	rk_carries(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
6:	leaq	rk_lit(%rip), %r13
7:	movq	%r13, %rdi
	movl	%ebx, %esi
	call	rk_nocase1
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi is no case of the kind esi (E328) */
rk_nocase1:
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	pushq	%rdi
	movl	%esi, %edi
	call	rk_said
	popq	%rsi
	movq	%rax, %rdx
	leaq	rk_nocase(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
9:	ret
/* is there a Result in what is of the kind edi: in a list, a map, an Option, a field? > eax */
	.type	rk_holds, @function
rk_holds:
	movl	$5, %esi			/* a record may have itself inside */
1:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movl	%esi, %r12d
	xorl	%r13d, %r13d
	call	rk_at_kind
	movl	(%rax), %ecx
	cmpl	$8, %ecx
	je	8f
	decl	%r12d
	js	7f
	cmpl	$4, %ecx
	je	3f
	btl	%ecx, rk_nested(%rip)
	jnc	7f
	pushq	%rax
	movl	4(%rax), %edi
	movl	%r12d, %esi
	call	1b
	popq	%rcx
	testl	%eax, %eax
	jne	8f
	movl	8(%rcx), %edi
	movl	%r12d, %esi
	call	1b
	jmp	9f
3:	movl	%ebx, %edi
	call	rk_row
	cmpl	24(%rax), %r13d
	jge	7f
	movl	%ebx, %edi
	movl	%r13d, %esi
	call	rk_inside
	movl	%eax, %edi
	movl	%r12d, %esi
	call	1b
	incl	%r13d
	testl	%eax, %eax
	je	3b
8:	movl	$1, %eax
	jmp	9f
7:	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
rk_tellnot:
	leaq	rk_nojson(%rip), %rsi
	jmp	1f
rk_alone1:					/* the kind edi, that nobody opens: the message rsi */
	leaq	rk_aresult(%rip), %rsi
1:	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	pushq	%rsi
	call	rk_said
	popq	%rdi
	movq	%rax, %rsi
	xorl	%eax, %eax
	call	al_die
9:	ret

/* a Result is what a statement gives, and it is not the last one of who gives something: rk_s wrote its kind in 108 of the statement. The rsi ones rdi;
 * edx 1 what is last is what the function gives (E332) */
	.type	rk_alone, @function
rk_alone:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movslq	%esi, %rbp
	movl	%edx, %r12d
	testq	%rdi, %rdi
	je	9f
1:	decq	%rbp
	js	9f
	xorl	%r13d, %r13d			/* is it the last one? */
	testq	%rbp, %rbp
	cmove	%r12d, %r13d
	cmpl	$0, 108(%rbx)
	je	2f
	testl	%r13d, %r13d
	jne	2f
	movl	4(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	movl	108(%rbx), %edi
	call	rk_every1
	jne	11f
	call	rk_alone1
	jmp	2f
11:	movl	%edi, %esi
	leaq	108(%rbx), %r8
	leaq	rk_alone1(%rip), %rdi
	call	rk_guard
2:	cmpl	$5, (%rbx)			/* a loop gives nothing */
	movl	$0, %eax
	cmove	%eax, %r13d
	xorl	%r14d, %r14d
3:	cmpl	104(%rbx), %r14d
	jge	4f
	movq	88(%rbx), %rax
	movq	(%rax,%r14,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r14,4), %esi
	movl	%r13d, %edx
	call	rk_alone
	incq	%r14
	jmp	3b
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	movl	%r13d, %edx
	call	rk_alone
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	movl	%r13d, %edx
	call	rk_alone
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	xorl	%edx, %edx
	call	rk_alone
	subq	$-128, %rbx
	jmp	1b
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
/* the kind edi as it is written > rax */
rk_said:
	leaq	rk_txt(%rip), %rsi
	call	rk_word
	leaq	rk_txt(%rip), %rax
	ret

/* the # rdi is of a value of the kind esi: its cases are those of that kind, and all of them are there (E327, E328) */
	.type	rk_cases, @function
rk_cases:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
	xorl	%r13d, %r13d
1:	cmpl	104(%rbx), %r13d
	jge	2f
	movq	80(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	call	rk_top
	movq	80(%rbx), %rcx
	movq	(%rcx,%r13,8), %rdi
	leaq	rk_never1(%rip), %rcx
	movl	%r12d, %esi
	cmpq	%rcx, %rax
	jne	11f
	movq	16(%rdi), %rdi			/* x> takes nothing: a name alone is a case */
	call	rk_nocase1
	jmp	12f
11:	call	rk_arm
12:
	incq	%r13
	jmp	1b
2:	movl	%r12d, %edi
	call	rk_at_kind
	movl	(%rax), %eax
	btl	%eax, rk_opened(%rip)
	jnc	9f
	movq	%rbx, %rdi
	movl	%r12d, %esi
	call	rk_missed
	testl	%eax, %eax
	je	9f
	movl	$1, rk_seen(%rip)
	cmpl	$0, rk_say(%rip)
	je	9f
	movl	%r12d, %edi
	movl	%edx, %esi
	call	rk_case_at
	movq	%rax, %r13
	testq	%rax, %rax
	je	9f
	xorl	%r8d, %r8d			/* is there one with that name? then it does not take all of them */
	movslq	104(%rbx), %rcx
3:	decq	%rcx
	js	4f
	movq	80(%rbx), %rax
	movq	(%rax,%rcx,8), %rdi
	pushq	%rcx
	call	rk_cell
	popq	%rcx
	cmpl	$1, %eax
	jne	3b
	pushq	%rcx
	movq	%rdx, %rdi
	movq	%r13, %rsi
	call	qcmp
	popq	%rcx
	testl	%eax, %eax
	jne	3b
	leaq	rk_part(%rip), %rcx
	jmp	5f
4:	leaq	rk_empty(%rip), %rcx
5:	pushq	%rcx
	movl	%r12d, %edi
	call	rk_said
	movq	%rax, %rsi
	movq	%r13, %rdx
	popq	%rcx
	leaq	rk_lacks(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* do the rsi statements rdi always end with something? edx: 1 a `^` is that, 2 what is last too; 0 only what never goes on > eax */
	.type	rk_ends, @function
rk_ends:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movslq	%esi, %rbp			/* from the last one, that nearly always is the answer; rbp 0 it is that one */
	movl	%edx, %r12d
	movq	%rdi, %r14
	testl	%esi, %esi
	jle	.Lre_no
	leaq	-1(%rbp), %rbx
	shlq	$7, %rbx
	addq	%rdi, %rbx
	xorl	%ebp, %ebp
.Lre_next:
	movl	(%rbx), %eax
	cmpl	$2, %eax
	ja	1f
	testl	%eax, %eax
	jne	0f
	testl	$2, %r12d
	je	0f
	testq	%rbp, %rbp
	jne	0f
	movq	16(%rbx), %rax			/* the last one: print(1) is nothing */
	testq	%rax, %rax
	je	0f
	cmpl	$3, (%rax)
	jne	.Lre_yes
	cmpl	$0, 4(%rax)
	jne	.Lre_yes
0:	movq	16(%rbx), %rdi
	call	rk_never
	testl	%eax, %eax
	jne	.Lre_yes
	jmp	.Lre_go
1:	cmpl	$3, %eax
	je	.Lre_ret
	movl	%r12d, %r13d			/* what is last in it is what is last here */
	testq	%rbp, %rbp
	je	2f
	andl	$~2, %r13d
2:	cmpl	$4, %eax
	je	.Lre_if
	cmpl	$5, %eax
	je	.Lre_loop
	cmpl	$6, %eax
	jne	.Lre_go
	movq	%rbx, %rdi			/* # */
	call	rk_every
	testl	%eax, %eax
	jne	21f
	movq	80(%rbx), %rdi			/* that it lacks a case was said */
	call	mist_is
	testl	%eax, %eax
	je	.Lre_go
	jmp	.Lre_yes
21:
	xorl	%r15d, %r15d
3:	cmpl	104(%rbx), %r15d
	jge	.Lre_yes
	movq	88(%rbx), %rax
	movq	(%rax,%r15,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r15,4), %esi
	movl	%r13d, %edx
	call	rk_ends
	testl	%eax, %eax
	je	.Lre_go
	incq	%r15
	jmp	3b
.Lre_if:
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	movl	%r13d, %edx
	call	rk_ends
	testl	%eax, %eax
	je	.Lre_go
	movq	24(%rbx), %rdi
	call	rk_always
	testl	%eax, %eax
	jne	.Lre_yes
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	movl	%r13d, %edx
	call	rk_ends
	testl	%eax, %eax
	je	.Lre_go
	jmp	.Lre_yes
.Lre_loop:					/* @true{..} without a break: only a `^` ends it */
	movq	24(%rbx), %rdi
	call	rk_always
	testl	%eax, %eax
	je	.Lre_go
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	movl	$8, %edx
	call	rk_has
	testl	%eax, %eax
	je	.Lre_yes
.Lre_go:
	addq	$-128, %rbx
	incq	%rbp
	cmpq	%r14, %rbx
	jae	.Lre_next
	jmp	.Lre_no
.Lre_ret:
	movl	%r12d, %eax
	andl	$1, %eax
	jmp	.Lre_out
.Lre_yes:
	movl	$1, %eax
	jmp	.Lre_out
.Lre_no:
	xorl	%eax, %eax
.Lre_out:
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the function rdi, whose types are right, that is the number esi: when it says that it gives something, no way through it ends without it (E313) */
	.globl	rk_result
	.type	rk_result, @function
rk_result:
	cmpl	$0, 36(%rdi)
	je	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movslq	%esi, %r12
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	movl	$3, %edx
	call	rk_ends
	testl	%eax, %eax
	jne	8f
	shlq	$4, %r12			/* where: its last statement, or the type that it says */
	addq	rk_fn(%rip), %r12
	movq	8(%r12), %rdi
	movl	8(%rdi), %eax
	movslq	88(%rbx), %rcx
	testl	%ecx, %ecx
	jle	1f
	decq	%rcx
	shlq	$7, %rcx
	addq	80(%rbx), %rcx
	movl	4(%rcx), %eax
1:	movl	%eax, chk_loc(%rip)
	movq	(%rbx), %rsi
	call	rk_kind
	movl	%eax, %edi
	movq	8(%r12), %rdx
	movq	(%rdx), %rdx			/* a type that is no kind of ours by its name */
	cmpl	$1, %eax
	je	2f
	leaq	rk_txt(%rip), %rsi
	call	rk_word
	leaq	rk_txt(%rip), %rdx
2:	testq	%rdx, %rdx
	jne	3f
	leaq	rk_some(%rip), %rdx
3:	movq	8(%rbx), %rsi
	leaq	rk_nothing_to(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
8:	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret

	.section	.rodata
rk_none0: .string "E305: `%s` has no field `%s`"
rk_none: .string "E305: record `%s` has no field `%s`"
rk_nomet: .string "E305: record `%s` has no method `%s`"
rk_less: .string "E306: record `%s` is made without its field `%s`"
rk_twice: .string "E307: record `%s` is made with its field `%s` twice"
rk_core:					/* the ones of cs_names (kits.S) */
	.irp	n, print, str_slice, str_contains, str_concat, str_len, abs, clamp, list_sum, list_rev, speak_k_sum, speak_k_r_sum, speak_k_ok, speak_k_ping, speak_k_pong, speak_k_goal, speak_k_step, speak_r_I, speak_r_S, speak_r_U, speak_b_none, join3, read_file, read_file_soft, write_file, env_get, intent_k, taint, dbg, is_tainted, epi_tag, epi_unwrap, verify_gate, http_get, wire_inbox_put, wire_inbox_last, h_offer, handshake_offer, h_claim, handshake_claim, h_clear, handshake_clear, wire_out
	.string	"\n"
	.endr
	.byte	0
rk_double: .string "E315: the %s `%s` is already at %s:%d"
rk_tfn:	.string	"function"
rk_tpar: .string "parameter"
rk_tfield: .string "field"
rk_ttype: .string "type"
rk_shut: .string "E314: `%s` is private of the module `%s`: only its `.f/` functions can be used from `%s`"
rk_up:	.string	"E329: `?` hands up what is wrong in %s, and `%s` gives %s: its head has to say that type, or a match says here what to do"
rk_nothing1: .string "nothing"
rk_some2: .string "a Result or an Option"
rk_nofld: .string "E305: a value of type %s has no field, nor method, `%s`%s"
rk_noround: .string "E319: a loop goes over an L, and here it gets %s%s"
rk_nocall: .string "E319: only a function can be called, and here it is %s%s"
rk_notry: .string "E329: `?` opens a Result or an Option, and here it is %s"
rk_jname: .string "json_read"
rk_jyet: .string "\001"
rk_jtn:	.string	"Tn"
rk_jinf: .string "Inf"
rk_jjson: .string "Json"
rk_jt:	.string	"T"
rk_jbig: .string "more than 255 records, or so many fields"
rk_jlets: .ascii "??isbf"
rk_jno:	.string "E335: `json_read` takes the name of a type as argument 2: json_read(text,Note)"
rk_jcannot: .string "E335: `json_read` cannot read `%s`: there are I, F, S, B, Json, L[T], M[S,T], Option[T], and records with those"
rk_onet: .string "E310: `%s`: the same T is %s in one place and %s in another"
rk_noor: .string "E329: or_else opens a Result or an Option, and here it is %s"
rk_orno: .string "E334: or_else gives what is inside, %s, and in its place %s%s: both have one type"
rk_aresult: .string "E332: nobody looks at what this gives, %s: a match, `?` or or_else opens it"
rk_nojson: .string "E333: json_stringify of %s: who reads it cannot tell an Ok from an Err. Open it first"
rk_two:	.string	"E308: `Result` has two types, the one of Ok and the one of Err: Result[I,S]"
rk_one:	.string	"E308: `Option` has one type: Option[I]"
rk_carries: .string "E303: `%s` carries %d value(s), and here it has %d"
rk_carry: .string "E310: `%s` carries %s, and here it gets %s%s"
rk_nocase: .string "E328: `%s` is no case of %s"
rk_lacks: .string "E327: this match of %s has no case for `%s%s`: say it, or `_` for all that is left"
rk_part: .string "(..)"
rk_lit:	.string	"P{..}, 5 or \"a\""
rk_nothing_to: .string "E313: `%s` says that it gives %s, and it can end without giving anything"
rk_some: .string "a value"
rk_exit: .string "exit"
rk_any:	.string	"_"
rk_pn0:	.string	"Some"
rk_pn1:	.string	"None"
rk_pn2:	.string	"Ok"
rk_pn3:	.string	"Err"
	.balign	8
rk_pairs: .quad	rk_pn0, rk_pn1, rk_pn2, rk_pn3, 0
rk_other: .string "E309: the field `%s` of the record `%s` is %s, and here it gets %s%s"
rk_args_no: .string "E310: `%s` takes %s as `%s`, and here it gets %s%s"
rk_gives_no: .string "E310: `%s` says that it gives %s, and here it gives %s%s"
hp_give: .string "--hot-patch: `%s` gives %s in the base, and %s in the patch: a call would get another type"
rk_longs: .quad	rk_lu, rk_su, rk_li, rk_si, rk_ls, rk_ss, rk_lb, rk_sb, rk_lf, rk_sf, rk_ll, rk_sl, 0, 0
rk_lu:	.string	"Unit"
rk_su:	.string	"U"
rk_li:	.string	"Int"
rk_si:	.string	"I"
rk_ls:	.string	"Str"
rk_ss:	.string	"S"
rk_lb:	.string	"Bool"
rk_sb:	.string	"B"
rk_lf:	.string	"Float"
rk_sf:	.string	"F"
rk_ll:	.string	"List"
rk_sl:	.string	"L"
rk_tyT:	.string	"T"
rk_tyl:	.string	"["
rk_tyc:	.string	","
rk_tyr:	.string	"]"
	.globl	n_asf
n_asf:	.string	"F_of"
rk_how:	.string	": an I is not an F, only a number that is written there is: 1.0, or to_float(n)"
	.globl	rk_apart
rk_takes_no: .string "E319: `%s` takes %s as argument %d, and here it gets %s"
gor_nm:	.string	"get_or"
rk_lets:	.byte	'i', 1<<2, 'j', 1<<2|1<<4, 'n', 1<<2|1<<5, 's', 1<<3, 'f', 1<<5, 'v', 1<<3, 'l', 0, 'm', 0, 'd', 0, 'r', 0, 'c', 1<<3, 'x', 0, 'y', 1<<2|1<<3, 0
rk_letc:	.byte	'l', 1<<0, 'm', 1<<1|1<<2, 'd', 1<<1, 'r', 1<<2, 'v', 1<<0|1<<1|1<<7, 'c', 1<<4, 'x', 1<<7, 'y', 1<<0|1<<7, 'k', 1<<6, 0	/* a list, a map, a record, a closure of one value, Bytes, a box */
rk_places: .string "the box of a list, a map or Bytes"
rk_letn: .string "iI", "jI or B", "nI or F", "sS", "fF", "lL", "mM or a record", "dM", "ra record", "vS, L, M or Bytes", "cFn", "xBytes", "yI, S, L or Bytes", "kBox"
	.byte	0
rk_sigs:					/* what the functions of the language take: i I  j I or B  n I or F  s S  f F  l a list  m a map or a record
						 * r a record  v S, L, M or Bytes  x Bytes  y what bytes() takes  k a box  c a function of one value, or its name in a text  . anything; then who takes that. One that is not here takes what its own code says */
	.string	".i"
	.irp	n, boundary_admit, prune_put
	.string	"\n"
	.endr
	.byte	0
	.string	".ii"
	.irp	n, ns_ok
	.string	"\n"
	.endr
	.byte	0
	.string	"cn"
	.irp	n, grad, grad_rev, jvp, vjp
	.string	"\n"
	.endr
	.byte	0
	.string	"lc"
	.irp	n, list_filter, list_map
	.string	"\n"
	.endr
	.byte	0
	.string	".s"
	.irp	n, fuse_answers, mem_put_acl, prune_proof
	.string	"\n"
	.endr
	.byte	0
	.string	"f"
	.irp	n, str_float
	.string	"\n"
	.endr
	.byte	0
	.string	"i"
	.irp	n, bit_not, abs, big_ninv, checkpoint_has, clock_merge, dedup_get, dedup_has, entropy_set
	.string	"\n"
	.endr
	.irp	n, foreign, fractal_set, gc_sweep, h, idle_dream, lod_set, measure
	.string	"\n"
	.endr
	.irp	n, mem_acl, mem_get, mem_has, mem_hash, mem_match, mem_ref, mem_ring, mem_rows
	.string	"\n"
	.endr
	.irp	n, mem_slh, mem_sponge, mem_unpack, name_of, ol_mask, px_data, px_free, py_json_dumps_int
	.string	"\n"
	.endr
	.irp	n, py_math_isqrt, quantum_bloch, quantum_break_measure, quantum_reset_qubit, qubit, quota_set, random_seed, recursion_limit
	.string	"\n"
	.endr
	.irp	n, rewind, s, silence_arm, stagnation_limit, state_at, state_cap, state_rewind, str_chr
	.string	"\n"
	.endr
	.irp	n, t, td_arange, td_ones, td_zeros, tool_stream_len, tool_stream_poll, total_set
	.string	"\n"
	.endr
	.irp	n, vclock_now, vclock_tick, verified, x, y, z
	.string	"\n"
	.endr
	.byte	0
	.string	"i."
	.irp	n, cz, measure_shots, quantum_noisy, rx, ry, rz, swap, tool_stream_fanout
	.string	"\n"
	.endr
	.byte	0
	.string	"i.."
	.irp	n, ccx, toffoli
	.string	"\n"
	.endr
	.byte	0
	.string	"ii"
	.irp	n, happens_before, io_copy, io_grep, io_last, io_lines, io_uniq, mem_msgpack, mem_words
	.string	"\n"
	.endr
	.irp	n, mem_bytes, ns_and, ol_new, oracle_add, px_copy, px_new, px_scale, px_sync, random_int
	.string	"\n"
	.endr
	.irp	n, bit_or, bit_xor, bit_and, shl, shr, shr0, mod
	.string	"\n"
	.endr
	.irp	n, range, sample_uniform, td_full, tool_stream_emit, tui_open
	.string	"\n"
	.endr
	.byte	0
	.string	"iii"
	.irp	n, big_less, clamp, io_cmp, io_count, io_number, io_sort, mem_be, mem_le, mem_count
	.string	"\n"
	.endr
	.irp	n, mem_rev, mem_same, mem_unb64, mem_xor, px_at, px_fade
	.string	"\n"
	.endr
	.byte	0
	.string	"iiii"
	.irp	n, big_swap, mem_ghash, mem_nth, mem_poly, mem_put_be, mem_put_le, mem_sha
	.string	"\n"
	.endr
	.byte	0
	.string	"iiiii"
	.irp	n, big_add, big_sub, mem_aes, mem_chacha, mem_stretch, px_clip
	.string	"\n"
	.endr
	.byte	0
	.string	"iiiiii"
	.irp	n, big_mont, big_prog, px_image
	.string	"\n"
	.endr
	.byte	0
	.string	"iiiiiiii"
	.irp	n, px_glyph
	.string	"\n"
	.endr
	.byte	0
	.string	"iiis"
	.irp	n, mem_lex
	.string	"\n"
	.endr
	.byte	0
	.string	"iinnsi"
	.irp	n, px_text
	.string	"\n"
	.endr
	.byte	0
	.string	"innnn"
	.irp	n, ol_line
	.string	"\n"
	.endr
	.byte	0
	.string	"innnnni"
	.irp	n, px_box, px_line
	.string	"\n"
	.endr
	.byte	0
	.string	"innnnnn"
	.irp	n, ol_quad
	.string	"\n"
	.endr
	.byte	0
	.string	"innnnnni"
	.irp	n, px_ring
	.string	"\n"
	.endr
	.byte	0
	.string	"is"
	.irp	n, ffi_sym, interrupt_push, io_walk, mem_acl_ok, px_save, tui_list_row
	.string	"\n"
	.endr
	.byte	0
	.string	"j"
	.irp	n, attention_fast, str_int
	.string	"\n"
	.endr
	.byte	0
	.string	"jj"
	.irp	n, wrapping_add, wrapping_mul, wrapping_sub
	.string	"\n"
	.endr
	.byte	0
	.string	"l"
	.irp	n, list_rev, list_sum, tensor
	.string	"\n"
	.endr
	.byte	0
	.string	"x"
	.irp	n, text_of, bytes_mem
	.string	"\n"
	.endr
	.byte	0
	.string	"k"
	.irp	n, box_get, box//get, box_len
	.string	"\n"
	.endr
	.byte	0
	.string	"k."
	.irp	n, box_set, box_at, box//at, box_push, box_find
	.string	"\n"
	.endr
	.byte	0
	.string	"k.."
	.irp	n, box_put, box_or
	.string	"\n"
	.endr
	.byte	0
	.string	"."
	.irp	n, box
	.string	"\n"
	.endr
	.byte	0
	.string	"xi"
	.irp	n, byte_at
	.string	"\n"
	.endr
	.byte	0
	.string	"xii"
	.irp	n, byte_put, bytes_cut, big_at, little_at
	.string	"\n"
	.endr
	.byte	0
	.string	"xiii"
	.irp	n, big_put, little_put
	.string	"\n"
	.endr
	.byte	0
	.string	"xx"
	.irp	n, bytes_join
	.string	"\n"
	.endr
	.byte	0
	.string	"y"
	.irp	n, bytes
	.string	"\n"
	.endr
	.byte	0
	.string	"sx"
	.irp	n, write_bytes
	.string	"\n"
	.endr
	.byte	0
	.string	"l."
	.irp	n, push
	.string	"\n"
	.endr
	.byte	0
	.string	"li"
	.irp	n, get, list_sort
	.string	"\n"
	.endr
	.byte	0
	.string	"li."
	.irp	n, list_set, get_or
	.string	"\n"
	.endr
	.byte	0
	.string	"lii"
	.irp	n, list_slice
	.string	"\n"
	.endr
	.byte	0
	.string	"ls"
	.irp	n, proc_run, str_join
	.string	"\n"
	.endr
	.byte	0
	.string	"m"
	.irp	n, keys
	.string	"\n"
	.endr
	.byte	0
	.string	"m.."
	.irp	n, map_or
	.string	"\n"
	.endr
	.byte	0
	.string	"ms"
	.irp	n, map_at, map_get
	.string	"\n"
	.endr
	.byte	0
	.string	"ds"
	.irp	n, map_del
	.string	"\n"
	.endr
	.byte	0
	.string	"ds."
	.irp	n, map_set
	.string	"\n"
	.endr
	.byte	0
	.string	"n"
	.irp	n, acos, adrenaline_set, asin, atan, ceil, cos, exp, floor, to_float, to_int
	.string	"\n"
	.endr
	.irp	n, half_decay, hunt_add, ln, pain_add, sample_bernoulli, sin, sqrt, tan
	.string	"\n"
	.endr
	.irp	n, time_dilation_set
	.string	"\n"
	.endr
	.byte	0
	.string	"nn"
	.irp	n, atan2, pow
	.string	"\n"
	.endr
	.byte	0
	.string	"nnn"
	.irp	n, fma
	.string	"\n"
	.endr
	.byte	0
	.string	"r"
	.irp	n, handshake_wire, provenance_hash, provenance_wire
	.string	"\n"
	.endr
	.byte	0
	.string	"rs"
	.irp	n, handshake_ack, handshake_nack
	.string	"\n"
	.endr
	.byte	0
	.string	"s"
	.irp	n, calcify_count, calcify_hit, cap_block_enter, cap_delegate, constitution_get, constitution_has, css_eval, degrade_mode
	.string	"\n"
	.endr
	.irp	n, degrade_route, devil_advocate, dict_get, dict_has, dissent_push, dream_ok, env_get, epi_unwrap
	.string	"\n"
	.endr
	.irp	n, ffi_lib, file_exists, forget_has, future_claim, future_has, graft_get, half_get, hallucinate_branch
	.string	"\n"
	.endr
	.irp	n, hallucinate_ok, handshake_parse, html_eval, intent_k, json_ok, json_parse, label_of, label_ok
	.string	"\n"
	.endr
	.irp	n, latent_get, latent_has, lens_push, lineage_has, lineage_parents, list_dir, locality_get, macro_proof
	.string	"\n"
	.endr
	.irp	n, merge_minds_get, merge_minds_has, merge_world, metabolic_set, name_id, paradox_has, pg_eval, proptest_count
	.string	"\n"
	.endr
	.irp	n, provenance_parse, px_load, qpu_submit, quantum_coupling, quantum_qasm_ingest, quantum_tenant_enter, read_file, read_file_soft, read_bytes
	.string	"\n"
	.endr
	.irp	n, reflex_arm, regret_push, rep_calibration, rep_has, rep_score, replay_push, resonate_get, sandbox_grant
	.string	"\n"
	.endr
	.irp	n, sandbox_has, sandbox_revoke, scar_clear, scar_has, scar_why, schema_get, schema_has, sh_eval
	.string	"\n"
	.endr
	.irp	n, shape_of, skill_has, sql_eval, stagnation_observe, str_len, str_lower, str_trim, str_upper
	.string	"\n"
	.endr
	.irp	n, stream_len, stream_take, total_prove, tui_footer, tui_footer_brand, tui_line, tui_masthead, tui_section
	.string	"\n"
	.endr
	.irp	n, tui_status, tui_title, txt_len, txt_list, verify_gate, world_drop_stash, world_has_stash, world_stash
	.string	"\n"
	.endr
	.byte	0
	.string	"s."
	.irp	n, json_read, dict_set, kg_has, label
	.string	"\n"
	.endr
	.byte	0
	.string	"s.."
	.irp	n, intent_offer
	.string	"\n"
	.endr
	.byte	0
	.string	"s..."
	.irp	n, intent_offer_lat
	.string	"\n"
	.endr
	.byte	0
	.string	"s.n"
	.irp	n, rep_record
	.string	"\n"
	.endr
	.byte	0
	.string	"si"
	.irp	n, calcify_ready, forget_after, gc_touch, latent_put, paradox_collapse, proptest_seed, str_packed, stream_push
	.string	"\n"
	.endr
	.irp	n, tui_tabs
	.string	"\n"
	.endr
	.byte	0
	.string	"sii"
	.irp	n, str_hex, str_slice, txt_slice
	.string	"\n"
	.endr
	.byte	0
	.string	"sj"
	.irp	n, dream_wall, hallucinate_verify
	.string	"\n"
	.endr
	.byte	0
	.string	"sn"
	.irp	n, interfere_push, parasite_set, parasite_trip, resonate_set
	.string	"\n"
	.endr
	.byte	0
	.string	"snn"
	.irp	n, half_set
	.string	"\n"
	.endr
	.byte	0
	.string	"ss"
	.irp	n, constitution_ok, constitution_set, css_write, degrade_set, future_promise, graft_set, handshake_hello, html_write
	.string	"\n"
	.endr
	.irp	n, kg_put, label_flows, lineage_link, locality_set, macro_register, merge_mind, scar_record, scar_share
	.string	"\n"
	.endr
	.irp	n, schema_put, shape_cast, sign, sign_key, skill_semver_ge, skill_synth, str_concat, str_contains
	.string	"\n"
	.endr
	.irp	n, str_count, str_find, str_split, write_file
	.string	"\n"
	.endr
	.byte	0
	.string	"ssi"
	.irp	n, sign_verify
	.string	"\n"
	.endr
	.byte	0
	.string	"sss"
	.irp	n, join3, paradox_set, skill_register, str_replace
	.string	"\n"
	.endr
	.byte	0
	.string	"ssssi"
	.irp	n, provenance
	.string	"\n"
	.endr
	.byte	0
	.string	"v"
	.irp	n, len
	.string	"\n"
	.endr
	.byte	0
	.byte	0
rk_getn: .string "get"
rk_getfar: .string "E515: %s: there is no element %ld, the list has %d"
rk_div0: .string "E514: division by zero"
rk_apart: .string "E318: `%c` has an F at one side and an I at the other: only a number that is written there is an F: 1.0, or to_float(n)"
rk_split: .string "E318: `%c` has an F at one side, and at the other a division of two I, that drops what is after the point: 1/2 is 0. Write 1.0/2"
rk_turned: .string "E325: `%s` is %s since line %d, and here it gets %s: a variable does not change its type. Give the new one another name"
rk_turnedf: .string "E325: `%s` is %s since line %d, and here it gets %s: a variable does not change its type. Write that first number as an F: 0.0"
rk_turnedi: .string "E325: `%s` is %s since line %d, and here it gets %s: an I is not an F, only a number that is written there is: 1.0, or to_float(n)"
rk_turnedp: .string "E325: `%s` is a parameter, %s, and here it gets %s: a variable does not change its type. Give the new one another name"
rk_severals: .string "E325: a list has things of one type. One with several is for what is declared as L: a parameter, a field, or what a function gives"
rk_noclos: .string "E319: `%s` does not work with %s as argument %d%s"
rk_one_of: .string "E303: `%s` calls its function with 1 value, and this one takes %d"
rk_count: .string "E303: `%s` takes %d argument(s), got %d"
rk_itself: .string "the function"
rk_afun: .string "a function"
rk_fnt:	.string	"Fn("
rk_whyn: .string "a function that takes %d"
rk_whyw: .string "a function that does not work with "
rk_whyg: .string "a function that gives "
rk_fne:	.string	")>"
rk_fnw:	.string	"Fn"
rk_fnhow: .string "E308: what a function takes, and what it gives, is written Fn(I,S)>B. Fn alone is a function of nobody knows what"
rk_needs: .string "\001k"
rk_lmap: .string "list_map"
rk_notw: .string "E319: `%s` calls its function with %s, and %s does not work with that"
rk_takes_f: .string "E319: `%s` takes %s as argument %d, and here it gets %s%s"
rk_nopt: .string "Option"
rk_nres: .string "Result"
rk_toobig: .string "line %d: E323: a number of %d digits is over 9223372036854775807, the last I"
rk_toodeep: .string "line %d: E324: there is too much inside of something else: the limit is 20000 ( or [, or some 1250 {"
rk_noeff: .string "line %d: E322: there is no effect `%s`: is it `%s`?"
rk_noeffs: .string "line %d: E322: there is no effect `%s`: there are io, fs, net, ffi, xc, tui and state, and bio, medic, climate, robotics, finance and law"
rk_noeff1: .string "E311: %s needs / %s"
rk_noffi: .string "E311: %s needs / ffi"
rk_ffis: .string "ffi_call", "ffi_callf", "ffi_int", ""
	.globl	rk_state
rk_effs: .string "io", "fs", "net", "ffi", "xc", "tui"
rk_state: .string "state"
	.string	"bio", "medic", "climate", "robotics", "finance", "law", ""
rk_nonum: .string "E320: `%c` is for numbers, and here it gets %s%s"
rk_join: .string ": two texts are joined with str_concat"
rk_nocond: .string "E321: a condition is a B, and here it is %s: say what is asked, as in %s"
rk_nonot: .string "E321: `not` is for a B, and here it is %s: say what is asked, as in %s"
rk_hints:					/* 16 bytes each: of an I, an S, an F, a list, a map; and then of when there is nothing */
	.ascii	"n!=0"
	.skip	12, 0
	.ascii	"s!=\"\""
	.skip	11, 0
	.ascii	"x!=0.0"
	.skip	10, 0
	.ascii	"len(xs)>0"
	.skip	7, 0
	.ascii	"len(m)>0"
	.skip	8, 0
	.ascii	"n==0"
	.skip	12, 0
	.ascii	"s==\"\""
	.skip	11, 0
	.ascii	"x==0.0"
	.skip	10, 0
	.ascii	"len(xs)==0"
	.skip	6, 0
	.ascii	"len(m)==0"
	.skip	7, 0
rk_nocond2: .string "E321: a condition is a B, and here it is %s: open it first, with a match, `?` or or_else"
rk_openit: .string ": open it first, with a match, `?` or or_else"
rk_nocmp: .string "E321: `%s` compares two numbers or two texts, and here it gets %s and %s"
rk_noeq: .string "E321: `%s` compares two values of the same type, and here it gets %s and %s"
rk_nofuns: .string "E321: a function is not like another one or not: == and != do not compare them"
rk_signs: .ascii "===\0!!=\0<<\0\0>>\0\0L<=\0G>=\0"
rk_classes: .byte 0, 0, 1, 2, 3, 1, 1
rk_exact: .string "E317: no F is %lld: they have 53 bits. Write the F that you want"
rk_mixed: .string "I and F"
	.balign	4
rk_nums: .long	1<<2|1<<5|1<<6
rk_nested: .long NESTED
rk_never1: .long 1
rk_opened: .long OPENED
rk_letter: .ascii	"??ISBF"
rk_plain: .byte	2, 3, 1, 1, 1, 1, 1, 1, 4, 5
rk_near: .string "E308: there is no %s `%s`: is it `%s`?"
rk_nothing: .string "E308: there is no %s `%s`%s"
rk_unseen: .string "E308: `%s` is of the module `%s`, and `%s` does not import it"
rk_kindr: .string "record"
rk_kindt: .string "type"
rk_all_ty: .string ": there are I, S, B, F, U, L[..], M[..], Fn, Json, and the records and enums of the program"
rk_empty: .byte	0
rk_value: .string "(e:T)"
rk_lang:					/* the types of the language: first the ones that are said when another one is like them. */
	.irp	n, I, S, B, F, U, L, M, Bytes, Box, Fn, Json, Q, V, Inf, Tn, Ten, Result, Option
	.string	"\n"
	.endr
rk_ours:					/* what the language itself makes with a name */
	.irp	n, Intent, Introspect, TaskContract, Provenance, Handshake
	.string	"\n"
	.endr
	.string	"Json"
	.string	"Ten"
	.byte	0
rk_ret:	.string	"ret"
rk_known:					/* 2 to 5 its kind, S and I a list of them, l the same list, c and d that list with the second or the third
						 * argument in it, e one of what the list has, n and p a map: new, and with the third argument in it */
	.irp	n, 2len, 2str_len, 2str_find, 2str_count, 2str_packed, 2txt_len, 2to_int, 4str_contains, 4defer?, Jjson_read, 4json_ok, 4file_exists, 4is_tainted
	.string	"\n"
	.endr
	.irp	n, 3str_concat, 3str_slice, 3str_replace, 3str_trim, 3str_join, 3str_lower, 3str_upper, 3str_int, 3str_chr,  3txt_slice, 3read_file
	.string	"\n"
	.endr
	.irp	n, 5to_float, 5sin, 5cos, 5tan, 5asin, 5acos, 5atan, 5atan2, 5exp, 5ln, 5pow, 5sqrt, 5floor, 5ceil, 5fma, 5ffi_getf, 5ffi_callf
	.string	"\n"
	.endr
	.irp	n, Odict_get, Ograft_get, Oschema_get, Olatent_get, Ostream_take, Oshape_of, Olocality_get, Oscar_why, Ofuture_claim, Otool_stream_poll, Odedup_get, Omerge_minds_get, Oparadox_collapse
	.string	"\n"
	.endr
	.irp	n, Vv//get, 1v//put, omap_get, Amap_at, Dmap_del, qor_else, Sstr_split, Sargs, Slist_dir, Skeys, Stxt_list, Irange, eget, eget_or, cpush, dlist_set, llist_rev, llist_slice, llist_sort, llist_filter, nmap_new, pmap_set
	.string	"\n"
	.endr
	.irp	n, 2abs, 2adrenaline_set, 2attention_fast, 2big_add, 2big_less, 2big_mont, 2big_ninv, 2big_prog, 2big_sub, 2big_swap, 2calcify_count, 2calcify_hit, 2clamp, 2clock_merge
	.string	"\n"
	.endr
	.irp	n, 2clock_now, 2clock_tick, 2constitution_set, 2degrade_mode, 2degrade_set, 2devil_advocate, 2dissent_push, 2entropy_set, 2ffi_call, 2ffi_free, 2ffi_get, 2ffi_int, 2ffi_mem, 2ffi_put
	.string	"\n"
	.endr
	.irp	n, 2ffi_putf, 2ffi_sym, 2forget_after, 2fractal_set, 2future_promise, 2gc_sweep, 2gc_touch, 2graft_set, 2half_decay, 2half_set, 2hallucinate_branch, 2hallucinate_verify, 2idle_dream, 2interfere_push
	.string	"\n"
	.endr
	.irp	n, 2interrupt_push, 2io_cmp, 2io_copy, 2io_count, 2io_grep, 2io_last, 2io_lines, 2io_number, 2io_sort, 2io_uniq, 2io_walk, 2kg_put, 2latent_put, 2lens_push
	.string	"\n"
	.endr
	.irp	n, 2lineage_link, 2locality_set, 2lod_set, 2mem_aes, 2mem_be, 2mem_le, 2mem_put_be, 2mem_put_le, 2mem_chacha, 2mem_count, 2mem_ghash, 2mem_hash, 2mem_ints, 2mem_lex, 2mem_match, 2mem_nth, 2mem_poly
	.string	"\n"
	.endr
	.irp	n, 2mem_put, 2mem_rev, 2mem_ring, 2mem_rows, 2mem_same, 2mem_sha, 2mem_slh, 2mem_sponge, 2mem_stretch, 2mem_unb64, 2mem_unpack, 2mem_words, 2mem_xor, 2merge_mind
	.string	"\n"
	.endr
	.irp	n, 2merge_world, 2metabolic_set, 2name_id, 2now_ms, 2ol_line, 2ol_mask, 2ol_new, 2ol_quad, 2paradox_set, 2parasite_set, 2proptest_count, 2proptest_seed, 2px_at, 2px_box
	.string	"\n"
	.endr
	.irp	n, 2px_data, 2px_line, 2px_load, 2px_new, 2px_ring, 2px_save, 2px_sync, 2px_text, 2quantum_break_measure, 2quantum_coupling, 2qubit, 2quota_set, 2random_int, 2random_seed
	.string	"\n"
	.endr
	.irp	n, 2reflex_arm, 2regret_push, 2replay_push, 2resonate_set, 2rewind, 2sample_uniform, 2scar_clear, 2scar_record, 2schema_put, 2shape_cast, 2silence_arm, 2sleep_ms, 2stagnation_limit, 2str_hex
	.string	"\n"
	.endr
	.irp	n, 2sys_clock, 2stack_new, 2stack_go, 2stack_free, 2stack_room, 2keep_new, 2keep_free, 2gc_times, 2mem_rest, 2stream_len, 2stream_push, 2time_dilation_set, 2tool_stream_emit, 2tool_stream_len, 2total_set, 2vclock_now, 2vclock_tick, 2world_drop_stash, 2world_stash, 2wrapping_add, 2wrapping_mul, 2wrapping_sub
	.string	"\n"
	.endr
	.irp	n, 3css_write, 3env_get, 3ffi_str, 3h_claim, 3h_offer, 3handshake_claim, 3handshake_offer, 3html_write, 3http_get, 3intent_k, 3intent_wire, 3join3, jjson_stringify, 3macro_register
	.string	"\n"
	.endr
	.irp	n, 3mem_msgpack, 3name_of, 3pg_ask, 3pg_eval, 3proc_run, 3py_json_dumps_int, 3py_math_isqrt, 3read_file_soft, 3scar_share, 3sh_eval, 3skill_register, 3skill_synth, 3speak_b_none, 3speak_k_goal
	.string	"\n"
	.endr
	.irp	n, 3speak_k_ok, 3speak_k_ping, 3speak_k_pong, 3speak_k_r_sum, 3speak_k_step, 3speak_k_sum, 3speak_r_I, 3speak_r_S, 3speak_r_U, 3sql_ask, 3sql_eval, 3str_float, 3str_format, 3wire_inbox_last
	.string	"\n"
	.endr
	.irp	n, 3wire_inbox_put, 3wire_out, 3write_file, 3write_bytes, 2byte_at, 2big_at, 2little_at, 2bytes_mem
	.string	"\n"
	.endr
	.irp	n, Xbytes, Xbyte_put, Xbytes_cut, Xbytes_join, Xbig_put, Xlittle_put, Xread_bytes, Xmem_bytes, Ttext_of, Bbox, Gbox_get, Ebox_at, Gbox//get, Ebox//at, Wbox_set, Pbox_put, Hbox_push, Fbox_find, 2box_len
	.string	"\n"
	.endr
	.irp	n, 4assert, 4calcify_ready, 4canon_eq, 4checkpoint_has, 4constitution_has, 4constitution_ok, 4dedup_has, 4dict_has, 4dream_ok, 4forget_has, 4future_has, 4hallucinate_ok, 4happens_before, 4intent_ok
	.string	"\n"
	.endr
	.irp	n, 4label_flows, 4label_ok, 4latent_has, 4lineage_has, 4mem_has, 4merge_minds_has, 4ns_and, 4paradox_has, 4parasite_trip, 4rep_has, 4scar_has, 4schema_has, 4skill_has, 4stagnation_observe
	.string	"\n"
	.endr
	.irp	n, 4world_has_stash
	.string	"\n"
	.endr
	.irp	n, 5hunt_add, 5pain_add, 5rep_calibration, 5rep_score
	.string	"\n"
	.endr
	.byte	0

/* #579: after an effect mistake, how to write it everywhere at once. Which functions call this one is what lyn fix asks --check, again and again:
 * a guess here from the text could name a caller that only says the name in a comment or a text */
	.text
	.globl	rk_calls_show
	.type	rk_calls_show, @function
rk_calls_show:
	subq	$8, %rsp
	movq	stderr(%rip), %rsi
	leaq	rk_fix_hint(%rip), %rdi
	call	fputs@PLT
	addq	$8, %rsp
	ret
	.size	rk_calls_show, .-rk_calls_show
	.section	.rodata
rk_fix_hint: .string "\n  lyn fix FILE writes it in every function that needs it, up to main (lyn fix -n FILE: only says which)"
	.section	.note.GNU-stack,"",@progbits
