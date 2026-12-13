	.file	"lyn_lex_hello.c"
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"examples/hello.lyn"
.LC1:
	.string	"rb"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC2:
	.string	"lyn_lex_hello: open %s failed\n"
	.section	.rodata.str1.1
.LC3:
	.string	"module"
.LC4:
	.string	"Module"
.LC5:
	.string	"fn"
.LC6:
	.string	"Fn"
.LC7:
	.string	"let"
.LC8:
	.string	"Let"
.LC9:
	.string	"Ident"
.LC10:
	.string	"Str"
.LC11:
	.string	"LParen"
.LC12:
	.string	"RParen"
.LC13:
	.string	"LBrace"
.LC14:
	.string	"RBrace"
.LC15:
	.string	"Arrow"
.LC16:
	.string	"Minus"
.LC17:
	.string	"Bang"
.LC18:
	.string	"Eq"
	.section	.rodata.str1.8
	.align 8
.LC19:
	.string	"lyn_lex_hello: bad char 0x%02x at %zu\n"
	.section	.rodata.str1.1
.LC20:
	.string	"Eof"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB14:
	.cfi_startproc
	subq	$136, %rsp
	.cfi_def_cfa_offset 144
	movq	%rbp, 96(%rsp)
	.cfi_offset 6, -48
	leaq	.LC0(%rip), %rbp
	movq	%rbx, 88(%rsp)
	movq	%fs:40, %rax
	movq	%rax, 72(%rsp)
	xorl	%eax, %eax
	cmpl	$1, %edi
	.cfi_offset 3, -56
	jle	.L2
	movq	8(%rsi), %rbp
.L2:
	leaq	.LC1(%rip), %rsi
	movq	%rbp, %rdi
	call	fopen@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.L80
	xorl	%esi, %esi
	movl	$2, %edx
	movq	%rax, %rdi
	movq	%r13, 112(%rsp)
	.cfi_offset 13, -32
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	xorl	%edx, %edx
	xorl	%esi, %esi
	movq	%rbx, %rdi
	movq	%rax, %r13
	call	fseek@PLT
	testq	%r13, %r13
	js	.L81
	leaq	1(%r13), %rdi
	movq	%r15, 128(%rsp)
	.cfi_offset 15, -16
	call	malloc@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L77
	movq	%rbx, %rcx
	movq	%r13, %rdx
	movl	$1, %esi
	movq	%rax, %rdi
	call	fread@PLT
	cmpq	%rax, %r13
	jne	.L82
	movb	$0, (%r15,%r13)
	movq	%rbx, %rdi
	call	fclose@PLT
	testq	%r13, %r13
	je	.L9
	movq	%r12, 104(%rsp)
	xorl	%ebx, %ebx
	.cfi_offset 12, -40
	leaq	.L40(%rip), %r12
	movq	%r14, 120(%rsp)
	.cfi_offset 14, -24
	call	__ctype_b_loc@PLT
	movq	(%rax), %rdx
	movq	%rax, %rbp
	.p2align 4
	.p2align 3
.L48:
	leaq	(%r15,%rbx), %rsi
	movzbl	(%rsi), %ecx
	movq	%rcx, %rax
	movzwl	(%rdx,%rcx,2), %ecx
	testb	$32, %ch
	jne	.L78
	cmpb	$47, %al
	je	.L83
	movzbl	%al, %edi
	andb	$4, %ch
	jne	.L56
	cmpl	$95, %edi
	jne	.L21
.L56:
	leaq	1(%rbx), %r14
	cmpq	%r13, %r14
	jnb	.L13
	.p2align 4
	.p2align 3
.L24:
	movzbl	(%r15,%r14), %ecx
	testb	$8, (%rdx,%rcx,2)
	jne	.L57
	cmpb	$95, %cl
	je	.L57
.L13:
	movq	%r14, %rax
	movl	$63, %edx
	movq	%rsp, %rdi
	subq	%rbx, %rax
	cmpq	%rdx, %rax
	cmova	%rdx, %rax
	movl	%eax, %ecx
	rep movsb
	leaq	.LC3(%rip), %rsi
	movq	%rsp, %rdi
	movb	$0, (%rsp,%rax)
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L84
	leaq	.LC5(%rip), %rsi
	movq	%rsp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L85
	leaq	.LC7(%rip), %rsi
	movq	%rsp, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L86
	leaq	.LC9(%rip), %rdi
	call	puts@PLT
	jmp	.L10
.L82:
	.cfi_restore 12
	.cfi_restore 14
	movq	%r15, %rdi
	call	free@PLT
.L77:
	movq	%rbx, %rdi
	call	fclose@PLT
	movq	112(%rsp), %r13
	.cfi_restore 13
	movq	128(%rsp), %r15
	.cfi_restore 15
.L4:
	movl	$1, %eax
