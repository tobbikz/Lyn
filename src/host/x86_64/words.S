/* words.S — texts and maps for the code that jit.S makes.
 *
 * A text ends in 0 and does not say how long it is: tlen keeps what it counted of the long ones until the next collection, in 64
 * places by where the text is and, for texts of TLBMIN bytes or more, in TLB places that short texts never take: a parser that makes
 * texts while it reads a long one does not count the long one again at each slice (#1131).
 *
 * `s = str_concat(s, x)` writes after the end of s when s is of nobody else (kind PKT, only in a variable: 16 the text, 24 its room,
 * 32 its length). `m = map_set(m, k, v)` the same (kind PKM). Who wants one of those as a value gets it as any other (nat_unpack), and
 * from then on it does not change.
 *
 * A map has its names one after another (16), its values (24) and how many (32), in the order in which they came. Before its names: the
 * room, how many names are there, the size of its index less 1, and the place of the names ^ WMAGIC, that says that it is so. After them the
 * index: 8 bytes each, 0 or the hash and in the high half which one + 1. A map that gets a new name shares all of it with the old one, that
 * goes on having those that it had.
 */
	.section	.note.GNU-stack,"",@progbits
	.set	PKT, 47
	.set	PKM, 48
	.set	WH, 32				/* bytes before the names */
	.set	TLB, 16				/* places of the long texts in tlen */
	.set	TLBMIN, 1024
	.text

/* rdi a text > rax how long. rdi and rsi are kept */
	.globl	tlen
	.type	tlen, @function
tlen:
	testq	%rdi, %rdi
	je	8f
	movl	%edi, %eax
	andl	$4095, %eax
	cmpl	$4064, %eax
	ja	2f
	pxor	%xmm1, %xmm1
	movdqu	(%rdi), %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	testl	%eax, %eax
	jne	1f
	movdqu	16(%rdi), %xmm0
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	testl	%eax, %eax
	je	2f
	bsfl	%eax, %eax
	addl	$16, %eax
	ret
1:	bsfl	%eax, %eax
	ret
2:	movq	%rdi, %rcx			/* only of what the collector has: nobody writes there once it is a text */
	subq	gc_heap(%rip), %rcx
	jb	strkeep
	movq	gc_top(%rip), %rax
	shlq	$16, %rax
	cmpq	%rax, %rcx
	jae	strkeep
	movq	%rdi, %rcx
	shrq	$4, %rcx
	movq	%rdi, %rax
	shrq	$12, %rax
	xorq	%rax, %rcx
	andl	$63, %ecx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	tl_tab(%rip), %rdx
	leaq	(%rdx,%rcx,8), %rdx
	cmpq	%rdi, (%rdx)
	jne	3f
	movq	16(%rdx), %rax
	cmpq	tl_epoch(%rip), %rax
	jne	3f
	movq	8(%rdx), %rax
	ret
3:	movq	tl_epoch(%rip), %r8		/* the long ones have places of their own, that short ones never take (#1131) */
	leaq	tl_big(%rip), %rcx
	leaq	24*TLB(%rcx), %r9
4:	cmpq	%rdi, (%rcx)
	jne	5f
	cmpq	%r8, 16(%rcx)
	jne	5f
	movq	8(%rcx), %rax
	cmpb	$0, (%rdi,%rax)			/* a text that grew where it is has no 0 there any more */
	jne	5f
	movq	%rdi, (%rdx)
	movq	%rax, 8(%rdx)
	movq	%r8, 16(%rdx)
	ret
5:	addq	$24, %rcx
	cmpq	%r9, %rcx
	jb	4b
	pushq	%rdx
	call	strkeep
	popq	%rdx
	movq	%rdi, (%rdx)
	movq	%rax, 8(%rdx)
	movq	tl_epoch(%rip), %rcx
	movq	%rcx, 16(%rdx)
	cmpq	$TLBMIN, %rax
	jb	6f
	movl	tl_bigi(%rip), %r8d
	leal	1(%r8), %r9d
	andl	$TLB-1, %r9d
	movl	%r9d, tl_bigi(%rip)
	leaq	(%r8,%r8,2), %r8
	leaq	tl_big(%rip), %r9
	leaq	(%r9,%r8,8), %r9
	movq	%rdi, (%r9)
	movq	%rax, 8(%r9)
	movq	%rcx, 16(%r9)
6:	ret
8:	xorl	%eax, %eax
	ret
strkeep:
	pushq	%rdi
	pushq	%rsi
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	call	strlen@PLT
	leave
	popq	%rsi
	popq	%rdi
	ret
	.size	tlen, .-tlen

/* the text of the value rdi > rdi it, rax its length; CF when it is not a text */
	.type	wtext, @function
wtext:
	cmpl	$2, (%rdi)
	jne	1f
	movq	16(%rdi), %rdi
	call	tlen
	clc
	ret
1:	cmpl	$PKT, (%rdi)
	jne	2f
	movq	32(%rdi), %rax
	movq	16(%rdi), %rdi
	clc
	ret
2:	stc
	ret

/* a kit as anybody calls it: rdi where, rsi its name, and values: rdx rcx r8 (0 none). It says what is wrong */
	.type	wkit, @function
	.globl	wkit
wkit:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$160, %rsp
	andq	$-16, %rsp
	movq	%rdi, 144(%rsp)
	movq	%rsi, 152(%rsp)
	movq	%rdx, 32(%rsp)
	movq	%rcx, 56(%rsp)
	movq	%r8, 80(%rsp)
	xorl	%eax, %eax
1:	leaq	(%rax,%rax,2), %rcx
	leaq	24(%rsp,%rcx,8), %rdx
	cmpq	$0, 8(%rdx)
	je	2f
	movl	$16, (%rdx)
	movq	%rdx, (%rsp,%rax,8)
	movq	%rax, 136(%rsp)
	movq	8(%rdx), %rdi
	cmpl	$PKT, (%rdi)
	jb	11f
	call	nat_unpack
11:	movq	136(%rsp), %rax
	incl	%eax
	cmpl	$3, %eax
	jb	1b
2:	movl	%eax, %ecx
	movq	144(%rsp), %rdi
	movq	152(%rsp), %rsi
	movq	%rsp, %rdx
	call	kit_call
	leave
	ret

/* a text at rdi: rsi it */
wput:
	pxor	%xmm0, %xmm0
	movq	$2, (%rdi)
	movq	$0, 8(%rdi)
	movq	%rsi, 16(%rdi)
	movups	%xmm0, 24(%rdi)
	ret

/* str_packed(s, i): rdi a value, rsi which byte > rax */
	.globl	nat_code
	.type	nat_code, @function
nat_code:
	movq	%rdi, %r8
	cmpl	$2, (%rdi)
	jne	2f
	movq	16(%rdi), %rdi
	call	tlen
