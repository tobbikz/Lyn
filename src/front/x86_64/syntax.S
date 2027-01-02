/* What is said of a text that Lyn cannot read (#580): the line and the column, what is there, what had to be there, and how Lyn writes it when that is known.
 *
 * Who reads the text says `die` with a format whose first letter is a byte 1, and after it which kind of mistake it is; die comes here. Nothing of this runs for
 * a text that is right, but for syn_text: one note for each file, to find the column afterwards. The pieces have a line and no column: it is looked for in
 * the text again, and when what is found there is not the piece (inside of a text of two lines) nothing is said of the column.
 *
 *   \1d a word or a sign that Lyn does not have   \1s f x in the place of f/x   \1k edx had to be there   \1n a name   \1v a value   \1p what an arm looks for
 *   \1a the > of an arm   \1f the f/ after a dot   \1t what is outside of a function   \1c \1r \1x \1R \1C of fe_surface.S   \1b a letter   \1u a text without end
 * The kinds of a piece are those of lex_all (words.S has the list).
 */
	.section .note.GNU-stack,"",@progbits
	.set	SAY, 1200
	.bss
	.balign	8
syn_last: .skip	8				/* the last file that was cut in pieces: 0 the one before  8 its pieces  16 its text  24 the pieces as they were written, when
						 * values.S made others, and 32 how many */
	.globl	syn_last
syn_kept: .skip	24				/* while something is said of them: the pieces, how many and which one */
syn_out: .skip	SAY
syn_n:	.skip	4
syn_t:	.skip	4				/* which piece it is */
	.text

/* a file was cut in pieces */
	.globl	syn_text
	.type	syn_text, @function
syn_text:
	subq	$8, %rsp
	movl	$40, %edi
	call	aalloc
	movq	$0, 24(%rax)
	movq	syn_last(%rip), %rcx
	movq	%rcx, (%rax)
	movq	toks(%rip), %rcx
	movq	%rcx, 8(%rax)
	movq	src(%rip), %rcx
	movq	%rcx, 16(%rax)
	movq	%rax, syn_last(%rip)
	addq	$8, %rsp
	ret

/* it was said: the pieces that are read again. Only rax is lost */
	.globl	syn_back
syn_back:
	movq	syn_kept(%rip), %rax
	testq	%rax, %rax
	je	1f
	movq	%rax, toks(%rip)
	movl	syn_kept+8(%rip), %eax
	movl	%eax, tok_n(%rip)
	movl	syn_kept+16(%rip), %eax
	movl	%eax, tp(%rip)
	movq	$0, syn_kept(%rip)
1:	ret

/* rdi a format, rsi what goes in it, rdx too: after what is said already */
sy_say:
	pushq	%rbx
	movq	%rdx, %r8
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	movslq	syn_n(%rip), %rbx
	leaq	syn_out(%rip), %rdi
	addq	%rbx, %rdi
	movl	$SAY, %esi
	subl	%ebx, %esi
	xorl	%eax, %eax
	call	al_snprintf
	addl	%eax, %ebx
	cmpl	$SAY-1, %ebx
	jb	1f
	movl	$SAY-1, %ebx
1:	movl	%ebx, syn_n(%rip)
	popq	%rbx
	ret

/* eax which piece > rax it, or the end of the file when there is none */
sy_tok:
	testl	%eax, %eax
	js	1f
	cmpl	tok_n(%rip), %eax
	jge	1f
	cltq
	shlq	$5, %rax
	addq	toks(%rip), %rax
	ret
1:	leaq	sy_none(%rip), %rax
	ret

/* the piece rax, as somebody reads it */
sy_piece:
	pushq	%rbx
	movq	%rax, %rbx
	movl	(%rbx), %eax
	leaq	sy_end(%rip), %rdi
	testl	%eax, %eax
	je	2f
	leaq	sy_str(%rip), %rdi
	cmpl	$3, %eax
	je	2f
	leaq	sy_flo(%rip), %rdi
	cmpl	$38, %eax
	je	2f
	leaq	sy_num(%rip), %rdi
	movq	16(%rbx), %rsi
	cmpl	$2, %eax
	je	2f
	leaq	sy_word(%rip), %rdi
	movq	8(%rbx), %rsi
	cmpl	$1, %eax
	je	2f
	call	sy_sign
	movq	%rax, %rsi
	leaq	sy_word(%rip), %rdi
