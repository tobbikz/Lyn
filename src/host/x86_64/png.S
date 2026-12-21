/* png.S — read PNG pictures and draw them. No library.
 *
 *   px_load(path) > I                    a surface whose pixels keep alpha in the top byte,
 *                                        0 when the file is missing or not a PNG we read
 *   px_image(s, img, x, y, w, h)         drawn at that size, smooth, with its alpha
 *
 * 8-bit grey, colour, palette and alpha pictures. Not read: 16 bits, interlaced, 1-4 bits.
 */
	.section	.note.GNU-stack,"",@progbits
	.set	S_CLIP, 8
	.set	S_DATA, 24
	.text

/* ---- inflate. r12 input, r13 its end, r14 output, r15 its end, rbx bits, ebp how many.
 * A table is 16 counts then the symbols, 16 bits each. */

/* ecx=n (0..16) → eax. Runs out of input as zeros; the checks on output stop it */
	.type	pn_bits, @function
pn_bits:
1:	cmpl	%ecx, %ebp
	jae	2f
	xorl	%eax, %eax
	cmpq	%r13, %r12
	jae	3f
	movzbl	(%r12), %eax
3:	incq	%r12
	pushq	%rcx
	movl	%ebp, %ecx
	shlq	%cl, %rax
	popq	%rcx
	orq	%rax, %rbx
	addl	$8, %ebp
	jmp	1b
2:	movl	$1, %eax
	shll	%cl, %eax
	decl	%eax
	andl	%ebx, %eax
	shrq	%cl, %rbx
	subl	%ecx, %ebp
	ret
	.size	pn_bits, .-pn_bits

/* rdi=table → eax=symbol, -1 when no code fits. Bit by bit, from the shortest length */
	.type	pn_code, @function
pn_code:
	xorl	%r8d, %r8d			/* code */
	xorl	%r9d, %r9d			/* first code of this length */
	xorl	%r10d, %r10d			/* where its symbols start */
	movl	$1, %r11d
1:	movl	$1, %ecx
	call	pn_bits
	orl	%eax, %r8d
	movzwl	(%rdi,%r11,2), %edx
	movl	%r8d, %eax
	subl	%r9d, %eax
	cmpl	%edx, %eax
	jl	2f
	addl	%edx, %r10d
	addl	%edx, %r9d
	addl	%r9d, %r9d
	addl	%r8d, %r8d
	incl	%r11d
	cmpl	$16, %r11d
	jb	1b
	movl	$-1, %eax
	ret
2:	addl	%r10d, %eax
	cltq
	movzwl	32(%rdi,%rax,2), %eax
	ret
	.size	pn_code, .-pn_code

/* rdi=table rsi=lengths (bytes) edx=how many */
	.type	pn_table, @function
pn_table:
	subq	$40, %rsp
	xorl	%eax, %eax
1:	movw	$0, (%rdi,%rax,2)
	incl	%eax
	cmpl	$16, %eax
	jb	1b
	xorl	%eax, %eax
2:	cmpl	%edx, %eax
	jae	3f
	movzbl	(%rsi,%rax), %ecx
	incw	(%rdi,%rcx,2)
	incl	%eax
	jmp	2b
3:	movw	$0, (%rdi)
	movw	$0, 2(%rsp)
	movl	$1, %eax
4:	movzwl	(%rsp,%rax,2), %ecx
	addw	(%rdi,%rax,2), %cx
	movw	%cx, 2(%rsp,%rax,2)
	incl	%eax
	cmpl	$15, %eax
	jb	4b
	xorl	%eax, %eax
5:	cmpl	%edx, %eax
	jae	6f
	movzbl	(%rsi,%rax), %ecx
	testl	%ecx, %ecx
	je	51f
	movzwl	(%rsp,%rcx,2), %r8d
	incw	(%rsp,%rcx,2)
	movw	%ax, 32(%rdi,%r8,2)
51:	incl	%eax
	jmp	5b
6:	addq	$40, %rsp
	ret
	.size	pn_table, .-pn_table

/* inflate one stream after its 2-byte header. eax 1 when it ended well */
	.type	pn_inflate, @function
pn_inflate:
	subq	$2072, %rsp			/* 0 lengths(320) 320 lit table 1024 dist table 1500 last */
	xorl	%ebx, %ebx
	xorl	%ebp, %ebp
	movq	%r14, 1504(%rsp)		/* start of the output */
