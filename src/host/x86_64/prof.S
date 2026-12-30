/* prof.S — what a program costs: `lyn prof`, and `m` / `w` in `lyn debug`.
 *
 * lyn prof [--only NAME] FILE  run in the evaluator; report on stderr: time, memory, disk,
 *                         collector, then functions and source lines by CPU time
 * lyn --cover-run FILE    what lyn cover (tools/cmd/cover.lyn) runs: each statement and each way of a branch that ran,
 *                         to the file LYN_COVER_OUT says
 * lyn stat is tools/cmd/stat.lyn. This file still counts the network of a run that lyn stat asked for.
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

/* edi = function index: 1 when this row is printed. --only NAME keeps that function */
	.type	prof_keep, @function
prof_keep:
	cmpq	$0, prof_only(%rip)
	jne	1f
	movl	$1, %eax
	ret
1:	cmpl	nfns(%rip), %edi
	jne	2f
	xorl	%eax, %eax
	ret
2:	pushq	%rbx
	pushq	%r12
	pushq	%r8
	movslq	%edi, %rax
	leaq	(%rax,%rax,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	%rax, %rbx
	movq	8(%rbx), %rdi
	movq	prof_only(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	3f
	movq	(%rbx), %rdi
	call	strlen@PLT
	movq	%rax, %r12
	movq	prof_only(%rip), %rdi
	movq	(%rbx), %rsi
	movq	%r12, %rdx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	4f
	movq	prof_only(%rip), %rax
	cmpb	$'.', (%rax,%r12)
	jne	4f
	leaq	1(%rax,%r12), %rsi
	movq	8(%rbx), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	4f
3:	popq	%r8
	popq	%r12
	popq	%rbx
	movl	$1, %eax
	ret
4:	popq	%r8
	popq	%r12
	popq	%rbx
	xorl	%eax, %eax
	ret
	.size	prof_keep, .-prof_keep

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
	pushq	%rax
	movl	%r12d, %edi
	call	prof_keep
	movl	%eax, %edi
	popq	%rax
	testl	%edi, %edi
	je	3f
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
	cmpq	$0, prof_only(%rip)
	je	51f
	cmpl	$15, %r15d
	jne	51f
	leaq	p_nofn(%rip), %rdi
	movq	prof_only(%rip), %rsi
	xorl	%eax, %eax
	call	die
51:	cmpq	$0, prof_only(%rip)
	jne	.Lpp_out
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
p_nofn:	.string	"prof: no function `%s` in this run"
p_lhead: .string "\n    self  line\n"
p_lrow:	.string	"  %5.1f%%  %s:%d"
p_nete0: .string	"LYN_STAT_NET"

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
	.globl	prof_only
prof_only: .skip	8
cover_on: .skip	4
cover_full: .skip	4
cover_n: .skip	8
cover_tab: .skip	8
cover_out: .skip	8
cover_fp: .skip	8
st_netp: .skip	8
st_zero: .skip	24
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
p_lines:	.skip	HASHN*8	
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
