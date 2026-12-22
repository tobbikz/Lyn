/* text.S — what scripts need so they can be written in Lyn: text search and editing,
 * arguments, directories, and processes without a shell (#539).
 *
 *   str_find(s, sub) > I            index or -1        str_count(s, sub) > I
 *   str_replace(s, old, new) > S    every match        str_trim(s) > S
 *   str_lower(s) / str_upper(s) > S, ASCII
 *   str_split(s, sep) > L[S]        str_join(xs, sep) > S
 *   push(xs, v) > L                 xs with v at the end
 *   args() > L[S]                   after `lyn FILE`   exit(code) / io
 *   file_exists(p) > B / fs         list_dir(p) > L[S] / fs, sorted
 *   proc_run(argv, stdin) > S / io  no shell; TAINTED "Tn|CODE|STDOUT"
 *
 * Handlers follow spine.S: r15 = result Val, r13 = arguments, r12d = how many.
 */
	.section	.note.GNU-stack,"",@progbits
	.text

/* push(xs, v) > L: the list with v at the end; xs itself does not change. Room is doubled,
 * and the list remembers at 16 who owns the spare room (room, used): only the longest
 * list writes there, so n pushes cost n steps and older copies stay as they were. */
	.globl	h_push
h_push:
	pushq	%rbp
	subq	$96, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	sp_eval
	cmpl	$4, (%rsp)
	jne	9f
	movslq	32(%rsp), %rbx			/* count */
	movq	24(%rsp), %r14			/* items */
	movq	16(%rsp), %rbp			/* owner */
	testq	%rbp, %rbp
	je	1f
	cmpq	8(%rbp), %rbx
	jne	1f
	cmpq	(%rbp), %rbx
	jb	2f
