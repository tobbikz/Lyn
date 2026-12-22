/* ffi.S — call shared libraries from Lyn, without C.
 *
 *   ffi_lib("libm.so.6") > I           handle, 0 when missing
 *   ffi_sym(lib, "cos") > I            address, 0 when missing; lib 0 = any loaded one
 *   ffi_call(sym, [args]) > I          Int Bool → integer, Str → char*, Float → double
 *   ffi_int(sym, [args]) > I           the same, for C functions that return int: open is -1,
 *                                      not 4294967295, when it fails
 *   ffi_callf(sym, [args]) > F         the same, for functions that return double
 *   ffi_mem(bytes) > I                 zeroed memory; ffi_free(ptr)
 *   ffi_get(ptr, off, size) > I        size 1 2 4 8, sign-extended
 *   ffi_put(ptr, off, size, v) > I     returns ptr
 *   ffi_getf(ptr, off) > F             ffi_putf(ptr, off, v) > I
 *   ffi_str(ptr) > S                   copy of a C string
 *
 *   str_hex(s, from, len) > I  hex digits, -1 when one is not
 *   to_float(I) > F    to_int(F) > I  toward zero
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
	movq	%rax, %rdi
	movl	$0x102, %esi			/* RTLD_NOW | RTLD_GLOBAL */
	call	dlopen@PLT
	movq	%rax, %rdi
	addq	$8, %rsp
	jmp	sp_int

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
	pushq	%rax
	pushq	%rax
	call	dlsym@PLT			/* library 0: search everything loaded */
	popq	%rdi
	popq	%rcx
	testq	%rax, %rax
	jne	1f
	testq	%rbx, %rbx
	jne	1f
	call	math_sym			/* and what we do not load ourselves */
1:	movq	%rax, %rdi
	addq	$8, %rsp
	jmp	sp_int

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
	call	*%r14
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
.Lff_need:
	leaq	f_need(%rip), %rdi
7:	andq	$-16, %rsp
	xorl	%eax, %eax
	call	al_die
	.size	ffi_do, .-ffi_do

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
	movl	$1, %esi
	call	calloc@PLT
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
	call	free@PLT
	xorl	%edi, %edi
	addq	$8, %rsp
	jmp	sp_int

/* ptr + off of the first two arguments → rbx; dies on null */
	.type	ffi_at, @function
ffi_at:
	subq	$8, %rsp
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	testq	%rax, %rax
	je	.Lff_null
	movl	$1, %edi
	call	sp_argi
	addq	%rax, %rbx
	addq	$8, %rsp
	ret
	.size	ffi_at, .-ffi_at

	.globl	h_ffi_get
h_ffi_get:
	subq	$8, %rsp
	movl	$3, %edi
	call	sp_need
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
	movsbq	(%rbx), %rdi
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
	call	ffi_at
	movl	$2, %edi
	call	sp_argi
	movl	%eax, %ebp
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
	call	ffi_at
	movsd	(%rbx), %xmm0
	addq	$8, %rsp
	jmp	ffi_float

	.globl	h_ffi_putf
h_ffi_putf:
	subq	$56, %rsp
	movl	$3, %edi
	call	sp_need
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
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	cvtsi2sdq	%rax, %xmm0
	addq	$8, %rsp
	jmp	ffi_float

	.globl	h_to_int
h_to_int:
	subq	$56, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	f_flt(%rip), %rdi
	cmpl	$5, 8(%rsp)
	jne	.Lff_die
	cvttsd2siq	16(%rsp), %rdi
	addq	$56, %rsp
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
	call	strlen@PLT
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

	.section	.rodata
f_flt:	.string	"to_int: need a Float"
f_null:	.string	"ffi: null address (missing library or symbol?)"
f_need:	.string	"ffi: arguments are (address, [Int | Str | Float | Bool ...])"
f_size:	.string	"ffi: size must be 1, 2, 4 or 8"
f_empty: .string ""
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
