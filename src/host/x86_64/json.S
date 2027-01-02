/* json.S — json_stringify and json_parse for evaluator values, and map_or. */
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
	movq	%rsp, %rdi
	leaq	8(%rsp), %rsi
	call	open_memstream@PLT
	movq	%rax, %r12
	movq	$0, j_deep(%rip)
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
	leaq	-16(%rbp), %rsp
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
	call	.Ljv_in
	movq	24(%rbx), %rdi
	movq	%r12, %rsi
	call	json_val
	decq	j_deep(%rip)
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
	subq	$48, %rsp
	movl	$15, %r13d
1:	movq	%rsp, %rdi
	movl	$40, %esi
	leaq	j_flt(%rip), %rdx
	movl	%r13d, %ecx
	movsd	8(%rbx), %xmm0
	movl	$1, %eax
	call	snprintf@PLT
	cmpl	$17, %r13d
	je	2f
	incl	%r13d
	movq	%rsp, %rdi			/* reads back the same? */
	xorl	%esi, %esi
	call	strtod@PLT
	movq	%xmm0, %rax
	cmpq	8(%rbx), %rax
	jne	1b
2:	movq	%rsp, %rdi
	movq	%r12, %rsi
	call	fputs@PLT
	addq	$48, %rsp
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
.Ljv_ten:					/* its numbers, in a list */
	subq	$48, %rsp
	movq	24(%rbx), %rax
	movq	(%rax), %rcx
	movq	%rcx, 24(%rsp)
	movq	8(%rax), %rcx
	movl	%ecx, 32(%rsp)
	movq	$4, (%rsp)
	movq	%rsp, %rdi
	movq	%r12, %rsi
	call	json_val
	addq	$48, %rsp
	jmp	.Ljv_ret
.Ljv_list:
	call	.Ljv_in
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
2:	decq	j_deep(%rip)
	movl	$']', %edi
	call	.Ljv_ch
	jmp	.Ljv_ret
.Ljv_by:					/* Bytes: a list of numbers */
	movq	24(%rbx), %rdi
	call	by_root
	movq	%rax, %rbx
	movq	%rdx, %r14
	movl	$'[', %edi
	call	.Ljv_ch
	xorl	%r13d, %r13d