.L1:
	movq	72(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L87
	movq	88(%rsp), %rbx
	movq	96(%rsp), %rbp
	addq	$136, %rsp
	.cfi_def_cfa_offset 8
	ret
	.p2align 4,,10
	.p2align 3
.L57:
	.cfi_def_cfa_offset 144
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	addq	$1, %r14
	cmpq	%r14, %r13
	jne	.L24
	jmp	.L13
.L43:
	leaq	.LC11(%rip), %rdi
	call	puts@PLT
	.p2align 4
	.p2align 3
.L78:
	leaq	1(%rbx), %r14
.L10:
	movq	%r14, %rbx
.L29:
	cmpq	%r13, %rbx
	jnb	.L76
	movq	0(%rbp), %rdx
	jmp	.L48
	.p2align 4,,10
	.p2align 3
.L21:
	cmpb	$34, %al
	je	.L88
	cmpb	$61, %al
	jg	.L37
	cmpb	$32, %al
	jle	.L14
	subl	$33, %eax
	cmpb	$28, %al
	ja	.L14
	movzbl	%al, %eax
	movslq	(%r12,%rax,4), %rax
	addq	%r12, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L40:
	.long	.L44-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L43-.L40
	.long	.L42-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L41-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L14-.L40
	.long	.L39-.L40
	.section	.text.startup
	.p2align 4,,10
	.p2align 3
.L83:
	leaq	1(%rbx), %r14
	cmpq	%r13, %r14
	jb	.L12
	andb	$4, %ch
	jne	.L13
.L20:
	movl	$47, %edi
.L14:
	movl	%edi, %edx
	movq	stderr(%rip), %rdi
	movq	%rbx, %rcx
	xorl	%eax, %eax
	leaq	.LC19(%rip), %rsi
	call	fprintf@PLT
	movq	%r15, %rdi
	call	free@PLT
	movq	104(%rsp), %r12
	.cfi_remember_state
	.cfi_restore 12
	movq	112(%rsp), %r13
	.cfi_restore 13
	movl	$2, %eax
	movq	120(%rsp), %r14
	.cfi_restore 14
	movq	128(%rsp), %r15
	.cfi_restore 15
	jmp	.L1
.L37:
	.cfi_restore_state
	cmpb	$123, %al
	je	.L45
	cmpb	$125, %al
	jne	.L14
	leaq	.LC14(%rip), %rdi
	leaq	1(%rbx), %r14
	call	puts@PLT
	jmp	.L10
.L12:
	cmpb	$47, 1(%r15,%rbx)
	je	.L15
	andb	$4, %ch
	jne	.L24
	jmp	.L20
	.p2align 4
.L89:
	cmpb	$10, (%r15,%rbx)
	je	.L48
	addq	$1, %rbx
.L15:
	cmpq	%r13, %rbx
	jb	.L89
.L76:
	movq	104(%rsp), %r12
	.cfi_restore 12
	movq	120(%rsp), %r14
	.cfi_restore 14
.L9:
	leaq	.LC20(%rip), %rdi
	call	puts@PLT
	movq	%r15, %rdi
	call	free@PLT
	movq	112(%rsp), %r13
	.cfi_restore 13
	movq	128(%rsp), %r15
	.cfi_restore 15
	xorl	%eax, %eax
	jmp	.L1
.L81:
	.cfi_offset 13, -32
	movq	%rbx, %rdi
	call	fclose@PLT
	movq	112(%rsp), %r13
	.cfi_restore 13
	jmp	.L4
.L45:
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	leaq	.LC13(%rip), %rdi
	leaq	1(%rbx), %r14
	call	puts@PLT
	jmp	.L10
.L85:
	leaq	.LC6(%rip), %rdi
	call	puts@PLT
	jmp	.L10
.L39:
	leaq	.LC18(%rip), %rdi
	leaq	1(%rbx), %r14
	call	puts@PLT
	jmp	.L10
.L41:
	leaq	1(%rbx), %r14
	cmpq	%r13, %r14
	jnb	.L47
	cmpb	$62, 1(%r15,%rbx)
	je	.L90
.L47:
	leaq	.LC16(%rip), %rdi
	call	puts@PLT
	jmp	.L10
.L42:
	leaq	.LC12(%rip), %rdi
	leaq	1(%rbx), %r14
	call	puts@PLT
	jmp	.L10
.L44:
	leaq	.LC17(%rip), %rdi
	leaq	1(%rbx), %r14
	call	puts@PLT
	jmp	.L10
.L88:
	addq	$1, %rbx
	cmpq	%r13, %rbx
	jb	.L31
	jmp	.L72
	.p2align 4,,10
	.p2align 3
.L54:
	movq	%rdx, %rbx
.L33:
	cmpq	%r13, %rbx
	jnb	.L34
.L31:
	movzbl	(%r15,%rbx), %eax
	cmpb	$34, %al
	je	.L91
	leaq	1(%rbx), %rdx
	cmpb	$92, %al
	jne	.L54
	cmpq	%r13, %rdx
	jnb	.L55
	addq	$2, %rbx
	jmp	.L33
.L55:
	movq	%rdx, %rbx
.L34:
	leaq	.LC10(%rip), %rdi
	call	puts@PLT
	jmp	.L29
.L84:
	leaq	.LC4(%rip), %rdi
	call	puts@PLT
	jmp	.L10
.L91:
	cmpq	%r13, %rbx
	jnb	.L72
	addq	$1, %rbx
	jmp	.L34
.L86:
	leaq	.LC8(%rip), %rdi
	call	puts@PLT
	jmp	.L10
.L90:
	leaq	.LC15(%rip), %rdi
	addq	$2, %rbx
	call	puts@PLT
	jmp	.L29
.L72:
	leaq	.LC10(%rip), %rdi
	call	puts@PLT
	movq	104(%rsp), %r12
	.cfi_restore 12
	movq	120(%rsp), %r14
	.cfi_restore 14
	jmp	.L9
.L87:
	.cfi_restore 13
	.cfi_restore 15
	movq	%r12, 104(%rsp)
	movq	%r13, 112(%rsp)
	movq	%r14, 120(%rsp)
	movq	%r15, 128(%rsp)
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 14, -24
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L80:
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 14
	.cfi_restore 15
	movq	stderr(%rip), %rdi
	movq	%rbp, %rdx
	leaq	.LC2(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.L4
	.cfi_endproc
.LFE14:
	.size	main, .-main
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
