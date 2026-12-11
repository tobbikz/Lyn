	.file	"lyn_host_abi.c"
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	""
	.text
	.p2align 4
	.globl	lyn_print
	.type	lyn_print, @function
lyn_print:
.LFB0:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %rbx
	call	lyn_host_should_stop@PLT
	testl	%eax, %eax
	je	.L5
	popq	%rbx
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L5:
	.cfi_restore_state
	movq	%rbx, %rsi
	leaq	.LC0(%rip), %rdi
	popq	%rbx
	.cfi_def_cfa_offset 8
	jmp	lyn_host_emit_line@PLT
	.cfi_endproc
.LFE0:
	.size	lyn_print, .-lyn_print
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC1:
	.string	"E513: integer overflow in `add`"
	.text
	.p2align 4
	.globl	lyn_int_add
	.type	lyn_int_add, @function
lyn_int_add:
.LFB1:
	.cfi_startproc
	pushq	%r14
	.cfi_def_cfa_offset 16
	.cfi_offset 14, -16
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	movq	%rdi, %rbx
	subq	$24, %rsp
	.cfi_def_cfa_offset 48
	movq	%fs:40, %r14
	movq	%r14, 8(%rsp)
	movq	%rsi, %r14
	call	lyn_host_should_stop@PLT
	testl	%eax, %eax
	je	.L7
.L10:
	xorl	%eax, %eax
.L6:
	movq	8(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L14
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L7:
	.cfi_restore_state
	movq	%rsp, %rdx
	movq	%r14, %rsi
	movq	%rbx, %rdi
	call	lyn_asm_add_ovf@PLT
	testl	%eax, %eax
	movq	(%rsp), %rax
	je	.L6
	leaq	.LC1(%rip), %rdi
	call	lyn_host_set_err@PLT
	jmp	.L10
.L14:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE1:
	.size	lyn_int_add, .-lyn_int_add
	.section	.rodata.str1.8
	.align 8
.LC2:
	.string	"E513: integer overflow in `sub`"
	.text
	.p2align 4
	.globl	lyn_int_sub
	.type	lyn_int_sub, @function
lyn_int_sub:
.LFB2:
	.cfi_startproc
	pushq	%r14
	.cfi_def_cfa_offset 16
	.cfi_offset 14, -16
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	movq	%rdi, %rbx
	subq	$24, %rsp
	.cfi_def_cfa_offset 48
	movq	%fs:40, %r14
	movq	%r14, 8(%rsp)
	movq	%rsi, %r14
	call	lyn_host_should_stop@PLT
	testl	%eax, %eax
	je	.L16
.L19:
	xorl	%eax, %eax
.L15:
	movq	8(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L23
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L16:
	.cfi_restore_state
	movq	%rsp, %rdx
	movq	%r14, %rsi
	movq	%rbx, %rdi
	call	lyn_asm_sub_ovf@PLT
	testl	%eax, %eax
	movq	(%rsp), %rax
	je	.L15
	leaq	.LC2(%rip), %rdi
	call	lyn_host_set_err@PLT
	jmp	.L19
.L23:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE2:
	.size	lyn_int_sub, .-lyn_int_sub
	.section	.rodata.str1.8
	.align 8
.LC3:
	.string	"E513: integer overflow in `mul`"
	.text
	.p2align 4
	.globl	lyn_int_mul
	.type	lyn_int_mul, @function
lyn_int_mul:
.LFB3:
	.cfi_startproc
	pushq	%r14
	.cfi_def_cfa_offset 16
	.cfi_offset 14, -16
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	movq	%rdi, %rbx
	subq	$24, %rsp
	.cfi_def_cfa_offset 48
	movq	%fs:40, %r14
	movq	%r14, 8(%rsp)
	movq	%rsi, %r14
	call	lyn_host_should_stop@PLT
	testl	%eax, %eax
	je	.L25
.L28:
	xorl	%eax, %eax
.L24:
	movq	8(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L32
	addq	$24, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L25:
	.cfi_restore_state
	movq	%rsp, %rdx
	movq	%r14, %rsi
	movq	%rbx, %rdi
	call	lyn_asm_mul_ovf@PLT
	testl	%eax, %eax
	movq	(%rsp), %rax
	je	.L24
	leaq	.LC3(%rip), %rdi
	call	lyn_host_set_err@PLT
	jmp	.L28
.L32:
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE3:
	.size	lyn_int_mul, .-lyn_int_mul
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
