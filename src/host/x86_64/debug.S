/* debug.S — source positions, error context, backtraces and `lyn debug` (#559).
 *
 * Every statement keeps its position in the 4 bytes after its kind:
 *   (index into loaded[] << 20) | line        0 = unknown
 * Pointers in fn_call / eval_stmts keep one entry per depth, so an error can name
 * the statement of every active call.
 */
	.section	.note.GNU-stack,"",@progbits
	.text

/* parse_one_stmt with the line of its first token stored in the statement */
	.globl	parse_stmt_at
	.type	parse_stmt_at, @function
parse_stmt_at:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movslq	tp(%rip), %rax
	salq	$5, %rax
	addq	toks(%rip), %rax
	movl	24(%rax), %r12d
	movq	%rbx, %rdi
	call	df_is				/* defer ..: defer.S */
	testl	%eax, %eax
	jne	1f
	movq	%rbx, %rdi
	call	parse_one_stmt
1:
	call	dbg_file_ix
	sall	$20, %eax
	andl	$0xfffff, %r12d
	orl	%r12d, %eax
	movl	%eax, 4(%rbx)
	movq	%rbx, %rdi
	call	df_after
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	parse_stmt_at, .-parse_stmt_at

/* → eax = index in loaded[] of the file being parsed (cached by path pointer) */
	.type	dbg_file_ix, @function
dbg_file_ix:
	movq	cur_src_path(%rip), %rdi
	movl	dbg_ix(%rip), %eax
	cmpq	dbg_ix_path(%rip), %rdi
	je	9f
	pushq	%rbx
	movq	%rdi, dbg_ix_path(%rip)
	xorl	%ebx, %ebx
1:	cmpl	nloaded(%rip), %ebx
	jge	2f
	movq	loaded(%rip), %rax
	movq	(%rax,%rbx,8), %rsi
	movq	dbg_ix_path(%rip), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	3f
	incl	%ebx
	jmp	1b
2:	xorl	%ebx, %ebx
3:	movl	%ebx, dbg_ix(%rip)
	movl	%ebx, %eax
	popq	%rbx
9:	ret
	.size	dbg_file_ix, .-dbg_file_ix

/* The line of what another function made and was written here (recs.S) is 0x7d000000 and which: r_site has its line there, and that of the call.
 * The register l gets the first one, as a function that only leaves its line does; t is lost */
	.macro	MARK l, q, t
	movl	\l, d_mark(%rip)
	andl	$0x7ffff800, d_mark(%rip)
	cmpl	$0x7d000000, d_mark(%rip)
	jne	71f
	andl	$0x7ff, \l
	leaq	r_site(%rip), \t
	movl	(\t,\q,8), \l
	orl	$0x80000000, \l
71:
	.endm
/* edi = packed position → rax = path, edx = line */
	.globl	dbg_unpack
	.type	dbg_unpack, @function
dbg_unpack:
	MARK	%edi, %rdi, %rax
	movl	%edi, %edx
	andl	$0xfffff, %edx
	shrl	$20, %edi
	andl	$0x7ff, %edi
	leaq	d_q(%rip), %rax
	cmpl	nloaded(%rip), %edi
	jge	1f
	movq	loaded(%rip), %rax
	movq	(%rax,%rdi,8), %rax
1:	ret
	.size	dbg_unpack, .-dbg_unpack

/* functions that were written where they are called (opt.S) leave one mark for all of their lines, 0xfe000000 and where they are in the
 * code: how many above it, and then each: here they become lines. Only rax rcx rdx rsi r8 r9 are lost */
	.globl	run_rows
	.type	run_rows, @function
run_rows:
	movslq	call_depth(%rip), %rcx
	movl	$4095, %eax
	cmpq	%rax, %rcx
	cmovg	%rax, %rcx
	leaq	run_loc_arr(%rip), %rdx
1:	testq	%rcx, %rcx
	jle	9f
	movl	(%rdx,%rcx,4), %eax
	cmpl	$0xfe000000, %eax
	jae	2f
	decq	%rcx
	jmp	1b
2:	andl	$0x1ffffff, %eax
	leaq	0x60000000(%rax), %rsi		/* JB of jit.S */
	movslq	(%rsi), %r8
	subq	%r8, %rcx
	jle	9f
	leaq	(%rdx,%rcx,4), %r9
3:	addq	$4, %rsi
	movl	(%rsi), %eax
	movl	%eax, (%r9)
	addq	$4, %r9
	decq	%r8
	jns	3b
	decq	%rcx
	jmp	1b
9:	ret

/* the same, for who is going to say it and end: and what was written in another one takes a place of its own */
	.globl	run_marks
	.type	run_marks, @function
run_marks:
	call	run_rows
	pushq	%rdi
	leaq	run_loc_arr(%rip), %rdx
	leaq	run_fn_arr(%rip), %rdi
	xorl	%ecx, %ecx
1:	incl	%ecx
	movslq	call_depth(%rip), %r8
	cmpl	$4094, %r8d
	jg	9f
	cmpl	%r8d, %ecx
	jg	9f
	movl	(%rdx,%rcx,4), %eax
	movl	%eax, %r9d
	andl	$0x7ffff800, %r9d
	cmpl	$0x7d000000, %r9d
	jne	1b
	incl	call_depth(%rip)
2:	movl	(%rdx,%r8,4), %r9d
	movl	%r9d, 4(%rdx,%r8,4)
	movq	(%rdi,%r8,8), %r9
	movq	%r9, 8(%rdi,%r8,8)
	decq	%r8
	cmpq	%rcx, %r8
	jge	2b
	leaq	r_site(%rip), %rsi
	movl	%eax, %r9d
	andl	$0x7ff, %r9d
	leaq	(%rsi,%r9,8), %rsi
	andl	$0x80000000, %eax
	orl	4(%rsi), %eax
	movl	%eax, (%rdx,%rcx,4)
	movl	(%rsi), %eax
	orl	$0x80000000, %eax
	movl	%eax, 4(%rdx,%rcx,4)
	decl	%ecx				/* the line of the call may be one of those too */
	jmp	1b
9:	popq	%rdi
	ret
	.size	run_marks, .-run_marks

/* rdi how deep > rax the function that runs there. A fast one (jit.S) only leaves its line, with the highest bit set: it is the last
 * function of that file that begins before it */
	.globl	run_fn_at
	.type	run_fn_at, @function
run_fn_at:
	call	run_rows
	leaq	run_loc_arr(%rip), %rax
	movl	(%rax,%rdi,4), %ecx
	MARK	%ecx, %rcx, %rax
	testl	%ecx, %ecx
	js	1f
	leaq	run_fn_arr(%rip), %rax
	movq	(%rax,%rdi,8), %rax
	ret
1:	andl	$0x7fffffff, %ecx
	movl	%ecx, %r8d
	andl	$0x7ff00000, %r8d		/* no line of another file */
	movq	fns(%rip), %rdx
	movslq	nfns(%rip), %rsi
	xorl	%eax, %eax
2:	decq	%rsi
	js	4f
	cmpl	$0, 88(%rdx)
	jle	3f
	movq	80(%rdx), %r9
	movl	4(%r9), %r9d
	cmpl	%ecx, %r9d
	ja	3f
	cmpl	%r8d, %r9d
	jb	3f
	movl	%r9d, %r8d
	movq	%rdx, %rax
3:	addq	$96, %rdx
	jmp	2b
4:	ret
	.size	run_fn_at, .-run_fn_at

/* called by die after the message: " at file:line", then the active calls */
	.globl	dbg_die_ctx
	.type	dbg_die_ctx, @function
dbg_die_ctx:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	cmpq	$0, chk_fn(%rip)
	je	.Ldc_run
	movl	chk_loc(%rip), %edi
	call	.Ldc_at
	jmp	.Ldc_out
.Ldc_run:
	call	run_marks
	movslq	call_depth(%rip), %rbx
	testq	%rbx, %rbx
	jle	.Ldc_parse
	movl	$16, %r12d
	cmpq	$4095, %rbx			/* deeper than the lines that are kept: from the last one that has it (#1132) */
	jbe	1f
	movl	$4096, %ebx
	jmp	.Ldc_bt
1:	leaq	run_loc_arr(%rip), %rax
	movl	(%rax,%rbx,4), %edi
	call	.Ldc_at
.Ldc_bt:
	decq	%rbx
	jle	.Ldc_out
	cmpq	$0, dbg_catch(%rip)		/* up to what p asks */
	je	1f
	cmpl	dbg_catchd(%rip), %ebx
	jle	.Ldc_out
1:
	decl	%r12d
	js	.Ldc_more
	movq	%rbx, %rdi
	leaq	d_from(%rip), %rsi
	leaq	stderr(%rip), %rax
	movq	(%rax), %rdx
	call	dbg_frame
	jmp	.Ldc_bt
.Ldc_more:
	leaq	stderr(%rip), %rax
	movq	(%rax), %rdi
	leaq	d_more(%rip), %rsi
	movl	%ebx, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Ldc_out
