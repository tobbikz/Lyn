/* AOT runtime helpers — linked into every `lyn --aot` binary (F-AOT-100).
 * libc only; no Lyn process state. Kits that need host globals stay E400
 * until a fuller runtime is linked.
 */
	.section	.note.GNU-stack,"",@progbits
/* every value of the program is a cell of gc.S (included below); nothing is freed by hand */
#define malloc	lyn_aot_malloc
#define strdup	lyn_aot_strdup
#define free	lyn_aot_nofree
	.text

	.globl	lyn_aot_malloc
	.type	lyn_aot_malloc, @function
lyn_aot_malloc:
	jmp	gc_alloc
	.size	lyn_aot_malloc, .-lyn_aot_malloc
	.type	lyn_aot_nofree, @function
lyn_aot_nofree:
	ret
	.size	lyn_aot_nofree, .-lyn_aot_nofree
	.type	lyn_aot_strdup, @function
lyn_aot_strdup:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	call	strlen@PLT
	leaq	1(%rax), %r12
	movq	%r12, %rdi
	call	gc_alloc
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	call	memcpy@PLT
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_strdup, .-lyn_aot_strdup

	/* a fresh string per call: a shared buffer made two str_int results alias */
	.globl	lyn_aot_str_int
	.type	lyn_aot_str_int, @function
