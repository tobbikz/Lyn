/* crypt.S — the block step of SHA-256, SHA-1 and MD5. std/hash.lyn does the rest.
 *   mem_sha(kind, state, data, blocks) > I    kind 256, 1 or 5; state 8, 5 or 4 words of 32 bits
 *   mem_xor(to, from, n) > I
 *   mem_stretch(kind, states, u, out, rounds) > I   the long part of PBKDF2, see std/hash.lyn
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
	call	md5_go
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
c_iiii:	.string	"iiii"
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
