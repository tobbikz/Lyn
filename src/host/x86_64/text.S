/* text.S — what scripts need so they can be written in Lyn: text search and editing,
 * arguments, directories, and processes without a shell (#539).
 *
 *   str_find(s, sub) > I            index or -1        str_count(s, sub) > I
 *   str_replace(s, old, new) > S    every match        str_trim(s) > S
 *   str_lower(s) / str_upper(s) > S, ASCII
 *   str_split(s, sep) > L[S]        str_join(xs, sep) > S
 *   str_* count bytes. By letters: txt_len(s) > I   txt_slice(s, from, to) > S   txt_list(s) > L[S]
 *   push(xs, v) > L                 xs with v at the end
 *   args() > L[S]                   after `lyn FILE`   exit(code) / io
 *   file_exists(p) > B / fs         list_dir(p) > L[S] / fs, sorted
 *   proc_run(argv, stdin) > S / io  no shell; "CODE|STDOUT"
 *   sql_ask(question, values) > S / io, pg_ask: in kits.S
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
9:	movl	(%rsp), %eax
	call	sp_first1
	leaq	w_l(%rip), %rsi
	jmp	sp_wrong
	.section	.rodata
	.globl	n_push
n_push:	.string	"push"
	.text

/* ---- texts by letters, not by bytes: a letter is a whole UTF-8 sequence, and a byte that is not part of a good one counts as one ---- */

/* rsi where a letter begins > rax how many bytes it has (0 at the end). Only rcx rdx are lost */
	.type	tx_letter, @function
tx_letter:
	movzbl	(%rsi), %ecx
	xorl	%eax, %eax
	testl	%ecx, %ecx
	je	9f
	incl	%eax
	cmpl	$0xc2, %ecx
	jb	9f
	movl	$2, %edx
	cmpl	$0xe0, %ecx
	jb	1f
	incl	%edx
	cmpl	$0xf0, %ecx
	jb	1f
	incl	%edx
	cmpl	$0xf4, %ecx
	ja	9f
1:	movl	$1, %ecx
2:	movzbl	(%rsi,%rcx), %eax		/* the rest are 10xxxxxx */
	andl	$0xc0, %eax
	cmpl	$0x80, %eax
	movl	$1, %eax
	jne	9f
	incl	%ecx
	cmpl	%edx, %ecx
	jb	2b
	movl	%edx, %eax
9:	ret

/* txt_len(s) > I: letters in it */
	.globl	h_txt_len
h_txt_len:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rsi
	xorl	%edi, %edi
1:	call	tx_letter
	testl	%eax, %eax
	je	2f
	addq	%rax, %rsi
	incq	%rdi
	jmp	1b
2:	addq	$8, %rsp
	jmp	sp_int

/* txt_slice(s, from, to) > S: letters from up to to, that is not in it. Outside of the text there is nothing, as in str_slice */
	.globl	h_txt_slice
h_txt_slice:
	pushq	%rbp
	subq	$32, %rsp
	movl	$3, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, (%rsp)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, 8(%rsp)
	movl	$2, %edi
	call	sp_argi
	movq	%rax, %rdi
	movq	(%rsp), %rsi
	movq	8(%rsp), %r8
	xorl	%r9d, %r9d
1:	cmpq	%r8, %r9			/* to the first */
	jge	2f
	call	tx_letter
	testl	%eax, %eax
	je	2f
	addq	%rax, %rsi
	incq	%r9
	jmp	1b
2:	movq	%rsi, %rbx
3:	cmpq	%rdi, %r9
	jge	4f
	call	tx_letter
	testl	%eax, %eax
	je	4f
	addq	%rax, %rsi
	incq	%r9
	jmp	3b
4:	movq	%rsi, %r14
	subq	%rbx, %r14
	leaq	1(%r14), %rdi
	call	aalloc
	movq	%rax, %rbp
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%r14, %rdx
	call	memcpy@PLT
	movb	$0, (%rbp,%r14)
	movl	$2, (%r15)
	movq	$0, 8(%r15)
	movq	%rbp, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$32, %rsp
	popq	%rbp
	ret

/* txt_list(s) > L[S]: its letters, one by one: %c~txt_list(s){...} */
	.globl	h_txt_list
