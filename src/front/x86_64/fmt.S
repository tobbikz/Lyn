/* fmt.S — `lyn --fmt [--compact] FILE`: the same program, written one way (#804 #805).
 *
 * It works on the text and not on the tree: the tree has no comments, no imports, no types as they were written, no parentheses. Only what is between
 * the pieces of the text changes, and that is nothing for who reads it (lex_all): comments and texts go as they are, byte by byte, and lines end where they
 * did. That it is so is not supposed: both texts are read, the old one and the new one, and nothing is written unless all of their pieces are the same.
 *
 * As always: two spaces for each line that has something open, no spaces where a sign already separates, lines are the same ones, so an error says the
 * same line. --compact: no space that is not needed, no empty lines, and one space for a line that has something open.
 */
	.section .note.GNU-stack,"",@progbits
	.bss
	.balign	8
fm_out:	.skip	8				/* what is written, how much, and its room */
fm_n:	.skip	8
fm_cap:	.skip	8
fm_st:	.skip	8				/* for each ( [ { that is open, its line */
fm_sn:	.skip	8
fm_scap: .skip	8
fm_t1:	.skip	8				/* the pieces of the old text */
fm_ws:	.skip	8				/* where the spaces before this piece begin */
fm_wd:	.skip	8				/* the last piece that is no comment: where it is, and how long */
fm_wn:	.skip	8
fm_compact: .skip 4
fm_line: .skip	4
fm_k:	.skip	4				/* the piece before: 0 none in this line  1 a name or a number  2 a text  3 a sign  4 a comment */
fm_op:	.skip	4				/* and its letters, when it is a sign */
fm_so:	.skip	4				/* the same of the last one that is no comment, also of lines before */
fm_cr:	.skip	4				/* the last line ended in \r\n */
	.globl	fm_only
fm_only: .skip	4				/* for load_pipeline: read, and no more */
fm_disk: .skip	4				/* a folder writes each file, and does not print it */
fm_path: .skip	8
	.text

/* the byte al goes to what is written. Only rax rcx are lost */
	.type	fm_put, @function
fm_put:
	movq	fm_n(%rip), %rcx
	cmpq	fm_cap(%rip), %rcx
	jb	1f
	pushq	%rax
	pushq	%rdx
	pushq	%rsi
	pushq	%rdi
	pushq	%r8
	pushq	%r9
	pushq	%r10
	pushq	%r11
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	movq	fm_cap(%rip), %rsi
	leaq	4096(%rsi,%rsi), %rsi
	movq	%rsi, fm_cap(%rip)
	movq	fm_out(%rip), %rdi
	call	fe_realloc
	movq	%rax, fm_out(%rip)
	movq	%rbp, %rsp
	popq	%rbp
	popq	%r11
	popq	%r10
	popq	%r9
	popq	%r8
	popq	%rdi
	popq	%rsi
	popq	%rdx
	popq	%rax
	movq	fm_n(%rip), %rcx
1:	addq	fm_out(%rip), %rcx
	movb	%al, (%rcx)
	incq	fm_n(%rip)
	ret

/* the line ends: r12 is at the \n, and r15 is where its spaces began */
fm_eol:	movl	$0, fm_cr(%rip)
	cmpq	%r15, %r12
	jbe	1f
	cmpb	$13, -1(%rbx,%r12)
	jne	1f
	movl	$1, fm_cr(%rip)
	movb	$13, %al
	call	fm_put
1:	movb	$10, %al
	jmp	fm_put

/* over the spaces from r12 on */
fm_skip:
	cmpq	%r13, %r12
	jae	2f
	movzbl	(%rbx,%r12), %eax
	cmpb	$' ', %al
	je	1f
	cmpb	$9, %al
	je	1f
	cmpb	$13, %al
	jne	2f
1:	incq	%r12
	jmp	fm_skip
2:	ret

/* CF: is al a letter of a name or of a number? */
fm_word:
	cmpb	$'_', %al
	je	8f
	movb	%al, %cl
	subb	$'0', %cl
	cmpb	$10, %cl
	jb	9f
	movb	%al, %cl
	orb	$32, %cl
	subb	$'a', %cl
	cmpb	$26, %cl
	ret
8:	stc
9:	ret

/* the piece at r12 > rbp where it ends, edx what it is (fm_k), edi its letters when it is a sign */
fm_piece:
	movq	%r12, %rbp
	xorl	%edi, %edi
	movzbl	(%rbx,%r12), %eax
	call	fm_word
	jnc	3f
	movb	%al, %ch			/* a name, or a number, that may have a point */
1:	incq	%rbp
	cmpq	%r13, %rbp
	jae	2f
	movzbl	(%rbx,%rbp), %eax
	call	fm_word
	jc	1b
	cmpb	$'.', %al
	jne	2f
	movb	%ch, %cl
	subb	$'0', %cl
	cmpb	$10, %cl
	jae	2f
	movb	1(%rbx,%rbp), %cl		/* (a zero is after the text) */
	subb	$'0', %cl
	cmpb	$10, %cl
	jae	2f
	movb	$'a', %ch			/* one point only */
	jmp	1b
2:	movl	$1, %edx
	ret
3:	cmpb	$'"', %al
	jne	5f
4:	incq	%rbp				/* a text, that may have lines in it */
	cmpq	%r13, %rbp
	jae	42f
	movzbl	(%rbx,%rbp), %eax
	cmpb	$'"', %al
	je	41f
	cmpb	$92, %al
	jne	4b
	incq	%rbp
	jmp	4b
41:	incq	%rbp
42:	cmpq	%r13, %rbp
	jbe	43f
	movq	%r13, %rbp
43:	movl	$2, %edx
	ret
5:	movl	%eax, %edi
	movzbl	1(%rbx,%r12), %ecx		/* a sign, of one letter or two */
	cmpl	$'/', %eax
	jne	7f
	cmpl	$'/', %ecx
	jne	7f
6:	incq	%rbp
	cmpq	%r13, %rbp
	jae	61f
	cmpb	$10, (%rbx,%rbp)
	jne	6b
61:	movl	$4, %edx
	ret
7:	call	fm_pair
	jne	71f
	shll	$8, %ecx
	orl	%ecx, %edi
	incq	%rbp
71:	incq	%rbp
	movl	$3, %edx
	ret
/* ZF: is the letter al with cl after it one sign? */
fm_pair:
	cmpb	$'=', %cl
	jne	1f
	cmpb	$':', %al
	je	9f
	cmpb	$'=', %al
	je	9f
	cmpb	$'!', %al
	je	9f
	cmpb	$'<', %al
	je	9f
	cmpb	$'>', %al
	ret
1:	cmpb	$'>', %cl
	jne	2f
	cmpb	$'-', %al
	ret
2:	cmpb	%al, %cl
	jne	9f
	cmpb	$'&', %al
	je	9f
	cmpb	$'|', %al
9:	ret

/* CF: is edi a sign that has no space at that side? edx 1 after it, 0 before it */
fm_tight:
	leaq	fm_after(%rip), %rsi
	testl	%edx, %edx
	jne	1f
	leaq	fm_before(%rip), %rsi
fm_among:
1:	movzwl	(%rsi), %eax
	addq	$2, %rsi
	testl	%eax, %eax
	je	2f
	cmpl	%eax, %edi
	jne	1b
	stc
	ret
2:	clc
	ret
	.section .rodata
	.balign	2
fm_after: .ascii "(\0[\0{\0,\0:\0~\0^\0?\0@\0%\0#\0!\0.\0"
fm_calc: .ascii	"=\0+\0-\0*\0/\0<\0>\0|\0:===!=<=>=->&&||\0\0"
fm_before: .ascii ")\0]\0}\0,\0:\0~\0{\0=\0+\0-\0*\0/\0<\0>\0|\0:===!=<=>=->&&||\0\0"
	.text

/* ZF: is the last piece that was no comment `and`, `or` or `not`? */
fm_andor:
	movq	fm_wd(%rip), %rsi
	movl	fm_wn(%rip), %ecx
fm_andor1:					/* the ecx letters at rsi */
	cmpl	$2, %ecx
	jne	1f
	cmpw	$0x726f, (%rsi)
	ret
1:	cmpl	$3, %ecx
	jne	2f
	movl	(%rsi), %eax
	andl	$0xffffff, %eax
	cmpl	$0x646e61, %eax
	je	2f
	cmpl	$0x746f6e, %eax
2:	ret

