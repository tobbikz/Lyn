	.file	"lyn_run_hello.c"
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"lyn_run_hello: %s\n"
	.text
	.p2align 4
	.type	die, @function
die:
.LFB8:
	.cfi_startproc
	subq	$8, %rsp
	.cfi_def_cfa_offset 16
	movq	%rdi, %rdx
	movq	stderr(%rip), %rdi
	xorl	%eax, %eax
	leaq	.LC0(%rip), %rsi
	call	fprintf@PLT
	movl	$2, %edi
	call	exit@PLT
	.cfi_endproc
.LFE8:
	.size	die, .-die
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC1:
	.string	"usage: lyn_run_hello <ast.txt>\n"
	.section	.rodata.str1.1
.LC2:
	.string	"r"
.LC3:
	.string	"open"
.LC4:
	.string	"kind "
.LC5:
	.string	"%s"
.LC6:
	.string	"ret "
.LC7:
	.string	"effect "
.LC8:
	.string	"Unit"
.LC9:
	.string	"ret"
.LC10:
	.string	"effect"
.LC11:
	.string	"stack"
.LC12:
	.string	"str "
.LC13:
	.string	"let "
.LC14:
	.string	"arg "
.LC15:
	.string	"call "
.LC16:
	.string	"print"
.LC17:
	.string	"call"
.LC18:
	.string	"unbound"
.LC19:
	.string	"label "
.LC20:
	.string	"too many labels"
.LC21:
	.string	"module "
.LC22:
	.string	"params 0"
.LC23:
	.string	"end"
.LC24:
	.string	"push "
.LC25:
	.string	"overflow"
.LC26:
	.string	"load "
.LC27:
	.string	"unbound load"
.LC28:
	.string	"store "
.LC29:
	.string	"under"
.LC30:
	.string	"locals"
.LC31:
	.string	"op "
.LC32:
	.string	"wrapping_mul"
.LC33:
	.string	"wrapping_add"
.LC34:
	.string	"wrapping_sub"
.LC35:
	.string	"op"
.LC36:
	.string	"cmp_lt"
.LC37:
	.string	"cmp_eq"
.LC38:
	.string	"cmp_gt"
.LC39:
	.string	"jz "
.LC40:
	.string	"label"
.LC41:
	.string	"jmp "
.LC42:
	.string	"call print_str"
.LC43:
	.string	"call str_int"
.LC44:
	.string	"call print"
.LC45:
	.string	"%ld\n"
.LC46:
	.string	"bad insn"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB9:
	.cfi_startproc
	subq	$7080, %rsp
	.cfi_def_cfa_offset 7088
	movq	%r14, 7064(%rsp)
	movq	%fs:40, %rax
	movq	%rax, 7016(%rsp)
	xorl	%eax, %eax
	cmpl	$1, %edi
	.cfi_offset 14, -24
	jle	.L151
	movq	8(%rsi), %rdi
	leaq	.LC2(%rip), %rsi
	movq	%rbp, 7040(%rsp)
	movq	%rbx, 7032(%rsp)
	movq	%r12, 7048(%rsp)
	movq	%r13, 7056(%rsp)
	movq	%r15, 7072(%rsp)
	.cfi_offset 6, -48
	.cfi_offset 3, -56
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 15, -16
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L152
	pxor	%xmm0, %xmm0
	leaq	6752(%rsp), %rbx
	movaps	%xmm0, 5920(%rsp)
	movaps	%xmm0, 5936(%rsp)
	movaps	%xmm0, 5952(%rsp)
	movaps	%xmm0, 5968(%rsp)
	movaps	%xmm0, 5984(%rsp)
	movaps	%xmm0, 6000(%rsp)
	movaps	%xmm0, 6016(%rsp)
	movaps	%xmm0, 6032(%rsp)
	movaps	%xmm0, 6048(%rsp)
	movaps	%xmm0, 6064(%rsp)
	movaps	%xmm0, 6080(%rsp)
	movaps	%xmm0, 6096(%rsp)
	movaps	%xmm0, 6112(%rsp)
	movaps	%xmm0, 6128(%rsp)
	movaps	%xmm0, 6144(%rsp)
	movaps	%xmm0, 6160(%rsp)
	movaps	%xmm0, 6176(%rsp)
	movaps	%xmm0, 6192(%rsp)
	movaps	%xmm0, 6208(%rsp)
	movaps	%xmm0, 6224(%rsp)
	.p2align 4
	.p2align 3