h_txt_list:
	pushq	%rbp
	subq	$32, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx
	movq	%rax, %rsi
	xorl	%edi, %edi
1:	call	tx_letter
	testl	%eax, %eax
	je	2f
	addq	%rax, %rsi
	incq	%rdi
	jmp	1b
2:	movq	%rdi, %r14
	call	tx_vals
	movq	%rax, %rbp
	movq	%rax, (%rsp)
	movl	%r14d, 8(%rsp)
3:	decq	%r14
	js	4f
	movl	$5, %edi
	call	aalloc				/* a letter and its end; it is all zeros */
	movl	$0, (%rax)
	movb	$0, 4(%rax)
	movl	$2, (%rbp)
	movq	%rax, 16(%rbp)
	movq	%rax, %r8
	movq	%rbx, %rsi
	call	tx_letter
	xorl	%ecx, %ecx
5:	movzbl	(%rbx,%rcx), %edx
	movb	%dl, (%r8,%rcx)
	incl	%ecx
	cmpl	%eax, %ecx
	jb	5b
	addq	%rax, %rbx
	addq	$40, %rbp
	jmp	3b
4:	movq	(%rsp), %rax
	movl	8(%rsp), %esi
	addq	$32, %rsp
	popq	%rbp
	jmp	tx_list
	.section .rodata
	.globl	n_txt_len, n_txt_slice, n_txt_list
n_txt_len: .string "txt_len"
n_txt_slice: .string "txt_slice"
n_txt_list: .string "txt_list"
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
9:	leaq	w_texts(%rip), %rsi
	jmp	sp_wrong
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
	leaq	w_i(%rip), %rsi
	cmpl	$1, 48(%rsp)
	jne	sp_wrong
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
	movl	(%rsp), %eax
	call	sp_first1
	leaq	w_texts(%rip), %rsi
	jmp	sp_wrong

	.section	.rodata
	.globl	n_list_sort
n_list_sort: .string "list_sort"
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
	leaq	alphasort(%rip), %rcx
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

/* What another program gets by its input waits in memory: it has no name in any folder, and writing it cannot block on what that program says.
 * tx_mem > eax the file, below 0 when there is none.  tx_feed: edi the file, rsi a text, that goes at its end > eax 0 when all of it is there */
	.globl	tx_mem
	.type	tx_mem, @function
tx_mem:
	leaq	t_in(%rip), %rdi
	movl	$1, %esi			/* MFD_CLOEXEC */
	jmp	memfd_create@PLT
	.size	tx_mem, .-tx_mem

	.globl	tx_feed
	.type	tx_feed, @function
tx_feed:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movq	%rsi, %r12
	movq	%rsi, %rdi
	call	strlen@PLT
	movq	%rax, %r13
1:	testq	%r13, %r13
	je	2f
	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	write@PLT
	testq	%rax, %rax
	jle	2f
	addq	%rax, %r12
	subq	%rax, %r13
	jmp	1b
2:	xorl	%eax, %eax
	testq	%r13, %r13
	setne	%al
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	tx_feed, .-tx_feed

/* in the new process: the file edi goes to the place esi (0 1 2) and stays open. It may be there already, when this program was started without it */
	.type	tx_to, @function
tx_to:
	cmpl	%edi, %esi
	jne	dup2@PLT
	movl	$2, %esi
	xorl	%edx, %edx
	jmp	fcntl@PLT
	.size	tx_to, .-tx_to

/* tx_run: a program without a shell, to its end. rdi what to run and its arguments (pointers and a zero), esi the file of tx_mem, which it closes, edx
 * where its errors go: a file of tx_mem made after that one, -1 to where ours go, -2 nowhere > rax what it wrote (of malloc, with a zero after it; 0: it could not be started), rdx how much, ecx how it ended: 127 when there is
 * no such program, 128 and the signal when one ended it */
	.globl	tx_run
	.type	tx_run, @function
