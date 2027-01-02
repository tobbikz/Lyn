/* ffi.S — call our own functions and the system by address.
 *
 *   ffi_sym(0, "cos") > I              address, 0 when we have none by that name: they are our own (core/ and mathf.S), with the
 *                                      names and arguments that C uses. No library is loaded, ever: ffi_lib says so
 *   ffi_call(sym, [args]) > I          Int Bool → integer, Str → char*, Float → double
 *   ffi_int(sym, [args]) > I           the same, for C functions that return int: open is -1,
 *                                      not 4294967295, when it fails
 *   ffi_callf(sym, [args]) > F         the same, for functions that return double
 *   ffi_mem(bytes) > I                 zeroed memory; ffi_free(ptr)
 *   ffi_get(ptr, off, size) > I        size 1 2 4 8: a byte is 0 to 255, the others may be less than 0
 *   ffi_put(ptr, off, size, v) > I     returns ptr
 *   ffi_getf(ptr, off) > F             ffi_putf(ptr, off, v) > I
 *   ffi_str(ptr) > S                   copy of a C string
 *
 *   str_hex(s, from, len) > I  hex digits, -1 when one is not
 *   to_float(I or F) > F    to_int(I or F) > I  toward zero
 *
 * The ffi_* functions need / io: a wrong address can crash the process. SysV AMD64 calls, any number of
 * arguments, variadic functions included (al = number of doubles).
 */
	.section	.note.GNU-stack,"",@progbits
	.text

	.globl	h_ffi_lib
h_ffi_lib:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	leaq	f_lib(%rip), %rdi
	movq	%rax, %rsi
	xorl	%eax, %eax
	call	al_die

	.globl	h_ffi_sym
h_ffi_sym:
	subq	$8, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_args
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	ffi_find
	movq	%rax, %rdi
	addq	$8, %rsp
	jmp	sp_int

/* rdi a library, 0 all, rsi a name > rax its address. The last ones of library 0 are kept: name (56), address (8) */
	.globl	ffi_find
	.type	ffi_find, @function
ffi_find:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	testq	%rdi, %rdi
	jne	2f
	xorl	%eax, %eax
	xorl	%ecx, %ecx
1:	movzbl	(%rsi,%rcx), %edx
	testl	%edx, %edx
	je	3f
	imull	$31, %eax
	addl	%edx, %eax
	incl	%ecx
	cmpl	$55, %ecx
	jb	1b
2:	xorl	%r13d, %r13d
	jmp	4f
3:	andl	$127, %eax
	shll	$6, %eax
	leaq	ffi_seen(%rip), %r13
	addq	%rax, %r13
	movq	%r13, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	4f
	movq	56(%r13), %rax
	testq	%rax, %rax
	jne	9f
4:	xorl	%eax, %eax
	testq	%rbx, %rbx
	jne	9f
	movq	%r12, %rdi
	call	own_sym
	testq	%rax, %rax
	jne	5f
	movq	%r12, %rdi
	call	math_sym			/* and what we do not load ourselves */
	jmp	9f
5:	testq	%r13, %r13
	je	9f
	movq	%rax, 56(%r13)
	movq	%r13, %rdi
	movq	%r12, %rsi
	call	strcpy@PLT
	movq	56(%r13), %rax
9:	movq	%rbp, %rsp
	popq	%rbp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.local	ffi_seen
	.pushsection .bss.zz,"aw",@nobits
	.balign	16
ffi_seen:	.skip	8192	
	.popsection

/* evaluates (sym, [args]) and calls. rax / xmm0 as the function left them */
	.type	ffi_do, @function
ffi_do:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r14
	pushq	%r15
	subq	$144, %rsp			/* -176: Val · -128: ints[6] · -80.. spill */
	andq	$-16, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %r14
	testq	%rax, %rax
	je	.Lff_null
	movl	$1, %edi
	movq	%rsp, %rdx
	call	sp_eval
	cmpl	$4, (%rsp)
	jne	.Lff_need
	movslq	32(%rsp), %r12			/* count */
	movq	24(%rsp), %rbx			/* Val array, alive through the frame */
	.globl	ffi_go, ffi_bad
