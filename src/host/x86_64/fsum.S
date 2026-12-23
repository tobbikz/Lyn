/* fsum.S — many Floats added to one, with the same answer to the last bit, and sooner than one after another.
 *
 * t + a + b + c .. has to be done in that order: each step is rounded, and the next one waits for it. But while t stays between 2^k and 2^(k+1),
 * what a step does to it is to add a rounded to u = 2^(k-52), the unit of t there; and that does not depend on t. Those are whole numbers of u:
 * they are added in any order, eight at a time, and nothing more is rounded. So 128 at a time it is worked out, and it holds when, at the end:
 *   no a is in the middle of two units (there the even one is taken, and that depends on t);
 *   t and the sum of what they are without sign do not reach 2^(k+1), nor 2^k down (so no step on the way did);
 *   that sum is less than 2^(k-1).
 * When it does not hold, those are added one after another, and more of them each time that it goes wrong.
 */
	.section	.note.GNU-stack,"",@progbits
	.set	FB, 128
	.macro	AVXQ no				/* has this processor AVX2? It is asked once */
	cmpl	$1, avx2(%rip)
	je	72f
	ja	\no
	call	nat_cpu
	cmpl	$1, avx2(%rip)
	jne	\no
72:
	.endm
	.text
/* a at rdi, b at rsi, from the number rdx up to rcx less 1 or a bit less > rdx where it ends. 168(%rsp) t, that changes, 176(%rsp) c. r8d what is added:
 * 0 a  1 a*c  2 a*b; and 4: it is taken away. Any register that a call does not keep may change */
	.globl	nat_fsum
	.type	nat_fsum, @function
nat_fsum:
	cmpl	$0, avx2(%rip)
	jne	11f
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	pushq	%rcx
	pushq	%r8
	call	nat_cpu
	popq	%r8
	popq	%rcx
	popq	%rdx
	popq	%rsi
	popq	%rdi
11:	AVXQ	9f
	leaq	168(%rsp), %r11
	decq	%rcx
	vmovsd	(%r11), %xmm0
	vbroadcastsd 8(%r11), %ymm10
	vxorpd	%xmm11, %xmm11, %xmm11		/* the sign of what is added */
	testl	$4, %r8d
	je	1f
	vbroadcastsd fs_sign(%rip), %ymm11
1:	andl	$3, %r8d
	vbroadcastsd fs_abs(%rip), %ymm12
	movl	$FB, %r10d			/* how many go one by one the next time that it is wrong */
2:	leaq	FB(%rdx), %rax
	cmpq	%rcx, %rax
	ja	8f
	vmovq	%xmm0, %rax			/* 2^k */
	movabsq	$0x7ff0000000000000, %r9
	andq	%rax, %r9
	movq	%r9, %rax
	shrq	$52, %rax
	subl	$100, %eax
	cmpl	$1800, %eax
	ja	6f
	vmovq	%r9, %xmm9
	vbroadcastsd %xmm9, %ymm9
	vmulpd	fs_15(%rip), %ymm9, %ymm8	/* 1.5 * 2^k: a + that - that is a in units of t */
	vxorpd	%xmm1, %xmm1, %xmm1
	vxorpd	%xmm2, %xmm2, %xmm2		/* xmm1 2 the sum, xmm3 4 without signs, xmm5 how far the farthest was */
	vxorpd	%xmm3, %xmm3, %xmm3
	vxorpd	%xmm4, %xmm4, %xmm4
	vxorpd	%xmm5, %xmm5, %xmm5
	vxorpd	%xmm13, %xmm13, %xmm13
	leaq	(%rdi,%rdx,8), %r9
	movl	$FB, %eax
	cmpl	$1, %r8d
	je	4f
	ja	5f
	.macro	FSTEP
	vaddpd	%ymm8, %ymm6, %ymm14
	vaddpd	%ymm8, %ymm7, %ymm15
	vsubpd	%ymm8, %ymm14, %ymm14
	vsubpd	%ymm8, %ymm15, %ymm15
	vaddpd	%ymm14, %ymm1, %ymm1
	vaddpd	%ymm15, %ymm2, %ymm2
	vsubpd	%ymm14, %ymm6, %ymm6
	vsubpd	%ymm15, %ymm7, %ymm7
	vandpd	%ymm12, %ymm14, %ymm14
	vandpd	%ymm12, %ymm15, %ymm15
	vandpd	%ymm12, %ymm6, %ymm6
	vandpd	%ymm12, %ymm7, %ymm7
	vaddpd	%ymm14, %ymm3, %ymm3
	vaddpd	%ymm15, %ymm4, %ymm4
	vmaxpd	%ymm6, %ymm5, %ymm5
	vmaxpd	%ymm7, %ymm13, %ymm13
	.endm
3:	vmovupd	(%r9), %ymm6
	vmovupd	32(%r9), %ymm7
	addq	$64, %r9
	FSTEP
	subl	$8, %eax
	jne	3b
	jmp	7f