tx_run:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%rbp
	subq	$32, %rsp	/* 0 pipe · 8 status · 12 pid · 16 len · 24 cap */
	movq	%rdi, %r12
	movl	%esi, %r13d
	movl	%edx, %r14d
	movl	%r13d, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	lseek@PLT
	xorl	%edi, %edi
	call	fflush@PLT
	leaq	(%rsp), %rdi
	movl	$02000000, %esi
	call	pipe2@PLT
	testl	%eax, %eax
	jne	.Ltr_fail
	call	fork@PLT
	testl	%eax, %eax
	js	.Ltr_fail
	jne	4f
	movl	%r13d, %edi
	xorl	%esi, %esi
	call	tx_to
	movl	%r14d, %edi
	cmpl	$-1, %r14d
	je	2f
	jg	1f
	leaq	t_null(%rip), %rdi
	movl	$1, %esi
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %edi
1:	movl	$2, %esi
	call	tx_to
2:	movl	4(%rsp), %edi			/* the last one: when this program has no output, its place may be of one of the others */
	movl	$1, %esi
	call	tx_to
3:	movq	%r12, %rsi
	movq	(%rsi), %rdi
	leaq	t_self(%rip), %rax		/* a name with a byte 1 before is of a tool of ours, that this same program runs (native_try) */
	cmpb	$1, (%rdi)
	cmoveq	%rax, %rdi
	call	execvp@PLT
	movl	$127, %edi
	call	_exit@PLT
4:	movl	%eax, 12(%rsp)
	movl	4(%rsp), %edi
	call	close@PLT
	movl	%r13d, %edi
	call	close@PLT
	movq	$0, 16(%rsp)
	movq	$65536, 24(%rsp)
	movl	$65536, %edi
	call	malloc@PLT
	movq	%rax, %rbx
5:	movq	24(%rsp), %rdx
	subq	16(%rsp), %rdx
	cmpq	$4096, %rdx
	jae	6f
	shlq	$1, 24(%rsp)
	movq	%rbx, %rdi
	movq	24(%rsp), %rsi
	call	realloc@PLT
	movq	%rax, %rbx
	jmp	5b
6:	decq	%rdx
	movl	(%rsp), %edi
	movq	16(%rsp), %rsi
	addq	%rbx, %rsi
	call	read@PLT
	testq	%rax, %rax
	jle	7f
	addq	%rax, 16(%rsp)
	jmp	5b
7:	movq	16(%rsp), %rax
	movb	$0, (%rbx,%rax)
	movl	(%rsp), %edi
	call	close@PLT
	movl	12(%rsp), %edi
	leaq	8(%rsp), %rsi
	xorl	%edx, %edx
	call	waitpid@PLT
	movl	8(%rsp), %eax
	movl	%eax, %ecx
	andl	$0x7f, %ecx
	jne	8f
	movl	%eax, %ecx
	shrl	$8, %ecx
	andl	$0xff, %ecx
	jmp	9f
8:	addl	$128, %ecx
9:	movq	%rbx, %rax
	movq	16(%rsp), %rdx
	jmp	10f
.Ltr_fail:
	xorl	%eax, %eax
10:	addq	$32, %rsp
	popq	%rbp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	tx_run, .-tx_run

	.globl	h_proc_run
h_proc_run:
	pushq	%rbp
	subq	$96, %rsp	/* 0 Val · 40 argv · 56 stdin fd · 80 len */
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
	call	tx_mem
	movl	%eax, 56(%rsp)
	movl	%eax, %edi
	movq	%r14, %rsi
	call	tx_feed
	movq	40(%rsp), %rdi
	movl	56(%rsp), %esi
	movl	$-1, %edx
	call	tx_run
	testq	%rax, %rax
	je	.Lpr_fail
	movq	%rax, %rbx
	movq	%rdx, 80(%rsp)
	movl	%ecx, %ebp
movq	80(%rsp), %rdi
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
	xorl	%eax, %eax
	cmpq	%rsi, %rdi
	je	2f
	movzbl	(%rdi), %eax
	movzbl	(%rsi), %ecx
	subl	%ecx, %eax
	je	1f
2:	ret
1:	jmp	strcmp@PLT
	.size	qcmp, .-qcmp

	.globl	text_check
/* --check: rdi a call, rsi the function that it is in (0 outside of any). Ends the program when nothing has that name, when it takes
 * another number of arguments, or when it does what this function does not say that it does. The arguments of a function of the program
 * are looked at by check_user_args */
	.globl	call_check
	.type	call_check, @function
