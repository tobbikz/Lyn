	.file	"lyn_kernels_bench.c"
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"add"
.LC1:
	.string	"mul"
.LC2:
	.string	"sub"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC3:
	.string	"kernel=%s ns=%llu acc=%lld iters=%llu\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB4:
	.cfi_startproc
	pushq	%r13
	.cfi_def_cfa_offset 16
	.cfi_offset 13, -16
	pushq	%r12
	.cfi_def_cfa_offset 24
	.cfi_offset 12, -24
	pushq	%rbp
	.cfi_def_cfa_offset 32
	.cfi_offset 6, -32
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset 3, -40
	subq	$56, %rsp
	.cfi_def_cfa_offset 96
	movq	%fs:40, %rax
	movq	%rax, 40(%rsp)
	xorl	%eax, %eax
	cmpl	$1, %edi
	jle	.L2
	movq	8(%rsi), %r13
	leaq	16(%rsp), %r12
	xorl	%ecx, %ecx
	movl	$1, %edi
	movq	%r12, %rsi
	movq	%rcx, 8(%rsp)
	call	clock_gettime@PLT
	leaq	.LC1(%rip), %rsi
	movq	%r13, %rdi
	imulq	$1000000000, 16(%rsp), %rbp
	addq	24(%rsp), %rbp
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L3
	movq	$1, 8(%rsp)
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L7:
	movq	%rbx, %rsi
	movq	8(%rsp), %rdi
	andl	$3, %esi
	addq	$1, %rsi
	call	lyn_kernel_i64_mul@PLT
	movq	%rax, 8(%rsp)
	testl	$4095, %ebx
	jne	.L4
	movq	8(%rsp), %rax
	addq	$1, %rbx
	movzwl	%ax, %eax
	orq	$1, %rax
	movq	%rax, 8(%rsp)
	jmp	.L7
	.p2align 4,,10
	.p2align 3
.L4:
	addq	$1, %rbx
	cmpq	$2000000, %rbx
	jne	.L7
.L10:
	movq	%r12, %rsi
	movl	$1, %edi
	call	clock_gettime@PLT
	movq	8(%rsp), %rcx
	xorl	%eax, %eax
	movq	%r13, %rsi
	imulq	$1000000000, 16(%rsp), %rdx
	addq	24(%rsp), %rdx
	movl	$2000000, %r8d
	subq	%rbp, %rdx
	leaq	.LC3(%rip), %rdi
	call	printf@PLT
	movq	40(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L21
	addq	$56, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 40
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%rbp
	.cfi_def_cfa_offset 24
	popq	%r12
	.cfi_def_cfa_offset 16
	popq	%r13
	.cfi_def_cfa_offset 8
	ret
.L2:
	.cfi_restore_state
	leaq	16(%rsp), %r12
	xorl	%eax, %eax
	movl	$1, %edi
	movq	%r12, %rsi
	movq	%rax, 8(%rsp)
	leaq	.LC0(%rip), %r13
	call	clock_gettime@PLT
	imulq	$1000000000, 16(%rsp), %rbp
	addq	24(%rsp), %rbp
.L8:
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L11:
	movq	%rbx, %rsi
	movq	8(%rsp), %rdi
	addq	$1, %rbx
	andl	$7, %esi
	call	lyn_kernel_i64_add@PLT
	movq	%rax, 8(%rsp)
	cmpq	$2000000, %rbx
	jne	.L11
	jmp	.L10
.L3:
	leaq	.LC2(%rip), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L8
	xorl	%edx, %edx
	xorl	%ebx, %ebx
	movq	%rdx, 8(%rsp)
	.p2align 4
	.p2align 3
.L9:
	movq	%rbx, %rsi
	movq	8(%rsp), %rdi
	addq	$1, %rbx
	andl	$7, %esi
	call	lyn_kernel_i64_sub@PLT
	movq	%rax, 8(%rsp)
	cmpq	$2000000, %rbx
	jne	.L9
	jmp	.L10
.L21:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE4:
	.size	main, .-main
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
