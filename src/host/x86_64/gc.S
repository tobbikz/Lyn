/* gc.S — memory of the evaluator (#546).
 *
 * Program text (AST, names) lives in the bump arena of fe.S and is never freed. After
 * load, aalloc comes here: a mark-sweep collector over size-class cells. It is
 * conservative: any aligned word in the roots or in a live cell that points into a
 * cell keeps it, so the evaluator and the kits need no annotations.
 * Roots: registers, C stack, .data/.bss, the malloc heap, the arena, the env stack.
 *
 * LYN_GC_STRESS fills freed cells with 0xDB. =1 collects on every allocation while the collections of the process took less than
 * GC_FREE, and after that spaces them so that they take about half as long as the rest of the program (#1200). =all collects on
 * every allocation to the end, =N (more than 1) every N.
 * LYN_MEM_LIMIT=BYTES ends with E508 when the heap would grow past them (lyn sabotage).
 */
	.section	.note.GNU-stack,"",@progbits
	.set	BLK, 16				/* 64 KiB blocks */
	.set	NBLK, 131072			/* 8 GiB */
	.set	LARGE, 254
	.set	GC_BIG, 32<<20
	.set	CONT, 255
	.set	GC_FREE, 20000000		/* ns that LYN_GC_STRESS=1 collects on every allocation */
	.set	GC_EACH, 11			/* 2048 ns at most counted for each allocation */
	.set	GC_SHARE, 1			/* after GC_FREE they take half as long as the rest */
	.set	GC_FAR, 16777216		/* the most allocations between two of its collections */
	.set	GC_MIN, 4194304		/* collect at least every 4 MiB: it fits in the cache, and less is as slow as more */
	.set	GC_LOW, 262144			/* but every 256 KiB while that takes less than a part in 128 of the time: a server that waits stays small */
	.text

	.type	gc_boot, @function