.L8:
	movq	%rbp, %rdx
	movl	$256, %esi
	movq	%rbx, %rdi
	call	fgets@PLT
	testq	%rax, %rax
	je	.L153
	movq	%rbx, %rdi
	call	strlen@PLT
	testq	%rax, %rax
	je	.L9
	movl	$1, %ecx
	leaq	6751(%rsp,%rax), %rax
	subq	%rbx, %rcx
	jmp	.L10
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L13:
	movb	$0, (%rax)
	movq	%rcx, %rdi
	subq	$1, %rax
	addq	%rax, %rdi
	je	.L9
.L10:
	movzbl	(%rax), %edx
	cmpb	$10, %dl
	je	.L13
	cmpb	$13, %dl
	je	.L13
.L9:
	movl	$5, %edx
	leaq	.LC4(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L154
	movl	$4, %edx
	leaq	.LC6(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L155
	movl	$7, %edx
	leaq	.LC7(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L8
	leaq	6759(%rsp), %rcx
	leaq	6112(%rsp), %rdi
	movl	$128, %esi
	leaq	.LC5(%rip), %rdx
	call	snprintf@PLT
	jmp	.L8
	.p2align 4,,10
	.p2align 3
.L154:
	leaq	6757(%rsp), %rcx
	leaq	5920(%rsp), %rdi
	movl	$64, %esi
	xorl	%eax, %eax
	leaq	.LC5(%rip), %rdx
	call	snprintf@PLT
	jmp	.L8
.L155:
	leaq	6756(%rsp), %rcx
	leaq	.LC5(%rip), %rdx
	movl	$128, %esi
	leaq	5984(%rsp), %rdi
	call	snprintf@PLT
	jmp	.L8
.L153:
	leaq	.LC8(%rip), %rsi
	leaq	5984(%rsp), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L156
	cmpb	$105, 6112(%rsp)
	jne	.L87
	cmpb	$111, 6113(%rsp)
	je	.L157
.L87:
	leaq	.LC10(%rip), %rdi
	call	die
.L157:
	movzbl	6114(%rsp), %r15d
	testl	%r15d, %r15d
	jne	.L87
	leaq	5920(%rsp), %rdi
	leaq	.LC11(%rip), %rsi
	call	strcmp@PLT
	movq	%rbp, %rdi
	movl	%eax, %r14d
	testl	%eax, %eax
	je	.L20
	leaq	6240(%rsp), %r13
	leaq	6368(%rsp), %r14
	call	rewind@PLT
	movl	%r15d, %eax
	movl	$32, %ecx
	movq	%r13, %rdi
	rep stosl
	movl	$32, %ecx
	movq	%r14, %rdi
	leaq	6624(%rsp), %r12
	rep stosl
	movl	$32, %ecx
	leaq	6496(%rsp), %rdi
	rep stosl
	movl	$32, %ecx
	movq	%r12, %rdi
	rep stosl
	.p2align 4
	.p2align 3
.L21:
	movq	%rbp, %rdx
	movl	$256, %esi
	movq	%rbx, %rdi
	call	fgets@PLT
	testq	%rax, %rax
	je	.L158
	movq	%rbx, %rdi
	call	strlen@PLT
	testq	%rax, %rax
	je	.L22
	movl	$1, %ecx
	leaq	6751(%rsp,%rax), %rax
	subq	%rbx, %rcx
	jmp	.L23
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L26:
	movb	$0, (%rax)
	movq	%rcx, %rdi
	subq	$1, %rax
	addq	%rax, %rdi
	je	.L22
.L23:
	movzbl	(%rax), %edx
	cmpb	$10, %dl
	je	.L26
	cmpb	$13, %dl
	je	.L26
.L22:
	movl	$4, %edx
	leaq	.LC12(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L159
	movl	$4, %edx
	leaq	.LC13(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L160
	movl	$4, %edx
	leaq	.LC14(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L161
	movl	$5, %edx
	leaq	.LC15(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L21
	leaq	6757(%rsp), %rcx
	leaq	.LC5(%rip), %rdx
	movl	$128, %esi
	movq	%r12, %rdi
	call	snprintf@PLT
	jmp	.L21
.L159:
	leaq	6756(%rsp), %rcx
	leaq	.LC5(%rip), %rdx
	movq	%r13, %rdi
	xorl	%eax, %eax
	movl	$128, %esi
	call	snprintf@PLT
	jmp	.L21
.L160:
	leaq	6756(%rsp), %rcx
	leaq	.LC5(%rip), %rdx
	movl	$128, %esi
	movq	%r14, %rdi
	call	snprintf@PLT
	jmp	.L21
.L161:
	leaq	6756(%rsp), %rcx
	leaq	.LC5(%rip), %rdx
	movl	$128, %esi
	leaq	6496(%rsp), %rdi
	call	snprintf@PLT
	jmp	.L21
.L158:
	movq	%rbp, %rdi
	call	fclose@PLT
	leaq	.LC16(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L162
	movq	%r14, %rsi
	leaq	6496(%rsp), %rdi
	call	strcmp@PLT
	movl	%eax, %r14d
	testl	%eax, %eax
	jne	.L163
	movq	%r13, %rdi
	call	puts@PLT
.L150:
	movq	7032(%rsp), %rbx
	.cfi_restore 3
	movq	7040(%rsp), %rbp
	.cfi_restore 6
	movq	7048(%rsp), %r12
	.cfi_restore 12
	movq	7056(%rsp), %r13
	.cfi_restore 13
	movq	7072(%rsp), %r15
	.cfi_restore 15
.L4:
	movq	7016(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L164
	movl	%r14d, %eax
	movq	7064(%rsp), %r14
	addq	$7080, %rsp
	.cfi_def_cfa_offset 8
	ret
.L20:
	.cfi_def_cfa_offset 7088
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 15, -16
	call	rewind@PLT
	xorl	%eax, %eax
	movl	$1, %r13d
	leaq	3360(%rsp), %r12
	movl	%eax, 4(%rsp)
	subq	%rbx, %r13
.L37:
	movq	%rbp, %rdx
	movl	$256, %esi
	movq	%rbx, %rdi
	call	fgets@PLT
	testq	%rax, %rax
	je	.L165
	movq	%rbx, %rdi
	call	strlen@PLT
	testq	%rax, %rax
	je	.L34
	leaq	6751(%rsp,%rax), %rax
	jmp	.L35
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L38:
	movb	$0, (%rax)
	movq	%r13, %rdi
	subq	$1, %rax
	addq	%rax, %rdi
	je	.L34
.L35:
	movzbl	(%rax), %edx
	cmpb	$10, %dl
	je	.L38
	cmpb	$13, %dl
	je	.L38
.L34:
	movl	$6, %edx
	leaq	.LC19(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L37
	cmpl	$64, 4(%rsp)
	je	.L166
	movq	%r12, %rdi
	movl	$32, %esi
	xorl	%eax, %eax
	addq	$40, %r12
	leaq	6758(%rsp), %rcx
	leaq	.LC5(%rip), %rdx
	call	snprintf@PLT
	movq	%rbp, %rdi
	call	ftell@PLT
	addl	$1, 4(%rsp)
	movq	%rax, -8(%r12)
	jmp	.L37
.L165:
	leaq	6624(%rsp), %r12
	movl	$32, %ecx
	xorl	%r13d, %r13d
	xorl	%r15d, %r15d
	movq	%r12, %rdi
	rep stosl
	movq	%rbp, %rdi
	call	rewind@PLT
	.p2align 4
	.p2align 3
.L41:
	movq	%rbp, %rdi
	call	ftell@PLT
	movq	%rbp, %rdx
	movl	$256, %esi
	movq	%rbx, %rdi
	call	fgets@PLT
	testq	%rax, %rax
	je	.L42
	movq	%rbx, %rdi
	call	strlen@PLT
	testq	%rax, %rax
	je	.L43
	movl	$1, %ecx
	leaq	6751(%rsp,%rax), %rax
	subq	%rbx, %rcx
	jmp	.L44
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L47:
	movb	$0, (%rax)
	movq	%rcx, %rsi
	subq	$1, %rax
	addq	%rax, %rsi
	je	.L43
.L44:
	movzbl	(%rax), %edx
	cmpb	$10, %dl
	je	.L47
	cmpb	$13, %dl
	je	.L47
.L43:
	cmpb	$0, 6752(%rsp)
	je	.L41
	movl	$7, %edx
	leaq	.LC21(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L41
	cmpb	$102, (%rbx)
	jne	.L88
	cmpb	$110, 1(%rbx)
	jne	.L88
	cmpb	$32, 2(%rbx)
	je	.L41
	.p2align 4
	.p2align 3
.L88:
	leaq	.LC22(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L41
	movl	$4, %edx
	leaq	.LC6(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L41
	movl	$7, %edx
	leaq	.LC7(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L41
	movl	$5, %edx
	leaq	.LC4(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L41
	leaq	.LC23(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L41
	movl	$6, %edx
	leaq	.LC19(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L41
	movl	$5, %edx
	leaq	.LC24(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L50
	cmpl	$127, %r13d
	jg	.L55
	movl	$10, %edx
	xorl	%esi, %esi
	leaq	6757(%rsp), %rdi
	call	strtoll@PLT
	movq	%rax, %rdx
	movslq	%r13d, %rax
	addl	$1, %r13d
	movq	%rdx, 32(%rsp,%rax,8)
	jmp	.L41
.L42:
	movq	%rbp, %rdi
	call	fclose@PLT
	jmp	.L150
.L50:
	movl	$5, %edx
	leaq	.LC26(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L167
	movl	$6, %edx
	leaq	.LC28(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L168
	movl	$3, %edx
	leaq	.LC31(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L62
	cmpl	$1, %r13d
	jle	.L63
	leal	-1(%r13), %eax
	leaq	.LC32(%rip), %rsi
	movl	%eax, 16(%rsp)
	movq	32(%rsp,%rax,8), %rax
	leaq	6755(%rsp), %rdi
	movq	%rax, 8(%rsp)
	leal	-2(%r13), %eax
	movq	%rax, 24(%rsp)
	movq	32(%rsp,%rax,8), %r13
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L169
	leaq	.LC33(%rip), %rsi
	leaq	6755(%rsp), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L170
	leaq	.LC34(%rip), %rsi
	leaq	6755(%rsp), %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L67
	movq	8(%rsp), %rsi
	movq	%r13, %rdi
	call	lyn_kernel_i64_sub@PLT
.L65:
	movq	24(%rsp), %rcx
	movl	16(%rsp), %r13d
	movq	%rax, 32(%rsp,%rcx,8)
	jmp	.L41
.L168:
	testl	%r13d, %r13d
	jle	.L63
	subl	$1, %r13d
	xorl	%edx, %edx
	movl	%r13d, %eax
	movq	32(%rsp,%rax,8), %rax
	movq	%rax, 16(%rsp)
	jmp	.L59
.L60:
	imulq	$72, %rdx, %rax
	leaq	6758(%rsp), %rsi
	movq	%rdx, 8(%rsp)
	leaq	1056(%rsp,%rax), %rdi
	call	strcmp@PLT
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	je	.L171
	addq	$1, %rdx
.L59:
	cmpl	%edx, %r15d
	jg	.L60
	cmpl	$31, %r15d
	jg	.L172
	movl	%r15d, %r8d
	movl	$64, %esi
	xorl	%eax, %eax
	addl	$1, %r15d
	imulq	$72, %r8, %r8
	leaq	6758(%rsp), %rcx
	leaq	.LC5(%rip), %rdx
	leaq	1056(%rsp,%r8), %rdi
	movq	%r8, 8(%rsp)
	call	snprintf@PLT
	movq	16(%rsp), %rax
	movq	8(%rsp), %r8
	movq	%rax, 1120(%rsp,%r8)
	jmp	.L41
.L151:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movl	$31, %edx
	movq	stderr(%rip), %rcx
	movl	$1, %esi
	leaq	.LC1(%rip), %rdi
	movl	$2, %r14d
	call	fwrite@PLT
	jmp	.L4
.L167:
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 15, -16
	testl	%r15d, %r15d
	je	.L53
	xorl	%edx, %edx
	leaq	6757(%rsp), %rcx
	jmp	.L56
.L54:
	addq	$1, %rdx
	cmpl	%edx, %r15d
	jle	.L53
.L56:
	imulq	$72, %rdx, %rax
	movq	%rcx, %rsi
	movq	%rdx, 16(%rsp)
	movq	%rcx, 8(%rsp)
	leaq	1056(%rsp,%rax), %rdi
	call	strcmp@PLT
	movq	8(%rsp), %rcx
	movq	16(%rsp), %rdx
	testl	%eax, %eax
	jne	.L54
	cmpl	$127, %r13d
	jg	.L55
	movl	%edx, %eax
	movslq	%r13d, %rcx
	addl	$1, %r13d
	imulq	$72, %rax, %rax
	movq	1120(%rsp,%rax), %rax
	movq	%rax, 32(%rsp,%rcx,8)
	jmp	.L41
.L62:
	leaq	.LC36(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L173
	leaq	.LC37(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L69
	cmpl	$1, %r13d
	jle	.L63
	leal	-2(%r13), %edx
	leal	-1(%r13), %eax
	subl	$1, %r13d
	movq	32(%rsp,%rdx,8), %rdi
	movq	32(%rsp,%rax,8), %rsi
	movq	%rdx, 8(%rsp)
	call	lyn_asm_cmp_eq@PLT
	movq	8(%rsp), %rdx
	movq	%rax, 32(%rsp,%rdx,8)
	jmp	.L41
.L173:
	cmpl	$1, %r13d
	jle	.L63
	leal	-2(%r13), %edx
	leal	-1(%r13), %eax
	subl	$1, %r13d
	movq	32(%rsp,%rdx,8), %rdi
	movq	32(%rsp,%rax,8), %rsi
	movq	%rdx, 8(%rsp)
	call	lyn_asm_cmp_lt@PLT
	movq	8(%rsp), %rdx
	movq	%rax, 32(%rsp,%rdx,8)
	jmp	.L41
.L169:
	movq	8(%rsp), %rsi
	movq	%r13, %rdi
	call	lyn_kernel_i64_mul@PLT
	jmp	.L65
.L170:
	movq	8(%rsp), %rsi
	movq	%r13, %rdi
	call	lyn_kernel_i64_add@PLT
	jmp	.L65
.L171:
	movl	%edx, %eax
	movq	16(%rsp), %rcx
	imulq	$72, %rax, %rax
	movq	%rcx, 1120(%rsp,%rax)
	jmp	.L41
.L69:
	leaq	.LC38(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L70
	cmpl	$1, %r13d
	jle	.L63
	leal	-2(%r13), %edx
	leal	-1(%r13), %eax
	subl	$1, %r13d
	movq	32(%rsp,%rdx,8), %rdi
	movq	32(%rsp,%rax,8), %rsi
	movq	%rdx, 8(%rsp)
	call	lyn_asm_cmp_gt@PLT
	movq	8(%rsp), %rdx
	movq	%rax, 32(%rsp,%rdx,8)
	jmp	.L41
.L53:
	leaq	.LC27(%rip), %rdi
	call	die
.L70:
	movl	$3, %edx
	leaq	.LC39(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L71
	testl	%r13d, %r13d
	jle	.L63
	subl	$1, %r13d
	movl	%r13d, %eax
	cmpq	$0, 32(%rsp,%rax,8)
	jne	.L41
	xorl	%edx, %edx
	jmp	.L72
.L73:
	imulq	$40, %rdx, %rax
	leaq	6755(%rsp), %rsi
	movq	%rdx, 8(%rsp)
	leaq	3360(%rsp,%rax), %rdi
	call	strcmp@PLT
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	je	.L149
	addq	$1, %rdx
.L72:
	cmpl	%edx, 4(%rsp)
	jg	.L73
.L77:
	leaq	.LC40(%rip), %rdi
	call	die
.L67:
	leaq	.LC35(%rip), %rdi
	call	die
.L166:
	leaq	.LC20(%rip), %rdi
	call	die
.L149:
	movl	%edx, %eax
	movq	%rbp, %rdi
	xorl	%edx, %edx
	imulq	$40, %rax, %rax
	movq	3392(%rsp,%rax), %rsi
	call	fseek@PLT
	jmp	.L41
.L71:
	movl	$4, %edx
	leaq	.LC41(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L174
	movl	$4, %edx
	leaq	.LC12(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L175
	leaq	.LC42(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L176
	leaq	.LC43(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.L41
	leaq	.LC44(%rip), %rsi
	movq	%rbx, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.L80
	testl	%r13d, %r13d
	jle	.L63
	subl	$1, %r13d
	leaq	.LC45(%rip), %rdi
	movl	%r13d, %eax
	movq	32(%rsp,%rax,8), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L41
.L162:
	leaq	.LC17(%rip), %rdi
	call	die
.L156:
	leaq	.LC9(%rip), %rdi
	call	die
.L55:
	leaq	.LC25(%rip), %rdi
	call	die
.L163:
	leaq	.LC18(%rip), %rdi
	call	die
.L63:
	leaq	.LC29(%rip), %rdi
	call	die
.L152:
	leaq	.LC3(%rip), %rdi
	call	die
.L164:
	.cfi_restore 3
	.cfi_restore 6
	.cfi_restore 12
	.cfi_restore 13
	.cfi_restore 15
	movq	%rbx, 7032(%rsp)
	movq	%rbp, 7040(%rsp)
	movq	%r12, 7048(%rsp)
	movq	%r13, 7056(%rsp)
	movq	%r15, 7072(%rsp)
	.cfi_offset 3, -56
	.cfi_offset 6, -48
	.cfi_offset 12, -40
	.cfi_offset 13, -32
	.cfi_offset 15, -16
	call	__stack_chk_fail@PLT
.L172:
	leaq	.LC30(%rip), %rdi
	call	die
.L80:
	leaq	.LC46(%rip), %rdi
	call	die
.L176:
	movq	%r12, %rdi
	call	puts@PLT
	movb	$0, 6624(%rsp)
	jmp	.L41
.L175:
	leaq	6756(%rsp), %rcx
	leaq	.LC5(%rip), %rdx
	movl	$128, %esi
	movq	%r12, %rdi
	call	snprintf@PLT
	jmp	.L41
.L174:
	xorl	%edx, %edx
	jmp	.L74
.L76:
	imulq	$40, %rdx, %rax
	leaq	6756(%rsp), %rsi
	movq	%rdx, 8(%rsp)
	leaq	3360(%rsp,%rax), %rdi
	call	strcmp@PLT
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	je	.L149
	addq	$1, %rdx
.L74:
	cmpl	%edx, 4(%rsp)
	jg	.L76
	jmp	.L77
	.cfi_endproc
.LFE9:
	.size	main, .-main
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits
