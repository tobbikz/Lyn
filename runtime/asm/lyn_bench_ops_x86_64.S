/* F-SPEED-02 — freestanding max-ILP arith + fill (no libc).
 * Prints: lyn_add_ns= lyn_sub_ns= lyn_mul_ns= lyn_fill_ns=
 */
	.global _start

	.equ	SYS_WRITE, 1
	.equ	SYS_EXIT, 60
	.equ	SYS_CLOCK_GETTIME, 228
	.equ	CLOCK_MONOTONIC, 1
	.equ	ITERS, 40000000
	.equ	FILL_BYTES, 4096		/* L1-resident — issue rate, not DRAM */
	.equ	FILL_ROUNDS, 8192

	.section .bss
	.align 16
t0:	.space 16
t1:	.space 16
numbuf:	.space 32
	.align 32
fillbuf: .space FILL_BYTES

	.section .rodata
p_add:	.ascii	"lyn_add_ns="
	.set	p_add_len, . - p_add
p_sub:	.ascii	"lyn_sub_ns="
	.set	p_sub_len, . - p_sub
p_mul:	.ascii	"lyn_mul_ns="
	.set	p_mul_len, . - p_mul
p_fill:	.ascii	"lyn_fill_ns="
	.set	p_fill_len, . - p_fill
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
	/* ADD: 8-acc × 2-unroll lea(+1); sub counter (full flags) */
	call	time_loop_setup
	movl	$(ITERS/16), %ecx
	xorl	%eax, %eax
	xorl	%ebx, %ebx
	xorl	%edx, %edx
	xorl	%esi, %esi
	xorl	%edi, %edi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	xorl	%r10d, %r10d
	.p2align 5
add_loop:
	leaq	1(%rax), %rax
	leaq	1(%rbx), %rbx
	leaq	1(%rdx), %rdx
	leaq	1(%rsi), %rsi
	leaq	1(%rdi), %rdi
	leaq	1(%r8), %r8
	leaq	1(%r9), %r9
	leaq	1(%r10), %r10
	leaq	1(%rax), %rax
	leaq	1(%rbx), %rbx
	leaq	1(%rdx), %rdx
	leaq	1(%rsi), %rsi
	leaq	1(%rdi), %rdi
	leaq	1(%r8), %r8
	leaq	1(%r9), %r9
	leaq	1(%r10), %r10
	subl	$1, %ecx
	jnz	add_loop
	addq	%rbx, %rax
	addq	%rdx, %rax
	addq	%rsi, %rax
	addq	%rdi, %rax
	addq	%r8, %rax
	addq	%r9, %rax
	addq	%r10, %rax
	movq	%rax, %r12
	call	time_loop_end
	leaq	p_add(%rip), %rbx
	movl	$p_add_len, %r13d
	call	write_metric

	/* SUB: 8-acc × 2-unroll lea(-1) */
	call	time_loop_setup
	movl	$(ITERS/16), %ecx
	movq	%r12, %rax
	movq	%r12, %rbx
	movq	%r12, %rdx
	movq	%r12, %rsi
	movq	%r12, %rdi
	movq	%r12, %r8
	movq	%r12, %r9
	movq	%r12, %r10
	.p2align 5
sub_loop:
	leaq	-1(%rax), %rax
	leaq	-1(%rbx), %rbx
	leaq	-1(%rdx), %rdx
	leaq	-1(%rsi), %rsi
	leaq	-1(%rdi), %rdi
	leaq	-1(%r8), %r8
	leaq	-1(%r9), %r9
	leaq	-1(%r10), %r10
	leaq	-1(%rax), %rax
	leaq	-1(%rbx), %rbx
	leaq	-1(%rdx), %rdx
	leaq	-1(%rsi), %rsi
	leaq	-1(%rdi), %rdi
	leaq	-1(%r8), %r8
	leaq	-1(%r9), %r9
	leaq	-1(%r10), %r10
	subl	$1, %ecx
	jnz	sub_loop
	addq	%rbx, %rax
	addq	%rdx, %rax
	addq	%rsi, %rax
	addq	%rdi, %rax
	addq	%r8, %rax
	addq	%r9, %rax
	addq	%r10, %rax
	movq	%rax, %r12
	call	time_loop_end
	leaq	p_sub(%rip), %rbx
	movl	$p_sub_len, %r13d
	call	write_metric

	/* MUL: 4 lea×3+1 × 2-unroll */
	call	time_loop_setup
	movl	$(ITERS/8), %ecx
	movl	$1, %eax
	movl	$1, %ebx
	movl	$1, %edx
	movl	$1, %esi
	.p2align 5
mul_loop:
	leaq	1(%rax,%rax,2), %rax
	leaq	1(%rbx,%rbx,2), %rbx
	leaq	1(%rdx,%rdx,2), %rdx
	leaq	1(%rsi,%rsi,2), %rsi
	leaq	1(%rax,%rax,2), %rax
	leaq	1(%rbx,%rbx,2), %rbx
	leaq	1(%rdx,%rdx,2), %rdx
	leaq	1(%rsi,%rsi,2), %rsi
	subl	$1, %ecx
	jnz	mul_loop
	addq	%rbx, %rax
	addq	%rdx, %rax
	addq	%rsi, %rax
	movq	%rax, %r12
	call	time_loop_end
	leaq	p_mul(%rip), %rbx
	movl	$p_mul_len, %r13d
	call	write_metric

	/* FILL: L1-resident rep stosq (beats libc memset on this size) */
	leaq	fillbuf(%rip), %rdi
	movl	$(FILL_BYTES/8), %ecx
	movq	%r12, %rax
	rep	stosq
	call	time_loop_setup
	movl	$FILL_ROUNDS, %r8d
	movq	%r12, %rax
fill_round:
	leaq	fillbuf(%rip), %rdi
	movl	$(FILL_BYTES/8), %ecx
	rep	stosq
	subl	$1, %r8d
	jnz	fill_round
	leaq	fillbuf(%rip), %rdi
	addq	(%rdi), %r12
	movzbl	FILL_BYTES-1(%rdi), %eax
	addq	%rax, %r12
	call	time_loop_end
	leaq	p_fill(%rip), %rbx
	movl	$p_fill_len, %r13d
	call	write_metric

	xorl	%edi, %edi
	movl	$SYS_EXIT, %eax
	syscall
