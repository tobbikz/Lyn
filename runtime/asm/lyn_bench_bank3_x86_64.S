/* F-SPEED-04 — freestanding bank3: scan + popcnt + memcmp (no libc).
 * Prints: lyn_scan_ns= lyn_pop_ns= lyn_cmp_ns=
 */
	.global _start

	.equ	SYS_WRITE, 1
	.equ	SYS_EXIT, 60
	.equ	SYS_CLOCK_GETTIME, 228
	.equ	CLOCK_MONOTONIC, 1
	.equ	BUF_BYTES, 4096
	.equ	SCAN_ROUNDS, 16384
	.equ	POP_ROUNDS, 16384
	.equ	CMP_ROUNDS, 16384

	.section .bss
	.align 16
t0:	.space 16
t1:	.space 16
numbuf:	.space 32
	.align 32
buf_a:	.space BUF_BYTES
buf_b:	.space BUF_BYTES

	.section .rodata
p_scan:	.ascii	"lyn_scan_ns="
	.set	p_scan_len, . - p_scan
p_pop:	.ascii	"lyn_pop_ns="
	.set	p_pop_len, . - p_pop
p_cmp:	.ascii	"lyn_cmp_ns="
	.set	p_cmp_len, . - p_cmp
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

write_metric:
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
	/* seed buf_a ascending; buf_b = copy with last qword different */
	leaq	buf_a(%rip), %rdi
	movl	$(BUF_BYTES/8), %ecx
	xorl	%eax, %eax
seed_a:
	movq	%rax, (%rdi)
	addq	$8, %rdi
	addq	$1, %rax
	subl	$1, %ecx
	jnz	seed_a
	leaq	buf_a(%rip), %rsi
	leaq	buf_b(%rip), %rdi
	movl	$(BUF_BYTES/8), %ecx
	rep	movsq
	/* force mismatch at end for cmp kernel */
	leaq	buf_b(%rip), %rdi
	notq	BUF_BYTES-8(%rdi)

	/* SCAN: find needle — AVX2 4×qword pcmpeqq broadcast */
	movq	$((BUF_BYTES/8)-1), %r12
	movq	%r12, %xmm0
	vpbroadcastq %xmm0, %ymm2		/* needle ×4 */
	call	time_loop_setup
	movl	$SCAN_ROUNDS, %r8d
	xorl	%r13d, %r13d
scan_round:
	leaq	buf_a(%rip), %rsi
	movl	$(BUF_BYTES/32), %ecx
	.p2align 5
scan_loop:
	vpcmpeqq (%rsi), %ymm2, %ymm0
	vpmovmskb %ymm0, %eax
	testl	%eax, %eax
	jnz	scan_hit
	addq	$32, %rsi
	subl	$1, %ecx
	jnz	scan_loop
	jmp	scan_next
scan_hit:
	addq	$1, %r13
scan_next:
	subl	$1, %r8d
	jnz	scan_round
	vzeroupper
	call	time_loop_end
	addq	%r13, %r12
	leaq	p_scan(%rip), %rbx
	movl	$p_scan_len, %r13d
	call	write_metric

	/* POPCNT: sum popcnt over all qwords × rounds, 4-wide */
	call	time_loop_setup
	movl	$POP_ROUNDS, %r8d
	xorl	%eax, %eax
	xorl	%ebx, %ebx
	xorl	%edx, %edx
	xorl	%edi, %edi
pop_round:
	leaq	buf_a(%rip), %rsi
	movl	$(BUF_BYTES/64), %ecx
	.p2align 5
pop_loop:
	popcntq	(%rsi), %r9
	addq	%r9, %rax
	popcntq	8(%rsi), %r9
	addq	%r9, %rbx
	popcntq	16(%rsi), %r9
	addq	%r9, %rdx
	popcntq	24(%rsi), %r9
	addq	%r9, %rdi
	popcntq	32(%rsi), %r9
	addq	%r9, %rax
	popcntq	40(%rsi), %r9
	addq	%r9, %rbx
	popcntq	48(%rsi), %r9
	addq	%r9, %rdx
	popcntq	56(%rsi), %r9
	addq	%r9, %rdi
	addq	$64, %rsi
	subl	$1, %ecx
	jnz	pop_loop
	subl	$1, %r8d
	jnz	pop_round
	addq	%rbx, %rax
	addq	%rdx, %rax
	addq	%rdi, %rax
	addq	%rax, %r12
	call	time_loop_end
	leaq	p_pop(%rip), %rbx
	movl	$p_pop_len, %r13d
	call	write_metric

	/* CMP: AVX2 32B vpcmpeqq until mismatch × rounds */
	call	time_loop_setup
	movl	$CMP_ROUNDS, %r8d
	xorl	%eax, %eax
cmp_round:
	leaq	buf_a(%rip), %rsi
	leaq	buf_b(%rip), %rdi
	movl	$(BUF_BYTES/32), %ecx
	.p2align 5
cmp_loop:
	vmovdqa	(%rsi), %ymm0
	vpcmpeqq (%rdi), %ymm0, %ymm1
	vpmovmskb %ymm1, %r9d
	cmpl	$0xffffffff, %r9d
	jne	cmp_diff
	addq	$32, %rsi
	addq	$32, %rdi
	subl	$1, %ecx
	jnz	cmp_loop
	jmp	cmp_next
cmp_diff:
	addq	$1, %rax
cmp_next:
	subl	$1, %r8d
	jnz	cmp_round
	vzeroupper
	addq	%rax, %r12
	call	time_loop_end
	leaq	p_cmp(%rip), %rbx
	movl	$p_cmp_len, %r13d
	call	write_metric

	xorl	%edi, %edi
	movl	$SYS_EXIT, %eax
	syscall