2:	popq	%rbx
	jmp	sy_say
/* eax a kind > rax how that sign is written. The others are lost, but for rbx */
sy_sign:
	leaq	sy_signs(%rip), %rdx
1:	movzbl	(%rdx), %ecx
	leaq	1(%rdx), %rdx
	testl	%ecx, %ecx
	je	3f
	cmpl	%eax, %ecx
	je	3f
2:	incq	%rdx
	cmpb	$0, -1(%rdx)
	jne	2b
	jmp	1b
3:	movq	%rdx, %rax
	ret

/* the line edi of the text rsi > rax where it begins, 0 when there are not so many */
sy_line:
	movq	%rsi, %rax
1:	decl	%edi
	jle	9f
2:	movzbl	(%rax), %ecx
	incq	%rax
	testl	%ecx, %ecx
	je	8f
	cmpl	$10, %ecx
	jne	2b
	jmp	1b
8:	xorl	%eax, %eax
9:	ret
/* the letters from rdi to rsi > eax the column of rsi */
sy_letters:
	movl	$1, %eax
1:	cmpq	%rsi, %rdi
	jae	9f
	movzbl	(%rdi), %ecx
	incq	%rdi
	andl	$0xc0, %ecx
	cmpl	$0x80, %ecx			/* the rest of a letter of more than one byte */
	je	1b
	incl	%eax
	jmp	1b
9:	ret
/* is dl of a name? CF no */
sy_name:
	movzbl	%dl, %eax
	cmpl	$'_', %eax
	je	1f
	leal	-'0'(%rax), %ecx
	cmpl	$10, %ecx
	jb	1f
	orl	$32, %eax
	subl	$'a', %eax
	cmpl	$26, %eax
	jb	1f
	stc
	ret
1:	clc
	ret

/* the column of the piece syn_t > eax, 0 it is not known */
sy_column:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	syn_last(%rip), %rax
1:	testq	%rax, %rax
	je	.Lsc_no
	movq	8(%rax), %rcx
	cmpq	toks(%rip), %rcx
	je	2f
	movq	24(%rax), %rcx
	cmpq	toks(%rip), %rcx
	je	2f
	movq	(%rax), %rax
	jmp	1b
2:	movq	16(%rax), %rsi
	movl	syn_t(%rip), %eax
	movl	%eax, %r12d
	call	sy_tok
	movq	%rax, %rbx
	cmpl	$0, (%rbx)
	je	.Lsc_no
	xorl	%r13d, %r13d			/* how many are before it on its line */
3:	decl	%r12d
	js	4f
	movl	%r12d, %eax
	call	sy_tok
	movl	24(%rax), %ecx
	cmpl	24(%rbx), %ecx
	jne	4f
	incl	%r13d
	jmp	3b
4:	movl	24(%rbx), %edi
	call	sy_line
	testq	%rax, %rax
	je	.Lsc_no
	movq	%rax, %rbp
	movq	%rax, %r14
.Lsc_go:					/* rbp to the next piece */
	movzbl	(%rbp), %eax
	testl	%eax, %eax
	je	.Lsc_no
	cmpl	$10, %eax
	je	.Lsc_no
	cmpl	$' ', %eax
	ja	5f
	incq	%rbp
	jmp	.Lsc_go
5:	decl	%r13d
	js	.Lsc_here
	movb	%al, %dl
	cmpl	$'"', %eax
	jne	7f
6:	incq	%rbp
	movzbl	(%rbp), %eax
	testl	%eax, %eax
	je	.Lsc_no
	cmpl	$'"', %eax
	je	65f
	cmpl	$'\\', %eax
	jne	6b
	incq	%rbp
	cmpb	$0, (%rbp)
	jne	6b
	jmp	.Lsc_no
65:	incq	%rbp
	jmp	.Lsc_go
7:	call	sy_name
	jc	9f
	movl	%edx, %r8d
	subl	$'0', %r8d
	movzbl	%r8b, %r8d
8:	incq	%rbp
	movb	(%rbp), %dl
	call	sy_name
	jnc	8b
	cmpb	$'.', %dl			/* 1.5 */
	jne	.Lsc_go
	cmpl	$9, %r8d
	ja	.Lsc_go
	movzbl	1(%rbp), %eax
	subl	$'0', %eax
	cmpl	$9, %eax
	ja	.Lsc_go
	jmp	8b