.Lpn_block:
	movl	$1, %ecx
	call	pn_bits
	movl	%eax, 1500(%rsp)
	movl	$2, %ecx
	call	pn_bits
	cmpl	$1, %eax
	jb	.Lpn_stored
	je	.Lpn_fixed
	cmpl	$2, %eax
	je	.Lpn_dyn
	jmp	.Lpn_bad
.Lpn_stored:
	movl	%ebp, %ecx			/* whole bytes that were read ahead go back */
	shrl	$3, %ecx
	subq	%rcx, %r12
	xorl	%ebx, %ebx
	xorl	%ebp, %ebp
	leaq	4(%r12), %rax
	cmpq	%r13, %rax
	ja	.Lpn_bad
	movzwl	(%r12), %ecx
	addq	$4, %r12
	leaq	(%r12,%rcx), %rax
	cmpq	%r13, %rax
	ja	.Lpn_bad
	leaq	(%r14,%rcx), %rax
	cmpq	%r15, %rax
	ja	.Lpn_bad
	movq	%r12, %rsi
	movq	%r14, %rdi
	rep movsb
	movq	%rsi, %r12
	movq	%rdi, %r14
	jmp	.Lpn_next
.Lpn_fixed:
	xorl	%eax, %eax
1:	movl	$8, %ecx
	cmpl	$144, %eax
	jb	2f
	movl	$9, %ecx
	cmpl	$256, %eax
	jb	2f
	movl	$7, %ecx
	cmpl	$280, %eax
	jb	2f
	movl	$8, %ecx
2:	movb	%cl, (%rsp,%rax)
	incl	%eax
	cmpl	$288, %eax
	jb	1b
3:	movb	$5, (%rsp,%rax)
	incl	%eax
	cmpl	$318, %eax
	jb	3b
	movl	$288, 1512(%rsp)
	movl	$30, 1516(%rsp)
	jmp	.Lpn_tables
.Lpn_dyn:
	movl	$5, %ecx
	call	pn_bits
	addl	$257, %eax
	movl	%eax, 1512(%rsp)
	cmpl	$286, %eax
	ja	.Lpn_bad
	movl	$5, %ecx
	call	pn_bits
	incl	%eax
	movl	%eax, 1516(%rsp)
	cmpl	$30, %eax
	ja	.Lpn_bad
	movl	$4, %ecx
	call	pn_bits
	addl	$4, %eax
	movl	%eax, 1520(%rsp)
	movq	$0, (%rsp)
	movq	$0, 8(%rsp)
	movq	$0, 16(%rsp)
	movl	$0, 1524(%rsp)
1:	movl	1524(%rsp), %eax
	cmpl	1520(%rsp), %eax
	jae	2f
	movl	$3, %ecx
	call	pn_bits
	movl	1524(%rsp), %ecx
	incl	1524(%rsp)
	leaq	pn_order(%rip), %rdx
	movzbl	(%rdx,%rcx), %ecx
	movb	%al, (%rsp,%rcx)
	jmp	1b
2:	leaq	320(%rsp), %rdi
	movq	%rsp, %rsi
	movl	$19, %edx
	call	pn_table
	movl	$0, 1524(%rsp)
.Lpn_lens:
	movl	1512(%rsp), %eax
	addl	1516(%rsp), %eax
	cmpl	%eax, 1524(%rsp)
	jae	.Lpn_tables
	leaq	320(%rsp), %rdi
	call	pn_code
	testl	%eax, %eax
	js	.Lpn_bad
	movl	1524(%rsp), %ecx
	cmpl	$16, %eax
	jae	1f
	movb	%al, (%rsp,%rcx)
	incl	1524(%rsp)
	jmp	.Lpn_lens
1:	jne	2f				/* 16 repeats the length before */
	testl	%ecx, %ecx
	je	.Lpn_bad
	movzbl	-1(%rsp,%rcx), %edx
	movl	%edx, 1528(%rsp)
	movl	$2, %ecx
	call	pn_bits
	addl	$3, %eax
	jmp	4f
2:	movl	$0, 1528(%rsp)
	cmpl	$17, %eax
	jne	3f
	movl	$3, %ecx
	call	pn_bits
	addl	$3, %eax
	jmp	4f
