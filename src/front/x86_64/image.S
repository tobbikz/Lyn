/* A command starts as it was after it was read, not from its text: <binary>.images/NAME holds that, one file for each.
 *   lyn --images            makes them all; `lyn build` does it
 *   lyn --alone SRC OUT     a program as one file that needs nothing else of ours: this binary with an image behind it. `lyn --aot` does
 *                           it for what its own compiler cannot take yet
 *                           it for what its own compiler cannot take yet. What the language starts as a program of its own (http_get, html_eval,
 *                           css_eval), or std/gui.lyn, goes there too, when it is used: an image of tools/fetch.lyn, tools/markup.lyn or tools/cmd/gui.lyn behind that of the program
 *   lyn --part SRC OUT      the same without those: for making them
 *   image_load(path)        in the place of load_pipeline for a command: from its image, or from its text when there is none or
 *                           when the binary or one of the files that it was made from has changed
 * What the program is lives in two places: the arena, that is at the same address in every process that uses an image, and the
 * variables of this binary, whose addresses never change (it is not position independent). An image is the arena as it is, and
 * the variables that reading changed. Nothing in it may point anywhere else: that is looked at when it is made, and then there
 * is no image rather than a wrong one.
 *
 * File: 0 mark (8)  8 bytes of the arena  16 where they start in the file  24 variables  32 size and date of the binary (16)
 *       48 files  56 path of the command (1024)  1088 code (32), then the files (path 1008, size, date), then the variables (address, value)
 */
	.set	AT, 0x100000000000		/* where the arena goes */
	.set	SPACE, 8589934592
	.set	FILES, 16
	.set	TOOLS, 3			/* how many im_tools there are */
	.set	TL, 80
	.set	ROOM, (TL+24*TOOLS+15)/16*16+4096
	.set	PATCH, 65536			/* most bytes of variables */
	.set	CODE, 1088			/* its code (jit.S): bytes of the table, of the code, and where they are in the file */
	.set	HEAD, 1152+FILES*1024
	.section .note.GNU-stack,"",@progbits
	.bss
	.balign	64
	.globl	img_at
img_at:	.skip	8				/* AT when the arena is there, or has to go there */
	.globl	img_end
img_end: .skip	8				/* the end of what came from the image: its pages are of the file until somebody writes there (gc.S) */
	.globl	img_on
img_on:	.skip	8				/* one is being made: all memory comes from the arena */
img_brk: .skip	8
img_old: .skip	8
img_size: .skip	8
img_new: .skip	8
img_exe: .skip	4200
img_out: .skip	8				/* --alone: what is being made */
im_said: .skip	8				/* that, as it was asked for */
img_name: .skip	4400
im_room: .skip	8				/* img_take: there was no room for the arena */
im_part1: .skip	8				/* it is --part */
im_need: .skip	8				/* one bit for each of im_tools that the program needs */
im_cwd:	.skip	4096				/* --aot: the folder we were in, and the stable names */
im_outabs: .skip	4096
im_root: .skip	4096
im_rel:	.skip	4096
img_b:	.skip	HEAD+PATCH
	.data
	.balign	8
	.globl	self_off
self_off: .quad	0				/* where the image of this program is in its own file: written there by --alone */
self_tools: .skip 8*TOOLS			/* and those of im_tools, right after it, 0 for one that is not there */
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
	movq	%rbx, %rdi
	call	fe_free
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
	/* in the arena it is not used again, but its whole pages are zeros from now on, and an image has holes there */
	movq	-8(%rdi), %rsi
	addq	%rdi, %rsi
	andq	$-4096, %rsi
	addq	$4095, %rdi
	andq	$-4096, %rdi
	subq	%rdi, %rsi
	jbe	1f
	movl	$4, %edx			/* MADV_DONTNEED */
	jmp	madvise@PLT
1:	ret

/* edi a file, rsi memory, rdx how many bytes, rcx where in the file: writes only the pages that are not zeros; the file gets
 * its size. > rax how many bytes, less when it could not */
	.type	im_put, @function
im_put:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	%edi, %ebp
	movq	%rsi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	xorl	%r14d, %r14d			/* r14 = how many are done */
	movq	%rcx, %rsi
	addq	%rdx, %rsi
	call	ftruncate@PLT
	testl	%eax, %eax
	jne	9f
1:	cmpq	%r12, %r14
	jae	9f
	movq	%r14, %rsi			/* rsi..r8 what goes in one time: pages one after another that say something */
	movq	%r14, %r8
2:	movq	%r12, %rdx
	subq	%r8, %rdx
	cmpq	$4096, %rdx
	jb	4f				/* the end of it, or nothing */
	leaq	(%rbx,%r8), %rdi
	leaq	4096(%rdi), %rcx
	pxor	%xmm1, %xmm1
21:	movdqu	(%rdi), %xmm0
	movdqu	16(%rdi), %xmm2
	movdqu	32(%rdi), %xmm3
	por	%xmm2, %xmm0
	movdqu	48(%rdi), %xmm2
	por	%xmm3, %xmm0
	por	%xmm2, %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	cmpl	$0xffff, %eax
	jne	22f
	addq	$64, %rdi
	cmpq	%rcx, %rdi
	jb	21b
