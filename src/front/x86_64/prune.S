/* A command (tools/cmd) uses a few functions of a module and starts many times: the others are taken out of the text before it
 * is read. Line numbers stay. Only for commands: `lyn --check` and all other programs see the whole module.
 *   prune(text, size, path) > new size       cmd_path: the file of the command, 0 in any other program
 * A function stays when its name is anywhere in the command or in a function that stays. That keeps too many rather than too
 * few. The other modules of the command must import nothing: else they could need this one too, and all of it stays. A program of --aot is a command too. When something is not as expected nothing is taken out.
 */
	.set	WORDS, 2048
	.set	FNS, 400
	.section .note.GNU-stack,"",@progbits
	.bss
	.balign	16
	.globl	cmd_path
cmd_path: .skip	8
pr_n:	.skip	8				/* how many words there are */
pr_no:	.skip	8				/* something was not as expected */
pr_set:	.skip	WORDS*8
pr_fn:	.skip	FNS*32				/* start, end, hash of the name, 1 when it stays */
pr_path: .skip	1088
pr_name: .skip	256
pr_was:	.skip	8
	.globl	pr_easy
pr_easy: .skip	8				/* the compact text of the command, when it is easy */
	.globl	cmd_text, pr_ends
cmd_text: .skip	1024			/* what cmd_path points to */
pr_ends:
	.text

/* rdi a name > rax its hash, rdi after it. r8 r9 are lost */
	.type	pr_hash, @function
pr_hash:
	movabsq	$0x100000001b3, %r9
	movl	$0x1505, %eax
1:	movzbl	(%rdi), %r8d
	movl	%r8d, %ecx
	subl	$'0', %ecx
	cmpl	$9, %ecx
	jbe	2f
	cmpl	$'_', %r8d
	je	2f
	movl	%r8d, %ecx
	orl	$32, %ecx
	subl	$'a', %ecx
	cmpl	$25, %ecx
	ja	3f
2:	xorq	%r8, %rax
	imulq	%r9, %rax
	incq	%rdi
	jmp	1b
3:	ret

/* rax a hash > rcx its place in the set: what is there is it, or 0 */
	.type	pr_look, @function
pr_look:
	movabsq	$0x9E3779B97F4A7C15, %rcx
	imulq	%rax, %rcx
	shrq	$53, %rcx
	leaq	pr_set(%rip), %r10
1:	andl	$WORDS-1, %ecx
	cmpq	%rax, (%r10,%rcx,8)
	je	2f
	cmpq	$0, (%r10,%rcx,8)
	je	2f
	incl	%ecx
	jmp	1b
2:	leaq	(%r10,%rcx,8), %rcx
	ret

/* all the names from rdi to rsi go to the set, but not those of comments */
	.type	pr_words, @function
pr_words:
	movl	$1, %r11d			/* at the start of a line */
1:	cmpq	%rsi, %rdi
	jae	9f
	movzbl	(%rdi), %eax
	cmpb	$10, %al
	jne	2f
	movl	$1, %r11d
	incq	%rdi
	jmp	1b
2:	cmpb	$' ', %al
	jne	3f
	incq	%rdi
	jmp	1b
3:	testl	%r11d, %r11d
	je	4f
	xorl	%r11d, %r11d
	cmpw	$0x2f2f, (%rdi)
	jne	4f
31:	incq	%rdi				/* a comment */
	cmpq	%rsi, %rdi
	jae	9f
	cmpb	$10, (%rdi)
	jne	31b
	jmp	1b
4:	movq	%rdi, %rdx
	call	pr_hash
	cmpq	%rdi, %rdx
	jne	5f
	incq	%rdi
	jmp	1b
5:	call	pr_look
	cmpq	$0, (%rcx)
	jne	1b
	movq	%rax, (%rcx)
	incq	pr_n(%rip)
	cmpq	$WORDS*3/4, pr_n(%rip)
	jb	1b
	movq	$1, pr_no(%rip)
9:	ret

/* rdi path > rax its text with a zero after it, rdx its size; rax 0 when it cannot be read */
	.type	pr_read, @function
pr_read:
	pushq	%rbx
	pushq	%r12
	subq	$152, %rsp
	xorl	%esi, %esi
	xorl	%eax, %eax
	call	open@PLT
	movl	%eax, %ebx
	xorl	%r12d, %r12d
	testl	%eax, %eax
	js	9f
	movl	%ebx, %edi
	movq	%rsp, %rsi
	call	fstat@PLT
	movq	48(%rsp), %rdi
	addq	$16, %rdi
	call	malloc@PLT
	movq	%rax, %r12
	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	48(%rsp), %rdx
	call	read@PLT
	movq	%rax, 48(%rsp)
	movl	%ebx, %edi
	call	close@PLT
	movq	48(%rsp), %rdx
	testq	%rdx, %rdx
	jns	1f
	xorl	%r12d, %r12d
	jmp	9f
1:	movb	$0, (%r12,%rdx)
9:	movq	%r12, %rax
	addq	$152, %rsp
	popq	%r12
	popq	%rbx
	ret