/* where the line at r12 begins: two spaces for each line before it where something is still open, and for one that goes on */
fm_indent:
	pushq	%r12
	xorl	%edx, %edx			/* those that this line closes at once */
1:	cmpq	%r13, %r12
	jae	3f
	movzbl	(%rbx,%r12), %eax
	cmpb	$'}', %al
	je	2f
	cmpb	$')', %al
	je	2f
	cmpb	$']', %al
	jne	3f
2:	incl	%edx
	incq	%r12
	call	fm_skip
	jmp	1b
3:	popq	%r12
	movq	fm_sn(%rip), %rcx
	movslq	%edx, %rax
	subq	%rax, %rcx
	xorl	%edi, %edi
	xorl	%r8d, %r8d			/* the line of the one before */
	xorl	%esi, %esi
	movq	fm_st(%rip), %r9
4:	cmpq	%rcx, %rsi
	jge	5f
	movl	(%r9,%rsi,4), %eax
	incq	%rsi
	cmpl	%eax, %r8d
	je	4b
	movl	%eax, %r8d
	incl	%edi
	jmp	4b
5:	testl	%edx, %edx
	jne	8f
	pushq	%rdi				/* does it go on from the line before? By how that one ended, when it opened nothing */
	movl	fm_line(%rip), %eax
	decl	%eax
	cmpl	%eax, %r8d
	je	7f
	movzbl	(%rbx,%r12), %eax
	cmpb	$'/', %al
	jne	51f
	cmpb	$'/', 1(%rbx,%r12)		/* a comment does not */
	je	7f
51:	movl	fm_so(%rip), %edi
	testl	%edi, %edi
	je	55f
	leaq	fm_calc(%rip), %rsi
	call	fm_among
	jc	6f
	jmp	56f
55:	call	fm_andor
	je	6f
56:	movzbl	(%rbx,%r12), %eax		/* or by how it begins */
	cmpb	$'+', %al
	je	6f
	cmpb	$'*', %al
	je	6f
	cmpb	$'.', %al
	jne	57f
	cmpq	$0, fm_sn(%rip)
	jne	6f
57:	movq	%r12, %rcx
58:	movzbl	(%rbx,%rcx), %eax
	subb	$'a', %al
	cmpb	$26, %al
	jae	59f
	incq	%rcx
	jmp	58b
59:	subq	%r12, %rcx
	leaq	(%rbx,%r12), %rsi
	cmpl	$3, %ecx
	jne	591f
	cmpb	$'n', (%rsi)			/* `not` begins something too */
	je	7f
591:	call	fm_andor1
	jne	7f
6:	popq	%rdi
	incl	%edi
	jmp	8f
7:	popq	%rdi
8:	testl	%edi, %edi
	je	9f
	cmpl	$0, fm_compact(%rip)		/* one is enough to see that it does not begin something: prune.S looks at that */
	je	81f
	movl	$1, %edi
	jmp	82f
81:	movb	$' ', %al
	call	fm_put
82:	movb	$' ', %al
	call	fm_put
	decl	%edi
	jmp	8b
9:	ret

/* the piece at r12, up to rbp, edx what it is and edi its sign: the spaces before it, that begin at fm_ws */
fm_space:
	cmpq	fm_ws(%rip), %r12
	je	9f
	pushq	%rdx
	pushq	%rdi
	movq	fm_ws(%rip), %rcx
	movzbl	-1(%rbx,%rcx), %eax		/* what would be one thing without a space: two names, two signs, 1 .5 */
	movb	(%rbx,%r12), %cl
	cmpb	$'/', %al
	jne	11f
	cmpb	%al, %cl
	je	7f
11:	cmpb	$'-', %al			/* 5 - -2 says more than 5--2 */
	jne	111f
	cmpb	%al, %cl
	je	7f
111:	call	fm_pair
	je	7f
	cmpb	$'.', %cl
	jne	12f
	subb	$'0', %al
	cmpb	$10, %al
	jb	7f
	jmp	2f
12:	cmpb	$'.', %al
	jne	13f
	subb	$'0', %cl
	cmpb	$10, %cl
	jb	7f
	jmp	2f
13:	call	fm_word
	jnc	2f
	movzbl	(%rbx,%r12), %eax
	call	fm_word
	jc	7f
2:	cmpl	$4, 8(%rsp)
	jne	3f
	cmpl	$0, fm_compact(%rip)
	jne	7f
	movq	fm_ws(%rip), %rsi		/* a comment stays as far as it was: they are often one under the other */