4:	vmulpd	(%r9), %ymm10, %ymm6
	vmulpd	32(%r9), %ymm10, %ymm7
	addq	$64, %r9
	FSTEP
	subl	$8, %eax
	jne	4b
	jmp	7f
5:	pushq	%rsi
	leaq	(%rsi,%rdx,8), %rsi
51:	vmovupd	(%r9), %ymm6
	vmovupd	32(%r9), %ymm7
	addq	$64, %r9
	vmulpd	(%rsi), %ymm6, %ymm6
	vmulpd	32(%rsi), %ymm7, %ymm7
	addq	$64, %rsi
	FSTEP
	subl	$8, %eax
	jne	51b
	popq	%rsi
7:	vmaxpd	%ymm5, %ymm13, %ymm5
	vaddpd	%ymm2, %ymm1, %ymm1
	vaddpd	%ymm4, %ymm3, %ymm3
	vextractf128 $1, %ymm5, %xmm6
	vextractf128 $1, %ymm1, %xmm2
	vextractf128 $1, %ymm3, %xmm4
	vmaxpd	%xmm6, %xmm5, %xmm5
	vaddpd	%xmm2, %xmm1, %xmm1
	vaddpd	%xmm4, %xmm3, %xmm3
	vunpckhpd %xmm5, %xmm5, %xmm6
	vunpckhpd %xmm1, %xmm1, %xmm2
	vunpckhpd %xmm3, %xmm3, %xmm4
	vmaxsd	%xmm6, %xmm5, %xmm5
	vaddsd	%xmm2, %xmm1, %xmm1
	vaddsd	%xmm4, %xmm3, %xmm3
	vmulsd	fs_half(%rip), %xmm9, %xmm6	/* is it less than 2^(k-1)? What is not a number is not less */
	vucomisd %xmm3, %xmm6
	jbe	6f
	vmulsd	fs_unit(%rip), %xmm9, %xmm6	/* u/2: is the farthest one nearer than that? */
	vucomisd %xmm5, %xmm6
	jbe	6f
	vandpd	%xmm12, %xmm0, %xmm7
	vsubsd	%xmm3, %xmm7, %xmm6
	vucomisd %xmm9, %xmm6
	jbe	6f
	vaddsd	%xmm3, %xmm7, %xmm6
	vaddsd	%xmm9, %xmm9, %xmm7
	vucomisd %xmm6, %xmm7
	jbe	6f
	vxorpd	%xmm11, %xmm1, %xmm1
	vaddsd	%xmm1, %xmm0, %xmm0
	addq	$FB, %rdx
	movl	$FB, %r10d
	jmp	2b
6:	movl	%r10d, %eax			/* one after another */
	addl	%r10d, %r10d
	cmpl	$FB*32, %r10d
	jbe	61f
	movl	$FB*32, %r10d
61:	cmpq	%rcx, %rdx
	jae	8f
	vmovsd	(%rdi,%rdx,8), %xmm6
	testl	%r8d, %r8d
	je	63f
	cmpl	$1, %r8d
	jne	62f
	vmulsd	%xmm10, %xmm6, %xmm6
	jmp	63f
62:	vmulsd	(%rsi,%rdx,8), %xmm6, %xmm6
63:	vxorpd	%xmm11, %xmm6, %xmm6
	vaddsd	%xmm6, %xmm0, %xmm0
	incq	%rdx
	decl	%eax
	jne	61b
	jmp	2b
8:	vmovsd	%xmm0, (%r11)
	vzeroupper
9:	ret
	.size	nat_fsum, .-nat_fsum
	.section	.rodata
	.balign	32
fs_15:	.quad	0x3ff8000000000000, 0x3ff8000000000000, 0x3ff8000000000000, 0x3ff8000000000000
fs_abs:	.quad	0x7fffffffffffffff
fs_sign: .quad	0x8000000000000000
fs_half: .quad	0x3fe0000000000000
fs_unit: .quad	0x3ca0000000000000		/* 2^-53 */

/* nat_fold: what a loop that only adds numbers a*j*j + b*j + c, or 1 when j is below something, does in all of its rounds but the last one, without
 * going round. In nat_fa, 8 bytes each: 0 j  1 the end (j+d is below it, in a round that is not the last one)  2 how much j grows  3 d  4 how many
 * sums  5 1 when it may be the end too  6 7 8 no number that it works out is more than these c, b, a say.  Then of each sum ten: what it is, c, b, a,
 * and two times: 0 none, or how it is asked (12 < 13 >= 14 <= 15 > 4 =)  d  the other one. The numbers of each sum have all the same sign, so what it is
 * on the way is between the first one and the last. Nothing changes when one of them is too big: then the loop says where */
	.set	NFA, 9*8
	.set	NFS, 10*8
	.set	NFSUMS, 3
	.bss
	.balign	8
	.globl	nat_fa
nat_fa:	.skip	NFA+NFS*NFSUMS
	.text
	.globl	nat_fold
	.type	nat_fold, @function
