/* What is packed, as it was: gzip, bzip2, zstd, xz and the deflate of zip.
 *   mem_unpack(job) > I     0 done, 1 it is not right or not whole, 2 it uses something that is not known here, 3 nobody takes it
 * job (64 bytes; 64 bytes after what is packed must be there too, whatever they hold): 0 kind: 1 gzip  2 bzip2  3 zstd  4 xz  5 deflate alone  6 as it is   8 the bytes  16 how many  24 file for what comes out
 *                 32 gives how many came out  40 their CRC-32 (kinds 1, 5 and 6)
 * What comes out goes through one buffer of the size that the format may look back at, so that files of any size can be opened.
 * What comes out is compared with the sum that is inside: CRC-32 (gzip, bzip2, xz), CRC-64 or SHA-256 (xz), XXH64 (zstd), and so are
 * the sums of the headers and the index at the end of xz. After the last one nothing may come but zeros (gzip, bzip2, xz).
 *
 * In all of this file: r12 what comes in  r13 its end  r14 where the next byte goes  r15 from there on the buffer has to be emptied
 * rbx bits that were read  ebp how many. An error goes straight out, from wherever it is.
 */
	.section .note.GNU-stack,"",@progbits
	.set	SPARE, 0x22000			/* free after r15: a block of zstd fits */
	.set	AHEAD, 0x100000
	.bss
	.balign	64
u_job:	.skip	8
u_sp:	.skip	8
u_base:	.skip	8
u_room:	.skip	8				/* of the buffer */
u_win:	.skip	8				/* how far back it may look */
u_sent:	.skip	8				/* before it everything was given */
u_crc:	.skip	8
u_all:	.skip	8
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
u_tab:	.skip	8*256*4	/* CRC-32, eight tables */
	.popsection
u_msb:	.skip	256*4				/* the one of bzip2 */
u_made:	.skip	8
u_how:	.skip	8				/* the sum: 0 none  1 CRC-32  2 CRC-64  3 XXH64  4 SHA-256 */
u_ss:	.skip	32				/* SHA-256: the state */
u_sb:	.skip	128				/* what does not fill 64 */
u_sn:	.skip	8				/* how many bytes */
x_kind:	.skip	8				/* which sum an xz says */
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
u_c64:	.skip	256*8	
	.popsection
u_xx:	.skip	32				/* XXH64: four sums */
u_xn:	.skip	8				/* how many bytes */
u_xb:	.skip	32				/* those that do not fill 32 */
u_len:	.skip	1024
u_cnt:	.skip	256
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
u_t1:	.skip	65536*2	/* tables of codes */
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
u_t2:	.skip	65536*2	
	.popsection
	.text

	.type	u_bad, @function
u_bad:
	movl	$1, %eax
u_out:
	movq	u_sp(%rip), %rsp
	jmp	.Lun_done
u_new:					/* right, perhaps, but not for us */
	movl	$2, %eax
	jmp	u_out

/* rdi bytes, rsi how many, eax the CRC so far (inverted) > eax */
	.type	u_sum, @function
u_sum:
	leaq	u_tab(%rip), %r8
	pushq	%rbx
1:	subq	$8, %rsi
	jb	2f
	movl	4(%rdi), %r9d
	xorl	(%rdi), %eax
	addq	$8, %rdi
	movzbl	%al, %ecx
	movl	7*1024(%r8,%rcx,4), %edx
	movzbl	%ah, %ecx
	xorl	6*1024(%r8,%rcx,4), %edx
	shrl	$16, %eax
	movzbl	%al, %ecx
	xorl	5*1024(%r8,%rcx,4), %edx
	movzbl	%ah, %ecx
	xorl	4*1024(%r8,%rcx,4), %edx
	movl	%r9d, %ebx
	movzbl	%bl, %ecx
	xorl	3*1024(%r8,%rcx,4), %edx
	movzbl	%bh, %ecx
	xorl	2*1024(%r8,%rcx,4), %edx
	shrl	$16, %ebx
	movzbl	%bl, %ecx
	xorl	1024(%r8,%rcx,4), %edx
	movzbl	%bh, %ecx
	xorl	(%r8,%rcx,4), %edx
	movl	%edx, %eax
	jmp	1b
2:	addq	$8, %rsi
3:	je	4f
	movzbl	(%rdi), %ecx
	xorb	%al, %cl
	shrl	$8, %eax
	xorl	(%r8,%rcx,4), %eax
	incq	%rdi
	decq	%rsi
	jmp	3b
4:	popq	%rbx
	ret

/* the same with CRC-64; what it is so far is in u_crc */
	.type	u_sum64, @function
u_sum64:
	leaq	u_c64(%rip), %r8
	movq	u_crc(%rip), %rax
1:	testq	%rsi, %rsi
	je	2f
	movzbl	(%rdi), %ecx
	xorb	%al, %cl
	shrq	$8, %rax
	xorq	(%r8,%rcx,8), %rax
	incq	%rdi
	decq	%rsi
	jmp	1b
2:	movq	%rax, u_crc(%rip)
	ret

/* XXH64 */
	.set	P1, 0x9E3779B185EBCA87
	.set	P2, 0xC2B2AE3D27D4EB4F
	.set	P3, 0x165667B19E3779F9
	.set	P4, 0x85EBCA77C2B2AE63
	.set	P5, 0x27D4EB2F165667C5
	.type	u_xxh0, @function
u_xxh0:					/* from the start */
	movabsq	$P1, %rax
	movabsq	$P2, %rcx
	leaq	(%rax,%rcx), %rdx
	movq	%rdx, u_xx(%rip)
	movq	%rcx, u_xx+8(%rip)
	movq	$0, u_xx+16(%rip)
	negq	%rax
	movq	%rax, u_xx+24(%rip)
	movq	$0, u_xn(%rip)
	ret
	.type	u_xxh, @function
u_xxh:					/* rdi bytes, rsi how many */
	pushq	%rbx
	pushq	%rbp
	movq	u_xn(%rip), %rcx
	addq	%rsi, u_xn(%rip)
	andl	$31, %ecx
	je	3f
	leaq	u_xb(%rip), %rdx		/* first fill the 32 */
1:	testq	%rsi, %rsi
	je	9f
	movb	(%rdi), %al
	movb	%al, (%rdx,%rcx)
	incq	%rdi
	decq	%rsi
	incl	%ecx
	cmpl	$32, %ecx
	jb	1b
	pushq	%rdi
	pushq	%rsi
	movq	%rdx, %rdi
	movl	$32, %esi
	call	5f
	popq	%rsi
	popq	%rdi
3:	movq	%rsi, %rbp
	andl	$31, %ebp
	andq	$-32, %rsi
	je	4f
	call	5f
4:	testl	%ebp, %ebp
	je	9f
	leaq	u_xb(%rip), %rdx
	xorl	%ecx, %ecx
41:	movb	(%rdi,%rcx), %al
	movb	%al, (%rdx,%rcx)
	incl	%ecx
	cmpl	%ebp, %ecx
	jb	41b
9:	popq	%rbp
	popq	%rbx
	ret
5:	/* rsi bytes, a multiple of 32; rdi after them */
	movabsq	$P1, %rax
	movabsq	$P2, %rbx
	movq	u_xx(%rip), %r8
	movq	u_xx+8(%rip), %r9
	movq	u_xx+16(%rip), %r10
	movq	u_xx+24(%rip), %r11
6:
	.macro	XX reg, at
	movq	\at(%rdi), %rdx
	imulq	%rbx, %rdx
	addq	%rdx, \reg
	rolq	$31, \reg
	imulq	%rax, \reg
	.endm
	XX	%r8, 0
	XX	%r9, 8
	XX	%r10, 16
	XX	%r11, 24
	addq	$32, %rdi
	subq	$32, %rsi
	jne	6b
	movq	%r8, u_xx(%rip)
	movq	%r9, u_xx+8(%rip)
	movq	%r10, u_xx+16(%rip)
	movq	%r11, u_xx+24(%rip)
	ret
	.type	u_xxh1, @function
u_xxh1:					/* > rax the sum */
	pushq	%rbx
	movabsq	$P1, %r8
	movabsq	$P2, %r9
	movq	u_xn(%rip), %rsi
	cmpq	$32, %rsi
	jae	1f
	movabsq	$P5, %rax
	jmp	3f
1:	movq	u_xx(%rip), %rax
	rolq	$1, %rax
	movq	u_xx+8(%rip), %rcx
	rolq	$7, %rcx
	addq	%rcx, %rax
	movq	u_xx+16(%rip), %rcx
	rolq	$12, %rcx
	addq	%rcx, %rax
	movq	u_xx+24(%rip), %rcx
	rolq	$18, %rcx
	addq	%rcx, %rax
	movabsq	$P4, %r10
	xorl	%edx, %edx
	leaq	u_xx(%rip), %rdi
2:	movq	(%rdi,%rdx,8), %rcx
	imulq	%r9, %rcx
	rolq	$31, %rcx
	imulq	%r8, %rcx
	xorq	%rcx, %rax
	imulq	%r8, %rax
	addq	%r10, %rax
	incl	%edx
	cmpl	$4, %edx
	jb	2b
3:	addq	%rsi, %rax
	andl	$31, %esi
	leaq	u_xb(%rip), %rdi
	movabsq	$P4, %r10
	movabsq	$P3, %r11
4:	cmpl	$8, %esi
	jb	5f
	movq	(%rdi), %rcx
	imulq	%r9, %rcx
	rolq	$31, %rcx
	imulq	%r8, %rcx
	xorq	%rcx, %rax
	rolq	$27, %rax
	imulq	%r8, %rax
	addq	%r10, %rax
	addq	$8, %rdi
	subl	$8, %esi
	jmp	4b
5:	cmpl	$4, %esi
	jb	6f
	movl	(%rdi), %ecx
	imulq	%r8, %rcx
	xorq	%rcx, %rax
	rolq	$23, %rax
	imulq	%r9, %rax
	addq	%r11, %rax
	addq	$4, %rdi
	subl	$4, %esi
6:	movabsq	$P5, %rbx
7:	testl	%esi, %esi
	je	8f
	movzbl	(%rdi), %ecx
	imulq	%rbx, %rcx
	xorq	%rcx, %rax
	rolq	$11, %rax
	imulq	%r8, %rax
	incq	%rdi
	decl	%esi
	jmp	7b
8:	movq	%rax, %rcx
	shrq	$33, %rcx
	xorq	%rcx, %rax
	imulq	%r9, %rax
	movq	%rax, %rcx
	shrq	$29, %rcx
	xorq	%rcx, %rax
	imulq	%r11, %rax
	movq	%rax, %rcx
	shrq	$32, %rcx
	xorq	%rcx, %rax
	popq	%rbx
	ret

	.type	u_tables, @function
u_tables:
	cmpq	$0, u_made(%rip)
	jne	9f
	leaq	u_tab(%rip), %r8
	xorl	%ecx, %ecx
1:	movl	%ecx, %eax
	movl	$8, %edx
2:	shrl	$1, %eax
	jnc	3f
	xorl	$0xedb88320, %eax
3:	decl	%edx
	jne	2b
	movl	%eax, (%r8,%rcx,4)
	incl	%ecx
	cmpl	$256, %ecx
	jb	1b
	xorl	%ecx, %ecx
4:	movl	(%r8,%rcx,4), %eax
	leaq	(%r8,%rcx,4), %rdi
	movl	$7, %edx
5:	addq	$1024, %rdi
	movzbl	%al, %esi
	shrl	$8, %eax
	xorl	(%r8,%rsi,4), %eax
	movl	%eax, (%rdi)
	decl	%edx
	jne	5b
	incl	%ecx
	cmpl	$256, %ecx
	jb	4b
	leaq	u_msb(%rip), %r8
	xorl	%ecx, %ecx
6:	movl	%ecx, %eax
	shll	$24, %eax
	movl	$8, %edx
7:	addl	%eax, %eax
	jnc	8f
	xorl	$0x04c11db7, %eax
8:	decl	%edx
	jne	7b
	movl	%eax, (%r8,%rcx,4)
	incl	%ecx
	cmpl	$256, %ecx
	jb	6b
	leaq	u_c64(%rip), %r8
	movabsq	$0xC96C5795D7870F42, %r9
	xorl	%ecx, %ecx
10:	movl	%ecx, %eax
	movl	$8, %edx
11:	shrq	$1, %rax
	jnc	12f
	xorq	%r9, %rax
12:	decl	%edx
	jne	11b
	movq	%rax, (%r8,%rcx,8)
	incl	%ecx
	cmpl	$256, %ecx
	jb	10b
	movq	$1, u_made(%rip)
9:	ret

/* rdi how far back the format may look: a buffer for it */
	.type	u_buffer, @function
u_buffer:
	pushq	%rdi
	movq	u_base(%rip), %rdi
	call	free@PLT
	popq	%rdi
	movq	%rdi, u_win(%rip)
	addq	$AHEAD+SPARE+64, %rdi
	movq	%rdi, u_room(%rip)
	subq	$8, %rsp
	call	malloc@PLT
	addq	$8, %rsp
	testq	%rax, %rax
	je	u_bad
	movq	%rax, u_base(%rip)
	movq	%rax, u_sent(%rip)
	movq	%rax, %r14
	movq	%rax, %r15
	addq	u_room(%rip), %r15
	subq	$SPARE+64, %r15
	ret

/* SHA-256 of rsi bytes at rdi, after those before */
	.type	u_sha, @function
u_sha:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movq	u_sn(%rip), %r12
	addq	%rsi, u_sn(%rip)
	andl	$63, %r12d
	je	2f
	movl	$64, %edx			/* the block that was begun */
	subq	%r12, %rdx
	cmpq	%rbp, %rdx
	cmova	%rbp, %rdx
	leaq	u_sb(%rip), %rdi
	addq	%r12, %rdi
	addq	%rdx, %r12
	movq	%rbx, %rsi
	addq	%rdx, %rbx
	subq	%rdx, %rbp
	call	memcpy@PLT
	cmpq	$64, %r12
	jb	9f
	leaq	u_ss(%rip), %rdi
	leaq	u_sb(%rip), %rsi
	movl	$1, %edx
	call	sha256_go
2:	movq	%rbp, %rdx
	shrq	$6, %rdx
	je	3f
	leaq	u_ss(%rip), %rdi
	movq	%rbx, %rsi
	movq	%rbp, %rax
	andq	$-64, %rax
	addq	%rax, %rbx
	andl	$63, %ebp
	call	sha256_go
3:	leaq	u_sb(%rip), %rdi
	movq	%rbx, %rsi
	movq	%rbp, %rdx
	call	memcpy@PLT
9:	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* gives what there is, and keeps what may be looked back at. Only rax rcx rdx rsi rdi r8-r11 are lost */
	.type	u_flush, @function
u_flush:
	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movq	u_sent(%rip), %rbx
	movq	%r14, %rbp
	subq	%rbx, %rbp
	addq	%rbp, u_all(%rip)
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	movl	u_crc(%rip), %eax
	movq	u_how(%rip), %rcx
	cmpq	$1, %rcx
	jb	1f
	ja	11f
	call	u_sum
	movl	%eax, u_crc(%rip)
	jmp	1f
11:	cmpq	$2, %rcx
	jne	12f
	call	u_sum64
	jmp	1f
12:	cmpq	$3, %rcx
	jne	13f
	call	u_xxh
	jmp	1f
