/* Memory that programs ask for and give back: malloc, calloc, realloc, free.
 * It is one piece that grows at its end (brk), because the collector looks in it for places that are in use (gc.S).
 *
 * A block: 8 bytes before it say its size, always a multiple of 16 with these 8 inside; bit 0 of them: the block before is in use.
 * A free one has in its first 16 bytes the next and the one before in its list, and its size again in its last 8, so that the
 * block after it finds where it starts. Two free ones are never neighbours. After the last block is the top: what nobody has.
 * In Linux that piece finds what Lyn keeps at 0x5f000000 after 0.6 to 1.5 GB. Then the top goes on in a second piece, far from there (hp_far): 1 TB of addresses,
 * or as many as the system lets us have, and only what is written is memory. The rest of the first one is as before.
 * What ffi_mem gives (hp_known) has 32 bytes of ours before it: how big it is, and a second mark so that no other 16 bytes look like them (#1120). Both depend on where it is:
 *   [A-8]  not (size xor A)        its highest bit is 1, and the one of a size word of a block never is: so free, realloc and who asks a size know it
 *   [A-16] rol(A,23) xor MINE, or xor GONE once it was given back, until somebody else has that place
 * Lists: one for each size up to 1024, and four for each power of two after that. A word of bits says which ones have something.
 */
	.section .note.GNU-stack,"",@progbits
	.set	MORE, 131072			/* the top grows by this much, or by what is asked for */
	.set	MINE, 0x4c594e6d656d6f72
	.set	GONE, 0x676f6e6561676169
	.set	TRIM, 1048576			/* a top of this size goes back to the system */
	.section .bss.core,"aw",@nobits
	.balign	16
hp_top:	.skip	8				/* where the block that is the top would have its size */
hp_end:	.skip	8				/* its end */
hp_first: .skip	8				/* where the first block has its size */
hp_high: .skip	8				/* nobody wrote from here on: zeros */
hp_new:	.skip	8				/* the last one that was given is all zeros */
	.globl	hp_far, hp_high
hp_far:	.skip	8				/* where the second piece begins, 0 there is none */
hp_map:	.skip	16
hp_bins: .skip	8*128
	.text
	.macro	FN name
	.globl	\name
	.type	\name, @function
	.balign	16
\name:
	.endm

/* rax a size > ecx its list */
	.macro	LIST
	cmpq	$1024, %rax
	ja	91f
	movl	%eax, %ecx
	shrl	$4, %ecx
	jmp	92f
91:	bsrq	%rax, %rcx			/* 10 for 1040 */
	movq	%rax, %r8
	subl	$2, %ecx
	shrq	%cl, %r8
	andl	$3, %r8d
	leal	33(%r8,%rcx,4), %ecx		/* 8*4+33 = 65 */
	cmpl	$127, %ecx
	jbe	92f
	movl	$127, %ecx
92:
	.endm

/* What is free goes back to the system, for mem_rest: the whole pages inside of each free block and of the top. Nobody reads what they had: a free block is only its
 * size, its list and its last 8 bytes */
	.globl	hp_rest
	.type	hp_rest, @function
hp_rest:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	$65, %ebx			/* the lists of those of more than 1024 */
1:	leaq	hp_bins(%rip), %rax
	movq	(%rax,%rbx,8), %r12
2:	testq	%r12, %r12
	je	3f
	leaq	24(%r12), %rdi
	movq	(%r12), %rsi
	andq	$-16, %rsi
	leaq	-8(%r12,%rsi), %rsi
	call	hp_pages
	movq	8(%r12), %r12
	jmp	2b
3:	incl	%ebx
	cmpl	$128, %ebx
	jb	1b
	movq	hp_top(%rip), %rdi
	testq	%rdi, %rdi
	je	4f
	addq	$8, %rdi
	movq	hp_end(%rip), %rsi
	call	hp_pages
4:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	hp_rest, .-hp_rest
hp_pages:					/* the whole pages from rdi to rsi */
	addq	$4095, %rdi
	andq	$-4096, %rdi
	andq	$-4096, %rsi
	subq	%rdi, %rsi
	jbe	9f
	movl	$4, %edx			/* MADV_DONTNEED */
	movl	$28, %eax
	syscall
9:	ret

/* takes the free block rdx (its size word) out of its list. Lost: rcx r8 r9 r10 */
	.type	hp_out, @function
hp_out:
	movq	8(%rdx), %r9			/* next */
	movq	16(%rdx), %r10			/* the one before, or 0 */
	testq	%r9, %r9
	je	1f
	movq	%r10, 16(%r9)
1:	testq	%r10, %r10
	je	2f
	movq	%r9, 8(%r10)
	ret