1:	cmpq	%rax, %rsi			/* also when it is less than 0 */
	jae	4f
	addq	%rdi, %rsi
	movzbl	(%rsi), %eax
	cmpl	$0x80, %eax
	jae	3f
	leaq	1(,%rax,8), %rax
	ret
2:	cmpl	$PKT, (%rdi)
	jne	5f
	movq	32(%rdi), %rax
	movq	16(%rdi), %rdi
	jmp	1b
3:	call	rs_utf8
	leaq	(%rcx,%rax,8), %rax
	ret
4:	xorl	%eax, %eax
	ret
5:	subq	$88, %rsp
	movq	$1, (%rsp)
	movq	%rsi, 8(%rsp)
	movq	%r8, %rdx
	movq	%rsp, %rcx
	xorl	%r8d, %r8d
	leaq	40(%rsp), %rdi
	leaq	n_str_packed(%rip), %rsi
	call	wkit
	movq	48(%rsp), %rax
	addq	$88, %rsp
	ret

/* str_slice(ffi_str(p), a, b): rdi where, rsi p, rdx and rcx from and to. Nothing after b is read */
	.globl	nat_cut
	.type	nat_cut, @function
nat_cut:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	movq	%rsi, %rdi
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	.Lns_go
1:	cmpq	%r13, %rax
	jge	.Lns_go
	cmpb	$0, (%rdi,%rax)
	je	.Lns_go
	incq	%rax
	jmp	1b
	.size	nat_cut, .-nat_cut

/* str_slice(s, a, b): rdi where, rsi a value, rdx and rcx from and to */
	.globl	nat_slice
	.type	nat_slice, @function
nat_slice:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rdx, %r12
	movq	%rcx, %r13
	movq	%rsi, %rdi
	call	wtext
	jc	5f
.Lns_go:
	xorl	%ecx, %ecx
	testq	%r12, %r12
	cmovs	%rcx, %r12
	cmpq	%rax, %r12
	cmovg	%rax, %r12
	testq	%r13, %r13
	cmovs	%rcx, %r13
	cmpq	%rax, %r13
	cmovg	%rax, %r13
	subq	%r12, %r13
	jle	3f
	leaq	(%rdi,%r12), %r14
	cmpq	$1, %r13
	je	2f
	leaq	1(%r13), %rdi
	call	aalloc
	movq	%rax, %rsi
	cmpq	$16, %r13
	ja	12f
	xorl	%ecx, %ecx			/* a short one: two pieces that may be one over the other */
	cmpq	$8, %r13
	jb	11f
	movq	(%r14), %rcx
	movq	-8(%r14,%r13), %rdx
	movq	%rcx, (%rax)
	movq	%rdx, -8(%rax,%r13)
	jmp	4f
11:	movzbl	(%r14,%rcx), %edx
	movb	%dl, (%rax,%rcx)
	incq	%rcx
	cmpq	%r13, %rcx
	jb	11b
	jmp	4f
12:	movq	%rax, %rdi
	movq	%r14, %rsi
	movq	%r13, %rdx
	movq	%rax, %r14
	call	memcpy@PLT
	movb	$0, (%r14,%r13)
	movq	%r14, %rsi
	jmp	4f
2:	movzbl	(%r14), %eax			/* one byte: they are all here */
	leaq	w1tab(%rip), %rsi
	leaq	(%rsi,%rax,2), %rsi
	jmp	4f
3:	leaq	w1tab(%rip), %rsi
4:	movq	%rbx, %rdi
	call	wput
6:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
5:	subq	$80, %rsp
	movq	$1, (%rsp)
	movq	%r12, 8(%rsp)
	movq	$1, 40(%rsp)
	movq	%r13, 48(%rsp)
	movq	%rdi, %rdx
	movq	%rsp, %rcx
	leaq	40(%rsp), %r8
	movq	%rbx, %rdi
	leaq	wn_slice(%rip), %rsi
	call	wkit
	addq	$80, %rsp
	jmp	6b

/* str_concat(a, b): rdi where, rsi and rdx the values */
	.globl	nat_cat
	.type	nat_cat, @function
nat_cat:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rdx, %r14
	movq	%rsi, %rdi
	movq	%rsi, %r15
	call	wtext
	jc	5f
	movq	%rdi, %r12
	movq	%rax, %r13
	movq	%r14, %rdi
	call	wtext
	jc	5f
	movq	%rdi, %r14
	movq	%rax, %r15
	leaq	1(%r13,%r15), %rdi
	call	aalloc
	pushq	%rax
	pushq	%rax
	movq	%rax, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	memcpy@PLT
	movq	(%rsp), %rdi
	addq	%r13, %rdi
	movq	%r14, %rsi
	movq	%r15, %rdx
	call	memcpy@PLT
	popq	%rsi
	popq	%rax
	addq	%r13, %r15
	movb	$0, (%rsi,%r15)
	movq	%rbx, %rdi
	call	wput
6:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
5:	movq	%rbx, %rdi
	leaq	wn_cat(%rip), %rsi
	movq	%r15, %rdx
	movq	%r14, %rcx
	xorl	%r8d, %r8d
	call	wkit
	jmp	6b

/* a text that grows needs rdx bytes > rdx how many it gets: twice as many, or a quarter more when it is long, as the memory ends at 8 GB. rcx is lost */
	.type	wroom, @function
wroom:	movq	%rdx, %rcx
	cmpq	$128<<20, %rdx
	jb	1f
	shrq	$2, %rcx
1:	addq	%rcx, %rdx
	ret

/* s = str_concat(s, x): rdi the variable, rsi the value of x, that is not s */
	.globl	nat_append
	.type	nat_append, @function
nat_append:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	cmpl	$2, (%rsi)
	jne	7f
	movq	16(%rsi), %rdi
	movzwl	(%rdi), %eax			/* one letter, most times */
	testl	$0xff00, %eax
	jne	1f
	testb	%al, %al
	setne	%al
	movzbl	%al, %eax
	jmp	2f
1:	call	tlen
2:	movq	%rdi, %r13
	movq	%rax, %r14
	cmpl	$PKT, (%rbx)
	jne	5f
3:	movq	32(%rbx), %rdi
	leaq	1(%rdi,%r14), %rcx
	cmpq	24(%rbx), %rcx
	ja	6f
	addq	16(%rbx), %rdi
	addq	%r14, 32(%rbx)
	cmpq	$1, %r14
	jne	4f
	movzbl	(%r13), %eax
	movw	%ax, (%rdi)
	jmp	9f