lyn_aot_str_int:
	subq	$40, %rsp
	movq	%rdi, %rcx
	movq	%rsp, %rdi
	movl	$32, %esi
	leaq	.Lsi_fmt(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	lyn_aot_strdup
	addq	$40, %rsp
	ret
	.size	lyn_aot_str_int, .-lyn_aot_str_int

	/* lyn_aot_flt(buf of 40, _, _, number): the shortest text that reads back as the same number */
	.globl	lyn_aot_flt
	.type	lyn_aot_flt, @function
lyn_aot_flt:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movsd	%xmm0, (%rsp)
	movq	%rdi, %rbx
	movl	$15, %r12d
.Laflt1:
	movq	%rbx, %rdi
	movl	$40, %esi
	leaq	.Lafltg(%rip), %rdx
	movl	%r12d, %ecx
	movsd	(%rsp), %xmm0
	movl	$1, %eax
	call	snprintf@PLT
	incl	%r12d
	cmpl	$18, %r12d
	je	.Laflt2
	movq	%rbx, %rdi
	xorl	%esi, %esi
	call	strtod@PLT
	movq	%xmm0, %rax
	cmpq	(%rsp), %rax
	jne	.Laflt1
.Laflt2:
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_flt, .-lyn_aot_flt
.Lafltg:	.string	"%.*g"

	.globl	lyn_aot_str_float
	.type	lyn_aot_str_float, @function
lyn_aot_str_float:
	subq	$40, %rsp
	call	lyn_aot_primal
	movq	%rax, %xmm0
	movq	%rsp, %rdi
	movl	$32, %esi
	call	lyn_aot_flt
	movq	%rsp, %rdi
	call	lyn_aot_strdup
	addq	$40, %rsp
	ret
	.size	lyn_aot_str_float, .-lyn_aot_str_float
.Lsi_fmt: .string "%lld"

	.globl	lyn_aot_write_file
	.type	lyn_aot_write_file, @function
lyn_aot_write_file:
	/* rdi=path, rsi=content > rax="". When it cannot be written whole the program ends, as in eval */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r13
	movq	%rsi, %r12
	leaq	.Lwf_mode(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	jz	.Lwf_err
	movq	%rax, %rbx
	movq	%r12, %rdi
	movq	%rax, %rsi
	call	fputs@PLT
	movl	%eax, %r12d
	movq	%rbx, %rdi
	call	fclose@PLT
	orl	%r12d, %eax
	js	.Lwf_err
	leaq	.Lwf_none(%rip), %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lwf_err:
	xorl	%edi, %edi
	call	fflush@PLT
	movl	$2, %edi
	leaq	.Lwf_msg(%rip), %rsi
	movq	%r13, %rdx
	xorl	%eax, %eax
	call	dprintf@PLT
	movl	$1, %edi
	call	exit@PLT
.Lwf_msg:	.string	"lyn: E_FS: write %s\n"
.Lwf_none:	.string	""
	.size	lyn_aot_write_file, .-lyn_aot_write_file

	.globl	lyn_aot_read_file
	.type	lyn_aot_read_file, @function
lyn_aot_read_file:
	/* rdi=path > rax=malloc'd text, to the end: /proc and pipes say no size. A miss ends the program, as in eval */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %r14
	leaq	.Lrf_mode(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	jz	.Lrf_miss
	movq	%rax, %rbx
	movq	%rbx, %rdi			/* a folder opens, and cannot be read */
	call	fgetc@PLT
	movq	%rbx, %rdi
	call	ferror@PLT
	testl	%eax, %eax
	jnz	.Lrf_miss
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movl	$2, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	jg	1f
	movl	$65536, %r12d
1:	addq	$1, %r12
	movq	%rbx, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	clearerr@PLT
	leaq	1(%r12), %rdi
	call	malloc@PLT
	movq	%rax, %r13
	xorl	%r14d, %r14d
2:	testq	%r13, %r13
	jz	.Lrf_null
	leaq	0(%r13,%r14), %rdi
	movl	$1, %esi
	movq	%r12, %rdx
	subq	%r14, %rdx
	movq	%rbx, %rcx
	call	fread@PLT
	addq	%rax, %r14
	testq	%rax, %rax
	je	3f
	cmpq	%r12, %r14
	jb	2b
	addq	%r12, %r12
	movq	%r13, %rdi
	leaq	1(%r12), %rsi
	call	realloc@PLT
	movq	%rax, %r13
	jmp	2b
3:	movb	$0, 0(%r13,%r14)
	movq	%rbx, %rdi
	call	fclose@PLT
	movq	%r13, %rax
.Lrf_done:
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lrf_null:
	xorl	%eax, %eax
	jmp	.Lrf_done
.Lrf_miss:
	xorl	%edi, %edi
	call	fflush@PLT
	movl	$2, %edi
	leaq	.Lrf_msg(%rip), %rsi
	movq	%r14, %rdx
	xorl	%eax, %eax
	call	dprintf@PLT
	movl	$1, %edi
	call	exit@PLT
.Lrf_msg:	.string	"lyn: E_FS: open %s\n"
	.size	lyn_aot_read_file, .-lyn_aot_read_file

	.globl	lyn_aot_env_get
	.type	lyn_aot_env_get, @function
lyn_aot_env_get:
	/* rdi=key → rax=cstr (getenv) or "" */
	call	getenv@PLT
	testq	%rax, %rax
	jnz	1f
	leaq	.Lempty(%rip), %rax
1:	ret
	.size	lyn_aot_env_get, .-lyn_aot_env_get

	.globl	lyn_aot_field_get
	.type	lyn_aot_field_get, @function
lyn_aot_field_get:
	/* rdi=rec [n][name0][val0]…, rsi=field name → rax=val or 0 */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	(%rbx), %r13
	xorl	%ecx, %ecx
.Lfg_loop:
	cmpq	%r13, %rcx		/* i ? n */
	jge	.Lfg_miss		/* i >= n */
	movq	%rcx, %rax
	salq	$4, %rax
	leaq	8(%rbx,%rax), %rdx
	movq	(%rdx), %rdi
	movq	%r12, %rsi
	pushq	%rcx
	call	strcmp@PLT
	popq	%rcx
	testl	%eax, %eax
	jne	.Lfg_next
	movq	%rcx, %rax
	salq	$4, %rax
	movq	16(%rbx,%rax), %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lfg_next:
	incq	%rcx
	jmp	.Lfg_loop
.Lfg_miss:
	xorl	%eax, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_field_get, .-lyn_aot_field_get

	.globl	lyn_aot_sleep_ms
	.type	lyn_aot_sleep_ms, @function
lyn_aot_sleep_ms:
	/* rdi=ms */
	pushq	%rbx
	movq	%rdi, %rax
	movq	$1000, %rcx
	cqto
	idivq	%rcx
	movq	%rax, %rbx
	/* rem ms in rdx → ns */
	imulq	$1000000, %rdx, %rdx
	subq	$16, %rsp
	movq	%rbx, (%rsp)
	movq	%rdx, 8(%rsp)
	movq	%rsp, %rdi
	xorl	%esi, %esi
	call	nanosleep@PLT
	addq	$16, %rsp
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	lyn_aot_sleep_ms, .-lyn_aot_sleep_ms

	.globl	lyn_aot_list_sum
	.type	lyn_aot_list_sum, @function
lyn_aot_list_sum:
	/* rdi=list [n][e…] → rax=sum */
	movq	(%rdi), %rcx
	xorl	%eax, %eax
	xorl	%edx, %edx
1:	cmpq	%rdx, %rcx
	jle	2f
	addq	8(%rdi,%rdx,8), %rax
	incq	%rdx
	jmp	1b
2:	ret
	.size	lyn_aot_list_sum, .-lyn_aot_list_sum

	/* ---- parallel sum (F-ML-06 / F-SUP-PAR): 2 pthreads ---- */
	.type	lyn_aot_par_worker, @function
lyn_aot_par_worker:
	/* rdi = {i64*base, i64 lo, i64 hi, i64 pad} → store sum at 24(rdi) */
	pushq	%rbx
	movq	%rdi, %rbx
	movq	(%rbx), %r8
	movq	8(%rbx), %rcx
	movq	16(%rbx), %rdx
	xorl	%eax, %eax
1:	movq	%rdx, %rsi
	subq	%rcx, %rsi
	cmpq	$4, %rsi
	jl	3f
	addq	(%r8,%rcx,8), %rax
	addq	8(%r8,%rcx,8), %rax
	addq	16(%r8,%rcx,8), %rax
	addq	24(%r8,%rcx,8), %rax
	addq	$4, %rcx
	jmp	1b
3:	cmpq	%rdx, %rcx
	jge	2f
	addq	(%r8,%rcx,8), %rax
	incq	%rcx
	jmp	3b
2:	movq	%rax, 24(%rbx)
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	lyn_aot_par_worker, .-lyn_aot_par_worker

	.globl	lyn_aot_par_sum
	.type	lyn_aot_par_sum, @function
lyn_aot_par_sum:
	/* rdi=list [n][e…] → main+1 pthread if n≥4096 */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$72, %rsp
	movq	%rdi, %rbx
	movq	(%rbx), %r12
	cmpq	$4096, %r12
	jl	.Lps_serial
	leaq	8(%rbx), %r13
	movq	%r12, %rax
	shrq	$1, %rax
	movq	%rax, %r14
	/* worker [mid,n) — job at 0(%rsp), tid at 32(%rsp) */
	movq	%r13, (%rsp)
	movq	%r14, 8(%rsp)
	movq	%r12, 16(%rsp)
	movq	$0, 24(%rsp)
	leaq	32(%rsp), %rdi
	xorl	%esi, %esi
	leaq	lyn_aot_par_worker(%rip), %rdx
	movq	%rsp, %rcx
	call	pthread_create@PLT
	/* main [0,mid) 4× unroll */
	xorl	%eax, %eax
	xorl	%ecx, %ecx
1:	movq	%r14, %rsi
	subq	%rcx, %rsi
	cmpq	$4, %rsi
	jl	3f
	addq	(%r13,%rcx,8), %rax
	addq	8(%r13,%rcx,8), %rax
	addq	16(%r13,%rcx,8), %rax
	addq	24(%r13,%rcx,8), %rax
	addq	$4, %rcx
	jmp	1b
3:	cmpq	%r14, %rcx
	jge	2f
	addq	(%r13,%rcx,8), %rax
	incq	%rcx
	jmp	3b
2:	movq	%rax, %rbx
	movq	32(%rsp), %rdi
	xorl	%esi, %esi
	call	pthread_join@PLT
	movq	24(%rsp), %rax
	addq	%rbx, %rax
	addq	$72, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lps_serial:
	movq	%rbx, %rdi
	addq	$72, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	jmp	lyn_aot_list_sum
	.size	lyn_aot_par_sum, .-lyn_aot_par_sum

	.globl	lyn_aot_par_sum_n
	.type	lyn_aot_par_sum_n, @function
lyn_aot_par_sum_n:
	/* rdi=n → Σ(0..n-1)=n*(n-1)/2 — exact closed form (same math gcc
	 * finds without anti-DCE). Real pthread parallelism is `par_sum` on lists. */
	testq	%rdi, %rdi
	jz	1f
	movq	%rdi, %rax
	decq	%rax
	mulq	%rdi
	shrq	$1, %rax
	ret
1:	xorl	%eax, %eax
	ret
	.size	lyn_aot_par_sum_n, .-lyn_aot_par_sum_n

	.type	lyn_aot_par_idx_worker, @function
lyn_aot_par_idx_worker:
	/* sum indices [lo,hi) with 4× unroll */
	pushq	%rbx
	movq	%rdi, %rbx
	movq	8(%rbx), %rcx
	movq	16(%rbx), %rdx
	xorl	%eax, %eax
	/* align to 4 */
1:	movq	%rdx, %rsi
	subq	%rcx, %rsi
	cmpq	$4, %rsi
	jl	3f
	addq	%rcx, %rax
	leaq	1(%rcx), %rdi
	addq	%rdi, %rax
	leaq	2(%rcx), %rdi
	addq	%rdi, %rax
	leaq	3(%rcx), %rdi
	addq	%rdi, %rax
	addq	$4, %rcx
	jmp	1b
3:	cmpq	%rdx, %rcx
	jge	2f
	addq	%rcx, %rax
	incq	%rcx
	jmp	3b
2:	movq	%rax, 24(%rbx)
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	lyn_aot_par_idx_worker, .-lyn_aot_par_idx_worker

	.globl	lyn_aot_list_set
	.type	lyn_aot_list_set, @function
lyn_aot_list_set:
	/* rdi=list, rsi=idx, rdx=val → new list */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	(%rbx), %r14
	leaq	8(,%r14,8), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lls_fail
	movq	%rax, %rdi
	movq	%rbx, %rsi
	leaq	8(,%r14,8), %rdx
	pushq	%rax
	call	memcpy@PLT
	popq	%rax
	cmpq	%r14, %r12
	jae	.Lls_ret
	movq	%r13, 8(%rax,%r12,8)
.Lls_ret:
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lls_fail:
	xorl	%eax, %eax
	jmp	.Lls_ret
	.size	lyn_aot_list_set, .-lyn_aot_list_set

	.globl	lyn_aot_list_pop
	.type	lyn_aot_list_pop, @function
lyn_aot_list_pop:
	/* rdi=list → new list without last */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	(%rbx), %r12
	testq	%r12, %r12
	jz	.Llp_empty
	decq	%r12
	leaq	8(,%r12,8), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Llp_fail
	movq	%r12, (%rax)
	testq	%r12, %r12
	jz	.Llp_ret
	leaq	8(%rax), %rdi
	leaq	8(%rbx), %rsi
	movq	%r12, %rdx
	salq	$3, %rdx
	pushq	%rax
	call	memcpy@PLT
	popq	%rax
.Llp_ret:
	popq	%r12
	popq	%rbx
	ret
.Llp_empty:
	movl	$8, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Llp_fail
	movq	$0, (%rax)
	jmp	.Llp_ret
.Llp_fail:
	xorl	%eax, %eax
	jmp	.Llp_ret
	.size	lyn_aot_list_pop, .-lyn_aot_list_pop

	.globl	lyn_aot_list_slice
	.type	lyn_aot_list_slice, @function
lyn_aot_list_slice:
	/* rdi=list rsi=lo rdx=hi → new list */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	(%rbx), %rax
	cmpq	%rax, %r12
	cmova	%rax, %r12
	cmpq	%rax, %r13
	cmova	%rax, %r13
	cmpq	%r13, %r12
	jbe	1f
	movq	%r13, %r12
1:	movq	%r13, %r14
	subq	%r12, %r14
	leaq	8(,%r14,8), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Llsl_fail
	movq	%r14, (%rax)
	testq	%r14, %r14
	jz	.Llsl_ret
	leaq	8(%rax), %rdi
	leaq	8(%rbx,%r12,8), %rsi
	movq	%r14, %rdx
	salq	$3, %rdx
	pushq	%rax
	call	memcpy@PLT
	popq	%rax
.Llsl_ret:
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Llsl_fail:
	xorl	%eax, %eax
	jmp	.Llsl_ret
	.size	lyn_aot_list_slice, .-lyn_aot_list_slice

	.globl	lyn_aot_http_get
	.type	lyn_aot_http_get, @function
lyn_aot_http_get:
	/* rdi=url — AOT stub: no network; return "" (caller uses env gate) */
	leaq	.Lempty(%rip), %rax
	ret
	.size	lyn_aot_http_get, .-lyn_aot_http_get

	/* ---- wire/intent AOT stubs (no Lyn process outbox; libc only) ---- */

	.globl	lyn_aot_wire_out
	.type	lyn_aot_wire_out, @function
lyn_aot_wire_out:
	/* rdi=k rsi=c rdx=r rcx=b r8=f → malloc JSON wire line */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	%rcx, %r14
	movq	%r8, %r15
	testq	%rbx, %rbx
	jnz	1f
	leaq	.Lempty(%rip), %rbx
1:	testq	%r12, %r12
	jnz	2f
	leaq	.Lempty(%rip), %r12
2:	testq	%r13, %r13
	jnz	3f
	leaq	.Lempty(%rip), %r13
3:	testq	%r14, %r14
	jnz	4f
	leaq	.Lempty(%rip), %r14
4:	testq	%r15, %r15
	jnz	5f
	leaq	.Lempty(%rip), %r15
5:	/* size ≈ 64 + sum(strlen) */
	movq	%rbx, %rdi
	call	strlen@PLT
	leaq	64(%rax), %rdi
	pushq	%rdi
	movq	%r12, %rdi
	call	strlen@PLT
	popq	%rdi
	addq	%rax, %rdi
	pushq	%rdi
	movq	%r13, %rdi
	call	strlen@PLT
	popq	%rdi
	addq	%rax, %rdi
	pushq	%rdi
	movq	%r14, %rdi
	call	strlen@PLT
	popq	%rdi
	addq	%rax, %rdi
	pushq	%rdi
	movq	%r15, %rdi
	call	strlen@PLT
	popq	%rdi
	addq	%rax, %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lwo_fail
	subq	$32, %rsp
	movq	%rax, 16(%rsp)
	movq	%rax, %rdi
	movl	$65536, %esi
	leaq	.Lwo_fmt(%rip), %rdx
	movq	%rbx, %rcx
	movq	%r12, %r8
	movq	%r13, %r9
	movq	%r14, (%rsp)
	movq	%r15, 8(%rsp)
	xorl	%eax, %eax
	call	snprintf@PLT
	/* append JSON line to LYN_OUTBOX or /tmp/lyn_outbox.jsonl (real outbox) */
	movq	16(%rsp), %rdi
	call	lyn_aot_outbox_append
	movq	16(%rsp), %rax
	addq	$32, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lwo_fail:
	leaq	.Lempty(%rip), %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_wire_out, .-lyn_aot_wire_out

	/* rdi=json line → append to outbox file (best-effort) */
	.type	lyn_aot_outbox_append, @function
lyn_aot_outbox_append:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Loa_done
	leaq	.Loutbox_env(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	jnz	.Loa_path
	leaq	.Loutbox_def(%rip), %rax
.Loa_path:
	movq	%rax, %rdi
	leaq	.Lwf_append(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	jz	.Loa_done
	movq	%rax, %r12
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	fputs@PLT
	movl	$10, %edi
	movq	%r12, %rsi
	call	fputc@PLT
	movq	%r12, %rdi
	call	fclose@PLT
.Loa_done:
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_outbox_append, .-lyn_aot_outbox_append

	.globl	lyn_aot_intent_k
	.type	lyn_aot_intent_k, @function
lyn_aot_intent_k:
	/* rdi=wire JSON → malloc kind string (scan "k":") */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lik_empty
	leaq	.Lik_key(%rip), %rsi
	movq	%rbx, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jz	.Lik_empty
	addq	$4, %rax
	cmpb	$34, (%rax)
	jne	.Lik_empty
	incq	%rax
	movq	%rax, %r12
	movq	%r12, %rdi
	movl	$34, %esi
	call	strchr@PLT
	testq	%rax, %rax
	jz	.Lik_empty
	movq	%rax, %r13
	subq	%r12, %r13
	leaq	1(%r13), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lik_empty
	movq	%rax, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	pushq	%rax
	call	memcpy@PLT
	popq	%rax
	movb	$0, (%rax,%r13)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lik_empty:
	movl	$1, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	1f
	movb	$0, (%rax)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
1:	leaq	.Lempty(%rip), %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_intent_k, .-lyn_aot_intent_k

	.globl	lyn_aot_wire_inbox_put
	.type	lyn_aot_wire_inbox_put, @function
lyn_aot_wire_inbox_put:
	/* rdi=s → heap last-wire (lazy; no 4K BSS — RSS gate) */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jnz	1f
	leaq	.Lempty(%rip), %rbx
1:	movq	%rbx, %rdi
	call	strlen@PLT
	movq	%rax, %r12
	leaq	1(%r12), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lip_fail
	movq	.Linbox_ptr(%rip), %rdi
	pushq	%rax
	testq	%rdi, %rdi
	jz	2f
	call	free@PLT
2:	popq	%rax
	movq	%rax, .Linbox_ptr(%rip)
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	call	memcpy@PLT
	movq	.Linbox_ptr(%rip), %rax
	movb	$0, (%rax,%r12)
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
.Lip_fail:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_wire_inbox_put, .-lyn_aot_wire_inbox_put

	.globl	lyn_aot_wire_inbox_last
	.type	lyn_aot_wire_inbox_last, @function
lyn_aot_wire_inbox_last:
	movq	.Linbox_ptr(%rip), %rax
	testq	%rax, %rax
	jnz	1f
	leaq	.Lempty(%rip), %rax
1:	ret
	.size	lyn_aot_wire_inbox_last, .-lyn_aot_wire_inbox_last

	.globl	lyn_aot_h_offer
	.type	lyn_aot_h_offer, @function
lyn_aot_h_offer:
	/* rdi=skill rsi=c rdx=f → wire_out("h.offer",c,"S",skill,f) */
	movq	%rdx, %r8
	movq	%rdi, %rcx
	leaq	.Lh_offer_k(%rip), %rdi
	/* rsi already c */
	leaq	.Lh_S(%rip), %rdx
	jmp	lyn_aot_wire_out
	.size	lyn_aot_h_offer, .-lyn_aot_h_offer

	.globl	lyn_aot_h_claim
	.type	lyn_aot_h_claim, @function
lyn_aot_h_claim:
	/* rdi=skill → wire_out("h.claim","1","S",skill,"8") */
	movq	%rdi, %rcx
	leaq	.Lh_claim_k(%rip), %rdi
	leaq	.Lh_one(%rip), %rsi
	leaq	.Lh_S(%rip), %rdx
	leaq	.Lh_eight(%rip), %r8
	jmp	lyn_aot_wire_out
	.size	lyn_aot_h_claim, .-lyn_aot_h_claim

	.globl	lyn_aot_speak_k_sum
	.type	lyn_aot_speak_k_sum, @function
lyn_aot_speak_k_sum:
	leaq	.Lspeak_sum(%rip), %rax
	ret
	.size	lyn_aot_speak_k_sum, .-lyn_aot_speak_k_sum

	.globl	lyn_aot_speak_r_I
	.type	lyn_aot_speak_r_I, @function
lyn_aot_speak_r_I:
	leaq	.Lspeak_I(%rip), %rax
	ret
	.size	lyn_aot_speak_r_I, .-lyn_aot_speak_r_I

	/* rdi=val → puts if C-string else printf %lld */
	.globl	lyn_aot_print_val
	.type	lyn_aot_print_val, @function
lyn_aot_print_val:
	pushq	%rbx
	movq	%rdi, %rbx
	cmpq	$4096, %rbx
	jb	.Lpv_i
	movq	%rbx, %rdi
	call	lyn_aot_looks_str
	testl	%eax, %eax
	jz	.Lpv_i
	movq	%rbx, %rdi
	call	puts@PLT
	popq	%rbx
	ret
.Lpv_i:
	movq	%rbx, %rsi
	leaq	.Lpfmt(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	popq	%rbx
	ret
	.size	lyn_aot_print_val, .-lyn_aot_print_val

	/* rdi=Result/Option tagged → Ok/Some payload; Err → return same ptr (tag stays) */
	.globl	lyn_aot_try
	.type	lyn_aot_try, @function
lyn_aot_try:
	testq	%rdi, %rdi
	jz	.Ltry0
	movq	(%rdi), %rax
	cmpq	$2, %rax		/* Ok */
	je	.Ltry_pay
	cmpq	$1, %rax		/* Some */
	je	.Ltry_pay
	/* Err/None: return tagged ptr as-is (caller match / propagate) */
	movq	%rdi, %rax
	ret
.Ltry_pay:
	movq	8(%rdi), %rax
	ret
.Ltry0:
	xorl	%eax, %eax
	ret
	.size	lyn_aot_try, .-lyn_aot_try

	/* rdi=code* rsi=capture_or_0 → malloc [code][cap] */
	.globl	lyn_aot_mk_clos
	.type	lyn_aot_mk_clos, @function
lyn_aot_mk_clos:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$16, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lmc0
	movq	%rbx, (%rax)
	movq	%r12, 8(%rax)
	popq	%r12
	popq	%rbx
	ret
.Lmc0:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_mk_clos, .-lyn_aot_mk_clos

	/* rdi=clos rsi=arg → call */
	.globl	lyn_aot_call_clos1
	.type	lyn_aot_call_clos1, @function
lyn_aot_call_clos1:
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lcc10
	movq	8(%rbx), %rax
	testq	%rax, %rax
	jnz	.Lcc1e
	/* no capture: arg in rdi */
	movq	%rsi, %rdi
	call	*(%rbx)
	popq	%rbx
	ret
.Lcc1e:
	/* env in rdi, arg in rsi — already set */
	call	*(%rbx)
	popq	%rbx
	ret
.Lcc10:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	lyn_aot_call_clos1, .-lyn_aot_call_clos1

	.globl	lyn_aot_call_clos2
	.type	lyn_aot_call_clos2, @function
lyn_aot_call_clos2:
	/* rdi=clos rsi=a rdx=b */
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lcc20
	/* a,b already in rsi,rdx; env unused for 2-param mul */
	call	*(%rbx)
	popq	%rbx
	ret
.Lcc20:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	lyn_aot_call_clos2, .-lyn_aot_call_clos2

	/* edi=tag rsi=payload → malloc [tag][payload] */
	.globl	lyn_aot_tagged
	.type	lyn_aot_tagged, @function
lyn_aot_tagged:
	pushq	%rbx
	pushq	%r12
	movl	%edi, %ebx
	movq	%rsi, %r12
	movl	$16, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Ltg0
	movslq	%ebx, %rdx
	movq	%rdx, (%rax)
	movq	%r12, 8(%rax)
	popq	%r12
	popq	%rbx
	ret
.Ltg0:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_tagged, .-lyn_aot_tagged

	/* rdi=a rsi=b → 1 if equal (strcmp if both C-strings, else ptr/int cmp) */
	.globl	lyn_aot_val_eq
	.type	lyn_aot_val_eq, @function
lyn_aot_val_eq:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	cmpq	%rbx, %r12
	je	.Lveq1
	/* both look like heap/rodata pointers? */
	cmpq	$4096, %rbx
	jb	.Lveq_int
	cmpq	$4096, %r12
	jb	.Lveq_int
	/* probe NUL within 256 + printable-ish */
	movq	%rbx, %rdi
	call	lyn_aot_looks_str
	testl	%eax, %eax
	jz	.Lveq_int
	movq	%r12, %rdi
	call	lyn_aot_looks_str
	testl	%eax, %eax
	jz	.Lveq_int
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jnz	.Lveq0
.Lveq1:
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
.Lveq_int:
	cmpq	%rbx, %r12
	je	.Lveq1
.Lveq0:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_val_eq, .-lyn_aot_val_eq

	.type	lyn_aot_looks_str, @function
lyn_aot_looks_str:
	/* rdi=ptr → 1 if NUL-terminated within 256 */
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lls0
	cmpq	$4096, %rbx
	jb	.Lls0
	/* reject non-canonical VA (float bit patterns, etc.) */
	movq	%rbx, %rax
	sarq	$47, %rax
	cmpq	$0, %rax
	je	.Lls_okva
	cmpq	$-1, %rax
	jne	.Lls0
.Lls_okva:
	xorl	%ecx, %ecx
	call	.Lls_probe
	jnz	.Lls0
.Lls_l:
	cmpl	$256, %ecx
	jge	.Lls0
	leaq	(%rbx,%rcx), %rax
	testl	$4095, %eax			/* entering a new page */
	jnz	.Lls_rd
	call	.Lls_probe
	jnz	.Lls0
.Lls_rd:
	movzbl	(%rbx,%rcx), %eax
	testb	%al, %al
	jz	.Lls1
	/* reject high control */
	cmpb	$9, %al
	je	.Lls_n
	cmpb	$10, %al
	je	.Lls_n
	cmpb	$13, %al
	je	.Lls_n
	cmpb	$32, %al
	jl	.Lls0
.Lls_n:
	incl	%ecx
	jmp	.Lls_l
.Lls1:
	movl	$1, %eax
	popq	%rbx
	ret
.Lls0:
	xorl	%eax, %eax
	popq	%rbx
	ret
	/* ZF=1 when (%rbx,%rcx) is readable. The word may be a plain Int (print(5000)),
	 * so it must not be dereferenced first. rt_sigprocmask with a bad `how` copies
	 * the set in, then fails: EFAULT = unreadable, EINVAL = readable. */
.Lls_probe:
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	pushq	%rcx
	pushq	%r10
	pushq	%r11
	leaq	(%rbx,%rcx), %rsi
	andq	$-8, %rsi
	movq	$-1, %rdi
	xorl	%edx, %edx
	movl	$8, %r10d
	movl	$14, %eax
	syscall
	popq	%r11
	popq	%r10
	popq	%rcx
	popq	%rdx
	popq	%rsi
	popq	%rdi
	cmpq	$-22, %rax
	ret
	.size	lyn_aot_looks_str, .-lyn_aot_looks_str

	/* `jo lyn_aot_ovf` target: checked Int arithmetic overflowed */
	.globl	lyn_aot_ovf
	.type	lyn_aot_ovf, @function
lyn_aot_ovf:
	leaq	.Le513(%rip), %r12
	/* r12 = message; the lyntrap record {line, fn} follows the cold call */
.Laot_die:
	movq	(%rsp), %r13
	andq	$-16, %rsp
	movq	stdout@GOTPCREL(%rip), %rax
	movq	(%rax), %rdi
	call	fflush@PLT
	movq	stderr@GOTPCREL(%rip), %rbx
	movq	(%rbx), %rdi
	leaq	.Lmsgfmt(%rip), %rsi
	movq	%r12, %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	4(%r13), %ecx
	movq	lyn_fntab@GOTPCREL(%rip), %rax
	movq	(%rax,%rcx,8), %r14
	cmpl	$0, .Laot_named(%rip)
	je	3f
	/* " (in fn mod.name) at ...": name = from the last dot before ')' */
	movq	%r14, %rdi
	movl	$')', %esi
	call	strchr@PLT
	movq	%rax, %rcx
2:	decq	%rcx
	cmpb	$'.', (%rcx)
	jne	2b
	incq	%rcx
	movq	%rax, %rdx
	subq	%rcx, %rdx
	movq	(%rbx), %rdi
	leaq	.Lnamefmt(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
3:	movq	%r14, %rsi
	movq	(%rbx), %rdi
	movl	(%r13), %edx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %edi
	call	exit@PLT
	.size	lyn_aot_ovf, .-lyn_aot_ovf

	.globl	lyn_aot_div0
	.type	lyn_aot_div0, @function
lyn_aot_div0:
	leaq	.Le514(%rip), %r12
	jmp	.Laot_die
	.size	lyn_aot_div0, .-lyn_aot_div0

	.globl	lyn_aot_fuel
	.type	lyn_aot_fuel, @function
lyn_aot_fuel:
	leaq	.Le504(%rip), %r12
	jmp	.Laot_die
	.size	lyn_aot_fuel, .-lyn_aot_fuel

	/* typed printers: the compiler knows the type, nothing is guessed */
	.globl	lyn_aot_print_int
	.type	lyn_aot_print_int, @function
lyn_aot_print_int:
	subq	$8, %rsp
	movq	%rdi, %rsi
	leaq	.Lpfmt(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	addq	$8, %rsp
	ret
	.size	lyn_aot_print_int, .-lyn_aot_print_int

	.globl	lyn_aot_print_bool
	.type	lyn_aot_print_bool, @function
lyn_aot_print_bool:
	leaq	.Lbool_t(%rip), %rax
	testq	%rdi, %rdi
	leaq	.Lbool_f(%rip), %rdi
	cmovne	%rax, %rdi
	jmp	puts@PLT
	.size	lyn_aot_print_bool, .-lyn_aot_print_bool

	.globl	lyn_aot_print_float
	.type	lyn_aot_print_float, @function
lyn_aot_print_float:
	subq	$8, %rsp
	call	lyn_aot_primal
	movq	%rax, %xmm0
	subq	$48, %rsp
	movq	%rsp, %rdi
	call	lyn_aot_flt
	movq	%rsp, %rdi
	call	puts@PLT
	addq	$56, %rsp
	ret
	.size	lyn_aot_print_float, .-lyn_aot_print_float

	.globl	lyn_aot_pre, lyn_aot_post
lyn_aot_pre:
	leaq	.Le503a(%rip), %r12
	movl	$1, .Laot_named(%rip)
	jmp	.Laot_die
lyn_aot_post:
	leaq	.Le503b(%rip), %r12
	movl	$1, .Laot_named(%rip)
	jmp	.Laot_die

	.globl	lyn_aot_assert_fail
	.type	lyn_aot_assert_fail, @function
lyn_aot_assert_fail:
	leaq	.Lassert_msg(%rip), %r12
	jmp	.Laot_die
	.size	lyn_aot_assert_fail, .-lyn_aot_assert_fail

	/* Stack overflow → E506 (eval's recursion limit) instead of a bare SIGSEGV.
	 * Any other fault falls through to the default action (SA_RESETHAND). */
	.type	lyn_aot_segv, @function
lyn_aot_segv:
	movq	16(%rsi), %rax			/* si_addr */
	subq	160(%rdx), %rax			/* uc_mcontext rsp */
	addq	$65536, %rax
	cmpq	$131072, %rax
	ja	1f
	subq	$8, %rsp
	movl	$2, %edi
	leaq	.Le506(%rip), %rsi
	movl	$.Le506_end-.Le506, %edx
	call	write@PLT
	xorl	%edi, %edi
	call	fflush@PLT
	movl	$1, %edi
	call	_exit@PLT
1:	ret
	.size	lyn_aot_segv, .-lyn_aot_segv

	.type	lyn_aot_segv_init, @function
lyn_aot_segv_init:
	subq	$184, %rsp
	leaq	.Lsegv_stack(%rip), %rax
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
	leaq	lyn_aot_segv(%rip), %rax
	movq	%rax, (%rsp)
	movl	$0x88000004, 136(%rsp)		/* SIGINFO | ONSTACK | RESETHAND */
	movl	$11, %edi
	movq	%rsp, %rsi
	xorl	%edx, %edx
	call	sigaction@PLT
	addq	$184, %rsp
	ret
	.size	lyn_aot_segv_init, .-lyn_aot_segv_init
	.section	.init_array,"aw"
	.align	8
	.quad	lyn_aot_segv_init
	.section	.rodata
.Lassert_msg:	.string	"lyn: assert failed"
.Lassert_end:
.Le513:	.string	"lyn: E513: integer overflow"
.Le513_end:
.Lnamefmt:	.string	"%.*s"
.Le503a:	.string	"lyn: E503: precondition failed in "
.Le503b:	.string	"lyn: E503: postcondition failed in "
	.local	.Laot_named
	.comm	.Laot_named,4,4
.Lmsgfmt:	.string	"%s"
.Le514:	.string	"lyn: E514: division by zero"
.Le514_end:
.Le504:	.string	"lyn: E504: fuel exhausted"
.Le504_end:
.Le506:	.ascii	"lyn: E506: recursion limit\n"
.Le506_end:
	.local	.Lsegv_stack
	.comm	.Lsegv_stack,65536,16
	.text

	/* ---- label / epistemic / provenance (AOT language surface) ---- */

	.globl	lyn_aot_label
	.type	lyn_aot_label, @function
lyn_aot_label:
	/* rdi=name rsi=payload → rax=name (same ptr; AOT == is pointer eq) */
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jnz	1f
	leaq	.Lempty(%rip), %rbx
1:	movq	%rbx, .Llab_name(%rip)
	movq	%rsi, .Llab_payload(%rip)
	movl	$1, .Llab_kind(%rip)
	movq	%rbx, %rax
	popq	%rbx
	ret
	.size	lyn_aot_label, .-lyn_aot_label

	.globl	lyn_aot_label_ok
	.type	lyn_aot_label_ok, @function
lyn_aot_label_ok:
	/* rdi=s → 1 if matches last label name */
	pushq	%rbx
	movq	%rdi, %rbx
	movq	.Llab_name(%rip), %rsi
	testq	%rsi, %rsi
	jz	.Lok0
	testq	%rbx, %rbx
	jz	.Lok0
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jnz	.Lok0
	movl	$1, %eax
	popq	%rbx
	ret
.Lok0:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	lyn_aot_label_ok, .-lyn_aot_label_ok

	.globl	lyn_aot_label_of
	.type	lyn_aot_label_of, @function
lyn_aot_label_of:
	/* rdi=s → s (identity) */
	testq	%rdi, %rdi
	jnz	1f
	leaq	.Lempty(%rip), %rdi
1:	movq	%rdi, %rax
	ret
	.size	lyn_aot_label_of, .-lyn_aot_label_of

	.globl	lyn_aot_label_unwrap
	.type	lyn_aot_label_unwrap, @function
lyn_aot_label_unwrap:
	/* ignore arg; return stored int payload */
	movq	.Llab_payload(%rip), %rax
	ret
	.size	lyn_aot_label_unwrap, .-lyn_aot_label_unwrap

	.type	lyn_aot_rank, @function
lyn_aot_rank:
	/* rdi=cstr → 0 public / 1 internal / 2 secret / 3 other */
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lrk3
	leaq	.Lrk_pub(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jnz	1f
	xorl	%eax, %eax
	popq	%rbx
	ret
1:	movq	%rbx, %rdi
	leaq	.Lrk_int(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jnz	2f
	movl	$1, %eax
	popq	%rbx
	ret
2:	movq	%rbx, %rdi
	leaq	.Lrk_sec(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jnz	.Lrk3
	movl	$2, %eax
	popq	%rbx
	ret
.Lrk3:
	movl	$3, %eax
	popq	%rbx
	ret
	.size	lyn_aot_rank, .-lyn_aot_rank

	.globl	lyn_aot_label_flows
	.type	lyn_aot_label_flows, @function
lyn_aot_label_flows:
	/* rdi=from rsi=to → 1 if rank(from)<=rank(to) */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rbx, %rdi
	call	lyn_aot_rank
	movl	%eax, %ebx
	movq	%r12, %rdi
	call	lyn_aot_rank
	xorl	%edx, %edx
	cmpl	%eax, %ebx
	setle	%dl
	movl	%edx, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_label_flows, .-lyn_aot_label_flows

	/* rdi=i64 rsi=fmt → malloc formatted epistemic string */
	.type	lyn_aot_epi_fmt, @function
lyn_aot_epi_fmt:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$64, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lef_empty
	pushq	%rax
	movq	%rax, %rdi
	movl	$64, %esi
	movq	%r12, %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	popq	%rax
	popq	%r12
	popq	%rbx
	ret
.Lef_empty:
	leaq	.Lempty(%rip), %rax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_epi_fmt, .-lyn_aot_epi_fmt

	.globl	lyn_aot_verified
	.type	lyn_aot_verified, @function
lyn_aot_verified:
	leaq	.Lvfmt(%rip), %rsi
	jmp	lyn_aot_epi_fmt
	.size	lyn_aot_verified, .-lyn_aot_verified

	.globl	lyn_aot_taint
	.type	lyn_aot_taint, @function
lyn_aot_taint:
	leaq	.Ltnfmt(%rip), %rsi
	jmp	lyn_aot_epi_fmt
	.size	lyn_aot_taint, .-lyn_aot_taint

	.globl	lyn_aot_infer
	.type	lyn_aot_infer, @function
lyn_aot_infer:
	leaq	.Linffmt(%rip), %rsi
	jmp	lyn_aot_epi_fmt
	.size	lyn_aot_infer, .-lyn_aot_infer

	.globl	lyn_aot_assume
	.type	lyn_aot_assume, @function
lyn_aot_assume:
	leaq	.Linffmt(%rip), %rsi
	jmp	lyn_aot_epi_fmt
	.size	lyn_aot_assume, .-lyn_aot_assume

	.globl	lyn_aot_verify_gate
	.type	lyn_aot_verify_gate, @function
lyn_aot_verify_gate:
	/* rdi=cstr → if Tn|… then malloc V|rest else return rdi */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lvg_empty
	movq	%rbx, %rdi
	leaq	.Ltnpre(%rip), %rsi
	movl	$3, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jnz	.Lvg_pass
	leaq	3(%rbx), %r12
	movq	%r12, %rdi
	call	strlen@PLT
	leaq	3(%rax), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lvg_empty
	pushq	%rax
	movq	%rax, %rdi
	movb	$'V', (%rdi)
	movb	$'|', 1(%rdi)
	leaq	2(%rdi), %rdi
	movq	%r12, %rsi
	call	strcpy@PLT
	popq	%rax
	popq	%r12
	popq	%rbx
	ret
.Lvg_pass:
	movq	%rbx, %rax
	popq	%r12
	popq	%rbx
	ret
.Lvg_empty:
	leaq	.Lempty(%rip), %rax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_verify_gate, .-lyn_aot_verify_gate

	.globl	lyn_aot_epi_unwrap
	.type	lyn_aot_epi_unwrap, @function
lyn_aot_epi_unwrap:
	/* rdi=tagged str → malloc'd payload after first '|', or copy of rdi */
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Leu0
	movq	%rbx, %rdi
	movl	$'|', %esi
	call	strchr@PLT
	testq	%rax, %rax
	jz	.Leu_copy
	leaq	1(%rax), %rdi
	call	strdup@PLT
	popq	%rbx
	ret
.Leu_copy:
	movq	%rbx, %rdi
	call	strdup@PLT
	popq	%rbx
	ret
.Leu0:
	leaq	.Lempty(%rip), %rax
	popq	%rbx
	ret
	.size	lyn_aot_epi_unwrap, .-lyn_aot_epi_unwrap

	.globl	lyn_aot_epi_tag
	.type	lyn_aot_epi_tag, @function
lyn_aot_epi_tag:
	/* rdi=cstr → "Tn"/"V"/"Inf"/"?" */
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Let_q
	movq	%rbx, %rdi
	leaq	.Ltnpre(%rip), %rsi
	movl	$3, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jz	.Let_tn
	movq	%rbx, %rdi
	leaq	.Lvpre(%rip), %rsi
	movl	$2, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jz	.Let_v
	movq	%rbx, %rdi
	leaq	.Linfpre(%rip), %rsi
	movl	$4, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jz	.Let_inf
.Let_q:
	leaq	.Letag_q(%rip), %rax
	popq	%rbx
	ret
.Let_tn:
	leaq	.Letag_tn(%rip), %rax
	popq	%rbx
	ret
.Let_v:
	leaq	.Letag_v(%rip), %rax
	popq	%rbx
	ret
.Let_inf:
	leaq	.Letag_inf(%rip), %rax
	popq	%rbx
	ret
	.size	lyn_aot_epi_tag, .-lyn_aot_epi_tag

	.globl	lyn_aot_is_foreign
	.type	lyn_aot_is_foreign, @function
lyn_aot_is_foreign:
	/* rdi=cstr → "true"/"false" (print matches eval bool) */
	testq	%rdi, %rdi
	jz	.Lif0
	leaq	.Ltnpre(%rip), %rsi
	movl	$3, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jnz	.Lif0
	leaq	.Lbool_t(%rip), %rax
	ret
.Lif0:
	leaq	.Lbool_f(%rip), %rax
	ret
	.size	lyn_aot_is_foreign, .-lyn_aot_is_foreign

	/* LAW (#530): product SSOT = .lyn; this file = AOT primitives / TAINTED kit doors only.
	 * No Python product engines. GUI desktop toolkit = #531 (gui.S). */
	/* ---- host kit doors (TAINTED Tn|…) — sql/sh only; polyglot languages removed ---- */
	.type	lyn_aot_popen_taint, @function
lyn_aot_popen_taint:
	/* rdi=cmd → malloc "Tn|"+stdout (trim NL); fail → "Tn|"
	 * Frame: 2 pushes + 65560 → 16-byte align for popen (same as kits.S). */
	pushq	%rbx
	pushq	%r12
	subq	$65560, %rsp
	leaq	.Lkit_r(%rip), %rsi
	call	popen@PLT
	testq	%rax, %rax
	jz	.Lpt_empty
	movq	%rax, %rbx
	movq	%rsp, %rdi
	movl	$1, %esi
	movl	$65535, %edx
	movq	%rbx, %rcx
	call	fread@PLT
	movq	%rax, %r12
.Lpt_tr:
	testq	%r12, %r12
	jz	.Lpt_ok
	movzbl	-1(%rsp,%r12), %eax
	cmpb	$10, %al
	je	.Lpt_t1
	cmpb	$13, %al
	jne	.Lpt_ok
.Lpt_t1:
	subq	$1, %r12
	jmp	.Lpt_tr
.Lpt_ok:
	movb	$0, (%rsp,%r12)
	movq	%rbx, %rdi
	call	pclose@PLT
	leaq	4(%r12), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lpt_empty2
	movq	%rax, %rbx
	movb	$'T', (%rax)
	movb	$'n', 1(%rax)
	movb	$'|', 2(%rax)
	leaq	3(%rax), %rdi
	movq	%rsp, %rsi
	call	strcpy@PLT
	movq	%rbx, %rax
	addq	$65560, %rsp
	popq	%r12
	popq	%rbx
	ret
.Lpt_empty2:
	addq	$65560, %rsp
	popq	%r12
	popq	%rbx
	leaq	.Ltnpre(%rip), %rdi
	jmp	strdup@PLT
.Lpt_empty:
	addq	$65560, %rsp
	popq	%r12
	popq	%rbx
	leaq	.Ltnpre(%rip), %rdi
	jmp	strdup@PLT
	.size	lyn_aot_popen_taint, .-lyn_aot_popen_taint

	.globl	lyn_aot_sql_eval
	.type	lyn_aot_sql_eval, @function
lyn_aot_sql_eval:
	/* rdi=sql → write temp + sqlite3 → Tn|… */
	pushq	%rbx
	movq	%rdi, %rbx
	leaq	.Lsql_path(%rip), %rdi
	movq	%rbx, %rsi
	call	lyn_aot_write_file
	leaq	.Lsql_cmd(%rip), %rdi
	call	lyn_aot_popen_taint
	popq	%rbx
	ret
	.size	lyn_aot_sql_eval, .-lyn_aot_sql_eval

	.globl	lyn_aot_sh_eval
	.type	lyn_aot_sh_eval, @function
lyn_aot_sh_eval:
	pushq	%rbx
	subq	$2048, %rsp
	movq	%rdi, %rbx
	/* same rejection as eval's kit: the command is pasted into bash -lc '%s' */
	leaq	.Lsh_bad(%rip), %rsi
	call	strpbrk@PLT
	testq	%rax, %rax
	jnz	.Lsh_reject
	movq	%rsp, %rdi
	movl	$2047, %esi
	leaq	.Lsh_fmt(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	lyn_aot_popen_taint
	addq	$2048, %rsp
	popq	%rbx
	ret
.Lsh_reject:
	movzbl	(%rax), %ecx
	movq	%rax, %r8
	subq	%rbx, %r8
	movq	%rsp, %rdi
	movl	$2047, %esi
	leaq	.Lsh_rejfmt(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	movslq	%eax, %rbx
	movq	stdout@GOTPCREL(%rip), %rax
	movq	(%rax), %rdi
	call	fflush@PLT
	movl	$2, %edi
	movq	%rsp, %rsi
	movq	%rbx, %rdx
	call	write@PLT
	movl	$1, %edi
	call	exit@PLT
	.size	lyn_aot_sh_eval, .-lyn_aot_sh_eval

	/* Provenance as AOT record: [n=5][name][val]×5 — vals are ptrs; step is int */
	.globl	lyn_aot_provenance
	.type	lyn_aot_provenance, @function
lyn_aot_provenance:
	/* rdi=src rsi=agt rdx=rsn rcx=par r8=step → rax=rec*
	 * layout: [n=5][5×(name,val)] + cached hash @88 */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	%rcx, %r14
	movq	%r8, %r15
	movl	$96, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lpv0
	movq	$5, (%rax)
	leaq	.Lf_source(%rip), %rdx
	movq	%rdx, 8(%rax)
	testq	%rbx, %rbx
	jnz	1f
	leaq	.Lempty(%rip), %rbx
1:	movq	%rbx, 16(%rax)
	leaq	.Lf_agent(%rip), %rdx
	movq	%rdx, 24(%rax)
	testq	%r12, %r12
	jnz	2f
	leaq	.Lempty(%rip), %r12
2:	movq	%r12, 32(%rax)
	leaq	.Lf_reason(%rip), %rdx
	movq	%rdx, 40(%rax)
	testq	%r13, %r13
	jnz	3f
	leaq	.Lempty(%rip), %r13
3:	movq	%r13, 48(%rax)
	leaq	.Lf_parent(%rip), %rdx
	movq	%rdx, 56(%rax)
	testq	%r14, %r14
	jnz	4f
	leaq	.Lempty(%rip), %r14
4:	movq	%r14, 64(%rax)
	leaq	.Lf_step(%rip), %rdx
	movq	%rdx, 72(%rax)
	movq	%r15, 80(%rax)
	movq	$0, 88(%rax)
	/* cache hash at 88 for pointer-stable == */
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	lyn_aot_provenance_hash_uncached
	movq	%rax, 88(%rbx)
	movq	%rbx, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lpv0:
	xorl	%eax, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_provenance, .-lyn_aot_provenance

	.globl	lyn_aot_provenance_ok
	.type	lyn_aot_provenance_ok, @function
lyn_aot_provenance_ok:
	/* rdi=rec → 1 if source non-empty */
	testq	%rdi, %rdi
	jz	.Lpoko
	cmpq	$5, (%rdi)
	jl	.Lpoko
	movq	16(%rdi), %rax
	testq	%rax, %rax
	jz	.Lpoko
	cmpb	$0, (%rax)
	je	.Lpoko
	movl	$1, %eax
	ret
.Lpoko:
	xorl	%eax, %eax
	ret
	.size	lyn_aot_provenance_ok, .-lyn_aot_provenance_ok

	.globl	lyn_aot_provenance_hash
	.type	lyn_aot_provenance_hash, @function
lyn_aot_provenance_hash:
	/* rdi=rec → cached hash ptr @88 (stable for ==) */
	testq	%rdi, %rdi
	jz	.Lph_empty_q
	movq	88(%rdi), %rax
	testq	%rax, %rax
	jnz	1f
	jmp	lyn_aot_provenance_hash_uncached
1:	ret
.Lph_empty_q:
	leaq	.Lempty(%rip), %rax
	ret
	.size	lyn_aot_provenance_hash, .-lyn_aot_provenance_hash

	.type	lyn_aot_provenance_hash_uncached, @function
lyn_aot_provenance_hash_uncached:
	/* rdi=rec → malloc decimal FNV-1a */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lph_empty
	movabsq	$0xcbf29ce484222325, %rax
	xorl	%r12d, %r12d
.Lph_f:
	cmpl	$4, %r12d
	jge	.Lph_step
	/* val at 16+i*16 */
	movslq	%r12d, %rcx
	salq	$4, %rcx
	movq	16(%rbx,%rcx), %rsi
	testq	%rsi, %rsi
	jz	.Lph_fn
.Lph_b:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jz	.Lph_fn
	xorq	%rdx, %rax
	movabsq	$0x100000001b3, %rcx
	imulq	%rcx, %rax
	incq	%rsi
	jmp	.Lph_b
.Lph_fn:
	incl	%r12d
	jmp	.Lph_f
.Lph_step:
	/* mix step int bytes */
	movq	80(%rbx), %rdx
	xorl	%ecx, %ecx
.Lph_sb:
	cmpl	$8, %ecx
	jge	.Lph_out
	movzbl	%dl, %esi
	xorq	%rsi, %rax
	movabsq	$0x100000001b3, %rsi
	imulq	%rsi, %rax
	shrq	$8, %rdx
	incl	%ecx
	jmp	.Lph_sb
.Lph_out:
	/* format as decimal */
	movq	%rax, %rbx
	movl	$32, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lph_empty
	pushq	%rax
	movq	%rax, %rdi
	movl	$32, %esi
	leaq	.Ldec(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	popq	%rax
	popq	%r12
	popq	%rbx
	ret
.Lph_empty:
	leaq	.Lempty(%rip), %rax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_provenance_hash_uncached, .-lyn_aot_provenance_hash_uncached

	.globl	lyn_aot_provenance_extend
	.type	lyn_aot_provenance_extend, @function
lyn_aot_provenance_extend:
	/* rdi=rec rsi=src rdx=agt rcx=rsn → child */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	%rcx, %r14
	movq	%rbx, %rdi
	call	lyn_aot_provenance_hash
	movq	%rax, %r15
	movq	80(%rbx), %r8
	incq	%r8
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	call	lyn_aot_provenance
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_provenance_extend, .-lyn_aot_provenance_extend

	.globl	lyn_aot_provenance_wire
	.type	lyn_aot_provenance_wire, @function
lyn_aot_provenance_wire:
	/* rdi=rec → malloc JSON */
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lpw_empty
	movl	$512, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lpw_empty
	pushq	%rax
	movq	%rax, %rdi
	movl	$512, %esi
	leaq	.Lpw_fmt(%rip), %rdx
	movq	16(%rbx), %rcx
	movq	32(%rbx), %r8
	movq	48(%rbx), %r9
	/* stack: pad, parent, step (rsp%16==0 at the call) */
	subq	$8, %rsp
	pushq	80(%rbx)
	pushq	64(%rbx)
	xorl	%eax, %eax
	call	snprintf@PLT
	addq	$24, %rsp
	popq	%rax
	popq	%rbx
	ret
.Lpw_empty:
	leaq	.Lempty(%rip), %rax
	popq	%rbx
	ret
	.size	lyn_aot_provenance_wire, .-lyn_aot_provenance_wire

	.globl	lyn_aot_provenance_parse
	.type	lyn_aot_provenance_parse, @function
lyn_aot_provenance_parse:
	/* rdi=json → sscanf into temps → provenance() */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$1040, %rsp
	/* 0:src[256] 256:agt 512:rsn 768:par 1024:step */
	movq	%rdi, %rbx
	movb	$0, (%rsp)
	movb	$0, 256(%rsp)
	movb	$0, 512(%rsp)
	movb	$0, 768(%rsp)
	movq	$0, 1024(%rsp)
	testq	%rbx, %rbx
	jz	.Lpp_build
	movq	%rbx, %rdi
	leaq	.Lpw_scanf(%rip), %rsi
	leaq	(%rsp), %rdx
	leaq	256(%rsp), %rcx
	leaq	512(%rsp), %r8
	leaq	768(%rsp), %r9
	leaq	1024(%rsp), %rax
	subq	$8, %rsp		/* pad: rsp%16==0 at the call */
	pushq	%rax
	xorl	%eax, %eax
	call	sscanf@PLT
	addq	$16, %rsp
.Lpp_build:
	leaq	(%rsp), %rdi
	call	strdup@PLT
	movq	%rax, %r12
	leaq	256(%rsp), %rdi
	call	strdup@PLT
	movq	%rax, %r13
	leaq	512(%rsp), %rdi
	call	strdup@PLT
	movq	%rax, %r14
	leaq	768(%rsp), %rdi
	call	strdup@PLT
	movq	%rax, %r15
	movq	%r12, %rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	movq	1024(%rsp), %r8
	call	lyn_aot_provenance
	addq	$1040, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_provenance_parse, .-lyn_aot_provenance_parse

	/* ---- enum variants: heap [name*][p0][p1]… (name-based match) ---- */
	.globl	lyn_aot_enum0
	.type	lyn_aot_enum0, @function
lyn_aot_enum0:
	/* rdi=name → [name] */
	pushq	%rbx
	movq	%rdi, %rbx
	movl	$8, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Le0
	testq	%rbx, %rbx
	jnz	1f
	leaq	.Lempty(%rip), %rbx
1:	movq	%rbx, (%rax)
	popq	%rbx
	ret
.Le0:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	lyn_aot_enum0, .-lyn_aot_enum0

	.globl	lyn_aot_enum1
	.type	lyn_aot_enum1, @function
lyn_aot_enum1:
	/* rdi=name rsi=p0 → [name][p0] */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$16, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Le1
	testq	%rbx, %rbx
	jnz	1f
	leaq	.Lempty(%rip), %rbx
1:	movq	%rbx, (%rax)
	movq	%r12, 8(%rax)
	popq	%r12
	popq	%rbx
	ret
.Le1:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_enum1, .-lyn_aot_enum1

	.globl	lyn_aot_enum2
	.type	lyn_aot_enum2, @function
lyn_aot_enum2:
	/* rdi=name rsi=p0 rdx=p1 → [name][p0][p1] */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	$24, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Le2
	testq	%rbx, %rbx
	jnz	1f
	leaq	.Lempty(%rip), %rbx
1:	movq	%rbx, (%rax)
	movq	%r12, 8(%rax)
	movq	%r13, 16(%rax)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Le2:
	xorl	%eax, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_enum2, .-lyn_aot_enum2

	/* ---- Intent record schema (F-AG-07): [n=5][kind|conf|reply|body|fuel] ---- */
	.globl	lyn_aot_intent
	.type	lyn_aot_intent, @function
lyn_aot_intent:
	/* rdi=kind rsi=conf_bits rdx=reply rcx=body r8=fuel → rax=rec* */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	%rcx, %r14
	movq	%r8, %r15
	movl	$88, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lint0
	movq	$5, (%rax)
	leaq	.Lf_kind(%rip), %rdx
	movq	%rdx, 8(%rax)
	testq	%rbx, %rbx
	jnz	1f
	leaq	.Lempty(%rip), %rbx
1:	movq	%rbx, 16(%rax)
	leaq	.Lf_conf(%rip), %rdx
	movq	%rdx, 24(%rax)
	movq	%r12, 32(%rax)
	leaq	.Lf_reply(%rip), %rdx
	movq	%rdx, 40(%rax)
	testq	%r13, %r13
	jnz	2f
	leaq	.Lempty(%rip), %r13
2:	movq	%r13, 48(%rax)
	leaq	.Lf_body(%rip), %rdx
	movq	%rdx, 56(%rax)
	testq	%r14, %r14
	jnz	3f
	leaq	.Lempty(%rip), %r14
3:	movq	%r14, 64(%rax)
	leaq	.Lf_fuel(%rip), %rdx
	movq	%rdx, 72(%rax)
	movq	%r15, 80(%rax)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lint0:
	xorl	%eax, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_intent, .-lyn_aot_intent

	.globl	lyn_aot_intent_ok
	.type	lyn_aot_intent_ok, @function
lyn_aot_intent_ok:
	/* rdi=rec → 1 if kind non-empty and conf∈[0,1] */
	testq	%rdi, %rdi
	jz	.Lioko
	cmpq	$5, (%rdi)
	jl	.Lioko
	movq	16(%rdi), %rax
	testq	%rax, %rax
	jz	.Lioko
	cmpb	$0, (%rax)
	je	.Lioko
	movq	32(%rdi), %rax
	movq	%rax, %xmm0
	pxor	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jb	.Lioko
	movsd	.Lone(%rip), %xmm1
	ucomisd	%xmm1, %xmm0
	ja	.Lioko
	movl	$1, %eax
	ret
.Lioko:
	xorl	%eax, %eax
	ret
	.size	lyn_aot_intent_ok, .-lyn_aot_intent_ok

	.globl	lyn_aot_intent_wire
	.type	lyn_aot_intent_wire, @function
lyn_aot_intent_wire:
	/* rdi=rec → malloc "kind|conf|reply|body|fuel" */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Liw_empty
	cmpq	$5, (%rbx)
	jl	.Liw_empty
	movl	$256, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Liw_empty
	movq	%rax, %r12
	movq	%rax, %rdi
	movl	$256, %esi
	leaq	.Liw_fmt(%rip), %rdx
	movq	16(%rbx), %rcx
	movq	32(%rbx), %rax
	movq	%rax, %xmm0
	movq	48(%rbx), %r8
	movq	64(%rbx), %r9
	subq	$8, %rsp
	movq	80(%rbx), %rax
	movq	%rax, (%rsp)
	movl	$1, %eax
	call	snprintf@PLT
	addq	$8, %rsp
	movq	%r12, %rax
	popq	%r12
	popq	%rbx
	ret
.Liw_empty:
	movl	$1, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	1f
	movb	$0, (%rax)
	popq	%r12
	popq	%rbx
	ret
1:	leaq	.Lempty(%rip), %rax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_intent_wire, .-lyn_aot_intent_wire

	.globl	lyn_aot_intent_parse
	.type	lyn_aot_intent_parse, @function
lyn_aot_intent_parse:
	/* rdi=wire "k|c|r|b|f" → Intent rec (best-effort; bad → empty-ish) */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lip_bad
	movq	%rbx, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lip_bad
	movq	%rax, %r12
	movq	%rax, %rdi
	movq	%rbx, %rsi
	call	strcpy@PLT
	/* split on | → kind, conf, reply, body, fuel */
	movq	%r12, %rbx
	movq	%r12, %rdi
	movl	$124, %esi
	call	strchr@PLT
	testq	%rax, %rax
	jz	.Lip_free
	movb	$0, (%rax)
	leaq	1(%rax), %r13
	movq	%r13, %rdi
	movl	$124, %esi
	call	strchr@PLT
	testq	%rax, %rax
	jz	.Lip_free
	movb	$0, (%rax)
	leaq	1(%rax), %r14
	movq	%r14, %rdi
	movl	$124, %esi
	call	strchr@PLT
	testq	%rax, %rax
	jz	.Lip_free
	movb	$0, (%rax)
	leaq	1(%rax), %r15
	movq	%r15, %rdi
	movl	$124, %esi
	call	strchr@PLT
	testq	%rax, %rax
	jz	.Lip_free
	movb	$0, (%rax)
	leaq	1(%rax), %rdi
	call	atol@PLT
	pushq	%rax			/* fuel — atof clobbers r8 */
	movq	%r13, %rdi
	call	atof@PLT
	movq	%xmm0, %rsi
	movq	%rbx, %rdi
	movq	%r14, %rdx
	movq	%r15, %rcx
	popq	%r8
	/* keep r12 alive — kind/reply/body point into the split buffer */
	call	lyn_aot_intent
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lip_free:
	movq	%r12, %rdi
	call	free@PLT
.Lip_bad:
	xorl	%edi, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	call	lyn_aot_intent
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_intent_parse, .-lyn_aot_intent_parse

	/* ========== F-AOT-DATA: columnar / bulk / mmap / dense Ten ==========
	 * Column = list ABI [n][e…] (SoA brick). Ten = dense:
	 *   [numel][ndim][d0..d{ndim-1}][e0..]
	 * mmap handle = [nbytes][addr]
	 */

	.globl	lyn_aot_col_i64
	.type	lyn_aot_col_i64, @function
lyn_aot_col_i64:
	/* rdi=n → zeroed column [n][0…] */
	pushq	%rbx
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jns	1f
	xorl	%ebx, %ebx
1:	leaq	1(%rbx), %rdi
	salq	$3, %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lci0
	movq	%rbx, (%rax)
	testq	%rbx, %rbx
	jz	.Lci1
	leaq	8(%rax), %rdi
	xorl	%esi, %esi
	movq	%rbx, %rdx
	salq	$3, %rdx
	pushq	%rax
	call	memset@PLT
	popq	%rax
.Lci1:
	popq	%rbx
	ret
.Lci0:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	lyn_aot_col_i64, .-lyn_aot_col_i64

	.globl	lyn_aot_col_from_list
	.type	lyn_aot_col_from_list, @function
lyn_aot_col_from_list:
	/* rdi=list → copy column (SoA brick) */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lcfl0
	movq	(%rbx), %r12
	leaq	1(%r12), %rdi
	salq	$3, %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lcfl0
	movq	%r12, (%rax)
	testq	%r12, %r12
	jz	.Lcfl1
	leaq	8(%rax), %rdi
	leaq	8(%rbx), %rsi
	movq	%r12, %rdx
	salq	$3, %rdx
	pushq	%rax
	call	memcpy@PLT
	popq	%rax
.Lcfl1:
	popq	%r12
	popq	%rbx
	ret
.Lcfl0:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_col_from_list, .-lyn_aot_col_from_list

	.globl	lyn_aot_col_get
	.type	lyn_aot_col_get, @function
lyn_aot_col_get:
	/* rdi=col rsi=i → elem (0 if OOB) */
	testq	%rdi, %rdi
	jz	.Lcg0
	cmpq	(%rdi), %rsi
	jae	.Lcg0
	movq	8(%rdi,%rsi,8), %rax
	ret
.Lcg0:
	xorl	%eax, %eax
	ret
	.size	lyn_aot_col_get, .-lyn_aot_col_get

	.globl	lyn_aot_col_set
	.type	lyn_aot_col_set, @function
lyn_aot_col_set:
	/* rdi=col rsi=i rdx=v → col (in-place); no-op if OOB */
	testq	%rdi, %rdi
	jz	1f
	cmpq	(%rdi), %rsi
	jae	1f
	movq	%rdx, 8(%rdi,%rsi,8)
1:	movq	%rdi, %rax
	ret
	.size	lyn_aot_col_set, .-lyn_aot_col_set

	.globl	lyn_aot_col_sum
	.type	lyn_aot_col_sum, @function
lyn_aot_col_sum:
	jmp	lyn_aot_list_sum
	.size	lyn_aot_col_sum, .-lyn_aot_col_sum

	.globl	lyn_aot_col_map_add
	.type	lyn_aot_col_map_add, @function
lyn_aot_col_map_add:
	/* rdi=col rsi=k → new col elems+k */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r13
	testq	%rbx, %rbx
	jz	.Lcma0
	movq	(%rbx), %r12
	movq	%r12, %rdi
	call	lyn_aot_col_i64
	testq	%rax, %rax
	jz	.Lcma0
	xorl	%ecx, %ecx
1:	cmpq	%r12, %rcx
	jge	2f
	movq	8(%rbx,%rcx,8), %rdx
	addq	%r13, %rdx
	movq	%rdx, 8(%rax,%rcx,8)
	incq	%rcx
	jmp	1b
2:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lcma0:
	xorl	%eax, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_col_map_add, .-lyn_aot_col_map_add

	.globl	lyn_aot_col_filter_gt
	.type	lyn_aot_col_filter_gt, @function
lyn_aot_col_filter_gt:
	/* rdi=col rsi=thr → new col of elems > thr */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r13
	testq	%rbx, %rbx
	jz	.Lcfg0
	movq	(%rbx), %r12
	/* count */
	xorl	%r14d, %r14d
	xorl	%ecx, %ecx
1:	cmpq	%r12, %rcx
	jge	2f
	cmpq	%r13, 8(%rbx,%rcx,8)
	jle	3f
	incq	%r14
3:	incq	%rcx
	jmp	1b
2:	movq	%r14, %rdi
	call	lyn_aot_col_i64
	testq	%rax, %rax
	jz	.Lcfg0
	xorl	%ecx, %ecx
	xorl	%edx, %edx
4:	cmpq	%r12, %rcx
	jge	5f
	movq	8(%rbx,%rcx,8), %r8
	cmpq	%r13, %r8
	jle	6f
	movq	%r8, 8(%rax,%rdx,8)
	incq	%rdx
6:	incq	%rcx
	jmp	4b
5:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lcfg0:
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_col_filter_gt, .-lyn_aot_col_filter_gt

	.globl	lyn_aot_mmap_file
	.type	lyn_aot_mmap_file, @function
lyn_aot_mmap_file:
	/* rdi=path → handle [nbytes][addr] or null */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	$0, %esi			/* O_RDONLY */
	xorl	%eax, %eax
	call	open@PLT
	testl	%eax, %eax
	js	.Lmm0
	movl	%eax, %r12d
	movl	%eax, %edi
	xorl	%esi, %esi
	movl	$2, %edx			/* SEEK_END */
	call	lseek@PLT
	movq	%rax, %r13
	testq	%r13, %r13
	js	.Lmm_cl
	movl	%r12d, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	lseek@PLT
	xorl	%edi, %edi
	movq	%r13, %rsi
	movl	$1, %edx			/* PROT_READ */
	movl	$2, %ecx			/* MAP_PRIVATE */
	movl	%r12d, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	je	.Lmm_cl
	movq	%rax, %rbx
	movl	$16, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lmm_un
	movq	%r13, (%rax)
	movq	%rbx, 8(%rax)
	movl	%r12d, %edi
	pushq	%rax
	call	close@PLT
	popq	%rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lmm_un:
	movq	%rbx, %rdi
	movq	%r13, %rsi
	call	munmap@PLT
.Lmm_cl:
	movl	%r12d, %edi
	call	close@PLT
.Lmm0:
	xorl	%eax, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_mmap_file, .-lyn_aot_mmap_file

	.globl	lyn_aot_mmap_len
	.type	lyn_aot_mmap_len, @function
lyn_aot_mmap_len:
	testq	%rdi, %rdi
	jz	1f
	movq	(%rdi), %rax
	ret
1:	xorl	%eax, %eax
	ret
	.size	lyn_aot_mmap_len, .-lyn_aot_mmap_len

	.globl	lyn_aot_mmap_i64
	.type	lyn_aot_mmap_i64, @function
lyn_aot_mmap_i64:
	/* rdi=handle rsi=index → i64 at addr+8*i (0 if OOB) */
	testq	%rdi, %rdi
	jz	.Lmi0
	movq	(%rdi), %rax
	shrq	$3, %rax
	cmpq	%rax, %rsi
	jae	.Lmi0
	movq	8(%rdi), %rax
	movq	(%rax,%rsi,8), %rax
	ret
.Lmi0:
	xorl	%eax, %eax
	ret
	.size	lyn_aot_mmap_i64, .-lyn_aot_mmap_i64

	.globl	lyn_aot_mmap_sum_i64
	.type	lyn_aot_mmap_sum_i64, @function
lyn_aot_mmap_sum_i64:
	/* rdi=handle → sum of i64 words */
	testq	%rdi, %rdi
	jz	.Lms0
	movq	(%rdi), %rcx
	shrq	$3, %rcx
	movq	8(%rdi), %rdx
	xorl	%eax, %eax
	xorl	%esi, %esi
1:	cmpq	%rcx, %rsi
	jge	2f
	addq	(%rdx,%rsi,8), %rax
	incq	%rsi
	jmp	1b
2:	ret
.Lms0:
	xorl	%eax, %eax
	ret
	.size	lyn_aot_mmap_sum_i64, .-lyn_aot_mmap_sum_i64

	/* ---- dense Ten: [numel][ndim][dims…][elems…] ---- */
	.globl	lyn_aot_tensor
	.type	lyn_aot_tensor, @function
lyn_aot_tensor:
	/* rdi=list [n][e…] → rank-1 Ten */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lt0
	movq	(%rbx), %r12
	/* bytes = 24 + numel*8  (numel,ndim=1,dim0,elems) */
	leaq	24(,%r12,8), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lt0
	movq	%r12, (%rax)
	movq	$1, 8(%rax)
	movq	%r12, 16(%rax)
	testq	%r12, %r12
	jz	.Lt1
	leaq	24(%rax), %rdi
	leaq	8(%rbx), %rsi
	movq	%r12, %rdx
	salq	$3, %rdx
	pushq	%rax
	call	memcpy@PLT
	popq	%rax
.Lt1:
	popq	%r12
	popq	%rbx
	ret
.Lt0:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_tensor, .-lyn_aot_tensor

	.type	lyn_aot_ten_elems, @function
lyn_aot_ten_elems:
	/* rdi=ten → ptr to elems */
	movq	8(%rdi), %rax
	leaq	16(%rdi,%rax,8), %rax
	ret
	.size	lyn_aot_ten_elems, .-lyn_aot_ten_elems

	.globl	lyn_aot_tensor_numel
	.type	lyn_aot_tensor_numel, @function
lyn_aot_tensor_numel:
	testq	%rdi, %rdi
	jz	1f
	movq	(%rdi), %rax
	ret
1:	xorl	%eax, %eax
	ret
	.size	lyn_aot_tensor_numel, .-lyn_aot_tensor_numel

	.globl	lyn_aot_tensor_rank
	.type	lyn_aot_tensor_rank, @function
lyn_aot_tensor_rank:
	testq	%rdi, %rdi
	jz	1f
	movq	8(%rdi), %rax
	ret
1:	xorl	%eax, %eax
	ret
	.size	lyn_aot_tensor_rank, .-lyn_aot_tensor_rank

	.globl	lyn_aot_tensor_get
	.type	lyn_aot_tensor_get, @function
lyn_aot_tensor_get:
	/* rdi=ten rsi=i */
	testq	%rdi, %rdi
	jz	.Lteng0
	cmpq	(%rdi), %rsi
	jae	.Lteng0
	pushq	%rsi
	call	lyn_aot_ten_elems
	popq	%rsi
	movq	(%rax,%rsi,8), %rax
	ret
.Lteng0:
	xorl	%eax, %eax
	ret
	.size	lyn_aot_tensor_get, .-lyn_aot_tensor_get

	.globl	lyn_aot_tensor_shape
	.type	lyn_aot_tensor_shape, @function
lyn_aot_tensor_shape:
	/* rdi=ten → list [ndim][d…] */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	jz	.Lts0
	movq	8(%rbx), %r12
	leaq	1(%r12), %rdi
	salq	$3, %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lts0
	movq	%r12, (%rax)
	testq	%r12, %r12
	jz	.Lts1
	leaq	8(%rax), %rdi
	leaq	16(%rbx), %rsi
	movq	%r12, %rdx
	salq	$3, %rdx
	pushq	%rax
	call	memcpy@PLT
	popq	%rax
.Lts1:
	popq	%r12
	popq	%rbx
	ret
.Lts0:
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_tensor_shape, .-lyn_aot_tensor_shape

	.globl	lyn_aot_tensor_reshape
	.type	lyn_aot_tensor_reshape, @function
lyn_aot_tensor_reshape:
	/* rdi=ten rsi=shape_list → new Ten same elems */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	testq	%rbx, %rbx
	jz	.Ltr0
	testq	%r12, %r12
	jz	.Ltr0
	movq	(%r12), %r13
	/* product of dims */
	movq	$1, %r14
	xorl	%ecx, %ecx
1:	cmpq	%r13, %rcx
	jge	2f
	movq	8(%r12,%rcx,8), %rax
	imulq	%rax, %r14
	incq	%rcx
	jmp	1b
2:	cmpq	(%rbx), %r14
	jne	.Ltr0
	/* alloc numel + ndim + dims + elems */
	movq	(%rbx), %rax
	leaq	16(%rax,%r13), %rdi
	salq	$3, %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Ltr0
	movq	(%rbx), %rdx
	movq	%rdx, (%rax)
	movq	%r13, 8(%rax)
	leaq	16(%rax), %rdi
	leaq	8(%r12), %rsi
	movq	%r13, %rdx
	salq	$3, %rdx
	pushq	%rax
	call	memcpy@PLT
	popq	%rax
	pushq	%rax
	movq	%rbx, %rdi
	call	lyn_aot_ten_elems
	movq	%rax, %rsi
	popq	%rax
	pushq	%rax
	movq	%rax, %rdi
	call	lyn_aot_ten_elems
	movq	%rax, %rdi
	popq	%r8
	movq	(%r8), %rdx
	salq	$3, %rdx
	pushq	%r8
	call	memcpy@PLT
	popq	%rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ltr0:
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_tensor_reshape, .-lyn_aot_tensor_reshape

	.globl	lyn_aot_tensor_add
	.type	lyn_aot_tensor_add, @function
lyn_aot_tensor_add:
	/* rdi=a rsi=b → elementwise; require same numel */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	testq	%rbx, %rbx
	jz	.Lta0
	testq	%r12, %r12
	jz	.Lta0
	movq	(%rbx), %r13
	cmpq	(%r12), %r13
	jne	.Lta0
	movq	8(%rbx), %rax
	/* result rank-1 of numel (flatten add for AOT density) */
	leaq	24(,%r13,8), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lta0
	movq	%r13, (%rax)
	movq	$1, 8(%rax)
	movq	%r13, 16(%rax)
	movq	%rax, %r14
	movq	%rbx, %rdi
	call	lyn_aot_ten_elems
	movq	%rax, %rbx
	movq	%r12, %rdi
	call	lyn_aot_ten_elems
	movq	%rax, %r12
	xorl	%ecx, %ecx
1:	cmpq	%r13, %rcx
	jge	2f
	movq	(%rbx,%rcx,8), %rax
	addq	(%r12,%rcx,8), %rax
	movq	%rax, 24(%r14,%rcx,8)
	incq	%rcx
	jmp	1b
2:	movq	%r14, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lta0:
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_tensor_add, .-lyn_aot_tensor_add

	/* ---- map / json / str_format / list_map|filter (F-AOT builtins #522) ----
	 * Map & Json object: [n][key0*][val0][key1*][val1]…   (len = (%rax)).
	 */
	.globl	lyn_aot_map_new
	.type	lyn_aot_map_new, @function
lyn_aot_map_new:
	movl	$8, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	1f
	movq	$0, (%rax)
1:	ret
	.size	lyn_aot_map_new, .-lyn_aot_map_new

	.globl	lyn_aot_map_set
	.type	lyn_aot_map_set, @function
lyn_aot_map_set:
	/* rdi=map rsi=key rdx=val → new map */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	xorl	%r14d, %r14d
	testq	%rbx, %rbx
	jz	.Lmap_empty
	movq	(%rbx), %r14
.Lmap_empty:
	movq	$-1, %r15
	xorl	%ecx, %ecx
.Lms_sc:
	cmpq	%r14, %rcx
	jge	.Lms_mk
	/* key at 8 + rcx*16 */
	movq	%rcx, %rax
	salq	$4, %rax
	movq	8(%rbx,%rax), %rdi
	movq	%r12, %rsi
	pushq	%rcx
	call	strcmp@PLT
	popq	%rcx
	testl	%eax, %eax
	jne	.Lms_nx
	movq	%rcx, %r15
	jmp	.Lms_mk
.Lms_nx:
	incq	%rcx
	jmp	.Lms_sc
.Lms_mk:
	/* out_n = n or n+1 */
	movq	%r14, %rax
	cmpq	$-1, %r15
	jne	.Lms_sz
	incq	%rax
.Lms_sz:
	movq	%rax, %r8			/* out_n */
	/* bytes = 8 + 16*out_n */
	salq	$4, %rax
	addq	$8, %rax
	movq	%rax, %rdi
	pushq	%r8
	call	malloc@PLT
	popq	%r8
	testq	%rax, %rax
	jz	.Lms_fail
	movq	%rax, %rdi			/* out */
	movq	%r8, (%rdi)
	xorl	%ecx, %ecx			/* src i */
	xorl	%edx, %edx			/* dst i */
.Lms_cp:
	cmpq	%r14, %rcx
	jge	.Lms_tail
	cmpq	%r15, %rcx
	je	.Lms_rep
	movq	%rcx, %rax
	salq	$4, %rax
	movq	8(%rbx,%rax), %rsi
	movq	%rdx, %rax
	salq	$4, %rax
	movq	%rsi, 8(%rdi,%rax)
	movq	%rcx, %rax
	salq	$4, %rax
	movq	16(%rbx,%rax), %rsi
	movq	%rdx, %rax
	salq	$4, %rax
	movq	%rsi, 16(%rdi,%rax)
	incq	%rdx
	incq	%rcx
	jmp	.Lms_cp
.Lms_rep:
	movq	%r12, %rsi
	movq	%rdx, %rax
	salq	$4, %rax
	movq	%rsi, 8(%rdi,%rax)
	movq	%r13, 16(%rdi,%rax)
	incq	%rdx
	incq	%rcx
	jmp	.Lms_cp
.Lms_tail:
	cmpq	$-1, %r15
	jne	.Lms_ok
	/* append */
	movq	%r12, %rsi
	movq	%rdx, %rax
	salq	$4, %rax
	movq	%rsi, 8(%rdi,%rax)
	movq	%r13, 16(%rdi,%rax)
.Lms_ok:
	movq	%rdi, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lms_fail:
	xorl	%eax, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_map_set, .-lyn_aot_map_set

	.globl	lyn_aot_map_get
	.type	lyn_aot_map_get, @function
lyn_aot_map_get:
	/* rdi=map rsi=key → Option tagged Some(1)/None(0) */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	testq	%rbx, %rbx
	jz	.Lmg_none
	movq	(%rbx), %rcx
	xorl	%edx, %edx
.Lmg_sc:
	cmpq	%rcx, %rdx
	jge	.Lmg_none
	movq	%rdx, %rax
	salq	$4, %rax
	movq	8(%rbx,%rax), %rdi
	movq	%r12, %rsi
	pushq	%rcx
	pushq	%rdx
	call	strcmp@PLT
	popq	%rdx
	popq	%rcx
	testl	%eax, %eax
	je	.Lmg_hit
	incq	%rdx
	jmp	.Lmg_sc
.Lmg_hit:
	movq	%rdx, %rax
	salq	$4, %rax
	movq	16(%rbx,%rax), %rsi
	movl	$1, %edi
	call	lyn_aot_tagged
	popq	%r12
	popq	%rbx
	ret
.Lmg_none:
	xorl	%esi, %esi
	xorl	%edi, %edi
	call	lyn_aot_tagged
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_map_get, .-lyn_aot_map_get

	/* skip ws in *rbx */
	.type	lyn_aot_jsk, @function
lyn_aot_jsk:
1:	movzbl	(%rbx), %eax
	cmpb	$32, %al
	je	2f
	cmpb	$9, %al
	je	2f
	cmpb	$10, %al
	je	2f
	cmpb	$13, %al
	jne	3f
2:	incq	%rbx
	jmp	1b
3:	ret
	.size	lyn_aot_jsk, .-lyn_aot_jsk

	.globl	lyn_aot_json_parse
	.type	lyn_aot_json_parse, @function
lyn_aot_json_parse:
	/* rdi=cstr → map-shaped object (ints + strings). Mutable copy — never
	 * write into .rodata string lits. */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	call	strdup@PLT
	testq	%rax, %rax
	jz	.Ljp_bad0
	movq	%rax, %rbx
	call	lyn_aot_jsk
	cmpb	$123, (%rbx)			/* { */
	jne	.Ljp_bad
	incq	%rbx
	call	lyn_aot_map_new
	movq	%rax, %r14
.Ljp_fields:
	call	lyn_aot_jsk
	cmpb	$125, (%rbx)			/* } */
	je	.Ljp_done
	cmpb	$34, (%rbx)			/* " */
	jne	.Ljp_bad
	incq	%rbx
	movq	%rbx, %rdi
1:	cmpb	$0, (%rbx)
	je	.Ljp_bad
	cmpb	$34, (%rbx)
	je	2f
	incq	%rbx
	jmp	1b
2:	movb	$0, (%rbx)
	call	strdup@PLT
	movq	%rax, %r12			/* key */
	movb	$34, (%rbx)
	incq	%rbx
	call	lyn_aot_jsk
	cmpb	$58, (%rbx)			/* : */
	jne	.Ljp_bad
	incq	%rbx
	call	lyn_aot_jsk
	/* value: string or int */
	cmpb	$34, (%rbx)
	je	.Ljp_str
	/* int */
	xorl	%r13d, %r13d
	xorl	%r15d, %r15d
	cmpb	$45, (%rbx)
	jne	.Ljp_nd
	movl	$1, %r15d
	incq	%rbx
.Ljp_nd:
	movzbl	(%rbx), %eax
	cmpb	$48, %al
	jb	.Ljp_ne
	cmpb	$57, %al
	ja	.Ljp_ne
	imulq	$10, %r13, %r13
	subb	$48, %al
	movzbl	%al, %eax
	addq	%rax, %r13
	incq	%rbx
	jmp	.Ljp_nd
.Ljp_ne:
	testl	%r15d, %r15d
	jz	.Ljp_put
	negq	%r13
	jmp	.Ljp_put
.Ljp_str:
	incq	%rbx
	movq	%rbx, %rdi
1:	cmpb	$0, (%rbx)
	je	.Ljp_bad
	cmpb	$34, (%rbx)
	je	2f
	incq	%rbx
	jmp	1b
2:	movb	$0, (%rbx)
	call	strdup@PLT
	movq	%rax, %r13
	movb	$34, (%rbx)
	incq	%rbx
.Ljp_put:
	movq	%r14, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	lyn_aot_map_set
	movq	%rax, %r14
.Ljp_sep:
	call	lyn_aot_jsk
	cmpb	$44, (%rbx)
	jne	.Ljp_endf
	incq	%rbx
	jmp	.Ljp_fields
.Ljp_endf:
	cmpb	$125, (%rbx)
	jne	.Ljp_bad
.Ljp_done:
	incq	%rbx
	movq	%r14, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljp_bad:
	call	lyn_aot_map_new
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljp_bad0:
	xorl	%eax, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_json_parse, .-lyn_aot_json_parse

	.globl	lyn_aot_json_stringify
	.type	lyn_aot_json_stringify, @function
lyn_aot_json_stringify:
	/* rdi=map-shaped → malloc cstr like {"n":9} */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movl	$512, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Ljs_fail
	movq	%rax, %r12
	movb	$123, (%r12)
	movl	$1, %r13d			/* len */
	testq	%rbx, %rbx
	jz	.Ljs_close
	movq	(%rbx), %r14
	xorl	%ecx, %ecx
.Ljs_f:
	cmpq	%r14, %rcx
	jge	.Ljs_close
	testq	%rcx, %rcx
	jz	.Ljs_nk
	movb	$44, (%r12,%r13)
	incl	%r13d
.Ljs_nk:
	movb	$34, (%r12,%r13)
	incl	%r13d
	movq	%rcx, %rax
	salq	$4, %rax
	movq	8(%rbx,%rax), %rsi
.Ljs_ck:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jz	.Ljs_cke
	movb	%dl, (%r12,%r13)
	incl	%r13d
	incq	%rsi
	jmp	.Ljs_ck
.Ljs_cke:
	movb	$34, (%r12,%r13)
	movb	$58, 1(%r12,%r13)
	addl	$2, %r13d
	movq	%rcx, %rax
	salq	$4, %rax
	movq	16(%rbx,%rax), %r8		/* val */
	/* string? */
	cmpq	$4096, %r8
	jb	.Ljs_int
	pushq	%rcx
	movq	%r8, %rdi
	call	lyn_aot_looks_str
	popq	%rcx
	testl	%eax, %eax
	jz	.Ljs_int
	movb	$34, (%r12,%r13)
	incl	%r13d
	movq	%r8, %rsi
.Ljs_sv:
	movzbl	(%rsi), %edx
	testb	%dl, %dl
	jz	.Ljs_sve
	movb	%dl, (%r12,%r13)
	incl	%r13d
	incq	%rsi
	jmp	.Ljs_sv
.Ljs_sve:
	movb	$34, (%r12,%r13)
	incl	%r13d
	incq	%rcx
	jmp	.Ljs_f
.Ljs_int:
	pushq	%rcx
	leaq	(%r12,%r13), %rdi
	movl	$32, %esi
	leaq	.Ldec(%rip), %rdx
	movq	%r8, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	addl	%eax, %r13d
	popq	%rcx
	incq	%rcx
	jmp	.Ljs_f
.Ljs_close:
	movb	$125, (%r12,%r13)
	incl	%r13d
	movb	$0, (%r12,%r13)
	movq	%r12, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljs_fail:
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_json_stringify, .-lyn_aot_json_stringify

	.globl	lyn_aot_str_format
	.type	lyn_aot_str_format, @function
lyn_aot_str_format:
	/* rdi=fmt rsi=arg (cstr or int) → replace first "{0}" */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	/* render arg into stack buf */
	subq	$64, %rsp
	cmpq	$4096, %r12
	jb	.Lsf_i
	movq	%r12, %rdi
	call	lyn_aot_looks_str
	testl	%eax, %eax
	jz	.Lsf_i
	movq	%r12, %r13
	jmp	.Lsf_go
.Lsf_i:
	movq	%rsp, %rdi
	movl	$63, %esi
	leaq	.Ldec(%rip), %rdx
	movq	%r12, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %r13
.Lsf_go:
	/* alloc out ≈ strlen(fmt)+strlen(arg)+1 */
	movq	%rbx, %rdi
	call	strlen@PLT
	movq	%rax, %r14
	movq	%r13, %rdi
	call	strlen@PLT
	addq	%r14, %rax
	addq	$8, %rax
	movq	%rax, %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lsf_fail
	movq	%rax, %r14
	movq	%rax, %rdi
	/* copy fmt, substituting {0} once */
.Lsf_c:
	movzbl	(%rbx), %eax
	testb	%al, %al
	jz	.Lsf_done
	cmpb	$123, %al			/* { */
	jne	.Lsf_ch
	cmpb	$48, 1(%rbx)			/* 0 */
	jne	.Lsf_ch
	cmpb	$125, 2(%rbx)			/* } */
	jne	.Lsf_ch
	/* insert arg */
	movq	%r13, %rsi
1:	movzbl	(%rsi), %eax
	testb	%al, %al
	jz	2f
	movb	%al, (%rdi)
	incq	%rdi
	incq	%rsi
	jmp	1b
2:	addq	$3, %rbx
	/* copy rest literally (no more subst) */
3:	movzbl	(%rbx), %eax
	movb	%al, (%rdi)
	testb	%al, %al
	jz	.Lsf_ret
	incq	%rdi
	incq	%rbx
	jmp	3b
.Lsf_ch:
	movb	%al, (%rdi)
	incq	%rdi
	incq	%rbx
	jmp	.Lsf_c
.Lsf_done:
	movb	$0, (%rdi)
.Lsf_ret:
	movq	%r14, %rax
	addq	$64, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lsf_fail:
	addq	$64, %rsp
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_str_format, .-lyn_aot_str_format

	.globl	lyn_aot_list_map
	.type	lyn_aot_list_map, @function
lyn_aot_list_map:
	/* rdi=list rsi=clos → new list */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	testq	%rbx, %rbx
	jz	.Llm0
	movq	(%rbx), %r13
	leaq	8(,%r13,8), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Llm0
	movq	%rax, %r14
	movq	%r13, (%r14)
	xorl	%ecx, %ecx
.Llm_i:
	cmpq	%r13, %rcx
	jge	.Llm_ok
	movq	8(%rbx,%rcx,8), %rsi
	movq	%r12, %rdi
	pushq	%rcx
	call	lyn_aot_call_clos1
	popq	%rcx
	movq	%rax, 8(%r14,%rcx,8)
	incq	%rcx
	jmp	.Llm_i
.Llm_ok:
	movq	%r14, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Llm0:
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_list_map, .-lyn_aot_list_map

	.globl	lyn_aot_list_filter
	.type	lyn_aot_list_filter, @function
lyn_aot_list_filter:
	/* rdi=list rsi=clos → new list of elems where clos≠0 */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	xorl	%r13d, %r13d
	testq	%rbx, %rbx
	jz	.Llf0
	movq	(%rbx), %r13
.Llf0:
	leaq	8(,%r13,8), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Llf_fail
	movq	%rax, %r14
	xorl	%r15d, %r15d			/* out n */
	xorl	%ecx, %ecx
.Llf_i:
	cmpq	%r13, %rcx
	jge	.Llf_ok
	movq	8(%rbx,%rcx,8), %rsi
	movq	%r12, %rdi
	pushq	%rcx
	call	lyn_aot_call_clos1
	popq	%rcx
	testq	%rax, %rax
	jz	.Llf_nx
	movq	8(%rbx,%rcx,8), %rax
	movq	%rax, 8(%r14,%r15,8)
	incq	%r15
.Llf_nx:
	incq	%rcx
	jmp	.Llf_i
.Llf_ok:
	movq	%r15, (%r14)
	movq	%r14, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Llf_fail:
	xorl	%eax, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_list_filter, .-lyn_aot_list_filter

	/* ---- float + forward dual (#517) ----
	 * dual_mode=0: values are f64 bit patterns in GPRs
	 * dual_mode>0: values are dual* [magic][prim][tang]
	 */
	.type	lyn_aot_as_f64, @function
lyn_aot_as_f64:
	/* rdi=val → xmm0 f64; small i64 (hi32 0/-1) → cvt; else bitcast */
	movq	%rdi, %rax
	sarq	$32, %rax
	cmpq	$0, %rax
	je	.Laf_i
	cmpq	$-1, %rax
	jne	.Laf_b
.Laf_i:
	cvtsi2sdq	%rdi, %xmm0
	ret
.Laf_b:
	movq	%rdi, %xmm0
	ret
	.size	lyn_aot_as_f64, .-lyn_aot_as_f64

	.globl	lyn_aot_fadd
	.type	lyn_aot_fadd, @function
lyn_aot_fadd:
	cmpl	$0, .Ldual_mode(%rip)
	jne	.Lfadd_d
	call	lyn_aot_as_f64
	movsd	%xmm0, %xmm2
	movq	%rsi, %rdi
	call	lyn_aot_as_f64
	addsd	%xmm2, %xmm0
	movq	%xmm0, %rax
	ret
.Lfadd_d:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	call	lyn_aot_as_dual
	movq	%rax, %rbx
	movq	%r12, %rdi
	call	lyn_aot_as_dual
	movq	%rax, %r12
	movsd	8(%rbx), %xmm0
	addsd	8(%r12), %xmm0
	movsd	16(%rbx), %xmm1
	addsd	16(%r12), %xmm1
	call	lyn_aot_mk_dual
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_fadd, .-lyn_aot_fadd

	.globl	lyn_aot_fsub
	.type	lyn_aot_fsub, @function
lyn_aot_fsub:
	cmpl	$0, .Ldual_mode(%rip)
	jne	.Lfsub_d
	call	lyn_aot_as_f64
	movsd	%xmm0, %xmm2
	movq	%rsi, %rdi
	call	lyn_aot_as_f64
	movsd	%xmm0, %xmm1
	movsd	%xmm2, %xmm0
	subsd	%xmm1, %xmm0
	movq	%xmm0, %rax
	ret
.Lfsub_d:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	call	lyn_aot_as_dual
	movq	%rax, %rbx
	movq	%r12, %rdi
	call	lyn_aot_as_dual
	movq	%rax, %r12
	movsd	8(%rbx), %xmm0
	subsd	8(%r12), %xmm0
	movsd	16(%rbx), %xmm1
	subsd	16(%r12), %xmm1
	call	lyn_aot_mk_dual
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_fsub, .-lyn_aot_fsub

	.globl	lyn_aot_fmul
	.type	lyn_aot_fmul, @function
lyn_aot_fmul:
	cmpl	$0, .Ldual_mode(%rip)
	jne	.Lfmul_d
	call	lyn_aot_as_f64
	movsd	%xmm0, %xmm2
	movq	%rsi, %rdi
	call	lyn_aot_as_f64
	mulsd	%xmm2, %xmm0
	movq	%xmm0, %rax
	ret
.Lfmul_d:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	call	lyn_aot_as_dual
	movq	%rax, %rbx
	movq	%r12, %rdi
	call	lyn_aot_as_dual
	movq	%rax, %r12
	/* p=p1*p2; t=p1*t2+t1*p2 */
	movsd	8(%rbx), %xmm0
	mulsd	8(%r12), %xmm0
	movsd	8(%rbx), %xmm1
	mulsd	16(%r12), %xmm1
	movsd	16(%rbx), %xmm2
	mulsd	8(%r12), %xmm2
	addsd	%xmm2, %xmm1
	call	lyn_aot_mk_dual
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_fmul, .-lyn_aot_fmul

	.globl	lyn_aot_fdiv
	.type	lyn_aot_fdiv, @function
lyn_aot_fdiv:
	cmpl	$0, .Ldual_mode(%rip)
	jne	.Lfdiv_d
	call	lyn_aot_as_f64
	movsd	%xmm0, %xmm2
	movq	%rsi, %rdi
	call	lyn_aot_as_f64
	movsd	%xmm0, %xmm1
	movsd	%xmm2, %xmm0
	divsd	%xmm1, %xmm0
	movq	%xmm0, %rax
	ret
.Lfdiv_d:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	call	lyn_aot_as_dual
	movq	%rax, %rbx
	movq	%r12, %rdi
	call	lyn_aot_as_dual
	movq	%rax, %r12
	/* p=p1/p2; t=(t1*p2-p1*t2)/(p2*p2) */
	movsd	8(%rbx), %xmm0
	divsd	8(%r12), %xmm0
	movsd	16(%rbx), %xmm1
	mulsd	8(%r12), %xmm1
	movsd	8(%rbx), %xmm2
	mulsd	16(%r12), %xmm2
	subsd	%xmm2, %xmm1
	movsd	8(%r12), %xmm2
	mulsd	%xmm2, %xmm2
	divsd	%xmm2, %xmm1
	call	lyn_aot_mk_dual
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_fdiv, .-lyn_aot_fdiv

	.type	lyn_aot_mk_dual, @function
lyn_aot_mk_dual:
	/* xmm0=prim xmm1=tang → dual* */
	pushq	%rbx
	subq	$16, %rsp
	movsd	%xmm0, (%rsp)
	movsd	%xmm1, 8(%rsp)
	movl	$24, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	1f
	movq	.Ldual_magic(%rip), %rdx
	movq	%rdx, (%rax)
	movsd	(%rsp), %xmm0
	movsd	%xmm0, 8(%rax)
	movsd	8(%rsp), %xmm0
	movsd	%xmm0, 16(%rax)
1:	addq	$16, %rsp
	popq	%rbx
	ret
	.size	lyn_aot_mk_dual, .-lyn_aot_mk_dual

	.globl	lyn_aot_box_float
	.type	lyn_aot_box_float, @function
lyn_aot_box_float:
	/* rdi=f64 bits → dual* if dual_mode else passthrough */
	cmpl	$0, .Ldual_mode(%rip)
	je	.Lbox_pass
	movq	%rdi, %xmm0
	pxor	%xmm1, %xmm1
	jmp	lyn_aot_mk_dual
.Lbox_pass:
	movq	%rdi, %rax
	ret
	.size	lyn_aot_box_float, .-lyn_aot_box_float

	.type	lyn_aot_looks_dual, @function
lyn_aot_looks_dual:
	/* rdi=val → 1 if canonical ptr with dual magic (safe to deref) */
	testq	%rdi, %rdi
	jz	.Lld0
	cmpq	$4096, %rdi
	jb	.Lld0
	movq	%rdi, %rax
	sarq	$47, %rax
	cmpq	$0, %rax
	je	.Lld_va
	cmpq	$-1, %rax
	jne	.Lld0
.Lld_va:
	movq	.Ldual_magic(%rip), %rax
	cmpq	%rax, (%rdi)
	jne	.Lld0
	movl	$1, %eax
	ret
.Lld0:
	xorl	%eax, %eax
	ret
	.size	lyn_aot_looks_dual, .-lyn_aot_looks_dual

	.type	lyn_aot_as_dual, @function
lyn_aot_as_dual:
	/* rdi=val → dual*. Float bit patterns must not be deref'd as dual*. */
	call	lyn_aot_looks_dual
	testl	%eax, %eax
	jz	.Las_sc
	movq	%rdi, %rax
	ret
.Las_sc:
	call	lyn_aot_as_f64
	pxor	%xmm1, %xmm1
	jmp	lyn_aot_mk_dual
	.size	lyn_aot_as_dual, .-lyn_aot_as_dual

	.type	lyn_aot_primal, @function
lyn_aot_primal:
	/* rdi=val → rax=f64 bits of primal (dual*→[8]; else as_f64). */
	cmpl	$0, .Ldual_mode(%rip)
	je	.Lpr_bits
	call	lyn_aot_looks_dual
	testl	%eax, %eax
	jz	.Lpr_bits
	movq	8(%rdi), %rax
	ret
.Lpr_bits:
	call	lyn_aot_as_f64
	movq	%xmm0, %rax
	ret
	.size	lyn_aot_primal, .-lyn_aot_primal

	.globl	lyn_aot_fcmp
	.type	lyn_aot_fcmp, @function
lyn_aot_fcmp:
	/* rdi=left rsi=right → rax=-1/0/1 on primals (flags via cmp $0,rax) */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	call	lyn_aot_primal
	movq	%rax, %xmm0
	movq	%r12, %rdi
	call	lyn_aot_primal
	movq	%rax, %xmm1
	xorl	%eax, %eax
	comisd	%xmm1, %xmm0
	jb	.Lfc_lt
	je	.Lfc_eq
	movl	$1, %eax
	jmp	.Lfc_done
.Lfc_lt:
	movq	$-1, %rax
	jmp	.Lfc_done
.Lfc_eq:
	xorl	%eax, %eax
.Lfc_done:
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_fcmp, .-lyn_aot_fcmp

	.globl	lyn_aot_grad
	.type	lyn_aot_grad, @function
lyn_aot_grad:
	/* rdi=fn* rsi=x_bits → tangent bits */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %xmm0
	movsd	.Lone(%rip), %xmm1
	addl	$1, .Ldual_mode(%rip)
	call	lyn_aot_mk_dual
	movq	%rax, %rdi
	call	*%rbx
	movq	%rax, %rdi
	call	lyn_aot_as_dual
	movsd	16(%rax), %xmm0
	movq	%xmm0, %rax
	subl	$1, .Ldual_mode(%rip)
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_grad, .-lyn_aot_grad

	.globl	lyn_aot_vjp
	.type	lyn_aot_vjp, @function
lyn_aot_vjp:
	/* rdi=fn* rsi=x rdx=cot → cot * f'(x)  (scalar R→R) */
	pushq	%rbx
	movq	%rdx, %rbx
	call	lyn_aot_grad
	movq	%rax, %rdi
	movq	%rbx, %rsi
	call	lyn_aot_fmul
	popq	%rbx
	ret
	.size	lyn_aot_vjp, .-lyn_aot_vjp

	.globl	lyn_aot_jvp
	.type	lyn_aot_jvp, @function
lyn_aot_jvp:
	/* rdi=fn* rsi=x rdx=seed → list [prim,tang] */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %xmm0
	movq	%rdx, %xmm1
	addl	$1, .Ldual_mode(%rip)
	call	lyn_aot_mk_dual
	movq	%rax, %rdi
	call	*%rbx
	movq	%rax, %rdi
	call	lyn_aot_as_dual
	movq	%rax, %r12
	subl	$1, .Ldual_mode(%rip)
	/* list [n=2][p][t] as f64 bits */
	movl	$24, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Ljvp0
	movq	$2, (%rax)
	movq	8(%r12), %rdx
	movq	%rdx, 8(%rax)
	movq	16(%r12), %rdx
	movq	%rdx, 16(%rax)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljvp0:
	xorl	%eax, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_jvp, .-lyn_aot_jvp

	/* ---- mem kit (#519): process-local table in AOT binary ----
	 * slot = [val:i64][id:i64][acl*:ptr] × 64
	 */
	.globl	lyn_aot_mem_put
	.type	lyn_aot_mem_put, @function
lyn_aot_mem_put:
	/* rdi=val → id */
	pushq	%rbx
	movq	%rdi, %rbx
	movl	.Lmem_n(%rip), %eax
	cmpl	$63, %eax
	jg	.Lmp_full
	movslq	%eax, %rcx
	imulq	$24, %rcx, %rcx
	leaq	.Lmem_slots(%rip), %rdx
	addq	%rcx, %rdx
	movq	%rbx, (%rdx)
	addl	$1, .Lmem_gid(%rip)
	movl	.Lmem_gid(%rip), %eax
	movslq	%eax, %rax
	movq	%rax, 8(%rdx)
	leaq	.Lmem_pub(%rip), %rax
	movq	%rax, 16(%rdx)
	addl	$1, .Lmem_n(%rip)
	movl	.Lmem_gid(%rip), %eax
	movslq	%eax, %rax
	popq	%rbx
	ret
.Lmp_full:
	xorl	%eax, %eax
	popq	%rbx
	ret
	.size	lyn_aot_mem_put, .-lyn_aot_mem_put

	.globl	lyn_aot_mem_get
	.type	lyn_aot_mem_get, @function
lyn_aot_mem_get:
	/* rdi=id → val (0 if miss) */
	movl	.Lmem_n(%rip), %ecx
	xorl	%eax, %eax
	leaq	.Lmem_slots(%rip), %rdx
.Lmemg_sc:
	cmpl	%ecx, %eax
	jge	.Lmemg_miss
	movslq	%eax, %r8
	imulq	$24, %r8, %r8
	cmpq	%rdi, 8(%rdx,%r8)
	je	.Lmemg_hit
	incl	%eax
	jmp	.Lmemg_sc
.Lmemg_hit:
	movq	(%rdx,%r8), %rax
	ret
.Lmemg_miss:
	xorl	%eax, %eax
	ret
	.size	lyn_aot_mem_get, .-lyn_aot_mem_get

	.globl	lyn_aot_mem_has
	.type	lyn_aot_mem_has, @function
lyn_aot_mem_has:
	pushq	%rdi
	call	lyn_aot_mem_get
	popq	%rdi
	/* has if id found — distinguish miss(0) from val 0: rescan */
	movl	.Lmem_n(%rip), %ecx
	xorl	%eax, %eax
	leaq	.Lmem_slots(%rip), %rdx
1:	cmpl	%ecx, %eax
	jge	2f
	movslq	%eax, %r8
	imulq	$24, %r8, %r8
	cmpq	%rdi, 8(%rdx,%r8)
	je	3f
	incl	%eax
	jmp	1b
2:	xorl	%eax, %eax
	ret
3:	movl	$1, %eax
	ret
	.size	lyn_aot_mem_has, .-lyn_aot_mem_has

	.globl	lyn_aot_mem_hash
	.type	lyn_aot_mem_hash, @function
lyn_aot_mem_hash:
	/* rdi=id → first id with same val (content-addressed) */
	pushq	%rbx
	movq	%rdi, %rbx
	call	lyn_aot_mem_get
	/* rax=val; if miss and id unused, return id */
	movq	%rax, %r9
	movl	.Lmem_n(%rip), %ecx
	xorl	%eax, %eax
	leaq	.Lmem_slots(%rip), %rdx
	/* confirm id exists */
	xorl	%r8d, %r8d
1:	cmpl	%ecx, %r8d
	jge	.Lmh_retid
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	cmpq	%rbx, 8(%rdx,%rax)
	je	.Lmh_scan
	incl	%r8d
	jmp	1b
.Lmh_scan:
	xorl	%r8d, %r8d
2:	cmpl	%ecx, %r8d
	jge	.Lmh_retid
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	cmpq	%r9, (%rdx,%rax)
	je	.Lmh_found
	incl	%r8d
	jmp	2b
.Lmh_found:
	movq	8(%rdx,%rax), %rax
	popq	%rbx
	ret
.Lmh_retid:
	movq	%rbx, %rax
	popq	%rbx
	ret
	.size	lyn_aot_mem_hash, .-lyn_aot_mem_hash

	.globl	lyn_aot_mem_ref
	.type	lyn_aot_mem_ref, @function
lyn_aot_mem_ref:
	/* rdi=hash → id if present else 0 */
	testq	%rdi, %rdi
	jle	1f
	pushq	%rdi
	call	lyn_aot_mem_has
	popq	%rdi
	testl	%eax, %eax
	jz	1f
	movq	%rdi, %rax
	ret
1:	xorl	%eax, %eax
	ret
	.size	lyn_aot_mem_ref, .-lyn_aot_mem_ref

	.globl	lyn_aot_mem_put_acl
	.type	lyn_aot_mem_put_acl, @function
lyn_aot_mem_put_acl:
	/* rdi=val rsi=acl_cstr → id */
	pushq	%rbx
	pushq	%r12
	movq	%rsi, %r12
	call	lyn_aot_mem_put
	movq	%rax, %rbx
	/* set acl on last slot */
	movl	.Lmem_n(%rip), %eax
	decl	%eax
	movslq	%eax, %rax
	imulq	$24, %rax, %rax
	leaq	.Lmem_slots(%rip), %rdx
	movq	%r12, 16(%rdx,%rax)
	movq	%rbx, %rax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_mem_put_acl, .-lyn_aot_mem_put_acl

	.globl	lyn_aot_mem_acl
	.type	lyn_aot_mem_acl, @function
lyn_aot_mem_acl:
	/* rdi=id → acl cstr */
	movl	.Lmem_n(%rip), %ecx
	xorl	%eax, %eax
	leaq	.Lmem_slots(%rip), %rdx
1:	cmpl	%ecx, %eax
	jge	2f
	movslq	%eax, %r8
	imulq	$24, %r8, %r8
	cmpq	%rdi, 8(%rdx,%r8)
	je	3f
	incl	%eax
	jmp	1b
3:	movq	16(%rdx,%r8), %rax
	testq	%rax, %rax
	jnz	4f
2:	leaq	.Lmem_pub(%rip), %rax
4:	ret
	.size	lyn_aot_mem_acl, .-lyn_aot_mem_acl

	.section	.bss
	.align	8
.Linbox_ptr:
	.quad	0
.Llab_name:
	.quad	0
.Llab_payload:
	.quad	0
.Llab_kind:
	.long	0
	.align	8

	.section	.rodata
.Lwf_mode:	.string	"w"
.Lwf_append:	.string	"a"
.Lrf_mode:	.string	"rb"
.Lempty:	.string	""
.Lpfmt:	.string	"%lld\n"
.Loutbox_env:	.string	"LYN_OUTBOX"
.Loutbox_def:	.string	"/tmp/lyn_outbox.jsonl"
.Lwo_fmt:	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
.Lik_key:	.string	"\"k\":"
.Lh_offer_k:	.string	"h.offer"
.Lh_claim_k:	.string	"h.claim"
.Lh_S:	.string	"S"
.Lh_one:	.string	"1"
.Lh_eight:	.string	"8"
.Lspeak_sum:	.string	"t.sum"
.Lspeak_I:	.string	"I"
.Lrk_pub:	.string	"public"
.Lrk_int:	.string	"internal"
.Lrk_sec:	.string	"secret"
.Lvfmt:	.string	"V|%lld"
.Ltnfmt:	.string	"Tn|%lld"
.Linffmt:	.string	"Inf|%lld"
.Ltnpre:	.string	"Tn|"
.Lvpre:	.string	"V|"
.Linfpre:	.string	"Inf|"
.Letag_tn:	.string	"Tn"
.Letag_v:	.string	"V"
.Letag_inf:	.string	"Inf"
.Letag_q:	.string	"?"
.Lbool_t:	.string	"true"
.Lbool_f:	.string	"false"
.Lkit_r:	.string	"r"
.Lsql_path:	.string	"/tmp/lyn_sql_q.sql"
.Lsql_cmd:	.string	"sqlite3 -batch -json :memory: \".read /tmp/lyn_sql_q.sql\" 2>/dev/null"
.Lsh_bad:	.string	"'\";|&`$\n"
.Lsh_rejfmt:	.string	"lyn: kit: bad char 0x%02x at offset %ld (shell metacharacters ' \" ; | & ` $ and newline are rejected)\n"
.Lsh_fmt:	.string	"%s 2>/dev/null"
.Ldec:	.string	"%llu"
.Lpw_fmt:	.string	"{\"source\":\"%s\",\"agent\":\"%s\",\"reason\":\"%s\",\"parent\":\"%s\",\"step\":%lld}"
.Lpw_scanf:	.string	"{\"source\":\"%255[^\"]\",\"agent\":\"%255[^\"]\",\"reason\":\"%255[^\"]\",\"parent\":\"%255[^\"]\",\"step\":%lld}"
.Lf_source:	.string	"source"
.Lf_agent:	.string	"agent"
.Lf_reason:	.string	"reason"
.Lf_parent:	.string	"parent"
.Lf_step:	.string	"step"
.Lf_kind:	.string	"kind"
.Lf_conf:	.string	"confidence"
.Lf_reply:	.string	"reply"
.Lf_body:	.string	"body"
.Lf_fuel:	.string	"fuel"
.Liw_fmt:	.string	"%s|%g|%s|%s|%lld"
.Lmem_pub:	.string	"public"
	.align 8
.Lone:	.double	1.0
.Ldual_magic:
	.quad	0x4455414C00000001		/* DUAL\0\0\0\1 */
	.section	.bss
	.align	8
.Lmem_n:
	.long	0
.Lmem_gid:
	.long	0
.Ldual_mode:
	.long	0
	.align	8
.Lmem_slots:
	.zero	1536				/* 64 × 24 */

#undef malloc
#undef strdup
#undef free
#define LYN_AOT 1
#include "gc.S"