/* al a byte > ZF when it can be in a name. Loses ecx */
	.type	pr_letter, @function
pr_letter:
	cmpb	$'_', %al
	je	9f
	leal	-'0'(%rax), %ecx
	cmpb	$9, %cl
	jbe	8f
	movl	%eax, %ecx
	orl	$32, %ecx
	subl	$'a', %ecx
	cmpb	$25, %cl
	ja	9f				/* ZF is 0 */
8:	cmpb	%al, %al
9:	ret

/* the next import from rdi to rsi > rax where its name is, 0 there is none. `i/x` begins a line, or goes after something that ended: a letter, a }, a ; or a ".
 * `k and i/x`, that divides, looks the same: then too much stays, never too little. pr_was is the last letter that is not a space, 10 at the start of a line */
	.type	pr_import, @function
pr_import:
	movl	pr_was(%rip), %edx
	movl	$' ', %r8d			/* the letter before, a space too */
1:	cmpq	%rsi, %rdi
	jae	8f
	movzbl	(%rdi), %eax
	cmpb	$' ', %al
	je	6f
	cmpb	$9, %al
	je	6f
	cmpb	$13, %al
	je	6f
	cmpw	$0x2f2f, (%rdi)			/* a comment, that begins a line */
	jne	3f
	cmpl	$10, %edx
	jne	3f
2:	incq	%rdi
	cmpq	%rsi, %rdi
	jae	8f
	cmpb	$10, (%rdi)
	jne	2b
	jmp	1b
3:	cmpw	$0x2f69, (%rdi)			/* i/ */
	jne	5f
	movl	%r8d, %eax
	call	pr_letter
	je	5f				/* fi/ */
	movzbl	2(%rdi), %eax
	call	pr_letter
	jne	5f				/* no name */
	movl	%edx, %eax
	call	pr_letter
	je	4f
	cmpl	$10, %edx
	je	4f
	cmpl	$'}', %edx
	je	4f
	cmpl	$'"', %edx
	je	4f
	cmpl	$';', %edx
	jne	5f
4:	leaq	2(%rdi), %rax
	ret
5:	movzbl	(%rdi), %edx
6:	movzbl	(%rdi), %r8d
	incq	%rdi
	jmp	1b
8:	xorl	%eax, %eax
	ret

/* 0 name of the module  8 text of the command  16 its end  24 how many functions   rbx text  rbp end  r12 where we are */
	.globl	prune
	.type	prune, @function
prune:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$40, %rsp
	movq	%rdi, %rbx
	leaq	(%rdi,%rsi), %rbp
	cmpq	$0, cmd_path(%rip)
	je	.Lpr_all
	movq	%rdx, %rdi
	movq	%rdx, (%rsp)
	call	mod_ours			/* only modules of ours, where each function begins a line */
	testl	%eax, %eax
	je	.Lpr_all
	movq	cmd_path(%rip), %rdi		/* another module asks for it: what that one uses was not looked at */
	movq	cur_src_path(%rip), %rsi
	call	mod_path
	testl	%eax, %eax
	jne	.Lpr_all
	movq	(%rsp), %rdi
	movl	$'/', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.Lpr_all
	incq	%rax
	movq	%rax, (%rsp)
	movq	$0, pr_n(%rip)
	movq	$0, pr_no(%rip)
	leaq	pr_set(%rip), %rdi
	xorl	%eax, %eax
	movl	$WORDS, %ecx
	rep stosq
	movq	pr_easy(%rip), %rax		/* an easy command: the compact text of it */
	testq	%rax, %rax
	je	1f
	movq	%rax, 8(%rsp)
	movq	%rax, %rdi
	call	strlen@PLT
	movq	%rax, %rdx
	movq	8(%rsp), %rax
	jmp	2f
1:	movq	cmd_path(%rip), %rdi
	call	pr_read
	testq	%rax, %rax
	je	.Lpr_all
	movq	%rax, 8(%rsp)
	movq	%rdx, %r12
	movq	%rax, %rdi
	call	easy_is
	testl	%eax, %eax
	jne	.Lpr_all
	movq	8(%rsp), %rax
	movq	%r12, %rdx
2:	leaq	(%rax,%rdx), %rsi
	movq	%rsi, 16(%rsp)
	movq	%rax, %rdi
	call	pr_words
	/* the other modules that the command imports: they do not need this one when they import nothing */
	movq	8(%rsp), %r12
	movl	$10, pr_was(%rip)
