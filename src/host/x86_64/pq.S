/* Keys and signatures that a quantum computer would not break: the slow steps of std/pqc.lyn.
 *   mem_sponge(job) > I     SHA-3 and SHAKE. job: 0 rate in bytes  8 last bits (6, 31)  16 what  24 bytes  32 to  40 bytes
 *   mem_ring(job) > I       polynomials of 256 numbers (4 bytes each) modulo q, and how ML-KEM and ML-DSA write them
 *   mem_slh(job) > I        the hashes of SLH-DSA with SHA-256
 * How long it takes says nothing about what is secret: no table is read and no jump is taken because of a secret number,
 * and nothing is divided. What is thrown away while choosing numbers at random is not secret.
 */
	.section .note.GNU-stack,"",@progbits
	.text

/* ---- Keccak ---------------------------------------------------------------------------------------------------------- */

/* rdi state (25 numbers of 8 bytes) */
	.type	keccak, @function
keccak:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$216, %rsp			/* 0 the next state  200 round */
	movq	$0, 200(%rsp)
1:	/* the parity of each column, turned and put into the others */
	.irp	c, 0, 1, 2, 3, 4
	movq	\c*8(%rdi), %rax
	xorq	\c*8+40(%rdi), %rax
	xorq	\c*8+80(%rdi), %rax
	xorq	\c*8+120(%rdi), %rax
	xorq	\c*8+160(%rdi), %rax
	movq	%rax, \c*8(%rsp)
	.endr
	movq	(%rsp), %r8
	movq	8(%rsp), %r9
	movq	16(%rsp), %r10
	movq	24(%rsp), %r11
	movq	32(%rsp), %r12
	movq	%r9, %rax
	rolq	$1, %rax
	xorq	%r12, %rax			/* for column 0 */
	movq	%r10, %rbx
	rolq	$1, %rbx
	xorq	%r8, %rbx
	movq	%r11, %rcx
	rolq	$1, %rcx
	xorq	%r9, %rcx
	movq	%r12, %rdx
	rolq	$1, %rdx
	xorq	%r10, %rdx
	movq	%r8, %rbp
	rolq	$1, %rbp
	xorq	%r11, %rbp
	/* each goes to its new place, turned by its own number of bits */
	.macro	MOVE from, d, by, to
	movq	\from*8(%rdi), %r8
	xorq	\d, %r8
	.if	\by
	rolq	$\by, %r8
	.endif
	movq	%r8, \to*8(%rsp)
	.endm
	MOVE	0, %rax, 0, 0
	MOVE	1, %rbx, 1, 10
	MOVE	2, %rcx, 62, 20
	MOVE	3, %rdx, 28, 5
	MOVE	4, %rbp, 27, 15
	MOVE	5, %rax, 36, 16
	MOVE	6, %rbx, 44, 1
	MOVE	7, %rcx, 6, 11
	MOVE	8, %rdx, 55, 21
	MOVE	9, %rbp, 20, 6
	MOVE	10, %rax, 3, 7
	MOVE	11, %rbx, 10, 17
	MOVE	12, %rcx, 43, 2
	MOVE	13, %rdx, 25, 12
	MOVE	14, %rbp, 39, 22
	MOVE	15, %rax, 41, 23
	MOVE	16, %rbx, 45, 8
	MOVE	17, %rcx, 15, 18
	MOVE	18, %rdx, 21, 3
	MOVE	19, %rbp, 8, 13
	MOVE	20, %rax, 18, 14
	MOVE	21, %rbx, 2, 24
	MOVE	22, %rcx, 61, 9
	MOVE	23, %rdx, 56, 19
	MOVE	24, %rbp, 14, 4
	.irp	y, 0, 40, 80, 120, 160
	movq	\y(%rsp), %rax
	movq	\y+8(%rsp), %rbx
	movq	\y+16(%rsp), %rcx
	movq	\y+24(%rsp), %rdx
	movq	\y+32(%rsp), %rbp
	movq	%rbx, %r8
	notq	%r8
	andq	%rcx, %r8
	xorq	%rax, %r8
	movq	%r8, \y(%rdi)
	movq	%rcx, %r8
	notq	%r8
	andq	%rdx, %r8
	xorq	%rbx, %r8
	movq	%r8, \y+8(%rdi)
	movq	%rdx, %r8
	notq	%r8
	andq	%rbp, %r8
	xorq	%rcx, %r8
	movq	%r8, \y+16(%rdi)
	movq	%rbp, %r8
	notq	%r8
	andq	%rax, %r8
	xorq	%rdx, %r8
	movq	%r8, \y+24(%rdi)
	notq	%rax
	andq	%rbx, %rax
	xorq	%rbp, %rax
	movq	%rax, \y+32(%rdi)
	.endr
	movq	200(%rsp), %rax
	leaq	pq_rc(%rip), %rcx
	movq	(%rcx,%rax,8), %rcx
	xorq	%rcx, (%rdi)
	incq	%rax
	movq	%rax, 200(%rsp)
	cmpq	$24, %rax
	jb	1b
	pxor	%xmm0, %xmm0			/* nothing of it stays behind */
	movups	%xmm0, (%rsp)
	addq	$216, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* rbx job, r12 what is left of the input, r13 how much, r14 rate. 0 state  200 one block */
	.globl	h_mem_sponge