9:	leaq	sy_twos(%rip), %rcx		/* a sign of two letters */
	movzwl	(%rbp), %eax
	incq	%rbp
10:	cmpw	$0, (%rcx)
	je	.Lsc_go
	cmpw	%ax, (%rcx)
	leaq	2(%rcx), %rcx
	jne	10b
	incq	%rbp
	jmp	.Lsc_go
.Lsc_here:					/* is it this one? */
	movl	(%rbx), %eax
	movb	(%rbp), %dl
	cmpl	$1, %eax
	je	12f
	cmpl	$39, %eax
	je	13f
	cmpl	$3, %eax
	je	14f
	cmpl	$2, %eax
	je	13f
	cmpl	$38, %eax
	je	13f
	call	sy_sign
	movb	(%rbp), %cl
	cmpb	(%rax), %cl
	jne	.Lsc_no
	jmp	13f
12:	movq	8(%rbx), %rcx
	cmpb	(%rcx), %dl
	jne	.Lsc_no
	jmp	13f
14:	cmpb	$'"', %dl
	jne	.Lsc_no
13:	movq	%r14, %rdi
	movq	%rbp, %rsi
	call	sy_letters
	jmp	.Lsc_ret
.Lsc_no:
	xorl	%eax, %eax
.Lsc_ret:
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* what is open before the piece syn_t, and is shut by the kind edi (5 7 9)? > eax its line, 0 there is none */
sy_open:
	pushq	%rbx
	pushq	%rbp
	leal	-1(%rdi), %ebp			/* ( 4 ) 5  { 6 } 7  [ 8 ] 9 */
	pushq	%r12
	movl	syn_t(%rip), %ebx
	xorl	%r12d, %r12d
1:	decl	%ebx
	js	8f
	movl	%ebx, %eax
	call	sy_tok
	movl	(%rax), %ecx
	leal	-4(%rcx), %edx
	cmpl	$5, %edx
	ja	1b
	testl	$1, %ecx
	je	2f
	incl	%r12d
	jmp	1b
2:	decl	%r12d
	jns	1b
	cmpl	%ebp, %ecx
	jne	8f
	movl	24(%rax), %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* die came here: rdi the format, esi the line, rdx what it says (the kind that had to be there; \1u: where the text begins). Does not come back */
	.globl	syn_die
	.type	syn_die, @function
syn_die:
	andq	$-16, %rsp
	subq	$16, %rsp
	movq	syn_last(%rip), %rax		/* the pieces that were written, and not what values.S made of them */
1:	testq	%rax, %rax
	je	2f
	movq	toks(%rip), %rcx
	cmpq	8(%rax), %rcx
	movq	(%rax), %r8
	cmovne	%r8, %rax
	jne	1b
	movq	24(%rax), %r8
	testq	%r8, %r8
	je	2f
	movq	%rcx, syn_kept(%rip)
	movslq	tp(%rip), %r9
	movq	%r9, syn_kept+16(%rip)
	shlq	$5, %r9
	movl	28(%rcx,%r9), %ecx
	movl	%ecx, tp(%rip)
	movq	%r8, toks(%rip)
	movl	32(%rax), %ecx
	movl	tok_n(%rip), %r8d
	movq	%r8, syn_kept+8(%rip)
	movl	%ecx, tok_n(%rip)
2:	movzbl	1(%rdi), %r13d
	movl	%esi, %r12d
	movq	%rdx, %r14
	xorl	%r15d, %r15d			/* the column */
	movl	$0, syn_n(%rip)
	cmpl	$'b', %r13d
	je	.Lsd_letter
	cmpl	$'u', %r13d
	je	.Lsd_letter
	/* which piece is it? The one where the reader is, or one beside: on that line, and not what had to be there */
	leaq	sy_near(%rip), %rbx
	movl	tp(%rip), %ebp
1:	movsbl	(%rbx), %eax
	cmpl	$9, %eax
	je	2f
	incq	%rbx
	addl	tp(%rip), %eax
	movl	%eax, %ebp
	call	sy_tok
	cmpl	%r12d, 24(%rax)
	jne	1b
	cmpl	$'n', %r13d
	jne	11f
	cmpl	$1, (%rax)
	je	1b
11:	cmpl	$'k', %r13d
	jne	3f
	cmpl	(%rax), %r14d
	je	1b
	jmp	3f
