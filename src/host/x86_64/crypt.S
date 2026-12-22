/* crypt.S — the parts of cryptography that must be fast or take the same time whatever the secret.
 * std/hash.lyn, std/big.lyn and std/tls.lyn do the rest.
 *   mem_sha(kind, state, data, blocks) > I    kind 256, 1 or 5; state 8, 5 or 4 words of 32 bits;
 *                                             512: 8 words of 64 bits, blocks of 128 bytes
 *   mem_xor(to, from, n) > I
 *   mem_stretch(kind, states, u, out, rounds) > I   the long part of PBKDF2, see std/hash.lyn
 * Numbers are n words of 64 bits, the lowest first; m is odd. All but big_less take constant time.
 *   big_mont(out, a, b, m, inv, n) > I        a*b/2^(64n) mod m, inv = big_ninv(m)
 *   big_add(out, a, b, m, n)  big_sub(...) > I     mod m, with a and b below m
 *   big_prog(area, prog, steps, m, inv, n) > I     many of those in a row
 *   big_swap(a, b, bit, n) > I                swaps when bit is 1
 *   big_less(a, b, n) > I                     1 when a < b
 *   mem_chacha(key, counter, nonce, data, n) > I   ChaCha20 over data, in place
 *   mem_poly(out, key, data, n) > I           Poly1305, 16 bytes
 *   mem_rows(job) > I                          rows of a database as JSON
 *   mem_match(job) > I                         a pattern in a text
 *   mem_aes(key, size, block, data, n) > I    mem_ghash(out, h, data, n) > I     for AES-GCM
 *   mem_same(a, b, n) > I                     1 when equal
 *   mem_rev(to, from, n) > I                  the same bytes backwards
 *   mem_unb64(to, from, n) > I                base64 to bytes, how many; skips other signs
 * Checked with the published examples: tests/dogfood/hashes.lyn. */
	.section	.note.GNU-stack,"",@progbits
	.text

	.macro	ENTER room
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$\room+24, %rsp
	movq	%rdi, \room(%rsp)
	movq	%rsi, \room+8(%rsp)
	movq	%rdx, \room+16(%rsp)
	.endm
	.macro	LEAVE_ room
	addq	$\room+24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.endm

/* rdi=state rsi=data rdx=blocks */
	.globl	sha256_go
	.type	sha256_go, @function
sha256_go:
	ENTER	256
.L2_block:
	cmpq	$0, 256+16(%rsp)
	jle	.L2_end
	movq	256+8(%rsp), %rsi
	xorl	%ecx, %ecx
1:	movl	(%rsi,%rcx,4), %eax
	bswapl	%eax
	movl	%eax, (%rsp,%rcx,4)
	incl	%ecx
	cmpl	$16, %ecx
	jb	1b
2:	movl	-60(%rsp,%rcx,4), %eax		/* w[i-15] */
	movl	%eax, %edx
	movl	%eax, %ebx
	rorl	$7, %eax
	rorl	$18, %edx
	shrl	$3, %ebx
	xorl	%edx, %eax
	xorl	%ebx, %eax
	movl	-8(%rsp,%rcx,4), %edx		/* w[i-2] */
	movl	%edx, %ebx
	movl	%edx, %ebp
	rorl	$17, %edx
	rorl	$19, %ebx
	shrl	$10, %ebp
	xorl	%ebx, %edx
	xorl	%ebp, %edx
	addl	%edx, %eax
	addl	-64(%rsp,%rcx,4), %eax
	addl	-28(%rsp,%rcx,4), %eax
	movl	%eax, (%rsp,%rcx,4)
	incl	%ecx
	cmpl	$64, %ecx
	jb	2b
	movq	256(%rsp), %rdi
	movl	(%rdi), %eax
	movl	4(%rdi), %ebx
	movl	8(%rdi), %ecx
	movl	12(%rdi), %edx
	movl	16(%rdi), %r8d
	movl	20(%rdi), %r9d
	movl	24(%rdi), %r10d
	movl	28(%rdi), %r11d
	leaq	k_sha256(%rip), %rbp
	xorl	%r15d, %r15d
3:	movl	%r8d, %r12d
	movl	%r8d, %r13d
	rorl	$6, %r12d
	rorl	$11, %r13d
	xorl	%r13d, %r12d
	rorl	$14, %r13d			/* 25 in all */
	xorl	%r13d, %r12d
	addl	%r11d, %r12d
	addl	(%rbp,%r15,4), %r12d
	addl	(%rsp,%r15,4), %r12d
	movl	%r9d, %r13d
	xorl	%r10d, %r13d
	andl	%r8d, %r13d
	xorl	%r10d, %r13d
	addl	%r13d, %r12d			/* t1 */
	movl	%eax, %r13d
	movl	%eax, %r14d
	rorl	$2, %r13d
	rorl	$13, %r14d
	xorl	%r14d, %r13d
	rorl	$9, %r14d			/* 22 in all */
	xorl	%r14d, %r13d
	movl	%eax, %r14d
	orl	%ebx, %r14d
	andl	%ecx, %r14d
	movl	%eax, %esi
	andl	%ebx, %esi
	orl	%esi, %r14d
	addl	%r14d, %r13d			/* t2 */
	movl	%r10d, %r11d
	movl	%r9d, %r10d
	movl	%r8d, %r9d
	leal	(%rdx,%r12), %r8d
	movl	%ecx, %edx
	movl	%ebx, %ecx
	movl	%eax, %ebx
	leal	(%r12,%r13), %eax
	incl	%r15d
	cmpl	$64, %r15d
	jb	3b
	addl	%eax, (%rdi)
	addl	%ebx, 4(%rdi)
	addl	%ecx, 8(%rdi)
	addl	%edx, 12(%rdi)
	addl	%r8d, 16(%rdi)
	addl	%r9d, 20(%rdi)
	addl	%r10d, 24(%rdi)
	addl	%r11d, 28(%rdi)
	addq	$64, 256+8(%rsp)
	decq	256+16(%rsp)
	jmp	.L2_block
.L2_end:
	LEAVE_	256
	.size	sha256_go, .-sha256_go

	.type	sha1_go, @function
sha1_go:
	ENTER	320
.L1_block:
	cmpq	$0, 320+16(%rsp)
	jle	.L1_end
	movq	320+8(%rsp), %rsi
	xorl	%ecx, %ecx
1:	movl	(%rsi,%rcx,4), %eax
	bswapl	%eax
	movl	%eax, (%rsp,%rcx,4)
	incl	%ecx
	cmpl	$16, %ecx
	jb	1b
2:	movl	-12(%rsp,%rcx,4), %eax
	xorl	-32(%rsp,%rcx,4), %eax
	xorl	-56(%rsp,%rcx,4), %eax
	xorl	-64(%rsp,%rcx,4), %eax
	roll	$1, %eax
	movl	%eax, (%rsp,%rcx,4)
	incl	%ecx
	cmpl	$80, %ecx
	jb	2b
	movq	320(%rsp), %rdi
	movl	(%rdi), %eax
	movl	4(%rdi), %ebx
	movl	8(%rdi), %ecx
	movl	12(%rdi), %edx
	movl	16(%rdi), %r8d
	xorl	%r15d, %r15d
3:	movl	%ecx, %r9d
	xorl	%edx, %r9d
	cmpl	$20, %r15d
	jae	4f
	andl	%ebx, %r9d
	xorl	%edx, %r9d
	addl	$0x5a827999, %r9d
	jmp	7f
4:	cmpl	$40, %r15d
	jae	5f
	xorl	%ebx, %r9d
	addl	$0x6ed9eba1, %r9d
	jmp	7f
5:	cmpl	$60, %r15d
	jae	6f
	movl	%ecx, %r9d
	orl	%edx, %r9d
	andl	%ebx, %r9d
	movl	%ecx, %r10d
	andl	%edx, %r10d
	orl	%r10d, %r9d
	addl	$0x8f1bbcdc, %r9d
	jmp	7f
6:	xorl	%ebx, %r9d
	addl	$0xca62c1d6, %r9d
7:	addl	%r8d, %r9d
	addl	(%rsp,%r15,4), %r9d
	movl	%eax, %r10d
	roll	$5, %r10d
	addl	%r10d, %r9d
	movl	%edx, %r8d
	movl	%ecx, %edx
	movl	%ebx, %ecx
	roll	$30, %ecx
	movl	%eax, %ebx
	movl	%r9d, %eax
	incl	%r15d
	cmpl	$80, %r15d
	jb	3b
	addl	%eax, (%rdi)
	addl	%ebx, 4(%rdi)
	addl	%ecx, 8(%rdi)
	addl	%edx, 12(%rdi)
	addl	%r8d, 16(%rdi)
	addq	$64, 320+8(%rsp)
	decq	320+16(%rsp)
	jmp	.L1_block
.L1_end:
	LEAVE_	320
	.size	sha1_go, .-sha1_go

	.type	md5_go, @function
md5_go:
	ENTER	0
.L5_block:
	cmpq	$0, 16(%rsp)
	jle	.L5_end
	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	movl	(%rdi), %eax
	movl	4(%rdi), %ebx
	movl	8(%rdi), %r8d
	movl	12(%rdi), %edx
	leaq	k_md5(%rip), %rbp
	leaq	s_md5(%rip), %r14
	xorl	%r15d, %r15d