22:	cmpl	$0xffff, %eax
	je	3f
	addq	$4096, %r8
	jmp	2b
3:	cmpq	%rsi, %r8
	jne	5f
	addq	$4096, %r14
	jmp	1b
4:	movq	%r12, %r8
5:	movq	%r8, %rdx
	subq	%rsi, %rdx
	leaq	(%r13,%rsi), %rcx
	addq	%rbx, %rsi
	movl	%ebp, %edi
	call	pwrite@PLT
	testq	%rax, %rax
	jle	9f
	addq	%rax, %r14
	jmp	1b
9:	movq	%r14, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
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
	movq	img_out(%rip), %rcx
	testq	%rcx, %rcx
	je	1f
	leaq	img_name(%rip), %rdi
	movl	$4390, %esi
	leaq	im_part(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	xorl	%eax, %eax
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	jmp	10f
1:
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
	leaq	im_self(%rip), %rdi
	cmpq	$0, self_off(%rip)
	jne	1f
	call	img_find
	testl	%eax, %eax
	jne	.Lit_no
	movq	%rdx, %r13
	movq	%rcx, %r14
	leaq	img_name(%rip), %rdi
1:	movl	$0x80000, %esi
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %ebp
	testl	%eax, %eax
	js	.Lit_no
	movl	%ebp, %edi			/* mapped and not read: only the pages that are looked at are brought */
	xorl	%esi, %esi
	movl	$2, %edx
	call	lseek@PLT
	movq	%rax, img_size(%rip)
	subq	self_off(%rip), %rax
	cmpq	$HEAD, %rax			/* a small one ends before the most there can be */
	jl	.Lit_shut
	xorl	%edi, %edi
	movl	$HEAD+PATCH, %esi
	movl	$3, %edx
	movl	$2, %ecx
	movl	%ebp, %r8d
	movq	self_off(%rip), %r9
	call	mmap@PLT
	cmpq	$-1, %rax
	je	.Lit_shut
	movq	%rax, %rbx
	movq	im_mark(%rip), %rax
	cmpq	%rax, (%rbx)
	jne	.Lit_shut
	movq	self_off(%rip), %rax
	testq	%rax, %rax
	je	4f
	addq	%rax, 16(%rbx)
	addq	%rax, CODE+16(%rbx)
	addq	%rax, CODE+24(%rbx)
4:
	movq	img_size(%rip), %rax		/* is it whole? */
	movq	CODE+24(%rbx), %rcx
	addq	CODE+8(%rbx), %rcx
	cmpq	%rcx, %rax
	jb	.Lit_shut
	cmpq	$0, self_off(%rip)
	jne	2f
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
	leaq	1152(%rbx), %r13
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
	jne	.Lit_room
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
	leaq	CODE(%rbx), %rsi
	call	nat_take
	movl	%ebp, %edi
	call	close@PLT
	movabsq	$AT, %rax
	movq	%rax, img_at(%rip)
	addq	8(%rbx), %rax
	andq	$-4096, %rax
	movq	%rax, img_end(%rip)
	movl	$1, %eax
	jmp	.Lit_ret
.Lit_room:
	movq	$1, im_room(%rip)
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
	cmpq	$0, self_off(%rip)
	je	1f
	subq	$8, %rsp
	call	img_take
	testl	%eax, %eax
	je	2f
	addq	$8, %rsp
	ret
2:	leaq	im_torn(%rip), %rdi
	leaq	im_small(%rip), %rax
	cmpq	$0, im_room(%rip)
	cmovneq	%rax, %rdi
	jmp	al_die
1:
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

/* im_need: which of our tools does the program that was just read need? Its names are in the arena, each one with a zero after it. A comment that ends with one
 * counts too: that makes a larger file, and never one that lacks something */
	.type	im_uses, @function
im_uses:
	pushq	%rbx
	cmpq	$0, img_out(%rip)
	je	9f
	cmpq	$0, im_part1(%rip)
	jne	9f
	leaq	im_names(%rip), %rbx
1:	movzbl	(%rbx), %ecx
	testl	%ecx, %ecx
	je	9f
	movabsq	$AT, %rdi
	movq	arena_n(%rip), %rsi
	movzbl	1(%rbx), %ecx
	addq	$2, %rbx
	movq	%rbx, %rdx
	call	memmem@PLT
	movzbl	-2(%rbx), %ecx
	testq	%rax, %rax
	je	2f
	orq	%rcx, im_need(%rip)
2:	movzbl	-1(%rbx), %ecx
	addq	%rcx, %rbx
	jmp	1b
9:	popq	%rbx
	ret

/* rdi the name of a tool of ours (tools/x.lyn) > rax where its image is in this file, 0 when it is not there */
	.type	im_tool, @function
im_tool:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	leaq	im_tools(%rip), %rbx
	leaq	self_tools(%rip), %r13
1:	xorl	%eax, %eax
	cmpb	$0, (%rbx)
	je	9f
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	movq	(%r13), %rax
	je	9f
	movq	%rbx, %rdi
	call	strlen@PLT
	leaq	1(%rbx,%rax), %rbx
	addq	$8, %r13
	jmp	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the tool rdi is about to be started: a program of --alone that does not bring it ends here, and starts nothing. In Lyn it does nothing */
	.globl	self_need
	.type	self_need, @function
self_need:
	cmpq	$0, self_off(%rip)
	jne	1f
	ret
1:	pushq	%rdi
	call	im_tool
	popq	%rdi
	testq	%rax, %rax
	je	2f
	ret
2:	subq	$8, %rsp
	movq	%rdi, %rsi
	leaq	im_lacks(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* a program of --alone begins: rdi its argc, rsi its argv. When its name begins with a byte 1 it was started by tx_run, to be the tool that comes
 * after that byte: from here on it is that one. What it is asked as if it was Lyn (--eval tools/x.lyn) it does not do: it would begin again, and again */
	.globl	self_begin
	.type	self_begin, @function
self_begin:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rsi, %rbx
	movl	%edi, %r12d
	testl	%edi, %edi
	je	9f
	movq	(%rbx), %rdi
	cmpb	$1, (%rdi)
	jne	2f
	incq	%rdi
	movq	%rdi, (%rbx)
	call	self_need
	movq	(%rbx), %rdi
	call	im_tool
	movq	%rax, self_off(%rip)
	jmp	9f
2:	cmpl	$3, %r12d
	jl	9f
	movq	8(%rbx), %rdi
	leaq	im_eval(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	9f
	leaq	im_tools(%rip), %r12
3:	cmpb	$0, (%r12)
	je	9f
	movq	16(%rbx), %rdi
	movq	%r12, %rsi
	call	strstr@PLT
	movq	%rax, %rdi
	testq	%rax, %rax
	je	4f
	movq	%r12, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	5f
4:	movq	%r12, %rdi
	call	strlen@PLT
	leaq	1(%r12,%rax), %r12
	jmp	3b
5:	leaq	im_not(%rip), %rdi
	movq	%r12, %rsi
	xorl	%eax, %eax
	call	al_die
9:	addq	$8, %rsp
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
	xorl	%edi, %edi			/* zeros: what is zero is not copied */
	movq	%r12, %rsi
	movl	$3, %edx
	movl	$0x22, %ecx
	movq	$-1, %r8
	xorl	%r9d, %r9d
	call	mmap@PLT
	movq	%rax, img_old(%rip)
	movq	$__data_start, %rbx		/* a page at a time, without what is only for making code: it is most of it */
	movq	%rax, %r13
101:	movq	$_end, %rdx
	subq	%rbx, %rdx
	jbe	105f
	movl	$4096, %eax
	cmpq	%rax, %rdx
	cmovaq	%rax, %rdx
	leaq	(%rbx,%rdx), %rax
	cmpq	$oz_from, %rbx
	jb	102f
	cmpq	$oz_to, %rax
	jbe	104f
102:	cmpq	$jz_from, %rbx
	jb	103f
	cmpq	$jz_to, %rax
	jbe	104f
103:	xorl	%ecx, %ecx
	pxor	%xmm1, %xmm1
1031:	leaq	32(%rcx), %rax
	cmpq	%rdx, %rax
	ja	1032f
	movdqu	(%rbx,%rcx), %xmm0
	movdqu	16(%rbx,%rcx), %xmm2
	por	%xmm2, %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %esi
	movq	%rax, %rcx
	cmpl	$0xffff, %esi
	je	1031b
1032:	cmpq	$4096, %rcx
	jne	1033f
	cmpl	$0xffff, %esi
	je	104f
1033:	movq	%r13, %rdi
	movq	%rbx, %rsi
	call	memcpy@PLT
104:	addq	$4096, %rbx
	addq	$4096, %r13
	jmp	101b
105:
	movabsq	$AT, %rax
	movq	%rax, img_at(%rip)
	movq	$1, img_on(%rip)
	call	im_stable			/* --aot: a relative source name, so two folders write the same bytes */
	movq	cmd_path(%rip), %rdi
	call	load_pipeline
	call	im_uses
	movl	$8192, %edi			/* the names of the kits, in order to be found (spine.S) */
	movl	gc_on(%rip), %r12d
	movl	$0, gc_on(%rip)			/* in the arena, with the program */
	call	al_aalloc
	movl	%r12d, gc_on(%rip)
	movq	%rax, %r11
	call	sp_fill
	cmpq	$0, img_out(%rip)
	je	1f
	movl	gc_on(%rip), %r12d
	movl	$0, gc_on(%rip)
	call	dbg_keep
	movl	%r12d, gc_on(%rip)
1:	movq	$0, img_on(%rip)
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
	/* four at a time while each one is of the arena, that begins at 1<<44, or a number less than where the heap begins */
	movq	img_brk(%rip), %rax
	movl	$0x7fffffff, %ecx
	cmpq	%rcx, %rax
	cmovaq	%rcx, %rax
	movd	%eax, %xmm5
	pshufd	$0, %xmm5, %xmm5
	movl	$0x1000, %eax
	movd	%eax, %xmm6
	pshufd	$0, %xmm6, %xmm6
	pxor	%xmm7, %xmm7
1:	leaq	32(%rbx), %rax
	cmpq	%r12, %rax
	ja	12f
	movdqu	(%rbx), %xmm0
	movdqu	16(%rbx), %xmm1
	movdqa	%xmm0, %xmm2
	shufps	$0xdd, %xmm1, %xmm2		/* upper halves */
	shufps	$0x88, %xmm1, %xmm0		/* lower */
	movdqa	%xmm5, %xmm3
	pcmpgtd	%xmm0, %xmm3
	pcmpgtd	%xmm0, %xmm7
	pandn	%xmm3, %xmm7			/* 0 <= it < brk */
	pxor	%xmm3, %xmm3
	pcmpeqd	%xmm2, %xmm3
	pand	%xmm7, %xmm3
	pxor	%xmm7, %xmm7
	pcmpeqd	%xmm6, %xmm2
	por	%xmm3, %xmm2
	pmovmskb %xmm2, %eax
	cmpl	$0xffff, %eax
	jne	12f
	addq	$32, %rbx
	jmp	14f
12:	leaq	32(%rbx), %rdx
	cmpq	%r12, %rdx
	cmovaq	%r12, %rdx
11:	movq	(%rbx), %rax
	STRAY	.Lim_far
	addq	$8, %rbx
	cmpq	%rdx, %rbx
	jb	11b
14:	cmpq	%r12, %rbx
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
	cmpq	$0, img_out(%rip)
	je	1f
	xorl	%eax, %eax			/* it goes without its files */
1:	movq	%rax, 48(%rbx)
	cmpq	$FILES, %rax
	ja	.Lim_bad
	xorl	%r12d, %r12d
	leaq	1152(%rbx), %r13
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
3:	cmpq	$0, img_out(%rip)
	je	31f
	call	mod_wipe
	leaq	im_cwd(%rip), %rdi
	xorl	%esi, %esi
	movl	$4096, %edx
	call	memset@PLT
	leaq	im_rel(%rip), %rdi
	xorl	%esi, %esi
	movl	$4096, %edx
	call	memset@PLT
31:	/* the variables that are not as they were, except those of this file and of prune.S */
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
	/* 64 bytes at a time while they are as they were, up to the next of the places where something is left out */
45:	movq	$_end, %rcx
	movq	$oz_from, %rax
	cmpq	%rax, %r12
	ja	42f
	cmpq	%rax, %rcx
	cmovaq	%rax, %rcx
42:	movq	$jz_from, %rax
	cmpq	%rax, %r12
	ja	43f
	cmpq	%rax, %rcx
	cmovaq	%rax, %rcx
43:	leaq	64(%r12), %rax
	cmpq	%rcx, %rax
	ja	4f
	movdqu	(%r12), %xmm0
	movdqu	(%r14), %xmm1
	pcmpeqb	%xmm1, %xmm0
	movdqu	16(%r12), %xmm1
	movdqu	16(%r14), %xmm2
	pcmpeqb	%xmm2, %xmm1
	pand	%xmm1, %xmm0
	movdqu	32(%r12), %xmm1
	movdqu	32(%r14), %xmm2
	pcmpeqb	%xmm2, %xmm1
	pand	%xmm1, %xmm0
	movdqu	48(%r12), %xmm1
	movdqu	48(%r14), %xmm2
	pcmpeqb	%xmm2, %xmm1
	pand	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	cmpl	$0xffff, %eax
	jne	4f
	addq	$64, %r12
	addq	$64, %r14
	jmp	43b
4:	leaq	8(%r12), %rax
	cmpq	$_end, %rax
	ja	6f
	cmpq	$oz_from, %r12
	jne	400f
	addq	$oz_to, %r14
	subq	$oz_from, %r14
	movq	$oz_to, %r12
	jmp	4b
400:	cmpq	$jz_from, %r12
	jne	402f
	addq	$jz_to, %r14
	subq	$jz_from, %r14
	movq	$jz_to, %r12
	jmp	4b
402:	movq	(%r12), %rax
	cmpq	(%r14), %rax
	je	5f
	movq	%r12, %rcx
	subq	$img_at, %rcx
	cmpq	$img_b+HEAD-img_at, %rcx
	jb	5f
	cmpq	$core_data, %r12		/* nor those of the memory, the files and the environment */
	jb	40f
	cmpq	$core_data_end, %r12
	jb	5f
40:	cmpq	$core_bss, %r12
	jb	401f
	cmpq	$core_bss_end, %r12
	jb	5f
401:	cmpq	$cmd_path, %r12
	jb	41f
	cmpq	$pr_ends, %r12
	jb	5f
41:
	cmpq	$ucb_bits, %r12			/* one bit for each name of a kit: no places, but on Windows one bit alone may look like the first one of the heap */
	jb	411f
	cmpq	$ucb_bits_end, %r12
	jb	412f
411:	movq	%r12, %rbx
	STRAY	.Lim_far
412:	leaq	img_b(%rip), %rbx
	movq	%r12, (%r13)
	movq	%rax, 8(%r13)
	addq	$16, %r13
	incq	%rdx
5:	addq	$8, %r12
	addq	$8, %r14
	testl	$56, %r12d
	je	45b
	jmp	4b
6:	movq	%rdx, 24(%rbx)
	shlq	$4, %rdx
	cmpq	$PATCH, %rdx
	ja	.Lim_bad
	leaq	HEAD+4095(%rdx), %rax
	andq	$-4096, %rax
	movq	%rax, 16(%rbx)
	leaq	CODE(%rbx), %rdi
	movl	$0, gc_on(%rip)			/* what the code points to is of the arena too, and goes with it */
	call	nat_all
	movq	arena_n(%rip), %rax
	leaq	arena_n(%rip), %rdx
	movq	img_new(%rip), %rcx
	movq	24(%rbx), %rsi
1:	decq	%rsi
	js	2f
	cmpq	%rdx, (%rcx)
	je	11f
	addq	$16, %rcx
	jmp	1b
11:	movq	%rax, 8(%rcx)
2:	addq	$4095, %rax
	andq	$-4096, %rax
	movq	%rax, 8(%rbx)
	/* and the lines of what was written where it is called (r_site): they were not there before */
	movq	24(%rbx), %rdx
	movq	%rdx, %rcx
	shlq	$4, %rcx
	addq	img_new(%rip), %rcx
	leaq	r_site(%rip), %rsi
	movslq	r_sn(%rip), %rdi
3:	decq	%rdi
	js	4f
	movq	(%rsi), %rax
	movq	%rsi, (%rcx)
	movq	%rax, 8(%rcx)
	addq	$8, %rsi
	addq	$16, %rcx
	incq	%rdx
	jmp	3b
4:	leaq	task_kept(%rip), %rsi		/* and what a task needs (nat_task), that is made with the code */
	movq	(%rsi), %rax
	movq	%rsi, (%rcx)
	movq	%rax, 8(%rcx)
	leaq	jclosures(%rip), %rsi
	movq	(%rsi), %rax
	movq	%rsi, 16(%rcx)
	movq	%rax, 24(%rcx)
	addq	$2, %rdx
	movq	%rdx, 24(%rbx)
	shlq	$4, %rdx
	movl	$4, %ebp
	cmpq	$PATCH, %rdx
	ja	.Lim_bad
	leaq	HEAD+4095(%rdx), %rax
	andq	$-4096, %rax
	movq	%rax, 16(%rbx)
	addq	8(%rbx), %rax
	movq	%rax, CODE+16(%rbx)
	addq	CODE(%rbx), %rax
	addq	$4095, %rax
	andq	$-4096, %rax
	movq	%rax, CODE+24(%rbx)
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
	call	im_put
	cmpq	8(%rbx), %rax
	jne	.Lim_bad
	movl	%r14d, %edi
	movl	$0x5f000000, %esi
	movq	CODE(%rbx), %rdx
	movq	CODE+16(%rbx), %rcx
	call	pwrite@PLT
	cmpq	CODE(%rbx), %rax
	jne	.Lim_bad
	movl	%r14d, %edi
	movl	$0x60000000, %esi
	movq	CODE+8(%rbx), %rdx
	movq	CODE+24(%rbx), %rcx
	call	pwrite@PLT
	cmpq	CODE+8(%rbx), %rax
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

/* lyn --part SRC OUT */
	.globl	image_part
image_part:
	movq	$1, im_part1(%rip)
/* lyn --alone SRC OUT: rdi rsi them. Does not come back */
	.globl	image_alone
	.type	image_alone, @function
image_alone:
	andq	$-16, %rsp
	cmpq	$0, im_part1(%rip)		/* one of our own tools: the tests looked at it */
	jne	1f
	subq	$160, %rsp
	movq	%rdi, (%rsp)
	movq	%rsi, 8(%rsp)
	leaq	im_turn(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	jne	2f
	movq	(%rsp), %rdi			/* first all that --check looks at, and what is wrong ends here. Then once more from the beginning, in a process that has nothing of it */
	movl	$1, nat_checks(%rip)
	call	load_pipeline
	leaq	32(%rsp), %rdi
	call	vn_run
	movq	(%rsp), %rdi
	call	check_after
	testl	%eax, %eax
	je	.Lal_nat
	movl	$1, %edi
	call	exit@PLT
.Lal_nat:
	leaq	32(%rsp), %rdi
	call	nat_all
	movl	$'9', 16(%rsp)
	leaq	im_turn(%rip), %rdi
	leaq	16(%rsp), %rsi
	movl	$1, %edx
	call	setenv@PLT
	leaq	im_self(%rip), %rdi
	movq	%rdi, %rsi
	leaq	im_flag(%rip), %rdx
	movq	(%rsp), %rcx
	movq	8(%rsp), %r8
	xorl	%r9d, %r9d
	xorl	%eax, %eax
	call	execl@PLT
2:	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	addq	$160, %rsp
1:
	subq	$ROOM, %rsp		/* 0 its text  8 its size  16 the image  24 its size  32 what starts a --part (5)  TL each tool: bytes, size, place  then a name */
	movq	%rdi, %r12
	movq	%rsi, %r13
	movq	%rsi, img_out(%rip)
	movq	%rsi, im_said(%rip)
	leaq	cmd_text(%rip), %rdi		/* names of files that are kept may not be on the stack */
	movq	%rdi, cmd_path(%rip)
	movq	%r12, %rsi
	movl	$1023, %edx
	call	strncpy@PLT
	call	image_make
	movl	%eax, %ebx
	testl	%eax, %eax
	je	2f
	leaq	im_turn(%rip), %rdi		/* once more, with the heap somewhere else */
	call	getenv@PLT
	movl	$'9', %ecx
	testq	%rax, %rax
	je	1f
	movzbl	(%rax), %ecx
1:	cmpl	$'0', %ecx
	leaq	im_large(%rip), %rdi
	movl	%ebx, %esi
	je	9f
	decl	%ecx
	movl	%ecx, (%rsp)
	leaq	im_turn(%rip), %rdi
	movq	%rsp, %rsi
	movl	$1, %edx
	call	setenv@PLT
	leaq	im_self(%rip), %rdi
	movq	%rdi, %rsi
	leaq	im_flag(%rip), %rdx
	leaq	im_flag1(%rip), %rcx
	cmpq	$0, im_part1(%rip)
	cmovneq	%rcx, %rdx
	movq	%r12, %rcx
	movq	%r13, %r8
	xorl	%r9d, %r9d
	xorl	%eax, %eax
	call	execl@PLT
2:	movq	img_out(%rip), %r13		/* OUT from the folder where lyn was started: reading the program may have gone to another one */
	leaq	im_self(%rip), %rdi
	leaq	8(%rsp), %rsi
	call	im_read
	movq	%rax, (%rsp)
	leaq	img_name(%rip), %rdi
	leaq	24(%rsp), %rsi
	call	im_read
	movq	%rax, 16(%rsp)
	leaq	img_name(%rip), %rdi
	call	unlink@PLT
	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	addq	$4095, %rsi
	andq	$-4096, %rsi
	/* where self_off is in the file */
	cmpw	$'M'|'Z'<<8, (%rdi)		/* a program of Windows: its second part, as std/x86.lyn writes it */
	jne	30f
	leaq	self_off(%rip), %rax
	subq	$0x400000, %rax
	movl	432+12(%rdi), %ecx
	subq	%rcx, %rax
	movl	432+20(%rdi), %ecx
	addq	%rcx, %rax
	leaq	(%rdi,%rax), %r15
	jmp	5f
30:	movq	32(%rdi), %rcx
	addq	%rdi, %rcx			/* its segments */
	movzwl	56(%rdi), %edx
	leaq	self_off(%rip), %rax
3:	decl	%edx
	js	8f
	cmpl	$1, (%rcx)
	jne	4f
	movq	%rax, %r8
	subq	16(%rcx), %r8
	jb	4f
	cmpq	32(%rcx), %r8
	jae	4f
	addq	8(%rcx), %r8
	leaq	(%rdi,%r8), %r15
	jmp	5f
4:	addq	$56, %rcx
	jmp	3b
5:	movq	%rsi, %r14
	movq	%rsi, (%r15)
	call	im_with
	movq	%r13, %rdi
	call	unlink@PLT			/* it may be running */
	movq	%r13, %rdi
	movl	$577, %esi
	movl	$0755, %edx
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %ebx
	testl	%eax, %eax
	js	8f
	movl	%ebx, %edi
	movq	(%rsp), %rsi
	movq	8(%rsp), %rdx
	call	write@PLT
	cmpq	8(%rsp), %rax
	jne	8f
	movl	%ebx, %edi
	movq	16(%rsp), %rsi
	movq	24(%rsp), %rdx
	movq	%r14, %rcx
	call	im_put
	cmpq	24(%rsp), %rax
	jne	8f
	xorl	%r15d, %r15d
61:	leaq	(%r15,%r15,2), %rax
	leaq	TL(%rsp,%rax,8), %rax
	movq	(%rax), %rsi
	movq	8(%rax), %rdx
	movq	16(%rax), %rcx
	testq	%rsi, %rsi
	je	62f
	movl	%ebx, %edi
	pushq	%rdx
	pushq	%rdx
	call	im_put
	popq	%rdx
	popq	%rdx
	cmpq	%rdx, %rax
	jne	8f
62:	incl	%r15d
	cmpl	$TOOLS, %r15d
	jb	61b
	cmpq	$0, im_part1(%rip)
	jne	63f
	movq	stderr(%rip), %rdi
	leaq	im_made(%rip), %rsi
	movq	%r12, %rdx
	movq	im_said(%rip), %rcx
	xorl	%eax, %eax
	call	al_fprintf
63:	xorl	%edi, %edi
	call	exit@PLT
8:	leaq	im_large(%rip), %rdi
	movl	$9, %esi
9:	xorl	%eax, %eax
	call	al_die
/* the tools that it needs: each one is made as a file of its own by another process, and what is behind the Lyn in it is its image. It goes behind that of the
 * program. r14 where that one is, r15 self_off in the text; the frame is that of image_alone */
	.set	F, 64				/* what lies between its rsp and ours */
im_with:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$16, %rsp
	addq	24+F(%rsp), %r14		/* where the next one goes */
	leaq	im_turn(%rip), %rdi
	call	unsetenv@PLT
	leaq	im_tools(%rip), %r12
	xorl	%ebp, %ebp
1:	leaq	(%rbp,%rbp,2), %rax
	leaq	TL+F(%rsp,%rax,8), %rbx
	movq	$0, (%rbx)
	movq	im_need(%rip), %rax
	btq	%rbp, %rax
	jnc	3f
	leaq	TL+24*TOOLS+F(%rsp), %rdi
	movl	$4096, %esi
	leaq	im_tooln(%rip), %rdx
	movq	img_out(%rip), %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	call	lyn_root
	leaq	cmd_text(%rip), %rdi
	movl	$1023, %esi
	leaq	im_in(%rip), %rdx
	movq	%rax, %rcx
	movq	%r12, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	im_self(%rip), %rax
	movq	%rax, 32+F(%rsp)
	leaq	im_flag1(%rip), %rax
	movq	%rax, 40+F(%rsp)
	leaq	cmd_text(%rip), %rax
	movq	%rax, 48+F(%rsp)
	leaq	TL+24*TOOLS+F(%rsp), %rax
	movq	%rax, 56+F(%rsp)
	movq	$0, 64+F(%rsp)
	call	tx_mem				/* what it reads: nothing */
	leaq	32+F(%rsp), %rdi
	movl	%eax, %esi
	movl	$-1, %edx
	call	tx_run
	testq	%rax, %rax
	movl	$-1, %eax
	cmoveq	%rax, %rcx
	testl	%ecx, %ecx
	leaq	im_notool(%rip), %rdi
	movq	%r12, %rsi
	jne	9b
	leaq	TL+24*TOOLS+F(%rsp), %rdi
	leaq	8(%rbx), %rsi
	call	im_read
	movq	%rax, %r13
	leaq	TL+24*TOOLS+F(%rsp), %rdi
	call	unlink@PLT
	movq	8+F(%rsp), %rax			/* the Lyn in it is as long as this one */
	addq	$4095, %rax
	andq	$-4096, %rax
	addq	%rax, %r13
	subq	%rax, 8(%rbx)
	movq	%r13, (%rbx)
	addq	$4095, %r14
	andq	$-4096, %r14
	movq	%r14, 16(%rbx)
	movq	%r14, 8(%r15,%rbp,8)
	addq	8(%rbx), %r14
3:	movq	%r12, %rdi
	call	strlen@PLT
	leaq	1(%r12,%rax), %r12
	incl	%ebp
	cmpl	$TOOLS, %ebp
	jb	1b
	addq	$16, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
/* rdi a file, rsi where its size goes > rax its bytes */
im_read:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rsi, %r12
	leaq	im_r(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	8b
	movq	%rax, %rbx
	movq	%rax, %rdi
	xorl	%esi, %esi
	movl	$2, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	movq	%rax, (%r12)
	movq	%rbx, %rdi
	call	rewind@PLT
	movq	(%r12), %rdi
	addq	$4096, %rdi
	call	malloc@PLT
	movq	%rax, %r13
	movq	%rax, %rdi
	movl	$1, %esi
	movq	(%r12), %rdx
	movq	%rbx, %rcx
	call	fread@PLT
	movq	%rbx, %rdi
	call	fclose@PLT
	movq	%r13, %rax
	popq	%r13
	popq	%r12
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

/* --aot/--alone: store a relative source name before the program is read, and a LYN_ROOT
 * that does not carry the folder of this checkout. Opening still uses a path that works:
 * an absolute source makes us go to its folder and keep the last name. Command images
 * (img_out 0) keep the paths they had, so a later run still finds the files. */
	.type	im_stable, @function
im_stable:
	cmpq	$0, img_out(%rip)
	jne	1f
	ret
1:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	leaq	im_aotcwd(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	jne	11f
	leaq	im_cwd(%rip), %rdi
	movl	$4095, %esi
	call	getcwd@PLT
	testq	%rax, %rax
	je	9f
	leaq	im_aotcwd(%rip), %rdi
	leaq	im_cwd(%rip), %rsi
	movl	$1, %edx
	call	setenv@PLT
	jmp	12f
11:	leaq	im_cwd(%rip), %rdi
	movq	%rax, %rsi
	movl	$4095, %edx
	call	strncpy@PLT
	movb	$0, im_cwd+4095(%rip)
12:	movq	img_out(%rip), %rsi		/* OUT may be relative: keep it before a chdir */
	cmpb	$'/', (%rsi)
	je	2f
	movq	%rsi, %r8
	leaq	im_outabs(%rip), %rdi
	movl	$4095, %esi
	leaq	im_join(%rip), %rdx
	leaq	im_cwd(%rip), %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	im_outabs(%rip), %rax
	movq	%rax, img_out(%rip)
	jmp	3f
2:	leaq	im_outabs(%rip), %rdi
	movq	img_out(%rip), %rsi
	movl	$4095, %edx
	call	strncpy@PLT
	movb	$0, im_outabs+4095(%rip)
	leaq	im_outabs(%rip), %rax
	movq	%rax, img_out(%rip)
3:	movq	cmd_path(%rip), %rsi
	cmpb	$'/', (%rsi)
	jne	5f
	leaq	im_rel(%rip), %rdi		/* realpath of the source, then its folder and its last name */
	movq	%rsi, %rdi
	leaq	im_rel(%rip), %rsi
	call	realpath@PLT
	testq	%rax, %rax
	je	5f
	leaq	im_rel(%rip), %rdi
	movl	$'/', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	5f
	movq	%rax, %r12
	leaq	im_rel(%rip), %rax
	cmpq	%rax, %r12			/* /name: the folder is / */
	jne	4f
	movb	$0, 1(%r12)
	jmp	41f
4:	movb	$0, (%r12)
41:	leaq	im_rel(%rip), %rdi
	call	chdir@PLT
	testl	%eax, %eax
	jne	5f
	leaq	1(%r12), %rsi
	movq	cmd_path(%rip), %rdi
	movl	$1023, %edx
	call	strncpy@PLT
	movq	cmd_path(%rip), %rdi
	movb	$0, 1023(%rdi)
	leaq	im_cwd(%rip), %rdi
	movl	$4095, %esi
	call	getcwd@PLT
5:	call	lyn_root
	movq	%rax, %rsi
	leaq	im_root(%rip), %rdi
	movl	$4095, %edx
	call	strncpy@PLT
	movb	$0, im_root+4095(%rip)
	leaq	im_root(%rip), %rdi
	call	strlen@PLT
	movq	%rax, %r13
	testq	%r13, %r13
	je	9f
	cmpb	$'/', im_root(%rip)
	jne	9f
	leaq	im_cwd(%rip), %rdi
	leaq	im_root(%rip), %rsi
	movq	%r13, %rdx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	9f
	movzbl	im_cwd(%r13), %eax
	testl	%eax, %eax
	jne	6f
	leaq	im_dot(%rip), %rsi
	jmp	8f
6:	cmpl	$'/', %eax
	jne	9f
	leaq	im_cwd+1(%r13), %r14		/* cwd is root/rest: LYN_ROOT is .. for each part of rest */
	leaq	im_rel(%rip), %rbx
	movb	$0, (%rbx)
	movl	$1, %r12d
7:	cmpb	$0, (%r14)
	je	71f
	cmpb	$'/', (%r14)
	jne	72f
	incl	%r12d
72:	incq	%r14
	jmp	7b
71:	xorl	%r14d, %r14d
73:	cmpl	%r12d, %r14d
	jae	74f
	testl	%r14d, %r14d
	je	75f
	movb	$'/', (%rbx)
	incq	%rbx
75:	movb	$'.', (%rbx)
	movb	$'.', 1(%rbx)
	addq	$2, %rbx
	incl	%r14d
	jmp	73b
74:	movb	$0, (%rbx)
	leaq	im_rel(%rip), %rsi
8:	leaq	im_lynroot(%rip), %rdi
	movl	$1, %edx
	call	setenv@PLT
9:	/* the scratch held absolute folders: they must not stay in the image */
	leaq	im_cwd(%rip), %rdi
	xorl	%esi, %esi
	movl	$4096, %edx
	call	memset@PLT
	leaq	im_root(%rip), %rdi
	xorl	%esi, %esi
	movl	$4096, %edx
	call	memset@PLT
	leaq	im_rel(%rip), %rdi
	xorl	%esi, %esi
	movl	$4096, %edx
	call	memset@PLT
	leaq	lyn_root_buf(%rip), %rdi
	xorl	%esi, %esi
	movl	$4096, %edx
	call	memset@PLT
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

	.section .rodata
	.balign	8
im_join: .string	"%s/%s"
im_dot:	.string	"."
im_lynroot: .string	"LYN_ROOT"
im_aotcwd: .string	"LYN_AOT_CWD"
im_part: .string	"%s.part"
im_torn: .string	"this program is not whole: its file was cut or changed"
im_small: .string	"E508: out of memory: there is no room for the memory of this program (ulimit -v)"
im_large: .string	"cannot make it as one file (step %d)"
im_made: .string	"aot %s \342\206\222 %s (one file: its code and our runtime, no cc)\n"
im_flag: .string	"--alone"
im_flag1: .string	"--part"
im_eval: .string	"--eval"
im_in:	.string	"%s/%s"
im_tooln: .string	"%s.tool"
im_notool: .string	"cannot make `%s`, that this program needs inside"
im_lacks: .string	"E331: this program was made without `%s` inside, and it is not Lyn: it does not look for it elsewhere"
im_not:	.string	"E331: this program is not Lyn: it does not run `%s`"
im_tools: .string	"tools/fetch.lyn"		/* what the language starts, in the order of self_tools. The folder of Lyn has to have them when --alone runs */
	.string	"tools/markup.lyn"
	.string	"tools/cmd/gui.lyn"
	.string	""
im_names: .byte	1, 9				/* who starts them: the bit, how long with its zero, the name */
	.string	"http_get"
	.byte	2, 10
	.string	"html_eval"
	.byte	2, 9
	.string	"css_eval"
	.byte	4, 18
	.string	"tools/cmd/gui.lyn"		/* a text of std/gui.lyn */
	.byte	0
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