nat_fold:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$120, %rsp			/* 0 8 the j, added  16 24 the squares  32.. what each sum is going to be  56 which one */
	leaq	nat_fa(%rip), %rbx
	movq	(%rbx), %r12			/* j */
	movq	8(%rbx), %rax
	movabsq	$1<<40, %rcx
	cmpq	%rcx, %r12
	jae	.Lnf_no
	cmpq	%rcx, %rax
	jae	.Lnf_no
	addq	40(%rbx), %rax
	decq	%rax
	subq	24(%rbx), %rax
	subq	%r12, %rax
	js	.Lnf_no
	movq	16(%rbx), %r13
	xorl	%edx, %edx
	divq	%r13
	leaq	1(%rax), %r14			/* so many rounds */
	imulq	%r13, %rax
	leaq	(%rax,%r12), %r15		/* j in the last one of them */
	movq	56(%rbx), %rax			/* the biggest number there */
	mulq	%r15
	testq	%rdx, %rdx
	jne	.Lnf_no
	movq	%rax, %rcx
	addq	48(%rbx), %rcx
	jc	.Lnf_no
	js	.Lnf_no
	movq	64(%rbx), %rax
	testq	%rax, %rax
	je	1f
	movq	%r15, %rsi
	shrq	$31, %rsi
	jne	.Lnf_no
	movq	%r15, %rsi
	imulq	%rsi, %rsi
	mulq	%rsi
	testq	%rdx, %rdx
	jne	.Lnf_no
	addq	%rax, %rcx
	jc	.Lnf_no
	js	.Lnf_no
1:	leaq	-1(%r14), %rax			/* 0+1+...: in rbp:rsi */
	mulq	%r14
	shrdq	$1, %rdx, %rax
	shrq	$1, %rdx
	movq	%rax, %rsi
	movq	%rdx, %rbp
	mulq	%r13				/* all the j */
	movq	%rax, %rcx
	movq	%rdx, %r8
	movq	%rbp, %rax
	imulq	%r13, %rax
	addq	%rax, %r8
	movq	%r12, %rax
	mulq	%r14
	addq	%rcx, %rax
	adcq	%r8, %rdx
	movq	%rax, (%rsp)
	movq	%rdx, 8(%rsp)
	cmpq	$0, 64(%rbx)
	je	2f
	/* and their squares: n j j + 2 j c (0+1+..) + c c (0+1+4+..). All of them are below 2^31 */
	leaq	-1(%r14,%r14), %rax		/* 0+1+4+... = (0+1+2+...)(2n-1)/3 */
	mulq	%rsi
	movq	%rax, %rcx
	movq	%rdx, %rax
	xorl	%edx, %edx
	movl	$3, %edi
	divq	%rdi
	movq	%rax, %r8
	movq	%rcx, %rax
	divq	%rdi				/* r8:rax */
	movq	%r13, %rcx
	imulq	%rcx, %rcx
	imulq	%rcx, %r8
	mulq	%rcx
	addq	%r8, %rdx
	movq	%rax, 16(%rsp)
	movq	%rdx, 24(%rsp)
	leaq	(%r12,%r12), %rax
	imulq	%r13, %rax
	mulq	%rsi
	addq	%rax, 16(%rsp)
	adcq	%rdx, 24(%rsp)
	movq	%r12, %rax
	imulq	%rax, %rax
	mulq	%r14
	addq	%rax, 16(%rsp)
	adcq	%rdx, 24(%rsp)
2:	movq	$0, 56(%rsp)
	leaq	NFA(%rbx), %rbp
.Lnf_sum:
	movq	56(%rsp), %rax
	cmpq	32(%rbx), %rax
	jae	.Lnf_yes
	/* rsi:rdi what is added, without its sign: r9 is it */
	movq	8(%rbp), %rax
	orq	16(%rbp), %rax
	orq	24(%rbp), %rax
	sarq	$63, %rax
	movq	%rax, %r9
	movq	8(%rbp), %rax
	xorq	%r9, %rax
	subq	%r9, %rax
	mulq	%r14
	movq	%rax, %rdi
	movq	%rdx, %rsi
	movq	16(%rbp), %r8
	xorq	%r9, %r8
	subq	%r9, %r8
	movq	8(%rsp), %rax
	imulq	%r8, %rax
	addq	%rax, %rsi
	movq	(%rsp), %rax
	mulq	%r8
	addq	%rax, %rdi
	adcq	%rdx, %rsi
	movq	24(%rbp), %r8
	testq	%r8, %r8
	je	1f
	xorq	%r9, %r8
	subq	%r9, %r8
	movq	24(%rsp), %rax
	imulq	%r8, %rax
	addq	%rax, %rsi
	movq	16(%rsp), %rax
	mulq	%r8
	addq	%rax, %rdi
	adcq	%rdx, %rsi
1:	testq	%rsi, %rsi
	jne	.Lnf_no
	testq	%rdi, %rdi
	js	.Lnf_no
	/* the ones: those are all with + */
	leaq	32(%rbp), %r10
	movl	$2, %r11d