1:	movq	%r12, %rdi
	movq	16(%rsp), %rsi
	call	pr_import
	testq	%rax, %rax
	je	5f
	movq	%rax, %r12
	movq	%rax, %rdi
	call	pr_hash
	movq	%rax, %r13
	movq	%rdi, %r14			/* r12 to r14: its name */
	cmpb	$'/', (%r14)
	je	.Lpr_all			/* a path */
	movq	(%rsp), %rdi
	call	pr_hash
	cmpq	%rax, %r13
	je	4f
	movq	%r14, %rdx
	subq	%r12, %rdx
	cmpq	$255, %rdx
	ja	.Lpr_all
	leaq	pr_name(%rip), %rdi
	movb	$0, (%rdi,%rdx)
	movq	%r12, %rsi
	call	memcpy@PLT
	leaq	pr_name(%rip), %rdi		/* the one that this command gets: one beside it goes before ours */
	leaq	pr_path(%rip), %rsi
	call	mod_find
	testq	%rax, %rax
	je	.Lpr_all
	movq	%rax, %rdi
	call	fclose@PLT
	leaq	pr_path(%rip), %rdi
	call	pr_read
	testq	%rax, %rax
	je	.Lpr_all
	movq	%rax, %r13
	leaq	(%rax,%rdx), %r15
	movq	%rax, %rdi
	call	easy_is
	testl	%eax, %eax
	jne	.Lpr_all
	movl	$10, pr_was(%rip)
	movq	%r13, %rdi
	movq	%r15, %rsi
	call	pr_import
	testq	%rax, %rax
	jne	.Lpr_all			/* it imports others: they may need this one too */
	movq	%r13, %rdi
	call	free@PLT
4:	movq	%r14, %r12
	movl	$'a', pr_was(%rip)
	jmp	1b
5:	/* the functions of the module: from f/ or .f/ at the start of a line to the next line that starts something */
	leaq	pr_fn(%rip), %r13
	xorl	%r14d, %r14d			/* r14 = how many */
	xorl	%r15d, %r15d			/* r15 = one is open */
	movq	%rbx, %r12
6:	cmpq	%rbp, %r12
	jae	8f
	movzbl	(%r12), %eax
	cmpb	$10, %al
	je	75f
	cmpb	$' ', %al
	je	75f
	cmpb	$'}', %al
	je	75f
	testl	%r15d, %r15d
	je	61f
	movq	%r12, -24(%r13)			/* the open one ends here */
	xorl	%r15d, %r15d
61:	movq	%r12, %rdi
	cmpb	$'.', (%rdi)
	jne	62f
	incq	%rdi
62:	cmpw	$0x2f66, (%rdi)			/* f/ */
	jne	75f
	addq	$2, %rdi
	call	pr_hash
	cmpq	$FNS, %r14
	jae	.Lpr_all
	movq	%r12, (%r13)
	movq	%rbp, 8(%r13)
	movq	%rax, 16(%r13)
	movq	$0, 24(%r13)
	addq	$32, %r13
	incq	%r14
	movl	$1, %r15d
75:	movq	%r12, %rdi
	movl	$10, %esi
	movq	%rbp, %rdx
	subq	%r12, %rdx
	call	memchr@PLT
	testq	%rax, %rax
	je	8f
	leaq	1(%rax), %r12
	jmp	6b
8:	/* which ones stay: until there are no new ones */
	movq	%r14, 24(%rsp)
9:	leaq	pr_fn(%rip), %r13
	movq	24(%rsp), %r14
	xorl	%r15d, %r15d
10:	testq	%r14, %r14
	je	12f
	cmpq	$0, 24(%r13)
	jne	11f
	movq	16(%r13), %rax
	call	pr_look
	cmpq	$0, (%rcx)
	je	11f
	movq	$1, 24(%r13)
	movl	$1, %r15d
	movq	(%r13), %rdi
	movq	8(%r13), %rsi
	call	pr_words
11:	addq	$32, %r13
	decq	%r14
	jmp	10b
12:	testl	%r15d, %r15d
	jne	9b
	cmpq	$0, pr_no(%rip)
	jne	.Lpr_all
	/* the others become as many ends of lines as they had */
	leaq	pr_fn(%rip), %r13
	movq	24(%rsp), %r14
	movq	%rbx, %r12			/* r12 = from, r15 = to */
	movq	%rbx, %r15
13:	testq	%r14, %r14
	je	17f
	cmpq	$0, 24(%r13)
	jne	16f
	movq	(%r13), %rdx			/* all before it */
	subq	%r12, %rdx
	movq	%r15, %rdi
	movq	%r12, %rsi
	addq	%rdx, %r15
	call	memmove@PLT
	movq	(%r13), %rax
	movq	8(%r13), %r12
14:	cmpq	%r12, %rax
	jae	16f
	cmpb	$10, (%rax)
	jne	15f
	movb	$10, (%r15)
	incq	%r15
15:	incq	%rax
	jmp	14b
16:	addq	$32, %r13
	decq	%r14
	jmp	13b
17:	movq	%rbp, %rdx
	subq	%r12, %rdx
	movq	%r15, %rdi
	movq	%r12, %rsi
	addq	%rdx, %r15
	call	memmove@PLT
	movb	$0, (%r15)
	movq	%r15, %rax
	subq	%rbx, %rax
	jmp	.Lpr_ret
.Lpr_all:
	movq	%rbp, %rax
	subq	%rbx, %rax
.Lpr_ret:
	addq	$40, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.section .rodata