4:	movb	$0, (%rdi,%r14)
	movq	%r13, %rsi
	movq	%r14, %rdx
	call	memcpy@PLT
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
5:	cmpl	$2, (%rbx)			/* the first time: it is made ours */
	jne	7f
	movq	16(%rbx), %rdi
	call	tlen
	pushq	%rax
	leaq	32(%rax,%r14), %rdx
	call	wroom
	movq	%rdx, %rdi
	pushq	%rdi
	call	gc_raw
	movq	8(%rsp), %rdx
	movq	16(%rbx), %rsi
	movq	%rax, %rdi
	movq	%rax, 16(%rbx)
	call	memcpy@PLT
	popq	%rax
	movq	%rax, 24(%rbx)
	popq	%rax
	movq	%rax, 32(%rbx)
	movq	$PKT, (%rbx)
	movq	$0, 8(%rbx)
	jmp	3b
6:	movq	%rcx, %rdx
	call	wroom
	movq	%rdx, %r12
	movq	32(%rbx), %rsi
	addq	$8, %rsi
	andq	$-8, %rsi
	movq	16(%rbx), %rdi
	call	gc_grow
	movq	%rax, 16(%rbx)
	movq	%r12, 24(%rbx)
	jmp	3b
7:	movq	%rbx, %rdi
	leaq	wn_cat(%rip), %rsi
	movq	%rbx, %rdx
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	call	wkit
	jmp	9b

/* ---- for the loops of opt.S --------------------------------------------------------------------------------------------------------- */

/* the variable at rdi is a text > rax it and rdx how long; rax 0: it is not */
	.globl	nat_textq
nat_textq:
	call	wtext
	movq	%rax, %rdx
	movq	%rdi, %rax
	jnc	1f
	xorl	%eax, %eax
1:	ret
/* the same, and it will get more at its end > rax 1, 0 */
	.globl	nat_textgrow
nat_textgrow:
	movl	$1, %eax
	cmpl	$PKT, (%rdi)
	je	1f
	cmpl	$2, (%rdi)
	jne	2f
	subq	$40, %rsp
	movq	%rsp, %rsi
	leaq	w1tab(%rip), %rax
	movq	$2, (%rsi)
	movq	%rax, 16(%rsi)
	call	nat_append
	addq	$40, %rsp
	movl	$1, %eax
1:	ret
2:	xorl	%eax, %eax
	ret
/* the letter at rcx, that takes more than one byte > rax as str_packed says it. Nothing else changes */
	.globl	nat_utf
nat_utf:
	pushq	%rcx
	pushq	%rdx
	pushq	%rsi
	movq	%rcx, %rsi
	call	rs_utf8
	leaq	(%rcx,%rax,8), %rax
	popq	%rsi
	popq	%rdx
	popq	%rcx
	ret
/* at the end of the text that the variable rdi has (PKT): the rdx bytes at rsi */
	.globl	nat_appl, nat_appc, nat_appi, nat_apps, nat_appt, nat_appz
nat_appz:					/* until its 0 */
	pushq	%rdi
	movq	%rsi, %rdi
	call	tlen
	popq	%rdi
	movq	%rax, %rdx
nat_appl:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
1:	movq	32(%rbx), %rdi
	leaq	8(%rdi,%r13), %rax
	cmpq	24(%rbx), %rax
	ja	2f
	addq	16(%rbx), %rdi
	addq	%r13, 32(%rbx)
	movb	$0, (%rdi,%r13)
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	memcpy@PLT
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
2:	leaq	32(%rax), %rdx
	call	wroom
	pushq	%rdx
	movq	32(%rbx), %rsi
	addq	$8, %rsi
	andq	$-8, %rsi
	movq	16(%rbx), %rdi
	call	gc_grow
	movq	%rax, 16(%rbx)
	popq	%rdx
	movq	%rdx, 24(%rbx)
	jmp	1b
nat_appc:					/* the letter number rsi */
	subq	$24, %rsp
	movl	%esi, %eax
	leaq	8(%rsp), %rsi
	call	wletter
	call	nat_appl
	addq	$24, %rsp
	ret
nat_appi:					/* the number rsi */
	pushq	%rdi
	call	wdigits
	movq	%rdi, %rsi
	movq	%rcx, %rdx
	popq	%rdi
	jmp	nat_appl
nat_apps:					/* from rsi up to rdx of the text that rcx tells: where, and how long */
	movq	8(%rcx), %rax
	xorl	%r8d, %r8d
	testq	%rsi, %rsi
	cmovs	%r8, %rsi
	cmpq	%rax, %rsi
	cmovg	%rax, %rsi
	testq	%rdx, %rdx
	cmovs	%r8, %rdx
	cmpq	%rax, %rdx
	cmovg	%rax, %rdx
	subq	%rsi, %rdx
	jle	1f
	addq	(%rcx), %rsi
	jmp	nat_appl
1:	ret
nat_appt:
	movq	(%rcx), %rsi
	movq	8(%rcx), %rdx
	jmp	nat_appl
/* the letter number eax in UTF-8 at rsi, 8 bytes > rdx how many */
wletter:
	movq	$0, (%rsi)
	cmpl	$0x80, %eax
	jae	1f
	testl	%eax, %eax
	je	4f
	movb	%al, (%rsi)
	movl	$1, %edx
	ret
4:	leaq	r_nochr(%rip), %rdi		/* #1126 */
	xorl	%eax, %eax
	call	al_die
1:	movl	$1, %edx			/* how many come after the first one, that has 0xc0 0xe0 0xf0 */
	movl	$0xc0, %r8d
	cmpl	$0x800, %eax
	jb	2f
	incl	%edx
	movl	$0xe0, %r8d
	cmpl	$0x10000, %eax
	jb	2f
	incl	%edx
	movl	$0xf0, %r8d
	andl	$0x1fffff, %eax
2:	pushq	%rdx
3:	movl	%eax, %ecx
	andl	$0x3f, %ecx
	orl	$0x80, %ecx
	movb	%cl, (%rsi,%rdx)
	shrl	$6, %eax
	decl	%edx
	jne	3b
	orl	%r8d, %eax
	movb	%al, (%rsi)
	popq	%rdx
	incl	%edx
	ret

/* str_chr(n): rdi where, rsi which letter */
	.globl	nat_chr
	.type	nat_chr, @function
nat_chr:
	pushq	%rbx
	subq	$16, %rsp
	movq	%rdi, %rbx
	movl	%esi, %eax
	movq	%rsp, %rsi
	call	wletter
	cmpl	$1, %edx
	ja	1f
	movzbl	(%rsp), %eax
	leaq	w1tab(%rip), %rsi
	leaq	(%rsi,%rax,2), %rsi
	jmp	2f