3:	movq	(%r10), %rcx
	testl	%ecx, %ecx
	je	6f
	movq	16(%r10), %rax
	movabsq	$1<<62, %rdx
	leaq	(%rax,%rdx), %r8
	shrq	$63, %r8
	jne	.Lnf_no
	subq	8(%r10), %rax
	subq	%r12, %rax			/* c r against this */
	cmpl	$4, %ecx
	je	5f
	cmpl	$14, %ecx
	jb	31f
	incq	%rax				/* <= and >: against 1 more */
31:	xorl	%r8d, %r8d
	testq	%rax, %rax
	jle	32f
	decq	%rax				/* how many of them are below it */
	xorl	%edx, %edx
	divq	%r13
	leaq	1(%rax), %r8
	cmpq	%r14, %r8
	cmovaq	%r14, %r8
32:	testl	$1, %ecx
	je	4f
	subq	%r14, %r8
	negq	%r8
4:	addq	%r8, %rdi
	jo	.Lnf_no
	jmp	6f
5:	testq	%rax, %rax
	js	6f
	xorl	%edx, %edx
	divq	%r13
	testq	%rdx, %rdx
	jne	6f
	cmpq	%r14, %rax
	jae	6f
	incq	%rdi
	jo	.Lnf_no
6:	addq	$24, %r10
	decl	%r11d
	jne	3b
	movq	(%rbp), %rax
	xorq	%r9, %rdi
	subq	%r9, %rdi
	addq	%rdi, %rax
	jo	.Lnf_no
	movq	56(%rsp), %rcx
	movq	%rax, 32(%rsp,%rcx,8)
	incq	56(%rsp)
	addq	$NFS, %rbp
	jmp	.Lnf_sum
.Lnf_yes:
	addq	%r13, %r15
	movq	%r15, (%rbx)
	xorl	%ecx, %ecx
	leaq	NFA(%rbx), %rbp
1:	cmpq	32(%rbx), %rcx
	jae	.Lnf_no
	movq	32(%rsp,%rcx,8), %rax
	movq	%rax, (%rbp)
	addq	$NFS, %rbp
	incq	%rcx
	jmp	1b
.Lnf_no:
	addq	$120, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	nat_fold, .-nat_fold

/* nat_lin: what a loop does that adds to some sums a number and what some lists have at j, each times a number. In nat_fa: 0 j  1 the end  2 how many
 * sums  3 how many lists  4 5 6 7 where they are  8 9 10 11 what j has to be below of; and of each sum seven: what it is, the number, and that of each
 * list. Those numbers are 1024 at most, all together. 1024 rounds at a time, while there is nothing beyond 2^40: then no sum goes over 2^63 on the way
 * when it begins below 2^62. The last round is of the loop */
	.globl	nat_lin
	.type	nat_lin, @function
nat_lin:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$32, %rsp			/* what each list adds */
	leaq	nat_fa(%rip), %rbx
	AVXQ	9f
	movq	(%rbx), %r12
	movq	8(%rbx), %r13
	testq	%r12, %r12
	js	9f
	cmpq	%r13, 64(%rbx)
	jl	9f
	cmpq	%r13, 72(%rbx)
	jl	9f
	cmpq	%r13, 80(%rbx)
	jl	9f
	cmpq	%r13, 88(%rbx)
	jl	9f
	decq	%r13
	movabsq	$1<<40, %rax
	vmovq	%rax, %xmm7
	vpbroadcastq %xmm7, %ymm7
1:	movq	%r13, %r14			/* how many now: a multiple of 16 */
	subq	%r12, %r14
	movl	$1024, %eax
	cmpq	%rax, %r14
	cmovgq	%rax, %r14
	andq	$-16, %r14
	jle	9f
	vpxor	%xmm6, %xmm6, %xmm6
	xorl	%ecx, %ecx
2:	movq	32(%rbx,%rcx,8), %rsi
	leaq	(%rsi,%r12,8), %rsi
	leaq	(%rsi,%r14,8), %rdi
	vpxor	%xmm0, %xmm0, %xmm0
	vpxor	%xmm1, %xmm1, %xmm1
	vpxor	%xmm2, %xmm2, %xmm2
	vpxor	%xmm3, %xmm3, %xmm3