.Ldc_parse:
	movq	cur_src_path(%rip), %rdx
	testq	%rdx, %rdx
	je	.Ldc_out
	leaq	stderr(%rip), %rax
	movq	(%rax), %rdi
	leaq	d_infile(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Ldc_out:
	call	sk_where
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
.Ldc_at:
	testl	%edi, %edi
	je	1f
	subq	$8, %rsp
	call	dbg_unpack
	movl	%edx, %ecx
	movq	%rax, %rdx
	leaq	stderr(%rip), %rax
	movq	(%rax), %rdi
	leaq	d_at(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$8, %rsp
1:	ret
	.size	dbg_die_ctx, .-dbg_die_ctx

/* A crash in the evaluator or a kit: name the Lyn statement, then die by the signal */
	.type	dbg_crash, @function
dbg_crash:
	movq	160(%rdx), %rax			/* where its stack was: too deep is an error of the program, wherever it was (#1132) */
	cmpq	stack_low(%rip), %rax
	jae	2f
	movq	80(%rdx), %rax			/* r13 of fast code is its line */
	leaq	run_loc_arr(%rip), %rcx
	subq	%rcx, %rax
	shrq	$2, %rax
	cmpq	$4095, %rax
	ja	nat_deep
	movl	%eax, call_depth(%rip)
	jmp	nat_deep
2:	pushq	%rbx
	movl	%edi, %ebx
	xorl	%edi, %edi
	call	fflush@PLT
	leaq	stderr(%rip), %rax
	movq	(%rax), %rdi
	leaq	d_crash(%rip), %rsi
	movl	%ebx, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	cmpq	$0, chk_fn(%rip)		/* in which function, as the errors say it */
	jne	1f
	call	run_marks
	movslq	call_depth(%rip), %rdi
	leaq	-1(%rdi), %rax
	cmpq	$4095, %rax
	jae	1f
	call	run_fn_at
	testq	%rax, %rax
	je	1f
	leaq	d_in(%rip), %rsi
	movq	(%rax), %rdx
	movq	8(%rax), %rcx
	leaq	stderr(%rip), %rax
	movq	(%rax), %rdi
	xorl	%eax, %eax
	call	fprintf@PLT
1:	call	dbg_die_ctx
	leaq	stderr(%rip), %rax
	movq	(%rax), %rsi
	movl	$10, %edi
	call	fputc@PLT
	/* No core file, on purpose. The places that we keep for memory are more than 8 GB, nearly all of them empty: where cores go through a pipe, the
	 * process does not end until somebody has read all of that, and it looks as if it hung. What a core would say, lyn debug says better */
	movl	$4, %edi			/* PR_SET_DUMPABLE */
	xorl	%esi, %esi
	call	prctl@PLT
	popq	%rbx
	ret					/* SA_RESETHAND: the fault repeats and kills */
	.size	dbg_crash, .-dbg_crash

	.type	dbg_boot, @function
dbg_boot:
	pushq	%rbx
	subq	$160, %rsp
	leaq	dbg_stack(%rip), %rax
	movq	%rax, (%rsp)
	movq	$0, 8(%rsp)
	movq	$65536, 16(%rsp)
	movq	%rsp, %rdi
	xorl	%esi, %esi
	call	sigaltstack@PLT
	movq	%rsp, %rdi
	xorl	%eax, %eax
	movl	$19, %ecx
	rep stosq
	leaq	dbg_crash(%rip), %rax
	movq	%rax, (%rsp)
	movl	$0x88000000, 136(%rsp)		/* ONSTACK | RESETHAND */
	leaq	d_sigs(%rip), %rbx
1:	movzbl	(%rbx), %edi
	testl	%edi, %edi
	je	2f
	movq	%rsp, %rsi
	xorl	%edx, %edx
	call	sigaction@PLT
	incq	%rbx
	jmp	1b
2:	addq	$160, %rsp
	popq	%rbx
	ret
	.size	dbg_boot, .-dbg_boot
	.section	.init_array,"aw"
	.align	8
	.quad	dbg_boot
	.text

/* rdi=depth rsi=fmt(mod,fn,path,line) rdx=FILE* */
	.type	dbg_frame, @function
	.globl	dbg_frame
dbg_frame:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	leaq	run_loc_arr(%rip), %rax
	movl	(%rax,%rbx,4), %edi
	call	dbg_unpack
	movq	%rax, %r8
	movl	%edx, %r9d
	pushq	%r8
	pushq	%r9
	movq	%rbx, %rdi
	call	run_fn_at
	popq	%r9
	popq	%r8
	testq	%rax, %rax
	je	1f
	movq	(%rax), %rdx
	movq	8(%rax), %rcx
	movq	%r13, %rdi
	movq	%r12, %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
1:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	dbg_frame, .-dbg_frame

/* type mismatch: ty_ok left the pair in ty_got / ty_want */
	.globl	ty_die
	.type	ty_die, @function
ty_die:
	andq	$-16, %rsp
	movl	ty_want(%rip), %edi
	call	.Ltyname
	movq	%rax, %rsi
	movl	ty_got(%rip), %edi
	call	.Ltyname
	movq	%rax, %rdx
	leaq	d_type(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Ltyname:
	cmpl	$6, %edi
	jbe	1f
	movl	$6, %edi
1:	leaq	d_tynames(%rip), %rax
	leaq	(%rax,%rdi,8), %rax
	ret
	.size	ty_die, .-ty_die

/* rdi=fn rsi=call node */
	.globl	ty_die_arity
	.type	ty_die_arity, @function
ty_die_arity:
	andq	$-16, %rsp
	movl	40(%rsi), %ecx
	movl	32(%rdi), %edx
	movq	8(%rdi), %rsi
	leaq	d_arity(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	ty_die_arity, .-ty_die_arity

/* ---- AOT: line info and the names used by run-time traps ---- */

/* rdi = statement about to be lowered */


/* ---- lyn debug ---- */
/* p NAME prints a local. p NAME KEY prints one key of a map or a record (#1049). p with anything else is an expression (dbg_eval). */
/* rdi = statement about to run. Called by eval_stmts only when dbg_on. */
	.globl	dbg_stmt
	.type	dbg_stmt, @function
dbg_stmt:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$288, %rsp
	andq	$-16, %rsp
	cmpq	$0, dbg_catch(%rip)		/* what p asks runs without stopping */
	jne	.Lds_out
	movq	%rdi, %rbx
	movslq	call_depth(%rip), %r12
	cmpq	$4095, %r12
	ja	.Lds_out
	leaq	run_fn_arr(%rip), %rax
	movq	(%rax,%r12,8), %r13
	testq	%r13, %r13
	je	.Lds_out
	movl	dbg_mode(%rip), %eax
	cmpl	$1, %eax			/* step */
	je	.Lds_stop
	cmpl	$2, %eax			/* next: same call or an outer one */
	jne	.Lds_bp
	cmpl	dbg_depth(%rip), %r12d
	jle	.Lds_stop
.Lds_bp:
	xorl	%r14d, %r14d
.Lds_bpl:
	cmpl	dbg_nbp(%rip), %r14d
	jge	.Lds_out
	leaq	dbg_bp(%rip), %rax
	movq	(%rax,%r14,8), %rsi
	cmpq	$0xfffff, %rsi
	ja	.Lds_bpf
	movl	4(%rbx), %eax
	andl	$0xfffff, %eax
	cmpl	%esi, %eax
	je	.Lds_bhit
	jmp	.Lds_bpn
.Lds_bpf:
	cmpq	80(%r13), %rbx			/* fn name: only its first statement */
	jne	.Lds_bpn
	movq	8(%r13), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lds_bpn
.Lds_bhit:
	leaq	dbg_bpc(%rip), %rax
	movq	(%rax,%r14,8), %rdi
	testq	%rdi, %rdi
	je	.Lds_stop
	call	dbg_cond			/* 0 false, 1 true, 2 not yes or no (#1024) */
	cmpl	$2, %eax
	jne	1f
	leaq	dbg_bpc(%rip), %rax		/* it is not NAME == VALUE: any expression (#559). Its code stays for the next time */
	movq	(%rax,%r14,8), %rdi
	movq	%rsp, %rsi
	leaq	dbg_bpe(%rip), %rdx
	leaq	(%rdx,%r14,8), %rdx
	call	dbg_eval
	movl	%eax, %ecx
	movl	$2, %eax
	testl	%ecx, %ecx
	je	1f
	cmpl	$3, (%rsp)
	jne	1f
	xorl	%eax, %eax
	cmpq	$0, 8(%rsp)
	setne	%al
1:	testl	%eax, %eax
	je	.Lds_bpn
	cmpl	$1, %eax
	je	.Lds_stop
	leaq	d_bpref(%rip), %rdi
	call	puts@PLT
	jmp	.Lds_stop
.Lds_bpn:
	incl	%r14d
	jmp	.Lds_bpl
.Lds_stop:
	movl	$0, dbg_mode(%rip)
	cmpl	$0, dbg_watch(%rip)
	je	1f
	call	prof_dbg_w
1:
	movq	%r12, %rdi
	leaq	d_stop(%rip), %rsi
	leaq	stdout(%rip), %rax
	movq	(%rax), %rdx
	call	dbg_frame
	movl	4(%rbx), %edi
	call	dbg_src
.Lds_prompt:
	leaq	d_prompt(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	stdout(%rip), %rax
	movq	(%rax), %rdi
	call	fflush@PLT
	movq	%rsp, %rdi
	movl	$255, %esi
	leaq	stdin(%rip), %rax
	movq	(%rax), %rdx
	call	fgets@PLT
	testq	%rax, %rax
	jne	1f
	movl	$0, dbg_on(%rip)		/* end of input: run to the end */
	movl	$10, %edi
	call	putchar@PLT
	jmp	.Lds_out
1:	movq	%rsp, %rdi
	leaq	d_nl(%rip), %rsi
	call	strcspn@PLT
	movb	$0, (%rsp,%rax)
	/* argument = after the first word */
	movq	%rsp, %rdi
	leaq	d_sp(%rip), %rsi
	call	strcspn@PLT
	leaq	(%rsp,%rax), %r14
	movq	%r14, %rdi
	leaq	d_sp(%rip), %rsi
	call	strspn@PLT
	addq	%rax, %r14
	movzbl	(%rsp), %eax
	testb	%al, %al
	jne	2f
	movzbl	dbg_last(%rip), %eax		/* empty line repeats */
2:	movb	%al, dbg_last(%rip)
	cmpb	$'s', %al
	jne	21f
	cmpb	$'e', 1(%rsp)
	jne	.Lds_s
	cmpb	$'t', 2(%rsp)
	jne	.Lds_s
	cmpb	$' ', 3(%rsp)
	jne	.Lds_s
	movq	%r14, %rdi
	call	dbg_set				/* set NAME VALUE (#1016) */
	jmp	.Lds_prompt
21:	cmpb	$'s', %al
	je	.Lds_s
	cmpb	$'n', %al
	je	.Lds_n
	cmpb	$'c', %al
	je	.Lds_go
	cmpb	$'q', %al
	je	.Lds_q
	cmpb	$'l', %al
	je	.Lds_l
	cmpb	$'p', %al
	je	.Lds_p
	cmpb	$'t', %al
	je	.Lds_t
	cmpb	$'m', %al
	jne	3f
	call	prof_dbg_m
	jmp	.Lds_prompt
3:	cmpb	$'w', %al
	jne	3f
	xorl	$1, dbg_watch(%rip)
	leaq	d_won(%rip), %rdi
	leaq	d_woff(%rip), %rax
	cmpl	$0, dbg_watch(%rip)
	cmove	%rax, %rdi
	call	puts@PLT
	jmp	.Lds_prompt
3:
	cmpb	$'b', %al
	je	.Lds_b
	leaq	d_help(%rip), %rdi
	call	puts@PLT
	jmp	.Lds_prompt
.Lds_s:	movl	$1, dbg_mode(%rip)
	jmp	.Lds_go
.Lds_n:	movl	$2, dbg_mode(%rip)
	movl	%r12d, dbg_depth(%rip)
	jmp	.Lds_go
.Lds_q:	xorl	%edi, %edi
	call	exit@PLT
.Lds_t:
	movq	%r12, %r14
3:	testq	%r14, %r14
	jle	.Lds_prompt
	movq	%r14, %rdi
	leaq	d_btl(%rip), %rsi
	leaq	stdout(%rip), %rax
	movq	(%rax), %rdx
	call	dbg_frame
	decq	%r14
	jmp	3b
.Lds_l:
	leaq	run_env_arr(%rip), %rax
	movl	(%rax,%r12,4), %r14d
4:	cmpl	env_n(%rip), %r14d
	jge	.Lds_prompt
	movslq	%r14d, %rax
	leaq	(%rax,%rax,2), %rax
	salq	$4, %rax
	addq	env(%rip), %rax
	movq	(%rax), %rax
	cmpb	$0, (%rax)			/* it has no value yet */
	je	5f
	movl	%r14d, %edi
	call	dbg_var
5:	incl	%r14d
	jmp	4b
.Lds_p:
	/* innermost binding of the name in this call. `p NAME KEY` prints one key of a map */
	movq	%r14, %rdi
	leaq	d_sp(%rip), %rsi
	call	strcspn@PLT
	leaq	(%r14,%rax), %r13
	movq	%r14, %rdi			/* a name alone, or a name and a key? The others are expressions (#559) */
	movq	%r13, %rsi
	call	dbg_isp
	testl	%eax, %eax
	jne	9f
	cmpb	$0, (%r14)
	je	.Lds_prompt
	movq	%r14, %rdi			/* the value goes where it was typed */
	call	strdup@PLT
	movq	%rax, %r14
	movq	%rax, %rdi
	movq	%rsp, %rsi
	xorl	%edx, %edx
	call	dbg_eval
	testl	%eax, %eax
	je	.Lds_prompt
	movq	%r14, %rdi
	movq	%rsp, %rsi
	call	dbg_val
	jmp	.Lds_prompt
9:	cmpb	$0, (%r13)
	je	7f
	movb	$0, (%r13)
	incq	%r13
	movq	%r13, %rdi
	leaq	d_sp(%rip), %rsi
	call	strspn@PLT
	addq	%rax, %r13
7:	movl	env_n(%rip), %ebx
5:	decl	%ebx
	leaq	run_env_arr(%rip), %rax
	cmpl	(%rax,%r12,4), %ebx
	jl	6f
	movslq	%ebx, %rax
	leaq	(%rax,%rax,2), %rax
	salq	$4, %rax
	addq	env(%rip), %rax
	movq	(%rax), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	5b
	cmpb	$0, (%r13)
	jne	8f
	movl	%ebx, %edi
	call	dbg_var
	jmp	.Lds_prompt
8:	movl	%ebx, %edi
	movq	%r13, %rsi
	call	dbg_key
	jmp	.Lds_prompt
6:	leaq	d_unb(%rip), %rdi
	movq	%r14, %rsi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.Lds_prompt
.Lds_b:
	movq	%r14, %rdi
	call	dbg_add_bp
	jmp	.Lds_prompt
.Lds_go:
	cmpl	$0, dbg_watch(%rip)
	je	.Lds_out
	call	prof_dbg_go
.Lds_out:
	leaq	-32(%rbp), %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	dbg_stmt, .-dbg_stmt

/* rdi to rsi is the first word of what p asks: is it a name alone, or a name and the key of a map? > eax 0 no, it is an expression */
	.type	dbg_isp, @function
dbg_isp:
	xorl	%eax, %eax
	cmpq	%rsi, %rdi
	je	9f
1:	cmpq	%rsi, %rdi
	jae	3f
	movzbl	(%rdi), %ecx
	incq	%rdi
	call	1f				/* a letter of a name? */
	jne	9f
	jmp	1b
3:	movzbl	(%rsi), %ecx
	incq	%rsi
	cmpl	$' ', %ecx
	je	3b
	cmpl	$9, %ecx
	je	3b
	testl	%ecx, %ecx
	je	8f
	movl	-1(%rsi), %edx			/* n and m, n or m */
	cmpl	$'a'|'n'<<8|'d'<<16|' '<<24, %edx
	je	9f
	andl	$0xffffff, %edx
	cmpl	$'o'|'r'<<8|' '<<16, %edx
	je	9f
	call	1f
	jne	9f
8:	movl	$1, %eax
9:	ret
1:	cmpl	$'_', %ecx
	je	2f
	leal	-'0'(%rcx), %edx
	cmpl	$9, %edx
	jbe	11f
	movl	%ecx, %edx
	orl	$32, %edx
	subl	$'a', %edx
	cmpl	$25, %edx
	ja	2f				/* ZF is 0 */
11:	cmpl	%eax, %eax
2:	ret
	.size	dbg_isp, .-dbg_isp

/* An expression of the program, where it is stopped (#559): rdi its text, rsi where its value goes, rdx 0 or where its code stays for the next time
 * > eax 1, or 0 when it could not be: what is wrong was said, and the program goes on.
 * It is a function whose parameters are the names that have a value there, made and called as any other. It is of the module where the program is,
 * so its own functions and what it imports are there. What it changes is only its own */
	.globl	dbg_eval
	.type	dbg_eval, @function
dbg_eval:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$88, %rsp			/* -48 text  -56 where  -64 the code that stays  -72 how deep  -76 names  -80 the collector  -88 the function we are in  -96 names in the way */
	movq	%rdi, -48(%rbp)
	movq	%rsi, -56(%rbp)
	movq	%rdx, -64(%rbp)
	movslq	call_depth(%rip), %rax
	movl	%eax, -72(%rbp)
	leaq	run_fn_arr(%rip), %rcx
	movq	(%rcx,%rax,8), %rcx
	movq	%rcx, -88(%rbp)
	leaq	run_env_arr(%rip), %rcx
	movslq	(%rcx,%rax,4), %r14
	movl	env_n(%rip), %eax
	movl	%eax, -76(%rbp)
	movl	gc_on(%rip), %ecx
	movl	%ecx, -80(%rbp)
	subl	%r14d, %eax
	imulq	$48, %rax, %rcx			/* room for the values, and before them for their names */
	addq	$15, %rcx
	andq	$-16, %rcx
	subq	%rcx, %rsp
	andq	$-16, %rsp
	movq	%rsp, %r12			/* the values */
	leaq	(%rax,%rax,4), %r13
	leaq	(%r12,%r13,8), %r13		/* the names */
	xorl	%r15d, %r15d			/* how many */
	movq	%rsp, dbg_catch(%rip)
	movq	%rbp, dbg_catchb(%rip)
	leaq	dbg_back(%rip), %rcx
	movq	%rcx, dbg_backp(%rip)
	movl	-72(%rbp), %ecx
	incl	%ecx
	movl	%ecx, dbg_catchd(%rip)
	movl	-76(%rbp), %ebx
1:	decl	%ebx				/* the innermost one goes first */
	cmpl	%r14d, %ebx
	jl	4f
	movslq	%ebx, %rax
	leaq	(%rax,%rax,2), %rax
	salq	$4, %rax
	addq	env(%rip), %rax
	movq	(%rax), %rdi
	cmpb	$0, (%rdi)
	je	1b
	cmpl	$0x7fff, 8(%rax)		/* it has no value yet */
	je	1b
	xorl	%ecx, %ecx
2:	cmpl	%r15d, %ecx
	jge	3f
	pushq	%rcx
	pushq	%rdi
	movq	(%r13,%rcx,8), %rsi
	call	strcmp@PLT
	popq	%rdi
	popq	%rcx
	testl	%eax, %eax
	je	1b
	incl	%ecx
	jmp	2b
3:	movq	%rdi, (%r13,%r15,8)
	movslq	%ebx, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$4, %rsi
	addq	env(%rip), %rsi
	addq	$8, %rsi
	leaq	(%r15,%r15,4), %rdi
	leaq	(%r12,%rdi,8), %rdi
	call	nat_share
	incl	%r15d
	jmp	1b
4:	movq	-64(%rbp), %rax			/* is there code of the last time, for the same names? */
	testq	%rax, %rax
	je	6f
	movq	(%rax), %rbx
	testq	%rbx, %rbx
	je	6f
	cmpl	32(%rbx), %r15d
	jne	6f
	movq	-88(%rbp), %rax
	movq	(%rax), %rax
	cmpq	(%rbx), %rax
	jne	6f
	movq	24(%rbx), %rcx
	xorl	%eax, %eax
5:	cmpl	%r15d, %eax
	jge	8f
	movq	(%r13,%rax,8), %rdx
	cmpq	(%rcx), %rdx
	jne	6f
	addq	$16, %rcx
	incl	%eax
	jmp	5b
6:	movl	$0, gc_on(%rip)			/* what is read stays: the code points to it */
	movq	-48(%rbp), %rdi
	call	al_astr
	movq	%rax, src(%rip)
	movq	%rax, %rdi
	call	strlen@PLT
	movq	%rax, src_n(%rip)
	xorl	%eax, %eax
	movq	%rax, src_i(%rip)
	movq	%rax, toks(%rip)
	movl	%eax, tok_cap(%rip)
	movl	%eax, tok_n(%rip)
	movl	%eax, tp(%rip)
	movq	%rax, chk_fn(%rip)
	leaq	d_asked(%rip), %rcx
	movq	%rcx, cur_src_path(%rip)
	movq	-88(%rbp), %rcx
	movq	(%rcx), %rcx
	movq	%rcx, cur_mod(%rip)
	movq	%rcx, chk_mod(%rip)
	call	lex_all
	call	syn_text
	call	words_all
	call	surf_deep
	movl	$0, tp(%rip)
	call	parse_or
	movq	%rax, %r14
	call	surf_tok			/* nothing else comes */
	leaq	d_rest(%rip), %rdi
	cmpl	$0, (%rax)
	jne	.Lde_die
	movl	$256, %edi			/* the function, and its only statement: ^e */
	call	al_aalloc
	movq	%rax, %rbx
	movq	%rax, %rdi
	xorl	%eax, %eax
	movl	$32, %ecx
	rep stosq
	movq	-88(%rbp), %rcx
	movq	(%rcx), %rax
	movq	%rax, (%rbx)
	leaq	d_pfn(%rip), %rax
	movq	%rax, 8(%rbx)
	movl	%r15d, 32(%rbx)
	movl	$6, 36(%rbx)
	leaq	128(%rbx), %rax
	movq	%rax, 80(%rbx)
	movl	$1, 88(%rbx)
	movl	$3, (%rax)
	movq	%r14, 16(%rax)
	movl	%r15d, %edi
	incl	%edi
	shll	$4, %edi
	call	al_aalloc
	movq	%rax, 24(%rbx)
	xorl	%ecx, %ecx
7:	cmpl	%r15d, %ecx
	jge	71f
	movq	(%r13,%rcx,8), %rdx
	movq	%rdx, (%rax)
	movq	$6, 8(%rax)			/* of any type: it is looked at when it runs */
	addq	$16, %rax
	incl	%ecx
	jmp	7b
71:	movl	$0, chk_n(%rip)			/* is there each function that it calls, with so many arguments? */
	cmpl	$120, %r15d
	ja	73f
	xorl	%ecx, %ecx
72:	cmpl	%r15d, %ecx
	jge	721f
	movl	%ecx, -96(%rbp)
	movq	(%r13,%rcx,8), %rdi
	movl	$6, %esi
	call	ty_push
	movl	-96(%rbp), %ecx
	incl	%ecx
	jmp	72b
721:	movq	%r14, %rdi
	xorl	%esi, %esi
	call	check_expr
73:	movl	$0, chk_n(%rip)
	movq	$0, chk_mod(%rip)
	movq	%rbx, %rdi
	call	nat_alone
	movq	%rax, 112(%rbx)
	movl	-80(%rbp), %eax
	movl	%eax, gc_on(%rip)
	movq	-64(%rbp), %rax
	testq	%rax, %rax
	je	8f
	movq	%rbx, (%rax)
8:	movq	-56(%rbp), %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	movl	%r15d, %ecx
	call	*112(%rbx)
	movl	$1, %eax
	jmp	9f
.Lde_die:
	xorl	%eax, %eax
	call	al_die
/* die comes back here: what the program had is as it was */
dbg_back:
	movq	dbg_catch(%rip), %rsp
	movq	dbg_catchb(%rip), %rbp
	andq	$-16, %rsp
	call	nat_shut
	movl	-80(%rbp), %eax
	movl	%eax, gc_on(%rip)
	movq	$0, chk_mod(%rip)
	movq	$0, chk_fn(%rip)
	movl	$0, chk_n(%rip)
	xorl	%eax, %eax
9:	movl	-72(%rbp), %ecx
	movl	%ecx, call_depth(%rip)
	movl	-76(%rbp), %ecx
	movl	%ecx, env_n(%rip)
	movq	$0, dbg_catch(%rip)
	leaq	-40(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	dbg_eval, .-dbg_eval
	.section .rodata
d_asked: .string "p"
d_pfn:	.string	"p"
d_rest:	.string	"p takes one expression, and something else comes after it"
	.text

/* rdi = "12" or "fn" */
	.globl	dbg_add_bp
	.type	dbg_add_bp, @function
dbg_add_bp:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	cmpb	$0, (%rbx)
	je	9f
	cmpl	$32, dbg_nbp(%rip)
	jge	9f
	movq	%rbx, %rdi
	call	strdup@PLT
	movq	%rax, %rbx
	movq	%rbx, %rdi
	leaq	d_sp(%rip), %rsi
	call	strcspn@PLT
	xorl	%r12d, %r12d
	cmpb	$0, (%rbx,%rax)
	je	2f
	movq	%rax, %r12
	movb	$0, (%rbx,%r12)			/* the place, then the condition */
	leaq	1(%rbx,%r12), %rdi
	leaq	d_sp(%rip), %rsi
	call	strspn@PLT
	leaq	1(%rbx,%r12), %r12
	addq	%rax, %r12
	cmpb	$0, (%r12)
	jne	3f
	xorl	%r12d, %r12d
	jmp	2f
3:	movq	%r12, %rdi
	call	strdup@PLT
	movq	%rax, %r12
2:	movq	%rbx, %rdi
	call	atoi@PLT
	testl	%eax, %eax
	jg	1f
	movq	%rbx, %rdi
	call	strdup@PLT
1:	movslq	dbg_nbp(%rip), %rcx
	leaq	dbg_bp(%rip), %rdx
	movq	%rax, (%rdx,%rcx,8)
	leaq	dbg_bpc(%rip), %rdx
	movq	%r12, (%rdx,%rcx,8)
	incl	dbg_nbp(%rip)
	leaq	d_bpset(%rip), %rdi
	movq	%rbx, %rsi
	xorl	%eax, %eax
	call	printf@PLT
9:	popq	%r12
	popq	%rbx
	ret
	.size	dbg_add_bp, .-dbg_add_bp

/* rdi = name > rax = env slot, or 0 */
	.type	dbg_find, @function
dbg_find:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	movslq	call_depth(%rip), %rax
	leaq	run_env_arr(%rip), %rcx
	movl	(%rcx,%rax,4), %ebx
	movl	env_n(%rip), %r13d
1:	decl	%r13d				/* innermost first; the place survives strcmp */
	cmpl	%ebx, %r13d
	jl	2f
	movslq	%r13d, %rcx
	leaq	(%rcx,%rcx,2), %rcx
	salq	$4, %rcx
	addq	env(%rip), %rcx
	movq	(%rcx), %rdi
	cmpb	$0, (%rdi)
	je	1b
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1b
	movslq	%r13d, %rax
	leaq	(%rax,%rax,2), %rax
	salq	$4, %rax
	addq	env(%rip), %rax
	jmp	3f
2:	xorl	%eax, %eax
3:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	dbg_find, .-dbg_find

/* rdi = text, rsi = end pointer out. eax tag, rdx payload. 0 bad */
	.type	dbg_atom, @function
dbg_atom:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
1:	movzbl	(%rbx), %eax
	cmpl	$' ', %eax
	je	2f
	cmpl	$'\t', %eax
	jne	3f
2:	incq	%rbx
	jmp	1b
3:	cmpb	$'"', (%rbx)
	jne	4f
	incq	%rbx
	movq	%rbx, %rdx
5:	cmpb	$0, (%rbx)
	je	9f
	cmpb	$'"', (%rbx)
	je	6f
	incq	%rbx
	jmp	5b
6:	movb	$0, (%rbx)
	incq	%rbx
	movq	%rbx, (%r12)
	movl	$2, %eax
	jmp	8f
4:	cmpl	$0, d_truew(%rip)
	movq	%rbx, %rdi
	leaq	d_truew(%rip), %rsi
	movl	$4, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	7f
	movzbl	4(%rbx), %eax
	call	dbg_endc
	testl	%eax, %eax
	je	7f
	addq	$4, %rbx
	movq	%rbx, (%r12)
	movl	$3, %eax
	movl	$1, %edx
	jmp	8f
7:	movq	%rbx, %rdi
	leaq	d_falsew(%rip), %rsi
	movl	$5, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	71f
	movzbl	5(%rbx), %eax
	call	dbg_endc
	testl	%eax, %eax
	je	71f
	addq	$5, %rbx
	movq	%rbx, (%r12)
	movl	$3, %eax
	xorl	%edx, %edx
	jmp	8f
71:	movzbl	(%rbx), %eax
	cmpl	$'-', %eax
	je	72f
	cmpl	$'0', %eax
	jb	73f
	cmpl	$'9', %eax
	ja	73f
72:	movq	%rbx, %rdi
	call	atoll@PLT
	movq	%rax, %rdx
	movq	%rbx, %rdi
	cmpb	$'-', (%rdi)
	jne	74f
	incq	%rdi
74:	movzbl	(%rdi), %eax
	cmpl	$'0', %eax
	jb	76f
	cmpl	$'9', %eax
	ja	76f
	incq	%rdi
	jmp	74b
76:	movq	%rdi, (%r12)
	movl	$1, %eax
	jmp	8f
73:	movq	%rbx, %rdi
78:	movzbl	(%rdi), %eax
	pushq	%rdi
	call	dbg_endc
	popq	%rdi
	testl	%eax, %eax
	jne	79f
	incq	%rdi
	jmp	78b
79:	movzbl	(%rdi), %eax
	pushq	%rax
	pushq	%rdi
	movb	$0, (%rdi)
	movq	%rbx, %rdi
	call	dbg_find
	popq	%rdi
	popq	%rcx
	movb	%cl, (%rdi)
	testq	%rax, %rax
	je	9f
	movl	8(%rax), %ecx
	movq	16(%rax), %rdx
	cmpl	$2, %ecx
	jne	77f
	movq	24(%rax), %rdx
77:	movq	%rdi, (%r12)
	movl	%ecx, %eax
	jmp	8f
9:	xorl	%eax, %eax
8:	popq	%r12
	popq	%rbx
	ret
	.size	dbg_atom, .-dbg_atom

/* al = next byte. eax 1 when the atom ends there */
	.type	dbg_endc, @function
dbg_endc:
	movzbl	%al, %eax
	testl	%eax, %eax
	je	1f
	cmpl	$' ', %eax
	je	1f
	cmpl	$'\t', %eax
	je	1f
	cmpl	$'=', %eax
	je	1f
	cmpl	$'!', %eax
	je	1f
	cmpl	$'<', %eax
	je	1f
	cmpl	$'>', %eax
	je	1f
	xorl	%eax, %eax
	ret
1:	movl	$1, %eax
	ret
	.size	dbg_endc, .-dbg_endc

/* rdi = condition. eax 0 false, 1 true, 2 refused */
	.type	dbg_cond, @function
dbg_cond:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$40, %rsp
	movq	%rdi, %rbx
	movq	%rbx, %rdi
	call	strdup@PLT
	movq	%rax, %rbx
	movq	%rbx, %rdi
	leaq	(%rsp), %rsi
	call	dbg_atom
	testl	%eax, %eax
	je	9f
	movl	%eax, %r12d
	movq	%rdx, %r13
	movq	(%rsp), %rdi
1:	movzbl	(%rdi), %eax
	cmpl	$' ', %eax
	je	2f
	cmpl	$'\t', %eax
	jne	3f
2:	incq	%rdi
	jmp	1b
3:	xorl	%r14d, %r14d
	cmpb	$'=', (%rdi)
	jne	4f
	cmpb	$'=', 1(%rdi)
	jne	9f
	movl	$1, %r14d
	addq	$2, %rdi
	jmp	6f
4:	cmpb	$'!', (%rdi)
	jne	5f
	cmpb	$'=', 1(%rdi)
	jne	9f
	movl	$2, %r14d
	addq	$2, %rdi
	jmp	6f
5:	cmpb	$'<', (%rdi)
	jne	51f
	movl	$3, %r14d
	cmpb	$'=', 1(%rdi)
	jne	52f
	movl	$4, %r14d
	incq	%rdi
52:	incq	%rdi
	jmp	6f
51:	cmpb	$'>', (%rdi)
	jne	9f
	movl	$5, %r14d
	cmpb	$'=', 1(%rdi)
	jne	53f
	movl	$6, %r14d
	incq	%rdi
53:	incq	%rdi
6:	leaq	8(%rsp), %rsi
	call	dbg_atom
	testl	%eax, %eax
	je	9f
	cmpl	%r12d, %eax
	jne	9f
	cmpl	$2, %eax
	jne	7f
	movq	%r13, %rdi
	movq	%rdx, %rsi
	call	strcmp@PLT
	movl	%eax, %ecx
	xorl	%eax, %eax
	cmpl	$1, %r14d
	jne	71f
	testl	%ecx, %ecx
	sete	%al
	jmp	8f
71:	cmpl	$2, %r14d
	jne	9f
	testl	%ecx, %ecx
	setne	%al
	jmp	8f
7:	cmpl	$1, %eax
	je	72f
	cmpl	$3, %eax
	jne	9f
72:	xorl	%eax, %eax
	cmpl	$1, %r14d
	jne	73f
	cmpq	%rdx, %r13
	sete	%al
	jmp	8f
73:	cmpl	$2, %r14d
	jne	74f
	cmpq	%rdx, %r13
	setne	%al
	jmp	8f
74:	cmpl	$3, %r12d
	je	9f
	cmpl	$3, %r14d
	jne	75f
	cmpq	%rdx, %r13
	setl	%al
	jmp	8f
75:	cmpl	$4, %r14d
	jne	76f
	cmpq	%rdx, %r13
	setle	%al
	jmp	8f
76:	cmpl	$5, %r14d
	jne	77f
	cmpq	%rdx, %r13
	setg	%al
	jmp	8f
77:	cmpq	%rdx, %r13
	setge	%al
	jmp	8f
9:	movl	$2, %eax
8:	movq	%rbx, %rdi
	pushq	%rax
	call	free@PLT
	popq	%rax
	addq	$40, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	dbg_cond, .-dbg_cond

/* rdi = "NAME VALUE" */
	.type	dbg_set, @function
dbg_set:
	pushq	%rbx
	pushq	%r12
	subq	$24, %rsp
	movq	%rdi, %rbx
	movq	%rbx, %rdi
	leaq	d_sp(%rip), %rsi
	call	strcspn@PLT
	cmpb	$0, (%rbx,%rax)
	je	9f
	movb	$0, (%rbx,%rax)
	leaq	1(%rbx,%rax), %r12
	movq	%r12, %rdi
	leaq	d_sp(%rip), %rsi
	call	strspn@PLT
	addq	%rax, %r12
	movq	%rbx, %rdi
	call	dbg_find
	testq	%rax, %rax
	jne	1f
	leaq	d_unb(%rip), %rdi
	movq	%rbx, %rsi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	8f
1:	movq	%rax, %rbx
	movl	8(%rbx), %eax			/* a list, Float, record, option or map: the JSON that p prints */
	cmpl	$1, %eax
	jb	4f
	cmpl	$3, %eax
	ja	4f
	movq	%r12, %rdi
	leaq	(%rsp), %rsi
	call	dbg_atom
	testl	%eax, %eax
	je	2f
	cmpl	8(%rbx), %eax
	jne	2f
	movl	%eax, 8(%rsp)
	movq	%rdx, 16(%rsp)
	movq	(%rsp), %rdi			/* nothing after it: set n 2.5 is not 2 */
	leaq	d_sp(%rip), %rsi
	call	strspn@PLT
	addq	(%rsp), %rax
	cmpb	$0, (%rax)
	jne	2f
	movq	16(%rsp), %rdx
	cmpl	$2, 8(%rsp)
	jne	3f
	movq	%rdx, %rdi
	call	strdup@PLT
	movq	%rax, 24(%rbx)
	jmp	8f
3:	movq	%rdx, 16(%rbx)
	jmp	8f
4:	movq	%r12, %rdi
	call	dbg_json
	testq	%rax, %rax
	je	5f
	movq	%rax, %rdi
	leaq	8(%rbx), %rsi
	leaq	8(%rbx), %rdx
	call	dbg_fit
	cmpl	$1, %eax
	je	8f
	cmpl	$2, %eax
	jne	2f
	leaq	d_setunk(%rip), %rdi
	movq	(%rbx), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	8f
5:	leaq	d_setnot(%rip), %rdi
	movq	(%rbx), %rsi
	movq	%r12, %rdx
	xorl	%eax, %eax
	call	printf@PLT
	jmp	8f
2:	leaq	d_setbad(%rip), %rdi
	movq	(%rbx), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	8f
9:	leaq	d_help(%rip), %rdi
	call	puts@PLT
8:	addq	$24, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	dbg_set, .-dbg_set

/* rdi = text > rax = the value of its JSON, or 0 when it is not JSON. null is None */
	.type	dbg_json, @function
dbg_json:
	pushq	%rbx
	movq	%rdi, %rbx
	call	surf_json
	cmpl	$8, (%rax)
	jne	9f
	cmpl	$0, 32(%rax)
	jne	9f
	pushq	%rax				/* None: null, or not JSON */
	subq	$8, %rsp
	movq	%rbx, %rdi
	leaq	d_sp(%rip), %rsi
	call	strspn@PLT
	leaq	(%rbx,%rax), %rbx
	movq	%rbx, %rdi
	leaq	d_null(%rip), %rsi
	movl	$4, %edx
	call	strncmp@PLT
	movl	%eax, %ecx
	addq	$8, %rsp
	popq	%rax
	testl	%ecx, %ecx
	je	9f
	xorl	%eax, %eax
9:	popq	%rbx
	ret
	.size	dbg_json, .-dbg_json

/* rdi = a value that surf_json made (changed in place), rsi = the old value, rdx = where the new one goes (it may be rdi or rsi).
 * eax 1 when it has the type of the old one, and is at rdx in the form of the old one; 0 another type; 2 the old one does not say the type:
 * an empty list or map, or None. A number goes to a Float as 2.0. A record gets the names of the old one, in its order, and its type */
	.type	dbg_fit, @function
dbg_fit:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$176, %rsp			/* 0 j  4 k  8 map A  48 map B  88 a name  128 a value */
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	(%r12), %eax
	cmpl	$5, %eax
	jne	1f
	cmpl	$1, (%rbx)
	jne	11f
	cvtsi2sdq 8(%rbx), %xmm0
	movl	$5, (%rbx)
	movsd	%xmm0, 8(%rbx)
11:	cmpl	$5, (%rbx)
	jne	.Lfit_no
	jmp	.Lfit_copy
1:	cmpl	$4, %eax
	je	.Lfit_list
	cmpl	$6, %eax
	je	.Lfit_rec
	cmpl	$8, %eax
	je	.Lfit_opt
	cmpl	$12, %eax
	je	.Lfit_map
	cmpl	$1, %eax
	jb	.Lfit_no
	cmpl	$3, %eax
	ja	.Lfit_no
	cmpl	(%rbx), %eax
	jne	.Lfit_no
.Lfit_copy:
	movups	(%rbx), %xmm0
	movups	16(%rbx), %xmm1
	movq	32(%rbx), %rax
	movups	%xmm0, (%r13)
	movups	%xmm1, 16(%r13)
	movq	%rax, 32(%r13)
	movl	$1, %eax
	jmp	.Lfit_ret
.Lfit_list:					/* each thing as the first of the old one */
	cmpl	$4, (%rbx)
	jne	.Lfit_no
	cmpl	$0, 32(%rbx)
	je	.Lfit_copy
	cmpl	$0, 32(%r12)
	je	.Lfit_unk
	movl	$0, (%rsp)
2:	movl	(%rsp), %ecx
	cmpl	32(%rbx), %ecx
	jge	.Lfit_copy
	movslq	%ecx, %rdi
	imulq	$40, %rdi, %rdi
	addq	24(%rbx), %rdi
	movq	24(%r12), %rsi
	movq	%rdi, %rdx
	call	dbg_fit
	cmpl	$1, %eax
	jne	.Lfit_ret
	incl	(%rsp)
	jmp	2b
.Lfit_rec:
	leaq	sp_ten(%rip), %rax
	cmpq	%rax, 16(%r12)
	je	.Lfit_ten
	cmpl	$6, (%rbx)
	jne	.Lfit_no
	movl	32(%r12), %eax
	cmpl	32(%rbx), %eax
	jne	.Lfit_no
	movslq	%eax, %rdi
	imulq	$48, %rdi, %rdi
	addq	$16, %rdi			/* a place before the rows, for those of jr_recx */
	call	al_aalloc
	movq	$0, (%rax)
	movq	$0, 8(%rax)
	leaq	16(%rax), %r15
	movl	$0, (%rsp)
3:	movl	(%rsp), %ecx			/* the row j of the old one */
	cmpl	32(%r12), %ecx
	jge	34f
	movl	$0, 4(%rsp)
31:	movl	4(%rsp), %edx			/* the row k of the new one with its name */
	cmpl	32(%rbx), %edx
	jge	.Lfit_no
	movslq	(%rsp), %rax
	imulq	$48, %rax, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rdi
	movslq	4(%rsp), %rax
	imulq	$48, %rax, %rax
	addq	24(%rbx), %rax
	movq	(%rax), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	32f
	incl	4(%rsp)
	jmp	31b
32:	movslq	(%rsp), %rax
	imulq	$48, %rax, %rax
	movq	24(%r12), %rsi
	movq	(%rsi,%rax), %rcx
	movq	%rcx, (%r15,%rax)
	leaq	8(%rsi,%rax), %rsi
	leaq	8(%r15,%rax), %rdx
	movslq	4(%rsp), %rdi
	imulq	$48, %rdi, %rdi
	addq	24(%rbx), %rdi
	addq	$8, %rdi
	call	dbg_fit
	cmpl	$1, %eax
	jne	.Lfit_ret
	incl	(%rsp)
	jmp	3b
34:	movq	%r15, 88(%rsp)
	movq	%r12, %rbx			/* the old one, with these rows */
	call	.Lfit_copy_in
	movq	88(%rsp), %rax
	movq	%rax, 24(%r13)
	movl	$1, %eax
	jmp	.Lfit_ret
.Lfit_ten:					/* a Ten: as many numbers as the old one, which keeps its shape (24: data, count, shape, how many) */
	cmpl	$4, (%rbx)
	jne	.Lfit_no
	movq	24(%r12), %rax
	movslq	32(%rbx), %rcx
	cmpq	8(%rax), %rcx
	jne	.Lfit_no
	xorl	%ecx, %ecx
4:	cmpl	32(%rbx), %ecx
	jge	41f
	movslq	%ecx, %rdx
	imulq	$40, %rdx, %rdx
	addq	24(%rbx), %rdx
	cmpl	$1, (%rdx)
	je	42f
	cmpl	$5, (%rdx)
	jne	.Lfit_no
42:	incl	%ecx
	jmp	4b
41:	movl	$32, %edi
	call	al_aalloc
	movq	24(%rbx), %rcx
	movq	%rcx, (%rax)
	movslq	32(%rbx), %rcx
	movq	%rcx, 8(%rax)
	movq	24(%r12), %rcx
	movq	16(%rcx), %rdx
	movq	%rdx, 16(%rax)
	movq	24(%rcx), %rdx
	movq	%rdx, 24(%rax)
	movq	%rax, 88(%rsp)
	movq	%r12, %rbx
	call	.Lfit_copy_in
	movq	88(%rsp), %rax
	movq	%rax, 24(%r13)
	movl	$1, %eax
	jmp	.Lfit_ret
.Lfit_opt:					/* Some and None only: a variant of another enum has no JSON */
	movq	16(%r12), %rdi
	testq	%rdi, %rdi
	je	.Lfit_no
	leaq	d_some(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	5f
	movq	16(%r12), %rdi
	leaq	d_none(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lfit_no
5:	cmpl	$8, (%rbx)			/* null */
	jne	51f
	cmpl	$0, 32(%rbx)
	je	.Lfit_copy
51:	cmpl	$0, 32(%r12)
	je	.Lfit_unk
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, 88(%rsp)
	movq	%rbx, %rdi
	movq	24(%r12), %rsi
	movq	%rax, %rdx
	call	dbg_fit
	cmpl	$1, %eax
	jne	.Lfit_ret
	movq	%r12, %rbx
	call	.Lfit_copy_in
	movq	88(%rsp), %rax
	movq	%rax, 24(%r13)
	movl	$1, %eax
	jmp	.Lfit_ret
.Lfit_map:					/* a JSON object: each value as the first of the old map, put with map_set */
	cmpl	$6, (%rbx)
	jne	.Lfit_no
	leaq	8(%rsp), %rdi
	xorl	%esi, %esi
	movl	$40, %edx
	call	memset@PLT
	movl	$12, 8(%rsp)
	cmpl	$0, 32(%rbx)
	je	62f
	cmpl	$0, 32(%r12)
	je	.Lfit_unk
	movl	$0, 4(%rsp)
6:	movl	4(%rsp), %ecx
	cmpl	32(%rbx), %ecx
	jge	62f
	leaq	88(%rsp), %rdi
	xorl	%esi, %esi
	movl	$40, %edx
	call	memset@PLT
	movl	$2, 88(%rsp)
	movslq	4(%rsp), %rdi
	imulq	$48, %rdi, %rdi
	addq	24(%rbx), %rdi
	movq	(%rdi), %rax
	movq	%rax, 104(%rsp)
	addq	$8, %rdi
	movq	24(%r12), %rsi
	leaq	128(%rsp), %rdx
	call	dbg_fit
	cmpl	$1, %eax
	jne	.Lfit_ret
	leaq	48(%rsp), %rdi
	leaq	8(%rsp), %rsi
	leaq	88(%rsp), %rdx
	leaq	128(%rsp), %rcx
	call	nat_mapset
	movups	48(%rsp), %xmm0
	movups	64(%rsp), %xmm1
	movq	80(%rsp), %rax
	movups	%xmm0, 8(%rsp)
	movups	%xmm1, 24(%rsp)
	movq	%rax, 40(%rsp)
	incl	4(%rsp)
	jmp	6b
62:	leaq	8(%rsp), %rbx
	jmp	.Lfit_copy
.Lfit_unk:
	movl	$2, %eax
	jmp	.Lfit_ret
.Lfit_no:
	xorl	%eax, %eax
.Lfit_ret:
	addq	$176, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lfit_copy_in:					/* rbx to r13, 40 bytes */
	movups	(%rbx), %xmm0
	movups	16(%rbx), %xmm1
	movq	32(%rbx), %rax
	movups	%xmm0, (%r13)
	movups	%xmm1, 16(%r13)
	movq	%rax, 32(%r13)
	ret
	.size	dbg_fit, .-dbg_fit

/* edi = env index, rsi = key: one value of a map or a record, or that the key is not there */
	.type	dbg_key, @function
dbg_key:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	andq	$-16, %rsp
	movq	%rsi, %r13
	movslq	%edi, %rdi
	leaq	(%rdi,%rdi,2), %rbx
	salq	$4, %rbx
	addq	env(%rip), %rbx
	movq	(%rbx), %r12
	addq	$8, %rbx
	movl	(%rbx), %eax
	cmpl	$12, %eax
	je	1f
	cmpl	$6, %eax
	je	5f
	leaq	d_nomap(%rip), %rdi
	movq	%r12, %rsi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	9f
5:	xorl	%r14d, %r14d
51:	cmpl	32(%rbx), %r14d
	jge	2f
	movslq	%r14d, %rax
	imulq	$48, %rax, %rax
	addq	24(%rbx), %rax
	movq	(%rax), %rdi
	movq	%r13, %rsi
	pushq	%rax
	call	strcmp@PLT
	popq	%rcx
	testl	%eax, %eax
	je	52f
	incl	%r14d
	jmp	51b
52:	leaq	8(%rcx), %rdi
	call	surf_jstr
	movq	%rax, %rdi
	call	puts@PLT
	jmp	9f
1:	xorl	%r14d, %r14d
3:	cmpl	32(%rbx), %r14d
	jge	2f
	movq	16(%rbx), %rax
	movslq	%r14d, %rcx
	movq	(%rax,%rcx,8), %rdi
	movq	%r13, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	4f
	incl	%r14d
	jmp	3b
4:	movslq	%r14d, %rax
	leaq	(%rax,%rax,4), %rsi
	shlq	$3, %rsi
	addq	24(%rbx), %rsi
	movq	%rsi, %rdi
	call	surf_jstr
	movq	%rax, %rdi
	call	puts@PLT
	jmp	9f
2:	leaq	d_nokey(%rip), %rdi
	movq	%r13, %rsi
	movq	%r12, %rdx
	xorl	%eax, %eax
	call	printf@PLT
9:	leaq	-32(%rbp), %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	dbg_key, .-dbg_key

/* edi = env index: "name = value" */
	.type	dbg_var, @function
dbg_var:
	pushq	%rbx
	movslq	%edi, %rdi
	leaq	(%rdi,%rdi,2), %rbx
	salq	$4, %rbx
	addq	env(%rip), %rbx
	movq	(%rbx), %rdi
	leaq	8(%rbx), %rsi
	popq	%rbx
	/* rdi what it is called, rsi its value */
dbg_val:
	pushq	%rbx
	movq	%rsi, %rbx
	movq	%rdi, %rsi
	leaq	d_name(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	(%rbx), %eax
	leaq	d_int(%rip), %rdi
	movq	8(%rbx), %rsi
	cmpl	$1, %eax
	je	2f
	leaq	d_str(%rip), %rdi
	movq	16(%rbx), %rsi
	cmpl	$2, %eax
	je	2f
	cmpl	$3, %eax
	jne	1f
	leaq	d_true(%rip), %rdi
	leaq	d_false(%rip), %rax
	cmpq	$0, 8(%rbx)
	cmove	%rax, %rdi
	jmp	2f
1:	cmpl	$4, %eax			/* list, Float, record, option, map: as JSON */
	jb	4f
	movq	%rbx, %rdi
	call	surf_jstr
	movq	%rax, %rdi
	call	puts@PLT
	jmp	3f
4:	leaq	d_tag(%rip), %rdi
	movl	(%rbx), %esi
2:	xorl	%eax, %eax
	call	printf@PLT
3:	popq	%rbx
	ret
	.size	dbg_var, .-dbg_var

/* edi = packed position: print that source line */
	.type	dbg_src, @function
dbg_src:
	call	dbg_unpack
	movq	%rax, %rdi
	movl	%edx, %esi
	leaq	stdout(%rip), %rax
	movq	(%rax), %rdx
	jmp	dbg_src_to
	.size	dbg_src, .-dbg_src

/* rdi=path esi=line rdx=FILE*: "  | text", or an empty line when unreadable */
	.globl	dbg_src_to
	.type	dbg_src_to, @function
dbg_src_to:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$512, %rsp
	movl	%esi, %r12d
	movq	%rdx, %r13
	leaq	d_r(%rip), %rsi
	call	fopen@PLT
	movb	$0, (%rsp)
	testq	%rax, %rax
	je	3f
	movq	%rax, %rbx
1:	movq	%rsp, %rdi
	movl	$512, %esi
	movq	%rbx, %rdx
	call	fgets@PLT
	testq	%rax, %rax
	je	2f
	cmpl	$1, %r12d			/* first piece of the line wanted */
	jle	2f
4:	movq	%rsp, %rdi
	movl	$10, %esi
	call	strchr@PLT
	testq	%rax, %rax
	jne	5f
	movq	%rsp, %rdi			/* longer than the buffer: skip its rest */
	movl	$512, %esi
	movq	%rbx, %rdx
	call	fgets@PLT
	testq	%rax, %rax
	jne	4b
	jmp	2f
5:	decl	%r12d
	jmp	1b
2:	movq	%rbx, %rdi
	call	fclose@PLT
3:	movq	%rsp, %rdi
	leaq	d_nl(%rip), %rsi
	call	strcspn@PLT
	movb	$0, (%rsp,%rax)
	movq	%r13, %rdi
	leaq	d_srcl(%rip), %rsi
	movq	%rsp, %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$512, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	dbg_src_to, .-dbg_src_to

/* dbg(x): file, line, expression and value on stderr, and x again (#853).
 * Lyn cannot see the call site, so this one builtin stays here. */
	.globl	h_dbg
	.type	h_dbg, @function
h_dbg:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$65600, %rsp			/* 0 Val · 40 line · 65576 used; +8 for call alignment */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	call	run_marks
	movslq	call_depth(%rip), %rax
	leaq	run_loc_arr(%rip), %rcx
	movl	(%rcx,%rax,4), %edi
	andl	$0x7fffffff, %edi
	leaq	d_q(%rip), %r12
	xorl	%r13d, %r13d
	testl	%edi, %edi
	je	1f
	call	dbg_unpack
	movq	%rax, %r12
	movl	%edx, %r13d
1:	leaq	d_q(%rip), %r14
	movq	%r12, %rdi
	movl	%r13d, %esi
	leaq	40(%rsp), %rdx
	call	dbg_expr
	testq	%rax, %rax
	je	2f
	movq	%rax, %r14
2:	movq	%rsp, %rdi
	call	dbg_show
	movq	%rax, %rbx
	movq	stderr(%rip), %rdi
	leaq	d_dbg(%rip), %rsi
	movq	%r12, %rdx
	movl	%r13d, %ecx
	movq	%r14, %r8
	movq	%rbx, %r9
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	65600(%rsp), %rdi			/* saved r15: the Val the spine asked for */
	movq	%rsp, %rsi
	movl	$5, %ecx
	rep movsq
	addq	$65600, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	h_dbg, .-h_dbg

/* rdi file, esi line, rdx buffer of 65536 > rax expression, or 0 */
dbg_expr:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdx, %r13
	movb	$0, (%r13)
	testl	%esi, %esi
	jle	9f
	movl	%esi, %r12d
	cmpq	$0, self_off(%rip)		/* a program of --aot has them with it: a file with that name here may be another one */
	je	11f
	movq	%rdi, %r14
	movq	dbg_kept(%rip), %rbx
10:	testq	%rbx, %rbx
	je	9f
	cmpl	%r12d, 16(%rbx)
	jne	12f
	movq	8(%rbx), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	12f
	leaq	24(%rbx), %rax
	jmp	8f
12:	movq	(%rbx), %rbx
	jmp	10b
11:	leaq	d_r(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	9f
	movq	%rax, %rbx
	movl	$1, %r14d
1:	movq	%r13, %rdi
	movl	$65535, %esi
	movq	%rbx, %rdx
	call	fgets@PLT
	testq	%rax, %rax
	je	2f
	cmpl	%r12d, %r14d
	je	3f
	incl	%r14d
	jmp	1b
2:	movq	%rbx, %rdi
	call	fclose@PLT
	xorl	%eax, %eax
	jmp	8f
3:	movq	%rbx, %rdi
	call	fclose@PLT
	movq	%r13, %rdi
	call	dbg_cut
	jmp	8f
9:	xorl	%eax, %eax
8:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi a line > rax what is in its first dbg( ), 0 when it has none. The line is cut there */
dbg_cut:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	leaq	d_dbgat(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	9f
	leaq	4(%rax), %r12
	xorl	%ebx, %ebx
	movq	%r12, %rdi
4:	movzbl	(%rdi), %eax
	testl	%eax, %eax
	je	5f
	cmpl	$'(', %eax
	jne	6f
	incl	%ebx
6:	cmpl	$')', %eax
	jne	7f
	decl	%ebx
	js	5f
7:	incq	%rdi
	jmp	4b
5:	movb	$0, (%rdi)
	movq	%r12, %rax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* --aot: the line and the expression of each dbg( ) of the files that were read go with the program. Each one: the next, the file, the line, the text */
	.globl	dbg_keep
	.type	dbg_keep, @function
dbg_keep:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$65536, %rsp
	xorl	%r12d, %r12d
1:	movslq	nloaded(%rip), %rax
	cmpq	%rax, %r12
	jae	9f
	movq	loaded(%rip), %rax
	movq	(%rax,%r12,8), %r13
	incq	%r12
	movq	%r13, %rdi
	leaq	d_r(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	1b
	movq	%rax, %rbx
	xorl	%r14d, %r14d
2:	incl	%r14d
	movq	%rsp, %rdi
	movl	$65535, %esi
	movq	%rbx, %rdx
	call	fgets@PLT
	testq	%rax, %rax
	je	3f
	movq	%rsp, %rdi
	call	dbg_cut
	testq	%rax, %rax
	je	2b
	movq	%rax, %r15
	movq	%rax, %rdi
	call	strlen@PLT
	leaq	25(%rax), %rdi
	call	al_aalloc
	movq	dbg_kept(%rip), %rcx
	movq	%rcx, (%rax)
	movq	%r13, 8(%rax)
	movq	%r14, 16(%rax)
	movq	%rax, dbg_kept(%rip)
	leaq	24(%rax), %rdi
	movq	%r15, %rsi
	call	strcpy@PLT
	jmp	2b
3:	movq	%rbx, %rdi
	call	fclose@PLT
	jmp	1b
9:	addq	$65536, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	dbg_keep, .-dbg_keep

/* rdi Val > rax text */
dbg_show:
	pushq	%rbx
	movq	%rdi, %rbx
	cmpl	$2, (%rbx)
	jne	1f
	movq	16(%rbx), %rax
	popq	%rbx
	ret
1:	movq	%rbx, %rdi
	call	surf_jstr
	popq	%rbx
	ret

	.bss
d_mark:	.skip	4
	.balign	8
dbg_kept: .skip	8			/* dbg_keep: the last one */
	.section	.rodata
d_q:	.string	"?"
d_dbg:	.string	"%s:%d: %s = %s\n"
d_dbgat: .string "dbg("
d_sigs:	.byte	11, 7, 8, 4, 6, 0		/* SEGV BUS FPE ILL ABRT */
d_in:	.string " (in fn %s.%s)"
d_crash: .string "lyn: internal error: signal %d"
d_r:	.string	"r"
d_nl:	.string	"\r\n"
d_sp:	.string	" \t"
d_at:	.string	" at %s:%d"
d_infile: .string	" in %s"
d_from:	.string	"\n  called from %s.%s at %s:%d"
d_more:	.string	"\n  ... %d more calls"
d_type:	.string	"check: type: expected %s, got %s"
d_arity: .string	"check: type: `%s` takes %d argument(s), got %d"
	.align	8
d_tynames:
	.ascii	"U\0\0\0\0\0\0\0Int\0\0\0\0\0Str\0\0\0\0\0Bool\0\0\0\0Float\0\0\0List\0\0\0\0?\0\0\0\0\0\0\0"
/* A trap costs one never-taken jump; its position sits after a cold call. */
d_stop:	.string	"%s.%s at %s:%d\n"
d_btl:	.string	"  %s.%s at %s:%d\n"
d_srcl:	.string	"  | %s\n"
d_prompt: .string	"(lyn) "
d_name:	.string	"  %s = "
d_int:	.string	"%lld\n"
d_str:	.string	"\"%s\"\n"
d_true:	.string	"true\n"
d_false: .string	"false\n"
d_tag:	.string	"<value, tag %d>\n"
d_unb:	.string	"  no variable `%s` here\n"
d_nokey: .string "  no key `%s` in `%s`\n"
d_nomap: .string "  `%s` is no map\n"
d_won:	.string	"  showing the cost of each step"
d_woff:	.string	"  step cost off"
d_bpset: .string	"  breakpoint at %s\n"
d_bpref: .string	"  the condition is not yes or no"
d_setbad: .string	"  %s stays: the value is of another type\n"
d_setunk: .string	"  %s stays: it is empty or None here, and does not say the type of what it holds\n"
d_setnot: .string	"  %s stays: `%s` is no value: a number, a text in \"\", true, false, or the JSON that p prints\n"
d_null:	.string	"null"
d_some:	.string	"Some"
d_none:	.string	"None"
d_truew: .string	"true"
d_falsew: .string	"false"
d_help:	.string	"  s step   n next (over calls)   c continue   b LINE|FN [COND] breakpoint\n  l locals   p EXPR print   p NAME KEY one key of a map   set NAME VALUE   t trace of calls\n  m measure: time, memory, disk, network   w cost of each step on/off   q quit   (empty line repeats)"

	.bss
	.align	8
dbg_ix_path: .skip 8
dbg_bp:	.skip	256
dbg_bpc: .skip	256
dbg_bpe: .skip	256				/* the code of that condition, when it is an expression */
	.globl	dbg_catch
dbg_catch: .skip 8				/* the stack of dbg_eval while it runs */
dbg_catchb: .skip 8
	.globl	dbg_backp
dbg_backp: .skip 8				/* where die goes then */
	.globl	dbg_catchd
dbg_catchd: .skip 8				/* how deep it is */
	.globl	chk_loc, dbg_on, dbg_mode, ty_got, ty_want
dbg_ix:	.skip	4
chk_loc: .skip	4
dbg_on:	.skip	4
dbg_mode: .skip	4
dbg_depth: .skip 4
dbg_nbp: .skip	4
ty_got:	.skip	4
ty_want: .skip	4
dbg_last: .skip	4
dbg_watch: .skip 4
	.align	16
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
dbg_stack:	.skip	65536	
	.popsection
	.align	8
	.globl	run_loc_arr, run_env_arr
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
run_loc_arr:	.skip	16448	
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
run_env_arr:	.skip	16384	
	.popsection
