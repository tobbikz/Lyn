/* prof.S — what a program costs: `lyn prof`, `lyn stat`, and `m` / `w` in `lyn debug`.
 *
 * lyn prof FILE           run in the evaluator; report on stderr: time, memory, disk,
 *                         collector, then functions and source lines by CPU time
 * lyn --cover-run FILE    what lyn cover (tools/cmd/cover.lyn) runs: each statement and each way of a branch that ran,
 *                         to the file LYN_COVER_OUT says
 * lyn stat [-n RUNS] FILE cost of eval, of building, and of the native binary
 *
 * CPU time is sampled (SIGPROF, about 1 ms); calls and bytes allocated are exact: values, texts, what grows where it is, ffi_mem.
 * LYN_PROF_ALLOC=1: also each function that ran and its bytes, one line each, for lyn profcmp.
 */
	.section	.note.GNU-stack,"",@progbits
	/* resource snapshot */
	.set	R_WALL, 0			/* ns */
	.set	R_USER, 8			/* us */
	.set	R_SYS, 16			/* us */
	.set	R_PEAK, 24			/* KiB */
	.set	R_RSS, 32			/* KiB */
	.set	R_IO, 40			/* rchar wchar syscr syscw read_bytes write_bytes */
	.set	R_MINF, 88
	.set	R_MAJF, 96
	.set	R_VCS, 104
	.set	R_ICS, 112
	.set	R_ALLOC, 120			/* bytes allocated by the evaluator */
	.set	R_NET, 128			/* came in, went out, connections */
	.set	R_SIZE, 152
	.set	HASHN, 4096
	.text

/* rdi = snapshot to fill */
	.globl	res_snap
	.type	res_snap, @function
res_snap:
	pushq	%rbx
	pushq	%r12
	subq	$152, %rsp
	movq	%rdi, %rbx
	call	net_begin
	movq	net_c(%rip), %rcx
	testq	%rcx, %rcx
	je	1f
	movdqu	(%rcx), %xmm0
	movups	%xmm0, R_NET(%rbx)
	movq	16(%rcx), %rax
	movq	%rax, R_NET+16(%rbx)
1:
	movl	$1, %edi
	movq	%rsp, %rsi
	call	clock_gettime@PLT
	imulq	$1000000000, (%rsp), %rax
	addq	8(%rsp), %rax
	movq	%rax, R_WALL(%rbx)
	xorl	%edi, %edi
	movq	%rsp, %rsi
	call	getrusage@PLT
	movq	%rsp, %rdi
	movq	%rbx, %rsi
	call	res_from_ru
	movq	$0, R_RSS(%rbx)
	leaq	p_statm(%rip), %rdi
	movq	%rsp, %rsi
	movl	$2, %edx
	call	res_nums
	movq	8(%rsp), %rax
	shlq	$2, %rax			/* pages */
	movq	%rax, R_RSS(%rbx)
	leaq	p_io(%rip), %rdi
	leaq	R_IO(%rbx), %rsi
	movl	$6, %edx
	call	res_nums
movq	gc_total(%rip), %rax
	addq	gc_used(%rip), %rax
	movq	%rax, R_ALLOC(%rbx)
	addq	$152, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	res_snap, .-res_snap

/* rdi a file of the system, rsi where the first edx numbers in it go */
	.type	res_nums, @function
res_nums:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$1024, %rsp
	movq	%rsi, %rbx
	movl	%edx, %r12d
	xorl	%esi, %esi
	call	open@PLT
	movl	%eax, %r13d
	xorl	%edx, %edx
	testl	%eax, %eax
	js	1f
	movl	%eax, %edi
	movq	%rsp, %rsi
	movl	$1023, %edx
	call	read@PLT
	xorl	%edx, %edx
	testq	%rax, %rax
	cmovnsq	%rax, %rdx
	pushq	%rdx
	pushq	%rdx
	movl	%r13d, %edi
	call	close@PLT
	popq	%rdx
	popq	%rdx
1:	movb	$0, (%rsp,%rdx)
	movq	%rsp, %rsi
2:	xorl	%eax, %eax
3:	movzbl	(%rsi), %ecx			/* up to a digit */
	testl	%ecx, %ecx
	je	5f
	incq	%rsi
	subl	$'0', %ecx
	cmpl	$9, %ecx
	ja	3b
4:	leaq	(%rax,%rax,4), %rax
	leaq	(%rcx,%rax,2), %rax
	movzbl	(%rsi), %ecx
	subl	$'0', %ecx
	cmpl	$9, %ecx
	ja	5f
	incq	%rsi
	jmp	4b
5:	movq	%rax, (%rbx)
	addq	$8, %rbx
	decl	%r12d
	jne	2b
	addq	$1024, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi=struct rusage rsi=snapshot */
	.type	res_from_ru, @function
res_from_ru:
	imulq	$1000000, (%rdi), %rax
	addq	8(%rdi), %rax
	movq	%rax, R_USER(%rsi)
	imulq	$1000000, 16(%rdi), %rax
	addq	24(%rdi), %rax
	movq	%rax, R_SYS(%rsi)
	movq	32(%rdi), %rax
	movq	%rax, R_PEAK(%rsi)
	movq	64(%rdi), %rax
	movq	%rax, R_MINF(%rsi)
	movq	72(%rdi), %rax
	movq	%rax, R_MAJF(%rsi)
	movq	128(%rdi), %rax
	movq	%rax, R_VCS(%rsi)
	movq	136(%rdi), %rax
	movq	%rax, R_ICS(%rsi)
	/* disk as the kernel counts it for a finished child: 512-byte blocks */
	movq	88(%rdi), %rax
	shlq	$9, %rax
	movq	%rax, R_IO+32(%rsi)
	movq	96(%rdi), %rax
	shlq	$9, %rax
	movq	%rax, R_IO+40(%rsi)
	ret
	.size	res_from_ru, .-res_from_ru