3:	movl	$7, %ecx
	call	pn_bits
	addl	$11, %eax
4:	movl	1524(%rsp), %ecx
	leal	(%rcx,%rax), %edx
	cmpl	$316, %edx
	ja	.Lpn_bad
	movl	%edx, 1524(%rsp)
	movl	1528(%rsp), %edx
5:	movb	%dl, (%rsp,%rcx)
	incl	%ecx
	decl	%eax
	jne	5b
	jmp	.Lpn_lens
.Lpn_tables:
	leaq	320(%rsp), %rdi
	movq	%rsp, %rsi
	movl	1512(%rsp), %edx
	call	pn_table
	leaq	1024(%rsp), %rdi
	movl	1512(%rsp), %eax
	leaq	(%rsp,%rax), %rsi
	movl	1516(%rsp), %edx
	call	pn_table
.Lpn_sym:
	leaq	320(%rsp), %rdi
	call	pn_code
	testl	%eax, %eax
	js	.Lpn_bad
	cmpl	$256, %eax
	je	.Lpn_next
	ja	1f
	cmpq	%r15, %r14
	jae	.Lpn_bad
	movb	%al, (%r14)
	incq	%r14
	jmp	.Lpn_sym
1:	subl	$257, %eax
	cmpl	$28, %eax
	ja	.Lpn_bad
	leaq	pn_len(%rip), %rdx
	movzwl	(%rdx,%rax,4), %esi
	movzwl	2(%rdx,%rax,4), %ecx
	movl	%esi, 1524(%rsp)
	call	pn_bits
	addl	%eax, 1524(%rsp)
	leaq	1024(%rsp), %rdi
	call	pn_code
	cmpl	$29, %eax
	ja	.Lpn_bad
	leaq	pn_dist(%rip), %rdx
	movzwl	(%rdx,%rax,4), %esi
	movzwl	2(%rdx,%rax,4), %ecx
	movl	%esi, 1528(%rsp)
	call	pn_bits
	addl	1528(%rsp), %eax
	movq	%r14, %rsi
	subq	%rax, %rsi
	cmpq	1504(%rsp), %rsi
	jb	.Lpn_bad
	movl	1524(%rsp), %ecx
	leaq	(%r14,%rcx), %rax
	cmpq	%r15, %rax
	ja	.Lpn_bad
	movq	%r14, %rdi
	rep movsb
	movq	%rdi, %r14
	jmp	.Lpn_sym
.Lpn_next:
	cmpl	$0, 1500(%rsp)
	je	.Lpn_block
	movl	$1, %eax
	jmp	1f
.Lpn_bad:
	xorl	%eax, %eax
1:	addq	$2072, %rsp
	ret
	.size	pn_inflate, .-pn_inflate

/* ---- the file ------------------------------------------------------------------ */

	.globl	h_px_load
