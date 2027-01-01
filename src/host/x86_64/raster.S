/* raster.S — our own pixels: boxes, outlines, text. No graphics library.
 *
 * A surface is a block of memory: w:i32 h:i32 · clip x0 y0 x1 y1:i32 · data ptr at 24 ·
 * one 32-bit word per pixel, 0xXXRRGGBB, rows top to bottom without padding.
 * A scale at 32 multiplies positions and sizes when drawing, so programs count in units
 * that look the same on every screen (px_scale). px_clip always counts in pixels.
 * Colours are 0xAARRGGBB. Coordinates are Float (Int is accepted), so motion is smooth.
 *
 *   px_new(w, h) > I        px_free(s)       px_data(s) > I
 *   px_scale(s, percent)                     100 is one pixel per unit
 *   px_clip(s, x, y, w, h)                   integers, cut to the surface
 *   px_box(s, x, y, w, h, r, colour)         filled, round corners, antialiased
 *   px_ring(s, x, y, w, h, r, lw, colour)    outline of width lw, inside the box
 *   px_line(s, x0, y0, x1, y1, width, colour)  round ends
 *   px_at(s, x, y) > I                       0xRRGGBB
 *   px_copy(to, from)                        px_fade(s, before, k)  back toward `before`
 *   px_sync(s, seen) > I                     rows that changed: first * 65536 + end, or -1
 *   px_save(s, path) > I                     a PNG file
 *   px_text(s, font, x, y, text, colour) > I draws from the font cache. Returns the width
 *                                            in 1/64 px, or -codepoint when one is missing
 *                                            (then nothing was drawn). s = 0 only measures
 *   px_glyph(font, cp, mask, w, h, ox, oy, advance64)      add one to the cache
 *   ol_new(w, h) > I        ol_line(o, x0, y0, x1, y1)     glyph outline accumulator
 *   ol_quad(o, x0, y0, cx, cy, x1, y1)       ol_mask(o) > I  coverage; frees o
 *   mem_be(ptr, off, size) > I               big-endian (font files); size 1 to 8, never < 0 up to 7
 *   mem_le(ptr, off, size) > I               little-endian, the same sizes
 *   mem_put_be(ptr, off, size, v) > I        writes v, highest byte first; gives ptr
 *   mem_put_le(ptr, off, size, v) > I        writes v, lowest byte first; gives ptr
 *   name_id(s) > I   name_of(id) > S         the same small number for the same text
 *   mem_ints(ptr, off, a, b...)               mem_count(ptr, n, byte) > I
 *   mem_nth(ptr, n, byte, k) > I             offset after the k-th one
 *   mem_lex(ptr, n, out, words)              a class per byte, for colouring code
 *   str_chr(codepoint) > S
 *   str_packed(s, i) > I      character at byte i: codepoint * 8 + bytes, 0 at the end
 */
	.section	.note.GNU-stack,"",@progbits
	.set	S_CLIP, 8
	.set	S_DATA, 24
	.set	S_SCALE, 32			/* screen pixels per unit, Float */
	.set	S_SIZE, 40
	.set	CACHE, 4096			/* glyphs per font block, power of two */
	.text

/* blend colour r8d with alpha r9d (0..255) onto (%rdi). Clobbers eax ecx edx. */
	.macro	BLEND
	movl	(%rdi), %eax
	movl	%eax, %ecx
	andl	$0xff00ff, %eax
	andl	$0x00ff00, %ecx
	movl	%r8d, %edx
	andl	$0xff00ff, %edx
	subl	%eax, %edx
	imull	%r10d, %edx			/* r10d = alpha scaled to 0..256 */
	sarl	$8, %edx
	addl	%edx, %eax
	andl	$0xff00ff, %eax
	movl	%r8d, %edx
	andl	$0x00ff00, %edx
	subl	%ecx, %edx
	imull	%r10d, %edx
	sarl	$8, %edx
	addl	%edx, %ecx
	andl	$0x00ff00, %ecx
	orl	%ecx, %eax
	movl	%eax, (%rdi)
	.endm

/* rdi=signature "iifs" rsi=out: evaluate all arguments. i Int, f Float or Int, s Str */
	.globl	rs_args
	.type	rs_args, @function
rs_args:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r14
	pushq	%r15
	pushq	%rdi
	subq	$48, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r15
	call	strlen@PLT
	movl	%eax, %edi
	call	sp_need				/* while r14 is the name still */
	movq	%r15, %r14
	xorl	%r15d, %r15d
1:	cmpb	$0, (%rbx)
	je	9f
	movl	%r15d, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	(%rsp), %eax
	movq	8(%rsp), %rcx
	movzbl	(%rbx), %edx
	cmpb	$'s', %dl
	je	3f
	cmpb	$'f', %dl
	je	2f
	cmpl	$1, %eax
	je	4f
	jmp	.Lrs_bad
2:	cmpl	$5, %eax
	je	4f
	cmpl	$1, %eax
	jne	.Lrs_bad
	cvtsi2sdq	%rcx, %xmm0
	movq	%xmm0, %rcx
	jmp	4f
3:	cmpl	$2, %eax
	jne	.Lrs_bad
	movq	16(%rsp), %rcx
4:	movq	%rcx, (%r14,%r15,8)
	incq	%r15
	incq	%rbx
	jmp	1b