21:	movb	(%rbx,%rsi), %al
	call	fm_put
	incq	%rsi
	cmpq	%r12, %rsi
	jb	21b
	jmp	8f
3:	cmpl	$0, fm_compact(%rip)
	jne	8f
	cmpl	$3, fm_k(%rip)
	jne	4f
	movl	fm_op(%rip), %edi
	movl	$1, %edx
	call	fm_tight
	jc	8f
4:	cmpl	$3, 8(%rsp)
	jne	7f
	movl	(%rsp), %edi
	xorl	%edx, %edx
	call	fm_tight
	jc	8f
7:	movb	$' ', %al
	call	fm_put
8:	popq	%rdi
	popq	%rdx
9:	ret

/* the text rdi of rsi bytes, that ends in a zero > fm_out fm_n */
	.type	fm_text, @function
fm_text:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r13
	xorl	%r12d, %r12d
	xorl	%eax, %eax
	movq	%rax, fm_out(%rip)
	movq	%rax, fm_n(%rip)
	movq	%rax, fm_cap(%rip)
	movq	%rax, fm_sn(%rip)
	movq	%rax, fm_wd(%rip)
	movq	%rax, fm_wn(%rip)
	movl	%eax, fm_so(%rip)
	movl	%eax, fm_cr(%rip)
	movl	$1, fm_line(%rip)
	cmpw	$0x2123, (%rbx)			/* #!, the line that makes it a program */
	jne	.Lfm_line
1:	movb	(%rbx,%r12), %al
	call	fm_put
	incq	%r12
	cmpq	%r13, %r12
	jae	.Lfm_end
	cmpb	$10, (%rbx,%r12)
	jne	1b
	movq	%r12, %r15
	call	fm_eol
	jmp	.Lfm_nl
.Lfm_line:
	movq	%r12, %r15
	call	fm_skip
	cmpq	%r13, %r12
	jae	.Lfm_end
	cmpb	$10, (%rbx,%r12)
	jne	2f
	cmpl	$0, fm_compact(%rip)		/* an empty one */
	jne	.Lfm_nl
	call	fm_eol
.Lfm_nl:
	incq	%r12
	incl	fm_line(%rip)
	jmp	.Lfm_line
2:	call	fm_indent
	movl	$0, fm_k(%rip)
	movq	%r12, fm_ws(%rip)
.Lfm_piece:
	call	fm_piece
	movl	%edx, %r14d
	pushq	%rdi
	pushq	%rdi
	call	fm_space
	popq	%rdi
	popq	%rdi
	movl	%r14d, fm_k(%rip)
	movl	%edi, fm_op(%rip)
	cmpl	$4, %r14d
	je	5f
	movl	%edi, fm_so(%rip)
	leaq	(%rbx,%r12), %rax
	movq	%rax, fm_wd(%rip)
	movq	%rbp, %rax
	subq	%r12, %rax
	movq	%rax, fm_wn(%rip)
	cmpl	$'(', %edi			/* what opens and what closes */
	je	41f
	cmpl	$'[', %edi
	je	41f
	cmpl	$'{', %edi
	je	41f
	cmpl	$')', %edi
	je	42f
	cmpl	$']', %edi
	je	42f
	cmpl	$'}', %edi
	jne	5f
42:	cmpq	$0, fm_sn(%rip)
	je	5f
	decq	fm_sn(%rip)
	jmp	5f
41:	movq	fm_sn(%rip), %rax
	cmpq	fm_scap(%rip), %rax
	jb	43f
	movq	fm_scap(%rip), %rsi
	leaq	256(%rsi,%rsi), %rsi
	movq	%rsi, fm_scap(%rip)
	shlq	$2, %rsi
	movq	fm_st(%rip), %rdi
	call	fe_realloc
	movq	%rax, fm_st(%rip)
	movq	fm_sn(%rip), %rax
43:	movq	fm_st(%rip), %rcx
	movl	fm_line(%rip), %edx
	movl	%edx, (%rcx,%rax,4)
	incq	fm_sn(%rip)
5:	movb	(%rbx,%r12), %al		/* it, as it is */
	cmpb	$10, %al
	jne	51f
	incl	fm_line(%rip)
