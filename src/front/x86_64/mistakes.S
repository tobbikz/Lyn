/* All the mistakes of a program in one run of --check (#578). Who finds one calls die, as always: it says it, and here it is decided who goes on.
 *
 *	mist_try(f, a, b, c, d) calls f and gives 0, or 1 when it ended in a mistake: the stack, the registers and what the checker knows of where it is are
 *	as they were. A statement is tried by itself, and what it binds is then of nobody knows what kind: so nothing is said that only comes from that one.
 *	When a text cannot be read it goes on at the next line that begins with f/ .f/ r/ e/ i/ (mist_line), and types are not looked at.
 *
 * What would be said twice for one reason is said once (mist_new): a name that nobody has, or an effect, in its function.
 * A run that is no --check has mist_on 0, and ends at the first one.
 */
	.section .note.GNU-stack,"",@progbits
	.set	MOST_SAID, 20
	.set	MB, 16384
	.bss
	.globl	mist_on, mist_n, mist_syn, mist_go, mist_stop, mist_buf, mist_words, mist_item, json_on
	.balign	8
mist_to: .skip	8				/* the last mist_try that is going on */
mist_syn: .skip	8				/* the file that is read: its stack, and where it goes on */
mist_go: .skip	8
mist_bads: .skip 8*64				/* statements and expressions with a mistake: they are not looked at once more */
mist_words: .skip 8				/* the words of this file that Lyn does not take: 0 the one before  8 which piece of the text */
mist_keys: .skip 8*MOST_SAID
mist_on: .skip	4
mist_n:	.skip	4				/* how many were said */
mist_bn: .skip	4
mist_item: .skip 4				/* the piece where what is read begins, -1 none is */
mist_stop: .skip 4				/* 1 a mistake that makes others: two functions with one name */
	.globl	json_on
json_on: .skip	4				/* --check --json: the mistakes go as JSON (#798) */
json_n:	.skip	4
	.balign	8
json_buf: .skip	8
json_cap: .skip	8
	.pushsection .bss.zz,"aw",@nobits
mist_buf: .skip	MB
	.popsection
	.text

/* the next characters at rdi go to the hash rax, up to a zero */
mist_hash:
	movabsq	$0x100000001b3, %r8
1:	movzbl	(%rdi), %ecx
	testl	%ecx, %ecx
	je	9f
	incq	%rdi
	xorq	%rcx, %rax
	imulq	%r8, %rax
	jmp	1b
9:	ret

/* the mistake that is written in mist_buf, before anything of it is said > eax 1 it is new. After the last one that is said the program ends */
	.globl	mist_new
	.type	mist_new, @function
mist_new:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	leaq	mist_buf(%rip), %rbx
	movl	(%rbx), %r12d
	movl	chk_loc(%rip), %r13d		/* and where it is */
	movabsq	$0x9E3779B97F4A7C15, %rax
	imulq	%rax, %r13
	xorq	chk_fn(%rip), %r13
	cmpq	$0, chk_fn(%rip)
	jne	1f
	movq	cur_src_path(%rip), %r13
	cmpl	$'l'|'i'<<8|'n'<<16|'e'<<24, %r12d
	jne	1f
	movl	mist_item(%rip), %ecx		/* with such a word in it, what comes after that is not what it seems */
	testl	%ecx, %ecx
	js	14f
	movq	mist_words(%rip), %rax
13:	testq	%rax, %rax
	je	14f
	movl	8(%rax), %edx
	movq	(%rax), %rax
	cmpl	%ecx, %edx
	jl	13b
	cmpl	tp(%rip), %edx
	jg	13b
	xorl	%eax, %eax
	jmp	9f
14:	xorl	%eax, %eax			/* of the text: one in each line, the first */
11:	movzbl	5(%rbx), %ecx
	incq	%rbx
	subl	$'0', %ecx
	cmpl	$9, %ecx
	ja	12f
	imull	$10, %eax, %eax
	addl	%ecx, %eax
	jmp	11b
12:	movabsq	$0x9E3779B97F4A7C15, %rcx
	imulq	%rcx, %rax
	xorq	%r13, %rax
	jmp	6f
1:	cmpl	$'E'|'3'<<8|'0'<<16|'0'<<24, %r12d
	je	2f
	cmpl	$'E'|'3'<<8|'0'<<16|'8'<<24, %r12d
	jne	3f
