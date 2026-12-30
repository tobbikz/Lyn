/* qa.S — `lyn qa` (parallel test runner) and `lyn grep` (literal search) (#561).
 *
 * lyn qa [-j JOBS] [-t SECONDS] [-k TEXT] [--changed FILE] [--mostly N/M] [PATH...]
 *   default PATH: $LYN_ROOT/tests
 *   --changed FILE keeps tests that import that module, and the file itself (#854)
 *   --mostly N/M runs each chosen test N times and says how many were right; at least M must be. N is at most 20, and N times the tests at most 100. Those runs are not a normal pass (#1062)
 *   Ends with 0 all passed, 1 some failed, 2 it could not begin, 3 none failed and some could not be checked (only on Windows: something took away a
 *   file that the test had made, std/qamade.lyn).
 *   A .lyn file with `// expect...` comments is a test. Other files (helper modules,
 *   benchmarks) are ignored. Every run has a time limit.
 *   A failed test prints `lyn qa` of that file. `// seed: N` or `// env: LYN_SEED=N` puts LYN_SEED=N in that command (#1022).
 *   A pass is kept under target/qa-seen. The next run reuses it when the test, a .lyn beside it, the binary, std, src, tools, docs, examples, README.md and LYN_SEED are the same (#701). --mostly, --repeat and --json run again.
 * lyn grep [-i] [-l] [-c] TEXT [PATH...]                 default PATH: .
 */
	.section	.note.GNU-stack,"",@progbits
	.text

/* ---- directory walk: calls walk_cb(path) for each regular file ---- */
/* rdi=path esi=d_type (0 unknown: ask lstat; -1: top level, follow links) */
	.type	walk, @function
walk:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	subq	$4240, %rsp			/* path 0..4095 · stat 4096.. */
	movq	%rdi, %r12
	cmpl	$8, %esi
	je	.Lwk_file
	cmpl	$4, %esi
	je	.Lwk_dir
	testl	%esi, %esi
	jg	.Lwk_out
	leaq	4096(%rsp), %rsi
	je	1f
	call	stat@PLT
	jmp	2f
1:	call	lstat@PLT
2:	testl	%eax, %eax
	jne	.Lwk_miss
	movl	4096+24(%rsp), %eax
	andl	$0170000, %eax
	cmpl	$0040000, %eax
	je	.Lwk_dir
	cmpl	$0100000, %eax
	jne	.Lwk_out
.Lwk_file:
	movq	%r12, %rdi
	call	*walk_cb(%rip)
	jmp	.Lwk_out
.Lwk_dir:
	movq	%r12, %rdi
	call	opendir@PLT
	testq	%rax, %rax
	je	.Lwk_miss
	movq	%rax, %rbx
.Lwk_next:
	movq	%rbx, %rdi
	call	readdir@PLT
	testq	%rax, %rax
	je	.Lwk_close
	leaq	19(%rax), %r8
	movzbl	18(%rax), %eax
	movl	%eax, 4096(%rsp)
	movq	%r8, 4104(%rsp)
	/* skip . .. .git target node_modules */
	leaq	q_skip(%rip), %rax
	movq	%rax, 4112(%rsp)
