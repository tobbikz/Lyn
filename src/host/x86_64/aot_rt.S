/* AOT runtime helpers — linked into every `lyn --aot` binary (F-AOT-100).
 * libc only; no Lyn process state. Kits that need host globals stay E400
 * until a fuller runtime is linked.
 */
	.section	.note.GNU-stack,"",@progbits
	.text

	.globl	lyn_aot_write_file
	.type	lyn_aot_write_file, @function
lyn_aot_write_file:
	/* rdi=path, rsi=content → rax=0 ok / 1 err */
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %r12
	leaq	.Lwf_mode(%rip), %rsi
	movq	%rbx, %rdi
	call	fopen@PLT
	testq	%rax, %rax
	jz	.Lwf_err
	movq	%rax, %rbx
	movq	%r12, %rdi
	movq	%rax, %rsi
	call	fputs@PLT
	movq	%rbx, %rdi
	call	fclose@PLT
	xorl	%eax, %eax
	popq	%r12
	popq	%rbx
	ret
.Lwf_err:
	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_aot_write_file, .-lyn_aot_write_file

	.globl	lyn_aot_read_file
	.type	lyn_aot_read_file, @function
lyn_aot_read_file:
	/* rdi=path → rax=malloc'd NUL-terminated bytes; miss → malloc "" */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	leaq	.Lrf_mode(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	jz	.Lrf_miss
	movq	%rax, %rbx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movl	$2, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	movq	%rax, %r12
	testq	%r12, %r12
	js	.Lrf_close_fail
	movq	%rbx, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	fseek@PLT
	leaq	1(%r12), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lrf_close_fail
	movq	%rax, %r13
	movq	%rax, %rdi
	movl	$1, %esi
	movq	%r12, %rdx
	movq	%rbx, %rcx
	call	fread@PLT
	movb	$0, 0(%r13,%r12)
	movq	%rbx, %rdi
	call	fclose@PLT
	movq	%r13, %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lrf_close_fail:
	movq	%rbx, %rdi
	call	fclose@PLT
.Lrf_miss:
	movl	$1, %edi
	call	malloc@PLT
	testq	%rax, %rax
	jz	.Lrf_null
	movb	$0, (%rax)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lrf_null:
	xorl	%eax, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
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
	pushq	%rax
	movq	%rax, %rdi
	movl	$65536, %esi
	leaq	.Lwo_fmt(%rip), %rdx
	movq	%rbx, %rcx
	movq	%r12, %r8
	movq	%r13, %r9
	pushq	%r15
	pushq	%r14
	xorl	%eax, %eax
	call	snprintf@PLT
	addq	$16, %rsp
	popq	%rax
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

	.section	.bss
	.align	8
.Linbox_ptr:
	.quad	0

	.section	.rodata
.Lwf_mode:	.string	"w"
.Lrf_mode:	.string	"rb"
.Lempty:	.string	""
.Lwo_fmt:	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
.Lik_key:	.string	"\"k\":"
.Lh_offer_k:	.string	"h.offer"
.Lh_claim_k:	.string	"h.claim"
.Lh_S:	.string	"S"
.Lh_one:	.string	"1"
.Lh_eight:	.string	"8"
.Lspeak_sum:	.string	"t.sum"
.Lspeak_I:	.string	"I"