/* rdi=FILE* rsi=from rdx=to: totals between two snapshots */
	.globl	res_print
	.type	res_print, @function
res_print:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	/* time */
	movq	R_WALL(%r13), %rax
	subq	R_WALL(%r12), %rax
	cvtsi2sdq	%rax, %xmm0
	divsd	p_1e6(%rip), %xmm0
	movq	R_USER(%r13), %rax
	subq	R_USER(%r12), %rax
	cvtsi2sdq	%rax, %xmm1
	divsd	p_1e3(%rip), %xmm1
	movq	R_SYS(%r13), %rax
	subq	R_SYS(%r12), %rax
	cvtsi2sdq	%rax, %xmm2
	divsd	p_1e3(%rip), %xmm2
	movapd	%xmm1, %xmm3
	addsd	%xmm2, %xmm3
	mulsd	p_100(%rip), %xmm3
	divsd	%xmm0, %xmm3
	movq	%rbx, %rdi
	leaq	p_time(%rip), %rsi
	movl	$4, %eax
	call	fprintf@PLT
	/* memory */
	cvtsi2sdq	R_RSS(%r13), %xmm0
	divsd	p_1024(%rip), %xmm0
	cvtsi2sdq	R_PEAK(%r13), %xmm1
	divsd	p_1024(%rip), %xmm1
	movq	%rbx, %rdi
	leaq	p_mem(%rip), %rsi
	movl	$2, %eax
	call	fprintf@PLT
	movq	R_ALLOC(%r13), %rax
	subq	R_ALLOC(%r12), %rax
	cvtsi2sdq	%rax, %xmm0
	divsd	p_mb(%rip), %xmm0
	cvtsi2sdq	gc_live(%rip), %xmm1
	divsd	p_mb(%rip), %xmm1
	cvtsi2sdq	gc_ns(%rip), %xmm2
	divsd	p_1e6(%rip), %xmm2
	movq	%rbx, %rdi
	leaq	p_gc(%rip), %rsi
	movq	gc_runs(%rip), %rdx
	movl	$3, %eax
	call	fprintf@PLT
	/* disk */
	movq	R_IO+32(%r13), %rax
	subq	R_IO+32(%r12), %rax
	cvtsi2sdq	%rax, %xmm0
	divsd	p_1024(%rip), %xmm0
	movq	R_IO+40(%r13), %rax
	subq	R_IO+40(%r12), %rax
	cvtsi2sdq	%rax, %xmm1
	divsd	p_1024(%rip), %xmm1
	movq	%rbx, %rdi
	leaq	p_disk(%rip), %rsi
	movl	$2, %eax
	call	fprintf@PLT
	movq	R_IO(%r13), %rax
	subq	R_IO(%r12), %rax
	cvtsi2sdq	%rax, %xmm0
	divsd	p_1024(%rip), %xmm0
	movq	R_IO+8(%r13), %rax
	subq	R_IO+8(%r12), %rax
	cvtsi2sdq	%rax, %xmm1
	divsd	p_1024(%rip), %xmm1
	movq	R_IO+16(%r13), %rdx
	subq	R_IO+16(%r12), %rdx
	movq	R_IO+24(%r13), %rcx
	subq	R_IO+24(%r12), %rcx
	movq	%rbx, %rdi
	leaq	p_files(%rip), %rsi
	movl	$2, %eax
	call	fprintf@PLT
	movq	R_NET(%r13), %rax
	subq	R_NET(%r12), %rax
	cvtsi2sdq	%rax, %xmm0
	divsd	p_1024(%rip), %xmm0
	movq	R_NET+8(%r13), %rax
	subq	R_NET+8(%r12), %rax
	cvtsi2sdq	%rax, %xmm1
	divsd	p_1024(%rip), %xmm1
	movq	R_NET+16(%r13), %rdx
	subq	R_NET+16(%r12), %rdx
	movq	%rbx, %rdi
	leaq	p_net(%rip), %rsi
	movl	$2, %eax
	call	fprintf@PLT
	movq	R_MINF(%r13), %rdx
	subq	R_MINF(%r12), %rdx
	movq	R_MAJF(%r13), %rcx
	subq	R_MAJF(%r12), %rcx
	movq	R_VCS(%r13), %r8
	subq	R_VCS(%r12), %r8
	movq	R_ICS(%r13), %r9
	subq	R_ICS(%r12), %r9
	movq	%rbx, %rdi
	leaq	p_sys(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	res_print, .-res_print

/* ---- lyn debug: m (totals so far) and w (cost of the last step) ---- */
	.globl	prof_dbg_begin
prof_dbg_begin:
	leaq	p_s0(%rip), %rdi
	jmp	res_snap
	.globl	prof_dbg_m
prof_dbg_m:
	subq	$8, %rsp
	leaq	p_s1(%rip), %rdi
	call	res_snap
	leaq	stdout(%rip), %rax
	movq	(%rax), %rdi
	leaq	p_s0(%rip), %rsi
	leaq	p_s1(%rip), %rdx
	call	res_print
	addq	$8, %rsp
	ret
	/* the program resumes: remember CPU clock and bytes */
	.globl	prof_dbg_go
prof_dbg_go:
	subq	$24, %rsp
	movl	$2, %edi			/* CLOCK_PROCESS_CPUTIME_ID */
	movq	%rsp, %rsi
	call	clock_gettime@PLT
	imulq	$1000000000, (%rsp), %rax
	addq	8(%rsp), %rax
	movq	%rax, p_t0(%rip)
	movq	gc_total(%rip), %rax
	addq	gc_used(%rip), %rax
	movq	%rax, p_a0(%rip)
	addq	$24, %rsp
	ret
	/* it stopped: print what the step cost */
	.globl	prof_dbg_w
prof_dbg_w:
	subq	$24, %rsp
	cmpq	$0, p_t0(%rip)
	je	1f
	movl	$2, %edi
	movq	%rsp, %rsi
	call	clock_gettime@PLT
	imulq	$1000000000, (%rsp), %rax
	addq	8(%rsp), %rax
	subq	p_t0(%rip), %rax
	cvtsi2sdq	%rax, %xmm0
	divsd	p_1e3(%rip), %xmm0
	movq	gc_total(%rip), %rsi
	addq	gc_used(%rip), %rsi
	subq	p_a0(%rip), %rsi
	leaq	p_step(%rip), %rdi
	movl	$1, %eax
	call	printf@PLT
1:	addq	$24, %rsp
	ret

/* ---- lyn prof ---- */
	.globl	prof_start
	.type	prof_start, @function
prof_start:
	subq	$168, %rsp
	/* per function: calls, bytes, self samples, total samples, stamp */
	movslq	nfns(%rip), %rdi
	incq	%rdi
	movl	$40, %esi
	call	calloc@PLT
	movq	%rax, p_fn(%rip)
	leaq	p_s0(%rip), %rdi
	call	res_snap
	leaq	prof_report(%rip), %rdi
	call	atexit@PLT
	movq	%rsp, %rdi
	xorl	%eax, %eax
	movl	$19, %ecx
	rep stosq
	leaq	prof_tick(%rip), %rax
	movq	%rax, (%rsp)
	movl	$0x10000000, 136(%rsp)		/* SA_RESTART */
	movl	$27, %edi			/* SIGPROF */
	movq	%rsp, %rsi
	xorl	%edx, %edx
	call	sigaction@PLT
	movq	$0, (%rsp)
	movq	$1000, 8(%rsp)
	movq	$0, 16(%rsp)
	movq	$1000, 24(%rsp)
	movl	$2, %edi			/* ITIMER_PROF */
	movq	%rsp, %rsi
	xorl	%edx, %edx
	call	setitimer@PLT
	addq	$168, %rsp
	ret
	.size	prof_start, .-prof_start

/* fn* in rax → its record in rax. Clobbers rdx, rcx. What a closure is made of (jclos) is not one of fns: all of them have the one after
 * the last */
	.type	prof_rec, @function
prof_rec:
	subq	fns(%rip), %rax
	xorl	%edx, %edx
	movl	$96, %ecx
	divq	%rcx
	movslq	nfns(%rip), %rcx
	cmpq	%rcx, %rax
	cmovaq	%rcx, %rax
	leaq	(%rax,%rax,4), %rax
	shlq	$3, %rax
	addq	p_fn(%rip), %rax
	ret
	.size	prof_rec, .-prof_rec

/* one call of the fn in %r15. Keeps every register. */
	.globl	prof_call
	.type	prof_call, @function
prof_call:
	pushq	%rax
	pushq	%rdx
	pushq	%rcx
	movq	%r15, %rax
	call	prof_rec
	incq	(%rax)
	popq	%rcx
	popq	%rdx
	popq	%rax
	ret
	.size	prof_call, .-prof_call

/* %rbx bytes allocated. Keeps every register. */
	.globl	prof_alloc
	.type	prof_alloc, @function
prof_alloc:
	pushq	%rax
	pushq	%rdx
	pushq	%rcx
	movslq	call_depth(%rip), %rcx
	leaq	-1(%rcx), %rax
	cmpq	$4094, %rax
	ja	1f
	leaq	run_fn_arr(%rip), %rax
	movq	(%rax,%rcx,8), %rax
	testq	%rax, %rax
	je	1f
	call	prof_rec
	addq	%rbx, 8(%rax)
1:	popq	%rcx
	popq	%rdx
	popq	%rax
	ret
	.size	prof_alloc, .-prof_alloc

/* SIGPROF: charge the running line and function; every caller once for its total */
	.type	prof_tick, @function
prof_tick:
	incq	p_ticks(%rip)
	cmpl	$0, gc_busy(%rip)
	je	1f
	incq	p_gcticks(%rip)
1:	movslq	call_depth(%rip), %rsi
	leaq	-1(%rsi), %rax
	cmpq	$4094, %rax
	ja	9f
	leaq	run_loc_arr(%rip), %rax
	movl	(%rax,%rsi,4), %edi
	testl	%edi, %edi
	je	3f
	/* open addressing by packed position */
	imull	$0x9E3779B1, %edi, %eax
	shrl	$20, %eax
	leaq	p_lines(%rip), %r8
	movl	$HASHN, %ecx
2:	cmpl	%edi, (%r8,%rax,8)
	je	4f
	cmpl	$0, (%r8,%rax,8)
	je	5f
	incl	%eax
	andl	$HASHN-1, %eax
	decl	%ecx
	jne	2b
	jmp	3f
5:	movl	%edi, (%r8,%rax,8)
4:	incl	4(%r8,%rax,8)
3:	leaq	run_fn_arr(%rip), %r9
	movq	(%r9,%rsi,8), %rax
	testq	%rax, %rax
	je	9f
	call	prof_rec
	incq	16(%rax)
	movq	p_ticks(%rip), %r10
6:	movq	(%r9,%rsi,8), %rax
	testq	%rax, %rax
	je	7f
	call	prof_rec
	cmpq	%r10, 32(%rax)
	je	7f
	movq	%r10, 32(%rax)
	incq	24(%rax)
7:	decq	%rsi
	jg	6b
9:	ret
	.size	prof_tick, .-prof_tick

/* atexit: also runs when the program ends with an error */
	.type	prof_report, @function
prof_report:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$32, %rsp
	movl	$0, prof_on(%rip)
	movq	$0, (%rsp)
	movq	$0, 8(%rsp)
	movq	$0, 16(%rsp)
	movq	$0, 24(%rsp)
	movl	$2, %edi
	movq	%rsp, %rsi
	xorl	%edx, %edx
	call	setitimer@PLT
	leaq	p_s1(%rip), %rdi
	call	res_snap
	xorl	%edi, %edi
	call	fflush@PLT
	leaq	stderr(%rip), %rax
	movq	(%rax), %rbx
	movq	%rbx, %rdi
	leaq	p_s0(%rip), %rsi
	leaq	p_s1(%rip), %rdx
	call	res_print
	/* functions: repeated selection of the largest self, then bytes, then calls */
	movq	%rbx, %rsi
	leaq	p_fhead(%rip), %rdi
	call	fputs@PLT
	movl	$15, %r15d
.Lpp_f:
	xorl	%r12d, %r12d
	movl	$-1, %r13d
	movq	p_fn(%rip), %r8
1:	cmpl	nfns(%rip), %r12d
	jg	4f
	leaq	(%r12,%r12,4), %rax
	leaq	(%r8,%rax,8), %rax
	cmpq	$0, (%rax)			/* never called or already printed */
	jle	3f
	testl	%r13d, %r13d
	js	2f
	movq	16(%rax), %rcx
	cmpq	16(%r14), %rcx
	ja	2f
	jb	3f
	movq	8(%rax), %rcx
	cmpq	8(%r14), %rcx
	ja	2f
	jb	3f
	movq	(%rax), %rcx
	cmpq	(%r14), %rcx
	jbe	3f
2:	movl	%r12d, %r13d
	movq	%rax, %r14
3:	incl	%r12d
	jmp	1b
4:	testl	%r13d, %r13d
	js	.Lpp_l
	movq	16(%r14), %rax
	call	.Lpp_pct
	movapd	%xmm0, %xmm3
	movq	24(%r14), %rax
	call	.Lpp_pct
	movapd	%xmm0, %xmm1
	movapd	%xmm3, %xmm0
	cvtsi2sdq	8(%r14), %xmm2
	divsd	p_1024(%rip), %xmm2
	movslq	%r13d, %rax
	leaq	(%rax,%rax,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	(%r14), %rdx
	leaq	p_clos(%rip), %rcx
	leaq	p_closa(%rip), %r8
	cmpl	nfns(%rip), %r13d
	je	41f
	movq	(%rax), %rcx
	movq	8(%rax), %r8
41:
	movq	%rbx, %rdi
	leaq	p_frow(%rip), %rsi
	movl	$3, %eax
	call	fprintf@PLT
	negq	(%r14)
	decl	%r15d
	jne	.Lpp_f
.Lpp_l:
	leaq	p_envall(%rip), %rdi		/* #802: LYN_PROF_ALLOC=1, every function that ran and its bytes, exact and always in one order */
	call	getenv@PLT
	testq	%rax, %rax
	je	.Lpp_l2
	xorl	%r12d, %r12d
8:	cmpl	nfns(%rip), %r12d
	jg	.Lpp_l2
	movq	p_fn(%rip), %r8
	leaq	(%r12,%r12,4), %rax
	leaq	(%r8,%rax,8), %r14
	cmpq	$0, (%r14)			/* never called */
	je	9f
	movslq	%r12d, %rax
	leaq	(%rax,%rax,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	leaq	p_clos(%rip), %rcx
	leaq	p_closa(%rip), %r8
	cmpl	nfns(%rip), %r12d
	je	81f
	movq	(%rax), %rcx
	movq	8(%rax), %r8
81:	movq	%rbx, %rdi
	leaq	p_arow(%rip), %rsi
	movq	8(%r14), %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
9:	incl	%r12d
	jmp	8b
.Lpp_l2:
	cmpq	$0, p_ticks(%rip)
	je	.Lpp_out
	movq	%rbx, %rsi
	leaq	p_lhead(%rip), %rdi
	call	fputs@PLT
	movl	$10, %r15d
5:	leaq	p_lines(%rip), %r14
	xorl	%r12d, %r12d
	xorl	%eax, %eax
6:	cmpl	4(%r14,%r12,8), %eax
	jae	7f
	movl	4(%r14,%r12,8), %eax
	movl	%r12d, %r13d
7:	incl	%r12d
	cmpl	$HASHN, %r12d
	jb	6b
	testl	%eax, %eax
	je	.Lpp_out
	call	.Lpp_pct
	movslq	%r13d, %r13
	movl	(%r14,%r13,8), %edi
	movl	$0, 4(%r14,%r13,8)
	movsd	%xmm0, (%rsp)
	call	dbg_unpack
	movq	%rax, %rcx
	movq	%rax, 8(%rsp)
	movl	%edx, %r8d
	movl	%edx, 16(%rsp)
	movsd	(%rsp), %xmm0
	movq	%rbx, %rdi
	leaq	p_lrow(%rip), %rsi
	movq	%rcx, %rdx
	movl	%r8d, %ecx
	movl	$1, %eax
	call	fprintf@PLT
	movq	8(%rsp), %rdi
	movl	16(%rsp), %esi
	movq	%rbx, %rdx
	call	dbg_src_to
	decl	%r15d
	jne	5b
.Lpp_out:
	addq	$32, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lpp_pct:					/* rax ticks → xmm0 percent */
	cvtsi2sdq	%rax, %xmm0
	movq	p_ticks(%rip), %rax
	testq	%rax, %rax
	jne	8f
	incq	%rax
8:	cvtsi2sdq	%rax, %xmm4
	mulsd	p_100(%rip), %xmm0
	divsd	%xmm4, %xmm0
	ret
	.size	prof_report, .-prof_report

/* ---- lyn stat ---- */
/* edi=argc rsi=argv → exit code */
	.globl	lyn_stat_main
	.type	lyn_stat_main, @function
lyn_stat_main:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$88, %rsp			/* 0 argv[6] */
	movl	%edi, %r12d
	movq	%rsi, %r13
	movl	$5, %r14d
	movl	$2, %ebx
	cmpl	$3, %r12d
	jl	.Lst_use
	movq	16(%r13), %rax
	cmpw	$0x6e2d, (%rax)			/* "-n" */
	jne	1f
	cmpl	$5, %r12d
	jl	.Lst_use
	movq	24(%r13), %rdi
	call	atoi@PLT
	movl	%eax, %r14d
	leal	-1(%rax), %eax
	cmpl	$99, %eax
	ja	.Lst_use
	movl	$4, %ebx
1:	movq	(%r13,%rbx,8), %r13		/* file */
	movl	%r14d, st_runs(%rip)
	leaq	p_shead(%rip), %rdi
	movl	%r14d, %esi
	xorl	%eax, %eax
	call	printf@PLT
	leaq	st_dir(%rip), %rdi
	call	mkdtemp@PLT
	testq	%rax, %rax
	je	.Lst_out
	leaq	st_net(%rip), %rdi
	movl	$96, %esi
	leaq	p_netf(%rip), %rdx
	leaq	st_dir(%rip), %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	st_env(%rip), %rdi
	movl	$128, %esi
	leaq	p_nete(%rip), %rdx
	leaq	st_net(%rip), %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	st_env(%rip), %rdi
	call	putenv@PLT
	movq	%r13, %rdi
	call	strlen@PLT
	cmpq	$4, %rax
	jbe	.Lst_made
	leaq	-4(%r13,%rax), %rdi
	leaq	p_lyn(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	1f
.Lst_made:					/* already a program (#1054) */
	movq	%r13, (%rsp)
	movq	$0, 8(%rsp)
	leaq	p_nnat(%rip), %rdi
	movq	%rsp, %rsi
	call	st_measure
	jmp	.Lst_cnet
1:	leaq	p_self(%rip), %rbx
	movq	%rbx, (%rsp)
	leaq	p_eval(%rip), %rax
	movq	%rax, 8(%rsp)
	movq	%r13, 16(%rsp)
	movq	$0, 24(%rsp)
	leaq	p_neval(%rip), %rdi
	movq	%rsp, %rsi
	call	st_measure
	leaq	st_bin(%rip), %rdi
	movl	$64, %esi
	leaq	p_binf(%rip), %rdx
	leaq	st_dir(%rip), %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	p_aot(%rip), %rax
	movq	%rax, 8(%rsp)
	movq	%r13, 16(%rsp)
	leaq	p_o(%rip), %rax
	movq	%rax, 24(%rsp)
	leaq	st_bin(%rip), %rax
	movq	%rax, 32(%rsp)
	movq	$0, 40(%rsp)
	leaq	p_nbuild(%rip), %rdi
	movq	%rsp, %rsi
	call	st_measure
	testl	%eax, %eax
	jne	.Lst_gap
	leaq	st_bin(%rip), %rax
	movq	%rax, (%rsp)
	movq	$0, 8(%rsp)
	leaq	p_nnat(%rip), %rdi
	movq	%rsp, %rsi
	call	st_measure
	jmp	.Lst_clean
.Lst_gap:
	leaq	p_gap(%rip), %rdi
	call	puts@PLT
.Lst_clean:
	leaq	st_bin(%rip), %rdi
	call	unlink@PLT
	leaq	st_asm(%rip), %rdi
	movl	$80, %esi
	leaq	p_asmf(%rip), %rdx
	leaq	st_bin(%rip), %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	st_asm(%rip), %rdi
	call	unlink@PLT
.Lst_cnet:					/* the network counts and their folder, made for both ways */
	leaq	st_net(%rip), %rdi
	call	unlink@PLT
	leaq	st_dir(%rip), %rdi
	call	rmdir@PLT
.Lst_out:
	xorl	%eax, %eax
	jmp	.Lst_ret
.Lst_use:
	leaq	stderr(%rip), %rax
	movq	(%rax), %rsi
	leaq	p_suse(%rip), %rdi
	call	fputs@PLT
	movl	$2, %eax
.Lst_ret:
	addq	$88, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	lyn_stat_main, .-lyn_stat_main

/* rdi=row name rsi=argv: run it st_runs times, print the run with the median wall time
 * → eax exit code of the last run */
	.type	st_measure, @function
st_measure:
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$176, %rsp			/* 0 rusage · 144 status · 152 ts */
	movq	%rdi, %r12
	movq	%rsi, %r13
	xorl	%edi, %edi
	call	fflush@PLT
	xorl	%ebx, %ebx
1:	movl	%ebx, 168(%rsp)
	imulq	$R_SIZE, %rbx, %r14
	leaq	st_res(%rip), %rax
	addq	%rax, %r14
	leaq	152(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	imulq	$1000000000, 152(%rsp), %rbp
	addq	160(%rsp), %rbp
	leaq	st_net(%rip), %rdi
	call	unlink@PLT
	call	vfork@PLT
	testl	%eax, %eax
	jne	3f
	leaq	p_null(%rip), %rdi
	movl	$2, %esi
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %edi
	movl	$1, %esi
	call	dup2@PLT
	movl	$1, %edi
	movl	$2, %esi
	call	dup2@PLT
	movq	(%r13), %rdi
	movq	%r13, %rsi
	call	execv@PLT
	movl	$127, %edi
	call	_exit@PLT
3:	movl	%eax, %edi
	leaq	144(%rsp), %rsi
	xorl	%edx, %edx
	movq	%rsp, %rcx
	call	wait4@PLT
	leaq	152(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	imulq	$1000000000, 152(%rsp), %rax
	addq	160(%rsp), %rax
	subq	%rbp, %rax
	movq	%rax, R_WALL(%r14)
	movq	%rsp, %rdi
	movq	%r14, %rsi
	call	res_from_ru
	movq	$0, R_NET(%r14)
	movq	$0, R_NET+8(%r14)
	movq	$0, R_NET+16(%r14)
	leaq	st_net(%rip), %rdi
	xorl	%esi, %esi
	xorl	%eax, %eax
	call	open@PLT
	testl	%eax, %eax
	js	2f
	movl	%eax, %ebx
	movl	%ebx, %edi
	leaq	R_NET(%r14), %rsi
	movl	$24, %edx
	call	read@PLT
	movl	%ebx, %edi
	call	close@PLT
2:	movl	168(%rsp), %ebx
	incl	%ebx
	cmpl	st_runs(%rip), %ebx
	jl	1b
	leaq	st_res(%rip), %rdi
	movslq	%ebx, %rsi
	movl	$R_SIZE, %edx
	leaq	st_cmp(%rip), %rcx
	call	qsort@PLT
	leaq	st_res(%rip), %rcx
	cvtsi2sdq	R_WALL(%rcx), %xmm1	/* best */
	divsd	p_1e6(%rip), %xmm1
	shrl	%ebx
	imulq	$R_SIZE, %rbx, %r14
	addq	%rcx, %r14
	cvtsi2sdq	R_WALL(%r14), %xmm0
	divsd	p_1e6(%rip), %xmm0
	movq	R_USER(%r14), %rax
	addq	R_SYS(%r14), %rax
	cvtsi2sdq	%rax, %xmm2
	divsd	p_1e3(%rip), %xmm2
	cvtsi2sdq	R_PEAK(%r14), %xmm3
	divsd	p_1024(%rip), %xmm3
	cvtsi2sdq	R_IO+32(%r14), %xmm4
	divsd	p_1024(%rip), %xmm4
	cvtsi2sdq	R_IO+40(%r14), %xmm5
	divsd	p_1024(%rip), %xmm5
	movq	R_MINF(%r14), %rdx
	addq	R_MAJF(%r14), %rdx
	movq	R_VCS(%r14), %rcx
	addq	R_ICS(%r14), %rcx
	leaq	p_srow(%rip), %rdi
	movq	%r12, %rsi
	movl	$6, %eax
	call	printf@PLT
	movl	144(%rsp), %eax
	testl	$0x7f, %eax
	je	4f
	andl	$0x7f, %eax
	addl	$128, %eax
	jmp	5f
4:	shrl	$8, %eax
	andl	$0xff, %eax
5:	movl	%eax, %ebx
	testl	%eax, %eax
	je	6f
	leaq	p_exit(%rip), %rdi
	movl	%ebx, %esi
	xorl	%eax, %eax
	call	printf@PLT
6:	movl	$10, %edi
	call	putchar@PLT
	movq	R_NET(%r14), %rax
	cvtsi2sdq	%rax, %xmm0
	divsd	p_1024(%rip), %xmm0
	movq	R_NET+8(%r14), %rax
	cvtsi2sdq	%rax, %xmm1
	divsd	p_1024(%rip), %xmm1
	movq	R_NET+16(%r14), %rdx
	leaq	p_snet(%rip), %rdi
	movq	%r12, %rsi
	movl	$2, %eax
	call	printf@PLT
	movl	%ebx, %eax
	addq	$176, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
st_cmp:
	movq	R_WALL(%rdi), %rax
	xorl	%ecx, %ecx
	cmpq	R_WALL(%rsi), %rax
	setg	%cl
	setl	%al
	movzbl	%al, %eax
	subl	%eax, %ecx
	movl	%ecx, %eax
	ret
	.size	st_measure, .-st_measure

/* #633: if lyn stat asked, count the network of this run and leave the three numbers */
	.globl	net_stat_arm
	.type	net_stat_arm, @function
net_stat_arm:
	subq	$8, %rsp
	leaq	p_nete0(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	9f
	movq	%rax, st_netp(%rip)
	call	net_begin
	leaq	net_stat_write(%rip), %rdi
	call	atexit@PLT
9:	addq	$8, %rsp
	ret
	.size	net_stat_arm, .-net_stat_arm

	.type	net_stat_write, @function
net_stat_write:
	pushq	%rbx
	movq	st_netp(%rip), %rdi
	testq	%rdi, %rdi
	je	9f
	movl	$577, %esi			/* O_WRONLY|O_CREAT|O_TRUNC */
	movl	$384, %edx
	xorl	%eax, %eax
	call	open@PLT
	testl	%eax, %eax
	js	9f
	movl	%eax, %ebx
	movq	net_c(%rip), %rsi
	testq	%rsi, %rsi
	jne	1f
	leaq	st_zero(%rip), %rsi
1:	movl	%ebx, %edi
	movl	$24, %edx
	call	write@PLT
	movl	%ebx, %edi
	call	close@PLT
9:	popq	%rbx
	ret
	.size	net_stat_write, .-net_stat_write

	.section	.rodata
	.align	8
p_1e6:	.double	1000000.0
p_1e3:	.double	1000.0
p_100:	.double	100.0
p_1024:	.double	1024.0
p_mb:	.double	1048576.0
p_statm: .string "/proc/self/statm"
p_io:	.string	"/proc/self/io"
p_time:	.string	"  time    %.2f ms wall   %.2f ms cpu in program   %.2f ms cpu in system   (%.0f%% cpu)\n"
p_mem:	.string	"  memory  %.1f MB now   %.1f MB peak\n"
p_gc:	.string	"  values  %.2f MB allocated   %.2f MB live at last collection   %lld collections, %.2f ms\n"
p_net:	.string	"  network %.3f KB in   %.3f KB out   %lld connections\n"
p_disk:	.string	"  disk    %.1f KB read   %.1f KB written\n"
p_files: .string "  files   %.1f KB read in %lld calls   %.1f KB written in %lld calls   (pipes and terminal included)\n"
p_sys:	.string	"  system  %lld page faults (%lld from disk)   %lld waits   %lld preemptions\n"
p_step:	.string	"  cost of the step: %.1f us cpu, %lld bytes allocated\n"
p_fhead: .string "\n    self   total      calls   allocated  function\n"
p_clos:	.string	"closures"
p_closa: .string "all"
p_envall: .string "LYN_PROF_ALLOC"
p_arow:	.string	"lyn-prof-alloc\t%lld\t%s.%s\n"
p_frow:	.string	"  %5.1f%%  %5.1f%% %10lld %8.1f KB  %s.%s\n"
p_lhead: .string "\n    self  line\n"
p_lrow:	.string	"  %5.1f%%  %s:%d"
p_shead: .string "            wall ms   best ms    cpu ms   peak MB   read KB  write KB   faults  switches   (median of %d)\n"
p_srow:	.string	"  %-7s %9.2f %9.2f %9.2f %9.1f %9.1f %9.1f %8lld %9lld"
p_exit:	.string	"   exit %d"
p_neval: .string "run"
p_nbuild: .string "build"
p_nnat:	.string	"file"
p_gap:	.string	"  file    not available: it does not compile"
p_self:	.string	"/proc/self/exe"
p_eval:	.string	"--eval"
p_aot:	.string	"--aot"
p_o:	.string	"-o"
p_binf:	.string	"%s/run"
p_asmf:	.string	"%s.aot.S"
p_null:	.string	"/dev/null"
p_suse:	.string	"usage: lyn stat [-n RUNS] FILE\n"
p_snet:	.string	"  %-7s network %.3f KB in   %.3f KB out   %lld connections\n"
p_netf:	.string	"%s/net"
p_nete:	.string	"LYN_STAT_NET=%s"
p_nete0: .string	"LYN_STAT_NET"
p_lyn:	.string	".lyn"

	.data
st_dir:	.string	"/tmp/lyn-XXXXXX"
	.bss
	.align	8
	.globl	prof_on
	.globl	cover_on
p_fn:	.skip	8
p_ticks: .skip	8
p_gcticks: .skip 8
p_t0:	.skip	8
p_a0:	.skip	8
p_s0:	.skip	R_SIZE
p_s1:	.skip	R_SIZE
prof_on: .skip	4
cover_on: .skip	4
cover_full: .skip	4
cover_n: .skip	8
cover_tab: .skip	8
cover_out: .skip	8
cover_fp: .skip	8
st_runs: .skip	4
st_bin:	.skip	64
st_asm:	.skip	80
st_net:	.skip	96
st_env:	.skip	128
st_netp: .skip	8
st_zero: .skip	24
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
p_lines:	.skip	HASHN*8	
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
st_res:	.skip	R_SIZE*100	
	.popsection

/* #796: lyn --cover-run FILE (what lyn cover runs) marks each statement that runs, and each way a branch goes: ? true and false, @ true and
 * false, % its body and its end when the things ran out, each arm of #. Not by line: one line may have two of them. At the end every
 * statement of every function, run or not, goes to the file LYN_COVER_OUT says, one line each, and lyn cover (tools/cmd/cover.lyn) counts:
 *   s  stmt  line  ran  path
 *   b  stmt  line  kind  true  false  path        kind 4 ?, 5 @, 7 %
 *   a  stmt  line  arm  ran  path
 *   full                                          the table had no more room: what came after was not marked
 * The marks go in a table of 2^22 places made at the start, so that marking calls nothing: from the code of a function, where only
 * rax rcx rdx may change */
	.set	COV_BITS, 22
	.text
	.globl	cover_start
	.type	cover_start, @function
cover_start:
	pushq	%rbx
	leaq	c_env(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	8f
	movq	%rax, %rdi
	call	strdup@PLT
	movq	%rax, cover_out(%rip)
	leaq	c_env(%rip), %rdi		/* not for the programs this one starts */
	call	unsetenv@PLT
	xorl	%edi, %edi
	movl	$(16<<COV_BITS), %esi
	movl	$3, %edx
	movl	$0x4022, %ecx			/* private, anonymous, no reserve */
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	je	8f
	movq	%rax, cover_tab(%rip)
	movl	$1, cover_on(%rip)
	leaq	cover_report(%rip), %rdi
	popq	%rbx
	jmp	atexit@PLT
8:	movq	stderr(%rip), %rsi
	leaq	c_noenv(%rip), %rdi
	call	fputs@PLT
	movl	$2, %edi
	call	exit@PLT
	.size	cover_start, .-cover_start

/* rdi a statement: it ran. cover_yes: its true way, its body. cover_no: its false way, its end. cover_arm: rdi an arm of #, taken */
	.globl	cover_stmt, cover_yes, cover_no, cover_arm
	.type	cover_stmt, @function
cover_stmt:
	xorl	%edx, %edx
	jmp	cover_mark
cover_yes:
	movl	$1, %edx
	jmp	cover_mark
cover_no:
	movl	$2, %edx
	jmp	cover_mark
cover_arm:
	movl	$3, %edx
/* rdi what, edx which of it. Only rax rcx rdx change */
cover_mark:
	cmpl	$0, cover_on(%rip)
	je	9f
	call	cover_at
	cmpq	$0, (%rcx)
	jne	1f
	cmpl	$0, cover_full(%rip)
	jne	9f
	movq	%rdi, (%rcx)
	movl	%edx, 8(%rcx)
	incq	cover_n(%rip)
	cmpq	$(3<<(COV_BITS-2)), cover_n(%rip)	/* three quarters: a search would get long */
	jb	1f
	movl	$1, cover_full(%rip)
1:	orl	$1, 12(%rcx)
9:	ret
	.size	cover_stmt, .-cover_stmt

/* rdi what, edx which > rcx its place: the one it has, or the empty one where it would go. Only rax rcx change */
	.type	cover_at, @function
cover_at:
	leaq	(%rdi,%rdx), %rax
	movabsq	$0x9e3779b97f4a7c15, %rcx
	imulq	%rcx, %rax
	shrq	$(64-COV_BITS), %rax
1:	movq	%rax, %rcx
	shlq	$4, %rcx
	addq	cover_tab(%rip), %rcx
	cmpq	$0, (%rcx)
	je	9f
	cmpq	%rdi, (%rcx)
	jne	2f
	cmpl	%edx, 8(%rcx)
	je	9f
2:	incq	%rax
	andq	$((1<<COV_BITS)-1), %rax
	jmp	1b
9:	ret
	.size	cover_at, .-cover_at

/* rdi what, edx which > eax 1 when it was marked. Marks that it was looked at (2), for the end */
	.type	cover_got, @function
cover_got:
	call	cover_at
	xorl	%eax, %eax
	cmpq	$0, (%rcx)
	je	9f
	orl	$2, 12(%rcx)
	movl	12(%rcx), %eax
	andl	$1, %eax
9:	ret
	.size	cover_got, .-cover_got

	.type	cover_report, @function
cover_report:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	$0, cover_on(%rip)
	movq	cover_out(%rip), %rdi
	leaq	c_write(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	9f
	movq	%rax, cover_fp(%rip)
	xorl	%ebx, %ebx
1:	cmpl	nfns(%rip), %ebx
	jge	3f
	movslq	%ebx, %rax
	leaq	(%rax,%rax,2), %rax
	salq	$5, %rax
	addq	fns(%rip), %rax
	movq	80(%rax), %rdi
	movl	88(%rax), %esi
	call	cover_walk
	incl	%ebx
	jmp	1b
3:	movq	cover_tab(%rip), %r12		/* what ran and no function has: one of a closure, say */
	xorl	%r13d, %r13d
4:	cmpq	$(1<<COV_BITS), %r13
	jae	6f
	movq	%r13, %rax
	shlq	$4, %rax
	cmpq	$0, (%r12,%rax)
	je	5f
	cmpl	$0, 8(%r12,%rax)
	jne	5f
	testl	$2, 12(%r12,%rax)
	jne	5f
	movq	(%r12,%rax), %rdi
	movl	$1, %esi
	call	cover_one
5:	incq	%r13
	jmp	4b
6:	cmpl	$0, cover_full(%rip)
	je	7f
	movq	cover_fp(%rip), %rsi
	leaq	c_full(%rip), %rdi
	call	fputs@PLT
7:	movq	cover_fp(%rip), %rdi
	call	fclose@PLT
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	cover_report, .-cover_report

/* rdi a statement, esi 1 when it ran: its s line */
	.type	cover_one, @function
cover_one:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movl	4(%rbx), %edi
	testl	%edi, %edi
	je	9f
	call	dbg_unpack
	movq	%rax, %r8
	movl	%edx, %ecx
	movq	cover_fp(%rip), %rdi
	leaq	c_s(%rip), %rsi
	movq	%rbx, %rdx
	movl	%r12d, %r8d
	movq	%rax, %r9
	xorl	%eax, %eax
	call	fprintf@PLT
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	cover_one, .-cover_one

/* rdi statements, esi how many: each, and what is in them */
	.type	cover_walk, @function
cover_walk:
	testq	%rdi, %rdi
	je	0f
	testl	%esi, %esi
	jle	0f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$16, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	movq	%rbx, %rdi
	xorl	%edx, %edx
	call	cover_got
	movq	%rbx, %rdi
	movl	%eax, %esi
	call	cover_one
	movl	4(%rbx), %edi
	call	dbg_unpack
	movq	%rax, %r14			/* path */
	movl	%edx, %r15d			/* line */
	movl	(%rbx), %eax
	cmpl	$4, %eax
	je	2f
	cmpl	$5, %eax
	je	2f
	cmpl	$7, %eax
	je	2f
	cmpl	$6, %eax
	je	5f
	jmp	8f
2:	movq	%rbx, %rdi			/* the two ways */
	movl	$1, %edx
	call	cover_got
	movl	%eax, (%rsp)
	movq	%rbx, %rdi
	movl	$2, %edx
	call	cover_got
	cmpl	$0, 4(%rbx)
	je	3f
	movq	cover_fp(%rip), %rdi
	leaq	c_b(%rip), %rsi
	movq	%rbx, %rdx
	movl	%r15d, %ecx
	movl	(%rbx), %r8d
	movl	(%rsp), %r9d
	pushq	%r14
	pushq	%rax
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$16, %rsp
3:	cmpl	$4, (%rbx)
	jne	4f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	cover_walk
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	cover_walk
	jmp	8f
4:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	cover_walk
	jmp	8f
5:	xorl	%r13d, %r13d			/* each arm */
6:	cmpl	104(%rbx), %r13d
	jge	8f
	movq	80(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	61f
	movl	$3, %edx
	call	cover_got
61:	cmpl	$0, 4(%rbx)
	je	62f
	movq	cover_fp(%rip), %rdi
	leaq	c_a(%rip), %rsi
	movq	%rbx, %rdx
	movl	%r15d, %ecx
	movl	%r13d, %r8d
	movl	%eax, %r9d
	pushq	%r14
	pushq	%r14
	xorl	%eax, %eax
	call	fprintf@PLT
	addq	$16, %rsp
62:	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	cover_walk
	incl	%r13d
	jmp	6b
8:	subq	$-128, %rbx
	decl	%r12d
	jne	1b
	addq	$16, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
0:	ret
	.size	cover_walk, .-cover_walk

	.section .rodata
c_env:	.string	"LYN_COVER_OUT"
c_noenv: .string "lyn --cover-run is what lyn cover runs: LYN_COVER_OUT says where its marks go\n"
c_write: .string "w"
c_s:	.string	"s\t%p\t%d\t%d\t%s\n"
c_b:	.string	"b\t%p\t%d\t%d\t%d\t%d\t%s\n"
c_a:	.string	"a\t%p\t%d\t%d\t%d\t%s\n"
c_full:	.string	"full\n"