1:	movl	$16, %edi
	call	aalloc
	movq	%rax, %rbp
	leaq	4(%rbx,%rbx), %rdi
	movq	%rdi, (%rbp)
	leaq	(%rdi,%rdi,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movq	%r14, %rsi
	movq	%rax, %r14
	movq	%rax, %rdi
	leaq	(%rbx,%rbx,4), %rdx
	shlq	$3, %rdx
	je	2f
	call	memcpy@PLT
2:	leaq	(%rbx,%rbx,4), %rax
	leaq	(%r14,%rax,8), %rdi
	movdqu	48(%rsp), %xmm0
	movdqu	64(%rsp), %xmm1
	movq	80(%rsp), %rax
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rax, 32(%rdi)
	incq	%rbx
	movq	%rbx, 8(%rbp)
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	%rbp, 16(%r15)
	movq	%r14, 24(%r15)
	movl	%ebx, 32(%r15)
	addq	$96, %rsp
	popq	%rbp
	ret
9:	leaq	pu_need(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.section	.rodata
pu_need: .string "push: the first argument must be a list"
	.globl	n_push
n_push:	.string	"push"
	.text

/* rax=Val array esi=count → list result */
	.type	tx_list, @function
tx_list:
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%rax, 24(%r15)
	movl	%esi, 32(%r15)
	ret
	.size	tx_list, .-tx_list

/* edi=count → rax=zeroed Val array */
	.type	tx_vals, @function
tx_vals:
	movslq	%edi, %rdi
	leaq	8(%rdi,%rdi,4), %rdi
	shlq	$3, %rdi
	jmp	aalloc
	.size	tx_vals, .-tx_vals

/* first two Str arguments → rbx, r14 */
	.type	tx_two, @function
tx_two:
	subq	$8, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movl	$1, %edi
	call	sp_args
	movq	%rax, %r14
	addq	$8, %rsp
	ret
	.size	tx_two, .-tx_two

/* edi=index rdx=Val* (40 bytes): argument that must be a list of Str */
	.type	tx_strs, @function
tx_strs:
	pushq	%rbx
	movq	%rdx, %rbx
	call	sp_eval
	cmpl	$4, (%rbx)
	jne	9f
	xorl	%ecx, %ecx
	movq	24(%rbx), %rdx
1:	cmpl	32(%rbx), %ecx
	jge	2f
	cmpl	$2, (%rdx)
	jne	9f
	addq	$40, %rdx
	incl	%ecx
	jmp	1b
2:	popq	%rbx
	ret
9:	leaq	t_need(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	tx_strs, .-tx_strs

	.globl	h_str_find
h_str_find:
	subq	$8, %rsp
	movl	$2, %edi
	call	sp_need
	call	tx_two
	movq	%rbx, %rdi
	movq	%r14, %rsi
	call	strstr@PLT
	movq	$-1, %rdi
	testq	%rax, %rax
	je	1f
	movq	%rax, %rdi
	subq	%rbx, %rdi
1:	addq	$8, %rsp
	jmp	sp_int

/* rbx=text r14=needle → eax matches, not overlapping; an empty needle has none */
	.type	tx_count, @function
tx_count:
	pushq	%rbp
	pushq	%r12
	subq	$8, %rsp
	xorl	%ebp, %ebp
	movq	%r14, %rdi
	call	strlen@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	je	2f
	movq	%rbx, %rdi
1:	movq	%r14, %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	2f
	incl	%ebp
	leaq	(%rax,%r12), %rdi
	jmp	1b
2:	movl	%ebp, %eax
	addq	$8, %rsp
	popq	%r12
	popq	%rbp
	ret
	.size	tx_count, .-tx_count

	.globl	h_str_count
h_str_count:
	subq	$8, %rsp
	movl	$2, %edi
	call	sp_need
	call	tx_two
	call	tx_count
	movslq	%eax, %rdi
	addq	$8, %rsp
	jmp	sp_int

	.globl	h_str_replace
h_str_replace:
	pushq	%rbp
	subq	$32, %rsp			/* 0 new · 8 len old · 16 len new · 24 result */
	movl	$3, %edi
	call	sp_need
	call	tx_two
	movl	$2, %edi
	call	sp_args
	movq	%rax, (%rsp)
	call	tx_count
	testl	%eax, %eax
	je	8f
	movslq	%eax, %rbp
	movq	%r14, %rdi
	call	strlen@PLT
	movq	%rax, 8(%rsp)
	movq	(%rsp), %rdi
	call	strlen@PLT
	movq	%rax, 16(%rsp)
	subq	8(%rsp), %rax
	imulq	%rax, %rbp
	movq	%rbx, %rdi
	call	strlen@PLT
	leaq	1(%rax,%rbp), %rdi
	call	aalloc
	movq	%rax, 24(%rsp)
	movq	%rax, %rbp
1:	movq	%rbx, %rdi
	movq	%r14, %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	2f
	movq	%rax, %rdx
	subq	%rbx, %rdx
	movq	%rbp, %rdi
	movq	%rbx, %rsi
	addq	%rdx, %rbp
	movq	8(%rsp), %rbx
	addq	%rax, %rbx
	call	memcpy@PLT
	movq	%rbp, %rdi
	movq	(%rsp), %rsi
	movq	16(%rsp), %rdx
	addq	%rdx, %rbp
	call	memcpy@PLT
	jmp	1b
2:	movq	%rbp, %rdi
	movq	%rbx, %rsi
	call	strcpy@PLT
	movq	24(%rsp), %rbx
8:	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rbx, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$32, %rsp
	popq	%rbp
	ret

	.globl	h_str_trim
h_str_trim:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movq	%rax, %rdi
	leaq	t_ws(%rip), %rsi
	call	strspn@PLT
	addq	%rax, %rbx
	movq	%rbx, %rdi
	call	astr
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	strlen@PLT
1:	testq	%rax, %rax
	je	2f
	movzbl	-1(%rbx,%rax), %ecx
	cmpb	$32, %cl
	je	3f
	leal	-9(%rcx), %ecx
	cmpb	$4, %cl
	ja	2f
3:	decq	%rax
	jmp	1b
2:	movb	$0, (%rbx,%rax)
	movq	%rbx, %rdi
	addq	$8, %rsp
	jmp	sp_str

	.globl	h_str_lower, h_str_upper
h_str_upper:
	movl	$'a', %ebx
	jmp	1f
h_str_lower:					/* ASCII and accented Latin letters; other bytes stay */
	movl	$'A', %ebx
1:	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	astr
	movq	%rax, %rcx
2:	movzbl	(%rcx), %edx
	testb	%dl, %dl
	je	3f
	subl	%ebx, %edx
	cmpb	$25, %dl
	ja	4f
	xorb	$32, (%rcx)
4:	cmpb	$0xc3, (%rcx)			/* À..Þ and à..þ, but not × and ÷ */
	jne	5f
	movzbl	1(%rcx), %edx
	subl	$0x3f, %edx
	subl	%ebx, %edx
	cmpb	$0x1e, %dl
	ja	5f
	cmpb	$0x17, %dl
	je	5f
	xorb	$32, 1(%rcx)
	incq	%rcx
5:	incq	%rcx
	jmp	2b
3:	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$8, %rsp
	ret

/* list_sort(xs, how) > L: a list of texts in order, equal ones keep their places. how 0 by bytes,
 * 1 by the number each starts with (0 without one). Merge sort on 16-byte entries: key, item */
	.globl	h_list_sort
h_list_sort:
	pushq	%rbp
	subq	$144, %rsp			/* 0 list 48 how 96 n 104 a 112 b 120 width 128 lo */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	sp_eval
	cmpl	$4, (%rsp)
	jne	.Lls_bad
	cmpl	$1, 48(%rsp)
	jne	.Lls_bad
	movslq	32(%rsp), %rax
	movq	%rax, 96(%rsp)
	shlq	$5, %rax
	leaq	16(%rax), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	je	.Lls_bad
	movq	%rax, 104(%rsp)
	movq	96(%rsp), %rcx
	shlq	$4, %rcx
	addq	%rcx, %rax
	movq	%rax, 112(%rsp)
	xorl	%ebx, %ebx
1:	cmpq	96(%rsp), %rbx
	jge	3f
	leaq	(%rbx,%rbx,4), %rbp
	shlq	$3, %rbp
	addq	24(%rsp), %rbp
	cmpl	$2, (%rbp)
	jne	.Lls_free
	movq	%rbx, %r14
	shlq	$4, %r14
	addq	104(%rsp), %r14
	movq	%rbp, 8(%r14)
	pxor	%xmm0, %xmm0
	cmpq	$0, 56(%rsp)
	je	2f
	movq	16(%rbp), %rdi
	xorl	%esi, %esi
	call	strtod@PLT
	ucomisd	%xmm0, %xmm0			/* "nan" is not a number here */
	jnp	2f
	pxor	%xmm0, %xmm0
2:	movsd	%xmm0, (%r14)
	incq	%rbx
	jmp	1b
3:	movq	$1, 120(%rsp)
.Lls_pass:
	movq	120(%rsp), %rax
	cmpq	96(%rsp), %rax
	jge	.Lls_done
	movq	$0, 128(%rsp)
.Lls_run:					/* merge [lo,mid) and [mid,end) into b */
	movq	128(%rsp), %rbx			/* i */
	movq	96(%rsp), %rdx
	cmpq	%rdx, %rbx
	jge	.Lls_swap
	movq	120(%rsp), %rax
	leaq	(%rbx,%rax), %r14		/* j */
	cmpq	%rdx, %r14
	cmovg	%rdx, %r14
	leaq	(%r14,%rax), %rbp		/* end */
	cmpq	%rdx, %rbp
	cmovg	%rdx, %rbp
	movq	%r14, 136(%rsp)			/* mid */
.Lls_step:
	cmpq	136(%rsp), %rbx
	jge	.Lls_right
	cmpq	%rbp, %r14
	jge	.Lls_left
	movq	%rbx, %rsi
	movq	%r14, %rdi
	shlq	$4, %rsi
	shlq	$4, %rdi
	addq	104(%rsp), %rsi
	addq	104(%rsp), %rdi
	movsd	(%rdi), %xmm0
	ucomisd	(%rsi), %xmm0
	ja	.Lls_left
	jb	.Lls_right
	movq	8(%rdi), %rdi
	movq	8(%rsi), %rsi
	movq	16(%rdi), %rdi
	movq	16(%rsi), %rsi
	cmpq	$0, 56(%rsp)
	jne	.Lls_left			/* the same number: the first one stays first */
	call	qcmp
	testl	%eax, %eax
	js	.Lls_right
.Lls_left:
	movq	%rbx, %rsi
	incq	%rbx
	jmp	.Lls_put
.Lls_right:
	cmpq	%rbp, %r14
	jge	.Lls_ran
	movq	%r14, %rsi
	incq	%r14
.Lls_put:
	shlq	$4, %rsi
	addq	104(%rsp), %rsi
	movdqu	(%rsi), %xmm0
	movq	128(%rsp), %rdi
	incq	128(%rsp)
	shlq	$4, %rdi
	addq	112(%rsp), %rdi
	movups	%xmm0, (%rdi)
	jmp	.Lls_step
.Lls_ran:
	movq	%rbp, 128(%rsp)
	jmp	.Lls_run
.Lls_swap:
	movq	104(%rsp), %rax
	movq	112(%rsp), %rdx
	movq	%rdx, 104(%rsp)
	movq	%rax, 112(%rsp)
	shlq	$1, 120(%rsp)
	jmp	.Lls_pass
.Lls_done:
	movl	96(%rsp), %edi
	call	tx_vals
	movq	%rax, %rbp
	xorl	%ebx, %ebx
1:	cmpq	96(%rsp), %rbx
	jge	2f
	movq	%rbx, %rsi
	shlq	$4, %rsi
	addq	104(%rsp), %rsi
	movq	8(%rsi), %rsi
	leaq	(%rbx,%rbx,4), %rdi
	leaq	(%rbp,%rdi,8), %rdi
	movdqu	(%rsi), %xmm0
	movdqu	16(%rsi), %xmm1
	movq	32(%rsi), %rax
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rax, 32(%rdi)
	incq	%rbx
	jmp	1b
2:	movq	104(%rsp), %rdi			/* the lower half is what malloc gave */
	movq	112(%rsp), %rax
	cmpq	%rax, %rdi
	cmova	%rax, %rdi
	call	free@PLT
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%rbp, 24(%r15)
	movq	96(%rsp), %rax
	movl	%eax, 32(%r15)
	movl	$0, 36(%r15)
	addq	$144, %rsp
	popq	%rbp
	ret
.Lls_free:
	movq	104(%rsp), %rdi
	call	free@PLT
.Lls_bad:
	leaq	tx_lsbad(%rip), %rdi
	xorl	%eax, %eax
	call	die

	.section	.rodata
	.globl	n_list_sort
n_list_sort: .string "list_sort"
tx_lsbad: .string "list_sort(xs, how): a list of texts and 0 or 1"
	.text

	.globl	h_str_split
h_str_split:
	pushq	%rbp
	subq	$32, %rsp			/* 0 array · 8 len sep · 16 count */
	movl	$2, %edi
	call	sp_need
	call	tx_two
	call	tx_count
	incl	%eax
	movl	%eax, 16(%rsp)
	movl	%eax, %edi
	call	tx_vals
	movq	%rax, (%rsp)
	movq	%rax, %rbp
	movq	%r14, %rdi
	call	strlen@PLT
	movq	%rax, 8(%rsp)
1:	movq	%rbx, %rdi
	movq	%r14, %rsi
	cmpq	$0, 8(%rsp)
	je	2f
	call	strstr@PLT
	testq	%rax, %rax
	je	2f
	movq	%rax, 24(%rsp)
	subq	%rbx, %rax
	leaq	1(%rax), %rdi
	call	aalloc				/* zeroed: the end is there */
	movl	$2, (%rbp)
	movq	%rax, 16(%rbp)
	addq	$40, %rbp
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	24(%rsp), %rdx
	subq	%rbx, %rdx
	movq	24(%rsp), %rbx
	addq	8(%rsp), %rbx
	call	memcpy@PLT
	jmp	1b
2:	movq	%rbx, %rdi
	call	astr
	movl	$2, (%rbp)
	movq	%rax, 16(%rbp)
	movq	(%rsp), %rax
	movl	16(%rsp), %esi
	call	tx_list
	addq	$32, %rsp
	popq	%rbp
	ret

	.globl	h_str_join
h_str_join:
	pushq	%rbp
	subq	$48, %rsp			/* 0 Val · 40 result */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	tx_strs
	movl	$1, %edi
	call	sp_args
	movq	%rax, %r14
	movq	%rax, %rdi
	call	strlen@PLT
	movslq	32(%rsp), %rbp
	imulq	%rax, %rbp
	xorl	%ebx, %ebx
1:	cmpl	32(%rsp), %ebx
	jge	2f
	leaq	(%rbx,%rbx,4), %rax
	movq	24(%rsp), %rcx
	movq	16(%rcx,%rax,8), %rdi
	call	strlen@PLT
	addq	%rax, %rbp
	incl	%ebx
	jmp	1b
2:	leaq	1(%rbp), %rdi
	call	aalloc
	movq	%rax, 40(%rsp)
	movq	%rax, %rbp
	xorl	%ebx, %ebx
3:	cmpl	32(%rsp), %ebx
	jge	5f
	testl	%ebx, %ebx
	je	4f
	movq	%rbp, %rdi
	movq	%r14, %rsi
	call	stpcpy@PLT
	movq	%rax, %rbp
4:	leaq	(%rbx,%rbx,4), %rax
	movq	24(%rsp), %rcx
	movq	16(%rcx,%rax,8), %rsi
	movq	%rbp, %rdi
	call	stpcpy@PLT
	movq	%rax, %rbp
	incl	%ebx
	jmp	3b
5:	movq	40(%rsp), %rax
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$48, %rsp
	popq	%rbp
	ret

	.globl	h_args
h_args:
	pushq	%rbp
	subq	$16, %rsp
	xorl	%edi, %edi
	call	sp_need
	movl	tx_argc(%rip), %edi
	call	tx_vals
	movq	%rax, (%rsp)
	movq	%rax, %rbp
	xorl	%ebx, %ebx
1:	cmpl	tx_argc(%rip), %ebx
	jge	2f
	movq	tx_argv(%rip), %rax
	movq	(%rax,%rbx,8), %rdi
	call	astr
	movl	$2, (%rbp)
	movq	%rax, 16(%rbp)
	addq	$40, %rbp
	incl	%ebx
	jmp	1b
2:	movq	(%rsp), %rax
	movl	%ebx, %esi
	call	tx_list
	addq	$16, %rsp
	popq	%rbp
	ret

	.globl	h_exit
h_exit:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, %edi
	call	exit@PLT

	.globl	h_file_exists
h_file_exists:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	xorl	%esi, %esi
	call	access@PLT
	xorl	%edi, %edi
	testl	%eax, %eax
	sete	%dil
	addq	$8, %rsp
	jmp	sp_bool

	.globl	h_list_dir
h_list_dir:
	pushq	%rbp
	subq	$16, %rsp			/* 0 names · 8 array */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movq	%rax, %rdi
	movq	%rsp, %rsi
	leaq	tx_nodots(%rip), %rdx
	movq	alphasort@GOTPCREL(%rip), %rcx
	call	scandir@PLT
	testl	%eax, %eax
	js	9f
	movl	%eax, %ebp
	movl	%eax, %edi
	call	tx_vals
	movq	%rax, 8(%rsp)
	xorl	%ebx, %ebx
1:	cmpl	%ebp, %ebx
	jge	2f
	movq	(%rsp), %rax
	movq	(%rax,%rbx,8), %rdi
	addq	$19, %rdi
	call	astr
	leaq	(%rbx,%rbx,4), %rcx
	movq	8(%rsp), %rdx
	movl	$2, (%rdx,%rcx,8)
	movq	%rax, 16(%rdx,%rcx,8)
	movq	(%rsp), %rax
	movq	(%rax,%rbx,8), %rdi
	call	free@PLT
	incl	%ebx
	jmp	1b
2:	movq	(%rsp), %rdi
	call	free@PLT
	movq	8(%rsp), %rax
	movl	%ebp, %esi
	call	tx_list
	addq	$16, %rsp
	popq	%rbp
	ret
9:	leaq	t_dir(%rip), %rdi
	movq	%rbx, %rsi
	xorl	%eax, %eax
	call	al_die
tx_nodots:					/* struct dirent*: keep all but . and .. */
	cmpb	$'.', 19(%rdi)
	jne	1f
	cmpb	$0, 20(%rdi)
	je	2f
	cmpw	$0x002e, 20(%rdi)
	je	2f
1:	movl	$1, %eax
	ret
2:	xorl	%eax, %eax
	ret

	.globl	h_proc_run
h_proc_run:
	pushq	%rbp
	subq	$96, %rsp	/* 0 Val · 40 argv · 48 pipe · 56 stdin fd · 64 pid · 72 status · 80 len · 88 cap */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	tx_strs
	movl	$1, %edi
	call	sp_args
	movq	%rax, %r14
	movslq	32(%rsp), %rbx
	testq	%rbx, %rbx
	je	.Lpr_empty
	leaq	8(,%rbx,8), %rdi
	call	aalloc
	movq	%rax, 40(%rsp)
	xorl	%ecx, %ecx
	movq	24(%rsp), %rdx
1:	movq	16(%rdx), %rsi
	movq	%rsi, (%rax,%rcx,8)
	addq	$40, %rdx
	incq	%rcx
	cmpq	%rbx, %rcx
	jb	1b
	/* stdin comes from memory, so writing it cannot block on the child's output */
	leaq	t_in(%rip), %rdi
	movl	$1, %esi			/* MFD_CLOEXEC */
	call	memfd_create@PLT
	movl	%eax, 56(%rsp)
	movq	%r14, %rdi
	call	strlen@PLT
	movq	%rax, %rbp
2:	testq	%rbp, %rbp
	jle	3f
	movl	56(%rsp), %edi
	movq	%r14, %rsi
	movq	%rbp, %rdx
	call	write@PLT
	testq	%rax, %rax
	jle	3f
	addq	%rax, %r14
	subq	%rax, %rbp
	jmp	2b
3:	movl	56(%rsp), %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	lseek@PLT
	xorl	%edi, %edi
	call	fflush@PLT
	leaq	48(%rsp), %rdi
	movl	$02000000, %esi
	call	pipe2@PLT
	testl	%eax, %eax
	jne	.Lpr_fail
	call	fork@PLT
	testl	%eax, %eax
	js	.Lpr_fail
	jne	4f
	movl	56(%rsp), %edi
	xorl	%esi, %esi
	call	dup2@PLT
	movl	52(%rsp), %edi
	movl	$1, %esi
	call	dup2@PLT
	movq	40(%rsp), %rsi
	movq	(%rsi), %rdi
	call	execvp@PLT
	movl	$127, %edi
	call	_exit@PLT
4:	movl	%eax, 64(%rsp)
	movl	52(%rsp), %edi
	call	close@PLT
	movl	56(%rsp), %edi
	call	close@PLT
	movq	$0, 80(%rsp)
	movq	$65536, 88(%rsp)
	movl	$65536, %edi
	call	malloc@PLT
	movq	%rax, %rbx
5:	movq	88(%rsp), %rdx
	subq	80(%rsp), %rdx
	cmpq	$4096, %rdx
	jae	6f
	shlq	$1, 88(%rsp)
	movq	%rbx, %rdi
	movq	88(%rsp), %rsi
	call	realloc@PLT
	movq	%rax, %rbx
	jmp	5b
6:	decq	%rdx
	movl	48(%rsp), %edi
	movq	80(%rsp), %rsi
	addq	%rbx, %rsi
	call	read@PLT
	testq	%rax, %rax
	jle	7f
	addq	%rax, 80(%rsp)
	jmp	5b
7:	movq	80(%rsp), %rax
	movb	$0, (%rbx,%rax)
	movl	48(%rsp), %edi
	call	close@PLT
	movl	64(%rsp), %edi
	leaq	72(%rsp), %rsi
	xorl	%edx, %edx
	call	waitpid@PLT
	movl	72(%rsp), %ecx
	movl	%ecx, %ebp
	andl	$0x7f, %ebp
	jne	8f
	movl	%ecx, %ebp
	shrl	$8, %ebp
	andl	$0xff, %ebp
	jmp	9f
8:	addl	$128, %ebp
9:	movq	80(%rsp), %rdi
	addq	$24, %rdi
	call	aalloc
	movq	%rax, %r14
	movq	%rax, %rdi
	movq	80(%rsp), %rsi
	addq	$24, %rsi
	leaq	t_res(%rip), %rdx
	movl	%ebp, %ecx
	movq	%rbx, %r8
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rbx, %rdi
	call	free@PLT
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%r14, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$96, %rsp
	popq	%rbp
	ret
.Lpr_empty:
	leaq	t_noargv(%rip), %rdi
	jmp	1f
.Lpr_fail:
	leaq	t_pfail(%rip), %rdi
1:	xorl	%eax, %eax
	call	al_die

/* checker: rdi=name rsi=fn* → eax type (0 = not ours). Dies when the effect is missing. */
	.globl	text_check
/* strcmp for looking names up in tables: nearly always the first letter tells */
	.globl	qcmp
	.type	qcmp, @function
qcmp:
	movzbl	(%rdi), %eax
	movzbl	(%rsi), %ecx
	subl	%ecx, %eax
	je	1f
	ret
1:	jmp	strcmp@PLT
	.size	qcmp, .-qcmp

	.type	text_check, @function
text_check:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	movq	%rsi, %r13
	leaq	tx_tab(%rip), %rbx
1:	cmpb	$0, (%rbx)
	je	8f
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	2f
	addq	$16, %rbx
	jmp	1b
2:	movzbl	15(%rbx), %ecx			/* effect: offset of its flag in the fn */
	testl	%ecx, %ecx
	je	3f
	testq	%r13, %r13
	je	3f
	cmpb	$0, (%r13,%rcx)
	jne	3f
	leaq	t_io(%rip), %rax
	leaq	t_fs(%rip), %rdx
	cmpl	$41, %ecx
	cmove	%rdx, %rax
	leaq	t_eff(%rip), %rdi
	movq	%r12, %rsi
	movq	%rax, %rdx
	xorl	%eax, %eax
	call	al_die
3:	movzbl	14(%rbx), %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	text_check, .-text_check

	.section	.rodata
	/* 14 bytes of name, type (1 I 2 S 3 B 5 L 6 ?), effect flag (40 io 41 fs) */
	.macro	TX name:req, ty:req, eff:req
10:	.ascii	"\name"
	.skip	14-(.-10b), 0
	.byte	\ty, \eff
	.endm
tx_tab:
	TX	str_find, 1, 0
	TX	str_count, 1, 0
	TX	str_replace, 2, 0
	TX	str_trim, 2, 0
	TX	str_split, 5, 0
	TX	str_join, 2, 0
	TX	str_lower, 2, 0
	TX	str_upper, 2, 0
	TX	args, 5, 0
	TX	exit, 6, 40
	TX	file_exists, 3, 41
	TX	list_dir, 5, 41
	TX	proc_run, 2, 40
	TX	map_or, 0, 0
	TX	keys, 5, 0
	TX	json_ok, 3, 0
	TX	push, 5, 0
	TX	list_sort, 5, 0
	TX	px_new, 1, 40
	TX	px_free, 1, 40
	TX	px_sync, 1, 40
	TX	px_save, 1, 40
	TX	px_copy, 1, 40
	TX	px_fade, 1, 40
	TX	px_line, 1, 40
	TX	px_at, 1, 40
	TX	px_scale, 1, 40
	TX	px_load, 1, 41
	TX	px_image, 1, 40
	TX	name_id, 1, 40
	TX	name_of, 2, 40
	TX	mem_ints, 1, 40
	TX	mem_count, 1, 40
	TX	mem_sha, 1, 40
	TX	mem_xor, 1, 40
	TX	big_mont, 1, 40
	TX	big_ninv, 1, 40
	TX	big_add, 1, 40
	TX	big_sub, 1, 40
	TX	big_prog, 1, 40
	TX	big_swap, 1, 40
	TX	big_less, 1, 40
	TX	mem_same, 1, 40
	TX	mem_match, 1, 40
	TX	mem_sponge, 1, 40
	TX	mem_ring, 1, 40
	TX	mem_slh, 1, 40
	TX	mem_unpack, 1, 40
	TX	mem_msgpack, 2, 40
	TX	io_count, 1, 40
	TX	io_lines, 1, 40
	TX	io_last, 1, 40
	TX	io_number, 1, 40
	TX	io_uniq, 1, 40
	TX	io_cmp, 1, 40
	TX	io_copy, 1, 40
	TX	io_grep, 1, 40
	TX	io_sort, 1, 40
	TX	io_walk, 1, 40
	TX	mem_aes, 1, 40
	TX	mem_ghash, 1, 40
	TX	mem_rows, 1, 40
	TX	mem_rev, 1, 40
	TX	mem_unb64, 1, 40
	TX	mem_chacha, 1, 40
	TX	mem_poly, 1, 40
	TX	mem_stretch, 1, 40
	TX	mem_nth, 1, 40
	TX	mem_words, 1, 40
	TX	mem_lex, 1, 40
	TX	px_data, 1, 40
	TX	px_clip, 1, 40
	TX	px_box, 1, 40
	TX	px_ring, 1, 40
	TX	px_text, 1, 40
	TX	px_glyph, 1, 40
	TX	ol_new, 1, 40
	TX	ol_line, 1, 40
	TX	ol_quad, 1, 40
	TX	ol_mask, 1, 40
	TX	mem_be, 1, 40
	TX	str_code, 1, 0
	TX	str_chr, 2, 0
	TX	ffi_lib, 1, 40
	TX	ffi_sym, 1, 40
	TX	ffi_call, 1, 40
	TX	ffi_callf, 4, 40
	TX	ffi_int, 1, 40
	TX	ffi_mem, 1, 40
	TX	ffi_free, 1, 40
	TX	ffi_get, 1, 40
	TX	ffi_put, 1, 40
	TX	ffi_getf, 4, 40
	TX	ffi_putf, 1, 40
	TX	ffi_str, 2, 40
	TX	to_float, 4, 0
	TX	to_int, 1, 0
	TX	str_hex, 1, 0
	.byte	0
	.globl	n_str_find, n_str_count, n_str_replace, n_str_trim, n_str_split, n_str_join
	.globl	n_str_lower, n_str_upper
n_str_lower: .string "str_lower"
n_str_upper: .string "str_upper"
	.globl	n_args, n_exit, n_file_exists, n_list_dir, n_proc_run
n_str_find: .string "str_find"
n_str_count: .string "str_count"
n_str_replace: .string "str_replace"
n_str_trim: .string "str_trim"
n_str_split: .string "str_split"
n_str_join: .string "str_join"
n_args:	.string	"args"
n_exit:	.string	"exit"
n_file_exists: .string "file_exists"
n_list_dir: .string "list_dir"
n_proc_run: .string "proc_run"
t_ws:	.string	" \t\n\r\v\f"
t_in:	.string	"lyn-stdin"
t_res:	.string	"Tn|%d|%s"
t_need:	.string	"need a list of Str"
t_dir:	.string	"list_dir: cannot open %s"
t_noargv: .string "proc_run: empty argv"
t_pfail: .string "proc_run: cannot start a process"
t_io:	.string	"io"
t_fs:	.string	"fs"
t_eff:	.string	"E311: %s needs / %s"
	.bss
	.align	8
	.globl	tx_argv, tx_argc
tx_argv: .skip	8
tx_argc: .skip	4
