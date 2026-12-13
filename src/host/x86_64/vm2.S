# LYNBC002 interpreter: multi-fn CALL/RET + str_int.
	.text
	.globl	bc_run_v2
	.type	bc_run_v2, @function
bc_run_v2:
	pushq	%rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8200, %rsp
	# 6 pushes + 8200: keep 16-byte align (8200%16==8)
	movq	%rdi, %r12
	leaq	.Lv2rb(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.Lv2open
	movq	%rax, %rbx
	leaq	64(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$8, %edx
	movl	$1, %esi
	call	fread@PLT
	leaq	72(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fread@PLT
	movl	72(%rsp), %r13d
	movl	%r13d, %edi
	movl	$8, %esi
	call	calloc@PLT
	movq	%rax, 80(%rsp)
	xorl	%ebp, %ebp
	testl	%r13d, %r13d
	je	.Lv2s0
.Lv2s:
	leaq	76(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fread@PLT
	movl	76(%rsp), %r14d
	leal	1(%r14), %edi
	movl	$1, %esi
	call	calloc@PLT
	movq	80(%rsp), %rdx
	movq	%rax, (%rdx,%rbp,8)
	movq	%rax, %rdi
	movl	%r14d, %edx
	movq	%rbx, %rcx
	movl	$1, %esi
	call	fread@PLT
	addl	$1, %ebp
	cmpl	%r13d, %ebp
	jb	.Lv2s
.Lv2s0:
	leaq	88(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fread@PLT
	movl	88(%rsp), %r13d
	movl	%r13d, %edi
	movl	$24, %esi
	call	calloc@PLT
	movq	%rax, 96(%rsp)
	xorl	%ebp, %ebp
.Lv2f:
	cmpl	%r13d, %ebp
	jge	.Lv2f0
	leaq	16(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fread@PLT
	leaq	20(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fread@PLT
	movl	20(%rsp), %edi
	movl	$1, %esi
	call	calloc@PLT
	movq	96(%rsp), %rdx
	movslq	%ebp, %rcx
	imulq	$24, %rcx, %rcx
	addq	%rdx, %rcx
	movl	16(%rsp), %edx
	movl	%edx, (%rcx)
	movl	20(%rsp), %edx
	movl	%edx, 4(%rcx)
	movq	%rax, 8(%rcx)
	movq	%rax, %rdi
	movl	20(%rsp), %edx
	movq	%rbx, %rcx
	movl	$1, %esi
	call	fread@PLT
	addl	$1, %ebp
	jmp	.Lv2f
.Lv2f0:
	leaq	24(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	fread@PLT
	movq	%rbx, %rdi
	call	fclose@PLT
	movl	$64, %edi
	movl	$2640, %esi
	call	calloc@PLT
	movq	%rax, 112(%rsp)
	movl	$0, 120(%rsp)
	leaq	256(%rsp), %rdi
	movl	$2560, %edx
	xorl	%esi, %esi
	call	memset@PLT
	leaq	2816(%rsp), %rdi
	movl	$5120, %edx
	xorl	%esi, %esi
	call	memset@PLT
	movl	24(%rsp), %eax
	movq	96(%rsp), %rdx
	movslq	%eax, %rcx
	imulq	$24, %rcx, %rcx
	addq	%rdx, %rcx
	movq	8(%rcx), %r14
	movl	4(%rcx), %r13d
	addq	%r14, %r13
	movq	%r14, %rax
	xorl	%ebx, %ebx
.Lv2loop:
	cmpq	%r13, %rax
	jae	.Lv2halt
	movzbl	(%rax), %ecx
	leaq	1(%rax), %r15
	cmpb	$22, %cl
	ja	.Lv2bad
	movzbl	%cl, %edx
	leaq	.Lv2jt(%rip), %rbp
	movslq	(%rbp,%rdx,4), %rdx
	addq	%rbp, %rdx
	jmp	*%rdx

.Lv2halt:
	addq	$8200, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret

.Lv2open:
	leaq	.Lv2eopen(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Lv2bad:
	leaq	.Lv2ebad(%rip), %rdi
	xorl	%eax, %eax
	call	die

.Lv2op0:
	movq	%r15, %rax
	jmp	.Lv2halt

.Lv2rd8:
	xorl	%edx, %edx
	xorl	%edi, %edi
.Lv2rd8l:
	movzbl	(%r15,%rdx), %esi
	leal	0(,%rdx,8), %ecx
	addq	$1, %rdx
	salq	%cl, %rsi
	orq	%rsi, %rdi
	cmpq	$8, %rdx
	jne	.Lv2rd8l
	addq	$8, %r15
	ret

.Lv2op1:
	call	.Lv2rd8
	movslq	%ebx, %rdx
	pxor	%xmm0, %xmm0
	addl	$1, %ebx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$1, 2816(%rsp,%rdx,8)
	movq	%rdi, 2824(%rsp,%rdx,8)
	movl	$0, 2848(%rsp,%rdx,8)
	movups	%xmm0, 2832(%rsp,%rdx,8)
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2op2:
	call	.Lv2rd8
	movq	80(%rsp), %rdx
	movq	(%rdx,%rdi,8), %rcx
	movslq	%ebx, %rdx
	addl	$1, %ebx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$2, 2816(%rsp,%rdx,8)
	movq	$0, 2824(%rsp,%rdx,8)
	movq	%rcx, 2832(%rsp,%rdx,8)
	movq	$0, 2840(%rsp,%rdx,8)
	movl	$0, 2848(%rsp,%rdx,8)
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2bin:
	leal	-1(%rbx), %edx
	subl	$2, %ebx
	movslq	%edx, %rax
	movslq	%ebx, %r8
	leaq	(%rax,%rax,4), %rax
	# +8: this helper is reached by call, so rsp is 8 below the VM frame
	movq	2832(%rsp,%rax,8), %rsi
	leaq	(%r8,%r8,4), %rax
	movq	2832(%rsp,%rax,8), %rax
	ret

.Lv2op3:
	movb	%cl, 28(%rsp)
	call	.Lv2bin
	cmpb	$3, 28(%rsp)
	je	.Lv2add
	cmpb	$4, 28(%rsp)
	je	.Lv2sub
	cmpb	$5, 28(%rsp)
	je	.Lv2mul
	testq	%rsi, %rsi
	je	.Lv2div0
	cqto
	idivq	%rsi
	movq	%rax, %rsi
	jmp	.Lv2ipush
.Lv2add:
	addq	%rax, %rsi
	jmp	.Lv2ipush
.Lv2sub:
	subq	%rsi, %rax
	movq	%rax, %rsi
	jmp	.Lv2ipush
.Lv2mul:
	imulq	%rax, %rsi
	jmp	.Lv2ipush
.Lv2div0:
	xorl	%esi, %esi
.Lv2ipush:
	leaq	(%rbx,%rbx,4), %rax
	pxor	%xmm0, %xmm0
	movl	$1, 2816(%rsp,%rax,8)
	movq	%rsi, 2824(%rsp,%rax,8)
	movl	$0, 2848(%rsp,%rax,8)
	movups	%xmm0, 2832(%rsp,%rax,8)
	addl	$1, %ebx
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2op7:
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rdx
	imulq	$40, %rax, %rax
	cmpl	$2, 2816(%rsp,%rdx,8)
	je	.Lv2ps
	movq	2824(%rsp,%rax), %rsi
	leaq	.Lv2lld(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	%r15, %rax
	jmp	.Lv2loop
.Lv2ps:
	movq	2832(%rsp,%rax), %rdi
	call	puts@PLT
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2op8:
	leal	-1(%rbx), %edx
	subl	$2, %ebx
	movslq	%edx, %rax
	movslq	%ebx, %rdx
	movl	%edx, 32(%rsp)
	leaq	(%rdx,%rdx,4), %rdx
	leaq	(%rax,%rax,4), %rax
	movq	2832(%rsp,%rdx,8), %rdi
	movq	2832(%rsp,%rax,8), %rsi
	call	acat
	movl	32(%rsp), %edx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$2, 2816(%rsp,%rdx,8)
	movq	%rax, 2832(%rsp,%rdx,8)
	addl	$1, %ebx
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2op9:
	call	.Lv2rd8
	leaq	(%r14,%rdi), %rax
	jmp	.Lv2loop
	# jmp target is absolute offset from code base (same as v1)

.Lv2op10:
	call	.Lv2rd8
	subl	$1, %ebx
	movslq	%ebx, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	cmpq	$0, 2824(%rsp,%rdx,8)
	jne	.Lv2op10n
	leaq	(%r14,%rdi), %rax
	jmp	.Lv2loop
.Lv2op10n:
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2cmp:
	movb	%cl, 28(%rsp)
	call	.Lv2bin
	xorl	%edi, %edi
	cmpb	$11, 28(%rsp)
	je	.Lv2ceq
	cmpb	$12, 28(%rsp)
	je	.Lv2cne
	cmpb	$13, 28(%rsp)
	je	.Lv2clt
	cmpb	$14, 28(%rsp)
	je	.Lv2cgt
	cmpb	$15, 28(%rsp)
	je	.Lv2cle
	cmpq	%rsi, %rax
	setge	%dil
	movzbl	%dil, %esi
	jmp	.Lv2ipush
.Lv2ceq:
	cmpq	%rsi, %rax
	sete	%dil
	movzbl	%dil, %esi
	jmp	.Lv2ipush
.Lv2cne:
	cmpq	%rsi, %rax
	setne	%dil
	movzbl	%dil, %esi
	jmp	.Lv2ipush
.Lv2clt:
	cmpq	%rsi, %rax
	setl	%dil
	movzbl	%dil, %esi
	jmp	.Lv2ipush
.Lv2cgt:
	cmpq	%rsi, %rax
	setg	%dil
	movzbl	%dil, %esi
	jmp	.Lv2ipush
.Lv2cle:
	cmpq	%rsi, %rax
	setle	%dil
	movzbl	%dil, %esi
	jmp	.Lv2ipush

.Lv2op17:
	call	.Lv2rd8
	leaq	(%rdi,%rdi,4), %rdi
	movslq	%ebx, %rdx
	addl	$1, %ebx
	movdqu	256(%rsp,%rdi,8), %xmm0
	leaq	(%rdx,%rdx,4), %rsi
	movq	288(%rsp,%rdi,8), %rcx
	movups	%xmm0, 2816(%rsp,%rsi,8)
	movdqu	272(%rsp,%rdi,8), %xmm0
	movq	%rcx, 2848(%rsp,%rsi,8)
	movups	%xmm0, 2832(%rsp,%rsi,8)
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2op18:
	call	.Lv2rd8
	subl	$1, %ebx
	movslq	%ebx, %rcx
	leaq	(%rcx,%rcx,4), %rsi
	leaq	(%rdi,%rdi,4), %rdi
	movdqu	2816(%rsp,%rsi,8), %xmm0
	movq	2848(%rsp,%rsi,8), %rcx
	movups	%xmm0, 256(%rsp,%rdi,8)
	movdqu	2832(%rsp,%rsi,8), %xmm0
	movq	%rcx, 288(%rsp,%rdi,8)
	movups	%xmm0, 272(%rsp,%rdi,8)
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2op19:
	testl	%ebx, %ebx
	jle	.Lv2p0
	subl	$1, %ebx
.Lv2p0:
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2op20:
	subl	$1, %ebx
	movslq	%ebx, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	movq	2824(%rsp,%rdx,8), %rsi
	leaq	128(%rsp), %rdi
	movl	$32, %edx
	leaq	.Lv2itoa(%rip), %rcx
	xorl	%eax, %eax
	# snprintf(buf,32,"%lld", n) — SysV: rdi,rsi,rdx,rcx
	movq	%rsi, %rcx
	leaq	.Lv2itoa(%rip), %rdx
	movl	$32, %esi
	leaq	128(%rsp), %rdi
	call	snprintf@PLT
	leaq	128(%rsp), %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	movq	%rax, 160(%rsp)
	call	malloc@PLT
	movq	%rax, %rdi
	leaq	128(%rsp), %rsi
	call	strcpy@PLT
	movslq	%ebx, %rdx
	addl	$1, %ebx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$2, 2816(%rsp,%rdx,8)
	movq	$0, 2824(%rsp,%rdx,8)
	movq	%rax, 2832(%rsp,%rdx,8)
	movq	$0, 2840(%rsp,%rdx,8)
	movl	$0, 2848(%rsp,%rdx,8)
	movq	%r15, %rax
	jmp	.Lv2loop

.Lv2op21:
	call	.Lv2rd8
	movq	%rdi, 168(%rsp)
	call	.Lv2rd8
	movq	%rdi, 176(%rsp)
	movl	120(%rsp), %eax
	cmpl	$63, %eax
	jge	.Lv2bad
	movq	112(%rsp), %rdx
	movslq	%eax, %rcx
	imulq	$2640, %rcx, %rcx
	addq	%rdx, %rcx
	movq	%r14, (%rcx)
	movq	%r13, 8(%rcx)
	movq	%r15, 16(%rcx)
	movq	%rcx, 184(%rsp)
	leaq	256(%rsp), %rsi
	leaq	32(%rcx), %rdi
	movl	$2560, %edx
	call	memcpy@PLT
	addl	$1, 120(%rsp)
	# pop args into locals 0..nargs-1
	movq	176(%rsp), %r8
	movl	%r8d, %r9d
	subl	%r9d, %ebx
	xorl	%ebp, %ebp
.Lv2arg:
	cmpl	%r9d, %ebp
	jge	.Lv2arg0
	movslq	%ebx, %rax
	addl	%ebp, %eax
	leaq	(%rax,%rax,4), %rsi
	movslq	%ebp, %rdi
	leaq	(%rdi,%rdi,4), %rdi
	movdqu	2816(%rsp,%rsi,8), %xmm0
	movq	2848(%rsp,%rsi,8), %rcx
	movups	%xmm0, 256(%rsp,%rdi,8)
	movdqu	2832(%rsp,%rsi,8), %xmm0
	movq	%rcx, 288(%rsp,%rdi,8)
	movups	%xmm0, 272(%rsp,%rdi,8)
	addl	$1, %ebp
	jmp	.Lv2arg
.Lv2arg0:
	movq	184(%rsp), %rcx
	movl	%ebx, 24(%rcx)
	movq	168(%rsp), %rax
	movq	96(%rsp), %rdx
	movslq	%eax, %rcx
	imulq	$24, %rcx, %rcx
	addq	%rdx, %rcx
	movq	8(%rcx), %r14
	movl	4(%rcx), %r13d
	addq	%r14, %r13
	movq	%r14, %rax
	jmp	.Lv2loop

.Lv2op22:
	# ret: TOS is result (or 0)
	testl	%ebx, %ebx
	jle	.Lv2ret0
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rax
	movdqu	2816(%rsp,%rax,8), %xmm0
	movdqu	2832(%rsp,%rax,8), %xmm1
	movq	2848(%rsp,%rax,8), %rdi
	movaps	%xmm0, 192(%rsp)
	movaps	%xmm1, 208(%rsp)
	movq	%rdi, 224(%rsp)
	movl	$1, 232(%rsp)
	jmp	.Lv2ret1
.Lv2ret0:
	movl	$0, 232(%rsp)
.Lv2ret1:
	movl	120(%rsp), %eax
	testl	%eax, %eax
	je	.Lv2halt
	subl	$1, %eax
	movl	%eax, 120(%rsp)
	movq	112(%rsp), %rdx
	movslq	%eax, %rcx
	imulq	$2640, %rcx, %rcx
	addq	%rdx, %rcx
	movq	(%rcx), %r14
	movq	8(%rcx), %r13
	movq	16(%rcx), %r15
	movl	24(%rcx), %ebx
	leaq	32(%rcx), %rsi
	leaq	256(%rsp), %rdi
	movl	$2560, %edx
	call	memcpy@PLT
	cmpl	$0, 232(%rsp)
	je	.Lv2retn
	movslq	%ebx, %rax
	addl	$1, %ebx
	leaq	(%rax,%rax,4), %rax
	movdqa	192(%rsp), %xmm0
	movdqa	208(%rsp), %xmm1
	movq	224(%rsp), %rdx
	movups	%xmm0, 2816(%rsp,%rax,8)
	movups	%xmm1, 2832(%rsp,%rax,8)
	movq	%rdx, 2848(%rsp,%rax,8)
.Lv2retn:
	movq	%r15, %rax
	jmp	.Lv2loop

	.section	.rodata
	.align 4
.Lv2jt:
	.long	.Lv2op0-.Lv2jt
	.long	.Lv2op1-.Lv2jt
	.long	.Lv2op2-.Lv2jt
	.long	.Lv2op3-.Lv2jt
	.long	.Lv2op3-.Lv2jt
	.long	.Lv2op3-.Lv2jt
	.long	.Lv2op3-.Lv2jt
	.long	.Lv2op7-.Lv2jt
	.long	.Lv2op8-.Lv2jt
	.long	.Lv2op9-.Lv2jt
	.long	.Lv2op10-.Lv2jt
	.long	.Lv2cmp-.Lv2jt
	.long	.Lv2cmp-.Lv2jt
	.long	.Lv2cmp-.Lv2jt
	.long	.Lv2cmp-.Lv2jt
	.long	.Lv2cmp-.Lv2jt
	.long	.Lv2cmp-.Lv2jt
	.long	.Lv2op17-.Lv2jt
	.long	.Lv2op18-.Lv2jt
	.long	.Lv2op19-.Lv2jt
	.long	.Lv2op20-.Lv2jt
	.long	.Lv2op21-.Lv2jt
	.long	.Lv2op22-.Lv2jt
.Lv2rb:	.string	"rb"
.Lv2eopen: .string	"open"
.Lv2ebad: .string	"vm op"
.Lv2lld: .string	"%lld\n"
.Lv2itoa: .string	"%lld"
	.section	.note.GNU-stack,"",@progbits