2:	movl	tp(%rip), %ebp
3:	movl	%ebp, syn_t(%rip)
	call	sy_column
	movl	%eax, %r15d
	movl	%ebp, %eax
	call	sy_tok
	movq	%rax, %rbx			/* rbx it, rbp the one before */
	leal	-1(%rbp), %eax
	call	sy_tok
	movq	%rax, %rbp
	cmpl	$'d', %r13d
	je	.Lsd_word
	cmpl	$'s', %r13d
	je	.Lsd_slash
	cmpl	$'t', %r13d
	je	.Lsd_top
	/* what had to be there */
	cmpl	$'k', %r13d
	jne	4f
	movl	%r14d, %eax
	call	sy_sign
	movq	%rax, %rsi
	leaq	sy_need(%rip), %rdi
	call	sy_say
	movl	%r14d, %edi
	cmpl	$5, %edi
	je	31f
	cmpl	$7, %edi
	je	31f
	cmpl	$9, %edi
	jne	8f
31:	call	sy_open
	testl	%eax, %eax
	je	8f
	movl	%eax, (%rsp)
	leal	-1(%r14), %eax
	call	sy_sign
	movq	%rax, %rsi
	movslq	(%rsp), %rdx
	leaq	sy_shuts(%rip), %rdi
	call	sy_say
	jmp	8f
4:	cmpl	$'n', %r13d
	jne	5f
	leaq	sy_type(%rip), %rdi		/* x: and a(..)> want a type */
	cmpl	$11, (%rbp)
	je	7f
	cmpl	$20, (%rbp)
	je	7f
	leaq	sy_aname(%rip), %rdi
	jmp	7f
5:	leaq	sy_wants(%rip), %rcx
6:	movzbl	(%rcx), %eax
	leaq	1(%rcx), %rdi
	testl	%eax, %eax
	je	7f
	cmpl	%r13d, %eax
	je	61f
62:	incq	%rcx
	cmpb	$0, (%rcx)
	jne	62b
	incq	%rcx
	jmp	6b
61:	cmpl	$'x', %r13d			/* a.  or  f(1 */
	jne	7f
	cmpl	$13, (%rbp)
	je	7f
	leaq	sy_arg(%rip), %rdi
7:	call	sy_say
8:	leaq	sy_is(%rip), %rdi
	call	sy_say
	movq	%rbx, %rax
	call	sy_piece

	/* and how it is written. eax what is there  ecx what is before it  edx the first one of its line */
	movl	syn_t(%rip), %eax
1:	movl	%eax, 8(%rsp)
	decl	%eax
	js	2f
	movl	%eax, 12(%rsp)
	call	sy_tok
	movl	24(%rax), %ecx
	cmpl	24(%rbx), %ecx
	movl	12(%rsp), %eax
	je	1b
2:	movl	8(%rsp), %eax
	call	sy_tok
	movq	%rax, %r8
	movl	(%r8), %edx
	movl	(%rbx), %eax
	movl	(%rbp), %ecx
	cmpl	$'k', %r13d
	jne	.Lsd_value
	leaq	hy_eq(%rip), %rdi
	cmpl	$27, %eax
	je	.Lsd_hint
	cmpl	$6, %r14d
	jne	3f
	leaq	hy_loop(%rip), %rdi
	cmpl	$14, %edx
	jne	21f
	cmpl	$11, %eax
	je	.Lsd_hint
21:	leaq	hy_gives(%rip), %rdi
	cmpl	$5, %ecx
	jne	.Lsd_all
	cmpl	$1, %edx			/* f/name(..), .f/name(..) */
	je	22f
	cmpl	$13, %edx
	jne	.Lsd_all
	addq	$32, %r8
22:	movq	8(%r8), %rcx
	testq	%rcx, %rcx
	je	.Lsd_all
	cmpw	$'f', (%rcx)
	je	.Lsd_hint
	jmp	.Lsd_all
3:	leaq	hy_each(%rip), %rdi
	cmpl	$19, %r14d
	je	.Lsd_hint
	leaq	hy_comma(%rip), %rdi
	cmpl	$9, %r14d
	je	31f
	cmpl	$5, %r14d
	jne	.Lsd_all
31:	cmpl	$1, %eax
	jb	.Lsd_all
	cmpl	$3, %eax
	jbe	.Lsd_hint
	cmpl	$38, %eax
	je	.Lsd_hint
	jmp	.Lsd_all
