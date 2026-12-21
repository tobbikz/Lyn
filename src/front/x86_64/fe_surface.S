/* Language surface: Float, records/fields, closures, enum variants, postfix call.
 * Called from fe.S. Tree-walk eval only; VM/AOT stay fail-closed on these kinds.
 */
	.text

/* rdi = NUL string of digits and one dot. xmm0 = value. */
	.globl	surf_atof
	.type	surf_atof, @function
surf_atof:
	pxor	%xmm0, %xmm0
	movsd	.Lsurf_ten(%rip), %xmm2
.Lat_i:
	movzbl	(%rdi), %eax
	testb	%al, %al
	je	.Lat_done
	cmpb	$46, %al
	je	.Lat_dot
	subb	$48, %al
	mulsd	%xmm2, %xmm0
	cvtsi2sdl	%eax, %xmm1
	addsd	%xmm1, %xmm0
	addq	$1, %rdi
	jmp	.Lat_i
.Lat_dot:
	addq	$1, %rdi
	movsd	.Lsurf_tenth(%rip), %xmm3
.Lat_f:
	movzbl	(%rdi), %eax
	testb	%al, %al
	je	.Lat_done
	subb	$48, %al
	cvtsi2sdl	%eax, %xmm1
	mulsd	%xmm3, %xmm1
	addsd	%xmm1, %xmm0
	mulsd	.Lsurf_tenth(%rip), %xmm3
	addq	$1, %rdi
	jmp	.Lat_f
.Lat_done:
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
	call	parse_primary
	movq	%rax, %r12
	call	surf_zero
	movq	%rax, %r13
	movl	$1, 4(%r13)			/* Int literal 0: node kind 0, type 1, value at +8 */
	call	surf_zero
	movq	%rax, %rbx
	movl	$4, (%rbx)
	movl	$1, 4(%rbx)
	movb	$45, 64(%rbx)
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
	jg	.Lpx_store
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
	call	parse_block_into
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
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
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
	jg	.Lrl_put
	testl	%r13d, %r13d
	jne	.Lrl_grow
	movl	$4, %r13d
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, %r12
	movl	$32, %edi
	call	al_aalloc
	movq	%rax, %r9
	jmp	.Lrl_put2
.Lrl_grow:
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
	movslq	%r13d, %rdi
	salq	$3, %rdi
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r9, %rsi
	movslq	%r14d, %rdx
	salq	$3, %rdx
	call	memcpy@PLT
	movq	%rax, %r9
	popq	%r8
.Lrl_put:
	/* r9 may be unset on first non-grow path only; first path sets r9 */
.Lrl_put2:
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
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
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
	call	parse_or
	movq	%rax, %r8
	cmpl	%r13d, %r14d
	jg	.Lpf_put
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
	call	surf_record_lit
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
	call	strcmp@PLT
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
	call	strcmp@PLT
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
	call	strcmp@PLT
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
	movq	%rsi, %rax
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
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	surf_unbound, .-surf_unbound

	.type	surf_num, @function
surf_num:
	movl	(%rdi), %eax
	cmpl	$5, %eax
	je	.Ln_f
	cmpl	$1, %eax
	je	.Ln_i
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
	cmpl	$5, (%rsi)
	je	.Lc_go
	cmpl	$5, (%rdx)
	jne	.Lc_no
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
	call	strcmp@PLT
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
	call	strcmp@PLT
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

	.globl	surf_call_clos
	.type	surf_call_clos, @function
surf_call_clos:
	/* rdi=out, rsi=closure val, rdx=arg expr**, ecx=nargs */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	%rbp
	subq	$72, %rsp
	movq	%rdi, 64(%rsp)
	movq	%rsi, %r15
	movq	%rdx, %r12
	movl	%ecx, %r13d
	movl	env_n(%rip), %ebp
	movq	24(%r15), %rbx
	movl	32(%r15), %r14d
	xorl	%eax, %eax
.Lcc_cap:
	cmpl	%r14d, %eax
	jge	.Lcc_args
	movslq	%eax, %rdx
	imulq	$48, %rdx, %rdx
	leaq	(%rbx,%rdx), %rsi
	subq	$48, %rsp
	movq	(%rsi), %rdi
	movdqu	8(%rsi), %xmm0
	movups	%xmm0, (%rsp)
	movdqu	24(%rsi), %xmm0
	movups	%xmm0, 16(%rsp)
	movq	40(%rsi), %rdx
	movq	%rdx, 32(%rsp)
	movl	%eax, 56(%rsp)
	call	al_env_push
	movl	56(%rsp), %eax
	addq	$48, %rsp
	addl	$1, %eax
	jmp	.Lcc_cap
.Lcc_args:
	movq	16(%r15), %rbx
	xorl	%r14d, %r14d
.Lcc_a:
	cmpl	%r13d, %r14d
	jge	.Lcc_body
	cmpl	8(%rbx), %r14d
	jge	.Lcc_body
	movq	(%r12,%r14,8), %rsi
	leaq	16(%rsp), %rdi
	call	eval_expr_al
	movq	16(%rbx), %rax
	movslq	%r14d, %rdx
	movq	(%rax,%rdx,8), %rdi
	subq	$48, %rsp
	movdqu	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqu	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	al_env_push
	addq	$48, %rsp
	addl	$1, %r14d
	jmp	.Lcc_a
.Lcc_body:
	cmpq	$0, 48(%rbx)
	je	.Lcc_stmts
	movq	48(%rbx), %rsi
	movq	64(%rsp), %rdi
	call	eval_expr_al
	jmp	.Lcc_done
.Lcc_stmts:
	movb	$0, 8(%rsp)
	leaq	16(%rsp), %rdi
	movq	32(%rbx), %rsi
	movl	40(%rbx), %edx
	leaq	8(%rsp), %rcx
	call	eval_stmts
	movq	64(%rsp), %rdi
	movdqu	16(%rsp), %xmm0
	movups	%xmm0, (%rdi)
	movdqu	32(%rsp), %xmm0
	movups	%xmm0, 16(%rdi)
	movq	48(%rsp), %rax
	movq	%rax, 32(%rdi)
.Lcc_done:
	movl	%ebp, env_n(%rip)
	addq	$72, %rsp
	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_call_clos, .-surf_call_clos

/* rdi=out rsi=name rdx=args ecx=nargs. eax=1 if local closure called. */
	.globl	surf_try_closure
	.type	surf_try_closure, @function
surf_try_closure:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_try_closure_body
	ret
surf_try_closure_body:
	pushq	%rbx
	pushq	%rdi
	pushq	%rdx
	pushq	%rcx
	movq	%rsi, %rdi
	call	surf_env_find
	popq	%rcx
	popq	%rdx
	popq	%rdi
	testq	%rax, %rax
	je	.Ltc0
	cmpl	$7, 8(%rax)
	je	.Ltc_cl
	cmpl	$10, 8(%rax)
	jne	.Ltc0
	movq	24(%rax), %rsi
	call	eval_call
	movl	$1, %eax
	popq	%rbx
	ret
.Ltc_cl:
	leaq	8(%rax), %rsi
	call	surf_call_clos
	movl	$1, %eax
	popq	%rbx
	ret
.Ltc0:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	surf_try_closure, .-surf_try_closure

/* rdi=out, rsi=expr. kinds 9..13 */
	.globl	surf_eval_extra
	.type	surf_eval_extra, @function
surf_eval_extra:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$56, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	(%r12), %eax
	cmpl	$9, %eax
	je	.Lee_f
	cmpl	$10, %eax
	je	.Lee_r
	cmpl	$11, %eax
	je	.Lee_fld
	cmpl	$12, %eax
	je	.Lee_cl
	cmpl	$13, %eax
	je	.Lee_ap
	cmpl	$15, %eax
	je	.Lee_try
	movl	$0, (%rbx)
	jmp	.Lee_ret
.Lee_f:
	movl	$5, (%rbx)
	movq	8(%r12), %rax
	movq	%rax, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.Lee_ret
.Lee_r:
	movl	40(%r12), %r13d
	movslq	%r13d, %rdi
	imulq	$48, %rdi, %rdi
	call	al_aalloc
	movq	%rax, %r14
	xorl	%eax, %eax
.Lee_rf:
	cmpl	%r13d, %eax
	jge	.Lee_rd
	movl	%eax, 48(%rsp)
	movq	24(%r12), %rdx
	movslq	%eax, %rcx
	movq	(%rdx,%rcx,8), %rdx
	imulq	$48, %rcx, %rcx
	movq	%rdx, (%r14,%rcx)
	movq	32(%r12), %rdx
	movslq	48(%rsp), %rcx
	movq	(%rdx,%rcx,8), %rsi
	leaq	(%rsp), %rdi
	call	eval_expr_al
	movl	48(%rsp), %eax
	movslq	%eax, %rcx
	imulq	$48, %rcx, %rcx
	movdqu	(%rsp), %xmm0
	movups	%xmm0, 8(%r14,%rcx)
	movdqu	16(%rsp), %xmm0
	movups	%xmm0, 24(%r14,%rcx)
	movq	32(%rsp), %rdx
	movq	%rdx, 40(%r14,%rcx)
	addl	$1, %eax
	jmp	.Lee_rf
.Lee_rd:
	movl	$6, (%rbx)
	movq	$0, 8(%rbx)
	movq	16(%r12), %rax
	movq	%rax, 16(%rbx)
	movq	%r14, 24(%rbx)
	movl	%r13d, 32(%rbx)
	jmp	.Lee_ret
.Lee_fld:
	movq	48(%r12), %rsi
	leaq	(%rsp), %rdi
	call	eval_expr_al
	cmpl	$6, (%rsp)
	je	.Lee_fldok
	cmpl	$8, (%rsp)
	je	.Lee_meth
	jmp	.Lee_badf
.Lee_fldok:
	movl	32(%rsp), %ecx
	movq	24(%rsp), %rdx
	xorl	%eax, %eax
.Lee_ff:
	cmpl	%ecx, %eax
	jge	.Lee_meth
	movslq	%eax, %r8
	imulq	$48, %r8, %r8
	movq	(%rdx,%r8), %rdi
	movq	16(%r12), %rsi
	movl	%eax, 48(%rsp)
	movl	%ecx, 52(%rsp)
	movq	%rdx, 40(%rsp)
	call	strcmp@PLT
	movl	%eax, %r9d
	movl	48(%rsp), %eax
	movl	52(%rsp), %ecx
	movq	40(%rsp), %rdx
	testl	%r9d, %r9d
	je	.Lee_fg
	addl	$1, 48(%rsp)
	movl	48(%rsp), %eax
	jmp	.Lee_ff
.Lee_fg:
	movslq	48(%rsp), %rax
	imulq	$48, %rax, %rax
	movdqu	8(%rdx,%rax), %xmm0
	movups	%xmm0, (%rbx)
	movdqu	24(%rdx,%rax), %xmm0
	movups	%xmm0, 16(%rbx)
	movq	40(%rdx,%rax), %rcx
	movq	%rcx, 32(%rbx)
	jmp	.Lee_ret
