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
.Ljv_rec:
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
	jle	4b				/* not hex, or NUL: nothing to add */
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
j_toodeep: .string "E324: %s: there is too much inside of something else: the limit is 20000"
	.text

/* map_or(m, key, other): the value under key, or other. For maps, records and JSON */
	.globl	h_map_or
h_map_or:
	subq	$88, %rsp
	movl	$3, %edi
	call	sp_need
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
	movdqu	(%rsi), %xmm0
	movdqu	16(%rsi), %xmm1
	movq	32(%rsi), %rax
	movups	%xmm0, (%r15)
	movups	%xmm1, 16(%r15)
	movq	%rax, 32(%r15)
	addq	$88, %rsp
	ret
.Lmo_other:
	movl	$2, %edi
	movq	%r15, %rdx
	call	sp_eval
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
