/* gc.S — memory of the evaluator (#546).
 *
 * Program text (AST, names) lives in the bump arena of fe.S and is never freed. After
 * load, aalloc comes here: a mark-sweep collector over size-class cells. It is
 * conservative: any aligned word in the roots or in a live cell that points into a
 * cell keeps it, so the evaluator and the kits need no annotations.
 * Roots: registers, C stack, .data/.bss, the malloc heap, the arena, the env stack.
 *
 * LYN_GC_STRESS=N collects every N allocations and fills freed cells with 0xDB.
 */
	.section	.note.GNU-stack,"",@progbits
	.set	BLK, 16				/* 64 KiB blocks */
	.set	NBLK, 131072			/* 8 GiB */
	.set	LARGE, 254
	.set	GC_BIG, 32<<20
	.set	CONT, 255
	.set	GC_MIN, 4194304		/* collect at least every 4 MiB: it fits in the cache, and less is as slow as more */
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
	movq	%rax, %rdi
	call	atoi@PLT
	movl	%eax, gc_stress(%rip)
	movl	%eax, gc_count(%rip)
1:	addq	$8, %rsp
	ret
	.size	gc_boot, .-gc_boot
	.section	.init_array,"aw"
	.align	8
	.quad	gc_boot
	.text

/* LYN_SHADOW=1 (#998): when the program is loaded and checked and is about to run, the kernel takes a filter that
 * says no to each system call that acts on the world: open for writing, create, erase, rename, a new process, a
 * socket, a signal to another process, and the rest of sh_filter. Reading and printing stay. A filter cannot be
 * taken back, and the processes it would make cannot be made. When the kernel does not take it, nothing runs */
	.globl	gc_shadow
	.type	gc_shadow, @function
