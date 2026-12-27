/* #1009: --check compares public functions with FILE.api saved before.
 * A public function that now takes more fails, unless the source says "accepts less NAME".
 * A private function may change. No .api file: nothing to compare.
 */
	.section .note.GNU-stack,"",@progbits
	.bss
	.balign 8
ls_src:	.skip 8
ls_api:	.skip 8
	.globl	less_path
less_path: .skip 8
	.text

/* rdi path of the .lyn file. eax 1 when a public function accepts less and the change is not named. */
	.globl	less_check
	.type	less_check, @function
less_check:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$2112, %rsp			/* 0 path, 1024 line, 1600 name */
	movq	%rdi, %r12
	movq	%rsp, %rdi
	movl	$1024, %esi
	leaq	ls_api_fmt(%rip), %rdx
	movq	%r12, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	/* app.lyn -> app.api */
	movq	%rsp, %rdi
	call	strlen@PLT
	cmpq	$4, %rax
	jbe	.Lls_ok
	leaq	-4(%rsp,%rax), %rdi
	leaq	ls_lyn(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lls_ok
	movq	%rsp, %rdi
	call	strlen@PLT
	leaq	-3(%rsp,%rax), %rdi
	movb	$'a', (%rdi)
	movb	$'p', 1(%rdi)
	movb	$'i', 2(%rdi)
	movq	%rsp, %rdi
	call	ls_read
	testq	%rax, %rax
	je	.Lls_ok
	movq	%rax, ls_api(%rip)
	movq	%r12, %rdi
	call	ls_read
	testq	%rax, %rax
	je	.Lls_free_api
	movq	%rax, ls_src(%rip)
	movq	ls_api(%rip), %r13
.Lls_line:
	cmpb	$0, (%r13)
	je	.Lls_done
	/* copy one line */
	leaq	1024(%rsp), %r14
	xorl	%ebx, %ebx
.Lls_copy:
	movb	(%r13), %al
	testb	%al, %al
	je	.Lls_got
	incq	%r13
	cmpb	$10, %al
	je	.Lls_got
	cmpb	$13, %al
	je	.Lls_copy
	movb	%al, (%r14,%rbx)
	incl	%ebx
	cmpl	$500, %ebx
	jb	.Lls_copy
.Lls_got:
	movb	$0, (%r14,%rbx)
	cmpb	$'.', (%r14)
	jne	.Lls_line
	cmpb	$'f', 1(%r14)
	jne	.Lls_line
	cmpb	$'/', 2(%r14)
	jne	.Lls_line
	/* name and saved arity: ".f/greet 1" */
	leaq	3(%r14), %rsi
	leaq	1600(%rsp), %rdi
	xorl	%ebx, %ebx
.Lls_name:
	movb	(%rsi), %al
	cmpb	$' ', %al
	je	.Lls_arity
	testb	%al, %al
	je	.Lls_line
	movb	%al, (%rdi,%rbx)
	incq	%rsi
	incl	%ebx
	cmpl	$80, %ebx
	jb	.Lls_name
.Lls_arity:
	movb	$0, (%rdi,%rbx)
	incq	%rsi
	movq	%rsi, %rdi
	call	atoi@PLT
	movl	%eax, %r15d
	/* current public header */
	leaq	1600(%rsp), %rdi
	call	ls_arity
	cmpl	$0, %eax
	jl	.Lls_bad			/* public function gone */
	cmpl	%r15d, %eax
	jle	.Lls_line			/* same or fewer parameters: not less */
	/* named in the source? */
	movq	ls_src(%rip), %rdi
	leaq	ls_named(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	.Lls_bad
	leaq	1600(%rsp), %rsi
	movq	%rax, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.Lls_bad
	jmp	.Lls_line
.Lls_bad:
	movq	stderr(%rip), %rdi
	leaq	ls_msg(%rip), %rsi
	leaq	1600(%rsp), %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	ls_src(%rip), %rdi
	call	free@PLT
	movq	ls_api(%rip), %rdi
	call	free@PLT
	movl	$1, %eax
	jmp	.Lls_ret
.Lls_done:
	movq	ls_src(%rip), %rdi
	call	free@PLT
.Lls_free_api:
	movq	ls_api(%rip), %rdi
	call	free@PLT
.Lls_ok:
	xorl	%eax, %eax
.Lls_ret:
	addq	$2112, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	less_check, .-less_check

/* rdi name. eax parameter count of the public function, -1 when it is not public in the source. */
	.type	ls_arity, @function
ls_arity:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %r12
	movq	ls_src(%rip), %rbx
.Lsa_scan:
	cmpb	$0, (%rbx)
	je	.Lsa_no
	cmpb	$'.', (%rbx)
	jne	.Lsa_next
	cmpb	$'f', 1(%rbx)
	jne	.Lsa_next
	cmpb	$'/', 2(%rbx)
	jne	.Lsa_next
	leaq	3(%rbx), %rdi
	movq	%r12, %rsi
	call	ls_same
	testl	%eax, %eax
	je	.Lsa_count
.Lsa_next:
	incq	%rbx
	jmp	.Lsa_scan
.Lsa_count:
	/* rbx at '.', find '(' */
	movq	%rbx, %rdi
.Lsa_par:
	movb	(%rdi), %al
	testb	%al, %al
	je	.Lsa_no
	cmpb	$'(', %al
	je	.Lsa_in
	incq	%rdi
	jmp	.Lsa_par
.Lsa_in:
	incq	%rdi
	cmpb	$')', (%rdi)
	je	.Lsa_zero
	movl	$1, %eax
.Lsa_more:
	movb	(%rdi), %cl
	testb	%cl, %cl
	je	.Lsa_out
	cmpb	$')', %cl
	je	.Lsa_out
	cmpb	$',', %cl
	jne	.Lsa_step
	incl	%eax
.Lsa_step:
	incq	%rdi
	jmp	.Lsa_more
.Lsa_zero:
	xorl	%eax, %eax
	jmp	.Lsa_out
.Lsa_no:
	movl	$-1, %eax
.Lsa_out:
	popq	%r12
	popq	%rbx
	ret
	.size	ls_arity, .-ls_arity

/* rdi at the name in the source, rsi wanted. eax 0 when the name ends here. */
	.type	ls_same, @function
ls_same:
.Lss:
	movb	(%rsi), %al
	testb	%al, %al
	je	.Lss_end
	cmpb	%al, (%rdi)
	jne	.Lss_no
	incq	%rdi
	incq	%rsi
	jmp	.Lss
.Lss_end:
	movb	(%rdi), %al
	cmpb	$'(', %al
	je	.Lss_yes
.Lss_no:
	movl	$1, %eax
	ret
.Lss_yes:
	xorl	%eax, %eax
	ret
	.size	ls_same, .-ls_same

/* rdi path. rax text, 0 when missing. */
	.type	ls_read, @function
ls_read:
	pushq	%rbx
	pushq	%r12
	subq	$152, %rsp
	xorl	%esi, %esi
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %ebx
	testl	%eax, %eax
	js	.Lsr_no
	movl	%ebx, %edi
	movq	%rsp, %rsi
	call	fstat@PLT
	movq	48(%rsp), %rdi
	incq	%rdi
	call	malloc@PLT
	movq	%rax, %r12
	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	48(%rsp), %rdx
	call	read@PLT
	movb	$0, (%r12,%rax)
	movl	%ebx, %edi
	call	close@PLT
	movq	%r12, %rax
	jmp	.Lsr_out
.Lsr_no:
	xorl	%eax, %eax
.Lsr_out:
	addq	$152, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	ls_read, .-ls_read

	.section .rodata
ls_api_fmt: .string "%s"
ls_lyn:	.string ".lyn"
ls_named: .string "accepts less"
ls_msg:	.string "lyn: %s accepts less than the saved version\n"
