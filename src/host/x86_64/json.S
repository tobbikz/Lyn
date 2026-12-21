/* json.S — json_stringify for evaluator values. Any size, strings escaped. */
	.section	.note.GNU-stack,"",@progbits
	.text

/* rdi=Val* → rax = JSON text (a top-level Str is returned as it is) */
	.globl	surf_jstr
	.type	surf_jstr, @function
surf_jstr:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	subq	$16, %rsp
	andq	$-16, %rsp
	movq	%rdi, %rbx
	cmpl	$2, (%rbx)
	jne	1f
	movq	16(%rbx), %rdi
	call	al_astr
	jmp	2f
1:	movq	%rsp, %rdi
	leaq	8(%rsp), %rsi
	call	open_memstream@PLT
	movq	%rax, %r12
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	json_val
	movq	%r12, %rdi
	call	fclose@PLT
	movq	(%rsp), %rdi
	call	al_astr
	movq	%rax, %rbx
	movq	(%rsp), %rdi
	call	free@PLT
	movq	%rbx, %rax
2:	leaq	-16(%rbp), %rsp
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.size	surf_jstr, .-surf_jstr

/* rdi=Val* rsi=FILE*. Tags: 1 I 2 S 3 B 4 list 5 F 6 record 8 Some/None 12 map */
	.type	json_val, @function
json_val:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	.Ljv_int
	cmpl	$2, %eax
	je	.Ljv_str
	cmpl	$3, %eax
	je	.Ljv_bool
	cmpl	$4, %eax
	je	.Ljv_list
	cmpl	$5, %eax
	je	.Ljv_float
	cmpl	$6, %eax
	je	.Ljv_rec
	cmpl	$12, %eax
	je	.Ljv_map
	cmpl	$8, %eax
	jne	.Ljv_null
	cmpl	$0, 32(%rbx)			/* Some(v) → v, None → null */
	je	.Ljv_null
	movq	24(%rbx), %rdi
	movq	%r12, %rsi
	call	json_val
	jmp	.Ljv_ret
.Ljv_int:
	movq	8(%rbx), %rdx
	leaq	j_int(%rip), %rsi
	movq	%r12, %rdi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	.Ljv_ret
.Ljv_float:
	movq	8(%rbx), %rax
	shrq	$52, %rax
	andl	$0x7ff, %eax
	cmpl	$0x7ff, %eax			/* inf / nan have no JSON form */
	je	.Ljv_null
	movsd	8(%rbx), %xmm0
	leaq	j_flt(%rip), %rsi
	movq	%r12, %rdi
	movl	$1, %eax
	call	fprintf@PLT
	jmp	.Ljv_ret
.Ljv_bool:
	leaq	j_true(%rip), %rdi
	leaq	j_false(%rip), %rax
	cmpq	$0, 8(%rbx)
	cmove	%rax, %rdi
	jmp	.Ljv_puts
.Ljv_null:
	leaq	j_null(%rip), %rdi
.Ljv_puts:
	movq	%r12, %rsi
	call	fputs@PLT
	jmp	.Ljv_ret
.Ljv_str:
	movq	16(%rbx), %rdi
	movq	%r12, %rsi
	call	json_str
	jmp	.Ljv_ret
.Ljv_list:
	movl	$'[', %edi
	call	.Ljv_ch
	xorl	%r13d, %r13d
1:	cmpl	32(%rbx), %r13d
	jge	2f
	call	.Ljv_sep
	leaq	(%r13,%r13,4), %rdi
	shlq	$3, %rdi
	addq	24(%rbx), %rdi
	movq	%r12, %rsi
	call	json_val
	incl	%r13d
	jmp	1b
2:	movl	$']', %edi
	call	.Ljv_ch
	jmp	.Ljv_ret
.Ljv_rec:
	movl	$'{', %edi
	call	.Ljv_ch
	xorl	%r13d, %r13d
1:	cmpl	32(%rbx), %r13d
	jge	.Ljv_close
	call	.Ljv_sep
	imulq	$48, %r13, %rdi
	addq	24(%rbx), %rdi
	movq	(%rdi), %rdi
	movq	%r12, %rsi
	call	json_str
	movl	$':', %edi
	call	.Ljv_ch
	imulq	$48, %r13, %rdi
	addq	24(%rbx), %rdi
	addq	$8, %rdi
	movq	%r12, %rsi
	call	json_val
	incl	%r13d
	jmp	1b
.Ljv_map:
	movl	$'{', %edi
	call	.Ljv_ch
	xorl	%r13d, %r13d
1:	cmpl	32(%rbx), %r13d
	jge	.Ljv_close
	call	.Ljv_sep
	movq	16(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	%r12, %rsi
	call	json_str
	movl	$':', %edi
	call	.Ljv_ch
	leaq	(%r13,%r13,4), %rdi
	shlq	$3, %rdi
	addq	24(%rbx), %rdi
	movq	%r12, %rsi
	call	json_val
	incl	%r13d
	jmp	1b
.Ljv_close:
	movl	$'}', %edi
	call	.Ljv_ch
.Ljv_ret:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljv_sep:
	testl	%r13d, %r13d
	jne	3f
	ret
3:	movl	$',', %edi
.Ljv_ch:
	subq	$8, %rsp
	movq	%r12, %rsi
	call	fputc@PLT
	addq	$8, %rsp
	ret
	.size	json_val, .-json_val

/* rdi=text rsi=FILE*: quoted and escaped */
	.type	json_str, @function
json_str:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$34, %edi
	call	fputc@PLT
1:	movzbl	(%rbx), %edi
	testl	%edi, %edi
	je	5f
	incq	%rbx
	cmpl	$32, %edi
	jb	4f
	cmpl	$34, %edi
	je	2f
	cmpl	$92, %edi
	jne	3f
2:	movl	$92, %edi
	movq	%r12, %rsi
	call	fputc@PLT
	movzbl	-1(%rbx), %edi
3:	movq	%r12, %rsi
	call	fputc@PLT
	jmp	1b
4:	leaq	j_ctl(%rip), %rsi
	movl	%edi, %edx
	leaq	j_nl(%rip), %rax
	cmpl	$10, %edi
	cmove	%rax, %rsi
	leaq	j_tab(%rip), %rax
	cmpl	$9, %edi
	cmove	%rax, %rsi
	movq	%r12, %rdi
	xorl	%eax, %eax
	call	fprintf@PLT
	jmp	1b
5:	movl	$34, %edi
	movq	%r12, %rsi
	call	fputc@PLT
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	json_str, .-json_str

	.section	.rodata
j_int:	.string	"%lld"
j_flt:	.string	"%.15g"
j_true:	.string	"true"
j_false: .string "false"
j_null:	.string	"null"
j_ctl:	.string	"\\u%04x"
j_nl:	.string	"\\n"
j_tab:	.string	"\\t"