2:	pushq	%rax
	movq	(%rdx), %rax
	andq	$-16, %rax
	LIST
	leaq	hp_bins(%rip), %r8
	movq	%r9, (%r8,%rcx,8)
	testq	%r9, %r9
	jne	3f
	leaq	hp_map(%rip), %r8
	movl	%ecx, %r10d
	shrl	$6, %r10d
	movq	(%r8,%r10,8), %rax
	btrq	%rcx, %rax
	movq	%rax, (%r8,%r10,8)
3:	popq	%rax
	ret

/* puts the block rdx, of rax bytes, in its list; the one before it is in use. Lost: rcx r8 r9 r10 */
	.type	hp_in, @function
hp_in:
	leaq	1(%rax), %r9
	movq	%r9, (%rdx)
	movq	%rax, -8(%rdx,%rax)
	LIST
	leaq	hp_bins(%rip), %r8
	movq	(%r8,%rcx,8), %r9
	movq	%rdx, (%r8,%rcx,8)
	movq	%r9, 8(%rdx)
	movq	$0, 16(%rdx)
	testq	%r9, %r9
	je	1f
	movq	%rdx, 16(%r9)
1:	leaq	hp_map(%rip), %r8
	movl	%ecx, %r10d
	shrl	$6, %r10d
	movq	(%r8,%r10,8), %r9
	btsq	%rcx, %r9
	movq	%r9, (%r8,%r10,8)
	ret

	FN	malloc
	movq	$0, hp_new(%rip)
	leaq	23(%rdi), %rax
	andq	$-16, %rax
	cmpq	$32, %rax
	jae	1f
	movl	$32, %eax
1:	movabsq	$0x3fffffffffff, %rcx
	cmpq	%rcx, %rdi
	ja	.Lm_no
	movq	%rax, %rsi			/* rsi = the size that is needed */
	LIST
	/* the first list with something, from its own on */
2:	movl	%ecx, %r11d
	shrl	$6, %r11d
	leaq	hp_map(%rip), %r8
	movq	(%r8,%r11,8), %r9
	shrq	%cl, %r9
	shlq	%cl, %r9
	testq	%r9, %r9
	jne	3f
	testl	%r11d, %r11d
	jne	.Lm_top
	movq	8(%r8), %r9
	testq	%r9, %r9
	je	.Lm_top
	movl	$1, %r11d
3:	bsfq	%r9, %r9
	shll	$6, %r11d
	leal	(%r9,%r11), %ecx
	leaq	hp_bins(%rip), %r8
	movq	(%r8,%rcx,8), %rdx
	xorl	%edi, %edi			/* not more than 64 looks in a list where some are too small */
4:	movq	(%rdx), %rax
	andq	$-16, %rax
	cmpq	%rsi, %rax
	jae	5f
	incl	%edi
	cmpl	$64, %edi
	jae	41f
	movq	8(%rdx), %rdx
	testq	%rdx, %rdx
	jne	4b
41:	incl	%ecx
	cmpl	$128, %ecx
	jb	2b
	jmp	.Lm_top
5:	call	hp_out
	movq	%rax, %rdi			/* what is left of it, if it is enough for one */
	subq	%rsi, %rdi
	cmpq	$32, %rdi
	jb	6f
	leaq	1(%rsi), %r9
	movq	%r9, (%rdx)
	pushq	%rdx
	addq	%rsi, %rdx
	movq	%rdi, %rax
	call	hp_in
	popq	%rdx
	leaq	8(%rdx), %rax
	ret
6:	orq	$1, (%rdx,%rax)			/* whole: the one after it knows */
	leaq	8(%rdx), %rax
	ret
.Lm_top:
	movq	hp_top(%rip), %rdx
	leaq	(%rdx,%rsi), %rax
	leaq	32(%rax), %rcx
	cmpq	hp_end(%rip), %rcx
	ja	.Lm_grow
7:	movq	%rax, hp_top(%rip)
	leaq	1(%rsi), %rcx
	movq	%rcx, (%rdx)
	movq	$1, (%rax)			/* the top: who is before it is in use */
	leaq	8(%rdx), %rcx
	cmpq	hp_high(%rip), %rcx
	jb	8f
	movq	%rdx, hp_new(%rip)
8:	addq	$8, %rax
	cmpq	hp_high(%rip), %rax
	jbe	9f
	movq	%rax, hp_high(%rip)
9:	leaq	8(%rdx), %rax
	ret