3:	movl	%r15d, %r10d
	cmpl	$16, %r15d
	jae	4f
	movl	%r8d, %r9d			/* (b & c) | (~b & d) */
	xorl	%edx, %r9d
	andl	%ebx, %r9d
	xorl	%edx, %r9d
	jmp	7f
4:	cmpl	$32, %r15d
	jae	5f
	movl	%ebx, %r9d			/* (d & b) | (~d & c) */
	xorl	%r8d, %r9d
	andl	%edx, %r9d
	xorl	%r8d, %r9d
	leal	1(%r10,%r10,4), %r10d
	jmp	7f
5:	cmpl	$48, %r15d
	jae	6f
	movl	%ebx, %r9d
	xorl	%r8d, %r9d
	xorl	%edx, %r9d
	leal	5(%r10,%r10,2), %r10d
	jmp	7f
6:	movl	%edx, %r9d			/* c ^ (b | ~d) */
	notl	%r9d
	orl	%ebx, %r9d
	xorl	%r8d, %r9d
	imull	$7, %r10d, %r10d
7:	andl	$15, %r10d
	addl	%eax, %r9d
	addl	(%rbp,%r15,4), %r9d
	addl	(%rsi,%r10,4), %r9d
	movzbl	(%r14,%r15), %ecx
	roll	%cl, %r9d
	movl	%edx, %eax
	movl	%r8d, %edx
	movl	%ebx, %r8d
	addl	%r9d, %ebx
	incl	%r15d
	cmpl	$64, %r15d
	jb	3b
	addl	%eax, (%rdi)
	addl	%ebx, 4(%rdi)
	addl	%r8d, 8(%rdi)
	addl	%edx, 12(%rdi)
	addq	$64, 8(%rsp)
	decq	16(%rsp)
	jmp	.L5_block
.L5_end:
	LEAVE_	0
	.size	md5_go, .-md5_go

/* rdi=state rsi=data rdx=blocks of 128 */
	.type	sha512_go, @function
sha512_go:
	ENTER	640
.L3_block:
	cmpq	$0, 640+16(%rsp)
	jle	.L3_end
	movq	640+8(%rsp), %rsi
	xorl	%ecx, %ecx
1:	movq	(%rsi,%rcx,8), %rax
	bswapq	%rax
	movq	%rax, (%rsp,%rcx,8)
	incl	%ecx
	cmpl	$16, %ecx
	jb	1b
2:	movq	-120(%rsp,%rcx,8), %rax
	movq	%rax, %rdx
	movq	%rax, %rbx
	rorq	$1, %rax
	rorq	$8, %rdx
	shrq	$7, %rbx
	xorq	%rdx, %rax
	xorq	%rbx, %rax
	movq	-16(%rsp,%rcx,8), %rdx
	movq	%rdx, %rbx
	movq	%rdx, %rbp
	rorq	$19, %rdx
	rorq	$61, %rbx
	shrq	$6, %rbp
	xorq	%rbx, %rdx
	xorq	%rbp, %rdx
	addq	%rdx, %rax
	addq	-128(%rsp,%rcx,8), %rax
	addq	-56(%rsp,%rcx,8), %rax
	movq	%rax, (%rsp,%rcx,8)
	incl	%ecx
	cmpl	$80, %ecx
	jb	2b
	movq	640(%rsp), %rdi
	movq	(%rdi), %rax
	movq	8(%rdi), %rbx
	movq	16(%rdi), %rcx
	movq	24(%rdi), %rdx
	movq	32(%rdi), %r8
	movq	40(%rdi), %r9
	movq	48(%rdi), %r10
	movq	56(%rdi), %r11
	leaq	k_sha512(%rip), %rbp
	xorl	%r15d, %r15d
3:	movq	%r8, %r12
	movq	%r8, %r13
	rorq	$14, %r12
	rorq	$18, %r13
	xorq	%r13, %r12
	rorq	$23, %r13			/* 41 in all */
	xorq	%r13, %r12
	addq	%r11, %r12
	addq	(%rbp,%r15,8), %r12
	addq	(%rsp,%r15,8), %r12
	movq	%r9, %r13
	xorq	%r10, %r13
	andq	%r8, %r13
	xorq	%r10, %r13
	addq	%r13, %r12
	movq	%rax, %r13
	movq	%rax, %r14
	rorq	$28, %r13
	rorq	$34, %r14
	xorq	%r14, %r13
	rorq	$5, %r14			/* 39 in all */
	xorq	%r14, %r13
	movq	%rax, %r14
	orq	%rbx, %r14
	andq	%rcx, %r14
	movq	%rax, %rsi
	andq	%rbx, %rsi
	orq	%rsi, %r14
	addq	%r14, %r13
	movq	%r10, %r11
	movq	%r9, %r10
	movq	%r8, %r9
	leaq	(%rdx,%r12), %r8
	movq	%rcx, %rdx
	movq	%rbx, %rcx
	movq	%rax, %rbx
	leaq	(%r12,%r13), %rax
	incl	%r15d
	cmpl	$80, %r15d
	jb	3b
	addq	%rax, (%rdi)
	addq	%rbx, 8(%rdi)
	addq	%rcx, 16(%rdi)
	addq	%rdx, 24(%rdi)
	addq	%r8, 32(%rdi)
	addq	%r9, 40(%rdi)
	addq	%r10, 48(%rdi)
	addq	%r11, 56(%rdi)
	addq	$128, 640+8(%rsp)
	decq	640+16(%rsp)
	jmp	.L3_block
.L3_end:
	LEAVE_	640
	.size	sha512_go, .-sha512_go

/* rdi=out rsi=a rdx=b rcx=m r8=inv r9=n (1..64). t is n+2 words on the stack */
	.type	mont_go, @function
mont_go:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$568, %rsp			/* 0..527 t  528 out 536 b 544 inv 552 i */
	movq	%rdi, 528(%rsp)
	movq	%rdx, 536(%rsp)
	movq	%r8, 544(%rsp)
	movq	$0, 552(%rsp)
	xorl	%eax, %eax
1:	movq	$0, (%rsp,%rax,8)
	incq	%rax
	leaq	2(%r9), %rdx
	cmpq	%rdx, %rax
	jb	1b
.Lmg_i:
	movq	552(%rsp), %rax
	cmpq	%r9, %rax
	jae	.Lmg_end
	movq	536(%rsp), %rdx
	movq	(%rdx,%rax,8), %rbx		/* b[i] */
	xorl	%r10d, %r10d			/* carry */
	xorl	%r11d, %r11d
2:	movq	(%rsi,%r11,8), %rax
	mulq	%rbx
	addq	(%rsp,%r11,8), %rax
	adcq	$0, %rdx
	addq	%r10, %rax
	adcq	$0, %rdx
	movq	%rax, (%rsp,%r11,8)
	movq	%rdx, %r10
	incq	%r11
	cmpq	%r9, %r11
	jb	2b
	xorl	%edx, %edx
	addq	%r10, (%rsp,%r9,8)
	adcq	$0, %rdx
	movq	%rdx, 8(%rsp,%r9,8)
	movq	(%rsp), %rbx
	imulq	544(%rsp), %rbx			/* q */
	movq	(%rcx), %rax
	mulq	%rbx
	addq	(%rsp), %rax
	adcq	$0, %rdx
	movq	%rdx, %r10
	movl	$1, %r11d
3:	cmpq	%r9, %r11
	jae	4f
	movq	(%rcx,%r11,8), %rax
	mulq	%rbx
	addq	(%rsp,%r11,8), %rax
	adcq	$0, %rdx
	addq	%r10, %rax
	adcq	$0, %rdx
	movq	%rax, -8(%rsp,%r11,8)
	movq	%rdx, %r10
	incq	%r11
	jmp	3b
4:	movq	(%rsp,%r9,8), %rax
	xorl	%edx, %edx
	addq	%r10, %rax
	adcq	8(%rsp,%r9,8), %rdx
	movq	%rax, -8(%rsp,%r9,8)
	movq	%rdx, (%rsp,%r9,8)
	incq	552(%rsp)
	jmp	.Lmg_i
.Lmg_end:
	movq	528(%rsp), %rdi
	movq	%rsp, %rsi
	movq	%rcx, %rdx
	movq	(%rsp,%r9,8), %rax
	movq	%r9, %rcx
	call	cut_go
	addq	$568, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	mont_go, .-mont_go

/* rdi=out rsi=t rdx=m rcx=n rax=the word above t: out = t - m when t >= m, else t.
 * Always both, then one is chosen with a mask. rdi may be rsi */
	.type	cut_go, @function
cut_go:
	pushq	%rbx
	xorl	%r8d, %r8d
	xorl	%r10d, %r10d			/* borrow */
1:	movq	(%rsi,%r8,8), %r11
	xorl	%ebx, %ebx
	subq	%r10, %r11
	adcq	$0, %rbx
	subq	(%rdx,%r8,8), %r11
	adcq	$0, %rbx
	movq	%rbx, %r10
	incq	%r8
	cmpq	%rcx, %r8
	jb	1b
	subq	%r10, %rax			/* below 0: t < m */
	sarq	$63, %rax
	notq	%rax				/* all ones: take m off */
	xorl	%r8d, %r8d
	xorl	%r10d, %r10d
