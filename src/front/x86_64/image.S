/* A command starts as it was after it was read, not from its text: <binary>.images/NAME holds that, one file for each.
 *   lyn --images            makes them all; scripts/build.sh does it
 *   image_load(path)        in the place of load_pipeline for a command: from its image, or from its text when there is none or
 *                           when the binary or one of the files that it was made from has changed
 * What the program is lives in two places: the arena, that is at the same address in every process that uses an image, and the
 * variables of this binary, whose addresses never change (it is not position independent). An image is the arena as it is, and
 * the variables that reading changed. Nothing in it may point anywhere else: that is looked at when it is made, and then there
 * is no image rather than a wrong one.
 *
 * File: 0 mark (8)  8 bytes of the arena  16 where they start in the file  24 variables  32 size and date of the binary (16)
 *       48 files  56 path of the command (1024), then the files (path 1008, size, date), then the variables (address, value)
 */
	.set	AT, 0x100000000000		/* where the arena goes */
	.set	SPACE, 8589934592
	.set	FILES, 10
	.set	PATCH, 65536			/* most bytes of variables */
	.set	HEAD, 1088+FILES*1024
	.section .note.GNU-stack,"",@progbits
	.bss
	.balign	64
	.globl	img_at
img_at:	.skip	8				/* AT when the arena is there, or has to go there */
img_on:	.skip	8				/* one is being made: all memory comes from the arena */
img_brk: .skip	8
img_old: .skip	8
img_new: .skip	8
img_exe: .skip	4200
img_name: .skip	4400
img_b:	.skip	HEAD+PATCH
	.text

/* ---- memory of who reads programs: as in C, but from the arena while an image is made. What came from an arena is never given back */

	.globl	fe_malloc, fe_calloc, fe_realloc, fe_free, fe_strdup
fe_malloc:
	cmpq	$0, img_on(%rip)
	je	malloc@PLT
1:	pushq	%rbx
	movq	%rdi, %rbx
	addq	$48, %rdi
	call	aalloc
	leaq	31(%rax), %rax
	andq	$-16, %rax
	movq	%rbx, -8(%rax)
	popq	%rbx
	ret
fe_calloc:
	cmpq	$0, img_on(%rip)
	je	calloc@PLT
	imulq	%rsi, %rdi			/* a new arena is all zeros */
	jmp	1b
fe_strdup:
	cmpq	$0, img_on(%rip)
	je	strdup@PLT
	pushq	%rbx
	movq	%rdi, %rbx
	call	strlen@PLT
	leaq	1(%rax), %rdi
	call	fe_malloc
	movq	%rax, %rdi
	movq	%rbx, %rsi
	popq	%rbx
	jmp	strcpy@PLT
fe_realloc:
	testq	%rdi, %rdi
	je	3f
	movabsq	$AT, %rax
	movq	%rdi, %rcx
	subq	%rax, %rcx
	movabsq	$SPACE, %rax
	cmpq	%rax, %rcx
	jae	realloc@PLT
	cmpq	-8(%rdi), %rsi
	ja	2f
	movq	%rdi, %rax
	ret
2:	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %rdi
	call	fe_malloc
	movq	%rax, %r12
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	-8(%rbx), %rdx
	call	memcpy@PLT
	movq	%r12, %rax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
3:	movq	%rsi, %rdi
	jmp	fe_malloc
fe_free:
	movabsq	$AT, %rax
	movq	%rdi, %rcx
	subq	%rax, %rcx
	movabsq	$SPACE, %rax
	cmpq	%rax, %rcx
	jae	free@PLT
	ret

/* ---- which image ---------------------------------------------------------------------------------------------- */

/* rdi a path > eax 0, rdx its size, rcx its date in ns; eax -1 without it. 24 st_mode 48 size 88 mtime */
	.type	img_stat, @function
img_stat:
	subq	$152, %rsp
	movq	%rsp, %rsi
	call	stat@PLT
	movq	48(%rsp), %rdx
	imulq	$1000000000, 88(%rsp), %rcx
	addq	96(%rsp), %rcx
	addq	$152, %rsp
	ret