.Lm_grow:
	pushq	%rsi
	testq	%rdx, %rdx
	jne	1f
	xorl	%edi, %edi			/* the first time */
	movl	$12, %eax
	syscall
	addq	$15, %rax
	andq	$-16, %rax
	leaq	8(%rax), %rdx			/* so that what is given is a multiple of 16 */
	movq	%rdx, hp_top(%rip)
	movq	%rdx, hp_high(%rip)
	movq	%rdx, hp_first(%rip)
1:	movq	(%rsp), %rsi
	leaq	MORE+4095+32(%rdx,%rsi), %rdi
	andq	$-4096, %rdi
	movq	%rdi, %r8
	movl	$12, %eax
	syscall
	popq	%rsi
	cmpq	%r8, %rax
	jb	.Lm_far
	movq	%rax, hp_end(%rip)
	movq	hp_top(%rip), %rdx
	leaq	(%rdx,%rsi), %rax
	jmp	7b
.Lm_far:					/* rsi how much */
	movq	hp_top(%rip), %rdx
	btq	$43, %rdx			/* it is there already, or this is Windows, whose first piece is far too (w_brkc) */
	jc	.Lm_no
	shrq	$44, %rdx
	jne	.Lm_no
	pushq	%rsi
	pushq	%rbx
	movl	$1, %ebx
	shlq	$40, %rbx
1:	movq	8(%rsp), %rax
	addq	$MORE, %rax
	cmpq	%rax, %rbx
	jb	2f
	xorl	%edi, %edi
	movq	%rbx, %rsi
	movl	$3, %edx
	movl	$0x4022, %r10d			/* nobody has to keep memory for all of it */
	movq	$-1, %r8
	xorl	%r9d, %r9d
	movl	$9, %eax
	syscall
	cmpq	$-4096, %rax
	jbe	3f
	shrq	$1, %rbx
	jmp	1b
2:	popq	%rbx
	popq	%rsi
	jmp	.Lm_no
3:	movq	%rax, hp_far(%rip)
	addq	%rax, %rbx
	movq	%rbx, hp_end(%rip)
	popq	%rbx
	popq	%rsi
	movq	hp_top(%rip), %rcx		/* the old top is a block of 16 that nobody gives back, and after it one that says so */
	orq	$16, (%rcx)
	movq	$1, 16(%rcx)
	leaq	8(%rax), %rdx
	movq	$1, (%rdx)
	movq	%rdx, hp_top(%rip)
	movq	%rdx, hp_high(%rip)
	leaq	(%rdx,%rsi), %rax
	jmp	7b
.Lm_no:	movl	$12, errno(%rip)
	xorl	%eax, %eax
	ret

	FN	calloc
	movq	%rdi, %rax
	mulq	%rsi
	jc	.Lm_no
	pushq	%rax
	movq	%rax, %rdi
	call	malloc
	popq	%rdx
	testq	%rax, %rax
	je	1f
	cmpq	$0, hp_new(%rip)		/* it never was anybody's */
	jne	1f
	movq	%rax, %rdi
	xorl	%esi, %esi
	jmp	memset
1:	ret

/* rdi bytes, all zeros, that know how many they are > rax, or 0. Never at the beginning of a page: who asks (nat_at) reads the 8 bytes before, and they may not be there */
	FN	hp_known
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movabsq	$0x3ffffffffff, %rax
	cmpq	%rax, %rdi
	ja	3f
	addq	$32, %rdi
	movl	$1, %esi
	call	calloc
	testq	%rax, %rax
	je	2f
	leaq	32(%rax), %rdi
	testl	$4095, %edi
	jne	1f
	movq	%rax, %r12			/* another one, and then this one goes back */
	leaq	32(%rbx), %rdi
	movl	$1, %esi
	call	calloc
	movq	%rax, %r13
	movq	%r12, %rdi
	call	free
	movq	%r13, %rax
	testq	%rax, %rax
	je	2f
	leaq	32(%rax), %rdi
	testl	$4095, %edi			/* both of them, when it is as big as some pages: a bit more room, and it is somewhere else */
	jne	1f
	movq	%rax, %r12
	leaq	48(%rbx), %rdi
	movl	$1, %esi
	call	calloc
	movq	%rax, %r13
	movq	%r12, %rdi
	call	free
	movq	%r13, %rax
	testq	%rax, %rax
	je	2f
	leaq	32(%rax), %rdi
1:	movq	%rbx, %rax
	xorq	%rdi, %rax
	notq	%rax
	movq	%rax, -8(%rdi)
	movq	%rdi, %rax
	rolq	$23, %rax
	movabsq	$MINE, %rcx
	xorq	%rcx, %rax
	movq	%rax, -16(%rdi)
	movq	%rdi, %rax
2:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
3:	movl	$12, errno(%rip)
	xorl	%eax, %eax
	jmp	2b

/* rdi the address, rsi how far, rdx how many bytes > eax 0 they are in it, or nobody knows how big it is; 1 they are out of it; 2 it was given back.
 * rdx how big it is. Only what comes from ffi_mem is known, and only by where it begins. It is for when the short question (nat_at) has a doubt: it is sure, and slow */
	FN	hp_within
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rdx, %r12
	testb	$15, %dil
	jne	8f
	movq	hp_first(%rip), %rcx		/* in which piece is it, and up to where */
	testq	%rcx, %rcx
	je	8f
	movq	hp_far(%rip), %rax
	testq	%rax, %rax
	je	1f
	leaq	8(%rax), %rax
	cmpq	%rax, %rdi
	cmovae	%rax, %rcx
1:	leaq	40(%rcx), %rax
	cmpq	%rax, %rdi
	jb	8f
	cmpq	hp_high(%rip), %rdi
	jae	8f
	movq	-8(%rdi), %rdx
	xorq	%rdi, %rdx
	notq	%rdx				/* how big */
	movq	%rdx, %rax
	shrq	$47, %rax
	jne	8f
	movq	%rdi, %rax
	rolq	$23, %rax
	xorq	-16(%rdi), %rax
	movabsq	$MINE, %r8
	movabsq	$GONE, %r9
	cmpq	%r8, %rax
	je	2f
	cmpq	%r9, %rax
	jne	8f
2:	cmpq	hp_top(%rip), %rdi		/* the last one that was given back is not a block any more */
	jae	7f
	cmpq	%r8, %rax			/* the most common one: it is there, and inside of it */
	jne	3f
	testq	%rsi, %rsi
	js	3f
	leaq	(%rsi,%r12), %r10
	cmpq	%rdx, %r10
	jbe	8f
3:	movq	(%rcx), %r10			/* the block that has it, from the first one on */
	andq	$-16, %r10
	je	8f
	leaq	(%rcx,%r10), %r11
	cmpq	%r11, %rdi
	jb	4f
	movq	%r11, %rcx
	cmpq	hp_top(%rip), %rcx
	jb	3b
	jmp	8f
4:	testb	$1, (%r11)			/* in use? the next one says it */
	je	6f
	leaq	40(%rcx), %r10			/* it is where a block begins, or those marks are old ones in something of somebody else */
	cmpq	%r10, %rdi
	jne	8f
	cmpq	%r8, %rax
	jne	8f
	movl	$1, %eax
	jmp	9f
7:	cmpq	%r9, %rax
	jne	8f
6:	movl	$2, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r12
	popq	%rbx
	ret

hp_back:				/* rdi of hp_known is given back > rdi the block */
	movq	%rdi, %rax
	notq	%rax				/* 0 bytes */
	movq	%rax, -8(%rdi)
	movq	%rdi, %rax
	rolq	$23, %rax
	movabsq	$GONE, %rcx
	xorq	%rcx, %rax
	movq	%rax, -16(%rdi)
	subq	$32, %rdi
	jmp	hp_free

	FN	free
	testq	%rdi, %rdi
	je	9f
	cmpq	$0, -8(%rdi)
	js	hp_back
hp_free:
	leaq	-8(%rdi), %rdx
	movq	(%rdx), %rax
	movq	%rax, %rsi
	andq	$-16, %rax
	leaq	(%rdx,%rax), %rdi		/* the one after it */
	testb	$1, %sil
	jne	1f
	subq	-8(%rdx), %rdx			/* the one before is free: together */
	movq	(%rdx), %rsi
	andq	$-16, %rsi
	addq	%rsi, %rax
	call	hp_out
1:	cmpq	hp_top(%rip), %rdi
	je	3f
	movq	(%rdi), %rsi
	andq	$-16, %rsi
	testb	$1, (%rdi,%rsi)			/* is the one after free? the next one says it */
	jne	2f
	pushq	%rdx
	movq	%rdi, %rdx
	addq	%rsi, %rax
	call	hp_out
	popq	%rdx
	jmp	hp_in
2:	andq	$-2, (%rdi)
	jmp	hp_in
3:	movq	$1, (%rdx)			/* it is the top now */
	movq	%rdx, hp_top(%rip)
	movq	hp_end(%rip), %rax
	cmpq	$0, hp_far(%rip)
	je	4f
	movq	hp_high(%rip), %rax
4:	subq	%rdx, %rax
	cmpq	$TRIM, %rax
	jae	hp_trim
