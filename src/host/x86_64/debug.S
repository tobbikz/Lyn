/* debug.S — source positions, error context, backtraces and `lyn debug` (#559).
 *
 * Every statement keeps its position in the 4 bytes after its kind:
 *   (index into loaded[] << 20) | line        0 = unknown
 * Pointers in eval_fn / eval_stmts keep one entry per depth, so an error can name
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
	call	parse_one_stmt
	call	dbg_file_ix
	sall	$20, %eax
	andl	$0xfffff, %r12d
	orl	%r12d, %eax
	movl	%eax, 4(%rbx)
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

/* edi = packed position → rax = path, edx = line */
	.globl	dbg_unpack
	.type	dbg_unpack, @function
dbg_unpack:
	movl	%edi, %edx
	andl	$0xfffff, %edx
	shrl	$20, %edi
	leaq	d_q(%rip), %rax
	cmpl	nloaded(%rip), %edi
	jge	1f
	movq	loaded(%rip), %rax
	movq	(%rax,%rdi,8), %rax
1:	ret
	.size	dbg_unpack, .-dbg_unpack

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
	movslq	eval_depth(%rip), %rbx
	testq	%rbx, %rbx
	jle	.Ldc_parse
	cmpq	$4095, %rbx
	ja	.Ldc_out
	leaq	run_loc_arr(%rip), %rax
	movl	(%rax,%rbx,4), %edi
	call	.Ldc_at
	movl	$16, %r12d
.Ldc_bt:
	decq	%rbx
	jle	.Ldc_out
	decl	%r12d
	js	.Ldc_more
	movq	%rbx, %rdi
	leaq	d_from(%rip), %rsi
	movq	stderr@GOTPCREL(%rip), %rax
	movq	(%rax), %rdx
	call	dbg_frame
	jmp	.Ldc_bt