gc_shadow:
	subq	$8, %rsp
	leaq	c_shadow(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	1f
	cmpb	$0, (%rax)
	je	1f
	movl	$38, %edi			/* PR_SET_NO_NEW_PRIVS */
	movl	$1, %esi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	call	prctl@PLT
	testl	%eax, %eax
	jne	2f
	movl	$22, %edi			/* PR_SET_SECCOMP, SECCOMP_MODE_FILTER */
	movl	$2, %esi
	leaq	sh_prog(%rip), %rdx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	call	prctl@PLT
	testl	%eax, %eax
	jne	2f
1:	addq	$8, %rsp
	ret
2:	movq	stderr(%rip), %rcx
	movl	$c_shadow_no_len, %edx
	movl	$1, %esi
	leaq	c_shadow_no(%rip), %rdi
	call	fwrite@PLT
	movl	$125, %edi
	call	_exit@PLT
	.size	gc_shadow, .-gc_shadow

	.section	.rodata
	.align	8
sh_prog:
	.short	104
	.skip	6
	.quad	sh_filter
sh_filter:
	/* seccomp_data.arch: only x86-64 calls; int 0x80 and x32 say no */
	.short	0x20
	.byte	0, 0
	.long	0x4
	.short	0x15
	.byte	0, 100
	.long	0xc000003e
	/* seccomp_data.nr */
	.short	0x20
	.byte	0, 0
	.long	0x0
	.short	0x35
	.byte	98, 0
	.long	0x40000000
	/* open, openat: only to read */
	.short	0x15
	.byte	84, 0
	.long	0x2
	.short	0x15
	.byte	86, 0
	.long	0x101
	/* clone: only a thread of this process */
	.short	0x15
	.byte	88, 0
	.long	0x38
	/* ioctl: not TIOCSTI */
	.short	0x15
	.byte	91, 0
	.long	0x10
	/* clone3, openat2: glibc goes back to clone and openat, which are looked at */
	.short	0x15
	.byte	94, 0
	.long	0x1b3
	.short	0x15
	.byte	93, 0
	.long	0x1b5
	/* new processes, sockets, signals to others, ptrace, and what writes, erases, renames or changes files */
	.short	0x15
	.byte	91, 0
	.long	0x39
	.short	0x15
	.byte	90, 0
	.long	0x3a
	.short	0x15
	.byte	89, 0
	.long	0x3b
	.short	0x15
	.byte	88, 0
	.long	0x142
	.short	0x15
	.byte	87, 0
	.long	0x29
	.short	0x15
	.byte	86, 0
	.long	0x35
	.short	0x15
	.byte	85, 0
	.long	0x3e
	.short	0x15
	.byte	84, 0
	.long	0xc8
	.short	0x15
	.byte	83, 0
	.long	0x1a8
	.short	0x15
	.byte	82, 0
	.long	0x65
	.short	0x15
	.byte	81, 0
	.long	0x136
	.short	0x15
	.byte	80, 0
	.long	0x137
	.short	0x15
	.byte	79, 0
	.long	0x55
	.short	0x15
	.byte	78, 0
	.long	0x57
	.short	0x15
	.byte	77, 0
	.long	0x107
	.short	0x15
	.byte	76, 0
	.long	0x52
	.short	0x15
	.byte	75, 0
	.long	0x108
	.short	0x15
	.byte	74, 0
	.long	0x13c
	.short	0x15
	.byte	73, 0
	.long	0x53
	.short	0x15
	.byte	72, 0
	.long	0x102
	.short	0x15
	.byte	71, 0
	.long	0x54
	.short	0x15
	.byte	70, 0
	.long	0x4c
	.short	0x15
	.byte	69, 0
	.long	0x4d
	.short	0x15
	.byte	68, 0
	.long	0x56
	.short	0x15
	.byte	67, 0
	.long	0x109
	.short	0x15
	.byte	66, 0
	.long	0x58
	.short	0x15
	.byte	65, 0
	.long	0x10a
	.short	0x15
	.byte	64, 0
	.long	0x5a
	.short	0x15
	.byte	63, 0
	.long	0x5b
	.short	0x15
	.byte	62, 0
	.long	0x10c
	.short	0x15
	.byte	61, 0
	.long	0x1c4
	.short	0x15
	.byte	60, 0
	.long	0x5c
	.short	0x15
	.byte	59, 0
	.long	0x5d
	.short	0x15
	.byte	58, 0
	.long	0x5e
	.short	0x15
	.byte	57, 0
	.long	0x104
	.short	0x15
	.byte	56, 0
	.long	0x84
	.short	0x15
	.byte	55, 0
	.long	0xeb
	.short	0x15
	.byte	54, 0
	.long	0x118
	.short	0x15
	.byte	53, 0
	.long	0x105
	.short	0x15
	.byte	52, 0
	.long	0x85
	.short	0x15
	.byte	51, 0
	.long	0x103
	.short	0x15
	.byte	50, 0
	.long	0xbc
	.short	0x15
	.byte	49, 0
	.long	0xbd
	.short	0x15
	.byte	48, 0
	.long	0xbe
	.short	0x15
	.byte	47, 0
	.long	0xc5
	.short	0x15
	.byte	46, 0
	.long	0xc6
	.short	0x15
	.byte	45, 0
	.long	0xc7
	.short	0x15
	.byte	44, 0
	.long	0x11d
	.short	0x15
	.byte	43, 0
	.long	0x146
	.short	0x15
	.byte	42, 0
	.long	0x1a9
	.short	0x15
	.byte	41, 0
	.long	0x1aa
	.short	0x15
	.byte	40, 0
	.long	0x1ab
	.short	0x15
	.byte	39, 0
	.long	0x141
	.short	0x15
	.byte	38, 0
	.long	0xa5
	.short	0x15
	.byte	37, 0
	.long	0xa6
	.short	0x15
	.byte	36, 0
	.long	0x9b
	.short	0x15
	.byte	35, 0
	.long	0xa1
	.short	0x15
	.byte	34, 0
	.long	0xa9
	.short	0x15
	.byte	33, 0
	.long	0xa7
	.short	0x15
	.byte	32, 0
	.long	0xa8
	.short	0x15
	.byte	31, 0
	.long	0xaa
	.short	0x15
	.byte	30, 0
	.long	0xab
	.short	0x15
	.byte	29, 0
	.long	0xaf
	.short	0x15
	.byte	28, 0
	.long	0x139
	.short	0x15
	.byte	27, 0
	.long	0xb0
	.short	0x15
	.byte	26, 0
	.long	0xf6
	.short	0x15
	.byte	25, 0
	.long	0x140
	.short	0x15
	.byte	24, 0
	.long	0xa3
	.short	0x15
	.byte	23, 0
	.long	0xb3
	.short	0x15
	.byte	22, 0
	.long	0x12f
	.short	0x15
	.byte	21, 0
	.long	0x130
	.short	0x15
	.byte	20, 0
	.long	0xf0
	.short	0x15
	.byte	19, 0
	.long	0x1d
	.short	0x15
	.byte	18, 0
	.long	0x1e
	.short	0x15
	.byte	17, 0
	.long	0x1f
	.short	0x15
	.byte	16, 0
	.long	0x40
	.short	0x15
	.byte	15, 0
	.long	0x44
	.short	0x15
	.byte	14, 0
	.long	0x45
	/* SECCOMP_RET_ALLOW */
	.short	0x6
	.byte	0, 0
	.long	0x7fff0000
	/* args[1] & (O_WRONLY|O_RDWR|O_CREAT|O_TRUNC|O_APPEND) */
	.short	0x20
	.byte	0, 0
	.long	0x18
	.short	0x45
	.byte	11, 0
	.long	0x643
	.short	0x6
	.byte	0, 0
	.long	0x7fff0000
	/* args[2] */
	.short	0x20
	.byte	0, 0
	.long	0x20
	.short	0x45
	.byte	8, 0
	.long	0x643
	.short	0x6
	.byte	0, 0
	.long	0x7fff0000
	/* args[0] & CLONE_THREAD */
	.short	0x20
	.byte	0, 0
	.long	0x10
	.short	0x45
	.byte	1, 0
	.long	0x10000
	.short	0x6
	.byte	0, 0
	.long	0x50001
	.short	0x6
	.byte	0, 0
	.long	0x7fff0000
	/* args[1] == TIOCSTI */
	.short	0x20
	.byte	0, 0
	.long	0x18
	.short	0x15
	.byte	1, 0
	.long	0x5412
	.short	0x6
	.byte	0, 0
	.long	0x7fff0000
	/* SECCOMP_RET_ERRNO | EPERM */
	.short	0x6
	.byte	0, 0
	.long	0x50001
	/* ENOSYS */
	.short	0x6
	.byte	0, 0
	.long	0x50026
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
	movq	$GC_MIN, gc_limit(%rip)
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
	movl	gc_stress(%rip), %eax
	movl	%eax, gc_count(%rip)
.Lga_collect:
	call	gc_collect
	jmp	.Lga_get
	.size	gc_alloc, .-gc_alloc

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
	movq	%rcx, gc_top(%rip)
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
	leaq	(%rdx,%r15,4), %rdx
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
	subq	%rax, gc_ns(%rip)
	leaq	gc_free(%rip), %rdi
	movl	$21, %ecx
	xorl	%eax, %eax
	rep stosq
	leaq	gc_tail(%rip), %rdi		/* the sweep looks at every cell, linked or not */
	movl	$21, %ecx
	rep stosq
	movq	gc_bits(%rip), %rdi
	movq	gc_top(%rip), %rcx
	shlq	$5, %rcx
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
	leaq	__data_start(%rip), %rsi
	leaq	no_roots(%rip), %rbp
	call	gc_range
	xorl	%edi, %edi
	movl	$12, %eax			/* brk(0) */
	syscall
	movq	%rax, %rbp
	movq	gc_brk0(%rip), %rsi
	call	gc_range
	movq	arena(%rip), %rsi
	movq	arena_n(%rip), %rbp
	addq	%rsi, %rbp
	call	gc_range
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
	incq	gc_runs(%rip)
	call	gc_clock
	addq	%rax, gc_ns(%rip)
	movl	$0, gc_busy(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	gc_collect, .-gc_collect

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
.Lgs_cells:
	movq	%rbx, %rdi
	shlq	$BLK, %rdi
	addq	%r12, %rdi			/* cell */
	leaq	65536(%rdi), %r10
	xorl	%edx, %edx			/* index */
	leaq	gc_free(%rip), %r11
	movq	(%r11,%r9,8), %rsi
2:	leaq	(%rdi,%r8), %rax
	cmpq	%r10, %rax
	ja	4f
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
	movq	$GC_MIN, %rax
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
c_stress: .string "LYN_GC_STRESS"
c_shadow: .string "LYN_SHADOW"
c_shadow_no: .string "lyn: LYN_SHADOW: the kernel did not take the filter, so nothing runs\n"
	.set	c_shadow_no_len, .-c_shadow_no-1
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
gc_live: .skip	8
gc_runs: .skip	8
gc_new:	.skip	8				/* 1 when gc_run gave blocks for the first time */
gc_brk0: .skip	8
gc_base: .skip	8				/* end of the C stack to scan */
gc_free: .skip	168
gc_tail: .skip	168				/* cells of the newest block of each class that are not linked yet */
gc_on:	.skip	4
gc_busy: .skip	4
gc_stress: .skip 4
gc_count: .skip	4
