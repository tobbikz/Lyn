/* F-SPEED-03 — freestanding bank2: hash + copy + branch (no libc).
 * Prints: lyn_hash_ns= lyn_copy_ns= lyn_branch_ns=
 */
	.global _start

	.equ	SYS_WRITE, 1
	.equ	SYS_EXIT, 60
	.equ	SYS_CLOCK_GETTIME, 228
	.equ	CLOCK_MONOTONIC, 1
	.equ	BUF_BYTES, 4096
	.equ	HASH_ROUNDS, 8192
	.equ	COPY_ROUNDS, 8192
	.equ	BRANCH_ROUNDS, 16384
	.section .bss
	.align 16
t0:	.space 16
t1:	.space 16
numbuf:	.space 32
	.align 32
srcbuf:	.space BUF_BYTES
dstbuf:	.space BUF_BYTES

	.section .rodata
p_hash:	.ascii	"lyn_hash_ns="
	.set	p_hash_len, . - p_hash
p_copy:	.ascii	"lyn_copy_ns="
	.set	p_copy_len, . - p_copy
p_branch: .ascii	"lyn_branch_ns="
	.set	p_branch_len, . - p_branch
nl:	.byte	10

	.text
u64_to_dec:
	leaq	numbuf+32(%rip), %rsi
	xorl	%ecx, %ecx
	testq	%rdi, %rdi
	jnz	1f
	decq	%rsi
	movb	$'0', (%rsi)
	movl	$1, %edx
	ret
1:
	movl	$10, %r8d
2:
	xorl	%edx, %edx
	movq	%rdi, %rax
	divq	%r8
	movq	%rax, %rdi
	addb	$'0', %dl
	decq	%rsi
	movb	%dl, (%rsi)
	incl	%ecx
	testq	%rdi, %rdi
	jnz	2b
	movl	%ecx, %edx
	ret

write_metric:				/* r15=ns rbx=pfx r13d=len */
	movl	$1, %edi
	movq	%rbx, %rsi
	movl	%r13d, %edx
	movl	$SYS_WRITE, %eax
	syscall
	movq	%r15, %rdi
	call	u64_to_dec
	movl	$1, %edi
	movl	$SYS_WRITE, %eax
	syscall
	movl	$1, %edi
	leaq	nl(%rip), %rsi
	movl	$1, %edx
	movl	$SYS_WRITE, %eax
	syscall
	ret

time_loop_setup:
	movl	$CLOCK_MONOTONIC, %edi
	leaq	t0(%rip), %rsi
	movl	$SYS_CLOCK_GETTIME, %eax
	syscall
	ret

time_loop_end:
	movl	$CLOCK_MONOTONIC, %edi
	leaq	t1(%rip), %rsi
	movl	$SYS_CLOCK_GETTIME, %eax
	syscall
	movq	t1(%rip), %rax
	subq	t0(%rip), %rax
	imulq	$1000000000, %rax, %rax
	movq	t1+8(%rip), %rcx
	subq	t0+8(%rip), %rcx
	addq	%rcx, %rax
	movq	%rax, %r15
	ret

_start:
	/* seed srcbuf with ascending qwords */
	leaq	srcbuf(%rip), %rdi
	movl	$(BUF_BYTES/8), %ecx
	xorl	%eax, %eax
seed_loop:
	movq	%rax, (%rdi)
	addq	$8, %rdi
	addq	$1, %rax
	subl	$1, %ecx
	jnz	seed_loop

	/* HASH: 4× xor-rot-add mix (no imul; ILP) */
	call	time_loop_setup
	movl	$HASH_ROUNDS, %r8d
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	xorl	%r9d, %r9d
	xorl	%r10d, %r10d
hash_round:
	leaq	srcbuf(%rip), %rsi
	movl	$(BUF_BYTES/64), %ecx
	.p2align 5
hash_loop:
	movq	(%rsi), %rax
	movq	8(%rsi), %rbx
	movq	16(%rsi), %rdx
	movq	24(%rsi), %rdi
	xorq	%rax, %r12
	rolq	$13, %r12
	addq	%rax, %r12
	xorq	%rbx, %r13
	rolq	$13, %r13
	addq	%rbx, %r13
	xorq	%rdx, %r9
	rolq	$13, %r9
	addq	%rdx, %r9
	xorq	%rdi, %r10
	rolq	$13, %r10
	addq	%rdi, %r10
	movq	32(%rsi), %rax
	movq	40(%rsi), %rbx
	movq	48(%rsi), %rdx
	movq	56(%rsi), %rdi
	xorq	%rax, %r12
	rolq	$13, %r12
	addq	%rax, %r12
	xorq	%rbx, %r13
	rolq	$13, %r13
	addq	%rbx, %r13
	xorq	%rdx, %r9
	rolq	$13, %r9
	addq	%rdx, %r9
	xorq	%rdi, %r10
	rolq	$13, %r10
	addq	%rdi, %r10
	addq	$64, %rsi
	subl	$1, %ecx
	jnz	hash_loop
	subl	$1, %r8d
	jnz	hash_round
	addq	%r13, %r12
	addq	%r9, %r12
	addq	%r10, %r12
	call	time_loop_end
	leaq	p_hash(%rip), %rbx
	movl	$p_hash_len, %r13d
	call	write_metric

	/* COPY: L1 rep movsq src→dst × rounds */
	leaq	dstbuf(%rip), %rdi
	movl	$(BUF_BYTES/8), %ecx
	xorl	%eax, %eax
	rep	stosq
	call	time_loop_setup
	movl	$COPY_ROUNDS, %r8d
copy_round:
	leaq	dstbuf(%rip), %rdi
	leaq	srcbuf(%rip), %rsi
	movl	$(BUF_BYTES/8), %ecx
	rep	movsq
	subl	$1, %r8d
	jnz	copy_round
	leaq	dstbuf(%rip), %rdi
	addq	(%rdi), %r12
	call	time_loop_end
	leaq	p_copy(%rip), %rbx
	movl	$p_copy_len, %r13d
	call	write_metric

	/* BRANCH/select: ±v from buf (data-dep cmov, 4-wide) — no strength-reduce */
	call	time_loop_setup
	movl	$BRANCH_ROUNDS, %r8d
	xorl	%eax, %eax
	xorl	%ebx, %ebx
	xorl	%edx, %edx
	xorl	%edi, %edi
branch_round:
	leaq	srcbuf(%rip), %rsi
	movl	$(BUF_BYTES/64), %ecx
	.p2align 5
branch_loop:
	/* 8× cmov select — amortize loop overhead */
	.macro SELDST dstreg, off
	movq	\off(%rsi), %r9
	movq	%r9, %r10
	negq	%r10
	testl	$1, %r9d
	cmovz	%r10, %r9
	addq	%r9, \dstreg
	.endm
	SELDST	%rax, 0
	SELDST	%rbx, 8
	SELDST	%rdx, 16
	SELDST	%rdi, 24
	SELDST	%rax, 32
	SELDST	%rbx, 40
	SELDST	%rdx, 48
	SELDST	%rdi, 56
	addq	$64, %rsi
	subl	$1, %ecx
	jnz	branch_loop
	subl	$1, %r8d
	jnz	branch_round
	addq	%rbx, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	addq	%rax, %r12
	call	time_loop_end
	leaq	p_branch(%rip), %rbx
	movl	$p_branch_len, %r13d
	call	write_metric

	xorl	%edi, %edi
	movl	$SYS_EXIT, %eax
	syscall