call_check:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$264, %rsp
	andq	$-16, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	24(%rbx), %r13
	movq	%r13, %rdi			/* a closure in a variable */
	call	ty_find
	cmpl	$-1, %eax
	jne	.Lcc_ok
	movq	%r13, %rdi
	movl	$'.', %esi
	call	strrchr@PLT
	movq	%rax, %r14
	testq	%rax, %rax
	je	1f
	subq	%r13, %rax			/* x.method(): x is a variable */
	cmpq	$250, %rax
	ja	.Lcc_ok
	movq	%rsp, %rdi
	movq	%r13, %rsi
	movq	%rax, %rdx
	movb	$0, (%rsp,%rax)
	call	memcpy@PLT
	movq	%rsp, %rdi
	call	ty_find
	cmpl	$-1, %eax
	jne	.Lcc_ok
	jmp	2f
1:	movq	%r13, %rdi			/* the ones that a function of the program cannot replace */
	call	cs_core
	testl	%eax, %eax
	jne	.Lcc_core
2:	movq	%r13, %rdi
	call	find_fn
	testq	%rax, %rax
	je	3f
	testq	%r12, %r12			/* what it does, its caller does */
	je	.Lcc_ok
	xorl	%ecx, %ecx
21:	cmpb	$0, 40(%rax,%rcx)
	je	22f
	cmpb	$0, 40(%r12,%rcx)
	je	.Lcc_effect
22:	incl	%ecx
	cmpl	$3, %ecx
	jb	21b
	jmp	.Lcc_ok
3:	movq	%r13, %rdi
	call	mv_call				/* what a module remembers: values.S */
	jne	31f
	testq	%r12, %r12
	je	.Lcc_ok
	testb	$2, 45(%r12)
	jne	.Lcc_ok
	movq	32(%rbx), %rax			/* its name is that of the call in the last argument */
	movl	40(%rbx), %ecx
	movq	-8(%rax,%rcx,8), %rax
	movq	24(%rax), %r13
	addq	$2, %r13
	cmpq	$2, %r13			/* inside of a closure nobody knows them: rk_does */
	jne	32f
	leaq	mv_some(%rip), %r13
32:
	movl	$3, %ecx
	jmp	.Lcc_effect
31:	movq	%r13, %rdi
	call	sp_row
	testq	%rax, %rax
	je	.Lcc_core
	movq	8(%rax), %rdi
	movq	%r13, %rsi
	leaq	h_notyet(%rip), %rcx
	cmpq	%rcx, %rdi
	je	not_yet
	leaq	h_nomark(%rip), %rcx
	cmpq	%rcx, %rdi
	je	no_mark
	call	cc_takes
	jmp	.Lcc_count
.Lcc_core:					/* names that are not in sp_tab: here with how many they take */
	movq	%r13, %rdi
	call	sp_row
	testq	%rax, %rax
	je	1f
	leaq	h_nomark(%rip), %rcx
	movq	%r13, %rsi
	cmpq	%rcx, 8(%rax)
	je	no_mark
1:	leaq	cc_tab(%rip), %r14
4:	movzbl	(%r14), %eax
	testl	%eax, %eax
	je	5f
	leaq	1(%r14), %rdi
	movq	%r13, %rsi
	call	qcmp
	testl	%eax, %eax
	movzbl	(%r14), %eax
	leal	-'0'(%rax), %eax
	je	.Lcc_count
	leaq	1(%r14), %rdi
	call	strlen@PLT
	leaq	2(%r14,%rax), %r14
	jmp	4b
5:	movq	%r13, %rdi
	call	surf_is_ctor
	testl	%eax, %eax
	jne	.Lcc_ok
	movq	%r13, %rdi
	call	surf_variant_there
	testq	%rax, %rax
	jne	.Lcc_ok
	movq	%r13, %rdi
	movl	$'.', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	leaq	cc_none(%rip), %rdi
	movq	%r13, %rsi
	je	9f
	call	cc_kept
	je	not_yet
	call	nm_way
	jne	no_mark
	movq	%r13, %rsi
	movq	%rsi, %rdi
	movl	$'.', %esi
	call	strrchr@PLT
	movq	%r13, %rsi
	movb	$0, (%rax)
	leaq	1(%rax), %rdx
	leaq	cc_member(%rip), %rdi