.Ldc_more:
	movq	stderr@GOTPCREL(%rip), %rax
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
	movq	stderr@GOTPCREL(%rip), %rax
	movq	(%rax), %rdi
	leaq	d_infile(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
.Ldc_out:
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
	movq	stderr@GOTPCREL(%rip), %rax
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
	pushq	%rbx
	movl	%edi, %ebx
	xorl	%edi, %edi
	call	fflush@PLT
	movq	stderr@GOTPCREL(%rip), %rax
	movq	(%rax), %rdi
	leaq	d_crash(%rip), %rsi
	movl	%ebx, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	call	dbg_die_ctx
	movq	stderr@GOTPCREL(%rip), %rax
	movq	(%rax), %rsi
	movl	$10, %edi
	call	fputc@PLT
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
	leaq	run_fn_arr(%rip), %rax
	movq	(%rax,%rbx,8), %rax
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
	.globl	dbg_aot_head
	.type	dbg_aot_head, @function
dbg_aot_head:
	pushq	%rbx
	movq	AF(%rip), %rsi
	leaq	d_macro(%rip), %rdi
	call	fputs@PLT
	xorl	%ebx, %ebx
1:	cmpl	nloaded(%rip), %ebx
	jge	2f
	movq	AF(%rip), %rdi
	leaq	d_file(%rip), %rsi
	leal	1(%rbx), %edx
	movq	loaded(%rip), %rax
	movq	(%rax,%rbx,8), %rcx
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%ebx
	jmp	1b
2:	popq	%rbx
	ret
	.size	dbg_aot_head, .-dbg_aot_head

/* rdi = statement about to be lowered */
	.globl	dbg_aot_stmt
	.type	dbg_aot_stmt, @function
dbg_aot_stmt:
	movl	4(%rdi), %edi
	movl	%edi, chk_loc(%rip)
	testl	%edi, %edi
	je	1f
	subq	$8, %rsp
	movl	%edi, %edx
	shrl	$20, %edx
	incl	%edx
	movl	%edi, %ecx
	andl	$0xfffff, %ecx
	movl	%ecx, %r8d
	movq	chk_fn(%rip), %rax
	subq	fns(%rip), %rax
	movl	%edx, %r10d
	xorl	%edx, %edx
	movl	$96, %r9d
	divq	%r9
	movl	%eax, %r9d
	movl	%r10d, %edx
	movq	AF(%rip), %rdi
	leaq	d_loc(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$8, %rsp
1:	ret
	.size	dbg_aot_stmt, .-dbg_aot_stmt

	.globl	dbg_aot_tail
	.type	dbg_aot_tail, @function
dbg_aot_tail:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	AF(%rip), %rsi
	leaq	d_tab(%rip), %rdi
	call	fputs@PLT
	xorl	%ebx, %ebx
1:	cmpl	nfns(%rip), %ebx
	jge	2f
	movq	AF(%rip), %rdi
	leaq	d_tabq(%rip), %rsi
	movl	%ebx, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%ebx
	jmp	1b
2:	xorl	%ebx, %ebx
3:	cmpl	nfns(%rip), %ebx
	jge	4f
	leaq	(%rbx,%rbx,2), %r12
	salq	$5, %r12
	addq	fns(%rip), %r12
	xorl	%edi, %edi
	cmpl	$0, 88(%r12)
	jle	5f
	movq	80(%r12), %rax
	movl	4(%rax), %edi
5:	call	dbg_unpack
	movq	%rax, %r9
	movq	AF(%rip), %rdi
	leaq	d_tabs(%rip), %rsi
	movl	%ebx, %edx
	movq	(%r12), %rcx
	movq	8(%r12), %r8
	xorl	%eax, %eax
	call	fprintf@PLT
	incl	%ebx
	jmp	3b
4:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	dbg_aot_tail, .-dbg_aot_tail

/* ---- lyn debug ---- */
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
	movq	%rdi, %rbx
	movslq	eval_depth(%rip), %r12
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
	je	.Lds_stop
	jmp	.Lds_bpn
.Lds_bpf:
	cmpq	80(%r13), %rbx			/* fn name: only its first statement */
	jne	.Lds_bpn
	movq	8(%r13), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lds_stop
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
	movq	stdout@GOTPCREL(%rip), %rax
	movq	(%rax), %rdx
	call	dbg_frame
	movl	4(%rbx), %edi
	call	dbg_src
.Lds_prompt:
	leaq	d_prompt(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	stdout@GOTPCREL(%rip), %rax
	movq	(%rax), %rdi
	call	fflush@PLT
	movq	%rsp, %rdi
	movl	$255, %esi
	movq	stdin@GOTPCREL(%rip), %rax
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
	movq	stdout@GOTPCREL(%rip), %rax
	movq	(%rax), %rdx
	call	dbg_frame
	decq	%r14
	jmp	3b
.Lds_l:
	leaq	run_env_arr(%rip), %rax
	movl	(%rax,%r12,4), %r14d
4:	cmpl	env_n(%rip), %r14d
	jge	.Lds_prompt
	movl	%r14d, %edi
	call	dbg_var
	incl	%r14d
	jmp	4b
.Lds_p:
	/* innermost binding of the name in this call */
	movl	env_n(%rip), %ebx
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
	movl	%ebx, %edi
	call	dbg_var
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

/* rdi = "12" or "fn" */
	.globl	dbg_add_bp
	.type	dbg_add_bp, @function
dbg_add_bp:
	pushq	%rbx
	movq	%rdi, %rbx
	cmpb	$0, (%rbx)
	je	9f
	cmpl	$32, dbg_nbp(%rip)
	jge	9f
	call	atoi@PLT
	testl	%eax, %eax
	jg	1f
	movq	%rbx, %rdi
	call	strdup@PLT
1:	movslq	dbg_nbp(%rip), %rcx
	leaq	dbg_bp(%rip), %rdx
	movq	%rax, (%rdx,%rcx,8)
	incl	dbg_nbp(%rip)
	leaq	d_bpset(%rip), %rdi
	movq	%rbx, %rsi
	xorl	%eax, %eax
	call	printf@PLT
9:	popq	%rbx
	ret
	.size	dbg_add_bp, .-dbg_add_bp

/* edi = env index: "name = value" */
	.type	dbg_var, @function
dbg_var:
	pushq	%rbx
	movslq	%edi, %rdi
	leaq	(%rdi,%rdi,2), %rbx
	salq	$4, %rbx
	addq	env(%rip), %rbx
	movq	(%rbx), %rsi
	leaq	d_name(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	addq	$8, %rbx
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
	movq	stdout@GOTPCREL(%rip), %rax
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

	.section	.rodata
d_q:	.string	"?"
d_sigs:	.byte	11, 7, 8, 4, 6, 0		/* SEGV BUS FPE ILL ABRT */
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
d_file:	.string	"  .file %d \"%s\"\n"
d_loc:	.string	"  .loc %d %d\n  .set lyn_loc, %d\n  .set lyn_fnix, %d\n"
d_tab:	.string	"  .section .data.rel.ro,\"aw\"\n  .align 8\n  .globl lyn_fntab\nlyn_fntab:\n"
d_tabq:	.string	"  .quad .LW%d\n"
d_tabs:	.string	".LW%d:\n  .string \" (in fn %s.%s) at %s:%%d\\n\"\n"
/* A trap costs one never-taken jump; its position sits after a cold call. */
d_macro:
	.string	"  .set lyn_loc, 0\n  .set lyn_fnix, 0\n  .macro lynfail tgt\n  call \\tgt\n  .long lyn_loc, lyn_fnix\n  .endm\n  .macro lyntrap cc, tgt\n  \\cc 771f\n  .subsection 1\n771:\n  lynfail \\tgt\n  .subsection 0\n  .endm\n"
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
d_won:	.string	"  showing the cost of each step"
d_woff:	.string	"  step cost off"
d_bpset: .string	"  breakpoint at %s\n"
d_help:	.string	"  s step   n next (over calls)   c continue   b LINE|FN breakpoint\n  l locals   p NAME print   t trace of calls\n  m measure: time, memory, disk, network   w cost of each step on/off   q quit   (empty line repeats)"

	.bss
	.align	8
dbg_ix_path: .skip 8
dbg_bp:	.skip	256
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
	.pushsection .bss.z,"aw",@nobits
	.balign	64
dbg_stack:	.skip	65536	
	.popsection
	.align	8
	.globl	run_loc_arr, run_env_arr
	.pushsection .bss.z,"aw",@nobits
	.balign	64
run_loc_arr:	.skip	16384	
	.popsection
	.pushsection .bss.z,"aw",@nobits
	.balign	64
run_env_arr:	.skip	16384	
	.popsection