ffi_go:
	/* room for every argument on the stack, 16-aligned; the registers are taken out first */
	leaq	1(%r12), %rax
	andq	$-2, %rax
	shlq	$3, %rax
	subq	%rax, %rsp
	xorl	%ecx, %ecx			/* index */
	xorl	%r8d, %r8d			/* integers so far */
	xorl	%r9d, %r9d			/* doubles so far */
	xorl	%r10d, %r10d			/* stack slots used */
	leaq	ffi_ints(%rip), %rsi
	leaq	ffi_dbls(%rip), %rdi
1:	cmpq	%r12, %rcx
	jge	5f
	movl	(%rbx), %eax
	cmpl	$5, %eax
	je	3f
	movq	8(%rbx), %rdx			/* Int, Bool */
	cmpl	$1, %eax
	je	2f
	cmpl	$3, %eax
	je	2f
	cmpl	$2, %eax
	jne	.Lff_need
	movq	16(%rbx), %rdx			/* Str */
2:	cmpl	$6, %r8d
	jge	4f
	movq	%rdx, (%rsi,%r8,8)
	incl	%r8d
	jmp	6f
3:	movq	8(%rbx), %rdx
	cmpl	$8, %r9d
	jge	4f
	movq	%rdx, (%rdi,%r9,8)
	incl	%r9d
	jmp	6f
4:	movq	%rdx, (%rsp,%r10,8)
	incl	%r10d
6:	addq	$40, %rbx
	incq	%rcx
	jmp	1b
5:	movsd	(%rdi), %xmm0
	movsd	8(%rdi), %xmm1
	movsd	16(%rdi), %xmm2
	movsd	24(%rdi), %xmm3
	movsd	32(%rdi), %xmm4
	movsd	40(%rdi), %xmm5
	movsd	48(%rdi), %xmm6
	movsd	56(%rdi), %xmm7
	movl	%r9d, %eax
	movq	%rsi, %r11
	movq	(%r11), %rdi
	movq	8(%r11), %rsi
	movq	16(%r11), %rdx
	movq	24(%r11), %rcx
	movq	32(%r11), %r8
	movq	40(%r11), %r9
	movq	(%r11), %rbx			/* a file, for who counts */
	call	*%r14
	cmpq	$0, net_c(%rip)
	jne	net_count