h_mem_sponge:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$424, %rsp
	leaq	pq_i(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx
	movq	%rsp, %rdi
	xorl	%eax, %eax
	movl	$50, %ecx
	rep stosq
	movq	(%rbx), %r14
	movq	16(%rbx), %r12
	movq	24(%rbx), %r13
1:	cmpq	%r14, %r13
	jb	2f
	movq	%r12, %rsi
	call	8f
	addq	%r14, %r12
	subq	%r14, %r13
	jmp	1b
2:	leaq	200(%rsp), %rdi
	movq	%r12, %rsi
	movq	%r13, %rcx
	rep movsb
	movb	8(%rbx), %al
	movb	%al, (%rdi)
	orb	$0x80, 199(%rsp,%r14)
	leaq	200(%rsp), %rsi
	call	8f
	movq	32(%rbx), %r12
	movq	40(%rbx), %r13
3:	movq	%r14, %rcx
	cmpq	%rcx, %r13
	jae	4f
	movq	%r13, %rcx
4:	subq	%rcx, %r13
	movq	%rsp, %rsi
	movq	%r12, %rdi
	rep movsb
	movq	%rdi, %r12
	testq	%r13, %r13
	je	5f
	movq	%rsp, %rdi
	call	keccak
	jmp	3b
5:	movq	%rsp, %rdi
	xorl	%eax, %eax
	movl	$50, %ecx
	rep stosq
	xorl	%edi, %edi
	addq	$424, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	jmp	sp_int
8:	/* one block at rsi. The state is 8 further */
	xorl	%ecx, %ecx
9:	movq	(%rsi,%rcx), %rax
	xorq	%rax, 8(%rsp,%rcx)
	addq	$8, %rcx
	cmpq	%r14, %rcx
	jb	9b
	leaq	8(%rsp), %rdi
	jmp	keccak

/* ---- polynomials ------------------------------------------------------------------------------------------------------------
 * job (72): 0 what to do  8 q  16 a  24 b  32 out  40 roots  48 how many of them  56 bits, or a limit  64 other
 *   0 to the other side, in place (a); 48 is 128 or 256     1 back, 64 the last factor
 *   2 out = out + a*b, number by number                      3 the same for ML-KEM, two by two; 40 the roots of the pairs
 *   4 out = a + b        5 out = a - b
 *   6 choose numbers below q out of 56 bytes at a, 12 bits each: out has 64 already; gives how many there are then
 *   7 the same with 23 bits out of 3 bytes                   8 numbers from -2 to 2 out of 128 bytes at a (ML-KEM)
 *   9 the same out of 56 bytes, half a byte each (ML-DSA), as 6
 *   10 write a in 56 bits each at out                        11 read them
 *   12 a to 56 bits, rounded     13 back                      14 out = 64 - a mod q
 *   15 a in two: out high, b low, with 13 bits below          16 the same for steps of 2*(q-1)/32
 *   17 gives 1 when some number of a is 56 or more away from 0
 *   18 out: 1 where the high part of a is not that of b; gives how many    19 the high part of a with hints b, to out
 *   20 a times 2^56 mod q, in place                           21 out = a when 64 is 1, b when it is 0: 56 bytes
 * r12 q  r13 2^64/q  r8 a  r9 b  r10 out  r11 which number */
	.macro	MODQ				/* rax below 2^64 > rax mod q. rcx rdx are lost */
	movq	%rax, %rcx
	mulq	%r13
	imulq	%r12, %rdx
	subq	%rdx, %rcx
	movq	%rcx, %rax
	subq	%r12, %rax
	cmovcq	%rcx, %rax
	.endm
	.macro	LESSQ				/* rax below 2q */
	movq	%rax, %rcx
	subq	%r12, %rax
	cmovcq	%rcx, %rax
	.endm
	.globl	h_mem_ring
h_mem_ring:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	leaq	pq_i(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx
	movq	8(%rbx), %r12
	xorl	%edx, %edx
	movq	$-1, %rax
	divq	%r12				/* q is no secret; it is odd, so this is 2^64/q */
	movq	%rax, %r13
	movq	16(%rbx), %r8
	movq	24(%rbx), %r9
	movq	32(%rbx), %r10
	xorl	%r11d, %r11d
	xorl	%edi, %edi
	movq	(%rbx), %rax
	cmpq	$21, %rax
	ja	.Lri_done
	leaq	.Lri_tab(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Lri_tab:
	.irp	k, 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21
	.long	.Lri_\k-.Lri_tab
	.endr
	.text
.Lri_done:
	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	jmp	sp_int

.Lri_0:	/* rsi root  rbp distance  r14 start  r15 end of this part  8 the last distance: 2 with 128 roots, 1 with 256 */
	xorl	%edx, %edx
	movl	$256, %eax
	divl	48(%rbx)
	movq	%rax, 8(%rsp)
	movq	40(%rbx), %rsi
	movl	$128, %ebp
1:	xorl	%r14d, %r14d
2:	addq	$4, %rsi
	movl	(%rsi), %edi
	leaq	(%r14,%rbp), %r15
3:	leaq	(%r14,%rbp), %r9
	movl	(%r8,%r9,4), %eax
	imulq	%rdi, %rax
	MODQ
	movl	(%r8,%r14,4), %r11d
	movq	%r11, %r10
	subq	%rax, %r11
	leaq	(%r11,%r12), %rcx
	cmovcq	%rcx, %r11
	movl	%r11d, (%r8,%r9,4)
	addq	%r10, %rax
	LESSQ
	movl	%eax, (%r8,%r14,4)
	incq	%r14
	cmpq	%r15, %r14
	jb	3b
	addq	%rbp, %r14
	cmpq	$256, %r14
	jb	2b
	shrq	$1, %rbp
	cmpq	8(%rsp), %rbp
	jae	1b
	xorl	%edi, %edi
	jmp	.Lri_done

.Lri_1:	movq	48(%rbx), %rax
	movq	40(%rbx), %rsi
	leaq	(%rsi,%rax,4), %rsi
	cmpq	$256, %rax
	movl	$1, %ebp
	je	1f
	movl	$2, %ebp
1:	xorl	%r14d, %r14d
2:	subq	$4, %rsi
	movl	(%rsi), %edi
	leaq	(%r14,%rbp), %r15
3:	leaq	(%r14,%rbp), %r9
	movl	(%r8,%r14,4), %r10d
	movl	(%r8,%r9,4), %r11d
	leaq	(%r10,%r11), %rax
	LESSQ
	movl	%eax, (%r8,%r14,4)
	leaq	(%r11,%r12), %rax
	subq	%r10, %rax
	imulq	%rdi, %rax
	MODQ
	movl	%eax, (%r8,%r9,4)
	incq	%r14
	cmpq	%r15, %r14
	jb	3b
	addq	%rbp, %r14
	cmpq	$256, %r14
	jb	2b
	addq	%rbp, %rbp
	cmpq	$256, %rbp
	jb	1b
	movq	64(%rbx), %rdi
	xorl	%r14d, %r14d
4:	movl	(%r8,%r14,4), %eax
	imulq	%rdi, %rax
	MODQ
	movl	%eax, (%r8,%r14,4)
	incq	%r14
	cmpq	$256, %r14
	jb	4b
	xorl	%edi, %edi
	jmp	.Lri_done

.Lri_2:	movl	(%r8,%r11,4), %eax
	movl	(%r9,%r11,4), %ecx
	imulq	%rcx, %rax
	movl	(%r10,%r11,4), %ecx
	addq	%rcx, %rax
	MODQ
	movl	%eax, (%r10,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	.Lri_2
	jmp	.Lri_done

.Lri_3:	movq	40(%rbx), %rsi
1:	movl	4(%r8,%r11,4), %eax		/* a1*b1*root + a0*b0 */
	movl	4(%r9,%r11,4), %ecx
	imulq	%rcx, %rax
	MODQ
	movl	(%rsi), %ecx
	addq	$4, %rsi
	imulq	%rcx, %rax
	movl	(%r8,%r11,4), %ecx
	movl	(%r9,%r11,4), %edx
	imulq	%rdx, %rcx
	addq	%rcx, %rax
	movl	(%r10,%r11,4), %ecx
	addq	%rcx, %rax
	MODQ
	movl	%eax, %r14d
	movl	(%r8,%r11,4), %eax		/* a0*b1 + a1*b0 */
	movl	4(%r9,%r11,4), %ecx
	imulq	%rcx, %rax
	movl	4(%r8,%r11,4), %ecx
	movl	(%r9,%r11,4), %edx
	imulq	%rdx, %rcx
	addq	%rcx, %rax
	movl	4(%r10,%r11,4), %ecx
	addq	%rcx, %rax
	MODQ
	movl	%r14d, (%r10,%r11,4)
	movl	%eax, 4(%r10,%r11,4)
	addq	$2, %r11
	cmpq	$256, %r11
	jb	1b
	jmp	.Lri_done

.Lri_4:	movl	(%r8,%r11,4), %eax
	movl	(%r9,%r11,4), %ecx
	addq	%rcx, %rax
	LESSQ
	movl	%eax, (%r10,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	.Lri_4
	jmp	.Lri_done
.Lri_5:	movl	(%r8,%r11,4), %eax
	movl	(%r9,%r11,4), %ecx
	addq	%r12, %rax
	subq	%rcx, %rax
	LESSQ
	movl	%eax, (%r10,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	.Lri_5
	jmp	.Lri_done

.Lri_6:	movq	64(%rbx), %rdi			/* 3 bytes are two numbers */
	xorl	%r11d, %r11d
1:	cmpq	$256, %rdi
	jae	.Lri_done
	leaq	3(%r11), %rax
	cmpq	56(%rbx), %rax
	ja	.Lri_done
	movzbl	(%r8,%r11), %eax
	movzbl	1(%r8,%r11), %ecx
	movzbl	2(%r8,%r11), %edx
	addq	$3, %r11
	movl	%ecx, %esi
	andl	$15, %esi
	shll	$8, %esi
	orl	%esi, %eax
	shrl	$4, %ecx
	shll	$4, %edx
	orl	%ecx, %edx
	cmpq	%r12, %rax
	jae	2f
	movl	%eax, (%r10,%rdi,4)
	incq	%rdi
2:	cmpq	%r12, %rdx
	jae	1b
	cmpq	$256, %rdi
	jae	.Lri_done
	movl	%edx, (%r10,%rdi,4)
	incq	%rdi
	jmp	1b
.Lri_7:	movq	64(%rbx), %rdi
1:	cmpq	$256, %rdi
	jae	.Lri_done
	leaq	3(%r11), %rax
	cmpq	56(%rbx), %rax
	ja	.Lri_done
	movzwl	(%r8,%r11), %eax
	movzbl	2(%r8,%r11), %ecx
	addq	$3, %r11
	andl	$127, %ecx
	shll	$16, %ecx
	orl	%ecx, %eax
	cmpq	%r12, %rax
	jae	1b
	movl	%eax, (%r10,%rdi,4)
	incq	%rdi
	jmp	1b

.Lri_8:	/* 4 bits: the first two less the last two */
	movq	%r11, %rax
	shrq	$1, %rax
	movzbl	(%r8,%rax), %eax
	movl	%r11d, %ecx
	andl	$1, %ecx
	shll	$2, %ecx
	shrl	%cl, %eax
	movl	%eax, %ecx
	andl	$5, %eax
	shrl	$1, %ecx
	andl	$5, %ecx			/* bits 0 2 of each: a0 a2, a1 a3 */
	addl	%ecx, %eax			/* two sums of two bits: at 0 and at 2 */
	movl	%eax, %ecx
	andl	$3, %eax
	shrl	$2, %ecx
	addq	%r12, %rax
	subq	%rcx, %rax
	LESSQ
	movl	%eax, (%r10,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	.Lri_8
	jmp	.Lri_done
.Lri_9:	/* half a byte below 15: 2 - (it mod 5). Which ones are thrown away is seen; the others not */
	movq	64(%rbx), %rdi
	movq	56(%rbx), %r14
	addq	%r14, %r14
1:	cmpq	$256, %rdi
	jae	.Lri_done
	cmpq	%r14, %r11
	jae	.Lri_done
	movq	%r11, %rax
	shrq	$1, %rax
	movzbl	(%r8,%rax), %eax
	movl	%r11d, %ecx
	andl	$1, %ecx
	shll	$2, %ecx
	shrl	%cl, %eax
	andl	$15, %eax
	incq	%r11
	cmpl	$15, %eax
	je	1b
	imull	$205, %eax, %ecx
	shrl	$10, %ecx
	imull	$5, %ecx, %ecx
	subl	%ecx, %eax
	leaq	2(%r12), %rcx
	subq	%rax, %rcx
	movq	%rcx, %rax
	LESSQ
	movl	%eax, (%r10,%rdi,4)
	incq	%rdi
	jmp	1b

.Lri_10: /* rsi bits waiting, rbp how many */
	xorl	%esi, %esi
	xorl	%ebp, %ebp
1:	movl	(%r8,%r11,4), %eax
	movl	%ebp, %ecx
	shlq	%cl, %rax
	orq	%rax, %rsi
	addl	56(%rbx), %ebp
2:	cmpl	$8, %ebp
	jb	3f
	movb	%sil, (%r10)
	incq	%r10
	shrq	$8, %rsi
	subl	$8, %ebp
	jmp	2b
3:	incq	%r11
	cmpq	$256, %r11
	jb	1b
	jmp	.Lri_done
.Lri_11:
	xorl	%esi, %esi
	xorl	%ebp, %ebp
	movl	56(%rbx), %ecx
	movl	$1, %r14d
	shlq	%cl, %r14
	decq	%r14
1:	cmpl	56(%rbx), %ebp
	jae	2f
	movzbl	(%r8), %eax
	incq	%r8
	movl	%ebp, %ecx
	shlq	%cl, %rax
	orq	%rax, %rsi
	addl	$8, %ebp
	jmp	1b
2:	movq	%rsi, %rax
	andq	%r14, %rax
	movl	%eax, (%r10,%r11,4)
	movl	56(%rbx), %ecx
	shrq	%cl, %rsi
	subl	%ecx, %ebp
	incq	%r11
	cmpq	$256, %r11
	jb	1b
	jmp	.Lri_done

.Lri_12: /* (a * 2^d + q/2) / q, and its lowest d bits: the quotient by a product */
	movl	56(%rbx), %ecx
	movl	$1, %r14d
	shlq	%cl, %r14
	decq	%r14
1:	movl	(%r8,%r11,4), %eax
	movl	56(%rbx), %ecx
	shlq	%cl, %rax
	movq	%r12, %rcx
	shrq	$1, %rcx
	addq	%rcx, %rax
	movq	%rax, %rcx
	mulq	%r13				/* rdx: the quotient, or one less */
	movq	%rdx, %rax
	imulq	%r12, %rax
	subq	%rax, %rcx
	cmpq	%r12, %rcx
	sbbq	$-1, %rdx
	andq	%r14, %rdx
	movl	%edx, (%r10,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	1b
	jmp	.Lri_done
.Lri_13:
	movl	56(%rbx), %ecx
	movl	$1, %r14d
	shlq	%cl, %r14
	shrq	$1, %r14
1:	movl	(%r8,%r11,4), %eax
	imulq	%r12, %rax
	addq	%r14, %rax
	shrq	%cl, %rax
	movl	%eax, (%r10,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	1b
	jmp	.Lri_done
.Lri_14:
	movq	64(%rbx), %rax
	addq	%r12, %rax
	movl	(%r8,%r11,4), %ecx
	subq	%rcx, %rax
	MODQ
	movl	%eax, (%r10,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	.Lri_14
	jmp	.Lri_done
.Lri_15:
	movl	(%r8,%r11,4), %eax
	leal	4095(%rax), %ecx
	shrl	$13, %ecx
	movl	%ecx, (%r10,%r11,4)
	shll	$13, %ecx
	addq	%r12, %rax
	subq	%rcx, %rax
	LESSQ
	movl	%eax, (%r9,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	.Lri_15
	jmp	.Lri_done
	.macro	HIGH				/* eax a number below q > ecx its high part, 0 to 15. edx is lost */
	leal	127(%rax), %ecx
	shrl	$7, %ecx
	imull	$1025, %ecx, %ecx
	addl	$2097152, %ecx
	shrl	$22, %ecx
	andl	$15, %ecx
	.endm
.Lri_16:
	movl	(%r8,%r11,4), %eax
	HIGH
	movl	%ecx, (%r10,%r11,4)
	imull	$523776, %ecx, %ecx
	addq	%r12, %rax
	subq	%rcx, %rax
	LESSQ
	movl	%eax, (%r9,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	.Lri_16
	jmp	.Lri_done
.Lri_17:
	xorl	%edi, %edi
1:	movl	(%r8,%r11,4), %eax
	movl	%r12d, %ecx
	subl	%eax, %ecx
	cmpl	%ecx, %eax
	cmoval	%ecx, %eax
	cmpl	56(%rbx), %eax
	setae	%cl
	orb	%cl, %dil
	incq	%r11
	cmpq	$256, %r11
	jb	1b
	jmp	.Lri_done
.Lri_18:
	xorl	%edi, %edi
1:	movl	(%r8,%r11,4), %eax
	HIGH
	movl	%ecx, %esi
	movl	(%r9,%r11,4), %eax
	HIGH
	xorl	%eax, %eax
	cmpl	%esi, %ecx
	setne	%al
	movl	%eax, (%r10,%r11,4)
	addl	%eax, %edi
	incq	%r11
	cmpq	$256, %r11
	jb	1b
	jmp	.Lri_done
.Lri_19:
	movl	(%r8,%r11,4), %eax
	HIGH
	cmpl	$0, (%r9,%r11,4)
	je	3f
	movl	%ecx, %esi
	imull	$523776, %ecx, %ecx
	addq	%r12, %rax
	subq	%rcx, %rax
	LESSQ					/* the low part: above 0 when it is 1 to (q-1)/2 */
	leal	1(%rsi), %ecx
	movl	%r12d, %edx
	shrl	$1, %edx
	testl	%eax, %eax
	je	2f
	cmpl	%edx, %eax
	jbe	21f
2:	leal	-1(%rsi), %ecx
21:	andl	$15, %ecx
3:	movl	%ecx, (%r10,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	.Lri_19
	jmp	.Lri_done
.Lri_20:
	movl	(%r8,%r11,4), %eax
	movl	56(%rbx), %ecx
	shlq	%cl, %rax
	MODQ
	movl	%eax, (%r8,%r11,4)
	incq	%r11
	cmpq	$256, %r11
	jb	.Lri_20
	jmp	.Lri_done
.Lri_21:
	movq	64(%rbx), %rsi
	negq	%rsi
1:	cmpq	56(%rbx), %r11
	jae	.Lri_done
	movb	(%r8,%r11), %al
	movb	(%r9,%r11), %cl
	xorb	%cl, %al
	andb	%sil, %al
	xorb	%cl, %al
	movb	%al, (%r10,%r11)
	incq	%r11
	jmp	1b


/* ---- SLH-DSA -----------------------------------------------------------------------------------------------------------------
 * job (96): 0 what to do  8 SHA-256 after the seed that all know, as 8 numbers  16 the address: 22 bytes, they change
 *   24 what  32 bytes  40 to (16 bytes)  48 the secret seed  56 which leaf  64 the way up from it, 16 bytes for each level
 *   72 levels  80 where to start  88 how many steps
 *   0 the hash of what is at 24     1 88 hashes one after another, from step 80 on
 *   2 the root of a tree of one-time keys, 72 levels, and the way up from leaf 56    3 the same for a tree of FORS, whose first leaf is 80
 * Address: 0 layer  1 tree (8)  9 type  10 pair of keys (4)  14 chain, or height (4)  18 step, or place (4)
 * rbx job  rbp address  r12 leaf or place  r13 nodes  r14 height  r15 how many.  0 state of a hash  64 one block or more  800 keys */
	.set	F, 1400
	.type	slh_th, @function
slh_th:					/* rdi 16 bytes to, rsi what, rdx bytes. The frame of h_mem_slh is 8 further */
	pushq	%rdi
	pushq	%rdx
	pushq	%rcx				/* 32 further */
	movq	(%rbp), %rax
	movq	%rax, 64+32(%rsp)
	movq	8(%rbp), %rax
	movq	%rax, 72+32(%rsp)
	movq	14(%rbp), %rax
	movq	%rax, 78+32(%rsp)
	leaq	86+32(%rsp), %rdi
	movq	%rdx, %rcx
	rep movsb
	leaq	22+9+63(%rdx), %rax		/* blocks */
	shrq	$6, %rax
	movq	%rax, %r8
	shlq	$6, %rax
	leaq	64+32(%rsp,%rax), %rcx		/* their end */
	movb	$0x80, (%rdi)
	incq	%rdi
	subq	%rdi, %rcx
	xorl	%eax, %eax
	rep stosb
	leaq	64+22(%rdx), %rax
	shlq	$3, %rax
	bswapq	%rax
	movq	%rax, -8(%rdi)
	movq	8(%rbx), %rax
	movdqu	(%rax), %xmm0
	movdqu	16(%rax), %xmm1
	movdqu	%xmm0, 32(%rsp)
	movdqu	%xmm1, 48(%rsp)
	leaq	32(%rsp), %rdi
	leaq	64+32(%rsp), %rsi
	movq	%r8, %rdx
	call	slh_sha
	movq	16(%rsp), %rdi
	movl	32(%rsp), %eax
	movl	36(%rsp), %ecx
	bswapl	%eax
	bswapl	%ecx
	movl	%eax, (%rdi)
	movl	%ecx, 4(%rdi)
	movl	40(%rsp), %eax
	movl	44(%rsp), %ecx
	bswapl	%eax
	bswapl	%ecx
	movl	%eax, 8(%rdi)
	movl	%ecx, 12(%rdi)
	addq	$24, %rsp
	ret
/* a number of the address: \v at \at, the highest byte first. eax is lost */
	.macro	ADR at, v
	movl	\v, %eax
	bswapl	%eax
	movl	%eax, \at(%rbp)
	.endm

/* leaf r12 to 16 bytes at r13 + 16*r12 */
	.type	slh_leaf, @function
slh_leaf:				/* the frame is 8 further */
	cmpq	$3, (%rbx)
	je	5f
	ADR	10, %r12d
	pushq	%r14
	pushq	%r15				/* 24 further */
	xorl	%r14d, %r14d			/* r14 = chain */
1:	movb	$5, 9(%rbp)
	ADR	14, %r14d
	movl	$0, 18(%rbp)
	movq	%r14, %rdi
	shlq	$4, %rdi
	leaq	800+24(%rsp,%rdi), %rdi
	movq	48(%rbx), %rsi
	movl	$16, %edx
	call	9f
	movb	$0, 9(%rbp)
	xorl	%r15d, %r15d
2:	ADR	18, %r15d
	movq	%r14, %rdi
	shlq	$4, %rdi
	leaq	800+24(%rsp,%rdi), %rdi
	movq	%rdi, %rsi
	movl	$16, %edx
	call	9f
	incl	%r15d
	cmpl	$15, %r15d
	jb	2b
	incl	%r14d
	cmpl	$35, %r14d
	jb	1b
	movb	$1, 9(%rbp)
	movq	$0, 14(%rbp)
	movq	%r12, %rdi
	shlq	$4, %rdi
	addq	%r13, %rdi
	leaq	800+24(%rsp), %rsi
	movl	$560, %edx
	call	9f
	popq	%r15
	popq	%r14
	ret
5:	movb	$6, 9(%rbp)
	movl	$0, 14(%rbp)
	movq	80(%rbx), %rcx
	addq	%r12, %rcx
	ADR	18, %ecx
	movq	%r12, %rdi
	shlq	$4, %rdi
	addq	%r13, %rdi
	pushq	%r14
	pushq	%r15
	pushq	%rdi				/* 32 further */
	movq	48(%rbx), %rsi
	movl	$16, %edx
	call	10f
	movb	$3, 9(%rbp)
	movq	(%rsp), %rdi
	movq	%rdi, %rsi
	movl	$16, %edx
	call	10f
	popq	%rdi
	popq	%r15
	popq	%r14
	ret
9:	/* slh_th uses a part of the frame that is free: here it is further away, so it gets one of its own */
10:	jmp	slh_far

/* the same with room below */
	.type	slh_far, @function
slh_far:
	subq	$760, %rsp
	call	slh_th
	addq	$760, %rsp
	ret

	.globl	h_mem_slh
h_mem_slh:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$F, %rsp
	leaq	pq_i(%rip), %rdi
	movq	%rsp, %rsi
	call	rs_args
	movq	(%rsp), %rbx
	movq	16(%rbx), %rbp
	movq	(%rbx), %rax
	cmpq	$1, %rax
	ja	.Lsl_tree
	je	2f
	movq	40(%rbx), %rdi
	movq	24(%rbx), %rsi
	movq	32(%rbx), %rdx
	call	slh_far
	jmp	.Lsl_done
2:	movq	24(%rbx), %rsi
	movq	40(%rbx), %rdi
	movdqu	(%rsi), %xmm0
	movdqu	%xmm0, (%rdi)
	movq	80(%rbx), %r12
	movq	88(%rbx), %r15
3:	testq	%r15, %r15
	jle	.Lsl_done
	ADR	18, %r12d
	movq	40(%rbx), %rdi
	movq	%rdi, %rsi
	movl	$16, %edx
	call	slh_far
	incq	%r12
	decq	%r15
	jmp	3b
.Lsl_tree:
	movl	72(%rbx), %ecx
	movl	$16, %edi
	shlq	%cl, %rdi
	movq	%rdi, %r15
	call	malloc@PLT
	movq	%rax, %r13
	shrq	$4, %r15			/* leaves */
	xorl	%r12d, %r12d
1:	call	slh_leaf
	incq	%r12
	cmpq	%r15, %r12
	jb	1b
	xorl	%r14d, %r14d
	cmpq	$3, (%rbx)
	je	2f
	movb	$2, 9(%rbp)
	movl	$0, 10(%rbp)
	jmp	4f
2:	movb	$3, 9(%rbp)
4:	cmpq	72(%rbx), %r14
	jae	7f
	/* who is beside the way up */
	movq	56(%rbx), %rax
	testq	%rax, %rax
	js	5f
	movl	%r14d, %ecx
	shrq	%cl, %rax
	xorq	$1, %rax
	shlq	$4, %rax
	movdqu	(%r13,%rax), %xmm0
	movq	%r14, %rcx
	shlq	$4, %rcx
	addq	64(%rbx), %rcx
	movdqu	%xmm0, (%rcx)
5:	incq	%r14
	ADR	14, %r14d
	shrq	$1, %r15
	xorl	%r12d, %r12d
6:	xorl	%edx, %edx
	cmpq	$3, (%rbx)
	jne	61f
	movq	80(%rbx), %rdx
	movl	%r14d, %ecx
	shrq	%cl, %rdx
61:	addq	%r12, %rdx
	ADR	18, %edx
	movq	%r12, %rdi
	shlq	$4, %rdi
	leaq	(%r13,%rdi,2), %rsi
	addq	%r13, %rdi
	movl	$32, %edx
	call	slh_far
	incq	%r12
	cmpq	%r15, %r12
	jb	6b
	jmp	4b
7:	movdqu	(%r13), %xmm0
	movq	40(%rbx), %rdi
	movdqu	%xmm0, (%rdi)
	movq	%r13, %rdi
	call	free@PLT
.Lsl_done:
	movq	%rsp, %rdi			/* the keys of the last leaf */
	xorl	%eax, %eax
	movl	$F/8, %ecx
	rep stosq
	xorl	%edi, %edi
	addq	$F, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	jmp	sp_int

/* rdi state rsi blocks rdx how many: with the instructions of the processor for it when it has them */
	.type	slh_sha, @function
slh_sha:
	movl	pq_ni(%rip), %eax
	testl	%eax, %eax
	je	8f
	js	sha256_go
1:	movdqu	(%rdi), %xmm1			/* a b c d, e f g h to a b e f, c d g h */
	movdqu	16(%rdi), %xmm2
	pshufd	$0xb1, %xmm1, %xmm1
	pshufd	$0x1b, %xmm2, %xmm2
	movdqa	%xmm1, %xmm7
	palignr	$8, %xmm2, %xmm1
	pblendw	$0xf0, %xmm7, %xmm2
2:	movdqa	%xmm1, %xmm9
	movdqa	%xmm2, %xmm10
	leaq	pq_k(%rip), %rcx
	movdqa	pq_swap(%rip), %xmm8
	.macro	FOUR w
	movdqa	(%rcx), %xmm0
	addq	$16, %rcx
	paddd	\w, %xmm0
	sha256rnds2 %xmm0, %xmm1, %xmm2
	pshufd	$0x0e, %xmm0, %xmm0
	sha256rnds2 %xmm0, %xmm2, %xmm1
	.endm
	.macro	NEXT a, b, c, d			/* a = the next four from a b c d */
	sha256msg1 \b, \a
	movdqa	\d, %xmm7
	palignr	$4, \c, %xmm7
	paddd	%xmm7, \a
	sha256msg2 \d, \a
	.endm
	movdqu	(%rsi), %xmm3
	movdqu	16(%rsi), %xmm4
	movdqu	32(%rsi), %xmm5
	movdqu	48(%rsi), %xmm6
	pshufb	%xmm8, %xmm3
	pshufb	%xmm8, %xmm4
	pshufb	%xmm8, %xmm5
	pshufb	%xmm8, %xmm6
	FOUR	%xmm3
	FOUR	%xmm4
	FOUR	%xmm5
	FOUR	%xmm6
	.rept	3
	NEXT	%xmm3, %xmm4, %xmm5, %xmm6
	FOUR	%xmm3
	NEXT	%xmm4, %xmm5, %xmm6, %xmm3
	FOUR	%xmm4
	NEXT	%xmm5, %xmm6, %xmm3, %xmm4
	FOUR	%xmm5
	NEXT	%xmm6, %xmm3, %xmm4, %xmm5
	FOUR	%xmm6
	.endr
	paddd	%xmm9, %xmm1
	paddd	%xmm10, %xmm2
	addq	$64, %rsi
	decq	%rdx
	jne	2b
	pshufd	$0x1b, %xmm1, %xmm1
	pshufd	$0xb1, %xmm2, %xmm2
	movdqa	%xmm1, %xmm7
	pblendw	$0xf0, %xmm2, %xmm1
	palignr	$8, %xmm7, %xmm2
	movdqu	%xmm1, (%rdi)
	movdqu	%xmm2, 16(%rdi)
	ret
8:	pushq	%rbx				/* SHA in leaf 7, SSSE3 and SSE4.1 in leaf 1 */
	pushq	%rdx
	xorl	%eax, %eax
	cpuid
	cmpl	$7, %eax
	movl	$-1, %eax
	jb	9f
	movl	$1, %eax
	cpuid
	andl	$0x80200, %ecx
	cmpl	$0x80200, %ecx
	movl	$-1, %eax
	jne	9f
	movl	$7, %eax
	xorl	%ecx, %ecx
	cpuid
	movl	$-1, %eax
	btl	$29, %ebx
	jnc	9f
	movl	$1, %eax
9:	movl	%eax, pq_ni(%rip)
	popq	%rdx
	popq	%rbx
	jmp	slh_sha

	.bss
pq_ni:	.skip	4
	.text
	.section .rodata
	.balign	8
pq_rc:	.quad	0x0000000000000001, 0x0000000000008082, 0x800000000000808a, 0x8000000080008000
	.quad	0x000000000000808b, 0x0000000080000001, 0x8000000080008081, 0x8000000000008009
	.quad	0x000000000000008a, 0x0000000000000088, 0x0000000080008009, 0x000000008000000a
	.quad	0x000000008000808b, 0x800000000000008b, 0x8000000000008089, 0x8000000000008003
	.quad	0x8000000000008002, 0x8000000000000080, 0x000000000000800a, 0x800000008000000a
	.quad	0x8000000080008081, 0x8000000000008080, 0x0000000080000001, 0x8000000080008008
	.balign	16
pq_k:
	.long	0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5
	.long	0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174
	.long	0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da
	.long	0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967
	.long	0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85
	.long	0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070
	.long	0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3
	.long	0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
pq_swap: .byte	3, 2, 1, 0, 7, 6, 5, 4, 11, 10, 9, 8, 15, 14, 13, 12
pq_i:	.string	"i"
	.globl	n_mem_sponge, n_mem_ring, n_mem_slh
n_mem_sponge: .string "mem_sponge"
n_mem_ring: .string "mem_ring"
n_mem_slh: .string "mem_slh"
	.text