1:	cmpq	%r14, %r13
	jge	2f
	call	.Ljv_sep
	movzbl	(%rbx,%r13), %edx
	movq	%r12, %rdi
	leaq	jv_u(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	incq	%r13
	jmp	1b
2:	movl	$']', %edi
	call	.Ljv_ch
	popq	%r14
	popq	%r14
	jmp	.Ljv_ret
.Ljv_box:					/* a box: what is in it */
	movq	24(%rbx), %rbx
	cmpl	$0, 40(%rbx)
	jne	1f
	movl	$1, 40(%rbx)
	subq	$48, %rsp
	movq	%rsp, %rdi
	movq	%rbx, %rsi
	call	nat_cellval
	movq	%rsp, %rdi
	movq	%r12, %rsi
	call	json_val
	addq	$48, %rsp
	movl	$0, 40(%rbx)
	jmp	.Ljv_ret
1:	leaq	jv_self(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Ljv_rec:
	leaq	sp_box(%rip), %rax
	cmpq	%rax, 16(%rbx)
	je	.Ljv_box
	leaq	sp_bytes(%rip), %rax
	cmpq	%rax, 16(%rbx)
	jne	1f
	pushq	%r14
	pushq	%r14
	jmp	.Ljv_by
1:
	leaq	sp_ten(%rip), %rax
	cmpq	%rax, 16(%rbx)
	je	.Ljv_ten
	call	.Ljv_in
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
	call	.Ljv_in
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
	decq	j_deep(%rip)
	movl	$'}', %edi
	call	.Ljv_ch
.Ljv_ret:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljv_in:						/* one more inside of something else: these functions call themselves, and the stack ends */
	incq	j_deep(%rip)
	cmpq	$20000, j_deep(%rip)
	jg	2f
	ret
2:	leaq	n_jstring(%rip), %rsi
	jmp	json_deep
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
j_flt:	.string	"%.*g"
j_true:	.string	"true"
j_false: .string "false"
j_null:	.string	"null"
j_ctl:	.string	"\\u%04x"
j_nl:	.string	"\\n"
j_tab:	.string	"\\t"
	.text

/* ---- reading -----------------------------------------------------------------
 * surf_json: rdi=text → rax=Val*. Objects are records named Json (m.field, map_get,
 * map_or), arrays lists, null None. Text that is not JSON, or that has something after it, gives None too. It takes some things that JSON does not have
 * and that can be read in one way only: zeros before a number, 1. and what a text may not have in it (jr_strict: json_ok does not). */
	.globl	surf_json
	.type	surf_json, @function
surf_json:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, %r12
	movq	%rax, %rdi
	movq	$0, j_deep(%rip)
	leaq	n_jparse(%rip), %rax
	movq	%rax, j_who(%rip)
	call	jr_val
	testl	%eax, %eax
	je	2f
	call	jr_ws
	testb	%al, %al
	je	1f
2:	movl	$8, (%r12)			/* None, as of null: json_ok says which one it was */
	movq	$0, 8(%r12)
	leaq	jr_none(%rip), %rax
	movq	%rax, 16(%r12)
	movq	$0, 24(%r12)
	movl	$0, 32(%r12)
1:	movq	%r12, %rax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	surf_json, .-surf_json

/* rbx=cursor: skip blanks, al = the character there */
	.type	jr_ws, @function
jr_ws:
1:	movzbl	(%rbx), %eax
	cmpb	$32, %al
	je	2f
	cmpb	$10, %al
	je	2f
	cmpb	$13, %al
	je	2f
	cmpb	$9, %al
	jne	3f
2:	incq	%rbx
	jmp	1b
3:	ret
	.size	jr_ws, .-jr_ws

/* rdi=Val* to fill; rbx=cursor, moved past the value → eax 1, or 0 when it is not JSON */
	.type	jr_val, @function
jr_val:
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r12
	movq	$0, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 32(%rdi)
	call	jr_ws
	cmpb	$'"', %al
	je	.Ljr_str
	cmpb	$'{', %al
	je	.Ljr_obj
	cmpb	$'[', %al
	je	.Ljr_arr
	cmpb	$'-', %al
	je	.Ljr_num
	cmpb	$'t', %al
	je	.Ljr_true
	cmpb	$'f', %al
	je	.Ljr_false
	cmpb	$'n', %al
	je	.Ljr_null
	subb	$'0', %al
	cmpb	$9, %al
	ja	.Ljr_no
.Ljr_num:
	cmpq	$0, j_who(%rip)
	jne	1f
	call	jr_strict
	testl	%eax, %eax
	je	.Ljr_no
1:
	movq	%rbx, %rdi
	leaq	jr_numset(%rip), %rsi
	call	strspn@PLT
	movq	%rax, %rbp
	movq	%rbx, %rdi
	leaq	jr_intset(%rip), %rsi
	call	strspn@PLT
	subq	$16, %rsp
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	cmpq	%rax, %rbp
	jne	1f
	call	__errno_location@PLT
	movl	$0, (%rax)
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	movl	$10, %edx
	call	strtoll@PLT
	movq	%rax, %rbp
	call	__errno_location@PLT
	movl	(%rax), %ecx
	movq	%rbp, %rax
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	testl	%ecx, %ecx			/* longer than 64 bits: a Float, not another number */
	jne	1f
	movl	$1, (%r12)
	movq	%rax, 8(%r12)
	jmp	2f
1:	call	strtod@PLT
	movl	$5, (%r12)
	movsd	%xmm0, 8(%r12)
2:	movq	(%rsp), %rax
	addq	$16, %rsp
	cmpq	%rbx, %rax
	je	.Ljr_no
	movq	%rax, %rbx
	jmp	.Ljr_yes
.Ljr_str:
	call	jr_text
	testq	%rax, %rax
	je	.Ljr_no
	movl	$2, (%r12)
	movq	%rax, 16(%r12)
	jmp	.Ljr_yes
.Ljr_true:
	leaq	jr_t(%rip), %rsi
	movl	$4, %ebp
	call	jr_word
	testl	%eax, %eax
	jne	.Ljr_no
	movl	$3, (%r12)
	movq	$1, 8(%r12)
	jmp	.Ljr_yes
.Ljr_false:
	leaq	jr_f(%rip), %rsi
	movl	$5, %ebp
	call	jr_word
	testl	%eax, %eax
	jne	.Ljr_no
	movl	$3, (%r12)
	jmp	.Ljr_yes
.Ljr_null:
	leaq	jr_n(%rip), %rsi
	movl	$4, %ebp
	call	jr_word
	testl	%eax, %eax
	jne	.Ljr_no
	movl	$8, (%r12)
	leaq	jr_none(%rip), %rax
	movq	%rax, 16(%r12)
	jmp	.Ljr_yes
.Ljr_arr:
	movl	$40, %ebp			/* item size */
	movl	$4, (%r12)
	jmp	1f
.Ljr_obj:
	movl	$48, %ebp
	movl	$6, (%r12)
	leaq	jr_rec(%rip), %rax
	movq	%rax, 16(%r12)
1:	incq	%rbx
	incq	j_deep(%rip)
	cmpq	$20000, j_deep(%rip)
	jg	.Ljr_deep
	xorl	%r13d, %r13d			/* count */
	movl	$8, %r14d			/* room */
	leaq	(,%rbp,8), %rdi
	call	al_aalloc
	movq	%rax, %r15
	call	jr_ws
	cmpb	$']', %al
	je	.Ljr_shut
	cmpb	$'}', %al
	je	.Ljr_shut
.Ljr_item:
	cmpq	%r14, %r13
	jb	2f
	movq	%r14, %rdi
	addq	%r14, %r14
	imulq	%rbp, %rdi
	addq	%rdi, %rdi
	cmpl	$48, %ebp
	jne	11f
	addq	$16, %rdi			/* an object of more than 8: with a place for its names before it (jfind) */
	call	al_aalloc
	movq	$0, (%rax)
	movq	$0, 8(%rax)
	addq	$16, %rax
	leaq	jr_recx(%rip), %rcx
	movq	%rcx, 16(%r12)
	jmp	12f
11:	call	al_aalloc
12:	movq	%rax, %rdi
	movq	%r15, %rsi
	movq	%rax, %r15
	movq	%r13, %rdx
	imulq	%rbp, %rdx
	call	memcpy@PLT
2:	cmpl	$48, %ebp
	jne	3f
	call	jr_ws
	cmpb	$'"', %al
	jne	.Ljr_no
	call	jr_text
	testq	%rax, %rax
	je	.Ljr_no
	movq	%r13, %rdx
	imulq	%rbp, %rdx
	movq	%rax, (%r15,%rdx)
	call	jr_ws
	cmpb	$':', %al
	jne	.Ljr_no
	incq	%rbx
3:	movq	%r13, %rdi
	imulq	%rbp, %rdi
	leaq	-40(%rdi,%rbp), %rdi
	addq	%r15, %rdi
	call	jr_val
	testl	%eax, %eax
	je	.Ljr_no
	incq	%r13
	call	jr_ws
	cmpb	$',', %al
	jne	.Ljr_shut
	incq	%rbx
	jmp	.Ljr_item
.Ljr_shut:
	movl	$']', %ecx
	movl	$'}', %edx
	cmpl	$48, %ebp
	cmove	%edx, %ecx
	cmpb	%cl, %al
	jne	.Ljr_no
	incq	%rbx
	movq	%r15, 24(%r12)
	movl	%r13d, 32(%r12)
	decq	j_deep(%rip)
.Ljr_yes:
	movl	$1, %eax
	jmp	9f
.Ljr_no:
	xorl	%eax, %eax
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	ret
.Ljr_deep:
	movq	j_who(%rip), %rsi		/* 0: json_ok, that only asks whether it can be read */
	testq	%rsi, %rsi
	je	.Ljr_no
	jmp	json_deep
	.size	jr_val, .-jr_val
	.local	j_deep, j_who
	.comm	j_deep, 8, 8			/* how many lists and objects are open, in reading and in writing */
	.comm	j_who, 8, 8

/* the number at rbx, for json_ok > eax 1 when it is as JSON writes them: -? (0 or 1-9 and more) (. and digits)? (e +-? and digits)? What comes after is of
 * who called */
	.type	jr_strict, @function
jr_strict:
	movq	%rbx, %rdx
	cmpb	$'-', (%rdx)
	jne	1f
	incq	%rdx
1:	cmpb	$'0', (%rdx)
	jne	2f
	incq	%rdx
	movzbl	(%rdx), %eax			/* no digit after a zero */
	subl	$'0', %eax
	cmpl	$9, %eax
	jbe	8f
	jmp	3f
2:	call	7f
	je	8f
3:	cmpb	$'.', (%rdx)
	jne	4f
	incq	%rdx
	call	7f
	je	8f
4:	movzbl	(%rdx), %eax
	orl	$0x20, %eax
	cmpl	$'e', %eax
	jne	6f
	incq	%rdx
	cmpb	$'+', (%rdx)
	je	5f
	cmpb	$'-', (%rdx)
	jne	51f
5:	incq	%rdx
51:	call	7f
	je	8f
6:	movl	$1, %eax
	ret
8:	xorl	%eax, %eax
	ret
7:	movq	%rdx, %rcx			/* digits, ZF when there is none */
71:	movzbl	(%rdx), %eax
	subl	$'0', %eax
	cmpl	$9, %eax
	ja	72f
	incq	%rdx
	jmp	71b
72:	cmpq	%rcx, %rdx
	ret
	.size	jr_strict, .-jr_strict

/* rsi=word ebp=length: eax 0 when it is here; the cursor moves past it */
	.type	jr_word, @function
jr_word:
	subq	$8, %rsp
	movq	%rbx, %rdi
	movl	%ebp, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	1f
	addq	%rbp, %rbx
1:	addq	$8, %rsp
	ret
	.size	jr_word, .-jr_word

/* rbx at the opening quote → rax=decoded text, or 0. Escapes decoded, \u to UTF-8 */
	.type	jr_text, @function
jr_text:
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	incq	%rbx
	movq	%rbx, %rax
1:	movzbl	(%rax), %ecx
	testb	%cl, %cl
	je	.Ljt_no
	cmpb	$'"', %cl
	je	3f
	cmpb	$'\\', %cl
	jne	21f
	incq	%rax
	movzbl	(%rax), %ecx
	testb	%cl, %cl
	je	.Ljt_no
	cmpq	$0, j_who(%rip)
	jne	2f
	leaq	jr_escs(%rip), %rdx		/* json_ok: only the ones that there are, and \u with its four */
11:	movzbl	(%rdx), %esi
	incq	%rdx
	testl	%esi, %esi
	je	.Ljt_no
	cmpl	%esi, %ecx
	jne	11b
	cmpl	$'u', %ecx
	jne	2f
	pushq	%rbx
	pushq	%rax
	leaq	1(%rax), %rbx
	call	jr_hex4
	movl	%eax, %ecx
	popq	%rax
	popq	%rbx
	testl	%ecx, %ecx
	js	.Ljt_no
	jmp	2f
21:	cmpb	$32, %cl			/* a tab or an end of line as they are */
	jae	2f
	cmpq	$0, j_who(%rip)
	je	.Ljt_no
2:	incq	%rax
	jmp	1b
3:	subq	%rbx, %rax
	leaq	8(%rax), %rdi
	call	al_aalloc
	movq	%rax, %r12
	movq	%rax, %r13
4:	movzbl	(%rbx), %eax
	incq	%rbx
	cmpb	$'"', %al
	je	8f
	cmpb	$'\\', %al
	jne	7f
	movzbl	(%rbx), %eax
	incq	%rbx
	cmpb	$'u', %al
	je	5f
	movl	$10, %ecx
	cmpb	$'n', %al
	cmove	%ecx, %eax
	movl	$9, %ecx
	cmpb	$'t', %al
	cmove	%ecx, %eax
	movl	$13, %ecx
	cmpb	$'r', %al
	cmove	%ecx, %eax
	movl	$8, %ecx
	cmpb	$'b', %al
	cmove	%ecx, %eax
	movl	$12, %ecx
	cmpb	$'f', %al
	cmove	%ecx, %eax
	jmp	7f
5:	call	jr_hex4
	testl	%eax, %eax
	js	4b				/* not hex: nothing to add */
	je	.Ljt_no				/* a text has no byte 0 (#1126): without it "a\u0000b" and "ab" were the same one */
	movl	%eax, %edx
	andl	$0xfc00, %edx
	cmpl	$0xd800, %edx
	jne	6f
	cmpb	$'\\', (%rbx)
	jne	6f
	cmpb	$'u', 1(%rbx)
	jne	6f
	addq	$2, %rbx
	movl	%eax, %r8d
	call	jr_hex4
	andl	$0x3ff, %eax
	andl	$0x3ff, %r8d
	shll	$10, %r8d
	leal	0x10000(%rax,%r8), %eax
6:	cmpl	$0x80, %eax
	jb	7f
	movl	%eax, %ecx
	cmpl	$0x800, %eax
	jb	62f
	cmpl	$0x10000, %eax
	jb	61f
	shrl	$18, %ecx
	orl	$0xf0, %ecx
	movb	%cl, (%r13)
	incq	%r13
	movl	%eax, %ecx
	shrl	$12, %ecx
	call	69f
	jmp	63f
61:	shrl	$12, %ecx
	orl	$0xe0, %ecx
	movb	%cl, (%r13)
	incq	%r13
63:	movl	%eax, %ecx
	shrl	$6, %ecx
	call	69f
	jmp	64f
62:	shrl	$6, %ecx
	orl	$0xc0, %ecx
	movb	%cl, (%r13)
	incq	%r13
64:	movl	%eax, %ecx
	call	69f
	jmp	4b
69:	andl	$0x3f, %ecx
	orl	$0x80, %ecx
	movb	%cl, (%r13)
	incq	%r13
	ret
7:	movb	%al, (%r13)
	incq	%r13
	jmp	4b
8:	movb	$0, (%r13)
	movq	%r12, %rax
	jmp	9f
.Ljt_no:
	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r13
	popq	%r12
	ret
	.size	jr_text, .-jr_text

/* four hex digits at the cursor → eax, or -1 without moving. Uses ecx edx */
	.type	jr_hex4, @function
jr_hex4:
	xorl	%eax, %eax
	xorl	%edx, %edx
1:	movzbl	(%rbx,%rdx), %ecx
	subl	$'0', %ecx
	cmpl	$9, %ecx
	jbe	2f
	orl	$0x20, %ecx			/* letters: 'a' - '0' = 49 */
	subl	$49, %ecx
	cmpl	$5, %ecx
	ja	3f
	addl	$10, %ecx
2:	shll	$4, %eax
	orl	%ecx, %eax
	incl	%edx
	cmpl	$4, %edx
	jb	1b
	addq	$4, %rbx
	ret
3:	movl	$-1, %eax
	ret
	.size	jr_hex4, .-jr_hex4

/* rsi a name: what it was given has more inside of something else than any of these goes into */
	.globl	json_deep
json_deep:
	leaq	j_toodeep(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.section	.rodata
n_jstring: .string "json_stringify"
n_jparse: .string "json_parse"
jv_u:	.string	"%d"
jv_self: .string "E517: a box that has itself cannot be JSON"
j_toodeep: .string "E324: %s: there is too much inside of something else: the limit is 20000"
	.text

/* map_or(m, key, other): the value under key, or other. For maps, records and JSON. What it does with what it finds is at 88: 0 map_or  1 map_at  2 map_get */
	.globl	h_map_or
h_map_or:
	subq	$104, %rsp
	movl	$3, %edi
	call	sp_need				/* each has its own: --check reads there how many it takes */
	movl	$0, 88(%rsp)
	jmp	1f
/* map_at(m, key): the same, and an error when there is none */
	.globl	h_map_at
h_map_at:
	subq	$104, %rsp
	movl	$2, %edi
	call	sp_need
	movl	$1, 88(%rsp)
	jmp	1f
/* map_get(m, key): the same, as Some of it or None */
	.globl	h_map_get
h_map_get:
	subq	$104, %rsp
	movl	$2, %edi
	call	sp_need
	movl	$2, 88(%rsp)
1:
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	40(%rsp), %rdx
	call	sp_eval
	movl	(%rsp), %eax
	cmpl	$12, %eax
	je	2f
	cmpl	$6, %eax
	je	12f
	testl	%eax, %eax			/* the empty value: a text that was not JSON */
	je	2f
	cmpl	$8, %eax			/* None, as null of JSON: it has nothing */
	jne	1f
	cmpl	$0, 32(%rsp)
	je	2f
	jmp	1f
12:	leaq	sp_ten(%rip), %rcx		/* a Ten has no names */
	cmpq	%rcx, 16(%rsp)
	jne	2f
1:	movl	$1, %edi
	leaq	jm_map(%rip), %rsi
	movl	%eax, %ecx
	jmp	kg_wrong
2:	movl	40(%rsp), %ecx
	cmpl	$2, %ecx
	je	3f
	movl	$2, %edi
	leaq	jm_s(%rip), %rsi
	jmp	kg_wrong
3:	movl	32(%rsp), %ebx
	cmpl	$12, %eax
	je	.Lmo_map
	cmpl	$6, %eax
	jne	.Lmo_other
	movq	24(%rsp), %r14
	leaq	jr_recx(%rip), %rax
	cmpq	%rax, 16(%rsp)
	jne	1f
	movq	%r14, %rdi
	movq	56(%rsp), %rsi
	movl	%ebx, %edx
	call	jfind
	testq	%rax, %rax
	js	.Lmo_other
	leaq	(%rax,%rax,2), %rax
	shlq	$4, %rax
	leaq	8(%r14,%rax), %rax
	movq	%rax, 80(%rsp)
	jmp	.Lmo_hit
1:	decl	%ebx
	js	.Lmo_other
	movslq	%ebx, %rax
	imulq	$48, %rax, %rax
	leaq	(%r14,%rax), %rsi
	movq	(%rsi), %rdi
	leaq	8(%rsi), %rax
	movq	%rax, 80(%rsp)
	movq	56(%rsp), %rsi
	movzbl	(%rsi), %eax			/* most names begin with something else */
	cmpb	(%rdi), %al
	jne	1b
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1b
	jmp	.Lmo_hit
.Lmo_map:
	movq	16(%rsp), %rdi
	movq	56(%rsp), %rsi
	movl	%ebx, %edx
	call	mfind
	testq	%rax, %rax
	js	.Lmo_other
	imulq	$40, %rax, %rax
	addq	24(%rsp), %rax
	movq	%rax, 80(%rsp)
.Lmo_hit:
	movq	80(%rsp), %rsi
	cmpl	$2, 88(%rsp)
	jne	1f
	movq	%r15, %rdi
	call	surf_some
	addq	$104, %rsp
	ret
1:
	movdqu	(%rsi), %xmm0
	movdqu	16(%rsi), %xmm1
	movq	32(%rsi), %rax
	movups	%xmm0, (%r15)
	movups	%xmm1, 16(%r15)
	movq	%rax, 32(%r15)
	addq	$104, %rsp
	ret
.Lmo_other:
	cmpl	$0, 88(%rsp)
	je	1f
	cmpl	$1, 88(%rsp)
	je	2f
	movq	%r15, %rdi
	call	surf_none
	addq	$104, %rsp
	ret
2:
	movq	56(%rsp), %rsi
	jmp	no_name
1:
	movl	$2, %edi
	movq	%r15, %rdx
	call	sp_eval
	addq	$104, %rsp
	ret

/* defer?(e): does e? hand what e is up? (src/front/x86_64/defer.S) */
	.globl	h_asks
h_asks:
	subq	$88, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	leaq	40(%rsp), %rdi
	movq	%rsp, %rsi
	call	surf_try
	movl	%eax, %eax
	movq	$3, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movq	$0, 32(%r15)
	addq	$88, %rsp
	ret

/* keys(m): the names in a map, record or JSON object, in order */
	.globl	h_keys
h_keys:
	subq	$56, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	xorl	%ebx, %ebx
	movl	(%rsp), %eax
	cmpl	$12, %eax
	je	1f
	cmpl	$6, %eax
	jne	10f
	leaq	sp_ten(%rip), %rcx
	cmpq	%rcx, 16(%rsp)
	jne	1f
	jmp	11f
10:	testl	%eax, %eax			/* and these have no names, as in map_or */
	je	2f
	cmpl	$8, %eax
	jne	11f
	cmpl	$0, 32(%rsp)
	je	2f
11:	movl	$1, %edi
	leaq	jm_map(%rip), %rsi
	movl	%eax, %ecx
	jmp	kg_wrong
1:	movslq	32(%rsp), %rbx
2:	leaq	8(,%rbx,8), %rdi
	leaq	(%rdi,%rdi,4), %rdi
	call	al_aalloc
	movq	%rax, %r14
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%rax, 24(%r15)
	movl	%ebx, 32(%r15)
	movl	$0, 36(%r15)
	xorl	%ecx, %ecx
3:	cmpq	%rbx, %rcx
	jae	5f
	imulq	$48, %rcx, %rdx
	addq	24(%rsp), %rdx
	cmpl	$12, (%rsp)
	jne	4f
	movq	16(%rsp), %rdx
	leaq	(%rdx,%rcx,8), %rdx
4:	movq	(%rdx), %rdx
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%r14,%rax,8), %rax
	movq	$2, (%rax)
	movq	$0, 8(%rax)
	movq	%rdx, 16(%rax)
	movq	$0, 24(%rax)
	movq	$0, 32(%rax)
	incq	%rcx
	jmp	3b
5:	addq	$56, %rsp
	ret

/* json_ok(text): is all of it one JSON value, that json_parse can read? */
	.globl	h_json_ok
h_json_ok:
	subq	$56, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	$3, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movq	$0, 32(%r15)
	cmpl	$2, (%rsp)
	jne	9f
	movq	16(%rsp), %rbx
	movq	%rsp, %rdi
	movq	$0, j_deep(%rip)
	movq	$0, j_who(%rip)
	call	jr_val
	testl	%eax, %eax
	je	9f
	call	jr_ws
	testb	%al, %al
	jne	9f
	movq	$1, 8(%r15)
9:	addq	$56, %rsp
	ret

/* json_read(text, T): Ok of the value of the type T that the text has, or Err with what is wrong and where. The checker (rk_jdesc) writes what T is instead of its
 * name: the type, and in a line each record that it has, Note{title:s,done:b,}.
 * What is said of a type is read once, and stays (jd_ways). A type is 16 bytes: its letter, and at 8 what it has: the type of l, o and m, the record of r.
 * A record is 24: name, how many fields, where they are, 16 each: name, type */
	.globl	h_json_read
h_json_read:
	subq	$104, %rsp			/* 0 the text  40 the type  80 what is wrong */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	40(%rsp), %rdx
	call	sp_eval
	movl	(%rsp), %ecx
	movl	$1, %edi
	leaq	jm_s(%rip), %rsi
	cmpl	$2, %ecx
	jne	kg_wrong
	movl	40(%rsp), %ecx
	movl	$2, %edi
	leaq	jm_type(%rip), %rsi
	cmpl	$2, %ecx
	jne	kg_wrong
	movq	56(%rsp), %rax
	cmpb	$1, (%rax)			/* no checker saw it */
	je	kg_wrong
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, %r14
	movq	%rax, %rdi
	movq	16(%rsp), %rbx
	movq	$0, j_deep(%rip)
	movq	$0, j_who(%rip)
	call	jr_val
	testl	%eax, %eax
	je	7f
	call	jr_ws
	testb	%al, %al
	jne	7f
	movq	56(%rsp), %rdi
	call	jd_way
	leaq	80(%rsp), %rcx
	movq	$0, (%rcx)
	movq	%rax, %rdi
	movq	%r14, %rsi
	xorl	%edx, %edx
	call	jd_fit
	movq	80(%rsp), %rbx
	testl	%eax, %eax
	je	8f
	movq	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	jd_ok(%rip), %rax
	jmp	9f
7:	leaq	jd_nojson(%rip), %rbx
	leaq	jd_much(%rip), %rax
	cmpq	$20000, j_deep(%rip)
	cmovg	%rax, %rbx
8:	movl	$40, %edi
	call	al_aalloc
	movq	%rax, %r14
	movq	$2, (%r14)
	movq	$0, 8(%r14)
	movq	%rbx, 16(%r14)
	movq	$0, 24(%r14)
	movq	$0, 32(%r14)
	movq	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	jd_err(%rip), %rax
9:	movq	%rax, 16(%r15)
	movq	%r14, 24(%r15)
	movq	$1, 32(%r15)
	addq	$104, %rsp
	ret

/* what the text rdi says of a type, read > rax. The place of the text finds it most times, and its letters always */
	.type	jd_way, @function
jd_way:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	movl	%edi, %ebp
	shrl	$3, %ebp
	andl	$63, %ebp
	shlq	$4, %rbp
	leaq	jd_last(%rip), %rax
	addq	%rax, %rbp
	movq	8(%rbp), %rbx			/* 32 bytes: the next one, its text, its type */
	testq	%rbx, %rbx
	je	1f
	cmpq	(%rbp), %r12
	jne	1f
	movq	8(%rbx), %rsi
	call	qcmp
	testl	%eax, %eax
	je	8f
1:	movq	jd_ways(%rip), %rbx
2:	testq	%rbx, %rbx
	je	3f
	movq	%r12, %rdi
	movq	8(%rbx), %rsi
	call	qcmp
	testl	%eax, %eax
	je	7f
	movq	(%rbx), %rbx
	jmp	2b
3:	movl	$32, %edi
	call	jd_room
	movq	%rax, %rbx
	movq	%r12, %rdi
	call	strlen@PLT
	movq	%rax, %r13
	leaq	1(%rax), %rdi
	call	jd_room
	movq	%rax, 8(%rbx)
	movq	%rax, %rdi
	movq	%r12, %rsi
	movq	%r13, %rcx
	rep movsb
	movl	$256*24, %edi			/* its records. The names are read from r12 on */
	call	jd_room
	movq	%rax, %r14
	movq	8(%rbx), %r12
	pushq	%rbx
	subq	$8, %rsp
	call	jd_type
	addq	$8, %rsp
	popq	%rbx
	movq	%rax, 16(%rbx)
4:	cmpb	$10, (%r12)			/* each record: Note{title:s,done:b,} */
	jne	6f
	incq	%r12
	movl	$'{', %esi
	call	jd_name
	movq	%rax, (%r14)
	movq	%r12, %rdi
	xorl	%r13d, %r13d			/* how many fields */
41:	movzbl	(%rdi), %eax
	incq	%rdi
	cmpl	$'}', %eax
	je	42f
	cmpl	$',', %eax
	jne	41b
	incq	%r13
	jmp	41b
42:	movq	%r13, 8(%r14)
	movq	%r13, %rdi
	shlq	$4, %rdi
	addq	$16, %rdi
	call	jd_room
	movq	%rax, 16(%r14)
	movq	%rax, %r13
5:	cmpb	$'}', (%r12)
	je	51f
	movl	$':', %esi
	call	jd_name
	movq	%rax, (%r13)
	pushq	%r14				/* where the first record is */
	subq	$8, %rsp
	movq	jd_first(%rip), %r14
	call	jd_type
	addq	$8, %rsp
	popq	%r14
	movq	%rax, 8(%r13)
	incq	%r12				/* , */
	addq	$16, %r13
	jmp	5b
51:	incq	%r12
	addq	$24, %r14
	jmp	4b
6:	movq	jd_ways(%rip), %rax
	movq	%rax, (%rbx)
	movq	%rbx, jd_ways(%rip)
	movq	8(%rbx), %r12			/* its own text is not where the other was: only the letters are compared */
	jmp	8f
7:	movq	%r12, (%rbp)
	movq	%rbx, 8(%rbp)
8:	movq	16(%rbx), %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
/* rdi bytes, zeros, that nobody collects > rax */
jd_room:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	call	jalloc
	leave
	ret
/* the letters from r12 to the letter esi, that is passed > rax a copy */
jd_name:
	pushq	%rsi
	movq	%r12, %rdi
1:	cmpb	%sil, (%rdi)
	je	2f
	incq	%rdi
	jmp	1b
2:	subq	%r12, %rdi
	pushq	%rdi
	incq	%rdi
	call	jd_room
	popq	%rcx
	popq	%rsi
	movq	%rax, %rdi
	movq	%r12, %rsi
	rep movsb
	leaq	1(%rsi), %r12
	ret
/* the type at r12, that is passed; r14 the first record > rax */
jd_type:
	movq	%r14, jd_first(%rip)
	pushq	%rbx
	movl	$16, %edi
	call	jd_room
	movq	%rax, %rbx
	movzbl	(%r12), %eax
	incq	%r12
	movl	%eax, (%rbx)
	cmpl	$'r', %eax
	je	1f
	cmpl	$'l', %eax
	je	2f
	cmpl	$'o', %eax
	je	2f
	cmpl	$'m', %eax
	jne	3f
2:	call	jd_type
	movq	%rax, 8(%rbx)
	jmp	3f
1:	movzbl	(%r12), %eax			/* three digits */
	imull	$100, %eax, %eax
	movzbl	1(%r12), %ecx
	imull	$10, %ecx, %ecx
	addl	%ecx, %eax
	movzbl	2(%r12), %ecx
	leal	-5328(%rax,%rcx), %eax		/* 48*111 */
	addq	$3, %r12
	imulq	$24, %rax, %rax
	addq	%r14, %rax
	movq	%rax, 8(%rbx)
3:	movq	%rbx, %rax
	popq	%rbx
	ret

/* the value rsi of a JSON, that nobody else has, becomes one of the type rdi. rdx where it is: the place of who has it, a name (0 none), a number; 0 it is all of the
 * text. rcx where what is wrong goes > eax 1 it is one */
	.type	jd_fit, @function
jd_fit:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$72, %rsp			/* 0 the place of what is in it  24 rdx  32 rcx  40 how many  48 a map while it is made */
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, 24(%rsp)
	movq	%rcx, 32(%rsp)
	movq	%rdx, (%rsp)
	movq	$0, 8(%rsp)
0:	movl	(%rbx), %eax
	movl	(%r12), %ecx
	cmpl	$'s', %eax
	je	1f
	cmpl	$'i', %eax
	je	2f
	cmpl	$'b', %eax
	je	3f
	cmpl	$'f', %eax
	je	4f
	cmpl	$'r', %eax
	je	.Ljd_rec
	cmpl	$'o', %eax
	je	5f
	cmpl	$'l', %eax
	je	6f
	cmpl	$'m', %eax
	je	.Ljd_map
	jmp	.Ljd_yes			/* any */
1:	cmpl	$2, %ecx
	je	.Ljd_yes
	jmp	.Ljd_no
2:	cmpl	$1, %ecx
	je	.Ljd_yes
	jmp	.Ljd_no
3:	cmpl	$3, %ecx
	je	.Ljd_yes
	jmp	.Ljd_no
4:	cmpl	$5, %ecx
	je	.Ljd_yes
	cmpl	$1, %ecx			/* 1 is the F 1.0 too */
	jne	.Ljd_no
	pxor	%xmm0, %xmm0
	cvtsi2sdq 8(%r12), %xmm0
	movsd	%xmm0, 8(%r12)
	movl	$5, (%r12)
	jmp	.Ljd_yes
5:	cmpl	$8, %ecx			/* null is None, and what is not is Some of it */
	je	.Ljd_yes
	movl	$40, %edi
	call	al_aalloc
	movups	(%r12), %xmm0
	movups	16(%r12), %xmm1
	movq	32(%r12), %rcx
	movups	%xmm0, (%rax)
	movups	%xmm1, 16(%rax)
	movq	%rcx, 32(%rax)
	movq	$8, (%r12)
	movq	$0, 8(%r12)
	leaq	jd_some(%rip), %rcx
	movq	%rcx, 16(%r12)
	movq	%rax, 24(%r12)
	movq	$1, 32(%r12)
	movq	%rax, %r12
	movq	8(%rbx), %rbx
	jmp	0b
6:	cmpl	$4, %ecx			/* each one of a list */
	jne	.Ljd_no
	movq	8(%rbx), %rbx
	movslq	32(%r12), %rbp
	movq	24(%r12), %r12
	xorl	%r13d, %r13d
61:	cmpq	%rbp, %r13
	jae	.Ljd_yes
	movq	%r13, 16(%rsp)
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%rsp, %rdx
	movq	32(%rsp), %rcx
	call	jd_fit
	testl	%eax, %eax
	je	.Ljd_out
	incq	%r13
	addq	$40, %r12
	jmp	61b
.Ljd_rec:					/* r13 its fields, rbp what is said of them, r14 the rows of the object, r15 the new ones */
	cmpl	$6, %ecx
	jne	.Ljd_no
	movq	8(%rbx), %rbx
	movq	8(%rbx), %rdi
	movq	%rdi, 40(%rsp)
	leaq	1(%rdi,%rdi,2), %rdi
	shlq	$4, %rdi
	call	al_aalloc
	movq	%rax, %r15
	movq	%rax, 48(%rsp)
	movq	16(%rbx), %rbp
	movq	24(%r12), %r14
	movq	40(%rsp), %r13
7:	decq	%r13
	js	79f
	movq	(%rbp), %rdi
	movq	%rdi, 8(%rsp)
	movq	%rdi, (%r15)
	leaq	jr_recx(%rip), %rax
	cmpq	%rax, 16(%r12)			/* one with many names knows where each one is */
	jne	71f
	movq	%rdi, %rsi
	movq	%r14, %rdi
	movl	32(%r12), %edx
	call	jfind
	testq	%rax, %rax
	js	75f
	leaq	(%rax,%rax,2), %rsi
	shlq	$4, %rsi
	addq	%r14, %rsi
	jmp	73f
71:	movslq	32(%r12), %rsi			/* the last one with that name */
	leaq	(%rsi,%rsi,2), %rsi
	shlq	$4, %rsi
	addq	%r14, %rsi
72:	cmpq	%r14, %rsi
	je	75f
	subq	$48, %rsi
	movq	(%rsi), %rdx
	xorl	%ecx, %ecx
721:	movzbl	(%rdi,%rcx), %eax
	cmpb	(%rdx,%rcx), %al
	jne	72b
	incq	%rcx
	testl	%eax, %eax
	jne	721b
73:	movups	8(%rsi), %xmm0
	movups	24(%rsi), %xmm1
	movq	40(%rsi), %rax
	movups	%xmm0, 8(%r15)
	movups	%xmm1, 24(%r15)
	movq	%rax, 40(%r15)
	movq	8(%rbp), %rdi
	leaq	8(%r15), %rsi
	movq	%rsp, %rdx
	movq	32(%rsp), %rcx
	call	jd_fit
	testl	%eax, %eax
	je	.Ljd_out
74:	addq	$16, %rbp
	addq	$48, %r15
	jmp	7b
75:	movq	8(%rbp), %rax			/* it is not there: an Option is None */
	cmpl	$'o', (%rax)
	jne	76f
	movq	$8, 8(%r15)
	movq	$0, 16(%r15)
	leaq	jr_none(%rip), %rax
	movq	%rax, 24(%r15)
	movq	$0, 32(%r15)
	movq	$0, 40(%r15)
	jmp	74b
76:	movq	%rsp, %rdi
	leaq	jd_lost(%rip), %rsi
	leaq	jd_empty(%rip), %rdx
	leaq	jd_empty(%rip), %rcx
	jmp	.Ljd_say
79:	movq	(%rbx), %rax
	movq	%rax, 16(%r12)
	movq	48(%rsp), %rax
	movq	%rax, 24(%r12)
	movq	40(%rsp), %rax
	movl	%eax, 32(%r12)
	jmp	.Ljd_yes
.Ljd_map:					/* the names and the values of an object, as those of map_set: of two with one name, the last one */
	cmpl	$6, %ecx
	jne	.Ljd_no
	movq	8(%rbx), %rbx
	movslq	32(%r12), %rbp
	movq	24(%r12), %r14
	movl	$80, %edi			/* the map, and a name */
	call	al_aalloc
	movq	%rax, %r15
	movl	$12, (%r15)
	movl	$2, 40(%r15)
8:	decq	%rbp
	js	81f
	movq	(%r14), %rax
	movq	%rax, 8(%rsp)
	movq	%rax, 40+16(%r15)
	movq	%rbx, %rdi
	leaq	8(%r14), %rsi
	movq	%rsp, %rdx
	movq	32(%rsp), %rcx
	call	jd_fit
	testl	%eax, %eax
	je	.Ljd_out
	movq	%r15, %rdi
	leaq	40(%r15), %rsi
	leaq	8(%r14), %rdx
	call	nat_mapput
	addq	$48, %r14
	jmp	8b
81:	movups	(%r15), %xmm0
	movups	16(%r15), %xmm1
	movq	32(%r15), %rax
	movups	%xmm0, (%r12)
	movups	%xmm1, 16(%r12)
	movq	%rax, 32(%r12)
	movl	$12, (%r12)
.Ljd_yes:
	movl	$1, %eax
.Ljd_out:
	addq	$72, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
.Ljd_no:					/* title: it has to be S, and it is I */
	movl	(%rbx), %edx
	movq	8(%rbx), %rcx
	cmpl	$'r', %edx
	jne	1f
	movq	(%rcx), %rdx
	jmp	2f
1:	leaq	jd_wants(%rip), %rsi
	call	jd_word
	movq	%rsi, %rdx
2:	movl	(%r12), %eax
	movq	%rdx, %rbx
	movl	%eax, %edx
	leaq	jd_gets(%rip), %rsi
	call	jd_word
	movq	%rsi, %rcx
	movq	%rbx, %rdx
	movq	24(%rsp), %rdi
	leaq	jd_other(%rip), %rsi
.Ljd_say:					/* rdi where, rsi what is wrong, with rdx and rcx in it */
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	%rcx, %r14
	xorl	%edi, %edi			/* once to know how long it is, and once to write it */
	call	jd_text
	leaq	1(%rdi), %rdi
	call	al_aalloc
	movq	32(%rsp), %rcx
	movq	%rax, (%rcx)
	movq	%rax, %rdi
	call	jd_text
	xorl	%eax, %eax
	jmp	.Ljd_out
/* the word for edx in the list rsi: a byte and its word, each > rsi */
jd_word:
1:	movzbl	(%rsi), %eax
	incq	%rsi
	cmpl	%edx, %eax
	je	3f
	testl	%eax, %eax
	je	3f
2:	incq	%rsi
	cmpb	$0, -1(%rsi)
	jne	2b
	jmp	1b
3:	ret
/* all that is wrong to rdi: r12 where %1 is r13, %2 r14; rbx the place. rdi below 4096 is a count, and nothing is written > rdi its end */
jd_text:
	xorl	%ebp, %ebp			/* 1 something was written of the place */
	cmpq	$1, %rdi
	sbbl	%r15d, %r15d			/* -1 only count */
	movq	%rbx, %rax
	xorl	%edx, %edx			/* the places, from who has all the others. They are turned round, and back */
1:	testq	%rax, %rax
	je	2f
	movq	(%rax), %rcx
	movq	%rdx, (%rax)
	movq	%rax, %rdx
	movq	%rcx, %rax
	jmp	1b
2:	xorl	%r8d, %r8d
3:	testq	%rdx, %rdx
	je	6f
	movq	(%rdx), %r9
	movq	%r8, (%rdx)
	movq	%rdx, %r8
	movq	8(%rdx), %rsi
	testq	%rsi, %rsi
	je	4f
	testl	%ebp, %ebp
	je	31f
	movb	$'.', %al
	call	jd_put
31:	call	jd_puts
	movl	$1, %ebp
	jmp	5f
4:	movb	$'[', %al
	call	jd_put
	pushq	%rdx
	movq	16(%rdx), %rax
	movl	$10, %ecx
	xorl	%esi, %esi
41:	xorl	%edx, %edx
	divq	%rcx
	addl	$'0', %edx
	pushq	%rdx
	incl	%esi
	testq	%rax, %rax
	jne	41b
42:	popq	%rax
	call	jd_put
	decl	%esi
	jne	42b
	popq	%rdx
	movb	$']', %al
	call	jd_put
	movl	$1, %ebp
5:	movq	%r9, %rdx
	jmp	3b
6:	testl	%ebp, %ebp
	je	7f
	leaq	jd_colon(%rip), %rsi
	call	jd_puts
7:	movq	%r12, %rsi
8:	movb	(%rsi), %al
	incq	%rsi
	testb	%al, %al
	je	9f
	cmpb	$2, %al
	ja	81f
	pushq	%rsi
	cmpb	$1, %al
	movq	%r13, %rsi
	cmovne	%r14, %rsi
	call	jd_puts
	popq	%rsi
	jmp	8b
81:	call	jd_put
	jmp	8b
9:	xorl	%eax, %eax
	testl	%r15d, %r15d
	jne	91f
	movb	%al, (%rdi)
91:	ret
jd_puts:
1:	movb	(%rsi), %al
	testb	%al, %al
	je	9f
	call	jd_put
	incq	%rsi
	jmp	1b
9:	ret
jd_put:
	testl	%r15d, %r15d
	jne	1f
	movb	%al, (%rdi)
1:	incq	%rdi
	ret
	.section .rodata
	.globl	n_json_read
n_json_read: .string "json_read"
jm_type: .string "the name of a type"
jd_some: .string "Some"
jd_ok:	.string "Ok"
jd_err:	.string "Err"
jd_nojson: .string "it is not JSON"
jd_much: .string "there is too much inside of something else: the limit is 20000"
jd_lost: .string "it is not there"
jd_other: .string "it has to be \001, and it is \002"
jd_colon: .string ": "
jd_empty: .byte 0
jd_wants: .string "sS", "iI", "fF", "bB", "la list", "man object", "\000?"
jd_gets: .string "\001I", "\002S", "\003B", "\004a list", "\005F", "\006an object", "\010null", "\000?"
	.local	jd_ways, jd_last, jd_first
	.comm	jd_ways, 8, 8
	.comm	jd_last, 1024, 16
	.comm	jd_first, 8, 8
	.text
	.section	.rodata
	.globl	n_keys, n_json_ok
n_keys:	.string	"keys"
jm_map:	.string	"M or a record"
jm_s:	.string	"S"
n_json_ok: .string "json_ok"
jr_numset: .string "+-0123456789.eE"
jr_escs: .string "\"\\/bfnrtu"
jr_intset: .string "-0123456789"
jr_t:	.string	"true"
jr_f:	.string	"false"
jr_n:	.string	"null"
jr_none: .string "None"
jr_rec:	.string	"Json"
	.globl	jr_recx
jr_recx: .string "Json"				/* the same, for those that have a place before their rows */
	.globl	n_map_or
n_map_or: .string "map_or"

	.text
	/* flt_put(buf of 40, _, _, number): the shortest text that reads back as the same number */
	.globl	flt_put
	.type	flt_put, @function
flt_put:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movsd	%xmm0, (%rsp)
	movq	%rdi, %rbx
	movl	$15, %r12d
.Lflt1:
	movq	%rbx, %rdi
	movl	$40, %esi
	leaq	.Lfltg(%rip), %rdx
	movl	%r12d, %ecx
	movsd	(%rsp), %xmm0
	movl	$1, %eax
	call	snprintf@PLT
	incl	%r12d
	cmpl	$18, %r12d
	je	.Lflt2
	movq	%rbx, %rdi
	xorl	%esi, %esi
	call	strtod@PLT
	movq	%xmm0, %rax
	cmpq	(%rsp), %rax
	jne	.Lflt1
.Lflt2:
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	flt_put, .-flt_put
.Lfltg:	.string	"%.*g"

	/* flt_out(number): the same, to the output, without end of line */
	.globl	flt_out
flt_out:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$48, %rsp
	andq	$-16, %rsp
	movq	%rsp, %rdi
	call	flt_put
	movq	%rsp, %rdi
	movq	stdout(%rip), %rsi
	call	fputs@PLT
	leave
	ret

	/* flt_lit(number): as it is written in a program: with a point, never with an exponent */
	.globl	flt_lit
flt_lit:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	subq	$800, %rsp
	andq	$-16, %rsp
	movsd	%xmm0, 784(%rsp)
	movl	$1, %ebx
1:	movq	%rsp, %rdi
	movl	$780, %esi
	leaq	flt_f(%rip), %rdx
	movl	%ebx, %ecx
	movsd	784(%rsp), %xmm0
	movl	$1, %eax
	call	snprintf@PLT
	incl	%ebx
	cmpl	$400, %ebx
	je	2f
	movq	%rsp, %rdi
	xorl	%esi, %esi
	call	strtod@PLT
	movq	%xmm0, %rax
	cmpq	784(%rsp), %rax
	jne	1b
2:	movq	%rsp, %rdi
	movq	stdout(%rip), %rsi
	call	fputs@PLT
	leaq	-16(%rbp), %rsp
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
flt_f:	.string	"%.*f"