.Lwk_sk:
	movq	4112(%rsp), %rdi
	cmpb	$0, (%rdi)
	je	.Lwk_use
	movq	4104(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lwk_next
	addq	$16, 4112(%rsp)
	jmp	.Lwk_sk
.Lwk_use:
	movq	%rsp, %rdi
	movl	$4096, %esi
	leaq	q_join(%rip), %rdx
	movq	%r12, %rcx
	movq	4104(%rsp), %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	cmpl	$4096, %eax
	jge	.Lwk_next
	movq	%rsp, %rdi
	movl	4096(%rsp), %esi
	call	walk
	jmp	.Lwk_next
.Lwk_close:
	movq	%rbx, %rdi
	call	closedir@PLT
	jmp	.Lwk_out
.Lwk_miss:
	leaq	stderr(%rip), %rax
	movq	(%rax), %rdi
	leaq	q_miss(%rip), %rsi
	movq	%r12, %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, walk_err(%rip)
.Lwk_out:
	leaq	-16(%rbp), %rsp
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	walk, .-walk

/* rdi=path → rax=NUL-terminated contents (shared growing buffer) or 0, rdx=length */
	.type	slurp, @function
slurp:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$144, %rsp
	xorl	%esi, %esi
	xorl	%eax, %eax
	call	open@PLT
	testl	%eax, %eax
	js	.Lsl_no
	movl	%eax, %ebx
	movl	%eax, %edi
	movq	%rsp, %rsi
	call	fstat@PLT
	testl	%eax, %eax
	jne	.Lsl_bad
	movq	48(%rsp), %r12
	leaq	1(%r12), %rsi
	cmpq	slurp_cap(%rip), %rsi
	jbe	1f
	addq	%rsi, %rsi
	movq	%rsi, slurp_cap(%rip)
	movq	slurp_buf(%rip), %rdi
	call	realloc@PLT
	testq	%rax, %rax
	je	.Lsl_bad
	movq	%rax, slurp_buf(%rip)
1:	xorl	%r13d, %r13d
2:	movq	%r12, %rdx
	subq	%r13, %rdx
	jle	3f
	movl	%ebx, %edi
	movq	slurp_buf(%rip), %rsi
	addq	%r13, %rsi
	call	read@PLT
	testq	%rax, %rax
	jle	3f
	addq	%rax, %r13
	jmp	2b
3:	movl	%ebx, %edi
	call	close@PLT
	movq	slurp_buf(%rip), %rax
	movb	$0, (%rax,%r13)
	movq	%r13, %rdx
	jmp	.Lsl_ret
.Lsl_bad:
	movl	%ebx, %edi
	call	close@PLT
.Lsl_no:
	xorl	%eax, %eax
	xorl	%edx, %edx
.Lsl_ret:
	addq	$144, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	slurp, .-slurp

/* rdi = digits at rsi, at most 31: copy them into rdi and end the text */
	.type	qa_digits, @function
qa_digits:
	xorl	%ecx, %ecx
1:	movb	(%rsi,%rcx), %al
	cmpb	$'0', %al
	jb	2f
	cmpb	$'9', %al
	ja	2f
	cmpl	$31, %ecx
	jge	2f
	movb	%al, (%rdi,%rcx)
	incl	%ecx
	jmp	1b
2:	movb	$0, (%rdi,%rcx)
	movl	%ecx, %eax
	ret
	.size	qa_digits, .-qa_digits

/* rdi = path of a failed test: qa_cmd gets the command that runs only that file (#1022) */
	.type	qa_again_fill, @function
qa_again_fill:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$40, %rsp
	movq	%rdi, %r12
	movb	$0, (%rsp)
	call	slurp
	testq	%rax, %rax
	je	8f
	movq	%rax, %rbx
	movq	%rbx, %rdi
	leaq	q_seed(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	3f
	leaq	8(%rax), %rsi
2:	cmpb	$' ', (%rsi)
	jne	21f
	incq	%rsi
	jmp	2b
21:	movq	%rsp, %rdi
	call	qa_digits
	testl	%eax, %eax
	jne	7f
3:	movq	%rbx, %rdi
	leaq	q_lynseed(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	8f
	leaq	17(%rax), %rsi
	movq	%rsp, %rdi
	call	qa_digits
	testl	%eax, %eax
	jne	7f
8:	leaq	q_seedenv(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	1f
	cmpb	$0, (%rax)
	je	1f
	movq	%rax, %rsi
	movq	%rsp, %rdi
	call	qa_digits
	testl	%eax, %eax
	je	1f
7:	leaq	qa_cmd(%rip), %rdi
	movl	$8192, %esi
	leaq	q_cmd_seed(%rip), %rdx
	movq	%rsp, %rcx
	movq	%r12, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	jmp	9f
1:	leaq	qa_cmd(%rip), %rdi
	movl	$8192, %esi
	leaq	q_cmd(%rip), %rdx
	movq	%r12, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
9:	addq	$40, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	qa_again_fill, .-qa_again_fill

/* rdi = path of a failed test: print the command that runs only that file */
	.type	qa_again, @function
qa_again:
	pushq	%rbx
	movq	%rdi, %rbx
	call	qa_again_fill
	leaq	q_again(%rip), %rdi
	leaq	qa_cmd(%rip), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	popq	%rbx
	ret
	.size	qa_again, .-qa_again

/* rdi=dst rsi=src rdx=len: ASCII lower case, 16 bytes at a time */
	.type	lower, @function
lower:
	movdqa	q_A1(%rip), %xmm3
	movdqa	q_Z1(%rip), %xmm4
	movdqa	q_20(%rip), %xmm5
	xorl	%ecx, %ecx
1:	leaq	16(%rcx), %rax
	cmpq	%rdx, %rax
	ja	2f
	movdqu	(%rsi,%rcx), %xmm0
	movdqa	%xmm0, %xmm1
	pcmpgtb	%xmm3, %xmm1			/* > 'A'-1 */
	movdqa	%xmm4, %xmm2
	pcmpgtb	%xmm0, %xmm2			/* < 'Z'+1 */
	pand	%xmm2, %xmm1
	pand	%xmm5, %xmm1
	por	%xmm1, %xmm0
	movdqu	%xmm0, (%rdi,%rcx)
	movq	%rax, %rcx
	jmp	1b
2:	cmpq	%rdx, %rcx
	jae	4f
	movzbl	(%rsi,%rcx), %eax
	leal	-65(%rax), %r8d
	cmpb	$25, %r8b
	ja	3f
	orl	$32, %eax
3:	movb	%al, (%rdi,%rcx)
	incq	%rcx
	jmp	2b
4:	ret
	.size	lower, .-lower

	.type	gr_file, @function
gr_file:
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$40, %rsp
	movq	%rdi, (%rsp)			/* path */
	call	slurp
	testq	%rax, %rax
	je	.Lgf_out
	movq	%rax, %rbx			/* text */
	movq	%rdx, %r12			/* length */
	cmpq	gr_plen(%rip), %rdx
	jb	.Lgf_out
	/* binary: NUL in the first KiB */
	movl	$1024, %eax
	cmpq	%rax, %rdx
	cmova	%rax, %rdx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	call	memchr@PLT
	testq	%rax, %rax
	jne	.Lgf_out
	movq	%rbx, %r13			/* text searched */
	cmpl	$0, gr_i(%rip)
	je	1f
	cmpq	gr_lcap(%rip), %r12
	jbe	2f
	leaq	(%r12,%r12), %rsi
	movq	%rsi, gr_lcap(%rip)
	movq	gr_low(%rip), %rdi
	call	realloc@PLT
	movq	%rax, gr_low(%rip)
2:	movq	gr_low(%rip), %r13
	movq	%r13, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	call	lower
1:	xorl	%r14d, %r14d			/* position */
	movl	$1, %r15d			/* line of that position */
	movq	$0, 8(%rsp)			/* hits here */
.Lgf_find:
	movq	%r12, %rsi
	subq	%r14, %rsi
	jbe	.Lgf_end
	leaq	(%r13,%r14), %rdi
	movq	gr_pat(%rip), %rdx
	movq	gr_plen(%rip), %rcx
	call	memmem@PLT
	testq	%rax, %rax
	je	.Lgf_end
	subq	%r13, %rax
	movq	%rax, %rbp			/* offset of the hit */
	incq	gr_hits(%rip)
	incq	8(%rsp)
	cmpl	$0, gr_l(%rip)
	jne	.Lgf_name
	/* advance line start / number up to the hit */
.Lgf_nl:
	leaq	(%rbx,%r14), %rdi
	movl	$10, %esi
	movq	%rbp, %rdx
	subq	%r14, %rdx
	jle	.Lgf_line
	call	memchr@PLT
	testq	%rax, %rax
	je	.Lgf_line
	subq	%rbx, %rax
	leaq	1(%rax), %r14
	incl	%r15d
	jmp	.Lgf_nl
.Lgf_line:
	leaq	(%rbx,%rbp), %rdi
	movl	$10, %esi
	movq	%r12, %rdx
	subq	%rbp, %rdx
	call	memchr@PLT
	testq	%rax, %rax
	jne	3f
	leaq	(%rbx,%r12), %rax
3:	subq	%rbx, %rax
	movq	%rax, 16(%rsp)			/* end of line */
	cmpl	$0, gr_cnt(%rip)
	jne	4f
	movq	%rax, %rcx
	subq	%r14, %rcx
	testq	%rcx, %rcx
	jle	5f
	cmpb	$13, -1(%rbx,%rax)
	jne	5f
	decq	%rcx
5:	leaq	q_hit(%rip), %rdi
	movq	(%rsp), %rsi
	movl	%r15d, %edx
	leaq	(%rbx,%r14), %r8
	xorl	%eax, %eax
	call	printf@PLT
4:	movq	16(%rsp), %rax
	leaq	1(%rax), %r14
	incl	%r15d
	jmp	.Lgf_find
.Lgf_name:
	movq	(%rsp), %rdi
	call	puts@PLT
	jmp	.Lgf_out
.Lgf_end:
	cmpl	$0, gr_cnt(%rip)
	je	.Lgf_out
	cmpq	$0, 8(%rsp)
	je	.Lgf_out
	leaq	q_cnt(%rip), %rdi
	movq	(%rsp), %rsi
	movq	8(%rsp), %rdx
	xorl	%eax, %eax
	call	printf@PLT
.Lgf_out:
	addq	$40, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	gr_file, .-gr_file

/* ---- lyn qa ---- */
/* edi=argc rsi=argv → eax exit code: 0 all passed, 1 failures, 2 usage */
	.globl	lyn_qa_main
	.type	lyn_qa_main, @function
lyn_qa_main:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$1096, %rsp			/* 0..1023 path · 1024 timespec */
	movl	%edi, %r12d
	movq	%rsi, %r13
	movl	$84, %edi			/* _SC_NPROCESSORS_ONLN */
	call	sysconf@PLT
	movl	%eax, %r14d			/* jobs */
	leaq	qa_out(%rip), %rdi
	call	uname@PLT
	leaq	qa_out(%rip), %rdi
	leaq	q_windows(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	sete	qa_win(%rip)
	leaq	qa_add(%rip), %rax
	movq	%rax, walk_cb(%rip)
	movl	$2, %ebx
	movl	$1, qa_repeat(%rip)
.Lqm_o:
	cmpl	%r12d, %ebx
	jge	.Lqm_paths
	movq	(%r13,%rbx,8), %rax
	cmpb	$'-', (%rax)
	jne	.Lqm_paths
	cmpb	$'-', 1(%rax)
	jne	.Lqm_short
	movq	%rax, %rdi
	leaq	q_sab(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lqm_sab
	movq	(%r13,%rbx,8), %rax
	leaq	q_ofail(%rip), %rsi
	movq	%rax, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1f
	movl	$1, qa_failed(%rip)
	incl	%ebx
	jmp	.Lqm_o
1:	movq	(%r13,%rbx,8), %rdi
	leaq	q_oslow(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1f
	movl	$1, qa_slow(%rip)
	incl	%ebx
	jmp	.Lqm_o
1:	movq	(%r13,%rbx,8), %rdi
	leaq	q_ojson(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1f
	movl	$1, qa_json(%rip)
	incl	%ebx
	jmp	.Lqm_o
1:	movq	(%r13,%rbx,8), %rdi
	leaq	q_orep(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	2f
	movq	(%r13,%rbx,8), %rax
	jmp	.Lqm_long
2:	incl	%ebx
	cmpl	%r12d, %ebx
	jge	.Lqm_use
	movq	(%r13,%rbx,8), %rdi
	call	atoi@PLT
	testl	%eax, %eax
	jle	.Lqm_use
	movl	%eax, qa_repeat(%rip)
	incl	%ebx
	jmp	.Lqm_o
.Lqm_short:
	movq	(%r13,%rbx,8), %rax
	movzbl	1(%rax), %r15d
	incl	%ebx
	cmpl	%r12d, %ebx
	jge	.Lqm_use
	movq	(%r13,%rbx,8), %rdi
	incl	%ebx
	cmpb	$'k', %r15b
	jne	1f
	movq	%rdi, qa_filter(%rip)
	jmp	.Lqm_o
1:	call	atoi@PLT
	testl	%eax, %eax
	jle	.Lqm_use
	cmpb	$'j', %r15b
	jne	1f
	movl	%eax, %r14d
	jmp	.Lqm_o
1:	cmpb	$'t', %r15b
	jne	.Lqm_use
	imull	$1000, %eax, %eax
	movl	%eax, qa_limit(%rip)
	jmp	.Lqm_o
.Lqm_long:
	movq	%rax, %rdi
	incl	%ebx
	leaq	q_changed(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1f
	cmpl	%r12d, %ebx
	jge	.Lqm_use
	movq	(%r13,%rbx,8), %rax
	movq	%rax, qa_changed(%rip)
	incl	%ebx
	jmp	.Lqm_o
1:	movq	-8(%r13,%rbx,8), %rdi
	leaq	q_mostly(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lqm_use
	cmpl	%r12d, %ebx
	jge	.Lqm_use
	movq	(%r13,%rbx,8), %rdi
	incl	%ebx
	call	qa_nm
	testl	%eax, %eax
	je	.Lqm_mbad
	jmp	.Lqm_o
.Lqm_paths:
	cmpl	$1, qa_repeat(%rip)
	jle	.Lqm_noust
	leaq	q_unstcmd(%rip), %rax
	movq	%rax, 8(%r13)
	movq	%r13, %rsi
	leaq	q_self(%rip), %rdi
	call	execv@PLT
.Lqm_noust:
	leaq	(%r13,%rbx,8), %rax		/* the paths that were typed, for --changed */
	movq	%rax, qa_pv(%rip)
	movl	%r12d, %eax
	subl	%ebx, %eax
	movl	%eax, qa_pc(%rip)
	leaq	1024(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	cmpl	%r12d, %ebx
	jl	2f
	call	lyn_root
	movq	%rsp, %rdi
	movl	$1024, %esi
	leaq	q_tests(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	movl	$-1, %esi
	call	walk
	jmp	3f
2:	movq	(%r13,%rbx,8), %rdi
	movl	$-1, %esi
	call	walk
	incl	%ebx
	cmpl	%r12d, %ebx
	jl	2b
3:	movl	$2, %eax
	cmpl	$0, walk_err(%rip)
	jne	.Lqm_ret
	movslq	qa_n(%rip), %r12
	testq	%r12, %r12
	je	.Lqm_none
	movq	qa_list(%rip), %rdi
	movq	%r12, %rsi
	movl	$8, %edx
	leaq	qa_cmp(%rip), %rcx
	call	qsort@PLT
	cmpl	$0, qa_failed(%rip)
	je	4f
	call	qa_keep
	movslq	qa_n(%rip), %r12
	testq	%r12, %r12
	je	.Lqm_nofail
4:	cmpq	$0, qa_changed(%rip)
	je	30f
	call	qa_select
	movslq	qa_n(%rip), %r12
	testq	%r12, %r12
	je	.Lqm_none
30:	call	qa_stamp
31:	movl	qa_mn(%rip), %eax
	testl	%eax, %eax
	je	32f
	cmpl	$1, qa_repeat(%rip)		/* 1 unless --repeat */
	jg	.Lqm_mrep
	imull	%r12d, %eax
	cmpl	$100, %eax
	jg	.Lqm_mcost
32:	/* one 1 KiB result per test, shared with the workers; slot 0 = next index */
	leaq	1(%r12), %rsi
	salq	$10, %rsi
	leaq	12(%rsi,%r12,4), %rsi		/* 4 bytes for each slot: the right runs of --mostly, and 4 for the reused count */
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$0x21, %ecx
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	je	.Lqm_use
	movq	%rax, qa_shm(%rip)
	cmpl	%r12d, %r14d
	cmovg	%r12d, %r14d
	xorl	%edi, %edi
	call	fflush@PLT
	xorl	%ebx, %ebx
.Lqm_fork:
	call	fork@PLT
	testl	%eax, %eax
	jne	.Lqm_parent
.Lqm_work:
	movl	$1, %eax
	movq	qa_shm(%rip), %rcx
	lock xaddl %eax, (%rcx)
	cmpl	%r12d, %eax
	jge	4f
	movl	%eax, %edi
	call	qa_one
	jmp	.Lqm_work
4:	xorl	%edi, %edi
	call	_exit@PLT
.Lqm_parent:
	incl	%ebx
	cmpl	%r14d, %ebx
	jl	.Lqm_fork
5:	movl	$-1, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	waitpid@PLT
	testl	%eax, %eax
	jg	5b
	/* report */
	xorl	%ebx, %ebx
	xorl	%r13d, %r13d			/* failed */
	xorl	%r15d, %r15d			/* runs */
	movl	$0, qa_aside(%rip)
.Lqm_rep:
	cmpl	%r12d, %ebx
	jge	.Lqm_sum
	leaq	1(%rbx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	addl	4(%rax), %r15d
	cmpl	$0, qa_mn(%rip)
	je	60f
	pushq	%rax
	movq	%rax, %rdi
	call	qa_mslot
	movl	(%rax), %edx
	movl	qa_mn(%rip), %ecx
	movq	qa_list(%rip), %rsi
	movq	(%rsi,%rbx,8), %rsi
	leaq	q_mostl(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	popq	%rax
60:	cmpl	$4, (%rax)			/* 4 = mostly, and not a normal pass */
	jne	62f
	incl	qa_mok(%rip)
	jmp	6f
62:	cmpl	$1, (%rax)			/* 1 = passed, 0 = worker died, 2 = failed, 3 = it could not be checked */
	je	6f
	cmpl	$3, (%rax)
	jne	61f
	incl	qa_aside(%rip)
	cmpl	$0, qa_json(%rip)
	jne	6f
	leaq	16(%rax), %rdx
	movq	qa_list(%rip), %rcx
	movq	(%rcx,%rbx,8), %rsi
	leaq	q_notchk(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	6f
61:	incl	%r13d
	cmpl	$0, qa_json(%rip)
	jne	6f
	leaq	16(%rax), %rdx
	movq	qa_list(%rip), %rcx
	movq	(%rcx,%rbx,8), %rsi
	leaq	q_fail(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	qa_list(%rip), %rcx
	movq	(%rcx,%rbx,8), %rdi
	call	qa_again
	leaq	1(%rbx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	6f
	cvtsi2sdq	%rax, %xmm0
	divsd	q_1024(%rip), %xmm0
	leaq	q_peak1(%rip), %rdi
	movb	$1, %al
	call	printf@PLT
6:	incl	%ebx
	jmp	.Lqm_rep
.Lqm_sum:
	leaq	1040(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movq	1040(%rsp), %rax
	subq	1024(%rsp), %rax
	imulq	$1000, %rax, %rax
	movq	%rax, %rcx
	movq	1048(%rsp), %rax
	subq	1032(%rsp), %rax
	cqto
	movl	$1000000, %esi
	idivq	%rsi
	addq	%rax, %rcx
	movl	%r12d, %esi
	subl	%r13d, %esi
	subl	qa_aside(%rip), %esi
	subl	qa_mok(%rip), %esi
	movl	%r13d, %edx
	movq	%rcx, %r8
	movl	%r15d, %ecx
	movl	%r14d, %r9d
	cmpl	$0, qa_json(%rip)
	jne	.Lqm_json
	leaq	q_sum(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	xorl	%ebx, %ebx
	xorl	%eax, %eax
8:	cmpl	%r12d, %ebx
	jge	9f
	leaq	1(%rbx), %rdx
	salq	$10, %rdx
	addq	qa_shm(%rip), %rdx
	cmpq	8(%rdx), %rax
	jae	81f
	movq	8(%rdx), %rax
81:	incl	%ebx
	jmp	8b
9:	cvtsi2sdq	%rax, %xmm0
	divsd	q_1024(%rip), %xmm0
	leaq	q_peaks(%rip), %rdi
	movb	$1, %al
	call	printf@PLT
	call	qa_reuse_ptr
	movl	(%rax), %esi
	testl	%esi, %esi
	je	7f
	leaq	q_reused(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
7:	movl	qa_aside(%rip), %esi
	testl	%esi, %esi
	je	7f
	leaq	q_aside(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
7:	xorl	%ebx, %ebx			/* and what those that passed want said */
71:	cmpl	%r12d, %ebx
	jge	73f
	leaq	1(%rbx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	cmpl	$1, (%rax)
	jne	72f
	cmpb	$0, 16(%rax)
	je	72f
	leaq	16(%rax), %rsi
	leaq	q_says(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
72:	incl	%ebx
	jmp	71b
73:	cmpl	$0, qa_slow(%rip)
	je	74f
	call	qa_slowest
74:	call	qa_save
	cmpl	$0, qa_json(%rip)
	jne	75f
	call	qa_uncalled
75:	movl	$1, %eax
	testl	%r13d, %r13d
	jne	.Lqm_ret
	xorl	%eax, %eax
	cmpl	$0, qa_aside(%rip)
	je	.Lqm_ret
	movl	$3, %eax
	jmp	.Lqm_ret
.Lqm_json:
	leaq	q_jhead(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	call	qa_json_out
	call	qa_save
	movl	$1, %eax
	testl	%r13d, %r13d
	jne	.Lqm_ret
	xorl	%eax, %eax
	cmpl	$0, qa_aside(%rip)
	je	.Lqm_ret
	movl	$3, %eax
	jmp	.Lqm_ret
.Lqm_nofail:
	leaq	q_nofail(%rip), %rdi
	cmpl	$0, qa_json(%rip)
	je	1f
	leaq	q_jzero(%rip), %rdi
1:	call	puts@PLT
	xorl	%eax, %eax
	jmp	.Lqm_ret
.Lqm_none:
	leaq	q_none(%rip), %rdi
	call	puts@PLT
	movl	$2, %eax
	jmp	.Lqm_ret
/* --sabotage SEED [PATH...]: the same tests with failures that are simulated, in tools/cmd/sabotage.lyn */
.Lqm_sab:
	leaq	q_sabcmd(%rip), %rax
	movq	%rax, (%r13,%rbx,8)
	movq	(%r13), %rax
	movq	%rax, -8(%r13,%rbx,8)
	leaq	q_self(%rip), %rdi
	leaq	-8(%r13,%rbx,8), %rsi
	call	execv@PLT
.Lqm_mbad:
	leaq	stderr(%rip), %rax
	movq	(%rax), %rsi
	leaq	q_mbad(%rip), %rdi
	call	fputs@PLT
	movl	$2, %eax
	jmp	.Lqm_ret
.Lqm_mrep:
	leaq	stderr(%rip), %rax
	movq	(%rax), %rsi
	leaq	q_mrep(%rip), %rdi
	call	fputs@PLT
	movl	$2, %eax
	jmp	.Lqm_ret
.Lqm_mcost:
	movl	%eax, %r9d
	movl	%r12d, %r8d
	leaq	stderr(%rip), %rdi
	movq	(%rdi), %rdi
	leaq	q_mcost(%rip), %rsi
	movl	qa_mn(%rip), %edx
	movl	qa_mm(%rip), %ecx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$2, %eax
	jmp	.Lqm_ret
.Lqm_use:
	leaq	stderr(%rip), %rax
	movq	(%rax), %rsi
	leaq	q_quse(%rip), %rdi
	call	fputs@PLT
	movl	$2, %eax
.Lqm_ret:
	leaq	-40(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	lyn_qa_main, .-lyn_qa_main

/* path of the saved failures */
	.type	qa_where, @function
qa_where:
	pushq	%rbx
	subq	$8, %rsp
	leaq	q_stenv(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	jne	1f
	call	lyn_root
	movq	%rax, %rcx
	leaq	qa_stbuf(%rip), %rdi
	movl	$1024, %esi
	leaq	q_state(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	qa_stbuf(%rip), %rax
1:	movq	%rax, qa_state(%rip)
	addq	$8, %rsp
	popq	%rbx
	ret
	.size	qa_where, .-qa_where

/* keep only the tests named in the saved failure list */
	.type	qa_keep, @function
qa_keep:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	call	qa_where
	movq	qa_state(%rip), %rdi
	call	slurp
	testq	%rax, %rax
	jne	1f
	movl	$0, qa_n(%rip)
	jmp	9f
1:	movq	%rax, %r14
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
2:	cmpl	qa_n(%rip), %ebx
	jge	8f
	movq	qa_list(%rip), %rcx
	movq	(%rcx,%rbx,8), %r13
	movq	%r13, %rdi			/* the list has real paths: tests/a.lyn, ./tests/a.lyn and /abs/tests/a.lyn are one */
	xorl	%esi, %esi
	call	realpath@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	jne	21f
	movq	%r13, %r15
21:	movq	%r14, %rdi
3:	cmpb	$0, (%rdi)
	je	4f
	movq	%r15, %rsi
	pushq	%rdi
	call	qa_line
	popq	%rdi
	testl	%eax, %eax
	jne	5f
	call	qa_next
	movq	%rax, %rdi
	jmp	3b
4:	call	qa_unreal
	incl	%ebx
	jmp	2b
5:	call	qa_unreal
	movq	qa_list(%rip), %rcx
	movq	%r13, (%rcx,%r12,8)
	incl	%r12d
	incl	%ebx
	jmp	2b
8:	movl	%r12d, qa_n(%rip)
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	qa_keep, .-qa_keep

/* free the real path r15 of qa_keep, when it is not the path r13 itself */
	.type	qa_unreal, @function
qa_unreal:
	cmpq	%r13, %r15
	je	1f
	subq	$8, %rsp
	movq	%r15, %rdi
	call	free@PLT
	addq	$8, %rsp
1:	ret
	.size	qa_unreal, .-qa_unreal

/* rdi=list text rsi=path. eax=1 when a line is that path. In a line \\ is \ and \n is a new line (qa_put) */
	.type	qa_line, @function
qa_line:
1:	movzbl	(%rdi), %eax
	movzbl	(%rsi), %ecx
	testl	%ecx, %ecx
	je	3f
	cmpl	$92, %eax
	jne	11f
	movzbl	1(%rdi), %eax
	incq	%rdi
	cmpl	$110, %eax
	jne	11f
	movl	$10, %eax
11:	cmpl	%ecx, %eax
	jne	2f
	incq	%rdi
	incq	%rsi
	jmp	1b
3:	testl	%eax, %eax
	je	4f
	cmpl	$10, %eax
	je	4f
2:	xorl	%eax, %eax
	ret
4:	movl	$1, %eax
	ret
	.size	qa_line, .-qa_line

/* rdi=line > rax next line */
	.type	qa_next, @function
qa_next:
1:	cmpb	$0, (%rdi)
	je	2f
	cmpb	$10, (%rdi)
	je	3f
	cmpb	$92, (%rdi)
	jne	4f
	cmpb	$0, 1(%rdi)
	je	4f
	incq	%rdi
4:	incq	%rdi
	jmp	1b
3:	incq	%rdi
2:	movq	%rdi, %rax
	ret
	.size	qa_next, .-qa_next

	.type	qa_save, @function
qa_save:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	call	qa_where
	movq	qa_state(%rip), %rdi
	leaq	q_w(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	9f
	movq	%rax, %r13
	xorl	%ebx, %ebx
1:	cmpl	qa_n(%rip), %ebx
	jge	8f
	leaq	1(%rbx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	cmpl	$1, (%rax)
	je	2f
	movq	qa_list(%rip), %rcx
	movq	(%rcx,%rbx,8), %r12
	movq	%r12, %rdi
	xorl	%esi, %esi
	call	realpath@PLT
	testq	%rax, %rax
	je	3f
	movq	%rax, %r12
3:	movq	%r12, %rdi
	call	qa_put
	movq	qa_list(%rip), %rcx
	cmpq	(%rcx,%rbx,8), %r12
	je	2f
	movq	%r12, %rdi
	call	free@PLT
2:	incl	%ebx
	jmp	1b
8:	movq	%r13, %rdi
	call	fclose@PLT
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	qa_save, .-qa_save

/* rdi=path, a line of the file r13 of qa_save: \ is written \\, and a new line \n, so that any path is one line */
	.type	qa_put, @function
qa_put:
	pushq	%rbx
	movq	%rdi, %rbx
1:	movzbl	(%rbx), %edi
	testl	%edi, %edi
	je	3f
	cmpl	$92, %edi
	je	2f
	cmpl	$10, %edi
	jne	4f
	movl	$92, %edi
	movq	%r13, %rsi
	call	fputc@PLT
	movl	$110, %edi
	jmp	4f
2:	movq	%r13, %rsi
	call	fputc@PLT
	movl	$92, %edi
4:	movq	%r13, %rsi
	call	fputc@PLT
	incq	%rbx
	jmp	1b
3:	movl	$10, %edi
	movq	%r13, %rsi
	call	fputc@PLT
	popq	%rbx
	ret
	.size	qa_put, .-qa_put

	.type	qa_slowest, @function
qa_slowest:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	leaq	q_slowh(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	xorl	%r12d, %r12d
1:	cmpl	qa_n(%rip), %r12d
	jge	9f
	cmpl	$10, %r12d
	jge	9f
	movq	$-1, %r13
	movl	$-1, %ebx
	xorl	%ecx, %ecx
2:	cmpl	qa_n(%rip), %ecx
	jge	3f
	leaq	1(%rcx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	cmpq	$0, 8(%rax)
	jl	4f
	cmpq	%r13, 8(%rax)
	jle	4f
	movq	8(%rax), %r13
	movl	%ecx, %ebx
4:	incl	%ecx
	jmp	2b
3:	cmpl	$0, %ebx
	jl	9f
	leaq	1(%rbx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	movq	8(%rax), %rsi
	movq	$0x8000000000000000, %rdx
	movq	%rdx, 8(%rax)
	movq	qa_list(%rip), %rcx
	movslq	%ebx, %rbx
	movq	(%rcx,%rbx,8), %rdx
	leaq	q_slowl(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	incl	%r12d
	jmp	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	qa_slowest, .-qa_slowest

	.type	qa_json_out, @function
qa_json_out:
	pushq	%rbx
	pushq	%r12
	subq	$24, %rsp
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
1:	cmpl	qa_n(%rip), %ebx
	jge	8f
	leaq	1(%rbx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	cmpl	$1, (%rax)
	je	2f
	testl	%r12d, %r12d
	je	3f
	movl	$44, %edi
	call	qa_putc
3:	movq	qa_list(%rip), %rcx
	movq	(%rcx,%rbx,8), %rdi
	call	qa_jstr
	incl	%r12d
2:	incl	%ebx
	jmp	1b
8:	testl	%r12d, %r12d
	je	80f
	movl	%r12d, (%rsp)
	leaq	q_jagain(%rip), %rdi		/* the command that runs only that file, in the same order */
	xorl	%eax, %eax
	call	printf@PLT
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
1:	cmpl	qa_n(%rip), %ebx
	jge	81f
	leaq	1(%rbx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	cmpl	$1, (%rax)
	je	2f
	testl	%r12d, %r12d
	je	3f
	movl	$44, %edi
	call	qa_putc
3:	movq	qa_list(%rip), %rcx
	movq	(%rcx,%rbx,8), %rdi
	call	qa_again_fill
	leaq	qa_cmd(%rip), %rdi
	call	qa_jstr
	incl	%r12d
2:	incl	%ebx
	jmp	1b
81:	movl	(%rsp), %r12d
80:	leaq	q_jwhy(%rip), %rdi		/* what each said, in the same order */
	xorl	%eax, %eax
	call	printf@PLT
	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
1:	cmpl	qa_n(%rip), %ebx
	jge	8f
	leaq	1(%rbx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	cmpl	$1, (%rax)
	je	2f
	testl	%r12d, %r12d
	je	3f
	movl	$44, %edi
	call	qa_putc
3:	leaq	1(%rbx), %rax
	salq	$10, %rax
	addq	qa_shm(%rip), %rax
	leaq	16(%rax), %rdi
	call	qa_jstr
	incl	%r12d
2:	incl	%ebx
	jmp	1b
8:	leaq	q_jend(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	addq	$24, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	qa_json_out, .-qa_json_out

/* edi=byte to stdout */
	.type	qa_putc, @function
qa_putc:
	subq	$8, %rsp
	leaq	stdout(%rip), %rax
	movq	(%rax), %rsi
	call	fputc@PLT
	addq	$8, %rsp
	ret
	.size	qa_putc, .-qa_putc

/* rdi=text. Prints it as a JSON string: " and \ get a \ before them, a byte below 32 is \u00XX */
	.type	qa_jstr, @function
qa_jstr:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	$34, %edi
	call	qa_putc
1:	movzbl	(%rbx), %edi
	testl	%edi, %edi
	je	3f
	cmpl	$34, %edi
	je	2f
	cmpl	$92, %edi
	je	2f
	cmpl	$32, %edi
	jl	4f
	call	qa_putc
	incq	%rbx
	jmp	1b
2:	movl	$92, %edi
	call	qa_putc
	movzbl	(%rbx), %edi
	call	qa_putc
	incq	%rbx
	jmp	1b
4:	movl	%edi, %esi
	leaq	q_ju(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	incq	%rbx
	jmp	1b
3:	movl	$34, %edi
	call	qa_putc
	popq	%rbx
	ret
	.size	qa_jstr, .-qa_jstr

	.type	qa_cmp, @function
qa_cmp:
	movq	(%rdi), %rdi
	movq	(%rsi), %rsi
	jmp	strcmp@PLT
	.size	qa_cmp, .-qa_cmp

/* walk callback: keep tests */
	.type	qa_add, @function
qa_add:
	pushq	%rbx
	movq	%rdi, %rbx
	call	strlen@PLT
	cmpq	$4, %rax
	jbe	.Lqa_no
	cmpl	$0x6e796c2e, -4(%rbx,%rax)	/* ".lyn" */
	jne	.Lqa_no
	movq	qa_filter(%rip), %rsi
	testq	%rsi, %rsi
	je	1f
	movq	%rbx, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.Lqa_no
1:	movq	%rbx, %rdi
	call	slurp
	testq	%rax, %rax
	je	.Lqa_no
	movq	%rax, %rdi
	leaq	q_mark(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	.Lqa_no
.Lqa_yes:
	movslq	qa_n(%rip), %rsi
	incl	qa_n(%rip)
	leaq	8(,%rsi,8), %rsi
	movq	qa_list(%rip), %rdi
	call	realloc@PLT
	movq	%rax, qa_list(%rip)
	movq	%rbx, %rdi
	call	strdup@PLT
	movslq	qa_n(%rip), %rcx
	movq	qa_list(%rip), %rdx
	movq	%rax, -8(%rdx,%rcx,8)
.Lqa_no:
	popq	%rbx
	ret
	.size	qa_add, .-qa_add

/* edi = test index. Runs in a worker; fills its result slot. */
	.type	qa_one, @function
qa_one:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movslq	%edi, %rax
	leaq	1(%rax), %rbx
	salq	$10, %rbx
	addq	qa_shm(%rip), %rbx		/* slot */
	movq	qa_list(%rip), %rcx
	movq	(%rcx,%rax,8), %r12		/* path */
	movq	$0, 8(%rbx)			/* peak KiB of this test */
	movq	$0, qa_err(%rip)
	movq	$0, qa_pre(%rip)
	movq	$0, qa_args(%rip)
	movl	$0, qa_nenv(%rip)
	movl	qa_limit(%rip), %eax
	movl	%eax, qa_most(%rip)
	movl	$0, qa_hasexp(%rip)
	movb	$0, qa_exp(%rip)
	leaq	qa_exp(%rip), %r15		/* write position */
	movq	%r12, %rdi
	call	slurp
	testq	%rax, %rax
	je	.Lq1_nofile
	movq	%rax, %r13
.Lq1_line:
	cmpb	$0, (%r13)
	je	.Lq1_parsed
	movq	%r13, %rdi
	leaq	q_eol(%rip), %rsi
	call	strcspn@PLT
	leaq	(%r13,%rax), %r14		/* end of line */
	movzbl	(%r14), %eax
	movb	$0, (%r14)
	testb	%al, %al
	je	1f
	incq	%r14
1:	cmpw	$0x2f2f, (%r13)			/* only `//` lines */
	jne	.Lq1_nextl
	movq	%r13, %rdi
	leaq	q_dexp(%rip), %rsi
	movl	$11, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	2f
	cmpl	$0, qa_hasexp(%rip)
	je	3f
	movb	$10, (%r15)
	incq	%r15
3:	movl	$1, qa_hasexp(%rip)
	leaq	11(%r13), %rdi
	call	strlen@PLT
	leaq	qa_exp+8000(%rip), %rcx
	leaq	(%r15,%rax), %rdx
	cmpq	%rcx, %rdx
	jae	.Lq1_nextl
	movq	%r15, %rdi
	leaq	11(%r13), %rsi
	call	stpcpy@PLT
	movq	%rax, %r15
	jmp	.Lq1_nextl
2:	movq	%r13, %rdi
	leaq	q_derr(%rip), %rsi
	movl	$15, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	2f
	leaq	15(%r13), %rax
	movq	%rax, qa_err(%rip)
	jmp	.Lq1_nextl
2:	movq	%r13, %rdi
	leaq	q_dout(%rip), %rsi
	movl	$15, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	2f
	leaq	15(%r13), %rax
	movq	%rax, qa_pre(%rip)
	jmp	.Lq1_nextl
2:	movq	%r13, %rdi
	leaq	q_denv(%rip), %rsi
	movl	$8, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	2f
	movslq	qa_nenv(%rip), %rax
	cmpl	$8, %eax
	jge	.Lq1_nextl
	leaq	8(%r13), %rcx
	leaq	qa_env(%rip), %rdx
	movq	%rcx, (%rdx,%rax,8)
	incl	qa_nenv(%rip)
	jmp	.Lq1_nextl
2:	movq	%r13, %rdi
	leaq	q_darg(%rip), %rsi
	movl	$9, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	2f
	leaq	9(%r13), %rax
	movq	%rax, qa_args(%rip)
	jmp	.Lq1_nextl
2:	movq	%r13, %rdi			/* it takes longer than the others: so many seconds */
	leaq	q_dlim(%rip), %rsi
	movl	$10, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.Lq1_nextl
	leaq	10(%r13), %rdi
	call	atoi@PLT
	imull	$1000, %eax, %eax
	cmpl	qa_limit(%rip), %eax
	jle	.Lq1_nextl
	movl	%eax, qa_most(%rip)
.Lq1_nextl:
	movq	%r14, %r13
	jmp	.Lq1_line
.Lq1_parsed:
	cmpl	$0, qa_mn(%rip)
	jne	.Lq1_mostly
	cmpl	$1, qa_repeat(%rip)
	jg	.Lq1_mostly_skip
	cmpl	$0, qa_json(%rip)
	jne	.Lq1_mostly_skip
	leaq	q_fresh(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	jne	.Lq1_mostly_skip
	movq	%r12, %rdi
	call	qa_seen
	testl	%eax, %eax
	je	.Lq1_mostly_skip
	movl	$1, (%rbx)
	movl	$1, 4(%rbx)
	movq	qa_peak(%rip), %rax
	movq	%rax, 8(%rbx)
	call	qa_reuse_ptr
	lock incl (%rax)
	jmp	.Lq1_out
.Lq1_mostly_skip:
	cmpl	$0, qa_mn(%rip)
	jne	.Lq1_mostly
	movl	qa_repeat(%rip), %eax
	testl	%eax, %eax
	jg	8f
	movl	$1, %eax
8:	movl	%eax, qa_left(%rip)
.Lq1_again:
	movq	qa_args(%rip), %rdi
	testq	%rdi, %rdi
	jne	.Lq1_last
	xorl	%edi, %edi
	leaq	q_run(%rip), %r14
	call	.Lq1_tier
	cmpl	$1, (%rbx)
	jne	.Lq1_out
	decl	qa_left(%rip)
	jnz	.Lq1_again
	jmp	.Lq1_out
.Lq1_last:
	movq	%rdi, %r14
	call	.Lq1_tier
	cmpl	$1, (%rbx)
	jne	.Lq1_out
	decl	qa_left(%rip)
	jnz	.Lq1_again
	jmp	.Lq1_out
.Lq1_mostly:
	movl	$0, qa_mright(%rip)
	movl	qa_mn(%rip), %eax
	movl	%eax, qa_mleft(%rip)
.Lq1_magain:
	movq	qa_args(%rip), %rdi
	testq	%rdi, %rdi
	jne	1f
	xorl	%edi, %edi
	leaq	q_run(%rip), %r14
	call	.Lq1_tier
	jmp	2f
1:	movq	%rdi, %r14
	call	.Lq1_tier
2:	cmpl	$1, (%rbx)
	jne	3f
	incl	qa_mright(%rip)
3:	decl	qa_mleft(%rip)
	jne	.Lq1_magain
	movq	%rbx, %rdi
	call	qa_mslot
	movl	qa_mright(%rip), %ecx
	movl	%ecx, (%rax)
	movl	%ecx, %eax
	cmpl	qa_mm(%rip), %eax
	jl	4f
	movl	$4, (%rbx)
	jmp	.Lq1_out
4:	movl	$2, (%rbx)
	leaq	16(%rbx), %rdi
	movl	$1000, %esi
	leaq	q_mostf(%rip), %rdx
	movl	qa_mright(%rip), %ecx
	movl	qa_mn(%rip), %r8d
	xorl	%eax, %eax
	call	snprintf@PLT
	jmp	.Lq1_out
.Lq1_out:
	cmpl	$1, (%rbx)
	jne	.Lq1_leave
	movq	8(%rbx), %rax
	movq	%rax, qa_peak(%rip)
	movq	%r12, %rdi
	call	qa_pass
.Lq1_leave:
	leaq	-40(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
.Lq1_nofile:
	movl	$2, (%rbx)
	jmp	.Lq1_out
.Lq1_time:
	movl	$2, (%rbx)
	leaq	16(%rbx), %rdi
	movl	$1000, %esi
	leaq	q_time(%rip), %rdx
	movq	%r14, %rcx
	movl	qa_most(%rip), %r8d
	xorl	%eax, %eax
	call	snprintf@PLT
	jmp	.Lq1_out

/* local: rdi=flag or 0, r14=how it is called. eax=1 passed (slot updated) */
.Lq1_tier:
	subq	$40, %rsp
	movq	%rdi, 32(%rsp)			/* qa_run wants the flag that the clocks would overwrite */
	leaq	(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movq	32(%rsp), %rdi
	movq	%r12, %rsi
	leaq	qa_out(%rip), %rdx
	call	qa_run
	movl	%eax, 32(%rsp)
	leaq	16(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movq	16(%rsp), %rax
	subq	(%rsp), %rax
	imulq	$1000, %rax, %rax
	movq	24(%rsp), %rcx
	subq	8(%rsp), %rcx
	pushq	%rax
	movq	%rcx, %rax
	cqto
	movl	$1000000, %esi
	idivq	%rsi
	popq	%rcx
	addq	%rcx, %rax
	addq	%rax, 1016(%rbx)		/* ms of this test: after the 1000 bytes of the message */
	movl	32(%rsp), %eax
	movl	%eax, %r13d
	movq	qa_last_peak(%rip), %rax
	cmpq	8(%rbx), %rax
	jle	.Lq1_peak
	movq	%rax, 8(%rbx)
.Lq1_peak:
	movl	%r13d, %eax
	incl	4(%rbx)
	movl	%eax, %r13d
	leaq	q_note(%rip), %rdx		/* what it wants said at the end */
	leaq	qa_said(%rip), %r8
	call	qa_apart
	leaq	qa_gone(%rip), %r8
	movb	$0, (%r8)
	cmpb	$0, qa_win(%rip)		/* only Windows takes things away */
	je	1f
	leaq	q_taken(%rip), %rdx
	call	qa_apart
1:	leaq	qa_out(%rip), %rdi
	call	qa_norm
	cmpl	$-1, %r13d
	je	.Lq1_time
	cmpl	$128, %r13d
	jge	.Lqt_bad
	cmpq	$0, qa_pre(%rip)
	jne	.Lqt_pre
	cmpq	$0, qa_err(%rip)
	jne	.Lqt_err
	testl	%r13d, %r13d
	jne	.Lqt_bad
	leaq	qa_out(%rip), %rdi
	leaq	qa_exp(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lqt_bad
.Lqt_ok:
	movl	$1, (%rbx)
	leaq	qa_gone(%rip), %rcx
	cmpb	$0, (%rcx)			/* all that it says is right, and there is something that it could not look at */
	je	2f
	movl	$3, (%rbx)
	jmp	3f
2:	leaq	qa_said(%rip), %rcx
	cmpb	$0, (%rcx)
	je	1f
3:	leaq	16(%rbx), %rdi
	movl	$1000, %esi
	leaq	q_one(%rip), %rdx		/* rcx is it */
	xorl	%eax, %eax
	call	snprintf@PLT
1:	movl	$1, %eax
	addq	$40, %rsp
	ret
.Lqt_err:
	testl	%r13d, %r13d
	je	.Lqt_bad
	leaq	qa_out(%rip), %rdi
	movq	qa_err(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.Lqt_ok
.Lqt_bad:
	movl	$2, (%rbx)
	leaq	16(%rbx), %rdi
	movl	$1000, %esi
	leaq	q_bad(%rip), %rdx
	movq	%r14, %rcx
	movl	%r13d, %r8d
	leaq	qa_out(%rip), %r9
	xorl	%eax, %eax
	call	snprintf@PLT
	xorl	%eax, %eax
	addq	$40, %rsp
	ret
.Lqt_pre:
	/* a|b|c: same number of lines, each starting with its part */
	testl	%r13d, %r13d
	je	.Lqt_bad
	leaq	qa_out(%rip), %rdi
	movq	qa_pre(%rip), %rsi
6:	movzbl	(%rsi), %eax
	testb	%al, %al
	je	7f
	cmpb	$'|', %al
	je	7f
	cmpb	(%rdi), %al
	jne	.Lqt_bad
	incq	%rsi
	incq	%rdi
	jmp	6b
7:	movzbl	(%rdi), %ecx			/* rest of the line is free */
	testb	%cl, %cl
	je	8f
	incq	%rdi
	cmpb	$10, %cl
	jne	7b
	testb	%al, %al
	je	.Lqt_bad
	incq	%rsi
	jmp	6b
8:	testb	%al, %al
	je	.Lqt_ok
	jmp	.Lqt_bad
	.size	qa_one, .-qa_one

/* rdi=flag or 0, rsi=test path, rdx=64 KiB buffer
 * → eax = exit code, 128+signal, or -1 when the time limit was hit */
	.type	qa_run, @function
qa_run:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$232, %rsp			/* 0 pipe · 8 pollfd · 16 status · 24 ts · 40 argv[4] · 88 rusage */
	movq	%rdi, %r12
	movq	%rsi, %r13
	movq	%rdx, %r14
	movq	%rsp, %rdi
	movl	$02000000, %esi			/* O_CLOEXEC */
	call	pipe2@PLT
	call	fork@PLT
	testl	%eax, %eax
	je	.Lqr_child
	movl	%eax, %ebx
	movl	4(%rsp), %edi
	call	close@PLT
	/* also from the parent: no race with the kill below */
	movl	%ebx, %edi
	movl	%ebx, %esi
	call	setpgid@PLT
	leaq	24(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	imulq	$1000, 24(%rsp), %rax
	movq	%rax, %rcx
	movq	32(%rsp), %rax
	xorl	%edx, %edx
	movl	$1000000, %esi
	divq	%rsi
	addq	%rcx, %rax
	movslq	qa_most(%rip), %rcx
	addq	%rcx, %rax
	movq	%rax, 40(%rsp)			/* deadline, ms */
	xorl	%r15d, %r15d
.Lqr_loop:
	leaq	24(%rsp), %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	imulq	$1000, 24(%rsp), %rax
	movq	%rax, %rcx
	movq	32(%rsp), %rax
	xorl	%edx, %edx
	movl	$1000000, %esi
	divq	%rsi
	addq	%rax, %rcx
	movq	40(%rsp), %rdx
	subq	%rcx, %rdx
	jle	.Lqr_kill
	movl	(%rsp), %eax
	movl	%eax, 8(%rsp)
	movl	$1, 12(%rsp)			/* POLLIN */
	leaq	8(%rsp), %rdi
	movl	$1, %esi
	call	poll@PLT
	testl	%eax, %eax
	jle	.Lqr_loop
	/* past 60 KiB the rest is read and dropped */
	leaq	(%r14,%r15), %rsi
	movl	$61440, %edx
	subq	%r15, %rdx
	jg	1f
	leaq	qa_sink(%rip), %rsi
	movl	$4096, %edx
1:	movl	(%rsp), %edi
	call	read@PLT
	testq	%rax, %rax
	jle	.Lqr_eof
	cmpq	$61440, %r15
	jge	.Lqr_loop
	addq	%rax, %r15
	jmp	.Lqr_loop
.Lqr_kill:
	movl	%ebx, %edi
	negl	%edi
	movl	$9, %esi
	call	kill@PLT
	movl	$-1, %r12d
	jmp	2f
.Lqr_eof:
	xorl	%r12d, %r12d
2:	movb	$0, (%r14,%r15)
	movl	(%rsp), %edi
	call	close@PLT
	movl	%ebx, %edi
	leaq	16(%rsp), %rsi
	xorl	%edx, %edx
	leaq	88(%rsp), %rcx
	call	wait4@PLT
	movq	88+32(%rsp), %rax
	movq	%rax, qa_last_peak(%rip)
	movl	%r12d, %eax
	testl	%eax, %eax
	jne	3f
	movl	16(%rsp), %ecx
	movl	%ecx, %eax
	andl	$0x7f, %eax
	jne	4f
	movl	%ecx, %eax
	shrl	$8, %eax
	andl	$0xff, %eax
	jmp	3f
4:	addl	$128, %eax
3:	leaq	-40(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
.Lqr_child:
	xorl	%edi, %edi
	xorl	%esi, %esi
	call	setpgid@PLT
	movl	4(%rsp), %edi
	movl	$1, %esi
	call	dup2@PLT
	movl	4(%rsp), %edi
	movl	$2, %esi
	call	dup2@PLT
	leaq	q_null(%rip), %rdi
	xorl	%esi, %esi
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %edi
	xorl	%esi, %esi
	call	dup2@PLT
	xorl	%ebx, %ebx
5:	cmpl	qa_nenv(%rip), %ebx
	jge	6f
	leaq	qa_env(%rip), %rax
	movq	(%rax,%rbx,8), %rdi
	call	putenv@PLT
	incl	%ebx
	jmp	5b
	/* run beside the test, so imports and messages use short paths. In a copy of its name: on Windows this memory is still of who called (core/win.S) */
6:	movq	%r13, %rdi
	call	strdup@PLT
	movq	%rax, %r13
	movq	%r13, %rdi
	movl	$'/', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	7f
	movb	$0, (%rax)
	movq	%r13, %rdi
	leaq	1(%rax), %r13
	call	chdir@PLT
7:	leaq	q_lyn(%rip), %rax
	movq	%rax, 40(%rsp)
	leaq	48(%rsp), %rcx
	testq	%r12, %r12
	je	8f
	movq	%r12, (%rcx)
	addq	$8, %rcx
8:	movq	%r13, (%rcx)
	movq	$0, 8(%rcx)
	leaq	q_self(%rip), %rdi
	leaq	40(%rsp), %rsi
	call	execv@PLT
	movl	$127, %edi
	call	_exit@PLT
	.size	qa_run, .-qa_run

/* the lines of qa_out that begin with the text rdx go from there to r8, that has 1024, one after another. What stays is looked at as always */
	.type	qa_apart, @function
qa_apart:
	movq	%rdx, %r10
	movq	%r8, %r11
	leaq	960(%r8), %r9			/* its end */
	leaq	qa_out(%rip), %rsi
	movq	%rsi, %rdi
1:	cmpb	$0, (%rsi)			/* a line */
	je	8f
	movq	%r10, %rdx
	xorl	%ecx, %ecx
2:	movzbl	(%rdx,%rcx), %eax
	testl	%eax, %eax
	je	5f
	cmpb	(%rsi,%rcx), %al
	jne	3f
	incq	%rcx
	jmp	2b
3:	movzbl	(%rsi), %eax			/* one of the others */
	testl	%eax, %eax
	je	8f
	movb	%al, (%rdi)
	incq	%rsi
	incq	%rdi
	cmpl	$10, %eax
	jne	3b
	jmp	1b
5:	addq	%rcx, %rsi
	cmpq	%r11, %r8
	je	6f
	cmpq	%r9, %r8
	jae	6f
	movb	$10, (%r8)
	incq	%r8
6:	movzbl	(%rsi), %eax
	testl	%eax, %eax
	je	8f
	incq	%rsi
	cmpl	$10, %eax
	je	1b
	cmpl	$13, %eax
	je	6b
	cmpq	%r9, %r8
	jae	6b
	movb	%al, (%r8)
	incq	%r8
	jmp	6b
8:	movb	$0, (%rdi)
	movb	$0, (%r8)
	ret
	.size	qa_apart, .-qa_apart

/* rdi = "N/M" → eax 1 when 1<=M<=N<=20 */
	.type	qa_nm, @function
qa_nm:
	pushq	%rbx
	movq	%rdi, %rbx
	call	atoi@PLT
	movl	%eax, qa_mn(%rip)
	movq	%rbx, %rdi
1:	movb	(%rdi), %al
	testb	%al, %al
	je	2f
	cmpb	$'/', %al
	je	3f
	incq	%rdi
	jmp	1b
2:	xorl	%eax, %eax
	popq	%rbx
	ret
3:	incq	%rdi
	call	atoi@PLT
	movl	%eax, qa_mm(%rip)
	movl	qa_mn(%rip), %eax
	cmpl	$1, %eax
	jl	2b
	cmpl	$20, %eax
	jg	2b
	movl	qa_mm(%rip), %ecx
	cmpl	$1, %ecx
	jl	2b
	cmpl	%eax, %ecx
	jg	2b
	movl	$1, %eax
	popq	%rbx
	ret
	.size	qa_nm, .-qa_nm

/* rdi = a slot: rax = where its right runs of --mostly are, after all the slots. Only rcx changes */
	.type	qa_mslot, @function
qa_mslot:
	movq	%rdi, %rax
	subq	qa_shm(%rip), %rax
	shrq	$10, %rax
	movslq	qa_n(%rip), %rcx
	incq	%rcx
	salq	$10, %rcx
	addq	qa_shm(%rip), %rcx
	leaq	(%rcx,%rax,4), %rax
	ret
	.size	qa_mslot, .-qa_mslot

/* keep the tests that a change of qa_changed can break: those that `lyn affected` gives (tools/cmd/affected.lyn), one full path
 * for each line. What it says that is not a path (why it gives all) is printed. Never fewer: when it says more than qa_run keeps,
 * every test stays; when it does not end with 0, qa ends with what it said */
	.type	qa_select, @function
qa_select:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$16, %rsp
	movl	$65536, %edi
	call	malloc@PLT
	testq	%rax, %rax
	je	.Lqs_mem
	movq	%rax, %r14
	movq	qa_changed(%rip), %rdi
	xorl	%esi, %esi
	call	realpath@PLT
	testq	%rax, %rax
	je	1f
	movq	%rax, qa_changed(%rip)
1:	movl	qa_limit(%rip), %eax
	movl	%eax, qa_most(%rip)
	movl	$0, qa_nenv(%rip)
	movq	$0, 8(%rsp)
	movslq	qa_pc(%rip), %rdi		/* LYN_QA_IN: the full paths that were typed, one for each line */
	testq	%rdi, %rdi
	je	11f
	imulq	$4097, %rdi, %rdi
	addq	$16, %rdi
	call	malloc@PLT
	testq	%rax, %rax
	je	.Lqs_mem
	movq	%rax, 8(%rsp)
	movq	%rax, %rdi
	leaq	q_qain(%rip), %rsi
	call	strcpy@PLT
	xorl	%ebx, %ebx
10:	cmpl	qa_pc(%rip), %ebx
	jge	12f
	movq	qa_pv(%rip), %rax
	movq	(%rax,%rbx,8), %rdi
	xorl	%esi, %esi
	call	realpath@PLT
	testq	%rax, %rax
	je	13f
	movq	%rax, %r15
	movq	8(%rsp), %rdi
	movq	%rax, %rsi
	call	strcat@PLT
	movq	8(%rsp), %rdi
	leaq	q_nl(%rip), %rsi
	call	strcat@PLT
	movq	%r15, %rdi
	call	free@PLT
13:	incl	%ebx
	jmp	10b
12:	movq	8(%rsp), %rax
	movq	%rax, qa_env(%rip)
	movl	$1, qa_nenv(%rip)
11:	leaq	q_affected(%rip), %rdi
	movq	qa_changed(%rip), %rsi
	movq	%r14, %rdx
	call	qa_run
	movl	$0, qa_nenv(%rip)
	movl	%eax, (%rsp)
	movq	8(%rsp), %rdi
	call	free@PLT
	movl	(%rsp), %eax
	testl	%eax, %eax
	jne	.Lqs_bad
	movq	%r14, %rdi
	call	strlen@PLT
	cmpq	$61440, %rax
	jae	.Lqs_big
	movq	%r14, %rbx			/* the lines that are not paths */
2:	cmpb	$0, (%rbx)
	je	5f
	movq	%rbx, %rdi
	movl	$10, %esi
	call	strchrnul@PLT
	movq	%rax, %r12
	cmpb	$'/', (%rbx)
	je	3f
	leaq	q_saidl(%rip), %rdi
	movq	%r12, %rsi
	subq	%rbx, %rsi
	movq	%rbx, %rdx
	xorl	%eax, %eax
	call	printf@PLT
3:	movq	%r12, %rbx
	cmpb	$0, (%rbx)
	je	5f
	incq	%rbx
	jmp	2b
5:	xorl	%ebx, %ebx
	xorl	%r12d, %r12d
6:	cmpl	qa_n(%rip), %ebx
	jge	9f
	movq	qa_list(%rip), %rax
	movq	(%rax,%rbx,8), %r13
	movq	%r13, %rdi
	xorl	%esi, %esi
	call	realpath@PLT
	movq	%rax, %r15
	movq	%rax, %rsi
	testq	%rax, %rax
	jne	7f
	movq	%r13, %rsi
7:	movq	%r14, %rdi
	call	qa_isline
	movl	%eax, (%rsp)
	movq	%r15, %rdi
	call	free@PLT
	cmpl	$0, (%rsp)
	je	8f
	movq	qa_list(%rip), %rax
	movq	%r13, (%rax,%r12,8)
	incl	%r12d
	incl	%ebx
	jmp	6b
8:	movq	%r13, %rdi
	call	free@PLT
	incl	%ebx
	jmp	6b
9:	movl	%r12d, qa_n(%rip)
.Lqs_end:
	movq	%r14, %rdi
	call	free@PLT
	addq	$16, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lqs_big:
	leaq	q_selbig(%rip), %rdi
	call	puts@PLT
	jmp	.Lqs_end
.Lqs_bad:
	leaq	q_selbad(%rip), %rdi
	movl	%eax, %esi
	movq	%r14, %rdx
	xorl	%eax, %eax
	call	printf@PLT
	movl	$2, %edi
	call	exit@PLT
.Lqs_mem:
	leaq	q_selbad(%rip), %rdi
	movl	$-2, %esi
	leaq	q_empty(%rip), %rdx
	xorl	%eax, %eax
	call	printf@PLT
	movl	$2, %edi
	call	exit@PLT
	.size	qa_select, .-qa_select

/* rdi = text, rsi = path → eax 1 when the path is a whole line of the text */
	.type	qa_isline, @function
qa_isline:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rsi, %rdi
	call	strlen@PLT
	movq	%rax, %r13
1:	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	3f
	leaq	1(%rax), %rbx
	cmpq	%r14, %rax
	je	2f
	cmpb	$10, -1(%rax)
	jne	1b
2:	movzbl	(%rax,%r13), %ecx
	testb	%cl, %cl
	je	4f
	cmpb	$10, %cl
	jne	1b
4:	movl	$1, %eax
	jmp	5f
3:	xorl	%eax, %eax
5:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	qa_isline, .-qa_isline

/* rdi=text (edited in place): without the ends of line at its end */
	.type	qa_norm, @function
qa_norm:
	pushq	%rdi
	call	strlen@PLT
	popq	%rdi
	addq	%rdi, %rax
1:	cmpq	%rdi, %rax
	jbe	2f
	cmpb	$10, -1(%rax)
	jne	2f
	decq	%rax
	jmp	1b
2:	movb	$0, (%rax)
	ret
	.size	qa_norm, .-qa_norm

/* after the tests: public functions that no test of these paths calls (#1051). The list is tools/qa_uncalled.lyn */
	.type	qa_uncalled, @function
qa_uncalled:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$5640, %rsp			/* 0 exe · 4096 helper · 4400 argv · 4608 tests; +8 for call alignment */
	leaq	q_self(%rip), %rdi
	leaq	(%rsp), %rsi
	movl	$4095, %edx
	call	readlink@PLT
	testq	%rax, %rax
	js	9f
	movb	$0, (%rsp,%rax)
	call	lyn_root
	movq	%rax, %rcx
	leaq	4096(%rsp), %rdi
	movl	$256, %esi
	leaq	q_uncfmt(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	4400(%rsp), %r12
	movq	%rsp, (%r12)
	leaq	4096(%rsp), %rax
	movq	%rax, 8(%r12)
	xorl	%ebx, %ebx
	movl	qa_pc(%rip), %r13d
	cmpl	$0, %r13d
	jne	1f
	call	lyn_root
	movq	%rax, %rcx
	leaq	4608(%rsp), %rdi
	movl	$1024, %esi
	leaq	q_tests(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	4608(%rsp), %rax
	movq	%rax, 16(%r12)
	movq	$0, 24(%r12)
	jmp	3f
1:	xorl	%ebx, %ebx
2:	cmpl	%r13d, %ebx
	jge	4f
	cmpl	$16, %ebx
	jge	4f
	movq	qa_pv(%rip), %rax
	movq	(%rax,%rbx,8), %rax
	leaq	2(%rbx), %rcx
	movq	%rax, (%r12,%rcx,8)
	incl	%ebx
	jmp	2b
4:	leaq	2(%rbx), %rcx
	movq	$0, (%r12,%rcx,8)
3:	call	fork@PLT
	testl	%eax, %eax
	jne	5f
	movq	%rsp, %rdi
	movq	%r12, %rsi
	call	execv@PLT
	movl	$127, %edi
	call	_exit@PLT
5:	movl	%eax, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	waitpid@PLT
9:	addq	$5640, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	qa_uncalled, .-qa_uncalled

	.section	.rodata
	.align	16
q_A1:	.fill	16,1,64
q_Z1:	.fill	16,1,91
q_20:	.fill	16,1,32
/* 16-byte entries, empty = end */
q_skip:	.ascii	".\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0"
	.ascii	"..\0\0\0\0\0\0\0\0\0\0\0\0\0\0"
	.ascii	".git\0\0\0\0\0\0\0\0\0\0\0\0"
	.ascii	"target\0\0\0\0\0\0\0\0\0\0"
	.ascii	"node_modules\0\0\0\0"
	.byte	0
q_join:	.string	"%s/%s"
q_miss:	.string	"lyn: cannot open %s\n"
q_hit:	.string	"%s:%d:%.*s\n"
q_cnt:	.string	"%s:%lld\n"
q_quse:	.string	"usage: lyn qa [-j JOBS] [-t SECONDS] [-k TEXT] [--failed] [--slowest] [--repeat N] [--json] [--changed FILE] [--mostly N/M] [PATH...] | --sabotage SEED [PATH...]\n"
q_sab:	.string	"--sabotage"
q_sabcmd: .string "sabotage"
q_unstcmd: .string "unstable"
q_ofail: .string "--failed"
q_oslow: .string "--slowest"
q_ojson: .string "--json"
q_orep:	.string	"--repeat"
q_jhead: .string "{\"passed\":%d,\"failed\":%d,\"runs\":%d,\"ms\":%lld,\"jobs\":%d,\"failures\":["
q_ju:	.string	"\\u%04x"
q_jagain: .string "],\"again\":["
q_jwhy:	.string	"],\"why\":["
q_jend:	.string	"]}\n"
q_jzero: .string "{\"passed\":0,\"failed\":0,\"runs\":0,\"ms\":0,\"jobs\":0,\"failures\":[],\"why\":[]}"
q_nofail: .string "qa: no failures were kept from the last run"
q_slowh: .string "qa: the ten slowest\n"
q_slowl: .string "  %lld ms %s\n"
q_state: .string "%s/target/qa-failed"
q_stenv: .string "LYN_QA_STATE"
q_w:	.string	"w"
q_changed: .string "--changed"
q_mostly: .string "--mostly"
q_mostl: .string "mostly %s: %d of %d\n"
q_mostf: .string "mostly: %d of %d right"
q_affected: .string "affected"
q_qain:	.string	"LYN_QA_IN="
q_nl:	.string	"\n"
q_mbad:	.string	"qa: --mostly N/M: N from 1 to 20, M from 1 to N\n"
q_mrep:	.string	"qa: --mostly runs each test N times itself: not with --repeat\n"
q_mcost: .string "qa: --mostly %d/%d of %d tests is %d runs: at most 100\n"
q_empty: .string ""
q_saidl: .string "qa: %.*s\n"
q_selbig: .string "qa: lyn affected said more than 60 KiB: every test is run, rather than fewer"
q_selbad: .string "qa: lyn affected ended with %d: %s\n"
q_tests: .string "%s/tests"
q_uncfmt: .string "%s/tools/qa_uncalled.lyn"
q_none:	.string	"qa: no tests found"
q_fail:	.string	"FAIL %s %s\n"
q_again: .string "  %s\n"
q_cmd: .string "lyn qa %s"
q_cmd_seed: .string "LYN_SEED=%s lyn qa %s"
q_seed:	.string	"// seed: "
q_lynseed: .string "// env: LYN_SEED="
q_seedenv: .string "LYN_SEED"
q_sum:	.string	"qa: %d passed, %d failed (%d runs) in %lld ms, %d jobs\n"
q_peaks: .string	"qa: peak %.1f MB\n"
q_peak1: .string	"  peak %.1f MB\n"
q_windows: .string "Windows"
q_taken: .string "qa-taken: "
q_note:	.string "qa-note: "
q_says:	.string	"qa: %s\n"
q_one:	.string	"%s"
q_notchk: .string "COULD NOT BE CHECKED %s: a file was taken away: %s\n"
q_aside: .string "qa: could not be checked: %d, a file was taken away\n"
q_mark:	.string	"// expect"
q_eol:	.string	"\r\n"
q_dexp:	.string	"// expect: "
q_derr:	.string	"// expect-err: "
q_dout:	.string	"// expect-out: "
q_denv:	.string	"// env: "
q_darg:	.string	"// args: "
q_dlim:	.string	"// limit: "
q_bad:	.string	"[%s] exit %d, got:\n%.700s"
q_time:	.string	"[%s] stopped after %d ms"
q_run:	.string	"run"
q_null:	.string	"/dev/null"
q_self:	.string	"/proc/self/exe"
q_lyn:	.string	"lyn"
q_reused: .string "qa: reused %d\n"
q_seenfmt: .string "%s/target/qa-seen/%s"
q_tgtdir: .string "%s/target"
q_seendir: .string "%s/target/qa-seen"
q_std:	.string	"%s/std"
q_src:	.string	"%s/src"
q_tools: .string "%s/tools"
q_docs:	.string	"%s/docs"
q_examples: .string "%s/examples"
q_readme: .string "%s/README.md"
q_contrib: .string "%s/CONTRIBUTING.md"
q_agents: .string "%s/AGENTS.md"
q_license: .string "%s/LICENSE"
q_lynseedv: .string "LYN_SEED"
q_gcstress: .string "LYN_GC_STRESS"
q_lynopt: .string "LYN_OPT"
q_lynmemo: .string "LYN_MEMO"
q_dot:	.string	"."
q_hex:	.string	"%016llx %lld %s\n"
q_line:	.string	"%016llx %lld %s"
q_onlyhex: .string "%016llx"
q_onlyhash: .string "%016llx "
q_fresh: .string "LYN_QA_FRESH"

/* ---- kept passes (#701) ---- */
	.type	qa_reuse_ptr, @function
qa_reuse_ptr:
	movslq	qa_n(%rip), %rax
	leaq	1(%rax), %rcx
	salq	$10, %rcx
	addq	qa_shm(%rip), %rcx
	leaq	(%rcx,%rax,4), %rax
	ret
	.size	qa_reuse_ptr, .-qa_reuse_ptr

/* rdi bytes, rsi length. Mixes into qa_h. */
	.type	qa_mix, @function
qa_mix:
	movq	qa_h(%rip), %rax
1:	testq	%rsi, %rsi
	je	2f
	movzbq	(%rdi), %rcx
	xorq	%rcx, %rax
	movabs	$1099511628211, %rcx
	imulq	%rcx, %rax
	incq	%rdi
	decq	%rsi
	jmp	1b
2:	movq	%rax, qa_h(%rip)
	ret
	.size	qa_mix, .-qa_mix

	.type	qa_mix0, @function
qa_mix0:
	pushq	%rbx
	movq	%rdi, %rbx
	call	strlen@PLT
	movq	%rbx, %rdi
	movq	%rax, %rsi
	popq	%rbx
	jmp	qa_mix
	.size	qa_mix0, .-qa_mix0

/* rdi path → rax bytes or 0, rdx length. Own buffer: slurp holds the test being read. */
	.type	qa_read, @function
qa_read:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$144, %rsp
	xorl	%esi, %esi
	xorl	%eax, %eax
	call	open@PLT
	testl	%eax, %eax
	js	8f
	movl	%eax, %ebx
	movl	%eax, %edi
	movq	%rsp, %rsi
	call	fstat@PLT
	testl	%eax, %eax
	jne	7f
	movq	48(%rsp), %r12
	leaq	1(%r12), %rsi
	cmpq	qa_readcap(%rip), %rsi
	jbe	1f
	addq	%rsi, %rsi
	movq	%rsi, qa_readcap(%rip)
	movq	qa_readbuf(%rip), %rdi
	call	realloc@PLT
	testq	%rax, %rax
	je	7f
	movq	%rax, qa_readbuf(%rip)
1:	xorl	%r13d, %r13d
2:	movq	%r12, %rdx
	subq	%r13, %rdx
	jle	3f
	movl	%ebx, %edi
	movq	qa_readbuf(%rip), %rsi
	addq	%r13, %rsi
	call	read@PLT
	testq	%rax, %rax
	jle	3f
	addq	%rax, %r13
	jmp	2b
3:	movl	%ebx, %edi
	call	close@PLT
	movq	qa_readbuf(%rip), %rax
	movb	$0, (%rax,%r13)
	movq	%r13, %rdx
	jmp	9f
7:	movl	%ebx, %edi
	call	close@PLT
8:	xorl	%eax, %eax
	xorl	%edx, %edx
9:	addq	$144, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	qa_read, .-qa_read

/* rdi path of a .lyn file: mix the path and the bytes */
	.type	qa_file, @function
qa_file:
	pushq	%rbx
	movq	%rdi, %rbx
	call	qa_mix0
	movq	%rbx, %rdi
	call	qa_read
	testq	%rax, %rax
	je	1f
	movq	%rax, %rdi
	movq	%rdx, %rsi
	call	qa_mix
1:	popq	%rbx
	ret
	.size	qa_file, .-qa_file

/* walk_cb: a .lyn file */
	.type	qa_lynfile, @function
qa_lynfile:
	pushq	%rbx
	movq	%rdi, %rbx
	call	strlen@PLT
	cmpq	$4, %rax
	jb	1f
	leaq	-4(%rbx,%rax), %rdi
	cmpl	$0x6e796c2e, (%rdi)		/* ".lyn" */
	jne	1f
	movq	%rbx, %rdi
	call	qa_file
1:	popq	%rbx
	ret
	.size	qa_lynfile, .-qa_lynfile

	.type	qa_walklyn, @function
qa_walklyn:
	movq	walk_cb(%rip), %rax
	movq	%rax, qa_oldcb(%rip)
	leaq	qa_lynfile(%rip), %rax
	movq	%rax, walk_cb(%rip)
	movl	$-1, %esi
	call	walk
	movq	qa_oldcb(%rip), %rax
	movq	%rax, walk_cb(%rip)
	ret
	.size	qa_walklyn, .-qa_walklyn

/* walk_cb: every file */
	.type	qa_anyfile, @function
qa_anyfile:
	jmp	qa_file
	.size	qa_anyfile, .-qa_anyfile

	.type	qa_walkall, @function
qa_walkall:
	movq	walk_cb(%rip), %rax
	movq	%rax, qa_oldcb(%rip)
	leaq	qa_anyfile(%rip), %rax
	movq	%rax, walk_cb(%rip)
	movl	$-1, %esi
	call	walk
	movq	qa_oldcb(%rip), %rax
	movq	%rax, walk_cb(%rip)
	ret
	.size	qa_walkall, .-qa_walkall

/* rdi format with one %s, rsi root. Mix that path. */
	.type	qa_rootfile, @function
qa_rootfile:
	pushq	%rbx
	movq	%rsi, %rbx
	subq	$1040, %rsp
	movq	%rdi, %rdx
	movq	%rsp, %rdi
	movl	$1024, %esi
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	qa_file
	addq	$1040, %rsp
	popq	%rbx
	ret
	.size	qa_rootfile, .-qa_rootfile

	.type	qa_stamp, @function
qa_stamp:
	pushq	%rbx
	subq	$1040, %rsp
	movabs	$14695981039346656037, %rax
	movq	%rax, qa_h(%rip)
	movl	$0, qa_stamp_ok(%rip)
	leaq	q_self(%rip), %rdi
	leaq	qa_st(%rip), %rsi
	call	stat@PLT
	testl	%eax, %eax
	jne	9f
	leaq	qa_st+48(%rip), %rdi		/* st_size */
	movl	$8, %esi
	call	qa_mix
	leaq	qa_st+88(%rip), %rdi		/* st_mtime */
	movl	$16, %esi
	call	qa_mix
	call	lyn_root
	movq	%rax, %rbx
	leaq	(%rsp), %rdi
	movl	$1024, %esi
	leaq	q_std(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	qa_walkall
	leaq	(%rsp), %rdi
	movl	$1024, %esi
	leaq	q_src(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	qa_walkall
	leaq	(%rsp), %rdi
	movl	$1024, %esi
	leaq	q_tools(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	qa_walkall
	leaq	(%rsp), %rdi
	movl	$1024, %esi
	leaq	q_docs(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	qa_walkall
	leaq	(%rsp), %rdi
	movl	$1024, %esi
	leaq	q_examples(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	qa_walkall
	leaq	q_readme(%rip), %rdi
	movq	%rbx, %rsi
	call	qa_rootfile
	leaq	q_contrib(%rip), %rdi
	movq	%rbx, %rsi
	call	qa_rootfile
	leaq	q_agents(%rip), %rdi
	movq	%rbx, %rsi
	call	qa_rootfile
	leaq	q_license(%rip), %rdi
	movq	%rbx, %rsi
	call	qa_rootfile
	leaq	q_lynseedv(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	2f
	movq	%rax, %rdi
	call	qa_mix0
2:	leaq	q_gcstress(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	3f
	movq	%rax, %rdi
	call	qa_mix0
3:	leaq	q_lynopt(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	4f
	movq	%rax, %rdi
	call	qa_mix0
4:	leaq	q_lynmemo(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	1f
	movq	%rax, %rdi
	call	qa_mix0
1:	leaq	(%rsp), %rdi
	movl	$1024, %esi
	leaq	q_tgtdir(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	movl	$0755, %esi
	call	mkdir@PLT
	leaq	(%rsp), %rdi
	movl	$1024, %esi
	leaq	q_seendir(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	movl	$0755, %esi
	call	mkdir@PLT
	leaq	qa_hex(%rip), %rdi
	movl	$20, %esi
	leaq	q_onlyhex(%rip), %rdx
	movq	qa_h(%rip), %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	qa_seenpath(%rip), %rdi
	movl	$1024, %esi
	leaq	q_seenfmt(%rip), %rdx
	movq	%rbx, %rcx
	leaq	qa_hex(%rip), %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	$1, qa_stamp_ok(%rip)
9:	addq	$1040, %rsp
	popq	%rbx
	ret
	.size	qa_stamp, .-qa_stamp

/* rdi test path. Hash the test, the .lyn files beside it, then look for that line. eax 1 when kept. */
	.type	qa_seen, @function
qa_seen:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	xorl	%eax, %eax
	cmpl	$0, qa_stamp_ok(%rip)
	je	9f
	movq	%rdi, %r12
	call	qa_read
	testq	%rax, %rax
	je	7f
	movq	%rax, %rdi
	leaq	q_note(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	jne	8f
7:	movq	%r12, %rdi
	call	qa_testhash
	movq	%rax, %rbx
	leaq	qa_seenpath(%rip), %rdi
	call	qa_read
	testq	%rax, %rax
	je	8f
	movq	%rax, %r12			/* seen text; test path no longer needed */
	/* the kept line is hash, peak, path */
	leaq	qa_linebuf(%rip), %rdi
	movl	$1100, %esi
	leaq	q_onlyhash(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%r12, %rdi
6:	leaq	qa_linebuf(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	8f
	cmpq	%r12, %rax
	je	5f
	cmpb	$10, -1(%rax)
	je	5f
	leaq	1(%rax), %rdi
	jmp	6b
5:	/* peak sits after the hash and a space; the path must be this test */
	leaq	17(%rax), %rdi
	pushq	%rax
	call	atoll@PLT
	movq	%rax, qa_peak(%rip)
	popq	%rax
	leaq	17(%rax), %rdi
	movl	$' ', %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	8f
	leaq	1(%rax), %rdi
	leaq	qa_dirbuf(%rip), %rsi
	call	strcmp_line
	testl	%eax, %eax
	jne	8f
	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	qa_seen, .-qa_seen

/* rdi test path. Saves the path in qa_dirbuf and returns the hash in rax. */
	.type	qa_testhash, @function
qa_testhash:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rdi, %r12
	leaq	qa_dirbuf(%rip), %rdi
	movl	$1024, %esi
	leaq	q_one(%rip), %rdx
	movq	%r12, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movabs	$14695981039346656037, %rax
	movq	%rax, qa_h(%rip)
	movq	%r12, %rdi
	call	qa_file
	/* siblings */
	movq	%r12, %rdi
	call	strdup@PLT
	movq	%rax, %rbx
	movq	%rbx, %rdi
	movl	$'/', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	1f
	movb	$0, (%rax)
	leaq	1(%rax), %r13
	jmp	2f
1:	movq	%rbx, %rdi
	call	free@PLT
	leaq	q_dot(%rip), %rbx
	movq	%r12, %r13
	xorl	%eax, %eax
	movq	%rbx, %rdi
	jmp	3f
2:	movq	%rbx, %rdi
3:	call	opendir@PLT
	testq	%rax, %rax
	je	8f
	movq	%rax, %r12
4:	movq	%r12, %rdi
	call	readdir@PLT
	testq	%rax, %rax
	je	7f
	leaq	19(%rax), %rdi
	movq	%rdi, %rsi
	pushq	%rdi
	call	strlen@PLT
	popq	%rdi
	cmpq	$4, %rax
	jb	4b
	leaq	-4(%rdi,%rax), %rcx
	cmpl	$0x6e796c2e, (%rcx)
	jne	4b
	movq	%rdi, %rsi
	movq	%r13, %rdi
	pushq	%rsi
	call	strcmp@PLT
	popq	%rsi
	testl	%eax, %eax
	je	4b
	/* join dir/name into a stack path: reuse qa_seenpath tail? seen path must stay. use qa_linebuf */
	pushq	%rsi
	leaq	qa_linebuf(%rip), %rdi
	movl	$1100, %esi
	leaq	q_join(%rip), %rdx
	cmpq	$0, %rbx
	movq	%rbx, %rcx
	popq	%r8
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	qa_linebuf(%rip), %rdi
	call	qa_file
	jmp	4b
7:	movq	%r12, %rdi
	call	closedir@PLT
8:	cmpq	$0, %rbx
	je	6f
	leaq	q_dot(%rip), %rax
	cmpq	%rax, %rbx
	je	6f
	movq	%rbx, %rdi
	call	free@PLT
6:	movq	qa_h(%rip), %rax
	addq	$8, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	qa_testhash, .-qa_testhash

/* rdi a line, rsi the path. eax 0 when the line is that path and a newline or the end. */
	.type	strcmp_line, @function
strcmp_line:
1:	movzbl	(%rsi), %eax
	movzbl	(%rdi), %ecx
	cmpb	$10, %cl
	je	2f
	testb	%cl, %cl
	je	2f
	cmpb	%cl, %al
	jne	3f
	incq	%rdi
	incq	%rsi
	jmp	1b
2:	testb	%al, %al
	jne	3f
	xorl	%eax, %eax
	ret
3:	movl	$1, %eax
	ret
	.size	strcmp_line, .-strcmp_line

/* rdi test path. Append the kept line when it is not there. */
	.type	qa_pass, @function
qa_pass:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	cmpl	$0, qa_stamp_ok(%rip)
	je	9f
	cmpl	$0, qa_mn(%rip)
	jne	9f
	cmpl	$1, qa_repeat(%rip)
	jg	9f
	cmpl	$0, qa_json(%rip)
	jne	9f
	movq	%rdi, %r12
	leaq	q_fresh(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	jne	9f
	movq	%r12, %rdi
	call	qa_testhash
	movq	%rax, %rbx
	leaq	qa_linebuf(%rip), %rdi
	movl	$1100, %esi
	leaq	q_hex(%rip), %rdx
	movq	%rbx, %rcx
	movq	qa_peak(%rip), %r8
	leaq	qa_dirbuf(%rip), %r9
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	qa_seenpath(%rip), %rdi
	movl	$0102, %esi			/* O_RDWR|O_CREAT */
	movl	$0644, %edx
	xorl	%eax, %eax
	call	open@PLT
	testl	%eax, %eax
	js	9f
	movl	%eax, %ebx
	movl	%ebx, %edi
	movl	$2, %esi			/* LOCK_EX */
	call	flock@PLT
	movl	%ebx, %edi
	xorl	%esi, %esi
	movl	$2, %edx			/* SEEK_END */
	call	lseek@PLT
	/* read the file back: slurp needs the path, and the fd stays locked */
	leaq	qa_seenpath(%rip), %rdi
	call	qa_read
	testq	%rax, %rax
	je	2f
	movq	%rax, %rdi
	/* search without the newline so a last line matches */
	leaq	qa_linebuf(%rip), %rsi
	/* linebuf ends with newline; compare without it */
	pushq	%rdi
	leaq	qa_linebuf(%rip), %rdi
	call	strlen@PLT
	popq	%rdi
	testq	%rax, %rax
	je	2f
	cmpb	$10, qa_linebuf-1(%rip,%rax)
	jne	3f
	movb	$0, qa_linebuf-1(%rip,%rax)
3:	leaq	qa_linebuf(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	jne	4f
2:	leaq	qa_linebuf(%rip), %rdi
	call	strlen@PLT
	/* the newline was cleared: put it back */
	leaq	qa_linebuf(%rip), %rcx
	movb	$10, (%rcx,%rax)
	movb	$0, 1(%rcx,%rax)
	movl	%ebx, %edi
	leaq	qa_linebuf(%rip), %rsi
	leaq	1(%rax), %rdx
	call	write@PLT
	jmp	5f
4:	/* restore newline for the next caller */
	leaq	qa_linebuf(%rip), %rdi
	call	strlen@PLT
	movb	$10, qa_linebuf(%rip,%rax)
5:	movl	%ebx, %edi
	movl	$8, %esi			/* LOCK_UN */
	call	flock@PLT
	movl	%ebx, %edi
	call	close@PLT
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	qa_pass, .-qa_pass

	.data
qa_limit: .long	10000				/* ms per run */

	.bss
	.align	8
walk_cb: .skip	8
slurp_buf: .skip 8
slurp_cap: .skip 8
gr_pat:	.skip	8
gr_plen: .skip	8
gr_hits: .skip	8
gr_low:	.skip	8
gr_lcap: .skip	8
qa_filter: .skip 8
qa_most: .skip	8				/* ms for this one */
qa_list: .skip	8
qa_shm:	.skip	8
qa_last_peak: .skip 8
	.section	.rodata
	.align	8
q_1024:	.double	1024.0
	.bss
qa_err:	.skip	8
qa_pre:	.skip	8
qa_args: .skip	8
qa_env:	.skip	64
walk_err: .skip	4
gr_i:	.skip	4
gr_l:	.skip	4
gr_cnt:	.skip	4
qa_n:	.skip	4
qa_nenv: .skip	4
qa_hasexp: .skip 4
qa_aside: .skip	4
qa_win:	.skip	4
qa_mn:	.skip	4
qa_mm:	.skip	4
qa_mok:	.skip	4
qa_mleft: .skip	4
qa_mright: .skip 4
qa_pc:	.skip	4
qa_pv:	.skip	8
qa_changed: .skip 8
qa_failed: .skip 4
qa_slow: .skip 4
qa_json: .skip 4
qa_repeat: .skip 4
qa_left: .skip 4
qa_state: .skip 8
qa_stbuf: .skip 1024
qa_gone: .skip	1024
qa_said: .skip	1024
qa_cmd:	.skip	8192
qa_h:	.skip	8
qa_stamp_ok: .skip 4
qa_hex:	.skip	20
qa_seenpath: .skip 1024
qa_linebuf: .skip 1200
qa_st:	.skip	144
qa_dirbuf: .skip 4096
qa_oldcb: .skip 8
qa_peak: .skip 8
qa_readbuf: .skip 8
qa_readcap: .skip 8
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
qa_exp:	.skip	8192	
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
qa_out:	.skip	65536	
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
qa_sink:	.skip	4096	
	.popsection