.Lsd_value:
	cmpl	$'v', %r13d
	jne	.Lsd_all
	leaq	hy_plus(%rip), %rdi
	leal	-30(%rcx), %esi			/* x+=1 x-=1 x*=1 x++ */
	cmpl	$3, %esi
	ja	1f
	cmpl	$27, %eax
	je	.Lsd_hint
	cmpl	$30, %eax
	je	.Lsd_hint
1:						/* the second + may be the one before what is here */
	cmpl	$30, %ecx
	jne	2f
	movl	syn_t(%rip), %eax
	subl	$2, %eax
	call	sy_tok
	cmpl	$30, (%rax)
	leaq	hy_plus(%rip), %rdi
	je	.Lsd_hint
2:	cmpl	$6, (%rbx)
	jne	.Lsd_all
	movl	8(%rsp), %eax			/* f/name(..)>I{ in another function */
	call	sy_tok
	cmpl	$1, (%rax)
	jne	21f
	movq	8(%rax), %rcx
	cmpw	$'f', (%rcx)
	jne	21f
	leaq	hy_fn(%rip), %rdi
	cmpl	$33, 32(%rax)
	je	.Lsd_hint
21:						/* a ? after a value is of that value: k=2 ?k>0{ */
	movl	syn_t(%rip), %ebp
3:	decl	%ebp
	jle	4f
	movl	%ebp, %eax
	call	sy_tok
	movl	24(%rax), %ecx
	cmpl	24(%rbx), %ecx
	jne	4f
	cmpl	$16, (%rax)
	jne	3b
	leal	-1(%rbp), %eax
	call	sy_tok
	movl	24(%rax), %ecx
	cmpl	24(%rbx), %ecx
	jne	.Lsd_all
	leaq	hy_try(%rip), %rdi
	jmp	.Lsd_hint
4:	movl	syn_t(%rip), %eax
	decl	%eax
	call	sy_tok
	leaq	hy_rec(%rip), %rdi
	cmpl	$1, (%rax)
	jne	.Lsd_all
.Lsd_hint:
	call	sy_say
.Lsd_all:
	leaq	sy_where(%rip), %rdi
	movl	%r12d, %esi
	movl	%r15d, %edx
	leaq	syn_out(%rip), %rcx
	testl	%r15d, %r15d
	jne	1f
	leaq	sy_where0(%rip), %rdi
	movq	%rcx, %rdx
1:	xorl	%eax, %eax
	call	die

/* a word that Lyn keeps, or a sign that it does not have */
.Lsd_word:
	leaq	hy_arrow(%rip), %rdi
	cmpl	$29, (%rbx)
	je	.Lsd_hint
	leaq	hy_arm(%rip), %rdi
	cmpl	$27, (%rbx)
	je	.Lsd_hint
	leaq	hy_not(%rip), %rdi
	cmpl	$34, (%rbx)
	je	.Lsd_hint
	leaq	sy_kept(%rip), %rdi
	movq	8(%rbx), %rsi
	call	sy_say
	leaq	sy_words(%rip), %rbp		/* and what is written in its place */
1:	cmpb	$0, (%rbp)
	je	.Lsd_all
	movq	%rbp, %rdi
	movq	8(%rbx), %rsi
	call	qcmp
	movl	%eax, (%rsp)
	movq	%rbp, %rdi
	call	strlen@PLT
	leaq	1(%rbp,%rax), %rbp
	cmpl	$0, (%rsp)
	jne	2f
	movq	%rbp, %rdi
	jmp	.Lsd_hint
2:	movq	%rbp, %rdi
	call	strlen@PLT
	leaq	1(%rbp,%rax), %rbp
	jmp	1b
.Lsd_slash:
	movq	8(%rbx), %rcx
	movzbl	(%rcx), %eax
	leaq	hy_m(%rip), %rdx
	cmpl	$'m', %eax
	je	1f
	leaq	hy_i(%rip), %rdx
	cmpl	$'i', %eax
	je	1f
	leaq	hy_r(%rip), %rdx
	cmpl	$'r', %eax
	je	1f
	leaq	hy_e(%rip), %rdx
	cmpl	$'e', %eax
	je	1f
	leaq	hy_f(%rip), %rdx
1:	leaq	sy_slash(%rip), %rdi
	movq	%rcx, %rsi
	jmp	.Lsd_hint