/* the name of the image of cmd_path in img_name, and size and date of the binary in rdx rcx. eax 0, or -1 */
	.type	img_find, @function
img_find:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	leaq	im_self(%rip), %rdi
	leaq	img_exe(%rip), %rsi
	movl	$4095, %edx
	call	readlink@PLT
	testq	%rax, %rax
	jle	9f
	leaq	img_exe(%rip), %rbx
	movb	$0, (%rbx,%rax)
	movq	cmd_path(%rip), %rdi
	movl	$'/', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	9f
	leaq	1(%rax), %r8
	leaq	img_name(%rip), %rdi
	movl	$4390, %esi
	leaq	im_fmt(%rip), %rdx
	movq	%rbx, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rbx, %rdi
	call	img_stat
	jmp	10f
9:	movl	$-1, %eax
10:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* > eax 1 when the program is there, from its image */
	.type	img_take, @function
img_take:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	call	img_find
	testl	%eax, %eax
	jne	.Lit_no
	movq	%rdx, %r13
	movq	%rcx, %r14
	leaq	img_name(%rip), %rdi
	movl	$0x80000, %esi
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	js	.Lit_no
	leaq	img_b(%rip), %rbx
	movl	%ebp, %edi
	movq	%rbx, %rsi
	movl	$HEAD+PATCH, %edx
	call	read@PLT
	cmpq	$HEAD, %rax
	jl	.Lit_shut
	movq	im_mark(%rip), %rax
	cmpq	%rax, (%rbx)
	jne	.Lit_shut
	cmpq	%r13, 32(%rbx)
	jne	.Lit_shut
	cmpq	%r14, 40(%rbx)
	jne	.Lit_shut
	leaq	56(%rbx), %rdi
	movq	cmd_path(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lit_shut
	/* the files that it was made from */
	leaq	1088(%rbx), %r13
	movq	48(%rbx), %r14
	cmpq	$FILES, %r14
	ja	.Lit_shut
1:	testq	%r14, %r14
	je	2f
	movq	%r13, %rdi
	call	img_stat
	testl	%eax, %eax
	jne	.Lit_shut
	cmpq	%rdx, 1008(%r13)
	jne	.Lit_shut
	cmpq	%rcx, 1016(%r13)
	jne	.Lit_shut
	addq	$1024, %r13
	decq	%r14
	jmp	1b
2:	/* the arena: these pages, and room after them */
	movabsq	$AT, %rdi
	movabsq	$SPACE, %rsi
	movl	$3, %edx
	movl	$0x104022, %ecx			/* never over something that is there */
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	movabsq	$AT, %rcx
	cmpq	%rcx, %rax
	jne	.Lit_shut
	movq	%rax, %rdi
	movq	8(%rbx), %rsi
	movl	$3, %edx
	movl	$0x12, %ecx
	movl	%ebp, %r8d
	movq	16(%rbx), %r9
	call	mmap@PLT
	movabsq	$AT, %rcx
	cmpq	%rcx, %rax
	jne	.Lit_shut			/* the arena stays empty: load_pipeline makes another one */
	leaq	HEAD(%rbx), %rsi		/* the variables */
	movq	24(%rbx), %rcx
3:	testq	%rcx, %rcx
	je	4f
	movq	(%rsi), %rdi
	movq	8(%rsi), %rdx
	movq	%rdx, (%rdi)
	addq	$16, %rsi
	decq	%rcx
	jmp	3b
4:	movl	%ebp, %edi
	call	close@PLT
	movabsq	$AT, %rax
	movq	%rax, img_at(%rip)
	movl	$1, %eax
	jmp	.Lit_ret
.Lit_shut:
	movl	%ebp, %edi
	call	close@PLT
.Lit_no:
	xorl	%eax, %eax
.Lit_ret:
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

	.globl	image_load
	.type	image_load, @function
image_load:
	cmpq	$0, cmd_path(%rip)
	je	load_pipeline
	pushq	%rdi
	call	img_take
	popq	%rdi
	testl	%eax, %eax
	je	load_pipeline
	ret

/* ---- making one ------------------------------------------------------------------------------------------------- */

/* rax a value: goes to \out when it points to what another process would not have: our heap, our stack, the libraries.
 * The unused half of a pair of small numbers may look like that too: then there is nothing at that place. rcx is lost */
	.macro	STRAY out
	cmpq	img_brk(%rip), %rax
	jb	81f
	cmpq	%r15, %rax
	jb	\out
81:	movq	%rax, %rcx
	shrq	$40, %rcx
	subq	$0x7e, %rcx
	cmpq	$1, %rcx
	ja	82f
	call	img_there
	testl	%ecx, %ecx
	jne	\out
82:
	.endm
	.type	img_there, @function
img_there:				/* > ecx 1 when there is something at rax. Only rcx is lost */
	pushq	%rax
	pushq	%rdx
	pushq	%rsi
	pushq	%rdi
	pushq	%r11
	movq	%rax, %rdi
	andq	$-4096, %rdi
	movl	$4096, %esi
	movl	$1, %edx
	movl	$26, %eax			/* msync */
	syscall
	xorl	%ecx, %ecx
	testq	%rax, %rax
	sete	%cl
	popq	%r11
	popq	%rdi
	popq	%rsi
	popq	%rdx
	popq	%rax
	ret

/* > rax where our heap starts, as the system says it */
	.type	img_heap, @function
img_heap:
	pushq	%rbx
	pushq	%r12
	subq	$520, %rsp
	movl	$64, %edi
	call	malloc@PLT			/* there is one now */
	leaq	im_maps(%rip), %rdi
	leaq	im_r(%rip), %rsi
	call	fopen@PLT
	movq	%rax, %rbx
	xorl	%r12d, %r12d
	testq	%rax, %rax
	je	2f
1:	movq	%rsp, %rdi
	movl	$512, %esi
	movq	%rbx, %rdx
	call	fgets@PLT
	testq	%rax, %rax
	je	2f
	movq	%rsp, %rdi
	leaq	im_heap(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	1b
	movq	%rsp, %rdi
	xorl	%esi, %esi
	movl	$16, %edx
	call	strtoull@PLT
	movq	%rax, %r12
2:	movq	%rbx, %rdi
	call	fclose@PLT
	movq	%r12, %rax
	addq	$520, %rsp
	popq	%r12
	popq	%rbx
	ret

/* the image of cmd_path. eax 0, or which step it was. r15 the end of our heap */
	.globl	image_make
	.type	image_make, @function
image_make:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	call	img_heap
	movq	%rax, img_brk(%rip)
	/* the variables as they are now */
	movq	$_end, %r12
	subq	$__data_start, %r12
	movq	%r12, %rdi
	call	malloc@PLT
	movq	%rax, img_old(%rip)
	movq	%rax, %rdi
	movq	$__data_start, %rsi
	movq	%r12, %rdx
	call	memcpy@PLT
	movabsq	$AT, %rax
	movq	%rax, img_at(%rip)
	movq	$1, img_on(%rip)
	movq	cmd_path(%rip), %rdi
	call	load_pipeline
	movq	$0, img_on(%rip)
	/* what the tokens were is not needed any more, and it is most of it: it stays in the file, nobody reads it */
	movl	$1, %ebp
	movabsq	$AT, %rax
	cmpq	%rax, arena(%rip)
	jne	.Lim_bad
	xorl	%edi, %edi
	call	sbrk@PLT
	movq	%rax, %r15
	movl	$2, %ebp
	movabsq	$AT, %rbx
	movq	arena_n(%rip), %r12
	addq	$7, %r12
	andq	$-8, %r12
	addq	%rbx, %r12
1:	movq	(%rbx), %rax
	STRAY	.Lim_far
	addq	$8, %rbx
	cmpq	%r12, %rbx
	jb	1b
	/* head */
	movl	$3, %ebp
	leaq	img_b(%rip), %rbx
	call	img_find
	testl	%eax, %eax
	jne	.Lim_bad
	movq	%rdx, 32(%rbx)
	movq	%rcx, 40(%rbx)
	movq	im_mark(%rip), %rax
	movq	%rax, (%rbx)
	movq	arena_n(%rip), %rax
	addq	$4095, %rax
	andq	$-4096, %rax
	movq	%rax, 8(%rbx)
	leaq	56(%rbx), %rdi
	movq	cmd_path(%rip), %rsi
	movl	$1023, %edx
	call	strncpy@PLT
	movslq	nloaded(%rip), %rax
	movq	%rax, 48(%rbx)
	cmpq	$FILES, %rax
	ja	.Lim_bad
	xorl	%r12d, %r12d
	leaq	1088(%rbx), %r13
2:	cmpq	48(%rbx), %r12
	jae	3f
	movq	loaded(%rip), %rax
	movq	(%rax,%r12,8), %r14
	movq	%r14, %rdi
	call	strlen@PLT
	cmpq	$1000, %rax
	ja	.Lim_bad
	movq	%r13, %rdi
	movq	%r14, %rsi
	call	strcpy@PLT
	movq	%r14, %rdi
	call	img_stat
	testl	%eax, %eax
	jne	.Lim_bad
	movq	%rdx, 1008(%r13)
	movq	%rcx, 1016(%r13)
	addq	$1024, %r13
	incq	%r12
	jmp	2b
3:	/* the variables that are not as they were, except those of this file and of prune.S */
	movl	$4, %ebp
	movq	$_end, %rdi
	subq	$__data_start, %rdi
	addq	%rdi, %rdi
	call	malloc@PLT
	movq	%rax, img_new(%rip)
	movq	%rax, %r13
	xorl	%edi, %edi
	call	sbrk@PLT
	movq	%rax, %r15
	movq	$__data_start, %r12
	movq	img_old(%rip), %r14
	xorl	%edx, %edx
4:	leaq	8(%r12), %rax
	cmpq	$_end, %rax
	ja	6f
	movq	(%r12), %rax
	cmpq	(%r14), %rax
	je	5f
	movq	%r12, %rcx
	subq	$img_at, %rcx
	cmpq	$img_b+HEAD-img_at, %rcx
	jb	5f
	cmpq	$cmd_path, %r12
	jb	41f
	cmpq	$pr_ends, %r12
	jb	5f
41:
	movq	%r12, %rbx
	STRAY	.Lim_far
	leaq	img_b(%rip), %rbx
	movq	%r12, (%r13)
	movq	%rax, 8(%r13)
	addq	$16, %r13
	incq	%rdx
5:	addq	$8, %r12
	addq	$8, %r14
	jmp	4b
6:	movq	%rdx, 24(%rbx)
	shlq	$4, %rdx
	cmpq	$PATCH, %rdx
	ja	.Lim_bad
	leaq	HEAD+4095(%rdx), %rax
	andq	$-4096, %rax
	movq	%rax, 16(%rbx)
	/* to a new file, that takes its name when it is whole */
	movl	$5, %ebp
	leaq	img_exe(%rip), %rdi
	movl	$4200, %esi
	leaq	im_tmp(%rip), %rdx
	leaq	img_name(%rip), %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	img_exe(%rip), %rdi
	movl	$577, %esi
	movl	$0644, %edx
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %r14d
	testl	%eax, %eax
	js	.Lim_bad
	movl	%r14d, %edi
	movq	%rbx, %rsi
	movl	$HEAD, %edx
	call	write@PLT
	movl	%r14d, %edi
	movq	img_new(%rip), %rsi
	movq	24(%rbx), %rdx
	shlq	$4, %rdx
	call	write@PLT
	movl	%r14d, %edi
	movabsq	$AT, %rsi
	movq	8(%rbx), %rdx
	movq	16(%rbx), %rcx
	call	pwrite@PLT
	cmpq	8(%rbx), %rax
	jne	.Lim_bad
	movl	%r14d, %edi
	call	close@PLT
	leaq	img_exe(%rip), %rdi
	leaq	img_name(%rip), %rsi
	call	rename@PLT
	movl	%eax, %ebp
	jmp	.Lim_bad
.Lim_far:				/* LYN_IMAGES=why says what it was */
	movq	%rax, img_old(%rip)
	leaq	im_why(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.Lim_bad
	movq	img_old(%rip), %rdx
	movq	%rbx, %rcx
	movl	$2, %edi
	leaq	im_far(%rip), %rsi
	xorl	%eax, %eax
	call	dprintf@PLT
.Lim_bad:
	movl	%ebp, %eax
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* lyn --images: one process for each command > eax how many have none */
	.globl	images_all
	.type	images_all, @function
images_all:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$32, %rsp
	xorl	%r13d, %r13d
	leaq	im_turn(%rip), %rdi
	call	getenv@PLT
	movl	$9, 24(%rsp)			/* turns left */
	testq	%rax, %rax
	je	7f
	movzbl	(%rax), %eax
	subl	$'0', %eax
	cmpl	$9, %eax
	ja	7f
	movl	%eax, 24(%rsp)
7:	leaq	im_self(%rip), %rdi
	leaq	img_exe(%rip), %rsi
	movl	$4000, %edx
	call	readlink@PLT
	leaq	img_exe(%rip), %rdi
	testq	%rax, %rax
	jle	8f
	movl	$0x616d692e, (%rdi,%rax)	/* .images */
	movl	$0x00736567, 4(%rdi,%rax)
	movl	$0755, %esi
	call	mkdir@PLT
	call	lyn_root
	movq	%rax, %r12
	leaq	img_name(%rip), %rdi
	movl	$4390, %esi
	leaq	im_dir(%rip), %rdx
	movq	%r12, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	img_name(%rip), %rdi
	call	opendir@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	8f
1:	movq	%rbx, %rdi
	call	readdir@PLT
	testq	%rax, %rax
	je	8f
	leaq	19(%rax), %r8			/* d_name */
	cmpb	$'.', (%r8)
	je	1b
	leaq	cmd_text(%rip), %rdi
	movl	$1023, %esi
	leaq	im_cmd(%rip), %rdx
	movq	%r12, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	xorl	%edi, %edi
	call	fflush@PLT
	call	fork@PLT
	testl	%eax, %eax
	jne	2f
	leaq	cmd_text(%rip), %rax
	movq	%rax, cmd_path(%rip)
	call	img_take			/* the turn before made it */
	xorl	%edi, %edi
	testl	%eax, %eax
	jne	_exit@PLT
	call	image_make
	movl	%eax, %edi
	call	_exit@PLT
2:	movl	%eax, %edi
	movq	%rsp, %rsi
	xorl	%edx, %edx
	call	waitpid@PLT
	cmpl	$0, (%rsp)
	je	1b
	incl	%r13d
	cmpl	$0, 24(%rsp)
	jne	1b
	leaq	im_none(%rip), %rdi
	leaq	cmd_text(%rip), %rsi
	movl	(%rsp), %edx
	shrl	$8, %edx
	xorl	%eax, %eax
	call	printf@PLT
	jmp	1b
8:	/* a short text may look like a place of the heap. Started again, the heap is somewhere else: up to 9 times */
	testl	%r13d, %r13d
	je	9f
	movl	24(%rsp), %eax
	testl	%eax, %eax
	je	9f
	addl	$'0'-1, %eax
	movl	%eax, (%rsp)
	leaq	im_turn(%rip), %rdi
	movq	%rsp, %rsi
	movl	$1, %edx
	call	setenv@PLT
	leaq	im_self(%rip), %rdi
	movq	%rdi, %rsi
	leaq	im_all(%rip), %rdx
	xorl	%ecx, %ecx
	xorl	%eax, %eax
	call	execl@PLT
9:	movl	%r13d, %eax
	addq	$32, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

	.section .rodata
	.balign	8
im_mark: .ascii	"lynimg01"
im_self: .string "/proc/self/exe"
im_fmt:	.string	"%s.images/%s"
im_tmp:	.string	"%s.new"
im_dir:	.string	"%s/tools/cmd"
im_cmd:	.string	"%s/tools/cmd/%s"
im_maps: .string "/proc/self/maps"
im_r:	.string	"r"
im_heap: .string "[heap]"
im_why:	.string	"LYN_IMAGES"
im_turn:	.string	"LYN_IMAGES_TURN"
im_all:	.string	"--images"
im_far:	.string "%lx at %lx\n"
im_none: .string "no image of %s (step %d)\n"