3:	vmovdqu	(%rsi), %ymm4
	vpaddq	%ymm4, %ymm0, %ymm0
	vpaddq	%ymm7, %ymm4, %ymm4
	vpor	%ymm4, %ymm6, %ymm6
	vmovdqu	32(%rsi), %ymm5
	vpaddq	%ymm5, %ymm1, %ymm1
	vpaddq	%ymm7, %ymm5, %ymm5
	vpor	%ymm5, %ymm6, %ymm6
	vmovdqu	64(%rsi), %ymm4
	vpaddq	%ymm4, %ymm2, %ymm2
	vpaddq	%ymm7, %ymm4, %ymm4
	vpor	%ymm4, %ymm6, %ymm6
	vmovdqu	96(%rsi), %ymm5
	vpaddq	%ymm5, %ymm3, %ymm3
	vpaddq	%ymm7, %ymm5, %ymm5
	vpor	%ymm5, %ymm6, %ymm6
	subq	$-128, %rsi
	cmpq	%rdi, %rsi
	jb	3b
	vpaddq	%ymm1, %ymm0, %ymm0
	vpaddq	%ymm3, %ymm2, %ymm2
	vpaddq	%ymm2, %ymm0, %ymm0
	vmovdqu	%ymm0, nat_t(%rip)
	movq	nat_t(%rip), %rax
	addq	nat_t+8(%rip), %rax
	addq	nat_t+16(%rip), %rax
	addq	nat_t+24(%rip), %rax
	movq	%rax, (%rsp,%rcx,8)
	incl	%ecx
	cmpl	24(%rbx), %ecx
	jb	2b
	vmovdqu	%ymm6, nat_t(%rip)
	movq	nat_t(%rip), %rax
	orq	nat_t+8(%rip), %rax
	orq	nat_t+16(%rip), %rax
	orq	nat_t+24(%rip), %rax
	shrq	$41, %rax
	jne	9f
	xorl	%ecx, %ecx			/* does each sum begin below 2^62? */
	leaq	96(%rbx), %rbp
	movabsq	$1<<62, %rdx
4:	movq	(%rbp), %rax
	addq	%rdx, %rax
	js	9f
	addq	$56, %rbp
	incl	%ecx
	cmpl	16(%rbx), %ecx
	jb	4b
	xorl	%ecx, %ecx
	leaq	96(%rbx), %rbp
5:	movq	8(%rbp), %rax
	imulq	%r14, %rax
	addq	%rax, (%rbp)
	xorl	%edx, %edx
6:	movq	(%rsp,%rdx,8), %rax
	imulq	16(%rbp,%rdx,8), %rax
	addq	%rax, (%rbp)
	incl	%edx
	cmpl	24(%rbx), %edx
	jb	6b
	addq	$56, %rbp
	incl	%ecx
	cmpl	16(%rbx), %ecx
	jb	5b
	addq	%r14, %r12
	movq	%r12, (%rbx)
	jmp	1b
9:	vzeroupper
	addq	$32, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	nat_lin, .-nat_lin
	.bss
	.balign	32
nat_t:	.skip	32
	.text

/* nat_filt: what a loop does that gives to a list what another one has, times a number and with one more, when it is so. In nat_fa: 0 j  1 the end  2 the
 * numbers  3 the variable of the list that gets them  4 what is asked: 0 nothing  1 x*6+7 against 9  2 x&6 against 9  5 how (4 = 5 not 12 < 13 >= 14 <=
 * 15 >)  10 11 what is given: x*10+11. Those numbers have 32 bits. One after another when x has more, and when there is no more room: nat_pushi makes it.
 * One that goes over is of the loop, and so is the last one */
	.globl	nat_filt
	.type	nat_filt, @function
nat_filt:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp			/* 0 how many one by one  8 where it began, and with how many */
	AVXQ	.Lft_no
	leaq	nat_fa(%rip), %rbx
	movq	(%rbx), %r12
	movq	8(%rbx), %r13
	decq	%r13
	movq	16(%rbx), %rsi
	movq	24(%rbx), %rbp
	testq	%r12, %r12
	js	.Lft_no
	movq	%r12, 8(%rsp)
	movslq	32(%rbp), %rax
	movq	%rax, 16(%rsp)
.Lft_go:
	movslq	32(%rbp), %r14
	movq	8(%rbp), %r15			/* the last place where four can be written, and one more */
	movq	24(%rbp), %rdi
	movabsq	$0x80000000, %rax
	vmovq	%rax, %xmm8
	vpbroadcastq %xmm8, %ymm8
	vpbroadcastq .Lft_hi(%rip), %ymm9
	vpbroadcastq 48(%rbx), %ymm10
	vpbroadcastq 56(%rbx), %ymm11
	vpbroadcastq 72(%rbx), %ymm12
	vpbroadcastq 80(%rbx), %ymm13
	vpbroadcastq 88(%rbx), %ymm14
	xorl	%r8d, %r8d			/* how many times the answer is turned: not = , >= and <= */
	movl	40(%rbx), %ecx
	leaq	ft_perm(%rip), %r9
	cmpl	$5, %ecx
	je	1f
	cmpl	$13, %ecx
	je	1f
	cmpl	$14, %ecx
	jne	2f