gc_boot:					/* before main: (argc, argv, envp) */
	subq	$8, %rsp
	movq	%rsi, gc_base(%rip)		/* argv lies above every frame */
	movl	$-4, %edi			/* M_MMAP_MAX=0: malloc stays in the brk heap, */
	xorl	%esi, %esi			/* which is scanned as a root */
	call	mallopt@PLT
	movl	$16, %edi
	call	malloc@PLT
	andq	$-4096, %rax
	movq	%rax, gc_brk0(%rip)
	leaq	c_stress(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	1f
	movq	%rax, (%rsp)
	movq	%rax, %rdi
	leaq	c_all(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	2f
	movl	$1, %eax
	jmp	3f
2:	movq	(%rsp), %rdi
	call	atoi@PLT
	cmpl	$1, %eax
	jne	3f
	movl	%eax, gc_paced(%rip)
	movl	%eax, gc_gap(%rip)
3:	movl	%eax, gc_stress(%rip)
	movl	%eax, gc_count(%rip)
1:	leaq	c_memlim(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	2f
	movq	%rax, %rdi
	call	atol@PLT
	shrq	$BLK, %rax
	movq	%rax, gc_maxblk(%rip)
2:	addq	$8, %rsp
	ret
	.size	gc_boot, .-gc_boot
	.section	.init_array,"aw"
	.align	8
	.quad	gc_boot
	.text

/* reserve the heap and its tables, once */
	.type	gc_init, @function
gc_init:
	/* one piece: mark stack (512 MB), mark bits, lengths, classes, heap. Those that are used first are together, and share the
	   pages of the system that say where memory is */
	movabsq	$536870912+NBLK*256+NBLK*4+NBLK+8589934592+65536, %rsi
	call	gc_map
	movq	%rax, gc_stk(%rip)
	addq	$536870912, %rax
	movq	%rax, gc_bits(%rip)		/* mark bits */
	addq	$NBLK*256, %rax
	movq	%rax, gc_len(%rip)		/* LARGE: length; CONT: distance to the first */
	addq	$NBLK*4, %rax
	movq	%rax, gc_cls(%rip)		/* class of each block, 0 = free */
	addq	$NBLK+65535, %rax
	andq	$-65536, %rax
	movq	%rax, gc_heap(%rip)
	movq	$GC_LOW, gc_limit(%rip)
	movq	$GC_LOW, gc_floor(%rip)
	leaq	(GC_BIG+0x1fffff)(%rax), %rdi	/* who needs more than 32 MB gets them in pages of 2 MB: the system gives one each time that it is touched */
	andq	$-0x200000, %rdi
	movabsq	$8589934592, %rsi
	addq	%rax, %rsi
	subq	%rdi, %rsi
	movl	$14, %edx
	movl	$28, %eax			/* madvise(.., MADV_HUGEPAGE). When it cannot be, it is as it was */
	syscall
	ret
gc_map:						/* rsi=size → rax, zero pages, no reserve */
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$0x4022, %r10d
	movq	$-1, %r8
	xorl	%r9d, %r9d
	movl	$9, %eax
	syscall
	cmpq	$-4096, %rax
	ja	gc_oom
	ret
	.size	gc_init, .-gc_init

	.type	gc_oom, @function
gc_oom:
	andq	$-16, %rsp
	leaq	c_oom(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	gc_oom, .-gc_oom

/* rdi=bytes → rax zeroed memory. Clobbers only rax, rcx, rdx, rdi. */
	.globl	gc_alloc
	.type	gc_alloc, @function
gc_alloc:
	cmpq	$256, %rdi			/* a small one, when there is one waiting: most of them */
	ja	2f
	movl	gc_stress(%rip), %eax
	orl	prof_on(%rip), %eax
	jne	2f
	movq	gc_used(%rip), %rax
	cmpq	gc_limit(%rip), %rax
	ja	2f
	leaq	15(%rdi), %rcx
	shrq	$4, %rcx
	leaq	gc_map16(%rip), %rdx
	movzbl	(%rdx,%rcx), %ecx
	leaq	gc_free(%rip), %rdx
	leaq	(%rdx,%rcx,8), %rdx
	movq	(%rdx), %rax
	testq	%rax, %rax
	je	2f
	movq	(%rax), %rdi
	notq	%rdi
	movq	%rdi, (%rdx)
	leaq	gc_sz(%rip), %rdx
	movl	(%rdx,%rcx,4), %ecx
	addq	%rcx, gc_used(%rip)
	leaq	(%rax,%rcx), %rdi
	negq	%rcx
1:	movq	$0, (%rdi,%rcx)
	movq	$0, 8(%rdi,%rcx)
	addq	$16, %rcx
	jne	1b
	ret
2:	pushq	%rsi
	pushq	%r8
	pushq	%r9
	pushq	%r10
	pushq	%r11
	pushq	%rbx
	movq	%rdi, %rbx
	cmpq	$0, gc_heap(%rip)
	jne	1f
	call	gc_init
1:
	cmpl	$0, prof_on(%rip)
	je	2f
	call	prof_alloc
2:
	cmpl	$0, gc_stress(%rip)
	jne	.Lga_stress
.Lga_go:
	movq	gc_used(%rip), %rax
	cmpq	gc_limit(%rip), %rax
	ja	.Lga_collect
.Lga_get:
	cmpq	$32768, %rbx
	ja	.Lga_large
	leaq	15(%rbx), %rax
	shrq	$4, %rax
	leaq	gc_map16(%rip), %rdx
	movzbl	(%rdx,%rax), %r8d		/* class */
	leaq	gc_sz(%rip), %rdx
	movl	(%rdx,%r8,4), %r9d		/* cell size */
	leaq	gc_free(%rip), %r10
	movq	(%r10,%r8,8), %rax
	testq	%rax, %rax
	je	.Lga_block
.Lga_pop:
	/* the link is stored inverted, so a stale pointer does not chain through it */
	movq	(%rax), %rcx
	notq	%rcx
	movq	%rcx, (%r10,%r8,8)
	addq	%r9, gc_used(%rip)
	movq	%rax, %rdx
	movq	%rax, %rdi
	movl	%r9d, %ecx
	shrl	$3, %ecx
	xorl	%eax, %eax
	cmpl	$64, %ecx			/* a small one: `rep` takes longer to begin than all of it */
	ja	2f
1:	movq	%rax, (%rdi)
	movq	%rax, 8(%rdi)
	addq	$16, %rdi
	subl	$2, %ecx
	jg	1b
	movq	%rdx, %rax
	jmp	.Lga_ret
2:	rep stosq
	movq	%rdx, %rax
.Lga_ret:
	popq	%rbx
	popq	%r11
	popq	%r10
	popq	%r9
	popq	%r8
	popq	%rsi
	ret
.Lga_block:
	/* the cells of a block are linked a page at a time: a short program does not touch the others */
	leaq	gc_tail(%rip), %rdx
	movq	(%rdx,%r8,8), %rax
	testq	%rax, %rax
	jne	1f
	movl	$1, %esi
	call	gc_run				/* rax=block index */
	movq	gc_cls(%rip), %rdx
	leal	1(%r8), %ecx
	movb	%cl, (%rdx,%rax)
	shlq	$BLK, %rax
	addq	gc_heap(%rip), %rax
1:	/* link the cells, lowest address first */
	movq	%rax, %rdi
	orq	$65535, %rdi
	incq	%rdi				/* end of the block */
	leaq	4096(%rax), %r11
	movq	%rax, %rdx
2:	leaq	(%rdx,%r9), %rcx
	leaq	(%rcx,%r9), %rsi
	cmpq	%rdi, %rsi
	ja	3f
	cmpq	%r11, %rcx
	jae	4f
	movq	%rcx, %rsi
	notq	%rsi
	movq	%rsi, (%rdx)
	movq	%rcx, %rdx
	jmp	2b
3:	xorl	%ecx, %ecx			/* that was the last one */
4:	movq	$-1, (%rdx)
	leaq	gc_tail(%rip), %rsi
	movq	%rcx, (%rsi,%r8,8)
	jmp	.Lga_pop
.Lga_large:
	leaq	65535(%rbx), %rsi
	shrq	$BLK, %rsi
	movq	%rsi, %r9
	call	gc_run
	movq	gc_cls(%rip), %rdx
	addq	%rax, %rdx
	movq	gc_len(%rip), %rdi
	leaq	(%rdi,%rax,4), %rdi
	movb	$LARGE, (%rdx)
	movl	%r9d, (%rdi)
	movl	$1, %ecx
4:	cmpq	%r9, %rcx
	jae	5f
	movb	$CONT, (%rdx,%rcx)
	movl	%ecx, (%rdi,%rcx,4)
	incq	%rcx
	jmp	4b
5:	shlq	$BLK, %r9
	addq	%r9, gc_used(%rip)
	cmpl	$0, gc_nums(%rip)
	je	6f
	orl	$0x80000000, (%rdi)		/* nobody looks for addresses in it, and it is not made 0 */
	movl	$0, gc_nums(%rip)
	shlq	$BLK, %rax
	addq	gc_heap(%rip), %rax
	jmp	.Lga_ret
6:	shlq	$BLK, %rax
	addq	gc_heap(%rip), %rax
	cmpl	$0, gc_new(%rip)
	jne	.Lga_ret
	movq	%rax, %rdx
	movq	%rax, %rdi
	movq	%r9, %rcx
	shrq	$3, %rcx
	xorl	%eax, %eax
	rep stosq
	movq	%rdx, %rax
	jmp	.Lga_ret
.Lga_stress:
	decl	gc_count(%rip)
	jg	.Lga_go
	cmpl	$0, gc_paced(%rip)
	je	1f
	call	gc_pace
	jmp	.Lga_get
1:	movl	gc_stress(%rip), %eax
	movl	%eax, gc_count(%rip)
.Lga_collect:
	call	gc_collect
	jmp	.Lga_get
	.size	gc_alloc, .-gc_alloc

/* One collection of LYN_GC_STRESS=1, and how many allocations until the next. The collections may take GC_FREE and half as long as
 * the program ran outside of them. Called from gc_alloc, that keeps rsi, r8-r11 and rbx. */
	.type	gc_pace, @function
gc_pace:
	pushq	%r12
	pushq	%r13
	pushq	%r14
	call	gc_clock
	movq	%rax, %r12			/* before */
	cmpq	$0, gc_last(%rip)
	jne	1f
	movq	%rax, gc_last(%rip)
1:	call	gc_collect
	call	gc_clock
	movq	%rax, %r13			/* after */
	movq	%r12, %r14
	subq	gc_last(%rip), %r14		/* outside, since the last one */
	movq	%rax, gc_last(%rip)
	subq	%r12, %rax			/* this one */
	addq	%rax, gc_spent(%rip)
	movq	gc_spent(%rip), %rcx
	movl	gc_gap(%rip), %r8d
	movq	%r8, %rdx			/* time spent waiting for another program earns nothing: */
	shlq	$GC_EACH, %rdx			/* so much for each allocation at most */
	cmpq	%rdx, %r14
	cmovaq	%rdx, %r14
	addq	%r14, gc_work(%rip)
	movq	gc_work(%rip), %r13		/* outside, in all */
	shrq	$GC_SHARE, %r13
	addq	$GC_FREE, %r13			/* what they may take */
	subq	%rcx, %r13			/* below 0: too much */
	movl	$1, %r9d
	js	2f
	cmpq	$1, %r8
	je	8f
2:	subq	%r13, %rax			/* how long to wait: the cost of one, and what is owed */
	shlq	$GC_SHARE, %rax
	jle	7f
	movl	$1000000000, %ecx		/* a second at most: the product stays in 64 bits */
	cmpq	%rcx, %rax
	cmovaq	%rcx, %rax
	movl	$1000, %ecx			/* less than a microsecond says little */
	cmpq	%rcx, %r14
	cmovbq	%rcx, %r14
	imulq	%r8, %rax
	xorl	%edx, %edx
	divq	%r14
	leaq	(%r8,%r8), %rcx
	leaq	(%r8,%rcx,4), %rcx		/* at most nine times as far at once */
	cmpq	%rcx, %rax
	cmovaq	%rcx, %rax
	movq	%rax, %r9
7:	movq	%r8, %rcx
	shrq	$2, %rcx
	cmpq	%rcx, %r9
	cmovbq	%rcx, %r9
	movl	$1, %ecx
	cmpq	%rcx, %r9
	cmovbq	%rcx, %r9
	movl	$GC_FAR, %ecx
	cmpq	%rcx, %r9
	cmovaq	%rcx, %r9
	cmpq	$8, %r9
	jb	8f
	/* a little more or less, so that a loop is not always met at the same place */
	movl	gc_seed(%rip), %ecx
	imull	$1103515245, %ecx
	addl	$12345, %ecx
	movl	%ecx, gc_seed(%rip)
	shrl	$16, %ecx
	movq	%r9, %rdx
	shrq	$2, %rdx
	subq	%rdx, %r9
	imulq	%rcx, %rdx
	shrq	$15, %rdx
	addq	%rdx, %r9
8:	movl	%r9d, gc_gap(%rip)
	movl	%r9d, gc_count(%rip)
	popq	%r14
	popq	%r13
	popq	%r12
	ret
	.size	gc_pace, .-gc_pace

/* rsi=number of blocks → rax=first of a free run. Keeps r8-r10. */
	.type	gc_run, @function
gc_run:
	movq	gc_cls(%rip), %rdi
	movq	gc_rover(%rip), %rax
	movl	$2, %r11d			/* from the rover, then from 0 */
1:	xorl	%ecx, %ecx			/* free blocks in a row */
2:	cmpq	gc_top(%rip), %rax
	jae	4f
	cmpb	$1, (%rdi,%rax)			/* CF=1 when free */
	jnc	3f
	incq	%rcx
	incq	%rax
	cmpq	%rsi, %rcx
	jb	2b
	movl	$0, gc_new(%rip)
	movq	%rax, gc_rover(%rip)
	subq	%rsi, %rax
	ret
3:	incq	%rax
	jmp	1b
4:	decl	%r11d
	je	5f
	xorl	%eax, %eax
	jmp	1b
5:	movl	$1, gc_new(%rip)		/* nobody was ever there: it is all zeros */
	movq	gc_top(%rip), %rax
	leaq	(%rax,%rsi), %rcx
	cmpq	$NBLK, %rcx
	ja	gc_oom
	movq	gc_maxblk(%rip), %r11		/* LYN_MEM_LIMIT: a computer with less memory, to test what a program does then */
	testq	%r11, %r11
	je	6f
	cmpq	%r11, %rcx
	ja	gc_oom
6:	movq	%rcx, gc_top(%rip)
	movq	%rcx, gc_rover(%rip)
	ret
	.size	gc_run, .-gc_run

/* rdi bytes for numbers only: what was there may be there still > rax */
/* the same, and who asks writes all that it says to have: one that was used before comes as it is, without zeros first */
	.globl	gc_rawn
	.type	gc_rawn, @function
gc_rawn:
	cmpq	$32768, %rdi
	ja	gc_raw
	movl	gc_stress(%rip), %eax
	orl	prof_on(%rip), %eax
	jne	gc_raw
	cmpl	$0, gc_on(%rip)
	je	gc_raw
	movq	gc_used(%rip), %rax
	cmpq	gc_limit(%rip), %rax
	ja	gc_raw
	leaq	15(%rdi), %rcx
	shrq	$4, %rcx
	leaq	gc_map16(%rip), %rdx
	movzbl	(%rdx,%rcx), %ecx
	leaq	gc_free(%rip), %rdx
	leaq	(%rdx,%rcx,8), %rdx
	movq	(%rdx), %rax
	testq	%rax, %rax
	je	gc_raw
	movq	(%rax), %rdi
	notq	%rdi
	movq	%rdi, (%rdx)
	leaq	gc_sz(%rip), %rdx
	movl	(%rdx,%rcx,4), %ecx
	addq	%rcx, gc_used(%rip)
	movq	$0, (%rax)
	ret

	.globl	gc_raw
	.type	gc_raw, @function
gc_raw:
	cmpl	$0, gc_on(%rip)
	je	aalloc
	cmpq	$32768, %rdi
	jbe	gc_alloc
	pushq	%rdi
	cmpq	$0, gc_heap(%rip)
	jne	1f
	call	gc_init
1:	popq	%rdi
	movl	$1, gc_nums(%rip)
	jmp	gc_alloc

/* rdi what gc_raw gave, that nobody else knows, rsi bytes of it in use, rdx bytes wanted > rax the same with that room, or another place */
	.globl	gc_grow
	.type	gc_grow, @function
gc_grow:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	xorl	%r14d, %r14d			/* blocks that it has */
	testq	%rdi, %rdi
	je	5f
	cmpl	$0, gc_on(%rip)
	je	5f
	movq	%rdi, %rax
	subq	gc_heap(%rip), %rax
	shrq	$BLK, %rax
	movq	%rax, %r15
	movq	gc_cls(%rip), %rcx
	cmpb	$LARGE, (%rcx,%rax)
	jne	5f
	movq	gc_len(%rip), %rdx
	movl	(%rdx,%rax,4), %r14d
	andl	$0x7fffffff, %r14d
	leaq	65535(%r13), %rsi
	shrq	$BLK, %rsi			/* are the next ones free? */
	movq	%r14, %rdi
1:	cmpq	%rsi, %rdi
	jae	3f
	leaq	(%r15,%rdi), %r8
	cmpq	gc_top(%rip), %r8
	jae	2f
	cmpb	$0, (%rcx,%r8)
	jne	5f
2:	incq	%rdi
	jmp	1b
3:	leaq	(%r15,%rsi), %r8
	cmpq	$NBLK, %r8
	jae	5f
	cmpq	gc_top(%rip), %r8
	jbe	31f
	movq	%r8, gc_top(%rip)
	movq	%r8, gc_rover(%rip)
31:	movl	%esi, %eax
	orl	$0x80000000, %eax
	movl	%eax, (%rdx,%r15,4)
	movq	%rsi, %rax
	subq	%r14, %rax
	shlq	$BLK, %rax
	addq	%rax, gc_used(%rip)
	cmpl	$0, prof_on(%rip)		/* #802: what grows where it is is allocated too */
	je	32f
	pushq	%rbx
	movq	%rax, %rbx
	call	prof_alloc
	popq	%rbx
32:	leaq	(%rdx,%r15,4), %rdx
	addq	%r15, %rcx
4:	cmpq	%rsi, %r14
	jae	41f
	movb	$CONT, (%rcx,%r14)
	movl	%r14d, (%rdx,%r14,4)
	incq	%r14
	jmp	4b
41:	movq	%rbx, %rax
	jmp	9f
5:	movq	%r13, %rdi			/* another place, and the old one is free now */
	call	gc_raw
	movq	%rax, %r13
	movq	%rbx, %rsi
	movq	%rax, %rdi
	movq	%r12, %rcx
	shrq	$3, %rcx
	rep movsq
	testq	%rbx, %rbx
	je	6f
	movq	%rbx, %rdi
	call	gc_drop
6:	movq	%r13, %rax
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* rdi what gc_raw or gc_grow gave: nobody needs it any more */
	.globl	gc_drop
	.type	gc_drop, @function
gc_drop:
	cmpl	$0, gc_on(%rip)
	je	9f
	movq	%rdi, %rax
	subq	gc_heap(%rip), %rax
	shrq	$BLK, %rax
	cmpq	gc_top(%rip), %rax
	jae	9f
	movq	gc_cls(%rip), %rcx
	movzbl	(%rcx,%rax), %edx
	cmpl	$LARGE, %edx
	je	2f
	cmpl	$CONT, %edx
	je	9f
	decl	%edx				/* a cell: the first of those that are free */
	js	9f
	leaq	gc_sz(%rip), %rcx
	movl	(%rcx,%rdx,4), %ecx
	subq	%rcx, gc_used(%rip)
	jae	31f
	movq	$0, gc_used(%rip)		/* it is from before the last collection */
31:	cmpl	$0, gc_stress(%rip)
	je	3f
	pushq	%rdi
	movb	$0xDB, %al
	rep stosb
	popq	%rdi
3:	leaq	gc_free(%rip), %rcx
	movq	(%rcx,%rdx,8), %rax
	movq	%rdi, (%rcx,%rdx,8)
	testq	%rax, %rax
	jne	4f
	leaq	-1(%rax), %rax
	jmp	5f
4:	notq	%rax
5:	movq	%rax, (%rdi)
9:	ret
2:	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rax, %rbx
	movq	gc_heap(%rip), %r12
	movq	gc_len(%rip), %rdx
	movl	(%rdx,%rax,4), %esi
	andl	$0x7fffffff, %esi
	movq	%rsi, %rcx
	shlq	$BLK, %rcx
	subq	%rcx, gc_used(%rip)
	jae	3f
	movq	$0, gc_used(%rip)
3:	cmpq	gc_rover(%rip), %rbx
	jae	1f
	movq	%rbx, gc_rover(%rip)		/* the next one goes there: it is still in the processor */
1:	call	gc_release
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
9:	ret
	.local	gc_nums
	.comm	gc_nums, 4, 4

	.type	gc_collect, @function
gc_collect:
	movl	$1, gc_busy(%rip)
	pushq	%rbx				/* callee-saved registers become stack roots */
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	call	gc_clock
	movq	%rax, gc_t0(%rip)
	subq	%rax, gc_ns(%rip)
	leaq	gc_free(%rip), %rdi
	movl	$21, %ecx
	xorl	%eax, %eax
	rep stosq
	leaq	gc_tail(%rip), %rsi		/* the sweep looks at every cell but those that nobody had yet (gc_was) */
	leaq	gc_was(%rip), %rdi
	movl	$21, %ecx
1:	movq	(%rsi), %rdx
	movq	%rdx, (%rdi)
	movq	%rax, (%rsi)
	addq	$8, %rsi
	addq	$8, %rdi
	decl	%ecx
	jne	1b
	movq	gc_bits(%rip), %rdi
	movq	gc_top(%rip), %rcx
	shlq	$5, %rcx			/* 256 bytes of each block, and no more: the lengths and the classes of the blocks come after them */
	rep stosq
	call	pk_forget
	/* fixed while marking: r12 heap r13 bytes in use r14 mark stack pointer r15 bits */
	movq	gc_heap(%rip), %r12
	movq	gc_top(%rip), %r13
	shlq	$BLK, %r13
	movq	gc_stk(%rip), %r14
	movq	gc_bits(%rip), %r15
	movq	%rsp, %rcx
	subq	$192, %rsp
	andq	$-32, %rsp
	movq	%rcx, 152(%rsp)
	cmpl	$0, avx2(%rip)
	jne	1f
	call	nat_cpu
1:	cmpl	$1, avx2(%rip)
	jne	2f
	vmovups	%ymm0, (%rsp)			/* who asks for memory keeps these */
	vmovups	%ymm1, 32(%rsp)
	vmovups	%ymm5, 64(%rsp)
	vmovups	%ymm6, 96(%rsp)
	.irp	r, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
	vpor	%ymm\r, %ymm0, %ymm0		/* has somebody something in the upper halves? */
	.endr
	vmovups	%ymm0, 160(%rsp)
	movq	176(%rsp), %rax
	orq	184(%rsp), %rax
	movq	%rax, 144(%rsp)
	movabsq	$0x8000000000000000, %rax
	leaq	(%rax,%r13), %rcx
	vmovq	%rcx, %xmm6
	vpbroadcastq %xmm6, %ymm6
	subq	%r12, %rax
	vmovq	%rax, %xmm5
	vpbroadcastq %xmm5, %ymm5
2:	movq	152(%rsp), %rsi
	movq	gc_base(%rip), %rbp
	call	gc_range
	leaq	gc_range(%rip), %r8
	call	gc_stacks			/* those of the tasks (stack.S) */
	leaq	__data_start(%rip), %rsi
	leaq	no_roots(%rip), %rbp
	call	gc_range
	xorl	%edi, %edi
	movl	$12, %eax			/* brk(0) */
	syscall
	movq	%rax, %rbp
	movq	gc_brk0(%rip), %rsi
	call	gc_range
	movq	hp_far(%rip), %rsi		/* and where it goes on when there is no more room there (heap.S) */
	testq	%rsi, %rsi
	je	4f
	movq	hp_high(%rip), %rbp
	addq	$16, %rbp
	call	gc_range
4:
	movq	arena(%rip), %rsi
	movq	arena_n(%rip), %rbp
	addq	%rsi, %rbp
	call	gc_program
	movq	env(%rip), %rsi
	movslq	env_n(%rip), %rax
	leaq	(%rax,%rax,2), %rbp
	salq	$4, %rbp
	addq	%rsi, %rbp
	call	gc_range
	cmpl	$1, avx2(%rip)
	jne	3f
	vmovups	(%rsp), %ymm0
	vmovups	32(%rsp), %ymm1
	vmovups	64(%rsp), %ymm5
	vmovups	96(%rsp), %ymm6
	cmpq	$0, 144(%rsp)
	jne	3f
	vzeroupper				/* no: then they have to be as nobody had used them, or each Float after this takes a hundred times more */
3:	movq	152(%rsp), %rsp
	call	gc_sweep
	call	gc_clock
	addq	%rax, gc_ns(%rip)
	movq	%rax, %rsi
	subq	gc_t0(%rip), %rax		/* how long this one took, for gc_times */
	movq	gc_t0(%rip), %rdx		/* and how long the program went before it: too often is 4 MiB, twice as much each time */
	subq	gc_end(%rip), %rdx
	movq	%rsi, gc_end(%rip)
	movq	%rax, %rcx
	shlq	$7, %rcx
	movq	gc_floor(%rip), %rsi
	cmpq	%rdx, %rcx
	jbe	4f
	cmpq	$GC_MIN, %rsi
	jae	5f
	addq	%rsi, %rsi
	cmpq	%rsi, gc_limit(%rip)
	jae	6f
	movq	%rsi, gc_limit(%rip)
	jmp	6f
4:	shlq	$2, %rcx			/* and seldom is half */
	cmpq	%rdx, %rcx
	ja	5f
	cmpq	$GC_LOW, %rsi
	jbe	5f
	shrq	$1, %rsi
6:	movq	%rsi, gc_floor(%rip)
5:
	movl	gc_runs(%rip), %ecx
	andl	$8191, %ecx
	leaq	gc_took(%rip), %rdx
	movq	%rax, (%rdx,%rcx,8)
	incq	gc_runs(%rip)
	movl	$0, gc_busy(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	gc_collect, .-gc_collect

/* The program, rsi to rbp. What came from an image is a file that nobody wrote in: no address of the heap is there, and to look for one would bring all of it
 * to memory. The system says which pages were written (pagemap: 63 it is there, 62 it is in the swap, 61 it is still of the file), and those are looked at.
 * Where it does not say so, all of it is */
	.type	gc_program, @function
gc_program:
	movq	img_end(%rip), %rax
	movq	%rbp, %rdx			/* or the last whole page before the end */
	andq	$-4096, %rdx
	cmpq	%rdx, %rax
	cmovaq	%rdx, %rax
	cmpq	%rsi, %rax
	jbe	gc_range
	cmpl	$0, gc_nomap(%rip)
	jne	gc_range
	subq	$4096+56, %rsp			/* 0 what it says of 512 pages  4096 the file  4104 the next page  4112 the end  4120 which of the 512  4128 how many  4136 the end of its whole pages */
	movq	%rsi, 4104(%rsp)
	movq	%rbp, 4112(%rsp)
	movq	%rax, 4136(%rsp)
	leaq	c_pagemap(%rip), %rdi
	movl	$0x80000, %esi
	xorl	%edx, %edx
	movl	$2, %eax
	syscall
	movq	%rax, 4096(%rsp)
	testq	%rax, %rax
	js	8f
	movq	%rsp, %r10			/* does it say the truth of a page that is known: this one? */
	shrq	$12, %r10
	shlq	$3, %r10
	movl	$8, %edx
	call	gc_pages
	cmpq	$8, %rax
	jne	7f
	movq	(%rsp), %rax
	shrq	$61, %rax
	cmpl	$4, %eax
	jne	7f
1:	movq	4136(%rsp), %rdx
	movq	4104(%rsp), %r10
	subq	%r10, %rdx
	je	5f
	shrq	$12, %rdx
	cmpq	$512, %rdx
	jbe	2f
	movl	$512, %edx
2:	movq	%rdx, 4128(%rsp)
	shlq	$3, %rdx
	shrq	$12, %r10
	shlq	$3, %r10
	call	gc_pages
	movq	4128(%rsp), %rdx
	shlq	$3, %rdx
	cmpq	%rdx, %rax
	jne	7f
	movq	$0, 4120(%rsp)
3:	movq	4120(%rsp), %rcx
	movq	(%rsp,%rcx,8), %rax
	shrq	$61, %rax
	cmpl	$1, %eax
	jbe	4f				/* nobody read it either */
	cmpl	$5, %eax
	je	4f
	movq	4104(%rsp), %rsi
	leaq	4096(%rsi), %rbp
	call	gc_range
4:	addq	$4096, 4104(%rsp)
	incq	4120(%rsp)
	movq	4120(%rsp), %rcx
	cmpq	4128(%rsp), %rcx
	jb	3b
	jmp	1b
5:	call	9f
	movq	4104(%rsp), %rsi		/* and what is after it */
	movq	4112(%rsp), %rbp
	addq	$4096+56, %rsp
	jmp	gc_range
7:	call	9f
8:	movl	$1, gc_nomap(%rip)
	movq	4104(%rsp), %rsi
	movq	4112(%rsp), %rbp
	addq	$4096+56, %rsp
	jmp	gc_range
9:	movq	4096+8(%rsp), %rdi
	movl	$3, %eax
	syscall
	ret
	.size	gc_program, .-gc_program
gc_pages:					/* rdx bytes of it from r10 on */
	movq	4096+8(%rsp), %rdi
	leaq	8(%rsp), %rsi
	movl	$17, %eax
	syscall
	ret

/* From rsi to rbp, whole pages: those that are still as they are in a file go, and come back from it when somebody reads them. Nothing where the system does not
 * say which ones they are (gc_program) */
	.type	gc_files, @function
gc_files:
	cmpl	$0, gc_nomap(%rip)
	jne	9f
	cmpq	$0, img_end(%rip)		/* nobody asked yet whether it says the truth */
	je	9f
	cmpq	%rbp, %rsi
	jae	9f
	pushq	%rbx
	subq	$4096+40, %rsp			/* 0 what it says of 512 pages  4096 the file  4104 the next page  4112 how many */
	movq	%rsi, 4104(%rsp)
	leaq	c_pagemap(%rip), %rdi
	movl	$0x80000, %esi
	xorl	%edx, %edx
	movl	$2, %eax
	syscall
	movq	%rax, 4096(%rsp)
	testq	%rax, %rax
	js	8f
1:	movq	%rbp, %rdx
	movq	4104(%rsp), %r10
	subq	%r10, %rdx
	jbe	7f
	shrq	$12, %rdx
	movl	$512, %eax
	cmpq	%rax, %rdx
	cmovaq	%rax, %rdx
	movq	%rdx, 4112(%rsp)
	shlq	$3, %rdx
	shrq	$12, %r10
	shlq	$3, %r10
	call	gc_pages
	movq	4112(%rsp), %rdx
	shlq	$3, %rdx
	cmpq	%rdx, %rax
	jne	7f
	xorl	%ebx, %ebx
2:	movq	(%rsp,%rbx,8), %rax
	shrq	$61, %rax
	cmpl	$5, %eax
	jne	3f
	movq	4104(%rsp), %rdi
	movl	$4096, %esi
	movl	$4, %edx			/* MADV_DONTNEED */
	movl	$28, %eax
	syscall
3:	addq	$4096, 4104(%rsp)
	incq	%rbx
	cmpq	4112(%rsp), %rbx
	jb	2b
	jmp	1b
7:	movq	4096(%rsp), %rdi
	movl	$3, %eax
	syscall
8:	addq	$4096+40, %rsp
	popq	%rbx
9:	ret
	.size	gc_files, .-gc_files

/* mem_rest() > I: collects, and gives back to the system what nobody has: how many bytes. For a program that did a lot and now waits. What it needs next comes from
 * the system again, a page fault for each 4 KB, so it is not for one that goes on */
	.globl	h_mem_rest
	.type	h_mem_rest, @function
h_mem_rest:
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	xorl	%edi, %edi
	call	sp_need
	xorl	%r13d, %r13d
	cmpq	$0, gc_heap(%rip)
	je	9f
	movl	$1, gc_giving(%rip)
	call	gc_collect
	movl	$0, gc_giving(%rip)
	movq	$GC_LOW, gc_floor(%rip)
	movq	gc_live(%rip), %rax
	addq	$GC_LOW, %rax
	cmpq	gc_limit(%rip), %rax
	jae	1f
	movq	%rax, gc_limit(%rip)
1:	xorl	%ebx, %ebx
2:	movq	gc_cls(%rip), %rdx		/* the next blocks of nobody, r12 where they begin */
	cmpq	gc_top(%rip), %rbx
	jae	9f
	cmpb	$0, (%rdx,%rbx)
	je	3f
	incq	%rbx
	jmp	2b
3:	movq	%rbx, %r12
4:	incq	%rbx
	cmpq	gc_top(%rip), %rbx
	jae	5f
	cmpb	$0, (%rdx,%rbx)
	je	4b
5:	movq	%r12, %rdi
	shlq	$BLK, %rdi
	addq	gc_heap(%rip), %rdi
	movq	%rbx, %rsi
	subq	%r12, %rsi
	shlq	$BLK, %rsi
	addq	%rsi, %r13
	movl	$4, %edx			/* MADV_DONTNEED */
	movl	$28, %eax
	syscall
	jmp	2b
9:	call	sk_rest
	call	hp_rest
	movq	arena(%rip), %rsi		/* the program, its code, and us */
	movq	img_end(%rip), %rbp
	call	gc_files
	movl	$0x60000000, %esi
	movl	$0x62000000, %ebp
	call	gc_files
	movl	$0x400000, %esi
	movl	$0x400000+4095, %ebp
	addq	0x400000+64+40, %rbp		/* its first program header says how long it is */
	andq	$-4096, %rbp
	call	gc_files
	movq	%r13, %rdi
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	jmp	sp_int
	.size	h_mem_rest, .-h_mem_rest

	.type	gc_clock, @function
gc_clock:					/* → rax = monotonic ns */
	subq	$24, %rsp
	movl	$1, %edi
	movq	%rsp, %rsi
	movl	$228, %eax
	syscall
	imulq	$1000000000, (%rsp), %rax
	addq	8(%rsp), %rax
	addq	$24, %rsp
	ret
	.size	gc_clock, .-gc_clock

/* mark from every word of [rsi,rbp), then everything reachable */
	.type	gc_range, @function
gc_range:
	addq	$7, %rsi
	andq	$-8, %rsi
	jmp	.Lgr_far
	/* most words are not of the heap: eight at once, while none is. ymm5 is what makes the first address of it the least number, ymm6 the
	   first one after it so */
	.balign	16
1:	vmovdqu	(%rsi), %ymm0
	vmovdqu	32(%rsi), %ymm1
	vpaddq	%ymm5, %ymm0, %ymm0
	vpaddq	%ymm5, %ymm1, %ymm1
	vpcmpgtq %ymm0, %ymm6, %ymm0
	vpcmpgtq %ymm1, %ymm6, %ymm1
	vpor	%ymm1, %ymm0, %ymm0
	vptest	%ymm0, %ymm0
	jne	.Lgr_w
	addq	$64, %rsi
.Lgr_far:
	leaq	64(%rsi), %rax
	cmpq	%rbp, %rax
	ja	.Lgr_w
	cmpl	$1, avx2(%rip)
	je	1b
.Lgr_w:
	leaq	8(%rsi), %rax
	cmpq	%rbp, %rax
	ja	.Lgr_pop
	movq	(%rsi), %rax
	movq	%rax, %rdi
	addq	$8, %rsi
	subq	%r12, %rdi
	cmpq	%r13, %rdi
	jae	.Lgr_w
	movq	%rdi, %rbx
	shrq	$BLK, %rbx			/* block */
	movq	gc_cls(%rip), %rcx
	movzbl	(%rcx,%rbx), %ecx
	testl	%ecx, %ecx
	je	.Lgr_w
	cmpl	$LARGE, %ecx
	jae	.Lgr_large
	leaq	gc_sz(%rip), %r8
	movl	-4(%r8,%rcx,4), %r8d		/* cell size */
	movzwl	%di, %eax
	xorl	%edx, %edx
	divl	%r8d				/* eax = cell */
	leal	1(%rax), %ecx
	imull	%r8d, %ecx
	cmpl	$65536, %ecx
	ja	.Lgr_w				/* unused tail of the block */
	movq	%rbx, %rcx
	shlq	$8, %rcx
	addq	%r15, %rcx
	btsl	%eax, (%rcx)
	jc	.Lgr_w
	imull	%r8d, %eax
	shlq	$BLK, %rbx
	addq	%rbx, %rax
	addq	%r12, %rax
	movq	%rax, (%r14)
	movq	%r8, 8(%r14)
	addq	$16, %r14
	testl	$56, %esi
	jne	.Lgr_w
	jmp	.Lgr_far
.Lgr_large:
	movq	gc_len(%rip), %rdx
	jne	1f				/* flags: cmp LARGE */
	jmp	2f
1:	movl	(%rdx,%rbx,4), %eax
	subq	%rax, %rbx
2:	movq	%rbx, %rcx
	shlq	$8, %rcx
	btsl	$0, (%r15,%rcx)
	jc	.Lgr_w
	movl	(%rdx,%rbx,4), %eax
	testl	%eax, %eax			/* only numbers in it (gc_raw) */
	js	.Lgr_w
	shlq	$BLK, %rax
	shlq	$BLK, %rbx
	addq	%r12, %rbx
	movq	%rbx, (%r14)
	movq	%rax, 8(%r14)
	addq	$16, %r14
	jmp	.Lgr_w
.Lgr_pop:
	cmpq	gc_stk(%rip), %r14
	je	.Lgr_done
	subq	$16, %r14
	movq	(%r14), %rsi
	movq	8(%r14), %rbp
	addq	%rsi, %rbp
	cmpq	$256, 8(%r14)
	jae	.Lgr_far
	jmp	.Lgr_w
.Lgr_done:
	ret
	.size	gc_range, .-gc_range

	.type	gc_sweep, @function
gc_sweep:
	xorl	%ebx, %ebx			/* block */
	xorl	%ebp, %ebp			/* live bytes */
.Lgs_b:
	cmpq	gc_top(%rip), %rbx
	jae	.Lgs_done
	movq	gc_cls(%rip), %rcx
	movzbl	(%rcx,%rbx), %eax
	testl	%eax, %eax
	je	.Lgs_next
	movq	%rbx, %r14
	shlq	$8, %r14
	addq	%r15, %r14			/* mark bits of the block */
	cmpl	$LARGE, %eax
	je	.Lgs_large
	/* small: no mark at all → whole block free */
	leaq	gc_sz(%rip), %rcx
	movl	-4(%rcx,%rax,4), %r8d
	leal	-1(%rax), %r9d			/* class */
	xorl	%ecx, %ecx
1:	cmpq	$0, (%r14,%rcx,8)
	jne	.Lgs_cells
	incl	%ecx
	cmpl	$32, %ecx
	jb	1b
	movl	$1, %esi
	call	gc_release
	jmp	.Lgs_next
/* for mem_rest: the pages of the block where no cell is live go back to the system. No cell of it is linked, as a link would need its page: they are when the next
 * collection comes. r11 the pages that stay, a bit for each one */
.Lgs_give:
	xorl	%edi, %edi			/* where the cell is in the block */
	xorl	%edx, %edx
	xorl	%r11d, %r11d
	movq	%rbx, %r10
	shlq	$BLK, %r10
	addq	%r12, %r10
	leaq	gc_was(%rip), %rcx
	movq	(%rcx,%r9,8), %rsi
1:	leaq	(%rdi,%r8), %rax
	cmpq	$65536, %rax
	ja	5f
	leaq	(%r10,%rdi), %rcx
	cmpq	%rsi, %rcx
	jne	2f
	leaq	gc_tail(%rip), %rax
	movq	%rsi, (%rax,%r9,8)
	jmp	5f
2:	btl	%edx, (%r14)
	jnc	4f
	addq	%r8, %rbp
	movl	%edi, %ecx
	shrl	$12, %ecx
3:	btsl	%ecx, %r11d
	incl	%ecx
	movl	%ecx, %r13d
	shll	$12, %r13d
	cmpl	%eax, %r13d
	jb	3b
4:	incl	%edx
	movq	%rax, %rdi
	jmp	1b
5:	xorl	%r13d, %r13d
6:	btl	%r13d, %r11d
	jc	7f
	movl	%r13d, %edi
	shlq	$12, %rdi
	addq	%r10, %rdi
	movl	$4096, %esi
	movl	$4, %edx			/* MADV_DONTNEED */
	movl	$28, %eax
	pushq	%r11
	pushq	%r11
	syscall
	popq	%r11
	popq	%r11
7:	incl	%r13d
	cmpl	$16, %r13d
	jb	6b
	jmp	.Lgs_next
.Lgs_cells:
	cmpl	$0, gc_giving(%rip)
	jne	.Lgs_give
	movq	%rbx, %rdi
	shlq	$BLK, %rdi
	addq	%r12, %rdi			/* cell */
	leaq	65536(%rdi), %r10
	xorl	%edx, %edx			/* index */
	leaq	gc_free(%rip), %r11
	movq	(%r11,%r9,8), %rsi
	leaq	gc_was(%rip), %rcx
	movq	(%rcx,%r9,8), %rcx
	movq	%rcx, gc_first(%rip)
2:	leaq	(%rdi,%r8), %rax
	cmpq	%r10, %rax
	ja	4f
	cmpq	gc_first(%rip), %rdi		/* from here on nobody wrote: they stay so, and are linked when they are needed */
	je	8f
	btl	%edx, (%r14)
	jc	3f
	cmpl	$0, gc_stress(%rip)
	je	5f
	pushq	%rdi
	pushq	%rax
	movl	%r8d, %ecx
	movb	$0xDB, %al
	rep stosb
	popq	%rax
	popq	%rdi
5:	testq	%rsi, %rsi
	jne	6f
	movq	$-1, (%rdi)			/* end of list */
	jmp	7f
6:	notq	%rsi
	movq	%rsi, (%rdi)
7:	movq	%rdi, %rsi
	subq	%r8, %rbp
3:	addq	%r8, %rbp
	incl	%edx
	movq	%rax, %rdi
	jmp	2b
8:	leaq	gc_tail(%rip), %rax
	movq	%rdi, (%rax,%r9,8)
4:	movq	%rsi, (%r11,%r9,8)
	jmp	.Lgs_next
.Lgs_large:
	movq	gc_len(%rip), %rcx
	movl	(%rcx,%rbx,4), %esi
	andl	$0x7fffffff, %esi
	btl	$0, (%r14)
	jc	8f
	movq	%rsi, %r9
	call	gc_release
	leaq	(%rbx,%r9), %rbx
	jmp	.Lgs_b
8:	addq	%rsi, %rbx
	shlq	$BLK, %rsi
	addq	%rsi, %rbp
	jmp	.Lgs_b
.Lgs_next:
	incq	%rbx
	jmp	.Lgs_b
.Lgs_done:
	movq	gc_used(%rip), %rax
	addq	%rax, gc_total(%rip)
	movq	$0, gc_used(%rip)
	movq	$0, gc_rover(%rip)
	movq	%rbp, gc_live(%rip)
	leaq	(,%rbp,4), %rcx			/* while there is little and it grows, not so often: up to 64 MiB */
	movq	$64<<20, %rax
	cmpq	%rax, %rcx
	cmovaq	%rax, %rcx
	cmpq	%rcx, %rbp
	cmovbq	%rcx, %rbp
	movq	gc_floor(%rip), %rax
	cmpq	%rax, %rbp
	cmovb	%rax, %rbp
	movq	%rbp, gc_limit(%rip)
	ret
	.size	gc_sweep, .-gc_sweep

/* rbx=block rsi=count: free for any class. Runs of 4 MiB or more go back to the system;
 * returning every block cost more in page faults than the collection. Keeps r8-r10. */
	.type	gc_release, @function
gc_release:
	movq	gc_cls(%rip), %rdi
	addq	%rbx, %rdi
	movq	%rsi, %rcx
	xorl	%eax, %eax
	rep stosb
	cmpq	$64, %rsi
	jb	1f
	movq	%rbx, %rdi
	shlq	$BLK, %rdi
	addq	%r12, %rdi
	shlq	$BLK, %rsi
	movl	$4, %edx			/* MADV_DONTNEED */
	movl	$28, %eax
	syscall
1:	ret
	.size	gc_release, .-gc_release

	.section	.rodata
	.align	4
gc_sz:	.long	32,48,64,96,128,192,256,384,512,768,1024,1536,2048,3072,4096,6144,8192,12288,16384,24576,32768
	/* the class of a size, in units of 16 bytes: the first of gc_sz where it fits */
gc_map16:
	.fill	3, 1, 0
	.fill	1, 1, 1
	.fill	1, 1, 2
	.fill	2, 1, 3
	.fill	2, 1, 4
	.fill	4, 1, 5
	.fill	4, 1, 6
	.fill	8, 1, 7
	.fill	8, 1, 8
	.fill	16, 1, 9
	.fill	16, 1, 10
	.fill	32, 1, 11
	.fill	32, 1, 12
	.fill	64, 1, 13
	.fill	64, 1, 14
	.fill	128, 1, 15
	.fill	128, 1, 16
	.fill	256, 1, 17
	.fill	256, 1, 18
	.fill	512, 1, 19
	.fill	512, 1, 20
c_pagemap: .string "/proc/self/pagemap"
c_stress: .string "LYN_GC_STRESS"
c_all:	.string	"all"
c_memlim: .string "LYN_MEM_LIMIT"
c_oom:	.string	"E508: out of memory"
	.bss
	.align	8
	.globl	gc_on, gc_base, gc_live, gc_runs, gc_used, gc_total, gc_ns, gc_busy
gc_total: .skip	8				/* bytes before the last collection */
gc_ns:	.skip	8				/* time spent collecting */
	.globl	gc_heap, gc_top
gc_heap: .skip	8
gc_cls:	.skip	8
gc_len:	.skip	8
gc_bits: .skip	8
gc_stk:	.skip	8
gc_top:	.skip	8				/* blocks ever used */
gc_rover: .skip	8
gc_used: .skip	8				/* bytes since the last collection */
gc_limit: .skip	8
gc_floor: .skip	8				/* the least of it: GC_LOW to GC_MIN */
gc_end:	.skip	8				/* when the last collection ended */
gc_live: .skip	8
gc_runs: .skip	8
gc_t0:	.skip	8
	.globl	gc_took
gc_took: .skip	8*8192
gc_new:	.skip	8				/* 1 when gc_run gave blocks for the first time */
gc_maxblk: .skip	8				/* blocks that LYN_MEM_LIMIT allows, 0 = all */
gc_brk0: .skip	8
gc_base: .skip	8				/* end of the C stack to scan */
gc_free: .skip	168
gc_tail: .skip	168				/* cells of the newest block of each class that are not linked yet */
gc_was:	.skip	168				/* the same, when the collection began */
gc_first: .skip	8
gc_giving: .skip 8				/* 1 it is for mem_rest */
gc_on:	.skip	4
gc_nomap: .skip	4				/* 1 the system does not say which pages were written */
gc_busy: .skip	4
gc_stress: .skip 4
gc_count: .skip	4
gc_paced: .skip	4				/* 1: LYN_GC_STRESS=1 */
gc_gap:	.skip	4				/* allocations between two of its collections */
gc_seed: .skip	4
	.align	8
gc_work: .skip	8				/* what the program ran outside of them */
gc_last: .skip	8				/* when the last one ended */
gc_spent: .skip	8				/* what all of them took */