.Lee_badf:
	movq	16(%r12), %rsi
	leaq	.Lsurf_field(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lee_cl:
	movl	env_n(%rip), %r13d
	movslq	%r13d, %rdi
	imulq	$48, %rdi, %rdi
	testq	%rdi, %rdi
	jne	.Lee_cs
	movl	$8, %edi
.Lee_cs:
	call	al_aalloc
	movq	%rax, %r14
	testl	%r13d, %r13d
	jle	.Lee_cd
	movq	env(%rip), %rsi
	movq	%r14, %rdi
	movslq	%r13d, %rdx
	imulq	$48, %rdx, %rdx
	call	memcpy@PLT
.Lee_cd:
	movl	$7, (%rbx)
	movq	$0, 8(%rbx)
	movq	%r12, 16(%rbx)
	movq	%r14, 24(%rbx)
	movl	%r13d, 32(%rbx)
	jmp	.Lee_ret
.Lee_ap:
	movq	48(%r12), %rsi
	cmpl	$2, (%rsi)
	jne	.Lee_ap_ev
	movq	%rbx, %rdi
	movq	16(%rsi), %rsi
	movq	32(%r12), %rdx
	movl	40(%r12), %ecx
	call	eval_call
	jmp	.Lee_ret
.Lee_ap_ev:
	movq	48(%r12), %rsi
	leaq	(%rsp), %rdi
	call	eval_expr_al
	cmpl	$7, (%rsp)
	je	.Lee_ac
	cmpl	$9, (%rsp)
	je	.Lee_am
	cmpl	$10, (%rsp)
	je	.Lee_af
	cmpl	$2, (%rsp)
	jne	.Lee_bada
	movq	%rbx, %rdi
	movq	16(%rsp), %rsi
	movq	32(%r12), %rdx
	movl	40(%r12), %ecx
	call	eval_call
	jmp	.Lee_ret
.Lee_ac:
	movq	%rbx, %rdi
	leaq	(%rsp), %rsi
	movq	32(%r12), %rdx
	movl	40(%r12), %ecx
	call	surf_call_clos
	jmp	.Lee_ret
.Lee_am:
	movq	%rbx, %rdi
	leaq	(%rsp), %rsi
	movq	32(%r12), %rdx
	movl	40(%r12), %ecx
	call	surf_call_meth
	jmp	.Lee_ret
.Lee_af:
	movq	%rbx, %rdi
	movq	16(%rsp), %rsi
	movq	32(%r12), %rdx
	movl	40(%r12), %ecx
	call	eval_call
	jmp	.Lee_ret
.Lee_try:
	movq	48(%r12), %rsi
	movq	%rbx, %rdi
	call	surf_eval_try
	jmp	.Lee_ret
.Lee_meth:
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, %r14
	movdqu	(%rsp), %xmm0
	movups	%xmm0, (%r14)
	movdqu	16(%rsp), %xmm0
	movups	%xmm0, 16(%r14)
	movq	32(%rsp), %rax
	movq	%rax, 32(%r14)
	movl	$9, (%rbx)
	movq	$0, 8(%rbx)
	cmpl	$6, (%r14)
	jne	.Lee_mtag
	movq	16(%r14), %rax
	jmp	.Lee_mset
.Lee_mtag:
	movq	16(%r14), %rax
.Lee_mset:
	movq	%rax, 16(%rbx)
	movq	16(%r12), %rax
	movq	%rax, 24(%rbx)
	movq	%r14, 32(%rbx)
	jmp	.Lee_ret
.Lee_bada:
	leaq	.Lsurf_call(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lee_ret:
	addq	$56, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_eval_extra, .-surf_eval_extra

/* rdi=val. eax=1 if printed. */
/* fputs(str, stdout): surf_print used to call fputs with no stream (garbage %rsi -> segfault).
   Self-aligning (andq) because its callers push an odd number of saved regs around it. */
	.type	surf_puts, @function
surf_puts:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	movq	stdout@GOTPCREL(%rip), %rax
	movq	(%rax), %rsi
	call	al_fputs
	leave
	ret
	.size	surf_puts, .-surf_puts

	.globl	surf_print
	.type	surf_print, @function
surf_print:
	pushq	%rbx
	movq	%rdi, %rbx
	cmpl	$5, (%rbx)
	je	.Lpr_f
	cmpl	$6, (%rbx)
	je	.Lpr_r
	cmpl	$8, (%rbx)
	je	.Lpr_c
	xorl	%eax, %eax
	popq	%rbx
	ret
.Lpr_f:
	movsd	8(%rbx), %xmm0
	leaq	.Lsurf_fg(%rip), %rdi
	movl	$1, %eax
	call	al_printf
	movl	$1, %eax
	popq	%rbx
	ret
.Lpr_r:
	movq	16(%rbx), %rdi
	call	surf_puts
	movl	$123, %edi
	call	al_putchar
	movl	32(%rbx), %ecx
	movq	24(%rbx), %r8
	xorl	%edx, %edx
.Lpr_l:
	cmpl	%ecx, %edx
	jge	.Lpr_e
	testl	%edx, %edx
	je	.Lpr_n
	pushq	%rdx
	pushq	%rcx
	pushq	%r8
	movl	$44, %edi
	call	al_putchar
	popq	%r8
	popq	%rcx
	popq	%rdx
.Lpr_n:
	movslq	%edx, %rax
	imulq	$48, %rax, %rax
	movq	(%r8,%rax), %rdi
	pushq	%rdx
	pushq	%rcx
	pushq	%r8
	call	surf_puts
	movl	$58, %edi
	call	al_putchar
	popq	%r8
	popq	%rcx
	popq	%rdx
	movslq	%edx, %rax
	imulq	$48, %rax, %rax
	leaq	8(%r8,%rax), %rdi
	cmpl	$1, (%rdi)
	jne	.Lpr_s
	movq	8(%rdi), %rsi
	pushq	%rdx
	pushq	%rcx
	pushq	%r8
	leaq	.Lsurf_lld(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	popq	%r8
	popq	%rcx
	popq	%rdx
	jmp	.Lpr_nx
.Lpr_s:
	cmpl	$2, 8(%r8,%rax)
	jne	.Lpr_ff
	movq	24(%r8,%rax), %rdi
	pushq	%rdx
	pushq	%rcx
	pushq	%r8
	call	surf_puts
	popq	%r8
	popq	%rcx
	popq	%rdx
	jmp	.Lpr_nx
.Lpr_ff:
	cmpl	$5, 8(%r8,%rax)
	jne	.Lpr_nx
	movsd	16(%r8,%rax), %xmm0
	pushq	%rdx
	pushq	%rcx
	pushq	%r8
	leaq	.Lsurf_g(%rip), %rdi
	movl	$1, %eax
	call	al_printf
	popq	%r8
	popq	%rcx
	popq	%rdx
.Lpr_nx:
	addl	$1, %edx
	jmp	.Lpr_l
.Lpr_e:
	movl	$125, %edi
	call	al_putchar
	movl	$10, %edi
	call	al_putchar
	movl	$1, %eax
	popq	%rbx
	ret
.Lpr_c:
	movq	16(%rbx), %rdi
	call	surf_puts
	cmpl	$0, 32(%rbx)
	je	.Lpr_c0
	movl	$40, %edi
	call	al_putchar
	movq	24(%rbx), %rdi
	cmpl	$1, (%rdi)
	jne	.Lpr_cs
	movq	8(%rdi), %rsi
	leaq	.Lsurf_lld(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	jmp	.Lpr_cp
.Lpr_cs:
	cmpl	$2, (%rdi)
	jne	.Lpr_cp
	movq	16(%rdi), %rdi
	call	surf_puts
.Lpr_cp:
	movl	$41, %edi
	call	al_putchar
.Lpr_c0:
	movl	$10, %edi
	call	al_putchar
	movl	$1, %eax
	popq	%rbx
	ret
	.size	surf_print, .-surf_print

	.data
	.align 4
surf_pat_n:
	.long 0
	.globl	surf_early
surf_early:
	.long 0
	.globl	surf_early_v
	.align 8
surf_early_v:
	.zero 40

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

/* rdi=pattern kind 14, rsi=scrutinee val. eax=1 match; binds pushed. */
	.globl	surf_record_match
	.type	surf_record_match, @function
surf_record_match:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$16, %rsp
	movl	$0, surf_pat_n(%rip)
	cmpl	$6, (%rsi)
	jne	.Lrm0
	movq	%rdi, %rbx
	movq	%rsi, %r15
	movq	16(%rbx), %rdi
	movq	16(%r15), %rsi
	testq	%rsi, %rsi
	je	.Lrm_fields
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lrm0
.Lrm_fields:
	movl	40(%rbx), %r12d
	xorl	%r13d, %r13d
.Lrm_f:
	cmpl	%r12d, %r13d
	jge	.Lrm_ok
	movq	24(%rbx), %rax
	movslq	%r13d, %rdx
	movq	(%rax,%rdx,8), %r14
	movl	32(%r15), %ecx
	movq	24(%r15), %r8
	xorl	%edx, %edx
.Lrm_find:
	cmpl	%ecx, %edx
	jge	.Lrm0
	movslq	%edx, %rax
	imulq	$48, %rax, %rax
	movq	(%r8,%rax), %rdi
	movq	%r14, %rsi
	movl	%edx, 12(%rsp)
	movl	%ecx, 8(%rsp)
	movq	%r8, (%rsp)
	call	strcmp@PLT
	movl	12(%rsp), %edx
	movl	8(%rsp), %ecx
	movq	(%rsp), %r8
	testl	%eax, %eax
	je	.Lrm_hit
	addl	$1, %edx
	jmp	.Lrm_find
.Lrm_hit:
	movq	32(%rbx), %rax
	movslq	%r13d, %rcx
	movq	(%rax,%rcx,8), %rdi
	cmpb	$35, (%rdi)
	jne	.Lrm_wild
	movslq	%edx, %rax
	imulq	$48, %rax, %rax
	cmpl	$1, 8(%r8,%rax)
	jne	.Lrm0
	movq	%rdi,  (%rsp)
	pushq	%rdx
	pushq	%rcx
	pushq	%r8
	leaq	1(%rdi), %rdi
	call	atoi@PLT
	popq	%r8
	popq	%rcx
	popq	%rdx
	movslq	%edx, %rsi
	imulq	$48, %rsi, %rsi
	movslq	%eax, %rax
	cmpq	%rax, 16(%r8,%rsi)
	jne	.Lrm0
	jmp	.Lrm_next
.Lrm_wild:
	cmpb	$95, (%rdi)
	jne	.Lrm_bind
	cmpb	$0, 1(%rdi)
	je	.Lrm_next
.Lrm_bind:
	movslq	%edx, %rax
	imulq	$48, %rax, %rax
	leaq	8(%r8,%rax), %rsi
	subq	$48, %rsp
	movdqu	(%rsi), %xmm0
	movups	%xmm0, (%rsp)
	movdqu	16(%rsi), %xmm0
	movups	%xmm0, 16(%rsp)
	movq	32(%rsi), %rax
	movq	%rax, 32(%rsp)
	call	al_env_push
	addq	$48, %rsp
	addl	$1, surf_pat_n(%rip)
.Lrm_next:
	addl	$1, %r13d
	jmp	.Lrm_f
.Lrm_ok:
	movl	$1, %eax
	jmp	.Lrm_ret
.Lrm0:
	call	surf_pat_unbind
	xorl	%eax, %eax
.Lrm_ret:
	addq	$16, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_record_match, .-surf_record_match

	.globl	surf_pat_unbind
	.type	surf_pat_unbind, @function
surf_pat_unbind:
	movl	surf_pat_n(%rip), %eax
	testl	%eax, %eax
	je	.Lpu
	subl	%eax, env_n(%rip)
	movl	$0, surf_pat_n(%rip)
.Lpu:
	ret
	.size	surf_pat_unbind, .-surf_pat_unbind

	.globl	surf_ty_args
	.type	surf_ty_args, @function
surf_ty_args:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_ty_args_body
	ret
surf_ty_args_body:
	call	surf_tok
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
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_skip_ascribe_body
	ret
surf_skip_ascribe_body:
	call	surf_tok
	cmpl	$11, (%rax)
	jne	.Lsa0
	addl	$1, tp(%rip)
	call	parse_ty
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
	jg	.Lpc_st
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

	.type	surf_bind, @function
surf_bind:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_bind_body
	ret
surf_bind_body:
	/* rdi=name rsi=val */
	subq	$48, %rsp
	movdqu	(%rsi), %xmm0
	movups	%xmm0, (%rsp)
	movdqu	16(%rsi), %xmm0
	movups	%xmm0, 16(%rsp)
	movq	32(%rsi), %rax
	movq	%rax, 32(%rsp)
	call	al_env_push
	addl	$1, surf_pat_n(%rip)
	addq	$48, %rsp
	ret
	.size	surf_bind, .-surf_bind

/* rdi=pattern rsi=val. eax=1 match. binds on success; caller unbinds. */
	.globl	surf_ctor_match
	.type	surf_ctor_match, @function
surf_ctor_match:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r15
	movl	surf_pat_n(%rip), %eax
	movl	%eax, %r14d
	cmpl	$8, (%r15)
	jne	.Lcm0
	movq	16(%rbx), %rdi
	movq	16(%r15), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lcm0
	movl	40(%rbx), %r12d
	cmpl	32(%r15), %r12d
	jne	.Lcm0
	xorl	%r13d, %r13d
.Lcm_i:
	cmpl	%r12d, %r13d
	jge	.Lcm_ok
	movq	24(%rbx), %rax
	movslq	%r13d, %rdx
	movq	(%rax,%rdx,8), %rcx
	movq	24(%r15), %rax
	imulq	$40, %rdx, %rdx
	leaq	(%rax,%rdx), %rsi
	movl	(%rcx), %eax
	cmpl	$0, %eax
	je	.Lcm_int
	cmpl	$15, %eax
	je	.Lcm_nest
	cmpl	$2, %eax
	jne	.Lcm_fail
	movq	16(%rcx), %rdi
	cmpb	$95, (%rdi)
	jne	.Lcm_bind
	cmpb	$0, 1(%rdi)
	je	.Lcm_next
.Lcm_bind:
	movq	%rsi, %r8
	movq	16(%rcx), %rdi
	movq	%r8, %rsi
	call	surf_bind
	jmp	.Lcm_next
.Lcm_int:
	cmpl	$1, (%rsi)
	jne	.Lcm_fail
	movq	8(%rcx), %rax
	cmpq	8(%rsi), %rax
	jne	.Lcm_fail
	jmp	.Lcm_next
.Lcm_nest:
	movq	%rcx, %rdi
	call	surf_ctor_match
	testl	%eax, %eax
	je	.Lcm_fail
.Lcm_next:
	addl	$1, %r13d
	jmp	.Lcm_i
.Lcm_ok:
	movl	$1, %eax
	jmp	.Lcm_ret
.Lcm_fail:
.Lcm0:
	movl	surf_pat_n(%rip), %eax
	subl	%r14d, %eax
	jle	.Lcm_z
	subl	%eax, env_n(%rip)
	movl	%r14d, surf_pat_n(%rip)
.Lcm_z:
	xorl	%eax, %eax
.Lcm_ret:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_ctor_match, .-surf_ctor_match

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

	.globl	surf_eval_try
	.type	surf_eval_try, @function
surf_eval_try:
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	cmpl	$8, (%rsp)
	jne	.Ltr_bad
	movq	16(%rsp), %rdi
	leaq	.Lsurf_ok(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Ltr_yes
	movq	16(%rsp), %rdi
	leaq	.Lsurf_some(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Ltr_yes
	movq	16(%rsp), %rdi
	leaq	.Lsurf_err(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Ltr_no
	movq	16(%rsp), %rdi
	leaq	.Lsurf_none(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Ltr_bad
.Ltr_no:
	leaq	surf_early_v(%rip), %rdi
	leaq	(%rsp), %rsi
	call	surf_vcopy
	movl	$1, surf_early(%rip)
	movq	%rbx, %rdi
	leaq	(%rsp), %rsi
	call	surf_vcopy
	jmp	.Ltr_ret
.Ltr_yes:
	cmpl	$0, 32(%rsp)
	jle	.Ltr_bad
	movq	%rbx, %rdi
	movq	24(%rsp), %rsi
	call	surf_vcopy
	jmp	.Ltr_ret
.Ltr_bad:
	leaq	.Lsurf_try(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Ltr_ret:
	addq	$48, %rsp
	popq	%rbx
	ret
	.size	surf_eval_try, .-surf_eval_try

	.globl	surf_is_ctor
	.type	surf_is_ctor, @function
surf_is_ctor:
	pushq	%rdi
	leaq	.Lsurf_some(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lic1
	movq	(%rsp), %rdi
	leaq	.Lsurf_ok(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lic1
	movq	(%rsp), %rdi
	leaq	.Lsurf_err(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lic1
	movq	(%rsp), %rdi
	leaq	.Lsurf_none(%rip), %rsi
	call	strcmp@PLT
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

/* rdi=out rsi=name rdx=args ecx=nargs. eax=1 if constructed. */
	.globl	surf_try_ctor
	.type	surf_try_ctor, @function
surf_try_ctor:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	surf_try_ctor_body
	ret
surf_try_ctor_body:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, %r14d
	movq	%r12, %rdi
	call	surf_is_ctor
	testl	%eax, %eax
	je	.Ltcn
	movslq	%r14d, %rdi
	imulq	$40, %rdi, %rdi
	testq	%rdi, %rdi
	jne	.Ltca
	movl	$8, %edi
.Ltca:
	call	al_aalloc
	movq	%rax, %r8
	xorl	%ecx, %ecx
.Ltcl:
	cmpl	%r14d, %ecx
	jge	.Ltcd
	pushq	%r8
	pushq	%rcx
	movslq	%ecx, %rax
	movq	(%r13,%rax,8), %rsi
	subq	$48, %rsp
	leaq	(%rsp), %rdi
	call	eval_expr_al
	movq	56(%rsp), %r8
	movl	48(%rsp), %ecx
	movslq	%ecx, %rax
	imulq	$40, %rax, %rax
	addq	%r8, %rax
	movq	%rax, %rdi
	leaq	(%rsp), %rsi
	call	surf_vcopy
	addq	$48, %rsp
	popq	%rcx
	popq	%r8
	addl	$1, %ecx
	jmp	.Ltcl
.Ltcd:
	movl	$8, (%rbx)
	movq	$0, 8(%rbx)
	movq	%r12, 16(%rbx)
	movq	%r8, 24(%rbx)
	movl	%r14d, 32(%rbx)
	movl	$1, %eax
	jmp	.Ltcr
.Ltcn:
	xorl	%eax, %eax
.Ltcr:
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_try_ctor, .-surf_try_ctor

/* rdi=out rsi=method val rdx=args ecx=nargs */
	.globl	surf_call_meth
	.type	surf_call_meth, @function
surf_call_meth:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$64, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, %r14d
	movq	16(%r12), %rdi
	call	strlen@PLT
	movq	%rax, %r15
	movq	24(%r12), %rdi
	call	strlen@PLT
	leaq	2(%r15,%rax), %rdi
	call	al_aalloc
	movq	%rax, %r15
	movq	%rax, %rdi
	movq	16(%r12), %rsi
	call	strcpy@PLT
	movq	%r15, %rdi
	call	strlen@PLT
	movb	$46, (%r15,%rax)
	leaq	1(%r15,%rax), %rdi
	movq	24(%r12), %rsi
	call	strcpy@PLT
	movq	%r15, %rdi
	call	al_find_fn
	testq	%rax, %rax
	je	.Lcmth_bad
	movq	%rax, (%rsp)
	leal	1(%r14), %eax
	movslq	%eax, %rdi
	imulq	$40, %rdi, %rdi
	call	al_aalloc
	movq	%rax, %r15
	movq	32(%r12), %rsi
	movq	%r15, %rdi
	call	surf_vcopy
	xorl	%ecx, %ecx
.Lcmth_a:
	cmpl	%r14d, %ecx
	jge	.Lcmth_go
	movl	%ecx, 8(%rsp)
	movslq	%ecx, %rax
	movq	(%r13,%rax,8), %rsi
	leaq	16(%rsp), %rdi
	call	eval_expr_al
	movl	8(%rsp), %ecx
	movslq	%ecx, %rax
	addq	$1, %rax
	imulq	$40, %rax, %rax
	leaq	(%r15,%rax), %rdi
	leaq	16(%rsp), %rsi
	call	surf_vcopy
	movl	8(%rsp), %ecx
	addl	$1, %ecx
	jmp	.Lcmth_a
.Lcmth_go:
	movq	%rbx, %rdi
	movq	(%rsp), %rsi
	movq	%r15, %rdx
	leal	1(%r14), %ecx
	call	al_eval_fn
	jmp	.Lcmth_ret
.Lcmth_bad:
	leaq	.Lsurf_call(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lcmth_ret:
	addq	$64, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_call_meth, .-surf_call_meth

	.type	surf_arg, @function
surf_arg:
	/* edi=index rsi=dest ; uses caller r13 args */
	movslq	%edi, %rax
	movq	(%r13,%rax,8), %rsi
	movq	%rsi, %rax
	movq	%rdx, %rdi
	movq	%rax, %rsi
	jmp	eval_expr
	.size	surf_arg, .-surf_arg

/* rdi=out rsi=name rdx=args ecx=nargs. eax=1 if receiver.method called. */
	.globl	surf_try_method
	.type	surf_try_method, @function
surf_try_method:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$80, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, %r14d
	movq	%r12, %rdi
	movl	$46, %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.Ltm0
	movq	%rax, %r15
	movq	%r12, %rdi
	call	strlen@PLT
	movq	%rax, %rdi
	addq	$1, %rdi
	call	al_aalloc
	movq	%rax, %rdi
	movq	%r12, %rsi
	call	strcpy@PLT
	movq	%r15, %rdx
	subq	%r12, %rdx
	movb	$0, (%rax,%rdx)
	movq	%rax, (%rsp)
	movq	%rax, %rdi
	call	surf_env_find
	testq	%rax, %rax
	je	.Ltm0
	leaq	8(%rax), %rsi
	cmpl	$6, (%rsi)
	je	.Ltm_ty
	cmpl	$8, (%rsi)
	jne	.Ltm0
	movq	%rsi, 8(%rsp)
	movq	16(%rsi), %rdi
	call	surf_enum_of
	movq	8(%rsp), %rsi
	testq	%rax, %rax
	jne	.Ltm_en
.Ltm_ty:
	movq	16(%rsi), %rax
.Ltm_en:
	movq	%rax, 32(%rsp)
	movq	%rax, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	movq	%rax, %r8
	leaq	1(%r15), %rdi
	call	strlen@PLT
	leaq	2(%r8,%rax), %rdi
	call	al_aalloc
	movq	%rax, %r12
	movq	%rax, %rdi
	movq	32(%rsp), %rsi
	call	strcpy@PLT
	movq	%r12, %rdi
	call	strlen@PLT
	movb	$46, (%r12,%rax)
	leaq	1(%r12,%rax), %rdi
	leaq	1(%r15), %rsi
	call	strcpy@PLT
	movq	%r12, %rdi
	call	al_find_fn
	testq	%rax, %rax
	je	.Ltm0
	movq	%rax, 16(%rsp)
	leal	1(%r14), %eax
	movslq	%eax, %rdi
	imulq	$40, %rdi, %rdi
	call	al_aalloc
	movq	%rax, %r12
	movq	%r12, %rdi
	movq	8(%rsp), %rsi
	call	surf_vcopy
	xorl	%ecx, %ecx
.Ltm_a:
	cmpl	%r14d, %ecx
	jge	.Ltm_go
	movl	%ecx, 24(%rsp)
	movslq	%ecx, %rax
	movq	(%r13,%rax,8), %rsi
	leaq	32(%rsp), %rdi
	call	eval_expr_al
	movl	24(%rsp), %ecx
	movslq	%ecx, %rax
	addq	$1, %rax
	imulq	$40, %rax, %rax
	leaq	(%r12,%rax), %rdi
	leaq	32(%rsp), %rsi
	call	surf_vcopy
	movl	24(%rsp), %ecx
	addl	$1, %ecx
	jmp	.Ltm_a
.Ltm_go:
	movq	%rbx, %rdi
	movq	16(%rsp), %rsi
	movq	%r12, %rdx
	leal	1(%r14), %ecx
	call	al_eval_fn
	movl	$1, %eax
	jmp	.Ltm_ret
.Ltm0:
	xorl	%eax, %eax
.Ltm_ret:
	addq	$80, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_try_method, .-surf_try_method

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
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lh_len
	movq	%r14, %rdi
	leaq	.Lsurf_lset(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lh_set
	movq	%r14, %rdi
	leaq	.Lsurf_lpop(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lh_pop
	movq	%r14, %rdi
	leaq	.Lsurf_lslice(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lh_sl
	movq	%r14, %rdi
	leaq	.Lsurf_sf(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lh_sf
	movq	%r14, %rdi
	leaq	.Lsurf_intn(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lh_int
	movq	%r14, %rdi
	leaq	.Lsurf_iok(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lh_iok
	movq	%r14, %rdi
	leaq	.Lsurf_iw(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lh_iw
	movq	%r14, %rdi
	leaq	.Lsurf_ip(%rip), %rsi
	call	strcmp@PLT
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
	addq	$48, %rsp
	jmp	.Lh_miss
.Lh_ll:
	movl	32(%rsp), %edi
	addq	$48, %rsp
	movl	$1, (%r15)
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
	movl	32(%rsp), %ebx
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
	movl	56(%rsp), %eax
	testl	%eax, %eax
	js	.Lh_sok
	cmpl	%ebx, %eax
	jge	.Lh_sok
	movslq	%eax, %rax
	imulq	$40, %rax, %rax
	leaq	(%r14,%rax), %rdi
	leaq	96(%rsp), %rsi
	call	surf_vcopy
.Lh_sok:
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
	leaq	.Lsurf_g(%rip), %rdx
	movl	$1, %eax
	subq	$16, %rsp
	movq	%rdi, (%rsp)
	call	al_snprintf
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

	.type	surf_applyv, @function
surf_applyv:
	/* rdi=out rsi=fn val rdx=Val* ecx=n */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$16, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, %r14d
	cmpl	$10, (%r12)
	je	.Lav_n
	cmpl	$7, (%r12)
	jne	.Lav_bad
	movl	env_n(%rip), %eax
	movl	%eax, (%rsp)
	movq	16(%r12), %r12
	movq	24(%rsi), %rsi
	movl	32(%r12), %ecx
	/* restore closure val pointer: r12 was overwritten. redo. */
	jmp	.Lav_bad
.Lav_n:
	movq	16(%r12), %rdi
	call	al_find_fn
	testq	%rax, %rax
	je	.Lav_bad
	movq	%rbx, %rdi
	movq	%rax, %rsi
	movq	%r13, %rdx
	call	al_eval_fn
	jmp	.Lav_ret
.Lav_bad:
	movq	%rbx, %rdi
	call	surf_vzero
.Lav_ret:
	addq	$16, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_applyv, .-surf_applyv

	.type	surf_closv, @function
surf_closv:
	/* rdi=out rsi=closure val rdx=Val* ecx=n */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	%rbp
	subq	$72, %rsp
	movq	%rdi, 48(%rsp)
	movq	%rsi, %r15
	movq	%rdx, %r12
	movl	%ecx, %r13d
	movl	env_n(%rip), %ebp
	movq	24(%r15), %rbx
	movl	32(%r15), %r14d
	xorl	%eax, %eax
.Lcv_cap:
	cmpl	%r14d, %eax
	jge	.Lcv_args
	movslq	%eax, %rdx
	imulq	$48, %rdx, %rdx
	leaq	(%rbx,%rdx), %rsi
	subq	$48, %rsp
	movq	(%rsi), %rdi
	movdqu	8(%rsi), %xmm0
	movups	%xmm0, (%rsp)
	movdqu	24(%rsi), %xmm0
	movups	%xmm0, 16(%rsp)
	movq	40(%rsi), %rdx
	movq	%rdx, 32(%rsp)
	movl	%eax, 40(%rsp)
	call	al_env_push
	movl	40(%rsp), %eax
	addq	$48, %rsp
	addl	$1, %eax
	jmp	.Lcv_cap
.Lcv_args:
	movq	16(%r15), %rbx
	xorl	%r14d, %r14d
.Lcv_a:
	cmpl	%r13d, %r14d
	jge	.Lcv_body
	cmpl	8(%rbx), %r14d
	jge	.Lcv_body
	movq	16(%rbx), %rax
	movslq	%r14d, %rdx
	movq	(%rax,%rdx,8), %rdi
	movslq	%r14d, %rdx
	imulq	$40, %rdx, %rdx
	leaq	(%r12,%rdx), %rsi
	subq	$48, %rsp
	movdqu	(%rsi), %xmm0
	movups	%xmm0, (%rsp)
	movdqu	16(%rsi), %xmm0
	movups	%xmm0, 16(%rsp)
	movq	32(%rsi), %rax
	movq	%rax, 32(%rsp)
	call	al_env_push
	addq	$48, %rsp
	addl	$1, %r14d
	jmp	.Lcv_a
.Lcv_body:
	cmpq	$0, 48(%rbx)
	je	.Lcv_st
	movq	48(%rbx), %rsi
	movq	48(%rsp), %rdi
	call	eval_expr_al
	jmp	.Lcv_done
.Lcv_st:
	movb	$0, (%rsp)
	leaq	8(%rsp), %rdi
	movq	32(%rbx), %rsi
	movl	40(%rbx), %edx
	movq	%rsp, %rcx
	call	eval_stmts
	movq	48(%rsp), %rdi
	movdqu	8(%rsp), %xmm0
	movups	%xmm0, (%rdi)
	movdqu	24(%rsp), %xmm0
	movups	%xmm0, 16(%rdi)
	movq	40(%rsp), %rax
	movq	%rax, 32(%rdi)
.Lcv_done:
	movl	%ebp, env_n(%rip)
	addq	$72, %rsp
	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_closv, .-surf_closv

	.type	surf_callv, @function
surf_callv:
	cmpl	$7, (%rsi)
	je	surf_closv
	jmp	surf_applyv
	.size	surf_callv, .-surf_callv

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
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lfmt_map
	movq	%r14, %rdi
	leaq	.Lsurf_lf(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lst_flt
	movq	%r14, %rdi
	leaq	.Lsurf_mn(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lst_mn
	movq	%r14, %rdi
	leaq	.Lsurf_ms(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lst_ms
	movq	%r14, %rdi
	leaq	.Lsurf_mg(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lst_mg
	movq	%r14, %rdi
	leaq	.Lsurf_jp(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lst_jp
	movq	%r14, %rdi
	leaq	.Lsurf_js(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lst_js
	movq	%r14, %rdi
	leaq	.Lsurf_sfmt(%rip), %rsi
	call	strcmp@PLT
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
	call	surf_callv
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
	call	surf_callv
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
	movl	$0, 132(%rsp)
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	movl	$2, %edi
	leaq	96(%rsp), %rdx
	call	surf_arg
	cmpl	$12, (%rsp)
	jne	.Lst_bad2
	cmpl	$2, 48(%rsp)
	jne	.Lst_bad2
	movl	32(%rsp), %ebx
	leal	1(%rbx), %edi
	movslq	%edi, %rdi
	salq	$3, %rdi
	call	al_aalloc
	movq	%rax, 136(%rsp)
	leal	1(%rbx), %edi
	movslq	%edi, %rdi
	imulq	$40, %rdi, %rdi
	call	al_aalloc
	movq	%rax, 144(%rsp)
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
.Lst_sc:
	cmpl	%ebx, %r12d
	jge	.Lst_si
	movq	16(%rsp), %rsi
	movslq	%r12d, %rax
	movq	(%rsi,%rax,8), %rdi
	movq	64(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lst_srep
	movq	136(%rsp), %rdi
	movslq	%r13d, %rax
	movq	16(%rsp), %rsi
	movslq	%r12d, %rdx
	movq	(%rsi,%rdx,8), %rcx
	movq	%rcx, (%rdi,%rax,8)
	movq	144(%rsp), %rdi
	movslq	%r13d, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %rdi
	movq	24(%rsp), %rsi
	movslq	%r12d, %rdx
	imulq	$40, %rdx, %rdx
	addq	%rdx, %rsi
	call	surf_vcopy
	addl	$1, %r13d
	addl	$1, %r12d
	jmp	.Lst_sc
.Lst_srep:
	movq	136(%rsp), %rdi
	movslq	%r13d, %rax
	movq	64(%rsp), %rcx
	movq	%rcx, (%rdi,%rax,8)
	movq	144(%rsp), %rdi
	movslq	%r13d, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %rdi
	leaq	96(%rsp), %rsi
	call	surf_vcopy
	addl	$1, %r13d
	movl	$1, 132(%rsp)
	addl	$1, %r12d
	/* copy rest unchanged */
.Lst_sr2:
	cmpl	%ebx, %r12d
	jge	.Lst_sd
	movq	136(%rsp), %rdi
	movslq	%r13d, %rax
	movq	16(%rsp), %rsi
	movslq	%r12d, %rdx
	movq	(%rsi,%rdx,8), %rcx
	movq	%rcx, (%rdi,%rax,8)
	movq	144(%rsp), %rdi
	movslq	%r13d, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %rdi
	movq	24(%rsp), %rsi
	movslq	%r12d, %rdx
	imulq	$40, %rdx, %rdx
	addq	%rdx, %rsi
	call	surf_vcopy
	addl	$1, %r13d
	addl	$1, %r12d
	jmp	.Lst_sr2
.Lst_si:
	cmpl	$0, 132(%rsp)
	jne	.Lst_sd
	movq	136(%rsp), %rdi
	movslq	%r13d, %rax
	movq	64(%rsp), %rcx
	movq	%rcx, (%rdi,%rax,8)
	movq	144(%rsp), %rdi
	movslq	%r13d, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %rdi
	leaq	96(%rsp), %rsi
	call	surf_vcopy
	addl	$1, %r13d
.Lst_sd:
	movl	$12, (%r15)
	movq	$0, 8(%r15)
	movq	136(%rsp), %rax
	movq	%rax, 16(%r15)
	movq	144(%rsp), %rax
	movq	%rax, 24(%r15)
	movl	%r13d, 32(%r15)
	addq	$152, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_mg:
	cmpl	$2, %r12d
	jne	.Lst0
	subq	$104, %rsp
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	cmpl	$12, (%rsp)
	jne	.Lst_badg
	xorl	%ebx, %ebx
.Lst_gf:
	cmpl	32(%rsp), %ebx
	jge	.Lst_gn
	movq	16(%rsp), %rsi
	movslq	%ebx, %rax
	movq	(%rsi,%rax,8), %rdi
	movq	64(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lst_gy
	addl	$1, %ebx
	jmp	.Lst_gf
.Lst_gy:
	movq	24(%rsp), %rsi
	movslq	%ebx, %rax
	imulq	$40, %rax, %rax
	addq	%rax, %rsi
	movq	%r15, %rdi
	call	surf_some
	addq	$104, %rsp
	movl	$1, %eax
	popq	%rbx
	ret
.Lst_gn:
	movq	%r15, %rdi
	call	surf_none
	addq	$104, %rsp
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

	.type	surf_json, @function
surf_json:
	/* rdi=cstr. rax=Val* */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
.Lj_sp:
	movzbl	(%rbx), %eax
	cmpb	$32, %al
	je	.Lj_adv
	cmpb	$9, %al
	je	.Lj_adv
	cmpb	$10, %al
	jne	.Lj_go
.Lj_adv:
	addq	$1, %rbx
	jmp	.Lj_sp
.Lj_go:
	cmpb	$123, %al
	je	.Lj_obj
	cmpb	$34, %al
	je	.Lj_str
	cmpb	$45, %al
	je	.Lj_num
	cmpb	$48, %al
	jb	.Lj_bad
	cmpb	$57, %al
	ja	.Lj_bad
.Lj_num:
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	cmpb	$45, (%rbx)
	jne	.Lj_nd
	movl	$1, %r13d
	addq	$1, %rbx
.Lj_nd:
	movzbl	(%rbx), %eax
	cmpb	$48, %al
	jb	.Lj_ne
	cmpb	$57, %al
	ja	.Lj_ne
	imulq	$10, %r12, %r12
	subb	$48, %al
	movzbl	%al, %eax
	addq	%rax, %r12
	addq	$1, %rbx
	jmp	.Lj_nd
.Lj_ne:
	testl	%r13d, %r13d
	je	.Lj_np
	negq	%r12
.Lj_np:
	movl	$40, %edi
	call	al_aalloc
	movl	$1, (%rax)
	movq	%r12, 8(%rax)
	movq	$0, 16(%rax)
	movq	$0, 24(%rax)
	movl	$0, 32(%rax)
	jmp	.Lj_ret
.Lj_str:
	addq	$1, %rbx
	movq	%rbx, %r12
.Lj_ss:
	cmpb	$0, (%rbx)
	je	.Lj_bad
	cmpb	$34, (%rbx)
	je	.Lj_se
	addq	$1, %rbx
	jmp	.Lj_ss
.Lj_se:
	movb	$0, (%rbx)
	movq	%r12, %rdi
	call	al_astr
	movq	%rax, %r12
	movb	$34, (%rbx)
	movl	$40, %edi
	call	al_aalloc
	movl	$2, (%rax)
	movq	$0, 8(%rax)
	movq	%r12, 16(%rax)
	movq	$0, 24(%rax)
	movl	$0, 32(%rax)
	jmp	.Lj_ret
.Lj_obj:
	addq	$1, %rbx
	movl	$8, %r13d
	movslq	%r13d, %rdi
	imulq	$48, %rdi, %rdi
	call	al_aalloc
	movq	%rax, %r12
	xorl	%eax, %eax
	movl	%eax, %r13d
.Lj_of:
	movzbl	(%rbx), %eax
	cmpb	$32, %al
	jne	.Lj_ok
	addq	$1, %rbx
	jmp	.Lj_of
.Lj_ok:
	cmpb	$125, (%rbx)
	je	.Lj_oe
	cmpb	$34, (%rbx)
	jne	.Lj_bad
	addq	$1, %rbx
	movq	%rbx, %rdi
.Lj_ks:
	cmpb	$34, (%rbx)
	je	.Lj_ke
	addq	$1, %rbx
	jmp	.Lj_ks
.Lj_ke:
	movb	$0, (%rbx)
	call	al_astr
	movslq	%r13d, %rcx
	imulq	$48, %rcx, %rcx
	movq	%rax, (%r12,%rcx)
	movb	$34, (%rbx)
	addq	$1, %rbx
.Lj_col:
	cmpb	$32, (%rbx)
	jne	.Lj_c2
	addq	$1, %rbx
	jmp	.Lj_col
.Lj_c2:
	cmpb	$58, (%rbx)
	jne	.Lj_bad
	addq	$1, %rbx
	movq	%rbx, %rdi
	pushq	%r12
	pushq	%r13
	call	surf_json
	popq	%r13
	popq	%r12
	movslq	%r13d, %rcx
	imulq	$48, %rcx, %rcx
	leaq	8(%r12,%rcx), %rdi
	movq	%rax, %rsi
	call	surf_vcopy
	addl	$1, %r13d
	/* surf_json does not advance rbx past value. scan. */
.Lj_skip:
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.Lj_bad
	cmpb	$44, %al
	je	.Lj_com
	cmpb	$125, %al
	je	.Lj_oe
	addq	$1, %rbx
	jmp	.Lj_skip
.Lj_com:
	addq	$1, %rbx
	jmp	.Lj_of
.Lj_oe:
	movl	$40, %edi
	call	al_aalloc
	movl	$6, (%rax)
	movq	$0, 8(%rax)
	leaq	.Lsurf_json(%rip), %rcx
	movq	%rcx, 16(%rax)
	movq	%r12, 24(%rax)
	movl	%r13d, 32(%rax)
	jmp	.Lj_ret
.Lj_bad:
	movl	$40, %edi
	call	al_aalloc
	movl	$0, (%rax)
	movq	$0, 8(%rax)
	movq	$0, 16(%rax)
	movq	$0, 24(%rax)
	movl	$0, 32(%rax)
.Lj_ret:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_json, .-surf_json

	.type	surf_jstr, @function
surf_jstr:
	/* rdi=Val*. rax=string */
	pushq	%rbx
	movq	%rdi, %rbx
	cmpl	$1, (%rbx)
	je	.Ljs_i
	cmpl	$2, (%rbx)
	je	.Ljs_s
	cmpl	$6, (%rbx)
	je	.Ljs_r
	leaq	.Lsurf_null(%rip), %rdi
	call	al_astr
	popq	%rbx
	ret
.Ljs_s:
	movq	16(%rbx), %rdi
	call	al_astr
	popq	%rbx
	ret
.Ljs_i:
	subq	$40, %rsp
	movq	%rsp, %rdi
	movl	$32, %esi
	leaq	.Lsurf_lld(%rip), %rdx
	movq	8(%rbx), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	%rsp, %rdi
	call	al_astr
	addq	$40, %rsp
	popq	%rbx
	ret
.Ljs_r:
	subq	$264, %rsp
	movb	$123, (%rsp)
	movb	$0, 1(%rsp)
	movl	$1, %r8d
	xorl	%ecx, %ecx
.Ljs_f:
	cmpl	32(%rbx), %ecx
	jge	.Ljs_end
	testl	%ecx, %ecx
	je	.Ljs_nf
	movb	$44, (%rsp,%r8)
	addl	$1, %r8d
.Ljs_nf:
	movb	$34, (%rsp,%r8)
	addl	$1, %r8d
	movq	24(%rbx), %rsi
	movslq	%ecx, %rax
	imulq	$48, %rax, %rax
	movq	(%rsi,%rax), %rsi
.Ljs_cp:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	je	.Ljs_cq
	movb	%dl, (%rsp,%r8)
	addq	$1, %rsi
	addl	$1, %r8d
	jmp	.Ljs_cp
.Ljs_cq:
	movb	$34, (%rsp,%r8)
	movb	$58, 1(%rsp,%r8)
	addl	$2, %r8d
	movq	24(%rbx), %rsi
	movslq	%ecx, %rax
	imulq	$48, %rax, %rax
	leaq	8(%rsi,%rax), %rdi
	pushq	%rcx
	pushq	%r8
	call	surf_jstr
	popq	%r8
	popq	%rcx
	movq	%rax, %rsi
	cmpl	$2, %eax
	/* value kind unknown here; stringify ints without quotes via recursive already formatted.
	   strings need quotes if field val kind 2. re-eval kind. */
	movq	24(%rbx), %rdx
	movslq	%ecx, %rax
	imulq	$48, %rax, %rax
	cmpl	$2, 8(%rdx,%rax)
	jne	.Ljs_raw
	movb	$34, (%rsp,%r8)
	addl	$1, %r8d
.Ljs_putq:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	je	.Ljs_prq
	movb	%dl, (%rsp,%r8)
	addq	$1, %rsi
	addl	$1, %r8d
	jmp	.Ljs_putq
.Ljs_prq:
	movb	$34, (%rsp,%r8)
	addl	$1, %r8d
	jmp	.Ljs_nx
.Ljs_raw:
.Ljs_put:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	je	.Ljs_pr
	movb	%dl, (%rsp,%r8)
	addq	$1, %rsi
	addl	$1, %r8d
	jmp	.Ljs_put
.Ljs_pr:
.Ljs_nx:
	addl	$1, %ecx
	jmp	.Ljs_f
.Ljs_end:
	movb	$125, (%rsp,%r8)
	movb	$0, 1(%rsp,%r8)
	movq	%rsp, %rdi
	call	al_astr
	addq	$264, %rsp
	popq	%rbx
	ret
	.size	surf_jstr, .-surf_jstr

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
	call	strcmp@PLT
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
	call	strcmp@PLT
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
	call	strcmp@PLT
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
	call	strcmp@PLT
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
	call	strcmp@PLT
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
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lad_g
	movq	%rbx, %rdi
	leaq	.Lsurf_jvp(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lad_j
	movq	%rbx, %rdi
	leaq	.Lsurf_grad_rev(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lad_gr
	movq	%rbx, %rdi
	leaq	.Lsurf_vjp(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lad_vj
	popq	%rbx
	xorl	%eax, %eax
	ret
.Lad_g:
	cmpl	$2, %r12d
	jne	.Lad_no
	call	surf_ad_run
	jmp	.Lad_yes
.Lad_j:
	cmpl	$3, %r12d
	jne	.Lad_no
	call	surf_ad_run
	jmp	.Lad_yes
.Lad_gr:
	cmpl	$2, %r12d
	jne	.Lad_no
	call	surf_rev_run
	jmp	.Lad_yes
.Lad_vj:
	cmpl	$3, %r12d
	jne	.Lad_no
	call	surf_rev_run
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

	.type	surf_ad_run, @function
surf_ad_run:
	/* uses kit regs: r15 out, r13 args, r12 nargs. writes out. */
	pushq	%rbx
	movl	%r12d, %ebx
	pushq	%r12
	pushq	%r14
	subq	$160, %rsp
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
	cmpl	$3, %ebx
	jne	.Lar_seed
	movl	$2, %edi
	leaq	96(%rsp), %rdx
	/* 96 overlaps? use 112 */
	leaq	112(%rsp), %rdx
	call	surf_arg
	leaq	112(%rsp), %rdi
	call	surf_num
	movsd	%xmm0, %xmm1
.Lar_seed:
	movsd	%xmm1, 120(%rsp)
	movl	env_n(%rip), %eax
	movl	%eax, 128(%rsp)
	leaq	(%rsp), %rsi
	movsd	104(%rsp), %xmm0
	movsd	120(%rsp), %xmm1
	call	surf_ad_call
	movl	128(%rsp), %eax
	movl	%eax, env_n(%rip)
	cmpl	$3, %ebx
	je	.Lar_pair
	movl	$5, (%r15)
	movsd	%xmm1, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	jmp	.Lar_ok
.Lar_pair:
	movsd	%xmm0, 136(%rsp)
	movsd	%xmm1, 144(%rsp)
	movl	$80, %edi
	call	al_aalloc
	movl	$5, (%rax)
	movsd	136(%rsp), %xmm0
	movsd	%xmm0, 8(%rax)
	movq	$0, 16(%rax)
	movq	$0, 24(%rax)
	movl	$0, 32(%rax)
	movl	$5, 40(%rax)
	movsd	144(%rsp), %xmm0
	movsd	%xmm0, 48(%rax)
	movq	$0, 56(%rax)
	movq	$0, 64(%rax)
	movl	$0, 72(%rax)
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%rax, 24(%r15)
	movl	$2, 32(%r15)
.Lar_ok:
	addq	$160, %rsp
	popq	%r14
	popq	%r12
	popq	%rbx
	ret
.Lar_bad:
	movl	$0, (%r15)
	addq	$160, %rsp
	popq	%r14
	popq	%r12
	popq	%rbx
	ret
	.size	surf_ad_run, .-surf_ad_run

	.type	surf_ad_call, @function
surf_ad_call:
	/* rsi=fn val. primal at 104 of caller? use xmm from 104/120 stored by caller in locals.
	   This function expects primal bits in  - read from caller stack is fragile.
	   Re-read: caller stores primal 104(%rsp) seed 120(%rsp) BEFORE call, and this function's
	   stack is new. Caller must pass xmm0 primal xmm1 seed. */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rsi, %rbx
	subq	$16, %rsp
	movsd	%xmm0, (%rsp)
	movsd	%xmm1, 8(%rsp)
	cmpl	$10, (%rbx)
	je	.Lac_n
	cmpl	$7, (%rbx)
	jne	.Lac_x
	movq	16(%rbx), %r12
	movl	8(%r12), %eax
	testl	%eax, %eax
	jle	.Lac_x
	movq	16(%r12), %rax
	movq	(%rax), %rdi
	subq	$48, %rsp
	movl	$11, (%rsp)
	movsd	48(%rsp), %xmm0
	movsd	%xmm0, 8(%rsp)
	movsd	56(%rsp), %xmm0
	movsd	%xmm0, 16(%rsp)
	movq	$0, 24(%rsp)
	movl	$0, 32(%rsp)
	call	al_env_push
	addq	$48, %rsp
	cmpq	$0, 48(%r12)
	je	.Lac_cs
	movq	48(%r12), %rsi
	call	surf_ad_expr
	jmp	.Lac_x
.Lac_cs:
	movq	32(%r12), %rsi
	movl	40(%r12), %edx
	call	surf_ad_stmts
	jmp	.Lac_x
.Lac_n:
	movq	16(%rbx), %rdi
	call	al_find_fn
	testq	%rax, %rax
	je	.Lac_x
	movq	%rax, %r12
	movl	32(%r12), %eax
	testl	%eax, %eax
	jle	.Lac_x
	movq	24(%r12), %rax
	movq	(%rax), %rdi
	subq	$48, %rsp
	movl	$11, (%rsp)
	movsd	48(%rsp), %xmm0
	movsd	%xmm0, 8(%rsp)
	movsd	56(%rsp), %xmm0
	movsd	%xmm0, 16(%rsp)
	movq	$0, 24(%rsp)
	movl	$0, 32(%rsp)
	call	al_env_push
	addq	$48, %rsp
	cmpq	$0, 48(%r12)
	je	.Lac_fs
	movq	48(%r12), %rsi
	call	surf_ad_expr
	jmp	.Lac_x
.Lac_fs:
	movq	80(%r12), %rsi
	movl	88(%r12), %edx
	call	surf_ad_stmts
.Lac_x:
	addq	$16, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_ad_call, .-surf_ad_call

	.type	surf_ad_expr, @function
surf_ad_expr:
	/* rsi=expr. xmm0 primal xmm1 tangent */
	pushq	%rbx
	movq	%rsi, %rbx
	movl	(%rbx), %eax
	cmpl	$0, %eax
	je	.Lax_i
	cmpl	$9, %eax
	je	.Lax_f
	cmpl	$2, %eax
	je	.Lax_id
	cmpl	$4, %eax
	je	.Lax_bin
	cmpl	$5, %eax
	je	.Lax_cmp
	cmpl	$13, %eax
	je	.Lax_ap
	cmpl	$3, %eax
	je	.Lax_call
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	popq	%rbx
	ret
.Lax_call:
	/* F-ML-03c: call kind 3 — get / list_sum / other via eval (const wrt x) */
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lax_z
	leaq	.Lsurf_get(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lax_get
	movq	24(%rbx), %rdi
	leaq	.Lsurf_lsum(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lax_lsum
	/* constant call: eval_expr then num, tangent 0 */
	subq	$48, %rsp
	movq	%rsp, %rdi
	movq	%rbx, %rsi
	call	eval_expr_al
	movq	%rsp, %rdi
	call	surf_num
	pxor	%xmm1, %xmm1
	addq	$48, %rsp
	popq	%rbx
	ret
.Lax_get:
	/* get(listlit, intlit): AD the selected element */
	cmpl	$2, 40(%rbx)
	jne	.Lax_get_ev
	movq	32(%rbx), %rax
	movq	(%rax), %r8
	movq	8(%rax), %r9
	testq	%r8, %r8
	je	.Lax_get_ev
	testq	%r9, %r9
	je	.Lax_get_ev
	cmpl	$7, (%r8)
	jne	.Lax_get_ev
	cmpl	$0, (%r9)
	jne	.Lax_get_ev
	movl	8(%r9), %ecx
	cmpl	%ecx, 80(%r8)
	jle	.Lax_z
	testl	%ecx, %ecx
	js	.Lax_z
	movslq	%ecx, %rax
	movq	72(%r8), %rdx
	movq	(%rdx,%rax,8), %rsi
	call	surf_ad_expr
	popq	%rbx
	ret
.Lax_get_ev:
	subq	$48, %rsp
	movq	%rsp, %rdi
	movq	%rbx, %rsi
	call	eval_expr_al
	movq	%rsp, %rdi
	call	surf_num
	pxor	%xmm1, %xmm1
	addq	$48, %rsp
	popq	%rbx
	ret
.Lax_lsum:
	/* list_sum(listlit): sum primals/tangents of elems */
	cmpl	$1, 40(%rbx)
	jne	.Lax_z
	movq	32(%rbx), %rax
	movq	(%rax), %r8
	testq	%r8, %r8
	je	.Lax_z
	cmpl	$7, (%r8)
	jne	.Lax_z
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$16, %rsp
	movl	80(%r8), %r12d
	movq	72(%r8), %r13
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	movsd	%xmm0, (%rsp)
	movsd	%xmm1, 8(%rsp)
	xorl	%r14d, %r14d
.Lax_ls_i:
	cmpl	%r12d, %r14d
	jge	.Lax_ls_d
	movslq	%r14d, %rax
	movq	(%r13,%rax,8), %rsi
	call	surf_ad_expr
	addsd	(%rsp), %xmm0
	addsd	8(%rsp), %xmm1
	movsd	%xmm0, (%rsp)
	movsd	%xmm1, 8(%rsp)
	incl	%r14d
	jmp	.Lax_ls_i
.Lax_ls_d:
	movsd	(%rsp), %xmm0
	movsd	8(%rsp), %xmm1
	addq	$16, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lax_i:
	cvtsi2sdq	8(%rbx), %xmm0
	pxor	%xmm1, %xmm1
	popq	%rbx
	ret
.Lax_f:
	movsd	8(%rbx), %xmm0
	pxor	%xmm1, %xmm1
	popq	%rbx
	ret
.Lax_id:
	movq	16(%rbx), %rdi
	call	surf_env_find
	testq	%rax, %rax
	je	.Lax_z
	cmpl	$11, 8(%rax)
	je	.Lax_d
	leaq	8(%rax), %rdi
	call	surf_num
	pxor	%xmm1, %xmm1
	popq	%rbx
	ret
.Lax_d:
	movsd	16(%rax), %xmm0
	movsd	24(%rax), %xmm1
	popq	%rbx
	ret
.Lax_z:
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	popq	%rbx
	ret
.Lax_bin:
	pushq	%r12
	subq	$32, %rsp
	movq	48(%rbx), %rsi
	call	surf_ad_expr
	movsd	%xmm0, (%rsp)
	movsd	%xmm1, 8(%rsp)
	movq	56(%rbx), %rsi
	call	surf_ad_expr
	movsd	%xmm0, 16(%rsp)
	movsd	%xmm1, 24(%rsp)
	movzbl	64(%rbx), %eax
	movsd	(%rsp), %xmm0
	movsd	8(%rsp), %xmm1
	movsd	16(%rsp), %xmm2
	movsd	24(%rsp), %xmm3
	cmpl	$43, %eax
	je	.Lax_add
	cmpl	$45, %eax
	je	.Lax_sub
	cmpl	$42, %eax
	je	.Lax_mul
	cmpl	$47, %eax
	jne	.Lax_bout
	divsd	%xmm2, %xmm0
	movsd	%xmm1, %xmm4
	mulsd	%xmm2, %xmm4
	movsd	(%rsp), %xmm5
	mulsd	%xmm3, %xmm5
	subsd	%xmm5, %xmm4
	movsd	%xmm2, %xmm5
	mulsd	%xmm2, %xmm5
	divsd	%xmm5, %xmm4
	movsd	%xmm4, %xmm1
	jmp	.Lax_bout
.Lax_add:
	addsd	%xmm2, %xmm0
	addsd	%xmm3, %xmm1
	jmp	.Lax_bout
.Lax_sub:
	subsd	%xmm2, %xmm0
	subsd	%xmm3, %xmm1
	jmp	.Lax_bout
.Lax_mul:
	movsd	%xmm0, %xmm4
	mulsd	%xmm2, %xmm0
	mulsd	%xmm3, %xmm4
	movsd	16(%rsp), %xmm5
	mulsd	8(%rsp), %xmm5
	addsd	%xmm5, %xmm4
	movsd	%xmm4, %xmm1
.Lax_bout:
	addq	$32, %rsp
	popq	%r12
	popq	%rbx
	ret
.Lax_cmp:
	subq	$32, %rsp
	movq	48(%rbx), %rsi
	call	surf_ad_expr
	movsd	%xmm0, (%rsp)
	movq	56(%rbx), %rsi
	call	surf_ad_expr
	movsd	(%rsp), %xmm2
	ucomisd	%xmm0, %xmm2
	setb	%al
	seta	%ah
	movzbl	64(%rbx), %edx
	cmpl	$60, %edx
	je	.Lax_lt
	cmpl	$62, %edx
	je	.Lax_gt
	xorpd	%xmm0, %xmm0
	jmp	.Lax_cd
.Lax_lt:
	movzbl	%al, %eax
	cvtsi2sd	%eax, %xmm0
	jmp	.Lax_cd
.Lax_gt:
	movzbl	%ah, %eax
	cvtsi2sd	%eax, %xmm0
.Lax_cd:
	pxor	%xmm1, %xmm1
	addq	$32, %rsp
	popq	%rbx
	ret
.Lax_ap:
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	popq	%rbx
	ret
	.size	surf_ad_expr, .-surf_ad_expr

	.type	surf_ad_stmts, @function
surf_ad_stmts:
	/* rsi=stmts edx=n. xmm0/xmm1 last value */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rsi, %rbx
	movl	%edx, %r12d
	xorl	%r13d, %r13d
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
.Las:
	cmpl	%r12d, %r13d
	jge	.Las_ret
	movslq	%r13d, %rax
	salq	$7, %rax
	leaq	(%rbx,%rax), %r14
	movl	(%r14), %eax
	cmpl	$1, %eax
	je	.Las_b
	cmpl	$2, %eax
	je	.Las_a
	cmpl	$3, %eax
	je	.Las_r
	cmpl	$4, %eax
	je	.Las_if
	cmpl	$5, %eax
	je	.Las_w
	cmpl	$0, %eax
	je	.Las_e
	jmp	.Las_n
.Las_e:
	movq	16(%r14), %rsi
	call	surf_ad_expr
	jmp	.Las_n
.Las_b:
	movq	16(%r14), %rsi
	call	surf_ad_expr
	subq	$48, %rsp
	movq	8(%r14), %rdi
	movl	$11, (%rsp)
	movsd	%xmm0, 8(%rsp)
	movsd	%xmm1, 16(%rsp)
	movq	$0, 24(%rsp)
	movl	$0, 32(%rsp)
	call	al_env_push
	addq	$48, %rsp
	jmp	.Las_n
.Las_a:
	movq	16(%r14), %rsi
	call	surf_ad_expr
	movq	8(%r14), %rdi
	movsd	%xmm0, %xmm2
	movsd	%xmm1, %xmm3
	call	surf_env_find
	testq	%rax, %rax
	je	.Las_n
	movl	$11, 8(%rax)
	movsd	%xmm2, 16(%rax)
	movsd	%xmm3, 24(%rax)
	jmp	.Las_n
.Las_r:
	movq	16(%r14), %rsi
	call	surf_ad_expr
	jmp	.Las_ret
.Las_if:
	movq	24(%r14), %rsi
	call	surf_ad_expr
	xorpd	%xmm2, %xmm2
	ucomisd	%xmm2, %xmm0
	je	.Las_el
	movl	40(%r14), %edx
	movq	32(%r14), %rsi
	call	surf_ad_stmts
	jmp	.Las_n
.Las_el:
	movl	56(%r14), %edx
	movq	48(%r14), %rsi
	testq	%rsi, %rsi
	je	.Las_n
	call	surf_ad_stmts
	jmp	.Las_n
.Las_w:
	/* while (kind 5): cond @24, body @64/n @72 — duals through taken iters */
.Las_w_top:
	movq	24(%r14), %rsi
	call	surf_ad_expr
	xorpd	%xmm2, %xmm2
	ucomisd	%xmm2, %xmm0
	je	.Las_n
	movl	72(%r14), %edx
	movq	64(%r14), %rsi
	call	surf_ad_stmts
	jmp	.Las_w_top
.Las_n:
	addl	$1, %r13d
	jmp	.Las
.Las_ret:
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_ad_stmts, .-surf_ad_stmts

/* ---- reverse-mode AD (F-ML-03): tape + VJP --------------------------------
 * Tape entry 32B: op(i32) pad(i32) p0(i32) p1(i32) primal(f64) adj(f64)
 * op: 0=const 1=input 2=add 3=sub 4=mul 5=div
 * Env type 12 = tape index (i64 @ +16). Distinct from dual type 11.
 */
	.type	surf_rev_push, @function
surf_rev_push:
	/* edi=op esi=p0 edx=p1 xmm0=primal → eax=idx */
	movl	rev_tape_n(%rip), %eax
	cmpl	$4096, %eax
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
	movl	$-1, %eax
	ret
	.size	surf_rev_push, .-surf_rev_push

	.type	surf_rev_run, @function
surf_rev_run:
	/* kit regs: r15 out, r13 args, r12 nargs. grad_rev nargs=2, vjp=3. */
	pushq	%rbx
	movl	%r12d, %ebx
	pushq	%r12
	pushq	%r14
	subq	$160, %rsp
	movl	$0, rev_tape_n(%rip)
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	surf_arg
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	surf_arg
	leaq	48(%rsp), %rdi
	call	surf_num
	testl	%eax, %eax
	je	.Lrr_bad
	movsd	%xmm0, 104(%rsp)
	movsd	.Lsurf_one(%rip), %xmm1
	cmpl	$3, %ebx
	jne	.Lrr_seed
	movl	$2, %edi
	leaq	112(%rsp), %rdx
	call	surf_arg
	leaq	112(%rsp), %rdi
	call	surf_num
	movsd	%xmm0, %xmm1
.Lrr_seed:
	movsd	%xmm1, 120(%rsp)
	movl	env_n(%rip), %eax
	movl	%eax, 128(%rsp)
	leaq	(%rsp), %rsi
	movsd	104(%rsp), %xmm0
	call	surf_rev_call
	movl	%eax, 132(%rsp)
	movl	128(%rsp), %eax
	movl	%eax, env_n(%rip)
	cmpl	$0, 132(%rsp)
	js	.Lrr_bad
	movl	132(%rsp), %edi
	movsd	120(%rsp), %xmm0
	call	surf_rev_back
	movl	rev_input_idx(%rip), %eax
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	rev_tape(%rip), %r8
	movsd	24(%r8,%rcx), %xmm0
	movl	$5, (%r15)
	movsd	%xmm0, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	jmp	.Lrr_ok
.Lrr_bad:
	movl	$0, (%r15)
.Lrr_ok:
	addq	$160, %rsp
	popq	%r14
	popq	%r12
	popq	%rbx
	ret
	.size	surf_rev_run, .-surf_rev_run

	.type	surf_rev_call, @function
surf_rev_call:
	/* rsi=fn val, xmm0=primal x → eax=out tape idx */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rsi, %rbx
	subq	$16, %rsp
	movsd	%xmm0, (%rsp)
	/* tape INPUT */
	movl	$1, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	movsd	(%rsp), %xmm0
	call	surf_rev_push
	movl	%eax, rev_input_idx(%rip)
	movl	%eax, 8(%rsp)
	cmpl	$10, (%rbx)
	je	.Lrc_n
	cmpl	$7, (%rbx)
	jne	.Lrc_x
	movq	16(%rbx), %r12
	movl	8(%r12), %eax
	testl	%eax, %eax
	jle	.Lrc_x
	movq	16(%r12), %rax
	movq	(%rax), %rdi
	subq	$48, %rsp
	movl	$12, (%rsp)
	movslq	56(%rsp), %rax
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
	movq	$0, 24(%rsp)
	movl	$0, 32(%rsp)
	call	al_env_push
	addq	$48, %rsp
	cmpq	$0, 48(%r12)
	je	.Lrc_cs
	movq	48(%r12), %rsi
	call	surf_rev_expr
	jmp	.Lrc_done
.Lrc_cs:
	movq	32(%r12), %rsi
	movl	40(%r12), %edx
	call	surf_rev_stmts
	jmp	.Lrc_done
.Lrc_n:
	movq	16(%rbx), %rdi
	call	al_find_fn
	testq	%rax, %rax
	je	.Lrc_x
	movq	%rax, %r12
	movl	32(%r12), %eax
	testl	%eax, %eax
	jle	.Lrc_x
	movq	24(%r12), %rax
	movq	(%rax), %rdi
	subq	$48, %rsp
	movl	$12, (%rsp)
	movslq	56(%rsp), %rax
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
	movq	$0, 24(%rsp)
	movl	$0, 32(%rsp)
	call	al_env_push
	addq	$48, %rsp
	cmpq	$0, 48(%r12)
	je	.Lrc_fs
	movq	48(%r12), %rsi
	call	surf_rev_expr
	jmp	.Lrc_done
.Lrc_fs:
	movq	80(%r12), %rsi
	movl	88(%r12), %edx
	call	surf_rev_stmts
	jmp	.Lrc_done
.Lrc_x:
	movl	$-1, %eax
.Lrc_done:
	addq	$16, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_rev_call, .-surf_rev_call

	.type	surf_rev_expr, @function
surf_rev_expr:
	/* rsi=expr → eax=tape idx, xmm0=primal */
	pushq	%rbx
	movq	%rsi, %rbx
	movl	(%rbx), %eax
	cmpl	$0, %eax
	je	.Lrx_i
	cmpl	$9, %eax
	je	.Lrx_f
	cmpl	$2, %eax
	je	.Lrx_id
	cmpl	$4, %eax
	je	.Lrx_bin
	cmpl	$5, %eax
	je	.Lrx_cmp
	cmpl	$13, %eax
	je	.Lrx_ap
	cmpl	$3, %eax
	je	.Lrx_call
	pxor	%xmm0, %xmm0
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
	popq	%rbx
	ret
.Lrx_call:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lrx_z
	leaq	.Lsurf_get(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lrx_get
	movq	24(%rbx), %rdi
	leaq	.Lsurf_lsum(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lrx_lsum
	subq	$48, %rsp
	movq	%rsp, %rdi
	movq	%rbx, %rsi
	call	eval_expr_al
	movq	%rsp, %rdi
	call	surf_num
	addq	$48, %rsp
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
	popq	%rbx
	ret
.Lrx_get:
	cmpl	$2, 40(%rbx)
	jne	.Lrx_get_ev
	movq	32(%rbx), %rax
	movq	(%rax), %r8
	movq	8(%rax), %r9
	testq	%r8, %r8
	je	.Lrx_get_ev
	testq	%r9, %r9
	je	.Lrx_get_ev
	cmpl	$7, (%r8)
	jne	.Lrx_get_ev
	cmpl	$0, (%r9)
	jne	.Lrx_get_ev
	movl	8(%r9), %ecx
	cmpl	%ecx, 80(%r8)
	jle	.Lrx_z
	testl	%ecx, %ecx
	js	.Lrx_z
	movslq	%ecx, %rax
	movq	72(%r8), %rdx
	movq	(%rdx,%rax,8), %rsi
	call	surf_rev_expr
	popq	%rbx
	ret
.Lrx_get_ev:
	subq	$48, %rsp
	movq	%rsp, %rdi
	movq	%rbx, %rsi
	call	eval_expr_al
	movq	%rsp, %rdi
	call	surf_num
	addq	$48, %rsp
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
	popq	%rbx
	ret
.Lrx_lsum:
	cmpl	$1, 40(%rbx)
	jne	.Lrx_z
	movq	32(%rbx), %rax
	movq	(%rax), %r8
	testq	%r8, %r8
	je	.Lrx_z
	cmpl	$7, (%r8)
	jne	.Lrx_z
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$16, %rsp
	movl	80(%r8), %r12d
	movq	72(%r8), %r13
	pxor	%xmm0, %xmm0
	movsd	%xmm0, (%rsp)
	movl	$-1, 8(%rsp)
	xorl	%r14d, %r14d
	movl	$-1, %r15d
.Lrx_ls_i:
	cmpl	%r12d, %r14d
	jge	.Lrx_ls_d
	movslq	%r14d, %rax
	movq	(%r13,%rax,8), %rsi
	call	surf_rev_expr
	addsd	(%rsp), %xmm0
	movsd	%xmm0, (%rsp)
	/* chain: push add node linking prev tape idx with this elem */
	movl	8(%rsp), %esi
	movl	%eax, %edx
	movl	$2, %edi
	call	surf_rev_push
	movl	%eax, 8(%rsp)
	incl	%r14d
	jmp	.Lrx_ls_i
.Lrx_ls_d:
	movl	8(%rsp), %eax
	movsd	(%rsp), %xmm0
	addq	$16, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lrx_i:
	cvtsi2sdq	8(%rbx), %xmm0
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
	popq	%rbx
	ret
.Lrx_f:
	movsd	8(%rbx), %xmm0
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
	popq	%rbx
	ret
.Lrx_id:
	movq	16(%rbx), %rdi
	call	surf_env_find
	testq	%rax, %rax
	je	.Lrx_z
	cmpl	$12, 8(%rax)
	je	.Lrx_t
	leaq	8(%rax), %rdi
	call	surf_num
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
	popq	%rbx
	ret
.Lrx_t:
	movl	16(%rax), %eax
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	rev_tape(%rip), %r8
	movsd	16(%r8,%rcx), %xmm0
	popq	%rbx
	ret
.Lrx_z:
	pxor	%xmm0, %xmm0
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
	popq	%rbx
	ret
.Lrx_bin:
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$16, %rsp
	movq	48(%rbx), %rsi
	call	surf_rev_expr
	movl	%eax, %r12d
	movsd	%xmm0, (%rsp)
	movq	56(%rbx), %rsi
	call	surf_rev_expr
	movl	%eax, %r13d
	movsd	%xmm0, 8(%rsp)
	movzbl	64(%rbx), %eax
	movsd	(%rsp), %xmm0
	movsd	8(%rsp), %xmm1
	cmpl	$43, %eax
	je	.Lrx_add
	cmpl	$45, %eax
	je	.Lrx_sub
	cmpl	$42, %eax
	je	.Lrx_mul
	cmpl	$47, %eax
	jne	.Lrx_bout
	/* div */
	divsd	%xmm1, %xmm0
	movl	$5, %edi
	jmp	.Lrx_bpush
.Lrx_add:
	addsd	%xmm1, %xmm0
	movl	$2, %edi
	jmp	.Lrx_bpush
.Lrx_sub:
	subsd	%xmm1, %xmm0
	movl	$3, %edi
	jmp	.Lrx_bpush
.Lrx_mul:
	mulsd	%xmm1, %xmm0
	movl	$4, %edi
.Lrx_bpush:
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	surf_rev_push
	jmp	.Lrx_bdone
.Lrx_bout:
	/* unknown binop → const 0 */
	pxor	%xmm0, %xmm0
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
.Lrx_bdone:
	addq	$16, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lrx_cmp:
	subq	$32, %rsp
	movq	48(%rbx), %rsi
	call	surf_rev_expr
	movsd	%xmm0, (%rsp)
	movq	56(%rbx), %rsi
	call	surf_rev_expr
	movsd	(%rsp), %xmm2
	ucomisd	%xmm0, %xmm2
	setb	%al
	seta	%ah
	movzbl	64(%rbx), %edx
	cmpl	$60, %edx
	je	.Lrx_lt
	cmpl	$62, %edx
	je	.Lrx_gt
	xorpd	%xmm0, %xmm0
	jmp	.Lrx_cd
.Lrx_lt:
	movzbl	%al, %eax
	cvtsi2sd	%eax, %xmm0
	jmp	.Lrx_cd
.Lrx_gt:
	movzbl	%ah, %eax
	cvtsi2sd	%eax, %xmm0
.Lrx_cd:
	/* compare → const (no parent edges; same as fwd tangent 0) */
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
	addq	$32, %rsp
	popq	%rbx
	ret
.Lrx_ap:
	pxor	%xmm0, %xmm0
	xorl	%edi, %edi
	movl	$-1, %esi
	movl	$-1, %edx
	call	surf_rev_push
	popq	%rbx
	ret
	.size	surf_rev_expr, .-surf_rev_expr

	.type	surf_rev_stmts, @function
surf_rev_stmts:
	/* rsi=stmts edx=n → eax=last tape idx */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rsi, %rbx
	movl	%edx, %r12d
	xorl	%r13d, %r13d
	movl	$-1, %r15d
.Lrs:
	cmpl	%r12d, %r13d
	jge	.Lrs_ret
	movslq	%r13d, %rax
	salq	$7, %rax
	leaq	(%rbx,%rax), %r14
	movl	(%r14), %eax
	cmpl	$1, %eax
	je	.Lrs_b
	cmpl	$2, %eax
	je	.Lrs_a
	cmpl	$3, %eax
	je	.Lrs_r
	cmpl	$4, %eax
	je	.Lrs_if
	cmpl	$5, %eax
	je	.Lrs_w
	cmpl	$0, %eax
	je	.Lrs_e
	jmp	.Lrs_n
.Lrs_e:
	movq	16(%r14), %rsi
	call	surf_rev_expr
	movl	%eax, %r15d
	jmp	.Lrs_n
.Lrs_b:
	movq	16(%r14), %rsi
	call	surf_rev_expr
	movl	%eax, %r15d
	subq	$48, %rsp
	movq	8(%r14), %rdi
	movl	$12, (%rsp)
	movslq	%r15d, %rax
	movq	%rax, 8(%rsp)
	movq	$0, 16(%rsp)
	movq	$0, 24(%rsp)
	movl	$0, 32(%rsp)
	call	al_env_push
	addq	$48, %rsp
	jmp	.Lrs_n
.Lrs_a:
	movq	16(%r14), %rsi
	call	surf_rev_expr
	movl	%eax, %r15d
	movq	8(%r14), %rdi
	call	surf_env_find
	testq	%rax, %rax
	je	.Lrs_n
	movl	$12, 8(%rax)
	movslq	%r15d, %rcx
	movq	%rcx, 16(%rax)
	jmp	.Lrs_n
.Lrs_r:
	movq	16(%r14), %rsi
	call	surf_rev_expr
	movl	%eax, %r15d
	jmp	.Lrs_ret
.Lrs_if:
	movq	24(%r14), %rsi
	call	surf_rev_expr
	xorpd	%xmm2, %xmm2
	ucomisd	%xmm2, %xmm0
	je	.Lrs_el
	movl	40(%r14), %edx
	movq	32(%r14), %rsi
	call	surf_rev_stmts
	movl	%eax, %r15d
	jmp	.Lrs_n
.Lrs_el:
	movl	56(%r14), %edx
	movq	48(%r14), %rsi
	testq	%rsi, %rsi
	je	.Lrs_n
	call	surf_rev_stmts
	movl	%eax, %r15d
	jmp	.Lrs_n
.Lrs_w:
	/* while (kind 5): record tape ops on taken iterations */
.Lrs_w_top:
	movq	24(%r14), %rsi
	call	surf_rev_expr
	xorpd	%xmm2, %xmm2
	ucomisd	%xmm2, %xmm0
	je	.Lrs_n
	movl	72(%r14), %edx
	movq	64(%r14), %rsi
	call	surf_rev_stmts
	movl	%eax, %r15d
	jmp	.Lrs_w_top
.Lrs_n:
	addl	$1, %r13d
	jmp	.Lrs
.Lrs_ret:
	movl	%r15d, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_rev_stmts, .-surf_rev_stmts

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
	.string	"line %d: closure param"
.Lsurf_rec:
	.string	"line %d: record field"
.Lsurf_post:
	.string	"line %d: postfix"
.Lsurf_field:
	.string	"no field %s"
.Lsurf_call:
	.string	"not callable"
.Lsurf_fg:
	.string	"%g\n"
.Lsurf_g:
	.string	"%g"
.Lsurf_lld:
	.string	"%lld"
	.align 8
.Lsurf_ten:
	.double 10.0
.Lsurf_tenth:
	.double 0.1
.Lsurf_pat:
	.string	"line %d: record pattern"
.Lsurf_plit:
	.string	"#%lld"
.Lsurf_ctor:
	.string	"line %d: constructor pattern"
.Lsurf_try:
	.string	"eval: try"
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
.Lsurf_json:
	.string	"Json"
.Lsurf_null:
	.string	"null"
.Lsurf_grad:
	.string	"grad"
.Lsurf_jvp:
	.string	"jvp"
.Lsurf_grad_rev:
	.string	"grad_rev"
.Lsurf_vjp:
	.string	"vjp"
.Lsurf_lsum:
	.string	"list_sum"
.Lsurf_get:
	.string	"get"
.Lsurf_wfmt:
	.string	"%s|%g|%s|%s|%lld"
	.align 8
.Lsurf_one:
	.double 1.0

	.bss
	.globl	surf_fmt_compact
	.align 4
surf_fmt_compact:
	.long	0
	.align 32
rev_tape:
	.zero	131072
	.align 4
rev_tape_n:
	.long	0
rev_input_idx:
	.long	0

	.text
	.globl	surf_fmt
	.type	surf_fmt, @function
surf_fmt:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	cur_mod(%rip), %rsi
	cmpl	$0, surf_fmt_compact(%rip)
	jne	.Lfm_mod_cuse
	leaq	.Lfm_mod(%rip), %rdi
	jmp	.Lfm_mod_go
.Lfm_mod_cuse:
	leaq	.Lfm_mod_c(%rip), %rdi
.Lfm_mod_go:
	xorl	%eax, %eax
	call	al_printf
	xorl	%r12d, %r12d
.Lfm_r:
	cmpl	nrecs(%rip), %r12d
	jge	.Lfm_e0
	movq	recs(%rip), %rax
	movslq	%r12d, %rcx
	salq	$5, %rcx
	addq	%rcx, %rax
	movq	%rax, %r13
	movq	(%r13), %rsi
	cmpl	$0, surf_fmt_compact(%rip)
	jne	.Lfm_rec_cuse
	leaq	.Lfm_rec(%rip), %rdi
	jmp	.Lfm_rec_go
.Lfm_rec_cuse:
	leaq	.Lfm_rec_c(%rip), %rdi
.Lfm_rec_go:
	xorl	%eax, %eax
	call	al_printf
	xorl	%r14d, %r14d
.Lfm_rf:
	cmpl	24(%r13), %r14d
	jge	.Lfm_re
	testl	%r14d, %r14d
	je	.Lfm_rfn
	movl	$32, %edi
	call	al_putchar
.Lfm_rfn:
	movq	8(%r13), %rax
	movslq	%r14d, %rcx
	movq	(%rax,%rcx,8), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movl	$58, %edi
	call	al_putchar
	movq	16(%r13), %rax
	movslq	%r14d, %rcx
	movl	(%rax,%rcx,4), %edi
	call	surf_fmt_ty
	addl	$1, %r14d
	jmp	.Lfm_rf
.Lfm_re:
	leaq	.Lfm_rb(%rip), %rdi
	call	al_puts
	addl	$1, %r12d
	jmp	.Lfm_r
.Lfm_e0:
	xorl	%r12d, %r12d
.Lfm_e:
	cmpl	nenums(%rip), %r12d
	jge	.Lfm_f0
	movq	enums(%rip), %rax
	movslq	%r12d, %rcx
	imulq	$24, %rcx, %rcx
	addq	%rcx, %rax
	movq	%rax, %r13
	movq	(%r13), %rsi
	cmpl	$0, surf_fmt_compact(%rip)
	jne	.Lfm_en_cuse
	leaq	.Lfm_en(%rip), %rdi
	jmp	.Lfm_en_go
.Lfm_en_cuse:
	leaq	.Lfm_en_c(%rip), %rdi
.Lfm_en_go:
	xorl	%eax, %eax
	call	al_printf
	xorl	%r14d, %r14d
.Lfm_ev:
	cmpl	16(%r13), %r14d
	jge	.Lfm_ee
	testl	%r14d, %r14d
	je	.Lfm_evn
	movl	$32, %edi
	call	al_putchar
.Lfm_evn:
	movq	8(%r13), %rax
	movslq	%r14d, %rcx
	movq	(%rax,%rcx,8), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	addl	$1, %r14d
	jmp	.Lfm_ev
.Lfm_ee:
	leaq	.Lfm_rb(%rip), %rdi
	call	al_puts
	addl	$1, %r12d
	jmp	.Lfm_e
.Lfm_f0:
	xorl	%r12d, %r12d
.Lfm_f:
	cmpl	nfns(%rip), %r12d
	jge	.Lfm_done
	movq	fns(%rip), %r13
	movslq	%r12d, %rax
	imulq	$96, %rax, %rax
	addq	%rax, %r13
	cmpb	$0, 16(%r13)
	je	.Lfm_fn
	leaq	.Lfm_pub(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
.Lfm_fn:
	movq	8(%r13), %rsi
	cmpl	$0, surf_fmt_compact(%rip)
	jne	.Lfm_fnm_cuse
	leaq	.Lfm_fnm(%rip), %rdi
	jmp	.Lfm_fnm_go
.Lfm_fnm_cuse:
	leaq	.Lfm_fnm_c(%rip), %rdi
.Lfm_fnm_go:
	xorl	%eax, %eax
	call	al_printf
	movl	$40, %edi
	call	al_putchar
	xorl	%r14d, %r14d
.Lfm_fp:
	cmpl	32(%r13), %r14d
	jge	.Lfm_fpe
	testl	%r14d, %r14d
	je	.Lfm_fpn
	movl	$44, %edi
	call	al_putchar
.Lfm_fpn:
	movq	24(%r13), %rax
	movslq	%r14d, %rcx
	salq	$4, %rcx
	movq	(%rax,%rcx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movl	$58, %edi
	call	al_putchar
	movq	24(%r13), %rax
	movslq	%r14d, %rcx
	salq	$4, %rcx
	movl	8(%rax,%rcx), %edi
	call	surf_fmt_ty
	addl	$1, %r14d
	jmp	.Lfm_fp
.Lfm_fpe:
	movl	$41, %edi
	call	al_putchar
	movl	$62, %edi
	call	al_putchar
	movl	36(%r13), %edi
	call	surf_fmt_ty
	cmpl	$0, 40(%r13)
	je	.Lfm_ct
	leaq	.Lfm_io(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
.Lfm_ct:
	cmpq	$0, 48(%r13)
	je	.Lfm_post
	leaq	.Lfm_pre(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movq	48(%r13), %rdi
	call	surf_fmt_expr
	movl	$125, %edi
	call	al_putchar
.Lfm_post:
	cmpq	$0, 56(%r13)
	je	.Lfm_fuel
	leaq	.Lfm_pst(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movq	56(%r13), %rdi
	call	surf_fmt_expr
	movl	$125, %edi
	call	al_putchar
.Lfm_fuel:
	cmpl	$0, 64(%r13)
	je	.Lfm_body
	cmpl	$1000000, 64(%r13)
	je	.Lfm_body
	leaq	.Lfm_fu(%rip), %rdi
	movl	64(%r13), %esi
	xorl	%eax, %eax
	call	al_printf
.Lfm_body:
	leaq	.Lfm_ob(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movq	80(%r13), %rdi
	movl	88(%r13), %esi
	call	surf_fmt_stmts
	leaq	.Lfm_cb(%rip), %rdi
	call	al_puts
	addl	$1, %r12d
	jmp	.Lfm_f
.Lfm_done:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_fmt, .-surf_fmt

	.type	surf_fmt_ty, @function
surf_fmt_ty:
	cmpl	$0, %edi
	je	.Lty_u
	cmpl	$1, %edi
	je	.Lty_i
	cmpl	$2, %edi
	je	.Lty_s
	cmpl	$3, %edi
	je	.Lty_b
	cmpl	$4, %edi
	je	.Lty_f
	cmpl	$5, %edi
	je	.Lty_l
	leaq	.Lty_t(%rip), %rdi
	jmp	.Lty_p
.Lty_u:
	leaq	.Lty_us(%rip), %rdi
	jmp	.Lty_p
.Lty_i:
	leaq	.Lty_is(%rip), %rdi
	jmp	.Lty_p
.Lty_s:
	leaq	.Lty_ss(%rip), %rdi
	jmp	.Lty_p
.Lty_b:
	leaq	.Lty_bs(%rip), %rdi
	jmp	.Lty_p
.Lty_f:
	leaq	.Lty_fs(%rip), %rdi
	jmp	.Lty_p
.Lty_l:
	leaq	.Lty_ls(%rip), %rdi
.Lty_p:
	xorl	%eax, %eax
	jmp	printf@PLT
	.size	surf_fmt_ty, .-surf_fmt_ty

	.type	surf_fmt_stmts, @function
surf_fmt_stmts:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	movl	%esi, %r13d
	xorl	%ebx, %ebx
.Lfs:
	cmpl	%r13d, %ebx
	jge	.Lfs_d
	testl	%ebx, %ebx
	je	.Lfs_one
	movl	$10, %edi
	call	al_putchar
.Lfs_one:
	movslq	%ebx, %rax
	salq	$7, %rax
	leaq	(%r12,%rax), %rdi
	call	surf_fmt_stmt
	addl	$1, %ebx
	jmp	.Lfs
.Lfs_d:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	surf_fmt_stmts, .-surf_fmt_stmts

	.type	surf_fmt_stmt, @function
surf_fmt_stmt:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	.Lst_bind
	cmpl	$2, %eax
	je	.Lst_as
	cmpl	$3, %eax
	je	.Lst_ret
	cmpl	$4, %eax
	je	.Lst_if
	cmpl	$5, %eax
	je	.Lst_wh
	cmpl	$6, %eax
	je	.Lst_mt
	cmpl	$7, %eax
	je	.Lst_for
	movq	16(%rbx), %rdi
	call	surf_fmt_expr
	popq	%rbx
	ret
.Lst_bind:
	movq	8(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	leaq	.Lfm_bind(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movq	16(%rbx), %rdi
	call	surf_fmt_expr
	popq	%rbx
	ret
.Lst_as:
	movq	8(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movl	$61, %edi
	call	al_putchar
	movq	16(%rbx), %rdi
	call	surf_fmt_expr
	popq	%rbx
	ret
.Lst_ret:
	movl	$94, %edi
	call	al_putchar
	movq	16(%rbx), %rdi
	call	surf_fmt_expr
	popq	%rbx
	ret
.Lst_if:
	movl	$63, %edi
	call	al_putchar
	movq	24(%rbx), %rdi
	call	surf_fmt_expr
	movl	$123, %edi
	call	al_putchar
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	surf_fmt_stmts
	leaq	.Lfm_else(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	.Lst_if0
	call	surf_fmt_stmts
.Lst_if0:
	movl	$125, %edi
	call	al_putchar
	popq	%rbx
	ret
.Lst_wh:
	movl	$64, %edi
	call	al_putchar
	movq	24(%rbx), %rdi
	call	surf_fmt_expr
	movl	$123, %edi
	call	al_putchar
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	surf_fmt_stmts
	movl	$125, %edi
	call	al_putchar
	popq	%rbx
	ret
.Lst_for:
	movl	$37, %edi
	call	al_putchar
	movq	112(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movl	$126, %edi
	call	al_putchar
	movq	120(%rbx), %rdi
	call	surf_fmt_expr
	movl	$123, %edi
	call	al_putchar
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	surf_fmt_stmts
	movl	$125, %edi
	call	al_putchar
	popq	%rbx
	ret
.Lst_mt:
	movl	$35, %edi
	call	al_putchar
	movq	24(%rbx), %rdi
	call	surf_fmt_expr
	movl	$123, %edi
	call	al_putchar
	pushq	%r12
	subq	$8, %rsp
	xorl	%r12d, %r12d
.Lfmt_arm:
	cmpl	104(%rbx), %r12d
	jge	.Lfmt_arme
	testl	%r12d, %r12d
	je	.Lfmt_armn
	movl	$32, %edi
	call	al_putchar
.Lfmt_armn:
	movq	80(%rbx), %rax
	movslq	%r12d, %rdx
	movq	(%rax,%rdx,8), %rdi
	call	surf_fmt_pat
	movl	$62, %edi
	call	al_putchar
	movq	88(%rbx), %rax
	movslq	%r12d, %rdx
	movq	(%rax,%rdx,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%rdx,4), %esi
	call	surf_fmt_stmts
	addl	$1, %r12d
	jmp	.Lfmt_arm
.Lfmt_arme:
	addq	$8, %rsp
	popq	%r12
	movl	$125, %edi
	call	al_putchar
	popq	%rbx
	ret
	.size	surf_fmt_stmt, .-surf_fmt_stmt

	.type	surf_fmt_pat, @function
surf_fmt_pat:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$14, %eax
	je	.Lpt_rec
	cmpl	$15, %eax
	je	.Lpt_ct
	movq	16(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
.Lpt_rec:
	movq	16(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movl	$123, %edi
	call	al_putchar
	xorl	%r12d, %r12d
.Lpt_rf:
	cmpl	40(%rbx), %r12d
	jge	.Lpt_re
	testl	%r12d, %r12d
	je	.Lpt_rn
	movl	$44, %edi
	call	al_putchar
.Lpt_rn:
	movq	24(%rbx), %rax
	movslq	%r12d, %rcx
	movq	(%rax,%rcx,8), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movl	$58, %edi
	call	al_putchar
	movq	32(%rbx), %rax
	movslq	%r12d, %rcx
	movq	(%rax,%rcx,8), %rsi
	cmpb	$35, (%rsi)
	jne	.Lpt_bind
	addq	$1, %rsi
.Lpt_bind:
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	addl	$1, %r12d
	jmp	.Lpt_rf
.Lpt_re:
	movl	$125, %edi
	call	al_putchar
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
.Lpt_ct:
	movq	16(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	cmpl	$0, 40(%rbx)
	je	.Lpt_cd
	movl	$40, %edi
	call	al_putchar
	xorl	%r12d, %r12d
.Lpt_ca:
	cmpl	40(%rbx), %r12d
	jge	.Lpt_cc
	testl	%r12d, %r12d
	je	.Lpt_cn
	movl	$44, %edi
	call	al_putchar
.Lpt_cn:
	movq	24(%rbx), %rax
	movslq	%r12d, %rcx
	movq	(%rax,%rcx,8), %rdi
	call	surf_fmt_pat
	addl	$1, %r12d
	jmp	.Lpt_ca
.Lpt_cc:
	movl	$41, %edi
	call	al_putchar
.Lpt_cd:
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	surf_fmt_pat, .-surf_fmt_pat

	.type	surf_fmt_expr, @function
surf_fmt_expr:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	je	.Lfx_z
	movl	(%rbx), %eax
	cmpl	$0, %eax
	je	.Lfx_i
	cmpl	$1, %eax
	je	.Lfx_s
	cmpl	$2, %eax
	je	.Lfx_id
	cmpl	$3, %eax
	je	.Lfx_call
	cmpl	$4, %eax
	je	.Lfx_bin
	cmpl	$5, %eax
	je	.Lfx_bin
	cmpl	$7, %eax
	je	.Lfx_list
	cmpl	$8, %eax
	je	.Lfx_bool
	cmpl	$9, %eax
	je	.Lfx_fl
	cmpl	$10, %eax
	je	.Lfx_rec
	cmpl	$11, %eax
	je	.Lfx_fld
	cmpl	$12, %eax
	je	.Lfx_cl
	cmpl	$13, %eax
	je	.Lfx_ap
	cmpl	$15, %eax
	je	.Lfx_try
.Lfx_z:
	movl	$48, %edi
	call	al_putchar
	jmp	.Lfx_d
.Lfx_i:
	leaq	.Lfm_lld(%rip), %rdi
	movq	8(%rbx), %rsi
	xorl	%eax, %eax
	call	al_printf
	jmp	.Lfx_d
.Lfx_s:
	movl	$34, %edi
	call	al_putchar
	movq	16(%rbx), %r12
.Lfx_sc:
	movzbl	(%r12), %edi
	testl	%edi, %edi
	je	.Lfx_se
	cmpl	$34, %edi
	je	.Lfx_sq
	cmpl	$92, %edi
	je	.Lfx_sq
	call	al_putchar
	addq	$1, %r12
	jmp	.Lfx_sc
.Lfx_sq:
	pushq	%rdi
	movl	$92, %edi
	call	al_putchar
	popq	%rdi
	call	al_putchar
	addq	$1, %r12
	jmp	.Lfx_sc
.Lfx_se:
	movl	$34, %edi
	call	al_putchar
	jmp	.Lfx_d
.Lfx_id:
	movq	16(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	jmp	.Lfx_d
.Lfx_call:
	movq	24(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movl	$40, %edi
	call	al_putchar
	xorl	%r12d, %r12d
.Lfx_ca:
	cmpl	40(%rbx), %r12d
	jge	.Lfx_cc
	testl	%r12d, %r12d
	je	.Lfx_cn
	movl	$44, %edi
	call	al_putchar
.Lfx_cn:
	movq	32(%rbx), %rax
	movslq	%r12d, %rcx
	movq	(%rax,%rcx,8), %rdi
	call	surf_fmt_expr
	addl	$1, %r12d
	jmp	.Lfx_ca
.Lfx_cc:
	movl	$41, %edi
	call	al_putchar
	jmp	.Lfx_d
.Lfx_bin:
	movl	$40, %edi
	call	al_putchar
	movq	48(%rbx), %rdi
	call	surf_fmt_expr
	movzbl	64(%rbx), %edi
	cmpl	$61, %edi
	je	.Lfxb_eq
	cmpl	$33, %edi
	je	.Lfxb_ne
	cmpl	$71, %edi
	je	.Lfxb_ge
	cmpl	$76, %edi
	je	.Lfxb_le
	call	al_putchar
	jmp	.Lfxb_rhs
.Lfxb_eq:
	leaq	.Lfm_eq(%rip), %rdi
	jmp	.Lfxb_ops
.Lfxb_ne:
	leaq	.Lfm_ne(%rip), %rdi
	jmp	.Lfxb_ops
.Lfxb_ge:
	leaq	.Lfm_ge(%rip), %rdi
	jmp	.Lfxb_ops
.Lfxb_le:
	leaq	.Lfm_le(%rip), %rdi
.Lfxb_ops:
	xorl	%eax, %eax
	call	al_printf
.Lfxb_rhs:
	movq	56(%rbx), %rdi
	call	surf_fmt_expr
	movl	$41, %edi
	call	al_putchar
	jmp	.Lfx_d
.Lfx_list:
	movl	$91, %edi
	call	al_putchar
	xorl	%r12d, %r12d
.Lfx_la:
	cmpl	80(%rbx), %r12d
	jge	.Lfx_le
	testl	%r12d, %r12d
	je	.Lfx_ln
	movl	$44, %edi
	call	al_putchar
.Lfx_ln:
	movq	72(%rbx), %rax
	movslq	%r12d, %rcx
	movq	(%rax,%rcx,8), %rdi
	call	surf_fmt_expr
	addl	$1, %r12d
	jmp	.Lfx_la
.Lfx_le:
	movl	$93, %edi
	call	al_putchar
	jmp	.Lfx_d
.Lfx_bool:
	cmpq	$0, 8(%rbx)
	je	.Lfx_bf
	leaq	.Lfm_true(%rip), %rdi
	jmp	.Lfx_bp
.Lfx_bf:
	leaq	.Lfm_false(%rip), %rdi
.Lfx_bp:
	xorl	%eax, %eax
	call	al_printf
	jmp	.Lfx_d
.Lfx_fl:
	movsd	8(%rbx), %xmm0
	leaq	.Lfm_g(%rip), %rdi
	movl	$1, %eax
	call	al_printf
	jmp	.Lfx_d
.Lfx_rec:
	movq	16(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movl	$123, %edi
	call	al_putchar
	xorl	%r12d, %r12d
.Lfx_ra:
	cmpl	40(%rbx), %r12d
	jge	.Lfx_re
	testl	%r12d, %r12d
	je	.Lfx_rn
	movl	$44, %edi
	call	al_putchar
.Lfx_rn:
	movq	24(%rbx), %rax
	movslq	%r12d, %rcx
	movq	(%rax,%rcx,8), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	movl	$58, %edi
	call	al_putchar
	movq	32(%rbx), %rax
	movslq	%r12d, %rcx
	movq	(%rax,%rcx,8), %rdi
	call	surf_fmt_expr
	addl	$1, %r12d
	jmp	.Lfx_ra
.Lfx_re:
	movl	$125, %edi
	call	al_putchar
	jmp	.Lfx_d
.Lfx_fld:
	movq	48(%rbx), %rdi
	call	surf_fmt_expr
	movl	$46, %edi
	call	al_putchar
	movq	16(%rbx), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	jmp	.Lfx_d
.Lfx_cl:
	movl	$124, %edi
	call	al_putchar
	xorl	%r12d, %r12d
.Lfx_cp:
	cmpl	8(%rbx), %r12d
	jge	.Lfx_cpe
	testl	%r12d, %r12d
	je	.Lfx_cpn
	movl	$44, %edi
	call	al_putchar
.Lfx_cpn:
	movq	16(%rbx), %rax
	movslq	%r12d, %rcx
	movq	(%rax,%rcx,8), %rsi
	leaq	.Lfm_s(%rip), %rdi
	xorl	%eax, %eax
	call	al_printf
	addl	$1, %r12d
	jmp	.Lfx_cp
.Lfx_cpe:
	movl	$124, %edi
	call	al_putchar
	cmpq	$0, 48(%rbx)
	je	.Lfx_cb
	movl	$40, %edi
	call	al_putchar
	movq	48(%rbx), %rdi
	call	surf_fmt_expr
	movl	$41, %edi
	call	al_putchar
	jmp	.Lfx_d
.Lfx_cb:
	movl	$123, %edi
	call	al_putchar
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	surf_fmt_stmts
	movl	$125, %edi
	call	al_putchar
	jmp	.Lfx_d
.Lfx_ap:
	movq	48(%rbx), %rdi
	cmpl	$12, (%rdi)
	jne	.Lfx_ap0
	pushq	%rdi
	movl	$40, %edi
	call	al_putchar
	popq	%rdi
	call	surf_fmt_expr
	movl	$41, %edi
	call	al_putchar
	jmp	.Lfx_ap1
.Lfx_ap0:
	call	surf_fmt_expr
.Lfx_ap1:
	movl	$40, %edi
	call	al_putchar
	xorl	%r12d, %r12d
.Lfx_aa:
	cmpl	40(%rbx), %r12d
	jge	.Lfx_ae
	testl	%r12d, %r12d
	je	.Lfx_an
	movl	$44, %edi
	call	al_putchar
.Lfx_an:
	movq	32(%rbx), %rax
	movslq	%r12d, %rcx
	movq	(%rax,%rcx,8), %rdi
	call	surf_fmt_expr
	addl	$1, %r12d
	jmp	.Lfx_aa
.Lfx_ae:
	movl	$41, %edi
	call	al_putchar
	jmp	.Lfx_d
.Lfx_try:
	movq	48(%rbx), %rdi
	call	surf_fmt_expr
	movl	$63, %edi
	call	al_putchar
.Lfx_d:
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	surf_fmt_expr, .-surf_fmt_expr

	.section	.rodata
.Lfm_mod: .string "m %s\n"
.Lfm_mod_c: .string "m/%s\n"
.Lfm_rec: .string "r %s{"
.Lfm_rec_c: .string "r/%s{"
.Lfm_en: .string "e %s{"
.Lfm_en_c: .string "e/%s{"
.Lfm_rb: .string "}"
.Lfm_pub: .string "."
.Lfm_fnm: .string "f %s"
.Lfm_fnm_c: .string "f/%s"
.Lfm_s: .string "%s"
.Lfm_io: .string "/io"
.Lfm_pre: .string "@pre{"
.Lfm_pst: .string "@post{"
.Lfm_fu: .string "@fuel{%d}"
.Lfm_ob: .string "{"
.Lfm_cb: .string "}"
.Lfm_bind: .string ":="
.Lfm_else: .string "}:{"
.Lfm_lld: .string "%lld"
.Lfm_g: .string "%g"
.Lfm_true: .string "true"
.Lfm_false: .string "false"
.Lfm_eq: .string "=="
.Lfm_ne: .string "!="
.Lfm_ge: .string ">="
.Lfm_le: .string "<="
.Lty_us: .string "U"
.Lty_is: .string "I"
.Lty_ss: .string "S"
.Lty_bs: .string "B"
.Lty_fs: .string "F"
.Lty_ls: .string "L"
.Lty_t: .string "T"