51:	call	fm_put
	incq	%r12
	cmpq	%rbp, %r12
	jb	5b
	movq	%r12, %r15
	movq	%r12, fm_ws(%rip)
	call	fm_skip
	cmpq	%r13, %r12
	jae	.Lfm_end
	cmpb	$10, (%rbx,%r12)
	jne	.Lfm_piece
	call	fm_eol
	jmp	.Lfm_nl
.Lfm_end:					/* one end of line, and no empty lines after it */
	movq	fm_n(%rip), %rcx
	movq	fm_out(%rip), %rdx
	xorl	%esi, %esi
6:	testq	%rcx, %rcx
	je	9f
	movb	-1(%rdx,%rcx), %al
	cmpb	$10, %al
	je	61f
	cmpb	$13, %al
	jne	7f
	testl	%esi, %esi			/* (a \r that ends no line is of a comment) */
	je	7f
61:	decq	%rcx
	incl	%esi
	jmp	6b
7:	movq	%rcx, fm_n(%rip)
	cmpl	$0, fm_cr(%rip)
	je	8f
	movb	$13, %al
	call	fm_put
8:	movb	$10, %al
	call	fm_put
9:	xorl	%eax, %eax			/* a zero after it, that is not of it */
	call	fm_put
	decq	fm_n(%rip)
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	fm_text, .-fm_text

/* the pieces of the text rdi, of rsi bytes: toks and tok_n */
fm_lex:	subq	$8, %rsp
	movq	%rdi, src(%rip)
	movq	%rsi, src_n(%rip)
	xorl	%eax, %eax
	movq	%rax, src_i(%rip)
	movq	%rax, toks(%rip)
	movl	%eax, tok_cap(%rip)
	movl	%eax, tok_n(%rip)
	cmpw	$0x2123, (%rdi)
	jne	1f
	movw	$0x2f2f, (%rdi)
	call	lex_all
	movq	src(%rip), %rdi
	movw	$0x2123, (%rdi)
	jmp	2f
1:	call	lex_all
2:	addq	$8, %rsp
	ret

/* rdi the path, esi 1 --compact */
	.globl	fmt_file
	.type	fmt_file, @function
fmt_file:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movl	%esi, fm_compact(%rip)
	movq	%rdi, %rbx
	movq	%rdi, fm_path(%rip)
	call	read_file
	movq	%rax, %r12
	movq	%rax, %rdi
	call	strlen@PLT
	movq	%rax, %r13
	movq	%rbx, %rdi			/* who cannot be read says so here, and nothing was written */
	movl	$1, fm_only(%rip)
	call	load_pipeline
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	fm_text
	movq	%r12, %rdi
	movq	%r13, %rsi
	call	fm_lex
	movq	toks(%rip), %rbx
	movl	tok_n(%rip), %r14d
	movq	fm_out(%rip), %rdi
	movq	fm_n(%rip), %rsi
	call	fm_lex
	movq	toks(%rip), %rbp		/* are they the same? What each one is, its letters, its number, and whether it is in the line of the one before */
	cmpl	tok_n(%rip), %r14d
	jne	.Lfm_not
	xorl	%r15d, %r15d
	movl	$-1, %r12d			/* those lines */
	movl	$-1, %r13d
1:	decl	%r14d
	jl	5f
	movl	(%rbx,%r15), %eax
	cmpl	(%rbp,%r15), %eax
	jne	.Lfm_not
	movq	16(%rbx,%r15), %rax
	cmpq	16(%rbp,%r15), %rax
	jne	.Lfm_not
	movq	8(%rbx,%r15), %rdi
	movq	8(%rbp,%r15), %rsi
	testq	%rdi, %rdi
	je	2f
	testq	%rsi, %rsi
	je	.Lfm_not
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lfm_not
	jmp	3f
2:	testq	%rsi, %rsi
	jne	.Lfm_not
3:	testl	%r14d, %r14d			/* (the last one is the end: empty lines before it are no more) */
	je	5f
	movl	24(%rbx,%r15), %eax
	movl	24(%rbp,%r15), %ecx
	xorl	%edx, %edx
	cmpl	%eax, %r12d
	sete	%dl
	xorl	%esi, %esi
	cmpl	%ecx, %r13d
	sete	%sil
	cmpl	%edx, %esi
	jne	.Lfm_not
	movl	%eax, %r12d
	movl	%ecx, %r13d
	cmpl	$0, fm_compact(%rip)
	jne	4f
	cmpl	%eax, %ecx
	jne	.Lfm_not