9:	xorl	%eax, %eax
	call	die
.Lcc_count:					/* eax how many it takes, -1 any */
	testl	%eax, %eax
	js	.Lcc_ok
	cmpl	40(%rbx), %eax
	je	.Lcc_ok
	leaq	cc_many(%rip), %rdi
	movq	%r13, %rsi
	movl	%eax, %edx
	movl	40(%rbx), %ecx
	jmp	9b
.Lcc_effect:
	leaq	cc_eff(%rip), %rdx
	leaq	(%rdx,%rcx,4), %rdx
	cmpl	$3, %ecx
	jb	1f
	leaq	rk_state(%rip), %rdx
1:	leaq	t_eff(%rip), %rdi
	movq	%r13, %rsi
	jmp	9b
.Lcc_ok:
	movq	%rbp, %rsp
	popq	%rbp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	call_check, .-call_check

/* is rsi, module.name, one that a module of src/lang keeps for what is not made yet? > ZF. rax rsi are kept */
	.type	cc_kept, @function
cc_kept:
	leaq	cc_later(%rip), %rdi
1:	cmpb	$0, (%rdi)
	je	8f
	xorl	%ecx, %ecx
2:	movzbl	(%rdi,%rcx), %edx
	cmpb	(%rsi,%rcx), %dl
	jne	3f
	incq	%rcx
	testb	%dl, %dl
	jne	2b
	ret
3:	testb	%dl, %dl			/* one that ends in a point has all of that module */
	jne	4f
	cmpb	$'.', -1(%rdi,%rcx)
	jne	5f
	ret
4:	incq	%rcx
	cmpb	$0, (%rdi,%rcx)
	jne	4b
5:	leaq	1(%rdi,%rcx), %rdi
	jmp	1b
8:	testq	%rsp, %rsp
	ret
	.size	cc_kept, .-cc_kept

/* rdi a handler > eax how many arguments it wants, -1 when it does not say so at once. It is read from its own code: the first call
 * is sp_need with a number in edi, or rs_args with a text that has a letter for each */
	.type	cc_takes, @function
cc_takes:
	xorl	%ecx, %ecx
	movl	$-1, %eax
	xorl	%r9d, %r9d			/* a text that was loaded in rdi */
1:	cmpl	$48, %ecx
	jae	9f
	cmpb	$0xe8, (%rdi,%rcx)
	je	4f
	cmpb	$0xbf, (%rdi,%rcx)		/* mov edi, n */
	jne	2f
	movl	1(%rdi,%rcx), %edx
	cmpl	$32, %edx
	ja	3f
	movl	%edx, %eax
	addl	$5, %ecx
	jmp	1b
2:	movl	(%rdi,%rcx), %edx
	cmpw	$0xff31, %dx			/* xor edi, edi */
	jne	21f
	xorl	%eax, %eax
	addl	$2, %ecx
	jmp	1b
21:	andl	$0xffffff, %edx
	cmpl	$0x3d8d48, %edx			/* lea rdi, text */
	jne	3f
	movslq	3(%rdi,%rcx), %rdx
	leaq	7(%rdi,%rcx), %r9
	addq	%rdx, %r9
	addl	$7, %ecx
	jmp	1b
3:	incl	%ecx
	jmp	1b
4:	movslq	1(%rdi,%rcx), %rdx
	leaq	5(%rdi,%rcx), %r8
	addq	%rdx, %r8
	leaq	sp_need(%rip), %rdx
	cmpq	%rdx, %r8
	je	9f
	movl	$-1, %eax
	leaq	rs_args(%rip), %rdx
	cmpq	%rdx, %r8
	jne	9f
	testq	%r9, %r9
	je	9f
	movq	%r9, %rdi
	subq	$8, %rsp
	call	strlen@PLT
	addq	$8, %rsp
9:	ret
	.section	.rodata
	.globl	n_notyet
	.globl	nm_no