2:	movq	chk_fn(%rip), %r13		/* there is no function, no type of that name: once in each function */
	jmp	5f
3:	cmpl	$'E'|'3'<<8|'1'<<16|'1'<<24, %r12d
	jne	4f
	movq	chk_fn(%rip), %r13
	movq	%rbx, %rdi			/* `write_file` needs / fs: the effect, and not who has it */
	leaq	mist_needs(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	cmovne	%rax, %rbx
	jmp	5f
4:	andl	$0xFFFFFF, %r12d		/* E340, E341: the place, and not what gets there */
	cmpl	$'E'|'3'<<8|'4'<<16, %r12d
	jne	5f
	movzbl	3(%rbx), %eax
	subl	$'0', %eax
	cmpl	$1, %eax
	ja	5f
	addq	$6, %rbx
	movq	%rbx, %rdi
	leaq	mist_gets(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	5f
	movq	%rax, %r12
	pushq	(%r12)
	movb	$0, (%r12)
	movq	%rbx, %rdi			/* `run > begin > ci` is run: the way there is no other place */
41:	incq	%rdi
	movzbl	(%rdi), %eax
	testl	%eax, %eax
	je	42f
	cmpl	$' ', %eax
	je	42f
	cmpl	$'`', %eax
	jne	41b
42:	pushq	(%rdi)
	pushq	%rdi
	movb	$0, (%rdi)
	movq	%rbx, %rdi
	movq	%r13, %rax
	call	mist_hash
	popq	%rdi
	popq	(%rdi)
43:	cmpb	$'`', (%rdi)
	je	44f
	incq	%rdi
	cmpb	$0, -1(%rdi)
	jne	43b
	decq	%rdi
44:	call	mist_hash
	popq	(%r12)
	jmp	6f
5:	movq	%rbx, %rdi
	movq	%r13, %rax
	call	mist_hash
6:	movslq	mist_n(%rip), %rcx
	leaq	mist_keys(%rip), %rdx
7:	decq	%rcx
	js	8f
	cmpq	%rax, (%rdx,%rcx,8)
	jne	7b
	xorl	%eax, %eax
	jmp	9f
8:	movslq	mist_n(%rip), %rcx
	cmpl	$MOST_SAID, %ecx
	jge	10f
	movq	%rax, (%rdx,%rcx,8)
	incl	mist_n(%rip)
	movl	$1, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
10:	leaq	mist_more(%rip), %rsi
	jmp	mist_last

/* the mistake was said, or it was not new: on with what comes after it. Does not come back */
	.globl	mist_back
mist_back:
	movq	mist_to(%rip), %rax
	testq	%rax, %rax
	jne	1f
	movq	mist_syn(%rip), %rax
	testq	%rax, %rax
	je	mist_end1
	movq	%rax, %rsp
	jmp	*mist_go(%rip)
1:	movq	%rax, %rsp
	popq	mist_to(%rip)
	.irp	x, chk_mod, chk_fn
	popq	\x(%rip)
	.endr
	.irp	x, rk_trying, rk_want, rk_in_clos, chk_loops, chk_n
	popq	%rax
	movl	%eax, \x(%rip)
	.endr
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	movl	$1, %eax
	ret
/* rdi(rsi, rdx, rcx, r8), with our own rbx rbp r12 to r15 > eax 0, or 1 when it ended in a mistake */
	.globl	mist_try
	.type	mist_try, @function
mist_try:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	.irp	x, chk_n, chk_loops, rk_in_clos, rk_want, rk_trying
	movl	\x(%rip), %eax
	pushq	%rax
	.endr
	pushq	chk_fn(%rip)
	pushq	chk_mod(%rip)
	pushq	mist_to(%rip)
	movq	%rsp, mist_to(%rip)
	subq	$8, %rsp
	movq	%rdi, %rax
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	movq	%rcx, %rdx
	movq	%r8, %rcx
	call	*%rax
	addq	$8, %rsp
	popq	mist_to(%rip)
	addq	$7*8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	xorl	%eax, %eax
	ret

/* die with rdi rsi rdx rcx, and when --check says all of them it comes back */
	.globl	mist_die
mist_die:
	xorl	%eax, %eax
	cmpl	$0, mist_on(%rip)
	jne	1f
	call	die
1:	movq	%rcx, %r8
	movq	%rdx, %rcx
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	leaq	die(%rip), %rdi
	jmp	mist_try

/* the same, of a word of the text that is the piece tp */
	.globl	mist_word
mist_word:
	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	movl	$16, %edi
	call	aalloc
	movq	mist_words(%rip), %rcx
	movq	%rcx, (%rax)
	movl	tp(%rip), %ecx
	movl	%ecx, 8(%rax)
	movq	%rax, mist_words(%rip)
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	jmp	mist_die

/* the statement, or expression, rdi has a mistake */
	.globl	mist_bad, mist_is
mist_bad:
	movslq	mist_bn(%rip), %rax
	cmpl	$64, %eax
	jge	1f
	incl	mist_bn(%rip)
	leaq	mist_bads(%rip), %rcx
	movq	%rdi, (%rcx,%rax,8)
1:	ret
/* has it? > eax. Keeps the others but rcx */
mist_is:
	movslq	mist_bn(%rip), %rax
	leaq	mist_bads(%rip), %rcx
1:	decq	%rax
	js	2f
	cmpq	%rdi, (%rcx,%rax,8)
	jne	1b
	movl	$1, %eax
	ret
2:	xorl	%eax, %eax
	ret

/* the end of --check, when there were mistakes */
	.globl	mist_end
	.type	mist_end, @function
mist_end:
	cmpl	$0, mist_n(%rip)
	jne	mist_end1
	ret
mist_end1:
	cmpl	$0, json_on(%rip)
	jne	json_done
	cmpl	$1, mist_n(%rip)
	jle	1f
	leaq	mist_all(%rip), %rsi
mist_last:
	andq	$-16, %rsp
	movl	mist_n(%rip), %edx
	movq	stderr(%rip), %rdi
	xorl	%eax, %eax
	call	fprintf@PLT
1:	andq	$-16, %rsp
	movl	$1, %edi
	call	exit@PLT

/* one mistake of mist_buf, as JSON (#798) */
	.globl	json_add
	.type	json_add, @function
json_add:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$4096, %rsp			/* 0 escaped message · 2048 escaped file · 3072 code */
	leaq	mist_buf(%rip), %rbx
	movq	cur_src_path(%rip), %r12
	testq	%r12, %r12
	jne	1f
	leaq	d_q(%rip), %r12
1:	xorl	%r13d, %r13d
	movl	chk_loc(%rip), %edi
	testl	%edi, %edi
	je	2f
	call	dbg_unpack
	movq	%rax, %r12
	movl	%edx, %r13d
2:	movq	%r12, %rdi
	movl	%r13d, %esi
	movq	%rbx, %rdx
	leaq	3072(%rsp), %rcx
	call	json_where			/* eax column; line may change for a syntax message */
	movl	%eax, %r14d
	movl	%edx, %r13d
	leaq	js_syn(%rip), %rax
	movq	%rax, 3080(%rsp)
	cmpb	$'E', (%rbx)
	jne	3f
	movzbl	1(%rbx), %eax
	subl	$'0', %eax
	cmpl	$9, %eax
	ja	3f
	leaq	3072(%rsp), %rax
	movb	(%rbx), %cl
	movb	%cl, (%rax)
	movb	1(%rbx), %cl
	movb	%cl, 1(%rax)
	movb	2(%rbx), %cl
	movb	%cl, 2(%rax)
	movb	3(%rbx), %cl
	movb	%cl, 3(%rax)
	movb	$0, 4(%rax)
	movq	%rax, 3080(%rsp)
3:	movq	%rsp, %rdi
	movq	%rbx, %rsi
	call	json_esc
	leaq	2048(%rsp), %rdi
	movq	%r12, %rsi
	call	json_esc
	movq	%rsp, %rdi
	call	strlen@PLT
	leaq	2048(%rsp), %rdi
	movq	%rax, %rbx
	call	strlen@PLT
	leaq	512(%rbx,%rax), %rbx		/* room for the object */
	movq	json_buf(%rip), %rdi
	testq	%rdi, %rdi
	jne	4f
	movb	$0, json_zero(%rip)
4:	movq	json_buf(%rip), %rdi
	call	json_len
	movq	%rax, %r15			/* used */
	leaq	(%r15,%rbx), %rsi
	movq	json_buf(%rip), %rdi
	call	realloc@PLT
	movq	%rax, json_buf(%rip)
	leaq	(%rax,%r15), %rdi
	cmpq	$0, %r15
	je	5f
	movb	$',', (%rdi)
	incq	%rdi
5:	subq	$16, %rsp
	movl	%r14d, (%rsp)
	leaq	16(%rsp), %rax
	movq	%rax, 8(%rsp)
	leaq	js_fmt(%rip), %rsi
	movq	3080+16(%rsp), %rdx
	leaq	2048+16(%rsp), %rcx
	movl	%r13d, %r8d
	movl	$800, %r9d			/* overwritten: size goes in rsi */
	movq	%rdi, %r15
	movq	%r15, %rdi
	movq	%rbx, %rsi
	leaq	js_fmt(%rip), %rdx
	movq	3080+16(%rsp), %rcx
	leaq	2048+16(%rsp), %r8
	movl	%r13d, %r9d
	xorl	%eax, %eax
	call	snprintf@PLT
	addq	$16, %rsp
	incl	json_n(%rip)
	addq	$4096, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

json_len:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	1f
	jmp	strlen@PLT
1:	ret

json_done:
	movq	stdout(%rip), %rsi
	leaq	js_lb(%rip), %rdi
	call	fputs@PLT
	movq	json_buf(%rip), %rdi
	testq	%rdi, %rdi
	je	1f
	movq	stdout(%rip), %rsi
	call	fputs@PLT
1:	movq	stdout(%rip), %rsi
	leaq	js_rb(%rip), %rdi
	call	fputs@PLT
	movl	$1, %edi
	call	exit@PLT

	.globl	json_ok
	.type	json_ok, @function
json_ok:
	leaq	js_empty(%rip), %rdi
	call	puts@PLT
	ret

/* rdi dest, rsi text: JSON string body */
json_esc:
	movzbl	(%rsi), %eax
	testl	%eax, %eax
	je	9f
	incq	%rsi
	cmpl	$'\\', %eax
	je	2f
	cmpl	$'"', %eax
	je	2f
	cmpl	$10, %eax
	je	3f
	cmpl	$32, %eax
	jb	1b
	movb	%al, (%rdi)
	incq	%rdi
	jmp	json_esc
2:	movb	$'\\', (%rdi)
	movb	%al, 1(%rdi)
	addq	$2, %rdi
	jmp	json_esc
3:	movb	$'\\', (%rdi)
	movb	$'n', 1(%rdi)
	addq	$2, %rdi
	jmp	json_esc
1:	jmp	json_esc
9:	movb	$0, (%rdi)
	ret

/* rdi file, esi line, rdx message, rcx line scratch > eax column, edx line */
json_where:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$520, %rsp
	movq	%rdi, %r12
	movl	%esi, %r13d
	movq	%rdx, %r14
	movq	%rdx, 508(%rsp)
	movl	$1, %r15d
	cmpb	$'l', (%r14)			/* line N, column M: */
	jne	1f
	cmpb	$'i', 1(%r14)
	jne	1f
	leaq	2(%r14), %rdi
	/* parse after "ne " */
	movq	%r14, %rdi
	addq	$5, %rdi
	call	atoi@PLT
	testl	%eax, %eax
	jle	1f
	movl	%eax, %r13d
	movq	%r14, %rdi
	leaq	js_colw(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	1f
	leaq	8(%rax), %rdi
	call	atoi@PLT
	testl	%eax, %eax
	jle	1f
	movl	%eax, %r15d
	jmp	8f
1:	testl	%r13d, %r13d
	jle	8f
	movq	%r12, %rdi
	leaq	d_r(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	8f
	movq	%rax, %rbx
	movl	$1, 504(%rsp)
2:	movl	504(%rsp), %eax
	cmpl	%r13d, %eax
	jg	3f
	movq	%rsp, %rdi
	movl	$500, %esi
	movq	%rbx, %rdx
	call	fgets@PLT
	testq	%rax, %rax
	je	3f
	movl	504(%rsp), %eax
	cmpl	%r13d, %eax
	je	4f
	incl	504(%rsp)
	jmp	2b
	/* the line is in the buffer when r8d is the line */
3:	movq	%rbx, %rdi
	call	fclose@PLT
	jmp	8f
4:	movq	%rbx, %rdi
	call	fclose@PLT
	/* name between the first pair of ` */
	movq	%r14, %rdi
	movl	$'`', %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	5f
	leaq	1(%rax), %r12
	movq	%r12, %rdi
	movl	$'`', %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	8f
	movq	%rax, %r14
	movzbl	(%r14), %ecx
	movb	%cl, 500(%rsp)
	movb	$0, (%r14)
	movq	%rsp, %rdi
	movq	%r12, %rsi
	call	strstr@PLT
	movzbl	500(%rsp), %ecx
	movb	%cl, (%r14)
	testq	%rax, %rax
	je	5f
	subq	%rsp, %rax
	leal	1(%eax), %r15d
	jmp	8f
5:	/* no `name`: the last word of the message, if the line has it */
	movq	508(%rsp), %r14
	movq	%r14, %rdi
	call	strlen@PLT
	testq	%rax, %rax
	je	8f
	leaq	-1(%r14,%rax), %rdi
6:	cmpq	%r14, %rdi
	jbe	7f
	movzbl	(%rdi), %eax
	cmpl	$' ', %eax
	je	71f
	decq	%rdi
	jmp	6b
71:	incq	%rdi
	jmp	72f
7:	movq	%r14, %rdi
72:	movq	%rdi, %rsi
	movq	%rsp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	8f
	subq	%rsp, %rax
	leal	1(%eax), %r15d
8:	movl	%r15d, %eax
	movl	%r13d, %edx
	addq	$520, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

	.section	.rodata
d_q:	.string	"?"
d_r:	.string	"r"
js_syn:	.string	"syntax"
js_colw: .string "column "
js_fmt:	.string	"{\"code\":\"%s\",\"file\":\"%s\",\"line\":%d,\"column\":%d,\"message\":\"%s\",\"fix\":\"see lyn explain\"}"
js_lb:	.string	"["
js_rb:	.string	"]\n"
js_empty: .string "[]\n"
	.bss
json_zero: .skip 1
	.text


/* a mistake in what begins at the piece of the text edi: where does the next thing begin? > eax. Not before what was read of it */
	.globl	mist_line
	.type	mist_line, @function
mist_line:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %r12d
	movl	tp(%rip), %ebx
	cmpl	%r12d, %ebx
	cmovl	%r12d, %ebx
	cmpl	tok_n(%rip), %ebx
	jge	8f
1:	cmpl	%r12d, %ebx			/* the first piece of this line */
	jle	3f
	leal	-1(%rbx), %eax
	call	5f
	movl	24(%rax), %r13d
	movl	%ebx, %eax
	call	5f
	cmpl	%r13d, 24(%rax)
	jne	2f
	decl	%ebx
	jmp	1b
3:	incl	%ebx
2:	cmpl	tok_n(%rip), %ebx
	jge	8f
	movl	%ebx, %eax
	call	5f
	movq	%rax, %rcx
	movl	(%rcx), %eax
	testl	%eax, %eax
	je	9f
	testl	%ebx, %ebx
	je	4f
	movl	24(%rcx), %edx
	cmpl	%edx, -32+24(%rcx)
	je	3b
4:	cmpl	$13, %eax			/* .f/ */
	jne	41f
	addq	$32, %rcx
	movl	(%rcx), %eax
41:	cmpl	$1, %eax
	jne	3b
	cmpl	$33, 32(%rcx)
	jne	3b
	movq	8(%rcx), %rax
	testq	%rax, %rax
	je	3b
	cmpb	$0, 1(%rax)
	jne	3b
	movzbl	(%rax), %eax
	cmpl	$'f', %eax
	je	9f
	cmpl	$'r', %eax
	je	9f
	cmpl	$'e', %eax
	je	9f
	cmpl	$'i', %eax
	jne	3b
	jmp	9f
8:	movl	tok_n(%rip), %ebx		/* the piece that is the end */
	decl	%ebx
9:	movl	%ebx, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
5:	cltq
	shlq	$5, %rax
	addq	toks(%rip), %rax
	ret

	.section .rodata
mist_needs: .string " needs / "
mist_gets: .string " gets "
mist_all: .string "lyn: %d mistakes\n"
mist_more: .string "lyn: %d mistakes, and there are more\n"