1:	movl	$8, %edi
	call	aalloc
	movq	(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	%rax, %rsi
2:	movq	%rbx, %rdi
	call	wput
	addq	$16, %rsp
	popq	%rbx
	ret

/* str_int(n): rdi where, rsi the number */
	.globl	nat_strint
	.type	nat_strint, @function
nat_strint:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	call	wdigits
	movq	%rdi, %r12
	movq	%rcx, %rdi
	incq	%rdi
	call	aalloc
	movq	%rax, %rsi
	movq	%rax, %rdi
	leaq	31+w_num(%rip), %rcx		/* its end, that has a 0 */
	subq	%r12, %rcx
1:	movzbl	(%r12), %eax
	movb	%al, (%rdi)
	incq	%r12
	incq	%rdi
	decq	%rcx
	jne	1b
	movb	$0, (%rdi)
	movq	%rbx, %rdi
	call	wput
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* the number rsi in w_num > rdi where it begins, rcx how many letters */
wdigits:
	leaq	31+w_num(%rip), %rdi
	movb	$0, (%rdi)
	movq	%rsi, %rax
	testq	%rax, %rax
	jns	1f
	negq	%rax
1:	movabsq	$0xCCCCCCCCCCCCCCCD, %r8
2:	movq	%rax, %rcx
	mulq	%r8
	shrq	$3, %rdx
	leaq	(%rdx,%rdx,4), %rax
	addq	%rax, %rax
	subq	%rax, %rcx
	addl	$'0', %ecx
	decq	%rdi
	movb	%cl, (%rdi)
	movq	%rdx, %rax
	testq	%rax, %rax
	jne	2b
	testq	%rsi, %rsi
	jns	3f
	decq	%rdi
	movb	$'-', (%rdi)
3:	leaq	31+w_num(%rip), %rcx
	subq	%rdi, %rcx
	ret

/* ---- maps ------------------------------------------------------------------------------------------------------------------------ */

/* The hash of a name goes with two numbers that this process takes from the system when it starts, and that nobody else knows. With numbers that all know,
 * who chooses the names (a JSON that comes from outside) chooses them with one hash, and then each one is compared with all the others: 16,000 of
 * them took 600 ms and not 1. The order of a map is not that of its hashes, so it does not change. What it is not: a proof for cryptography */
	.section .init_array,"aw"
	.align	8
	.quad	w_boot
	.data
	.balign	16
w_seed:	.quad	0x9E3779B97F4A7C15, 0xD6E8FEB86659FD93
	.text
	.type	w_boot, @function
w_boot:	subq	$24, %rsp
	movq	%rsp, %rdi
	movl	$16, %esi
	xorl	%edx, %edx
	call	getrandom@PLT
	cmpq	$16, %rax
	je	1f
	rdtsc					/* the system gives none: better than nothing */
	shlq	$32, %rdx
	orq	%rdx, %rax
	movq	%rax, (%rsp)
	addq	%rsp, %rax
	movq	%rax, 8(%rsp)
1:	movq	(%rsp), %rax
	xorq	%rax, w_seed(%rip)
	movq	8(%rsp), %rax
	xorq	%rax, w_seed+8(%rip)
	addq	$24, %rsp
	ret
	.size	w_boot, .-w_boot

/* rsi a text > r8d its hash. rsi, rdi, r9 to r11 are kept */
	.type	mhash, @function
mhash:
	movl	%esi, %eax
	andl	$4095, %eax
	cmpl	$4080, %eax
	ja	3f
	movdqu	(%rsi), %xmm0
	pxor	%xmm1, %xmm1
	pcmpeqb	%xmm0, %xmm1
	pmovmskb %xmm1, %eax
	testl	%eax, %eax
	je	5f
	bsfl	%eax, %eax
1:	leaq	w_mask+16(%rip), %rcx
	subq	%rax, %rcx
	movdqu	(%rcx), %xmm1
	pand	%xmm1, %xmm0
	movq	%xmm0, %rax
	psrldq	$8, %xmm0
	movq	%xmm0, %rdx
2:	movq	w_seed(%rip), %rcx
	xorq	%rcx, %rax
	movq	w_seed+8(%rip), %rcx
	xorq	%rcx, %rdx
	mulq	%rdx
	xorq	%rdx, %rax
	movq	%rax, %r8
	shrq	$32, %r8
	xorl	%eax, %r8d
	ret
3:	xorl	%ecx, %ecx			/* the page ends here: a byte at a time */
	pushq	$0
	pushq	$0
4:	movzbl	(%rsi,%rcx), %eax
	testl	%eax, %eax
	je	41f
	cmpl	$16, %ecx
	jae	42f
	movb	%al, (%rsp,%rcx)
	incl	%ecx
	jmp	4b
41:	cmpl	$16, %ecx
	jae	42f
	movdqu	(%rsp), %xmm0
	addq	$16, %rsp
	movl	%ecx, %eax
	jmp	1b
42:	addq	$16, %rsp
5:	pushq	%rdi				/* a long one */
	movq	%rsi, %rdi
	call	tlen
	popq	%rdi
	pushq	%r9
	pushq	%r10
	movq	%rax, %r9
	leaq	-16(%rsi,%rax), %r10
	xorl	%r8d, %r8d
	pushq	%rsi
6:	movq	(%rsi), %rax
	xorq	%r8, %rax
	movq	8(%rsi), %rdx
	call	2b
	addq	$16, %rsi
	cmpq	%r10, %rsi
	jb	6b
	movq	(%r10), %rax
	xorq	%r8, %rax
	movq	8(%r10), %rdx
	xorq	%r9, %rdx
	call	2b
	popq	%rsi
	popq	%r10
	popq	%r9
	ret

/* the names rdi, the first rdx of them, and the name rsi > rax which one, or -1; r8d its hash and ZF when they have an index (mhead) */
	.globl	mfind
	.type	mfind, @function
	.globl	mfind
mfind:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movslq	%edx, %r13
	call	mhead
	jne	5f
	cmpq	%rsi, w_key(%rip)		/* the same one as the last time: map_set after map_or, most times */
	jne	11f
	movq	tl_epoch(%rip), %rax
	cmpq	%rax, w_key+8(%rip)
	jne	11f
	movl	w_key+16(%rip), %r8d
	cmpq	%rdi, w_key+24(%rip)
	jne	12f
	movslq	w_key+20(%rip), %rax
	cmpq	%r13, %rax
	jge	12f
	xorl	%ecx, %ecx			/* ZF */
	jmp	9f
11:	call	mhash
	movq	%rsi, w_key(%rip)
	movq	tl_epoch(%rip), %rax
	movq	%rax, w_key+8(%rip)
	movl	%r8d, w_key+16(%rip)
12:	movq	$0, w_key+24(%rip)
	movq	-32(%rbx), %rax
	leaq	(%rbx,%rax,8), %r15
	movq	-16(%rbx), %rdi
	movl	%r8d, %r14d
1:	andq	%rdi, %r14
	movq	(%r15,%r14,8), %rax
	incl	%r14d
	testq	%rax, %rax
	je	8f
	cmpl	%r8d, %eax
	jne	1b
	shrq	$32, %rax
	cmpq	%r13, %rax
	ja	1b				/* of a map that has more */
	leaq	-1(%rax), %r9
	movq	(%rbx,%r9,8), %rcx
	cmpq	%rcx, %r12
	je	4f
	movq	%r12, %rsi
	movl	%ecx, %eax			/* 16 bytes at once, when no page ends there */
	orl	%esi, %eax
	andl	$4095, %eax
	cmpl	$4080, %eax
	ja	2f
	movdqu	(%rcx), %xmm0
	movdqu	(%rsi), %xmm1
	pxor	%xmm2, %xmm2
	pcmpeqb	%xmm0, %xmm2			/* where it ends */
	pcmpeqb	%xmm1, %xmm0			/* where both are the same */
	pmovmskb %xmm2, %edx
	pmovmskb %xmm0, %eax
	xorl	$0xffff, %eax
	leal	-1(%rdx), %esi			/* those before the end, and it */
	xorl	%edx, %esi
	testl	%edx, %edx
	je	21f
	testl	%esi, %eax
	je	4f
	jmp	1b
21:	testl	%eax, %eax
	jne	1b
	movq	%r12, %rsi
	addq	$16, %rsi
	addq	$16, %rcx
2:	movzbl	(%rcx), %eax
	cmpb	(%rsi), %al
	jne	1b
	testb	%al, %al
	je	4f
	movzbl	1(%rcx), %eax
	cmpb	1(%rsi), %al
	jne	1b
	addq	$2, %rcx
	addq	$2, %rsi
	testb	%al, %al
	jne	2b
4:	movq	%r9, %rax
	movl	%eax, w_key+20(%rip)
	movq	%rbx, w_key+24(%rip)
	jmp	9f
5:	xorl	%r14d, %r14d			/* it came from somewhere else */
6:	cmpq	%r13, %r14
	jge	8f
	movq	(%rbx,%r14,8), %rdi
	movq	%r12, %rsi
	cmpq	%rdi, %rsi
	je	7f
	call	qcmp
	testl	%eax, %eax
	je	7f
	incq	%r14
	jmp	6b
7:	movq	%r14, %rax
	jmp	9f
8:	movq	$-1, %rax
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* The object of json_parse with the rows rdi, edx of them, and the name rsi > rax which row, or -1. Of two with one name it is the last. Each row is 48 bytes, its
 * name first; before them, what jr_val leaves there: -8 the names as those of a map have them, with their index, -16 how many times it was asked
 * for something. The names are made the sixth time: to look a few times is less work */
	.globl	jfind
	.type	jfind, @function
jfind:
	movq	-8(%rdi), %rax
	testq	%rax, %rax
	jne	3f
	cmpq	$5, -16(%rdi)
	jae	2f
	incq	-16(%rdi)
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movslq	%edx, %rbx
	movq	%rsi, %r13
	leaq	(%rbx,%rbx,2), %r12
	shlq	$4, %r12
	addq	%rdi, %r12
1:	subq	$48, %r12
	decq	%rbx
	js	11f
	movq	(%r12), %rdi
	movq	%r13, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1b
11:	movq	%rbx, %rax			/* -1: no one */
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
2:	pushq	%rdx
	pushq	%rsi
	pushq	%rdi
	call	jnames
	popq	%rdi
	popq	%rsi
	popq	%rdx
	movq	%rax, -8(%rdi)
3:	movq	%rax, %rdi
	jmp	mfind
/* the names of the rows rdi, edx of them, with their index > rax. The last one goes first into it: that is the one that is found */
	.type	jnames, @function
jnames:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movslq	%edx, %r13
	movl	$8, %r14d
1:	cmpq	%r13, %r14
	jae	2f
	addq	%r14, %r14
	jmp	1b
2:	call	mnew
	leaq	(%r13,%r13,2), %rax
	shlq	$4, %rax
	addq	%rax, %rbx
3:	decq	%r13
	js	4f
	subq	$48, %rbx
	movq	(%rbx), %rsi
	movq	%rsi, (%r15,%r13,8)
	call	mhash
	movq	%r15, %rdi
	movq	%r13, %rax
	call	minsert
	jmp	3b
4:	movq	%r15, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* a place for r14 names (8, 16, 32 ..) of which r13 are there, with an empty index > r15 */
mnew:	leaq	(%r14,%r14,2), %rdi		/* names, and twice as many places in the index */
	leaq	WH+16(,%rdi,8), %rdi
	call	aalloc
	leaq	WH(%rax), %r15
	testl	$4095, %r15d
	jne	3f
	addq	$16, %r15
3:	movq	%r14, -32(%r15)
	movq	%r13, -24(%r15)
	leaq	-1(%r14,%r14), %rax
	movq	%rax, -16(%r15)
	movabsq	$0x6D61705F6C796E21, %rax
	xorq	%r15, %rax
	movq	%rax, -8(%r15)
	ret
/* names at rdi > ZF: they have an index */
mhead:
	testl	$4095, %edi
	je	1f
	movabsq	$0x6D61705F6C796E21, %rax
	xorq	%rdi, %rax
	cmpq	%rax, -8(%rdi)
	ret
1:	testl	%esp, %esp
	ret

/* the name with the hash r8d is number rax: to the index of rdi */
minsert:
	movq	-32(%rdi), %rcx
	leaq	(%rdi,%rcx,8), %rcx
	movq	-16(%rdi), %rdx
	movl	%r8d, %r8d
	incq	%rax
	shlq	$32, %rax
	orq	%r8, %rax
1:	andq	%rdx, %r8
	cmpq	$0, (%rcx,%r8,8)
	je	2f
	incq	%r8
	jmp	1b
2:	movq	%rax, (%rcx,%r8,8)
	ret

/* the names rdi and the values rsi, rdx of them, to a place of their own with room for rcx > rax names, rdx values. r8 is kept */
	.type	mcopy, @function
mcopy:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	%rbp
	pushq	%r8
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movslq	%edx, %r13
	movl	$8, %r14d			/* room: 8, 16, 32 ... */
1:	cmpq	%rcx, %r14
	jae	2f
	addq	%r14, %r14
	jmp	1b
2:	call	mnew
	leaq	(%r14,%r14,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movq	%rax, %rbp
	movq	%rax, %rdi
	movq	%r12, %rsi
	leaq	(%r13,%r13,4), %rcx
	rep movsq
	movq	%r15, %rdi
	movq	%rbx, %rsi
	movq	%r13, %rcx
	rep movsq
	testq	%r13, %r13
	je	9f
	movq	%rbx, %rdi
	call	mhead
	jne	6f
	movq	-32(%rbx), %rax			/* what the old index knows */
	leaq	(%rbx,%rax,8), %rsi
	movq	-16(%rbx), %rbx
4:	movq	(%rsi,%rbx,8), %rax
	movl	%eax, %r8d
	shrq	$32, %rax
	je	5f
	cmpq	%r13, %rax
	ja	5f
	decq	%rax
	movq	%r15, %rdi
	call	minsert
5:	decq	%rbx
	jns	4b
	jmp	9f
6:	xorl	%r12d, %r12d
7:	movq	(%r15,%r12,8), %rsi
	call	mhash
	movq	%r15, %rdi
	movq	%r12, %rax
	call	minsert
	incq	%r12
	cmpq	%r13, %r12
	jb	7b
9:	movq	%r15, %rax
	movq	%rbp, %rdx
	popq	%r8
	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* map_set(m, k, v): rdi where, rsi rdx rcx the values */
	.globl	nat_mapset
	.type	nat_mapset, @function
nat_mapset:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	%rcx, %r14
	cmpl	$12, (%rsi)
	jne	8f
	cmpl	$2, (%rdx)
	jne	8f
	movq	16(%r12), %rdi
	movq	16(%r13), %rsi
	movl	32(%r12), %edx
	call	mfind
	movq	%rax, %r15
	testq	%rax, %rax
	jns	3f
	movq	16(%r12), %rdi
	movslq	32(%r12), %rdx
	call	mhead
	jne	1f
	movq	24(%r12), %rsi
	cmpq	%rdx, -24(%rdi)			/* somebody has more */
	jne	1f
	cmpq	-32(%rdi), %rdx
	jb	2f
1:	movq	24(%r12), %rsi			/* to another place, with more room */
	leaq	1(%rdx,%rdx), %rcx
	call	mcopy
	pushq	%rax
	pushq	%rdx
	movq	16(%r13), %rsi
	call	mhash
	popq	%rsi
	popq	%rdi
2:	movslq	32(%r12), %r15			/* rdi names, rsi values, r8d the hash: one more at the end */
	call	mlast
	jmp	4f
3:	movq	16(%r12), %rdi			/* it had that name: another map with another value there */
	movq	24(%r12), %rsi
	movslq	32(%r12), %rdx
	movq	%rdx, %rcx
	call	mcopy
	movq	%rax, %rdi
	movq	%rdx, %rsi
	leaq	(%r15,%r15,4), %rcx
	leaq	(%rdx,%rcx,8), %rcx
	call	mval
	movslq	32(%r12), %r15
4:	movq	$12, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rdi, 16(%rbx)
	movq	%rsi, 24(%rbx)
	movq	%r15, 32(%rbx)
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
8:	leaq	wn_mset(%rip), %rsi
	movq	%r12, %rdx
	movq	%r13, %rcx
	movq	%r14, %r8
	call	wkit
	jmp	9b
mval:	movq	(%r14), %rax			/* the value r14 to rcx: by eights, as it was written */
	movq	%rax, (%rcx)
	movq	8(%r14), %rax
	movq	%rax, 8(%rcx)
	movups	16(%r14), %xmm1
	movq	32(%r14), %rax
	movups	%xmm1, 16(%rcx)
	movq	%rax, 32(%rcx)
	ret
mlast:						/* names rdi, values rsi, r15 of them, r8d a hash: the name of r13 with the value r14. r15 is one more */
	movq	16(%r13), %rax
	movq	%rax, (%rdi,%r15,8)
	leaq	(%r15,%r15,4), %rcx
	leaq	(%rsi,%rcx,8), %rcx
	call	mval
	movq	%r15, %rax
	call	minsert
	incq	%r15
	movq	%r15, -24(%rdi)
	ret

/* m = map_set(m, k, v): rdi the variable, rsi rdx values that are not it */
	.globl	nat_mapput
	.type	nat_mapput, @function
nat_mapput:
	cmpl	$PKM, (%rdi)
	jne	6f
	cmpl	$2, (%rsi)
	jne	6f
	movq	16(%rsi), %rax			/* the name that was looked for the last time: map_or right before, most times */
	cmpq	%rax, w_key(%rip)
	jne	5f
	movq	tl_epoch(%rip), %rcx
	cmpq	%rcx, w_key+8(%rip)
	jne	5f
	movq	16(%rdi), %r8
	cmpq	%r8, w_key+24(%rip)
	jne	5f
	movslq	w_key+20(%rip), %rax
	cmpq	32(%rdi), %rax
	jge	5f
	leaq	(%rax,%rax,4), %rcx
	shlq	$3, %rcx
	addq	24(%rdi), %rcx
	movq	(%rdx), %rax
	movq	%rax, (%rcx)
	movq	8(%rdx), %rax
	movq	%rax, 8(%rcx)
	movq	16(%rdx), %rax
	movq	%rax, 16(%rcx)
	movq	24(%rdx), %rax
	movq	%rax, 24(%rcx)
	movq	32(%rdx), %rax
	movq	%rax, 32(%rcx)
	ret
5:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r13
	movq	%rdx, %r14
	movq	16(%rbx), %rdi
	movq	16(%r13), %rsi
	movl	32(%rbx), %edx
	call	mfind
	testq	%rax, %rax
	js	1f
	leaq	(%rax,%rax,4), %rcx
	shlq	$3, %rcx
	addq	24(%rbx), %rcx
	call	mval
	jmp	3f
1:	movq	16(%rbx), %rdi
	movq	24(%rbx), %rsi
	movq	32(%rbx), %r15
	cmpq	-32(%rdi), %r15
	jb	2f
	movq	%r15, %rdx
	leaq	1(%r15,%r15), %rcx
	call	mcopy				/* r8 is kept */
	movq	%rax, %rdi
	movq	%rdx, %rsi
	movq	%rdi, 16(%rbx)
	movq	%rsi, 24(%rbx)
2:	call	mlast
	movq	%r15, 32(%rbx)
3:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
6:	pushq	%rbx				/* not ours yet. The copy that a name that it has asks for is */
	movq	%rdi, %rbx
	pushq	16(%rdi)
	pushq	(%rdi)
	movq	%rdx, %rcx
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	call	nat_mapset
	popq	%rcx
	popq	%rax
	cmpl	$12, %ecx
	jne	7f
	cmpq	16(%rbx), %rax
	je	7f				/* the same place: others may know it */
	movl	$PKM, (%rbx)
7:	popq	%rbx
	ret

/* map_or(m, k, other): rdi where, rsi rdx rcx values */
	.globl	nat_mapor
	.type	nat_mapor, @function
nat_mapor:
	movl	(%rsi), %eax
	cmpl	$PKM, %eax
	je	1f
	cmpl	$12, %eax
	jne	8f
1:	cmpl	$2, (%rdx)
	jne	8f
	/* mhash and mfind for a short name, that is not the one of the last time */
	movq	16(%rdx), %r9
	movq	16(%rsi), %r8
	cmpq	%r9, w_key(%rip)
	je	7f
	testl	$4095, %r8d
	je	7f
	movabsq	$0x6D61705F6C796E21, %rax
	xorq	%r8, %rax
	cmpq	%rax, -8(%r8)
	jne	7f
	pushq	%rbx
	movl	%r9d, %ebx			/* the hash of that text, when it is known: where it is, is enough while nothing is freed */
	andl	$4095<<4, %ebx
	leaq	w_seen(%rip), %r11
	addq	%rbx, %r11
	movl	8(%r11), %r10d
	movl	tl_epoch(%rip), %eax
	cmpq	(%r11), %r9
	jne	2f
	cmpl	%eax, 12(%r11)
	jne	2f
3:	movq	%r9, w_key(%rip)
	movq	tl_epoch(%rip), %rax
	movq	%rax, w_key+8(%rip)
	movl	%r10d, w_key+16(%rip)
	movq	$0, w_key+24(%rip)
	movl	%r10d, %ebx
	movq	-32(%r8), %rdx
	leaq	(%r8,%rdx,8), %rdx
31:	andq	-16(%r8), %rbx
	movq	(%rdx,%rbx,8), %rax
	incl	%ebx
	testq	%rax, %rax
	je	5f
	cmpl	%r10d, %eax
	jne	31b
	shrq	$32, %rax
	cmpl	%eax, 32(%rsi)
	jb	31b
	decl	%eax
	movq	(%r8,%rax,8), %r11
	cmpq	%r11, %r9
	jne	32f
4:	movl	%eax, w_key+20(%rip)
	movq	%r8, w_key+24(%rip)
	leaq	(%rax,%rax,4), %rax
	movq	24(%rsi), %rcx
	leaq	(%rcx,%rax,8), %rcx
5:	popq	%rbx
	movq	(%rcx), %rax
	movq	%rax, (%rdi)
	movq	8(%rcx), %rax
	movq	%rax, 8(%rdi)
	movups	16(%rcx), %xmm1
	movups	%xmm1, 16(%rdi)
	movq	32(%rcx), %rax
	movq	%rax, 32(%rdi)
	ret
2:	movl	%r9d, %eax
	andl	$4095, %eax
	cmpl	$4080, %eax
	ja	61f
	movdqu	(%r9), %xmm0
	pxor	%xmm1, %xmm1
	pcmpeqb	%xmm0, %xmm1
	pmovmskb %xmm1, %eax
	testl	%eax, %eax
	je	61f
	bsfl	%eax, %eax
	leaq	w_mask+16(%rip), %rdx
	subq	%rax, %rdx
	movdqu	(%rdx), %xmm1
	pand	%xmm0, %xmm1
	movq	%xmm1, %rax
	psrldq	$8, %xmm1
	movq	%xmm1, %rdx
	movq	w_seed(%rip), %r10
	xorq	%r10, %rax
	movq	w_seed+8(%rip), %r10
	xorq	%r10, %rdx
	mulq	%rdx
	xorq	%rdx, %rax
	movq	%rax, %r10
	shrq	$32, %r10
	xorl	%eax, %r10d
	movq	%r9, (%r11)
	movl	%r10d, 8(%r11)
	movl	tl_epoch(%rip), %eax
	movl	%eax, 12(%r11)
	jmp	3b
32:	movl	%r11d, %ebx			/* the same letters somewhere else? */
	orl	%r9d, %ebx
	andl	$4095, %ebx
	cmpl	$4080, %ebx
	ja	6f
	movdqu	(%r11), %xmm1
	movdqu	(%r9), %xmm0
	pxor	%xmm2, %xmm2
	pcmpeqb	%xmm0, %xmm2
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm2, %ebx			/* where it ends */
	pmovmskb %xmm0, %r11d
	testl	%ebx, %ebx
	je	6f
	notl	%r11d
	leal	-1(%rbx), %r10d
	xorl	%ebx, %r10d
	testl	%r10d, %r11d
	je	4b
6:						/* another name with that hash, a long one, or one where a page ends: all of it again */
	movq	$0, w_key(%rip)
61:	popq	%rbx
	subq	$56, %rsp
	movq	$2, (%rsp)
	movq	$0, 8(%rsp)
	movq	%r9, 16(%rsp)
	movq	$0, 24(%rsp)
	movq	$0, 32(%rsp)
	movq	%rsp, %rdx
	call	7f
	addq	$56, %rsp
	ret
7:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rcx, %r13
	movq	16(%rsi), %rdi
	movl	32(%rsi), %eax
	movq	16(%rdx), %rsi
	movl	%eax, %edx
	call	mfind
	testq	%rax, %rax
	js	2f
	leaq	(%rax,%rax,4), %rax
	shlq	$3, %rax
	addq	24(%r12), %rax
	movq	%rax, %r13
2:	movq	(%r13), %rax
	movq	%rax, (%rbx)
	movq	8(%r13), %rax
	movq	%rax, 8(%rbx)
	movups	16(%r13), %xmm1
	movq	32(%r13), %rax
	movups	%xmm1, 16(%rbx)
	movq	%rax, 32(%rbx)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
8:	movq	%rcx, %r8
	movq	%rdx, %rcx
	movq	%rsi, %rdx
	leaq	n_map_or(%rip), %rsi
	jmp	wkit

/* map_at(m, k): the value at k, and an error when there is none. rdi where, rsi rdx values */
	.globl	nat_mapat
	.type	nat_mapat, @function
nat_mapat:
	movl	(%rsi), %eax
	cmpl	$PKM, %eax
	je	1f
	cmpl	$12, %eax
	jne	8f
1:	cmpl	$2, (%rdx)
	jne	8f
	pushq	%rdi
	pushq	%rdx
	subq	$8, %rsp
	leaq	w_nobody(%rip), %rcx
	call	nat_mapor
	addq	$8, %rsp
	popq	%rdx
	popq	%rdi
	cmpl	$WNOBODY, (%rdi)
	je	2f
	ret
2:	movq	16(%rdx), %rsi
	.globl	no_name
no_name:					/* rsi the name */
	leaq	w_noname(%rip), %rdi
	andq	$-16, %rsp
	xorl	%eax, %eax
	call	die
8:	movq	%rdx, %rcx
	movq	%rsi, %rdx
	xorl	%r8d, %r8d
	leaq	n_map_at(%rip), %rsi
	jmp	wkit
/* the same as a function */
	.globl	h_map_del
h_map_del:
	subq	$88, %rsp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	cmpl	$12, (%rsp)
	leaq	w_m(%rip), %rsi
	jne	sp_wrong
	movl	$1, %edi
	leaq	40(%rsp), %rdx
	call	sp_eval
	cmpl	$2, 40(%rsp)
	leaq	w_s(%rip), %rsi
	jne	sp_wrong
	movq	%r15, %rdi
	movq	%rsp, %rsi
	leaq	40(%rsp), %rdx
	call	nat_mapdel
	addq	$88, %rsp
	ret
/* map_del(m, k): another map without k, and m when it is not there. rdi where, rsi rdx values */
	.globl	nat_mapdel
	.type	nat_mapdel, @function
nat_mapdel:
	cmpl	$12, (%rsi)
	jne	8f
	cmpl	$2, (%rdx)
	jne	8f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	%rbp
	subq	$24, %rsp
	movq	%rdi, (%rsp)
	movq	%rsi, %r12
	movq	16(%rsi), %rdi
	movslq	32(%rsi), %r13			/* how many there are then */
	movq	16(%rdx), %rsi
	movl	%r13d, %edx
	call	mfind
	movq	%rax, %rbp			/* which one goes */
	movq	16(%r12), %rbx
	movq	24(%r12), %r12
	testq	%rax, %rax
	js	7f
	decq	%r13
	cmpq	%r13, %rbp			/* the last one: the same names and values, one less. Who puts another one there makes a copy, as it is not the last of them */
	je	7f
	movl	$8, %r14d
1:	cmpq	%r13, %r14
	jae	2f
	addq	%r14, %r14
	jmp	1b
2:	call	mnew
	leaq	(%r14,%r14,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movq	%rax, 8(%rsp)
	movq	%rax, %rdi			/* the values, those before it and those after it */
	movq	%r12, %rsi
	leaq	(%rbp,%rbp,4), %rcx
	rep movsq
	addq	$40, %rsi
	movq	%r13, %rcx
	subq	%rbp, %rcx
	leaq	(%rcx,%rcx,4), %rcx
	rep movsq
	movq	%r15, %rdi			/* and the names */
	movq	%rbx, %rsi
	movq	%rbp, %rcx
	rep movsq
	addq	$8, %rsi
	movq	%r13, %rcx
	subq	%rbp, %rcx
	rep movsq
	movq	%rbx, %rdi
	call	mhead
	jne	5f
	movq	-32(%rbx), %rax			/* what the old index knows */
	leaq	(%rbx,%rax,8), %rsi
	movq	-16(%rbx), %rbx
3:	movq	(%rsi,%rbx,8), %rax
	movl	%eax, %r8d
	shrq	$32, %rax
	je	4f
	decq	%rax
	cmpq	%rbp, %rax
	je	4f
	cmpq	%r13, %rax			/* of a map that has more */
	ja	4f
	cmpq	%rax, %rbp
	sbbq	$0, %rax			/* those after it are one place nearer */
	movq	%r15, %rdi
	call	minsert
4:	decq	%rbx
	jns	3b
	jmp	6f
5:	xorl	%ebx, %ebx
51:	cmpq	%r13, %rbx
	jae	6f
	movq	(%r15,%rbx,8), %rsi
	call	mhash
	movq	%r15, %rdi
	movq	%rbx, %rax
	call	minsert
	incq	%rbx
	jmp	51b
6:	movq	%r15, %rbx
	movq	8(%rsp), %r12
7:	movq	(%rsp), %rdi
	movq	$12, (%rdi)
	movq	$0, 8(%rdi)
	movq	%rbx, 16(%rdi)
	movq	%r12, 24(%rdi)
	movq	%r13, 32(%rdi)
	addq	$24, %rsp
	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
8:	movq	%rdx, %rcx
	movq	%rsi, %rdx
	xorl	%r8d, %r8d
	leaq	n_map_del(%rip), %rsi
	jmp	wkit
	.set	WNOBODY, 99
	.section .rodata
	.balign	16
w_nobody: .quad	WNOBODY, 0, 0, 0, 0
w_noname: .string "E515: the map has no `%s`: map_or gives another value then, and map_get None"
w_m:	.string	"M"
	.globl	n_map_at, n_map_del
n_map_at: .string "map_at"
n_map_del: .string "map_del"
	.text

/* map_get(m, k): rdi where, rsi rdx values */
	.globl	nat_mapget
	.type	nat_mapget, @function
nat_mapget:
	movl	(%rsi), %eax
	cmpl	$PKM, %eax
	je	1f
	cmpl	$12, %eax
	jne	8f
1:	cmpl	$2, (%rdx)
	jne	8f
	pushq	%rbx
	pushq	%r12
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	16(%rsi), %rdi
	movl	32(%rsi), %eax
	movq	16(%rdx), %rsi
	movl	%eax, %edx
	call	mfind
	movq	%rbx, %rdi
	testq	%rax, %rax
	js	2f
	leaq	(%rax,%rax,4), %rsi
	shlq	$3, %rsi
	addq	24(%r12), %rsi
	call	surf_some
	jmp	3f
2:	call	surf_none
3:	leave
	popq	%r12
	popq	%rbx
	ret
8:	movq	%rdx, %rcx
	movq	%rsi, %rdx
	xorl	%r8d, %r8d
	leaq	wn_mget(%rip), %rsi
	jmp	wkit

	.section	.rodata
wn_slice: .string "str_slice"
wn_cat:	.string	"str_concat"
wn_mset: .string "map_set"
wn_mget: .string "map_get"
	.balign	16
w_mask:	.quad	-1, -1, 0, 0
	.globl	w1tab
w1tab:
	.irp	h, 0, 16, 32, 48, 64, 80, 96, 112, 128, 144, 160, 176, 192, 208, 224, 240
	.byte	\h, 0, \h+1, 0, \h+2, 0, \h+3, 0, \h+4, 0, \h+5, 0, \h+6, 0, \h+7, 0
	.byte	\h+8, 0, \h+9, 0, \h+10, 0, \h+11, 0, \h+12, 0, \h+13, 0, \h+14, 0, \h+15, 0
	.endr
	.bss
	.globl	tl_epoch
	.balign	8
tl_epoch: .skip	8
	.pushsection .bss.zz,"aw",@nobits
	.balign	16
w_seen:	.skip	16*4096				/* texts whose hash is known: where it is, the hash, and tl_epoch then */
	.popsection
w_num:	.skip	32
w_key:	.skip	32				/* the last name looked for: it, when, its hash and its place in the names at 24 */
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
tl_tab:	.skip	24*64
tl_big:	.skip	24*TLB				/* texts of TLBMIN bytes or more: where, length, tl_epoch then; taken in turn */
tl_bigi: .skip	8
	.popsection
