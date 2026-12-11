/* F-LANG-08 — freestanding i64 add microbench (x86_64, no libc).
 * Links with lyn_kernel_i64_add_*.S. Prints: lyn_asm_ns=<n>\n
 * Syscalls: write=1, exit=60, clock_gettime=228
 */
	.global _start
	.extern lyn_kernel_i64_add

	.equ	SYS_WRITE, 1
	.equ	SYS_EXIT, 60
	.equ	SYS_CLOCK_GETTIME, 228
	.equ	CLOCK_MONOTONIC, 1
	.equ	ITERS, 5000000

	.section .bss
	.align 16
t0:
	.space	16
t1:
	.space	16
numbuf:
	.space	32

	.section .rodata
prefix:
	.ascii	"lyn_asm_ns="
	.set	prefix_len, . - prefix
nl:
	.byte	10

	.text
_start:
	/* t0 = clock_gettime */
	movl	$CLOCK_MONOTONIC, %edi
	leaq	t0(%rip), %rsi
	movl	$SYS_CLOCK_GETTIME, %eax
	syscall

	movl	$ITERS, %ebx
	xorl	%r12d, %r12d			/* acc */
1:
	movq	%r12, %rdi
	movl	$1, %esi
	call	lyn_kernel_i64_add
	movq	%rax, %r12
	decl	%ebx
	jnz	1b

	movl	$CLOCK_MONOTONIC, %edi
	leaq	t1(%rip), %rsi
	movl	$SYS_CLOCK_GETTIME, %eax
	syscall

	/* dt_ns = (t1.sec-t0.sec)*1e9 + (t1.nsec-t0.nsec) */
	movq	t1(%rip), %rax			/* sec */
	subq	t0(%rip), %rax
	imulq	$1000000000, %rax, %rax
	movq	t1+8(%rip), %rcx		/* nsec */
	subq	t0+8(%rip), %rcx
	addq	%rcx, %rax			/* %rax = dt_ns */
	movq	%rax, %r15			/* save dt (write clobbers rax) */

	/* print prefix */
	movl	$1, %edi
	leaq	prefix(%rip), %rsi
	movl	$prefix_len, %edx
	movl	$SYS_WRITE, %eax
	syscall

	/* itoa unsigned → numbuf, write */
	movq	%r15, %rdi
	call	u64_to_dec
	/* %rsi=ptr %rdx=len */
	movl	$1, %edi
	movl	$SYS_WRITE, %eax
	syscall
	movl	$1, %edi
	leaq	nl(%rip), %rsi
	movl	$1, %edx
	movl	$SYS_WRITE, %eax
	syscall

	xorl	%edi, %edi
	movl	$SYS_EXIT, %eax
	syscall

/* u64_to_dec: rdi=value → rsi=ptr, rdx=len (in numbuf) */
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
