/* Words that mean something only where they stand: and, or, not, break, continue. Anywhere else they are names as any other.
 *   a==1 and b==2   is && ,  or  is || : between two values, on one line
 *   not a==b        is (a==b) made false: it takes the whole comparison
 *   break  continue   alone, as a statement: the nearest loop is left, or goes on with the next turn. Statements of kind 8 and 9
 * A piece of the text (toks) has 32 bytes: 0 kind  8 name  16 number  24 line. Kinds: 1 name 2 Int 3 Str 4 ( 5 ) 6 { 7 } 8 [ 9 ] 11 : 13 .
 * 14 @ 15 # 16 ? 17 ^ 18 % 33 / 35 && 36 || 38 Float, and 39 `not`, that is ours
 */
	.section .note.GNU-stack,"",@progbits
	.text

/* does the piece rdi begin a value (r8 1), or end one (r8 2)? > eax */
wo_is:	movl	(%rdi), %ecx
	xorl	%eax, %eax
	cmpl	$38, %ecx
	ja	9f
	movabsq	$1<<1|1<<2|1<<3|1<<4|1<<8|1<<38, %rdx
	cmpl	$1, %r8d
	je	1f
	movabsq	$1<<1|1<<2|1<<3|1<<5|1<<9|1<<38, %rdx
1:	btq	%rcx, %rdx
	setc	%al
9:	ret

/* does the } rdi end a record, P{x:1}, that is a value, and not a block? > eax 1. Its { has a name and a : after it */
wo_record:
	movq	toks(%rip), %rdx
	xorl	%ecx, %ecx			/* how many are open */
1:	cmpl	$7, (%rdi)
	jne	2f
	incl	%ecx
2:	cmpl	$6, (%rdi)
	jne	3f
	decl	%ecx
	je	4f
3:	subq	$32, %rdi
	cmpq	%rdx, %rdi
	jae	1b
	xorl	%eax, %eax
	ret
4:	xorl	%eax, %eax
	cmpl	$1, 32(%rdi)
	jne	5f
	cmpl	$11, 64(%rdi)
	sete	%al
5:	ret

/* after the text was cut in pieces */
	.globl	words_all
	.type	words_all, @function
words_all:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	toks(%rip), %rbx
	movslq	tok_n(%rip), %r12
	xorl	%r13d, %r13d			/* the one before */
1:	cmpq	$1, %r12
	jle	9f
	cmpl	$1, (%rbx)
	jne	8f
	movq	8(%rbx), %rax
	movl	(%rax), %eax
	cmpl	$'r'|'u'<<8|'n'<<16|'_'<<24, %eax
	je	5f
	cmpl	$'t'|'r'<<8|'y'<<16|'_'<<24, %eax
	je	5f
51:	testq	%r13, %r13
	je	8f
	movl	24(%rbx), %eax			/* what follows is on this line */
	cmpl	%eax, 32+24(%rbx)
	jne	8f
	movq	8(%rbx), %rax
	movl	(%rax), %eax
	movl	$39, %esi
	cmpl	$'n'|'o'<<8|'t'<<16, %eax
	je	3f
	movl	$35, %esi
	cmpl	$'a'|'n'<<8|'d'<<16, %eax
	je	2f
	movl	$36, %esi
	andl	$0xffffff, %eax
	cmpl	$'o'|'r'<<8, %eax
	jne	8f
2:	movl	24(%r13), %eax
	cmpl	24(%rbx), %eax
	jne	8f
	movq	%r13, %rdi
	cmpl	$7, (%r13)
	je	21f
	movl	$2, %r8d
	call	wo_is
	jmp	22f
21:	call	wo_record
22:	testl	%eax, %eax
	je	8f
	jmp	4f
3:	movl	(%r13), %eax			/* x.not and f/not are names */
	cmpl	$13, %eax
	je	8f
	cmpl	$33, %eax
	je	8f
4:	leaq	32(%rbx), %rdi
	movl	$1, %r8d
	call	wo_is
	testl	%eax, %eax
	je	8f
	movl	%esi, (%rbx)
	jmp	8f
5:	movq	8(%rbx), %rax			/* run_task, try_task: there is somebody with a budget (nat_task) */
	cmpl	$'t'|'a'<<8|'s'<<16|'k'<<24, 4(%rax)
	jne	51b
	cmpb	$0, 8(%rax)
	jne	51b
	movl	$1, task_used(%rip)
	jmp	51b
8:	movq	%rbx, %r13
	addq	$32, %rbx
	decq	%r12
	jmp	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* where a comparison begins: `not`, or go on with it (parse_cmp0) > rax the expression */
	.globl	parse_cmp
	.type	parse_cmp, @function
parse_cmp:
	movslq	tp(%rip), %rax
	shlq	$5, %rax
	addq	toks(%rip), %rax
	cmpl	$39, (%rax)
	jne	parse_cmp0
	pushq	%rbx
	incl	tp(%rip)
	call	parse_cmp
	movq	%rax, %rbx
	movl	$88, %edi
	call	aalloc
	movl	$8, (%rax)			/* false */
	movl	$3, 4(%rax)
	pushq	%rax
	subq	$8, %rsp
	movl	$88, %edi
	call	aalloc
	addq	$8, %rsp
	popq	%rcx
	movl	$5, (%rax)
	movl	$3, 4(%rax)
	movb	$'=', 64(%rax)
	movb	$1, 65(%rax)			/* and not x==false: of None that one is false, and this one an error */
	movq	%rbx, 48(%rax)
	movq	%rcx, 56(%rax)
	popq	%rbx
	ret

/* a statement begins: is it `break` (> eax 8) or `continue` (> eax 9)? 0 when it is another. rdx a value for who walks the program and
 * looks at each statement */
	.globl	stmt_leave
	.type	stmt_leave, @function
stmt_leave:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movslq	tp(%rip), %rbx
	shlq	$5, %rbx
	addq	toks(%rip), %rbx
	cmpl	$1, (%rbx)
	jne	7f
	movl	32(%rbx), %ecx			/* what follows is another statement, or the end of the block */
	cmpl	$18, %ecx
	ja	1f
	movl	$1<<0|1<<1|1<<2|1<<3|1<<7|1<<14|1<<15|1<<16|1<<17|1<<18, %edx
	btl	%ecx, %edx
	jc	2f
1:	movl	24(%rbx), %eax
	cmpl	32+24(%rbx), %eax
	je	7f
2:	movl	$8, %r12d
	movq	8(%rbx), %rdi
	leaq	wo_break(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	3f
	incl	%r12d
	movq	8(%rbx), %rdi
	leaq	wo_cont(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	7f
3:	incl	tp(%rip)
	movl	$88, %edi
	call	aalloc
	movl	$1, 4(%rax)			/* the number 0 */
	movq	%rax, %rdx
	movl	%r12d, %eax
	jmp	8f
7:	xorl	%eax, %eax
8:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.section .rodata
	.globl	wo_break, wo_cont
wo_break: .string "break"
wo_cont: .string "continue"