9:	ret
hp_trim:				/* the top without what it does not need */
	leaq	MORE+4095(%rdx), %rdi
	andq	$-4096, %rdi
	cmpq	$0, hp_far(%rip)
	jne	hp_trim_far
	cmpq	hp_end(%rip), %rdi
	jae	9b
	movl	$12, %eax
	syscall
	movq	%rax, hp_end(%rip)
	cmpq	hp_high(%rip), %rax
	jae	9b
	movq	%rax, hp_high(%rip)
	ret

hp_trim_far:
	movq	hp_high(%rip), %rsi
	addq	$4095, %rsi
	andq	$-4096, %rsi
	subq	%rdi, %rsi
	jbe	9b
	movq	%rdi, hp_high(%rip)		/* what the system takes is all zeros when somebody asks for it again */
	movl	$4, %edx
	movl	$28, %eax
	syscall
	ret

	FN	realloc
	testq	%rdi, %rdi
	jne	1f
	movq	%rsi, %rdi
	jmp	malloc
1:	testq	%rsi, %rsi
	jne	2f
	call	free
	xorl	%eax, %eax
	ret
2:	leaq	-8(%rdi), %rdx
	movq	(%rdx), %rax
	testq	%rax, %rax
	jns	21f
	xorq	%rdi, %rax			/* one of hp_known: another one, that does not know its size */
	notq	%rax
	cmpq	%rsi, %rax
	cmova	%rsi, %rax
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rax, %r12
	movq	%rsi, %rdi
	jmp	4f
21:	andq	$-16, %rax
	leaq	8(%rsi), %rcx
	cmpq	%rcx, %rax
	jae	.Lr_same
	/* it is the last one before the top: it grows where it is */
	leaq	(%rdx,%rax), %r8
	cmpq	hp_top(%rip), %r8
	jne	3f
	leaq	23(%rsi), %rcx
	andq	$-16, %rcx
	jc	3f
	leaq	32(%rdx,%rcx), %r9
	cmpq	hp_end(%rip), %r9
	ja	3f
	movq	(%rdx), %r10
	andl	$1, %r10d
	orq	%rcx, %r10
	movq	%r10, (%rdx)
	addq	%rcx, %rdx
	movq	$1, (%rdx)
	movq	%rdx, hp_top(%rip)
	addq	$8, %rdx
	cmpq	hp_high(%rip), %rdx
	jbe	.Lr_same
	movq	%rdx, hp_high(%rip)
	jmp	.Lr_same
3:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	leaq	-8(%rax), %r12
	movq	%rsi, %rdi
	/* one that grows will grow again: with half more it is moved a few times and not each time */
	cmpq	$4096, %rsi
	jb	4f
	movq	%rsi, %rax
	shrq	$1, %rax
	addq	%rax, %rdi
4:	call	malloc
	movq	%rax, %r13
	testq	%rax, %rax
	je	5f
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	call	memcpy
	movq	%rbx, %rdi
	call	free
5:	movq	%r13, %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lr_same:
	movq	%rdi, %rax
	ret

/* free memory in the middle goes back to the system too, by whole pages */
	FN	malloc_trim
	pushq	%rbx
	pushq	%r12
	xorl	%ebx, %ebx
1:	leaq	hp_bins(%rip), %rax
	movq	(%rax,%rbx,8), %r12
2:	testq	%r12, %r12
	je	3f
	leaq	24+4095(%r12), %rdi
	andq	$-4096, %rdi
	movq	(%r12), %rsi
	andq	$-16, %rsi
	leaq	-8(%r12,%rsi), %rsi
	andq	$-4096, %rsi
	subq	%rdi, %rsi
	jbe	21f
	movl	$4, %edx
	movl	$28, %eax
	syscall
21:	movq	8(%r12), %r12
	jmp	2b
3:	incl	%ebx
	cmpl	$128, %ebx
	jb	1b
	movq	hp_top(%rip), %rdx
	testq	%rdx, %rdx
	je	4f
	call	hp_trim
4:	movl	$1, %eax
	popq	%r12
	popq	%rbx
	ret
	FN	mallopt
	movl	$1, %eax
	ret
	FN	malloc_usable_size
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	1f
	movq	-8(%rdi), %rax
	testq	%rax, %rax
	js	2f
	andq	$-16, %rax
	subq	$8, %rax
1:	ret
2:	xorq	%rdi, %rax
	notq	%rax
	ret
	FN	sbrk
	pushq	%rdi
	xorl	%edi, %edi
	movl	$12, %eax
	syscall
	popq	%rdi
	testq	%rdi, %rdi
	je	1f
	movq	%rax, %r8
	addq	%rax, %rdi
	movl	$12, %eax
	syscall
	movq	%r8, %rax
1:	ret