1:	movl	$15, %r8d
2:	movl	32(%rbx), %edx
	/* eight at a time: so many times as there are numbers and there is room for all of them */
	.macro	FTN
	movq	%r13, %r10
	subq	%r12, %r10
	movq	%r15, %r11
	subq	%r14, %r11
	cmpq	%r11, %r10
	cmovgq	%r11, %r10
	sarq	$3, %r10
	jle	.Lft_one
	leaq	(%rdi,%r14,8), %r14		/* where it writes */
	.endm
	.macro	FTE				/* some number has more than 32 bits, or they are all done */
	subq	%rdi, %r14
	sarq	$3, %r14
	jmp	.Lft_one
	.endm
	.macro	FTL no				/* the next eight, and whether they have 32 bits */
	vmovdqu	(%rsi,%r12,8), %ymm0
	vmovdqu	32(%rsi,%r12,8), %ymm6
	vpaddq	%ymm8, %ymm0, %ymm1
	vpaddq	%ymm8, %ymm6, %ymm7
	vpor	%ymm7, %ymm1, %ymm1
	vptest	%ymm9, %ymm1
	jne	\no
	.endm
	.macro	FTG x, m			/* those of x that m says, times and more, go to their places */
	vmovmskpd \m, %eax
	xorl	%r8d, %eax
	vpmuldq	%ymm13, \x, \x
	movl	%eax, %ecx
	vpaddq	%ymm14, \x, \x
	shll	$5, %ecx
	vmovdqu	(%r9,%rcx), %ymm5
	vpermd	\x, %ymm5, \x
	vmovdqu	\x, (%r14)
	popcntl	%eax, %eax
	leaq	(%r14,%rax,8), %r14
	.endm
	testl	%edx, %edx
	je	.Lft_all
	andl	$-2, %ecx
	cmpl	$4, %ecx
	je	.Lft_eq
	cmpl	$2, %edx
	je	.Lft_andb
	movl	40(%rbx), %ecx
	cmpl	$14, %ecx			/* 12 13 below  14 15 above */
	jae	.Lft_ab
	FTN
	.balign	32
3:	FTL	31f
	vpmuldq	%ymm10, %ymm0, %ymm3
	vpmuldq	%ymm10, %ymm6, %ymm4
	vpaddq	%ymm11, %ymm3, %ymm3
	vpaddq	%ymm11, %ymm4, %ymm4
	vpcmpgtq %ymm3, %ymm12, %ymm3
	vpcmpgtq %ymm4, %ymm12, %ymm4
	FTG	%ymm0, %ymm3
	FTG	%ymm6, %ymm4
	addq	$8, %r12
	decl	%r10d
	jne	3b
31:	FTE
.Lft_ab:
	FTN
	.balign	32
3:	FTL	31f
	vpmuldq	%ymm10, %ymm0, %ymm3
	vpmuldq	%ymm10, %ymm6, %ymm4
	vpaddq	%ymm11, %ymm3, %ymm3
	vpaddq	%ymm11, %ymm4, %ymm4
	vpcmpgtq %ymm12, %ymm3, %ymm3
	vpcmpgtq %ymm12, %ymm4, %ymm4
	FTG	%ymm0, %ymm3
	FTG	%ymm6, %ymm4
	addq	$8, %r12
	decl	%r10d
	jne	3b
31:	FTE
.Lft_andb:					/* a few bits, below or above */
	movl	40(%rbx), %ecx
	FTN
3:	FTL	31f
	vpand	%ymm10, %ymm0, %ymm3
	vpand	%ymm10, %ymm6, %ymm4
	cmpl	$14, 40(%rbx)
	jae	32f
	vpcmpgtq %ymm3, %ymm12, %ymm3
	vpcmpgtq %ymm4, %ymm12, %ymm4
	jmp	33f
32:	vpcmpgtq %ymm12, %ymm3, %ymm3
	vpcmpgtq %ymm12, %ymm4, %ymm4
33:	FTG	%ymm0, %ymm3
	FTG	%ymm6, %ymm4
	addq	$8, %r12
	decl	%r10d
	jne	3b
31:	FTE
.Lft_eq:
	cmpl	$2, %edx
	je	.Lft_and
	FTN
	.balign	32
3:	FTL	31f
	vpmuldq	%ymm10, %ymm0, %ymm3
	vpmuldq	%ymm10, %ymm6, %ymm4
	vpaddq	%ymm11, %ymm3, %ymm3
	vpaddq	%ymm11, %ymm4, %ymm4
	vpcmpeqq %ymm12, %ymm3, %ymm3
	vpcmpeqq %ymm12, %ymm4, %ymm4
	FTG	%ymm0, %ymm3
	FTG	%ymm6, %ymm4
	addq	$8, %r12
	decl	%r10d
	jne	3b
31:	FTE
.Lft_and:
	FTN
	.balign	32
3:	FTL	31f
	vpand	%ymm10, %ymm0, %ymm3
	vpand	%ymm10, %ymm6, %ymm4
	vpcmpeqq %ymm12, %ymm3, %ymm3
	vpcmpeqq %ymm12, %ymm4, %ymm4
	FTG	%ymm0, %ymm3
	FTG	%ymm6, %ymm4
	addq	$8, %r12
	decl	%r10d
	jne	3b
31:	FTE
.Lft_all:
	FTN
	.balign	32