h_px_load:
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r15
	subq	$136, %rsp
	/* 0 file 8 bytes 16 packed 24 packed bytes 32 raw 40 row bytes 48 w 52 h 56 pixel bytes
	 * 60 type 64 palette 72 its size 80 transparency 88 its size 96 surface */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	leaq	pn_rb(%rip), %rsi
	movq	$0, (%rsp)
	movq	$0, 16(%rsp)
	movq	$0, 32(%rsp)
	movq	$0, 64(%rsp)
	movq	$0, 80(%rsp)
	movq	$0, 96(%rsp)
	call	fopen@PLT
	testq	%rax, %rax
	je	.Lpf_no
	movq	%rax, %rbx
	movq	%rax, %rdi
	xorl	%esi, %esi
	movl	$2, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	movq	%rax, 8(%rsp)
	movq	%rbx, %rdi
	call	rewind@PLT
	movq	8(%rsp), %rdi
	addq	$16, %rdi
	call	malloc@PLT
	movq	%rax, (%rsp)
	movq	%rax, %rdi
	movl	$1, %esi
	movq	8(%rsp), %rdx
	movq	%rbx, %rcx
	call	fread@PLT
	movq	%rax, 8(%rsp)
	movq	%rbx, %rdi
	call	fclose@PLT
	cmpq	$45, 8(%rsp)
	jb	.Lpf_no
	movq	(%rsp), %rbx
	movabsq	$0x0a1a0a0d474e5089, %rax
	cmpq	%rax, (%rbx)
	jne	.Lpf_no
	cmpl	$0x52444849, 12(%rbx)		/* IHDR */
	jne	.Lpf_no
	movl	16(%rbx), %eax
	bswapl	%eax
	movl	%eax, 48(%rsp)
	decl	%eax
	cmpl	$16383, %eax
	ja	.Lpf_no
	movl	20(%rbx), %eax
	bswapl	%eax
	movl	%eax, 52(%rsp)
	decl	%eax
	cmpl	$16383, %eax
	ja	.Lpf_no
	cmpb	$8, 24(%rbx)
	jne	.Lpf_no
	cmpb	$0, 28(%rbx)			/* interlaced */
	jne	.Lpf_no
	movzbl	25(%rbx), %eax
	cmpl	$6, %eax
	ja	.Lpf_no
	movl	%eax, 60(%rsp)
	leaq	pn_chan(%rip), %rcx
	movzbl	(%rcx,%rax), %eax
	testl	%eax, %eax
	je	.Lpf_no
	movl	%eax, 56(%rsp)
	imull	48(%rsp), %eax
	movq	%rax, 40(%rsp)
	movq	8(%rsp), %rdi
	call	malloc@PLT
	movq	%rax, 16(%rsp)
	movq	%rax, %r14
	/* chunks: length, name, data, checksum */
	leaq	8(%rbx), %r12
	movq	8(%rsp), %r13
	addq	%rbx, %r13
.Lpf_chunk:
	leaq	12(%r12), %rax
	cmpq	%r13, %rax
	ja	.Lpf_unpack
	movl	(%r12), %ebp
	bswapl	%ebp
	leaq	(%rax,%rbp), %rax
	cmpq	%r13, %rax
	ja	.Lpf_unpack
	movl	4(%r12), %ecx
	leaq	8(%r12), %rsi
	movq	%rax, %r12
	cmpl	$0x45544c50, %ecx		/* PLTE */
	jne	1f
	movq	%rsi, 64(%rsp)
	movq	%rbp, 72(%rsp)
	jmp	.Lpf_chunk
1:	cmpl	$0x534e5274, %ecx		/* tRNS */
	jne	2f
	movq	%rsi, 80(%rsp)
	movq	%rbp, 88(%rsp)
	jmp	.Lpf_chunk
2:	cmpl	$0x54414449, %ecx		/* IDAT */
	jne	3f
	movq	%r14, %rdi
	movq	%rbp, %rdx
	addq	%rbp, %r14
	call	memcpy@PLT
	jmp	.Lpf_chunk
3:	cmpl	$0x444e4549, %ecx		/* IEND */
	jne	.Lpf_chunk
.Lpf_unpack:
	movq	%r14, 24(%rsp)
	movq	40(%rsp), %rdi
	incq	%rdi
	movl	52(%rsp), %eax
	imulq	%rax, %rdi
	movq	%rdi, %r15
	addq	$8, %rdi
	movl	$1, %esi
	call	calloc@PLT
	movq	%rax, 32(%rsp)
	movq	16(%rsp), %r12
	addq	$2, %r12
	movq	24(%rsp), %r13
	movq	%rax, %r14
	addq	%rax, %r15
	call	pn_inflate
	testl	%eax, %eax
	je	.Lpf_no
	cmpq	%r15, %r14
	jne	.Lpf_no
	/* undo the row filters in place */
	movq	32(%rsp), %rsi			/* row, at its filter byte */
	xorl	%edi, %edi			/* the row above, 0 for the first */
	movl	52(%rsp), %r15d
	movl	56(%rsp), %ebp
.Lpf_row:
	movzbl	(%rsi), %r8d
	incq	%rsi
	xorl	%ecx, %ecx			/* byte in the row */
.Lpf_byte:
	cmpq	40(%rsp), %rcx
	jae	.Lpf_rowend
	xorl	%eax, %eax			/* left */
	xorl	%edx, %edx			/* above */
	xorl	%r9d, %r9d			/* above left */
	cmpl	%ebp, %ecx
	jb	1f
	movq	%rcx, %r10
	subq	%rbp, %r10
	movzbl	(%rsi,%r10), %eax
	testq	%rdi, %rdi
	je	1f
	movzbl	(%rdi,%r10), %r9d
1:	testq	%rdi, %rdi
	je	2f
	movzbl	(%rdi,%rcx), %edx
2:	cmpl	$1, %r8d
	jb	8f
	je	7f
	cmpl	$3, %r8d
	jb	3f
	je	4f
	/* Paeth: whichever of the three is nearest to left + above - corner */
	movl	%edx, %r10d			/* pa = |above - corner| */
	subl	%r9d, %r10d
	movl	%r10d, %r11d
	negl	%r11d
	cmovs	%r10d, %r11d
	movl	%eax, %r12d			/* pb = |left - corner| */
	subl	%r9d, %r12d
	addl	%r12d, %r10d			/* pc = |left + above - 2 corner| */
	movl	%r12d, %r13d
	negl	%r13d
	cmovs	%r12d, %r13d
	movl	%r10d, %r14d
	negl	%r14d
	cmovs	%r10d, %r14d
	cmpl	%r13d, %r11d
	ja	5f
	cmpl	%r14d, %r11d
	jbe	7f				/* left */
5:	cmpl	%r14d, %r13d
	jbe	3f				/* above */
	movl	%r9d, %eax
	jmp	7f
3:	movl	%edx, %eax
	jmp	7f
4:	addl	%edx, %eax
	shrl	$1, %eax
7:	addb	%al, (%rsi,%rcx)
8:	incq	%rcx
	jmp	.Lpf_byte
.Lpf_rowend:
	movq	%rsi, %rdi
	addq	40(%rsp), %rsi
	decl	%r15d
	jne	.Lpf_row
	/* to 0xAARRGGBB */
	movl	48(%rsp), %edi
	imull	52(%rsp), %edi
	movslq	%edi, %rdi
	movl	$4, %esi
	call	calloc@PLT
	movq	%rax, %r14
	movl	$1, %edi
	movl	$40, %esi
	call	calloc@PLT
	movq	%rax, 96(%rsp)
	movq	$0x3ff00000, 32(%rax)		/* scale 1.0 */
	shlq	$32, 32(%rax)
	movl	48(%rsp), %ecx
	movl	52(%rsp), %edx
	movl	%ecx, (%rax)
	movl	%edx, 4(%rax)
	movl	%ecx, S_CLIP+8(%rax)
	movl	%edx, S_CLIP+12(%rax)
	movq	%r14, S_DATA(%rax)
	movq	32(%rsp), %rsi
	movl	52(%rsp), %r8d
.Lpf_crow:
	incq	%rsi
	movl	48(%rsp), %r9d
.Lpf_cpx:
	movl	60(%rsp), %ecx
	movl	$255, %edx			/* alpha */
	movzbl	(%rsi), %eax
	cmpl	$3, %ecx
	je	.Lpf_pal
	testl	$2, %ecx
	jne	1f
	imull	$0x010101, %eax, %eax		/* grey, maybe with alpha */
	cmpl	$4, %ecx
	jne	5f
	movzbl	1(%rsi), %edx
	jmp	5f
1:	shll	$8, %eax
	movb	1(%rsi), %al
	shll	$8, %eax
	movb	2(%rsi), %al
	cmpl	$6, %ecx
	jne	5f
	movzbl	3(%rsi), %edx
	jmp	5f
.Lpf_pal:
	movl	%eax, %edi
	movq	88(%rsp), %rcx
	cmpq	$0, 80(%rsp)
	je	2f
	cmpq	%rcx, %rdi
	jae	2f
	movq	80(%rsp), %rcx
	movzbl	(%rcx,%rdi), %edx
2:	leaq	(%rdi,%rdi,2), %rcx
	xorl	%eax, %eax
	leaq	2(%rcx), %r10
	cmpq	$0, 64(%rsp)
	je	5f
	cmpq	72(%rsp), %r10
	jae	5f
	addq	64(%rsp), %rcx
	movzbl	(%rcx), %eax
	shll	$8, %eax
	movb	1(%rcx), %al
	shll	$8, %eax
	movb	2(%rcx), %al
5:	shll	$24, %edx
	orl	%edx, %eax
	movl	%eax, (%r14)
	addq	$4, %r14
	movl	56(%rsp), %eax
	addq	%rax, %rsi
	decl	%r9d
	jne	.Lpf_cpx
	decl	%r8d
	jne	.Lpf_crow