2:	movq	(%rdx,%r8,8), %r9
	andq	%rax, %r9
	movq	(%rsi,%r8,8), %r11
	xorl	%ebx, %ebx
	subq	%r10, %r11
	adcq	$0, %rbx
	subq	%r9, %r11
	adcq	$0, %rbx
	movq	%rbx, %r10
	movq	%r11, (%rdi,%r8,8)
	incq	%r8
	cmpq	%rcx, %r8
	jb	2b
	popq	%rbx
	ret
	.size	cut_go, .-cut_go

	.globl	h_big_mont
h_big_mont:
	subq	$56, %rsp
	leaq	c_i6(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	40(%rsp), %r9
	leaq	-1(%r9), %rax
	cmpq	$63, %rax
	ja	.Lbig_bad
	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	movq	16(%rsp), %rdx
	movq	24(%rsp), %rcx
	movq	32(%rsp), %r8
	call	mont_go
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_int
.Lbig_bad:
	leaq	c_bad(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* -1/m mod 2^64: five steps of Newton from a value right in 5 bits */
	.globl	h_big_ninv
h_big_ninv:
	subq	$24, %rsp
	leaq	c_i6+5(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rax
	movq	(%rax), %rdx
	leaq	(%rdx,%rdx,2), %rax
	xorq	$2, %rax
	movl	$5, %ecx
1:	movq	%rax, %rdi
	imulq	%rdx, %rdi
	negq	%rdi
	addq	$2, %rdi
	imulq	%rdi, %rax
	decl	%ecx
	jnz	1b
	negq	%rax
	movq	%rax, %rdi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_big_add
h_big_add:
	subq	$56, %rsp
	leaq	c_i6+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	call	.Lbig_five
	call	add_go
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_int
.Lbig_five:
	movq	8(%rsp), %rdi
	movq	16(%rsp), %rsi
	movq	24(%rsp), %rdx
	movq	32(%rsp), %rcx
	movq	40(%rsp), %r9
	ret

/* rdi=out rsi=a rdx=b rcx=m r9=n */
	.type	add_go, @function
add_go:
	xorl	%r8d, %r8d
	xorl	%eax, %eax
1:	movq	(%rsi,%r8,8), %r10
	xorl	%r11d, %r11d
	addq	%rax, %r10
	adcq	$0, %r11
	addq	(%rdx,%r8,8), %r10
	adcq	$0, %r11
	movq	%r11, %rax
	movq	%r10, (%rdi,%r8,8)
	incq	%r8
	cmpq	%r9, %r8
	jb	1b
	movq	%rdi, %rsi
	movq	%rcx, %rdx
	movq	%r9, %rcx
	jmp	cut_go
	.size	add_go, .-add_go

	.globl	h_big_sub
h_big_sub:
	subq	$56, %rsp
	leaq	c_i6+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	call	.Lbig_five
	call	sub_go
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_int

/* rdi=out rsi=a rdx=b rcx=m r9=n */
	.type	sub_go, @function
sub_go:
	pushq	%rbx
	xorl	%r8d, %r8d
	xorl	%eax, %eax
1:	movq	(%rsi,%r8,8), %r10
	xorl	%r11d, %r11d
	subq	%rax, %r10
	adcq	$0, %r11
	subq	(%rdx,%r8,8), %r10
	adcq	$0, %r11
	movq	%r11, %rax
	movq	%r10, (%rdi,%r8,8)
	incq	%r8
	cmpq	%r9, %r8
	jb	1b
	negq	%rax				/* went below 0: put m back */
	xorl	%r8d, %r8d
	xorl	%ebx, %ebx
2:	movq	(%rcx,%r8,8), %r10
	andq	%rax, %r10
	xorl	%r11d, %r11d
	addq	%rbx, %r10
	adcq	$0, %r11
	addq	%r10, (%rdi,%r8,8)
	adcq	$0, %r11
	movq	%r11, %rbx
	incq	%r8
	cmpq	%r9, %r8
	jb	2b
	popq	%rbx
	ret
	.size	sub_go, .-sub_go

/* big_prog(area, prog, steps, m, inv, n): each step is 4 bytes, sign out a b: numbers of places of n
 * words in area. sign 0 multiplies (Montgomery), 1 adds, 2 subtracts */
	.globl	h_big_prog
h_big_prog:
	subq	$56, %rsp
	leaq	c_i6(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	40(%rsp), %r9
	leaq	-1(%r9), %rax
	cmpq	$63, %rax
	ja	.Lbig_bad
	movq	8(%rsp), %rbx
1:	decq	16(%rsp)
	js	9f
	movq	40(%rsp), %r9
	movq	(%rsp), %rax
	leaq	(,%r9,8), %rcx
	movzbl	1(%rbx), %edi
	imulq	%rcx, %rdi
	addq	%rax, %rdi
	movzbl	2(%rbx), %esi
	imulq	%rcx, %rsi
	addq	%rax, %rsi
	movzbl	3(%rbx), %edx
	imulq	%rcx, %rdx
	addq	%rax, %rdx
	movq	24(%rsp), %rcx
	movq	32(%rsp), %r8
	movzbl	(%rbx), %eax
	addq	$4, %rbx
	cmpl	$1, %eax
	je	2f
	ja	3f
	call	mont_go
	jmp	1b
2:	call	add_go
	jmp	1b
3:	call	sub_go
	jmp	1b
9:	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_int

	.globl	h_big_swap
h_big_swap:
	subq	$40, %rsp
	leaq	c_iiii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	movq	16(%rsp), %rax
	movq	24(%rsp), %rcx
	negq	%rax
	xorl	%r8d, %r8d
1:	movq	(%rdi,%r8,8), %rdx
	xorq	(%rsi,%r8,8), %rdx
	andq	%rax, %rdx
	xorq	%rdx, (%rdi,%r8,8)
	xorq	%rdx, (%rsi,%r8,8)
	incq	%r8
	cmpq	%rcx, %r8
	jb	1b
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_int

	.globl	h_big_less
h_big_less:
	subq	$24, %rsp
	leaq	c_iiii+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rsi
	movq	8(%rsp), %rdx
	movq	16(%rsp), %rcx
	xorl	%edi, %edi
1:	decq	%rcx
	js	2f
	movq	(%rsi,%rcx,8), %rax
	cmpq	(%rdx,%rcx,8), %rax
	je	1b
	setb	%dil
2:	addq	$24, %rsp
	jmp	sp_int

	.globl	h_mem_same
h_mem_same:
	subq	$24, %rsp
	leaq	c_iiii+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rsi
	movq	8(%rsp), %rdx
	movq	16(%rsp), %rcx
	xorl	%eax, %eax
1:	decq	%rcx
	js	2f
	movb	(%rsi,%rcx), %bl
	xorb	(%rdx,%rcx), %bl
	orb	%bl, %al
	jmp	1b
2:	xorl	%edi, %edi
	testb	%al, %al
	sete	%dil
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_mem_rev
h_mem_rev:
	subq	$24, %rsp
	leaq	c_iiii+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	movq	16(%rsp), %rcx
1:	decq	%rcx
	js	2f
	movb	(%rsi,%rcx), %al
	movb	%al, (%rdi)
	incq	%rdi
	jmp	1b
2:	xorl	%edi, %edi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_mem_unb64
h_mem_unb64:
	subq	$24, %rsp
	leaq	c_iiii+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	movq	8(%rsp), %rsi
	movq	16(%rsp), %rcx
	xorl	%eax, %eax			/* bits */
	xorl	%edx, %edx			/* how many */
1:	decq	%rcx
	js	8f
	movzbl	(%rsi), %ebx
	incq	%rsi
	leal	-'A'(%rbx), %r8d
	cmpl	$25, %r8d
	jbe	3f
	leal	-'a'(%rbx), %r8d
	cmpl	$25, %r8d
	ja	2f
	addl	$26, %r8d
	jmp	3f
2:	leal	-'0'(%rbx), %r8d
	cmpl	$9, %r8d
	leal	52(%r8), %r8d
	jbe	3f
	movl	$62, %r8d
	cmpl	$'+', %ebx
	je	3f
	movl	$63, %r8d
	cmpl	$'/', %ebx
	jne	1b
3:	shll	$6, %eax
	orl	%r8d, %eax
	addl	$6, %edx
	cmpl	$8, %edx
	jb	1b
	subl	$8, %edx
	movl	%eax, %r8d
	xchgl	%ecx, %edx			/* rcx is below 2^31 here */
	shrl	%cl, %r8d
	xchgl	%ecx, %edx
	movb	%r8b, (%rdi)
	incq	%rdi
	jmp	1b
8:	subq	(%rsp), %rdi
	addq	$24, %rsp
	jmp	sp_int

	.macro	QR a, b, c, d
	addl	\b, \a
	xorl	\a, \d
	roll	$16, \d
	addl	\d, \c
	xorl	\c, \b
	roll	$12, \b
	addl	\b, \a
	xorl	\a, \d
	roll	$8, \d
	addl	\d, \c
	xorl	\c, \b
	roll	$7, \b
	.endm
	.macro	QM a, b, c, d
	movl	4*\a(%rsp), %eax
	movl	4*\b(%rsp), %ebx
	movl	4*\c(%rsp), %ecx
	movl	4*\d(%rsp), %edx
	QR	%eax, %ebx, %ecx, %edx
	movl	%eax, 4*\a(%rsp)
	movl	%ebx, 4*\b(%rsp)
	movl	%ecx, 4*\c(%rsp)
	movl	%edx, 4*\d(%rsp)
	.endm

/* 0 work  64 start  128 arguments */
	.globl	h_mem_chacha
h_mem_chacha:
	subq	$168, %rsp
	leaq	c_iiiii(%rip), %rdi
	leaq	128(%rsp), %rsi
	call	rs_args
	movl	$0x61707865, 64(%rsp)
	movl	$0x3320646e, 68(%rsp)
	movl	$0x79622d32, 72(%rsp)
	movl	$0x6b206574, 76(%rsp)
	movq	128(%rsp), %rax
	movdqu	(%rax), %xmm0
	movdqu	16(%rax), %xmm1
	movups	%xmm0, 80(%rsp)
	movups	%xmm1, 96(%rsp)
	movq	136(%rsp), %rax
	movl	%eax, 112(%rsp)
	movq	144(%rsp), %rax
	movq	(%rax), %rdx
	movq	%rdx, 116(%rsp)
	movl	8(%rax), %edx
	movl	%edx, 124(%rsp)
1:	cmpq	$0, 160(%rsp)
	jle	9f
	xorl	%ecx, %ecx
2:	movdqu	64(%rsp,%rcx), %xmm0
	movups	%xmm0, (%rsp,%rcx)
	addl	$16, %ecx
	cmpl	$64, %ecx
	jb	2b
	movl	$10, %r8d
3:	QM	0, 4, 8, 12
	QM	1, 5, 9, 13
	QM	2, 6, 10, 14
	QM	3, 7, 11, 15
	QM	0, 5, 10, 15
	QM	1, 6, 11, 12
	QM	2, 7, 8, 13
	QM	3, 4, 9, 14
	decl	%r8d
	jnz	3b
	xorl	%ecx, %ecx
4:	movl	64(%rsp,%rcx,4), %eax
	addl	%eax, (%rsp,%rcx,4)
	incl	%ecx
	cmpl	$16, %ecx
	jb	4b
	movq	152(%rsp), %rdi
	xorl	%ecx, %ecx
5:	movb	(%rsp,%rcx), %al
	xorb	%al, (%rdi,%rcx)
	incq	%rcx
	cmpq	160(%rsp), %rcx
	jae	6f
	cmpq	$64, %rcx
	jb	5b
6:	addq	$64, 152(%rsp)
	subq	$64, 160(%rsp)
	incl	112(%rsp)
	jmp	1b
9:	pxor	%xmm0, %xmm0
	xorl	%ecx, %ecx
8:	movups	%xmm0, (%rsp,%rcx)
	addl	$16, %ecx
	cmpl	$128, %ecx
	jb	8b
	xorl	%edi, %edi
	addq	$168, %rsp
	jmp	sp_int

/* mem_rows(job) > I: the rows of a database that are waiting, as JSON with commas between them; how many now, -1 when one
 * is broken. Each comes in a message: a letter, its length (4 bytes, high first, itself included), how many values (2 bytes),
 * and for each value its length (4 bytes, below 0 is null) and its text. It stops at another letter, at a message that is
 * not whole, or when there is no room, and leaves in job where it stopped.
 * job, 8 bytes each: 0 where to write  8 end of that room  16 data  24 end of the data  32 columns  40 how many columns
 *   48 bytes in all their names  56 rows so far  64 the letter  72 the shape of a message:
 *   0 as above (PostgreSQL)  1 MySQL: length (3 bytes, low first), a number, and values with their length in 1, 3, 4 or 9
 *   bytes; it stops at the end mark (254 in a short message) and at an error (255)  2 one of those without its first 4 bytes
 * columns, 24 bytes each: where its `"name":` is, how long, and how to write it: 0 text, 1 whole number,
 *   2 t or f, 3 any number (as text when JSON would round it: over 15 digits, 18 when it is whole), 4 bytes as 0x and hexadecimal */
	.globl	h_mem_rows
h_mem_rows:
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$16, %rsp
	leaq	c_iiiii+4(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbp			/* rbp = job */
	xorl	%r12d, %r12d			/* r12 = rows now */
.Lrs_one:
	movq	16(%rbp), %rsi
	movq	24(%rbp), %rax
	subq	%rsi, %rax
	cmpq	$1, 72(%rbp)
	je	.Lrs_my
	ja	.Lrs_bare
	cmpq	$5, %rax
	jl	.Lrs_stop
	movb	(%rsi), %cl
	cmpb	64(%rbp), %cl
	jne	.Lrs_stop
	movl	1(%rsi), %ecx
	bswapl	%ecx
	movl	%ecx, %r8d			/* above 2^31 too: it is just too long */
	cmpq	$6, %r8
	jb	.Lrw_bad
	leaq	1(%r8), %rdx
	cmpq	%rax, %rdx
	ja	.Lrs_stop
	addq	%rsi, %rdx
	movq	%rdx, %r13			/* r13 = the next message */
	movq	40(%rbp), %r10
	leaq	(%r8,%r8,2), %rax		/* 6*n + 8*columns + names + 8 */
	leaq	8(%rax,%rax), %rax
	leaq	(%rax,%r10,8), %rax
	addq	48(%rbp), %rax
	movq	(%rbp), %rdi
	addq	%rdi, %rax
	cmpq	8(%rbp), %rax
	ja	.Lrs_stop
	movq	32(%rbp), %r9
	movq	%r13, %r8			/* r8 = end of this one */
	addq	$5, %rsi
	movzwl	(%rsi), %eax
	rolw	$8, %ax
	movzwl	%ax, %eax
	cmpq	%r10, %rax
	jne	.Lrw_bad
	addq	$2, %rsi
.Lrs_open:
	cmpq	$0, 56(%rbp)
	je	1f
	movb	$',', (%rdi)
	incq	%rdi
1:	movb	$'{', (%rdi)
	incq	%rdi
.Lrw_next:
	testq	%r10, %r10
	je	.Lrw_end
	movq	%rsi, %r11
	movq	(%r9), %rsi
	movq	8(%r9), %rcx
	rep movsb
	movq	%r11, %rsi
	cmpq	$0, 72(%rbp)
	jne	.Lrs_mylen
	leaq	4(%rsi), %rax
	cmpq	%r8, %rax
	ja	.Lrw_bad
	movl	(%rsi), %ecx
	movq	%rax, %rsi
	bswapl	%ecx
	testl	%ecx, %ecx
	js	.Lrw_null
.Lrs_value:
	leaq	(%rsi,%rcx), %r11		/* r11 = end of this value */
	cmpq	%r8, %r11
	ja	.Lrw_bad
	movq	16(%r9), %rax
	cmpq	$1, %rax
	jb	.Lrw_text
	je	.Lrw_whole
	cmpq	$2, %rax
	je	.Lrw_bool
	cmpq	$4, %rax
	je	.Lrw_hex
/* a number: rdx looks ahead, ebx counts digits */
	movq	%rsi, %rdx
	xorl	%ebx, %ebx
	cmpq	%r11, %rdx
	je	.Lrw_text
	cmpb	$'-', (%rdx)
	jne	1f
	incq	%rdx
1:	cmpq	%r11, %rdx
	je	.Lrw_text
	cmpb	$'0', (%rdx)
	jne	2f
	incq	%rdx				/* 0 is alone before the point */
	incl	%ebx
	jmp	3f
2:	call	.Lrw_digits
	testl	%eax, %eax
	je	.Lrw_text
3:	cmpq	%r11, %rdx
	jne	4f
	cmpl	$18, %ebx
	ja	.Lrw_text
	jmp	.Lrw_copy
4:	cmpb	$'.', (%rdx)
	jne	5f
	incq	%rdx
	call	.Lrw_digits
	testl	%eax, %eax
	je	.Lrw_text
	cmpq	%r11, %rdx
	je	7f
5:	movb	(%rdx), %al
	orb	$32, %al
	cmpb	$'e', %al
	jne	.Lrw_text
	incq	%rdx
	cmpq	%r11, %rdx
	je	.Lrw_text
	cmpb	$'+', (%rdx)
	je	6f
	cmpb	$'-', (%rdx)
	jne	61f
6:	incq	%rdx
61:	call	.Lrw_digits
	testl	%eax, %eax
	je	.Lrw_text
	cmpq	%r11, %rdx
	jne	.Lrw_text
7:	cmpl	$15, %ebx
	ja	.Lrw_text
.Lrw_copy:
	movq	%r11, %rcx
	subq	%rsi, %rcx
	rep movsb
.Lrw_comma:
	movq	%r11, %rsi
.Lrw_comma2:
	movb	$',', (%rdi)
	incq	%rdi
	addq	$24, %r9
	decq	%r10
	jmp	.Lrw_next
.Lrw_whole:
	movq	%rsi, %rdx
	xorl	%ebx, %ebx
	cmpq	%r11, %rdx
	je	.Lrw_text
	cmpb	$'-', (%rdx)
	jne	1f
	incq	%rdx
1:	call	.Lrw_digits
	testl	%eax, %eax
	je	.Lrw_text
	cmpq	%r11, %rdx
	je	.Lrw_copy
	jmp	.Lrw_text
.Lrw_bool:
	movl	$0x736c6166, %eax		/* fals e */
	testl	%ecx, %ecx
	je	1f
	cmpb	$'t', (%rsi)
	jne	1f
	movl	$0x65757274, (%rdi)		/* true */
	addq	$4, %rdi
	jmp	.Lrw_comma
1:	movl	%eax, (%rdi)
	movb	$'e', 4(%rdi)
	addq	$5, %rdi
	jmp	.Lrw_comma
.Lrw_hex:
	movl	$0x783022, (%rdi)		/* "0x */
	addq	$3, %rdi
1:	cmpq	%r11, %rsi
	je	4f
	movzbl	(%rsi), %eax
	incq	%rsi
	movl	%eax, %edx
	shrl	$4, %eax
	andl	$15, %edx
	leaq	rw_hexa(%rip), %rcx
	movb	(%rcx,%rax), %al
	movb	(%rcx,%rdx), %ah
	movw	%ax, (%rdi)
	addq	$2, %rdi
	jmp	1b
4:	movb	$'"', (%rdi)
	incq	%rdi
	jmp	.Lrw_comma
rw_hexa:	.ascii	"0123456789abcdef"
.Lrw_null:
	movl	$0x6c6c756e, (%rdi)		/* null */
	addq	$4, %rdi
	jmp	.Lrw_comma2
.Lrw_text:
	movb	$'"', (%rdi)
	incq	%rdi
1:	cmpq	%r11, %rsi
	je	4f
	movzbl	(%rsi), %eax
	incq	%rsi
	cmpl	$32, %eax
	jb	3f
	cmpl	$'"', %eax
	je	2f
	cmpl	$'\\', %eax
	je	2f
	movb	%al, (%rdi)
	incq	%rdi
	jmp	1b
2:	movb	$'\\', (%rdi)
	movb	%al, 1(%rdi)
	addq	$2, %rdi
	jmp	1b
3:	movb	$'\\', (%rdi)
	movb	$'n', 1(%rdi)
	addq	$2, %rdi
	cmpl	$10, %eax
	je	1b
	movb	$'t', -1(%rdi)
	cmpl	$9, %eax
	je	1b
	movb	$'u', -1(%rdi)
	movw	$0x3030, (%rdi)
	movl	%eax, %edx
	shrl	$4, %edx
	addl	$'0', %edx
	movb	%dl, 2(%rdi)
	andl	$15, %eax
	leal	'0'(%rax), %edx
	leal	'a'-10(%rax), %eax
	cmpl	$'9', %edx
	cmovbe	%edx, %eax
	movb	%al, 3(%rdi)
	addq	$4, %rdi
	jmp	1b
4:	movb	$'"', (%rdi)
	incq	%rdi
	jmp	.Lrw_comma
.Lrw_end:
	cmpq	$0, 72(%rbp)
	je	2f
	cmpq	%r8, %rsi			/* nothing may be left over */
	jne	.Lrw_bad
2:	cmpq	$0, 40(%rbp)
	je	1f
	decq	%rdi				/* over the last comma */
1:	movb	$'}', (%rdi)
	incq	%rdi
	movq	%rdi, (%rbp)
	movq	%r13, 16(%rbp)
	incq	56(%rbp)
	incq	%r12
	jmp	.Lrs_one
.Lrw_bad:
	movq	$-1, %r12
.Lrs_stop:
	movq	%r12, %rdi
	addq	$16, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	jmp	sp_int
/* a message of MySQL: rsi at it, rax bytes there */
.Lrs_my:
	cmpq	$5, %rax
	jl	.Lrs_stop
	movl	(%rsi), %r8d
	andl	$0xffffff, %r8d
	cmpl	$0xffffff, %r8d			/* it goes on in the next one: not here */
	je	.Lrs_stop
	testl	%r8d, %r8d
	je	.Lrw_bad
	cmpb	$254, 4(%rsi)
	jae	.Lrs_stop
	leaq	4(%r8), %rdx
	cmpq	%rax, %rdx
	ja	.Lrs_stop
	addq	$4, %rsi
	jmp	1f
.Lrs_bare:
	testq	%rax, %rax
	jle	.Lrs_stop
	movq	%rax, %r8
1:	leaq	(%rsi,%r8), %r13
	movq	40(%rbp), %r10
	leaq	(%r8,%r8,2), %rax
	leaq	8(%rax,%rax), %rax
	leaq	(%rax,%r10,8), %rax
	addq	48(%rbp), %rax
	movq	(%rbp), %rdi
	addq	%rdi, %rax
	cmpq	8(%rbp), %rax
	ja	.Lrs_stop
	movq	32(%rbp), %r9
	movq	%r13, %r8
	jmp	.Lrs_open
.Lrs_mylen:
	cmpq	%r8, %rsi
	jae	.Lrw_bad
	movzbl	(%rsi), %ecx
	incq	%rsi
	cmpl	$251, %ecx
	jb	.Lrs_value
	je	.Lrw_null
	movl	%ecx, %eax
	movl	$2, %edx
	cmpl	$252, %eax
	je	1f
	incl	%edx
	cmpl	$253, %eax
	je	1f
	movl	$8, %edx
	cmpl	$254, %eax
	jne	.Lrw_bad
1:	leaq	(%rsi,%rdx), %rax
	cmpq	%r8, %rax
	ja	.Lrw_bad
	xorl	%ecx, %ecx
2:	decq	%rdx
	js	3f
	shlq	$8, %rcx
	movzbl	(%rsi,%rdx), %ebx
	orq	%rbx, %rcx
	jmp	2b
3:	movq	%rax, %rsi
	movq	%r8, %rax			/* before adding: a length can be anything */
	subq	%rsi, %rax
	cmpq	%rax, %rcx
	ja	.Lrw_bad
	jmp	.Lrs_value
/* rdx over the digits that follow; eax 0 when there is none */
.Lrw_digits:
	xorl	%eax, %eax
1:	cmpq	%r11, %rdx
	je	2f
	movzbl	(%rdx), %ecx
	subl	$'0', %ecx
	cmpl	$9, %ecx
	ja	2f
	incq	%rdx
	incl	%ebx
	movl	$1, %eax
	jmp	1b
2:	ret

/* mem_match(job) > I: looks for a pattern in a text; 1 when it is there. All the ways are followed at once, a step for each
 * byte: no pattern can make it wait for ever. The first match, and of those the longest.
 * job, 8 bytes each: 0 program  8 how many steps  16 text  24 its end  32 where to begin  40 work (72 bytes for each step + 64)
 *   48 where it starts  56 where it ends
 * a step, 24 bytes: what, x, y.  0 found  1 the byte x  2 a byte of the set at x (32 bytes, a bit each)  3 go to x  4 go to x and
 * to y  5 beginning of the text  6 end  7 between a word and what is not  8 the other places. x and y in 3 and 4: step numbers */
	.globl	h_mem_match
h_mem_match:
	subq	$24, %rsp
	leaq	c_iiiii+4(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rdi
	call	mt_run
	movl	%eax, %edi
	addq	$24, %rsp
	jmp	sp_int
	.globl	mt_run
	.type	mt_run, @function
mt_run:					/* rdi job > eax. 0 here list  8 there list  16 marks  24 stack  32 found start  40 turn */
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$56, %rsp
	movq	%rdi, %rbp
	movq	8(%rbp), %rcx
	movq	40(%rbp), %rax
	movq	%rax, (%rsp)
	shlq	$4, %rcx
	addq	%rcx, %rax
	movq	%rax, 8(%rsp)
	addq	%rcx, %rax
	movq	%rax, 24(%rsp)
	leaq	32(%rax,%rcx,2), %rax		/* the stack has two for each step */
	movq	%rax, 16(%rsp)
	movq	8(%rbp), %rcx
	movq	%rax, %rdi
	xorl	%eax, %eax
	rep stosq
	movq	$-1, 32(%rsp)
	movq	$1, 40(%rsp)
	xorl	%r13d, %r13d			/* r13 = how many here */
	movq	32(%rbp), %r12			/* r12 = where we are */
.Lmt_here:
	cmpq	$-1, 32(%rsp)
	jne	1f
	cmpq	24(%rbp), %r12			/* not in the middle of a letter */
	jae	0f
	movb	(%r12), %al
	andb	$0xc0, %al
	cmpb	$0x80, %al
	je	2f
0:	movq	(%rsp), %rdi			/* nothing found yet: a match may start here too */
	movq	%r13, %rsi
	xorl	%edx, %edx
	movq	%r12, %rcx
	call	.Lmt_add
	movq	%rsi, %r13
	jmp	2f
1:	testq	%r13, %r13
	je	.Lmt_end
2:	cmpq	24(%rbp), %r12
	jae	.Lmt_end
	incq	40(%rsp)
	xorl	%r14d, %r14d			/* r14 = how many there */
	xorl	%r15d, %r15d
	movzbl	(%r12), %ebx
	incq	%r12
3:	cmpq	%r13, %r15
	jae	6f
	movq	%r15, %rax
	incq	%r15
	shlq	$4, %rax
	addq	(%rsp), %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rcx
	cmpq	$-1, 32(%rsp)
	je	4f
	cmpq	32(%rsp), %rcx			/* it starts after the one that is found */
	ja	3b
4:	leaq	(%rdx,%rdx,2), %rax
	shlq	$3, %rax
	addq	(%rbp), %rax
	cmpq	$1, (%rax)
	jne	5f
	cmpq	%rbx, 8(%rax)
	jne	3b
	jmp	51f
5:	movq	8(%rax), %rax
	btq	%rbx, (%rax)
	jnc	3b
51:	incq	%rdx
	movq	8(%rsp), %rdi
	movq	%r14, %rsi
	call	.Lmt_add
	movq	%rsi, %r14
	jmp	3b
6:	movq	(%rsp), %rax
	movq	8(%rsp), %rcx
	movq	%rcx, (%rsp)
	movq	%rax, 8(%rsp)
	movq	%r14, %r13
	jmp	.Lmt_here
.Lmt_end:
	xorl	%edi, %edi
	movq	32(%rsp), %rax
	cmpq	$-1, %rax
	je	1f
	movq	%rax, 48(%rbp)
	movl	$1, %edi
1:	movl	%edi, %eax
	addq	$56, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
/* list rdi with rsi in it: step rdx of a match that starts at rcx, and all it goes to without reading. rsp is 8 lower here */
.Lmt_add:
	movq	32(%rsp), %r8			/* r8 = top of the stack */
	movq	%rdx, (%r8)
	addq	$8, %r8
1:	cmpq	32(%rsp), %r8
	je	9f
	subq	$8, %r8
	movq	(%r8), %rdx
	movq	24(%rsp), %r9
	movq	48(%rsp), %rax
	cmpq	%rax, (%r9,%rdx,8)		/* somebody that started before is there */
	je	1b
	movq	%rax, (%r9,%rdx,8)
	leaq	(%rdx,%rdx,2), %r9
	shlq	$3, %r9
	addq	(%rbp), %r9
	movq	(%r9), %rax
	cmpq	$2, %rax
	ja	3f
	testq	%rax, %rax
	je	2f
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rdi, %rax
	movq	%rdx, (%rax)
	movq	%rcx, 8(%rax)
	incq	%rsi
	jmp	1b
2:	movq	40(%rsp), %rax			/* found: from the first start, the last end */
	cmpq	$-1, %rax
	je	21f
	cmpq	%rax, %rcx
	ja	1b
21:	movq	%rcx, 40(%rsp)
	movq	%r12, 56(%rbp)
	jmp	1b
3:	cmpq	$4, %rax
	ja	5f
	jb	4f
	movq	16(%r9), %rdx
	movq	%rdx, (%r8)
	addq	$8, %r8
4:	movq	8(%r9), %rdx
	movq	%rdx, (%r8)
	addq	$8, %r8
	jmp	1b
5:	cmpq	$6, %rax
	ja	7f
	je	6f
	cmpq	16(%rbp), %r12
	jne	1b
	jmp	8f
6:	cmpq	24(%rbp), %r12
	jne	1b
	jmp	8f
7:	movq	%rax, %r11			/* a letter before, a letter after */
	xorl	%r10d, %r10d
	cmpq	16(%rbp), %r12
	je	71f
	movzbl	-1(%r12), %eax
	call	.Lmt_word
	movl	%eax, %r10d
71:	xorl	%eax, %eax
	cmpq	24(%rbp), %r12
	je	72f
	movzbl	(%r12), %eax
	call	.Lmt_word
72:	cmpq	$9, %r11			/* 9 no letter before  10 no letter after */
	jb	74f
	ja	75f
	movl	%r10d, %eax
75:	xorl	$1, %eax
	jmp	73f
74:	xorl	%r10d, %eax
	cmpq	$7, %r11
	je	73f
	xorl	$1, %eax
73:	testl	%eax, %eax
	je	1b
8:	incq	%rdx				/* it holds: on to the next step */
	movq	%rdx, (%r8)
	addq	$8, %r8
	jmp	1b
9:	ret
.Lmt_word:				/* eax a byte: 1 when it is in a word (letters, digits, _ and anything above ASCII) */
	cmpl	$128, %eax
	jae	2f
	cmpl	$'_', %eax
	je	2f
	leal	-'0'(%rax), %r9d
	cmpl	$9, %r9d
	jbe	2f
	orl	$32, %eax
	subl	$'a', %eax
	cmpl	$25, %eax
	jbe	2f
	xorl	%eax, %eax
	ret
2:	movl	$1, %eax
	ret

/* mem_aes(key, size, block, data, n) > I: AES in counter mode over data; size 16 or 32. block is the first counter block, its
 * last 4 bytes count up. mem_ghash(out, h, data, n) > I: the sum of GCM, n a multiple of 16. Both give -1 when this
 * processor has no instructions for it: there is no slow way here, a table would tell the key by its times */
	.type	has_aes, @function
has_aes:
	pushq	%rbx
	movl	$1, %eax
	xorl	%ecx, %ecx
	cpuid
	movl	%ecx, %eax
	andl	$0x02000202, %eax		/* AES, SSSE3, PCLMULQDQ */
	cmpl	$0x02000202, %eax
	sete	%al
	popq	%rbx
	ret
	.size	has_aes, .-has_aes
	.macro	KEY1 rcon, off
	aeskeygenassist $\rcon, %xmm1, %xmm2
	pshufd	$0xff, %xmm2, %xmm2
	movdqa	%xmm1, %xmm3
	pslldq	$4, %xmm3
	pxor	%xmm3, %xmm1
	pslldq	$4, %xmm3
	pxor	%xmm3, %xmm1
	pslldq	$4, %xmm3
	pxor	%xmm3, %xmm1
	pxor	%xmm2, %xmm1
	movups	%xmm1, \off(%rsp)
	.endm
	.macro	KEY2 rcon, a, b, shuf, off
	aeskeygenassist $\rcon, \b, %xmm2
	pshufd	$\shuf, %xmm2, %xmm2
	movdqa	\a, %xmm3
	pslldq	$4, %xmm3
	pxor	%xmm3, \a
	pslldq	$4, %xmm3
	pxor	%xmm3, \a
	pslldq	$4, %xmm3
	pxor	%xmm3, \a
	pxor	%xmm2, \a
	movups	\a, \off(%rsp)
	.endm
/* 0 round keys (15)  240 arguments */
	.globl	h_mem_aes
h_mem_aes:
	subq	$296, %rsp
	leaq	c_iiiii(%rip), %rdi
	leaq	240(%rsp), %rsi
	call	rs_args
	call	has_aes
	testb	%al, %al
	je	.Lae_none
	movq	240(%rsp), %rax
	movdqu	(%rax), %xmm1
	movups	%xmm1, (%rsp)
	movl	$10, %r8d			/* rounds */
	cmpq	$32, 248(%rsp)
	je	1f
	KEY1	0x01, 16
	KEY1	0x02, 32
	KEY1	0x04, 48
	KEY1	0x08, 64
	KEY1	0x10, 80
	KEY1	0x20, 96
	KEY1	0x40, 112
	KEY1	0x80, 128
	KEY1	0x1b, 144
	KEY1	0x36, 160
	jmp	2f
1:	movl	$14, %r8d
	movdqu	16(%rax), %xmm4
	movups	%xmm4, 16(%rsp)
	KEY2	0x01, %xmm1, %xmm4, 0xff, 32
	KEY2	0x00, %xmm4, %xmm1, 0xaa, 48
	KEY2	0x02, %xmm1, %xmm4, 0xff, 64
	KEY2	0x00, %xmm4, %xmm1, 0xaa, 80
	KEY2	0x04, %xmm1, %xmm4, 0xff, 96
	KEY2	0x00, %xmm4, %xmm1, 0xaa, 112
	KEY2	0x08, %xmm1, %xmm4, 0xff, 128
	KEY2	0x00, %xmm4, %xmm1, 0xaa, 144
	KEY2	0x10, %xmm1, %xmm4, 0xff, 160
	KEY2	0x00, %xmm4, %xmm1, 0xaa, 176
	KEY2	0x20, %xmm1, %xmm4, 0xff, 192
	KEY2	0x00, %xmm4, %xmm1, 0xaa, 208
	KEY2	0x40, %xmm1, %xmm4, 0xff, 224
2:	movq	256(%rsp), %rax
	movdqu	(%rax), %xmm5			/* the counter block, whole */
	movl	12(%rax), %r9d
	bswapl	%r9d
	movq	264(%rsp), %rdi
	movq	272(%rsp), %rsi
3:	testq	%rsi, %rsi
	jle	8f
	movl	%r9d, %eax
	bswapl	%eax
	movd	%eax, %xmm6
	movdqa	%xmm5, %xmm0
	pslldq	$4, %xmm0			/* the last 4 bytes out, the number in */
	psrldq	$4, %xmm0
	pslldq	$12, %xmm6
	por	%xmm6, %xmm0
	incl	%r9d
	movups	(%rsp), %xmm7
	pxor	%xmm7, %xmm0
	movl	$1, %ecx
	leaq	16(%rsp), %rdx
4:	movups	(%rdx), %xmm7
	aesenc	%xmm7, %xmm0
	addq	$16, %rdx
	incl	%ecx
	cmpl	%r8d, %ecx
	jb	4b
	movups	(%rdx), %xmm7
	aesenclast %xmm7, %xmm0
	cmpq	$16, %rsi
	jb	5f
	movdqu	(%rdi), %xmm7
	pxor	%xmm7, %xmm0
	movdqu	%xmm0, (%rdi)
	addq	$16, %rdi
	subq	$16, %rsi
	jmp	3b
5:	movups	%xmm0, 240(%rsp)
	xorl	%ecx, %ecx
6:	movb	240(%rsp,%rcx), %al
	xorb	%al, (%rdi,%rcx)
	incq	%rcx
	cmpq	%rsi, %rcx
	jb	6b
8:	pxor	%xmm0, %xmm0			/* leave no key on the stack */
	xorl	%ecx, %ecx
9:	movups	%xmm0, (%rsp,%rcx)
	addl	$16, %ecx
	cmpl	$256, %ecx
	jb	9b
	pxor	%xmm1, %xmm1
	pxor	%xmm4, %xmm4
	xorl	%edi, %edi
	addq	$296, %rsp
	jmp	sp_int
.Lae_none:
	movq	$-1, %rdi
	addq	$296, %rsp
	jmp	sp_int

	.globl	h_mem_ghash
h_mem_ghash:
	subq	$40, %rsp
	leaq	c_iiii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	call	has_aes
	testb	%al, %al
	je	9f
	movdqu	gh_turn(%rip), %xmm10
	movq	8(%rsp), %rax
	movdqu	(%rax), %xmm1
	pshufb	%xmm10, %xmm1			/* xmm1 = h */
	pxor	%xmm0, %xmm0			/* xmm0 = the sum */
	movq	16(%rsp), %rsi
	movq	24(%rsp), %rcx
1:	subq	$16, %rcx
	js	2f
	movdqu	(%rsi), %xmm2
	addq	$16, %rsi
	pshufb	%xmm10, %xmm2
	pxor	%xmm2, %xmm0
	movdqa	%xmm0, %xmm3			/* sum * h, 256 bits in xmm6:xmm3 */
	movdqa	%xmm0, %xmm4
	movdqa	%xmm0, %xmm5
	movdqa	%xmm0, %xmm6
	pclmulqdq $0x00, %xmm1, %xmm3
	pclmulqdq $0x10, %xmm1, %xmm4
	pclmulqdq $0x01, %xmm1, %xmm5
	pclmulqdq $0x11, %xmm1, %xmm6
	pxor	%xmm5, %xmm4
	movdqa	%xmm4, %xmm5
	pslldq	$8, %xmm5
	psrldq	$8, %xmm4
	pxor	%xmm5, %xmm3
	pxor	%xmm4, %xmm6
	movdqa	%xmm3, %xmm7			/* one bit to the left: the bits are the other way round */
	movdqa	%xmm6, %xmm8
	psrld	$31, %xmm7
	psrld	$31, %xmm8
	pslld	$1, %xmm3
	pslld	$1, %xmm6
	movdqa	%xmm7, %xmm9
	psrldq	$12, %xmm9
	pslldq	$4, %xmm8
	pslldq	$4, %xmm7
	por	%xmm7, %xmm3
	por	%xmm8, %xmm6
	por	%xmm9, %xmm6
	movdqa	%xmm3, %xmm7			/* and back to 128 bits */
	movdqa	%xmm3, %xmm8
	movdqa	%xmm3, %xmm9
	pslld	$31, %xmm7
	pslld	$30, %xmm8
	pslld	$25, %xmm9
	pxor	%xmm8, %xmm7
	pxor	%xmm9, %xmm7
	movdqa	%xmm7, %xmm8
	psrldq	$4, %xmm8
	pslldq	$12, %xmm7
	pxor	%xmm7, %xmm3
	movdqa	%xmm3, %xmm2
	movdqa	%xmm3, %xmm4
	movdqa	%xmm3, %xmm5
	psrld	$1, %xmm2
	psrld	$2, %xmm4
	psrld	$7, %xmm5
	pxor	%xmm4, %xmm2
	pxor	%xmm5, %xmm2
	pxor	%xmm8, %xmm2
	pxor	%xmm2, %xmm3
	pxor	%xmm3, %xmm6
	movdqa	%xmm6, %xmm0
	jmp	1b
2:	pshufb	%xmm10, %xmm0
	movq	(%rsp), %rax
	movdqu	%xmm0, (%rax)
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_int
9:	movq	$-1, %rdi
	addq	$40, %rsp
	jmp	sp_int
gh_turn:	.byte	15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0

/* h = (h + block) * r mod 2^130-5 on two words and a bit. r8 r9 r10 = h, r11 r14 = r, 48 = r1*5/4 */
	.globl	h_mem_poly
h_mem_poly:
	pushq	%rbp
	subq	$80, %rsp			/* 0 arguments  32 last block  48 s1 */
	leaq	c_iiii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	8(%rsp), %rax
	movq	(%rax), %r11
	movq	8(%rax), %r14
	movabsq	$0x0ffffffc0fffffff, %rdx
	andq	%rdx, %r11
	movabsq	$0x0ffffffc0ffffffc, %rdx
	andq	%rdx, %r14
	movq	%r14, %rax
	shrq	$2, %rax
	addq	%r14, %rax
	movq	%rax, 48(%rsp)
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	xorl	%r10d, %r10d
	movq	16(%rsp), %rsi
1:	movq	24(%rsp), %rcx
	testq	%rcx, %rcx
	jle	.Lpo_end
	movl	$1, %ebp			/* the bit above the block */
	cmpq	$16, %rcx
	jae	3f
	movq	$0, 32(%rsp)
	movq	$0, 40(%rsp)
	xorl	%ebx, %ebx
2:	movb	(%rsi,%rbx), %al
	movb	%al, 32(%rsp,%rbx)
	incq	%rbx
	cmpq	%rcx, %rbx
	jb	2b
	movb	$1, 32(%rsp,%rbx)
	leaq	32(%rsp), %rsi
	xorl	%ebp, %ebp
3:	addq	(%rsi), %r8
	adcq	8(%rsi), %r9
	adcq	%rbp, %r10
	movq	%r8, %rax			/* d0 = h0*r0 + h1*s1 */
	mulq	%r11
	movq	%rax, %rdi
	movq	%rdx, %rbx
	movq	%r9, %rax
	mulq	48(%rsp)
	addq	%rax, %rdi
	adcq	%rdx, %rbx
	movq	%r8, %rax			/* d1 = h0*r1 + h1*r0 + h2*s1 + high of d0 */
	mulq	%r14
	addq	%rax, %rbx
	adcq	$0, %rdx
	movq	%rdx, %rcx
	movq	%r9, %rax
	mulq	%r11
	addq	%rax, %rbx
	adcq	%rdx, %rcx
	movq	%r10, %rax
	imulq	48(%rsp), %rax
	addq	%rax, %rbx
	adcq	$0, %rcx
	imulq	%r11, %r10			/* h2*r0 + high of d1 */
	addq	%rcx, %r10
	movq	%rdi, %r8
	movq	%rbx, %r9
	movq	%r10, %rax			/* what is above 2^130 comes back times 5 */
	andq	$-4, %rax
	movq	%r10, %rcx
	shrq	$2, %rcx
	addq	%rcx, %rax
	andl	$3, %r10d
	addq	%rax, %r8
	adcq	$0, %r9
	adcq	$0, %r10
	addq	$16, %rsi
	subq	$16, 24(%rsp)
	jmp	1b
.Lpo_end:
	movq	%r8, %rax			/* h + 5 passes 2^130? then that is the answer */
	movq	%r9, %rdx
	movq	%r10, %rcx
	addq	$5, %rax
	adcq	$0, %rdx
	adcq	$0, %rcx
	shrq	$2, %rcx
	negq	%rcx
	xorq	%r8, %rax
	xorq	%r9, %rdx
	andq	%rcx, %rax
	andq	%rcx, %rdx
	xorq	%rax, %r8
	xorq	%rdx, %r9
	movq	8(%rsp), %rax
	addq	16(%rax), %r8
	adcq	24(%rax), %r9
	movq	(%rsp), %rax
	movq	%r8, (%rax)
	movq	%r9, 8(%rax)
	pxor	%xmm0, %xmm0
	movups	%xmm0, 32(%rsp)
	xorl	%edi, %edi
	addq	$80, %rsp
	popq	%rbp
	jmp	sp_int

	.globl	h_mem_sha
h_mem_sha:
	subq	$40, %rsp
	leaq	c_iiii(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	8(%rsp), %rdi
	movq	16(%rsp), %rsi
	movq	24(%rsp), %rdx
	movq	(%rsp), %rax
	cmpq	$256, %rax
	je	1f
	cmpq	$1, %rax
	je	2f
	cmpq	$512, %rax
	je	4f
	call	md5_go
	jmp	3f
4:	call	sha512_go
	jmp	3f
1:	call	sha256_go
	jmp	3f
2:	call	sha1_go
3:	movq	24(%rsp), %rdi
	addq	$40, %rsp
	jmp	sp_int

/* edi=kind rsi=state rdx=data: one block */
	.type	one_block, @function
one_block:
	movl	%edi, %eax
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	movl	$1, %edx
	cmpl	$256, %eax
	je	sha256_go
	cmpl	$1, %eax
	je	sha1_go
	jmp	md5_go
	.size	one_block, .-one_block

	.globl	h_mem_xor
h_mem_xor:
	subq	$24, %rsp
	leaq	c_iiii+1(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rax
	movq	8(%rsp), %rdx
	movq	16(%rsp), %rdi
	xorl	%ecx, %ecx
1:	cmpq	%rdi, %rcx
	jge	2f
	movb	(%rdx,%rcx), %bl
	xorb	%bl, (%rax,%rcx)
	incq	%rcx
	jmp	1b
2:	addq	$24, %rsp
	jmp	sp_int

/* 0 block  64 state  96 arguments  136 half  144 bytes of a digest */
	.globl	h_mem_stretch
h_mem_stretch:
	subq	$152, %rsp
	leaq	c_iiiii(%rip), %rdi
	leaq	96(%rsp), %rsi
	call	rs_args
	movl	$32, %eax
	movl	$20, %ecx
	cmpq	$1, 96(%rsp)
	cmove	%ecx, %eax
	movl	$16, %ecx
	cmpq	$5, 96(%rsp)
	cmove	%ecx, %eax
	movq	%rax, 144(%rsp)
1:	cmpq	$0, 128(%rsp)
	jle	9f
	movq	$0, 136(%rsp)
2:	pxor	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movups	%xmm0, 16(%rsp)
	movups	%xmm0, 32(%rsp)
	movups	%xmm0, 48(%rsp)
	movq	112(%rsp), %rsi
	movq	144(%rsp), %rcx
3:	movb	-1(%rsi,%rcx), %al
	movb	%al, -1(%rsp,%rcx)
	decq	%rcx
	jnz	3b
	movq	144(%rsp), %rcx
	movb	$0x80, (%rsp,%rcx)
	leal	512(,%rcx,8), %eax
	cmpq	$5, 96(%rsp)
	je	4f
	bswapl	%eax
	movl	%eax, 60(%rsp)
	jmp	5f
4:	movl	%eax, 56(%rsp)
5:	movq	136(%rsp), %rax
	shlq	$5, %rax
	addq	104(%rsp), %rax
	movdqu	(%rax), %xmm0
	movdqu	16(%rax), %xmm1
	movups	%xmm0, 64(%rsp)
	movups	%xmm1, 80(%rsp)
	movl	96(%rsp), %edi
	leaq	64(%rsp), %rsi
	movq	%rsp, %rdx
	call	one_block
	movq	112(%rsp), %rsi
	xorl	%ecx, %ecx
6:	movl	64(%rsp,%rcx), %eax
	cmpq	$5, 96(%rsp)
	je	7f
	bswapl	%eax
7:	movl	%eax, (%rsi,%rcx)
	addq	$4, %rcx
	cmpq	144(%rsp), %rcx
	jb	6b
	incq	136(%rsp)
	cmpq	$2, 136(%rsp)
	jb	2b
	movq	120(%rsp), %rdi
	xorl	%ecx, %ecx
8:	movl	(%rsi,%rcx), %eax
	xorl	%eax, (%rdi,%rcx)
	addq	$4, %rcx
	cmpq	144(%rsp), %rcx
	jb	8b
	decq	128(%rsp)
	jmp	1b
9:	pxor	%xmm0, %xmm0			/* leave no secret on the stack */
	movups	%xmm0, (%rsp)
	movups	%xmm0, 16(%rsp)
	movups	%xmm0, 64(%rsp)
	movups	%xmm0, 80(%rsp)
	xorl	%edi, %edi
	addq	$152, %rsp
	jmp	sp_int

	.section	.rodata
	.globl	n_mem_xor, n_mem_stretch
n_mem_xor: .string "mem_xor"
n_mem_stretch: .string "mem_stretch"
c_iiiii: .string "iiiii"
c_i6:	.string	"iiiiii"
c_bad:	.string	"big_mont: 1 to 64 words"
	.globl	n_big_mont, n_big_ninv, n_big_add, n_big_sub, n_big_swap, n_big_less, n_mem_same, n_mem_rev, n_mem_unb64, n_mem_chacha, n_mem_poly
n_big_mont: .string "big_mont"
n_big_ninv: .string "big_ninv"
n_big_add: .string "big_add"
n_big_sub: .string "big_sub"
n_big_swap: .string "big_swap"
	.globl	n_big_prog
n_big_prog: .string "big_prog"
n_big_less: .string "big_less"
n_mem_same: .string "mem_same"
n_mem_rev: .string "mem_rev"
n_mem_unb64: .string "mem_unb64"
n_mem_chacha: .string "mem_chacha"
n_mem_poly: .string "mem_poly"
c_iiii:	.string	"iiii"
	.globl	n_mem_rows
n_mem_rows: .string "mem_rows"
	.globl	n_mem_aes, n_mem_ghash
n_mem_aes: .string "mem_aes"
n_mem_ghash: .string "mem_ghash"
	.globl	n_mem_match
n_mem_match: .string "mem_match"
	.globl	n_mem_sha
n_mem_sha: .string "mem_sha"
	.balign	4
k_sha256:
	.long	0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5
	.long	0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174
	.long	0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da
	.long	0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967
	.long	0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85
	.long	0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070
	.long	0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3
	.long	0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
k_md5:
	.long	0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee, 0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501
	.long	0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be, 0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821
	.long	0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa, 0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8
	.long	0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed, 0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a
	.long	0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c, 0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70
	.long	0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05, 0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665
	.long	0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039, 0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1
	.long	0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1, 0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391
s_md5:	.byte	7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21
	.balign	8
k_sha512:
	.quad	0x428a2f98d728ae22, 0x7137449123ef65cd, 0xb5c0fbcfec4d3b2f, 0xe9b5dba58189dbbc
	.quad	0x3956c25bf348b538, 0x59f111f1b605d019, 0x923f82a4af194f9b, 0xab1c5ed5da6d8118
	.quad	0xd807aa98a3030242, 0x12835b0145706fbe, 0x243185be4ee4b28c, 0x550c7dc3d5ffb4e2
	.quad	0x72be5d74f27b896f, 0x80deb1fe3b1696b1, 0x9bdc06a725c71235, 0xc19bf174cf692694
	.quad	0xe49b69c19ef14ad2, 0xefbe4786384f25e3, 0x0fc19dc68b8cd5b5, 0x240ca1cc77ac9c65
	.quad	0x2de92c6f592b0275, 0x4a7484aa6ea6e483, 0x5cb0a9dcbd41fbd4, 0x76f988da831153b5
	.quad	0x983e5152ee66dfab, 0xa831c66d2db43210, 0xb00327c898fb213f, 0xbf597fc7beef0ee4
	.quad	0xc6e00bf33da88fc2, 0xd5a79147930aa725, 0x06ca6351e003826f, 0x142929670a0e6e70
	.quad	0x27b70a8546d22ffc, 0x2e1b21385c26c926, 0x4d2c6dfc5ac42aed, 0x53380d139d95b3df
	.quad	0x650a73548baf63de, 0x766a0abb3c77b2a8, 0x81c2c92e47edaee6, 0x92722c851482353b
	.quad	0xa2bfe8a14cf10364, 0xa81a664bbc423001, 0xc24b8b70d0f89791, 0xc76c51a30654be30
	.quad	0xd192e819d6ef5218, 0xd69906245565a910, 0xf40e35855771202a, 0x106aa07032bbd1b8
	.quad	0x19a4c116b8d2d0c8, 0x1e376c085141ab53, 0x2748774cdf8eeb99, 0x34b0bcb5e19b48a8
	.quad	0x391c0cb3c5c95a63, 0x4ed8aa4ae3418acb, 0x5b9cca4f7763e373, 0x682e6ff3d6b2b8a3
	.quad	0x748f82ee5defb2fc, 0x78a5636f43172f60, 0x84c87814a1f0ab72, 0x8cc702081a6439ec
	.quad	0x90befffa23631e28, 0xa4506cebde82bde9, 0xbef9a3f7b2c67915, 0xc67178f2e372532b
	.quad	0xca273eceea26619c, 0xd186b8c721c0c207, 0xeada7dd6cde0eb1e, 0xf57d4f7fee6ed178
	.quad	0x06f067aa72176fba, 0x0a637dc5a2c898a6, 0x113f9804bef90dae, 0x1b710b35131c471b
	.quad	0x28db77f523047d84, 0x32caab7b40c72493, 0x3c9ebe0a15c9bebc, 0x431d67c49c100d4c
	.quad	0x4cc5d4becb3e42b6, 0x597f299cfc657e2a, 0x5fcb6fab3ad6faec, 0x6c44198c4a475817