3:	FTL	31f
	vpmuldq	%ymm13, %ymm0, %ymm0
	vpmuldq	%ymm13, %ymm6, %ymm6
	vpaddq	%ymm14, %ymm0, %ymm0
	vpaddq	%ymm14, %ymm6, %ymm6
	vmovdqu	%ymm0, (%r14)
	vmovdqu	%ymm6, 32(%r14)
	addq	$64, %r14
	addq	$8, %r12
	decl	%r10d
	jne	3b
31:	FTE
.Lft_one:					/* eight of them, one after another */
	movl	%r14d, 32(%rbp)
	movl	$8, (%rsp)
5:	cmpq	%r13, %r12
	jge	.Lft_end
	movq	(%rsi,%r12,8), %rax
	movl	32(%rbx), %edx
	testl	%edx, %edx
	je	7f
	movq	48(%rbx), %rcx
	cmpl	$2, %edx
	je	51f
	imulq	%rcx, %rax
	jo	.Lft_end
	addq	56(%rbx), %rax
	jo	.Lft_end
	jmp	52f
51:	andq	%rcx, %rax
52:	movl	40(%rbx), %ecx
	cmpq	72(%rbx), %rax
	sete	%dl
	setl	%dh
	movb	%dl, %al			/* = */
	cmpl	$12, %ecx
	jb	54f
	movb	%dh, %al			/* < */
	cmpl	$14, %ecx
	jb	54f
	orb	%dl, %al			/* <=. The odd ones are that it is not */
54:	xorb	%cl, %al
55:	testb	$1, %al
	je	6f
	movq	(%rsi,%r12,8), %rax
7:	imulq	80(%rbx), %rax
	jo	.Lft_end
	addq	88(%rbx), %rax
	jo	.Lft_end
	movq	%rsi, %r14
	movq	%rbp, %rdi
	movq	%rax, %rsi
	call	nat_pushi
	movq	%r14, %rsi
6:	incq	%r12
	decl	(%rsp)
	jne	5b
	leaq	nat_fa(%rip), %rbx
	movslq	32(%rbp), %rax			/* no room? Then for all that will be there, if it goes on like this */
	leaq	8(%rax), %rcx
	cmpq	8(%rbp), %rcx
	jbe	.Lft_go
	subq	16(%rsp), %rax
	cmpq	$32, %rax
	jl	.Lft_go
	leaq	(%rax,%rax,8), %rax
	movq	%r13, %rcx
	subq	%r12, %rcx
	mulq	%rcx
	movq	%r12, %rcx
	subq	8(%rsp), %rcx
	shlq	$3, %rcx
	cmpq	%rcx, %rdx
	jae	.Lft_go
	divq	%rcx
	movslq	32(%rbp), %rcx
	leaq	32(%rax,%rcx), %rdx		/* the usual way when it is less than twice as much, but at the end */
	leaq	(%rcx,%rcx), %rax
	cmpq	%rax, %rdx
	jae	8f
	cmpq	$256, %rcx
	jb	.Lft_go
8:	movq	%rsi, %r14
	movq	%rbp, %rdi
	movq	%rdx, %rsi
	call	nat_wants
	movq	%r14, %rsi
	jmp	.Lft_go
.Lft_end:
	movq	%r12, nat_fa(%rip)
	vzeroupper
.Lft_no:
	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	nat_filt, .-nat_filt
/* the same, and x is j: 512 of them each time */
	.globl	nat_filtj
	.type	nat_filtj, @function
nat_filtj:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$4096+32, %rsp
	leaq	nat_fa(%rip), %rbx
	AVXQ	9f
	movq	8(%rbx), %r13			/* the end */
	movabsq	$1<<40, %rax
	cmpq	%rax, (%rbx)
	jae	9f
	cmpq	%rax, %r13
	jae	9f
1:	movq	(%rbx), %r12
	vmovq	%r12, %xmm0
	vpbroadcastq %xmm0, %ymm0
	vpaddq	ft_0123(%rip), %ymm0, %ymm0
	vpbroadcastq ft_0123+32(%rip), %ymm1
	xorl	%ecx, %ecx
2:	vmovdqu	%ymm0, (%rsp,%rcx)
	vpaddq	%ymm1, %ymm0, %ymm0
	addl	$32, %ecx
	cmpl	$4096, %ecx
	jb	2b
	vzeroupper
	movq	%rsp, %rax
	leaq	(,%r12,8), %rcx
	subq	%rcx, %rax
	movq	%rax, 16(%rbx)
	leaq	512+1(%r12), %rax
	cmpq	%r13, %rax
	cmovgq	%r13, %rax
	movq	%rax, 8(%rbx)
	call	nat_filt
	leaq	1(%r12), %rax
	addq	$511, %rax
	cmpq	%rax, (%rbx)			/* all of those? */
	jne	9f
	decq	%r13
	cmpq	%r13, %rax
	leaq	1(%r13), %r13
	jl	1b
9:	addq	$4096+32, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	nat_filtj, .-nat_filtj
	.section	.rodata
	.balign	32