13:	call	u_sha
1:	testq	%rbp, %rbp
	je	2f
	movq	u_job(%rip), %rcx
	movl	24(%rcx), %edi
	movq	%rbx, %rsi
	movq	%rbp, %rdx
	call	write@PLT
	testq	%rax, %rax
	jle	3f
	addq	%rax, %rbx
	subq	%rax, %rbp
	jmp	1b
2:	movq	%r14, %rdx
	subq	u_base(%rip), %rdx
	cmpq	u_win(%rip), %rdx
	jbe	21f
	movq	u_win(%rip), %rdx
21:	movq	u_base(%rip), %rdi
	movq	%r14, %rsi
	subq	%rdx, %rsi
	leaq	(%rdi,%rdx), %r14
	movq	%r14, u_sent(%rip)
	call	memmove@PLT
	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
	ret
3:	call	__errno_location@PLT
	cmpl	$4, (%rax)
	je	1b
	movl	$3, %eax
	jmp	u_out

/* esi bytes from rdi back, to r14. There is room, and up to 16 more may be written. Lost: rax rcx rdx rsi rdi */
	.macro	BACK
	movq	%r14, %rax
	subq	u_base(%rip), %rax
	cmpq	%rax, %rdi
	ja	u_bad
	testq	%rdi, %rdi
	je	u_bad
	movq	%r14, %rax
	subq	%rdi, %rax
	leaq	(%r14,%rsi), %rdx		/* rdx = end */
	cmpq	$16, %rdi
	jb	92f
91:	movdqu	(%rax), %xmm0
	movdqu	%xmm0, (%r14)
	addq	$16, %rax
	addq	$16, %r14
	cmpq	%rdx, %r14
	jb	91b
	movq	%rdx, %r14
	jmp	94f
92:	/* close: what is written is read again */
93:	movb	(%rax), %cl
	movb	%cl, (%r14)
	incq	%rax
	incq	%r14
	cmpq	%rdx, %r14
	jb	93b
94:
	.endm

/* ---- bits from the lowest: deflate --------------------------------------------------------------------- */

/* at least 56 bits, zeros after the end of what comes in */
	.macro	MORE
	leaq	8(%r12), %rax
	cmpq	%r13, %rax
	ja	95f
	movq	(%r12), %rax
	movl	%ebp, %ecx
	shlq	%cl, %rax
	orq	%rax, %rbx
	movl	$63, %eax
	subl	%ebp, %eax
	shrl	$3, %eax
	addq	%rax, %r12
	orl	$56, %ebp
	jmp	96f
95:	call	u_slow
96:
	.endm
	.type	u_slow, @function
u_slow:
	movl	%ebp, %ecx			/* what is above them may be there already */
	movl	$1, %eax
	shlq	%cl, %rax
	decq	%rax
	andq	%rax, %rbx
1:	cmpl	$56, %ebp
	jae	3f
	xorl	%eax, %eax
	cmpq	%r13, %r12
	jae	2f
	movzbl	(%r12), %eax
	movl	%ebp, %ecx
	shlq	%cl, %rax
	orq	%rax, %rbx
2:	incq	%r12				/* past the end too: that is how it is noticed */
	addl	$8, %ebp
	jmp	1b