.Lsd_top:
	leaq	sy_there(%rip), %rdi
	call	sy_say
	movq	%rbx, %rax
	call	sy_piece
	leaq	hy_top(%rip), %rdi
	cmpl	$7, (%rbx)
	jne	.Lsd_hint
	leaq	hy_shut(%rip), %rdi
	jmp	.Lsd_hint

/* a letter that Lyn does not read, or a " without another one: src_i is after the first */
.Lsd_letter:
	movq	src_i(%rip), %rbx
	decq	%rbx
	addq	src(%rip), %rbx
	cmpl	$'u', %r13d			/* who reads a text is at its end, and says where it began */
	cmoveq	%r14, %rbx
	movq	%rbx, %rdi
1:	cmpq	src(%rip), %rdi
	je	2f
	cmpb	$10, -1(%rdi)
	je	2f
	decq	%rdi
	jmp	1b
2:	movq	%rbx, %rsi
	call	sy_letters
	movl	%eax, %r15d
	leaq	sy_open1(%rip), %rdi
	cmpl	$'u', %r13d
	je	.Lsd_hint
	movzbl	(%rbx), %eax
	cmpl	$' ', %eax
	jae	3f
	leaq	sy_byte(%rip), %rdi		/* one that cannot be seen */
	movl	%eax, %esi
	jmp	.Lsd_hint
3:	movl	(%rbx), %ecx			/* it, with all of its bytes */
	movl	$0x000000ff, %edx
	cmpl	$0xc0, %eax
	jb	4f
	movl	$0x0000ffff, %edx
	cmpl	$0xe0, %eax
	jb	4f
	movl	$0x00ffffff, %edx
	cmpl	$0xf0, %eax
	jb	4f
	movl	$0xffffffff, %edx
4:	andl	%edx, %ecx
	movl	%ecx, (%rsp)
	movl	$0, 4(%rsp)
	leaq	sy_bad(%rip), %rdi
	movq	%rsp, %rsi
	call	sy_say
	movzbl	(%rbx), %eax
	leaq	hy_quote(%rip), %rdi
	cmpl	$'\'', %eax
	je	.Lsd_hint
	leaq	hy_and(%rip), %rdi
	cmpl	$'&', %eax
	je	.Lsd_hint
	leaq	hy_names(%rip), %rdi
	cmpl	$128, %eax
	jae	.Lsd_hint
	jmp	.Lsd_all

	.section .rodata
sy_near: .byte	0, -1, 1, -2, 2, 9
	.balign	8
sy_none: .quad	0, 0, 0, 0
sy_twos: .ascii	":===!=<=>=->&&||\0\0"
sy_signs:
	.byte	4
	.string	"("
	.byte	5
	.string	")"
	.byte	6
	.string	"{"
	.byte	7
	.string	"}"
	.byte	8
	.string	"["
	.byte	9
	.string	"]"
	.byte	10
	.string	","
	.byte	11
	.string	":"
	.byte	12
	.string	";"
	.byte	13
	.string	"."
	.byte	14
	.string	"@"
	.byte	15
	.string	"#"
	.byte	16
	.string	"?"
	.byte	17
	.string	"^"
	.byte	18
	.string	"%"
	.byte	19
	.string	"~"
	.byte	20
	.string	">"
	.byte	21
	.string	"<"
	.byte	23
	.string	"=="
	.byte	24
	.string	"!="
	.byte	25
	.string	"<="
	.byte	26
	.string	">="
	.byte	27
	.string	"="
	.byte	28
	.string	":="
	.byte	29
	.string	"->"
	.byte	30
	.string	"+"
	.byte	31
	.string	"-"
	.byte	32
	.string	"*"
	.byte	33
	.string	"/"
	.byte	34
	.string	"!"
	.byte	35
	.string	"&&"
	.byte	36
	.string	"||"
	.byte	37
	.string	"|"
	.byte	39
	.string	"not"
	.byte	0
	.string	"?"