ft_0123: .quad	0, 1, 2, 3, 4
	.balign	32
	.macro	FTP a, b, c, d
	.long	2*\a, 2*\a+1, 2*\b, 2*\b+1, 2*\c, 2*\c+1, 2*\d, 2*\d+1
	.endm
	.globl	ft_perm
ft_perm:					/* those of four that go first: a bit each */
	FTP	0, 0, 0, 0
	FTP	0, 0, 0, 0
	FTP	1, 0, 0, 0
	FTP	0, 1, 0, 0
	FTP	2, 0, 0, 0
	FTP	0, 2, 0, 0
	FTP	1, 2, 0, 0
	FTP	0, 1, 2, 0
	FTP	3, 0, 0, 0
	FTP	0, 3, 0, 0
	FTP	1, 3, 0, 0
	FTP	0, 1, 3, 0
	FTP	2, 3, 0, 0
	FTP	0, 2, 3, 0
	FTP	1, 2, 3, 0
	FTP	0, 1, 2, 3
.Lft_hi: .quad	0xffffffff00000000
	.text

/* nat_divs: d, d+s, d+2s... until one that divides n, or the last ones before the end: eight at a time. In nat_fa: 0 d  1 n  2 s  3 the end L  4 how it goes on
 * with d+s: 0 its square <= L  1 its square < L  2 it <= L  3 it < L. d divides n when n/d has nothing after the point: below 2^52 that is so also when it
 * is rounded, for what is left is 1/d at least and that is more than half of the last bit of n/d */
	.globl	nat_divs
	.type	nat_divs, @function
nat_divs:
	leaq	nat_fa(%rip), %rdi
	AVXQ	9f
	movq	(%rdi), %rax
	movq	8(%rdi), %rcx
	movq	16(%rdi), %rdx
	movq	24(%rdi), %rsi
	movabsq	$1<<52, %r8
	leaq	-1(%rax), %r9			/* d from 1 on */
	cmpq	%r8, %r9
	jae	9f
	cmpq	%r8, %rcx
	jae	9f
	cmpq	%r8, %rsi
	jae	9f
	movl	32(%rdi), %r10d
	btl	$0, %r10d
	jnc	1f
	decq	%rsi				/* < L is <= L-1 */
1:	vcvtsi2sd %rcx, %xmm0, %xmm0
	vmovq	%xmm0, %r9
	vmovq	%r9, %xmm0
	vpbroadcastq %xmm0, %ymm0		/* n */
	vcvtsi2sd %rax, %xmm1, %xmm1
	vmovq	%xmm1, %r9
	vmovq	%r9, %xmm1
	vpbroadcastq %xmm1, %ymm1
	vcvtsi2sd %rdx, %xmm2, %xmm2
	vmovq	%xmm2, %r9
	vmovq	%r9, %xmm2
	vpbroadcastq %xmm2, %ymm2
	vmulpd	dv_03(%rip), %ymm2, %ymm3
	vaddpd	%ymm3, %ymm1, %ymm1		/* the first four */
	vmulpd	dv_4(%rip), %ymm2, %ymm4
	vaddpd	%ymm4, %ymm1, %ymm2		/* and four more */
	vaddpd	%ymm4, %ymm4, %ymm4
	leaq	(,%rdx,8), %r11
	addq	%rax, %r11			/* d+8s: goes the last of them on? */
	.balign	16
2:	movq	%r11, %r9
	cmpl	$2, %r10d
	jae	3f
	cmpq	$1<<26, %r9
	ja	8f
	imulq	%r9, %r9
3:	cmpq	%rsi, %r9
	jg	8f
	vdivpd	%ymm1, %ymm0, %ymm5
	vdivpd	%ymm2, %ymm0, %ymm6
	vroundpd $3, %ymm5, %ymm7
	vpcmpeqq %ymm5, %ymm7, %ymm7
	vroundpd $3, %ymm6, %ymm8
	vpcmpeqq %ymm6, %ymm8, %ymm8
	vpor	%ymm7, %ymm8, %ymm9
	vptest	%ymm9, %ymm9
	jne	5f
	vaddpd	%ymm4, %ymm1, %ymm1
	vaddpd	%ymm4, %ymm2, %ymm2
	movq	%r11, %rax
	leaq	(%r11,%rdx,8), %r11
	jmp	2b
5:	vmovmskpd %ymm7, %ecx			/* which one */
	vmovmskpd %ymm8, %r9d
	shll	$4, %r9d
	orl	%r9d, %ecx
	bsfl	%ecx, %ecx
	imulq	%rdx, %rcx
	addq	%rcx, %rax
8:	movq	%rax, (%rdi)
	vzeroupper
9:	ret
	.size	nat_divs, .-nat_divs
	.section	.rodata
	.balign	32
dv_03:	.quad	0, 0x3ff0000000000000, 0x4000000000000000, 0x4008000000000000
dv_4:	.quad	0x4010000000000000, 0x4010000000000000, 0x4010000000000000, 0x4010000000000000
	.text