3:	leaq	-16(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	ret
	/* ecx bits > eax; they have to be there */
	.macro	TAKE
	movl	$1, %eax
	shll	%cl, %eax
	decl	%eax
	andl	%ebx, %eax
	shrq	%cl, %rbx
	subl	%ecx, %ebp
	.endm

/* rsi lengths of the codes (bytes, 0 to 15), edx how many, rdi table: 2 bytes for each value of the next bits, symbol*16+length
 * > ecx how many bits. An empty place is 0 */
	.type	u_codes, @function
u_codes:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	leaq	u_cnt(%rip), %r8
	pxor	%xmm0, %xmm0
	movdqu	%xmm0, (%r8)
	movdqu	%xmm0, 16(%r8)
	movdqu	%xmm0, 32(%r8)
	movdqu	%xmm0, 48(%r8)
	xorl	%eax, %eax
1:	cmpl	%edx, %eax
	jae	2f
	movzbl	(%rsi,%rax), %ecx
	incl	(%r8,%rcx,4)
	incl	%eax
	jmp	1b
2:	movl	$0, (%r8)
	/* the first code of each length, and the longest */
	xorl	%eax, %eax
	xorl	%r9d, %r9d			/* r9 = longest */
	movl	$1, %ecx
3:	movl	(%r8,%rcx,4), %r10d
	addl	%eax, %eax
	movl	%eax, 64(%r8,%rcx,4)
	addl	%r10d, %eax
	testl	%r10d, %r10d
	je	31f
	movl	%ecx, %r9d
31:	movl	$1, %r11d
	shll	%cl, %r11d
	cmpl	%r11d, %eax
	ja	u_bad				/* more codes than there can be */
	incl	%ecx
	cmpl	$16, %ecx
	jb	3b
	cmpl	$32768, %eax			/* fewer codes than there have to be: only when there is one, or none */
	je	32f
	cmpl	$1, %r9d
	ja	u_bad
32:	testl	%r9d, %r9d
	jne	4f
	movl	$1, %r9d
4:	movl	%r9d, %ecx
	movl	$1, %r12d
	shll	%cl, %r12d			/* r12 = size of the table */
	pushq	%rdi
	movl	%r12d, %ecx
	xorl	%eax, %eax
	rep stosw
	popq	%rdi
	xorl	%r10d, %r10d			/* r10 = symbol */
5:	cmpl	%edx, %r10d
	jae	9f
	movzbl	(%rsi,%r10), %ecx
	testl	%ecx, %ecx
	je	8f
	movl	64(%r8,%rcx,4), %eax
	incl	64(%r8,%rcx,4)
	/* its bits the other way round */
	xorl	%r11d, %r11d
	movl	%ecx, %ebx
6:	shrl	$1, %eax
	adcl	%r11d, %r11d
	decl	%ebx
	jne	6b
	movl	%r10d, %eax
	shll	$4, %eax
	orl	%ecx, %eax
	movl	$1, %ebp
	shll	%cl, %ebp
7:	movw	%ax, (%rdi,%r11,2)
	addl	%ebp, %r11d
	cmpl	%r12d, %r11d
	jb	7b
8:	incl	%r10d
	jmp	5b
9:	movl	%r9d, %ecx
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* one stream of deflate, from r12 on. 0 last block  4 codes  8 distances  16 mask of the first table  24 of the second */
	.type	u_deflate, @function
u_deflate:
	subq	$56, %rsp
	xorl	%ebx, %ebx
	xorl	%ebp, %ebp
.Lud_block:
	cmpq	%r15, %r14
	jb	1f
	call	u_flush
1:	MORE
	movl	$1, %ecx
	TAKE
	movl	%eax, (%rsp)
	movl	$2, %ecx
	TAKE
	cmpl	$1, %eax
	jb	.Lud_plain
	je	.Lud_fixed
	cmpl	$2, %eax
	jne	u_bad
	movl	$5, %ecx
	TAKE
	addl	$257, %eax
	movl	%eax, 4(%rsp)
	movl	$5, %ecx
	TAKE
	incl	%eax
	movl	%eax, 8(%rsp)
	movl	$4, %ecx
	TAKE
	leal	4(%rax), %r9d
	leaq	u_len(%rip), %r10
	movq	$0, (%r10)
	movq	$0, 8(%r10)
	movl	$0, 16(%r10)
	xorl	%r8d, %r8d
2:	MORE
	movl	$3, %ecx
	TAKE
	leaq	u_order(%rip), %rdx
	movzbl	(%rdx,%r8), %edx
	movb	%al, (%r10,%rdx)
	incl	%r8d
	cmpl	%r9d, %r8d
	jb	2b
	movq	%r10, %rsi
	movl	$19, %edx
	leaq	u_t1(%rip), %rdi
	call	u_codes
	movl	$1, %eax
	shll	%cl, %eax
	decl	%eax
	movl	%eax, 16(%rsp)
	xorl	%r8d, %r8d
	movl	4(%rsp), %r9d
	addl	8(%rsp), %r9d
	leaq	u_len(%rip), %r10
	leaq	u_t1(%rip), %rdi
3:	cmpl	%r9d, %r8d
	jae	7f
	MORE
	movl	16(%rsp), %edx
	andl	%ebx, %edx
	movzwl	(%rdi,%rdx,2), %edx
	movl	%edx, %ecx
	andl	$15, %ecx
	je	u_bad
	shrq	%cl, %rbx
	subl	%ecx, %ebp
	shrl	$4, %edx
	cmpl	$16, %edx
	jae	4f
	movb	%dl, 32(%r10,%r8)
	incl	%r8d
	jmp	3b
4:	movl	$3, %esi
	jne	5f
	testl	%r8d, %r8d
	je	u_bad
	movl	$2, %ecx
	TAKE
	movzbl	31(%r10,%r8), %edx
	jmp	6f
5:	movl	$3, %ecx
	cmpl	$17, %edx
	movl	$0, %edx
	je	51f
	movl	$7, %ecx
	movl	$11, %esi
51:	TAKE
6:	addl	%esi, %eax
61:	cmpl	%r9d, %r8d
	jae	u_bad
	movb	%dl, 32(%r10,%r8)
	incl	%r8d
	decl	%eax
	jne	61b
	jmp	3b
7:	leaq	32(%r10), %rsi
	jmp	.Lud_tables
.Lud_fixed:
	leaq	u_len+32(%rip), %rsi
	xorl	%eax, %eax
1:	movl	$8, %ecx
	cmpl	$144, %eax
	jb	2f
	incl	%ecx
	cmpl	$256, %eax
	jb	2f
	movl	$7, %ecx
	cmpl	$280, %eax
	jb	2f
	movl	$8, %ecx
2:	movb	%cl, (%rsi,%rax)
	incl	%eax
	cmpl	$288, %eax
	jb	1b
3:	movb	$5, (%rsi,%rax)
	incl	%eax
	cmpl	$320, %eax
	jb	3b
	movl	$288, 4(%rsp)
	movl	$32, 8(%rsp)
.Lud_tables:
	movq	%rsi, 32(%rsp)
	leaq	u_t1(%rip), %rdi
	movl	4(%rsp), %edx
	call	u_codes
	movl	$1, %eax
	shll	%cl, %eax
	decl	%eax
	movl	%eax, 16(%rsp)
	movq	32(%rsp), %rsi
	movl	4(%rsp), %eax
	addq	%rax, %rsi
	leaq	u_t2(%rip), %rdi
	movl	8(%rsp), %edx
	call	u_codes
	movl	$1, %eax
	shll	%cl, %eax
	decl	%eax
	movl	%eax, 24(%rsp)
	leaq	u_t1(%rip), %r8
	leaq	u_t2(%rip), %r9
	movl	16(%rsp), %r10d
	movl	24(%rsp), %r11d
	.balign	16
.Lud_sym:
	cmpq	%r15, %r14
	jae	.Lud_empty
.Lud_sym2:
	MORE
1:	movl	%r10d, %edx
	andl	%ebx, %edx
	movzwl	(%r8,%rdx,2), %edx
	movl	%edx, %ecx
	andl	$15, %ecx
	je	u_bad
	shrq	%cl, %rbx
	subl	%ecx, %ebp
	shrl	$4, %edx
	cmpl	$256, %edx
	jae	2f
	movb	%dl, (%r14)
	incq	%r14
	cmpl	$48, %ebp			/* enough for a length and a distance */
	jae	1b
	jmp	.Lud_sym
2:	je	.Lud_end
	subl	$257, %edx
	cmpl	$28, %edx
	ja	u_bad
	leaq	u_lens(%rip), %rsi
	movzwl	2(%rsi,%rdx,4), %ecx
	movzwl	(%rsi,%rdx,4), %esi
	TAKE
	addl	%eax, %esi
	movl	%r11d, %edx
	andl	%ebx, %edx
	movzwl	(%r9,%rdx,2), %edx
	movl	%edx, %ecx
	andl	$15, %ecx
	je	u_bad
	shrq	%cl, %rbx
	subl	%ecx, %ebp
	shrl	$4, %edx
	cmpl	$29, %edx
	ja	u_bad
	leaq	u_dist(%rip), %rdi
	movzwl	2(%rdi,%rdx,4), %ecx
	movzwl	(%rdi,%rdx,4), %edi
	TAKE
	addl	%eax, %edi
	BACK
	jmp	.Lud_sym
.Lud_empty:
	call	u_flush
	leaq	u_t1(%rip), %r8
	leaq	u_t2(%rip), %r9
	movl	16(%rsp), %r10d
	movl	24(%rsp), %r11d
	jmp	.Lud_sym2
.Lud_plain:
	movl	%ebp, %ecx			/* whole bytes that were read go back */
	shrl	$3, %ecx
	subq	%rcx, %r12
	xorl	%ebx, %ebx
	xorl	%ebp, %ebp
	leaq	4(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movzwl	(%r12), %edx
	movzwl	2(%r12), %ecx
	xorl	$0xffff, %ecx
	cmpl	%ecx, %edx
	jne	u_bad
	addq	$4, %r12
	leaq	(%r12,%rdx), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movq	%r12, %rsi
	movq	%rax, %r12
	movq	%r14, %rdi
	addq	%rdx, %r14
	call	memcpy@PLT
.Lud_end:
	cmpl	$0, (%rsp)
	je	.Lud_block
	movl	%ebp, %ecx
	shrl	$3, %ecx
	subq	%rcx, %r12
	cmpq	%r13, %r12
	ja	u_bad
	addq	$56, %rsp
	ret

	.type	u_gzip, @function
u_gzip:
	subq	$24, %rsp
	movq	$1, u_how(%rip)
	movl	$32768, %edi
	call	u_buffer
1:	leaq	18(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	cmpw	$0x8b1f, (%r12)
	jne	u_bad
	cmpb	$8, 2(%r12)
	jne	u_new
	movzbl	3(%r12), %edx
	movl	%edx, 8(%rsp)
	testb	$0xe0, %dl
	jne	u_new
	movq	%r12, 16(%rsp)
	addq	$10, %r12
	testb	$4, %dl
	je	2f
	movzwl	(%r12), %eax
	leaq	2(%r12,%rax), %r12
	cmpq	%r13, %r12
	ja	u_bad
2:	movl	$2, %ecx			/* the name and a comment, each to its zero */
3:	testb	$8, %dl
	je	5f
4:	cmpq	%r13, %r12
	jae	u_bad
	incq	%r12
	cmpb	$0, -1(%r12)
	jne	4b
5:	shrl	$1, %edx
	decl	%ecx
	jne	3b
	testb	$2, 8(%rsp)			/* the header may have a sum of its own */
	je	7f
	movq	16(%rsp), %rdi
	movq	%r12, %rsi
	subq	%rdi, %rsi
	movl	$-1, %eax
	call	u_sum
	notl	%eax
	cmpw	(%r12), %ax
	jne	u_bad
	addq	$2, %r12
	cmpq	%r13, %r12
	ja	u_bad
7:
	movl	$0xffffffff, u_crc(%rip)
	movq	u_all(%rip), %rax
	movq	%rax, (%rsp)
	call	u_deflate
	call	u_flush
	leaq	8(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movl	u_crc(%rip), %eax
	notl	%eax
	cmpl	(%r12), %eax
	jne	u_bad
	movq	u_all(%rip), %rax
	subq	(%rsp), %rax
	cmpl	4(%r12), %eax
	jne	u_bad
	addq	$8, %r12
6:	cmpq	%r13, %r12
	jae	8f
	cmpb	$0, (%r12)			/* another one after it, or zeros up to the end */
	jne	1b
61:	incq	%r12
	cmpq	%r13, %r12
	jae	8f
	cmpb	$0, (%r12)
	je	61b
	jmp	u_bad
8:	addq	$24, %rsp
	ret

/* ---- bits from the highest: bzip2 --------------------------------------------------------------------------- */

	.macro	HMORE				/* at least 56, at the top of rbx */
	leaq	8(%r12), %rax
	cmpq	%r13, %rax
	ja	95f
	movq	(%r12), %rax
	bswapq	%rax
	movl	%ebp, %ecx
	shrq	%cl, %rax
	orq	%rax, %rbx
	movl	$63, %eax
	subl	%ebp, %eax
	shrl	$3, %eax
	addq	%rax, %r12
	orl	$56, %ebp
	jmp	96f
95:	call	u_hslow
96:
	.endm
	.type	u_hslow, @function
u_hslow:
	cmpl	$0, %ebp
	jne	1f
	xorl	%ebx, %ebx
	jmp	2f
1:	movl	$64, %ecx
	subl	%ebp, %ecx
	shrq	%cl, %rbx
	shlq	%cl, %rbx
2:	cmpl	$56, %ebp
	jae	4f
	cmpq	%r13, %r12
	jae	3f
	movzbl	(%r12), %eax
	movl	$56, %ecx
	subl	%ebp, %ecx
	shlq	%cl, %rax
	orq	%rax, %rbx
3:	incq	%r12
	addl	$8, %ebp
	jmp	2b
4:	leaq	-16(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	ret
	.macro	HTAKE n				/* n bits, 1 to 32 > eax */
	movq	%rbx, %rax
	shrq	$64-\n, %rax
	shlq	$\n, %rbx
	subl	$\n, %ebp
	.endm

	.bss
	.balign	64
b_tt:	.skip	8				/* 900,000 numbers of 4 bytes */
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
b_sel:	.skip	18002+64	
	.popsection
b_mtf:	.skip	256
b_seq:	.skip	256
b_len:	.skip	6*260
b_base:	.skip	6*24*4				/* for each table and length: the last code, aligned to the top of 20 bits, + 1 */
b_from:	.skip	6*24*4				/* what to take from a code for its place among the symbols */
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
b_sym:	.skip	6*260*2	
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
b_fast:	.skip	6*1024*2	/* for the next 10 bits: symbol*32+length, 0 when it is longer */
	.popsection
b_cnt:	.skip	260*4
	.text

/* 0 level*100000  8 sum of all  16 sum of the block  20 start  24 letters in use  28 tables  32 how many choices  36 ways out
 * 40 number of the choice  48 how many in the block  56 run */
	.type	u_bzip2, @function
u_bzip2:
	subq	$72, %rsp
	movl	$65536, %edi
	call	u_buffer
	cmpq	$0, b_tt(%rip)
	jne	.Lbz_file
	movl	$3600064, %edi
	call	malloc@PLT
	movq	%rax, b_tt(%rip)
.Lbz_file:
	leaq	14(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movl	(%r12), %eax
	andl	$0xffffff, %eax
	cmpl	$0x685a42, %eax			/* BZh */
	jne	u_bad
	movzbl	3(%r12), %eax
	subl	$'1', %eax
	cmpl	$8, %eax
	ja	u_bad
	incl	%eax
	imull	$100000, %eax
	movl	%eax, (%rsp)
	addq	$4, %r12
	xorl	%ebx, %ebx
	xorl	%ebp, %ebp
	movl	$0, 8(%rsp)
.Lbz_block:
	HMORE
	HTAKE	24
	movl	%eax, %edx
	HTAKE	24
	movl	%eax, 56(%rsp)
	movl	%edx, 60(%rsp)
	HMORE
	HTAKE	32
	movl	%eax, 16(%rsp)
	movl	60(%rsp), %edx
	movl	56(%rsp), %ecx
	cmpl	$0x314159, %edx
	jne	.Lbz_last
	cmpl	$0x265359, %ecx
	jne	u_bad
	HTAKE	1
	testl	%eax, %eax
	jne	u_new				/* an old way of mixing it */
	HMORE
	HTAKE	24
	movl	%eax, 20(%rsp)
	/* the letters that are there: 16 bits for groups of 16 */
	HTAKE	16
	movl	%eax, %r8d
	xorl	%r9d, %r9d			/* r9 = group */
	xorl	%r10d, %r10d			/* r10 = how many */
	leaq	b_seq(%rip), %r11
1:	btl	$15, %r8d
	jnc	3f
	HMORE
	HTAKE	16
	movl	%eax, %edx
	xorl	%ecx, %ecx
2:	btl	$15, %edx
	jnc	21f
	movl	%r9d, %eax
	shll	$4, %eax
	addl	%ecx, %eax
	movb	%al, (%r11,%r10)
	incl	%r10d
21:	addl	%edx, %edx
	incl	%ecx
	cmpl	$16, %ecx
	jb	2b
3:	addl	%r8d, %r8d
	incl	%r9d
	cmpl	$16, %r9d
	jb	1b
	testl	%r10d, %r10d
	je	u_bad
	addl	$2, %r10d
	movl	%r10d, 24(%rsp)
	HMORE
	HTAKE	3
	leal	-2(%rax), %ecx
	cmpl	$4, %ecx
	ja	u_bad
	movl	%eax, 28(%rsp)
	HTAKE	15
	testl	%eax, %eax
	je	u_bad
	movl	%eax, 32(%rsp)
	/* which table each 50 symbols use: moved to the front each time */
	leaq	b_mtf(%rip), %rdi
	movl	$0x03020100, (%rdi)
	movl	$0x07060504, 4(%rdi)
	xorl	%r8d, %r8d
4:	HMORE
	xorl	%edx, %edx
41:	HTAKE	1
	testl	%eax, %eax
	je	42f
	incl	%edx
	cmpl	28(%rsp), %edx
	jae	u_bad
	jmp	41b
42:	movb	(%rdi,%rdx), %al
43:	testl	%edx, %edx
	je	44f
	movb	-1(%rdi,%rdx), %cl
	movb	%cl, (%rdi,%rdx)
	decl	%edx
	jmp	43b
44:	movb	%al, (%rdi)
	cmpl	$18002, %r8d			/* more of them than are needed: read over */
	jae	45f
	leaq	b_sel(%rip), %rcx
	movb	%al, (%rcx,%r8)
45:	incl	%r8d
	cmpl	32(%rsp), %r8d
	jb	4b
	/* the lengths of the codes */
	xorl	%r8d, %r8d			/* r8 = table */
5:	HMORE
	HTAKE	5
	movl	%eax, %edx
	xorl	%r9d, %r9d			/* r9 = symbol */
	imull	$260, %r8d, %r10d
	leaq	b_len(%rip), %r11
	addq	%r10, %r11
51:	HMORE
52:	leal	-1(%rdx), %ecx
	cmpl	$19, %ecx
	ja	u_bad
	HTAKE	1
	testl	%eax, %eax
	je	53f
	HTAKE	1
	leal	(%rax,%rax), %ecx
	incl	%edx
	subl	%ecx, %edx
	cmpl	$8, %ebp
	jae	52b
	jmp	51b
53:	movb	%dl, (%r11,%r9)
	incl	%r9d
	cmpl	24(%rsp), %r9d
	jb	51b
	movl	%r8d, %edi
	pushq	%r8
	subq	$8, %rsp
	movl	24+16(%rsp), %esi
	call	b_table
	addq	$8, %rsp
	popq	%r8
	incl	%r8d
	cmpl	28(%rsp), %r8d
	jb	5b
	/* the symbols */
	leaq	b_mtf(%rip), %rdi
	leaq	b_seq(%rip), %rsi
	movl	$64, %ecx
	rep movsl
	leaq	b_cnt(%rip), %rdi
	xorl	%eax, %eax
	movl	$256, %ecx
	rep stosl
	movl	$0, 40(%rsp)
	movl	$0, 56(%rsp)
	movl	$1, 60(%rsp)			/* what the next part of a run is worth */
	xorl	%r10d, %r10d			/* r10 = how many letters */
	xorl	%r11d, %r11d			/* r11 = symbols left with this table */
	movq	b_tt(%rip), %rdi
.Lbz_sym:
	testl	%r11d, %r11d
	jne	1f
	movl	40(%rsp), %eax
	cmpl	32(%rsp), %eax
	jae	u_bad
	leaq	b_sel(%rip), %rcx
	movzbl	(%rcx,%rax), %r8d
	incl	40(%rsp)
	movl	$50, %r11d
	imull	$2048, %r8d, %r9d
	leaq	b_fast(%rip), %rcx
	addq	%rcx, %r9
1:	decl	%r11d
	cmpl	$20, %ebp
	jae	2f
	HMORE
2:	movq	%rbx, %rax
	shrq	$54, %rax
	movzwl	(%r9,%rax,2), %edx
	movl	%edx, %ecx
	andl	$31, %ecx
	je	3f
	shrl	$5, %edx
	jmp	5f
3:	/* longer than 10 bits */
	movq	%rbx, %rax
	shrq	$44, %rax			/* 20 bits */
	imull	$96, %r8d, %esi
	leaq	b_base(%rip), %rdx
	addq	%rdx, %rsi
	movl	$11, %ecx
4:	cmpl	$20, %ecx
	ja	u_bad
	cmpl	(%rsi,%rcx,4), %eax
	jb	41f
	incl	%ecx
	jmp	4b
41:	movl	%ecx, %edx
	movl	$20, %ecx
	subl	%edx, %ecx
	shrl	%cl, %eax
	movl	%edx, %ecx
	subl	b_from-b_base(%rsi,%rcx,4), %eax
	cmpl	$258, %eax
	jae	u_bad
	imull	$520, %r8d, %esi
	leaq	b_sym(%rip), %rdx
	addq	%rdx, %rsi
	movzwl	(%rsi,%rax,2), %edx
5:	shlq	%cl, %rbx
	subl	%ecx, %ebp
	cmpl	$1, %edx
	ja	6f
	/* a run of the letter in front: 0 adds what a part is worth, 1 twice that */
	movl	60(%rsp), %eax
	leal	1(%rdx), %ecx
	imull	%eax, %ecx
	addl	%ecx, 56(%rsp)
	addl	%eax, %eax
	movl	%eax, 60(%rsp)
	cmpl	$0x200000, %eax
	ja	u_bad
	jmp	.Lbz_sym
6:	movl	56(%rsp), %ecx
	testl	%ecx, %ecx
	je	8f
	movl	$0, 56(%rsp)
	movl	$1, 60(%rsp)
	leal	(%r10,%rcx), %eax
	cmpl	(%rsp), %eax
	ja	u_bad
	movzbl	b_mtf(%rip), %eax
	leaq	b_cnt(%rip), %rsi
	addl	%ecx, (%rsi,%rax,4)
7:	movl	%eax, (%rdi,%r10,4)
	incl	%r10d
	decl	%ecx
	jne	7b
8:	leal	1(%rdx), %eax
	cmpl	24(%rsp), %eax
	je	.Lbz_made
	ja	u_bad
	/* symbol n: the letter at place n-1, that goes to the front */
	leaq	b_mtf(%rip), %rsi
	decl	%edx
	movzbl	(%rsi,%rdx), %eax
81:	cmpl	$8, %edx
	jb	82f
	movq	-8(%rsi,%rdx), %rcx
	movq	%rcx, -7(%rsi,%rdx)
	subl	$8, %edx
	jmp	81b
82:	testl	%edx, %edx
	je	83f
	movb	-1(%rsi,%rdx), %cl
	movb	%cl, (%rsi,%rdx)
	decl	%edx
	jmp	82b
83:	movb	%al, (%rsi)
	cmpl	(%rsp), %r10d
	jae	u_bad
	movl	%eax, (%rdi,%r10,4)
	leaq	b_cnt(%rip), %rsi
	incl	(%rsi,%rax,4)
	incl	%r10d
	jmp	.Lbz_sym
.Lbz_made:
	cmpl	%r10d, 20(%rsp)
	jae	u_bad
	/* where the lines of each letter start; then each place says which one comes after it (bits 8 up) and its letter */
	leaq	b_cnt(%rip), %rsi
	xorl	%eax, %eax
	xorl	%ecx, %ecx
1:	movl	(%rsi,%rcx,4), %edx
	movl	%eax, (%rsi,%rcx,4)
	addl	%edx, %eax
	incl	%ecx
	cmpl	$256, %ecx
	jb	1b
	xorl	%ecx, %ecx
2:	movzbl	(%rdi,%rcx,4), %eax
	movl	(%rsi,%rax,4), %edx
	incl	(%rsi,%rax,4)
	movl	%ecx, %eax
	shll	$8, %eax
	orl	%eax, (%rdi,%rdx,4)
	incl	%ecx
	cmpl	%r10d, %ecx
	jb	2b
	movl	20(%rsp), %eax
	movl	(%rdi,%rax,4), %r8d
	shrl	$8, %r8d			/* r8 = place */
	movl	$-1, %r9d			/* r9 = sum */
	movl	$-1, %r11d			/* r11 = the letter before */
	movl	%r10d, 48(%rsp)
	movl	$0, 52(%rsp)			/* how many times it came */
3:	cmpq	%r15, %r14
	jb	31f
	movq	%r8, 56(%rsp)
	movl	%r9d, 36(%rsp)
	movl	%r11d, 40(%rsp)
	call	u_flush
	movq	56(%rsp), %r8
	movl	36(%rsp), %r9d
	movl	40(%rsp), %r11d
	movq	b_tt(%rip), %rdi
31:	leaq	u_msb(%rip), %rsi
	movl	$256, %r10d			/* so many before looking at the room again */
4:	cmpl	$0, 48(%rsp)
	je	7f
	decl	48(%rsp)
	cmpl	$900000, %r8d
	jae	u_bad
	movl	(%rdi,%r8,4), %r8d
	movzbl	%r8b, %eax
	shrl	$8, %r8d
	cmpl	$4, 52(%rsp)
	je	6f
	cmpl	%r11d, %eax
	je	41f
	movl	$0, 52(%rsp)
	movl	%eax, %r11d
41:	incl	52(%rsp)
	movb	%al, (%r14)
	incq	%r14
	movl	%r9d, %ecx
	shrl	$24, %ecx
	xorl	%eax, %ecx
	shll	$8, %r9d
	xorl	(%rsi,%rcx,4), %r9d
	decl	%r10d
	jne	4b
	jmp	3b
6:	/* after four of the same one: how many more */
	movl	$0, 52(%rsp)
	movl	%eax, %edx
61:	testl	%edx, %edx
	je	62f
	movb	%r11b, (%r14)
	incq	%r14
	movl	%r9d, %ecx
	shrl	$24, %ecx
	xorl	%r11d, %ecx
	shll	$8, %r9d
	xorl	(%rsi,%rcx,4), %r9d
	decl	%edx
	jmp	61b
62:	movl	$-1, %r11d
	decl	%r10d
	jne	4b
	jmp	3b
7:	notl	%r9d
	cmpl	16(%rsp), %r9d
	jne	u_bad
	movl	8(%rsp), %eax
	roll	$1, %eax
	xorl	%r9d, %eax
	movl	%eax, 8(%rsp)
	jmp	.Lbz_block
.Lbz_last:
	cmpl	$0x177245, %edx
	jne	u_bad
	cmpl	$0x385090, %ecx
	jne	u_bad
	movl	8(%rsp), %eax
	cmpl	16(%rsp), %eax
	jne	u_bad
	movl	%ebp, %ecx
	shrl	$3, %ecx
	subq	%rcx, %r12
	cmpq	%r13, %r12
	ja	u_bad
	call	u_flush
	cmpq	%r13, %r12
	jae	9f
	cmpb	$0, (%r12)			/* another one after it, or zeros up to the end */
	jne	.Lbz_file
82:	incq	%r12
	cmpq	%r13, %r12
	jae	9f
	cmpb	$0, (%r12)
	je	82b
	jmp	u_bad
9:	addq	$72, %rsp
	ret

/* edi a table, esi how many symbols: what is needed to read its codes. All but rdi rsi r12-r15 rbx rbp may be lost */
	.type	b_table, @function
b_table:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	imull	$260, %edi, %eax
	leaq	b_len(%rip), %r8
	addq	%rax, %r8			/* r8 = lengths */
	imull	$520, %edi, %eax
	leaq	b_sym(%rip), %r9
	addq	%rax, %r9			/* r9 = symbols, by code */
	imull	$96, %edi, %eax
	leaq	b_base(%rip), %r10
	addq	%rax, %r10			/* r10 = limits; what to take is b_from-b_base after them */
	imull	$2048, %edi, %eax
	leaq	b_fast(%rip), %r11
	addq	%rax, %r11
	movq	%r11, %rdi
	xorl	%eax, %eax
	movl	$256, %ecx
	rep stosq
	xorl	%ebx, %ebx			/* rbx = place among the symbols */
	xorl	%ebp, %ebp			/* rbp = next code */
	movl	$1, %ecx			/* rcx = length */
1:	addl	%ebp, %ebp
	movl	%ebp, %eax
	subl	%ebx, %eax
	movl	%eax, b_from-b_base(%r10,%rcx,4)
	xorl	%edx, %edx			/* rdx = symbol */
2:	cmpl	%esi, %edx
	jae	5f
	movzbl	(%r8,%rdx), %eax
	cmpl	%ecx, %eax
	jne	4f
	movw	%dx, (%r9,%rbx,2)
	cmpl	$10, %ecx
	ja	3f
	/* every value of 10 bits that starts with it */
	movl	%ecx, %r12d
	movl	$10, %ecx
	subl	%r12d, %ecx
	movl	%ebp, %r13d
	shll	%cl, %r13d
	movl	$1, %r14d
	shll	%cl, %r14d
	movl	%edx, %eax
	shll	$5, %eax
	orl	%r12d, %eax
	movl	%r12d, %ecx
21:	cmpl	$1024, %r13d
	jae	u_bad
	movw	%ax, (%r11,%r13,2)
	incl	%r13d
	decl	%r14d
	jne	21b
3:	incl	%ebx
	incl	%ebp
4:	incl	%edx
	jmp	2b
5:	movl	%ecx, %r12d
	movl	$20, %ecx
	subl	%r12d, %ecx
	movl	%ebp, %eax
	shll	%cl, %eax
	cmpl	$0x100000, %eax
	ja	u_bad
	movl	%r12d, %ecx
	movl	%eax, (%r10,%rcx,4)
	incl	%ecx
	cmpl	$20, %ecx
	jbe	1b
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* ---- zstd ---------------------------------------------------------------------------------------------------------
 * Its bits are read from the end to the start: rbp is where a stream of them starts, rbx how many are left. Before the start there
 * are zeros. */

	.bss
	.balign	64
z_lit:	.skip	8				/* the letters of a block: 128 KB */
z_litn:	.skip	8
z_end:	.skip	8				/* end of the block */
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
z_huf:	.skip	4096*2	/* for the next bits: letter + 256*how many bits it takes */
	.popsection
z_hbit:	.skip	8				/* how many bits, 0: no table yet */
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
z_ll:	.skip	8+512*8	/* a table: how many bits at its start; then new state (2), bits (1), code (1), and 4 spare */
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
z_of:	.skip	8+512*8	
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
z_ml:	.skip	8+512*8	
	.popsection
z_w:	.skip	8+64*8
z_wt:	.skip	256+8				/* weights */
z_norm:	.skip	256*2
z_next:	.skip	256*2
z_rep:	.skip	24
	.text

	.macro	ZGET				/* ecx bits (0 to 56) > rax. rdx is lost */
	subq	%rcx, %rbx
	js	97f
	movq	%rbx, %rax
	shrq	$3, %rax
	movq	(%rbp,%rax), %rax
	movl	%ecx, %edx
	movl	%ebx, %ecx
	andl	$7, %ecx
	shrq	%cl, %rax
	leaq	u_mask(%rip), %rcx
	andq	(%rcx,%rdx,8), %rax
	jmp	98f
97:	call	z_before
98:
	.endm
	.type	z_before, @function
z_before:				/* part of them, or all, are before the start */
	movq	%rbx, %rax
	negq	%rax				/* so many are missing */
	cmpq	%rcx, %rax
	jae	1f
	subl	%eax, %ecx			/* so many are there: the first ones of the stream */
	leaq	u_mask(%rip), %rdx
	movq	(%rdx,%rcx,8), %rdx
	andq	(%rbp), %rdx
	movl	%eax, %ecx
	movq	%rdx, %rax
	shlq	%cl, %rax
	ret
1:	xorl	%eax, %eax
	cmpq	$-64, %rbx
	jl	u_bad				/* far out: it is broken */
	ret

/* rdi start, rsi end of a stream > rbp rbx. Its last byte has a 1 before the bits */
	.type	z_bits, @function
z_bits:
	cmpq	%rdi, %rsi
	jbe	u_bad
	movzbl	-1(%rsi), %eax
	testl	%eax, %eax
	je	u_bad
	bsrl	%eax, %eax
	movq	%rdi, %rbp
	subq	%rdi, %rsi
	leaq	-8(%rax,%rsi,8), %rbx
	ret

/* how often each code comes, as it is written before a table: from r12, no later than z_end. ecx most bits of a table, edi how many
 * codes there may be > z_norm, esi how many bits, edi how many codes; r12 after it.
 * rbx bits that were read and are not used (their number in ebp)  r8 what is left  r9 code  r10 width */
	.type	z_norms, @function
z_norms:
	pushq	%r14
	pushq	%r15
	pushq	%rdi
	movl	%ecx, %r15d
	movq	%r12, %r14			/* r14 = start; rbx = which bit */
	xorl	%ebx, %ebx
	call	.Lzn_load
	andl	$15, %eax
	addl	$5, %eax
	cmpl	%r15d, %eax
	ja	u_bad
	movl	%eax, %r15d
	addl	$4, %ebx
	movl	%eax, %ecx
	movl	$1, %r8d
	shll	%cl, %r8d
	incl	%r8d				/* r8 = left + 1 */
	xorl	%r9d, %r9d
1:	cmpl	$1, %r8d
	jle	6f
	cmpl	(%rsp), %r9d
	jae	u_bad
	/* a number from 0 to left: the small ones take one bit less */
	call	.Lzn_load
	bsrl	%r8d, %ecx			/* r8 is above 1. ecx = bits - 1 */
	movl	$1, %edx
	shll	%cl, %edx			/* edx = threshold */
	leal	-1(%rdx,%rdx), %esi
	subl	%r8d, %esi			/* esi = how many short ones */
	leal	-1(%rdx), %r10d
	andl	%eax, %r10d
	cmpl	%esi, %r10d
	jae	2f
	addl	%ecx, %ebx
	jmp	3f
2:	leal	-1(%rdx,%rdx), %r10d
	andl	%eax, %r10d
	leal	1(%rbx,%rcx), %ebx
	cmpl	%edx, %r10d
	jb	3f
	subl	%esi, %r10d
3:	decl	%r10d				/* -1: less than once */
	leaq	z_norm(%rip), %rcx
	movw	%r10w, (%rcx,%r9,2)
	incl	%r9d
	movl	%r10d, %eax
	testl	%eax, %eax
	jns	4f
	negl	%eax
4:	subl	%eax, %r8d
	testl	%r10d, %r10d
	jne	1b
	/* zeros: 2 bits say how many more, 3 that others follow */
5:	call	.Lzn_load
	andl	$3, %eax
	addl	$2, %ebx
	movl	%eax, %edx
51:	testl	%edx, %edx
	je	52f
	cmpl	(%rsp), %r9d
	jae	u_bad
	leaq	z_norm(%rip), %rcx
	movw	$0, (%rcx,%r9,2)
	incl	%r9d
	decl	%edx
	jmp	51b
52:	cmpl	$3, %eax
	je	5b
	jmp	1b
6:	jne	u_bad
	leal	7(%rbx), %eax
	shrl	$3, %eax
	leaq	(%r14,%rax), %r12
	cmpq	z_end(%rip), %r12
	ja	u_bad
	movl	%r15d, %esi
	movl	%r9d, %edi
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	ret
.Lzn_load:				/* the next 25 bits or more > eax */
	movl	%ebx, %eax
	shrl	$3, %eax
	addq	%r14, %rax
	cmpq	z_end(%rip), %rax
	ja	u_bad
	movq	(%rax), %rax
	movl	%ebx, %ecx
	andl	$7, %ecx
	shrq	%cl, %rax
	ret

/* a table of z_norm: esi bits, edi how many codes, r8 where. All but r12-r15 are lost */
	.type	z_table, @function
z_table:
	movq	%rsi, (%r8)
	addq	$8, %r8
	movl	%esi, %ecx
	movl	$1, %r9d
	shll	%cl, %r9d			/* r9 = size */
	leal	-1(%r9), %r10d			/* r10 = the last free place */
	leaq	z_norm(%rip), %rax
	leaq	z_next(%rip), %rbx
	xorl	%ecx, %ecx
1:	movswl	(%rax,%rcx,2), %edx
	cmpl	$-1, %edx
	jne	2f
	testl	%r10d, %r10d
	js	u_bad
	movb	%cl, 3(%r8,%r10,8)
	decl	%r10d
	movl	$1, %edx
2:	movw	%dx, (%rbx,%rcx,2)
	incl	%ecx
	cmpl	%edi, %ecx
	jb	1b
	/* the others all over it, always the same step apart */
	movl	%r9d, %edx
	shrl	$1, %edx
	movl	%r9d, %r11d
	shrl	$3, %r11d
	leal	3(%rdx,%r11), %r11d		/* r11 = step */
	xorl	%edx, %edx			/* rdx = place */
	xorl	%ecx, %ecx
3:	movswl	(%rax,%rcx,2), %ebp
	testl	%ebp, %ebp
	jle	5f
4:	movb	%cl, 3(%r8,%rdx,8)
41:	addl	%r11d, %edx
	leal	-1(%r9), %ebx
	andl	%ebx, %edx
	cmpl	%r10d, %edx
	ja	41b
	decl	%ebp
	jne	4b
5:	incl	%ecx
	cmpl	%edi, %ecx
	jb	3b
	testl	%edx, %edx
	jne	u_bad
	/* each place: how many bits it reads, and from which state on */
	leaq	z_next(%rip), %rbx
	xorl	%edx, %edx
6:	movzbl	3(%r8,%rdx,8), %eax
	movzwl	(%rbx,%rax,2), %r10d
	incw	(%rbx,%rax,2)
	testl	%r10d, %r10d
	je	u_bad
	bsrl	%r10d, %eax
	movl	%esi, %ecx
	subl	%eax, %ecx
	js	u_bad
	movb	%cl, 2(%r8,%rdx,8)
	shll	%cl, %r10d
	subl	%r9d, %r10d
	movw	%r10w, (%r8,%rdx,8)
	incl	%edx
	cmpl	%r9d, %edx
	jb	6b
	ret

/* the table of the letters, from r12 on, no later than z_end; r12 after it */
	.type	z_tree, @function
z_tree:
	pushq	%r13
	pushq	%r14
	pushq	%r15
	leaq	z_wt(%rip), %r13
	cmpq	z_end(%rip), %r12
	jae	u_bad
	movzbl	(%r12), %eax
	incq	%r12
	cmpl	$128, %eax
	jb	3f
	/* as they are, 4 bits each */
	leal	-127(%rax), %r14d		/* r14 = how many */
	leal	1(%r14), %ecx
	shrl	$1, %ecx
	leaq	(%r12,%rcx), %rdx
	cmpq	z_end(%rip), %rdx
	ja	u_bad
	xorl	%edx, %edx
1:	movzbl	(%r12), %eax
	incq	%r12
	movl	%eax, %esi
	shrl	$4, %esi
	andl	$15, %eax
	movb	%sil, (%r13,%rdx)
	movb	%al, 1(%r13,%rdx)
	addl	$2, %edx
	cmpl	%r14d, %edx
	jb	1b
	jmp	6f
3:	/* packed too: two states that take turns */
	leaq	(%r12,%rax), %r15		/* r15 = their end */
	cmpq	z_end(%rip), %r15
	ja	u_bad
	pushq	z_end(%rip)
	movq	%r15, z_end(%rip)
	movl	$6, %ecx
	movl	$12, %edi
	call	z_norms
	popq	z_end(%rip)
	leaq	z_w(%rip), %r8
	call	z_table
	movq	%r12, %rdi
	movq	%r15, %rsi
	call	z_bits
	movq	%r15, %r12
	leaq	z_w+8(%rip), %r8
	movl	z_w(%rip), %ecx
	ZGET
	movl	%eax, %r9d			/* r9, r10 = states */
	movl	z_w(%rip), %ecx
	ZGET
	movl	%eax, %r10d
	xorl	%r14d, %r14d
4:	cmpl	$254, %r14d
	ja	u_bad
	movzbl	3(%r8,%r9,8), %eax
	movb	%al, (%r13,%r14)
	incl	%r14d
	movzbl	2(%r8,%r9,8), %ecx
	movzwl	(%r8,%r9,8), %r9d
	movq	%rbx, %rax
	subq	%rcx, %rax
	js	5f				/* no more bits: the other state has the last one */
	ZGET
	addl	%eax, %r9d
	xchgq	%r9, %r10
	jmp	4b
5:	movzbl	3(%r8,%r10,8), %eax
	movb	%al, (%r13,%r14)
	incl	%r14d
6:	/* the last weight is what is missing to a power of two */
	cmpl	$255, %r14d
	ja	u_bad
	xorl	%edx, %edx
	xorl	%eax, %eax
7:	movzbl	(%r13,%rdx), %ecx
	cmpl	$12, %ecx
	ja	u_bad
	movl	$1, %esi
	shll	%cl, %esi
	shrl	$1, %esi
	addl	%esi, %eax
	incl	%edx
	cmpl	%r14d, %edx
	jb	7b
	testl	%eax, %eax
	je	u_bad
	bsrl	%eax, %ecx
	incl	%ecx				/* ecx = bits of the longest */
	cmpl	$11, %ecx
	ja	u_bad
	movl	%ecx, z_hbit(%rip)
	movl	$1, %esi
	shll	%cl, %esi
	subl	%eax, %esi
	leal	-1(%rsi), %eax
	testl	%esi, %eax
	jne	u_bad
	bsrl	%esi, %eax
	incl	%eax
	movb	%al, (%r13,%r14)
	incl	%r14d
	/* by weight, the light ones first: each has its place 2^(weight-1) times */
	leaq	z_huf(%rip), %rdi
	movl	$1, %r9d			/* r9 = weight */
8:	xorl	%edx, %edx
81:	movzbl	(%r13,%rdx), %eax
	cmpl	%r9d, %eax
	jne	83f
	leal	-1(%r9), %ecx
	movl	$1, %esi
	shll	%cl, %esi
	movl	z_hbit(%rip), %eax
	subl	%ecx, %eax
	shll	$8, %eax
	orl	%edx, %eax
82:	movw	%ax, (%rdi)
	addq	$2, %rdi
	decl	%esi
	jne	82b
83:	incl	%edx
	cmpl	%r14d, %edx
	jb	81b
	incl	%r9d
	cmpl	z_hbit(%rip), %r9d
	jbe	8b
	popq	%r15
	popq	%r14
	popq	%r13
	ret

/* the letters of one stream: rdi start, rsi end, r8 where they go, r9 how many. r8 after them */
	.type	z_letters, @function
z_letters:
	call	z_bits
	pushq	%r12
	leaq	z_huf(%rip), %r10
	movl	$64, %r11d
	subl	z_hbit(%rip), %r11d
	addq	%r8, %r9			/* r9 = end */
	.balign	16
1:	leaq	-5(%r9), %rax
	cmpq	%rax, %r8
	ja	3f
	cmpq	$64, %rbx
	jb	3f
	/* 57 bits or more, at the top: five letters */
	movq	%rbx, %rax
	shrq	$3, %rax
	movq	-7(%rbp,%rax), %r12
	movl	%ebx, %ecx
	andl	$7, %ecx
	xorl	$7, %ecx
	incl	%ecx
	/* bit rbx-1 has to be the top one */
	cmpl	$8, %ecx
	jne	2f
	movq	-8(%rbp,%rax), %r12
	xorl	%ecx, %ecx
2:	shlq	%cl, %r12
	.rept	5
	movq	%r12, %rax
	movl	%r11d, %ecx
	shrq	%cl, %rax
	movzwl	(%r10,%rax,2), %ecx
	movb	%cl, (%r8)
	incq	%r8
	shrl	$8, %ecx
	shlq	%cl, %r12
	subq	%rcx, %rbx
	.endr
	jmp	1b
3:	cmpq	%r9, %r8
	jae	4f
	movl	z_hbit(%rip), %ecx
	movq	%rbx, %r12
	ZGET
	movzwl	(%r10,%rax,2), %ecx
	movb	%cl, (%r8)
	incq	%r8
	shrl	$8, %ecx
	movq	%r12, %rbx
	subq	%rcx, %rbx
	js	u_bad
	jmp	3b
4:	testq	%rbx, %rbx			/* all of them, and nothing more */
	jne	u_bad
	popq	%r12
	ret

/* one of the three tables: eax how (0 the usual one, 1 one code, 2 written here, 3 as before), r8 where, ecx most bits, edi codes,
 * rsi the usual one: bits, codes, and how often */
	.type	z_one, @function
z_one:
	cmpl	$1, %eax
	jb	1f
	je	2f
	cmpl	$2, %eax
	je	3f
	cmpq	$-1, (%r8)
	je	u_bad
	ret
1:	movzbl	1(%rsi), %edi
	movzbl	(%rsi), %eax
	leaq	z_norm(%rip), %rdx
	xorl	%ecx, %ecx
11:	movsbl	2(%rsi,%rcx), %ebx
	movw	%bx, (%rdx,%rcx,2)
	incl	%ecx
	cmpl	%edi, %ecx
	jb	11b
	movl	%eax, %esi
	jmp	z_table
2:	cmpq	z_end(%rip), %r12
	jae	u_bad
	movzbl	(%r12), %eax
	incq	%r12
	cmpl	%edi, %eax
	jae	u_bad
	movq	$0, (%r8)
	movl	$0, 8(%r8)
	movb	%al, 11(%r8)
	ret
3:	pushq	%r8
	call	z_norms
	popq	%r8
	jmp	z_table

/* a block that is packed: from r12 to z_end. 0 letters used up to here  8 their end  16 states: 16 lengths 20 distances 24 copies
 * 32 sequences left  40 length of the letters  48 length of the copy  56 distance  */
	.type	z_block, @function
z_block:
	subq	$72, %rsp
	movq	z_end(%rip), %rcx
	subq	%r12, %rcx
	cmpq	$2, %rcx
	jb	u_bad
	movl	(%r12), %eax
	movl	%eax, %edx
	andl	$3, %edx
	movl	%eax, %ecx
	shrl	$2, %ecx
	andl	$3, %ecx
	cmpl	$2, %edx
	jae	.Lzb_packed
	/* letters as they are, or one of them many times */
	movzbl	%al, %r9d
	shrl	$3, %r9d
	movl	$1, %esi
	testl	$1, %ecx
	je	1f
	movzwl	%ax, %r9d
	shrl	$4, %r9d
	movl	$2, %esi
	cmpl	$1, %ecx
	je	1f
	movl	%eax, %r9d
	andl	$0xffffff, %r9d
	shrl	$4, %r9d
	movl	$3, %esi
1:	cmpl	$131072, %r9d
	ja	u_bad
	addq	%rsi, %r12
	movq	%r9, z_litn(%rip)
	testl	%edx, %edx
	jne	2f
	movq	%r12, %rsi
	addq	%r9, %r12
	cmpq	z_end(%rip), %r12
	ja	u_bad
	movq	z_lit(%rip), %rdi
	movq	%r9, %rdx
	call	memcpy@PLT
	jmp	.Lzb_seqs
2:	cmpq	z_end(%rip), %r12
	jae	u_bad
	movzbl	(%r12), %esi
	incq	%r12
	movq	z_lit(%rip), %rdi
	movq	%r9, %rdx
	call	memset@PLT
	jmp	.Lzb_seqs
.Lzb_packed:
	movl	%edx, (%rsp)
	movl	%ecx, 4(%rsp)
	movq	(%r12), %rax
	shrq	$4, %rax
	movl	$10, %edx			/* rdx = bits of each size, rsi = bytes */
	movl	$3, %esi
	cmpl	$2, %ecx
	jb	1f
	movl	$14, %edx
	movl	$4, %esi
	je	1f
	movl	$18, %edx
	movl	$5, %esi
1:	addq	%rsi, %r12
	leaq	u_mask(%rip), %rdi
	movq	(%rdi,%rdx,8), %rdi
	movq	%rax, %r9
	andq	%rdi, %r9			/* r9 = letters */
	movl	%edx, %ecx
	shrq	%cl, %rax
	andq	%rdi, %rax			/* rax = bytes of all this */
	cmpq	$131072, %r9
	ja	u_bad
	movq	%r9, z_litn(%rip)
	leaq	(%r12,%rax), %rcx
	movq	z_end(%rip), %rdx
	cmpq	%rdx, %rcx
	ja	u_bad
	movq	%rdx, 8(%rsp)
	movq	%rcx, z_end(%rip)		/* the end of the letters, for now */
	cmpl	$2, (%rsp)
	jne	2f
	call	z_tree
2:	cmpl	$0, z_hbit(%rip)
	je	u_bad
	movq	z_lit(%rip), %r8
	movq	z_litn(%rip), %r9
	cmpl	$0, 4(%rsp)
	jne	3f
	movq	%r12, %rdi
	movq	z_end(%rip), %rsi
	call	z_letters
	jmp	5f
3:	/* four streams, with the sizes of three of them before */
	leaq	6(%r12), %rdi
	cmpq	z_end(%rip), %rdi
	ja	u_bad
	leaq	3(%r9), %rax
	shrq	$2, %rax
	movq	%rax, 16(%rsp)			/* letters of each */
	movq	$0, 24(%rsp)			/* which one */
4:	movq	24(%rsp), %rax
	movq	z_end(%rip), %rsi
	movq	z_litn(%rip), %r9
	addq	z_lit(%rip), %r9
	subq	%r8, %r9			/* the last one: all the rest */
	js	u_bad
	cmpq	$3, %rax
	je	41f
	movzwl	(%r12,%rax,2), %esi
	addq	%rdi, %rsi
	movq	16(%rsp), %rax
	cmpq	%rax, %r9
	jb	u_bad
	movq	%rax, %r9
41:	cmpq	z_end(%rip), %rsi
	ja	u_bad
	movq	%rsi, 32(%rsp)
	call	z_letters
	movq	32(%rsp), %rdi
	incq	24(%rsp)
	cmpq	$4, 24(%rsp)
	jb	4b
5:	movq	z_end(%rip), %r12
	movq	8(%rsp), %rax
	movq	%rax, z_end(%rip)
.Lzb_seqs:
	movq	z_lit(%rip), %rax
	movq	%rax, (%rsp)
	addq	z_litn(%rip), %rax
	movq	%rax, 8(%rsp)
	cmpq	z_end(%rip), %r12
	jae	u_bad
	movzbl	(%r12), %eax
	incq	%r12
	testl	%eax, %eax
	jne	1f
	cmpq	z_end(%rip), %r12
	jne	u_bad
	jmp	.Lzb_rest
1:	cmpl	$128, %eax
	jb	3f
	cmpl	$255, %eax
	je	2f
	subl	$128, %eax
	shll	$8, %eax
	movzbl	(%r12), %ecx
	addl	%ecx, %eax
	incq	%r12
	jmp	3f
2:	movzwl	(%r12), %eax
	addl	$0x7f00, %eax
	addq	$2, %r12
3:	movq	%rax, 32(%rsp)
	cmpq	z_end(%rip), %r12
	jae	u_bad
	movzbl	(%r12), %eax
	incq	%r12
	testb	$3, %al
	jne	u_bad
	movl	%eax, 40(%rsp)
	shrl	$6, %eax
	leaq	z_ll(%rip), %r8
	movl	$9, %ecx
	movl	$36, %edi
	leaq	z_dll(%rip), %rsi
	call	z_one
	movl	40(%rsp), %eax
	shrl	$4, %eax
	andl	$3, %eax
	leaq	z_of(%rip), %r8
	movl	$8, %ecx
	movl	$32, %edi
	leaq	z_dof(%rip), %rsi
	call	z_one
	movl	40(%rsp), %eax
	shrl	$2, %eax
	andl	$3, %eax
	leaq	z_ml(%rip), %r8
	movl	$9, %ecx
	movl	$53, %edi
	leaq	z_dml(%rip), %rsi
	call	z_one
	movq	%r12, %rdi
	movq	z_end(%rip), %rsi
	call	z_bits
	movl	z_ll(%rip), %ecx
	ZGET
	movl	%eax, 16(%rsp)
	movl	z_of(%rip), %ecx
	ZGET
	movl	%eax, 20(%rsp)
	movl	z_ml(%rip), %ecx
	ZGET
	movl	%eax, 24(%rsp)
	testq	%rbx, %rbx
	js	u_bad
.Lzb_seq:
	/* distance, copy, letters: what each code stands for and the bits after it, in this order */
	movl	20(%rsp), %eax
	leaq	z_of+8(%rip), %r8
	movzbl	3(%r8,%rax,8), %ecx
	movl	%ecx, %r9d
	ZGET
	movl	%r9d, %ecx
	movl	$1, %r10d
	shlq	%cl, %r10
	addq	%rax, %r10			/* r10 = distance, or 1 to 3 */
	movl	24(%rsp), %eax
	leaq	z_ml+8(%rip), %r8
	movzbl	3(%r8,%rax,8), %eax
	leaq	z_cml(%rip), %r8
	movl	(%r8,%rax,4), %r11d
	movl	%r11d, %ecx
	shrl	$24, %ecx
	andl	$0xffffff, %r11d
	ZGET
	addl	%eax, %r11d			/* r11 = copy */
	movl	16(%rsp), %eax
	leaq	z_ll+8(%rip), %r8
	movzbl	3(%r8,%rax,8), %eax
	leaq	z_cll(%rip), %r8
	movl	(%r8,%rax,4), %r9d
	movl	%r9d, %ecx
	shrl	$24, %ecx
	andl	$0xffffff, %r9d
	ZGET
	addl	%eax, %r9d			/* r9 = letters */
	leaq	z_rep(%rip), %rsi
	cmpq	$3, %r10
	jbe	2f
	subq	$3, %r10
	movdqu	(%rsi), %xmm0
	movdqu	%xmm0, 8(%rsi)
	movq	%r10, (%rsi)
	jmp	5f
2:	/* one of the last three; without letters they count one further */
	cmpl	$1, %r9d
	adcq	$-1, %r10			/* 0 1 2, and 3: the last one less 1 */
	testq	%r10, %r10
	jne	3f
	movq	(%rsi), %r10
	jmp	5f
3:	cmpq	$3, %r10
	je	31f
	movq	(%rsi,%r10,8), %rax
	jmp	32f
31:	movq	(%rsi), %rax
	decq	%rax
	je	u_bad
32:	cmpq	$1, %r10
	je	4f
	movq	8(%rsi), %rcx
	movq	%rcx, 16(%rsi)
4:	movq	(%rsi), %rcx
	movq	%rcx, 8(%rsi)
	movq	%rax, (%rsi)
	movq	%rax, %r10
5:	decq	32(%rsp)
	je	6f
	/* the states for the next one */
	.macro	ZNEXT tab, at
	movl	\at(%rsp), %eax
	leaq	\tab+8(%rip), %r8
	movzbl	2(%r8,%rax,8), %ecx
	movzwl	(%r8,%rax,8), %esi
	ZGET
	addl	%esi, %eax
	movl	%eax, \at(%rsp)
	.endm
	ZNEXT	z_ll, 16
	ZNEXT	z_ml, 24
	ZNEXT	z_of, 20
	testq	%rbx, %rbx
	js	u_bad
6:	/* the letters */
	movq	(%rsp), %rsi
	leaq	(%rsi,%r9), %rax
	cmpq	8(%rsp), %rax
	ja	u_bad
	movq	%rax, (%rsp)
	leaq	(%r14,%r9), %rdx
	leaq	(%rdx,%r11), %rax
	leaq	SPARE-64(%r15), %rcx
	cmpq	%rcx, %rax
	ja	u_bad
61:	movdqu	(%rsi), %xmm0
	movdqu	%xmm0, (%r14)
	addq	$16, %rsi
	addq	$16, %r14
	cmpq	%rdx, %r14
	jb	61b
	movq	%rdx, %r14
	movq	%r10, %rdi
	movl	%r11d, %esi
	BACK
	cmpq	$0, 32(%rsp)
	jne	.Lzb_seq
	testq	%rbx, %rbx
	jne	u_bad
.Lzb_rest:
	movq	(%rsp), %rsi
	movq	8(%rsp), %rdx
	subq	%rsi, %rdx
	leaq	(%r14,%rdx), %rax
	leaq	SPARE-64(%r15), %rcx
	cmpq	%rcx, %rax
	ja	u_bad
	movq	%r14, %rdi
	movq	%rax, %r14
	call	memcpy@PLT
	addq	$72, %rsp
	ret

/* 0 flags  8 this block */
	.type	u_zstd, @function
u_zstd:
	subq	$40, %rsp			/* 0 what its head says  8 the head of a block  16 how big it says it is, -1 it does not  24 what came out before */
	cmpq	$0, z_lit(%rip)
	jne	1f
	movl	$131072+256, %edi
	call	malloc@PLT
	movq	%rax, z_lit(%rip)
1:
.Lzs_file:
	leaq	8(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movl	(%r12), %eax
	cmpl	$0xfd2fb528, %eax
	je	3f
	andl	$0xfffffff0, %eax
	cmpl	$0x184d2a50, %eax		/* something of others: over it */
	jne	u_bad
	movl	4(%r12), %eax
	leaq	8(%r12,%rax), %r12
	jmp	.Lzs_more
3:	movzbl	4(%r12), %eax
	movl	%eax, (%rsp)
	addq	$5, %r12
	testb	$8, %al
	jne	u_new
	xorl	%edi, %edi
	testb	$0x20, %al
	jne	4f
	movzbl	(%r12), %edx
	incq	%r12
	movl	%edx, %ecx
	shrl	$3, %ecx
	addl	$10, %ecx
	movl	$1, %edi
	shlq	%cl, %rdi
	andl	$7, %edx
	movq	%rdi, %rcx
	shrq	$3, %rcx
	imulq	%rdx, %rcx
	addq	%rcx, %rdi
4:	movl	%eax, %ecx
	andl	$3, %ecx
	je	5f
	movl	$1, %edx
	decl	%ecx
	shll	%cl, %edx			/* 1 2 4 bytes: it needs a dictionary, if they are not 0 */
	xorl	%esi, %esi
41:	orb	(%r12), %sil
	incq	%r12
	decl	%edx
	jne	41b
	testl	%esi, %esi
	jne	u_new
5:	movl	%eax, %ecx
	shrl	$6, %ecx
	movl	$1, %edx
	shll	%cl, %edx			/* 1 2 4 8: how big it is all together */
	cmpl	$1, %edx
	jne	51f
	testb	$0x20, %al
	jne	51f
	xorl	%edx, %edx
51:	movq	$-1, 16(%rsp)
	testl	%edx, %edx
	je	52f
	movq	(%r12), %r8
	leal	(,%rdx,8), %ecx
	cmpl	$64, %ecx
	je	511f
	leaq	u_mask(%rip), %rsi
	andq	(%rsi,%rcx,8), %r8
	cmpl	$2, %edx
	jne	511f
	addq	$256, %r8
511:	movq	%r8, 16(%rsp)
	testb	$0x20, %al
	je	52f
	movq	%r8, %rdi			/* and that is how far back it looks */
52:	addq	%rdx, %r12
	cmpq	$0x8000000, %rdi		/* more than 128 MB */
	ja	u_new
	cmpq	$1024, %rdi
	jae	53f
	movl	$1024, %edi
53:	call	u_buffer
	movq	u_all(%rip), %rax
	movq	%rax, 24(%rsp)
	movq	$0, u_how(%rip)
	testb	$4, (%rsp)
	je	54f
	movq	$3, u_how(%rip)
	call	u_xxh0
54:	movq	$1, z_rep(%rip)
	movq	$4, z_rep+8(%rip)
	movq	$8, z_rep+16(%rip)
	movl	$0, z_hbit(%rip)
	movq	$-1, z_ll(%rip)
	movq	$-1, z_of(%rip)
	movq	$-1, z_ml(%rip)
.Lzs_block:
	cmpq	%r15, %r14
	jb	1f
	call	u_flush
1:	leaq	3(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movzwl	(%r12), %eax
	movzbl	2(%r12), %ecx
	shll	$16, %ecx
	orl	%ecx, %eax
	addq	$3, %r12
	movl	%eax, 8(%rsp)
	movl	%eax, %edx
	shrl	$3, %edx			/* rdx = size */
	cmpl	$131072, %edx
	ja	u_bad
	shrl	$1, %eax
	andl	$3, %eax
	cmpl	$1, %eax
	ja	3f
	je	2f
	movq	%r12, %rsi
	addq	%rdx, %r12
	cmpq	%r13, %r12
	ja	u_bad
	movq	%r14, %rdi
	addq	%rdx, %r14
	call	memcpy@PLT
	jmp	4f
2:	cmpq	%r13, %r12
	jae	u_bad
	movzbl	(%r12), %esi
	incq	%r12
	movq	%r14, %rdi
	addq	%rdx, %r14
	call	memset@PLT
	jmp	4f
3:	cmpl	$2, %eax
	jne	u_bad
	leaq	(%r12,%rdx), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movq	%rax, z_end(%rip)
	call	z_block
	movq	z_end(%rip), %r12
4:	testb	$1, 8(%rsp)
	je	.Lzs_block
	call	u_flush
	movq	16(%rsp), %rax
	cmpq	$-1, %rax
	je	5f
	addq	24(%rsp), %rax
	cmpq	u_all(%rip), %rax
	jne	u_bad
5:	testb	$4, (%rsp)
	je	.Lzs_more
	addq	$4, %r12			/* the low half of its sum */
	cmpq	%r13, %r12
	ja	u_bad
	call	u_xxh1
	cmpl	-4(%r12), %eax
	jne	u_bad
.Lzs_more:
	cmpq	%r13, %r12
	ja	u_bad
	jb	.Lzs_file			/* another one after it */
	addq	$40, %rsp
	ret

	.section .rodata
	.balign	8
u_mask:
	.set	i, 0
	.rept	64
	.quad	(1<<i)-1
	.set	i, i+1
	.endr
	/* bits, codes, how often */
z_dll:	.byte	6, 36, 4, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 1, 1, 1, 1, 1, -1, -1, -1, -1
z_dof:	.byte	5, 29, 1, 1, 1, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1
z_dml:	.byte	6, 53, 1, 4, 3, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
	.byte	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1, -1, -1
	/* what a code stands for, and above 24 how many bits follow */
	.balign	4
z_cll:	.long	0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
	.long	16+(1<<24), 18+(1<<24), 20+(1<<24), 22+(1<<24), 24+(2<<24), 28+(2<<24), 32+(3<<24), 40+(3<<24)
	.long	48+(4<<24), 64+(6<<24), 128+(7<<24), 256+(8<<24), 512+(9<<24), 1024+(10<<24), 2048+(11<<24), 4096+(12<<24)
	.long	8192+(13<<24), 16384+(14<<24), 32768+(15<<24), 65536+(16<<24)
z_cml:	.long	3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34
	.long	35+(1<<24), 37+(1<<24), 39+(1<<24), 41+(1<<24), 43+(2<<24), 47+(2<<24), 51+(3<<24), 59+(3<<24)
	.long	67+(4<<24), 83+(4<<24), 99+(5<<24), 131+(7<<24), 259+(8<<24), 515+(9<<24), 1027+(10<<24), 2051+(11<<24)
	.long	4099+(12<<24), 8195+(13<<24), 16387+(14<<24), 32771+(15<<24), 65539+(16<<24)
	.text

/* ---- xz: LZMA2 ---------------------------------------------------------------------------------------------------
 * Here ebx is the range and ebp the code. A probability is 2 bytes, of 2048. All of them are in x_p */

	.set	XP_MATCH, 0			/* state*16 + place */
	.set	XP_REP, XP_MATCH+192*2
	.set	XP_REP0, XP_REP+12*2
	.set	XP_REP1, XP_REP0+12*2
	.set	XP_REP2, XP_REP1+12*2
	.set	XP_LONG0, XP_REP2+12*2
	.set	XP_SLOT, XP_LONG0+192*2		/* 4*64 */
	.set	XP_SPEC, XP_SLOT+256*2		/* 128 */
	.set	XP_ALIGN, XP_SPEC+128*2		/* 16 */
	.set	XP_LEN, XP_ALIGN+16*2		/* 2 + 16*8 + 16*8 + 256 */
	.set	XP_RLEN, XP_LEN+514*2
	.set	XP_LIT, XP_RLEN+514*2		/* 0x300 for each of at most 16 */
	.set	XP_ALL, XP_LIT/2+0x300*16
	.bss
	.balign	64
x_p:	.skip	XP_ALL*2+16
x_lc:	.skip	4
x_lp:	.skip	4				/* as a mask */
x_pb:	.skip	4				/* as a mask */
x_ready: .skip	4				/* 1: the letters of before are there  2: and the state  4: and lc lp pb */
x_pos:	.skip	8				/* how many bytes since the last time that all was forgotten */
x_state: .skip	8
x_rep:	.skip	16
x_stop:	.skip	8				/* where this piece ends in what comes out */
x_room:	.skip	8
	.text

	.macro	XNORM
	cmpl	$0x1000000, %ebx
	jae	90f
	shll	$8, %ebx
	shll	$8, %ebp
	movzbl	(%r12), %ecx
	incq	%r12
	orl	%ecx, %ebp
90:
	.endm
/* a bit with the probability at \p: goes on when it is 0, to \one when it is 1, where XONE \p has to come first.
 * eax ecx are lost */
	.macro	XBIT p, one
	XNORM
	movzwl	\p, %eax
	movl	%ebx, %ecx
	shrl	$11, %ecx
	imull	%eax, %ecx
	cmpl	%ecx, %ebp
	jae	\one
	movl	%ecx, %ebx
	movl	$2048, %ecx
	subl	%eax, %ecx
	shrl	$5, %ecx
	addl	%ecx, %eax
	movw	%ax, \p
	.endm
	.macro	XONE p
	subl	%ecx, %ebx
	subl	%ecx, %ebp
	movl	%eax, %ecx
	shrl	$5, %ecx
	subl	%ecx, %eax
	movw	%ax, \p
	.endm
/* rdx = 2*rdx + a bit, with the probability at r8 + 2*rdx, without a jump. eax ecx r9 r10 are lost */
	.macro	XTREE
	XNORM
	movzwl	(%r8,%rdx,2), %eax
	movl	%ebx, %ecx
	shrl	$11, %ecx
	imull	%eax, %ecx			/* ecx = where 1 starts */
	movl	%ebx, %r9d
	subl	%ecx, %r9d			/* r9 = range of 1 */
	movl	%eax, %r10d			/* what 0 makes of it: p + (2048-p)/32 */
	negl	%r10d
	addl	$2048, %r10d
	shrl	$5, %r10d
	addl	%eax, %r10d
	movl	%ebp, %edi
	subl	%ecx, %edi			/* carry: it is 0 */
	cmovcl	%ecx, %r9d
	cmovcl	%ebp, %edi
	movl	%eax, %ecx
	sbbl	%esi, %esi			/* -1 when it is 0 */
	shrl	$5, %ecx
	subl	%ecx, %eax
	testl	%esi, %esi
	cmovnel	%r10d, %eax
	movw	%ax, (%r8,%rdx,2)
	movl	%r9d, %ebx
	movl	%edi, %ebp
	leal	1(%rdx,%rdx), %edx
	addl	%esi, %edx
	.endm

/* one piece: r12 its bytes, x_stop where it ends */
	.type	x_piece, @function
x_piece:
	pushq	%r15
	subq	$32, %rsp			/* 0 place of this byte, by pb  8 length  16 end of it all */
	movq	x_stop(%rip), %rax
	movq	%rax, 16(%rsp)
	leaq	x_p(%rip), %r15
	/* the first byte is 0, then the code */
	movl	1(%r12), %ebp
	bswapl	%ebp
	addq	$5, %r12
	movl	$-1, %ebx
.Lx_next:
	cmpq	16(%rsp), %r14
	jae	.Lx_done
	cmpq	%r13, %r12
	ja	u_bad
	movl	x_pos(%rip), %r11d
	andl	x_pb(%rip), %r11d		/* r11 = place, by pb */
	movl	x_state(%rip), %edx
	shll	$4, %edx
	addl	%r11d, %edx
	XBIT	"XP_MATCH(%r15,%rdx,2)", .Lx_match
	/* a letter: its probabilities are chosen by its place and by the letter before */
	movl	x_pos(%rip), %eax
	andl	x_lp(%rip), %eax
	movl	x_lc(%rip), %ecx
	shll	%cl, %eax
	xorl	%edx, %edx
	cmpq	$0, x_pos(%rip)
	je	1f
	movzbl	-1(%r14), %edx
1:	negl	%ecx
	addl	$8, %ecx
	shrl	%cl, %edx
	addl	%edx, %eax
	imull	$0x600, %eax, %eax
	leaq	XP_LIT(%r15,%rax), %r8
	movl	$1, %edx
	cmpl	$7, x_state(%rip)
	jb	3f
	/* after a copy: the letter that the copy would have given is known, and is not this one */
	movl	x_rep(%rip), %eax
	movq	%r14, %rsi
	subq	%rax, %rsi
	movzbl	-1(%rsi), %r11d
2:	addl	%r11d, %r11d
	movl	%r11d, %esi
	andl	$0x100, %esi
	leal	0x100(%rsi,%rdx), %esi
	movzwl	(%r8,%rsi,2), %eax
	XNORM
	movl	%ebx, %ecx
	shrl	$11, %ecx
	imull	%eax, %ecx
	cmpl	%ecx, %ebp
	jae	21f
	movl	%ecx, %ebx
	movl	$2048, %ecx
	subl	%eax, %ecx
	shrl	$5, %ecx
	addl	%ecx, %eax
	movw	%ax, (%r8,%rsi,2)
	addl	%edx, %edx
	cmpl	$0x100, %edx
	jae	4f
	testl	$0x100, %r11d
	je	2b
	jmp	3f
21:	XONE	"(%r8,%rsi,2)"
	leal	1(%rdx,%rdx), %edx
	cmpl	$0x100, %edx
	jae	4f
	testl	$0x100, %r11d
	jne	2b
3:	XTREE
	cmpl	$0x100, %edx
	jb	3b
4:	movb	%dl, (%r14)
	incq	%r14
	incq	x_pos(%rip)
	movl	x_state(%rip), %eax
	leaq	x_after(%rip), %rcx
	movzbl	(%rcx,%rax), %eax
	movl	%eax, x_state(%rip)
	jmp	.Lx_next
.Lx_match:
	XONE	"XP_MATCH(%r15,%rdx,2)"
	movl	x_state(%rip), %edx
	XBIT	"XP_REP(%r15,%rdx,2)", .Lx_rep
	/* a new distance */
	movq	x_rep(%rip), %rax
	movl	x_rep+8(%rip), %ecx
	movq	%rax, x_rep+4(%rip)
	movl	%ecx, x_rep+12(%rip)
	leaq	XP_LEN(%r15), %r8
	call	x_length
	movl	%edx, 8(%rsp)
	movl	$7, %eax
	cmpl	$7, x_state(%rip)
	jb	1f
	movl	$10, %eax
1:	movl	%eax, x_state(%rip)
	movl	8(%rsp), %eax
	subl	$2, %eax
	cmpl	$3, %eax
	jbe	2f
	movl	$3, %eax
2:	shll	$7, %eax
	leaq	XP_SLOT(%r15,%rax), %r8
	movl	$1, %edx
	.rept	6
	XTREE
	.endr
	subl	$64, %edx			/* slot */
	movl	%edx, %r11d
	cmpl	$4, %edx
	jb	.Lx_far
	movl	%edx, %ecx
	shrl	$1, %ecx
	decl	%ecx				/* so many more bits */
	andl	$1, %r11d
	orl	$2, %r11d
	cmpl	$14, %edx
	jae	4f
	shll	%cl, %r11d
	/* all of them have probabilities; the lowest comes first */
	movl	%r11d, %eax
	subl	%edx, %eax
	leaq	XP_SPEC-2(%r15,%rax,2), %r8
	movl	%ecx, 12(%rsp)
	call	x_reverse
	addl	%edx, %r11d
	jmp	.Lx_far
4:	subl	$4, %ecx
	/* the high ones have none */
41:	movl	%ecx, %edx
	XNORM
	movl	%edx, %ecx
	shrl	$1, %ebx
	movl	%ebp, %eax
	subl	%ebx, %eax
	cmovncl	%eax, %ebp
	cmc
	adcl	%r11d, %r11d
	decl	%ecx
	jne	41b
	shll	$4, %r11d
	leaq	XP_ALIGN(%r15), %r8
	movl	$4, 12(%rsp)
	call	x_reverse
	addl	%edx, %r11d
.Lx_far:
	movl	%r11d, x_rep(%rip)
	cmpl	$-1, %r11d
	je	.Lx_done			/* a mark that it ends: LZMA2 has none */
	jmp	.Lx_copy
.Lx_rep:
	XONE	"XP_REP(%r15,%rdx,2)"
	XBIT	"XP_REP0(%r15,%rdx,2)", 2f
	/* the last distance: one letter, or a length */
	movl	%edx, %eax
	shll	$4, %eax
	addl	%r11d, %eax
	movl	%eax, %edx
	XBIT	"XP_LONG0(%r15,%rdx,2)", 1f
	movl	$1, 8(%rsp)
	movl	$9, %eax
	cmpl	$7, x_state(%rip)
	jb	11f
	movl	$11, %eax
11:	movl	%eax, x_state(%rip)
	jmp	.Lx_copy
1:	XONE	"XP_LONG0(%r15,%rdx,2)"
	jmp	5f
2:	XONE	"XP_REP0(%r15,%rdx,2)"
	XBIT	"XP_REP1(%r15,%rdx,2)", 3f
	movl	x_rep+4(%rip), %esi
	jmp	45f
3:	XONE	"XP_REP1(%r15,%rdx,2)"
	XBIT	"XP_REP2(%r15,%rdx,2)", 4f
	movl	x_rep+8(%rip), %esi
	jmp	44f
4:	XONE	"XP_REP2(%r15,%rdx,2)"
	movl	x_rep+12(%rip), %esi
	movl	x_rep+8(%rip), %eax
	movl	%eax, x_rep+12(%rip)
44:	movl	x_rep+4(%rip), %eax
	movl	%eax, x_rep+8(%rip)
45:	movl	x_rep(%rip), %eax
	movl	%eax, x_rep+4(%rip)
	movl	%esi, x_rep(%rip)
5:	leaq	XP_RLEN(%r15), %r8
	call	x_length
	movl	%edx, 8(%rsp)
	movl	$8, %eax
	cmpl	$7, x_state(%rip)
	jb	6f
	movl	$11, %eax
6:	movl	%eax, x_state(%rip)
.Lx_copy:
	movl	8(%rsp), %esi
	movl	x_rep(%rip), %edi
	incq	%rdi
	cmpq	x_pos(%rip), %rdi
	ja	u_bad
	leaq	(%r14,%rsi), %rax
	cmpq	16(%rsp), %rax
	ja	u_bad
	addq	%rsi, x_pos(%rip)
	BACK
	jmp	.Lx_next
.Lx_done:
	XNORM
	addq	$32, %rsp
	popq	%r15
	ret

/* a length with the probabilities at r8, r11 the place > edx, 2 or more. rsi rdi r8 r9 r10 are lost */
	.type	x_length, @function
x_length:
	XBIT	"(%r8)", 1f
	movl	%r11d, %eax
	shll	$4, %eax
	leaq	4(%r8,%rax), %r8
	movl	$1, %edx
	.rept	3
	XTREE
	.endr
	subl	$8-2, %edx
	ret
1:	XONE	"(%r8)"
	XBIT	"2(%r8)", 2f
	movl	%r11d, %eax
	shll	$4, %eax
	leaq	4+256(%r8,%rax), %r8
	movl	$1, %edx
	.rept	3
	XTREE
	.endr
	addl	$8-8+2, %edx
	ret
2:	XONE	"2(%r8)"
	leaq	4+512(%r8), %r8
	movl	$1, %edx
	.rept	8
	XTREE
	.endr
	subl	$256-16-2, %edx
	ret

/* the lowest bit first: as many as the number at 12 of x_piece, r8 their probabilities > edx */
	.type	x_reverse, @function
x_reverse:
	pushq	%r13
	pushq	%r11
	xorl	%r13d, %r13d			/* what it is */
	xorl	%r11d, %r11d			/* which bit */
	movl	$1, %edx
1:	XTREE
	movl	%edx, %eax
	andl	$1, %eax
	movl	%r11d, %ecx
	shll	%cl, %eax
	orl	%eax, %r13d
	incl	%r11d
	cmpl	12+24(%rsp), %r11d
	jb	1b
	movl	%r13d, %edx
	popq	%r11
	popq	%r13
	ret

/* 0 start of the block  8 control  16 end of this piece in what comes in  24 bytes of the sum of a block
 * 40 how many blocks  48 how long they are  56 how much came out of them  64 what had come out before this one  72 where the index starts
 * 80 the two bytes that say the sum */
	.type	x_number, @function
x_number:					/* a number of 7 bits in each byte, the lowest first > rax. rcx rdx are lost */
	xorl	%eax, %eax
	xorl	%ecx, %ecx
1:	cmpq	%r13, %r12
	jae	u_bad
	movzbl	(%r12), %edx
	incq	%r12
	pushq	%rdx
	andl	$0x7f, %edx
	shlq	%cl, %rdx
	orq	%rdx, %rax
	popq	%rdx
	testb	$0x80, %dl
	je	2f
	addl	$7, %ecx
	cmpl	$63, %ecx
	jb	1b
	jmp	u_bad
2:	ret
	.size	x_number, .-x_number

	.type	u_xz, @function
u_xz:
	subq	$88, %rsp
.Lxz_file:
	leaq	32(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movq	(%r12), %rcx
	movabsq	$0xffffffffffff, %rdx
	andq	%rcx, %rdx
	movabsq	$0x005a587a37fd, %rax
	cmpq	%rax, %rdx
	jne	u_bad
	leaq	6(%r12), %rdi
	movl	$2, %esi
	movl	$-1, %eax
	call	u_sum
	notl	%eax
	cmpl	8(%r12), %eax
	jne	u_bad
	movzwl	6(%r12), %eax
	movq	%rax, 80(%rsp)
	testl	$0xf0ff, %eax
	jne	u_new
	movq	$0, 40(%rsp)
	movq	$0, 48(%rsp)
	movq	$0, 56(%rsp)
	shrl	$8, %eax
	movl	%eax, x_kind(%rip)
	leaq	x_sums(%rip), %rcx
	movzbl	(%rcx,%rax), %eax
	movq	%rax, 24(%rsp)
	addq	$12, %r12
.Lxz_block:
	leaq	12(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movq	%r12, (%rsp)
	movq	u_all(%rip), %rax
	movq	%rax, 64(%rsp)
	movzbl	(%r12), %eax
	testl	%eax, %eax
	je	.Lxz_index
	leaq	4(%r12,%rax,4), %r8		/* after the header */
	cmpq	%r13, %r8
	ja	u_bad
	movq	%r12, %rdi
	leaq	(,%rax,4), %rsi
	movl	$-1, %eax
	pushq	%r8
	call	u_sum
	popq	%r8
	notl	%eax
	cmpl	-4(%r8), %eax
	jne	u_bad
	movzbl	1(%r12), %eax
	addq	$2, %r12
	testb	$0x3f, %al			/* more than one filter, or what nobody uses */
	jne	u_new
	movl	$2, %ecx			/* the two sizes, if they are said */
1:	addb	%al, %al
	jnc	3f
2:	incq	%r12
	cmpq	%r8, %r12
	jae	u_bad
	testb	$0x80, -1(%r12)
	jne	2b
3:	decl	%ecx
	jne	1b
	cmpw	$0x0121, (%r12)
	jne	u_new
	movzbl	2(%r12), %ecx
	movq	%r8, %r12
	cmpl	$33, %ecx			/* 2 or 3, times a power of two: up to 192 MB */
	ja	u_new
	movl	%ecx, %edi
	andl	$1, %edi
	orl	$2, %edi
	shrl	$1, %ecx
	addl	$11, %ecx
	shlq	%cl, %rdi
	call	u_buffer
	movl	$0, x_ready(%rip)
	movq	$-1, u_crc(%rip)
	movq	24(%rsp), %rax
	xorl	%ecx, %ecx
	cmpq	$8, %rax
	ja	11f
	movl	%eax, %ecx
	shrl	$2, %ecx			/* 0, 4 and 8 bytes: none, CRC-32, CRC-64 */
11:	cmpl	$10, x_kind(%rip)
	jne	12f
	movl	$4, %ecx
	movdqa	x_iv(%rip), %xmm0
	movdqa	x_iv+16(%rip), %xmm1
	movups	%xmm0, u_ss(%rip)
	movups	%xmm1, u_ss+16(%rip)
	movq	$0, u_sn(%rip)
12:	movq	%rcx, u_how(%rip)
.Lxz_piece:
	cmpq	%r15, %r14
	jb	1f
	call	u_flush
1:	leaq	6(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movzbl	(%r12), %edx
	testl	%edx, %edx
	je	.Lxz_end
	movzwl	1(%r12), %eax
	xchgb	%al, %ah
	cmpl	$0x80, %edx
	jae	3f
	/* bytes as they are; 1: all that was before is forgotten */
	cmpl	$2, %edx
	ja	u_bad
	je	2f
	movl	$1, x_ready(%rip)
	movq	$0, x_pos(%rip)
2:	testl	$1, x_ready(%rip)
	je	u_bad
	leaq	3(%r12), %rsi
	leaq	1(%rax), %rdx
	leaq	(%rsi,%rdx), %r12
	cmpq	%r13, %r12
	ja	u_bad
	addq	%rdx, x_pos(%rip)
	movq	%r14, %rdi
	addq	%rdx, %r14
	call	memcpy@PLT
	jmp	.Lxz_piece
3:	movl	%edx, %ecx
	andl	$0x1f, %ecx
	shll	$16, %ecx
	leal	1(%rcx,%rax), %eax		/* what comes out: up to 2 MB */
	movq	%rax, x_room(%rip)
	movzwl	3(%r12), %ecx
	xchgb	%cl, %ch
	addq	$5, %r12
	shrl	$5, %edx
	andl	$3, %edx
	movl	%edx, 8(%rsp)
	cmpl	$3, %edx
	jne	4f
	movl	$1, x_ready(%rip)
	movq	$0, x_pos(%rip)
4:	testl	$1, x_ready(%rip)
	je	u_bad
	cmpl	$2, %edx
	jb	5f
	movzbl	(%r12), %eax
	incq	%r12
	cmpl	$225, %eax
	jae	u_bad
	pushq	%rcx
	xorl	%edx, %edx
	movl	$45, %ecx
	divl	%ecx
	movl	%eax, %ecx
	movl	$1, %esi
	shll	%cl, %esi
	decl	%esi
	movl	%esi, x_pb(%rip)
	movl	%edx, %eax
	xorl	%edx, %edx
	movl	$9, %ecx
	divl	%ecx
	movl	%edx, x_lc(%rip)
	addl	%eax, %edx
	cmpl	$4, %edx
	ja	u_bad
	movl	%eax, %ecx
	movl	$1, %esi
	shll	%cl, %esi
	decl	%esi
	movl	%esi, x_lp(%rip)
	popq	%rcx
	orl	$4, x_ready(%rip)
5:	leaq	1(%r12,%rcx), %rax
	movq	%rax, 16(%rsp)
	cmpq	%r13, %rax
	ja	u_bad
	cmpl	$1, 8(%rsp)
	jb	6f
	testl	$4, x_ready(%rip)
	je	u_bad
	orl	$2, x_ready(%rip)
	leaq	x_p(%rip), %rdi
	movl	$0x04000400, %eax
	movl	$XP_ALL/2+1, %ecx
	rep stosl
	movq	$0, x_state(%rip)
	movq	$0, x_rep(%rip)
	movq	$0, x_rep+8(%rip)
6:	testl	$2, x_ready(%rip)
	je	u_bad
	/* 2 MB may be more than there is: give what is there, and if that is not enough a bigger buffer */
	leaq	(%r14), %rax
	addq	x_room(%rip), %rax
	leaq	SPARE-64(%r15), %rcx
	cmpq	%rcx, %rax
	jbe	7f
	call	u_flush
	movq	%r14, %rax
	addq	x_room(%rip), %rax
	leaq	SPARE-64(%r15), %rcx
	cmpq	%rcx, %rax
	jbe	7f
	movq	%r14, %rbx
	subq	u_base(%rip), %rbx
	addq	$0x200000, u_room(%rip)
	movq	u_base(%rip), %rdi
	movq	u_room(%rip), %rsi
	call	realloc@PLT
	testq	%rax, %rax
	je	u_bad
	movq	%rax, u_base(%rip)
	leaq	(%rax,%rbx), %r14
	movq	%r14, u_sent(%rip)
	addq	u_room(%rip), %rax
	leaq	-SPARE-64(%rax), %r15
7:	movq	%r14, %rax
	addq	x_room(%rip), %rax
	movq	%rax, x_stop(%rip)
	call	x_piece
	cmpq	16(%rsp), %r12
	jne	u_bad
	testl	%ebp, %ebp
	jne	u_bad
	jmp	.Lxz_piece
.Lxz_end:
	incq	%r12
	call	u_flush
	movq	%r12, %rax
	subq	(%rsp), %rax
	movq	%rax, %rcx
	addq	24(%rsp), %rcx
	addq	%rcx, 48(%rsp)
	movq	u_all(%rip), %rcx
	subq	64(%rsp), %rcx
	addq	%rcx, 56(%rsp)
	incq	40(%rsp)
7:	testb	$3, %al				/* zeros up to a multiple of 4, then the sum */
	je	8f
	cmpb	$0, (%r12)
	jne	u_bad
	incq	%r12
	incl	%eax
	jmp	7b
8:	addq	24(%rsp), %r12
	cmpq	%r13, %r12
	ja	u_bad
	movq	u_crc(%rip), %rax
	notq	%rax
	cmpq	$1, u_how(%rip)
	jb	.Lxz_block
	ja	3f
	cmpl	-4(%r12), %eax
	jne	u_bad
	jmp	.Lxz_block
3:	cmpq	$2, u_how(%rip)
	jne	4f
	cmpq	-8(%r12), %rax
	jne	u_bad
	jmp	.Lxz_block
4:	movq	u_sn(%rip), %rax		/* the end of SHA-256: 0x80, zeros, how many bits */
	movl	%eax, %ecx
	andl	$63, %ecx
	leaq	u_sb(%rip), %rsi
	leaq	1(%rsi,%rcx), %rdi
	movb	$0x80, -1(%rdi)
	movl	$1, %edx
	cmpl	$56, %ecx
	jb	5f
	incl	%edx
5:	shlq	$3, %rax
	bswapq	%rax
	movq	%rax, %r8
	movl	%edx, %ecx
	shll	$6, %ecx
	addq	%rsi, %rcx
	movq	%rcx, %r9
	subq	%rdi, %rcx
	xorl	%eax, %eax
	rep stosb
	movq	%r8, -8(%r9)
	leaq	u_ss(%rip), %rdi
	call	sha256_go
	xorl	%ecx, %ecx
6:	leaq	u_ss(%rip), %rax
	movl	(%rax,%rcx,4), %eax
	bswapl	%eax
	cmpl	-32(%r12,%rcx,4), %eax
	jne	u_bad
	incl	%ecx
	cmpl	$8, %ecx
	jb	6b
	jmp	.Lxz_block
.Lxz_index:
	/* it says again how many blocks there were and how big, and it has a sum; then what goes last, that has another */
	movq	%r12, 72(%rsp)
	incq	%r12
	call	x_number
	cmpq	40(%rsp), %rax
	jne	u_bad
	movq	%rax, %rbx
1:	testq	%rbx, %rbx
	je	2f
	call	x_number
	subq	%rax, 48(%rsp)
	call	x_number
	subq	%rax, 56(%rsp)
	decq	%rbx
	jmp	1b
2:	cmpq	$0, 48(%rsp)
	jne	u_bad
	cmpq	$0, 56(%rsp)
	jne	u_bad
	movq	%r12, %rax
	subq	72(%rsp), %rax
3:	testb	$3, %al
	je	4f
	cmpb	$0, (%r12)
	jne	u_bad
	incq	%r12
	incl	%eax
	jmp	3b
4:	leaq	16(%r12), %rax
	cmpq	%r13, %rax
	ja	u_bad
	movq	72(%rsp), %rdi
	movq	%r12, %rsi
	subq	%rdi, %rsi
	movl	%esi, %ebx
	movl	$-1, %eax
	call	u_sum
	notl	%eax
	cmpl	(%r12), %eax
	jne	u_bad
	leaq	8(%r12), %rdi
	movl	$6, %esi
	movl	$-1, %eax
	call	u_sum
	notl	%eax
	cmpl	4(%r12), %eax
	jne	u_bad
	shrl	$2, %ebx			/* the index is so long: 4 more, and one less is written */
	cmpl	8(%r12), %ebx
	jne	u_bad
	movzwl	12(%r12), %eax
	cmpl	80(%rsp), %eax
	jne	u_bad
	cmpw	$0x5a59, 14(%r12)		/* YZ */
	jne	u_bad
	addq	$16, %r12
	/* another one after it, or zeros, four at a time */
5:	cmpq	%r13, %r12
	jae	6f
	cmpl	$0, (%r12)
	jne	.Lxz_file
	addq	$4, %r12
	cmpq	%r13, %r12
	ja	u_bad
	jmp	5b
6:	xorl	%ebx, %ebx
	xorl	%ebp, %ebp
	addq	$88, %rsp
	ret
	.section .rodata
x_after: .byte	0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 4, 5
	.balign	16
x_iv:	.long	0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
x_sums:	.byte	0, 4, 4, 4, 8, 8, 8, 16, 16, 16, 32, 32, 32, 64, 64, 64
	.text

/* ---- the kit ---------------------------------------------------------------------------------------------------- */

	.globl	h_mem_unpack
h_mem_unpack:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	leaq	u_i(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx
	movq	%rbx, u_job(%rip)
	movq	%rsp, u_sp(%rip)
	movq	$0, u_all(%rip)
	movq	$0, u_how(%rip)
	movl	$0xffffffff, u_crc(%rip)
	call	u_tables
	movq	8(%rbx), %r12
	movq	16(%rbx), %r13
	addq	%r12, %r13
	movq	(%rbx), %rax
	cmpq	$6, %rax
	ja	u_new
	leaq	9f(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
9:	.long	u_new-9b, 1f-9b, 2f-9b, 3f-9b, 4f-9b, 5f-9b, 6f-9b
	.text
1:	call	u_gzip
	jmp	8f
2:	call	u_bzip2
	jmp	8f
3:	call	u_zstd
	jmp	8f
4:	call	u_xz
	jmp	8f
6:	movq	%r12, %rdi			/* only its sum, and to the file */
	movq	16(%rbx), %rsi
	movq	%rsi, u_all(%rip)
	movl	$-1, %eax
	call	u_sum
	movl	%eax, u_crc(%rip)
61:	movq	%r13, %rdx
	subq	%r12, %rdx
	je	8f
	movl	24(%rbx), %edi
	movq	%r12, %rsi
	call	write@PLT
	testq	%rax, %rax
	jle	62f
	addq	%rax, %r12
	jmp	61b
62:	movl	$3, %eax
	jmp	u_out
5:	movq	$1, u_how(%rip)
	movl	$32768, %edi
	call	u_buffer
	call	u_deflate
	call	u_flush
8:	xorl	%eax, %eax
.Lun_done:
	movl	%eax, %ebp
	movq	u_job(%rip), %rbx
	movq	u_all(%rip), %rax
	movq	%rax, 32(%rbx)
	movl	u_crc(%rip), %eax
	notl	%eax
	movq	%rax, 40(%rbx)
	movq	u_base(%rip), %rdi
	call	free@PLT
	movq	$0, u_base(%rip)
	movl	%ebp, %edi
	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	jmp	sp_int

/* mem_msgpack(at, n) > S     MessagePack as JSON; bytes become their hexadecimal digits. "" when it is not right.
 * r12 in  r13 end  rbx out  r14 end of the room  r15 how deep.  0 arguments  16 what was made */
	.globl	h_mem_msgpack
h_mem_msgpack:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$40, %rsp
	leaq	u_ii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %r12
	movq	8(%rsp), %r13
	addq	%r12, %r13
	movq	%rsp, u_sp(%rip)
	movl	$65536, %edi
	call	malloc@PLT
	movq	%rax, u_base(%rip)
	movq	%rax, %rbx
	leaq	65536-64(%rax), %r14
	xorl	%r15d, %r15d
	call	mp_one
	jmp	1f
.Lmp_bad:
	movq	u_sp(%rip), %rsp
	movq	u_base(%rip), %rbx
1:	movb	$0, (%rbx)
	movq	u_base(%rip), %rdi
	addq	$40, %rsp			/* sp_str needs the r15 of who called us */
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	subq	$8, %rsp
	call	sp_str
	movq	u_base(%rip), %rdi
	movq	$0, u_base(%rip)
	call	free@PLT
	addq	$8, %rsp
	ret

/* room for rdi bytes more */
	.type	mp_room, @function
mp_room:
	leaq	(%rbx,%rdi), %rax
	cmpq	%r14, %rax
	ja	1f
	ret
1:	pushq	%rbp
	movq	u_base(%rip), %rax
	subq	%rax, %rbx
	leaq	64(%r14), %rsi
	subq	%rax, %rsi
	addq	%rsi, %rsi
	leaq	(%rsi,%rdi,2), %rsi
	movq	%rsi, %rbp
	movq	%rax, %rdi
	call	realloc@PLT
	movq	%rax, u_base(%rip)
	addq	%rax, %rbx
	leaq	-64(%rax,%rbp), %r14
	popq	%rbp
	ret
/* the next rcx bytes, the highest first > rax */
	.type	mp_be, @function
mp_be:
	leaq	(%r12,%rcx), %rax
	cmpq	%r13, %rax
	ja	.Lmp_bad
	xorl	%eax, %eax
1:	movzbl	(%r12), %edx
	shlq	$8, %rax
	orq	%rdx, %rax
	incq	%r12
	decq	%rcx
	jne	1b
	ret
	.type	mp_one, @function
mp_one:
	pushq	%rbp
	incq	%r15
	cmpq	$200, %r15
	ja	.Lmp_bad
	cmpq	%r13, %r12
	jae	.Lmp_bad
	movl	$64, %edi
	call	mp_room
	movzbl	(%r12), %ebp
	incq	%r12
	movl	%ebp, %eax
	cmpl	$0x80, %ebp
	jb	.Lmp_num
	cmpl	$0xe0, %ebp
	jae	.Lmp_neg
	andl	$15, %eax
	cmpl	$0x90, %ebp
	jb	.Lmp_map
	cmpl	$0xa0, %ebp
	jb	.Lmp_list
	movl	%ebp, %eax
	andl	$31, %eax
	cmpl	$0xc0, %ebp
	jb	.Lmp_text
	movl	$4, %ecx
	leaq	mp_null(%rip), %rsi
	je	.Lmp_word
	cmpl	$0xc1, %ebp
	je	.Lmp_bad
	leaq	mp_true(%rip), %rsi
	cmpl	$0xc3, %ebp
	je	.Lmp_word
	leaq	mp_false(%rip), %rsi
	movl	$5, %ecx
	jb	.Lmp_word
	cmpl	$0xc6, %ebp
	jbe	.Lmp_bin
	cmpl	$0xcc, %ebp
	jb	.Lmp_bad			/* what others add, and numbers with a point */
	cmpl	$0xcf, %ebp
	jbe	.Lmp_u
	cmpl	$0xd3, %ebp
	jbe	.Lmp_i
	cmpl	$0xd9, %ebp
	jb	.Lmp_bad
	cmpl	$0xdb, %ebp
	jbe	.Lmp_long
	movl	$2, %ecx
	testl	$1, %ebp
	je	1f
	movl	$4, %ecx
1:	call	mp_be
	cmpl	$0xde, %ebp
	jae	.Lmp_map
	jmp	.Lmp_list
.Lmp_word:
	movq	%rbx, %rdi
	rep movsb
	movq	%rdi, %rbx
	jmp	.Lmp_ret
.Lmp_u:	leal	-0xcc(%rbp), %ecx
	movl	$1, %eax
	shll	%cl, %eax
	movl	%eax, %ecx
	call	mp_be
	jmp	.Lmp_num
.Lmp_i:	leal	-0xd0(%rbp), %ecx
	movl	$1, %eax
	shll	%cl, %eax
	movl	%eax, %ecx
	leal	(,%rax,8), %ebp
	call	mp_be
	movl	$64, %ecx
	subl	%ebp, %ecx
	shlq	%cl, %rax
	sarq	%cl, %rax
	jmp	1f
.Lmp_neg:
	movsbq	%bpl, %rax
1:	testq	%rax, %rax
	jns	.Lmp_num
	movb	$'-', (%rbx)
	incq	%rbx
	negq	%rax
.Lmp_num:
	leaq	24(%rbx), %rdi			/* from the last digit on, then to its place */
	movq	%rdi, %rsi
	movl	$10, %ecx
1:	xorl	%edx, %edx
	divq	%rcx
	addb	$'0', %dl
	decq	%rsi
	movb	%dl, (%rsi)
	testq	%rax, %rax
	jne	1b
	movq	%rdi, %rcx
	subq	%rsi, %rcx
	movq	%rbx, %rdi
	rep movsb
	movq	%rdi, %rbx
	jmp	.Lmp_ret
.Lmp_long:
	leal	-0xd9(%rbp), %ecx
	movl	$1, %eax
	shll	%cl, %eax
	movl	%eax, %ecx
	call	mp_be
.Lmp_text:
	movq	%r13, %rcx
	subq	%r12, %rcx
	cmpq	%rcx, %rax
	ja	.Lmp_bad
	leaq	(%r12,%rax), %rbp
	leaq	8(,%rax,8), %rdi		/* \u0001 for each at worst */
	call	mp_room
	movb	$'"', (%rbx)
	incq	%rbx
1:	cmpq	%rbp, %r12
	jae	5f
	movzbl	(%r12), %eax
	incq	%r12
	cmpb	$' ', %al
	jb	3f
	cmpb	$'"', %al
	je	2f
	cmpb	$'\\', %al
	jne	4f
2:	movb	$'\\', (%rbx)
	incq	%rbx
	jmp	4f
3:	movl	$0x3030755c, (%rbx)
	movl	%eax, %ecx
	shrl	$4, %ecx
	addl	$'0', %ecx
	movb	%cl, 4(%rbx)
	addq	$5, %rbx
	andl	$15, %eax
	leaq	mp_hex(%rip), %rcx
	movb	(%rcx,%rax), %al
4:	movb	%al, (%rbx)
	incq	%rbx
	jmp	1b
5:	movb	$'"', (%rbx)
	incq	%rbx
	jmp	.Lmp_ret
.Lmp_bin:
	leal	-0xc4(%rbp), %ecx
	movl	$1, %eax
	shll	%cl, %eax
	movl	%eax, %ecx
	call	mp_be
	movq	%r13, %rcx
	subq	%r12, %rcx
	cmpq	%rcx, %rax
	ja	.Lmp_bad
	leaq	(%r12,%rax), %rbp
	leaq	8(,%rax,2), %rdi
	call	mp_room
	movb	$'"', (%rbx)
	incq	%rbx
	leaq	mp_hex(%rip), %rcx
1:	cmpq	%rbp, %r12
	jae	5b
	movzbl	(%r12), %eax
	incq	%r12
	movl	%eax, %edx
	shrl	$4, %edx
	andl	$15, %eax
	movb	(%rcx,%rdx), %dl
	movb	(%rcx,%rax), %al
	movb	%dl, (%rbx)
	movb	%al, 1(%rbx)
	addq	$2, %rbx
	jmp	1b
.Lmp_list:
	movq	%rax, %rbp
	movb	$'[', (%rbx)
	incq	%rbx
1:	testq	%rbp, %rbp
	je	2f
	call	mp_one
	decq	%rbp
	je	2f
	movb	$',', (%rbx)
	incq	%rbx
	jmp	1b
2:	movb	$']', (%rbx)
	incq	%rbx
	jmp	.Lmp_ret
.Lmp_map:
	movq	%rax, %rbp
	movb	$'{', (%rbx)
	incq	%rbx
1:	testq	%rbp, %rbp
	je	3f
	/* names are texts */
	cmpq	%r13, %r12
	jae	.Lmp_bad
	movzbl	(%r12), %eax
	cmpl	$0xa0, %eax
	jb	.Lmp_bad
	cmpl	$0xc0, %eax
	jb	2f
	cmpl	$0xd9, %eax
	jb	.Lmp_bad
	cmpl	$0xdb, %eax
	ja	.Lmp_bad
2:	call	mp_one
	movb	$':', (%rbx)
	incq	%rbx
	call	mp_one
	decq	%rbp
	je	3f
	movb	$',', (%rbx)
	incq	%rbx
	jmp	1b
3:	movb	$'}', (%rbx)
	incq	%rbx
.Lmp_ret:
	decq	%r15
	popq	%rbp
	ret

	.section .rodata
	.globl	n_mem_msgpack
n_mem_msgpack: .string "mem_msgpack"
u_ii:	.string	"ii"
mp_hex:	.string	"0123456789abcdef"
mp_null: .string "null"
mp_true: .string "true"
mp_false: .string "false"
	.globl	n_mem_unpack
n_mem_unpack: .string "mem_unpack"
u_i:	.string	"i"
u_order: .byte	16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15
	.balign	4
u_lens:	/* length, more bits */
	.short	3,0, 4,0, 5,0, 6,0, 7,0, 8,0, 9,0, 10,0, 11,1, 13,1, 15,1, 17,1, 19,2, 23,2, 27,2, 31,2
	.short	35,3, 43,3, 51,3, 59,3, 67,4, 83,4, 99,4, 115,4, 131,5, 163,5, 195,5, 227,5, 258,0
u_dist:	.short	1,0, 2,0, 3,0, 4,0, 5,1, 7,1, 9,2, 13,2, 17,3, 25,3, 33,4, 49,4, 65,5, 97,5, 129,6, 193,6
	.short	257,7, 385,7, 513,8, 769,8, 1025,9, 1537,9, 2049,10, 3073,10, 4097,11, 6145,11, 8193,12, 12289,12
	.short	16385,13, 24577,13