ffi_out:
	leaq	-32(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
.Lff_null:
	leaq	f_null(%rip), %rdi
	jmp	7f
ffi_bad:
.Lff_need:
	leaq	f_need(%rip), %rdi
7:	andq	$-16, %rsp
	xorl	%eax, %eax
	call	al_die
	.size	ffi_do, .-ffi_do

/* under the profiler or the debugger: bytes that went by the network. rax what the function r14 gave, rbx its first argument. The
 * counters are shared, so that the process that speaks TLS for us counts too */
	.type	net_count, @function
net_count:
	pushq	%rax
	subq	$40, %rsp
	movsd	%xmm0, (%rsp)
	movl	$0, 36(%rsp)			/* 1: it failed, and 32(%rsp) is its errno, that the program reads after it */
	testq	%rax, %rax
	jns	0f
	call	__errno_location@PLT
	movl	(%rax), %eax
	movl	%eax, 32(%rsp)
	movl	$1, 36(%rsp)
0:	leaq	net_sym(%rip), %r12
	cmpq	$0, (%r12)
	jne	2f
	leaq	net_names(%rip), %r15
1:	movq	%r15, %rdi			/* the functions, the first time */
	call	own_sym
	movq	%rax, (%r12)
	addq	$8, %r12
	addq	$16, %r15
	cmpb	$0, (%r15)
	jne	1b
	leaq	net_sym(%rip), %r12
2:	xorl	%r15d, %r15d
3:	cmpq	%r14, (%r12,%r15,8)
	je	4f
	incl	%r15d
	cmpl	$8, %r15d
	jb	3b
	jmp	9f
4:	movl	%ebx, %edi			/* is it a socket of IPv4 or IPv6? */
	movl	$1, %esi
	movl	$39, %edx			/* SO_DOMAIN */
	leaq	16(%rsp), %rcx
	leaq	24(%rsp), %r8
	movl	$4, (%r8)
	call	getsockopt@PLT
	testl	%eax, %eax
	jne	9f
	movl	16(%rsp), %eax
	cmpl	$2, %eax
	je	5f
	cmpl	$10, %eax
	jne	9f
5:	movq	net_c(%rip), %rcx
	movq	40(%rsp), %rax
	cmpl	$6, %r15d			/* connect: 0 is a connection. A socket that does not wait is on its way (EINPROGRESS): */
	jne	7f				/* its byte at 64+fd, until getsockopt says that it came */
	cmpl	$4032, %ebx
	jae	52f
	movslq	%ebx, %rdx
	movb	$0, 64(%rcx,%rdx)
	testq	%rax, %rax
	je	51f
	cmpl	$115, 32(%rsp)
	jne	9f
	movb	$1, 64(%rcx,%rdx)
	jmp	9f
52:	testq	%rax, %rax
	jne	9f
51:	lock incq 16(%rcx)
	jmp	9f
7:	cmpl	$7, %r15d			/* getsockopt(fd, SOL_SOCKET, SO_ERROR) of one on its way: 0 there, it came */
	jne	6f
	testq	%rax, %rax
	jne	9f
	leaq	ffi_ints(%rip), %rdx
	cmpq	$1, 8(%rdx)
	jne	9f
	cmpq	$4, 16(%rdx)
	jne	9f
	cmpl	$4032, %ebx
	jae	9f
	movslq	%ebx, %r8
	cmpb	$0, 64(%rcx,%r8)
	je	9f
	movb	$0, 64(%rcx,%r8)
	movq	24(%rdx), %rdx
	cmpl	$0, (%rdx)
	jne	9f
	jmp	51b
6:	testq	%rax, %rax
	js	9f
	andl	$1, %r15d			/* 0 comes in, 1 goes out */
	lock addq %rax, (%rcx,%r15,8)
9:	cmpl	$0, 36(%rsp)
	je	10f
	call	__errno_location@PLT
	movl	32(%rsp), %ecx
	movl	%ecx, (%rax)
10:	movsd	(%rsp), %xmm0
	addq	$40, %rsp
	popq	%rax
	jmp	ffi_out
	.section .rodata
net_names: .ascii "read\0\0\0\0\0\0\0\0\0\0\0\0write\0\0\0\0\0\0\0\0\0\0\0recv\0\0\0\0\0\0\0\0\0\0\0\0send\0\0\0\0\0\0\0\0\0\0\0\0"
	.ascii	"recvfrom\0\0\0\0\0\0\0\0sendto\0\0\0\0\0\0\0\0\0\0connect\0\0\0\0\0\0\0\0\0"
	.ascii	"getsockopt\0\0\0\0\0\0"
	.byte	0
	.text
	.globl	net_begin
net_begin:
	subq	$8, %rsp
	cmpq	$0, net_c(%rip)
	jne	9f
	xorl	%edi, %edi
	movl	$4096, %esi
	movl	$3, %edx
	movl	$0x21, %ecx			/* SHARED ANONYMOUS */
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	je	9f
	movq	%rax, net_c(%rip)
9:	addq	$8, %rsp
	ret
	.globl	net_c
	.comm	net_c, 8, 8
	.local	net_sym
	.comm	net_sym, 64, 8

	.globl	h_ffi_call
h_ffi_call:
	subq	$8, %rsp
	call	ffi_do
	movq	%rax, %rdi
	addq	$8, %rsp
	jmp	sp_int

	.globl	h_ffi_int
h_ffi_int:
	subq	$8, %rsp
	call	ffi_do
	movslq	%eax, %rdi
	addq	$8, %rsp
	jmp	sp_int

	.globl	h_ffi_callf
h_ffi_callf:
	subq	$8, %rsp
	call	ffi_do
	addq	$8, %rsp
	/* fall through */
ffi_float:					/* xmm0 → Float result */
	movl	$5, (%r15)
	movsd	%xmm0, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

	.globl	h_ffi_mem
h_ffi_mem:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rdi
	cmpl	$0, prof_on(%rip)		/* #802: memory of C is allocated too */
	je	1f
	pushq	%rbx
	pushq	%rax
	movq	%rax, %rbx
	call	prof_alloc
	popq	%rdi
	popq	%rbx
1:	call	hp_known
	movq	%rax, %rdi
	addq	$8, %rsp
	jmp	sp_int

	.globl	h_ffi_free
h_ffi_free:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rdi
	pushq	%rdi
	pushq	%rdi
	xorl	%esi, %esi			/* twice? */
	xorl	%edx, %edx
	call	hp_within
	popq	%rdi
	popq	%rdi
	cmpl	$2, %eax
	je	ma_bad
	call	free@PLT
	xorl	%edi, %edi
	addq	$8, %rsp
	jmp	sp_int

/* rdi the address, rsi how far, rdx how many bytes: goes on, or ends the program when they are not in what ffi_mem gave. Keeps them */
	.globl	ma_ok
	.type	ma_ok, @function
ma_ok:
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	call	hp_within
	testl	%eax, %eax
	jne	1f
	popq	%rdx
	popq	%rsi
	popq	%rdi
	ret
1:	popq	%rcx
	popq	%rsi
	popq	%rdi
/* eax 1 or 2, rcx how many bytes, rsi how far, rdx how many there are */
	.globl	ma_bad
ma_bad:
	leaq	f_gone(%rip), %rdi
	cmpl	$2, %eax
	je	2f
	leaq	f_out(%rip), %rdi
	movq	%rdx, %r8
	movq	%rsi, %rdx
	movq	%rcx, %rsi
	movq	%r8, %rcx
2:	andq	$-16, %rsp
	xorl	%eax, %eax
	call	al_die
	.size	ma_ok, .-ma_ok

/* ptr + off of the first two arguments, that has edi bytes → rbx; dies on null */
	.type	ffi_at, @function
ffi_at:
	pushq	%rdi
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.Lff_null
	movl	$1, %edi
	call	sp_argi
	movq	%rbx, %rdi
	movq	%rax, %rsi
	popq	%rdx
	addq	%rax, %rbx
	jmp	ma_ok
	.size	ffi_at, .-ffi_at

	.globl	h_ffi_get
h_ffi_get:
	subq	$8, %rsp
	movl	$3, %edi
	call	sp_need
	movl	$2, %edi
	call	sp_argi
	movq	%rax, %rdi
	call	ffi_at
	movl	$2, %edi
	call	sp_argi
	cmpl	$8, %eax
	je	8f
	cmpl	$4, %eax
	je	4f
	cmpl	$2, %eax
	je	2f
	cmpl	$1, %eax
	jne	.Lff_size
	movzbl	(%rbx), %edi			/* a byte is 0 to 255 */
	jmp	9f
2:	movswq	(%rbx), %rdi
	jmp	9f
4:	movslq	(%rbx), %rdi
	jmp	9f
8:	movq	(%rbx), %rdi
9:	addq	$8, %rsp
	jmp	sp_int
.Lff_size:
	leaq	f_size(%rip), %rdi
.Lff_die:
	andq	$-16, %rsp
	xorl	%eax, %eax
	call	al_die

	.globl	h_ffi_put
h_ffi_put:
	pushq	%rbp
	movl	$4, %edi
	subq	$16, %rsp
	call	sp_need
	movl	$2, %edi
	call	sp_argi
	movl	%eax, %ebp
	movq	%rax, %rdi
	call	ffi_at
	movl	$3, %edi
	call	sp_argi
	cmpl	$8, %ebp
	je	8f
	cmpl	$4, %ebp
	je	4f
	cmpl	$2, %ebp
	je	2f
	cmpl	$1, %ebp
	jne	.Lff_size
	movb	%al, (%rbx)
	jmp	9f
2:	movw	%ax, (%rbx)
	jmp	9f
4:	movl	%eax, (%rbx)
	jmp	9f
8:	movq	%rax, (%rbx)
9:	movq	%rbx, %rdi
	addq	$16, %rsp
	popq	%rbp
	jmp	sp_int

	.globl	h_ffi_getf
h_ffi_getf:
	subq	$8, %rsp
	movl	$2, %edi
	call	sp_need
	movl	$8, %edi
	call	ffi_at
	movsd	(%rbx), %xmm0
	addq	$8, %rsp
	jmp	ffi_float

	.globl	h_ffi_putf
h_ffi_putf:
	subq	$56, %rsp
	movl	$3, %edi
	call	sp_need
	movl	$8, %edi
	call	ffi_at
	movl	$2, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$5, 8(%rsp)
	jne	.Lff_need
	movq	16(%rsp), %rax
	movq	%rax, (%rbx)
	movq	%rbx, %rdi
	addq	$56, %rsp
	jmp	sp_int

	.globl	h_ffi_str
h_ffi_str:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	leaq	f_empty(%rip), %rdi
	testq	%rax, %rax
	cmovne	%rax, %rdi
	addq	$8, %rsp
	jmp	sp_str

	.globl	h_to_float
h_to_float:
	subq	$56, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$5, 8(%rsp)
	je	1f
	cmpl	$1, 8(%rsp)
	leaq	w_n(%rip), %rsi
	jne	sp_wrong
	cvtsi2sdq	16(%rsp), %xmm0
	jmp	2f
1:	movsd	16(%rsp), %xmm0
2:	addq	$56, %rsp
	jmp	ffi_float

	.globl	h_to_int
h_to_int:
	subq	$56, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$1, 8(%rsp)
	je	1f
	cmpl	$5, 8(%rsp)
	leaq	w_n(%rip), %rsi
	jne	sp_wrong
	cvttsd2siq	16(%rsp), %rdi
	cmpq	$1, %rdi			/* NaN, or out of the I range, comes back as -2^63 */
	jno	2f
	movabsq	$0xc3e0000000000000, %rax	/* only -2^63 itself is that */
	cmpq	%rax, 16(%rsp)
	jne	nat_toint
	jmp	2f
1:	movq	16(%rsp), %rdi
2:	addq	$56, %rsp
	jmp	sp_int

/* str_hex(s, from, len) > I: hex digits, -1 when one is not */
	.globl	h_str_hex
h_str_hex:
	pushq	%rbp
	subq	$16, %rsp
	movl	$3, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rbp
	movl	$2, %edi
	call	sp_argi
	movq	%rax, (%rsp)
	movq	%rbx, %rdi
	call	tlen				/* as str_packed (#552) */
	movq	(%rsp), %rcx
	movq	$-1, %rdi
	leaq	-1(%rcx), %rdx			/* 1..15 digits inside the string */
	cmpq	$14, %rdx
	ja	9f
	testq	%rbp, %rbp
	js	9f
	leaq	(%rbp,%rcx), %rdx
	cmpq	%rax, %rdx
	ja	9f
	addq	%rbp, %rbx
	xorl	%esi, %esi
1:	movzbl	(%rbx), %eax
	leal	-48(%rax), %edx
	cmpl	$9, %edx
	jbe	2f
	orl	$32, %eax
	leal	-97(%rax), %edx
	cmpl	$5, %edx
	ja	9f
	addl	$10, %edx
2:	shlq	$4, %rsi
	orq	%rdx, %rsi
	incq	%rbx
	decq	%rcx
	jne	1b
	movq	%rsi, %rdi
9:	addq	$16, %rsp
	popq	%rbp
	jmp	sp_int

/* ---- A world of its own (std/fake.lyn). While sys_as runs its second argument, what the program asks the system goes to the first one: a function that gets
 * where the number of the call and its 6 arguments are, 8 bytes each, and gives what the system would: below 0 a mistake, or SY_TRUE, and then the system
 * is asked. What that function asks itself goes to the system. Memory, who we are, and the first three files never come to it: it is not asked while the
 * collector or the compiler are in the middle of something */
	.set	SY_TRUE, -9999
	.globl	h_sys_as
h_sys_as:					/* sys_as(f, work) > what work gave */
	subq	$152, %rsp			/* 0 f  40 work  80 the f of before  120 whether there was one, and its clock */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	40(%rsp), %rdx
	call	sp_eval
	leaq	sy_fn(%rip), %rsi
	leaq	80(%rsp), %rdi
	movl	$5, %ecx
	rep movsq
	movl	sy_on(%rip), %eax
	movq	%rax, 120(%rsp)
	movq	sy_clock(%rip), %rax
	movq	%rax, 128(%rsp)
	movq	%rsp, %rsi
	leaq	sy_fn(%rip), %rdi
	movl	$5, %ecx
	rep movsq
	xorl	%edi, %edi			/* what was written before goes where it went */
	call	fflush@PLT
	movl	$1, sy_on(%rip)
	movq	%r15, %rdi
	leaq	40(%rsp), %rsi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	nat_callv
	movq	120(%rsp), %rax
	movl	%eax, sy_on(%rip)
	movq	128(%rsp), %rax
	movq	%rax, sy_clock(%rip)
	leaq	80(%rsp), %rsi
	leaq	sy_fn(%rip), %rdi
	movl	$5, %ecx
	rep movsq
	addq	$152, %rsp
	ret
	.globl	h_sys_clock
h_sys_clock:					/* sys_clock(ms): from now on the clock says that, 0 the true one > what was set before. Below 0 it only says it */
	pushq	%rbx
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	sy_clock(%rip), %rdi
	testq	%rax, %rax
	js	1f
	movq	%rax, sy_clock(%rip)
1:	popq	%rbx
	jmp	sp_int

/* eax the number, rdi rsi rdx rcx r8 r9 its arguments > rax, as sys_go: nobody loses a register but rax, rcx, r10 and r11 */
	.globl	sy_go
	.type	sy_go, @function
sy_go:
	cmpl	$0, sy_in(%rip)
	jne	sys_true
	cmpl	$20, %eax			/* read, write, readv and writev of the first three files */
	ja	1f
	cmpl	$3, %edi
	jae	1f
	cmpl	$1, %eax
	jbe	sys_true
	cmpl	$19, %eax
	jae	sys_true
1:	cmpl	$9, %eax			/* a file of that world in memory; without a file it is only memory */
	jne	11f
	cmpl	$3, %r8d
	jge	2f
11:	cmpl	$320, %eax
	jae	2f
	leaq	sy_pass(%rip), %r10
	btl	%eax, (%r10)
	jc	sys_true
2:	pushq	%rbp
	movq	%rsp, %rbp
	subq	$416, %rsp
	andq	$-16, %rsp			/* 0 the call  56 the argument  96 the answer  144 on, xmm0 to xmm15 */
	movl	%eax, %eax
	movq	%rax, (%rsp)
	movq	%rdi, 8(%rsp)
	movq	%rsi, 16(%rsp)
	movq	%rdx, 24(%rsp)
	movq	%rcx, 32(%rsp)
	movq	%r8, 40(%rsp)
	movq	%r9, 48(%rsp)
	.irp	r, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
	movups	%xmm\r, 144+16*\r(%rsp)
	.endr
	movq	$1, 56(%rsp)
	movq	%rsp, 64(%rsp)
	movq	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movq	$0, 88(%rsp)
	movl	$1, sy_in(%rip)
	leaq	96(%rsp), %rdi
	leaq	sy_fn(%rip), %rsi
	leaq	56(%rsp), %rdx
	movl	$1, %ecx
	call	nat_callv
	movl	$0, sy_in(%rip)
	.irp	r, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
	movups	144+16*\r(%rsp), %xmm\r
	.endr
	movq	104(%rsp), %r10
	movq	(%rsp), %rax
	movq	8(%rsp), %rdi
	movq	16(%rsp), %rsi
	movq	24(%rsp), %rdx
	movq	32(%rsp), %rcx
	movq	40(%rsp), %r8
	movq	48(%rsp), %r9
	leave
	cmpq	$SY_TRUE, %r10
	je	sys_true
	movq	%r10, %rax
	cmpq	$-4096, %rax
	ja	3f
	ret
3:	negl	%eax
	movl	%eax, errno(%rip)
	movq	$-1, %rax
	ret
	.size	sy_go, .-sy_go

	.globl	sy_on, sy_in, sy_clock, sy_fn
	.comm	sy_on, 4, 4
	.comm	sy_in, 4, 4
	.comm	sy_clock, 8, 8
	.comm	sy_fn, 40, 16			/* the collector looks here */

	.section	.rodata
f_null:	.string	"E517: ffi: null address (missing library or symbol?)"
f_lib:	.string	"E516: %s: Lyn loads no libraries of others; ffi_sym(0, name) has our own functions"
f_need:	.string	"E517: ffi: arguments are (address, [Int | Str | Float | Bool ...])"
f_out:	.string	"E517: memory: %lld bytes at %lld are out of what ffi_mem gave, that has %lld"
f_gone:	.string	"E517: memory: it was given back with ffi_free"
f_size:	.string	"E517: ffi: size must be 1, 2, 4 or 8"
f_empty: .string ""
	.balign	4
sy_pass: .long	0x1e00ee00, 0x80000080, 0x0, 0x200594e, 0x20000008, 0x4000000, 0x0, 0x480, 0x0, 0x40000008	/* mmap mprotect munmap rt_sig* mremap madvise getpid uname getrlimit getrusage sysinfo get*id prctl gettid exit tgkill epoll_create1 getrandom */
	.globl	n_sys_as, n_sys_clock
n_sys_as: .string "sys_as"
n_sys_clock: .string "sys_clock"
	.globl	n_ffi_lib, n_ffi_sym, n_ffi_call, n_ffi_callf, n_ffi_int, n_ffi_mem, n_ffi_free
	.globl	n_ffi_get, n_ffi_put, n_ffi_getf, n_ffi_putf, n_ffi_str
n_ffi_lib: .string "ffi_lib"
n_ffi_sym: .string "ffi_sym"
n_ffi_call: .string "ffi_call"
n_ffi_callf: .string "ffi_callf"
n_ffi_int: .string "ffi_int"
n_ffi_mem: .string "ffi_mem"
n_ffi_free: .string "ffi_free"
n_ffi_get: .string "ffi_get"
n_ffi_put: .string "ffi_put"
n_ffi_getf: .string "ffi_getf"
n_ffi_putf: .string "ffi_putf"
n_ffi_str: .string "ffi_str"
	.globl	n_to_float, n_to_int, n_str_hex
n_str_hex: .string "str_hex"
n_to_float: .string "to_float"
n_to_int: .string "to_int"
	.bss
	.align	16
ffi_ints: .skip	48
ffi_dbls: .skip	64
