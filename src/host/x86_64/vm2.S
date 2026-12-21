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
	call	al_fopen
	testq	%rax, %rax
	je	.Lv2open
	movq	%rax, %rbx
	leaq	64(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$8, %edx
	movl	$1, %esi
	call	al_fread
	leaq	72(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	al_fread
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
	call	al_fread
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
	call	al_fread
	addl	$1, %ebp
	cmpl	%r13d, %ebp
	jb	.Lv2s
.Lv2s0:
	leaq	88(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	al_fread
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
	call	al_fread
	leaq	20(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	al_fread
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
	call	al_fread
	addl	$1, %ebp
	jmp	.Lv2f
.Lv2f0:
	leaq	24(%rsp), %rdi
	movq	%rbx, %rcx
	movl	$4, %edx
	movl	$1, %esi
	call	al_fread
	movq	%rbx, %rdi
	call	al_fclose
	# call frames: match eval recursion guard (1024); was 64 → deep_recursion_ok died "vm op"
	movl	$1024, %edi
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
	cmpb	$28, %cl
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
	call	al_die
.Lv2bad:
	leaq	.Lv2ebad(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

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
	# float path if either operand tag==5 (adjust +8 for call in .Lv2bin)
	leal	-1(%rbx), %edx
	leal	-2(%rbx), %ecx
	movslq	%edx, %rax
	movslq	%ecx, %rdx
	leaq	(%rax,%rax,4), %rax
	leaq	(%rdx,%rdx,4), %rdx
	cmpl	$5, 2816(%rsp,%rax,8)
	je	.Lv2fbin
	cmpl	$5, 2816(%rsp,%rdx,8)
	je	.Lv2fbin
	movb	28(%rsp), %cl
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
	leaq	sp_e514s(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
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
/* float binop (+ dual when 240(%rsp) dual depth > 0) */
.Lv2fbin:
	subl	$2, %ebx
	movslq	%ebx, %rax
	leal	1(%rbx), %edx
	movslq	%edx, %rdx
	leaq	(%rax,%rax,4), %rax
	leaq	(%rdx,%rdx,4), %rdx
	# left prim/tang at rax, right at rdx
	movsd	2824(%rsp,%rax,8), %xmm0
	movsd	2832(%rsp,%rax,8), %xmm2
	movsd	2824(%rsp,%rdx,8), %xmm1
	movsd	2832(%rsp,%rdx,8), %xmm3
	movb	28(%rsp), %cl
	cmpb	$3, %cl
	je	.Lv2fadd
	cmpb	$4, %cl
	je	.Lv2fsub
	cmpb	$5, %cl
	je	.Lv2fmul
	# div
	divsd	%xmm1, %xmm0
	# tang: (lt*rp - lp*rt)/(rp*rp) — skip full dual for div for now
	pxor	%xmm2, %xmm2
	jmp	.Lv2fpush
.Lv2fadd:
	addsd	%xmm1, %xmm0
	addsd	%xmm3, %xmm2
	jmp	.Lv2fpush
.Lv2fsub:
	subsd	%xmm1, %xmm0
	subsd	%xmm3, %xmm2
	jmp	.Lv2fpush
.Lv2fmul:
	# (lp*rp, lp*rt + lt*rp)
	movsd	%xmm0, %xmm4
	mulsd	%xmm1, %xmm0			/* prim */
	mulsd	%xmm3, %xmm4			/* lp*rt */
	mulsd	%xmm2, %xmm1			/* lt*rp */
	addsd	%xmm4, %xmm1
	movsd	%xmm1, %xmm2
.Lv2fpush:
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rax
	movl	$5, 2816(%rsp,%rax,8)
	movsd	%xmm0, 2824(%rsp,%rax,8)
	movsd	%xmm2, 2832(%rsp,%rax,8)
	movq	$0, 2840(%rsp,%rax,8)
	movl	$0, 2848(%rsp,%rax,8)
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
	call	al_printf
	movq	%r15, %rax
	jmp	.Lv2loop
.Lv2ps:
	movq	2832(%rsp,%rax), %rdi
	call	al_puts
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
	call	al_acat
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
	leal	-1(%rbx), %edx
	leal	-2(%rbx), %ecx
	movslq	%edx, %rax
	movslq	%ecx, %rdx
	leaq	(%rax,%rax,4), %rax
	leaq	(%rdx,%rdx,4), %rdx
	cmpl	$5, 2816(%rsp,%rax,8)
	je	.Lv2fcmp
	cmpl	$5, 2816(%rsp,%rdx,8)
	je	.Lv2fcmp
	movb	28(%rsp), %cl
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
.Lv2fcmp:
	subl	$2, %ebx
	movslq	%ebx, %rax
	leal	1(%rbx), %edx
	movslq	%edx, %rdx
	leaq	(%rax,%rax,4), %rax
	leaq	(%rdx,%rdx,4), %rdx
	movsd	2824(%rsp,%rax,8), %xmm0
	movsd	2824(%rsp,%rdx,8), %xmm1
	xorl	%edi, %edi
	movb	28(%rsp), %cl
	cmpb	$11, %cl
	je	.Lv2fceq
	cmpb	$12, %cl
	je	.Lv2fcne
	cmpb	$13, %cl
	je	.Lv2fclt
	cmpb	$14, %cl
	je	.Lv2fcgt
	cmpb	$15, %cl
	je	.Lv2fcle
	ucomisd	%xmm1, %xmm0
	setae	%dil
	jmp	.Lv2fcout
.Lv2fceq:
	ucomisd	%xmm1, %xmm0
	sete	%dil
	jmp	.Lv2fcout
.Lv2fcne:
	ucomisd	%xmm1, %xmm0
	setne	%dil
	jmp	.Lv2fcout
.Lv2fclt:
	ucomisd	%xmm1, %xmm0
	setb	%dil
	jmp	.Lv2fcout
.Lv2fcgt:
	ucomisd	%xmm1, %xmm0
	seta	%dil
	jmp	.Lv2fcout
.Lv2fcle:
	ucomisd	%xmm1, %xmm0
	setbe	%dil
.Lv2fcout:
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
	call	al_snprintf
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
	cmpl	$1023, %eax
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
	# ret: TOS is result (or 0); if frame marked grad (28(%frame)==1) → push tangent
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
	movl	28(%rcx), %ebp			/* grad flag */
	leaq	32(%rcx), %rsi
	leaq	256(%rsp), %rdi
	movl	$2560, %edx
	call	memcpy@PLT
	cmpl	$0, 232(%rsp)
	je	.Lv2retn
	cmpl	$1, %ebp
	je	.Lv2retgrad
	cmpl	$2, %ebp
	je	.Lv2retjvp
	jmp	.Lv2retnorm
.Lv2retgrad:
	# grad: tangent at +16 of saved value
	movsd	208(%rsp), %xmm0
	movslq	%ebx, %rax
	addl	$1, %ebx
	leaq	(%rax,%rax,4), %rax
	movl	$5, 2816(%rsp,%rax,8)
	movsd	%xmm0, 2824(%rsp,%rax,8)
	movq	$0, 2832(%rsp,%rax,8)
	movq	$0, 2840(%rsp,%rax,8)
	movl	$0, 2848(%rsp,%rax,8)
	jmp	.Lv2retn
.Lv2retjvp:
	# jvp: list [prim, tang]
	movl	$80, %edi
	call	malloc@PLT
	movq	%rax, %rdi
	movl	$5, (%rdi)
	movsd	200(%rsp), %xmm0
	movsd	%xmm0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movl	$0, 32(%rdi)
	movl	$5, 40(%rdi)
	movsd	208(%rsp), %xmm0
	movsd	%xmm0, 48(%rdi)
	movq	$0, 56(%rdi)
	movq	$0, 64(%rdi)
	movl	$0, 72(%rdi)
	movslq	%ebx, %rax
	addl	$1, %ebx
	leaq	(%rax,%rax,4), %rax
	movl	$4, 2816(%rsp,%rax,8)
	movq	$0, 2824(%rsp,%rax,8)
	movq	$0, 2832(%rsp,%rax,8)
	movq	%rdi, 2840(%rsp,%rax,8)
	movl	$2, 2848(%rsp,%rax,8)
	jmp	.Lv2retn
.Lv2retnorm:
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

/* op23 PUSH_F64 */
.Lv2op23:
	call	.Lv2rd8
	movslq	%ebx, %rdx
	addl	$1, %ebx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$5, 2816(%rsp,%rdx,8)
	movq	%rdi, 2824(%rsp,%rdx,8)
	movq	$0, 2832(%rsp,%rdx,8)
	movq	$0, 2840(%rsp,%rdx,8)
	movl	$0, 2848(%rsp,%rdx,8)
	movq	%r15, %rax
	jmp	.Lv2loop

/* op24 STR_FLOAT — TOS float → string */
.Lv2op24:
	subl	$1, %ebx
	movslq	%ebx, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	movq	2824(%rsp,%rdx,8), %rax
	movq	%rax, 160(%rsp)
	leaq	128(%rsp), %rdi
	movl	$32, %esi
	leaq	.Lv2ftoa(%rip), %rdx
	# snprintf(buf,32,"%g", bits as double) — load into xmm0
	movsd	160(%rsp), %xmm0
	movb	$1, %al
	call	al_snprintf
	leaq	128(%rsp), %rdi
	call	strlen@PLT
	leaq	1(%rax), %rdi
	movq	%rax, 168(%rsp)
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

/* op25 ASSERT — pop cond; die if 0 */
.Lv2op25:
	subl	$1, %ebx
	movslq	%ebx, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	cmpq	$0, 2824(%rsp,%rdx,8)
	je	.Lv2abadi
	movq	%r15, %rax
	jmp	.Lv2loop
.Lv2abadi:
	leaq	.Lv2eassert(%rip), %rdi
	call	al_puts
	movl	$1, %edi
	call	exit@PLT

/* op26 GRAD — imm fn_index; TOS=x; call dual; RET yields tangent */
.Lv2op26:
	call	.Lv2rd8
	movq	%rdi, 168(%rsp)			/* fn idx */
	# pop x
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rax
	movdqu	2816(%rsp,%rax,8), %xmm0
	movdqu	2832(%rsp,%rax,8), %xmm1
	movaps	%xmm0, 192(%rsp)
	movaps	%xmm1, 208(%rsp)
	# force tag float + tang 1.0
	movl	$5, 192(%rsp)
	movsd	.Lv2one(%rip), %xmm0
	movsd	%xmm0, 208(%rsp)
	# push call frame (like op21) with nargs=1, grad flag=1
	movl	120(%rsp), %eax
	cmpl	$1023, %eax
	jge	.Lv2bad
	movq	112(%rsp), %rdx
	movslq	%eax, %rcx
	imulq	$2640, %rcx, %rcx
	addq	%rdx, %rcx
	movq	%r14, (%rcx)
	movq	%r13, 8(%rcx)
	movq	%r15, 16(%rcx)
	movl	%ebx, 24(%rcx)
	movl	$1, 28(%rcx)			/* grad */
	movq	%rcx, 184(%rsp)
	leaq	256(%rsp), %rsi
	leaq	32(%rcx), %rdi
	movl	$2560, %edx
	call	memcpy@PLT
	addl	$1, 120(%rsp)
	# local 0 = dual x
	movdqa	192(%rsp), %xmm0
	movdqa	208(%rsp), %xmm1
	movups	%xmm0, 256(%rsp)
	movups	%xmm1, 272(%rsp)
	movq	$0, 288(%rsp)
	# enter fn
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

/* op27 JVP — imm fn; TOS=seed, NOS=x; dual(x,seed); RET flag 2 → [y,dy] */
.Lv2op27:
	call	.Lv2rd8
	movq	%rdi, 168(%rsp)
	# pop seed then x
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rax
	movsd	2824(%rsp,%rax,8), %xmm1		/* seed */
	movsd	%xmm1, 176(%rsp)
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rax
	movdqu	2816(%rsp,%rax,8), %xmm0
	movaps	%xmm0, 192(%rsp)
	movl	$5, 192(%rsp)
	movsd	176(%rsp), %xmm1
	movsd	%xmm1, 208(%rsp)
	movq	$0, 216(%rsp)
	# call frame with jvp flag=2
	movl	120(%rsp), %eax
	cmpl	$1023, %eax
	jge	.Lv2bad
	movq	112(%rsp), %rdx
	movslq	%eax, %rcx
	imulq	$2640, %rcx, %rcx
	addq	%rdx, %rcx
	movq	%r14, (%rcx)
	movq	%r13, 8(%rcx)
	movq	%r15, 16(%rcx)
	movl	%ebx, 24(%rcx)
	movl	$2, 28(%rcx)
	movq	%rcx, 184(%rsp)
	leaq	256(%rsp), %rsi
	leaq	32(%rcx), %rdi
	movl	$2560, %edx
	call	memcpy@PLT
	addl	$1, 120(%rsp)
	movdqa	192(%rsp), %xmm0
	movdqa	208(%rsp), %xmm1
	movups	%xmm0, 256(%rsp)
	movups	%xmm1, 272(%rsp)
	movq	$0, 288(%rsp)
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

/* op28 GET — TOS=idx, NOS=list */
.Lv2op28:
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rax
	movq	2824(%rsp,%rax,8), %r8		/* idx */
	subl	$1, %ebx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rax
	cmpl	$4, 2816(%rsp,%rax,8)
	jne	.Lv2get0
	movl	2848(%rsp,%rax,8), %ecx		/* len */
	cmpl	%ecx, %r8d
	jge	.Lv2get0
	movq	2840(%rsp,%rax,8), %rsi		/* data */
	movslq	%r8d, %rdx
	imulq	$40, %rdx, %rdx
	addq	%rsi, %rdx
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rax
	movdqu	(%rdx), %xmm0
	movdqu	16(%rdx), %xmm1
	movq	32(%rdx), %rcx
	movups	%xmm0, 2816(%rsp,%rax,8)
	movups	%xmm1, 2832(%rsp,%rax,8)
	movq	%rcx, 2848(%rsp,%rax,8)
	addl	$1, %ebx
	movq	%r15, %rax
	jmp	.Lv2loop
.Lv2get0:
	movslq	%ebx, %rax
	leaq	(%rax,%rax,4), %rax
	pxor	%xmm0, %xmm0
	movl	$1, 2816(%rsp,%rax,8)
	movq	$0, 2824(%rsp,%rax,8)
	movups	%xmm0, 2832(%rsp,%rax,8)
	movl	$0, 2848(%rsp,%rax,8)
	addl	$1, %ebx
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
	.long	.Lv2op23-.Lv2jt
	.long	.Lv2op24-.Lv2jt
	.long	.Lv2op25-.Lv2jt
	.long	.Lv2op26-.Lv2jt
	.long	.Lv2op27-.Lv2jt
	.long	.Lv2op28-.Lv2jt
.Lv2rb:	.string	"rb"
.Lv2eopen: .string	"open"
.Lv2ebad: .string	"vm op"
.Lv2lld: .string	"%lld\n"
.Lv2itoa: .string	"%lld"
.Lv2ftoa: .string	"%g"
.Lv2eassert: .string	"assert failed"
	.align 8
.Lv2one: .double 1.0
	.section	.note.GNU-stack,"",@progbits