.Lpf_no:
	movq	(%rsp), %rdi
	call	free@PLT
	movq	16(%rsp), %rdi
	call	free@PLT
	movq	32(%rsp), %rdi
	call	free@PLT
	movq	96(%rsp), %rdi
	addq	$136, %rsp
	popq	%r15
	popq	%r13
	popq	%r12
	popq	%rbp
	jmp	sp_int

/* px_image(s, img, x, y, w, h): each pixel is the average of the part of the picture under
 * it when shrinking, and a mix of the four nearest when growing: both are the box filter */
	.globl	h_px_image
h_px_image:
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r15
	subq	$152, %rsp
	leaq	pn_sig(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	/* 0 s 8 img 16 x 24 y 32 w 40 h · 48 step x 56 step y (16.16) 64 row 72 col
	 * 80 sy0 88 sy1 96 sx0 104 sx1 112.. sums a r g b 144 weight */
	movq	(%rsp), %rbx
	movq	8(%rsp), %r14
	movsd	32(%rbx), %xmm7
	movl	$16, %eax
1:	cvtsi2sdq	(%rsp,%rax), %xmm0	/* x and y, then w and h by their far side */
	cvtsi2sdq	16(%rsp,%rax), %xmm1
	addsd	%xmm0, %xmm1
	mulsd	%xmm7, %xmm0
	mulsd	%xmm7, %xmm1
	cvtsd2si	%xmm0, %rcx
	cvtsd2si	%xmm1, %rdx
	subq	%rcx, %rdx
	movq	%rcx, (%rsp,%rax)
	movq	%rdx, 16(%rsp,%rax)
	addl	$8, %eax
	cmpl	$32, %eax
	jb	1b
	cmpq	$0, 32(%rsp)
	jle	9f
	cmpq	$0, 40(%rsp)
	jle	9f
	testq	%r14, %r14
	je	9f
	movslq	(%r14), %rax
	shlq	$16, %rax
	cqto
	idivq	32(%rsp)
	movq	%rax, 48(%rsp)
	movslq	4(%r14), %rax
	shlq	$16, %rax
	cqto
	idivq	40(%rsp)
	movq	%rax, 56(%rsp)
	movq	$0, 64(%rsp)
.Lpi_row:
	movq	64(%rsp), %rax
	cmpq	40(%rsp), %rax
	jge	9f
	movq	%rax, %rcx
	addq	24(%rsp), %rcx
	movslq	S_CLIP+4(%rbx), %rdx
	cmpq	%rdx, %rcx
	jl	.Lpi_rnext
	movslq	S_CLIP+12(%rbx), %rdx
	cmpq	%rdx, %rcx
	jge	9f
	imulq	56(%rsp), %rax
	movq	%rax, 80(%rsp)
	addq	56(%rsp), %rax
	movq	%rax, 88(%rsp)
	movq	$0, 72(%rsp)
.Lpi_col:
	movq	72(%rsp), %rax
	cmpq	32(%rsp), %rax
	jge	.Lpi_rnext
	movq	%rax, %rcx
	addq	16(%rsp), %rcx
	movslq	S_CLIP(%rbx), %rdx
	cmpq	%rdx, %rcx
	jl	.Lpi_cnext
	movslq	S_CLIP+8(%rbx), %rdx
	cmpq	%rdx, %rcx
	jge	.Lpi_rnext
	imulq	48(%rsp), %rax
	movq	%rax, 96(%rsp)
	addq	48(%rsp), %rax
	movq	%rax, 104(%rsp)
	xorl	%eax, %eax
	movq	%rax, 112(%rsp)
	movq	%rax, 120(%rsp)
	movq	%rax, 128(%rsp)
	movq	%rax, 136(%rsp)
	movq	%rax, 144(%rsp)
	movq	80(%rsp), %r8			/* y inside the picture, 16.16 */
1:	cmpq	88(%rsp), %r8
	jge	4f
	movq	%r8, %r12
	sarq	$16, %r12
	movslq	4(%r14), %rax
	cmpq	%rax, %r12
	jge	4f
	leaq	1(%r12), %r9			/* how much of this row counts */
	shlq	$16, %r9
	cmpq	88(%rsp), %r9
	jle	11f
	movq	88(%rsp), %r9
11:	movq	%r9, %r13			/* next y */
	subq	%r8, %r9
	movq	96(%rsp), %r10
2:	cmpq	104(%rsp), %r10
	jge	3f
	movq	%r10, %rsi
	sarq	$16, %rsi
	movslq	(%r14), %rax
	cmpq	%rax, %rsi
	jge	3f
	leaq	1(%rsi), %r11
	shlq	$16, %r11
	cmpq	104(%rsp), %r11
	jle	21f
	movq	104(%rsp), %r11
21:	movq	%r11, %r15
	subq	%r10, %r11
	imulq	%r9, %r11
	shrq	$16, %r11			/* weight, 1.0 = 65536 */
	addq	%r11, 144(%rsp)
	imulq	%r12, %rax
	addq	%rsi, %rax
	movq	S_DATA(%r14), %rcx
	movl	(%rcx,%rax,4), %eax
	movl	%eax, %ecx
	shrl	$24, %ecx
	imulq	%rcx, %r11			/* colours count by their alpha */
	addq	%r11, 112(%rsp)
	movzbl	%al, %ecx
	imulq	%r11, %rcx
	addq	%rcx, 136(%rsp)
	movzbl	%ah, %ecx
	imulq	%r11, %rcx
	addq	%rcx, 128(%rsp)
	shrl	$16, %eax
	movzbl	%al, %ecx
	imulq	%r11, %rcx
	addq	%rcx, 120(%rsp)
	movq	%r15, %r10
	jmp	2b
3:	movq	%r13, %r8
	jmp	1b
4:	movq	112(%rsp), %rcx
	testq	%rcx, %rcx
	je	.Lpi_cnext
	xorl	%r8d, %r8d
	movq	120(%rsp), %rax
	xorl	%edx, %edx
	divq	%rcx
	movl	%eax, %r8d
	shll	$8, %r8d
	movq	128(%rsp), %rax
	xorl	%edx, %edx
	divq	%rcx
	orl	%eax, %r8d
	shll	$8, %r8d
	movq	136(%rsp), %rax
	xorl	%edx, %edx
	divq	%rcx
	orl	%eax, %r8d
	movq	%rcx, %rax
	xorl	%edx, %edx
	divq	144(%rsp)
	movl	%eax, %r9d			/* alpha 0..255 */
	movslq	(%rbx), %rax
	movq	64(%rsp), %rdi
	addq	24(%rsp), %rdi
	imulq	%rax, %rdi
	addq	72(%rsp), %rdi
	addq	16(%rsp), %rdi
	shlq	$2, %rdi
	addq	S_DATA(%rbx), %rdi
	movl	$1, %esi
	call	rs_span
.Lpi_cnext:
	incq	72(%rsp)
	jmp	.Lpi_col
.Lpi_rnext:
	incq	64(%rsp)
	jmp	.Lpi_row
9:	xorl	%edi, %edi
	addq	$152, %rsp
	popq	%r15
	popq	%r13
	popq	%r12
	popq	%rbp
	jmp	sp_int

	.section	.rodata
pn_rb:	.string	"rb"
pn_sig:	.string	"iiiiii"
pn_chan: .byte	1, 0, 3, 1, 2, 0, 4
pn_order: .byte	16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15
	.align	4
/* length and distance codes: base, extra bits */
pn_len:	.word	3,0, 4,0, 5,0, 6,0, 7,0, 8,0, 9,0, 10,0, 11,1, 13,1, 15,1, 17,1, 19,2, 23,2, 27,2, 31,2
	.word	35,3, 43,3, 51,3, 59,3, 67,4, 83,4, 99,4, 115,4, 131,5, 163,5, 195,5, 227,5, 258,0
pn_dist: .word	1,0, 2,0, 3,0, 4,0, 5,1, 7,1, 9,2, 13,2, 17,3, 25,3, 33,4, 49,4, 65,5, 97,5, 129,6, 193,6
	.word	257,7, 385,7, 513,8, 769,8, 1025,9, 1537,9, 2049,10, 3073,10, 4097,11, 6145,11
	.word	8193,12, 12289,12, 16385,13, 24577,13
	.globl	n_px_load, n_px_image
n_px_load: .string "px_load"
n_px_image: .string "px_image"