sy_where: .string "line %d, column %d: %s"
sy_where0: .string "line %d: %s"
sy_end:	.string	"the end of the file"
sy_str:	.string	"a text"
sy_flo:	.string	"a number"
sy_num:	.string	"`%lld`"
sy_word: .string "`%s`"
sy_need: .string "`%s` has to be here"
sy_shuts: .string ", for the `%s` of line %lld"
sy_is:	.string	", and there is "
sy_type: .string "a type has to be here (I, F, B, S, U, L[..], M[..,..], a record)"
sy_aname: .string "a name has to be here"
sy_arg:	.string	"`,` or `)` has to be here"
sy_wants:					/* for the kinds that say one thing */
	.string	"va value has to be here"
	.string	"pwhat an arm looks for has to be here (a number, a text, Some(x), P{x:a}, _)"
	.string	"aa `>` has to be here, between what an arm looks for and what it gives"
	.string	"ff/ has to be here: a dot at the start of a line goes before f/name(..), for a function that other files may call"
	.string	"ca name or `|` has to be here: a closure is |a b|{..} or |a|a+1"
	.string	"ra value or `}` has to be here: a record is P{x:1 y:2}"
	.string	"xa name has to be here: a dot goes before a field or a function"
	.string	"Ra name, `,` or `}` has to be here: a record is taken apart with P{x:a y:b}"
	.string	"Ca name, `,` or `)` has to be here: a variant is taken apart with Some(x)"
	.byte	0
	.string	"something else has to be here"
sy_there: .string "there is "
sy_kept: .string "`%s` is a reserved word: it cannot be a name"
sy_slash: .string "a `/` has to be right after this `%s`: %s"
sy_open1: .string "the text that begins here has no \" at its end"
sy_bad:	.string	"`%s` is no letter of Lyn"
sy_byte: .string "there is a byte %d, that is no letter of Lyn"
hy_top:	.string	", and outside of a function a file only has m/name, i/name, r/Name{..}, e/Name{..}, v/name:I=0, f/name(..) and .f/name(..)"
hy_shut: .string ", and there is no `{` open before it"
hy_eq:	.string	" (`=` gives a value to a name; what compares is `==`)"
hy_loop: .string " (`@` goes on while something is true, @i<n{..}; over a list or a range it is %%x~xs{..})"
hy_gives: .string " (what a function gives goes after a `>`: f/name(a:I)>S{..})"
hy_each: .string " (over a list or a range it is %%x~xs{..})"
hy_comma: .string " (between two of them goes a `,`)"
hy_plus: .string " (there is no `+=` nor `++`: it is x=x+1)"
hy_try:	.string	" (the `?` before it is taken as part of the value that it follows (x? is of an Option): begin the condition on a line of its own)"
hy_rec:	.string	" (P{..} is a record, and each field has its value: P{x:1 y:2})"
hy_fn:	.string	" (this looks like a function: a `}` is missing before it)"
hy_arrow: .string "`->` is no sign of Lyn (what a function gives goes after a `>`: f/name(a:I)>S{..})"
hy_arm:	.string	"`=>` is no sign of Lyn (an arm of a match has a `>`: #x{0>{..} _>{..}})"
hy_not:	.string	"`!` alone is no sign of Lyn (it is `not a`, and `a!=b`)"
hy_quote: .string " (a text goes between two \")"
hy_and:	.string	" (both things at once is `and`, or `&&`)"
hy_names: .string " (names have a-z, A-Z, 0-9 and _; the other letters go in texts and comments)"
hy_m:	.string	"m/name, the name of the file"
hy_i:	.string	"i/name, a file that this one uses"
hy_r:	.string	"r/Name{x:I y:S}, a record"
hy_e:	.string	"e/Name{One Two(I)}, a type with variants"
hy_f:	.string	"f/name(a:I)>S{..}, a function"
sy_words:					/* .Lcg_words of fe.S, and what Lyn writes */
	.string	"fn", " (a function is f/name(a:I)>S{..})"
	.string	"module", " (the name of a file is m/name)"
	.string	"import", " (another file is asked for with i/name)"
	.string	"record", " (a record is r/Name{x:I y:S})"
	.string	"enum", " (it is e/Name{One Two(I)})"
	.string	"let", " (a variable is x:=1, and after that x=2)"
	.string	"if", " (a condition is ?a==b{..}:{..})"
	.string	"else", " (it is the `:` of ?a==b{..}:{..})"
	.string	"while", " (it is @i<n{..})"
	.string	"match", " (it is #x{0>{..} _>{..}})"
	.string	"for", " (it is %%x~xs{..}, over a list or a range)"
	.string	"return", " (it is ^x)"
	.string	"Unit", " (the type is U)"
	.string	"Int", " (the type is I)"
	.string	"Str", " (the type is S)"
	.string	"Bool", " (the type is B)"
	.string	"Float", " (the type is F)"
	.string	"List", " (the type is L, or L[I])"
	.byte	0