nm_no:	.string	"E330: `%s` is not there any more: %s (docs/MARKS.md, #833)"
nm_asks: .string "the mark is of the type and not of the text, and `lyn --check` says where something that comes from outside gets to"
nm_goes: .string "write a verifier, that looks at it for one use: f/file_name(s:Tn[S])>V[S,path]"
nm_from: .string "what comes from outside is marked by itself, and `taint(x)` or, for a guess, `infer(x)` marks anything else"
nm_prob: .string "`infer(x)` marks a guess, and its chance goes beside it, in a field of a record"
	.globl	nm_tab
	.balign	8
nm_tab:	.quad	nm_n1, nm_asks, nm_n2, nm_asks, nm_n3, nm_asks, nm_n4, nm_goes, nm_n5, nm_goes, nm_n6, nm_goes, nm_n7, nm_goes, nm_n8, nm_from, nm_n9, nm_prob
	.quad	nm_n10, nm_goes, nm_n11, nm_asks, nm_n12, nm_asks, nm_n13, nm_from, 0
nm_n1:	.string	"is_tainted"
nm_n2:	.string	"is_foreign"
nm_n3:	.string	"epi_tag"
nm_n4:	.string	"epi_unwrap"
nm_n5:	.string	"verify_gate"
nm_n6:	.string	"verified"
nm_n7:	.string	"boundary_admit"
nm_n8:	.string	"foreign"
nm_n9:	.string	"infer_p"
nm_n10:	.string	"hf.clear"
nm_n11:	.string	"hf.tag"
nm_n12:	.string	"ns.verified_tag"
nm_n13:	.string	"hf.infer"
n_notyet: .string "E330: `%s` does not exist yet: the name is reserved (#761)"
cc_later: .string "bio.", "med.", "domains.", "tl.sandbox_ok", "tl.equiv_ok", "tr.sign", "ns.dry_ok", "ns.cap_enter", "hf.dry", "ag.sandbox_note", "ag.check_before_run"
	.string	"doors.", "quantum.", "speed.", "pl.available", "pl.metrics", "pl.fleet_ok", "pl.prefer_lyn", "pl.planetary", "ml.available", "ml.jvp", "ml.device"
	.string	"ml.stream_poll", "ml.sample_uniform", "ml.py_mean_door", "stats.available", "tensor.available", "sql.available", "sql.dry", "llm_gate.available"
	.string	"xc.available", "xc.pain", "xc.entropy", "xc.reflex", "ag.dense_ok", "ns.prune", "ns.inspect", "ns.latent_hit", "tr.rep", "hf.seed", "ph.stream_n"
	.byte	0