4:	addq	$32, %r15
	jmp	1b
5:	cmpl	$0, fm_disk(%rip)
	jne	6f
	movq	fm_out(%rip), %rdi
	movl	$1, %esi
	movq	fm_n(%rip), %rdx
	movq	stdout(%rip), %rcx
	call	fwrite@PLT
	movq	stdout(%rip), %rdi
	call	fflush@PLT
	jmp	7f
6:	movq	fm_path(%rip), %rdi
	leaq	.Lfm_w(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	8f
	movq	%rax, %rbx
	movq	fm_out(%rip), %rdi
	movl	$1, %esi
	movq	fm_n(%rip), %rdx
	movq	%rbx, %rcx
	call	fwrite@PLT
	movq	%rbx, %rdi
	call	fclose@PLT
7:
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
.Lfm_not:
	cmpl	$0, fm_disk(%rip)
	jne	9f
	leaq	.Lfm_bad(%rip), %rdi
	movl	%r12d, %esi
	xorl	%eax, %eax
	call	die
9:	leaq	.Lfm_badf(%rip), %rdi
	movq	fm_path(%rip), %rsi
	movl	%r12d, %edx
	xorl	%eax, %eax
	call	die
8:	leaq	.Lfm_nowrite(%rip), %rdi
	movq	fm_path(%rip), %rsi
	xorl	%eax, %eax
	call	die
	.size	fmt_file, .-fmt_file

/* rdi the path, esi 1 --compact. A file prints. A folder writes each .lyn in it (#1052). */
	.globl	fmt_path
	.type	fmt_path, @function
fmt_path:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$160, %rsp
	movq	%rdi, %rbx
	movl	%esi, %ebp
	movl	$0, fm_disk(%rip)
	movq	%rbx, %rdi
	movq	%rsp, %rsi
	call	stat@PLT
	testl	%eax, %eax
	jne	1f
	movl	24(%rsp), %eax
	andl	$0170000, %eax
	cmpl	$0040000, %eax
	jne	1f
	movl	$1, fm_disk(%rip)
	movq	%rbx, %rdi
	call	opendir@PLT
	testq	%rax, %rax
	je	1f
	movq	%rax, %r12
2:	movq	%r12, %rdi
	call	readdir@PLT
	testq	%rax, %rax
	je	3f
	leaq	19(%rax), %r13
	cmpb	$'.', (%r13)
	je	2b
	movq	%r13, %rdi
	call	strlen@PLT
	cmpq	$4, %rax
	jbe	2b
	leaq	(%r13,%rax), %r14
	cmpb	$'.', -4(%r14)
	jne	2b
	cmpb	$'l', -3(%r14)
	jne	2b
	cmpb	$'y', -2(%r14)
	jne	2b
	cmpb	$'n', -1(%r14)
	jne	2b
	/* folder/name */
	movq	%rbx, %rdi
	call	strlen@PLT
	movq	%rax, %r14
	movq	%r13, %rdi
	call	strlen@PLT
	leaq	2(%r14,%rax), %rdi
	call	malloc@PLT
	movq	%rax, 144(%rsp)
	movq	%rax, %rdi
	movq	%rbx, %rsi
	call	strcpy@PLT
	movq	144(%rsp), %rdi
	addq	%r14, %rdi
	movb	$'/', (%rdi)
	incq	%rdi
	movq	%r13, %rsi
	call	strcpy@PLT
	movq	144(%rsp), %rdi
	movl	%ebp, %esi
	call	fmt_file
	movq	144(%rsp), %rdi
	call	free@PLT
	jmp	2b
3:	movq	%r12, %rdi
	call	closedir@PLT
	movl	$0, fm_disk(%rip)
	jmp	4f
1:	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	fmt_file
4:	addq	$160, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	fmt_path, .-fmt_path
	.section .rodata
.Lfm_bad: .string "--fmt: near line %d the program would not be the same: nothing was written. It is a fault of ours"
.Lfm_badf: .string "--fmt: %s near line %d the program would not be the same: nothing was written"
.Lfm_nowrite: .string "--fmt: cannot write %s"
.Lfm_w: .string "w"