9:	leaq	-24(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%rbx
	popq	%rbp
	ret
.Lrs_bad:
	movzbl	(%rbx), %eax
	leaq	w_i(%rip), %rsi
	cmpl	$'s', %eax
	jne	1f
	leaq	w_s(%rip), %rsi
1:	cmpl	$'f', %eax
	jne	1f
	leaq	w_n(%rip), %rsi
1:	jmp	sp_wrong
	.size	rs_args, .-rs_args

	.globl	h_px_new
h_px_new:
	subq	$24, %rsp
	leaq	r_ii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rax
	movq	8(%rsp), %rcx
	leaq	-1(%rax), %rdx
	cmpq	$16383, %rdx
	ja	.Lrs_size
	leaq	-1(%rcx), %rdx
	cmpq	$16383, %rdx
	ja	.Lrs_size
	imulq	%rax, %rcx
	leaq	4(%rcx), %rdi
	movl	$4, %esi
	call	calloc@PLT
	movq	%rax, %rbx
	movl	$1, %edi
	movl	$S_SIZE, %esi
	call	calloc@PLT
	movq	(%rsp), %rdx
	movq	8(%rsp), %rcx
	movl	%edx, (%rax)
	movl	%ecx, 4(%rax)
	movl	%edx, S_CLIP+8(%rax)
	movl	%ecx, S_CLIP+12(%rax)
	movq	%rbx, S_DATA(%rax)
	movsd	r_one(%rip), %xmm0
	movsd	%xmm0, S_SCALE(%rax)
	movq	%rax, %rdi
	addq	$24, %rsp
	jmp	sp_int
.Lrs_size:
	leaq	r_size(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_px_free
h_px_free:
	subq	$8, %rsp
	leaq	r_i(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx
	movq	S_DATA(%rbx), %rdi
	call	free@PLT
	movq	%rbx, %rdi
	call	free@PLT
.Lrs_zero:
	xorl	%edi, %edi
	addq	$8, %rsp
	jmp	sp_int

	.globl	h_px_scale
h_px_scale:
	subq	$24, %rsp
	leaq	r_ii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rax
	cvtsi2sdq	8(%rsp), %xmm0
	divsd	r_100(%rip), %xmm0
	movsd	%xmm0, S_SCALE(%rax)
	xorl	%edi, %edi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_px_data
h_px_data:
	subq	$8, %rsp
	leaq	r_i(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rax
	movq	S_DATA(%rax), %rdi
	addq	$8, %rsp
	jmp	sp_int

/* px_sync(s, seen) > I: copy the rows that differ into `seen` (same size).
 * Returns first * 65536 + last + 1, or -1 when nothing changed. */
	.globl	h_px_sync
h_px_sync:
	pushq	%rbp
	subq	$48, %rsp
	leaq	r_ii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rax
	movq	8(%rsp), %rcx
	movslq	(%rax), %rbx
	shlq	$2, %rbx			/* bytes per row */
	movslq	4(%rax), %rbp			/* rows */
	movq	S_DATA(%rax), %r14
	movq	S_DATA(%rcx), %rcx
	movq	%rcx, 16(%rsp)
	movq	$0, 24(%rsp)
1:	cmpq	%rbp, 24(%rsp)
	jge	8f
	movq	24(%rsp), %rax
	imulq	%rbx, %rax
	leaq	(%r14,%rax), %rdi
	movq	16(%rsp), %rsi
	addq	%rax, %rsi
	movq	%rbx, %rdx
	call	memcmp@PLT
	testl	%eax, %eax
	jne	2f
	incq	24(%rsp)
	jmp	1b
2:	leaq	-1(%rbp), %rax
	imulq	%rbx, %rax
	leaq	(%r14,%rax), %rdi
	movq	16(%rsp), %rsi
	addq	%rax, %rsi
	movq	%rbx, %rdx
	call	memcmp@PLT
	testl	%eax, %eax
	jne	3f
	decq	%rbp
	jmp	2b
3:	movq	24(%rsp), %rax
	movq	%rbp, %rdx
	subq	%rax, %rdx
	imulq	%rbx, %rdx
	imulq	%rbx, %rax
	leaq	(%r14,%rax), %rsi
	movq	16(%rsp), %rdi
	addq	%rax, %rdi
	call	memcpy@PLT
	movq	24(%rsp), %rdi
	shlq	$16, %rdi
	addq	%rbp, %rdi
	jmp	9f
8:	movq	$-1, %rdi
9:	addq	$48, %rsp
	popq	%rbp
	jmp	sp_int

/* px_save(s, path) > I: a PNG file. 0 when written. Runs of one colour are packed */
	.globl	h_px_save
h_px_save:
	pushq	%rbp
	subq	$80, %rsp
	leaq	r_is(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	8(%rsp), %rdi
	leaq	r_wb(%rip), %rsi
	call	fopen@PLT
	movq	%rax, 16(%rsp)
	testq	%rax, %rax
	je	.Lpg_no
	/* worst case is 9 bits for every byte */
	movq	(%rsp), %rbx
	movslq	(%rbx), %rax
	movslq	4(%rbx), %rcx
	imulq	%rcx, %rax
	leaq	(%rcx,%rax,4), %rdi
	addq	$128, %rdi
	call	malloc@PLT
	movq	%rax, 24(%rsp)
	movq	%rax, %rbp
	/* signature and header chunk */
	movabsq	$0x0a1a0a0d474e5089, %rcx
	movq	%rcx, (%rbp)
	movl	$0x0d000000, 8(%rbp)
	movl	$0x52444849, 12(%rbp)
	movl	(%rbx), %ecx
	bswapl	%ecx
	movl	%ecx, 16(%rbp)
	movl	4(%rbx), %ecx
	bswapl	%ecx
	movl	%ecx, 20(%rbp)
	movl	$0x00000208, 24(%rbp)
	movb	$0, 28(%rbp)
	leaq	12(%rbp), %rdi
	movl	$17, %esi
	call	rs_crc
	bswapl	%eax
	movl	%eax, 29(%rbp)
	movl	$0x54414449, 37(%rbp)
	movw	$0x0178, 41(%rbp)
	leaq	43(%rbp), %rdi			/* output */
	/* r10 = bits waiting, r11d = how many; one block, fixed codes */
	movl	$3, %r10d
	movl	$3, %r11d
	movl	$1, 32(%rsp)			/* adler a, b */
	movl	$0, 36(%rsp)
	movq	S_DATA(%rbx), %r14
	movl	$0, 40(%rsp)			/* row */
1:	movl	40(%rsp), %eax
	cmpl	4(%rbx), %eax
	jge	7f
	xorl	%eax, %eax
	call	rs_lit				/* filter: none */
	xorl	%ebp, %ebp			/* column */
2:	cmpl	(%rbx), %ebp
	jge	6f
	testl	%ebp, %ebp
	je	4f
	movl	-4(%r14), %eax			/* a run of the pixel before? */
	andl	$0xffffff, %eax
	xorl	%r8d, %r8d
3:	leal	(%rbp,%r8), %ecx
	cmpl	(%rbx), %ecx
	jge	31f
	movslq	%r8d, %rcx
	movl	(%r14,%rcx,4), %ecx
	andl	$0xffffff, %ecx
	cmpl	%eax, %ecx
	jne	31f
	incl	%r8d
	jmp	3b
31:	testl	%r8d, %r8d
	je	4f
	addl	%r8d, %ebp
	movl	%r8d, %r9d
	movl	-4(%r14), %esi
32:	movl	%esi, %eax			/* the checksum still sees every byte */
	shrl	$16, %eax
	call	rs_adler
	movl	%esi, %eax
	shrl	$8, %eax
	call	rs_adler
	movl	%esi, %eax
	call	rs_adler
	addq	$4, %r14
	decl	%r9d
	jne	32b
	leaq	r_runs(%rip), %r9
33:	cmpl	(%r9), %r8d
	jae	34f
	addq	$12, %r9
	jmp	33b
34:	subl	(%r9), %r8d
	movl	4(%r9), %eax
	movl	8(%r9), %ecx
	call	rs_bits
	testl	%r8d, %r8d
	jne	33b
	jmp	2b
4:	movzbl	2(%r14), %eax
	call	rs_lit
	movzbl	1(%r14), %eax
	call	rs_lit
	movzbl	(%r14), %eax
	call	rs_lit
	addq	$4, %r14
	incl	%ebp
	jmp	2b
6:	incl	40(%rsp)
	jmp	1b
7:	xorl	%eax, %eax			/* end of block, then to a whole byte */
	movl	$14, %ecx
	call	rs_bits
	movl	36(%rsp), %eax
	shll	$16, %eax
	orl	32(%rsp), %eax
	bswapl	%eax
	movl	%eax, (%rdi)
	addq	$4, %rdi
	movq	24(%rsp), %rbp
	leaq	37(%rbp), %rsi
	movq	%rdi, %rbx
	subq	%rsi, %rbx			/* type + data */
	leaq	-4(%rbx), %rax
	bswapl	%eax
	movl	%eax, 33(%rbp)
	movq	%rsi, %rdi
	movq	%rbx, %rsi
	call	rs_crc
	bswapl	%eax
	leaq	37(%rbp,%rbx), %rcx
	movl	%eax, (%rcx)
	movl	$0, 4(%rcx)
	movl	$0x444e4549, 8(%rcx)
	movl	$0x826042ae, 12(%rcx)
	movq	%rbp, %rdi
	movl	$1, %esi
	leaq	53(%rbx), %rdx
	movq	16(%rsp), %rcx
	call	fwrite@PLT
	movq	%rbp, %rdi
	call	free@PLT
	movq	16(%rsp), %rdi
	call	fclose@PLT
	movslq	%eax, %rdi
	jmp	9f
.Lpg_no:
	movl	$1, %edi
9:	addq	$80, %rsp
	popq	%rbp
	jmp	sp_int

/* eax=byte: checksum. Its state is in the caller's frame (one return address deeper) */
	.type	rs_adler, @function
rs_adler:
	movzbl	%al, %eax
	addl	40(%rsp), %eax
	cmpl	$65521, %eax
	jb	1f
	subl	$65521, %eax
1:	movl	%eax, 40(%rsp)
	addl	44(%rsp), %eax
	cmpl	$65521, %eax
	jb	2f
	subl	$65521, %eax
2:	movl	%eax, 44(%rsp)
	ret
	.size	rs_adler, .-rs_adler

/* eax=byte: checksum and code. Fixed codes go out most significant bit first */
	.type	rs_lit, @function
rs_lit:
	movzbl	%al, %r8d
	movl	%r8d, %eax
	movzbl	%al, %eax
	addl	40(%rsp), %eax
	cmpl	$65521, %eax
	jb	1f
	subl	$65521, %eax
1:	movl	%eax, 40(%rsp)
	addl	44(%rsp), %eax
	cmpl	$65521, %eax
	jb	2f
	subl	$65521, %eax
2:	movl	%eax, 44(%rsp)
	movl	$8, %ecx
	leal	0x30(%r8), %edx
	cmpl	$144, %r8d
	jb	3f
	movl	$9, %ecx
	leal	0x100(%r8), %edx		/* 0x190 + byte - 144 */
3:	xorl	%eax, %eax
	movl	%ecx, %r9d
4:	shrl	$1, %edx
	adcl	%eax, %eax
	decl	%r9d
	jne	4b
	/* falls into rs_bits */
/* eax=bits ecx=how many, first bit lowest */
rs_bits:
	pushq	%rcx
	movl	%ecx, %edx
	movl	%r11d, %ecx
	shlq	%cl, %rax
	orq	%rax, %r10
	addl	%edx, %r11d
1:	cmpl	$8, %r11d
	jb	2f
	movb	%r10b, (%rdi)
	incq	%rdi
	shrq	$8, %r10
	subl	$8, %r11d
	jmp	1b
2:	popq	%rcx
	ret
	.size	rs_lit, .-rs_lit

/* rdi=bytes rsi=count → eax=CRC-32, four bits at a time */
	.type	rs_crc, @function
rs_crc:
	movl	$-1, %eax
	leaq	r_crc(%rip), %r8
1:	testq	%rsi, %rsi
	je	2f
	movzbl	(%rdi), %ecx
	xorl	%ecx, %eax
	movl	%eax, %ecx
	andl	$15, %ecx
	shrl	$4, %eax
	xorl	(%r8,%rcx,4), %eax
	movl	%eax, %ecx
	andl	$15, %ecx
	shrl	$4, %eax
	xorl	(%r8,%rcx,4), %eax
	incq	%rdi
	decq	%rsi
	jmp	1b
2:	notl	%eax
	ret
	.size	rs_crc, .-rs_crc

/* px_copy(to, from): same size */
	.globl	h_px_copy
h_px_copy:
	subq	$24, %rsp
	leaq	r_ii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rax
	movq	8(%rsp), %rcx
	movslq	(%rax), %rdx
	movslq	4(%rax), %rdi
	imulq	%rdi, %rdx
	shlq	$2, %rdx
	movq	S_DATA(%rax), %rdi
	movq	S_DATA(%rcx), %rsi
	call	memcpy@PLT
	xorl	%edi, %edi
	addq	$24, %rsp
	jmp	sp_int

/* px_fade(s, before, k): s = before + (s - before) * k / 256, inside the clip */
	.globl	h_px_fade
h_px_fade:
	subq	$40, %rsp
	leaq	r_iii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx
	movq	8(%rsp), %rcx
	movl	16(%rsp), %eax
	pxor	%xmm7, %xmm7
	movd	%eax, %xmm2
	pshuflw	$0, %xmm2, %xmm2
	pshufd	$0, %xmm2, %xmm2
	movl	$256, %edx
	subl	%eax, %edx
	movd	%edx, %xmm3
	pshuflw	$0, %xmm3, %xmm3
	pshufd	$0, %xmm3, %xmm3
	movl	S_CLIP+4(%rbx), %r8d		/* row */
1:	cmpl	S_CLIP+12(%rbx), %r8d
	jge	9f
	movl	(%rbx), %eax
	imull	%r8d, %eax
	addl	S_CLIP(%rbx), %eax
	cltq
	movq	S_DATA(%rbx), %rdi
	leaq	(%rdi,%rax,4), %rdi
	movq	S_DATA(%rcx), %rsi
	leaq	(%rsi,%rax,4), %rsi
	movl	S_CLIP+8(%rbx), %edx
	subl	S_CLIP(%rbx), %edx
2:	testl	%edx, %edx
	jle	3f
	movd	(%rdi), %xmm0
	movd	(%rsi), %xmm1
	cmpl	$2, %edx
	jl	21f
	movq	(%rdi), %xmm0
	movq	(%rsi), %xmm1
21:	punpcklbw %xmm7, %xmm0
	punpcklbw %xmm7, %xmm1
	pmullw	%xmm2, %xmm0
	pmullw	%xmm3, %xmm1
	paddw	%xmm1, %xmm0
	psrlw	$8, %xmm0
	packuswb %xmm0, %xmm0
	cmpl	$2, %edx
	jl	22f
	movq	%xmm0, (%rdi)
	addq	$8, %rdi
	addq	$8, %rsi
	subl	$2, %edx
	jmp	2b
22:	movd	%xmm0, (%rdi)
3:	incl	%r8d
	jmp	1b
9:	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_int

/* px_line(s, x0, y0, x1, y1, width, colour): round ends, antialiased */
	.globl	h_px_line
h_px_line:
	pushq	%rbp
	subq	$96, %rsp
	leaq	r_box(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	/* 0 s 8 x0 16 y0 24 x1 32 y1 40 width 48 colour · 56 reach 64 1/len2 72 alpha 80 yend */
	movq	(%rsp), %rbx
	movl	48(%rsp), %r8d
	movl	%r8d, %eax
	shrl	$24, %eax
	je	9f
	cvtsi2sdl	%eax, %xmm0
	movsd	%xmm0, 72(%rsp)
	movsd	S_SCALE(%rbx), %xmm7
	movl	$8, %eax
1:	movsd	(%rsp,%rax), %xmm0
	mulsd	%xmm7, %xmm0
	movsd	%xmm0, (%rsp,%rax)
	addl	$8, %eax
	cmpl	$48, %eax
	jb	1b
	movsd	40(%rsp), %xmm0
	mulsd	r_half(%rip), %xmm0
	addsd	r_half(%rip), %xmm0
	movsd	%xmm0, 56(%rsp)
	movsd	24(%rsp), %xmm10
	subsd	8(%rsp), %xmm10			/* dx */
	movsd	32(%rsp), %xmm11
	subsd	16(%rsp), %xmm11		/* dy */
	movapd	%xmm10, %xmm0
	mulsd	%xmm0, %xmm0
	movapd	%xmm11, %xmm1
	mulsd	%xmm1, %xmm1
	addsd	%xmm1, %xmm0
	xorpd	%xmm12, %xmm12			/* 1/len2, 0 for a point */
	comisd	%xmm12, %xmm0
	jbe	1f
	movsd	r_one(%rip), %xmm12
	divsd	%xmm0, %xmm12
1:	movsd	16(%rsp), %xmm0
	minsd	32(%rsp), %xmm0
	subsd	56(%rsp), %xmm0
	call	.Lsh_floor0
	movl	%eax, %ebp
	movsd	16(%rsp), %xmm0
	maxsd	32(%rsp), %xmm0
	addsd	56(%rsp), %xmm0
	call	.Lsh_ceil0
	cmpl	S_CLIP+12(%rbx), %eax
	jle	2f
	movl	S_CLIP+12(%rbx), %eax
2:	movl	%eax, 80(%rsp)
	cmpl	S_CLIP+4(%rbx), %ebp
	jge	3f
	movl	S_CLIP+4(%rbx), %ebp
3:	cmpl	80(%rsp), %ebp
	jge	9f
	cvtsi2sdl	%ebp, %xmm13
	addsd	r_half(%rip), %xmm13
	subsd	16(%rsp), %xmm13		/* py */
	/* the part of the segment near this row gives the columns to look at */
	xorpd	%xmm0, %xmm0
	movsd	r_one(%rip), %xmm1
	movapd	%xmm11, %xmm2
	andpd	r_abs(%rip), %xmm2
	comisd	r_half(%rip), %xmm2
	jbe	4f
	movapd	%xmm13, %xmm2
	subsd	56(%rsp), %xmm2
	divsd	%xmm11, %xmm2
	movapd	%xmm13, %xmm3
	addsd	56(%rsp), %xmm3
	divsd	%xmm11, %xmm3
	movapd	%xmm2, %xmm4
	minsd	%xmm3, %xmm4
	maxsd	%xmm3, %xmm2
	maxsd	%xmm4, %xmm0
	minsd	%xmm2, %xmm1
4:	mulsd	%xmm10, %xmm0
	mulsd	%xmm10, %xmm1
	movapd	%xmm0, %xmm5
	minsd	%xmm1, %xmm0
	maxsd	%xmm5, %xmm1
	addsd	8(%rsp), %xmm0
	addsd	8(%rsp), %xmm1
	subsd	56(%rsp), %xmm0
	addsd	56(%rsp), %xmm1
	movapd	%xmm1, %xmm9
	call	.Lsh_floor0
	movl	%eax, %esi
	movapd	%xmm9, %xmm0
	call	.Lsh_ceil0
	movl	%eax, %r9d
	cmpl	S_CLIP(%rbx), %esi
	jge	5f
	movl	S_CLIP(%rbx), %esi
5:	cmpl	S_CLIP+8(%rbx), %r9d
	jle	6f
	movl	S_CLIP+8(%rbx), %r9d
6:	movl	(%rbx), %eax
	imull	%ebp, %eax
	addl	%esi, %eax
	cltq
	movq	S_DATA(%rbx), %rdi
	leaq	(%rdi,%rax,4), %rdi
7:	cmpl	%r9d, %esi
	jge	8f
	cvtsi2sdl	%esi, %xmm0
	addsd	r_half(%rip), %xmm0
	subsd	8(%rsp), %xmm0			/* px */
	movapd	%xmm0, %xmm1
	mulsd	%xmm10, %xmm1
	movapd	%xmm13, %xmm2
	mulsd	%xmm11, %xmm2
	addsd	%xmm2, %xmm1
	mulsd	%xmm12, %xmm1
	xorpd	%xmm3, %xmm3
	maxsd	%xmm3, %xmm1
	minsd	r_one(%rip), %xmm1		/* nearest point of the segment */
	movapd	%xmm1, %xmm2
	mulsd	%xmm10, %xmm1
	subsd	%xmm1, %xmm0
	mulsd	%xmm11, %xmm2
	movapd	%xmm13, %xmm4
	subsd	%xmm2, %xmm4
	mulsd	%xmm0, %xmm0
	mulsd	%xmm4, %xmm4
	addsd	%xmm4, %xmm0
	sqrtsd	%xmm0, %xmm0
	movsd	56(%rsp), %xmm1
	subsd	%xmm0, %xmm1
	maxsd	%xmm3, %xmm1
	minsd	r_one(%rip), %xmm1
	mulsd	72(%rsp), %xmm1
	cvtsd2sil	%xmm1, %r10d
	testl	%r10d, %r10d
	je	71f
	movl	%r10d, %eax
	shrl	$7, %eax
	addl	%eax, %r10d
	BLEND
71:	addq	$4, %rdi
	incl	%esi
	jmp	7b
8:	incl	%ebp
	jmp	3b
9:	xorl	%edi, %edi
	addq	$96, %rsp
	popq	%rbp
	jmp	sp_int

/* px_at(s, x, y) > I: 0xRRGGBB, -1 outside */
	.globl	h_px_at
h_px_at:
	subq	$24, %rsp
	leaq	r_iii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rax
	movl	8(%rsp), %ecx
	movl	16(%rsp), %edx
	movq	$-1, %rdi
	cmpl	(%rax), %ecx
	jae	1f
	cmpl	4(%rax), %edx
	jae	1f
	imull	(%rax), %edx
	addl	%ecx, %edx
	movq	S_DATA(%rax), %rax
	movl	(%rax,%rdx,4), %edi
	andl	$0xffffff, %edi
1:	addq	$24, %rsp
	jmp	sp_int

/* ---- small tables ------------------------------------------------------------ */

/* name_id(s) > I: the same small number for the same text, from 1. name_of(id) > S */
	.globl	h_name_id
h_name_id:
	pushq	%rbp
	subq	$16, %rsp
	leaq	r_s(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %r14
	movl	$0x811c9dc5, %eax
	movq	%r14, %rcx
1:	movzbl	(%rcx), %edx
	testl	%edx, %edx
	je	2f
	xorl	%edx, %eax
	imull	$0x01000193, %eax, %eax
	incq	%rcx
	jmp	1b
2:	movl	%eax, %edx
	shrl	$13, %edx
	xorl	%edx, %eax
	andl	$8191, %eax
	leaq	nm_heads(%rip), %rcx
	leaq	(%rcx,%rax,8), %rbp
	movq	(%rbp), %rbx
3:	testq	%rbx, %rbx
	je	4f
	leaq	16(%rbx), %rdi
	movq	%r14, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	6f
	movq	(%rbx), %rbx
	jmp	3b
4:	movq	%r14, %rdi
	call	strlen@PLT
	leaq	17(%rax), %rdi
	call	malloc@PLT
	movq	%rax, %rbx
	movq	(%rbp), %rcx
	movq	%rcx, (%rbx)
	movq	%rbx, (%rbp)
	leaq	16(%rbx), %rdi
	movq	%r14, %rsi
	call	strcpy@PLT
	movl	nm_n(%rip), %eax
	incl	%eax
	movl	%eax, nm_n(%rip)
	movl	%eax, 8(%rbx)
	cmpl	nm_cap(%rip), %eax
	jb	5f
	movl	nm_cap(%rip), %esi
	leal	1024(%rsi,%rsi), %esi
	movl	%esi, nm_cap(%rip)
	shlq	$3, %rsi
	movq	nm_all(%rip), %rdi
	call	realloc@PLT
	movq	%rax, nm_all(%rip)
5:	movslq	8(%rbx), %rax
	movq	nm_all(%rip), %rcx
	movq	%rbx, (%rcx,%rax,8)
6:	movslq	8(%rbx), %rdi
	addq	$16, %rsp
	popq	%rbp
	jmp	sp_int

	.globl	h_name_of
h_name_of:
	subq	$8, %rsp
	leaq	r_i(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rax
	leaq	r_none(%rip), %rdi
	leaq	-1(%rax), %rcx
	movslq	nm_n(%rip), %rdx
	cmpq	%rdx, %rcx
	jae	1f
	movq	nm_all(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	addq	$16, %rdi
1:	addq	$8, %rsp
	jmp	sp_str

/* mem_ints(ptr, off, a, b, ...): integers of 8 bytes one after another */
	.globl	h_mem_ints
h_mem_ints:
	pushq	%rbp
	subq	$48, %rsp
	xorl	%edi, %edi
	call	2f
	movq	%rax, %r14
	movl	$1, %edi
	call	2f
	addq	%rax, %r14
	movl	$2, %ebp
1:	cmpl	%r12d, %ebp
	jge	9f
	movl	%ebp, %edi
	call	2f
	movq	%rax, (%r14)
	addq	$8, %r14
	incl	%ebp
	jmp	1b
9:	xorl	%edi, %edi
	addq	$48, %rsp
	popq	%rbp
	jmp	sp_int
2:	movl	%edi, %ebx			/* edi=index → rax=Int */
	subq	$8, %rsp
	leaq	16(%rsp), %rdx
	call	sp_eval
	addq	$8, %rsp
	cmpl	$1, 8(%rsp)
	jne	3f
	movq	16(%rsp), %rax
	ret
3:	leaq	w_i(%rip), %rsi
	jmp	sp_wrong

/* mem_count(ptr, n, byte) > I       mem_nth(ptr, n, byte, k) > I: offset after the
 * k-th one, 0 for k = 0, -1 when there are fewer */
	.globl	h_mem_count
h_mem_count:
	subq	$24, %rsp
	leaq	r_iii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rsi
	movq	8(%rsp), %rcx
	movb	16(%rsp), %dl
	xorl	%edi, %edi
1:	testq	%rcx, %rcx
	jle	2f
	xorl	%eax, %eax
	cmpb	(%rsi), %dl
	sete	%al
	addq	%rax, %rdi
	incq	%rsi
	decq	%rcx
	jmp	1b
2:	addq	$24, %rsp
	jmp	sp_int

/* mem_words(ptr, n) > I: runs of bytes above a space */
	.globl	h_mem_words
h_mem_words:
	subq	$24, %rsp
	leaq	r_ii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rsi
	movq	8(%rsp), %rcx
	xorl	%edi, %edi
	movl	$1, %edx			/* the byte before was a blank */
1:	testq	%rcx, %rcx
	jle	2f
	xorl	%eax, %eax
	cmpb	$33, (%rsi)
	setb	%al
	xorl	$1, %eax
	andl	%eax, %edx			/* a word starts here */
	addq	%rdx, %rdi
	movl	%eax, %edx
	xorl	$1, %edx
	incq	%rsi
	decq	%rcx
	jmp	1b
2:	addq	$24, %rsp
	jmp	sp_int

	.globl	h_mem_nth
h_mem_nth:
	subq	$40, %rsp
	leaq	r_iiii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rsi
	movq	8(%rsp), %rcx
	movb	16(%rsp), %dl
	movq	24(%rsp), %r8
	xorl	%edi, %edi
1:	testq	%r8, %r8
	jle	3f
	cmpq	%rcx, %rdi
	jge	2f
	xorl	%eax, %eax
	cmpb	(%rsi,%rdi), %dl
	sete	%al
	subq	%rax, %r8
	incq	%rdi
	jmp	1b
2:	movq	$-1, %rdi
3:	addq	$40, %rsp
	jmp	sp_int

/* mem_lex(ptr, n, out, words): a class per byte for colouring code. 1 word of the list
 * (" select from ", lower case), 2 'text' or "text", 3 number, 4 -- or slash-star comment */
	.globl	h_mem_lex
h_mem_lex:
	pushq	%rbp
	subq	$80, %rsp
	leaq	r_iiis(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx			/* cursor */
	movq	8(%rsp), %rbp
	addq	%rbx, %rbp			/* end */
	movq	16(%rsp), %r14
	subq	%rbx, %r14			/* cursor + r14 = its class */
.Llx:	cmpq	%rbp, %rbx
	jge	.Llx_end
	movzbl	(%rbx), %eax
	leaq	1(%rbx), %rcx
	cmpb	$'-', %al
	je	.Llx_dash
	cmpb	$'/', %al
	je	.Llx_slash
	cmpb	$39, %al
	je	.Llx_text
	cmpb	$34, %al
	je	.Llx_text
	leal	-'0'(%rax), %edx
	cmpl	$9, %edx
	jbe	.Llx_num
	call	.Llx_letter
	je	.Llx_word
.Llx_plain:
	movb	$0, (%rbx,%r14)
	incq	%rbx
	jmp	.Llx
.Llx_dash:
	cmpq	%rbp, %rcx
	jge	.Llx_plain
	cmpb	$'-', (%rcx)
	jne	.Llx_plain
1:	cmpq	%rbp, %rbx
	jge	.Llx
	cmpb	$10, (%rbx)
	je	.Llx
	movb	$4, (%rbx,%r14)
	incq	%rbx
	jmp	1b
.Llx_slash:
	cmpq	%rbp, %rcx
	jge	.Llx_plain
	cmpb	$'*', (%rcx)
	jne	.Llx_plain
	movb	$4, (%rbx,%r14)
	movb	$4, (%rcx,%r14)
	addq	$2, %rbx
2:	cmpq	%rbp, %rbx
	jge	.Llx
	movb	$4, (%rbx,%r14)
	incq	%rbx
	cmpb	$'/', -1(%rbx)
	jne	2b
	cmpb	$'*', -2(%rbx)
	jne	2b
	jmp	.Llx
.Llx_text:
	movb	$2, (%rbx,%r14)
	incq	%rbx
3:	cmpq	%rbp, %rbx
	jge	.Llx
	movb	$2, (%rbx,%r14)
	incq	%rbx
	cmpb	-1(%rbx), %al
	jne	3b
	cmpq	%rbp, %rbx			/* doubled quote: still inside */
	jge	.Llx
	cmpb	(%rbx), %al
	jne	.Llx
	movb	$2, (%rbx,%r14)
	incq	%rbx
	jmp	3b
.Llx_num:
4:	movb	$3, (%rbx,%r14)
	incq	%rbx
	cmpq	%rbp, %rbx
	jge	.Llx
	movzbl	(%rbx), %eax
	cmpb	$'.', %al
	je	4b
	leal	-'0'(%rax), %edx
	cmpl	$9, %edx
	jbe	4b
	call	.Llx_letter
	je	4b
	jmp	.Llx
.Llx_word:
	movq	%rbx, 32(%rsp)
	movb	$32, 48(%rsp)
	movl	$1, %ecx
5:	movzbl	(%rbx), %eax
	leal	-'0'(%rax), %edx
	cmpl	$9, %edx
	jbe	6f
	call	.Llx_letter
	jne	7f
6:	leal	-'A'(%rax), %edx
	cmpl	$25, %edx
	ja	61f
	orl	$32, %eax
61:	cmpl	$22, %ecx
	ja	62f
	movb	%al, 48(%rsp,%rcx)
62:	incl	%ecx
	incq	%rbx
	cmpq	%rbp, %rbx
	jl	5b
7:	movb	$0, 47(%rsp)
	cmpl	$22, %ecx
	ja	8f
	movb	$32, 48(%rsp,%rcx)
	movb	$0, 49(%rsp,%rcx)
	movq	24(%rsp), %rdi
	leaq	48(%rsp), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	setne	47(%rsp)
8:	movzbl	47(%rsp), %eax
	movq	32(%rsp), %rcx
9:	movb	%al, (%rcx,%r14)
	incq	%rcx
	cmpq	%rbx, %rcx
	jl	9b
	jmp	.Llx
.Llx_end:
	xorl	%edi, %edi
	addq	$80, %rsp
	popq	%rbp
	jmp	sp_int
/* eax=byte: ZF set for a letter or _. Uses edx */
.Llx_letter:
	movl	%eax, %edx
	orl	$32, %edx
	subl	$'a', %edx
	cmpl	$25, %edx
	jbe	1f
	cmpl	$'_', %eax
	ret
1:	cmpl	%edx, %edx
	ret

	.local	nm_heads
	.pushsection .bss.zz,"aw",@nobits
	.balign	16
nm_heads:	.skip	65536	
	.popsection
	.local	nm_all
	.comm	nm_all, 8, 8
	.local	nm_n
	.comm	nm_n, 4, 4
	.local	nm_cap
	.comm	nm_cap, 4, 4

	.globl	h_px_clip
h_px_clip:
	subq	$40, %rsp
	leaq	r_iiiii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx
	movslq	(%rbx), %r8
	movslq	4(%rbx), %r9
	movq	8(%rsp), %rax			/* x0 x1 */
	movq	24(%rsp), %rcx
	addq	%rax, %rcx
	call	1f
	movl	%eax, S_CLIP(%rbx)
	movl	%ecx, S_CLIP+8(%rbx)
	movq	%r9, %r8
	movq	16(%rsp), %rax
	movq	32(%rsp), %rcx
	addq	%rax, %rcx
	call	1f
	movl	%eax, S_CLIP+4(%rbx)
	movl	%ecx, S_CLIP+12(%rbx)
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_int
1:	xorl	%edx, %edx			/* clamp rax, rcx to 0..r8, rcx >= rax */
	testq	%rax, %rax
	cmovs	%rdx, %rax
	testq	%rcx, %rcx
	cmovs	%rdx, %rcx
	cmpq	%r8, %rax
	cmovg	%r8, %rax
	cmpq	%r8, %rcx
	cmovg	%r8, %rcx
	cmpq	%rax, %rcx
	cmovl	%rax, %rcx
	ret


/* rdi=first pixel rsi=count r8d=colour r9d=alpha 0..255 */
	.globl	rs_span
	.type	rs_span, @function
rs_span:
	testq	%rsi, %rsi
	jle	9f
	cmpl	$255, %r9d
	jne	2f
	movl	%r8d, %eax
	movq	%rsi, %rcx
	rep stosl
	ret
2:	movl	%r9d, %r10d
	shrl	$7, %r10d
	addl	%r9d, %r10d
	/* four pixels at a time: d + (c - d) * a / 256 per channel */
	movd	%r8d, %xmm1
	pshufd	$0, %xmm1, %xmm1
	pxor	%xmm7, %xmm7
	punpcklbw %xmm7, %xmm1
	movd	%r10d, %xmm2
	pshuflw	$0, %xmm2, %xmm2
	pshufd	$0, %xmm2, %xmm2
	pmullw	%xmm2, %xmm1			/* c * a */
	movl	$256, %eax
	subl	%r10d, %eax
	movd	%eax, %xmm3
	pshuflw	$0, %xmm3, %xmm3
	pshufd	$0, %xmm3, %xmm3
3:	cmpq	$4, %rsi
	jl	4f
	movdqu	(%rdi), %xmm4
	movdqa	%xmm4, %xmm5
	punpcklbw %xmm7, %xmm4
	punpckhbw %xmm7, %xmm5
	pmullw	%xmm3, %xmm4
	pmullw	%xmm3, %xmm5
	paddw	%xmm1, %xmm4
	paddw	%xmm1, %xmm5
	psrlw	$8, %xmm4
	psrlw	$8, %xmm5
	packuswb %xmm5, %xmm4
	movdqu	%xmm4, (%rdi)
	addq	$16, %rdi
	subq	$4, %rsi
	jmp	3b
4:	testq	%rsi, %rsi
	jle	9f
	BLEND
	addq	$4, %rdi
	decq	%rsi
	jmp	4b
9:	ret
	.size	rs_span, .-rs_span

	.globl	h_px_box
h_px_box:
	subq	$72, %rsp
	leaq	r_box(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	48(%rsp), %rax
	movq	%rax, 56(%rsp)
	movq	$0, 48(%rsp)
	movq	%rsp, %rdi
	call	rs_shape
	xorl	%edi, %edi
	addq	$72, %rsp
	jmp	sp_int

	.globl	h_px_ring
h_px_ring:
	subq	$72, %rsp
	leaq	r_ring(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	%rsp, %rdi
	call	rs_shape
	xorl	%edi, %edi
	addq	$72, %rsp
	jmp	sp_int

/* rdi → surface, x y w h r lw (doubles; lw 0 = filled), colour.
 * Coverage is the signed distance to the rounded box, clamped to one pixel. */
	.type	rs_shape, @function
rs_shape:
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$104, %rsp
	/* 0 cx 8 cy 16 hx 24 hy 32 r 40 lw 48 alpha/255 56 mid x0 60 mid x1 64 data 72 width
	 * 80 yclip1 84 middle needs |dy|-hy below -this (double at 88) */
	movq	(%rdi), %rbx
	movl	56(%rdi), %r8d
	movl	%r8d, %eax
	shrl	$24, %eax
	movl	%eax, 96(%rsp)
	testl	%eax, %eax
	je	.Lsh_done
	cvtsi2sdl	%eax, %xmm0
	movsd	%xmm0, 48(%rsp)
	movsd	S_SCALE(%rbx), %xmm7
	ucomisd	r_one(%rip), %xmm7
	je	3f
	movl	$8, %eax			/* x y w h r lw */
1:	movsd	(%rdi,%rax), %xmm0
	mulsd	%xmm7, %xmm0
	movsd	%xmm0, (%rdi,%rax)
	addl	$8, %eax
	cmpl	$56, %eax
	jb	1b
	/* square filled boxes land on whole pixels, or neighbours would show a seam */
	xorpd	%xmm0, %xmm0
	ucomisd	40(%rdi), %xmm0
	jne	3f
	ucomisd	48(%rdi), %xmm0
	jne	3f
	movl	$8, %eax
2:	movsd	(%rdi,%rax), %xmm0
	movapd	%xmm0, %xmm1
	addsd	16(%rdi,%rax), %xmm1
	cvtsd2si	%xmm0, %rcx
	cvtsd2si	%xmm1, %rdx
	subq	%rcx, %rdx
	jg	21f
	movl	$1, %edx			/* a thin line never disappears */
21:	cvtsi2sdq	%rcx, %xmm0
	cvtsi2sdq	%rdx, %xmm1
	movsd	%xmm0, (%rdi,%rax)
	movsd	%xmm1, 16(%rdi,%rax)
	addl	$8, %eax
	cmpl	$24, %eax
	jb	2b
3:	movsd	8(%rdi), %xmm0			/* x */
	movsd	16(%rdi), %xmm1			/* y */
	movsd	24(%rdi), %xmm2
	movsd	32(%rdi), %xmm3
	xorpd	%xmm7, %xmm7
	comisd	%xmm7, %xmm2
	jbe	.Lsh_done
	comisd	%xmm7, %xmm3
	jbe	.Lsh_done
	movsd	r_half(%rip), %xmm6
	movapd	%xmm2, %xmm4
	mulsd	%xmm6, %xmm4
	movapd	%xmm3, %xmm5
	mulsd	%xmm6, %xmm5
	movsd	%xmm4, 16(%rsp)
	movsd	%xmm5, 24(%rsp)
	movsd	40(%rdi), %xmm8			/* r <= both halves, >= 0 */
	maxsd	%xmm7, %xmm8
	minsd	%xmm4, %xmm8
	minsd	%xmm5, %xmm8
	movsd	%xmm8, 32(%rsp)
	movsd	48(%rdi), %xmm9
	movsd	%xmm9, 40(%rsp)
	addsd	%xmm0, %xmm4
	addsd	%xmm1, %xmm5
	movsd	%xmm4, (%rsp)
	movsd	%xmm5, 8(%rsp)
	/* pixel bounds, clipped */
	addsd	%xmm0, %xmm2			/* right */
	addsd	%xmm1, %xmm3			/* bottom */
	movapd	%xmm0, %xmm10
	movapd	%xmm2, %xmm11
	call	.Lsh_floor0
	movl	%eax, %r12d			/* x0 */
	movapd	%xmm2, %xmm0
	call	.Lsh_ceil0
	movl	%eax, %r13d			/* x1 */
	movapd	%xmm1, %xmm0
	call	.Lsh_floor0
	movl	%eax, %r14d			/* y0 */
	movapd	%xmm3, %xmm0
	call	.Lsh_ceil0
	movl	%eax, %r15d			/* y1 */
	movl	S_CLIP(%rbx), %eax
	cmpl	%eax, %r12d
	cmovl	%eax, %r12d
	movl	S_CLIP+4(%rbx), %eax
	cmpl	%eax, %r14d
	cmovl	%eax, %r14d
	movl	S_CLIP+8(%rbx), %eax
	cmpl	%eax, %r13d
	cmovg	%eax, %r13d
	movl	S_CLIP+12(%rbx), %eax
	cmpl	%eax, %r15d
	cmovg	%eax, %r15d
	/* middle columns: at least one pixel past the corner and the outline */
	movsd	32(%rsp), %xmm4
	maxsd	%xmm9, %xmm4
	addsd	r_one(%rip), %xmm4
	movapd	%xmm10, %xmm0
	addsd	%xmm4, %xmm0
	call	.Lsh_ceil0
	cmpl	%r12d, %eax
	cmovl	%r12d, %eax
	movl	%eax, 56(%rsp)
	movapd	%xmm11, %xmm0
	subsd	%xmm4, %xmm0
	call	.Lsh_floor0
	cmpl	%r13d, %eax
	cmovg	%r13d, %eax
	movl	%eax, 60(%rsp)
	movapd	%xmm9, %xmm0
	addsd	r_one(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	subsd	%xmm0, %xmm1
	movsd	%xmm1, 88(%rsp)			/* -(lw + 1) */
	movq	S_DATA(%rbx), %rax
	movq	%rax, 64(%rsp)
.Lsh_y:
	cmpl	%r15d, %r14d
	jge	.Lsh_done
	cvtsi2sdl	%r14d, %xmm12
	addsd	r_half(%rip), %xmm12
	subsd	8(%rsp), %xmm12
	andpd	r_abs(%rip), %xmm12
	subsd	24(%rsp), %xmm12		/* |dy| - hy */
	xorl	%ebp, %ebp
	movsd	88(%rsp), %xmm0
	comisd	%xmm12, %xmm0
	setae	%bpl				/* the middle of this row is uniform */
	addsd	32(%rsp), %xmm12		/* qy */
	movl	(%rbx), %eax
	imull	%r14d, %eax
	cltq
	movq	64(%rsp), %rdi
	leaq	(%rdi,%rax,4), %rdi
	movslq	%r12d, %rsi			/* x */
	leaq	(%rdi,%rsi,4), %rdi
.Lsh_x:
	cmpl	%r13d, %esi
	jge	.Lsh_ny
	testl	%ebp, %ebp
	je	1f
	cmpl	56(%rsp), %esi
	jne	1f
	movslq	60(%rsp), %rax
	subq	%rsi, %rax
	jle	1f
	movq	%rsi, %r11
	addq	%rax, %r11
	movsd	40(%rsp), %xmm0
	xorpd	%xmm1, %xmm1
	comisd	%xmm1, %xmm0			/* outline: nothing in the middle */
	ja	2f
	movq	%rax, %rsi
	movl	96(%rsp), %r9d
	pushq	%rdi
	pushq	%rax
	call	rs_span
	popq	%rax
	popq	%rdi
2:	leaq	(%rdi,%rax,4), %rdi
	movq	%r11, %rsi
	jmp	.Lsh_x
1:	cvtsi2sdl	%esi, %xmm0
	addsd	r_half(%rip), %xmm0
	subsd	(%rsp), %xmm0
	andpd	r_abs(%rip), %xmm0
	subsd	16(%rsp), %xmm0
	addsd	32(%rsp), %xmm0			/* qx */
	xorpd	%xmm7, %xmm7
	movapd	%xmm0, %xmm1
	maxsd	%xmm12, %xmm1			/* min(max(qx,qy),0) */
	minsd	%xmm7, %xmm1
	movapd	%xmm0, %xmm2
	maxsd	%xmm7, %xmm2
	mulsd	%xmm2, %xmm2
	movapd	%xmm12, %xmm3
	maxsd	%xmm7, %xmm3
	mulsd	%xmm3, %xmm3
	addsd	%xmm3, %xmm2
	sqrtsd	%xmm2, %xmm2
	addsd	%xmm2, %xmm1
	subsd	32(%rsp), %xmm1			/* distance, negative inside */
	movsd	40(%rsp), %xmm4
	comisd	%xmm7, %xmm4
	jbe	3f
	mulsd	r_half(%rip), %xmm4		/* outline: distance to its centre line */
	addsd	%xmm4, %xmm1
	andpd	r_abs(%rip), %xmm1
	subsd	%xmm4, %xmm1
3:	movsd	r_half(%rip), %xmm0
	subsd	%xmm1, %xmm0
	maxsd	%xmm7, %xmm0
	minsd	r_one(%rip), %xmm0
	mulsd	48(%rsp), %xmm0
	cvtsd2sil	%xmm0, %r9d
	testl	%r9d, %r9d
	je	4f
	movl	%r9d, %r10d
	shrl	$7, %r10d
	addl	%r9d, %r10d
	BLEND
4:	addq	$4, %rdi
	incq	%rsi
	jmp	.Lsh_x
.Lsh_ny:
	incl	%r14d
	jmp	.Lsh_y
.Lsh_done:
	addq	$104, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
/* xmm0 → eax, limited to -1..16384 so any value is safe. Uses xmm13-15. */
.Lsh_floor0:
	movsd	r_max(%rip), %xmm15
	minsd	%xmm15, %xmm0
	maxsd	r_mone(%rip), %xmm0
	cvttsd2sil	%xmm0, %eax
	cvtsi2sdl	%eax, %xmm14
	comisd	%xmm0, %xmm14
	jbe	1f
	decl	%eax
1:	ret
.Lsh_ceil0:
	movsd	r_max(%rip), %xmm15
	minsd	%xmm15, %xmm0
	maxsd	r_mone(%rip), %xmm0
	cvttsd2sil	%xmm0, %eax
	cvtsi2sdl	%eax, %xmm14
	comisd	%xmm14, %xmm0
	jbe	1f
	incl	%eax
1:	ret
	.size	rs_shape, .-rs_shape

/* ---- text -------------------------------------------------------------------
 * font cache: CACHE entries of 32 bytes: cp+1:i32 w:i16 h:i16 ox:i16 oy:i16 advance64:i32
 * mask:ptr. The first 64 bytes before them are free for the caller (font.lyn). */
	.set	F_TAB, 64

/* rdi=font esi=cp → rax=entry (key 0 when missing). Clobbers ecx */
	.type	rs_find, @function
rs_find:
	leal	1(%rsi), %ecx
	imull	$0x9E3779B1, %ecx, %eax
	shrl	$20, %eax
1:	movq	%rax, %rdx
	shlq	$5, %rdx
	leaq	F_TAB(%rdi,%rdx), %rdx
	cmpl	%ecx, (%rdx)
	je	2f
	cmpl	$0, (%rdx)
	je	2f
	incl	%eax
	andl	$CACHE-1, %eax
	jmp	1b
2:	movq	%rdx, %rax
	ret
	.size	rs_find, .-rs_find

/* rsi → UTF-8: eax=codepoint ecx=bytes. A bad byte counts as one character U+FFFD */
	.globl	rs_utf8
	.type	rs_utf8, @function
rs_utf8:
	movzbl	(%rsi), %eax
	movl	$1, %ecx
	cmpl	$0x80, %eax
	jb	9f
	movl	%eax, %edx
	movl	$2, %ecx
	andl	$0x1f, %eax
	andl	$0xe0, %edx
	cmpl	$0xc0, %edx
	je	1f
	movzbl	(%rsi), %edx
	movl	%edx, %eax
	movl	$3, %ecx
	andl	$0x0f, %eax
	andl	$0xf0, %edx
	cmpl	$0xe0, %edx
	je	1f
	movzbl	(%rsi), %edx
	movl	%edx, %eax
	movl	$4, %ecx
	andl	$0x07, %eax
	andl	$0xf8, %edx
	cmpl	$0xf0, %edx
	jne	8f
1:	pushq	%rbx
	movl	$1, %ebx
2:	movzbl	(%rsi,%rbx), %edx
	xorl	$0x80, %edx
	cmpl	$0x40, %edx
	jae	7f
	shll	$6, %eax
	orl	%edx, %eax
	incl	%ebx
	cmpl	%ecx, %ebx
	jb	2b
	popq	%rbx
9:	ret
7:	popq	%rbx
8:	movl	$0xfffd, %eax
	movl	$1, %ecx
	ret
	.size	rs_utf8, .-rs_utf8

	.globl	h_str_packed
h_str_packed:
	subq	$24, %rsp
	leaq	r_si(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	call	tlen				/* kept of long ones: a program that goes along a text does not count it each time (#552) */
	movq	8(%rsp), %rcx
	xorl	%edi, %edi
	cmpq	%rax, %rcx			/* also rejects negatives */
	jae	1f
	movq	(%rsp), %rsi
	addq	%rcx, %rsi
	call	rs_utf8
	leaq	(%rcx,%rax,8), %rdi
1:	addq	$24, %rsp
	jmp	sp_int

	.globl	h_str_chr
h_str_chr:					/* codepoint → its UTF-8 text */
	subq	$24, %rsp
	leaq	r_i(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movl	(%rsp), %eax
	testl	%eax, %eax
	je	8f
	leaq	8(%rsp), %rdi
	movq	$0, (%rdi)
	cmpl	$0x80, %eax
	jb	1f
	cmpl	$0x800, %eax
	jb	2f
	cmpl	$0x10000, %eax
	jb	3f
	movl	%eax, %ecx
	shrl	$18, %ecx
	andl	$7, %ecx
	orl	$0xf0, %ecx
	movb	%cl, (%rdi)
	incq	%rdi
	movl	%eax, %ecx
	shrl	$12, %ecx
	call	9f
	jmp	4f
3:	movl	%eax, %ecx
	shrl	$12, %ecx
	orl	$0xe0, %ecx
	movb	%cl, (%rdi)
	incq	%rdi
4:	movl	%eax, %ecx
	shrl	$6, %ecx
	call	9f
	jmp	5f
2:	movl	%eax, %ecx
	shrl	$6, %ecx
	orl	$0xc0, %ecx
	movb	%cl, (%rdi)
	incq	%rdi
5:	movl	%eax, %ecx
	call	9f
	jmp	6f
1:	movb	%al, (%rdi)
6:	leaq	8(%rsp), %rdi
	call	astr
	movq	%rax, %rdi
	addq	$24, %rsp
	jmp	sp_str
8:	leaq	r_nochr(%rip), %rdi
	call	al_die
9:	andl	$0x3f, %ecx
	orl	$0x80, %ecx
	movb	%cl, (%rdi)
	incq	%rdi
	ret

	.globl	h_px_glyph
h_px_glyph:
	subq	$72, %rsp
	leaq	r_glyph(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movl	8(%rsp), %esi
	call	rs_find
	cmpl	$0, (%rax)
	jne	1f
	movq	(%rsp), %rdi			/* keep the table at most 3/4 full */
	movl	56(%rdi), %edx
	cmpl	$CACHE*3/4, %edx
	jge	2f
	incl	56(%rdi)
1:	movl	8(%rsp), %ecx
	incl	%ecx
	movl	%ecx, (%rax)
	movq	24(%rsp), %rcx
	movw	%cx, 4(%rax)
	movq	32(%rsp), %rcx
	movw	%cx, 6(%rax)
	movq	40(%rsp), %rcx
	movw	%cx, 8(%rax)
	movq	48(%rsp), %rcx
	movw	%cx, 10(%rax)
	movq	56(%rsp), %rcx
	movl	%ecx, 12(%rax)
	movq	16(%rsp), %rcx
	movq	%rcx, 16(%rax)
	movl	$1, %edi
	jmp	3f
2:	xorl	%edi, %edi			/* full: 0, the caller starts a new one */
3:	addq	$72, %rsp
	jmp	sp_int

	.globl	h_px_text
h_px_text:
	pushq	%rbp
	subq	$80, %rsp
	leaq	r_text(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	/* 0 surface 8 font 16 x 24 y 32 text 40 colour */
	xorl	%ebp, %ebp			/* width so far, 1/64 px */
	movq	32(%rsp), %rbx
1:	cmpb	$0, (%rbx)
	je	2f
	movq	%rbx, %rsi
	call	rs_utf8
	addq	%rcx, %rbx
	movl	%eax, %r14d
	movq	8(%rsp), %rdi
	movl	%eax, %esi
	call	rs_find
	cmpl	$0, (%rax)
	je	8f
	movslq	12(%rax), %rcx
	addq	%rcx, %rbp
	jmp	1b
8:	movslq	%r14d, %rdi			/* not cached yet */
	negq	%rdi
	jmp	9f
2:	movq	%rbp, 48(%rsp)
	movq	(%rsp), %r14			/* surface */
	testq	%r14, %r14
	je	7f
	movl	40(%rsp), %eax
	shrl	$24, %eax
	je	7f
	movl	%eax, 56(%rsp)
	movsd	16(%rsp), %xmm0
	mulsd	S_SCALE(%r14), %xmm0
	movsd	%xmm0, 16(%rsp)
	movsd	24(%rsp), %xmm0
	mulsd	S_SCALE(%r14), %xmm0
	movsd	%xmm0, 24(%rsp)
	xorl	%ebp, %ebp
	movq	32(%rsp), %rbx
3:	cmpb	$0, (%rbx)
	je	7f
	movq	%rbx, %rsi
	call	rs_utf8
	addq	%rcx, %rbx
	movq	8(%rsp), %rdi
	movl	%eax, %esi
	call	rs_find
	cvtsi2sdq	%rbp, %xmm0
	divsd	r_64(%rip), %xmm0
	addsd	16(%rsp), %xmm0
	cvtsd2sil	%xmm0, %esi		/* pen, nearest pixel */
	cvtsd2sil	24(%rsp), %edx
	movslq	12(%rax), %rcx
	addq	%rcx, %rbp
	movswl	8(%rax), %ecx
	addl	%ecx, %esi
	movswl	10(%rax), %ecx
	addl	%ecx, %edx
	movq	%rax, %rdi
	movq	%r14, %rcx
	movl	40(%rsp), %r8d
	movl	56(%rsp), %r9d
	call	rs_mask
	jmp	3b
7:	movq	48(%rsp), %rdi
9:	addq	$80, %rsp
	popq	%rbp
	jmp	sp_int

/* rdi=entry rcx=surface esi=x edx=y r8d=colour r9d=alpha */
	.type	rs_mask, @function
rs_mask:
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rcx, %rbx
	movq	16(%rdi), %r15			/* mask */
	movzwl	4(%rdi), %r12d			/* w */
	movzwl	6(%rdi), %r13d			/* h */
	movl	%esi, %r11d			/* x */
	movl	%edx, %ebp			/* y */
	xorl	%r14d, %r14d			/* row */
1:	cmpl	%r13d, %r14d
	jge	9f
	leal	(%rbp,%r14), %eax
	cmpl	S_CLIP+4(%rbx), %eax
	jl	8f
	cmpl	S_CLIP+12(%rbx), %eax
	jge	9f
	imull	(%rbx), %eax
	addl	%r11d, %eax
	cltq
	movq	S_DATA(%rbx), %rdi
	leaq	(%rdi,%rax,4), %rdi
	xorl	%esi, %esi
2:	cmpl	%r12d, %esi
	jge	8f
	movzbl	(%r15,%rsi), %r10d
	testl	%r10d, %r10d
	je	3f
	leal	(%r11,%rsi), %eax
	cmpl	S_CLIP(%rbx), %eax
	jl	3f
	cmpl	S_CLIP+8(%rbx), %eax
	jge	8f
	imull	%r9d, %r10d
	addl	$255, %r10d
	shrl	$8, %r10d
	movl	%r10d, %eax
	shrl	$7, %eax
	addl	%eax, %r10d
	BLEND
3:	addq	$4, %rdi
	incl	%esi
	jmp	2b
8:	addq	%r12, %r15
	incl	%r14d
	jmp	1b
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	rs_mask, .-rs_mask

/* ---- outlines ----------------------------------------------------------------
 * accumulator: w:i32 h:i32, then w*h+8 floats. Each edge adds its signed area to the
 * pixels it crosses; the running sum along a row is the coverage. */
	.globl	h_ol_new
h_ol_new:
	subq	$24, %rsp
	leaq	r_ii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	imulq	8(%rsp), %rdi
	cmpq	$16777216, %rdi
	ja	.Lrs_size
	addq	$16, %rdi
	movl	$4, %esi
	call	calloc@PLT
	movq	(%rsp), %rcx
	movl	%ecx, (%rax)
	movq	8(%rsp), %rcx
	movl	%ecx, 4(%rax)
	movq	%rax, %rdi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_ol_line
h_ol_line:
	subq	$40, %rsp
	leaq	r_line(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movsd	8(%rsp), %xmm0
	movsd	16(%rsp), %xmm1
	movsd	24(%rsp), %xmm2
	movsd	32(%rsp), %xmm3
	call	rs_edge
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_int

	.globl	h_ol_quad
h_ol_quad:
	pushq	%rbp
	subq	$96, %rsp
	leaq	r_quad(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	/* 8 x0 16 y0 24 cx 32 cy 40 x1 48 y1 · 56 px 64 py · steps from the bend */
	movsd	24(%rsp), %xmm0
	addsd	%xmm0, %xmm0
	movsd	8(%rsp), %xmm1
	addsd	40(%rsp), %xmm1
	subsd	%xmm0, %xmm1
	andpd	r_abs(%rip), %xmm1
	movsd	32(%rsp), %xmm0
	addsd	%xmm0, %xmm0
	movsd	16(%rsp), %xmm2
	addsd	48(%rsp), %xmm2
	subsd	%xmm0, %xmm2
	andpd	r_abs(%rip), %xmm2
	addsd	%xmm2, %xmm1
	addsd	%xmm1, %xmm1
	sqrtsd	%xmm1, %xmm1
	cvttsd2sil	%xmm1, %ebx
	addl	$2, %ebx
	cmpl	$24, %ebx
	jbe	1f
	movl	$24, %ebx
1:	movq	8(%rsp), %rax
	movq	%rax, 56(%rsp)
	movq	16(%rsp), %rax
	movq	%rax, 64(%rsp)
	movl	$1, %ebp
2:	cvtsi2sdl	%ebp, %xmm4
	cvtsi2sdl	%ebx, %xmm5
	divsd	%xmm5, %xmm4			/* t */
	movsd	r_one(%rip), %xmm5
	subsd	%xmm4, %xmm5			/* 1-t */
	movapd	%xmm5, %xmm6
	mulsd	%xmm5, %xmm6			/* a */
	movapd	%xmm4, %xmm7
	mulsd	%xmm5, %xmm7
	addsd	%xmm7, %xmm7			/* b */
	mulsd	%xmm4, %xmm4			/* c */
	movsd	8(%rsp), %xmm2
	mulsd	%xmm6, %xmm2
	movsd	24(%rsp), %xmm0
	mulsd	%xmm7, %xmm0
	addsd	%xmm0, %xmm2
	movsd	40(%rsp), %xmm0
	mulsd	%xmm4, %xmm0
	addsd	%xmm0, %xmm2
	movsd	16(%rsp), %xmm3
	mulsd	%xmm6, %xmm3
	movsd	32(%rsp), %xmm0
	mulsd	%xmm7, %xmm0
	addsd	%xmm0, %xmm3
	movsd	48(%rsp), %xmm0
	mulsd	%xmm4, %xmm0
	addsd	%xmm0, %xmm3
	movsd	56(%rsp), %xmm0
	movsd	64(%rsp), %xmm1
	movsd	%xmm2, 56(%rsp)
	movsd	%xmm3, 64(%rsp)
	movq	(%rsp), %rdi
	call	rs_edge
	incl	%ebp
	cmpl	%ebx, %ebp
	jbe	2b
	xorl	%edi, %edi
	addq	$96, %rsp
	popq	%rbp
	jmp	sp_int

/* rdi=accumulator, edge (xmm0,xmm1)-(xmm2,xmm3). Points must lie inside it. */
	.type	rs_edge, @function
rs_edge:
	ucomisd	%xmm1, %xmm3
	je	9f
	movsd	r_one(%rip), %xmm15		/* direction */
	ja	1f
	movapd	%xmm0, %xmm4
	movapd	%xmm2, %xmm0
	movapd	%xmm4, %xmm2
	movapd	%xmm1, %xmm4
	movapd	%xmm3, %xmm1
	movapd	%xmm4, %xmm3
	movsd	r_mone(%rip), %xmm15
1:	movapd	%xmm2, %xmm14
	subsd	%xmm0, %xmm14
	movapd	%xmm3, %xmm4
	subsd	%xmm1, %xmm4
	divsd	%xmm4, %xmm14			/* dx/dy */
	cvttsd2sil	%xmm1, %ecx		/* row */
	testl	%ecx, %ecx
	js	9f
2:	cmpl	4(%rdi), %ecx
	jge	9f
	cvtsi2sdl	%ecx, %xmm4
	comisd	%xmm3, %xmm4
	jae	9f
	/* dy = min(row+1, y1) - max(row, y0) */
	movapd	%xmm4, %xmm5
	addsd	r_one(%rip), %xmm5
	minsd	%xmm3, %xmm5
	maxsd	%xmm1, %xmm4
	subsd	%xmm4, %xmm5
	movapd	%xmm14, %xmm6
	mulsd	%xmm5, %xmm6
	addsd	%xmm0, %xmm6			/* x at the end of the row */
	mulsd	%xmm15, %xmm5			/* d: signed height */
	movapd	%xmm0, %xmm7
	minsd	%xmm6, %xmm7			/* left */
	movapd	%xmm0, %xmm8
	maxsd	%xmm6, %xmm8			/* right */
	movl	(%rdi), %eax
	imull	%ecx, %eax
	cltq
	leaq	8(%rdi,%rax,4), %r8		/* row data */
	cvttsd2sil	%xmm7, %esi		/* first pixel */
	cvtsi2sdl	%esi, %xmm9
	cvttsd2sil	%xmm8, %edx
	cvtsi2sdl	%edx, %xmm10
	comisd	%xmm10, %xmm8
	jbe	3f
	incl	%edx				/* ceil(right) */
3:	movslq	%esi, %rsi
	leal	1(%rsi), %eax
	cmpl	%eax, %edx
	jg	4f
	/* within one pixel: split by the mean position */
	addsd	%xmm6, %xmm0
	mulsd	r_half(%rip), %xmm0
	subsd	%xmm9, %xmm0
	mulsd	%xmm5, %xmm0
	subsd	%xmm0, %xmm5
	cvtsd2ss	%xmm5, %xmm5
	addss	(%r8,%rsi,4), %xmm5
	movss	%xmm5, (%r8,%rsi,4)
	cvtsd2ss	%xmm0, %xmm0
	addss	4(%r8,%rsi,4), %xmm0
	movss	%xmm0, 4(%r8,%rsi,4)
	jmp	8f
	/* several pixels: area right of the edge, pixel by pixel, as differences */
4:	movapd	%xmm8, %xmm11
	subsd	%xmm7, %xmm11
	movsd	r_one(%rip), %xmm10
	divsd	%xmm11, %xmm10			/* s = 1/(right-left) */
	xorpd	%xmm12, %xmm12			/* area up to the previous pixel */
5:	/* fraction f of d done by the right side of this pixel: covered area there is the
	 * integral of the line, F(u) = s*(u-left)^2/2 up to right, linear after it */
	cvtsi2sdl	%esi, %xmm11
	addsd	r_one(%rip), %xmm11
	movapd	%xmm11, %xmm13
	minsd	%xmm8, %xmm13
	subsd	%xmm7, %xmm13			/* u - left */
	movapd	%xmm13, %xmm0
	mulsd	%xmm13, %xmm0
	mulsd	%xmm10, %xmm0
	mulsd	r_half(%rip), %xmm0
	subsd	%xmm8, %xmm11
	xorpd	%xmm13, %xmm13
	maxsd	%xmm13, %xmm11
	addsd	%xmm11, %xmm0			/* F(pixel right side) */
	movapd	%xmm0, %xmm13
	subsd	%xmm12, %xmm13			/* coverage of this pixel */
	movapd	%xmm0, %xmm12
	/* coverage differences go to the buffer: keep the previous one in xmm9 */
	cmpl	%eax, %esi
	jge	6f
	xorpd	%xmm9, %xmm9
6:	movapd	%xmm13, %xmm11
	subsd	%xmm9, %xmm11
	movapd	%xmm13, %xmm9
	mulsd	%xmm5, %xmm11
	cvtsd2ss	%xmm11, %xmm11
	addss	(%r8,%rsi,4), %xmm11
	movss	%xmm11, (%r8,%rsi,4)
	incq	%rsi
	cmpl	%edx, %esi
	jl	5b
	/* from here on the whole height counts */
	movsd	r_one(%rip), %xmm11
	subsd	%xmm9, %xmm11
	mulsd	%xmm5, %xmm11
	cvtsd2ss	%xmm11, %xmm11
	addss	(%r8,%rsi,4), %xmm11
	movss	%xmm11, (%r8,%rsi,4)
8:	movapd	%xmm6, %xmm0
	incl	%ecx
	jmp	2b
9:	ret
	.size	rs_edge, .-rs_edge

	.globl	h_ol_mask
h_ol_mask:
	subq	$8, %rsp
	leaq	r_i(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx
	movl	(%rbx), %edi
	imull	4(%rbx), %edi
	movslq	%edi, %rdi
	incq	%rdi
	call	malloc@PLT
	movq	%rax, %r14
	leaq	8(%rbx), %rsi
	movq	%rax, %rdi
	xorl	%edx, %edx			/* row */
1:	cmpl	4(%rbx), %edx
	jge	4f
	xorps	%xmm0, %xmm0
	xorl	%ecx, %ecx
2:	cmpl	(%rbx), %ecx
	jge	3f
	addss	(%rsi), %xmm0
	movaps	%xmm0, %xmm1
	andps	r_absf(%rip), %xmm1
	minss	r_onef(%rip), %xmm1
	mulss	r_255f(%rip), %xmm1
	cvtss2sil	%xmm1, %eax
	movb	%al, (%rdi)
	addq	$4, %rsi
	incq	%rdi
	incl	%ecx
	jmp	2b
3:	incl	%edx
	jmp	1b
4:	movq	%rbx, %rdi
	call	free@PLT
	movq	%r14, %rdi
	addq	$8, %rsp
	jmp	sp_int

/* #609: rdi the address, rsi the width. Not 0, and 1 to 8 bytes: an I has no more */
	.type	mo_ok, @function
mo_ok:
	testq	%rdi, %rdi
	je	1f
	leaq	-1(%rsi), %rax
	cmpq	$7, %rax
	ja	2f
	movq	%rsi, %rdx
	movq	16(%rsp), %rsi			/* how far: the second one of what rs_args gave, over who called */
	jmp	ma_ok
1:	leaq	mo_null(%rip), %rdi
	jmp	3f
2:	leaq	mo_size(%rip), %rdi
3:	andq	$-16, %rsp
	xorl	%eax, %eax
	call	al_die
	.size	mo_ok, .-mo_ok

	.globl	h_mem_be
h_mem_be:
	subq	$24, %rsp
	leaq	r_iii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movq	16(%rsp), %rsi
	call	mo_ok
	movq	(%rsp), %rsi
	addq	8(%rsp), %rsi
	movq	16(%rsp), %rcx
	xorl	%edi, %edi
1:	decq	%rcx
	js	2f
	shlq	$8, %rdi
	movzbl	(%rsi), %eax
	orq	%rax, %rdi
	incq	%rsi
	jmp	1b
2:	addq	$24, %rsp
	jmp	sp_int

/* #609: the lowest byte first, any width mem_be already reads */
	.globl	h_mem_le
h_mem_le:
	subq	$24, %rsp
	leaq	r_iii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movq	16(%rsp), %rsi
	call	mo_ok
	movq	(%rsp), %rsi
	addq	8(%rsp), %rsi
	movq	16(%rsp), %rcx
	xorl	%edi, %edi
	xorl	%edx, %edx
1:	cmpq	%rcx, %rdx
	jae	2f
	movzbl	(%rsi,%rdx), %eax
	movq	%rdx, %rcx
	shlq	$3, %rcx
	shlq	%cl, %rax
	orq	%rax, %rdi
	movq	16(%rsp), %rcx
	incq	%rdx
	jmp	1b
2:	addq	$24, %rsp
	jmp	sp_int

	.globl	h_mem_put_be
h_mem_put_be:
	subq	$32, %rsp
	leaq	r_iiii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movq	16(%rsp), %rsi
	call	mo_ok
	movq	(%rsp), %rsi
	addq	8(%rsp), %rsi
	movq	16(%rsp), %rcx
	movq	24(%rsp), %rdi
	leaq	-1(%rsi,%rcx), %rsi
1:	decq	%rcx
	js	2f
	movb	%dil, (%rsi)
	shrq	$8, %rdi
	decq	%rsi
	jmp	1b
2:	movq	(%rsp), %rdi
	addq	$32, %rsp
	jmp	sp_int

	.globl	h_mem_put_le
h_mem_put_le:
	subq	$32, %rsp
	leaq	r_iiii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movq	16(%rsp), %rsi
	call	mo_ok
	movq	(%rsp), %rsi
	addq	8(%rsp), %rsi
	movq	16(%rsp), %rcx
	movq	24(%rsp), %rdi
1:	decq	%rcx
	js	2f
	movb	%dil, (%rsi)
	shrq	$8, %rdi
	incq	%rsi
	jmp	1b
2:	movq	(%rsp), %rdi
	addq	$32, %rsp
	jmp	sp_int

	.section	.rodata
	.align	16
r_abs:	.quad	0x7fffffffffffffff, 0x7fffffffffffffff
r_absf:	.long	0x7fffffff, 0x7fffffff, 0x7fffffff, 0x7fffffff
r_half:	.double	0.5
r_one:	.double	1.0
r_mone:	.double	-1.0
r_max:	.double	16384.0
r_64:	.double	64.0
r_100:	.double	100.0
r_onef:	.float	1.0
r_255f:	.float	255.0
r_i:	.string	"i"
mo_null: .string	"E517: mem: null address"
mo_size: .string	"E517: mem: the size must be 1 to 8"
r_ii:	.string	"ii"
r_is:	.string	"is"
r_wb:	.string	"wb"
r_s:	.string	"s"
r_iiii:	.string	"iiii"
r_iiis:	.string	"iiis"
r_none:	.string	""
	.align	4
r_crc:	.long	0x00000000, 0x1db71064, 0x3b6e20c8, 0x26d930ac, 0x76dc4190, 0x6b6b51f4, 0x4db26158, 0x5005713c, 0xedb88320, 0xf00f9344, 0xd6d6a3e8, 0xcb61b38c, 0x9b64c2b0, 0x86d3d2d4, 0xa00ae278, 0xbdbdf21c
/* run of n pixels: code bits and how many, for distance 3 */
r_runs:
	.long	86, 2211, 13
	.long	44, 65923, 18
	.long	12, 8388, 15
	.long	3, 1136, 12
	.long	2, 1040, 12
	.long	1, 1088, 12
r_iii:	.string	"iii"
r_iiiii: .string "iiiii"
r_si:	.string	"si"
r_box:	.string	"ifffffi"
r_ring:	.string	"iffffffi"
r_text:	.string	"iiffsi"
r_glyph: .string "iiiiiiii"
r_line:	.string	"iffff"
r_quad:	.string	"iffffff"
	.globl	r_nochr
r_nochr: .string "E517: str_chr: a text has no byte 0"
r_size:	.string	"E517: drawing: size out of range"
	.macro	NAMES n:vararg
	.irp	x, \n
	.globl	n_\x
n_\x:	.string	"\x"
	.endr
	.endm
	NAMES	px_scale, px_new, px_free, px_sync, px_save, px_copy, px_fade, px_line, px_at, name_id, name_of, mem_ints, mem_count, mem_nth, mem_words, mem_lex, px_data, px_clip, px_box, px_ring, px_text, px_glyph, ol_new, ol_line, ol_quad, ol_mask, mem_be, mem_le, mem_put_be, mem_put_le, str_packed, str_chr