cc_none: .string "E300: there is no function `%s`"
cc_member: .string "E300: module `%s` has no member `%s`"
cc_many: .string "E303: %s takes %d arguments, not %d"
cc_eff:	.ascii	"io\0\0fs\0\0net\0"
cc_tab:						/* `/` is any number */
	.irp	n, 1print, 3str_slice, 2str_contains, 2str_concat, 1str_len, 1abs, 3clamp, 1list_sum, 1list_rev, 1speak_k_sum, 1speak_k_r_sum, 0speak_k_ok, 0speak_k_ping, 0speak_k_pong, 0speak_k_goal, 0speak_k_step, 0speak_r_I, 0speak_r_S, 0speak_r_U, 0speak_b_none, 3join3, 1read_file, 1read_file_soft, 2write_file, 1env_get, 1intent_k, 1taint, 1dbg, 1is_tainted, 1epi_tag, 1epi_unwrap, 1verify_gate, 1http_get, 1wire_inbox_put, 0wire_inbox_last, 3h_offer, 3handshake_offer, 1h_claim, 1handshake_claim, 0h_clear, 0handshake_clear, 5wire_out
	.string	"\n"
	.endr
	.irp	n, 1py_call, 1sql_eval, 1sh_eval, 1js_eval, 1c_eval, 1asm_eval, 1pg_eval, 1lua_eval, 1perl_eval, 1deno_eval, 1html_eval, 1css_eval, 2html_write, 2css_write, 1browser_eval, 1assert, 1str_int, 2wrapping_add, 2wrapping_sub, 2wrapping_mul, 1is_foreign
	.string	"\n"
	.endr
	.irp	n, 1len, 3list_set, 1list_pop, 3list_slice, 1str_float, 5intent, 1intent_ok, 1intent_wire, 1intent_parse, 2list_map, 2list_filter, 0map_new, 3map_set, 2map_get, 1json_parse, 2json_read, 1defer?, 1json_stringify, 2str_format, /grad, /jvp, /grad_rev, /vjp, 2get, 2range, 1loan, 2or_else, 1Some, 1Ok, 1Err
	.string	"\n"
	.endr
	.byte	0
	.text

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
	TX	sql_ask, 2, 40
	TX	pg_ask, 2, 40
	TX	map_or, 0, 0
	TX	bytes, 0, 0
	TX	byte_at, 1, 0
	TX	byte_put, 0, 0
	TX	bytes_cut, 0, 0
	TX	bytes_join, 0, 0
	TX	big_at, 1, 0
	TX	little_at, 1, 0
	TX	big_put, 0, 0
	TX	little_put, 0, 0
	TX	text_of, 0, 0
	TX	read_bytes, 0, 41
	TX	write_bytes, 2, 41
	TX	mem_bytes, 0, 0
	TX	bytes_mem, 1, 0
	TX	map_at, 0, 0
	TX	map_del, 0, 0
	TX	keys, 5, 0
	TX	json_ok, 3, 0
	TX	json_read, 0, 0
	TX	defer?, 3, 0
	TX	push, 5, 0
	TX	list_sort, 5, 0
	TX	px_new, 1, 40
	TX	px_free, 1, 40
	TX	box, 0, 0
	TX	box_get, 0, 0
	TX	box_set, 0, 0
	TX	box_at, 0, 0
	TX	box_put, 0, 0
	TX	box_push, 0, 0
	TX	box_len, 1, 0
	TX	box//at, 1, 0
	TX	box//get, 1, 0
	TX	box_find, 0, 0
	TX	box_or, 0, 0
	TX	sys_as, 6, 40
	TX	sys_clock, 1, 40
	TX	stack_new, 1, 40
	TX	stack_go, 1, 40
	TX	stack_gave, 6, 40
	TX	stack_free, 1, 40
	TX	stack_room, 1, 40
	TX	keep_new, 1, 40
	TX	keep_get, 6, 40
	TX	keep_free, 1, 40
	TX	gc_times, 1, 40
	TX	mem_rest, 1, 40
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
	TX	mem_le, 1, 40
	TX	mem_put_be, 1, 40
	TX	mem_put_le, 1, 40
	TX	str_packed, 1, 0
	TX	bit_or, 1, 0
	TX	bit_xor, 1, 0
	TX	bit_and, 1, 0
	TX	shl, 1, 0
	TX	shr, 1, 0
	TX	shr0, 1, 0
	TX	mod, 1, 0
	TX	bit_not, 1, 0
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
	TX	txt_len, 1, 0
	TX	sin, 4, 0
	TX	cos, 4, 0
	TX	tan, 4, 0
	TX	asin, 4, 0
	TX	acos, 4, 0
	TX	atan, 4, 0
	TX	atan2, 4, 0
	TX	exp, 4, 0
	TX	ln, 4, 0
	TX	pow, 4, 0
	TX	sqrt, 4, 0
	TX	floor, 4, 0
	TX	ceil, 4, 0
	TX	fma, 4, 0
	TX	txt_slice, 2, 0
	TX	txt_list, 5, 0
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
	.globl	n_sql_ask, n_pg_ask
n_sql_ask: .string "sql_ask"
n_pg_ask: .string "pg_ask"
t_ws:	.string	" \t\n\r\v\f"
t_in:	.string	"lyn-stdin"
t_res:	.string	"%d|%s"
t_dir:	.string	"E517: list_dir: cannot open %s"
t_self:	.string	"/proc/self/exe"
t_null:	.string "/dev/null"
t_noargv: .string "E517: proc_run: there is no program in the list"
t_pfail: .string "E519: proc_run: cannot start a process"
t_io:	.string	"io"
t_fs:	.string	"fs"
t_eff:	.string	"E311: %s needs / %s"
	.bss
	.align	8
	.globl	tx_argv, tx_argc
tx_argv: .skip	8
tx_argc: .skip	4
